class_name Player
extends Body
## You: walking, running, dashing, sliding on ice, regeneration, and your mage's sprite turned to where you aim.
## Movement is the browser's update() in game.ts, number for number; Godot's physics replaces pushOut.
## The world calls step() each physics frame, in the browser's order (you first, then spells, then creatures).

## Every sprite is 140 px for 2 map squares (100 units); the body's centre is at (71, 72).
const SPR := 100.0 / 140.0
## Each race's size in its sprite (half the shoulders' width against a human's), for your grimoire.
const SIZE := {"human": 1.0, "elf": .93, "dwarf": 1.1, "halfling": .8, "orc": 1.1}
## Your mage has no staff (Cartographer v899): three poses, three variants each (tools/carto/people.cjs), the book in
## the right hand; a left-handed mage is the same sprite mirrored. book: still or walking, the grimoire floating over
## one hand; cast: the other hand forward, while you cast or hold a spell; run: the hands swinging, the book closed.
const POSE_HOLD := [3.0, 6.0]  # seconds between the still hands' small shifts
const CALM := ["rest", "walk", "book", "run", "sit"]   # the ways of holding your hands that melt into one another
const PUT_AWAY := 4.0        # seconds with nothing going on before your grimoire goes back to your belt
const TAKE := .34            # seconds it flies to your hand (a cast makes it twice as fast; no spell waits for it)
const RETURN := .55          # and back to your belt (.3 when you break into a run)
const LEAF := .2             # seconds it takes to open or shut
const STRIDE := .3             # seconds per running stride (the run pose's hands swap)
const STEP := [["walk1", .26], ["walk3", .15], ["walk2", .26], ["walk3", .15]]   # your hands as you walk (v0.113.1), and how long each way
const EASE := .08             # seconds one way of holding your hands takes to melt into the next, when nothing hurries you
const WALK := 190.0

var mana := 60.0
var max_mana := 60.0
## Your walking velocity, which lags behind your input on ice (W.slide).
var slide := Vector2.ZERO
## Pushed by your own steam (v0.181, Channels): unlike a blow, it stops at edges as walking does.
var thrust := Vector2.ZERO
var _own := Vector2.ZERO      # (what is left of your dash, out of kx and ky)
var propelled := false
var dash_cd := 0.0
var sits := 0.0               # by your fire (Rest), 0 to 1
const LOW := .045             # how much smaller somebody sitting is
var _stride := 0.0
var iframes := 0.0
var speed_buff := 0.0
var running := false
## How long you have been pushing against an edge you could jump from (v0.68, HeightData.EDGE_HOLD).
var edge_t := 0.0
## Leaping over a terrace's parapet: from, to and how far along (0 to 1); {} when you are not.
var hop := {}
## Falling through the cloud (Peaks.falling); {} when you are not.
var drop := {}
## Up on your own wave (Waves.carry); {} when you are not.
var ride := {}
## Where you aim, in world coordinates.
var aim := Vector2.ZERO
## What you want to do this frame (set by the world from the input, or by tests).
var move := Vector2.ZERO

var zone: Zone
var _look: Node2D
var _sprite: Sprite2D
var _was: Sprite2D            # how your hands were, melting away under how they are
var _ease := 1.0
var _air := 0.0               # where you are in your breath (0 to 1), how much it shows, and how winded you are from running
var _air_k := 0.0
var _winded := 0.0
var _pace := 0.0              # how far into your steps you are
var _book: Node2D
var _belt: Node2D   # the grimoire while it hangs from your belt, under your robe's edge
## Where your grimoire is: 0 on your belt, 1 shut in your hand, 2 open in it. It moves from one to the next by itself.
var book_at := 0.0
var _busy := 0.0    # seconds until you put it away
## The pose shown (rest, book, cast or run) and its variant ("1".."3").
var pose := "book"
var pose_var := "1"
var _var_left := 4.0
var _lit_was := 0.0
static var _palms := {}
var _hand_at := Vector2.ZERO
var _hand_step := 0.0
static var _tex := {}
var _t := 0.0
var _trail: Array[Vector2] = []


var _labels: Node2D


func _ready() -> void:
	_labels = Node2D.new()
	_labels.visibility_layer = GameWorld.LABELS
	_labels.draw.connect(_draw_labels)
	add_child(_labels)
	team = "player"
	r = 12
	sp = WALK
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = Zone.L_WALK
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = r
	cs.shape = c
	add_child(cs)
	_look = Node2D.new()
	_look.name = "Look"
	add_child(_look)
	_belt = Node2D.new()
	_belt.scale = Vector2.ONE * SPR
	_belt.draw.connect(_draw_belt)
	_belt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_look.add_child(_belt)
	_was = Sprite2D.new()
	_was.centered = false
	_was.offset = Vector2(-71, -72)
	_was.visible = false
	_look.add_child(_was)
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-71, -72)
	_sprite.scale = Vector2.ONE * SPR
	_look.add_child(_sprite)
	_sprite.material = ShaderMaterial.new()
	_sprite.material.shader = load("res://world/breathe.gdshader")
	_was.material = _sprite.material
	_book = Node2D.new()
	_book.scale = Vector2.ONE * SPR
	_book.draw.connect(_draw_book)
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_look.add_child(_book)
	refresh_look()
	Run.P = self


## Your race in your robe colour, a man or a woman, in your guild's cloak.
static func sprite_name() -> String: return art(Save.d.get("race", "human"), Save.d.get("robe", "purple")) + Guild.cloak()


## The name of a mage's pictures, a man or a woman as yours is: "mage-red", "mage-elf-red", "mage-f-elf-red"...
static func art(race: String, robe: String) -> String:
	return "mage-" + ("f-" if Save.d.get("gender", "m") == "f" else "") + ("" if race == "human" else race + "-") + robe


## eased: the picture that was there melts into the new one instead of giving way at once.
func refresh_look(eased := false) -> void:
	var tex := "%s-%s%s" % [sprite_name(), pose, pose_var]
	if not _tex.has(tex): _tex[tex] = load("res://assets/people/%s.png" % tex)
	if eased:
		_was.texture = _sprite.texture
		_was.scale = _sprite.scale
	_ease = 0.0 if eased else 1.0
	_melt(0.0)
	_sprite.texture = _tex[tex]
	# a left-handed mage: the sprite mirrored about the body's centre (x 71), so the book hand is on the left
	_sprite.scale.x = SPR * hand_side()


## Your picture in one of your poses.
func posed(p: String) -> Texture2D:
	var tex := "%s-%s" % [sprite_name(), p]
	if not _tex.has(tex): _tex[tex] = load("res://assets/people/%s.png" % tex)
	return _tex[tex]


## One picture into another: the new one comes over the old, and then the old goes, so your body never shows through.
func _melt(dt: float) -> void:
	_ease = minf(1.0, _ease + dt / EASE)
	_was.visible = _ease < 1
	_sprite.modulate.a = minf(1.0, _ease * 2)
	_was.modulate.a = minf(1.0, 2 - _ease * 2)


## 1 when the grimoire floats over your right hand, -1 over your left (chosen on the Mirror page).
static func hand_side() -> int: return -1 if Save.d.get("book_side", "right") == "left" else 1


## Where a hand is in a race's pose ("book1", "cast2"...), which: "book" or "cast"; in sprite pixels from the body's
## centre, mirrored for a left-handed mage.
static func palm(race: String, key: String, which: String) -> Vector2: return _at(_of(race)[key][which])


## Your hip, on the side of the hand that holds your grimoire: where it hangs from your belt.
static func hip(race: String) -> Vector2: return _at(_of(race).hip)


static func _at(p: Array) -> Vector2: return Vector2((p[0] - 71) * hand_side(), p[1] - 72)


static func _of(race: String) -> Dictionary:
	if _palms.is_empty(): _palms = JSON.parse_string(FileAccess.get_file_as_string("res://assets/people/palms.json"))
	return _palms.get(race, _palms.human)


## Full health and mana, nothing on you (resetPlayer).
func reset() -> void:
	blank()
	max = Rules.max_hp()
	max_mana = Rules.max_mana()
	hp = max
	mana = max_mana
	iframes = 0
	slide = Vector2.ZERO


## Holding a form of this kind right now?
func holding(form: String) -> bool:
	for i in 4:
		if Run.chan[i].on and Save.d.slots[i].form == form: return true
	return false


## One frame of you (the first part of update() in game.ts): movement, dash, regeneration, statuses.
func step(dt: float, run_held: bool, dash_held: bool) -> void:
	max = Rules.max_hp()
	max_mana = Rules.max_mana()
	if Peaks.falling(self, dt): return
	var mv := move
	var dir := mv.normalized()
	var moving := mv != Vector2.ZERO
	# Running (hold Shift while moving): 40% faster, more with Long stride; movement bonuses apply to it too. No casting while running.
	running = run_held and moving
	var seals: Array = Save.d.seals
	var speed := (1.4 + Rules.char_stat("run") * 1.4 if running else 1.0) * WALK \
		* (1 + Rules.char_stat("move") + (.1 if seals.has("gales") else 0.0) + (.3 if holding("channel") and Rules.mile("channel", "Fluid") else 0.0)
			+ (.2 if holding("aura") and Rules.mile("aura", "Swiftness") else 0.0)) \
		* (1.2 if speed_buff > 0 else 1.0) * Combat.speed_factor(self, false) * (1 + HearthData.TAILWIND if Hearth.gift("wind") else 1.0) * (ArchiveData.SLOW if tide_slows() else SlideData.CLIMB if SlideScene.slows(position) else 1.0) * Grip.slow() * Armours.pace()
	# On ice you keep sliding: your speed only slowly follows where you want to go, and pushes (and dashes) carry far.
	# (the plumb line: what pushes you doesn't; your own dash is another matter)
	if kx == 0 and ky == 0: _own = Vector2.ZERO
	if Armours.firm() or Artifacts.braced(Vector2(kx, ky) - _own):
		kx = _own.x
		ky = _own.y
	var ice: bool = (zone.on_ice(position) and not Armours.floats()) or Traps.yours.has("ice")
	var want := mv * speed
	if ice: slide += (want - slide) * minf(1.0, 1.4 * dt)
	else: slide = want
	velocity = slide * (.45 if propelled else 1.0) + Vector2(kx, ky) + thrust
	if not ride.is_empty(): velocity = (Barriers if ride.has("bar") else Waves).carry(self, dash_held and dash_cd <= 0)
	# Heights (v0.68): cliffs stop you; at an edge you stop, and pushing on a moment (or a dash, or a blow) takes you over.
	var over = Storeys.over(self, mv) if moving and hop.is_empty() else null
	var out := Storeys.outdoors(self)
	edge_t = edge_t + dt if moving and (over != null or (out and Heights.at_edge(zone, position, mv, r)) or Spire.at_edge(zone, position, mv, r)) else 0.0
	var thrown := Vector2(kx, ky).length() > 250
	# over a terrace's parapet, down to the street
	if over != null and (thrown or edge_t >= HeightData.EDGE_HOLD): hop = {"from": position, "to": over, "t": 0.0, "h": Storeys.height(self)}
	Peaks.may_fall = true
	if out: velocity = Heights.gate(zone, position, velocity, dt, r, thrown or edge_t >= HeightData.EDGE_HOLD)[0]
	Peaks.may_fall = false
	# the Sky Spire's edges (v0.71) stop you the same way: push on, dash or be blown, and you fall to the floor below
	velocity = Spire.gate(zone, position, velocity, dt, r, thrown or edge_t >= HeightData.EDGE_HOLD)
	velocity = Deep.gate(zone, position, velocity, dt, r)
	velocity = Archive.gate(zone, position, velocity, dt, r, thrown)
	velocity = Tide.gate(zone, position, velocity, dt, r, thrown)
	velocity = Storeys.gate(self, velocity, dt)
	# in a boat you go where it goes
	var rowed := Tide.sail(self, mv, dt) or Sled.carry(self, mv, dt, dash_held)
	var from := position
	var was: float = hop.get("h", 0.0) if not hop.is_empty() else Storeys.height(self)
	if rowed: pass
	elif hop.is_empty(): move_and_slide()
	else: _hopping(dt)
	var fell := Storeys.came_down(self, was, out, from) if hop.is_empty() and not rowed else 0
	if fell >= 1 and not Heights.in_void(zone, position): land(fell)
	var decay := exp((-1.6 if ice else -7.0) * dt)
	kx *= decay
	ky *= decay
	_own *= decay
	position = position.clamp(Vector2(r, r), zone.size - Vector2(r, r))

	# Lava burns whoever stands in it (not while dashing over it).
	Combat.lava_burn(self, dt, zone)

	# dash: everyone can dash from the start; Blink makes it go further and keeps you untouchable longer.
	dash_cd = maxf(0, dash_cd - dt)
	iframes = maxf(0, iframes - dt)
	speed_buff = maxf(0, speed_buff - dt)
	if dash_held and dash_cd <= 0 and moving and not rowed:
		var f := 900 * (1 + .4 * Rules.char_stat("dash"))
		if not Armours.dashes(dir):
			kx += dir.x * f
			ky += dir.y * f
			_own += dir * f
		iframes = .25 + .1 * Rules.char_stat("dash")
		Sound.play("dash", position)
		RimeFoes.held = 0.0      # (out of a spider's thread)
		dash_cd = 1.2 * (1 - Rules.char_stat("dashCd")) * (1 + Rules.race_fx("dashCd")) * Armours.quick()

	# regeneration
	if not Armours.dry(): mana = minf(max_mana, mana + mana_back() * dt)
	Run.converge = maxf(0, Run.converge - dt)
	hp = minf(max, hp + (max * .2 if Run.safe() else .6 + Rules.char_stat("hpRegen")) * dt)
	Combat.tick_status(self, dt, false)

	# footsteps, one every stride you walk (a jump between zones is not a stride)
	var went := position.distance_to(Vector2(Save.d.px, Save.d.py))
	if went < 60 and moving:
		_stride += went
		if _stride >= SoundData.STEP_EVERY:
			_stride = 0.0
			Sound.play("step", position)
	Save.d.px = position.x
	Save.d.py = position.y
	Save.d.storey = storey
	# The away bonus is only spent while adventuring, never in the village.
	if not zone.def.get("safe", false) and Save.d.rested > 0: Save.d.rested = maxf(0, Save.d.rested - dt)


## The mana you recover a second.
func mana_back() -> float: return (3 + max_mana * .04) * (1 + Rules.char_stat("manaRegen") + Rules.insight_bonus("manaRegen"))


## Over a parapet: a short leap no wall stops.
func _hopping(dt: float) -> void:
	hop.t += dt / float(hop.get("long", Storeys.HOP))
	var hauled: bool = hop.has("hauled")      # (Halla's rope: along the ground, once it has bitten)
	position = hop.from.lerp(hop.to, smoothstep(0, 1, hop.t) if hauled else minf(hop.t, 1.0))
	if not hauled: _look.scale = Vector2.ONE * (1 + .16 * sin(minf(hop.t, 1.0) * PI))
	kx = 0
	ky = 0
	if hop.t < 1: return
	hop = {}
	edge_t = 0.0
	_look.scale = Vector2.ONE


## You came down a cliff: a fall of n levels hurts (HeightData.FALL), dash or not. hurts: how much, if something else says it.
func land(n: int, hurts := -1.0) -> void:
	edge_t = 0.0
	var dmg := Heights.fall_damage(n, max) if hurts < 0 else hurts
	Run.ring(x, y, 26 + 10 * n, Color("#c8b89a"), .35)
	Sight.hear(position, SightData.FALL * n)
	if dmg <= 0: return
	hp = maxf(0, hp - dmg)
	Run.txt(x, y - 18, str(roundi(dmg)), Color("#ff8080"))
	Run.shake = maxf(Run.shake, 4.0 * n)


## In the Archive's water, or the marsh's, you wade.
func tide_slows() -> bool: return Archive.wades(zone, position) or (Tide.wades(zone, position) and not Tide.aboard())


## Which way your drawing is turned.
func facing() -> float: return _look.rotation


func _process(dt: float) -> void:
	if zone == null: return
	_t += dt
	var held := false
	for c in Run.chan: held = held or c.on
	if held: Run.book_lit = 1.0
	else: Run.book_lit = maxf(0, Run.book_lit - dt / .9)
	# pages turn one after another, quicker the more there are to turn
	if Run.book_turn >= 0:
		Run.book_turn += dt / (.28 if Run.book_pages <= 1 else .17)
		if Run.book_turn > 1:
			Run.book_pages -= 1
			Run.book_turn = 0.0 if Run.book_pages > 0 else -1.0
	aim = Controls.aim_point(position, self)
	var hold = Grip.facing() if not Kite.glancing() else -PI / 2
	if Sled.riding(): hold = Sled.facing()
	elif GaleSecrets.glancing(): hold = PI / 2
	elif Rest.on(): hold = Rest.facing()
	if sits > 0 or Rest.on():
		sits = move_toward(sits, 1.0 if Rest.on() else 0.0, dt * (3.0 if Rest.on() else 6.0))
		_look.scale = Vector2.ONE * (1 - LOW * sits)
	_look.rotation = (hold if hold != null else (aim - position).angle()) + PI / 2
	# leaning out over an edge while you push toward it (v0.68): the longer you push, the further out
	_look.position = move.normalized() * 6.0 * minf(1.0, edge_t / HeightData.EDGE_HOLD) if edge_t > 0 else Shields.gives()
	_carry_book(dt, held)
	_pick_pose(dt)
	ArmourFX.dress(self)
	modulate.a = .5 if iframes > 0 else 1.0
	# a short trail while running
	if running:
		_trail.append(position)
		if _trail.size() > 8: _trail.pop_front()
	elif not _trail.is_empty(): _trail.pop_front()
	queue_redraw()
	_book.queue_redraw()
	_belt.queue_redraw()


## Do you need your grimoire in hand? While you cast, hold a spell or conjure, and while a creature has noticed you
## (so the book tells you before you see it), and a few seconds more. With both hands on something, never.
func needs_book(held := false) -> bool:
	return not Grip.busy() and not Rest.on() and (held or Run.book_lit > 0 or Run.fight > 0 or Run.conj.open or Run.conj.cast >= 0)


## Your grimoire between your belt and your hand: it flies over shut, and opens once it is there.
func _carry_book(dt: float, held: bool) -> void:
	_busy = PUT_AWAY if needs_book(held) else 0.0 if Grip.busy() or Rest.on() else maxf(0, _busy - dt)
	# you run with both hands free (nothing is cast while running): in a hand that swings it would go back and forth
	var to := 0.0 if _busy <= 0 or running else 2.0
	var was := book_at
	var quick := 2.0 if Run.book_lit > .5 else 1.0
	# one leg at a time, so it never opens on the way
	if to > book_at: book_at = minf(1.0, book_at + dt * quick / TAKE) if book_at < 1 else minf(to, book_at + dt * quick / LEAF)
	elif to < book_at: book_at = maxf(maxf(1.0, to), book_at - dt / LEAF) if book_at > 1 else maxf(to, book_at - dt / (.3 if running else RETURN))
	if was < 1 and book_at >= 1 and to > 1: Sound.play("page", position, -6)
	elif was > 0 and book_at <= 0: Sound.play("book_close", position, -10)


## Which pose to show: running swings the hands stride by stride; a fresh cast puts a hand forward (in one of
## its three ways, picked anew each time); walking swings them a little; otherwise they rest, shifting now and then.
## Local randomness (randi), never Run.rand(), so the look never changes what the fixed-random tests play.
func _pick_pose(dt: float) -> void:
	var want := pose
	var v := pose_var
	if Grip.busy() or Kite.glancing():
		# both hands on it (Cartographer v997), one and then the other a little ahead as you step
		want = "carry" if Grip.carrying() else "push"
		_hand_step = 0.0 if position.distance_to(_hand_at) < .2 else _hand_step + dt
		_hand_at = position
		var second := fmod(_hand_step, STRIDE * 2) >= STRIDE
		v = ("3" if second else "2") if want == "push" and _hand_step > 0 else "2" if want == "carry" and second else "1"
	elif sits > 0:
		# (two postures on the way down, the same back up; then your hands to the fire, one, the other, or on your knees)
		if sits < .75: v = "1" if sits < .4 else "2"
		want = "lower" if sits < .75 else "sit"
		if want == "sit":
			if pose != "sit": _seated = 0.0
			_seated += dt
			v = ["1", "2", "1", "3"][int(_seated / SHIFT) % 4]
	elif running:
		want = "run"
		v = "1" if fmod(_t, STRIDE * 2) < STRIDE else "2"
	elif Run.book_lit > .35:
		want = "cast"
		if pose != "cast" or Run.book_lit > _lit_was + .2: v = str(randi() % 3 + 1)
	elif book_at < .5 and _busy <= 0:
		var step := _walk_step(dt)
		if step != "":
			want = "walk"
			v = step
		else:
			_var_left -= dt
			want = "rest"
			if pose != "rest" or _var_left <= 0:
				v = "1" if pose != "rest" or pose_var != "1" else str(randi() % 2 + 2)
				_var_left = randf_range(POSE_HOLD[0], POSE_HOLD[1])
	else:
		want = "book"
		_var_left -= dt
		if pose != "book" or _var_left <= 0:
			v = str(randi() % 3 + 1) if pose == "book" else "1"
			_var_left = randf_range(POSE_HOLD[0], POSE_HOLD[1])
	_lit_was = Run.book_lit
	_melt(dt)
	_breathe(dt)
	var turned := signf(_sprite.scale.x) != hand_side()
	if want != pose or v != pose_var or turned:
		var calm: bool = pose in CALM and want in CALM and not turned
		pose = want
		pose_var = v
		refresh_look(calm)


## Standing still you breathe (owner, 28 December): in, a little quicker than out; fast and deep for a while after a run.
const SHIFT := 2.2              # seconds each way of holding your hands to the fire lasts
var _seated := 0.0
const BREATH := [3.4, 1.5]      # seconds a breath takes, rested and out of breath
func _breathe(dt: float) -> void:
	_winded = clampf(_winded + dt / 6 if running and velocity.length() > 20 else _winded - dt / 7, 0, 1)
	var still := pose in ["rest", "book", "sit"] and velocity.length() < 20
	_air_k = move_toward(_air_k, 1.0 if still else 0.0, dt * (2.0 if still else 6.0))
	_air = fposmod(_air + dt / lerpf(BREATH[0], BREATH[1], _winded), 1.0)
	var way := sin(PI * _air / .42 - PI / 2) if _air < .42 else cos(PI * (_air - .42) / .58)
	_sprite.material.set_shader_parameter("air", way * _air_k * (1 + .5 * _winded))
	_sprite.material.set_shader_parameter("arms", sin(_t * .9) * _air_k)


## Which of the walk's pictures you are at (one hand ahead, both level, the other, both level), or none if you stand.
func _walk_step(dt: float) -> String:
	if move.length() < .1 or velocity.length() < 20:
		_pace = 0.0
		return ""
	_pace += dt
	var at := fmod(_pace, STEP.reduce(func(sum, x): return sum + x[1], 0.0))
	for x in STEP:
		if at < x[1]: return str(x[0]).right(1)
		at -= x[1]
	return "3"


func _draw() -> void:
	var robe := Color(Rules.ROBES.get(Save.d.get("robe", "purple"), Rules.ROBES.purple))
	var n := _trail.size()
	for i in n:
		draw_circle(_trail[i] - position, r * (.5 + float(i) / n * .5), Color(robe, float(i + 1) / n * .25))
	_labels.queue_redraw()
## Your statuses, on their own node so the book's pictures leave them out (GameWorld.LABELS).
func _draw_labels() -> void:
	if Run.quiet: return
	ArtifactArt.over_head(_labels)
	# your statuses, as dots under you; soak layers above
	var si := 0
	if st.water > 0 and soak > 0:
		for k in soak: _labels.draw_circle(Vector2(-8 + k * 8, -22), 3, Color("#9fd0ff") if soak >= 3 else Color(MagicData.ELEMENTS.water.c))
	for k in st:
		if st[k] > 0:
			_labels.draw_circle(Vector2(-10 + si * 8, 20), 3, Color(MagicData.ELEMENTS[k].c))
			si += 1


## Your grimoire on your belt (it swings to and fro as you walk), its strap going in under your robe; only the strap
## while the book is in your hand.
func _draw_belt() -> void:
	var race: String = Save.d.get("race", "human")
	var sway := sin(_t * TAU / (STRIDE * 2 if running else .82)) * (1.8 if running else .9) if velocity.length() > 20 else 0.0
	if Artifacts.any(): ArtifactArt.on_belt(_belt, hip(race), SIZE.get(race, 1.0), hand_side(), sway)
	HeldBook.hung(_belt, hip(race), SIZE.get(race, 1.0), hand_side(), HeldBook.growth(), book_at <= .02, sway)


## Your grimoire over one hand, open at your last spell's page (in ink, lit with its element as you cast), turning
## its page when you change spells, fluttering while you hold one, on its way to your belt when you run; your other hand casts.
func _draw_book() -> void:
	var race: String = Save.d.get("race", "human")
	if book_at <= .02: return
	var side := hand_side()
	var key := pose + pose_var
	var in_hand := "book1" if pose in ["rest", "walk", "run", "sit", "lower"] or Grip.busy() else key  # steady, though your hands swing as you run
	var held := false
	for c in Run.chan: held = held or c.on
	# (it claps shut by itself, and opens again)
	var since := Run.time - Channels.slam
	var ajar := 1.0 if since < 0 or since > .42 else smoothstep(.2, .42, since)
	var lit: float = Run.book_lit * (Run.book_glow if held else 1.0)
	var form = Run.book_form
	if form == null:
		for sl in Save.d.slots:
			if sl.form != null:
				form = sl.form
				break
	var col := Color(MagicData.ELEMENTS[Run.gem_el].c) if Run.gem_el != null else Color.WHITE
	if book_at < 1:
		var sc: float = SIZE.get(race, 1.0)
		var hand := palm(race, in_hand, "book")
		HeldBook.flying(_book, hip(race), HeldBook.palm_spot(hand, sc, side, 0.0), sc, side, smoothstep(0.0, 1.0, book_at), col if Run.gem_el != null else Color("#ffe2a0"),
				HeldBook.growth(), HeldBook.ribbons())
		if pose == "cast": HeldBook.hand_light(_book, palm(race, key, "cast"), sc, col, lit)
		return
	HeldBook.on_hands(_book, palm(race, in_hand, "book"), palm(race, key if _of(race).has(key) else in_hand, "cast"), SIZE.get(race, 1.0), side, (book_at - 1) * ajar,
			str(form if form != null else "orb"), col, lit, HeldBook.growth(), HeldBook.ribbons(),
			(Run.book_turn if Run.book_dir > 0 else -maxf(Run.book_turn, .001)) if Run.book_turn >= 0 else -1.0, _t if held else 0.0,
			lit if pose == "cast" else 0.0, sin(_t * 2.2) * 1.2)
	if since >= 0 and since < .5: HeldBook.puff(_book, palm(race, in_hand, "book"), SIZE.get(race, 1.0), since / .5, OrbFX.inks(Channels.slam_el))

class_name Player
extends Body
## You: walking, running, dashing, sliding on ice, regeneration, and your mage's sprite turned to where you aim.
## Movement is the browser's update() in game.ts, number for number; Godot's physics replaces pushOut.
## The world calls step() each physics frame, in the browser's order (you first, then spells, then creatures).

## Every sprite is 140 px for 2 map squares (100 units); the body's centre is at (71, 72).
const SPR := 100.0 / 140.0
## Each race's size in its sprite (half the shoulders' width against a human's), for your grimoire.
const SIZE := {"human": 1.0, "elf": .93, "dwarf": 1.1, "halfling": .8, "orc": 1.1}
const SKIN := {"orc": "#80b25c"}
## Your mage has no staff (Cartographer v899): three poses, three variants each (tools/carto/people.cjs), the book in
## the right hand; a left-handed mage is the same sprite mirrored. book: still or walking, the grimoire floating over
## one hand; cast: the other hand forward, while you cast or hold a spell; run: the hands swinging, the book closed.
const POSE_HOLD := [3.0, 6.0]  # seconds between the still hands' small shifts (book pose)
const STRIDE := .3             # seconds per running stride (the run pose's hands swap)
const WALK := 190.0

var mana := 60.0
var max_mana := 60.0
## Your walking velocity, which lags behind your input on ice (W.slide).
var slide := Vector2.ZERO
var dash_cd := 0.0
var _stride := 0.0
var iframes := 0.0
var speed_buff := 0.0
var running := false
## How long you have been pushing against an edge you could jump from (v0.68, HeightData.EDGE_HOLD).
var edge_t := 0.0
## Where you aim, in world coordinates.
var aim := Vector2.ZERO
## What you want to do this frame (set by the world from the input, or by tests).
var move := Vector2.ZERO

var zone: Zone
var _look: Node2D
var _sprite: Sprite2D
var _book: Node2D
## The pose shown (book, cast or run) and its variant ("1".."3").
var pose := "book"
var pose_var := "1"
var _var_left := 4.0
var _lit_was := 0.0
static var _palms := {}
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
	add_child(_look)
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-71, -72)
	_sprite.scale = Vector2.ONE * SPR
	_look.add_child(_sprite)
	_book = Node2D.new()
	_book.scale = Vector2.ONE * SPR
	_book.draw.connect(_draw_book)
	_look.add_child(_book)
	refresh_look()
	Run.P = self


## Your race in your robe colour.
func sprite_name() -> String:
	var race: String = Save.d.get("race", "human")
	return "mage-" + ("" if race == "human" else race + "-") + Save.d.get("robe", "purple") + Guild.cloak()


func refresh_look() -> void:
	var tex := "%s-%s%s" % [sprite_name(), pose, pose_var]
	if not _tex.has(tex): _tex[tex] = load("res://assets/people/%s.png" % tex)
	_sprite.texture = _tex[tex]
	# a left-handed mage: the sprite mirrored about the body's centre (x 71), so the book hand is on the left
	_sprite.scale.x = SPR * hand_side()


## 1 when the grimoire floats over your right hand, -1 over your left (chosen on the Mirror page).
static func hand_side() -> int: return -1 if Save.d.get("book_side", "right") == "left" else 1


## Where a hand is in a race's pose ("book1", "cast2"...), which: "book" or "cast"; in sprite pixels from the body's
## centre, mirrored for a left-handed mage.
static func palm(race: String, key: String, which: String) -> Vector2:
	if _palms.is_empty():
		_palms = JSON.parse_string(FileAccess.get_file_as_string("res://assets/people/palms.json"))
	var p: Array = _palms.get(race, _palms.human)[key][which]
	return Vector2((p[0] - 71) * hand_side(), p[1] - 72)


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
	var mv := move
	var dir := mv.normalized()
	var moving := mv != Vector2.ZERO
	# Running (hold Shift while moving): 40% faster, more with Long stride; movement bonuses apply to it too. No casting while running.
	running = run_held and moving
	var seals: Array = Save.d.seals
	var speed := (1.4 + Rules.char_stat("run") * 1.4 if running else 1.0) * WALK \
		* (1 + Rules.char_stat("move") + (.1 if seals.has("gales") else 0.0) + (.3 if holding("channel") and Rules.mile("channel", "Fluid") else 0.0)
			+ (.2 if holding("aura") and Rules.mile("aura", "Swiftness") else 0.0)) \
		* (1.2 if speed_buff > 0 else 1.0) * Combat.speed_factor(self, false) * (1 + HearthData.TAILWIND if Hearth.gift("wind") else 1.0) * (ArchiveData.SLOW if tide_slows() else 1.0) * Grip.slow()
	# On ice you keep sliding: your speed only slowly follows where you want to go, and pushes (and dashes) carry far.
	var ice := zone.on_ice(position)
	var want := mv * speed
	if ice: slide += (want - slide) * minf(1.0, 1.4 * dt)
	else: slide = want
	velocity = slide + Vector2(kx, ky)
	# Heights (v0.68): cliffs stop you; at an edge you stop, and pushing on a moment (or a dash, or a blow) takes you over.
	edge_t = edge_t + dt if moving and (Heights.at_edge(zone, position, mv, r) or Spire.at_edge(zone, position, mv, r)) else 0.0
	var thrown := Vector2(kx, ky).length() > 250
	var g := Heights.gate(zone, position, velocity, dt, r, thrown or edge_t >= HeightData.EDGE_HOLD)
	velocity = g[0]
	# the Sky Spire's edges (v0.71) stop you the same way: push on, dash or be blown, and you fall to the floor below
	velocity = Spire.gate(zone, position, velocity, dt, r, thrown or edge_t >= HeightData.EDGE_HOLD)
	velocity = Deep.gate(zone, position, velocity, dt, r)
	velocity = Archive.gate(zone, position, velocity, dt, r, thrown)
	var was := Heights.level(zone, position)
	move_and_slide()
	var fell := int(floorf(was - Heights.level(zone, position)))
	if fell >= 1: land(fell)
	var decay := exp((-1.6 if ice else -7.0) * dt)
	kx *= decay
	ky *= decay
	position = position.clamp(Vector2(r, r), zone.size - Vector2(r, r))

	# Lava burns whoever stands in it (not while dashing over it).
	Combat.lava_burn(self, dt, zone)

	# dash: everyone can dash from the start; Blink makes it go further and keeps you untouchable longer.
	dash_cd = maxf(0, dash_cd - dt)
	iframes = maxf(0, iframes - dt)
	speed_buff = maxf(0, speed_buff - dt)
	if dash_held and dash_cd <= 0 and moving:
		var f := 900 * (1 + .4 * Rules.char_stat("dash"))
		kx += dir.x * f
		ky += dir.y * f
		iframes = .25 + .1 * Rules.char_stat("dash")
		Sound.play("dash", position)
		dash_cd = 1.2 * (1 - Rules.char_stat("dashCd")) * (1 + Rules.race_fx("dashCd"))

	# regeneration
	mana = minf(max_mana, mana + mana_back() * dt)
	Run.converge = maxf(0, Run.converge - dt)
	hp = minf(max, hp + (max * .2 if zone.def.get("safe", false) else .6 + Rules.char_stat("hpRegen")) * dt)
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
	# The away bonus is only spent while adventuring, never in the village.
	if not zone.def.get("safe", false) and Save.d.rested > 0: Save.d.rested = maxf(0, Save.d.rested - dt)


## The mana you recover a second.
func mana_back() -> float: return (3 + max_mana * .04) * (1 + Rules.char_stat("manaRegen") + Rules.insight_bonus("manaRegen"))


## You came down a cliff: a fall of n levels hurts (HeightData.FALL), dash or not.
func land(n: int) -> void:
	edge_t = 0.0
	var dmg := Heights.fall_damage(n, max)
	Run.ring(x, y, 26 + 10 * n, Color("#c8b89a"), .35)
	if dmg <= 0: return
	hp = maxf(0, hp - dmg)
	Run.txt(x, y - 18, str(roundi(dmg)), Color("#ff8080"))
	Run.shake = maxf(Run.shake, 4.0 * n)


## In the Archive's water you wade (on its last floors, still the browser's, off the platforms while the tide is high).
func tide_slows() -> bool:
	if Archive.on(zone): return Archive.wades(zone, position)
	return zone.def.get("hazard") == "tide" and Run.tide.high and not zone.on_platform(position)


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
	_look.rotation = (Grip.held.way.angle() if Grip.pushing() else (aim - position).angle()) + PI / 2
	# leaning out over an edge while you push toward it (v0.68): the longer you push, the further out
	_look.position = move.normalized() * 6.0 * minf(1.0, edge_t / HeightData.EDGE_HOLD) if edge_t > 0 else Vector2.ZERO
	_pick_pose(dt)
	modulate.a = .5 if iframes > 0 else 1.0
	# a short trail while running
	if running:
		_trail.append(position)
		if _trail.size() > 8: _trail.pop_front()
	elif not _trail.is_empty(): _trail.pop_front()
	queue_redraw()
	_book.queue_redraw()


## Which pose to show: running swings the hands stride by stride; a fresh cast puts a hand forward (in one of
## its three ways, picked anew each time); otherwise the hands rest, shifting a little now and then.
## Local randomness (randi), never Run.rand(), so the look never changes what the fixed-random tests play.
func _pick_pose(dt: float) -> void:
	var want := pose
	var v := pose_var
	if Grip.busy():
		# (until the Cartographer draws the hands on something: the arms are drawn over the running pose)
		want = "run"
		v = "3"
	elif running:
		want = "run"
		v = "1" if fmod(_t, STRIDE * 2) < STRIDE else "2"
	elif Run.book_lit > .35:
		want = "cast"
		if pose != "cast" or Run.book_lit > _lit_was + .2: v = str(randi() % 3 + 1)
	else:
		want = "book"
		_var_left -= dt
		if pose != "book" or _var_left <= 0:
			v = str(randi() % 3 + 1) if pose == "book" else "1"
			_var_left = randf_range(POSE_HOLD[0], POSE_HOLD[1])
	_lit_was = Run.book_lit
	if want != pose or v != pose_var or signf(_sprite.scale.x) != hand_side():
		pose = want
		pose_var = v
		refresh_look()


func _draw() -> void:
	var robe := Color(Rules.ROBES.get(Save.d.get("robe", "purple"), Rules.ROBES.purple))
	var n := _trail.size()
	for i in n:
		draw_circle(_trail[i] - position, r * (.5 + float(i) / n * .5), Color(robe, float(i + 1) / n * .25))
	_labels.queue_redraw()
## Your statuses, on their own node so the book's pictures leave them out (GameWorld.LABELS).
func _draw_labels() -> void:
	if Run.quiet: return
	# your statuses, as dots under you; soak layers above
	var si := 0
	if st.water > 0 and soak > 0:
		for k in soak: _labels.draw_circle(Vector2(-8 + k * 8, -22), 3, Color("#9fd0ff") if soak >= 3 else Color(MagicData.ELEMENTS.water.c))
	for k in st:
		if st[k] > 0:
			_labels.draw_circle(Vector2(-10 + si * 8, 20), 3, Color(MagicData.ELEMENTS[k].c))
			si += 1


## Both arms out in front, on what you push or carry (the book is put away).
func _draw_arms(race: String) -> void:
	var robe := Color(Rules.ROBES.get(Save.d.get("robe", "purple"), Rules.ROBES.purple))
	var k: float = SIZE.get(race, 1.0)
	var out: float = 30.0 if Grip.pushing() else 25.0
	for side in [-1, 1]:
		var a := Vector2(side * 25 * k, -2)
		var b := Vector2(side * 15 * k, -out)
		_book.draw_line(a, b, robe.darkened(.45), 17 * k, true)
		_book.draw_line(a, b, robe.darkened(.1), 12 * k, true)
		_book.draw_circle(b, 7.5 * k, Color("#3a2820"))
		_book.draw_circle(b, 6 * k, Color(SKIN.get(race, "#e3b48e")))


## Your grimoire over one hand, open at your last spell's page (in ink, lit with its element as you cast), turning
## its page when you change spells, fluttering while you hold one, closed while you run; your other hand casts.
func _draw_book() -> void:
	var race: String = Save.d.get("race", "human")
	if Grip.busy():
		_draw_arms(race)
		return
	var side := hand_side()
	var key := pose + pose_var
	var held := false
	for c in Run.chan: held = held or c.on
	var form = Run.book_form
	if form == null:
		for sl in Save.d.slots:
			if sl.form != null:
				form = sl.form
				break
	var col := Color(MagicData.ELEMENTS[Run.gem_el].c) if Run.gem_el != null else Color.WHITE
	HeldBook.on_hands(_book, palm(race, key, "book"), palm(race, key, "cast"), SIZE.get(race, 1.0), side, 0.0 if running else 1.0,
			str(form if form != null else "ball"), col, Run.book_lit, HeldBook.growth(), HeldBook.ribbons(),
			(Run.book_turn if Run.book_dir > 0 else -maxf(Run.book_turn, .001)) if Run.book_turn >= 0 else -1.0, _t if held else 0.0,
			Run.book_lit if pose == "cast" else 0.0, sin(_t * 2.2) * 1.2)

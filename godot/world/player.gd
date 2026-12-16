class_name Player
extends Body
## You: walking, running, dashing, sliding on ice, regeneration, and your mage's sprite turned to where you aim.
## Movement is the browser's update() in game.ts, number for number; Godot's physics replaces pushOut.
## The world calls step() each physics frame, in the browser's order (you first, then spells, then creatures).

## Every sprite is 140 px for 2 map squares (100 units); the body's centre is at (71, 72).
const SPR := 100.0 / 140.0
## Where each race holds the staff's gem in its sprite (x, y, radius), measured from the sprites.
const GEM := {"human": [41.4, 41.4, 4.6], "elf": [43.1, 40.2, 4.6], "dwarf": [37.5, 44.2, 4.6], "halfling": [47.2, 47.2, 3.7], "orc": [38.1, 40.4, 4.8]}
const WALK := 190.0

var mana := 60.0
var max_mana := 60.0
## Your walking velocity, which lags behind your input on ice (W.slide).
var slide := Vector2.ZERO
var dash_cd := 0.0
var iframes := 0.0
var speed_buff := 0.0
var running := false
## Where you aim, in world coordinates.
var aim := Vector2.ZERO
## What you want to do this frame (set by the world from the input, or by tests).
var move := Vector2.ZERO

var zone: Zone
var _sprite: Sprite2D
var _gem: Node2D
var _trail: Array[Vector2] = []


func _ready() -> void:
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
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-71, -72)
	_sprite.scale = Vector2.ONE * SPR
	add_child(_sprite)
	_gem = Node2D.new()
	_gem.draw.connect(_draw_gem)
	_sprite.add_child(_gem)
	refresh_look()
	Run.P = self


## Your race in your robe colour.
func sprite_name() -> String:
	var race: String = Save.d.get("race", "human")
	return "mage-" + ("" if race == "human" else race + "-") + Save.d.get("robe", "purple")


func refresh_look() -> void:
	_sprite.texture = load("res://assets/people/%s.png" % sprite_name())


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
		* (1.2 if speed_buff > 0 else 1.0) * Combat.speed_factor(self, false) * (.6 if tide_slows() else 1.0)
	# On ice you keep sliding: your speed only slowly follows where you want to go, and pushes (and dashes) carry far.
	var ice := zone.on_ice(position)
	var want := mv * speed
	if ice: slide += (want - slide) * minf(1.0, 1.4 * dt)
	else: slide = want
	velocity = slide + Vector2(kx, ky)
	move_and_slide()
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
		dash_cd = 1.2 * (1 - Rules.char_stat("dashCd")) * (1 + Rules.race_fx("dashCd"))

	# regeneration
	mana = minf(max_mana, mana + (3 + max_mana * .04) * (1 + Rules.char_stat("manaRegen") + Rules.insight_bonus("manaRegen")) * dt)
	Run.converge = maxf(0, Run.converge - dt)
	hp = minf(max, hp + (max * .2 if zone.def.get("safe", false) else .6 + Rules.char_stat("hpRegen")) * dt)
	Combat.tick_status(self, dt, false)

	Save.d.px = position.x
	Save.d.py = position.y
	# The away bonus is only spent while adventuring, never in the village.
	if not zone.def.get("safe", false) and Save.d.rested > 0: Save.d.rested = maxf(0, Save.d.rested - dt)


## Off the platforms while the Archive's tide is high, you wade.
func tide_slows() -> bool:
	return zone.def.get("hazard") == "tide" and Run.tide.high and not zone.on_platform(position)


func _process(_dt: float) -> void:
	if zone == null: return
	aim = Controls.aim_point(position, self)
	_sprite.rotation = (aim - position).angle() + PI / 2
	modulate.a = .5 if iframes > 0 else 1.0
	# a short trail while running
	if running:
		_trail.append(position)
		if _trail.size() > 8: _trail.pop_front()
	elif not _trail.is_empty(): _trail.pop_front()
	queue_redraw()
	_gem.queue_redraw()


func _draw() -> void:
	var robe := Color(Rules.ROBES.get(Save.d.get("robe", "purple"), Rules.ROBES.purple))
	var n := _trail.size()
	for i in n:
		draw_circle(_trail[i] - position, r * (.5 + float(i) / n * .5), Color(robe, float(i + 1) / n * .25))
	if Run.quiet: return
	# your statuses, as dots under you; soak layers above
	var si := 0
	if st.water > 0 and soak > 0:
		for k in soak: draw_circle(Vector2(-8 + k * 8, -22), 3, Color("#9fd0ff") if soak >= 3 else Color(MagicData.ELEMENTS.water.c))
	for k in st:
		if st[k] > 0:
			draw_circle(Vector2(-10 + si * 8, 20), 3, Color(MagicData.ELEMENTS[k].c))
			si += 1


## The staff's gem glows with your last element.
func _draw_gem() -> void:
	if Run.gem_el == null: return
	var c := Color(MagicData.ELEMENTS[Run.gem_el].c)
	var g: Array = GEM.get(Save.d.get("race", "human"), GEM.human)
	var at := Vector2(g[0] - 71, g[1] - 72)
	for i in 4: _gem.draw_circle(at, g[2] + 10 - i * 2.5, Color(c, .08 + i * .05))
	_gem.draw_circle(at, g[2], c)
	_gem.draw_circle(Vector2(40.2 - 71, 40.2 - 72), 1.6, Color(1, 1, 1, .67))

class_name Enemy
extends Body
## A creature (Enemy in the browser's types.ts; makeEnemy and the movement part of updateEnemies in enemies.ts).
## Its mind and magic are in Creatures (creatures.gd); this is the body: movement, drawing.

var def: Dictionary
var lvl := 1
var cd := 0.0
var aggro := false
var hx := 0.0
var hy := 0.0
## 'normal', 'elite' or 'boss'.
var tier := "normal"
var ename := ""
var dmg := 0.0
var atk_idx := 0
var steer := 0
## The stand-in for a trouble (v0.54): not a creature at all.
var trouble := ""
## Elites and bosses: resistance built up to each kind of control.
var cc_res := {}
var resist_txt := -9.0


## A creature of this type and level (makeEnemy).
static func make(type: String, at: Vector2, level: int, t := "normal") -> Enemy:
	var d: Dictionary = WorldData.ENEMIES[type]
	var e := Enemy.new()
	var hp_mul := pow(1.17, level) * (3.0 if t == "elite" else 1.0)
	var dmg_mul := pow(1.1, level) * (1.4 if t == "elite" else 1.0)
	e.team = "enemy"
	e.position = at
	e.r = d.r * (1.3 if t == "elite" else 1.0)
	e.hp = d.hp * hp_mul
	e.max = e.hp
	e.sp = d.sp
	e.def = d
	e.lvl = level
	e.cd = 1 + Run.rand() * 1.5
	e.hx = at.x
	e.hy = at.y
	e.tier = t
	e.ename = d.name + (" (elite)" if t == "elite" else "")
	e.dmg = d.dmg * dmg_mul
	return e


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = Zone.L_WALK
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = r
	cs.shape = c
	add_child(cs)
	add_to_group("enemies")


## A creature that stands still and never attacks (the test panel's dummies, and parity scenarios).
func make_dummy() -> Enemy:
	sp = 0
	def = def.duplicate(true)
	for a in def.attacks: a.range = -100
	return self


## The moving part of updateEnemies: walking, knockback, ice, solids, the zone's edge, lava.
func move(dt: float, walk: Vector2, zone: Zone) -> void:
	var decay := exp(-6 * dt)
	velocity = walk + Vector2(kx, ky)
	move_and_slide()
	# On ice, a push carries a creature far: blow them across the lake.
	var d2 := exp(-1.3 * dt) if zone.on_ice(position) else decay
	kx *= d2
	ky *= d2
	position = position.clamp(Vector2(r, r), zone.size - Vector2(r, r))
	Combat.lava_burn(self, dt, zone)


## Its name as shown, in the player's language.
func shown_name() -> String:
	return tr("{name} (elite)").format({"name": tr(def.name)}) if tier == "elite" else tr(def.name)


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	var atks: Array = def.attacks
	var a: Dictionary = atks[atk_idx % atks.size()]
	var ec := Color(MagicData.ELEMENTS[a.el].c)
	draw_circle(Vector2(3, 4), r, Color(0, 0, 0, .4))
	draw_circle(Vector2.ZERO, r, Color("#bfe9ff") if frozen > 0 else (Color("#9a94b8") if stun > 0 else Color(def.c)))
	draw_arc(Vector2.ZERO, r, 0, TAU, 32, ec, 2.0 if tier == "normal" else 4.0, true)
	Icons.draw(self, a.form, Vector2.ZERO, r * 1.25, Color(1, 1, 1, .8))
	if Run.quiet: return
	var si := 0
	for k in st:
		if st[k] > 0:
			draw_circle(Vector2(-r + si * 8, r + 6), 3, Color(MagicData.ELEMENTS[k].c))
			si += 1
	if st.fire > 0:
		for k in burn_stacks: draw_circle(Vector2(-r + 3 + k * 6, -r - 15), 2.4, Color(MagicData.ELEMENTS.fire.c))
	if st.water > 0 and soak > 0:
		for k in soak: draw_circle(Vector2(r - 4 - k * 8, -r - 15), 3, Color("#9fd0ff") if soak >= 3 else Color(MagicData.ELEMENTS.water.c))
	draw_rect(Rect2(-r, -r - 9, r * 2, 4), Color(0, 0, 0, .6))
	draw_rect(Rect2(-r, -r - 9, r * 2 * maxf(0, hp / max), 4), Color("#ff5d73") if tier == "boss" else Color("#7ee07e"))
	if tier != "normal": Look.wtext(self, Look.BODY_BOLD, 13, "%s · %d" % [shown_name(), lvl], Vector2(0, -r - 14), Color.WHITE)

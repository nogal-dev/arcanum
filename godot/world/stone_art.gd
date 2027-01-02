class_name StoneArt
## The four common creatures of stone, in the Cartographer's art (v0.158, docs/criaturas-nuevas.md): the pebble sprite, that whirls its arm
## and throws you its own fist; the spiker, that drives its claws into the ground; the brute with its club of an arm; and the toad of rock.
## Pictures in assets/foes (tools/carto/pieces.cjs): facing north, all of one creature's postures on one frame.

const T := 48.0
const KINDS := {"pebble": 128.0, "spiker": 128.0, "brute": 96.0, "quaker": 96.0, "wisp": 128.0, "lurker": 128.0, "archer": 128.0}      # pixels a square in its pictures
const OUT := {"pebble": 19.0, "spiker": 23.0, "brute": 30.0, "quaker": 30.0, "wisp": 22.0, "lurker": 25.0, "archer": 22.0}          # how far they reach, for what is written round them
## The sprite's arm: back, up, front and down, and once more as far as the front, where the fist leaves it (seconds for each).
const TURN := ["back", "up", "front", "down", "back", "up"]
const STEP := .08
const WIND := .48
const FIST := Vector2(.22, -.26) * T      # where it leaves from, facing north
const WALK := ["move1", "idle", "move2", "idle"]
const COLD := Color(.7, .9, 1)
const DAZED := Color(.8, .76, .95)

static var _tex := {}


static func is_it(e: Enemy) -> bool: return KINDS.has(e.def.id) or ForgeFoes.is_it(e) or WaterFoes.is_it(e) or NightFoes.is_it(e)


static func pic(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://assets/foes/%s.webp" % n)
	return _tex[n]


## How big this one is beside a common one of its kind.
static func big(e: Enemy) -> float: return ForgeFoes.big(e) if ForgeFoes.is_it(e) else WaterFoes.big(e) if WaterFoes.is_it(e) else NightFoes.big(e) if NightFoes.is_it(e) else e.r / float(e.def.r)


## Its middle to its edge, as it is seen.
static func edge(e: Enemy) -> float: return Hunts.edge(e) if Hunts.is_it(e) else (ForgeFoeData.OUT if ForgeFoes.is_it(e) else WaterFoeData.OUT if WaterFoes.is_it(e) else NightFoeData.OUT if NightFoes.is_it(e) else OUT)[e.def.id] * big(e) if is_it(e) else e.r


## How long it gathers what it throws before it leaves (0: it doesn't). Creatures keeps it back until you are within reach.
static func lead(e: Enemy) -> float: return Hunts.lead(e) if Hunts.is_it(e) else ForgeFoeData.LEAD.get(e.def.id, 0.0) if ForgeFoes.is_it(e) else (WIND if e.def.id in ["pebble", "wisp"] else NatureData.GATHERS.get(e.def.id, 0.0) if Natures.on else 0.0)


static func dazed(e: Enemy) -> bool: return e.frozen > 0 or e.stun > 0


static func pose(e: Enemy) -> String:
	if MarshArt.is_it(e): return MarshArt.pose(e)
	if dazed(e): return "idle"
	var ago := Run.time - e.cast_at
	if e.def.id == "pebble":
		if ago < .16: return "throw"
		if Cage.is_it(e) and Cage.bare(): return "throw" if Cage.w.bare > .7 else "regrow"
		if ago < .7: return "regrow"
		if winding(e): return TURN[clampi(int((WIND - e.cd) / STEP), 0, TURN.size() - 1)]
	elif ago < e.cast_len + .1: return "attack"
	var v := e.velocity.length()
	if v < 10: return "idle"
	return WALK[int(Run.time * clampf(v / (e.r * 1.1), 2.0, 8.0) + e.hx) % 4]


## Its fist is about to leave: it whirls its arm only if you are within reach (Creatures keeps it back until you are).
static func winding(e: Enemy) -> bool:
	if not e.aggro or e.cd <= 0 or e.cd > lead(e) or Run.P == null: return false
	return e.position.distance_to(_whom(e).position) < float(e.def.attacks[0].range) + 20


static func _whom(e: Enemy) -> Body: return e.prey if e.prey != null and is_instance_valid(e.prey) and e.prey.hp > 0 else Run.P


## Where a sprite's fist leaves from, thrown that way.
static func fist_from(e: Enemy, ang: float) -> Vector2: return e.position + FIST.rotated(ang + PI / 2) * big(e)


## It looks at whom it goes for, or where it walks, and turns little by little; while it attacks, where the attack goes.
static func _face(e: Enemy) -> void:
	if dazed(e): return
	var to := e.rotation_face
	if MarshArt.still(e): return
	if Run.time - e.cast_at < e.cast_len: to = e.cast_ang
	elif e.aggro and Run.P != null: to = (_whom(e).position - e.position).angle()
	elif e.velocity.length() > 5: to = e.velocity.angle()
	e.rotation_face = lerp_angle(e.rotation_face, to, 1 - exp(-e.get_process_delta_time() * 11))


static func draw_it(e: Enemy) -> void:
	if ForgeFoes.is_it(e): return ForgeFoes.draw_it(e)
	if WaterFoes.is_it(e): return WaterFoes.draw_it(e)
	if NightFoes.is_it(e): return NightFoes.draw_it(e)
	_face(e)
	var id: String = e.def.id
	var now := pose(e)
	var t := pic(id + e.dress + "-" + now)
	var k := big(e) * T / float(KINDS[id])
	var turn := e.rotation_face + Traps.spin(e) + PI / 2
	var way := Vector2.from_angle(e.rotation_face)
	var size := Vector2.ONE * k
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	var float_ := Vector2(5, 8) if id == "wisp" else Vector2.ZERO      # (it hangs in the air: its shadow falls farther off)
	# as the blow lands: the club comes down ahead of it, the toad flattens
	var since := Run.time - e.cast_at - e.cast_len
	if e.cast_len > 0 and since >= 0 and since < .22 and not dazed(e):
		var f := 1 - since / .22
		if id == "archer": up -= way * 3 * f
		elif id == "quaker": size *= Vector2(1 + .12 * f, 1 - .08 * f)
		else: up += way * 6 * f
	var box := Rect2(-t.get_size() / 2, t.get_size())
	Shade.drag(e, t, turn, size, Vector2(3, 4) + float_ + (up if up.length() < 10 else Vector2.ZERO), box, Rect2(), up.length() >= 10 or id == "wisp")
	if id == "wisp": MarshArt.rays(e, now, up, turn, big(e))
	e.draw_set_transform(up, turn, size)
	e.draw_texture_rect(t, box, false, COLD if e.frozen > 0 else (DAZED if e.stun > 0 else Color.WHITE))
	e.draw_set_transform(Vector2.ZERO)
	Hits.lay(t, up, turn, size)


## The fist in the air, tumbling.
static func fist(ci: CanvasItem, at: Vector2, r: float, spin: float, dress := "") -> void:
	var t := pic("pebble%s-fist" % dress)
	ci.draw_circle(at, r + 6, Color(Color(MagicData.ELEMENTS.earth.c), .25), true, -1, true)
	ci.draw_set_transform(at, spin, Vector2.ONE * T / KINDS.pebble * r / 7.0)
	ci.draw_texture(t, -t.get_size() / 2)
	ci.draw_set_transform(Vector2.ZERO)

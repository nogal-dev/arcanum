class_name Spire
extends Node2D
## The Sky Spire of our own (v0.71; the floors, numbers and texts are in SpireData). This node draws a floor and its
## pieces; the static part is the floor's ground (where you can stand, and the edges you can fall from), the wind
## (gusts through the arches in turn, sent on by vanes into windmills), the central current, waystones and falls.
## Windmills are stand-ins in Run.E (like a Trouble's), so wind magic of every form can turn them; Combat.hit_enemy
## hands their hits to mill_hit.

## What lives while you are on a floor: the wind's clock, the mills, and the ride up the current.
static var w := {}
## Set when you arrive by the current, so it can carry you on after a pause.
static var riding := false


static func T(s: String) -> String: return TranslationServer.translate(s)
static func num(zone: Zone) -> int: return int(zone.def.get("spire", 0)) if zone != null else 0
static func on(zone: Zone) -> bool: return num(zone) > 0
static func F(n: int) -> Dictionary: return SpireData.FLOORS.get(n, {})
static func at(v: Array) -> Vector2: return SpireData.C + Vector2(v[0], v[1]) * SpireData.T
static func dirv(deg: float) -> Vector2: return Vector2.from_angle(deg_to_rad(deg))
static func pillar(pl: Array) -> Vector2: return SpireData.C + dirv(pl[0]) * pl[1] * SpireData.T


## The Spire's part of the save: floors whose grille is open, the waystones woken and the last one, the vanes' turns.
static func _d() -> Dictionary:
	if not Save.d.has("spire") or not Save.d.spire is Dictionary: Save.d.spire = {}
	var s: Dictionary = Save.d.spire
	if not s.has("open"): s.open = []
	if not s.has("woken"): s.woken = []
	if not s.has("way"): s.way = {}
	if not s.has("vanes"): s.vanes = {}
	return s


static func is_open(n: int) -> bool: return _d().open.has(n)


static func vane_dir(n: int, i: int) -> int: return int(_d().vanes.get("%d:%d" % [n, i], F(n).vanes[i].dir))


# ---------------------------------------------------------------- ground and edges

## Can you stand at p? (Floor 1 is ground everywhere; up in the air, only on the ring, the turrets and the bridges.)
static func ground(zone: Zone, p: Vector2) -> bool:
	var f := F(num(zone))
	if f.is_empty() or f.get("ground", false): return true
	var q := (p - SpireData.C) / SpireData.T
	if q.length() <= f.ring.r: return true
	for t in f.get("turrets", []):
		if q.distance_to(Vector2(t.at[0], t.at[1])) <= t.r: return true
	for b in f.get("bridges", []):
		var a := Vector2(b[0][0], b[0][1])
		var c := Vector2(b[1][0], b[1][1])
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, c)) <= b[2] / 2.0: return true
	return false


## How far the velocity v may take a body at p: an axis that would carry it off the floor stops, unless it may drop.
static func gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, drop: bool) -> Vector2:
	if not on(zone) or drop or v == Vector2.ZERO or F(num(zone)).get("ground", false): return v
	var out := v
	for axis in [0, 1]:
		var d := Vector2(v.x, 0) if axis == 0 else Vector2(0, v.y)
		if d == Vector2.ZERO: continue
		if ground(zone, p + d * dt + d.normalized() * r): continue
		if axis == 0: out.x = 0
		else: out.y = 0
	return out


## Is there an edge just ahead of p, the way you are going? (For the push-and-hold, as at a cliff.)
static func at_edge(zone: Zone, p: Vector2, dir: Vector2, r: float) -> bool:
	if not on(zone) or dir == Vector2.ZERO: return false
	return not ground(zone, p + dir.normalized() * (r + 6))


static func flyer(e: Enemy) -> bool: return SpireData.FLYERS.has(e.def.id)


# ---------------------------------------------------------------- building a floor

static func build(zone: Zone) -> void:
	w = {"t": 0.0, "gi": 0, "mills": [], "ride": SpireData.RISE - SpireData.PAUSE if riding else 0.0}
	riding = false
	var n := num(zone)
	var f := F(n)
	var tall: Array = []
	var low: Array = []
	var Tz := SpireData.T
	# the Cartographer's parapets (low, open at the arches) and the pillars beside each arch (tall), from CARTO.parts
	var pa: Dictionary = art().floors[str(n)]
	_solids(pa.ring.parts, SpireData.C, tall, low)
	for i in pa.turrets.size(): _solids(pa.turrets[i].parts, at(pa.turrets[i].at), tall, low)
	for br in pa.bridges: _solids({"center": [0, 0], "solids": br.solids}, SpireData.C, tall, low)
	if f.get("ground", false):
		for b in f.get("bases", []): tall.append([SpireData.C + dirv(b[0]) * b[1] * Tz, b[2] * Tz])
		for r in f.get("rocks", []): tall.append([at(r), r[2] * Tz])
	for pl in f.get("pillars", []): tall.append([pillar(pl), SpireData.PILLAR_R * Tz])
	for v in f.get("vanes", []): low.append([at(v.at), .35 * Tz])
	if f.has("waystone"): low.append([at(f.waystone), .4 * Tz])
	for p in tall: zone.map.circles.append([p[0].x, p[0].y, p[1], Zone.TALL])
	for p in low: zone.map.circles.append([p[0].x, p[0].y, p[1], Zone.LOW])
	var view := Spire.new()
	view.name = "Spire"
	view.z_index = -10
	zone.add_child(view)


## The pieces' file (tools/carto/spire.cjs), read once.
static var _art := {}
static func art() -> Dictionary:
	if _art.is_empty(): _art = JSON.parse_string(FileAccess.get_file_as_string("res://assets/spire/spire.json"))
	return _art


## A piece's solids as circles: arcs become a chain of small circles; the shaft's curb is left out (you walk into the
## current). Piece squares are counted from its top-left corner; c is where its centre stands.
static func _solids(parts: Dictionary, c: Vector2, tall: Array, low: Array) -> void:
	var o := Vector2(parts.center[0], parts.center[1])
	var Tz := SpireData.T
	for sd in parts.solids:
		if sd.what == "curb": continue
		var out := tall if sd.kind == "tall" else low
		if sd.shape == "circle": out.append([c + (Vector2(sd.cx, sd.cy) - o) * Tz, sd.r * Tz])
		elif sd.shape == "segment":
			var p1 := c + (Vector2(sd.x1, sd.y1) - o) * Tz
			var p2 := c + (Vector2(sd.x2, sd.y2) - o) * Tz
			var kk: float = sd.thick * Tz / 2.0
			var nn := maxi(1, int(p1.distance_to(p2) / (kk * 1.2)))
			for i in nn + 1: out.append([p1.lerp(p2, float(i) / nn), kk])
		elif sd.shape == "arc":
			var cc := c + (Vector2(sd.cx, sd.cy) - o) * Tz
			var R: float = sd.r * Tz
			var k: float = sd.thick * Tz / 2.0
			var steps := maxi(2, int(deg_to_rad(sd.a1 - sd.a0) * R / (k * 1.2)) + 1)
			for i in steps + 1: out.append([cc + dirv(lerpf(sd.a0, sd.a1, float(i) / steps)) * R, k])


static func lay_mills(world: GameWorld, zone: Zone) -> void:
	if not on(zone): return
	var f := F(num(zone))
	for i in f.get("mills", []).size():
		var e := Enemy.new()
		e.team = "enemy"
		e.position = at(f.mills[i].at)
		e.r = SpireData.MILL_R * SpireData.T
		e.hp = 1e9
		e.max = 1e9
		e.sp = 0
		e.def = {"id": "mill", "name": "", "c": "#000", "r": e.r, "sp": 0, "hp": 1e9, "dmg": 0, "xp": 0, "attacks": []}
		e.lvl = 0
		e.cd = 1e9
		e.hx = e.position.x
		e.hy = e.position.y
		e.trouble = "mill%d" % i
		e.visible = false
		world.add_creature(e)
		w.mills.append({"e": e, "c": 0.0, "held": 0.0, "a": 0.0, "need": float(SpireData.WEIGHT[f.mills[i].get("weight", "light")])})


# ---------------------------------------------------------------- the wind

## The arch a gust comes through: [start, direction, length], in world units.
static func gust_line(n: int, key: String) -> Array:
	var f := F(n)
	var p := key.split(":")
	var Tz := SpireData.T
	if p[0] == "hall" or p[0] == "ring":
		var R: float = f.hall.r if p[0] == "hall" else f.ring.r
		var a: float = (f.hall.windows if p[0] == "hall" else f.ring.arches)[int(p[1])][0]
		return [SpireData.C + dirv(a) * R * Tz, -dirv(a), 2 * R * Tz]
	var t: Dictionary = f.turrets[int(p[1])]
	var ta: float = t.arches[int(p[2])][0]
	return [at(t.at) + dirv(ta) * t.r * Tz, -dirv(ta), (2 * t.r + 2) * Tz]


## The gusts blowing now, as segments [a, b]: the arch's own, cut short at a vane, and the vane's onward along its arrow.
static func streams(n: int, key: String) -> Array:
	var g := gust_line(n, key)
	var a: Vector2 = g[0]
	var b: Vector2 = a + g[1] * g[2]
	var f := F(n)
	var best := -1
	var bd := INF
	for i in f.get("vanes", []).size():
		var v := at(f.vanes[i].at)
		var c := Geometry2D.get_closest_point_to_segment(v, a, b)
		if v.distance_to(c) < .6 * SpireData.T and a.distance_to(c) < bd:
			bd = a.distance_to(c)
			best = i
	if best < 0: return [[a, b]]
	var v := at(f.vanes[best].at)
	return [[a, v], [v, v + dirv(vane_dir(n, best) * 45.0) * SpireData.VANE_REACH * SpireData.T]]


static func near_stream(p: Vector2, segs: Array, pad: float) -> Vector2:
	for s in segs:
		var c := Geometry2D.get_closest_point_to_segment(p, s[0], s[1])
		if p.distance_to(c) < SpireData.GUST_W * SpireData.T / 2.0 + pad and not _sheltered(p, s[0]):
			return (s[1] - s[0]).normalized()
	return Vector2.ZERO


## Behind a pillar, out of the wind that comes from a.
static func _sheltered(p: Vector2, a: Vector2) -> bool:
	if Run.zone == null: return false
	for pl in F(num(Run.zone)).get("pillars", []):
		if Geometry2D.segment_intersects_circle(a, p, pillar(pl), SpireData.PILLAR_R * SpireData.T * 1.3) >= 0: return true
	return false


## Now: "warn", "blow" or "" between gusts, and the gust's key.
static func phase() -> Array:
	if w.is_empty(): return ["", ""]
	var slot := SpireData.WARN + SpireData.BLOW + SpireData.GAP
	var f := F(num(Run.zone))
	var t: float = fmod(w.t, slot)
	var key: String = f.gusts[int(w.t / slot) % f.gusts.size()]
	return ["warn" if t < SpireData.WARN else ("blow" if t < SpireData.WARN + SpireData.BLOW else ""), key]


static func mill_hit(e: Enemy, el: String, form := "") -> void:
	if el != "wind": return
	for m in w.get("mills", []):
		if m.e != e: continue
		if form in SpireData.HELD_FORMS: m.held = .35
		elif Run.time - float(m.get("last", -9.0)) > SpireData.BLOW_GAP:
			# one cast is one blow, however many times its splash or blast touches the mill
			m.last = Run.time
			m.c = minf(SpireData.MOMENTUM_MAX, m.c + float(SpireData.IMPULSE.get(form, .6)))


## Is the mill turning hard enough to work?
static func turning(m: Dictionary) -> bool:
	return m.c >= m.need


static func turn_vane(i: int) -> void:
	var n := num(Run.zone)
	_d().vanes["%d:%d" % [n, i]] = (vane_dir(n, i) + 1) % 8
	Save.save()


static func near_vane(zone: Zone, p: Vector2) -> int:
	var f := F(num(zone))
	for i in f.get("vanes", []).size():
		if p.distance_to(at(f.vanes[i].at)) < SpireData.NEAR: return i
	return -1


# ---------------------------------------------------------------- each frame

static func update(world: GameWorld, dt: float) -> void:
	var zone := world.zone
	if not on(zone) or w.is_empty(): return
	var n := num(zone)
	var f := F(n)
	var P := world.player
	w.t += dt
	var ph := phase()
	var segs: Array = streams(n, ph[1]) if ph[0] == "blow" else []
	# the gust pushes whoever stands in it, and turns the mills it reaches
	# (the shaft is sheltered: in the rising current the gusts don't reach you)
	var calm := func(p: Vector2) -> bool: return p.distance_to(SpireData.C) < f.shaft * SpireData.T
	if not segs.is_empty():
		var d := near_stream(P.position, segs, P.r) if not calm.call(P.position) else Vector2.ZERO
		if d != Vector2.ZERO:
			P.kx += d.x * SpireData.GUST_PUSH * dt
			P.ky += d.y * SpireData.GUST_PUSH * dt
		for e: Enemy in Run.E:
			if e.trouble != "" or e.hp <= 0: continue
			var de := near_stream(e.position, segs, e.r) if not calm.call(e.position) else Vector2.ZERO
			if de != Vector2.ZERO:
				e.kx += de.x * SpireData.GUST_PUSH * dt
				e.ky += de.y * SpireData.GUST_PUSH * dt
	var going := 0
	for m: Dictionary in w.mills:
		if not segs.is_empty() and near_stream(m.e.position, segs, m.e.r) != Vector2.ZERO: m.c = SpireData.MOMENTUM_MAX
		if m.held > 0:
			m.held -= dt
			m.c = minf(SpireData.MOMENTUM_MAX, m.c + SpireData.HELD * dt)
		m.c = maxf(0, m.c - SpireData.DECAY * dt)
		# it turns as fast as its momentum allows: a heavy mill a single ball moved turns once, slowly, and stops
		m.a += dt * 9.0 * minf(1.0, m.c / m.need)
		if turning(m): going += 1
	if going >= int(f.get("need", 1)) and not is_open(n):
		_d().open.append(n)
		Run.toast(T(SpireData.OPENED), Color("#cfe9ff"))
		Run.ring(SpireData.C.x, SpireData.C.y, f.shaft * SpireData.T, "#cfe9ff", .6)
		Save.save()
	# creatures that walk are thrown off the edges; flyers never fall
	for e: Enemy in Run.E:
		if e.trouble == "" and e.hp > 0 and e.tier != "boss" and not flyer(e) and not ground(zone, e.position):
			e.hp = 0
			Run.txt(e.x, e.y - 20, T("Fell"), Color("#dfe9ee"))
	# waystones
	if f.has("waystone") and P.position.distance_to(at(f.waystone)) < SpireData.NEAR * 1.4:
		var way: Dictionary = _d().way
		if way.get("zone", "") != zone.id or not _d().woken.has(zone.id):
			if not _d().woken.has(zone.id):
				Run.toast(T(SpireData.WAYSTONE), Color("#cfe9ff"))
				_d().woken.append(zone.id)
			var wp := at(f.waystone) + Vector2(0, SpireData.T)
			_d().way = {"zone": zone.id, "x": wp.x, "y": wp.y}
			Save.save()
	# you fell off
	if not ground(zone, P.position):
		_fall(world)
		return
	# the current: stand still in an open shaft and it lifts you to the floor above
	if is_open(n) and P.position.distance_to(SpireData.C) < f.shaft * SpireData.T - 8 and P.move == Vector2.ZERO:
		w.ride += dt
		if w.ride >= SpireData.RISE: _rise(world)
	else: w.ride = 0.0


static func _rise(world: GameWorld) -> void:
	var up := F(num(world.zone) + 1)
	riding = true
	if up.is_empty():
		riding = false
		world.enter_zone(SpireData.ABOVE.zone, Vector2(SpireData.ABOVE.x, SpireData.ABOVE.y))
	else: world.enter_zone(up.zone, SpireData.C)


static func _fall(world: GameWorld) -> void:
	var P := world.player
	var n := num(world.zone)
	var to := n - 1
	while to > 1 and not _stands(to, P.position): to -= 1
	var p := P.position
	var dmg: float = SpireData.FALL[clampi(n - to, 0, SpireData.FALL.size() - 1)] * P.max
	world.enter_zone(F(to).zone, p)
	# not inside a wall or a rock where you land
	var z := world.zone
	for k in 24:
		if not z.bad_step(P.position, P.r): break
		P.position = p + dirv(k * 47.0) * (8 + k * 6)
	P.hp = maxf(1, P.hp - dmg)
	Run.txt(P.x, P.y - 18, str(roundi(dmg)), Color("#ff8080"))
	Run.ring(P.x, P.y, 46, Color("#c8b89a"), .4)
	Run.shake = maxf(Run.shake, 8.0)
	Run.toast(T(SpireData.FELL), Color("#dfe9ee"))


## Is there floor at p on floor n? (Without a zone: the same test on the floor's table.)
static func _stands(n: int, p: Vector2) -> bool:
	var f := F(n)
	if f.is_empty() or f.get("ground", false): return true
	var q := (p - SpireData.C) / SpireData.T
	if q.length() <= f.ring.r: return true
	for t in f.get("turrets", []):
		if q.distance_to(Vector2(t.at[0], t.at[1])) <= t.r: return true
	return false


## Where you wake after falling in a fight here: the last waystone you woke, if it is in the Spire.
static func waystone_back(zone_id: String) -> Dictionary:
	if not zone_id.begins_with("spire"): return {}
	return _d().way


# ---------------------------------------------------------------- drawing (until the Cartographer's pieces come)

const STONE := Color("#a59c8c")
const STONE_D := Color("#6f685d")
const BRONZE := Color("#b58a4a")
const SKY := Color("#9cc3e6")
const AIR := Color("#e6f3ff")


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	var zone: Zone = get_parent()
	if zone != Run.zone: return  # a floor you just left, waiting to be freed
	var n := num(zone)
	var f := F(n)
	var Tz := SpireData.T
	var C := SpireData.C
	var pa: Dictionary = art().floors[str(n)]
	if f.get("ground", false):
		draw_rect(Rect2(Vector2.ZERO, zone.size), Color("#4a4136"))
		for gx in range(0, int(zone.size.x), 96):
			for gy in range(0, int(zone.size.y), 96):
				var h := sin(gx * 12.9898 + gy * 78.233) * 43758.5453
				var fr := h - floorf(h)
				if fr < .4: draw_circle(Vector2(gx + fr * 80, gy + fmod(fr * 97, 1) * 80), 3, Color("#5a5044"))
		for r in f.get("rocks", []):
			draw_circle(at(r) + Vector2(6, 8), r[2] * Tz, Color(0, 0, 0, .3))
			draw_circle(at(r), r[2] * Tz, Color("#6f665a"))
		for b in f.bases:
			var bc: Vector2 = C + dirv(b[0]) * b[1] * Tz
			draw_circle(bc + Vector2(8, 10), b[2] * Tz, Color(0, 0, 0, .3))
			draw_circle(bc, b[2] * Tz, STONE_D)
			draw_arc(bc, b[2] * Tz, 0, TAU, 48, Color("#4f4a42"), 6)
		_pic(pa.ring.file, C)
	else:
		# the sea of clouds far below, drifting slower than the tower (it is a long way down)
		draw_rect(Rect2(Vector2.ZERO, zone.size), SKY)
		# the Cartographer's field of clouds (v966), as big as the floor and never repeating, swaying a little
		var cf: Dictionary = art().clouds
		var cl := _tex(cf.file)
		var k: float = zone.size.x / cl.get_width() * 1.08
		var sway := Vector2(sin(Run.time * .05), cos(Run.time * .037)) * Tz * 1.5
		draw_set_transform(zone.size / 2 + sway, 0, Vector2.ONE * k)
		draw_texture(cl, -Vector2(cl.get_width(), cl.get_height()) / 2)
		draw_set_transform(Vector2.ZERO)
		var shadow := Vector2(28, 40)
		draw_circle(C + shadow, f.ring.r * Tz, Color(0, 0, 0, .22))
		for t in f.get("turrets", []): draw_circle(at(t.at) + shadow, t.r * Tz, Color(0, 0, 0, .22))
		for br in pa.bridges: draw_line(at(br.path[0]) + shadow, at(br.path[1]) + shadow, Color(0, 0, 0, .22), float(br.w) * Tz)
		_pic(pa.ring.file, C)
		for t in pa.turrets: _pic(t.file, at(t.at))
		# the bridges (v966) over the rings' rims: their decks tuck into the rings, so the curve doesn't cut them
		for br in pa.bridges: _pic(br.file, C + Vector2(br.x, br.y) * Tz, false)
	# the shaft: the Cartographer's bronze grille, or the current rising through it
	_pic(art().grille.open if is_open(n) else art().grille.closed, C)
	if not is_open(n) and not w.get("mills", []).is_empty():
		# not open yet: it lifts as far as the mills drive it and falls shut again (one ball on a heavy mill: a creak)
		var drive := 0.0
		for m in w.mills: drive += minf(1.0, m.c / m.need)
		drive /= maxf(1, int(f.get("need", 1)))
		if drive > .05: draw_texture_rect(_tex(art().grille.open), Rect2(C - Vector2.ONE * f.shaft * Tz - Vector2.ONE * Tz * .5, Vector2.ONE * (f.shaft * 2 + 1) * Tz), false, Color(1, 1, 1, minf(.8, drive * .8)))
	if is_open(n):
		for k in 4:
			var a := Run.time * 2.2 + k * TAU / 4
			draw_arc(C, f.shaft * Tz * (.35 + .14 * k), a, a + 1.6, 24, Color(1, 1, 1, .35), 3, true)
	for pl in f.get("pillars", []):
		var pc := pillar(pl)
		_pic(art().column.standing, pc)
	# waystone
	if f.has("waystone"): _pic(art().waystone.awake if _d().woken.has(zone.id) else art().waystone.dormant, at(f.waystone))
	# vanes and mills: the Cartographer's bases, with the arrow and the blades turned here
	for i in f.get("vanes", []).size():
		var vp := at(f.vanes[i].at)
		_pic(art().vane.base, vp)
		_pic(art().vane.arrow, vp, true, deg_to_rad(vane_dir(n, i) * 45.0))
		if Run.talk_to == "vane:%d" % i:
			Look.wtext(self, Look.BODY, 14, tr(SpireData.VANE_TURN).format({"key": Controls.prompt("interact")}), vp + Vector2(0, -34), Color("#ffd76a"))
	for m in w.get("mills", []):
		var mp: Vector2 = m.e.position
		_pic(art().mill.base, mp)
		_pic(art().mill.blades, mp, true, m.a)
	# the gust: a warning of faint lines, then the wind itself
	var ph := phase()
	if ph[0] != "":
		var segs := streams(n, ph[1])
		for s in segs:
			var a: Vector2 = s[0]
			var b: Vector2 = s[1]
			var dir := (b - a).normalized()
			var L := a.distance_to(b)
			for k in 3:
				var o := dir.orthogonal() * (k - 1) * Tz * .6
				if ph[0] == "warn": draw_dashed_line(a + o, b + o, Color(1, 1, 1, .35), 2, 14)
				else:
					var t0 := fmod(Run.time * 900 + k * 130, L)
					draw_line(a + o + dir * t0, a + o + dir * minf(L, t0 + 140), Color(1, 1, 1, .85), 3, true)


static var _texs := {}
static func _tex(file: String) -> Texture2D:
	if not _texs.has(file): _texs[file] = load("res://assets/spire/" + file)
	return _texs[file]


## A piece's picture at the Cartographer's 70 px a square, scaled to the game's: centred on p, or from its top-left.
func _pic(file: String, p: Vector2, centred := true, turn := 0.0) -> void:
	var t := _tex(file)
	var k := SpireData.T / 70.0
	var sz := Vector2(t.get_width(), t.get_height())
	draw_set_transform(p, turn, Vector2.ONE * k)
	draw_texture(t, -sz / 2 if centred else Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)

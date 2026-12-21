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
	if f.get("ground", false):
		# the hall's wall: tall, open at the door; the windows are low sills the wind blows over
		var h: Dictionary = f.hall
		_chain(tall, SpireData.C, h.r * Tz, [h.door] + h.windows, .55)
		for wd in h.windows: _chain(low, SpireData.C, h.r * Tz, [], .45, wd[0], wd[1])
		for b in f.get("bases", []): tall.append([SpireData.C + dirv(b[0]) * b[1] * Tz, b[2] * Tz])
		for r in f.get("rocks", []): tall.append([at(r), r[2] * Tz])
	else:
		# the parapet: low, open at the arches and where the bridges leave
		_chain(low, SpireData.C, (f.ring.r - .3) * Tz, f.ring.arches + f.get("ring_gaps", []), .35)
		for t in f.get("turrets", []): _chain(low, at(t.at), (t.r - .3) * Tz, t.arches + t.gaps, .35)
	for pl in f.get("pillars", []): tall.append([pillar(pl), SpireData.PILLAR_R * Tz])
	for v in f.get("vanes", []): low.append([at(v.at), .35 * Tz])
	if f.has("waystone"): low.append([at(f.waystone), .4 * Tz])
	for p in tall: zone.map.circles.append([p[0].x, p[0].y, p[1], Zone.TALL])
	for p in low: zone.map.circles.append([p[0].x, p[0].y, p[1], Zone.LOW])
	var view := Spire.new()
	view.name = "Spire"
	view.z_index = -10
	zone.add_child(view)


## Circles of radius k squares along a circle of radius R at c, leaving out the gaps [[angle, width in squares]];
## with only (a, width), just that arc.
static func _chain(out: Array, c: Vector2, R: float, gaps: Array, k: float, only := -1.0, only_w := 0.0) -> void:
	var step := k * SpireData.T * 1.4
	var n := maxi(8, int(TAU * R / step))
	for i in n:
		var a := i * 360.0 / n
		var arc := func(g0: float, gw: float) -> bool: return absf(wrapf(a - g0, -180, 180)) * PI / 180 * R < gw * SpireData.T / 2.0
		if only >= 0:
			if not arc.call(only, only_w): continue
		elif gaps.any(func(g): return arc.call(g[0], g[1])): continue
		out.append([c + dirv(a) * R, k * SpireData.T])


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
		w.mills.append({"e": e, "spin": 0.0, "a": 0.0})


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


static func mill_hit(e: Enemy, el: String) -> void:
	if el != "wind": return
	for m in w.get("mills", []):
		if m.e == e: m.spin = maxf(m.spin, SpireData.MILL_HIT)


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
	var turning := 0
	for m in w.mills:
		if not segs.is_empty() and near_stream(m.e.position, segs, m.e.r) != Vector2.ZERO: m.spin = maxf(m.spin, SpireData.MILL_HOLD)
		m.spin = maxf(0, m.spin - dt)
		m.a += dt * (9.0 if m.spin > 0 else 0.0)
		if m.spin > 0: turning += 1
	if turning >= int(f.get("need", 1)) and not is_open(n):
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
		draw_circle(C, f.hall.r * Tz, STONE)
		_tiles(C, f.hall.r * Tz)
		for b in f.bases:
			var bc: Vector2 = C + dirv(b[0]) * b[1] * Tz
			draw_circle(bc + Vector2(8, 10), b[2] * Tz, Color(0, 0, 0, .3))
			draw_circle(bc, b[2] * Tz, STONE_D)
			draw_arc(bc, b[2] * Tz, 0, TAU, 48, Color("#4f4a42"), 6)
		_wall(C, f.hall.r * Tz, [f.hall.door] + f.hall.windows, Color("#5d564c"), Tz * .9)
		for wd in f.hall.windows: _arc_w(C, f.hall.r * Tz, wd[0], wd[1], Color("#8a8274"), Tz * .5)
	else:
		draw_rect(Rect2(Vector2.ZERO, zone.size), SKY)
		# clouds far below, drifting
		for i in 26:
			var h := sin(i * 91.7) * 43758.5453
			var fr := h - floorf(h)
			var cp := Vector2(fmod(fr * 5000 + Run.time * 12, zone.size.x + 600) - 300, fmod(fr * 7919, zone.size.y))
			draw_circle(cp, 120 + fr * 160, Color(1, 1, 1, .35))
			draw_circle(cp + Vector2(110, 30), 90 + fr * 90, Color(1, 1, 1, .3))
		var shadow := Vector2(28, 40)
		draw_circle(C + shadow, f.ring.r * Tz, Color(0, 0, 0, .25))
		for t in f.get("turrets", []): draw_circle(at(t.at) + shadow, t.r * Tz, Color(0, 0, 0, .25))
		for b in f.get("bridges", []): _bridge(b, shadow, Color(0, 0, 0, .25))
		draw_circle(C, f.ring.r * Tz, STONE)
		_tiles(C, f.ring.r * Tz)
		for t in f.get("turrets", []):
			draw_circle(at(t.at), t.r * Tz, STONE)
			_tiles(at(t.at), t.r * Tz)
		for b in f.get("bridges", []): _bridge(b, Vector2.ZERO, STONE.darkened(.08))
		_wall(C, (f.ring.r - .3) * Tz, f.ring.arches + f.get("ring_gaps", []), STONE_D, Tz * .45)
		for t in f.get("turrets", []): _wall(at(t.at), (t.r - .3) * Tz, t.arches + t.gaps, STONE_D, Tz * .45)
	# the shaft: a bronze grille, or the current rising through it
	var sr: float = f.shaft * Tz
	if is_open(n):
		draw_circle(C, sr, AIR)
		for k in 6:
			var a := Run.time * 2.2 + k * TAU / 6
			draw_arc(C, sr * (.3 + .12 * k), a, a + 2.2, 24, Color("#9cc7ef", .8), 3, true)
	else:
		draw_circle(C, sr, Color("#2a2620"))
		for k in range(-4, 5):
			var o := k * sr / 5.0
			var hw := sqrt(maxf(0, sr * sr - o * o))
			draw_line(C + Vector2(o, -hw), C + Vector2(o, hw), BRONZE, 4)
			draw_line(C + Vector2(-hw, o), C + Vector2(hw, o), BRONZE, 4)
	draw_arc(C, sr, 0, TAU, 48, Color("#857b6c"), 8)
	for pl in f.get("pillars", []):
		var pc := pillar(pl)
		draw_circle(pc + Vector2(10, 14), SpireData.PILLAR_R * Tz, Color(0, 0, 0, .3))
		draw_circle(pc, SpireData.PILLAR_R * Tz, Color("#c8c0b0"))
		draw_arc(pc, SpireData.PILLAR_R * Tz, 0, TAU, 24, STONE_D, 4)
	# waystone
	if f.has("waystone"):
		var wp := at(f.waystone)
		var awake: bool = _d().woken.has(zone.id)
		draw_circle(wp + Vector2(4, 6), 18, Color(0, 0, 0, .3))
		draw_circle(wp, 18, Color("#c9c3b4"))
		var g := .55 + .35 * sin(Run.time * 2) if awake else .25
		draw_arc(wp, 9, -2.6, 1.4, 16, Color("#8fd0ff", g), 3, true)
		draw_arc(wp + Vector2(3, 2), 5, 0.5, 4.2, 12, Color("#8fd0ff", g), 2, true)
	# vanes and mills
	for i in f.get("vanes", []).size():
		var vp := at(f.vanes[i].at)
		draw_circle(vp, 12, BRONZE.darkened(.3))
		var d := dirv(vane_dir(n, i) * 45.0)
		draw_line(vp - d * 14, vp + d * 22, BRONZE, 5, true)
		draw_colored_polygon(PackedVector2Array([vp + d * 30, vp + d * 18 + d.orthogonal() * 8, vp + d * 18 - d.orthogonal() * 8]), BRONZE)
		if Run.talk_to == "vane:%d" % i:
			Look.wtext(self, Look.BODY, 14, tr(SpireData.VANE_TURN).format({"key": Controls.prompt("interact")}), vp + Vector2(0, -34), Color("#ffd76a"))
	for m in w.get("mills", []):
		var mp: Vector2 = m.e.position
		draw_circle(mp + Vector2(6, 8), SpireData.MILL_R * Tz, Color(0, 0, 0, .3))
		draw_circle(mp, SpireData.MILL_R * Tz * .8, Color("#8a8070"))
		for k in 4:
			var bd := Vector2.from_angle(m.a + k * PI / 2)
			draw_line(mp, mp + bd * Tz * 1.3, Color("#e9e2d0"), 9, true)
		draw_circle(mp, 7, BRONZE)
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


func _tiles(c: Vector2, R: float) -> void:
	for k in range(1, int(R / SpireData.T / 3) + 1):
		draw_arc(c, k * 3 * SpireData.T, 0, TAU, 64, STONE.darkened(.12), 2)
	for k in 16:
		var d := dirv(k * 22.5)
		draw_line(c + d * 2 * SpireData.T, c + d * R, STONE.darkened(.1), 2)


func _wall(c: Vector2, R: float, gaps: Array, col: Color, width: float) -> void:
	var n := 180
	for i in n:
		var a0 := i * 360.0 / n
		var a1 := (i + 1) * 360.0 / n
		var mid := (a0 + a1) / 2
		if gaps.any(func(g): return absf(wrapf(mid - g[0], -180, 180)) * PI / 180 * R < g[1] * SpireData.T / 2.0): continue
		draw_arc(c, R, deg_to_rad(a0), deg_to_rad(a1), 3, col, width)


func _arc_w(c: Vector2, R: float, a: float, wsq: float, col: Color, width: float) -> void:
	var half := wsq * SpireData.T / 2.0 / R
	draw_arc(c, R, deg_to_rad(a) - half, deg_to_rad(a) + half, 8, col, width)


func _bridge(b: Array, off: Vector2, col: Color) -> void:
	var a := at(b[0]) + off
	var c := at(b[1]) + off
	draw_line(a, c, col, b[2] * SpireData.T)

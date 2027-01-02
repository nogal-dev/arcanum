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
	if not s.has("draws"): s.draws = []
	if not s.has("doors"): s.doors = []
	return s


static func lowered(n: int, i: int) -> bool: return _d().draws.has("%d:%d" % [n, i])
static func door_open(n: int, i: int) -> bool: return _d().doors.has("%d:%d" % [n, i])


static func is_open(n: int) -> bool: return _d().open.has(n)


static func vane_dir(n: int, i: int) -> int: return int(_d().vanes.get("%d:%d" % [n, i], F(n).vanes[i].dir))


# ---------------------------------------------------------------- ground and edges

## Can you stand at p? (Floor 1 is ground everywhere; up in the air, only on the ring, the turrets and the bridges.)
static func ground(zone: Zone, p: Vector2) -> bool:
	return _stands(num(zone), p, true)


## How far the velocity v may take a body at p: an axis that would carry it off the floor stops, unless it may drop.
static func gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, drop: bool) -> Vector2:
	if not on(zone) or v == Vector2.ZERO or F(num(zone)).get("ground", false): return v
	if drop: return v if not _shut_door(num(zone), p + v * dt, r) else Vector2.ZERO
	var out := v
	var n := num(zone)
	for axis in [0, 1]:
		var d := Vector2(v.x, 0) if axis == 0 else Vector2(0, v.y)
		if d == Vector2.ZERO: continue
		if ground(zone, p + d * dt + d.normalized() * r) and not _shut_door(n, p + d * dt, r): continue
		if axis == 0: out.x = 0
		else: out.y = 0
	return out


## Is there an edge just ahead of p, the way you are going? (For the push-and-hold, as at a cliff.)
static func at_edge(zone: Zone, p: Vector2, dir: Vector2, r: float) -> bool:
	if not on(zone) or dir == Vector2.ZERO: return false
	return not ground(zone, p + dir.normalized() * (r + 6))


static func flyer(e: Enemy) -> bool: return SpireData.FLYERS.has(e.def.id) and not Auras.down(e)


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
	if pa.has("ring"): _solids(pa.ring.parts, SpireData.C, tall, low)
	if pa.has("summit"): _solids(pa.summit.parts, SpireData.C, tall, low)
	for i in pa.turrets.size(): _solids(pa.turrets[i].parts, at(pa.turrets[i].at), tall, low)
	for br in pa.bridges: _solids({"center": [0, 0], "solids": br.solids}, SpireData.C, tall, low)
	for b in f.get("bells", []): _solids({"center": [1, 1], "solids": art().bell.solids}, at(b.at), tall, low)
	if f.has("rod"): tall.append([at(f.rod.at), .35 * Tz])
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
		var shape: String = sd.get("shape", "rect")
		if shape == "rect": out.append([c + (Vector2(sd.x + sd.w / 2.0, sd.y + sd.h / 2.0) - o) * Tz, maxf(sd.w, sd.h) / 2.0 * Tz])
		elif shape == "circle": out.append([c + (Vector2(sd.cx, sd.cy) - o) * Tz, sd.r * Tz])
		elif shape == "segment":
			var p1 := c + (Vector2(sd.x1, sd.y1) - o) * Tz
			var p2 := c + (Vector2(sd.x2, sd.y2) - o) * Tz
			var kk: float = sd.thick * Tz / 2.0
			var nn := maxi(1, int(p1.distance_to(p2) / (kk * 1.2)))
			for i in nn + 1: out.append([p1.lerp(p2, float(i) / nn), kk])
		elif shape == "arc":
			var cc := c + (Vector2(sd.cx, sd.cy) - o) * Tz
			var R: float = sd.r * Tz
			var k: float = sd.thick * Tz / 2.0
			var steps := maxi(2, int(deg_to_rad(sd.a1 - sd.a0) * R / (k * 1.2)) + 1)
			for i in steps + 1: out.append([cc + dirv(lerpf(sd.a0, sd.a1, float(i) / steps)) * R, k])


## The things magic can strike here, as stand-ins in Run.E: mills, bells, the lightning rod.
static func lay_mills(world: GameWorld, zone: Zone) -> void:
	if not on(zone): return
	var f := F(num(zone))
	w.bells = []
	w.tune = {"i": 0, "t": 1.5, "play": -1.0, "slot": -1}
	for i in f.get("mills", []).size():
		var e := _stand_in(world, at(f.mills[i].at), SpireData.MILL_R, "mill%d" % i)
		w.mills.append({"e": e, "c": 0.0, "held": 0.0, "a": 0.0, "need": float(SpireData.WEIGHT[f.mills[i].get("weight", "light")]), "opens": f.mills[i].get("opens", "")})
	for i in f.get("bells", []).size():
		w.bells.append({"e": _stand_in(world, at(f.bells[i].at), SpireData.BELL_R, "bell%d" % i), "swing": 0.0, "last": -9.0, "slot": -1, "dull": false})
	if f.has("rod"): w.rod = _stand_in(world, at(f.rod.at), .6, "rod0")


static func _stand_in(world: GameWorld, p: Vector2, r: float, what: String) -> Enemy:
		var e := Enemy.new()
		e.team = "enemy"
		e.position = p
		e.r = r * SpireData.T
		e.hp = 1e9
		e.max = 1e9
		e.sp = 0
		e.def = {"id": what, "name": "", "c": "#000", "r": e.r, "sp": 0, "hp": 1e9, "dmg": 0, "xp": 0, "attacks": []}
		e.lvl = 0
		e.cd = 1e9
		e.hx = e.position.x
		e.hy = e.position.y
		e.trouble = what
		e.visible = false
		world.add_creature(e)
		return e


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
	if f.get("gusts", []).is_empty(): return ["", ""]
	var t: float = fmod(w.t, slot)
	var key: String = f.gusts[int(w.t / slot) % f.gusts.size()]
	return ["warn" if t < SpireData.WARN else ("blow" if t < SpireData.WARN + SpireData.BLOW else ""), key]


## Magic on one of the Spire's stand-ins.
static func hit(e: Enemy, el: String, form := "") -> void:
	if e.trouble.begins_with("mill"): mill_hit(e, el, form)
	elif e.trouble.begins_with("bell"):
		if el == "wind": ring_bell(int(e.trouble.substr(4)))
	elif e.trouble == "rod0" and el == "lightning": strike_rod()


static func is_stand_in(e: Enemy) -> bool:
	return e.trouble.begins_with("mill") or e.trouble.begins_with("bell") or e.trouble == "rod0"


static func mill_hit(e: Enemy, el: String, form := "") -> void:
	if el != "wind": return
	for m in w.get("mills", []):
		if m.e != e: continue
		if form in SpireData.HELD_FORMS: m.held = .35
		elif Run.time - float(m.get("last", -9.0)) > SpireData.BLOW_GAP:
			# one cast is one blow, however many times its splash or blast touches the mill
			m.last = Run.time
			m.c = minf(SpireData.MOMENTUM_MAX, m.c + float(SpireData.IMPULSE.get(form, .6)))


## The lightning rod: it opens the hidden room for good (a secret for whoever comes back with lightning).
static func strike_rod() -> void:
	var n := num(Run.zone)
	var di: int = F(n).rod.door
	if door_open(n, di): return
	_d().doors.append("%d:%d" % [n, di])
	var rp := at(F(n).rod.at)
	Run.ring(rp.x, rp.y, 60, "#9fd8ff", .5)
	Run.shake = maxf(Run.shake, 5.0)
	Sound.play("thunder")
	Sound.play("rod", rp)
	Run.toast(T(SpireData.ROD_STRUCK), Color("#9fd8ff"))
	Save.save()


## A bell rings: right in the tune, it goes on; wrong, the tune falls apart and starts again.
static func ring_bell(b: int) -> void:
	var n := num(Run.zone)
	var f := F(n)
	var bl: Dictionary = w.bells[b]
	if Run.time - bl.last < SpireData.BLOW_GAP: return
	bl.last = Run.time
	bl.swing = 1.0
	if is_open(n):
		ding(b)
		return
	var tn: Dictionary = w.tune
	if tn.play >= 0: tn.play = -1.0  # you play over the tower's own tune: it stops to listen
	if f.tune[tn.i] == b: tn.i += 1
	elif f.tune[0] == b: tn.i = 1
	else:
		if tn.i > 0: Run.toast(T(SpireData.OUT_OF_TUNE), Color("#c9b98a"))
		tn.i = 0
		bl.dull = true
	ding(b, bl.dull)
	if tn.i >= f.tune.size():
		_d().open.append(n)
		_opened_sound()
		Run.toast(T(SpireData.TO_SUMMIT), Color("#cfe9ff"))
		Run.ring(SpireData.C.x, SpireData.C.y, f.shaft * SpireData.T, "#cfe9ff", .6)
		Save.save()


## A bell's note (a wrong one rings dull and a little flat).
static func ding(b: int, dull := false) -> void:
	Sound.play("bell", w.bells[b].e.position, -5.0 if dull else 0.0, SoundData.BELL_PITCH[b] * (.94 if dull else 1.0))


## The grille sliding open and its latch.
static func _opened_sound() -> void:
	Sound.play("grille", SpireData.C)
	Sound.play("latch", SpireData.C)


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
	# the rod's small sign to whoever comes close: sparks climb it
	w.whisper = maxf(0, float(w.get("whisper", 0.0)) - dt)
	if f.has("rod") and w.whisper <= 0 and not door_open(n, f.rod.door) and P.position.distance_to(at(f.rod.at)) < ForgeData.WHISPER_REACH:
		w.whisper = ForgeData.WHISPER
		var rp := at(f.rod.at)
		for sd in [-1, 1]: ConjureFX.whisper("lightning", rp + Vector2(sd * 34, 40), rp)
	var ph := phase()
	_sounds(n, ph)
	var segs: Array = streams(n, ph[1]) if ph[0] == "blow" else []
	# the gust pushes whoever stands in it, and turns the mills it reaches
	# (the shaft is sheltered: in the rising current the gusts don't reach you)
	var calm := func(p: Vector2) -> bool: return p.distance_to(SpireData.C) < float(f.shaft) * SpireData.T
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
		# it turns as fast as its momentum allows: a heavy mill a single orb moved turns once, slowly, and stops
		var a0: float = m.a
		m.a += dt * 9.0 * minf(1.0, m.c / m.need)
		if int(m.a / 3.0) != int(a0 / 3.0): Sound.play("creak", m.e.position, 0.0, .8 if m.need > 2 else 1.0)
		if not turning(m): continue
		var op: String = m.opens
		if op.begins_with("draw:"):
			var di := int(op.substr(5))
			if not lowered(n, di):
				_d().draws.append("%d:%d" % [n, di])
				var dp := at(f.draws[di].at)
				Run.ring(dp.x, dp.y, 80, "#e8dcc0", .5)
				Run.shake = maxf(Run.shake, 4.0)
				Sound.play("drawbridge", dp)
				Run.toast(T(SpireData.DRAW_DOWN), Color("#e8dcc0"))
				Save.save()
		else: going += 1
	if f.has("bells"): _bells(f, segs, dt)
	if not f.has("tune") and f.has("mills") and going >= int(f.get("need", 1)) and not is_open(n):
		_d().open.append(n)
		_opened_sound()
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
				Sound.play("waystone", at(f.waystone))
				Run.toast(T(SpireData.WAYSTONE), Color("#cfe9ff"))
				_d().woken.append(zone.id)
			var wp := at(f.waystone) + Vector2(0, SpireData.T)
			_d().way = {"zone": zone.id, "x": wp.x, "y": wp.y}
			Save.save()
	# you fell off
	if not ground(zone, P.position):
		_fall(world)
		return
	# the summit: stand still where the current set you down and it takes you back down
	if f.has("summit"):
		if P.position.distance_to(at(f.summit.arrive)) < 1.5 * SpireData.T and P.move == Vector2.ZERO and not Run.E.any(func(e: Enemy) -> bool: return e.tier == "boss" and e.hp > 0):
			w.ride += dt
			if w.ride >= SpireData.RISE + 1.0: _descend(world)
		else: w.ride = 0.0
		return
	# the current: stand still in an open shaft and it lifts you to the floor above
	if is_open(n) and P.position.distance_to(SpireData.C) < f.shaft * SpireData.T - 8 and P.move == Vector2.ZERO:
		w.ride += dt
		if w.ride >= SpireData.RISE: _rise(world)
	else: w.ride = 0.0


## The belfry each frame: the wind rings the bells it reaches (once a gust), the bells swing down, and the tower plays
## its tune now and then until you have rung it.
static func _bells(f: Dictionary, segs: Array, dt: float) -> void:
	var slot := int(w.t / (SpireData.WARN + SpireData.BLOW + SpireData.GAP))
	for b in w.bells.size():
		var bl: Dictionary = w.bells[b]
		bl.swing = maxf(0, bl.swing - dt * .6)
		if bl.swing <= 0: bl.dull = false
		if not segs.is_empty() and bl.slot != slot and near_stream(bl.e.position, segs, bl.e.r) != Vector2.ZERO:
			bl.slot = slot
			ring_bell(b)
	if is_open(num(Run.zone)): return
	var tn: Dictionary = w.tune
	if tn.play >= 0:
		var k := int(tn.play / SpireData.NOTE)
		tn.play += dt
		var k2 := int(tn.play / SpireData.NOTE)
		if k2 != k and k2 - 1 < f.tune.size():
			w.bells[f.tune[k2 - 1]].swing = 1.0
			ding(f.tune[k2 - 1])
		if k2 > f.tune.size(): tn.play = -1.0
	else:
		tn.t -= dt
		if tn.t <= 0 and tn.i == 0:
			tn.t = SpireData.TUNE_EVERY
			tn.play = 0.0


## The Spire's sound each frame: the wind always, the current while it carries you, a gust's whistle as it gathers
## at its arch and its rush as it blows.
static func _sounds(n: int, ph: Array) -> void:
	Sound.loop("spire_wind", "wind_loop", true)
	Sound.loop("spire_current", "current", w.get("ride", 0.0) > .2)
	var now := "%s|%s" % [ph[0], ph[1]]
	if now == w.get("heard", ""): return
	w.heard = now
	if ph[0] == "": return
	var g := gust_line(n, ph[1])
	Sound.play("gust_warn" if ph[0] == "warn" else "gust", g[0])


static func _rise(world: GameWorld) -> void:
	var up := F(num(world.zone) + 1)
	riding = not up.has("summit")
	world.enter_zone(up.zone, at(up.summit.arrive) if up.has("summit") else SpireData.C)


## From the summit, the current carries you back down to the hall, beside its shaft.
static func _descend(world: GameWorld) -> void:
	riding = false
	world.enter_zone(F(1).zone, SpireData.C + Vector2(0, (F(1).shaft + 2) * SpireData.T))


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
	Sound.play("fall")
	Run.toast(T(SpireData.FELL), Color("#dfe9ee"))


## Is there floor at p on floor n? Rings, turrets, the summit, lowered drawbridges, and (unless only the solid
## platforms count, as for where a fall lands) the bridges.
static func _stands(n: int, p: Vector2, bridges := false) -> bool:
	var f := F(n)
	if f.is_empty() or f.get("ground", false): return true
	var q := (p - SpireData.C) / SpireData.T
	if f.has("ring") and q.length() <= f.ring.r: return true
	if f.has("summit") and q.length() <= f.summit.r: return true
	for t in f.get("turrets", []):
		if q.distance_to(Vector2(t.at[0], t.at[1])) <= t.r: return true
	if not bridges: return false
	# bridges end square (where they meet a drawbridge the deck stops; their other ends lie inside a ring)
	for b in f.get("bridges", []):
		var a := Vector2(b[0][0], b[0][1])
		var c := Vector2(b[1][0], b[1][1])
		var along := (q - a).dot(c - a) / (c - a).length_squared()
		if along >= 0 and along <= 1 and q.distance_to(a.lerp(c, along)) <= b[2] / 2.0: return true
	for i in f.get("draws", []).size():
		var d: Dictionary = f.draws[i]
		if lowered(n, i) and absf(q.x - d.at[0]) <= d.w / 2.0 and absf(q.y - d.at[1]) <= d.l / 2.0 + .2: return true
	return false


## A secret door still shut: a wall across its gap.
static func _shut_door(n: int, p: Vector2, r: float) -> bool:
	var f := F(n)
	for i in f.get("doors", []).size():
		if door_open(n, i): continue
		var d: Dictionary = f.doors[i]
		var c := at(d.at)
		var along := dirv(d.turn) * SpireData.T
		if Geometry2D.get_closest_point_to_segment(p, c - along, c + along).distance_to(p) < r + .25 * SpireData.T: return true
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
		# (only the pebbles on the screen: all of them, every frame, took most of the frame)
		var seen := Deep.view(self).intersection(Rect2(Vector2.ZERO, zone.size))
		for gx in range(snappedi(int(seen.position.x), 96), int(seen.end.x), 96):
			for gy in range(snappedi(int(seen.position.y), 96), int(seen.end.y), 96):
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
		var main_r: float = f.ring.r if f.has("ring") else f.summit.r
		draw_circle(C + shadow, main_r * Tz, Color(0, 0, 0, .22))
		for t in f.get("turrets", []): draw_circle(at(t.at) + shadow, t.r * Tz, Color(0, 0, 0, .22))
		for br in pa.bridges: draw_line(at(br.path[0]) + shadow, at(br.path[1]) + shadow, Color(0, 0, 0, .22), float(br.w) * Tz)
		if pa.has("ring"): _pic(pa.ring.file, C)
		if pa.has("summit"): _pic(pa.summit.file, C)
		for t in pa.turrets: _pic(t.file, at(t.at))
		# drawbridges: two 2-wide spans side by side, hinged at the far end; raised, only their edge shows
		for i in f.get("draws", []).size():
			var d: Dictionary = f.draws[i]
			for side in [-1.0, 1.0]:
				_pic(art().draw.down if lowered(n, i) else art().draw.up, at(d.at) + Vector2(side * d.w / 4.0, 0) * Tz)
		# the bridges (v966) over the rings' rims: their decks tuck into the rings, so the curve doesn't cut them
		for br in pa.bridges: _pic(br.file, C + Vector2(br.x, br.y) * Tz, false)
	# secret doors, the lightning rod, the bells
	for i in f.get("doors", []).size():
		_pic(art().door.open if door_open(n, i) else art().door.hidden, at(f.doors[i].at), true, deg_to_rad(f.doors[i].turn))
	if f.has("rod"): _pic(art().rod.charged if door_open(n, f.rod.door) else art().rod.dormant, at(f.rod.at))
	# its small sign: for a moment, little arcs crackle round it (edged in blue, to be seen on pale stone)
	var sign: float = float(w.get("whisper", 0.0)) - ForgeData.WHISPER + .9
	if f.has("rod") and sign > 0 and not door_open(n, f.rod.door):
		for q in 3:
			var a := q * TAU / 3 + floorf(Run.time * 14) * 1.3
			var pts := PackedVector2Array()
			for k in 5: pts.append(at(f.rod.at) + Vector2.from_angle(a + k * .28) * (20.0 + (7.0 if k % 2 else -3.0)))
			draw_polyline(pts, Color(Color("#2f6fc4"), minf(1, sign * 2)), 5, true)
			draw_polyline(pts, Color(Color("#fff9c4"), minf(1, sign * 2)), 2, true)
	for b in w.get("bells", []):
		var bp: Vector2 = b.e.position
		_pic(art().bell.frame, bp)
		_pic(art().bell.ringing if b.swing > .3 and not b.dull else art().bell.bell, bp, true, sin(Run.time * 11.0) * .35 * b.swing)
	# the summit's way down: the current, waiting once the Sovereign has fallen
	if f.has("summit") and not Run.E.any(func(e: Enemy) -> bool: return e.tier == "boss" and e.hp > 0):
		var dp := at(f.summit.arrive)
		for k in 4:
			var a := -Run.time * 2.2 + k * TAU / 4
			draw_arc(dp, Tz * (.5 + .25 * k), a, a + 1.6, 24, Color(1, 1, 1, .45), 3, true)
		if Run.P != null and Run.P.position.distance_to(dp) < 3 * Tz:
			Look.wtext(self, Look.BODY, 14, tr(SpireData.RIDE_DOWN), dp + Vector2(0, -2 * Tz), Color("#cfe9ff"))
	if float(f.shaft) <= 0: pass
	else: _shaft(n, f)
	for pl in f.get("pillars", []):
		var pc := pillar(pl)
		_pic(art().column.standing, pc)
	_rest(zone, n, f)


## The shaft: the Cartographer's bronze grille, or the current rising through it.
func _shaft(n: int, f: Dictionary) -> void:
	var Tz := SpireData.T
	var C := SpireData.C
	_pic(art().grille.open if is_open(n) else art().grille.closed, C)
	var ms: Array = w.get("mills", []).filter(func(m: Dictionary) -> bool: return m.opens == "")
	if not is_open(n) and not ms.is_empty():
		# not open yet: it lifts as far as the mills drive it and falls shut again (one orb on a heavy mill: a creak)
		var drive := 0.0
		for m in ms: drive += minf(1.0, m.c / m.need)
		drive /= maxf(1, int(f.get("need", 1)))
		if drive > .05: draw_texture_rect(_tex(art().grille.open), Rect2(C - Vector2.ONE * f.shaft * Tz - Vector2.ONE * Tz * .5, Vector2.ONE * (f.shaft * 2 + 1) * Tz), false, Color(1, 1, 1, minf(.8, drive * .8)))
	if is_open(n):
		for k in 4:
			var a := Run.time * 2.2 + k * TAU / 4
			draw_arc(C, f.shaft * Tz * (.35 + .14 * k), a, a + 1.6, 24, Color(1, 1, 1, .35), 3, true)


func _rest(zone: Zone, n: int, f: Dictionary) -> void:
	var Tz := SpireData.T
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

class_name Workshops
extends Node2D
## The workshops' life (v0.99): the canals run and fall, three waterwheels turn, the dyers' colours go down the high canal,
## chimneys smoke, boats rock, the crane swings, and every trade has its noise. Numbers in data/work_data.gd; the canals,
## falls, bridges and chimneys come with the zone (tools/carto/workshops.py).
##
## Everything belongs to a terrace (the ground's level where it stands), so that shutting a terrace's water hushes it (Hush,
## v0.111): each thing has its turn to stop (rank) and a "run", 1 to 0, that follows the water. hushed[level] = true stops a
## whole terrace at once.

const T := WorkData.T
const STEP := 6.0      # the canals are walked in stretches of this
const SEEN := 1150.0  # farther than this from you, nothing is drawn

static var live: Workshops
static var hushed := {}

var _runs: Array = []  # the canals: {c: Curve2D, len, w, n}
var _bridges: Array = []  # [a, b, half width]
var _falls: Array = []  # [middle, width, way the water goes]
const INKED := Color("#15131a")
static var _board: Texture2D
var _wheels: Array = []  # {p, rot, lvl}
var _smoke: Array = []  # {p, lvl, s}
var _noises: Array = []
var _dock := Vector2.ZERO
var _boats: Array = []
var _crane: Sprite2D
var _jets: Node2D
var _bowl: Texture2D = load("res://assets/capital/work-fountain.png")      # (kept: a picture let go before it is drawn comes out white)
var _t := 0.0
var _works: Array = []      # everything that runs on water: {p, lvl, rank, run, secs}
var _fires: Array = []
var _spring := {}           # the fountain, the crane and the dyers' colours, each with its run
var _hoist := {}
var _dyers := {}
var _swing := 0.0
var _tide := -1.0           # how the keys stood last: with nothing changing, nobody needs asking
var _settling := true
var _over: Node2D
var _puff: GradientTexture2D  # one soft puff of smoke


static func on(zone: Zone) -> bool: return zone != null and zone.map.has("flow")

## The avenue is open once the lamps burn again.
static func open() -> bool: return Lamps.state() == "done"
static func shut(ex: Dictionary) -> bool: return ex.get("needs", "") == "avenue" and not open()


static func lay(zone: Zone) -> void:
	hushed = {}
	live = null
	# the stakes across the avenue, on the market's side
	if not open():
		for ex in zone.def.exits:
			if ex.get("needs", "") == "avenue": _stakes(zone, ex)
	if not on(zone): return
	live = Workshops.new()
	live.name = "Workshops"
	live.z_index = -5  # over the picture, under the roofs and the people
	live._build(zone)
	zone.add_child(live)


## The lamps burn again: the stakes go.
static func clear() -> void:
	if Run.zone == null: return
	for c in Run.zone.get_children():
		if String(c.name).begins_with("Stakes"): c.queue_free()


static func _stakes(zone: Zone, ex: Dictionary) -> void:
	var tex: Texture2D = load("res://assets/capital/work-stakes.png")
	var n := ceili(ex.w / 84.0)
	for i in n:
		var s := Sprite2D.new()
		s.name = "Stakes%d_%d" % [int(ex.y), i]
		s.texture = tex
		s.scale = Vector2.ONE * .75
		s.position = Portals.frame(ex) * Vector2(ex.w * ((i + .5) / n - .5), 6 + 5 * (i % 2))
		s.rotation = deg_to_rad(ex.get("turn", 0.0)) + [-.06, .05, -.02][i % 3]
		s.z_index = 1
		zone.add_child(s)


func _build(zone: Zone) -> void:
	var f: Dictionary = zone.map.flow
	for q in f.canals:
		var c := Curve2D.new()
		c.bake_interval = 24.0
		for p in q.pts: c.add_point(Vector2(p[0], p[1]))
		var ln := c.get_baked_length()
		_runs.append({"c": c, "len": ln, "w": float(q.w), "n": int(ln * float(q.w) / 5200.0)})
	for q in f.bridges: _bridges.append([Vector2(q[0][0], q[0][1]), Vector2(q[1][0], q[1][1]), float(q[2]) / 2 + 5])
	for i in _runs.size():                                   # (along each, every STEP units: where, which way, and whether a bridge covers it)
		var r: Dictionary = _runs[i]
		r.p = PackedVector2Array()
		r.u = PackedVector2Array()
		r.dry = PackedByteArray()
		for k in ceili(r.len / STEP) + 1:
			var p := _at(i, minf(k * STEP, r.len))
			var u := (_at(i, minf(k * STEP + 8, r.len)) - _at(i, minf(k * STEP, r.len) - 8)).normalized()
			r.p.append(p)
			r.u.append(u)
			r.dry.append(1 if [-.5, 0, .5].any(func(q): return _on_bridge(p + u.orthogonal() * q * (r.w - 34))) else 0)
	var way := (_at(0, 400) - _at(0, 300)).normalized()
	for q in f.falls: _falls.append([Vector2(q[0], q[1]), float(q[2]), way])
	_dock = Vector2(f.dock[0], f.dock[1])
	for q in WorkData.WHEELS:
		var fall: Array = _falls[q.fall]
		var bank: Vector2 = way.orthogonal() * q.side
		var p: Vector2 = _from_wall(fall[0] + bank * (_runs[0].w / 2 - 46), way) + way * WorkData.WHEEL_DOWN
		_wheels.append({"p": p, "rot": way.angle(), "flip": 1.0 if bank.dot(way.orthogonal()) > 0 else -1.0, "lvl": int(Heights.level(zone, fall[0] + way * 160 + bank * 190)), "next": 0.0, "a": 0.0, "secs": 3.2, "still": q.get("still", false)})
	for q in zone.map.get("smoke", []):
		var p := Vector2(q[0], q[1])
		var of: Array = zone.map.houses.filter(func(h): return Rect2(h.x, h.y, h.w, h.h).has_point(Settle.way(h).affine_inverse() * p))
		if not of.is_empty() and of[0].id == "cutler" and Hush.end() == "truth": continue      # (she has gone, and her hearth is cold)
		_smoke.append({"p": p, "of": {} if of.is_empty() else of[0], "seen": 1.0, "lvl": int(Heights.level(zone, p)), "s": fmod(p.x * .37 + p.y * .61, 10.0), "secs": .1, "off": INF, "on": -INF})
	for q in WorkData.NOISES:
		var p := Vector2(q.at[0], q.at[1]) * T
		_noises.append({"d": q, "p": p, "lvl": int(Heights.level(zone, p)), "left": int(q.n), "t": randf() * float(q.rest), "secs": 1.6})
	for q in WorkData.FIRES: _fires.append({"p": Vector2(q[0], q[1]) * T, "lvl": int(Heights.level(zone, Vector2(q[0], q[1]) * T)), "secs": 2.5})
	_spring = {"p": _dock, "lvl": 0, "secs": 2.6}
	_hoist = {"p": Vector2(f.crane[0], f.crane[1]), "lvl": 0, "secs": 2.0}
	_dyers = {"p": Settle.spot("workshops", "dyers", 4, 2), "lvl": 1, "secs": 5.0}
	_ranks()
	_jets = Node2D.new()
	_jets.position = _dock
	_jets.draw.connect(_fountain)
	add_child(_jets)
	for q in WorkData.BOATS:
		var s := Sprite2D.new()
		s.texture = load("res://assets/capital/work-%s.png" % q[0])
		s.scale = Vector2.ONE * T / 64.0
		s.position = Vector2(q[1], q[2]) * T
		s.rotation = deg_to_rad(q[3])
		add_child(s)
		_boats.append([s, s.position, s.rotation])
	var ropes := Node2D.new()
	ropes.draw.connect(func():
		for q in WorkData.MOORED:
			var a := Vector2(q[0], q[1]) * T
			var b := Vector2(q[2], q[3]) * T
			var pts := PackedVector2Array()
			for i in 9: pts.append(a.lerp(b, i / 8.0) + Vector2(0, 6 * sin(i / 8.0 * PI)))
			ropes.draw_polyline(pts, Color("#1a1612"), 5.5, true)
			ropes.draw_polyline(pts, Color("#b79a68"), 3.0, true)
			ropes.draw_circle(b, 9, Color("#15131a"))
			ropes.draw_circle(b, 7, Color("#5c5f68"))
			ropes.draw_circle(b - Vector2(1.5, 1.5), 3.2, Color("#8b8f9a")))
	add_child(ropes)
	for q in f.benches:
		var s := Sprite2D.new()
		s.texture = load("res://assets/capital/work-bench.png")
		s.scale = Vector2.ONE * T / 64.0
		s.position = Vector2(q[0], q[1])
		s.rotation = deg_to_rad(q[2])
		add_child(s)
	_crane = Sprite2D.new()
	_crane.texture = load("res://assets/capital/work-crane.png")
	_crane.centered = false
	_crane.offset = -Vector2(164, 286)  # its foot in the picture
	_crane.scale = Vector2.ONE * T / 64.0
	_crane.position = Vector2(f.crane[0], f.crane[1])
	_crane.z_as_relative = false
	_crane.z_index = 5
	add_child(_crane)
	_puff = GradientTexture2D.new()
	_puff.gradient = Gradient.new()
	_puff.gradient.offsets = PackedFloat32Array([0, .45, 1])
	_puff.gradient.colors = PackedColorArray([Color(1, 1, 1, .9), Color(1, 1, 1, .55), Color(1, 1, 1, 0)])
	_puff.fill = GradientTexture2D.FILL_RADIAL
	_puff.fill_from = Vector2(.5, .5)
	_puff.fill_to = Vector2(1, .5)
	_over = Node2D.new()
	_over.z_as_relative = false
	_over.z_index = 7  # over the roofs
	_over.draw.connect(_draw_smoke)
	add_child(_over)


## Whose turn it is to stop: on each terrace, the farthest from its key first, so the last ones stop beside you.
func _ranks() -> void:
	_works = _wheels + _smoke + _noises + _fires + [_spring, _hoist, _dyers]
	for l in 3:
		var here := _works.filter(func(q): return clampi(q.lvl, 0, 2) == l)
		var key := Hush.key_at(HushData.KEYS[l].id)
		here.sort_custom(func(a, b): return key.distance_squared_to(a.p) > key.distance_squared_to(b.p))
		for i in here.size(): here[i].rank = (i + .5) / here.size()
	for q in _works:
		q.run = _water(q)
		if q.run == 0 and q.has("off"): q.off = -INF


func _water(q: Dictionary) -> float: return 0.0 if hushed.has(q.lvl) else Hush.pressure(q.lvl, q.rank)
func stopped(wheel: Dictionary) -> bool: return (wheel.still and not Hush.milling()) or wheel.run <= 0


func _at(i: int, d: float) -> Vector2: return _runs[i].c.sample_baked(d)


func _on_bridge(p: Vector2, less := 0.0) -> bool:
	for b in _bridges:
		var u: Vector2 = b[1] - b[0]
		var k: float = (p - b[0]).dot(u) / u.length_squared()
		if k > -.05 and k < 1.05 and absf((p - b[0]).cross(u.normalized())) < b[2] - less: return true
	return false


func _process(dt: float) -> void:
	if Run.mode != "play" or Run.P == null or is_queued_for_deletion() or get_parent().is_queued_for_deletion(): return
	_t += dt
	for i in _boats.size():
		var b: Array = _boats[i]
		b[0].position = b[1] + Vector2(sin(_t * .7 + i * 2.1), cos(_t * .5 + i)) * 2.5
		b[0].rotation = b[2] + sin(_t * .6 + i * 1.7) * .025
	var moving := false
	var tide := Hush.turned() + 100.0 * hushed.size()
	if tide != _tide: _settling = true
	_tide = tide
	for q in _works if _settling else []:
		var was: float = q.run
		var now := _water(q)
		if was == now: continue
		moving = true
		q.run = move_toward(was, now, dt / q.secs)
		if q.has("off"):                                     # (a chimney: what it has let out still goes up)
			if was > 0 and q.run <= 0: q.off = _t
			elif was <= 0 and q.run > 0: q.on = _t
	_settling = moving
	for q in _wheels:
		if not stopped(q): q.a += dt * WorkData.WHEEL_SPEED * q.run
		elif q.still and Hush.w.get("nudge", 0.0) > 0: q.a += dt * 1.6 * Hush.w.nudge      # (the shut mill's gives at each stroke)
	for s in _smoke:                                          # (under a roof you don't see what comes out of it)
		if s.of.is_empty(): continue
		var in_it: bool = Storeys.inside(s.of) if s.of.has("floors") else Rect2(s.of.x, s.of.y, s.of.w, s.of.h).has_point(Settle.way(s.of).affine_inverse() * Run.P.position)
		s.seen = move_toward(s.seen, 0.0 if in_it else 1.0, dt * 2)
	_swing += dt * _hoist.run
	# the crane: swing, wait, swing back
	var k := pingpong(_swing / 9.0, 1.0)
	k = smoothstep(.2, .8, k)
	_crane.rotation = deg_to_rad(lerpf(WorkData.CRANE_ARC[0], WorkData.CRANE_ARC[1], k) + 42.0)  # (its arm points 42 degrees up in the picture)
	_sounds(dt)
	queue_redraw()
	_over.queue_redraw()
	_over.modulate = Daytime.tint()
	_jets.queue_redraw()


func _sounds(dt: float) -> void:
	var P: Vector2 = Run.P.position
	var shun := Hush.end() == "osanna"
	for n in _noises:
		if n.run <= 0 or Hush.dead(n.d.get("who", "")): continue
		if shun and n.d.id in WorkData.HANDS and Hush.shunned(n.p):      # (they put down their tools as you go by)
			n.t = maxf(n.t, WorkData.SHUN_REST)
			continue
		n.t -= dt * n.run                                      # (slower as the water fails)
		if n.t > 0: continue
		n.left -= 1
		n.t = float(n.d.beat)
		if n.left <= 0:
			n.left = int(n.d.n) + randi_range(-1, 2)
			n.t = float(n.d.rest) * randf_range(.7, 1.3)
		if P.distance_to(n.p) < 1300: Sound.play(n.d.id, n.p, float(n.d.db), float(n.d.pitch) * randf_range(.97, 1.03))
	for w in _wheels:
		if stopped(w): continue
		w.next -= dt * w.run
		if w.next > 0: continue
		w.next = randf_range(2.4, 3.4)
		if P.distance_to(w.p) < 800: Sound.play("creak", w.p, -6, .7)
	var water := 1e9
	for r in _runs: water = minf(water, P.distance_to(r.c.get_closest_point(P)))
	# the canals are the Crown's and go on running: in the silence they are only a background
	var hush := Hush.depth()
	_loop("canal", water, WorkData.WATER_FAR, -13 * hush)
	var fall := 1e9
	for q in _falls: fall = minf(fall, P.distance_to(q[0]))
	_loop("falls", fall, WorkData.FALL_FAR, -17 * hush)
	var fire := 1e9
	var roar := 1.0
	for q in _fires:
		if q.run > 0 and P.distance_to(q.p) < fire:
			fire = P.distance_to(q.p)
			roar = q.run
	_loop("furnace", fire, WorkData.FIRE_FAR, -22 * (1 - roar))


## A steady sound that grows as you come near.
func _loop(id: String, d: float, far: float, db := 0.0) -> void:
	if d < far or Sound.looping(id): Sound.loop(id, id, d < far, db - 26.0 * pow(clampf(d / far, 0, 1), 1.2))


func _near(p: Vector2, more := 0.0) -> bool: return Run.P == null or p.distance_to(Run.P.position) < SEEN + more


func _draw() -> void:
	_dyes()
	for i in _runs.size(): _streaks(i)
	for f in _falls:
		if _near(f[0], 200): _fall(f)
	for w in _wheels:
		if _near(w.p, 200): _wheel(w)
	draw_set_transform(Vector2.ZERO)


## Light on the current: short strokes that go down with it.
func _streaks(i: int) -> void:
	var r: Dictionary = _runs[i]
	var pts: PackedVector2Array = r.p
	var ways: PackedVector2Array = r.u
	var dry: PackedByteArray = r.dry
	var me: Vector2 = Run.P.position if Run.P != null else Vector2.ZERO
	for k in r.n:
		var h := fmod(k * .61803, 1.0)
		var d := fmod(h * r.len + _t * (46.0 + 22.0 * fmod(k * .37, 1.0)), r.len)
		var j := int(d / STEP)
		var p: Vector2 = pts[j]
		if absf(p.x - me.x) > SEEN or absf(p.y - me.y) > SEEN or dry[j] or dry[mini(j + 3, dry.size() - 1)]: continue
		var u: Vector2 = ways[j]
		p += u * (d - j * STEP) + u.orthogonal() * (fmod(k * .7548, 1.0) - .5) * (r.w - 34)
		var ln := 12.0 + 16.0 * fmod(k * .27, 1.0)
		var a := .3 * sin(PI * fmod(d / 210.0 + h, 1.0)) * minf(1, minf(d, r.len - d) / 60.0)
		if a > .02: draw_line(p, p + u * ln, Color(.86, .95, 1, a), 2.0, true)


## The dyers' colours, side by side at first and mixing as they go. Each stretch between two bridges is a ribbon for each
## colour, up to the bridges' parapets; only what is near you is worked out.
func _dyes() -> void:
	if _dyers.run <= 0: return
	var r: Dictionary = _runs[1]
	var pts: PackedVector2Array = r.p
	var ways: PackedVector2Array = r.u
	if not r.has("dyed"):
		r.dyed = []
		var from := 0
		while from < pts.size() and pts[from].x < WorkData.DYE_FROM * T: from += 1
		var a := -1
		for j in range(from, pts.size() + 1):
			var open: bool = j < pts.size() and not _on_bridge(pts[j], 6)
			if open and a < 0: a = j
			elif not open and a >= 0:
				if j - 1 > a: r.dyed.append([a, j - 1, from])
				a = -1
	for q in r.dyed:
		var lo: int = q[0]
		var hi: int = q[1]
		while lo < hi and not _near(pts[lo], 60): lo += 6
		while hi > lo and not _near(pts[hi], 60): hi -= 6
		if lo >= hi: continue
		for dye in WorkData.DYES:
			var hue := Color(dye[0])
			var line := PackedVector2Array()
			var fades := PackedFloat32Array()
			var side: float = float(dye[1]) * (r.w / 2 - 26)
			var late: float = float(dye[1]) * 5 - _t * 1.6
			var j := lo
			while true:
				line.append(pts[j] + ways[j].orthogonal() * (side + sin(j * STEP / 46.0 + late) * 7))
				fades.append(.5 * _dyers.run * smoothstep(0, 120, (j - q[2]) * STEP))
				if j == hi: break
				j = mini(j + 3, hi)
			for k in 3:
				var cols := PackedColorArray()
				for f in fades: cols.append(Color(hue, f * [.35, .5, .6][k]))
				draw_polyline_colors(line, cols, [46.0, 30.0, 14.0][k], true)


## A fall: the water breaks white over the terrace's edge and foams below.
func _fall(f: Array) -> void:
	var u: Vector2 = f[2]
	var w: float = f[1] - 16
	var n := int(w / 9)
	for i in n:
		var x := (i + .5) / n - .5
		var a := _from_wall(f[0] + u.orthogonal() * x * w, u)
		var long := 50.0 + 12.0 * sin(i * 2.3)
		draw_line(a - u * 7, a + u * long, Color(.8, .92, 1, .30), 9.0)
		for k in 2:
			var h := fmod(_t * 1.5 + i * .37 + k * .5, 1.0)
			var b := a + u * (h * long)
			draw_line(b, b + u * 15, Color(1, 1, 1, .62 * sin(PI * h)), 3.0, true)
	var crest := PackedVector2Array()
	for i in 13: crest.append(_from_wall(f[0] + u.orthogonal() * (i / 12.0 - .5) * w, u) - u * 7)
	draw_polyline(crest, Color(1, 1, 1, .5), 2.5, true)
	for i in n * 2:
		var h := fmod(_t * .55 + i * .618, 1.0)
		var a := _from_wall(f[0] + u.orthogonal() * (fmod(i * .7548, 1.0) - .5) * w, u) + u * (50 + h * 62)
		draw_circle(a, 4.0 + 7.0 * h, Color(1, 1, 1, .42 * (1 - h)))


## Down the water (u) from a, past the Crown's wall when it stands over it.
func _from_wall(a: Vector2, u: Vector2) -> Vector2:
	var c := Vector2(WorkData.CROWN[0], WorkData.CROWN[1]) * T
	for i in 60:
		if a.distance_to(c) >= WorkData.CROWN[2] * T: break
		a += u * 6
	return a


## A waterwheel from above, after the Cartographer's own (dwWaterWheel): the paddles go with the water, and on the bank its
## axle goes into an oak box, where a gear sends it down under the street. The mill's goes through its wall, to the millstone.
func _wheel(w: Dictionary) -> void:
	var a: float = w.a
	var ink := Color("#15131a")
	const S := WorkData.WHEEL_SIZE
	const R := 1.08 * S
	const HW := .34 * S
	draw_set_transform(w.p, w.rot, Vector2(1, w.flip))
	draw_rect(Rect2(-R + 5, -HW + 5, R * 2, HW * 2 + 7), Color(0, 0, 0, .28), true, -1, true)
	draw_rect(Rect2(-R, -HW, R * 2, HW * 2), Color(.08, .2, .32, .75))
	for k in 30:
		var t := k / 30.0 * TAU - a
		var up := sin(t)
		if up < 0: continue
		var wide := (.04 + .12 * up) * S
		_plank(Rect2(R * cos(t) - wide / 2, -HW, wide, HW * 2), Color("#a07448") if up > .6 else Color("#7a5634"))
		if up > .5: draw_line(Vector2(R * cos(t) - wide * .2, -HW + 3), Vector2(R * cos(t) - wide * .2, HW - 3), Color(1, .9, .7, .14), 1.4, true)
	for s in [-1, 1]:
		_plank(Rect2(-R, s * HW - 3.6, R * 2, 7.2), Color("#6a4a2a"))
		draw_line(Vector2(-R + 3, s * HW - 1.4), Vector2(R - 3, s * HW - 1.4), Color("#8d673d"), 1.6, true)
	# foam where the paddles go in and come out
	for i in 0 if stopped(w) else 14:
		var h := fmod(_t * .9 + i * .618, 1.0)
		var sx := 1.0 if i % 2 == 0 else -1.0
		draw_circle(Vector2(sx * R + h * .3 * S, (fmod(i * .7548, 1.0) - .5) * HW * 2), (.03 + .035 * h) * S, Color(1, 1, 1, .6 * (1 - h) * w.run), true, -1, true)
	var mill: bool = w.still
	if not mill:                                            # where the shaft goes down, under its iron lid
		var down := Vector2(0, -1.56 * S)
		draw_circle(down + Vector2(3, 5), 15, Color(0, 0, 0, .3), true, -1, true)
		draw_circle(down, 15, ink, true, -1, true)
		draw_circle(down, 13, Color("#565963"), true, -1, true)
		draw_arc(down, 9.5, 0, TAU, 32, Color("#3a3c44"), 1.6, true)
		for k in 6: draw_circle(down + Vector2.from_angle(k * TAU / 6 + .5) * 11.2, 1.2, Color("#a9adb8"), true, -1, true)
	var out := -1.3 * S if mill else -1.2 * S
	draw_line(Vector2(5, out + 6), Vector2(5, .62 * S + 6), Color(0, 0, 0, .25), 8.6, true)
	draw_line(Vector2(0, out), Vector2(0, .62 * S), ink, 8.6, true)
	draw_line(Vector2(0, out + 1), Vector2(0, .62 * S - 1.6), Color("#7a808a"), 5.4, true)
	draw_line(Vector2(-1.2, out + 1), Vector2(-1.2, .62 * S - 1.6), Color("#a4a9b4"), 1.4, true)
	_plank(Rect2(-8, -HW - 4, 16, HW * 2 + 8), Color("#4a4c54"))
	if mill:
		_plank(Rect2(-11, -1.2 * S, 22, 9), Color("#565963"))       # (its collar, in the wall)
		draw_set_transform(Vector2.ZERO)
		return
	# the box, with a slot where the gear's teeth go by
	var box := Rect2(-.5 * S, -1.5 * S, S, .56 * S)
	Shade.box(self, Rect2(box.position + Vector2(5, 7), box.size))
	_plank(box, Color("#7d5832"))
	for y in [.33, .67]: draw_line(box.position + Vector2(2, box.size.y * y), box.position + Vector2(box.size.x - 2, box.size.y * y), Color(ink, .55), 1.2, true)
	for x in [.0, 1.0]:                                     # (its iron corners)
		var at: float = box.position.x + x * (box.size.x - 9)
		_plank(Rect2(at, box.position.y, 9, box.size.y), Color("#565963"))
		for y in [6.0, box.size.y - 6.0]: draw_circle(Vector2(at + 4.5, box.position.y + y), 1.5, Color("#a9adb8"), true, -1, true)
	var slot := Rect2(-.33 * S, -1.36 * S, .66 * S, .28 * S)
	_plank(slot, Color("#1b1717"))
	_plank(Rect2(-.3 * S, -1.28 * S, .6 * S, .12 * S), Color("#7a808a"))
	for k in 16:
		var t := k / 16.0 * TAU - a
		if sin(t) < .1: continue
		var wide := (.015 + .05 * sin(t)) * S
		_plank(Rect2(.29 * S * cos(t) - wide / 2, -1.33 * S, wide, .22 * S), Color("#b4b7c2"))
	draw_set_transform(Vector2.ZERO)


## A board with its outline, smooth however it is turned: one small picture stretched, since there are fifty of them a frame.
func _plank(r: Rect2, c: Color) -> void:
	if _board == null:
		var im := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16: for x in 16:
			var d := mini(mini(x, y), mini(15 - x, 15 - y))
			im.set_pixel(x, y, Color(INKED, 0) if d == 0 else INKED if d == 1 else Color.WHITE)
		_board = ImageTexture.create_from_image(im)
	RenderingServer.canvas_item_add_nine_patch(get_canvas_item(), r.grow(1.5), Rect2(0, 0, 16, 16), _board.get_rid(), Vector2(3, 3), Vector2(3, 3), RenderingServer.NINE_PATCH_STRETCH, RenderingServer.NINE_PATCH_STRETCH, true, c)


## The fountain in the basin, fed by the spring: rings on the water, its bowl, and eight jets. Hushed with the lowest terrace.
func _fountain() -> void:
	if not _near(_dock, 200): return
	var run: float = _spring.run
	if run > 0:
		for i in 3:                                        # rings that the water pulls out of shape, and that break up as they go
			var h := fmod(_t * .22 + i / 3.0, 1.0)
			var seed_ := i * 2.1 + floorf(_t * .22 + i / 3.0) * 1.7
			var ring := PackedVector2Array()
			var cols := PackedColorArray()
			for k in 73:
				var a := k / 72.0 * TAU
				var out := 1 + (.018 + .03 * h) * sin(a * 3 + seed_ + _t * .5) + .014 * sin(a * 5 - seed_ * 2.3 - _t * .8) + .008 * sin(a * 11 + seed_ * 4)
				ring.append(Vector2.from_angle(a) * (60 + h * 90) * out)
				cols.append(Color(.88, .96, 1, .42 * run * (1 - h) * smoothstep(0, .15, h) * smoothstep(-.35 - .5 * (1 - h), .45, sin(a * 2 + seed_ * 3) + .5 * sin(a * 5 + seed_))))
			_jets.draw_polyline_colors(ring, cols, 2.5, true)
	var tex := _bowl
	var size := tex.get_size() * T / 64.0 * WorkData.FOUNTAIN
	_jets.draw_texture_rect(tex, Rect2(-size / 2, size), false)
	if run <= 0: return
	for i in 8:                                                    # (eight spouts, no two with the same push, and never still)
		var push := .74 + .26 * Effects.hh(i * 3.7 + 1) + .07 * sin(_t * (2.1 + i * .23) + i * 1.9)
		var jet := 12 + (WorkData.JET * push - 12) * run           # (it sinks)
		var u := Vector2.from_angle(i / 8.0 * TAU + .2 + .05 * sin(i * 2.7))
		var n := u.orthogonal()
		_jets.draw_colored_polygon(PackedVector2Array([u * 8 + n * 1.0, u * jet * .75 + n * 2.6, u * jet, u * jet * .75 - n * 2.6, u * 8 - n * 1.0]), Color(.9, .97, 1, .5))
		for k in 3:                                                # brighter where the water bunches up
			var h := fmod(_t * 1.1 + k / 3.0 + i * .13, 1.0)
			var r := 8 + h * maxf(2, jet - 14)
			_jets.draw_line(u * r, u * (r + 6), Color(1, 1, 1, .85 * sin(PI * h)), 1.2 + 2 * h, true)
		var s := fmod(_t * (1.3 + .5 * Effects.hh(i * 5.3)) + i * .37, 1.0)
		_jets.draw_set_transform(u * jet, u.angle(), Vector2(1, .72))
		_jets.draw_arc(Vector2.ZERO, 2 + s * 6, 0, TAU, 14, Color(1, 1, 1, .55 * (1 - s)), 1.4, true)
		_jets.draw_set_transform(Vector2.ZERO)
		for k in 2:                                                # (drops thrown up where it lands)
			var h := fmod(_t * 1.9 + k * .5 + i * .29, 1.0)
			_jets.draw_circle(u * jet + Vector2.from_angle(i * 2.3 + k * 2.6 + floorf(_t * 1.9 + k * .5 + i * .29)) * h * 6, 1.1 * (1 - h), Color(1, 1, 1, .8 * (1 - h)))


## Smoke from every chimney at work, carried off to the north-east.
func _draw_smoke() -> void:
	for s in _smoke:
		if s.seen <= 0 or not _near(s.p, 160) or (s.run <= 0 and _t - s.off > 7): continue
		var left := 1.0 - smoothstep(2.5, 7.0, _t - s.off) if s.run <= 0 else 1.0
		for k in 9:
			var h := fmod(_t * .09 + s.s + k / 9.0, 1.0)
			var born := _t - h / .09
			if born > s.off and born < s.on: continue          # (nothing came out while its fire was low)
			var p: Vector2 = s.p + Vector2(h * 150 + sin(h * 7 + s.s) * 10, -h * 112 + sin(h * 5 + s.s * 2) * 8)
			var r := 13 + 46 * h
			_over.draw_texture_rect(_puff, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color(Color("#5c5860").lerp(Color("#d8d4d0"), minf(1, h * 1.6)), .85 * left * s.seen * smoothstep(0, .06, h) * pow(1 - h, 1.1)))

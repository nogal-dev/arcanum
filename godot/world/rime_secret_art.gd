class_name RimeSecretArt
## How Rimewater's secrets are drawn (v0.167): over the map, by code, stand-ins but for the fox and the big tree (the Cartographer's).

const D := preload("res://data/rime_secret_data.gd")
const S := D.T

static func _in(p: Vector2, far := 1300.0) -> bool: return Run.P.position.distance_to(p) < far
static func _soft(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void: ci.draw_texture_rect(Pulse._soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)


static func draw(ci: CanvasItem) -> void:
	_trees(ci)
	_trail(ci)
	_den(ci)
	_falls(ci)
	_hoard(ci)
	if RimeSecrets._peg() and _in(RimeSecrets.sq(D.PEG)): _peg(ci, RimeSecrets.sq(D.PEG))


# ---------------------------------------------------------------- the trees that ring

static func _trees(ci: CanvasItem) -> void:
	var w := RimeSecrets.w
	for i in D.TREES.size():
		var p := RimeSecrets.sq(D.TREES[i])
		if not _in(p): continue
		var ago: float = Run.time - w.ring[i]
		var live := maxf(1.0 - ago / 1.6, 0.0)
		if RimeSecrets.rings(i): live = maxf(live, .55 + .15 * sin(Run.time * 5 + i))
		if live > 0:
			_soft(ci, p, 92, Color(.62, .93, 1, .7 * live))
			for k in 2:
				var q := fmod(ago * 1.1 + k * .5, 1.0)
				ci.draw_arc(p, 26 + 62 * q, 0, TAU, 40, Color(.90, 1, 1, .7 * live * (1 - q)), 2.4, true)
		# its icicles, long and clear, all round the crown; they shiver as it rings
		for k in 9:
			var a: float = k * TAU / 9 + i * .7 + .05 * live * sin(Run.time * 46 + k)
			var u := Vector2.from_angle(a)
			var from := p + u * (15 + 3 * sin(k * 2.7 + i))
			var long := 15.0 + 6 * sin(k * 1.9 + i * 2)
			if w.melt[i]:
				var fall := fmod(Run.time * .9 + k * .23, 1.0)
				ci.draw_circle(from + u * long * .5 + Vector2(0, 9 * fall), 2.3 * (1 - fall * .5), Color(.55, .82, .95, 1 - fall), true, -1, true)
				long *= .4
			var n := u.orthogonal() * 3.6
			ci.draw_colored_polygon(PackedVector2Array([from - n * 1.4, from + u * (long + 2.6), from + n * 1.4]), Color("#2c6f8e"))
			ci.draw_colored_polygon(PackedVector2Array([from - n * .9, from + u * long, from + n * .9]), Color("#c9f3ff"))
			ci.draw_line(from - n * .3, from + u * long * .8 - n * .1, Color.WHITE, 1.4, true)
		var g := fmod(Run.time * .5 + i * .37, 1.0)
		if g < .16: _spark(ci, p + Vector2.from_angle(i * 2.1 + floorf(Run.time * .5 + i * .37) * 1.7) * 26, 7 * sin(PI * g / .16))
	var b := RimeSecrets.sq(D.BIG)
	if not RimeSecrets._of("sung", false) or not _in(b): return
	# its ice on the ground, and the tree as it was that day, with its leaves
	var k := clampf(w.fall / D.FALLS_FOR, 0, 1)
	var r := RandomNumberGenerator.new()
	r.seed = 12
	for i in 34:
		var a := r.randf() * TAU
		var far := r.randf_range(58, 128)
		var long := r.randf_range(7, 20)
		var go := clampf(k * 1.5 - r.randf() * .5, 0, 1)
		var p := b + Vector2.from_angle(a) * lerpf(30, far, 1 - (1 - go) * (1 - go)) - Vector2(0, 40 * sin(PI * go))
		var u := Vector2.from_angle(a + r.randf_range(-1.2, 1.2) + (1 - go) * 5)
		var n := u.orthogonal() * long * .34
		if go >= 1: ci.draw_circle(p + Vector2(2, 3), long * .5, Color(.2, .35, .5, .16), true, -1, true)
		var q := PackedVector2Array([p - u * long * .6, p + n, p + u * long * .7, p - n * .8])
		ci.draw_colored_polygon(q, Color("#bfeaf8"))
		ci.draw_polyline(PackedVector2Array([q[0], q[1], q[2], q[3], q[0]]), Color("#4b93b3"), 1.5, true)
	AshArt.put(ci, "rime/oak", b, 0, 1.02, Color(1, 1, 1, smoothstep(.1, .5, k)))
	for i in 5:
		var q := fmod(w.t * .12 + i * .2, 1.0)
		if k >= 1: ci.draw_circle(b + Vector2(-50 + 24 * i + 14 * sin(q * 9 + i), 30 + 46 * q), 2.4, Color(.72, .93, 1, .9 * (1 - q)), true, -1, true)


static func _spark(ci: CanvasItem, p: Vector2, r: float) -> void:
	for u in [Vector2(1, 0), Vector2(0, 1)]: ci.draw_line(p - u * r, p + u * r, Color(1, 1, 1, .9), 1.7, true)


# ---------------------------------------------------------------- her prints and her den

static func _trail(ci: CanvasItem) -> void:
	if RimeSecrets._of("glove", "") == "taken": return
	for q in RimeSecrets.w.prints:
		var p: Vector2 = q[0]
		if not _in(p, 1150): continue
		var a := RimeSecrets.shown(p)
		if a <= 0: continue
		var u := Vector2.from_angle(q[1])
		var n := u.orthogonal()
		var fresh := maxf(0, a - .9) * 10
		if fresh > 0: _soft(ci, p, 16, Color(.8, .97, 1, .5 * fresh))
		for pass_ in 2:
			var c := Color(.20, .40, .58, .8 * a) if pass_ == 0 else Color(.93, .99, 1, a)
			var more := 1.5 if pass_ == 0 else 0.0
			ci.draw_circle(p - u * 2, 3.4 + more, c, true, -1, true)
			for k in [[2.2, -3.6], [4.8, -1.4], [4.8, 1.4], [2.2, 3.6]]: ci.draw_circle(p + u * k[0] + n * k[1], 1.45 + more, c, true, -1, true)


static func _den(ci: CanvasItem) -> void:
	var p := RimeSecrets.sq(D.DEN)
	if not _in(p): return
	var gone: bool = RimeSecrets._of("glove", "") == "taken"
	# the earth thrown out, the hole, and the pine's torn roots over it
	var earth := PackedVector2Array()
	var hole := PackedVector2Array()
	for i in 26:
		var a := i * TAU / 26
		earth.append(p + Vector2(cos(a) * 41, sin(a) * 30) * (1 + .08 * sin(a * 5 + 1) + .05 * sin(a * 9)))
		hole.append(p + Vector2(cos(a) * 28, sin(a) * 18.5) * (1 + .05 * sin(a * 4)))
	ci.draw_colored_polygon(earth, Color("#5d4630"))
	for i in 22: ci.draw_circle(p + Vector2.from_angle(i * 2.4) * Vector2(36, 26) * (.8 + .24 * sin(i * 3.1)), 2.2 + sin(i * 1.7), Color("#7a6045") if i % 2 else Color("#453220"), true, -1, true)
	ci.draw_colored_polygon(hole, Color("#1c130c"))
	if not gone:
		var cols := ["#c0504a", "#4f78b0", "#d8b65a", "#6a9a62", "#a066a0", "#e8e0cc", "#c67a3c", "#5aa3a0"]
		for i in 15: _glove(ci, p + Vector2.from_angle(i * 2.4 + .4) * Vector2(23, 14) * sqrt((i + 1) / 15.0), i * 1.3, .62, Color(cols[i % 8]))
		if RimeSecrets.w.fox.in < 1:
			for i in 3: AshArt.put(ci, "rime/fox", p + Vector2(-11 + 11 * i, 2 + 3 * (i % 2) + .8 * sin(Run.time * 1.6 + i)), [-1.0, .2, 1.3][i], .42)
	for q in [[-22, -24, -34, -2], [-9, -28, -12, -9], [6, -29, 9, -8], [20, -25, 33, -5], [-29, -18, -45, -12]]:
		var a := p + Vector2(q[0], q[1])
		var b := p + Vector2(q[2], q[3])
		ci.draw_polyline(PackedVector2Array([a, a.lerp(b, .5) + Vector2(4, 1), b]), Color("#1e150d"), 7, true)
		ci.draw_polyline(PackedVector2Array([a, a.lerp(b, .5) + Vector2(4, 1), b]), Color("#6b4c31"), 4, true)
	if gone: return
	var f: Dictionary = RimeSecrets.w.fox
	var run: float = sin(Run.time * 26) * .09 if f.in > 0 and f.in < 1 else .015 * sin(Run.time * 2)
	if f.in < 1: AshArt.put(ci, "rime/fox", f.p, f.turn + PI / 2, .95 * (1 + run) * (1 - .35 * smoothstep(.8, 1, f.in)), Color(1, 1, 1, 1 - smoothstep(.85, 1, f.in)), 4)


static func _glove(ci: CanvasItem, p: Vector2, turn: float, k: float, c: Color) -> void:
	ci.draw_set_transform(p, turn, Vector2.ONE * k)
	for q in [["#241a14", 1.7], [c, 0.0]]:
		var cc := Color(q[0])
		var m: float = q[1]
		ci.draw_circle(Vector2.ZERO, 6.4 + m, cc, true, -1, true)
		for i in 4: ci.draw_line(Vector2(-4.5 + i * 3, -2), Vector2(-6 + i * 4, -11.5 - (1.6 if i in [1, 2] else 0.0)), cc, 3.4 + m * 2, true)
		ci.draw_line(Vector2(4, 1), Vector2(10.5, -3.5), cc, 3.8 + m * 2, true)
		ci.draw_rect(Rect2(-5.6 - m, 4 - m, 11.2 + m * 2, 6 + m * 2), cc.darkened(.22) if m == 0 else cc)
	ci.draw_set_transform(Vector2.ZERO)


## The peg the village has put up for her, with this year's.
static func _peg(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_line(p + Vector2(2, 3), p + Vector2(26, 22), Color(0, 0, 0, .16), 7, true)
	ci.draw_circle(p, 12, Color("#dfeaf3"), true, -1, true)
	ci.draw_line(p, p + Vector2(-3, -30), Color("#1e150d"), 9, true)
	ci.draw_line(p, p + Vector2(-3, -29), Color("#8a6844"), 6, true)
	ci.draw_line(p + Vector2(-3, -25), p + Vector2(10, -26), Color("#1e150d"), 6, true)
	ci.draw_line(p + Vector2(-3, -25), p + Vector2(9.5, -26), Color("#a5825a"), 3.4, true)
	_glove(ci, p + Vector2(9, -12 + .8 * sin(Run.time * 1.4)), PI + .1 * sin(Run.time * 1.4), .9, Color("#c23b36"))


# ---------------------------------------------------------------- the waterfall

static func _ice(ci: CanvasItem, r: Rect2, k: float) -> void:
	var c := r.get_center()
	r = Rect2(c - r.size * k / 2, r.size * k)
	Look.rrect(ci, Rect2(r.position + Vector2(3, 5), r.size), 7, Color(.05, .2, .32, .4))
	Look.rrect(ci, r, 7, Color("#3f8fb0"))
	Look.rrect(ci, r.grow(-2.5), 6, Color("#a5dcee"))
	Look.rrect(ci, Rect2(r.position + Vector2(5, 4), r.size - Vector2(10, 14)), 5, Color("#e4f9ff"))


static func _falls(ci: CanvasItem) -> void:
	if not _in(RimeSecrets.sq([8, 70]), 1500): return
	var w := RimeSecrets.w
	# the ledges' ends: what the fall threw up as it froze, in lumps, and the bank over the path
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for x in range(-1, 16):
		var p := Vector2(x + r.randf_range(-.2, .2), 65.5 + r.randf_range(-.25, .2)) * S
		_lump(ci, p, r.randf_range(30, 42), r)
	var top := PackedVector2Array()
	var foot := PackedVector2Array()
	for i in 42:
		var x := -1.0 + i * 15.9 / 41
		top.append(Vector2(x, 72.95 + .07 * sin(x * 2.3)) * S)
		foot.append(Vector2(x, 73.75 + .1 * sin(x * 1.7 + 1)) * S)
	var under := foot.duplicate()
	for i in range(41, -1, -1): under.append(foot[i] + Vector2(-6, 26))
	ci.draw_colored_polygon(under, Color(.1, .2, .32, .22))
	var face := top.duplicate()
	for i in range(41, -1, -1): face.append(foot[i])
	ci.draw_colored_polygon(face, Color("#4d9dbd"))
	for i in 110:
		var x := r.randf_range(-.9, 14.8)
		var a := Vector2(x, 72.98) * S
		ci.draw_line(a, a + Vector2(r.randf_range(-3, 3), r.randf_range(12, 36)), Color("#d5f4fd", r.randf_range(.25, .8)), r.randf_range(2, 6), true)
	ci.draw_polyline(foot, Color("#2b6d8b", .8), 4, true)
	ci.draw_polyline(top, Color("#f7fdff"), 10, true)
	for i in 3:
		var q: Array = D.STEPS[i]
		var a := RimeSecrets.sq(q[0])
		var b := RimeSecrets.sq(q[1])
		var side := i > 0
		var wet: float = w.wet[i]
		if RimeSecrets.stands(i):
			for k in 3:
				var c := a.lerp(b, [.28, .5, .72][k])
				var s := Vector2(24, 50) if side else Vector2(54, 24)
				_ice(ci, Rect2(c - s / 2, s), lerpf(.3, 1.0, clampf(w.grow[i] * 2 - k * .4, 0, 1)))
		elif wet > 0:
			var m := a.lerp(b, .5)
			var n := (b - a).normalized().orthogonal()
			for k in 9:
				var from := m + n * (k - 4) * 9 + (b - a) * .16
				var fall := fmod(w.t * .8 + k * .31, 1.0)
				ci.draw_line(from, from - (b - a) * .42 * wet, Color(.10, .36, .55, .55 * wet), 6, true)
				ci.draw_circle(from - (b - a) * .42 * fall, 3, Color(.86, .97, 1, .9 * wet), true, -1, true)
			ci.draw_colored_polygon(Pulse._rough(a, D.PUDDLE * .78 * wet, i * 2.0), Color(.10, .33, .50, .42 * wet))
			ci.draw_arc(a, D.PUDDLE * .5 * fmod(w.t * .5, 1.0) * wet, 0, TAU, 26, Color(.86, .97, 1, .5 * (1 - fmod(w.t * .5, 1.0))), 2, true)
	_pick(ci)


static func _lump(ci: CanvasItem, p: Vector2, r: float, rnd: RandomNumberGenerator) -> void:
	var q := func(k: float, o: Vector2) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in 9: out.append(p + o + Vector2.from_angle(i * TAU / 9 + r) * r * k * (1 + .16 * sin(i * 2.3 + r)))
		return out
	ci.draw_colored_polygon(q.call(1.05, Vector2(3, 9)), Color(.05, .2, .32, .3))
	ci.draw_colored_polygon(q.call(1.0, Vector2.ZERO), Color("#3e8cad"))
	ci.draw_colored_polygon(q.call(.88, Vector2(-1, -3)), Color("#8fd0e6"))
	ci.draw_colored_polygon(q.call(.56, Vector2(-5, -8)), Color("#e9faff"))
	rnd.randf()


## A pick for hands we don't have: its head sunk in the ice, the handle out over the edge.
static func _pick(ci: CanvasItem) -> void:
	var a := RimeSecrets.sq(D.HEAD)
	var b := RimeSecrets.sq(D.HAFT)
	var u := a.direction_to(b)
	var n := u.orthogonal()
	ci.draw_line(a + Vector2(8, 16), b + Vector2(14, 26), Color(.03, .12, .2, .35), 17, true)
	ci.draw_line(a, b, Color("#1c130b"), 21, true)
	ci.draw_line(a, b - u * 2, Color("#7b5533"), 16, true)
	ci.draw_line(a - n * 3, b - n * 3 - u * 3, Color("#a67a4c"), 6, true)
	for k in [.38, .74]:      # worn by two hands
		ci.draw_line(a.lerp(b, k - .07), a.lerp(b, k + .07), Color("#d9b27e"), 13, true)
	ci.draw_circle(b, 10.5, Color("#1c130b"), true, -1, true)
	ci.draw_circle(b, 8, Color("#caa272"), true, -1, true)
	ci.draw_arc(b, 4.4, 0, TAU, 16, Color("#8a6238"), 1.6, true)
	# the head, as long as a door, curved, one point in the ice
	var head := PackedVector2Array()
	for q in [[-10, -74], [3, -60], [15, -28], [18, 0], [15, 28], [3, 60], [-10, 74], [-11, 34], [-13, 0], [-11, -34]]: head.append(a + u * q[0] + n * q[1])
	var out := PackedVector2Array()
	for p in head: out.append(a + (p - a) * 1.07)
	ci.draw_colored_polygon(out, Color("#14181d"))
	ci.draw_colored_polygon(head, Color("#78838e"))
	ci.draw_polyline(PackedVector2Array([head[0], head[1], head[2], head[3], head[4], head[5], head[6]]), Color("#c3ced6"), 4, true)
	sign_(ci, a + n * 27 + u * 2, 9, Color("#22282e"), 2)
	for q in [[-14, -52, 20], [-18, -22, 17], [-17, 12, 16], [-15, 54, 21]]:
		ci.draw_circle(a + u * q[0] + n * q[1], q[2], Color("#5aa6c4"), true, -1, true)
		ci.draw_circle(a + u * (q[0] - 2) + n * q[1] + Vector2(-2, -3), q[2] * .82, Color("#d3f3fd"), true, -1, true)
	if not Treasures.found("whistle"):
		var h := a.lerp(b, .88)
		ci.draw_line(h - n * 9, h + n * 12, Color("#33241a"), 3, true)
		_bone(ci, h + n * 14, h + n * 44 + Vector2(3 * sin(Run.time * 1.2), 0), 1.0)


static func _bone(ci: CanvasItem, a: Vector2, b: Vector2, k: float) -> void:
	for q in [[Color("#2a2119"), 3.0], [Color("#efe5cb"), 0.0]]:
		ci.draw_line(a, b, q[0], (6 + q[1]) * k, true)
		ci.draw_circle(a, (4.4 + q[1] / 2) * k, q[0], true, -1, true)
		ci.draw_circle(b, (5 + q[1] / 2) * k, q[0], true, -1, true)
	for i in 3: ci.draw_circle(a.lerp(b, .4 + i * .16), 1.3 * k, Color("#4a3a2a"), true, -1, true)


## The sign of the city of ice: a channel open between two walls, and what comes down it. (Also on the altar in the river valley, one day.)
static func sign_(ci: CanvasItem, c: Vector2, r: float, col: Color, wide: float) -> void:
	for s in [-1, 1]: ci.draw_polyline(PackedVector2Array([c + Vector2(s * r * .95, -r), c + Vector2(s * r * .42, -r * .25), c + Vector2(s * r * .42, r)]), col, wide, true)
	for i in 3: ci.draw_line(c + Vector2(0, -r * .95 + i * r * .72), c + Vector2(0, -r * .55 + i * r * .72), col, wide, true)


# ---------------------------------------------------------------- the savings

static func _hoard(ci: CanvasItem) -> void:
	var p := RimeSecrets.sq(D.HOARD)
	if not _in(p): return
	var w := RimeSecrets.w
	var k: float = w.ice if w.ent != null else 0.0
	ci.draw_colored_polygon(Pulse._rough(p + Vector2(0, 4), 50, 2.0, .09), Color("#e9f4fa"))
	ci.draw_colored_polygon(Pulse._rough(p + Vector2(0, 4), 42, 2.0, .09), Color("#6fb3cc") if w.ent != null else Color("#35738f"))
	if w.ent == null: return
	Look.rrect(ci, Rect2(p + Vector2(-20, -13), Vector2(40, 28)), 5, Color(.16, .10, .07, .95))
	ci.draw_line(p + Vector2(-20, -3), p + Vector2(20, -3), Color(.8, .62, .3, .95), 3, true)
	ci.draw_colored_polygon(Pulse._rough(p, 40, 5.0, .1), Color(.72, .91, .97, .2 + .45 * k))
	for i in 4: ci.draw_line(p + Vector2(-28 + i * 13, 14 - 5 * i), p + Vector2(-14 + i * 13, -16 + 3 * i), Color(1, 1, 1, .5), 2.4, true)
	var cracks := int((1 - k) * 9)
	for i in cracks:
		var a := i * 2.4 + .6
		var m := p + Vector2.from_angle(a) * 19
		ci.draw_polyline(PackedVector2Array([p + Vector2.from_angle(a + .4) * 5, m, p + Vector2.from_angle(a - .22) * 38]), Color("#1c4d66"), 2.2, true)


# ---------------------------------------------------------------- what is written over it

## Five lines and what sounds on them: a note sits on the line of how high it is. gap: the one that is missing at the end.
static func staff(ci: CanvasItem, at: Vector2, notes: Array, slots: int, a: float, gap := false, beside := false) -> void:
	var wide := 26.0 + slots * 20
	var r := Rect2(at.x - wide / 2, at.y - 62, wide, 54)
	Look.rrect(ci, r.grow(2), 9, Color("#3a2c20", a))
	Look.rrect(ci, r, 8, Color("#f6efdc", a))
	if beside: ci.draw_colored_polygon(PackedVector2Array([r.position + Vector2(1, 20), r.position + Vector2(1, 34), r.position + Vector2(-10, 27)]), Color("#f6efdc", a))
	else: ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -9), at + Vector2(7, -9), at + Vector2(0, 1)]), Color("#f6efdc", a))
	for i in 5: ci.draw_line(Vector2(r.position.x + 7, r.end.y - 9 - i * 9), Vector2(r.end.x - 7, r.end.y - 9 - i * 9), Color("#3a2c20", .38 * a), 1.2)
	for i in notes.size():
		var p := Vector2(r.position.x + 23 + i * 20, r.end.y - 9 - int(notes[i]) * 9)
		ci.draw_circle(p, 5.4, Color("#2c4f86", a), true, -1, true)
	if gap: ci.draw_arc(Vector2(r.position.x + 23 + (slots - 1) * 20, r.get_center().y), 5.4, 0, TAU, 7, Color("#a0522d", .75 * a), 1.6, true)


static func words(ci: CanvasItem) -> void:
	if not RimeSecrets.on() or Run.quiet: return
	var w := RimeSecrets.w
	for i in D.TREES.size():
		var ago: float = Run.time - w.ring[i]
		if ago < 2.4: staff(ci, RimeSecrets.sq(D.TREES[i]) + Vector2(0, -34), [D.NOTES[i]], 1, clampf((2.4 - ago) * 3, 0, 1))
	var h := RimeSecrets.humming()
	if h >= 0 and RimeSecrets.ilse() != Vector2.INF:
		var n := mini(RimeSecrets._notes(), int(h / D.HUM_NOTE) + 1)
		var full := RimeSecrets._notes() * D.HUM_NOTE + D.HUM_HOLDS
		staff(ci, RimeSecrets.ilse() + Vector2(104, 34), D.SONG.slice(0, n).map(func(k): return D.NOTES[k]), 5, clampf((full - h) * 3, 0, 1), RimeSecrets._notes() < 5 and n == 4, true)
	if w.say != "" and w.say_t < 7: TroubleLayer.bubble_on(ci, Run.P.position + Vector2(0, -40), RimeSecrets.T(w.say), clampf((7 - w.say_t) * 3, 0, 1) * minf(1, w.say_t * 5))
	elif Run.talk_to.begins_with("rime:"):
		var k := Run.talk_to.get_slice(":", 1).get_slice("-", 0)
		Look.wtext(ci, Look.BODY, 14, RimeSecrets.T(RimeSecretWords.P[k]).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

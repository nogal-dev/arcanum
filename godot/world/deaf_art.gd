class_name DeafArt
## What Deaf draws, by code (stand-ins): a stone olm, pale, flat-headed and without eyes, whose back is a row of slabs one over another and who
## breathes through tufts of crystal; the rock she pushes up as she goes by underneath; the stones to throw; Brida's shield; and the gravel.

const INK := Color("#1b1714")
const PALE := [Color("#c9c1b0"), Color("#bdb4a2"), Color("#d2cbbc")]
const BELLY := Color("#8f8676")
const TUFT := [Color("#e8a0b4"), Color("#d47c98"), Color("#f6d2dc")]
const ROCK := [Color("#85807a"), Color("#77726c"), Color("#928d86")]


## Half her width, from the nose (0) to the tail (1).
static func _wide(k: float) -> float:
	if k < .06: return lerpf(15, 21, k / .06)
	if k < .16: return lerpf(21, 17, (k - .06) / .1)
	if k < .45: return lerpf(17, 27, (k - .16) / .29)
	return lerpf(27, 3, pow((k - .45) / .55, 1.25))


static func beast(e: Enemy) -> void:
	if e.sunk or not Deaf.on() and not e.has_meta("page"): return
	var W := Hunts.w
	if W.state in ["coil", "split"]: return _coil(e, e.position, W.crack, 1.0)
	_body(e, e.position, W.path, W.a, W.b, W.broken, 1.0 if W.state in ["stuck", "held", "down"] else 0.0, true)


## Along the path: the shadow, the legs, the slabs from the tail on, and the head over all.
static func _body(ci: CanvasItem, at: Vector2, path: PackedVector2Array, a: float, b: float, broken: bool, limp: float, live: bool) -> void:
	if path.size() < 2: return
	var from := maxf(a, b - DeafData.LONG)
	var n := maxi(2, ceili((b - from) / 17.0))
	var mid := PackedVector2Array()
	var half := []
	for i in n + 1:
		var s := lerpf(from, b, float(i) / n)
		var p := _on(path, s)
		var u := (_on(path, s + 6) - _on(path, s - 6)).normalized()
		var k := (b - s) / DeafData.LONG
		var sway := sin(Run.time * (5.0 if limp > 0 else 2.2) + k * 9) * 9 * k * (1 if live else 0)
		mid.append(p + u.orthogonal() * sway - at)
		half.append(_wide(k))
	var show_head := live == false or b <= _whole(path) + 1
	for i in n: Shade.line(ci, mid[i] + Vector2(5, 7), mid[i + 1] + Vector2(5, 7), half[i] * 2.0)
	# four short legs, that push at the rock
	for q in [.24, .62]:
		var j := roundi(n * (1 - q * DeafData.LONG / maxf(b - from, 1)))
		if j < 1 or j >= n: continue
		var u: Vector2 = (mid[j] - mid[j - 1]).normalized()
		for m in [-1, 1]:
			var o: Vector2 = mid[j] + u.orthogonal() * m * half[j] * .8
			var f: Vector2 = o + u.orthogonal() * m * 25 + u * (10 + 8 * sin(Run.time * 6 + m * 1.4 + q * 5) * (1 if live else 0))
			for w_ in [[16.0, INK, 8.0, 7.0], [10.5, PALE[1], 5.4, 3.2]]:
				ci.draw_line(o, f, w_[1], w_[0], true)
				for t in 3: ci.draw_line(f, f + u.rotated((t - 1) * .6 + m * .4) * 13, w_[1], w_[3], true)
				ci.draw_circle(f, w_[2], w_[1], true, -1, true)
	for w_ in [2.6, -.6]:
		for i in n + 1: ci.draw_circle(mid[i], maxf(1, half[i] + w_), INK if w_ > 0 else BELLY, true, -1, true)
	for i in n:
		var u: Vector2 = (mid[i + 1] - mid[i]).normalized()
		_plate(ci, mid[i].lerp(mid[i + 1], .5), u, half[i] * .98, i, broken and i % 3 != 0)
	# (what is still in the rock goes off into the dark of the hole)
	if from > 0 or b < DeafData.LONG - 4: for q in [[1.0, .55], [.5, .5]]: ci.draw_circle(mid[0] - (mid[1] - mid[0]).normalized() * 6, (half[0] + 1) * q[0] + 2, Color(.08, .06, .05, q[1]), true, -1, true)
	if show_head: _head(ci, mid[n], (mid[n] - mid[n - 1]).normalized(), limp, live)
	if live:
		Hits.limb(mid, 21)


static func _on(pts: PackedVector2Array, s: float) -> Vector2:
	if s <= 0: return pts[0]
	for i in range(1, pts.size()):
		var d := pts[i - 1].distance_to(pts[i])
		if s <= d: return pts[i - 1].lerp(pts[i], s / maxf(d, .001))
		s -= d
	return pts[-1]
static func _whole(pts: PackedVector2Array) -> float: return Deaf._long(pts)


static func _plate(ci: CanvasItem, p: Vector2, u: Vector2, h: float, i: int, gone: bool) -> void:
	var v := u.orthogonal()
	if gone:
		ci.draw_circle(p, h * .5, Color("#a08d80"), true, -1, true)
		return
	var j := OrbFX.rnd(i * 7 + 3) * .22
	var pts := PackedVector2Array([p + u * 14 + v * h * .1, p + u * 8 + v * h * (.72 + j), p - u * 5 + v * h * .98, p - u * 11 + v * h * .4, p - u * 9 - v * h * .5, p - u * 4 - v * h * .98, p + u * 9 - v * h * (.86 - j)])
	ci.draw_colored_polygon(pts, PALE[i % 3])
	ci.draw_polyline(PackedVector2Array([pts[6], pts[0], pts[1], pts[2]]), Color(INK, .85), 2.0, true)
	ci.draw_line(p + v * h * .5 + u * 2, p + v * h * .1 + u * 5, Color(1, 1, 1, .3), 2, true)


static func _head(ci: CanvasItem, p: Vector2, u: Vector2, limp: float, live: bool) -> void:
	var v := u.orthogonal()
	# what she breathes with trembles
	for m in [-1, 1]:
		for k in 3:
			var a: float = (u.angle() + PI) - m * (.65 + k * .42)
			var o: Vector2 = p - u * 17 + v * m * 17
			var tip := o + Vector2.from_angle(a + sin(Run.time * 9 + k + m) * .09 * (1 + limp) * (1 if live else 0)) * (34 - k * 3)
			var s := (tip - o).normalized().orthogonal() * 6.4
			var pts := PackedVector2Array([o, o.lerp(tip, .55) + s, tip, o.lerp(tip, .55) - s])
			ci.draw_colored_polygon(pts, TUFT[k % 2])
			ci.draw_line(o, tip, TUFT[2], 1.6, true)
			pts.append(pts[0])
			ci.draw_polyline(pts, INK, 1.8, true)
	var shape := PackedVector2Array([p + u * 25 + v * 6, p + u * 19 + v * 15, p + u * 2 + v * 21, p - u * 18 + v * 19, p - u * 27 + v * 8, p - u * 27 - v * 8, p - u * 18 - v * 19, p + u * 2 - v * 21, p + u * 19 - v * 15, p + u * 25 - v * 6])
	ci.draw_colored_polygon(shape, PALE[2])
	ci.draw_colored_polygon(PackedVector2Array([p + u * 12 + v * 8, p - u * 16 + v * 9, p - u * 20 - v * 6, p + u * 10 - v * 9]), PALE[2].lightened(.25))
	shape.append(shape[0])
	ci.draw_polyline(shape, INK, 2.6, true)
	# (where eyes would be, the stone goes on; a wide mouth all round the front)
	ci.draw_polyline(PackedVector2Array([p + u * 4 + v * 17, p + u * 15 + v * 10.5, p + u * 19, p + u * 15 - v * 10.5, p + u * 4 - v * 17]), Color("#6d5f58"), 2.4, true)
	for m in [-1, 1]: ci.draw_circle(p + u * 21 + v * m * 3.4, 1.4, INK, true, -1, true)


## Shut up in a ring, plate against plate; the cracks go in from the edge.
static func _coil(ci: CanvasItem, _at: Vector2, crack: float, k: float) -> void:
	var live := ci is Enemy
	if live:
		Shade.disc(ci, Vector2(6, 8), 62 * k)
		Hits.round_(Vector2.ZERO, 58)
	ci.draw_circle(Vector2.ZERO, 62 * k, INK, true, -1, true)
	ci.draw_circle(Vector2.ZERO, 59 * k, BELLY, true, -1, true)
	for r in [[45.0, 15, 0], [20.0, 7, 3]]:
		for i in int(r[1]):
			var a: float = TAU * i / r[1] + r[2]
			_plate(ci, Vector2.from_angle(a) * r[0] * k, Vector2.from_angle(a + PI / 2), 17.0 * k, i + int(r[2]), false)
	ci.draw_circle(Vector2.ZERO, 7 * k, PALE[1], true, -1, true)
	if crack <= 0: return
	for i in 7:
		var a := i * TAU / 7 + .3
		var pts := PackedVector2Array()
		for j in 5: pts.append(Vector2.from_angle(a + (OrbFX.rnd(i * 5 + j) - .5) * .35) * lerpf(60, 60 - 52 * crack, j / 4.0) * k)
		ci.draw_polyline(pts, INK, 5, true)
		ci.draw_polyline(pts, Color("#ffd9a0") if crack >= 1 else Color("#e8f4ff"), 2.2, true)


# ---------------------------------------------------------------- the ground

## A slab of the step pushed up; k, how far up it still is.
static func slab(v: Node2D, p: Vector2, a: float, k: float, n: int) -> void:
	var u := Vector2.from_angle(a)
	var s := u.orthogonal()
	for m in [-1, 1]:
		var o: Vector2 = p + s * m * (9 + 4 * OrbFX.rnd(n + m)) + u * 6 * OrbFX.rnd(n + 5 * m)
		var h: float = (11 + 6 * OrbFX.rnd(n + 9 * m)) * lerpf(.7, 1.0, k)
		var pts := PackedVector2Array([o + u * h + s * m * 2, o + s * m * h * .8, o - u * h * .9 + s * m * 3, o - s * m * h * .5])
		v.draw_colored_polygon(Transform2D(0, Vector2(3, 4) * k) * pts, Color(0, 0, 0, .28 * k))
		v.draw_colored_polygon(pts, Color(ROCK[absi(n + m) % 3], k))
		pts.append(pts[0])
		v.draw_polyline(pts, Color(INK, .8 * k), 1.8, true)
	v.draw_line(p - u * 9, p + u * 9, Color(INK, .7 * k), 4.5, true)


static func hole(v: Node2D, p: Vector2, k: float, n: int) -> void:
	HuntArt._blot(v, p, 33, Color(.42, .39, .36, k), n)
	HuntArt._blot(v, p, 25, Color(.10, .08, .07, k), n + 1)
	for i in 9:
		var q := p + Vector2.from_angle(TAU * i / 9 + n) * (32 + 8 * OrbFX.rnd(n + i))
		HuntArt._rock(v, q, (5 + 5 * OrbFX.rnd(n + i * 3)) * k, n + i)


static func ground(v: Node2D) -> void:
	var W := Hunts.w
	if not W.has("state"): return
	for q in W.holes:
		var k := minf(1, q.t / 2.0)
		if q.has("bit"): _plate(v, q.p, Vector2.from_angle(q.n * 1.7), 15.0 * k, q.n, false)
		else: hole(v, q.p, k, q.n)
	for q in W.slabs:
		if q.a >= 0 or q.has("n"): slab(v, q.p, q.a, clampf(q.t / 1.5, 0, 1), q.n)
		else:      # (what touched the ground, spreading in it)
			var k: float = 1 - q.t / .5
			v.draw_arc(q.p, 8 + q.r * k, 0, TAU, 30, Color(.95, .9, .78, .4 * (1 - k)), 2, true)
	if W.has("corpse"): _body(v, Vector2.ZERO, W.corpse.path, W.corpse.a, W.corpse.b, true, 0.0, false)
	for i in W.stones.size(): if i != W.took: HuntArt._rock(v, W.stones[i].p, DeafData.STONE_R, W.stones[i].n)
	if W.state == "warn" and W.s > .3: for i in 7:
		var q: Vector2 = W.bite + Vector2.from_angle(i * 2.4 + W.s * 3) * (14 + 7 * i)
		HuntArt._rock(v, q + Vector2(randf_range(-2, 2), randf_range(-2, 2)), 4 + i % 3, i)
	if W.state == "cover" or W.state == "charge": _shelter(v)


## Behind Brida's shield, the ground that nothing will reach.
static func _shelter(v: Node2D) -> void:
	var W := Hunts.w
	if W.state != "cover" or W.e == null: return
	var b: Vector2 = W.with.brida.position
	var u: Vector2 = (b - W.e.position).normalized()
	var s := u.orthogonal() * DeafData.BEHIND
	v.draw_colored_polygon(PackedVector2Array([b + s * .7, b - s * .7, b - s + u * DeafData.BACK, b + s + u * DeafData.BACK]), Color(.62, .82, 1, .2 + .06 * sin(Run.time * 7)))


static func over(v: Node2D) -> void:
	var W := Hunts.w
	if not W.has("state"): return
	if W.took >= 0 and W.took < W.stones.size() and beast_out(): HuntArt._rock(v, Deaf.along(W.b + 14), DeafData.STONE_R, W.stones[W.took].n)
	if W.e != null: for g in W.gravel: _gravel(v, g.r)
	if W.hand:
		HuntArt._rock(v, Run.P.position + Vector2.from_angle((Run.P.aim - Run.P.position).angle()) * 17, 11, W.n)
		var to := Deaf._spot()
		for i in 5: v.draw_circle(Run.P.position.lerp(to, (i + 1.5) / 7.0), 2, Color(1, .92, .7, .5), true, -1, true)
		v.draw_arc(to, 17, 0, TAU, 28, Color(1, .92, .7, .8), 2, true)
	if not W.fly.is_empty():
		var p: Vector2 = W.fly.from.lerp(W.fly.to, W.fly.t)
		v.draw_circle(p + Vector2(4, 8), 9, Color(0, 0, 0, .25), true, -1, true)
		HuntArt._rock(v, p - Vector2(0, sin(W.fly.t * PI) * 60), 13, W.fly.n)
	# a spell waiting on her shield
	if W.spell != "" and W.state in ["cover", "charge"]:
		var c := Color(MagicData.ELEMENTS[W.spell].c)
		var b: Mate = W.with.brida
		var at := b.position + Vector2.from_angle(b.look) * 26
		for i in 3: v.draw_arc(at, 20 + i * 5 + 2 * sin(Run.time * 12 + i), b.look - 1.2, b.look + 1.2, 18, Color(c, .95 - i * .28), 4 - i, true)


static func beast_out() -> bool: return Hunts.w.e != null and not Hunts.w.e.sunk


## One breath: a front of small stones, that opens round Brida and leaves a gap behind her.
static func _gravel(v: Node2D, r: float) -> void:
	var e: Enemy = Hunts.w.e
	var k := clampf(1.15 - r / DeafData.GRAVEL_R, 0, 1)
	for i in 150:
		var a := i * 2.39996
		var p := e.position + Vector2.from_angle(a) * (r - 60 * OrbFX.rnd(i * 3))
		if Deaf.behind(p) or not Deaf.in_arena(p): continue
		var u := Vector2.from_angle(a)
		v.draw_line(p - u * 16, p, Color(.86, .8, .7, .4 * k), 2.4, true)
		v.draw_circle(p, 2.6 + 3 * OrbFX.rnd(i), Color(INK, k), true, -1, true)
		v.draw_circle(p, 1.4 + 3 * OrbFX.rnd(i), Color(ROCK[i % 3].lightened(.2), k), true, -1, true)


static func sign_(v: Node2D, i: int, p: Vector2) -> void:
	match i:
		0: for k in 6: slab(v, p + Vector2(-44 + k * 17, sin(k * 1.7) * 6), .1, 1.0, k * 3)
		1:
			for k in 40: v.draw_circle(p + Vector2.from_angle(k * 2.4) * 6 * sqrt(k), 2 + 2 * OrbFX.rnd(k), Color(.78, .74, .68, .55), true, -1, true)
			for k in 9:
				var o := p + Vector2(-40 + k * 11, 12 * sin(k * 1.3))
				for t in [-1, 0, 1]: v.draw_line(o, o + Vector2(-9, t * 4 + 2), Color(.13, .11, .1, .6), 2, true)
		2:
			hole(v, p, 1.0, 7)
			v.draw_arc(p, 13, 0, PI, 20, INK, 10, true)
			v.draw_arc(p, 13, .06, PI - .06, 20, Color("#6b4a34"), 6.5, true)
			v.draw_arc(p, 6, 0, PI, 14, Color("#865f43"), 8, true)


# ---------------------------------------------------------------- the two of them

## Brida's shield, taller than she is: before her, wide, with an iron rim. In her own frame, looking up.
static func shield(x: Mate) -> void:
	var up := 1.0 if Deaf.on() and Hunts.w.state in ["cover", "charge"] or x.foe != null else 0.0
	var at := Vector2(-20, -14).lerp(Vector2(0, -33), up)
	var c := Color(1, 1, 1, x.alpha)
	var half := Vector2(33, 8)
	for q in [[1.0, "#15181d"], [.9, "#8d98a4"], [.8, "#3f5f86"], [.5, "#4f74a0"]]:
		var pts := PackedVector2Array()
		for k in 9: pts.append(at + Vector2(lerpf(-1, 1, k / 8.0) * half.x * q[0], -half.y * q[0] * (1 - .55 * pow(lerpf(-1, 1, k / 8.0), 2))))
		for k in 9: pts.append(at + Vector2(lerpf(1, -1, k / 8.0) * half.x * q[0], half.y * q[0] * .75))
		x.draw_colored_polygon(pts, Color(q[1]) * c)
	x.draw_circle(at, 4.4, Color("#15181d") * c)
	x.draw_circle(at, 3.2, Color("#c9d1d8") * c)


static func page(c: CanvasItem, at: Vector2, r: float) -> void:
	var path := PackedVector2Array()
	for i in 24:
		var k := i / 23.0
		path.append(Vector2(sin(k * 5.4 + .5) * 62, 118 - k * 236))
	c.draw_set_transform_matrix(HuntArt.askew * Transform2D(0, Vector2.ONE * r / 150.0, 0, at))
	var whole := Deaf._long(path)
	_body(c, Vector2.ZERO, path, 0.0, whole, false, 0.0, false)
	c.draw_set_transform_matrix(HuntArt.askew)

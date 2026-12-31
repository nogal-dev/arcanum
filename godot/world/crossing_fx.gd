class_name CrossingFX
## What the elements that leave no way across do at a crossing, and what makes a place worse (v0.196): fire that boils on the river
## or falls lost into a chasm, wind that combs it, lightning and the fish, steel that melts, lava that spits. Drawn on CrossingArt's
## layers, in the map's own units; the crossing's fx say what ({do, el, p, n, t, life}) and its burning, where the ground burns.

const S := 48.0
const BOLT := [[Color("#5a3606"), 1.75], [Color("#e8a21c"), 1.2], [Color("#ffe14a"), .8], [Color("#fffbd6"), .38]]
## Where each fish leaps: along the river, across it, which way, when and for how long.
const FISH := [[.85, -.2, -2.5, .12, .62], [-.95, -.05, .7, .2, .7], [1.35, .2, 2.6, .27, .66], [-.25, .15, -.7, .16, .58], [-1.75, -.25, 1.5, .33, .6]]
const LEAF := Color("#6fae3d")


static func rnd(n: float) -> float: return CrossingArt.rnd(n)
static func seg(t: float, a: float, b: float) -> float: return CrossingArt.seg(t, a, b)
static func lens(x: float) -> float: return CrossingArt.lens(x)


## The axes of one: from its middle, x over the water and y down it, in squares.
static func _axes(f: Dictionary) -> Transform2D:
	var down: Vector2 = f.n.orthogonal()
	if down.y < 0: down = -down
	return Transform2D(f.n * S, down * S, f.p)


static func _line(ci: Node2D, P: PackedVector2Array, w: float, col: Color) -> void: if P.size() > 1: ci.draw_polyline(P, col, w, true)

static func _clump(ci: Node2D, p: Vector2, r: float, n: float, col: Color) -> void:
	if r < .5: return
	var P := PackedVector2Array()
	if r > 12:      # (a big one, with a softer edge)
		for i in 24: P.append(p + Vector2.from_angle(i * TAU / 24) * r * (.95 + .1 * sin(i * TAU / 12 + n * 5) + .08 * sin(i * TAU / 8 + n * 9) + .05 * sin(i * TAU / 4.8 + n * 3)))
	else: for i in 9: P.append(p + Vector2.from_angle(i * TAU / 9) * r * (.72 + .5 * rnd(n + i * 1.7)))
	ci.draw_colored_polygon(P, col)


## A ribbon in the map's units.
static func _ribbon(ci: Node2D, P: PackedVector2Array, w: Callable, col: Color) -> void:
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	var m := P.size()
	for i in m:
		var d := (P[mini(i + 1, m - 1)] - P[maxi(i - 1, 0)]).normalized().orthogonal() * maxf(.12, w.call(i / float(m - 1)))
		up.append(P[i] + d)
		down.append(P[i] - d)
	for i in m - 1:
		ci.draw_primitive(PackedVector2Array([up[i], up[i + 1], down[i + 1]]), PackedColorArray([col, col, col]), PackedVector2Array())
		ci.draw_primitive(PackedVector2Array([up[i], down[i + 1], down[i]]), PackedColorArray([col, col, col]), PackedVector2Array())


static func _jag(a: Vector2, b: Vector2, n: float, amp: float) -> PackedVector2Array:
	var m := maxi(3, roundi(a.distance_to(b) / 15))
	var o := (b - a).normalized().orthogonal()
	var P := PackedVector2Array()
	for i in m + 1: P.append(a.lerp(b, i / float(m)) + (o * amp * (.1 + 1.5 * pow(rnd(n + i * 3), 1.4)) * (1 if i % 2 else -1) if i > 0 and i < m else Vector2.ZERO))
	return P


static func _bolt(ci: Node2D, P: PackedVector2Array, w: float) -> void: for q in BOLT: _ribbon(ci, P, func(p): return w * q[1] * (1.25 - .95 * p), q[0])


# ---------------------------------------------------------------- on the water, the lava or in the gap

static func low(art: CrossingArt) -> void:
	var ci := art.low
	var by := art.by
	var W: float = by.site.w / S
	for f in by.fx:
		var x := _axes(f)
		var t: float = f.t
		match f.do:
			"steam": _boil(ci, x, t)
			"foam": _comb(ci, x, t, W)
			"zap", "sparks":
				if by.site.kind == "chasm": _depths(ci, x, t, W)
				else: _net(ci, x, t, W, by.site.kind == "river")
			"melt": _melting(art, x, t, W)
			"fall": _falling(ci, x, t, W, f.get("el", "fire"))
			"spit": _crater(ci, f.p, t)
	# the things that float while the river is out: leaves, that go with it
	if by.flood > 0:
		var k := by.swollen()
		var L := by.stretch(900)
		for i in range(0, L.size() - 1, 6):
			var o := (L[i + 1] - L[i]).normalized()
			if o.y < 0: o = -o
			var p: Vector2 = L[i] + o.orthogonal() * (rnd(L[i].x) - .5) * W * S + o * fposmod(Run.time * 40 + rnd(i) * 144, 144)
			_leaf(ci, p, Run.time * .8 + i, 8, k)


static func _leaf(ci: Node2D, p: Vector2, a: float, l: float, k: float) -> void:
	var d := Vector2.from_angle(a) * l
	var P := PackedVector2Array([p - d * .5, p - d * .1 + d.orthogonal() * .3, p + d * .5, p - d * .1 - d.orthogonal() * .3])
	ci.draw_colored_polygon(P, Color(LEAF, k))
	_line(ci, P + PackedVector2Array([P[0]]), 1.0, Color(CrossingArt.INK, k))


## It boils where it falls.
static func _boil(ci: Node2D, x: Transform2D, t: float) -> void:
	var k := CrossingArt.eo(seg(t, 0, .35)) * (1 - seg(t, 1.8, 2.9))
	if k <= 0: return
	for q in [[1.15, Color("#c1440e"), .22], [.8, Color("#ffb347"), .4], [.4, Color("#fff2c0"), .7]]: _clump(ci, x.origin, q[0] * S, q[0] + int(t * 12), Color(q[1], q[2] * (1 - seg(t, .1, .7))))
	for i in 14:
		var p: Vector2 = x * (Vector2.from_angle(i * 2.4) * .95 * sqrt(rnd(i * 3)) * k)
		_clump(ci, p, (.2 + .1 * rnd(i)) * S * k, i + int(t * 8), Color("#a9dcf2", .3 * k))
	for i in 60:
		if rnd(i * 13) < seg(t, .5, 1.7) * .75: continue
		var v := fposmod(t * (1.8 + 1.4 * rnd(i)) + rnd(i * 5), 1)
		var p: Vector2 = x * (Vector2.from_angle(rnd(i * 3) * TAU) * sqrt(rnd(i * 7)) * 1.1 * k + Vector2(0, v * .12))
		var r := (.03 + .075 * rnd(i * 9)) * minf(1, v * 2) * k * S
		if v < .8:
			ci.draw_circle(p, r, Color("#bee4f6", .75))
			ci.draw_arc(p, r, 0, TAU, 12, Color("#f3fbff"), .9, true)
			ci.draw_circle(p - Vector2.ONE * r * .3, r * .25, Color.WHITE)
		else: for j in 4: _line(ci, PackedVector2Array([p + Vector2.from_angle(j * TAU / 4 + i) * r, p + Vector2.from_angle(j * TAU / 4 + i) * r * 1.6]), .8, Color("#f3fbff", .8))


## The wind combs it from bank to bank, and leaves foam that turns with the current until its bubbles go one by one.
static func _comb(ci: Node2D, x: Transform2D, t: float, W: float) -> void:
	for i in 7:
		for j in 4:
			var u := (t - .12 - j * .42 - .36 * rnd(i * 3 + j * 5)) / 1.25
			if u <= 0 or u >= 1: continue
			var d := -W / 2 + .3 + u * (W - .5)
			var w := (i - 3) * .74 + .5 * (rnd(i * 3 + j) - .5)
			var l := .34 + .4 * pow(rnd(i * 7 + j), 1.5)
			var a := minf(1, u * 5) * (1 - CrossingArt.ei(u))
			for q in [[-.07, 1.0, 3.0, Color("#12345c", .45 * a)], [0.0, 1.0, 1.4, Color(1, 1, 1, a)], [.1, .75, .9, Color("#d8ecf5", .55 * a)], [.21, .5, .7, Color("#d8ecf5", .35 * a)]]:
				var P := PackedVector2Array()
				for m in 13:
					var v := m / 6.0 - 1
					P.append(x * Vector2(d - q[0] - (.02 + .2 * rnd(i * 5 + j)) * v * v - .02 * sin(v * 6 + i * 3 + j), w + v * l * q[1]))
				_ribbon(ci, P, func(p): return q[2] * lens(p), q[3])
			for m in 6: ci.draw_circle(x * Vector2(d - .06 - .3 * rnd(m * 7 + j + i), w + (rnd(m * 3 + i) - .5) * 1.5 * l), .5 + .8 * rnd(m + i * 3), Color("#eef8fc", a))
	for i in 26:
		var u := (t - .8 - 1.3 * rnd(i * 3)) / 1.8
		if u <= 0 or u >= 1: continue
		var o := Vector2(-W / 2 + W * (.12 + .76 * rnd(i * 5)), (rnd(i * 7) - .5) * 5 + u * .9)
		for j in 7:
			if u > .35 + .6 * rnd(i + j * 3): continue
			var r := .04 + .09 * rnd(j + i * 9)
			ci.draw_circle(x * (o + Vector2.from_angle(j * TAU / 7 + u * 1.5 + i) * r * Vector2(1.6, .9)), (.02 + .035 * rnd(j * 5 + i)) * S, Color("#f4fbfe") if j % 3 else Color("#cfe6f2"))


## Lightning from bank to bank, a different net each time you look, and where the fish go in and out.
static func _net(ci: Node2D, x: Transform2D, t: float, W: float, fish: bool) -> void:
	var f := int(t * 17)
	var a := 1 - seg(t, .7, .95)
	if a > 0:
		for q in [[2.6, .1], [1.7, .12], [.9, .14]]: _clump(ci, x * Vector2(-W * .1, 0), q[0] * S, f + q[0], Color(1, .95, .6, q[1] * a * (.35 if f % 3 == 2 else 1.0)))
		var far := CrossingArt.eo(seg(t, 0, .16))
		for i in 5:
			if (f + i) % 4 == 3: continue
			var A := Vector2(-W / 2 + .1, (i - 2) * .16 + .2 * (rnd(f * 3 + i) - .5))
			var B := Vector2(lerpf(A.x, W / 2 if i > 0 and i < 4 else W * .12 + rnd(f + i) * .8, far), ((i - 2) * 1.15 + .8 * (rnd(f * 5 + i) - .5)) * far)
			var P := _jag(x * A, x * B, f * 7 + i * 13, 8)
			_bolt(ci, P, (1.6 + rnd(f + i)) * (.5 + .5 * a))
			for b in range(1, P.size() - 1, 2):
				if rnd(f * 11 + i * 5 + b) > .45: _bolt(ci, _jag(P[b], P[b] + Vector2.from_angle(rnd(f + b * 3 + i) * TAU) * (.3 + .4 * rnd(f * 2 + b)) * S, f + b, 4), .8)
	if not fish: return
	for i in FISH.size():
		var q: Array = FISH[i]
		var p: Vector2 = x * Vector2(q[1] * W, q[0])
		var out := p + Vector2.from_angle(q[2]) * .95 * S
		_splash(ci, p, (t - q[3]) / .5, 9, i * 5)
		_splash(ci, out, (t - q[3] - q[4]) / .5, 11, i * 7 + 2)
		var u: float = (t - q[3]) / q[4]
		if u > 0 and u < 1:
			ci.draw_set_transform(p.lerp(out, u) + Vector2(8, 15) * lens(u), q[2], Vector2(1, .45))
			ci.draw_circle(Vector2.ZERO, 8, Color("#06121f", .4 - .14 * lens(u)))
			ci.draw_set_transform(Vector2.ZERO)


static func _splash(ci: Node2D, p: Vector2, u: float, r: float, n: float) -> void:
	if u <= 0 or u >= 1: return
	var a := 1 - u * u
	ci.draw_arc(p, r * (.8 + .55 * CrossingArt.eo(u)), rnd(n) * TAU, rnd(n) * TAU + 5.4, 20, Color(CrossingArt.FOAM, a), 2 * (1 - u) + .4, true)
	for i in 8:
		var d := Vector2.from_angle(i * TAU / 8 + rnd(n + i) * 1.3)
		ci.draw_circle(p + d * r * (.8 + 1.1 * CrossingArt.eo(u) * (.45 + .8 * rnd(n * 3 + i))), (.6 + 1.1 * rnd(n + i * 7)) * (1 - .6 * u), Color(CrossingArt.FOAM, a))


## Steel laid on the lava: it comes to red, to white, and is eaten from its edges in bites with a bright rim.
static func _melting(art: CrossingArt, x: Transform2D, t: float, W: float) -> void:
	var ci := art.low
	# (the plates first, and then what eats them: every bright rim before any of the lava inside, so that the bites join)
	for pass_ in 3:
		for i in range(5, -1, -1):
			var a := t - .05 - i * .1
			if a <= 0: continue
			var late := .7 if i == 0 else 0.0
			var h := seg(a - late, 0, .42)
			var w := seg(a - late, .35, .85)
			var d := clampf((a - late - .8 - .35 * rnd(i * 3)) / .95, 0, 1)
			if d >= 1: continue
			var gone := 1 - seg(d, .7, 1)
			var u := CrossingArt.eo(minf(1, a / .2))
			var at := x * Vector2(-W / 2 + .1 + i * .5, 0)
			var turn := (rnd(i * 7) - .5) * .34 * seg(a - late, .6, 1.7)
			ci.draw_set_transform_matrix(Transform2D(x.x / S, x.y / S, at) * Transform2D(turn, Vector2(u, 1) * (1 - .25 * d), 0, Vector2.ZERO))
			if pass_ == 0:
				var r: Array = CrossingArt.PLATE[i % 4]
				var g := Vector2(r[2], r[3]) / CrossingArt.PX * S
				ci.draw_texture_rect_region(CrossingArt.pic("plates"), Rect2(-g / 2, g), Rect2(r[0], r[1], r[2], r[3]), Color(Color.WHITE.lerp(Color(1.35, .42, .22), h).lerp(Color(1.9, 1.05, .4), w), 1 - seg(d, .5, .75)))
				# its edge sags and runs into the lava
				if w > 0:
					for j in 4:
						var o := Vector2((j - 1.5) * 7, (1 if j % 2 else -1) * 45)
						ci.draw_circle(o, (3.4 + 2 * rnd(j + i)) * w * (1 - d) + .8, CrossingArt.HOT[4])
						ci.draw_circle(o, (3.4 + 2 * rnd(j + i)) * w * (1 - d), Color("#ff9a2e"))
				continue
			for j in 13:
				var b := CrossingArt.eio(clampf(d * 1.5 - .5 * rnd(i * 7 + j * 3), 0, 1)) * gone
				if b > .1 and (pass_ == 2 or d < .7): _clump(ci, Vector2((j % 3 - 1) * 11, -45 + 90 * (j + .5) / 13), 17 * b + (2.2 if pass_ == 1 else 0.0) * minf(1, b * 4), j + i * 5, CrossingArt.HOT[0] if pass_ == 1 else Color("#e4550f"))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## For an instant you see the bottom: the walls down to a thread of river, very far, and then the dark again.
static func _depths(ci: Node2D, x: Transform2D, t: float, W: float) -> void:
	var a := 0.0 if t < .12 else 1.0 if t < .2 else .35 if t < .27 else 1.0 if t < .42 else pow(1 - seg(t, .42, 1.25), 1.6)
	if a > 0:
		var tones := ["#8d93b8", "#6f76a0", "#565d88", "#424970", "#31375a", "#252a49"]
		for i in tones.size():
			var w := W / 2 * (.86 - .125 * i)
			for q in [[.02, Color("#12142a", a)], [0.0, Color(Color(tones[i]), a)]]:
				var P := PackedVector2Array()
				for m in 34:
					var y := lerpf(-8, 8, m / 33.0)
					P.append(x * Vector2(-w - q[0] - .18 * CrossingArt.no(y * (.7 + .12 * (i % 4)) + i * 5), y))
				for m in 34:
					var y := lerpf(8, -8, m / 33.0)
					P.append(x * Vector2(w + q[0] + .18 * CrossingArt.no(y * (.8 + .1 * (i % 3)) + i * 5 + 9), y))
				ci.draw_colored_polygon(P, q[1])
		var R := PackedVector2Array()
		for m in 60:
			var y := lerpf(-8, 8, m / 59.0)
			R.append(x * Vector2(W * .05 * sin(y * 2.1), y))
			if m % 2: _clump(ci, x * Vector2(W * (.05 * sin(y * 2.1) + (.05 + .07 * rnd(m)) * (1 if rnd(m * 5) < .5 else -1)), y), 1.2 + rnd(m), m, Color("#4d6a5c" if m % 3 else "#7a80a6", a))
		_line(ci, R, 1.3, Color("#1b2040", a))
		_line(ci, R, .7, Color("#56699a", a))
	if t < .42:
		var f := int(t * 20)
		var P := _jag(x * Vector2(-W / 2 + .1, 0), x * Vector2(0, .2), f * 7, 10)
		P = P.slice(0, maxi(2, ceili(P.size() * minf(1, t / .12))))
		for q in [[4.0, .8, Color("#5a3606")], [3.0, .5, Color("#ffe14a")], [1.4, .3, Color("#fffbd6")]]: _ribbon(ci, P, func(p): return q[0] * (1 - .86 * p) + q[1], q[2])


## What falls in and is lost: small and dark the deeper.
static func _falling(ci: Node2D, x: Transform2D, t: float, W: float, el: String) -> void:
	if el == "fire":
		for q in [[0.0, -.05, -.1, .48], [.25, .05, .42, .21], [.4, -.12, .55, .13]]:
			var u: float = (t - q[0]) / 1.4
			if u <= 0 or u >= 1: continue
			var z := pow(u, .62)
			var p: Vector2 = x * (Vector2(q[1] * W, q[2]) * (1 - .32 * z))
			# it lights the walls as it goes
			var a := .3 * lens(clampf(u * .8 + .1, 0, 1)) * (1 - .55 * z) * (.9 + .1 * sin(t * 23))
			for m in 4: ci.draw_circle(p, (2.0 - 1.1 * z) * S * (q[3] / .42 + .3) * (1 - m * .23), Color(1, .5, .16, a * .55))
			var r: float = (q[3] * pow(1 - z, 1.25) + .035 * (1 - seg(u, .8, 1))) * S
			for m in 3: _clump(ci, p, r * [1.05, .78, .42][m], int(t * 9) + m, [Color("#b3301a"), Color("#ffb347"), Color("#fff2c0")][m])
			for j in 6:
				var v := u - .06 * j - .05
				if v > 0: ci.draw_circle(x * ((Vector2(q[1] * W, q[2]) + Vector2(.16 * (rnd(j * 3) - .5), .16 * (rnd(j * 5) - .5))) * (1 - .3 * pow(v, .62))), 1.5 * (1 - pow(v, .62)) * (1 - j / 6.0) + .3, CrossingArt.HOT[1])
		return
	# a stream let over the edge: it bends, frays and comes apart into drops that go dark
	var sand := el == "sand"
	var tones := [Color("#fbe9bd"), Color("#e6ca8f"), Color("#cfa968")] if sand else [Color("#eaf8ff"), Color("#8fccff"), Color("#3f96ea")]
	var black := Color("#0b0c12")
	var lip := -W / 2
	var off := seg(t, 1.0, 1.4)
	if off < 1:
		var g := CrossingArt.eo(seg(t, 0, .3))
		for q in [[.62, 2], [.46, 1], [.26, 0]]:
			var P := PackedVector2Array()
			for m in 12: P.append(x * Vector2(lerpf(lip - .75 + .7 * off, lip + .12 * g, m / 11.0), .05 * sin(m * .7 + t * 5)))
			_ribbon(ci, P, func(p): return q[0] * S * pow(clampf(p * 3, 0, 1), .5) * (.75 + .25 * p) * g, Color(tones[q[1]], 1 - off))
	for i in 15:
		var y := (-1 + 2 * (i + .5) / 15) * .6
		var T := .5 + .2 * rnd(i * 3)
		var head := clampf((t - .12 - .1 * rnd(i * 7)) / T, 0, 1)
		var tail := clampf((t - 1.05 - .12 * rnd(i * 5)) / T, 0, 1)
		if head <= 0 or tail >= 1: continue
		var last := Vector2.ZERO
		for j in 14:
			var v := lerpf(tail, head, j / 13.0)
			var p: Vector2 = x * (Vector2(lip + .08 + W * .42 * sqrt(v) * (.8 + .4 * rnd(i * 9)), y * (1 + .3 * v) + .04 * sin(v * 7 - t * 6 + i)) * Vector2(1, 1 - .25 * v))
			if j > 0: ci.draw_line(last, p, Color(tones[i % 3].lerp(black, .12 + .86 * pow(v, .8)), 1 - seg(v, .8, 1)), (1.4 if sand else 4.6) * (.7 + .6 * rnd(i * 11)) * (1 - .72 * v))
			last = p
	for i in 260 if sand else 50:
		var T := .55 + .25 * rnd(i * 3)
		var b := .15 + T * rnd(i * 7)
		var m := floorf((t - b) / T)
		var u := (t - b) / T - m
		if t < b or m * T + b > 1.1: continue
		ci.draw_circle(x * Vector2(lip + .1 + W * .45 * sqrt(u) * (.6 + .6 * rnd(i + m)), (rnd(i * 5 + m) - .5) * 1.4), (.9 if sand else 1.5) * (1 - .6 * u), Color(tones[i % 3].lerp(black, pow(u, 1.2)), 1 - seg(u, .85, 1)))


## Where the wind sinks into the lava.
static func _crater(ci: Node2D, p: Vector2, t: float) -> void:
	var k := CrossingArt.eo(seg(t, .3, .55)) * (1 - seg(t, 1.9, 2.5))
	if k <= 0: return
	for q in [[.72, Color("#5a1204", .55)], [.6, CrossingArt.HOT[1]], [.52, CrossingArt.HOT[3]], [.38, CrossingArt.HOT[4]]]: _clump(ci, p, q[0] * k * 1.1 * S, t * .25, q[1])
	for i in 3:
		var u := fposmod(t - .4 + i / 3.0, 1)
		ci.draw_arc(p, (.6 + .8 * u) * S, i * 1.9, i * 1.9 + 2.7, 18, Color(CrossingArt.HOT[1], k * (1 - u)), 2 * (1 - u) + .4, true)


# ---------------------------------------------------------------- on the banks, and in the air

static func top(art: CrossingArt) -> void:
	var ci := art.top
	var by := art.by
	for f in by.fx:
		if f.do == "climb": _climb(ci, f, by.site.w)
	for b in by.burning:
		if b.t < 0: continue
		# it lies there burning, then goes black and is lost
		var k := CrossingArt.eo(minf(1, b.t / .3))
		var cold := seg(b.t, CrossData.PATCH_SECS - 1.6, CrossData.PATCH_SECS)
		var a := 1 - seg(b.t, CrossData.PATCH_SECS + .5, CrossData.PATCH_SECS + 1.6)
		var n: float = b.p.x
		_clump(ci, b.p, 21 * k, n, Color("#14090a", .75 * a))
		for m in 5: _clump(ci, b.p + Vector2.from_angle(m * TAU / 5 + n) * 15 * (1 + .5 * rnd(m + n)) * k, 2.4, m, Color(CrossingArt.HOT[2].lerp(Color("#352c29"), cold), a))
		for q in [[0.0, 0.0, 15.0, CrossingArt.HOT[3], "#17100d"], [-2.0, -1.0, 9.5, CrossingArt.HOT[2], "#241a16"], [4.0, 2.0, 4.5, CrossingArt.HOT[1], "#241a16"], [-4.0, -1.5, 4.0, CrossingArt.HOT[0], "#2e221c"]]:
			_clump(ci, b.p + Vector2(q[0], q[1]), q[2] * k, n * 3 + q[2], Color(q[3].lerp(Color(q[4]), cold), a))
	# grass that still stands out of the flood
	if by.flood <= 0: return
	var k := by.swollen()
	var L := by.stretch(900)
	for i in range(1, L.size() - 1):
		var o := (L[i + 1] - L[i - 1]).normalized().orthogonal()
		for side in [-1, 1]:
			var h := rnd(L[i].x + side * 7)
			var d: float = by.site.w / 2 + 16 + h * 90
			var a := k * seg(CrossData.FLOOD_WIDE * .8 * k - (d - by.site.w / 2), 0, 14)
			if a <= 0 or rnd(L[i].y + side) < .35: continue
			var p: Vector2 = L[i] + o * side * d
			for j in 8:
				var b := Vector2.from_angle(j * TAU / 8 + .5 * rnd(i + j) + .1 * sin(Run.time * 3 + i + j)) * (4 + 4.5 * rnd(i * 3 + j))
				ci.draw_colored_polygon(PackedVector2Array([p - b.orthogonal() * .16, p + b * .6 + Vector2(0, .8), p + b + Vector2(0, 2), p + b.orthogonal() * .16]), Color(["#5d9140", "#3f6f2c", "#4e8036"][j % 3], a))


## Roots thrown over the lava catch at the tip, and the fire runs back along them to your bank.
static func _climb(ci: Node2D, f: Dictionary, w: float) -> void:
	var x := _axes(f)
	var t: float = f.t
	var out := CrossingArt.eo(seg(t, 0, .6)) * w * .42
	var burnt := seg(t, .5, 1.4)
	var cut := lerpf(1, 0, seg(t, 1.3, 2.4))
	var a := 1 - seg(t, 3.4, 4.0)
	if cut <= 0 or a <= 0: return
	for i in 6:
		var P := PackedVector2Array()
		for m in 16:
			var u := m / 15.0 * cut
			P.append(x * Vector2((-w / 2 - 20 + (out + 20) * u * (.8 + .2 * rnd(i * 3))) / S, (i - 2.5) * .28 + .22 * sin(u * 4 + i * 2.1)))
		for q in [[5.4, CrossingArt.INK], [4.0, Color("#6e4623")], [2.4, Color("#9a6a38")]]:
			_ribbon(ci, P, func(p): return q[0] * pow(1 - p * .85, .7), Color(q[1].lerp(Color("#1a1512"), burnt), a))


static func air(art: CrossingArt) -> void:
	var by := art.by
	for f in by.fx:
		var x := _axes(f)
		var t: float = f.t
		var W: float = by.site.w / S
		match f.do:
			"steam":
				for i in 5: art.fire(x * (Vector2.from_angle(i * 1.3) * .21), .34 * (1 - seg(t, .05, .3)), i)
				for i in 24:
					var u := (t - .1 - .075 * i) / (1.15 + .5 * rnd(i))
					if u > 0 and u < 1: art.puff(x * (Vector2.from_angle(i * 2.4 + .3 * rnd(i * 3)) * (.15 + .3 * rnd(i * 7) + 1.3 * u)), .18 + .34 * CrossingArt.eo(u), minf(1, (1 - u) * 2) * .95)
			"fog":
				if by.site.kind != "chasm": continue
				# a column that comes up from below: small and dark deep down, wide and white by you
				var L := range(40)
				L.sort_custom(func(i, j): return fposmod(t - 2.1 * rnd(i * 3.7), 2.1) < fposmod(t - 2.1 * rnd(j * 3.7), 2.1))
				for i: int in L:
					var b := 2.1 * rnd(i * 3.7)
					var m := floorf((t - b) / 2.1)
					var u := (t - b) / 2.1 - m
					if t < b or m * 2.1 + b > f.life - 2.4: continue
					var p: Vector2 = x * (Vector2.from_angle(rnd(i * 5 + m * 3) * TAU + u) * (.1 + .8 * rnd(i * 7 + m)) * pow(u, 1.15) * 2.3)
					art.puff(p, .1 + .85 * pow(u, 1.2), pow(lens(.08 + .92 * u), .7), Color("#7a6e74").lerp(Color("#fffaf8"), seg(u, .15, .6)))
			"sparks":
				if by.site.kind == "chasm": continue
			"climb":
				for i in 22:
					var u := rnd(i * 3)
					var k := seg(t, .5, .7) * (1 - seg(t, 1.8 + .5 * rnd(i), 2.4 + .5 * rnd(i))) * (1.0 if u > 1 - seg(t, .5, 1.4) else 0.0)
					if k > 0: art.fire(x * Vector2(-W / 2 - .4 + (W * .42 + .4) * u, (rnd(i * 5) - .5) * 1.5), (.2 + .1 * rnd(i)) * k, i)
	for b in by.burning:
		if b.t < 0: continue
		var k: float = seg(b.t, .05, .35) * (1 - seg(b.t, CrossData.PATCH_SECS - 1.4, CrossData.PATCH_SECS - .2))
		for m in 3: art.fire(b.p + Vector2(7 * cos(m * 2.1 + b.p.x), 6 * sin(m * 2.1 + b.p.x)), (.34 - .05 * m) * k, b.p.x + m)
	if by.grow <= 0: return


## Over everybody: what flies.
static func over(ci: Node2D, by: Crossing) -> void:
	for f in by.fx:
		var x := _axes(f)
		var t: float = f.t
		var W: float = by.site.w / S
		match f.do:
			"foam": _gale(ci, x, t, W)
			"spit": _gale(ci, x, t, W * .5)
			"zap": _fish(ci, x, t, W)
			"sparks":
				if by.site.kind == "chasm": continue
				for i in 54:
					var u := (t - .05 - .75 * rnd(i * 3)) / (.35 + .4 * rnd(i * 5))
					if u <= 0 or u >= 1: continue
					var p := Vector2(W * (rnd(i * 7) - .5) * .8, (rnd(i * 9) - .5) * 3.6)
					var d := Vector2.from_angle(rnd(i * 11) * TAU) * (.25 + .9 * rnd(i * 13))
					var z := 1 + 1.1 * lens(u)
					ci.draw_line(x * (p + d * maxf(0, u - .22)), x * (p + d * u), Color("#7a2408"), 2.6 * z * (1 - .5 * u))
					ci.draw_line(x * (p + d * maxf(0, u - .18)), x * (p + d * u), Color("#ffe14a") if i % 3 else Color("#ff9a3a"), 1.6 * z * (1 - .5 * u))
					ci.draw_circle(x * (p + d * u), z * (1 - .5 * u), Color("#fffbd6"))
	# what the lava spits, on its way
	for b in by.burning:
		if not b.has("from") or b.t >= 0 or b.t < -b.fly: continue
		var u: float = 1 + b.t / b.fly
		var p: Vector2 = b.from.lerp(b.p, u)
		var z := 1 + .75 * lens(u)
		var d: Vector2 = (b.p - b.from).normalized()
		ci.draw_circle(p + Vector2(6, 11) * lens(u), 6, Color("#0a0504", .35))
		var P := PackedVector2Array()
		for m in 5: P.append(p + d * (3 - 6 * m))
		_ribbon(ci, P, func(q): return 6.5 * z * pow(1 - q, .8) + 1, Color("#4a1408"))
		_ribbon(ci, P, func(q): return 5.4 * z * pow(1 - q, .8), CrossingArt.HOT[3])
		var n := int(b.p.x) + int(b.t * 9)
		for q in [[8.0, Color("#4a1408")], [7.0, CrossingArt.HOT[3]], [5.0, CrossingArt.HOT[2]], [2.8, CrossingArt.HOT[0]]]: _clump(ci, p, q[0] * z, n, q[1])


## Strands of wind that run from you to the other side, some ending in a curl.
static func _gale(ci: Node2D, x: Transform2D, t: float, W: float) -> void:
	for i in 8:
		for m in 4:
			var u := (t - .02 - .2 * i - .05 * m) / 1.05
			if u <= 0 or u >= 1: continue
			var h := -W / 2 - 1.2 + u * (W + 2.6)
			var l := (1.5 + .8 * rnd(i * 3 + m)) * lens(clampf(u * .9 + .08, 0, 1))
			var w := (i * 2 % 5 - 2) * .8 + .3 * (rnd(i) - .5)
			var P := PackedVector2Array()
			for j in 20:
				var g := lerpf(h - l, h, j / 19.0)
				P.append(x * Vector2(g, w * (.4 + .6 * seg(g + W / 2 + 1, 0, 2)) + (m - 1.5) * (.05 + .075 * (1 - j / 19.0)) + .12 * sin(g * 1.7 + i * 2) + .03 * sin(g * 4 + m * 2 + t * 4)))
			if m == i % 4 and i % 2:
				var d := (P[19] - P[17]).normalized()
				var side := 1 if i % 4 == 1 else -1
				var r := 6.5 * minf(1, u * 3)
				var o := P[19] + d.orthogonal() * r * side
				for j in 14:
					var v := (j + 1) / 14.0
					P.append(o - (d.orthogonal() * side).rotated(-side * v * 5.2) * r * (1 - .75 * v))
			_ribbon(ci, P, func(p): return 1.5 * pow(lens(.04 + .92 * p), .7) * lens(clampf(u * .92 + .06, 0, 1)) + .5, Color("#7fa3ae", .5))
			_ribbon(ci, P, func(p): return (.8 + .5 * rnd(i + m * 3)) * pow(lens(.04 + .92 * p), .7) * lens(clampf(u * .92 + .06, 0, 1)), Color("#e8f1f4", .9) if m % 2 else Color(1, 1, 1, .9))


static func _fish(ci: Node2D, x: Transform2D, t: float, W: float) -> void:
	for i in FISH.size():
		var q: Array = FISH[i]
		var u: float = (t - q[3]) / q[4]
		if u <= 0 or u >= 1: continue
		var d := Vector2.from_angle(q[2])
		var p: Vector2 = x * Vector2(q[1] * W, q[0]) + d * .95 * S * u
		var z := minf(1, minf(u * 6, (1 - u) * 6)) * (1 + .55 * lens(u)) * .375
		ci.draw_set_transform(p, q[2] + .1 * sin(u * 6), Vector2.ONE * z)
		ci.draw_texture_rect_region(CrossingArt.pic("river"), Rect2(-40, -40, 81, 81), Rect2(807 + 81 * (int(t * 20 + i) % 6), 0, 81, 81))
		ci.draw_set_transform(Vector2.ZERO)
		if u < .8: for j in 4: ci.draw_circle(p - d * (.12 * j + .1) * S + Vector2(2.4 * sin(j * 5), 2.4 * cos(j * 7)), 1.1 - .2 * j, Color("#e9f6fc"))


# ---------------------------------------------------------------- the wind that carries you

## Whirls in a chain that climb out of the gap: each strand is born small and deep in the middle, and opens as it nears you.
static func updraft(art: CrossingArt, above: bool) -> void:
	var ci := art.ci
	var N := art.N
	var k := (CrossingArt.eo(minf(1, art.s / .8)) if art.e < 0 else 1 - minf(1, art.e / 1.1)) * (1 - .55 * art.fray)
	var t := Run.time
	if not above:
		# grit that comes up: born small in the dark, passes you big
		for i in N * 14:
			var T := 1 + .5 * rnd(i * 3)
			var m := floorf(t / T + rnd(i * 7))
			var u := t / T + rnd(i * 7) - m
			var p := art.at(lerpf(N / 2.0, N * rnd(i * 5 + fposmod(m, 97)), .55 + .6 * u), (rnd(i * 9 + fposmod(m, 97)) - .5) * .9 * (.5 + 1.5 * u))
			ci.draw_circle(p, .35 + 2 * u * u, Color(Color("#50636c").lerp(Color("#f2f8fa"), u), k * lens(minf(1, u * 1.05))))
	for i in N:
		var o := Vector2(.35 + (N - .7) * (i + .5) / N, .2 * (1 if i % 2 else -1))
		var here := clampf(k * 1.6 - .6 * o.x / N, 0, 1)
		if here <= 0: continue
		if not above: for q in [1.1, .8, .5]: ci.draw_circle(art.at(o.x, o.y), q * S, Color("#96b4be", .09 * here))
		for j in 6:
			var T := 1.3 + .3 * rnd(i * 7 + j)
			var m := floorf(t / T + rnd(i * 3 + j * 5))
			var u := t / T + rnd(i * 3 + j * 5) - m
			m = fposmod(m, 97)
			if (u > .5) != above: continue
			var r := .08 + 1.1 * pow(u, 1.2) * (.8 + .35 * rnd(i + j * 3 + m))
			var a := rnd(j * 3 + m * 7 + i) * TAU + t * 2.6
			var shown := pow(lens(minf(1, u * .98 + .01)), .8) * here
			for w in 4:
				var l := (2.3 - .7 * u) * (.7 + .3 * rnd(w + j))
				var P := PackedVector2Array()
				for n in 16:
					var v := n / 15.0
					P.append(o + Vector2.from_angle(a - .16 * w - l * (1 - v)) * r * (1 - .13 * w) * (.62 + .38 * v) * (1 + .04 * sin(v * 8 + w * 2 + t * 3)))
				var z := (.009 + .011 * u) * (1 - .13 * w)
				art.ribbon(P, func(v): return z * 1.8 * pow(lens(.03 + .94 * v), .5) + .006, Color("#5a7a86", .45 * shown))
				art.ribbon(P, func(v): return z * pow(lens(.03 + .94 * v), .5), Color("#dfe9ed" if w % 2 else "#ffffff", shown))
		if above:
			for j in 3:
				var u := fposmod(t / 1.5 + rnd(i * 5 + j * 3), 1)
				if u < .15: continue
				var a := t * 3 + j * 1.7 + i
				var q := o + Vector2.from_angle(a) * (.15 + 1.1 * u)
				_leaf(ci, art.at(q.x, q.y), a + 1.8, (3 + 5.5 * u) * here, here * lens(minf(1, u * 1.05)))
	art.flush()

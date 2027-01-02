class_name OrbitSeekFX
## What the orbits with the Seeking rune look like where they aren't the plain ones (v0.188, OrbitSeeker, after the owner's drawings): what has left the ring.
## OrbitFX paints the rest, and calls this.

const SQ := 48.0


static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, x)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)


# ---------- fire: each flame lies along the way it has come

static func scorched(fx: OrbFX, w: Dictionary) -> void:
	for b in w.s.get("burnt", []): _dot(fx, b[0], b[2], Color(.16, .1, .05, .24 * (1 - seg(Run.time - b[1], .7, 1.6)) * (1 - OrbitFX._gone(w))))


static func flames(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := OrbitFX.I("flame", OrbitFX.FLAME)
	var all: Array = w.s.balls
	var n := all.size()
	var L := []
	for i in n:
		var b: Dictionary = all[i]
		var T: Array = b.get("trail", [])
		if T.size() < 2: continue
		var k: float = eo((w.t - b.t + .12) / .3) if b.gone < 0 else 1 - eo((w.t - b.gone) / .28)
		if w.ended >= 0: k *= 1 - eio(seg(OrbitFX._off(w), .03 * (i * 3 % 8), .03 * (i * 3 % 8) + .2))
		if k < .08: continue
		# its spine: from the head back, evenly spread
		var r := 10.2 * k * Orbits.big(w)
		var long: float = (r * 2 + 42 * k * (1 - .42 * seg(n, 3, 8))) * (.94 + .08 * sin(t * 14 + i * 1.9))
		var P := [T[0]]
		var step := long / 12
		var left := step
		var m := 1
		var at: Vector2 = T[0]
		while m < T.size() and P.size() < 13:
			var d: float = at.distance_to(T[m])
			if d < left:
				left -= d
				at = T[m]
				m += 1
			else:
				at = at.move_toward(T[m], left)
				P.append(at)
				left = step
		if P.size() < 4: continue
		for q in 2: for j in range(1, P.size() - 1): P[j] = (P[j - 1] + P[j] * 2 + P[j + 1]) / 4
		var N := []
		for j in P.size(): N.append((P[maxi(0, j - 1)] - P[mini(P.size() - 1, j + 1)]).normalized())
		L.append([P, N, r, step, i, k])
	for q in L: _dot(fx, w.o + q[0][1] + Vector2(4, 7), q[2] * .9, Color(.05, .03, .02, .26))
	for z: Array in [[1.0, 1.0, 1.9, OrbitFX._edge(w, ink[4])], [1.0, 1.0, 0.0, ink[3]], [.78, .84, 0.0, ink[2]], [.55, .62, 0.0, ink[1]], [.32, .4, 0.0, ink[0]]]:
		for q in L:
			for tongue: Array in ([[.62, .86, 4.4], [.6, .7, -4.6], [1.0, 1.0, 0.0]] if z[0] > .5 else [[1.0, 1.0, 0.0]]):
				var P: Array = q[0]
				var N: Array = q[1]
				var r: float = q[2] * z[0] * tongue[0]
				var tail: float = (q[3] * (P.size() - 1) - q[2]) * z[1] * tongue[1]
				var pts := []
				var ws := []
				# (round in front, and drawn out behind)
				for x: float in [0.0, .12, .4, .75]:
					pts.append(w.o + P[0] + N[0] * ((r + z[2]) * (1 - x) - q[2]) + N[0].orthogonal() * tongue[2] * x * .4)
					ws.append((r + z[2]) * sqrt(maxf(0, 1 - (1 - x) * (1 - x))))
				for j in P.size():
					var x: float = j * q[3] - q[2]
					if x < 0: continue
					var v: float = x / maxf(1, tail)
					if v > 1: break
					pts.append(w.o + P[j] + N[j].orthogonal() * (tongue[2] * (.4 + .9 * v) + 3.6 * v * sin(v * 4.4 - t * 13 + q[4] * 2)))
					ws.append((r + z[2]) * pow(maxf(0, 1 - pow(v, 1.25)), 1.1))
				fx.ribbon(pts, ws, z[3])
	for q in L:
		for j in 3:
			var v := fposmod(t * 1.7 + _rnd(q[4] * 5 + j), 1.0)
			var P: Array = q[0]
			_dot(fx, w.o + P[-1] + _dir(q[4] * 2 + j * 2.2) * (3 + 8 * v), 1.9 * (1 - v) * q[5], ink[1])


# ---------- earth: the air it drags as it comes past you

static func rush(fx: OrbFX, w: Dictionary) -> void:
	if w.ended >= 0: return
	for b in w.s.get("rolls", []):
		var T: Array = b.trail
		var n := T.size()
		if n < 10: continue
		var secs: float = T[-1][1] - T[-9][1]
		var fast := seg(T[-1][0].distance_to(T[-9][0]) / maxf(.01, secs) / SQ, 7.4, 10.5)
		if fast < .05: continue
		for m: float in [-.86, -.42, .3, .78]:
			var pts := []
			for j in range(n - 10, n):
				var u: Vector2 = (T[mini(j + 1, n - 1)][0] - T[j - 1][0]).normalized()
				pts.append(T[j][0] + u.orthogonal() * m * T[j][2] * 1.15)
			fx.ribbon(pts, range(10).map(func(j): return 1.8 * lens(.05 + .9 * j / 9.0)), Color("#e8dcc0", .55 * fast))


# ---------- wind: a gust of four strands, that curl up at the tail

static func gusts(fx: OrbFX, w: Dictionary) -> void:
	var ink := OrbitFX.I("air", OrbitFX.AIR)
	var pace := Orbits.turn(w)
	for g in w.s.get("gusts", []):
		if not g.has("W"): continue
		var x: float = (w.t - g.t) * pace
		var T: float = OrbitData.SEEK.gust
		var W: Dictionary = g.W
		var hd: float = W.len * (pow(x / T, .9) if x < T else 1 + .1 * (x - T))
		var ln: float = SQ * lerpf(.3, 3.1, eo(x / .25)) * (1 - eio(seg(x, T * .85, T + .4)))
		var al := (1 - seg(x, T + .1, T + .42)) * (1 - OrbitFX._gone(w))
		if ln < 10 or al < .03: continue
		var L := []
		for q: Array in [[0.0, 0.0, 1.0, 3.1, 0], [-.15, .5, .6, 2.1, 1], [.14, .25, .82, 1.9, 0], [-.27, 1.15, .42, 1.5, 1]]:
			var pts := []
			for j in 17:
				var u := j / 16.0
				var at := maxf(0, hd - q[1] * SQ - ln * q[2] * (1 - u))
				var v := OrbitSeeker.on(W, at + 3) - OrbitSeeker.on(W, maxf(0, at - 3))
				pts.append(OrbitSeeker.on(W, at) + v.normalized().orthogonal() * SQ * (q[0] * (1.15 - .35 * u) + .035 * sin(u * 8 - w.t * 14 + q[0] * 9)))
			if pts[0].distance_to(pts[-1]) < 8: continue
			if x > .16 and q[0] in [0.0, -.15]:
				var back: float = pts[1].angle_to_point(pts[0])
				var z := 1.0 if q[0] >= 0 else -1.0
				var r: float = SQ * .12 * (1 - absf(q[0]))
				var c: Vector2 = pts[0] + _dir(back + z * PI / 2) * r
				for j in range(1, 11): pts.push_front(c + _dir(back - z * PI / 2 + z * j * .4) * r * (1 - j * .055))
			L.append([pts, q[3], ink[q[4]]])
		for z: Array in [[1.5, OrbitFX._edge(w, ink[3])], [0.0, null]]:
			for q in L:
				var n: int = q[0].size()
				fx.ribbon(q[0], range(n).map(func(i): return (q[1] + z[0]) * pow(lens(.02 + .97 * i / (n - 1.0)), .75)), Color(z[1] if z[1] != null else q[2], .94 * al))


# ---------- lightning: the whole of its way stays alight for a moment

static func bolts(fx: OrbFX, b: Dictionary, ink: Array, rim: Color) -> void:
	for q in b.get("bolts", []):
		var e: float = (Run.time - q[2]) / .24
		if e < 1: fx.bolt(q[0], q[1], 2.8 * (1 - e), q[3], ink, rim, false)
	if b.has("bolts"): b.bolts = b.bolts.filter(func(q): return Run.time - q[2] < .24)


# ---------- steel: stuck at a slant, half the blade in sight

static func leaning(fx: OrbFX, w: Dictionary) -> void:
	var ink := OrbitFX.I("iron", OrbitFX.IRON)
	var L: float = OrbitData.KINDS.steel.long * Orbits.big(w)
	for b in w.s.fly:
		if b.stuck < 0: continue
		var y: float = w.t - b.stuck
		var fd := seg(y, OrbitData.KINDS.steel.stuck - .3, OrbitData.KINDS.steel.stuck)
		if fd >= 1: continue
		var a: float = b.way.angle() + sin(y * 55) * .09 * exp(-y * 9) + .5 * (_rnd(b.seed) - .5)
		var d := _dir(a)
		var tip: Vector2 = b.p + d * 6
		var al := 1 - fd * fd
		_dot(fx, tip, 5.2, Color("#3a2d18", al))
		fx.ribbon([tip, tip - d * L * .62 + Vector2(9, 13)], [2.0, 3.2], Color(.05, .04, .02, .28 * al))
		LanceFX._sword(fx, tip + d * L * .36, d, L, ink, OrbitFX._edge(w, ink[4]), al, 0.0)
		# (the point is under the ground: a mound over it)
		for j in 7:
			var u := _dir(a + (j - 3) * .5)
			fx._bit(tip + u * (4 + 5 * _rnd(b.seed + j)), 3.0 + 1.6 * _rnd(b.seed + j * 3), j * 2 + b.seed, Color("#906841" if j % 2 else "#7a5a35", al), true)
		for j in 5: fx._bit(tip + d * (5 + 4 * j), 3.4 - .3 * j, j * 1.3 + b.seed, Color("#7a5a35" if j % 2 else "#906841", al), true)
		if y < .35: fx.bits(tip, y / .35, 7, 24, 3, [Color("#906841"), Color("#c49a66"), Color("#5b4029")], {"seed": int(b.seed) % 50, "ang": a + PI}, 1.0)


# ---------- plant: the stem of the one that is out

static func stem(fx: OrbFX, w: Dictionary, t: float) -> void:
	var f := OrbitSeeker.bloom(w)
	if f.is_empty(): return
	var A: Vector2 = f.S
	var B: Vector2 = f.tip
	var k0 := Orbits.big(w)
	var ink := OrbitFX.I("green", OrbitFX.GREEN)
	var rim := OrbitFX._edge(w, ink[4])
	var x: float = f.x
	var long := A.distance_to(B)
	var u := A.direction_to(B)
	if long > 6:
		var side: float = (-1.0 if x < .32 else .8) * .5 * minf(SQ, long) * lens(f.q * .9 + .05)
		var m := A.lerp(B, .5) + u.orthogonal() * side
		var pts := range(20).map(func(i):
			var v: float = i / 19.0
			return A.lerp(m, v).lerp(m.lerp(B, v), v) + u.orthogonal() * 2.4 * sin(v * 9 - w.t * 10) * lens(v) * f.q)
		fx.ribbon(pts.map(func(p): return p + Vector2(3, 6)), range(20).map(func(_i): return 3.2), Color(.05, .04, .02, .22))
		for q: Array in [[6, -1], [10, 1], [14, -1]]:
			if long < q[0] / 19.0 * 58 + 14: continue
			ShieldFX._leaf(fx, pts[q[0]], pts[q[0] - 1].angle_to_point(pts[q[0] + 1]) + q[1], 12 * minf(1, long / SQ) * k0, [ink[0], ink[1], ink[2], rim])
		for z: Array in [[3.6, 1.8, rim, 0.0], [3.6, 0.0, ink[3], 0.0], [2.7, 0.0, ink[2], 0.0], [1.3, 0.0, ink[1], .7]]:
			fx.ribbon(pts.map(func(p): return p - Vector2(z[3], z[3])), range(20).map(func(i): return (z[0] * k0 + z[1]) * (.95 - .25 * i / 19.0)), z[2])
	# the flower: it shuts as it flies, bursts open on him, and closes over the fruit
	var open := lerpf(1, .55, lens(x / .3)) if x < .3 else lerpf(1 + .25 * (1 - seg(x, .32, .44)), .62, eio(seg(x, .44, .58)) * (1 - seg(x, .9, 1)))
	var over := 1 - seg(OrbitFX._gone(w), .3, 1)
	for j in 3: ShieldFX._leaf(fx, B, u.angle() + PI + (j - 1) * .8, 15 * k0 * over + .1, [ink[0], ink[1], ink[2], rim])
	OrbitFX._flower(fx, B, 16 * open * k0 * over, w.a * .6 + x * 1.5, 1.0, OrbitFX._edge(w, Color(OrbitFX.PETAL[4])), t)
	if x > .46 and w.s.go.get("fruit", false):
		var k := .3 + .7 * eo(seg(x, .46, .62))
		var p := B + u * 7
		var red := OrbitFX.I("fruit", OrbitFX.FRUIT)
		_dot(fx, p, 7.4 * k * over + 1.7, red[3])
		_dot(fx, p, 7.4 * k * over, red[2])
		_dot(fx, p - Vector2(.6, .8), 6.3 * k * over, red[1])
		_dot(fx, p - Vector2(2.2, 2.4) * k, 2.3 * k * over, red[0])
		for z: Array in [[1.2, rim], [0.0, ink[1]]]:
			for i in 5: OrbitFX._oval(fx, p + _dir(i * TAU / 5) * 2.2 * k, i * TAU / 5, (2.5 + z[0]) * k * over, (1 + z[0]) * k * over, z[1])


# ---------- frost: the full one on its way

static func lanes(fx: OrbFX, w: Dictionary) -> void:
	for q in w.s.get("out", []):
		var T: Array = q.trail
		var n := T.size()
		if n < 3: continue
		var over: float = 1.0 if q.stop < 0 else 1 - seg(w.t - q.stop, .3, .8)
		for z: Array in [[.92, .3], [.68, .35], [.4, .35]]:
			fx.ribbon(T.map(func(p): return p[0]), range(n).map(func(i): return q.r * z[0] * sqrt(minf(1, minf((i + .2) / 3.0, (n - 1 - i + .05) / 3.0)))), Color("#eef6fb", z[1] * over))


static func rolling(fx: OrbFX, w: Dictionary) -> void:
	for q in w.s.get("out", []):
		if q.stop >= 0: continue
		for i in 9:
			var v := fposmod(w.t * 3 + _rnd(i), 1.0)
			_dot(fx, q.p - q.way * (17 + 32 * v) + q.way.orthogonal() * (_rnd(i + 4) - .5) * 40, 2.6 * (1 - v), Color(OrbitFX.SNOW[i % 2]))
		OrbitFX._snow(fx, q.p, q.r * (1 + .1 * seg(w.t - q.t, 0, .4)), q.b, OrbitFX._edge(w, Color(OrbitFX.SNOW[4])))


# ---------- sand: his circle, and the neck between the two

## The two circles as OrbitFX paints them: {o, R, a (how far it has turned), way (which way), al, gap (where the neck comes in: [angle, half]), first}.
static func dials(w: Dictionary) -> Array:
	var al := minf(1, w.t * 5) * (1 - OrbitFX._gone(w))
	var L := [{"o": w.o, "R": OrbitFX._mouth(w), "a": OrbitFX._turned(w), "way": 1.0, "al": al, "gap": []}]
	var r := OrbitSeeker.second(w)
	if r > 4:
		var g: Dictionary = w.s.far
		L.append({"o": g.p, "R": r, "a": -1.2 - 1.7 * Orbits.turn(w) * (w.t - g.t), "way": -1.0, "al": minf(1, r / 20), "gap": []})
		if neck(w) > .1:
			var b: float = w.o.angle_to_point(g.p)
			L[0].gap = [b, .27]
			L[1].gap = [b + PI, .5]
	return L


## How far the neck has got (0 to 1); none if the two circles touch.
static func neck(w: Dictionary) -> float:
	var g: Dictionary = w.s.get("far", {})
	if g.is_empty() or w.o.distance_to(g.p) < Orbits.circle(w) + OrbitSeeker.second(w) - 6 and w.ended < 0: return 0.0
	return eio(seg(g.k, .5, 1)) * (1 - eio(seg(w.t - w.ended, 0, .2)) if w.ended >= 0 else 1.0)


static func strait(fx: OrbFX, w: Dictionary, t: float) -> void:
	var nk := neck(w)
	if nk < .05: return
	var ink := OrbitFX.I("sand", OrbitFX.SAND)
	var g: Dictionary = w.s.far
	var b: float = w.o.angle_to_point(g.p)
	var u := _dir(b)
	var D: float = w.o.distance_to(g.p)
	var a0: float = OrbitFX._mouth(w) * .95
	var a1: float = D - OrbitSeeker.second(w) * .9
	if a1 - a0 < 3: return
	var half := func(x: float) -> float: return SQ * (.17 + .5 * pow(1 - x, 3.2) + .38 * pow(x, 3.2))
	var at := func(x: float, y: float) -> Vector2: return w.o + u * lerpf(a0, a1, x) + u.orthogonal() * y
	var n := 14
	var floor_ := range(n + 1).map(func(i): return at.call(i / float(n) * nk, 0))
	fx.ribbon(floor_, range(n + 1).map(func(i): return half.call(i / float(n) * nk)), Color("#7a5d2c", .34 * nk))
	for z: Array in [[1.5, 1.0, ink[4]], [0.0, 1.0, ink[3]], [0.0, .5, ink[1]]]:
		for s: float in [1.0, -1.0]:
			fx.ribbon(range(n + 1).map(func(i): return at.call(i / float(n) * nk, s * half.call(i / float(n) * nk))), range(n + 1).map(func(i): return (2.0 * z[1] + z[0]) * minf(1, minf(i, n - i) * .3 + .4)), Color(z[2], nk))
	# the grains, that hurry where it is narrow, from your circle to his
	for i in 90:
		var x := lerpf(-.4, 1.35, fposmod(t * (.95 + .25 * _rnd(i)) + _rnd(i + 7), 1.0))
		if x > nk * 1.35: continue
		var c := clampf(x, 0, 1)
		var y: float = (_rnd(i + 3) * 2 - 1) * half.call(c) * .8 * (.45 + .55 * absf(2 * c - 1))
		_dot(fx, at.call(x, y), (.8 + 1.1 * _rnd(i + 1)) * minf(1, minf(x + .5, 1.45 - x) * 5), Color(ink[i % 3], nk))

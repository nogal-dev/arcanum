class_name SeekFX
## What a lance with the Seeking rune shows of its own (v0.185, Seeker), beside what LanceFX and LateFX draw of any lance: after the owner's own drawings of the
## twelve. Steel's circles that turn toward the next, plant's rings, water's pool, light's broken ray and darkness running along the ground.


static func _blob(fx: OrbFX, c: Vector2, pts: Array, col: Color) -> void:
	for i in pts.size(): fx._plain([c, pts[i], pts[(i + 1) % pts.size()]], col)


## How far along its last corner is.
static func corner(w: Dictionary) -> float:
	for i in range(w.passed - 1, -1, -1): if w.turns[i].hold > 0: return w.turns[i].out
	return 0.0


# ---- steel

static func circles(fx: OrbFX, w: Dictionary) -> void:
	var gold := Color(LanceFX.GOLD[1])
	var dark := Color(LanceFX.GOLD[2])
	var i := -1
	for q in w.turns:
		if q.k != "ring": continue
		i += 1
		var past: float = w.t - q.t if q.has("t") else (w.d - q.s) / w.v
		var stay: float = q.hold / maxf(.2, 1 + w.mods.speed)
		var a := smoothstep(-.34, -.16, past) * (1 - smoothstep(stay + .2, stay + .5, past))
		if a <= 0: continue
		var r: float = [25.0, 35.0, 48.0][mini(i, 2)]
		var hit := maxf(0, 1 - absf(past - stay) / .13)
		fx.disc(q.c, r, Color(Color(LanceFX.GOLD[0]), (.12 + .4 * hit) * a))
		TrapFX._circle(fx, q.c, r * (1 + .08 * hit), clampf((past + .34) / .2, 0, 1), w.t * 2.2 * (1 if i % 2 else -1), Color(gold, a), Color(dark, a), 1.5 + .25 * i)
		# its pointer, that turns toward the next
		var d := Vector2.from_angle(lerp_angle(q.a0, q.a1, smoothstep(-.12, maxf(.02, stay * .8), past)))
		var o := d.orthogonal()
		var p: Vector2 = q.c + d * (r + 2)
		fx._plain([p - o * 9.5, p + d * 15, p + o * 9.5], Color(LanceFX.OUT, a))
		fx._plain([p - o * 7 + d * 1.4, p + d * 12, p + o * 7 + d * 1.4], Color(LanceFX.GOLD[0], a))
		if stay <= 0: continue
		# the slit of light it goes into, and comes out of
		var k := smoothstep(-.02, .08, past) * (1 - smoothstep(stay, stay + .14, past))
		var u := Vector2.from_angle(lerp_angle(q.a0, q.a1, smoothstep(0, stay, past)) + PI / 2)
		if k > 0: for n: Array in [[8.0, gold], [5.4, Color.WHITE]]: fx.ribbon([q.c - u * r * .62 * k, q.c, q.c + u * r * .62 * k], [0.0, n[0] * k, 0.0], n[1])


static func sword(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var D: Dictionary = LanceData.KINDS.steel
	var c := corner(w)
	var L := minf(D.long[w.stage], w.d - c + (12 if c == 0 else 0))
	var at := Lances.tip(w)
	var way: Vector2 = w.way
	if w.hold > 0:
		# going into its circle
		var q: Dictionary = w.turns[w.passed - 1]
		L = D.long[maxi(0, w.stage - 1)] * (1 - smoothstep(0, .45, 1 - w.hold / q.hold))
		way = Vector2.from_angle(q.a0)
	elif w.passed > 0 and w.turns[w.passed - 1].hold == 0:
		var q: float = (w.t - w.turns[w.passed - 1].t) / .14
		if q < 1: L = minf(w.d - c, lerpf(D.long[maxi(0, w.stage - 1)], D.long[w.stage], q) * (1 + .12 * sin(PI * q)))
	if L < 9: return
	if w.hold <= 0 and w.d - c > L * 1.5:
		for i in 4: fx.ribbon([at - way * L * .9 + w.side * (i - 1.5) * L * .09, at - way * minf(w.d - c, L * (1.3 + .25 * (i % 2))) + w.side * (i - 1.5) * L * .10], [1.6, 0.0], Color(ink[0], .8))
	LanceFX._sword(fx, at, way, L, ink, LanceFX._edge(w, LanceFX.OUT), 1, 0)


# ---- plant

## A ring of stalk round everyone it has gone through; it tightens with each dose.
static func rings(fx: OrbFX, w: Dictionary, off: Vector2, far: float, ink: Array, edge: Color) -> void:
	if not w.s.has("rings"): return
	for q in w.s.rings:
		if q[1] > far: continue
		var k := clampf((far - q[1]) / 90.0, 0, 1)
		for n: Array in [[q[2] + 13.0, 3.4, 0.0], [q[2] + 8.0, 2.4, 2.4]]:
			var pts := []
			var m := 26
			for j in m + 1: pts.append(q[0] + off + Vector2.from_angle(q[3] + n[2] + TAU * 1.06 * k * j / m) * (n[0] + 2.2 * sin(j * .9 + n[2])))
			var ws := pts.map(func(_p): return n[1])
			for e in 3: ws[m - e] = n[1] * (e + .3) / 3
			fx.ribbon(pts.map(func(p): return p + Vector2(2, 4)), ws, Color(0, 0, 0, .2))
			fx.ribbon(pts, ws.map(func(v): return v + 1.3), edge)
			fx.ribbon(pts, ws, ink[2])
			fx.ribbon(pts.map(func(p): return p + Vector2(-.6, -.9)), ws.map(func(v): return v * .38), ink[1])
			for j in range(3, m - 2, 6):
				var d: Vector2 = (pts[j] - q[0] - off).normalized()
				fx._plain([pts[j] - d.orthogonal() * 2.6, pts[j] + d * 8.5, pts[j] + d.orthogonal() * 2.6], edge)
				fx._plain([pts[j] - d.orthogonal() * 1.5, pts[j] + d * 6.4, pts[j] + d.orthogonal() * 1.5], ink[0])


# ---- water

## Where the river ends it opens into a pool, and drains.
static func pool(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var t := LanceFX._since(w)
	var k := smoothstep(0, .22, t) * (1 - smoothstep(.75, 1.45, t))
	if k <= 0: return
	var c := Lances.end(w)
	var pts := range(28).map(func(i):
		var a: float = i * TAU / 28
		return c + Vector2.from_angle(a) * 37 * k * (1 + .07 * sin(a * 3 + w.seed) + .04 * sin(a * 5 - t * 5)))
	for i in 28: LanceFX._dot(fx, pts[i], (4.4 + 2.6 * LanceFX._rnd(w, i)) * k + 1.4, ink[3])
	for i in 28: LanceFX._dot(fx, pts[i], (4.4 + 2.6 * LanceFX._rnd(w, i)) * k, ink[0] if i % 3 else ink[1])
	fx._flush()
	_blob(fx, c, pts, ink[2])
	for i in 4: TrapFX._arc(fx, c, 28 * k - i * 5.5, t * (3.6 - i * .5) + i * 1.9, 1.5, 2.2 - .3 * i, ink[0] if i % 2 == 0 else ink[1])


# ---- light

## The ray it leaves behind, broken at each of them.
static func ray(fx: OrbFX, w: Dictionary, a: float) -> void:
	var pts := [Lances.at(w, 16)]
	for i in w.passed: pts.append(w.turns[i].c)
	pts.append(Lances.at(w, maxf(18, w.d - 20)))
	for q: Array in [[3.6, LateFX.RIM], [2.5, LateFX.GOLD], [1.5, LateFX.WHITE]]:
		for i in pts.size() - 1: fx.ribbon([pts[i], pts[i + 1]], [q[0] * (.4 if i == 0 else 1.0), q[0]], Color(q[1], a))
		for i in range(1, pts.size() - 1): fx.disc(pts[i], q[0], Color(q[1], a))


# ---- darkness

## The blots it goes in and comes out by, and what runs between them. True while the stake itself isn't to be seen.
static func shadow(fx: OrbFX, w: Dictionary, since: float) -> bool:
	for i in w.passed:
		var q: Dictionary = w.turns[i]
		var s: float = w.t - q.t
		var k := smoothstep(-.02, .09, s) * (1 - smoothstep(.3, .55, s))
		if k <= 0: continue
		var c: Vector2 = q.c
		for n: Array in [[30.0, LateFX.PURPLE], [26.5, LateFX.INK]]:
			_blob(fx, c, range(22).map(func(j): return c + Vector2.from_angle(j * TAU / 22) * n[0] * k * (1 + .13 * sin(j * TAU / 22 * 3 + q.s) + .08 * sin(j * TAU / 22 * 5 + s * 8))), n[1])
		fx.bits(c, s / .32, 10, 46, 3.4, [LateFX.LIT, LateFX.PURPLE, LateFX.INK], {"ang": 0.0, "seed": w.seed + i})
	if w.hold > 0: return true
	if not w.under or since > 0: return false
	# flat on the ground, with its tail behind
	var from := corner(w)
	var L := minf(76, w.d - from)
	if L > 6:
		var pts := range(9).map(func(j): return Lances.at(w, w.d - L * j / 8.0, sin(w.t * 22 - j * .9) * 4 * j / 8.0))
		var ws := range(9).map(func(j): return 9.0 * [.25, .8, 1.0, .95, .8, .62, .42, .22, 0.0][j])
		fx.ribbon(pts, ws.map(func(v): return v + 2.0 * minf(1, v)), Effects.rim("dark") if w.tier > 0 else LateFX.PURPLE)
		fx.ribbon(pts, ws, LateFX.INK)
	return true

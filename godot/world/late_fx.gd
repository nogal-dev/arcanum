class_name LateFX
## Light and darkness as they are seen (v0.177, docs/luz-oscuridad.md), painted with OrbFX as the rest, after the owner's own drawings of them. Light is nearly
## white with a golden halo; darkness, black with a purple edge, so that it can be told at night. Shadows are the creatures' own outlines (Shapes).

const WHITE := Color("#ffffff")
const PALE := Color("#fff8dc")
const SOFT := Color("#fff0bd")
const GOLD := Color("#f3cf74")
const RIM := Color("#8a6a24")
const EARTH := Color("#5a3d24")
const INK := Color("#0b0712")
const DEEP := Color("#2a1746")
const PURPLE := Color("#6d3fb8")
const LIT := Color("#b78bff")
const TALON := Color("#eadcff")


static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _ease(q: float) -> float: return 1 - pow(1 - clampf(q, 0, 1), 3)


## A thin ray, pointed at both ends, from `a` to `b` along `d`.
static func _ray(fx: OrbFX, c: Vector2, d: Vector2, a: float, b: float, half: float, ink: Color, edge = null) -> void:
	var o := d.orthogonal()
	var m := lerpf(a, b, .34)
	if edge != null: fx._plain([c + d * (a - 1.6), c + d * m - o * (half + 1.3), c + d * (b + 3), c + d * m + o * (half + 1.3)], edge)
	fx._plain([c + d * a, c + d * m - o * half, c + d * b, c + d * m + o * half], ink)


static func _star(fx: OrbFX, c: Vector2, r: float, turn: float, ink: Color) -> void:
	for i in 2:
		var d := _dir(turn + i * PI / 2)
		fx._plain([c - d * r, c - d.orthogonal() * r * .2, c + d * r, c + d.orthogonal() * r * .2], ink)


## A ball of light with its halo: the orb, the flames, the lamp of the lighthouse.
static func _ball(fx: OrbFX, c: Vector2, r: float, a := 1.0, beat := 0.0) -> void:
	fx.disc(c, r * (2.5 + beat), Color(SOFT, .16 * a))
	fx.disc(c, r * (1.8 + beat * .6), Color(SOFT, .26 * a))
	fx.disc(c, r + 1.5, Color(RIM, a))
	fx.disc(c, r, Color(GOLD, a))
	fx.disc(c, r * .8, Color(PALE, a))
	fx.disc(c, r * .48, Color(WHITE, a))


static func _arcs(fx: OrbFX, c: Vector2, r: float, n: int, long: float, half: float, turn: float, ink: Color, inward := 0.0) -> void:
	for i in n:
		var pts := []
		var wide := []
		for j in 9:
			var u := j / 8.0
			pts.append(c + _dir(turn + i * TAU / n + u * long) * (r - inward * u))
			wide.append(half * sin(u * PI))
		fx.ribbon(pts, wide, ink)


# ---- the orbs, in the air

static func firefly(fx: OrbFX, at: Vector2, k: float, turn: float, t: float, tier: int, gone: float) -> void:
	var d := _dir(turn)
	var p := at + d.orthogonal() * sin(t * 7) * 4 * minf(1, gone / 60)
	for i in 5:
		var q := fposmod(t * 1.7 + i * .2, 1.0)
		var back := (12 + 46 * q) * k
		if back < gone: _star(fx, at - d * back + d.orthogonal() * (sin((t - q * .25) * 7) * 4 + (_rnd(i * 7) - .5) * 14), 4.2 * (1 - q) * k, i + t * 3, Color(GOLD if i % 2 else PALE, .95))
	if tier > 0: fx.disc(p, 12.6 * k, Effects.rim("light"))
	_ball(fx, p, 9.6 * k, 1.0, .25 * sin(t * 11))


static func hollow(fx: OrbFX, at: Vector2, k: float, turn: float, t: float, tier: int, gone: float) -> void:
	var d := _dir(turn)
	for i in 6:
		var q := fposmod(t * 1.2 + i / 6.0, 1.0)
		var back := (9 + 40 * q) * k
		if back > gone: continue
		var p := at - d * back + d.orthogonal() * sin(i * 2.4 + q * 3) * 8 * k
		fx.disc(p, 4.6 * (1 - q) * k + .9, Color(PURPLE, .9))
		fx.disc(p, 4.6 * (1 - q) * k, INK)
	fx.disc(at, 18 * k, Color(PURPLE, .2))
	_arcs(fx, at, 16.5 * k, 5, 1.0, 2.0 * k, -t * 5, PURPLE, 6 * k)
	fx.disc(at, 12.8 * k, Effects.rim("dark") if tier > 0 else LIT)
	fx.disc(at, 11.2 * k, PURPLE)
	fx.disc(at, 9.8 * k, INK)
	_arcs(fx, at, 6.6 * k, 3, 1.2, .9 * k, t * 4, LIT, 2 * k)


static func burst(fx: OrbFX, f: Dictionary, c: Vector2, x: float) -> void:
	var p := clampf(x / f.life, 0, 1)
	var k: float = f.k
	var out := _ease(p)
	if f.el == "light":
		for i in 12:
			var L := (30.0 if i % 2 else 20.0) * k * (.8 + .4 * _rnd(f.seed + i))
			_ray(fx, c, _dir(i * TAU / 12 + f.seed), (5 + 24 * p) * k, maxf(5 + 24 * p, 8 + L * out) * k, 2.6 * (1 - p) * k, PALE if i % 2 else GOLD, Color(RIM, 1 - p))
		if p < .7:
			fx.disc(c, 13 * k * (1 - p / .7) + 1.4, Effects.rim("light") if f.tier > 0 else GOLD)
			fx.disc(c, 13 * k * (1 - p / .7), WHITE)
	else:
		# (it closes on itself; where it struck somebody the hole does the rest)
		_arcs(fx, c, 26 * k * (1 - out) + 4, 6, .9, 2.4 * (1 - p), -x * 14, LIT if f.tier == 0 else Effects.rim("dark"), 7)
		fx.disc(c, 12 * k * (1 - p) + 1.2, PURPLE)
		fx.disc(c, 12 * k * (1 - p), INK)


# ---- what stays on the ground

static func ground(fx: OrbFX, t: float) -> void:
	for f in Run.FLAMES:
		if not Effects._on_view({"storey": f.storey, "x": f.p.x, "y": f.p.y}): continue
		if f.big: _sun(fx, f, t)
	for h in Umbra.holes: _hole(fx, h, t)


static func _left(f: Dictionary) -> float: return clampf((f.life - f.t) / .5, 0, 1)


static func _sun(fx: OrbFX, f: Dictionary, _t: float) -> void:
	var a := _left(f)
	var R: float = LanceData.KINDS.light.round * _ease(f.t / .16)
	fx.disc(f.p, R, Color(SOFT, .1 * a))
	fx.ring(f.p, R - 1, 1.8, Color(PALE, .75 * a))
	for i in 24:
		var d := _dir(i * TAU / 24 + f.seed)
		if i % 2: _ray(fx, f.p, d, 9, R * .38, 3.4, Color(GOLD, .8 * a))
		else: _ray(fx, f.p, d, 9, R * (.62 + .08 * (i % 4)), 3.2, Color(PALE, .85 * a))
	for i in 7: fx.crack(f.p, i * TAU / 7 + f.seed, 15 + 6 * _rnd(f.seed + i), 6, Color(EARTH, a), f.seed + i)
	fx.disc(f.p, 7, Color(EARTH.darkened(.3), a))


static func _hole(fx: OrbFX, h: Dictionary, t: float) -> void:
	var x: float = h.t
	var shut: float = LateData.SHUTS
	var k := _ease(x / .09) * (1 - smoothstep(shut - .1, shut, x))
	var r := 38.0 * k
	# their shadows, stretched to it
	for q in h.on:
		if not is_instance_valid(q[0]) or x >= shut: continue
		var a: Vector2 = q[0].position
		var b: Vector2 = a.lerp(h.p, _ease(x / .1))
		var side: Vector2 = (h.p - a).orthogonal().normalized() * 13.0
		var pts := []
		var wide := []
		for i in 11:
			var u := i / 10.0
			pts.append(a.lerp(b, u) + side * sin(u * PI) * (1 - x / shut * .7))
			wide.append(lerpf(q[0].r * .85, 3.0, sqrt(u)))
		fx.ribbon(pts, wide.map(func(w): return w + 1.8), LIT)
		fx.ribbon(pts, wide, INK)
	if r > 1:
		fx.disc(h.p, r * 1.25, Color(PURPLE, .22))
		_arcs(fx, h.p, r * 1.28, 7, 1.15, 4.6 * k, -t * 9, PURPLE, r * .4)
		fx.disc(h.p, r + 1.5, LIT)
		fx.disc(h.p, r - .6, DEEP)
		fx.disc(h.p, r - 5 * k, INK)
		_arcs(fx, h.p, r * .72, 4, 1.3, 1.3 * k, -t * 12, PURPLE, r * .35)
	if x > shut - .04:
		var q := clampf((x - shut + .04) / .28, 0, 1)
		_star(fx, h.p, 26 * (1 - q), 0, LIT)
		fx.disc(h.p, 6 * (1 - q), TALON)


# ---- over everybody

static func top(fx: OrbFX, t: float) -> void:
	for f in Run.FLAMES:
		if not Effects._on_view({"storey": f.storey, "x": f.p.x, "y": f.p.y}): continue
		if f.big: _standard(fx, f, t)
		else:
			var a := _left(f)
			var pop := 1 + .5 * maxf(0, 1 - (Run.time - f.shot) / .2)
			var r := 6.4 * _ease(f.t / .22) * pop * (.55 + .45 * a) * (1 + .05 * sin(t * 9 + f.seed))
			_ball(fx, f.p, r, a, .22 * sin(t * 5 + f.seed))
			for i in 2:
				var q := fposmod(t * .6 + i * .5 + f.seed * .13, 1.0)
				fx.disc(f.p + Vector2(sin(q * 5 + i * 3) * 6, -8 - 20 * q), 1.7 * (1 - q) * a, GOLD)
	for b in Flames.bolts: _flash(fx, b)
	for s in Flames.sparks:
		if not is_instance_valid(s.to): continue
		var q: float = s.t / LateData.SPARK
		var way := func(u: float) -> Vector2:
			var v: Vector2 = s.to.position - s.a
			return s.a + v * u * u * (3 - 2 * u) + v.orthogonal().normalized() * s.side * sin(u * PI) * minf(46, v.length() * .3)
		var pts := []
		var wide := []
		for i in 8:
			pts.append(way.call(maxf(0, q - (7 - i) * .028)))
			wide.append(3.4 * i / 7.0)
		fx.ribbon(pts, wide, GOLD)
		fx.disc(way.call(q), 9, Color(SOFT, .3))
		_star(fx, way.call(q), 11.6, q * 5, RIM)
		_star(fx, way.call(q), 10, q * 5, WHITE)
	for h in Flames.healed:
		if not is_instance_valid(h[0]): continue
		var q := clampf((Run.time - h[1]) / .5, 0, 1)
		_arcs(fx, h[0].position, lerpf(38, 18, _ease(q)), 3, 1.3, 2.6 * (1 - q), q * 2.4, GOLD)
		for i in 5: _star(fx, h[0].position + _dir(i * TAU / 5 + q * 1.6) * lerpf(32, 14, q) + Vector2(0, -10 * q), 5.4 * (1 - q), 0, PALE)
	for e in Run.E: if e.has_meta("nailed"): _nail(fx, e)
	for s in Run.SHADES: _swipe(fx, s.p + _dir(s.look) * (s.r * s.size + 6), s.look, (Run.time - s.claws) / .3, 13 + s.r * .5 * s.size, int(s.t * 2) % 2)


## A flash on its way from a flame, and where it lands.
static func _flash(fx: OrbFX, b: Dictionary) -> void:
	var k := 1.7 if b.big else 1.0
	var q: float = b.t / LateData.FLIES
	if q < 1:
		var p: Vector2 = b.a.lerp(b.to, q)
		var d: Vector2 = b.a.direction_to(b.to)
		var L := minf(40 * k, b.a.distance_to(p))
		fx.ribbon([p - d * L, p - d * L * .3, p + d * 7], [0.0, 2.6 * k + 1, 0.0], RIM)
		fx.ribbon([p - d * L, p - d * L * .3, p + d * 6], [0.0, 2.6 * k, 0.0], GOLD)
		fx.ribbon([p - d * L * .8, p - d * L * .2, p + d * 5], [0.0, 1.5 * k, 0.0], WHITE)
		return
	_spikes(fx, b.to, (b.t - LateData.FLIES) / .16, 6, 15 * k)


## Spikes of light round whoever it has gone through.
static func _spikes(fx: OrbFX, c: Vector2, q: float, n: int, far: float) -> void:
	if q < 0 or q >= 1: return
	for i in n:
		var d := _dir(i * TAU / n + .3)
		var a := 8 + far * _ease(q)
		_ray(fx, c, d, a, a + far * .75 * (1 - q), 2.4 * (1 - q), PALE if i % 2 else GOLD, Color(RIM, 1 - q))


static func _standard(fx: OrbFX, f: Dictionary, t: float) -> void:
	var a := _left(f)
	var up := _ease(f.t / .12)
	var foot: Vector2 = f.p
	var head := foot.lerp(Flames.heart(f), up)
	var d := (head - foot).normalized() if up > 0 else Vector2.UP
	var o := d.orthogonal()
	# the light it lands with
	var q: float = f.t / .3
	if q < 1:
		var R: float = LanceData.KINDS.light.round
		for i in 14: _ray(fx, foot, _dir(i * TAU / 14), R * .3 * q, minf(R, R * (.3 + _ease(q))), 4.2 * (1 - q), PALE if i % 2 else GOLD, Color(RIM, 1 - q))
		fx.disc(foot, 30 * (1 - q) + 2, GOLD)
		fx.disc(foot, 30 * (1 - q), WHITE)
	# its cloth, two tails in the wind
	var bar := head.lerp(foot, .3)
	for s: float in [-1.0, 1.0]:
		var pts := []
		var wide := []
		for i in 9:
			var u := i / 8.0
			pts.append(head + d * 4 + d * 50 * u * up + o * (s * (5 + 2 * u) + sin(t * 5 - u * 5 + s * .4) * 6 * u))
			wide.append(5.6 * (1 - u * u * .92))
		fx.ribbon(pts, wide.map(func(w): return w + 1.4), Color(RIM, a))
		fx.ribbon(pts, wide, Color(GOLD, a))
		fx.ribbon(pts.map(func(p): return p - o * s * 1.4), wide.map(func(w): return w * .5), Color(PALE, a))
	fx.ribbon([foot, foot.lerp(head, .5), head], [2.2, 3.6, 3.6], Color(RIM, a))
	fx.ribbon([foot, foot.lerp(head, .5), head], [1.0, 2.3, 2.3], Color(PALE, a))
	fx.ribbon([bar - o * 15, bar, bar + o * 15], [3.4, 3.4, 3.4], Color(RIM, a))
	fx.ribbon([bar - o * 14, bar, bar + o * 14], [2.1, 2.1, 2.1], Color(GOLD, a))
	for s: float in [-1.0, 1.0]:
		fx.disc(bar + o * s * 15, 3.7, Color(RIM, a))
		fx.disc(bar + o * s * 15, 2.6, Color(GOLD, a))
	_ball(fx, head, 10.5 * up * (1 + .35 * maxf(0, 1 - (Run.time - f.shot) / .25)), a, .2 * sin(t * 5))


# ---- the lances

static func spear(fx: OrbFX, w: Dictionary) -> void:
	for e in w.met: if is_instance_valid(e): _spikes(fx, e.position, (w.t - w.when.get(e, w.t)) / .3, 9, 22)
	var since: float = w.t - w.ended if w.ended >= 0 else 0.0
	var a := 1 - clampf(since / .22, 0, 1)
	if a <= 0: return
	var head: Vector2 = Lances.tip(w)
	var d: Vector2 = w.way
	var o := d.orthogonal()
	if w.has("path"): SeekFX.ray(fx, w, a)
	var L := minf(w.d - 16, 210 * a)
	if w.has("path"): L = minf(L, w.d - SeekFX.corner(w) + 20)
	if L < 4: return
	var tail := head - d * L
	fx.ribbon([tail, head - d * L * .3, head - d * 20], [0.0, 3.4, 5.4], Color(RIM, a))
	fx.ribbon([tail, head - d * L * .3, head - d * 20], [0.0, 2.2, 4.0], Color(GOLD, a))
	fx.ribbon([tail, head - d * L * .3, head - d * 20], [0.0, 1.1, 2.4], Color(WHITE, a))
	if w.ended >= 0: return
	var c := head - d * 34
	if w.d > 60:
		fx.ribbon([c - o * 15, c, c + o * 15], [2.6, 4.0, 2.6], RIM)
		fx.ribbon([c - o * 14, c, c + o * 14], [1.4, 2.7, 1.4], GOLD)
	fx._plain([head - d * 40, head - d * 20 - o * 9, head + d * 8, head - d * 20 + o * 9], Effects.rim("light") if w.tier > 0 else RIM)
	fx._plain([head - d * 37, head - d * 20 - o * 7, head + d * 4, head - d * 20 + o * 7], GOLD)
	fx._plain([head - d * 33, head - d * 20 - o * 4.4, head + d * 1, head - d * 20 + o * 4.4], WHITE)


static func stake(fx: OrbFX, w: Dictionary) -> void:
	for e in w.met:
		if not is_instance_valid(e): continue
		var q: float = (w.t - w.when.get(e, w.t)) / .3
		if q > 0 and q < 1: fx.bits(e.position, q, 9, 34, 3.2, [LIT, PURPLE, DEEP], {"ang": w.way.angle(), "seed": w.seed}, 1.4, 1.6)
	var since: float = w.t - w.ended if w.ended >= 0 else 0.0
	if w.t < .3: fx.bits(w.o + w.way * 34, w.t / .3, 12, 40, 3.8, [LIT, PURPLE, INK], {"ang": w.way.angle(), "seed": w.seed}, 1.7, 1.5)
	var a := 1 - clampf(since / .26, 0, 1)
	var L := minf(w.d - 18, 118) * a
	if w.has("path"):
		if SeekFX.shadow(fx, w, since): return
		L = minf(L, (w.d - SeekFX.corner(w)) * a if w.passed > 0 else L)
	if L < 6: return
	var head: Vector2 = Lances.tip(w)
	var d: Vector2 = w.way
	var o := d.orthogonal()
	var at := func(u: float, s: float) -> Vector2: return head - d * L * u + o * s
	var edge := Effects.rim("dark") if w.tier > 0 else PURPLE
	# three ragged tails, and the stake in facets
	for i in 3:
		var s := float(i - 1)
		fx.ribbon([at.call(.4, s * 3), at.call(.75, s * (7 + 2 * sin(w.t * 30 + i))), at.call(1.0 + .14 * _rnd(w.seed + i), s * 10)], [5.4, 3.8, 0.0], edge)
		fx.ribbon([at.call(.4, s * 3), at.call(.72, s * (7 + 2 * sin(w.t * 30 + i))), at.call(.95, s * 9.4)], [4.0, 2.2, 0.0], INK)
	fx._plain([at.call(-.05, 0), at.call(.2, -9.5), at.call(.62, -6.5), at.call(.62, 6.5)], edge)
	fx._plain([at.call(-.05, 0), at.call(.62, 6.5), at.call(.2, 9.5)], edge)
	fx._plain([at.call(0, 0), at.call(.2, -7.4), at.call(.6, -4.6), at.call(.6, 4.6)], INK)
	fx._plain([at.call(0, 0), at.call(.6, 4.6), at.call(.2, 7.4)], DEEP)
	fx._plain([at.call(.03, -1), at.call(.2, -6), at.call(.46, -3), at.call(.2, -3)], LIT)


## The nail that holds its shadow: it stands slanting, and shakes as it pulls.
static func _nail(fx: OrbFX, e: Enemy) -> void:
	var m: Array = e.get_meta("nailed")
	var age: float = Run.time - m[3]
	var left: float = m[1] - Run.time
	if left <= 0: return
	var tug := smoothstep(m[2] * .85, m[2], e.position.distance_to(m[0]))
	var d := Vector2(.62, -.78).rotated(sin(Run.time * 34) * .1 * tug)
	var at: Vector2 = m[0] + d * 22 * (1 - _ease(age / .1))
	var o := d.orthogonal()
	var L := 24.0 * minf(1, left / .12)
	fx._plain([at, at + d * L - o * 6, at + d * (L + 3), at + d * L + o * 6], LIT)
	fx._plain([at + d * 3, at + d * (L - 1.4) - o * 4, at + d * (L + .6), at + d * (L - 1.4) + o * 4], INK)
	fx._plain([at + d * 3, at + d * (L - 1.4) - o * 4, at + d * (L - 1.4) - o * 1], PURPLE)
	if age < .3: fx.bits(m[0], age / .3, 7, 24, 2.6, [LIT, PURPLE, INK], {"ang": 0.0, "seed": e.get_instance_id() % 97})


# ---- the novas

## Four corners, each pair (a and d, b and c) with its own strength.
static func _fade(fx: OrbFX, a: Vector2, b: Vector2, c: Vector2, d: Vector2, from: Color, to: Color) -> void:
	var n := fx._p.size()
	for p in [a, b, c, d]: fx._p.append(p)
	for k in [from, to, to, from]: fx._k.append(k)
	fx._i.append_array([n, n + 1, n + 2, n, n + 2, n + 3])


static func _beam(fx: OrbFX, c: Vector2, a: float, far: float, cut: float, wide: float, strong: float) -> void:
	var d := _dir(a)
	var o := d.orthogonal()
	const N := 8
	var to := minf(cut, far)
	for lay in [[1.0, GOLD, .30], [.82, GOLD, .34], [.62, SOFT, .5], [.42, PALE, .6], [.24, WHITE, .9]]:
		for i in N:
			var u0 := lerpf(12, to, float(i) / N)
			var u1 := lerpf(12, to, float(i + 1) / N)
			var w0: float = (3 + wide * u0 / far) * lay[0]
			var w1: float = (3 + wide * u1 / far) * lay[0]
			var f0 := 1 - smoothstep(.55, 1.0, u0 / far)
			var f1 := 1 - smoothstep(.55, 1.0, u1 / far)
			_fade(fx, c + d * u0 - o * w0, c + d * u1 - o * w1, c + d * u1 + o * w1, c + d * u0 + o * w0, Color(lay[1], lay[2] * strong * f0), Color(lay[1], lay[2] * strong * f1))


static func _lamp(fx: OrbFX, c: Vector2, a: float, far: float, wide: float, turned: float, strong: float, storey: int, seed_: int) -> void:
	for s in 2:
		var b := a + s * PI
		var cut := Novas.lit(c, _dir(b), far, storey)
		# the light it leaves behind it as it goes
		var n := clampi(int(turned / .1), 0, 9)
		for i in n:
			var g := b - (i + .5) * .1
			var L := minf(Novas.lit(c, _dir(g), far, storey), far * .94)
			var k := .36 * (1 - i / 9.0) * strong
			_fade(fx, c + _dir(g + .05) * 12, c + _dir(g + .05) * L, c + _dir(g - .05) * L, c + _dir(g - .05) * 12, Color(SOFT, k), Color(SOFT, k * .25))
		_beam(fx, c, b, far, cut, wide, strong)
		if cut < far - 8: _spikes(fx, c + _dir(b) * cut, fposmod(Run.time * 5 + seed_ * .1, 1.0) * .8, 5, 11)


static func beams(fx: OrbFX, w: Dictionary) -> void:
	var d: Dictionary = NovaData.KINDS.light
	var c := Novas._c(w)
	var x: float = w.t
	var stop: float = d.from + d.turn
	var strong := smoothstep(0, d.from, x) * (1 - smoothstep(stop, stop + .14, x))
	if w.seeks: NovaSeekFX.lamps(fx, w, c, x)
	elif strong > 0: _lamp(fx, c, Novas.turned(w, x), w.R * d.far * minf(1, .3 + x / d.from * .7), 26, TAU * clampf((x - d.from) / d.turn, 0, 1), strong, w.storey, w.seed)
	for q in w.small:
		var y: float = x - q.t
		var s := smoothstep(0, .06, y) * (1 - smoothstep(d.turn, d.turn + .14, y))
		if s > 0:
			_lamp(fx, q.p, q.a + TAU * minf(1, y / d.turn), d.small_far, 13, TAU * minf(1, y / d.turn), s, w.storey, w.seed)
			_ball(fx, q.p, 9.5, s)
	if strong > 0 and not w.seeks: _ball(fx, c, 8 * strong, strong, .3 * sin(x * 30))
	for g in w.get("glints", []): if is_instance_valid(g[0]): _spikes(fx, g[0].position, (x - g[1]) / .32, 9, 12 if g.size() > 3 and g[3] else 20)


static func midnight(fx: OrbFX, w: Dictionary, t: float) -> void:
	var c := Novas._c(w)
	var x: float = w.t
	var a := 1 - smoothstep(w.life - .35, w.life, x)
	var R: float = w.R * _ease(x / w.open) * 1.0
	if R < 4: return
	if not w.tongues.is_empty(): return NovaSeekFX.night(fx, w, t, c, R, a)
	fx.disc(c, R * .86, Color(INK, .55 * a))
	fx.disc(c, R * .72, Color(DEEP, .18 * a))
	# its edge: blades that turn (all of it inside what it reaches)
	_arcs(fx, c, R * .82, 10, 1.0, 5.6, t * .7, Color(INK, a), -R * .18)
	_arcs(fx, c, R * .82, 10, .98, 4.3, t * .7 + .01, Color(PURPLE, a), -R * .17)
	fx.ring(c, R * .835, 3.4, Color(PURPLE, a))
	fx.ring(c, R * .82, 1.6, Color(LIT, .9 * a))
	for i in 14:
		var p := c + _dir(i * 2.4 + w.seed) * R * .78 * sqrt(_rnd(w.seed + i))
		_star(fx, p, (2.2 + 2.6 * _rnd(i)) * (.6 + .4 * sin(t * 6 + i * 2)), 0, Color(TALON, .9 * a))


static func claws(fx: OrbFX, w: Dictionary) -> void:
	for l in w.get("loom", []):
		if not is_instance_valid(l.e): continue
		var p := Shapes.stands(w, l)
		var v: Vector2 = l.e.position - p
		_swipe(fx, p + v * .7, v.angle(), (w.t - l.claw + .06) / .34, 15 + l.e.r * .6, 0)


## Three pale scratches across, one after another.
static func _swipe(fx: OrbFX, c: Vector2, look: float, q: float, r: float, flip: int) -> void:
	if q < 0 or q >= 1: return
	var d := _dir(look)
	var o := d.orthogonal() * (1 if flip == 0 else -1)
	for i in 3:
		var from := clampf(q * 2.2 - .9, 0, 1)
		var to := clampf(q * 2.6 - i * .12, 0, 1)
		if to <= from: continue
		var pts := []
		var wide := []
		for j in 9:
			var u := lerpf(from, to, j / 8.0)
			pts.append(c + d * ((i - 1) * 6.5 + sin(u * PI) * r * .32) + o * (u * 2 - 1) * r)
			wide.append(2.7 * sin(j / 8.0 * PI))
		fx.ribbon(pts, wide.map(func(k): return k + 1.1), PURPLE)
		fx.ribbon(pts, wide, TALON)


# ---- shadows with their owner's shape

## Two of these: one for those that lie on the ground, under everybody, and one for those on their feet.
class Shapes extends Node2D:
	var up := false
	static var _flat: ShaderMaterial

	static func make(standing: bool) -> Shapes:
		var n := Shapes.new()
		n.up = standing
		n.z_index = 3 if standing else 1
		if _flat == null:
			_flat = ShaderMaterial.new()
			_flat.shader = Shader.new()
			# (a picture's outline in one colour, whatever the picture's own)
			_flat.shader.code = "shader_type canvas_item;\nvarying vec4 ink;\nvoid vertex() { ink = COLOR; }\nvoid fragment() { COLOR = vec4(ink.rgb, ink.a * smoothstep(.3, .6, texture(TEXTURE, UV).a)); }"
		n.material = _flat
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if standing:
			n._sandy = Node2D.new()
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			# (a picture in sand: its own lines and shapes, in four tones)
			m.shader.code = """shader_type canvas_item;
varying vec4 ink;
void vertex() { ink = COLOR; }
void fragment() {
	vec4 q = texture(TEXTURE, UV);
	float v = dot(q.rgb, vec3(.3, .5, .2)) / max(q.a, .01);
	vec3 c = mix(vec3(.42, .28, .12), vec3(.72, .54, .28), smoothstep(.13, .19, v));
	c = mix(c, vec3(.9, .77, .53), smoothstep(.29, .34, v));
	c = mix(c, vec3(.99, .92, .75), smoothstep(.62, .68, v));
	COLOR = vec4(c, ink.a * q.a);
}"""
			n._sandy.material = m
			n._sandy.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			n._sandy.draw.connect(n._mirages)
			n.add_child(n._sandy)
		return n

	var _sandy: Node2D
	var _any := false
	func _process(_dt: float) -> void:
		var some: bool = not Run.SHADES.is_empty() or not Shields.decoy.is_empty() or Run.LINKS.any(func(w): return w.el in ["sand", "dark"]) or Run.NOVAS.any(func(w): return w.el == "dark") or Run.CHANS.any(func(w): return w.el == "dark") or Run.E.any(func(e): return e.has_meta("nailed") or e.has_meta("darkened"))
		if some or _any:
			queue_redraw()
			if _sandy: _sandy.queue_redraw()
		_any = some

	func _one(pic: Array, x: Transform2D, c: Color) -> void:
		for q in pic:
			draw_set_transform_matrix(x * q.x)
			if q.has("p"): draw_colored_polygon(q.p, c)
			elif q.has("c"): draw_circle(Vector2.ZERO, q.c, c)
			elif q.from.has_area(): draw_texture_rect_region(q.t, q.r, q.from, c)
			else: draw_texture_rect(q.t, q.r, false, c)

	## Black with a purple edge; on its feet, with some body to it.
	func _shade(pic: Array, x: Transform2D, a: float, edge: float, body: bool, rim := LIT) -> void:
		if a <= .02: return
		for i in 8: _one(pic, Transform2D(0, Vector2.from_angle(i * PI / 4) * edge) * x, Color(rim, a))
		_one(pic, x, Color(INK, a))
		if body:
			_one(pic, Transform2D(0, Vector2(-1.5, -2)) * x.scaled_local(Vector2.ONE * .8), Color(DEEP, a))
			_one(pic, Transform2D(0, Vector2(-3, -4)) * x.scaled_local(Vector2.ONE * .5), Color("#432673", a))

	## Lying: from its feet, stretched along `v`.
	func _lying(pic: Array, r: float, at: Vector2, v: Vector2, a: float, edge := 1.6) -> void:
		var L := v.length()
		if L < 2: return
		var u := v / L
		var n := u.orthogonal()
		# (a picture goes farther than the circle it stands on)
		var s := (L / 2 + 4) / maxf(r * (1.45 if pic[0].has("t") else 1.0), 4)
		var x := Transform2D(u * s * u.x + n * .82 * n.x, u * s * u.y + n * .82 * n.y, at + v / 2)
		_shade(pic, x, a, edge, false)

	## Where Midnight wakes this one's: beside it, each on its own side.
	static func stands(w: Dictionary, l: Dictionary) -> Vector2:
		var out: Vector2 = (l.e.position - Novas._c(w)).normalized() if l.e.position.distance_to(Novas._c(w)) > 1 else Vector2.RIGHT
		return l.e.position + out.rotated(1.75 * l.side) * (l.e.r * 1.5 + 12)

	## The shape of you that steam leaves (ShieldFX).
	func _yours() -> void:
		var d: Dictionary = Shields.decoy
		if d.is_empty(): return
		var gone := clampf((Run.time - d.till) / .45, 0, 1)
		var a := minf(1, (Run.time - d.from) / .2) * (1 - gone)
		var at := Transform2D(d.look, Vector2.ONE * (1 + .3 * gone), 0, d.p)
		for i in 8: _one(d.pic, Transform2D(0, Vector2.from_angle(i * PI / 4) * 1.7) * at, Color("#7d5f5b", a))
		_one(d.pic, at, Color("#ead3ce", a))
		_one(d.pic, Transform2D(0, Vector2(-1, -1.5)) * at.scaled_local(Vector2.ONE * .84), Color("#f8ebe8", a))
		_one(d.pic, Transform2D(0, Vector2(-2.5, -3)) * at.scaled_local(Vector2.ONE * .5), Color("#ffffff", a))

	## You, made of sand: laid over whoever another takes for you, or by itself (ChainFX).
	func _mirages() -> void:
		for w in Run.LINKS:
			if w.el != "sand": continue
			for q in w.s.get("pairs", []):
				var m: Dictionary = q[1]
				if m.body != null and is_instance_valid(m.body): m.p = m.body.position
				elif m.body == null and is_instance_valid(m.on) and m.on.hp > 0: m.p = m.on.position
				if is_instance_valid(q[0]): m.look = m.p.angle_to_point(q[0].position)
				var pic := Shields.yours("cast1")
				var come := smoothstep(0, .3, Run.time - m.from)
				var gone := clampf((Run.time - m.gone) / .45, 0, 1) if m.has("gone") else 0.0
				var a := come * (1 - gone)
				if a <= .02: continue
				# (it ripples, as hot air does, and at the end runs away along the ground)
				var wave := Vector2(1 + .035 * sin(Run.time * 7 + w.seed), 1 - .035 * sin(Run.time * 7 + w.seed)) * Vector2(1 + gone * .5, 1 - gone * .3)
				var at := Transform2D(m.get("look", 0.0), wave, .05 * sin(Run.time * 4.3 + w.seed), m.p)
				for q2 in pic:
					_sandy.draw_set_transform_matrix(at * q2.x)
					# (and who it hides shows through it now and then)
					var c := Color(1, 1, 1, a * (.86 - .1 * sin(Run.time * 3.1 + w.seed)))
					if q2.from.has_area(): _sandy.draw_texture_rect_region(q2.t, q2.r, q2.from, c)
					else: _sandy.draw_texture_rect(q2.t, q2.r, false, c)

	func _draw() -> void:
		if up:
			_yours()
			for s in Run.SHADES:
				var rise := smoothstep(0, LateData.RISES, s.t)
				var a := smoothstep(0, .35, s.life - s.t)
				var lunge := maxf(0, 1 - (Run.time - s.claws) / .22) * 7
				var x := Transform2D(s.look - s.face0, Vector2(lerpf(1.6, 1, rise), lerpf(.5, 1, rise)) * s.size * maxf(a, .02), 0, s.p + Vector2.from_angle(s.look) * lunge + Vector2(-3, -5) * rise)
				_shade(s.pic, x, 1.0 if a > .05 else 0.0, 2.6 if s.lit else 1.9, rise > .6 and a > .5, SOFT if s.lit else LIT)
		else:
			for s in Run.SHADES:
				# (tied by the feet to whom it belongs, while they live)
				if is_instance_valid(s.of) and s.of.hp > 0 and is_same(s.of, s.on): _lying([{"c": 7.0, "x": Transform2D.IDENTITY}], 7, s.of.position, (s.p - s.of.position) * smoothstep(0, .35, s.life - s.t), 1.0, 1.2)
			for w in Run.CHANS:
				if w.el == "dark" and w.ended < 0 and w.s.has("pic") and is_instance_valid(w.s.on) and w.s.on.hp > 0: _lying(w.s.pic, w.s.on.r, w.s.on.position, ChannelFX.pulled(w), 1.0, 2.0)
			for e in Run.E:
				if e.hp <= 0 or e.sunk: continue
				if e.has_meta("nailed"):
					var m: Array = e.get_meta("nailed")
					var k := smoothstep(0, .12, Run.time - m[3]) * smoothstep(0, .2, m[1] - Run.time)
					_lying(m[4], e.r, e.position, (m[0] - e.position) * k, 1.0)
				elif not e.has_meta("shadowless") and Umbra.dark(e) > 0:
					# (darkened: once, a thin edge; twice, a thick one)
					var n := Umbra.dark(e)
					_shade(Umbra.shape(e), Transform2D(0, e.position + Vector2(3, 4)), .75 if n == 1 else .95, 1.1 if n == 1 else 2.4, false, PURPLE if n == 1 else LIT)
		for w in Run.NOVAS:
			if w.el != "dark": continue
			for l in w.get("loom", []):
				if not is_instance_valid(l.e): continue
				var claw: float = l.claw
				var x: float = w.t
				var out := smoothstep(l.t, l.t + .3, x)
				var on_feet := x > claw - .2 and x < claw + .36
				var a := 1 - smoothstep(claw + .5, claw + .62, x)
				var p := stands(w, l)
				var v: Vector2 = p - l.e.position
				if on_feet and up:
					var k := smoothstep(claw - .2, claw - .04, x)
					var jump := maxf(0, 1 - absf(x - claw - .05) / .13) * 9
					_shade(l.pic, Transform2D((-v).angle() - l.face, Vector2.ONE * lerpf(.8, 1.12, k), 0, p - v.normalized() * jump + Vector2(-3, -5) * k), a, 1.9, true)
				elif not on_feet and not up: _lying(l.pic, l.e.r, l.e.position + v * .25, v * 1.6 * out * a, 1.0)
		if up: _claws()
		draw_set_transform_matrix(Transform2D.IDENTITY)

	## (ChainSeeker.claw) His own shadow stands up for a moment and claws him; if it was up already, only its claws are seen.
	func _claws() -> void:
		for w in Run.LINKS:
			if w.el != "dark": continue
			for m in w.marks:
				if m.k != "claw": continue
				var x: float = Run.time - m.t
				var c: Vector2 = m.e.position if is_instance_valid(m.e) else m.p
				if not m.up:
					var k: float = smoothstep(0, m.late * .7, x) * (1 - smoothstep(m.late + .2, m.life, x))
					var out: Vector2 = Vector2.from_angle(.5) * (m.r * 1.5 + 12)
					var jump := maxf(0, 1 - absf(x - m.late) / .13) * 12
					_shade(m.pic, Transform2D((-out).angle() - m.face, Vector2(lerpf(1.6, 1, k), lerpf(.5, 1, k)) * maxf(k, .02), 0, c + out - out.normalized() * jump + Vector2(-3, -5) * k), k, 1.9, k > .6)
				var v: float = (x - m.late + .03) / .28
				if v <= 0 or v >= 1: continue
				draw_set_transform_matrix(Transform2D.IDENTITY)
				for i in 3:
					var a: Vector2 = c + Vector2(6 + (i - 1) * 8, -20 * m.side)
					var b: Vector2 = c + Vector2(-4 + (i - 1) * 8, 20 * m.side)
					b = a.lerp(b, minf(1, v * 3.5))
					var n: Vector2 = (b - a).orthogonal().normalized() * 3.4 * (1 - v * v)
					var mid := a.lerp(b, .5) + Vector2(-5, 0)
					if a.distance_to(b) < 3 or n.length() < .4: continue
					for z: Array in [[2.0, INK], [1.0, SOFT]]: draw_colored_polygon([a, mid + n * z[0], b, mid - n * z[0]], z[1])


# ---------- your own shadow (v0.224)

## How dark it is under you, 0 to 1: while any spell of darkness uses your shadow. It is always the one at your feet that goes dark, stretches from there and comes back there.
static func _used() -> float:
	var k := 0.0
	for w in Run.ORBITS: if w.el == "dark": k = maxf(k, OrbitFX._up(w))
	for w in Run.SHIELDS: if w.el == "dark": k = maxf(k, ShieldFX.up(w))
	for w in Run.AURAS: if w.el == "dark": k = maxf(k, minf(1, w.t / .25) if w.ended < 0 else 0.0)
	for w in Run.LINKS: if w.el == "dark": k = maxf(k, minf(1, w.t / .12) * (1 - smoothstep(.5, .9, w.t)))
	return k


static func yours(fx: OrbFX) -> void: if _used() > .02: fx.lines(_mine.bind(fx))


static func _mine(fx: OrbFX) -> void:
	var P := Run.P
	if P == null or P._sprite == null or not P.visible: return
	var k := _used()
	if k < .02: return
	fx._flush()
	var tex := P._sprite.texture
	for q: Array in [[1.12, PURPLE], [1.02, INK]]:
		fx.draw_set_transform(P.position + P._look.position + Vector2(7, 10) * k, P._look.rotation, P._sprite.scale * q[0] * (1 + .06 * sin(Run.time * 4)))
		for i in 2: fx.draw_texture(tex, Vector2(-71, -72), Color(0, 0, 0, k) if i == 0 and q[1] == INK else Color(q[1].r * .9, q[1].g * .9, q[1].b * .9, k))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)

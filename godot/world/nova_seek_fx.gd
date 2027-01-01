class_name NovaSeekFX
## What a nova with the Seeking rune sends to whoever is just outside, as it is seen (v0.198, docs/novas.md; what it does is in NovaSeeker). After the owner's own drawings: what goes
## is a piece of the nova itself, born stuck to it, going the way it turns, with its own edge; and each one ends in its own way.

const PALE_EDGE := Color("#3b6f96")
const SOIL := [Color("#1f140b"), Color("#2a1b10"), Color("#5b4029"), Color("#906841"), Color("#b58c5c"), Color("#d3ab7a")]

static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func ei(x: float) -> float: return x * x * x
static func eio(x: float) -> float: return smoothstep(0.0, 1.0, x)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func _edge(w: Dictionary) -> Color: return Effects.rim(w.el) if w.tier > 0 else Color(ShieldFX.OUT[w.el])
## Where they are, if they still are.
static func _on(q: Dictionary) -> Vector2: return q.e.position if Novas._here(q.e) else q.q
static func _r(q: Dictionary) -> float: return q.e.r if is_instance_valid(q.e) else 14.0
## Its points between two shares of the way.
static func cut(q: Dictionary, a: float, b: float, n := 24) -> Array: return range(n + 1).map(func(i): return NovaSeeker.at(q, lerpf(a, b, i / float(n))))


static func under(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	for q in w.tongues:
		match w.el:
			"earth": _crack(fx, w, q, x)
			"plant": _vine(fx, w, q, x, t)
			"frost": _rime(fx, w, q, x)
			"steam": _wisp(fx, w, q, x, t, false)


## (NovaFX.ground) Under the whirlpool itself, so that they come out from beneath its edge.
static func arms(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	for q in w.tongues: _arm(fx, w, q, x, t)


static func over(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	for q in w.tongues:
		match w.el:
			"fire": _lash(fx, w, q, x, t)
			"wind": _gust(fx, w, q, x, t)
			"lightning": _leap(fx, w, q, x, t)
			"steam": _wisp(fx, w, q, x, t, true)
	if w.el == "frost": for h in w.get("flights", []): _flies(fx, w, h, x)


# ---- fire: a stretch of the ring comes loose, smooth inside and with its tongues blown back outside

static func _lash(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, t: float) -> void:
	var f1 := pow(seg(x, q.t0, q.t1), .85)
	var f0 := pow(seg(x, q.t1 - .12, q.t1 + .26), 1.2)
	if x > q.t1 and x < q.t1 + .4 and not q.has("lost"):
		var v := NovaSeeker.dir(q, 1)
		fx.bits(_on(q), (x - q.t1) / .4, 12, 34, 3.0, ShieldFX.I("flame", ShieldFX.FLAME), {"ang": v.angle(), "seed": q.seed}, 2.0, 1.0, false)
		if x < q.t1 + .12: LateFX._star(fx, _on(q) - v * 5, 17 * (1 - (x - q.t1) * 5), v.angle(), ShieldFX.I("flame", ShieldFX.FLAME)[0])
	if f1 < .05: return
	var ink := ShieldFX.I("flame", ShieldFX.FLAME)
	for i in 9:      # (and embers that it leaves)
		var u := _rnd(q.seed + i)
		var s := x - lerpf(q.t0, q.t1, u)
		if s > 0 and s < .5: _dot(fx, NovaSeeker.at(q, u) + _dir(i * 2.4) * (4 + 26 * s), 2.2 * (1 - s / .5), ink[1 + i % 2])


## The stretch itself, in the ring's own fire (NovaFX.top: by its shader, under the lines).
static func flames(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	for q in w.tongues:
		var f1 := pow(seg(x, q.t0, q.t1), .85)
		var f0 := pow(seg(x, q.t1 - .12, q.t1 + .3), 1.2)
		if f1 < .06 or f0 > .96: continue
		var a := f0 * .97
		var b := maxf(a + .04, f1)
		var n := 44
		var big := .80 * (.4 + .6 * seg(x, q.t0, q.t0 + .18)) * minf(1, q.len * (b - a) / 50.0)
		var wide := range(n + 1).map(func(i): return big * pow(sin(PI * pow(lerpf(.02, .985, i / float(n)), 1.25)), .65))
		fx.strip(OrbFX.BLAZE, "fire", cut(q, a, b, n), wide, w.R * 1.02, .78, q.seed - t * 1.6, lerpf(.44, .66, f0), w.seed, t, w.tier)


# ---- water: the whirlpool puts out an arm that hooks them and brings them in

static func _arm(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, t: float) -> void:
	var c := Novas._c(w)
	var R: float = w.R
	var p := _on(q)
	var d := c.distance_to(p)
	var k := 1.0
	if x > q.t1: k = smoothstep(.72, 1.0, d / R) if not q.boss and not q.has("lost") and Novas._here(q.e) else 1 - seg(x, q.t1 + .1, q.t1 + .5)
	if w.t > NovaData.KINDS.water.spin - .2: k *= 1 - seg(x, NovaData.KINDS.water.spin - .2, NovaData.KINDS.water.spin)
	if k <= .01: return
	var ink := ShieldFX.I("wave", ShieldFX.WAVE)
	var a := c.angle_to_point(p)
	var r := _r(q) + 8.0
	var K := []
	if q.mids.is_empty():
		for j in 12:
			var u := j / 11.0
			K.append(c + _dir(a - 1.75 * (1 - u) - .08) * lerpf(R * .74, d + r * .95, .6 * eio(u) + .4 * u))
	else:
		K = cut(q, 0, 1 - r / maxf(q.len, r * 2), 14)
		a = NovaSeeker.dir(q, 1).angle() - 1.3
	for j in 8: K.append(p + _dir(a + (.35 + j * .36) * 1.15 - .12) * r * (1 - .025 * j))      # (and all round them)
	var raw := ShieldSeeker.even(ChannelSeeker.line(K, K[0].direction_to(K[1])), 46)
	var got := .6 + .4 * eo(seg(x, q.t1 - .08, q.t1 + .18))
	var f1: float = lerpf(.16, .6, seg(x, q.t0, q.t1)) if x < q.t1 else got
	var n := clampi(int(45 * f1), 4, 45)
	var pts := Array(raw.slice(0, n + 1))
	for i in range(1, pts.size() - 1): pts[i] += (raw[i + 1] - raw[i - 1]).normalized().orthogonal() * 1.5 * sin(i * .8 - t * 24)
	var wide := func(i: int) -> float: return (20.0 * pow(sin(PI * pow(i / float(n), .62)), .75) * (.4 + .6 * k) * (1 - .35 * maxf(0, i / float(n) - .5)) + .6) * minf(1.1, maxf(.85, R / 110)) * .5
	var ws := range(n + 1).map(wide)
	fx.ribbon(pts.map(func(v): return v + Vector2(2, 4)), ws, Color(.05, .1, .2, .22))
	fx.ribbon(pts, ws.map(func(v): return v + 1.8), _edge(w))
	for j in 20:      # (foam along its outer side, like the ring's)
		var i := clampi(int(n * (.24 + .7 * j / 19.0)), 1, n - 1)
		var o: Vector2 = (pts[i + 1] - pts[i - 1]).normalized().orthogonal()
		_dot(fx, pts[i] + o * ws[i], (1.6 + 2.3 * _rnd(j + 3)) * k, ink[0 if j % 3 else 1])
		if j % 4 == 0: _dot(fx, pts[i] + o * (ws[i] + 5 + 7 * _rnd(j + int(t * 8))), (1.0 + 1.6 * _rnd(j + 9)) * k, ink[1])
	fx.ribbon(pts, ws, ink[3])
	fx.ribbon(pts, ws.map(func(v): return v * .8), ink[2])
	for z: Array in [[-.45, .15, 1], [.08, .12, 0], [.42, .15, 1], [-.18, .08, 3]]:
		var line := range(n + 1).map(func(i): return pts[i] + (pts[mini(n, i + 1)] - pts[maxi(0, i - 1)]).normalized().orthogonal() * ws[i] * (z[0] + .1 * sin(i * .3 - t * 20 + z[0] * 8)))
		fx.ribbon(line, range(n + 1).map(func(i): return ws[i] * z[1] * (.7 + .5 * sin(i * .27 - t * 20 + z[0] * 5))), ink[z[2]])


# ---- earth: a crack runs to them, and a rock breaks out under their feet

static func _crack(fx: OrbFX, w: Dictionary, q: Dictionary, x: float) -> void:
	var gone: float = q.t1 + .9
	var al := 1 - seg(x, gone, gone + .35)
	var go := seg(x, q.t0, q.t1 - .02)
	if go <= 0 or al <= 0: return
	var n := 14
	var K := []
	for i in n + 1:
		var u := float(i) / n
		K.append(NovaSeeker.at(q, u) + NovaSeeker.dir(q, u).orthogonal() * (_rnd(q.seed + i * 3) - .5) * 15 * sin(PI * clampf(u, .04, 1)))
	var m := clampi(ceili(go * n), 1, n)
	var pts := K.slice(0, m + 1)
	pts[-1] = K[m - 1].lerp(K[m], go * n - (m - 1))
	for z: Array in [[8.6, SOIL[0]], [7.4, SOIL[3]], [4.6, SOIL[1]]]:
		fx.ribbon(pts, range(m + 1).map(func(i): return z[0] * (.72 + .5 * _rnd(q.seed + i * 7)) * minf(1, (m - i) * .45 + .15)), Color(z[1], al))
	for j: Array in [[3, 1], [6, -1], [9, 1], [11, -1]]:      # (side cracks)
		if j[0] >= m: continue
		var a: float = (K[j[0] + 1] - K[j[0]]).angle() + j[1] * .9
		fx.ribbon([K[j[0]], K[j[0]] + _dir(a + .2) * 11, K[j[0]] + _dir(a) * 21], [2.4, 1.5, 0.0], Color(SOIL[1], al))
	var far := q.len as float
	var many := clampi(int(far / 11), 5, 16)
	for i in many:
		var u := (i + .8 + .9 * (_rnd(q.seed + i * 3) - .5)) / (many + .6)
		var h := lerpf(q.t0, q.t1, u * .95)
		var z := eo(seg(x, h, h + .08)) * (1 - ei(seg(x, gone - .2 + .2 * _rnd(i), gone + .3)))
		if z <= .03: continue
		var up := sin(PI * seg(x, h, h + .32))
		var p: Vector2 = K[clampi(roundi(u * n), 0, n)] + NovaSeeker.dir(q, u).orthogonal() * (1 if _rnd(q.seed + i * 5) > .45 else -1) * (9 + 9 * _rnd(q.seed + i))
		var s: float = [.34, .16, .27, .13, .3, .2, .12, .22, .15][(i + q.seed) % 9] * 46 * (1.1 - .25 * u) * z * (1 + .4 * up)
		fx.disc(p + Vector2(2 + 5 * up, 3 + 8 * up), s * .46, Color(0, 0, 0, .28))
		_slab(fx, p, s * .56, q.seed + i, al)
	_rises(fx, w, q, x, al)


## A stone seen from above: its flat top, and each of its sides in its own light.
static func _slab(fx: OrbFX, p: Vector2, r: float, sd: int, al := 1.0, sides := 7, flat := .76) -> void:
	if r < 1.2: return
	var V := range(sides).map(func(m): return p + _dir(m * TAU / sides + .6 * (_rnd(m + sd) - .5)) * r * (.78 + .36 * _rnd(m * 3 + sd)))
	var T := V.map(func(v): return p.lerp(v, flat) + Vector2(-.05, -.07) * r)
	for m in sides:
		var v: Vector2 = V[m]
		var b: Vector2 = V[(m + 1) % sides]
		var o := ((v + b) / 2 - p).normalized()
		fx._plain([p, v + (v - p).normalized() * 1.5, b + (b - p).normalized() * 1.5], Color(SOIL[0], al))
	for m in sides:
		var n := (m + 1) % sides
		var L := -cos((((V[m] + V[n]) as Vector2) / 2 - p).angle() - .9)
		fx._plain([V[m], V[n], T[n], T[m]], Color(SOIL[5] if L > .35 else SOIL[3] if L > -.45 else SOIL[2], al))
	NovaFX._fill(fx, p, T, Color(SOIL[4], al))


static func _rises(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, al: float) -> void:
	if q.has("lost"): return
	var z := eio(seg(x, q.t1 - .1, q.t1 + .16)) * (1 - ei(seg(x, q.t1 + .75, q.t1 + 1.2)))
	if z <= .03: return
	var up := sin(PI * seg(x, q.t1 - .02, q.t1 + .45))
	var p: Vector2 = q.q
	var R := maxf(24, _r(q) * 1.55)
	fx.disc(p + Vector2(6, 10), R * 1.25 * z, Color(0, 0, 0, .28 * al))
	for s: Array in [[-.3, 1.12, .62], [.75, 1.22, .36], [1.5, 1.08, .55], [2.5, 1.24, .32], [3.15, 1.14, .5], [4.35, 1.2, .44]]:
		_slab(fx, p + _dir(s[0] + q.seed) * R * (s[1] + .15 * up) * (.4 + .6 * z), R * s[2] * .62 * z, q.seed + int(s[0] * 10), al)
	_slab(fx, p, R * z * (1 + .14 * up), q.seed + 2, al, 8, .84)
	var f := seg(x, q.t1, q.t1 + .4)
	if f <= 0 or f >= 1: return
	for i in 15:
		var g := p + _dir(i * 2.4) * R * (1.0 + (.9 + .8 * _rnd(q.seed + i)) * eo(f))
		if i % 2: _dot(fx, g, (5.0 + 3.5 * _rnd(i)) * (1 - ei(f)), Color("#e0cda6", 1 - f * .6))
		else: _slab(fx, g, 4.6 * (1 - ei(f)), i, 1, 5)


# ---- wind: a gust comes loose from the braid, takes hold of them and carries them off

static func _gust(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, t: float) -> void:
	var loose := minf(1, (x - q.t0) / .16)
	var out := 72.0      # (how far it goes on once it has them)
	var all: float = q.len + out
	var hit: float = q.len / all
	var f1 := hit * (.5 * seg(x, q.t0, q.t1) + .5 * eio(seg(x, q.t0, q.t1))) if x < q.t1 else lerpf(hit, 1.0, eo(seg(x, q.t1, q.t1 + .5)))
	var f0 := pow(seg(x, q.t1 - .14, q.t1 + .7), 1.15)
	if f1 < .05 or f0 > .95: return
	var ink := ShieldFX.I("air", ShieldFX.AIR)
	var v := NovaSeeker.dir(q, 1)
	var al := 1 - seg(x, q.t1 + .45, q.t1 + .72)
	var at := func(u: float) -> Vector2:
		var s := u * all
		if s <= q.len: return ChannelSeeker.at(q, s)
		var y: float = (s - q.len) / out
		return q.pts[-1] + v.rotated(.35 * y) * out * y
	var n := 34
	var a := f0 * .97
	var b := maxf(f1, a + .03)
	if (b - a) * all < 14: return
	var mid := range(n + 1).map(func(i): return at.call(lerpf(a, b, i / float(n))))
	for s: Array in [[6.0, .05, 0.0, 4.3, 1, 1.0], [7.0, .05, 3.0, 3.1, 0, .93], [10.5, .043, 1.5, 1.25, 0, .86]]:      # (three strands that cross over each other)
		var m := maxi(4, int(n * s[5]))
		var pts := []
		var ws := []
		for i in m + 1:
			var g: float = lerpf(a, b, i / float(n)) * all
			var way: Vector2 = (mid[mini(n, i + 1)] - mid[maxi(0, i - 1)]).normalized()
			pts.append(mid[i] + way.orthogonal() * sin(g * s[1] - t * 7.8 + s[2]) * s[0] * loose * minf(1, minf(i, m - i) * .16 + .1))
			ws.append(s[3] * (1 - .35 * f0) * pow(sin(PI * clampf(i / float(m), .01, .99)), .55))
		fx.ribbon(pts, ws.map(func(k): return k + 1.1), Color(ShieldFX.OUT.wind, .55 * al))
		fx.ribbon(pts, ws, Color(ink[s[4]], .95 * al))
	for i in 7:
		var u := lerpf(a, b, _rnd(q.seed + i))
		var g: Vector2 = at.call(u) + _dir(i * 2.4 + t * 5) * (8 + 7 * _rnd(i + 3))
		if i % 2: TrapFX._leaf(fx, g, t * 9 + i, 4.2 * al, Color(TrapFX.LEAF[i % 3]))
		else: _dot(fx, g, 1.6 * al, Color("#b9a67a"))


# ---- lightning: it leaps from the nearest one it has hit

static func _leap(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, t: float) -> void:
	if q.has("lost") or x > w.blow + .05: return
	var ink := OrbFX.inks("lightning")
	var edge: Color = Effects.rim("lightning") if w.tier > 0 else Color("#8a5410")
	var g := seg(x, q.t0, q.t1)
	var a: Vector2 = q.src.position if Novas._here(q.src) else NovaSeeker.at(q, 0)
	var b := a.lerp(_on(q), g)
	var tick := int(t * 20) + int(q.seed)
	var L := a.distance_to(b)
	var wide := (4.4 if g >= 1 else 3.6) * clampf(L / 55, .15, 1)
	var n := clampi(int(L / 13), 2, 14)
	var side := a.direction_to(b).orthogonal()
	var pts := range(n + 1).map(func(i): return a.lerp(b, i / float(n)) + (side * (_rnd(tick * 7 + i * 5) - .5) * 17 if i > 0 and i < n else Vector2.ZERO))
	var m := clampi(1 + int(_rnd(tick) * (n - 2)), 0, n - 1)
	var way := a.direction_to(b).rotated(.95 if tick % 2 else -.95)
	var fork := [pts[m], pts[m] + way * minf(11, L * .2), pts[m] + way.rotated(.6) * minf(22, L * .4)]      # (and one fork)
	for z: Array in [[1.0, 1.1, edge], [1.0, 0.0, ink[1]], [.42, 0.0, ink[0]]]:
		fx.ribbon(fork, [wide * .6 * z[0] + z[1], wide * .4 * z[0] + z[1], 0.0], z[2])
		fx.ribbon(pts, range(n + 1).map(func(i): return wide * z[0] * lerpf(1, .6 if g >= 1 else .08, pow(i / float(n), 1.6)) + z[1]), z[2])
	if g < 1: return
	LateFX._star(fx, _on(q), 20 * (.8 + .25 * sin(t * 40)), t * 20, ink[1])
	LateFX._star(fx, _on(q), 11, t * 20, ink[0])


# ---- steel: the free spike nearest to them turns in the air and goes

static func spike(fx: OrbFX, w: Dictionary, s: Dictionary, x: float, ink: Array) -> void:
	var q: Dictionary = s.tongue
	var u := _dir(s.a)
	var to := _on(q)
	var turned: float = q.t0 + NovaData.SEEK.turns
	var v := NovaSeeker.dir(q, 1)
	if x >= q.t1:
		if q.has("lost"): return NovaFX._dust(fx, to, x - q.t1, q.seed)
		var al := 1 - smoothstep(q.t1 + .36, q.t1 + .56, x)
		if al > 0: NovaFX._spike(fx, to - v * _r(q) * .3, v.angle(), 1, ink, al)
		else: NovaFX._dust(fx, to - v * 16, x - q.t1 - .56, q.seed)
		fx.bits(to, clampf((x - q.t1) / .3, 0, 1), 8, 34, 2.6, ink, {"seed": q.seed, "ang": v.angle() + PI}, 1.0, 2.6, false)
		return
	var first := NovaSeeker.dir(q, 0).angle()
	if x < turned:
		NovaFX._spike(fx, NovaSeeker.at(q, 0) + _dir(lerp_angle(s.a, first, eio(seg(x, q.t0, turned)))) * 15, lerp_angle(s.a, first, eio(seg(x, q.t0, turned))), 1, ink, 1)
		return
	var g := pow(seg(x, turned, q.t1), 1.5)
	var d := NovaSeeker.dir(q, g)
	var p := NovaSeeker.at(q, g)
	var tail := cut(q, maxf(0, g - .45), g, 8)
	if g > .08: fx.ribbon(tail, range(9).map(func(i): return 2.4 * i / 8.0), Color(ink[0], .6))
	NovaFX._spike(fx, p + d * 15 * (1 - g), d.angle(), 1, ink, 1)


# ---- plant: a vine stretches out, catches them, and ties them into the ring

static func _vine(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, t: float) -> void:
	var d: Dictionary = NovaData.KINDS.plant
	var back: float = maxf(q.t1 + .1, d.tie - .3)
	var f1 := eo(seg(x, q.t0, q.t1))
	var f0 := eio(seg(x, back, back + .42))
	if q.has("lost"): f1 *= 1 - f0
	if f1 < .04 or f0 > .95: return
	var ink := OrbFX.inks("plant")
	var a := 0.0 if q.has("lost") else f0
	var long: float = q.len * maxf(0, f1 - a)
	var n := clampi(int(long / 6), 5, 40)
	var mid := cut(q, a, maxf(a + .03, f1), n)
	var one := []
	var two := []
	var ws := []
	for i in n + 1:
		var way: Vector2 = (mid[mini(n, i + 1)] - mid[maxi(0, i - 1)]).normalized()
		var s: float = (a + (f1 - a) * i / n) * q.len
		var o := sin(s / 8.5 + q.seed) * 4.2 * minf(1, (n - i) * .3)
		var sway := sin(s / 30 + t * 4) * 2.0
		one.append(mid[i] + way.orthogonal() * (o + sway))
		two.append(mid[i] - way.orthogonal() * (o - sway))
		ws.append(1.9 * clampf((1 - float(i) / n) * 5, .15, 1))
	fx.ribbon(one.map(func(p): return p + Vector2(1.6, 2.6)), ws, Color(0, 0, 0, .22))
	for l in [one, two]: fx.ribbon(l, ws.map(func(v): return v + 1.1), NovaFX.OUT)
	fx.ribbon(two, ws, ink[2])
	fx.ribbon(one, ws, ink[1])
	fx.ribbon(one.map(func(p): return p + Vector2(-.5, -.7)), ws.map(func(v): return v * .36), ink[0])
	for i in range(2, n - 1, 3):
		var side := 1.0 if i % 2 else -1.0
		var way: Vector2 = (mid[i + 1] - mid[i - 1]).normalized()
		var p: Vector2 = one[i] if side > 0 else two[i]
		if (i / 3) % 3 == 1: NovaFX._frond(fx, p, way.angle() + 1.5 * side, 13 * minf(1, (n - i) * .2), ink, 1)
		else: fx.ribbon([p, p + way.rotated(1.1 * side) * 6], [1.5, 0.0], ink[2])


# ---- frost: it runs along the ground to them

static func _rime(fx: OrbFX, w: Dictionary, q: Dictionary, x: float) -> void:
	var al := 1 - seg(x, q.t1 + 1.0, q.t1 + 1.45)
	if al <= 0: return
	var ink := ShieldFX.I("ice", ShieldFX.ICE)
	var long: float = q.len
	for i in clampi(int(long / 4), 10, 40):      # (pale ground)
		var u := i / float(clampi(int(long / 4), 10, 40))
		var z := eo(seg(x, lerpf(q.t0, q.t1, u), lerpf(q.t0, q.t1, u) + .12))
		if z > 0: fx.disc(NovaSeeker.at(q, u) + _dir(i * 2.4) * 5, (9 + 6 * _rnd(q.seed + i)) * z, Color(ink[1], .16 * al))
	var n := clampi(int(long / 5), 8, 30)
	var L := []
	for i in n:
		var u := (i + .5) / n
		var h := lerpf(q.t0, q.t1, u)
		var z := eo(seg(x, h, h + .12)) * (1 - ei(seg(x, q.t1 + .8 + .3 * u, q.t1 + 1.2 + .3 * u)))
		if z <= .05: continue
		var d := NovaSeeker.dir(q, u)
		var p := NovaSeeker.at(q, u) + d.orthogonal() * (1 if i % 2 else -1) * (2.5 + 8 * _rnd(q.seed + i * 5))
		var r := (4.5 + 6.5 * _rnd(q.seed + i * 2)) * z
		L.append([p, range(7).map(func(m): return p + _dir(m * TAU / 7 + .5 * _rnd(m + i * 3)) * r * (.7 + .6 * _rnd(m * 2 + i + q.seed))), i])
	for s in L: NovaFX._fill(fx, s[0], s[1].map(func(v): return v + (v - s[0]).normalized() * 1.2), Color(PALE_EDGE, .8 * al))
	for s in L: NovaFX._fill(fx, s[0], s[1], Color(ink[2], al))
	for s in L: NovaFX._fill(fx, s[0], s[1].map(func(v): return v.lerp(s[0], .24)), Color(ink[1], al))
	for s in L: for m in [0, 2, 5]: fx.ribbon([s[0], s[0].lerp(s[1][m], .5) + Vector2(1, -1), s[1][m]], [.8, .6, .2], Color(ink[0] if s[2] % 3 else ink[3], al))


## The pieces of a coffin that go for whoever is beside it, and melt on them.
static func _flies(fx: OrbFX, w: Dictionary, h: Array, x: float) -> void:
	if not is_instance_valid(h[1]): return
	var s: float = (x - h[2]) / NovaData.SEEK.flies
	if s < 0 or s > 2.6: return
	var a: Vector2 = h[0]
	var b: Vector2 = h[1].position
	var ink := OrbFX.inks("frost")
	if s < 1:
		for i in 4:
			var o := a.direction_to(b).orthogonal() * (i - 1.5) * 9
			NovaFX._shard(fx, (a + o).lerp(b + o * .3, eo(s)), a.angle_to_point(b), 19, 4.4, ink, 1)
	else: for i in 8: _dot(fx, b + _dir(i * TAU / 8 + w.seed) * (h[1].r + 9 * (s - 1)), 2.6 * (1 - (s - 1) / 1.6), ink[i % 2])


# ---- steam: a slow wisp goes ahead of the ring and wraps them

## `high`: the puffs round about, over them; the ones in the middle go under, so that they are always seen.
static func _wisp(fx: OrbFX, w: Dictionary, q: Dictionary, x: float, t: float, high: bool) -> void:
	var go := seg(x, q.t0, q.t1)
	var end: float = q.t1 + NovaData.SEEK.stays
	var z := 1 - ei(seg(x, end - .2, end + .38))
	if go <= 0 or z <= .02: return
	var L := []
	var f1 := .45 * eio(go) + .55 * go
	var f0 := .8 * eio(seg(x, q.t0 + .45 * (q.t1 - q.t0), q.t1 + .1))
	if high and not (x > q.t1 + .3):
		for j in 30:
			var u := j / 29.0
			var o := 1.5 + 30 * pow(u, 2.2) * _rnd(j + 4)
			L.append([NovaSeeker.at(q, lerpf(f0, f1, u)) + _dir(j * 2.4 + t * .8) * o, (2.4 + 5.8 * u + 12 * u * _rnd(j + q.seed)) * minf(1, go * 4) * z * (1 - seg(x, q.t1 + .05, q.t1 + .3))])
	var k := eo(seg(x, q.t1 - .25, q.t1 + .35)) * (0.0 if q.has("lost") else 1.0)
	if k > 0:
		var far: float = NovaData.SEEK.cloud
		for j in 24:
			var rr := .22 + .78 * sqrt(_rnd(j + 7))
			if (rr > .62) != high: continue
			var r := (far * rr + 6 * (1 - z)) * k
			L.append([q.q + _dir(j * 2.4 + t * (.5 + .3 * _rnd(j))) * r * Vector2(1.1, .95), (7.0 + 8.5 * pow(_rnd(j + 3), 1.4)) * k * z])
	ShieldFX._puffs(fx, L.filter(func(p): return p[1] > .8), .96, _edge(w))


# ---- light: the beams, each by itself: longer over whoever is far, and swinging if they are all to one side

static func lamps(fx: OrbFX, w: Dictionary, c: Vector2, x: float) -> void:
	var d: Dictionary = NovaData.KINDS.light
	var L: Array = NovaSeeker.far_ones(w)
	var far: float = w.R * d.far * minf(1, .3 + x / d.from * .7)
	var most := 0.0
	for i in 2:
		var b := NovaSeeker.beam(w, x, i)
		if b.y <= .01: continue
		most = maxf(most, b.y)
		for j in 9:      # (the light it leaves behind it as it goes)
			var s0 := x - .014 * j
			var s1 := x - .014 * (j + 1)
			if s1 < d.from + (i * NovaData.SEEK.gap if w.has("swing") else 0.0): break
			var g := NovaSeeker.beam(w, s0, i).x
			var h := NovaSeeker.beam(w, s1, i).x
			if absf(h - g) < .004: continue
			var m := (g + h) / 2
			var to := far * NovaSeeker.stretch(L, m)
			to = minf(Novas.lit(c, _dir(m), to, w.storey), to * .94)
			var k := .36 * (1 - j / 9.0) * b.y
			LateFX._fade(fx, c + _dir(g) * 12, c + _dir(g) * to, c + _dir(h) * to, c + _dir(h) * 12, Color(LateFX.SOFT, k), Color(LateFX.SOFT, k * .25))
		var to := far * NovaSeeker.stretch(L, b.x)
		var cut_ := Novas.lit(c, _dir(b.x), to, w.storey)
		LateFX._beam(fx, c, b.x, to, cut_, 26, b.y)
		if cut_ < to - 8: LateFX._spikes(fx, c + _dir(b.x) * cut_, fposmod(Run.time * 5 + w.seed * .1, 1.0) * .8, 5, 11)
	if most > 0: LateFX._ball(fx, c, 8 * most, most, .3 * sin(x * 30))


# ---- darkness: the night puts out a finger to their feet

const AROUND := 216

static func night(fx: OrbFX, w: Dictionary, t: float, c: Vector2, R: float, a: float) -> void:
	var x: float = w.t
	# its outline: the circle, and a finger to each one, all in one line
	var more := PackedFloat32Array()
	more.resize(AROUND + 1)
	for q in w.tongues:
		var go := eio(seg(x, q.t0, q.t1))
		var back: float = (q.t1 if q.has("lost") else q.t1 + NovaData.SEEK.rises + .55)
		go *= 1 - eio(seg(x, back, back + .35))
		if go <= 0: continue
		if not q.mids.is_empty():
			_crooked(fx, w, q, go, a)
			continue
		var p: Vector2 = q.q
		var wd := lerpf(.17, .33, eo(seg(x, q.t1 - .2, q.t1 + .17)))
		var on := c.angle_to_point(p) + .12 * (1 - go)
		var far := (c.distance_to(p) + _r(q) + 20 - R * .835) * go
		for i in AROUND: more[i] = maxf(more[i], far * exp(-pow(absf(angle_difference(i * TAU / AROUND, on)) / wd, 2.6)))
	more[AROUND] = more[0]
	var out := func(k: float, share: float) -> Array:
		var pts := []
		for i in AROUND + 1: pts.append(c + _dir(i * TAU / AROUND) * (R * k + more[i] * share))
		return pts
	NovaFX._fill(fx, c, out.call(.86, .98), Color(LateFX.INK, .55 * a))
	NovaFX._fill(fx, c, out.call(.72, .8), Color(LateFX.DEEP, .18 * a))
	for z: Array in [[1.0, 5.6, 0.0, LateFX.INK, .18], [.98, 4.3, .01, LateFX.PURPLE, .17]]:      # (the blades of its edge, that go round along it)
		for i in 10:
			var pts := []
			var wide := []
			for j in 21:
				var u := j / 20.0
				var g: float = t * .7 + z[2] + i * TAU / 10 + u * z[0]
				var at := fposmod(g, TAU) / TAU * AROUND
				pts.append(c + _dir(g) * (R * .82 + R * z[4] * u * .9 + lerpf(more[int(at)], more[mini(AROUND, int(at) + 1)], at - int(at))))
				wide.append(z[1] * sin(u * PI))
			fx.ribbon(pts, wide, Color(z[3], a))
	var line: Array = out.call(.835, 1.0)
	fx.ribbon(line, line.map(func(_p): return 1.8), Color(LateFX.PURPLE, a))
	var thin: Array = out.call(.82, .99)
	fx.ribbon(thin, thin.map(func(_p): return .9), Color(LateFX.LIT, .9 * a))
	for i in 14:
		var p := c + _dir(i * 2.4 + w.seed) * R * .78 * sqrt(_rnd(w.seed + i))
		LateFX._star(fx, p, (2.2 + 2.6 * _rnd(i)) * (.6 + .4 * sin(t * 6 + i * 2)), 0, Color(LateFX.TALON, .9 * a))


## Round a corner it can't be one outline with the circle: a strip that leaves its edge.
static func _crooked(fx: OrbFX, w: Dictionary, q: Dictionary, go: float, a: float) -> void:
	var n := 30
	var pts := cut(q, 0, go, n)
	var ws := range(n + 1).map(func(i): return (8.0 + 11 * pow(1 - i / float(n), 3) + 13 * exp(-pow((n - 3 - i) / 3.0, 2)) * seg(go, .8, 1)) * minf(1, (n - i) * .5 + .2))
	fx.ribbon(pts, ws.map(func(v): return v + 2.4), Color(LateFX.PURPLE, a))
	fx.ribbon(pts, ws.map(func(v): return v + .8), Color(LateFX.LIT, .8 * a))
	fx.ribbon(pts, ws, Color(LateFX.INK, a))

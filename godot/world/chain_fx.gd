class_name ChainFX
## Your chains as they are seen (v0.183, docs/cadenas.md), painted with OrbFX as the rest, after the owner's own drawings of them.
## `ground`: under everybody; `top`: over them.

const SQ := 48.0
const FUSE := Color("#4a1408")
const ROCK := ["#d2c7af", "#ab9f88", "#857a67", "#5f5649", "#463f36"]
const CUT := Color("#cdbb97")
const SOIL := Color("#241c14")
const BREEZE := Color("#6d929c")
const HAND := 17.0

static var _swollen := {}      # (whoever steam has made bigger to look at, and by how much)


static func I(n: String, from: Array) -> Array: return ShieldFX.I(n, from)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own
static func _off(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0


## How far on this leg is, and where that is: they bend a little, now one way and now the other.
static func _q(w: Dictionary, l: Dictionary) -> float: return 1.0 if l.at >= 0 else clampf((w.t - l.t0) / l.d, 0, 1)
static func _at(l: Dictionary, q: float) -> Vector2:
	if ChainSeeker.bent(l): return ChainSeeker.at(l, q)
	var v: Vector2 = l.b - l.a
	var from: Vector2 = l.a + (v.normalized() * HAND if l.i == 0 else Vector2.ZERO) * (1 - q)
	return from + v * q + v.orthogonal() * sin(q * PI) * l.bend
static func _line(l: Dictionary, a: float, b: float) -> Array:
	var n := clampi(int(ChainSeeker.far(l) * (b - a) / 7), 3, 60)
	return range(n + 1).map(func(i): return _at(l, lerpf(a, b, float(i) / n)))
## Which way it is going there.
static func _way(l: Dictionary, q := .5) -> Vector2: return _at(l, clampf(q, .03, .97) - .03).direction_to(_at(l, clampf(q, .03, .97) + .03)) if ChainSeeker.bent(l) else l.a.direction_to(l.b)
static func _even(pts: Array, x: float) -> Array:
	var out := []
	out.resize(pts.size())
	out.fill(x)
	return out


static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.LINKS:
		if w.plain: continue
		match w.el:
			"fire": fx.lines(_fuse.bind(fx, w, t))
			"water": fx.lines(_wet.bind(fx, w, t))
			"frost": fx.lines(_rime.bind(fx, w))
			"light": fx.lines(_figure.bind(fx, w))
			"dark": fx.lines(_pools.bind(fx, w, t))
			"steel": if w.s.pulled < 0 and w.s.since >= 0: fx.lines(_links.bind(fx, w, t))
	if not Chains.rocks.is_empty(): fx.lines(_stones.bind(fx))


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.LINKS:
		if w.plain:
			fx.lines(_plain.bind(fx, w))
			continue
		match w.el:
			"fire": fx.lines(_fire.bind(fx, w, t))
			"water": fx.lines(_wave.bind(fx, w, t))
			"earth": fx.lines(_boulders.bind(fx, w))
			"wind": fx.lines(_blade.bind(fx, w, t))
			"lightning": fx.lines(_bolts.bind(fx, w, t))
			"steel":
				if w.s.pulled >= 0 or w.s.since < 0: fx.lines(_links.bind(fx, w, t))
				fx.lines(_barbs.bind(fx, w, t))
			"plant": fx.lines(_ivy.bind(fx, w, t))
			"frost": fx.lines(_kiss.bind(fx, w, t))
			"sand": fx.lines(_grains.bind(fx, w, t))
			"steam": fx.lines(_boil.bind(fx, w, t))
			"light": fx.lines(_threads.bind(fx, w, t))
			"dark": fx.lines(_cord.bind(fx, w, t))
		for m in w.marks: if m.k == "back": fx.lines(_streak.bind(fx, m.p, m.to, (Run.time - m.t) / m.life, OrbFX.inks(w.el)))
	_swell()


## A plain streak: where it struck something that is no creature, and when it comes back to its first.
static func _streak(fx: OrbFX, a: Vector2, b: Vector2, q: float, ink: Array) -> void:
	if q >= 1: return
	var pts := range(9).map(func(i): return a.lerp(b, lerpf(maxf(0, q * 1.6 - .6), minf(1, q * 2.2), i / 8.0)))
	var ws := range(9).map(func(i): return 3.4 * sin(i / 8.0 * PI))
	fx.ribbon(pts, ws.map(func(x): return x + 1.2), OrbFX.DARK)
	fx.ribbon(pts, ws, ink[1])
static func _plain(fx: OrbFX, w: Dictionary) -> void:
	for l in w.legs: _streak(fx, l.a, l.b, (w.t - l.t0) / (l.d + .22), OrbFX.inks(w.el))


# ---- fire

static func _fuse(fx: OrbFX, w: Dictionary, t: float) -> void:
	var boom: float = w.t - w.s.boom if w.s.has("boom") else -1.0
	var fade := 1 - seg(_off(w), .7, 1.2)
	var out = seg(boom, 0, .55) * w.legs.size()
	var ink := I("flame", ShieldFX.FLAME)
	var tick := int(t * 16)
	if boom >= 0:
		# (what the blast leaves on the ground)
		var R: float = w.s.R * .8
		var pts := range(44).map(func(i): return _dir(i * TAU / 44) * R * (.88 + .1 * sin(i * .9 + w.seed) + .07 * sin(i * 2.3) + .1 * _rnd(w.seed + i)) * eo(boom / .2))
		for i in 44: fx._plain([w.s.p, w.s.p + pts[i], w.s.p + pts[(i + 1) % 44]], Color(.07, .04, .03, .5 * fade))
	for k in w.legs.size():
		var l: Dictionary = w.legs[k]
		var q := _q(w, l)
		if q <= .02: continue
		var pts := _line(l, 0, q)
		fx.ribbon(pts, range(pts.size()).map(func(i): return 4.6 + 1.5 * _rnd(l.seed + i)), Color(.07, .04, .03, .62 * fade))
		var lit := clampf(out - k, 0, 1)
		if lit >= q - .02: continue
		pts = _line(l, lit, q)
		var n := pts.size()
		var ws := range(n).map(func(i): return (3.2 + 1.1 * sin(i * 2.1 + t * 19) + .7 * _rnd(tick + i)) * minf(1, minf(i, n - 1 - i) * .5 + .45))
		# (little flames on both sides of it, each at its own time)
		for i in range(1, n - 1):
			var s := 1.0 if i % 2 else -1.0
			var d: Vector2 = pts[i - 1].direction_to(pts[i])
			var h := 9.5 + 5.5 * sin(t * 15 + i * 2.7 + l.seed)
			_tongue(fx, pts[i] + d.orthogonal() * s, d.angle() + PI - s * .55, h * 1.15, 3.0, -s * .5, ink, FUSE)
		fx.ribbon(pts, ws.map(func(x): return x + 1.5), FUSE)
		fx.ribbon(pts, ws, ink[2])
		fx.ribbon(pts, ws.map(func(x): return x * .66), ink[1])
		fx.ribbon(pts, ws.map(func(x): return x * .3), ink[0])


## A flame: from its foot, the way it leans, curved.
static func _tongue(fx: OrbFX, p: Vector2, a: float, L: float, half: float, bend: float, ink: Array, rim: Color) -> void:
	if L < 3: return
	for z: Array in [[rim, 1.0, 1.6], [ink[2], 1.0, 0.0], [ink[1], .68, 0.0], [ink[0], .36, 0.0]]:
		var pts := []
		var ws := []
		for i in 8:
			var u := i / 7.0
			pts.append(p + _dir(a + bend * u) * L * z[1] * u)
			ws.append(half * z[1] * sin(pow(1 - u, .8) * PI * .62 + .15) * (1 - u * u) + z[2] * (1 - u * .7))
		fx.ribbon(pts, ws, z[0])


static func _fire(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("flame", ShieldFX.FLAME)
	var rim := _edge(w, FUSE)
	for l in w.legs:
		var q := _q(w, l)
		if l.at >= 0 or q <= 0: continue
		var p := _at(l, q)
		var tick := int(t * 40)
		for i in 9:
			var a := _rnd(tick * 7 + i) * TAU
			fx.ribbon([p, p + _dir(a) * (7 + 11 * _rnd(tick + i * 5))], [1.5, 0.0], ink[i % 2])
		_dot(fx, p, 6.4, rim)
		_dot(fx, p, 5, ink[1])
		_dot(fx, p, 3, Color.WHITE)
	var boom: float = w.s.get("boom", INF)
	# each one it has struck, alight for a second
	for h in w.on:
		var e: float = w.t - h.get("last", h.t)
		var k: float = minf(e / .12, 1) * (.85 + .15 * h.get("n", 1)) * (1 - seg(e, .7, 1.0))
		if k <= 0 or w.t > boom: continue
		for i in 10: _tongue(fx, h.p + _dir(i * TAU / 10 + h.seed) * (h.r + 1), i * TAU / 10 + h.seed + .5, (10 + 5 * sin(t * 13 + i * 2.3)) * k, 3.6 * k, .8, ink, rim)
	if not w.s.has("boom"): return
	var c: Vector2 = w.s.p
	var z: float = w.t - boom
	if z < 0:
		# the sparks go in
		var g := 1 + z / .3
		for i in 16:
			var u := fposmod(g * 1.5 + _rnd(i), 1.0)
			var a := i * TAU / 16 + _rnd(i * 3) * .5
			var p := c + _dir(a + u * .6) * lerpf(46, 8, u)
			fx.ribbon([p, p + _dir(a + u * .6 + .3) * 9 * (1 - u * .5)], [1.9, 0.0], ink[i % 2])
		_dot(fx, c, (5 + 8 * g) * (.8 + .3 * sin(t * 60)), Color(ink[0], .55 * g))
		return
	var R: float = w.s.R
	var q := z / .5
	if q < 1:
		var open := eo(q)
		var die := 1 - seg(q, .45, 1)
		for i in 17:
			var a := i * TAU / 17 + (_rnd(w.seed + i) - .5) * .25
			var L := (R * (.72 + .28 * _rnd(w.seed * 3 + i))) * open
			var from := L * maxf(.12, seg(q, .15, 1.0) * .82)
			_tongue(fx, c + _dir(a) * from, a, (L - from) * (.4 + .6 * die) + 2, 10 * die * (.8 + .4 * _rnd(i)), .45 * (1 if i % 2 else -1), ink, rim)
		if q < .55:
			_dot(fx, c, R * .5 * open * (1 - q * 1.2) + 1.5, ink[2])
			_dot(fx, c, R * .38 * open * (1 - q * 1.4), ink[1])
		if z < .09:
			_burst(fx, c, R * .8, w.seed)
	if z >= .09: fx.bits(c, z / .75, 14, R * 1.05, 4.6, [ink[0], ink[1], ink[2]], {"seed": w.seed, "ang": 0.0})


## The white of the first instant of a blast: points of all lengths, not a disc.
static func _burst(fx: OrbFX, c: Vector2, R: float, seed: float) -> void:
	_dot(fx, c, R * .42, Color.WHITE)
	for i in 11:
		var d := _dir(i * TAU / 11 + seed)
		var L: float = R * (.6 + .4 * _rnd(seed + i * 3))
		fx.ribbon([c + d * R * .3, c + d * L * .7, c + d * L], [R * .15, R * .08, 0.0], Color.WHITE)


# ---- water

static func _wet(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := I("wave", ShieldFX.WAVE)
	var z: float = w.t - s.over if s.over >= 0 else -1.0
	if s.trail.size() > 2:
		var n: int = s.trail.size()
		var fade := 1 - seg(z, .1, .6)
		fx.ribbon(s.trail.map(func(q): return q[0]), range(n).map(func(i): return 27.0 * pow(float(i) / (n - 1), .6)), Color(ink[3], .42 * fade))
		fx.ribbon(s.trail.map(func(q): return q[0]), range(n).map(func(i): return 17.0 * pow(float(i) / (n - 1), .8)), Color(ink[2], .34 * fade))
		for i in range(0, n, 3):
			var q: Array = s.trail[i]
			_dot(fx, q[0] + _dir(q[1] + PI / 2) * (_rnd(i + int(q[2] * 60)) - .5) * 40 * float(i) / n, 2.4 * float(i) / n * fade, Color(ink[0], .85))
	if z < 0: return
	var dry := 1 - seg(z, .35, 1.15)
	if s.wall:
		var way := _dir(s.a)
		var side := way.orthogonal()
		var L := 77 * eo(z / .5)
		fx.ribbon([s.face - side * L - way * 6, s.face - way * 9, s.face + side * L - way * 6], [0.0, 19.0 * dry, 0.0], Color(ink[3], .4 * dry))
	elif s.go > 1:
		var pts := range(16).map(func(i): return _dir(i * TAU / 16) * 45 * (.78 + .24 * _rnd(w.seed + i)) * eo(z / .3) * (.55 + .45 * dry))
		for k: Array in [[1.0, Color(ink[3], .42 * dry)], [.72, Color(ink[2], .36 * dry)]]:
			for i in 16: fx._plain([s.p, s.p + pts[i] * k[0], s.p + pts[(i + 1) % 16] * k[0]], k[1])
		for i in 9:
			var a = i * 2.4 + w.seed
			_dot(fx, s.p + _dir(a) * (8 + 32 * _rnd(i)), 2.6 * dry * absf(sin(t * 3 + i)), Color(ink[0], .8))


static func _wave(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	if s.go < 1: return
	var ink := I("wave", ShieldFX.WAVE)
	var rim := _edge(w, Color("#12305c"))
	var z: float = w.t - s.over if s.over >= 0 else -1.0
	var way := _dir(s.a)
	if z >= 0 and s.wall:
		# flat against it, and off both ways
		var side := way.orthogonal()
		var L := lerpf(30, 113, eo(z / .6))
		var k := 1 - seg(z, .45, 1.1)
		if k <= 0: return
		for d in [-1, 1]:
			var from: float = L * seg(z, .3, 1.15)
			var pts := range(9).map(func(i): return s.face + side * d * lerpf(from, L, i / 8.0) - way * (5 + 2 * sin(i * 1.7 + t * 14)))
			var ws := range(9).map(func(i): return (11.0 - 5 * eo(z / .3)) * k * sin(PI * (.12 + .8 * i / 8.0)))
			fx.ribbon(pts, ws.map(func(x): return x + 1.6), rim)
			fx.ribbon(pts, ws, ink[2])
			fx.ribbon(pts, ws.map(func(x): return x * .5), ink[1])
			for i in 6: _dot(fx, s.face + side * d * lerpf(from, L, _rnd(i + 3)) - way * (8 + 9 * _rnd(i) * eo(z / .3)), 4.6 * k * (.5 + _rnd(i * 7)), ink[0])
		if z < .3: fx.bits(s.face - way * 8, z / .3, 14, 46, 4.2, [ink[0], ink[1], ink[0]], {"seed": w.seed, "ang": s.a + PI}, 1.5)
		return
	var shut := seg(z, 0, .42) if z >= 0 else 0.0
	var born := minf(1, s.go / 34)
	var R := 37.0 * born
	var c: Vector2 = s.p - way * (R - 9) + way * 9 * eo(shut)
	var thick := 25.0 * (1 - shut) * born
	var arc := func(r: float, half: float, wide: float, wob: float) -> Array:
		var pts := []
		var ws := []
		for i in 17:
			var v := i / 8.0 - 1
			pts.append(c + _dir(s.a + v * half) * (r + wob * sin(v * 9 + t * 11)))
			ws.append(maxf(0, wide * (1 - pow(absf(v), 2.4))))
		return [pts, ws]
	if shut < 1:
		var a: Array = arc.call(R - thick * .5, 1.22, thick * .5, .8)
		fx.ribbon(a[0], a[1].map(func(x): return x + 1.8), rim)
		fx.ribbon(a[0], a[1], ink[3])
		a = arc.call(R - thick * .33, 1.18, thick * .32, 1.5)
		fx.ribbon(a[0], a[1], ink[2])
		a = arc.call(R - thick * .16, 1.14, thick * .15, 1.2)
		fx.ribbon(a[0], a[1], ink[1])
		for i in 3:      # (streaks that run up it)
			var u := fposmod(t * 1.7 + i / 3.0, 1.0)
			var v := (_rnd(i + int(t * 1.7 + i / 3.0) * 5) - .5) * 1.6
			var p := c + _dir(s.a + v) * (R - thick * (1 - u) * .9)
			fx.ribbon([p - _dir(s.a + v) * 6, p + _dir(s.a + v) * 4], [0.0, 1.4], ink[0])
	# the foam, in lumps along its edge, that ends as bubbles
	for j in 2:
		for i in 21:
			var v := i / 10.0 - 1
			var r := (3.5 + 2.4 * _rnd(w.seed + i) + 1.2 * sin(t * 13 + i * 2.1)) * born * (1 - .35 * absf(v))
			var p := c + _dir(s.a + v * 1.22) * (R + 1 + 2.4 * sin(t * 9 + i * 1.3) + 16 * eo(shut) * _rnd(i * 5))
			var k := 1 - seg(z, .2 + .4 * _rnd(i * 3), .45 + .5 * _rnd(i * 3)) if z >= 0 else 1.0
			if j == 0: _dot(fx, p, (r + 1.6) * k if k > .1 else 0.0, rim)
			else: _dot(fx, p, r * k, ink[0] if i % 3 else Color("#c4e6ff"))


# ---- earth

## A lump of rock of any outline: rim, its shaded side, and its lit one.
static func _lump(fx: OrbFX, p: Vector2, r: float, turn: float, sd: int, rim: Color, h := 0.0) -> void:
	if r < 1.5: return
	var ink := I("rock", ROCK)
	var n := 11
	var out := range(n).map(func(i): return _dir(turn + i * TAU / n) * r * (.86 + .22 * _rnd(sd * 7 + i)))
	var q := p - Vector2(h * .35, h)
	_dot(fx, p + Vector2(3, 5) + Vector2(h * .3, h * .4), r * (.95 - h * .006), Color(.05, .04, .02, .28))
	for i in n: fx._plain([q, q + out[i] + out[i].normalized() * 1.8, q + out[(i + 1) % n] + out[(i + 1) % n].normalized() * 1.8], rim)
	for i in n:
		var m: Vector2 = (out[i] + out[(i + 1) % n]).normalized()
		var lit := m.dot(Vector2(-.6, -.8))
		fx._plain([q + Vector2(-.12, -.16) * r, q + out[i], q + out[(i + 1) % n]], ink[1] if lit > .5 else ink[2] if lit > -.3 else ink[3])
	for i in n:
		var m: Vector2 = (out[i] + out[(i + 1) % n]).normalized()
		fx._plain([q + Vector2(-.12, -.16) * r, q + Vector2(-.1, -.14) * r + out[i] * .62, q + Vector2(-.1, -.14) * r + out[(i + 1) % n] * .62], ink[0] if m.dot(Vector2(-.6, -.8)) > .1 else ink[1])
	for i in 3:
		var a := turn + i * 2.3 + sd
		fx.ribbon([q + _dir(a) * r * .15, q + _dir(a + .3) * r * .5, q + _dir(a + .1) * r * .82], [.4, 1.3, .3], Color(ink[4], .85))


## Cracks right across it, black.
static func _cracked(fx: OrbFX, p: Vector2, r: float, a: float, sd: int) -> void:
	for k in 3:
		var d := _dir(a + k * 1.1)
		var o := d.orthogonal()
		fx.ribbon(range(7).map(func(i): return p + d * r * (i / 3.0 - 1) + o * (_rnd(sd + k * 9 + i) - .5) * r * .4), [.6, 1.8, 2.4, 2.8, 2.4, 1.8, .6] if k == 0 else [.2, .8, 1.3, 1.6, 1.3, .8, .2], SOIL)


static func _dust(fx: OrbFX, p: Vector2, r: float, z: float, sd: int) -> void:
	if z < 0 or z > .5: return
	var ink := I("rock", ROCK)
	for i in 10:
		var a := i * TAU / 10 + _rnd(sd + i)
		_dot(fx, p + _dir(a) * (r + 20 * eo(z / .45)), (4.6 + 3 * _rnd(i)) * (1 - z / .5), Color(ink[0], .75))
	fx.bits(p, z / .5, 9, r + 26, 4.6, [ink[0], ink[1], ink[2]], {"seed": sd, "ang": 0.0})


static func _boulders(fx: OrbFX, w: Dictionary) -> void:
	var d := ChainData.KINDS.earth
	var rim := _edge(w, SOIL)
	for l in w.legs:
		var r: float = d.whole if w.s.one else d.r[mini(l.i, 2)]
		if l.has("home"):
			_back(fx, w, l, d.stone if w.s.one else d.r[1], rim)
			continue
		if l.at < 0:
			var q := _q(w, l)
			if w.t < l.t0: continue
			var out: float = minf(1, (w.t - l.t0) / .1)
			_lump(fx, _at(l, q), r * (.7 + .3 * out), (w.t - l.t0) * 9 * (1 if l.seed % 2 else -1), l.seed, rim, 9 * absf(sin(q * PI * maxf(1, roundf(ChainSeeker.far(l) / 80)))))
			continue
		var z: float = w.t - l.at
		var p = _at(l, 1.0) - _way(l, 1.0) * 8
		if z < d.crack:
			_lump(fx, p, r, l.d * 9, l.seed, rim)
			_cracked(fx, p, r, l.seed, l.seed)
		_dust(fx, l.b, r, z, l.seed)
	for c in w.s.crumbs:
		var z: float = w.t - c.t
		if z < 0 or z > .5: continue
		_lump(fx, c.p + c.way * 34 * eo(z / .4), c.r * .8 * (1 - seg(z, .2, .5)), z * 8, c.seed, rim)


## (Seeking) One of its pieces, that bounces off the ground and comes back at him.
static func _back(fx: OrbFX, w: Dictionary, l: Dictionary, r: float, rim: Color) -> void:
	if w.t < l.t0: return
	var q := _q(w, l)
	var mark := _at(l, .5)
	var z: float = w.t - l.t0 - l.d * .5
	if z > 0 and z < 1.4: _dot(fx, mark, r * .7, Color(SOIL, .35 * (1 - seg(z, .8, 1.4))))
	_dust(fx, mark, r * .5, z, l.seed)
	if l.at >= 0:
		_dust(fx, l.b, r * .8, w.t - l.at, l.seed + 3)
		return
	var h := 26 * absf(sin(q * TAU))
	var turn: float = (w.t - l.t0) * 8 * (1 if l.home % 2 else -1) + l.seed
	var p := _at(l, q)
	if w.s.one: _half(fx, p - Vector2(h * .2, h * .5), r * (.8 + .2 * minf(1, q * 4) + h * .004), turn, w.seed + l.home, rim)
	else: _lump(fx, p, r, turn, l.seed, rim, h * .6)


## Half a boulder: `a`: which way its cut face looks.
static func _half(fx: OrbFX, p: Vector2, r: float, a: float, sd: int, rim: Color, k := 1.0, lies := true) -> void:
	if r * k < 2: return
	var ink := I("rock", ROCK)
	r *= k
	var d := _dir(a)
	var o := d.orthogonal()
	var out := []
	var n := 9
	for i in n: out.append(p - d * r * .35 + _dir(a + PI / 2 + PI * i / (n - 1.0)) * r * (.98 + .14 * _rnd(sd * 5 + i)) + d * r * .3)
	var c := p - d * r * .2
	if lies: _dot(fx, p + Vector2(4, 6), r * .98, Color(.05, .04, .02, .3))
	for i in n:
		var j := (i + 1) % n
		fx._plain([c, out[i] + (out[i] - c).normalized() * 2, out[j] + (out[j] - c).normalized() * 2], rim)
	var face := [out[0] + d * r * .22, out[n - 1] + d * r * .22]
	fx._plain([out[0], face[0] + d * 2 + o * 0, face[1] + d * 2, out[n - 1]], rim)
	for i in n - 1:
		var lit: float = ((out[i] + out[i + 1]) / 2 - c).normalized().dot(Vector2(-.6, -.8))
		fx._plain([c, out[i], out[i + 1]], ink[1] if lit > .5 else ink[2] if lit > -.3 else ink[3])
		fx._plain([c, c + (out[i] - c) * .66 - Vector2(1, 1.4), c + (out[i + 1] - c) * .66 - Vector2(1, 1.4)], ink[0] if lit > .2 else ink[1])
	fx._plain([c, out[n - 1], out[0]], ink[2])
	# its flat face, lighter, with its grain
	fx._plain([out[0], face[0], face[1], out[n - 1]], CUT)
	for i in 3: fx.ribbon([face[0].lerp(face[1], .22 + i * .27), out[0].lerp(out[n - 1], .2 + i * .3)], [1.0, .5], Color(ink[3], .7))


static func _stones(fx: OrbFX) -> void:
	var R: float = ChainData.KINDS.earth.stone
	for r in Chains.rocks:
		var z: float = Run.time - r.t
		if z < 0: continue
		var a: float = r.side.angle() + PI      # (their cut faces look at each other)
		if z < r.fall:
			var q: float = z / r.fall
			var p: Vector2 = r.from.lerp(r.p, q) + r.side.normalized() * sin(q * PI) * 26
			var h := 30 * sin(q * PI)
			_dot(fx, p + Vector2(5, 8) + Vector2(h * .4, h * .6), R * .85, Color(.05, .04, .02, .25))
			_half(fx, p - Vector2(h * .2, h * .5), R * (1 + h * .005), a + (1 - q) * 3.4 * (1 if r.j else -1), r.seed + r.j, SOIL, 1.0, false)
			continue
		if r.broke >= 0:
			var b: float = Run.time - r.broke
			if b < .07:
				_half(fx, r.p, R, a, r.seed + r.j, SOIL)
				_cracked(fx, r.p, R, r.seed, r.seed)
			else:
				for i in 3: _lump(fx, r.p + _dir(i * TAU / 3 + r.seed) * (7 + 26 * eo((b - .07) / .35)), 11 * (1 - seg(b, .35, .85)), b * 5 + i, r.seed + i, SOIL)
				_dust(fx, r.p, R * .7, b - .07, r.seed)
			continue
		var end := seg(Run.time - r.till, 0, .55)
		if end < 1:
			_half(fx, r.p, R, a, r.seed + r.j, SOIL, 1 - end * end)
			if end > 0: _cracked(fx, r.p, R * (1 - end), r.seed, r.seed)
		if end > 0: _dust(fx, r.p, R * .5, end * .5, r.seed)
		_dust(fx, r.p, R * .8, z - r.fall, r.seed + r.j)


# ---- wind

static func _blade(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := I("air", ShieldFX.AIR)
	var rim := _edge(w, BREEZE)
	for m in w.marks:
		if not m.k in ["puff", "caught"]: continue
		var q: float = (Run.time - m.t) / m.life
		var c: Vector2 = m.p if m.k == "puff" else Run.P.position
		for i in 4:
			var a = i * TAU / 4 + m.t * 7
			var R: float = m.get("r", 14.0) + 6 + 16 * eo(q)
			var pts := range(10).map(func(j): return c + _dir(a + j * .13 + q) * (R - j * j * .11))
			var ws := range(10).map(func(j): return 2.4 * (1 - q) * sin(PI * (j + .6) / 10.5))
			fx.ribbon(pts, ws.map(func(x): return x + .9), Color(rim, 1 - q))
			fx.ribbon(pts, ws, Color(ink[0], 1 - q))
	var fly = null
	for l in w.legs: if l.at < 0: fly = l
	var p: Vector2
	var k := 1.0
	if fly != null:
		p = _at(fly, _q(w, fly))
		k = minf(1, w.t / .12)
		# the air it has just gone through
		for j in 2:
			var u := _q(w, fly)
			var pts := range(9).map(func(i): return _at(fly, maxf(0, u - .34 * i / 8.0)) + _at(fly, minf(1, u + .05)).direction_to(p).orthogonal() * (9 if j else -9) * (1 - i / 10.0))
			fx.ribbon(pts, range(9).map(func(i): return 1.7 * sin(PI * clampf((i + .3) / 8.6, 0, 1))), Color(ink[1], .75))
	else:
		# (in your palm: caught it goes out again; if not, it winds down there)
		p = Run.P.position + _dir(Run.P.position.angle_to_point(Run.P.aim)) * HAND
		k = 1 - seg(maxf(_off(w), 0), 0, .3) if w.ended >= 0 else 1 - .35 * minf(1, (w.t - s.wait) / .3)
	if k <= .03: return
	var turn := t * 17
	var R := 21.0 * k
	# its body, that you see through
	fx.ribbon(range(13).map(func(i): return p + _dir(turn + 2.6 * i / 12.0) * R * .8), range(13).map(func(i): return R * .24 * sin(PI * i / 12.0)), Color(ink[1], .45))
	for j in 4:
		var pts := []
		var ws := []
		var long := 2.75 - .22 * j
		for i in 13:
			var u := i / 12.0
			var r := R * (1.02 - .15 * j * u - .02 * j)
			if j % 2 == 0 and u > .72: r -= R * (u - .72) * 1.25      # (two of them end in a curl)
			pts.append(p + _dir(turn + long * (1 - u)) * r)
			ws.append(2.7 * k * sin(PI * clampf(.03 + .95 * u, 0, 1)))
		fx.ribbon(pts, ws.map(func(x): return x + 1.0), rim)
		fx.ribbon(pts, ws, ink[0] if j < 2 else ink[1] if j == 2 else ink[2])
	for i in 2:
		fx.ribbon(range(8).map(func(j): return p + _dir(turn * .7 + i * PI + j * .16) * (R + 9)), range(8).map(func(j): return 1.3 * sin(PI * j / 7.0)), Color(ink[1], .5 * k))


# ---- lightning

static func _bolts(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("bolt", ShieldFX.BOLT)
	var rim := _edge(w, Color("#5a3606"))
	var alone: bool = w.s.get("alone", false)
	for l in w.legs:
		if w.t < l.t0: continue
		var z: float = w.t - l.t0
		var last: bool = is_same(l, w.legs[-1])
		var life := .5 if alone or last else .34
		if z > life: continue
		var k := (1 - z / life) * (1.75 if alone or last and w.s.get("self", false) and w.s.left <= 0 else 1.0)
		var a := _at(l, 0)
		var b: Vector2 = l.b
		var tick := int(t * 22) + int(l.seed)
		var way := a.direction_to(b)
		if ChainSeeker.bent(l):
			# (off the ground, and back)
			var spot: Vector2 = l.mids[0] if l.has("mids") else l.b + _dir(l.petal) * l.R
			fx.bolt(a, spot, 4.4 * k, tick + 9, [ink[1], ink[2]], rim, false)
			fx.bolt(a, spot, 2.6 * k, tick + 9, [Color.WHITE, ink[1]], ink[1], false)
			for i in 4: fx.bolt(spot, spot + _dir(i * 1.7 + tick) * (9 + 7 * _rnd(tick + i)), 1.6 * k, tick + i * 7, [ink[0], ink[1]], rim)
			a = spot
			way = a.direction_to(b)
		for i in 3:      # (what forks off it)
			var u := .2 + .25 * i + .1 * _rnd(tick + i)
			var from := a.lerp(b, u)
			fx.bolt(from, from + way.rotated((.7 + .4 * _rnd(tick * 3 + i)) * (1 if i % 2 else -1)) * (20 + 16 * _rnd(i + tick)), 1.7 * k, tick * 5 + i, [ink[0], ink[1]], rim)
		fx.bolt(a, b, 5.0 * k, tick, [ink[1], ink[2]], rim, false)
		fx.bolt(a, b, 3.0 * k, tick, [Color.WHITE, ink[1]], ink[1], false)
		# round whoever has just been struck
		for i in 5 if last else 3:
			var g := i * 2.3 + tick
			fx.bolt(b + _dir(g) * 9, b + _dir(g + 1.0) * (24 + 6 * _rnd(tick + i)), 2.0 * k, tick + i * 11, [ink[0], ink[1]], rim)
		if z < .07: _dot(fx, b, 17, Color(1, 1, 1, .85))


# ---- steel

## Where the chain goes just now: from your hand, through each of them.
static func _through(w: Dictionary, t: float) -> Array:
	var P := Run.P
	var out := [[P.position]]
	var tight: float = 1.0 if w.s.pulled >= 0 and not w.s.get("loose", false) else 0.0
	var at: Vector2 = P.position
	var first: Vector2 = P.position
	for l in w.legs:
		var from: Vector2 = at if not l.side else first
		var h = null
		for x in w.on: if is_same(x.e, l.e): h = x
		var to: Vector2 = h.p if h != null else l.b
		var q := _q(w, l)
		if q <= 0: continue
		if ChainSeeker.bent(l):
			# (pulled tight, its loops close on him, and round a corner it runs straighter)
			var m := maxi(5, int(ChainSeeker.far(l) * q / 11))
			var close := .62 * eo((w.t - w.s.pulled) / .13) if tight > 0 else 0.0
			for i in range(1, m + 1):
				var u := q * i / m
				var v := ChainSeeker.held(l, u, from, to)
				if l.has("petal"): v = v.lerp(to, close)
				out[0].append(v + _dir(i * .8 + t * 4) * 1.6 * (1 - tight) * (0.0 if i == m else 1.0))
			at = to
			continue
		var n := maxi(4, int(from.distance_to(to) * q / 12))
		var o := from.direction_to(to).orthogonal()
		var sway: float = l.bend * from.distance_to(to) * (1 - tight) + (2.0 * sin(t * 47) if tight > 0 and w.t - w.s.pulled < .15 else 0.0)
		var run := range(1, n + 1).map(func(i): return from.lerp(to, q * i / n) + o * sin(PI * q * i / n) * sway + o * 2.2 * sin(i * .9 + t * 3) * (1 - tight) * (0.0 if i == n else 1.0))
		if l.side: out.append([from] + run)
		else:
			out[0].append_array(run)
			at = to
			if l.i == 0: first = to
	# one by itself: it goes round and round it
	if w.on.size() == 1 and (w.s.since >= 0) and w.on[0].get("n", 1) < 2:
		var h: Dictionary = w.on[0]
		var way := P.position.direction_to(h.p)
		var turns := 2.3 * eo((w.t - w.s.since) / .45)
		if w.s.pulled >= 0: turns = 2.3 * (1 - eo((w.t - w.s.pulled) / .28))
		var n := int(turns * 22)
		out[0].pop_back()
		for i in n + 1: out[0].append(h.p + _dir(way.angle() + PI + i / 22.0 * TAU) * lerpf(h.r + 12, h.r + 5, float(i) / maxi(n, 1)))
	return out


static func _links(fx: OrbFX, w: Dictionary, t: float) -> void:
	var back := eo((w.t - w.s.pulled - .05) / .55) if w.s.pulled >= 0 else 0.0
	if back >= .98: return
	fx._flush()
	for run in _through(w, t):
		var keep: int = maxi(2, int(run.size() * (1 - back)))
		NestArt._chain(fx, PackedVector2Array(run.slice(0, keep)), .62)
	fx.draw_set_transform(Vector2.ZERO)


## The hooks it is nailed with, and what flies off as they go in and out.
static func _barbs(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var ink := I("iron", ShieldFX.IRON)
	var rim := _edge(w, Color("#1c2733"))
	for l in w.legs:
		if l.at < 0 and w.t > l.t0: _barb(fx, _at(l, _q(w, l)), _way(l, _q(w, l)).angle(), 1.0, ink, rim)
		elif ChainSeeker.bent(l) and l.at >= 0 and w.s.pulled < 0:
			# (one more for every time it has bitten)
			for h in w.on: if is_same(h.e, l.e):
				var a := _way(l, 1.0).angle()
				_barb(fx, h.p - _dir(a) * 5, a, .85, ink, rim)
				if w.t - l.at < .3: fx.bits(h.p, (w.t - l.at) / .3, 8, 28, 3.2, [ink[0], Color("#ffd98a"), ink[1]], {"seed": l.seed, "ang": a}, 1.2, 2.2, false)
	for i in w.on.size():
		var h: Dictionary = w.on[i]
		var a: float = (w.on[i - 1].p if i > 0 else Run.P.position).angle_to_point(h.p)
		if w.seek and i > 0:
			for l in w.legs: if l.at >= 0 and is_same(l.e, h.e):
				a = _way(l, 1.0).angle()
				break
		var z: float = w.t - h.t
		if z < .3: fx.bits(h.p, z / .3, 9, 30, 3.4, [ink[0], Color("#ffd98a"), ink[1]], {"seed": h.seed, "ang": a}, 1.2, 2.2, false)
		var out: float = w.t - w.s.pulled if w.s.pulled >= 0 else -1.0
		if out < 0: _barb(fx, h.p - _dir(a) * 5, a, .85, ink, rim)
		elif out < .5:
			var k := out / .5
			fx.bits(h.p, k, 12 if not w.s.loose else 5, 46, 4.4, [ink[0], ink[1], Color("#c23b34")], {"seed": h.seed + 7, "ang": a + PI}, .8, 1.8)
			if w.s.loose: continue
			if w.on.size() == 1:
				# (it unwinds, cutting round it)
				for j in 3:
					var g := out / .3 - j * .18
					if g <= 0 or g >= 1: continue
					var from := a + j * 2.1
					fx.ribbon(range(10).map(func(m): return h.p + _dir(from + m * .2 * minf(1, g * 2)) * (h.r + 6 - j * 5)), range(10).map(func(m): return 3.4 * (1 - g) * sin(PI * m / 9.0) + .1), ink[0])
			for j in 2:
				var o := _dir(a + PI / 2 + (j - .5) * .6)
				fx.ribbon([h.p - o * (h.r + 5), h.p, h.p + o * (h.r + 5)], [0.0, 3.4 * (1 - k), 0.0], Color("#7a1620", 1 - k * .5))
				fx.ribbon([h.p - o * (h.r + 3), h.p, h.p + o * (h.r + 3)], [0.0, 2.0 * (1 - k), 0.0], Color("#e2574c"))


static func _barb(fx: OrbFX, p: Vector2, a: float, k: float, ink: Array, rim: Color) -> void:
	var d := _dir(a)
	var o := d.orthogonal()
	var tip := p + d * 13 * k
	for z: Array in [[1.7, rim], [0.0, ink[1]]]:
		fx.ribbon([p - d * 6 * k, p + d * 4 * k], [2.4 * k + z[0], 2.4 * k + z[0]], z[1])
		fx._plain([tip + d * z[0] * 1.6, p + d * 2 * k + o * (5.0 * k + z[0]), p + d * 4 * k, p + d * 2 * k - o * (5.0 * k + z[0])], z[1])
		for s in [-1, 1]: fx.ribbon([p + d * 5 * k + o * s * 3 * k, p + o * s * 8 * k, p - d * 6 * k + o * s * 9.5 * k], [2.2 * k + z[0], 1.7 * k + z[0], z[0] * .4], z[1])
	fx._plain([tip, p + d * 2 * k - o * 4.6 * k, p + d * 4 * k], ink[0])


# ---- plant

static func _stem(fx: OrbFX, pts: Array, k: float, sd: int, ink: Array, rim: Color, al := 1.0, every := 2) -> void:
	var n := pts.size()
	if n < 3: return
	var ws := range(n).map(func(i): return 2.5 * k * minf(1, (n - 1 - i) * .4 + .1))
	fx.ribbon(pts, ws.map(func(x): return x + 1.5), Color(rim, al))
	fx.ribbon(pts, ws, Color(ink[2], al))
	fx.ribbon(pts, ws.map(func(x): return x * .45), Color(ink[1], al))
	for i in range(1, n - 1, every):
		var s := 1.0 if (i / every) % 2 or every > 2 else -1.0
		NovaFX._frond(fx, pts[i], pts[i - 1].angle_to_point(pts[i + 1]) + s * (1.0 + .15 * sin(Run.time * 5 + i)), (8.5 + 3 * _rnd(sd + i)) * k, ink, al)


static func _ivy(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := LanceFX.inks("plant")
	var rim := _edge(w, Color("#142a12"))
	for l in w.legs:
		var q := _q(w, l)
		var late := seg(w.t - l.at, .05, .5) if l.at >= 0 else 0.0
		if l.has("run") and l.at >= 0:
			# (it stays rooted there for as long as it holds him)
			late = 1.0
			for h in w.s.ivy: if is_same(h.e, l.e): late = seg(w.t - h.off, 0, .5) if h.off >= 0 else 0.0
		if q <= 0 or late >= 1: continue
		var pts := _line(l, late, q)
		var o: Vector2 = l.a.direction_to(l.b).orthogonal()
		if ChainSeeker.bent(l):
			o = _way(l).orthogonal()
			var spot := _at(l, .5)
			var root := seg(q, .55, .85) * (1 - late)
			for i in 4: if root > 0: fx.ribbon(range(6).map(func(j): return spot + _dir([.3, 1.9, 3.0, 4.9][i] + l.seed + .3 * sin(j * .8 + i)) * [14, 9, 13, 10][i] * root * j / 5.0), range(6).map(func(j): return 2.2 * (1 - j / 5.5)), ink[3])
		_stem(fx, range(pts.size()).map(func(i): return pts[i] + o * (5 if not ChainSeeker.bent(l) else 2.5) * sin(i * 1.05 + l.seed)), 1.0 if not l.has("run") else .85, l.seed, ink, rim)
	var sap := [Color("#f1ffb8"), Color("#a9e84a")]
	for h in w.s.ivy:
		var z: float = w.t - h.t
		var gone := seg(w.t - h.off, 0, .55) if h.off >= 0 else 0.0
		if gone >= 1: continue
		var k := eo(z / .7) * (1 - gone)
		var use := ink if not h.dead else [Color("#c9a566"), Color("#94683a"), Color("#5f4022"), Color("#3a2614")]
		var R: float = h.r + 8
		var turn: float = h.from.angle_to_point(h.p) + PI + .12 * sin(t * 2.2)
		var n := maxi(3, int(26 * k))
		var pts := range(n).map(func(i): return h.p + _dir(turn + i / 26.0 * TAU * 1.35) * (R - 5.5 * i / 26.0 + .7 * sin(i * .55 + t * 3)))
		_stem(fx, pts, .85, h.seed, use, rim, 1.0, 4)
		for j in h.stems.size():
			var g: float = eo((w.t - h.stems[j][0]) / .6) * (1 - gone)
			var m := maxi(3, int(20 * g))
			_stem(fx, range(m).map(func(i): return h.p + _dir(h.stems[j][1] - (i / 20.0 * TAU * .95) * (1 if j % 2 else -1)) * (R + 4.5 - 11 * j + .8 * sin(i * .6 + t * 3 + j))), .72, h.seed + 5 * j, use, rim, 1.0, 5)
		if h.off < 0 and z > .5:
			# (what it takes from it goes along the stem)
			for i in 5 + 3 * h.stems.size():
				var u := fposmod(t * (.7 + .2 * h.stems.size()) + i / (5.0 + 3 * h.stems.size()), 1.0)
				var p: Vector2 = pts[clampi(int((1 - u) * (n - 1)), 0, n - 1)]
				_dot(fx, p, 3.6 * sin(u * PI) + .8, rim)
				_dot(fx, p, 2.7 * sin(u * PI) + .5, sap[1])
				_dot(fx, p - Vector2(.7, .8), 1.2 * sin(u * PI), sap[0])
		if gone > 0:
			for i in 7:
				var a = i * TAU / 7 + h.seed
				NovaFX._frond(fx, h.p + _dir(a) * (R + 20 * gone) + Vector2(0, 9 * gone), a + gone * 3, 9 * (1 - gone), use, 1.0)


# ---- frost

static func _rime(fx: OrbFX, w: Dictionary) -> void:
	var ink := I("ice", ShieldFX.ICE)
	for l in w.legs:
		var q := _q(w, l)
		if q <= .02: continue
		var fade := 1 - seg(w.t - l.t0, 1.1, 2.0)
		if fade <= 0: continue
		var pts := _line(l, 0, q)
		var wide = 6.0 + 4.0 * l.i
		var n := pts.size()
		for z: Array in [[1.0, Color(ink[2], .5 * fade)], [.62, Color(ink[1], .6 * fade)]]:
			fx.ribbon(pts, range(n).map(func(i): return wide * z[0] * (.6 + .4 * float(i) / n) * (.72 + .5 * _rnd(l.seed + i * 3)) * minf(1, (n - 1 - i) * .5 + .3)), z[1])
		for i in range(1, n, 2):
			var a := _rnd(l.seed + i) * TAU
			fx.ribbon([pts[i] - _dir(a) * wide * 1.3, pts[i] + _dir(a) * wide * 1.3], [.2, 1.2], Color(ink[0], .8 * fade))


static func _snow(fx: OrbFX, p: Vector2, r: float, turn: float, ink: Array, rim: Color) -> void:
	for z: Array in [[1.5, rim], [0.0, ink[1]]]:
		for i in 6:
			var d := _dir(turn + i * PI / 3)
			var o := d.orthogonal()
			fx._plain([p, p + d * r * .55 + o * (r * .17 + z[0]), p + d * (r + z[0] * 1.5), p + d * r * .55 - o * (r * .17 + z[0])], z[1])
			for s in [-1, 1]: fx.ribbon([p + d * r * .5, p + d * r * .82 + o * s * r * .3], [r * .07 + z[0] * .8, z[0] * .4], z[1])
	for i in 6: fx._plain([p, p + _dir(turn + i * PI / 3) * r * .9, p + _dir(turn + i * PI / 3 + .3) * r * .45], ink[0])
	_dot(fx, p, r * .22, ink[0])


static func _kiss(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("ice", ShieldFX.ICE)
	var rim := _edge(w, Color("#2c5a80"))
	for l in w.legs:
		if l.at >= 0 or w.t < l.t0: continue
		var p := _at(l, _q(w, l))
		_snow(fx, p, [10.0, 15.0, 20.0][mini(l.i, 2)], t * 3.4, ink, rim)
		for i in 5:
			var u := fposmod(t * 3 + i * .2, 1.0)
			NovaFX._shard(fx, _at(l, maxf(0, _q(w, l) - u * .3)) + _dir(i * 2.4) * 9 * u, t * 4 + i, 6 * (1 - u), 1.8, ink, 1)
	var ice = w.s.ice
	for h in w.on:
		if ice != null and is_same(ice.h, h): continue
		var z: float = w.t - h.get("last", h.t)
		var k := eo(z / .14) * (1 - seg(z, 1.0, 1.6))
		for i in 5 + 2 * h.i:
			var a: float = i * TAU / (5 + 2 * h.i) + h.seed
			NovaFX._shard(fx, h.p + _dir(a) * (h.r + 5), a, (12 + 5 * _rnd(h.seed + i)) * k, 3.6 * k, ink, 1)
	if ice == null: return
	var h: Dictionary = ice.h
	var z: float = w.t - ice.t
	var off := _off(w)
	if off < 0:
		var left: float = ice.till - w.t
		for i in 11:
			var a: float = i * TAU / 11 + h.seed
			NovaFX._shard(fx, h.p + _dir(a) * (h.r + 8), a, (26 + 9 * _rnd(h.seed + i)) * eo(z / .13 - i % 3 * .1), 6.5, ink, 1)
		NovaFX._coffin(fx, h.p, h.r + 1, eo(z / .15), h.seed, clampf(1 - left / .45, 0, 1), h.seed, [ink[0], ink[1], ink[2]])
	elif off < .6:
		fx.bits(h.p, off / .6, 18, 58, 7, [ink[0], ink[1], ink[2]], {"seed": h.seed, "ang": 0.0}, PI, 1.7)


# ---- sand

static func _grains(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("sand", ShieldFX.SAND)
	var rim := _edge(w, Color("#7d5a2c"))
	for l in w.legs:
		if w.t < l.t0: continue
		var z: float = (w.t - l.t0) / l.d
		if z > 1.7: continue
		var spots := []
		for i in 46:
			var u := z - .55 * i / 46.0 - .04 * _rnd(l.seed + i)
			if u < 0 or u > 1: continue
			var o: Vector2 = _way(l, u).orthogonal()
			spots.append([_at(l, u) + o * (sin(u * 11 - t * 14) * 5 + (_rnd(l.seed * 3 + i) - .5) * (7 + i * .3)), (4.6 * (1 - i / 60.0)) * (.55 + .6 * _rnd(i)), i])
		for q in spots: _dot(fx, q[0], q[1] + 1.3, rim)
		for q in spots: _dot(fx, q[0], q[1], ink[q[2] % 4])
	for h in w.on:
		var z: float = (w.t - h.get("last", h.t)) / .45
		if z >= 1: continue
		for i in 14:
			var a: float = i * TAU / 14 + h.seed
			_dot(fx, h.p + _dir(a + z) * (h.r * .5 + 20 * eo(z)), (6.5 * (1 - z)) * (.6 + .6 * _rnd(i + h.seed)), ink[i % 4])
	for q in w.s.get("pairs", []):
		var m: Dictionary = q[1]
		var gone: float = (Run.time - m.gone) / .5 if m.has("gone") else 0.0
		if gone >= 1: continue
		# (it is always running off it)
		for i in 16:
			var u := fposmod(t * (.9 + .4 * _rnd(i)) + _rnd(i * 5), 1.0)
			var a = i * 2.4 + w.seed
			_dot(fx, m.p + _dir(a) * (7 + 13 * u + 26 * eo(gone) * _rnd(i)) + Vector2(0, 8 * u), 2.5 * (1 - u) * (1 - gone * .6) + .4, ink[i % 3])
		if m.has("gone"): fx.bits(m.p, gone, 18, 40, 4.4, [ink[0], ink[1], ink[2]], {"seed": w.seed, "ang": 0.0}, PI, 1.0, false)


# ---- steam

static func _clouds(fx: OrbFX, L: Array, rim: Color) -> void: ShieldFX._puffs(fx, L, 1.0, rim)


static func _boil(fx: OrbFX, w: Dictionary, t: float) -> void:
	var rim := _edge(w, Color("#7d5f5b"))
	for l in w.legs:
		var z: float = (w.t - l.t0) / l.d
		if z < 0 or z > 1.9: continue
		var L := []
		for i in 14:
			var u := z - i * .065
			if u < 0 or u > 1: continue
			L.append([_at(l, u) + Vector2(sin(i * 2.1 + t * 9), cos(i * 1.7 + t * 7)) * 4, (11.0 - i * .6) * minf(1, .4 + u * 3) * (.8 + .4 * _rnd(l.seed + i))])
		_clouds(fx, L, rim)
	var lasts: float = ChainData.KINDS.steam.lasts
	for h in w.on:
		var b: float = h.get("burst", -2.0)
		if b < 0:
			if not is_instance_valid(h.e) or b == -1.0: continue
			var full := seg(w.t - h.t, .1, lasts)
			var k := eo((w.t - h.t) / .5)
			_swollen[h.e] = 1 + (.2 + .18 * full) * k + .17 * (h.get("n", 1) - 1) * eo((w.t - h.get("last", h.t)) / .35) + .035 * sin(t * (9 + 14 * full)) * k
			# it leaks, more and more
			for j in 3:
				var a: float = h.seed + j * 2.2 + .25 * sin(t * 3 + j)
				var hot := full * .7 + .3
				if fposmod(t * (1.1 + .3 * j) + j * .37, 1.0) > .35 + .6 * full: continue
				var L := []
				for i in 6:
					var u := fposmod(t * 4.2 + i / 6.0, 1.0)
					L.append([h.p + _dir(a + .3 * u) * (h.r * 1.15 + 30 * u * hot) + _dir(a + PI / 2) * 3.5 * sin(i * 2.6 + t * 8) * u, (3.4 + 8.5 * u) * (1 - u * .72) * hot])
				_clouds(fx, L, rim)
			if h.get("pop", -1.0) > w.t and h.has("by"):
				# (the push, on its way to it)
				var q: float = 1 - (h.pop - w.t) / ChainData.KINDS.steam.to_next
				_clouds(fx, range(7).map(func(i): return [h.by.lerp(h.p, clampf(q - i * .045, 0, 1)) + Vector2(sin(i * 2.4), cos(i * 1.9)) * 3, 10.0 - i * 1.1]), rim)
			continue
		var z: float = w.t - b
		var R: float = ChainData.KINDS.steam.blow * (1 + w.mods.area)
		if z < .07:
			_burst(fx, h.p, R * .8, h.seed)
			continue
		if z > .6: continue
		var q := eo(z / .4)
		var k := 1 - seg(z, .18, .6)
		var L := []
		for i in 6:
			var a: float = i * TAU / 6 + h.seed
			for j in 3: L.append([h.p + _dir(a + (j - 1) * .23) * (R * (.3 + .5 * q) - 6 * absf(j - 1)), (13.5 - 3 * absf(j - 1)) * k * (.8 + .4 * _rnd(i * 3 + j))])
		_clouds(fx, L, rim)
		fx.bits(h.p, z / .5, 8, R, 3.4, [Color.WHITE, Color("#f8ebe8"), Color("#ead3ce")], {"seed": h.seed, "ang": 0.0}, PI, 1.6, false)


## Whoever is full of steam looks bigger, and rosier: only to look at.
static func _swell() -> void:
	for e in _swollen.keys():
		if not is_instance_valid(e):
			_swollen.erase(e)
			continue
		var k: float = _swollen[e]
		var on: bool = e.has_meta("boil") and e.hp > 0
		if not on: k = 1.0
		RenderingServer.canvas_item_set_transform(e.get_canvas_item(), Transform2D(e.rotation, Vector2.ONE * k, 0, e.position))
		e.self_modulate = Color(1, 1, 1).lerp(Color("#ffb3a6"), clampf((k - 1) * 2, 0, .8))
		if not on: _swollen.erase(e)


# ---- light

static func _fading(w: Dictionary) -> float: return 1 - seg(_off(w), 0, .35)


static func _figure(fx: OrbFX, w: Dictionary) -> void:
	if w.s.shut < 0: return
	var pts: Array = w.on.map(func(h): return h.p) if not w.s.has("nodes") else w.s.nodes.map(func(n): return ChainSeeker._node(n))
	var c := Vector2.ZERO
	for p in pts: c += p / pts.size()
	var z: float = w.t - w.s.shut
	var k := (.22 + .58 * (1 - seg(z, 0, .35))) * _fading(w)
	if w.s.has("nodes"):
		# (round a corner it may bend inwards)
		var cut := Geometry2D.triangulate_polygon(PackedVector2Array(pts))
		for i in range(0, cut.size(), 3): fx._plain([pts[cut[i]], pts[cut[i + 1]], pts[cut[i + 2]]], Color(LateFX.GOLD if z > .12 else LateFX.PALE, k))
		return
	for i in pts.size(): fx._plain([c, pts[i], pts[(i + 1) % pts.size()]], Color(LateFX.GOLD if z > .12 else LateFX.PALE, k))


static func _threads(fx: OrbFX, w: Dictionary, t: float) -> void:
	var a := _fading(w)
	var rim := _edge(w, LateFX.RIM)
	var flash: float = 1 - seg(w.t - w.s.shut, 0, .4) if w.s.shut >= 0 else 0.0
	var all := Chains.threads(w)
	for l in w.legs:
		if l.at >= 0 or w.t < l.t0: continue
		var from: Vector2 = w.o if l.i == 0 else l.a
		all.append([from, from.lerp(l.b, _q(w, l)), true])
	for n in all.size():
		var p: Vector2 = all[n][0]
		var q: Vector2 = all[n][1]
		var L := p.distance_to(q)
		if L < 4: continue
		var o := p.direction_to(q).orthogonal()
		var pts := range(13).map(func(i): return p.lerp(q, i / 12.0) + o * 1.8 * sin(i * 1.4 + t * 6 + n) * sin(PI * i / 12.0))
		var wide := (1.5 + 2.6 * flash) * a
		fx.ribbon(pts, _even(pts, wide + 4.2 * a), Color(LateFX.GOLD, .3 * a))
		fx.ribbon(pts, _even(pts, wide + 1.4), Color(rim, a))
		fx.ribbon(pts, _even(pts, wide), Color(LateFX.PALE, a))
		for i in range(2, 12, 3): _dot(fx, pts[i], (2.8 + flash) * a, Color(LateFX.WHITE, a))      # (its knots)
		var u := fposmod(t * 1.3 + n * .3, 1.0)
		LateFX._star(fx, p.lerp(q, u), 8 * sin(u * PI) * a, t * 3, Color(LateFX.WHITE, a))
		if all[n].size() > 2:
			_dot(fx, q, 11, Color(LateFX.SOFT, .4))
			LateFX._star(fx, q, 17.5, t * 3 + PI / 4, rim)
			LateFX._star(fx, q, 15, t * 3 + PI / 4, LateFX.GOLD)
			LateFX._star(fx, q, 20, t * 3, rim)
			LateFX._star(fx, q, 17.5, t * 3, LateFX.PALE)
			_dot(fx, q, 4.6, LateFX.WHITE)
	# a ring at every place of it, yours too
	var spots := [[w.o, w.t, 14.0]]
	for h in w.on: spots.append([h.p, w.t - h.t, h.r])
	for n in w.s.get("nodes", []):
		if not n.has("p"): continue
		# (a point of its own, nailed to the ground)
		var g := eo((w.t - n.t) / .2) * a
		if g <= .05: continue
		fx.ring(n.p, 13 * g, 4.2, Color(rim, a))
		fx.ring(n.p, 13 * g, 2.2, Color(LateFX.GOLD, a))
		LateFX._star(fx, n.p, 11.5 * g * (1 + .3 * flash), .4 + t * .6, Color(rim, a))
		LateFX._star(fx, n.p, 9.5 * g * (1 + .3 * flash), .4 + t * .6, Color(LateFX.PALE, a))
	for i in spots.size():
		var k := eo(spots[i][1] / .2) * a
		var R: float = maxf(spots[i][2] + 10, 25) * k
		if R < 3: continue
		for j in 8:
			var d := _dir(t * .8 * (1 if i % 2 else -1) + j * PI / 4)
			LateFX._ray(fx, spots[i][0], d, R + 1.5, R + (13 if j % 2 else 8) * k * (1 + .5 * flash) + 1.5 * sin(t * 7 + j), (2.2 + 1.4 * flash) * k, Color(LateFX.PALE, a), Color(rim, a))
		fx.ring(spots[i][0], R, 4.6, Color(rim, a))
		fx.ring(spots[i][0], R, 2.4, Color(LateFX.GOLD if flash < .5 else LateFX.WHITE, a))
	for m in w.marks: if m.k == "burnt":
		var q: float = (Run.time - m.t) / m.life
		for j in 8: LateFX._ray(fx, m.p, _dir(j * PI / 4 + .2), 6 + 20 * eo(q), 12 + 28 * eo(q), 2.6 * (1 - q), LateFX.PALE, rim)


# ---- darkness

static func _pools(fx: OrbFX, w: Dictionary, t: float) -> void:
	var a := 1 - seg(_off(w), 0, .4)
	for h in w.on:
		var k := eo((w.t - h.t) / .25) * a
		var pts := range(18).map(func(i): return _dir(i * TAU / 18) * (h.r + 6 + 2.2 * sin(i * 2.3 + t * 3 + h.seed) + 1.6 * sin(i * 3.7 - t * 4)) * k)
		for z: Array in [[1.7, LateFX.PURPLE], [0.0, LateFX.INK]]:
			for i in 18: fx._plain([h.p, h.p + pts[i] + pts[i].normalized() * z[0], h.p + pts[(i + 1) % 18] + pts[(i + 1) % 18].normalized() * z[0]], z[1])


static func _cord(fx: OrbFX, w: Dictionary, t: float) -> void:
	var a := 1 - seg(_off(w), 0, .4)
	var rim := _edge(w, LateFX.PURPLE)
	var runs := []
	for l in w.legs:
		if l.at < 0 and w.t > l.t0: runs.append([l.a if l.i > 0 else _at(l, 0), _at(l, _q(w, l)), l.seed, null])
	var last = null
	if w.seek:
		runs = []
		for l in w.legs:
			if w.t <= l.t0: continue
			var from: Vector2 = _at(l, 0)
			var to: Vector2 = l.b
			var on = null
			for h in w.on:
				if is_same(h.e, l.e):
					to = h.p
					on = h
			if l.has("petal"): from = to
			elif l.i > 0:
				for o in w.legs: if o.i == l.i - 1 and not o.side: for h in w.on: if is_same(h.e, o.e): from = h.p
			# (what comes back to the only one there is goes into him; the first one leaves your hand)
			var cut := 0.0
			if l.at >= 0 and (l.has("petal") or l.i == 0): cut = seg(w.t - l.at, .05, .35)
			if cut >= 1: continue
			runs.append([from, to, l.seed, on, l, cut, _q(w, l)])
	for h in w.on if not w.seek else []:
		if last != null: runs.append([(w.on[0] if h.side else last).p, h.p, h.seed, h])
		elif w.t - h.t < .3: runs.append([w.o.lerp(h.p, seg(w.t - h.t, 0, .3)), h.p, h.seed, null])
		if not h.side: last = h
	for q in runs:
		var p: Vector2 = q[0]
		var road: bool = q.size() > 4 and ChainSeeker.bent(q[4])
		var L := p.distance_to(q[1]) if not road else ChainSeeker.far(q[4])
		if L < 4: continue
		var o := p.direction_to(q[1]).orthogonal() if not road else _way(q[4]).orthogonal()
		var n := clampi(int(L / 7), 5, 40)
		var go := func(u: float) -> Vector2:
			if q.size() < 5: return p.lerp(q[1], u)
			return ChainSeeker.held(q[4], lerpf(q[5], q[6], u), p, q[1])
		var pts := range(n + 1).map(func(i): return go.call(float(i) / n) + o * (4.5 * sin(i * .85 + t * 5 + q[2]) + 2 * sin(i * 1.9 - t * 7)) * minf(1, minf(i, n - i) * .4))
		var ws := range(n + 1).map(func(i): return (3.0 + .9 * sin(i * 1.3 + t * 6)) * a)
		fx.ribbon(pts, ws.map(func(x): return x + 1.7 * a), rim)
		fx.ribbon(pts, ws, LateFX.INK)
		fx.ribbon(pts, ws.map(func(x): return x * .35), LateFX.DEEP)
		# what one of them feels goes along it
		for f in w.s.felt:
			var u = (Run.time - f.t) / .3
			if u < 0 or u > 1: continue
			if q[3] != null and is_same(q[3].e, f.e): u = 1 - u
			var i := clampi(int(u * n), 1, n - 1)
			fx.ribbon(pts.slice(maxi(0, i - 3), mini(n + 1, i + 4)), range(mini(n + 1, i + 4) - maxi(0, i - 3)).map(func(j): return 5.5 * sin(PI * (j + .5) / 7.0)), LateFX.LIT)
			_dot(fx, pts[i], 4, Color.WHITE)
	# two hands on each of them
	for h in w.on:
		var k := eo((w.t - h.t - .05) / .2) * a
		if k <= .05: continue
		var from: float = (w.o - h.p).angle() + .6
		for s in 2: _hand(fx, h.p, from + s * 2.7 + .06 * sin(t * 3 + s), h.r, k, rim)
		for f in w.s.felt:
			var z: float = (Run.time - f.t - (0.0 if is_same(f.e, h.e) else .2)) / .3
			if z > 0 and z < 1: fx.ring(h.p, h.r + 6 + 12 * z, 3.4 * (1 - z), LateFX.LIT)


## A hand of shadow that comes up at its side and holds on to it.
static func _hand(fx: OrbFX, c: Vector2, a: float, r: float, k: float, rim: Color) -> void:
	var d := _dir(a)
	var o := d.orthogonal()
	var wrist := c + d * (r + 14)
	var palm := c + d * (r + 14 - 6 * k)
	var parts := [[[wrist + d * 5, wrist, palm], [2.2, 3.0, 4.2]]]
	for i in 4:
		var s := (i - 1.5) * 3.4
		parts.append([[palm + o * s * .8, palm + o * s * 1.4 - d * 4.5 * k, palm + o * s * 1.15 - d * 9.5 * k], [1.8, 1.5, 0.0]])
	for z: Array in [[1.6, rim], [0.0, LateFX.INK]]:
		for q in parts: fx.ribbon(q[0], q[1].map(func(x): return (x + (z[0] if x > 0 else z[0] * .4)) * minf(1, k * 1.3)), z[1])

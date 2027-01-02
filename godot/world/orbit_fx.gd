class_name OrbitFX
## Your orbits as they are seen (v0.186), painted with OrbFX as the rest, after the owner's own drawings of them. What is on the ground stays where it was left; what
## goes round is never still while it does; and each goes out in its own way when you let go. ground: under the creatures; top: over them.

const SQ := 48.0
const FLAME := ["#fff2c0", "#ffb347", "#f0662a", "#b3301a", "#4a1408"]
const WAVE := ["#eaf8ff", "#8fccff", "#3f96ea", "#1f57ac", "#12305c"]
const ROCK := ["#d2c7af", "#ab9f88", "#857a67", "#5f5649", "#463f36", "#1f1812"]
const AIR := ["#ffffff", "#dfe9ed", "#b9cbd3", "#5b828e"]
const BOLT := ["#fffbd6", "#ffe14a", "#e8a21c", "#5a3606"]
const IRON := ["#f6fbff", "#c3d2df", "#8096ac", "#4f6074", "#1c2733"]
const GOLD := ["#ffe9a8", "#f1bf4b", "#b17a22", "#5a3a10"]
const GREEN := ["#c9ea7a", "#7fbf45", "#4c8a34", "#2c5a2a", "#142a12"]
const PETAL := ["#fff0f4", "#f9b3c6", "#e87499", "#a63f66", "#3a1526"]
const FRUIT := ["#ffb3a0", "#e8432f", "#a81f22", "#4a0d10"]
const SNOW := ["#ffffff", "#e6f3fc", "#bcdcf0", "#86b4d6", "#356c9e"]
const SAND := ["#fbe9bd", "#e6ca8f", "#cfa968", "#a57f45", "#5d4423"]
const LIGHT := ["#ffffff", "#fff3c4", "#ffe08a", "#e9b650", "#7a5410"]
const DARK := ["#0b0712", "#2a1746", "#6d3fb8", "#b78bff"]

static var _solid := []      # (the rock's three shapes: [corners, faces])
static var _specks := []


static func I(n: String, from: Array) -> Array: return ShieldFX.I("orbit_" + n, from)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, x)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func _off(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0
## 0 while you hold it, then up to 1 over the time it takes to go.
static func _gone(w: Dictionary) -> float: return seg(_off(w), 0, OrbitData.KINDS[w.el].after)
static func _born(w: Dictionary, secs := .35) -> float: return eo(w.t / secs)
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own


static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.ORBITS:
		if not Effects._on_view({"storey": w.storey, "x": w.o.x, "y": w.o.y}): continue
		for g in Orbits.rings(w):
			match w.el:
				"water": fx.lines(_river.bind(fx, w, g, t))
				"steel": if w.ended < 0: fx.lines(_path.bind(fx, w, g))
		match w.el:
			"fire": if w.seek: fx.lines(OrbitSeekFX.scorched.bind(fx, w))
			"earth": fx.lines(_furrow.bind(fx, w))
			"wind": fx.lines(_wake.bind(fx, w))
			"steel": if w.ended >= 0: fx.lines((OrbitSeekFX.leaning if w.seek else _stuck).bind(fx, w))
			"frost":
				fx.lines(_tracks.bind(fx, w))
				if w.seek: fx.lines(OrbitSeekFX.lanes.bind(fx, w))
			"sand":
				for q in OrbitSeekFX.dials(w): fx.lines(_hourglass.bind(fx, w, q, t))
				if w.seek: fx.lines(OrbitSeekFX.strait.bind(fx, w, t))
			"light": fx.lines(_glow.bind(fx, w))
			"dark": fx.lines(_cord.bind(fx, w, t))
	for f in Orbits.fruits:
		if Effects._on_view({"storey": f.storey, "x": f.p.x, "y": f.p.y}): fx.lines(_fruit.bind(fx, f, t))


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.ORBITS:
		if not Effects._on_view({"storey": w.storey, "x": w.o.x, "y": w.o.y}): continue
		for g in Orbits.rings(w):
			match w.el:
				"fire": fx.lines(_wisps.bind(fx, w, g, t) if not w.seek or g[0] > 1 else OrbitSeekFX.flames.bind(fx, w, t))
				"water": fx.lines(_crests.bind(fx, w, g, t))
				"wind": fx.lines(_gusts.bind(fx, w, g, t))
				"steel": if w.ended < 0: fx.lines(_swords.bind(fx, w, g, t))
				"plant": fx.lines(_crown.bind(fx, w, g, t))
				"light": fx.lines(_branches.bind(fx, w, g, t))
		match w.el:
			"wind": if w.seek: fx.lines(OrbitSeekFX.gusts.bind(fx, w))
			"earth":
				if w.seek: fx.lines(OrbitSeekFX.rush.bind(fx, w))
				fx.lines(_boulders.bind(fx, w))
			"lightning": fx.lines(_swarm.bind(fx, w, t))
			"steel": if w.ended >= 0: fx.lines(_flight.bind(fx, w))
			"frost":
				fx.lines(_balls.bind(fx, w))
				if w.seek: fx.lines(OrbitSeekFX.rolling.bind(fx, w))
			"plant": if w.seek: fx.lines(OrbitSeekFX.stem.bind(fx, w, t))
			"sand": for q in OrbitSeekFX.dials(w): fx.lines(_rim.bind(fx, w, q, t))
			"steam": fx.lines(_arms.bind(fx, w))
			"dark": fx.lines(_shades.bind(fx, w, t))
		for m in w.marks: fx.lines(_mark.bind(fx, w, m))
	if Run.time - Orbits.healed < .75: fx.lines(_crosses.bind(fx, Run.P.position, (Run.time - Orbits.healed) / .75))


# ---- the tools

## A piece of a ring round it, of any radius: [points].
static func _arc(c: Vector2, r: Callable, from: float, long: float, n: int) -> Array: return range(n).map(func(i): return c + _dir(from + long * i / (n - 1.0)) * r.call(i / (n - 1.0)))


## An oval, along `a`.
static func _oval(fx: OrbFX, p: Vector2, a: float, l: float, half: float, c: Color) -> void:
	if l < .5 or half < .3: return
	var d := _dir(a) * l
	fx.ribbon([p - d, p - d * .8, p - d * .35, p + d * .35, p + d * .8, p + d], [0.0, half * .6, half * .94, half * .94, half * .6, 0.0], c)


static func _spiky(fx: OrbFX, p: Vector2, r: float, n: int, sd: int, turn: float, in_: float, c: Color, more := 0.0) -> void:
	for i in n:
		var a := turn + i * TAU / n + .5 * _rnd(sd + i)
		var L := r * (.62 + .5 * pow(_rnd(sd * 3 + i), 1.6)) + more * 1.6
		fx._plain([p, p + _dir(a - PI / n) * (r * in_ + more), p + _dir(a) * L, p + _dir(a + PI / n) * (r * in_ + more)], c)


static func _crosses(fx: OrbFX, o: Vector2, e: float) -> void:
	for i in 4:
		var q := seg(e, i * .09, .7 + i * .09)
		if q <= 0 or q >= 1: continue
		var p := o + Vector2((i - 1.5) * 13 + 3 * sin(q * 5 + i), -6 - 26 * eo(q) + (i % 2) * 9)
		var k := 5.0 * minf(1, lens(q) * 1.6)
		for z: Array in [[1.3, Color(GREEN[4])], [0.0, Color(GREEN[0])]]:
			var s: float = k + z[0]
			var m: float = k * .36 + z[0]
			fx._plain([p + Vector2(-s, -m), p + Vector2(s, -m), p + Vector2(s, m), p + Vector2(-s, m)], z[1])
			fx._plain([p + Vector2(-m, -s), p + Vector2(m, -s), p + Vector2(m, s), p + Vector2(-m, s)], z[1])


## Where it has just struck somebody.
static func _mark(fx: OrbFX, w: Dictionary, m: Dictionary) -> void:
	var e: float = clampf((Run.time - m.t) / m.life, 0, 1)
	var f := {"seed": m.seed % 50, "ang": 0.0}
	var k := 1 - e
	match w.el:
		"fire":
			_spiky(fx, m.p, 21 * eo(e * 2) * k + 5 * k, 8, m.seed, m.seed, .34, Color(FLAME[4]), 1.4 * k)
			_spiky(fx, m.p, 21 * eo(e * 2) * k + 5 * k, 8, m.seed, m.seed, .34, Color(FLAME[1]))
			_spiky(fx, m.p, 13 * eo(e * 2) * k + 3 * k, 8, m.seed, m.seed, .4, Color(FLAME[0]))
			fx.bits(m.p, e, 6, 26, 2.4, [Color(FLAME[0]), Color(FLAME[1]), Color(FLAME[2])], f, PI, 1.0, false)
		"water":
			for i in 9:
				var p: Vector2 = m.p + _dir(i * 2.4 + m.seed) * (m.r + 16 * eo(e) * (.5 + _rnd(m.seed + i)))
				_dot(fx, p, 3.6 * k + 1.3 * minf(1, k * 2), Color(WAVE[3]))
				_dot(fx, p, 3.6 * k, Color(WAVE[i % 2]))
		"earth":
			fx.bits(m.p, e, 9, 38, 5.6, I("rock", ROCK), f)
			for i in 6: _dot(fx, m.p + _dir(i * 1.05 + m.seed) * 24 * eo(e), 6 * k, Color(ROCK[0], .5 * k))
		"wind":
			for i in 3: LateFX._arcs(fx, m.p, (m.r + 6 + i * 5) * (.8 + .5 * eo(e)), 1, 1.7, 1.8 * k, m.seed + i * 2.1 + e * 5, Color(1, 1, 1, .9 * k))
		"lightning":
			_dot(fx, m.p, m.r * 1.35, Color(BOLT[0], .42 * k))
			for i in 4:
				var a: float = i * TAU / 4 + _rnd(int(Run.time * 24) + i) * 1.4
				fx.bolt(m.p + _dir(a) * m.r * .7, m.p + _dir(a + .3) * (m.r + 12), 1.4 * k, int(Run.time * 24) + i, I("bolt", BOLT), Color(BOLT[3]))
		"steel":
			for z: Array in [[1.5, Color(IRON[4])], [0.0, Color.WHITE]]: _spiky(fx, m.p, 17 * lens(.3 + e * .7), 6, m.seed, m.seed, .2, z[1], z[0] * k)
			fx.bits(m.p, e, 6, 30, 2.2, [Color(IRON[0]), Color(GOLD[1]), Color(IRON[1])], f, PI, 2.6, false)
		"plant":
			for i in 6:
				var q: Vector2 = m.p + _dir(i * 1.05 + m.seed) * (6 + 22 * eo(e) * (.6 + .5 * _rnd(m.seed + i)))
				_oval(fx, q, i + e * 4, 4.2 * k + 1.1, 2.6 * k + 1.1, Color(PETAL[3]))
				_oval(fx, q, i + e * 4, 4.2 * k, 2.6 * k, Color(PETAL[1 + i % 2]))
		"frost":
			var L := []
			for i in 18: L.append([m.p + _dir(i * 2.4 + m.seed) * (m.r * .3 + (m.r + 26) * eo(e) * pow(_rnd(m.seed + i * 3), .8)), (1.6 + m.r * .28 * pow(_rnd(m.seed + i), 2)) * (1 - e * e)])
			for q in L: _dot(fx, q[0], q[1] + 1.5, Color(SNOW[4]))
			for i in L.size(): _dot(fx, L[i][0], L[i][1], Color(SNOW[1 + i % 2]))
			for q in L: _dot(fx, q[0] - Vector2(.25, .3) * q[1], q[1] * .6, Color.WHITE)
			if m.full: fx.ring(m.p, 14 + 34 * eo(e), 3 * k, Color(SNOW[2], k))
		"light":
			for i in 8: LateFX._ray(fx, m.p, _dir(i * TAU / 8 + m.seed), 3 + 6 * e, (13 if i % 2 else 20) * eo(e * 2), 2.4 * k, Color(LIGHT[0 if i % 2 else 2]), Color(LIGHT[4]))
			_dot(fx, m.p, 6 * k + 1.2, Color(LIGHT[4]))
			_dot(fx, m.p, 6 * k, Color.WHITE)
		"dark":
			fx.ring(m.p, 10 + 24 * eo(e), 2.5 * k, Color(DARK[3], k))


# ---- fire: will-o'-the-wisps, one behind another

const HEAD := [0.0, .1, .35, .7, 1.0]

## One drop of flame lying along the ring: round in front, drawn out behind. `R` its ring, `h` where its middle is, `s` which way it goes, `long` its tail (in radians).
static func _drop(fx: OrbFX, o: Vector2, R: float, h: float, s: int, r: float, long: float, sway: float, off: float, c: Color, more: float) -> void:
	var pts := []
	var ws := []
	for x: float in HEAD:
		pts.append(o + _dir(s * (h + (r * (1 - x) + more) / R)) * (R + off * x * .4))
		ws.append(r * sqrt(maxf(0, 1 - (1 - x) * (1 - x))) + more * minf(1, x * 4 + .2))
	for i in 7:
		var v := (i + 1) / 7.0
		pts.append(o + _dir(s * (h - long * v)) * (R + off * (.4 + .9 * v) + sway * v * sin(v * 4.4 - Run.time * 13 + h)))
		ws.append((r + more) * pow(maxf(0, 1 - pow(v, 1.25)), 1.1))
	fx.ribbon(pts, ws, c)


static func _wisps(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var ink := I("flame", FLAME)
	var all: Array = w.s.balls
	var n := all.size()
	var k0 := Orbits.big(w)
	var R: float = w.R * g[0] * _born(w)
	if R < 6: return
	var L := []
	for i in n:
		var b: Dictionary = all[i]
		var off: float = b.get("off2", b.off)
		var gap: float = fposmod(off - all[i - 1].get("off2", all[i - 1].off), TAU) if n > 1 else TAU
		var k: float = eo((w.t - b.t + .12) / .3) if b.gone < 0 else 1 - eo((w.t - b.gone) / .28)
		if w.ended >= 0: k *= 1 - eio(seg(_off(w), .03 * (i * 3 % 8), .03 * (i * 3 % 8) + .2))
		L.append([w.a + off, minf(.68, gap * .74) * k * (.9 + .12 * sin(t * 14 + i * 1.9)), 10.2 * k * k0, i])
	for q in L: _dot(fx, w.o + _dir(g[1] * q[0]) * R + Vector2(4, 7), q[2] * .9, Color(.05, .03, .02, .26))
	for z: Array in [[1.0, 1.0, 1.9, _edge(w, ink[4])], [1.0, 1.0, 0.0, ink[3]], [.78, .8, 0.0, ink[2]], [.55, .58, 0.0, ink[1]], [.32, .34, 0.0, ink[0]]]:
		for q in L:
			if q[2] < 1.2: continue
			# (two loose tongues beside the drop)
			if z[0] > .5 and q[1] > .12:
				_drop(fx, w.o, R, q[0] - .02, g[1], q[2] * z[0] * .62, q[1] * z[1] * .86, 4.0, 4.4, z[3], z[2])
				_drop(fx, w.o, R, q[0] - .04, g[1], q[2] * z[0] * .6, q[1] * z[1] * .68, 4.0, -4.6, z[3], z[2])
			_drop(fx, w.o, R, q[0], g[1], q[2] * z[0], q[1] * z[1], 3.4, 0.0, z[3], z[2])
	for q in L:
		for j in 3:
			var v := fposmod(t * 1.7 + _rnd(q[3] * 5 + j), 1.0)
			_dot(fx, w.o + _dir(g[1] * (q[0] - .35 - v * .6)) * (R + (j - 1) * 6 + (_rnd(q[3] + j * 3) - .4) * 22 * v), 1.9 * (1 - v) * q[2] / 10, ink[1])
	if w.ended >= 0:
		for i in n:
			var e := seg(_off(w), .12 + .02 * (i % 4), .4)
			if e > 0 and e < 1: for j in 3: _dot(fx, w.o + _dir(g[1] * (L[i][0] - .1 * j)) * R + _dir(j * 1.7 + i) * (4 + 9 * e), 3 + 5 * e, Color(.3, .26, .22, .4 * (1 - e)))


# ---- water: a river that closes on itself, and three waves that go round with the tide

static func _bed(w: Dictionary, u: float, ph := 0.0) -> float:
	var e := eio(_gone(w))
	var dry := 1 - e
	if w.seek and w.ended >= 0:      # (it breaks into uneven stretches, that end as puddles)
		var q := .5 + .3 * sin(u * 3 + 1) + .2 * sin(u * 5 + 2.6)
		var v := 1 - eio(seg(_gone(w), .05 + .42 * q, .42 + .55 * q))
		dry = 0.0 if v <= .16 else pow((v - .16) / .84, .36)
	return 23.0 * Orbits.big(w) * lerpf(.1, 1, eio(w.t / .5)) * dry * (1 + .1 * lens(e * 2) * sin(u * 2 + 1)) * (1 + .06 * sin(u * 7 - w.a * 2 + ph) + .035 * sin(u * 13 + w.t * 3 + ph))


## The bend it has made toward somebody, if any (OrbitSeeker); and how much narrower it is out there.
static func _bend(w: Dictionary, g: Array) -> Dictionary:
	if not w.seek or g[0] > 1 or not w.s.has("bend"): return {}
	var q: Dictionary = w.s.bend
	var k: float = q.k
	q.k = q.get("shown", 0.0)
	var W := OrbitSeeker.river(w)
	q.k = k
	return W
static func _thin(w: Dictionary, W: Dictionary, p: Vector2) -> float: return 1.0 if W.is_empty() else lerpf(1, .72, seg(p.distance_to(w.o), w.R + 5, w.R + SQ))


static func _river(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var ink := I("wave", WAVE)
	var e := _gone(w)
	var R: float = w.R * g[0]
	var s: int = g[1]
	var on := _born(w) * (1 - e)
	var W := _bend(w, g)
	if g[0] == 1.0:
		_dot(fx, w.o, R + 7, Color(.14, .25, .35, .2 * on))
		_dot(fx, w.o, R + 3, Color(ink[2], .13 * on))
	# (puddles, as it thins out)
	if e > .2 and not w.seek:
		for i in 9:
			var r: float = (5 + 6 * _rnd(i + 6)) * lens(seg(e, .15 + .15 * _rnd(i), 1))
			var p: Vector2 = w.o + _dir(i * TAU / 9 + .5 * _rnd(i + 3)) * (R + 24 * (_rnd(i + 11) - .5))
			_dot(fx, p, r + 1.5, Color(ink[3], .7))
			_dot(fx, p, r, Color(ink[2], .85))
	var n := 72 if W.is_empty() else 100
	for z: Array in [[_edge(w, ink[4]), 1.0, 2.0, 0.0, 0.0], [ink[3], 1.0, 0.0, 0.0, 0.0], [ink[2], .86, 0.0, .6, 0.0], [Color("#57a9f0"), .42, 0.0, 2.0, 1.5]]:
		var pts := []
		var ws := []
		for i in n + 1:
			var u := i * TAU / n
			pts.append(w.o + _dir(s * u) * (R + z[4]) if W.is_empty() else OrbitSeeker.bank(w, W, u, 0, z[4]))
			ws.append(maxf(0, _bed(w, u, z[3]) * z[1] + z[2]) * _thin(w, W, pts[-1]) if _bed(w, u) > .7 else 0.0)
		fx.ribbon(pts, ws, z[0])
	if w.ended >= 0 and (w.seek and _gone(w) > .1 or _bed(w, 0) < 6) or _bed(w, 0) < 6: return
	# threads of current, quicker in the middle than by the banks
	for i in 18:
		var d := (_rnd(i * 3 + 1) - .5) * .78
		var a: float = _rnd(i * 7) * TAU + w.a * (1.15 - absf(d) * .8)
		var pts := _arc(w.o, func(u): return R + (d + .025 * sin(u * 6 + t * 4 + i)) * 2 * _bed(w, 0), s * a, -s * (.22 + .38 * _rnd(i + 5)), 8)
		if not W.is_empty():
			var far: float = .22 + .38 * _rnd(i + 5)
			pts = range(8).map(func(j): return OrbitSeeker.bank(w, W, a, -R * far * j / 7.0, (d + .025 * sin(j * .8 + t * 4 + i)) * 2 * _bed(w, 0) * .75))
		fx.ribbon(pts, range(8).map(func(j): return (.7 + 1.0 * _rnd(i + 2)) * lens(j / 7.0)), ink[1] if i % 3 else ink[3] if i % 2 else ink[0])
	# foam along both banks, in lumps that travel
	for z: Array in [[1.3, Color("#2f6fb5")], [0.0, ink[0]]]:
		for i in 60:
			if _rnd((i >> 3) * 5 + 2) < .4: continue
			var a: float = (i - (i % 8) * .45) * TAU / 60 + w.a * .62
			var b := _bed(w, a) * (1 if i % 2 else -1)
			_dot(fx, w.o + _dir(s * a) * (R + b * .97) if W.is_empty() else OrbitSeeker.bank(w, W, a, 0, b * .97 * _thin(w, W, OrbitSeeker.bank(w, W, a))), 1.0 + 2.5 * pow(_rnd(i + 9), 1.6) + z[0], z[1])


static func _crests(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var ink := I("wave", WAVE)
	var k := eo(w.t / .3) * (1 - eio(seg(_gone(w), 0, .7)))
	if k < (.3 if w.ended >= 0 else .05): return
	var R: float = w.R * g[0]
	var s: int = g[1]
	var H := _bed(w, 0) * 1.04
	var W := _bend(w, g)
	for j in 3:
		var hd: float = w.a + j * TAU / 3
		# (the lip is bowed forward; its back climbs behind it, from bank to bank)
		var thin: float = 1.0 if W.is_empty() else _thin(w, W, OrbitSeeker.bank(w, W, hd))
		var at := func(y: float, d: float) -> Vector2: return OrbitSeeker.bank(w, W, hd, -(d + .34 * y * y - .05 * sin(y * 5 + t * 6 + j)) * R * thin, H * y * thin * (.35 + .65 * k)) if not W.is_empty() else w.o + _dir(s * (hd - d - .34 * y * y + .05 * sin(y * 5 + t * 6 + j))) * (R + H * y * (.35 + .65 * k))
		var N := 22
		for i in 15:
			var y := -1 + 2 * (i + .5) / 15
			_dot(fx, at.call(y, -.05 * _rnd(i + j * 7)), (3.0 + 3.2 * _rnd(i * 3 + j)) * (1 - .45 * y * y) * (.3 + .7 * k) + 1.4, _edge(w, Color("#2a66ad")))
		for z: Array in [[1.25, 0, Color(ink[1], .6)], [.75, 1, ink[1]], [.3, 2, Color("#c4e6ff")]]:
			var a := []
			var b := []
			for i in N + 1:
				var y := -1 + 2.0 * i / N
				var x: float = (y + 1) * 3.2 + z[1] * .4 + j * .37
				var tongue: float = (.1 + (.22 + .4 * _rnd(int(x) * 5 + j + z[1] * 9)) * pow(1 - absf(2 * fposmod(x, 1.0) - 1), 1.3) * z[0]) * pow(1 - y * y, .4) * k
				a.append(at.call(y, -.01))
				b.append(at.call(y, tongue))
			ShieldFX._strip(fx, a, b, z[2])
		for i in 16:
			var y := -1 + 2 * (i + .5) / 16
			var q := fposmod(t * 2.4 + _rnd(i + j * 5), 1.0)
			_dot(fx, at.call(y, -.03 + .16 * q), (1.8 + 2.7 * _rnd(i * 5 + j)) * (1 - .45 * y * y) * (1 - .75 * q) * (.3 + .7 * k), ink[0])


# ---- earth: one boulder, huge and slow

## A ball of twenty faces, each cut in four, knocked out of shape in three ways.
static func _shape(i: int) -> Array:
	if _solid.is_empty():
		var f := (1 + sqrt(5.0)) / 2
		var V := []
		for a in [-1, 1]: for b in [-f, f]: V.append_array([Vector3(a, b, 0).normalized(), Vector3(0, a, b).normalized(), Vector3(b, 0, a).normalized()])
		var F := []
		for a in 12: for b in range(a + 1, 12): for c in range(b + 1, 12):
			if V[a].distance_to(V[b]) < 1.1 and V[b].distance_to(V[c]) < 1.1 and V[a].distance_to(V[c]) < 1.1: F.append([a, b, c] if (V[b] - V[a]).cross(V[c] - V[a]).dot(V[a]) > 0 else [a, c, b])
		var mid := {}
		var G := []
		for q in F:
			var m := []
			for e in 3:
				var x: int = mini(q[e], q[(e + 1) % 3])
				var y: int = maxi(q[e], q[(e + 1) % 3])
				if not mid.has([x, y]):
					mid[[x, y]] = V.size()
					V.append((V[x] + V[y]).normalized())
				m.append(mid[[x, y]])
			G.append_array([[q[0], m[0], m[2]], [q[1], m[1], m[0]], [q[2], m[2], m[1]], m])
		var big := [Vector3(1.1, .95, .92), Vector3(.86, 1.16, .88), Vector3(1.03, 1.0, 1.0)]
		for s in 3: _solid.append([range(V.size()).map(func(n): return V[n] * big[s] * (.86 + (.2 if s < 2 else .3) * _rnd(n * 7 + s * 31))), G])
	return _solid[i]


static func _rock(fx: OrbFX, p: Vector2, r: float, shape: int, b: Basis, rim: Color, h := 0.0, sh := true) -> void:
	if r < 1.5: return
	var ink := I("rock", ROCK)
	if sh: _dot(fx, p + Vector2(5, 8) + Vector2(h * .3, h * .5), r * .98, Color(.05, .04, .02, .3))
	var s := _shape(shape)
	var P: Array = s[0].map(func(v): return b * v * r)
	var see := []
	for f in s[1]:
		var A: Vector3 = P[f[0]]
		var n: Vector3 = (P[f[1]] - A).cross(P[f[2]] - A).normalized()
		if n.z > .02: see.append([f, n])
	var q := p - Vector2(h * .2, h * .6)
	var k := 1 + 2.2 / r
	for x in see: fx._plain(x[0].map(func(i): return q + Vector2(P[i].x, P[i].y) * k), rim)
	for x in see:
		var lit: float = x[1].dot(Vector3(-.42, -.56, .72))
		fx._plain(x[0].map(func(i): return q + Vector2(P[i].x, P[i].y)), ink[0] if lit > .93 else ink[1] if lit > .74 else ink[2] if lit > .45 else ink[3] if lit > .12 else ink[4])


static func _furrow(fx: OrbFX, w: Dictionary) -> void:
	var ink := I("rock", ROCK)
	var over := 1 - _gone(w)
	for b in w.s.get("rolls", []):
		var T: Array = b.trail
		if T.size() < 3: continue
		var left := range(T.size()).map(func(i): return minf(1, (1.35 - (Run.time - T[i][1])) * 2.6) * over * sqrt(minf(1, (i + .1) / 4.0)))
		var pts := T.map(func(q): return q[0])
		for z: Array in [[Color("#7d673e", .85), .5, 0.0], [Color("#3d2e17", .85), .38, 0.0], [Color("#5c4928", .85), .3, 2.0]]:
			fx.ribbon(pts.map(func(p): return p + Vector2(z[2] * .7, z[2])), range(T.size()).map(func(i): return maxf(0, T[i][2] * z[1] * left[i] * (1 + .08 * sin(i * 2.3)))), z[0])
		for i in T.size():
			if left[i] <= .05: continue
			var sd := int(T[i][1] * 60)
			var side: Vector2 = (pts[mini(i + 1, T.size() - 1)] - pts[maxi(i - 1, 0)]).normalized().orthogonal() * (1 if i % 2 else -1)
			var s: float = (1.3 + 3.2 * pow(_rnd(sd), 2)) * left[i]
			fx._bit(pts[i] + side * T[i][2] * (.52 + .24 * _rnd(sd + 4)), s, sd, ink[1 + sd % 2], true)


static func _boulders(fx: OrbFX, w: Dictionary) -> void:
	var rim := _edge(w, Color(ROCK[5]))
	var all := Orbits.spots(w)
	var e := _off(w)
	for i in all.size():
		var p: Vector2 = all[i][0]
		var r: float = all[i][1] * (.15 + .85 * eo(w.t / .3))
		var b: Basis = w.s.rolls[i].b if w.s.has("rolls") else Basis()
		if e < .13:
			if e > 0: p += Vector2(sin(e * 90), 0)
			_rock(fx, p, r, (w.s.shape + i) % 3, b, rim)
			if e > 0: ChainFX._cracked(fx, p, r * .9, i, w.seed)
			continue
		var x := e - .13
		for q: Array in [[.4, .1, .4], [2.6, .42, .3], [4.3, .36, .32], [5.4, .62, .22], [1.2, .5, .27], [3.5, .78, .17], [1.9, .85, .15], [.1, .72, .2], [4.9, .9, .12]]:
			var u := eo(x / .3)
			_rock(fx, p + _dir(q[0] + w.seed) * r * (.15 + 1.35 * q[1] * u), r * q[2] * (1 - seg(x, .26 + .2 * q[1], .5 + .2 * q[1])), int(q[0]) % 3, b.rotated(Vector3(1, .4, 0).normalized(), u * 2 + q[0]), rim, 9 * lens(u))
		ChainFX._dust(fx, p, r * .7, x * .72, w.seed)
	if w.t < .45: for q in all: ChainFX._dust(fx, q[0], q[1] * .8, w.t, w.seed)


# ---- wind: what you wear when you run

static func _wake(fx: OrbFX, w: Dictionary) -> void:
	var T: Array = w.s.path
	var k: float = w.s.fast * (1 - _gone(w))
	if T.size() < 8 or k < .15 or T[0][0].distance_to(T[-1][0]) < 60: return
	# (only as far back as you ran the same way: turn round and they start again)
	var way: Vector2 = T[-1][0] - T[-6][0]
	var back := T.size() - 1
	while back > 0 and (T[back][0] - T[back - 1][0]).dot(way) >= 0: back -= 1
	if T[-1][0].distance_to(T[back][0]) < 50: return
	k *= seg(T[-1][0].distance_to(T[back][0]), 50, 110)
	var n := 12
	var pts := range(n).map(func(i): return T[int(back + i * (T.size() - 1 - back) / (n - 1.0))][0])
	var side := range(n).map(func(i): return (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized().orthogonal())
	for m: float in [-1.12, -.62, .1, .66, 1.15]:
		var cut := int(2 + 3 * _rnd(int(m * 40) + 60))
		fx.ribbon(range(cut, n).map(func(i): return pts[i] + side[i] * m * SQ * (.72 + .28 * i / n)), range(cut, n).map(func(i): return 1.7 * k * lens((i - cut + .4) / (n - cut))), Color(AIR[0 if absf(m) < .3 else 1], .5))
	for i in 6:
		var q := fposmod(w.t * 2.4 + i / 6.0, 1.0)
		var at := int((1 - q) * (n - 1))
		_dot(fx, pts[at] + side[at] * (_rnd(i) - .5) * 24, (2.5 + 5 * q) * k, Color("#cdbb93", .4 * (1 - q)))


static func _gusts(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var ink := I("air", AIR)
	var out := _gone(w)
	var on := _born(w, .4)
	var s: int = g[1]
	var run := eio(seg(w.s.fast, .02, .9)) if w.s.fast > 0 else 0.0
	var al := (1 - out * out) * minf(1, on * 2)
	if al < .03: return
	var R: float = w.R * g[0] * lerpf(.4, 1, on) * (1 + .4 * eo(out)) * (1 - .06 * run)
	var k := Orbits.big(w)
	fx.ring(w.o, R, 19 * k, Color(ink[1], .1 * al * (1 + run)))
	var L := []
	if run < .98:      # (at a walk: loose streaks, that curl up on themselves as they slow)
		for i in 16:
			var x := t * (.62 + .22 * _rnd(i)) + _rnd(i * 3 + 1)
			var v := fposmod(x, 1.0)
			var sd := i * 13 + int(x) * 7
			var big := i % 2 == 0
			var h: float = w.a * .55 + i * TAU / 16 * 2.4 + _rnd(sd) * 1.2 + v * 2.1
			var long := (2.0 if big else 1.05) * (.8 + .4 * _rnd(sd + 2)) * minf(1, v * 2.6) * (1 - pow(seg(v, .55, 1), 1.4))
			if long < .22: continue
			var r := R * (1 + .3 * (_rnd(sd + 1) - .5))
			var pts := range(12).map(func(j): return w.o + _dir(s * (h - long * (1 - j / 11.0))) * (r + sin(j * .4 - t * 5 + sd)))
			var curl := eio(seg(v, .32, .82))
			if big and curl > .1:
				var a: float = pts[10].angle_to_point(pts[11])
				var z := 1 if _rnd(sd + 4) < .5 else -1
				var c: Vector2 = pts[11] + _dir(a + z * PI / 2) * 13
				for j in range(1, int(10 * curl) + 1): pts.append(c + _dir(a - z * PI / 2 + z * j * .34) * 13 * (1 - j * .055))
			var fade := minf(1, minf(v * 5, (1 - v) * 4)) * (1 - run)
			L.append([pts, (2.7 if big else 1.6) * fade * k, ink[0] if _rnd(sd + 3) < .5 else ink[1]])
	if run > .02:      # (at a run: three gusts of many strands, that close the ring)
		for j in 3:
			for q: Array in [[.1, 0.0, 1.55, 2.9], [-.03, .16, 1.25, 3.5], [-.17, -.06, 1.35, 2.4], [.2, -.3, .9, 1.7]]:
				var long: float = (q[2] + .8 * run) * (1 - .45 * out)
				var pts := range(17).map(func(i): return w.o + _dir(s * (w.a + j * TAU / 3 + q[1] - long * (1 - i / 16.0))) * (R + q[0] * R * (1.25 + .35 * run - .95 * i / 16.0) + sin(i * .55 + t * 6 + j)))
				L.append([pts, q[3] * run * k, ink[0] if q[0] > 0 and j != 1 else ink[1]])
	for z: Array in [[1.5, _edge(w, ink[3])], [0.0, null]]:
		for q in L:
			var n: int = q[0].size()
			if q[1] < .25: continue
			fx.ribbon(q[0], range(n).map(func(i): return (q[1] + z[0] * minf(1, q[1])) * pow(lens(.03 + .95 * i / (n - 1.0)), .7)), Color(z[1] if z[1] != null else q[2], .92 * al))


# ---- lightning: five sparks that won't keep still

static func _swarm(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("bolt", BOLT)
	var rim := _edge(w, ink[3])
	var out := eio(_gone(w))
	var born := _born(w)
	var tick := int(t * 22)
	var k := Orbits.big(w)
	for b in w.s.sparks:
		OrbitSeekFX.bolts(fx, b, ink, rim)
		if b.is in ["out", "stays"] or b.is == "back" and b.t < .06:
			var a: Vector2 = b.get("start", b.from)
			fx.bolt(a, b.p, 3.6 if b.is != "back" else 1.6, int(t * 26) * 7 + b.i, ink, rim, false)
			_spiky(fx, a, 8, 7, tick + b.i, t * 5, .4, Color(ink[0], .9))
	for b in w.s.sparks:
		var p: Vector2 = w.o.lerp(b.p, born)
		var size := k * minf(1, born * 1.4)
		if out > 0:
			p = p.lerp(w.o + _dir(b.i * TAU / w.s.sparks.size() + t * 9) * 12, out)
			size *= 1 - out
		if size < .08: continue
		_dot(fx, p + Vector2(5, 8), 7 * size, Color(.05, .04, .02, .24))
		_dot(fx, p, 16 * size, Color(ink[1], .2))
		var sd: int = tick + b.i * 7
		for i in 2:
			var a := _rnd(sd * 5 + i) * TAU
			fx.bolt(p + _dir(a) * 6 * size, p + _dir(a + .3) * 19 * size, 1.4 * size, sd + i, ink, rim)
		for z: Array in [[1.0, 1.7, rim], [1.0, 0.0, ink[2]], [.76, 0.0, ink[1]], [.5, 0.0, Color.WHITE]]: _spiky(fx, p, 16.5 * size * z[0], 9, sd, t * 5, .34, z[2], z[1] * size)
	# a thread leaps now and then between two that pass close
	var f := int(t * 9)
	if w.ended < 0 and w.t > .3 and _rnd(f) < .5:
		var a: Dictionary = w.s.sparks[int(_rnd(f + 3) * w.s.sparks.size())]
		var b: Dictionary = w.s.sparks[(a.i + 1) % w.s.sparks.size()]
		if a.is == "home" and b.is == "home": fx.bolt(a.p, b.p, 1.5, int(t * 26), ink, rim, false)


# ---- steel: a sword every half second

static func _path(fx: OrbFX, w: Dictionary, g: Array) -> void: fx.ring(w.o, w.R * g[0], 1.5, Color(GOLD[1], .36 * _born(w)))


static func _swords(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var gold := I("gold", GOLD)
	var ink := I("iron", IRON)
	for i in w.s.swords.size():
		var b: Dictionary = w.s.swords[i]
		var e: float = w.t - b.t
		var a: float = g[1] * (w.a + b.off)
		var p: Vector2 = w.o + _dir(a) * w.R * g[0]
		var d := _dir(a + g[1] * (PI / 2 - .28))
		if w.seek and g[0] == 1.0 and b.has("stab"):
			var q := OrbitSeeker.sword(w, b)
			p = q[0]
			d = _dir(q[1])
			var x: float = (w.t - b.stab.t) * Orbits.turn(w) / OrbitData.SEEK.stab
			if x > .1 and x < .5: for m: float in [-2.6, 2.6]: fx.ribbon([p - d * 62 + d.orthogonal() * m, p - d * 14 + d.orthogonal() * m * .6], [0.0, 1.5], Color("#eef4fa", .6))
		if e < .42:      # (the small circle it comes out of)
			var v := lens(e / .42)
			for z: Array in [[4.2, gold[3]], [2.6, gold[2]], [1.2, gold[0]]]: fx.ring(p, 14.5 * (.4 + .6 * v), z[0] * v, Color(z[1], minf(1, v * 1.8)))
			for j in 6: _dot(fx, p + _dir(j * TAU / 6 + t * 3) * 14.5 * (.4 + .6 * v), 1.6 * v, gold[1])
		var L: float = OrbitData.KINDS.steel.long * Orbits.big(w) * eo(e / .3)
		if L > 6: LanceFX._sword(fx, p + d * L * .5, d, L, ink, _edge(w, ink[4]), 1.0, 0.0)
		var star := lens(seg(e, .22, .62))
		if star > .05:
			_spiky(fx, p + d * L * .3, 10 * star, 4, 3, e * 2, .2, ink[2], 1.4)
			_spiky(fx, p + d * L * .3, 10 * star, 4, 3, e * 2, .2, Color.WHITE)


static func _flight(fx: OrbFX, w: Dictionary) -> void:
	var ink := I("iron", IRON)
	var L: float = OrbitData.KINDS.steel.long * Orbits.big(w)
	for b in w.s.fly:
		if b.stuck >= 0: continue
		var d := _dir(lerp_angle(b.from, b.way.angle(), eio(seg(b.t, 0, .16))))
		var p: Vector2 = b.p - d * 7 * lens(seg(b.t, .02, .18))
		if b.t > .18: fx.ribbon([p - d * minf(74, (b.t - .16) * 670), p - d * 38 * minf(1, (b.t - .16) * 12), p], [0.0, 1.6, 2.8], Color("#eef4fa", .55))
		LanceFX._sword(fx, p + d * L * .5, d, L, ink, _edge(w, ink[4]), 1.0, 0.0)


## Nailed in the ground, seen from above: the blade is a stub that goes into its hole; the guard and the pommel, nearest to you, are the biggest.
static func _stuck(fx: OrbFX, w: Dictionary) -> void:
	var ink := I("iron", IRON)
	var gold := I("gold", GOLD)
	var rim := _edge(w, ink[4])
	for b in w.s.fly:
		if b.stuck < 0: continue
		var y: float = w.t - b.stuck
		var fd := seg(y, OrbitData.KINDS.steel.stuck - .3, OrbitData.KINDS.steel.stuck)
		if fd >= 1: continue
		var k := (1 - fd * fd) * 1.15
		var a: float = b.way.angle() + sin(y * 55) * .15 * exp(-y * 9) + .3 * (int(b.seed) % 3 - 1)
		var tip: Vector2 = b.p + b.way * 9
		_dot(fx, tip, 6.5 * k, Color("#3a2d18"))
		for j in 7: fx._bit(tip + _dir(j * TAU / 7 + b.seed) * (6 + 3 * _rnd(b.seed + j)), 2.4 * k, j * 2, Color("#906841" if j % 2 else "#7a5a35"), true)
		fx.ribbon([tip, tip + Vector2(17, 11) * k], [3.0 * k, 2.0 * k], Color(.05, .04, .02, .3))
		var back := -_dir(a)
		var n := back.orthogonal()
		var G := tip + back * 9.5 * k
		var P := tip + back * 17 * k
		fx._plain([tip + n * 3.8 * k, G + n * 4.7 * k, G - n * 4.7 * k, tip - n * 3.8 * k], rim)
		fx._plain([tip + n * 2.2 * k, G + n * 3.1 * k, G - n * 3.1 * k, tip - n * 2.2 * k], ink[2])
		fx._plain([tip + n * 2.2 * k, G + n * 3.1 * k, G, tip], ink[0])
		for z: Array in [[1.7, rim, rim], [0.0, Color("#6b4524"), gold[2]]]:
			fx.ribbon([G, P], [3.2 * k + z[0], 3.2 * k + z[0]], z[1])
			fx.ribbon([G - n * (7.5 * k + z[0]), G + n * (7.5 * k + z[0])], [2.5 * k + z[0], 2.5 * k + z[0]], z[2])
			_dot(fx, P, 4.0 * k + z[0], z[2])
		fx.ribbon([G - n * 7 * k, G + n * 7 * k], [1.2 * k, 1.2 * k], gold[0])
		_dot(fx, P - Vector2(.5, .6), 3.0 * k, gold[1])
		_dot(fx, P - Vector2(1, 1.2), 1.6 * k, gold[0])
		if y < .35: fx.bits(tip, y / .35, 7, 24, 3, [Color("#906841"), Color("#c49a66"), Color("#5b4029")], {"seed": int(b.seed) % 50, "ang": a + PI}, 1.0)


# ---- plant: two stems braided, that never stop growing, and big flowers

static func _flower(fx: OrbFX, p: Vector2, r: float, a: float, al: float, rim: Color, tm: float) -> void:
	if r < 1.5: return
	var ink := I("petal", PETAL)
	var L := []
	for i in 5: L.append([a + i * TAU / 5 + .13 * sin(tm * 2.1 + i * 2.1), .9 + .12 * sin(tm * 3 - i * 1.25)])
	for z: Array in [[.56, .54, .46, 1.9, rim], [.56, .54, .46, 0.0, ink[3]], [.56, .47, .4, 0.0, ink[2]], [.62, .34, .26, 0.0, ink[1]], [.74, .16, .11, 0.0, ink[0]]]:
		for q in L: _oval(fx, p + _dir(q[0]) * r * z[0] * q[1], q[0], r * z[1] + z[3], r * z[2] + z[3], Color(z[4], al))
	for q in L: fx.ribbon([p + _dir(q[0]) * r * .25, p + _dir(q[0]) * r * .7], [r * .045, 0.0], Color(ink[3], al))
	_dot(fx, p, r * .3, Color("#b06f12", al))
	_dot(fx, p - Vector2(.3, .4), r * .23, Color("#ffd04a", al))
	for i in 5: _dot(fx, p + _dir(i * 1.26 + a) * r * .14, r * .05, Color("#b06f12", al))


static func _crown(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var ink := I("green", GREEN)
	var rim := _edge(w, ink[4])
	var R: float = w.R * g[0]
	var s: int = g[1]
	var k0 := Orbits.big(w)
	var out := _gone(w)
	# (it grows round, and at the end runs back along itself)
	var long := TAU * eio(w.t / .5) * (1 - eio(seg(out, .1, 1)))
	var whole := long > TAU - .01
	if long > .3:
		var n := maxi(8, int(long * 8 * minf(1.6, g[0])))
		var at := func(x: float, ph: float) -> Vector2: return w.o + _dir(s * (w.a + x)) * (R + 3.6 * k0 * sin(x * 5 + ph))
		var thin := func(x: float) -> float: return 1.0 if whole else minf(1, minf(x * 1.6 + .2, (long - x) * 1.6 + .05))
		var stem := func(ph: float, lo: float, hi: float, m: int) -> void:
			var pts := range(m + 1).map(func(i): return at.call(lerpf(lo, hi, i / float(m)), ph))
			var ws := range(m + 1).map(func(i): return thin.call(lerpf(lo, hi, i / float(m))) * k0)
			for z: Array in [[3.4, 1.7, rim, 0.0], [3.4, 0.0, ink[3], 0.0], [2.6, 0.0, ink[2], 0.0], [1.3, 0.0, ink[1], .6]]: fx.ribbon(pts.map(func(p): return p - Vector2(z[3], z[3])), ws.map(func(x): return x * z[0] + z[1] * minf(1, x * 3)), z[2])
		# leaves, each stem's going its own way
		for i in 14:
			var way := 1.0 if i % 2 else -1.0
			var x: float = fposmod(i * TAU / 14 + way * w.t * .5, TAU)
			if x > long - .12 or x < .06 and not whole: continue
			var life := fposmod(w.t * .42 + _rnd(i * 3), 1.0)
			var side := 1.0 if i % 4 < 2 else -1.0
			ShieldFX._leaf(fx, w.o + _dir(s * (w.a + x)) * (R + side * 4), s * (w.a + x) + (0.0 if side > 0 else PI) + s * way * side * lerpf(1.25, .62, eo(life * 3)), 14 * eo(life * 3) * (1 - pow(seg(life, .78, 1), 2)) * k0 + .1, [ink[0], ink[1], ink[2], rim])
		stem.call(0.0, 0.0, long, n)
		stem.call(PI, 0.0, long, n)
		# (one over, one under)
		var c := 1
		while c * PI / 5 < long - .3:
			stem.call(0.0, c * PI / 5 - .2, c * PI / 5 + .2, 4)
			c += 2
		for j in 2:
			for i in 11:
				var x: float = fposmod(i * TAU / 11 + (1.15 if j == 0 else -.95) * w.t * .6, TAU)
				if x < long - .3: fx.ribbon([at.call(x, j * PI) - Vector2(.8, .9), at.call(x + .11, j * PI) - Vector2(.8, .9), at.call(x + .22, j * PI) - Vector2(.8, .9)], [0.0, 1.2 * k0, 0.0], ink[0])
	for i in OrbitData.KINDS.plant.flowers:
		var x: float = i * TAU / OrbitData.KINDS.plant.flowers
		var o := eo(clampf((TAU * eio(w.t / .5) - x) * 1.4, 0, 1))
		if o <= 0 or g[0] == 1.0 and w.s.get("go", {}).get("i", -1) == i: continue
		var p: Vector2 = w.o + _dir(s * (w.a + x)) * R
		var fall := seg(out, .05 * i, .5 + .05 * i)
		var hit := 0.0
		for m in w.marks: if m.p.distance_to(p) < 34 and Run.time - m.t < .22: hit = 1.0
		_dot(fx, p + Vector2(3, 5), 13 * o * k0 * (1 - fall), Color(.05, .04, .02, .22))
		_flower(fx, p, (15.5 + 2.5 * hit) * o * k0 * (1 - fall * fall), w.a * .6 + i, 1.0, _edge(w, Color(PETAL[4])), t + i * .7)
		if out > 0:
			for j in 5:
				var e := seg(out, .05 * i + .06 * j, .7 + .06 * j)
				if e <= 0 or e >= 1: continue
				var q := p + _dir(j * TAU / 5 + i) * (5 + 24 * eo(e))
				_oval(fx, q, j + e * 3, 6 * (1 - e * e) + 1.2, 3.8 * (1 - e * e) + 1.2, Color(PETAL[3]))
				_oval(fx, q, j + e * 3, 6 * (1 - e * e), 3.8 * (1 - e * e), Color(PETAL[1 + j % 2]))
	if whole:      # (a petal comes loose now and then)
		for i in 4:
			var x: float = w.t * .55 + i * .25
			var v := fposmod(x, 1.0)
			var p: Vector2 = w.o + _dir(s * (w.a + (int(x) * 2 + i) % 5 * TAU / 5 + .35 - v * .9)) * (R + 9 + 24 * v)
			_oval(fx, p, v * 5 + i, 3.2 * lens(v) + 1, 2.0 * lens(v) + 1, Color(PETAL[3]))
			_oval(fx, p, v * 5 + i, 3.2 * lens(v), 2.0 * lens(v), Color(PETAL[1 + i % 2]))


static func _fruit(fx: OrbFX, f: Dictionary, t: float) -> void:
	var ink := I("fruit", FRUIT)
	if f.trod >= 0:
		var x: float = (f.t - f.trod) / .7
		for i in 9: _dot(fx, f.p + _dir(i * 2.4 + f.seed) * (9 + 9 * _rnd(f.seed + i)) * eo(x * 5), (1 + 2 * _rnd(i)) * (1 - x * .6), Color(ink[1], 1 - x * x))
		_dot(fx, f.p, 11 * eo(x * 6), Color(ink[2], .9 * (1 - x * x)))
		_dot(fx, f.p + Vector2(1, -1), 7 * eo(x * 6), Color(ink[1], .9 * (1 - x * x)))
		return
	var q: float = eo(f.t / .4)
	var p: Vector2 = f.from.lerp(f.p, q)
	var h: float = 24 * lens(minf(1, f.t / .4)) + 3 * absf(sin((f.t - .4) * 9)) * exp(-maxf(0, f.t - .4) * 5)
	var k: float = minf(1, .4 + f.t * 2) * (1.0 if f.eaten < 0 else 1 - (f.t - f.eaten) / .1)
	# (it blinks when it is about to go)
	if f.t > OrbitData.KINDS.plant.lasts - 1 and fposmod(f.t, .24) < .09: return
	var r: float = 7.4 * k
	_dot(fx, p + Vector2(2 + h * .3, 4 + h * .4), r * .95, Color(.05, .04, .02, .3))
	p -= Vector2(0, h * .6)
	if f.t > .5: fx.ring(p, r + 4 + 1.5 * sin(t * 5), 1.4, Color(GREEN[0], .55))
	_dot(fx, p, r + 1.7, ink[3])
	_dot(fx, p, r, ink[2])
	_dot(fx, p - Vector2(.6, .8), r * .86, ink[1])
	_dot(fx, p - Vector2(2.2, 2.4) * k, r * .32, ink[0])
	for z: Array in [[1.2, Color(GREEN[4])], [0.0, Color(GREEN[1])]]: for i in 5: _oval(fx, p + _dir(i * TAU / 5 + f.seed) * r * .3, i * TAU / 5 + f.seed, r * .34 + z[0], r * .13 + z[0], z[1])


# ---- frost: snowballs that roll, and fatten while they hit nobody

static func _snow(fx: OrbFX, p: Vector2, r: float, b: Basis, rim: Color) -> void:
	if r < 1.2: return
	var ink := I("snow", SNOW)
	_dot(fx, p + Vector2(.24, .38) * r, r, Color(.05, .04, .02, .3))
	for z: Array in [[1.0, 1.8, rim, 0.0], [1.0, 0.0, ink[3], 0.0], [.93, 0.0, ink[2], .1], [.76, 0.0, ink[1], .2], [.42, 0.0, ink[0], .32]]: _dot(fx, p - Vector2(.8, 1) * r * z[3], r * z[0] + z[1], z[2])
	if r < 5: return
	if _specks.is_empty():
		for i in 26:
			var z := 1 - 2 * (i + .5) / 26
			_specks.append(Vector3(sqrt(1 - z * z) * cos(i * 2.4), sqrt(1 - z * z) * sin(i * 2.4), z))
	for i in 26:
		var v: Vector3 = b * _specks[i]
		if v.z < .2: continue
		var q := p + Vector2(v.x, v.y) * r * .88
		var k := r * (.1 + .09 * _rnd(i)) * (.5 + .5 * v.z)
		_dot(fx, q, k, ink[2 if i % 3 else 0])
		_dot(fx, q + (Vector2(-.15, -.2) if i % 3 else Vector2(.2, .25)) * k, k * .62, ink[1])


static func _tracks(fx: OrbFX, w: Dictionary) -> void:
	var over := 1 - _gone(w)
	for b in w.s.get("rolls", []):
		var T: Array = b.trail
		if T.size() < 3: continue
		var n := T.size()
		for z: Array in [[1.05, .2], [.72, .26], [.36, .28]]:
			fx.ribbon(T.map(func(q): return q[0]), range(n).map(func(i): return (T[i][2] * .75 + 3) * z[0] * pow(maxf(0, 1 - (Run.time - T[i][1]) / .8), .6) * sqrt(minf(1, (i + .1) / 4.0))), Color("#eef6fb", z[1] * over))
		for i in n:
			var left: float = 1 - (Run.time - T[i][1]) / .8
			_dot(fx, T[i][0] + _dir(T[i][1] * 90) * T[i][2] * .8, (.7 + 1.2 * _rnd(int(T[i][1] * 60))) * left, Color(1, 1, 1, .75 * over))


static func _balls(fx: OrbFX, w: Dictionary) -> void:
	var rim := _edge(w, Color(SNOW[4]))
	var all := Orbits.spots(w)
	var e := _gone(w)
	for i in all.size():
		var p: Vector2 = w.o.lerp(all[i][0], _born(w, .4))
		var r: float = all[i][1] * eo((w.t - w.s.balls[i].born) / .25)
		if e > 0:      # (it melts where it is, into a pool that dries)
			var pool := r * (.85 + .3 * eo(e * 2)) * (1 - eio(seg(e, .55, 1)))
			_dot(fx, p, pool + 1.5, Color("#6fa8cf", .55 * (1 - seg(e, .6, 1))))
			_dot(fx, p - Vector2(1, 1), pool, Color("#a9d3ee", .6 * (1 - seg(e, .6, 1))))
			r *= 1 - eio(e / .8)
		_snow(fx, p, r, w.s.rolls[i].b if w.s.has("rolls") else Basis(), rim)
		if e <= 0 and w.s.balls[i].fat >= .99: LateFX._star(fx, p + Vector2(-.4, -.55) * r, 4.5 + 2 * sin(w.t * 9 + i), w.t * 1.5, Color.WHITE)


# ---- sand: an hourglass seen from its mouth

static func _turned(w: Dictionary) -> float: return .4 + 1.35 * Orbits.turn(w) * w.t
static func _mouth(w: Dictionary) -> float: return (Orbits.circle(w) if w.ended < 0 else w.R * (1 - .9 * eo(_gone(w))))

## Where a stream is: `u` 0 out at the rim, 1 at your feet.
static func _stream(q: Dictionary, b: float, u: float, off := 0.0) -> Vector2:
	var R: float = q.R
	return q.o + _dir(b - q.way * u * 3.7) * (lerpf(R, minf(R * .4, 28), pow(u, .85)) + off)


static func _hourglass(fx: OrbFX, w: Dictionary, q: Dictionary, t: float) -> void:
	var ink := I("sand", SAND)
	var R: float = q.R
	var al: float = q.al
	var o: Vector2 = q.o
	var k := minf(1, R / 90)
	if R < 4 or al <= 0: return
	_dot(fx, o, R, Color("#e2c274", .28 * al))
	for z: Array in [[.8, .07], [.64, .08], [.48, .09], [.32, .1]]: _dot(fx, o, R * z[0], Color("#4a3010", z[1] * al))
	var a0: float = q.a
	for z: Array in [[ink[4], 1.0, 1.7, 0.0], [ink[3], 1.0, 0.0, 0.0], [ink[2], .74, 0.0, -.5], [ink[1], .4, 0.0, -1.4]]:
		for j in w.s.get("arms", 2):
			for i in 3:
				var pts := []
				var ws := []
				for n in 25:
					var u := lerpf(.02 + .05 * _rnd(i + j * 3), 1 - .05 * _rnd(i + 4), n / 24.0)
					pts.append(_stream(q, a0 + j * PI - (i - 1) * .05, u, (i - 1) * 4.1 * k * (1 - u * .75) + z[3] + sin(u * 14 + t * 7 + i)))
					ws.append((4.1 * k * z[1] * (1 - .72 * u) + z[2]) * minf(1, (n + .3) / 4.0) * minf(1, (24.3 - n) / 4.0))
				fx.ribbon(pts, ws, Color(z[0], al))
	for j in 2:
		for i in 30:
			var u := 1 - fposmod(t * (.34 + .1 * _rnd(i)) + _rnd(i + j * 50), 1.0)
			_dot(fx, _stream(q, a0 + j * PI, u, (_rnd(i + 7) - .5) * 20 * k * (1 - u * .7)), .8 + .9 * _rnd(i + 3), Color(ink[0] if i % 3 else Color("#7d5c30"), al))


static func _rim(fx: OrbFX, w: Dictionary, q: Dictionary, t: float) -> void:
	var ink := I("sand", SAND)
	var R: float = q.R
	var al: float = q.al
	if R < 4 or al <= 0: return
	# (open where the neck comes in)
	var open := func(a: float) -> float: return 1.0 if q.gap.is_empty() else seg(absf(angle_difference(a, q.gap[0])), q.gap[1], q.gap[1] + .08)
	var shut := eio(seg(w.t, .5, 1.1)) if w.ended < 0 else 1.0
	for z: Array in [[1.4, ink[4]], [0.0, null]]:
		for i in 7:
			var a := t * (.6 + .4 * _rnd(i + 2)) + i * TAU / 7
			var long := (.35 + .6 * _rnd(i)) * shut
			if long < .1: continue
			var r := R + 9 * (_rnd(i + 5) - .5)
			var half := 1.1 + 1.3 * _rnd(i + 7)
			fx.ribbon(_arc(q.o, func(u): return r + sin(u * 6 + t * 3 + i), a, long, 10), range(10).map(func(n): return (half + z[0]) * lens(.04 + .92 * n / 9.0) * open.call(a + long * n / 9.0)), Color(z[1] if z[1] != null else ink[2 if i % 2 else 1], al))
		for i in 60:
			if open.call(t * (.7 + .3 * _rnd(i)) + i * TAU / 60) < .5: continue
			_dot(fx, q.o + _dir(t * (.7 + .3 * _rnd(i)) + i * TAU / 60) * (R + 13 * (_rnd(i + 9) - .5)), (.8 + 1.1 * _rnd(i + 1)) * shut + z[0] * .8, Color(z[1] if z[1] != null else ink[i % 3], al))


# ---- steam: two arms that open, until they come apart

static func _arms(fx: OrbFX, w: Dictionary) -> void:
	var d: Dictionary = OrbitData.KINDS.steam
	var v := Orbits.speed(w)
	var L := []
	if w.seek:
		L = OrbitSeeker.puffs(w)
		L.reverse()
		for q in L: _dot(fx, q[0] + Vector2(5, 8), q[1], Color(.05, .04, .02, .08))
		ShieldFX._puffs(fx, L, .86, _edge(w, Color("#7d6463")))
		return
	var stop: float = w.t if w.ended < 0 else w.ended
	var gone := _gone(w)
	var every: float = .075 * d.goes / v
	var i := maxi(0, int((w.t - w.R / v) / every))
	while i * every <= stop:
		var x: float = w.t - i * every
		for j in w.s.arms:
			var sd: int = i * 4 + j
			var r := 14 + v * x * (1 + .06 * (_rnd(sd + 3) - .5))
			var far := eio(seg(r, w.R * .78, w.R * 1.04))
			var thick := .5 + .5 * sin(i * 1.6 + j * 2 + 1.3 * sin(i * .6))
			var wisp := _rnd(sd + 17) < .14
			var u := _dir(w.a - d.turn * Orbits.turn(w) * (x - (w.t - stop)) + j * TAU / w.s.arms)
			var side := (_rnd(sd + 11) - .5) * (10 + .36 * r) * (.75 + .5 * thick) * (1.7 if wisp else 1.0)
			var size := Orbits.puff(w, r) * (.62 + .5 * _rnd(sd * 3)) * (.85 + .25 * thick) * (.42 if wisp else 1.0) * minf(1, x * 6 + .2) * (1 - far) * (1 - eio(gone))
			if size > 1: L.append([w.o + u * r + u.orthogonal() * side, size])
		i += 1
	for q in L: _dot(fx, q[0] + Vector2(5, 8), q[1], Color(.05, .04, .02, .08))
	ShieldFX._puffs(fx, L, .8, _edge(w, Color("#7d6463")))


# ---- light: flames on arms of gold

static func _bob(w: Dictionary, i: int) -> Vector2:      # (each in its own time; when one is caught the whole thing gives a tug)
	var tug: float = sin((w.t - w.s.tug) * 15) * exp(-(w.t - w.s.tug) * 4.5) if w.t > w.s.tug else 0.0
	return Vector2(.085 * sin(w.t * 1.9 + i * 2.3) - .1 * tug * (1 if i % 2 else -1), 6 * sin(w.t * 2.3 + i * 1.7) - 7 * tug)


static func _glow(fx: OrbFX, w: Dictionary) -> void:
	var a := _born(w) * (1 - _gone(w))
	_dot(fx, w.o, w.R + 14, Color(LIGHT[1], .07 * a))
	for b in w.s.flames: if b.has("round"): _dot(fx, b.round.to, b.round.r + 8, Color(LIGHT[1], .22 * eio(b.round.k) * a))
	_dot(fx, w.o, w.R - 4, Color(LIGHT[1], (.05 + .012 * w.s.flames.size()) * a))


static func _branches(fx: OrbFX, w: Dictionary, g: Array, t: float) -> void:
	var ink := I("light", LIGHT)
	var rim := _edge(w, ink[4])
	var dn := eio(_gone(w))
	var on := _born(w, .4)
	var s: int = g[1]
	var k0 := Orbits.big(w)
	var L := []
	for i in w.s.flames.size():
		var b: Dictionary = w.s.flames[i]
		var q := _bob(w, i)
		var a: float = w.a + b.off + q.x
		var r: float = w.R * g[0] * on + q.y
		var gw := eo((w.t - b.t + .1) / .16) * (1 - dn)
		var far := 0.0
		if g[0] == 1.0 and b.has("round"):      # (gone to somebody, on its thread)
			far = eio(b.round.k)
			var v: Vector2 = OrbitSeeker.flame(w, b).lerp(w.o + _dir(a) * r, 1 - far) - w.o
			a = v.angle()
			r = v.length()
		var side := _dir(a).orthogonal()
		var bend := 1.5 + .28 * sin(w.t * 2.1 + i * 1.9)
		var arm := range(18).map(func(m):
			var u: float = m / 17.0 * gw
			return w.o + _dir(s * (lerpf(a - lerpf(1.15, .45, far), a, 1 - pow(1 - u, bend)) + .1 * lens(u) * sin(w.t * 3.1 + i * 2) * (1 - far))) * lerpf(21 * on, r, u) + side * lens(u) * (4.3 * sin(u * 6.5 - w.t * 6 + i * 2) + 2.4 * sin(u * 13 - w.t * 9 + i)) * far)
		L.append([w.o + _dir(s * a) * r, arm, fposmod(w.t * 1.05 + i * .37, 1.0), gw, b])
	for z: Array in [[1.4, 1.6, rim], [1.4, 0.0, ink[3]], [.65, 0.0, ink[1]]]:
		if g[0] == 1.0 and dn < 1: fx.ring(w.o, 22 * on * (1 - dn) + .1, (z[0] + z[1]) * 2.2, z[2])
		for q in L: if q[3] > .05: fx.ribbon(q[1], range(18).map(func(m): return (z[0] + .5 * m / 17.0) * (1 if dn <= 0 else 1 - m / 17.0) + z[1]), z[2])
	for q in L:
		if q[3] > .9 and dn <= 0:      # (the pulse that goes out to it)
			var m := int(q[2] * 17)
			var bit: Array = q[1].slice(maxi(0, m - 2), mini(18, m + 3))
			if bit.size() > 2: fx.ribbon(bit, range(bit.size()).map(func(n): return 3.0 * lens(n / (bit.size() - 1.0))), ink[2])
			_dot(fx, q[1][m], 2.4, ink[0])
	if w.ended < 0 or g[0] > 1:
		for i in L.size():
			var beat: float = .16 * lens(seg(L[i][2], .84, 1))
			_dot(fx, L[i][0] + Vector2(5, 9), 8 * k0, Color(.05, .04, .02, .2))
			LateFX._ball(fx, L[i][0], 9.4 * k0 * (on + beat) * (1 + .25 * lens(seg(w.t - L[i][4].t, 0, .3))) * (1 - dn), 1.0, .18 * sin(t * 7 + i * 2))
			if w.tier > 0: fx.ring(L[i][0], 11.5 * k0, 1.6, Color(rim, 1 - dn))
	if g[0] == 1.0:
		for c in w.s.coming:
			var a := _come(w, c, eio(c.t / OrbitData.KINDS.light.flies))
			for n in range(1, 6): _dot(fx, _come(w, c, maxf(0, eio(c.t / OrbitData.KINDS.light.flies) - n * .055)), 3.6 * (1 - n / 6.0), ink[2])
			LateFX._ball(fx, a, 9.4 * k0, 1.0, .1)
		if w.ended < 0 and Run.P.hp < Run.P.max - 1: _crosses(fx, Run.P.position, fposmod(w.t, 1.8) / .8)


static func _come(w: Dictionary, c: Dictionary, q: float) -> Vector2:
	var a: Vector2 = c.from
	var b: Vector2 = w.o + w.o.direction_to(a) * w.R
	var m := a.lerp(b, .5) + a.direction_to(b).orthogonal() * 38
	return a.lerp(m, q).lerp(m.lerp(b, q), q)


# ---- darkness: your own shadow gets up and walks round you

static func _up(w: Dictionary) -> float: return eio(w.t / .4) * (1 - eio(seg(_gone(w), .3, 1)))


static func _cord(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("dark", DARK)
	var k := minf(1, w.t * 5) * (1 - seg(_gone(w), .5, 1))
	for b in w.s.shades:
		if b.away > 0: continue
		var to: Vector2 = w.o.lerp(b.p, eo(w.t / .3) * (1 - eio(seg(_gone(w), .45 * b.get("out", 0.0), 1))))
		var pts := range(14).map(func(i):
			var u: float = i / 13.0
			return w.o.lerp(to, u) + w.o.direction_to(to).orthogonal() * sin(u * PI) * lerpf(-15, 3.0 * sin(u * 9 - w.t * 8), b.get("out", 0.0)))
		for z: Array in [[1.4, Color(ink[2], .85)], [0.0, Color(ink[0], .92)]]:
			fx.ribbon(pts, range(14).map(func(i): return (6.4 - 2.6 * lens(i / 13.0) + sin(i * .9 + t * 6)) * k + z[0]), z[1])
			_dot(fx, to, (17 + 1.5 * sin(t * 5)) * k + z[0], z[1])
			_dot(fx, w.o, 13 * k + z[0], z[1])


static func _shades(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("dark", DARK)
	var a := _up(w)
	for b in w.s.shades:
		if b.away > 0: continue      # (it is before you, as your shield: ShieldFX.shade)
		var p: Vector2 = w.o.lerp(b.p, eo(w.t / .3))
		if a < .97:      # (the dark ripples where it goes through)
			for m in 2:
				var v := fposmod(t * 2.2 + m * .5, 1.0)
				fx.ring(p, 10 + 18 * v, 2.2 * (1 - v), Color(ink[3], .85 * (1 - v) * (1 - _gone(w))))
		if a <= .03: continue
		var e: float = w.t - b.claw
		var casts: float = lens(seg(w.t - b.get("cast", -9.0), 0, .32))
		ShieldFX.figure(fx, {"p": p + _dir(b.look) * 6 * lens(e / .26), "look": b.look + .06 * sin(t * 6), "a": a * Orbits.big(w), "white": false, "hand": b.hand, "claw": lens(e / .26), "slash": seg(e, .06, .38), "on": b.on, "shut": .8 * casts})

class_name ChannelFX
## Your channels as they are seen (v0.181), painted with OrbFX as the rest, after the owner's own drawings of them: flat tones and clean edges, nothing that keeps
## still while it lasts, and each goes out in its own way when you let go. ground: under the creatures; top: over them.

const OPEN := ["#fff2c0", "#ffb347", "#f0662a", "#b3301a"]
const SHUT := ["#fffdf0", "#ffe27a", "#ffab2b", "#e8611f"]
const CHAR := Color("#7a1f10")
const DEEP := Color("#123a74")
const LOAM := ["#ecd2a2", "#c49a66", "#906841", "#5b4029"]
const PIT := Color("#21150c")
const AIR := ["#ffffff", "#dfe9ed", "#b9cbd3", "#8399a3"]
const ROOT := ["#c79a5e", "#9a6a38", "#6e4623", "#3f2712"]
const BARK := Color("#24140a")
const DUNE := ["#fbe9bd", "#e6ca8f", "#cfa968", "#a57f45"]
const HAND := 17.0

static var _c := {}
static func _ink(name: String, from: Array) -> Array:
	if not _c.has(name): _c[name] = from.map(func(c): return Color(c))
	return _c[name]
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _off(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own
static func _hand(w: Dictionary) -> Vector2: return w.o + w.way * HAND
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)


static func ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	if ChannelSeekFX.has(w) and ChannelSeekFX.ground(fx, w, t): return
	match w.el:
		"earth": fx.lines(_furrow.bind(fx, w, t))
		"wind": if w.ended < 0 or _off(w) < .3: fx.lines(_whirl.bind(fx, w, t, false))
		"lightning": if w.ended < 0: fx.lines(_scorch.bind(fx, w, t))
		"plant": fx.lines(_roots.bind(fx, w, t))
		"sand": fx.lines(_strip.bind(fx, w, t))
		"steam": fx.lines(_wake.bind(fx, w))
		"water": if _off(w) > .1: fx.lines(_wet.bind(fx, w))


static func top(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.has("at"): fx.lines(HeldRunes.mouth.bind(fx, w))
	if ChannelSeekFX.has(w) and ChannelSeekFX.top(fx, w, t): return
	match w.el:
		"fire": fx.lines(_flame.bind(fx, w, t))
		"water": fx.lines(_river.bind(fx, w, t))
		"earth": fx.lines(_stones.bind(fx, w, t))
		"wind": fx.lines(_gale.bind(fx, w, t))
		"lightning": if w.ended < 0: fx.lines(_current.bind(fx, w, t))
		"steel": fx.lines(_drill.bind(fx, w, t))
		"plant": fx.lines(_coils.bind(fx, w, t))
		"frost": fx.lines(_breath.bind(fx, w, t))
		"sand": fx.lines(_dune.bind(fx, w, t))
		"steam": fx.lines(_jet.bind(fx, w, t))
		"light": fx.lines(_choir.bind(fx, w, t))
		"dark": fx.lines(_thief.bind(fx, w, t))


# ---- the tools

## What pours out of the hand in a fan: `n` strands side by side, each its own length, so that it ends in long uneven tongues. `h`: how wide to each side;
## `w0`: how thick at the hand; `L`: how far; `cut`: how far each side of it may get (walls); `from`: it has let go of the hand and runs on.
static func _strands(fx: OrbFX, w: Dictionary, t: float, n: int, h: float, w0: float, L: float, col: Color, more: float, o: Dictionary) -> void:
	var hand := _hand(w)
	var side: Vector2 = w.way.orthogonal()
	var from: float = o.get("from", 0.0)
	var blunt: float = o.get("blunt", .7)
	var wild: float = o.get("wild", .2)
	var cuts: Array = w.get("cuts", [])
	for i in n:
		var v := (i + .5) / n * 2 - 1 if n > 1 else 0.0
		var far := L * (1 - wild * (.5 + .5 * sin(t * (9 + i * 1.7) + i * 2.1 + w.seed)) - wild * .5 * _rnd(w.seed + i))
		if not cuts.is_empty(): far = minf(far, cuts[clampi(int((v + 1) / 2 * cuts.size()), 0, cuts.size() - 1)] - HAND)
		if far <= from * L + 3: continue
		var pts := []
		var wide := []
		for j in 13:
			var u := j / 12.0
			var d := lerpf(from * L, far, u)
			var a = v * h * .94 + o.get("sway", .05) * sin(d * .05 - t * 17 + i * 1.9) * d / maxf(L, 1)
			pts.append(hand + w.way.rotated(a) * d + side * v * w0 * .72)
			wide.append((minf(1, .45 + d / 34) * w0 * (.62 if n > 1 else 1.0) + d * tan(h) / n * 1.75) * pow(clampf((1 - u) / .55, 0, 1), blunt) * (minf(1, u * 5) if from > 0 else 1.0) + more * float(u < .97))
		fx.ribbon(pts, wide, col)


static func _poly(fx: OrbFX, pts: PackedVector2Array, col: Color) -> void:
	var k := Geometry2D.triangulate_polygon(pts)
	for i in range(0, k.size(), 3): fx._plain([pts[k[i]], pts[k[i + 1]], pts[k[i + 2]]], col)


## A drop of flame: round behind, a tail that thins out along `d`.
static func _drop(fx: OrbFX, p: Vector2, d: Vector2, L: float, half: float, edge: Color, col: Color) -> void:
	var o := d.orthogonal()
	var pts := range(7).map(func(i): return p + d * L * (i / 6.0 - .4) + o * sin(i * .9 + p.x * .1) * half * .3)
	var ws := [.35, .85, 1.0, .85, .58, .3, 0.0].map(func(x): return x * half)
	if edge.a > 0: fx.ribbon([p - d * (L * .4 + 1.5)] + pts + [p + d * (L * .6 + 2)], [0.0] + ws.map(func(x): return x + 1.4) + [0.0], edge)
	if col.a > 0: fx.ribbon(pts, ws, col)


## A flake of something, pointed at both ends, along `d`.
static func _flake(fx: OrbFX, p: Vector2, d: Vector2, L: float, half: float, col: Color) -> void:
	var o := d.orthogonal()
	fx._plain([p - d * L, p + o * half, p + d * L, p - o * half], col)


# ---- fire

static func _flame(fx: OrbFX, w: Dictionary, t: float) -> void:
	var d := ChannelData.KINDS.fire
	var off = maxf(_off(w), 0) / d.after
	if off >= 1: return
	var p := Channels.shut(w)
	var h: float = lerpf(d.wide[0], d.wide[1], p) * w.get("narrow", 1.0)
	var w0 := lerpf(4.5, 6.5, p)
	var L: float = maxf(w.end - HAND, 8)
	var a: Array = _ink("open", OPEN)
	var b: Array = _ink("shut", SHUT)
	var tone := func(i: int) -> Color: return a[i].lerp(b[i], smoothstep(.35, 1.0, p))
	var n := maxi(4, roundi(lerpf(11, 5, p) * sqrt(w.get("narrow", 1.0))))
	var from := 1 - pow(1 - off, 2.0)
	_strands(fx, w, t, n, h, w0, L * 1.03, _edge(w, CHAR), 1.8, {"from": from})
	for q in [[3, 1.0, 1.0, .20], [2, .9, .84, .34], [1, .74, .62, .42], [0, .5, .36, .5]]:
		var shrink: float = lerpf(q[2], q[2] * 1.12 if q[0] else .66, p)
		_strands(fx, w, t + q[0] * .13, n, h * lerpf(q[1], 1, p * .3), w0 * q[1], L * minf(shrink, 1.0), tone.call(q[0]), 0, {"from": from, "wild": q[3], "sway": .07})
	# loose flames that run on ahead, and sparks
	var many := roundi(lerpf(12, 5, p) * sqrt(w.get("narrow", 1.0)))
	for i in many:
		var q := fposmod(t * (1.6 + .5 * _rnd(i)) + _rnd(i + 20), 1.0)
		var v := _rnd(i * 7 + int(t * 1.6 + _rnd(i + 20)) * 13) * 2 - 1
		var u: Vector2 = w.way.rotated(v * (h + .04))
		var at := _hand(w) + u * L * (.5 + .58 * q)
		if off > 0 and q < from: continue
		_drop(fx, at, u.rotated(.35 * sin(t * 12 + i)), (17 - 10 * q) * lerpf(1, .6, p), (4.2 - 2.9 * q) * lerpf(1, .7, p), CHAR, tone.call(1 + i % 2))
	# shut, it breaks round the one it burns
	if p > .85 and off <= 0 and not w.rows.is_empty():
		var c: Vector2 = Channels.tip(w)
		for pass_ in 2:
			for i in 11:
				var q := fposmod(t * 3.1 + _rnd(i * 2), 1.0)
				var u := _dir(w.a + PI + ((i + .5) / 11.0 - .5) * 4.4 + .25 * sin(t * 13 + i * 2))
				var long := (9 + 15 * _rnd(i + 8)) * (.55 + .6 * q)
				var none := Color(0, 0, 0, 0)
				_drop(fx, c + u * (5 + long * .4 + 7 * q), u, long, 4.4 * (1 - .75 * q), none if pass_ else CHAR, tone.call(1 + i % 3) if pass_ else none)
		_dot(fx, c, 7 + 1.5 * sin(t * 30), tone.call(1))
		_dot(fx, c, 4.5, tone.call(0))


# ---- water

static func _river(fx: OrbFX, w: Dictionary, t: float) -> void:
	var d := ChannelData.KINDS.water
	var off = maxf(_off(w), 0) / d.after
	if off >= 1: return
	var ink := LanceFX.inks("water")
	var p := Channels.open(w)
	var slim: float = w.get("narrow", 1.0)
	var h: float = lerpf(d.wide[0], d.wide[1], p) * slim
	var w0: float = lerpf(d.thick[0], d.thick[1], p) + 2
	var L: float = maxf(w.end - HAND, 8)
	var from = off * off * (3 - 2 * off)
	var n := maxi(3, roundi(lerpf(3, 12, p) * sqrt(slim)))
	_strands(fx, w, t, n, h, w0, L * .95, _edge(w, DEEP), 1.9, {"from": from, "blunt": .22, "wild": .02, "sway": .02})
	_strands(fx, w, t, n, h, w0, L * .95, ink[3], 0, {"from": from, "blunt": .22, "wild": .02, "sway": .02})
	_strands(fx, w, t, n, h * .96, w0 * .8, L * .93, ink[2], 0, {"from": from, "blunt": .25, "wild": .08, "sway": .02})
	var hand := _hand(w)
	var side: Vector2 = w.way.orthogonal()
	var cuts: Array = w.get("cuts", [])
	var far := func(v: float) -> float: return L if cuts.is_empty() else minf(L, cuts[clampi(int((v + 1) / 2 * cuts.size()), 0, cuts.size() - 1)] - HAND)
	# streams within it, each at its own speed
	for i in roundi(lerpf(12, 34, p) * sqrt(slim)):
		var v := _rnd(i * 5 + 1) * 2 - 1
		var q := fposmod(t * (1.5 + .8 * _rnd(i + 7)) + _rnd(i * 3), 1.0)
		var long := .10 + .13 * _rnd(i + 2)
		var a := maxf(q * 1.15 - long, from)
		var b := minf(q * 1.15, .97)
		if b <= a: continue
		var u: Vector2 = w.way.rotated(v * h * .88)
		var R: float = far.call(v)
		var s: Vector2 = hand + side * v * w0 * .6
		fx.ribbon([s + u * R * a, s + u * R * lerpf(a, b, .35), s + u * R * lerpf(a, b, .7), s + u * R * b], [0.0, 1.1 + 1.2 * p * b, 1.3 + 1.6 * p * b, 0.0], ink[1] if i % 3 else ink[0])
	# foam: along its edges, and where it breaks
	for i in 18:
		var s := 1.0 if i % 2 else -1.0
		var q := fposmod(i / 18.0 + t * 1.1, 1.0)
		if q < from: continue
		_dot(fx, hand + w.way.rotated(s * h * 1.04) * far.call(s) * q + side * s * w0 * .9, 1.2 + 3.2 * q * _rnd(i * 3) * (.5 + p), ink[1] if i % 3 == 0 else ink[0])
	if off > .75: return
	var m := roundi(lerpf(9, 26, p) * sqrt(slim))
	for pass_ in 2:
		for i in m:
			var v := (i + .5) / m * 2 - 1
			var r = (4.8 + 4.4 * _rnd(i + 3) + 1.5 * sin(t * 15 + i * 2)) * (1 - off)
			var at: Vector2 = hand + w.way.rotated(v * h * 1.02) * (far.call(v) * (1 - .07 * p) + 3 * sin(t * 12 + i * 2) - 5) + side * v * w0 * 1.1
			_dot(fx, at, r + (1.5 if pass_ == 0 else 0.0), (ink[3] if pass_ == 0 else ink[0] if i % 3 else ink[1]))
	# what flies off
	for i in 8:
		var q := fposmod(t * 2.4 + _rnd(i), 1.0)
		var v := _rnd(i + int(t * 2.4 + _rnd(i)) * 11) * 2 - 1
		var at: Vector2 = hand + w.way.rotated(v * (h + .1 + .5 * (1 - p) * q)) * (far.call(clampf(v, -1, 1)) + 20 * q)
		_dot(fx, at, 3.0 * (1 - q) + 1, ink[3])
		_dot(fx, at, 3.0 * (1 - q), ink[0])


static func _wet(fx: OrbFX, w: Dictionary) -> void:
	var h: float = lerpf(.028, .46, Channels.open(w))
	var a := .3 * (1 - smoothstep(.2, 1.0, _off(w) / ChannelData.KINDS.water.after))
	_strands(fx, w, 0.0, 9, h, 7, maxf(w.end - HAND, 8), Color(.16, .26, .3, a / 2), 0, {"blunt": .4, "wild": .3})


# ---- earth

## A block of rock that heaves up: its top, its sides falling away to the lower right.
static func _stone(fx: OrbFX, p: Vector2, k: float, up: float, sd: int, ink: Array) -> void:
	if up <= .03: return
	k *= .6 + .5 * up
	var foot := []
	var head := []
	for i in 6:
		var u := _dir(i * TAU / 6 + sd * 1.7 + .35 * (_rnd(sd + i) - .5)) * k * (.86 + .26 * _rnd(sd * 3 + i))
		foot.append(p + u * 1.06 + Vector2.ONE * k * .12)
		head.append(p + u * .72 - Vector2.ONE * k * .12)
	for i in 6:
		var u: Vector2 = (foot[i] - p).normalized() * 1.7
		fx._plain([p, foot[i] + u, foot[(i + 1) % 6] + (foot[(i + 1) % 6] - p).normalized() * 1.7], LanceFX.OUT)
	for i in 6:
		var m := (i + 1) % 6
		var way: Vector2 = ((foot[i] + foot[m]) / 2 - p).normalized()
		var lit := way.dot(Vector2(-.6, -.8))
		fx._plain([foot[i], foot[m], head[m], head[i]], ink[1] if lit > .45 else ink[2] if lit > -.35 else ink[3])
	for i in range(1, 5): fx._plain([head[0], head[i], head[i + 1]], ink[1] if i > 2 else ink[0].lerp(ink[1], .3))


static func _furrow(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var path: Array = s.path
	if path.size() < 5 or path[0].distance_to(path[-1]) < 14: return
	var ink := _ink("loam", LOAM)
	var off := maxf(_off(w), 0) / ChannelData.KINDS.earth.after
	var lv := 1 - off * off
	var n := path.size()
	var pulse := func(u: float) -> float:
		var c := fposmod(u * 2 - t * 1.7, 1.0) - .5
		return exp(-c * c * 40) * lv
	# the turned earth, which stays a while
	fx.ribbon(path, range(n).map(func(i): return (10.5 + 2.4 * sin(i * 1.9 + w.seed)) * minf(1, i * .4 + .3) * minf(1, (n - 1 - i) * .3 + .4)), Color(.25, .18, .09, .55 * minf(1, (1 - off) * 1.6)))
	if lv <= .04: return
	var bump := []
	for i in range(1, n - 1):
		for j in 2:
			var u := (i + j * .5) / (n - 1.0)
			var a: Vector2 = path[i].lerp(path[i + 1], j * .5)
			var side: Vector2 = path[i - 1].direction_to(path[i + 1]).orthogonal()
			var k: int = i * 2 + j
			bump.append([a + side * (2.4 if k % 2 else -2.4) - Vector2(0, 2.5 * pulse.call(u)), (4.6 + 4.6 * _rnd(k * 3 + 1)) * lv * (.84 + .5 * pulse.call(u)) * minf(1, .4 + i * .15), k])
	for b in bump: _dot(fx, b[0] + Vector2(3, 5) * lv, b[1] * 1.05, Color(.05, .04, .02, .28))
	for b in bump: _dot(fx, b[0], b[1] + 1.7, _edge(w, Color("#2a1b10")))
	for b in bump: _dot(fx, b[0], b[1], ink[3])
	for b in bump: _dot(fx, b[0] - Vector2(1, 1.5) * lv, b[1] * .76, ink[2])
	for b in bump: if b[2] % 2: _dot(fx, b[0] - Vector2(2.4, 3) * lv, b[1] * .36, ink[1])
	# the crack along its back
	var pts := []
	var wide := []
	for i in range(1, n - 1):
		pts.append(path[i] + path[i - 1].direction_to(path[i + 1]).orthogonal() * (2.6 if i % 2 else -2.6) * (.5 + .5 * _rnd(i)))
		wide.append((.9 + 2.2 * pulse.call(i / (n - 1.0))) * lv)
	fx.ribbon(pts, wide, Color("#1c110a"))
	# little stones all along it, that peep out and go under
	for i in 8:
		var j := 2 + i * (n - 4) / 8
		var q := fposmod(t * 1.5 + _rnd(i), 1.0)
		_stone(fx, path[j] + Vector2(_rnd(i + 5) - .5, _rnd(i + 9) - .5) * 12, 5.6, sin(q * PI) * lv, i + 2, ink)
	# the ground that boils under whoever it has
	if s.has("ring") or not s.there and off <= 0: return
	var c: Vector2 = path[-1]
	var r := 0.0
	if s.on != null and is_instance_valid(s.on): r = s.on.r
	r = maxf(24, r + 16) * lv
	var rim := func(z: float, ph: float) -> Array:
		return range(30).map(func(i):
			var a: float = i * TAU / 30
			return c + _dir(a) * r * z * (1 + .07 * sin(a * 3 + t * 4 + ph) + .05 * sin(a * 5 - t * 5) + .04 * sin(a * 8 + t * 7)))
	for q in [[1.14, _edge(w, Color("#2a1b10"))], [1.07, Color("#4a321e")], [.95, PIT]]:
		var e: Array = rim.call(q[0], 0.0)
		for i in 30: fx._plain([c, e[i], e[(i + 1) % 30]], q[1])
	# it wells up in the middle, rolls out and goes under at the edge
	var balls := []
	for i in 17:
		var x: float = t * .75 + i / 17.0
		var m := floori(x)
		var f := x - m
		balls.append([f, c + _dir(i * 2.4 + m * 1.9) * r * (.08 + .78 * pow(f, .8)), r * (.17 + .12 * _rnd(i + m * 3)) * pow(sin(PI * clampf(f * .96 + .02, 0, 1)), .55), i + m * 17])
	balls.sort_custom(func(a, b): return a[0] > b[0])
	for b in balls:
		_dot(fx, b[1], b[2] * 1.2, PIT)
		_dot(fx, b[1], b[2], ink[3])
		_dot(fx, b[1] - Vector2.ONE * b[2] * .14, b[2] * .76, ink[2] if b[0] < .65 else Color("#6a4729"))
		if b[0] < .55: _dot(fx, b[1] - Vector2.ONE * b[2] * .27, b[2] * .36, ink[1])


static func _stones(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := _ink("loam", LOAM)
	for m in w.marks:
		if m.k != "trip": continue
		var q: float = (Run.time - m.t) / m.life
		for i in 11:
			var u := _dir(i * TAU / 11 + m.t)
			fx._bit(m.p + u * (m.r * .6 + 26 * (1 - pow(1 - q, 2.4)) * (.5 + .5 * _rnd(i))), 4.4 * (1 - q * q), i + q * 6, ink[i % 3], true)
	if not s.there or s.path.is_empty(): return
	var off := maxf(_off(w), 0) / ChannelData.KINDS.earth.after
	var lv := clampf(1 - off * 2.2, 0, 1)
	if lv <= 0: return
	var r := 16.0
	if s.on != null and is_instance_valid(s.on): r = s.on.r
	# six a second, each on its own side of it: most of them at its feet, so that it can still be seen
	for i in 7:
		var x: float = t * .86 + i / 7.0
		var m := floori(x)
		var f := x - m
		var a := i * 2.4 + m * 1.3
		var at: Vector2 = s.path[-1] + _dir(a) * (r + 3 + 7 * _rnd(i + m * 3))
		var up := pow(sin(PI * clampf(f * 1.35, 0, 1)), .7) * float(f < .74) * lv
		_dot(fx, at + Vector2(4, 6) * up, 6.5 * up, Color(.05, .04, .02, .3))
		_stone(fx, at - Vector2(0, 6) * up, 6.2 + 3 * _rnd(i + m), up, i + m * 7, ink)
	for i in 9:
		var x: float = t * 1.9 + _rnd(i)
		var f := x - floorf(x)
		var a := _rnd(i + floori(x) * 7) * TAU
		fx._bit(s.path[-1] + _dir(a) * (r + 12) * (.4 + .6 * _rnd(i * 3 + floori(x))) - Vector2(0, 9 * sin(PI * f)), 2.4 * sin(PI * f) * lv, i + f * 5, ink[i % 3], true)


# ---- wind

static func _axis(w: Dictionary) -> Array:
	if ChannelSeekFX.has(w): return range(33).map(func(i): return ChannelSeeker.at(w.arms[0], HAND + (w.arms[0].len - HAND) * i / 32.0))
	var a: Vector2 = w.o + w.way * HAND
	var b: Vector2 = w.s.tip
	var c: Vector2 = w.o + w.way * w.o.distance_to(b) * .55
	return range(33).map(func(i):
		var u: float = i / 32.0
		return a.lerp(c, u).lerp(c.lerp(b, u), u))


static func _bore(w: Dictionary, u: float, t: float) -> float: return (3 + 25 * pow(u, 1.35)) * minf(1, .4 + w.t * 2) * (1 + .09 * sin(u * 9 - t * 12))


## Bands wound along it: those behind go under whoever turns at its tip, those before go over.
static func _whirl(fx: OrbFX, w: Dictionary, t: float, over: bool) -> void:
	var off := maxf(_off(w), 0) / .3
	var ax := _axis(w)
	if ax[0].distance_to(ax[-1]) < 10: return
	var ink := _ink("air", AIR)
	var al := 1 - off
	var n := ax.size()
	if not over:
		fx.ribbon(ax.map(func(q): return q + Vector2(8, 14)), range(n).map(func(i): return _bore(w, i / (n - 1.0), t) * .8 * minf(1, sqrt((n - 1.0 - i) / n) * 2.6)), Color(.05, .04, .02, .17 * al))
		fx.ribbon(ax, range(n).map(func(i): return _bore(w, i / (n - 1.0), t) * minf(1, sqrt((n - 1.0 - i) / n) * 3.2)), Color(.91, .94, .95, .20 * al))
	for j in 5:
		var run := []
		var wide := []
		var m := 58
		for i in m + 1:
			var u := i / float(m)
			var f := u * TAU * (1.9 + .2 * (j % 3)) + j * TAU / 5 - t * 13
			var front := sin(f) >= 0
			if front == over:
				var k: float = u * (n - 1)
				var p: Vector2 = ax[int(k)].lerp(ax[mini(int(k) + 1, n - 1)], k - int(k))
				var way: Vector2 = ax[maxi(int(k) - 1, 0)].direction_to(ax[mini(int(k) + 1, n - 1)])
				var r := _bore(w, u, t) * (1 - .09 * (j % 2)) * (1 + off * .8)
				run.append(p + way.orthogonal() * cos(f) * r - way * sin(f) * r * .42)
				wide.append((1.0 + 2.7 * u) * al)
			if (front != over or i == m) and not run.is_empty():
				_band(fx, run, wide, ink, over, j)
				run = []
				wide = []
	# its mouth: two rings that turn, open in one place
	var tip: Vector2 = ax[-1]
	var way: Vector2 = ax[-3].direction_to(tip)
	for q in [[1.06, 0.0], [.72, 2.4]]:
		var run := []
		for i in 25:
			var f: float = q[1] - t * 10 + i / 24.0 * 5.2
			if (sin(f) >= 0) == over: run.append(tip + way.orthogonal() * cos(f) * _bore(w, 1, t) * q[0] - way * sin(f) * _bore(w, 1, t) * q[0] * .46)
			elif run.size() > 3:
				_band(fx, run, run.map(func(_x): return 2.6 * al), ink, over, 0)
				run = []
			else: run = []
		if run.size() > 3: _band(fx, run, run.map(func(_x): return 2.6 * al), ink, over, 0)


static func _band(fx: OrbFX, run: Array, wide: Array, ink: Array, over: bool, j: int) -> void:
	var n := run.size()
	if n < 4: return
	var ws := range(n).map(func(i): return wide[i] * minf(1, minf(i, n - 1 - i) / (n * .28) + .04))
	fx.ribbon(run, ws.map(func(x): return x + .8 if x > .15 else x), Color(ink[3], .75 if over else .6))
	fx.ribbon(run, ws, ink[2] if not over else ink[1] if j % 2 else ink[0])


static func _gale(fx: OrbFX, w: Dictionary, t: float) -> void:
	if _off(w) < .3: _whirl(fx, w, t, true)
	if w.ended < 0 or not w.s.has("flown"): return
	# (the trail of each one it threw)
	var q := _off(w) / ChannelData.KINDS.wind.after
	var ink := _ink("air", AIR)
	for e in w.s.flown:
		if not is_instance_valid(e): continue
		var v := Vector2(e.kx, e.ky)
		if v.length() < 60: continue
		var u := v.normalized()
		for s in [-8.0, 1.0, 9.0]:
			var L := minf(62, v.length() * .11) * (1 - absf(s) / 30)
			var pts := range(8).map(func(i): return e.position - u * (e.r * .7 + L * i / 7.0) + u.orthogonal() * (s + 1.6 * sin(i * .8 + t * 16 + s)) * (1 - .04 * i))
			fx.ribbon(pts, range(8).map(func(i): return 2.9 * (1 - i / 7.0) * (1 - q)), ink[3])
			fx.ribbon(pts, range(8).map(func(i): return 1.9 * (1 - i / 7.0) * (1 - q)), ink[0])


# ---- lightning

static func _scorch(fx: OrbFX, w: Dictionary, _t: float) -> void:
	if w.s.on.is_empty() or not is_instance_valid(w.s.on[0]): return
	var e: Enemy = w.s.on[0]
	var k: float = [1.0, .7, .5, .35][w.s.on.size() - 1] * minf(1, w.t * 2.5)
	for i in 11:
		var u := _dir(i * TAU / 11 + .3)
		fx._plain([e.position + u.orthogonal() * 5, e.position + u * (e.r + 20) * (.75 + .35 * _rnd(i)), e.position - u.orthogonal() * 5], Color(.14, .09, .03, .42 * k))


static func _current(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := LanceFX.inks("lightning")
	var edge := _edge(w, Color("#6e4a08"))
	var st := int(t * 15)
	var on: Array = w.s.on
	var hand := _hand(w)
	if on.is_empty():
		# (nobody: it feels about, and goes out)
		for i in 2: fx.bolt(hand, w.o + w.way.rotated((_rnd(st + i) - .5) * .3) * maxf(w.end * (.6 + .3 * _rnd(st * 3 + i)), 24), 2.0, st * 7 + i, ink, edge)
		return
	var n := on.size()
	var k: float = [1.0, .74, .58, .46][n - 1]
	for i in range(n - 1, -1, -1):
		var e = on[i]
		if not is_instance_valid(e): continue
		var a: Vector2 = hand if i == 0 else on[w.s.from[i]].position
		if i > 0: a += a.direction_to(e.position) * on[w.s.from[i]].r * .8
		var b: Vector2 = e.position - a.direction_to(e.position) * e.r * .5
		var wide: float = 4.6 * k + .8 if i == 0 else 2.5 * k + .7
		fx.bolt(a, b, wide, st * 3 + i * 40, ink, edge, false)
		var L := a.distance_to(b)
		for j in (3 if i == 0 else 1):
			var m := a.lerp(b, .2 + .25 * j + .15 * _rnd(st + j))
			fx.bolt(m, m + a.direction_to(b).rotated((.8 if _rnd(st + j + i) > .5 else -.8) + .3 * _rnd(st * 5 + j)) * minf(12 + 14 * _rnd(st + j * 3), L * .4), wide * .4, st * 5 + j, ink, edge)
		_cage(fx, e, i, k, st, ink, edge)
	_dot(fx, hand, 4.6 + _rnd(st), edge)
	_dot(fx, hand, 3.6 + _rnd(st), ink[0])


## Sparks that crawl over the i-th; round the one that is nailed, a cage.
static func _cage(fx: OrbFX, e: Enemy, i: int, k: float, st: int, ink: Array, edge: Color) -> void:
	var m := 5 if i == 0 else 2
	for j in m:
		var from := j * TAU / m + st * (.6 if i == 0 else 1.7) + i
		var pts := range(6).map(func(q): return e.position + _dir(from + q * (.2 if i == 0 else .3)) * (e.r + (7.0 if q % 2 else 1.5) + 2.5 * _rnd(st + j + q)))
		var ws := [.2, 1.0, 1.0, 1.0, 1.0, .2].map(func(x): return x * (1.7 * k + .5))
		fx.ribbon(pts, ws.map(func(x): return x + 1.0), edge)
		fx.ribbon(pts, ws, ink[1])
		fx.ribbon(pts, ws.map(func(x): return x * .45), ink[0])


# ---- steel

static func _drill(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := LanceFX.inks("steel")
	var gold := _ink("gold", LanceFX.GOLD)
	var off := maxf(_off(w), 0) / ChannelData.KINDS.steel.after
	var g := Channels.grown(w)
	var way: Vector2 = w.way
	var o := way.orthogonal()
	if o.dot(Vector2(-.6, -.8)) < 0: o = -o      # (the side the light comes from)
	var from: Vector2 = w.o + way * (HAND + 2)
	var L: float = maxf(w.end - HAND - 2, 18)
	# it is transmuted out of your hand: a circle, an instant
	if w.t < .55 and w.ended < 0:
		var q: float = w.t / .55
		for r in [[19, 1.6], [13, 1.0]]: fx.ring(from, r[0] * minf(1, q * 4) + q * 5, r[1] * 2 * (1 - q), gold[1])
		for i in 3: fx.ribbon([from + _dir(i * TAU / 3 + q * 2) * 15, from + _dir((i + 1) * TAU / 3 + q * 2) * 15], [1.0 - q, 1.0 - q], gold[0])
	# (let go, it breaks up into slivers that fall where it was)
	if off > 0:
		for i in 16:
			var u := _rnd(i * 3)
			var p := from + way * L * u + o * (_rnd(i * 5) - .5) * 2 * Channels.girth(w) * (1 - u) + _dir(_rnd(i) * TAU) * 20 * off
			var a = w.a + (_rnd(i * 7) - .5) * 2 + off * 4 * (1 if i % 2 else -1)
			_flake(fx, p, _dir(a), (10 * (1 - off) + 1.5) * (1 - off), 4.4 * (1 - off) + .8 * (1 - off), LanceFX.OUT)
			_flake(fx, p, _dir(a), 9 * (1 - off), 3.4 * (1 - off), gold[1] if i % 5 == 0 else ink[i % 3])
		return
	var W := Channels.girth(w) * minf(1, w.t * 7)
	var grow := minf(1, w.t * 6)
	L *= grow
	var fast := lerpf(1.6, 4.4, g)
	var turns: float = lerpf(6, 4.5, g) * maxf(1, L / 135)
	var spin: float = w.s.g * fast + t * 1.2
	# half its width there, stepped where each thread ends
	var half := func(u: float) -> float:
		var body := W * minf(1, u / .13 + .2) * pow(1 - clampf((u - .13) / .87, 0, 1), .82)
		return body * (1 - .16 * fposmod(u * turns - spin, 1.0) * float(u > .15)) + .4
	var pts := []
	var ws := []
	for i in 49:
		pts.append(from + way * L * i / 48.0)
		ws.append(half.call(i / 48.0))
	fx.ribbon(pts.map(func(q): return q + Vector2(5, 8)), ws, Color(.05, .04, .06, .26))
	fx.ribbon([from - way * 2] + pts + [from + way * (L + 3)], [0.0] + ws.map(func(x): return x + 1.9) + [0.0], _edge(w, LanceFX.OUT))
	fx.ribbon(pts, ws, ink[2])
	# its dark side and its light one
	for q in [[-.66, .34, ink[3]], [.42, .3, ink[1]], [.62, .1, ink[0]]]:
		fx.ribbon(range(49).map(func(i): return pts[i] + o * ws[i] * q[0]), ws.map(func(x): return x * q[1]), q[2])
	# the threads, that run toward its base as it turns
	for i in int(turns) + 2:
		var u: float = (i + fposmod(spin, 1.0)) / turns
		if u < .16 or u > .97: continue
		var line := []
		for j in 9:
			var v := j / 4.0 - 1
			var x: float = clampf(u + .055 * v + .035 * (1 - v * v), .14, .99)
			line.append(from + way * L * x - o * half.call(x) * v * .97)
		fx.ribbon(line, line.map(func(_x): return 1.5 + W * .055), Color(ink[3].darkened(.35)))
		fx.ribbon(line.map(func(q): return q + way * (2.2 + W * .07)), range(9).map(func(j): return (.7 + W * .03) * (1.0 if j < 6 else .4)), ink[0])
	# its base, of gold
	for i in 6:
		var u0 := .17 * i / 6.0
		var u1 := .17 * (i + 1) / 6.0
		var a := from + way * L * u0
		var b := from + way * L * u1
		for q in [[-1.0, -.38, 2], [-.38, .34, 1], [.34, .74, 0], [.74, 1.0, 1]]:
			fx._plain([a + o * half.call(u0) * q[0], a + o * half.call(u0) * q[1], b + o * half.call(u1) * q[1], b + o * half.call(u1) * q[0]], gold[q[2]])
	fx.ribbon([from + way * L * .17 - o * half.call(.17), from + way * L * .17 + o * half.call(.17)], [1.4, 1.4], LanceFX.OUT)
	# sparks where it bites
	if not w.rows.is_empty():
		var c: Vector2 = Channels.tip(w) if s.out <= 0 else (s.on.position if is_instance_valid(s.on) else Channels.tip(w))
		for i in roundi(lerpf(8, 18, g)):
			var x: float = t * (3 + _rnd(i)) + _rnd(i * 3)
			var q := x - floorf(x)
			var a: float = w.a + PI + (_rnd(i + floori(x) * 7) - .5) * 3.6
			var far := (8 + lerpf(22, 40, g) * _rnd(i * 5 + floori(x))) * (1 - pow(1 - q, 2.0))
			_flake(fx, c + _dir(a) * far, _dir(a), 5.5 * (1 - q) + .8, 1.5 * (1 - q) + .7, LanceFX.OUT)
			_flake(fx, c + _dir(a) * far, _dir(a), 5.5 * (1 - q), 1.5 * (1 - q), gold[0] if i % 3 else ink[0])
	if not w.has("bare"): _pierces(fx, w)


## Where it has gone through somebody.
static func _pierces(fx: OrbFX, w: Dictionary) -> void:
	var ink := LanceFX.inks("steel")
	var gold := _ink("gold", LanceFX.GOLD)
	for m in w.marks:
		if m.k != "pierce": continue
		var way := _dir(m.a)
		var q: float = (Run.time - m.t) / m.life
		fx.bits(m.p + way * m.r, q, 16, 62, 6, ink, {"seed": int(m.t * 10) % 97, "ang": m.a}, .9, 1.8)
		if q < .3: for i in 9: _flake(fx, m.p + way * m.r, _dir(m.a + (i - 4) * .3), 34 * (1 - q * 2), 3.2 * (1 - q * 3), gold[0] if i % 2 else ink[0])


# ---- plant

## One root from a to b, seen from `k0` to `k` of its way: winding, thick at its foot, down to a thread. `green`: how far it has turned to bramble.
static func _root(fx: OrbFX, a: Vector2, b: Vector2, k: float, bend: float, sd: int, thick: float, green: float, al: float, t: float, w: Dictionary) -> void:
	var L := a.distance_to(b)
	if k <= .02 or L < 5: return
	var ink := _ink("root", ROOT)
	var leaf := LanceFX.inks("plant")
	var way := a.direction_to(b)
	var side := way.orthogonal()
	var n := clampi(int(L * k / 9), 4, 30)
	var pts := []
	var ws := []
	for i in n + 1:
		var u := k * i / n
		pts.append(a + way * L * u + side * (sin(u * PI) * bend + sin(u * L / 15 + sd) * 4.4 * minf(1, u * 6) * minf(1, (1 - u) * 5 + .15) + .7 * sin(t * 5 + i + sd)))
		ws.append(thick * lerpf(1, .6, u) * clampf((1 - float(i) / n) * 5 + (.12 if k < 1 else .7), 0, 1))
	fx.ribbon(pts.map(func(q): return q + Vector2(2, 3)), ws, Color(.05, .04, .02, .25 * al))
	fx.ribbon(pts, ws.map(func(x): return x + 1.5), Color(_edge(w, BARK), al))
	fx.ribbon(pts, ws, Color(ink[2].lerp(leaf[2], green), al))
	fx.ribbon(pts.map(func(q): return q - Vector2(.4, .6)), ws.map(func(x): return x * .62), Color(ink[1].lerp(leaf[1], green), al))
	fx.ribbon(pts.map(func(q): return q - Vector2(.8, 1.1)), ws.map(func(x): return x * .2), Color(ink[0].lerp(leaf[0], green), al))
	# leaves, and once it is bramble its thorns
	for i in range(2, n, 3):
		var out := 1.0 if (i / 3) % 2 else -1.0
		var d: Vector2 = pts[i - 1].direction_to(pts[i]).rotated(1.0 * out)
		if green < .5 or i % 2: NovaFX._frond(fx, pts[i] + d * ws[i], d.angle(), (6 + 3 * _rnd(sd + i)) * (.8 + .4 * green), leaf, al)
		if green > .2:
			fx.ribbon([pts[i], pts[i] - d * (6 + 5 * green)], [2.6 * green, 0.0], Color(BARK, al))
			fx.ribbon([pts[i], pts[i] - d * (5 + 5 * green)], [1.6 * green, 0.0], Color(Color("#f3f0b8"), al))
	# crumbs of earth where it opens its way
	if k < 1 and green <= 0:
		for i in 4:
			var q := fposmod(t * 2.3 + i / 4.0, 1.0)
			fx._bit(pts[-1] + _dir(way.angle() + (i - 1.5) * .9) * 10 * q, 2.6 * (1 - q), i, _ink("loam", LOAM)[i % 3], true)


static func _roots(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var d := ChannelData.KINDS.plant
	var off := _off(w)
	var feet: Vector2 = s.feet
	var sinks := 1.0
	if off >= 0:
		# (they come back to where you are now; from too far, they go under)
		var far: float = Run.P.position.distance_to(s.feet)
		if w.has("at"): pass
		elif far < 5 * ChannelData.SQ: feet = s.feet.lerp(Run.P.position, smoothstep(0, d.back, off - s.get("held", 0.0) + d.gap * .6))
		elif s.has("held"): sinks = 1 - smoothstep(s.held, s.held + .3, off)
	var L: float = s.L * (1.0 if off < 0 else maxf(0, 1 - off / .3))
	if L > 4:
		for i in 7:
			var leg: Array = Channels.legs(w)[i]
			var far := minf(L * leg[1], w.full)
			_root(fx, feet, feet + _dir(s.a + leg[0]) * far * 1.0, .99, leg[2] * far / 200, w.seed + i, 2.6, 0, 1, t, w)
	var green := 0.0 if off < 0 else smoothstep(0, .09, off)
	for h in s.net:
		var foot: Vector2 = feet if h.from == null else h.from.p
		var k: float = 1.0 if off < 0 else 1 - smoothstep(h.free, h.free + d.back, off) if h.free >= 0 else 0.0
		if h.has("gone") and off < 0: k = 1.0
		if h.has("arm") and h.from == null:
			ChannelSeekFX.sought(fx, w, h, k, green, sinks, t)
			continue
		for i in 3:
			var q: float = minf(1, (Run.time - h.at) / (.12 + .13 * i) + (.4 if h.from != null else .7))
			_root(fx, foot, h.p + _dir(i * 2.1 + h.seed) * h.r * .4, k * q, [0, 13, -15][i] * minf(1, foot.distance_to(h.p) / 120), h.seed + i * 5, [3.6, 2.7, 2.4][i] * (1 + .25 * green), green, sinks, t, w)
	if off < 0: for a in s.get("runs", []): ChannelSeekFX.running(fx, w, a, t)
	if s.next != null and is_instance_valid(s.next.e):
		for i in 2: _root(fx, s.next.from.p, s.next.e.position, clampf(s.next.q * (1 - .14 * i), 0, .97), [6, -9][i], s.next.seed + i, 2.6, 0, 1, t, w)


static func _coils(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var off := _off(w)
	var leaf := LanceFX.inks("plant")
	var ink := _ink("root", ROOT)
	var green := 0.0 if off < 0 else smoothstep(0, .09, off)
	for h in s.net:
		if h.has("gone") or (off >= 0 and off > h.free): continue
		var k := minf(1, (Run.time - h.at) / .35)
		for j in 3:
			var pts := []
			var ws := []
			for i in 21:
				var u := i / 20.0
				pts.append(h.p + _dir(h.seed + j * 2.1 + u * k * TAU * .82 + .12 * sin(t * 2.4 + j)) * (h.r + 7 - j * 3.1 + 1.5 * sin(u * 9 + j)))
				ws.append((2.0 - .35 * j) * sin(PI * clampf(u * .92 + .06, 0, 1)) + .25)
			fx.ribbon(pts, ws.map(func(x): return x + 1.2), BARK)
			fx.ribbon(pts, ws, ink[2 if j else 1].lerp(leaf[2 if j else 1], green))
			if green > 0:
				for i in range(2, 20, 3):
					var u: Vector2 = h.p.direction_to(pts[i]) * (1 if i % 2 else -1)
					fx.ribbon([pts[i], pts[i] + u * 9 * green], [2.6, 0.0], BARK)
					fx.ribbon([pts[i], pts[i] + u * 8 * green], [1.6, 0.0], Color("#f3f0b8"))
			elif j == 0 and k > .7: for i in [5, 13]: NovaFX._frond(fx, pts[i], h.p.angle_to_point(pts[i]) + .8, 8, leaf, 1)
	for m in w.marks:
		var q: float = (Run.time - m.t) / m.life
		fx.bits(m.p, q, 14, m.r + 26, 4.6, leaf if m.k == "thorns" else ink, {"seed": int(m.t * 7) % 89, "ang": 0.0}, PI, 1.7)


# ---- frost

static func _breath(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := LanceFX.inks("frost")
	var rim := _edge(w, Color("#2c5a80"))
	var off := maxf(_off(w), 0) / ChannelData.KINDS.frost.after
	var L: float = maxf(w.end - HAND, 8)
	var hand := _hand(w)
	if off < .8:
		var from := off * 1.25
		_puffs(fx, w, t, hand, w.way, L, from, ink, rim, 1.0)
		# (its cloud, at the end)
		var c: Vector2 = Channels.tip(w)
		for pass_ in 3:
			for i in 9:
				var a := i * 2.4 + t * .5 * (1 if i % 2 else -1)
				var r := (9 + 5 * _rnd(i) + 1.6 * sin(t * 5 + i)) * (1 - off)
				var p = c + _dir(a) * (6 + 20 * _rnd(i * 3 + 1)) + w.way * 4
				_dot(fx, p, r + 1.6 if pass_ == 0 else r if pass_ == 1 else r * .6, Color(rim, .5) if pass_ == 0 else Color(ink[1], .62) if pass_ == 1 else Color(ink[0], .7))
		_slivers(fx, w, t, hand, w.way, L, from, 24, 1.0, ink, 5.0)
	if w.has("bare"): return
	for j in s.jets:
		_puffs(fx, w, t + j.L, j.p, j.way, j.L, 0, ink, rim, .62)
		_slivers(fx, w, t, j.p, j.way, j.L, 0, 9, .8, ink, 3.0)
	_frozen(fx, w)


## Frost that grows on whoever is being chilled, like the petals of a flower; and the blocks of ice.
static func _frozen(fx: OrbFX, w: Dictionary) -> void:
	var s: Dictionary = w.s
	var ink := LanceFX.inks("frost")
	var off := maxf(_off(w), 0) / ChannelData.KINDS.frost.after
	for e in s.cold:
		if not is_instance_valid(e) or e.hp <= 0 or s.cold[e] < .1 or off > 0: continue
		var k: float = s.cold[e] / ChannelData.KINDS.frost.freezes
		for i in 9:
			var a: float = i * TAU / 9 + e.get_instance_id() % 7
			var long: float = (4 + 9 * k) * (.6 + .7 * _rnd(i))
			NovaFX._shard(fx, e.position + _dir(a) * (e.r + long * .55), a + (_rnd(i * 3) - .5) * .5, long, 1.8 + 1.9 * k, ink, 1)
	for b in s.ice:
		var q := minf(1, (Run.time - b.t) / .16)
		var crack := clampf((Run.time - b.till + .6) / .6, 0, 1)
		NovaFX._coffin(fx, b.p, b.r, q, b.a, crack, b.seed, ink)
	for m in w.marks:
		var x: float = (Run.time - m.t) / m.life
		for i in 18:
			var a := i * TAU / 18 + _rnd(m.seed + i) * .3
			NovaFX._shard(fx, m.p + _dir(a) * (m.r * .6 + 42 * (.4 + .6 * _rnd(m.seed * 3 + i)) * (1 - pow(1 - x, 2.4))), a + x * 3 * (1 if i % 2 else -1), 9 * (1 - x * x), 2.9 * (1 - x * x), ink, 1)


## Cold smoke that rolls along and swells.
static func _puffs(fx: OrbFX, w: Dictionary, t: float, from: Vector2, way: Vector2, L: float, gone: float, ink: Array, rim: Color, size: float) -> void:
	var n := clampi(int(L / 11), 4, 22)
	var side := way.orthogonal()
	var all := []
	for i in n:
		var x: float = t * 1.5 + i / float(n)
		var q := x - floorf(x)
		if q < gone: continue
		var v := _rnd(i * 5 + floori(x) * 3 + w.seed) * 2 - 1
		all.append([from + way * L * q + side * v * (2 + 11 * q) * size, (3 + 9.5 * q) * size * minf(1, (1 - q) * 6 + .3)])
	for q in all: _dot(fx, q[0], q[1] + 1.5, Color(rim, .5))
	for q in all: _dot(fx, q[0], q[1], Color(ink[2], .75))
	for q in all: _dot(fx, q[0] - Vector2(1, 1.4) * size, q[1] * .7, Color(ink[1], .85))
	fx.ribbon([from, from + way * L * .35, from + way * L * .75], [1.6 * size, 3.4 * size, 0.0], ink[0] if gone <= 0 else Color(ink[0], 0))


static func _slivers(fx: OrbFX, w: Dictionary, t: float, from: Vector2, way: Vector2, L: float, gone: float, n: int, size: float, ink: Array, spread: float) -> void:
	for i in n:
		var x: float = t * (1.9 + .8 * _rnd(i)) + _rnd(i * 3)
		var q := x - floorf(x)
		if q < gone: continue
		var v := _rnd(i * 7 + floori(x) * 5 + w.seed) * 2 - 1
		var u := way.rotated(v * .05 * spread / 3)
		NovaFX._shard(fx, from + u * L * q + way.orthogonal() * v * (2 + 8 * q) * size, u.angle(), (7 + 8 * _rnd(i * 11)) * size * minf(1, q * 6 + .3), (1.5 + 1.4 * _rnd(i)) * size, ink, 1)


# ---- sand

static func _ring(ring: Array, c: Vector2, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := mini(ring.size(), 40)
	for i in n: out.append(c + (ring[i * ring.size() / n] - c) * k)
	return out


static func _strip(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var s: Dictionary = w.s
	var ink := _ink("dune", DUNE)
	for l in [s.old, s.pts]:
		# (cut where it was lifted)
		var run := []
		for i in l.size() + 1:
			if i < l.size() and (run.is_empty() or run[-1].p.distance_to(l[i].p) < 30):
				run.append(l[i])
				continue
			_ridge(fx, run, ink, w)
			run = [l[i]] if i < l.size() else []
	if s.get("closing") != null: for l in ChannelSeeker.ends(w): _ridge(fx, l.map(func(p): return {"p": p, "t": Run.time - .4}), ink, w)
	if s.shut != null: _hollow(fx, s.shut.ring, s.shut.c, minf(1, (Run.time - s.shut.t) / .3), 1.0, ink, w)
	for m in w.marks: if m.k == "crush": _hollow(fx, m.ring, m.p, lerpf(1, .86, minf(1, (Run.time - m.t) / .2)), 1 - smoothstep(.35, 1.0, (Run.time - m.t) / m.life), ink, w)


static func _ridge(fx: OrbFX, run: Array, ink: Array, w: Dictionary) -> void:
	if run.size() < 2: return
	var pts := run.map(func(q): return q.p)
	var last: float = ChannelData.KINDS.sand.lasts
	var ws := range(run.size()).map(func(i):
		var old: float = Run.time - run[i].t
		return (11.5 + 2.2 * sin(run[i].p.x * .07 + run[i].p.y * .05) + .9 * sin(run[i].p.x * .16 - run[i].p.y * .13)) * minf(1, .25 + old * 6) * (1 - smoothstep(last - .9, last, old)))
	fx.ribbon(pts.map(func(q): return q + Vector2(3, 5)), ws, Color(.05, .04, .02, .24))
	fx.ribbon(pts, ws.map(func(x): return x + 1.6 if x > .5 else x), _edge(w, Color("#6d4c26")))
	fx.ribbon(pts, ws, ink[3])
	fx.ribbon(pts.map(func(q): return q - Vector2(.8, 1.4)), ws.map(func(x): return x * .78), ink[2])
	fx.ribbon(pts.map(func(q): return q - Vector2(1.8, 2.8)), ws.map(func(x): return x * .5), ink[1])
	fx.ribbon(pts.map(func(q): return q - Vector2(2.6, 4)), ws.map(func(x): return x * .17), ink[0])


static func _hollow(fx: OrbFX, ring: Array, c: Vector2, k: float, al: float, ink: Array, w: Dictionary) -> void:
	if al <= 0: return
	_poly(fx, _ring(ring, c, 1.07), Color(_edge(w, Color("#6d4c26")), al))
	_poly(fx, _ring(ring, c, 1.04), Color(ink[2], al))
	_poly(fx, _ring(ring, c, .97), Color(Color("#6b4a26"), al))
	_poly(fx, _ring(ring, c, .93 * k), Color(Color("#3f2a14"), al))


static func _dune(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := _ink("dune", DUNE)
	var hand := _hand(w)
	if s.get("closing") != null: ChannelSeekFX.runners(fx, w, t)
	elif w.ended < 0 and s.shut == null:
		# it is poured: grains that fall from your hand to the tip
		var to: Vector2 = s.tip
		var L := hand.distance_to(to)
		var side := hand.direction_to(to).orthogonal()
		var at := func(u: float, v: float) -> Vector2: return hand.lerp(to, u) - Vector2(0, sin(u * PI) * minf(14, L * .12)) + side * v * (1.5 + 5.5 * u)
		fx.ribbon(range(9).map(func(i): return at.call(i / 8.0, .15 * sin(t * 9 + i))), range(9).map(func(i): return 2.0 + 2.6 * i / 8.0 + 1.3), Color("#8a6434"))
		fx.ribbon(range(9).map(func(i): return at.call(i / 8.0, .15 * sin(t * 9 + i))), range(9).map(func(i): return 2.0 + 2.6 * i / 8.0), ink[2])
		fx.ribbon(range(9).map(func(i): return at.call(i / 8.0, .15 * sin(t * 9 + i) - .1)), range(9).map(func(i): return 1.0 + 1.2 * i / 8.0), ink[1])
		for i in 26:
			var x: float = t * (2.2 + _rnd(i)) + _rnd(i * 3)
			_dot(fx, at.call(x - floorf(x), (_rnd(i * 5 + floori(x)) * 2 - 1) * 1.2), 1.0 + 1.1 * _rnd(i), ink[i % 3])
		for i in 10:
			var q := fposmod(t * 2.6 + _rnd(i), 1.0)
			_dot(fx, to + _dir(i * 2.4 + t) * 17 * q, 2.7 * (1 - q), ink[i % 3])
	if s.shut != null:
		var h: Dictionary = s.shut
		var x: float = Run.time - h.t
		var hold: float = x / ChannelData.KINDS.sand.holds
		# it climbs up each of them, and then closes over them all
		for q in h.on:
			var k := smoothstep(.02, .3, x)
			for z in [[1.5, 3], [1.35, 2], [1.0, 1]]: _dot(fx, q.p + Vector2(1.5, 2) * (1.5 - z[0]), q.r * z[0] * k, ink[z[1]])
		var over := smoothstep(.16, .5, x)
		if over > 0:
			var k := over * (1.0 - .05 * hold)
			_poly(fx, _ring(h.ring, h.c, .97 * k), ink[3])
			_poly(fx, _ring(h.ring, h.c, .92 * k), ink[2])
			_poly(fx, _ring(h.ring, h.c + Vector2(-1, -2), .74 * k), ink[2].lerp(ink[1], .5))
			var R := sqrt(Channels._area(h.ring) / PI)
			# (it turns slowly on itself, tighter and tighter)
			for i in 5:
				var pts := []
				var ws := []
				for j in 13:
					var u := j / 12.0
					pts.append(h.c + _dir(i * TAU / 5 + u * 2.2 + x * (1 + 2 * hold)) * R * (.84 - .66 * u) * k)
					ws.append(2.0 * sin(PI * u) * over)
				fx.ribbon(pts, ws, ink[3] if i % 2 else ink[1])
			for q in h.on:
				var r: float = q.r * (.86 - .14 * hold) * (1 + .05 * sin(t * 11 + q.r)) * over
				_dot(fx, q.p + Vector2(2, 3), r * 1.12, ink[3])
				_dot(fx, q.p, r, ink[2])
				_dot(fx, q.p - Vector2(2, 3), r * .72, ink[1])
				_dot(fx, q.p - Vector2(3.2, 4.8), r * .32, ink[0])
	for m in w.marks:
		if m.k != "crush": continue
		var q: float = (Run.time - m.t) / m.life
		# the fist closes: it all shrinks at once, sinks, and dust jumps
		var k := 1 - .34 * smoothstep(0, .16, q)
		var al := 1 - smoothstep(.16, .5, q)
		if al > 0:
			_poly(fx, _ring(m.ring, m.p, .95 * k), Color(ink[3], al))
			_poly(fx, _ring(m.ring, m.p, .82 * k), Color(ink[2], al))
			for o in m.on: for i in 5: fx.crack(o[0].lerp(m.p, .3), i * TAU / 5 + m.seed, o[1] * 1.5, 2.6 * al, Color("#4a3017"), i + m.seed % 9)
		for o in m.on: fx.bits(o[0], q * 1.3, 9, 40, 4.6, ink, {"seed": m.seed + int(o[1]), "ang": 0.0})
		var R := sqrt(Channels._area(m.ring) / PI)
		for i in 18:
			if q > .75: break
			var u := _dir(i * TAU / 18 + m.seed)
			_dot(fx, m.p + u * (R * k + 26 * (1 - pow(1 - q / .75, 2.0))), 6.5 * (1 - q / .75) * (.6 + .5 * _rnd(i)), ink[1 + i % 2])


# ---- steam

static func _cloud(fx: OrbFX, p: Vector2, r: float, ink: Array, rim: Color) -> void:
	_dot(fx, p, r + 1.5, rim)
	_dot(fx, p, r, ink[2])
	_dot(fx, p - Vector2(.16, .22) * r, r * .74, ink[1])
	_dot(fx, p - Vector2(.26, .34) * r, r * .4, ink[0])


static func _wake(fx: OrbFX, w: Dictionary) -> void:
	var ink := LanceFX.inks("steam")
	for q in w.s.puffs:
		var x: float = (Run.time - q.t) / .9
		if x >= 1: continue
		_cloud(fx, q.p + _dir(q.r * 9) * 6, q.r * (.55 + .7 * minf(1, x * 4)) * (1 - x * x), ink, Color("#8d6a68"))


static func _jet(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := LanceFX.inks("steam")
	var rim := _edge(w, Color("#8d6a68"))
	var d := ChannelData.KINDS.steam
	var off = maxf(_off(w), 0) / d.after
	var push: float = w.s.push / 2
	if off < 1:
		var L: float = maxf(w.end - HAND, 8)
		var hand := _hand(w)
		var side: Vector2 = w.way.orthogonal()
		var cuts: Array = w.get("cuts", [])
		var balls := []
		for i in 26:
			var x: float = t * (2.3 + .8 * push) + i / 26.0
			var q := x - floorf(x)
			if q < off: continue
			var v := _rnd(i * 5 + floori(x) * 3) * 2 - 1
			var far: float = L if cuts.is_empty() else minf(L, cuts[clampi(int((v + 1) / 2 * cuts.size()), 0, cuts.size() - 1)] - HAND)
			balls.append([hand + w.way.rotated(v * d.wide) * far * q + side * v * 4, (3.4 + 12 * q) * minf(1, (1 - q) * 4 + .15) * (.8 + .4 * _rnd(i))])
		for b in balls: _dot(fx, b[0], b[1] + 1.5, rim)
		for b in balls: _dot(fx, b[0], b[1], ink[2])
		for b in balls: _dot(fx, b[0] - Vector2(1, 1.6), b[1] * .74, ink[1])
		if off <= 0:
			_strands(fx, w, t, 3, d.wide * .3, 4.2, L * .86, ink[1], 0, {"wild": .3, "sway": .05})
			_strands(fx, w, t * 1.3, 3, d.wide * .16, 3.0, L * .66, ink[0], 0, {"wild": .35, "sway": .05})
			# the air behind you as you fly
			if push > .4 and not w.has("bare"):
				var v := Run.P.thrust.normalized()
				for i in 5:
					var q := fposmod(t * 3 + i * .37, 1.0)
					var p: Vector2 = Run.P.position + v.orthogonal() * (i - 2) * 9 - v * (30 * q - 18)
					fx.ribbon([p, p - v * 14 * push, p - v * 30 * push], [.2, 1.3 * (1 - q), 0.0], Color(ink[0], .8))
	if not w.has("bare"): _billows(fx, w)


## The cannon shot, and where you crash.
static func _billows(fx: OrbFX, w: Dictionary) -> void:
	var ink := LanceFX.inks("steam")
	var rim := _edge(w, Color("#8d6a68"))
	for m in w.marks:
		var q: float = (Run.time - m.t) / m.life
		if m.k == "bump":
			fx.bits(m.p, q, 9, 30, 4, ink, {"seed": int(m.t * 10) % 91, "ang": 0.0})
			continue
		# the cannon: a flash, and two great billows that open to both sides
		var u := _dir(m.a)
		var out := 1 - pow(1 - q, 2.6)
		if q < .28:
			for i in 9: _flake(fx, m.p + u * 18, u.rotated((i - 4) * .22), (52 - 7 * absf(i - 4)) * (1 - q * 2), 5.5 * (1 - q * 3), rim if i % 2 else ink[0])
			_dot(fx, m.p + u * 12, 17 * (1 - q * 3), ink[0])
		for s in [-1.0, 1.0]:
			for i in 8:
				var far := (12 + 58 * out * (.45 + .55 * _rnd(m.seed + i)))
				_cloud(fx, m.p + u.rotated(s * (.25 + .85 * out * (i + 1) / 8.0)) * far, (5 + 12 * _rnd(m.seed * 3 + i)) * (.5 + .7 * out) * (1 - q * q), ink, rim)


# ---- light

static func _ray(fx: OrbFX, a: Vector2, b: Vector2, wide: float, al: float, t: float, rim: Color) -> void:
	var L := a.distance_to(b)
	if L < 4: return
	var pts := range(9).map(func(i): return a.lerp(b, i / 8.0))
	var f := func(k: float) -> Array: return range(9).map(func(i): return wide * k * (.7 + .3 * i / 8.0) * (1 + .06 * sin(t * 13 - i)))
	fx.ribbon(pts, f.call(2.6), Color(LateFX.SOFT, .16 * al))
	fx.ribbon(pts, f.call(1.7), Color(LateFX.SOFT, .28 * al))
	fx.ribbon(pts, f.call(1.0).map(func(x): return x + 1.2), Color(rim, al))
	fx.ribbon(pts, f.call(1.0), Color(LateFX.GOLD, al))
	fx.ribbon(pts, f.call(.74), Color(LateFX.PALE, al))
	fx.ribbon(pts, f.call(.4), Color(LateFX.WHITE, al))
	# glints that run along it
	for i in 4:
		var q := fposmod(t * 1.8 + i / 4.0, 1.0)
		LateFX._star(fx, a.lerp(b, q) + a.direction_to(b).orthogonal() * sin(i * 3 + t * 5) * wide, 5.0 * sin(q * PI) * al, t * 3 + i, LateFX.WHITE)


static func _choir(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := maxf(_off(w), 0) / ChannelData.KINDS.light.after
	if off >= 1 or not w.s.has("at"): return
	var rim := _edge(w, LateFX.RIM)
	var c: Vector2 = Channels.tip(w)
	var n: int = w.s.from.size()
	var al := 1 - off
	for h in w.s.from: _ray(fx, h, c, 2.0 * al, al, t + h.x, rim)
	_ray(fx, _hand(w), c, (3.6 + .25 * n) * al * minf(1, w.t * 6), al, t, rim)
	LateFX._ball(fx, _hand(w), 6.5 * al, al, .2 * sin(t * 9))
	# where they all meet, the more the bigger
	var r := (8.5 + 1.7 * n) * (1 + .09 * sin(t * 10)) * al
	fx.disc(c, r * 2.1, Color(LateFX.SOFT, .16 * al))
	fx.disc(c, r * 1.5, Color(LateFX.SOFT, .24 * al))
	for i in 10:
		var L := r * (1.75 if i % 2 else 1.25) * (.85 + .25 * sin(t * 8 + i * 2)) * (1 + off)
		LateFX._ray(fx, c, _dir(i * TAU / 10 + t * .8), 2, L, 2.9 * al, LateFX.PALE if i % 2 else LateFX.GOLD, Color(rim, al))
	fx.disc(c, r * .5 + 1.3, Color(LateFX.GOLD, al))
	fx.disc(c, r * .5, Color(LateFX.WHITE, al))


# ---- darkness

## Two strands wound round each other, from the shadow to your hand.
static func _thief(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := maxf(_off(w), 0) / ChannelData.KINDS.dark.after
	if off >= 1: return
	var rim := _edge(w, LateFX.LIT)
	var a := _hand(w)
	var b: Vector2 = a.lerp(Channels.tip(w), 1 - off)
	var L := a.distance_to(b)
	if L < 6: return
	var way := a.direction_to(b)
	var side := way.orthogonal()
	var pull: float = clampf(w.s.tear / ChannelData.KINDS.dark.tears, 0, 1)
	var n := clampi(int(L / 6), 6, 40)
	for j in 2:
		var pts := []
		var ws := []
		for i in n + 1:
			var u := float(i) / n
			pts.append(a + way * L * u + side * sin(u * L / 13 + t * (7 + 5 * pull) + j * PI) * (3 + 3.2 * sin(u * PI)))
			ws.append((2.6 + 1.2 * pull) * (.75 + .25 * sin(u * 14 + t * 11 + j)) * minf(1, (1 - u) * 9 + .25))
		fx.ribbon(pts, ws.map(func(x): return x + 1.3), Color(rim if j else LateFX.PURPLE, .95))
		fx.ribbon(pts, ws, LateFX.INK if j else LateFX.DEEP)
	# beads of it that run to your hand
	for i in 7:
		var q := 1 - fposmod(t * (1.1 + pull) + i / 7.0, 1.0)
		_dot(fx, a + way * L * q + side * sin(i * 2.4 + t * 4) * 4, 3.4 * sin(q * PI) + .8, LateFX.LIT)
		_dot(fx, a + way * L * q + side * sin(i * 2.4 + t * 4) * 4, 2.0 * sin(q * PI), LateFX.TALON)
	LateFX._arcs(fx, a, 10, 4, 1.0, 1.7, -t * 6, LateFX.PURPLE, 4)
	_dot(fx, a, 6.4, rim)
	_dot(fx, a, 5.0, LateFX.INK)
	if w.s.on != null and is_instance_valid(w.s.on) and off <= 0 and not w.has("bare"):
		# (it comes off by threads)
		for i in 7:
			var u := _dir(i * TAU / 7 + sin(t * 3 + i) * .3)
			var p: Vector2 = w.s.on.position + u * w.s.on.r
			fx.ribbon([p, p.lerp(b, .35) + u * 5, b], [1.6 * pull + .3, 1.2, 0.0], Color(LateFX.PURPLE, .8))


## (Shapes) The shadow being pulled off whoever it is, stretched toward you, further and further.
static func pulled(w: Dictionary) -> Vector2:
	var e: Enemy = w.s.on
	return (e.position.direction_to(w.o) if not w.has("into") else -w.into) * minf(e.r * 1.2 + 62 * smoothstep(0, 1, w.s.tear / ChannelData.KINDS.dark.tears) + 2 * sin(Run.time * 17), maxf(12, e.position.distance_to(w.o) - 22))


# ---- what the drill leaves

## The cracks on whoever it has bitten, as long as they last.
static func cracks(fx: OrbFX) -> void:
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.sunk or not e.has_meta("cracked"): continue
		var k: float = Channels.cracked(e) / ChannelData.KINDS.steel.most
		if k <= .05: continue
		var id := int(e.get_instance_id() % 97)
		for i in 2 + int(k * 4):
			var a := i * 2.4 + id
			fx.crack(e.position + _dir(a) * e.r * .15, a, e.r * (.4 + .75 * k), 1.2 + 1.7 * k, Color("#171b24"), i + id % 7)
			fx.crack(e.position + _dir(a) * e.r * .15 - Vector2(.8, .9), a, e.r * (.35 + .6 * k), .4 + .5 * k, LanceFX.inks("steel")[0], i + id % 7)

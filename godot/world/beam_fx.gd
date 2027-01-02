class_name BeamFX
## Your beams as they are seen (v0.213), painted with OrbFX after the owner's own drawings of them: a thin line of fire, a jet over everybody's head, stones, a tube of air, a bolt that
## doesn't go out, a taut thread, pollen, cold, sand, steam, sun and your own shadow. ground: under the creatures; top: over them. The flower and the hands come drawn
## (tools/carto/beams.cjs).

const SQ := 48.0
const MUD := ["#a98655", "#8b6c42", "#6b4d2e", "#4a3520"]
const AIR := Color("#6d929c")
const GOLDEN := ["#fffbd2", "#ffe066", "#f5cf45"]
const ICE := ["#ffffff", "#dff3fd", "#a9dcf5", "#6db4dc", "#3a7fb0"]
const PX := .3       # (the sheets: 160 to a square)

static var _pics := {}


static func I(n: String, from: Array) -> Array: return ShieldFX.I("beam_" + n, from)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func _off(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own
static func _hand(w: Dictionary) -> Vector2: return w.o + w.way * (17.0 if not w.has("at") else 0.0)
static func _some(k: String) -> bool: return Run.BEAMS.any(func(w): return w.el == k)


## A frame of one of the sheets, turned to `a`.
static func _pic(fx: OrbFX, name: String, i: int, p: Vector2, a: float, k: float) -> void:
	if not _pics.has(name): _pics[name] = load("res://assets/spells/beams/%s.webp" % name)
	var tex: Texture2D = _pics[name]
	var c := tex.get_width() / 8.0
	fx._flush()
	fx.draw_set_transform(p, a, Vector2.ONE * k * PX)
	fx.draw_texture_rect_region(tex, Rect2(-c / 2, -c / 2, c, c), Rect2(i % 8 * c, i / 8 * c, c, c))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)


static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.BEAMS:
		match w.el:
			"fire": fx.lines(_streak.bind(fx, w))
			"water": _pools(fx, w, t)
			"earth": fx.lines(_pit.bind(fx, w, t))
			"steel": fx.lines(_nailed.bind(fx, w))
			"lightning": if w.ended < 0: fx.lines(_wet.bind(fx, w, t))
			"frost": fx.lines(_rime.bind(fx, w))
			"dark": fx.lines(_shadow.bind(fx, w, t))


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.BEAMS:
		if w.has("at"): fx.lines(HeldRunes.mouth.bind(fx, w))
		match w.el:
			"fire": _fire(fx, w, t)
			"water": fx.lines(_jet.bind(fx, w, t))
			"earth": fx.lines(_stones.bind(fx, w, t))
			"wind": _tube(fx, w, t)
			"lightning": if _off(w) < .16: fx.lines(_bolt.bind(fx, w, t))
			"steel": fx.lines(_thread.bind(fx, w, t))
			"plant": _pollen(fx, w, t)
			"frost": _cold(fx, w, t)
			"sand": _sand(fx, w, t)
			"steam": _steam(fx, w, t)
			"light": _ray(fx, w, t)
			"dark": fx.lines(_hands.bind(fx, w, t))
		if w.ended < 0 and not w.branch.is_empty(): fx.lines(_split.bind(fx, w, t))
		if Run.time - w.flash < .22: fx.lines(_flare.bind(fx, w))
	for e in Beams.on: if is_instance_valid(e): fx.lines(_worn.bind(fx, e, Beams.on[e], t))


## Prism's two branches, and the flare of Overheat.
static func _split(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := OrbFX.inks(w.el)
	for b in w.branch:
		var side: Vector2 = b[0].direction_to(b[1]).orthogonal()
		var pts := range(12).map(func(i): return b[0].lerp(b[1], i / 11.0) + side * 2.5 * sin(i * 1.1 - t * 15))
		var ws := range(12).map(func(i): return 4.2 * pow(1 - i / 11.0, .5))
		fx.ribbon(pts, ws.map(func(x): return x + 1.2), _edge(w, ink[2]))
		fx.ribbon(pts, ws, ink[1])
		fx.ribbon(pts, ws.map(func(x): return x * .5), ink[0])


static func _flare(fx: OrbFX, w: Dictionary) -> void:
	var k = 1 - (Run.time - w.flash) / .22
	var ink := OrbFX.inks(w.el)
	var a := _hand(w)
	var b := Beams.tip(w)
	var ws := [0.0, .8, 1.0, 1.0, .8, 0.0]
	var pts := [0.0, .06, .3, .7, .94, 1.0].map(func(u): return a.lerp(b, u))
	fx.ribbon(pts, ws.map(func(x): return x * Beams.K(w.el).half * 2 * w.wide * k), Color(ink[1], .8))
	fx.ribbon(pts, ws.map(func(x): return x * Beams.K(w.el).half * w.wide * k), ink[0])


# ---- fire: a thin line, its point, and what it draws

static func _streak(fx: OrbFX, w: Dictionary) -> void:
	# what is left scorched: one band, that gets narrower until it is gone
	var row := []
	for b in w.s.blasts + [{"t": INF, "p": Vector2.ZERO, "lone": true}]:
		if b.t <= w.t - .1 and (row.is_empty() or row[-1].p.distance_to(b.p) < 60 and (row.size() < 2 or row[-2].p.direction_to(row[-1].p).dot(row[-1].p.direction_to(b.p)) > .6)): row.append(b)
		elif not row.is_empty():
			_scorch(fx, w, row)
			row = [b] if b.t <= w.t - .1 else []
	var P: Array = w.s.path
	if P.size() > 1:
		var pts := P.map(func(q): return q[0])
		# (born thin at the point and redder the longer it has been there)
		for z: Array in [[3.4, Color("#1d110a")], [2.3, Color("#b3301a")], [1.5, Color("#f0662a")], [.8, Color("#ffd27a")]]:
			fx.ribbon(pts, P.map(func(q): return z[0] * (.5 + .9 * minf(1, (w.t - q[1]) / .4))), z[1])
	for b in w.s.blasts:
		if b.done: continue
		var k: float = 1 - clampf((b.t - w.t) / BeamData.KINDS.fire.fuse, 0, 1)
		_dot(fx, b.p, 3 + 5 * k, Color("#f0662a", .5 + .4 * k))
		_dot(fx, b.p, 2 + 3 * k * k, Color("#ffe9a8"))


static func _scorch(fx: OrbFX, w: Dictionary, row: Array) -> void:
	var pts := []
	var ws := []
	var a: Vector2 = row[0].p.direction_to(row[-1].p) if row[0].p.distance_to(row[-1].p) > 4 else Vector2.RIGHT
	for j in [-1.0, -.85, -.5]:
		pts.append(row[0].p + a * j * 27)
		ws.append(sqrt(1 - j * j))
	for b in row:
		if b.p.distance_to(pts[-1]) < 12 and row.size() > 1: continue
		pts.append(b.p)
		ws.append(.86 + .28 * _rnd(b.seed))
	for j in [.5, .85, 1.0]:
		pts.append(row[-1].p + a * j * 27)
		ws.append(sqrt(1 - j * j))
	var old: float = w.t - row[row.size() / 2].t
	var first: float = w.t - row[0].t
	var last: float = w.t - row[-1].t
	for i in pts.size(): ws[i] *= 25 * (1 - pow(seg(lerpf(first, last, i / (pts.size() - 1.0)), .5, 2.1), 1.6))
	fx.ribbon(pts, ws, Color(.10, .065, .045, .42 * (1 - seg(old, 1.2, 2.2))))
	fx.ribbon(pts, ws.map(func(x): return x * .5), Color(.07, .04, .03, .3 * (1 - seg(old, 1.0, 2.0))))


static func _fire(fx: OrbFX, w: Dictionary, t: float) -> void:
	for b in w.s.blasts:
		var x: float = (w.t - b.t) / .62
		if x >= 0 and x < 1: fx.square(OrbFX.BLAST, "fire", b.p, BeamData.KINDS.fire.round * (1 + w.mods.area) * 1.06, 0, x, b.seed, t, w.tier)
	if w.ended < 0 or _off(w) < .18: fx.lines(_line.bind(fx, w, t))


static func _line(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := ChannelFX._ink("shut", ChannelFX.SHUT)
	var b: Vector2 = w.s.tip
	var a := _hand(w).lerp(b, seg(_off(w), 0, .18))
	var L := a.distance_to(b)
	var side: Vector2 = w.way.orthogonal()
	var n := clampi(int(L / 9), 4, 44)
	var pts := range(n + 1).map(func(i): return a.lerp(b, float(i) / n) + side * lens(float(i) / n) * (2.1 * sin(i * .9 - t * 31) + 1.3 * sin(i * 2.1 + t * 23)))
	for z: Array in [[4.2, _edge(w, Color("#4a1408"))], [3.1, ink[3]], [2.1, ink[2]], [1.1, ink[0]]]:
		fx.ribbon(pts, range(n + 1).map(func(i): return z[0] * sqrt(w.wide) * (.75 + .35 * sin(i * 1.7 - t * 37))), z[1])
	# (tongues that break off it)
	for i in int(L / 26):
		var q := fposmod(t * 2.6 + _rnd(i * 7), 1.0)
		var u := _rnd(i * 3 + int(t * 2.6 + _rnd(i * 7)) * 5)
		var s := 1.0 if i % 2 else -1.0
		ChannelFX._drop(fx, a.lerp(b, u) + side * s * (3 + 12 * q) + w.way * 14 * q, (side * s + w.way * 1.4).normalized(), 9 * (1 - q), 2.0 * (1 - q), Color("#4a1408", 0), ink[2 if i % 3 else 1])
	if w.ended >= 0: return
	for z: Array in [[10.5, _edge(w, Color("#4a1408"))], [9.2, ink[3]], [7.4, ink[2]], [5.4, ink[1]], [3.2, ink[0]]]:
		for i in 5: _dot(fx, b + _dir(i * TAU / 5 + t * 7) * 2.7 * (z[0] / 9), z[0] * (.72 + .2 * sin(t * 29 + i * 2.3)), z[1])
	for i in 14:
		var q := fposmod(t * 3.1 + _rnd(i), 1.0)
		var d := _dir(_rnd(i * 5 + int(t * 3.1 + _rnd(i))) * TAU)
		ChannelFX._drop(fx, b + d * (8 + 20 * q), -d, 6 * (1 - q), 1.5 * (1 - q), Color(0, 0, 0, 0), ink[1 if i % 2 else 2])


# ---- water: over everybody, and where it falls

static func _rise(w: Dictionary) -> float: return minf(1.5 * SQ, w.end * .2)


static func _pools(fx: OrbFX, w: Dictionary, t: float) -> void:
	for q in w.s.pools:
		var dry: float = seg(w.t - q.off, 0, BeamData.KINDS.water.dries) if q.off >= 0 else 0.0
		if dry >= 1: continue
		fx.square(OrbFX.POOL, "water", q.p, Beams.pool_r(w, q) * 1.03, 0, minf(1, .25 + (w.t - q.t) * 5) * (1 - dry * dry), q.seed, t, 0, .03 if q.off < 0 else 0.0)
		fx.lines(_boils.bind(fx, w, q, dry, t))
	if w.ended < 0 or _off(w) < .38: fx.lines(_jet_shade.bind(fx, w))


static func _boils(fx: OrbFX, w: Dictionary, q: Dictionary, dry: float, t: float) -> void:
	var ink := OrbFX.inks("water")
	var R := Beams.pool_r(w, q) * (1 - dry * dry) * .78
	for i in int(R / 4.5):
		var c := t * (1.3 + .5 * _rnd(i)) + _rnd(i * 3)
		var u := fposmod(c, 1.0)
		var p: Vector2 = q.p + _dir(_rnd(i * 5 + int(c) * 7) * TAU) * R * sqrt(_rnd(i * 11 + int(c) * 3))
		if u < .55: 
			_dot(fx, p, (1.2 + 3.4 * u) * (1 - dry), Color("#8fccff"))
			_dot(fx, p - Vector2(.6, .8), (.5 + 1.6 * u) * (1 - dry), ink[0])
		elif dry < .6: fx.ring(p, 2.5 + 9 * (u - .55), 1.5 * (1 - u) * 2.2, Color(ink[0], .9))
	if q.off >= 0: return
	for i in 3:
		var u := fposmod(t * 1.5 + i / 3.0, 1.0)
		fx.ring(q.p, 8 + (R - 4) * u, 2.6 * (1 - u), Color("#8fccff", .9 * (1 - u)))


static func _jet_shade(fx: OrbFX, w: Dictionary) -> void:
	if w.s.p == null: return
	var b: Vector2 = w.s.p
	var a := _hand(w)
	var u1 := minf(1, w.t / .38)
	var u0 := seg(_off(w), 0, .38)
	var pts := range(16).map(func(i):
		var u := lerpf(u0, u1, i / 15.0)
		return a.lerp(b, u) + Vector2(.42, .72) * lens(u) * _rise(w))
	fx.ribbon(pts, range(16).map(func(i): return 4.6 * sqrt(w.wide)), Color(.05, .05, .04, .26))


static func _jet(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.s.p == null or _off(w) > .5: return
	var ink := I("jet", ["#1c4f9c", "#2f7fd2", "#4f9fe8", "#8fccff", "#eaf8ff"])
	var b: Vector2 = w.s.p
	var a := _hand(w)
	var u1 := minf(1, w.t / .38)
	var u0 := seg(_off(w), 0, .38)
	var side: Vector2 = a.direction_to(b).orthogonal()
	var L := a.distance_to(b)
	var thick := func(u: float) -> float: return SQ * (.085 + .15 * lens(u) * minf(1, _rise(w) / SQ)) * sqrt(w.wide)
	var at := func(u: float, v: float) -> Vector2: return a.lerp(b, u) + side * (v * thick.call(u) + 1.6 * sin(u * L / 17 - t * 19))
	if u1 > u0 + .01:
		var n := 26
		for z: Array in [[1.0, 1.6, _edge(w, Color("#123a74"))], [1.0, 0.0, ink[1]], [.78, 0.0, ink[2]], [.42, 0.0, ink[3]]]:
			fx.ribbon(range(n).map(func(i): return at.call(lerpf(u0, u1, i / (n - 1.0)), -.1 if z[0] < .5 else 0.0)), range(n).map(func(i):
				var q = i / (n - 1.0)
				return (thick.call(lerpf(u0, u1, q)) * z[0] * (.9 + .14 * sin(i * 1.9 - t * 27)) + z[1]) * (sqrt(minf(1, (1 - q) * 5 + .1)) if u1 < 1 else 1.0) * (sqrt(minf(1, q * 5)) if u0 > 0 else 1.0)), z[2])
		for i in 13:      # (streaks that run along it)
			var q := fposmod(t * 2.7 + i * .381, 1.0)
			var v := (_rnd(i * 3) * 2 - 1) * .7
			var l := .05 + .06 * _rnd(i)
			if q - l < u0 or q + l > u1: continue
			fx.ribbon([at.call(q - l, v), at.call(q, v), at.call(q + l, v)], [0.0, 1.5, 0.0], ink[4] if i % 3 else ink[0])
		for i in 16:      # (and drops that fray)
			var q := fposmod(t * 2.2 + _rnd(i * 7), 1.0)
			if q < u0 or q > u1: continue
			var s := 1.0 if i % 2 else -1.0
			var p: Vector2 = at.call(q, s * (1.1 + .8 * _rnd(i * 11) * q))
			_dot(fx, p, 2.3, ink[1])
			_dot(fx, p - Vector2(.4, .5), 1.4, ink[4])
	if u1 < 1 or u0 >= 1: return
	# the crown where it lands
	for i in 15:
		var c := t * 2.6 + _rnd(i)
		var q := fposmod(c, 1.0)
		var d := _dir(i * TAU / 15 + _rnd(i + int(c) * 3) * .7)
		var p := b + d * (5 + 23 * q) * sqrt(w.wide) - Vector2(0, 11 * lens(q))
		_dot(fx, p, 4.6 * (1 - q) + .8, ink[1])
		_dot(fx, p - Vector2(.5, .7), 3.4 * (1 - q) + .4, ink[4])
	for i in 7: _dot(fx, b + _dir(i * TAU / 7 + t * 4) * 5, 6.5 + 1.5 * sin(t * 23 + i * 2), ink[3] if i % 2 else ink[4])


# ---- earth: the hole they come from, and the stones

static func _pit(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("mud", MUD)
	var k := eo(w.t / .22) * (1 - eo(seg(_off(w), .7, 1.5)))
	if k <= .03: return
	var c: Vector2 = w.o + w.way * .84 * SQ
	for z: Array in [[16.5, ink[3]], [15.0, ink[1]], [12.0, ink[3]], [9.5, Color("#2a1c11")]]:
		var pts := PackedVector2Array()
		for i in 18: pts.append(c + _dir(i * TAU / 18) * z[0] * k * (.86 + .26 * _rnd(w.seed + i * 3)))
		ChannelFX._poly(fx, pts, z[1])
	for i in 11:      # (clods that boil in it)
		var q := fposmod(t * 2.3 + _rnd(i), 1.0)
		if w.ended >= 0 and q > .7: continue
		fx._bit(c + _dir(i * 2.4) * 12 * sqrt(_rnd(i * 5)) * k, 4.4 * lens(q) * k, i + t * 3, ink[i % 3], true)


## A stone with its faces, small.
static func _stone(fx: OrbFX, p: Vector2, r: float, turn: float, sd: int, rim: Color, up := 0.0) -> void:
	if r < 1.2: return
	var ink := ChainFX.I("rock", ChainFX.ROCK)
	var n := 6 + sd % 2
	var out := range(n).map(func(i): return _dir(turn + i * TAU / n) * r * (.78 + .38 * _rnd(sd * 7 + i)))
	if up > 0: _dot(fx, p + Vector2(2, 5), r * .9, Color(.05, .04, .02, .24))
	var q := p - Vector2(up * .3, up)
	var m := q + _dir(turn + sd) * r * .2 - Vector2(r, r) * .12
	for i in n: fx._plain([q, q + out[i] + out[i].normalized() * 1.5, q + out[(i + 1) % n] + out[(i + 1) % n].normalized() * 1.5], rim)
	for i in n:
		var lit: float = (out[i] + out[(i + 1) % n]).normalized().dot(Vector2(-.6, -.8))
		fx._plain([m, q + out[i], q + out[(i + 1) % n]], ink[0] if lit > .55 else ink[1] if lit > 0 else ink[2] if lit > -.6 else ink[3])


static func _stones(fx: OrbFX, w: Dictionary, t: float) -> void:
	var rock := ChainFX.I("rock", ChainFX.ROCK)
	var rim := _edge(w, ChainFX.SOIL)
	var from: Vector2 = w.o + w.way * .84 * SQ
	var side: Vector2 = w.way.orthogonal()
	var L: float = maxf(w.end - .84 * SQ, 1)
	var V: float = BeamData.KINDS.earth.goes * Beams.haste(w)
	for i in 76:
		var per := maxf(L, 90) / V
		var c: float = w.t / per + _rnd(w.seed + i * 3)
		var q := fposmod(c, 1.0)
		var born: float = w.t - q * per
		var d := q * per * V
		if born < .05 or w.ended >= 0 and born > w.ended or d > L: continue
		var sd := i * 13 + int(c) * 5
		var big := i % 4 == 0
		var p: Vector2 = from + w.way * d + side * (_rnd(sd) * 2 - 1) * 11.5 * w.wide + side * 2 * sin(d * .05 + i)
		var up := 5 * lens(q) + 4 * _rnd(sd + 2)
		if big: _stone(fx, p, (4.8 + 3.0 * _rnd(sd + 1)) * minf(1, d / 16 + .3), w.t * (5 if i % 8 else -5) + i, i, rim, up)
		else:
			_dot(fx, p + Vector2(2, 5), 2.2, Color(.05, .04, .02, .22))
			fx._bit(p - Vector2(0, up), 2.8 + 2.6 * _rnd(sd + 1), w.t * 9 + i, rock[i % 3], true)
	if w.ended < 0 and w.free < w.full and w.end >= w.free - 2:      # (they break against a wall)
		fx.bits(w.o + w.way * w.free, fposmod(t * 3, 1.0), 9, 26, 4, rock, {"seed": int(t * 3) % 50, "ang": w.a + PI}, 1.1)


# ---- wind: a tube of ribbons that go round it

static func _tube(fx: OrbFX, w: Dictionary, t: float) -> void:
	var o := _hand(w)
	var L: float = w.end - 17
	var from := seg(_off(w), 0, .5)
	if L < 10 or from >= 1: return
	fx.flow(5, o, w.way, L / SQ, from * L / SQ, 1, .9, w.wide, t)
	fx.lines(_ribbons.bind(fx, w, t, o, L, from))


static func _ribbons(fx: OrbFX, w: Dictionary, t: float, o: Vector2, L: float, from: float) -> void:
	var side: Vector2 = w.way.orthogonal()
	var rim := _edge(w, AIR)
	var R := func(x: float) -> float: return Beams.tube(w, x) * smoothstep(-4, 1.6 * SQ, x)
	for s: float in [-1, 1]:      # (its two edges, soft)
		var pts := range(24).map(func(i): return o + w.way * L * lerpf(from, 1, i / 23.0) + side * s * R.call(L * lerpf(from, 1, i / 23.0)) * (1 + .05 * sin(i * 1.3 - t * 21)))
		fx.ribbon(pts, range(24).map(func(i): return 1.3 * lens(i / 23.0)), Color(rim, .55))
	for i in 34:
		var c := t * (1.1 + .3 * _rnd(i)) + _rnd(i * 3)
		var q := fposmod(c, 1.0)
		var x0 := q * L * 1.05
		var long := 1.1 + .5 * _rnd(i * 5)
		var a0 := t * 11 + i * 2.4 + int(c)
		var near := i % 2 == 0
		var pts := []
		var ws := []
		for j in 9:
			var u := j / 8.0
			var x := x0 + u * 46
			if x > L or x < from * L: continue
			var a := (fposmod(a0, PI) - PI / 2) * .7 + (u - .5) * long
			pts.append(o + w.way * x + side * sin(a) * R.call(x) * (1.0 if near else -1.0))
			ws.append((2.1 if near else 1.3) * lens(u) * minf(1, x / 40))
		if pts.size() < 3: continue
		fx.ribbon(pts, ws.map(func(v): return v + .9 if v > .1 else 0.0), Color(rim, .75 if near else .35))
		fx.ribbon(pts, ws, Color(1, 1, 1, .96) if near else Color("#d6e4e9", .8))
	for i in 12:      # (leaves and dust that go round inside)
		var q := fposmod(t * .8 + _rnd(i * 7), 1.0)
		var x := q * L
		if x < from * L: continue
		fx._bit(o + w.way * x + side * sin(t * 9 + i * 2) * R.call(x) * .85, 3.0 if i % 3 else 4.2, t * 11 + i, [Color("#9aa65a"), Color("#c49a66"), Color("#7f8f4a")][i % 3], false, 1.6)


# ---- lightning: one bolt that doesn't go out

static func _wet(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := OrbFX.inks("lightning")
	var tick := int(t * 14)
	for q in w.s.pools:
		for i in 9:
			var a = _dir(_rnd(tick * 3 + i) * TAU) * q[1] * .8 * _rnd(tick * 7 + i)
			fx.zap(q[0] + a, q[0] + a + _dir(_rnd(tick + i * 5) * TAU) * 20, 1.3, tick * 9 + i, ink, ink[2])


static func _bolt(fx: OrbFX, w: Dictionary, t: float) -> void:
	var P: Array = w.s.pts
	if P.size() < 2: return
	var ink := OrbFX.inks("lightning")
	var rim := _edge(w, Color("#5a3606"))
	var k := 1 - seg(_off(w), 0, .16)
	var tick := int(t * 14)
	for i in P.size() - 1:
		var a: Vector2 = P[i] if i > 0 else _hand(w)
		var b: Vector2 = P[i + 1]
		var L := a.distance_to(b)
		if L < 2: continue
		var side := a.direction_to(b).orthogonal()
		var n := clampi(int(L / 13), 2, 52)
		var pts := []
		var ws := []
		for j in n + 1:
			var mid := 1.0 if j > 0 and j < n else 0.0
			pts.append(a.lerp(b, (j + mid * (_rnd(tick * 7 + j * 3 + i) - .5) * .7) / n) + side * mid * (_rnd(tick * 13 + j * 5 + i * 31) - .5) * 15)
			ws.append((.75 + .5 * _rnd(tick + j * 7)) * sqrt(w.wide) * k)
		for z: Array in [[4.6, rim], [3.5, ink[2]], [2.5, ink[1]], [1.2, Color.WHITE]]: fx.ribbon(pts, ws.map(func(x): return x * z[0]), z[1])
		for j in int(L / 42):      # (twigs at its sides)
			var m := clampi(1 + int(_rnd(tick * 3 + j * 11 + i) * (n - 1)), 1, n)
			fx.zap(pts[m], pts[m] + (a.direction_to(b) * .8 + side * (1 if j % 2 else -1)) * (12 + 16 * _rnd(tick + j)), 1.5 * k, tick * 5 + j, ink, rim)
	if w.ended >= 0: return
	for i in w.s.nodes.size():
		var c: Vector2 = w.s.nodes[i]
		for j in 7: fx.zap(c, c + _dir(j * TAU / 7 + _rnd(tick + j) * .8) * (13 + 15 * _rnd(tick * 3 + j + i)), 1.8, tick * 9 + j + i, ink, rim)
		_dot(fx, c, 7.5, ink[1])
		_dot(fx, c, 5, Color.WHITE)
	for q in w.s.pools:
		for r in w.rows: if r[0].position.distance_to(q[0]) < q[1] + r[0].r: fx.zap(q[0], r[0].position, 2.0, tick * 3 + int(r[0].r), ink, rim, false)
	var h := _hand(w)
	for j in 5: fx.zap(h, h + _dir(j * 1.26 + _rnd(tick + j)) * 12, 1.2, tick + j, ink, rim)
	_dot(fx, h, 5, ink[1])
	_dot(fx, h, 3.2, Color.WHITE)


# ---- steel: a blade nailed in the ground, and the thread to your hand

static func _nailed(fx: OrbFX, w: Dictionary) -> void:
	if w.s.nailed < 0: return
	var k := 1 - seg(_off(w), .5, .95)
	var z := eo((w.t - w.s.nailed) / .1)
	for i in 6: fx.crack(w.s.n, i * TAU / 6 + w.seed, (13 + 9 * _rnd(w.seed + i) + 6 * Beams.tight(w)) * z, 2.0 * k, Color(.14, .09, .05, .85 * k), i)
	for i in 7: fx._bit(w.s.n + _dir(i * .9 + 1) * (8 + 7 * _rnd(i + w.seed)) * z, 3.4 * k, i, I("mud", MUD)[i % 3], true)


## The blade seen from above; `d`: where its point looks; `down`: how deep it is stuck.
static func _blade(fx: OrbFX, p: Vector2, d: Vector2, down: float, rim: Color) -> void:
	var ink := I("steel", ["#f6fbff", "#c3d2df", "#8096ac", "#4f6074"])
	var o := d.orthogonal()
	var L := 27.0 * (1 - .45 * down)
	_dot(fx, p + Vector2(3, 5), 6, Color(.05, .04, .02, .25))
	for z: Array in [[1.5, rim], [0.0, ink[1]]]:
		fx.ribbon([p - d * (5 + z[0]), p - d * 3, p + d * 2, p + d * (L * .6), p + d * (L - 4 + z[0] * 1.5)], [1.5 + z[0], 5.0 + z[0], 5.8 + z[0], 3.6 + z[0], 0.0], z[1])
	fx._plain([p - d * 3, p + d * (L - 5), p + d * 2 + o * 5.4], ink[2])
	fx.ribbon([p - d * 2, p + d * (L - 7)], [.9, 0.0], ink[0])
	fx.ring(p - d * 8, 3.6, 3.2, rim)
	fx.ring(p - d * 8, 3.6, 1.5, ink[0])


static func _thread(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var rim := _edge(w, Color("#27303c"))
	var steel := I("steel", ["#f6fbff", "#c3d2df", "#8096ac", "#4f6074"])
	for c in s.slits:
		var x: float = (w.t - c.t) / .3
		if x >= 1 or not is_instance_valid(c.e): continue
		var d := _dir(c.a)
		var R: float = c.e.r + 9
		var m: Vector2 = c.e.position
		fx.ribbon([m - d * R, m, m + d * R], [0.0, 3.6 * (1 - x), 0.0], rim)
		fx.ribbon([m - d * R * .95, m, m + d * R * .95], [0.0, 2.2 * (1 - x), 0.0], Color.WHITE)
		fx.bits(m, x, 6, R + 12, 2.4, steel, {"seed": int(w.seed) % 50, "ang": c.a}, .9, 2.2, false)
	if s.n == null: return
	var hand := _hand(w)
	if w.ended >= 0:
		if s.has("home"):
			var z: float = (w.t - s.home) / .45
			if z < 1: for i in 8: fx.ribbon([hand + _dir(i * TAU / 8) * (4 + 12 * eo(z)), hand + _dir(i * TAU / 8) * (9 + 18 * eo(z))], [1.8 * (1 - z), 0.0], steel[i % 2])
			return
		if s.back == null: return
		var d: Vector2 = s.back.direction_to(hand)
		for i in 5: fx.ribbon([s.back - d * (8 + 9 * i), s.back - d * (34 + 15 * i)], [0.0 if i == 4 else 1.7, 0.0], Color(steel[0], .8 - .12 * i))
		for i in 2: fx.ribbon([s.back + d.orthogonal() * (i * 9 - 4.5), s.back - d * 52 + d.orthogonal() * (i * 9 - 4.5)], [1.5, 0.0], Color(steel[1], .7))
		_blade(fx, s.back, -d, 0, rim)      # (ring first)
		return
	var fly := clampf(w.t / maxf(.01, s.to), 0, 1)
	var at: Vector2 = w.o.lerp(s.n, fly)
	var ring: Vector2 = at - w.way * 11
	var T := Beams.tight(w)
	var L := hand.distance_to(ring)
	var side: Vector2 = w.way.orthogonal()
	var n := clampi(int(L / 8), 4, 60)
	var pts := range(n + 1).map(func(i):
		var u := float(i) / n
		return hand.lerp(ring, u) + side * lens(u) * (6.5 * sin(u * 9 - t * 20) * (1 - fly) if s.nailed < 0 else (1.0 * T + .2) * sin(u * 61 + t * 90)))
	var flat := func(x: float) -> Array: return range(n + 1).map(func(_i): return x)
	fx.ribbon(pts, flat.call(1.75), rim)
	fx.ribbon(pts, flat.call(.95), steel[1])
	if s.nailed >= 0:      # (a glint that runs along it, quicker the tighter)
		for k in 2:
			var q := fposmod(t * (.8 + 1.2 * T) + k * .5, 1.0) * n
			var i := clampi(int(q), 1, n - 1)
			fx.ribbon([pts[maxi(0, i - 3)], pts[i], pts[mini(n, i + 3)]], [0.0, 1.9 + T, 0.0], Color.WHITE)
	_blade(fx, at, w.way, 1.0 if s.nailed >= 0 else 0.0, rim)
	if T > .6: fx.bits(ring, fposmod(t * 4, 1.0), 5, 20 * T, 2.0, [Color("#ffe9a8"), Color("#f1bf4b"), Color.WHITE], {"seed": int(t * 4) % 50, "ang": w.a + PI}, 1.2, 1.8, false)


# ---- plant: a flower in your hand, and its pollen

static func _pollen(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := _off(w)
	var o: Vector2 = w.o + w.way * 1.12 * SQ
	var L: float = maxf(w.end - 1.12 * SQ, 0) / SQ
	if off < 0 and L > .1: fx.flow(0, o, w.way, L, 0, 1, 1.0, w.wide, t)
	elif off >= 0 and off < .6 and L > .1: fx.flow(0, o, w.way, L, maxf(.02, L * off / .55), 1, 1.0, w.wide, t)
	fx.lines(_flower.bind(fx, w, t))


static func _flower(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := _off(w)
	var o: Vector2 = w.o + w.way * 1.1 * SQ
	var L: float = w.end - 1.1 * SQ
	var side: Vector2 = w.way.orthogonal()
	for i in 90:
		var v := (2.6 + 1.2 * _rnd(i)) * SQ * 1.6
		var per := maxf(L, 60) / v
		var c: float = w.t / per + _rnd(i * 3)
		var f := fposmod(c, 1.0)
		var born: float = w.t - f * per
		if born < .35 or off >= 0 and born > w.ended: continue
		var p: Vector2 = o + w.way * f * L + side * ((_rnd(i * 5 + int(c)) * 2 - 1) * (.16 + .05 * f * L / SQ) * 1.25 * w.wide * SQ + 3 * sin(t * 5 + i))
		_dot(fx, p, (1.0 + 2.1 * pow(_rnd(i * 7), 2)) * minf(1, minf(f * 9, (1 - f) * 6)), Color("#ffe48a") if i % 4 else Color("#fffbe0"))
	if off > .5: return
	var at: Vector2 = w.o + w.way * .66 * SQ
	var i := 0
	if off < 0:
		if w.t < .18: i = mini(7, int(w.t / .18 * 8))
		elif w.t < .35: i = 8 + mini(7, int((w.t - .18) / .17 * 8))
		else: i = 16 + int(fposmod(w.t - .35, .698) / .698 * 12) % 12
	elif off < .22: i = 15 - mini(7, int(off / .22 * 8))
	else: i = 7 - mini(7, int((off - .22) / .28 * 8))
	var k := 1.0 if i > 7 else (i + 1) / 8.0
	for j in 6: _dot(fx, at + Vector2(6, 10) + _dir(j * TAU / 6) * 9 * k, 8 * k, Color(.05, .04, .02, .09))
	_pic(fx, "flower", i, at, w.a, 1.0)


# ---- frost: cold air, and the wall it leaves

static func _rime(fx: OrbFX, w: Dictionary) -> void:
	if w.end < 40: return
	var ink := OrbFX.inks("frost")
	var k := 1.0 - seg(_off(w), w.gone - .6, w.gone)
	if w.s.wall == null and w.ended >= 0: k = 1 - seg(_off(w), 0, .5)
	var wide := (.2 + .42 * eo((w.t if w.ended < 0 else w.ended) / 1.6)) * SQ * .5
	var side: Vector2 = w.way.orthogonal()
	var n := clampi(int(w.end / 15), 3, 28)
	for s: float in [-1, 1]:      # (feathers of it along both sides, each its own)
		for i in int(n * 1.3):
			var sd: int = w.seed + i * 7 + int(s) * 31
			var big := pow(_rnd(sd), 1.5)
			var p: Vector2 = w.o + w.way * (34 + (w.end - 40) * (i + _rnd(sd + 1)) / (n * 1.3)) + side * s * wide * .55
			var tip: Vector2 = p + side * s * wide * (.35 + 1.5 * big) + w.way * (4 + 16 * _rnd(sd + 2))
			var h := 4 + 7 * _rnd(sd + 3)
			fx._plain([p - w.way * h, tip, p + w.way * h], Color(ink[1], .5 * k))
			fx.ribbon([p, tip], [1.0, 0.0], Color(ink[0], .85 * k))
			if big > .35: fx.ribbon([p.lerp(tip, .5), p.lerp(tip, .55) + w.way * 7 + side * s * 2], [.8, 0.0], Color(ink[0], .8 * k))
	var pts := range(25).map(func(i): return w.o + w.way * (28 + (w.end - 28) * i / 24.0))
	fx.ribbon(pts, range(25).map(func(i): return wide * (.72 + .5 * _rnd(w.seed + i * 5)) * minf(1, minf(i, 24 - i) / 2.0)), Color(ink[0], .6 * k))
	if w.s.wall != null and w.s.wall.melt >= 0:
		var m := seg(w.t - w.s.wall.melt, 0, .8)
		for c in w.s.wall.cells: if c.out < 0: _dot(fx, c.p, c.r * (.7 + .5 * m), Color("#5f9fc4", .5 * lens(.15 + .85 * m)))


static func _cold(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := _off(w)
	var o := _hand(w)
	var L: float = (w.end - 17) / SQ
	if L > .15 and off < .3: fx.flow(1, o, w.way, L, maxf(0, L * off / .3), 1, .8, w.wide, t)
	fx.lines(_flakes.bind(fx, w, t, o))
	if w.s.wall != null: fx.lines(_wall.bind(fx, w, t))


static func _flakes(fx: OrbFX, w: Dictionary, t: float, o: Vector2) -> void:
	if w.ended >= 0: return
	var side: Vector2 = w.way.orthogonal()
	for i in 26:
		var c := t * (1.0 + .4 * _rnd(i)) + _rnd(i * 3)
		var q := fposmod(c, 1.0)
		var p: Vector2 = o + w.way * q * (w.end - 17) + side * ((_rnd(i * 5 + int(c)) * 2 - 1) * (10 + 9 * q) * w.wide + 3 * sin(t * 6 + i))
		if i % 4 == 0: for j in 3: fx.ribbon([p - _dir(j * PI / 3 + t) * 4.4, p, p + _dir(j * PI / 3 + t) * 4.4], [0.0, .9, 0.0], Color.WHITE)
		else: _dot(fx, p, 1.5, Color.WHITE if i % 2 else Color("#8fcdf2"))


## A block of ice, eight sides with their own light, and its flat top.
static func _block(fx: OrbFX, p: Vector2, r: float, turn: float, sd: int, al: float, rim: Color) -> void:
	if r < 1.5: return
	var ink := I("ice", ICE)
	var out := range(8).map(func(i): return _dir(turn + i * TAU / 8) * r * (.84 + .26 * _rnd(sd * 7 + i)))
	var q := p - Vector2(1, 3)
	for i in 8: fx._plain([p, p + out[i] + out[i].normalized() * 1.6, p + out[(i + 1) % 8] + out[(i + 1) % 8].normalized() * 1.6], Color(rim, al))
	for i in 8:
		var m: Vector2 = (out[i] + out[(i + 1) % 8]).normalized()
		var lit := m.dot(Vector2(-.6, -.8))
		fx._plain([q + out[i] * .56, p + out[i], p + out[(i + 1) % 8], q + out[(i + 1) % 8] * .56], Color(ink[1] if lit > .5 else ink[2] if lit > -.25 else ink[3], al))
	for i in 8: fx._plain([q, q + out[i] * .58, q + out[(i + 1) % 8] * .58], Color(ink[1] if i % 3 else ink[0], al))
	fx.ribbon([q + out[5] * .45, q + out[1] * .1, q + out[2] * .4], [.3, 1.1, .3], Color(ink[3], al))
	fx.ribbon([q + out[4] * .5, q + out[6] * .42], [1.5, .2], Color(Color.WHITE, al))


static func _wall(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var k: Dictionary = w.s.wall
	var rim := _edge(w, I("ice", ICE)[4])
	var x: float = w.t - k.t
	var brk: float = w.t - k.brk if k.brk >= 0 else -1.0
	var melt: float = seg(w.t - k.melt, 0, .8) if k.melt >= 0 else 0.0
	for c in k.cells:
		var gone: float = brk - .012 * c.i if brk >= 0 and c.out < 0 else w.t - c.out if c.out >= 0 else -1.0
		if gone >= 0:
			if gone < .6:
				fx.bits(c.p, gone / .6, 7, BeamData.KINDS.frost.round if brk >= 0 else 26.0, 6.0, I("ice", ICE), {"seed": (w.seed + c.i * 3) % 50, "ang": 0.0}, PI, 1.7)
				if gone < .07:
					_block(fx, c.p, c.r * 1.12, c.i * .7, w.seed + c.i, 1.0, Color.WHITE)
					for j in 5: fx.ribbon([c.p, c.p + _dir(j * 1.26 + c.i) * c.r * 1.9], [2.6, 0.0], Color.WHITE)
			continue
		var up := eo((x - .02 * c.i) / .16)
		var s := 1.0 + .16 * sin(PI * clampf((x - .02 * c.i) / .22, 0, 1))      # (it comes up with a push)
		_block(fx, c.p, c.r * up * s * (1 - melt * .9), c.i * .7, w.seed + c.i, 1.0, rim)
		if c.hp < 3: fx.crack(c.p, c.i * 2.0, c.r, 1.8, Color("#2b628c"), c.i)
		if c.hp < 2: fx.crack(c.p, c.i * 2.0 + 2.4, c.r, 1.8, Color("#2b628c"), c.i + 5)
		if w.t - float(c.get("hurt", -9.0)) < .25: fx.bits(c.p, (w.t - c.hurt) / .25, 5, 22, 3.4, I("ice", ICE), {"seed": c.i, "ang": 0.0})
	for s in k.stops: if w.t - s.t < .3: fx.bits(s.p, (w.t - s.t) / .3, 7, 24, 3.4, I("ice", ICE), {"seed": int(s.t * 30) % 50, "ang": 0.0})
	for q in k.in:      # (whoever is inside is seen through it)
		if not is_instance_valid(q.e): continue
		var r: float = (q.big + 9) * eo(x / .2)
		var ink := I("ice", ICE)
		var out := range(8).map(func(i): return _dir(i * TAU / 8 + .3) * r * (.9 + .2 * _rnd(w.seed + i)))
		for i in 8:
			fx._plain([q.e.position, q.e.position + out[i], q.e.position + out[(i + 1) % 8]], Color(ink[2] if i % 3 else ink[1], .36))
			fx.ribbon([q.e.position + out[i], q.e.position + out[(i + 1) % 8]], [1.5, 1.5], rim)
		fx.ribbon([q.e.position + out[4] * .8, q.e.position + out[6] * .75], [2.2, .4], Color(1, 1, 1, .85))


# ---- sand

static func _sand(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := _off(w)
	var L: float = (w.end - 17) / SQ
	if L < .15 or off > .2: return
	fx.flow(2, _hand(w), w.way, L, maxf(0, L * off / .2), 1, .5, w.wide, t)
	fx.lines(_grains.bind(fx, w, t))


static func _grains(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.ended >= 0: return
	var o := _hand(w)
	var side: Vector2 = w.way.orthogonal()
	var ink := OrbFX.inks("sand")
	for i in 70:
		var c := t * (2.0 + .9 * _rnd(i)) + _rnd(i * 3)
		var q := fposmod(c, 1.0)
		var v := _rnd(i * 5 + int(c)) * 2 - 1
		_dot(fx, o + w.way * q * (w.end - 17) + side * v * absf(v) * (9 + 9 * q) * w.wide, .8 + .9 * _rnd(i * 7), ink[i % 3])
	for r in w.rows:      # (it files: sparks and shavings fly off)
		var e: Enemy = r[0]
		var p = e.position - w.way * e.r * .8
		for i in 9:
			var c := t * 5 + _rnd(i)
			var q := fposmod(c, 1.0)
			var d: Vector2 = (-w.way).rotated((_rnd(i * 7 + int(c) * 3) - .5) * 2.6)
			fx.ribbon([p + d * (3 + 24 * q), p + d * (9 + 30 * q)], [1.4 * (1 - q), 0.0], Color("#fff2c0") if i % 3 else Color("#ffb347"))
	if w.free < w.full and w.end >= w.free - 2:
		for i in 14:
			var q := fposmod(t * 3 + _rnd(i), 1.0)
			_dot(fx, w.o + w.way * w.free + (-w.way).rotated((_rnd(i * 3) - .5) * 2.8) * 26 * q, 1.8 * (1 - q), ink[i % 3])


# ---- steam

static func _steam(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := _off(w)
	var L: float = (w.end - 17) / SQ
	var p: float = w.s.p
	var shake = Vector2.ZERO if p < .7 or off >= 0 else w.way.orthogonal() * sin(t * 97) * 2.6 * seg(p, .7, 1)
	if L > .15 and off < .4 and not w.s.bad: fx.flow(3, _hand(w) + shake, w.way, L, maxf(0, L * off / .4), p, .75 + .4 * p, w.wide, t)
	fx.lines(_valve.bind(fx, w, t))


static func _valve(fx: OrbFX, w: Dictionary, t: float) -> void:
	var o := _hand(w)
	var p: float = w.s.p
	var off := _off(w)
	var L := []
	if w.s.bad and off >= 0:      # (one whole mass of it bursts out of your hands)
		var z := off / 1.1
		for i in 26:
			var d := _dir(i * 2.4 + w.seed) * (62 * sqrt(_rnd(i * 3)) * eo(z * 1.8) + 3)
			L.append([w.o + d - Vector2(0, 12 * z), (14 + 9 * _rnd(i * 5)) * eo(z * 5) * (1 - pow(maxf(0, z * 1.25 - _rnd(i * 7) * .25), 2))])
		ShieldFX._puffs(fx, L.filter(func(q): return q[1] > .6), 1.0, _edge(w, Color("#a5563a")))
		return
	if off > .2: return
	if p > .3:      # (leaks at the mouth)
		for i in 8:
			var c := t * 3.2 + _rnd(i)
			var q := fposmod(c, 1.0)
			var d: Vector2 = w.way.rotated((1.0 if i % 2 else -1.0) * (1.2 + .8 * _rnd(i + int(c))))
			L.append([o + d * (4 + 25 * p * q), 6.5 * p * lens(q * .9 + .1)])
		ShieldFX._puffs(fx, L.filter(func(q): return q[1] > .6), 1.0, _edge(w, Color("#a5706a")))
	_dot(fx, o, 5 + 4 * p, Color("#f0662a", .35 + .5 * p))
	_dot(fx, o, 3 + 3 * p, Color("#ffd27a").lerp(Color.WHITE, p))


# ---- light: a ray of sun

static func _ray(fx: OrbFX, w: Dictionary, t: float) -> void:
	var off := _off(w)
	var L: float = (w.end - 12) / SQ
	if L > .2 and off < .22: fx.flow(4, _hand(w), w.way, L, maxf(0, L * off / .22), 1 if off < 0 else 1 - off / .3, .45, w.wide, t)
	fx.lines(_motes.bind(fx, w, t))


static func _motes(fx: OrbFX, w: Dictionary, t: float) -> void:
	var side: Vector2 = w.way.orthogonal()
	if w.ended < 0:
		for i in 22:
			var q := fposmod(t * .22 + _rnd(i * 3), 1.0)
			_dot(fx, w.o + w.way * (20 + (w.end - 24) * q) + side * 10 * w.wide * sin(t * 1.3 + i * 2.2), 1.3 * lens(q) + .5, Color.WHITE)
		LateFX._arcs(fx, _hand(w), 9, 3, 1.0, 1.5, t * 4, LateFX.GOLD, 5)
		_dot(fx, _hand(w), 6, LateFX.SOFT)
		_dot(fx, _hand(w), 4, Color.WHITE)
		if w.free < w.full and w.end >= w.free - 2:
			_dot(fx, w.o + w.way * w.free, 13 * w.wide, Color(LateFX.SOFT, .6))
	for j in w.s.jumps:
		if not is_instance_valid(j.b): continue
		var x: float = (w.t - j.t) / .5
		if x >= 1: continue
		var b: Vector2 = j.b.position
		for i in 5:      # (five threads, each its own bend)
			var h: float = (i - 2) * 11.0
			var m: Vector2 = j.a.lerp(b, .5) + j.a.direction_to(b).orthogonal() * h
			var head := eo(x * 1.8 - i * .05)
			var tail := eo(x * 1.8 - .75 - i * .05)
			if head - tail < .03: continue
			var pts := range(9).map(func(k): return j.a.lerp(m, lerpf(tail, head, k / 8.0)).lerp(m.lerp(b, lerpf(tail, head, k / 8.0)), lerpf(tail, head, k / 8.0)))
			fx.ribbon(pts, range(9).map(func(k): return 2.6 * lens(k / 8.0)), LateFX.RIM)
			fx.ribbon(pts, range(9).map(func(k): return 1.7 * lens(k / 8.0)), LateFX.PALE)


# ---- darkness: your own shadow

static func _shadow(fx: OrbFX, w: Dictionary, t: float) -> void:
	for q in w.s.tracks:      # (what their heels leave)
		var k := 1 - seg(w.t - q.t, .5, 1.1)
		if k <= 0: continue
		var d := _dir(q.a)
		for s: float in [-5, 5]: fx.ribbon([q.p + d.orthogonal() * s - d * 7, q.p + d.orthogonal() * s, q.p + d.orthogonal() * s + d * 7], [.8, 1.5 * k, .8], Color(.13, .10, .05, .34 * k))
	if w.s.e == null: return
	var k := eo(w.t / .15) * (1 - eo(_off(w) / .4))
	var a: Vector2 = w.o
	var full: float = maxf(20, a.distance_to(w.s.e) - 30)      # (its head stops short of those it holds)
	var L := full * (k if w.ended >= 0 else 1.0)
	if L < 16 or k < .05: return
	var way: Vector2 = a.direction_to(w.s.e)
	var side := way.orthogonal()
	var n := 44
	var pts := range(n).map(func(i): return a + way * L * i / (n - 1.0) + side * 2.4 * sin(i / (n - 1.0) * L / 24 - t * 3) * lens(i / (n - 1.0)))
	var m := minf(1, L / 96)
	var ws := range(n).map(func(i):
		var u = i / (n - 1.0)
		var d = u * L / SQ
		var e = L / SQ - d
		var calm := 1 - seg(u, .75, .9)
		return SQ * (.1 + .2 * pow(u, .9) + .12 * m * exp(-pow((e - .72) / .3, 2))) * (1 + .06 * sin(d * 4 - t * 5) * calm + .04 * sin(d * 9 + t * 7) * calm) * sqrt(minf(1, d * 1.7 + .02)) * (.24 + .76 * smoothstep(.2, .62, e)) * sqrt(w.wide))
	var head := a + way * (L + 4)
	var h := minf(1, L / 72)
	var ears: bool = Save.d.get("race", "") in ["elf", "halfelf", "gnome", "goblin"]
	for z: Array in [[1.7, _edge(w, LateFX.PURPLE)], [0.0, LateFX.INK]]:
		fx.ribbon(pts, ws.map(func(x): return x + z[0]), z[1])
		fx.ribbon([head - way * 20 * h, head], [5 * h + z[0], 6 * h + z[0]], z[1])
		_dot(fx, head, 13 * h + z[0], z[1])
		if ears: for s: float in [-1, 1]: fx.ribbon([head + side * s * 8 * h, head - way * h + side * s * 15 * h, head + way * (1 + sin(t * 5)) * h + side * s * 22 * h], [5 * h + z[0], 3.4 * h + z[0], z[0] * .6], z[1])
	for i in 7:      # (night that drifts inside it)
		var c := t * .4 + _rnd(i * 3)
		var f := fposmod(c, 1.0)
		var v := (_rnd(i * 5) - .5) * 10
		fx.ribbon(range(9).map(func(j): return a + way * L * clampf(f + (j / 8.0 - .5) * .3, .12, .84) + side * v), range(9).map(func(j): return 2.4 * lens(j / 8.0) * lens(f)), Color("#2a1746"))


static func _hands(fx: OrbFX, w: Dictionary, t: float) -> void:
	for e in w.s.held:
		if not is_instance_valid(e): continue
		var x: float = w.t - w.s.held[e].t
		_grip(fx, e, mini(7, int(x / .2 * 8)) if x < .2 else 8 + int(fposmod(x, 2.094) / 2.094 * 12) % 12, w.a)
	for q in w.s.left:
		var x: float = (w.t - q.t) / .2
		if x < 1 and is_instance_valid(q.e): _grip(fx, q.e, 7 - int(x * 8), w.a)
	if w.ended >= 0: return
	for r in w.rows:      # (masters are only scratched)
		if r[0].tier != "boss": continue
		var x := fposmod(w.t, .45) / .45
		var sd := int(w.t / .45)
		var d := _dir(.9 + (sd % 3) * 1.1)
		if x < .75: for i in 3:
			var m: Vector2 = r[0].position + d.orthogonal() * (i - 1) * r[0].r * .42
			var l: float = r[0].r * (1.1 - .15 * absf(i - 1))
			var head := eo(x * 2.2)
			var tail := eo(x * 1.9 - .5)
			fx.ribbon([m + d * l * (tail * 2 - 1), m + d * l * (tail + head - 1), m + d * l * (head * 2 - 1)], [.8, 4.4, .8], LateFX.INK)
			fx.ribbon([m + d * l * (tail * 2 - 1), m + d * l * (tail + head - 1), m + d * l * (head * 2 - 1)], [0.0, 2.6, 0.0], LateFX.LIT)


static func _grip(fx: OrbFX, e: Enemy, i: int, a: float) -> void:
	var big: bool = e.r > 19
	_pic(fx, "hands3" if big else "hands", i, e.position, a + .3, clampf(e.r / (15.0 if big else 11.5), .8, 2.6))


# ---- what they wear

static func _worn(fx: OrbFX, e: Enemy, m: Dictionary, t: float) -> void:
	var p := e.position
	var s := e.get_instance_id() % 97
	# stones
	var load_: float = m.get("load", 0.0) / BeamData.KINDS.earth.most
	var fell: float = Run.time - float(m.get("fell", -9.0))
	if load_ > .02 and fell > .6:
		var n := int(4 + 15 * load_)
		for i in n:
			var k := eo(load_ * 20 - i)
			_stone(fx, p + _dir(i * 2.4 + s) * e.r * (.86 + .28 * _rnd(s + i)), (e.r * .15 + 2.2 + 1.8 * _rnd(s * 3 + i)) * k, i, s + i, ChainFX.SOIL)
	elif fell < .6:
		var rock := ChainFX.I("rock", ChainFX.ROCK)
		for i in 15: fx._bit(p + _dir(i * 2.4 + s) * (e.r * .9 + (10 + 20 * _rnd(s + i)) * eo(fell / .4)), (4 + 3.5 * _rnd(i)) * (1 - pow(fell / .6, 3)), i + fell * 4, rock[i % 3], true)
		if fell < .45: for i in 10: _dot(fx, p + _dir(i * .63 + s) * (e.r + 17 * eo(fell / .4)), 6.5 * (1 - fell / .45), Color(ChainFX.I("rock", ChainFX.ROCK)[0], .6))
	# flowers
	var bloom: bool = m.get("flower", -9.0) > Run.time
	var k: float = 1.0 if bloom else m.get("pollen", 0.0) / BeamData.KINDS.plant.blooms * .8
	if k > .03:
		var n := 6 if e.r > 17 else 4
		for i in n:
			var g := clampf(k * 1.5 - i * .9 / n, 0, .4) / .4
			if g <= .05: continue
			var c := p + _dir(i * 2.4 + .6 + s) * e.r * (.25 if i % 3 == 1 else .8)
			for z: float in [-.7, .9]: ChannelFX._flake(fx, c + _dir(i * 2.4 + z) * 5 * eo(g), _dir(i * 2.4 + z), 6 * eo(g), 2.6 * eo(g), Color("#4c8a34"))
			OrbitFX._flower(fx, c, (e.r * .17 + 3.6) * eo(g) * (1.16 if bloom else 1.0), i * 2.4 + .3 * sin(t * 1.5 + i), 1.0, Color("#2c5a2a"), t + i)
	var pop: float = Run.time - float(m.get("pop", -9.0))
	if pop < .7:
		for i in 24:
			var d := _dir(i * 2.4 + .5 * sin(pop * 5 + i))
			ChannelFX._flake(fx, m.pop_at + d * (e.r * .5 + (14 + 42 * _rnd(i * 3)) * eo(pop / .7)), _dir(i * 2.4 + pop * 9), 5.5 * (1 - pow(pop / .7, 3)), 2.6 * (1 - pow(pop / .7, 3)), [Color("#f9b3c6"), Color("#e87499"), Color("#7fbf45")][i % 3])
	if m.get("doze", -9.0) > Run.time:      # (asleep: its breath goes up in puffs of pollen)
		for i in 3:
			var q := fposmod(t * .55 + i / 3.0, 1.0)
			_dot(fx, p + Vector2(e.r * .5 + 9 * q, -e.r * .5 - 24 * q), 1.5 + 3.0 * q * (1 - pow(q, 5)), Color("#ffe066", 1 - pow(q, 4)))
	# light
	var lit: float = m.get("lit", 0.0)
	if lit > .03:
		for i in int(3 + 6 * lit):
			var a := i * 2.4 + s
			var l: float = e.r * minf(1, .25 + lit)
			var pts := [p + _dir(a) * 2, p + _dir(a + .35) * l * .45, p + _dir(a - .1) * l * .75, p + _dir(a + .22) * l]
			fx.ribbon(pts, [2.4, 2.9, 2.2, .5], Color(LateFX.GOLD, .95))
			fx.ribbon(pts, [1.3, 1.6, 1.1, 0.0], Color.WHITE)
		if lit > .7: fx.ring(p, e.r + 3 + 2 * sin(t * 30), 2.0 * seg(lit, .7, 1), LateFX.SOFT)
	var z: float = Run.time - float(m.get("burst", -9.0))
	if z < .5:
		var c: Vector2 = m.burst_at
		var R: float = BeamData.KINDS.light.round
		if z < .12: _dot(fx, c, e.r * 1.3 + 10, Color.WHITE)
		fx.ring(c, R * eo(z / .4), 4 * (1 - z / .5), LateFX.SOFT)
		for i in 18:
			var d := _dir(i * TAU / 18 + _rnd(s + i) * .3)
			var l := R * (.5 + .5 * _rnd(s * 3 + i))
			var head := l * eo(z / .3)
			fx.ribbon([c + d * head * seg(z, .05, .5), c + d * head * .7, c + d * head], [0.0, 3.2 * (1 - z / .5), 0.0], LateFX.PALE if i % 2 else LateFX.GOLD)

class_name ShieldFX
## Your shields as they are seen (v0.182), painted with OrbFX as the rest, after the owner's own drawings of them: an arc before you that moves while it is up, gives
## where it is struck and ends in its own way. A perfect block lights all of it from that point, with a golden edge. ground: under the creatures; top: over them.

const SQ := 48.0
const GOLD := ["#fff6d0", "#ffcf4a", "#c9791a"]
const DUST := Color("#c9bd8a")
const FLAME := ["#fff2c0", "#ffb347", "#f0662a", "#b3301a"]
const WHITE_HOT := ["#ffffff", "#fff6b8", "#ffdf6a", "#ff9d2b"]
const WAVE := ["#eaf8ff", "#8fccff", "#3f96ea", "#1f57ac"]
const SLAB := ["#ecd2a2", "#c49a66", "#906841", "#5b4029"]
const TOMB := ["#a08ca2", "#6e5c6c", "#4e3f4e", "#2f2532"]
const AIR := ["#ffffff", "#dfe9ed", "#b9cbd3", "#8399a3"]
const BOLT := ["#fffbd6", "#ffe14a", "#e8a21c"]
const IRON := ["#f6fbff", "#c3d2df", "#8096ac", "#4f6074"]
const HEDGE := ["#c9ea7a", "#7fbf45", "#4c8a34", "#2c5a2a"]
const ROSE := ["#ffe1e8", "#f58fa8", "#d1486c", "#8a2447"]
const ICE := ["#ffffff", "#cfeeff", "#8fcdf2", "#5a9cd0", "#356c9e"]
const SAND := ["#fbe9bd", "#e6ca8f", "#cfa968", "#a57f45"]
const MIST := ["#ffffff", "#f8ebe8", "#ead3ce", "#c9a29d"]
const GLASS := [["#ff8f86", "#e2453f", "#9c2230"], ["#ffd27a", "#f3a12c", "#b3661a"], ["#b9ec9a", "#58b85a", "#2c7a48"], ["#9fd6ff", "#3f8fe6", "#2355a8"], ["#d9b0ff", "#9458dc", "#5a2f9c"]]
const DARK := ["#b78bff", "#6d3fb8", "#2a1746", "#0b0712"]
const OUT := {"fire": "#5a1a0a", "water": "#0f2f63", "earth": "#1f140b", "wind": "#5d727c", "lightning": "#6b4300", "steel": "#1c2733", "plant": "#1c3a18", "frost": "#1d3f5c",
	"sand": "#5d4423", "steam": "#7d5f5b", "light": "#2b2430", "dark": "#1a0f33"}

static var _c := {}
static func I(name: String, from: Array) -> Array:
	if not _c.has(name): _c[name] = from.map(func(c): return Color(c))
	return _c[name]
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static var _at := Vector2.ZERO      # (the middle of the one being drawn)
static func _o() -> Vector2: return _at
static func sp(a: float, r: float) -> Vector2: return _o() + _dir(a) * r * SQ
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func near(a: float, h: float, w: float) -> float: return exp(-pow(wrapf(a - h, -PI, PI) / w, 2))
## It thins out toward its two ends.
static func ends(v: float, k := 6.0) -> float: return clampf((1 - absf(v)) * k, 0, 1)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)

## How far up it is, 0 to 1.
static func up(w: Dictionary) -> float: return eo(w.T / ShieldData.RISES) if w.down < 0 else 1 - seg(w.T - w.down, 0, ShieldData.DROPS)
static func _edge(w: Dictionary) -> Color: return Effects.rim(w.el) if int(w.mods.get("tier", 0)) > 0 else Color(OUT[w.el])
## How much it gives at an angle, now (from 0 up to 1 where it has just been struck, and back).
static func dent(w: Dictionary, a: float) -> float:
	var k := 0.0
	for b in w.hits: if b.e < .5: k += near(a, b.a, .28) * exp(-b.e * 7) * cos(b.e * 18)
	return clampf(k, -.6, 1)
static func _white(w: Dictionary) -> bool: return Shields.white > 0 and is_same(w, Run.shield)


## A band along the arc: `r` and `wide` are functions of where along it, -1 to 1. In squares.
static func _arc(fx: OrbFX, w: Dictionary, r: Callable, wide: Callable, c: Color, from := -1.0, to := 1.0, n := 18) -> void:
	var pts := []
	var ws := []
	for i in n + 1:
		var v := lerpf(from, to, float(i) / n)
		pts.append(sp(w.ang + v * w.half, r.call(v)))
		ws.append(maxf(0, wide.call(v)) * SQ)
	fx.ribbon(pts, ws, c)


## A piece of the arc between two places and two distances.
static func _tile(fx: OrbFX, w: Dictionary, a: float, b: float, r0: float, r1: float, c: Color) -> void:
	fx._plain([sp(w.ang + a * w.half, r0), sp(w.ang + b * w.half, r0), sp(w.ang + b * w.half, r1), sp(w.ang + a * w.half, r1)], c)


static func ground(fx: OrbFX, t: float) -> void:
	for q in Shields.ice:
		if q.get("big", false):
			fx.lines(BarrierFX.rink.bind(fx, q))
			continue
		fx.lines(_rink.bind(fx, q))
		fx.lines(ShieldSeekFX.rim_ice.bind(fx, q))
	for w in Run.SHIELDS:
		if not Effects._on_view({"storey": w.storey, "x": Shields.o(w).x, "y": Shields.o(w).y}): continue
		fx.lines(_under.bind(fx, w, t))


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.SHIELDS:
		if not Effects._on_view({"storey": w.storey, "x": Shields.o(w).x, "y": Shields.o(w).y}): continue
		fx.lines(_shown.bind(fx, w, t))
		for b in w.hits:
			_held(fx, w, b, t)
			ShieldSeekFX.shot(fx, w, b, t)
	var d: Dictionary = Shields.decoy
	if not d.is_empty():      # (what is left of you in it, over the pale shape that LateFX.Shapes lays)
		var ci := fx.get_parent()
		var a := minf(1, (Run.time - d.from) / .2) * (1 - seg(Run.time, d.till, d.till + .3))
		for q in d.pic:
			if not q.has("t"): continue
			ci.draw_set_transform_matrix(Transform2D(d.look, Vector2.ONE, 0, d.p) * q.x)
			if q.from.has_area(): ci.draw_texture_rect_region(q.t, q.r, q.from, Color(1, .97, .95, .42 * a))
			else: ci.draw_texture_rect(q.t, q.r, false, Color(1, .97, .95, .42 * a))
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	fx.lines(_rest.bind(fx, t))


# ---- under

static func _under(fx: OrbFX, w: Dictionary, t: float) -> void:
	_at = Shields.o(w)
	w = ShieldSeekFX.view(w)
	ShieldSeekFX.ground(fx, w, t)
	var u := up(w)
	var o := _o()
	# its shadow
	if u > 0 and not w.el in ["wind", "lightning", "fire", "light", "dark"] and not w.has("fell"):
		_arc(fx, w, func(_v): return .9, func(v): return .17 * ends(v) * u, Color(0, 0, 0, .22))
	match w.el:
		"fire": if u > 0: _arc(fx, w, func(_v): return .9, func(v): return .3 * ends(v) * u, Color("#ff9d2b", .2))
		"steel":
			var k := u
			var pf: bool = Run.time < Shields.edge and w.hits.any(func(b): return b.pf)
			if pf: k = 1.0
			if k > 0: TrapFX._circle(fx, o, .62 * SQ, k, t * (2.2 if pf else .7), Color(GOLD[0] if pf else IRON[1], k), Color(GOLD[2] if pf else IRON[3], k), 1.7 if pf else 1.2)
		"light":
			if u > 0:
				for i in 5: for m in 4: _tile(fx, w, -1 + i * .4, -.6 + i * .4, 1.02 + m * .09, 1.02 + (m + 1) * .09, Color(GLASS[i][0], .26 * (1 - m * .23) * u))
		"earth": if w.has("fell"): _slab_down(fx, w, true)
		"dark": _pool(fx, w)
	for b in w.hits:
		# you hold your ground: dust at your feet
		if b.pf and b.e < .42 and w.get("at") == null:
			var q := eo(b.e / .42)
			for i in 12:
				var a: float = b.a + PI + (_rnd(b.seed + i) - .5) * 4.4
				_dot(fx, o + _dir(a) * (12 + 20 * q * (.5 + _rnd(i + 3))), (2.2 + 2.4 * _rnd(i + 7)) * (1 - q), Color(DUST, .85))


static func _pool(fx: OrbFX, w: Dictionary) -> void:
	var s := shade(w)
	if s.is_empty(): return
	var o := _o()
	var pts := range(9).map(func(i): return o.lerp(s.p, i / 8.0))
	fx.ribbon(pts, range(9).map(func(i): return 7.0 * s.a * (.8 + .3 * sin(i * 1.4))), Color(DARK[3], .72))
	_dot(fx, s.p, 12 * s.a, Color(DARK[3], .72))


static func _rink(fx: OrbFX, q: Dictionary) -> void:
	var ink := I("ice", ICE)
	var k: float = eo(q.t / .16) * (1 - seg(q.t, K_LASTS - .4, K_LASTS))
	for z: Array in [[1.0, Color(ink[3], .8)], [.93, Color(ink[1], .72)]]:
		var pts := PackedVector2Array()
		for i in 22:
			var a := i * TAU / 22
			pts.append(q.p + _dir(a) * q.R * k * z[0] * (.9 + .1 * sin(a * 3 + q.seed) + .05 * sin(a * 7 + q.seed)))
		ChannelFX._poly(fx, pts, z[1])
	for i in 6:
		var p: Vector2 = q.p + _dir(i * 1.9 + q.seed) * q.R * k * (.25 + .45 * _rnd(q.seed + i))
		var v = _dir(-.7) * q.R * .16 * k
		fx.ribbon([p - v, p, p + v], [0.0, 1.5, 0.0], Color(1, 1, 1, .85))
const K_LASTS := 3.0


# ---- the shield

static func _shown(fx: OrbFX, w: Dictionary, t: float) -> void:
	_at = Shields.o(w)
	w = ShieldSeekFX.view(w)
	var u := up(w)
	if u > .02:
		match w.el:
			"fire": _fire(fx, w, u, t)
			"water": _water(fx, w, u, t)
			"earth": if not w.has("fell"): _slab(fx, w, u * ShieldSeekFX.sunk(w))
			"wind": _wind(fx, w, u, t)
			"lightning": _mesh(fx, w, u, t)
			"steel": _fan(fx, w, u)
			"plant": _hedge(fx, w, u, t)
			"frost": _pane(fx, w, u)
			"sand": _sand(fx, w, u, t)
			"steam": _steam(fx, w, u, t)
			"light": _window(fx, w, u)
	if w.el == "dark": _guard(fx, w)
	if w.el == "earth" and w.has("fell"): _slab_down(fx, w, false)
	if w.down >= 0: _ends(fx, w, w.T - w.down)
	for b in w.hits:
		_blow(fx, w, b, t)
		if b.pf and u > 0 and b.e < .34 and w.el != "dark" and not w.has("fell"): _golden(fx, w, b)
	ShieldSeekFX.top(fx, w, t)
	if _white(w) and w.el != "dark" and not w.has("fell"): _arc(fx, w, func(_v): return .84, func(v): return .2 * ends(v), Color.WHITE)


## The golden edge, that opens from where you were struck.
static func _golden(fx: OrbFX, w: Dictionary, b: Dictionary) -> void:
	var a := 1 - seg(b.e, .16, .34)
	var mid: float = wrapf(b.a - w.ang, -PI, PI) / w.half
	var q := maxf(.25, eo(b.e / .1)) * 2
	for r: float in [.58, 1.1]:
		for k in 2:
			var c := Color(GOLD[2] if k == 0 else GOLD[0], a)
			_arc(fx, w, func(_v): return r, func(v): return (.045 if k == 0 else .022) * ends(v, 5), c, maxf(-1, mid - q), minf(1, mid + q))


static func _fire(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var hot: bool = w.hits.any(func(b): return b.pf and b.e < .3)
	var ink := I("whitehot", WHITE_HOT) if hot else I("flame", FLAME)
	var rim := _edge(w)
	_arc(fx, w, func(_v): return .84, func(v): return .13 * ends(v) * u + .035, rim)
	var tongues := []
	for i in 21:
		var v := lerpf(-.95, .95, i / 20.0)
		var a: float = w.ang + v * w.half
		var f := fposmod(t * (2.6 + _rnd(i)) + _rnd(i * 3), 1.0)
		var L := (.34 + .3 * _rnd(i + 5) + .14 * sin(t * 19 + i * 2.1)) * (.55 + .45 * ends(v, 3)) * (1 - .62 * dent(w, a)) * u
		tongues.append([sp(a, .76), _dir(a + .3 * sin(t * 9 + i * 1.7)), L * SQ, (.085 + .03 * _rnd(i)) * SQ * u, f])
	for z: Array in [[1.0, 1.0, 1.6, rim], [1.0, 1.0, 0.0, ink[3]], [.8, .84, 0.0, ink[2]], [.58, .62, 0.0, ink[1]], [.34, .4, 0.0, ink[0]]]:
		for g in tongues:
			var p: Vector2 = g[0]
			var L: float = g[2] * z[0] + z[2]
			var o: Vector2 = g[1].orthogonal()
			fx.ribbon([p - g[1] * 7, p, p + g[1] * L * .35 + o * 1.5, p + g[1] * L * .7 - o * 1.5, p + g[1] * L], [g[3] * .5 * z[1] + z[2], g[3] * z[1] + z[2], g[3] * .85 * z[1] + z[2], g[3] * .45 * z[1] + z[2] * .7, 0.0], z[3])
	for g in tongues.slice(0, 21, 2):      # (sparks that go up from it)
		_dot(fx, g[0] + g[1] * g[2] * (.7 + 1.1 * g[4]), 1.8 * (1 - g[4]) * u, ink[1])


static func _water(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var ink := I("wave", WAVE)
	var taut: bool = w.hits.any(func(b): return b.pf and b.e < .34)
	var mid := func(v: float) -> float:
		var a: float = w.ang + v * w.half
		return .84 - .16 * dent(w, a) + (0.0 if taut else .018 * sin(v * 9 - t * 9))
	_arc(fx, w, mid, func(v): return (.2 * ends(v, 4) + .035) * u, _edge(w))
	_arc(fx, w, mid, func(v): return .2 * ends(v, 4) * u, ink[3])
	_arc(fx, w, func(v): return mid.call(v) - .02, func(v): return .155 * ends(v, 4) * u, ink[2])
	_arc(fx, w, func(v): return mid.call(v) - .07 + .012 * sin(v * 14 + t * 12), func(v): return .05 * ends(v, 4) * u, ink[1])
	_arc(fx, w, func(v): return mid.call(v) - .09 + .015 * sin(v * 11 + t * 8), func(v): return .017 * ends(v, 4) * u, ink[0])
	# its crest, that never stops breaking
	for i in 17:
		var v := lerpf(-.93, .93, i / 16.0)
		var a: float = w.ang + v * w.half
		var r: float = mid.call(v) + .17 + .03 * sin(t * 13 + i * 2.3)
		var k := (.04 + .07 * _rnd(i * 5 + 1)) * SQ * u * ends(v, 4)
		_dot(fx, sp(a, r - .02 * _rnd(i)), k + .9, ink[2])
		_dot(fx, sp(a, r - .02 * _rnd(i)), k, ink[0])


static func _rock(w: Dictionary) -> Array: return I("tomb", TOMB) if w.fell.pf else I("slab", SLAB)
## A rough slab, on its edge: from above, its top and the face it turns to them.
static func _slab(fx: OrbFX, w: Dictionary, u: float) -> void:
	var ink := I("tomb", TOMB) if w.has("dark") else I("slab", SLAB)
	var c := sp(w.ang, .88)
	var v := _dir(w.ang)
	var o := v.orthogonal()
	var h: float = .84 * SQ * minf(1.3, w.half / .95) * (.7 + .3 * u)
	var top_ := []
	for i in 7: top_.append(c + o * lerpf(-h, h, i / 6.0) + v * (-6.5 + 2.4 * (_rnd(w.seed + i) - .5)) * u)
	var front := []
	for i in 7: front.append(c + o * lerpf(-h, h, i / 6.0) * .97 + v * (4.0 + 3.0 * (_rnd(w.seed + i * 3) - .5)) * u)
	var foot := []
	for i in 7: foot.append(front[i] + v * 5.5 * u)
	var rim := _edge(w)
	_strip(fx, top_, foot, rim, 2.0)
	_strip(fx, front, foot, ink[3])
	for i in 6: fx._plain([top_[i], top_[i + 1], front[i + 1], front[i]], ink[1] if i % 2 else ink[1].lerp(ink[0], .35))
	for i in 5: _dot(fx, top_[i].lerp(front[i + 1], .5), 1.3 + _rnd(i + w.seed), ink[2])
	fx.ribbon(top_, [0.0, 1.0, 1.2, 1.2, 1.2, 1.0, 0.0], ink[0])
	if w.T < .3:      # (it shoulders the ground aside as it comes up)
		var q = w.T / .3
		for i in 12: _dot(fx, sp(w.ang + lerpf(-1, 1, i / 11.0) * w.half, 1.05 + .3 * q * _rnd(i)), 4.5 * (1 - q) * (.5 + _rnd(i + 2)), ink[2])


## Between two edges of as many points.
static func _strip(fx: OrbFX, a: Array, b: Array, c: Color, more := 0.0) -> void:
	for i in a.size() - 1: fx._plain([a[i], a[i + 1], b[i + 1], b[i]], c)
	if more > 0:
		var round_ := a.duplicate()
		var back := b.duplicate()
		back.reverse()
		round_.append_array(back)
		round_.append(a[0])
		var ws := []
		ws.resize(round_.size())
		ws.fill(more)
		fx.ribbon(round_, ws, c)


static func _slab_down(fx: OrbFX, w: Dictionary, below: bool) -> void:
	var f: Dictionary = w.fell
	var d: Dictionary = ShieldData.KINDS.earth
	var i := 1 if f.pf else 0
	var ink := _rock(w)
	var v := _dir(f.a)
	var o := v.orthogonal()
	var q := seg(f.e, .1, d.falls[i])
	q *= q
	var half: float = f.get("half", d.half)      # (Seeking: the second one is smaller)
	var L: float = lerpf(12, f.get("long", d.long[i]), q)
	var foot: Vector2 = f.p + v * f.get("from", d.from)
	var stays: float = d.falls[i] + d.lies[i]
	var gone := seg(f.e, stays, stays + .45)
	var lift := sin(q * PI) * .12      # (its far end comes nearer to you as it goes over)
	var sd := int(f.p.x) + int(f.p.y)
	var P := func(x: float, y: float) -> Vector2: return foot + v * x * L + o * y * half * (1 + lift * x)
	if below:
		if gone < 1:
			var c := Color(0, 0, 0, .28 * (1 - gone))
			fx._plain([P.call(0, -1) + Vector2(3, 4), P.call(0, 1) + Vector2(3, 4), P.call(.95, .97) + Vector2(5, 7), P.call(.95, -.97) + Vector2(5, 7)], c)
		return
	if gone >= 1: return
	var gold := I("gold", GOLD)
	if gone <= 0:
		# one rough stone, its far corners worn
		var side := []
		for z: Array in [[0, -1], [0, -.35], [.02, .3], [0, 1], [.4, 1.02], [.74, .97], [.93, .78], [1.0, .35], [.98, -.1], [1.0, -.5], [.9, -.86], [.68, -1.0], [.3, -.97]]:
			side.append(P.call(z[0] + (.03 * (_rnd(sd + side.size()) - .5) if z[0] > 0 else 0.0), z[1] * (1 - .05 * _rnd(sd + side.size() * 3))))
		var m: Vector2 = P.call(.5, 0)
		var full := PackedVector2Array(side)
		var ring := side.duplicate()
		ring.append(side[0])
		ChannelFX._poly(fx, full, ink[3])
		var ws := []
		ws.resize(ring.size())
		ws.fill(1.9)
		fx.ribbon(ring, ws, _edge(w))
		var thick := Vector2(-1.6, -3.0)      # (its top, over the edge it shows)
		ChannelFX._poly(fx, PackedVector2Array(side.map(func(p): return m + (p - m) * .965 + thick * .6)), ink[1])
		ChannelFX._poly(fx, PackedVector2Array(side.map(func(p): return m + (p - m) * Vector2(.8, .8) + thick * 1.4)), ink[1].lerp(ink[0], .3))
		for n in 13:
			var c: Vector2 = P.call(.1 + .8 * _rnd(sd + n), (_rnd(sd + n * 5) - .5) * 1.6)
			var R := 1.4 + 2.6 * _rnd(n + 3)
			_dot(fx, c, R, ink[2])
			_dot(fx, c + Vector2(.7, .8), R * .62, ink[1])
		# split from top to bottom, and across
		var lines := []
		for z: Array in [[[0, .02], [.2, .12], [.4, -.04], [.62, .1], [.82, -.03], [1, .06]], [[.42, -.04], [.34, -.4], [.47, -.7], [.4, -1]], [[.62, .1], [.7, .42], [.58, .7], [.66, 1]], [[.2, .12], [.13, .5], [.2, .78]], [[.82, -.03], [.75, -.38], [.84, -.62]]]:
			lines.append(z.map(func(p): return P.call(p[0], p[1] * .97)))
		for g in lines:
			var k: int = g.size()
			var thin := clampf(L / 44, .25, 1)
			fx.ribbon(g, range(k).map(func(n): return 2.7 * thin * (1 - .55 * n / k)), Color(gold[2]) if f.pf else ink[3])
			if f.pf:
				fx.ribbon(g, range(k).map(func(n): return 1.8 * thin * (1 - .55 * n / k)), gold[1])
				fx.ribbon(g, range(k).map(func(n): return .85 * thin * (1 - .55 * n / k)), gold[0])
	else:
		# in pieces, none like another
		var rows := 5 if f.pf else 3
		for r in rows:
			for c in 3:
				var s := sd + r * 7 + c * 3
				var k := 1 - gone * (.7 + .5 * _rnd(s))
				if k <= 0: continue
				var p: Vector2 = P.call((r + .5 + .35 * (_rnd(s + 1) - .5)) / rows, (c - 1) * .64 + .2 * (_rnd(s + 2) - .5)) + (o * (c - 1) * 15 + v * (_rnd(s) - .3) * 14) * eo(gone)
				var n := 4 + int(_rnd(s + 5) * 2.9)
				var R := minf(L / rows, half * .64) * (.52 + .14 * _rnd(s + 7)) * k
				var pts := PackedVector2Array()
				for z in n: pts.append(p + _dir(_rnd(s) * 6 + gone * (_rnd(s + 3) - .5) * 2 + z * TAU / n + .5 * (_rnd(s + z) - .5)) * R * (.8 + .4 * _rnd(s + z * 2)))
				ChannelFX._poly(fx, PackedVector2Array(Array(pts).map(func(z): return p + (z - p) * (1 + 2.4 / maxf(R, 2)))), _edge(w))
				ChannelFX._poly(fx, pts, ink[2])
				ChannelFX._poly(fx, PackedVector2Array(Array(pts).map(func(z): return p + (z - p) * .74 + Vector2(-.8, -1.2) * k)), ink[1])
				if f.pf: fx.ribbon([pts[0], p, pts[n / 2]], [.4, 1.3 * k, .4], gold[1].lerp(gold[2], gone))
	# the dust of the fall
	var z: float = f.e - d.falls[i]
	if z >= 0 and z < .45:
		var e := eo(z / .45)
		for n in 22:
			var side := 1 if n % 2 else -1
			var p: Vector2 = foot + v * L * _rnd(n) + o * side * (half + 16 * e * _rnd(n + 9)) if n < 15 else foot + v * (L + 16 * e * _rnd(n)) + o * (_rnd(n + 1) * 2 - 1) * half
			_dot(fx, p, 6.5 * (1 - e) * (.5 + .6 * _rnd(n + 4)), Color(ink[0].lerp(ink[1], _rnd(n + 6)), .9))


static func _wind(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var ink := I("air", AIR)
	var soft := _edge(w)
	for i in 13:
		var run := fposmod(t * (1.5 + .7 * _rnd(i)) + _rnd(i * 5), 1.0)
		var way := 1 if i % 3 else -1
		var mid := lerpf(-1.25, 1.25, run) * way
		var L := .5 + .35 * _rnd(i + 2)
		var r := .66 + .5 * i / 12.0
		var k := sin(run * PI) * u
		var f := func(v): return r - .12 * dent(w, w.ang + v * w.half) + .05 * sin(v * 3 + i)
		var g := func(v): return maxf(0, 1 - pow((v - mid) / L, 2)) * (.034 + .022 * _rnd(i + 8)) * k
		var a := maxf(-1.1, mid - L)
		var b := minf(1.1, mid + L)
		if b - a < .1: continue
		_arc(fx, w, f, func(v): return g.call(v) * 1.5, Color(soft, .55), a, b, 12)
		_arc(fx, w, f, g, Color(ink[i % 3], .95), a, b, 12)
	for i in 8:      # (leaves and dust)
		var run := fposmod(t * (1.1 + .5 * _rnd(i + 20)) + _rnd(i * 7), 1.0)
		var a: float = w.ang + lerpf(-1.1, 1.1, run) * w.half
		var p := sp(a, .7 + .45 * _rnd(i + 11))
		if i % 2: _dot(fx, p, 1.6 * u, DUST)
		else: ChannelFX._flake(fx, p, _dir(a + PI / 2 + sin(t * 8 + i)), 4.2 * u, 1.8 * u, Color("#7f9a4e") if i % 4 else Color("#b98a4a"))


static func _mesh(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var ink := I("bolt", BOLT)
	var f := int(t * 15)
	var lit: bool = w.hits.any(func(b): return b.pf and b.e < .25)
	for pass_ in 3:
		for j in 3:
			var pts := []
			var ws := []
			for i in 13:
				var v := i / 6.0 - 1
				var a: float = w.ang + v * w.half
				var d := dent(w, a)
				pts.append(sp(a, .84 + (_rnd(f * 7 + j * 31 + i) - .5) * (.34 + .3 * d) * ends(v, 2.2)))
				ws.append((2.5 if lit else 1.8) * pow(1 - absf(v), .55) * u * [2.0, 1.0, .5][pass_] + ([.8, 0.0, 0.0][pass_] if absf(v) < 1 else 0.0))
			fx.ribbon(pts, ws, _edge(w) if pass_ == 0 else ink[1] if pass_ == 1 and j != 1 else ink[2] if pass_ == 1 else ink[0])
	for i in 6: _dot(fx, sp(w.ang + (_rnd(f + i * 3) * 2 - 1) * w.half * .9, .66 + .4 * _rnd(f * 3 + i)), 1.5 * u, ink[0])


static func _fan(fx: OrbFX, w: Dictionary, u: float) -> void:
	var ink := I("iron", IRON)
	var rim := _edge(w)
	for i in 7:
		var j: int = [0, 6, 1, 5, 2, 4, 3][i]
		var v := (j - 3) / 3.0 * .86 * u
		var a: float = w.ang + v * w.half
		var d := dent(w, a)
		var half: float = .165 * w.half / .95
		var r := 1.0 - .09 * d
		var q := func(da: float, rr: float) -> Vector2: return sp(a + da * half, rr)
		var body := [q.call(-1.0, .66), q.call(1.0, .66), q.call(1.12, r), q.call(-1.12, r)]
		var tip: Vector2 = q.call(0.0, r + .085)
		_strip(fx, [body[0], body[1]], [body[3], body[2]], rim, 1.7)
		fx._plain([body[3], tip, body[2]], rim)
		fx.ribbon([body[3], tip, body[2]], [1.7, 1.7, 1.7], rim)
		fx._plain(body, ink[2])
		fx._plain([body[3], tip, body[2]], ink[1])
		fx._plain([body[0], q.call(0.0, .66), tip, body[3]], ink[1])
		fx._plain([q.call(-.75, .7), q.call(-.45, .7), q.call(-.4, r - .02), q.call(-.8, r - .02)], ink[0])
		_dot(fx, q.call(.35, .72), 1.5, ink[3])


static func _hedge(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var ink := I("hedge", HEDGE)
	var open := 0.0
	for b in w.hits: if b.pf: open = maxf(open, eo(b.e / .16))
	var r := func(j: int, v: float) -> float: return .84 - .13 * dent(w, w.ang + v * w.half) + .11 * sin(v * 7 + j * TAU / 3 + .3 * sin(t * 2)) * ends(v, 3)
	for i in 9:
		var v := lerpf(-.94, .94, i / 8.0)
		var a: float = w.ang + v * w.half
		_leaf(fx, sp(a, r.call(0, v) + (.17 if i % 2 else -.17)), a + (.4 if i % 2 else 2.7) + .15 * sin(t * 4 + i), 9.5 * u, ink)
	for j in 3:
		_arc(fx, w, func(v): return r.call(j, v), func(v): return (.056 * ends(v, 8) + .028) * u, _edge(w))
		for i in 8:
			var v := lerpf(-.92, .92, (i + j / 3.0) / 8)
			var a: float = w.ang + v * w.half
			var out := _dir(a + (.35 if (i + j) % 2 else PI - .35))
			var p := sp(a, r.call(j, v))
			fx._plain([p + out.orthogonal() * 2.2 * u, p + out * 7.5 * u, p - out.orthogonal() * 2.2 * u], _edge(w))
		_arc(fx, w, func(v): return r.call(j, v), func(v): return .05 * ends(v, 8) * u, ink[2] if j != 1 else ink[3])
		_arc(fx, w, func(v): return r.call(j, v) - .014, func(v): return .015 * ends(v, 8) * u, ink[1])
	for i in 6:
		var v := lerpf(-.82, .82, i / 5.0)
		_rose(fx, sp(w.ang + v * w.half, r.call(1, v) + (.08 if i % 2 else -.06)), (4.2 + 4.2 * open) * u, open, i * 1.3)


static func _leaf(fx: OrbFX, p: Vector2, a: float, L: float, ink: Array) -> void:
	var v := _dir(a)
	var pts := [p, p + v * L * .3, p + v * L * .6, p + v * L]
	fx.ribbon(pts, [1.2, L * .27 + 1.2, L * .23 + 1.0, 0.0], ink[3])
	fx.ribbon(pts, [.3, L * .25, L * .2, 0.0], ink[1])
	fx.ribbon([p, p + v * L * .8], [.8, 0.0], ink[0])


static func _rose(fx: OrbFX, p: Vector2, r: float, open: float, s: float) -> void:
	if r < 1: return
	var ink := I("rose", ROSE)
	_dot(fx, p, r * .8 + 1.2, ink[3])
	if open > .1:
		for z: Array in [[5, .62, .48, 2, 1], [4, .32, .4, 1, 0]]:
			for i in z[0]:
				var q: Vector2 = p + _dir(s + i * TAU / z[0] + z[1]) * r * z[1] * open
				_dot(fx, q, r * z[2] + .7, ink[3])
				_dot(fx, q, r * z[2], ink[z[3]])
				_dot(fx, q - Vector2(.8, 1), r * z[2] * .5, ink[z[4]])
	else:
		_dot(fx, p, r * .72, ink[2])
		_dot(fx, p - Vector2(.7, .8), r * .42, ink[1])
	_dot(fx, p, r * .2, ink[3])


static func _pane(fx: OrbFX, w: Dictionary, u: float) -> void:
	var ink := I("ice", ICE)
	var rim := _edge(w)
	var a := .3 + .7 * u
	_arc(fx, w, func(_v): return .82, func(_v): return .19 * u + .035, rim)
	for i in 5:
		var x := -1 + i * .4
		var y := x + .4
		var r1 := .82 + (.17 if i % 2 else .2) * u
		var r0 := .82 - .16 * u
		_tile(fx, w, x, y, r0, r1, Color(ink[2 if i % 2 else 1], a))
		_tile(fx, w, x, y, r0, r0 + .05, Color(ink[3], a))
		_tile(fx, w, x, y, r1 - .06, r1, Color(ink[0], a))
		fx._plain([sp(w.ang + (x + .08) * w.half, r1 - .05), sp(w.ang + (x + .15) * w.half, r1 - .05), sp(w.ang + (x + .27) * w.half, r0 + .05), sp(w.ang + (x + .2) * w.half, r0 + .05)], Color(1, 1, 1, .9 * a))
		if i > 0: fx.ribbon([sp(w.ang + x * w.half, r0), sp(w.ang + x * w.half, r1)], [.9, .9], ink[3])
	# the star where it was struck
	for b in w.hits:
		var q := eo(b.e / (.2 if b.pf else .08))
		var c: float = wrapf(b.a - w.ang, -PI, PI) / w.half
		for j in 9:
			var way := _dir(j * TAU / 9 + b.seed)
			var L := (1.5 if b.pf else .38) * q * (.6 + .4 * _rnd(b.seed + j))
			var pts := []
			for n in 4:
				var v: Vector2 = way.rotated(.2 * (1 if n % 2 else -1)) * L * n / 3.0
				pts.append(sp(w.ang + clampf(c + v.x, -1, 1) * w.half, clampf(.84 + v.y * .5, .67, .99)))
			fx.ribbon(pts, [1.6, 1.3, 1.0, 0.0], ink[4])
			fx.ribbon(pts, [.7, .6, .4, 0.0], ink[0])


static func _sand(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var ink := I("sand", SAND)
	var fist := 0.0
	for b in w.hits: if b.pf: fist = maxf(fist, 1 - seg(b.e, .3, .5))
	var mid := func(v: float) -> float: return .84 - .26 * dent(w, w.ang + v * w.half) * (1 - fist)
	var bands := []
	for i in 6: bands.append([[-.15, -.09, -.03, .03, .09, .15][i], -.86 - .2 * sin(t * 5 + i * 2.4), .86 + .2 * sin(t * 4.3 + i * 1.7 + 1)])
	_arc(fx, w, mid, func(v): return .2 * u * ends(v, 4) + .03, _edge(w))
	for z: Array in [[_edge(w), .06], [ink[3], .055], [ink[2], .04]]:
		for g in bands: _arc(fx, w, func(v): return mid.call(v) + g[0], func(v): return z[1] * u * minf(1, minf(v - g[1], g[2] - v) * 7 + .05) + (.016 if z[1] == .06 else 0.0), z[0], g[1], g[2], 9)
	for i in 6:
		var g: Array = bands[i]
		var f := fposmod(t * .9 + _rnd(i), 1.0)
		var a := lerpf(g[1], g[2], f * .6)
		var b := lerpf(g[1], g[2], .35 + f * .6)
		_arc(fx, w, func(v): return mid.call(v) + g[0], func(v): return .024 * u * sin((v - a) / (b - a) * PI), ink[0] if i % 2 else ink[1], a, b, 7)
	for i in 22:
		var v := lerpf(-1, 1, fposmod(_rnd(i) + t * .16 * (1 + i % 3), 1.0))
		var out := (_rnd(i * 7 + 2) - .5) * (.36 if i % 3 else .62)
		_dot(fx, sp(w.ang + v * w.half, mid.call(v) + out), (.55 + .7 * _rnd(i + 7)) * u, ink[i % 4])


static func _puffs(fx: OrbFX, L: Array, a := 1.0, rim := Color("#7d5f5b")) -> void:
	var ink := I("mist", MIST)
	for p in L: _dot(fx, p[0], p[1] + 1.5 if p[1] > .6 else 0.0, Color(rim, a))
	for p in L: _dot(fx, p[0], p[1], Color(ink[3], a))
	for p in L: _dot(fx, p[0] - Vector2(.05, .08) * p[1], p[1] * .88, Color(ink[2], a))
	for p in L: _dot(fx, p[0] - Vector2(.12, .16) * p[1], p[1] * .66, Color(ink[1], a))
	for i in L.size(): if i % 2 == 0: _dot(fx, L[i][0] - Vector2(.22, .27) * L[i][1], L[i][1] * .36, Color(ink[0], a))


static func _steam(fx: OrbFX, w: Dictionary, u: float, t: float) -> void:
	var L := []
	for i in 19:
		var v := lerpf(-.94, .94, i / 18.0)
		var a: float = w.ang + v * w.half
		var hole := 0.0
		for b in w.hits: hole = maxf(hole, near(a, b.a, .2) * (1 - seg(b.e, .1, .3)))
		L.append([sp(a, .84 + (i % 3 - 1) * .085 + .02 * sin(t * 7 + i) - .12 * hole), (.125 + .03 * sin(t * 9 + i * 2.1) + .02 * (i % 2)) * SQ * (1 - .55 * hole) * u * ends(v, 7)])
	for i in 6:      # (it hisses out in little puffs)
		var f := fposmod(t * 2.2 + i * .37, 1.0)
		var a: float = w.ang + lerpf(-.85, .85, _rnd(i * 3 + int(t * 2.2 + i * .37))) * w.half
		L.append([sp(a, .98 + .32 * eo(f)), .075 * SQ * (1 - f) * u])
	_puffs(fx, L, 1.0, _edge(w))


static func _window(fx: OrbFX, w: Dictionary, u: float) -> void:
	var lead := Color("#3a3340")
	_arc(fx, w, func(_v): return .82, func(_v): return .19 * u + .03, _edge(w))
	for i in 5:
		var x := -1 + i * .4
		var g := 0.0
		for b in w.hits: g = maxf(g, (1.0 if b.pf else near(w.ang + (x + .2) * w.half, b.a, .28)) * (1 - seg(b.e, .1, .45)))
		var c: Array = I("glass%d" % i, GLASS[i])
		var at := func(q: float) -> float: return .82 + q * u
		_tile(fx, w, x, x + .4, at.call(-.15), at.call(-.02), c[2].lerp(Color.WHITE, .75 * g))
		_tile(fx, w, x, x + .2, at.call(-.02), at.call(.15), c[0].lerp(Color.WHITE, .75 * g))
		_tile(fx, w, x + .2, x + .4, at.call(-.02), at.call(.15), c[1].lerp(Color.WHITE, .75 * g))
		fx._plain([sp(w.ang + (x + .05) * w.half, at.call(.0)), sp(w.ang + (x + .1) * w.half, at.call(.0)), sp(w.ang + (x + .16) * w.half, at.call(.125)), sp(w.ang + (x + .08) * w.half, at.call(.125))], Color.WHITE)
		if i > 0: fx.ribbon([sp(w.ang + x * w.half, at.call(-.16)), sp(w.ang + x * w.half, at.call(.16))], [1.1, 1.1], lead)
	_arc(fx, w, func(_v): return .82 - .02 * u, func(_v): return .012, lead)
	for r: float in [-.165, .165]:
		_arc(fx, w, func(_v): return .82 + r * u, func(_v): return .026, Color(GOLD[2]))
		_arc(fx, w, func(_v): return .82 + r * u, func(_v): return .012, Color(GOLD[0]))


# ---- a blow, as it lands

static func _blow(fx: OrbFX, w: Dictionary, b: Dictionary, t: float) -> void:
	var e: float = b.e
	var i := 1 if b.pf else 0
	var v := _dir(b.a)
	var c := sp(b.a, 1.0)
	var by = b.by if is_instance_valid(b.by) else null
	var on: Vector2 = by.position if by != null and by.hp > 0 else b.last
	match w.el:
		"fire":
			if b.has("from") and e < .62:
				var ink := I("whitehot", WHITE_HOT) if b.pf and e < .3 else I("flame", FLAME)
				var q := eo(seg(e, .05, .24))
				var out := seg(e, .26, .62)
				var n := 5 if b.pf else 4
				var L: float = b.long * q
				var half: float = ShieldData.KINDS.fire.half[i]
				var o := v.orthogonal()
				for z: Array in [[1.0, 2.0, Color(OUT.fire)], [1.0, 0.0, ink[3]], [.8, 0.0, ink[2]], [.58, 0.0, ink[1]], [.34, 0.0, ink[0]]]:
					# its far edge, tongue by tongue: [how far, how much to one side]
					var row := []
					for j in n * 2 + 1:
						var tip := j % 2 == 1
						var s := clampf(j / float(n) - 1 + (.13 * (_rnd(b.seed + j * 7) - .5) if j > 0 and j < n * 2 else 0.0), -1, 1)
						row.append(Vector2(L * z[0] * (1 - .42 * s * s) * ((.8 + .2 * _rnd(b.seed + j)) if tip else .7 - .22 * _rnd(b.seed + j)) + z[1] * (1.6 if tip else .7), s * half * z[0] * q * (1.0 if tip else .9) + z[1] * s + 2 * sin(t * 30 + j) * z[0]))
					var flat := [Vector2(-6, -4 * z[0] - z[1])]
					for g: Array in [[.12, .3], [.35, .68], [.68, .95]]: flat.append(Vector2(row[0].x * g[0], row[0].y * g[1] - z[1] * .6))
					for j in row.size():
						if j > 0:      # (the tongues are slim at the tip and join below)
							var a: Vector2 = row[j] if j % 2 else row[j - 1]
							var low: Vector2 = row[j - 1] if j % 2 else row[j]
							var two := [Vector2(lerpf(low.x, a.x, .12), lerpf(low.y, a.y, .42)), Vector2(lerpf(low.x, a.x, .5), lerpf(low.y, a.y, .78))]
							if j % 2 == 0: two.reverse()
							flat.append_array(two)
						flat.append(row[j])
					for g: Array in [[.68, .95], [.35, .68], [.12, .3]]: flat.append(Vector2(row[-1].x * g[0], row[-1].y * g[1] + z[1] * .6))
					flat.append(Vector2(-6, 4 * z[0] + z[1]))
					if out < .25: ChannelFX._poly(fx, PackedVector2Array(flat.map(func(g): return b.from + v * g.x + o * g.y)), z[2])
				if out > 0:      # (and it breaks into flames that go up)
					for z: Array in [[1.0, 1.7, Color(OUT.fire)], [1.0, 0.0, ink[3]], [.72, 0.0, ink[2]], [.42, 0.0, ink[1]]]:
						for j in (20 if b.pf else 11):
							var s := _rnd(b.seed + j * 3) * 2 - 1
							var x: float = b.long * (.25 + .65 * _rnd(b.seed + j)) * (1 + .12 * out)
							var k := (1 - out) * (.6 + .6 * _rnd(j + 3)) * seg(out, .12, .3)
							if k > .05: ChannelFX._drop(fx, b.from + v * x + o * s * half * (.25 + .75 * x / b.long), v.rotated(s * .5 + .4 * sin(j * 2.0 + e * 9)), (15 * z[0] + z[1] * 2) * k, (5.2 * z[0] + z[1]) * k, Color(0, 0, 0, 0), z[2])
		"water":
			if e < .5:      # (ripples from there)
				for j in 3:
					var q := seg(e, j * .06, .3 + j * .06)
					if q > 0 and q < 1: _arc(fx, w, func(_v): return .84 + (j - 1) * .07, func(_v): return .02 * (1 - q), Color(WAVE[0], .95), maxf(-1, _v(w, b) - q * .8), minf(1, _v(w, b) + q * .8), 10)
			if b.near and not b.only and e < .75:
				var q := eo(e / .3)
				var out := seg(e, .36, .75)
				var L := (34.0 + 26 * i) * q
				for z: Array in [[1.0, 1.7, Color(OUT.water)], [1.0, 0.0, Color(WAVE[3])], [.78, 0.0, Color(WAVE[2])], [.4, 0.0, Color(WAVE[1])]]:
					var pts := []
					var ws := []
					for j in 9:
						var x := j / 8.0
						pts.append(sp(b.a, .95) + v * L * x + v.orthogonal() * 2.5 * sin(x * 7 + t * 16))
						ws.append((13 + 8 * x) * z[0] * (1 - out) * sqrt(maxf(0, 1 - pow(x, 6))) + z[1] * (1 - out))
					fx.ribbon(pts, ws, z[2])
				for j in 9:
					var s := j / 4.0 - 1
					_dot(fx, sp(b.a, .95) + v * (L + 3 - 7 * s * s) + v.orthogonal() * s * 20, (4.6 + 2 * _rnd(j)) * (1 - out) * q + .9 * (1 - out), Color(WAVE[2]))
					_dot(fx, sp(b.a, .95) + v * (L + 3 - 7 * s * s) + v.orthogonal() * s * 20, (4.0 + 2 * _rnd(j)) * (1 - out) * q, Color(WAVE[0]))
		"wind": _whirl(fx, w, b, t)
		"lightning":
			for q in b.get("arcs", []):
				var z: float = e - q[3]
				if z > .4: continue
				var from = sp(b.a, .95) if q[0] == null else q[0].position if is_instance_valid(q[0]) else q[4]
				var to: Vector2 = q[1].position if is_instance_valid(q[1]) and q[1].hp > 0 else q[2]
				var f := int(z * 15)
				var k := 1 - seg(z, .2, .4)
				var ink := I("bolt", BOLT)
				for j in (3 if b.pf and q[0] == null else 2): fx.bolt(from, to, ((3.4 if b.pf else 2.6) if j == 0 else 1.3) * k, f * 5 + j * 11 + b.seed, [ink[0], ink[1]], Color(OUT.lightning, k), false)
				if z < .22: fx.bits(to, z / .22, 8, 26, 3.0, ink, {"ang": 0.0, "seed": b.seed})
		"steel":
			if e < .3: fx.bits(c, e / .3, 9 + 7 * i, 34 + 18 * i, 3.4, [Color.WHITE, Color("#ffe9a8"), Color("#f1bf4b")], {"ang": b.a, "seed": b.seed}, 1.3, 2.2)
			if b.pf and e < .5:      # (it rings)
				for j in 2:
					var q := seg(e, j * .09, .4 + j * .1)
					if q > 0 and q < 1: fx.ring(_o(), 48 + 26 * eo(q), 3.0 * (1 - q), Color(GOLD[1 - j], 1 - q * .4))
		"plant":
			if e < .6:
				var ink := I("hedge", HEDGE)
				for j in (18 if b.pf else 7):
					var q := eo(e / .6)
					var a: float = b.a + (_rnd(b.seed + j) - .5) * (5.0 if b.pf else 2.4)
					var p := sp(b.a, .95) + _dir(a) * q * (62.0 if b.pf else 28.0) * (.35 + .65 * _rnd(j + 3))
					var k := 1 - pow(e / .6, 3)
					if b.pf and j % 3: ChannelFX._flake(fx, p, _dir(a + e * 6 + j), 5.0 * k, 2.5 * k, Color(ROSE[j % 3]))
					else: _leaf(fx, p, a + e * 5, 8.5 * k, ink)
			if b.near and by != null and not b.only: _bound(fx, by, sp(b.a, .9), b, t)
			if not b.only and w.has("healed"): _heal(fx, on if b.near else c, e, 10 if b.pf else 5)
		"frost": _cold(fx, w, b, by, on)
		"sand":
			if b.pf and e > .02 and e < .72: _fist(fx, b, e)
			elif e < .4:
				var q := eo(e / .4)
				for j in 14: _dot(fx, c + _dir(b.a + (_rnd(b.seed + j) - .5) * 2.4) * (5 + 27 * q * (.4 + .6 * _rnd(j + 3))), (1.2 + 1.5 * _rnd(j + 5)) * (1 - q), Color(SAND[j % 4]))
		"steam":
			if e < 1.0:
				var L := []
				var full: float = ShieldData.KINDS.steam.cloud * .8
				for j in 18:
					var d := full * sqrt((j + .3) / 18) * eo(e / .3)
					L.append([sp(b.a, .75) + _dir(j * 2.39996) * d + Vector2(0, -5) * e, (9.6 + 4.6 * _rnd(j + 4)) * minf(1, e * 9) * (1 - pow(seg(e, .26 + .22 * _rnd(j * 3), .62 + .3 * _rnd(j * 3)), 2))])
				_puffs(fx, L.filter(func(p): return p[1] > .8), .95)
			if b.pf and e < .5:
				var q := eo(e / .5)
				var L := []
				for j in 24: L.append([_o() + _dir(j * TAU / 24 + _rnd(j) * .2) * (26 + 48 * q) * (.93 + .14 * _rnd(j + 5)), (3.4 + 2.4 * _rnd(j + 2)) * (1 - q)])
				_puffs(fx, L.filter(func(p): return p[1] > .6), .95)
		"light": _rays(fx, w, b)
		"dark": if not b.near and not b.only and e < .5: _gulp(fx, w, b, e)


static func _v(w: Dictionary, b: Dictionary) -> float: return wrapf(b.a - w.ang, -PI, PI) / w.half


static func _whirl(fx: OrbFX, w: Dictionary, b: Dictionary, t: float) -> void:
	var ink := I("air", AIR)
	var o := _o()
	var soft := Color(OUT.wind, .55)
	if b.has("turn"):
		var m := 1.0
		var e = b.by if is_instance_valid(b.by) else null
		var secs: float = ShieldData.KINDS.wind.turns * clampf(absf(b.turn[1]) / (PI * 1.5), .75, 1.35) if b.pf else ShieldData.KINDS.wind.slips
		var q: float = clampf(b.e / secs, 0, 1)
		var after := seg(b.e, secs, secs + .28)
		if after < 1:
			var a1: float = b.turn[0] + b.turn[1] * (q if b.pf else 1 - (1 - q) * (1 - q))
			for j in (6 if b.pf else 4):
				var L: float = minf(absf(a1 - b.turn[0]), 2.6 - .25 * j) * (1 - after)
				var r: float = b.turn[2] + (j - 2.5) * 6.5
				var pts := []
				var ws := []
				for n in 17:
					var x := n / 16.0
					pts.append(o + _dir(a1 - signf(b.turn[1]) * L * (1 - x) + j * .06) * r)
					ws.append((2.7 - .28 * absf(j - 2.5)) * sin(minf(1, x * 1.08) * PI * .92) * m)
				fx.ribbon(pts, ws.map(func(x): return x * 1.5), soft)
				fx.ribbon(pts, ws, ink[j % 3])
				if b.pf and j == 2: fx.ribbon(pts, ws.map(func(x): return x * .6), Color(GOLD[1]))
	if b.has("flung"):
		var z: float = Run.time - b.flung[0]
		if z < .5:
			var d := _dir(b.flung[2])
			var far := 145 * eo(z / .4)
			var k := 1 - seg(z, .2, .5)
			for j in 6:
				var side := d.orthogonal() * (j - 2.5) * 7
				var from: Vector2 = b.flung[1] + side + d * far * .25 * _rnd(j)
				var to: Vector2 = b.flung[1] + side * .7 + d * far * (.75 + .2 * _rnd(j + 4))
				fx.ribbon([from, from.lerp(to, .5), to], [0.0, 2.6 * k, .4], soft)
				fx.ribbon([from, from.lerp(to, .5), to], [0.0, 1.7 * k, .2], ink[j % 3])
	if b.pf and b.e < .3 and not b.has("turn"):
		var q := eo(b.e / .3)
		for j in 5:
			var pts := []
			for n in 13: pts.append(o + _dir(b.a + q * 4.7 * n / 12.0 + j * .1) * (40 + j * 5))
			fx.ribbon(pts, range(13).map(func(n): return 2.0 * sin(n / 12.0 * PI) * (1 - q)), ink[j % 3])


## Two shoots out of the hedge that close on it.
static func _bound(fx: OrbFX, e: Enemy, from: Vector2, b: Dictionary, t: float) -> void:
	var holds: float = b.get("holds", ShieldData.KINDS.plant.holds[1 if b.pf else 0])
	var g := eo(seg(b.e, .02, .16)) * (1 - seg(b.e, holds, holds + .2))
	if g <= 0: return
	var ink := I("hedge", HEDGE)
	var r: float = e.r + 7
	var h := e.position.direction_to(from).angle()
	for side in [-1, 1]:
		var pts := []
		for i in 25:
			var x := i / 24.0 * g
			var p: Vector2 = e.position + _dir(h - side * (.4 + x * 4.4)) * lerpf(r + 4, r - 4, x) + Vector2(sin(t * 26 + i) * .5, 0)
			pts.append(from.lerp(p, minf(1, x * 5)))
		var w := func(k: float) -> Array: return range(25).map(func(i): return k * (1 - .7 * i / 24.0))
		fx.ribbon(pts, w.call(4.2), Color(OUT.plant))
		for i in range(6, 25, 4):
			var d: Vector2 = (pts[i] - e.position).normalized()
			fx._plain([pts[i] + d.orthogonal() * 2, pts[i] + d * 7 * g, pts[i] - d.orthogonal() * 2], Color(OUT.plant))
		fx.ribbon(pts, w.call(2.9), ink[2])
		fx.ribbon(pts, w.call(1.0), ink[1])
		if b.pf: _rose(fx, pts[15], 6 * g, 1.0, side * 1.0)


static func _heal(fx: OrbFX, from: Vector2, e: float, n: int) -> void:
	var o := _o()
	for i in n:
		var q := seg(e, .14 + i * .05, .56 + i * .05)
		if q <= 0 or q >= 1: continue
		q = q * q * (3 - 2 * q)
		var p := from.lerp(o, q) + (o - from).normalized().orthogonal() * sin(i * 2.4) * 22 * sin(q * PI)
		_dot(fx, p, 4.4 * (1 - .4 * q), Color(HEDGE[3]))
		_dot(fx, p, 3.2 * (1 - .4 * q), Color("#c8ff5e"))
		_dot(fx, p - Vector2(.8, .8), 1.2, Color.WHITE)
	var z := seg(e, .5, 1.1)
	if z > 0 and z < 1:
		for i in 3:
			var p := o + _dir(i * TAU / 3 - .7) * 18 + Vector2(0, -12 * z)
			var k := 5 * sin(z * PI)
			for q: Array in [[k + 1.4, Color(HEDGE[3])], [k, Color(HEDGE[0])]]:
				var s: float = q[0]
				var m := s * .36 + (.6 if q[0] > k else 0.0)
				fx._plain([p + Vector2(-s, -m), p + Vector2(s, -m), p + Vector2(s, m), p + Vector2(-s, m)], q[1])
				fx._plain([p + Vector2(-m, -s), p + Vector2(m, -s), p + Vector2(m, s), p + Vector2(-m, s)], q[1])


static func _shard(fx: OrbFX, p: Vector2, a: float, s: float, c: Color) -> void:
	var v := _dir(a)
	var o := v.orthogonal()
	fx._plain([p + v * (s + 1.6), p + o * (s * .62 + 1.3), p - v * (s * .8 + 1.4), p - o * (s * .55 + 1.3)], Color(OUT.frost))
	fx._plain([p + v * s, p + o * s * .62, p - v * s * .8, p - o * s * .55], c)


static func _cold(fx: OrbFX, w: Dictionary, b: Dictionary, by, on: Vector2) -> void:
	var ink := I("ice", ICE)
	var e: float = b.e
	var v := _dir(b.a)
	if e < .3:
		var q := eo(e / .3)
		for j in (13 if b.pf else 8): _shard(fx, sp(b.a, 1.0) + _dir(b.a + (_rnd(b.seed + j) - .5) * 2.4) * q * 26 * (.4 + .6 * _rnd(j + 3)), j * 1.3 + e * 6, (2.2 + 2.6 * _rnd(j)) * (1 - q), ink[j % 2])
	if b.only or b.has("far"): return
	if b.near and by != null and by.hp > 0:
		var secs: float = ShieldData.KINDS.frost.freezes if b.pf else ShieldData.KINDS.frost.chills
		var g := eo(seg(e, .1 if b.pf else 0.0, .22)) * (1 - seg(e, minf(secs, b.life - .2) - .15, minf(secs, b.life - .2)))
		if b.pf and e > .03 and e < .2:      # (the star runs off the plate and into it)
			for j in 5:
				var a := sp(b.a + (j - 2) * .13, 1.0)
				var to := a.lerp(on, seg(e, .03, .16))
				fx.ribbon([a, a.lerp(to, .5), to], [2.4, 1.8, 0.0], ink[j % 2])
		if g > 0 and not b.pf:
			# the arm it struck with
			var p: Vector2 = by.position - v * by.r * .85 + v.orthogonal() * by.r * .35
			for j in 5: _shard(fx, p + _dir(j * 1.4 + 1) * 4 * g, b.a + PI + (j - 2) * .5, (5.5 + 2 * _rnd(j)) * g, ink[j % 3])
		elif g > 0:
			var r: float = by.r + 11
			var pts := PackedVector2Array()
			for j in 7: pts.append(by.position + _dir(j * TAU / 7 + .3) * r * g * (.92 + .16 * _rnd(b.seed + j)))
			ChannelFX._poly(fx, pts, Color(ink[2], .42))
			for j in 7:
				var a: Vector2 = pts[j]
				var z: Vector2 = pts[(j + 1) % 7]
				var m = by.position
				fx._plain([a, z, z.lerp(m, .24), a.lerp(m, .24)], Color(ink[0 if j in [3, 4] else 1 if j in [2, 5] else 3], .85))
				fx.ribbon([a, z], [1.5, 1.5], Color(OUT.frost))
	elif not b.near and e < 1.6:
		# what they threw, in a lump of ice that falls and breaks
		var p: Vector2 = b.p + v * lerpf(50, 65, seg(e, .02, .2))
		if e < .2:
			_shard(fx, p, b.a + PI + e * 5, 13, ink[2])
			_shard(fx, p - Vector2(1, 2), b.a + PI + e * 5, 7, ink[0])
		else:
			var z := 1 - seg(e, 1.3, 1.6)
			for j in 5: _shard(fx, p + _dir(j * TAU / 5 + .5) * 10 * eo(seg(e, .2, .36)) * (.8 + .4 * _rnd(j)), j * 2.1, (5.0 + 2 * _rnd(j + 2)) * z, ink[j % 3])


## A hand of sand comes out over it and shuts.
static func _fist(fx: OrbFX, b: Dictionary, e: float) -> void:
	var ink := I("sand", SAND)
	var go := eo(seg(e, .02, .1))
	var shut := smoothstep(.07, .18, e)
	var out := seg(e, .5, .72)
	var v := _dir(b.a)
	var o := v.orthogonal()
	var k := 1 - out * .7
	var c := _o()
	var P := func(x: float, y: float) -> Vector2: return c + (v * x + o * y) * SQ
	var limbs := []      # ([points, widths])
	limbs.append([[P.call(.7, 0), P.call(.85 + .1 * go, 0), P.call(.8 + .42 * go, 0)], [8.0, 11.0, 13.5]])
	for i in 4:
		var y := (i - 1.5) * .165
		var x := .98 + .32 * go
		limbs.append([[P.call(x - .12, y), P.call(x + .17 * go, y * 1.1), P.call(x + (.4 - .2 * shut) * go, y * 1.12), P.call(x + (.6 - .56 * shut) * go, y * (1.15 - .2 * shut))], [4.6, 4.7, 4.3, 3.4]])
	limbs.append([[P.call(.85, .26), P.call(.98 + .12 * go, .4 - .1 * shut), P.call(1.1 + .16 * go, .42 - .34 * shut)], [5.0, 4.6, 3.4]])
	var a := 1 - out
	var rim := Color(GOLD[1]) if e < .34 else Color(OUT.sand)
	for z: Array in [[2.2, rim, 1.0, Vector2.ZERO], [0.0, ink[3], 1.0, Vector2.ZERO], [0.0, ink[2], .78, Vector2(-.8, -1.1)], [0.0, ink[1], .5, Vector2(-1.4, -1.9)]]:
		for L in limbs:
			var ws: Array = L[1].map(func(x): return x * k * z[2] + z[0])
			fx.ribbon(L[0].map(func(p): return p + z[3]), ws, Color(z[1], a))
			_dot(fx, L[0][-1] + z[3], ws[-1], Color(z[1], a))
			_dot(fx, L[0][0] + z[3], ws[0], Color(z[1], a))
		if z[2] == 1.0 and z[0] == 0.0:      # (between the fingers)
			for i in 3: fx.ribbon([P.call(1.02, (i - 1) * .165), P.call(1.3 + .2 * go, (i - 1) * .18)], [1.3, .4], Color(OUT.sand, a))
	for i in 14: _dot(fx, P.call(.85 + .75 * _rnd(i * 3) * go, (_rnd(i) - .5) * .8) + v * out * 12, (1.0 + 2.4 * out * (1 - out) * _rnd(i + 5)) * (1 - out * .6), Color(ink[i % 4], a))


static func _rays(fx: OrbFX, w: Dictionary, b: Dictionary) -> void:
	var e: float = b.e
	if b.has("rays") and e < .64:
		var on := eo(seg(e, .02, .14))
		var out := 1 - seg(e, .3, .62)
		var wide := 6.4 if b.pf else 4.6
		for z: Array in [[1.0, 1.5, -1], [1.0, 0.0, 1], [.62, 0.0, 0], [.24, 0.0, 3]]:
			for i in 5:
				var d := _dir(b.a + (i - 2) * ShieldData.KINDS.light.fan)
				var L: float = b.rays[i] * on
				var c: Color = Color("#4a3a52", out) if z[2] == -1 else Color.WHITE if z[2] == 3 else Color(GLASS[i][z[2]])
				var pts := []
				var ws := []
				for n in 7:
					var x := n / 6.0
					pts.append(b.from + d * L * x)
					ws.append(wide * z[0] * (.35 + .75 * x) * out * minf(1, (1 - x) * 5) + z[1] * out * minf(1, (1 - x) * 5 + .2))
				fx.ribbon(pts, ws, c)
	if e < .4:
		var q := eo(e / .4)
		for j in (18 if b.pf else 9):
			var a: float = b.a + (_rnd(b.seed + j) - .5) * 2.6
			ChannelFX._flake(fx, sp(b.a, 1.0) + _dir(a) * (5 + 32 * q * (.4 + .6 * _rnd(j + 3))), _dir(a), 4.6 * (1 - q), 1.7 * (1 - q), Color(GLASS[j % 5][0]))
		if q < .8: LateFX._star(fx, sp(b.a, 1.0), (15.0 if b.pf else 10.0) * (1 - q), b.a, Color.WHITE)


## Your own shadow, stood up: shoulders, a head and two long arms with claws, open wide until it closes them on something.
static func _guard(fx: OrbFX, w: Dictionary) -> void:
	var s := shade(w)
	if not s.is_empty(): figure(fx, s)


## Your shadow on its feet: {p, look, a, white, hand, claw, slash, on, shut}.
static func figure(fx: OrbFX, s: Dictionary) -> void:
	var v := _dir(s.look)
	var o := v.orthogonal()
	var k: float = lerpf(.35, 1.0, s.a)
	var P := func(x: float, y: float) -> Vector2: return s.p + (v * x + o * y) * k
	var open: float = 1 - s.shut
	var parts := []      # ([points, widths])
	for side in [-1, 1]:
		var hand := Vector2(31 - 5 * open + 5 * s.claw * (1 if side == s.hand else 0), side * lerpf(7, 31, open))
		if s.claw > 0 and side == s.hand: hand.y *= 1 - 1.5 * s.claw
		parts.append([[P.call(-3, side * 9), P.call(3, side * lerpf(16, 18, open)), P.call(17, side * lerpf(20, 27, open)), P.call(hand.x, hand.y)], [6.0, 5.6, 4.2, 3.4]])
		for c in 3:
			var d := Vector2(1, side * (.55 * open - .15) + (c - 1) * .5).normalized() * 9
			parts.append([[P.call(hand.x, hand.y), P.call(hand.x + d.x * .55, hand.y + d.y * .55 + (c - 1)), P.call(hand.x + d.x, hand.y + d.y)], [1.9, 1.5, 0.0]])
	parts.append([[P.call(-4, -14), P.call(-1, -7), P.call(0, 0), P.call(-1, 7), P.call(-4, 14)], [5.5, 8.5, 9.5, 8.5, 5.5]])
	for i in 4:      # (it is torn, where it comes out of you)
		var y := (i - 1.5) * 7.5
		parts.append([[P.call(-4, y), P.call(-13, y * .9 + sin(Run.time * 9 + i) * 1.5), P.call(-22 - 4 * _rnd(i), y * .8 + sin(Run.time * 7 + i * 2) * 3)], [5.4, 3.6, 0.0]])
	var white: bool = s.white
	for z: Array in [[1.7, Color.WHITE if white else Color(DARK[0]), 1.0, Vector2.ZERO], [.4, Color.WHITE if white else Color(DARK[3]), 1.0, Vector2.ZERO], [0.0, Color.WHITE if white else Color(DARK[2]), .72, Vector2(-.5, -.8)], [0.0, Color.WHITE if white else Color("#432470"), .4, Vector2(-1.1, -1.6)]]:
		for g in parts:
			var ws: Array = g[1].map(func(x): return (x * z[2] + (z[0] if x > 0 else z[0] * .3)) * k)
			fx.ribbon(g[0].map(func(p): return p + z[3]), ws, z[1])
			if g[1][0] > 5: _dot(fx, g[0][0] + z[3], ws[0], z[1])
	var head: Vector2 = P.call(5, 0)
	_dot(fx, head, 8.6 * k, Color.WHITE if white else Color(DARK[0]))
	_dot(fx, head, 7.4 * k, Color.WHITE if white else Color(DARK[3]))
	_dot(fx, head + Vector2(-.7, -.9), 5.8 * k, Color.WHITE if white else Color(DARK[2]))
	_dot(fx, head + Vector2(-1.6, -2), 3.2 * k, Color.WHITE if white else Color("#5a3493"))
	# the cut its claws leave
	if s.slash > 0 and s.slash < 1:
		for i in 3:
			var pts := []
			for n in 9:
				var a: float = s.hand * lerpf(.95, -.95, n / 8.0 * minf(1, s.slash * 2.4))
				pts.append(s.on - v * 6 + v.rotated(a) * (17 + i * 5.5) - v * 12)
			var q: float = 1 - s.slash
			fx.ribbon(pts, range(9).map(func(n): return 2.4 * q * sin(n / 8.0 * PI)), Color(DARK[1]))
			fx.ribbon(pts, range(9).map(func(n): return 1.3 * q * sin(n / 8.0 * PI)), Color("#e6d5ff"))


## The shadow swallows what they threw.
static func _gulp(fx: OrbFX, w: Dictionary, b: Dictionary, e: float) -> void:
	var s := shade(w)
	if s.is_empty(): return
	var c: Vector2 = s.p + _dir(s.look) * 20
	var r := 11.5 * sin(seg(e, .02, .48) * PI)
	_dot(fx, c, r + 1.7, Color(DARK[0]))
	_dot(fx, c, r, Color(DARK[3]))
	for i in 3:
		var pts := []
		for n in 9: pts.append(c + _dir(i * TAU / 3 - e * 16 + n / 8.0 * 2.6) * r * (1 - n / 8.0 * .9))
		fx.ribbon(pts, range(9).map(func(n): return 1.5 * (1 - n / 8.0)), Color(DARK[0]))


## What they threw, while the shield has it: swimming in the wave, going round you, or on its way into the shadow.
static func _held(fx: OrbFX, w: Dictionary, b: Dictionary, t: float) -> void:
	_at = Shields.o(w)
	if b.shot.is_empty(): return
	var ci := fx.get_parent()
	if b.get("held", false):
		var sway: float = w.ang + (b.a - w.ang) * cos(b.e * 5.5) * (1 - .2 * b.e)
		Effects.orb(ci, sp(sway, .82), b.shot.r * .7, b.shot.el, 0, t, "orb", _dir(sway + PI / 2), 0.0)
	elif b.has("bend") and b.bend.on:
		var B: Dictionary = b.bend
		var way: Vector2 = B.at - B.get("was", B.at - _dir(b.a))
		if way.length() > .5: B.way_now = way
		B.was = B.at
		Effects.orb(ci, B.at, b.shot.r * (1.0 if b.pf else .85), b.shot.el, 0, t, "orb", B.get("way_now", _dir(b.a + PI)).normalized(), 20.0)
	elif w.el == "dark" and not b.only and b.e < .3:
		var s := shade(w)
		if s.is_empty(): return
		var q := seg(b.e, .08, .3)
		Effects.orb(ci, sp(b.a, 1.05).lerp(s.p + _dir(s.look) * 20, q), b.shot.r * (1 - q * .8), b.shot.el, 0, t, "orb", _dir(b.a + PI), 0.0)


# ---- its end

static func _ends(fx: OrbFX, w: Dictionary, z: float) -> void:
	var q := z / .5
	if q >= 1: return
	var a := func(i: int, n: int) -> float: return w.ang + lerpf(-.92, .92, (i + _rnd(i)) / n) * w.half
	match w.el:
		"fire": for i in 14: _dot(fx, sp(a.call(i, 14), .9 + .35 * q * _rnd(i)), 2.6 * (1 - q) * (.5 + _rnd(i + 2)), Color(FLAME[1 + i % 3]))
		"water":
			for i in 9:
				var p := sp(a.call(i, 9), .86 + .1 * _rnd(i + 1)) + Vector2(0, 5) * q
				_dot(fx, p, (6.0 + 3 * _rnd(i)) * (1 - q * q) * minf(1, z * 14) + .8, Color(WAVE[3], 1 - q))
				_dot(fx, p, (5.4 + 3 * _rnd(i)) * (1 - q * q) * minf(1, z * 14), Color(WAVE[2 if i % 2 else 1], 1 - q))
		"earth":
			if not w.has("fell"): for i in 12: _dot(fx, sp(a.call(i, 12), .9 + .2 * q * _rnd(i)), 5 * (1 - q) * (.5 + .6 * _rnd(i + 2)), Color(SLAB[i % 3]))
		"wind": for i in 7: ChannelFX._flake(fx, sp(a.call(i, 7) + q * .5, .9 + .4 * q), _dir(i + q * 5), 4 * (1 - q), 1.7 * (1 - q), Color("#7f9a4e"))
		"lightning": for i in 9: _dot(fx, sp(a.call(i, 9), .84 + .25 * (_rnd(i) - .5)), 2 * (1 - q * 1.6), Color(BOLT[i % 2]))
		"steel": for i in 9: ChannelFX._flake(fx, sp(a.call(i, 9), .85 - .2 * q), _dir(i * 2.0 + q * 3), 4 * (1 - q), 1.4 * (1 - q), Color(IRON[i % 3]))
		"plant": for i in 13: _leaf(fx, sp(a.call(i, 13), .74 + .3 * _rnd(i + 3) + .14 * q), i * 1.9 + q * 3, 9 * (1 - q * q), I("hedge", HEDGE))
		"frost": for i in 13: _shard(fx, sp(a.call(i, 13), .72 + .26 * _rnd(i + 3) + .2 * q), i * 1.3 + q * 2, (3.4 + 2.6 * _rnd(i + 1)) * (1 - q * q), Color(ICE[i % 3]))
		"sand": for i in 26: _dot(fx, sp(a.call(i, 26), .7 + .3 * _rnd(i + 3)) + Vector2(0, 7) * q * _rnd(i + 8), 1.9 * (1 - q), Color(SAND[i % 4]))
		"steam":
			var L := []
			for i in 9: L.append([sp(a.call(i, 9), .85 + .25 * q), 6.5 * (1 - q)])
			_puffs(fx, L.filter(func(p): return p[1] > .7), .95)
		"light": for i in 18: ChannelFX._flake(fx, sp(a.call(i, 18), .7 + .28 * _rnd(i + 3) + .2 * q), _dir(i + q * 3), 4.4 * (1 - q), 2.4 * (1 - q), Color(GLASS[i % 5][i % 2]))


# ---- what goes on afterwards, round you and elsewhere

static func _rest(fx: OrbFX, t: float) -> void:
	_at = Run.P.position
	ShieldSeekFX.hand(fx)
	# the sand that stays with you: thicker, and quick, where it is needed
	var g: Dictionary = Shields.guard
	if not g.is_empty() and Run.time < g.till + .3:
		var ink := I("sand", SAND)
		var al := eo((Run.time - g.from) / .3) * (1 - seg(Run.time, g.till, g.till + .3))
		var o := _o()
		var R := 30.0
		if g.get("foe") != null:      # (round whoever it was in front of, and not round you)
			if not is_instance_valid(g.foe) or g.foe.hp <= 0: g.till = minf(g.till, Run.time)
			else:
				o = g.foe.position
				R = g.foe.r + 16
		var hit = g.stops[-1] if not g.stops.is_empty() and Run.time - g.stops[-1][1] < .35 else null
		var n: int = maxi(g.n, 1 if hit != null else 0)
		for j in n:
			var c: float = t * 3.1 + j * TAU / maxi(n, 1)
			var thick := 1.0
			if hit != null and j == 0:
				var q = 1 - (Run.time - hit[1]) / .35
				c = lerp_angle(c, hit[0] + .5, q)
				thick = 1 + .8 * q
			for z: Array in [[Color(OUT.sand), 2.5], [ink[3], 1.9], [ink[2], 1.35], [ink[0], .5]]:
				for i in 5:
					var L := (1.5 if n > 1 else 2.3) * (.55 + .45 * _rnd(i + j)) * al
					var r := R + ((i * 2) % 5 - 2) * 2.1 * thick
					var pts := []
					for m in 8: pts.append(o + _dir(c - .16 * _rnd(i * 3) - L * (1 - m / 7.0)) * (r + sin(m * .9 + t * 5 + i)))
					fx.ribbon(pts, range(8).map(func(m): return z[1] * thick * sin(m / 7.0 * PI * .85 + .15) * al), z[0])
		for i in 22: _dot(fx, o + _dir(t * (2.4 + _rnd(i)) + i * TAU / 22) * (R + 7 * (_rnd(i + 3) - .5)), (.6 + .7 * _rnd(i)) * al, ink[i % 4])
		if hit != null:
			var q := eo((Run.time - hit[1]) / .35)
			for i in 14: _dot(fx, o + _dir(hit[0]) * (R + 4) + _dir(hit[0] + (_rnd(i) - .5) * 2.8) * 26 * q * (.4 + .6 * _rnd(i + 3)), (1.4 + 1.5 * _rnd(i + 5)) * (1 - q), ink[i % 4])
	# steel's edge: three glints that go round you until you cast
	if Run.time < Shields.edge:
		var a := minf(1, (Shields.edge - Run.time) / .25)
		for i in 3: LateFX._star(fx, _o() + _dir(t * 3.4 + i * TAU / 3) * 21, 6.5 * a, t * 5, Color(GOLD[1]))
		for i in 3: LateFX._star(fx, _o() + _dir(t * 3.4 + i * TAU / 3) * 21, 4 * a, t * 5, Color.WHITE)
	# your shape in the steam
	var s: Dictionary = Shields.decoy
	if not s.is_empty():
		var gone := seg(Run.time, s.till, s.till + .45)
		var k := eo((Run.time - s.from) / .25)
		var hit := 0.0
		for h in s.hits: hit = maxf(hit, 1 - absf(Run.time - h[0] - .1) / .2)
		var L := []
		for i in 14: L.append([s.p + _dir(i * TAU / 14 + t * .5) * (25 + 2.4 * sin(t * 4 + i * 2.3) + 12 * gone + 8 * hit), (2.0 + 1.5 * (i % 3)) * k * (1 - gone)])
		_puffs(fx, L.filter(func(p): return p[1] > .7), .95)
	# blind: light over their eyes
	for e in Run.E:
		if not e.has_meta("blind") or e.hp <= 0: continue
		var left: float = e.get_meta("blind") - Run.time
		if left <= 0:
			e.remove_meta("blind")
			continue
		var k := minf(1, left * 5)
		_dot(fx, e.position, (e.r + 5) * k, Color("#fff6cf", .34))
		for m in 4: LateFX._star(fx, e.position + _dir(t * 5 + m * TAU / 4) * (e.r + 4) * k, 5.6 * k, t * 5 + m, Color("#ffe08a") if m % 2 else Color("#fffbe6"))


## Is this shield keeping your shadow before you, or off after somebody?
static func holds_shadow(w: Dictionary) -> bool:
	return w.el == "dark" and (w.down < 0 or w.hits.any(func(b): return b.e < b.far.t1 + .9 if b.has("far") else b.pf and b.by != null and b.e < 1.1))


## Your own shadow, up before you: {p, look, rise (0 to 1), a, white, arms}. Nothing if it isn't.
static func shade(w: Dictionary) -> Dictionary:
	if w.el != "dark": return {}
	_at = Shields.o(w)
	var lent := Orbits.shadow()
	if not lent.is_empty() and lent.away <= 0: return {}
	for h in w.hits: if h.has("far"): return ShieldSeekFX.sinks(w, h)
	var b = null
	for h in w.hits: if b == null or h.pf and not b.pf or h.e < b.e and not b.pf: b = h
	var out = b != null and b.pf and b.has("gone") or b != null and b.pf and b.e < .3 and b.by != null
	var a := up(w)
	var o := _o()
	var ang: float = w.ang if b == null else lerp_angle(w.ang, b.a, .55 * minf(1, b.e * 14))
	var p := o + _dir(ang) * .7 * SQ * lerpf(.1, 1, a)      # (it gets up from your feet, and goes back to them)
	var look := ang
	var reach := 0.0
	if b != null and not b.pf and b.near and b.e < .4: reach = sin(seg(b.e, .02, .3) * PI) * 13
	if out:
		var e: float = b.e
		a = 1 - seg(e, 1.05, 1.25)
		var on: Vector2 = (b.by.position if is_instance_valid(b.by) and b.by.hp > 0 else b.last)
		var past := on + o.direction_to(on) * 40
		var go := smoothstep(.12, .36, e)
		var back := smoothstep(.62, .98, e)
		p = p.lerp(past, go).lerp(o + _dir(ang) * .7 * SQ, back)
		look = o.direction_to(on).angle() + (PI if back > 0 and back < 1 else 0.0)
	if not lent.is_empty():      # (it comes from where it was going round you, and goes back there)
		a = 1.0
		if lent.away < 1:
			p = Vector2(lent.p).lerp(p, smoothstep(0, 1, lent.away))
			look = lerp_angle(lent.look, look, lent.away)
	if a <= .02: return {}
	var struck: bool = b != null and b.e < 1.0
	var near_: bool = struck and (b.near or out)
	var at: float = b.e - (.2 if out else 0.0) if struck else -1.0
	return {"p": p + _dir(look) * reach, "look": look, "a": a, "white": _white(w), "e": b.e if b != null else 9.0, "hand": 1 if b == null or int(b.seed) % 2 else -1,
		"claw": sin(seg(at, 0, .26) * PI) if near_ else 0.0, "slash": seg(at, .06, .38) if near_ else 0.0, "on": b.by.position if struck and is_instance_valid(b.by) else b.last if struck else o,
		"shut": 0.0 if not struck else eo(b.e / .1) * (1 - seg(b.e, .4, .55)) * (.55 if near_ else .8) if not out else .7 * eo(b.e / .14)}


# ---- what the Trail rune leaves of earth and of darkness (Spells.update_zones)

static func patch(ci: CanvasItem, z: Dictionary, t: float) -> void:
	var at := Vector2(z.x, z.y)
	var s := int(z.x * 3 + z.y)
	var out := seg(z.t, z.life - .45, z.life)
	if z.kind == "stones":
		# loose stones, thrown there and lying as they fell
		for i in 26:
			var come := eo((z.t - .008 * i) / .22)
			if come <= 0: continue
			var p: Vector2 = at + _dir(i * 2.39996 + _rnd(s + i)) * z.r * .92 * sqrt((i + .4) / 26) * (.35 + .65 * come)
			var big := (3.4 + 4.4 * _rnd(s + i * 3)) * (1 - out)
			if big < .5: continue
			var turn := _rnd(s + i * 5) * TAU + (1 - come) * 4
			var up_ := sin(come * PI) * 9 if come < 1 else 0.0
			ci.draw_circle(p + Vector2(2, 2.5) + Vector2(up_, up_) * .6, big * .95, Color(0, 0, 0, .22))
			var ring := PackedVector2Array()
			for j in 7: ring.append(_dir(turn + j * TAU / 7) * big * (.82 + .3 * _rnd(s + i * 7 + j)))
			for g: Array in [[1.0, 1.3, OUT.earth, Vector2.ZERO], [1.0, 0.0, SLAB[2 + i % 2], Vector2.ZERO], [.74, 0.0, SLAB[1 + i % 2], Vector2(-.7, -.9)], [.36, 0.0, SLAB[i % 2], Vector2(-1.2, -1.5)]]:
				var pts := PackedVector2Array()
				for q in ring: pts.append(p - Vector2(0, up_) + g[3] * big / 6 + q * g[0] + q.normalized() * g[1])
				ci.draw_colored_polygon(pts, Color(g[2]))
		return
	# a pool of shadow, with claws that feel about in it
	var k := eo(z.t / .3) * (1 - out)
	if k < .03: return
	for g: Array in [[1.0, DARK[1]], [.96, DARK[2]], [.88, DARK[3]]]:
		var pts := PackedVector2Array()
		for i in 34:
			var a := i * TAU / 34
			pts.append(at + _dir(a) * z.r * k * g[0] * (.88 + .07 * sin(a * 3 + s) + .05 * sin(a * 7 - t * 1.7 + s)))
		ci.draw_colored_polygon(pts, Color(g[1], .86))
	for i in 5:
		var q := fposmod(t * .55 + i * .37 + _rnd(s + i), 1.0)
		var up_ := sin(q * PI) * k
		var n := int(floorf(t * .55 + i * .37 + _rnd(s + i)))
		var p: Vector2 = at + _dir(_rnd(s + i * 7 + n) * TAU) * z.r * .62 * sqrt(_rnd(s + i * 3 + n * 5))
		var a := _rnd(s + i + n * 3) * TAU
		for c in 3:
			var tip: Vector2 = p + _dir(a + (c - 1) * .55) * 19 * up_
			var mid: Vector2 = p.lerp(tip, .55) + _dir(a + PI / 2) * (c - 1) * 3 * up_
			for g: Array in [[.9, DARK[0]], [0.0, "#5a3493"]]:
				var o: Vector2 = (tip - p).orthogonal().normalized() * (3.0 * up_ + g[0])
				ci.draw_polyline(PackedVector2Array([p, mid, tip]), Color(g[1]), maxf(.6, o.length() * 1.3))

class_name LanceFX
## Your lances as they are seen (v0.176, docs/lanzas-orbes.md), painted with OrbFX like the orbs, the traps and the novas, after the owner's own drawings of
## them: those were the reference for look and timing. What lies on the ground, under everybody (`ground`), and what goes over them (`top`).

const TONES := {"fire": ["#fff2c0", "#ffb347", "#f0662a", "#b3301a"], "water": ["#eaf8ff", "#8fccff", "#3f96ea", "#1f57ac"], "earth": ["#ecd2a2", "#c49a66", "#906841", "#5b4029"],
	"wind": ["#ffffff", "#dfe9ed", "#b9cbd3", "#5d707b"], "lightning": ["#fffbd6", "#ffe14a", "#e8a21c", "#7a4a08"], "steel": ["#f6fbff", "#c3d2df", "#8096ac", "#4f6074"],
	"plant": ["#c9ea7a", "#7fbf45", "#4c8a34", "#2c5a2a"], "frost": ["#ffffff", "#cfeeff", "#8fcdf2", "#356c9e"], "sand": ["#f6dfae", "#dfb878", "#b98a4d", "#7d5730"], "steam": ["#ffffff", "#f8ebe8", "#ead3ce", "#c9a29d"]}
const GOLD := ["#ffe9a8", "#f1bf4b", "#b17a22"]
const PLUS := Color("#ff7a5c")
const MINUS := Color("#6fb7ff")
const OUT := Color("#1c1016")
const HOLE := Color("#3a2612")
const RED := ["#fff0c0", "#ffb04a", "#ee5a24", "#8a2010"]      # (steel, red hot)
const START := 28.0

static var _inks := {}


static func inks(el: String) -> Array:
	if not _inks.has(el): _inks[el] = TONES[el].map(func(c): return Color(c))
	return _inks[el]


static func _at(w: Dictionary, d: float, s := 0.0) -> Vector2: return Lances.at(w, d, s)
## How long ago it went by there (less than nothing, if it hasn't yet).
static func _past(w: Dictionary, s: float) -> float: return w.t - Lances.when(w, s)
static func _since(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own
static func _rnd(w: Dictionary, i: int) -> float: return OrbFX.rnd(w.seed + i)


## A round of one tone: the engine's own, which costs next to nothing.
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .2: fx.draw_circle(p, r, c, true, -1, true)


static func ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.el in MagicData.LATE: return
	var ink := inks(w.el)
	match w.el:
		"fire": fx.lines(_burning.bind(fx, w, ink, t))
		"water": fx.lines(_jet.bind(fx, w, ink))
		"earth": fx.lines(_fangs.bind(fx, w, ink))
		"lightning": fx.lines(_scorched.bind(fx, w))
		"steel": fx.lines(_circles.bind(fx, w))
		"plant": fx.lines(_brambles.bind(fx, w, ink))
		"frost": fx.lines(_slivers.bind(fx, w, ink))
		"sand": fx.lines(_holes.bind(fx, w, ink))
		"steam": fx.lines(_steam.bind(fx, w, ink, t, false))


static func top(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.el in MagicData.LATE: return fx.lines((LateFX.spear if w.el == "light" else LateFX.stake).bind(fx, w))
	var ink := inks(w.el)
	match w.el:
		"fire": fx.lines(_dragon.bind(fx, w, ink))
		"water": fx.lines(_splash.bind(fx, w, ink))
		"earth": fx.lines(_chips.bind(fx, w, ink))
		"wind": fx.lines(_strands.bind(fx, w, ink))
		"lightning": fx.lines(_sparks.bind(fx, w, ink, t))
		"steel": fx.lines(_steel.bind(fx, w, ink))
		"frost": fx.lines(_icicle.bind(fx, w, ink))
		"sand": fx.lines(_worm.bind(fx, w, ink))
		"steam": fx.lines(_steam.bind(fx, w, ink, t, true))


static func _wide(pts: Array, f: Callable) -> Array:
	var out := []
	for i in pts.size(): out.append(f.call(i))
	return out


# ---- fire

static func _burning(fx: OrbFX, w: Dictionary, ink: Array, t: float) -> void:
	var burn: float = LanceData.KINDS.fire.burn
	var pts := []
	var k := []
	var at := START
	while at <= w.d:
		var old := _past(w, at)
		pts.append(Lances.snake(w, at))
		k.append(minf(1, old / .12) * (1 - smoothstep(burn - .5, burn + .1, old)))
		at += 11
	if pts.size() < 2: return
	var n := pts.size()
	fx.ribbon(pts, _wide(pts, func(i): return 9.0 * (1 - smoothstep(burn + .1, burn + 1.0, _past(w, START + i * 11)))), Color(.09, .05, .03, .30))
	var lick := func(i: int, a: float) -> float: return (.76 + .24 * sin(i * 2.3 + a * 9.0 + w.seed) + .16 * sin(i * 4.1 - a * 14)) * k[i]
	fx.ribbon(pts, _wide(pts, func(i): return 9.4 * lick.call(i, t)), ink[3])
	fx.ribbon(pts, _wide(pts, func(i): return 7.6 * lick.call(i, t)), ink[2])
	fx.ribbon(pts, _wide(pts, func(i): return 4.8 * lick.call(i, t + .1)), ink[1])
	fx.ribbon(pts, _wide(pts, func(i): return 1.8 * lick.call(i, t + .2)), ink[0])
	# tongues along both sides
	for i in range(1, n - 1):
		var back: Vector2 = (pts[i] - pts[i + 1]).normalized()
		var s := 1.0 if i % 2 else -1.0
		var h: float = k[i] * (5.5 + 4.5 * sin(t * 13 + i * 1.7) * sin(t * 7 + i))
		if h < .8:
			if k[i] > .02: fx.disc(pts[i], 3.4 * k[i] + .8, ink[2])
			continue
		var foot: Vector2 = pts[i] + back.orthogonal() * s * 5.4 * k[i]
		fx._plain([foot - back * 5.5, foot + back.orthogonal() * s * (h + 1.6) + back * 4, foot + back * 4.5], ink[3])
		fx._plain([foot - back * 4, foot + back.orthogonal() * s * h + back * 3, foot + back * 3], ink[2] if i % 3 else ink[1])


const LONG := 150.0
static func _dragon(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var since := _since(w)
	# (at the end it burns away from the tail up)
	var gone := clampf((since - .12) / .5, 0, 1) if since > 0 else 0.0
	if gone >= 1: return
	var big: float = (.82 + .13 * w.n) * minf(1, w.t / .16)
	var L: float = minf(LONG * (.85 + .15 * w.n), maxf(w.d - 6, 0)) * (1 - gone)
	var n := maxi(3, int(L / 8))
	var pts := []
	for i in n + 1: pts.append(Lances.snake(w, maxf(2, w.d - L * i / n)))
	var body := func(i: int) -> float:
		var u := float(i) / n
		return big * 13.5 * (lerpf(.62, 1.0, smoothstep(0, .28, u)) * (1 - pow(u, 2.4) * .95))
	var ws := _wide(pts, body)
	var edge := _edge(w, Color("#5a160c"))
	fx.ribbon(pts.map(func(p): return p + Vector2(4, 7)), ws, Color(0, 0, 0, .25))
	# its crest, both sides
	for i in range(1, n, 2):
		var back: Vector2 = (pts[mini(i + 1, n)] - pts[i - 1]).normalized()
		for s in [-1, 1]:
			var foot: Vector2 = pts[i] + back.orthogonal() * s * (ws[i] - 1)
			var out: Vector2 = foot + (back * 1.0 + back.orthogonal() * s * .8) * ws[i] * .85
			fx._plain([foot - back * ws[i] * .5 , out + back * 1.6, foot + back * ws[i] * .5], edge)
			fx._plain([foot - back * ws[i] * .32, out, foot + back * ws[i] * .32], ink[0] if i % 4 == 1 else ink[1])
	fx.ribbon(pts, ws.map(func(v): return v + 1.7), edge)
	fx.ribbon(pts, ws, ink[2])
	fx.ribbon(pts, ws.map(func(v): return v * .52), Color(ink[3], .55))
	for i in range(1, n):
		var back: Vector2 = (pts[i + 1] - pts[i - 1]).normalized()
		var s: float = ws[i] * .42
		if s < 1: continue
		fx._plain([pts[i] - back * s, pts[i] + back.orthogonal() * s, pts[i] + back * s * 1.1, pts[i] - back.orthogonal() * s], ink[1] if i % 2 else ink[0].lerp(ink[1], .5))
	for i in range(maxi(1, n - 5), n + 1): if gone > 0: fx.disc(pts[i] + Vector2(OrbFX.rnd(i + int(w.t * 30)) - .5, OrbFX.rnd(i * 3 + int(w.t * 30)) - .5) * 16, 5 * (1 - gone), ink[i % 3])
	_head(fx, pts[0], (pts[0] - pts[1]).normalized(), big * 1.25 * (1 - gone * .4), maxf(0, 1 - absf(w.t - w.get("bit", -9.0) - .04) / .16), ink, edge)
	# sparks before its nose
	for i in 7:
		var q := fposmod(w.t * 3 + i * .143, 1.0)
		if gone == 0: fx.disc(pts[0] + (pts[0] - pts[1]).normalized().rotated((OrbFX.rnd(w.seed + i) - .5) * 1.7) * (24 + 24 * q) * big, 2.0 * (1 - q), ink[i % 3])


## Its head from above, toward `d`: jaws that open to bite, big eyes, two horns swept back.
static func _head(fx: OrbFX, at: Vector2, d: Vector2, s: float, bite: float, ink: Array, edge: Color) -> void:
	var o := d.orthogonal()
	var p := func(x: float, y: float) -> Vector2: return at + (d * x + o * y) * s
	for k: float in [-1.0, 1.0]:
		# the horn
		fx._plain([p.call(-1, 5 * k), p.call(-9, 16.5 * k), p.call(-27, 21 * k), p.call(-10, 8 * k)], edge)
		fx._plain([p.call(-2.5, 6.3 * k), p.call(-9, 14.8 * k), p.call(-23.5, 19.6 * k), p.call(-9, 9 * k)], ink[0])
		# a half of its jaws, turned out when it bites
		var g := .42 * bite * k
		var j := func(x: float, y: float) -> Vector2: return at + (d * x + o * y).rotated(g * signf(d.cross(o))) * s
		for q: Array in [[1.7, edge], [0.0, ink[2]]]:
			var m: float = q[0]
			fx._plain([j.call(-9 - m, 0), j.call(-6, (10.5 + m) * k), j.call(5, (9.6 + m) * k), j.call(11, (5.6 + m) * k)], q[1])
			fx._plain([j.call(-9 - m, 0), j.call(11, (5.6 + m) * k), j.call(23 + m, (3.6 + m * .6) * k), j.call(25 + m, 0)], q[1])
		fx._plain([j.call(3, 1.2 * k), j.call(9, 4.0 * k), j.call(22, 2.4 * k), j.call(22, .8 * k)], ink[1])
		if bite > .2: for i in 3: fx._plain([j.call(12 + i * 4, .4 * k), j.call(14 + i * 4, -3.2 * k), j.call(15.5 + i * 4, .4 * k)], ink[0])
		fx._plain([j.call(-5.5, 8.6 * k), j.call(1, 9.0 * k), j.call(7.5, 3.6 * k), j.call(0, 4.0 * k)], edge)
		fx._plain([j.call(-3.6, 7.6 * k), j.call(1, 8.0 * k), j.call(6.0, 4.3 * k), j.call(0, 4.9 * k)], ink[0])
		fx._plain([j.call(-.4, 7.8 * k), j.call(1.3, 7.8 * k), j.call(2.6, 4.7 * k), j.call(1.2, 4.7 * k)], OUT)
	fx._plain([p.call(-9, -3), p.call(-1, -4), p.call(-1, 4), p.call(-9, 3)], ink[1])


# ---- water

static func _jet(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var since := _since(w)
	var tail := START + maxf(0, since - .35) * 780
	# what it leaves wet
	var wet := 1 - smoothstep(1.1, 1.7, since)
	if since > 0:
		var pts := []
		var m := 48 if w.has("path") else 16
		for i in m + 1: pts.append(_at(w, lerpf(START, w.L, float(i) / m), 3 * sin(i * 30.4 / m + w.seed)))
		fx.ribbon(pts, _wide(pts, func(i): return 9 + 3 * sin(i * 43.2 / m + w.seed)), Color(.07, .12, .16, .22 * wet))
	if w.has("path") and since > 0: SeekFX.pool(fx, w, ink)
	if tail >= w.d - 20: return
	var n := maxi(3, int((w.d - tail) / (7 if w.has("path") else 12)))
	var pts := []
	for i in n + 1:
		var x := lerpf(tail, w.d, float(i) / n)
		pts.append(_at(w, x, 2.0 * sin(x * .05 - w.t * 26)))
	var edge := _edge(w, ink[3])
	var ws := _wide(pts, func(i): return 10.5 * minf(1, (i + .6) / 3.0) + 1.2 * sin(i * 1.7 - w.t * 30))
	# foam, born under both its edges and carried along
	fx._flush()
	var many := int((w.d - tail) / 7)
	for pass_ in 2:
		for i in many:
			var x: float = tail + fposmod(i * 7 + w.t * 260, w.d - tail)
			var s: float = (1 if i % 2 else -1) * (9.6 + 2.2 * _rnd(w, i))
			_dot(fx, _at(w, x, s), 1.7 + 2.3 * _rnd(w, i * 3) + (1.2 if pass_ == 0 else 0.0), edge if pass_ == 0 else ink[0])
	fx.ribbon(pts, ws.map(func(v): return v + 1.6), edge)
	fx.ribbon(pts, ws, ink[2])
	fx.ribbon(pts, ws.map(func(v): return v * .55), ink[1])
	# streaks that go faster than it does
	for i in 9:
		var len := 40 + 50 * _rnd(w, i * 5)
		var x: float = tail + fposmod(_rnd(w, i) * 700 + w.t * (900 + 300 * _rnd(w, i * 7)), maxf(1, w.d - tail))
		var y := (i - 4) * 2.1
		var b := minf(w.d - 8, x + len)
		if b - x > 12: fx.ribbon([_at(w, x, y), _at(w, (x + b) / 2, y + 1), _at(w, b, y)], [0.0, 1.5, 0.0], ink[0] if i % 3 else ink[3])
	if since < .1 or not w.has("path"): _barb(fx, w, ink, edge)


## Its head, a ram's: a point and two barbs.
static func _barb(fx: OrbFX, w: Dictionary, ink: Array, edge: Color) -> void:
	var p := func(x: float, y: float) -> Vector2: return _at(w, w.d + x, y)
	for lay in 3:
		for k: float in [-1.0, 1.0]:
			var wag := 1.5 * sin(w.t * 34 + k)
			var m: float = [2.6, 0.0, -2.8][lay]
			var c: Color = [edge, ink[0], ink[2]][lay]
			# (its point, and a barb swept back from each side)
			fx._plain([p.call(13 + m * 1.6, 0), p.call(-9, (9.5 + m) * k), p.call(-46, 0)], c)
			fx._plain([p.call(2 + m, (4 + m) * k), p.call(-20 - m * .3, (24 + wag + m) * k), p.call(-38 - m * 2.2, (30 + wag + m) * k), p.call(-17, 5 * k)], c)
	for k: float in [-1.0, 1.0]:
		fx.ribbon([p.call(7, .8 * k), p.call(-10, 5.5 * k), p.call(-28, 21 * k)], [1.6, 2.3, 0.0], ink[1])
		fx.ribbon([p.call(8, 0), p.call(-8, 2.4 * k), p.call(-30, 4 * k)], [2.0, 1.4, 0.0], ink[0])


static func _splash(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var since := _since(w)
	if since < 0:
		for i in 8:
			var q := fposmod(w.t * 4 + i * .125, 1.0)
			fx.disc(_at(w, w.d - 14 - 36 * q, (14 + 18 * q) * (1 if i % 2 else -1)), 2.6 * (1 - q), ink[i % 3])
		return
	var q := clampf(since / .5, 0, 1)
	if q < 1:
		for i in 20:
			var a := (_rnd(w, i) - .5) * 3.4
			var p: Vector2 = Lances.end(w) + w.way.rotated(a) * (14 + 48 * _rnd(w, i * 3) * (1 - pow(1 - q, 2.2))) + Vector2(0, -16 * sin(PI * q))
			var s := (4.4 - 1.1 * (i % 3)) * (1 - q * q)
			fx.disc(p, s, ink[3])
			fx.disc(p, s * .72, ink[i % 2])


# ---- earth

const EACH := 35.0
static func _fangs(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var since := _since(w)
	var D: Dictionary = LanceData.KINDS.earth
	var down := smoothstep(.85, 1.15, since)
	var fade := 1 - smoothstep(1.1, D.after, since)
	var lead: float = minf(w.L, w.d + D.lead)
	var pts := []
	for i in int(lead / 16) + 1: pts.append(_at(w, minf(lead, START - 6 + i * 16), (_rnd(w, i * 5) - .5) * 9))
	if pts.size() > 1: fx.ribbon(pts, _wide(pts, func(i): return 3.0 * minf(1, (pts.size() - i) * .25)), Color(.13, .08, .05, .9 * fade))
	for i in range(3, pts.size() - 1, 3): fx.crack(pts[i], Lances.dir(w, i * 16.0).angle() + (1.0 if i % 2 else -1.0), 17, 1.6, Color(.13, .08, .05, .8 * fade), i)
	if w.has("path"): for q in w.turns: if q.s < lead: for j in 5: fx.crack(q.c, j * TAU / 5 + q.a0 + .4, 44 * clampf((lead - q.s) / 50, 0, 1), 3.0, Color(.13, .08, .05, .85 * fade), j + int(q.s))
	var n := int((w.L - START) / EACH) + 1
	for pass_ in 2:
		for i in n:
			var at := START + 8 + i * EACH
			var up := clampf((w.d - at + 14) / 40, 0, 1)
			if up <= 0 or at > w.L + (10 if not w.has("path") else -14): continue
			var u := float(i) / maxi(1, n - 1)
			# (on a way of its own they sink from yours on)
			if w.has("path"): down = smoothstep(.55 + .4 * u, .8 + .4 * u, since)
			var r := lerpf(13, 27, u) * (.88 + .24 * _rnd(w, i * 11))
			var c := _at(w, at, (6 + 4 * u) * (1 if i % 2 else -1))
			if pass_ == 0:
				# the ground it breaks
				fx._flush()
				if down < 1: _dot(fx, c, r * 1.12 * minf(1, up * 1.4) * (1 - .8 * down), Color(.17, .10, .06))
				for j in 7:
					var a := j * TAU / 7 + _rnd(w, i * 5 + j) * .8
					fx._bit(c + Vector2.from_angle(a) * r * 1.06, (4.6 + 4.2 * _rnd(w, i * 7 + j)) * up * (1 - down), a * 3, ink[2] if j % 3 else ink[3], false)
			else: _fang(fx, c, r * (up + .22 * sin(PI * up)) * (1 - down), (Lances.dir(w, at) * .8 - Lances.dir(w, at).orthogonal() * (1 if i % 2 else -1)).normalized(), ink, _edge(w, Color(.17, .10, .06)), w.seed + i)


## A fang of rock seen from above: its point leaning along `lean`, each face with its own light.
static func _fang(fx: OrbFX, c: Vector2, r: float, lean: Vector2, ink: Array, edge: Color, sd: int) -> void:
	if r < 2: return
	# (broad at the foot, and a point that leans out past it)
	var tip := c + lean * r * 1.22
	var o := lean.orthogonal()
	if o.y > 0: o = -o
	var ring := [c + o * r * .80 + lean * r * .10, c + o * r * .62 - lean * r * .50, c - lean * r * (.74 + .1 * OrbFX.rnd(sd)), c - o * r * .60 - lean * r * .46, c - o * r * .82 + lean * r * .12]
	fx._plain([ring[4], tip + Vector2(9, 13) * r / 20, ring[1] + Vector2(6, 9)], Color(0, 0, 0, .25))
	var g := 1 + 2.0 / r
	var mid := c + lean * r * .1
	for i in 4: fx._plain([tip + lean * 2.6, mid + (ring[i] - mid) * g, mid + (ring[i + 1] - mid) * g], edge)
	# the ridge from its foot to its point, off the middle: light on one side and dark on the other
	var foot := c - lean * r * .52 + o * r * .06
	fx._plain([tip, ring[0], ring[1], foot], ink[0])
	fx._plain([foot, ring[1], ring[2]], ink[1])
	fx._plain([foot, ring[2], ring[3]], ink[2])
	fx._plain([tip, foot, ring[3], ring[4]], ink[3].lerp(ink[2], .45))
	fx._plain([tip, foot, c - o * r * .30 - lean * r * .1], ink[2])
	fx.ribbon([tip, foot], [.3, 1.0], ink[0])
	fx.ribbon([c + o * r * .5 + lean * r * .15, c + o * r * .28 + lean * r * .5], [1.0, .2], Color(ink[1], .9))


static func _chips(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	for i in int((w.L - START) / EACH) + 1:
		var q := _past(w, START + 8 + i * EACH - 14)
		q /= .5
		if q <= 0 or q >= 1: continue
		fx.bits(_at(w, START + 8 + i * EACH), q, 4, 34, 4.6, ink, {"seed": w.seed + i * 3, "ang": 0.0})


# ---- wind

static func _strands(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var back := Lances.pull(w)
	var far: float = w.d if back < 0 else back
	var al := 1 - smoothstep(.55, .85, _since(w))
	if al <= 0: return
	var edge := _edge(w, ink[3])
	# (round its own bends it needs its points closer)
	var g := 7.0 if w.has("path") else 15.0
	var n := maxi(5, int(far / g))
	var held: bool = w.met.any(func(e): return Lances._borne_by(e, w))
	# the thin one last, and each over the others where it comes up
	for s in 3:
		var pts := []
		for i in n + 1:
			var u := float(i) / n
			var x := lerpf(START, far, u)
			# (their points look for it, wider, and close when the rest gets there)
			var open := lerpf(1.0, 1.9, smoothstep(.72, 1.0, u)) * smoothstep(0, .12, u)
			pts.append(_at(w, x, 7.6 * open * sin(x * .043 * (1 + .12 * s) + s * 2.1 - w.t * 9 + w.seed)))
		# the hook it ends in
		var a: float = (pts[-1] - pts[-2]).angle()
		var turn := 1.0 if s % 2 else -1.0
		var p: Vector2 = pts[-1]
		var hook := 13 if s < 2 else 8
		for j in hook:
			a += turn * (.12 + .034 * j)
			p += Vector2.from_angle(a) * (6.4 - .22 * j)
			pts.append(p)
		var m := pts.size()
		var fat: float = [4.2, 3.4, 2.0][s]
		var ws := _wide(pts, func(i): return fat * al * minf(1, i * .3) * minf(1, (m - i) * .16) * (.75 + .25 * sin(i * g / 30 + s)))
		fx.ribbon(pts, ws.map(func(v): return v + 1.2 * minf(1, v)), edge)
		fx.ribbon(pts, ws, ink[2] if s == 0 else ink[1])
		fx.ribbon(pts, ws.map(func(v): return v * .5), ink[0])
	# threads thrown off
	for i in 8:
		var x: float = START + fposmod(_rnd(w, i) * 600 + w.t * 420 * (1.0 if back < 0 else -1.0), maxf(1, far - START))
		var y := (15 + 8 * _rnd(w, i * 3)) * (1 if i % 2 else -1)
		fx.ribbon([_at(w, x, y), _at(w, x + 13, y * 1.12), _at(w, x + 28, y)], [0.0, 1.2, 0.0], Color(ink[0], .85 * al))
	if not held: return
	for e in w.met:
		if not Lances._borne_by(e, w): continue
		for j in 3: TrapFX._arc(fx, e.position, e.r + 7 + j * 3, w.t * (13 - j * 2) + j * 2.1, 2.5 - .4 * j, 2.6 - .6 * j + (0.0), Color(ink[3] if j == 0 else ink[j - 1], al))


# ---- lightning

static func _scorched(fx: OrbFX, w: Dictionary) -> void:
	for b in w.s.burst:
		var s: float = w.t - b[1]
		var a := smoothstep(0, .06, s) * (1 - smoothstep(.5, .95, s))
		fx.disc(b[0], 15, Color(.08, .06, .05, .42 * a))
		for i in 7: fx.crack(b[0], i * TAU / 7 + b[0].x, 30, 2.4, Color(.08, .06, .05, .75 * a), i)


static func _sparks(fx: OrbFX, w: Dictionary, ink: Array, t: float) -> void:
	var D: Dictionary = LanceData.KINDS.lightning
	var edge := _edge(w, ink[3])
	var tick := int(t * 22) + int(w.seed)
	var since := _since(w)
	var left := 1 - smoothstep(.05, .32, since)
	if left > 0:
		# the bolt itself, a straight run of sharp elbows
		var pts := []
		var n := maxi(2, int((w.d - 20) / 24))
		for i in n + 1: pts.append(_at(w, lerpf(20, w.d, float(i) / n), 0.0 if i == n else (7 + 5 * OrbFX.rnd(tick / 3 + i)) * (1 if i % 2 else -1)))
		var fat := 1.4 + 3.4 * left
		for q: Array in [[1.7, edge], [0.0, ink[1]]]: for i in n: _limb(fx, pts[i], pts[i + 1], fat + q[0], q[1])
		for i in n: _limb(fx, pts[i], pts[i + 1], fat * .4, ink[0])
		for i in range(1, n, 2): fx.zap(pts[i], pts[i] + (pts[i + 1] - pts[i - 1] as Vector2).normalized().rotated((.9 if i % 4 == 1 else -.9)) * (22 + 16 * OrbFX.rnd(tick + i)), 1.9 * left, tick * 3 + i, ink, edge)
		if since < 0:
			for i in 8: fx.ribbon([_at(w, w.d), _at(w, w.d) + Vector2.from_angle(i * TAU / 8 + t * 9) * (18 if i % 2 else 11)], [3.6, 0.0], ink[0])
	# the signs over them, until they crash
	if not w.s.has("met"):
		for e in w.s.signs:
			if not Lances._here(e): continue
			var plus: bool = w.s.signs[e] > 0
			var c := PLUS if plus else MINUS
			TrapFX.dashes(fx, e.position, e.r + 9, 7, 1.5, c)
			for i in 2: fx.zap(e.position + Vector2.from_angle(tick * 1.7 + i * 3) * (e.r + 3), e.position + Vector2.from_angle(tick * 1.7 + i * 3 + 1.2) * (e.r + 5), 1.3, tick * 13 + i, ink, edge)
			var p: Vector2 = e.position + Vector2(e.r * .7 + 5, -e.r - 9)
			fx.disc(p, 7.4, OUT)
			fx.disc(p, 6.2, c)
			fx.ribbon([p - Vector2(3.6, 0), p + Vector2(3.6, 0)], [1.0, 1.0], Color.WHITE)
			if plus: fx.ribbon([p - Vector2(0, 3.6), p + Vector2(0, 3.6)], [1.0, 1.0], Color.WHITE)
	if w.s.pairs != null and not w.s.has("met"):
		for q in w.s.pairs:
			if not Lances._here(q[0]) or not Lances._here(q[1]): continue
			for i in 3: fx.zap(q[0].position + w.side * (i - 1) * 6, q[1].position + w.side * (i - 1) * 6, 1.5, tick * 7 + i, ink, edge, false)
	if w.s.odd != null and Lances._borne_by(w.s.odd[0], w): for i in 2: fx.zap(w.s.odd[0].position, w.s.odd[1], 1.8, tick * 7 + i, ink, edge, false)
	for b in w.s.burst:
		var s: float = (w.t - b[1]) / .34
		if s >= 1: continue
		for i in 12: fx.ribbon([b[0], b[0] + Vector2.from_angle(i * TAU / 12 + b[0].y) * (32 if i % 2 else 17) * (.6 + .4 * s)], [5.5 * (1 - s), 0.0], edge if i % 2 else ink[1])
		fx.disc(b[0], 13 * (1 - s), ink[0])
		for i in 5: fx.zap(b[0], b[0] + Vector2.from_angle(i * TAU / 5 + OrbFX.rnd(tick + i)) * 44, 2.0 * (1 - s), tick * 5 + i, ink, edge)


static func _limb(fx: OrbFX, a: Vector2, b: Vector2, r: float, c: Color) -> void:
	var d := a.direction_to(b)
	fx.ribbon([a - d * r * .5, b + d * r * .5], [r, r], c)


# ---- steel

static func _circles(fx: OrbFX, w: Dictionary) -> void:
	if w.has("path"): return SeekFX.circles(fx, w)
	var every: float = LanceData.KINDS.steel.every
	var al := [Color(GOLD[1]), Color(GOLD[2])]
	for i in 3:
		var at := every * (i + 1)
		if at > w.L: break
		var past: float = (w.d - at) / w.v + maxf(0, _since(w))
		var a := smoothstep(-.42, -.2, past) * (1 - smoothstep(.18, .42, past))
		if a <= 0: continue
		var r := [25.0, 35.0, 48.0][i] as float
		var hit := maxf(0, 1 - absf(past) / .12)
		fx.disc(_at(w, at), r, Color(Color(GOLD[0]), (.12 + .4 * hit) * a))
		TrapFX._circle(fx, _at(w, at), r * (1 + .08 * hit), clampf((past + .42) / .24, 0, 1), w.t * 2.2 * (1 if i % 2 else -1), Color(al[0], a), Color(al[1], a), 1.5 + .25 * i)


static func _steel(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var D: Dictionary = LanceData.KINDS.steel
	var since := _since(w)
	if w.has("path") and since < 0: return SeekFX.sword(fx, w, ink)
	var s := Lances.stage(w, w.d)
	var L: float = D.long[s]
	# (it comes out of each circle a little bigger than it is going to be)
	if s > 0 and not w.has("path"):
		var q: float = (w.d - s * D.every) / w.v / .14 + maxf(0, since) / .14
		L = lerpf(D.long[s - 1], L, minf(1, q)) * (1 + .12 * sin(PI * minf(1, q)))
	L = minf(L, w.d + 12)
	var at := _at(w, w.d + (3 if w.wall else 0))
	if since < 0:
		for i in 4: fx.ribbon([_at(w, w.d - L * .9, (i - 1.5) * L * .09), _at(w, w.d - L * (1.3 + .25 * (i % 2)), (i - 1.5) * L * .10)], [1.6, 0.0], Color(ink[0], .8))
		_sword(fx, at, w.way, L, ink, _edge(w, OUT), 1, 0)
		return
	var gone := clampf((since - D.stand + .35) / .9, 0, 1)
	if gone < 1:
		var shake := 2.6 * exp(-since * 9) * sin(since * 85)
		if since < 3: for i in 6: fx.crack(at - w.way * 4, w.way.angle() + (i - 2.5) * .62 + (0.0 if w.wall else PI * (i % 2)), minf(1, since / .06) * (16 + 12 * _rnd(w, i)), 2.4, Color(.10, .08, .07, .8 * (1 - gone)), i)
		_sword(fx, at, w.way.rotated(shake * .012), L, ink, _edge(w, OUT), maxf(0, 1 - gone * 2.6), clampf(1 - (w.t - w.s.hot) / LanceData.HOT, 0, 1) if w.s.hot > 0 else 0.0)
		for i in 5:
			var p: Vector2 = at - w.way * 5 + (w.side * (i - 2) * 6.0) - w.way * absf(i - 2) * 3
			fx._bit(p, (3 + 2.2 * _rnd(w, i)) * minf(1, since / .08) * (1 - gone), i * 2.0, Color("#8a8078") if i % 2 else Color("#645c56"), false)
		if since < .4: fx.bits(at, since / .4, 12, 48, 3.2, [Color(GOLD[0]), ink[0], ink[1]], {"seed": w.seed, "ang": w.way.angle() + PI}, 1.2, 2.4, false)
	if gone > 0:
		# sparks, and filings
		for i in 44:
			var q := clampf(gone * 1.35 - .35 * _rnd(w, i), 0, 1)
			if q <= 0 or q >= 1: continue
			var p: Vector2 = at - w.way * L * (.04 + .92 * _rnd(w, i * 3)) + w.side * (_rnd(w, i * 5) - .5) * 26 * (1 + 1.2 * q) + Vector2(0, 16 * q * q)
			var c: Color = Color(GOLD[i % 2]) if i % 4 == 0 else ink[i % 3]
			if i % 3: fx._bit(p, (6.5 - 2 * (i % 2)) * (1 - q * q), i * 2.1 + q * 5, c, true)
			else: fx.disc(p, 2.4 * (1 - q), c)


## A sword, its point at `tip`, L long: with its light side and its dark one, a hollow down the middle, and a gold hilt.
static func _sword(fx: OrbFX, tip: Vector2, d: Vector2, L: float, ink: Array, edge: Color, al: float, hot: float) -> void:
	var o := d.orthogonal()
	var wide := L * .085 + 1.6
	var p := func(x: float, y: float) -> Vector2: return tip - d * x * L + o * y * wide
	var c := []
	for i in 4: c.append(Color((ink[i] as Color).lerp(Color(RED[i]), hot), al))
	var g := GOLD.map(func(q): return Color(Color(q), al))
	var e := Color(edge, al)
	var m := 1.6 / wide
	var u := 1.6 / L
	for off in [Vector2(5, 9)]: fx._plain([p.call(0, 0) + off, p.call(.16, 1) + off, p.call(.76, 1) + off, p.call(.76, -1) + off], Color(0, 0, 0, .22 * al))
	# grip and pommel
	fx.ribbon([p.call(.76, 0), p.call(.95, 0)], [wide * .42 + 1.5, wide * .36 + 1.5], e)
	fx.ribbon([p.call(.76, 0), p.call(.95, 0)], [wide * .42, wide * .36], Color(Color("#6a4326"), al))
	for i in 3: fx.ribbon([p.call(.82 + i * .045, -.4), p.call(.82 + i * .045, .4)], [.7, .7], Color(Color("#a87648"), al))
	fx.disc(p.call(.97, 0), wide * .62 + 1.4, e)
	fx.disc(p.call(.97, 0), wide * .62, g[1])
	fx.disc(p.call(.97, 0) + Vector2(-.5, -.8), wide * .3, g[0])
	# the blade
	fx._plain([p.call(-u * 2, 0), p.call(.15, 1 + m), p.call(.77, 1 + m), p.call(.77, 0)], e)
	fx._plain([p.call(-u * 2, 0), p.call(.77, 0), p.call(.77, -1 - m), p.call(.15, -1 - m)], e)
	var lit := o.dot(Vector2(-.5, -.86)) > 0
	fx._plain([p.call(0, 0), p.call(.16, 1), p.call(.76, 1), p.call(.76, 0)], c[0] if lit else c[1])
	fx._plain([p.call(0, 0), p.call(.76, 0), p.call(.76, -1), p.call(.16, -1)], c[1] if lit else c[0])
	fx.ribbon([p.call(.2, 0), p.call(.5, 0), p.call(.75, 0)], [0.0, wide * .24, wide * .28], c[2])
	fx.ribbon([p.call(.02, .1), p.call(.17, .86 if lit else -.86), p.call(.7, .86 if lit else -.86)], [.3, .8, .4], Color(Color.WHITE, al))
	# the guard
	fx.ribbon([p.call(.77, -2.1), p.call(.77, 2.1)], [wide * .42 + 1.5, wide * .42 + 1.5], e)
	fx.ribbon([p.call(.77, -2.0), p.call(.77, 2.0)], [wide * .42, wide * .42], g[1])
	fx.ribbon([p.call(.765, -1.8), p.call(.765, 1.8)], [wide * .14, wide * .14], g[0])
	for k in [-2.1, 2.1]:
		fx.disc(p.call(.77, k), wide * .56 + 1.2, e)
		fx.disc(p.call(.77, k), wide * .56, g[1])


# ---- plant

static func _brambles(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var D: Dictionary = LanceData.KINDS.plant
	var since := _since(w)
	if since >= 0 and since < D.stay: fx.baked("lv%d %d" % [w.id, w.tier], w.o, _thicket.bind(fx, w, Vector2.ZERO, w.L, ink, 1.0))
	else: _thicket(fx, w, w.o, w.d * (1 - smoothstep(D.stay, D.after, since)) if since >= 0 else w.d, ink, 0.0)
	# drops of its poison
	if since < D.stay:
		for i in int(w.d / 58):
			var q := fposmod(w.t * .8 + _rnd(w, i * 3), 1.0)
			var p := _at(w, 40 + i * 58, 12 * (1 if i % 2 else -1)) + Vector2(0, -3 - 9 * q)
			fx.disc(p, 3.2 * sin(PI * q), Poison.DARK)
			fx.disc(p, 2.2 * sin(PI * q), Poison.COLOUR)


## Two stalks and a tendril wound together, with thorns, leaves and hemlock's white flowers, from `o` as far as `far`.
static func _thicket(fx: OrbFX, w: Dictionary, o: Vector2, far: float, ink: Array, whole: float) -> void:
	if far < START + 12: return
	var at := func(x: float, y: float) -> Vector2: return o + _at(w, x, y) - w.o
	var edge := _edge(w, Color("#16280f"))
	var n := maxi(4, int((far - START) / 9))
	var all := []
	for s in 3:
		var pts := []
		for i in n + 1:
			var x := lerpf(START, far, float(i) / n)
			pts.append(at.call(x, (8.5 if s < 2 else 11.0) * sin(x * [.050, .047, .083][s] + [0.0, PI, 1.2][s] + w.seed) * smoothstep(0, 40, x - START) * (1 + .15 * sin(x * .02 + s))))
		all.append(pts)
		var ws := _wide(pts, func(i): return [3.7, 3.4, 1.7][s] * minf(1, (n - i + .4) * .22))
		fx.ribbon(pts.map(func(p): return p + Vector2(2, 4)), ws, Color(0, 0, 0, .22))
	# (whichever is on top changes: stretch by stretch)
	for lay in 2:
		for s in [2, 0, 1]:
			var pts: Array = all[s]
			var fat: float = [3.7, 3.4, 1.7][s]
			var from := 0
			while from < n:
				var to := mini(n, from + 7)
				if lay == 0 or (from / 7 + s) % 2 == 0:
					var bit := pts.slice(maxi(0, from - (1 if lay == 0 else 0)), to + 1)
					if bit.size() > 1:
						var ws := []
						for i in bit.size(): ws.append(fat * minf(1, (n - maxi(0, from - (1 if lay == 0 else 0)) - i + .4) * .22))
						fx.ribbon(bit, ws.map(func(v): return v + 1.3), edge)
						fx.ribbon(bit, ws, ink[2] if s < 2 else ink[1])
						fx.ribbon(bit.map(func(p): return p + Vector2(-.6, -.9)), ws.map(func(v): return v * .38), ink[1] if s < 2 else ink[0])
				from = to
	for i in range(3, n, 3):
		var pts: Array = all[(i / 3) % 2]
		var d: Vector2 = (pts[i] - pts[i - 1]).normalized().rotated(1.15 if i % 2 else -1.15)
		fx._plain([pts[i] - d.orthogonal() * 3, pts[i] + d * 10, pts[i] + d.orthogonal() * 3], edge)
		fx._plain([pts[i] - d.orthogonal() * 1.7, pts[i] + d * 7.6, pts[i] + d.orthogonal() * 1.7], ink[0])
	for i in range(6, n, 9):
		var s := -1.0 if (i / 9) % 2 else 1.0
		var p: Vector2 = at.call(START + i * 9.0, 12 * s)
		NovaFX._frond(fx, p, Lances.dir(w, START + i * 9.0).rotated(-1.0 * s).angle(), 17, [ink[0], ink[1], ink[2]], 1)
	for i in range(4, n, 6):
		var p: Vector2 = at.call(START + i * 9.0, 9.0 * (1 if (i / 6) % 2 else -1))
		for j in 6: fx.disc(p + Vector2.from_angle(j * TAU / 6 + i) * 3.6, 3.1, edge)
		for j in 6: fx.disc(p + Vector2.from_angle(j * TAU / 6 + i) * 3.6, 2.3, Color.WHITE)
		fx.disc(p, 1.8, Color("#e8c84a"))
	if w.has("path"): SeekFX.rings(fx, w, o - w.o, far, ink, edge)
	# the knot it comes out of
	var knot: Vector2 = at.call(START - 2, 0)
	for i in 6: fx._bit(knot + Vector2.from_angle(i * TAU / 6 + w.seed) * 7, 6, i * 1.3, Color("#6b4428") if i % 2 else Color("#4c2f1b"), false)


# ---- frost

static func _slivers(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var fade := 1 - smoothstep(.9, 1.7, _since(w))
	if fade <= 0: return
	for i in int((w.d - 40) / 17):
		var x := 36 + i * 17.0
		var u := Lances.dir(w, x).rotated((.8 if i % 2 else -.8) + (_rnd(w, i) - .5) * .7)
		var p := _at(w, x, (6 + 6 * _rnd(w, i * 3)) * (1 if i % 2 else -1))
		fx._plain([p - u.orthogonal() * 2.3, p + u * 11, p + u.orthogonal() * 2.3], Color(ink[1], fade))
		fx._plain([p - u.orthogonal() * 2.3, p + u * 11, p], Color(ink[2], fade))


static func _icicle(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var since := _since(w)
	var on = w.s.on
	var tail := 104.0
	var edge := _edge(w, ink[3])
	if since < 0:
		var L := minf(tail, w.d - 6)
		var p := func(x: float, y: float) -> Vector2: return Lances.tip(w) + w.way * (14 - x * L) + w.side * y
		var out := [p.call(0, 0), p.call(.3, 5.2), p.call(.52, 6.2), p.call(.6, 9.0), p.call(.8, 7.4), p.call(.86, 10.5), p.call(1.0, 5.0), p.call(.96, 0), p.call(1.03, -5.5), p.call(.84, -8.0), p.call(.7, -9.6), p.call(.56, -6.4), p.call(.3, -5.4)]
		var c: Vector2 = p.call(.6, 0)
		for q: Array in [[Vector2(4, 8), 1.0, Color(0, 0, 0, .22)], [Vector2.ZERO, 1.0, edge]]:
			for i in out.size():
				var a: Vector2 = out[i]
				var b: Vector2 = out[(i + 1) % out.size()]
				var grow := 1.8 if q[2] == edge else 0.0
				fx._plain([c + q[0], a + c.direction_to(a) * grow + q[0], b + c.direction_to(b) * grow + q[0]], q[2])
		var lit: bool = w.side.dot(Vector2(-.5, -.86)) > 0
		for i in out.size(): fx._plain([c, out[i], out[(i + 1) % out.size()]], ink[1] if (i < 7) == lit else ink[2])
		fx.ribbon([p.call(.03, 0), p.call(.4, .6), p.call(.95, -.6)], [.6, 2.0, .6], ink[0])
		for k in [.35, .55, .75]: fx.ribbon([p.call(k, 0), p.call(k + .1, 5.0), ], [.9, .3], ink[0])
		for i in 8:
			var q := fposmod(w.t * 3.4 + i * .125, 1.0)
			NovaFX._shard(fx, Lances.tip(w) - w.way * (L * .7 + 40 * q) + w.side * (9 + 12 * q) * (1 if i % 2 else -1), w.t * 5 + i, 7 * (1 - q), 2, ink, 1)
		return
	if since < .5: fx.bits(Lances.end(w), since / .5, 16, 52, 5, [ink[0], ink[1], ink[2]], {"seed": w.seed, "ang": w.way.angle() + PI}, 1.7)
	if on != null and is_instance_valid(on) and on.hp > 0 and on.frozen > 0 and w.s.has("set"):
		var a: float = w.way.angle()
		var g := minf(1, since / .12)
		# the shaft it is nailed with, broken off, and splinters round its block
		for i in 7: NovaFX._shard(fx, on.position - (w.way as Vector2).rotated((i - 3) * .42) * (on.r + 11) * g, a + PI + (i - 3) * .42, (36 - 4 * absf(i - 3) - 10 * (i % 2)) * g, 7.5, ink, 1)
		NovaFX._coffin(fx, on.position, on.r + 1, g, a, clampf(1 - on.frozen / .3, 0, 1), w.seed, [ink[0], ink[1], ink[2]])
	elif since < 1.0 and (on == null or not w.s.has("set") or not is_instance_valid(on)):
		# (nobody on it: it stays in, and goes)
		var al := 1 - smoothstep(.6, 1.0, since)
		for i in 7: NovaFX._shard(fx, Lances.end(w) - (w.way as Vector2).rotated((i - 3) * .4) * 12, w.way.angle() + PI + (i - 3) * .4, 28 - 3 * absf(i - 3), 6, ink, al)
	elif w.s.has("set"):
		if not w.s.has("loose"): w.s.loose = w.t
		fx.bits(on.position if is_instance_valid(on) else Lances.end(w), (w.t - w.s.loose) / .5, 16, 44, 5, [ink[0], ink[1], ink[2]], {"seed": w.seed + 5, "ang": 0.0})


# ---- sand

const BODY := 128.0
## The way the worm goes: where it comes out and goes in, close to those it is after, and that way in points [along, height, how far along itself].
static func _tunnel(w: Dictionary) -> void:
	var L: float = w.L
	var n := maxi(1, roundi(L / 170))
	var doors := []
	if w.has("path"):
		w.s.ver = w.ver
		for q in w.turns: doors.append_array([q.out, q.s])
	else: for i in n:
		doors.append(L * (i + .10) / n)
		doors.append(L * (i + .72) / n)
	if not w.has("path"): for e in Lances._on_way(w):
		var x := Lances._far(w, e)
		var best := -1
		for i in doors.size(): if absf(doors[i] - x) < 40 and (best < 0 or absf(doors[i] - x) < absf(doors[best] - x)): best = i
		if best >= 0 and (best == 0 or doors[best - 1] < x - 34) and (best == doors.size() - 1 or doors[best + 1] > x + 34): doors[best] = x
	var way := []
	var s := 0.0
	var stops := [4.0 if w.has("path") else maxf(4, doors[0] - 50)] + doors + [L]
	for i in stops.size() - 1:
		for j in (range(0 if i == 0 else 1, 21)):
			var h := j / 20.0 * PI
			var x: float = lerpf(stops[i], stops[i + 1], .5) - cos(h) * (stops[i + 1] - stops[i]) / 2
			var z := (44.0 if i % 2 else -30.0) * sin(h)
			if not way.is_empty(): s += Vector2(x - way[-1][0], z - way[-1][1]).length()
			way.append([x, z, s])
	w.s.doors = doors
	w.s.tunnel = way


static func _when(w: Dictionary, x: float) -> float: return Lances.when(w, x)


static func _holes(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	if not w.s.has("tunnel") or w.s.get("ver", 0) != w.get("ver", 0): _tunnel(w)
	fx._flush()
	var edge := Color("#5d4423")
	var holes := []
	for i in w.s.doors.size():
		var b := _when(w, w.s.doors[i])
		holes.append([w.s.doors[i], smoothstep(b - .12, b + .02, w.t) * (1 - smoothstep(b + .9, b + 1.25, w.t)), 17.0 + 2 * (i % 2), i])
	# (where it comes up at the end to spit them out)
	var since := _since(w)
	holes.append([w.L, smoothstep(-.05, .12, since) * (1 - smoothstep(1.4, 1.9, since)) if since >= 0 else 0.0, 29.0, 9])
	# the furrow it lifts as it goes under
	for i in int(w.d / 15):
		var x := 18 + i * 15.0
		var s: float = w.t - _when(w, x)
		var k := smoothstep(0, .08, s) * (1 - smoothstep(.7, 1.2, s))
		if k > 0 and x < w.L - 8:
			_dot(fx, _at(w, x, 3 * sin(i * 2.1)), (7 + 3 * _rnd(w, i)) * k + 1.4, edge)
			_dot(fx, _at(w, x, 3 * sin(i * 2.1)) - Vector2(0, 0), (7 + 3 * _rnd(w, i)) * k, ink[2])
			_dot(fx, _at(w, x, 3 * sin(i * 2.1)) - Vector2(1.6, 2.2), (4 + 2 * _rnd(w, i)) * k, ink[1])
	for pass_ in 4:
		for h in holes:
			if h[1] <= 0: continue
			var c := _at(w, h[0])
			var r: float = h[2] * h[1]
			for j in 18:
				var a: float = j * TAU / 18 + h[3]
				var p := c + Vector2.from_angle(a) * r * (1.10 + .10 * sin(a * 2 + h[3]) + .06 * sin(a * 3 + h[3] * 2))
				var s := r * .40
				if pass_ == 0: _dot(fx, p, s + 1.8, edge)
				elif pass_ == 1: _dot(fx, p, s, ink[2])
				elif pass_ == 2: _dot(fx, p + Vector2(-1.2, -1.8), s * .72, ink[1])
			if pass_ == 3:
				_dot(fx, c, r + 1.5, edge)
				_dot(fx, c, r, HOLE)
	# those it has spat out sit in their own
	for e in w.s.spat:
		if not is_instance_valid(e) or not Lances.buried(e): continue
		for j in 9:
			var p: Vector2 = e.position + Vector2.from_angle(j * TAU / 9) * (e.r + 5)
			_dot(fx, p, 8.6, edge)
		for j in 9: _dot(fx, e.position + Vector2.from_angle(j * TAU / 9) * (e.r + 5), 7.0, ink[1 + j % 2])


static func _worm(fx: OrbFX, w: Dictionary, ink: Array) -> void:
	var since := _since(w)
	if not w.s.has("tunnel") or w.t < LanceData.KINDS.sand.from: return
	fx._flush()
	if since < .3:
		var way: Array = w.s.tunnel
		var i := way.size() - 1
		while i > 0 and way[i - 1][0] >= w.d: i -= 1
		var head: float = way[i][2] + maxf(0, since) * 420
		var rings := []
		var j := i
		var n := 34
		for k in n:
			var s := head - BODY * k / n
			if s < 0: break
			if s > way[-1][2]: continue
			while j > 0 and way[j][2] > s: j -= 1
			var a: Array = way[j]
			var b: Array = way[mini(j + 1, way.size() - 1)]
			var u := clampf((s - a[2]) / maxf(.01, b[2] - a[2]), 0, 1)
			var z := lerpf(a[1], b[1], u)
			if z < -4: continue
			var q := float(k) / n
			var r := 13.5 * (minf(1, .42 + q * 5) if q < .12 else 1.0) * (1 - pow(maxf(0, q - .35) / .65, 1.8) * .62) * (1 + .32 * maxf(0, z) / 44)
			rings.append([_at(w, lerpf(a[0], b[0], u), 5 * sin(lerpf(a[0], b[0], u) * .028)), z, r, k, Lances.dir(w, lerpf(a[0], b[0], u))])
		for g in rings: _dot(fx, g[0] + Vector2(5 + g[1] * .42, 7 + g[1] * .8), g[2] * .94, Color(.08, .05, .02, .16))
		rings.sort_custom(func(a, b): return a[1] < b[1])
		var edge := _edge(w, Color("#4a3010"))
		for g in rings: _dot(fx, g[0], g[2] + 1.8, edge)
		for g in rings: _dot(fx, g[0], g[2], ink[3].lerp(ink[2], clampf(g[1] / 16.0, 0, 1)))
		for g in rings: _dot(fx, g[0] + Vector2(-.8, -1.4) * g[2] / 13, g[2] * .84, ink[2].lerp(ink[1], clampf(g[1] / 14.0, 0, 1)))
		rings.sort_custom(func(a, b): return a[3] < b[3])
		if rings.size() > 2: fx.ribbon(rings.map(func(g): return g[0] + Vector2(-1.8, -3.6) * g[2] / 13), rings.map(func(g): return g[2] * .34 * clampf(g[1] / 10.0, 0, 1)), ink[0])
		for g in rings:
			if g[3] % 3 or g[3] < 2: continue
			var u: float = g[2] * .97
			var pts := []
			for q in 7: pts.append(g[0] - g[4].orthogonal() * u * sin((q - 3) * .5) + g[4] * u * .55 * (cos((q - 3) * .5) - .5))
			fx.ribbon(pts, [.4, 1.0, 1.3, 1.4, 1.3, 1.0, .4], ink[3])
	# at the end its mouth comes up, and spits
	if since > .06 and since < 1.5:
		var c := Lances.end(w)
		var up := smoothstep(.06, .22, since) * (1 - smoothstep(1.05, 1.4, since))
		var push := 0.0
		for i in 3: push = maxf(push, 1 - absf(since - LanceData.KINDS.sand.spit - i * .1 - .06) / .12)
		var r := 25 * up * (1 + .10 * push)
		_dot(fx, c, r + 2, Color("#4a3010"))
		_dot(fx, c, r, ink[1])
		_dot(fx, c, r * .90, ink[0])
		_dot(fx, c, r * .74, Color("#7a2f3a"))
		_dot(fx, c, r * .62, Color("#2a0d14"))
		for k in 2:
			for i in 14 - 4 * k:
				var u := Vector2.from_angle(i * TAU / (14 - 4 * k) + k * .2 + since * 1.4)
				var o := u.orthogonal() * r * .07
				fx._plain([c + u * r * (.76 - .24 * k) + o, c + u * r * (.40 - .16 * k), c + u * r * (.76 - .24 * k) - o], Color("#fff6e0") if k == 0 else Color("#e0c9a8"))
		if since > .2 and since < .75: fx.bits(c, (since - .2) / .55, 18, 66, 3.6, [ink[0], ink[1], ink[2]], {"seed": w.seed, "ang": 0.0}, PI, 1.0, false)
	for e in w.s.spat:
		if not is_instance_valid(e) or not Lances.buried(e): continue
		fx._flush()
		for q: Array in [[7.6, Color("#5d4423")], [6.2, ink[1]]]: for j in 5: _dot(fx, e.position + Vector2.from_angle(PI * (.1 + .2 * j)) * (e.r + 1) + Vector2(0, 2), q[0], q[1])


# ---- steam

static func _steam(fx: OrbFX, w: Dictionary, ink: Array, t: float, over: bool) -> void:
	var D: Dictionary = LanceData.KINDS.steam
	var since := _since(w)
	var gone := clampf((since - D.open) / (D.after - D.open), 0, 1)
	var half := Lances.wide(w)
	var n := int(w.L / 7)
	fx._flush()
	var edge := _edge(w, ink[3])
	var puffs := []
	for i in n:
		var x: float = 30 + (w.L - 34) * (i + .5) / n
		if x > w.d: break
		var born := _past(w, x)
		var s: float = [-.72, .1, .72, -.25, .45][i % 5] + (OrbFX.rnd(w.seed + i * 7) - .5) * .6
		var r: float = (9 + 7 * OrbFX.rnd(w.seed + i * 3) + (half - D.from) * .20) * minf(1, .35 + born / .16) * (1 + .07 * sin(t * 2.2 + i)) * (1 - gone * (.7 + .3 * OrbFX.rnd(i)))
		puffs.append([_at(w, x + 4 * sin(t * 1.1 + i * 2), s * maxf(0, half - r * .55) * (1 + .3 * gone)), r, i])
	if over:
		# (a thin veil over whoever is inside)
		for q in puffs: if q[2] % 3 == 0:
			_dot(fx, q[0] + Vector2(2, -3), q[1] * .82, Color(ink[1], .34 * (1 - gone)))
			_dot(fx, q[0] + Vector2(-1, -6), q[1] * .42, Color(ink[0], .40 * (1 - gone)))
		return
	for q in puffs: _dot(fx, q[0] + Vector2(3, 5), q[1] + 1, Color(0, 0, 0, .05))
	for q in puffs: _dot(fx, q[0], q[1] + 1.9, edge)
	# (whole in the middle, under the balls)
	if puffs.size() > 3 and gone < .5 and w.has("path"):
		var mid := range(2, maxi(3, int(minf(w.d, w.L) / 24))).map(func(i): return _at(w, i * 24.0))
		if mid.size() > 2: fx.ribbon(mid, _wide(mid, func(i): return half * .5 * (1 - gone * 2) if i > 0 and i < mid.size() - 1 else 2.0), ink[2])
	elif puffs.size() > 3 and gone < .5: fx.ribbon([_at(w, 30), _at(w, 60), _at(w, lerpf(60, minf(w.d, w.L), .9)), _at(w, minf(w.d, w.L))], [2, half * .5 * (1 - gone * 2), half * .5 * (1 - gone * 2), 2], ink[2])
	fx._flush()
	for q in puffs: _dot(fx, q[0], q[1], ink[2])
	for q in puffs: _dot(fx, q[0] + Vector2(-q[1] * .14, -q[1] * .2), q[1] * .72, ink[1])
	for q in puffs: if q[2] % 2: _dot(fx, q[0] + Vector2(-q[1] * .26, -q[1] * .34), q[1] * .36, ink[0])
	for q in puffs: if q[2] % 5 == 2: TrapFX._arc(fx, q[0], q[1] * .5, t * .8 + q[2], 2.6, 1.0, Color(ink[3], .9))

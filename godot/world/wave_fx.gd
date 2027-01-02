class_name WaveFX
## Your waves as they are seen (v0.211), painted with OrbFX as the rest, after the owner's own drawings of them. What they leave on the ground is laid along the way they went (Waves.at),
## and the wave itself on a frame at its front (_f). ground: under the creatures; top: over them, under you.

const SQ := 48.0
const ASH := ["#6e6352", "#453a2c", "#2b2018"]
const WIND_EDGE := Color("#6f929e")
const MIST := ["#ffffff", "#f8ebe8", "#ead3ce", "#c9a29d"]
const VP := Color("#6b4a48")
const NIGHT := ["#0b0712", "#1a0f2e", "#2a1746", "#4a2c80", "#6d3fb8", "#9a78dc"]
const DAWN := ["#ffffff", "#fff2c0", "#ffd070", "#e9a63a", "#8a5a12"]
const DRY := ["#c79a5e", "#94683a", "#5f4223", "#2e1c0e"]
const THORN := Color("#e9dcae")
const CHAR := Color("#1d1712")

static var _stems := []


static func I(n: String, from: Array) -> Array: return ShieldFX.I("wave_" + n, from)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func _off(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0
static func _edge(w: Dictionary, own: Color) -> Color: return Effects.rim(w.el) if w.tier > 0 else own
## A wavy line: smooth, from -1 to 1, one bump for each whole step of x.
static func _wob(x: float, sd: int) -> float:
	var i := floori(x)
	return lerpf(_rnd(sd + i * 7), _rnd(sd + i * 7 + 7), smoothstep(0, 1, x - i)) * 2 - 1
## Uneven teeth, 0 to 1.
static func _teeth(x: float, sd: int) -> float:
	var i := floori(x)
	return pow(1 - absf(2 * (x - i) - 1), 1.35) * (.35 + .65 * _rnd(sd + i * 5))


## The frame at its front: where, which way, and how far it has room to either side.
static func _f(w: Dictionary) -> Dictionary:
	var h := Waves.half(w, w.d)
	var way := Waves.dir(w, w.d)
	return {"o": Waves.tip(w), "f": way, "s": way.orthogonal(), "h": h, "l": h * Waves._room(w, w.pts[-1][2], w.pts[-1][3], -1), "r": h * Waves._room(w, w.pts[-1][2], w.pts[-1][3], 1)}
static func _p(F: Dictionary, x: float, v: float) -> Vector2: return F.o + F.f * x + F.s * v * (F.l if v < 0 else F.r)


## A band across it: from `back` to `front` at each v (-1 to 1), and a rim of `more` round it.
static func _across(fx: OrbFX, F: Dictionary, n: int, back: Callable, front: Callable, c: Color, more := 0.0, wide := 1.0) -> void:
	var a := []
	var b := []
	var k: float = wide * (1 + more / maxf(8, F.h))
	for i in n + 1:
		var v := -1 + 2.0 * i / n
		var x0: float = back.call(v)
		var x1: float = front.call(v)
		var m := more * clampf((x1 - x0) / 5, 0, 1)      # (where there is nothing left, no rim either)
		a.append(_p(F, x0 - m, v * k))
		b.append(_p(F, x1 + m, v * k))
	ShieldFX._strip(fx, a, b, c)
	if more > 0: for l in [a, b]: fx.ribbon(l, range(n + 1).map(func(i): return .7 * clampf((a[i].distance_to(b[i])) / 5, 0, 1)), c)


## A strip of ground along its way, from a to b: `side(s)` says how far out it goes at each place, -1 and 1.
static func _along(fx: OrbFX, w: Dictionary, a: float, b: float, side: Callable, c: Color, step := 10.0) -> void:
	if b - a < 4: return
	var n := maxi(2, int((b - a) / step))
	var l := []
	var r := []
	for i in n + 1:
		var s := lerpf(a, b, float(i) / n)
		l.append(Waves.at(w, s, -side.call(s, 0)))
		r.append(Waves.at(w, s, side.call(s, 1)))
	ShieldFX._strip(fx, l, r, c)


static func _on(w: Dictionary) -> bool:
	var p: Vector2 = w.s.p if w.s.has("p") else Waves.tip(w)
	return Effects._on_view({"storey": w.storey, "x": p.x, "y": p.y})


static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.WAVES:
		if not _on(w): continue
		match w.el:
			"fire": fx.lines(_gorge.bind(fx, w, t))
			"water": fx.lines(_wet.bind(fx, w, t))
			"earth": fx.lines(_furrow.bind(fx, w))
			"lightning": fx.lines(_craters.bind(fx, w, t))
			"steel": fx.lines(_mown.bind(fx, w))
			"plant": fx.lines(_rolled.bind(fx, w, t))
			"frost": fx.lines(_snow.bind(fx, w, t))
			"sand": if w.ended >= 0: fx.lines(_dune.bind(fx, w, t))
			"light": fx.lines(_veil.bind(fx, w, t))
			"dark": fx.lines(_night.bind(fx, w, t))


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.WAVES:
		if not _on(w): continue
		match w.el:
			"fire": fx.lines(_flare.bind(fx, w, t))
			"water": fx.lines(_steed.bind(fx, w, t))
			"earth": fx.lines(_bank.bind(fx, w))
			"wind": fx.lines(_squall.bind(fx, w, t))
			"lightning": fx.lines(_storm.bind(fx, w, t))
			"steel": fx.lines(_scythe.bind(fx, w, t))
			"plant": fx.lines(_bramble.bind(fx, w, t))
			"frost": fx.lines(_front.bind(fx, w, t))
			"sand": if w.ended < 0: fx.lines(_dune.bind(fx, w, t))
			"steam": fx.lines(_fog.bind(fx, w, t))
			"light": fx.lines(_dawn.bind(fx, w, t))
			"dark": fx.lines(_mares.bind(fx, w, t))
	if Run.E.any(func(e): return e.has_meta("scared")): fx.lines(_sweat.bind(fx, t))


# ---- fire: a flare, and two edges that go on burning

## What one edge is like at `s`: [how lit, how much ash].
static func _lit(w: Dictionary, s: float) -> Array:
	var age: float = w.t - Waves.when(w, s)
	if age < 0: return [0.0, 0.0]
	var burns: float = WaveData.KINDS.fire.burns
	var more := .35 * _rnd(int(s / 22) + w.seed)
	return [eo(age / .16) * (1 - seg(age, burns - .25 + more, burns + .1 + more)), seg(age, .25, .8) * (1 - seg(age, burns + .55, burns + 1.15))]


static func _gorge(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("flame", OrbitFX.FLAME)
	var from := WaveData.START * .6
	var fade := 1 - seg(_off(w), 2.9, 4.1)
	_along(fx, w, from, w.d, func(s, i): return Waves.half(w, s) * .97 * sqrt(clampf(minf((s - from) / 26.0, (w.d + 4 - s) / 14.0), 0, 1)) + 3 * _wob(s / 11, w.seed + i), Color(.17, .10, .04, .26 * fade), 8)
	for i in int(w.d / 24):
		var s: float = from + i * 24 + 10 * _rnd(w.seed + i)
		if s > w.d - 12: break
		var p := Waves.at(w, s, (_rnd(w.seed + i * 3) * 2 - 1) * Waves.half(w, s) * .66)
		for j in 4: OrbitFX._oval(fx, p + _dir(j * 1.7 + i) * 7 * _rnd(i + j * 3), i + j * .8, 5 + 9 * _rnd(i * 5 + j), 2.5 + 3.5 * _rnd(i + j), Color(.13, .09, .04, .17 * fade))
	var n := maxi(3, int((w.d - from) / 10))
	for side in [-1, 1]:
		var sd: int = w.seed + (40 if side > 0 else 0)
		var S := range(n + 1).map(func(i): return lerpf(from, w.d, float(i) / n))
		var L := S.map(func(s): return _lit(w, s))
		var mid := S.map(func(s): return Waves.at(w, s, side * Waves.half(w, s)))
		# the black of it, that stays when the flames are gone
		for z: Array in [[1.0, 0], [.6, 1]]:
			fx.ribbon(mid, range(n + 1).map(func(i): return maxf(0, (11 + 4 * _wob(S[i] / 17, sd + 3)) * z[0] * L[i][1])), Color(Color(ASH[z[1]]), .8))
		for z: Array in [[ink[4], 1.0, 1.8, 0], [ink[3], 1.0, 0.0, 0], [ink[2], .84, 0.0, 1], [ink[1], .62, 0.0, 2], [ink[0], .3, 0.0, 3]]:
			var pts := []
			var ws := []
			for i in n + 1:
				var s: float = S[i]
				var k: float = L[i][0] * minf(1, maxf(0, minf(s - from, w.d - s + 14)) / 30)
				var q := _wob(s / 15 - t * 1.3, sd + z[3] * 3) * .5 + _wob(s / 8 + t * 3.2, sd + 11 + z[3]) * .5
				pts.append(Waves.at(w, s, side * (Waves.half(w, s) + 3 * _wob(s / 19 + t * 1.1, sd + 21))))
				ws.append(maxf(0, (12.5 + 4.5 * q) * z[1] * k + (z[2] if k > .1 else 0.0)))
			fx.ribbon(pts, ws, z[0])
		# the charred wood in the middle of it, in pieces
		for i in range(0, n, 2):
			var g: float = _rnd(sd + i * 3)
			if g < .62 or L[i][1] < .3 or L[i][0] < .4: continue
			fx.ribbon([mid[i] + _dir(g * 20) * 3, mid[mini(i + 1, n)] + _dir(g * 31) * 2.5, mid[mini(i + 2, n)] + _dir(g * 47) * 3], [.4, 3.2 * g * L[i][1], .3], CHAR)
		# tongues that lick out of it, each in its own time
		for i in range(1, n, 3):
			if L[i][0] < .3: continue
			var c := t * (1.5 + _rnd(sd + i)) + _rnd(sd + i * 9)
			var u := fposmod(c, 1.0)
			var at: Vector2 = mid[i]
			var out: Vector2 = Waves.dir(w, S[i]).orthogonal() * (1 if (i / 3 + floori(c)) % 2 else -1)
			ChainFX._tongue(fx, at + out * 7, out.angle() + .7 * sin(i + floorf(c)), (11 + 8 * _rnd(i + floori(c))) * lens(u) * L[i][0], 4.2, .5, ink, ink[4])
			_dot(fx, at + out * (10 + 20 * u) + Waves.dir(w, S[i]) * 6 * sin(i), 1.7 * (1 - u) * L[i][0], ink[1])
		# embers in the ash
		for i in range(0, n, 2):
			if L[i][0] < .2 and L[i][1] > .1 and _rnd(sd + i) > .4: _dot(fx, mid[i] + _dir(i * 2.1) * 5, 1.8 * L[i][1] * (.6 + .4 * sin(t * 9 + i)), ink[2])


static func _flare(fx: OrbFX, w: Dictionary, t: float) -> void:
	var k := eo(w.t / .15) * (1 - seg(_off(w), 0, .28))
	if k <= .03: return
	var ink := I("flame", OrbitFX.FLAME)
	var F := _f(w)
	var bow := func(v: float) -> float: return -11 * v * v - 9 * pow(absf(v), 7) + 2.5 * _wob(v * 3 + t * 5, w.seed)
	for z: Array in [[_edge(w, ink[4]), 1.0, 1.8, 0], [ink[3], 1.0, 0.0, 0], [ink[2], .8, 0.0, 1], [ink[1], .58, 0.0, 2], [ink[0], .32, 0.0, 3]]:
		_across(fx, F, 36, func(v): return bow.call(v) - (7 + 27 * _teeth(v * 5 + t * 1.6 + z[3] * .07, w.seed) + 5 * _wob(v * 9 - t * 7, w.seed + 5)) * z[1] * k * pow(maxf(0, 1 - pow(absf(v), 9)), .5),
			func(v): return bow.call(v) + (5 + 3.5 * _wob(v * 8 + t * 8, w.seed + 9)) * z[1] * k * pow(maxf(0, 1 - pow(absf(v), 9)), .5), z[0], z[2])
	for i in 12:
		var u := fposmod(t * 2.2 + _rnd(w.seed + i), 1.0)
		_dot(fx, _p(F, 4 + 22 * u, lerpf(-1, 1, _rnd(i * 3 + floori(t * 2.2 + _rnd(w.seed + i))))), 2.2 * (1 - u) * k, ink[1])


# ---- water: a thick wave, its wet way, and how it breaks

static func _wet(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("water", OrbitFX.WAVE)
	var a := 1 - seg(_off(w), .5, 1.45)
	if a <= 0: return
	var from := WaveData.START * .5
	var rim := func(s, i): return Waves.half(w, s) * minf(1, .45 + (s - from) / 40) * .93 + 4 * _wob(s / 9, w.seed + i * 30)
	_along(fx, w, from, w.d, rim, Color(.10, .22, .33, .34 * a), 7)
	for i in 15:
		var s: float = from + (w.d - from - 20) * _rnd(w.seed + i * 3)
		if s < from + 8: continue
		var off: float = (_rnd(w.seed + i * 5) * 2 - 1) * Waves.half(w, s) * .8
		var L: float = 20 + 26 * _rnd(i + w.seed)
		var go := 9 * sin(t * 1.3 + i)
		fx.ribbon(range(8).map(func(j): return Waves.at(w, minf(w.d, s + go + L * j / 7.0), off + 2.6 * sin(j * .9 + i + t * 2))), range(8).map(func(j): return 1.7 * lens(j / 7.0) * a), Color(ink[1 if i % 3 else 2], .6 * a))


static func _steed(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("water", OrbitFX.WAVE)
	var e := _off(w)
	var F := _f(w)
	var born := eo(w.t / .3)
	var rim := _edge(w, ink[4])
	# (its push runs out: the back comes up to the front; against a wall it is flattened)
	var shut := 1 - eo(e / (.3 if w.wall else .48)) if e >= 0 else 1.0
	var deep := (66.0 if w.wall else 60.0) * shut * born
	var bow := func(v: float) -> float: return (-13 * pow(absf(v), 2.2) + 2 * sin(v * 7 + t * 6)) * (1.0 if not w.wall or e < 0 else shut) + (6.0 * (1 - shut) if not w.wall else 0.0)
	var back := func(v: float, k: float) -> float: return bow.call(v) - deep * k * (.2 + .8 * sqrt(maxf(0, 1 - pow(absf(v), 3.2)))) + 4 * k * sin(v * 5 + t * 4) * shut
	if deep > 3:
		# its shadow on the wet ground behind
		_across(fx, F, 20, func(v): return back.call(v, 1.22), bow, Color(.09, .20, .38, .35), 0.0, .97)
		for z: Array in [[1.0, rim, 1.8], [1.0, ink[3], 0.0], [.78, ink[2], 0.0], [.46, Color("#63b0f5"), 0.0], [.26, ink[1], 0.0]]: _across(fx, F, 24, func(v): return back.call(v, z[0]), bow, z[1], z[2])
		for i in 12:      # (streaks that run up its back)
			var c := t * 1.6 + _rnd(w.seed + i)
			var u := fposmod(c, 1.0)
			var v := (_rnd(w.seed + i * 3 + floori(c) * 7) * 2 - 1) * .85
			var x := lerpf(-deep * .85, -6, u)
			fx.ribbon(range(6).map(func(j): return _p(F, bow.call(v) + x + 3 * sin(j * 1.2 + i), v + (j - 2.5) * .075)), range(6).map(func(j): return 1.9 * lens(.1 + .8 * j / 5.0) * lens(u) * shut), ink[0 if i % 2 else 1])
	# the foam: lumps along its lip; at the end they are all that is left, and go as bubbles
	var n := 30
	var spread := 1 + (.75 * eo(e / .5) if e >= 0 and w.wall else 0.0)
	for pass_ in 3:
		for i in n:
			var g := _rnd(w.seed + i * 7)
			var v := (-1 + 2 * (i + .5) / n) * spread
			var gone := 1 - seg(e, .35 + .55 * g, .6 + .75 * g) if e >= 0 else 1.0
			var x: float = (bow.call(clampf(v, -1, 1)) if absf(v) < 1 else bow.call(1.0)) + (2.5 * sin(t * 12 + i * 1.7) if e < 0 else -(3 + 13 * g * eo(e / .4)) if w.wall else 14 * g * eo(e / .5))
			var r := (4.6 + 3.8 * _rnd(w.seed + i * 3) + 1.1 * sin(t * 10 + i * 2.3)) * born * gone
			var p: Vector2 = _p(F, x, v) if absf(v) <= 1 else _p(F, x, signf(v)) + F.s * (v - signf(v)) * F.h
			if pass_ == 0: _dot(fx, p, r + 1.6 if r > .8 else 0.0, rim)
			elif pass_ == 1: _dot(fx, p, r, Color("#c4e6ff"))
			else: _dot(fx, p - Vector2(.8, 1.1), r * .8, ink[0])
	for i in 9 if e < 0 else 0:
		var u := fposmod(t * 2.6 + _rnd(i + w.seed), 1.0)
		_dot(fx, _p(F, 5 + 15 * u, _rnd(i * 5 + floori(t * 2.6 + _rnd(i + w.seed))) * 2 - 1), 2.0 * (1 - u) * born, ink[0])


# ---- earth: rocks that gather as they roll

static func _furrow(fx: OrbFX, w: Dictionary) -> void:
	var a := 1 - seg(_off(w), 1.8, 2.5)
	var from := WaveData.START * .7
	if w.d < from + 8: return
	for z: Array in [[1.0, 4.0, Color("#7a6133")], [.9, 0.0, Color("#4f3c1f")], [.8, 2.0, Color("#5c4726")]]:
		_along(fx, w, from, w.d - 6, func(s, i): return Waves.half(w, s) * .98 * z[0] * minf(1, .3 + (s - from) / 60) + z[1] * _wob(s / 8, w.seed + i * 20), Color(z[2], .88 * a), 9)
	for i in 34:
		var s: float = from + (w.d - from - 26) * sqrt(_rnd(w.seed + i * 3))
		if s < from + 14: continue
		var off: float = (_rnd(w.seed + i * 5) * 2 - 1) * Waves.half(w, s) * .74
		fx.ribbon([Waves.at(w, s, off), Waves.at(w, s + 10, off), Waves.at(w, s + 16 + 16 * _rnd(i), off * 1.04)], [0.0, 1.4, 0.0], Color(Color("#3a2b15") if i % 3 else Color("#8a6c3c"), .7 * a))


static func _bank(fx: OrbFX, w: Dictionary) -> void:
	var F := _f(w)
	var e := _off(w)
	var grown: float = Waves.half(w, w.d) / maxf(1, w.half)
	var rim := _edge(w, Color("#1f1812"))
	var ink := I("rock", OrbitFX.ROCK)
	# beige dust that it raises behind it, and all round as it stops
	for i in 20:
		var u := fposmod(w.t * 1.4 + _rnd(i * 3 + w.seed), 1.0) if e < 0 else clampf(e / .9 + .1 * _rnd(i), 0, 1)
		var v := _rnd(w.seed + i * 5) * 2.3 - 1.15
		var x: float = -26 - 44 * u if e < 0 else -6 + (i % 2 * 2 - 1) * (12 + 30 * eo(u))
		_dot(fx, _p(F, x, v), (4 + 7 * _rnd(i)) * grown * (1 - u) * minf(1, u * 6 + .2), Color(.76, .66, .47, .6))
	var n := 17
	for i in n:
		# (nearer the front, those that go over)
		var j := (i * 7) % n
		var v := -1 + 2 * (j + .5) / n
		var joins := absf(v) * .72
		var k := eo((grown - joins * .8) / .28)
		if k <= .05: continue
		var r: float = (10 + 8.5 * _rnd(w.seed + j * 3)) * lerpf(.62, 1, grown) * k * (1 - .15 * v * v)
		var x: float = -15 - 15 * v * v + (j % 3 - 1) * 9 * grown
		var hop := absf(sin(w.d / (r * 1.6) + j * 1.7)) * 5 * (1 - eo(e / .2)) if e >= 0 else absf(sin(w.d / (r * 1.6) + j * 1.7)) * 5
		var p := _p(F, x, v * .96)
		var sd: int = w.seed + j
		var falls := seg(e, 1.45 + .3 * _rnd(sd), 1.75 + .3 * _rnd(sd)) if e >= 0 else 0.0
		if falls > 0:
			# it comes apart in small stones
			var left := 1 - seg(e, 2.05, 2.5)
			for m in 6: ChainFX._lump(fx, p + _dir(m * 1.05 + j) * r * (.35 + .55 * falls) * (.6 + .6 * _rnd(sd + m)), r * (.42 - .1 * falls) * left * (.7 + .5 * _rnd(m + sd * 2)), m + j, sd + m, rim)
			continue
		var turn: float = w.d / maxf(r, 6) + _rnd(sd) * 6
		var b := Basis(Vector3(-F.f.y, F.f.x, 0), turn) * Basis(Vector3(_rnd(sd) - .5, _rnd(sd + 2) - .5, .6).normalized(), _rnd(sd + 1) * TAU)
		if e < .22: OrbitFX._rock(fx, p, r, j % 3, b, rim, hop)
		else: fx.baked("wave:%d:%d:%d:%d" % [w.seed, j, int(r * 4), int(turn * 8)], p, OrbitFX._rock.bind(fx, Vector2.ZERO, r, j % 3, b, rim, 0.0))
	if e < 0: for i in 12:
		var u := fposmod(w.t * 3 + _rnd(i + w.seed), 1.0)
		fx._bit(_p(F, 12 + 26 * u, _rnd(i * 3 + w.seed) * 2 - 1), 3.2 * (1 - u) * grown + .6, i + u * 5, ink[i % 3], true)
	elif e < .5: fx.bits(F.o, e / .5, 20, F.h * 1.1, 5, [ink[0], ink[1], ink[2]], {"seed": w.seed % 50, "ang": F.f.angle()}, 1.6)


# ---- wind: many streams that bend with it

static func _squall(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("air", OrbitFX.AIR)
	var e := _off(w)
	var F := _f(w)
	var q := seg(e, 0, .5) if e >= 0 else 0.0
	var edge := _edge(w, WIND_EDGE)
	var L := []
	for i in 17:
		var g := _rnd(w.seed + i * 3)
		var v := -1 + 2 * (i + .5) / 17 + .05 * (g - .5)
		var long: float = 62 + 66 * _rnd(w.seed + i * 5)
		var head: float = w.d + 4 - 20 * g - 16 * v * v + 9 * sin(t * 5 + i * 2.1) + 62 * eo(q)
		var tail := maxf(4, head - long * (1 - .75 * q))
		if head - tail < 12: continue
		var pts := []
		for j in 13:
			var s := lerpf(tail, head, j / 12.0)
			var off: float = v * Waves.half(w, minf(s, w.d)) * (.42 + .58 * smoothstep(0, 90, s)) + 3.2 * sin(s * .045 + i * 1.3 + t * 3)
			var past := maxf(0, s - w.d + 8)
			if past > 0 and w.wall:      # (against a wall it opens to both sides)
				pts.append(Waves.at(w, w.d - 8 + 8 * (1 - exp(-past / 14)), off) + F.s * signf(v + .001) * past * 1.25)
			else: pts.append(Waves.at(w, minf(s, w.d), off) + F.f * maxf(0, s - w.d))
			if pts.size() > 1 and not w.wall and (pts[-1] - pts[-2]).dot(Waves.dir(w, minf(s, w.d))) < 1.5: pts[-1] = pts[-2] + Waves.dir(w, minf(s, w.d)) * 1.5
		var fat: float = (2.3 + 2.9 * _rnd(w.seed + i * 11)) * (1 - q * q) * minf(1, w.t / .12 + .2)
		L.append([pts, range(13).map(func(j): return fat * pow(lens(.02 + .96 * j / 12.0), .8)), i])
	for l in L: fx.ribbon(l[0], l[1].map(func(x): return x + 1.1), Color(edge, .6))
	for l in L: fx.ribbon(l[0], l[1], Color(ink[0] if l[2] % 3 else ink[1], .93))
	for l in L: if l[2] % 2: fx.ribbon(l[0].slice(0, 9), l[1].slice(0, 9).map(func(x): return x * .4), Color(ink[2], .8))
	for i in 7:
		var u := fposmod(t * 1.8 + _rnd(i + w.seed), 1.0)
		fx._bit(Waves.at(w, clampf(w.d - 20 - 70 * u, 4, w.d), (_rnd(i * 5 + w.seed) * 2 - 1) * F.h * .8), 2.2 * (1 - u) * (1 - q), t * 6 + i, Color("#8f9a52") if i % 2 else Color("#b9b06a"), false, 1.8)


# ---- lightning: four rows of bolts

static func _craters(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("bolt", OrbitFX.BOLT)
	for row in w.s.rows:
		var z: float = w.t - row.at
		for b in row.bolts:
			var p: Vector2 = b[0]
			var sd: int = b[1]
			if z < 0:
				# where it is going to fall: a ring that closes
				var u := clampf(1 + z / WaveData.KINDS.lightning.warn, 0, 1)
				fx.ring(p, lerpf(22, 6, u), 1.6, Color(ink[0], .25 + .6 * u))
				continue
			var a := 1 - seg(z, 1.25, 2.0)
			if a <= 0: continue
			for i in 9:
				var g := i * TAU / 9 + _rnd(sd + i)
				_dot(fx, p + _dir(g) * (9 + 8 * _rnd(sd + i * 3)), 3.4 + 3.2 * _rnd(sd + i), Color(.25, .18, .08, .5 * a))
			_dot(fx, p, 10.5, Color(.22, .15, .07, .85 * a))
			_dot(fx, p + Vector2(.8, 1), 7.2, Color(.07, .05, .04, .95 * a))
			for i in 6:
				var g := i * TAU / 6 + _rnd(sd + i * 7)
				fx.crack(p, g, 15 + 9 * _rnd(sd + i), 1.8, Color(.10, .07, .03, .7 * a), sd + i)
				if z < .6: fx.crack(p, g, (13 + 8 * _rnd(sd + i)), 1.3 * (1 - z / .6), ink[0 if z < .25 else 1], sd + i)


static func _storm(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("bolt", OrbitFX.BOLT)
	var rim := _edge(w, ink[3])
	for row in w.s.rows:
		var z: float = w.t - row.at
		if z < 0 or z > .75: continue
		for b in row.bolts:
			var p: Vector2 = b[0]
			var sd: int = b[1]
			var late := .05 * _rnd(sd)
			var x := z - late
			if x < 0: continue
			if x < .24:
				var k := 1 - x / .24
				var tick := int(t * 24) + sd
				_dot(fx, p, 33 * (1 - .3 * k), Color(ink[1], .22 * k))
				var sky := p + Vector2(62 + 26 * _rnd(sd), -118 - 30 * _rnd(sd + 2))
				fx.bolt(sky, p, 6.0 * k + .8, tick, [ink[1], ink[2]], rim, false)
				fx.bolt(sky, p, 3.6 * k + .4, tick, [Color.WHITE, ink[0]], ink[1], false)
				var at := sky.lerp(p, .5)
				fx.bolt(at, at + Vector2(-26 + 52 * _rnd(tick), 20), 2.2 * k, tick + 3, [ink[0], ink[1]], rim)
				OrbitFX._spiky(fx, p, 21 * k + 5, 9, sd, sd, .3, ink[2], 1.4)
				OrbitFX._spiky(fx, p, 21 * k + 5, 9, sd, sd, .3, Color.WHITE)
			# clods, and a little smoke
			fx.bits(p, seg(x, 0, .5), 9, 31, 4.4, [Color("#8a6c3c"), Color("#5f4223"), Color("#3a2b15")], {"seed": sd % 50, "ang": 0.0})
			for i in 3: _dot(fx, p + Vector2(4 * i - 4, -5 - 20 * x) + _dir(i * 2.1) * 6, 7 * lens(seg(x, .1, .75)), Color(.35, .32, .28, .35))


# ---- steel: the blade of a scythe, and nothing else

static func _mown(fx: OrbFX, w: Dictionary) -> void:
	if w.wait > 0: return
	var a := 1 - seg(_off(w), .7, 1.3)
	for i in 23:
		var v := -.96 + 1.92 * i / 22
		var g := _rnd(w.seed + i * 3)
		var to: float = w.d - 34 - 40 * v * v
		var s := 22 + 26 * g
		if to < s + 14: continue
		fx.ribbon([Waves.at(w, s, v * w.half), Waves.at(w, (s + to) / 2, v * w.half), Waves.at(w, to, v * w.half)], [.3, .9 + .5 * g, .2], Color(Color("#565a2b") if i % 2 else Color("#b3b071"), .6 * a))


## The crescent at v: [its back, its edge].
static func _blade(v: float, h: float) -> Array:
	var f := 20 - 49 * v * v * h / 72
	return [f - 30 * pow(maxf(0, 1 - v * v), .75) * minf(1, h / 60), f]


static func _plate(fx: OrbFX, x: Transform2D, F: Dictionary, a: float, b: float, n: int, c: Color, lo: float, hi: float, more := 0.0) -> void:
	var l := []
	var r := []
	for i in n + 1:
		var v := lerpf(a, b, float(i) / n)
		var q := _blade(v, F.h)
		var y: float = v * (F.l if v < 0 else F.r)
		l.append(x * Vector2(lerpf(q[0], q[1], lo), y))
		r.append(x * Vector2(lerpf(q[0], q[1], hi), y))
	ShieldFX._strip(fx, l, r, c, more)


## Its tones, from the spine to the edge.
static func _steel(fx: OrbFX, x: Transform2D, F: Dictionary, a: float, b: float, n: int, rim: Color, part: int) -> void:
	var ink := I("iron", OrbitFX.IRON)
	if part == 0: return _plate(fx, x, F, a, b, n, rim, 0, 1, 1.7)
	_plate(fx, x, F, a, b, n, ink[3], 0, 1)
	_plate(fx, x, F, a, b, n, ink[2], .16, 1)
	_plate(fx, x, F, a, b, n, ink[1], .5, 1)
	_plate(fx, x, F, a, b, n, ink[0], .8, 1)


static func _scythe(fx: OrbFX, w: Dictionary, t: float) -> void:
	var d: Dictionary = WaveData.KINDS.steel
	var ink := I("iron", OrbitFX.IRON)
	var gold := I("gold", OrbitFX.GOLD)
	var F := _f(w)
	var e := _off(w)
	var rim := _edge(w, ink[4])
	var x := Transform2D(F.f, F.s, F.o)
	for s in w.s.sparks:      # (whom it has cut)
		var z: float = (w.t - s[1]) / .28
		if z >= 1: continue
		var u := _dir(s[2] + .6)
		fx.ribbon([s[0] - u * 26, s[0], s[0] + u * 26], [0.0, 3.4 * (1 - z), 0.0], rim)
		fx.ribbon([s[0] - u * 24, s[0], s[0] + u * 24], [0.0, 2.2 * (1 - z), 0.0], Color.WHITE)
		fx.bits(s[0], z, 6, 28, 2.2, [ink[0], ink[1], gold[1]], {"seed": int(s[1] * 50) % 50, "ang": s[2]}, 1.0, 2.6, false)
	if w.s.kill >= 0 and w.t - w.s.kill < .7:      # (it is yours again)
		var z: float = (w.t - w.s.kill) / .7
		var R := 30.0
		var n := int(40 * minf(1, z * 2)) + 1
		for c: Array in [[2.6, gold[3]], [1.5, gold[1]]]: fx.ribbon(range(n + 1).map(func(i): return Run.P.position + _dir(-PI / 2 + TAU * i / 40.0) * R), range(n + 1).map(func(i): return c[0] * (1 - seg(z, .75, 1))), c[1])
	if w.wait > 0:
		# the circle, and seven plates that close from the middle out
		var u: float = 1 - w.wait / (d.forge * (.35 if w.back else 1.0))
		var c: Vector2 = F.o + F.f * 2
		TrapFX._circle(fx, c, 40, clampf(u * 3, 0, 1), t * 1.6, Color(gold[1], 1 - seg(u, .85, 1)), Color(gold[2], 1 - seg(u, .85, 1)), 1.8)
		for pass_ in 2:
			for i in 7:
				var on := eo((u - .1 - .08 * absi(i - 3)) / .22)
				if on <= 0: continue
				var y := Transform2D(F.f, F.s, F.o - F.f * 14 * (1 - on))
				_steel(fx, y, F, (i - 3.5) / 3.5, (i - 2.5) / 3.5, 4, rim, pass_)
				var seam := 1 - seg(u, .68, .9)
				if pass_ and seam > 0 and i < 6: _plate(fx, x, F, (i - 2.5) / 3.5 - .012, (i - 2.5) / 3.5 + .012, 1, Color(ink[4], seam), 0, 1)
		var glint := seg(u, .7, 1.0)
		if glint > 0 and glint < 1:
			var v := lerpf(-.9, .9, glint)
			_plate(fx, x, F, v - .09, v + .09, 3, Color.WHITE, 0, 1)
		return
	if e < 0 or e < .03:
		for i in 15:      # (the air it leaves cut behind)
			var v := -.93 + 1.86 * i / 14
			var q := _blade(v, F.h)
			var L: float = minf(w.d, 34 + 26 * _rnd(i + int(t * 30)))
			fx.ribbon([x * Vector2(q[0], v * F.h), x * Vector2(q[0] - L, v * F.h)], [1.5, 0.0], Color(1, 1, 1, .75))
		_plate(fx, Transform2D(F.f, F.s, F.o + Vector2(5, 8)), F, -1, 1, 20, Color(.05, .04, .02, .28), 0, 1)
		_steel(fx, x, F, -1, 1, 26, rim, 0)
		_steel(fx, x, F, -1, 1, 26, rim, 1)
		_plate(fx, x, F, -.7, .7, 14, ink[4], .30, .34)
		return
	# it breaks in five, that spin, lie there and go to filings
	var cuts := [-1.0, -.66, -.13, .2, .72, 1.0]
	var left := 1 - seg(e, .75, 1.15)
	for i in 5 if left > 0 else 0:
		var v: float = (cuts[i] + cuts[i + 1]) / 2
		var q := _blade(v, F.h)
		var c := Vector2((q[0] + q[1]) / 2, v * F.h)
		var g := _rnd(w.seed + i * 3)
		var stuck: bool = w.wall and i == 2
		var far := 0.0 if stuck else eo(e / .45)
		var go := Vector2((-1 if w.wall else 1) * (4 + 46 * g), v * 24 + 16 * (g - .5)) * far
		var y := x * Transform2D((g - .5) * 2.6 * far, Vector2.ONE * (.35 + .65 * left), 0, c + go) * Transform2D(0, -c)
		for pass_ in 2: _steel(fx, y, F, cuts[i], cuts[i + 1], 6, rim, pass_)
	if e < .5: fx.bits(F.o, e / .5, 16, 52, 3.0, [ink[0], ink[1], ink[2]], {"seed": w.seed % 50, "ang": F.f.angle() + (PI if w.wall else 0.0)}, 1.3)
	for i in 36 if e > .7 else 0:
		var k := lens(seg(e, .7 + .2 * _rnd(i), 1.34))
		fx._bit(_p(F, -18 + 40 * _rnd(w.seed + i * 3) - (26 if w.wall else 0), _rnd(w.seed + i * 5) * 2 - 1), 1.9 * k, i, ink[i % 3], false)


# ---- plant: a tumbleweed

## Its stems, each round the ball its own uneven way: [points, how thick, is it dry].
static func _ball() -> Array:
	if _stems.is_empty():
		for i in 18:
			var n := (Vector3(_rnd(i * 3), _rnd(i * 5 + 1), _rnd(i * 7 + 2)) - Vector3.ONE * .5).normalized()
			var a := n.cross(Vector3(0, 0, 1) if absf(n.z) < .9 else Vector3(1, 0, 0)).normalized()
			var b := n.cross(a)
			var off := (_rnd(i + 9) - .5) * .75
			var span := 3.4 + 2.2 * _rnd(i + 4)
			var P := []
			for j in 28:
				var g: float = _rnd(i + 6) * TAU + j / 27.0 * span
				var o := off + .16 * sin(g * 3 + i)
				P.append((a * cos(g) + b * sin(g)) * sqrt(maxf(0, 1 - o * o)) * (.9 + .1 * sin(g * 5 + i)) + n * o)
			_stems.append([P, .04 + .03 * _rnd(i + 1), i % 5 == 3])
	return _stems


## Half of it: the far one, with the gloom inside, or the near one. `full`: nobody in it, so that no stem is left out.
static func _half(fx: OrbFX, p: Vector2, R: float, B: Basis, near: bool, full: bool, rim: Color) -> void:
	if R < 3: return
	var green := I("green", OrbitFX.GREEN)
	var dry := I("dry", DRY)
	if not near:
		_dot(fx, p + Vector2(.2, .3) * R, R * 1.04, Color(.05, .04, .02, .34))
		_dot(fx, p, R * .95, Color(.08, .13, .05, .62))
	var L := []
	var all := _ball()
	for i in all.size():
		if near and not full and i % 5 < 2: continue
		var run := []
		var P: Array = all[i][0]
		for j in P.size() + 1:
			var v: Vector3 = B * P[j] if j < P.size() else Vector3.ZERO
			if j < P.size() and (v.z >= .02 if near else v.z < .1): run.append([p + Vector2(v.x, v.y) * R * (1 + .13 * v.z), j])
			elif run.size() > 2:
				L.append([run, all[i][1] * R, all[i][2], i])
				run = []
			else: run = []
	for l in L:
		var pts: Array = l[0].map(func(q): return q[0])
		var n := pts.size()
		var ws := range(n).map(func(j): return l[1] * (1.0 if near else .8) * minf(1, minf(j, n - 1 - j) * .4 + .3))
		var ink: Array = dry if l[2] else green
		fx.ribbon(pts, ws.map(func(x): return x + 1.5), rim if near else green[4])
		for j in range(1, n - 1, 3):
			var a: float = (pts[j + 1] - pts[j - 1]).angle()
			var h: float = a + (1.35 if (l[0][j][1] >> 1) % 2 else -1.35)
			var o := _dir(a) * R * .04
			fx._plain([pts[j] + o, pts[j] + _dir(h) * R * .17, pts[j] - o], THORN if near else Color("#6d6a48"))
		fx.ribbon(pts, ws, ink[2] if near else Color("#21441f") if not l[2] else ink[2])
		if not near: continue
		fx.ribbon(pts.map(func(q): return q - Vector2(.5, .7)), ws.map(func(x): return x * .55), ink[1])
		if l[3] % 2 == 0: for j in range(3, n - 2, 6):
			var a: float = (pts[j + 1] - pts[j - 1]).angle()
			NovaFX._frond(fx, pts[j], a + (.9 if (l[0][j][1] >> 2) % 2 else -.9), R * .34, green, 1.0)


static func _rolled(fx: OrbFX, w: Dictionary, t: float) -> void:
	var T: Array = w.s.trail
	for i in range(0, T.size(), 1):
		var age: float = w.t - T[i][1]
		if age > 1.1: continue
		var a := .55 * (1 - age / 1.1)
		for j in 2:
			var g := _rnd(int(T[i][1] * 60) * 3 + j)
			var p: Vector2 = T[i][0] + _dir(T[i][2] + PI / 2) * (g * 2 - 1) * Waves.radius(w) * .8
			fx.ribbon([p, p + _dir(T[i][2] + .5 * (g - .5)) * (7 + 8 * g)], [1.1, .2], Color(Color("#565a2b") if j else Color("#a4a558"), a))
	if w.ended < 0: _half(fx, w.s.p, Waves.radius(w), w.s.b, false, true, Color("#142a12"))


static func _bramble(fx: OrbFX, w: Dictionary, t: float) -> void:
	var green := I("green", OrbitFX.GREEN)
	var dry := I("dry", DRY)
	var rim := _edge(w, green[4])
	for k in w.s.knocks:
		var z: float = (w.t - k[1]) / .45
		if z < 1:
			fx.bits(k[0], z, 9, 30, 3.6, [green[0], green[1], Color("#b9a880")], {"seed": int(k[1] * 40) % 50, "ang": k[2]}, 1.2)
			for i in 5: _dot(fx, k[0] + _dir(k[2] + (i - 2) * .6) * 20 * eo(z), 5 * (1 - z), Color(.76, .68, .5, .5))
	if w.ended < 0: return _half(fx, w.s.p, Waves.radius(w), w.s.b, true, w.s.on.is_empty(), rim)
	var e: float = clampf(_off(w) / WaveData.KINDS.plant.after, 0, 1)
	var p: Vector2 = w.s.p
	var R: float = Waves.radius(w)
	for i in 8: _dot(fx, p + _dir(i * .8) * R * (.4 + 1.0 * eo(e * 2)), 8 * (1 - seg(e, 0, .5)), Color(.76, .68, .5, .5))
	if e < .16: OrbitFX._spiky(fx, p, R * 1.1 * (1 - e * 4), 11, w.seed, 0, .4, Color.WHITE)
	for i in 34:
		var a := i * 2.4 + .4 * _rnd(i)
		var q := p + _dir(a) * (R * .35 + (.1 + 1.75 * pow(_rnd(i * 3 + 1), .8)) * SQ * eo(e / .55))
		var s := (5 + 15 * _rnd(i + 5)) * (1 - pow(seg(e, .55, 1), 2))
		var h := a + e * 3 * (_rnd(i) - .5)
		if s < 2: continue
		if i % 3 == 2:
			NovaFX._frond(fx, q, h, s * .95, green, 1.0)
			continue
		var u := _dir(h)
		var o := u.orthogonal()
		var pts := range(7).map(func(j): return q + u * (j / 3.0 - 1) * s + o * s * .35 * (1 - pow(j / 3.0 - 1, 2)))
		var ink := dry if i % 4 == 1 else green
		fx.ribbon(pts, range(7).map(func(j): return 1.5 + 1.9 * lens(.1 + .8 * j / 6.0)), ink[3])
		fx.ribbon(pts, range(7).map(func(j): return .3 + 1.7 * lens(.1 + .8 * j / 6.0)), ink[1])
		for j in [1, 4]: fx._plain([pts[j] - u * 1.5, pts[j] + _dir(h + 1.3) * s * .35, pts[j] + u * 1.5], THORN)


# ---- frost: deep snow

static func _snow(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("snow", OrbitFX.SNOW)
	var melt: float = w.t - w.s.melt if w.s.melt >= 0 else -1.0
	var from := WaveData.START * .5
	if w.d < from + 12: return
	var full := Waves.half(w, w.d)
	var out := func(s: float, i: int, more: float) -> float:
		var u := (s - from) / 105
		var end: float = (w.d + 6 - s) / 26.0 if w.ended >= 0 else (w.d - 4 - s) / 34.0
		return maxf(0, (full * sqrt(clampf(1 - pow(1 - minf(u, 1), 2), 0, 1)) * (sqrt(clampf(end * (2 - minf(end, 1)), 0, 1)) if end < 1 else 1.0) + 3.5 * _wob(s / 9, w.seed + i * 31) + 2.5 * _wob(s / 21, w.seed + i * 17)) + more)
	if melt < 0:
		_along(fx, w, from - 2, w.d + 2, func(s, i): return out.call(s, i, 3.2), ink[4], 8)
		_along(fx, w, from, w.d, func(s, i): return out.call(s, i, 1.2), ink[2], 8)
		_along(fx, w, from + 2, w.d, func(s, i): return out.call(s, i, -2.4), ink[1], 8)
		_along(fx, w, from + 6, w.d - 4, func(s, i): return out.call(s, i, -8 + 2 * _wob(s / 12, i + 3)), Color("#f5fbff"), 12)
		for i in 26:      # (what the wind has left on it)
			var s: float = from + 20 + _rnd(w.seed + i * 3) * WaveData.LONG * .92
			if s > w.d - 14: continue
			var p := Waves.at(w, s, (_rnd(w.seed + i * 5) * 2 - 1) * out.call(s, 0, -16))
			_dot(fx, p + Vector2(.9, 1.2), 1.8 + 1.4 * _rnd(i), ink[2])
			_dot(fx, p, 1.6 + 1.4 * _rnd(i), Color.WHITE)
		# trenches where they wade; you only leave your steps
		for z: Array in [[1.5, ink[2]], [0.0, ink[3]]]: for q in w.s.tracks: if not q[2]: _dot(fx, q[0] + Vector2(-1, -1.4) * (1 if z[0] == 0 else 0), q[1] + z[0], z[1])
		for q in w.s.tracks:
			if not q[2]:
				if q[4] % 2: _dot(fx, q[0], 2.6, Color("#5d93bd"))
			else: OrbitFX._oval(fx, q[0] + q[3].orthogonal() * (4.5 if q[4] % 2 else -4.5), q[3].angle(), 4.6, 2.6, ink[2])
		return
	# it goes in sheets of water, from the edges and from holes that open in it
	var q := clampf(melt / .9, 0, 1)
	for i in 46:
		var g := _rnd(w.seed + i * 3)
		var s: float = from + 12 + g * (w.d - from - 20)
		var k := 1 - seg(q, .25 + .5 * _rnd(i + 7), .5 + .5 * _rnd(i + 7))
		var p := Waves.at(w, s, (_rnd(w.seed + i * 5) * 2 - 1) * out.call(s, 0, -12))
		OrbitFX._oval(fx, p, i, (13 + 15 * _rnd(i)) * k, (8 + 8 * _rnd(i + 2)) * k, Color("#3d7299"))
	for i in 30:
		var s: float = from + 12 + _rnd(w.seed + i * 7) * (w.d - from - 20)
		var k := 1 - seg(q, .1 * _rnd(i), .3 + .35 * _rnd(i + 3))
		var p := Waves.at(w, s, (_rnd(w.seed + i * 11) * 2 - 1) * out.call(s, 0, -14))
		OrbitFX._oval(fx, p, i * 2, (18 + 12 * _rnd(i)) * k, (12 + 8 * _rnd(i + 2)) * k, Color("#eaf6ff"))


static func _front(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("snow", OrbitFX.SNOW)
	var e := _off(w)
	var F := _f(w)
	var melt: float = seg(w.t - w.s.melt, 0, .4) if w.s.melt >= 0 else 0.0
	var born := eo(w.t / .3)
	# whoever is in it, up to the waist
	for b in w.s.sunk:
		if not is_instance_valid(b): continue
		var k: float = eo(w.s.sunk[b]) * (1 - melt)
		if k < .1: continue
		var r: float = b.r * 1.08 + 2
		for z: Array in [[1.5, ink[3], 0.0], [0.0, ink[1], 0.0], [-1.6, Color.WHITE, 1.0]]:
			for i in 13:
				var a: float = i * TAU / 13 + b.hx
				_dot(fx, b.position + _dir(a) * r - Vector2(.7, 1) * z[2], (r * .25 + 2.2 * _rnd(i + int(b.hx))) * k + z[0], z[1])
	var boil := 1 - seg(e, 0, .35) if e >= 0 else 1.0
	# powder ahead of it
	if boil > 0:
		for z: Array in [[1.0, Color(.85, .93, 1, .32)], [.62, Color(1, 1, 1, .5)]]:
			for i in 24:
				var u := fposmod(t * 1.5 + _rnd(w.seed + i), 1.0)
				var v := (-1 + 2 * (i + .5) / 24) * 1.08
				_dot(fx, _p(F, (2 + 30 * u) * boil - 14 * v * v, v), (6 + 11 * _rnd(i + w.seed)) * lens(.15 + .85 * u) * z[0] * born * boil, z[1])
	# the lumps that boil in its front, and lie there when it stops
	if melt >= 1: return
	for z: Array in [[1.7, _edge(w, ink[4]), 0.0], [0.0, ink[2], 0.0], [-1.2, ink[1], .18], [-3.0, Color.WHITE, .3]]:
		for i in 34:
			var g := _rnd(w.seed + i * 3)
			var v := -1 + 2 * (i + .5) / 34
			var r: float = (3.5 + 9.5 * g * g) * born * (1 - melt) * (1 + .16 * sin(t * 11 + i) * boil)
			var x: float = -17 * v * v - 12 + 18 * _rnd(w.seed + i * 7) + 4 * sin(t * 9 + i * 1.9) * boil + (1 - boil) * 9 * _rnd(i)
			if r + z[0] > 0: _dot(fx, _p(F, x, v) - Vector2(.7, 1) * r * z[2], r + z[0], z[1])


# ---- sand: a dune that walks

static func _dune(fx: OrbFX, w: Dictionary, t: float) -> void:
	var d: Dictionary = WaveData.KINDS.sand
	var ink := I("sand", OrbitFX.SAND)
	var F := _f(w)
	var e := _off(w)
	var falls := seg(e, d.stays - .05, d.stays + .6) if e >= 0 else 0.0
	var k := eo(w.t / .45) * (1 - eo(falls * 1.25))
	var still := seg(e, 0, .25) if e >= 0 else 0.0
	var go: float = w.d * .9
	var rim := _edge(w, Color("#6b4a22"))
	var crest := func(v: float) -> float: return 5 * sin(v * 3.3 + w.seed) + 1.3 * sin(v * 9 + w.seed * 2) - 10 * v * v
	var tap := func(v: float) -> float: return pow(maxf(0, 1 - v * v), .55)
	var back := func(v: float) -> float: return crest.call(v) - d.back * tap.call(v) * k * (.9 + .1 * sin(v * 9 + w.seed))
	var face := func(v: float) -> float: return crest.call(v) + d.front * tap.call(v) * k * (.92 + .1 * sin(v * 13 + w.seed))
	# loose sand about its foot
	for i in 30:
		var a := i * TAU / 30
		var v := sin(a)
		var x: float = face.call(v * .97) if cos(a) > 0 else back.call(v * .97)
		var r := (5 + 7 * _rnd(w.seed + i)) * eo(w.t / .45)
		var out := 1 + .1 * eo(falls)
		_dot(fx, _p(F, x * out, v * 1.03 * out), r * (1 - eo(falls)), Color(Color("#c9a763"), .62))
	if k > .04:
		_across(fx, F, 30, func(v): return back.call(v) + 7, func(v): return face.call(v) + 9, Color(.08, .05, .02, .3))
		_across(fx, F, 34, back, face, rim, 1.7)
		_across(fx, F, 34, back, crest, ink[2])
		_across(fx, F, 34, func(v): return lerpf(back.call(v), crest.call(v), .16 + .05 * sin(v * 7)), crest, ink[1])
		_across(fx, F, 34, func(v): return lerpf(back.call(v), crest.call(v), .66 + .08 * sin(v * 9 + 2)), crest, Color("#f0d9a4"))
		_across(fx, F, 34, crest, face, Color("#8f6632"))
		_across(fx, F, 34, func(v): return lerpf(crest.call(v), face.call(v), .45 + .2 * sin(v * 8)), face, Color("#70502a"))
		# ripples, that creep up it while it walks
		for i in 8:
			var u := fposmod(i / 8.0 + go * .004, 1.0)
			var pts := range(19).map(func(j): return _p(F, lerpf(back.call(-.9 + .1 * j), crest.call(-.9 + .1 * j), u) + 2.6 * sin(j * 1.15 + i * 2 + w.seed), -.9 + .1 * j))
			fx.ribbon(pts, range(19).map(func(j): return (1.2 + .8 * _rnd(i * 20 + j)) * lens(.06 + .88 * j / 18.0) * minf(1, k * 1.5) * lens(.12 + .8 * u)), Color("#b98f4c") if i % 2 else ink[0])
		var top_ := range(25).map(func(j): return _p(F, crest.call(-.96 + .08 * j), -.96 + .08 * j))
		fx.ribbon(top_, range(25).map(func(j): return 3.0 * lens(.05 + .9 * j / 24.0) * k), Color("#5d4423"))
		fx.ribbon(top_.map(func(q): return q - F.f * 1.6), range(25).map(func(j): return 2.5 * lens(.05 + .9 * j / 24.0) * k), Color("#fff6da"))
		for i in 14:      # (grains that slip down its face)
			var u := fposmod(t * 1.7 + _rnd(i + w.seed), 1.0)
			var v := _rnd(i * 5 + floori(t * 1.7 + _rnd(i + w.seed))) * 1.8 - .9
			_dot(fx, _p(F, lerpf(crest.call(v), face.call(v), u), v), 1.5 * lens(u) * k * (1 - .6 * still), ink[0])
	if e < 0: for i in 22:
		var u := fposmod(t * 2.1 + _rnd(i * 3 + w.seed), 1.0)
		_dot(fx, _p(F, 20 + 34 * u, _rnd(i * 7 + w.seed) * 2.2 - 1.1), 1.8 * (1 - u), ink[1])
	if falls > 0: for i in 70:
		var p := _p(F, -d.back * .9 * _rnd(w.seed + i * 3) + d.front * _rnd(i), _rnd(w.seed + i * 5) * 1.9 - .95) + _dir(i * 2.4) * 15 * eo(falls)
		_dot(fx, p, (1.3 + 2.1 * _rnd(i)) * (1 - pow(falls, 2)) * minf(1, falls * 4), ink[i % 4])


# ---- steam: a bank of fog

static func _fog(fx: OrbFX, w: Dictionary, t: float) -> void:
	var e := seg(_off(w), 0, .6) if w.ended >= 0 else 0.0
	var k := Waves.open_(w)
	var way := _dir(w.a)
	var side := way.orthogonal()
	var A: float = WaveData.KINDS.steam.deep * Waves.big(w)
	var B: float = w.half
	var ink := I("mist", MIST)
	var C: Vector2 = w.s.p
	_dot(fx, C + Vector2(6, 9), B * k * 1.02 * (1 - e), Color(.25, .2, .16, .2))
	# wisps that trail behind
	for i in 11:
		var v := -1 + 2 * (i + .5) / 11
		var L := (36 + 34 * _rnd(i + w.seed)) * (.55 + .45 * clampf(w.s.v / 190, 0, 1)) * (1 - e)
		var from := C + side * v * B * .93 * k - way * A * sqrt(maxf(0, 1 - v * v)) * .7 * k
		var pts := range(9).map(func(j): return from - way * L * k * j / 8.0 + side * 6 * sin(j * .8 - t * 3 + i * 2) * j / 8.0)
		for z: Array in [[1.2, Color("#a98883")], [0.0, ink[2]], [-1.5, ink[1]]]: fx.ribbon(pts, range(9).map(func(j): return maxf(0, 6.5 * pow(1 - j / 8.0, .8) * k * (1 - e) + z[0] * (1 - j / 8.0))), z[1])
	var L := []
	for i in 52:
		var g := _rnd(w.seed + i * 3)
		var a := i * 2.39996 + .12 * sin(t * .7 + i)
		var u := sqrt((i + .5) / 52)
		var p := C + (way * cos(a) * A + side * sin(a) * B) * u * k * .88 + Vector2(sin(t * 1.1 + i * 2), cos(t * .9 + i * 1.7)) * 2.6
		if w.wall:      # (squeezed against what is before it)
			var x := (p - C).dot(way)
			if x > A * .62: p -= way * (x - A * .62) * .8
		var r := (11 + 8.5 * g + 1.3 * sin(t * 2 + i * 1.3)) * (.35 + .65 * k)
		if e > 0:
			p += (p - C) * .35 * eo(e) + _dir(i * 1.7) * 8 * e
			r *= 1 - seg(e, .15 + .35 * g, .55 + .45 * g)
		L.append([p, r])
	ShieldFX._puffs(fx, L, 1.0 if e <= 0 else 1 - .5 * e, _edge(w, Color("#a98883")))
	for i in 5:      # (slow folds in it)
		var v := -.7 + .35 * i
		var x0 := fposmod(t * .16 + _rnd(i), 1.0)
		var pts := range(9).map(func(j): return C + way * (-A * .6 + A * 1.2 * (x0 * .4 + j / 8.0 * .7)) * k + side * (v * B * .8 * k + 4 * sin(j * .9 + t + i)))
		fx.ribbon(pts, range(9).map(func(j): return 2.4 * lens(j / 8.0) * k * (1 - e) * lens(.1 + .8 * x0)), Color(ink[3], .55))
	# whoever is inside, only their shape
	for b: Enemy in Run.E:
		if b.hp <= 0 or b.trouble != "" or not Waves.inside(w, b.position, 4): continue
		for z: Array in [[3.0, Color("#d9bcb6")], [0.0, Color("#a98883")], [-4.0, Color("#8d6c68")]]:
			_dot(fx, b.position, b.r * .82 + z[0], z[1])
			for i in 5: _dot(fx, b.position + _dir(i * TAU / 5 + b.hx) * b.r * .72, b.r * .36 + z[0], z[1])


# ---- light: dawn

static func _front_of(v: float, h: float) -> float: return 6 - 25 * v * v * h / 77


static func _veil(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var F := _f(w)
	var a := eo(w.t / .25) * (1 - seg(_off(w), 0, .5))
	if a <= 0: return
	var far := func(v: float) -> float: return 92 * sqrt(maxf(0, 1 - pow(absf(v), 2.4)))
	var n := 24
	for z: Array in [[1.0, Color("#ffb060"), .30], [.66, Color("#ffd070"), .34], [.34, Color("#fff2c0"), .5]]:
		for i in n:
			var v0 := -1 + 2.0 * i / n
			var v1 := -1 + 2.0 * (i + 1) / n
			LateFX._fade(fx, _p(F, _front_of(v0, F.h), v0), _p(F, _front_of(v0, F.h) - far.call(v0) * z[0], v0 * (.86 + .14 * absf(v0))), _p(F, _front_of(v1, F.h) - far.call(v1) * z[0], v1 * (.86 + .14 * absf(v1))), _p(F, _front_of(v1, F.h), v1), Color(z[1], z[2] * a), Color(z[1], 0))


static func _dawn(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("dawn", DAWN)
	var F := _f(w)
	var a := eo(w.t / .25) * (1 - eo(_off(w) / .5) if w.ended >= 0 else 1.0)
	for b in w.s.healed:
		if not is_instance_valid(b): continue
		var z: float = (w.t - w.s.healed[b]) / .75
		if z < 1: for i in 6:
			var q := seg(z, i * .06, .6 + i * .07)
			if q > 0 and q < 1:
				var p: Vector2 = b.position + _dir(i * 1.05 + .3) * (17 + 15 * eo(q))
				LateFX._star(fx, p, 6.5 * lens(q) + 1.2, 0, ink[4])
				LateFX._star(fx, p, 6.5 * lens(q), 0, ink[1])
	if a <= .03: return
	for i in 15:      # (rays ahead of it)
		var v := -.92 + 1.84 * i / 14
		var L := (24 + 30 * _rnd(w.seed + i) + 8 * sin(t * 7 + i * 2)) * a
		var p := _p(F, _front_of(v, F.h), v)
		var u: Vector2 = F.f.rotated(v * .3)
		LateFX._fade(fx, p - F.s * 3.4, p - F.s * 1.2 + u * L, p + F.s * 1.2 + u * L, p + F.s * 3.4, Color(1, .95, .7, .5 * a), Color(1, .9, .55, 0))
	var thin := func(v: float) -> float: return pow(maxf(0, 1 - v * v), .6) * a
	var f := func(v: float) -> float: return _front_of(v, F.h)
	_across(fx, F, 30, func(v): return f.call(v) - 15 * thin.call(v), f, _edge(w, ink[4]), 1.4 * a)
	_across(fx, F, 30, func(v): return f.call(v) - 15 * thin.call(v), f, ink[3])
	_across(fx, F, 30, func(v): return f.call(v) - (12 + 1.5 * sin(v * 14 + t * 6)) * thin.call(v), f, ink[2])
	_across(fx, F, 30, func(v): return f.call(v) - (8 + 1.5 * sin(v * 9 - t * 8)) * thin.call(v), f, Color("#ffffff"))
	for i in 20:
		var c := t * 1.1 + _rnd(w.seed + i * 3)
		var u := fposmod(c, 1.0)
		var v := _rnd(i * 7 + floori(c)) * 1.8 - .9
		var p := _p(F, f.call(v) - 12 - 52 * u, v)
		var r := 3.0 * lens(u) * a * (.6 + .6 * _rnd(i))
		if r < .5: continue
		for z: Array in [[1.1, ink[3]], [0.0, ink[0]]]: fx._plain([p + Vector2(0, -r - z[0]), p + Vector2((r + z[0]) * .6, 0), p + Vector2(0, r + z[0]), p - Vector2((r + z[0]) * .6, 0)], z[1])


# ---- darkness: nightmares

static func _night(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("night", NIGHT)
	var e := _off(w)
	var F := _f(w)
	var k := eo(w.t / .35)
	var out := seg(e, .05, .7) if e >= 0 else 0.0
	var long := minf(64.0 * k, maxf(14, w.d - 6))
	# what is left of it: tongues that thin out
	if out < .55:
		# (it opens in gaps, each at its moment)
		var left := func(v: float) -> float: return clampf((1 - out / .55) * 2.0 - 1.0 + 1.1 * _rnd(w.seed + int((v + 1) * 5.5)) * lens(fposmod((v + 1) * 5.5, 1.0)), 0, 1) if out > 0 else 1.0
		var s := 1 - out / .55
		var back := func(v: float, m: float) -> float: return -(long * (.55 + .2 * sin(v * 7 + t * 2)) + 30 * k * _teeth(v * 5.5 + .3 * sin(t * 1.4 + v * 6) + 9, w.seed)) * m * pow(maxf(0, 1 - pow(absf(v), 3.4)), .5) * left.call(v)
		var front := func(v: float, m: float) -> float: return -9 * v * v * left.call(v) + (4 + 15 * _teeth(v * 4.4 + .35 * sin(t * 1.9) + 20, w.seed + 3)) * m * k * sqrt(maxf(0, 1 - v * v)) * left.call(v)
		_across(fx, F, 44, func(v): return back.call(v, 1.16), func(v): return front.call(v, 1.5), Color(ink[2], .3))
		for z: Array in [[1.0, 1.0, _edge(w, ink[0]), 1.8], [1.0, 1.0, ink[4], 0.0], [.92, .8, ink[3], 0.0], [.84, .6, ink[2], 0.0], [.72, .4, ink[1], 0.0]]:
			_across(fx, F, 44, func(v): return back.call(v, z[0]), func(v): return front.call(v, z[1]), z[2], z[3])
		for i in 12:      # (it stirs inside)
			var c := t * .8 + _rnd(w.seed + i * 3)
			var u := fposmod(c, 1.0)
			var v := (_rnd(i * 5 + floori(c)) * 2 - 1) * .8
			var x0 := lerpf(-long * .2, -long * .9, u)
			fx.ribbon(range(9).map(func(j): return _p(F, x0 + j * 2.9, v + .05 * sin(j * .7 + i + t * 2))), range(9).map(func(j): return 1.9 * lens(j / 8.0) * lens(u) * s), ink[3] if i % 3 else ink[5])
	for i in 13 if w.d > 50 else 0:
		var u := fposmod(t * .9 + _rnd(i * 3), 1.0) if e < 0 else out
		var v := _rnd(w.seed + i * 5) * 2 - 1
		var x := -long - 8 - 40 * u if e < 0 else -long * _rnd(i) * (1 - .4 * u) + 10
		var L := 30 + 26 * (out if e >= 0 else 0.0)
		fx.ribbon(range(9).map(func(j): return _p(F, x - L * (j / 8.0 - .5), v + .07 * sin(j * .9 + i + t * 3))), range(9).map(func(j): return (4.6 if e >= 0 else 3.0) * lens(j / 8.0) * (lens(.1 + .85 * u) if e < 0 else minf(1, out * 5) * (1 - out))), Color(ink[2 if i % 3 else 3], .75))


## A head and two arms that come out of the night as far as the chest, seen from above: 0 reaches with both, 1 the big one, 2 is only a hand, 3 comes low, dragging itself.
const MARES := [[-.84, .95, 0], [-.24, 1.25, 1], [.33, 1.05, 2], [.83, 1.0, 3]]

static func _mares(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := I("night", NIGHT)
	var F := _f(w)
	var e := _off(w)
	var rim := _edge(w, ink[0])
	for m in MARES.size():
		var q: Array = MARES[m]
		var up := eo((w.t - .12 - .07 * m) / .38) * (1 - eo((e + .04 - .03 * m) / .26) if e >= 0 else 1.0)
		if up < .08: continue
		var k: float = SQ * q[1] * (F.h / (1.6 * SQ)) * (.35 + .65 * up)
		var sway := .07 * sin(t * 3 + m * 2)
		var o := _p(F, -11 - 9 * q[0] * q[0] - 14 * (1 - up), q[0] * .95)
		var at := func(x: float, y: float) -> Vector2: return o + F.f * x * k + F.s * y * k
		var limbs := []      # ([points, widths])
		if q[2] == 2:
			var z := .06 * sin(t * 4)
			limbs.append([[at.call(-.3, -z), at.call(.0, z * .5), at.call(.2, z)], [.10, .085, .12]])
			limbs.append([[at.call(.1, z), at.call(.24, z), at.call(.33, z)], [.13, .16, .12]])
			for i in 4:
				var n: float = [-.14, -.047, .047, .14][i]
				limbs.append([[at.call(.3, z + n), at.call(.47 + [0, .05, .04, -.01][i], z + n * 1.4), at.call(.62 + [0, .06, .05, -.02][i] + .03 * sin(t * 6 + i), z + n * 1.55)], [.045, .038, .006]])
			limbs.append([[at.call(.2, z + .1), at.call(.3, z + .24), at.call(.43, z + .27)], [.05, .042, .006]])
		else:
			var lens_: Array = {0: [1.04, .94], 1: [1.22, 1.1], 3: [.86, .98]}[q[2]]
			limbs.append([[at.call(-.42, 0), at.call(-.2, 0), at.call(.02, 0)], [.12, .2, .14]])
			limbs.append([[at.call(-.03, -.27), at.call(-.03, 0), at.call(-.03, .27)], [.07, .125, .07]])
			for i in 2:
				var s := -1.0 if i == 0 else 1.0
				var L: float = lens_[i]
				var z := sin(t * 5 + m + s * 1.3)
				var el := Vector2(.28 * L + .06 * z, s * (.33 + .03 * z))
				var h := Vector2(.62 * L + .13 * z, s * (.29 - .04 * z))
				limbs.append([[at.call(-.02, s * .22), at.call(el.x, el.y), at.call(h.x, h.y)], [.085, .058, .055]])
				limbs.append([[at.call(h.x - .02, h.y), at.call(h.x + .04, h.y), at.call(h.x + .09, h.y)], [.05, .078, .05]])
				for j in 4:
					var n := j - 1.5
					limbs.append([[at.call(h.x + .06, h.y + n * .034), at.call(h.x + .15, h.y + n * .055), at.call(h.x + .24 - .02 * absf(n), h.y + n * .07)], [.024, .02, .003]])
				limbs.append([[at.call(h.x, h.y - s * .05), at.call(h.x + .07, h.y - s * .11), at.call(h.x + .13, h.y - s * .12)], [.024, .018, .003]])
		var hd: Vector2 = at.call(.27 + (.06 if q[2] == 3 else 0.0), sway)
		for z: Array in [[1.9, rim], [0.0, ink[3]], [-.3, ink[2]]]:
			if z[0] >= 0: for l in limbs: for i in 2: _dot(fx, l[0][i], l[1][i] * k + z[0], z[1])      # (round at the joints)
			for l in limbs: fx.ribbon(l[0] if z[0] >= 0 else l[0].map(func(p): return p + Vector2(.7, 1.0)), l[1].map(func(x): return x * k * (1.0 if z[0] >= 0 else .72) + maxf(0, z[0])), z[1])
			if q[2] != 2: OrbitFX._oval(fx, hd + (Vector2(.7, 1) if z[0] < 0 else Vector2.ZERO), F.f.angle() + sway, .16 * k * (1.0 if z[0] >= 0 else .8) + maxf(0, z[0]), .125 * k * (1.0 if z[0] >= 0 else .8) + maxf(0, z[0]), z[1])
		for l in limbs.slice(0, 2): fx.ribbon(l[0].map(func(p): return p - Vector2(.8, 1.1)), l[1].map(func(x): return x * k * .3), ink[4])
		if q[2] == 2: continue
		_dot(fx, hd - Vector2(1, 1.4), .05 * k, ink[4])
		if q[2] == 1: for s: float in [-1, 1]:      # (horns)
			var h := [at.call(.2, sway + s * .09), at.call(.12, sway + s * .24), at.call(.27, sway + s * .3), at.call(.42, sway + s * .25)]
			fx.ribbon(h, [.05 * k + 1.3, .042 * k + 1.3, .028 * k + 1.1, .6], ink[0])
			fx.ribbon(h, [.045 * k, .035 * k, .02 * k, 0.0], Color("#d9c8f2"))
		for s: float in [-1, 1]:
			var y: Vector2 = at.call(.345 + (.06 if q[2] == 3 else 0.0), sway + s * .055)
			OrbitFX._oval(fx, y, F.f.angle() + s * .5, .05 * k, .026 * k, Color("#f6ecff"))


## Drops thrown back by those who run.
static func _sweat(fx: OrbFX, t: float) -> void:
	for e: Enemy in Run.E:
		if not e.has_meta("scared"): continue
		var back := e.position.direction_to(Run.P.position)
		for j in 4:
			var u := fposmod(t * 2.4 + j / 4.0 + e.hx, 1.0)
			var p := e.position + back.rotated(.6 if j % 2 else -.6) * (e.r + 3 + 17 * u)
			var r := 3.0 * (1 - u)
			for z: Array in [[1.2, Color("#2a1746")], [0.0, Color("#e3d4ff") if j % 2 else Color("#b78bff")]]: OrbitFX._oval(fx, p, back.angle(), (r + z[0]) * 1.4 if r > .6 else 0.0, (r + z[0]) * .8, z[1])

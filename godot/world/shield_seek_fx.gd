class_name ShieldSeekFX
## The shield with the Seeking rune as it is seen (v0.195, after the owner's own drawings): how each one turns to the other side (view), and what runs from it to whoever
## threw something (b.far, ShieldSeeker). ground: under the creatures; top: over them. What it shares with the plain shield is painted by ShieldFX.

const SQ := 48.0

static func I(n: String, from: Array) -> Array: return ShieldFX.I(n, from)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0.0, 1.0, x)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func _edge(w: Dictionary) -> Color: return ShieldFX._edge(w)


# ---------- on its way round

## The shield as it is seen now: where it looks and how wide it is while it turns. What flows stretches one way and then gathers; the mesh leaps; the plates shut and open.
static func view(w: Dictionary) -> Dictionary:
	if w.has("twin"):
		if not w.twin.has("turn") or ShieldSeeker.turned(w.twin) >= 1: return w
		var v := w.duplicate()
		v.ang = view(w.twin).ang + PI
		return v
	if not w.has("turn"): return w
	var q := ShieldSeeker.turned(w)
	if q >= 1: return w
	var d: float = w.turn.d
	var from: float = w.ang - d
	var v := w.duplicate()
	v.turning = q
	match w.el:
		"fire", "water", "wind", "plant", "sand", "steam":
			var a := eio(seg(q, 0, .72))
			var b := eio(seg(q, .28, 1))
			v.ang = from + d * (a + b) / 2
			v.half = w.half + absf(d) * (a - b) / 2
		"lightning": v.ang = from + d * [0.0, .36, .7, 1.0][mini(3, int(q * 4))]
		"steel":
			v.ang = from + d * eio(q)
			v.half = w.half * (1 - .8 * pow(sin(q * PI), .6))
		"earth": v.ang = from + d * eio(seg(q, .1, .92))
		_: v.ang = from + d * eio(q)
	return v


## Earth goes half under while it ploughs round.
static func sunk(w: Dictionary) -> float:
	if not w.has("turning"): return 1.0
	return 1 - .55 * eio(seg(w.turning, 0, .22)) * (1 - eo(seg(w.turning, .8, 1)))


static func _turn_ground(fx: OrbFX, w: Dictionary) -> void:
	if not w.has("turn") or not w.el in ["earth", "frost"]: return
	var T: Dictionary = w.turn
	var q := ShieldSeeker.turned(w)
	var al := 1 - seg(w.T - T.at - T.secs, .35, .9)
	if q < .05 or al <= 0: return
	var from: float = T.to - T.d
	var go := eio(seg(q, .1, .92)) if w.el == "earth" else eio(q)
	var n := maxi(4, int(34 * go * absf(T.d) / PI) + 3)
	if w.el == "frost":
		for j in 4:
			var r := (.72 + .1 * j) * SQ
			var pts := []
			for i in n + 1: pts.append(T.c + _dir(from + T.d * go * i / n + .05 * j) * (r + sin(i * .7 + j)))
			fx.ribbon(pts, range(n + 1).map(func(i): return (1.7 if j % 2 else 1.0) * minf(1, i * .4) * al), Color(ShieldFX.ICE[1 if j % 2 else 2], .9 * al))
		return
	var K := []
	for i in n + 1:
		var u := go * i / n
		K.append(T.c + _dir(from + T.d * u) * (.92 + .03 * sin(u * 19) + .02 * sin(u * 43)) * SQ)
	for z: Array in [[14.0, Color("#7a5a36"), 27.0], [8.0, Color("#4a3322"), 35.0], [3.4, Color("#2a1a10"), 51.0]]:
		fx.ribbon(K, range(n + 1).map(func(i): return z[0] * .5 * minf(1, i * .3 + .2) * (1 + .16 * sin(go * i / n * z[2]))), Color(z[1], al))
	var m := int(absf(T.d) * 11)
	for i in m:
		var u := (i + _rnd(i)) / m
		if u > go: continue
		_stone(fx, T.c + _dir(from + T.d * u) * (.92 + (1 if i % 2 else -1) * (.17 + .1 * _rnd(i + 4))) * SQ, (2.4 + 3.6 * _rnd(i * 2 + 1)) * eo(seg(go, u, u + .1)) * al, i, false)


static func _stone(fx: OrbFX, p: Vector2, r: float, s: int, dark: bool, long := 1.0, a := 0.0) -> void:
	if r < .5: return
	var ink := I("tomb", ShieldFX.TOMB) if dark else I("slab", ShieldFX.SLAB)
	var way := _dir(a)
	for z: Array in [[1.0, 1.3, Color(ShieldFX.OUT.earth), 0.0], [1.0, 0.0, ink[2], 0.0], [.74, 0.0, ink[int(_rnd(s) + .5)], .18]]:
		var pts := PackedVector2Array()
		for i in 6:
			var q := _dir(i * TAU / 6 + _rnd(s + i * 3) * .7) * r * (.75 + .45 * _rnd(s * 5 + i))
			q = way * q.x * long + way.orthogonal() * q.y
			pts.append(p + q * z[0] + q.normalized() * z[1] - Vector2(.4, 1.0) * r * z[3])
		ChannelFX._poly(fx, pts, z[2])


static func _turn_top(fx: OrbFX, w: Dictionary) -> void:
	if not w.has("turning"): return
	var q: float = w.turning
	var f := int(Run.time * 24)
	var from: float = w.turn.to - w.turn.d
	match w.el:
		"lightning":
			var n := mini(3, int(q * 4))
			if n == 0: return
			var a: float = from + w.turn.d * [0.0, .36, .7, 1.0][n - 1]
			var ink := I("bolt", ShieldFX.BOLT)
			fx.bolt(ShieldFX.sp(a, .86), ShieldFX.sp(w.ang - signf(w.turn.d) * .75, .86), 2.6, f * 3, [ink[0], ink[1]], _edge(w), false)
			for i in 6:
				var p := ShieldFX.sp(a + (_rnd(i + f) - .5) * 1.4, .7 + .3 * _rnd(i * 3 + f))
				var v := _dir(_rnd(i + f * 3) * TAU) * 4.5
				fx.bolt(p - v, p + v, 1.2, f + i, [ink[0], ink[1]], _edge(w))
		"steel":
			var L := .95 * sin(q * PI)
			var s := -signf(w.turn.d)
			var pts := range(15).map(func(i): return ShieldFX.sp(w.ang + s * (.12 + L * i / 14.0), .82))
			for z: Array in [[3.2, Color(ShieldFX.IRON[1], .7)], [1.5, Color(1, 1, 1, .8)]]: fx.ribbon(pts, range(15).map(func(i): return z[0] * pow(1 - i / 14.0, 1.2)), z[1])
		"earth":
			var k := sin(clampf(.08 + q * .84, 0, 1) * PI)
			for i in 11: _stone(fx, ShieldFX.sp(w.ang + signf(w.turn.d) * (.72 + .42 * _rnd(i * 3) * k), .72 + .5 * _rnd(i + 5)), (2.6 + 4 * _rnd(i + 2)) * k, i, false, 1.0, i * 1.9 + f * .4)


# ---------- what goes to them

## The way between two shares of it, as points.
static func cut(F: Dictionary, a: float, b: float, n := 20) -> Array: return range(n + 1).map(func(i): return ShieldSeeker.at(F, F.len * lerpf(a, b, i / float(n))))


static func ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	_turn_ground(fx, w)
	for b in w.hits:
		if not b.has("far"): continue
		var F: Dictionary = b.far
		match w.el:
			"water": _wet(fx, w, b, F)
			"earth": _crack(fx, w, b, F, t)
			"plant": _stems(fx, w, b, F, t)
			"frost": _rows(fx, w, b, F)
			"dark": _stain(fx, w, b, F, t)


static func top(fx: OrbFX, w: Dictionary, t: float) -> void:
	_turn_top(fx, w)
	for b in w.hits:
		if not b.has("far"): continue
		var F: Dictionary = b.far
		match w.el:
			"fire": _fire(fx, w, b, F, t)
			"water": _jet(fx, w, b, F, t)
			"earth": _second(fx, w, b, F)
			"wind": _gusts(fx, w, b, F, t)
			"steel": _streak(fx, w, b, F)
			"plant": _cage(fx, w, b, F, t)
			"steam": _wisps(fx, w, b, F, t)
			"light": _five(fx, w, b, F, t)
			"dark": _claws(fx, w, b, F, t)


## What they threw, carried along: it is drawn as the rest of them are.
static func shot(fx: OrbFX, w: Dictionary, b: Dictionary, t: float) -> void:
	if not b.has("far") or not w.el in ["water", "wind", "steel"]: return
	var F: Dictionary = b.far
	var ci := fx.get_parent()
	if b.e < F.t0 and w.el == "water":      # (it swims in the wave, and turns round)
		var q := eio(b.e / F.t0)
		var a: float = b.a - .45 * sin(q * PI)
		Effects.orb(ci, ShieldFX.sp(a, .83), b.shot.r * .8, b.shot.el, 0, t, "orb", _dir(b.a + PI + PI * q), 0.0)
	elif b.e >= F.t0 and b.e < F.t1:
		var s: float = F.len * ShieldSeeker.gone(w, b)
		Effects.orb(ci, ShieldSeeker.at(F, s), b.shot.r, b.shot.el, 0, t, "orb", ShieldSeeker.dir(F, s), 20.0)


# ---- fire: it runs back along the way the shot came, and bursts on him

static func _tongue(p: Vector2, a: float, L: float, wide: float, wave: float) -> Array:
	var pts := []
	var ws := []
	for m in 6:
		var u := m / 5.0
		pts.append(p + _dir(a + .5 * u * wave) * L * u)
		ws.append(wide * pow(1 - u, .7) * (1 + .4 * sin(minf(1, u * 2) * PI)))
	return [pts, ws]


static func _fire(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var e: float = b.e
	var hot: bool = b.pf and e < F.t1 + .3
	var ink := I("whitehot", ShieldFX.WHITE_HOT) if hot else I("flame", ShieldFX.FLAME)
	var run := ShieldSeeker.gone(w, b)
	var big := 1.3 if b.pf else 1.0
	var L := []      # ([points, widths], how much of each colour goes in)
	var u0 := pow(seg(e, .2, F.t1 + .3), 1.25)
	if run > 0 and run - u0 > .02:
		var pts := cut(F, u0, run, 24)
		for i in 25: pts[i] += (pts[mini(24, i + 1)] - pts[maxi(0, i - 1)]).normalized().orthogonal() * 3.4 * sin(i * .62 - t * 22) * sin(i / 24.0 * PI)
		L.append([pts, range(25).map(func(i): return 8.4 * big * pow(i / 24.0, .55) * (1 + .22 * sin(i * .62 - t * 26)) * minf(1, (1 - i / 24.0) * 9 + .35)), 1.0])
	var n := int(18 * big * maxf(.5, F.len / 220))
	for i in n:
		var u := (i + .5) / n
		var z: float = e - F.t0 - pow(u, .8) * (F.t1 - F.t0)
		if z < 0 or z > .34: continue
		var k := sin((.12 + z / .34 * .88) * PI)
		var s: float = F.len * u
		var g := _tongue(ShieldSeeker.at(F, s), ShieldSeeker.dir(F, s).angle() + PI + (1 if i % 2 else -1) * (.3 + .5 * _rnd(i * 3 + 1)), 22 * big * (.45 + .9 * _rnd(i + 4)) * k, 5.4 * big * k, sin(t * 12 + i))
		g.append(.0)
		L.append(g)
	if run > 0 and e < F.t1:
		var p := ShieldSeeker.at(F, F.len * run)
		var a := ShieldSeeker.dir(F, F.len * run).angle()
		for i in 5:
			var g := _tongue(p - _dir(a) * 8, a + (i - 2) * .42 + .2 * sin(t * 23 + i * 2), 25 * big * (1 - .16 * absf(i - 2)) * (.85 + .3 * _rnd(i + int(t * 18))), 6.6 * big, sin(t * 20 + i * 1.7))
			g.append(0.0)
			L.append(g)
	for z: Array in [[1.0, 1.7, Color(ShieldFX.OUT.fire)], [1.0, 0.0, ink[3]], [.72, 0.0, ink[2]], [.45, 0.0, ink[1]], [.2, 0.0, ink[0]]]:
		for g in L: fx.ribbon(g[0].slice(0, 6 if g[2] > 0 or z[0] > .7 else 4) if g[2] == 0 else g[0], g[1].slice(0, 6 if z[0] > .7 else 4).map(func(x): return x * z[0] + (z[1] if x > 0 else 0.0)) if g[2] == 0 else g[1].map(func(x): return x * z[0] + z[1]), z[2])
	if e < F.t1: return
	var v := ShieldSeeker.dir(F, F.len)
	ShieldFX._blow(fx, w, {"e": e - F.t1 + .05, "pf": b.pf, "a": v.angle(), "from": F.q - v * 12, "long": ShieldData.SEEK.burst.long[1 if b.pf else 0], "seed": b.seed, "by": null, "last": F.q, "near": false, "only": false}, t)
	var on = F.e if is_instance_valid(F.e) and F.e.hp > 0 else null
	if on == null or e > F.t1 + 1: return
	for i in 6:      # (and for a moment he goes on burning)
		var f := fposmod(e * 1.9 + _rnd(i), 1.0)
		var p: Vector2 = on.position + _dir(i * TAU / 6 + t) * on.r * .8 - Vector2(0, f * 8)
		var k := (1 - f) * (1 - seg(e, F.t1 + .6, F.t1 + 1))
		for z: Array in [[5.0, 1.4, Color(ShieldFX.OUT.fire)], [5.0, 0.0, I("flame", ShieldFX.FLAME)[2]], [2.8, 0.0, I("flame", ShieldFX.FLAME)[1]]]: ChannelFX._drop(fx, p, Vector2.UP, (z[0] * 2.4 + z[1] * 2) * k, (z[0] * .7 + z[1]) * k, Color(0, 0, 0, 0), z[2])


# ---- water: a jet that carries his shot back to him

static func _wet(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary) -> void:
	var E: float = b.e - F.t1
	if b.e < F.t0 or E > .5: return
	var u := maxf(.02, ShieldSeeker.gone(w, b) - .06)
	var pts := cut(F, 0, u, 26)
	fx.ribbon(pts, range(27).map(func(i): return 3.0 * (1.4 if b.pf else 1.0) * minf(1, i * .25 + .2) * (1 + .35 * sin(i * 1.5) + .3 * sin(i * 2.6 + 1))), Color(.12, .29, .39, .3 * (1 - seg(E, .1, .5))))


static func _jet(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var e: float = b.e
	var E: float = e - F.t1
	var ink := I("wave", ShieldFX.WAVE)
	var big := 1.4 if b.pf else 1.0
	if e >= F.t0 and E < .12:
		var v := ShieldSeeker.gone(w, b)
		var z := 1 - seg(E, 0, .12)
		var tail := maxf(0, v - .34)
		if v - tail < .015: return
		var pts := cut(F, tail, v, 20)
		for i in 21: pts[i] += (pts[mini(20, i + 1)] - pts[maxi(0, i - 1)]).normalized().orthogonal() * 2.2 * sin(i * .9 - t * 34) * (1 - i / 20.0)
		var wide := func(k: float, more: float) -> Array: return range(21).map(func(i): return 7.4 * big * k * z * pow(i / 20.0, .8) * sqrt(minf(1, (1 - i / 20.0) * 7 + .05)) + more * z)
		fx.ribbon(pts, wide.call(1.0, 1.8), _edge(w))
		for q: Array in [[1.0, ink[3]], [.78, ink[2]], [.42, Color.WHITE if b.pf else ink[1]]]: fx.ribbon(pts, wide.call(q[0], 0.0), q[1])
		var p: Vector2 = pts[-1]
		var a: float = (pts[-1] - pts[-3]).angle()
		for s in [-1, 1]:      # (its white head, open to both sides)
			var fin := []
			for m in 6: fin.append(p + _dir(a) * 3 + _dir(a + PI - s * (.5 + .08 * m)) * 14 * big * m / 5.0)
			fx.ribbon(fin, range(6).map(func(m): return (2.6 * big + 1.4) * z * (1 - m / 5.0)), _edge(w))
			fx.ribbon(fin, range(6).map(func(m): return 2.6 * big * z * (1 - m / 5.0)), ink[0])
		for i in 7: _dot(fx, pts[maxi(0, 19 - i * 3)] + Vector2(sin(i * 2.3 + t * 9), cos(i * 3.1 + t * 9)) * 6.2 * big, 1.5 * z, ink[i % 2])
	elif E >= .0 and E < .5:
		var q := E / .5
		var at: Vector2 = F.q - ShieldSeeker.dir(F, F.len) * 9
		var a0 := ShieldSeeker.dir(F, F.len).angle()
		for pass_ in 2:
			for i in (20 if b.pf else 13):
				var a := a0 + (_rnd(b.seed + i) - .5) * 4.6
				var r := (45.0 if b.pf else 31.0) * eo(q) * (.45 + .6 * _rnd(i + 1))
				var p := at + _dir(a) * r
				var k := (1 - q * q) * (.7 + .6 * _rnd(i + 3))
				if i % 3: _dot(fx, p, 3.2 * k + (1.3 * (1 - q) if pass_ == 0 else 0.0), _edge(w) if pass_ == 0 else ink[i % 3])
				else: fx.ribbon([p, p - _dir(a) * 6 * (1 - q), p - _dir(a) * 12 * (1 - q)], [2.9 * k + (1.2 if pass_ == 0 else 0.0), 1.6 * k, 0.0], _edge(w) if pass_ == 0 else ink[1])


# ---- earth: a crack that runs to him, and another slab that falls on him

static func _crack(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var E: float = b.e - F.t0
	var al := 1 - seg(b.e - F.t1, .7, 1.3)
	if E < 0 or al <= 0: return
	var run := maxf(.03, ShieldSeeker.gone(w, b))
	var n := 16
	var K := []
	for i in n + 1:      # (it wanders)
		var u := float(i) / n
		var s: float = F.len * u
		K.append(ShieldSeeker.at(F, s) + ShieldSeeker.dir(F, s).orthogonal() * ((_rnd(b.seed + i * 5) - .5) * 13 + 7 * sin(u * 5.2 + b.seed)) * sin((u * .9 + .05) * PI))
	var m := clampi(int(ceilf(run * n)), 1, n)
	var pts := K.slice(0, m + 1)
	pts[-1] = K[m - 1].lerp(K[m], run * n - (m - 1))
	var inks: Array = [[5.4, Color("#1c110a")], [3.9, Color("#8a4a10")], [2.5, Color("#ffb52e")], [.95, Color("#fff6d0")]] if b.pf else [[4.6, Color("#1c110a")], [1.6, Color("#4a3322")]]
	for z in inks:
		for g: Array in [[3, 1, 20.0], [6, -1, 24.0], [9, 1, 17.0], [12, -1, 21.0]]:
			if g[0] >= m: continue
			var p: Vector2 = K[g[0]]
			var a: float = (K[g[0] + 1] - p).angle() + g[1] * .75
			var L: float = g[2] * eo(seg(run, g[0] / 16.0, g[0] / 16.0 + .25))
			fx.ribbon([p, p + _dir(a) * L * .5, p + _dir(a + g[1] * .45) * L], [z[0] * .6, z[0] * .32, 0.0], Color(z[1], al))
		fx.ribbon(pts, range(pts.size()).map(func(i): return z[0] * (1 - .3 * i / n) * (.75 + .35 * _rnd(b.seed + i)) * minf(1, (pts.size() - 1 - i) * .5 + .25)), Color(z[1], al))
	for i in 11:      # (and tips up the ground on both sides)
		var u := .04 + .92 * (i + .4 * _rnd(i)) / 11
		if u > run: continue
		var k := eo(seg(run, u, u + .12)) * al
		var s: float = F.len * u
		var r := 5.2 + 6 * _rnd(b.seed + i * 2)
		_stone(fx, K[clampi(roundi(u * n), 0, n)] + ShieldSeeker.dir(F, s).orthogonal() * (1 if _rnd(b.seed + i * 7) > .5 else -1) * (4.5 + r * .8), r * k, b.seed + i, b.pf, 1.35, ShieldSeeker.dir(F, s).angle())
	if run < 1: for i in 7: _stone(fx, pts[-1] + _dir(t * 9 + i * 2.4) * (5 + 8 * _rnd(i + int(t * 20))), 3.2, i, b.pf)


static func _second(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary) -> void:
	var e: float = b.e - F.t1
	if e < 0: return
	var i := 1 if b.pf else 0
	var S: Dictionary = ShieldData.SEEK.slab
	var v := ShieldSeeker.dir(F, F.len)
	var foot: Vector2 = F.q + v * S.behind
	var falls: float = ShieldData.KINDS.earth.falls[i]
	var f := {"p": foot, "a": (-v).angle(), "pf": b.pf, "on": e > .42, "long": S.long[i], "from": 0.0, "half": S.half[i], "e": lerpf(.1, falls, seg(e, .2, .42)) if e < .42 else falls + e - .42}
	if e < .24:
		var was := ShieldFX._at
		ShieldFX._at = foot + v * (.88 * SQ - 6)
		var q := {"el": "earth", "ang": f.a, "half": .95 * S.half[i] / (.84 * SQ), "T": e, "seed": b.seed, "mods": w.mods, "hits": []}
		if b.pf: q.dark = true
		ShieldFX._slab(fx, q, eo(e / .14))
		ShieldFX._at = was
	else: ShieldFX._slab_down(fx, {"el": "earth", "fell": f, "mods": w.mods}, false)


# ---- wind: round you and back at him

static func _gusts(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var ink := I("air", ShieldFX.AIR)
	var soft := Color(ShieldFX.OUT.wind, .55)
	var E: float = b.e - F.t1
	if E < .28:
		var s: float = F.len * ShieldSeeker.gone(w, b)
		var z := 1 - seg(E, 0, .28)
		for j in 4:
			var L: float = minf(s, ([3.2, 2.3, 2.7, 1.8] if b.pf else [2.0, 1.4, 1.7, 1.1])[j] * SQ)
			if L < 7: continue
			var pts := []
			for i in 25:
				var x := s - L * (1 - i / 24.0)
				pts.append(ShieldSeeker.at(F, x) + ShieldSeeker.dir(F, x).orthogonal() * (j - 1.5) * (4.6 if b.pf else 3.4) * (1 - i / 48.0))
			var ws := range(25).map(func(i): return (2.4 if b.pf else 1.8) * pow(i / 24.0, .8) * minf(1, (24 - i) * .3 + .1) * z)
			fx.ribbon(pts, ws.map(func(x): return x * 1.6), soft)
			fx.ribbon(pts, ws, Color(ShieldFX.GOLD[1]) if b.pf and j == 1 else Color(ShieldFX.GOLD[0]) if b.pf and j == 3 else ink[j % 2])
		for i in 4:
			var x := s - (17 + 19 * i)
			if x > 0: ChannelFX._flake(fx, ShieldSeeker.at(F, x) + Vector2(sin(t * 9 + i * 2), cos(t * 8 + i)) * 7, _dir(t * 8 + i), 4.4 * z, 1.9 * z, Color("#7f9a4e") if i % 2 else Color("#b98a4a"))
	if E < 0 or E > .45: return
	var v := ShieldSeeker.dir(F, F.len)
	if E < .15: LateFX._star(fx, F.q - v * 9, (17.0 if b.pf else 13.0) * (1 - E * 4), v.angle(), Color.WHITE)
	var n := 13 if b.pf else 7
	for i in n:
		var a := v.angle() + (0.0 if b.pf else PI) + ((i + .5) / n - .5) * 3.6
		var r := (12 + 42 * eo(E / .4) * (.5 + .5 * _rnd(i + 3))) * (1.0 if b.pf else .55)
		var ws := [2.5 * (1 - seg(E, .1, .45)), 1.4 * (1 - seg(E, .1, .45)), 0.0]
		var pts := range(3).map(func(m): return F.q + _dir(a + m * .18) * (r - 6 * m))
		fx.ribbon(pts, ws.map(func(x): return x * 1.6), soft)
		fx.ribbon(pts, ws, Color(ShieldFX.GOLD[1]) if b.pf and i % 4 == 1 else ink[i % 2])


# ---- steel: straight back, faster than it came

static func _streak(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary) -> void:
	var E: float = b.e - F.t1
	if b.e > F.t0 and E < .1:
		var s: float = F.len * ShieldSeeker.gone(w, b)
		var L := minf(s, (2.6 if b.pf else 1.9) * SQ)
		if L > 8:
			var z := (1 - seg(E, 0, .1)) * (1.4 if b.pf else 1.0)
			for q: Array in [[4.0, Color("#7a4a10"), 0.0, 1.0], [2.6, Color(ShieldFX.GOLD[1]), 0.0, 1.0], [1.1, Color.WHITE, 0.0, 1.0], [1.0, Color.WHITE, 5.0, .7], [1.0, Color(ShieldFX.GOLD[0]), -5.0, .7]]:
				var pts := range(12).map(func(i): return ShieldSeeker.at(F, s - L * q[3] * (1 - i / 11.0)) + ShieldSeeker.dir(F, s).orthogonal() * q[2])
				fx.ribbon(pts, range(12).map(func(i): return q[0] * i / 11.0 * z), q[1])
	if E < 0 or E > .4: return
	var v := ShieldSeeker.dir(F, F.len)
	fx.bits(F.q - v * 9, E / .4, 12, 36, 3.4, [Color.WHITE, Color("#ffe9a8"), Color("#f1bf4b")], {"ang": (-v).angle(), "seed": b.seed}, 2.0, 2.2)
	if E < .14: LateFX._star(fx, F.q - v * 9, 14 * (1 - E * 4), v.angle(), Color.WHITE)


# ---- plant: two shoots that wind round each other, along the ground

static func _stems(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var back: float = F.t1 + F.get("held", .1) + .06
	var u := ShieldSeeker.gone(w, b) * (1 - eio(seg(b.e, back, back + .4)))
	var q := seg(b.e, .1, .75)
	if q > 0 and q < 1 and w.has("healed"):      # (what it gives you, on the ground round you)
		fx.ring(ShieldFX._o(), 20 + 9 * eo(q), 2.6 * (1 - q), Color(ShieldFX.HEDGE[0]))
		fx.ring(ShieldFX._o(), 14 + 6 * eo(q), 1.6 * (1 - q), Color("#c8ff5e"))
	if u < .03: return
	var ink := I("hedge", ShieldFX.HEDGE)
	var rim := _edge(w)
	var n := clampi(int(F.len * u / 8), 5, 46)
	for j in 2:
		var pts := []
		var ws := []
		for i in n + 1:
			var s: float = F.len * u * i / n
			pts.append(ShieldSeeker.at(F, s) + ShieldSeeker.dir(F, s).orthogonal() * sin(s / 19 + j * PI + .25 * sin(t * 5 + i * .4)) * 5.6 * minf(1, i * .3) * minf(1, (n - i) * .35 + .2))
			ws.append(3.3 * (1 - .35 * i / n) * minf(1, (n - i) * .4 + .12))
		fx.ribbon(pts.map(func(p): return p + Vector2(2, 3)), ws, Color(0, 0, 0, .22))
		fx.ribbon(pts, ws.map(func(x): return x + 1.4), rim)
		for i in range(2, n, 4):      # (thorns)
			var d: Vector2 = (pts[i + 1] - pts[i - 1]).normalized().rotated((1 if (i / 4 + j) % 2 else -1) * 1.1)
			fx._plain([pts[i] + d.orthogonal() * 2, pts[i] + d * 9, pts[i] - d.orthogonal() * 2], rim)
		fx.ribbon(pts, ws, ink[2 + j])
		fx.ribbon(pts.map(func(p): return p - Vector2(.6, .8)), ws.map(func(x): return x * .38), ink[1])
		for i in range(4 + j * 2, n - 1, 5): ShieldFX._leaf(fx, pts[i], (pts[i + 1] - pts[i - 1]).angle() + (1 if (i / 5 + j) % 2 else -1) * .9 + .12 * sin(t * 5 + i), 10.5 * minf(1, (n - i) * .2), ink)
	if b.pf:
		for i in int(F.len * u / 46):
			var s := 30.0 + i * 46
			ShieldFX._rose(fx, ShieldSeeker.at(F, s) + ShieldSeeker.dir(F, s).orthogonal() * (4 if i % 2 else -4), 5.4 * eo(seg(F.len * u, s, s + 40)), 1.0, i * 1.3)


static func _cage(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	if not F.has("held") or not is_instance_valid(F.e) or F.e.hp <= 0: return
	ShieldFX._bound(fx, F.e, F.e.position - ShieldSeeker.dir(F, F.len) * (F.e.r + 9), {"e": b.e - F.t1, "pf": b.pf, "holds": F.held}, t)


# ---- frost: the ground whitens in a line, with crystals that stand up along it

static func _crystal(fx: OrbFX, p: Vector2, a: float, L: float, half: float, k: float) -> void:
	if k <= .03: return
	var ink := I("ice", ShieldFX.ICE)
	var v := _dir(a) * L * k
	var o := _dir(a).orthogonal() * half * (.4 + .6 * k)
	fx._plain([p - o * 1.35 - v.normalized() * 1.5, p - o + v * .55 - o.normalized() * 1.2, p + v * 1.08 + v.normalized() * 1.6, p + o + v * .55 + o.normalized() * 1.2, p + o * 1.35 - v.normalized() * 1.5], Color(ShieldFX.OUT.frost))
	fx._plain([p - o, p - o + v * .55, p + v, p], ink[1])
	fx._plain([p, p + v, p + o + v * .55, p + o], ink[3])
	fx._plain([p - o * .55, p - o * .6 + v * .5, p + v * .8, p - o * .2 + v * .3], ink[0])


static func _rows(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary) -> void:
	var al := 1 - seg(b.e - F.t1, .9, 1.5)
	if b.e < F.t0 or al <= 0: return
	var u := ShieldSeeker.gone(w, b)
	var pts := cut(F, 0, maxf(.02, u), 22)
	for z: Array in [[1.0, Color(ShieldFX.ICE[2], .5 * al)], [.66, Color(ShieldFX.ICE[0], .6 * al)]]:
		fx.ribbon(pts, range(23).map(func(i): return (15.0 if b.pf else 11.0) * z[0] * minf(1, i * .25 + .35) * minf(1, (22 - i) * .4 + .15) * (1 + .18 * sin(i * 2.1 + b.seed) + .1 * sin(i * 4.7))), z[1])
	var n := maxi(5, int(F.len / 9))
	for i in n:      # (each its own size, way and side: in rows they looked like arrows)
		var at := (i + _rnd(b.seed + i * 7)) / n
		if u < at: continue
		var k := eo(seg(u, at, at + .14)) * (1 - ei(1 - al))
		var s: float = F.len * at
		var d := ShieldSeeker.dir(F, s)
		var side := (1 if i % 2 else -1) * (.15 + .85 * _rnd(b.seed + i * 3))
		var L := (15.0 if b.pf else 11.0) * (.55 + .8 * _rnd(b.seed + i * 5))
		_crystal(fx, ShieldSeeker.at(F, s) + d.orthogonal() * side * (12.0 if b.pf else 9.0), d.angle() + side * 1.25 + (_rnd(i * 11 + b.seed) - .5) * .5, L, L * .27, k)
static func ei(x: float) -> float: return x * x * x


## Round a perfect one's ice, crystals.
static func rim_ice(fx: OrbFX, q: Dictionary) -> void:
	if not q.get("pf", false): return
	var k: float = eo(seg(q.t, .1, .5)) * (1 - seg(q.t, ShieldFX.K_LASTS - .4, ShieldFX.K_LASTS))
	for i in 17:
		var a: float = i * TAU / 17 + .2 * _rnd(q.seed + i)
		_crystal(fx, q.p + _dir(a) * q.R * .86, a + (_rnd(q.seed + i * 3) - .5) * .7, 9 + 9 * _rnd(q.seed + i * 5), 3 + 1.6 * _rnd(i), k)


# ---- sand: the hand that catches

static func hand(fx: OrbFX) -> void:
	var H: Dictionary = Shields.guard.get("hand", {})
	if H.is_empty(): return
	var z: float = Run.time - H.shut
	var more: bool = Shields.guard.n > 0      # (it opens again for the next)
	var held := z < ShieldData.SEEK.shuts + (0.0 if more else .3)
	var go: float = eo(H.out) if not held else 1.0
	if go < .04: return
	var shut := smoothstep(0.0, .1, z) * (1 - (eio(seg(z, .22, .38)) if more else 0.0)) if held else 0.0
	var out := seg(z, .3, .65) if held and not more else 0.0
	if out >= 1: return
	var ink := I("sand", ShieldFX.SAND)
	var v := _dir(H.a)
	var o := v.orthogonal()
	var c := ShieldFX._o()
	var P := func(x: float, y: float) -> Vector2: return c + (v * x + o * y) * SQ
	var reach := lerpf(.65, 1.28, go)      # (where its palm is)
	var limbs := [[[P.call(.55, .06), P.call(lerpf(.6, .85, go), .03 * sin(Run.time * 9)), P.call(reach - .1, 0), P.call(reach + .04, 0)], [5.0, 7.0, 7.5, 11.0]]]
	for i in 4:      # (four fingers, open, that come down on it)
		var y := (i - 1.5) * .17
		var L := go * (1.0 if i in [1, 2] else .86)
		limbs.append([[P.call(reach + .06, y), P.call(reach + .06 + .17 * L, y * lerpf(1.75, 1.1, shut)), P.call(reach + .06 + (.34 - .16 * shut) * L, y * lerpf(2.2, .95, shut)), P.call(reach + .06 + (.5 - .44 * shut) * L, y * lerpf(2.3, .7, shut))], [5.0, 4.7, 4.2, 3.2]])
	limbs.append([[P.call(reach - .06, .2), P.call(reach + .07, lerpf(.42, .34, shut)), P.call(reach + .2, lerpf(.52, .1, shut))], [5.2, 4.7, 3.4]])
	var a := 1 - out
	for q: Array in [[2.0, Color(ShieldFX.OUT.sand), 1.0, Vector2.ZERO], [0.0, ink[3], 1.0, Vector2.ZERO], [0.0, ink[2], .78, Vector2(-.8, -1.1)], [0.0, ink[1], .46, Vector2(-1.4, -1.9)]]:
		for L in limbs:
			var ws: Array = L[1].map(func(x): return (x * q[2] + q[0]) * (.35 + .65 * go) * (1 - out * .7))
			fx.ribbon(L[0].map(func(p): return p + q[3]), ws, Color(q[1], a))
			_dot(fx, L[0][-1] + q[3], ws[-1], Color(q[1], a))
			_dot(fx, L[0][0] + q[3], ws[0], Color(q[1], a))
	for i in 16:      # (always running)
		var f := fposmod(Run.time * 1.7 + _rnd(i), 1.0)
		_dot(fx, P.call(lerpf(.5, reach + .3, f), (_rnd(i * 3) - .5) * .5) + v * out * 9 * _rnd(i), 1.5 * sin(f * PI) + 2 * out * (1 - out), Color(ink[i % 4], a))
	if held and z < .4:
		var q := eo(z / .4)
		for i in 12:
			var e: float = H.a + (_rnd(i) - .5) * 4.4
			ChannelFX._flake(fx, P.call(reach + .16, 0) + _dir(e) * (8 + 22 * q * (.4 + .6 * _rnd(i + 3))), _dir(e + q * 3), 4.0 * (1 - q), 1.8 * (1 - q), Effects.C(H.el) if H.el != "" and i % 2 else ink[i % 4])


# ---- steam: puffs that go after him and stay on his head

static func _wisps(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var L := []
	var n := int(F.len / 13)
	for i in n:
		var u := (i + .5) / n
		var z: float = b.e - F.t0 - u * (F.t1 - F.t0)
		if z < 0 or z > .62: continue
		var s: float = F.len * u
		L.append([ShieldSeeker.at(F, s) + ShieldSeeker.dir(F, s).orthogonal() * (sin(i * 2.4) * 7 * eo(z * 3)) - Vector2(0, 8 * z), (4.6 + 3.6 * _rnd(b.seed + i)) * sin(minf(1, .16 + z / .62 * .84) * PI)])
	if is_instance_valid(F.e) and F.e.hp > 0 and F.has("done"):
		var z: float = b.e - F.t1
		var secs: float = maxf(.5, ShieldData.KINDS.steam.lost * w.get("k", 1.0))
		var k := eo(z / .16) * (1 - eio(seg(z, secs - .05, secs + .3)))
		if k > .02:
			var c: Vector2 = F.e.position - ShieldSeeker.dir(F, F.len) * 7
			for i in 11: L.append([c + _dir(i * 2.4 + t * 1.6) * sqrt((i + .3) / 11) * minf(19, F.e.r + 2) + Vector2(0, -3 * sin(t * 4 + i)), (7.4 + 2.6 * sin(t * 6 + i * 2.1)) * k])
	ShieldFX._puffs(fx, L.filter(func(p): return p[1] > .8), .96, _edge(w))


# ---- light: five rays that open, turn at a star and close

static func _five(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var e: float = b.e
	var out := 1 - seg(e, F.t1 + .08, F.t1 + .42)
	if out <= 0: return
	var one := eo(seg(e, .02, .12))
	var two := eio(seg(e, F.t0, F.t1))
	var wide := 4.0 if b.pf else 3.1
	var lines := []
	for a in F.rays:
		var pts := [F.from.lerp(a.star, .0), F.from.lerp(a.star, .5 * one), F.from.lerp(a.star, one)]
		if two > 0:
			var way: Array = [a.star] + a.mids + [a.q]
			var all := 0.0
			for i in range(1, way.size()): all += way[i - 1].distance_to(way[i])
			var left := all * two
			for i in range(1, way.size()):
				var L: float = way[i - 1].distance_to(way[i])
				pts.append(way[i - 1].move_toward(way[i], left))
				left -= L
				if left <= 0: break
		lines.append(pts)
	for z: Array in [[1.0, 1.5, -1], [1.0, 0.0, 1], [.64, 0.0, 0], [.26, 0.0, 3]]:
		for i in 5:
			var pts: Array = lines[i]
			var n := pts.size()
			var c: Color = Color("#4a3a52", out) if z[2] == -1 else Color.WHITE if z[2] == 3 else Color(ShieldFX.GLASS[i][z[2]])
			for j in range(1, n): fx.ribbon([pts[j - 1], pts[j]], [(wide * z[0] * (.5 if j == 1 else 1.0) + z[1]) * out, (wide * z[0] + z[1]) * out], c)
			_dot(fx, pts[-1], (wide * z[0] + z[1]) * out, c)
	for i in 5:
		var k := sin(seg(e, .06, F.t1 + .3) * PI)
		LateFX._star(fx, F.rays[i].star, 12.5 * k, t * 4 + i, Color(ShieldFX.GLASS[i][0]))
		LateFX._star(fx, F.rays[i].star, 8.5 * k, t * 4 + i, Color.WHITE)
	if e < F.t1: return
	var seen := []
	for i in 5:
		var a: Dictionary = F.rays[i]
		if a.e in seen: continue
		seen.append(a.e)
		var q: float = seg(e, F.t1, F.t1 + .36)
		LateFX._star(fx, a.q, (22.0 if is_same(a.e, F.e) else 16.0) * (1 - q), t * 5, Color.WHITE)
		for j in 12: ChannelFX._flake(fx, a.q + _dir(j * TAU / 12 + b.seed) * (10 + 24 * eo(q) * (.5 + .5 * _rnd(j))), _dir(j * TAU / 12 + b.seed), 4.6 * (1 - q), 1.7 * (1 - q), Color(ShieldFX.GLASS[j % 5][0]))


# ---- darkness: your shadow swallows it, sinks, runs flat along the ground and rises before him

## (ShieldFX.shade) The one before you while it goes: {} once it has sunk.
static func sinks(w: Dictionary, b: Dictionary) -> Dictionary:
	var s := [.32, .42] if not b.pf else [.05, .13]
	var a := ShieldFX.up(w) * (1 - seg(b.e, s[0], s[1]))
	if a <= .02: return {}
	return {"p": ShieldFX._o() + _dir(b.a) * .7 * SQ, "look": b.a, "a": a, "white": ShieldFX._white(w), "e": b.e, "hand": 1, "claw": 0.0, "slash": 0.0, "on": b.last, "shut": .8 * eo(b.e / .1)}


## How far along it its head is, and its tail, 0 to 1.
static func _runs(w: Dictionary, b: Dictionary, F: Dictionary) -> Vector2:
	var home := eio(seg(b.e, F.t1 + (.48 if not b.pf else .4), F.t1 + .9))
	return Vector2(0, ShieldSeeker.gone(w, b) * (1 - home))


static func _stain(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	if b.e < F.t0 or b.e > F.t1 + .9: return
	var r := _runs(w, b, F)
	if r.y < .02: return
	var o := ShieldFX._o()
	var n := 26
	var pts := []
	var ws := []
	for i in n + 1:
		var u := r.y * i / n
		var p := ShieldSeeker.at(F, F.len * u)
		pts.append(p + (o - F.from) * (1 - u) + ShieldSeeker.dir(F, F.len * u).orthogonal() * 2.6 * sin(i * .8 - t * 13) * sin(i / float(n) * PI))
		ws.append(4.4 + 1.2 * sin(i * 1.3 + t * 9) + 8.5 * exp(-pow((n - 2 - i) / 2.6, 2)))      # (a neck from your feet, and a head)
	ws[-1] = 3.0
	fx.ribbon(pts, ws.map(func(x): return x + 1.6), Color(ShieldFX.DARK[1], .8))
	fx.ribbon(pts, ws, Color(ShieldFX.DARK[3], .86))
	_dot(fx, o, 13, Color(ShieldFX.DARK[3], .8))
	var head: Vector2 = pts[-3]
	var a: float = (pts[-1] - pts[-5]).angle()
	if b.e < F.t1: for s in [-1, 1]:      # (its hands go ahead of it)
		for c in 3:
			var d := _dir(a + s * .55 + (c - 1) * .28)
			fx.ribbon([head + _dir(a + s * 1.2) * 7, head + d * 16, head + d * 23], [2.2, 1.5, 0.0], Color(ShieldFX.DARK[3], .86))


static func _claws(fx: OrbFX, w: Dictionary, b: Dictionary, F: Dictionary, t: float) -> void:
	var e: float = b.e - F.t1
	if e > .9 or b.e < F.t0: return
	var on: Vector2 = F.e.position if is_instance_valid(F.e) and F.e.hp > 0 else F.q
	var r: float = F.e.r if is_instance_valid(F.e) else 14.0
	var v := ShieldSeeker.dir(F, F.len)
	if not b.pf:
		if e < -.02: return
		ShieldFX.figure(fx, {"p": on - v * (r + 22 - 9 * sin(seg(e, .08, .3) * PI)), "look": v.angle(), "a": eo(seg(e, -.02, .12)) * (1 - seg(e, .42, .56)), "white": false, "hand": F.side, "claw": sin(seg(e, .07, .33) * PI), "slash": seg(e, .16, .5), "on": on, "shut": .3})
		return
	# perfect: on its feet, right through him, and back
	var s: float = F.len * ShieldSeeker.gone(w, b)
	var past := eo(seg(e, 0, .16)) * 40 * (1 - seg(e, .4, .5))
	var p := ShieldSeeker.at(F, s) + v * past
	var a := seg(b.e, F.t0, F.t0 + .06) * (1 - seg(e, .36, .48))
	if e < 0:
		for j in 3: if s - 15 * (j + 1) > 0: _dot(fx, ShieldSeeker.at(F, s - 15 * (j + 1)), 9 - 2 * j, Color(ShieldFX.DARK[1], .34 - .08 * j))
	if a > .02: ShieldFX.figure(fx, {"p": p, "look": ShieldSeeker.dir(F, s).angle(), "a": a, "white": Shields.white > 0, "hand": F.side, "claw": sin(seg(e, -.1, .16) * PI), "slash": seg(e, 0, .36), "on": on, "shut": .5})

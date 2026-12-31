class_name NovaFX
## Your novas as they are seen (v0.175, docs/novas.md), painted with OrbFX like the orbs and the traps: what flows by its shader, the rest in lines.
## After the owner's own drawings of them (tools: none; they were the reference for look and timing).

const GOLD := ["#ffe9a8", "#f1bf4b", "#8a5b14"]
const OUT := Color("#1c1016")


static func _c(w: Dictionary) -> Vector2: return Vector2(w.x, w.y)
static func _out(w: Dictionary, x: float) -> float: return w.R * (1 - pow(1 - clampf(x, 0, 1), 1.7))


## What of it is under everybody.
static func ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.el in MagicData.LATE:
		if w.el == "dark": fx.lines(LateFX.midnight.bind(fx, w, t))
		return
	var c := _c(w)
	var x: float = w.t
	if w.el == "water":
		var d: Dictionary = NovaData.KINDS.water
		var p := 1 - pow(1 - clampf(x / w.open, 0, 1), 2.0)
		var gone := clampf((x - d.spin) / (d.crash - d.spin), 0, 1)
		if x > .2: fx.low(_patch.bind(fx, c, w.R * .24, w.R * .97, w.seed, Color(.08, .13, .16, .22 * (1 - smoothstep(d.crash + .2, d.life, x)))))
		if gone < 1: fx.square(OrbFX.VORTEX, "water", c, w.R / .9, w.way.angle(), p, w.seed, t, w.tier, gone)
	elif w.el == "frost":
		var a := smoothstep(0, .3, x) * (1 - smoothstep(w.life - .7, w.life, x))
		fx.lines(_rime.bind(fx, w, c, a))
	fx.lines(_under.bind(fx, w, c, x, t))


## A mark on the ground all round, with another shore each time, in one tone.
static func _patch(fx: OrbFX, c: Vector2, from: float, to: float, sd: int, col: Color) -> void:
	if col.a < .01 or to <= from: return
	if c != Vector2.ZERO:
		# (once it is all there it only gets fainter: little by little, so that it is worked out a few times and no more)
		col.a = maxf(.02, snappedf(col.a, .02))
		fx.baked("p%d %.1f %.1f %s" % [sd, from, to, col.to_html()], c, _patch.bind(fx, Vector2.ZERO, from, to, sd, col))
		return
	var a := []
	var b := []
	for i in 49:
		var u := i * TAU / 48
		var wave := sin(u * 3 + sd) * .5 + sin(u * 5 + sd * 2) * .3 + sin(u * 9 + sd * 3) * .3 + sin(u * 14 + sd * 5) * .2
		var in_ := sin(u * 4 + sd * 7) * .5 + sin(u * 7 + sd) * .4 + sin(u * 11 + sd * 2) * .25
		a.append(c + Vector2.from_angle(u) * from * (1 + .13 * in_))
		b.append(c + Vector2.from_angle(u) * to * (.95 + .045 * wave))
	for i in 48: fx._plain([a[i], b[i], b[i + 1], a[i + 1]], col)


static func _rime(fx: OrbFX, w: Dictionary, c: Vector2, a: float) -> void:
	var g := clampf(w.t / .3, 0, 1)
	_patch(fx, c, w.R * .26, w.R * g, w.seed, Color(.80, .92, 1.0, .20 * a))
	_patch(fx, c, w.R * .52, w.R * .86 * g, w.seed + 5, Color(.90, .97, 1.0, .20 * a))
	for i in 26: fx.disc(c + Vector2.from_angle(i * 2.4 + w.seed) * w.R * (.3 + .65 * OrbFX.rnd(w.seed + i * 3)) * g, 1.0 + OrbFX.rnd(i), Color(1, 1, 1, .8 * a))


static func _under(fx: OrbFX, w: Dictionary, c: Vector2, x: float, t: float) -> void:
	var ink := OrbFX.inks(w.el)
	var R: float = w.R
	var d: Dictionary = NovaData.KINDS[w.el]
	match w.el:
		"fire":
			var a := smoothstep(.1, .4, x) * (1 - smoothstep(1.3, w.life, x))
			_patch(fx, c, R * .34, minf(w.r, R * .97), w.seed, Color(.09, .05, .03, .36 * a))
			_patch(fx, c, R * .52, minf(w.r, R * .86), w.seed + 3, Color(.05, .03, .02, .34 * a))
			for i in 24:
				var g := OrbFX.rnd(w.seed + i * 3)
				var hot := clampf(1.6 - (x - .5) * (1.0 + g), 0, 1) * a
				fx.disc(c + Vector2.from_angle(i * 2.4 + w.seed) * R * (.45 + .5 * OrbFX.rnd(w.seed * 5 + i)), 1.0 + 1.7 * g * hot, Color(ink[1] if hot > .6 else ink[2], hot))
		"earth": _step(fx, w, c, R, x, ink, d)
		"lightning":
			var a := smoothstep(d.blow, d.blow + .1, x) * (1 - smoothstep(1.1, w.life, x))
			for p in w.get("on", []):
				fx.disc(p, 15, Color(.08, .06, .05, .42 * a))
				for i in 6: fx.crack(p, i * TAU / 6 + p.x, 26, 1.6, Color(.08, .06, .05, .7 * a), i)
		"steel":
			var a := 1 - smoothstep(.42, .62, x)
			var g := [Color(GOLD[0]), Color(GOLD[1]), Color(GOLD[2])]
			var r := R * (.42 + .16 * smoothstep(d.go, d.open, x))
			if a > 0:
				fx.disc(c, r * minf(1, x / .1), Color(g[1], .20 * a))
				TrapFX._circle(fx, c, r, minf(1, x / .12), x * 2.4, Color(g[1], a), Color(g[2], a), 1.5)
		"plant":
			var a := 1 - smoothstep(.7, 1.3, x)
			for i in 11:
				var u := Vector2.from_angle(i * TAU / 11 + OrbFX.rnd(w.seed + i) * .5)
				var q := minf(1, x / .12)
				var s := (3.4 + 3.4 * OrbFX.rnd(w.seed * 3 + i)) * q * a
				fx.disc(c + u * (19 + 9 * OrbFX.rnd(w.seed * 7 + i)) * q, s + 1, Color(OUT, a))
				fx.disc(c + u * (19 + 9 * OrbFX.rnd(w.seed * 7 + i)) * q, s, Color("#6b4a2c") if i % 2 else Color("#8a6238"))
			_vines(fx, w, c, x, t, ink, d)
		"frost":
			for q in w.ice: if not q.has("gone"): fx.disc(q.at + Vector2(5, 7), q.r + 11, Color(0, 0, 0, .22 * clampf((x - q.from) / .12, 0, 1)))
		"sand": if x > w.open: fx.ring(c, R, 24, Color(.25, .18, .08, .16 * _whole(w)))


# ---- earth: a giant's foot

## The foot's own shape, pointing to +x, as long as 2: its sole, and its five toes [where, how wide].
const SOLE := [Vector2(-.98, .0), Vector2(-.93, -.26), Vector2(-.74, -.36), Vector2(-.46, -.33), Vector2(-.15, -.29), Vector2(.18, -.37), Vector2(.46, -.46), Vector2(.60, -.34), Vector2(.62, -.05), Vector2(.56, .24), Vector2(.40, .40), Vector2(.12, .38), Vector2(-.18, .31), Vector2(-.50, .31), Vector2(-.78, .33), Vector2(-.94, .24)]
const TOES := [[Vector2(.82, -.36), .17], [Vector2(.84, -.09), .115], [Vector2(.78, .10), .10], [Vector2(.69, .25), .092], [Vector2(.57, .39), .085]]


static func _sole(c: Vector2, s: float, a: float, k := 1.0) -> Array:
	var out := []
	var n := SOLE.size()
	for i in n * 3:
		var j := i / 3
		var u := (i % 3) / 3.0
		var p: Vector2 = (SOLE[j] as Vector2).cubic_interpolate(SOLE[(j + 1) % n], SOLE[posmod(j - 1, n)], SOLE[(j + 2) % n], u)
		out.append(c + ((p + Vector2(.16, 0)) * k - Vector2(.16, 0)).rotated(a) * s)
	return out


## A closed shape of one colour (from its middle: a foot is nowhere hollow enough to matter).
static func _fill(fx: OrbFX, c: Vector2, pts: Array, col: Color) -> void:
	for i in pts.size(): fx._plain([c, pts[i], pts[(i + 1) % pts.size()]], col)


static func _rim(fx: OrbFX, pts: Array, wide: float, col: Color) -> void:
	var l := pts.duplicate()
	l.append(pts[0])
	var ws := []
	ws.resize(l.size())
	ws.fill(wide)
	fx.ribbon(l, ws, col)


static func _step(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, ink: Array, d: Dictionary) -> void:
	var a: float = w.way.angle()
	var s := R * .74
	if x < d.fall:
		# its shadow comes together under it as it falls
		var q := x / float(d.fall)
		var k := s * (1.32 - .28 * q)
		_fill(fx, c + w.way * 9 * (1 - q), _sole(c + w.way * 9 * (1 - q), k, a), Color(0, 0, 0, .12 + .30 * q))
		for o in TOES: fx.disc(c + w.way * 9 * (1 - q) + (o[0] as Vector2).rotated(a) * k, o[1] * k, Color(0, 0, 0, .12 + .30 * q))
		return
	var out := 1 - smoothstep(1.55, w.life, x)
	var g := minf(1, (x - d.fall) / .16)
	TrapFX.veins(fx, TrapFX.net("earth", w.seed), c, R * .98, g, 6.0, Color(.16, .10, .06, .92 * out))
	fx.baked("s%d %.1f %.2f %.2f" % [w.seed, R, a, snappedf(out, .08)], c, _print.bind(fx, s, a, snappedf(out, .08), ink))
	# and the stones it has thrown up, bigger the nearer
	for i in 17:
		var u := OrbFX.rnd(w.seed + i * 3)
		var way := Vector2.from_angle(i * TAU / 17 + (OrbFX.rnd(w.seed * 5 + i) - .5) * .3)
		var far := maxf(R * (.50 + .46 * u), s * (.55 + .45 * absf(way.dot(w.way))) + 9)
		if far > R: continue
		var up := clampf((x - d.fall - far / R * .16) / .12, 0, 1)
		if up <= 0: continue
		var size := R * lerpf(.33, .15, far / R) * (.8 + .5 * OrbFX.rnd(w.seed * 7 + i)) * (up + .25 * sin(PI * up))
		fx.disc(c + way * far + Vector2(2, 3), size * .42, Color(0, 0, 0, .25 * out))
		TrapFX._rock(fx, c + way * far, size, way.angle() * 3 + i, out)


## What it leaves: its print, with its edge pushed up.
static func _print(fx: OrbFX, s: float, a: float, out: float, ink: Array) -> void:
	var rim := _sole(Vector2.ZERO, s, a, 1.09)
	_fill(fx, Vector2.ZERO, rim, Color(ink[1], out))
	_rim(fx, rim, 1.2, Color(.23, .15, .09, out))
	_fill(fx, Vector2.ZERO, _sole(Vector2.ZERO, s, a), Color(.30, .19, .12, out))
	_fill(fx, Vector2.ZERO, _sole(Vector2(2, 3), s, a, .90), Color(.42, .28, .18, out))
	_rim(fx, _sole(Vector2.ZERO, s, a), .9, Color(.17, .10, .06, out))
	for o in TOES:
		var p: Vector2 = (o[0] as Vector2).rotated(a) * s
		fx.disc(p, o[1] * s + 2.6, Color(ink[1], out))
		fx.disc(p, o[1] * s, Color(.20, .12, .07, out))
		fx.disc(p + Vector2(1, 1.6), o[1] * s * .74, Color(.42, .28, .18, out))


## The foot itself, on its way down and a moment on the ground: you are seen through it.
static func _foot(fx: OrbFX, w: Dictionary, c: Vector2, x: float, ink: Array, d: Dictionary) -> void:
	if x < .12 or x > .46: return
	var q := smoothstep(.12, d.fall, x)
	var a := q * (1 - smoothstep(d.fall + .05, .46, x)) * .72
	var s: float = w.R * .74 * (1.42 - .42 * q)
	var turn: float = w.way.angle()
	for o in TOES:
		var p: Vector2 = c + (o[0] as Vector2).rotated(turn) * s
		fx.disc(p, o[1] * s + 1.5, Color(.23, .15, .09, a))
		fx.disc(p, o[1] * s, Color(ink[1], a))
		fx.disc(p + (w.way as Vector2) * o[1] * s * .45, o[1] * s * .5, Color(ink[0], a))
	var sole := _sole(c, s, turn)
	_fill(fx, c, sole, Color(ink[1], a))
	_fill(fx, c, _sole(c + Vector2(3, 4), s, turn, .80), Color(ink[2].lerp(ink[1], .45), a))
	_rim(fx, sole, 1.4, Color(.23, .15, .09, a))
	fx.ribbon([c - w.way * s * .5, c + w.way * s * .1, c + w.way * s * .5], [1.0, 2.6, 1.0], Color(ink[0], a * .8))


# ---- plant

## Two strands wound round each other, with thorns and leaves. `k`: how much of it there is, from a.
static func _braid(fx: OrbFX, a: Vector2, b: Vector2, k: float, sag: float, sd: int, ink: Array, wide := 1.0, al := 1.0) -> void:
	var L := a.distance_to(b)
	if k <= .02 or L < 4: return
	var way := a.direction_to(b)
	var side := way.orthogonal()
	var n := clampi(int(L / 6.0), 6, 34)
	var one := []
	var two := []
	var ws := []
	for i in n + 1:
		var u := k * i / n
		var p := a.lerp(b, u) + side * sin(PI * u) * sag
		var o := sin(u * L / 8.5 + sd) * 4.0 * wide
		one.append(p + side * o)
		two.append(p - side * o)
		ws.append(1.75 * wide * (1.0 if k >= 1 else clampf((1 - float(i) / n) * 4, .12, 1)))
	fx.ribbon(one.map(func(p): return p + Vector2(1.6, 2.6)), ws, Color(0, 0, 0, .22 * al))
	for l in [one, two]: fx.ribbon(l, ws.map(func(v): return v + 1.1), Color(OUT, al))
	fx.ribbon(two, ws, Color(ink[2], al))
	fx.ribbon(one, ws, Color(ink[1], al))
	fx.ribbon(one.map(func(p): return p + Vector2(-.5, -.7)), ws.map(func(v): return v * .36), Color(ink[0], al))
	for i in range(2, n, 3):
		var out := 1.0 if i % 2 else -1.0
		var q: Vector2 = one[i] if out > 0 else two[i]
		var d := way.rotated(1.1 * out)
		if (i / 3) % 3 == 1: _frond(fx, q, d.rotated(.5 * out).angle(), 13 * wide, ink, al)
		else: fx.ribbon([q, q + d * 6 * wide], [1.5 * wide, 0.0], Color(ink[2], al))


## A leaf, from its stalk: round, with a point, its rib and its two halves.
static func _frond(fx: OrbFX, at: Vector2, a: float, s: float, ink: Array, al: float) -> void:
	var d := Vector2.from_angle(a)
	var o := d.orthogonal()
	var half := [Vector2(0, 0), Vector2(.22, .24), Vector2(.48, .33), Vector2(.74, .22), Vector2(1, 0)]
	for q: Array in [[1.0, s + 1.6, Color(OUT, al)], [1.0, s, Color(ink[1], al)], [-1.0, s + 1.6, Color(OUT, al)], [-1.0, s, Color(ink[1].lerp(ink[0], .45), al)]]:
		var pts: Array = half.map(func(p): return at - d * (q[1] - s) * .5 + d * p.x * q[1] + o * p.y * q[1] * q[0])
		for i in range(1, 4): fx._plain([pts[0], pts[i], pts[i + 1]], q[2])
	fx.ribbon([at, at + d * s * .8], [.8, .3], Color(ink[2], al))


## Round whoever it holds.
static func _coil(fx: OrbFX, e: Enemy, k: float, sd: int, ink: Array, al := 1.0) -> void:
	for j in 2:
		var pts := []
		var ws := []
		for i in 25:
			var u := i / 24.0
			pts.append(e.position + Vector2.from_angle(sd + j * 2.2 + u * k * TAU * 1.12) * (e.r + 7.0 - j * 7.0 + 1.6 * sin(u * 9)))
			ws.append((1.7 - .3 * j) * sin(PI * clampf(u * .92 + .06, 0, 1)) + .3)
		fx.ribbon(pts, ws.map(func(v): return v + 1.0), Color(OUT, al))
		fx.ribbon(pts, ws, Color(ink[2 if j else 1], al))
		if j == 0 and k > .8: for i in [4, 13, 20]: _frond(fx, pts[i], e.position.angle_to_point(pts[i]) + .7, 9, ink, al)


static func _vines(fx: OrbFX, w: Dictionary, c: Vector2, x: float, t: float, ink: Array, d: Dictionary) -> void:
	# out to each of them, and once they have it they let go of the middle
	var back := smoothstep(.62, d.tie, x)
	for e in w.met:
		if not is_instance_valid(e) or e.hp <= 0 or e.trouble != "" or back >= 1: continue
		if x < .40 and w.tongues.any(func(q): return is_same(q.e, e)): continue
		_braid(fx, e.position, c, clampf(1 - back, 0, 1), 0, w.seed + e.get_instance_id() % 9, ink) if back > 0 else _braid(fx, c, e.position, clampf(x / .40, 0, 1), 7 * sin(x * 9 + e.x), w.seed + e.get_instance_id() % 9, ink)
	if w.alone:
		# (to the ground: short roots all round it)
		var e = w.met.filter(func(q): return is_instance_valid(q) and q.hp > 0)
		if e.is_empty(): return
		var k := smoothstep(d.tie - .2, d.tie + .2, x) * (1 - smoothstep(d.hold, w.life, x))
		for i in 5: _braid(fx, e[0].position, e[0].position + Vector2.from_angle(w.seed + i * TAU / 5) * (e[0].r + 26), k, 4 if i % 2 else -4, i, ink, .72)
		return
	var g := smoothstep(d.tie, d.tie + .4, x)
	for q in Novas.pairs(w):
		if not is_instance_valid(q[0]) or not is_instance_valid(q[1]): continue
		var a: Vector2 = q[0].position
		var b: Vector2 = q[1].position
		var u := a.direction_to(b)
		# (when there is more vine than they need, it hangs)
		var loose: float = maxf(0, w.rest.get(Novas._pair(q[0], q[1]), 0.0) - a.distance_to(b))
		_braid(fx, a + u * q[0].r, b - u * q[1].r, g, minf(34, loose * .55) + 3 * sin(t * 2 + a.x), w.seed, ink)
	# they break by the middle, and draw back
	var q_ := clampf((x - d.hold) / (w.life - d.hold), 0, 1)
	for q in w.get("torn", []):
		if q.is_empty(): continue
		var u: Vector2 = q[0].direction_to(q[1])
		var m: Vector2 = q[0].lerp(q[1], .5)
		_braid(fx, q[0] + u * q[2], m, .92 * (1 - q_), 9 * q_, w.seed, ink, 1.0, 1 - smoothstep(.6, 1, q_))
		_braid(fx, q[1] - u * q[3], m, .92 * (1 - q_), -9 * q_, w.seed + 3, ink, 1.0, 1 - smoothstep(.6, 1, q_))


# ---------------------------------------------------------------- over them

## (Seeking) What reaches out of it to whoever was just outside: of its own matter, out in a moment and gone in another.
static func _tongues(fx: OrbFX, w: Dictionary) -> void:
	var ink := OrbFX.inks(w.el)
	var c := _c(w)
	for q in w.tongues:
		var way := c.direction_to(q.at)
		var a: Vector2 = c + way * float(q.edge) * .86
		var g := smoothstep(0, RuneData.TONGUE_T * w.pace, w.t - q.t0)
		var gone := smoothstep(.06, .34, w.t - q.t0 - RuneData.TONGUE_T * w.pace)
		if gone >= 1: continue
		var b := a.lerp(q.at, g)
		var sd: int = w.seed + int(q.at.x) % 97
		match w.el:
			"steel": continue
			"lightning":
				var tick := int(Run.time * 20)
				for i in 2: fx.zap(a, b, 2.6 * (1 - gone) + .3, tick * 7 + i * 31 + sd, ink, ink[2], i == 0)
			"earth":
				for i in 3: fx.crack(a, way.angle() + (i - 1) * .1, a.distance_to(b) * (1 - .18 * absi(i - 1)), 4.2 - absi(i - 1) * 1.6, Color(.16, .10, .06, .92 * (1 - gone)), sd + i)
				for i in 5:
					var u := (i + .6) / 5.0
					if u < g: TrapFX._rock(fx, a.lerp(q.at, u) + way.orthogonal() * (7 if i % 2 else -7), 11 + 5 * OrbFX.rnd(sd + i), i * 1.7, 1 - gone)
			"plant": if gone <= 0: _braid(fx, a, b, 1, 5, sd, ink)
			"frost":
				for i in 7:
					var u := (i + .5) / 7.0
					if u < g: _shard(fx, a.lerp(q.at, u) + way.orthogonal() * (OrbFX.rnd(sd + i) - .5) * 12, way.angle() + (OrbFX.rnd(sd * 3 + i) - .5) * .5, 21 * (1 - gone), 5, ink, 1)
			_:
				# a tongue: it peels off the ring the way that turns, and goes for them; out in a point, and it eats itself up from behind
				var side := way.orthogonal() * (1 if w.el in ["fire", "wind", "dark"] else -1)
				var from: Vector2 = c + way.rotated(-.42 * signf(way.cross(side))) * float(q.edge) * .90
				var mid: Vector2 = from.lerp(q.at, .45) + side * -4 + way * 10
				for s in 3:
					var pts := []
					var ws := []
					var wide: float = [10.5, 6.6, 3.0][s]
					for i in 21:
						var u := lerpf(gone, 1.0, i / 20.0) * g
						var lap := sin(u * 9 - w.t * 22 + sd) * 2.4 * u
						pts.append(from.lerp(mid, u).lerp(mid.lerp(q.at, u), u) + side * lap)
						# (broadest a third of the way, and nothing at either end)
						ws.append(wide * pow(sin(PI * pow(i / 20.0, .62)), .8) + .2)
					if s == 0: fx.ribbon(pts, ws.map(func(v): return v + 1.5), ink[2])
					fx.ribbon(pts, ws, [ink[2].lerp(ink[1], .55), ink[1], ink[0]][s])


## (How whole the wall of sand is.)
static func _whole(w: Dictionary) -> float:
	var d: Dictionary = NovaData.KINDS.sand
	if w.has("broken"): return 1 - smoothstep(0, .45, w.t - w.broken)
	return 1 - smoothstep(d.hold, w.life, w.t)


static func top(fx: OrbFX, w: Dictionary, t: float) -> void:
	if not w.tongues.is_empty(): fx.lines(_tongues.bind(fx, w))
	if w.el in MagicData.LATE: return fx.lines((LateFX.beams if w.el == "light" else LateFX.claws).bind(fx, w))
	var c := _c(w)
	var R: float = w.R
	var x: float = w.t
	var d: Dictionary = NovaData.KINDS[w.el]
	match w.el:
		"fire":
			if x < .9: fx.square(OrbFX.BLAZE, "fire", c, R * 1.02, 0, x / .9 * d.open / w.open, w.seed, t, w.tier)
			for q in w.get("reaped", []):
				var s: float = x - q[1]
				var at: Vector2 = q[0].position if is_instance_valid(q[0]) and q[0].hp > 0 else q[2]
				if s < .5: fx.square(OrbFX.BLAST, "fire", at, 34, 0, s / .5, w.seed + int(q[2].x) % 9, t, w.tier)
		"water":
			if x < d.spin: fx.square(OrbFX.VORTEX, "water", c, R / .9, w.way.angle(), 1 - pow(1 - clampf(x / w.open, 0, 1), 2.0), w.seed, t, w.tier, 0.0, .28)
			elif not w.ride.is_empty() or x < d.crash:
				var far := c.distance_to(w.spot)
				# its tail, that goes after them
				if x < d.crash + .28: fx.square(OrbFX.FAN, "water", c + w.way * (R * .45 + far) * .5, maxf(24, (far - R * .45) * .56), w.way.angle(), (x - d.spin) / .62, w.seed, t, w.tier)
				for i in 2:
					var q: float = (x - d.crash - i * .17) / .75
					if q > 0 and q < 1 and not w.ride.is_empty(): fx.square(OrbFX.SPOUT, "water", w.spot, R * (.62 - .16 * i) * 1.5, i, q, w.seed + i * 7, t, w.tier)
		"earth":
			fx.lines(_foot.bind(fx, w, c, x, OrbFX.inks("earth"), d))
			if x > d.fall and x < d.fall + .7:
				var q: float = (x - d.fall) / .7
				for i in 18:
					var a := i * TAU / 18 + OrbFX.rnd(w.seed + i) * .2
					var far: float = _out(w, (x - d.fall) / (w.open - d.fall)) - 22
					fx.square(OrbFX.PUFF, "earth", c + Vector2.from_angle(a) * (far + 4 * q), 22 + 7 * OrbFX.rnd(w.seed * 3 + i), 0, .18 + .82 * q, w.seed + i, t, w.tier, .75)
		"sand":
			fx.square(OrbFX.DUNE, "sand", c, R / .82, 0, clampf(_out(w, x / w.open) / R, 0, 1), w.seed, t, w.tier, _whole(w))
			for m in w.marks: if x - m[1] < .4: fx.square(OrbFX.PUFF, "sand", m[0], 22, 0, (x - m[1]) / .4, w.seed + int(m[0].x) % 9, t, 0, .9)
		"steam": fx.square(OrbFX.MIST, "steam", c, w.far / .84, 0, w.r / w.far, w.seed, t, w.tier, (1 - .62 * smoothstep(.8, d.open, x)) * (1 - smoothstep(d.open - .1, w.life, x)) * smoothstep(0, .18, x))
		"frost": for b in w.bursts: if x - b[1] < .45: fx.square(OrbFX.PUFF, "frost", b[0], 40, 0, (x - b[1]) / .45, w.seed, t, w.tier, .75)
	fx.lines(_over.bind(fx, w, c, R, x, t, d))


static func _over(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, t: float, d: Dictionary) -> void:
	var ink := OrbFX.inks(w.el)
	var f := {"seed": w.seed, "ang": 0.0}
	if w.tier > 0 and w.el != "steam":
		var q := clampf((x - (d.get("fall", 0.0) as float)) / maxf(.05, w.open), 0, 1)
		if q > 0 and q < 1: fx.ring(c, R * (1 - pow(1 - q, 1.7)), 3.4, Color(Effects.rim(w.el), .9 * (1 - q * q)))
	match w.el:
		"fire":
			if x > .2: fx.bits(c, (x - .2) / .9, 26, R * .98, 3.0, ink, f, PI, 1.0, false)
		"water":
			for i in 30:
				var g: float = (x - d.crash - .10 * OrbFX.rnd(w.seed + i * 5)) / (.34 + .36 * OrbFX.rnd(w.seed * 3 + i * 7))
				if g <= 0 or g >= 1 or w.ride.is_empty(): continue
				var to := Vector2.from_angle(OrbFX.rnd(w.seed + i) * TAU) * R * (.30 + .42 * OrbFX.rnd(w.seed * 3 + i))
				var p: Vector2 = w.spot + to * (1 - pow(1 - g, 1.7)) + Vector2(0, -22 * sin(PI * g))
				var s: float = (4.2 - .9 * (i % 3)) * (.7 + .4 * sin(PI * g))
				fx.disc(p, s, ink[2])
				fx.disc(p + Vector2(.5, -.7), s * .7, ink[i % 2])
		"wind": _gusts(fx, w, c, R, x, ink)
		"lightning": _crown(fx, w, c, R, x, t, ink, d)
		"steel": _spikes(fx, w, c, R, x, ink, d)
		"plant":
			for e in w.met:
				if not is_instance_valid(e) or e.hp <= 0 or e.trouble != "": continue
				var k := smoothstep(.28, .62, x)
				if k > 0: _coil(fx, e, k, w.seed + e.get_instance_id() % 7, ink, 1 - smoothstep(d.hold, w.life, x))
		"frost": _coffins(fx, w, c, R, x, ink)


# ---- wind

static func _gusts(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, ink: Array) -> void:
	var q := clampf(x / w.open, 0, 1)
	var go := 1 - pow(1 - q, 1.7)
	var a := 1 - smoothstep(w.open + .06, .92, x)
	var spin: float = w.seed + x * 4.4
	# four broad ones, each of two strands that cross
	for i in 4:
		for s in 2:
			var pts := []
			var ws := []
			for j in 19:
				var u := j / 18.0
				# (they wind round each other)
				var r: float = R * go * (lerpf(.34, .95, u) + .045 * sin(u * 7.5 + s * PI) * sin(PI * u))
				pts.append(c + Vector2.from_angle(spin + i * TAU / 4 + u * 1.85) * r)
				ws.append((5.2 if s == 0 else 3.4) * go * sin(PI * pow(u, .7)) * (.35 + .65 * a))
			fx.ribbon(pts, ws.map(func(v): return v + 1.1), Color(ink[2], .8 * a))
			fx.ribbon(pts, ws, Color(ink[0] if s else ink[1].lerp(ink[0], .55), .95 * a))
	# and thin threads round about
	for i in 13:
		var g := OrbFX.rnd(w.seed + i * 5)
		TrapFX._arc(fx, c, R * go * (.35 + .64 * g), spin * (1.2 - .3 * g) + i * 2.4, .7 + 1.1 * OrbFX.rnd(w.seed * 3 + i), 1.5, Color(ink[0], .9 * a))
	for i in 12:
		var g := OrbFX.rnd(w.seed + i * 3)
		var p := c + Vector2.from_angle(spin * 1.1 + i * 2.4) * R * go * (.4 + .58 * g)
		if i % 2: TrapFX._leaf(fx, p, spin * 2 + i, 4.4 * a, Color(TrapFX.LEAF[i % 3]))
		else: fx.disc(p, 1.6 * a, Color("#b9a67a"))


# ---- lightning

static func _crown(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, t: float, ink: Array, d: Dictionary) -> void:
	var edge: Color = Effects.rim("lightning") if w.tier > 0 else ink[2]
	var tick := int(t * 20) + int(w.seed)
	var r := _out(w, x / w.open)
	var on: Array = w.met.filter(func(e): return is_instance_valid(e) and e.hp > 0)
	if x < d.blow + .05:
		var n := 15
		var wide := 1.7 + minf(2.2, .3 * on.size())
		var at := func(i: int) -> Vector2: return c + Vector2.from_angle(i * TAU / n) * r * (.95 + .06 * OrbFX.rnd(tick * 3 + i % n))
		fx.ring(c, r * .97, 15, Color(ink[1], .13))
		for i in n:
			fx.zap(at.call(i), at.call(i + 1), wide, tick * 7 + i, ink, edge, false)
			if OrbFX.rnd(tick + i * 5) > .62: fx.zap(at.call(i), at.call(i) + Vector2.from_angle(i * TAU / n + PI + (OrbFX.rnd(tick + i) - .5)) * 24, wide * .6, tick * 5 + i, ink, edge)
		# each one it has touched is part of it
		for e in on:
			var p: Vector2 = e.position
			var u := c.direction_to(p)
			for s in [-.30, .30]: fx.zap(c + u.rotated(s) * r, p + u.rotated(s * 3) * e.r * .7, wide * .8, tick * 11 + int(s * 10), ink, edge, false)
			for i in 4: fx.zap(p + Vector2.from_angle(tick + i * 1.6) * (e.r + 4), p + Vector2.from_angle(tick + i * 1.6 + 1.3) * (e.r + 4), 1.3, tick * 13 + i, ink, edge)
	var s: float = x - d.blow
	if s < 0: return
	for k in w.get("on", []).size():
		var p: Vector2 = w.on[k]
		if s < .34:
			var l := 1 - s / .34
			if s < .07: fx.disc(p, 19, ink[0])
			for i in 8: fx.zap(p, p + Vector2.from_angle(i * TAU / 8 + OrbFX.rnd(tick + i + k * 9) * .6) * (18 + 18 * OrbFX.rnd(tick * 3 + i + k)), 2.6 * l + .4, tick * 17 + i + k * 31, ink, edge)
		elif s < .85:
			# a stray spark now and then
			for i in 2: if OrbFX.rnd(tick * 5 + i + k * 3) > .6: fx.zap(p + Vector2.from_angle(tick * 2.4 + i) * 8, p + Vector2.from_angle(tick * 2.4 + i + .7) * 22, 1.0, tick * 3 + i, ink, edge)


# ---- steel

## A spike: pointed, with its light side and its dark side, and a gold collar at its foot. `at`: its point.
static func _spike(fx: OrbFX, at: Vector2, a: float, s: float, ink: Array, al: float) -> void:
	var d := Vector2.from_angle(a)
	var o := d.orthogonal()
	var foot := at - d * 31 * s
	fx._plain([at + d * 2.4, foot + o * 5.4 * s, foot - d * 8.4 * s, foot - o * 5.4 * s], Color(OUT, al))
	fx._plain([at, foot + o * 3.9 * s, foot], Color(ink[2], al))
	fx._plain([at, foot, foot - o * 3.9 * s], Color(ink[0], al))
	fx._plain([foot + o * 4.4 * s, foot - o * 4.4 * s, foot - o * 3.4 * s - d * 6.8 * s, foot + o * 3.4 * s - d * 6.8 * s], Color(Color(GOLD[1]), al))
	fx.ribbon([foot - o * 4 * s - d * 2 * s, foot + o * 4 * s - d * 2 * s], [.9, .9], Color(Color(GOLD[0]), al))


static func _spikes(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, ink: Array, d: Dictionary) -> void:
	for i in w.spikes.size():
		var s: Dictionary = w.spikes[i]
		var u := Vector2.from_angle(s.a)
		var r := 25 + (R - 25) * (1 - pow(1 - clampf((x - d.go) / (w.open - d.go), 0, 1), 1.7))
		var up := minf(1, x / .12)
		if s.on != null:
			if not is_instance_valid(s.on): continue
			if s.has("tongue") and not s.tongue.hit:
				# (the Seeking rune: it goes on past the edge)
				var g: float = clampf((x - s.tongue.t0) / (RuneData.TONGUE_T * w.pace), 0, 1)
				var to_: Vector2 = s.on.position - c.direction_to(s.on.position) * s.on.r * .3
				_spike(fx, (c + u * R).lerp(to_, g), lerp_angle(s.a, c.angle_to_point(to_), minf(1, g * 2)), 1, ink, 1)
				continue
			# (it goes to whoever it struck, and stays in)
			var foe: Vector2 = s.on.position
			var in_: float = c.distance_to(foe) - s.on.r * .3
			if r >= in_ or x > w.open:
				var v := c.direction_to(foe)
				var al := 1 - smoothstep(.95, 1.2, x)
				if al > 0: _spike(fx, foe - v * s.on.r * .3, v.angle(), 1, ink, al)
				else: _dust(fx, foe - v * 16, x - 1.2, w.seed + i)
				if x < w.open + .2: fx.bits(foe, clampf((x - w.open + .1) / .3, 0, 1), 7, 30, 2.4, ink, {"seed": w.seed + i, "ang": v.angle() + PI}, .9, 2.6, false)
				continue
			_spike(fx, c + u.slerp(c.direction_to(foe), clampf((x - d.go) * 6, 0, 1)) * r, s.a, up, ink, 1)
			continue
		var out := c + u * r
		if s.to == null or not is_instance_valid(s.to):
			var al := 1 - smoothstep(d.turn, d.turn + .25, x)
			if al > 0: _spike(fx, out, s.a, up, ink, al)
			continue
		var to: Vector2 = s.to.position
		var way := out.direction_to(to)
		if x < s.at:
			# it slows, turns on its own middle, and goes
			var q := smoothstep(w.open, d.turn + .10, x)
			var go := pow(clampf((x - d.turn - .06) / maxf(.05, s.at - d.turn - .06), 0, 1), 2.2)
			var a := lerp_angle(s.a, s.a + angle_difference(s.a, way.angle()), q)
			var mid := (out - u * 15).lerp(to - way * (s.to.r * .3 + 15), go)
			if go > .1: fx.ribbon([mid, mid - way * 30 * go], [2.2, 0.0], Color(ink[0], .5))
			_spike(fx, mid + Vector2.from_angle(a) * 15, a, up, ink, 1)
		else:
			var al := 1 - smoothstep(s.at + .22, s.at + .42, x)
			if al > 0: _spike(fx, to - way * s.to.r * .3, way.angle(), 1, ink, al)
			else: _dust(fx, to - way * 16, x - s.at - .42, w.seed + i)
			fx.bits(to, clampf((x - s.at) / .3, 0, 1), 6, 34, 2.4, ink, {"seed": w.seed + i, "ang": way.angle() + PI}, 1.1, 2.6, false)


## What is left of a spike: it goes back to nothing in sparkles.
static func _dust(fx: OrbFX, p: Vector2, s: float, sd: int) -> void:
	if s < 0 or s > .32: return
	for i in 6: fx.disc(p + Vector2(OrbFX.rnd(sd + i) - .5, OrbFX.rnd(sd * 3 + i) - .5) * 30 + Vector2(0, -20 * s), 1.6 * (1 - s / .32), Color(GOLD[i % 2]))


# ---- frost

static func _coffins(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, ink: Array) -> void:
	# splinters run out over the ground
	var g := clampf(x / w.open, 0, 1)
	var al := 1 - smoothstep(w.open + .02, w.open + .30, x)
	if al > 0:
		for i in 26:
			var u := Vector2.from_angle(i * TAU / 26 + OrbFX.rnd(w.seed + i) * .15)
			var r := R * (1 - pow(1 - g, 1.7)) * (.86 + .13 * OrbFX.rnd(w.seed * 3 + i))
			_shard(fx, c + u * r, u.angle(), (13 + 9 * OrbFX.rnd(w.seed * 5 + i)) * minf(1, g * 2), 3.4, ink, al)
	for q in w.ice:
		if q.has("gone"): continue
		_coffin(fx, q.at, q.r, clampf((x - q.from) / .16, 0, 1), c.direction_to(q.at).angle(), clampf((x - q.till + .42) / .42, 0, 1), int(q.at.x) + w.seed, ink)
	for b in w.bursts:
		var s: float = (x - b[1]) / .7
		if s >= 1: continue
		if s < .12:
			for i in 9: _shard(fx, b[0] + Vector2.from_angle(i * TAU / 9 + b[1]) * 15, i * TAU / 9 + b[1], 24, 6, [ink[0], ink[0], ink[1]], 1)
		for i in 22:
			var a: float = i * TAU / 22 + OrbFX.rnd(w.seed + i) * .3
			var far := 12 + 46 * (.4 + .6 * OrbFX.rnd(w.seed * 3 + i)) * (1 - pow(1 - s, 2.4))
			_shard(fx, b[0] + Vector2.from_angle(a) * far, a + s * 3 * (1 if i % 2 else -1), 8.5 * (1 - s * s), 2.6 * (1 - s * s), ink, 1)


## A splinter of ice, `L` long, pointing out.
static func _shard(fx: OrbFX, p: Vector2, a: float, L: float, wide: float, ink: Array, al: float) -> void:
	if L < 1: return
	var d := Vector2.from_angle(a)
	var o := d.orthogonal()
	fx._plain([p + d * (L * .6 + 1.4), p + o * (wide + 1.3), p - d * (L * .5 + 1.2), p - o * (wide + 1.3)], Color(Color("#2c5a80"), al))
	fx._plain([p + d * L * .6, p + o * wide, p - d * L * .5], Color(ink[1], al))
	fx._plain([p + d * L * .6, p - d * L * .5, p - o * wide], Color(ink[0], al))


## The block somebody is shut in: seen through, with splinters at its corners. `crack`: how near it is to bursting.
static func _coffin(fx: OrbFX, at: Vector2, r: float, k: float, a: float, crack: float, sd: int, ink: Array) -> void:
	var g := k + .18 * sin(PI * k)
	var p := func(x: float, y: float) -> Vector2: return at + Vector2(x, y).rotated(a) * (r + 7) * g + (Vector2(sin(sd + crack * 60), cos(crack * 70)) * 1.3 * crack)
	for q: Array in [[-1.0, -.8, 2.5], [-.9, .85, -2.4], [1.0, -.75, -.7], [1.1, .7, .7], [.1, 1.0, 1.5], [0.0, -1.0, -1.6]]:
		_shard(fx, p.call(q[0], q[1]), a + q[2], (13 + 5 * OrbFX.rnd(sd + int(q[2] * 10))) * g, 4.2 * g, ink, 1)
	var hexa := [p.call(-1.45, -.50), p.call(-.85, -.95), p.call(.95, -.90), p.call(1.65, 0.0), p.call(.95, .90), p.call(-.85, .95), p.call(-1.45, .50)]
	_fill(fx, at, hexa, Color(ink[1], .62))
	fx._plain([p.call(-.85, -.95), p.call(.95, -.90), p.call(.62, -.40), p.call(-.62, -.45)], Color(ink[0], .72))
	fx._plain([p.call(.95, .90), p.call(-.85, .95), p.call(-.62, .45), p.call(.62, .40)], Color(ink[2], .62))
	fx._plain([p.call(.95, -.90), p.call(1.65, 0.0), p.call(.95, .90), p.call(.62, 0.0)], Color(ink[0], .35))
	fx.ribbon([p.call(-.45, .28), p.call(.38, -.30)], [1.6, .4], Color(ink[0], .95))
	_rim(fx, hexa, 1.1, Color("#2c5a80"))
	if crack > 0:
		for i in 5: fx.crack(at, a + sd + i * TAU / 5, (r + 9) * crack, 1.9, Color(1, 1, 1, .95), i + sd % 7)

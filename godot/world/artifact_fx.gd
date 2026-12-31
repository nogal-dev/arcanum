class_name ArtifactFX
## What is seen when an artifact does its work (v0.192, docs/gremios.md), after the owner's own drawings of nine of them, painted with OrbFX.
## Artifacts.acts says what is going on: {k, t (when it began), life, ...}; the plumb line (Artifacts.anchor), the knot and whoever is dazed say it themselves.
## `ground`: under everybody; `top`: over them.

const S := 48.0
const ROPE := ["#ecd9ae", "#cbb07e", "#9a7b4c", "#2b1f12"]
const MANA := ["#ffffff", "#d6ecff", "#8fc0ff", "#4a63c4"]
const ICE := ["#f2fbff", "#cfeeff", "#8fd0f5", "#5aa2d8"]
const COLD := Color("#1f4668")
const SOIL := ["#8a734c", "#7a6440", "#6b5638", "#4a3b22", "#33290f"]
const DUST := ["#b9a98c", "#cfc09e"]
const AIR := ["#ffffff", "#eef6fb", "#7fa0ad"]
const LEAF := ["#8fae4e", "#b9a24a", "#6f8f3c"]
const STONE := ["#aaa597", "#8d887c", "#5e5a52", "#1e1a14"]

static var _dazes := {}      # (whoever has lost you: [since when, when it woke, or -1, where, how big])


static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, x)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _dot(fx: OrbFX, p: Vector2, r: float, c: Color) -> void: if r > .3: fx.disc(p, r, c)
static func C(s: String, a := 1.0) -> Color: return Color(s, a)
## A soft-ended ribbon with its edge.
static func _band(fx: OrbFX, pts: Array, wide: Callable, c: Color, edge: Color, more := 1.4) -> void:
	var n := pts.size()
	var ws := range(n).map(func(i): return wide.call(i / float(n - 1)))
	fx.ribbon(pts, ws.map(func(x): return x + more if x > .15 else 0.0), edge)
	fx.ribbon(pts, ws, c)
static func _blob(fx: OrbFX, p: Vector2, r: float, sd: int, c: Color, edge := Color(0, 0, 0, 0)) -> void:
	if r < .5: return
	var out := range(7).map(func(i): return p + _dir(i * TAU / 7 + sd) * r * (.8 + .35 * rnd(sd * 5 + i)))
	for i in 7:
		if edge.a > 0: fx._plain([p, p + (out[i] - p) * (1 + 1.3 / r), p + (out[(i + 1) % 7] - p) * (1 + 1.3 / r)], edge)
	for i in 7: fx._plain([p, out[i], out[(i + 1) % 7]], c)


## Where it hangs from your belt, in the world.
static func hip() -> Vector2:
	var P: Player = Run.P
	return P._belt.global_transform * ArtifactArt.hook() if P._belt != null and P.is_inside_tree() else P.position


static func ground(fx: OrbFX, t: float) -> void:
	if not Artifacts.anchor.is_empty(): fx.lines(_pit.bind(fx, Artifacts.anchor))
	if Artifacts.still(): fx.lines(_threads.bind(fx, t))
	for q in Artifacts.acts:
		var s: float = Run.time - q.t
		if s < 0: continue
		match q.k:
			"rope": fx.lines(_furrow.bind(fx, q, s))
			"breath": fx.lines(_wisps.bind(fx, q, s / q.life))
			"step": fx.lines(_press.bind(fx, q, s / q.life))


static func top(fx: OrbFX, t: float) -> void:
	if not Artifacts.anchor.is_empty(): fx.lines(_plumb.bind(fx, Artifacts.anchor))
	if Artifacts.still(): fx.lines(_ties.bind(fx, t))
	for q in Artifacts.acts:
		var s: float = Run.time - q.t
		if s < 0: continue
		match q.k:
			"rope": fx.lines(_hauls.bind(fx, q, s))
			"coil": fx.lines(_coils.bind(fx, s))
			"loose": fx.lines(_loose.bind(fx, q, s / q.life))
			"ice": fx.lines(_climbs.bind(fx, q, s))
			"breath": fx.lines(_breath.bind(fx, q, s / q.life))
			"toll": fx.lines(_toll.bind(fx, q, s / q.life))
			"vapour": fx.lines(_vapour.bind(fx, q, s))
			"sea": fx.lines(_sea.bind(fx, s))
	_lost(fx, t)


## What goes over you: the rope round your waist, the frost that takes hold of you for an instant.
static func over(fx: OrbFX) -> void:
	for q in Artifacts.acts:
		var s: float = Run.time - q.t
		if s < 0: continue
		if q.k == "rope": fx.lines(_waist.bind(fx, s))
		elif q.k == "vapour": fx.lines(_rime.bind(fx, q, s))


# ---- Halla's rope

static func _rope(fx: OrbFX, pts: Array, w: float, knots := []) -> void:
	if pts.size() < 2: return
	fx.ribbon(pts.map(func(p): return p + Vector2(1.6, 2.8)), pts.map(func(_p): return w), Color(.05, .04, .02, .28))
	fx.ribbon(pts, pts.map(func(_p): return w + 1.4), C(ROPE[3]))
	fx.ribbon(pts, pts.map(func(_p): return w), C(ROPE[1]))
	fx.ribbon(pts.map(func(p): return p + Vector2(-.4, -.7)), pts.map(func(_p): return w * .42), C(ROPE[0]))
	var run := 0.0
	var next := 2.0
	var kn := knots.duplicate()
	for i in range(1, pts.size()):
		var a: Vector2 = pts[i - 1]
		var L := a.distance_to(pts[i])
		var d := a.direction_to(pts[i])
		while next < run + L:
			var p := a + d * (next - run)
			var o := d.rotated(1.05) * w * .85
			fx.ribbon([p - o, p + o], [.5, .5], C(ROPE[2]))
			next += 4.4
		while not kn.is_empty() and kn[0] < run + L:
			_knob(fx, a + d * maxf(0, kn.pop_front() - run), w * 1.75, d.angle())
		run += L
static func _knob(fx: OrbFX, p: Vector2, r: float, a: float) -> void:
	_dot(fx, p, r + 1.4, C(ROPE[3]))
	_dot(fx, p, r, C(ROPE[1]))
	_dot(fx, p - Vector2(.15, .25) * r, r * .6, C(ROPE[0]))
	for m: float in [-.4, .3]: fx.ribbon([p + Vector2(m - .2, -.75).rotated(a) * r, p + Vector2(m + .15, 0).rotated(a) * r, p + Vector2(m - .1, .75).rotated(a) * r], [.4, .6, .4], C(ROPE[2]))


## What your feet leave on the ground, and the dust.
static func _furrow(fx: OrbFX, q: Dictionary, s: float) -> void:
	var d := ArtifactData.ROPE
	var k := eio(seg(s, d.goes, d.there))
	var al := 1 - seg(s, d.there + .7, d.there + 1.4)
	if k <= .03 or al <= 0: return
	var u: Vector2 = q.from.direction_to(q.to)
	var o := u.orthogonal()
	var p: Vector2 = q.from.lerp(q.to, k)
	for m: float in [-6.2, 6.2]:
		var pts := range(16).map(func(i): return q.from.lerp(p, i / 15.0) + o * (m + sin(i * 1.4 + m)))
		fx.ribbon(pts, range(16).map(func(i): return 2.2 * lens(.05 + .9 * i / 15.0)), C(SOIL[3], .42 * al))
	for i in 18:
		var t0: float = d.goes + .03 + i * .0165
		var e := seg(s, t0, t0 + .55)
		if e <= 0 or e >= 1: continue
		var c: Vector2 = q.from.lerp(q.to, eio(seg(t0, d.goes, d.there))) + o * (1 if i % 2 else -1) * (8 + 14 * eo(e) * (.5 + rnd(i))) - u * 5 * eo(e)
		_dot(fx, c, (2.6 + 4.4 * rnd(i + 3) + 2.4 * eo(e)) * (1 - e * e), C(DUST[i % 2], .7))


## Its end flies ahead and bites the ground, goes tight, hauls you out by the waist and comes back to you.
static func _hauls(fx: OrbFX, q: Dictionary, s: float) -> void:
	var d := ArtifactData.ROPE
	var p := Run.P.position
	var out := eo(seg(s, .02, d.bites))
	var back := eio(seg(s, d.there + .12, d.there + .55))
	var tip: Vector2 = p.lerp(q.bite, out).lerp(p, back)
	var far := p.distance_to(tip)
	var bit := eo(seg(s, d.bites - .03, d.bites + .07))
	var al := 1 - seg(s, d.there + .7, d.there + 1.4)
	if out > 0 and back < 1 and far > 8:
		var slack := ((1 - seg(s, d.bites - .03, d.goes + .02)) * .35 + .2 * seg(s, d.there - .05, d.there + .1) * (1 - back)) * minf(1, far / 77) * S
		var o := p.direction_to(tip).orthogonal()
		var pts := range(31).map(func(i):
			var u: float = i / 30.0
			return p.lerp(tip, u) + o * (slack * sin(u * TAU * (.9 if back > 0 else 1.4) + s * 9) * lens(u) + (.6 * sin(u * 40 + s * 90) if slack < 1 else 0.0)))
		var kn := []
		for i in 11: if far - 4 - i * 21 > 12: kn.push_front(far - 4 - i * 21)
		_rope(fx, pts, 2.1, kn)
		_knob(fx, tip, 5.4, .3)
	if bit > 0 and al > 0:
		for i in 8: _blob(fx, q.bite + _dir(-2.2 + i * .68 + .4 * rnd(i + 1)) * (7 + 7 * rnd(i)), (1.6 + 2.8 * rnd(i + 3)) * bit * al, i, C(SOIL[2 if i % 2 else 0]), C(SOIL[4]))
		var u := seg(s, d.bites, d.bites + .4)
		if u < 1: for i in 9: _blob(fx, q.bite + _dir(i * .7) * (9.6 + 19 * eo(u) * (.5 + .6 * rnd(i))), 2.2 * (1 - u) * (.6 + .7 * rnd(i + 5)), i, C(SOIL[2]), C(ROPE[3]))
## Round your waist, and then down to your belt.
static func _waist(fx: OrbFX, s: float) -> void:
	var d := ArtifactData.ROPE
	var p := Run.P.position
	var tight := eo(seg(s, .04, d.bites))
	var slips := eio(seg(s, d.waist, d.waist + .35))
	if tight <= 0: return
	var a := Run.P.facing() - PI / 2
	var c := hip()
	var pts := range(35).map(func(i):
		var b: float = .2 + i / 34.0 * TAU
		var round_ := p + Vector2(4 * tight + cos(b) * lerpf(30, 13, tight), sin(b) * lerpf(30, 21, tight)).rotated(a)
		return round_.lerp(c + _dir(b) * 4.2, slips))
	# (not over your head)
	var run := []
	for q in pts:
		if slips < .3 and q.distance_to(p) < 12.5:
			_rope(fx, run, 1.5)
			run = []
		else: run.append(q)
	_rope(fx, run, 1.5)


## Once you have rested it is wound up again.
static func _coils(fx: OrbFX, s: float) -> void:
	var h := hip()
	var k := eio(seg(s, .1, .95))
	var tail := 1 - k
	if tail > .04: _rope(fx, range(28).map(func(i):
		var u: float = i / 27.0
		return h + Vector2(-82 * u * tail, 6 + 26 * u * tail + 6 * sin(u * 9 + s * 3) * tail * u)), 1.4, [14, 30, 46, 62, 78])
	for j in 1 + int(k * 2.99): _rope(fx, range(17).map(func(i): return h + _dir(i / 16.0 * TAU + k * 5) * (4.8 - 1.7 * j)), 1.0)
	var e := seg(s, .95, 1.45)
	if e > 0 and e < 1: for i in 7:
		var b := _dir(i * TAU / 7 + .3)
		_band(fx, [h + b * (8 + 4.8 * eo(e)), h + b * (8 + 10 * eo(e)), h + b * (8 + 15 * eo(e))], func(u): return 2.1 * lens(.1 + .8 * u) * (1 - e * e), C("#fff3cf" if i % 2 else "#ffd76a"), C("#8a5a1c", 1 - seg(e, .7, 1)), 1.0)


# ---- the knot: threads of mana, one drawing for every size

static func _thrown() -> Array: return Run.PR.filter(func(p): return Run.P.position.distance_squared_to(Vector2(p.x, p.y)) < 900 * 900)
static func _thrown_many() -> bool: return Run.PR.size() > 14
static func _threads(fx: OrbFX, t: float) -> void:
	var s: float = ArtifactData.KNOT_FOR - Artifacts.tied
	var i := 0
	for p in _thrown():
		i += 1
		var c := Vector2(p.x, p.y)
		var r: float = maxf(p.r, 4)
		var k := eo(seg(s, 0, .24))
		for j in 2 if _thrown_many() else 4: _dot(fx, c, (r * 1.3 + 2) * (1 + .22 * j) * k, C("#86baff", .11 + .03 * sin(t * 5 + i)))
		var gone := seg(s, .05, .32)
		if gone >= 1: continue
		var f := hip()
		var z := f.lerp(c, eo(seg(s, 0, .14)))
		var a := f.lerp(z, eio(gone))
		var o := a.direction_to(z).orthogonal() * (1 if i % 2 else -1)
		var pts := range(15).map(func(n):
			var u: float = n / 14.0
			return a.lerp(z, u) + o * lens(u) * (9 + 3 * (i % 4)) * (1 - gone))
		_band(fx, pts, func(u): return 1.4 * (.35 + .65 * u), C(MANA[1]), C(MANA[3]), 1.1)
		_dot(fx, z, 5 * (1 - gone), C(MANA[1]))


static func _loop(p: Vector2, R: float, turn: float, u: float) -> Vector2:
	var a := u * TAU      # (a real one, of three loops)
	return p + Vector2(sin(a) + 2 * sin(2 * a), cos(a) - 2 * cos(2 * a)).rotated(turn) * R / 3
static func _ties(fx: OrbFX, t: float) -> void:
	var s: float = ArtifactData.KNOT_FOR - Artifacts.tied
	var warn := pow(seg(s, ArtifactData.KNOT_FOR - .5, ArtifactData.KNOT_FOR - .08), 2)
	var blink := 0 if warn < .02 else 1 if sin(t * 38) > 0 else -1
	var ink: Array = MANA if blink == 0 else ["#ffffff", "#ffffff", "#e4f1ff", "#5f7fe8"] if blink > 0 else ["#9cc4ff", "#4f86f5", "#2f5fdc", "#1e2f8c"]
	var all := _thrown()
	var many := all.size() > 14
	var n := 27 if many else 48
	var coats := [[1.0, 1.2, C(ink[3])], [1.0, 0.0, C(ink[2])], [.62, 0.0, C(ink[1])], [.26, 0.0, C(ink[0])]]
	if many: coats = [coats[0], coats[1], [.45, 0.0, C(ink[0])]]
	for j in all.size():
		var r: float = maxf(all[j].r, 4)
		var k := eo(seg(s, j % 6 * .015, .24 + j % 6 * .015))
		if k <= 0: continue
		var be := .5 + .5 * sin(t * 5 + j * 1.7)
		var p := Vector2(all[j].x, all[j].y) + Vector2(0, (1 + .13 * r) * warn * sin(t * 62 + j))
		var R := (r * 1.3 + 2.2) * (1 + .03 * be + .6 * (1 - k) + .17 * warn)
		var turn := j + t * .9 + 2.4 * (1 - k)
		var w := .4 + .07 * r
		var on := maxi(3, int(n * minf(1, k * 1.25)))
		var arc := func(a: float, b: float, m: int) -> void:
			var pts := range(m + 1).map(func(i): return _loop(p, R, turn, lerpf(a, b, i / float(m))))
			var side := fx._sides(pts)
			var wide := range(pts.size()).map(func(_i): return w)
			for z: Array in coats: fx._band(pts, side, wide, z[0], z[1], z[2])
		arc.call(0.0, float(on) / n, on)
		if k > .75 and not many: for m in 2:      # (two loose ends that stir: it is tied)
			var c := _loop(p, R * .97, turn, 1 / 6.0)
			var d := p.direction_to(c).angle() + (.5 if m else -.55) + .2 * sin(t * 4.3 + m * 2 + j)
			var l := r * (1.05 if m else .6) + 4
			_band(fx, range(8).map(func(i): return c + _dir(d + (.75 if m else -.9) * pow(i / 7.0, 2)) * l * i / 7.0), func(u): return w * (.85 - .6 * u), C(ink[1]), C(ink[3]), 1.1)
		if on == n: for i in 3: arc.call((i + .75) / 3 - .06, (i + .75) / 3 + .06, 3 if many else 5)


## It comes undone: each thing goes on its way, and the thread breaks into sparks.
static func _loose(fx: OrbFX, q: Dictionary, x: float) -> void:
	for j in q.all.size():
		var p: Vector2 = q.all[j][0]
		var r: float = q.all[j][1]
		for i in 10:
			var a := i * TAU / 10 + rnd(i + j)
			_dot(fx, p + _dir(a) * (r * 1.2 + (2.4 + 14 * rnd(i * 3 + j)) * eo(x)), (.9 + (.13 * r + 1) * rnd(i + 5)) * (1 - x * x), C(MANA[i % 3]))


# ---- the frost heart: the ice climbs over whoever hit you, from the side that touched you

static func _climbs(fx: OrbFX, q: Dictionary, s: float) -> void:
	if not is_instance_valid(q.e): return
	var e: Enemy = q.e
	var held: bool = e.hp > 0 and e.frozen > 0
	if held:
		q.p = e.position
		q.over = s
	var p: Vector2 = q.p
	var R: float = q.r
	var a: float = q.a
	var j := seg(s, 0, .3)
	if j < 1: for i in 9:      # (the cold jumps from your chest to what has touched you)
		var u := .45 + .55 * clampf(j * 1.6 - i * .06, 0, 1)
		var c: Vector2 = q.by.lerp(p + _dir(a) * R * .6, u) + _dir(a + PI / 2) * 7.7 * sin(i * 2.3)
		_shard(fx, c, a + PI, 7.0 * lens(u * .9 + .05), i)
	if held:
		var k := seg(s, .04, .38)
		var edge := R * (1.25 - 2.6 * k)
		for i in 10:
			var side: float = (i - 3) * .46 + .34 * (rnd(i + 2) - .5) if i < 7 else [2.5, -2.35, 3.0][i - 7]
			var z := eo((R * cos(side) * .85 - edge) / (R * .45))
			if z < .1: continue
			var l := R * (.2 + .5 * maxf(0, cos(side)) * pow(rnd(i * 3 + 1), 1.3)) * z
			var w := R * (.12 + .1 * rnd(i + 4)) * z
			var c := p + _dir(a + side) * R * (.8 + .12 * rnd(i))
			var d := _dir(a + side)
			var o := d.orthogonal()
			fx._plain([c - d * (l * .4 + 1.4) - o * (w + 1.4), c + d * l * .3 - o * (w * .8 + 1.4), c + d * (l + 1.8), c + d * l * .3 + o * (w * .8 + 1.4), c - d * (l * .4 + 1.4) + o * (w + 1.4)], COLD)
			fx._plain([c - d * l * .4 - o * w, c + d * l * .3 - o * w * .8, c + d * l, c - d * l * .4], C(ICE[i % 2]))
			fx._plain([c - d * l * .4 + o * w, c + d * l * .3 + o * w * .8, c + d * l, c - d * l * .4], C(ICE[2 + (1 if i % 3 == 0 else 0)]))
		var cr := 1 - seg(e.frozen, .05, .45)
		if cr > 0: for i in 4:
			var from := p + _dir(a) * R * .35
			var to: Vector2 = p + _dir(a + [2.7, -2.35, 1.25, -1.1][i]) * R * .75
			var g := eo(cr * 1.7 - [.2, .1, 0.0, .25][i])
			if g > .03: fx.ribbon(range(6).map(func(n): return from.lerp(to, g * n / 5.0) + from.direction_to(to).orthogonal() * (rnd(i * 7 + n) - .5) * 5 * lens(n / 5.0)), [1.3, 1.2, 1.1, .9, .6, .2], C("#173a5c"))
		return
	var x: float = (s - float(q.get("over", s))) / .55
	if not q.has("over") or x >= 1: return
	for i in 15:
		var b: float = a + (PI + (rnd(i) - .5) * 3.4 if i % 3 else (rnd(i) - .5) * 3)
		_shard(fx, p + _dir(b) * R * (.35 + .5 * rnd(i * 5) + (2.1 if i % 3 else .9) * eo(x) * (.15 + .85 * rnd(i * 2))), b + x * 5 * (1 if i % 2 else -1), R * .34 * (1 - x * x) * (.4 + .8 * rnd(i + 7)), i)
static func _shard(fx: OrbFX, p: Vector2, a: float, r: float, i: int) -> void:
	if r < .6: return
	for z: Array in [[r + 1.4, COLD], [r, C(ICE[i % 4])]]: fx._plain([p + _dir(a) * z[0], p + _dir(a + 1.4) * z[0] * .5, p + _dir(a + 2.9) * z[0] * .9, p + _dir(a - 2.1) * z[0] * .55], z[1])


# ---- the pocket bellows

static func _reach(q: Dictionary, x: float) -> float: return lerpf(19, q.R, eo(x))
static func _wisps(fx: OrbFX, q: Dictionary, x: float) -> void:
	var u := minf(1, x * 1.2)
	for i in 9:
		var a: float = q.a + i * TAU / 9 + .35 * rnd(i)
		var c: Vector2 = q.p + _dir(a) * _reach(q, x) * (.62 + .3 * rnd(i * 3))
		var w := (.55 + .8 * rnd(i + 4)) * (.5 + .5 * eo(u)) * S
		for n in 6: _dot(fx, c + _dir(a + PI / 2) * (rnd(n + i * 7) - .5) * .62 * w + _dir(a) * (rnd(n * 3 + i) - .5) * .3 * w, (.06 + .08 * rnd(n + i * 2)) * w * (1 - pow(seg(u, .3 + .3 * rnd(n), 1), 1.4)), C(DUST[n % 2], .8))
static func _breath(fx: OrbFX, q: Dictionary, x: float) -> void:
	var r := _reach(q, x)
	var thin := 1 - pow(minf(1, x * 1.15), 3)
	var al := .9 * (1 - seg(x, .5, .8))
	if al > 0: for i in 19:
		var a: float = q.a + i * TAU / 19 + .26 * (rnd(i + 9) - .5)
		var far := r * (.7 + .3 * rnd(i + 7))
		var l := (.55 + .75 * rnd(i + 3)) * (.45 + .55 * lens(x * 1.1)) * (1 - seg(x, .5, .85)) * S
		var b := .13 * (1 if rnd(i + 2) < .5 else -1)
		var near := maxf(15, far - l * (1 - .8 * seg(x, .55, .9)))
		var pts := range(12).map(func(n): return q.p + _dir(a + b * pow(n / 11.0, 2)) * lerpf(near, far, n / 11.0))
		if i % 6 == 2:      # (some of them end in a curl)
			var d: float = a + b + 1.35 * signf(b)
			var c: Vector2 = pts[-1] + _dir(d) * 9
			for n in range(1, 10): pts.append(c + _dir(d + PI + signf(b) * n / 9.0 * 2.2) * 9 * (1 - n / 9.0 * .45))
		_band(fx, pts, func(u): return (2.8 + (i % 2)) * thin * pow(u, .9) * sqrt(minf(1, (1 - u) * 4.5)), C(AIR[0 if i % 3 else 1], al), C(AIR[2], al))
	if not q.leaves: return
	var lies := 1 - seg(x, .72, 1)
	for i in 9:
		var a: float = q.a + i * TAU / 9 + .6 * rnd(i + 4) + .3 * eo(x)
		var p: Vector2 = q.p + _dir(a) * (19 + (q.R - 24) * (.45 + .5 * rnd(i + 9)) * eo(x * 1.2))
		var g := a + 7 * eo(x) * (1 if i % 2 else -1)
		var z := 4.0 * (.7 + .6 * rnd(i)) * lies
		for k: Array in [[z + 1.2, C("#2c3a18")], [z, C(LEAF[i % 3])]]: fx._plain([p + _dir(g) * k[0], p + _dir(g + 1.4) * k[0] * .45, p - _dir(g) * k[0], p + _dir(g - 1.4) * k[0] * .45], k[1])


# ---- the hand bell

static func _toll(fx: OrbFX, q: Dictionary, x: float) -> void:
	var c := Color(MagicData.ELEMENTS[q.el].c) if q.el != "" else C("#ffd06a")
	for i in range(2, -1, -1):
		var u := x * 1.15 - i * .13
		if u <= 0 or u >= 1: continue
		var r: float = q.R * eo(u)
		var w := (4.4 - i) * (1 - u * u * u) * minf(1, .4 + r / 144)
		if r < 10 or w < 1: continue
		var al := .72 * (1 - u * u * u)
		var n := 97
		var pts := range(n).map(func(k): return q.p + _dir(k * TAU / (n - 1)) * (r - w + minf(.9, r / 260) * sin(k * TAU / (n - 1) * 14 + Run.time * 40 + i)))
		_band(fx, pts, func(_u): return w, Color(c.lightened(.25), al), Color(c.darkened(.65), al))
		fx.ribbon(pts, pts.map(func(_p): return w * .4), Color(c.lightened(.75), al))


## Marks that go round the head of whoever has lost you, for whatever reason.
static func _lost(fx: OrbFX, t: float) -> void:
	for e: Enemy in Run.E: if e.has_meta("dazed") and e.hp > 0 and not (_dazes.has(e) and _dazes[e][1] < 0): _dazes[e] = [t, -1.0, e.position, e.r]
	for e in _dazes.keys():
		var q: Array = _dazes[e]
		if is_instance_valid(e) and e.hp > 0:
			q[2] = e.position
			if not e.has_meta("dazed") and q[1] < 0: q[1] = t
		elif q[1] < 0: q[1] = t
		if q[1] >= 0 and t - q[1] > .28 or t < q[0]:
			_dazes.erase(e)
			continue
		if q[2].distance_squared_to(Run.P.position) < 900 * 900: fx.lines(_marks.bind(fx, q, t))
static func _marks(fx: OrbFX, q: Array, t: float) -> void:
	var k := eo(seg(t - q[0], .08, .35))
	var b: float = (t - q[1]) / .28 if q[1] >= 0 else 0.0
	if k <= .02 or b > .8: return
	var R: float = (q[3] * .92 + 2.4) * (1 + .35 * eo(b))
	var al := 1 - seg(b, .1, .8)
	for i in 3:
		var a: float = t * 4.2 + i * TAU / 3
		var l := (1.15 + .25 * sin(t * 5 + i * 2)) * k
		_band(fx, range(11).map(func(n): return q[2] + _dir(a - l * n / 10.0) * R * (1 - .028 * n)), func(u): return 2.4 * k * (1 - .4 * b) * pow(1 - u, .8) * minf(1, u * 8 + .35), C("#fff3cf" if i else "#ffe08a", al), C("#5a4420", al))
		_dot(fx, q[2] + _dir(a + .34) * R, 1.7 * k * al, C("#fff8e4", al))


# ---- the warm stone: frost touches you, and is breath

static func _vapour(fx: OrbFX, q: Dictionary, s: float) -> void:
	var p := Run.P.position
	var e := seg(s, .1, 1.0)
	if e <= 0: return
	for pass_ in 2: for i in 4:
		var u := clampf(e * 1.15 - .06 * i, 0, 1)
		if u <= 0: continue
		var m: float = [.95, 1.15, .8, 1.0][i]
		var c: Vector2 = p + _dir(q.a + [-1.25, -.35, .55, 1.35][i] + .35 * u * (1 if i % 2 else -1)) * (17 + 24 * eo(u) * m)
		for n in 9:      # (it doesn't fade: it comes apart)
			var z := (2.4 + 3.6 * eo(u * 2)) * (.65 + .6 * rnd(n + i * 3)) * (1 - pow(seg(u, .3 + .25 * rnd(n * 3 + i), 1), 1.5)) * m
			if z > .5: _dot(fx, c + _dir(n * 2.4 + i) * (2 + 6.4 * eo(u)) * sqrt(n / 9.0) * 1.7 * m, z + (1.1 if pass_ == 0 else 0.0), C("#a9bcc6" if pass_ == 0 else "#f4f9fb"))
static func _rime(fx: OrbFX, q: Dictionary, s: float) -> void:
	var up := eo(seg(s, 0, .1))
	var melts := seg(s, .1, .36)
	if melts < 1: for i in 6:
		var b: float = q.a - 1.2 + i * .47 + .3 * (rnd(i) - .5)
		_shard(fx, Run.P.position + _dir(b) * 14, b, 7 * up * (1 - eio(melts * 1.7 - .1 * i)), i % 3)


# ---- the plumb line

static func _pit(fx: OrbFX, w: Dictionary) -> void:
	var d := ArtifactData.PLUMB
	if w.s < d.falls: return
	var r: float = w.s - w.ends if w.ends >= 0 else 0.0
	var k := 1 - eio(seg(r, d.rises * .7, d.shuts))
	if k <= .03: return
	var g: Vector2 = w.at
	# the furrow behind it closes by its tail
	var L: Array = w.trail
	if L.size() > 1:
		var pts := L.map(func(q): return q[0])
		var n := pts.size()
		for z: Array in [[7.9, 4], [6.9, 1], [4.8, 3], [2.4, 2]]: fx.ribbon(pts, range(n).map(func(i): return z[0] * sqrt(i / float(n - 1)) * k), C(SOIL[z[1]]))
	# cracks where it fell
	var al: float = (1 - seg(w.s, d.falls + .5, d.falls + 1.0) if w.from.distance_to(g) > 8 else 1.0) * k
	if al > 0: for i in 5:
		var a := i * TAU / 5 + .8 * rnd(i + 3)
		var l: float = (6.2 + 7.2 * rnd(i * 2 + 1)) * eo(seg(w.s, d.falls, d.falls + .09))
		var m: Vector2 = w.from + _dir(a) * (6.2 + l * .55)
		fx.ribbon([w.from + _dir(a) * 5, m, m + _dir(a + .5) * l * .6], [1.6, .9, .1], C(SOIL[4], al))
		fx.ribbon([m, m + _dir(a - .45) * l * .4], [.8, .1], C(SOIL[4], al))
	for i in 11: _blob(fx, g + _dir(i * TAU / 11 + .3 * rnd(i + 2)) * (8.9 + 1.2 * rnd(i)) * k, (2.6 + 1.4 * rnd(i * 3)) * (.3 + .7 * k), i, C(SOIL[1 if i % 3 else 0]), C(SOIL[4]))
	_blob(fx, g, 8.4 * k, 4, C(SOIL[4]))
	_blob(fx, g + Vector2(1.2, 1.5), 6.5 * k, 7, C(SOIL[3]))


static func _plumb(fx: OrbFX, w: Dictionary) -> void:
	var d := ArtifactData.PLUMB
	var s: float = w.s
	var r: float = s - w.ends if w.ends >= 0 else -1.0
	var dn := seg(s, 0, d.falls)
	var up := seg(r, .04, .04 + d.rises)
	if up >= 1: return
	var on := eo(dn) * (1 - eio(up))
	var hz := 1.1 * lens(.12 + .88 * dn) if dn < 1 else .75 * lens(up)
	var h := hip()
	var g: Vector2 = h.lerp(w.at, on)
	var p := g - Vector2(0, 7.7 * hz)
	var K := (.72 + .6 * on) * (1 + .34 * hz) * 5.9
	_dot(fx, g + Vector2(1.4 + 7.7 * hz, 1.4 + 9.6 * hz), K * (1 - .15 * hz), Color(.05, .04, .02, .34))
	# the stone, with the hole through it
	for z: Array in [[1.0, 1.4, "#17110d", 0.0], [1.0, 0.0, STONE[2], 0.0], [.8, 0.0, STONE[1], .12], [.5, 0.0, STONE[0], .25]]:
		var o: Vector2 = p - Vector2(.8, 1.1) * K * z[3]
		var out := range(11).map(func(i): return o + _dir(i * TAU / 11) * (K * z[0] * (1 + .17 * (rnd(i * 3 + 1) - .5)) + z[1]))
		for i in 11: fx._plain([o, out[i], out[(i + 1) % 11]], C(z[2]))
	_dot(fx, p + Vector2(.1, 0) * K, K * .36, C(STONE[3]))
	# its cord: slack while it falls, then tight, and it hums
	var tq := seg(s, d.falls, d.falls + .07) * (1 - up)
	if on > .04:
		var o := h.direction_to(p).orthogonal()
		_rope(fx, range(13).map(func(i):
			var u: float = i / 12.0
			return h.lerp(p, u) + o * lens(u) * (6.2 * (1 - tq) * (.6 if up > 0 else 1.0) + sin(Run.time * 95) * tq * .8)), lerpf(1.5, 1.15, tq))
	if dn >= 1 and up <= 0: for i in 3: _blob(fx, w.at + _dir([.75, 1.25, 4.9][i]) * 9, [2.4, 1.6, 2.0][i], i, C(SOIL[i % 2]), C(SOIL[4]))
	var e := seg(s, d.falls, d.falls + .42)
	if e > 0 and e < 1:
		for i in 8:
			var c: Vector2 = w.from + _dir(i * TAU / 8 + .9 * rnd(i * 5 + 1)) * (10.5 + 17 * eo(e) * (.35 + .9 * rnd(i + 2)))
			_dot(fx, c, (1.7 + 5.8 * rnd(i * 7 + 5)) * (1 - .7 * e * e), C(DUST[i % 2], .7 * (1 - e * e)))
		for i in 7: _blob(fx, w.from + _dir(i * 2.4 + .6 * rnd(i + 9)) * (9.6 + 30 * eo(e) * (.25 + .8 * rnd(i * 4 + 4))), (.9 + 1.4 * rnd(i + 1)) * (1 - e * .6), i, C(SOIL[2]))
	if up > 0 and up < .8: for i in 5: _dot(fx, w.at.lerp(g, .55 * rnd(i + 2) * up) + _dir(i * 1.5) * (3.4 + 4.8 * rnd(i)), (.9 + .9 * rnd(i + 3)) * (1 - seg(up, .4, .8)), C(SOIL[2]))


# ---- felt soles: the grass gives under each step and is back up at once

static func _press(fx: OrbFX, q: Dictionary, x: float) -> void:
	for i in 3: fx.ribbon([q.p - _dir(q.a) * (5 + 2 * i), q.p, q.p + _dir(q.a) * (5 + 2 * i)], [2.0 + i, 4.0 + 1.6 * i, 2.0 + i], C("#45431f", .2 * (1 - x * x)))
	if not q.grass: return
	for i in 5:
		var b := _dir(i * TAU / 5 + .7 * rnd(i))
		fx.ribbon([q.p + b * 2.2, q.p + b * (2.2 + 5.8 - 4.3 * eo(x))], [1.1, .4], C("#c2bd70" if i % 2 else "#6f6d34", .9 * (1 - x * x)))


# ---- the shell: the sea that comes and goes round it, always on the same side of you: it doesn't say where

static func _sea(fx: OrbFX, s: float) -> void:
	var h := hip()
	for j in ArtifactData.WAVES.size():
		var e := seg(s, ArtifactData.WAVES[j], ArtifactData.WAVES[j] + .95)
		if e <= 0 or e >= 1: continue
		var a := .72 + .12 * sin(j * 1.7)
		var r := 4 + (55 - 4 * j) * eo(e)
		var sp := lerpf(1.15, .62, e) + .1 * sin(j * 2)
		var al := 1 - seg(e, .55, 1)
		var w := .5 + .5 * lens(minf(1, e * 1.3))
		var at := func(u: float, o: float) -> Vector2: return h + _dir(a - sp + 2 * sp * u) * (r + o + 1.4 * sin(u * 9 + j * 2.4 + s * 3) + .8 * sin(u * 21 + j * 5 - s * 4))
		for z: Array in [[-5.0, 5.0, .3], [-9.0, 4.0, .16]]:      # (the sheet of water that runs behind it)
			if r > 14: fx.ribbon(range(19).map(func(i): return at.call(.08 + .84 * i / 18.0, z[0])), range(19).map(func(i): return z[1] * lens(i / 18.0)), C("#8fccff", z[2] * al))
		_band(fx, range(25).map(func(i): return at.call(i / 24.0, 0.0)), func(u): return 2.4 * w * (1 + .4 * sin(u * 17 + j * 3 + s * 2)) * pow(lens(.01 + .98 * u), .8), C("#eaf8ff", al), C("#2d5f8c", al))
		for i in 6: _dot(fx, at.call(.15 + .7 * rnd(i + j * 7), 2.4 + 2.4 * rnd(i + 3) * eo(e)), (.6 + 1.4 * rnd(i + 5)) * w, C("#eaf8ff", al))

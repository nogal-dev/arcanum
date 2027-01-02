class_name ClashFX
## How two orbs that meet look (v0.223; what they do, Clashes): the Cartographer's drawings, in sheets of frames (tools/carto/clashes.cjs). Painted live are only the shadows,
## the embers, the smoke and the sparks. What is drawn going to the right is turned to its way, and mirrored when that way is to the left, so that its light stays where it is.

const SQ := 48.0
## Each sheet: how many squares wide its frames are (eight a row).
const SHEETS := {"rock": .96, "parted": 3.4, "flare": 2.6, "bit": .5, "gravel": 1.5, "half": .96, "cracks": 1.1, "melt": 4.0, "rod": 2.9, "foot": 1.5, "stump": .8, "broken": 3.9, "whirl": 4.6, "over": 4.6, "round": 3.6, "twist": 3.2}
const SHORT := {"stump": 1}
const HOT := ["#fff2c0", "#ffb347", "#f0662a", "#6b2414"]
const SMOKE := ["#5b524b", "#8d837a", "#aaa097"]
const SPARKS := ["#fff6d0", "#ffe27a", "#ffb347"]
## The pieces of a red-hot rock: toward where (from the way it was going), how far and how big, in squares.
const BITS := [[1.9, .55, .17], [-1.7, .8, .12], [2.75, .5, .14], [-2.5, .42, .1], [1.15, .95, .09], [-1.0, .75, .13], [2.3, 1.1, .075], [-2.95, .95, .1]]
static var _pics := {}
static var _ink := {}
static var _asked := {}


## (two that could meet are in the air: what it takes is loaded meanwhile)
static func ready(k: String) -> void:
	for n in {"earth-fire": ["rock", "parted", "flare", "bit", "gravel"], "steel-earth": ["half", "cracks", "gravel"], "sand-lightning": ["melt", "rod", "foot", "stump", "broken"], "wind-fire": ["whirl", "over", "round", "twist"]}[k]:
		if _pics.has(n) or _asked.has(n): continue
		_asked[n] = 1
		ResourceLoader.load_threaded_request("res://assets/spells/clashes/%s.webp" % n)


static func _tex(n: String) -> Texture2D:
	if not _pics.has(n):
		var f := "res://assets/spells/clashes/%s.webp" % n
		_pics[n] = ResourceLoader.load_threaded_get(f) if _asked.has(n) else load(f)
	return _pics[n]


static func _c(c: String) -> Color:
	if not _ink.has(c): _ink[c] = Color(c)
	return _ink[c]


static func pic(fx: OrbFX, n: String, i: int, p: Vector2, turn := 0.0, k := 1.0, flip := Vector2.ONE, al := 1.0) -> void:
	if al <= .01 or k <= .01: return
	fx._flush()
	var tex := _tex(n)
	var c := tex.get_width() / float(SHORT.get(n, 8))
	fx.draw_set_transform(p, turn, flip * k * SHEETS[n] * SQ / c)
	fx.draw_texture_rect_region(tex, Rect2(-c / 2, -c / 2, c, c), Rect2(i % 8 * c + .5, i / 8 * c + .5, c - 1, c - 1), Color(1, 1, 1, al))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)


## The same, for what was drawn going to the right.
static func along(fx: OrbFX, n: String, i: int, p: Vector2, way: float, k := 1.0, al := 1.0) -> void:
	if cos(way) < -.001: pic(fx, n, i, p, way - PI, k, Vector2(-1, 1), al)
	else: pic(fx, n, i, p, way, k, Vector2.ONE, al)


static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)


static func _sparks(fx: OrbFX, p: Vector2, a: float, e: float, wide: float, n: int, far: float, sd: int) -> void:
	if e <= 0 or e >= 1: return
	for i in n:
		var b := a + (_rnd(i * 3 + sd) - .5) * 2 * wide
		var d := SQ * far * (.12 + eo(e) * (.35 + .65 * _rnd(i * 5 + sd + 1)))
		var l := SQ * far * (.12 + .2 * _rnd(i + sd)) * (1 - e)
		for z in 2: fx.ribbon([p + _dir(b) * d, p + _dir(b) * (d - l)], [(2.3 if z == 0 else 1.3) * (1 - .7 * e), .3], _c("#4a1408") if z == 0 else _c(SPARKS[i % 3]))


static func _puff(fx: OrbFX, p: Vector2, e: float, k: float, sd: int) -> void:
	var r := SQ * k * (.045 + .1 * eo(e)) * (1 - pow(seg(e, .55, 1), 2))
	if r < .6: return
	for j in 4:
		var d := SQ * k * (.03 + .15 * e * e + .05 * e)
		var s := r * (.55 + .3 * _rnd(j + sd) if j else .9 * (1 - seg(e, .5, .85)))
		fx.disc(p + _dir(j * 1.7 + sd + e * 1.2) * d + Vector2(.1, -.1) * e * SQ, s, Color(_c(SMOKE[1 if j % 2 else 2]), .3))


# ---- in the air

## (Effects._air) An orb that has met another and goes on. False if it looks as it did.
static func flies(fx: OrbFX, p: Dictionary) -> bool:
	if p.has("hot"):
		fx.lines(_rock.bind(fx, p))
		return true
	if p.has("turned"):
		fx.lines(_taken.bind(fx, p))
		return true
	return false


static func _rock(fx: OrbFX, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y)
	var way := Vector2(p.vx, p.vy)
	var d := way.normalized()
	var k := Clashes.size(p)
	var z: float = Run.time - p.hot
	# embers it leaves behind
	var v := way.length()
	for i in 26:
		var life := .16 + .45 * pow(_rnd(i * 3 + 1), 2)
		var n := floorf(Run.time / life + _rnd(i))
		var e := fposmod(Run.time / life + _rnd(i), 1.0)
		if e * life > z: continue
		var q := at - d * (v * e * life * .8 + 7) + d.orthogonal() * (_rnd(i * 7 + int(n)) - .5) * 2 * SQ * .15 * (1 + .8 * e)
		fx._bit(q, SQ * (.018 + .026 * _rnd(i * 5)) * (1 - e * e) + .4, i + e * 3, _c(HOT[1] if e < .25 else HOT[2] if e < .7 else HOT[3]), true)
	along(fx, "rock", mini(3, int(z / ClashData.HEATS * 4)) * 16 + int((p.gone - p.rolled) / 27.0 * 16 / TAU + .01) % 16, at, way.angle(), k)
	if z < .3: along(fx, "parted", mini(11, int(z / .3 * 12)), at - d * .6 * SQ * k, way.angle(), k)


static func _taken(fx: OrbFX, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y)
	var k := Clashes.size(p) * 1.15
	if p.has("swing"):
		var s: Dictionary = p.swing
		var d := ClashData.TURN
		var l: float = s.t / d.secs * (d.on + s.a * d.r)
		pic(fx, "round", clampi(int((l - d.on) / (s.a * d.r) * 14), 0, 13), s.c - s.u * maxf(0, d.on - l), s.u.angle() + PI, k, Vector2(1, s.m))
		return
	pic(fx, "twist", int(Run.time / .2922 * 16) % 16, at, atan2(p.vy, p.vx), k)


# ---- what is left, and what is only seen a while

## Shadows are said at once; the rest, with the effects' lines.
static func ground(ci: CanvasItem, fx: OrbFX) -> void:
	for h in Clashes.halves:
		if not _seen(h): continue
		var q := _falls(h)
		if Run.time < Clashes.gone_at(h) + .14: Shade.oval(ci, q[0] + Vector2(.35 * q[1] * .7, .8 * q[1] * .7 + .05) * SQ, .3 * SQ * h.k, 1 - .3 * q[1], Vector2(1, .74))
	for m in Clashes.marks:
		if m.k != "smash": continue
		for i in BITS.size():
			var b := _bit_at(m, i)
			if b[2] <= 0: Shade.disc(ci, b[0] + Vector2(.35 * b[1], .8 * b[1] + .05) * SQ, BITS[i][2] * SQ * m.size * .95, .9)
	fx.lines(_low.bind(fx))


static func _seen(o: Dictionary) -> bool: return not Storeys.on() or Storeys.shows(maxi(0, o.storey), o.p)


static func _low(fx: OrbFX) -> void:
	for m in Clashes.marks:
		if m.k != "smash": continue
		ChainFX._dust(fx, m.p, 9 * m.size, Run.time - m.t, m.seed)
		if Run.time - m.t > .4: for i in BITS.size(): _piece(fx, m, i)
	for h in Clashes.halves: if _seen(h) and Run.time - h.t >= ClashData.HALF.falls: _half(fx, h)
	for r in Clashes.rods:
		if not _seen(r): continue
		var z: float = Run.time - r.t
		if z > .2: pic(fx, "foot", clampi(int((z - .2) / .24 * 8) if z < .44 else 8 + int((z - .44) / .61 * 8), 0, 15), r.p, 0, _left(r), Vector2.ONE, minf(1, _left(r) * 1.5))
		if r.broke >= 0:
			pic(fx, "stump", 0, r.p, 0, _left(r))
			pic(fx, "foot", 31, r.p, 0, _left(r))


## What is stuck in the ground goes, a while after it broke.
static func _left(r: Dictionary) -> float: return 1.0 if r.broke < 0 else 1 - pow(seg(Run.time - r.broke, ClashData.ROD.stump, ClashData.ROD.stump + ClashData.ROD.goes), 2)


## (Effects._air) Over the creatures.
static func air(fx: OrbFX) -> void: fx.lines(_high.bind(fx))


static func _high(fx: OrbFX) -> void:
	for h in Clashes.halves:
		if not _seen(h): continue
		var z: float = Run.time - h.t
		if z < ClashData.HALF.falls: _half(fx, h)
		if h.m > 0:
			# (the sparks of the cut, and its chips)
			var c: Vector2 = h.from
			for s in [-.35, .35]: _sparks(fx, c, h.way + s, seg(z, 0, .24), .85, 11, 1.15, 7 if s < 0 else 1)
			fx.bits(c, seg(z, .02, .55), 14, 42, 3.4, [_c("#ecd2a2"), _c("#c49a66"), _c("#906841")], {"seed": h.seed, "ang": h.way})
	for r in Clashes.rods:
		if not _seen(r): continue
		var z: float = Run.time - r.t
		if r.broke >= 0:
			var b: float = (Run.time - r.broke) / 1.05
			if b < 1: pic(fx, "broken", (64 if r.way == null else posmod(roundi(r.way / (TAU / 8)), 8) * 8) + mini(7, int(pow(b, 1 / 1.5) * 8)), r.p)
		elif z > .13:
			pic(fx, "rod", clampi(int((z - .13) / .21 * 8) if z < .34 else 8 + int((z - .34) / .61 * 16), 0, 23), r.p)
			if z > .2: pic(fx, "foot", 16 + clampi(int((z - .2) / .24 * 8) if z < .44 else 8 + int((z - .44) / .61 * 8), 0, 15), r.p)
	for m in Clashes.marks:
		var z: float = Run.time - m.t
		match m.k:
			"flare": along(fx, "flare", mini(7, int(z / m.life * 8)), m.p, m.way, m.size)
			"melt": pic(fx, "melt", mini(23, int(pow(z / m.life, 1 / 1.4) * 24)), m.p)
			"whirl":
				# (from where they met, it moves aside as it opens)
				var c: Vector2 = m.at.lerp(m.p, smoothstep(0, 1, z / .13))
				pic(fx, "whirl", mini(15, int(z / m.life * 16)), c, 0, 1, Vector2(1, m.m))
				pic(fx, "over", mini(15, int(z / m.life * 16)), c, 0, 1, Vector2(1, m.m))
			"smash":
				if z <= .4: for i in BITS.size(): _piece(fx, m, i)
				_sparks(fx, m.p, m.way + PI, seg(z, 0, .3), 1.9, 18, 1.05, 0)
				# (and each piece smokes, a thread of its own)
				for i in 6:
					for j in 3:
						var f := z * 1.15 + j / 3.0 + _rnd(i)
						var e := fposmod(f, 1.0)
						var b := z - e / 1.15
						if b < .14 or b > .82: continue
						_puff(fx, _bit_at(m, i)[0] + Vector2(.1 * (_rnd(int(f) + i * 3) - .5), -.03) * SQ, e, (.55 + .35 * _rnd(int(f) * 2 + i)) * (1 - .5 * seg(b, .17, .82)), int(f) + i)


## A piece of the rock: where it is, how high, and how far gone to gravel.
static func _bit_at(m: Dictionary, i: int) -> Array:
	var z: float = Run.time - m.t
	var b: Array = BITS[i]
	return [m.p + _dir(m.way + b[0]) * SQ * m.size * (.12 + b[1] * eo(z / .4)), .4 * lens(z / .38), seg(z, 1.07 + .04 * i, 1.57 + .04 * i)]


static func _piece(fx: OrbFX, m: Dictionary, i: int) -> void:
	var z: float = Run.time - m.t
	var b := _bit_at(m, i)
	var s: float = BITS[i][2] * m.size
	if b[2] >= 1: return
	if b[2] > 0: return pic(fx, "gravel", mini(9, int(b[2] * 10)), b[0], i, s / .3)
	var f := int(z / .1) if z < .4 else 4 + mini(3, int((z - .4) / .22))
	pic(fx, "bit", i % 5 * 8 + f, b[0] - Vector2(0, b[1] * .3 * SQ), i if i > 4 else 0, s / .16 * (1 + .3 * b[1]))


## A half: where it is now and how high.
static func _falls(h: Dictionary) -> Array:
	var e: float = Run.time - h.t
	var o := smoothstep(0, 1, seg(e, .02, .16)) * .35 + .65 * eo(seg(e, .05, .42))
	var d := seg(e, .05, .42)
	return [h.from.lerp(h.p, o), .39 * (1 - d * d) + .16 * lens(d) if e < .42 else .09 * lens(seg(e, .42, .58))]


static func _half(fx: OrbFX, h: Dictionary) -> void:
	var q := _falls(h)
	var k: float = h.k * (1 + .12 * q[1])
	var side := 0 if h.m < 0 else 1
	var e: float = Run.time - h.t
	var end: float = Run.time - Clashes.gone_at(h)
	if h.broke >= 0 and end < .07: return along(fx, "cracks", side * 8 + 3, q[0], h.way, k)
	if end < -ClashData.HALF.cracks or (end < 0 and e < .58): return along(fx, "half", side * 16 + mini(15, int(e / .58 * 16)), q[0], h.way, k)
	if end < 0: return along(fx, "cracks", side * 8 + clampi(int((end / ClashData.HALF.cracks + 1) * 4), 0, 3), q[0], h.way, k)
	if end < .14: return along(fx, "cracks", side * 8 + 4 + mini(3, int(end / .14 * 4)), q[0], h.way, k)
	along(fx, "gravel", mini(9, int((end - .14) / .56 * 10)), q[0], h.way, k)

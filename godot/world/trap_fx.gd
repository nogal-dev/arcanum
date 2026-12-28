class_name TrapFX
## Traps as they are seen (v0.162, docs/trampas.md), painted with OrbFX: what flows by its shader, the rest in lines, and what is solid as a piece.
## Waiting: they open, settle with a jolt that lights their edge, and keep still. Sprung (Run.SPRUNG): each its own way.
## Whose it is: yours has a thin broken edge in its element's colour; a creature's, a whole red one, and red ground.

const THEIRS := Color("#f0452f")
const LEAF := ["#8fae4a", "#c9a24a", "#a5713a"]


# ---- waiting

static func waiting(fx: OrbFX, r: Dictionary, t: float) -> void:
	var c := Vector2(r.x, r.y)
	var s: Array = Traps.stage(r)
	var open: float = s[0]
	var click: float = s[1]
	var R: float = r.r
	var mine: bool = r.team == "player"
	var sd := _seed(r)
	var ink := OrbFX.inks(r.el)
	if not mine: fx.lines(func(): fx.disc(c, R, Color(THEIRS, .17 * open)))
	match r.el:
		"water": fx.square(OrbFX.POOL, "water", c, R * .92, 0, open, sd, t, 0, 0.0)
		"sand": fx.square(OrbFX.PIT, "sand", c, R * .86, 0, open, sd, t, 0, 0.0)
		"steam": if open > .3: fx.square(OrbFX.CLOUD, "steam", c + Vector2(2, -7), R * .42, 0, .3, sd, t, 0, .8 * open)
	fx.lines(_still.bind(fx, r, c, R, open, click, s[2], sd, ink, t))
	fx.lines(_edge.bind(fx, c, R, open, click, s[2], mine, ink, int(r.mods.get("tier", 0)) if r.mods != null else 0, r.el))


static func _seed(r: Dictionary) -> int: return int(absf(r.x) * 3 + absf(r.y)) % 50


static func _edge(fx: OrbFX, c: Vector2, R: float, open: float, click: float, ready: bool, mine: bool, ink: Array, tier: int, el: String) -> void:
	if not mine: fx.ring(c, R, 2.4 + 2.5 * click, Color(THEIRS, .9 * open))
	else:
		var col: Color = Color(Effects.rim(el), .95) if tier > 0 else Color(ink[0], .9 if ready else .6)
		dashes(fx, c, R, 28, (2.6 if tier > 0 else 1.7) * open, Color(col, col.a * open))
	if click > 0: fx.ring(c, R * (1 + .09 * (1 - click)), 1 + 3.5 * click, Color(ink[0], click))


static func dashes(fx: OrbFX, c: Vector2, R: float, n: int, w: float, col: Color) -> void:
	for i in n:
		var pts := []
		for j in 4: pts.append(c + Vector2.from_angle((i + j * .18) * TAU / n) * R)
		fx.ribbon(pts, [w / 2, w / 2, w / 2, w / 2], col)


static func _still(fx: OrbFX, r: Dictionary, c: Vector2, R: float, open: float, click: float, ready: bool, sd: int, ink: Array, t: float) -> void:
	match r.el:
		"fire":
			fx.disc(c, R * .30 * open, Color(.10, .05, .04, .5))
			for i in 7:
				var a := i * TAU / 7 + OrbFX.rnd(sd + i) * .6
				var L := R * (.62 + .28 * OrbFX.rnd(sd * 3 + i)) * open
				var w := 4.6 * open + 2 * click
				fx.crack(c, a, L, w + 1.4, Color(.12, .05, .03, .95), i)
				var hot := .75 + .25 * sin(t * 3.1 + i * 1.9)
				fx.crack(c, a, L * .86, w * .72, Color(ink[2], hot), i)
				fx.crack(c, a, L * .60, w * .36, Color(ink[1], hot), i)
			fx.disc(c, (4.6 + 3 * click) * open, ink[1])
			fx.disc(c, (2.6 + 2 * click) * open, ink[0])
			for i in 5:
				var g := fposmod(t * .5 + i * .2, 1.0)
				fx.disc(c + Vector2.from_angle(i * 2.4 + sd) * R * .4 * OrbFX.rnd(sd + i * 7) + Vector2(2, -10) * g, 1.6 * (1 - g) * open, ink[1])
		"earth":
			# the ground pushed up along its cracks
			for i in 14:
				var p := c + Vector2.from_angle(i * TAU / 14 + .3) * R * (.16 + .5 * fposmod(i * .618, 1.0)) * open
				var q := (2.0 + 2.6 * fposmod(i * .37, 1.0)) * open
				fx.disc(p + Vector2(1, 1.4), q, Color(.16, .10, .06, .5))
				fx.disc(p, q, ink[i % 3])
			for i in 9:
				var a := i * TAU / 9 + sin(i * 4.1 + sd) * .25
				fx.crack(c, a, R * (.62 + .36 * absf(sin(i * 2.3 + sd))) * open, 2.2 + 1.6 * open + 2 * click, Color(.16, .10, .06, .92), i)
		"wind":
			for i in 4:
				var R1 := R * (.30 + .19 * i) * open
				_arc(fx, c, R1, t * (3.4 - .5 * i) + i * 1.9, 1.7, 1.5, Color(ink[0], .55))
				_arc(fx, c, R1 + 4, t * (3.4 - .5 * i) + i * 1.9 + PI, 1.2, 1.1, Color(ink[1], .6))
			for i in 9:
				var f := OrbFX.rnd(sd + i * 3)
				var a := i * 2.4 + t * (3.6 - 1.7 * f)
				var p := c + Vector2.from_angle(a) * R * (.18 + .68 * f) * open
				if i < 6: _leaf(fx, p, a + 1.2 + sin(t * 5 + i), 4.4 * open, Color(LEAF[i % 3]))
				else: fx.disc(p, 1.5 * open, Color("#b9a67a"))
		"lightning":
			var tick := int(t * 13)
			fx.disc(c, R * .9 * open, Color(ink[1], .07 + .12 * click))
			for i in 7:
				# loose sparks that come and go, never where they were
				if OrbFX.rnd(tick * 5 + i * 3 + sd) > .55: continue
				var p := c + Vector2.from_angle(OrbFX.rnd(tick + i * 11) * TAU) * R * sqrt(OrbFX.rnd(tick * 3 + i * 7)) * .9 * open
				fx.zap(p, p + Vector2.from_angle(OrbFX.rnd(tick * 7 + i) * TAU) * (9 + 15 * OrbFX.rnd(tick + i)), 1.0 + click, tick * 9 + i, ink, ink[2])
			for i in 10: fx.disc(c + Vector2.from_angle(i * 2.4 + sd) * R * (.2 + .7 * OrbFX.rnd(sd + i)) * open, .9 + .7 * absf(sin(t * 4 + i * 2.1)), ink[1])
		"steel": _circle(fx, c, R * .9, open, 0.0, Color(ink[0], .95), Color(ink[2], .9), .8 + click)
		"plant":
			for i in 6: fx.crack(c, i * TAU / 6 + OrbFX.rnd(sd + i), R * (.34 + .3 * OrbFX.rnd(sd * 5 + i)) * open, 2.4 + click, Color(.17, .12, .07, .8), i)
			for i in 9: fx.disc(c + Vector2.from_angle(i * TAU / 9 + .2) * (12 + 3 * OrbFX.rnd(sd + i)) * open, (3.2 + 1.6 * OrbFX.rnd(sd * 3 + i)) * open, Color("#5a4129") if i % 2 else Color("#7a5a38"))
			var k := open * (1 + .16 * click)
			_leaf(fx, c, -.6, 12.5 * k, Color("#1c1016"))
			_leaf(fx, c, -.6, 11 * k, Color("#7d5a2c"))
			_leaf(fx, c + Vector2(-1.4, -1.6) * k, -.6, 7 * k, Color("#b98a45"))
			fx.ribbon([c + Vector2(6, -4) * k, c + Vector2(11, -10) * k, c + Vector2(10, -15) * k], [1.3, 1.1, .5], ink[1])
			_leaf(fx, c + Vector2(13, -16) * k, -.4, 4.6 * k, ink[0])
		"frost":
			fx.disc(c, R * .93 * open, Color(ink[1], .16))
			for i in 9:
				var a := i * TAU / 9 + OrbFX.rnd(sd + i) * .3
				_fern(fx, c + Vector2.from_angle(a) * 4, a, R * (.68 + .22 * OrbFX.rnd(sd * 3 + i)) * open, 1.1 + .7 * click, Color(ink[0], .85), Color(ink[1], .8))
		"steam":
			var d := Vector2.from_angle(-.35 + OrbFX.rnd(sd))
			for k: Array in [[9.0, Color("#3a2a28")], [5.5, Color("#120a0a")]]:
				var pts := []
				var wide := []
				for j in 9:
					var u := j / 8.0 * 2 - 1
					pts.append(c + d * R * .55 * u * open + d.orthogonal() * sin(j * 2.3 + sd) * 3)
					wide.append((k[0] + 2 * click) * (1 - u * u) * .5 * open)
				fx.ribbon(pts, wide, k[1])
			for i in 4: fx.crack(c + d * R * (.2 if i % 2 else -.2), d.angle() + (1.1 if i < 2 else -1.2) + i, R * .36 * open, 1.6, Color(.2, .13, .12, .75), i)


## A piece of a circle that thins out at both ends.
static func _arc(fx: OrbFX, c: Vector2, R: float, from: float, long: float, w: float, col: Color) -> void:
	var pts := []
	var wide := []
	for j in 11:
		pts.append(c + Vector2.from_angle(from + long * j / 10.0) * R)
		wide.append(w * sin(PI * j / 10.0))
	fx.ribbon(pts, wide, col)


static func _leaf(fx: OrbFX, p: Vector2, a: float, s: float, c: Color) -> void:
	var d := Vector2.from_angle(a) * s
	var o := d.orthogonal() * .52
	fx._plain([p - d, p - d * .2 + o, p + d, p - d * .2 - o], c)


## A frond of frost: a stem with its barbs.
static func _fern(fx: OrbFX, p: Vector2, a: float, L: float, w: float, c: Color, c2: Color) -> void:
	var d := Vector2.from_angle(a)
	fx.ribbon([p, p + d * L * .5, p + d * L], [w, w * .8, 0.0], c)
	for i in 5:
		var u := .28 + i * .15
		for s in [-1.0, 1.0]:
			var q := p + d * L * u
			fx.ribbon([q, q + d.rotated(.85 * s) * L * .24 * (1.15 - u)], [w * .7, 0.0], c2)


## The circle of alchemy: `open` draws it round, `turn` turns what is inside.
static func _circle(fx: OrbFX, c: Vector2, R: float, open: float, turn: float, col: Color, under: Color, w: float) -> void:
	for pass_ in 2:
		var ink := under if pass_ == 0 else col
		var o := Vector2(0, 1.2) if pass_ == 0 else Vector2.ZERO
		for k: Array in [[1.0, 1.0], [.82, .7], [.36, .8]]:
			var pts := []
			for j in 41: pts.append(c + o + Vector2.from_angle(-PI / 2 + TAU * open * j / 40) * R * k[0])
			var wide := []
			wide.resize(41)
			wide.fill(w * k[1])
			fx.ribbon(pts, wide, ink)
		var inside := clampf(open * 2 - 1, 0, 1)
		if inside <= 0: continue
		for tri in 2:
			for j in 3:
				var a := turn + tri * PI + j * TAU / 3 - PI / 2
				var p := c + o + Vector2.from_angle(a) * R * .82
				var q := c + o + Vector2.from_angle(a + TAU / 3) * R * .82
				fx.ribbon([p, p.lerp(q, inside)], [w * .8, w * .8], ink)
		for j in 6:
			var a := -turn + j * TAU / 6
			var p := c + o + Vector2.from_angle(a) * R * .91
			fx.ribbon([p - Vector2.from_angle(a + .8) * R * .05 * inside, p + Vector2.from_angle(a + .8) * R * .05 * inside], [w * .8, w * .8], ink)
			fx.disc(c + o + Vector2.from_angle(a + TAU / 12) * R * .91, w * 1.5 * inside, ink)


# ---- sprung

## What of it is under everybody.
static func ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	var c := Vector2(w.x, w.y)
	var R: float = w.R
	var x: float = w.t
	var k: float = w.life
	match w.el:
		"water":
			var D: Dictionary = TrapData.KINDS.water
			# its middle sinks, and it closes on itself
			var sunk := smoothstep(0, D.pull, x) if x < D.pull else 1 - smoothstep(D.pull, D.blow, x)
			if x < k: fx.square(OrbFX.POOL, "water", c, R * .92 * (1.0 - .35 * smoothstep(D.pull, D.blow, x) + .35 * smoothstep(D.blow, D.blow + .12, x)), 0, 1, w.seed, t, 0, sunk, 1 - smoothstep(k * .75, k, x))
		"frost": fx.square(OrbFX.RINK, "frost", c, R * 1.04, 0, 1 - pow(1 - clampf(x / .16, 0, 1), 3), w.seed, t, 0, 1 - smoothstep(k - .5, k, x) if x > k - .5 else 1.0)
		"sand": fx.square(OrbFX.PIT, "sand", c, R * 1.02, 0, minf(1, .86 + x * 1.2), w.seed, t, 0, fposmod(x * .42, 1.0), 1 - smoothstep(k - .4, k, x))
		"steam": if w.mine and x > .12: fx.square(OrbFX.CLOUD, "steam", c, R * 1.16, 0, clampf((x - .1) / (k - .1), 0, 1), w.seed, t, 0, .85)
	fx.lines(_under.bind(fx, w, c, R, x, k, t))


static func _under(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, k: float, t: float) -> void:
	var ink := OrbFX.inks(w.el)
	var out := 1 - smoothstep(k * .7, k, x)
	match w.el:
		"fire":
			fx.disc(c, R * .86 * minf(x / .08, 1), Color(.08, .05, .04, .5 * out))
			for i in 7: fx.crack(c, i * TAU / 7 + OrbFX.rnd(w.seed + i) * .6, R * (.7 + .3 * OrbFX.rnd(w.seed * 3 + i)), 4, Color(ink[2] if x < .7 else Color("#3a1810"), .8 * out), i)
			if w.mine:
				for i in EMBERS:
					var e := _ember(w, i)
					if x > e[1]: fx.disc(c + e[0], 9 * minf((x - e[1]) / .1, 1), Color(.10, .05, .04, .45 * out))
		"earth":
			for i in 9: fx.crack(c, i * TAU / 9 + sin(i * 4.1 + w.seed) * .25, R * (.78 + .36 * absf(sin(i * 2.3 + w.seed))), 5.4, Color(.16, .10, .06, .92 * out), i)
			fx.disc(c + Vector2(7, 9), R * .66 * minf(x / .1, 1), Color(0, 0, 0, .28 * out))
			var up := minf(x / .11, 1) * (1.16 - .16 * clampf((x - .11) / .1, 0, 1))
			_rock(fx, c, R * 1.45 * up, -.3 + w.seed, out)
			for i in 5:
				var a: float = i * TAU / 5 + .5 + OrbFX.rnd(w.seed + i) * .5
				_rock(fx, c + Vector2.from_angle(a) * R * .66 * up, R * (.42 + .22 * OrbFX.rnd(w.seed * 7 + i)) * up, a * 3, out)
		"wind": fx.disc(c, R * .8, Color(.35, .30, .20, .16 * out))
		"lightning": fx.disc(c, R, Color(ink[1], (.10 + .22 * _shake(w, x)) * out))
		"steel":
			var glow := maxf(0, 1 - x / .3)
			fx.disc(c, R * .9, Color(ink[0], .55 * glow))
			_circle(fx, c, R * .9, 1, x * 2.2, Color(ink[0], out), Color(ink[2], .9 * out), 1.1 + 1.2 * glow)
		"plant":
			# roots all over it, from the seed outward
			for i in 11:
				var a := i * TAU / 11 + OrbFX.rnd(w.seed + i) * .4
				_root(fx, c, a, R * (.72 + .30 * OrbFX.rnd(w.seed * 3 + i)) * (1 - pow(1 - clampf(x / .22, 0, 1), 3)) * out, 5.2, i + int(w.seed), ink)


static func _rock(fx: OrbFX, at: Vector2, size: float, turn: float, a: float) -> void:
	var pic := Effects.flying("earth")
	if pic == null or size < 2: return
	fx._flush()
	fx.draw_set_transform(at, turn, Vector2.ONE * size / pic.get_width())
	fx.draw_texture(pic, -pic.get_size() / 2, Color(1, 1, 1, a))
	fx.draw_set_transform(Vector2.ZERO)


## A thick root along the ground, bent, with its light side and thorns.
static func _root(fx: OrbFX, c: Vector2, a: float, L: float, w: float, s: int, ink: Array) -> void:
	if L < 4: return
	var pts := []
	var wide := []
	for j in 11:
		var u := j / 10.0
		pts.append(c + Vector2.from_angle(a + .55 * sin(u * 3.4 + s * 1.7) * u) * L * u)
		wide.append(w * (1 - u * .92) * .5)
	fx.ribbon(pts.map(func(q): return q + Vector2(1.5, 2.2)), wide.map(func(v): return v + .8), Color(0, 0, 0, .25))
	fx.ribbon(pts, wide.map(func(v): return v + 1.0), OrbFX.DARK)
	fx.ribbon(pts, wide, ink[2])
	fx.ribbon(pts.map(func(q): return q + Vector2(-.5, -.7)), wide.map(func(v): return v * .45), ink[1])
	for j in [3, 5, 7]:
		var way := (pts[j + 1] - pts[j - 1] as Vector2).normalized().rotated(1.2 if (j + s) % 2 else -1.2)
		fx.ribbon([pts[j], pts[j] + way * 6], [1.5, 0.0], ink[1])


## How bright the cage is at this moment: a flash with each shake.
static func _shake(w: Dictionary, x: float) -> float:
	var f := 0.0
	var d: Dictionary = TrapData.KINDS.lightning
	for i in d.times if w.mine else 1: if x >= i * d.every: f = maxf(f, 1 - (x - i * d.every) / .16)
	return clampf(f, 0, 1)


const EMBERS := 15
## (An ember: where it lands, and when.)
static func _ember(w: Dictionary, i: int) -> Array:
	var a: float = i * TAU / EMBERS + OrbFX.rnd(w.seed + i) * .5
	return [Vector2.from_angle(a) * w.R * (1.04 + .50 * OrbFX.rnd(w.seed * 3 + i * 5)), .26 + .16 * OrbFX.rnd(w.seed + i * 9)]


## And over them.
static func top(fx: OrbFX, w: Dictionary, t: float) -> void:
	var c := Vector2(w.x, w.y)
	var R: float = w.R
	var x: float = w.t
	var k: float = w.life
	match w.el:
		"fire":
			if x < .75: fx.square(OrbFX.BLAST, "fire", c, R * 1.24, 0, x / .75, w.seed, t, w.tier)
			if w.mine:
				for i in EMBERS:
					var e := _ember(w, i)
					if x < e[1]:
						var q: float = x / e[1]
						fx.square(OrbFX.FLAME, "fire", c + e[0] * q + Vector2(0, -30 * sin(PI * q)), 13, (e[0] as Vector2).angle(), 1, i + 3, t, w.tier)
					else:
						var s: float = (1 - smoothstep(1.0, 1.55, x)) * (.8 + .2 * sin(t * 9 + i * 2))
						if s > .05: fx.square(OrbFX.FLAME, "fire", c + e[0] + Vector2(0, -8 * s), 17 * s, -PI / 2 + .15 * sin(t * 4 + i), 1, i + 3, t, w.tier)
		"water":
			var D: Dictionary = TrapData.KINDS.water
			if x > D.blow: fx.square(OrbFX.SPOUT, "water", c, R * 1.12, 0, (x - D.blow) / (k - D.blow), w.seed, t, w.tier)
		"earth": fx.square(OrbFX.PUFF, "earth", c, R * 1.4, 0, x / .9, w.seed, t, w.tier, .85)
		"wind":
			var D: Dictionary = TrapData.KINDS.wind
			if x < D.air + .1: fx.square(OrbFX.WHIRL, "wind", c, R * 1.18 * minf(1, .45 + x * 4) * (1 - smoothstep(D.air - .05, D.air + .1, x) * .6), 0, 1, w.seed, t, w.tier, 1, 1 - smoothstep(D.air, D.air + .1, x))
		"frost": if x < .5: fx.square(OrbFX.PUFF, "frost", c, R * .95, 0, x / .5, w.seed, t, w.tier, .5)
		"steam":
			if x < .6: fx.square(OrbFX.PUFF, "steam", c, R * 1.15, 0, x / .6, w.seed, t, w.tier, .95)
			if w.mine and x > .3: fx.square(OrbFX.CLOUD, "steam", c, R * 1.16, 0, clampf((x - .1) / (k - .1), 0, 1), w.seed, t, 0, .30)
	fx.lines(_over.bind(fx, w, c, R, x, k, t))


static func _over(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, k: float, t: float) -> void:
	var ink := OrbFX.inks(w.el)
	var f := {"seed": w.seed, "ang": 0.0}
	if w.tier > 0: fx.ring(c, R * (1 + .35 * minf(x / .4, 1)), 3, Color(Effects.rim(w.el), .85 * maxf(0, 1 - x / .4)))
	match w.el:
		"fire": fx.bits(c, x / .7, 18, R * 1.5, 3.4, ink, f, PI, 1.0, false)
		"water":
			var D: Dictionary = TrapData.KINDS.water
			if x > D.pull - .05 and x < D.blow:
				# water coming back from every side, in waves that close
				var q: float = (x - D.pull + .05) / (D.blow - D.pull + .05)
				for i in 13:
					var a: float = i * 2.4 + OrbFX.rnd(w.seed + i) * .5
					var far: float = R * (1.30 - .42 * OrbFX.rnd(w.seed * 3 + i)) * (1 - q * q * .85)
					var long: float = .55 + .35 * OrbFX.rnd(w.seed + i * 7)
					_arc(fx, c, far + 2.5, a, long, 4.6 * (1 - .4 * q), ink[2])
					_arc(fx, c, far, a, long, 4.2 * (1 - .4 * q), ink[1])
					_arc(fx, c, far - 2, a + .1, long - .2, 2.0 * (1 - .4 * q), ink[0])
			var g: float = (x - D.blow) / .62
			if g > 0 and g < 1:
				for i in 22:
					var p: Vector2 = c + Vector2.from_angle(OrbFX.rnd(w.seed + i) * TAU) * R * (.5 + .95 * OrbFX.rnd(w.seed * 3 + i)) * (1 - pow(1 - g, 2.2))
					var s := (5.0 - 1.3 * (i % 3)) * (1 - g * g)
					fx.disc(p, s, ink[2])
					fx.disc(p + Vector2(.5, -.7), s * .7, ink[i % 2])
		"earth":
			fx.bits(c, x / .8, 22, R * 1.35, 8, ink, f)
			fx.bits(c, (x - .02) / .5, 14, R * 1.0, 4, ink, {"seed": w.seed + 7, "ang": 0.0})
		"wind":
			var D: Dictionary = TrapData.KINDS.wind
			for i in 9:
				var u := OrbFX.rnd(w.seed + i * 3)
				if x < D.air:
					var a := i * 2.4 + x * (13 - 5 * u)
					_leaf(fx, c + Vector2.from_angle(a) * R * (.25 + .75 * u), a + 1.4, 4.6, Color(LEAF[i % 3]))
				else:
					var q: float = (x - D.air) / maxf(.05, k - D.air)
					if q < 1: _leaf(fx, c + Vector2.from_angle(i * 2.4 + 9 + q) * R * (.6 + 1.3 * q), i + q * 7, 4.6 * (1 - q), Color(LEAF[i % 3]))
			if x > D.air and x < D.air + .25:
				# the air it lets go of, every way
				var q: float = (x - D.air) / .25
				for i in 10:
					var d := Vector2.from_angle(i * TAU / 10 + .3)
					var at := c + d * R * (.6 + 1.1 * q)
					fx.ribbon([at, at - d.rotated(.5) * 16, at - d.rotated(.9) * 34], [2.4 * (1 - q), 1.6 * (1 - q), 0.0], Color(ink[0], .9))
		"lightning":
			var tick := int(t * 24)
			var hot := _shake(w, x)
			var left := 1 - smoothstep(k - .15, k, x)
			if left <= 0: return
			# bars of sparks from the edge to the edge, that never keep still, and the ones who are in there
			var n := 11
			for i in n:
				var a := i * TAU / n + OrbFX.rnd(int(tick / 3.0) + i) * .16
				var b := (i + 1) * TAU / n + OrbFX.rnd(int(tick / 3.0) + (i + 1) % n) * .16
				fx.zap(c + Vector2.from_angle(a) * R, c + Vector2.from_angle(b) * R, (1.5 + 1.2 * hot) * left, tick * 3 + i, ink, ink[2], false)
			for i in 3 + int(3 * hot):
				var a := OrbFX.rnd(tick + i * 5) * TAU
				fx.zap(c + Vector2.from_angle(a) * R, c + Vector2.from_angle(a + 2.0 + 2.2 * OrbFX.rnd(tick * 3 + i)) * R, (.8 + 1.1 * hot) * left, tick * 7 + i, ink, ink[2], false)
			for i in n: fx.disc(c + Vector2.from_angle(i * TAU / n) * R, (2.2 + 1.5 * hot) * left, ink[0])
			for e in w.got:
				if not is_instance_valid(e) or e.hp <= 0: continue
				for i in 4: fx.zap(e.position + Vector2.from_angle(i * 1.6 + tick) * e.r * .5, e.position + Vector2.from_angle(i * 1.6 + tick + .7) * (e.r + 7 + 8 * hot), 1.3, tick * 5 + i, ink, ink[2])
		"steel":
			# the one in the middle is as big as the rest together
			var g := minf(x / .07, 1) * (1 - smoothstep(k - .3, k - .05, x))
			for i in 13:
				var ring_: float = .82 if i % 2 else .5
				var a: float = i * TAU / 13 + OrbFX.rnd(w.seed + i) * .3
				var late := minf(maxf(x - .012 * i, 0) / .06, 1)
				_blade(fx, c + Vector2.from_angle(a) * R * ring_, a + (OrbFX.rnd(w.seed * 3 + i) - .5) * .5, R * (.30 + .14 * OrbFX.rnd(w.seed + i * 3)) * g * late, 4.2, ink)
			var mid: Vector2 = w.get_or_add("mid", c + ((w.got[0].position - c) as Vector2).limit_length(R * .4) if not w.got.is_empty() and is_instance_valid(w.got[0]) else c)
			for i in 5: _blade(fx, mid + Vector2.from_angle(i * TAU / 5 - .5) * 5, i * TAU / 5 - .5, R * .55 * g, 7.0, ink)
			fx.bits(c, x / .4, 16, R * 1.1, 2.8, ink, f, PI, 3.0, false)
		"plant":
			for e in w.got:
				if not is_instance_valid(e) or e.hp <= 0: continue
				# they close with every squeeze
				var D: Dictionary = TrapData.KINDS.plant
				var beat := fposmod(x, D.every)
				var tight := maxf(0, 1 - beat / .18) if x < D.times * D.every else 0.0
				fx._shoots(e.position, clampf(e.r, 10, 60) - 3.5 * tight, x, {"seed": w.seed, "life": k}, ink)
			fx.bits(c, x / .6, 16, R * .95, 5, ink, f, PI, 1.5)
		"frost":
			fx.bits(c, x / .5, 18, R * 1.05, 4.5, ink, f)
			if w.mine:
				for e in Run.E: if e.hp > 0 and Vector2(e.x - c.x, e.y - c.y).length() < R: _legs(fx, e, Traps.iced(e), ink)
		"sand":
			var left := 1 - smoothstep(k - .5, k, x)
			for i in 34:
				# grains that go round and in
				var g := fposmod(OrbFX.rnd(w.seed + i) + x * (.55 + .4 * OrbFX.rnd(i * 3)), 1.0)
				var a := i * 2.4 + g * 5
				fx.disc(c + Vector2.from_angle(a) * R * (1.02 - g * .92), (1.7 + .9 * (i % 3)) * (1 - g * .5) * left, ink[i % 3])
		"steam": fx.bits(c, x / .5, 12, R * 1.2, 3.4, ink, f, PI, 1.6, false)


## A blade come out of the ground, seen from above: it leans out, wide at its foot.
static func _blade(fx: OrbFX, foot: Vector2, a: float, L: float, w: float, ink: Array) -> void:
	if L < 3: return
	var d := Vector2.from_angle(a)
	var o := d.orthogonal() * w
	var tip := foot + d * L
	fx.disc(foot, w * 1.25, Color(.10, .08, .08, .55))
	fx._plain([foot - o * 1.3 - d * 2, foot + o * 1.3 - d * 2, tip + d * 3], OrbFX.DARK)
	fx._plain([foot - o, tip, foot], ink[0])
	fx._plain([foot, tip, foot + o], ink[2])
	fx.ribbon([foot, tip], [.8, 0.0], ink[1])


## Ice that climbs the legs of whoever stands on it: lumps round its feet, each its own size, and splinters that go up it.
static func _legs(fx: OrbFX, e: Enemy, k: float, ink: Array) -> void:
	if k <= 0: return
	var id := int(e.hx) % 40
	for i in 8:
		var a := i * TAU / 8 + OrbFX.rnd(id + i) * .55
		var big := (.55 + .45 * OrbFX.rnd(id * 3 + i)) * minf(1, k * 1.6)
		var d := Vector2.from_angle(a)
		var o := d.orthogonal() * (3.6 + e.r * .20) * big
		var foot := e.position + d * (e.r + 2)
		var out := d * (2.5 + e.r * .16) * big
		var up := -d * (2 + e.r * .55 * k * OrbFX.rnd(id * 7 + i))
		fx._plain([foot - o * 1.2 - d, foot + out * 1.25, foot + o * 1.2 - d, foot + up * 1.15], Color(ink[2], .95))
		fx._plain([foot - o, foot + out, foot + o * .1, foot + up], ink[0])
		fx._plain([foot + o * .1, foot + out, foot + o, foot + up], ink[1])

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
	var sd := seed_of(r)
	var ink := OrbFX.inks(r.el)
	if not mine: fx.lines(func(): fx.disc(c, R, Color(THEIRS, .17 * open)))
	match r.el:
		"water": fx.square(OrbFX.POOL, "water", c, R * 1.06, 0, open, sd, t, 0, 0.0)
		"sand": fx.square(OrbFX.PIT, "sand", c, R * 1.02, 0, open * .9, sd, t, 0, fposmod(-.30 * pow(1 - open, 1.5), 1.0))      # (it opens turning, and comes to a stop)
		"steam":
			fx.low(_slit.bind(fx, c, R, sd, open, open * (1 + .3 * click), 1.0))
			if open > .3: fx.square(OrbFX.CLOUD, "steam", c + Vector2(2, -7), R * .42, 0, .3, sd, t, 0, .8 * open)
	fx.lines(_still.bind(fx, r, c, R, open, click, s[2], sd, ink, t))
	fx.lines(_edge.bind(fx, c, R, open, click, s[2], mine, ink, int(r.mods.get("tier", 0)) if r.mods != null else 0, r.el))


## Each trap has its own cracks, roots, shore... (owner, v0.163): everything of it comes from this number, waiting and sprung.
static func seed_of(r: Dictionary) -> int: return r.get_or_add("seed", randi() % 1000)


# ---- what spreads: cracks and roots, another way each time

static var _nets := {}

## How something spreads from the middle, as wide as 1: branches [{pts, w: how thick, from, to: when it grows}], well shared out all round, each with
## forks that fill what is left between them, and each at its own pace. `kind`: fire, earth, seed (short), root (it winds), steam (one long crack).
static func net(kind: String, sd: int) -> Array:
	var key := "%s%d" % [kind, sd]
	if _nets.has(key): return _nets[key]
	if _nets.size() > 160: _nets.clear()
	var g := RandomNumberGenerator.new()
	g.seed = hash(key)
	var out := []
	var n: int = {"fire": g.randi_range(6, 8), "earth": g.randi_range(7, 9), "seed": g.randi_range(5, 6), "root": g.randi_range(8, 10), "steam": 2}[kind]
	var long: float = {"fire": .93, "earth": .97, "seed": .6, "root": 1.0, "steam": .80}[kind]
	var winds := kind == "root"
	var turn := g.randf() * TAU
	for i in n:
		var a := turn + (i + g.randf_range(-.2, .2)) * TAU / n
		var L := long * (g.randf_range(.86, 1.0) if i % 2 == 0 or kind == "steam" else g.randf_range(.72, .92))
		var from := g.randf_range(0, .14) if winds else 0.0
		var b := _branch(g, Vector2.ZERO, a, L, 11, winds, 1.0 if i % 2 == 0 else .82, from, g.randf_range(.5, 1.0) if winds else g.randf_range(.7, 1.0))
		# (however crooked, it ends where it was going: that is what keeps them well shared out)
		var end: Vector2 = b.pts[-1]
		var fit := Transform2D(a - end.angle(), Vector2.ONE * L / maxf(.05, end.length()), 0, Vector2.ZERO)
		b.pts = b.pts.map(func(p): return fit * p)
		out.append(b)
		# its forks, one side and the other
		var side := 1.0 if g.randf() < .5 else -1.0
		var spots: Array = [3, 6] if kind == "steam" else ([5, 8] if g.randf() < .55 else [4, 7]) if not winds else ([4, 7] if i % 2 else [6])
		if kind == "seed": spots = [5]
		for j: int in spots:
			var u := j / 10.0
			var way := (b.pts[j] as Vector2).angle_to_point(b.pts[j + 1]) + side * g.randf_range(.55, .95)
			var room := 1.02 - (b.pts[j] as Vector2).length()
			var l := minf(long * g.randf_range(.26, .42) * (1.25 - u * .6), room / maxf(.45, cos(way - a)))
			var at: float = lerpf(b.from, b.to, u)
			var f := _branch(g, b.pts[j], way, l, 6, winds, b.w * (1 - u) * .85 + .10, at, minf(1.0, at + g.randf_range(.25, .4)))
			out.append(f)
			if not winds and l > .25 and g.randf() < .6: out.append(_branch(g, f.pts[3], way - side * g.randf_range(.7, 1.1), l * .5, 4, false, f.w * .55, lerpf(f.from, f.to, .6), 1.0))
			side = -side
	out[0].id = key.hash()
	_nets[key] = out
	return out


static func _branch(g: RandomNumberGenerator, at: Vector2, a: float, L: float, n: int, winds: bool, w: float, from: float, to: float) -> Dictionary:
	var pts := [at]
	var bend := g.randf_range(-1, 1)
	var phase := g.randf() * TAU
	var zig := 1.0 if g.randf() < .5 else -1.0
	for j in range(1, n):
		var way := a + (bend * .35 * sin(j * .5) + .55 * sin(j * .85 + phase) if winds else zig * g.randf_range(.08, .52) + bend * .16)
		# (a crack doesn't turn at every step)
		if g.randf() < .75: zig = -zig
		at += Vector2.from_angle(way) * L / (n - 1) * (g.randf_range(.65, 1.35) if not winds else 1.0)
		pts.append(at)
	return {"pts": pts, "w": w, "from": from, "to": to, "rough": range(n).map(func(_j): return g.randf_range(.75, 1.25) if not winds else 1.0)}


## As much of a branch as has grown: its points, its widths and its tip; nothing yet, an empty list. `short`: only the first part of it.
static func _grown(b: Dictionary, c: Vector2, R: float, k: float, w: float, short := 1.0) -> Array:
	var q := clampf((k - b.from) / maxf(.01, b.to - b.from), 0, 1) * short
	if q <= .02: return []
	var n: int = b.pts.size() - 1
	var pts := []
	var wide := []
	var last := q * n
	for j in n + 1:
		var f := minf(j, last)
		var i := mini(int(f), n - 1)
		pts.append(c + (b.pts[i] as Vector2).lerp(b.pts[i + 1], f - i) * R)
		wide.append(w * b.w * b.rough[j] * pow(maxf(0, 1 - f / last), .75) * minf(1, .35 + q))
		if j >= last: break
	return [pts, wide]


## A whole net, as lines of one colour.
static func veins(fx: OrbFX, web: Array, c: Vector2, R: float, k: float, w: float, col: Color, short := 1.0) -> void:
	if k >= 1 and c != Vector2.ZERO:
		# (grown, it only changes in brightness: little by little)
		short = snappedf(short, .05)
		col.a = snappedf(col.a, .06)
		w = snappedf(w, .1)
		fx.baked("v%d %.1f %.1f %.2f %s" % [web[0].id, R, w, short, col.to_html()], c, veins.bind(fx, web, Vector2.ZERO, R, k, w, col, short))
		return
	for b in web:
		var g := _grown(b, c, R, k, w, short)
		if not g.is_empty() and g[0].size() > 1: fx.ribbon(g[0], g[1], col)


## The crack a jet of steam comes out of. `k`: how far along it runs; `wide`: how open it is.
static func _slit(fx: OrbFX, c: Vector2, R: float, sd: int, k: float, wide: float, a: float) -> void:
	var web := net("steam", sd)
	for q: Array in [[7.5, Color("#4a3430")], [5.2, Color("#120a0a")]]: veins(fx, web, c, R, k, q[0] * wide, Color(q[1], a))
	fx.disc(c, 4.4 * wide * k, Color("#120a0a", a))


## A snowflake: six arms alike, with another design each time.
static func _flake(fx: OrbFX, c: Vector2, R: float, sd: int, k: float, w: float, col: Color, col2: Color) -> void:
	if k >= 1 and c != Vector2.ZERO:
		col.a = snappedf(col.a, .06)
		col2.a = snappedf(col2.a, .06)
		w = snappedf(w, .1)
		fx.baked("f%d %.1f %.1f %s%s" % [sd, R, w, col.to_html(), col2.to_html()], c, _flake.bind(fx, Vector2.ZERO, R, sd, k, w, col, col2))
		return
	var turn := OrbFX.rnd(sd) * TAU
	var barbs := []
	var n := 3 + sd % 3
	for j in n: barbs.append([(j + .8 + .5 * OrbFX.rnd(sd * 3 + j)) / (n + .6), .14 + .22 * OrbFX.rnd(sd * 7 + j * 5) * (1.0 if j < n - 1 else .6)])
	var hexes := .14 + .12 * OrbFX.rnd(sd * 11)
	for i in 6:
		var d := Vector2.from_angle(turn + i * TAU / 6)
		var e := Vector2.from_angle(turn + (i + 1) * TAU / 6)
		fx.ribbon([c, c + d * R * k * .6, c + d * R * k], [w, w * .85, w * .35], col)
		if k > hexes:
			for h: float in [hexes, hexes * 2.1] if sd % 2 else [hexes]: fx.ribbon([c + d * R * h, c + e * R * h], [w * .6, w * .6], col2)
		for b: Array in barbs:
			var g := clampf((k - b[0]) / .22, 0, 1)
			if g <= 0: continue
			for s in [-1.0, 1.0]:
				var q: Vector2 = c + d * R * b[0]
				fx.ribbon([q, q + d.rotated(s * TAU / 6) * R * b[1] * g], [w * .75, w * .2], col)
		if sd % 3 != 1:
			# (thin needles between the arms)
			var m := Vector2.from_angle(turn + (i + .5) * TAU / 6)
			fx.ribbon([c + m * R * .12, c + m * R * (.36 + .2 * OrbFX.rnd(sd * 13)) * k], [w * .55, 0.0], col2)


static func _edge(fx: OrbFX, c: Vector2, R: float, open: float, click: float, ready: bool, mine: bool, ink: Array, tier: int, el: String) -> void:
	if not mine: fx.ring(c, R, 2.4 + 2.5 * click, Color(THEIRS, .9 * open))
	else:
		var col: Color = Color(Effects.rim(el), .95) if tier > 0 else Color(ink[0], .9 if ready else .6)
		if open >= 1: fx.baked("d%.1f %s" % [R, col.to_html()], c, dashes.bind(fx, Vector2.ZERO, R, 28, 2.6 if tier > 0 else 1.7, col))
		else: dashes(fx, c, R, 28, (2.6 if tier > 0 else 1.7) * open, Color(col, col.a * open))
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
			_embers(fx, c, R, sd, open, open + .35 * click, .8 + .2 * sin(t * 3.1 + sd), 1.0)
			for i in 5:
				var g := fposmod(t * .5 + i * .2, 1.0)
				fx.disc(c + Vector2.from_angle(i * 2.4 + sd) * R * .4 * OrbFX.rnd(sd + i * 7) + Vector2(2, -10) * g, 1.6 * (1 - g) * open, ink[1])
		"earth":
			# the ground pushed up along its cracks
			var web := net("earth", sd)
			for i in 16:
				var b: Dictionary = web[i % web.size()]
				var p: Vector2 = c + ((b.pts[mini(2 + i % 3, b.pts.size() - 1)] as Vector2) * (1.0 + .5 * OrbFX.rnd(sd + i)) + Vector2.from_angle(sd + i * 2.4) * .07).limit_length(.9) * R * open
				var q := (1.8 + 3.0 * OrbFX.rnd(sd * 3 + i)) * open
				fx.disc(p + Vector2(1, 1.4), q, Color(.16, .10, .06, .5))
				fx.disc(p, q, ink[i % 3])
			veins(fx, web, c + Vector2(.8, 1.3), R, open, 4.4 + 2 * click, Color(ink[0], .55))
			veins(fx, web, c, R, open, 3.9 + 2 * click, Color(.16, .10, .06, .95))
		"wind":
			for i in 4:
				var R1 := R * (.30 + .19 * i) * open
				_arc(fx, c, R1, t * (3.4 - .5 * i) + i * 1.9 + sd, 1.7, 1.5, Color(ink[0], .55))
				_arc(fx, c, R1 + 4, t * (3.4 - .5 * i) + i * 1.9 + sd + PI, 1.2, 1.1, Color(ink[1], .6))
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
		"steel":
			if open >= 1 and click <= 0: fx.baked("c%.1f" % R, c, _circle.bind(fx, Vector2.ZERO, R * .9, 1.0, 0.0, Color(ink[0], .95), Color(ink[2], .9), .8))
			else: _circle(fx, c, R * .9, open, 0.0, Color(ink[0], .95), Color(ink[2], .9), .8 + click)
		"plant":
			veins(fx, net("seed", sd), c, R, open, 3.4 + click, Color(.17, .12, .07, .85))
			for i in 9: fx.disc(c + Vector2.from_angle(i * TAU / 9 + .2) * (12 + 3 * OrbFX.rnd(sd + i)) * open, (3.2 + 1.6 * OrbFX.rnd(sd * 3 + i)) * open, Color("#5a4129") if i % 2 else Color("#7a5a38"))
			var k := open * (1 + .16 * click)
			_leaf(fx, c, -.6, 12.5 * k, Color("#1c1016"))
			_leaf(fx, c, -.6, 11 * k, Color("#7d5a2c"))
			_leaf(fx, c + Vector2(-1.4, -1.6) * k, -.6, 7 * k, Color("#b98a45"))
			fx.ribbon([c + Vector2(6, -4) * k, c + Vector2(11, -10) * k, c + Vector2(10, -15) * k], [1.3, 1.1, .5], ink[1])
			_leaf(fx, c + Vector2(13, -16) * k, -.4, 4.6 * k, ink[0])
		"light":
			_dawn(fx, c, R * 1.03 * open, t, sd, 1.0)
			_lamp(fx, c, open * (1 + .05 * click), t)
		"dark":
			# rags of shade that creep in from all round and join; then a shadow that is nobody's
			if open < 1:
				for i in 13:
					var q := clampf((open - .03 * i) / .6, 0, 1)
					if q > 0 and q < 1: _blot(fx, c + Vector2.from_angle(i * 2.4 + sd + .5 * (1 - q)) * R * lerpf(1.45 + .35 * OrbFX.rnd(sd + i), .38, q * q * (3 - 2 * q)), R * (.11 + .14 * OrbFX.rnd(sd * 3 + i)) * (.5 + .8 * q), sd + i, 0, Color(.07, .04, .11, .5 * sin(PI * minf(1, .12 + .8 * q))))
			_blot(fx, c, R * .96 * lerpf(.45, 1, open), sd, t, Color(.05, .03, .07, .46 * open))
			if click > 0: _blot(fx, c, R * (.96 + .03 * click), sd, t, Color(ink[1], .35 * click))
		"frost":
			fx.disc(c, R * .93 * open, Color(ink[1], .16))
			_flake(fx, c + Vector2(.6, 1.2), R * .90, sd, open, 1.7 + .9 * click, Color(ink[2], .7), Color(ink[2], .5))
			_flake(fx, c, R * .90, sd, open, 1.5 + .9 * click, Color(ink[0], .98), Color(ink[1], .95))


## Cracks with fire in them. `open`: how far they run; `wide`: how open; `hot`: how bright (0, only ash).
static func _embers(fx: OrbFX, c: Vector2, R: float, sd: int, open: float, wide: float, hot: float, a: float) -> void:
	var web := net("fire", sd)
	var ink := OrbFX.inks("fire")
	veins(fx, web, c, R, open, 6.4 * wide, Color(.12, .05, .03, .95 * a))
	fx.disc(c, 5.4 * wide, Color(.12, .05, .03, .95 * a))
	if hot <= 0: return
	# (it cools from the tips inward)
	veins(fx, web, c, R, open, 4.3 * wide, Color(ink[2], a), minf(1, .15 + hot))
	fx.disc(c, 4.0 * wide, Color(ink[2], a))
	veins(fx, web, c, R, open, 2.6 * wide, Color(ink[1], a * minf(1, hot * 1.3)), .74 * minf(1, hot))
	veins(fx, web, c, R, open, 1.5 * wide, Color(ink[0], a * minf(1, hot * 1.3)), .42 * minf(1, hot))
	fx.disc(c, 2.8 * wide * minf(1, hot * 1.3), Color(ink[1], a))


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
			var shut := smoothstep(D.pull, D.blow, x) - smoothstep(D.blow, D.blow + .14, x)
			# (what is left of it is drunk by the ground, from the shore inward)
			var dry := smoothstep(k * .52, k, x)
			fx.square(OrbFX.POOL, "water", c, R * 1.06, 0, (1.0 - .45 * shut) * (1 - .85 * dry * dry), w.seed, t, 0, sunk, 1 - smoothstep(.75, 1, dry))
		"frost": fx.square(OrbFX.RINK, "frost", c, R * 1.04, 0, 1 - pow(1 - clampf(x / .16, 0, 1), 3), w.seed, t, 0, 1 - smoothstep(k - .5, k, x) if x > k - .5 else 1.0)
		"sand": fx.square(OrbFX.PIT, "sand", c, R * 1.02, 0, minf(1, .9 + x * .6) * (1 - smoothstep(k - .45, k, x) * .8), w.seed, t, 0, fposmod(.42 * (x - .17 * (1 - exp(-x / .17))), 1.0), 1 - smoothstep(k - .15, k, x))
		"steam":
			# the crack stays open under the cloud, and closes from its ends once that is thinning
			var shut := smoothstep(k - .75, k - .08, x)
			if shut < 1: fx.low(_slit.bind(fx, c, R, w.seed, 1 - shut * .75, (1.35 - .35 * smoothstep(0, .3, x)) * (1 - shut), 1.0))
			if w.mine and x > .12: fx.square(OrbFX.CLOUD, "steam", c, R * 1.16, 0, clampf((x - .1) / (k - .45), 0, 1), w.seed, t, 0, .85)
	fx.lines(_under.bind(fx, w, c, R, x, k, t))


# ---- light and darkness

## Dawn on the ground round the lantern, with the shadow of its ribs sweeping slowly.
static func _dawn(fx: OrbFX, c: Vector2, r: float, t: float, sd: int, a: float) -> void:
	if r < 2: return
	for q in [[1.0, .10, "#ffc76e"], [.8, .12, "#ffdf86"], [.56, .16, "#fff0b4"], [.36, .2, "#fffbe6"]]: fx.disc(c, r * q[0] * (1 + .02 * sin(t * 3 + q[0] * 9)), Color(Color(q[2]), q[1] * a))
	for i in 8:
		var d := Vector2.from_angle(sd + t * .35 + i * TAU / 8)
		fx.ribbon([c + d * 24, c + d * r * .95], [1.5, r * .075], Color(.30, .18, .05, .10 * a))


## Seen from above: a bronze foot, glass all round with the light behind it, bars, a cap, and the thin handle over all.
static func _lamp(fx: OrbFX, c: Vector2, k: float, t: float) -> void:
	var r := 23.0 * k
	if r < 1.5: return
	var ink_ := Color("#5a3a10")
	fx.disc(c + Vector2(5, 7) * k, r * 1.1, Color(.04, .03, .02, .34))
	fx.disc(c, r * 1.1 + 1.6, ink_)
	fx.disc(c, r * 1.1, Color("#744a1a"))
	fx.disc(c - Vector2(.5, .7) * k, r * 1.04, Color("#e0b25a"))
	fx.disc(c, r * .95, Color("#3f2610"))
	for i in 6:
		var a0 := .26 + i * TAU / 6 + .05
		var a1 := .26 + (i + 1) * TAU / 6 - .05
		var w := .5 + .5 * sin(t * 5 + i * 2.1)
		for q in [[.9, "#ffd06a"], [.8 + .04 * w, "#ffeb9c"], [.64 + .06 * w, "#ffffff"]]:
			var pts := [c + Vector2.from_angle((a0 + a1) / 2) * r * .3]
			for j in 7: pts.append(c + Vector2.from_angle(lerpf(a0, a1, j / 6.0)) * r * q[0])
			fx.fan(pts, Color(q[1]))
	fx.disc(c, r * .47 + 1, ink_)
	fx.disc(c, r * .45, Color("#744a1a"))
	fx.disc(c - Vector2(.03, .04) * r, r * .38, Color("#a8742c"))
	fx.disc(c - Vector2(.07, .09) * r, r * .24, Color("#e0b25a"))
	for i in 6: fx.disc(c + Vector2.from_angle(.26 + (i + .5) * TAU / 6) * r * .35, r * .05, Color("#fff6c8"))
	fx.disc(c, r * .1, Color("#3f2610"))
	var side := Vector2.from_angle(-.55)
	var lean := side.orthogonal() * r * (.1 + .07 * sin(t * 2.2))
	var arch := range(13).map(func(i):
		var u = i / 6.0 - 1
		return c + side * u * r * 1.03 + lean * sqrt(maxf(0, 1 - u * u)))
	for q in [[r * .06 + 1.2, ink_], [r * .055, Color("#744a1a")], [r * .026, Color("#e0b25a")]]: fx.ribbon(arch, arch.map(func(_p): return q[0]), q[1])
	for i in [0, 12]: fx.disc(arch[i], r * .085, Color("#a8742c"))


## A shape with a slow, uneven edge.
static func _rim(a: float, sd: int, t: float) -> float: return 1 + .06 * sin(a * 2 + t * .7 + sd) + .04 * sin(a * 3 - t * 1.1 + sd * 2) + .016 * sin(a * 11 + t * 2)
static func _blot(fx: OrbFX, c: Vector2, r: float, sd: int, t: float, col: Color, deep := 0.0) -> void:
	if r < .6: return
	var n := 40 if r > 24 else 14
	var pts := [c + Vector2(.06, .1) * r * deep]
	for i in n + 1: pts.append(c + Vector2.from_angle(i * TAU / n) * r * _rim(i * TAU / n, sd, t))
	fx.fan(pts, col)


## A mouth of shadow in the ground, with its walls going down.
static func _maw(fx: OrbFX, c: Vector2, r: float, sd: int, t: float) -> void:
	if r < 1: return
	_blot(fx, c, r + 2, sd, t, Color("#0d0718"))
	for q in [[1.0, "#4a2d7e", 0.0], [.9, "#33205c", .05], [.75, "#1a1033", .12], [.55, "#08040f", .19]]: _blot(fx, c + Vector2(.6, 1) * q[2] * r * .6, r * q[0], sd, t, Color(q[1]))


static func _under(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, k: float, t: float) -> void:
	var ink := OrbFX.inks(w.el)
	var out := 1 - smoothstep(k * .7, k, x)
	match w.el:
		"fire":
			fx.disc(c, R * .86 * minf(x / .08, 1), Color(.08, .05, .04, .5 * out))
			_embers(fx, c, R * 1.03, w.seed, 1, 1.15, 1 - smoothstep(.55, 1.35, x), out)
			if w.mine:
				for i in EMBERS:
					var e := _ember(w, i)
					if x > e[1]: fx.disc(c + e[0], 9 * minf((x - e[1]) / .1, 1), Color(.10, .05, .04, .45 * out))
		"earth":
			veins(fx, net("earth", w.seed), c, R * lerpf(1, 1.16, minf(x / .1, 1)), 1, 7.0, Color(.16, .10, .06, .92 * out))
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
			_roots(fx, c, R * 1.04, w.seed, minf(x / .85, (k - x) / .5), t, ink)
		"light":
			if w.boom < 0: _dawn(fx, c, R * (1.03 + .62 * smoothstep(0, .35, x) * (.9 + .1 * sin(t * 3.2))), t, w.seed, 1.0)
		"dark":
			var d: Dictionary = TrapData.KINDS.dark
			var shut := smoothstep(.62, 1.0, x)
			var open := 1 - pow(1 - minf(1, x / .22), 3)
			if open < 1: _blot(fx, c, R * .96, w.seed, t, Color(.05, .03, .07, .46 * (1 - open)))
			_maw(fx, c, R * .96 * lerpf(.8, 1, open) * (1 - shut), w.seed, t)
			# claws of shade, all different, that bend in over who has fallen
			for q in [[.55, 1.0, 5.5, 1.0, 0.0], [2.35, .75, 4.4, 1.2, .05], [4.7, .9, 5.2, 1.1, .02]]:
				var e_ := sin(PI * clampf((x - q[4]) / .95, 0, 1))
				if e_ < .05 or shut > .9: continue
				var pts := []
				for j in 9:
					var u := j / 8.0
					pts.append(c + Vector2.from_angle(q[0] + w.seed + q[3] * u * e_ * .8) * R * .92 * (1 - shut) * (1 - u * .72 * q[1] * e_))
				fx.ribbon(pts, range(9).map(func(j): return (q[2] + 1.2) * (1 - j / 8.0)), Color("#0d0718"))
				fx.ribbon(pts, range(9).map(func(j): return q[2] * (1 - j / 8.0)), Color("#5a3a94"))
				fx.ribbon(pts, range(9).map(func(j): return q[2] * .35 * (1 - j / 8.0)), Color("#8a63c9"))
			# and the one each comes out through
			for o in w.get("outs", []):
				if o.t < 0 or o.p == Vector2.INF: continue
				var up := smoothstep(0, d.comes, x - o.t) * (1 - (smoothstep(.1, .5, x - o.hit) if o.hit >= 0 else 0.0))
				_maw(fx, o.p, (o.r + 15) * up, w.seed + 7, t)
		"frost": _flake(fx, c, R * .92, w.seed, 1, 1.5, Color(ink[0], .75 * out), Color(ink[0], .5 * out))


static func _rock(fx: OrbFX, at: Vector2, size: float, turn: float, a: float) -> void:
	var pic := Effects.flying("earth")
	if pic == null or size < 2: return
	fx._flush()
	fx.draw_set_transform(at, turn, Vector2.ONE * size / pic.get_width())
	fx.draw_texture(pic, -pic.get_size() / 2, Color(1, 1, 1, a))
	fx.draw_set_transform(Vector2.ZERO)


## Thick roots along the ground: each creeps out at its own pace, its tip feeling its way, and its thorns and leaves come out behind the tip.
static func _roots(fx: OrbFX, c: Vector2, R: float, sd: int, k: float, t: float, ink: Array) -> void:
	if k <= 0: return
	if k >= 1 and c != Vector2.ZERO:
		fx.baked("r%d %.1f" % [sd, R], c, _roots.bind(fx, Vector2.ZERO, R, sd, 1.0, 0.0, ink))
		return
	var all := []
	var web := net("root", sd)
	for i in web.size():
		var g := _grown(web[i], c, R, k, 3.6)
		if g.is_empty() or g[0].size() < 2: continue
		var q := clampf((k - web[i].from) / maxf(.01, web[i].to - web[i].from), 0, 1)
		if q < 1:
			var n: int = g[0].size()
			var side := ((g[0][n - 1] - g[0][n - 2]) as Vector2).normalized().orthogonal()
			g[0][n - 1] += side * 3.0 * sin(t * 11 + i * 2)
			g[1][n - 1] = .7
		g.append(q)
		all.append(g)
	# (all of one colour before the next, so that where they fork they are one)
	for g in all: fx.ribbon(g[0].map(func(p): return p + Vector2(1.6, 2.4)), g[1].map(func(v): return v + .8), Color(0, 0, 0, .25))
	for g in all: fx.ribbon(g[0], g[1].map(func(v): return v + 1.1), OrbFX.DARK)
	for g in all: fx.ribbon(g[0], g[1], ink[2])
	for g in all: fx.ribbon(g[0].map(func(p): return p + Vector2(-.5, -.7)), g[1].map(func(v): return v * .45), ink[1])
	for i in all.size():
		var pts: Array = all[i][0]
		for j in range(2, pts.size() - 1, 2):
			var out := clampf((all[i][2] * 10 - j) / 2.0, 0, 1)
			if out <= 0: continue
			var s := 1.0 if (j / 2 + i) % 2 else -1.0
			var way := ((pts[j + 1] - pts[j - 1]) as Vector2).normalized().rotated(1.15 * s)
			if (i + j / 2) % 3 == 0: _leaf(fx, pts[j] + way * 5.5 * out, way.angle(), 4.6 * out, ink[0] if i % 2 else ink[1])
			else: fx.ribbon([pts[j], pts[j] + way * 6.5 * out], [1.5, 0.0], ink[1])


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
			if x > D.pull - .04 and x < D.blow + .03: fx.square(OrbFX.CLOSE, "water", c, R * 1.3, 0, (x - D.pull + .04) / (D.blow - D.pull + .07), w.seed, t, w.tier)
			if x > D.blow and x < D.blow + .85: fx.square(OrbFX.SPOUT, "water", c, R * 1.12 * 1.5, 0, (x - D.blow) / .85, w.seed, t, w.tier)
		"earth": fx.square(OrbFX.PUFF, "earth", c, R * 1.4, 0, x / .9, w.seed, t, w.tier, .85)
		"wind":
			var D: Dictionary = TrapData.KINDS.wind
			if x < D.air + .1: fx.square(OrbFX.WHIRL, "wind", c, R * 1.18 * minf(1, .45 + x * 4) * (1 - smoothstep(D.air - .05, D.air + .1, x) * .6), 0, 1, w.seed, t, w.tier, 1, 1 - smoothstep(D.air, D.air + .1, x))
		"frost": if x < .5: fx.square(OrbFX.PUFF, "frost", c, R * .95, 0, x / .5, w.seed, t, w.tier, .5)
		"steam":
			if x < .6: fx.square(OrbFX.PUFF, "steam", c, R * 1.15, 0, x / .6, w.seed, t, w.tier, .95)
			if w.mine and x > .3: fx.square(OrbFX.CLOUD, "steam", c, R * 1.16, 0, clampf((x - .1) / (k - .45), 0, 1), w.seed, t, 0, .30)
	fx.lines(_over.bind(fx, w, c, R, x, k, t))


static func _over(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, k: float, t: float) -> void:
	var ink := OrbFX.inks(w.el)
	if w.el == "light": return _lantern(fx, w, c, R, x, t)
	if w.el == "dark":
		for o in w.get("outs", []):
			var q: float = (x - o.hit) / .26 if o.hit >= 0 else 2.0
			if q >= 1: continue
			for i in 7: LateFX._ray(fx, o.p, Vector2.from_angle(i * TAU / 7 + w.seed), 6 + 14 * q, (16 + 20 * OrbFX.rnd(w.seed + i)) * (.5 + q), 2.8 * (1 - q), Color("#eadcff"), Color("#5a3a94"))
		return
	var f := {"seed": w.seed, "ang": 0.0}
	if w.tier > 0: fx.ring(c, R * (1 + .35 * minf(x / .4, 1)), 3, Color(Effects.rim(w.el), .85 * maxf(0, 1 - x / .4)))
	match w.el:
		"fire": fx.bits(c, x / .7, 18, R * 1.5, 3.4, ink, f, PI, 1.0, false)
		"water":
			var D: Dictionary = TrapData.KINDS.water
			for i in 28:
				# drops, each on its own way and in its own time, that ring where they fall
				var late := .10 * OrbFX.rnd(w.seed + i * 5)
				var fall := .34 + .42 * OrbFX.rnd(w.seed * 3 + i * 7)
				var g: float = (x - D.blow - late) / fall
				if g <= 0 or g >= 1.6: continue
				var to: Vector2 = Vector2.from_angle(OrbFX.rnd(w.seed + i) * TAU) * R * (.55 + .85 * OrbFX.rnd(w.seed * 3 + i))
				if g < 1:
					var p: Vector2 = c + to * (1 - pow(1 - g, 1.7)) + Vector2(0, -34 * fall / .7 * sin(PI * g))
					var s: float = (5.0 - 1.2 * (i % 3)) * (.75 + .45 * sin(PI * g))
					fx.disc(p, s, ink[2])
					fx.disc(p + Vector2(.5, -.7), s * .7, ink[i % 2])
				elif i % 2 == 0: fx.ring(c + to, 2 + 9 * (g - 1) / .6, 1.5, Color(ink[0] if i % 4 else ink[1], .8 * (1.6 - g) / .6))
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
			var n: int = 8 + w.seed % 5
			var post := func(i: int) -> float: return w.seed + (i % n + .55 * (OrbFX.rnd(w.seed * 7 + i % n) - .5)) * TAU / n
			for i in n:
				var a: float = post.call(i) + OrbFX.rnd(int(tick / 3.0) + i) * .12
				var b: float = post.call(i + 1) + OrbFX.rnd(int(tick / 3.0) + (i + 1) % n) * .12
				fx.zap(c + Vector2.from_angle(a) * R, c + Vector2.from_angle(b) * R, (1.5 + 1.2 * hot) * left, tick * 3 + i, ink, ink[2], false)
			for i in 3 + int(3 * hot):
				var a := OrbFX.rnd(tick + i * 5) * TAU
				fx.zap(c + Vector2.from_angle(a) * R, c + Vector2.from_angle(a + 2.0 + 2.2 * OrbFX.rnd(tick * 3 + i)) * R, (.8 + 1.1 * hot) * left, tick * 7 + i, ink, ink[2], false)
			for i in n: fx.disc(c + Vector2.from_angle(post.call(i)) * R, (2.2 + 1.5 * hot) * left, ink[0])
			for e in w.got:
				if not is_instance_valid(e) or e.hp <= 0: continue
				for i in 4: fx.zap(e.position + Vector2.from_angle(i * 1.6 + tick) * e.r * .5, e.position + Vector2.from_angle(i * 1.6 + tick + .7) * (e.r + 7 + 8 * hot), 1.3, tick * 5 + i, ink, ink[2])
		"steel":
			# from the middle outward, in waves: the great one, those round it, and a hedge at the edge; and they go down again the same way
			# (once they are all up they keep still)
			if x > .42 and x < k - .35: fx.baked("s%d %.1f" % [w.seed, R], c, _hedge.bind(fx, Vector2.ZERO, R, w.seed, .5, 2.0, ink))
			else: _hedge(fx, c, R, w.seed, x, k, ink)
			fx.bits(c, x / .55, 26, R * 1.35, 4.2, ink, f, PI, 2.4, false)
			if x < .16: fx.ring(c, R * (.3 + 5 * x), 7 * (1 - x / .16), Color(ink[0], .9))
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


## All the blades of a trap of steel.
static func _hedge(fx: OrbFX, c: Vector2, R: float, sd: int, x: float, k: float, ink: Array) -> void:
	var up := func(late: float) -> float:
		var g: float = clampf((x - late) / .085, 0, 1)
		return g * (1 + .30 * sin(PI * clampf((x - late) / .17, 0, 1))) * (1 - smoothstep(k - .34 + late, k - .16 + late, x))
	for q: Array in [[12, .86, .34, 5.2, .13], [8, .50, .47, 7.0, .06]]:
		var from := OrbFX.rnd(sd * 5 + q[0]) * TAU
		for i: int in q[0]:
			var s: int = sd + i * 13 + q[0]
			var a: float = from + (i + (OrbFX.rnd(s) - .5) * .55) * TAU / q[0]
			var tall: float = up.call(q[4] + .035 * OrbFX.rnd(s * 3))
			_blade(fx, c + Vector2.from_angle(a) * R * q[1] * (.94 + .12 * OrbFX.rnd(s * 7)), a + (OrbFX.rnd(s * 5) - .5) * .5, R * q[2] * (.78 + .44 * OrbFX.rnd(s * 11)) * tall, q[3] * minf(1, tall * 1.5), ink)
	_great(fx, c, R * .66, sd, up.call(0.0), x, ink)


## A blade come out of the ground, seen from above: it leans out, narrow at its foot, wide at its shoulder and with an edge along it.
static func _blade(fx: OrbFX, foot: Vector2, a: float, L: float, w: float, ink: Array) -> void:
	if L < 3: return
	var d := Vector2.from_angle(a)
	var o := d.orthogonal() * w
	var tip := foot + d * L
	var wide := foot + d * L * .3
	fx._plain([foot + Vector2(3, 5), wide + o + Vector2(5, 8), tip + Vector2(6, 9), wide - o + Vector2(5, 8)], Color(0, 0, 0, .28))
	for i in 5: fx._bit(foot + Vector2.from_angle(a + PI + (i - 2) * .75) * w * 1.05, w * (.42 + .1 * (i % 2)), a + i, Color("#5b4c3c") if i % 2 else Color("#3c3026"), false)
	fx._plain([foot - o * .75 - d * 2, wide - o * 1.28, tip + d * 4, wide + o * 1.28], OrbFX.DARK)
	fx._plain([foot - o * .75 - d * 2, wide + o * 1.28, foot + o * .75 - d * 2], OrbFX.DARK)
	# (the side toward the light, and the other)
	var lit := o.dot(Vector2(-.5, -.85)) > 0
	fx._plain([foot, foot - o * .6, wide - o, tip], ink[2] if lit else ink[0])
	fx._plain([foot, tip, wide + o, foot + o * .6], ink[0] if lit else ink[2])
	fx.ribbon([foot + d * L * .08, wide, tip], [.5, 1.1, 0.0], ink[1])


## The great blade in the middle, that comes straight up at you: four edges and four hollows, its point in the very centre.
static func _great(fx: OrbFX, c: Vector2, L: float, sd: int, k: float, x: float, ink: Array) -> void:
	if k <= .03: return
	var turn := OrbFX.rnd(sd * 17) * TAU
	var pts := []
	for i in 8:
		var far := L * (1.0 if i % 4 == 0 else .82) * (.93 + .14 * OrbFX.rnd(sd + i)) if i % 2 == 0 else L * .27
		pts.append(Vector2.from_angle(turn + i * TAU / 8) * far * k)
	for i in 11:
		# the ground it breaks
		var a := turn + i * TAU / 11
		fx._bit(c + Vector2.from_angle(a) * L * (.42 + .1 * OrbFX.rnd(sd + i)) * minf(1, k), 7.5 * (.6 + .6 * OrbFX.rnd(sd * 3 + i)), a * 3, Color("#5b4c3c") if i % 2 else Color("#3c3026"), false)
	for q in 2:
		var grow := 1.10 if q == 1 else 1.0
		var off := c if q == 1 else c + Vector2(7, 11) * k
		for i in 8: fx._plain([off, off + pts[i] * grow, off + pts[(i + 1) % 8] * grow], OrbFX.DARK if q == 1 else Color(0, 0, 0, .3))
	for i in 8:
		var m: Vector2 = (pts[i] + pts[(i + 1) % 8]).normalized()
		var side := m.rotated(PI / 2 * (1 if i % 2 == 0 else -1) * .8).dot(Vector2(-.5, -.85))
		fx._plain([c, c + pts[i], c + pts[(i + 1) % 8]], ink[0] if side > .25 else ink[1] if side > -.35 else ink[2])
	for i in [0, 2, 4, 6]: fx.ribbon([c, c + pts[i] * .96], [1.3, 0.0], Color.WHITE)
	# a gleam at its point
	var g := maxf(0, 1 - absf(x - .20) / .16)
	if g > 0: for i in 4: fx.ribbon([c, c + Vector2.from_angle(i * TAU / 4 + .4) * 30 * g * (1.0 if i % 2 else .6)], [3.2 * g, 0.0], Color.WHITE)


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


static func _lantern(fx: OrbFX, w: Dictionary, c: Vector2, R: float, x: float, t: float) -> void:
	if w.boom < 0:
		var near := 1 - smoothstep(0, .22, TrapData.KINDS.light.calls - x)
		_lamp(fx, c, 1 + .02 * sin(t * 3.2) + .16 * near, t)
		for i in 9:      # (motes that go in to it)
			var e := fposmod(t * .55 + i / 9.0, 1.0)
			var p := c + Vector2.from_angle(i * 2.4 + e * .9 + w.seed) * R * lerpf(1.6, .4, e)
			LateFX._star(fx, p, 4.5 * sin(PI * e), .3 + i, LateFX.RIM)
			LateFX._star(fx, p, 3.4 * sin(PI * e), .3 + i, LateFX.PALE)
		return
	var q: float = (x - w.boom) / TrapData.KINDS.light.gone
	if q >= 1: return
	var o := 1 - pow(1 - q, 3)
	var edge: Color = Effects.rim("light") if w.tier > 0 else Color("#5a3a10")
	fx.disc(c, R * minf(1, .5 + o), Color(LateFX.SOFT, .42 * (1 - q)))
	if q < .3:
		var pts := [c]
		for i in 33: pts.append(c + Vector2.from_angle(i * TAU / 32) * R * (.5 + .9 * q) * (1.0 if i % 2 else .68 + .2 * OrbFX.rnd(w.seed + i)))
		fx.fan(pts.map(func(p): return c + (p - c) * 1.05), edge)
		fx.fan(pts, LateFX.GOLD)
		fx.fan(pts.map(func(p): return c + (p - c) * .84), LateFX.PALE)
		fx.fan(pts.map(func(p): return c + (p - c) * .62), LateFX.WHITE)
	# rays of different lengths, hollow in the middle as they go
	for i in 12:
		var far: float = R * (.62 + .36 * OrbFX.rnd(w.seed * 3 + i))
		LateFX._ray(fx, c, Vector2.from_angle(i * TAU / 12 + .2 * OrbFX.rnd(w.seed + i)), lerpf(8, far * .85, q * q), lerpf(far * .5, far, o), (3.0 + 2.6 * OrbFX.rnd(w.seed + i * 5)) * (1 - q * q), LateFX.PALE if i % 3 else LateFX.GOLD, edge)
	for i in 12:      # (and its glass)
		var p := c + Vector2.from_angle(i * 2.4 + w.seed) * R * (.2 + .78 * OrbFX.rnd(w.seed + i * 7) * o)
		var s := 5.0 * (1 - q * q)
		var v := Vector2.from_angle(i + q * 6)
		fx._plain([p - v * s - v.orthogonal() * s, p + v * s * 1.3, p + v.orthogonal() * s * 1.2], edge)
		fx._plain([p - v * s * .6 - v.orthogonal() * s * .6, p + v * s * .8, p + v.orthogonal() * s * .7], LateFX.PALE if i % 2 else LateFX.GOLD)

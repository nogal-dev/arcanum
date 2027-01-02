class_name RingFX
## How the circling shields look (v0.217, docs/escudos-giratorios.md; what they do, Rings). Their bodies come drawn, in sheets of frames (tools/carto/rings.cjs); lightning, trails, sparks, glows and shadows are painted live.
## On the ground: shadows, spills, burnt grass and what goes under the creatures; top: over the creatures; over: what stays over you.

const SQ := 48.0
## Each sheet: how many squares wide its frames are (eight a row).
const SHEETS := {"wall": 3.2, "fly": 4.4, "blast": 3.4, "bubble": 1.15, "big": 1.9, "pop": 4.2, "moon": .9, "crumble": 3.9, "whirl": 1.5, "waft": 2.3, "disc": 1.0, "spin": 1.0, "broken": 3.2, "hand": 1.9, "grab": 2.2, "falls": 1.9,
	"leaf": 1.6, "scraps": 2.9, "juice": 2.2, "spores": 4.0, "flake": 1.4, "shard": .95, "chips": 2.6, "rime": 3.7, "pot": 1.9, "puff": 4.2, "boom": 4.4, "sherds": 4.0, "halo": 1.8, "hoop": 4.3, "opens": 3.0, "column": 4.4,
	"mask": 1.8, "gulp": 1.8, "thrown": 3.0, "worn": 1.3, "pool": 1.5, "fist": 1.8, "smoke": 2.4}
## Those with fewer than eight frames.
const SHORT := {"shard": 3, "worn": 3, "fist": 1}
const OF := {"fire": ["wall", "fly", "blast"], "water": ["bubble", "big", "pop"], "earth": ["moon", "crumble"], "wind": ["whirl", "waft"], "lightning": [], "steel": ["disc", "spin", "broken"], "plant": ["leaf", "scraps", "juice", "spores"],
	"frost": ["flake", "shard", "chips", "rime"], "sand": ["hand", "grab", "falls"], "steam": ["pot", "puff", "boom", "sherds"], "light": ["halo", "hoop", "opens", "column"], "dark": ["mask", "gulp", "thrown", "worn", "pool", "fist", "smoke"]}
const VOLT := ["#e8a21c", "#ffe14a", "#fffbd6"]
const VOLTS := ["#fffbd6", "#ffe14a"]
const VOLT_EDGE := Color("#5a3606")
static var _pics := {}
static var _asked := {}
static var _soft: GradientTexture2D


static func ready(el: String) -> void:
	for n in OF.get(el, []):
		if _pics.has(n) or _asked.has(n): continue
		_asked[n] = 1
		ResourceLoader.load_threaded_request("res://assets/spells/rings/%s.webp" % n)


static func _tex(n: String) -> Texture2D:
	if not _pics.has(n):
		var f := "res://assets/spells/rings/%s.webp" % n
		_pics[n] = ResourceLoader.load_threaded_get(f) if _asked.has(n) else load(f)
	return _pics[n]


static func pic(fx: OrbFX, n: String, i: int, p: Vector2, a := 0.0, k := 1.0, al := 1.0, tint := Color.WHITE) -> void:
	if al <= .01 or k <= .01: return
	fx._flush()
	var tex := _tex(n)
	var c := tex.get_width() / float(SHORT.get(n, 8))
	fx.draw_set_transform(p, a, Vector2.ONE * k * SHEETS[n] * SQ / c)
	fx.draw_texture_rect_region(tex, Rect2(-c / 2, -c / 2, c, c), Rect2(i % 8 * c + .5, i / 8 * c + .5, c - 1, c - 1), Color(tint, al))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)


## One drawn from each of sixteen sides, `more` frames of each: the nearest, turned the little that is left.
static func side(fx: OrbFX, n: String, from: int, p: Vector2, a: float, k := 1.0, al := 1.0, more := 1, j := 0) -> void:
	var s := roundi(a / (TAU / 16))
	pic(fx, n, from + posmod(s, 16) * more + j, p, a - s * TAU / 16, k, al)


## A glow: flat light round something.
static func glow(fx: OrbFX, p: Vector2, r: float, c: Color) -> void:
	if c.a <= .01: return
	if _soft == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		_soft = GradientTexture2D.new()
		_soft.gradient = g
		_soft.width = 64
		_soft.height = 64
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(.5, .5)
		_soft.fill_to = Vector2(1, .5)
	fx._flush()
	fx.draw_texture_rect(_soft, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, c)


static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, clampf(x, 0, 1))
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _frame(x: float, a: int, n: int) -> int: return a + clampi(int(x * n), 0, n - 1)
## What breaks has its frames closer together at the beginning.
static func _ex(t: float, secs: float, a: int, n: int) -> int: return a + clampi(int(pow(clampf(t / secs, 0, 1), 1 / 1.6) * n), 0, n - 1)


# ---------- what goes round

## How big one of them is: fire's, more with each that has gone.
static func _fire_k(w: Dictionary) -> float:
	var n := Rings.on(w).size()
	var want: float = [.66, .66, .48, .35, .35][mini(n, 4)] / .66
	w.fk = lerpf(w.get("fk", want), want, .09)
	return w.fk
static func _pot(r: Dictionary) -> int: return mini(r.n, 3)
## They bob a little.
static func _at(w: Dictionary, r: Dictionary) -> Vector2:
	var p := Rings.at(w, r)
	if w.el == "fire": p += (p - w.c).normalized() * (9.6 + 1.5 * (_fire_k(w) * .66 - .35) * SQ) * Rings.grown(w, r)
	if w.el == "frost" and not w.get("bits", []).is_empty(): p += (p - w.c).normalized() * 14
	return p + Vector2(0, sin(w.t * 2.6 + r.i * 2) * 1.4)


static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.RINGS: fx.lines(_ground.bind(fx, w, t))
	for e: Enemy in Run.E: if e.has_meta("masked"): fx.lines(_shade_of.bind(fx, e, t))


static func _shadow(fx: OrbFX, p: Vector2, r: float, high := 1.0, al := .28) -> void: fx.disc(p + Vector2(4, 11) * high, r, Color(.05, .04, .03, al))


static func _ground(fx: OrbFX, w: Dictionary, t: float) -> void:
	for r in Rings.on(w):
		var g := Rings.grown(w, r)
		var p := _at(w, r)
		match w.el:
			"fire": glow(fx, p, 78 * _fire_k(w) * g + 24, Color(1, .6, .2, .34))
			"light":
				glow(fx, p, 62 * g, Color(1, .92, .6, .4))
				_shadow(fx, p, 14 * g, 1, .14)
			"lightning": glow(fx, p, 42 * g, Color(1, .88, .35, .34))
			"wind": pic(fx, "whirl", int((t + r.i * .5) / 1.708 * 32) % 32, p, 0, g * .42 / .6)
			"steam":
				_shadow(fx, p, 19 * g, .7)
				if r.red >= 0: glow(fx, p, 62, Color(1, .55, .24, .5))
			_: _shadow(fx, p, {"water": 18, "earth": 15, "steel": 14, "plant": 17, "frost": 16, "sand": 14, "dark": 16}.get(w.el, 15) * g)
	for s in w.get("bits", []): if w.t > s.t: _shadow(fx, Rings.bit_at(w, s), 5, .8, .25)
	for q in w.out:
		match q.k:
			"wind":
				var left: float = seg(q.t, K(w).stays - .4, K(w).stays)
				if left <= 0: pic(fx, "whirl", int(t / 1.366 * 32) % 32, q.p, 0, .84 / .6 * lerpf(.6, 1, eo(q.t / .2)))
				else: pic(fx, "waft", _frame(left, 0, 8), q.p, 0, .84 / .6)
			"bubble": _shadow(fx, q.p + Vector2(4, 16), q.size * 36, 1, .2)
			"fire": glow(fx, q.p, 110, Color(1, .6, .2, .4))
			"light":
				if q.on < 0: glow(fx, q.p, 62, Color(1, .92, .6, .4))
				else:
					glow(fx, q.p, 110, Color(1, .93, .62, .42 * (1 - seg(q.on, 1.0, 1.5))))
					var y: float = q.on - (K(w).opens + K(w).falls)
					if y > -.1: pic(fx, "column", _frame((y + .1) / .95, 0, 16), q.p, 0, 1.0)
			_: if q.on < 0: _shadow(fx, q.p, 15, 1.2)
	for f in w.fx: _fx_ground(fx, w, f, t)


static func K(w: Dictionary) -> Dictionary: return RingData.KINDS[w.el]


static func _fx_ground(fx: OrbFX, w: Dictionary, f: Dictionary, t: float) -> void:
	var x: float = f.t
	match f.k:
		"blast":
			# (burnt ground, as far as it hurt)
			if x > .05:
				var al := .5 * (1 - seg(x, f.life * .55, f.life))
				for z in 2:
					var l := [f.p]
					for i in 29: l.append(f.p + _dir(i * TAU / 28) * f.R * SQ * [.92, .6][z] * eo(x / .25) * (.84 + .1 * sin(i % 28 * TAU / 28 * 3 + f.seed) + .12 * _rnd(i % 28 * 7 + f.seed + z * 50)))
					fx.fan(l, Color(.08, .055, .035, al * [.6, .7][z]))
			if x < .3: glow(fx, f.p, f.R * SQ * 2.1, Color(1, .74, .35, .55 * (1 - x / .3)))
		"whirl":
			if x < .4: pic(fx, "whirl", int(t / 1.1 * 32) % 32, f.p, 0, lerpf(.42, f.R, eo(x / .2)) / .6)
			else: pic(fx, "waft", _frame((x - .4) / .3, 0, 8), f.p, 0, f.R / .6)
		"spores": pic(fx, "spores", _ex(x, 3.0, 0, 16), f.p, 0, f.R / 1.35)
		"rime": pic(fx, "rime", _ex(x, 2.2, 0, 12), f.p, 0, f.R / 1.5)
		"pop": pic(fx, "pop", _ex(x, 1.65, 0, 14), f.p, 0, f.R / .8)
		"grains", "palm": if x > .3: pic(fx, "falls", _ex(x - .3, maxf(.1, f.life - .3), 0, 10), f.p, 0, .9)
		"fell":
			var al := 1 - seg(x, f.life - .3, f.life)
			for i in 3: fx.disc(f.p, [34, 27, 17][i] * eo(x / .12), Color(["#a57f45", "#cfa968", "#edd29a"][i], .85 * al))
		"splash": pic(fx, "juice", _ex(x, 1.05, f.n * 8, 8), f.p, 0, 1)
		"swallow", "fist":
			if f.k == "swallow": pic(fx, "pool", int(t * 9) % 12, f.p, 0, .46 / .6 * eo(seg(x, .05, .25)) * (1 - eio(seg(x, .3, .56))))
			else: pic(fx, "pool", int(t * 9) % 12, f.p, 0, .44 / .6 * eo(seg(x, .1, .4)) * (1 - eio(seg(x, .85, 1.2))))


## The one who wears a mask has somebody else's shadow.
static func _shade_of(fx: OrbFX, e: Enemy, t: float) -> void:
	var m: Dictionary = e.get_meta("masked")
	pic(fx, "pool", int(t * 9) % 12, e.position + Vector2(3, 4), 0, (e.r + 9) / 24.0 / .6 * .5 * 1.25 * eo((Run.time - m.from) / .3), .7)


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.RINGS: fx.lines(_top.bind(fx, w, t))
	for e: Enemy in Run.E: if e.has_meta("masked"): fx.lines(_worn.bind(fx, e))


static func _top(fx: OrbFX, w: Dictionary, t: float) -> void:
	if w.el == "lightning": _volts(fx, w, t)
	for r in Rings.on(w):
		_one(fx, w, r, _at(w, r), r.a, Rings.grown(w, r), t)
	for s in w.shots:
		var p := Rings.shot_at(w, s)
		_shadow(fx, p, s.r * .8, 1, .2)
		Effects.orb(fx, p, s.r * .9, s.el, 0, t, "orb", _dir(s.a + PI / 2), 20.0)
	for s in w.get("bits", []): _splinter(fx, w, s, t)
	for q in w.out: _thrown(fx, w, q, t)
	for f in w.fx: _fx_top(fx, w, f, t)


## One of them, where it is.
static func _one(fx: OrbFX, w: Dictionary, r: Dictionary, p: Vector2, a: float, g: float, t: float) -> void:
	var near: bool = w.t - r.get("called", -9.0) < .12
	r.up = move_toward(r.get("up", 0.0), 1.0 if near else 0.0, .09)
	var up: float = r.up
	match w.el:
		"fire":
			var k := _fire_k(w)
			var hot := clampf((k * .66 - .35) / .31, 0, 1)
			pic(fx, "wall", (0 if hot < .25 else 16 if hot < .75 else 32) + int(t * 12 + r.i * 5) % 16, p, a, k * g * (1 + .1 * up))
		"water":
			if not r.full.is_empty(): Effects.orb(fx, p, r.full.r * .9, r.full.el, 0, t, "orb", _dir(a + t * 2), 20.0)
			pic(fx, "bubble", int(t * 8 + r.i * 11) % 32, p, 0, .39 / .45 * g * (1.12 if not r.full.is_empty() else 1.0))
		"earth": pic(fx, "moon", int(t * 2.3 / TAU * 32 + r.i * 10) % 32, p, 0, .33 / .37 * g)
		"steel":
			if up > .5: side(fx, "disc", 64, p, a, .9 * g)
			elif g < .7: pic(fx, "spin", int(t * 20) % 8, p, 0, .9 * g)
			else: side(fx, "disc", 0, p, a, .9 * g, 1, 4, int(t * 3 / (TAU / 16)) % 4)
		"plant": side(fx, "leaf", clampi(roundi(Rings.age(w) * 2), 0, 4) * 16, p, a, .44 / .46 * g * (1 + .06 * sin(t * 2.2 + r.i)))
		"frost":
			side(fx, "flake", 0, p, a, .5 / .52 * g)
			var gl := fposmod(t * .7 + r.i * .37, 1)
			if gl < .25: _star(fx, p + _dir(r.i * 2 + floorf(t * .7 + r.i * .37) * 2.4) * 13, 6.5 * lens(gl * 4))
		"sand": side(fx, "hand", 0, p, a, g * (1 + .2 * up), 1, 4, int(t * 9 + r.i) % 4)
		"steam":
			var n := 3 if r.red >= 0 else mini(_pot(r), 2)
			var hit: float = lens(seg(w.t - r.struck, 0, .24)) * 6
			pic(fx, "pot", n * 8 + int(t * 12 + r.i * 3) % 8, p - _dir(a) * hit + (Vector2(sin(t * 60), cos(t * 53)) * 1.6 * seg(w.t - r.red, .6, 2) if r.red >= 0 else Vector2.ZERO), 0, .36 / .38 * g)
		"light": pic(fx, "halo", int((t + r.i * .4) / 1.7453 * 16) % 16, p, a, .46 / .5 * g * (1 + .08 * up))
		"dark":
			if up > .5: pic(fx, "gulp", r.i % 3 * 6, p, a, g)
			else: side(fx, "mask", r.i % 3 * 16, p, a, g)


static func _star(fx: OrbFX, p: Vector2, r: float, c := Color.WHITE) -> void:
	if r < .5: return
	var pts := []
	for i in 8: pts.append(p + _dir(i * PI / 4 + .4) * (r if i % 2 == 0 else r * .24))
	fx.fan([p] + pts + [pts[0]], c)


static func _splinter(fx: OrbFX, w: Dictionary, s: Dictionary, t: float) -> void:
	var x: float = w.t - s.t
	if x < 0: return
	var p := Rings.bit_at(w, s)
	var q := eio(seg(x, .16, .72))
	var a := lerp_angle(s.a + (1 if s.j % 2 else -1) * 7 * x, s.a + .09 * sin(t * 2.3 + s.j * 2.4), q)
	pic(fx, "shard", int(s.j) % 3, p, a, eo(x / .1) * .84)
	var gl := fposmod(t * .55 + s.j * .37, 1) / .16
	if gl < 1 and x > .8: _star(fx, p + _dir(a) * 15, 6 * lens(gl))


# ---- lightning, all of it live

static func _volts(fx: OrbFX, w: Dictionary, t: float) -> void:
	var l: Array = Rings.on(w)
	l.sort_custom(func(a, b): return fposmod(a.a, TAU) < fposmod(b.a, TAU))
	var R := Rings.R(w)
	var beat = int(t * 14) + w.seed
	for k in l.size():
		var r: Dictionary = l[k]
		var g := Rings.grown(w, r)
		if g < .2: continue
		if l.size() > 1 and g > .7:
			# the cable, round you to the next
			var to: Dictionary = l[(k + 1) % l.size()]
			var d := fposmod(to.a - r.a, TAU)
			if l.size() == 2 and d > PI + .8: continue
			var a0: float = r.a + .44
			var n := maxi(1, roundi((d - .88) / .6))
			_cable(fx, range(n + 1).map(func(j): return w.c + _dir(a0 + (d - .88) * j / n) * R), 2.1, beat + k * 9, fposmod(t * 1.4 + k * .37, 1))
		_arc(fx, w.c, R * (.3 + .7 * g), r.a, g * (1 + .25 * r.get("up", 0.0)), beat + r.i * 31, t)


## A cable through those points, and a charge that runs along it (u, 0 to 1).
static func _cable(fx: OrbFX, l: Array, wide: float, s: int, u: float) -> void:
	for j in l.size() - 1: fx.bolt(l[j], l[j + 1], wide, s + j * 3, VOLTS, VOLT_EDGE, false, false)
	var x := u * (l.size() - 1)
	var k := mini(int(x), l.size() - 2)
	var pts := OrbFX.broken(l[k], l[k + 1], s + k * 3)
	var y := (x - k) * (pts.size() - 1)
	var i := mini(int(y), pts.size() - 2)
	var p: Vector2 = pts[i].lerp(pts[i + 1], y - i)
	fx.disc(p, 4.4, VOLT_EDGE)
	fx.disc(p, 3.2, Color(VOLT[1]))
	fx.disc(p, 1.8, Color.WHITE)


## One of the coils: a great bow with a thin thread inside, and its two ends.
static func _arc(fx: OrbFX, c: Vector2, R: float, a: float, k: float, s: int, t: float) -> void:
	var A := c + _dir(a - .44 * k) * R
	var B := c + _dir(a + .44 * k) * R
	var high := 13.0 + 1.5 * sin(t * 9 + s % 7)
	var bow := []
	var wide := []
	for i in 12:
		var u := i / 11.0
		var odd: float = (_rnd(s * 3 + i * 5) - .5) * 7 * lens(u)
		bow.append(c + _dir(a + lerpf(-.44, .44, u) * k) * (R + high * pow(lens(u), .7) + odd))
		wide.append(lerpf(3.2, 7.6, lens(u)) * k)
	fx.fan([c + _dir(a) * (R + 3)] + bow, Color(1, .91, .54, .4 * k))
	fx.bolt(A, B, 2.0 * k, s + 5, VOLTS, VOLT_EDGE, false, false)
	for q in [[1.0, 2.6, VOLT_EDGE], [1.0, 0.0, Color(VOLT[0])], [.68, 0.0, Color(VOLT[1])], [.32, 0.0, Color(VOLT[2])]]:
		fx.ribbon(bow, wide.map(func(x): return x * q[0] + q[1]), q[2])
	for e in [A, B]:
		fx.disc(e, 5.2 * k, VOLT_EDGE)
		fx.disc(e, 4.0 * k, Color(VOLT[1]))
		fx.disc(e, 2.3 * k, Color(VOLT[2]))


static func _shock(fx: OrbFX, p: Vector2, r: float, t: float) -> void:
	var f := int(t * 17)
	for n in 3:
		var b := n * 2.1 + _rnd(f / 2 * 3 + n) * 1.5
		fx.bolt(p + _dir(b) * r, p + _dir(b + .6 + .35 * _rnd(f + n)) * r * 1.15, 2, f + n * 9, VOLTS, VOLT_EDGE, true, false)


# ---- thrown

static func _thrown(fx: OrbFX, w: Dictionary, q: Dictionary, t: float) -> void:
	var k: float = lerpf(1, .85, 1.0 if q.get("k_", 1.0) < 1 else 0.0)
	var back := -_dir(q.get("a", 0.0))
	match q.k:
		"fire":
			pic(fx, "fly", int(t * 14) % 8, q.p, q.a, [.55, .75, 1.05][q.n] * k)
			for j in 9:
				var v := fposmod(t * 2.6 + j / 9.0, 1)
				fx.disc(q.p + back * (30 + 46 * v) + back.orthogonal() * (_rnd(j) - .5) * 30, 2.4 * (1 - v), Color("#ffd860") if j % 3 else Color("#ee6a20"))
		"water":
			if not q.full.is_empty(): Effects.orb(fx, q.p, q.full.r * .9, q.full.el, 0, t, "orb", -back, 20.0)
			pic(fx, "bubble", int(t * 14) % 32, q.p, 0, .41 / .45 * k)
			for j in 7:
				var v := fposmod(t * 3 + j / 7.0, 1)
				var o: Vector2 = q.p + back * (18 + 32 * v) + back.orthogonal() * (_rnd(j) - .5) * 18
				fx.disc(o, 3.2 * (1 - v) + .8, Color("#12305c"))
				fx.disc(o, 2.6 * (1 - v), Color("#8fccff"))
		"bubble":
			var x: float = q.t
			var e = q.e
			if is_instance_valid(e): pic(fx, "big", int(t * 6) % 24, e.position + Vector2(-4, -26) * Artifacts.lift(e), 0, q.size / .8 * lerpf(.5, 1, eo(x / .28)))
		"earth":
			pic(fx, "moon", int(t * 9 / TAU * 32) % 32, q.p, 0, k)
			for i in q.shots.size():
				var s: Dictionary = q.shots[i]
				var u := eio(seg(q.t, .04 * i, .4 + .06 * i))
				var p: Vector2 = s.at.lerp(q.p + back * (26 + 15 * i) + back.orthogonal() * sin(t * 8 + i * TAU / 3) * 9, u)
				Effects.orb(fx, p, s.r * .9, s.el, 0, t, "orb", -back, 20.0)
		"lightning":
			if q.on < 0: _arc(fx, q.p + back * RingData.ROUND, RingData.ROUND, q.a, 1.2 * k, int(t * 14), t)
			else: _shock(fx, q.p, (q.e.r if is_instance_valid(q.get("e")) else 10) + 6, t)
		"steel":
			if q.get("rest", 0.0) <= 0:
				fx.ribbon([q.p + back * 54, q.p + back * 24, q.p], [.2, 5, 11], Color(.93, .96, .98, .32))
			pic(fx, "spin", int(fposmod(t * 17 / (TAU / 4), 1) * 8), q.p, 0, .9 * k)
		"plant": side(fx, "leaf", q.n * 32, q.p, q.a, k * (1 + .15 * sin(t * 9)))
		"frost":
			if not q.has("bare"): pic(fx, "flake", 16 + int(t * 10 / (TAU / 6) * 8) % 8, q.p, q.a, 1.06 * k)
			for i in q.bits.size():
				var s: Dictionary = q.bits[i]
				var u := eio(seg(q.t, .03 * i, .3 + .05 * i))
				var p: Vector2 = s.at.lerp(q.p + back * (20 + 9 * (i % 3)) + back.orthogonal() * (i % 3 - 1) * 15, u)
				pic(fx, "shard", i % 3, p, lerp_angle(s.a, q.a, minf(1, q.t * 8)), .9)
		"sand":
			if q.on < 0:
				for i in 14:
					var v := i / 14.0
					fx.disc(q.p + back * (16 + 44 * v * minf(1, q.t * 5)) + back.orthogonal() * sin(t * 9 + i * 2.4) * 6 * (1 - .5 * v), 3.4 * (1 - v) + .8, Color(["#fbe9bd", "#edd29a", "#cfa968", "#a57f45"][i % 4]))
				pic(fx, "grab", int(t * 9) % 4, q.p, q.a, 1.25 * k)
			else:
				var a: float = q.get("turn", q.a)
				pic(fx, "grab", 4 + mini(3, int(q.on / .03)), q.p - _dir(a) * 9 + (Vector2(-4, -26) * Artifacts.lift(q.e) if is_instance_valid(q.e) else Vector2.ZERO), a, 1.35 * k)
		"steam":
			var n: int = mini(q.n, 3)
			for i in 6:
				var v := fposmod(t * 2.2 + i / 6.0, 1)
				var o: Vector2 = q.p + back * (12 + 42 * v) + back.orthogonal() * (_rnd(i * 3) - .5) * 14
				fx.disc(o, 8 * lens(.25 + .7 * v) + 1, Color("#6e4a46"))
				fx.disc(o, 8 * lens(.25 + .7 * v), Color("#ead3ce"))
			pic(fx, "pot", n * 8 + int(t * 14) % 8, q.p, t * 7, .36 / .38 * 1.1 * k)
		"light":
			if q.on < 0:
				pic(fx, "halo", int(t / 1.7453 * 16) % 16, q.p, q.a, .95 * k)
				return
			var d := K(w)
			if q.on > d.opens + d.falls + .12: return
			var op := eo(q.on / d.opens)
			var dn := pow(seg(q.on, d.opens, d.opens + d.falls), 3)
			pic(fx, "hoop", int(t / 1.7453 * 32) % 16, q.p + Vector2(0, -34 * (1 - dn)), 0, lerpf(.46, 1.62 - .3 * seg(q.on, d.opens + d.falls, d.opens + d.falls + .1), op) / 1.5)
		"dark": pic(fx, "thrown", q.i % 3 * 6 + int(t * 12.4) % 6, q.p, q.a, .95 * k)


static func _fx_top(fx: OrbFX, w: Dictionary, f: Dictionary, t: float) -> void:
	var x: float = f.t
	match f.k:
		"blast": if x < .5 + .12 * f.R: pic(fx, "blast", _frame(x / (.5 + .12 * f.R), 0, 12), f.p, f.seed, f.R)
		"crumble": pic(fx, "crumble", _ex(x, 1.5, 0 if f.R < 1 else 12, 12), f.p, f.a, f.R if f.R >= 1 else 1.0)
		"twirl":      # (a shot, sent round and out)
			var u := seg(x, .4, .8)
			var p: Vector2 = f.p + _dir(f.a + x * 16) * lerpf(18, 13, minf(1, x / .4)) if x < .4 else f.p + _dir(f.a + 7.97) * (13 + 110 * eo(u))
			Effects.orb(fx, p, f.shot.r * (1 - u * u), f.shot.el, 0, t, "orb", _dir(f.a + minf(x, .4) * 16 + PI / 2), 0.0)
		"gust":
			for n in 3:
				var hd = eo(x / .45) - [.1, .04, .14][n]
				var b := maxf(.02, hd - .32 * (1 - .8 * seg(x, .2, .6)))
				if hd < b + .02: continue
				var v := _dir(f.a)
				var o: Vector2 = f.p + v.orthogonal() * [-12, 0, 13][n]
				for z in 2: fx.ribbon([o + v * 192 * b, o + v * 192 * lerpf(b, hd, .6), o + v * 192 * hd], [.3, [3.4, 2.3][z], .5], [Color("#6d929c"), Color("#eef8f6")][z])
		"zap":
			var to: Vector2 = f.who.position if is_instance_valid(f.who) else f.to
			var k := 1 - seg(x, .16, .34)
			fx.bolt(f.p, to, 7 * k, int(x * 22) * 7 + f.seed, VOLTS, VOLT_EDGE)
			_arc(fx, w.c, Rings.R(w), f.a, k, int(t * 14), t)
			if is_instance_valid(f.who): _shock(fx, to, f.who.r + 5, t)
		"broken":
			pic(fx, "broken", _ex(x, 1.0, 0, 12) if w.out.is_empty() or f.p.distance_to(w.c) < 90 else _ex(x, 1.0, 12, 12), f.p, f.a)
			_sparks(fx, f.p, f.a, x, f.seed)
		"sparks": _sparks(fx, f.p, f.a + PI, x, f.seed)
		"scraps": pic(fx, "scraps", _ex(x, .93, f.n * 8, 8), f.p, f.a)
		"juice":      # (it runs to you)
			var me := Run.P.position
			var e := x / .5
			for n in 8:
				var u := eio(clampf(e * 1.35 - n * .045, 0, 1))
				if u <= 0 or u >= 1: continue
				var side_ = (me - f.p).normalized().orthogonal() * (1 if n % 2 else -1) * (5 + 13 * _rnd(n)) * lens(u)
				var p: Vector2 = f.p.lerp(me, u) + side_
				var z := (2.4 + 1.7 * _rnd(n * 3)) * (.6 + .4 * lens(u))
				fx.disc(p, z + 1, Color("#5a4a14"))
				fx.disc(p, z, Color("#f5763a").lerp(Color("#a8e05a"), u))
			_crosses(fx, me, seg(x, .35, .9), Color("#c9ea7a"), Color("#2c5a2a"))
		"chips": pic(fx, "chips", _frame(x / .55, 0, 8), f.p, f.seed, f.get("R", .6) / .9)
		"after":      # (what flew behind, each to its own)
			var to: Vector2 = f.who.position if is_instance_valid(f.who) else f.to
			var p: Vector2 = f.p.lerp(to, pow(x / f.life, 1.5))
			if f.has("shot"): Effects.orb(fx, p, f.shot.r * .9, f.shot.el, 0, t, "orb", f.p.direction_to(to), 20.0)
			else: pic(fx, "shard", f.bit % 3, p, (to - f.p).angle() if to.distance_to(f.p) > 4 else f.a, .95)
		"grabs":      # (it takes whoever struck you, and comes apart)
			var at_: Vector2 = f.who.position if is_instance_valid(f.who) else f.p
			var a: float = (at_ - w.c).angle()
			if x < .44: pic(fx, "grab", 4 + mini(3, int(x / .04)), at_ - _dir(a) * 10 + (Vector2(-4, -26) * Artifacts.lift(f.who) if is_instance_valid(f.who) else Vector2.ZERO), a, 1.35)
			else: pic(fx, "grab", _frame((x - .44) / .3, 8, 6), at_ - _dir(a) * 10, a, 1.35)
		"grains": if x < .32: pic(fx, "grab", _frame(x / .32, 8, 6), f.p, f.a, 1.35)
		"palm": if x < .5: pic(fx, "grab", 14 if x < .22 else _frame((x - .22) / .28, 14, 6), f.p - _dir(f.a) * 6 * lens(x / .26), f.a, 1.1)
		"puff": pic(fx, "puff", _frame(x / .7, 0, 10), f.p, f.seed, f.R)
		"pot":
			pic(fx, "boom" if f.hot else "puff", _frame(x / .95, 0, 12 if f.hot else 10), f.p, f.seed, f.R * .8)
			pic(fx, "sherds", _ex(x, 1.45, 12 if f.hot else 0, 12), f.p, f.seed, f.R / 1.6)
		"opens":
			var me: Vector2 = f.who.position if is_instance_valid(f.get("who")) else Run.P.position
			pic(fx, "opens", _frame(x / .95, 0, 12), me, (f.p - me).angle(), maxf(.6, f.p.distance_to(me) / SQ))
			_crosses(fx, me, seg(x, .5, .95), Color("#ffe08a"), Color("#7a5410"))
		"swallow": if x < .48: pic(fx, "gulp", f.i * 6 + clampi(int(x / .083), 0, 5), f.p, f.a)
		"fist":
			var on := seg(x, .33, .5)
			if on > 0 and x < .95:
				var far: float = f.p.distance_to(f.who.position) if is_instance_valid(f.who) else 30.0
				pic(fx, "fist", 0, f.p + _dir(f.a) * far * .7 * eo(on) * (1 - eio(seg(x, .65, .95))), f.a, .95 * minf(1, .5 + on) * (1 - eio(seg(x, .7, .95))))
			if x > .45 and x < .67: _star(fx, f.p.lerp(f.who.position if is_instance_valid(f.who) else f.p, .8), 24 * lens((x - .45) / .22), Color("#f3e6ff"))
		"smoke": pic(fx, "smoke", _frame(x / f.life, 0, 8), f.p, 0, f.R / .8 * 1.2)
		"goes":
			var k := 1 - eio(x / f.life)
			_one(fx, w, {"i": f.i, "a": f.a, "n": f.n, "red": -1.0, "full": {}, "struck": -9.0}, f.p, f.a, k, t)


static func _sparks(fx: OrbFX, p: Vector2, a: float, x: float, s: int) -> void:
	if x > .3: return
	var e := x / .3
	for i in 9:
		var b := a + (i - 4 + .9 * (_rnd(i * 7 + s) - .5)) * .34
		var d := 7 + 29 * eo(e) * (.4 + .7 * _rnd(i * 3 + s))
		for z in 2: fx.ribbon([p + _dir(b) * d, p + _dir(b) * (d + 12 * (1 - e))], [(2.6 if z == 0 else 1.5) * (1 - e), .4], [Color("#7a5410"), Color("#fff6d0") if i % 3 else Color("#ffd25a")][z])


## Little crosses that go into you: it heals.
static func _crosses(fx: OrbFX, p: Vector2, e: float, c: Color, edge: Color) -> void:
	if e <= 0 or e >= 1: return
	for i in 5:
		var q := p + _dir(i * TAU / 5 - .7) * (24 + 10 * e)
		var k := 4.8 * lens(e)
		for z in 2:
			var w_ := k + 1.2 * (1 - z)
			var h := k * .36 + 1.2 * (1 - z)
			for s in [Vector2(w_, h), Vector2(h, w_)]: fx.fan([q, q - s, q + Vector2(s.x, -s.y), q + s, q + Vector2(-s.x, s.y), q - s], [edge, c][z])


static func _worn(fx: OrbFX, e: Enemy) -> void:
	var m: Dictionary = e.get_meta("masked")
	var x: float = Run.time - m.from
	var a: float = e.rotation_face
	var go := 6.0 * lens((Run.time - m.hit) / .3) if Run.time - m.hit < .3 else 0.0
	pic(fx, "worn", m.i, e.position + _dir(a) * (e.r * .42 + go), a + .05 * sin(Run.time * 30) * (1 - seg(x, 0, .35)), (e.r + 5) / 22.0)
	for q in m.marks:
		var y: float = (Run.time - q[1]) / .22
		if y < 1: _star(fx, q[0], 20 * eo(y) * (1 - y * .4), Color("#f3e6ff"))


## Over you: the cable of a coil you have thrown.
static func over(fx: OrbFX, t: float) -> void:
	for w in Run.RINGS:
		if w.el != "lightning": continue
		fx.lines(func():
			var l := Rings.lines(w)
			for q in w.out: if q.k == "lightning" and q.on < 0: l.append([Run.P.position, q.p, q])
			for i in l.size():
				var q: Array = l[i]
				var far: float = q[0].distance_to(q[1])
				if far < 12: continue
				var n := maxi(1, roundi(far / 70))
				_cable(fx, range(n + 1).map(func(j): return q[0].lerp(q[1], float(j) / n)), 2.4, int(t * 14) + i * 11, fposmod(t * 1.4 + i * .4, 1)))

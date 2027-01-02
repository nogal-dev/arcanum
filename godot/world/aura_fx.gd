class_name AuraFX
## How the auras look (v0.215, docs/auras.md; what they do, Auras). What has no body (fire, lake, air, smoke, shadow) is painted live by aura.gdshader, in fields; what has one comes drawn, in sheets
## (tools/carto/auras.cjs); and what earth and sand lift and split is the very ground that is there, cut out of the zone's own picture (AuraSoil).
## ground: under everybody; top: over the creatures; over: over you.

const SQ := 48.0
## Each sheet: how many squares wide its frames are, and how many there are in a row.
const SHEETS := {"fish": [6.2, 5], "foam": [3.6, 6], "cap": [1.0, 5], "ice": [3.4, 6], "jaws": [2.6, 9], "side": [2.0, 6], "hole": [2.0, 6], "cap_stone": [2.0, 6]}
const OF := {"water": ["fish", "foam"], "plant": ["cap"], "frost": ["ice"], "dark": ["jaws"], "earth": ["side", "hole", "cap_stone"], "sand": ["cracks"]}
enum { FIRE, SOOT, LAKE, GALE, CHARGE, IRON, SPORES, BLIZZARD, RIME, CLOUD, DARK, LOOSE }
const INK := {"fire": "#4a1408", "water": "#0b1c38", "steel": "#0b0f14", "dark": "#08050e"}
## Earth's pieces: [where, how wide, when they come up], in squares from you and seconds.
const CLODS := [[Vector2(1.1634, 0.6356), 0.1166, 0.12], [Vector2(1.0392, -2.6708), 0.1855, 0.306], [Vector2(2.6295, 0.7662), 0.2151, 0.48], [Vector2(-0.5068, 2.5523), 0.2161, 0.649], [Vector2(-2.4385, -0.2656), 0.2554, 0.816], [Vector2(0.0479, -2.2867), 0.1822, 0.98], [Vector2(2.0932, -0.1396), 0.1996, 1.142], [Vector2(0.2871, 1.8482), 0.2418, 1.304], [Vector2(-1.5181, 0.3741), 0.2798, 1.464], [Vector2(1.0597, 2.7277), 0.2208, 1.623], [Vector2(-2.5548, 1.2257), 0.3345, 1.781], [Vector2(-1.37, -2.3866), 0.375, 1.939], [Vector2(2.0549, -1.4973), 0.2627, 2.095], [Vector2(1.5656, 1.7826), 0.2932, 2.251], [Vector2(-1.4768, 1.602), 0.4, 2.407], [Vector2(-1.5703, -1.1412), 0.4393, 2.562], [Vector2(0.9443, -1.4409), 0.452, 2.716]]
static var _pics := {}
static var _asked := {}


static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, clampf(x, 0, 1))
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
## How long since you let go, or -1.
static func _x(w: Dictionary) -> float: return w.t - w.ended if w.ended >= 0 else -1.0
static func _v4(a: float, b: float, c: float, d: float) -> Vector4: return Vector4(a, b, c, d)


static func _path(n: String) -> String: return "res://assets/spells/auras/%s.webp" % n
static func _tex(n: String) -> Texture2D:
	if not _pics.has(n): _pics[n] = ResourceLoader.load_threaded_get(_path(n)) if _asked.has(n) else load(_path(n))
	return _pics[n]


## Those on your bar are brought in beforehand, so that nothing stops the first time.
static func ready_all() -> void:
	for s in Save.d.slots:
		if s.get("form") != "aura" or not s.get("el"): continue
		for n in OF.get(s.el, []):
			if _pics.has(n) or _asked.has(n): continue
			_asked[n] = 1
			ResourceLoader.load_threaded_request(_path(n))
		if s.el == "sand": AuraSoil.ready()


static func _put(ci: CanvasItem, n: String, i: int, p: Vector2, a: float, k: float, tint: Color) -> void:
	var tex := _tex(n)
	var row: int = SHEETS[n][1]
	var c := tex.get_width() / float(row)
	ci.draw_set_transform(p, a, Vector2.ONE * k * SHEETS[n][0] * SQ / c)
	ci.draw_texture_rect_region(tex, Rect2(-c / 2, -c / 2, c, c), Rect2(i % row * c + .5, i / row * c + .5, c - 1, c - 1), tint)


static func pic(fx: OrbFX, n: String, i: int, p: Vector2, a := 0.0, k := 1.0, al := 1.0, tint := Color.WHITE) -> void:
	if al <= .01 or k <= .01: return
	fx._flush()
	_put(fx, n, i, p, a, k, Color(tint, al))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)


# ---------- the fields: what the shader paints, one square each, in the order they are asked for; behind the lines

static func _pool(fx: OrbFX, what: String) -> Dictionary:
	if not fx.has_meta("auras_" + what): fx.set_meta("auras_" + what, {"nodes": [], "used": 0})
	return fx.get_meta("auras_" + what)


static func _node(fx: OrbFX, what: String, c: Vector2, half: float) -> ShaderMaterial:
	var q := _pool(fx, what)
	if q.used >= q.nodes.size():
		var n := Node2D.new()
		n.show_behind_parent = true
		var m := ShaderMaterial.new()
		m.shader = load("res://world/%s.gdshader" % what)
		n.material = m
		n.set_meta("half", 0.0)
		n.draw.connect(func():
			var h: float = n.get_meta("half")
			if h > 0: n.draw_rect(Rect2(-h, -h, h * 2, h * 2), Color.WHITE))
		fx.add_child(n)
		q.nodes.append(n)
	var node: Node2D = q.nodes[q.used]
	q.used += 1
	node.position = c
	node.show()
	half = ceilf(half / 8) * 8
	if node.get_meta("half") != half:
		node.set_meta("half", half)
		node.queue_redraw()
	return node.material


## `half`: how far it may get from its middle. `more`: the rest of what the shader takes.
static func field(fx: OrbFX, kind: int, c: Vector2, half: float, s: float, R: float, more := {}) -> void:
	var m := _node(fx, "aura", c, half)
	var L: PackedVector4Array = PackedVector4Array(more.get("who", []))
	var n := mini(L.size(), 80)
	if n == 0: L.append(Vector4.ZERO)
	for k in ["kind", "s", "R", "org", "who", "many"]: m.set_shader_parameter(k, {"kind": kind, "s": fposmod(s, 600), "R": R / SQ, "org": c / SQ, "who": L, "many": n}[k])
	m.set_shader_parameter("k", more.get("k", 1.0))
	m.set_shader_parameter("seed", more.get("seed", 0.0))
	m.set_shader_parameter("mv", more.get("mv", Vector2.ZERO))
	var ink: Color = more.get("ink", Color.BLACK)
	m.set_shader_parameter("ink", Vector3(ink.r, ink.g, ink.b))
	m.set_shader_parameter("px", more.get("px", 2.0))


static func _begin(fx: OrbFX) -> void:
	for k in ["aura", "aura_light"]: _pool(fx, k).used = 0


static func _close(fx: OrbFX) -> void:
	for k in ["aura", "aura_light"]:
		var q := _pool(fx, k)
		for i in range(q.used, q.nodes.size()): if q.nodes[i].visible: q.nodes[i].hide()


## The rim of a critical one.
static func _ink(w: Dictionary) -> Color: return Effects.rim(w.el) if w.tier > 0 else Color(INK[w.el])
static func _edge(w: Dictionary) -> float: return 3.0 if w.tier > 0 else 2.0


# ---------- under everybody

static func ground(fx: OrbFX, t: float) -> void:
	_begin(fx)
	for w in Run.AURAS:
		var x := _x(w)
		match w.el:
			"fire": _hearth(fx, w, x)
			"water": _lake(fx, w, x)
			"earth": _torn(fx, w, x)
			"wind": pass
			"lightning": _charged(fx, w, x)
			"plant": _garden(fx, w, x, t)
			"frost": _snow(fx, w, x)
			"sand": AuraSoil.lay(w, x)
			"steam": _puffs(fx, w, x)
			"light": _dawn(fx, w, x, t)
			"dark": _feast(fx, w, x, t)
	AuraSoil.bare()
	_close(fx)


static func top(fx: OrbFX, t: float) -> void:
	_begin(fx)
	for w in Run.AURAS:
		var x := _x(w)
		match w.el:
			"fire": if x < 0: fx.lines(_embers.bind(fx, w))
			"water": fx.lines(_surf.bind(fx, w, x))
			"earth": _stones(fx, w, x)
			"wind": _gale(fx, w, x)
			"lightning": fx.lines(_sparks.bind(fx, w, x, t))
			"steel": _iron(fx, w, x)
			"plant": fx.lines(_motes.bind(fx, w, x))
			"frost": _retinue(fx, w, x, t)
			"sand": fx.lines(_dried.bind(fx, w, x, t))
			"light": fx.lines(_lit.bind(fx, w))
			"dark": fx.lines(_bites.bind(fx, w, x))
	_carved(fx)
	jets(fx)
	_close(fx)


static func over(fx: OrbFX, _t: float) -> void:
	for w in Run.AURAS:
		if w.el != "dark": continue
		for b in w.s.bites: if b.on == null and w.t > b.t - .08: fx.lines(_mouth.bind(fx, w, b, true))


# ---------- fire

static func _hearth(fx: OrbFX, w: Dictionary, x: float) -> void:
	var L := []
	for q in w.s.burnt:
		var old: float = Run.time - q[1]
		var k := 1 - seg(old, .5, 2.3)
		if x >= 0: k = minf(k, 1 - seg(x, .7, 1.9))
		if k > 0 and L.size() < 40: L.append(_v4((q[0].x - w.o.x) / SQ, (q[0].y - w.o.y) / SQ, q[2] / SQ * .92, k))
	if not L.is_empty(): field(fx, SOOT, w.o, w.R + 190, w.t, w.R, {"who": L})
	if x >= 0:
		# (it goes out from the outside in, and smokes)
		var R: float = w.shut * (1 - .45 * eio(x / .55))
		if x < .6: field(fx, FIRE, w.o, R * 1.5 + 30, w.t, R, {"k": 1 - seg(x, 0, .6), "ink": _ink(w), "px": _edge(w)})
		var S := []
		for i in 12:
			var e := seg(x, .15 + .25 * _rnd(i), .9 + .6 * _rnd(i + 3))
			var p = _dir(i * 2.4 + w.seed) * (.2 + .6 * _rnd(i + 9)) * w.shut / SQ + Vector2(.25, -.5) * e
			if e > 0 and e < 1: S.append(_v4(p.x, p.y, .16 + .34 * e, e))
		if not S.is_empty(): field(fx, CLOUD, w.o, w.shut + 50, w.t, 0, {"who": S, "mv": Vector2(1, 0), "k": .7})
		return
	field(fx, FIRE, w.o, w.R * 1.5 + 30, w.t, w.R, {"ink": _ink(w), "px": _edge(w), "mv": (w.v / SQ * .22).limit_length(1)})
	# and a small one on whoever is burning in it
	for e in Run.E:
		if not e.has_meta("ablaze") or Run.time - e.get_meta("ablaze")[0] > .45 or e.hp <= 0: continue
		var big: float = e.get_meta("ablaze")[1]
		var r: float = (e.r + 7) * lerpf(1.0, 1.5, big)
		field(fx, FIRE, e.position, r * 1.7 + 8, w.t + e.get_instance_id() % 50, r, {"ink": Color(INK.fire), "seed": float(e.get_instance_id() % 97), "k": .9})


static func _embers(fx: OrbFX, w: Dictionary) -> void:
	# (they fly off its very edge: more of them the more it has grown)
	for i in int(16 + 26 * w.s.k):
		var life := .5 + .5 * _rnd(i)
		var u := fposmod(w.t / life + _rnd(i + 4), 1.0)
		var n := int(w.t / life + _rnd(i + 4))
		var a := _rnd(i * 7 + n * 31) * TAU
		var p: Vector2 = w.o + _dir(a) * (w.R * (.72 + .22 * _rnd(i + n)) + 44 * u) + Vector2(5 * sin(u * 9 + i), -7 * u)
		fx.disc(p, (1.2 + 1.5 * _rnd(i + 2)) * (1 - u), Color("#ffd06a") if u < .5 else Color("#ff7a2a"))


# ---------- water

static func _lake(fx: OrbFX, w: Dictionary, x: float) -> void:
	var q := eio(x / 1.0) if x >= 0 else 0.0
	var R: float = (w.R if x < 0 else w.shut) * (1 - q)
	if R < 4: return
	field(fx, LAKE, w.o, R * 1.3 + 8, w.t, R * 1.03, {"ink": _ink(w), "px": _edge(w)})
	var f: Dictionary = w.s.fish
	if R > 90 and not Leviathan.out(f): fx.lines(_under.bind(fx, w, R))


## Under the water it is only a dark shape.
static func _under(fx: OrbFX, w: Dictionary, R: float) -> void:
	var s: Array = Leviathan.spine(w.s.fish)
	var n := s.size()
	var pts := []
	for i in n:
		var u := float(i) / (n - 1)
		var b: Vector2 = (s[maxi(i - 1, 0)] - s[mini(i + 1, n - 1)]).normalized().orthogonal()
		var p: Vector2 = s[i] + b * sin(w.t * 6 - u * 5) * 8 * u * u
		pts.append(w.o + p.limit_length(R * .93))
	var wide := []
	for i in n:
		var u := float(i) / (n - 1)
		wide.append(1.5 + 19.0 * pow(minf(1, u / .28 + .12), .6) * pow(1 - u, .85) if u < .97 else 1.5)
	var c := Color("#0a1b3e")
	fx.ribbon(pts, wide, c)
	var tail: Vector2 = pts[-1]
	var way: Vector2 = (pts[-3] - pts[-1]).normalized()
	for m in [-1, 1]:
		fx.fan([tail + way * 9, tail - way * 15 + way.orthogonal() * m * 21, tail - way * 5 + way.orthogonal() * m * 3], c)
		var i := int(n * .36)
		var fw: Vector2 = (pts[i - 1] - pts[i + 1]).normalized()
		fx.fan([pts[i] + fw * 8 + fw.orthogonal() * m * 12, pts[i] - fw * 17 + fw.orthogonal() * m * 32, pts[i] - fw * 9 + fw.orthogonal() * m * 11], c)


static func _surf(fx: OrbFX, w: Dictionary, x: float) -> void:
	var f: Dictionary = w.s.fish
	for m in w.marks: if m.k == "foam": pic(fx, "foam", clampi(int((Run.time - m.t) / m.life * 12), 0, 11), m.p)
	if x < 0:
		for e in Run.E:
			if e.hp > 0 and e.has_meta("wading") and Run.time - float(e.get_meta("wading")) < .1: _waist(fx, e.position, e.r, w.t + e.get_instance_id() % 20)
	if Leviathan.out(f): pic(fx, "fish", clampi(int((Leviathan.LEAPS - f.leap.t) / .04), 0, 19), w.o + f.leap.p, f.leap.a, 1.0, 1 - seg(x, .1, .3))


## The water round whoever stands in it.
static func _waist(fx: OrbFX, p: Vector2, r: float, t: float) -> void:
	for m in [[6.5, 2.6, Color("#17427f")], [3.0, 1.5, Color("#d6eeff")], [10.5 + 2 * sin(t * 2.4), .9, Color("#5aa6ee")]]:
		var pts := []
		for i in 21: pts.append(p + _dir(i * TAU / 20) * (r + m[0] + 1.7 * sin(i * TAU / 4 + t * 2.2)))
		fx.ribbon(pts, pts.map(func(_q): return m[1]), m[2])


# ---------- earth

static func _torn(fx: OrbFX, w: Dictionary, x: float) -> void:
	var R: float = (w.R if x < 0 else w.shut) * 1.0
	var k := 1.0 if x < 0 else 1 - seg(x, .9, 2.6)
	field(fx, LOOSE, w.o, R * 1.3 + 10, w.t, R * .97, {"k": k})
	fx.lines(_holes.bind(fx, w, x))


static func _holes(fx: OrbFX, w: Dictionary, x: float) -> void:
	var off := 1.0 if x < 0 else 1 - seg(x, .9, 2.4)
	# (it cracks from your feet out, as they are pulled up)
	for i in 11:
		var q := seg(w.t, .1 * i, .1 * i + .5)
		if q > 0 and off > .02: fx.crack(w.o + _dir(i * TAU / 11 + .3 * _rnd(i + w.seed)) * 15, i * TAU / 11 + .3 * _rnd(i + w.seed), w.R * (.45 + .45 * _rnd(i * 3)) * eo(q) * (.4 + .6 * off), 1.5 * off, Color("#33261a", .8), i + w.seed)
	for q in w.s.stones:
		if q.none: continue
		var k = eo(seg(Auras.lifted(w, q), 0, .35)) * (1 if x < 0 else 1 - seg(x, 1.0 + .6 * _rnd(q.i), 1.5 + .8 * _rnd(q.i)))
		pic(fx, "hole", q.i, q.from, 0, k)
	if x >= AuraData.KINDS.earth.drop: return
	# their shade, farther off the higher they are
	for q in w.s.stones:
		if q.broke >= 0: continue
		var up := Auras.lifted(w, q) * (1 - pow(seg(x, 0, AuraData.KINDS.earth.drop), 2))
		if up < .05: continue
		var at: Vector2 = Auras.stone_at(w, q) + Vector2(.40, .62) * SQ * .55 * up
		var pts := [at]
		for j in 15: pts.append(at + _dir(j * TAU / 14) * q.r * 1.05)
		fx.fan(pts, Color(.05, .04, .03, .30))


static func _stones(fx: OrbFX, w: Dictionary, x: float) -> void:
	var drop: float = AuraData.KINDS.earth.drop
	if x < drop: fx.lines(_hover.bind(fx, w, x))
	var D := []
	for q in w.s.stones:
		if q.none: continue
		var born: float = -1.0
		var p: Vector2 = q.get("where", Vector2.INF)
		if q.broke >= 0: born = w.t - q.broke
		elif x >= drop:
			born = x - drop
			p = Auras.stone_at(w, q)
			fx.lines(_burst.bind(fx, q, p, born))
		else:
			# (and a little as it is pulled out)
			born = (w.t - q.t) * 1.4
			p = q.from
		var big: float = .9 if x >= drop and q.broke < 0 else .5
		for i in (4 if big > .6 else 2):
			var e := seg(born, 0, .7 + .45 * _rnd(q.i * 5 + i))
			if e <= 0 or e >= 1 or D.size() >= 78: continue
			var at: Vector2 = (p + _dir(_rnd(q.i * 3 + i) * TAU) * (q.r * .6 + 17 * eo(e) * big) - w.o) / SQ
			D.append(_v4(at.x, at.y, (q.r / SQ * .75 + .32 * eo(e)) * big, e))
	if not D.is_empty(): field(fx, CLOUD, w.o, w.R + 90, w.t, 0, {"who": D, "mv": Vector2(2, 0), "k": .9})
	for q in w.s.stones: if q.broke >= 0 and not q.none and w.t - q.broke < .6: fx.lines(_burst.bind(fx, q, q.where, w.t - q.broke))


static func _hover(fx: OrbFX, w: Dictionary, x: float) -> void:
	fx._flush()
	for q in w.s.stones:
		if q.broke >= 0 or q.none: continue
		var up := Auras.lifted(w, q) * (1 - pow(seg(x, 0, AuraData.KINDS.earth.drop), 2))
		if up <= .01: continue
		var at: Vector2 = Auras.stone_at(w, q) + Vector2(0, -3.0 * up + 2.2 * sin(w.t * 2.3 + q.i * 1.7) * up)
		var k: float = lerpf(1, 1.34, up)
		var turn: float = .16 * up * sin(w.t * .9 + q.i * 2.1)
		pic(fx, "side", q.i, at, turn, k, 1, AuraSoil.earth())
		AuraSoil.turf(fx, q, at, turn, k)


## Each breaks as it hits the ground, or whatever was thrown at it.
static func _burst(fx: OrbFX, q: Dictionary, p: Vector2, x: float) -> void:
	if x > .6: return
	var c := AuraSoil.earth()
	for i in int(4 + q.r * .28):
		var e := eo(x / .5)
		var a := _rnd(q.i * 13 + i) * TAU
		var at = p + _dir(a) * (q.r * .5 + (9 + 30 * _rnd(q.i + i * 5)) * e) + Vector2(0, -15 * lens(x / .5) * _rnd(i))
		fx._bit(at, (3.6 + 5.4 * _rnd(q.i * 7 + i)) * (1 - seg(x, .4, .6)), a + x * 6, c.lerp(Color.WHITE, .12 * _rnd(i)), true, 1.1)


# ---------- wind

static func _gale(fx: OrbFX, w: Dictionary, x: float) -> void:
	var d: Dictionary = AuraData.KINDS.wind
	var open := eo(x / d.after) if x >= 0 else 0.0
	field(fx, GALE, w.o, (w.R if x < 0 else w.shut) * (1.15 + .4 * open) + 10, w.t, w.R if x < 0 else w.shut, {"mv": Vector2(d.laps[0], d.laps[1]) / Auras.pace(w), "seed": open, "k": .95})
	fx.lines(_streams.bind(fx, w, x, open))


static func _streams(fx: OrbFX, w: Dictionary, x: float, open: float) -> void:
	var k := 1 - open
	var white := Effects.rim("wind") if w.tier > 0 else Color("#f6fbfc")
	for i in 26:
		var life := .55 + .6 * _rnd(i)
		var n := int(w.t / life + _rnd(i))
		var u := fposmod(w.t / life + _rnd(i), 1.0)
		var r: float = lerpf(1.55, 3.4, _rnd(i * 3 + n * 17)) * w.R / 3.5
		if Auras.lap(w, r) < .01: continue
		var a := _rnd(i * 5 + n * 11) * TAU + Auras.lap(w, r) * u * life
		var long = (.35 + .75 * _rnd(i + n)) * (1.7 - r / w.R) * lens(u)
		var pts := []
		var wide := []
		for j in 11:
			var v := j / 10.0
			pts.append(w.o + _dir(a - long * (1 - v)) * (r * (1 + .5 * open) + 3 * sin(v * 3 + i)))
			wide.append((1.0 + 1.9 * _rnd(i * 9)) * lens(v * .92 + .04) * lens(u) * k)
		fx.ribbon(pts, wide.map(func(q): return q + .9 * k * lens(u)), Color("#8fa6b0", .75))
		fx.ribbon(pts, wide, white)
	# leaves and grass it has torn up
	for i in 16:
		var r: float = lerpf(1.6, 3.5, _rnd(i * 7 + 1)) * w.R / 3.5
		var a: float = _rnd(i * 3) * TAU + Auras.lap(w, r) * (minf(w.t, w.ended) if x >= 0 else w.t)
		var p: Vector2 = w.o + _dir(a) * r + _dir(a + PI / 2) * (150 * open if x >= 0 else 0.0)
		fx._leaf(p, a + PI / 2 + sin(w.t * 7 + i) * .7, 3.6 * k * minf(1, w.t * 2), Color("#7f8f45") if i % 3 else Color("#b59a4e"))
	for m in w.marks:
		if m.k != "crash": continue
		var e: float = (Run.time - m.t) / m.life
		for i in 5:
			var a: float = m.a + PI + (i - 2) * .55
			LateFX._star(fx, m.p + _dir(a) * (8 + 22 * eo(e)), 5 * (1 - e), e * 3 + i, Color("#f6fbfc"))


# ---------- lightning

static func _charged(fx: OrbFX, w: Dictionary, x: float) -> void:
	var k := minf(1, w.t / .25) if x < 0 else 1 - eio(x / .42)
	var R: float = w.R if x < 0 else w.shut * (1 - .8 * eio(x / .38))
	field(fx, CHARGE, w.o, R * 1.15 + 10, w.t, R, {"k": k})
	fx.lines(_scorch.bind(fx, w, x))


static func _scorch(fx: OrbFX, w: Dictionary, x: float) -> void:
	for m in w.marks:
		if m.k != "spark": continue
		var k: float = (1 - seg(Run.time - m.t, 1.6, 2.8)) * (1 if x < 0 else 1 - x / .45)
		for i in 7: fx.disc(m.p + _dir(_rnd(m.seed + i) * TAU) * 9 * _rnd(m.seed + i * 3), (4.5 + 5 * _rnd(m.seed + i * 7)) * k, Color(.13, .10, .06, .45))


static func _sparks(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var ink := OrbFX.inks("lightning")
	var edge: Color = Effects.rim("lightning") if w.tier > 0 else Color("#8a5a10")
	var k := 1.0 if x < 0 else 1 - x / .45
	var R: float = (w.R if x < 0 else w.shut * (1 - .8 * eio(x / .38))) * .97
	# the air crackles along its border, never in the same place, each bit its own few hundredths
	for i in 18:
		var life := .13 + .15 * _rnd(i)
		var n := int(t / life + _rnd(i * 3))
		if _rnd(i * 17 + n * 7) < .35: continue
		var a := (i + .8 * _rnd(i + n * 5)) * TAU / 18
		var long := .16 + .2 * _rnd(i * 5 + n)
		fx.bolt(w.o + _dir(a) * R, w.o + _dir(a + long) * R * (.96 + .08 * _rnd(n + i)), 2.9 * k, i * 31 + n * 101 + int(t * 24), ink, edge)
	# a few inside
	for i in 4:
		var n := int(t / .17 + i * .25)
		if _rnd(i * 23 + n * 3) < .55: continue
		var p: Vector2 = w.o + _dir(_rnd(i * 7 + n) * TAU) * R * (.3 + .6 * _rnd(i + n * 13))
		fx.bolt(p, p + _dir(_rnd(n * 3 + i) * TAU) * (13 + 20 * _rnd(n + i)), 1.7 * k, n * 7 + i, ink, edge)
	# and now and then one runs from you to the border
	for i in 2:
		var z := t * 1.7 + i * .5
		var n := int(z)
		if z - n > .17: continue
		var a := _rnd(n * 7 + i * 3) * TAU
		fx.bolt(w.o + _dir(a) * 16, w.o + _dir(a + .3 * (_rnd(n) - .5)) * R, 3.6 * (1 - (z - n) * 3) * k, n * 3 + int(t * 24), ink, edge)
	# what a square costs them
	for m in w.marks:
		if m.k != "spark": continue
		var e: float = Run.time - m.t
		if e > .3: continue
		var at: Vector2 = m.on.position if is_instance_valid(m.on) else m.p
		for i in 4:
			var a := _rnd(m.seed + i * 5) * TAU
			fx.bolt(at + _dir(a) * (m.r + 20 + 22 * _rnd(m.seed + i)), at + _dir(a) * m.r * .2, (3.4 if i == 0 else 2.0) * (1 - e / .3), m.seed + i * 9 + int(e * 24), ink, edge)
		if e < .1: fx.disc(at, m.r * .7 * (1 - e / .1), Color(1, 1, .9, .9))
	# their hair on end
	if x >= 0: return
	for e in w.s.were:
		if not is_instance_valid(e) or e.hp <= 0: continue
		for i in 9:
			var a := i * TAU / 9 + .3 * _rnd(i)
			var p: Vector2 = e.position + _dir(a) * (e.r - 1)
			fx.ribbon([p, p + _dir(a + .25 * sin(t * 21 + i * 2)) * 6.5], [1.0, .2], Color("#ffe14a") if i % 3 == 0 else Color("#2a2418"))


# ---------- steel

static func _iron(fx: OrbFX, w: Dictionary, x: float) -> void:
	var q := eio(x / AuraData.KINDS.steel.after) if x >= 0 else 0.0
	var big: float = AuraData.KINDS.steel.pool * Auras.wide(w) * eo(w.t / .45)
	var L := []
	for s in w.s.to: L.append(_v4((s.p - w.o).angle(), s.k * clampf((s.p.distance_to(w.o) - s.r) / big - .3, .2, 1.3), 0, 0))
	var R := big * (1 - q)
	if R < 3: return
	var up := eio(seg(w.t, .2, .6)) * (1 - seg(x, 0, .25)) if x >= 0 else eio(seg(w.t, .2, .6))
	field(fx, IRON, w.o, R * 1.9 + 14, w.t, R, {"who": L, "k": up, "ink": _ink(w), "px": _edge(w)})
	if up > .02: fx.lines(_spikes.bind(fx, w, R, up))


static func _spikes(fx: OrbFX, w: Dictionary, R: float, up: float) -> void:
	var S := .33 * SQ * Auras.wide(w)
	var ink := _ink(w)
	var n := int(R / S / .866) + 2
	var to: Array = w.s.to
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var h := Vector2((i + .5 * (j & 1)) * S, j * S * .866)
			h += _dir(_rnd(i * 31 + j * 17 + 900) * TAU) * S * .16
			var r := h.length()
			var a := h.angle()
			# (it is wider toward whoever it reaches for, and a clearing stays round you)
			var far := R * .93
			for q in to:
				var da := angle_difference(a, (q.p - w.o).angle())
				far += R * (.27 * q.k * exp(-da * da / .3) - (.10 if to.size() > 1 else .3) * q.k * exp(-pow(PI - absf(da), 2) / 1.1))
			if r > far or r < 21: continue
			var lean := h / r * 6.5
			var long := 8.0 + 3 * _rnd(i * 7 + j * 3)
			var thrust := 0.0
			for q in to:
				var v: Vector2 = q.p - w.o - h
				var da := absf(angle_difference(a, (q.p - w.o).angle()))
				var near: float = q.k * exp(-da * da / (.28 if to.size() > 1 else .55)) * clampf(r / R + .25, 0, 1)
				if near < .04: continue
				# those at the rim go right in, and pull back to go in again
				var beat := pow(maxf(0, sin((w.t * 2.6 + _rnd(i * 5 + j * 11)) * TAU)), .6)
				var reach := minf(maxf(v.length() - q.r * .35, 8), 1.25 * SQ) * clampf((r / R - .35) * 1.9, 0, 1)
				lean = lean.lerp(v.normalized() * maxf(long, reach * (.62 + .38 * beat)), near)
				thrust = maxf(thrust, near)
			_thorn(fx, w.o + h, lean * up, (3.5 + 1.3 * thrust) * minf(1, up * 1.5), ink)


## A cone seen from above, its lit side and the other.
static func _thorn(fx: OrbFX, p: Vector2, lean: Vector2, wide: float, ink: Color) -> void:
	var L := lean.length()
	if L < 1: return
	var u := lean / L
	var s := u.orthogonal() * wide
	if s.dot(Vector2(-.6, -.8)) < 0: s = -s
	var tip := p + lean
	var back := p - u * wide * .8
	fx._plain([p + s * 1.45 - u * 1.2, tip + u * 2.4, p - s * 1.45 - u * 1.2], ink)
	fx._plain([back, p + s, tip], Color("#aebfd0"))
	fx._plain([back, tip, p - s], Color("#3c4856"))
	fx._plain([p + s * .75, tip, p + s * .28], Color("#f3f8fc"))


# ---------- plant

static func _garden(fx: OrbFX, w: Dictionary, x: float, _t: float) -> void:
	var k := minf(1, w.t / .9) if x < 0 else 1 - x / .9
	if k > 0: field(fx, SPORES, w.o, w.R * 1.2 + 20, w.t, w.R * .97, {"k": k, "seed": w.seed * .1})
	# they sprout before you and dry up behind: a cap is where it is in the world, and lives while the ring goes by
	var S: Dictionary = w.s
	var far: float = 2.72 * SQ * Auras.wide(w)
	var n := int(20 * Auras.wide(w))
	if x < 0 and w.t > .08:
		for c in S.caps: if c.dry < 0 and absf(c.p.distance_to(w.o) - far) > 24: c.dry = w.t
		if S.caps.size() < 60:
			for i in n:
				if w.t < .08 + .02 * (i * 7 % n): continue
				var p: Vector2 = w.o + _dir((i + .35 * (_rnd(i + w.seed) - .5)) * TAU / n) * (far + 11 * (_rnd(i * 3 + w.seed) - .5))
				if S.caps.any(func(c): return c.dry < 0 and c.p.distance_to(p) < 29): continue
				if Run.zone.blocks_magic(p, 8, maxi(0, w.storey)): continue
				S.caps.append({"p": p, "t": w.t, "dry": -1.0, "kind": randi() % 4, "a": Run.rand() * TAU, "k": .55 + .45 * Run.rand()})
	elif x >= 0: for c in S.caps: if c.dry < 0: c.dry = w.ended + .3 * _rnd(int(c.p.x))
	S.caps = S.caps.filter(func(c): return c.dry < 0 or w.t - c.dry < .85)
	fx.lines(_caps.bind(fx, w))


static func _caps(fx: OrbFX, w: Dictionary) -> void:
	for c in w.s.caps:
		var q: float = w.t - c.t
		var k: float = c.k * (eo(q / .22) * (1 + .22 * lens(seg(q, .12, .4)))) * (1 + .03 * sin(w.t * 3 + c.a))
		var old: float = seg(w.t - c.dry, 0, .5) if c.dry >= 0 else 0.0
		var gone: float = seg(w.t - c.dry, .45, .85) if c.dry >= 0 else 0.0
		fx.disc(c.p + Vector2(4, 6) * k, 17 * k * (1 - gone), Color(.05, .04, .03, .26))
	for c in w.s.caps:
		var q: float = w.t - c.t
		var k: float = c.k * (eo(q / .22) * (1 + .22 * lens(seg(q, .12, .4)))) * (1 + .03 * sin(w.t * 3 + c.a))
		var old: float = seg(w.t - c.dry, 0, .5) if c.dry >= 0 else 0.0
		var gone: float = seg(w.t - c.dry, .45, .85) if c.dry >= 0 else 0.0
		pic(fx, "cap", c.kind * 5 + mini(4, int(old * 4.99)), c.p, 0, k * (1 - .9 * gone))


static func _motes(fx: OrbFX, w: Dictionary, x: float) -> void:
	var k := 1.0 if x < 0 else 1 - x / 1.1
	for c in w.s.caps:
		if c.dry >= 0: continue
		for i in 3:
			var u := fposmod(w.t * .45 + _rnd(i * 5 + int(c.p.x)), 1.0)
			var p: Vector2 = c.p.lerp(w.o, .62 * u) + _dir(u * 5 + i * 2 + c.a) * 13 * u
			fx.disc(p, 1.7 * lens(u) * k, Color("#eef6c0"))


## (Poison.draw) Spores show on the body itself: a green stain for each dose.
static func stains(fx: OrbFX, e: Enemy, n: int) -> void:
	for i in n:
		var a := i * 2.4 + e.get_instance_id() % 7 + e.rotation_face
		var p := e.position + _dir(a) * e.r * (.18 + .1 * i)
		var r := clampf(e.r * .24, 3.2, 8) * (1 + .08 * sin(Run.time * 4 + i))
		fx.disc(p, r + 1.3, Color("#1f3a10"))
		fx.disc(p, r, Color("#5fa822"))
		fx.disc(p + Vector2(-.25, -.3) * r, r * .5, Color("#b4e84a"))


# ---------- frost

static func _snow(fx: OrbFX, w: Dictionary, x: float) -> void:
	var k := 1.0 if x < 0 else 1 - seg(x, .3, 1.9)
	var R: float = w.R if x < 0 else w.shut
	field(fx, RIME, w.o, R * 1.35 + 10, w.t, R * .97, {"k": k})
	var b := minf(1, w.t / .5) if x < 0 else 1 - x / .45
	if b <= 0: return
	var L := []
	for e in Run.E: if e.hp > 0 and L.size() < 12 and e.position.distance_to(w.o) < R: L.append(_v4((e.position.x - w.o.x) / SQ, (e.position.y - w.o.y) / SQ, 0, 0))
	for f in w.s.figures: if f.up > 0: L.append(_v4((f.p.x - w.o.x) / SQ, (f.p.y - w.o.y) / SQ, 0, 0))
	field(fx, BLIZZARD, w.o, R * 1.25 + 14, w.t, R * .99, {"who": L, "k": b})


static func _retinue(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	fx.lines(_flakes.bind(fx, w, x))
	var P := Run.P
	var L: Array = fx.get_meta("carved", [])
	for f in w.s.figures:
		var k: float = f.up
		if f.gone >= 0 and f.broke < 0 and w.t - f.gone < .3: k = 1 - (w.t - f.gone) / .3
		if k > .01: L.append([P._sprite.texture, f.p + Vector2(0, -3 * (1 - k)), P.facing(), P._sprite.scale * (.55 + .45 * eo(k)), minf(1, k * 1.6), f.i])
	fx.set_meta("carved", L)
	for m in w.marks: if m.k == "ice": fx.lines(pic.bind(fx, "ice", clampi(int((Run.time - m.t) / m.life * 12), 0, 11), m.p, float(m.seed), 1.0, 1.0))
	# (a glint runs over each, one after another)
	if x < 0: fx.lines(func():
		for f in w.s.figures:
			var u := fposmod(t * .45 + f.i / 3.0, 1.0)
			if f.up >= 1 and u < .16: LateFX._star(fx, f.p + Vector2(-9, -9), 9 * lens(u / .16), .4, Color.WHITE))


## Your own picture in ice, in a node of its own: it has a shader of its own.
static func _carved(fx: OrbFX) -> void:
	var L: Array = fx.get_meta("carved", [])
	var node: Node2D = fx.get_meta("carver") if fx.has_meta("carver") else null
	if node == null:
		if L.is_empty(): return
		node = Node2D.new()
		node.show_behind_parent = true
		var m := ShaderMaterial.new()
		m.shader = load("res://world/aura_ice.gdshader")
		node.material = m
		node.set_meta("rows", [])
		node.draw.connect(func():
			for q in node.get_meta("rows"):
				for d in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
					node.draw_set_transform(q[1] + d * 1.5, q[2], q[3])
					node.draw_texture(q[0], Vector2(-71, -72), Color(0, 0, 0, q[4]))
				node.draw_set_transform(q[1], q[2], q[3])
				node.draw_texture(q[0], Vector2(-71, -72), Color(1, 1, 1, q[4])))
		fx.add_child(node)
		fx.set_meta("carver", node)
	if L.is_empty() and node.get_meta("rows").is_empty(): return
	node.set_meta("rows", L)
	fx.set_meta("carved", [])
	node.queue_redraw()


static func _flakes(fx: OrbFX, w: Dictionary, x: float) -> void:
	var k := 1.0 if x < 0 else 1 - seg(x, 0, .5)
	if k <= 0: return
	for i in 54:
		var life := .5 + .55 * _rnd(i)
		var n := int(w.t / life + _rnd(i * 3))
		var u := fposmod(w.t / life + _rnd(i * 3), 1.0)
		var a := _rnd(i * 7 + n * 13) * TAU
		var r: float = lerpf(.25, 1.05, u) * w.R
		var p: Vector2 = w.o + _dir(a + .5 * u) * r
		if i % 3 == 0: fx.ribbon([p - _dir(a + .8) * 11 * k, p], [.3, 1.1 * lens(u) * k], Color(1, 1, 1, .85))
		else: fx.disc(p, (1.1 + 1.4 * _rnd(i)) * lens(u) * k, Color.WHITE)


# ---------- sand

static func _dried(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	for e in Run.E:
		if e.hp <= 0 or not e.has_meta("dried") or Run.time - e.get_meta("dried")[0] > 2: continue
		var k: float = e.get_meta("dried")[1] * (1 - seg(Run.time - e.get_meta("dried")[0], 1.2, 2))
		for i in 5: fx.crack(e.position + _dir(i * 1.26 + e.rotation_face) * e.r * .12, i * 1.26 + .5 * _rnd(i) + e.rotation_face, e.r * .78 * k, 1.5, Color("#3a2716"), i + e.get_instance_id() % 40)
	if x >= 0: return
	var wet: int = w.s.get("wet", 0)
	for e in w.s["in"]:
		if not is_instance_valid(e): continue
		# what they lose falls at their feet, and the ground swallows it
		for i in 7:
			var u := fposmod(t * 1.5 + _rnd(i + e.get_instance_id() % 31), 1.0)
			var n := int(t * 1.5 + _rnd(i + e.get_instance_id() % 31))
			var a := _rnd(i * 5 + n * 3) * TAU
			fx.disc(e.position + _dir(a) * (e.r * .6 + 17 * u), 2.0 * (1 - u * u), Color("#e8c983") if i % 2 else Color("#c79f5c"))
		if Auras.parched(e): continue
		# the water in them runs to you, along the cracks; with five, a stream
		var full := wet >= AuraData.KINDS.sand.most
		for i in (5 if full else 2):
			var u := fposmod(t * .95 + float(i) / (5 if full else 2) + _rnd(e.get_instance_id() % 53), 1.0)
			var side: Vector2 = (w.o - e.position).orthogonal().normalized()
			var pts := []
			for j in 5:
				var v := clampf(u - .11 + j * .0275, 0, 1)
				pts.append(e.position.lerp(w.o, v) + side * (9 * sin(v * 9 + e.get_instance_id() % 9) * lens(v)))
			var z := lens(u) * (1.0 if full else .7)
			fx.ribbon(pts, [.4, 1.9 * z, 2.5 * z, 1.9 * z, .4], Color("#1b3f78"))
			fx.ribbon(pts, [.2, 1.1 * z, 1.5 * z, 1.1 * z, .2], Color("#5fb0f5"))


# ---------- steam

static func _puffs(fx: OrbFX, w: Dictionary, x: float) -> void:
	var L := []
	var far: float = w.R if x < 0 else w.shut
	for m in w.s.puffs:
		var e: float = (w.t - m[0]) / .85
		if e >= 1: continue
		for i in 10:
			var side := 1 if i % 2 else -1
			var a: float = m[2] + side * (PI / 2 + lerpf(.95, 3.1, pow(m[1], 1.5)) * (_rnd(i * 3 + int(m[0] * 50)) - .5))
			var go: float = (.25 + .78 * _rnd(i * 7 + int(m[0] * 90))) * (.45 + .55 * m[1])
			var p := _dir(a) * (11 + far * go * eo(e)) / SQ
			L.append(_v4(p.x, p.y, (.13 + .34 * eo(e)) * (.55 + .45 * m[1]), e))
	if not L.is_empty(): field(fx, CLOUD, w.o, far + 50, w.t, 0, {"who": L, "seed": w.seed * .07})


## While the rhythm lasts, a short puff with each spell (Spells.cast_slot), off your shoulders.
static var after := []
static func jet() -> void: after.append([Run.time, (Run.P.aim - Run.P.position).angle()])
static func jets(fx: OrbFX) -> void:
	after = after.filter(func(j): return Run.time - j[0] < .6 and Run.time >= j[0])
	if after.is_empty(): return
	var L := []
	for j in after:
		var e: float = (Run.time - j[0]) / .6
		for i in 8:
			var a: float = j[1] + (1 if i % 2 else -1) * (PI / 2 + .5 * (_rnd(i * 3 + int(j[0] * 50)) - .5) + .3)
			var p := _dir(a) * (11 + 42 * (.4 + .6 * _rnd(i)) * eo(e)) / SQ
			if L.size() < 78: L.append(_v4(p.x, p.y, .09 + .19 * eo(e), e))
	field(fx, CLOUD, Run.P.position, 90, Run.time, 0, {"who": L})


# ---------- light

static func _dawn(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	if w.has("of"): return
	var k := eio(w.t / .4) if x < 0 else 1 - eio(x / .48)
	var L := []
	for o in Run.AURAS: if o.el == "light" and not o.has("echo") == not w.has("echo") and (o.ended < 0 or is_same(o, w) or is_same(o.get("of"), w)): L.append(_v4((o.o.x - w.o.x) / SQ, (o.o.y - w.o.y) / SQ, (o.R if x < 0 else w.shut) / SQ, k))
	var far: float = w.R + 20
	for f in Run.FLAMES:
		if f.t >= f.life or f.storey != Flames._storey() or f.p.distance_to(w.o) > 700 or L.size() >= 16: continue
		L.append(_v4((f.p.x - w.o.x) / SQ, (f.p.y - w.o.y) / SQ, AuraData.KINDS.light.flame * Auras.wide(w) / SQ, k * minf(1, f.t / .3) * minf(1, (f.life - f.t) / .4)))
		far = maxf(far, f.p.distance_to(w.o) + 90)
	if w.has("twin"): far = maxf(far, w.twin.o.distance_to(w.o) + w.R + 10)
	var m := _node(fx, "aura_light", w.o, far)
	m.set_shader_parameter("who", PackedVector4Array(L))
	m.set_shader_parameter("many", L.size())
	m.set_shader_parameter("s", w.t)
	m.set_shader_parameter("f", w.t - w.s.beats[-1] if not w.s.beats.is_empty() else -1.0)
	# a thin gold line where each ends, so that it is known by day too
	fx.lines(func():
		for q: Vector4 in L:
			var pts := []
			for i in 49: pts.append(w.o + Vector2(q.x, q.y) * SQ + _dir(i * TAU / 48) * q.z * SQ * (.97 + .02 * sin(i * TAU / 48 * 5 + t)))
			fx.ribbon(pts, pts.map(func(_p): return (1.5 if w.tier > 0 else 1.0) * q.w), Color(Effects.rim("light") if w.tier > 0 else Color("#ffe9a0"), .6 * q.w))
		for i in 30:
			var u := fposmod(t * (.3 + .25 * _rnd(i)) + _rnd(i * 3), 1.0)
			fx.disc(w.o + _dir(_rnd(i * 7) * TAU) * w.R * sqrt(_rnd(i * 5)) + Vector2(4 * sin(t + i), -16 * u), 1.6 * lens(u) * k, Color("#fffbe2")))


## Whoever is struck shines more the more rounds reach it.
static func _lit(fx: OrbFX, w: Dictionary) -> void:
	for m in w.marks:
		if m.k != "lit": continue
		var e: float = (Run.time - m.t) / m.life
		var at: Vector2 = m.on.position if is_instance_valid(m.on) else m.p
		var n: int = 3 + 2 * m.n
		for i in n:
			var a: float = i * TAU / n + m.seed
			var r0: float = m.r * .75 + 9 * eo(e)
			var long: float = (9 + 4.5 * m.n) * (1 - e)
			fx.ribbon([at + _dir(a) * r0, at + _dir(a) * (r0 + long * .4), at + _dir(a) * (r0 + long)], [.4, (1.5 + .35 * m.n) * (1 - e), .2], Color("#fffbe2"))


# ---------- dark

static func _feast(fx: OrbFX, w: Dictionary, x: float, _t: float) -> void:
	var q := eio(x / .5) if x >= 0 else 0.0
	var R: float = (w.R if x < 0 else w.shut) * (1 - q)
	if R < 5: return
	var L := []
	for b in w.s.bites:
		var k := seg(w.t, b.t - .34, b.t - .1) * (1 - seg(w.t, b.t + .2, b.t + .6))
		if k > 0: L.append(_v4((b.p.x - w.o.x) / SQ, (b.p.y - w.o.y) / SQ, b.r * 1.15 / SQ * k, 0))
	field(fx, DARK, w.o, R * 1.5 + 60, w.t, R, {"who": L, "ink": _ink(w), "px": _edge(w)})
	fx.lines(_maws.bind(fx, w, R, x))


static func _maws(fx: OrbFX, w: Dictionary, R: float, x: float) -> void:
	# they open by themselves here and there, and shut on nothing
	if x < 0:
		for i in 3:
			var every := 1.7 + .5 * i
			var u := fposmod(w.t / every + i * .37, 1.0)
			var n := int(w.t / every + i * .37)
			var p: Vector2 = w.o + _dir(_rnd(i * 7 + n * 13 + w.seed) * TAU) * R * (.42 + .3 * _rnd(i + n * 5))
			if w.s.bites.any(func(b): return b.p.distance_to(p) < b.r + 30) or p.distance_to(Run.P.position) < 44: continue
			var k := eo(seg(u, 0, .2)) * (1 - eio(seg(u, .75, .95)))
			pic(fx, "jaws", clampi(int(8 - 8 * lens(seg(u, .1, .68))), 0, 8), p, _rnd(i + n) * TAU, .36 * k)
	for b in w.s.bites: if w.t <= b.t - .06 or b.on == null and w.t <= b.t - .08: _mouth(fx, w, b, false)


## Open under it, and shut over it.
static func _mouth(fx: OrbFX, w: Dictionary, b: Dictionary, _over: bool) -> void:
	var x: float = w.t - b.t
	var k: float = eo(seg(x, -.34, -.12)) * (1 - eio(seg(x, .22, .5)))
	pic(fx, "jaws", clampi(int(9 * seg(x, -.13, .02)), 0, 8), b.p, b.a, b.r / 60.0 * k)


static func _bites(fx: OrbFX, w: Dictionary, _x_: float) -> void:
	for b in w.s.bites:
		if b.on == null or w.t <= b.t - .06: continue
		var x: float = w.t - b.t
		if x < .32: _mouth(fx, w, b, true)
		# what it has taken comes to you, in drops
		for i in 9:
			var u := eio(seg(x, .02 + i * .045, .42 + i * .045))
			if u <= 0 or u >= 1: continue
			var to: Vector2 = Run.P.position
			var p: Vector2 = b.p.lerp(to, u) + (to - b.p).orthogonal().normalized() * 15 * sin(u * 4 + i) * lens(u)
			fx.disc(p, 4.0 * (1 - .5 * u) * (.6 + .5 * _rnd(i)), Color("#1a0a20"))
			fx.disc(p, 2.9 * (1 - .5 * u) * (.6 + .5 * _rnd(i)), Color("#d8427c") if i % 2 else Color("#a77bef"))

class_name BarrierFX
## How the barriers look (v0.214, docs/barreras.md; what they do, Barriers). What has a body comes drawn, in sheets of frames (tools/carto/barriers.cjs); wind, lightning, light and whatever flies about is painted live.
## On the ground: what lies under everybody; top: over the creatures; over: what shuts over you, which thins round wherever you are (barrier_dome.gdshader).

const SQ := 48.0
## Each sheet: how many squares wide its frames are, and how many there are in a row.
const SHEETS := {"egg": [5.0, 8], "nest": [6.0, 8], "hatch": [7.0, 8], "phoenix": [4.4, 8], "bell": [4.6, 8], "arms": [7.0, 8], "crown": [11.0, 8], "wet": [9.0, 8], "tortoise": [4.8, 8], "limbs": [7.4, 8], "crumble": [7.4, 8],
	"toll": [5.8, 8], "yoke": [5.0, 1], "broken": [7.4, 8], "crownleaf": [8.6, 8], "trunk": [6.6, 8], "arm": [6.6, 8], "igloo": [4.4, 8], "block": [1.9, 8], "top": [8.0, 8], "castle": [4.8, 8], "tower": [5.0, 8], "bank": [5.6, 8],
	"balloon": [6.4, 8], "loose": [4.6, 8], "bat": [1.3, 8]}
const HUES := ["#ff6a5a", "#ff9f45", "#ffd94a", "#6fd67a", "#55c8ea", "#6d8cf5", "#bb78ec"]
const INK := {"fire": "#4a1408", "water": "#12305c", "earth": "#1c1611", "wind": "#6d929c", "lightning": "#5a3606", "steel": "#1a222b", "plant": "#172a14", "frost": "#173a58", "sand": "#3f2b16", "steam": "#6d737c", "light": "#7a5410", "dark": "#08050e"}
const SPARK := {"fire": "#ffd06a", "water": "#d4f0ff", "earth": "#ecd2a2", "wind": "#eef8f6", "lightning": "#fff3a8", "steel": "#ffe9a8", "plant": "#dff29a", "frost": "#c8e6f8", "sand": "#dcbc82", "steam": "#eef0f2", "light": "#ffe08a", "dark": "#b78bff"}
static var _pics := {}
static var _faces := []
static var _shade := Color(.05, .04, .03, .28)


static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - clampf(x, 0, 1), 3)
static func eio(x: float) -> float: return smoothstep(0, 1, clampf(x, 0, 1))
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func _rnd(n: int) -> float: return OrbFX.rnd(n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _ink(w: Dictionary) -> Color: return Effects.rim(w.el) if w.tier > 0 else Color(INK[w.el])


static func _tex(n: String) -> Texture2D:
	if not _pics.has(n):
		var f := "res://assets/spells/barriers/%s.webp" % n
		_pics[n] = ResourceLoader.load_threaded_get(f) if _asked.has(n) else load(f)
	return _pics[n]


## Those of the barriers on your bar are brought in beforehand, on the side, so that nothing stops the first time.
const OF := {"fire": ["egg", "nest", "hatch", "phoenix"], "water": ["bell", "arms", "crown", "wet"], "earth": ["tortoise", "limbs", "crumble"], "steel": ["toll", "yoke", "broken"], "plant": ["crownleaf", "trunk", "arm"], "frost": ["igloo", "block", "top"],
	"sand": ["castle", "tower", "bank"], "steam": ["balloon", "loose"], "dark": ["bat"]}
static var _asked := {}
static func ready(el: String) -> void:
	for n in OF.get(el, []):
		if _pics.has(n) or _asked.has(n): continue
		_asked[n] = 1
		ResourceLoader.load_threaded_request("res://assets/spells/barriers/%s.webp" % n)


static func _put(ci: CanvasItem, n: String, i: int, p: Vector2, a: float, k: Vector2, tint: Color) -> void:
	var tex := _tex(n)
	var c := tex.get_width() / float(SHEETS[n][1])
	ci.draw_set_transform(p, a, k * SHEETS[n][0] * SQ / c)
	ci.draw_texture_rect_region(tex, Rect2(-c / 2, -c / 2, c, c), Rect2(i % SHEETS[n][1] * c + .5, i / SHEETS[n][1] * c + .5, c - 1, c - 1), tint)


## A frame of one of them, in its place among the lines.
static func pic(fx: OrbFX, n: String, i: int, p: Vector2, a := 0.0, k := 1.0, al := 1.0) -> void:
	if al <= .01 or k <= .01: return
	fx._flush()
	_put(fx, n, i, p, a, Vector2.ONE * k, Color(1, 1, 1, al))
	fx.draw_set_transform_matrix(Transform2D.IDENTITY)


## And one that shuts over you: `lo`, what is left of it just over you; from r0 to r1 squares away it is whole again.
static func dome(fx: OrbFX, n: String, i: int, p: Vector2, a := 0.0, k := 1.0, al := 1.0, lo := .2, r0 := .5, r1 := .95) -> void:
	if al <= .01 or k <= .01: return
	var node: Node2D = fx.get_meta("domes") if fx.has_meta("domes") else null
	if node == null:
		node = Node2D.new()
		node.show_behind_parent = true
		var m := ShaderMaterial.new()
		m.shader = load("res://world/barrier_dome.gdshader")
		node.material = m
		node.set_meta("rows", [])
		node.draw.connect(func():
			for q in node.get_meta("rows"): _put(node, q[0], q[1], q[2], q[3], Vector2.ONE * q[4], q[5]))
		fx.set_meta("domes", node)
		fx.add_child(node)
	var rows: Array = node.get_meta("rows")
	if node.get_meta("frame", -1) != Engine.get_process_frames():
		rows.clear()
		node.set_meta("frame", Engine.get_process_frames())
	rows.append([n, i, p, a, k, Color(lo, r0 / 5, r1 / 5, al)])
	(node.material as ShaderMaterial).set_shader_parameter("you", Run.P.global_position)
	node.queue_redraw()


## Once there is none left, the last of them goes too.
static func bare(fx: OrbFX) -> void:
	if not fx.has_meta("domes"): return
	var node: Node2D = fx.get_meta("domes")
	if node.get_meta("rows").is_empty(): return
	if node.get_meta("frame", -1) != Engine.get_process_frames():
		node.get_meta("rows").clear()
		node.queue_redraw()


## How far it has risen (0 to 1), how thick it still is over you, and how long since it opened (or -1).
static func _k(w: Dictionary) -> float: return clampf(w.t * Barriers.haste(w) / BarrierData.RISES, 0, 1)
static func _lo(w: Dictionary, lo: float) -> float: return lerpf(1, lo, eio(seg(w.t * Barriers.haste(w), BarrierData.RISES * .7, BarrierData.RISES * 1.3)))
static func _last(w: Dictionary) -> float: return w.t - w.blows[-1].e if not w.blows.is_empty() else 9.0
## Shaken by the blow it has just taken.
static func _shake(w: Dictionary, k := 2.4) -> Vector2:
	if w.blows.is_empty() or w.open >= 0 or w.blows[-1].get("free", false): return Vector2.ZERO
	var x := _last(w)
	return _dir(w.blows[-1].a) * sin(x * 80) * k * pow(1 - seg(x, 0, .45), 2)
static func _frame(x: float, a: int, n: int) -> int: return a + clampi(int(x * n), 0, n - 1)


static func ground(fx: OrbFX, t: float) -> void:
	for w in Run.BARRIERS:
		match w.el:
			"fire": fx.lines(_nest.bind(fx, w))
			"water": fx.lines(_wet.bind(fx, w, t))
			"earth": fx.lines(_tracks.bind(fx, w))
			"wind": fx.lines(_grass.bind(fx, w, t))
			"lightning": fx.lines(_burnt.bind(fx, w))
			"steel": fx.lines(_circle.bind(fx, w))
			"plant": fx.lines(_trunk.bind(fx, w, t))
			"frost": fx.lines(_under.bind(fx, w))
			"sand": fx.lines(_heap.bind(fx, w))
			"light": fx.lines(_lit.bind(fx, w, t))
			"dark": fx.lines(_pools.bind(fx, w, t))


static func top(fx: OrbFX, t: float) -> void:
	for w in Run.BARRIERS:
		var x := Barriers.since(w)
		match w.el:
			"fire": if x >= 0: fx.lines(_bird.bind(fx, w, x, t))
			"water":
				if x >= 0 and x < .7: fx.lines(_drawn.bind(fx, w, x))
				if x >= BarrierData.KINDS.water.opens and x < BarrierData.KINDS.water.opens + .68: fx.lines(func(): pic(fx, "crown", _frame((x - BarrierData.KINDS.water.opens) / .68, 0, 10), w.c, 0, Barriers.reach(w) / BarrierData.REACH))
				if Barriers.shut(w): fx.lines(_stings.bind(fx, w, t))
			"wind": fx.lines(_air.bind(fx, w, x, t))
			"steel": if x >= 0 or _last(w) < .5 and not w.blows.is_empty(): fx.lines(_rings.bind(fx, w, x))
			"frost": fx.lines(_blocks.bind(fx, w, x))
			"sand": fx.lines(_falls.bind(fx, w, x))
			"steam": if x >= BarrierData.KINDS.steam.opens: fx.lines(_flies.bind(fx, w, x, t))
			"plant": if x >= 0: fx.lines(_arms.bind(fx, w, x, t))
			"light": if x >= 0 or _last(w) < .6: fx.lines(_rays.bind(fx, w, x))
			"lightning": fx.lines(_bolts.bind(fx, w, x))


static func over(fx: OrbFX, t: float) -> void:
	for w in Run.BARRIERS:
		var x := Barriers.since(w)
		var k := _k(w)
		var c: Vector2 = w.c + _shake(w)
		var n: int = w.n
		match w.el:
			"fire":
				var beat := 4 + 3 * mini(n, 3)
				if x < 0: dome(fx, "egg", _frame(k, 0, 8) if k < 1 else 8 + mini(n, 3) * 4 + int(w.t * beat / TAU * 4) % 4, c, 0, 1, 1, _lo(w, .18), .5, 1.0)
				elif x < .52: fx.lines(func(): pic(fx, "hatch", _frame(x / .52, 0, 8), w.c))
			"water":
				var sq := eio(seg(x, 0, BarrierData.KINDS.water.opens - .06)) if x >= 0 else 0.0
				if x < BarrierData.KINDS.water.opens:
					var on := mini(4, n + (1 if x > .3 else 0))
					dome(fx, "bell", _frame(k, 0, 8) if k < 1 else 8 + on * 4 + int(w.t * 2 / TAU * 4) % 4, c, 0, (1 + .028 * sin(w.t * 3.1)) * (1 - .4 * sq), 1, _lo(w, .4), .45, .85)
			"earth": _shell(fx, w, x, k, c)
			"lightning": if x < BarrierData.KINDS.lightning.opens + .1: fx.lines(_ball.bind(fx, w, x, t))
			"steel": _toll(fx, w, x)
			"plant":
				if x < 0: dome(fx, "crownleaf", _frame(k, 0, 8), c, .02 * sin(t * 2.1), 1 + .008 * sin(t * 2.7), 1, _lo(w, .1), .62, 1.15)
				fx.lines(_heals.bind(fx, w, t))
			"frost": _igloo(fx, w, x, k, c)
			"sand": _castle(fx, w, x, k, c)
			"steam":
				if x < BarrierData.KINDS.steam.opens:
					var rock := .05 * sin(w.t * 2.6 + .9) + (sin(_last(w) * 12) * .13 * exp(-_last(w) * 3.4) if not w.blows.is_empty() else 0.0)
					var loose := seg(x, 0, BarrierData.KINDS.steam.opens) if x >= 0 else 0.0
					dome(fx, "balloon", _frame(k, 0, 6) if k < 1 else 6 + int(w.t * 2.6 / TAU * 8) % 8, c, rock + loose * .08 * sin(t * 40), 1 + .01 * sin(w.t * 3) + loose * .05 * sin(t * 47), 1, _lo(w, .42), .4, .8)
			"light": fx.lines(_gem.bind(fx, w, x, k, c, t))
			"dark": fx.lines(_bats.bind(fx, w, x, t))
		if not w.blows.is_empty() and w.el != "wind": fx.lines(_struck.bind(fx, w))
	bare(fx)


## Where each blow lands: a pale star and its bits.
static func _struck(fx: OrbFX, w: Dictionary) -> void:
	for b in w.blows:
		var x: float = w.t - b.e
		if x > .34 or b.get("free", false): continue
		var e := seg(x, 0, .34)
		var p: Vector2 = b.p if w.el != "dark" else w.c + _dir(b.a) * 40
		for i in 9:
			var a: float = b.a + i * TAU / 9 + .5 * _rnd(i + w.seed)
			var d := (10 + 26 * _rnd(i * 3 + w.seed)) * eo(e)
			var s := 5.5 * (1 - e * e)
			fx.ribbon([p + _dir(a) * d * .35, p + _dir(a) * (d + 9 * (1 - e))], [s * .9, .6], _ink(w))
			fx.ribbon([p + _dir(a) * d * .4, p + _dir(a) * (d + 7 * (1 - e))], [s * .5, .3], Color(SPARK[w.el]))
		if e < .4: fx.disc(p, 11 * (1 - e), Color(1, 1, 1, .9))


# ---- fire

static func _nest(fx: OrbFX, w: Dictionary) -> void:
	var x := Barriers.since(w)
	# (where it has flown, the ground stays black a while)
	for i in range(0, w.s.get("path", []).size(), 4):
		var q: Array = w.s.path[i]
		var off: float = 1 - seg(w.t - q[1], .7, 1.4)
		if q[0].distance_to(w.c) < 104 or off <= 0: continue
		for j in 2: fx.disc(q[0] + _dir(_rnd(i + j * 7) * TAU) * 15 * _rnd(i * 3 + j), (4 + 9 * _rnd(i * 5 + j)) * off, Color(.09, .065, .045, .5))
		if _rnd(i * 11) < .5: fx.disc(q[0] + _dir(_rnd(i) * TAU) * 14, 1.6 * off, Color("#ff9233") if i % 3 else Color("#ffd06a"))
	var go := seg(x, 1.9, 2.7)
	pic(fx, "nest", _frame(_k(w), 0, 8) if go <= 0 else _frame(go, 8, 8), w.c)


static func _bird(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var d: Dictionary = BarrierData.KINDS.fire
	var path: Array = w.s.get("path", [])
	if path.size() < 2: return
	var fin := seg(x, d.opens + d.lap, d.opens + d.lap + .5)
	var p: Vector2 = path[-1][0]
	var a: float = path[-2][0].angle_to_point(p)
	var k := .8 * lerpf(.35, 1, eo(seg(x, d.opens, d.opens + .35)))
	var at := p + _dir(a) * 52 * eo(fin)
	# tongues of fire left along its way
	for i in range(0, path.size(), 3):
		var e := seg(w.t - path[i][1], 0, .5 + .25 * _rnd(i))
		if e <= 0 or e >= 1: continue
		var q: Vector2 = path[i][0] + _dir(_rnd(i * 3) * TAU) * 15
		var up := Vector2(.25 * (_rnd(i) - .5), -1)
		var L := 24.0 * lens(.25 + .75 * e) * (.6 + _rnd(i + 5))
		for m in [[1.0, "#4a1408"], [.84, "#d9481e"], [.58, "#ff9233"], [.3, "#ffd06a"]]: fx.ribbon([q, q + up * L * .5 * m[0], q + up * L * m[0] + Vector2(3 * sin(t * 9 + i), 0)], [5.0 * m[0] * (1 - e * .6), 3.6 * m[0] * (1 - e * .6), .3], Color(m[1]))
	# its three long plumes, that follow the way it came
	if fin < .8:
		for m in [[1.15, _ink(w)], [.9, Color("#d9481e")], [.64, Color("#ff9233")], [.36, Color("#ffd06a")]]:
			for j in 3:
				var pts := []
				var wide := []
				var long := (34 if j == 1 else 25) * (1 - fin)
				for i in 15:
					var u := i / 14.0
					var q := _came(path, path.size() - 1 - u * long)
					var side := (_came(path, path.size() - 1 - u * long + 2.5) - _came(path, path.size() - 1 - u * long - 2.5)).orthogonal().normalized()
					pts.append(q + side * ((j - 1) * (5 + 17 * u) + 3 * sin(t * 14 - u * 7 + j) * u) + _dir(a) * (52 * eo(fin) - 14) * (1 - u))
					wide.append((3.2 + 5.5 * u * u) * m[0] * minf(1, (1 - u) * 6 + .12) * k * 1.2)
				fx.ribbon(pts, wide, m[1])
	if fin < .75: pic(fx, "phoenix", int(t * 13 / TAU * 8) % 8, at, a, k * (1 - .8 * seg(fin, .35, .75)))
	# and it comes apart into its own feathers
	if fin > .3:
		var e := seg(x, d.opens + d.lap + .15, d.opens + d.lap + .8)
		for i in 20:
			var b := a + (i - 9.5) * .25
			var q := at + _dir(b) * (12 + 50 * _rnd(i + 4) * eo(e))
			var s := 5.0 * (1 - e) * (.5 + .7 * _rnd(i))
			if s < .4: continue
			fx.ribbon([q - _dir(b + .8) * s * 2.2, q, q + _dir(b - .5) * s * 2.2], [.3, s, .3], Color("#d9481e") if i % 2 else Color("#ff9233"))
			fx.ribbon([q - _dir(b + .8) * s * 1.3, q, q + _dir(b - .5) * s * 1.3], [.2, s * .5, .2], Color("#ffd06a"))


## Where it was so many steps of its way ago.
static func _came(path: Array, i: float) -> Vector2:
	i = clampf(i, 0, path.size() - 1.001)
	return path[int(i)][0].lerp(path[int(i) + 1][0], i - int(i))


# ---- water

static func _wet(fx: OrbFX, w: Dictionary, t: float) -> void:
	var x := Barriers.since(w)
	var o: float = BarrierData.KINDS.water.opens
	if x >= o: pic(fx, "wet", _frame((x - o) / 1.95, 0, 12), w.c)
	if x >= o: return
	var sq := eio(seg(x, 0, o)) if x >= 0 else 0.0
	fx.disc(w.c + Vector2(6, 10), 92 * eo(_k(w)) * (1 - .4 * sq), Color(.05, .11, .19, .28))
	var k := (1 - .4 * sq) * (1 + .1 * sq)
	pic(fx, "arms", _frame(_k(w), 0, 4) if _k(w) < 1 else 4 + int(t * 3.4 / TAU * 12) % 12, w.c, -.9 * sq, k)


## An arm that reaches whoever it stings.
static func _stings(fx: OrbFX, w: Dictionary, t: float) -> void:
	for e in w.s.get("on", []):
		if not is_instance_valid(e) or e.hp <= 0: continue
		var a: float = (e.position - w.c).angle()
		for j in [-1, 0, 1]:
			var o: Vector2 = w.c + _dir(a + j * .17) * w.R * .95
			var pts := []
			for i in 9:
				var u := i / 8.0
				var to: Vector2 = e.position + _dir(a + PI + u * 4.6 * (j if j else 1) + j * .8) * (e.r + 1)
				pts.append(o.lerp(to, minf(1, u * 1.7)) + _dir(a + PI / 2) * 4 * sin(t * 5 + i * 1.1 + j * 2) * (1 - u))
			fx.ribbon(pts, [3.4, 3.1, 2.9, 2.7, 2.5, 2.3, 2.0, 1.6, .8], _ink(w))
			fx.ribbon(pts, [2.1, 2.0, 1.8, 1.7, 1.5, 1.4, 1.2, .9, .4], Color("#3f8fe0"))
			fx.ribbon(pts, [.9, .9, .8, .7, .7, .6, .5, .4, .2], Color("#d4f0ff"))
		for i in 4:
			var u := fposmod(t * 2.6 + i * .25, 1.0)
			LateFX._star(fx, e.position + _dir(i * TAU / 4 + t) * (e.r + 2 + 6 * u), 4.5 * lens(u), t, Color("#d4f0ff"))


static func _drawn(fx: OrbFX, w: Dictionary, x: float) -> void:
	for i in 13:
		var e := seg(x, .26 * _rnd(i * 3), .26 * _rnd(i * 3) + .4)
		if e <= 0 or e >= 1: continue
		var r1 := lerpf(Barriers.reach(w) * .85, 56, e * e * .5 + e * .5)
		var pts := []
		var wide := []
		for j in 11:
			var u := j / 10.0
			var a := i * 2.39996 - .55 * e - .55 * (1 - u)
			pts.append(w.c + _dir(a) * lerpf(r1 + 46, r1, u))
			wide.append(4.2 * lens(.06 + .9 * u) * lens(.1 + .85 * e))
		fx.ribbon(pts, wide.map(func(v): return v * 1.4), _ink(w))
		fx.ribbon(pts, wide, Color("#3f8fe0"))
		fx.ribbon(pts, wide.map(func(v): return v * .45), Color("#d4f0ff"))


# ---- earth

static func _way(w: Dictionary, x: float) -> float: return lerp_angle(0.0, w.a, eio(seg(x, 0, BarrierData.KINDS.earth.opens * .75))) if x >= 0 else 0.0


static func _tracks(fx: OrbFX, w: Dictionary) -> void:
	var x := Barriers.since(w)
	if w.s.get("end", -1.0) < 0: fx.disc(w.c + Vector2(6, 11), 92 * eo(_k(w)), _shade)
	if x < 0: return
	var off: float = 1 - seg(w.t - w.s.end, .7, 1.3) if w.s.get("end", -1.0) >= 0 else 1.0
	var way := _dir(w.a)
	for i in int(w.s.get("went", 0.0) / 34):
		for m in [1, -1]:
			var p: Vector2 = w.s.from + way * (i * 34 - 56 + (17 if m > 0 else 0)) + way.orthogonal() * m * (68 + 5 * _rnd(i))
			fx.disc(p, 10 + 2 * _rnd(i * 5 + m), Color(.2, .16, .1, .36 * off))
			for h in [-1, 0, 1]: fx.disc(p + way * 12 + way.orthogonal() * h * 7, 3, Color(.2, .16, .1, .36 * off))
	if w.s.get("end", -1.0) < 0:
		# (the dust its feet raise)
		if x >= BarrierData.KINDS.earth.opens:
			for i in 6:
				var v := fposmod(w.t * 2.4 + _rnd(i), 1.0)
				fx.disc(w.c - way * (54 + 34 * v) + way.orthogonal() * (74 if i % 2 else -74) + _dir(i * 2.4) * 12 * v, 9 * lens(v), Color(.72, .65, .5, .35 * (1 - v)))


static func _shell(fx: OrbFX, w: Dictionary, x: float, k: float, c: Vector2) -> void:
	if w.s.get("end", -1.0) >= 0:
		fx.lines(func(): pic(fx, "crumble", _frame((w.t - w.s.end) / 1.35, 0, 12), w.c, w.a))
		return
	# (once it walks, you ride on its back: you are drawn over it)
	if Barriers.riding(w) and x > .25: return
	dome(fx, "tortoise", _frame(k, 0, 8) if k < 1 else 8 + mini(3, w.n), c, _way(w, x), 1, 1, _lo(w, .2), .42, .8)


## The shell under you, once you are up on it (Effects, in the air: over the creatures).
static func back(fx: OrbFX) -> void:
	for w in Run.BARRIERS:
		var x := Barriers.since(w)
		if w.el != "earth" or x < 0 or w.s.get("end", -1.0) >= 0: continue
		var u := seg(x, 0, BarrierData.KINDS.earth.opens)
		if u > .05: fx.lines(func(): pic(fx, "limbs", _frame(u, 0, 4) if u < 1 else 4 + int(w.s.went / (2.99 * SQ) * 12) % 12, w.c, _way(w, x), lerpf(.8, 1, eo(u))))
		if Barriers.riding(w) and x > .25: fx.lines(func(): pic(fx, "tortoise", 8 + mini(3, w.n), w.c, _way(w, x)))


# ---- wind: no wall, and no air

static func _grass(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var x := Barriers.since(w)
	var k := eo(_k(w)) * (1 - seg(x, .5, 1.2))
	if k <= .02: return
	fx.disc(w.c, w.R * eo(_k(w)), Color(.86, .93, .86, .2 * k))
	for i in 70:      # (the grass, pressed flat toward the edge)
		var a := i * 2.39996
		var p: Vector2 = w.c + _dir(a) * w.R * .96 * sqrt(_rnd(i)) * eo(_k(w))
		fx.ribbon([p, p + _dir(a) * (5 + 5 * _rnd(i * 3))], [1.1, .3], Color(.9, .97, .85, .5 * k))
	fx.ring(w.c, w.R * eo(_k(w)), 1.6, Color(.93, 1, .98, .55 * k))


static func _gust(fx: OrbFX, c: Vector2, r0: float, r1: float, a: float, sweep: float, wide: float, al: float, curl := false) -> void:
	var pts := []
	var ws := []
	for i in 13:
		var u := i / 12.0
		pts.append(c + _dir(a + sweep * u) * lerpf(r0, r1, u))
		ws.append(wide * lens(.05 + .92 * u))
	if curl:
		var o: Vector2 = c + _dir(a + sweep) * (r1 - 9)
		for i in 6:
			pts.append(o + _dir(a + sweep + signf(sweep) * (i + 1) * .75) * (9 - i))
			ws.append(wide * .45 * (1 - i / 6.0))
	fx.ribbon(pts, ws.map(func(v): return v + 1.1), Color(.43, .57, .61, .55 * al))
	fx.ribbon(pts, ws, Color(.95, .99, .98, .9 * al))


static func _air(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var d: Dictionary = BarrierData.KINDS.wind
	if x < 0:
		var k := eo(_k(w))
		for i in 5 + 2 * mini(3, w.n):      # (what there is of air goes round outside, and doesn't get in)
			var a := t * (.9 + .35 * _rnd(i)) + i * 2.39996
			_gust(fx, w.c, w.R + 5 + 9 * _rnd(i * 3), w.R + 8 + 9 * _rnd(i * 3), a, .7 + .5 * _rnd(i), 2.6 + .5 * w.n, k * (.6 + .4 * sin(t * 2 + i)), i % 2 == 0)
		for i in 5:
			var a := t * .8 + i * 1.3
			fx._leaf(w.c + _dir(a) * (w.R + 14 + 6 * sin(t * 2 + i)), a + 1.6 + sin(t * 3 + i), 4.5, Color("#d98a3a") if i % 2 else Color("#c0602c"))
		return
	var R := Barriers.reach(w)
	if x < d.opens + .1:
		for i in 26:
			var e := seg(x, .22 * _rnd(i * 7), .22 * _rnd(i * 7) + .34)
			if e <= 0 or e >= 1: continue
			var r := lerpf(R * (.75 + .3 * _rnd(i)), 12, e * e)
			_gust(fx, w.c, r + 70 * (1 - e) + 22, r, i * 2.39996 - .5, .5, 3.4, lens(.15 + .8 * e))
	if x >= d.opens:
		var e := seg(x, d.opens, d.opens + .55)
		for i in 9: _gust(fx, w.c, 14 + 74 * eo(e), 20 + 90 * eo(e), i * TAU / 9 + 1.2 * eo(e), .55, 4.6 * (1 - e), 1 - e * e, true)
		for i in 12:
			var p: Vector2 = w.c + _dir(i * 2.4) * (8 + 60 * eo(e) * _rnd(i + 3))
			fx.disc(p, (5 + 8 * _rnd(i)) * (1 - e), Color(.95, .99, .98, .55))
	for i in 6:
		var u := eo(seg(x, 0, d.opens))
		var b := eo(seg(x, d.opens, d.opens + .7))
		var a := i * 1.3 + 3 * u + b
		if b < 1: fx._leaf(w.c + _dir(a) * (lerpf(w.R + 14, 12, u) + 90 * b), a * 4, 4.5 * (1 - b * b), Color("#d98a3a") if i % 2 else Color("#c0602c"))


# ---- lightning

const SUN := ["#ffffff", "#fff3a8", "#f5c636", "#d68a14"]
static func _zap(fx: OrbFX, a: Vector2, b: Vector2, wide: float, s: int, w: Dictionary, tapers := true) -> void: fx.zap(a, b, wide, s, OrbFX.inks("lightning"), _ink(w), tapers)


static func _burnt(fx: OrbFX, w: Dictionary) -> void:
	var x := Barriers.since(w)
	var o: float = BarrierData.KINDS.lightning.opens
	if x < 0: fx.disc(w.c, 130 * eo(_k(w)), Color(1, .84, .36, .1 + .03 * w.n))
	if x < o: return
	var off := 1 - seg(x, 1.35, 1.85)
	for i in 9: fx.disc(w.c + _dir(i * 2.4) * 8 * sqrt(i), 14 - i * .7, Color(.16, .13, .07, .16 * off))
	for q in w.s.get("to", []):
		for i in 6: fx.disc(q[1] + _dir(i * 2.4) * 3.2 * i, 16 - 1.7 * i, Color(.11, .085, .055, .3 * off))


static func _ball(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var o: float = BarrierData.KINDS.lightning.opens
	var sq := eio(seg(x, 0, o)) if x >= 0 else 0.0
	var al := 1 - seg(x, o, o + .1)
	var R: float = w.R * 1.0 * (1 + .015 * sin(t * 9)) * (1 - .34 * sq) * eo(_k(w))
	var hot := .25 * (1 - seg(_last(w), 0, .2)) + .3 * sq
	for i in 7: fx.ring(w.c, R * (.985 - .055 * i), R * .03, Color(.95, .72, .2, (.3 - .035 * i + hot * .4) * al))
	fx.disc(w.c, R * .62, Color(1, .95, .62, (.05 + .02 * w.n + hot * .3) * al))
	var fr := int(t * 15)
	var on: Array = w.s.get("on", []) if x < 0 else []
	var toward := -99.0
	for e in on: if is_instance_valid(e): toward = (e.position - w.c).angle()
	var from = Run.P.position if w.c.distance_to(Run.P.position) < w.R * .8 else w.c
	for i in 15:
		var a := i * TAU / 15 + .5 * sin(t * (.7 + .5 * _rnd(i)) + i * 1.9)
		if toward > -90: a += wrapf(toward - a, -PI, PI) * .5
		var to: Vector2 = w.c + _dir(a) * R * (.985 if i % 4 != 3 else .74)
		_zap(fx, from + from.direction_to(to) * 24, to, 1.5 * al, fr * 3 + i * 31, w, false)
		if i % 4 != 3: fx.disc(to, 2.2 * al, Color(SUN[1]))
	# one thick one for each blow
	for i in w.blows.size():
		if i >= Barriers.most(): break
		var a: float = w.blows[i].a + .1 * sin(t * 2 + i * 2)
		_zap(fx, from + _dir(a) * 14, w.c + _dir(a) * R, 5.2 * al * eo(seg(w.t - w.blows[i].e, 0, .2)), fr * 5 + i * 53, w)
		fx.disc(w.c + _dir(a) * R, 5.5 * al, Color(SUN[1]))
	# its skin: short arcs that jump along it
	for i in 9:
		var f2 := int(t * 9 + i * .37)
		var a := i * TAU / 9 + .5 * _rnd(f2 + i * 5)
		_zap(fx, w.c + _dir(a) * R, w.c + _dir(a + .3 + .3 * _rnd(f2 * 3 + i)) * R, 2.1 * al, f2 * 7 + i, w)


static func _bolts(fx: OrbFX, w: Dictionary, x: float) -> void:
	var fr := int(w.t * 14)
	if x < 0:
		for e in w.s.get("on", []):
			if not is_instance_valid(e) or e.hp <= 0: continue
			var a: float = (e.position - w.c).angle()
			for j in 2: if (fr + j) % 3: _zap(fx, w.c + _dir(a + (.2 if j else -.16)) * w.R * .97, e.position, 2.8, fr * 3 + j, w)
		return
	var o: float = BarrierData.KINDS.lightning.opens
	if x < o: return
	var e := seg(x, o, o + .3)
	fr = int(w.t * 22)
	if e < 1:
		fx.disc(w.c, Barriers.reach(w) * eo(e), Color(1, .95, .66, .3 * (1 - e)))
		for i in 8: if e < .5: _zap(fx, w.c + _dir(i * TAU / 8 + .2) * 14, w.c + _dir(i * TAU / 8 + .2 + .12 * _rnd(i + fr)) * (30 + Barriers.reach(w) * .55 * eo(e * 2.2)), 3.0, fr * 3 + i * 17, w)
		for q in w.s.get("at", []): if e < .7: _zap(fx, w.c, q[0].position if is_instance_valid(q[0]) else q[1], 3.8, fr * 5 + int(q[1].x), w)
	var left: int = w.n - w.s.get("bolts", w.n)
	if left > 0 and e >= .6:      # (what is left of it round you, until the last bolt has gone)
		for i in 3 + left * 2: if _rnd(fr + i * 7) < .7: _zap(fx, w.c + _dir(i * 2.4 + fr) * 20, w.c + _dir(i * 2.4 + fr + .9) * (34 + 14 * _rnd(fr + i)), 1.8 + .5 * left, fr * 3 + i, w)
	for q in w.s.get("to", []):
		var u: float = w.t - q[2]
		if u < .22:
			_zap(fx, w.c, q[1], 10.5 * (1 - .5 * seg(u, .08, .22)), int(w.t * 26) * 7 + int(q[1].y), w)
			fx.disc(q[1], 42 * (1 - u / .22), Color(1, .96, .7, .6))
		if u < .6:
			for i in 7:
				var v := seg(u, 0, .3 + .3 * _rnd(i))
				if v < 1: _zap(fx, q[1] + _dir(i * 2.4) * (8 + 32 * eo(v)), q[1] + _dir(i * 2.4 + .4) * (16 + 38 * eo(v)), 2.0 * (1 - v), i + int(w.t * 15), w)


# ---- steel

static func _circle(fx: OrbFX, w: Dictionary) -> void:
	var k := eo(seg(_k(w), 0, .55))
	var al: float = .9 * (1 - seg(w.t * Barriers.haste(w), .4, .75))
	var x := Barriers.since(w)
	if x < 0 or x < 2.0: fx.disc(w.c + Vector2(5, 9), 95 * seg(_k(w), .2, 1), _shade)
	if al <= 0: return
	for q in [[2.16, 1.7], [1.9, 1.0]]: for i in int(36 * k): fx.ribbon([w.c + _dir(-1.6 + i * TAU / 36) * q[0] * SQ, w.c + _dir(-1.6 + (i + 1) * TAU / 36) * q[0] * SQ], [q[1], q[1]], Color(.96, .98, 1, al))
	for i in int(24 * k): fx.ribbon([w.c + _dir(-1.6 + i * TAU / 24) * 92, w.c + _dir(-1.6 + i * TAU / 24 + (.07 if i % 3 == 0 else 0.0)) * 102], [.8, .8], Color(.96, .98, 1, al))


static func _toll(fx: OrbFX, w: Dictionary, x: float) -> void:
	var d: Dictionary = BarrierData.KINDS.steel
	var c: Vector2 = w.c + _shake(w, 4.0)
	if x < 0:
		# it drops from above, and settles
		var u := _k(w)
		var dr := 1 - pow(seg(u, .1, .72), 3)
		if u > .1:
			dome(fx, "toll", 4, c, 0, 1 + .95 * dr + .035 * lens(seg(u, .72, 1)), seg(u, .1, .3), _lo(w, .08), .54, .64)
			dome(fx, "yoke", 0, c, 0, 1 + .95 * dr, seg(u, .1, .3), _lo(w, .75), .1, .5)
		return
	var down := 2.05
	if x < down:
		var up := eio(seg(x, 0, d.opens - .05)) * (1 - pow(seg(x, down - .42, down), 2))
		var sw := sin((x - d.opens) * PI / .55 + PI / 2) * eio(seg(x, d.opens - .3, d.opens - .05)) * (1 - .9 * seg(x, d.opens + .65, down - .2)) * (1 - seg(x, down - .25, down - .05)) * up
		var at: Vector2 = w.c - Vector2(0, 9 * up)
		dome(fx, "toll", clampi(4 + roundi(sw * 4), 0, 8), at, 0, 1 + .11 * up, 1, .08, .54, .64)
		dome(fx, "yoke", 0, at, 0, 1 + .11 * up, 1, .75, .1, .5)
	else: fx.lines(func(): pic(fx, "broken", _frame((x - down) / 1.2, 0, 12), w.c))


static func _wave(fx: OrbFX, c: Vector2, e: float, r0: float, r1: float, al := 1.0) -> void:
	if e <= 0 or e >= 1: return
	for j in 3:
		var r := lerpf(r0, r1, 1 - pow(1 - e, 1.6)) - j * 12
		if r < r0 * .9: continue
		var wide := (4.0 - .9 * j) * (1 - .75 * e)
		fx.ring(c, r, wide + 1.4, Color(.31, .38, .45, .6 * al * (1 - e * e)))
		fx.ring(c, r, wide, Color([Color("#f6fbff"), Color("#c3d2df"), Color("#96aabd")][j], al * (1 - e * e)))


static func _rings(fx: OrbFX, w: Dictionary, x: float) -> void:
	var d: Dictionary = BarrierData.KINDS.steel
	for b in w.blows: if not b.get("free", false): _wave(fx, w.c, seg(w.t - b.e, 0, .5), 94, 134, .85)
	if x < 0: return
	for h in [d.opens, d.opens + d.again]:
		var e := seg(x, h, h + .6)
		_wave(fx, w.c, e, 100, Barriers.reach(w) * 1.02)
		if e > 0 and e < 1:
			for i in 40:
				var p: Vector2 = w.c + _dir(i * TAU / 40 + .2 * _rnd(i)) * (lerpf(105, Barriers.reach(w) * .94, eo(e)) - 30 * _rnd(i * 3))
				fx.disc(p, (3 + 7 * _rnd(i * 5)) * (1 - e), Color(.68, .62, .44, .4 * (1 - e)))


# ---- plant

static func _stood(w: Dictionary) -> float:
	var d: Dictionary = BarrierData.KINDS.plant
	return w.t - w.open - (d.opens + d.sweep) / Barriers.haste(w) - d.stands if w.open >= 0 else -9.0


static func _trunk(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var x := Barriers.since(w)
	var end := seg(_stood(w), 0, 1.0)
	var gap := seg(x, 1.35, 1.7)
	pic(fx, "trunk", _frame(end, 16, 8) if end > 0 else _frame(gap, 12, 4) if gap > 0 else 8 + mini(3, w.n) if _k(w) >= 1 else _frame(_k(w), 0, 8), w.c + _shake(w, 1.0))


static func _arms(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var d: Dictionary = BarrierData.KINDS.plant
	var end := seg(_stood(w), 0, 1.0)
	if x < d.opens: pic(fx, "crownleaf", 8 + clampi(int(eio(seg(x, .1, d.opens)) * 7.99), 0, 7) if x > .1 else 7, w.c)
	elif end > 0: pic(fx, "crownleaf", _frame(end, 16, 8), w.c)
	else:
		var v := (Barriers.arm(w, 0, x + .02) - Barriers.arm(w, 0, x - .02)) / .04
		for k in 4:
			var a := Barriers.arm(w, k, x) + .05 * sin(t * 2 + k) * seg(x, d.opens + d.sweep, d.opens + d.sweep + .3)
			var bend := -clampf(v * .12, -.9, .9)
			for q in w.s.slaps:      # (back a little, and down on them)
				if q.k != k: continue
				var u := seg(w.t - q.t, 0, .95)
				var off := wrapf(q.a - a, -PI, PI)
				a += (off + .5) * eio(seg(u, 0, .2)) * (1 - eio(seg(u, .55, 1))) - .5 * eio(seg(u, .2, .32)) * (1 - eio(seg(u, .55, 1)))
				bend = lerpf(bend, .55 * lens(seg(u, .05, .38)), 1 - seg(u, .4, .5))
			pic(fx, "arm", k * 5 + clampi(roundi(bend / .45) + 2, 0, 4), w.c + _dir(a) * 2.15 * SQ, a)
	for q in w.s.get("slaps", []):      # (leaves fly where one falls)
		var u := seg(w.t - q.t, .28, .7)
		if u <= 0 or u >= 1 or not is_instance_valid(q.e): continue
		for i in 7: fx._leaf(q.e.position + _dir(i * 2.4) * (10 + 26 * _rnd(i) * eo(u)), i * 2.4 + u * 5, 5 * (1 - u * u), Color("#a8d257") if i % 2 else Color("#6fa93a"))


static func _heals(fx: OrbFX, w: Dictionary, _t: float) -> void:
	if not Barriers.shut(w) or _k(w) < 1 or not Barriers.inside(w, Run.P.position) or Run.P.hp >= Run.P.max: return
	for i in 5:
		var e := fposmod(w.t * .6 + i / 5.0, 1.0)
		var p: Vector2 = Run.P.position + _dir(i * 2.5 + .6) * 21 - Vector2(0, 9 * e)
		var z := 4.2 * lens(.15 + .8 * e)
		for q in [[1.5, Color("#2c5a1c")], [0.0, Color("#c9ff7a")]]:
			fx.ribbon([p - Vector2(z + q[0], 0), p + Vector2(z + q[0], 0)], [z * .36 + q[0], z * .36 + q[0]], q[1])
			fx.ribbon([p - Vector2(0, z + q[0]), p + Vector2(0, z + q[0])], [z * .36 + q[0], z * .36 + q[0]], q[1])


# ---- frost

static func _under(fx: OrbFX, w: Dictionary) -> void:
	if Barriers.shut(w) or Barriers.since(w) < BarrierData.KINDS.frost.opens: fx.disc(w.c + Vector2(3, 6), 94 * _k(w), Color(.1, .2, .3, .26))


static func _igloo(fx: OrbFX, w: Dictionary, x: float, k: float, c: Vector2) -> void:
	if x >= BarrierData.KINDS.frost.opens:
		if x < BarrierData.KINDS.frost.opens + 1.5: fx.lines(func(): pic(fx, "top", _frame((x - BarrierData.KINDS.frost.opens) / 1.5, 0, 12), w.c))
		return
	var out := Barriers.gone(w)
	var j := .7 * sin(w.t * 90) if x >= 0 else 0.0
	c.x += j
	if out.is_empty(): return dome(fx, "igloo", _frame(k, 0, 10) if k < 1 else 10, c, 0, 1, 1, _lo(w, .25), .45, .85)
	dome(fx, "igloo", 11, c, 0, 1, 1, _lo(w, .25), .45, .85)
	for i in 12: if not out.has(i): dome(fx, "block", i, c + _dir(Barriers.block_a(w, i)) * 1.77 * SQ, 0, 1, 1, _lo(w, .25), .45, .85)


static func _blocks(fx: OrbFX, w: Dictionary, _x: float) -> void:
	for q in w.s.get("fly", []):
		if q.dead < 0:
			if w.t < q.go: continue
			fx.disc(q.p + Vector2(4, 9), 19, Color(.05, .11, .19, .28))
			pic(fx, "block", q.i, q.p, wrapf(q.a - Barriers.block_a(w, q.i), -PI, PI) + (.9 * (_rnd(q.i) - .5) * minf(1, q.d / 120)))
			continue
		var e := seg(w.t - q.dead, 0, .6)
		for i in 10:
			var a = i * 2.4 + q.i
			var p: Vector2 = q.p + _dir(a) * (8 + 40 * _rnd(i + q.i)) * eo(e)
			var z := (5 + 6 * _rnd(i * 3)) * (1 - e * e * e)
			if z < .6: continue
			var pts := [Vector2(1, 0), Vector2(.3, .55), Vector2(-.7, .4), Vector2(-.8, -.4), Vector2(.2, -.6)].map(func(v): return p + (v * z).rotated(a + 4 * e))
			fx.fan(pts.map(func(v): return p + (v - p) * 1.28), _ink(w))
			fx.fan(pts, Color("#8cc3ea"))
			fx.fan([pts[3], pts[4], pts[0]], Color("#f6fcff"))


## The ice it leaves for a while, and how it spreads (Shields.ice, those that say `big`).
static func rink(fx: OrbFX, q: Dictionary) -> void:
	var lasts: float = BarrierData.KINDS.frost.ice
	var x: float = q.t - ShieldData.KINDS.frost.lasts + lasts
	var R: float = q.R * lerpf(.45, 1, eo(seg(x, 0, .4)))
	var al := 1 - seg(x, lasts - .6, lasts)
	for l in [[1.0, Color(.78, .9, .97, .55)], [.965, Color(.45, .67, .83, .4)], [.95, Color(.68, .84, .94, .5)], [.62, Color(.84, .94, .99, .35)]]:
		var pts := [q.p]
		for i in 73:
			var a := i * TAU / 72
			pts.append(q.p + _dir(a) * R * l[0] * (.95 + .035 * sin(a * 5 + q.seed) + .025 * sin(a * 11 + q.seed * 2.0) + .012 * sin(a * 23)))
		fx.fan(pts, Color(l[1], l[1].a * al))
	for i in 9:      # (fine cracks and the shine across it)
		var p: Vector2 = q.p + _dir(i * 2.39996 + q.seed) * R * .8 * sqrt(_rnd(i * 3 + 1))
		var d := Vector2(1, -.72).normalized() * (12 + 22 * _rnd(i * 5)) * eo(seg(x, .15, .5))
		fx.ribbon([p - d, p, p + d], [.3, 1.5, .3], Color(1, 1, 1, .75 * al))
	for i in 11:
		var a := i * TAU / 11 + .3 * _rnd(i)
		var b: Vector2 = q.p + _dir(a) * R * .9
		fx.ribbon([b, b - _dir(a + .5 * (_rnd(i * 7) - .5)) * (14 + 30 * _rnd(i * 9))], [1.2, .3], Color(.36, .58, .74, .5 * al))


# ---- sand

static func _heap(fx: OrbFX, w: Dictionary) -> void:
	var x := Barriers.since(w)
	var o: float = BarrierData.KINDS.sand.opens
	var k := eo(seg(_k(w), 0, .7))
	var run := eo(seg(x, o, o + .55)) if x >= 0 else 0.0
	var off := 1 - seg(x, 2.6, 3.4)
	var R := lerpf(104 * k, Barriers.reach(w) * .96, run) * (1 - .35 * (1 - off))
	for q in [[1.0, Color("#946d3e")], [.95, Color("#c39f66") if run > 0 else Color("#b18850")], [.7, Color("#dcbc82")]]:
		if q[0] < .9 and run <= 0: continue
		var pts := [w.c]
		for i in 97:
			var a := i * TAU / 96
			pts.append(w.c + _dir(a) * R * q[0] * (1 + .07 * sin(a * 5 + w.seed) + .05 * sin(a * 9 + 2 * w.seed) + .02 * sin(a * 17)))
		fx.fan(pts, Color(q[1], .85 * off * (1.0 if run <= 0 else .8)))
	for i in 60: fx.disc(w.c + _dir(i * 2.39996) * R * sqrt(_rnd(i)) * .96, (.8 + 1.6 * _rnd(i * 3)), Color([Color("#f4dfaf"), Color("#946d3e"), Color("#77552f")][i % 3], off))
	# (and the towers, once they have fallen: a bank of loose sand)
	if w.s.get("fell", false):
		var v := seg(x, o + BarrierData.KINDS.sand.falls, o + BarrierData.KINDS.sand.falls + .2) * (1 - seg(x, 2.2, 3.1))
		for q in w.s.get("towers", []): pic(fx, "bank", clampi(int(v * 8), 0, 7), w.c + _dir(q.a) * (1.62 + 1.25) * SQ, q.a, 1, 1.0 if v > .06 else 0.0)


static func _castle(fx: OrbFX, w: Dictionary, x: float, k: float, c: Vector2) -> void:
	var o: float = BarrierData.KINDS.sand.opens
	if x >= 0 and x < o: c.x += sin(x * 95) * 1.4
	var fall := seg(x, o, o + .58) if x >= 0 else 0.0
	if fall < 1: dome(fx, "castle", _frame(fall, 9, 7) if fall > 0 else 8 if k >= 1 else _frame(k, 0, 8), c, 0, 1, 1, _lo(w, .3), .3, .6)
	for q in w.s.get("towers", []):
		if x >= o: continue
		var g: float = w.t - q.e
		var u := eo(seg(g, .03, .42)) * (1 + .1 * sin(seg(g, .03, .42) * PI))
		dome(fx, "tower", 0, c + _dir(q.a) * 1.62 * SQ + Vector2(1.35 * SQ, 0).rotated(q.a) * lerpf(.5, 1, u), q.a, lerpf(.5, 1, u), minf(1, u * 2), .45, .3, .7)


static func _falls(fx: OrbFX, w: Dictionary, x: float) -> void:
	var d: Dictionary = BarrierData.KINDS.sand
	if x < d.opens: return
	var e := pow(seg(x, d.opens, d.opens + d.falls), 2.1)
	var gone := seg(x, d.opens + d.falls, d.opens + d.falls + .32)
	if gone < 1: for q in w.s.get("towers", []): pic(fx, "tower", clampi(roundi(e * 9), 0, 9) if gone <= 0 else _frame(gone, 10, 6), w.c + _dir(q.a) * (1.62 + 1.35) * SQ, q.a)
	var b := seg(x, d.opens, d.opens + .6)
	if b > 0 and b < 1:
		for i in 34: fx.disc(w.c + _dir(i * 2.39996) * (76 + 110 * _rnd(i * 3) * eo(b)), (1.5 + 5 * pow(_rnd(i * 5), 2)) * (1 - b * b), [Color("#dcbc82"), Color("#c39f66"), Color("#b18850")][i % 3])
	if w.s.get("fell", false):
		var v := seg(x, d.opens + d.falls, d.opens + d.falls + .6)
		if v < 1: for q in w.s.get("towers", []): for i in 14: fx.disc(q.q + _dir(i * 2.39996 + q.a) * (14 + 52 * _rnd(i * 3) * eo(v)), (2 + 6 * pow(_rnd(i * 5), 2)) * (1 - v * v), [Color("#f4dfaf"), Color("#c39f66"), Color("#b18850")][i % 3])


# ---- steam

static func _puff(fx: OrbFX, p: Vector2, r: float, al := 1.0) -> void:
	if r < .8: return
	fx.disc(p, r + 1.2, Color(.43, .45, .49, .8 * al))
	fx.disc(p, r, Color(.83, .84, .86, al))
	fx.disc(p - Vector2(.1, .16) * r, r * .82, Color(.95, .96, .97, al))


static func _flies(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var r := Barriers.balloon(w)
	var L: Array = w.s.trail
	for i in L.size():
		var e: float = (w.t - L[i][1]) / .25
		var n := int(L[i][1] * 200)
		_puff(fx, L[i][0] - w.s.way * L[i][2] * (1.0 + .3 * e) + _dir(_rnd(n) * TAU) * 15 * e, (3 + L[i][2] * .22 * e * (.6 + .6 * _rnd(n * 7))) * (1 - pow(e, 4)), .92)
	if w.s.flat >= 0:
		var e := seg(w.t - w.s.flat, 0, 1.1)
		if e >= 1: return
		pic(fx, "loose", 8 + int(t * 9) % 8, w.s.p + Vector2(26 * eo(e), 14 * eo(e) + 5 * sin(e * 9)), w.s.way.angle() + 1.2 * sin(e * 6), lerpf(r / 57.0, .3, eo(e)) * (1 - seg(e, .75, 1)), 1)
		if e > .6: for i in 7: _puff(fx, w.s.p + Vector2(26, 14) + _dir(i * 2.4) * (4 + 15 * (e - .6)), 6 * lens(seg(e, .6, 1)))
		return
	fx.disc(w.s.p + Vector2(.3, .55) * r, r * .9, Color(.05, .04, .03, .2))
	var slack := seg(1 - float(w.s.left) / w.s.all, .35, .8)
	pic(fx, "loose", (8 if slack > .45 else 0) + int(t * 24) % 8, w.s.p, w.s.way.angle() + .16 * sin(t * 40), r / 57.0)
	for q in w.s.had.values():
		var e: float = (w.t - q[0]) / .3
		if e >= 0 and e < 1: for i in 5: _puff(fx, w.s.p - w.s.way * r + _dir(i * 2.4) * (8 + 20 * eo(e)), 6 * (1 - e * e), .9)


# ---- light: a brilliant, face by face

static func _cut() -> Array:
	if not _faces.is_empty(): return _faces
	var T := func(i: int) -> Vector2: return _dir(i * TAU / 8 + TAU / 16) * .47
	var S := func(i: int) -> Vector2: return _dir(i * TAU / 8 + TAU / 8) * .69
	var G := func(i: int) -> Vector2: return _dir(i * TAU / 8 + TAU / 16)
	var U := func(i: int) -> Vector2: return _dir(i * TAU / 8 + TAU / 8)
	var L := []
	for i in 8:
		L.append([T.call(i), S.call(i), T.call(i + 1)])
		L.append([T.call(i), S.call(i), G.call(i), S.call(i - 1)])
		L.append([S.call(i), G.call(i), U.call(i)])
		L.append([S.call(i), U.call(i), G.call(i + 1)])
	for i in L.size():
		var m := Vector2.ZERO
		for p in L[i]: m += p / L[i].size()
		_faces.append({"P": L[i], "c": m, "a": m.angle(), "r": m.length(), "i": i, "star": i % 4 == 0})
	return _faces


static func _gem(fx: OrbFX, w: Dictionary, x: float, k: float, c: Vector2, t: float) -> void:
	var o: float = BarrierData.KINDS.light.opens
	var br := seg(x, o + .35, o + 1.05) if x >= 0 else 0.0
	if br >= 1: return
	var flash := maxf(.5 * (1 - seg(_last(w), 0, .22)), eio(seg(x, 0, o)) * (.5 + .3 * sin(t * 40)) * (1 - br) if x >= 0 else 0.0)
	var see := 1 - _lo(w, 0)
	var ink := _ink(w)
	var R: float = BarrierData.R
	for f in _cut():
		var at = .62 * (fposmod(f.a / TAU + 1.25, 1.0) * .8 + (1 - f.r) * .2)
		var u := seg(k, at, at + .3)
		if u <= 0: continue
		var l: float = -(.42 * cos(f.a) + .52 * sin(f.a)) + .34 * sin(f.i * 5.3) + .25 * sin(t * 1.7 + f.i * 2.1)
		var col := Color("#ffffff") if l > .5 else Color("#fff6d6") if l > .1 else Color("#ffeebb") if l > -.3 else Color("#f8dd94") if l > -.6 else Color("#e8c063")
		var z := lerpf(.6, 1, eo(u))
		var turn := 0.0
		var m: Vector2 = c + f.c * R
		if br > 0:      # (it comes apart by its own faces)
			m += _dir(f.a) * eo(br) * (24 + 34 * _rnd(f.i))
			z = 1 - pow(seg(br, .15 + .3 * _rnd(f.i * 3), .7 + .3 * _rnd(f.i * 5)), 3)
			turn = 2.2 * eo(br) * (_rnd(f.i * 7) - .5)
			if z < .04: continue
		var pts: Array = f.P.map(func(p): return m + ((p - f.c) * R * z).rotated(turn))
		var near := clampf((m.distance_to(Run.P.position) - 24) / 34, 0, 1)
		var al := .95 * minf(1, u * 1.5) * lerpf(1, lerpf(.25, 1, near), see) * (.86 if f.star else 1.0)
		fx.fan(pts, Color(col, al))
		if not f.star and (f.i % 3 == 0 or _rnd(f.i) < .16 * w.n):      # (a little of each colour shut in its faces: more with each blow)
			var e := .35 + .2 * sin(t * 1.3 + f.i)
			fx.fan([pts[0].lerp(pts[1], e), pts[0].lerp(pts[2], e + .05), pts[0].lerp(pts[2], e + .35), pts[0].lerp(pts[1], e + .3)], Color(Color(HUES[f.i % 7]), (.5 + .13 * w.n) * al))
		var tw := pow(maxf(0, sin(t * 1.9 + f.i * 4.7)), 8) + flash * .8
		if tw > .1: fx.fan(pts, Color(1, 1, 1, minf(1, tw) * al))
		for i in pts.size(): fx.ribbon([pts[i], pts[(i + 1) % pts.size()]], [.55, .55], Color(ink.lightened(.25), al))
	if br <= 0 and k >= 1: for i in 16: fx.ribbon([c + _dir(i * TAU / 16 + TAU / 16) * R, c + _dir((i + 1) * TAU / 16 + TAU / 16) * R], [1.5, 1.5], ink)


static func _beam(fx: OrbFX, a: Vector2, b: Vector2, wide: float, col: Color, al: float, ink: Color) -> void:
	if al <= .03 or a.distance_to(b) < 2: return
	for q in [[1.9, Color(col, .3 * al)], [1.25, Color(ink, .7 * al)], [1.0, Color(col, al)], [.38, Color(1, 1, 1, al)]]: fx.ribbon([a, a.lerp(b, .5), b], [wide * .4 * q[0], wide * .8 * q[0], wide * 1.2 * q[0]], q[1])


static func _lit(fx: OrbFX, w: Dictionary, _t: float) -> void:
	var x := Barriers.since(w)
	fx.disc(w.c, 150 * eo(_k(w)), Color(1, .93, .67, .1 * (1 - seg(x, .8, 1.4))))
	if x < 1.0: fx.disc(w.c + Vector2(6, 10), 92 * eo(_k(w)), Color(.05, .04, .03, .2))


static func _rays(fx: OrbFX, w: Dictionary, x: float) -> void:
	var ink := _ink(w)
	for b in w.blows:
		var u: float = w.t - b.e
		if u > .6 or not b.has("to"): continue
		var al := 1 - eio(seg(u, .3, .6))
		var far: Vector2 = w.c - _dir(b.a) * w.R * .45      # (white as it goes in, and split where it crosses)
		_beam(fx, b.p, b.p.lerp(far, seg(u, 0, .07)), 2.8, Color("#fff3c4"), al, ink)
		for i in b.to.size():
			if u < .06 or not is_instance_valid(b.to[i]): continue
			_beam(fx, far, far.lerp(b.to[i].position, seg(u, .06, .16)), 2.6, Color(HUES[[0, 3, 5][i]]), al, ink)
		fx.disc(far, 4.5 * al, Color(1, 1, 1, al))
	if not w.s.has("shone"): return
	for i in w.s.to.size():
		var q: Array = w.s.to[i]
		var u: float = w.t - w.s.shone
		if u > .62: continue
		var at: Vector2 = q[0].position if is_instance_valid(q[0]) else q[1]
		var a: Vector2 = w.c + w.c.direction_to(at) * 24
		_beam(fx, a.lerp(at, seg(u, .34, .62) * .9), a.lerp(at, eo(seg(u, 0, .1))), 6.4 * (1 - .75 * eio(seg(u, .3, .62))), Color(HUES[i % 7]), 1, ink)
		if u > .06: LateFX._star(fx, at, 20 * (1 - seg(u, .1, .5)), w.t * 3, Color(HUES[i % 7]))


# ---- darkness: a thousand bats

static func _where(w: Dictionary, x: float, i: int) -> Array:      # [place, way, size]
	var u0 := sqrt((i + .5) / 50.0)
	var r := (.62 + 1.42 * pow(u0, 1.1)) * SQ
	var tt := _rnd(i * 13)
	var bn := seg(_k(w), .5 * tt, .5 * tt + .5)
	var a: float = i * 2.39996 + (1.15 + .75 * _rnd(i * 3)) * (1.55 - .33 * r / SQ) * w.t * (1 + .1 * w.n)
	var k := (.56 + .26 * _rnd(i * 7)) * lerpf(.3, 1, bn) * (1.0 if bn > 0 else 0.0)
	var p: Vector2 = w.c + _dir(a) * r * (1 + .06 * sin(w.t * 2.3 + i)) * lerpf(.15, 1, eo(bn))
	# (they part where something crosses)
	for b in w.blows:
		var e := lens(seg(w.t - b.e, -.05, .5))
		if e <= 0 or b.get("free", false): continue
		var ax: Vector2 = _dir(b.a)
		var n: float = (p - w.c).dot(ax.orthogonal())
		if absf(n) < 30: p += ax.orthogonal() * signf(n) * 20 * e * (1 - absf(n) / 30)
	# and they leave you room
	var d := p.distance_to(Run.P.position)
	if w.open < 0 and d < 40: p = Run.P.position + Run.P.position.direction_to(p) * lerpf(d, 40, seg(_k(w), .5, 1))
	var h := a + PI / 2 + .25 * sin(w.t * 3 + i)
	if x < 0: return [p, h, k]
	var D: Dictionary = BarrierData.KINDS.dark
	var to: Array = w.s.get("to", [])
	var back_at: float = D.flies + D.bites - .1
	var bk := eio(seg(x, back_at + .3 * tt, back_at + .55 + .35 * tt)) if not to.is_empty() else eio(seg(x, .3 * tt, .5 + .4 * tt))
	var at := p
	var u := 0.0
	if not to.is_empty():
		var q: Dictionary = to[i % to.size()]
		u = eio(seg(x, .22 * tt, .4 + .2 * tt))
		var wh = i * 2.4 + (1 if i % 2 else -1) * (3.4 + 1.5 * tt) * w.t
		var girth: float = (q.e.r if is_instance_valid(q.e) else 14.0)
		at = p.lerp(q.p + _dir(wh) * (girth * .5 + 22 * tt) * (1 + .35 * sin(w.t * 9 + i)), u)
		at += w.c.direction_to(q.p).orthogonal() * 42 * (tt - .5) * lens(u)
		if u > .15: h = p.angle_to_point(q.p) if u < 1 else at.angle_to_point(q.p) + .5 * sin(w.t * 11 + i)
	var home: Vector2 = Run.P.position
	if bk > 0:
		h = at.angle_to_point(home)
		at = at.lerp(home, bk) + at.direction_to(home).orthogonal() * 58 * (_rnd(i * 17) - .5) * lens(bk)
	return [at, h, k * (1 - .2 * u) * (1 - .95 * pow(bk, 3))]


static func _bats(fx: OrbFX, w: Dictionary, x: float, t: float) -> void:
	var L := []
	for i in 50:
		var q := _where(w, x, i)
		if q[2] > .06: L.append([q, i])
	for q in L: fx.disc(q[0][0] + Vector2(6, 10), 8 * q[0][2], Color(.04, .03, .06, .18))
	for q in L: pic(fx, "bat", (0 if _rnd(q[1] * 5) > .45 else 8) + int(t * (19 + 5 * _rnd(q[1])) / TAU * 8 + q[1]) % 8, q[0][0], q[0][1], q[0][2])
	# the life they bring: red drops, from each of them to you
	for q in w.s.get("to", []) if x >= 0 else []:
		if not q.has("drop"): continue
		for j in 2:
			var e := seg(w.t - q.drop, j * .18, j * .18 + .45)
			if e <= 0 or e >= 1: continue
			var side: Vector2 = q.p.direction_to(Run.P.position).orthogonal() * (1 if (q.n + j) % 2 else -1)
			var at := func(v: float) -> Vector2: return q.p.lerp(Run.P.position, v) + side * 24 * lens(v)
			var z := lens(.15 + .7 * e) * 1.2
			var pts := range(8).map(func(n): return at.call(clampf(eio(e) - .07 * (7 - n), 0, 1)))
			fx.ribbon(pts, range(8).map(func(n): return (.9 + 3.4 * pow(n / 7.0, 2)) * z), Color("#3a0814"))
			fx.ribbon(pts, range(8).map(func(n): return (.3 + 2.3 * pow(n / 7.0, 2)) * z), Color("#d8324f"))
			fx.disc(pts[-1], 4.8 * z, Color("#3a0814"))
			fx.disc(pts[-1], 3.7 * z, Color("#d8324f"))
			fx.disc(pts[-1] - Vector2(1, 1.3) * z, 1.4 * z, Color("#ffc2ca"))


static func _pools(fx: OrbFX, w: Dictionary, t: float) -> void:
	var x := Barriers.since(w)
	var k := eo(_k(w)) * (1 - .75 * seg(x, 0, .5)) * (1 - seg(x, 3.6, 4.2))
	for i in 5: fx.disc(w.c + Vector2(4, 8), (100 - 16 * i) * k, Color(.07, .04, .13, .09))
	if x < 0: return
	for q in w.s.get("to", []):
		var v := eo(seg(x, .35, .8)) * (1 - seg(x, 3.7, 4.3))
		var g: float = (q.e.r if is_instance_valid(q.e) else 14.0)
		fx.disc(q.p + Vector2(2, 4), (g + 9 + sin(t * 3)) * v, Color(.23, .14, .4, .8 * v))
		fx.disc(q.p + Vector2(2, 4), (g + 6 + sin(t * 3)) * v, Color(.05, .03, .09, .85 * v))

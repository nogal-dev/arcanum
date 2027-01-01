class_name CrossingArt
extends Node2D
## How what you conjure at a crossing looks (v0.196): how it forms from your bank to the other, how it stands and how it comes
## undone, with the Cartographer's drawings (assets/crossings, by tools/carto/crossings.py). Its rules are Crossing's and what
## each one does is in CrossData; nothing here decides anything.
##
## Everything is measured as in the drawings: squares along the crossing from your bank (0) to the other (N), and across it from
## its middle, + down the river. A whole picture is cut along its own stones, floes or flakes (pieces.json), so each one rises,
## sinks or melts by itself and yet they join without a seam. Three layers: what is on the water, the lava or in the gap, cut to
## their real shape (low), the ground that closes over a chasm (soil), and what you walk on (top).

const S := 48.0                # a square, in units
const PX := 128.0              # and in the pictures
const INK := Color("#15100c")
const HOT: Array[Color] = [Color("#fff0b8"), Color("#ffc45a"), Color("#f58a26"), Color("#d6500f"), Color("#8f2408")]
const GOLD := Color("#ffe9a8")
const FOAM := Color("#eef8ff")
## The four shapes a stretch can have, in this order from your bank.
const ORDER := [2, 0, 3, 1, 2, 1, 0, 3]
## The plain ground laid over each chasm that closes: how many units its patch is wide.
const SOIL := {"stormgap": 172.5, "deepgap": 240.0}
const ROOT := [[Color("#c79a5e"), Color("#9a6a38"), Color("#6e4623")], [Color("#b98a52"), Color("#8a5d31"), Color("#5f3c1f")], [Color("#d0a76c"), Color("#a57543"), Color("#744c28")]]
const VINE := [[Color("#8fc24d"), Color("#5a8f35"), Color("#365f26")], [Color("#7fb046"), Color("#4d7f30"), Color("#2e5322")], [Color("#a3cf62"), Color("#6a9c3e"), Color("#40692b")]]
const DRY := [Color("#a89050"), Color("#7d6a34"), Color("#4a3c1e")]

static var shapes := {}
static var _tex := {}
static var _made := {}

var by: Crossing
var low: Node2D
var soil: Node2D
var top: Node2D
var vapour: Node2D
var flames: Node2D
var dot_: Texture2D
var _puffs: Array = []
var _fires: Array = []

# the crossing being drawn: its stretches, its axes, seconds since it began (s) and since it began to go (e, or -1)
var c: Dictionary
var N := 5
var xf := Transform2D.IDENTITY
var s := 0.0
var e := -1.0
var fray := 0.0
var ci: Node2D

# the mesh being put together
var _v := PackedVector2Array()
var _u := PackedVector2Array()
var _k := PackedColorArray()
var _i := PackedInt32Array()


# ---------------------------------------------------------------- numbers

static func rnd(n: float) -> float: return fposmod(sin(n * 127.1 + 311.7) * 43758.5453, 1.0)
static func seg(t: float, a: float, b: float) -> float: return clampf((t - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - x, 3)
static func ei(x: float) -> float: return x * x * x
static func eio(x: float) -> float: return 2 * x * x if x < .5 else 1 - 2 * (1 - x) * (1 - x)
static func lens(x: float) -> float: return maxf(0, sin(PI * x))
## A smooth wander between -1 and 1.
static func no(x: float) -> float:
	var i := floorf(x)
	var f := x - i
	return lerpf(rnd(i), rnd(i + 1), f * f * (3 - 2 * f)) * 2 - 1
## 0 in the middle of the crossing, 1 at both banks.
func mid(x: float) -> float: return clampf(absf(x - N / 2.0) / (N / 2.0), 0, 1)
func at(x: float, y: float) -> Vector2: return Vector2((x - N / 2.0) * S, y * S)
func world(x: float, y: float) -> Vector2: return xf * at(x, y)
## How far in from each end its real shore is.
func bank() -> float: return 26.0 / (2 * by.reach()) * N
func dry(x: float) -> bool: return x < bank() or x > N - bank()

static func pic(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://assets/crossings/%s.webp" % n)
	return _tex[n]


## The pieces of a kind (stone, ice, obs) along the whole crossing: {x, y, P, r, sd, v, h}. on_land: also those on both banks.
func pieces(kind: String, on_land := false) -> Array:
	var key := "%s%d%s" % [kind, N, on_land]
	if _made.has(key): return _made[key]
	var out := []
	for i in range(-1 if on_land else 0, N + 1 if on_land else N):
		var v: int = ORDER[posmod(i, 8)]
		for q in shapes[kind][v]:
			var x: float = i + q.x
			if x < -.6 or x > N + .6: continue
			var P := PackedVector2Array()
			for p in q.P: P.append(Vector2(p[0], p[1]))
			out.append({"x": x, "y": float(q.y), "P": P, "r": float(q.r), "sd": float(q.sd), "v": v, "h": rnd(q.sd + i * 13), "h2": rnd(q.sd + i * 17)})
	_made[key] = out
	return out


## The sixteen shapes of slab, four to a stretch: {id, x, y, P, r, sd, h, big}.
func slabs() -> Array:
	var key := "slabs%d" % N
	if _made.has(key): return _made[key]
	var out := []
	for i in N:
		var v: int = ORDER[i % 8]
		for id in ["m%d" % v, "s%d0" % v, "s%d1" % v, "t%d" % v]:
			var P := PackedVector2Array()
			var r := 0.0
			for p in shapes.slab[id]:
				P.append(Vector2(p[0], p[1]))
				r = maxf(r, P[-1].length())
			var w: Dictionary = shapes.slabs[id]
			out.append({"id": id, "x": i + float(w.x), "y": float(w.y), "P": P, "r": r, "sd": id.hash() % 97 + i * 5.0, "h": rnd(i * 5 + id.hash() % 31), "big": not id.begins_with("t")})
	_made[key] = out
	return out


# ---------------------------------------------------------------- the layers

func _init(owner_: Crossing, tex: Texture2D, box: Vector2) -> void:
	by = owner_
	if shapes.is_empty(): shapes = JSON.parse_string(FileAccess.get_file_as_string("res://assets/crossings/pieces.json"))
	var im := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	im.fill(Color.WHITE)
	dot_ = ImageTexture.create_from_image(im)
	low = _layer(_paint_low, tex, box)
	soil = _layer(_paint_soil, tex, box)
	soil.material.set_shader_parameter("past", 12.0)
	soil.material.set_shader_parameter("soft", 5.0)
	if SOIL.has(by.site.id):
		soil.material.set_shader_parameter("ground", pic("ground-" + by.site.id))
		soil.material.set_shader_parameter("patch_size", SOIL[by.site.id])
	top = Node2D.new()
	top.draw.connect(_paint_top)
	add_child(top)
	vapour = _air(preload("res://world/vapour.gdshader"), _paint_vapour)
	flames = _air(null, _paint_flames)


func _layer(f: Callable, tex: Texture2D, box: Vector2) -> Node2D:
	var n := Node2D.new()
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/crossing_clip.gdshader")
	m.set_shader_parameter("shore", tex)
	m.set_shader_parameter("corner", by._corner)
	m.set_shader_parameter("size", box)
	n.material = m
	n.draw.connect(f)
	add_child(n)
	return n


func _air(shader: Shader, f: Callable) -> Node2D:
	var n := Node2D.new()
	if shader:
		n.material = ShaderMaterial.new()
		n.material.shader = shader
	n.z_index = 3
	n.draw.connect(f)
	add_child(n)
	return n


func refresh() -> void:
	tide(low.material)
	_puffs = []
	_fires = []
	for x in by.list: if _hold(x): _air_of()
	CrossingFX.air(self)
	for n in [low, soil, top, vapour, flames]: n.queue_redraw()


## In the marsh the water's edge comes and goes: what cuts by it is told where it is.
static func tide(m: ShaderMaterial) -> void:
	if not Tide.on(Run.zone): return
	var w: ShaderMaterial = Tide.w.pane
	if m.get_shader_parameter("zone") == null:
		for q in ["told", "heights"]: m.set_shader_parameter(q, w.get_shader_parameter(q))
		m.set_shader_parameter("heights_of", w.get_shader_parameter("ground"))
		m.set_shader_parameter("zone", Run.zone.size)
	m.set_shader_parameter("level", w.get_shader_parameter("level"))


## Take hold of a crossing: false if it is drawn elsewhere (the walkways of the Forge and of the mine).
func _hold(x: Dictionary) -> bool:
	if x["as"] == "gangway" or by.mines(x): return false
	c = x
	N = clampi(roundi(by.site.w / S + 1), 3, 8)
	var down: Vector2 = c.n.orthogonal()
	if down.y < 0 or down.y == 0 and down.x < 0: down = -down
	xf = Transform2D(c.n * (2 * by.reach() / N / S), down, c.p)
	s = c.get("s", 99.0)
	e = c.get("e", -1.0) if c.going else -1.0
	fray = clampf(1 - (c.until - Save.d.played) / CrossData.FRAY, 0, 1) if c.until > 0 else 0.0
	return true


func _paint_low() -> void: _each(low, _low_of)
func _paint_soil() -> void: _each(soil, _soil_of)
func _paint_top() -> void: _each(top, _top_of)

func _each(n: Node2D, f: Callable) -> void:
	ci = n
	for x in by.list:
		if not _hold(x): continue
		ci.draw_set_transform_matrix(xf)
		f.call()
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	if n == low: CrossingFX.low(self)
	elif n == top: CrossingFX.top(self)


func puff(p: Vector2, r: float, a: float, col := Color("#fbfcfe")) -> void: if a > .02 and r > .03: _puffs.append([p, r * S * 1.6, Color(col, minf(a, 1))])
func fire(p: Vector2, r: float, n: float, a := 1.0) -> void: if r > .04: _fires.append([p, r * S, fposmod(n, 97), a])

func _paint_vapour() -> void: for q in _puffs: vapour.draw_texture_rect(dot_, Rect2(q[0] - Vector2.ONE * q[1], Vector2.ONE * q[1] * 2), false, q[2])

## Fire from above: tongues that are born all round, curl as they run out and go thin, the ones beside one another a single blaze:
## all their dark edges first, then all their reds, and so on to the white of the middle.
func _paint_flames() -> void:
	if _fires.is_empty(): return
	ci = flames
	var t := Run.time
	for q in [[1.0, 1.9, Color("#4a1408")], [1.0, 0.0, Color("#c03a18")], [.74, 0.0, Color("#f0702a")]]:
		for f in _fires:
			var r: float = f[1] * q[0]
			var n: float = f[2]
			_round(f[0], func(a): return r * (.88 + .12 * sin(a * 3 + n * 5 + t * 4) + .1 * sin(a * 5 - t * 6 + n)) + q[1], Color(q[2], f[3]))
			for i in 6:
				var ph := t * (1.5 + .8 * rnd(n * 5 + i)) + rnd(n * 3 + i * 7)
				var m := fposmod(floorf(ph), 97)
				var p := ph - floorf(ph)
				var a := (i + .95 * rnd(n * 11 + i * 3.7 + m * 1.9)) * TAU / 6 + n
				var b := (rnd(n + i * 5 + m) - .5) * 1.3
				var h: float = r * (.7 + .8 * rnd(n * 2 + i + m * 3)) * eo(minf(1, p * 1.8))
				var w: float = r * (.5 + .25 * rnd(i + m)) * (1 - p * p)
				if w + q[1] < .4: continue
				for j in 7:
					var u := j / 6.0
					var d: float = r * .45 + u * (h + q[1]) + .3 * r * p * u
					var o := Vector2.from_angle(a + b * u * u * .6)
					var side: Vector2 = o.orthogonal() * (w * pow(1 - u, .7) + q[1] * (1 - u))
					var from := _v.size()
					for z in [-1.0, 1.0]:
						_v.append(f[0] + o * d + side * z)
						_u.append(Vector2.ONE * .5)
						_k.append(Color(q[2], f[3]))
					if j > 0: _i.append_array([from - 2, from - 1, from, from - 1, from + 1, from])
	for q in [[.6, Color("#ffc04a")], [.33, Color("#fff4c8")]]:
		for f in _fires:
			var n: float = f[2]
			var r: float = f[1] * q[0] * (.8 + .3 * sin(t * 11 + n * 5))
			_round(f[0], func(a): return r * (1.05 + .22 * sin(a * 2 + n * 5 + t * 3) + .16 * sin(a * 3 - t * 5 + n)), Color(q[1], f[3]))
	flush()


## A round patch in the map's own units, as far out as r(angle).
func _round(p: Vector2, r: Callable, col: Color) -> void:
	var from := _v.size()
	_v.append(p)
	_u.append(Vector2.ONE * .5)
	_k.append(col)
	for i in 16:
		_v.append(p + Vector2.from_angle(i * TAU / 16) * float(r.call(i * TAU / 16)))
		_u.append(Vector2.ONE * .5)
		_k.append(col)
		_i.append_array([from, from + 1 + i, from + 1 + (i + 1) % 16])



# ---------------------------------------------------------------- the tools

## A whole crossing, or the part of it between two points along it.
func whole(n: String, a := 1.0, x0 := -1.25, x1 := 99.0) -> void:
	x1 = minf(x1, N + 1.25)
	if a <= 0 or x1 <= x0: return
	var t := pic("%s-%d" % [n, N])
	var h := t.get_height() / PX
	ci.draw_texture_rect_region(t, Rect2(at(x0, -h / 2), Vector2((x1 - x0) * S, h * S)), Rect2((x0 + 1.25) * PX, 0, (x1 - x0) * PX, h * PX), Color(1, 1, 1, a))


func flush(n := "") -> void:
	if _i.is_empty(): return
	var t: RID = dot_.get_rid() if n == "" else pic(n).get_rid()
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _i, _v, _k, _u, PackedInt32Array(), PackedFloat32Array(), t)
	_v = PackedVector2Array()
	_u = PackedVector2Array()
	_k = PackedColorArray()
	_i = PackedInt32Array()


## A piece cut from a whole picture and put at p, sized z, turned a. big: its outermost corners reach out for the rim.
func cut(n: String, o: Dictionary, p: Vector2, z := Vector2.ONE, a := 0.0, col := Color.WHITE, grown := .012, big := true) -> void:
	var t := pic("%s-%d" % [n, N])
	var k := Vector2(PX / t.get_width(), PX / t.get_height())
	var h := t.get_height() / PX / 2
	var from := _v.size()
	_v.append(at(p.x, p.y))
	_u.append(Vector2(o.x + 1.25, o.y + h) * k)
	_k.append(col)
	for q: Vector2 in o.P:
		q *= 1 + grown / maxf(q.length(), .01)
		if big and absf(o.y + q.y) > .8: q.y += signf(o.y + q.y) * .4
		var w := (q * z).rotated(a) + p
		_v.append(at(w.x, w.y))
		_u.append(Vector2(o.x + q.x + 1.25, o.y + q.y + h) * k)
		_k.append(col)
	var m: int = o.P.size()
	for i in m: _i.append_array([from, from + 1 + i, from + 1 + (i + 1) % m])


## The outline of a piece where it is now.
func rim(o: Dictionary, p: Vector2, z: Vector2, a: float, w: float, col: Color, grown := .02) -> void:
	var out := PackedVector2Array()
	for q: Vector2 in o.P:
		var r := (q * (1 + grown / maxf(q.length(), .01)) * z).rotated(a) + p
		out.append(at(r.x, r.y))
	out.append(out[0])
	ci.draw_polyline(out, col, w, true)


func blot(o: Dictionary, p: Vector2, z: Vector2, a: float, col: Color, grown: float) -> void:
	var out := PackedVector2Array()
	for q: Vector2 in o.P:
		var r := (q * z * (1 + grown / maxf(q.length() * z.x, .01))).rotated(a) + p
		out.append(at(r.x, r.y))
	if absf(out[0].distance_to(out[2])) > .5: ci.draw_colored_polygon(out, col)


## The picture in columns from x0 to x1: tall(x) how much of its height it has there, col(x) its colour.
func columns(n: String, x0: float, x1: float, tall: Callable, col: Callable) -> void:
	if x1 <= x0 + .02: return
	var t := pic("%s-%d" % [n, N])
	var h := t.get_height() / PX / 2
	# (closer together toward its front, where it comes in quickly)
	var m := maxi(2, ceili((x1 - x0) / .09)) + 24
	for i in m + 1:
		var x := lerpf(x0, x1, 1 - pow(1 - i / float(m), 1.7))
		var k: float = tall.call(x)
		var from := _v.size()
		for y in [-1.0, 1.0]:
			_v.append(at(x, y * h * k))
			_u.append(Vector2((x + 1.25) * PX / t.get_width(), .5 + .5 * y))
			_k.append(col.call(x))
		if i > 0: _i.append_array([from - 2, from - 1, from, from - 1, from + 1, from])
	flush("%s-%d" % [n, N])


## The picture in rows, each from a(y) to b(y).
func rows(n: String, a: Callable, b: Callable, col := Color.WHITE) -> void:
	var t := pic("%s-%d" % [n, N])
	var h := t.get_height() / PX / 2
	var m := int(h * 2 / .1)
	for i in m + 1:
		var y := lerpf(-h, h, i / float(m))
		var x0: float = clampf(a.call(y), -1.25, N + 1.25)
		var x1: float = clampf(b.call(y), x0, N + 1.25)
		var from := _v.size()
		for x in [x0, x1]:
			_v.append(at(x, y))
			_u.append(Vector2((x + 1.25) * PX / t.get_width(), (y + h) / (2 * h)))
			_k.append(col)
		if i > 0: _i.append_array([from - 2, from - 1, from, from - 1, from + 1, from])
	flush("%s-%d" % [n, N])


## Plain colour between two edges over a stretch, in columns: col(x).
func band(x0: float, x1: float, up: Callable, down: Callable, col: Callable) -> void:
	if x1 <= x0 + .02: return
	var m := maxi(2, ceili((x1 - x0) / .1))
	for i in m + 1:
		var x := lerpf(x0, x1, i / float(m))
		var from := _v.size()
		_v.append(at(x, up.call(x)))
		_v.append(at(x, down.call(x)))
		for q in 2:
			_u.append(Vector2.ONE * .5)
			_k.append(col.call(x))
		if i > 0: _i.append_array([from - 2, from - 1, from, from - 1, from + 1, from])
	flush()


## A ribbon through points in squares, its half width from w(0..1), with rounded ends if they are thick.
func ribbon(P: PackedVector2Array, w: Callable, col: Color) -> void:
	var m := P.size()
	if m < 2: return
	for i in m:
		var d := (P[mini(i + 1, m - 1)] - P[maxi(i - 1, 0)]).normalized().orthogonal()
		var k: float = w.call(i / float(m - 1))
		var from := _v.size()
		for q in [-1.0, 1.0]:
			var p: Vector2 = P[i] + d * k * q
			_v.append(at(p.x, p.y))
			_u.append(Vector2.ONE * .5)
			_k.append(col)
		if i > 0: _i.append_array([from - 2, from - 1, from, from - 1, from + 1, from])


func line(P: PackedVector2Array, w: float, col: Color) -> void:
	var out := PackedVector2Array()
	for p in P: out.append(at(p.x, p.y))
	if out.size() > 1: ci.draw_polyline(out, col, w, true)


func clump(p: Vector2, r: float, n: float, col: Color) -> void:
	if r < .008: return
	var out := PackedVector2Array()
	for i in 8:
		var q := p + Vector2.from_angle(i * TAU / 8) * r * (.7 + .55 * rnd(n + i * 1.7))
		out.append(at(q.x, q.y))
	ci.draw_colored_polygon(out, col)


## A part of a sheet, its middle at p.
func lay(n: String, r: Array, p: Vector2, z := Vector2.ONE, a := 0.0, col := Color.WHITE) -> void:
	if col.a <= 0 or absf(z.x) < .02: return
	var g := Vector2(r[2], r[3]) / PX * S
	ci.draw_set_transform_matrix(xf * Transform2D(a, z, 0, at(p.x, p.y)))
	ci.draw_texture_rect_region(pic(n), Rect2(-g / 2, g), Rect2(r[0], r[1], r[2], r[3]), col)
	ci.draw_set_transform_matrix(xf)


## Where something breaks the water: a ring that opens and drops thrown out.
func splash(p: Vector2, u: float, r: float, n: float, many := 7, col := FOAM) -> void:
	if u <= 0 or u >= 1: return
	var a := 1 - u * u
	var R := r * (.8 + .55 * eo(u))
	var from := rnd(n) * TAU
	var P := PackedVector2Array()
	for i in 20:
		var b := from + i * TAU / 24
		P.append(p + Vector2.from_angle(b) * R * (1 + .08 * sin(b * 3 + n) + .05 * sin(b * 5 + n * 2)))
	line(P, 2.0 * (1 - u) + .4, Color(col, a))
	for i in many:
		var d := Vector2.from_angle(i * TAU / many + rnd(n + i) * 1.3)
		var f := r * (.75 + 1.1 * eo(u) * (.45 + .8 * rnd(n * 3 + i)))
		line(PackedVector2Array([p + d * f, p + d * (f + .07 * (1 - u) * (.5 + rnd(i + n)))]), (.8 + 1.3 * rnd(n + i * 7)) * (1 - .6 * u), Color(col, a))


## The bridge's shade on the river, and the water that breaks on its upper side.
func wake(x0: float, x1: float, h: float, k: float) -> void:
	if by.site.kind != "river" or k <= 0 or x1 - x0 < .3: return
	var t := Run.time
	band(x0, x1, func(_x): return -h - .08, func(_x): return h + .15, func(x): return Color(.04, .11, .2, .34 * k * minf(seg(x, x0, x0 + .15), seg(x1 - x, 0, .15))))
	var P := PackedVector2Array()
	var x := x0
	while x <= x1:
		P.append(Vector2(x, -h - .05 - .035 * (.5 + .5 * sin(x * 7 + t * 5) * sin(x * 3.1 - t * 2.2))))
		x += .09
	line(P, 1.6, Color(FOAM, .8 * k))
	for i in int((x1 - x0) * 7):
		if rnd(i * 7) > .55: continue
		x = x0 + (i + rnd(i * 3)) / 7
		if x < x1: line(PackedVector2Array([Vector2(x, h + .05), Vector2(x + .02 * sin(t * 3 + i), h + .16 + .24 * rnd(i) * (.6 + .4 * sin(t * 4 + i)))]), .9, Color(FOAM, .45 * k))


## It goes back to the river: the water closes over it, bluer and smaller. Or into the dark, if it is a chasm.
func _sink(n: String, o: Dictionary, u: float, z := 1.0, a := 0.0, tint := Color.WHITE) -> void:
	if u <= 0 or u >= 1: return
	if by.site.kind == "chasm":
		var m := z * pow(1 - u, 1.4)
		cut(n, o, Vector2(lerpf(o.x, N / 2.0, .3 * u), o.y * (1 - .3 * u)), Vector2.ONE * m, a + 1.1 * u * (o.h - .5), Color(1 - .85 * u, 1 - .85 * u, 1 - .8 * u, 1 - seg(u, .75, 1)) * tint, .0, false)
	else: cut(n, o, Vector2(o.x, o.y + .34 * u * u + .1 * u), Vector2.ONE * z * (1 - .28 * u), a + .25 * u * signf(a + .001), Color(1 - .62 * u, 1 - .4 * u, 1 - .18 * u, 1 - ei(seg(u, .3, 1))), .0, false)


## It goes back to the lava: it reddens, softens and is swallowed under a bright rim.
func _melt(n: String, o: Dictionary, u: float, p: Vector2, a := 0.0) -> void:
	if u >= 1: return
	if u <= 0:
		cut(n, o, p, Vector2.ONE, a, Color.WHITE, .012, false)
		return
	flush("%s-%d" % [n, N])
	var z := Vector2.ONE * sqrt(1 - u)
	blot(o, p, z, a, HOT[3], .075 * lens(clampf(.15 + u * .8, 0, 1)))
	blot(o, p, z, a, HOT[1], .045 * minf(1, u * 6))
	cut(n, o, p, z, a, Color.WHITE.lerp(Color(2.4, .75, .35), seg(u, .05, .6)), -.02, false)
	flush("%s-%d" % [n, N])
	blot(o, p, z, a, Color(HOT[3], .5 * seg(u, .2, .8)), -.02)


## On the bank it breaks into crumbs that shrink where they lie.
func _crumble(n: String, o: Dictionary, u: float, a: Color, b: Color) -> void:
	if u >= 1: return
	if u < .3: cut(n, o, Vector2(o.x, o.y), Vector2.ONE * (1 - .3 * maxf(u, 0)), 0, Color(1, 1, 1, 1 - seg(u, .1, .3)))
	if u <= 0: return
	flush("%s-%d" % [n, N])
	for m in 6:
		var d : Vector2 = Vector2.from_angle(m * TAU / 6 + o.sd) * o.r * (.25 + .6 * rnd(o.sd + m)) * (1 + .25 * eo(u))
		clump(Vector2(o.x, o.y) + d, o.r * (.2 + .2 * rnd(o.sd * 3 + m)) * (1 - ei(u)) * seg(u, .05, .2), o.sd + m, a if m % 2 else b)


# ---------------------------------------------------------------- the crossings, one by one: what is on the water, the lava or in the gap

func _low_of() -> void:
	match c["as"]:
		"stone": _stone_low()
		"steel": _steel_low()
		"roots", "vines": _roots_low()
		"ice", "reinforced": _ice_low()
		"sandbar", "glassbar": _sand_low()
		"obsidian": _obsidian_low()
		"slabs": _slabs_low()
		"settled": _settled_low()
		"icecrust": _crust_low()
		"glass": _glass_low()
		"cooled": _cooled_low()
		"scar": _scar_low()
		"updraft": CrossingFX.updraft(self, false)


func _top_of() -> void:
	match c["as"]:
		"stone": _stone()
		"steel": _steel()
		"roots", "vines": _roots()
		"ice", "reinforced": _ice()
		"sandbar": _sandbar()
		"glassbar", "glass": _glass()
		"obsidian": _obsidian()
		"slabs": _slabs()
		"settled": _settled()
		"icecrust": _crust()
		"scar": _scar()
		"updraft": CrossingFX.updraft(self, true)


## The steam, the smoke and the fire of each.
func _air_of() -> void:
	match c["as"]:
		"obsidian": if e < 0 and s < 4: _hiss(s, 1.7)
		"settled", "icecrust":
			if s < 4: _ice_steam()
			if c.has("trod"):
				var L := _floes()
				for i in c.trod:
					var u: float = (c.trod[i] - Crossing.cracks(i)) / .9
					if u > 0 and u < 1: puff(world(L[i].x + .05 * u, L[i].y - .2 * u), .15 + .25 * u, (1 - u) * .7, Color("#fff4ee"))
		"cooled": if e < 0 and s < 4: _hiss(s, 2.0, 1.9)
		"glass", "glassbar": _glass_air()
		"scar":
			if e < 0 and s < 3.4:
				for i in 16:
					var u := (s - 1.75 - .25 * rnd(i)) / 1.1
					var y := -1.2 + 2.4 * rnd(i * 3)
					if u > 0 and u < 1: puff(world(_seam(y) + (rnd(i * 7) - .5) * 1.3 * eo(u), y), .14 + .24 * u, (1 - u) * .85, Color("#c4ac82"))
		"roots", "vines": if c.get("burnt", false): _burn_air()


## Steam where cold meets the lava, along with the front.
func _hiss(t: float, secs: float, wide := 1.0) -> void:
	for i in 26:
		var x := N * (i + .5) / 26
		var u := (t - .05 - x / N * secs - .1 * rnd(i)) / 1.15
		if u <= 0 or u >= 1: continue
		var y := (rnd(i * 3) - .5) * 2 * wide
		puff(world(x + .1 * u, y - .12 * u), .17 + .3 * u, (1 - u) * .85, Color("#fff4ee"))


# ---- stone

const WET := Color(.70, .70, .73)

func _stone_low() -> void:
	if e >= 0:
		wake(.1, N - .1, .95, 1 - seg(e, .05, .5))
		for o in pieces("stone"):
			if not dry(o.x): _sink("stone", o, (_stone_off(o) - .16) / .5, .9, (o.h2 - .5) * .5)
		flush("stone-%d" % N)
		for o in pieces("stone"):
			if not dry(o.x) and rnd(o.sd * 3 + o.x) < .6: splash(Vector2(o.x, o.y + .03), (_stone_off(o) - .13) / .45, o.r * .8, o.sd, 4)
		return
	wake(.1, minf(N - .1, maxf(0, (s - .25) / 1.76 * N)), .95, seg(s, .2, .9))
	if s > 3: return
	for o in pieces("stone"):
		var t := _stone_at(o)
		var u := t / .42
		if u > 0 and u < .45: cut("stone", o, Vector2(o.x, o.y), Vector2.ONE * (.55 + .35 * u / .45), 0, Color(.35, .5, .68, .6 * u / .45))
	flush("stone-%d" % N)
	for o in pieces("stone"): splash(Vector2(o.x, o.y), seg(_stone_at(o), .16, .62), o.r * 1.02, o.sd)


func _stone_at(o: Dictionary) -> float: return s - (o.x / N * .8 + o.h2 * .1) * 2.2
func _stone_off(o: Dictionary) -> float: return e - .72 * mid(o.x) - .2 * o.h2

func _stone() -> void:
	if e >= 0:
		_ends("stone", 1 - eio(seg(e, .8, 1.5)))
		for o in pieces("stone"):
			var t := _stone_off(o)
			if dry(o.x):
				_crumble("stone", o, t / .5, Color("#7d6440"), Color("#94794f"))
				continue
			if t >= .16: continue
			var u := clampf(t / .16, 0, 1)
			cut("stone", o, Vector2(o.x + .02 * sin(u * 9 + o.sd) * u, o.y + .03 * u), Vector2.ONE * (1 - .1 * u), (o.h2 - .5) * .5 * u, Color.WHITE.lerp(WET, u))
		flush("stone-%d" % N)
		return
	if s > 3.4:
		whole("stone")
		return
	_ends("stone", seg(s, 0, .44), seg(s, 1.76, 2.16))
	for o in pieces("stone"):
		var t := _stone_at(o)
		var u := t / .42
		if u <= .45: continue
		var w := seg(u, .45, 1)
		cut("stone", o, Vector2(o.x, o.y), Vector2.ONE * (.9 + .1 * w + .12 * lens(w)), 0, WET.lerp(Color.WHITE, seg(t, .55, 1.35)))
	flush("stone-%d" % N)


## What lies on the ground beyond both ends: torn earth, frost, the feet of a walkway.
func _ends(n: String, a: float, b := -1.0) -> void:
	whole(n, a, -1.25, 0)
	whole(n, a if b < 0 else b, N, N + 1.25)


# ---- steel

const PLATE := [[0, 0, 115, 286], [115, 0, 115, 286], [230, 0, 115, 286], [345, 0, 115, 286]]
const FOOT := [460, 0, 171, 312]
const CIRCLE := [631, 0, 491, 491]

func _plate_off(i: int) -> float: return e - .1 - .68 * mid((i + .5) / 2) - .06 * rnd(i * 7.3)
## A plate that slips: one lip goes under, so it is seen narrower, and it slides after it. [where, turned, how narrow]
func _plate_pose(i: int) -> Array:
	var x := (i + .5) / 2
	var u := eio(clampf(_plate_off(i) / .3, 0, 1))
	var h := rnd(i * 7.3)
	return [Vector2(x + (1 if x < N / 2.0 else -1) * (.78 if x < .8 or x > N - .8 else .12) * u, .05 * u * (h - .3)), (h - .5) * .34 * u, 1 - .5 * u * u]


func _steel_low() -> void:
	if by.site.kind == "chasm":
		if e < 0 and s > 2: whole("steel-low", seg(s, 2, 2.4))
	if e >= 0:
		wake(.05, N - .05, 1.0, 1 - seg(e, .05, .45))
		for i in N * 2:
			var v := (_plate_off(i) - .24) / .5
			if v <= 0 or v >= 1: continue
			var p := _plate_pose(i)
			var dark : bool = by.site.kind == "chasm"
			var z: float = pow(1 - v, 1.4) if dark else 1 - .28 * v
			lay("plates", PLATE[i % 4], Vector2(lerpf(p[0].x, N / 2.0, .3 * v), p[0].y) if dark else p[0] + Vector2(0, .1 * v + .34 * v * v), Vector2(p[2], 1) * z, p[1] * (1 + 3 * v), Color(1 - .85 * v, 1 - .85 * v, 1 - .8 * v, 1 - seg(v, .75, 1)) if dark else Color(1 - .7 * v, 1 - .45 * v, 1 - .2 * v, 1 - ei(seg(v, .3, 1))))
		if by.site.kind == "river":
			for i in N * 2:
				var u := (_plate_off(i) - .2) / .45
				if u > 0 and u < 1 and i % 2: splash(_plate_pose(i)[0] + Vector2(0, .5 * (1 if i % 4 == 1 else -1)), u, .32, i * 5 + 1, 5)
		return
	# the circle opens on the water first
	var a := .95 * seg(s, 0, .35) * (1 - seg(s, 1.75, 2.5))
	lay("plates", CIRCLE, Vector2(N / 2.0, 0), Vector2.ONE * (.7 + .3 * eo(seg(s, 0, .35))), s * .6, Color(1, 1, 1, a))
	wake(.05, minf(N - .05, maxf(0, (minf(s / 1.8, 1) * (N * 2 + 2.2) - 1) / 2)), 1.0, seg(s, .2, .8))


func _steel() -> void:
	if e >= 0:
		var back := 1 - eio(seg(e, .8, 1.4))
		var u := eio(seg(e, .7, 1.14))
		for side in 2:
			lay("plates", FOOT, Vector2(N - .85 * u + .2 if side else .85 * u - .2, 0), Vector2(1 if side else -1, 1) * (1 - .35 * u), .12 * u, Color(1, 1, 1, back))
		for i in range(N * 2 - 1, -1, -1):
			var t := _plate_off(i)
			if t >= .24: continue
			var p := _plate_pose(i)
			lay("plates", PLATE[i % 4], p[0], Vector2(p[2], 1), p[1])
			# the gold wakes up as it lets go
			if t > 0: line(PackedVector2Array([p[0] + Vector2(.2 * p[2], -.88), p[0] + Vector2(.2 * p[2], .88)]), 2.2, Color(GOLD, .8 * lens(t / .24)))
		lay("plates", CIRCLE, Vector2(N / 2.0 + .25, 0), Vector2.ONE * (.12 + .5 * eo(seg(e, 0, .35))), e, Color(1, 1, 1, .95 * (1 - seg(e, .08, .42))))
		return
	if s > 2.5:
		whole("steel")
		return
	var k := s / 1.8
	for side in 2:
		var g := eo(seg(k, .8, 1) if side else seg(k, 0, .2))
		if g > 0: lay("plates", FOOT, Vector2(N + .2 if side else -.2, 0), Vector2(g if side else -g, .7 + .3 * g))
	var f := k * (N * 2 + 2.2)
	for i in range(N * 2 - 1, -1, -1):
		var u := (f - i) / 2.2
		if u <= 0: continue
		var x := (i + .5) / 2
		if u < 1:
			# liquid iron: a bead that runs to both sides and settles flat
			var h := eo(minf(1, u * 1.7)) * .92
			var w := eio(clampf(u * 1.3 - .12, 0, 1))
			var P := PackedVector2Array()
			for j in 15: P.append(Vector2(x - .22 * (1 - w), lerpf(-h, h, j / 14.0)))
			for q in [[INK, 1.0, .03], [Color("#6a7c90"), 1.0, 0.0], [Color("#bccad7"), .74, 0.0], [Color.WHITE, .3, 0.0]]:
				ribbon(P, func(v): return (.055 + .2 * w) * q[1] * pow(maxf(0, 1 - pow(absf(v * 2 - 1), 6 + 20 * w)), .5) + q[2] + .008 * (1 - w) * sin(v * 18 + Run.time * 9), q[0])
			flush()
			if u > .55: lay("plates", PLATE[i % 4], Vector2(x, 0), Vector2.ONE, 0, Color(1, 1, 1, seg(u, .55, 1)))
		else: lay("plates", PLATE[i % 4], Vector2(x, 0))
		var hot := .85 * (1 - seg(u, 1, 2.1)) * seg(u, .8, 1)
		if hot > 0: line(PackedVector2Array([Vector2(x + .23, -.9), Vector2(x + .23, .9)]), 2.6, Color(1, .965, .85, hot))
	whole("steel", seg(s, 2.0, 2.5))


# ---- roots and vines

func _root_y(i: int, x: float) -> float: return .8 * cos(TAU * (x + i) / 6) + .05 * no(x * 1.3 + i * 9)
func _root_z(i: int, x: float) -> float:
	var a := TAU * (x + i) / 6
	return sin(2 * a) + .3 * sin(a)


## A strand's own pace: about the same time for all, but each surges, lags and overtakes.
static func _pace(p: float, i: int) -> float:
	var l: float = .2 * [0, .75, .4, 1, .55][i % 5]
	var q := clampf((p - l * .5) / (1 - l), 0, 1)
	var f := TAU * (1.5 + .5 * (i % 3))
	return clampf(q + sin(q * f + i * 2.1) * .62 / f * sin(PI * q), 0, 1)


## The six strands from each bank, grown to k (0..1), or cut back to what end(i, side) leaves of them.
func _strands(k: float, tones: Array, end := Callable()) -> void:
	var all := []
	for side in 2:
		for i in 6:
			var m := N / 2.0 + (rnd(i * 3 + side) - .5) * 1.1 + (-.5 if side else .5)
			var q := _pace(minf(1, k * 1.04), i)
			var tip := lerpf(N + .5, m - .05, q) if side else lerpf(-.5, m + .05, q)
			if end.is_valid(): tip = N - end.call(i, side) if side else end.call(i, side)
			var x := N + .62 if side else -.62
			var d := -1 if side else 1
			var P := []
			while (tip - x) * d >= 0:
				var sp := seg(x, N - .1, N + .62) if side else seg(-x, -.1, .62)
				var back := (tip - x) * d
				P.append([Vector2(x, _root_y(i, x) * (1 + .4 * sp)), .165 * pow(1 - sp * .98, .7) * minf(1, pow(back / .95, .6)) * (1 + .12 * no(x * 4 + i * 5)), _root_z(i, x), back])
				x += d / 16.0
			if P.size() > 3: all.append([P, tones[(i + side * 6) % 3]])
	# each one whole, and then again the stretches that go over the others
	for q in all: _strand(q[0], q[1], 0, q[0].size())
	for q in all:
		var from := -1
		for j in q[0].size() + 1:
			var over: bool = j < q[0].size() and q[0][j][2] > .35
			if over and from < 0: from = j
			elif not over and from >= 0:
				if j - from > 3: _strand(q[0], q[1], maxi(0, from - 1), mini(q[0].size(), j + 1))
				from = -1


func _strand(P: Array, tone: Array, a: int, b: int) -> void:
	for q in [[INK, 1.0, 0.0, .024], [tone[2], 1.0, 0.0, 0.0], [tone[1], .74, .1, 0.0], [tone[0], .24, .34, 0.0]]:
		var L := PackedVector2Array()
		for i in range(a, b): L.append(P[i][0] - Vector2(0, P[i][1] * q[2]))
		var last := b - a - 1
		ribbon(L, func(v):
			var w: float = P[a + roundi(v * last)][1]
			return w * q[1] + minf(q[3], w), q[0])
	flush()


func _tones() -> Array: return VINE if c["as"] == "vines" else ROOT

func _roots_low() -> void:
	var burnt: bool = c.get("burnt", false)
	if by.site.kind == "chasm":
		if e < 0 and s > 1.8: whole("vines-low", seg(s, 1.8, 2.3))
	elif not burnt or e < 2: wake(.1, N - .1, .84, .55 * ((1 - seg(e, 1, 2) if burnt else 1 - seg(e, .1, .7)) if e >= 0 else seg(s, 1.2, 2.2)))
	if e < 0: return
	if burnt:
		# what has fallen goes with the river, black, or into the dark
		for o in _burning():
			_sink("roots-char" if by.site.kind == "river" else "vines", o, o.f / 1.1, 1, (o.h - .5) * 1.4, Color.WHITE if by.site.kind == "river" else Color(.24, .17, .17))
		flush(("roots-char-%d" if by.site.kind == "river" else "vines-%d") % N)
		if by.site.kind == "river":
			for o in _burning(): splash(Vector2(o.x, o.y + .1), o.f / .35, .16, o.sd, 5)
		return
	if by.site.kind == "river":
		# the leaves they shake off stay on the river and go with it; drops where the braid lets go
		for i in 14:
			var x: float = N * (i + .2 + .6 * rnd(i * 3)) / 14
			var u: float = (e - .1 - .35 * mid(x)) / (.8 + .45 * rnd(i * 11))
			if u > 0 and u < 1: lay("river", [1293 + 48 * (i % 5), 0, 48, 40], Vector2(x + .1 * sin(u * 6 + i), -.75 + 1.5 * rnd(i * 7) + .25 * u + 1.5 * u * u), Vector2.ONE * .8, i * 2.1 + u * 2.4, Color(1, 1, 1, 1 - seg(u, .5, 1)))
			x = N / 2.0 + (1 if i % 2 else -1) * N / 2.0 * (i + .5) / 14
			splash(Vector2(x, -.6 + 1.2 * rnd(i * 5)), (e - .12 - .95 * mid(x)) / .4, .16, i * 3, 4)
	else:
		for q in _lengths():
			var u: float = q[0]
			var z := pow(1 - seg(u, .1, 1), 1.35)
			var P := PackedVector2Array()
			var o := Vector2(lerpf(q[3], N / 2.0, .28 * u), _root_y(q[1], q[3]) * (1 - .25 * u))
			for j in 9:
				var x: float = q[3] - q[4] / 2 + q[4] * j / 8
				P.append(o + (Vector2(x - q[3], _root_y(q[1], x) - _root_y(q[1], q[3])) * z).rotated((q[5] - .5) * 2.8 * u))
			var a := 1 - seg(u, .75, 1)
			for w in [[INK, .175], [DRY[2], .15], [DRY[1], .11], [DRY[0], .04]]: ribbon(P, func(_v): return w[1] * z, Color(w[0].lerp(Color("#0c0b0c"), .8 * u), a))
		flush()


## How much of a stem is left from its bank, once cut in the middle.
func _left(i: int, side: int) -> float: return N / 2.0 + .3 - (N / 2.0 + 1.1) * clampf((e - .02) / 1.35, 0, 1) + .34 * (rnd(i * 3.7 + side * 11) - .5)

## The lengths that fall from them: [how far down, stem, side, x, long, h].
func _lengths() -> Array:
	var out := []
	for i in 6:
		for side in 2:
			for j in ceili(N / 1.1) + 1:
				var x := N / 2.0 - .55 * (j + .5) + .34 * (rnd(i * 3.7 + side * 11) - .5)
				if x < .25: continue
				var u := (e - .02 - 1.35 * (N / 2.0 + .1 - x) / (N / 2.0 + 1.1)) / .62
				var h := rnd(i * 5 + j * 3 + side * 17)
				if u > 0 and u < 1: out.append([u, i, side, N - x if side else x, .55 * (.8 + .35 * h), h])
	return out


## Fire on them: every piece of the braid with how long it has burnt (b) and how long ago it fell (f).
func _burning() -> Array:
	return pieces("ice", true).map(func(o):
		var q: Dictionary = o.duplicate()
		q.b = e - .06 - clampf(o.x / N, -.08, 1.08) * 1.1 - .12 * o.h
		q.f = -9.0 if o.x < .1 or o.x > N - .1 else q.b - .8 - .5 * o.h
		return q)


func _roots() -> void:
	var name_: String = c["as"]
	if c.get("burnt", false) and e >= 0:
		var L := _burning()
		_ends(name_, 1 - seg(e, 2.2, 2.6))
		var dead := name_ + "-stumps"
		whole(dead, seg(e, .5, .9) * (1 - seg(e, 3.0, 3.6)), -1.25, N / 2.0)
		whole(dead, seg(e, 1.6, 2.0) * (1 - seg(e, 3.0, 3.6)), N / 2.0)
		for o in L: if o.f <= 0 and o.b < .6: cut(name_, o, Vector2(o.x, o.y))
		flush("%s-%d" % [name_, N])
		for o in L:
			if o.f > 0 or o.b <= .05: continue
			var a := seg(o.b, .05, .55) * ((1 - seg(e, 2.2, 2.8)) if o.f < -5 else 1.0)
			if name_ == "roots": cut("roots-char", o, Vector2(o.x, o.y), Vector2.ONE, 0, Color(1, 1, 1, a))
			else: cut("vines", o, Vector2(o.x, o.y), Vector2.ONE, 0, Color(.24, .17, .17, a))
		flush("roots-char-%d" % N if name_ == "roots" else "vines-%d" % N)
		# embers in the bark
		for o in L:
			if o.b < .3 or o.f > 0 or o.f < -5: continue
			for m in 3:
				var i := (m * 2 + int(o.h * 6)) % 6
				var x: float = o.x + .2 * (rnd(o.h * 9 + m) - .5)
				var y := _root_y(i, x)
				if absf(y - o.y) < .35: line(PackedVector2Array([Vector2(x, y), Vector2(x + .1, _root_y(i, x + .1))]), 1.4, Color(Color("#ff8a2a") if m % 2 else Color("#ffcf6a"), maxf(0, .4 + .6 * sin(Run.time * 6 + m * 2 + o.h * 20))))
		return
	if e >= 0:
		if name_ == "vines":
			_ends("vines", 1 - eio(seg(e, 1.0, 1.45)))
			var w := minf(1, e / .45)
			var T := VINE.map(func(q): return [q[0].lerp(DRY[0], w), q[1].lerp(DRY[1], w), q[2].lerp(DRY[2], w)])
			if e < 1.42: _strands(1, T, _left)
		else:
			var k := 1 - eio(seg(e, .05, 1.25))
			_ends("roots", 1 - eio(seg(e, .9, 1.45)))
			if k > 0: _strands(k, ROOT)
			whole("roots", 1 - seg(e, 0, .12), 0, N)
		return
	var form: float = CrossData.LOOKS[name_].form
	if s > form + .3:
		whole(name_)
		return
	_ends(name_, seg(s, 0, .3) if s < .4 else 1.0)
	_strands(minf(1, s / form), _tones())
	whole(name_, seg(s, form, form + .3))


func _burn_air() -> void:
	if e < 0: return
	for o in _burning():
		var r: float = seg(o.b, 0, .3) * ((1 - seg(o.b, .8, 1.5)) if o.f < -5 else 1 - seg(o.f, -.3, 0.0))
		if o.h > .3: fire(world(o.x, o.y * .86), (.22 + .12 * o.h) * r, o.h * 30)
		if o.h < .5: continue
		var u: float = (o.b - .2) / 1.9
		if u > 0 and u < 1: puff(world(o.x, o.y) + Vector2(16, -16) * u, .16 + .36 * u, minf(1, (1 - u) * 1.4) * .8, Color("#70675f"))
		var w: float = (o.f - .05) / .8
		if by.site.kind == "river" and w > 0 and w < 1: puff(world(o.x, o.y + .3 * w), .13 + .26 * w, 1 - .7 * w)


# ---- ice

const FROST := Color("#e6f6ff")
const DEEP_ICE := Color("#1c4468")

func _floe(o: Dictionary) -> float: return clampf((s - (clampf(o.x / N, 0, 1) * .8 + .08 * o.h) * 1.6) / .34, 0, 1)
## The floes of the banks: only those that are not too far out, so its ends are uneven.
func _floes() -> Array: return pieces("ice", true).filter(func(o): return o.x >= -.35 and o.x <= N + .35)
## How a floe of ice goes with the river: 0 it is still where it was, 1 lost.
func _adrift(o: Dictionary) -> float:
	var u := e / float(CrossData.LOOKS[c["as"]].get("undo", CrossData.UNDO))
	return clampf(u * 1.65 - .65 * (.25 * o.h if dry(o.x) else .5 - .38 * o.y + .22 * no(o.x * .9 + 4)), 0, 1)


func _ice_low() -> void:
	var river : bool = by.site.kind == "river"
	var kind := "icerock" if c["as"] == "reinforced" else "ice"
	if e >= 0:
		if not river:
			for o in _floes(): if not dry(o.x): _sink(kind, o, (e - .2 - .75 * mid(o.x) - .15 * o.h) / .55, .97, (o.h - .5) * .5)
		else:
			for o in _floes():
				if dry(o.x): continue
				var d := _adrift(o)
				if d >= 1: continue
				var p := Vector2(o.x + .05 * sin(Run.time * 1.7 + o.h * 9) * (1 + 3 * d), o.y + d * d * 1.9 + d * .7)
				var z : Vector2 = Vector2.ONE * (1 - .16 * (.5 + .8 * o.h)) * (1 - .7 * d)
				var a: float = (o.h - .5) * (.2 + d * 1.3)
				rim(o, p, z, a, 2.4, Color(DEEP_ICE, 1 - ei(d)))
				cut(kind, o, p, z, a, Color(1, 1, 1, 1 - ei(d)), 0, false)
		flush("%s-%d" % [kind, N])
		return
	if not river:
		whole("ice-low", seg(s, 1.4, 1.8) if s < 2 else 1.0)
		return
	var front := minf(1, s / 1.52) * N
	wake(.1, minf(N - .1, front), .98, seg(s, .1, .5) * (1 - fray))
	# the skin of frost that runs ahead of it
	if front < N:
		for i in 11:
			var y := -.9 + 1.8 * i / 10.0 + .1 * (rnd(i * 5) - .5)
			var d := Vector2.from_angle((rnd(i) - .5) * .9) * (.3 + .5 * rnd(i * 3 + int(front * 1.5)))
			var from := Vector2(front - .12, y)
			line(PackedVector2Array([from, from + d]), 1.1, Color(FROST, .7))
			# each with its barbs, as frost grows on a pane
			for b in 3:
				var o := from + d * (.35 + .22 * b)
				for q in [-1, 1]: line(PackedVector2Array([o, o + d.rotated(q * 1.05) * (.34 - .08 * b)]), .8, Color(FROST, .6))


func _ice() -> void:
	var rocky: bool = c["as"] == "reinforced"
	var kind := "icerock" if rocky else "ice"
	if e >= 0:
		_ends(kind, 1 - seg(e, .1, .8))
		if by.site.kind == "chasm":
			for o in _floes():
				var t: float = e - .2 - .75 * mid(o.x) - .15 * o.h
				if dry(o.x): _crumble(kind, o, t / .45, FROST, Color("#c3e6fa"))
				elif t <= 0: cut(kind, o, Vector2(o.x, o.y), Vector2.ONE * .97)
		else:
			for o in _floes(): if dry(o.x): _crumble(kind, o, (e - .2 - .4 * o.h) / .5, FROST, Color("#c3e6fa"))
		flush("%s-%d" % [kind, N])
		return
	if rocky:
		if s > 2.2:
			whole("icerock")
			return
		whole("ice")
		# rocks come up through the ice and it closes round them
		for i in N * 4:
			var o := _rock(i)
			var u : float = (s - (o.x / N * .8 + .12 * rnd(i)) * 1.4) / .42
			if u <= 0: continue
			for m in 5:
				var d := Vector2.from_angle(m * TAU / 5 + i * 1.7) * .25 * (1.35 + .7 * rnd(m + i)) * minf(1, u * 2.5)
				line(PackedVector2Array([Vector2(o.x, o.y), Vector2(o.x, o.y) + d.rotated(.18) * .7, Vector2(o.x, o.y) + d]), .9, Color("#5a9cd0"))
			var w := minf(1, u)
			cut("icerock", o, Vector2(o.x, o.y), Vector2.ONE * (.25 + .75 * eo(w) + .14 * lens(w)), 0, Color.WHITE, 0, false)
		flush("icerock-%d" % N)
		whole("icerock", seg(s, 1.7, 2.2))
		return
	if s > 2.4 and fray <= 0:
		whole("ice")
		return
	_ends("ice", seg(s, 0, .35), seg(s, 1.28, 1.6))
	# about to go, it cracks open and rounds off
	var thaw := fray if by.site.kind == "river" else fray * .5
	if thaw > 0:
		for o in _floes(): blot(o, Vector2(o.x, o.y), Vector2.ONE * (1 - .16 * thaw * (.5 + .8 * o.h)), (o.h - .5) * thaw * .2, Color(DEEP_ICE, minf(1, thaw * 6)), .024)
	for o in _floes():
		var u := _floe(o)
		if u <= 0: continue
		var w := eo(u)
		var z: float = 1 - .16 * thaw * (.5 + .8 * o.h)
		cut("ice", o, Vector2(o.x - o.r * (1 - w) + .05 * sin(Run.time * 1.7 + o.h * 9) * thaw, o.y + .04 * sin(Run.time * 2 + o.h * 20) * thaw), Vector2(w, .55 + .45 * w) * z, (o.h - .5) * thaw * .2, Color.WHITE, .012 * (1 - thaw))
	flush("ice-%d" % N)
	if thaw <= 0: whole("ice", seg(s, 2, 2.4))


## Where each rock comes up in the ice, as a round piece of the picture.
func _rock(i: int) -> Dictionary:
	var key := "rock%d" % i
	if not _made.has(key):
		var q := i % 4
		var P := PackedVector2Array()
		for j in 10: P.append(Vector2.from_angle(j * TAU / 10) * .29)
		_made[key] = {"x": i / 4 + (.72 if q % 2 else .24) + .16 * (rnd(i * 3) - .5), "y": -.69 + .46 * q + .12 * (rnd(i * 7) - .5), "P": P, "r": .27, "sd": float(i), "h": rnd(i)}
	return _made[key]


# ---- sand, and the glass it can become

static func _up(x: float) -> float: return -(.88 + .17 * no(x * 1.25 + 3) + .05 * no(x * 3.7))
static func _down(x: float) -> float: return 1.08 + .3 * no(x * 1.05 + 41) + .08 * no(x * 3.1 + 9)
## How far the sand has got, a layer that lags behind by so much.
func _reach(lag: float) -> float: return minf(N + .42, -.4 + (N + .82) * seg(s, lag, 1.8 - .5 + lag))
## It opens out at its front in a round tongue.
static func _tongue(x: float, f: float) -> float: return sqrt(1 - pow(1 - seg(f - x, 0, .8), 2))
static func _white(_x: float) -> Color: return Color.WHITE

func _sand_low() -> void:
	if c["as"] == "glassbar":
		wake(.2, N - .2, 1.0, .8 if e < 0 else 0.0)
		return
	var gone := seg(e, 0, 1.2) if e >= 0 else 0.0
	for q in [[0.0, 1.32, Color("#8fbab0"), .4], [.14, 1.14, Color("#b9ab78"), .55]]:
		var f := _reach(q[0])
		var k: float = q[1]
		band(-.4, f, func(x): return _up(x) * k * _tongue(x, f), func(x): return _down(x) * k * _tongue(x, f), func(x): return Color(q[2], q[3] * (1 - gone) * seg(f - x, 0, .3)))
	# sand carried off downstream, always a little, much more at the end
	var much := .2 + .4 * fray + .4 * gone
	for i in 26:
		if rnd(i * 5) > much * 1.6: continue
		var x := N * (.08 + .84 * rnd(i * 3.3))
		if x > _reach(.3): continue
		var v := fposmod(Run.time * (.5 + .4 * rnd(i)) + rnd(i * 7), 1)
		var y := _down(x) - .1 - fray * .3 - gone * .6 + v * 1.2
		var P := PackedVector2Array()
		for j in 8: P.append(Vector2(x + .07 * sin(v * 5 + i + j * .4), y + (.5 + .7 * rnd(i)) * j / 7))
		for w in [1.0, .6]: ribbon(P, func(p): return (.1 + .13 * rnd(i * 9)) * w * pow(lens(.1 + .85 * p), .7), Color(Color("#e6ca8f"), .22 * lens(v) * (1 - seg(e, 1.4, 2.0) if e >= 0 else 1.0)))
	flush()
	if e >= 0:
		# only islands left, and then nothing
		for i in 3: whole("sand-w%d" % (i + 2), clampf(minf(seg(e, i * .55, i * .55 + .3), 1 - seg(e, .6 + i * .55, .95 + i * .55)), 0, 1), bank(), N - bank())
		return
	for q in [-1, 1]:
		var P := PackedVector2Array()
		var x := .4
		while x < minf(_reach(.4), N - .4):
			P.append(Vector2(x, (_up(x) - .07 if q < 0 else _down(x) + .07 - .4 * fray * pow(.5 + .5 * no(x * 1.45 + 17), 2)) + q * .03 * sin(Run.time * 2.6 + x * 2.4)))
			x += .1
		line(P, 1.0, Color(FOAM, .7))


func _sandbar() -> void:
	if e >= 0:
		whole("sand-w1", 1 - seg(e, 0, .45))
		return
	var f := _reach(.4)
	if s > 2.6 and fray <= 0:
		whole("sand")
		return
	columns("sand", -.46, minf(f, N + .46), func(x): return 1.0 if s > 2.4 else _tongue(x, f + .04), func(x): return Color(Color(.8, .76, .68).lerp(Color.WHITE, seg(s - 1.8 * x / N, .5, 1.2)), 1 - seg(fray, .6, .85)))
	whole("sand-w1", seg(fray, .3, .6))


func _glass_front() -> float: return -.3 + (N + .76) * minf(1, (s if c["as"] == "glassbar" else (s - .45) / 1.55 * 1.4) / 1.4)

func _glass_low() -> void:
	if e >= 0:
		_glass_off(false)
		return
	if s > 3: return
	# grains thrown ahead of it, that catch fire as they land
	for i in 90:
		var x := N * rnd(i * 3.3)
		var u := (s - x / N * 1.35 - .3 * rnd(i)) / .5
		if u > 0 and u < 1.6: clump(Vector2(x, (rnd(i * 7) - .5) * 2.1), (.045 + .06 * rnd(i)) * minf(1, u * 3) * (1 - seg(u, 1, 1.6)), i, Color("#e6ca8f") if u < .5 else Color("#f4e2b4") if u < .9 else HOT[0])


func _glass() -> void:
	if e >= 0:
		_glass_off(true)
		return
	var f := _glass_front()
	var done := 1.4 if c["as"] == "glassbar" else 2.0
	if s < done + 1.3:
		# the sand it is made of, that the fire eats from your end
		if s < done + .1:
			var g := N + .46 if c["as"] == "glassbar" else minf(N + .46, -.3 + (N + .8) * minf(1, s / 1.35))
			columns("sand", maxf(-.46, f), g, func(x): return 1.0 if c["as"] == "glassbar" else _tongue(x, g + .03), func(x): return Color.WHITE.lerp(Color(1.25, .8, .5), seg(s - x / N * 1.3, .2, .8) if c["as"] == "glass" else 0.0))
		columns("glass", -.46, minf(f, N + .46), func(x): return 1.0 if s > done else _tongue(x, f + .2), _white)
		# still hot behind the front
		var cold := seg(s, done, done + 1.25)
		band(maxf(-.4, f - 2.7), minf(f, N + .4), func(x): return (_up(x) + .06) * minf(1, _tongue(x, minf(f, N + .42) + .02)) * pow(seg(x, -.44, .06), .5), func(x): return (_down(x) - .06) * minf(1, _tongue(x, minf(f, N + .42) + .02)) * pow(seg(x, -.44, .06), .5), func(x):
			var u := seg(x, f - 2.7, f)
			return Color(Color("#c1440e").lerp(HOT[2], seg(u, .3, .6)).lerp(HOT[1], seg(u, .6, .84)).lerp(HOT[0], seg(u, .84, 1)), (seg(u, 0, .4) * .92) * (1 - cold)))
		return
	whole("glass")


func _glass_air() -> void:
	if e >= 0 or s > 3.2: return
	var f := _glass_front()
	var out := seg(s, 1.4, 1.75) if c["as"] == "glassbar" else 1.0
	for i in 10: if out < 1: fire(world(f - .02 + .1 * sin(i * 3 + Run.time * 4), -.92 + 1.95 * i / 9.0), (.24 + .08 * rnd(i)) * (1 - out), i)
	for side in [-1, 1]:
		for i in 8:
			var x := N * (i + .5) / 8
			var u := (s - .1 - x / N * 1.4) / 1.1
			if u > 0 and u < 1: puff(world(x + .1 * u, side * (1.05 + .35 * u)), .16 + .28 * u, 1 - u * .75, Color("#fff8f2"))


## It cracks from the middle and goes piece by piece: down the river, or red and swallowed; on the banks, in splinters.
func _glass_off(above: bool) -> void:
	var lava : bool = by.site.kind == "lava"
	for o in pieces("ice", true):
		var t: float = e - .28 - (.62 if lava else .5) * mid(o.x) - .14 * o.h
		if dry(o.x):
			if above: _crumble("glass", o, (t + .1) / .45, Color("#a9d6cf"), Color("#eafffb"))
		elif t <= 0:
			if above: cut("glass", o, Vector2(o.x, o.y))
		elif not above:
			if lava: _melt("glass", o, t / .5, Vector2(o.x, o.y), (o.h - .5) * .5 * minf(1, t * 2))
			elif t < .6:
				var v := t / .6
				cut("glass", o, Vector2(o.x + (o.h - .5) * .14 * v, o.y + .06 * v + .42 * v * v), Vector2.ONE * (1 - .36 * v), (o.h - .5) * 1.1 * v, Color(1 - .5 * v, 1 - .3 * v, 1 - .1 * v, 1 - ei(seg(v, .35, 1))), .0, false)
	flush("glass-%d" % N)
	if above:
		for o in pieces("ice", true):
			var k := seg(e, .26 * mid(o.x) + .02, .26 * mid(o.x) + .16)
			if k > 0 and e - .28 - (.62 if lava else .5) * mid(o.x) - .14 * o.h <= 0 and not dry(o.x): rim(o, Vector2(o.x, o.y), Vector2.ONE, 0, 1.3, Color(.95, 1, .98, .9 * k), 0)
	elif not lava:
		for o in pieces("ice"): if o.h > .5 and not dry(o.x): splash(Vector2(o.x, o.y), (e - .42 - .5 * mid(o.x) - .14 * o.h) / .36, o.r * .7, o.sd, 3)


# ---- obsidian

func _flake(o: Dictionary) -> float: return s - (clampf((o.x + .3) / (N + .6), 0, 1) * .8 + .09 * o.h) * 2
func _flake_off(o: Dictionary) -> float: return e - .12 - .7 * mid(o.x) - .14 * o.h

func _obsidian_low() -> void:
	if e >= 0:
		for o in pieces("obs", true):
			if dry(o.x): continue
			var t := _flake_off(o)
			if t < .6: _melt("obsidian", o, t / .6, Vector2(o.x + (o.h - .5) * .1 * clampf(t * 2, 0, 1), o.y + .06 * clampf(t * 2, 0, 1)), (o.h - .5) * .6 * clampf(t * 2, 0, 1))
			else: splash(Vector2(o.x, o.y), (t - .3) / .4, o.r * .7, o.sd, 3, HOT[1])
		flush("obsidian-%d" % N)
		return
	whole("obsidian-low", seg(s, .1, .5), -1.25, minf(N + 1.25, minf(1, s / 1.8) * N if s < 1.8 else 99.0))


func _obsidian() -> void:
	if e >= 0:
		for o in pieces("obs", true): if dry(o.x): _crumble("obsidian", o, _flake_off(o) / .5, Color("#23202f"), Color("#3b3750"))
		flush("obsidian-%d" % N)
		return
	if s > 3.8:
		whole("obsidian")
		return
	# the seams keep the heat a while: from white to a dull ember
	for o in pieces("obs", true):
		var t := _flake(o)
		if t <= 0 or dry(o.x): continue
		var k := 1 - seg(t, .2, 1.7)
		blot(o, Vector2(o.x, o.y), Vector2.ONE, 0, Color(HOT[3].lerp(HOT[1], k * 2 - 1) if k > .5 else Color("#1a0d0a").lerp(HOT[3], k * 2), minf(1, t / .3)), .034)
	for o in pieces("obs", true):
		var t := _flake(o)
		if t > 0: cut("obsidian", o, Vector2(o.x, o.y), Vector2.ONE * (.5 + .5 * eo(minf(1, t / .36))), 0, Color(2.2, .8, .5).lerp(Color.WHITE, seg(t, .12, .95)), 0, false)
	flush("obsidian-%d" % N)
	whole("obsidian", seg(s, 3.3, 3.8))
	# the water runs ahead as one sheet with a torn, foaming edge, and boils away behind
	var wf := s / 2 / .86
	if wf > 1.12: return
	var X := wf * (N + .9) - .45
	var lag := .85 * seg(s, 0, .4)
	var a := 1 - seg(wf, .98, 1.12)
	for q in [[-.02, -.02, Color("#1f57ac")], [0.0, 0.0, Color("#eaf8ff")], [.075, .05, Color("#3f96ea")], [.15, .22, Color("#8fccff")]]:
		var P := PackedVector2Array()
		var back := PackedVector2Array()
		var h: float = 1.02 - q[0]
		for i in 21:
			var y := lerpf(-h, h, i / 20.0)
			var f: float = X + .17 * no(y * 3.1 + Run.time * 2.5) + .1 * no(y * 7 + Run.time * 4) - .22 * y * y - q[0]
			P.append(at(f, y))
			back.append(at(minf(f - .03, X - lag * (1 + .35 * no(y * 3.7 - Run.time * 3)) - .1 * y * y + q[1]), y))
		back.reverse()
		P.append_array(back)
		if lag > .1: ci.draw_colored_polygon(P, Color(q[2], a))


# ---- slabs that float

## The lava that laps round one.
func _lap(o: Dictionary, p: Vector2, z: float, a: float, k: float) -> void:
	if k <= 0: return
	blot(o, p, Vector2.ONE * z, a, Color(HOT[4].darkened(.3), .55 * k), .085)
	blot(o, p, Vector2.ONE * z, a, Color(HOT[1], k), .045 + .012 * sin(Run.time * 2 + o.h * 30))


## Where a slab is as it rides: [where, how big, turned].
func _ride(o: Dictionary) -> Array:
	var t := Run.time
	var k := 1 + 1.6 * fray
	return [Vector2(o.x + .012 * k * sin(t * 1.3 + o.h * 20), o.y + .014 * k * sin(t * 1.1 + o.h * 31)), 1 + .012 * k * sin(t * 1.7 + o.h * 9), .02 * k * sin(t * .9 + o.h * 17)]


func _slab_at(o: Dictionary) -> float: return s - (o.x / N * .8 + .1 * o.h) * 1.8
## They go under one by one, from your side.
func _slab_off(o: Dictionary) -> float: return (e - .05 - o.x / N * 1.1 - .2 * o.h) / .6 if e >= 0 else -1.0

func _slab(o: Dictionary, p: Vector2, z: float, a: float, col := Color.WHITE) -> void: lay("slabs", shapes.slabs[o.id].rect, p, Vector2.ONE * z, a, col)

func _slab_melt(o: Dictionary, u: float, p: Vector2, a: float) -> void:
	if u >= 1: return
	var z := sqrt(1 - maxf(0, u))
	blot(o, p, Vector2.ONE * z, a, HOT[3], .1 * lens(clampf(.15 + u * .8, 0, 1)))
	blot(o, p, Vector2.ONE * z, a, HOT[1], .05 * minf(1, u * 6))
	_slab(o, p, z, a, Color.WHITE.lerp(Color(1.7, .62, .3), seg(u, .05, .7)))


func _slabs_low() -> void:
	for o in slabs():
		var t := _slab_at(o)
		var r := _ride(o)
		if e >= 0:
			var u := _slab_off(o)
			if dry(o.x) and u > 0: continue
			if u > 0:
				_slab_melt(o, u, r[0], r[2] + .3 * (o.h - .5) * u)
				splash(r[0], (u - .3) / .7, o.r * .9, o.sd, 4, HOT[1])
				continue
		if t <= 0: continue
		var u := t / .45
		if u < .35: _slab(o, r[0], .6 + .3 * u / .35, 0, Color(1.5, .55, .25, .7 * u / .35))
		else: _lap(o, r[0], r[1] * (1 - .05 * fray), r[2], seg(u, .35, 1))
		splash(Vector2(o.x, o.y), (t - .14) / .45, o.r, o.sd, 6, HOT[1])


func _slabs() -> void:
	for o in slabs():
		var u := _slab_at(o) / .45
		if u <= .35: continue
		if e >= 0 and _slab_off(o) > 0:
			if dry(o.x): _dust(o, _slab_off(o))
			continue
		var r := _ride(o)
		var w := seg(u, .35, 1)
		_slab(o, r[0], r[1] * (.86 + .14 * w + .1 * lens(w)) * (1 - .05 * fray), r[2], Color(1.6, .6, .35).lerp(Color.WHITE, seg(u * .45, .3, 1.3)).lerp(Color(1.25, .85, .7), .6 * fray))


## A slab on the bank, broken into crumbs.
func _dust(o: Dictionary, u: float) -> void:
	if u >= 1: return
	if u < .3: _slab(o, Vector2(o.x, o.y), 1 - .3 * u, 0, Color(1, 1, 1, 1 - seg(u, .1, .3)))
	for m in 6: clump(Vector2(o.x, o.y) + Vector2.from_angle(m * TAU / 6 + o.sd) * o.r * (.25 + .6 * rnd(o.sd + m)), o.r * (.2 + .2 * rnd(o.sd * 3 + m)) * (1 - ei(u)) * seg(u, .05, .2), o.sd + m, Color("#867a71") if m % 2 else Color("#493f3b"))


## The cold between them: the little lava there goes black and holds them like mortar.
func _settled_low() -> void:
	if e >= 0:
		var B := -.2 + (N / 2.0 + 1.3) * eio(minf(1, e / 1.25))
		for q in [[-9.0, 0.0, 1], [0.0, 99.0, 0]]:
			if q[2]: rows("settled-low", func(_y): return -1.25, func(y): return N / 2.0 - B + .2 * no(y * 2.1))
			else: rows("settled-low", func(y): return N / 2.0 + B + .2 * no(y * 2.1 + 9), func(_y): return N + 1.25)
		for o in slabs():
			var u: float = (e - .15 - .7 * mid(o.x) - .12 * o.h) / .55
			if not dry(o.x) and u > 0: _slab_melt(o, u, Vector2(o.x, o.y), .3 * (o.h - .5) * u)
		return
	var f := -.55 + (N + 1.5) * clampf((s - .3) / 1.2, 0, 1)
	if s < 3: for o in slabs(): _lap(o, _ride(o)[0], 1, 0, 1)
	if f <= -.4: return
	columns("settled-low", -.6, minf(f, N + .6), func(x): return 1.0 if s > 1.7 else _tongue(x, f), _white)
	_cooling(1.4, f)


## The heat that goes out of what has just set: orange, dark red, black.
func _cooling(secs: float, f: float) -> void:
	if s > secs + 2.2: return
	band(-.4, minf(f, N + .4), func(x): return _up(x) * _tongue(x, f + .05), func(x): return _down(x) * _tongue(x, f + .05), func(x):
		var a: float = s - x / N * .8 * secs - .3
		return Color(Color("#f88c2c").lerp(Color("#821a08"), seg(a, .1, .75)), .95 * (1 - seg(a, .6, 1.7))))


func _settled() -> void:
	for o in slabs():
		if e >= 0:
			var u: float = (e - .15 - .7 * mid(o.x) - .12 * o.h) / .55
			if u <= 0: _slab(o, Vector2(o.x, o.y), 1, 0)
			elif dry(o.x): _dust(o, u)
			continue
		var held := seg(s - o.x / N * .8 * 1.4, .05, .5)
		var r := _ride(o)
		_slab(o, r[0].lerp(Vector2(o.x, o.y), held), lerpf(r[1], 1, held), lerpf(r[2], 0, held))
	if e < 0 and s < 3.4: _ice_melts(1.4)


## Ice laid on the lava, that melts where it lies.
func _laid(o: Dictionary, secs: float) -> float: return s - (clampf((o.x + .3) / (N + .6), 0, 1) * .8 + .08 * o.h) * secs

func _ice_melts(secs: float) -> void:
	for o in _floes():
		var t := _laid(o, secs)
		if t <= 0 or t >= 1.45 or o.x < -.2 or o.x > N + .15: continue
		var m := .5 + .5 * eo(minf(1, t / .3))
		var d := seg(t, .5 + .25 * o.h, 1.45)
		var w := m * sqrt(1 - ei(d))
		blot(o, Vector2(o.x, o.y), Vector2.ONE * w, 0, Color("#24506f") if d > 0 else DEEP_ICE, .024 * (1 - d))
		if d > 0: blot(o, Vector2(o.x, o.y), Vector2.ONE * w * .93, 0, Color("#4f8fbd"), -.012)
		cut("ice", o, Vector2(o.x, o.y), Vector2.ONE * m * (1 - eo(d) * .92), 0, Color.WHITE, -.01, false)
		flush("ice-%d" % N)


func _ice_steam() -> void:
	var secs := 1.4 if c["as"] == "settled" else 1.2
	for o in _floes():
		if o.h < .45: continue
		var v := (_laid(o, secs) - .4 - .35 * rnd(o.sd * 3)) / 1.35
		if v > 0 and v < 1: puff(world(o.x + .2 * v, o.y - .14 * v), (.12 + .34 * v) * (.8 + .8 * rnd(o.sd)), lens(v * .9 + .08) * .85, Color("#fbf6f4"))


# ---- the crust over the lava, that gives way

## Which floe of a crust is under p (its place in _floes), or -1.
func floe_at(x: Dictionary, p: Vector2) -> int:
	if not _hold(x): return -1
	var q: Vector2 = xf.affine_inverse() * p / S + Vector2(N / 2.0, 0)
	var L := _floes()
	var best := -1
	var near := .6
	for i in L.size():
		var d: Vector2 = q - Vector2(L[i].x, L[i].y)
		if Geometry2D.is_point_in_polygon(d, L[i].P): return i
		if d.length() < near:
			near = d.length()
			best = i
	return best


## Somebody has stepped on it: each piece cracks under them, its edges redden, and the lava takes it.
func _trodden() -> void:
	var L := _floes()
	for i in L.size(): if not c.trod.has(i): cut("crust-low", L[i], Vector2(L[i].x, L[i].y))
	flush("crust-low-%d" % N)
	for i in c.trod:
		var o: Dictionary = L[i]
		var t: float = c.trod[i]
		var z := Crossing.cracks(i)
		var p := Vector2(o.x, o.y) + Vector2(sin(Run.time * 31 + i), cos(Run.time * 27 + i)) * .012 * seg(t, .3, z)
		if t < z:
			rim(o, p, Vector2.ONE * .97, 0, 1.5 + 2.5 * seg(t, .2, z), Color(HOT[2], seg(t, 0, .5)))
			_melt("crust-cracked-low", o, 0.0, p)
			flush("crust-cracked-low-%d" % N)
		else:
			_melt("crust-cracked-low", o, (t - z) / .5, p, (o.h - .5) * .5 * (t - z))
			splash(p, (t - z) / .6, o.r * .7, o.sd, 4, HOT[1])
	flush("crust-cracked-low-%d" % N)
	for f in c.get("fell", []): splash(xf.affine_inverse() * f.p / S + Vector2(N / 2.0, 0), (Run.time - f.s) / .8, .42, f.s, 9, HOT[0])


func _crust_low() -> void:
	if e >= 0:
		var L := _floes()
		for i in L.size():
			var o: Dictionary = L[i]
			if Crossing.broken(c, i): continue
			var t: float = (e - .5 * o.x / N - .25 * o.h) / .5
			_melt("crust-cracked-low", o, t, Vector2(o.x, o.y), (o.h - .5) * .5 * maxf(0, t))
			if o.h > .4: splash(Vector2(o.x, o.y), (t - .3) / .7, o.r * .7, o.sd, 3, HOT[1])
		flush("crust-cracked-low-%d" % N)
		return
	var f := -.55 + (N + 1.5) * clampf((s - .3) / 1.1, 0, 1)
	if f <= -.4: return
	if s > 1.5 and c.get("trod", {}): return _trodden()
	columns("crust-low", -.7, minf(f, N + .7), func(x): return 1.0 if s > 1.5 else _tongue(x, f), _white)
	# (it cracks more and more, all the while it lasts)
	var worn := clampf(1 - (c.until - Save.d.played) / float(CrossData.LOOKS.icecrust.secs), 0, 1)
	whole("crust-cracked-low", seg(worn, .15, .8))
	_cooling(1.2, f)


func _crust() -> void: if e < 0 and s < 3.4: _ice_melts(1.2)


# ---- the whole width set as stone

const TALL := 2.29

func _front(y: float, n: float) -> float: return .3 * no(y * 1.3 + n) + .1 * no(y * 3.7 + n)

func _cooled_low() -> void:
	if e >= 0:
		var B := -.25 + (N / 2.0 + 1.1) * eio(minf(1, e / 1.35))
		rows("cooled-low", func(_y): return -1.25, func(y): return N / 2.0 - B + _front(y, 3))
		rows("cooled-low", func(y): return N / 2.0 + B + _front(y, 8), func(_y): return N + 1.25)
		for q in [[-1, 3.0], [1, 8.0]]:
			var P := PackedVector2Array()
			for i in 24:
				var y := lerpf(-TALL, TALL, i / 23.0)
				P.append(Vector2(N / 2.0 + q[0] * B + _front(y, q[1]), y))
			line(P, 3, Color(HOT[1], 1 - seg(e, 1.2, 1.5)))
		# pieces that break off where it opens, and are swallowed
		for i in 26:
			var side := 1 if i % 2 else -1
			var x := N / 2.0 + side * (N / 2.0 + .2) * rnd(i * 7)
			var u := (e - .97 * sqrt(clampf((absf(x - N / 2.0) + .2) / (N / 2.0 + 1.1), 0, 1))) / .6
			if u <= 0 or u >= 1: continue
			var p := Vector2(x - side * .1 * u, (rnd(i * 3) - .5) * 4.3)
			var r := (.11 + .17 * rnd(i * 5)) * (1 - .55 * u)
			clump(p, r + .035, i, HOT[1])
			clump(p, r, i, Color("#241e1c").lerp(HOT[3], u))
			clump(p, r * .72, i, Color("#4b3f39").lerp(HOT[2], u))
		return
	var fr := -.5 + (N + 1.8) * eio(minf(1, s / 2.4))
	if s > 2.4: whole("cooled-low")
	else:
		rows("cooled-low", func(_y): return -1.25, func(y): return fr + _front(y, 5))
		var P := PackedVector2Array()
		for i in 24:
			var y := lerpf(-TALL, TALL, i / 23.0)
			P.append(Vector2(fr + _front(y, 5), y))
		line(P, 3.4, HOT[1])
	# red heat still on it behind the front
	var v := 1 - seg(s, 2.4, 3.4)
	if v > 0:
		for i in 24:
			var y := lerpf(-TALL + .05, TALL - .05, i / 23.0)
			var f := fr + _front(y, 5)
			var a := v * minf(1, (TALL - absf(y)) * 3)
			var from := _v.size()
			for q in [[2.6, 0.0, "#c8400e"], [1.3, .3, "#c8400e"], [.5, .75, "#ee7a22"], [0.0, .9, "#ffb84a"]]:
				_v.append(at(clampf(f - q[0], -1, N + 1), y))
				_u.append(Vector2.ONE * .5)
				_k.append(Color(Color(q[2]), q[1] * a))
			if i > 0: for q in 3: _i.append_array([from - 4 + q, from - 3 + q, from + q, from - 3 + q, from + 1 + q, from + q])
		flush()
	# the joints breathe, in stretches
	var J := pic("joints")
	var m := N * 4
	for i in m + 1:
		var x := -.4 + (N + .8) * i / float(m)
		var a := s - x / N * 2.2
		var from := _v.size()
		for j in 7:
			var y := lerpf(-TALL + .15, TALL - .15, j / 6.0)
			var w := maxf(1 - seg(a, .2, 2.4), .75 * smoothstep(.15, .75, no(x * .8 + j * 3.7) + .25 * sin(Run.time * 1.5 + i + j * 2)))
			_v.append(at(x, y))
			_u.append(Vector2((x + 3) / 11, (y + 3.5) / 7))
			_k.append(Color(1, .5, .16, w if a > 0 else 0.0))
			if i > 0 and j > 0: _i.append_array([from - 7 + j - 1, from - 7 + j, from + j - 1, from - 7 + j, from + j, from + j - 1])
	flush("joints")


# ---- the ground that closes over a chasm

static func _seam_of(n: int, y: float) -> float: return n / 2.0 + .22 * no(y * 1.7 + 4) + .1 * no(y * 5.3 + 2)
func _seam(y: float) -> float: return _seam_of(N, y)
## How far both sides have come, 0 the banks as they were, 1 the middle.
func _shut() -> float: return 1 - eio(clampf(e / 1.35, 0, 1)) if e >= 0 else eio(clampf(s / 2.0, 0, 1))
## A side's front at a height, so far beyond it.
func _lip(side: int, y: float, more := 0.0) -> float:
	var q := clampf(y, -1.4, 1.4)
	return lerpf(N - bank() + .15 if side else bank() - .15, _seam(q), _shut()) + (-more if side else more)


func _scar_low() -> void:
	var k := _shut()
	var shown := seg(k, .015, .14)
	if s > 2.4 and e < 0:
		whole("scar-low")
		return
	# the cliff under each lip, in ledges, the deepest first
	for q in [[.36, "#14110f"], [.29, "#3a342d"], [.2, "#15100c"], [.185, "#5d5346"], [.1, "#82766a"], [.03, "#15100c"]]:
		for side in 2:
			var P := PackedVector2Array()
			for i in 23:
				var y := lerpf(-1.35, 1.35, i / 22.0)
				P.append(at(_lip(side, y, q[0] * minf(1, k * 2.4)), y))
			P.append(at(N + .2 if side else -.2, 1.35))
			P.append(at(N + .2 if side else -.2, -1.35))
			ci.draw_colored_polygon(P, Color(Color(q[1]), shown))
	var a := func(_y): return -1.25
	var b := func(_y): return N + 1.25
	rows("scar-low", a, func(y): return _lip(0, y), Color(1, 1, 1, shown))
	rows("scar-low", func(y): return _lip(1, y), b, Color(1, 1, 1, shown))
	# clods that break off and fall
	for i in 34:
		var side := i % 2
		var y := (rnd(i * 3) - .5) * 2.6
		var t: float = rnd(i * 7) * .62 if e >= 0 else .1 + 1.7 * rnd(i * 7)
		var u := (e - t) / .6 if e >= 0 else (s - t) / .55
		if u <= 0 or u >= 1: continue
		var r := (.05 + .1 * rnd(i)) * (1 - .9 * pow(seg(u, .12, 1), .9))
		var p := Vector2(_lip(side, y, .14 + .25 * u), y)
		var f := 1 - seg(u, .75, 1)
		clump(p, r + .014, i, Color(INK, f))
		clump(p, r, i, Color(Color("#5d5346").lerp(Color("#0c0b0c"), u), f))
		clump(p - Vector2(.12, .15) * r, r * .66, i, Color((Color("#82766a") if i % 3 else Color("#7c6b45")).lerp(Color("#0c0b0c"), u), f))


func _soil_of() -> void:
	if c["as"] != "scar": return
	if s > 2.4 and e < 0:
		whole("scar-ground")
		return
	var a := Color(1, 1, 1, seg(_shut(), .015, .14))
	rows("scar-ground", func(_y): return -1.25, func(y): return _lip(0, y), a)
	rows("scar-ground", func(y): return _lip(1, y), func(_y): return N + 1.25, a)


func _scar() -> void: whole("scar", 1 - seg(e, .12, .34) if e >= 0 else seg(s, 1.9, 2.2))

class_name MineArt
## Stoneheart Deep's pieces in the Cartographer's art (v0.98; exported by tools/carto/mine.cjs to assets/deep/mine): how
## Deep, DeepSouth, DeepHeart and Grip draw them. Every picture is centred on its piece, facing up. What turns, tilts or
## swings comes without a shadow and gets one here, from its own outline, so that it always falls the same way.

const PX := 64.0              # the pictures' pixels a square
const K := DeepData.T / PX
const CHAIN_PX := 100.0       # the chain's, two links of it, .52 squares long
const SHADE := Color(0, 0, 0, Shade.TONE)

static var _texs := {}
static var _info := {}
static var _outlines := {}


static func tex(file: String) -> Texture2D:
	if not _texs.has(file): _texs[file] = load("res://assets/deep/mine/" + file + ".webp")
	return _texs[file]


static func info() -> Dictionary:
	if _info.is_empty(): _info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/deep/mine/mine.json"))
	return _info


## A piece centred on p. shade: how far its shadow falls (none by default: most have their own).
static func pic(ci: CanvasItem, file: String, p: Vector2, turn := 0.0, size := 1.0, col := Color.WHITE, shade := Vector2.ZERO) -> void:
	var t := tex(file)
	Hits.lay(t, p, turn, Vector2.ONE * size * K)
	if shade != Vector2.ZERO and not Shade.tex(ci, t, Transform2D(turn, Vector2.ONE * size * K, 0, p + shade), Rect2(-t.get_size() / 2, t.get_size()), col.a):
		ci.draw_set_transform(p + shade, turn, Vector2.ONE * size * K)
		ci.draw_texture(t, -t.get_size() / 2, Color(SHADE, SHADE.a * col.a))
	ci.draw_set_transform(p, turn, Vector2.ONE * size * K)
	ci.draw_texture(t, -t.get_size() / 2, col)
	ci.draw_set_transform(Vector2.ZERO)


## A strip of rails, where its path runs; round c, drawn size times as big (a platform nearer to you).
static func rails(ci: CanvasItem, name: String, c := Vector2.ZERO, size := 1.0) -> void:
	var r: Dictionary = info().rails[name]
	var t := tex(name)
	var o := c + (Vector2(r.x, r.y) * DeepData.T - c) * size
	ci.draw_texture_rect(t, Rect2(o, t.get_size() * K * size), false)


## A chain along a line of points, link after link, only where it is on the screen.
static func chain(ci: CanvasItem, pts: PackedVector2Array, size := 1.0, col := Color.WHITE) -> void:
	var t := tex("chain")
	var step := t.get_width() / CHAIN_PX * DeepData.T * size
	var total := 0.0
	for i in pts.size() - 1: total += pts[i].distance_to(pts[i + 1])
	var n := maxi(1, roundi(total / step))
	step = total / n
	var spots := PackedVector2Array([pts[0]])
	var run := 0.0
	for i in pts.size() - 1:
		var d := pts[i].distance_to(pts[i + 1])
		while spots.size() <= n and run + d >= spots.size() * step - .01:
			spots.append(pts[i].lerp(pts[i + 1], clampf((spots.size() * step - run) / maxf(d, .001), 0, 1)))
		run += d
	var seen := Deep.view(ci)
	var half := t.get_height() / 2.0
	for shadow in [true, false]:
		for i in spots.size() - 1:
			if not seen.has_point(spots[i]): continue
			var way := spots[i + 1] - spots[i]
			ci.draw_set_transform(spots[i] + (Vector2(3, 5) * size if shadow else Vector2.ZERO), way.angle(), Vector2(way.length() / t.get_width(), size * DeepData.T / CHAIN_PX))
			ci.draw_texture(t, Vector2(0, -half), Color(0, 0, 0, .3 * col.a) if shadow else col)
	ci.draw_set_transform(Vector2.ZERO)


## A square picture laid on any four corners (from its top left, clockwise), such as a slab that tilts. inner: how much
## of the picture's width those corners span.
static func quad(ci: CanvasItem, file: String, pts: PackedVector2Array, inner: float, col := Color.WHITE) -> void:
	const N := 6
	var at := PackedVector2Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var edge := (1 - inner) / 2
	for y in N + 1:
		for x in N + 1:
			var u := float(x) / N
			var v := float(y) / N
			at.append(pts[0].lerp(pts[1], u).lerp(pts[3].lerp(pts[2], u), v))
			uvs.append(Vector2(edge + u * inner, edge + v * inner))
			if x < N and y < N:
				var i := y * (N + 1) + x
				idx.append_array([i, i + 1, i + N + 2, i, i + N + 2, i + N + 1])
	var cols := PackedColorArray()
	cols.resize(at.size())
	cols.fill(col)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, at, cols, uvs, PackedInt32Array(), PackedFloat32Array(), tex(file).get_rid())


## The outline of a piece as it is drawn, round its centre: what marks where it would go traces it.
static func outline(file: String) -> PackedVector2Array:
	if not _outlines.has(file):
		var im := tex(file).get_image()
		if im.is_compressed(): im.decompress()
		var bits := BitMap.new()
		bits.create_from_image_alpha(im, .5)
		var best := PackedVector2Array()
		for q in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, im.get_size()), 1.0):
			if q.size() > best.size(): best = q
		for i in best.size(): best[i] = (best[i] - Vector2(im.get_size()) / 2) * K
		_outlines[file] = best
	return _outlines[file]


# ---------------------------------------------------------------- pieces made of several

static func cart(ci: CanvasItem, p: Vector2, turn: float, size: float, ore: bool) -> void:
	pic(ci, "cart-body", p, turn, size, Color.WHITE, Vector2(6, 9) * size)
	if ore: pic(ci, "cart-ore", p, turn, size)


## The rolling stone going right: eight pictures, an eighth of a turn each, one melting into the next. They roll up the
## page, so it is laid over (x and y change places, which keeps the light where it was) and played backwards.
static func boulder(ci: CanvasItem, p: Vector2, rolled: float, size: float) -> void:
	var at := fposmod(-rolled / (TAU * DeepData.BOULDER.r) * 8, 8)
	var i := int(at) % 8
	var t := tex("boulder-%d" % i)
	var o := -t.get_size() / 2
	var k := K * size
	ci.draw_set_transform(p + Vector2(13, 19) * size, 0, Vector2.ONE * k)
	ci.draw_texture(t, o, Color(0, 0, 0, .42))
	ci.draw_set_transform_matrix(Transform2D(Vector2(0, k), Vector2(k, 0), p))
	ci.draw_texture(t, o)
	ci.draw_texture(tex("boulder-%d" % ((i + 1) % 8)), o, Color(1, 1, 1, at - floorf(at)))
	ci.draw_set_transform(Vector2.ZERO)


## The mine's golem: sleep, stand, strike or broken; a, the way it faces. Its ember glows in its back while it is awake.
static func golem(ci: CanvasItem, p: Vector2, a: float, pose: String, col := Color.WHITE, size := 1.0, glow := 0.0) -> void:
	pic(ci, "golem-" + pose, p, a + PI / 2, size, col, Vector2(5, 8) if pose != "broken" else Vector2(2, 3))
	if glow <= 0: return
	var e := Vector2(.05, .28 if pose == "strike" else .18) * DeepData.T * size
	ci.draw_circle(p + e.rotated(a + PI / 2), 13 * size, Color("#ff8a3a", .3 * glow), true, -1, true)


## A loose rock's picture (one of three), r its radius.
static func rock(ci: CanvasItem, i: int, p: Vector2, r: float, size: float, ground: bool) -> void:
	pic(ci, "rock-%d" % (i % 3 + 1), p, 0.0, size * rock_size(r), Color.WHITE, Vector2(5, 8) * size if ground else Vector2.ZERO)


static func rock_size(r: float) -> float: return r / (.4 * DeepData.T)


# ---------------------------------------------------------------- the veins

static var _veins := {}

## A vein in the rock, worked out once: points a hand apart that wander, how thick it is at each, how far along it is
## in squares, and the twigs that leave it. It thins out at its far end.
static func _vein(line: Array) -> Dictionary:
	var key := line.hash()
	if _veins.has(key): return _veins[key]
	var v := {"pts": PackedVector2Array(), "wide": PackedFloat32Array(), "far": PackedFloat32Array(), "twigs": []}
	var total := Forge.length(line) * DeepData.T
	var drift := func(d: float, step: float, s: float) -> float:
		var i := floorf(d / step)
		return lerpf(Effects.hh(i * 7.1 + s), Effects.hh((i + 1) * 7.1 + s), d / step - i) * 2 - 1
	var s: float = line[0][0] * 3.7 + line[1][1]
	var d := 0.0
	while d <= total:
		var p := Forge.along(line, d / DeepData.T) * DeepData.T
		var way := (Forge.along(line, minf(total, d + 30) / DeepData.T) - Forge.along(line, maxf(0, d - 30) / DeepData.T)).normalized()
		var side := way.orthogonal()
		v.pts.append(p + side * (13 * drift.call(d, 46.0, s) + 5 * drift.call(d, 15.0, s + 40)))
		v.wide.append((3.4 + 1.9 * drift.call(d, 34.0, s + 80)) * clampf((total - d) / 90, .15, 1))
		v.far.append(d / DeepData.T)
		var n: int = v.pts.size()
		if n % 8 == 5:
			var twig := PackedVector2Array([v.pts[-1]])
			var a: float = way.angle() + (.5 + .6 * Effects.hh(d + s)) * (1 if Effects.hh(d * 1.3 + s) > .5 else -1)
			for k in 2 + int(3 * Effects.hh(d * 2.1)):
				a += (Effects.hh(d + k * 5.3) - .5) * .9
				twig.append(twig[-1] + Vector2.from_angle(a) * (9 + 9 * Effects.hh(d * .7 + k)))
			v.twigs.append([n - 1, twig])
		d += 13
	_veins[key] = v
	return v


## Many lines of changing width and colour as one shape with soft edges: a line at a time would be a drawing call each.
class Ribbons:
	var at := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()

	func add(pts: PackedVector2Array, wide: PackedFloat32Array, tint: PackedColorArray) -> void:
		var last := pts.size() - 1
		for i in pts.size():
			var side := (pts[mini(last, i + 1)] - pts[maxi(0, i - 1)]).normalized().orthogonal()
			var h := wide[i] / 2
			var c := tint[i]
			var n := at.size()
			for o in [-h - .7, -h + .3, h - .3, h + .7]: at.append(pts[i] + side * o)
			cols.append_array([Color(c, 0), c, c, Color(c, 0)])
			if i == last: break
			for k in 3: idx.append_array([n + k, n + k + 1, n + k + 5, n + k, n + k + 5, n + k + 4])

	func draw(ci: CanvasItem) -> void:
		if not idx.is_empty(): RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, at, cols)


static func _thin(n: int, more := 0.0) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for k in n: out.append(3.0 * (1 - k / (n - .7)) + more)
	return out


## The veins at rest, drawn once under the node that lights them.
class Veins extends Node2D:
	var lines: Array
	var cold := false:
		set(on):
			if on != cold: queue_redraw()
			cold = on

	func _draw() -> void:
		var rib := Ribbons.new()
		for l in lines:
			var v := MineArt._vein(l)
			for part in 2:
				var c := Color("#1e110d") if part == 0 else Color("#4a2a20") if cold else Color("#6e2a1b")
				var tint := PackedColorArray()
				tint.resize(v.pts.size())
				tint.fill(c)
				for t in v.twigs: rib.add(t[1], MineArt._thin(t[1].size(), 2.6 if part == 0 else 0.0), tint)
				var wide: PackedFloat32Array = v.wide.duplicate()
				if part == 0:
					for i in wide.size(): wide[i] += 4.2
				rib.add(v.pts, wide, tint)
		rib.draw(self)


static func lay_veins(under: Node2D, lines: Array) -> Veins:
	var n := Veins.new()
	n.lines = lines
	n.show_behind_parent = true
	under.add_child(n)
	return n


## The heart's beat running along a vein: pulse says how bright it is so many squares out.
static func beat(ci: CanvasItem, line: Array, from: float, pulse: Callable) -> void:
	var v := _vein(line)
	var seen := Deep.view(ci)
	var rib := Ribbons.new()
	var glow := Color("#ff7a3a")
	var runs := [PackedVector2Array(), PackedFloat32Array(), PackedFloat32Array(), PackedColorArray(), PackedColorArray()]
	for i in v.pts.size() + 1:
		var u: float = pulse.call(from + v.far[i]) if i < v.pts.size() and seen.has_point(v.pts[i]) else 0.0
		if u >= .02:
			runs[0].append(v.pts[i])
			runs[1].append(17.0)
			runs[2].append(v.wide[i] * (1 + .35 * u))
			runs[3].append(Color(glow, .28 * u))
			runs[4].append(Color("#ff9a4a").lerp(Color("#fff0c8"), u * .7) * Color(1, 1, 1, minf(1, u * 1.4)))
		elif not runs[0].is_empty():
			if runs[0].size() > 1:
				rib.add(runs[0], runs[1], runs[3])
				rib.add(runs[0], runs[2], runs[4])
			for r in runs: r.clear()
	for t in v.twigs:
		if not seen.has_point(t[1][0]): continue
		var u: float = pulse.call(from + v.far[t[0]] + .5)
		if u < .03: continue
		var tint := PackedColorArray()
		tint.resize(t[1].size())
		tint.fill(Color("#ff9a4a", u))
		rib.add(t[1], _thin(t[1].size()), tint)
	rib.draw(ci)

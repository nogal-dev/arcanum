class_name BookClose
extends Button
## The clasp of the grimoire: a leather strap fixed inside the back cover, with a brass end. Open, it lies out past the
## right edge and pressing it closes the book. Closed, it comes round over the pages and its end is caught on a pin of
## the front cover; pressing it there opens the book where you left it. The brass corners of the book are here too.

const BRASS := [Color("#f0d48c"), Color("#c9a65a"), Color("#8a6930")]
const EDGE := Color("#3d2a0e")
var shut := false
var leather := Color.RED
var _hover := false
var _brass: Texture2D
var _skin: GradientTexture2D


func _ready() -> void:
	flat = true
	for k in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	mouse_entered.connect(func(): _hover = true; queue_redraw())
	mouse_exited.connect(func(): _hover = false; queue_redraw())
	_brass = brass_tex()


## Halfway down a book of this size, as they are on real ones. (Closed, it stops short of the circle of runes.)
func place(book: Vector2) -> void:
	size = Vector2(Kit.px(96) if shut else _long(), Kit.px(54))
	position = Vector2(book.x + Kit.px(14) - size.x if shut else book.x - Kit.px(25), (book.y - size.y) / 2)


## Open, no longer than its words need.
func _long() -> float:
	var f := Look.BODY_BOLD
	return Kit.px(26 + 7 + 10 + 8 + 40) + f.get_string_size(tr("Close"), HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(16)).x + f.get_string_size(Controls.prompt("book"), HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(10)).x


func _draw() -> void:
	if shut: _caught()
	else: _loose()


## The leather of the strap, a little rounded: lit along the top and darker below. Kept, or it is freed before it is shown.
func _hide_tex() -> GradientTexture2D:
	var l := leather.lerp(Color.BLACK, .16 if _hover else .28)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0, .3, 1])
	g.colors = PackedColorArray([l.lerp(Color.WHITE, .1), l, l.lerp(Color.BLACK, .34)])
	_skin = GradientTexture2D.new()
	_skin.gradient = g
	_skin.fill_from = Vector2.ZERO
	_skin.fill_to = Vector2(0, 1)
	return _skin


static func brass_tex() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0, .45, 1])
	g.colors = PackedColorArray(BRASS)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(.1, 0)
	t.fill_to = Vector2(.9, 1)
	return t


static func _tex_poly(ci: CanvasItem, pts: PackedVector2Array, tex: Texture2D) -> void:
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts: r = r.expand(p)
	var uv := PackedVector2Array()
	for p in pts: uv.append((p - r.position) / r.size)
	ci.draw_colored_polygon(pts, Color.WHITE, uv, tex)


static func _loop(ci: CanvasItem, pts: PackedVector2Array, c: Color, w: float) -> void:
	var q := pts.duplicate()
	q.append(pts[0])
	ci.draw_polyline(q, c, w, true)


static func _stud(ci: CanvasItem, p: Vector2, r: float) -> void:
	ci.draw_circle(p, r + Kit.px(1), EDGE, true, -1, true)
	ci.draw_circle(p, r, BRASS[1], true, -1, true)
	ci.draw_circle(p - Vector2.ONE * r * .3, r * .42, Color("#fff3c4"), true, -1, true)


static func _curve(out: PackedVector2Array, a: Vector2, m: Vector2, b: Vector2, n := 10) -> void:
	for i in range(1, n + 1):
		var t := i / float(n)
		out.append(a.lerp(m, t).lerp(m.lerp(b, t), t))


## The brass corners, folded over the edge of the leather. left: those of the left too (the closed cover has its spine there).
static func corners(ci: CanvasItem, r: Rect2, tex: Texture2D, left := true) -> void:
	var o := Kit.px(3)     # past the edge
	var w := Kit.px(21)    # onto the leather, short of the pages
	var l := Kit.px(66)
	var half := PackedVector2Array()
	# along the top: from the rounded corner to the pointed end and back to the inner corner
	half.append(Vector2(Kit.px(13), -o))
	half.append(Vector2(l - Kit.px(16), -o))
	_curve(half, half[-1], Vector2(l - Kit.px(12), w * .42), Vector2(l - Kit.px(2), w * .43))
	_curve(half, half[-1], Vector2(l - Kit.px(12), w * .5), Vector2(l - Kit.px(18), w))
	half.append(Vector2(w, w))
	var pts := half.duplicate()
	for i in range(half.size() - 2, -1, -1): pts.append(Vector2(half[i].y, half[i].x))
	_curve(pts, Vector2(-o, Kit.px(13)), Vector2(-o, -o), Vector2(Kit.px(13), -o), 8)
	pts.remove_at(pts.size() - 1)
	for k in [[r.position, 1, 1], [Vector2(r.end.x, r.position.y), -1, 1], [r.end, -1, -1], [Vector2(r.position.x, r.end.y), 1, -1]]:
		if k[1] == 1 and not left: continue
		var q := PackedVector2Array()
		for p in pts: q.append(k[0] + p * Vector2(k[1], k[2]))
		var sh := PackedVector2Array()
		for p in q: sh.append(p + Vector2(Kit.px(1), Kit.px(2.5)))
		ci.draw_colored_polygon(sh, Color(0, 0, 0, .4))
		_tex_poly(ci, q, tex)
		# the light comes from the top left, on the leather too
		var dim: float = {2: 0.0, 0: .13, -2: .26}[k[1] + k[2]]
		if dim > 0: ci.draw_colored_polygon(q, Color(.12, .06, 0, dim))
		for inner in Geometry2D.offset_polygon(q, -Kit.px(3)): _loop(ci, inner, Color("#6b5020", .55), Kit.px(1))
		_loop(ci, q, EDGE.lightened(.12), Kit.px(1.3))
		for p in [Vector2(l - Kit.px(20), w * .43), Vector2(w * .43, l - Kit.px(20))]: _stud(ci, k[0] + p * Vector2(k[1], k[2]), Kit.px(3))
		_stud(ci, k[0] + Vector2(k[1], k[2]) * Kit.px(10.5), Kit.px(4.4))


## The strap: fixed on the leather with two studs, out past the edge, and its brass end with the hole for the pin.
func _loose() -> void:
	var s := Kit.px(1)
	var h := size.y
	var dx := Kit.px(5) if _hover else 0.0
	var w := size.x + dx
	var y0 := 6 * s
	var y1 := h - 6 * s
	var x0 := w - 40 * s
	var tip := PackedVector2Array([Vector2(x0 + 6 * s, y0), Vector2(x0 + 6 * s, y1), Vector2(6 * s, y1)])
	_curve(tip, tip[-1], Vector2(1 * s, y1), Vector2(1 * s, y1 - 6 * s), 5)
	tip.append(Vector2(1 * s, y0 + 6 * s))
	_curve(tip, tip[-1], Vector2(1 * s, y0), Vector2(6 * s, y0), 5)
	# (past the book it lies lower, and its shadow falls further off)
	for k in 4: draw_rect(Rect2(30 * s, y0 + (4 + k * 2) * s, x0 - 26 * s, y1 - y0), Color(0, 0, 0, .1))
	for k in [[Vector2(1, 5), .22], [Vector2(.5, 3), .3]]:
		var sh := PackedVector2Array()
		for p in tip: sh.append(p + k[0] * s)
		draw_colored_polygon(sh, Color(0, 0, 0, k[1]))
	# the thickness of the leather, then its face
	var under := PackedVector2Array()
	for p in tip: under.append(p + Vector2(0, 2 * s))
	draw_colored_polygon(under, leather.lerp(Color.BLACK, .78))
	_tex_poly(self, tip, _hide_tex())
	_loop(self, tip, leather.lerp(Color.BLACK, .8), 1.4 * s)
	draw_line(Vector2(6 * s, y0 + 1.6 * s), Vector2(x0, y0 + 1.6 * s), Color(1, .9, .8, .35), 1.4 * s, true)
	for y in [y0 + 6 * s, y1 - 6 * s]:
		var x := 25 * s
		while x < x0 - 6 * s:
			draw_line(Vector2(x, y), Vector2(x + 5 * s, y), Color("#ecd9a6", .85), 1.5 * s, true)
			x += 9 * s
	for y in [h / 2 - 11 * s, h / 2 + 11 * s]: _stud(self, Vector2(13 * s, y), 3.6 * s)
	_end(Vector2(x0, h / 2), 1)
	var fs := Kit.fs(16)
	var t := tr("Close")
	var x := 26 * s
	draw_string(Look.BODY_BOLD, Vector2(x, h / 2 + fs * .34), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#f6dc98"))
	x += Look.BODY_BOLD.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 7 * s
	var key := Controls.prompt("book")
	var kr := Rect2(Vector2(x, h / 2 - 8 * s), Vector2(Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(10)).x + 10 * s, 16 * s))
	Look.rrect(self, kr, 3 * s, Color(0, 0, 0, .4))
	Ink.draw(self, Look.BODY_BOLD, Kit.fs(10), key, kr.get_center(), Color(1, 1, 1, .85))


## The brass end of the strap, from the middle of where it starts, pointing right (1) or left (-1), with its hole.
func _end(at: Vector2, way: int) -> void:
	var s := Kit.px(1)
	var h := size.y
	var half := PackedVector2Array([Vector2(0, 1 * s), Vector2(20 * s, 1 * s)])
	_curve(half, half[-1], Vector2(25 * s, h * .3), Vector2(36 * s, h * .34))
	_curve(half, half[-1], Vector2(43 * s, h * .5), Vector2(36 * s, h * .66))
	_curve(half, half[-1], Vector2(25 * s, h * .7), Vector2(20 * s, h - 1 * s))
	half.append(Vector2(0, h - 1 * s))
	var q := PackedVector2Array()
	var sh := PackedVector2Array()
	for p in half:
		q.append(at + Vector2(p.x * way, p.y - h / 2))
		sh.append(q[-1] + Vector2(1.5, 4) * s)
	draw_colored_polygon(sh, Color(0, 0, 0, .4))
	_tex_poly(self, q, _brass)
	for inner in Geometry2D.offset_polygon(q, -3 * s): _loop(self, inner, Color("#6b5020", .5), s)
	_loop(self, q, EDGE, 1.6 * s)
	for y in [-1, 1]: _stud(self, at + Vector2(9 * s * way, y * (h / 2 - 10 * s)), 3 * s)
	var hole := at + Vector2(29 * s * way, 0)
	if shut:
		# the pin of the cover through it
		draw_circle(hole, 7.4 * s, EDGE, true, -1, true)
		draw_circle(hole + Vector2(1, 2) * s, 6 * s, Color(0, 0, 0, .5), true, -1, true)
		_stud(self, hole, 5 * s)
	else:
		draw_circle(hole, 4.8 * s, EDGE, true, -1, true)
		draw_arc(hole, 5.2 * s, .2, PI * .8, 12, Color(1, .95, .75, .8), 1.2 * s, true)


## Closed: over the edge of the pages and onto the cover, darker where it turns.
func _caught() -> void:
	var s := Kit.px(1)
	var h := size.y
	var x0 := 44 * s
	var x1 := size.x
	var y0 := 6 * s
	var y1 := h - 6 * s
	var face := PackedVector2Array([Vector2(x0 - 6 * s, y0), Vector2(x1 - 5 * s, y0)])
	_curve(face, face[-1], Vector2(x1, y0 + 1 * s), Vector2(x1, y0 + 7 * s), 5)
	face.append(Vector2(x1, y1 - 7 * s))
	_curve(face, face[-1], Vector2(x1, y1 - 1 * s), Vector2(x1 - 5 * s, y1), 5)
	face.append(Vector2(x0 - 6 * s, y1))
	for k in [[Vector2(1, 5), .22], [Vector2(.5, 3), .3]]:
		var sh := PackedVector2Array()
		for p in face: sh.append(p + k[0] * s)
		draw_colored_polygon(sh, Color(0, 0, 0, k[1]))
	var under := PackedVector2Array()
	for p in face: under.append(p + Vector2(0, 2 * s))
	draw_colored_polygon(under, leather.lerp(Color.BLACK, .78))
	_tex_poly(self, face, _hide_tex())
	for i in 12: draw_rect(Rect2(x1 - (i + 1) * 2 * s - 1 * s, y0 + 1 * s, 2 * s, y1 - y0 - 2 * s), Color(0, 0, 0, .5 * pow(1 - i / 12.0, 1.6)))
	_loop(self, face, leather.lerp(Color.BLACK, .8), 1.4 * s)
	draw_line(Vector2(x0, y0 + 1.6 * s), Vector2(x1 - 14 * s, y0 + 1.6 * s), Color(1, .9, .8, .35), 1.4 * s, true)
	for y in [y0 + 6 * s, y1 - 6 * s]:
		var x := x0 + 6 * s
		while x < x1 - 8 * s:
			draw_line(Vector2(x, y), Vector2(x + 5 * s, y), Color("#ecd9a6", .85), 1.5 * s, true)
			x += 9 * s
	_end(Vector2(x0, h / 2), -1)

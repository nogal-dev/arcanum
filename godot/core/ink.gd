class_name Ink
## Centre text by its ink, not its character box (an owner rule; inkText in the browser's render.ts).
## Godot's string size is the character box, so the visible ink of a string is measured from the glyph outlines
## (TextServer contours) once and cached. Use it for every glyph in a circle, frame or badge.

static var _cache := {}


## The ink rectangle of `text` drawn with its baseline-left at the origin.
static func rect(font: Font, size: int, text: String) -> Rect2:
	var key := "%d|%d|%s" % [font.get_instance_id(), size, text]
	if _cache.has(key): return _cache[key]
	var ts := TextServerManager.get_primary_interface()
	var line := TextLine.new()
	line.add_string(text, font, size)
	var glyphs: Array = ts.shaped_text_get_glyphs(line.get_rid())
	var x := 0.0
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for g in glyphs:
		var c: Dictionary = ts.font_get_glyph_contours(g.font_rid, g.font_size, g.index)
		for p in c.get("points", PackedVector3Array()):
			var q: Vector2 = Vector2(x + p.x, p.y) + g.offset
			lo = lo.min(q)
			hi = hi.max(q)
		x += g.advance
	var r := Rect2(lo, hi - lo) if lo.x != INF else Rect2(0, 0, 0, 0)
	_cache[key] = r
	return r


## Where to put the baseline so the ink of `text` is centred on `center`.
static func pos(font: Font, size: int, text: String, center: Vector2) -> Vector2:
	var r := rect(font, size, text)
	return center - r.get_center()


## Draw `text` on `ci` with its ink centred on `center` (an outline first if outline > 0).
static func draw(ci: CanvasItem, font: Font, size: int, text: String, center: Vector2, color: Color, outline := 0, outline_color := Color(0.024, 0.016, 0.055, .92)) -> void:
	var p := pos(font, size, text, center)
	if outline > 0: ci.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, outline_color)
	ci.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

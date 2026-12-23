class_name Look
## The game's look in one place: colours (the browser's CSS variables), fonts, and the shared Theme every Control
## uses. Decided here from v0.49 so the grimoire (v0.53) starts from a settled style.

const BG := Color("#0b0a16")
const PANEL := Color("#141127")
const PANEL2 := Color("#1b1734")
const LINE := Color("#2d2950")
const INK := Color("#ecebf7")
const MUT := Color("#a29dc8")
const DIM := Color("#5b5689")
const ARC := Color("#b9a8ff")
const GOLD := Color("#ffd76a")
const BRASS := Color("#c9a65a")
## The frame of HUD panels and their outer line.
const GLASS := Color("#0d0b1ce0")
const RIM := Color("#3a335f")
## The dark outline under world text.
const OUTLINE := Color(0.024, 0.016, 0.055, .92)

## Titles: Cinzel. Body: Alegreya Sans.
static var TITLE: Font = load("res://assets/fonts/cinzel-700.woff2")
static var BODY: Font = load("res://assets/fonts/alegreya-sans-400.woff2")
static var BODY_BOLD: Font = load("res://assets/fonts/alegreya-sans-700.woff2")
static var BODY_ITALIC: Font = load("res://assets/fonts/alegreya-sans-400-italic.woff2")

static var _theme: Theme


## The shared Theme: dark glass panels with a brass line, Alegreya Sans text, Cinzel buttons, a visible focus ring
## (every menu must work with a controller).
static func theme() -> Theme:
	if _theme: return _theme
	var t := Theme.new()
	t.default_font = BODY
	t.default_font_size = 16
	t.set_color("font_color", "Label", INK)

	var panel := _box(PANEL, LINE, 10)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)

	t.set_font("font", "Button", TITLE)
	t.set_font_size("font_size", "Button", 17)
	t.set_stylebox("normal", "Button", _box(Color("#1a1633"), RIM, 10))
	t.set_stylebox("hover", "Button", _box(Color("#221d42"), BRASS, 10))
	t.set_stylebox("pressed", "Button", _box(Color("#15122b"), BRASS, 10))
	t.set_stylebox("disabled", "Button", _box(Color("#12101f"), LINE, 10))
	var focus := _box(Color(0, 0, 0, 0), GOLD, 12)
	focus.set_border_width_all(2)
	focus.expand_margin_left = 3; focus.expand_margin_right = 3; focus.expand_margin_top = 3; focus.expand_margin_bottom = 3
	t.set_stylebox("focus", "Button", focus)
	for k in ["font_color", "font_focus_color"]: t.set_color(k, "Button", INK)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", DIM)
	_theme = t
	return t


static func _box(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 18; s.content_margin_right = 18; s.content_margin_top = 10; s.content_margin_bottom = 10
	s.anti_aliasing = true
	return s


## A framed HUD panel: dark glass, a thin outer line, a faint inner line and small corner gems (frame() in render.ts).
static func frame(ci: CanvasItem, r: Rect2, accent := BRASS) -> void:
	_rrect(ci, r, 8, GLASS, true)
	_rrect(ci, r, 8, RIM, false, 1.5)
	_rrect(ci, r.grow(-3.5), 5, Color(accent, .33), false, 1)
	for g in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		ci.draw_colored_polygon(PackedVector2Array([g + Vector2(0, -4), g + Vector2(4, 0), g + Vector2(0, 4), g + Vector2(-4, 0)]), accent)


## A rounded rectangle, filled or outlined.
static func _rrect(ci: CanvasItem, r: Rect2, radius: float, c: Color, filled: bool, width := 1.0) -> void:
	var s := StyleBoxFlat.new()
	s.set_corner_radius_all(int(radius))
	s.anti_aliasing = true
	if filled:
		s.bg_color = c
	else:
		s.draw_center = false
		s.border_color = c
		s.set_border_width_all(maxi(1, roundi(width)))
	ci.draw_style_box(s, r)


## A picture filling a rectangle with rounded corners. under: a plain colour like it, for the soft edge.
static func rrect_tex(ci: CanvasItem, r: Rect2, radius: float, tex: Texture2D, under: Color) -> void:
	radius = int(radius)
	rrect(ci, r, radius, under)
	var q := r.grow(-.5)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var mids := [q.position + Vector2(radius, radius), Vector2(q.end.x - radius, q.position.y + radius), q.end - Vector2(radius, radius), Vector2(q.position.x + radius, q.end.y - radius)]
	for k in 4:
		for i in 9:
			var p: Vector2 = mids[k] + Vector2.from_angle(PI + k * PI / 2 + i * PI / 16) * radius
			pts.append(p)
			uvs.append((p - r.position) / r.size)
	ci.draw_colored_polygon(pts, Color.WHITE, uvs, tex)


static func rrect(ci: CanvasItem, r: Rect2, radius: float, c: Color) -> void: _rrect(ci, r, radius, c, true)
static func rrect_line(ci: CanvasItem, r: Rect2, radius: float, c: Color, width := 1.0) -> void: _rrect(ci, r, radius, c, false, width)


## Outlined world text, centred on x at its baseline (wtext in the browser's render.ts).
static func wtext(ci: CanvasItem, font: Font, size: int, text: String, at: Vector2, color: Color, outline := 4) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := at - Vector2(w / 2, 0)
	if outline > 0: ci.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(OUTLINE, OUTLINE.a * color.a))
	ci.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

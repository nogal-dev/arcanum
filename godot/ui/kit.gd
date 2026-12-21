class_name Kit
## Building blocks for the menus and the grimoire, in one style. Sizes are given in the browser's CSS pixels (so the
## numbers can be read against src/index.html) and turned into Godot units here: the interface is laid out on a
## 960×600 screen that Godot scales up, so a 1440×900 window shows them at exactly the browser's size.

const S := 2.0 / 3.0

## Text on parchment pages.
const PAGE_INK := Color("#3b2a1c")
const PAGE_HEAD := Color("#5a2e1a")
const PAGE_HINT := Color("#7a6248")
const PAGE_LINE := Color("#b59a68")


static func px(n: float) -> float: return n * S
static func fs(n: float) -> int: return maxi(6, roundi(n * S))


static func label(text: String, size := 16.0, c := Look.INK, font: Font = null, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", c)
	if font: l.add_theme_font_override("font", font)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 1
	return l


static func heading(text: String, size := 24.0, c := Look.INK) -> Label: return label(text, size, c, Look.TITLE)


## Rich text (bold with [b], colours with [color]) that wraps and grows to fit.
static func rich(bb: String, size := 16.0, c := Look.INK) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.text = bb
	r.add_theme_font_size_override("normal_font_size", fs(size))
	r.add_theme_font_size_override("bold_font_size", fs(size))
	r.add_theme_font_size_override("italics_font_size", fs(size))
	r.add_theme_font_override("normal_font", Look.BODY)
	r.add_theme_font_override("bold_font", Look.BODY_BOLD)
	r.add_theme_font_override("italics_font", Look.BODY_ITALIC)
	r.add_theme_color_override("default_color", c)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size.x = 1
	return r


static func box(bg: Color, border := Color(0, 0, 0, 0), radius := 8.0, width := 1.0, pad := Vector4(14, 7, 14, 7)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(maxi(0, roundi(px(width))) if border.a > 0 else 0)
	if border.a > 0 and width > 0 and s.border_width_left == 0: s.set_border_width_all(1)
	s.set_corner_radius_all(roundi(px(radius)))
	s.content_margin_left = px(pad.x); s.content_margin_top = px(pad.y); s.content_margin_right = px(pad.z); s.content_margin_bottom = px(pad.w)
	s.anti_aliasing = true
	return s


static func vbox(gap := 8.0) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", roundi(px(gap)))
	return b


static func hbox(gap := 8.0) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", roundi(px(gap)))
	return b


static func gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, px(h))
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## A button with its look for each state. kinds: "btn" (the plain menu button), "primary", "danger", "tb" (the title
## menu), "gbtn" (the brown book button), "cover" (a button on the cover, in the leather's colour), "tab" and "tabon".
static func button(text: String, fn: Callable, kind := "btn", size := 0.0) -> Button:
	var b := Button.new()
	b.text = text
	if fn.is_valid(): b.pressed.connect(fn)
	b.pressed.connect(func(): Sound.play("ui_click"))
	style(b, kind, size)
	return b


static func style(b: Button, kind: String, size := 0.0, tint := Color("#7d5cc0")) -> void:
	var n: StyleBoxFlat
	var h: StyleBoxFlat
	var font: Font = Look.BODY_BOLD
	var f := 16.0
	var c := Look.INK
	match kind:
		"tb":
			n = box(Color("#1a1633"), Look.RIM, 10, 1, Vector4(18, 8, 18, 8))
			h = box(Color("#201b40"), Look.BRASS, 10, 1, Vector4(18, 8, 18, 8))
			font = Look.TITLE
			f = 17
		"primary":
			n = box(Look.ARC, Look.ARC)
			h = box(Look.ARC.lightened(.15), Look.ARC)
			c = Color("#17132e")
		"danger":
			n = box(Color(0, 0, 0, 0), Color("#ff5d73"))
			h = box(Color("#ff5d7322"), Color("#ff5d73"))
			c = Color("#ffb3bf")
		"gbtn":
			n = box(Color("#6a4322"), Color("#6b4a20"), 6, 1, Vector4(14, 8, 14, 8))
			h = box(Color("#7f532b"), Color("#6b4a20"), 6, 1, Vector4(14, 8, 14, 8))
			c = Color("#f3e6c4")
			f = 14
		"cover":
			n = box(tint.darkened(.55), Color("#c9a65a"), 7, 1, Vector4(14, 9, 14, 9))
			h = box(tint.darkened(.4), Color("#f0d78f"), 7, 1, Vector4(14, 9, 14, 9))
			c = Color("#f3e6c4")
			f = 15
		"tab":
			n = box(tint.darkened(.6), Color(0, 0, 0, 0), 8, 0, Vector4(16, 7, 16, 9))
			n.corner_radius_bottom_left = 0; n.corner_radius_bottom_right = 0
			h = n.duplicate()
			h.bg_color = tint.darkened(.45)
			c = Color("#f3e6c4")
			f = 14
		"tabon":
			n = box(Color("#f1e6cb"), Color(0, 0, 0, 0), 8, 0, Vector4(16, 7, 16, 13))
			n.corner_radius_bottom_left = 0; n.corner_radius_bottom_right = 0
			h = n
			c = PAGE_HEAD
			f = 14
		"night":
			n = box(Color("#1f1a38"), Color("#3a3360"), 8, 1, Vector4(12, 8, 12, 8))
			h = box(Color("#272048"), Look.ARC, 8, 1, Vector4(12, 8, 12, 8))
		"li":
			n = box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 5, 0, Vector4(10, 8, 10, 8))
			h = box(Color("#d9c69a55"), Color(0, 0, 0, 0), 5, 0, Vector4(10, 8, 10, 8))
			c = PAGE_INK
			font = Look.BODY
			f = 15
		"lion":
			n = box(Color("#c9b07a55"), Color("#b59a6888"), 5, 1, Vector4(10, 8, 10, 8))
			h = n
			c = PAGE_INK
			font = Look.BODY
			f = 15
		_:
			n = box(Color("#ffffff06"), Look.LINE)
			h = box(Color("#ffffff0d"), Look.ARC)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("hover_pressed", h)
	var dis := n.duplicate()
	dis.bg_color = Color(n.bg_color, n.bg_color.a * .45)
	dis.border_color = Color(n.border_color, n.border_color.a * .45)
	b.add_theme_stylebox_override("disabled", dis)
	var foc := box(Color(0, 0, 0, 0), Look.GOLD, 10, 2)
	foc.expand_margin_left = 3; foc.expand_margin_right = 3; foc.expand_margin_top = 3; foc.expand_margin_bottom = 3
	b.add_theme_stylebox_override("focus", foc)
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", fs(size if size > 0 else f))
	for k in ["font_color", "font_focus_color", "font_pressed_color"]: b.add_theme_color_override(k, c)
	b.add_theme_color_override("font_hover_color", c.lightened(.15) if c.v < .5 else Color.WHITE)
	b.add_theme_color_override("font_hover_pressed_color", c)
	b.add_theme_color_override("font_disabled_color", Color(c, .45))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## The ornate frame of the menu panels (border.png, 32 px slices drawn at 14 px).
static func panel(min_w := 640.0) -> PanelContainer:
	var p := PanelContainer.new()
	var bg := box(Look.PANEL2, Color(0, 0, 0, 0), 4, 0, Vector4(14 + 18, 14 + 14, 14 + 18, 14 + 14))
	bg.shadow_color = Color(0, 0, 0, .53)
	bg.shadow_size = roundi(px(40))
	bg.shadow_offset = Vector2(0, px(18))
	p.add_theme_stylebox_override("panel", bg)
	p.custom_minimum_size.x = px(min_w)
	var frame := StyleBoxTexture.new()
	frame.texture = load("res://assets/ui/border.png")
	frame.set_texture_margin_all(32)
	frame.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	frame.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	frame.draw_center = false
	# the frame's 32 px slices are drawn 14 px wide, as border-image does
	p.draw.connect(func():
		p.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * px(14) / 32)
		p.draw_style_box(frame, Rect2(Vector2.ZERO, p.size * 32 / px(14)))
		p.draw_set_transform(Vector2.ZERO))
	return p


## A panel title with the brass rule and diamond under it.
static func panel_title(text: String) -> Control:
	var v := vbox(0)
	var t := heading(text, 24)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var rule := Control.new()
	rule.custom_minimum_size = Vector2(0, px(21))
	rule.draw.connect(func():
		var w := minf(px(260), rule.size.x * .7)
		var cx := rule.size.x / 2
		var y := rule.size.y / 2
		for side in [-1, 1]:
			for i in 20:
				var a := i / 20.0
				var x0: float = cx + side * (w * .04 + w * .46 * a)
				var x1: float = cx + side * (w * .04 + w * .46 * (a + .05))
				var al := 1.0 - absf(a - .45) / .55
				rule.draw_line(Vector2(x0, y), Vector2(x1, y), Color(Look.BRASS, clampf(al, 0, 1)), 1)
		rule.draw_colored_polygon(PackedVector2Array([Vector2(cx, y - 3), Vector2(cx + 3, y), Vector2(cx, y + 3), Vector2(cx - 3, y)]), Look.BRASS))
	v.add_child(rule)
	return v


## An element or form icon as a control, tinted.
static func icon(id: String, s: float, c: Color) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Icons.texture(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ONE * px(s)
	t.modulate = c
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## A person sprite (140×140, the body in the middle), shown at size s.
static func person(sprite: String, s: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/people/%s.png" % sprite)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ONE * px(s)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## A key prompt: small dark box with the key's name.
static var _kbd_font: FontVariation


static func kbd(text: String, size := 11.0) -> Label:
	# At this size Alegreya's space all but vanishes ("Clicizquierdo"): widen it.
	if not _kbd_font:
		_kbd_font = FontVariation.new()
		_kbd_font.base_font = Look.BODY_BOLD
		_kbd_font.spacing_space = 2
	var l := label(text, size, Color("#f3e6c4"), _kbd_font)
	l.add_theme_stylebox_override("normal", box(Color("#00000066"), Color(0, 0, 0, 0), 4, 0, Vector4(6, 1, 6, 1)))
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## Clear a container, removing its children at once (they are freed later).
static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


## How long ago a time in milliseconds was.
static func ago(ms: float) -> String:
	var m := roundi((Time.get_unix_time_from_system() * 1000 - ms) / 60000.0)
	if m < 1: return TranslationServer.translate("just now")
	if m < 60: return TranslationServer.translate("{n} min ago").format({"n": m})
	if m < 60 * 24: return TranslationServer.translate("{n} h ago").format({"n": roundi(m / 60.0)})
	return TranslationServer.translate("{n} days ago").format({"n": roundi(m / 1440.0)})


static func hm(sec: float) -> String: return "%dh %02dm" % [int(sec) / 3600, (int(sec) / 60) % 60]

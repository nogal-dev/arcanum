class_name BookPage
extends Control
## One page of the open book: parchment (cream, warm ink) or dark vellum for the pages that hold the game's own cards
## (.gpage and .gpage.night in the browser), a thin inner border, the shade toward the spine, and its content in a
## scroll area. Turning to another tab slides the content in from the side.

var night := false
var left := true
var _scroll: ScrollContainer
var _content: Control


func _ready() -> void:
	clip_contents = true
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", roundi(Kit.px(24)))
	m.add_theme_constant_override("margin_right", roundi(Kit.px(18)))
	m.add_theme_constant_override("margin_top", roundi(Kit.px(28)))
	m.add_theme_constant_override("margin_bottom", roundi(Kit.px(20)))
	add_child(m)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	m.add_child(_scroll)
	if _content: _scroll.add_child(_content)


func set_content(c: Control) -> void:
	# a gap on the right keeps the scroll bar off the numbers at the page's edge
	var pad := MarginContainer.new()
	pad.add_theme_constant_override("margin_right", roundi(Kit.px(10)))
	pad.size_flags_horizontal = SIZE_EXPAND_FILL
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	pad.add_child(c)
	_content = pad
	if _scroll: _scroll.add_child(pad)


## Slide the content in, from the right when turning forward and from the left when turning back.
func turn_in(d: int) -> void:
	if _content == null: return
	_content.modulate.a = 0
	var tw := create_tween().set_parallel().set_ease(Tween.EASE_OUT)
	tw.tween_property(_content, "modulate:a", 1.0, .26)
	var m: Control = _scroll.get_parent()
	var x0 := m.position.x
	m.position.x = x0 + Kit.px(18) * d
	tw.tween_property(m, "position:x", x0, .26)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var c0 := Color("#221c3e") if night else Color("#f6edd7")
	var c1 := Color("#141024") if night else Color("#e0cfa6")
	# a soft radial wash from the middle out
	draw_rect(r, c1)
	var cc := Vector2(size.x / 2, size.y * (.3 if night else .4))
	var R := size.length() * .62
	for i in 20:
		var f := 1.0 - i / 20.0
		draw_circle(cc, R * f, Color(c0, .09 if night else .1))
	draw_circle(cc, 0.1, c0)
	# the shade toward the spine
	var shade := Color(0, 0, 0, .45) if night else Color("#6b4a20", .28)
	for i in 14:
		var w := Kit.px(2.2)
		var x := size.x - (i + 1) * w if left else i * w
		draw_rect(Rect2(x, 0, w, size.y), Color(shade, shade.a * pow(1 - i / 14.0, 2)))
	draw_rect(r, Color("#4a3f7a") if night else Color("#c9b48a"), false, 1)
	var inner := r.grow(-Kit.px(10))
	draw_rect(inner, Color("#c9a65a", .2) if night else Color("#b9a06f", .33), false, 1)

class_name PaperView
extends Control
## A paper you have found, read up close (v0.109, docs/rumores.md): a letter, a page of a diary, a notice. The world waits
## behind it; any way of closing it keeps it, and it can be read again in the Journal, with what it told you.

var _id := ""
var _keep: Button
var _text: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	hide()


func open(id: String) -> void:
	_id = id
	Kit.clear(self)
	var p := Rumours.paper(id)
	var up: bool = p.kind == "notice"
	_text = Kit.label(tr(p.text), 21 if up else 20, Color("#3a2618"), Look.BODY_BOLD if up else Look.BODY_ITALIC, true)
	if up: _text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_text)
	_keep = Kit.button(tr(RumourData.KEEP), close, "gbtn", 16)
	add_child(_keep)
	Run.mode = "menu"
	Run.quiet = true
	Sound.play("page")
	show()
	_place()
	_keep.grab_focus()
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, .16)


func _sheet() -> Rect2:
	var w := minf(Kit.px(520 if Rumours.paper(_id).get("kind", "") == "note" else 430), size.x - Kit.px(40))
	var h := _text.size.y + Kit.px(96)
	return Rect2((size - Vector2(w, h)) / 2 - Vector2(0, Kit.px(24)), Vector2(w, h))


func _place() -> void:
	if _id == "" or _text == null: return
	var w := minf(Kit.px(520 if Rumours.paper(_id).kind == "note" else 430), size.x - Kit.px(40))
	_text.size.x = w - Kit.px(96)
	_text.size.y = _text.get_minimum_size().y
	var r := _sheet()
	_text.position = r.position + Vector2(Kit.px(48), Kit.px(48))
	_keep.reset_size()
	_keep.position = Vector2(size.x / 2 - _keep.size.x / 2, r.end.y + Kit.px(18))


func _process(_dt: float) -> void:
	if not visible: return
	_place()
	queue_redraw()


func close() -> void:
	if not visible: return
	hide()
	Run.mode = "play"
	Run.quiet = false
	Gossip.taken(_id)
	Rumours.read_paper(_id)
	Sound.play("ui_back")


func _unhandled_input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("interact"): close()
	get_viewport().set_input_as_handled()


## The sheet, with uneven edges, two folds and a stain, the same each time for the same paper.
func _draw() -> void:
	if _id == "": return
	draw_rect(Rect2(Vector2.ZERO, size), Color(.02, .016, .047, .62))
	var r := _sheet()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(_id)
	var pts := PackedVector2Array()
	for e in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
		var n := 14
		for i in n:
			var d: Vector2 = (e[1] - e[0]).normalized().orthogonal()
			pts.append(e[0].lerp(e[1], i / float(n)) + d * rng.randf_range(-2.4, 2.4))
	var shade := PackedVector2Array()
	for p in pts: shade.append(p + Vector2(4, 9))
	draw_colored_polygon(shade, Color(0, 0, 0, .45))
	draw_colored_polygon(pts, Color("#efe3c2"))
	var st := Vector2(rng.randf_range(r.position.x + r.size.x * .6, r.end.x - Kit.px(60)), rng.randf_range(r.position.y + r.size.y * .55, r.end.y - Kit.px(50)))
	draw_circle(st, Kit.px(34), Color("#c9a86a", .16), true, -1, true)
	draw_arc(st, Kit.px(34), .4, 5.4, 40, Color("#a9803f", .3), Kit.px(2), true)
	for k in [.34, .67]:
		var y: float = r.position.y + r.size.y * k
		draw_line(Vector2(r.position.x + 3, y), Vector2(r.end.x - 3, y), Color("#b79f6c", .5), 1.4, true)
		draw_line(Vector2(r.position.x + 3, y + 1.6), Vector2(r.end.x - 3, y + 1.6), Color("#fff8e2", .7), 1.4, true)
	pts.append(pts[0])
	draw_polyline(pts, Color("#6a5232"), 1.8, true)
	if Rumours.paper(_id).kind == "notice":
		var c := Vector2(size.x / 2, r.position.y + Kit.px(20))
		draw_circle(c + Vector2(1, 3), Kit.px(6), Color(0, 0, 0, .35), true, -1, true)
		draw_circle(c, Kit.px(6), Color("#4a4a55"), true, -1, true)
		draw_circle(c - Vector2.ONE * Kit.px(1.6), Kit.px(2), Color("#9a9aa8"), true, -1, true)

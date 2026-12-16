class_name DialogBox
extends Control
## Talking to someone (talkView in ui.ts): a portrait with their initial, a name plate, what they say, and your
## answers as buttons. Number keys pick an answer; with a controller, focus starts on the first one. The game waits.

var _npc := ""
var _portrait: Control
var _plate_name: Label
var _plate_role: Label
var _text: Label
var _opts: HFlowContainer
var _c := Color("#b9a8ff")
var _initial := ""


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.anchor_left = .5
	row.anchor_right = .5
	row.anchor_top = 1
	row.anchor_bottom = 1
	row.offset_left = -380
	row.offset_right = 380
	row.offset_bottom = -36
	row.grow_vertical = GROW_DIRECTION_BEGIN
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", -18)
	add_child(row)

	_portrait = Control.new()
	_portrait.custom_minimum_size = Vector2(96, 120)
	_portrait.z_index = 1
	_portrait.draw.connect(_draw_portrait)
	row.add_child(_portrait)

	var box := PanelContainer.new()
	box.size_flags_horizontal = SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Look.PANEL
	sb.border_color = Look.BRASS
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 40
	sb.content_margin_right = 22
	sb.content_margin_top = 30
	sb.content_margin_bottom = 18
	sb.shadow_color = Color(0, 0, 0, .6)
	sb.shadow_size = 18
	box.add_theme_stylebox_override("panel", sb)
	row.add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	box.add_child(col)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", 18)
	_text.custom_minimum_size.x = 560
	col.add_child(_text)
	_opts = HFlowContainer.new()
	_opts.add_theme_constant_override("h_separation", 8)
	_opts.add_theme_constant_override("v_separation", 8)
	col.add_child(_opts)

	# the name plate sits on the box's top edge
	var plate := PanelContainer.new()
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color("#1f1a3d")
	ps.border_color = Look.BRASS
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(6)
	ps.content_margin_left = 14
	ps.content_margin_right = 14
	ps.content_margin_top = 3
	ps.content_margin_bottom = 3
	plate.add_theme_stylebox_override("panel", ps)
	add_child(plate)
	_box = box
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 8)
	plate.add_child(ph)
	_plate_name = Label.new()
	_plate_name.add_theme_font_override("font", Look.TITLE)
	_plate_name.add_theme_font_size_override("font_size", 16)
	_plate_name.add_theme_color_override("font_color", Look.GOLD)
	ph.add_child(_plate_name)
	_plate_role = Label.new()
	_plate_role.add_theme_color_override("font_color", Look.MUT)
	_plate_role.add_theme_font_size_override("font_size", 13)
	ph.add_child(_plate_role)
	_plate = plate
	hide()


var _plate: PanelContainer
var _box: Control


## The plate sits on the box's top edge; the box sizes itself to the text, so it follows it.
func _process(_dt: float) -> void:
	if visible: _plate.global_position = _box.global_position + Vector2(36, -16)


func open(npc: String) -> void:
	_npc = npc
	Run.mode = "menu"
	show()
	_show()


func close() -> void:
	hide()
	_npc = ""
	Run.mode = "play"


func _show() -> void:
	var d := Quests.talk(_npc, close, _show)
	if not visible: return
	_c = Color(d.c)
	_initial = String(d.name).left(1)
	_plate_name.text = d.name
	_plate_role.text = d.role
	_plate_role.visible = not String(d.name).to_lower().contains(String(d.role).to_lower())
	_text.text = d.text
	for b in _opts.get_children(): b.queue_free()
	var first: Button = null
	for i in d.options.size():
		var o: Dictionary = d.options[i]
		var b := Button.new()
		b.text = ("%d  " % (i + 1) if Controls.device == Controls.Device.KEYBOARD else "") + o.label
		b.pressed.connect(func(): o.fn.call())
		_opts.add_child(b)
		if first == null: first = b
	_portrait.queue_redraw()
	if first: first.grab_focus.call_deferred()


func _draw_portrait() -> void:
	var p := _portrait
	var c := Vector2(48, 48)
	p.draw_circle(c, 62, Color(_c, .18))
	for k in 8:
		var f := 1.0 - k / 8.0
		p.draw_circle(c + Vector2(-8, -10) * (1 - f), 48 * f, _c.lerp(Color.WHITE, .6 * (1 - f)))
	p.draw_arc(c, 48, 0, TAU, 48, Look.BRASS, 3, true)
	Ink.draw(p, Look.TITLE, 40, _initial, c, Color("#17132e"))


func _unhandled_input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("book"):
		close()
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode <= KEY_9:
		var i: int = e.keycode - KEY_1
		var bs := _opts.get_children().filter(func(b): return not b.is_queued_for_deletion())
		if i < bs.size():
			bs[i].pressed.emit()
			get_viewport().set_input_as_handled()

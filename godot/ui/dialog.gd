class_name DialogBox
extends Control
## Talking to someone (v0.64, the owner's choice B, "two sides"): the world dims behind a vignette and the HUD and the
## world's text hide; whoever you talk to stands at the left, seen from the front (their portrait from the
## Cartographer, assets/people/portraits), and your mage at the right. A wide box along the bottom holds their name
## plate, what they say (it writes itself quickly; a key or a click shows it whole) and your answers as buttons.
## While they speak your mage waits in the shade; once they have said it, it is your turn and your mage lights up.
## Number keys pick an answer; with a controller, focus starts on the first one. The game waits.

const SLIDE := .22  # seconds for the portraits to come in
const WRITE := 90.0  # letters a second

var _npc := ""
var _theirs: TextureRect
var _mine: TextureRect
var _medal: Control  # someone with no portrait: the old medallion with their initial
var _dim: TextureRect
var _box: PanelContainer
var _plate: PanelContainer
var _plate_name: Label
var _plate_role: Label
var _text: Label
var _opts: HFlowContainer
var _c := Color("#b9a8ff")
var _initial := ""
var _slide := 0.0
var _quieted := false
var _turn := false
static var _tex := {}


## A portrait, cropped to the figure; null when there is none.
static func portrait(id: String) -> Texture2D:
	if not _tex.has(id):
		var path := "res://assets/people/portraits/%s.png" % id
		var t: Texture2D = null
		if ResourceLoader.exists(path):
			var img: Image = load(path).get_image()
			t = ImageTexture.create_from_image(img.get_region(img.get_used_rect()))
		_tex[id] = t
	return _tex[id]


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

	# the world dims, darker at the edges
	_dim = TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(.5, .4)
	g.fill_to = Vector2(1.15, 1.1)
	var gr := Gradient.new()
	gr.set_color(0, Color(.03, .02, .07, .45))
	gr.set_color(1, Color(.03, .02, .07, .8))
	g.gradient = gr
	_dim.texture = g
	_dim.stretch_mode = TextureRect.STRETCH_SCALE
	_dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_dim.mouse_filter = MOUSE_FILTER_STOP  # the world can't be clicked through it
	_dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _finish())
	add_child(_dim)

	for side in 2:
		var r := TextureRect.new()
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		r.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(r)
		if side == 0: _theirs = r
		else: _mine = r
	_medal = Control.new()
	_medal.mouse_filter = MOUSE_FILTER_IGNORE
	_medal.draw.connect(_draw_medal)
	add_child(_medal)

	_box = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Look.PANEL
	sb.border_color = Look.BRASS
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = Kit.px(44)
	sb.content_margin_right = Kit.px(40)
	sb.content_margin_top = Kit.px(40)
	sb.content_margin_bottom = Kit.px(24)
	sb.shadow_color = Color(0, 0, 0, .6)
	sb.shadow_size = 22
	_box.add_theme_stylebox_override("panel", sb)
	_box.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _finish())
	add_child(_box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", roundi(Kit.px(20)))
	_box.add_child(col)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", roundi(Kit.px(25)))
	_text.add_theme_constant_override("line_spacing", roundi(Kit.px(4)))
	_text.custom_minimum_size.y = Kit.px(70)
	col.add_child(_text)
	_opts = HFlowContainer.new()
	_opts.add_theme_constant_override("h_separation", roundi(Kit.px(14)))
	_opts.add_theme_constant_override("v_separation", roundi(Kit.px(10)))
	col.add_child(_opts)

	# the name plate sits on the box's top edge
	_plate = PanelContainer.new()
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color("#0d0b1c")
	ps.border_color = Look.BRASS
	ps.set_border_width_all(2)
	ps.set_corner_radius_all(8)
	ps.content_margin_left = Kit.px(22)
	ps.content_margin_right = Kit.px(22)
	ps.content_margin_top = Kit.px(5)
	ps.content_margin_bottom = Kit.px(4)
	_plate.add_theme_stylebox_override("panel", ps)
	add_child(_plate)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", roundi(Kit.px(12)))
	ph.alignment = BoxContainer.ALIGNMENT_CENTER
	_plate.add_child(ph)
	_plate_name = Label.new()
	_plate_name.add_theme_font_override("font", Look.TITLE)
	_plate_name.add_theme_font_size_override("font_size", roundi(Kit.px(24)))
	_plate_name.add_theme_color_override("font_color", Look.GOLD)
	ph.add_child(_plate_name)
	_plate_role = Label.new()
	_plate_role.add_theme_color_override("font_color", Look.MUT)
	_plate_role.add_theme_font_size_override("font_size", roundi(Kit.px(17)))
	ph.add_child(_plate_role)
	hide()


func _process(dt: float) -> void:
	if not visible: return
	_slide = minf(1, _slide + dt / SLIDE)
	var k := 1.0 - pow(1.0 - _slide, 3)  # eases in
	var W := size.x
	var H := size.y
	var ph := minf(Kit.px(400), H * .5)
	# theirs at the left, yours at the right, a little smaller; both stand on the bottom edge
	var pos := [[_theirs, ph, Kit.px(40), false], [_mine, ph * .85, Kit.px(40), true]]
	for p in pos:
		var r: TextureRect = p[0]
		if r.texture == null: continue
		var h: float = p[1]
		var w: float = h * r.texture.get_width() / r.texture.get_height()
		r.size = Vector2(w, h)
		var x: float = W - p[2] - w if p[3] else p[2]
		r.position = Vector2(x + (1 - k) * (w + p[2]) * (1 if p[3] else -1), H - h)
	_medal.size = Vector2(Kit.px(180), Kit.px(180))
	_medal.position = Vector2(Kit.px(110) - (1 - k) * Kit.px(300), H - Kit.px(400))
	_medal.visible = _theirs.texture == null
	# the box between them
	var left := Kit.px(360)
	var right := W - Kit.px(330)
	_box.size = Vector2(right - left, 0)
	_box.reset_size()
	_box.size.x = right - left
	_box.custom_minimum_size = Vector2(right - left, Kit.px(230))
	_box.position = Vector2(left, H - Kit.px(34) - _box.size.y)
	_plate.position = _box.position + Vector2(Kit.px(34), -_plate.size.y / 2 - Kit.px(6))
	# they speak while their words are still being written; then it is your turn
	var talking := _text.visible_ratio < 1
	if talking: _text.visible_characters = mini(_text.get_total_character_count(), _text.visible_characters + maxi(1, roundi(WRITE * dt)))
	var lit := Color.WHITE
	var shade := Color(.42, .4, .5)
	_theirs.modulate = _theirs.modulate.lerp(lit if talking else Color(.85, .84, .9), minf(1, dt * 8))
	_mine.modulate = _mine.modulate.lerp(shade if talking else lit, minf(1, dt * 8))
	# answers wait until they have said it (a key or a click shows it whole)
	_opts.modulate.a = .35 if talking else 1.0
	var was := _turn
	_turn = not talking
	for b in _opts.get_children(): b.disabled = talking
	# your turn: focus on the first answer (a controller starts there)
	if _turn and not was:
		var bs := _opts.get_children().filter(func(b): return not b.is_queued_for_deletion())
		if not bs.is_empty(): bs[0].grab_focus()


func open(npc: String) -> void:
	_npc = npc
	Run.mode = "menu"
	_quieted = not Run.quiet
	Run.quiet = true
	_slide = 0.0
	_mine.texture = portrait(Run.P.sprite_name() if Run.P != null else "mage-purple")
	_mine.modulate = Color(.42, .4, .5)
	show()
	_show()


func close() -> void:
	hide()
	_npc = ""
	Run.brannoc_down = false
	if _quieted: Run.quiet = false
	_quieted = false
	Run.mode = "play"


func _show() -> void:
	var own := Run.dialog_next.is_empty()      # (not a talk already begun)
	var d := Quests.talk(_npc, close, _show)
	if own: d = Coach.talk(_npc, Treasures.talk(_npc, Purse.talk(_npc, RimeSecrets.more(_npc, d, close, _show), close, _show), close, _show), close, _show)
	if not visible: return
	People.hear(d.text)
	Rumours.hear(_npc, d.text)
	_c = Color(d.c)
	_initial = String(d.name).left(1)
	_theirs.texture = portrait(d.get("portrait", _npc))
	_plate_name.text = d.name
	_plate_role.text = d.role
	_plate_role.visible = not String(d.name).to_lower().contains(String(d.role).to_lower())
	_text.text = d.text
	_text.visible_characters = 0
	_turn = false
	for b in _opts.get_children(): b.queue_free()
	var first: Button = null
	for i in d.options.size():
		var o: Dictionary = d.options[i]
		var b := Button.new()
		b.text = ("%d  " % (i + 1) if Controls.device == Controls.Device.KEYBOARD else "") + o.label
		b.add_theme_font_size_override("font_size", roundi(Kit.px(20)))
		b.custom_minimum_size = Vector2(Kit.px(150), Kit.px(52))
		b.disabled = true  # until their words are said
		b.pressed.connect(func(): o.fn.call())
		_opts.add_child(b)
		if first == null: first = b
	_medal.queue_redraw()


## Show the words whole at once.
func _finish() -> void: _text.visible_ratio = 1.0


func _draw_medal() -> void:
	var p := _medal
	var c := p.size / 2
	var r := p.size.x * .4
	if r < 4: return  # not laid out yet (a font of size 0 is an error)
	p.draw_circle(c, r * 1.25, Color(_c, .18))
	for k in 8:
		var f := 1.0 - k / 8.0
		p.draw_circle(c + Vector2(-8, -10) * (1 - f), r * f, _c.lerp(Color.WHITE, .6 * (1 - f)))
	p.draw_arc(c, r, 0, TAU, 48, Look.BRASS, 3, true)
	Ink.draw(p, Look.TITLE, roundi(r * .8), _initial, c, Color("#17132e"))


func _unhandled_input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("book"):
		close()
		get_viewport().set_input_as_handled()
	elif _text.visible_ratio < 1 and _slide >= 1 and (e.is_action_pressed("interact") or e.is_action_pressed("ui_accept")):
		# (not the very key that opened the talk)
		_finish()
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode <= KEY_9:
		get_viewport().set_input_as_handled()
		if _text.visible_ratio < 1: return _finish()
		var i: int = e.keycode - KEY_1
		var bs := _opts.get_children().filter(func(b): return not b.is_queued_for_deletion())
		if i < bs.size():
			bs[i].pressed.emit()
			get_viewport().set_input_as_handled()

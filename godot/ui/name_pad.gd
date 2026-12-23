class_name NamePad
extends Control
## Naming something (v0.105): a line to write on, Save, Cancel and, for a spell, its first name back. With a controller
## there are keys on the screen too: X deletes, Y is a space, the shoulders change between capitals and small letters.

static var me: NamePad

const PAD_DEL := JOY_BUTTON_X
const PAD_SPACE := JOY_BUTTON_Y

var line: LineEdit
var _title := ""
var _first := ""
var _done := Callable()
var _caps := true
var _keys: Array = []     # rows of buttons, for the focus
var _letters: Array[Button] = []


func _ready() -> void:
	me = self
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	draw.connect(func(): draw_rect(Rect2(Vector2.ZERO, size), Color(.02, .015, .05, .72)))
	Controls.device_changed.connect(func(_d): if visible: _build(line.text))
	hide()


static func T(s: String) -> String: return TranslationServer.translate(s)


## done gets the name, or null if you changed your mind. first: its first name, or "" if it has none.
func ask(what: String, now: String, first: String, done: Callable) -> void:
	_title = what
	_first = first
	_done = done
	_caps = now == ""
	show()
	_build(now)
	line.select_all()


func _end(s: Variant) -> void:
	if not visible: return
	hide()
	Kit.clear(self)
	_done.call(s)


func _build(now: String) -> void:
	Kit.clear(self)
	_keys.clear()
	_letters.clear()
	var pad := Controls.device == Controls.Device.PAD
	var mid := CenterContainer.new()
	mid.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mid.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(mid)
	var p := Kit.panel(620)
	mid.add_child(p)
	var v := Kit.vbox(14)
	p.add_child(v)
	v.add_child(Kit.panel_title(T(_title)))
	line = LineEdit.new()
	line.max_length = SpellData.MAX
	line.text = now
	line.alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_font_override("font", Look.TITLE)
	line.add_theme_font_size_override("font_size", Kit.fs(30))
	line.add_theme_color_override("font_color", Look.GOLD)
	line.add_theme_stylebox_override("normal", Kit.box(Color("#0e0c1e"), Look.BRASS, 8, 1, Vector4(12, 10, 12, 10)))
	line.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 8, 2, Vector4(12, 10, 12, 10)))
	line.text_submitted.connect(func(_s): _end(line.text))
	line.caret_blink = true
	line.caret_force_displayed = pad
	if pad: line.focus_mode = FOCUS_NONE
	v.add_child(line)
	if pad: _board(v)
	var row := Kit.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var last: Array = []
	if _first != "": last.append(Kit.button(T(SpellData.ORIGINAL), func(): _put(_first)))
	last.append(Kit.button(T(SpellData.CANCEL), func(): _end(null)))
	last.append(Kit.button(T(SpellData.SAVE), func(): _end(line.text), "primary"))
	for b in last: row.add_child(b)
	v.add_child(row)
	_keys.append(last)
	_wire()
	line.caret_column = now.length()
	if pad: _keys[1][0].grab_focus.call_deferred()
	else: line.grab_focus.call_deferred()


func _put(s: String) -> void:
	line.text = s
	line.caret_column = s.length()


func _board(v: VBoxContainer) -> void:
	for r in SpellData.KEYS:
		var row := Kit.hbox(5)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var ks: Array = []
		for ch in r:
			var b := Kit.button(ch, Callable(), "btn", 18)
			b.custom_minimum_size = Vector2(Kit.px(50), Kit.px(42))
			b.set_meta("ch", ch)
			b.pressed.connect(func(): _type(b.text))
			row.add_child(b)
			ks.append(b)
			_letters.append(b)
		v.add_child(row)
		_keys.append(ks)
	var under := Kit.hbox(8)
	under.alignment = BoxContainer.ALIGNMENT_CENTER
	var ks2: Array = [Kit.button("LB / RB   Aa", func(): _shift(not _caps), "btn", 14),
		Kit.button("Y   " + T(SpellData.SPACE), func(): _type(" "), "btn", 14), Kit.button("X   ←", _del, "btn", 14)]
	for b in ks2:
		b.custom_minimum_size = Vector2(Kit.px(160), Kit.px(40))
		under.add_child(b)
	v.add_child(under)
	_keys.append(ks2)
	_shift(_caps)


func _shift(on: bool) -> void:
	_caps = on
	for b in _letters: b.text = String(b.get_meta("ch")).to_upper() if on else b.get_meta("ch")


## The first letter typed over a name that is all selected starts afresh, as with a keyboard.
func _type(ch: String) -> void:
	if line.has_selection():
		line.text = ""
		line.deselect()
	if line.text.length() < SpellData.MAX: _put(line.text + ch)
	if _caps and ch != " ": _shift(false)


func _del() -> void:
	if line.has_selection():
		line.deselect()
		_put("")
	else: _put(line.text.left(-1))
	if line.text == "": _shift(true)


## The focus goes round these buttons only, up and down to the one nearest in place.
func _wire() -> void:
	for r in _keys.size():
		var row: Array = _keys[r]
		for i in row.size():
			var b: Button = row[i]
			b.set_focus_neighbor(SIDE_LEFT, row[(i - 1 + row.size()) % row.size()].get_path())
			b.set_focus_neighbor(SIDE_RIGHT, row[(i + 1) % row.size()].get_path())
			for d in [-1, 1]:
				var o: Array = _keys[(r + d + _keys.size()) % _keys.size()]
				var j := clampi(floori((i + .5) / row.size() * o.size()), 0, o.size() - 1)
				b.set_focus_neighbor(SIDE_TOP if d < 0 else SIDE_BOTTOM, o[j].get_path())
	if Controls.device == Controls.Device.PAD: return
	# with a keyboard, the line is the row above
	for b in _keys[-1]:
		b.set_focus_neighbor(SIDE_TOP, line.get_path())
		b.set_focus_neighbor(SIDE_BOTTOM, line.get_path())
	for side in [SIDE_TOP, SIDE_BOTTOM]: line.set_focus_neighbor(side, _keys[-1][-1].get_path())
	var round: Array = [line] + _keys[-1]
	for i in round.size():
		round[i].focus_next = round[(i + 1) % round.size()].get_path()
		round[i].focus_previous = round[(i - 1 + round.size()) % round.size()].get_path()


func _input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("ui_cancel"):
		accept_event()
		_end(null)
	elif e is InputEventJoypadButton and e.button_index in [PAD_DEL, PAD_SPACE, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_START]:
		accept_event()
		if not e.pressed: return
		match e.button_index:
			PAD_DEL: _del()
			PAD_SPACE: _type(" ")
			JOY_BUTTON_START: _end(line.text)
			_: _shift(not _caps)


func _unhandled_input(_e: InputEvent) -> void:
	if visible: accept_event()

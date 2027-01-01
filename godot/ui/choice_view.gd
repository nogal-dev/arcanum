class_name ChoiceView
extends Control
## Somebody says something to you and waits for your answer (v0.206): two things you can do, with the world held still for as long as you need. Whole with the
## stick, with the keyboard alone (WASD too) or with the mouse. Moving only chooses, and there is no way out but to answer.

static var me: ChoiceView
var _who := ""
var _text := ""
var _take: Callable
var _btns: Array[Button] = []
var at := 0
var _tilted := true
var _lines: PackedStringArray = []


func _ready() -> void:
	me = self
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	draw.connect(_paint)
	hide()


static func up() -> bool: return me != null and me.visible


## take: gets which one it was (0, 1).
func ask(who: String, text: String, options: Array, take: Callable) -> void:
	Conjure.eat()
	_who = who
	_text = text
	_take = take
	at = 0
	Kit.clear(self)
	_btns.clear()
	for i in options.size():
		var b := Kit.button(options[i], answer.bind(i), "gbtn", 16)
		b.focus_mode = FOCUS_NONE
		b.mouse_entered.connect(func(): at = i)
		add_child(b)
		_btns.append(b)
	# (a stick or a key still pushed from walking chooses nothing until it is let go)
	_tilted = true
	Run.mode = "menu"
	# (what they were saying is over: this is what they say now)
	Run.bubble = {}
	Sound.play("page")
	show()
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, .16)


func answer(i: int) -> void:
	if not visible: return
	hide()
	Run.mode = "play"
	# the click that answered casts nothing
	Run.eat_click = true
	Conjure.eat()
	Sound.play("ui_click", null, -6)
	_take.call(i)


func _process(_dt: float) -> void:
	if not visible: return
	queue_redraw()
	var v := Controls.move_vector()
	if v.length() < .3: v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v.length() > .55 and not _tilted:
		_tilted = true
		_go(1 if (v.x if absf(v.x) >= absf(v.y) else v.y) > 0 else -1)
	elif v.length() < .3: _tilted = false


func _go(by: int) -> void:
	var was := at
	at = clampi(at + by, 0, _btns.size() - 1)
	if at != was: Sound.play("ui_click", null, -8)


func _input(e: InputEvent) -> void:
	if not visible or e is InputEventMouse: return
	if (e.is_action_pressed("ui_accept") or e.is_action_pressed("interact")) and not e.is_echo(): answer(at)
	get_viewport().set_input_as_handled()


func _paint() -> void:
	var w := minf(Kit.px(560), size.x - Kit.px(40))
	var f := Look.BODY
	var fs := Kit.fs(20)
	_lines = []
	var line := ""
	for word in _text.split(" "):
		var longer := (line + " " + word).strip_edges()
		if line != "" and f.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - Kit.px(44):
			_lines.append(line)
			line = word
		else: line = longer
	_lines.append(line)
	var lh := Kit.px(27)
	var h := Kit.px(104) + lh * _lines.size()
	var r := Rect2(size.x / 2 - w / 2, size.y - h - Kit.px(118), w, h)
	draw_style_box(Kit.box(Color("#15112af2"), Look.GOLD, 10, 1), r)
	var c := size.x / 2
	Look.wtext(self, Look.BODY_BOLD, Kit.fs(16), _who, Vector2(c, r.position.y + Kit.px(26)), Look.GOLD)
	for i in _lines.size(): Look.wtext(self, f, fs, _lines[i], Vector2(c, r.position.y + Kit.px(52) + lh * i), Color("#f3ecd8"))
	var gap := Kit.px(18)
	var all := gap * (_btns.size() - 1)
	for b in _btns:
		b.reset_size()
		all += b.size.x
	var x := c - all / 2
	for b in _btns:
		b.position = Vector2(x, r.end.y - b.size.y - Kit.px(14))
		x += b.size.x + gap
	if at < _btns.size(): draw_style_box(Kit.box(Color(0, 0, 0, 0), Look.GOLD, 8, 2), Rect2(_btns[at].position, _btns[at].size).grow(Kit.px(4)))

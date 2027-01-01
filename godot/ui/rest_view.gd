class_name RestView
extends Control
## What you can do while you rest (v0.197): a short row under the fire, with the world going on behind. Whole with the stick, with the keyboard
## alone or with the mouse (the owner's rule). Moving only chooses; getting up is a choice of its own, or the back button.

static var me: RestView
## Each: [its name, why not ("" if you can), what it does].
var _all: Array = []
var _btns: Array[Button] = []
var at := 0
var _tilted := false


func _ready() -> void:
	me = self
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	draw.connect(_paint)
	hide()


func _options() -> Array: return [
	[HearthData.WAIT, Daytime.bars(), func(): WaitView.me.ask()],
	[HearthData.UP, "", func(): Rest.rise()]]


func _process(_dt: float) -> void:
	var up: bool = Rest.on() and Hearth.camp.age > .25 and not Daytime.rushing()
	if up and not visible: _open()
	if not up:
		if visible: hide()
		return
	modulate.a = 1.0 if Run.mode == "play" and not Run.quiet else 0.0
	_all = _options()
	for i in _btns.size():
		_btns[i].disabled = _all[i][1] != ""
		_btns[i].mouse_filter = MOUSE_FILTER_STOP if Run.mode == "play" else MOUSE_FILTER_IGNORE
	_place()
	queue_redraw()
	if Run.mode != "play": return
	var v: Vector2 = Run.P.get_parent().test_input.get("move", Controls.move_vector()) if Run.P.get_parent() is GameWorld else Controls.move_vector()
	if v.length() < .3: v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v.length() > .55 and not _tilted:
		_tilted = true
		_go(1 if (v.x if absf(v.x) >= absf(v.y) else v.y) > 0 else -1)
	elif v.length() < .3: _tilted = false


func _open() -> void:
	Kit.clear(self)
	_btns.clear()
	_all = _options()
	for i in _all.size():
		var b := Kit.button(tr(_all[i][0]), _take.bind(i), "gbtn", 15)
		b.focus_mode = FOCUS_NONE
		b.mouse_entered.connect(func(): at = i)
		add_child(b)
		_btns.append(b)
	at = 0
	# (a stick still pushed from walking up to it chooses nothing until it is let go)
	_tilted = true
	show()


func _place() -> void:
	var gap := Kit.px(12)
	var w := gap * (_btns.size() - 1)
	for b in _btns:
		b.reset_size()
		w += b.size.x
	var c: Vector2 = Run.P.get_viewport().get_canvas_transform() * (Hearth.camp.p + Vector2(0, HearthData.RING + 18))
	var h := _btns[0].size.y
	var x := clampf(c.x - w / 2, Kit.px(12), maxf(Kit.px(12), size.x - w - Kit.px(12)))
	var y := clampf(c.y, Kit.px(12), size.y - h - Kit.px(130))
	for b in _btns:
		b.position = Vector2(x, y)
		x += b.size.x + gap


func _paint() -> void:
	if at >= _btns.size(): return
	var b := _btns[at]
	draw_style_box(Kit.box(Color(0, 0, 0, 0), Look.GOLD, 8, 2), Rect2(b.position, b.size).grow(Kit.px(4)))
	if _all[at][1] != "": Look.wtext(self, Look.BODY_BOLD, Kit.fs(13), tr(_all[at][1]), Vector2(b.position.x + b.size.x / 2, b.position.y + b.size.y + Kit.px(20)), Color("#ffb08a"))


func _go(by: int) -> void:
	var was := at
	at = clampi(at + by, 0, _btns.size() - 1)
	if at != was: Sound.play("ui_click", null, -8)


func _take(i: int) -> void:
	at = i
	_all = _options()
	if _all[i][1] != "":
		Sound.play("ui_back")
		return
	_all[i][2].call()


## (Main) While you rest, this has every key first. What it lets by: your potions, your belt and the book, unless it is the D-pad, which chooses.
func takes(e: InputEvent) -> bool:
	for a in ["ui_left", "ui_right", "ui_up", "ui_down"]: if e.is_action(a): return true
	if e.is_action_pressed("ui_cancel") or (e.is_action_pressed("conjure_back") and not e is InputEventMouseButton):
		Sound.play("ui_back")
		Rest.rise()
		return true
	if e.is_action_pressed("interact") or e.is_action_pressed("ui_accept"):
		if visible and not e.is_echo(): _take(at)
		return true
	for a in ["drink_life", "drink_mana", "belt", "book", "book_open", "book_spells", "book_self", "book_journal", "debug"]: if e.is_action_pressed(a): return false
	return true

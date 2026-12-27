class_name SpellBirth
extends Control
## Making a spell (v0.105, the owner's idea): the rune of its element and the rune of its form shine in the air, meet,
## and out comes the spell, with "You have learned" and its name under it, which you can change there and then. Any
## button skips to the end.

const DISC := 40.0
const FAR := 150.0

var t := -1.0          # seconds since it began, -1 with none
var _el := ""
var _form := ""
var _c := Color.WHITE
var _done := Callable()
var _soft: GradientTexture2D
var _foot: VBoxContainer
var _name: Label
var _btns: Array[Button] = []


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_soft = GradientTexture2D.new()
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_soft.width = 128
	_soft.height = 128
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0, .35, 1])
	g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .4), Color(1, 1, 1, 0)])
	_soft.gradient = g
	hide()


static func meet_at() -> float: return SpellData.COME + SpellData.HANG + SpellData.MEET
static func end_at() -> float: return meet_at() + SpellData.POP


func open(el: String, form: String, done: Callable) -> void:
	_el = el
	_form = form
	_c = Magic.color(el)
	_done = done
	t = 0.0
	Spellbook.make(el, form)
	Kit.clear(self)
	_btns.clear()
	_foot = Kit.vbox(6)
	_foot.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_foot.anchor_top = .59
	_foot.modulate.a = 0
	add_child(_foot)
	_foot.add_child(_line(Kit.label(Spellbook.T(SpellData.LEARNED), 19, Look.MUT, Look.BODY_ITALIC)))
	_name = _line(Kit.label("", 44, _c.lerp(Color.WHITE, .35), Look.TITLE))
	_foot.add_child(_name)
	_foot.add_child(_line(Kit.label(Spellbook.plain(el, form), 17, Look.MUT)))
	_foot.add_child(Kit.gap(16))
	var row := Kit.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for b in [Kit.button(Spellbook.T(SpellData.RENAME), _rename, "btn", 17), Kit.button(Spellbook.T(SpellData.GO_ON), close, "primary", 17)]:
		b.set_meta("key", "birth:%d" % _btns.size())
		row.add_child(b)
		_btns.append(b)
	_foot.add_child(row)
	_named()
	show()
	# the focus stays on these two (the book is still there behind)
	for b in _btns:
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: b.set_focus_neighbor(side, b.get_path())
	_btns[0].set_focus_neighbor(SIDE_RIGHT, _btns[1].get_path())
	_btns[1].set_focus_neighbor(SIDE_LEFT, _btns[0].get_path())
	for i in 2:
		_btns[i].focus_next = _btns[1 - i].get_path()
		_btns[i].focus_previous = _btns[1 - i].get_path()
		_btns[i].disabled = true
	var f := get_viewport().gui_get_focus_owner()
	if f: f.release_focus()
	Sound.play("waystone")


func _line(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _named() -> void: _name.text = Spellbook.title(_el, _form)


func ready_now() -> bool: return t >= end_at()


func _rename() -> void:
	NamePad.me.ask(SpellData.ASK, Spellbook.title(_el, _form), Spellbook.first(_el, _form), func(s):
		if s != null: Spellbook.rename(_el, _form, s)
		_named()
		_btns[1].grab_focus())


func close() -> void:
	if t < 0: return
	t = -1.0
	hide()
	Kit.clear(self)
	_btns.clear()
	if _done.is_valid(): _done.call()


func _process(dt: float) -> void:
	if t < 0: return
	var was := t
	t += dt
	if was < meet_at() and t >= meet_at(): Sound.play("learn")
	if was < end_at() and t >= end_at():
		for b in _btns: b.disabled = false
		_btns[1].grab_focus()
	_foot.modulate.a = clampf((t - meet_at() - SpellData.POP * .5) / .35, 0, 1)
	queue_redraw()


## While the runes are still coming, any button goes to the end; nothing gets through to the book behind.
func _input(e: InputEvent) -> void:
	if t < 0 or NamePad.me.visible: return
	var press: bool = e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton)
	if not ready_now():
		if press:
			if t < meet_at(): Sound.play("learn")
			t = maxf(t, end_at() - .01)
		if press or e is InputEventKey or e is InputEventJoypadButton: accept_event()
	elif e.is_action_pressed("ui_cancel"):
		accept_event()
		close()


func _unhandled_input(_e: InputEvent) -> void:
	if t >= 0: accept_event()


# ---------- what is seen ----------
func _draw() -> void:
	if t < 0: return
	draw_rect(Rect2(Vector2.ZERO, size), Color(.035, .03, .075, .97 * minf(1, t / .3)))
	var at := Vector2(size.x / 2, size.y * .36)
	var meet := clampf((t - SpellData.COME - SpellData.HANG) / SpellData.MEET, 0, 1)
	var out := t - meet_at()
	_circle(at, clampf(t / 1.2, 0, 1), out)
	if out < 0:
		var near := minf(1, t / SpellData.COME) * (.35 + .65 * meet)
		_glow(at, 190 * near, Color(_c, .3 * near))
		# where they have just been, then them
		if meet > 0:
			for i in range(26, 0, -1): _pair(at, clampf(meet - i * .011, 0, 1), 1 - i / 27.0, false)
		_pair(at, meet, 1.0, true)
		_dust(at, near)
	else: _spell(at, out)


func _glow(at: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(_soft, Rect2(at - Vector2.ONE * r, Vector2.ONE * r * 2), false, c)


## A fine circle turning behind: the page's own magic.
func _circle(at: Vector2, k: float, out: float) -> void:
	var a := .28 * k + (.4 * maxf(0, 1 - out * 1.5) if out >= 0 else 0.0)
	var c := Color(_c.lerp(Look.BRASS, .4), a)
	draw_arc(at, 118, -PI / 2, -PI / 2 + TAU * k, 96, c, 1.5, true)
	draw_arc(at, 108, -PI / 2, -PI / 2 - TAU * k, 96, c, 1, true)
	for j in 2:
		var tri := PackedVector2Array()
		for i in 4: tri.append(at + Vector2.from_angle(t * .12 + j * PI / 3 + i * TAU / 3) * 108 * k)
		draw_polyline(tri, Color(c, c.a * .6), 1, true)


## The two runes, m of the way to each other: they turn round one another as they close in.
func _pair(at: Vector2, m: float, a: float, whole: bool) -> void:
	var come := minf(1, t / SpellData.COME)
	come = 1 - pow(1 - come, 3)
	var k := m * m * (3 - 2 * m)
	var turn := k * k * TAU * 1.25
	var r := FAR * (1 - pow(m, 2.2)) + 70 * (1 - come)
	var d := DISC * (1 - .3 * k)
	for i in 2:
		var p := at + Vector2.from_angle(turn + (PI if i == 0 else 0.0)) * r + Vector2(0, sin(t * 2.6 + i * 2.1) * 5 * (1 - m) + 34 * (1 - come))
		var al := a * come
		if not whole:
			_glow(p, d * (.35 + .75 * a), Color(_c.lerp(Color.WHITE, .35 * i), .34 * a * a))
			continue
		var beat := .75 + .25 * sin(t * 5 + i)
		_glow(p, d * 2.4, Color(_c if i == 0 else _c.lerp(Color.WHITE, .5), .55 * al * beat))
		if i == 0:
			draw_circle(p, d, Color(_c, al), true, -1, true)
			Icons.draw(self, _el, p, d * 1.25, Color("#17132e", al))
		else:
			draw_circle(p, d, Color("#17132e", al), true, -1, true)
			draw_arc(p, d - 1, 0, TAU, 48, Color(_c.lerp(Color.WHITE, .35), al), 2.5, true)
			Icons.draw(self, _form, p, d * 1.25, Color(_c.lerp(Color.WHITE, .35), al))


## Specks of light drawn in from around.
func _dust(at: Vector2, k: float) -> void:
	for i in 34:
		var f := fposmod(t * (.35 + .2 * fmod(i * .37, 1)) + i * .618, 1.0)
		var p := at + Vector2.from_angle(i * 2.4 + f * 1.3) * lerpf(230, 20, f)
		draw_circle(p, 1.2 + fmod(i * .7, 1.3), Color(_c.lerp(Color.WHITE, .4), sin(f * PI) * .7 * k))


## They have met: a flash, a ring, and the spell.
func _spell(at: Vector2, out: float) -> void:
	var fl := maxf(0, 1 - out / .45)
	var ring := minf(1, out / .7)
	draw_arc(at, 40 + 240 * (1 - pow(1 - ring, 2)), 0, TAU, 96, Color(_c, (1 - ring) * .9), 6 * (1 - ring) + .5, true)
	for i in 18:
		var dir := Vector2.from_angle(i * TAU / 18 + .1)
		var far := 60 + (90 + 60 * fmod(i * .618, 1)) * (1 - pow(1 - ring, 3))
		draw_circle(at + dir * far, 2.6 * (1 - ring), Color(_c.lerp(Color.WHITE, .5), 1 - ring))
	_glow(at, 150 + 14 * sin(t * 2), Color(_c, .5))
	var p := minf(1, out / SpellData.POP)
	var s := 1 + 1.9 * pow(p - 1, 3) + .9 * pow(p - 1, 2) if p < 1 else 1.0  # a little past its size, and back
	s = maxf(.05, s)
	var h := 52.0 * s
	var box := Rect2(at - Vector2.ONE * h, Vector2.ONE * h * 2)
	Look.rrect(self, box, 18 * s, Color("#120f22"))
	Look.rrect(self, box, 18 * s, Color(_c, .16))
	Look.rrect_line(self, box, 18 * s, _c, 3)
	Icons.spell(self, _el, _form, at, h * 1.72)
	if fl > 0:
		_glow(at, 330 * (1.2 - fl * .4), Color(1, 1, 1, fl))

class_name NewMage
extends Control
## A new game (v0.110, the owner's idea: as an RPG begins): your mage, seen from the front, in a circle of runes, and
## four steps round them: race, looks, element and name. Nothing begins until you say so at the end, and until then
## you can go back and forth; what you pick is seen on your mage at once. The words are in data/start_data.gd.

signal begun(el: String)
signal left

const FRAME := Rect2i(340, 335, 600, 655)  # where the figure is in the Cartographer's portraits, for every race

var step := "race"
var el := ""            # the element picked, "" while you are looking
var _typed := false     # you wrote your own name: a race or a gender no longer rolls another
var _stage: Stage
var _side: Control      # what changes from step to step
var _keys: Control
var _was := ""
static var _fronts := {}


static func T(s: String) -> String: return TranslationServer.translate(s)


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_stage = Stage.new()
	_stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_stage)
	_side = Control.new()
	_side.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_side.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_side)
	Controls.device_changed.connect(func(_d): if visible: _build())
	resized.connect(func(): if visible: _build())
	hide()


## A new mage, from the first step.
func open() -> void:
	step = "race"
	el = ""
	_typed = false
	_was = ""
	if not Save.d.get("race"): Save.d.race = "human"
	if not Save.d.get("name"): Save.d.name = Names.mine(Save.d.race)
	show()
	_stage.snap()
	_build("race:" + Save.d.race)


func go(s: String) -> void:
	if s == step or not can(s): return
	step = s
	_build({"race": "race:" + str(Save.d.race), "look": "gender:" + Save.d.get("gender", "m"), "element": "first:" + (el if el != "" else "earth"), "name": "next"}[s])


## You can go to any step, but not past the element without one.
func can(s: String) -> bool: return s != "name" or el != ""


func next() -> void:
	if step == "name": begun.emit(el)
	else: go(StartData.ORDER[StartData.ORDER.find(step) + 1])


func back() -> void:
	if step == "race": left.emit()
	else: go(StartData.ORDER[StartData.ORDER.find(step) - 1])


func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree() or NamePad.me.visible: return
	if e.is_action_pressed("tab_next") and step != "name": next()
	elif e.is_action_pressed("tab_prev") and step != "race": back()
	elif e.is_action_pressed("ui_cancel") or e.is_action_pressed("book"): back()
	else: return
	accept_event()


# ---------- the page ----------
func _build(focus := "") -> void:
	if focus == "":
		var f := get_viewport().gui_get_focus_owner()
		focus = f.get_meta("key", "") if f else ""
	Kit.clear(_side)
	_stage.wide = step in ["element", "name"]
	_stage.plate = step != "element"
	_stage.el = el if step in ["element", "name"] else ""
	_stage.refresh()
	_side.add_child(_steps())
	_side.add_child(_foot())
	match step:
		"race":
			_panel(-650, 320, _races())
			_panel(300, 350, _race())
		"look":
			_panel(-650, 320, _looks())
			_panel(300, 350, _above())
		"element":
			_runes()
			_panel(130, 520, _element())
		"name": _panel(130, 520, _name())
	if _was != step:
		_was = step
		_side.modulate.a = 0
		create_tween().tween_property(_side, "modulate:a", 1.0, .22)
	_focus.call_deferred(focus)


func _focus(key: String) -> void:
	var bs := _side.find_children("*", "Button", true, false).filter(func(b): return not b.disabled)
	for want in [key, "next", "back"]:
		for b in bs:
			if b.get_meta("key", "") == want:
				b.grab_focus()
				return


## A dark panel at x (from the middle of the screen), as tall as what it holds, centred on your mage.
func _panel(x: float, w: float, inside: Control) -> void:
	var p := PanelContainer.new()
	var st := Kit.box(Color("#120f24", .9), Look.LINE, 12, 1, Vector4(22, 20, 22, 22))
	p.add_theme_stylebox_override("panel", st)
	p.custom_minimum_size.x = Kit.px(w)
	p.add_child(inside)
	_side.add_child(p)
	var put := func():
		p.size = Vector2(Kit.px(w), 0)
		p.position = Vector2(size.x / 2 + Kit.px(x), maxf(Kit.px(96), Stage.middle(size) - p.size.y / 2)).round()
	p.minimum_size_changed.connect(put)
	put.call()


## The four steps along the top, each its own way back.
func _steps() -> Control:
	var v := Kit.vbox(4)
	v.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	v.offset_top = Kit.px(24)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	var row := Kit.hbox(4)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(row)
	row.add_child(_prompt("tab_prev", step != "race"))
	for i in StartData.ORDER.size():
		var s: String = StartData.ORDER[i]
		if i > 0:
			var ln := Control.new()
			ln.custom_minimum_size = Vector2(Kit.px(44), 0)
			ln.draw.connect(func():
				var y := ln.size.y / 2
				ln.draw_line(Vector2(0, y), Vector2(ln.size.x, y), Color(Look.BRASS, .4), 1)
				ln.draw_colored_polygon(PackedVector2Array([Vector2(ln.size.x / 2, y - 3), Vector2(ln.size.x / 2 + 3, y), Vector2(ln.size.x / 2, y + 3), Vector2(ln.size.x / 2 - 3, y)]), Color(Look.BRASS, .8)))
			row.add_child(ln)
		var b := Button.new()
		b.text = T(StartData.STEPS[s])
		b.set_meta("key", "step:" + s)
		b.disabled = not can(s)
		for k in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(k, Kit.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 8, 0, Vector4(12, 6, 12, 6)))
		b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 8, 1, Vector4(12, 6, 12, 6)))
		b.add_theme_font_size_override("font_size", Kit.fs(22 if s == step else 18))
		for k in ["font_color", "font_focus_color"]: b.add_theme_color_override(k, Look.GOLD if s == step else Look.MUT)
		b.add_theme_color_override("font_hover_color", Look.GOLD if s == step else Look.INK)
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		b.pressed.connect(func(): Sound.play("ui_click"))
		b.pressed.connect(go.bind(s))
		row.add_child(b)
	row.add_child(_prompt("tab_next", step != "name" and (step != "element" or el != "")))
	return v


func _prompt(action: String, on: bool) -> Control:
	var k := Kit.kbd(Controls.prompt(action), 12)
	k.size_flags_vertical = SIZE_SHRINK_CENTER
	k.modulate.a = .8 if on else 0.0
	return k


func _foot() -> Control:
	var row := Kit.hbox(16)
	row.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	row.offset_top = -Kit.px(84)
	row.offset_bottom = -Kit.px(34)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = MOUSE_FILTER_IGNORE
	var b := Kit.button(T("Back"), back, "btn", 18)
	b.set_meta("key", "back")
	b.custom_minimum_size = Vector2(Kit.px(170), Kit.px(48))
	row.add_child(b)
	var last := step == "name"
	var stuck := step == "element" and el == ""
	var n := Kit.button(T(StartData.BEGIN if last else StartData.NOT_YET if stuck else StartData.NEXT), next, "primary" if not stuck else "btn", 20 if last else 18)
	n.set_meta("key", "next")
	n.disabled = stuck
	n.custom_minimum_size = Vector2(Kit.px(260), Kit.px(48))
	row.add_child(n)
	return row


# ---------- race ----------
func _races() -> Control:
	var v := Kit.vbox(8)
	v.add_child(_h(T("Choose your race")))
	for r in RaceData.RACE_IDS:
		var on: bool = Save.d.race == r
		var b := _card(on, Look.GOLD, 86)
		b.set_meta("key", "race:" + r)
		var face := TextureRect.new()
		face.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		face.texture = front(r, "purple" if not on else str(Save.d.get("robe", "purple")))
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(Kit.px(76), Kit.px(76))
		face.size_flags_vertical = SIZE_SHRINK_CENTER
		var row: HBoxContainer = b.get_child(0)
		row.add_child(face)
		var tv := Kit.vbox(0)
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_child(Kit.label(T(RaceData.RACES[r].name), 20, Look.GOLD if on else Look.INK, Look.TITLE))
		tv.add_child(Kit.label(T(RaceData.RACES[r].trait), 15, Color("#e8d9a8") if on else Look.MUT, Look.BODY_ITALIC))
		row.add_child(tv)
		_still(row)
		b.pressed.connect(func():
			if Save.d.race == r: return
			Save.d.race = r
			_roll()
			_stage.pop()
			_build("race:" + r))
		v.add_child(b)
	return v


func _race() -> Control:
	var r: String = Save.d.race
	var v := Kit.vbox(10)
	v.add_child(Kit.label(T(RaceData.RACES[r].name), 32, Look.GOLD, Look.TITLE))
	v.add_child(Kit.label(T(StartData.RACES[r].about), 17, Look.INK, null, true))
	v.add_child(Kit.gap(2))
	v.add_child(_h(T(RaceData.RACES[r].trait)))
	for d in StartData.RACES[r].does:
		var row := Kit.hbox(10)
		var good: bool = d[0] > 0
		var c := Color("#8fd694") if good else Color("#ff9d8f")
		var mark := Control.new()
		mark.custom_minimum_size = Vector2(Kit.px(14), Kit.px(22))
		mark.draw.connect(func():
			var o := Vector2(mark.size.x / 2, Kit.px(12))
			var s := Kit.px(5.5) * (-1 if good else 1)
			mark.draw_colored_polygon(PackedVector2Array([o + Vector2(-absf(s), -s * .6), o + Vector2(absf(s), -s * .6), o + Vector2(0, s * .8)]), c))
		row.add_child(mark)
		var l := Kit.label(T(d[1]), 17, c.lerp(Color.WHITE, .35), null, true)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(l)
		v.add_child(row)
	v.add_child(Kit.gap(4))
	v.add_child(Kit.label(T(StartData.FOR_GOOD), 15, Look.MUT, Look.BODY_ITALIC, true))
	return v


# ---------- looks ----------
func _looks() -> Control:
	var v := Kit.vbox(10)
	var g := Kit.hbox(8)
	for k in ["m", "f"]:
		var on: bool = Save.d.get("gender", "m") == k
		var b := _card(on, Look.GOLD, 46)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.set_meta("key", "gender:" + k)
		var row: HBoxContainer = b.get_child(0)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(Kit.label(T("A man" if k == "m" else "A woman"), 17, Look.GOLD if on else Look.INK, Look.BODY_BOLD))
		_still(row)
		b.pressed.connect(func():
			if Save.d.get("gender", "m") == k: return
			Save.d.gender = k
			_roll()
			_build("gender:" + k))
		g.add_child(b)
	v.add_child(g)
	v.add_child(_h(T("Robe")))
	v.add_child(_swatches("robe", Rules.ROBES.keys(), Save.d.get("robe", "purple")))
	v.add_child(_h(T("Your grimoire")))
	v.add_child(_swatches("leather", ["robe"] + Rules.ROBES.keys(), Save.d.get("leather", "robe")))
	v.add_child(_h(T("Grimoire hand")))
	var h := Kit.hbox(8)
	for k in ["left", "right"]:
		var on: bool = Save.d.get("book_side", "right") == k
		var b := _card(on, Look.GOLD, 42)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.set_meta("key", "hand:" + k)
		var row: HBoxContainer = b.get_child(0)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(Kit.label(T("Left hand" if k == "left" else "Right hand"), 16, Look.GOLD if on else Look.INK))
		_still(row)
		b.pressed.connect(func():
			Save.d.book_side = k
			_build("hand:" + k))
		h.add_child(b)
	v.add_child(h)
	return v


func _swatches(what: String, all: Array, cur: String) -> Control:
	var g := GridContainer.new()
	g.columns = 5 if all.size() > 8 else 4
	g.add_theme_constant_override("h_separation", roundi(Kit.px(8)))
	g.add_theme_constant_override("v_separation", roundi(Kit.px(8)))
	for k in all:
		var c := Color(Rules.ROBES[k if k != "robe" else Save.d.get("robe", "purple")])
		var on: bool = cur == k
		var b := Button.new()
		b.set_meta("key", what + ":" + k)
		b.tooltip_text = T("Match my robe" if k == "robe" else k.capitalize())
		b.custom_minimum_size = Vector2.ONE * Kit.px(46)
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		for s in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 24, 2))
		b.draw.connect(func():
			var o := b.size / 2
			var r := Kit.px(17)
			if on: b.draw_arc(o, r + Kit.px(4), 0, TAU, 40, Look.GOLD, 2, true)
			b.draw_circle(o, r + 1, Color("#07060f"), true, -1, true)
			b.draw_circle(o, r, c.lightened(.12 if b.is_hovered() else 0.0), true, -1, true)
			if k == "robe":
				# half and half: the same as what you wear
				b.draw_arc(o, r * .5, -PI / 2, PI / 2, 24, c.lightened(.35), r, true))
		b.pressed.connect(func():
			Sound.play("ui_click")
			Save.d[what] = k
			_build(what + ":" + k))
		g.add_child(b)
	return g


## You, as the world shows you.
func _above() -> Control:
	var v := Kit.vbox(8)
	var t := Kit.label(T(StartData.FROM_ABOVE), 17, Look.MUT, null, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var hold := Control.new()
	hold.custom_minimum_size = Vector2(0, Kit.px(270))
	hold.draw.connect(func():
		for i in 14: hold.draw_circle(hold.size / 2, Kit.px(150) * (1 - i / 14.0), Color("#6d7f52", .05)))
	var m := BookPages.MirrorMage.new()
	m.size = Vector2.ONE * Kit.px(250)
	hold.add_child(m)
	hold.resized.connect(func(): m.position = (hold.size - m.size) / 2)
	v.add_child(hold)
	v.add_child(Kit.label(T(StartData.LOOK_LATER), 15, Look.MUT, Look.BODY_ITALIC, true))
	return v


# ---------- element ----------
## The four runes, on the circle round your mage.
func _runes() -> void:
	var by := {}
	for e in StartData.AT:
		var b := Rune.new()
		b.el = e
		b.on = el == e
		b.set_meta("key", "first:" + e)
		by[e] = b
		_side.add_child(b)
		var at := func(): b.position = _stage.spot(StartData.AT[e]) - b.size / 2
		at.call()
		b.pressed.connect(func():
			if el == e: return
			el = e
			Sound.play("waystone")
			_build("first:" + e))
	# with a controller, each way leads to the rune that lies there
	for e in by:
		for q in [[SIDE_TOP, "earth"], [SIDE_RIGHT, "fire"], [SIDE_BOTTOM, "water"], [SIDE_LEFT, "wind"]]:
			if q[1] != e: by[e].set_focus_neighbor(q[0], by[q[1]].get_path())


func _element() -> Control:
	var v := Kit.vbox(10)
	if el == "":
		v.add_child(Kit.label(T(StartData.ELEMENT_H), 30, Look.GOLD, Look.TITLE))
		v.add_child(Kit.label(T(StartData.ELEMENT_LEAD), 18, Look.INK, null, true))
		v.add_child(Kit.label(T(StartData.ELEMENT_ASK), 18, Look.MUT, null, true))
		return v
	var d: Dictionary = MagicData.ELEMENTS[el]
	var c := Color(d.c)
	var head := Kit.hbox(14)
	head.add_child(Kit.icon(el, 44, c))
	head.add_child(Kit.label(T(d.name), 34, c, Look.TITLE))
	v.add_child(head)
	v.add_child(Kit.label(T(d.tag), 20, c.lerp(Color.WHITE, .4), Look.BODY_ITALIC, true))
	v.add_child(Kit.label(T(d.desc), 17, Look.INK, null, true))
	v.add_child(Kit.gap(2))
	var row := Kit.hbox(10)
	var l := _h(T(StartData.FIRST_SPELL))
	l.size_flags_vertical = SIZE_SHRINK_END
	row.add_child(l)
	row.add_child(Kit.label(Spellbook.first(el, "orb"), 24, c.lerp(Color.WHITE, .3), Look.TITLE))
	v.add_child(row)
	var s := Show.new()
	s.el = el
	s.custom_minimum_size = Vector2(0, Kit.px(190))
	v.add_child(s)
	v.add_child(Kit.label(T(MagicData.ORB_SIG[el].desc), 17, Look.INK, null, true))
	return v


# ---------- name ----------
func _name() -> Control:
	var v := Kit.vbox(10)
	v.add_child(_h(T("Your name")))
	v.add_child(Menus.name_field(Look.INK, Look.BRASS, func():
		_typed = true
		_stage.refresh(), func():
		_typed = false
		_stage.refresh()))
	v.add_child(Kit.gap(4))
	v.add_child(_h(T(StartData.READY)))
	var d: Dictionary = MagicData.ELEMENTS[el]
	for q in [[T(RaceData.RACES[Save.d.race].name), T(RaceData.RACES[Save.d.race].trait), Look.GOLD], [T(d.name), Spellbook.first(el, "orb"), Color(d.c)]]:
		var row := Kit.hbox(10)
		row.add_child(Kit.label(q[0], 20, q[2], Look.TITLE))
		var l := Kit.label(q[1], 17, Look.MUT, Look.BODY_ITALIC)
		l.size_flags_vertical = SIZE_SHRINK_END
		row.add_child(l)
		v.add_child(row)
	v.add_child(Kit.gap(4))
	v.add_child(_h(T(StartData.KEYS_H)))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", roundi(Kit.px(12)))
	g.add_theme_constant_override("v_separation", roundi(Kit.px(8)))
	var pad: bool = Controls.device == Controls.Device.PAD
	var move := T("Left stick") if pad else "%s %s %s %s" % [Controls.prompt("move_up"), Controls.prompt("move_left"), Controls.prompt("move_down"), Controls.prompt("move_right")]
	for q in [["Walk", move], [Spellbook.first(el, "orb"), Controls.prompt("cast_1")], ["Aim", T("Right stick") if pad else T("Mouse")],
			["Dash", Controls.prompt("dash")], ["Run", Controls.prompt("run")], ["Interact", Controls.prompt("interact")], ["Conjure", Controls.prompt("conjure")],
			["Your grimoire", Controls.prompt("book" if pad else "book_open")]]:
		var k := Kit.kbd({"LMB": T("Left click")}.get(q[1], T(q[1])), 14)
		k.size_flags_horizontal = SIZE_SHRINK_BEGIN
		k.size_flags_vertical = SIZE_SHRINK_CENTER
		var l := Kit.label(T(q[0]), 16, Look.INK)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_child(k)
		g.add_child(l)
	v.add_child(g)
	return v


# ---------- parts ----------
func _h(t: String) -> Label: return Kit.label(t, 18, Look.BRASS, Look.TITLE)


## A card you pick, with a row inside for what it shows.
func _card(on: bool, c: Color, h: float) -> Button:
	var b := Button.new()
	b.custom_minimum_size.y = Kit.px(h)
	var st := Kit.box(Color("#241d44") if on else Color("#0e0c1e", .8), c if on else Look.LINE, 10, 2 if on else 1)
	for k in ["normal", "pressed"]: b.add_theme_stylebox_override(k, st)
	b.add_theme_stylebox_override("hover", Kit.box(Color("#241d44") if on else Color("#1b1734"), c if on else Look.ARC, 10, 2 if on else 1))
	b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 12, 2))
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var row := Kit.hbox(12)
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.offset_left = Kit.px(10)
	row.offset_right = -Kit.px(10)
	b.add_child(row)
	b.pressed.connect(func(): Sound.play("ui_click"))
	return b


func _still(n: Control) -> void:
	n.mouse_filter = MOUSE_FILTER_IGNORE
	for c in n.get_children(): if c is Control: _still(c)


## Another name for who you are now, unless you wrote yours.
func _roll() -> void:
	if not _typed: Save.d.name = Names.mine(Save.d.race)


## A mage from the front: the Cartographer's portrait, every race at its own size.
static func front(race: String, robe: String) -> Texture2D:
	var id := Player.art(race, robe)
	if not _fronts.has(id):
		var img: Image = load("res://assets/people/portraits/%s.png" % id).get_image().get_region(FRAME)
		img.generate_mipmaps()
		_fronts[id] = ImageTexture.create_from_image(img)
	return _fronts[id]


## Your mage in the circle of runes. With an element, the circle takes its colour and an orb of it floats by your hand.
class Stage:
	extends Control
	const R := 262.0
	var wide := false       # over to the left, to leave room for what an element does
	var plate := true
	var el := ""
	var _k := 0.0
	var _c := Look.BRASS
	var _lit := 0.0
	var _jump := 0.0
	var _t := 0.0
	var _tex: Texture2D
	var _rune: Array[Texture2D] = []

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		for i in 12: _rune.append(load("res://assets/ui/rune%d.png" % i))

	static func middle(s: Vector2) -> float: return s.y / 2 - Kit.px(4)

	func snap() -> void:
		wide = false
		_k = 0.0
		_lit = 0.0
		_c = Look.BRASS

	func refresh() -> void: _tex = NewMage.front(Save.d.get("race", "human"), Save.d.get("robe", "purple"))
	func pop() -> void: _jump = 1.0

	## The middle of the circle when it is where it is going.
	func home(k: float) -> Vector2: return Vector2(size.x / 2 + Kit.px(lerpf(-15, -275, k)), middle(size) - Kit.px(lerpf(22, 0, k)))
	func spot(deg: float) -> Vector2: return home(1.0) + Vector2.from_angle(deg_to_rad(deg)) * Kit.px(R)

	func _process(dt: float) -> void:
		if not is_visible_in_tree(): return
		_t += dt
		_k = move_toward(_k, 1.0 if wide else 0.0, dt / .3)
		_lit = move_toward(_lit, 1.0 if el != "" else 0.0, dt / .35)
		_jump = move_toward(_jump, 0.0, dt / .28)
		_c = _c.lerp(Magic.color(el) if el != "" else Look.BRASS, minf(1, dt * 7))
		queue_redraw()

	func _draw() -> void:
		var k := smoothstep(0.0, 1.0, _k)
		var o := home(k)
		var r := Kit.px(R)
		for i in 16: draw_circle(o, r * 1.25 * (1 - i / 16.0), Color(_c, .012 + .016 * _lit))
		draw_circle(o, r, Color("#0b0918", .45), true, -1, true)
		draw_arc(o, r, 0, TAU, 128, Color(_c, .85), 1.6, true)
		draw_arc(o, r - Kit.px(12), 0, TAU, 128, Color(_c, .4), 1, true)
		draw_arc(o, r - Kit.px(54), 0, TAU, 128, Color(_c, .3), 1, true)
		for i in 72:
			var d := Vector2.from_angle(i * TAU / 72 + _t * .02)
			draw_line(o + d * (r - Kit.px(12 if i % 6 == 0 else 8)), o + d * r, Color(_c, .5), 1, true)
		# the old runes go slowly round between the two rings
		for i in 12:
			var a := i * TAU / 12 - _t * .035
			var s := Vector2(26, 30) * Kit.S
			draw_set_transform(o + Vector2.from_angle(a) * (r - Kit.px(33)), a + PI / 2)
			draw_texture_rect(_rune[i], Rect2(-s / 2, s), false, Color(_c, .3 + .25 * _lit))
		draw_set_transform(Vector2.ZERO)
		if _tex == null: return
		# your mage
		var h := Kit.px(lerpf(400, 330, k)) * (1 + .045 * sin(_jump * PI))
		var w := h * NewMage.FRAME.size.x / NewMage.FRAME.size.y
		var foot := o + Vector2(0, Kit.px(lerpf(208, 165, k)))
		draw_set_transform(foot - Vector2(0, Kit.px(6)), 0, Vector2(1, .16))
		draw_circle(Vector2.ZERO, w * .42, Color(0, 0, 0, .4), true, -1, true)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(_tex, Rect2(foot - Vector2(w / 2, h), Vector2(w, h)), false)
		if _lit > 0 and el != "":
			var hand := foot + Vector2(w * .5, -h * .2 + sin(_t * 2) * Kit.px(5))
			for i in 6: draw_circle(hand, Kit.px(60) * (1 - i / 6.0), Color(_c, .05 * _lit))
			Effects.orb(self, hand, Kit.px(13) * _lit, el, 0, _t)
			for i in 7:
				var q := fmod(_t * .5 + i / 7.0, 1.0)
				var a := i * 2.4 + _t
				draw_circle(hand + Vector2(cos(a) * Kit.px(26) * (1 - q * .5), -q * Kit.px(70)), Kit.px(2.6) * (1 - q), Color(_c.lightened(.3), (1 - q) * _lit))
		if plate and (k < .02 or k > .98): _plate(o + Vector2(0, r + Kit.px(2)))

	## Your name, on a brass plate at the foot of the circle.
	func _plate(at: Vector2) -> void:
		var f := Look.TITLE
		var s := Kit.fs(25)
		var name: String = str(Save.d.get("name", "")).strip_edges()
		var w := maxf(Kit.px(240), f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + Kit.px(56))
		var b := Rect2(at - Vector2(w / 2, Kit.px(24)), Vector2(w, Kit.px(48)))
		Look.rrect(self, b, Kit.px(8), Color("#17132c"))
		Look.rrect_line(self, b, Kit.px(8), Look.BRASS, 1.5)
		Ink.draw(self, f, s, name, at, Look.INK)


## One of the four runes you choose from.
class Rune:
	extends Button
	var el := ""
	var on := false
	var _t := 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2.ONE * Kit.px(104)
		size = custom_minimum_size
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
		tooltip_text = NewMage.T(MagicData.ELEMENTS[el].name)
		for k in ["normal", "hover", "pressed", "focus"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
		var l := Kit.label(tooltip_text, 18, Magic.color(el).lerp(Color.WHITE, .25), Look.TITLE)
		l.add_theme_color_override("font_outline_color", Color("#0b0918"))
		l.add_theme_constant_override("outline_size", roundi(Kit.px(9)))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
		l.offset_top = 0
		l.offset_bottom = Kit.px(24)
		l.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(l)

	func _process(dt: float) -> void:
		_t += dt
		queue_redraw()

	func _draw() -> void:
		var c := Magic.color(el)
		var o := size / 2
		var over := is_hovered() or has_focus()
		var r := Kit.px(44 if on else 41 if over else 38)
		var glow := 1.0 if on else .55 if over else .25 + .08 * sin(_t * 1.6)
		for i in 7: draw_circle(o, r + Kit.px(20) * (1 - i / 7.0), Color(c, .06 * glow))
		draw_circle(o, r + Kit.px(3), Color("#0b0918"), true, -1, true)
		draw_circle(o, r, c if on else Color("#14102a").lerp(c, .16 if over else .07), true, -1, true)
		draw_arc(o, r, 0, TAU, 64, c, 2, true)
		if on or has_focus(): draw_arc(o, r + Kit.px(6), 0, TAU, 64, Look.GOLD, 2, true)
		Icons.draw(self, el, o, r * 1.2, Color("#17132e") if on else c)


## Your first spell, over and over: you cast it at a straw dummy with two more by it, and what it does is seen.
class Show:
	extends Control
	var el := ""
	var _t := 0.0
	var _mage: Texture2D
	const MAGE := Vector2(74, 95)
	const AT := [Vector2(292, 95), Vector2(338, 42), Vector2(368, 112)]  # the one it hits, one beside it and one behind

	func _ready() -> void:
		clip_contents = true
		mouse_filter = MOUSE_FILTER_IGNORE
		texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_mage = load("res://assets/people/%s-cast1.png" % Book.Ribbon._sprite())

	func _process(dt: float) -> void:
		_t += dt
		queue_redraw()

	func _draw() -> void:
		var s := Kit.S
		var c := Magic.color(el)
		var sig: Dictionary = MagicData.ORB_SIG[el]
		var fly: float = StartData.FLY / sig.speed
		var t := fmod(_t, StartData.RAISE + fly + StartData.SEEN)
		var seen := t - StartData.RAISE - fly       # seconds since it hit
		Look.rrect(self, Rect2(Vector2.ZERO, size), Kit.px(8), Color("#2b3324"))
		for i in 26:
			var p := Vector2(fmod(i * 97.3, size.x / s), fmod(i * 53.9, size.y / s)) * s
			draw_line(p, p + Vector2(2, -5) * s, Color("#4a5a38", .7), 1, true)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * s)
		# the dummies, and what is done to them
		var hit := func(i: int) -> bool: return seen >= 0 and (i == 0 or el == "fire" and seen > .06 or el == "water" and i == 2 and seen > .1)
		for i in 3:
			var p: Vector2 = AT[i]
			if i == 0 and sig.has("knock") and seen > 0: p.x += sig.knock * .12 * (1 - exp(-seen * 9)) * (1 - smoothstep(StartData.SEEN - .35, StartData.SEEN, seen))
			var flash: float = clampf(1 - seen / .22, 0, 1) if hit.call(i) else 0.0
			_dummy(p, flash)
			if hit.call(i): _after(i, p, seen, c)
		# you
		draw_set_transform(MAGE * s, PI / 2, Vector2(Player.hand_side(), 1) * s * .8)
		draw_texture_rect(_mage, Rect2(-71, -72, 140, 140), false)
		draw_set_transform(MAGE * s, PI / 2, Vector2.ONE * s * .8)
		var race: String = Save.d.get("race", "human")
		var lit := clampf(t / .3, 0, 1) * (1 - smoothstep(.0, .7, t - StartData.RAISE))
		HeldBook.on_hands(self, Player.palm(race, "cast1", "book"), Player.palm(race, "cast1", "cast"), Player.SIZE.get(race, 1.0), Player.hand_side(), 1.0,
				"orb", c, lit, HeldBook.growth(), [], -1.0, 0.0, lit)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * s)
		# the orb on its way
		if t > StartData.RAISE and seen < 0:
			var q := (t - StartData.RAISE) / fly
			var from := MAGE + Vector2(44, 0)
			var p := from.lerp(AT[0] - Vector2(16, 0), q)
			for i in 5: draw_circle(p - Vector2(9 * (i + 1), 0), sig.r * (1 - i * .17), Color(c, .28 - i * .05), true, -1, true)
			Effects.orb(self, p, sig.r, el, 0, _t)
		if seen >= 0: _burst(seen, c, sig)
		draw_set_transform(Vector2.ZERO)

	func _dummy(p: Vector2, flash: float) -> void:
		draw_circle(p + Vector2(3, 5), 19, Color(0, 0, 0, .3), true, -1, true)
		draw_circle(p, 19, Color("#2a1c10"), true, -1, true)
		draw_circle(p, 17, Color("#c9a45c").lerp(Color.WHITE, flash), true, -1, true)
		for i in 14:
			var d := Vector2.from_angle(i * TAU / 14 + .2)
			draw_line(p + d * 10, p + d * 16, Color("#8f6f38"), 1.4, true)
		draw_circle(p, 9, Color("#e0c07c").lerp(Color.WHITE, flash), true, -1, true)
		draw_arc(p, 9, 0, TAU, 24, Color("#8a4a2c"), 2.4, true)

	## The burst itself, over everything.
	func _burst(t: float, c: Color, sig: Dictionary) -> void:
		var p: Vector2 = AT[0]
		var a := clampf(1 - t / .45, 0, 1)
		if a <= 0: return
		match el:
			"fire":
				var r: float = sig.splash * (1 - pow(1 - minf(1, t / .22), 3))
				draw_circle(p, r, Color(c, .4 * a), true, -1, true)
				draw_circle(p, r * .55, Color(1, .85, .5, .5 * a), true, -1, true)
				draw_arc(p, r, 0, TAU, 48, Color(c.lightened(.3), a), 4, true)
			"water":
				var r: float = sig.cone * .8 * minf(1, t / .25)
				var pts := PackedVector2Array([p])
				for i in 13: pts.append(p + Vector2.from_angle(lerpf(-.55, .55, i / 12.0)) * maxf(1, r))
				draw_colored_polygon(pts, Color(c, .35 * a))
				for i in 14: draw_circle(p + Vector2.from_angle(lerpf(-.5, .5, fmod(i * .37, 1))) * r * (.4 + .6 * fmod(i * .61, 1)), 3.5, Color(c.lightened(.35), a), true, -1, true)
			"wind":
				for i in 5:
					var y := (i - 2) * 9.0
					draw_line(p + Vector2(t * 170 - 20, y), p + Vector2(t * 170 + 22 - absf(y) * .5, y), Color(c, .8 * a), 2.4, true)
				draw_arc(p, 14 + 60 * t, -1.1, 1.1, 20, Color(c, a), 3, true)
			"earth":
				for i in 9:
					var d := Vector2.from_angle(PI + lerpf(-1.3, 1.3, i / 8.0))
					draw_circle(p + d * (10 + 80 * t), 5 - 3 * t, Color(c.darkened(.1 * (i % 3)), a), true, -1, true)
				draw_arc(p, 12 + 60 * t, 0, TAU, 32, Color(c, .7 * a), 4, true)

	## What it leaves on them: burning, dazed, soaked.
	func _after(i: int, p: Vector2, t: float, c: Color) -> void:
		var a := 1 - smoothstep(StartData.SEEN - .4, StartData.SEEN, t)
		match el:
			"fire":
				for k in 6 if i == 0 else 0:
					var q := fmod(t * 1.7 + k / 6.0, 1.0)
					draw_circle(p + Vector2(sin(k * 2.3) * 11, 5 - q * 24), 6 * (1 - q) + 1, Color(1, .55 + .3 * q, .2, .85 * a * (1 - q)), true, -1, true)
			"earth":
				for k in 3 if t < .9 else 0:
					var d := t * 6 + k * TAU / 3
					draw_circle(p + Vector2(cos(d) * 17, sin(d) * 8 - 4), 3, Color("#ffe08a", a), true, -1, true)
			"water":
				for k in 3 if i == 0 else 1: draw_circle(p + Vector2((k - (1 if i == 0 else 0)) * 11, 26), 3.5, Color(c.lightened(.3), a), true, -1, true)
			"wind":
				for k in 2 if i == 0 else 0: draw_arc(p, 23, k * PI + t * 4, k * PI + t * 4 + 1.6, 12, Color(c, .55 * a), 2, true)

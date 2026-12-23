class_name Menus
extends Control
## The screens before the game and around it (titleView, slotsView, optionsView and startView in the browser's
## ui.ts): the title with Continue, New game, Load game, Options and the language; the three save slots, for a new
## game or to load one, with overwrite and delete asked twice; the options (damage numbers, screen shake, health as
## a sphere or bars, interface size, aim assist, language, and every control rebindable on keyboard and controller);
## and the new mage: name (rolled for your race), race and first element. Drifting motes and runes behind.
## Every screen works with the mouse, the keys and a controller (focus moves between buttons).

signal play
signal closed  # options opened from the book: back to the book

var view := "title"
var slots_mode := "load"
var confirm := {}  # {"n": slot, "act": "over" or "del"}
var from_book := false
var birth: SpellBirth  # who shows a spell being made
var _center: CenterContainer
var _bg: Control
var _name_rolled := true
var _listen := {}  # waiting for a key: {"action", "side", "button"}


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg = TitleBackground.new()
	_bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_center = CenterContainer.new()
	_center.size_flags_horizontal = SIZE_EXPAND_FILL
	_center.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.add_child(_center)
	var ver := Kit.label("v" + str(ProjectSettings.get_setting("application/config/version")).trim_suffix(".0"), 13, Look.DIM)
	ver.name = "Version"
	ver.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE, 10)
	ver.grow_horizontal = GROW_DIRECTION_BEGIN
	ver.grow_vertical = GROW_DIRECTION_BEGIN
	add_child(ver)
	refresh()


## Show a screen: "title", "slots", "options" or "start".
func show_view(v: String) -> void:
	view = v
	refresh()


## Rebuild the screen shown, with focus on its first button for a controller.
func refresh() -> void:
	_listen = {}
	Kit.clear(_center)
	_bg.visible = not from_book
	get_node("Version").visible = view == "title"
	var root: Control
	match view:
		"slots": root = _slots()
		"options": root = _options()
		"start": root = _start()
		_: root = _title()
	_center.add_child(root)
	_focus_first.call_deferred(root)


func _focus_first(root: Node) -> void:
	# a second refresh in the same frame may have replaced this page already
	if not is_instance_valid(root) or not root.is_inside_tree(): return
	for c in root.find_children("*", "Button", true, false):
		if c.visible and not c.disabled and c.focus_mode != FOCUS_NONE:
			c.grab_focus()
			return


func back() -> void:
	if view == "title": return
	if view == "options" and from_book:
		closed.emit()
		return
	confirm = {}
	show_view("title")


func _unhandled_input(e: InputEvent) -> void:
	if not visible: return
	if not _listen.is_empty():
		return
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("book"):
		back()
		accept_event()


# ---------- title ----------
func _title() -> Control:
	var v := Kit.vbox(10)
	v.custom_minimum_size.x = Kit.px(520)
	var h := TitleWord.new()
	h.custom_minimum_size = Vector2(0, Kit.px(118))
	v.add_child(h)
	var tag := Kit.label(tr("A wandering mage, and every element there is to learn."), 17, Look.MUT, Look.BODY_ITALIC)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tag)
	v.add_child(Kit.gap(22))
	var last := Save.latest_slot()
	var m = Save.slot_meta(last) if last else null
	var sub := tr("Slot {n} · level {lvl} · {zone}").format({"n": last, "lvl": int(m.lvl), "zone": Zone.shown_name(WorldData.ZONES.get(m.zone, {"name": ""}))}) if m else tr("No saved game yet")
	var cont := _tb(tr("Continue"), "ui-forward", _on_continue, sub)
	cont.disabled = m == null
	v.add_child(cont)
	v.add_child(_tb(tr("New game"), "ui-plus", func(): _to_slots("new")))
	v.add_child(_tb(tr("Load game"), "ui-open", func(): _to_slots("load")))
	v.add_child(_tb(tr("Options"), "ui-gear", func(): show_view("options")))
	v.add_child(_tb("English" if TranslationServer.get_locale().begins_with("es") else "Español", "", _on_lang))
	v.add_child(_tb(tr("Quit"), "ui-exitRight", func(): get_tree().quit()))
	return v


## A title menu button: icon at the left, its name, and a small line under it.
func _tb(text: String, ico: String, fn: Callable, sub := "") -> Button:
	var b := Kit.button("", fn, "tb")
	b.custom_minimum_size = Vector2(0, Kit.px(54 if sub == "" else 64))
	var v := Kit.vbox(0)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = MOUSE_FILTER_IGNORE
	var t := Kit.label(text, 17, Look.INK, Look.TITLE)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(t)
	if sub != "":
		var s := Kit.label(sub, 13, Look.MUT)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.mouse_filter = MOUSE_FILTER_IGNORE
		v.add_child(s)
	b.add_child(v)
	if ico != "":
		var i := TextureRect.new()
		i.texture = load("res://assets/ui/%s.png" % ico)
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		i.size = Vector2.ONE * Kit.px(22)
		i.position = Vector2(Kit.px(18), 0)
		i.modulate = Look.BRASS
		i.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(i)
		b.resized.connect(func(): i.position.y = (b.size.y - i.size.y) / 2)
	return b


func _on_continue() -> void:
	var n := Save.latest_slot()
	if n == 0: return
	Save.load_slot(n)
	Rules.apply_away()
	play.emit()


func _on_lang() -> void:
	var es := not TranslationServer.get_locale().begins_with("es")
	TranslationServer.set_locale("es" if es else "en")
	Save.settings.lang = "es" if es else "en"
	Save.save_settings()
	refresh()


# ---------- slots ----------
func _to_slots(mode: String) -> void:
	slots_mode = mode
	confirm = {}
	show_view("slots")


func _slots() -> Control:
	var p := Kit.panel(640)
	var v := Kit.vbox(10)
	p.add_child(v)
	v.add_child(Kit.panel_title(tr("New game") if slots_mode == "new" else tr("Load game")))
	var lead := Kit.label(tr("Choose a slot for your new mage.") if slots_mode == "new" else tr("Choose a game to continue."), 16, Look.MUT)
	lead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lead)
	for n in range(1, Save.SLOTS + 1): v.add_child(_slot_card(n))
	var back := Kit.button(tr("Back") + "  ", back, "btn")
	back.text = tr("Back")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(back)
	return p


func _slot_card(n: int) -> Control:
	var m = Save.slot_meta(n)
	var c: Color = Magic.color(m.el) if m and m.el else Look.DIM
	var card := PanelContainer.new()
	var st := Kit.box(Color("#0e0c1e").lerp(c, .07), Look.LINE.lerp(c, .45), 10, 1, Vector4(12, 12, 12, 12))
	if m == null: st.border_color = Look.LINE
	card.add_theme_stylebox_override("panel", st)
	var row := Kit.hbox(14)
	card.add_child(row)
	var ic := Control.new()
	ic.custom_minimum_size = Vector2.ONE * Kit.px(56)
	ic.draw.connect(func():
		var cc := ic.size / 2
		var r := ic.size.x / 2
		if m:
			for i in 5: ic.draw_circle(cc, r + Kit.px(3) * (5 - i), Color(c, .05))
			ic.draw_circle(cc, r, c)
			if m.el: Icons.draw(ic, m.el, cc, Kit.px(32), Color("#17132e"))
		else:
			for i in 24:
				if i % 2 == 0: ic.draw_arc(cc, r - 1, i / 24.0 * TAU, (i + 1) / 24.0 * TAU, 4, Look.LINE, 2, true))
	row.add_child(ic)
	var t := Kit.vbox(0)
	t.size_flags_horizontal = SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(t)
	if m:
		Gendered.force = m.get("gender", "m")
		var who := tr("{el} mage").format({"el": tr(Magic.def(m.el).name)}) if m.el else tr("Mage")
		Gendered.force = ""
		t.add_child(Kit.label(tr("Slot {n}").format({"n": n}) + " · " + who, 16, Look.INK, Look.TITLE))
		t.add_child(Kit.label(tr("Level {lvl} · {zone} · Arcane insight {i}").format({"lvl": int(m.lvl), "zone": Zone.shown_name(WorldData.ZONES.get(m.zone, {"name": m.zone})), "i": int(m.insight)}), 14))
		t.add_child(Kit.label(tr("{t} played · last played {ago}").format({"t": Kit.hm(m.get("played", 0)), "ago": Kit.ago(m.lastSeen)}), 13, Look.MUT))
	else:
		t.add_child(Kit.label(tr("Slot {n}").format({"n": n}), 16, Look.INK, Look.TITLE))
		t.add_child(Kit.label(tr("Empty"), 14, Look.MUT))
	var acts := Kit.hbox(6)
	acts.alignment = BoxContainer.ALIGNMENT_END
	var ask: String = confirm.act if confirm.get("n", 0) == n else ""
	if ask != "":
		var w := Kit.vbox(6)
		var q := Kit.label(tr("Overwrite this game? It cannot be undone.") if ask == "over" else tr("Delete this game? It cannot be undone."), 14, Color("#ffb3bf"))
		w.add_child(q)
		var bb := Kit.hbox(6)
		bb.alignment = BoxContainer.ALIGNMENT_END
		bb.add_child(Kit.button(tr("Overwrite") if ask == "over" else tr("Delete"), func():
			Save.delete_slot(n)
			confirm = {}
			if ask == "over": _new_in(n)
			else: refresh(), "danger"))
		bb.add_child(Kit.button(tr("Cancel"), func():
			confirm = {}
			refresh(), "btn"))
		w.add_child(bb)
		acts.add_child(w)
	elif slots_mode == "new":
		acts.add_child(Kit.button(tr("Start over here") if m else tr("Start here"), func():
			if m:
				confirm = {"n": n, "act": "over"}
				refresh()
			else: _new_in(n), "btn"))
	elif m:
		acts.add_child(Kit.button(tr("Load"), func():
			Save.load_slot(n)
			Rules.apply_away()
			play.emit(), "primary"))
		acts.add_child(Kit.button(tr("Delete"), func():
			confirm = {"n": n, "act": "del"}
			refresh(), "btn"))
	row.add_child(acts)
	return card


## A new game in slot n: the new-mage page.
func _new_in(n: int) -> void:
	Save.delete_slot(n)
	Save.load_slot(n)
	Save.d.race = "human"
	Save.d.name = Names.mine("human")
	_name_rolled = true
	show_view("start")


# ---------- options ----------
const ACTION_NAMES := {
	"move_up": "Move up", "move_down": "Move down", "move_left": "Move left", "move_right": "Move right",
	"aim_up": "Aim up", "aim_down": "Aim down", "aim_left": "Aim left", "aim_right": "Aim right",
	"cast_1": "Cast slot 1", "cast_2": "Cast slot 2", "cast_3": "Cast slot 3", "cast_4": "Cast slot 4",
	"run": "Run", "dash": "Dash, briefly untouchable", "interact": "Interact",
	"book": "Pause and the grimoire, or close a menu", "book_open": "Open the grimoire where you left it", "book_spells": "Spells", "book_self": "Self", "book_journal": "Journal",
	"tab_prev": "Previous page of the book", "tab_next": "Next page of the book", "book_section": "Next section of the book", "conjure": "Conjure", "conjure_back": "Cancel: back one step, let go", "conjure_verb": "Conjuring: next choice", "debug": "Test panel",
}


func _options() -> Control:
	var p := Kit.panel(640)
	var v := Kit.vbox(0)
	p.add_child(v)
	v.add_child(Kit.panel_title(tr("Options")))
	v.add_child(_toggle("dmgNumbers", tr("Damage numbers"), tr("Show the numbers that pop up when something is hit.")))
	v.add_child(_toggle("shake", tr("Screen shake"), tr("Shake the view a little when you are hit hard.")))
	v.add_child(_seg("health", tr("Health and mana"), tr("A sphere with a mana arc, or two bars."), [["sphere", tr("Sphere")], ["bars", tr("Bars")]]))
	v.add_child(_seg("hud", tr("Interface size"), tr("Size of the health, spells and quest panels."), [["small", tr("Small")], ["normal", tr("Normal")], ["large", tr("Large")]]))
	v.add_child(_toggle("aimAssist", tr("Aim assist on the stick"), tr("With a controller, spells lean a little toward the creature you aim near.")))
	v.add_child(_toggle("foretell", tr("Warnings you have learned"), tr("A red sign just before a creature uses an attack you understand.")))
	var vols := [["off", tr("Off")], ["low", tr("Low")], ["normal", tr("Normal")], ["high", tr("High")]]
	v.add_child(_seg("sound", tr("Sound"), tr("Spells, blows, steps and the book."), vols))
	v.add_child(_seg("ambience", tr("Ambience"), tr("The sound of each place: wind, water, the current."), vols))
	v.add_child(_seg("lang", tr("Language"), tr("Every text in the game."), [["en", "English"], ["es", "Español"]]))
	v.add_child(Kit.gap(14))
	var ch := Kit.heading(tr("Controls"), 16, Look.INK)
	v.add_child(ch)
	v.add_child(Kit.label(tr("Click a key to change it, then press the new one. Esc cancels."), 13, Look.MUT))
	v.add_child(Kit.gap(6))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", roundi(Kit.px(10)))
	grid.add_theme_constant_override("v_separation", roundi(Kit.px(4)))
	v.add_child(grid)
	var hdr := ["", tr("Keyboard and mouse"), tr("Controller")]
	for h in hdr: grid.add_child(Kit.label(h, 13, Look.MUT, Look.BODY_BOLD))
	var b := Controls.bindings()
	for action in ACTION_NAMES:
		if not b.has(action): continue
		var name := Kit.label(tr(ACTION_NAMES[action]), 14, Look.MUT)
		name.size_flags_horizontal = SIZE_EXPAND_FILL
		grid.add_child(name)
		for side in 2: grid.add_child(_bind_button(action, side, b[action][side]))
	v.add_child(Kit.gap(10))
	var row := Kit.hbox(8)
	row.add_child(Kit.button(tr("Back"), back, "btn"))
	row.add_child(Kit.spacer())
	row.add_child(Kit.button(tr("Back to our layout"), func():
		Controls.reset_bindings()
		refresh(), "btn"))
	v.add_child(row)
	v.add_child(Kit.gap(8))
	var credit := Kit.label(tr(IconData.ICON_CREDIT), 11, Look.DIM, null, true)
	v.add_child(credit)
	return p


func _toggle(key: String, title: String, sub: String) -> Control:
	var b := Kit.button("", func():
		Save.settings[key] = not Save.settings.get(key, true)
		Save.save_settings()
		refresh(), "li")
	b.add_theme_stylebox_override("normal", Kit.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, Vector4(0, 12, 0, 12)))
	b.add_theme_stylebox_override("hover", Kit.box(Color("#ffffff08"), Color(0, 0, 0, 0), 0, 0, Vector4(0, 12, 0, 12)))
	var row := Kit.hbox(12)
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	var t := Kit.vbox(0)
	t.size_flags_horizontal = SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.mouse_filter = MOUSE_FILTER_IGNORE
	t.add_child(Kit.label(title, 16, Look.INK, Look.BODY_BOLD))
	t.add_child(Kit.label(sub, 13, Look.MUT))
	row.add_child(t)
	var on: bool = Save.settings.get(key, true)
	var sw := Control.new()
	sw.custom_minimum_size = Vector2(Kit.px(46), Kit.px(26))
	sw.size_flags_vertical = SIZE_SHRINK_CENTER
	sw.mouse_filter = MOUSE_FILTER_IGNORE
	sw.draw.connect(func():
		var r := Rect2(Vector2.ZERO, sw.size)
		Look.rrect(sw, r, sw.size.y / 2, Look.ARC if on else Look.LINE)
		var k := sw.size.y / 2 - Kit.px(3)
		sw.draw_circle(Vector2(sw.size.x - sw.size.y / 2 if on else sw.size.y / 2, sw.size.y / 2), k, Color("#17132e") if on else Color("#cfc9ef")))
	row.add_child(sw)
	b.add_child(row)
	b.custom_minimum_size.y = Kit.px(62)
	b.add_child(_rule())
	return b


func _rule() -> Control:
	var r := ColorRect.new()
	r.color = Look.LINE
	r.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	r.offset_top = -1
	r.mouse_filter = MOUSE_FILTER_IGNORE
	return r


func _seg(key: String, title: String, sub: String, opts: Array) -> Control:
	var row := Kit.hbox(12)
	row.custom_minimum_size.y = Kit.px(62)
	var t := Kit.vbox(0)
	t.size_flags_horizontal = SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_child(Kit.label(title, 16, Look.INK, Look.BODY_BOLD))
	t.add_child(Kit.label(sub, 13, Look.MUT))
	row.add_child(t)
	var cur: String = Save.settings.get(key, "")
	if key == "lang": cur = "es" if TranslationServer.get_locale().begins_with("es") else "en"
	var g := Kit.hbox(0)
	g.size_flags_vertical = SIZE_SHRINK_CENTER
	for o in opts:
		var on: bool = cur == o[0]
		var b := Kit.button(o[1], func():
			Save.settings[key] = o[0]
			if key == "lang": TranslationServer.set_locale(o[0])
			Save.save_settings()
			Sound.apply_volumes()
			refresh(), "primary" if on else "btn", 14)
		g.add_child(b)
	row.add_child(g)
	row.draw.connect(func(): row.draw_line(Vector2(0, row.size.y - .5), Vector2(row.size.x, row.size.y - .5), Look.LINE, 1))
	return row


func _bind_button(action: String, side: int, specs: Array) -> Button:
	var names := specs.map(func(s): return Controls.spec_name(s, side == 1))
	var b := Kit.button(" / ".join(names) if names else "—", Callable(), "btn", 13)
	b.custom_minimum_size.x = Kit.px(150)
	b.pressed.connect(func():
		_listen = {"action": action, "side": side, "button": b}
		b.text = tr("Press a key…") if side == 0 else tr("Press a button…"))
	return b


## While waiting for a new key, take the next key, mouse button, controller button or stick.
func _input(e: InputEvent) -> void:
	if _listen.is_empty() or not visible: return
	var side: int = _listen.side
	var spec := ""
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_ESCAPE:
			_listen = {}
			refresh()
			accept_event()
			return
		if side == 0: spec = OS.get_keycode_string(e.physical_keycode)
	elif e is InputEventMouseButton and e.pressed and side == 0 and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		spec = "mouse:%d" % e.button_index
	elif e is InputEventJoypadButton and e.pressed and side == 1:
		spec = "pad:%d" % e.button_index
	elif e is InputEventJoypadMotion and side == 1 and absf(e.axis_value) > .6:
		spec = "axis:%d:%d" % [e.axis, signi(roundi(e.axis_value))]
	if spec == "": return
	accept_event()
	Controls.rebind(_listen.action, side, [spec])
	_listen = {}
	refresh.call_deferred()


# ---------- the new mage ----------
func _start() -> Control:
	var d := Save.d
	if not d.get("race"): d.race = "human"
	if not d.get("name"):
		d.name = Names.mine(d.race)
		_name_rolled = true
	var p := Kit.panel(900)
	var v := Kit.vbox(6)
	p.add_child(v)
	v.add_child(Kit.panel_title(tr("A new mage")))
	var lead := Kit.label(tr("You are a wandering mage with almost nothing: one element and the simplest form of magic, the orb. Everything else you learn by using magic and by facing it."), 17, Look.MUT, null, true)
	lead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lead.custom_minimum_size.x = Kit.px(560)
	lead.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(lead)
	v.add_child(Kit.gap(6))
	var nm := Kit.hbox(14)
	nm.add_child(Kit.label(tr("Your name"), 16, Look.MUT))
	nm.add_child(name_field(Look.INK, Look.LINE, func(): _name_rolled = false, func(): _name_rolled = true))
	nm.add_child(gender_row(Look.MUT, func():
		if _name_rolled: Save.d.name = Names.mine(Save.d.race)
		refresh()
		_refocus.call_deferred("gender:" + Save.d.get("gender", "m"))))
	v.add_child(nm)
	v.add_child(_fe(tr("Choose your race")))
	var races := GridContainer.new()
	races.columns = 5
	races.add_theme_constant_override("h_separation", roundi(Kit.px(8)))
	for r in RaceData.RACE_IDS: races.add_child(_race_card(r))
	v.add_child(races)
	var rd: Dictionary = RaceData.RACES[d.race]
	var desc := Kit.rich("[center][b][color=#e8d9a8]%s.[/color][/b] %s %s[/center]" % [tr(rd.trait), tr(rd.desc), tr("Your race is for good: you cannot change it later.")], 14, Look.MUT)
	v.add_child(desc)
	v.add_child(_fe(tr("Choose your first element")))
	var els := GridContainer.new()
	els.columns = 4
	els.add_theme_constant_override("h_separation", roundi(Kit.px(12)))
	for e in MagicData.BASE_ELS: els.add_child(_el_card(e))
	v.add_child(els)
	var help := Kit.label(tr("Move with WASD or the left stick and aim with the mouse or the right stick. Your first spell is on the left click or the right trigger. Esc or Start opens the grimoire; T, C and J open its sections; E talks."), 14, Look.MUT, null, true)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(help)
	var back := Kit.button(tr("Back"), back, "btn")
	back.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(back)
	return p


func _fe(t: String) -> Control:
	var l := Kit.heading(t, 18, Look.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", roundi(Kit.px(14)))
	m.add_child(l)
	return m


## Your mage is a man or a woman (v0.67.1): the words people use for you follow it (Gendered). Also on the Profile page.
static func gender_row(ink: Color, changed: Callable, style := "btn") -> HBoxContainer:
	var row := Kit.hbox(10)
	var cur: String = Save.d.get("gender", "m")
	for g in ["m", "f"]:
		var b := Kit.button(("● " if cur == g else "") + TranslationServer.translate("A man" if g == "m" else "A woman"), func():
			Save.d.gender = g
			changed.call(), style)
		b.set_meta("key", "gender:" + g)
		row.add_child(b)
	return row


## The name: an editable line with a die that rolls another name for your race. Also used on the Profile page.
static func name_field(ink: Color, line: Color, typed: Callable, rolled: Callable) -> Control:
	var row := Kit.hbox(6)
	row.size_flags_horizontal = SIZE_EXPAND_FILL
	var le := LineEdit.new()
	le.text = Save.d.get("name", "")
	le.max_length = 24
	le.size_flags_horizontal = SIZE_EXPAND_FILL
	le.add_theme_font_override("font", Look.TITLE)
	le.add_theme_font_size_override("font_size", Kit.fs(24))
	le.add_theme_color_override("font_color", ink)
	var under := Kit.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, Vector4(2, 2, 2, 4))
	under.border_color = line
	under.border_width_bottom = 1
	le.add_theme_stylebox_override("normal", under)
	var uf := under.duplicate()
	uf.border_color = ink
	le.add_theme_stylebox_override("focus", uf)
	le.text_changed.connect(func(t):
		Save.d.name = t
		typed.call())
	le.focus_exited.connect(func():
		if le.text.strip_edges() == "":
			Save.d.name = Names.mine(Save.d.race)
			le.text = Save.d.name)
	# with a controller, the keys on the screen
	le.gui_input.connect(func(ev):
		if not (ev is InputEventJoypadButton and ev.is_action_pressed("ui_accept")): return
		le.accept_event()
		NamePad.me.ask(SpellData.ASK_YOU, le.text, "", func(s):
			if s != null and s.strip_edges() != "":
				le.text = s.strip_edges()
				Save.d.name = le.text
				typed.call()
			le.grab_focus()))
	row.add_child(le)
	var die := Button.new()
	die.custom_minimum_size = Vector2.ONE * Kit.px(36)
	die.tooltip_text = TranslationServer.translate("Another name")
	Kit.style(die, "btn")
	if ink.v < .5:
		# on a parchment page: a cream die
		die.add_theme_stylebox_override("normal", Kit.box(Color("#e8d8b0"), Color("#b59a68"), 8))
		die.add_theme_stylebox_override("hover", Kit.box(Color("#dcc99a"), Color("#b59a68"), 8))
		die.add_theme_stylebox_override("pressed", Kit.box(Color("#dcc99a"), Color("#b59a68"), 8))
	die.draw.connect(func():
		var c := die.size / 2
		var s := Kit.px(18)
		Look.rrect_line(die, Rect2(c - Vector2.ONE * s / 2, Vector2.ONE * s), Kit.px(4), ink, 1.5)
		for q in [Vector2(-.27, -.27), Vector2(.27, .27), Vector2.ZERO, Vector2(.27, -.27), Vector2(-.27, .27)]:
			die.draw_circle(c + q * s, Kit.px(1.6), ink))
	die.pressed.connect(func():
		Save.d.name = Names.mine(Save.d.race)
		le.text = Save.d.name
		rolled.call())
	row.add_child(die)
	return row


func _race_card(r: String) -> Button:
	var on: bool = Save.d.race == r
	var b := Button.new()
	b.custom_minimum_size = Vector2(Kit.px(160), Kit.px(136))
	var st := Kit.box(Color("#1b1734") if on else Color("#0e0c1e"), Look.GOLD if on else Look.LINE, 12, 2)
	var hv := Kit.box(Color("#17132e"), Look.GOLD if on else Look.ARC, 12, 2)
	for k in ["normal", "pressed", "disabled"]: b.add_theme_stylebox_override(k, st)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 12, 2))
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var v := Kit.vbox(0)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = MOUSE_FILTER_IGNORE
	var img := Kit.person("mage-" + ("" if r == "human" else r + "-") + "purple", 92)
	img.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(img)
	var n := Kit.label(tr(RaceData.RACES[r].name), 17, Look.GOLD, Look.TITLE)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var tt := Kit.label(tr(RaceData.RACES[r].trait), 14, Color("#e8d9a8"), Look.BODY_ITALIC)
	tt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tt)
	b.add_child(v)
	b.pressed.connect(func():
		Save.d.race = r
		if _name_rolled: Save.d.name = Names.mine(r)
		refresh()
		_refocus.call_deferred("race:" + r))
	b.set_meta("key", "race:" + r)
	return b


func _refocus(key: String) -> void:
	for c in _center.find_children("*", "Button", true, false):
		if c.get_meta("key", "") == key:
			c.grab_focus()
			return


func _el_card(e: String) -> Button:
	var d: Dictionary = MagicData.ELEMENTS[e]
	var c := Color(d.c)
	var b := Button.new()
	b.custom_minimum_size = Vector2(Kit.px(200), Kit.px(200))
	var st := Kit.box(Color("#0e0c1e").lerp(c, .09), Color(c, .7), 12, 2, Vector4(14, 16, 14, 16))
	var hv := Kit.box(Color("#0e0c1e").lerp(c, .2), c, 12, 2, Vector4(14, 16, 14, 16))
	for k in ["normal", "pressed", "disabled"]: b.add_theme_stylebox_override(k, st)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 12, 2))
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for k in ["margin_left", "margin_right"]: m.add_theme_constant_override(k, roundi(Kit.px(14)))
	for k in ["margin_top", "margin_bottom"]: m.add_theme_constant_override(k, roundi(Kit.px(16)))
	m.mouse_filter = MOUSE_FILTER_IGNORE
	var v := Kit.vbox(6)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	m.add_child(v)
	# icon and name on one line, so the longer Spanish descriptions fit
	var head := Kit.hbox(10)
	head.mouse_filter = MOUSE_FILTER_IGNORE
	var ic := Kit.icon(e, 36, c)
	ic.mouse_filter = MOUSE_FILTER_IGNORE
	head.add_child(ic)
	var nl := Kit.label(tr(d.name), 22, c, Look.TITLE)
	nl.size_flags_vertical = SIZE_SHRINK_CENTER
	nl.mouse_filter = MOUSE_FILTER_IGNORE
	head.add_child(nl)
	v.add_child(head)
	var tag := Kit.label(tr(d.tag), 16, c.lerp(Color.WHITE, .3), Look.BODY_ITALIC, true)
	v.add_child(tag)
	v.add_child(Kit.label(tr(d.desc), 15, Look.INK, null, true))
	for l in v.get_children(): l.mouse_filter = MOUSE_FILTER_IGNORE
	b.add_child(m)
	# the card grows to hold its text, whatever the language
	m.minimum_size_changed.connect(func(): b.custom_minimum_size.y = maxf(Kit.px(180), m.get_combined_minimum_size().y))
	b.set_meta("key", "first:" + e)
	b.pressed.connect(_begin.bind(e))
	return b


## Start the new game with this first element.
func _begin(e: String) -> void:
	var d := Save.d
	d.xp[e] = Rules.xp_for_level(e, 1) + .01
	d.xp.orb = Rules.xp_for_level("orb", 1) + .01
	d.slots[0] = {"el": e, "form": "orb"}
	Spellbook.make(e, "orb")
	d.first = e
	d.name = str(d.get("name", "")).strip_edges()
	if d.name == "": d.name = Names.mine(d.race)
	d.started = true
	var s: Array = WorldData.ZONES.hub.spawn
	d.zone = "hub"
	d.px = s[0]
	d.py = s[1]
	Rules.invalidate()
	Save.save()
	play.emit()


## The big title word in gold, darker toward its foot, with a soft glow behind it.
class TitleWord:
	extends Control
	const SHADER := "shader_type canvas_item;\nuniform float top; uniform float bottom;\nvarying float y;\nvoid vertex() { y = VERTEX.y; }\nvoid fragment() {\n\tfloat t = clamp((y - top) / (bottom - top), 0.0, 1.0);\n\tvec3 a = vec3(1.0, 0.953, 0.82), b = vec3(0.788, 0.651, 0.353), c = vec3(0.541, 0.416, 0.165);\n\tvec3 k = t < 0.6 ? mix(a, b, t / 0.6) : mix(b, c, (t - 0.6) / 0.4);\n\tCOLOR = vec4(k, texture(TEXTURE, UV).a * COLOR.a);\n}"
	var _glow := Control.new()

	func _ready() -> void:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SHADER
		material = m
		_glow.show_behind_parent = true
		_glow.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		_glow.mouse_filter = MOUSE_FILTER_IGNORE
		_glow.draw.connect(func(): _word(_glow, true))
		add_child(_glow)
		resized.connect(func(): _glow.queue_redraw())

	func _draw() -> void:
		var s := Kit.fs(92)
		var asc := Look.TITLE.get_ascent(s)
		var base := size.y * .78
		material.set_shader_parameter("top", base - asc * .72)
		material.set_shader_parameter("bottom", base)
		_word(self, false)

	func _word(ci: CanvasItem, glow: bool) -> void:
		var t := "ARCANUM"
		var f := Look.TITLE
		var s := Kit.fs(92)
		var sp := Kit.px(7)
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + sp * (t.length() - 1)
		var x := (size.x - w) / 2
		var base := size.y * .78
		for ch in t:
			if glow:
				for k in 6:
					var o := Vector2.from_angle(k * TAU / 6) * Kit.px(6)
					ci.draw_string(f, Vector2(x, base + Kit.px(4)) + o, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(Look.BRASS, .06))
			else:
				ci.draw_string(f, Vector2(x, base), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color.WHITE)
			x += f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + sp


## Behind the title screens: a deep violet glow, motes of the four elements rising, and faint runes floating
## around the edges (the browser's .motes).
class TitleBackground:
	extends Control
	var _motes := []
	var _runes := []
	var _t := 0.0

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		var r := func(i: int, k: int) -> float:
			var h := sin(i * 12.9898 + k * 78.233) * 43758.5453
			return h - floorf(h)
		for i in 34:
			_motes.append({"x": r.call(i, 1), "c": Magic.color(MagicData.BASE_ELS[i % 4]), "s": 4 + r.call(i, 2) * 9, "dur": 9 + r.call(i, 3) * 12, "off": r.call(i, 4) * 20})
		for i in 12:
			var a := i / 12.0 * TAU
			_runes.append({"x": .5 + cos(a) * .44, "y": .5 + sin(a) * .40, "c": Magic.color(MagicData.BASE_ELS[i % 4]), "tex": load("res://assets/ui/rune%d.png" % i), "off": i * .7})

	func _process(dt: float) -> void:
		_t += dt
		if visible: queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Look.BG)
		# the radial glow, centred high
		var c := Vector2(size.x * .5, size.y * .3)
		var R := size.length() * .55
		for i in 24:
			var f := 1.0 - i / 24.0
			draw_circle(c, R * f, Color("#241c4a", .09 * (1 - f) + .02))
		for m in _motes:
			var k: float = fmod(_t + m.off, m.dur) / m.dur
			var y: float = size.y + Kit.px(20) - k * (size.y + Kit.px(60))
			var a := sin(k * PI) * .85
			var p := Vector2(m.x * size.x + sin(k * TAU + m.off) * Kit.px(18), y)
			var s: float = Kit.px(m.s) / 2
			for g in 4: draw_circle(p, s + Kit.px(3) * (4 - g), Color(m.c, a * .06))
			draw_circle(p, s, Color(m.c, a))
		for rn in _runes:
			var bob := sin((_t + rn.off) / 9.0 * TAU) * Kit.px(8)
			var sz := Vector2(Kit.px(44), Kit.px(50))
			var at := Vector2(rn.x * size.x, rn.y * size.y + bob) - sz / 2
			draw_texture_rect(rn.tex, Rect2(at, sz), false, Color(rn.c, .22))

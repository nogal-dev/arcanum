class_name Book
extends Control
## The grimoire, the whole interface in the game (pauseView and grimView in the browser's ui.ts). Closed, it is the
## pause menu: the cover in your leather with the magic circle of the elements you know, and Resume, Options, Save and
## return to the title. Open, it is two pages with tabs on top and bookmarks on the right: Spells (your four spells,
## the circles of elements and forms, arcane insight), Self (profile, character tree, mirror) and Journal (quests,
## relationships, deeds, field notes, bestiary, combos, seals, knowledge). It grows out of the mage and shrinks back into it; the world stays
## behind it with no interface or text. Keys: Esc closes, T, C and J open or close a section, Q and E turn the tabs.
## Controller: Start closes, Y changes section, the shoulders turn the tabs, the stick moves the focus.

signal resume
signal options
signal quit_to_title

const SECS := {
	"spells": {"name": "Spells", "c": "#b8452c", "key": "T", "tabs": [["make", "Spells"], ["el", "Elements"], ["fo", "Forms"], ["in", "Insight"]]},
	"self": {"name": "Self", "c": "#3f6fb0", "key": "C", "tabs": [["profile", "Profile"], ["tree", "Character tree"], ["mirror", "Mirror"]]},
	"journal": {"name": "Journal", "c": "#3f7f50", "key": "J", "tabs": [["quests", "Quests"], ["people", "Relationships"], ["deeds", "Deeds"], ["notes", "Field notes"], ["beasts", "Bestiary"], ["combos", "Combos"], ["seals", "Seals"], ["know", "Knowledge"]]},
}
const SEC_ORDER := ["spells", "self", "journal"]
## Pages written on dark vellum: the ones that hold the game's own cards.
const NIGHT := ["make", "el", "fo", "in", "tree"]

var world: GameWorld
var mode := ""  # "", "cover" or "open"
var sec := "journal"
var tab := "quests"
var sel_tab := {"spells": "make", "journal": "quests", "self": "profile"}
## What is picked on the left page of a tab (a quest, a combo...), and the rune picked in the spell circles.
var gsel := ""
## The Journal's first tab has two lists, the quests and the rumours: on the second?
var rumours := false
var rune := ""
var slot_sel := 0
## The right page of Spells: "info" (the one picked), "swap" (another for its key), "make", or "put" (which key a new
## one goes to). The spell you are putting together there, {el, form}; the key it is for (-1: any); who shows it made.
var page := "info"
var draft := {}
var into := -1
## Changing a spell: only those of this form ("" for all).
var only := ""
var birth: SpellBirth
## The deed open in full on the Deeds tab, if any.
var deed_full := ""
var _book: Control  # what grows and shrinks
var _cover: Control
var _open: Control
var _pages: Array[BookPage] = []
var _tabs: HBoxContainer
var _ribbons: Control
var _tween: Tween
var _focus_key := ""


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	hide()


## The same leather as the grimoire floating over your hand, darkening with your karma.
func leather() -> Color: return HeldBook.leather()


# ---------- opening and closing ----------
## Esc in the game: the closed book.
func open_cover() -> void:
	var grow := mode == ""
	mode = "cover"
	_enter(grow)


## T, C, J in the game, or a bookmark: the book open at a section (at its last tab, or the one given).
func open_section(s: String, t := "") -> void:
	var grow := mode == ""
	if s != sec or t != "": gsel = ""
	deed_full = ""
	sec = s
	tab = t if t != "" else sel_tab[s]
	sel_tab[s] = tab
	mode = "open"
	_enter(grow)


## The book open on a deed (just written, or picked from the list).
func open_deed(id: String) -> void:
	var grow := mode == ""
	sec = "journal"
	tab = "deeds"
	sel_tab.journal = "deeds"
	gsel = id
	deed_full = id
	mode = "open"
	_enter(grow)


func _enter(grow: bool) -> void:
	Run.mode = "menu"
	Run.quiet = true
	for a in Controls.DEFAULTS: Input.action_release(a)
	show()
	_build()
	Sound.play("book_open" if grow else "page")
	if grow: _grow()


func _grow() -> void:
	if _tween: _tween.kill()
	var from := _mage_screen() - size / 2
	_book.pivot_offset = _book.size / 2
	_book.scale = Vector2.ONE * .04
	_book.rotation = deg_to_rad(-12)
	_book.position = from
	_book.modulate.a = .2
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_book, "scale", Vector2.ONE, .34)
	_tween.tween_property(_book, "rotation", 0.0, .34)
	_tween.tween_property(_book, "position", Vector2.ZERO, .34)
	_tween.tween_property(_book, "modulate:a", 1.0, .2)


## Where the mage is on the screen, in this control's units.
func _mage_screen() -> Vector2:
	if world == null or world.player == null: return size / 2
	return get_viewport().get_canvas_transform() * world.player.global_position / get_global_transform_with_canvas().get_scale()


## Close the book: it shrinks back into the mage, then the game goes on.
func close() -> void:
	if mode == "": return
	mode = ""
	Sound.play("book_close")
	if _tween: _tween.kill()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_book.pivot_offset = _book.size / 2
	_tween.tween_property(_book, "scale", Vector2.ONE * .04, .26)
	_tween.tween_property(_book, "rotation", deg_to_rad(10), .26)
	_tween.tween_property(_book, "position", _mage_screen() - size / 2, .26)
	_tween.tween_property(_book, "modulate:a", 0.0, .26)
	_tween.chain().tween_callback(func():
		hide()
		Kit.clear(self)
		Run.quiet = false
		Run.mode = "play"
		Save.save()
		resume.emit())


## Rebuild what is shown (after any change), keeping the focus where it was.
func refresh() -> void:
	var f := get_viewport().gui_get_focus_owner()
	_focus_key = f.get_meta("key", "") if f else ""
	_build()


func _build() -> void:
	Kit.clear(self)
	if tab != "make" or mode != "open":
		page = "info"
		draft = {}
	var dim := BookBackdrop.new()
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	_book = Control.new()
	_book.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_book.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_book)
	if mode == "cover": _build_cover()
	else: _build_open()
	_restore_focus.call_deferred()


func _restore_focus() -> void:
	var bs := find_children("*", "Control", true, false).filter(func(c): return c.focus_mode != FOCUS_NONE and c.is_visible_in_tree())
	if _focus_key != "":
		for c in bs:
			if c.get_meta("key", "") == _focus_key:
				c.grab_focus()
				return
	# else the first thing on the right page, or the cover's first button
	for c in bs:
		if c.get_meta("first", false):
			c.grab_focus()
			return
	if bs: bs[0].grab_focus()


## Tab shuts the book (from the cover, opens it): taken here, before it goes round the buttons.
func _input(e: InputEvent) -> void:
	if mode == "" or not visible or not e.is_action_pressed("book_open") or e.is_echo(): return
	if birth.visible or NamePad.me.visible or get_viewport().gui_get_focus_owner() is LineEdit: return
	if mode == "cover": open_section(sec)
	else: close()
	get_viewport().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if mode == "" or not visible: return
	if e is InputEventKey and get_viewport().gui_get_focus_owner() is LineEdit and not e.is_action_pressed("ui_cancel"): return
	var done := true
	if e.is_action_pressed("ui_cancel") and mode == "open" and tab == "make" and page != "info": show_page("info", "slot:%d" % slot_sel)
	elif e.is_action_pressed("book") or e.is_action_pressed("ui_cancel"): close()
	elif e.is_action_pressed("tab_prev") and mode == "open": turn(-1)
	elif e.is_action_pressed("tab_next") and mode == "open": turn(1)
	elif e.is_action_pressed("book_section"): open_section(SEC_ORDER[(SEC_ORDER.find(sec) + 1) % 3] if mode == "open" else "spells")
	else:
		done = false
		for s in SEC_ORDER:
			if e.is_action_pressed("book_" + s):
				done = true
				if mode == "open" and sec == s: close()
				else: open_section(s)
	if done: accept_event()


## Another right page in Spells, with the focus on what it is for.
func show_page(p: String, focus: String) -> void:
	page = p
	_focus_key = focus
	_build()


## Q and E: the tab before or after, turning the page.
func turn(d: int) -> void:
	var tabs: Array = SECS[sec].tabs
	var i := tabs.map(func(x): return x[0]).find(tab)
	set_tab(tabs[(i + d + tabs.size()) % tabs.size()][0], d)


func set_tab(t: String, d := 1) -> void:
	if t == tab: return
	tab = t
	sel_tab[sec] = t
	gsel = ""
	deed_full = ""
	_focus_key = ""
	_build()
	for p in _pages: p.turn_in(d)


## From one page to another of the same section: a quest to whoever gave it, someone to their quest or deed.
func go(t: String, sel: String) -> void:
	tab = t
	sel_tab[sec] = t
	gsel = sel
	deed_full = ""
	_focus_key = ""
	Sound.play("ui_click")
	_build()
	for p in _pages: p.turn_in(1)


# ---------- the cover ----------
func _build_cover() -> void:
	var h := minf(size.y * .88, Kit.px(760))
	var w := h * .76
	var at := (size - Vector2(w, h)) / 2 + Vector2(-Kit.px(30), 0)
	var cover := Cover.new()
	cover.leather = leather()
	cover.position = at
	cover.size = Vector2(w, h)
	_book.add_child(cover)
	_cover = cover
	var clasp := BookClose.new()
	clasp.shut = true
	clasp.leather = leather()
	clasp.tooltip_text = tr("Open the book")
	clasp.place(cover.size)
	clasp.pressed.connect(func(): open_section(sec))
	cover.add_child(clasp)
	# the back cover, a little past the pages and under the ribbons
	var back := Control.new()
	back.mouse_filter = MOUSE_FILTER_IGNORE
	back.position = at
	var lb := leather()
	back.draw.connect(func():
		var r := Rect2(Vector2(w / 2, 0), Vector2(w / 2 + Kit.px(12), h))
		for i in 4: Look.rrect(back, r.grow(Kit.px(4) * (4 - i)), Kit.px(14), Color(0, 0, 0, .07))
		Look.rrect(back, r, Kit.px(12), lb.lerp(Color.BLACK, .62))
		Look.rrect_line(back, r, Kit.px(12), Color(0, 0, 0, .5), 2))
	_book.add_child(back)
	back.size = Vector2(w, h)
	_add_leaves(back, w - Kit.px(1), Kit.px(5), h - Kit.px(10), w + Kit.px(12), "", LEAF_SHUT)
	_book.move_child(back, 0)
	var v := Kit.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.position = Vector2(w * .12, h * .04)
	v.size = Vector2(w * .79, h * .92)
	cover.add_child(v)
	var t := Kit.label(tr("Grimoire"), 46, Color("#f0d78f"), Look.TITLE)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_constant_override("outline_size", 0)
	t.add_theme_color_override("font_shadow_color", Color("#6b5020"))
	t.add_theme_constant_override("shadow_offset_y", 1)
	t.add_theme_constant_override("shadow_offset_x", 0)
	v.add_child(t)
	var learned := MagicData.ELS.filter(func(e): return Rules.unlocked(e)).size()
	var sub := Kit.label(tr("of {name} · level {lvl} · {n} of 10 runes").format({"name": Save.d.get("name", tr("a wandering mage")), "lvl": Save.d.lvl, "n": learned}), 15, Color("#efe6ff", .85), Look.BODY_ITALIC)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var rc := RuneCircle.new("el")
	rc.custom_minimum_size = Vector2.ONE * minf(w * .79, h * .56)
	rc.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(rc)
	var fill := Kit.spacer()
	fill.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(fill)
	var bb := Kit.vbox(8)
	bb.custom_minimum_size.x = minf(w * .64, Kit.px(320))
	bb.size_flags_horizontal = SIZE_SHRINK_CENTER
	v.add_child(bb)
	var lt := leather()
	var b1 := Kit.button(tr("Resume") + "   " + Controls.prompt("book"), close, "cover")
	Kit.style(b1, "cover", 0, lt)
	b1.set_meta("first", true)
	bb.add_child(b1)
	var b2 := Kit.button(tr("Options"), func(): options.emit(), "cover")
	Kit.style(b2, "cover", 0, lt)
	bb.add_child(b2)
	var b3 := Kit.button(tr("Save and return to the title"), func():
		mode = ""
		hide()
		Kit.clear(self)
		Run.quiet = false
		quit_to_title.emit(), "cover")
	Kit.style(b3, "cover", 0, lt)
	bb.add_child(b3)
	var saved := Kit.label(tr("Your game also saves on its own every few seconds."), 12, Color("#efe6ff", .6))
	saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(saved)


# ---------- the open book ----------
func _build_open() -> void:
	var w := minf(Kit.px(1320), size.x - Kit.px(250))
	var h := minf(size.y * .9, Kit.px(900)) - Kit.px(30)
	var at := Vector2((size.x - w) / 2 - Kit.px(55), (size.y - h) / 2 + Kit.px(15))
	# the leather shows all round the pages, wide enough for its brass corners and its clasp
	var more := Kit.px(10)
	at -= Vector2.ONE * more
	w += more * 2
	h += more * 2
	var spread := Spread.new()
	spread.leather = leather()
	spread.position = at
	spread.size = Vector2(w, h)
	_book.add_child(spread)
	_add_tabs(at, w)
	var night := NIGHT.has(tab)
	_pages.clear()
	var inner := Rect2(Vector2(Kit.px(28), Kit.px(26)), Vector2(w - Kit.px(56), h - Kit.px(52)))
	var built := BookPages.build(self)
	var stack := Kit.px(LEAF * 3)
	for k in [3, 2, 1]:
		var leaf := Leaf.new()
		leaf.deep = k
		leaf.left = true
		leaf.position = Vector2(inner.position.x + stack - Kit.px(LEAF * k), inner.position.y)
		leaf.size = Vector2(Kit.px(40), inner.size.y)
		spread.add_child(leaf)
	_add_leaves(spread, inner.end.x - stack, inner.position.y, inner.size.y, w, sec)
	inner = inner.grow_individual(-stack, 0, -stack, 0)
	for i in 2:
		var p := BookPage.new()
		p.night = night
		p.left = i == 0
		p.position = inner.position + Vector2(inner.size.x / 2 * i, 0)
		p.size = Vector2(inner.size.x / 2, inner.size.y)
		spread.add_child(p)
		p.set_content(built[i])
		_pages.append(p)
	var x := BookClose.new()
	x.tooltip_text = tr("Close the book (Esc)")
	x.leather = leather()
	x.place(spread.size)
	x.pressed.connect(close)
	spread.add_child(x)


func _add_tabs(at: Vector2, w: float) -> void:
	_tabs = Kit.hbox(4)
	_tabs.alignment = BoxContainer.ALIGNMENT_END
	_tabs.position = at + Vector2(Kit.px(62), -Kit.px(34))
	_tabs.size = Vector2(w, Kit.px(34))
	_tabs.alignment = BoxContainer.ALIGNMENT_BEGIN
	_book.add_child(_tabs)
	var pad := Controls.device == Controls.Device.PAD
	_tabs.add_child(_kbd(Controls.prompt("tab_prev") if pad else "Q"))
	for t in SECS[sec].tabs:
		var on: bool = t[0] == tab
		var label := tr(t[1])
		var b := Kit.button(label, func(): set_tab(t[0], 1 if SECS[sec].tabs.map(func(z): return z[0]).find(t[0]) > SECS[sec].tabs.map(func(z): return z[0]).find(tab) else -1), "tabon" if on else "tab")
		Kit.style(b, "tabon" if on else "tab", 0, leather())
		b.size_flags_vertical = SIZE_SHRINK_END
		b.focus_mode = FOCUS_NONE
		if t[0] == "tree" and Rules.points_free() > 0:
			var dot := Kit.label(str(Rules.points_free()), 11, Color("#2a1a08"), Look.BODY_BOLD)
			dot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			dot.add_theme_stylebox_override("normal", Kit.box(Look.GOLD, Color(0, 0, 0, 0), 9, 0, Vector4(5, 0, 5, 0)))
			dot.custom_minimum_size = Vector2(Kit.px(18), Kit.px(18))
			b.add_child(dot)
			b.resized.connect(func(): dot.position = Vector2(b.size.x - dot.size.x - Kit.px(8), (b.size.y - dot.size.y) / 2 - Kit.px(1)))
			# room for the points on the right of the tab, as wide as the number needs (spaces were too few for "15")
			var room := maxf(dot.get_minimum_size().x, Kit.px(18)) + Kit.px(6)
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				var sb := b.get_theme_stylebox(st)
				if sb:
					sb = sb.duplicate()
					sb.content_margin_right += room
					b.add_theme_stylebox_override(st, sb)
		if (t[0] == "beasts" and Bestiary.unread() > 0) or (t[0] == "people" and People.unread() > 0) or (t[0] == "quests" and Rumours.unread() > 0):
			# something unread there: a small gold dot on the tab
			var mark := Control.new()
			mark.mouse_filter = MOUSE_FILTER_IGNORE
			mark.draw.connect(func(): mark.draw_circle(Vector2(b.size.x - Kit.px(7), Kit.px(8)), Kit.px(4), Look.GOLD, true, -1, true))
			b.add_child(mark)
		_tabs.add_child(b)
	_tabs.add_child(_kbd(Controls.prompt("tab_next") if pad else "E"))


func _kbd(t: String) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_bottom", roundi(Kit.px(8)))
	m.add_theme_constant_override("margin_left", roundi(Kit.px(4)))
	m.add_theme_constant_override("margin_right", roundi(Kit.px(4)))
	m.size_flags_vertical = SIZE_SHRINK_END
	m.add_child(Kit.kbd(t))
	return m


## The leaves of the book under the page you see, with the three bookmarks coming out from between them, each from its
## own depth: the open section's from right under the page, the others from further down. On `on`, whose leather ends
## at `edge`; the page (or the cover) ends at `from` and each leaf shows a little past the one above it.
const LEAF := 7.5
const LEAF_SHUT := 3.0

func _add_leaves(on: Control, from: float, top: float, h: float, edge: float, active: String, step := LEAF) -> void:
	var order := SEC_ORDER.duplicate()
	if active != "":
		order.erase(active)
		order.push_front(active)
	for k in [3, 2, 1]:
		var leaf := Leaf.new()
		leaf.deep = k
		leaf.position = Vector2(from - Kit.px(40), top)
		leaf.size = Vector2(Kit.px(40 + step * k), h)
		leaf.step = step
		on.add_child(leaf)
		var x := from + Kit.px(step * (k - 1))
		_add_ribbon(on, order[k - 1], x, edge, active, from + Kit.px(step * 3))
		# the shade of what lies on it, on the ribbon and on the leaf alike
		var shade := Control.new()
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		shade.position = Vector2(x, top)
		shade.draw.connect(func():
			var d := Kit.px(step + 3)
			shade.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(d, 0), Vector2(d, h), Vector2(0, h)]),
				PackedColorArray([Color(.1, .05, 0, .55), Color(.1, .05, 0, 0), Color(.1, .05, 0, 0), Color(.1, .05, 0, .55)])))
		on.add_child(shade)


func _add_ribbon(on: Control, s: String, from: float, edge: float, active: String, leaves: float) -> void:
	# (how far down the book, how much longer than its words need, how tilted)
	var spot: Array = {"spells": [.115, 8, -1.6], "self": [.21, 0, 1.3], "journal": [.33, 14, -.7]}[s]
	var rb := Ribbon.new()
	rb.sec = s
	rb.on = s == active
	rb.color = Color(SECS[s].c)
	rb.text = tr(SECS[s].name)
	rb.key = Controls.prompt("book_" + s) if Controls.device == Controls.Device.KEYBOARD else ""
	# (it starts well under the leaf above it, so that its tilt never shows its end)
	rb.tucked = Kit.px(12)
	rb.lip = edge - from + rb.tucked
	rb.drop = leaves - from + rb.tucked
	rb.size = Vector2(rb.long() + Kit.px(spot[1]), Kit.px(38))
	rb.position = Vector2(from - rb.tucked, on.size.y * spot[0])
	rb.rotation = deg_to_rad(spot[2])
	rb.pressed.connect(func():
		if mode == "open" and sec == s: return
		open_section(s))
	on.add_child(rb)


# ---------- drawing ----------
## The dark wash over the world behind the book.
class BookBackdrop:
	extends Control
	func _ready() -> void: mouse_filter = MOUSE_FILTER_STOP
	func _draw() -> void:
		var c := size / 2
		var R := size.length() * .5
		draw_rect(Rect2(Vector2.ZERO, size), Color("#05040c", .5))
		for i in 16:
			var f := i / 16.0
			draw_circle(c, R * (1 - f), Color("#05040c", .03 * (1 - f)))


## Leather: a radial sheen from the top left, darker to the edges (the browser's --l1, --l2, --l3).
static func leather_tex(l: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0, .45, .85, 1])
	var l1 := l.lerp(Color.WHITE, .088)
	var l2 := l.lerp(Color.BLACK, .48)
	var l3 := l.lerp(Color.BLACK, .7)
	g.colors = PackedColorArray([l1, l2, l3, l3])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(.34, .22)
	t.fill_to = Vector2(1.2, .9)
	t.width = 256
	t.height = 256
	return t


class Cover:
	extends Control
	var leather := Color("#7d5cc0")
	var _tex: GradientTexture2D
	var _brass := BookClose.brass_tex()

	func _ready() -> void:
		_tex = Book.leather_tex(leather)
		mouse_filter = MOUSE_FILTER_STOP

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		# shadow and leather
		for i in 6: Look.rrect(self, r.grow(Kit.px(4) * (6 - i)).grow_side(SIDE_TOP, -Kit.px(16)), Kit.px(16), Color(0, 0, 0, .05))
		Look.rrect_tex(self, r, Kit.px(12), _tex, leather.lerp(Color.BLACK, .5))
		# the spine, seen from above: only a strip where the leather turns down, the groove it folds along, and the
		# ends of its bands coming onto the cover
		var sp := Kit.px(15)
		var rad := Kit.px(12)
		for k in 15:
			var x0 := sp * k / 15.0
			var up := rad - sqrt(maxf(0, rad * rad - pow(rad - minf(x0 + sp / 15.0, rad), 2)))
			draw_rect(Rect2(x0, up, sp / 15.0, size.y - up * 2), Color(0, 0, 0, .55 * pow(1 - k / 15.0, 1.3)))
		var gx := sp + Kit.px(5)
		for k in 5: draw_rect(Rect2(gx + (k - 2) * Kit.px(1.6), 1, Kit.px(1.6), size.y - 2), Color(0, 0, 0, [.08, .2, .3, .16, .05][k]))
		draw_rect(Rect2(gx + Kit.px(4.5), 1, Kit.px(1.4), size.y - 2), Color(1, .85, .8, .1))
		for k in range(1, 6):
			var y := size.y * k * .1667
			# (raised: lit along the top, and gone into the groove at one end and round the edge at the other)
			var hb := Kit.px(3.5)
			var xs := [1.0, sp * .45, sp, gx]
			draw_rect(Rect2(1, y + hb, gx - 1, Kit.px(2.5)), Color(0, 0, 0, .35))
			for q in 3:
				for e in [[-hb, 0.0, Color("#e2c47c"), Color("#c09a50")], [0.0, hb, Color("#c09a50"), Color("#6b5020")]]:
					var d0: float = [.72, .22, 0.0, .6][q]
					var d1: float = [.72, .22, 0.0, .6][q + 1]
					draw_polygon(PackedVector2Array([Vector2(xs[q], y + e[0]), Vector2(xs[q + 1], y + e[0]), Vector2(xs[q + 1], y + e[1]), Vector2(xs[q], y + e[1])]),
						PackedColorArray([e[2].darkened(d0), e[2].darkened(d1), e[3].darkened(d1), e[3].darkened(d0)]))
		# edges
		Look.rrect_line(self, r, rad, Color(0, 0, 0, .45), 2)
		# its brass corners, only where it opens (the other two you see open are the back cover's)
		BookClose.corners(self, r, _brass, false)


class Spread:
	extends Control
	var leather := Color("#7d5cc0")
	var _tex: GradientTexture2D
	var _brass := BookClose.brass_tex()

	func _ready() -> void:
		_tex = Book.leather_tex(leather)
		mouse_filter = MOUSE_FILTER_STOP

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		for i in 6: Look.rrect(self, r.grow(Kit.px(4) * (6 - i)), Kit.px(18), Color(0, 0, 0, .05))
		Look.rrect_tex(self, r, Kit.px(14), _tex, leather.lerp(Color.BLACK, .5))
		Look.rrect_line(self, r, Kit.px(14), Color(0, 0, 0, .45), 2)
		BookClose.corners(self, r, _brass)
		# the spine under the pages: the two grooves it folds along, where the leather shows
		var edge := Kit.px(26)
		for side in [-1, 1]:
			for q in 5:
				var x: float = size.x / 2 + side * Kit.px(15) + (q - 2) * Kit.px(1.6)
				var c := Color(0, 0, 0, [.08, .2, .32, .2, .08][q])
				draw_rect(Rect2(x, 1, Kit.px(1.6), edge), c)
				draw_rect(Rect2(x, size.y - edge - 1, Kit.px(1.6), edge), c)


## The edge of some leaves, seen past the page (or the leaves) on top of them.
class Leaf:
	extends Control
	var deep := 1
	var step := Book.LEAF
	var left := false

	func _ready() -> void: mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Color("#eadcb8").darkened(.07 * (deep - 1))
		draw_rect(Rect2(Vector2.ZERO, size), c)
		var x := 0.0 if left else size.x
		var way := 1 if left else -1
		draw_line(Vector2(x + way * .5, 0), Vector2(x + way * .5, size.y), Color("#7a5f34", .8), 1)
		if step > 5: draw_line(Vector2(x + way * (Kit.px(step * .5) + .5), 0), Vector2(x + way * (Kit.px(step * .5) + .5), size.y), Color("#7a5f34", .55), 1)
		if not left: return
		# the shade of what lies on it
		var sh := x + way * Kit.px(step)
		for k in 3: draw_rect(Rect2(sh - way * k - 1, 0, 1, size.y), Color(.25, .16, .05, .4 - .13 * k))


## A bookmark ribbon: a coloured strip with a notched end, an icon, the section's name and its key.
class Ribbon:
	extends Button
	## Where it comes out from under the leaf above it, where the leaves end under it, and where the book does.
	var tucked := 0.0
	var drop := 0.0
	var lip := 28.0
	const NOTCH := 14.0
	var sec := ""
	var on := false
	var color := Color.RED
	var key := ""
	# kept here: a texture only _draw holds is freed before it is shown, and leaves a white square
	var _tex: Texture2D
	var _hover := false

	func _ready() -> void:
		flat = true
		# (the theme's margins and letters would make it taller than asked)
		for k in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(k, StyleBoxEmpty.new())
		add_theme_font_size_override("font_size", 1)
		texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		focus_mode = FOCUS_NONE
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
		pivot_offset = Vector2(0, size.y / 2)
		mouse_entered.connect(func(): _hover = true; queue_redraw())
		mouse_exited.connect(func(): _hover = false; queue_redraw())

	func _draw() -> void:
		var dx := Kit.px((14 if on else 0) + (6 if _hover else 0))
		var w := size.x + dx
		var h := size.y
		var s := Kit.px(1)
		var poly := PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w - NOTCH * s, h / 2), Vector2(w, h), Vector2(0, h)])
		# its shadow: close on the book, further off and softer on the ground
		draw_colored_polygon(PackedVector2Array([Vector2(tucked, h), Vector2(lip, h), Vector2(lip, h + 3 * s), Vector2(tucked, h + 3 * s)]), Color(0, 0, 0, .3))
		for k in 6:
			var o := Vector2(2 + k * .5, 3 + k * 2) * s
			draw_colored_polygon(PackedVector2Array([Vector2(lip, 0), poly[1] + o, poly[2] + o, poly[3] + o, Vector2(lip, h) + Vector2(0, o.y)]), Color(0, 0, 0, .085))
		var c := color.lightened(.08) if _hover else color
		draw_colored_polygon(poly, c)
		# cloth: its threads, a hem woven tighter along each side, and two soft folds
		for k in range(1, 10): draw_line(Vector2(0, k * h / 10), Vector2(w - NOTCH * s * (1 - absf(k / 5.0 - 1)) - 1.5 * s, k * h / 10), Color(0, 0, 0, .07) if k % 2 else Color(1, 1, 1, .045), 1, true)
		for y in [3.5 * s, h - 3.5 * s]: draw_line(Vector2(0, y), Vector2(w - 5 * s, y), Color(c.darkened(.4), .55), 1, true)
		for q in [[.52, .1], [.8, .08]]:
			var fx: float = lip + (w - lip) * q[0]
			_shade(fx - 9 * s, fx, 0, q[1])
			_shade(fx, fx + 5 * s, q[1], 0)
		# where it drops from the leaves to the leather, and from the leather to the ground
		if drop > tucked + 2 * s:
			_shade(drop - 3 * s, drop + 1 * s, 0, .26)
			_shade(drop + 1 * s, drop + 7 * s, .26, 0)
		_shade(lip - 5 * s, lip + 1 * s, 0, .38)
		_shade(lip + 1 * s, lip + 14 * s, .38, 0)
		poly.append(poly[0])
		draw_polyline(poly, c.darkened(.32), 1.3, true)
		var f := Look.BODY_BOLD
		var fs := Kit.fs(14)
		var x := lip + Kit.px(14) + dx * .5
		var mid := h / 2
		_icon(Vector2(x + Kit.px(9), mid))
		x += Kit.px(26)
		var t := text
		draw_string(f, Vector2(x, mid + fs * .36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		x += f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + Kit.px(6)
		if key != "":
			var ks := Kit.fs(10)
			var kw := Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, ks).x + Kit.px(8)
			var kr := Rect2(Vector2(x, mid - Kit.px(8)), Vector2(kw, Kit.px(16)))
			Look.rrect(self, kr, Kit.px(3), Color(0, 0, 0, .35))
			Ink.draw(self, Look.BODY_BOLD, ks, key, kr.get_center(), Color(1, 1, 1, .8))

	## How long it has to be for its words, with some room before the notch.
	func long() -> float:
		var l := lip + Kit.px(14 + 26 + 10 + NOTCH) + Look.BODY_BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(14)).x
		if key != "": l += Kit.px(14) + Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(10)).x
		return l

	func _shade(a: float, b: float, da: float, db: float) -> void:
		draw_polygon(PackedVector2Array([Vector2(a, 0), Vector2(b, 0), Vector2(b, size.y), Vector2(a, size.y)]),
			PackedColorArray([Color(0, 0, 0, da), Color(0, 0, 0, db), Color(0, 0, 0, db), Color(0, 0, 0, da)]))

	func _icon(c: Vector2) -> void:
		match sec:
			"spells": Icons.draw(self, "orb", c, Kit.px(18), Color.WHITE)
			"self":
				_tex = load("res://assets/people/%s.png" % _sprite())
				var s := Kit.px(28)
				# (the mage alone, without the empty margin of the picture: their middle is at (71, 72))
				draw_texture_rect_region(_tex, Rect2(c - Vector2.ONE * s / 2, Vector2.ONE * s), Rect2(25, 26, 92, 92))
			"journal":
				var k := Kit.px(18) / 24.0
				var o := c - Vector2.ONE * 12 * k
				draw_rect(Rect2(o + Vector2(6, 4) * k, Vector2(12, 16) * k), Color("#efe2bf"))
				Look.rrect(self, Rect2(o + Vector2(4, 2.5) * k, Vector2(16, 4) * k), 2 * k, Color("#d8c48a"))
				Look.rrect(self, Rect2(o + Vector2(4, 17.5) * k, Vector2(16, 4) * k), 2 * k, Color("#d8c48a"))
				for yy in [10, 13]: draw_line(o + Vector2(9, yy) * k, o + Vector2(15, yy) * k, Color("#8a6a3a"), 1.4 * k)

	static func _sprite() -> String:
		var race: String = Save.d.get("race", "human")
		return "mage-" + ("" if race == "human" else race + "-") + Save.d.get("robe", "purple") + Guild.cloak()

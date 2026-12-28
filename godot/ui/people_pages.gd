class_name PeoplePages
## The Relationships tab of the Journal (docs/relaciones.md): on the left, a card for each person you have dealings
## with; on the right, their page: who they are, what people say of them, and all there has been between you.

const LINE := Color("#c9b48a")
const PAPER := Color("#fbf6e8")
const INKC := Color("#3b2a1c")
const PENDING := Color("#c9902a")
const DONE := Color("#8a6a3a")


static func T(s: String) -> String: return TranslationServer.translate(s)


static func build(b: Book) -> Array:
	People.sync()
	var groups := People.groups()
	var all := []
	for g in groups: all += g[1]
	if not all.has(b.gsel):
		# first what is unread, then whoever is waiting for you
		var first := all.filter(func(id): return People.rec(id).new) + all.filter(func(id): return not People.pending(id).is_empty()) + all
		b.gsel = first[0] if first else ""
	if b.gsel != "": People.rec(b.gsel).new = false
	var left := BookPages.page([BookPages.h2(T("Relationships")), BookPages.hint(T("The people you have dealings with, and what there is between you."))])
	if all.is_empty(): left.add_child(BookPages.hint(T("Nobody yet. Whoever asks something of you, teaches you or needs your help will have a page here.")))
	for g in groups:
		left.add_child(BookPages.h3(T(g[0])))
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", roundi(Kit.px(8)))
		row.add_theme_constant_override("v_separation", roundi(Kit.px(4)))
		for id in g[1]: row.add_child(_card(b, id))
		left.add_child(row)
	left.ready.connect(_keep_place.bind(left))
	return [left, _page(b, b.gsel) if b.gsel != "" else BookPages.page([])]


static var _at := 0
## The page is built again with every card you pick: the list stays where it was (as in the bestiary).
static func _keep_place(left: Control) -> void:
	for i in 2:
		await left.get_tree().process_frame
		if not is_instance_valid(left): return  # (another page took its place meanwhile)
	var sc: ScrollContainer = left.get_parent().get_parent()
	sc.scroll_vertical = _at
	for c in left.find_children("*", "Button", true, false):
		if c.has_meta("first"): sc.ensure_control_visible(c)


static var _tex := {}
## Someone's portrait, cut to the figure and small enough to be smooth on a card.
static func picture(id: String) -> Texture2D:
	if not _tex.has(id):
		var path := "res://assets/people/portraits/%s.png" % People.npc(id).get("portrait", id)
		var t: Texture2D = null
		if ResourceLoader.exists(path):
			var im: Image = load(path).get_image()
			if im.is_compressed(): im.decompress()
			im = im.get_region(im.get_used_rect())
			if im.get_height() > 480: im.resize(480 * im.get_width() / im.get_height(), 480, Image.INTERPOLATE_LANCZOS)
			im.generate_mipmaps()
			t = ImageTexture.create_from_image(im)
		_tex[id] = t
	return _tex[id]


## The figure standing at the bottom of a box, whole.
static func _stand(c: CanvasItem, id: String, box: Rect2) -> void:
	var t := picture(id)
	if t == null: return
	var sz := t.get_size() * minf(box.size.x / t.get_width(), box.size.y / t.get_height())
	c.draw_texture_rect(t, Rect2(Vector2(box.get_center().x - sz.x / 2, box.end.y - sz.y), sz), false)


static func _card(b: Book, id: String) -> Button:
	var on := b.gsel == id
	var c := Button.new()
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	c.custom_minimum_size = Vector2(Kit.px(94), Kit.px(114))
	c.set_meta("key", "person:" + id)
	if on: c.set_meta("first", true)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for s in ["normal", "hover", "pressed", "focus"]: c.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	c.pressed.connect(func():
		var up: Node = c
		while up and not up is ScrollContainer: up = up.get_parent()
		if up: _at = up.scroll_vertical
		b.gsel = id
		Sound.play("ui_click")
		b.refresh())
	for s in [c.mouse_entered, c.mouse_exited, c.focus_entered, c.focus_exited]: s.connect(c.queue_redraw)
	var name := T(People.npc(id).name)
	var waits := not People.pending(id).is_empty()
	var unread: bool = People.rec(id).new
	if waits: c.tooltip_text = T("There is something to be done")
	c.draw.connect(func():
		var lit: bool = on or c.is_hovered() or c.has_focus()
		var f := Rect2(Vector2(1, 1), Vector2(Kit.px(94) - 2, Kit.px(80)))
		c.draw_rect(f, PAPER)
		_stand(c, id, f.grow(-Kit.px(4)))
		c.draw_rect(f, Color("#8a5a2a") if lit else LINE, false, 2.0 if lit else 1.0)
		if waits:
			var o := Vector2(f.end.x - Kit.px(10), f.position.y + Kit.px(10))
			c.draw_circle(o, Kit.px(8), PENDING, true, -1, true)
			Ink.draw(c, Look.BODY_BOLD, Kit.fs(13), "!", o, Color.WHITE)
		if unread: c.draw_circle(f.position + Vector2(5, 5), 3.5, Color("#c0442a"), true, -1, true)
		BestiaryPages._caption(c, name, Look.BODY_BOLD if on else Look.BODY, Kit.px(96), c.size.x))
	return c


static func _plate(id: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(Kit.px(190), Kit.px(186))
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	c.draw.connect(func():
		c.draw_set_transform(Vector2(Kit.px(95), Kit.px(94)), deg_to_rad(-1.6))
		var r := Rect2(-Vector2(Kit.px(88), Kit.px(84)), Vector2(Kit.px(176), Kit.px(168)))
		c.draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(.42, .29, .13, .33))
		c.draw_rect(r, PAPER)
		c.draw_rect(r, LINE, false, 1)
		_stand(c, id, Rect2(r.position + Vector2(Kit.px(10), Kit.px(14)), r.size - Vector2(Kit.px(20), Kit.px(18))))
		c.draw_set_transform(Vector2(Kit.px(95), Kit.px(9)), deg_to_rad(-5))
		c.draw_rect(Rect2(-Kit.px(28), -Kit.px(8), Kit.px(56), Kit.px(16)), Color("#e8dcb8dd"))
		c.draw_set_transform(Vector2.ZERO))
	return c


static func _page(b: Book, id: String) -> Control:
	var n := People.npc(id)
	var rows := [[T("Where to find them"), People.where(id)]]
	if People.since(id) != "": rows.append([T("Between us since"), People.since(id)])
	var taught := People.taught(id)
	if not taught.is_empty(): rows.append([T("Has taught me"), ", ".join(taught)])
	var waits := People.pending(id)
	if not waits.is_empty(): rows.append([T("Still to do"), ", ".join(waits.map(func(x): return x.title))])
	var name := T(n.name)
	var role := T(Adventurers.role(n))
	var top := BookPages.page([BookPages.h2(name)])
	# (someone whose name already says it, like Warden Tobin's or the Contact's, needs no second line)
	if not name.to_lower().contains(role.to_lower()) and role != T("Quests"): top.add_child(BookPages.meta(role))
	top.add_child(BookPages.stats(rows))
	top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head := Kit.hbox(18)
	head.add_child(_plate(id))
	head.add_child(top)
	var v := BookPages.page([head, BookPages.h3(T("Who they are"))])
	for s in People.who(id): v.add_child(Kit.label(s, 16, Color("#4a3420"), Look.BODY_ITALIC, true))
	var told := People.told(id)
	if not told.is_empty():
		v.add_child(BookPages.h3(T("What people say")))
		for s in told: v.add_child(Kit.rich("[b]%s[/b]  %s" % s, 14.5, Kit.PAGE_INK))
	v.add_child(BookPages.h3(T("Between us")))
	var thread := People.thread(id)
	for i in thread.size(): v.add_child(_step(b, thread[i], i == 0, i == thread.size() - 1))
	return v


## One thing in the thread, on its line from the first to the last, with a way to its own page.
static func _step(b: Book, x: Dictionary, first: bool, last: bool) -> Control:
	var row := Kit.hbox(10)
	var m := Control.new()
	m.custom_minimum_size = Vector2(Kit.px(18), Kit.px(38))
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.draw.connect(func():
		var o := Vector2(Kit.px(9), Kit.px(11))
		# (it reaches over the gap between two rows)
		m.draw_line(Vector2(o.x, o.y if first else -Kit.px(10)), Vector2(o.x, o.y if last else m.size.y + Kit.px(10)), LINE, 2)
		m.draw_circle(o, Kit.px(6), PENDING if x.now else DONE, true, -1, true)
		m.draw_circle(o, Kit.px(2.6), PAPER, true, -1, true))
	row.add_child(m)
	var tx := Kit.rich("[b]%s[/b]%s\n%s" % [x.title, "  [color=#a8701a][b]%s[/b][/color]" % T("now~thread") if x.now else "", x.line], 14.5, Kit.PAGE_INK)
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(tx)
	if x.now and x.has("quest"): row.add_child(_link(T("See the quest"), func(): b.go("quests", x.quest)))
	elif x.get("deed", "") != "": row.add_child(_link(T("See the deed"), func(): b.go("deeds", x.deed)))
	return row


static func _link(text: String, fn: Callable) -> Button:
	var l := BookPages.gbtn(text, fn, true)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

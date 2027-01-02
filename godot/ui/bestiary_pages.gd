class_name BestiaryPages
## The bestiary in the Journal (docs/bestiary.md): on the left, a card for each creature under the place where you met
## it; on the right, the page of the one you picked. Drawings go from charcoal to ink to colour as you learn.

const INKC := Color("#3b2a1c")
const LINE := Color("#c9b48a")
const FAINT := Color("#b59a68")
const PAPER := Color("#fbf6e8")
const SEAL := Color("#c9982e")
const PACE := [[68, "slow"], [80, "steady"], [105, "quick"], [9999, "very quick"]]
const SQ := 70.0


static func T(s: String) -> String: return TranslationServer.translate(s)


static func build(b: Book) -> Array:
	# the places you have been, in the order of the world, and the outlaws last
	var places := []
	for z in WorldData.ZONES:
		var p := Bestiary.place_of(z)
		if not places.has(p) and (Save.d.been.has(p) or Save.d.beasts.values().any(func(r): return r.at == p)): places.append(p)
	if Save.d.beasts.keys().any(func(id): return BanditData.KINDS.has(id)): places.append(BestiaryData.OUTLAWS)
	var groups := []
	for p in places:
		var ids := Bestiary.natives(p).filter(func(id): return not Save.d.beasts.has(id) or Save.d.beasts[id].at == p)
		for id in Save.d.beasts:
			if Save.d.beasts[id].at == p and not ids.has(id): ids.append(id)
		groups.append([p, ids])
	var known := []
	for g in groups: known += g[1].filter(func(id): return Save.d.beasts.has(id))
	if not known.has(b.gsel):
		var unread := known.filter(func(id): return Save.d.beasts[id].new)
		b.gsel = "" if known.is_empty() else unread[0] if unread else known[0]
	if b.gsel != "": Save.d.beasts[b.gsel].new = false

	var done := known.filter(func(id): return Bestiary.stage(id) == Bestiary.UNDERSTOOD).size()
	var left := BookPages.page([BookPages.h2(T("Bestiary")),
		BookPages.hint(T("What you know of each creature, written by facing it. {a} seen · {b} understood.").format({"a": known.size(), "b": done}))])
	if known.is_empty(): left.add_child(BookPages.hint(T("Nothing yet. The first creature you see will have its page here.")))
	for g in groups:
		left.add_child(BookPages.h3(Bestiary.place_name(g[0])))
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", roundi(Kit.px(5)))
		row.add_theme_constant_override("v_separation", roundi(Kit.px(4)))
		for id in g[1]: row.add_child(_card(b, id))
		left.add_child(row)
	left.ready.connect(_keep_place.bind(left))
	if beside != b.gsel or not BeastBeside.can(b.gsel): beside = ""
	return [left, BookPages.page([]) if b.gsel == "" else _beside_page(b, b.gsel) if beside != "" else _beast_page(b, b.gsel)]


static var _at := 0
## The creature whose page is turned to the drawing of it beside you.
static var beside := ""
## The page is built again with every card you pick: the list stays where it was, with the picked card in view. (Once laid
## out: until then its height isn't known, and following the focus would throw it to the end.)
static func _keep_place(left: Control) -> void:
	for i in 2:
		await left.get_tree().process_frame
		if not is_instance_valid(left): return  # (another page took its place meanwhile)
	var sc: ScrollContainer = left.get_parent().get_parent()
	sc.scroll_vertical = _at
	for c in left.find_children("*", "Button", true, false):
		if c.has_meta("first"): sc.ensure_control_visible(c)


# ---------- the cards ----------
static func _card(b: Book, id: String) -> Control:
	var k := Bestiary.stage(id)
	var on := b.gsel == id
	var c: Control = Control.new() if k == Bestiary.UNKNOWN else Button.new()
	c.custom_minimum_size = Vector2(Kit.px(94), Kit.px(114))
	var frame := Rect2(Vector2(1, 1), Vector2(Kit.px(94) - 2, Kit.px(80)))
	if k == Bestiary.UNKNOWN:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.draw.connect(func():
			var q := [frame.position, Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]
			for i in 4: c.draw_dashed_line(q[i], q[(i + 1) % 4], FAINT, 1, 5)
			Ink.draw(c, Look.TITLE, Kit.fs(26), "?", frame.get_center(), FAINT))
		return c
	c.set_meta("key", "beast:" + id)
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
	var unread: bool = Save.d.beasts[id].new
	var name := T(Bestiary.name_of(id))
	c.draw.connect(func():
		var lit: bool = on or c.is_hovered() or c.has_focus()
		c.draw_rect(frame, PAPER)
		c.draw_rect(frame, Color("#8a5a2a") if lit else LINE, false, 2.0 if lit else 1.0)
		portrait(c, id, frame.grow(-1.5 if k != Bestiary.GLIMPSED and Dress.has_front(id) else -Kit.px(6)), k, true)
		if lit: c.draw_rect(frame, Color("#8a5a2a"), false, 2.0)
		if k == Bestiary.UNDERSTOOD: _seal(c, frame.end - Vector2(7, 7))
		if unread: c.draw_circle(Vector2(frame.end.x - 5, frame.position.y + 5), 3.5, Color("#c0442a"), true, -1, true)
		_caption(c, name, Look.BODY_BOLD if on else Look.BODY, Kit.px(96), c.size.x))
	return c


## A name under its card: on one line, smaller if need be, or on two.
static func _caption(c: Control, name: String, f: Font, y: float, w: float) -> void:
	var fs := Kit.fs(12.5)
	if f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w: fs = Kit.fs(11.5)
	c.draw_multiline_string(f, Vector2(0, y), name, HORIZONTAL_ALIGNMENT_CENTER, w, fs, 2, INKC)


static func _seal(c: Control, at: Vector2) -> void:
	c.draw_circle(at, 4.5, SEAL, true, -1, true)
	c.draw_circle(at, 2, PAPER, true, -1, true)


# ---------- the drawings ----------
## The creature inside a box, whole, never cut: people, and creatures the Cartographer has drawn, from their pictures, the rest as they look in
## the world today (until the Cartographer draws them).
## `near`: its face, filling the box, for the cards of those you have faced (v0.212); else, whole.
static func portrait(c: CanvasItem, id: String, box: Rect2, k: int, near := false) -> void:
	near = near and k != Bestiary.GLIMPSED and Dress.has_front(id)
	var tex := _picture(id, k, box.size.aspect() if near else 0.0)
	if tex:
		var ts := tex.get_size()
		var sz := ts * minf(box.size.x / ts.x, box.size.y / ts.y)
		c.draw_texture_rect(tex, Rect2(box.get_center() - sz / 2, sz), false, Color(INKC, .72) if k == Bestiary.GLIMPSED else Color.WHITE if k == Bestiary.UNDERSTOOD else Color("#f3dfc0"))
		return
	var d := Bestiary.def_of(id)
	var at := box.get_center()
	var r := minf(box.size.x, box.size.y) / 2 * remap(clampf(d.r, 10, 26), 10, 26, .66, .92)
	var g := RandomNumberGenerator.new()
	g.seed = hash(id)
	if d.get("sip", false) and k != Bestiary.GLIMPSED: return _puddle(c, id, at, minf(box.size.x, box.size.y) / 2, Color(d.c).lightened(.35), k == Bestiary.UNDERSTOOD)
	if k == Bestiary.GLIMPSED:
		# charcoal: a loose dark shape, hatched
		for i in 26:
			var y := -1 + 2 * (i + .5) / 26.0
			var hw := sqrt(maxf(0, 1 - y * y)) * r * g.randf_range(.86, 1.08)
			c.draw_line(at + Vector2(-hw, y * r + r * .1), at + Vector2(hw, y * r - r * .1), Color(INKC, .42), r * .07, true)
		return
	if id in ["beatling", "heap", "deaf"]: return HuntArt.page(c, id, at, minf(box.size.x, box.size.y) / 2)
	if k == Bestiary.UNDERSTOOD: c.draw_circle(at, r, Color(Color(d.c), .85), true, -1, true)
	else:
		for i in 9:
			var y := -1 + 2 * (i + .5) / 9.0
			var hw := sqrt(maxf(0, 1 - y * y)) * r * .95
			c.draw_line(at + Vector2(-hw * .1, y * r + r * .1), at + Vector2(hw, y * r - r * .06), Color(INKC, .22), 1, true)
	for t in 2:
		var pts := PackedVector2Array()
		for i in 40: pts.append(at + Vector2.from_angle(i * TAU / 40) * r * (1 + g.randf_range(-.025, .025) + t * .05))
		pts.append(pts[0])
		c.draw_polyline(pts, Color(INKC, .85 - t * .45), 1.4, true)
	Icons.draw(c, Bestiary.attacks(id)[0].form, at, r * 1.25, Color(1, 1, 1, .92) if k == Bestiary.UNDERSTOOD else Color(INKC, .8))


## A sip in its three layers: its body, what it drank (tinted once you understand it), its rim and its mouths.
static func _puddle(c: CanvasItem, id: String, at: Vector2, r: float, tint: Color, colour: bool) -> void:
	var box := Rect2(at - Vector2(r, r), Vector2(r, r) * 2)
	var col := Color.WHITE if colour else Color(1, .97, .9, .72)
	for k in ["body", "drank", "top"]: c.draw_texture_rect(SipArt.tex("page-%s-%s" % [id, k]), box, false, (Color(tint, .95) if colour else Color(.55, .5, .46, .8)) if k == "drank" else col)


## Creatures the Cartographer has drawn from above.
const PICTURES := {"frostworm": "foes/night/page-frostworm", "icespider": "foes/night/page-icespider", "windweasel": "foes/night/page-windweasel", "nightjar": "foes/night/page-nightjar", "sickles": "foes/night/page-sicklejar", "forgemother": "forge/mother-stand-hot", "minegolem": "deep/mine/golem-stand", "stoneheart": "deep/mine/heart-stand-whole",
	"wisp": "foes/wisp-s6", "lurker": "foes/lurker-half", "archer": "foes/archer-attack",
	"imp": "foes/forge/page-imp", "ironimp": "foes/forge/page-ironimp", "cinderling": "foes/forge/page-cinderling", "flarecaller": "foes/forge/page-flarecaller", "emberlancer": "foes/forge/page-emberlancer", "forgegolem": "foes/forge/page-forgegolem",
	"inkling": "foes/water/page-inkling", "paperfrog": "foes/water/page-paperfrog", "penfish": "foes/water/page-penfish", "scrollsnake": "foes/water/page-scrollsnake", "octoreader": "foes/water/page-octoreader", "inkcrab": "foes/water/page-inkcrab", "droplet": "foes/water/page-droplet", "eelstrike": "foes/water/page-eelstrike", "jelly": "foes/water/page-jelly"}      # (these, from above until they have a portrait)
static var _pictures := {}
## A picture cut to what is drawn in it; without colour until the creature is understood. Null when it has none.
static func _picture(id: String, k: int, near := 0.0) -> Texture2D:
	var d := Bestiary.def_of(id)
	var path: String = "res://assets/people/portraits/%s.png" % d.person if d.has("person") else Dress.front(id) if Dress.has_front(id) else "res://assets/" + PICTURES[id] + ".webp" if PICTURES.has(id) else ""
	if path == "" or not ResourceLoader.exists(path): return null
	var grey := k != Bestiary.UNDERSTOOD
	var key: String = path + str(grey) + ("%.2f" % near if near > 0 else "")
	if not _pictures.has(key):
		var im: Image = load(path).get_image()
		if im.is_compressed(): im.decompress()
		if near > 0:
			# (as wide as its card, round its close-up)
			var q := Dress.close(id)
			var high: float = q[2] * im.get_width()
			var wide := minf(high * near, im.get_width())
			im = im.get_region(Rect2i(Rect2(clampf(q[0] * im.get_width() - (wide - high) / 2, 0, im.get_width() - wide), minf(q[1] * im.get_height(), im.get_height() - high), wide, high)))
		else: im = im.get_region(im.get_used_rect())
		if im.get_height() > 480: im.resize(480 * im.get_width() / im.get_height(), 480, Image.INTERPOLATE_LANCZOS)
		if grey:
			im.convert(Image.FORMAT_LA8)
			im.convert(Image.FORMAT_RGBA8)
			im.adjust_bcs(1.25, .9, 1)
		im.generate_mipmaps()
		_pictures[key] = ImageTexture.create_from_image(im)
	return _pictures[key]


## The big drawing at the top of a page, pasted in, with a caption.
static func _plate(id: String, k: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(Kit.px(190), Kit.px(200))
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var cap: String = {Bestiary.GLIMPSED: "in charcoal: glimpsed", Bestiary.FACED: "in ink: faced", Bestiary.UNDERSTOOD: "in colour: understood"}[k]
	# (in Spanish, a creature is feminine and an outlaw is not)
	cap = T(cap + "~p" if Bestiary.def_of(id).has("person") else cap)
	c.draw.connect(func():
		HuntArt.askew = Transform2D(deg_to_rad(-1.6), Vector2(Kit.px(95), Kit.px(94)))
		c.draw_set_transform_matrix(HuntArt.askew)
		var r := Rect2(-Vector2(Kit.px(88), Kit.px(84)), Vector2(Kit.px(176), Kit.px(168)))
		c.draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(.42, .29, .13, .33))
		c.draw_rect(r, PAPER)
		c.draw_rect(r, LINE, false, 1)
		# (the tape stays above the drawing, never over a head)
		# (close up while you only know its blows; whole once you understand it)
		portrait(c, id, Rect2(r.position + Vector2(Kit.px(12), Kit.px(16)), r.size - Vector2(Kit.px(24), Kit.px(26))), k, k == Bestiary.FACED)
		if k == Bestiary.UNDERSTOOD: _seal(c, r.end - Vector2(9, 9))
		HuntArt.askew = Transform2D()
		c.draw_set_transform(Vector2(Kit.px(95), Kit.px(9)), deg_to_rad(-5))
		c.draw_rect(Rect2(-Kit.px(28), -Kit.px(8), Kit.px(56), Kit.px(16)), Color("#e8dcb8dd"))
		c.draw_set_transform(Vector2.ZERO)
		c.draw_string(Look.BODY_ITALIC, Vector2(0, Kit.px(196)), cap, HORIZONTAL_ALIGNMENT_CENTER, c.size.x, Kit.fs(13), Kit.PAGE_HINT))
	return c


# ---------- the page ----------
static func _beast_page(b: Book, id: String) -> Control:
	var r := Bestiary.rec(id)
	var d := Bestiary.def_of(id)
	var k := Bestiary.stage(id)
	var tier := Bestiary.tier(id)
	var person := d.has("person")
	var once := BestiaryData.ONCE.has(id) or BestiaryData.HUNTED.has(id)
	var v := BookPages.page([_head(id, k)])
	if Dress.both(id): v.add_child(_other(b, id))

	# what it does to you
	var all := Bestiary.attacks(id)
	var magic: bool = all.any(func(a): return a.el != "")
	v.add_child(BookPages.h3(T("Its magic" if magic else "How it fights")))
	var seen := all.filter(func(a): return Bestiary.points(id, a.el, a.form) > 0)
	for a in seen: v.add_child(_attack(id, a))
	if seen.is_empty(): v.add_child(_blank(T("It hasn't used anything on you yet. What it uses will be written here.")))
	elif seen.size() < all.size(): v.add_child(_blank(T("It has something else it hasn't shown you.")))

	# what there is to find out about a master
	if BestiaryData.FACTS.has(id):
		v.add_child(BookPages.h3(T("What you have found out")))
		for f in BestiaryData.FACTS[id]:
			if r.facts.has(f[0]): v.add_child(_fact(T(f[1]), T(f[2])))
		for f in BestiaryData.FACTS[id]:
			if not r.facts.has(f[0]):
				# one question at a time
				v.add_child(_unknown(T(f[3])))
				break

	# what it is made of, and what your elements do to it
	var nature := Natures.of(id)
	if nature != "" and k >= Bestiary.FACED:
		v.add_child(BookPages.h3(T("What you have found out")))
		v.add_child(_fact(T(NatureData.NATURES[nature].name), ""))
		var row: Dictionary = NatureData.TABLE[nature]
		var known: Array = row.keys().filter(func(key): return Natures.known(id, key))
		for el: String in known: v.add_child(_fact("%s · %s" % [T(MagicData.ELEMENTS[el.get_slice("/", 0)].name), T(NatureData.WORDS[row[el][0]])], T(row[el][1])))
		# one question, about magic you have
		for el: String in row:
			if not known.has(el) and Rules.unlocked(el.get_slice("/", 0)):
				v.add_child(_unknown(T("And with {el}?").format({"el": T(MagicData.ELEMENTS[el.get_slice("/", 0)].name).to_lower()})))
				break

	v.add_child(BookPages.h3(T("What it is like")))
	if k == Bestiary.GLIMPSED: v.add_child(_unknown(T("You will know once you face it.")))
	else:
		if id == "nightjar": v.add_child(_fact(T("Keeps still"), T("It goes for nobody. It flies off if you tread on it, or strike it.")))
		elif tier != "boss" and not person and not once: v.add_child(_fact(T("Notices you"), T("Some {n} paces away, and calls those near it.").format({"n": roundi(360 / SQ)})))
		if id == "frostworm": v.add_child(_fact(T("Hides"), T("Under the ice, and nothing reaches it there. It hates fire.")))
		if d.get("hidden", false): v.add_child(_fact(T("Hides"), T("You hardly see it until you are close.")))
		if id != "nightjar": v.add_child(_fact(T("How close"), _distance(all)))
		if SpireData.FLYERS.has(id): v.add_child(_fact(T("Flies"), T("It crosses the open air.")))
		if person: v.add_child(_fact(T("In its camp"), T("If one sees you, the rest come a moment later.")))
		if person and id != "cultist": v.add_child(_fact(T("Giving up"), T("Badly hurt, it may drop its weapon.")))
		if id == "cultist": v.add_child(_fact(T("Its magic"), T("The magic of its camp: it changes from one to another.")))
		if (tier == "boss" and not once) or all.any(func(a): return a.el == "fire"): v.add_child(_fact(T("Lava"), T("Does it a quarter of the harm.")))
		if tier != "normal": v.add_child(_fact(T("Control"), T("Stuns, freezes, roots and shoves work less on it each time, for a while.")))
		elif int(r.elite) > 0: v.add_child(_fact(T("Elite"), T("Three times the health, blows 40% harder, and it resists being stunned, frozen, rooted or shoved.")))

	if k != Bestiary.GLIMPSED: _size(b, id, v)
	if not Bestiary.only(id) and (k == Bestiary.FACED or r.get("clean", false)): _whole(id, k, v)
	v.add_child(BookPages.h3(T("In your own hand")))
	for i in (2 if k == Bestiary.UNDERSTOOD else 1): v.add_child(Kit.label(T(BestiaryData.NOTES[id][i]), 16, Color("#4a3420"), Look.BODY_ITALIC, true))
	if Bestiary.worn(id): v.add_child(Kit.label(T(BestiaryData.WORN[id]), 16, Color("#4a3420"), Look.BODY_ITALIC, true))
	if k == Bestiary.UNDERSTOOD:
		v.add_child(Kit.gap(2))
		var got := Bestiary.lessons(id)
		if BestiaryData.ONCE.has(id): v.add_child(BookPages.hint(T("The lamps burn again, and none have come up since.")))
		elif got.is_empty() or Bestiary.gain_of(id) <= 0: v.add_child(BookPages.hint(T("Now you see its attacks coming.")))
		else: v.add_child(BookPages.hint(T("It taught you {what}, and now you see its attacks coming.").format({"what": Bestiary.names_of(got)})))
	return v


## What is left to know it whole (v0.218): its attacks, victories, and one without a scratch. Once understood, only that last one stays.
static func _whole(id: String, k: int, v: Control) -> void:
	var suf := "~p" if Bestiary.def_of(id).has("person") else ""
	v.add_child(BookPages.h3(T("To know it whole" + suf)))
	if k != Bestiary.UNDERSTOOD:
		var all := Bestiary.attacks(id)
		var got := all.filter(func(a): return Bestiary.reads(id, a.el, a.form)).size()
		var must: int = Bestiary.know(id).n
		v.add_child(_mark(got == all.size(), T("Its attacks understood" + suf), "" if got == all.size() else T("{a} of {b}").format({"a": got, "b": all.size()})))
		v.add_child(_mark(Bestiary.downed(id) >= must, T("Victories"), "" if Bestiary.downed(id) >= must else T("{a} of {b}").format({"a": Bestiary.downed(id), "b": must})))
	v.add_child(_mark(Bestiary.clean(id), T("Beaten without a scratch" + suf), "" if Bestiary.clean(id) else T("one that goes for you and never touches you" + suf)))


## A small box, ticked in gold once it is done.
static func _mark(done: bool, name: String, what: String) -> Control:
	var row := Kit.hbox(8)
	row.add_child(_sign(15, func(g: Control):
		var s := g.size.x
		g.draw_rect(Rect2(1, 1, s - 2, s - 2), INKC if done else FAINT, false, 1.3, true)
		if done: g.draw_polyline(PackedVector2Array([Vector2(.2, .5) * s, Vector2(.44, .76) * s, Vector2(.95, .02) * s]), SEAL, s * .17, true)))
	var t := _fact(name, what)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not done: t.modulate.a = .8
	row.add_child(t)
	return row


## Its size (the owner's idea, v0.159): by eye at first, and in metres once you have had a few of them lying still.
static func _size(b: Book, id: String, v: Control) -> void:
	var n := Bestiary.sized(id)
	v.add_child(BookPages.h3(T(SizeData.HEAD)))
	if n == 0:
		v.add_child(_unknown(T(SizeData.NOT_YET)))
		return
	var M := BeastBeside.Measures
	if n == 1:
		v.add_child(_fact(T("By eye"), M.eye(id)))
		v.add_child(_unknown(T(SizeData.MORE)))
		return
	var by := M.varies(id) if n == 3 else 0.0
	var lines := BookPages.page([_fact(T(SizeData.TALL_AS), M.say(M.tall(id), by))])
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if M.wide(id) > 0: lines.add_child(_fact(T(SizeData.WIDE_AS), M.say(M.wide(id), by)))
	if n == 2: lines.add_child(_unknown(T(SizeData.HOW_MUCH)))
	var row := Kit.hbox(10)
	row.add_child(lines)
	if BeastBeside.can(id): row.add_child(_leaf_button(b, T(SizeData.COMPARE), id, 1))
	v.add_child(row)


static func _leaf_button(b: Book, text: String, to: String, way: int) -> Button:
	var c := Kit.button(text, func():
		beside = to
		b.refresh()
		b._pages[-1].turn_in(way), "gbtn", 14)
	c.set_meta("key", "beside")
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return c


## Both have been at you: the drawing turns from one to the other.
static func _other(b: Book, id: String) -> Button:
	var c := Kit.button(T("Draw the other one"), func():
		Dress.other(id)
		Sound.play("page")
		b.refresh(), "gbtn", 14)
	c.set_meta("key", "look")
	c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return c


## The next leaf: the two of you, at your true sizes.
static func _beside_page(b: Book, id: String) -> Control:
	var r := Bestiary.rec(id)
	var fresh: bool = not r.get("drawn", false)
	r.drawn = true
	var says := BeastBeside.Measures.eye(id)
	if SizeData.OWN.has(id): says += " " + T(SizeData.OWN[id])
	return BookPages.page([BookPages.h2(T(Bestiary.def_of(id).name)), BookPages.meta(T(SizeData.MEMORY)), BeastBeside.of(id, fresh),
		Kit.label(says, 17, Color("#4a3420"), Look.BODY_ITALIC, true), Kit.gap(6), _leaf_button(b, T(SizeData.BACK), "", -1)])


static func _head(id: String, k: int) -> Control:
	var r := Bestiary.rec(id)
	var d := Bestiary.def_of(id)
	var n := int(r.n)
	var h := Kit.hbox(18)
	h.add_child(_plate(id, k))
	var rows := [[T("Your victories"), T("{n} · {e} over elites").format({"n": n, "e": int(r.elite)}) if int(r.elite) > 0 else str(n)]]
	if int(r.get("held", 0)) > 0: rows.append([T("Gave up"), str(int(r.held))])
	if int(r.lost) > 0: rows.append([T("Has beaten you"), T("once") if int(r.lost) == 1 else T("{n} times").format({"n": int(r.lost)})])
	# its strength, at the highest level you have beaten (a chief is always an elite)
	var lv := int(r.lv)
	if lv > 0:
		var chief: bool = Bestiary.tier(id) == "elite"
		rows.append([T("Health, at level {n}").format({"n": lv}), str(roundi(d.hp * pow(1.17, lv) * (3.0 if chief else 1.0)))])
		rows.append([T("Damage, at level {n}").format({"n": lv}), str(roundi(d.dmg * pow(1.1, lv) * (1.4 if chief else 1.0)))])
	else: rows += [[T("Health"), "?"], [T("Damage"), "?"]]
	for p in PACE:
		if d.sp < p[0]:
			rows.append([T("Pace"), T(p[1])])
			break
	var v := BookPages.page([BookPages.h2(T(d.name)), BookPages.meta(_where(id)), BookPages.stats(rows)])
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	return h


static func _where(id: String) -> String:
	if BanditData.KINDS.has(id): return T("Camps on the roads")
	var ps := []
	for z in WorldData.ZONES:
		var p := Bestiary.place_of(z)
		if not ps.has(p) and Bestiary.natives(p).has(id) and (Save.d.been.has(p) or Bestiary.rec(id).at == p): ps.append(p)
	if ps.is_empty(): ps.append(Bestiary.rec(id).at)
	var names := ", ".join(ps.map(Bestiary.place_name))
	if BestiaryData.MASTERS.has(id): return names + " · " + T("master of the dungeon")
	if BestiaryData.GUARDIANS.has(id): return names + " · " + T("guards the way")
	if id == "sickles": return T("There were only three: {places}").format({"places": names})
	if BestiaryData.HUNTED.has(id): return T("There was only one: {places}").format({"places": names})
	if BestiaryData.ONCE.has(id): return T("Came up one night: {places}").format({"places": names})
	return T("Lives in {places}").format({"places": names})


## How near it wants to be: the farthest of its attacks says it.
static func _distance(all: Array) -> String:
	var want := 0.0
	for a in all: want = maxf(want, a.get("keep", minf(a.range * .6, 220)))
	return T("Comes right up to you.") if want < 105 else T("Stays some {n} paces away.").format({"n": roundi(want / SQ)})


## One of its attacks: its sign, what it does, and under it the bar with how well you know it, at the bar's own height.
static func _attack(id: String, a: Dictionary) -> Control:
	var el: String = Bestiary.rec(id).get("el", a.el) if a.el != "" else ""
	var f := Bestiary.points(id, a.el, a.form) / float(Bestiary.need(id))
	var row := Kit.hbox(10)
	var arm: bool = el == "" or BestiaryData.BLOWS.has(a.form)      # (a claw with wind on it is still a claw)
	row.add_child(_blade(a.form, 34) if arm else BookPages._glyph(a.form, Magic.color(el), true, 34))
	var title: String = T(BestiaryData.BLOWS[a.form]) if arm else Spellbook.noted(el, a.form)
	if not arm and title == Spellbook.plain(el, a.form): title = title.left(1).to_upper() + title.substr(1).to_lower()
	var says: String = BestiaryData.BOUNCE if id == "sovereign" and a.form == "chain" else BestiaryData.FIST if id == "pebble" else BestiaryData.LIGHT if id == "wisp" else BestiaryData.MAW if id == "lurker" else BestiaryData.THEIRS.get(id + ":" + a.form, BestiaryData.FORMS[a.form])
	var t := Kit.rich("[b]%s[/b]  %s" % [Spellbook.bb(title), T(says)], 14, Kit.PAGE_INK)
	var bar := BookPages.pbar(f, SEAL if f >= 1 else null)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var state := Kit.label(T("Understood attack") if f >= 1 else T("Almost") if f >= .6 else T("Seen"), 13, Color("#8a5a10") if f >= 1 else Kit.PAGE_HINT, Look.BODY_BOLD)
	state.custom_minimum_size.x = Kit.px(88)
	var under := Kit.hbox(10)
	under.add_child(bar)
	under.add_child(state)
	var v := BookPages.page([t, under])
	v.add_theme_constant_override("separation", roundi(Kit.px(2)))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(v)
	return row


static func _fact(name: String, what: String) -> Control: return Kit.rich("[b]%s[/b]  %s" % [name, what], 14.5, Kit.PAGE_INK)


static func _unknown(what: String) -> Control:
	var t := Kit.rich("[i]%s[/i]" % what, 14.5, Kit.PAGE_INK)
	t.modulate.a = .65
	return t


static func _sign(s: float, fn: Callable) -> Control:
	var g := Control.new()
	g.custom_minimum_size = Vector2.ONE * Kit.px(s)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.draw.connect(fn.bind(g))
	return g


## Something you haven't seen it do: a dotted circle and what you know about that.
static func _blank(what: String) -> Control:
	var row := Kit.hbox(10)
	row.add_child(_sign(34, func(g: Control):
		for i in 14: g.draw_arc(g.size / 2, g.size.x / 2 - 1, i * TAU / 14, i * TAU / 14 + TAU / 26, 5, FAINT, 1.3, true)
		Ink.draw(g, Look.TITLE, Kit.fs(16), "?", g.size / 2, FAINT)))
	var t := _unknown(what)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(t)
	return row


## Steel and arm, not magic: a blade, or an arrow.
static func _blade(form: String, s: float) -> Control:
	return _sign(s, func(g: Control):
		var c := g.size / 2
		var q := g.size.x / 34.0 * 1.5
		var pale := Color("#f6edd7")
		g.draw_circle(c, g.size.x / 2, Color("#8a7a62"), true, -1, true)
		g.draw_line(c + Vector2(-5, 5) * q, c + Vector2(5, -5) * q, pale, 1.6 * q if form == "shot" else 2.4 * q, true)
		if form == "shot":
			g.draw_polyline(PackedVector2Array([c + Vector2(0, -5) * q, c + Vector2(5, -5) * q, c + Vector2(5, 0) * q]), pale, 1.6 * q, true)
			for i in 2: g.draw_line(c + Vector2(-5 + i * 2, 5 - i * 2) * q, c + Vector2(-7 + i * 2, 3 - i * 2) * q, pale, 1.2 * q, true)
		else: g.draw_line(c + Vector2(-5, 1) * q, c + Vector2(-1, 5) * q, pale, 1.6 * q, true))

class_name BookPages
## What is written on the two pages of the open book, per section and tab (spellPages, profilePages, treePages,
## mirrorPages and journalPages in the browser's ui.ts). build() returns the left and the right page as controls;
## every change to the game made here (a slot, a pick, a node, a pin) saves and rebuilds the book.

static var book: Book
static var night := false


static func build(b: Book) -> Array:
	book = b
	night = Book.NIGHT.has(b.tab)
	match b.sec:
		"spells":
			match b.tab:
				"make": return _spells()
				"in": return _insight()
				_: return _circle(b.tab)
		"self":
			match b.tab:
				"tree": return _tree()
				"mirror": return _mirror()
				"belt": return _belt()
				"treasures": return _treasures()
				_: return _profile()
		_:
			match b.tab:
				"deeds": return _deeds()
				"notes": return _notes()
				"people": return PeoplePages.build(b)
				"beasts": return BestiaryPages.build(b)
				"combos": return _combos()
				"seals": return _seals()
				"know": return _know()
				_: return _quests()


static func T(s: String) -> String: return TranslationServer.translate(s)


# ---------- writing on a page ----------
static func col(gap := 6.0) -> VBoxContainer: return Kit.vbox(gap)


static func h2(t: String, c = null) -> Label:
	var l := Kit.heading(t, 26, (Look.GOLD if night else Kit.PAGE_HEAD) if c == null else c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 1
	return l


static func h3(t: String, c = null) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", roundi(Kit.px(10)))
	m.add_child(Kit.heading(t, 17, (Look.GOLD if night else Kit.PAGE_HEAD) if c == null else c))
	return m


static func hint(t: String, size := 14.0) -> Label: return Kit.label(t, size, Look.MUT if night else Kit.PAGE_HINT, null, true)
static func para(t: String, size := 16.0) -> Label: return Kit.label(t, size, Look.INK if night else Kit.PAGE_INK, null, true)
static func meta(t: String) -> Label: return Kit.label(t, 14, Look.MUT if night else Color("#7a5a3a"), Look.BODY_ITALIC, true)
static func rich(bb: String, size := 16.0) -> RichTextLabel: return Kit.rich(bb, size, Look.INK if night else Kit.PAGE_INK)


static func pbar(f: float, c = null) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0, Kit.px(8))
	var fill: Color = c if c != null else Color("#a0662a")
	bar.draw.connect(func():
		var r := Rect2(Vector2.ZERO, bar.size)
		Look.rrect(bar, r, Kit.px(4), Look.LINE if night else Color("#cbb68a"))
		if f > 0: Look.rrect(bar, Rect2(r.position, Vector2(r.size.x * clampf(f, 0, 1), r.size.y)), Kit.px(4), fill))
	return bar


## Rows of a name and a value, with a line under each.
static func stats(rows: Array, big := false) -> Control:
	var v := col(0)
	for r in rows:
		var row := Kit.hbox(12)
		row.custom_minimum_size.y = Kit.px(36 if big else 32)
		var k := Kit.label(r[0], 16 if big else 15, Look.MUT if night else Kit.PAGE_HINT)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(k)
		var val := Kit.label(r[1], 16 if big else 15, Look.INK if night else Kit.PAGE_INK, Look.BODY_BOLD)
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(val)
		var ln := Color(1, 1, 1, .07) if night else Color("#b59a68", .33)
		row.draw.connect(func(): row.draw_line(Vector2(0, row.size.y - .5), Vector2(row.size.x, row.size.y - .5), ln, 1))
		v.add_child(row)
	return v


static func gbtn(t: String, fn: Callable, small := false) -> Button:
	var b := Kit.button(t, fn, "gbtn", 13 if small else 14)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


## A line in a list on the left page: a coloured edge, its name and a note at the right; picked, it is shaded.
static func li(key: String, title: String, note: String, c := Color("#b59a68"), state := "", tag := "", ico := "") -> Button:
	var on := book.gsel == key
	var b := Button.new()
	b.set_meta("key", "li:" + key)
	if on: b.set_meta("first", true)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size.y = Kit.px(36 if ico == "" else 44)
	var n := Kit.box(Color("#c9b07a55") if on else Color(0, 0, 0, 0), Color(0, 0, 0, 0), 5, 0, Vector4(13, 8, 10, 8))
	var h := Kit.box(Color("#c9b07a55") if on else Color("#d9c69a55"), Color(0, 0, 0, 0), 5, 0, Vector4(13, 8, 10, 8))
	for s in [n, h]:
		s.border_width_left = roundi(Kit.px(3))
		s.border_color = c
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	var fo := Kit.box(Color(0, 0, 0, 0), Color("#8a5a2a"), 5, 1.5)
	b.add_theme_stylebox_override("focus", fo)
	b.pressed.connect(func():
		book.gsel = key
		book.refresh())
	var row := Kit.hbox(8)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = Kit.px(13)
	row.offset_right = -Kit.px(10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ico != "":
		var dot := Control.new()
		dot.custom_minimum_size = Vector2.ONE * Kit.px(26)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.draw.connect(func():
			var cc := dot.size / 2
			var on2 := Rules.unlocked(ico)
			if on2: dot.draw_circle(cc, dot.size.x / 2, c)
			else: dot.draw_arc(cc, dot.size.x / 2 - 1, 0, TAU, 24, c, 1.5, true)
			Icons.draw(dot, ico, cc, dot.size.x * .62, Color("#17132e") if on2 else c))
		row.add_child(dot)
	var dim := 1.0 if state in ["", "ready", "active"] else .6 if state == "done" else .55
	var tl := Kit.label(title, 15, (Color("#8a5a10") if state == "ready" else Kit.PAGE_INK), Look.BODY_BOLD)
	tl.modulate.a = dim
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.clip_text = true
	row.add_child(tl)
	if note != "":
		var nl := Kit.label(note, 13, Kit.PAGE_HINT)
		nl.modulate.a = dim
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(nl)
	if tag != "":
		var tg := Kit.label(tag, 11, Color.WHITE, Look.BODY_BOLD)
		tg.add_theme_stylebox_override("normal", Kit.box(Color("#8a6a3a"), Color(0, 0, 0, 0), 9, 0, Vector4(6, 0, 6, 0)))
		tg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(tg)
	b.add_child(row)
	return b


static func list(items: Array, two := false) -> Control:
	if two:
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", roundi(Kit.px(4)))
		g.add_theme_constant_override("v_separation", roundi(Kit.px(4)))
		for i in items:
			i.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g.add_child(i)
		return g
	var v := col(4)
	for i in items: v.add_child(i)
	return v


static func page(items: Array) -> VBoxContainer:
	var v := col(6)
	for i in items:
		if i != null: v.add_child(i)
	return v


static func save_and_refresh() -> void:
	Rules.invalidate()
	Save.save()
	book.refresh()


# ---------- Spells ----------
const KEYS := ["Left click · 1", "Right click · 2", "Key 3", "Key 4"]
const KEYS_PAD := ["RT", "LT", "RB", "LB"]


static func _key(i: int) -> String:
	if Controls.device == Controls.Device.PAD: return Controls.prompt("cast_%d" % (i + 1))
	return T(KEYS[i])


static func _mana_text(s: Dictionary) -> String:
	if not s.form: return T("Choose an element and a form")
	var mana: float = MagicData.FORM_BASE[s.form].mana * (maxf(.2, 1 + Rules.mods_for(s.el, s.form).mana) if s.el else 1.0)
	if s.form == "armour" and s.el: mana = 0.0 if s.el == "dark" else Armours.costs(Rules.mods_for(s.el, s.form).mana)
	return T("{n} mana/s").format({"n": "%.1f" % mana}) if MagicData.HELD.has(s.form) else T("{n} mana").format({"n": roundi(mana)})


static func _spells() -> Array:
	var cards := []
	for i in 4:
		var s: Dictionary = Save.d.slots[i]
		var c: Color = Magic.color(s.el) if s.el else Look.DIM
		var on: bool = book.slot_sel == i and book.page in ["info", "swap"]
		var b := Button.new()
		b.set_meta("key", "slot:%d" % i)
		b.name = "slot%d" % i
		if on: b.set_meta("first", true)
		b.custom_minimum_size.y = Kit.px(120)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bg := Color("#1f1a38").lerp(c, .12)
		var n := Kit.box(bg, Look.GOLD if on else Color("#3a3360").lerp(c, .3), 10, 2 if on else 1)
		var h := Kit.box(bg.lightened(.05), Look.GOLD if on else Look.ARC, 10, 2 if on else 1)
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", h)
		b.add_theme_stylebox_override("pressed", h)
		b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 10, 2))
		b.pressed.connect(func():
			book.slot_sel = i
			book.show_page("info", "slot:%d" % i))
		var inner := Kit.vbox(4)
		inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = Kit.px(14); inner.offset_top = Kit.px(10); inner.offset_right = -Kit.px(14); inner.offset_bottom = -Kit.px(10)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var k := Kit.kbd(_key(i))
		k.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		inner.add_child(k)
		var row := Kit.hbox(10)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if s.el and s.form: row.add_child(_spell_pic(s.el, s.form, 58))
		else:
			row.add_child(_glyph(s.el, c, true))
			var x := Kit.label("×", 13, Look.MUT)
			x.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			row.add_child(x)
			row.add_child(_glyph(s.form, c, false))
		var tv := Kit.vbox(0)
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_child(Kit.label(Magic.spell_name(s.el, s.form) if s.el and s.form else T("Empty"), 20, Look.INK, Look.TITLE))
		var inf = Rules.slot_infusion(i)
		var made_of := Spellbook.plain(s.el, s.form) if s.el and s.form else ""
		var sub := (made_of + " · " if made_of != "" and made_of != Spellbook.title(s.el, s.form) else "") + _mana_text(s) + (" · " + T("infused with {el}").format({"el": T(Magic.def(inf.inf).name)}) if inf else "")
		tv.add_child(Kit.label(sub, 13, Look.MUT))
		row.add_child(tv)
		for q in row.get_children(): q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(row)
		b.add_child(inner)
		b.add_child(_change_button(i, bool(s.el and s.form)))
		cards.append(b)
	var mk := Kit.button("+  " + T(SpellData.MAKE), func():
		book.into = -1
		book.draft = {}
		book.show_page("make", "pick:el:" + MagicData.ELS.filter(func(e): return Rules.unlocked(e))[0]), "primary" if book.page == "make" else "btn", 18)
	mk.set_meta("key", "create")
	mk.name = "create"
	mk.custom_minimum_size.y = Kit.px(54)
	var left := page([h2(T("Spells")), hint(T(SpellData.CARRIED)), list(cards), Kit.gap(2), mk])
	return [left, _spell_page()]


## On each card, at its right: another spell for that key. To its right with a controller, too.
static func _change_button(i: int, full: bool) -> Button:
	var b := Kit.button(T(SpellData.CHANGE if full else SpellData.CHOOSE), func():
		book.slot_sel = i
		var s: Dictionary = Save.d.slots[i]
		book.show_page("swap", "made:%s:%s" % [s.el, s.form] if full else _first_made()), "btn", 14)
	b.name = "change"
	b.set_meta("key", "change:%d" % i)
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	b.grow_vertical = Control.GROW_DIRECTION_BOTH
	b.offset_right = -Kit.px(14)
	b.offset_left = b.offset_right
	b.focus_neighbor_left = NodePath("..")
	if i > 0: b.focus_neighbor_top = NodePath("../../slot%d/change" % (i - 1))
	b.focus_neighbor_bottom = NodePath("../../slot%d/change" % (i + 1) if i < 3 else "../../../create")
	b.ready.connect(func(): b.get_parent().focus_neighbor_right = NodePath("change"))
	return b


## An element or form in a ring: filled for the element, outlined for the form; "?" when empty.
## A spell as it is seen on the bar: its picture in its square.
static func _spell_pic(el, form, s: float) -> Control:
	var g := Control.new()
	g.custom_minimum_size = Vector2.ONE * Kit.px(s)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	g.draw.connect(func():
		var c := Magic.color(el)
		var box := Rect2(Vector2.ZERO, g.size)
		Look.rrect(g, box, g.size.x * .16, Color("#120f22").lerp(c, .12))
		Look.rrect_line(g, box, g.size.x * .16, c, Kit.px(1.5))
		Icons.spell(g, el, form, g.size / 2, g.size.x * .86))
	return g


static func _glyph(id, c: Color, filled: bool, s := 38.0) -> Control:
	var g := Control.new()
	g.custom_minimum_size = Vector2.ONE * Kit.px(s)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.draw.connect(func():
		var cc := g.size / 2
		var r := g.size.x / 2
		if id == null or id == "":
			g.draw_arc(cc, r - 1, 0, TAU, 32, Look.DIM, 1.5, true)
			Ink.draw(g, Look.TITLE, Kit.fs(s * .45), "?", cc, Look.DIM)
			return
		if filled:
			g.draw_circle(cc, r, c)
			Icons.draw(g, id, cc, r * 1.25, Color("#17132e"))
		else:
			g.draw_circle(cc, r, Color("#17132e"))
			g.draw_arc(cc, r - 1, 0, TAU, 32, c, 2, true)
			Icons.draw(g, id, cc, r * 1.25, c))
	return g


static func _held_tick(form: String, cdr: float) -> float:
	if form == "orbit": return .4
	if form == "aura": return 1.0
	return (.2 if form == "beam" else .15) / (1 + cdr)


# ---------- the right page of Spells: one thing at a time (owner): what a spell is, changing one, or making one ----------
static func _spell_page() -> Control:
	match book.page:
		"make": return _make_page()
		"swap": return _swap_page(book.slot_sel)
		"put": return _put_page()
	return _info_page(book.slot_sel)


## The spell you carry there: its name and everything about it.
static func _info_page(i: int) -> Control:
	var s: Dictionary = Save.d.slots[i]
	var v := page([Kit.label(_key(i).to_upper(), 12, Look.MUT, Look.BODY_BOLD)])
	if not (s.el and s.form):
		v.add_child(h2(T("Empty spell"), Look.ARC))
		v.add_child(hint(T(SpellData.EMPTY)))
		return v
	Spellbook.make(s.el, s.form)
	_named(v, s.el, s.form, Magic.color(s.el))
	_does(v, s.el, s.form)
	v.add_child(h3(T("Infusion")))
	v.add_child(_infusion(i))
	if Runes.can() or not Runes.unread().is_empty():
		v.add_child(h3(T(RuneData.H_RUNES)))
		v.add_child(_runes(s.el, s.form))
	v.add_child(Kit.gap(6))
	v.add_child(gbtn(T("Clear this spell"), func():
		Save.d.slots[i] = {"el": null, "form": null, "inf": null, "carry": []}
		save_and_refresh(), true))
	return v


static func _does(v: VBoxContainer, el: String, form: String) -> void:
	var c := Magic.color(el)
	var m := Rules.mods_for(el, form)
	var held := MagicData.HELD.has(form)
	var base: Dictionary = MagicData.FORM_BASE[form]
	var sig = MagicData.ORB_SIG.get(el) if form == "orb" else LanceData.KINDS.get(el) if form == "lance" else TrapData.KINDS.get(el) if form == "trap" else NovaData.KINDS.get(el) if form == "nova" else ChannelData.KINDS.get(el) if form == "channel" else ShieldData.KINDS.get(el) if form == "shield" else ChainData.KINDS.get(el) if form == "chain" else OrbitData.KINDS.get(el) if form == "orbit" else WaveData.KINDS.get(el) if form == "wave" else BeamData.KINDS.get(el) if form == "beam" else BarrierData.KINDS.get(el) if form == "barrier" else RingData.KINDS.get(el) if form == "ring" else ArmourData.KINDS.get(el) if form == "armour" else AuraData.KINDS.get(el) if form == "aura" else null
	v.add_child(h3(T("What it does")))
	var ed: String = T(MagicData.ELEMENTS[el].desc)
	v.add_child(para(T(MagicData.FORMS[form].desc) + " " + T("Hits leave {status}: {desc}").format({"status": T(MagicData.ELEMENTS[el].status), "desc": ed.left(1).to_lower() + ed.substr(1)}), 15))
	if sig:
		var sp := PanelContainer.new()
		var st := Kit.box(Color(c, .1), Color(0, 0, 0, 0), 4, 0, Vector4(12, 6, 12, 6))
		st.border_width_left = roundi(Kit.px(3))
		st.border_color = c
		sp.add_theme_stylebox_override("panel", st)
		sp.add_child(rich(T(sig.desc), 15))
		v.add_child(sp)
	var worth: float = base.dmg * (1 + m.dmg)
	var dmg := str(roundi(worth * (sig.dmg if sig and not form in ["nova", "lance", "channel", "shield", "chain", "orbit", "wave", "beam", "barrier", "aura", "ring", "armour"] else 1.0) * (1.3 if el == "earth" else 1.0) / (_held_tick(form, m.cdr) if held else 1.0)))
	# (a nova or a lance may hit twice, or more or less hard: their data say how that is written)
	if form in ["nova", "lance"] and sig: dmg = (" %s " % sig.get("sep", "")).join(sig.dmg.map(func(k): return str(roundi(worth * k))))
	# (a channel, by the second)
	if form == "channel" and sig: dmg = (" %s " % sig.get("sep", "")).join(sig.dmg.map(func(k): return str(roundi(worth * k * (1.3 if el == "earth" else 1.0) / _held_tick(form, m.cdr)))))
	# (a shield, in time and perfect; most do none)
	if form == "shield" and sig: dmg = " / ".join(sig.dmg.map(func(k): return str(roundi(worth * ShieldData.HIT * k))))
	if form == "chain" and sig: dmg = (" %s " % sig.get("sep", "")).join(sig.dmg.map(func(k): return str(roundi(worth * ChainData.HIT * k))))
	# (an orbit, by the second, but for those that strike one great blow at a time)
	if form == "orbit" and sig: dmg = (" %s " % sig.sep if sig.get("sep", "") != "" else "").join(sig.dmg.map(func(k): return str(roundi(worth * OrbitData.HIT * k))))
	if form == "wave" and sig:
		dmg = (" %s " % sig.get("sep", "")).join(sig.dmg.map(func(k): return str(roundi(worth * WaveData.HIT * k))))
		if sig.has("times"): dmg = "%d x %s" % [sig.times, dmg]
		if el == "steam": dmg = T("{n} per second").format({"n": dmg})
	# (a beam, by the second; what it does besides has rows of its own)
	if form == "beam" and sig: dmg = " - ".join((sig.dmg if sig.get("sep", "") == "-" else sig.dmg.slice(0, 1)).map(func(k): return str(roundi(worth * BeamData.HIT * k))))
	if form == "aura" and sig: dmg = " - ".join(sig.dmg.map(func(k): return str(roundi(worth * AuraData.HIT * k))))
	var rows := [[T("Damage per second") if held and not (sig and sig.get("blow", false)) else T("Damage per hit"), dmg],
		[T("Mana"), T("{n} per second").format({"n": "%.1f" % (base.mana * maxf(.2, 1 + m.mana) * (sig.get("costs", 1.0) if form == "aura" and sig else 1.0))}) if held else str(roundi(base.mana * maxf(.2, 1 + m.mana)))]]
	if form in ["beam", "aura"] and sig:
		for i in sig.get("then", []).size():
			var q: Array = sig.then[i]
			rows.insert(1 + i, [T(q[0]), " - ".join(q.slice(1).map(func(k): return str(roundi(worth * (AuraData if form == "aura" else BeamData).HIT * k))))])
	if form == "barrier" and sig:      # (opening it; what each blow adds; and what it does besides)
		rows[0] = [T("On opening"), str(roundi(worth * BarrierData.HIT * sig.dmg))]
		if sig.has("blow"): rows.insert(1, [T(BarrierData.PER_BLOW), str(roundi(worth * BarrierData.HIT * sig.blow))])
		for q in sig.get("then", []): rows.insert(rows.size() - 1, [T(q[0]), str(roundi(worth * BarrierData.HIT * q[1]))])
	if form == "ring" and sig:      # (thrown; and what it does by itself to whoever strikes you)
		rows[0] = [T(RingData.THROWN), (" %s " % sig.get("sep", "")).join(sig.dmg.map(func(k): return str(roundi(worth * k)))) if sig.get("sep", "") != "x3" else "3 x %d" % roundi(worth * sig.dmg[0])]
		for q in sig.get("then", []): rows.insert(rows.size() - 1, [T(q[0]), str(roundi(worth * q[1]))])
		if sig.stop > 0: rows.insert(rows.size() - 1, [T(RingData.STOPS), T(RingData.WHOLE) if el == "dark" else str(roundi(worth * sig.stop))])
	if form == "armour" and sig:      # (to whoever strikes you; what it does once complete; and what it costs)
		rows.pop_front()
		rows[0] = [T(ArmourData.LIFE), "%d%%" % roundi(sig.life * 100)] if el == "dark" else [T(ArmourData.COSTS), "%.1f" % Armours.costs(m.mana)]
		if sig.has("does"): rows.insert(0, [T(sig.says), str(roundi(worth * sig.does))])
		if sig.has("stop"): rows.insert(0, [T(ArmourData.STOPS), str(roundi(worth * sig.stop))])
		rows.append([T(ArmourData.FULL), "%.1f s" % (Armours.whole() / (Runes.pace(el, "armour") if Runes.has(el, form, "inversion") else 1.0))])
		dmg = "-"
	if dmg == "": rows.pop_front()
	if not held: rows.append([T("Cooldown"), "%.2f s" % Spells.cooldown_of(el, form)])
	rows.append([T("Critical chance"), Combat.crit_label(Combat.crit_chance(m, form))])
	v.add_child(stats(rows))


## Making one: an element, a form, and what would come of them.
static func _make_page() -> Control:
	var el: String = book.draft.get("el", "")
	var form: String = book.draft.get("form", "")
	var v := page([h2(T(SpellData.MAKE)), h3(T("Element")), _pick_row(MagicData.ELS.filter(func(e): return Rules.unlocked(e)), "el", el),
		h3(T("Form")), _pick_row(MagicData.FORM_IDS.filter(func(f): return Rules.unlocked(f)), "form", form)])
	v.add_child(Kit.gap(4))
	if el == "" or form == "":
		v.add_child(hint(T("Choose an element and a form")))
		return v
	var row := Kit.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	if Spellbook.made(el, form):
		var l := Kit.label(T(SpellData.ALREADY).format({"name": Spellbook.title(el, form)}), 15, Look.MUT, Look.BODY_ITALIC)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(l)
		var tk := Kit.button(T(SpellData.CARRY), func(): _place(el, form), "btn", 15)
		tk.set_meta("key", "make")
		row.add_child(tk)
	else:
		var mk := Kit.button(T(SpellData.JOIN), func(): book.birth.open(el, form, func(): _place(el, form)), "primary", 18)
		mk.set_meta("key", "make")
		row.add_child(mk)
	_does(v, el, form)
	return v


## A spell that is ready to be carried: into the slot it was meant for, or an empty one, or you say where.
static func _place(el: String, form: String) -> void:
	var to: int = book.into
	if to < 0:
		for i in 4:
			if to < 0 and not (Save.d.slots[i].el and Save.d.slots[i].form): to = i
	if to >= 0: return _put(to, el, form)
	book.draft = {"el": el, "form": form}
	book.show_page("put", "put:0")


## Where the hand goes when a key is empty: the first of the spells you have made.
static func _first_made() -> String:
	for form in MagicData.FORM_IDS:
		for e in MagicData.ELS:
			if Spellbook.made(e, form) and Rules.unlocked(e) and Rules.unlocked(form): return "made:%s:%s" % [e, form]
	return "new"


## On this key, whatever the others carry: the same spell can be on all four (owner, 23 December).
static func _put(i: int, el: String, form: String) -> void:
	var s: Dictionary = Save.d.slots[i]
	if s.el and s.form: Spellbook.make(s.el, s.form)
	s.el = el
	s.form = form
	Rules.invalidate()
	Save.save()
	book.slot_sel = i
	book.show_page("info", "slot:%d" % i)


## Your four are full: which one gives way.
static func _put_page() -> Control:
	var el: String = book.draft.el
	var form: String = book.draft.form
	var v := page([Kit.label(T(SpellData.NO_KEY).to_upper(), 12, Look.MUT, Look.BODY_BOLD)])
	_named(v, el, form, Magic.color(el))
	v.add_child(h3(T(SpellData.WHERE)))
	for i in 4:
		var s: Dictionary = Save.d.slots[i]
		var b := _spell_row(s.el, s.form, _key(i), false, func(): _put(i, el, form))
		b.set_meta("key", "put:%d" % i)
		v.add_child(b)
	var no := gbtn(T(SpellData.KEEP), func(): book.show_page("info", "slot:%d" % book.slot_sel), true)
	no.set_meta("key", "keep")
	v.add_child(Kit.gap(4))
	v.add_child(no)
	return v


## Changing the spell on a key: the ones you have made, or a new one.
static func _swap_page(i: int) -> Control:
	var s: Dictionary = Save.d.slots[i]
	var v := page([Kit.label(_key(i).to_upper(), 12, Look.MUT, Look.BODY_BOLD), h2(T(SpellData.CHANGE_H if s.el and s.form else SpellData.CHOOSE_H)), hint(T(SpellData.CHANGE_HINT))])
	var nb := Kit.button("+  " + T(SpellData.MAKE), func():
		book.into = i
		book.draft = {}
		book.show_page("make", "pick:el:" + MagicData.ELS.filter(func(e): return Rules.unlocked(e))[0]), "btn", 15)
	nb.set_meta("key", "new")
	nb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	# by form, with the way straight to one of them once there are several
	var by := {}
	for form in MagicData.FORM_IDS:
		var els := MagicData.ELS.filter(func(e): return Spellbook.made(e, form) and Rules.unlocked(e) and Rules.unlocked(form))
		if els: by[form] = els
	if not by.has(book.only): book.only = ""
	if by.size() > 1:
		var chips := HFlowContainer.new()
		chips.add_theme_constant_override("h_separation", roundi(Kit.px(6)))
		chips.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
		for form in [""] + by.keys():
			var ch := _chip(T(SpellData.MANY[form]), book.only == form, Look.ARC, func():
				book.only = form
				book.refresh())
			ch.set_meta("key", "only:" + form)
			chips.add_child(ch)
		v.add_child(chips)
	for form in by:
		if book.only != "" and book.only != form: continue
		v.add_child(h3(T(SpellData.MANY[form])))
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", roundi(Kit.px(8)))
		g.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
		for el in by[form]:
			var at := range(4).filter(func(j): return Save.d.slots[j].el == el and Save.d.slots[j].form == form)
			var b := _spell_row(el, form, " · ".join(at.map(_key)), i in at, func(): _put(i, el, form), true)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.set_meta("key", "made:%s:%s" % [el, form])
			g.add_child(b)
		v.add_child(g)
	v.add_child(Kit.gap(4))
	v.add_child(nb)
	return v


## A spell on a line: its two runes, its name, what it is made of, and the key it is on. small: under its form already.
static func _spell_row(el, form, on_key: String, here: bool, fn: Callable, small := false) -> Button:
	var c: Color = Magic.color(el) if el else Look.DIM
	var b := Button.new()
	b.custom_minimum_size.y = Kit.px(50 if small else 58)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var bg := Color("#1f1a38").lerp(c, .1)
	b.add_theme_stylebox_override("normal", Kit.box(bg, Look.GOLD if here else Color("#3a3360").lerp(c, .3), 8, 1))
	for k in ["hover", "pressed"]: b.add_theme_stylebox_override(k, Kit.box(bg.lightened(.06), c, 8, 1))
	b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 8, 2))
	b.pressed.connect(fn)
	b.pressed.connect(func(): Sound.play("ui_click"))
	var row := Kit.hbox(8)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = Kit.px(12)
	row.offset_right = -Kit.px(12)
	if el and form: row.add_child(_spell_pic(el, form, 40 if small else 46))
	else: row.add_child(_glyph(el, c, true, 30))
	var tv := Kit.vbox(0)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_child(Kit.label(Spellbook.title(el, form) if el and form else T("Empty"), 15 if small else 17, Look.INK, Look.TITLE))
	if small:
		if on_key != "": tv.add_child(Kit.label(on_key, 12, Look.GOLD if here else Look.MUT))
	elif el and form and Spellbook.title(el, form) != Spellbook.plain(el, form): tv.add_child(Kit.label(Spellbook.plain(el, form), 12, Look.MUT))
	row.add_child(tv)
	if on_key != "" and not small:
		var k := Kit.kbd(on_key)
		k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(k)
	for q in [row] + row.get_children() + tv.get_children(): q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	return b


static func _pick_row(ids: Array, kind: String, cur: String) -> Control:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", roundi(Kit.px(6)))
	f.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
	for id in ids:
		var c := Magic.color(id)
		var on: bool = cur == id
		var b := Button.new()
		b.set_meta("key", "pick:%s:%s" % [kind, id])
		b.custom_minimum_size = Vector2(Kit.px(80), Kit.px(72))
		b.tooltip_text = T(Magic.def(id).name)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var n := Kit.box(Color(c, .15) if on else Color("#1f1a38"), c if on else Color("#3a3360"), 8, 1)
		var h := Kit.box(Color(c, .2), c, 8, 1)
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", h)
		b.add_theme_stylebox_override("pressed", h)
		b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 8, 2))
		var v := Kit.vbox(2)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var g := _glyph(id, c, on, 30)
		g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(g)
		var l := Kit.label(T(Magic.def(id).name), 12, Look.INK)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
		b.add_child(v)
		b.pressed.connect(func():
			book.draft[kind] = id
			book.refresh())
		f.add_child(b)
	return f


## Its name, with what it is made of under it, and the way to change it.
static func _named(v: VBoxContainer, el: String, form: String, c: Color) -> void:
	var row := Kit.hbox(12)
	row.add_child(_spell_pic(el, form, 64))
	var t := h2(Spellbook.title(el, form), c)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(t)
	var b := _chip(T(SpellData.RENAME), false, c, func():
		NamePad.me.ask(SpellData.ASK, Spellbook.title(el, form), Spellbook.first(el, form), func(to):
			if to == null: return
			Spellbook.rename(el, form, to)
			save_and_refresh()))
	b.set_meta("key", "rename")
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b)
	v.add_child(row)
	var under := []
	if Spellbook.title(el, form) != Spellbook.plain(el, form): under.append(Spellbook.plain(el, form))
	if Spellbook.yours(el, form) != "" and SpellData.NAMES.has(form): under.append(T(SpellData.FIRST_NAME).format({"name": Spellbook.first(el, form)}))
	if under: v.add_child(meta(" · ".join(under)))


const TIER_TEXT := ["", "sometimes (30%) applies its status, with half its damage over time", "always applies its status, with half its damage over time", "always applies its status, at full strength"]


static func _chip(t: String, on: bool, c: Color, fn: Callable, disabled := false, tip := "") -> Button:
	var b := Button.new()
	b.text = t
	b.tooltip_text = tip
	b.disabled = disabled
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var n := Kit.box(c if on else Color("#1f1a38"), c if on else Color("#3a3360"), 14, 1, Vector4(11, 4, 11, 4))
	var h := Kit.box(c.lightened(.1) if on else Color("#272048"), c, 14, 1, Vector4(11, 4, 11, 4))
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("disabled", Kit.box(Color("#1f1a38", .5), Color("#3a3360", .5), 14, 1, Vector4(11, 4, 11, 4)))
	b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Look.GOLD, 14, 2))
	b.add_theme_font_size_override("font_size", Kit.fs(13))
	b.add_theme_font_override("font", Look.BODY_BOLD if on else Look.BODY)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, Color("#17132e") if on else Look.INK)
	b.pressed.connect(fn)
	return b


static func _infusion(i: int) -> Control:
	var s: Dictionary = Save.d.slots[i]
	var L := Rules.level_of(s.el)
	if L < Rules.INFUSE_AT:
		return hint(T("Infusion opens at {el} mastery {n} (now {L}).").format({"el": T(Magic.def(s.el).name), "n": Rules.INFUSE_AT, "L": L}))
	var opts := MagicData.ELS.filter(func(e): return e != s.el and Rules.unlocked(e))
	var inf = s.get("inf") if opts.has(s.get("inf")) else null
	var v := col(6)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", roundi(Kit.px(6)))
	chips.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
	chips.add_child(_chip(T("None"), inf == null, Look.ARC, func():
		s.inf = null
		s.carry = []
		save_and_refresh()))
	for e in opts:
		chips.add_child(_chip(T(Magic.def(e).name), inf == e, Magic.color(e), func():
			s.inf = e
			s.carry = []
			save_and_refresh()))
	v.add_child(chips)
	if inf:
		var mx := Rules.carry_max(inf)
		var active := []
		for m in Magic.def(inf).miles:
			for o in Magic.mile_opts(m):
				if Rules.mile(inf, o[0]): active.append(o)
		var chosen: Array = s.get("carry", []).filter(func(n): return active.any(func(o): return o[0] == n))
		var nm := T(Magic.def(inf).name)
		v.add_child(hint(T("{el} {tier}. Carries {n} of {max} milestones (one per 10 {el} mastery).").format({"el": nm, "tier": T(TIER_TEXT[Rules.inf_tier(inf)]), "n": chosen.size(), "max": mx})))
		if active:
			var cc := HFlowContainer.new()
			cc.add_theme_constant_override("h_separation", roundi(Kit.px(6)))
			cc.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
			for o in active:
				var on: bool = chosen.has(o[0])
				cc.add_child(_chip(T(o[0]), on, Magic.color(inf), func():
					var cur: Array = s.get("carry", []).duplicate()
					if cur.has(o[0]): cur.erase(o[0])
					else: cur.append(o[0])
					s.carry = cur
					save_and_refresh(), not on and chosen.size() >= mx, T(o[1])))
			v.add_child(cc)
		else:
			v.add_child(hint(T("No {el} milestones unlocked to carry yet.").format({"el": nm})))
		var cmb = Magic.combo_for(s.el, inf)
		if Rules.self_combo(s.el, inf) and cmb:
			v.add_child(Kit.label(T("Both at 20: this spell sets off {combo} on its own.").format({"combo": T(cmb.name)}), 14, Look.GOLD, null, true))
	return v


## The runes on a spell (v0.69): the ones inscribed (click to take one off), then the ones you can inscribe in a free
## slot (one on another spell moves here).
static func _runes(el: String, form: String) -> Control:
	var v := col(6)
	if not Runes.can():
		v.add_child(hint(T(RuneData.NOT_YET).format({"n": Runes.unread().size()})))
		return v
	var n := Runes.slots(form)
	var on := Runes.on(el, form)
	var nxt := Runes.next_at(form)
	if nxt > 0: v.add_child(hint(T(RuneData.NO_SLOT).format({"n": n, "form": T(Magic.def(form).name), "at": nxt})))
	var c := Look.GOLD
	if not on.is_empty():
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", roundi(Kit.px(6)))
		row.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
		for id in on:
			row.add_child(_chip(T(RuneData.RUNES[id].name), true, c, func():
				Runes.remove(el, form, id)
				save_and_refresh(), false, Runes.says(id, el, form)))
		v.add_child(row)
		for id in on: v.add_child(rich("[b]%s:[/b] %s" % [T(RuneData.RUNES[id].name), Runes.says(id, el, form)], 14))
	if on.size() >= n: return v
	var can_put := Runes.have().filter(func(id): return not on.has(id))
	var fit := can_put.filter(func(id): return Runes.fits(id, form))
	if fit.is_empty():
		v.add_child(hint(T(RuneData.NONE_FIT)))
		return v
	v.add_child(meta(T(RuneData.PICK)))
	var row2 := HFlowContainer.new()
	row2.add_theme_constant_override("h_separation", roundi(Kit.px(6)))
	row2.add_theme_constant_override("v_separation", roundi(Kit.px(6)))
	for id in RuneData.ORDER:
		if not fit.has(id): continue
		var w := Runes.where(id)
		var tip: String = Runes.says(id, el, form)
		var label: String = T(RuneData.RUNES[id].name)
		if w != "":
			var p := w.split(":")
			label += " · " + T(RuneData.ON_OTHER).format({"spell": Magic.spell_name(p[0], p[1])})
		row2.add_child(_chip(label, false, c, func():
			Runes.inscribe(el, form, id)
			save_and_refresh(), false, tip))
	v.add_child(row2)
	return v


## Elements or forms: the circle on the left, the picked one opened up on the right.
static func _circle(kind: String) -> Array:
	var is_el := kind == "el"
	if book.rune == "" or not _known(book.rune) or Magic.is_el(book.rune) != is_el:
		book.rune = (Save.d.slots[0].el if is_el else Save.d.slots[0].form) if (Save.d.slots[0].el if is_el else Save.d.slots[0].form) else ("fire" if is_el else "orb")
		if is_el and not Rules.unlocked(book.rune): book.rune = RuneCircle.first_element()
	var rc := RuneCircle.new(kind, true)
	rc.selected = book.rune
	rc.custom_minimum_size = Vector2(0, Kit.px(480))
	rc.set_meta("key", "circle")
	rc.set_meta("first", true)
	rc.picked.connect(func(e):
		book.rune = e
		book.refresh())
	var left := page([h2(T("Elements") if is_el else T("Forms")),
		hint(T("Your first element sits at the heart. Every element made from two others sits between its parents. A pulsing gold edge means a choice is waiting.") if is_el
			else T("The orb sits at the heart. Every form made from two others sits between its parents. A pulsing gold edge means a choice is waiting.")), rc])
	if not is_el:
		var solo := Kit.hbox(10)
		for id: String in ["shield", "barrier", "ring", "armour"]:
			var sb := Button.new()
			sb.custom_minimum_size = Vector2.ONE * Kit.px(52)
			sb.flat = true
			sb.set_meta("key", "rune:" + id)
			var sh_on := book.rune == id
			sb.draw.connect(func():
				var cc := sb.size / 2
				sb.draw_circle(cc, Kit.px(22), Color("#1a0f2c"))
				sb.draw_arc(cc, Kit.px(22), 0, TAU, 32, Color.WHITE if sh_on else Magic.color(id) if Rules.unlocked(id) else Color("#0b0614"), 2, true)
				if _known(id): Icons.draw(sb, id, cc, Kit.px(30), Magic.color(id) if Rules.unlocked(id) else Color("#3e2b5c"))
				else: Ink.draw(sb, Look.TITLE, Kit.fs(20), "?", cc, Color("#8a7bb0")))
			sb.pressed.connect(func():
				if _known(id):
					book.rune = id
					book.refresh())
			solo.add_child(sb)
		var t := hint(T("The shield is a form of its own. From it and the nova comes the barrier; from it and the orb, the circling shields; from it and the channel, the armour."))
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		solo.add_child(t)
		left.add_child(solo)
	var right := _detail(book.rune)
	if is_el:
		var cs := MagicData.COMBOS.filter(func(c): return c.a == book.rune or c.b == book.rune)
		if cs:
			right.add_child(h3(T("Combos with {el}").format({"el": T(Magic.def(book.rune).name)})))
			for c in cs:
				var names := "%s + %s" % [T(MagicData.ELEMENTS[c.a].name), T(MagicData.ELEMENTS[c.b].name)]
				if Save.d.found.get(c.id):
					right.add_child(rich("[color=%s][b]%s[/b][/color] · %s\n[color=#a29dc8]%s[/color]" % [c.c, T(c.name), names, T(c.desc)], 14))
				else:
					right.add_child(rich("[color=#a29dc8][b]%s[/b] · %s[/color]" % [T("Undiscovered"), names], 14))
	return [left, right]


static func _known(e: String) -> bool: return Rules.unlocked(e) or Rules.visible(e) or Save.d.xp.get(e, 0) > 0


## One element or form opened up: what it is, its mastery, and its ladder of milestones and choices.
static func _detail(id: String) -> VBoxContainer:
	var d := Magic.def(id)
	var c := Magic.color(id)
	var open := Rules.unlocked(id)
	var L := Rules.level_of(id)
	var parents := ", ".join(d.get("parents", []).map(func(p): return T(Magic.def(p).name))).replace(", ", " + ")
	var type := ""
	if Magic.is_el(id): type = T("Derived element: {p}").format({"p": parents}) if d.kind == "derived" else T("Base element")
	else: type = T("Starting form") if d.kind == "start" else T("Derived form: {p}").format({"p": parents}) if d.kind == "derived" else T("Base form")
	var v := page([Kit.label(type.to_upper(), 12, Look.MUT, Look.BODY_BOLD), Kit.heading(T(d.name), 22, c)])
	if Magic.is_el(id) and MagicData.ELEMENTS[id].get("tag"): v.add_child(Kit.label(T(MagicData.ELEMENTS[id].tag), 17, c.lerp(Color.WHITE, .25), Look.BODY_ITALIC))
	v.add_child(para(T(d.desc) + (" " + T("Leaves {status}.").format({"status": T(MagicData.ELEMENTS[id].status)}) if Magic.is_el(id) else ""), 15))
	var pct := roundi(Rules.progress_of(id) * 100)
	var line := "[b]%s[/b] [color=#a29dc8]· %s[/color]" % [T("Mastery {n}").format({"n": L}) if open else T("Locked"), T("{p}% to {n}").format({"p": pct, "n": mini(L + 1, Magic.deep_max(id))})]
	if Rules.pending(id): line += " · [color=#ffd76a][b]%s[/b][/color]" % T("{n} to choose").format({"n": Rules.pending(id)})
	v.add_child(rich(line, 17))
	# the bar to deep mastery, with a mark where base mastery ends
	var bar := Control.new()
	bar.custom_minimum_size.y = Kit.px(6)
	var top := Rules.xp_for_level(id, Magic.deep_max(id))
	bar.draw.connect(func():
		var r := Rect2(Vector2.ZERO, bar.size)
		Look.rrect(bar, r, Kit.px(3), Look.LINE)
		Look.rrect(bar, Rect2(r.position, Vector2(r.size.x * clampf(Save.d.xp[id] / top, 0, 1), r.size.y)), Kit.px(3), c)
		var bx := r.size.x * Rules.xp_for_level(id, Magic.base_max(id)) / top
		bar.draw_line(Vector2(bx, -Kit.px(3)), Vector2(bx, r.size.y + Kit.px(3)), Look.MUT, 1.5))
	v.add_child(bar)
	var teaches := ""
	if MagicData.NEIGH[id].size(): teaches = " " + T("Using it also teaches {list}.").format({"list": ", ".join(MagicData.NEIGH[id].map(func(n): return T(Magic.def(n).name)))})
	v.add_child(hint((T("Base mastery ends at {b}; levels {b1} to {d} are deep mastery and open what you skipped.").format({"b": Magic.base_max(id), "b1": Magic.base_max(id) + 1, "d": Magic.deep_max(id)}) if open else _lock_reason(id)) + teaches))
	if open:
		var fr := PanelContainer.new()
		var st := Kit.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, Vector4(10, 2, 4, 2))
		st.border_width_left = roundi(Kit.px(2))
		st.border_color = c
		fr.add_theme_stylebox_override("panel", st)
		fr.add_child(hint(T("You can switch between the two options of any level you have reached at any time, for free. Click the other one to swap.")))
		v.add_child(fr)
	v.add_child(_ladder(id))
	return v


static func _lock_reason(id: String) -> String:
	var d := Magic.def(id)
	if d.kind == "derived":
		var parts: Array = d.parents.map(func(p): return T("{p} reaches {n} (now {L})").format({"p": T(Magic.def(p).name), "n": MagicData.DERIVED_NEED, "L": Rules.level_of(p)}))
		return T("Opens when {parts}, and your own understanding of it reaches 3 (now {L}). Facing it teaches only the first 2 levels; after that it grows a little whenever you use its parents.").format({"parts": T(" and ").join(parts), "L": Rules.level_of(id)})
	if Magic.is_el(id): return T("Not learned yet. Be hit by it or dodge it to begin understanding it, or ask a teacher.")
	return T("Opens at understanding {n} (now {L}). Use the forms next to it, face it in battle, or ask Old Maren.").format({"n": MagicData.FORM_FIRST, "L": Rules.level_of(id)})


## The ladder: every level up to what you can see, its two choices or its milestone.
static func _ladder(id: String) -> Control:
	var d := Magic.def(id)
	var c := Magic.color(id)
	var v := col(6)
	var far := mini(Magic.base_max(id), floori(Rules.seen_up_to(id)))
	var wave := 0
	for lv in range(1, far + 1):
		var m = null
		for x in d.miles:
			if int(x[0]) == lv: m = x
		var row := Kit.hbox(6)
		var num := LevelBadge.new()
		num.level = lv
		num.mile = m != null
		num.c = c
		num.custom_minimum_size = Vector2(Kit.px(26), 0)
		row.add_child(num)
		if m != null:
			var opts := Magic.mile_opts(m)
			for i in opts.size():
				var st := Rules.mile_state(id, lv, i)
				row.add_child(_opt("m", id, lv, i, "[b]%s[/b] %s" % [T(opts[i][0]), T(opts[i][1])], st, T("Unlocked") if opts.size() == 1 else T("Chosen"), wave))
			if opts.size() == 2 and Rules.pending(id) > 0 and Rules.mile_state(id, lv, 0) == "avail": wave += 1
			v.add_child(row)
			if opts.size() == 2 and Rules.merged(id, lv) and m.size() == 6:
				var mg := PanelContainer.new()
				mg.add_theme_stylebox_override("panel", Kit.box(Color(c, .12), Color(c, .5), 6, 1, Vector4(10, 5, 10, 5)))
				mg.add_child(Kit.label(T("Merged: {t}").format({"t": T(m[5])}), 13, c.lerp(Color.WHITE, .4), null, true))
				v.add_child(mg)
			continue
		var os := Magic.options(id, lv)
		for i in os.size():
			row.add_child(_opt("o", id, lv, i, os[i].label, Rules.opt_state(id, lv, i), "", wave))
		if Rules.opt_state(id, lv, 0) == "avail": wave += 1
		v.add_child(row)
	if far < Magic.base_max(id):
		v.add_child(hint(T("Levels beyond {far} are hidden until you understand {name} better. You see {n} levels ahead.").format({"far": far, "name": T(d.name), "n": roundi(Rules.sight())})))
	return v


static func _opt(kind: String, id: String, L: int, i: int, label: String, st: String, sub: String, wave: int) -> Control:
	var tip := ""
	match st:
		"later": tip = T("Also opens at level {n}").format({"n": L + MagicData.DEEP})
		"deep": tip = T("Opened by deep mastery")
		"avail": tip = T("Choose")
		"locked": tip = T("Opens at level {n}").format({"n": L})
		_: tip = sub
	var w := OptCard.new()
	w.state = st
	w.wave = wave
	w.id = id
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w.custom_minimum_size.y = Kit.px(46)
	var on := st == "pick" or st == "deep"
	var gold := st == "avail"
	var bg := Color("#2a2350") if on else Color("#17132a")
	var edge := Look.ARC if on else Look.GOLD if gold else Color("#3a3360")
	w.add_theme_stylebox_override("panel", Kit.box(bg, edge, 6, 1, Vector4(8, 5, 8, 5)))
	var v := Kit.vbox(0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := Kit.rich(label, 13, Look.INK if st != "locked" else Look.DIM)
	v.add_child(r)
	var sl := Kit.label(tip, 11, Look.GOLD if gold else Look.MUT if st != "pick" else Look.ARC)
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(sl)
	w.add_child(v)
	var b := _overlay("opt:%s:%d:%d" % [id, L, i], st == "locked" or st == "deep", 6)
	w.add_child(b)
	b.pressed.connect(func():
		Save.d.picks["%s:%d" % [id, L] if kind == "o" else "%s:m%d" % [id, L]] = i
		save_and_refresh())
	return w


## Arcane insight across both pages: what it gives now on the left, what comes next and the landmarks on the right.
static func _insight() -> Array:
	var L := Rules.insight_level()
	var total := Rules.total_mastery()
	var into := total % Rules.INSIGHT_STEP
	var pct := func(k): return "+%d%%" % roundi(Rules.insight_bonus(k) * 100)
	var next := []
	for i in range(1, 5): next.append([T("Insight {n}").format({"n": L + i}), T(Rules.insight_reward(L + i).label)])
	var left := page([h2(T("Arcane insight {n}").format({"n": L})),
		hint(T("Your understanding of magic in general grows with everything you master. Every {n} levels of mastery, across all your elements and forms, is one level of insight.").format({"n": Rules.INSIGHT_STEP})),
		pbar(float(into) / Rules.INSIGHT_STEP, Look.GOLD),
		hint(T("Total mastery {t} · {n} more for insight {L}").format({"t": total, "n": Rules.INSIGHT_STEP - into, "L": L + 1})),
		h3(T("What insight gives you now")),
		stats([[T("Damage with all magic"), pct.call("dmg")], [T("Mana regeneration"), pct.call("manaRegen")], [T("Cooldown recovery"), pct.call("cdr")], [T("Levels you see ahead in every tree"), str(roundi(Rules.sight()))]]),
		h3(T("Coming next")), stats(next)])
	var right := page([h2(T("Landmarks")), hint(T("Rewards for breadth: reach them by learning widely, not deeply."))])
	for l in Rules.LANDMARKS:
		var got: bool = Rules.landmark(l.id)
		right.add_child(rich("[color=%s][b]%s[/b][/color]%s\n%s\n[color=#a29dc8][font_size=%d]%s[/font_size][/color]" % ["#ffd76a" if got else "#a29dc8", T(l.name), (" · " + T("reached")) if got else "", T(l.desc), Kit.fs(12), T(l.req)], 14))
	return [left, right]


# ---------- Self ----------
static func _sprite() -> String: return Book.Ribbon._sprite()


static func _pct(v: float) -> String: return "%s%d%%" % ["+" if v >= 0 else "", roundi(v * 100)]


static func _profile() -> Array:
	var race: Dictionary = RaceData.RACES[Save.d.get("race", "human")]
	var robe := Color(Rules.ROBES.get(Save.d.get("robe", "purple"), "#7d5cc0"))
	var top := Kit.hbox(18)
	var por := Control.new()
	por.custom_minimum_size = Vector2.ONE * Kit.px(132)
	por.draw.connect(func():
		var cc := por.size / 2
		var r := por.size.x / 2
		por.draw_circle(cc, r, Color("#e6d6ae"))
		for i in 10: por.draw_circle(cc, r * (1 - i / 10.0), Color(robe.lerp(Color("#f6edd7"), .7), .1))
		por.draw_arc(cc, r - 1, 0, TAU, 48, Color("#b59a68"), 2, true))
	var img := Kit.person(_sprite(), 150)
	img.position = (Vector2.ONE * Kit.px(132) - Vector2.ONE * Kit.px(150)) / 2
	por.add_child(img)
	top.add_child(por)
	var id := Kit.vbox(4)
	id.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	id.alignment = BoxContainer.ALIGNMENT_CENTER
	id.add_child(Menus.name_field(Kit.PAGE_HEAD, Kit.PAGE_LINE, func(): Save.save(), func(): Save.save()))
	id.add_child(Menus.gender_row(Kit.PAGE_HEAD, func():
		if book.world and book.world.player: book.world.player.refresh_look()
		save_and_refresh(), "gbtn"))
	id.add_child(meta(T("Level {lvl} {race} mage · first element {el}").format({"lvl": Save.d.lvl, "race": T(race.name).to_lower(), "el": T(Magic.def(RuneCircle.first_element()).name)})))
	id.add_child(Kit.rich("[b][color=#5a2e1a]%s.[/color][/b] %s" % [T(race.trait), T(race.desc)], 13, Kit.PAGE_HINT))
	top.add_child(id)
	var left := page([top, h3(T("Elements")), _glyphs(MagicData.ELS), h3(T("Forms")), _glyphs(MagicData.FORM_IDS), h3(T("Journey")),
		stats([[T("Seals"), T("{n} of {m}").format({"n": Save.d.seals.size(), "m": WorldData.SEALS.size()})], [T("Arcane insight"), str(Rules.insight_level())],
			[T("Creatures defeated"), str(Save.d.kills)], [T("Time played"), Kit.hm(Save.d.get("played", 0))]] + ([[T(AdventurerWords.RANK_LINE), T(AdventurerWords.RANK).format({"r": Adventurers.badge()})]] if Adventurers.badge() != "" else []) + ([[T(AdventurerWords.GROUP_LINE), Adventurers.group().name]] if Adventurers.group().has("name") else [])),
		h3(T("Karma")), _karma()])
	var mx := Rules.max_mana()
	var cs := Rules.char_stat
	var rf := Rules.race_fx
	var cdr: float = Rules.insight_bonus("cdr") + (.1 if Rules.landmark("shape") else 0.0) + cs.call("cdr")
	var rows := [
		[T("Health"), str(Rules.max_hp()), true], [T("Health regeneration"), T("{n} per second").format({"n": "%.1f" % (.6 + cs.call("hpRegen"))}), true],
		[T("Mana"), str(roundi(mx)), true], [T("Mana regeneration"), T("{n} per second").format({"n": "%.1f" % ((3 + mx * .04) * (1 + cs.call("manaRegen") + Rules.insight_bonus("manaRegen")))}), true],
		[T("Damage"), _pct(cs.call("dmg") + .03 * (Save.d.lvl - 1) + Rules.insight_bonus("dmg")), true], 
		[T("Cooldown recovery"), _pct(cdr), true], [T("Mana cost"), _pct(-cs.call("manaCost")), cs.call("manaCost") != 0],
		[T("Movement speed"), _pct(cs.call("move") + (.1 if Save.d.seals.has("gales") else 0.0)), true],
		[T("Dash cooldown"), "%.2f s" % (1.2 * (1 - cs.call("dashCd")) * (1 + rf.call("dashCd"))), true],
		[T("Chance to avoid a hit"), "%d%%" % roundi(cs.call("dodge") * 100), cs.call("dodge") > 0],
		[T("Damage taken"), _pct(-(cs.call("armor") + (.1 if Save.d.seals.has("stone") else 0.0))), true],
		[T("Damage paid from mana"), "%d%%" % roundi(cs.call("manaShield") * 100), cs.call("manaShield") > 0],
		[T("Mastery gained"), _pct(cs.call("learn")), cs.call("learn") > 0], [T("Experience gained"), _pct(cs.call("xp") + rf.call("charXp")), cs.call("xp") + rf.call("charXp") != 0],
		[T("Learning magic not yet opened"), _pct(rf.call("learnNew")), rf.call("learnNew") != 0], [T("Mastery past base mastery"), _pct(rf.call("deep")), rf.call("deep") != 0],
		[T("Learned from dodging"), _pct(cs.call("dodgeLearn") + rf.call("dodgeLearn")), cs.call("dodgeLearn") + rf.call("dodgeLearn") != 0],
		[T("Learned from being hit"), _pct(rf.call("hitLearn")), rf.call("hitLearn") != 0],
	]
	# each spell's own critical chance, its form's share of it applied (the base alone said too little)
	var at := 5
	for s in Save.d.slots:
		if s.el and s.form and Rules.unlocked(s.el) and Rules.unlocked(s.form):
			rows.insert(at, [T("Critical chance: {spell}").format({"spell": Magic.spell_name(s.el, s.form)}), Combat.crit_label(Combat.crit_chance(Rules.mods_for(s.el, s.form), s.form)), true])
			at += 1
	var right := page([h2(T("At a glance")), hint(T("Everything here comes from your level, your race, your character tree, arcane insight and seals.")), stats(rows.filter(func(r): return r[2]).map(func(r): return [r[0], r[1]]), true)])
	return [left, right]


## What you are (karma), and what the place you are in knows of you (reputation).
static func _karma() -> Control:
	var b := Karma.band()
	var box := Kit.vbox(4)
	var rows := [[T("You are"), T(b[1])]]
	var z: Dictionary = WorldData.ZONES.get(Save.d.zone, {})
	var here := ""
	if not z.get("npcs", []).is_empty():
		var st := Karma.stage(Save.d.zone)
		rows.append([T("Fame here"), T(Karma.fame(Save.d.zone)[2])])
		if st[0] != "unknown": rows.append([T("Opinion"), T(Karma.view(Save.d.zone)[2])])
		here = T("In {place}: {stage}.").format({"place": T(z.name), "stage": T(st[2]).to_lower()}) + " "
	box.add_child(stats(rows))
	box.add_child(hint(here + T(b[2]) + " " + T("Word of what you do spreads from where you did it, along the roads.")))
	return box


static func _glyphs(ids: Array) -> Control:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", roundi(Kit.px(4)))
	f.add_theme_constant_override("v_separation", roundi(Kit.px(4)))
	for id in ids:
		var g := Control.new()
		g.custom_minimum_size = Vector2.ONE * Kit.px(34)
		var on := Rules.unlocked(id)
		var known := _known(id)
		g.tooltip_text = T(Magic.def(id).name) if on else (T("{name} · not learned yet").format({"name": T(Magic.def(id).name)}) if known else T("Unknown"))
		g.draw.connect(func():
			var cc := g.size / 2
			var c := Magic.color(id)
			if on:
				for i in 4: g.draw_circle(cc, g.size.x / 2 + Kit.px(2) * (4 - i), Color(c, .08))
			g.draw_circle(cc, g.size.x / 2, Color("#1a0f2c"))
			g.draw_arc(cc, g.size.x / 2 - 1, 0, TAU, 32, c if on else Color("#0b0614"), 2, true)
			if known: Icons.draw(g, id, cc, Kit.px(23), Color(c, 1.0 if on else .35))
			else: Ink.draw(g, Look.TITLE, Kit.fs(16), "?", cc, Color("#8a7bb0")))
		f.add_child(g)
	return f


## The character tree across both pages: three branches on the left, two on the right.
static func _tree() -> Array:
	var pts := Rules.points_free()
	var f := minf(1, float(Save.d.cxp) / Rules.char_need(Save.d.lvl))
	var left := page([h2(T("Level {n}").format({"n": Save.d.lvl})), pbar(f, Color("#c9902a")),
		hint(T("{c} / {n} experience, from defeating enemies and from quests.").format({"c": Save.d.cxp, "n": Rules.char_need(Save.d.lvl)}), 13), _branches([0, 1, 2])])
	var head := Kit.hbox(14)
	head.add_child(Kit.rich("[font_size=%d][color=#ffd76a]%d[/color] %s[/font_size]" % [Kit.fs(26), pts, T("point to spend") if pts == 1 else T("points to spend")], 26, Look.GOLD))
	head.get_child(0).add_theme_font_override("normal_font", Look.TITLE)
	head.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rs := gbtn(T("Take all points back"), func():
		Save.d.nodes = []
		save_and_refresh(), true)
	rs.disabled = Save.d.nodes.is_empty()
	rs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(rs)
	var right := page([head, hint(T("This tree is about you, not your spells: health, mana, movement and defence. Changing your mind is always free."), 13), _branches([3, 4])])
	return [left, right]


static func _branches(bs: Array) -> Control:
	var g := HBoxContainer.new()
	g.add_theme_constant_override("separation", roundi(Kit.px(10)))
	for b in bs:
		var c := col(14)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var t := Kit.heading(T(WorldData.BRANCHES[b]), 16, Look.BRASS)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(t)
		var nodes := WorldData.CHAR_NODES.filter(func(n): return n.branch == b)
		nodes.sort_custom(func(x, y): return x.tier < y.tier)
		for n in nodes: c.add_child(_node(n))
		g.add_child(c)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", roundi(Kit.px(14)))
	m.add_child(g)
	return m


static func _node(n: Dictionary) -> Control:
	var have: bool = Save.d.nodes.has(n.id)
	var prev = null
	for x in WorldData.CHAR_NODES:
		if x.branch == n.branch and x.tier == n.tier - 1: prev = x
	var can: bool = not have and Rules.points_free() > 0 and (prev == null or Save.d.nodes.has(prev.id))
	var key: bool = n.get("keystone", false)
	var w := TreeNode.new()
	w.linked = prev != null
	w.prev_have = prev != null and Save.d.nodes.has(prev.id)
	var bg := Color("#2e2560") if have else Color("#1f1a38")
	var edge := (Look.GOLD if have else Look.BRASS) if key else Look.ARC if have else Look.GOLD if can else Color("#3a3360")
	w.add_theme_stylebox_override("panel", Kit.box(bg, edge, 10, 2 if key else 1, Vector4(8, 8, 8, 8)))
	w.custom_minimum_size.y = Kit.px(84)
	var v := Kit.vbox(2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.modulate.a = 1.0 if have or can else .45
	if key: v.add_child(Kit.label(T("Keystone").to_upper(), 10, Look.GOLD, Look.BODY_BOLD))
	v.add_child(Kit.label(T(n.name), 14, Look.INK, Look.BODY_BOLD))
	v.add_child(Kit.label(T(n.desc), 12, Look.MUT, null, true))
	var small := T("Taken · click to give back") if have else T("Take") if can else (T("Needs {name}").format({"name": T(prev.name)}) if prev != null and not Save.d.nodes.has(prev.id) else T("No points left"))
	v.add_child(Kit.label(small, 12, Look.ARC if have else Look.GOLD, null, true))
	for q in v.get_children(): q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.add_child(v)
	var b := _overlay("node:" + n.id, not (have or can), 10)
	w.add_child(b)
	b.pressed.connect(func():
		if have:
			# giving back a node also gives back the nodes after it in that branch
			Save.d.nodes = Save.d.nodes.filter(func(id):
				for o in WorldData.CHAR_NODES:
					if o.id == id: return not (o.branch == n.branch and o.tier >= n.tier)
				return true)
		elif Rules.points_free() > 0: Save.d.nodes.append(n.id)
		save_and_refresh())
	return w


## A see-through button over a card: the card shows, the button takes clicks, hover and focus.
static func _overlay(key: String, disabled: bool, radius: float) -> Button:
	var b := Button.new()
	b.set_meta("key", key)
	b.disabled = disabled
	b.mouse_default_cursor_shape = Control.CURSOR_ARROW if disabled else Control.CURSOR_POINTING_HAND
	var none := StyleBoxEmpty.new()
	for k in ["normal", "pressed", "disabled"]: b.add_theme_stylebox_override(k, none)
	var hv := Kit.box(Color(1, 1, 1, .05), Color(0, 0, 0, 0), radius, 0)
	var f := Kit.box(Color(0, 0, 0, 0), Look.GOLD, radius, 2)
	for st in [hv, f]: st.set_expand_margin_all(Kit.px(8))
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("focus", f)
	return b


## What hangs from your belt (v0.120): your artifacts on the left, the one picked on the right.
static func _belt() -> Array:
	var d := Artifacts._d()
	var A := ArtifactData.ITEMS
	var hook := Control.new()
	hook.custom_minimum_size.y = Kit.px(170 if Artifacts.hooks() < 2 else 236)
	hook.draw.connect(func():
		var c := hook.size / 2
		var y := c.y - Kit.px(48)
		if Artifacts.hooks() > 1:      # the boatman's: rope, with its buckle, seen as it lies round you
			var rope: Texture2D = preload("res://assets/marsh/belt.webp")
			hook.draw_texture_rect_region(rope, Rect2(c.x - Kit.px(150), Kit.px(2), Kit.px(300), Kit.px(150)), Rect2(rope.get_size() * Vector2(.09, .17), rope.get_size() * Vector2(.84, .70)))
			y = Kit.px(98)
		else: hook.draw_line(Vector2(Kit.px(16), y + Kit.px(3)), Vector2(hook.size.x - Kit.px(16), y + Kit.px(3)), Color(0, 0, 0, .2), Kit.px(24))
		if Artifacts.hooks() < 2: hook.draw_line(Vector2(Kit.px(16), y), Vector2(hook.size.x - Kit.px(16), y), Color("#6b4526"), Kit.px(24))
		if Artifacts.hooks() < 2: for k in [-9.5, 9.5]: hook.draw_dashed_line(Vector2(Kit.px(18), y + Kit.px(k)), Vector2(hook.size.x - Kit.px(18), y + Kit.px(k)), Color("#c79a62"), Kit.px(1.5), Kit.px(7))
		var n := Artifacts.hooks()
		for i in n:
			var at := Vector2(c.x + (i - (n - 1) / 2.0) * Kit.px(150), y + Kit.px(30))
			hook.draw_arc(at, Kit.px(11), -PI / 2, PI * .8, 24, Color("#3a2c1c"), Kit.px(6), true)
			hook.draw_arc(at, Kit.px(11), -PI / 2, PI * .8, 24, Color("#d2a24a"), Kit.px(3.4), true)
			if i < d.worn.size(): ArtifactArt.draw(hook, d.worn[i], at + Vector2(0, Kit.px(52)), Kit.px(92), 0.0, .6, false))
	var left := [h2(T(ArtifactData.TITLE)), meta(T(PurseData.NOW).format({"c": Purse.say(Purse.coins())}) + " " + T(PurseData.CARRIED).format({"a": Purse.carries("life"), "b": Purse.carries("mana")})), hint(T(ArtifactData.HINT)), hook]
	var cap := meta("  ·  ".join(PackedStringArray(d.worn.map(func(x): return T(A[x].name)))) if not d.worn.is_empty() else T(ArtifactData.EMPTY))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left += [cap, h3(T(ArtifactData.HOOK if Artifacts.hooks() < 2 else ArtifactData.HOOK_TWO))]
	if Artifacts.hooks() > 1 and d.have.filter(func(x): return ArtifactData.USED.has(x)).size() > 1: left.append(hint(T(ArtifactData.USED_SAY)))
	if d.have.is_empty(): return [page(left + [hint(T(ArtifactData.NONE))]), page([])]
	if not d.have.has(book.gsel): book.gsel = d.worn[0] if not d.worn.is_empty() else d.have[0]
	left.append(list(d.have.map(func(id): return li(id, T(A[id].name), T("on your belt") if d.worn.has(id) else "", Color(A[id].c)))))
	var id: String = book.gsel
	var pic := Control.new()
	pic.custom_minimum_size.y = Kit.px(210)
	pic.draw.connect(func():
		for i in 10: pic.draw_circle(pic.size / 2, Kit.px(100) * (1 - i / 10.0), Color(A[id].c, .035))
		ArtifactArt.draw(pic, id, pic.size / 2, Kit.px(170), 0.0, .6, false))
	var on: bool = d.worn.has(id)
	var b := gbtn(T(ArtifactData.OFF if on else ArtifactData.HANG), func():
		Artifacts.hang(id, not on)
		Sound.play("latch", null, -6)
		save_and_refresh())
	b.set_meta("key", "hang:" + id)
	b.disabled = Run.fight > 0
	var right := [h2(T(A[id].name)), pic, para(T(A[id].does).format({"key": Controls.prompt("belt")}), 17), Kit.gap(4), meta(T(A[id].story)), hint(T(A[id].from)), Kit.gap(8), b]
	if Run.fight > 0: right.append(hint(T(ArtifactData.NOT_NOW)))
	return [page(left), page(right)]


## What you have found and kept (v0.167, docs/tesoros.md): on the left what there is, on the right the one picked.
static func _treasures() -> Array:
	var W := TreasureData
	var have: Array = Treasures._d().have if Treasures.any() else []
	var left := [h2(T(W.TITLE)), hint(T(W.HINT))]
	if have.is_empty(): return [page(left + [hint(T(W.NONE))]), page([])]
	if not have.has(book.gsel): book.gsel = have[0]
	left += [Kit.gap(6), list(have.map(func(id): return li(id, T(W.ITEMS[id].name), "", Color(W.ITEMS[id].c))))]
	var id: String = book.gsel
	var pic := Control.new()
	pic.custom_minimum_size.y = Kit.px(230)
	pic.draw.connect(func(): TreasureArt.draw(pic, id, pic.size / 2, Kit.px(1.0)))
	var right := [h2(T(W.ITEMS[id].name)), pic, para(T(W.ITEMS[id].looks), 17), Kit.gap(4), hint(T(W.ITEMS[id].from))]
	for s in Treasures.learnt(id): right += [Kit.gap(4), meta(s)]
	return [page(left), page(right)]


static func _mirror() -> Array:
	var robe: String = Save.d.get("robe", "purple")
	var lea: String = Save.d.get("leather", "robe")
	var mirror := Control.new()
	mirror.custom_minimum_size.y = Kit.px(210)
	mirror.draw.connect(func():
		var cc := mirror.size / 2
		var R := Kit.px(170)
		for i in 12: mirror.draw_circle(cc, R * (1 - i / 12.0), Color("#d9c69a", .12)))
	var img := MirrorMage.new()
	img.custom_minimum_size = Vector2.ONE * Kit.px(200)
	img.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	img.position = Vector2(-Kit.px(100), -Kit.px(100))
	mirror.add_child(img)
	mirror.resized.connect(func(): img.position = mirror.size / 2 - img.custom_minimum_size / 2)
	var robes := HFlowContainer.new()
	robes.add_theme_constant_override("h_separation", roundi(Kit.px(5)))
	robes.add_theme_constant_override("v_separation", roundi(Kit.px(12)))
	var first := true
	for k in Rules.ROBES:
		var sw := _swatch(Color(Rules.ROBES[k]), robe == k, T(k.capitalize()), func():
			Save.d.robe = k
			if book.world and book.world.player: book.world.player.refresh_look()
			save_and_refresh())
		sw.set_meta("key", "robe:" + k)
		if robe == k: sw.set_meta("first", true)
		robes.add_child(sw)
	# which hand holds your grimoire (the other casts)
	var sides := Kit.hbox(10)
	var side: String = Save.d.get("book_side", "right")
	for k in ["left", "right"]:
		var b := Kit.button(("● " if side == k else "") + T("Left hand" if k == "left" else "Right hand"), func():
			Save.d.book_side = k
			save_and_refresh(), "gbtn")
		b.set_meta("key", "book_side:" + k)
		if side == k: b.set_meta("first", true)
		sides.add_child(b)
	var parts := [h2(T("Mirror")), hint(T("How you look out in the world.")), mirror, h3(T("Robe")), robes]
	# the Sunward Order's cloak, for its members: worn or not, as you like (v0.66.1)
	if Guild.member() and Guild.cloak_art():
		var wear := Kit.hbox(10)
		var on: bool = Save.d.guild.get("wear", true)
		for k in [true, false]:
			var b := Kit.button(("● " if on == k else "") + T(GuildData.WEAR if k else GuildData.WEAR_NOT), func():
				Save.d.guild.wear = k
				if book.world and book.world.player: book.world.player.refresh_look()
				save_and_refresh(), "gbtn")
			b.set_meta("key", "cloak:%s" % k)
			wear.add_child(b)
		parts += [h3(T(Guild.D().CLOAK)), wear]
		if not Guild.standing(): parts.append(hint(T(Guild.D().CLOAK_KEPT)))
	parts += [h3(T("Grimoire hand")), sides,
		hint(T("Your grimoire floats over one hand, open at your spell's page; the page lights up with its element as you cast."))]
	var left := page(parts)
	var leathers := GridContainer.new()
	leathers.columns = 5
	leathers.add_theme_constant_override("h_separation", roundi(Kit.px(5)))
	leathers.add_theme_constant_override("v_separation", roundi(Kit.px(20)))
	var m := _swatch(Color(Rules.ROBES[robe]), lea == "robe", T("Match my robe"), func():
		Save.d.leather = "robe"
		save_and_refresh(), true)
	m.set_meta("key", "leather:robe")
	leathers.add_child(m)
	for k in Rules.ROBES:
		var sw := _swatch(Color(Rules.ROBES[k]), lea == k, T(k.capitalize()), func():
			Save.d.leather = k
			save_and_refresh())
		sw.set_meta("key", "leather:" + k)
		leathers.add_child(sw)
	var mini := PanelContainer.new()
	var cov := Book.Cover.new()
	mini.add_theme_stylebox_override("panel", Kit.box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, Vector4(16, 16, 16, 16)))
	var bgc := Control.new()
	bgc.show_behind_parent = true
	bgc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tex := Book.leather_tex(book.leather())
	bgc.draw.connect(func():
		bgc.draw_texture_rect(tex, Rect2(Vector2.ZERO, bgc.size), false)
		Look.rrect_line(bgc, Rect2(Vector2.ZERO, bgc.size), Kit.px(10), Color(0, 0, 0, .45), 2))
	mini.add_child(bgc)
	var rc := RuneCircle.new("el")
	rc.custom_minimum_size = Vector2.ONE * Kit.px(300)
	rc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mini.add_child(rc)
	cov.queue_free()
	var right := page([h2(T("Your grimoire")), hint(T("The leather of this book.")), leathers, hint(T("Matching your robe.") if lea == "robe" else T("Its own colour.")), Kit.gap(8), mini])
	return [left, right]


static func _swatch(c: Color, on: bool, tip: String, fn: Callable, match_robe := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2.ONE * Kit.px(36)
	b.tooltip_text = tip
	b.flat = true
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("focus", Kit.box(Color(0, 0, 0, 0), Color("#8a5a2a"), 16, 2))
	b.draw.connect(func():
		var cc := b.size / 2
		var r := b.size.x / 2 - Kit.px(3)
		if on: b.draw_circle(cc, r + Kit.px(3), Color("#c9902a"))
		else: b.draw_circle(cc, r + Kit.px(1), Color("#b59a68"))
		b.draw_circle(cc, r, Color("#3b2a1c"))
		b.draw_circle(cc, r - Kit.px(2), c)
		if match_robe:
			b.draw_arc(cc, r - Kit.px(6), -PI / 2, PI / 2, 16, Color(1, 1, 1, .4), Kit.px(8), true)
			Ink.draw(b, Look.BODY_BOLD, Kit.fs(16), "≡", cc, Color.WHITE))
	b.pressed.connect(fn)
	return b


# ---------- Journal ----------
## The two lists of the first tab: what people have asked of you, and what you have only heard (v0.109).
static func _sides(on_rumours: bool) -> Control:
	var h := Kit.hbox(20)
	for side in [false, true]:
		var on: bool = side == on_rumours
		var b := Button.new()
		var name := T("Rumours") if side else T("Quests")
		var tw := Look.TITLE.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(26)).x
		b.custom_minimum_size = Vector2(tw, Kit.px(38))
		b.set_meta("key", "side:%s" % side)
		b.mouse_default_cursor_shape = Control.CURSOR_ARROW if on else Control.CURSOR_POINTING_HAND
		for s in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.pressed.connect(func():
			if on: return
			book.rumours = side
			book.gsel = ""
			Sound.play("page")
			book.refresh()
			for pg in book._pages: pg.turn_in(1 if side else -1))
		for s in [b.mouse_entered, b.mouse_exited, b.focus_entered, b.focus_exited]: s.connect(b.queue_redraw)
		var unread: bool = side and not on and Rumours.unread() > 0
		b.draw.connect(func():
			var lit: bool = on or b.is_hovered() or b.has_focus()
			b.draw_string(Look.TITLE, Vector2(0, Kit.px(28)), name, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.fs(26), Kit.PAGE_HEAD if on else Color("#8a6a44") if lit else Color("#b39b72"))
			if on: b.draw_line(Vector2(0, Kit.px(36)), Vector2(tw, Kit.px(36)), Color("#8a5a2a"), Kit.px(2), true)
			elif b.has_focus(): b.draw_line(Vector2(0, Kit.px(36)), Vector2(tw, Kit.px(36)), Color("#b39b72"), Kit.px(1.5), true)
			if unread: b.draw_circle(Vector2(tw + Kit.px(7), Kit.px(9)), Kit.px(4), Color("#c0442a"), true, -1, true))
		h.add_child(b)
	return h


## The rumours: those still to look into, and what came of the others. Never a count, a mark or a prize.
static func _rumours() -> Array:
	var open := Rumours.open_ones()
	var past := Rumours.past()
	var all := open + past
	var id := book.gsel.trim_prefix("r:")
	if not all.has(id): id = all[0] if all else ""
	book.gsel = "r:" + id if id != "" else ""
	var line := func(x: String, done: bool) -> Control:
		var fresh: bool = Rumours.rec(x).get("new", false) and x != id
		return li("r:" + x, T(Rumours.def(x).title), T(Rumours.def(x).place), Color("#c0442a") if fresh else Color("#b59a68"), "done" if done else "", T("new") if fresh else "")
	var left := [_sides(true), hint(T("What you have heard about. Nobody has asked anything of you."))]
	if open: left.append(list(open.map(func(x): return line.call(x, false))))
	if past:
		left.append(h3(T("Now I know")))
		left.append(list(past.map(func(x): return line.call(x, true))))
	if id == "":
		left.append(Kit.gap(6))
		left.append(para(T("Nothing yet. People talk in the streets, by the fire of an inn, and on papers nobody picks up.")))
		return [page(left), page([hint(T("What you hear will be written here."), 16)])]
	var r := Rumours.def(id)
	var rec := Rumours.rec(id)
	rec.new = false
	var right := page([h2(T(r.title))])
	for i in rec.v.size():
		var said := Rumours.voice(id, rec.v[i])
		if i == 1: right.add_child(h3(T("They also say")))
		var hour := Rumours.since(id) if i == 0 else ""
		right.add_child(meta(said[0] + (" · " + hour if hour != "" else "")))
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left", roundi(Kit.px(14)))
		m.add_theme_constant_override("margin_bottom", roundi(Kit.px(6)))
		m.add_child(Kit.label(T(RumourData.SAID).format({"words": said[1]}), 17, Kit.PAGE_INK, Look.BODY_ITALIC, true))
		right.add_child(m)
	var truth := Rumours.truth(id)
	if truth == "":
		right.add_child(Kit.gap(4))
		right.add_child(para(T(r.look)))
	else:
		right.add_child(h3(T("What there was")))
		right.add_child(para(T(truth)))
	if Save.d.quests.has(r.get("quest", "")):
		right.add_child(Kit.gap(8))
		right.add_child(gbtn(T("See the quest"), func(): book.go("quests", r.quest)))
	return [page(left), right]


static func _quests() -> Array:
	# (opened by a link, the page picked says which list it is in)
	if book.gsel != "": book.rumours = book.gsel.begins_with("r:")
	if book.rumours: return _rumours()
	var order := {"ready": 0, "active": 1, "done": 2}
	var live := func(id): return Save.d.quests.has(id) and Save.d.quests[id].state in ["active", "ready"]
	var qs := WorldData.QUESTS.filter(func(q): return Save.d.quests.has(q.id))
	qs.sort_custom(func(x, y): return order[Save.d.quests[x.id].state] < order[Save.d.quests[y.id].state])
	if book.gsel == "" or not qs.any(func(q): return q.id == book.gsel): book.gsel = qs[0].id if qs else ""
	var items := []
	for q in qs:
		var st: String = Save.d.quests[q.id].state
		var note := Quests.progress(q.id) if st == "active" else T("completed") if st == "ready" else T("rewarded")
		items.append(li(q.id, T(q.name), note, Color("#b59a68") if st != "ready" else Color("#c9902a"), st, T("pinned") if Save.d.pinned.has(q.id) and st != "done" else ""))
	var pinned: int = Save.d.pinned.filter(live).size()
	var left := page([_sides(false), hint(T("Pin up to 3 to follow them on screen ({n}/3 pinned).").format({"n": pinned})), list(items) if items else hint(T("No quests yet. Talk to Warden Tobin in Hollowmere."))])
	var q = null
	for x in WorldData.QUESTS:
		if x.id == book.gsel: q = x
	if q == null: return [left, page([hint(T("Quests you take will be written here."), 16)])]
	var st: Dictionary = Save.d.quests[q.id]
	var pin: bool = Save.d.pinned.has(q.id)
	var giver := T(Quests.giver_name(Quests.payer(q)))
	var right := page([h2(T(q.name)), meta(T("From {giver} · {xp} experience").format({"giver": giver, "xp": q.xp}) + (" · " + Purse.say(Purse.pays(q.id)) if Purse.pays(q.id) > 0 else "") + (" · " + T(q.reward) if q.get("reward") else ""))])
	if st.state == "ready":
		var dn := PanelContainer.new()
		var s2 := Kit.box(Color("#ffd76a33"), Color(0, 0, 0, 0), 3, 0, Vector4(10, 6, 10, 6))
		s2.border_width_left = roundi(Kit.px(3))
		s2.border_color = Color("#c9902a")
		dn.add_theme_stylebox_override("panel", s2)
		dn.add_child(Kit.label(T("Quest completed! Go to {giver} to get your reward.").format({"giver": giver}), 16, Color("#8a5a10"), Look.BODY_BOLD, true))
		right.add_child(dn)
	right.add_child(para(T(q.desc)))
	if Quests.asks(q) != q.desc: right.add_child(para(T(Quests.asks(q))))
	if st.state == "active":
		var goal: float = q.goal.get("n", 1)
		right.add_child(pbar(minf(1, st.get("n", 0) / maxf(1, goal))))
		right.add_child(hint(T("Progress: {p}.").format({"p": Quests.progress(q.id)}).trim_suffix(".")))
	elif st.state == "done": right.add_child(hint(T("Rewarded.")))
	# what you have found out: in pencil while it is only a question, in ink once you know (docs/notas-mision.md)
	var notes := Commission.notes(q.id)
	if not notes.is_empty():
		right.add_child(Kit.gap(6))
		right.add_child(h3(T("Notes")))
		for s in notes: right.add_child(Kit.label(T(s[0]), 16, Kit.PAGE_INK if s[1] else Color("#857a70"), Look.BODY if s[1] else Look.BODY_ITALIC, true))
	var links := Kit.hbox(8)
	if st.state != "done":
		var full: bool = Save.d.pinned.filter(live).size() >= 3
		var b := gbtn(T("Unpin from the screen") if pin else T("Pin to the screen"), func():
			var cur: Array = Save.d.pinned.filter(live)
			if cur.has(q.id): cur.erase(q.id)
			elif cur.size() < 3: cur.append(q.id)
			Save.d.pinned = cur
			save_and_refresh())
		b.disabled = not pin and full
		if b.disabled: b.tooltip_text = T("3 quests are already pinned")
		links.add_child(b)
	# who asked for it, for when you no longer remember
	if People.listed(q.giver): links.add_child(gbtn(T("Who gave it"), func(): book.go("people", q.giver)))
	var heard := Rumours.of_quest(q.id)
	if heard != "": links.add_child(gbtn(T("How I heard of it"), func(): book.go("quests", "r:" + heard)))
	right.add_child(Kit.gap(8))
	right.add_child(links)
	return [left, right]


static func _deeds() -> Array:
	var ds: Array = Save.d.get("deeds", [])
	# a deed opened in full: the situation on the left, what you did and what it earned on the right
	for d in ds:
		if d.id == book.deed_full: return _deed_pages(d)
	if book.gsel == "" or not ds.any(func(x): return x.id == book.gsel): book.gsel = ds[-1].id if ds else ""
	var items := []
	for i in range(ds.size() - 1, -1, -1): items.append(_deed_li(ds[i]))
	var left := page([h2(T("Deeds")), hint(T("What you have done in the world, as it happened: the people you helped, and the ones you failed or wronged. Every mage's record is different.")),
		list(items) if items else hint(T("Nothing written yet."))])
	var x = null
	for y in ds:
		if y.id == book.gsel: x = y
	if x == null: return [left, page([hint(T("Your deeds will be written here."), 16)])]
	var right := page([_picture(x, x.get("snap2", "").length() > 10), h2(x.name), para(x.line)])
	right.add_child(gbtn(T("Read the full page"), func():
		book.deed_full = x.id
		book.refresh()
		for pg in book._pages: pg.turn_in(1)))
	return [left, right]


## A deed in the list: its picture and its line, edged green when you saved it and red when you did not.
static func _deed_li(d: Dictionary) -> Button:
	var on: bool = book.gsel == d.id
	var b := li(d.id, "", "", Color("#5a8a2a") if d.outcome == "saved" else Color("#a0301a"))
	for c in b.get_children(): c.free()
	b.custom_minimum_size.y = Kit.px(66)
	var row := Kit.hbox(10)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = Kit.px(13)
	row.offset_right = -Kit.px(10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := snap_tex(d.get("snap2", "") if d.get("snap2", "").length() > 10 else d.get("snap", ""))
	if tex:
		var th := Control.new()
		th.custom_minimum_size = Vector2(Kit.px(72), Kit.px(50))
		th.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		th.mouse_filter = Control.MOUSE_FILTER_IGNORE
		th.material = _sepia(d.outcome != "saved")
		th.draw.connect(func():
			th.draw_rect(Rect2(Vector2(0, 1), th.size), Color(.42, .29, .13, .3))
			th.draw_rect(Rect2(Vector2.ZERO, th.size), Color("#fbf6e8"))
			th.draw_texture_rect_region(tex, Rect2(Vector2.ONE * 3, th.size - Vector2.ONE * 6), _cover_region(tex, th.size - Vector2.ONE * 6)))
		row.add_child(th)
	var l := Kit.label(d.line, 14, Color("#8a2a1a") if d.outcome != "saved" else Kit.PAGE_INK, null, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	b.add_child(row)
	if on: b.set_meta("first", true)
	return b


## A deed's picture as a texture (it is kept in the save as a JPEG in base64).
static var _tex_cache := {}
static func snap_tex(b64: String) -> Texture2D:
	if b64.length() < 10: return null
	var key := b64.md5_text()
	if _tex_cache.has(key): return _tex_cache[key]
	var img := Image.new()
	if img.load_jpg_from_buffer(Marshalls.base64_to_raw(b64)) != OK: return null
	var t := ImageTexture.create_from_image(img)
	_tex_cache[key] = t
	return t


## The part of a picture that fills a box of this shape, centred (object-fit: cover).
static func _cover_region(tex: Texture2D, box: Vector2) -> Rect2:
	var ts := tex.get_size()
	var k := maxf(box.x / ts.x, box.y / ts.y)
	var vis := box / k
	return Rect2((ts - vis) / 2, vis)


## Old photographs: sepia, and redder and darker for a deed that went wrong.
static var _sepia_cache := {}
static func _sepia(bad: bool) -> ShaderMaterial:
	if _sepia_cache.has(bad): return _sepia_cache[bad]
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform bool bad = false;
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	vec3 sep = vec3(dot(c.rgb, vec3(.393, .769, .189)), dot(c.rgb, vec3(.349, .686, .168)), dot(c.rgb, vec3(.272, .534, .131)));
	vec3 o = mix(c.rgb, min(sep, vec3(1.0)), .55);
	if (bad) o = mix(o, o * vec3(1.15, .78, .7), .6) * .82;
	COLOR = vec4(o, c.a);
}"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("bad", bad)
	_sepia_cache[bad] = m
	return m


## The picture of a deed, framed like an illustration pasted into the book, with two strips of tape.
static func _picture(d: Dictionary, after := false) -> Control:
	var tex := snap_tex(d.get("snap2", "") if after else d.get("snap", ""))
	if tex == null: return Kit.gap(2)
	var wrap := CenterContainer.new()
	var w := Kit.px(380 if not after else 320)
	var ph := Control.new()
	var ts := tex.get_size()
	var ih := minf(w * ts.y / ts.x, Kit.px(250) if after else 9999.0)
	ph.custom_minimum_size = Vector2(w + Kit.px(16), ih + Kit.px(18))
	var tilt := deg_to_rad(1.4 if after else -1.2)
	var img := Control.new()
	img.material = _sepia(d.outcome != "saved")
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ph.draw.connect(func():
		ph.draw_set_transform(ph.size / 2, tilt)
		var r := Rect2(-ph.size / 2, ph.size)
		ph.draw_rect(Rect2(r.position + Vector2(0, 2), r.size), Color(.42, .29, .13, .33))
		ph.draw_rect(r, Color("#fbf6e8"))
		ph.draw_rect(r, Color("#c9b48a"), false, 1))
	img.draw.connect(func():
		img.draw_set_transform(img.size / 2, tilt)
		var inner := Rect2(-img.size / 2 + Vector2(Kit.px(8), Kit.px(8)), img.size - Vector2(Kit.px(16), Kit.px(18)))
		img.draw_texture_rect_region(tex, inner, _cover_region(tex, inner.size)))
	var tape := Control.new()
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tape.draw.connect(func():
		for side in [-1, 1]:
			tape.draw_set_transform(Vector2(tape.size.x / 2 + side * (tape.size.x / 2 - Kit.px(42)), Kit.px(1)), tilt + deg_to_rad(-8 if side < 0 else 7))
			tape.draw_rect(Rect2(-Kit.px(28), -Kit.px(9), Kit.px(56), Kit.px(18)), Color("#e8dcb8cc")))
	ph.add_child(img)
	ph.add_child(tape)
	wrap.add_child(ph)
	return wrap


## A deed in full: the situation on the left; what you did, and what it earned, on the right.
static func _deed_pages(d: Dictionary) -> Array:
	var bad: bool = d.outcome != "saved"
	var head := T("Saved") if d.outcome == "saved" else T("Razed") if d.outcome == "razed" else T("Lost")
	var red := Color("#8a2414")
	var dtext := func(t: String) -> Label: return Kit.label(t, 17, Color("#6a2414") if bad else Color("#4a3420"), Look.BODY_ITALIC, true)
	var left := page([Kit.label(T("A deed · {how}").format({"how": head}).to_upper(), 12, Color("#a0301a") if bad else Color("#8a5a2a"), Look.BODY_BOLD),
		h2(d.name, red if bad else null), _picture(d), dtext.call(d.before)])
	var right := page([_picture(d, true), h3(T("What you did"), red if bad else null), dtext.call(d.after),
		h3(T("What it earned you") if not bad else T("What you took from it"), red if bad else null)])
	var ledger := col(0)
	for r in d.rows:
		var tot: bool = r[0] == T("Total")
		var row := Kit.hbox(12)
		row.custom_minimum_size.y = Kit.px(32)
		var k := Kit.label(r[0], 15, Kit.PAGE_HEAD if tot else Kit.PAGE_INK, Look.BODY_BOLD if tot else null, true)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(k)
		var v := Kit.label(r[1], 15, red if bad else Color("#8a5a10") if tot else Kit.PAGE_HEAD, Look.BODY_BOLD, true)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(v)
		row.draw.connect(func():
			if tot: row.draw_line(Vector2(0, 0), Vector2(row.size.x, 0), Color("#8a6a3a"), 2)
			else:
				var x := 0.0
				while x < row.size.x:
					row.draw_line(Vector2(x, row.size.y - .5), Vector2(minf(x + 4, row.size.x), row.size.y - .5), Color("#b59a6888"), 1)
					x += 7)
		ledger.add_child(row)
	right.add_child(ledger)
	right.add_child(Kit.gap(8))
	right.add_child(hint(T("Written in your book. You can read it again in the journal, under Deeds.")))
	right.add_child(gbtn(T("All deeds"), func():
		book.gsel = book.deed_full
		book.deed_full = ""
		book.refresh()
		for pg in book._pages: pg.turn_in(-1), true))
	if bad:
		# scorch at the corner of the page
		var sc := Control.new()
		sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sc.custom_minimum_size.y = 1
		sc.draw.connect(func():
			for i in 8: sc.draw_circle(Vector2(sc.size.x + Kit.px(20), Kit.px(160)), Kit.px(200) * (1 - i / 8.0), Color(.24, .09, .03, .06)))
		right.add_child(sc)
	return [left, right]


static func _notes() -> Array:
	var notes: Array = Save.d.get("notes", [])
	var troubles: Dictionary = Save.d.get("troubles", {})
	var kinds := TroubleData.KINDS.values().filter(func(k): return notes.any(func(n): return n.begins_with(k.id + ":")) or TroubleData.TROUBLES.any(func(d): return d.kind == k.id and troubles.has(d.id)))
	if book.gsel == "" or not (kinds.any(func(k): return k.id == book.gsel) or CrossData.KINDS.has(book.gsel) or book.gsel == "hearth"): book.gsel = kinds[0].id if kinds else ""
	var items := []
	for k in kinds:
		var tried := MagicData.ELS.filter(func(e): return notes.has(k.id + ":" + e)).size()
		items.append(li(k.id, T(k.name), T("{n} of {m} elements tried").format({"n": tried, "m": MagicData.ELS.size()}), Color("#ff8a3a")))
	# places in the world that answer conjuring (v0.80)
	var places := CrossData.KINDS.keys().filter(func(id): return notes.any(func(n): return n.begins_with(id + ":")))
	for id in places:
		var tried := MagicData.ELS.filter(func(e): return notes.has("%s:create:%s" % [id, e])).size()
		items.append(li(id, T(CrossData.KINDS[id]), T("{n} of {m} elements tried").format({"n": tried, "m": MagicData.ELS.size()}), Color(CrossData.KIND_COLORS[id])))
	# the campfire and light (v0.82)
	var fires := HearthData.NOTES.filter(func(n): return notes.has("hearth:" + n.id)).size()
	if fires: items.append(li("hearth", T(HearthData.NAME), T("{n} of {m} found").format({"n": fires, "m": HearthData.NOTES.size()}), Color("#ffb14a")))
	if book.gsel == "" and places: book.gsel = places[0]
	if book.gsel == "" and fires: book.gsel = "hearth"
	var left := page([h2(T("Field notes")), hint(T("Magic is not only for fighting. Troubles in the world can be solved with it, and each element does something different. Better fits teach more, and the first time you solve one with a new element teaches more still.")),
		hint(T("People you have helped: {n}.").format({"n": Save.d.get("thanks", 0)})), list(items) if items else hint(T("Nothing yet. Keep your eyes open: someone will need your magic."))])
	if book.gsel == "hearth": return [left, _hearth_notes()]
	if CrossData.KINDS.has(book.gsel): return [left, _place_notes(book.gsel)]
	if not TroubleData.KINDS.has(book.gsel): return [left, page([hint(T("What you learn about the world will be written here."), 16)])]
	var k: Dictionary = TroubleData.KINDS[book.gsel]
	var right := page([h2(T(k.name))])
	for e in MagicData.ELS:
		var tried: bool = notes.has(k.id + ":" + e)
		var f: String = k.fit[e]
		var row := Kit.hbox(8)
		row.add_child(_glyph(e, Magic.color(e), tried, 26))
		var t := Kit.rich("[b]%s[/b]  %s" % [T(MagicData.ELEMENTS[e].name), T(k.line[e]) if tried else T("Not tried yet.")], 14, Kit.PAGE_INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.modulate.a = 1.0 if tried else .55
		row.add_child(t)
		# a cracked seal: you have been warned that this element harms it, and now it costs karma
		if Save.d.warned.has(k.id + ":" + e) or Save.d.warned.has(k.id + ":absorb:" + e): row.add_child(_cracked_seal())
		row.add_child(Kit.label(T(TroubleData.FIT_NAME[f]) if tried else "?", 12, Kit.PAGE_HINT, Look.BODY_BOLD))
		right.add_child(row)
	# (one conjuring after another: only those you have found; nothing says that there are more)
	for id in PairData.PAIRS.get(k.id, {}):
		if not Save.d.notes.has("%s:pair:%s" % [k.id, id]): continue
		var two: PackedStringArray = id.split("+")
		var pr := Kit.hbox(8)
		for e in two: pr.add_child(_glyph(e, Magic.color(e), true, 26))
		var pt := Kit.rich("[b]%s[/b]  %s" % [T("{a}, then {b}").format({"a": T(MagicData.ELEMENTS[two[0]].name), "b": T(MagicData.ELEMENTS[two[1]].name).to_lower()}), T(PairData.PAIRS[k.id][id].line)], 14, Kit.PAGE_INK)
		pt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pr.add_child(pt)
		pr.add_child(Kit.label(T(TroubleData.FIT_NAME[PairData.PAIRS[k.id][id].fit]), 12, Kit.PAGE_HINT, Look.BODY_BOLD))
		right.add_child(pr)
	right.add_child(h3(T("Places")))
	var rows := []
	for d in TroubleData.TROUBLES.filter(func(d): return d.kind == k.id):
		var st = troubles.get(d.id)
		rows.append([Troubles.cap(T(d.name)), T("Not seen yet") if st == null else T("Saved with {el}").format({"el": T(MagicData.ELEMENTS[st.el].name) if MagicData.ELEMENTS.has(st.get("el", "")) else T("magic")}) if st.state == "done" else T("Burned to the ground") if st.get("razed") else T("Lost")])
	right.add_child(stats(rows))
	return [left, right]


## What you know of a kind of place that answers conjuring: each element created there, what absorbing did, and the
## compound conjurings you have found on it.
static func _place_notes(id: String) -> Control:
	var right := page([h2(T(CrossData.KINDS[id]))])
	var row := func(e: String, title: String, text: String, tried: bool, fit: String, note: String) -> void:
		var r := Kit.hbox(8)
		r.add_child(_glyph(e, Magic.color(e), tried, 26))
		var t := Kit.rich("[b]%s[/b]  %s" % [title, text], 14, Kit.PAGE_INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.modulate.a = 1.0 if tried else .55
		r.add_child(t)
		if Save.d.warned.has(note): r.add_child(_cracked_seal())
		r.add_child(Kit.label(T(TroubleData.FIT_NAME[fit]) if tried else "?", 12, Kit.PAGE_HINT, Look.BODY_BOLD))
		right.add_child(r)
	var does: Dictionary = CrossData.DOES[id]
	for e in MagicData.ELS:
		var note := "%s:create:%s" % [id, e]
		var tried: bool = Save.d.notes.has(note)
		row.call(e, T(MagicData.ELEMENTS[e].name), T(does.create[e].line) if tried else T("Not tried yet."), tried, does.create[e].fit, note)
	for e in does.absorb:
		var note := "%s:absorb:%s" % [id, e]
		if Save.d.notes.has(note): row.call(e, T("Absorbing {el}").format({"el": T(MagicData.ELEMENTS[e].name).to_lower()}), T(does.absorb[e].line), true, does.absorb[e].fit, note)
	var made: Array = does.create.values().filter(func(x): return x.has("as")).map(func(x): return x["as"])
	for base in made:
		for e in CrossData.MIX.get(base, {}):
			var note := "mix:%s+%s" % [base, e]
			if Save.d.notes.has(note): row.call(e, T(CrossData.MIX_NAMES["%s+%s" % [base, e]]), T(CrossData.MIX[base][e].line), true, CrossData.MIX[base][e].fit, note)
	return right


## What you know of campfires and light: what you have found, and how many are left to find.
static func _hearth_notes() -> Control:
	var right := page([h2(T(HearthData.NAME))])
	for n in HearthData.NOTES:
		var found: bool = Save.d.notes.has("hearth:" + n.id)
		var r := Kit.hbox(8)
		r.add_child(_glyph(n.el, Magic.color(n.el), found, 26))
		var t := Kit.rich("[b]%s[/b]  %s" % [T(n.name), T(n.line)] if found else T("Not found yet."), 14, Kit.PAGE_INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.modulate.a = 1.0 if found else .55
		r.add_child(t)
		right.add_child(r)
	return right


## A small wax seal with a crack across it, in the colour of lost karma.
static func _cracked_seal() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(18, 18)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func():
		var o := Vector2(9, 9)
		c.draw_circle(o, 7.5, Color("#8a3a30"))
		c.draw_arc(o, 5, 0, TAU, 20, Color("#c07060"), 1.2, true)
		c.draw_polyline(PackedVector2Array([o + Vector2(-2, -7.5), o + Vector2(0, -2), o + Vector2(-1.5, 1.5), o + Vector2(1.5, 7.5)]), Color("#f3e6c8"), 1.4, true))
	return c


static func _combos() -> Array:
	var cs: Array = MagicData.COMBOS
	if book.gsel == "" or not cs.any(func(c): return c.id == book.gsel): book.gsel = cs[0].id
	var items := []
	for c in cs:
		var f: bool = Save.d.found.get(c.id, false)
		items.append(li(c.id, T(c.name) if f else T("Undiscovered"), "%s + %s" % [T(MagicData.ELEMENTS[c.a].name), T(MagicData.ELEMENTS[c.b].name)], Color(c.c), "" if f else "unk"))
	var c: Dictionary = cs.filter(func(x): return x.id == book.gsel)[0]
	var names := "%s + %s" % [T(MagicData.ELEMENTS[c.a].name), T(MagicData.ELEMENTS[c.b].name)]
	var right: Control
	if Save.d.found.get(c.id, false): right = page([h2(T(c.name), Color(c.c)), meta(names), para(T(c.desc))])
	else: right = page([h2(T("Undiscovered")), meta(names), hint(T("Hit an enemy carrying {a} with {b} (or the other way round) to find out.").format({"a": T(MagicData.ELEMENTS[c.a].name).to_lower(), "b": T(MagicData.ELEMENTS[c.b].name).to_lower()}), 16)])
	return [page([h2(T("Combos")), hint(T("Hit an enemy carrying one element's status with a different element.")), list(items)]), right]


static func _seals() -> Array:
	var ids: Array = WorldData.SEALS.keys()
	if not ids.has(book.gsel): book.gsel = ids[0]
	var items := []
	for id in ids:
		var s: Dictionary = WorldData.SEALS[id]
		var have: bool = Save.d.seals.has(id)
		items.append(li(id, T(s.name) if have else T("Unknown seal"), T(MagicData.ELEMENTS[s.el].name), Magic.color(s.el), "" if have else "unk"))
	var x: Dictionary = WorldData.SEALS[book.gsel]
	var right: Control
	if Save.d.seals.has(book.gsel): right = page([h2(T(x.name), Magic.color(x.el)), para(T(x.desc))])
	else: right = page([h2(T("Unknown seal")), hint(T("Clear the {el} dungeon to earn it.").format({"el": T(MagicData.ELEMENTS[x.el].name).to_lower()}), 16)])
	return [page([h2(T("Seals")), hint(T("The first clear of each dungeon leaves a seal: a lasting reward. {n} of {m}.").format({"n": Save.d.seals.size(), "m": ids.size()})), list(items)]), right]


static func _know() -> Array:
	var known := (MagicData.ELS + MagicData.FORM_IDS).filter(func(id): return Save.d.xp.get(id, 0) > 0)
	if not known.has(book.gsel): book.gsel = known[0] if known else ""
	var items := []
	for id in known:
		items.append(li(id, T(Magic.def(id).name), T("mastery {n}").format({"n": Rules.level_of(id)}) if Rules.unlocked(id) else T("learning ({n})").format({"n": Rules.level_of(id)}), Magic.color(id), "", "", id))
	var left := page([h2(T("Knowledge")), hint(T("{k} creatures defeated · {t} played · arcane insight {i}.").format({"k": Save.d.kills, "t": Kit.hm(Save.d.get("played", 0)), "i": Rules.insight_level()})), list(items, true)])
	if book.gsel == "": return [left, page([hint(T("Magic you learn will be written here."), 16)])]
	var id := book.gsel
	var c := Magic.color(id)
	var big := _glyph(id, c, Rules.unlocked(id), 72)
	big.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var right := page([big, h2(T(Magic.def(id).name), c),
		meta(T("Mastery {n} of {m}").format({"n": Rules.level_of(id), "m": Magic.deep_max(id)}) if Rules.unlocked(id) else T("Learning: {n}").format({"n": Rules.level_of(id)})),
		pbar(minf(1, float(Rules.level_of(id)) / Magic.deep_max(id)), c), para(T(Magic.def(id).get("desc", "")))])
	right.add_child(gbtn(T("Open in the spellbook (T)"), func():
		book.rune = id
		book.open_section("spells", "el" if Magic.is_el(id) else "fo")))
	return [left, right]


# ---------- small drawn parts ----------
## A level number at the left of a ladder row; milestones get a coloured gem.
class LevelBadge:
	extends Control
	var level := 1
	var mile := false
	var c := Color.WHITE
	func _draw() -> void:
		var cc := size / 2
		if mile:
			var w := size.x / 2
			var h := minf(size.y / 2, Kit.px(30))
			draw_colored_polygon(PackedVector2Array([cc + Vector2(0, -h), cc + Vector2(w, -h * .55), cc + Vector2(w, h * .55), cc + Vector2(0, h), cc + Vector2(-w, h * .55), cc + Vector2(-w, -h * .55)]), c)
			Ink.draw(self, Look.BODY_BOLD, Kit.fs(12), str(level), cc, Color("#17132e"))
		else:
			Look.rrect(self, Rect2(Vector2.ZERO, size), Kit.px(4), Color("#2a2350"))
			Ink.draw(self, Look.BODY, Kit.fs(11), str(level), cc, Look.MUT)


## A choice in the ladder; choices waiting glow one level after another, like a wave down the page.
class OptCard:
	extends PanelContainer
	var state := ""
	var wave := 0
	var id := ""
	func _process(_dt: float) -> void:
		if state == "avail": queue_redraw()
	func _draw() -> void:
		if state != "avail": return
		var n: int = maxi(2, Rules.pending(id))
		var period := .45 * n
		var t := fmod(Time.get_ticks_msec() / 1000.0 - wave * .45, period) / period
		var k := maxf(0, 1 - absf(t - .5 / n) * 2 * n)
		if k <= 0: return
		for i in 4: Look.rrect_line(self, Rect2(Vector2.ZERO, size).grow(Kit.px(1.5) * (i + 1)), Kit.px(6) + i, Color(Look.GOLD, .3 * k * (1 - i / 4.0)), 2)


## A node of the character tree, with the joint to the node above it.
class TreeNode:
	extends PanelContainer
	var linked := false
	var prev_have := false
	func _draw() -> void:
		if not linked: return
		var x := size.x / 2
		draw_line(Vector2(x, -Kit.px(15)), Vector2(x, 0), Look.ARC if prev_have else Color("#3a3360"), Kit.px(3))


## The mage in the mirror, turning slowly from side to side.
class MirrorMage:
	extends Control
	var _tex: Texture2D
	var _t := 0.0
	func _ready() -> void:
		_tex = load("res://assets/people/%s.png" % Book.Ribbon._sprite())
		mouse_filter = MOUSE_FILTER_IGNORE
		texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _process(dt: float) -> void:
		_t += dt
		queue_redraw()
	func _draw() -> void:
		var a := sin(_t / 9.0 * TAU) * deg_to_rad(40) - deg_to_rad(20)
		draw_set_transform(size / 2, a, Vector2.ONE)
		# a left-handed mage is the sprite mirrored about the body's centre (x 71 of 140)
		var side := Player.hand_side()
		var k := size.x / 140.0
		draw_set_transform(size / 2, a, Vector2(side, 1))
		draw_texture_rect(_tex, Rect2(Vector2(-71, -72) * k, size), false)
		# your grimoire over your hand, as in the world
		draw_set_transform(size / 2, a, Vector2.ONE * k)
		var race: String = Save.d.get("race", "human")
		var el = Save.d.slots[0].el
		var col := Color(MagicData.ELEMENTS[el].c) if el != null else Color.WHITE
		var lit := maxf(0, sin(_t * 1.3))
		HeldBook.on_hands(self, Player.palm(race, "book1", "book"), Player.palm(race, "book1", "cast"), Player.SIZE.get(race, 1.0), side, 1.0,
				"orb", col, lit, HeldBook.growth(), HeldBook.ribbons(), -1.0, 0.0, lit, sin(_t * 2.2) * 1.2)
		draw_set_transform(Vector2.ZERO)

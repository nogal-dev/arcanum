extends RefCounted
## The menus and the grimoire in the Godot version: every screen and every page, from test saves, with screenshots
## to set beside the browser's (test/ref/), and the things you do there: rolling a name, picking a race, starting a
## new game, rebinding a key, turning tabs, changing a spell, taking a tree node, pinning a quest, changing the robe.
## Run one part alone: node tools/godot/test.mjs book <part>

const PARTS := ["menus", "newgame", "cover", "spells", "self", "journal", "keys", "make", "rename", "first", "close"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _book() -> Book: return main.book


## The title, the slots and the options, from a game with one save.
func _menus() -> void:
	await t.from_save("mid")
	Save.save()
	main.to_title()
	await t.step(30)
	t.check(main.menus.visible and main.menus.view == "title", "the title is up")
	await t.shot("v053-title.png")
	main.menus._to_slots("load")
	await t.step(5)
	await t.shot("v053-slots.png")
	main.menus.show_view("options")
	await t.step(5)
	await t.shot("v053-options.png")
	main.menus.show_view("title")
	await t.step(2)
	# health and mana as bars, chosen in the options
	await t.from_save("mid")
	Save.settings.health = "bars"
	await t.step(5)
	await t.shot("v053-bars.png")
	Save.settings.health = "sphere"


## A new game: the new-mage page, a race, a rolled name, an element, and into Hollowmere.
func _newgame() -> void:
	main.to_title()
	main.menus._new_in(2)
	await t.step(5)
	t.check(main.menus.view == "start", "the new-mage page")
	var before: String = Save.d.name
	for b in main.menus.new_mage._side.find_children("*", "Button", true, false):
		if b.get_meta("key", "") == "race:dwarf": b.pressed.emit()
	await t.step(3)
	t.check(Save.d.race == "dwarf" and Save.d.name != before, "picking a race rolls a name of that race: %s" % Save.d.name)
	await t.shot("v053-newgame.png")
	main.menus._begin("water")
	await t.step(10)
	t.check(Run.mode == "play" and Save.d.first == "water" and Save.d.slots[0].el == "water" and Rules.unlocked("water"), "a water mage begins in Hollowmere")
	t.check(Save.slot_meta(2) != null, "and the game is saved in slot 2")


## Esc: the cover, growing out of the mage; resume closes it.
func _cover() -> void:
	await t.from_save("mid")
	await t.tap("book")
	await t.step(30)
	t.check(_book().mode == "cover" and Run.mode == "menu" and Run.quiet, "Esc shows the closed book and the world waits")
	await t.shot("v053-cover.png")
	_book().close()
	await t.step(30)
	t.check(not _book().visible and Run.mode == "play" and not Run.quiet, "it shrinks back into the mage and the game goes on")


func _open(sec: String, tab: String) -> void:
	_book().open_section(sec, tab)
	await t.step(25)


func _spells() -> void:
	await t.from_save("mid")
	await _open("spells", "make")
	await t.shot("v053-spells-make.png")
	# an earth nova for the fourth key, made from its own button
	_click("change:3")
	await t.step(2)
	_click("new")
	await t.step(2)
	_click("pick:el:earth")
	await t.step(2)
	_click("pick:form:nova")
	await t.step(2)
	_click("make")
	main.birth.t = SpellBirth.end_at()
	await t.step(2)
	main.birth.close()
	await t.step(2)
	t.check(Save.d.slots[3].el == "earth" and Save.d.slots[3].form == "nova", "slot 4 made an earth nova from the book")
	await _open("spells", "el")
	await t.shot("v053-spells-el.png")
	_click("opt:fire:1:1")
	await t.step(2)
	t.check(Save.d.picks.get("fire:1") == 1, "a choice in the fire ladder is taken")
	await _open("spells", "fo")
	await t.shot("v053-spells-fo.png")
	await _open("spells", "in")
	await t.shot("v053-spells-in.png")


func _self() -> void:
	await t.from_save("mid")
	await _open("self", "profile")
	await t.shot("v053-self-profile.png")
	await _open("self", "tree")
	var free := Rules.points_free()
	_click("node:regen")
	await t.step(2)
	t.check(Save.d.nodes.has("regen") and Rules.points_free() == free - 1, "a node of the tree taken")
	await t.shot("v053-self-tree.png")
	await _open("self", "mirror")
	_click("robe:teal")
	await t.step(2)
	t.check(Save.d.robe == "teal", "the robe changed in the mirror")
	await t.shot("v053-self-mirror.png")


func _journal() -> void:
	await t.from_save("mid")
	await _open("journal", "quests")
	await t.shot("v053-journal-quests.png")
	t.check(Save.d.pinned.has("q3"), "quest 3 pinned")
	for b in _book().find_children("*", "Button", true, false):
		if b.text == tr("Unpin from the screen"): b.pressed.emit()
	await t.step(2)
	t.check(not Save.d.pinned.has("q3"), "and unpinned from its page")
	for tab in ["deeds", "notes", "combos", "seals", "know"]:
		await _open("journal", tab)
		await t.shot("v053-journal-%s.png" % tab)


## Keys in the book: T, C, J switch section or close it; Q and E turn the tabs.
func _keys() -> void:
	await t.from_save("mid")
	for k in [["book_spells", "spells"], ["book_self", "self"], ["book_journal", "journal"]]:
		await t.tap(k[0])
		await t.step(20)
		t.check(_book().mode == "open" and _book().sec == k[1], "%s opens %s" % [k[0], k[1]])
	var tab0: String = _book().tab
	await t.tap("tab_next")
	await t.step(2)
	t.check(_book().tab != tab0, "E turns to the next tab (%s → %s)" % [tab0, _book().tab])
	await t.tap("tab_prev")
	await t.step(2)
	t.check(_book().tab == tab0, "Q turns back")
	await t.tap("book_journal")
	await t.step(30)
	t.check(not _book().visible and Run.mode == "play", "J again closes the book")
	# the real key: the buttons of a page would take it for themselves
	await _key(KEY_TAB)
	await t.step(20)
	t.check(_book().visible and _book().mode == "open" and _book().sec == "journal", "Tab opens the book where you left it")
	await _key(KEY_TAB)
	await t.step(30)
	t.check(not _book().visible and Run.mode == "play", "and shuts it")
	await _key(KEY_ESCAPE)
	await t.step(20)
	await _key(KEY_TAB)
	await t.step(20)
	t.check(_book().mode == "open", "from the cover, it opens it")
	await _open("spells", "make")
	await _pad(JOY_BUTTON_B)
	await t.step(30)
	t.check(not _book().visible and Run.mode == "play", "and so does B")


## Making a spell: it waits on the page, the two runes meet, and it is in the slot with its name.
func _make() -> void:
	await t.from_save("mid")
	Save.d.seen = MagicData.ELS.filter(func(e): return Magic.def(e).kind == "derived")
	for e in MagicData.ELS: Save.d.xp[e] = maxf(Save.d.xp[e], Rules.xp_for_level(e, 6))
	Rules.invalidate()
	await _open("spells", "make")
	await t.step(5)
	await t.shot("v105-info.png")
	t.check(not _has("pick:el:frost"), "a spell you carry is only told about")
	_click("create")
	await t.step(3)
	t.check(_has("pick:el:frost") and not _has("make"), "making one: first an element and a form")
	_click("pick:el:frost")
	await t.step(2)
	_click("pick:form:orb")
	await t.step(2)
	await t.shot("v105-create.png")
	_click("make")
	for s in [["come", .55], ["hang", 1.2], ["meet", 1.9], ["flash", 2.2], ["pop", 2.4]]:
		await _until(func(): return main.birth.t >= s[1])
		await t.shot("v105-%s.png" % s[0])
	await _until(func(): return main.birth.ready_now())
	await t.step(30)
	await t.shot("v105-learned.png")
	t.check(main.birth._name.text == Spellbook.T("Ice Shard"), "you have learned the Ice Shard")
	t.check(main.get_viewport().gui_get_focus_owner() == main.birth._btns[1], "and Continue has the focus")
	await t.tap("ui_accept")
	await t.step(3)
	t.check(not main.birth.visible and _book().page == "put" and not Save.d.slots.any(func(s): return s.el == "frost"), "your four keys are full: which one gives way")
	await t.shot("v105-put.png")
	_click("put:3")
	await t.step(2)
	t.check(Save.d.slots[3].el == "frost" and Save.d.slots[3].form == "orb" and _book().page == "info" and _book().slot_sel == 3, "it goes where you say, and its page is open")
	await t.shot("v105-page.png")
	# changing one: the ones you have made, and one on another key changes places
	_click("change:3")
	await t.step(3)
	t.check(_focus() == "made:frost:orb", "changing it starts at the one you carry (%s)" % _focus())
	await t.shot("v105-swap.png")
	for q in ["fire:lance", "wind:orb", "sand:lance", "water:nova", "steam:orb", "steel:lance", "plant:orb"]: Save.d.spells[q] = {"name": ""}
	_book().refresh()
	await t.step(3)
	await t.shot("v105-swap-many.png")
	_click("only:lance")
	await t.step(3)
	t.check(_has("made:fire:lance") and not _has("made:wind:orb"), "straight to the lances")
	_click("only:")
	await t.step(3)
	_click("made:fire:orb")
	await t.step(2)
	t.check(Save.d.slots[3].el == "fire" and Save.d.slots[0].el == "fire", "the same one can be on two keys")
	Save.d.slots[0].el = "frost"
	# a pair already made isn't made again
	_click("create")
	await t.step(2)
	_click("pick:el:frost")
	await t.step(2)
	_click("pick:form:orb")
	await t.step(2)
	t.check(_has("make") and not main.birth.visible, "it isn't made twice, only carried")
	await t.shot("v109-already.png")
	_click("pick:el:lightning")
	await t.step(2)
	Save.d.slots[2] = {"el": null, "form": null, "inf": null, "carry": []}
	_click("make")
	await t.step(1)
	main.birth.t = .1
	var ev := InputEventKey.new()
	ev.keycode = KEY_ENTER
	ev.physical_keycode = KEY_ENTER
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await _frames(4)
	t.check(main.birth.ready_now() and main.birth.visible, "any button skips to the end, and only that")
	main.birth.close()
	await t.step(2)
	t.check(Save.d.slots[2].el == "lightning" and _book().slot_sel == 2, "with a key free it goes there by itself")
	# with a controller: from a card to its button, down, and B back
	_book().show_page("info", "slot:0")
	await t.step(3)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	t.check(_focus() == "change:0", "right of a card is its button (%s)" % _focus())
	await _pad(JOY_BUTTON_DPAD_DOWN)
	t.check(_focus() == "change:1", "and down, the next one's (%s)" % _focus())
	for i in 3: await _pad(JOY_BUTTON_DPAD_DOWN)
	t.check(_focus() == "create", "and under them all, making one (%s)" % _focus())
	await _pad(JOY_BUTTON_A)
	t.check(_book().page == "make" and _focus() == "pick:el:fire", "A opens it on the first element (%s)" % _focus())
	await _pad(JOY_BUTTON_B)
	t.check(_book().visible and _book().page == "info", "B goes back to the spells")
	await _pad(JOY_BUTTON_B)
	await t.step(30)
	t.check(not _book().visible, "and B again closes the book")
	t.use_device(Controls.Device.KEYBOARD)


func _has(key: String) -> bool: return _book().find_children("*", "Button", true, false).any(func(b): return b.get_meta("key", "") == key)
func _focus() -> String:
	var f: Control = main.get_viewport().gui_get_focus_owner()
	return f.get_meta("key", "?") if f else ""


## Names of yours: in the book, in your notes on creatures, with the keys on the screen, and back to the first one.
func _rename() -> void:
	await t.from_save("mid")
	Save.d.slots[2] = {"el": "earth", "form": "orb", "inf": null, "carry": []}
	await _open("spells", "make")
	_book().slot_sel = 2
	_book().refresh()
	await t.step(2)
	t.check(Spellbook.title("earth", "orb") == Spellbook.T("Hurled Rock"), "an earth orb is a Hurled Rock")
	_click("rename")
	await t.step(3)
	t.check(NamePad.me.visible and NamePad.me.line.has_focus(), "with a keyboard you write it")
	NamePad.me.line.text = "  Rompe[b]crismas "
	await t.shot("v105-rename.png")
	NamePad.me._end(NamePad.me.line.text)
	await t.step(3)
	t.check(Spellbook.title("earth", "orb") == "Rompe[b]crismas", "it has your name")
	await t.shot("v105-renamed.png")
	Save.save()
	Save.load_slot(Save.slot)
	t.check(Spellbook.title("earth", "orb") == "Rompe[b]crismas", "which is kept with the game")
	t.check(Spellbook.noted("earth", "orb") == "Rompe[b]crismas" and Spellbook.noted("steel", "orb") == Spellbook.plain("steel", "orb"), "your notes use it; what you never made goes by what it is made of")
	# with a controller
	t.use_device(Controls.Device.PAD)
	_click("rename")
	await t.step(4)
	var P := NamePad.me
	t.check(P._letters.size() == 50 and P._letters.has(main.get_viewport().gui_get_focus_owner()), "with a controller there are keys")
	for ch in ["r", "o", "c", "a"]:
		for b in P._letters:
			if b.get_meta("ch") == ch: b.pressed.emit()
	P._type(" ")
	P._type("ñ")
	await t.shot("v105-pad.png")
	t.check(P.line.text.to_lower() == "roca ñ", "which write over the old name (%s)" % P.line.text)
	P._del()
	P._del()
	t.check(P.line.text.to_lower() == "roca", "and delete")
	# every key can be reached
	var seen := {}
	var todo: Array = [P._keys[1][0]]
	while not todo.is_empty():
		var b: Control = todo.pop_back()
		if seen.has(b): continue
		seen[b] = true
		for side in 4: todo.append(b.get_node(b.get_focus_neighbor(side)))
	t.check(seen.size() == 50 + 3 + 3, "the stick reaches them all and nothing else (%d)" % seen.size())
	await t.tap("ui_cancel")
	await t.step(2)
	t.check(not P.visible and _book().visible and Spellbook.title("earth", "orb") == "Rompe[b]crismas", "B leaves it as it was, and the book stays open")
	_click("rename")
	await t.step(3)
	P._keys[-1][0].pressed.emit()
	P._keys[-1][2].pressed.emit()
	await t.step(2)
	t.check(Spellbook.yours("earth", "orb") == "" and Spellbook.title("earth", "orb") == Spellbook.T("Hurled Rock"), "and its first name comes back")
	t.use_device(Controls.Device.KEYBOARD)
	# in the bestiary: an imp's fire orbs
	Spellbook.rename("fire", "orb", "Chispón")
	Save.d.been = ["cinder"]
	Save.d.beasts = {}
	Bestiary.met("imp")
	for i in 10: Bestiary.faced("imp", "fire", "orb", 3)
	Bestiary.rec("imp").n = 12
	_book().open_section("journal", "beasts")
	_book().gsel = "imp"
	_book().refresh()
	await t.step(25)
	t.check(_book().find_children("*", "RichTextLabel", true, false).any(func(r): return r.text.contains("Chispón")), "the imp's fire orb goes by your name for it")
	await t.shot("v105-beast.png")


## Your very first spell, when you choose your element.
func _first() -> void:
	main.to_title()
	await t.step(2)
	main.menus._new_in(3)
	main.menus.new_mage.el = "water"
	main.menus.new_mage.go("name")
	await t.step(5)
	# your own name, with a controller
	t.use_device(Controls.Device.PAD)
	var le: LineEdit = main.menus.new_mage._side.find_children("*", "LineEdit", true, false)[0]
	le.grab_focus()
	await _pad(JOY_BUTTON_A)
	t.check(NamePad.me.visible and NamePad.me._first == "", "A on your name brings up the keys")
	await t.shot("v105-pad-you.png")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_START)
	t.check(Save.d.name.to_lower() == "qw" and le.text == Save.d.name, "and you are called what you write (%s)" % Save.d.name)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_B)
	t.check(not NamePad.me.visible and main.menus.new_mage.step == "name" and le.has_focus(), "B leaves the keys and nothing else")
	t.use_device(Controls.Device.KEYBOARD)
	main.menus.new_mage.next()
	await t.step(20)
	t.check(not main.birth.visible and Run.mode == "play" and Save.d.slots[0].el == "water" and Spellbook.made("water", "orb"), "the game begins with your first spell already yours")
	await t.shot("v109-first.png")
	# four of the same, from the first minute
	await _open("spells", "make")
	await t.shot("v109-spells.png")
	for i in [1, 2, 3]:
		_click("change:%d" % i)
		await t.step(2)
		if i == 1: await t.shot("v109-choose.png")
		_click("made:water:orb")
		await t.step(2)
	t.check(Save.d.slots.all(func(s): return s.el == "water" and s.form == "orb"), "the same spell on your four keys")
	await t.shot("v109-four.png")


## Drawn frames (t.step counts physics steps, and several can go by in one of these).
func _frames(n: int) -> void:
	for i in n: await main.get_tree().process_frame


func _key(k: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await _frames(3)


func _pad(b: JoyButton) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = down
		Input.parse_input_event(e)
		await _frames(3)


## A few seconds at most.
func _until(ok: Callable) -> void:
	for i in 300:
		if ok.call(): return
		await t.step(1)
	t.check(false, "it never came")


func _click(key: String) -> void:
	for c in _book().find_children("*", "Control", true, false):
		if c.get_meta("key", "") == key and c is Button:
			c.pressed.emit()
			return
	t.check(false, "found %s on the page" % key)


## The clasp: caught on the cover and loose with the book open, in light pages, dark ones and another leather.
func _clasp_of() -> BookClose: return _book().find_children("*", "BookClose", true, false)[0]


func _close() -> void:
	await t.from_save("mid")
	_book().sec = "self"
	_book().open_cover()
	await t.step(40)
	t.check(_clasp_of().shut, "closed, the clasp is caught on the cover")
	await t.shot("close-cover.png")
	_clasp_of().pressed.emit()
	await t.step(5)
	t.check(_book().mode == "open" and _book().sec == "self", "undoing it opens the book where you left it")
	for s in ["journal", "spells"]:
		_book().open_section(s)
		await t.step(5)
		await t.shot("close-%s.png" % s)
	_clasp_of()._hover = true
	_clasp_of().queue_redraw()
	await t.step(2)
	await t.shot("close-hover.png")
	Save.d.robe = "purple"
	_book().open_section("journal")
	await t.step(5)
	await t.shot("close-purple.png")
	_book().open_cover()
	await t.step(5)
	await t.shot("close-purple-cover.png")
	_book().open_section("journal")
	_clasp_of().pressed.emit()
	await t.step(60)
	t.check(_book().mode == "" and Run.mode == "play", "and the clasp closes it")

extends RefCounted
## The menus and the grimoire in the Godot version: every screen and every page, from test saves, with screenshots
## to set beside the browser's (test/ref/), and the things you do there: rolling a name, picking a race, starting a
## new game, rebinding a key, turning tabs, changing a spell, taking a tree node, pinning a quest, changing the robe.
## Run one part alone: node tools/godot/test.mjs book <part>

const PARTS := ["menus", "newgame", "cover", "spells", "self", "journal", "keys"]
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
	main.menus._race_card("dwarf").pressed.emit()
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
	# change slot 4 to an earth nova from its page
	_book().slot_sel = 3
	_book().refresh()
	await t.step(2)
	_click("pick:el:earth")
	await t.step(2)
	_click("pick:form:nova")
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


func _click(key: String) -> void:
	for c in _book().find_children("*", "Control", true, false):
		if c.get_meta("key", "") == key and c is Button:
			c.pressed.emit()
			return
	t.check(false, "found %s on the page" % key)

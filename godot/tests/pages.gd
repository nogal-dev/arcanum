extends RefCounted
## Every page of the menus and the grimoire in both languages, as pictures for the review room (Sala de revisión):
## there the owner checks that each text fits and reads well where it is shown, not only as a line in a list.
## A page that scrolls is shot again at the bottom. Pictures go to test/pages/<lang>-<page>.png.
## Run: node tools/godot/test.mjs pages [es|en] [save name, default late]

const SAVE := "late"
var t
var main
var lang := ""


func run(runner) -> void:
	t = runner
	main = t.main
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../test/pages"))
	var args := Array(OS.get_cmdline_user_args())
	var save: String = (args.filter(func(a): return FileAccess.file_exists("res://tests/saves/%s.json" % a)) + [SAVE])[0]
	var langs := args.filter(func(a): return a in ["es", "en"])
	for l in (langs if not langs.is_empty() else ["es", "en"]):
		lang = l
		TranslationServer.set_locale(l)
		await _menus(save)
		await _book(save)
	TranslationServer.set_locale("en")


func _shot(name: String) -> void:
	await t.shot("pages/%s-%s.png" % [lang, name])
	# the same page scrolled to its end, if it does not fit
	var moved := false
	for s in main.find_children("*", "ScrollContainer", true, false):
		if s.is_visible_in_tree() and s.get_v_scroll_bar().max_value - s.get_v_scroll_bar().page > 8:
			s.scroll_vertical = int(s.get_v_scroll_bar().max_value)
			moved = true
	if moved:
		await t.step(3)
		await t.shot("pages/%s-%s-end.png" % [lang, name])


func _menus(save: String) -> void:
	await t.from_save(save)
	Save.save()
	main.to_title()
	await t.step(30)
	await _shot("00-title")
	main.menus._to_slots("load")
	await t.step(5)
	await _shot("01-slots")
	main.menus.show_view("options")
	await t.step(5)
	await _shot("02-options")
	main.menus.show_view("title")
	await t.step(2)
	main.menus._new_in(2)
	await t.step(5)
	await _shot("03-newgame")


func _book(save: String) -> void:
	await t.from_save(save)
	await t.tap("book")
	await t.step(30)
	await _shot("10-cover")
	var n := 11
	for s in Book.SEC_ORDER:
		for tab in Book.SECS[s].tabs:
			main.book.open_section(s, tab[0])
			await t.step(25)
			await _shot("%d-%s-%s" % [n, s, tab[0]])
			n += 1
	main.book.close()
	await t.step(30)
	t.check(true, "pages shot in %s" % lang)

extends RefCounted
## The game closes well and loses nothing.
## closing [zone ...]: goes there and closes; test.mjs says so if the engine crashes on its way out (the workshops if none is given).
## closing window: the window is closed with a talk and with the book open, and at the title.

func run(t) -> void:
	var args := Array(OS.get_cmdline_user_args()).slice(2)
	t.check(Save.folder.begins_with("user://tests/"), "a test keeps its saves in a folder of its own (%s)" % Save.folder)
	if args.has("window"):
		await _window(t)
		return
	for z in args if not args.is_empty() else ["workshops"]:
		await t.new_game(z, Vector2.ZERO if WorldData.ZONES[z].has("spawn") else Vector2(700, 860))
		await t.step(10)
		t.check(Save.d.zone == z, "at %s" % z)


func _window(t) -> void:
	await t.new_game("hub")
	for how in ["talk", "book"]:
		if how == "talk": t.main.dialog.open("maren")
		else: t.main.book.open_cover()
		await t.step(5)
		t.check(Run.mode == "menu", "the %s is open" % how)
		Save.d.kills += 7
		t.main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		t.check(int(Save._read(3).kills) == Save.d.kills, "closing the window with the %s open saves" % how)
		if how == "talk": t.main.dialog.close()
		await t.step(5)
	t.main.to_title()
	Save.d.kills += 7
	t.main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	t.check(int(Save._read(3).kills) != Save.d.kills, "at the title there is nothing to save")

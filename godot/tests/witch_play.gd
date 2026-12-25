extends "res://tests/reeds_play.gd"
## "The one who freezes it" played whole (v0.126) with the keys, from Sanna to what is left: beating her without asking anything;
## finding out first and waiting while she turns her back, and what you tell; and with Wystan. node tools/godot/test.mjs witch_play <kill | truth | lie | wystan> [es]

const ROADS := ["kill", "truth", "lie", "wystan"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in ROADS)
	for part in ROADS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			await _road(part)


func _to_spot(p: Vector2, near := 34.0, most := 90.0) -> bool:
	return await _walk(p, func():
		_well()
		return t.player().position.distance_to(p) < near, most)
func _ask() -> void:
	await t.from_save("late", "marsh", Vector2(93.4, 67.6) * 48, {})
	Witch.rehearse(t.main.world, "door")
	shielded = true
	await t.step(20)
	await _talk("sanna", [WitchWords.Q_SURE, WitchWords.Q_WILL, WitchWords.BYE])
	t.check(Witch.state() == "asked" and Save.d.quests.witch.state == "active", "it is asked")


## Round to the ring by the old paved road, however the tide is.
func _to_ring() -> void:
	Tide.set_high(false)
	await t.step(30)
	if Run.P.position.distance_to(Sinking.point(38 * 48)) > 700: Run.P.position = Sinking.point(38 * 48)
	await t.step(10)
	for s in range(44, 124, 6): await _to_spot(Sinking.point(minf(s, 119) * 48), 50, 12)
	t.check(Run.P.position.distance_to(Vector2(150, 112) * 48) < 150, "along the causeway to the old road (%s)" % (Run.P.position / 48))
	await _walk(Witch.sq([163.0, 119.0]), func():
		_well()
		return Witch.mode() in ["fight", "calm"] and Run.P.position.distance_to(Witch.w.e.position) < 420, 20)


func _to_house() -> void:
	# (up the hill by its gentle side is a long walk: from its foot)
	Run.P.position = Vector2(84, 178) * 48
	await t.step(10)
	t.check(await _to_spot(Settle.spot("marsh", "witch", 3.0, 7.0), 60), "you get to her door")
	var door = Settle.doors.filter(func(d): return d.home == "witch")[0]
	await _straight(door.step(), func(): return Run.talk_to.begins_with("door"))
	await t.tap("interact")
	await t.step(30)
	for q in [[3.0, 5.6], [3.0, 3.9]]: await _straight(Witch.at_home(q), func(): return Run.P.position.distance_to(Witch.at_home(q)) < 14)
	t.check(Witch.in_house(Run.P.position), "and in")


func _straight(p: Vector2, stop: Callable) -> bool:
	for i in 60:
		if stop.call(): break
		_well()
		t.main.world.test_input = {"move": Run.P.position.direction_to(p)}
		await t.step(4)
	t.main.world.test_input = {}
	await t.step(2)
	return stop.call()


func _look(what: String) -> void:
	if what == "shelf": for q in [[4.2, 3.5], [4.0, 1.5]]: await _straight(Witch.at_home(q), func(): return Run.P.position.distance_to(Witch.at_home(q)) < 16)
	var at: Vector2 = Witch.at_home({"plan": WitchData.TABLE, "shelf": WitchData.SHELF}[what])
	t.check(await _straight(at, func(): return Run.talk_to == "witch:" + what), "to the %s" % what)
	await t.tap("interact")
	await t.step(30)
	t.check(t.main.front.visible, "seen from close")
	for i in 2:
		await t.tap("interact")
		await t.step(20)
	await t.tap("ui_cancel")
	await t.step(20)
	t.check(not t.main.front.visible, "and back")


## Waiting out her three turns, moving, as somebody would who doesn't hit her.
func _wait() -> void:
	var c := Witch.sq(WitchData.RING)
	for i in 1200:
		if Witch.mode() == "after": break
		_well()
		var out: Vector2 = Run.P.position - c
		t.main.world.test_input = {"move": (out.orthogonal() - out * (0.6 if out.length() > 260 else 0.0)).normalized()}
		await t.step(6)
	t.main.world.test_input = {}
	t.check(Witch.mode() == "after", "she stops")


func _road(how: String) -> void:
	await _ask()
	if how == "kill":
		await _to_ring()
		t.check(Witch.mode() == "fight" and not Witch.w.trial, "and she won't let you by")
		for i in 900:
			if Witch.mode() == "dying": break
			_well()
			Run.P.mana = Run.P.max_mana
			var e: Enemy = Witch.w.e
			if e == null: break
			var d := Run.P.position.distance_to(e.position)
			t.main.world.test_input = {"move": Run.P.position.direction_to(e.position) if d > 260 else Vector2.ZERO, "aim": e.position, "slots": [i % 2 == 0, i % 8 == 1, false, false]}
			await t.step(4)
		t.main.world.test_input = {}
		t.check(Witch.mode() == "dying", "with your spells, she falls")
		await _until(func(): return Witch.mode() == "", 1300)
		t.check(Artifacts.has("frostheart"), "you have the heart")
	else:
		await _to_house()
		await _look("plan")
		t.check(Witch._d().knew, "you know")
		await _look("shelf")
		t.check(Witch._d().pipe, "with the pipe")
		if how == "wystan":
			Run.P.position = Vector2(93.4, 67.6) * 48
			await t.step(10)
			await _talk("wystan", [WitchWords.Q_PIPE, WitchWords.Q_HERS, WitchWords.Q_ROW])
			t.check(await _until(func(): return t.main.front.visible, 300), "under the boards")
			await t.step(20)
			await t.tap("interact")
			await t.step(10)
			await t.tap("ui_cancel")
			await _answer([WitchWords.Q_EDGE, WitchWords.BYE])
			await t.step(10)
			t.check(Witch._d().wystan == "edge", "he waits at the edge")
		await _to_ring()
		t.check(await _walk(Witch.w.e.position, func(): return Run.talk_to == "witch:talk", 20), "she lets you come")
		await t.tap("interact")
		await _answer([WitchWords.Q_KNOW, WitchWords.Q_READY])
		await t.step(10)
		t.check(Witch.mode() == "fight" and Witch.w.trial, "and tries you")
		await _wait()
		t.check(await _until(func(): return t.main.dialog.visible, 300), "she talks")
		await _on()
		t.check(Artifacts.has("rope") and Witch.named(), "her name and her rope")
	Run.P.position = Vector2(93.4, 67.6) * 48
	Run.P.iframes = 5
	await t.step(20)
	if how == "wystan": await _talk_on("sanna")
	else: await _talk("sanna", [{"kill": WitchWords.Q_DONE, "truth": WitchWords.Q_TRUTH, "lie": WitchWords.Q_LIE}[how]] + ([WitchWords.Q_DINNER] if how == "kill" else []))
	if how == "kill": t.check(await _until(func(): return Witch._d().sunk, 1500), "and the road goes")
	await _until(func(): return t.main.dialog.visible, 200)
	await _on()
	t.check(Witch.state() == "done" and Witch._d().told == {"kill": "dead"}.get(how, how), "it is over: %s (%s)" % [Witch._d().told, Witch.state()])
	t.check(Save.d.quests.witch.state == "done", "and written")


func _talk_on(id: String) -> void:
	t.check(await _walk(Run.people[id].at, func(): return Run.talk_to == id, 60), "you get to %s" % id)
	await t.tap("interact")
	await t.step(20)
## Whatever is said, the first answer each time, until there is no more.
func _on() -> void:
	for i in 14:
		if not t.main.dialog.visible: break
		var d = t.main.dialog
		_log("%s: %s" % [d._plate_name.text, d._text.text])
		var was: String = d._text.text
		for k in 5:
			for down in [true, false]:
				_number(0, down)
				await t.step(1)
			await t.step(8)
			if not d.visible or d._text.text != was: break
		await t.step(20)

extends "res://tests/beacon_play.gd"
## "The sled" played whole (v0.148) with the keys: she is asked in La Calma, both races won leaning (nobody jumps), the basket up between them,
## the sulk, and what she gives you. node tools/godot/test.mjs sled_play [es]


func _down() -> void:
	var r: Dictionary = Sled.w.ride
	for i in 45 * 60:
		if not Sled.riding(): break
		t.main.world.test_input = {"move": Vector2(clampf((Sled.line(r.y, r.off) - r.off) * 2.5, -1, 1) if r.count <= 0 else 0.0, 0)}
		await t.step(1)
	t.main.world.test_input = {}
	await t.step(10)


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	await t.from_save("mid", "crag", Vector2(53, 152) * 48.0, {})
	Sled.rehearse(t.main.world, "wren")
	await t.step(25)
	for e in Run.E: e.queue_free()
	Run.E.clear()
	await _talk("wren", [SledWords.Q_SLED, SledWords.Q_ASK, KiteWords.BYE])
	t.check(Sled.state() == "asked" and Run.mode == "play", "asked")
	t.main.world.enter_zone("crag", Sled.sq([99.4, 42.6]))
	await t.step(25)
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	await _talk("wren", [SledWords.Q_READY])
	t.check(Sled.riding(), "ready")
	await _down()
	t.check(Sled.state() == "first" and Sled.w.below, "down, and first")
	await _talk("wren", [SledWords.Q_UP])
	await t.step(170)
	t.check(Heights.level(Run.zone, Run.P.position) == 7, "up again")
	await _talk("wren", [SledWords.Q_READY])
	await _down()
	t.check(Sled.state() == "sulk", "the one that counts")
	Save.d.played += SledData.SULKS + 5
	if int(Save.d.played / KarmaData.DAY) % 2 == 1: Save.d.played += KarmaData.DAY
	t.main.world.enter_zone("crag", Sled.sq([60.6, 72.6]))
	await t.step(25)
	Run.fight = 0
	await _talk("wren", [SledWords.Q_THANKS])
	t.check(Sled.state() == "done" and Save.d.quests.sled.state == "done", "and she gives it to you")
	Save.save()
	print("done")

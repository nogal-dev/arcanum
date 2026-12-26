extends "res://tests/beacon_play.gd"
## "The kite" played whole (v0.144) with the keys: the shout, the string caught when it really blows, the post, the three pulls holding still
## in the gusts, the creatures halfway (beaten at a stroke: the fight isn't what it is about), and over the bridge up to La Calma.
## node tools/godot/test.mjs kite_play [es]


func _still() -> void: t.main.world.test_input = {}


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	await t.from_save("mid", "crag", Vector2(53, 152) * 48.0, {"troubles": {"fogroad": {"state": "done", "at": 0, "el": "wind", "fit": "good"}}})
	await t.step(5)
	for e in Run.E: e.queue_free()
	Run.E.clear()
	await _walk(Kite.sq(KiteData.POST) + Vector2(0, 70), func(): return Run.talk_to == "kite:answer", 20)
	_still()
	await t.tap("interact")
	t.check(Kite.state() == "asked", "you shout back")
	var from := Run.time
	while Kite.w.mode != "held" and Run.time - from < 90:
		if Kite.w.mode in ["comes", "sinks"]:
			await _walk(Kite.w.to, func(): return Run.talk_to == "kite:catch" or not Kite.w.mode in ["comes", "sinks"] or Run.P.position.distance_to(Kite.w.to) < 12, 6)
			_still()
			if Run.talk_to == "kite:catch": await t.tap("interact")
		await t.step(1)
	t.check(Kite.w.mode == "held", "the string, after %.0f s" % (Run.time - from))
	await _walk(Kite.sq(KiteData.POST), func(): return Run.talk_to == "kite:tie", 20)
	_still()
	await t.tap("interact")
	t.check(Kite.state() == "rope", "tied to the post")
	from = Run.time
	while not Kite.done() and Run.time - from < 150:
		if Kite.w.wave == 1:
			await t.step(90)
			for e in Run.E: if e.has_meta("kite") and e.hp > 0: Combat.deal(e, 9999, Color.WHITE, false)
			await t.step(30)
		if not Kite.w.pull and Kite.w.wave != 1:
			await _walk(Kite.sq(KiteData.STAND), func(): return Run.talk_to == "kite:pull", 10)
			_still()
			await t.tap("interact")
		t.main.world.test_input = {"move": Vector2.DOWN if Peaks.gust(Kite.sq(KiteData.HOVER))[0] == "" else Vector2.ZERO}
		await t.step(1)
	_still()
	t.check(Kite.done(), "the bridge is up, %.0f s later" % (Run.time - from))
	t.check(Kite.w.wave == 2, "after what came up the slope")
	await t.step(200)
	var way: PackedVector2Array = Chick.w.way
	for q in [Vector2(57.5, 147.8), Vector2(57.5, 139), Vector2(54, 134)]: await _walk(q * 48.0, func(): return Run.P.position.distance_to(q * 48.0) < 40, 20)
	_still()
	t.check(Run.P.position.y / 48.0 < 136, "over it, and on up")
	await t.step(60)
	t.check(Purse.coins() > 0, "and paid")
	_log("done")

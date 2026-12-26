extends "res://tests/beacon_play.gd"
## "The mirror" played whole (v0.143) with the keys, from Odo's cart to over the cloud: the theft, three crowns, a name, the five mirrors
## going where she goes, and the light. No creatures: they are not what it is about. node tools/godot/test.mjs chick_play [es]



func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	await t.from_save("mid", "crag", Vector2(134, 194) * 48.0, {"kite": {"state": "done"}, "troubles": {"fogroad": {"state": "done", "at": 0, "el": "wind", "fit": "good"}}})
	await t.step(5)
	_clear()
	await _walk(Vector2(116.5, 194.6) * 48.0, func(): return Chick.state() != "", 40)
	t.check(Chick.state() == "seen", "she steals a mirror as you come to Odo's")
	await _walk(ZoneMarks.where(Quests._npc("odo")), func(): return Run.talk_to == "odo", 20)
	_still()
	await t.tap("interact")
	# (first he pays for the fog; then it can be talked about)
	if t.main.dialog._text.text.is_empty() or not t.main.dialog._opts.get_children().any(func(b): return b.text.contains(tr(ChickWords.Q_HAWK))):
		await t.step(40)
		_log(t.main.dialog._text.text)
		_log(str(t.main.dialog._opts.get_children().map(func(b): return b.text)))
		_number(0, true)
		await t.step(1)
		_number(0, false)
		await _until(func(): return not t.main.dialog.visible, 200)
		if t.main.dialog.visible: await t.tap("ui_cancel")
		await t.step(20)
		await t.tap("interact")
	await _answer([ChickWords.Q_HAWK, ChickWords.BYE])
	for n in 3: await _give(n)
	await _walk(Chick.w.at, func(): return Run.talk_to == "chick:hand", 20, true)
	_still()
	t.check(Run.talk_to == "chick:hand", "she lets you near")
	await t.tap("interact")
	await t.step(10)
	NamePad.me._end("Brisa")
	await t.step(5)
	t.check(Chick.friend(), "and has a name")
	for i in 5: await _one(i)
	t.check(Chick.wanted() < 0, "all five")
	t.check(await _until(func(): return Chick.state() == "done", 2400), "and the light opens the cloud")
	for k in range(ChickData.LANE + 3, Chick.w.way.size()): await _walk(Chick.w.way[k], func(): return Run.P.position.distance_to(Chick.w.way[k]) < 40, 40)
	_still()
	t.check(Run.P.position.distance_to(Chick.w.way[-1]) < 60, "you walk up along it, out over the cloud")
	await t.step(30)
	t.check(Run.talk_to == "chick:pet" or await _walk(Chick.w.at, func(): return Run.talk_to == "chick:pet", 8), "and she is there, looking up")
	_still()
	_log("done")


func _still() -> void: t.main.world.test_input = {}
func _clear() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


func _give(n: int) -> void:
	t.check(await _until(func(): return Chick.w.mode == "perch", 1200), "she sits somewhere")
	await _walk(Chick.w.at, func(): return Run.P.position.distance_to(Chick.w.at) < 8.5 * 48.0, 30)
	await _walk(Chick.w.at, func(): return Run.talk_to == "chick:leave" and Run.P.position.distance_to(Chick.w.at) < 5.5 * 48.0, 20, true)
	_still()
	await t.tap("interact")
	await t.step(4)
	t.check(Chick.w.gift != null, "a crown on the ground (%d)" % (n + 1))
	var away: Vector2 = Run.P.position + (Run.P.position - Chick.w.at).normalized() * 220
	await _walk(away, func(): return Chick.w.mode == "takes", 8, true)
	_still()
	t.check(await _until(func(): return Chick._d().gave > n, 600), "she takes it")


## Along the way to where it is left, to the mirror, whatever is wrong with it, and turn it.
func _one(i: int) -> void:
	_clear()
	var m: Dictionary = ChickData.MIRRORS[i]
	var goal := Chick._along(Chick.w.way[m.from])
	for s in 200:
		var u := Chick._along(Run.P.position)
		if absf(goal - u) < 30: break
		var to := Chick._point(move_toward(u, goal, 150))
		await _walk(to, func(): return Run.P.position.distance_to(to) < 30, 12)
	var at := Chick.sq(m.lies) if m.has("lies") else Chick.mirror(i)
	await _walk(at, func(): return Run.talk_to.begins_with("chick:") and Run.talk_to != "chick:pet" or Run.talk_to == "grip", 40)
	_still()
	_log("mirror %d: %s" % [i, Run.talk_to])
	match m.ill:
		"branch", "misted":
			await t.tap("interact")
			t.check(await _until(func(): return Chick.well(i), 200), "it is put right (%s)" % m.ill)
		"fallen":
			await t.tap("interact")
			await t.step(4)
			t.check(Grip.carrying(), "in your arms")
			await _walk(Chick.mirror(i), func(): return Run.P.position.distance_to(Chick.mirror(i)) < ChickData.R + 60, 30)
			_still()
			await t.tap("interact")
			t.check(await _until(func(): return Chick.well(i), 60), "back on its rock")
	await t.step(6)
	t.check(Run.talk_to == "chick:turn:%d" % i, "you can turn it (%s)" % Run.talk_to)
	await t.tap("interact")
	for s in 60 * 16:
		if Chick.is_set(i) or Chick.w.hand != i: break
		var a: float = angle_difference(Chick.w.turn[i], (Chick.next(i) - Chick.mirror(i)).angle())
		t.main.world.test_input = {"move": Vector2.from_angle(Chick.w.turn[i]).orthogonal() * -signf(a) if absf(a) > .02 else Vector2.ZERO}
		await t.step(1)
	_still()
	t.check(Chick.is_set(i), "and it looks at the next")
	await t.step(40)

extends "res://tests/door_play.gd"
## "The sinking road" played whole (v0.123) with the keys, from Sanna's door to her reward: once for each light left for last, and
## each light found out the way somebody would. node tools/godot/test.mjs sinking_play <yellow | pale | blue> [es] ("sneak" and "boy" are pieces of them)

const LAST := ["yellow", "pale", "blue", "sneak", "boy"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in LAST)
	for part in LAST:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			if part == "sneak": await _sneaking()
			elif part == "boy": await _from_the_fog()
			else: await _whole(part)


func _sq(p: Vector2) -> Array: return [p.x / T, p.y / T]
func _go(at: Array, near := 40.0) -> bool:
	var to := Sinking.sq(at)
	return await _walk(to, func():
		_well()
		return t.player().position.distance_to(to) < near, 60)
## (what is being tried here is the way, not the fight)
func _well() -> void:
	Run.P.hp = Run.P.max
	Run.P.iframes = maxf(Run.P.iframes, .5)
func _talk_to(id: String, labels: Array) -> void:
	var at := func() -> Vector2: return Mates.by(id).position if Mates.by(id) != null else Run.people[id].at
	t.check(await _walk(at.call(), func():
		_well()
		return Run.talk_to == id, 60), "you get to %s" % id)
	await t.tap("interact")
	await _answer(labels)
	await t.step(10)


func _whole(last: String) -> void:
	await t.from_save("late", "marsh", Vector2(94.6, 65.6) * T, {"seals": [], "troubles": {"cartmud": {"state": "done", "at": 0.0, "el": "earth", "fit": "perfect", "look": ""}}})
	for e in Run.E.duplicate(): if e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(5)
	await _talk_to("sanna", [SinkingWords.Q_WHAT, SinkingWords.Q_ASK, SinkingWords.Q_DO, SinkingWords.Q_BYE])
	t.check(Sinking.state() == "asked", "she has asked you")
	await _talk_to("marl", [SinkingWords.Q_BYE])
	await _talk_to("tilde", [SinkingWords.Q_GO])
	t.check(Sinking.phase() == "go", "the cart sets out")
	var ok := false
	for i in 500:
		_well()
		var back := Sinking.point(maxf(0, Sinking.w.s - 150))
		t.main.world.test_input = {"move": Run.P.position.direction_to(back) if Run.P.position.distance_to(back) > 24 else Vector2.ZERO}
		await t.step(6)
		if Sinking.w.road.has("yellow"):
			ok = true
			break
	t.main.world.test_input = {}
	t.check(ok, "and gets to where the lights are (%.0f s)" % Sinking.w.road.t)
	for k in ["blue", "pale", "yellow"]:
		if k != last: await call("_light_" + k)
	t.check(Sinking.w.road.solved.size() == 2, "two of them found out")
	t.check(await _until(func():
		_well()
		return Sinking.phase() == last, 1800), "and the third has had its way")
	await t.step(120)
	await _finish(last)


func _finish(last: String) -> void:
	await call("_end_" + last)
	t.check(Sinking.state() == "tell", "it is over (%s)" % Sinking._d().salt)
	await t.step(200)
	await _home()
	await _talk_to("sanna", [SinkingWords.Q_MEN, SinkingWords.Q_DUNNO, SinkingWords.Q_TAKE])
	t.check(Sinking.state() == "done" and Save.d.quests.sinking.state == "done", "Sanna has heard it, and paid you")
	_log("%d s in all" % Run.time)


func _light_blue() -> void:
	await _go(_sq(Sinking.point(105.2 * T)), 26)
	await t.step(80)
	for q in [2, 5]: await _go(SinkingData.PLATES[q], 22)
	t.check(await _until(func():
		_well()
		return Sinking.w.road.solved.has("blue"), 700), "the blue one")
	t.check(await _until(func(): return Sinking.w.fall.has("planks"), 500), "they lay the planks")
	await _go(SinkingData.PLATES[0], 22)
	await _go(_sq(Sinking.point(100 * T)), 40)


func _light_pale() -> void:
	await _go(_sq(Sinking.point(92 * T)), 40)
	# a will-o'-wisp, as from the ring
	Hearth.conjure({"do": "wisp", "p": Run.P.position + Vector2(40, -60)})
	t.check(await _until(func():
		_well()
		return Sinking.w.road.solved.has("pale"), 2400), "the white ones")


## From the moment the fog closes with the white ones left for last, to the ship and to Sanna (the second half of "pale").
func _from_the_fog() -> void:
	await t.from_save("late", "marsh", Vector2(94.6, 65.6) * T, {"seals": []})
	Sinking.rehearse(t.main.world, "pale")
	t.check(await _until(func(): return Sinking.phase() == "pale", 1200), "Perkin has gone after them")
	await t.step(120)
	await _finish("pale")


## Only coming up behind the yellow light.
func _sneaking() -> void:
	await t.from_save("late", "marsh", Vector2(94.6, 65.6) * T, {"seals": []})
	Sinking.rehearse(t.main.world, "lights")
	t.check(await _until(func(): return Sinking.w.road.has("yellow"), 900), "three lights")
	await _light_yellow()


func _light_yellow() -> void:
	# round him by the village's side, for he looks toward the cart; and up to his back
	for k in [96, 91, 86, 82]: if Run.P.position.x > Sinking.point(k * T).x: await _go(_sq(Sinking.point(k * T)), 50)
	await _go([124.0, 88.0])
	await _go([124.6, 97.4])
	var y: Dictionary = Sinking.w.road.yellow
	_log("he is at %s, looks %d, moved %d; you at %s" % [y.p / T, rad_to_deg(y.look), y.walked, Run.P.position / T])
	await _walk(y.p + Vector2.from_angle(y.look + PI) * 46, func(): return Run.talk_to == "sinking:grab", 30, true)
	_log("he is at %s, looks %d, moved %d; you at %s, %s" % [y.p / T, rad_to_deg(y.look), y.walked, Run.P.position / T, Sinking._sees(y)])
	t.check(Run.talk_to == "sinking:grab", "you come up behind the lantern")
	await t.tap("interact")
	await t.step(20)
	t.check(Sinking.w.road.solved.has("yellow"), "the yellow one")
	var e: Enemy = Sinking.w.road.foes[0]
	await _walk(e.position, func(): return Run.talk_to == "foe", 20)
	await t.tap("interact")
	await _answer([BanditData.SPARE.label])
	await _go(_sq(Sinking.point(95 * T)), 60)


func _end_yellow() -> void:
	await _talk_to("tilde", [SinkingWords.Q_WHERE, SinkingWords.Q_HOME])


func _end_blue() -> void:
	await _talk_to("tilde", [SinkingWords.Q_HOME])


func _end_pale() -> void:
	for k in [101, 104, 107, 110]: await _go(_sq(Sinking.point(k * T)), 24)
	await _go([149.6, 106.4])
	await _go([152.9, 101.6])
	await _walk(Sinking.sq(SinkingData.DROWNING), func():
		_well()
		return Run.talk_to == "sinking:hand", 30)
	t.check(Run.talk_to == "sinking:hand", "you get to him (%.0f s left)" % Sinking.w.road.get("drown", 0))
	await t.tap("interact")
	await t.step(20)
	t.check(Sinking.w.road.get("saved", false), "and pull him out")
	await _go([149.6, 106.4])
	for k in [110, 107, 104, 101]: await _go(_sq(Sinking.point(k * T)), 24)
	await _talk_to("tilde", [SinkingWords.Q_ON])
	t.check(await _until(func(): return Sinking.phase() == "cross", 1500), "to the edge")
	await _go(_sq(Sinking.point(Sinking.w.s - 74)), 24)
	await t.step(10)
	await t.tap("interact")
	for i in 1200:
		_well()
		t.main.world.test_input = {"move": Sinking.along(Sinking.w.s)}
		await t.step(1)
		if Sinking.phase() != "cross": break
	t.main.world.test_input = {}
	t.check(await _until(func(): return Sinking.phase() == "end" and Sinking.w.road.t2 > 6, 1500), "and to the ship's boat")
	await _talk_to("tilde", [SinkingWords.Q_TELL])


func _home() -> void:
	for k in range(92, 44, -8): await _go(_sq(Sinking.point(minf(k * T, Sinking.where_on(Run.P.position)))), 60)

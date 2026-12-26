extends "res://tests/camp_play.gd"
## "The door from inside" (v0.138) from beginning to end with the keys: node tools/godot/test.mjs porter_play <kneels | broken> [es]

const WAYS_D := ["kneels", "broken"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in WAYS_D)
	for part in WAYS_D:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _door(part)
	t.main.world.test_input = {}


func _clear(but := "") -> void:
	for e in Run.E: if e.trouble == "" and e.def.id != but: e.no_death = true; e.hp = 0
	await t.step(4)
	Run.fight = 0


func _wheel(done: Callable) -> void:
	Run.P.position = Porter.sq(PorterData.WHEEL) + Vector2(66, 0)
	for i in 14:
		if done.call(): return
		await _clear()
		await t.step(4)
		if not await _until(func(): return Run.talk_to == "porter:wheel", 90): return
		Input.action_press("interact")
		Porter.use(Run.talk_to)
		await _until(func(): return done.call() or not Porter.w.work, 900)
		Input.action_release("interact")
		await t.step(6)


func _door(way: String) -> void:
	var W := PorterWords
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Porter.rehearse(t.main.world, "with")
	await t.step(20)
	Save.d.slots[0] = {"el": "water", "form": "orb"}
	shielded = true
	var hidden: bool = way == "broken"
	if hidden:
		Save.d.smoke.out = false
		Save.d.spill.drained = false
		Save.d.spill.end = "camp"
		t.main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
		await t.step(60)
	else: Run.P.position = Run.people.aldous.at + Vector2(-80, 40)
	await t.step(10)
	await _clear("warden")
	await _talk("aldous", [W.Q_FORGE, W.Q_ON, W.Q_GO if hidden else W.Q_COME])
	t.check(Porter.state() == "asked", "he has told you about the Forge")
	if t.failures: return
	if hidden:
		t.main.world.enter_zone("cinder", Porter.sq([200, 79]))
		await t.step(60)
	else:
		Run.P.position = Porter.sq([184, 74])
		await t.step(20)
		Run.P.position = Porter.sq([200, 79])
		await t.step(10)
		t.check(Run.people.aldous.at.distance_to(Porter.sq(PorterData.WAITS)) < 60, "he is up there with you")
	await _clear("warden")
	var g: Enemy = Run.E.filter(func(e): return Porter.is_it(e))[0]
	var from := Run.time
	g.hp = g.max * .4
	await _to(Porter.sq([208, 79]), 40)
	t.check(await _cast(g.position, func(): return Porter.how() != "" or g.hp <= 0 or g.yielded != "", 200), "the fight (%.0f s)" % (Run.time - from))
	if way == "kneels":
		await t.step(150)
		await t.shot("porter-hand.png")
	t.check(await _hold(func(): return Porter.how() == way, 1500), "and it ends as it should: %s" % Porter.how())
	if t.failures: return
	await _clear()
	if hidden:
		await _to(Porter.scrap() + Vector2(-60, 0), 30)
		await t.step(4)
		t.check(Run.talk_to == "porter:piece", "a piece (%s)" % Run.talk_to)
		await t.tap("interact")
		t.main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
		await t.step(60)
		Run.fight = 0
		await _talk("aldous", [W.Q_PIECE, W.Q_ON, W.Q_WHY, W.Q_ON, W.Q_GO])
	else:
		await _hold(func(): return Porter.w.kneel.is_empty(), 1500)
		await _hold(func(): return Run.people.aldous.at.distance_to(Porter.sq(PorterData.BY_IT)) < 6, 900)
		await _talk("aldous", [W.Q_WHY, W.Q_ON, W.Q_GO])
	t.check(Porter._d().told, "you know where the wheel is")
	if t.failures: return
	Save.d.seals.append("embers")
	Run.boss_down["forgemother"] = true
	t.main.world.enter_zone("forgeboss", Porter.sq([22, 36]))
	await t.step(60)
	if hidden:
		await _wheel(func(): return Porter._d().tried)
		t.check(Porter._d().tried and not Porter.cold(), "it pushes back")
		t.main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
		await t.step(60)
		Run.fight = 0
		await _talk("aldous", [W.Q_ON, W.Q_DIG])
		t.main.world.enter_zone("cinder", Porter.sq([219, 91]))
		await t.step(60)
		from = Run.time
		for i in 400:
			if Porter.drained(): break
			var foes := Run.E.filter(func(e): return e.trouble == "" and e.hp > 0 and e.aggro)
			if not foes.is_empty(): await _clear()
			if Run.P.position.distance_to(Porter.sq(PorterData.LEVER)) > 50: await _to(Porter.sq(PorterData.LEVER) + Vector2(-10, 20), 26)
			if Run.talk_to == "porter:lever":
				Input.action_press("interact")
				Porter.use(Run.talk_to)
			await t.step(20)
		Input.action_release("interact")
		t.check(Porter.drained(), "the drain, in %.0f s" % (Run.time - from))
		await t.step(400)
		t.main.world.enter_zone("forgeboss", Porter.sq([22, 36]))
		await t.step(60)
	from = Run.time
	await _wheel(func(): return Porter.cold())
	t.check(Porter.cold(), "the door is shut, in %.0f s" % (Run.time - from))
	if t.failures: return
	if hidden: t.main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
	else: t.main.world.enter_zone("cinder", Porter.sq([219, 80]))
	await t.step(70)
	await _clear()
	var had := Purse.coins()
	await _talk("aldous", [W.Q_ON, W.Q_TAKE])
	t.check(Porter.state() == "done", "and he pays you (%d)" % (Purse.coins() - had))

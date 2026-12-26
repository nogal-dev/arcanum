extends "res://tests/flow_play.gd"
## The ash gatherers' two quests (v0.134) from beginning to end with the keys, once per ending: the goats with everyone out (all), without the
## old one (some) and with nobody lifting a finger (joss); the spouts all stopped (hot) and with one left open (whistle).
## node tools/godot/test.mjs camp_play <all | some | joss | hot | whistle> [es]

const ENDS_C := ["all", "some", "joss", "hot", "whistle"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in ENDS_C)
	for part in ENDS_C:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			if part in ["hot", "whistle"]: await _spouts(part)
			else: await _goats(part)
	t.main.world.test_input = {}


func _start_at(at: Vector2) -> void:
	await t.from_save("late", "cinder", at, {"seals": []})
	for k in ["herd", "spout"]: Save.d.erase(k)
	Save.d.slots[0] = {"el": "earth", "form": "orb"}
	shielded = true
	t.main.world.enter_zone("cinder", at)
	await t.step(60)


## Wait, alive, until something happens.
func _hold(f: Callable, frames: int) -> bool:
	return await _until(func():
		_well()
		return f.call(), frames)


## Keep pressing one way until something happens.
func _press(way: Vector2, f: Callable, most := 12.0) -> bool:
	for i in int(most * 15):
		if f.call(): break
		_well()
		t.main.world.test_input = {"move": way}
		await t.step(4)
	t.main.world.test_input = {}
	await t.step(2)
	return f.call()


func _goats(way: String) -> void:
	await _start_at(Vector2(82, 30) * 48)
	await _talk("tansy", [HerdWords.Q_ON, HerdWords.Q_GO])
	t.check(Herd.state() == "asked" and Save.d.quests.herd.state == "active", "Tansy asks you")
	Run.P.position = Vector2(198.0, 79.6) * 48      # (the way there is only walking)
	await t.step(30)
	t.check(Herd.state() == "runs", "the ring, and Joss shouting")
	# (whoever walks by there is dealt with first)
	for e in Run.E.duplicate():
		if e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(40)
	var from := Run.time
	if way != "joss":
		var n: Vector2 = Herd.w.plank.n
		t.check(await _to(Herd.w.plank.p - n * (HerdData.LONG + 40), 40), "you get to the old walkway")
		await _press(n, func(): return Run.talk_to == "grip", 2)
		t.check(Run.talk_to == "grip", "and can push it")
		await t.tap("interact")
		t.check(await _press(n, func(): return Herd._d().plank, 20), "it goes across")
		_log("the walkway across, %.0f s after it began" % (Run.time - from))
		t.check(not Grip.busy() or await _until(func(): return not Grip.busy(), 30), "your hands are free")
		await _to(Vector2(201.4, 87.4) * 48, 30)
		t.check(await _hold(func(): return Herd.out() == 5 and not Herd._joss_on(), 1800), "five goats and Joss are out")
		_log("five out at %.0f s" % (Run.time - from))
	if way == "all":
		var x := Herd._way()
		var e := Herd._ends(x)
		await _to(e[1], 20)
		await _press((e[0] - e[1]).normalized(), func(): return Run.P.position.distance_to(e[0]) < 24, 6)
		t.check(Herd._on_rock(Run.P.position), "you go up onto the rock")
		await _press((Herd.w.kid.p - Run.P.position).normalized(), func(): return Run.talk_to == "grip", 8)
		t.check(Run.talk_to == "grip", "you get to the crack")
		await t.tap("interact")
		await t.step(6)
		t.check(Grip.carrying(), "the kid in your arms")
		var went := Run.time
		for p in [e[0], e[1], Herd.sq(HerdData.GATHER)]:
			if Herd._d().kid: break
			await _press((p - Run.P.position).normalized(), func(): return Run.P.position.distance_to(p) < 26 or Herd._d().kid, 9)
		t.check(Herd._d().kid, "out with it")
		_log("the kid out %.0f s after you picked it up" % (Run.time - went))
	elif way == "some":
		await _talk("joss", [HerdWords.Q_LEAVE])
	else:
		await _to(Vector2(201, 82) * 48, 40)
		Herd.w.clock = HerdData.CLOCK - 9      # (five minutes of looking on)
	t.check(await _hold(func(): return Herd.state() == "back", 2400), "it is over")
	t.check(Herd.end() == way, "as it should be: %s" % Herd.end())
	_log("over at %.0f s" % (Run.time - from))
	t.check(await _hold(func(): return not Herd._joss_on(), 600), "Joss is out")
	Run.P.position = Vector2(82, 30) * 48
	await t.step(30)
	t.check(Herd.w.pen and Herd.w.goats.size() == Herd.out(), "in the camp, %d in the pen" % Herd.out())
	var xp: float = Save.d.played
	await _talk("tansy", [HerdWords.Q_ON, HerdWords.Q_SILENT if way == "joss" else HerdWords.Q_TAKE])
	await t.step(30)
	t.check(Herd.state() == "done" and Save.d.quests.herd.state == "done" and Save.d.played >= xp, "and told")


func _spouts(way: String) -> void:
	await _start_at(Vector2(104, 75) * 48)
	await _to(Vector2(105.6, 80.6) * 48, 30)
	await _talk("odger", [SpoutWords.Q_ON, SpoutWords.Q_ON, SpoutWords.Q_HOW, SpoutWords.Q_DO])
	t.check(Spout.state() == "asked", "Odger asks you")
	var from := Run.time
	# the first, with a stone from there
	var k: Dictionary = Grip.rocks.filter(func(r): return r.has("spout") and r.p.distance_to(Spout.sq([96.8, 82.6])) < 40)[0]
	t.check(await _to(k.p + Vector2(48, 0), 30), "a loose stone")
	await _press((k.p - Run.P.position).normalized(), func(): return Run.talk_to == "grip", 3)
	await t.tap("interact")
	await t.step(6)
	t.check(Grip.carrying(), "in your arms")
	await _press((Spout.mouth(0) - Run.P.position).normalized(), func(): return Spout._by(Run.P.position) == 0, 8)
	for i in 200:
		if Spout.capped() == 1: break
		_well()
		if Spout.quiet(0) and Grip.carrying(): await t.tap("interact")
		await t.step(6)
	t.check(Spout._d().caps[0] == "stone", "and into the mouth")
	# the others, with earth, from out of their reach
	var n := 1
	for m in ([1, 2, 3] if way == "hot" else [1, 2]):
		t.check(await _to(Spout.mouth(m) + (Vector2(-120, -20) if m == 1 else Vector2(130, 10)), 46), "you get near mouth %d" % m)
		n += 1
		t.check(await _cast(Spout.mouth(m), func(): return Spout.capped() == n, 40), "and stop it")
	if way == "whistle":
		await _to(Spout.sq(SpoutData.ODGER) + Vector2(-60, 40), 40)
		await _talk("odger", [SpoutWords.Q_ON, SpoutWords.Q_LEAVE])
	await t.step(30)
	_log("done %.0f s after he asked" % (Run.time - from))
	t.check(Spout.end() == way and Save.d.quests.spout.state == "done", "it ends as it should: %s" % Spout.end())
	Run.P.position = Vector2(85, 27) * 48
	Run.P.hp = 20.0
	await t.step(10)
	shielded = false
	Run.fight = 0.0
	await _press((Spout.sq(SpoutData.TUB) - Run.P.position).normalized(), func(): return Run.talk_to == "spout:tub", 4)
	t.check(Run.talk_to == "spout:tub", "the tub is there")
	Run.P.hp = 20.0
	await t.tap("interact")
	await t.step(6)
	t.check(Run.P.hp > 100, "and you come out of it with %d of %d" % [Run.P.hp, Run.P.max])

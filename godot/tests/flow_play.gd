extends "res://tests/beacon_play.gd"
## "The flow" (v0.133) from beginning to end with the keys, once per ending: by hand at the three hollows (held), with magic at the last two
## (door), only at the last (shed), and without lifting a finger (hives). node tools/godot/test.mjs flow_play <held | door | shed | hives> [es]

const WAYS := ["held", "door", "shed", "hives", "over"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in WAYS)
	for part in WAYS:
		if part == "over":
			if only.is_empty() or only.has(part): await _over()
			continue
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _whole(part)
	t.main.world.test_input = {}


func _to(at: Vector2, near := 40.0, most := 60.0) -> bool:
	return await _walk(at, func():
		_well()
		return Run.P.position.distance_to(at) < near, most)


## Cast the first slot at a place until something happens.
func _cast(at: Vector2, f: Callable, most := 30.0) -> bool:
	var secs := 0.0
	while secs < most and not f.call():
		_well()
		Run.P.mana = Run.P.max_mana
		Run.P.aim = at
		t.main.world.test_input = {"aim": at}
		await t.tap("cast_1")
		await t.step(18)
		secs += .35
	t.main.world.test_input = {}
	return f.call()


## A wall too far down, and what goes over it: first let be, and then cooled.
func _over() -> void:
	print("   -- over")
	for cools in [false, true]:
		await t.from_save("late", "cinder", Vector2(4.5, 58) * 48, {"seals": []})
		Flow.rehearse(t.main.world, "over")
		await t.step(6)
		Save.d.slots[0] = {"el": "water", "form": "orb"}
		await _until(func():
			_well()
			return not Flow.w.threads.is_empty(), 3000)
		t.check(Flow.led() == 1 and Flow.w.threads.size() == 1, "it finds the hollow, but part of it goes over (%s, led %d, head %.1f, level %.2f, threads %d, walls %s, hp %.0f)" % [Flow.state(), Flow.led(), Flow.w.head, Flow.w.level, Flow.w.threads.size(), Flow.w.walls, Run.P.hp])
		if Flow.w.threads.is_empty(): return
		var h: Dictionary = Flow.w.threads[0]
		if cools:
			for i in 40:
				if h.done: break
				await _cast(Flow.at(h.head), func(): return h.done, .3)
			t.check(h.done and Flow.w.spilt == 0, "water stops it")
		var secs := 0
		while Flow.state() == "runs" and secs < 900:
			_well()
			await t.step(12)
			secs += 1
		t.check(Flow.end() == ("shed" if cools else "hives"), "and it ends at %s" % Flow.end())


## Is there a whole wall about there, so many squares below that hollow?
func _walled(i: int, below: float) -> bool: return not Flow.runs() or Flow.led() > 0 or Flow.w.walls.any(func(q): return absf(q.s - Flow.map().at[i] - below) < 2.2 and q.k >= 1)


func _whole(way: String) -> void:
	await t.from_save("late", "cinder", Vector2(4.5, 58) * 48, {"seals": []})
	Save.d.troubles.erase("dryfield")
	Save.d.erase("flow")
	Save.d.slots[0] = {"el": "earth", "form": "orb"}
	t.main.world.enter_zone("cinder", Run.P.position)
	await t.step(80)
	t.check(Flow.state() == "", "quiet as you come in")
	await _walk(Vector2(26, 58) * 48, func():
		_well()
		return Flow.state() == "runs", 60)
	t.check(Flow.state() == "runs", "it comes as you get near the farm")
	var from := Run.time
	if way == "held":
		var B: Array = FlowData.BENDS
		t.check(await _to(Flow.sq(B[0].stand)), "you get to the first hollow")
		_log("the first hollow, %.0f s after it began; the lava %.0f squares short" % [Run.time - from, Flow.map().at[0] - Flow.w.head])
		for i in 3:
			if Flow.w.arms[0].open != "": break
			await t.tap("interact")
			for k in 28:
				_well()
				await t.step(6)
		t.check(Flow.w.arms[0].open == "gate", "and open the floodgate")
		var bl := Flow.sq(B[1].stand) + Vector2(0, 104)
		t.check(await _to(bl, 36), "you get to the block")
		_log("the second, at %.0f s; the lava %.0f squares short" % [Run.time - from, Flow.map().at[1] - Flow.w.head])
		for i in 20:
			if Run.talk_to == "grip": break
			_well()
			t.main.world.test_input = {"move": Vector2.UP}
			await t.step(4)
		t.main.world.test_input = {}
		await t.step(4)
		await t.tap("interact")
		await t.step(8)
		for i in 80:
			_well()
			if Flow.w.block.get("home", false): break
			t.main.world.test_input = {"move": Vector2.UP}
			await t.step(6)
		t.main.world.test_input = {}
		t.check(Flow.w.block.get("home", false), "and push it home")
		if Grip.busy(): await t.tap("interact")
	if way == "door":
		t.check(await _to(Flow.dam(1) + Vector2(20, 190), 60), "you get to the second hollow")
		t.check(await _cast(Flow.dam(1), func(): return _walled(1, 3.0)), "and shut the bed with earth")
	if way in ["held", "door", "shed"]:
		t.check(await _to(Flow.sq([60, 47.4]), 60), "you get to the last hollow")
		_log("the last, at %.0f s; the lava %.0f squares short" % [Run.time - from, Flow.map().at[2] - Flow.w.head])
		if way == "shed": t.check(await _cast(Flow.dam(2), func(): return _walled(2, 3.6)), "and shut the bed, with their stones in it")
		else: t.check(await _cast(Flow.sq(FlowData.BENDS[2].at), func(): return Flow.w.arms[2].open != ""), "and break the crust")
	await _to(Vector2(27, 57.4) * 48)
	var stood := 0.0
	while Flow.state() == "runs" and stood < 240:
		_well()
		await t.step(12)
		stood += .2
	_log("it stopped %.0f s after it began" % (Run.time - from))
	t.check(Flow.end() == way, "it ends as it should: %s" % Flow.end())
	await _until(func():
		_well()
		return Flow.mode() == "", 1200)
	Run.E.map(func(e): e.no_death = true; e.hp = 0)
	await _talk("wenna", [FlowWords.Q_ON, FlowWords.Q_SLEEP])
	t.check(await _to(Flow.bed(), 60), "you get to where you sleep")
	await t.step(4)
	t.check(Run.talk_to == "flow:bed", "and can lie down")
	await t.tap("interact")
	await t.step(140)
	t.check(Flow.state() == "dry" and not Run.trouble.is_empty(), "in the morning her field is dying")
	if Run.trouble.is_empty(): return
	Save.d.slots[0] = {"el": "water", "form": "orb"}
	var field: Vector2 = Run.trouble.at if Run.trouble.has("at") else Vector2(33.25, 48) * 48
	t.check(await _to(Vector2(34, 53) * 48, 60), "you get to the field")
	t.check(await _cast(field, func(): return Troubles.state("dryfield") != null, 60), "and water it")
	for i in 60:
		if Flow.state() == "stakes" and t.main.book.mode == "": break
		if t.main.book.mode != "": t.main.book.close()
		await t.step(15)
	t.check(Flow.state() == "stakes", "Wenna wants to show you something")
	for i in 40:
		if ZoneMarks.where(Quests._npc("wenna")).distance_to(Flow.sq(FlowData.STAKES)) < 30: break
		await t.step(20)
	# (she offers you a little for the field first)
	await _talk("wenna", [PurseData.REFUSE, FlowWords.Q_ON, FlowWords.Q_WHAT, FlowWords.Q_THANKS])
	await t.step(60)
	t.check(Flow.state() == "done" and Save.d.quests.flow.state == "done", "and it is over")

extends "res://tests/surge.gd"
## "The flow" (v0.133), piece by piece. One part: node tools/godot/test.mjs flow <part> [es]. Played whole, once per ending: flow_play.

const PIECES_F := ["begins", "dams", "hands", "end0", "end1", "end2", "end3", "leaves", "night", "field", "razed", "conjure", "burns", "look", "pics"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES_F)
	for part in PIECES_F:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_f_" + part)
	main.world.test_input = {}


func _at(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Flow.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for e in Run.E.duplicate(): if e.trouble == "" and not e is Mate: e.hp = 0


func _hit(e: Enemy, el: String, n := 1) -> void:
	for i in n:
		if not is_instance_valid(e) or e.is_queued_for_deletion(): return
		Combat.hit_enemy(e, 20, el, Rules.mods_for(el, "orb"), {"form": "orb"})
		await t.step(8)


## Until it is over (or so many seconds), quicker than it comes.
func _come(f: Callable, secs := 60.0) -> void:
	for i in int(secs * 60 / 4):
		if f.call(): return
		for k in 3: if Flow.runs(): Flow._runs(1.0 / 15)
		Run.P.hp = Run.P.max
		await t.step(4)


func _f_begins() -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Save.d.troubles.erase("dryfield")
	Save.d.erase("flow")
	main.world.enter_zone("cinder", Vector2(75, 58) * 48)
	await t.step(80)
	t.check(Flow.state() == "", "nothing comes while you are far from the farm")
	t.check(Run.trouble.is_empty(), "and her field isn't dying yet")
	Run.P.position = Vector2(48, 57) * 48
	await t.step(20)
	t.check(Flow.state() == "runs" and Save.d.quests.flow.state == "active", "near it, the lava comes")
	t.check(Mates.by("wenna") != null and Mates.by("wat") != null, "Wenna and Wat are at the last hollow")
	var was: float = Flow.w.head
	await t.step(120)
	t.check(Flow.w.head > was + .7, "and it moves (%.2f squares in two seconds)" % (Flow.w.head - was))
	await t.shot("flow-begins.png")


func _f_dams() -> void:
	await _at("begin")
	for el in ["steel", "lightning", "steam", "fire", "wind", "plant"]: await _hit(Flow.w.arms[0].e, el, 2)
	t.check(Flow.w.arms[0].k == 0.0, "what doesn't shut a bed doesn't")
	await _hit(Flow.w.arms[0].e, "water", 2)
	t.check(Flow.w.arms[0].k == 0.0, "water does nothing while the bed is dry")
	await _hit(Flow.w.arms[0].e, "earth", 4)
	t.check(Flow.led() == 1 and Flow.w.arms[0].how == "earth", "four blows of earth shut the first")
	await _at("bend1")
	await _come(func(): return Flow.hot(1))
	await _hit(Flow.w.arms[1].e, "frost", 4)
	t.check(Flow.led() == 1 and Flow.w.arms[1].how == "frost", "frost, once the lava is there, shuts the second")
	await _at("bend2")
	var h: float = Flow.w.head
	await _hit(Flow.w.front, "water", 1)
	await t.step(60)
	t.check(Flow.w.head - h < .35, "water on its front holds it a moment")


func _f_hands() -> void:
	await _at("bend0")
	Run.P.position = Flow.sq(FlowData.BENDS[0].stand)
	await t.step(6)
	t.check(Run.talk_to == "flow:gate", "you can take the floodgate's wheel")
	await t.shot("flow-gate.png")
	t.tap("interact")
	await t.step(int(FlowData.GATE_SECS * 60) + 20)
	t.check(Flow.led() == 1 and Flow.w.arms[0].how == "gate", "and it opens (%s, head %.1f, hp %.0f)" % [Flow.w.work, Flow.w.head, Run.P.hp])
	await _at("bend1")
	Run.P.position = Flow.w.block.p + Vector2(0, 78)
	await t.step(8)
	t.check(Grip.near(Run.P), "you can take hold of the block")
	await t.shot("flow-block.png")
	t.tap("interact")
	await t.step(10)
	main.world.test_input = {"move": Vector2.UP}
	for i in 60:
		if Flow.led() > 0: break
		await t.step(10)
	main.world.test_input = {}
	t.check(Flow.led() == 1 and Flow.w.arms[1].how == "block", "and push it into the bed")
	await _at("bend2")
	await _hit(Flow.w.crust, "steam", 3)
	t.check(Flow.led() == 0, "the crust holds three of steam")
	await _hit(Flow.w.crust, "steel", 2)
	t.check(Flow.led() == 1 and Flow.w.arms[2].how == "crust", "and gives to any magic in the end")


func _f_end0() -> void: await _ends(0)
func _f_end1() -> void: await _ends(1)
func _f_end2() -> void: await _ends(2)
func _f_end3() -> void: await _ends(3)


func _ends(n: int) -> void:
	await _at("bend0")
	var how := ["gate", "sand", "crust"]
	for i in n: Flow.lead(i, how[i])
	await _come(func(): return Flow.state() == "cool", 100)
	t.check(Flow.end() == FlowData.ENDS[n], "%d led aside: %s (%s)" % [n, FlowData.ENDS[n], Flow.end()])
	t.check(is_equal_approx(Flow.w.head, Flow.map().stops[FlowData.ENDS[n]]), "it stops where it should")
	Run.P.position = Vector2(29, 57) * 48
	await t.step(30)
	await t.shot("flow-end-%d.png" % n)
	await t.step(660)
	Run.P.position = Vector2(29, 55) * 48
	await t.step(20)
	await t.shot("flow-cold-%d.png" % n)
	t.check(not Flow.burns(Run.zone, Flow.at(Flow.w.head - 3)), "cold, you can walk on it")
	var shed := Run.zone.get_node("Settle").get_children().filter(func(c): return c.has_meta("piece") and c.get_meta("piece").distance_to(Flow.sq(FlowData.SHED)) < 60)
	t.check(shed.is_empty() == (n < 2), "the shed %s" % ("is gone" if n < 2 else "stands"))


func _f_leaves() -> void:
	await _at("bend0")
	Flow.lead(0, "gate")
	Flow.lead(1, "sand")
	main.world.enter_zone("hub", Vector2(1500, 1500))
	await t.step(6)
	main.world.enter_zone("cinder", Vector2(36, 56) * 48)
	await t.step(6)
	t.check(Flow.state() == "cool" and Flow.end() == "door", "if you leave, it settles with what you had done")
	t.check(not Flow.w.is_empty() and Flow.w.arms[0].full, "and lies where it should")
	t.check(Quests.talk("wenna", func(): pass, func(): pass).text == tr(FlowWords.W_EVE.door), "Wenna tells you where it stopped")


func _f_night() -> void:
	for what in ["held", "hives"]:
		await _at(what)
		var d := Quests.talk("wenna", func(): pass, func(): pass)
		t.check(d.text == tr(FlowWords.W_EVE[what]), "that evening Wenna has her words")
		d.options[0].fn.call()
		d = Quests.talk("wenna", func(): pass, func(): pass)
		t.check(d.text == tr(FlowWords.W_FLOOR if what == "hives" else FlowWords.W_BED), "and a place to sleep")
		d.options[0].fn.call()
		for id in ["wat", "nell", "bess", "bryn"]: t.check(Quests.talk(id, func(): pass, func(): pass).text != "", id + " has something to say")
		t.check(Run.trouble.is_empty(), "her field waits for the morning")
		Run.P.position = Flow.bed()
		await t.step(6)
		t.check(Run.talk_to == "flow:bed", "you can lie down")
		t.check(not Run.zone.bad_step(Flow.bed(), 12), "and there is room for you there")
		await t.shot("flow-bed-%s.png" % what)
		Run.P.hp = 5.0
		t.tap("interact")
		await t.step(30)
		t.check(Flow.state() == "dry" and Run.P.hp > 5, "you wake up rested")
		await t.step(60)
		t.check(not Run.trouble.is_empty() and Run.trouble.def.id == "dryfield", "and her field is dying")
		await t.step(120)
		await t.shot("flow-morning-%s.png" % what)


func _f_field() -> void:
	await _at("stakes")
	await t.step(40)
	t.check(Flow.state() == "stakes", "with the field seen to, Wenna wants to show you something")
	for i in 60:
		if ZoneMarks.where(Quests._npc("wenna")).distance_to(Flow.sq(FlowData.STAKES)) < 30: break
		await t.step(20)
	t.check(ZoneMarks.where(Quests._npc("wenna")).distance_to(Flow.sq(FlowData.STAKES)) < 30, "she walks to the stakes")
	Run.P.position = Flow.sq(FlowData.STAKES) + Vector2(40, 60)
	await t.step(20)
	await t.shot("flow-stakes.png")
	var d := Quests.talk("wenna", func(): pass, func(): pass)
	t.check(d.text == tr(FlowWords.W_STAKES.done), "and tells you what they are")
	d.options[0].fn.call()
	d = Quests.talk("wenna", func(): pass, func(): pass)
	d.options[0].fn.call()
	d = Quests.talk("wenna", func(): pass, func(): pass)
	t.check(d.text == tr(FlowWords.W_WHAT), "and what she will do")
	var n := Purse.coins()
	d.options[0].fn.call()
	await t.step(60)
	t.check(Save.d.quests.flow.state == "done" and Flow.state() == "done", "and it is done")
	t.check(Purse.coins() - n == 20, "with a little for you (%d)" % (Purse.coins() - n))


func _f_razed() -> void:
	await _at("field")
	Save.d.troubles.dryfield = {"state": "done", "razed": true, "at": Save.d.played, "el": "fire", "look": ""}
	Run.trouble = {}
	var n := Purse.coins()
	await t.step(20)
	t.check(Flow.state() == "done" and Flow._d().razed, "ruin her field, and it is over")
	t.check(Purse.coins() == n, "and nobody pays you")
	t.check(Quests.talk("nell", func(): pass, func(): pass).text in FlowWords.RAZED.map(func(x): return tr(x)), "nor talks to you")
	# a game from before all this, with the field seen to
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Save.d.erase("flow")
	Save.d.troubles.dryfield = {"state": "done", "at": 0, "el": "water", "fit": "perfect", "look": ""}
	main.world.enter_zone("cinder", Vector2(40, 57) * 48)
	await t.step(100)
	t.check(Flow.state() == "" and Flow.over(), "in an old game with her field seen to, it doesn't come")
	for id in ["wenna", "wat", "nell", "bess", "bryn"]: t.check(Quests.talk(id, func(): pass, func(): pass).text != "", id + " talks all the same")


func _f_conjure() -> void:
	await _at("bend1")
	Run.P.position = Flow.dam(1) + Vector2(0, 150)
	await t.step(4)
	t.check(not Flow.answers("sand", "create").is_empty() and Flow.answers("water", "create").is_empty() and Flow.answers("steel", "create").is_empty(), "sand answers; water not yet; steel never")
	await _come(func(): return Flow.hot(1))
	t.check(not Flow.answers("water", "create").is_empty() and not Flow.answers("fire", "absorb").is_empty(), "with it there, water, or drawing its fire out")
	Flow.conjure("fire", "absorb", 1)
	t.check(Flow.led() == 1 and Flow.w.arms[1].how == "absorb", "and it goes black from side to side")
	await _come(func(): return Flow.w.arms[1].fill > 1.5)
	Run.P.position = Flow.dam(1) + Vector2(60, 170)
	await t.step(30)
	await t.shot("flow-absorbed.png")


func _f_burns() -> void:
	await _at("bend1")
	await t.step(5)
	t.check(Flow.burns(Run.zone, Flow.at(Flow.w.head - 2)), "in it, you burn")
	t.check(not Flow.burns(Run.zone, Flow.at(Flow.w.head + 2)), "ahead of it, not")
	t.check(not Flow.burns(Run.zone, Flow.at(Flow.w.head - 2) + Flow.along(Flow.w.head - 2).orthogonal() * 130), "nor beside it")
	Flow.lead(1, "sand")
	await _come(func(): return Flow.w.arms[1].fill > 2)
	t.check(Flow.burns(Run.zone, Vector2(Flow.map().pools[1][0], Flow.map().pools[1][1])), "nor would you stand in the hollow")


func _f_look() -> void:
	for q in [["bend0", 0, "gate"], ["bend1", 1, "block"], ["bend2", 2, "crust"]]:
		await _at(q[0])
		Run.P.position = Flow.at(Flow.map().at[q[1]]) + Vector2(80, 210 if q[1] != 2 else 180)
		await _come(func(): return Flow.w.bend == q[1] and Flow.w.head >= Flow.map().at[q[1]] - 2.5)
		await t.step(30)
		await t.shot("flow-look-%s-a.png" % q[0])
		if q[2] == "block": Flow.w.block.p = Flow.w.block.to
		Flow.lead(q[1], q[2])
		await t.step(30)
		await t.shot("flow-look-%s-b.png" % q[0])
		await _come(func(): return Flow.w.arms[q[1]].fill > 1.9)
		await t.step(20)
		await t.shot("flow-look-%s-c.png" % q[0])


func _f_pics() -> void:
	await _at("bend2")
	Run.P.position = Vector2(54, 51.4) * 48
	await t.step(200)
	await t.shot("flow-farmers.png")

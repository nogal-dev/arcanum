extends "res://tests/flow_play.gd"
## "One is missing" (v0.157) from beginning to end with the keys, once per way: Ragna won over and the block home by wind; thrown out, and by
## water; without asking her anything, by hand; opened at the wrong moment; and nobody runs. node tools/godot/test.mjs missing_play <won | forced | hand | dead | late> [es]

const HOWS := ["won", "forced", "hand", "dead", "late"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in HOWS)
	for part in HOWS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _all(part)
	t.main.world.test_input = {}


func _still() -> void:
	t.main.world.test_input = {}
	await t.step(8)


func _bring(how: String) -> void:
	# round by the river's mouth, and then to the shore
	var via := [Vector2(127, 89), Missing.sq(MissingData.LAND) / 48]
	var secs := 0.0
	while Missing.state() == "push" and secs < 260 and not t.failures:
		_well()
		Run.P.mana = Run.P.max_mana
		var b := Missing.block()
		if via.size() > 1 and b.distance_to(via[0] * 48) < 130: via.pop_front()
		if int(secs * 10) % 60 < 15: if false: print("      %.0f block %s v %.0f t %.0f holes %d mana %.0f me %s" % [secs, b / 48, Missing.w.v.length(), Pulse.w.t, Pulse.w.holes.size(), Run.P.mana, Run.P.position / 48])
		if Missing.floating() or Missing.w.v.length() > 70:
			await t.step(12)
			secs += .2
			continue
		var way: Vector2 = (via[0] * 48 - b).normalized()
		if how == "hand":
			# (one side at a time)
			var d: Vector2 = via[0] * 48 - b
			var side := Vector2(signf(d.x), 0) if (absf(d.x) > absf(d.y) * .8) != (int(secs) % 40 > 34) else Vector2(0, signf(d.y))
			if not Grip.pushing():
				await _to(Grip._stand(Missing.w.thing, side), 14, 6)
				await t.step(3)
				await t.tap("interact")
				secs += 1
				if not Grip.pushing(): continue
			t.main.world.test_input = {"move": side}
			await t.step(60)
			if Grip.pushing() and side != Grip.held.way: Grip.let_go()
			secs += 1
			continue
		await _to(b - way * 130, 30, 6)
		await _still()
		t.main.world.test_input = {"aim": Missing.block()}
		await t.tap("cast_1")
		await t.step(20)
		t.main.world.test_input = {}
		secs += 1.0
	print("      about %.0f seconds on the ice; his light %d, his ice %.2f" % [secs, Missing._d().light, Missing._d().coat])


func _all(how: String) -> void:
	var W := MissingWords
	var el := "wind" if how == "won" else "water"
	await t.from_save("mid", "rime", Vector2(108, 63) * 48, {"slots": [{"el": el, "form": "orb"}, {"el": null, "form": null}, {"el": null, "form": null}, {"el": null, "form": null}]})
	Thaw.rehearse(t.main.world, "alive:solveig")
	Save.d.erase("missing")
	Save.d.quests.erase("missing")
	Purse._d().thanked.append("frozenwell")
	Save.d.xp[el] = maxf(Save.d.xp.get(el, 0), Rules.xp_for_level(el, 6))
	Rules.invalidate()
	shielded = true
	t.main.world.enter_zone("rime", Vector2(108, 63) * 48)
	await t.step(90)
	var coins := Purse.coins()
	t.check(Missing.calls(), "Leif calls you")
	if how != "hand":
		await _talk("leif", [W.Q_ON, W.Q_ON, W.Q_WHO, W.Q_WHERE, W.Q_GO])
		t.check(Missing.state() == "told", "one is missing")
	await _to(Missing.sq([78.4, 32.8]), 22, 60)
	await _still()
	t.check(Run.talk_to == "missing:cut", "at the cut (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	t.main.front.scene.at = "scarf"
	await t.tap("interact")
	t.check(Missing.state() == "found", "the scarf")
	await t.tap("ui_cancel")
	await t.step(30)
	t.check(not t.main.front.visible, "back outside")
	if t.failures: return
	if how == "won":
		await _talk("sunniva", [W.Q_WAS, W.Q_ON, W.BYE])
		t.check(Missing._d().her, "she comes")
		await _talk("ragna", [W.Q_CUT, W.Q_BELL, W.Q_HER, W.Q_ON, W.Q_ON, W.Q_RUN])
	elif how != "hand": await _talk("ragna", [W.Q_CUT, W.Q_BELL, W.Q_OUT, W.Q_RUN])
	if how == "late":
		await t.step(int(Missing.way_long() / MissingData.PACE * 60) + 30)
		t.check(Missing.end() == "late", "it has gone")
		await _talk("sunniva", [W.Q_LATE, W.Q_LEAVE])
		t.check(Missing._d().said == "late" and ZoneMarks.away("ragna"), "she knows")
		return
	t.check(Missing.state() == ("found" if how == "hand" else "race"), "to the river (%s)" % Missing.state())
	await _to(Missing.sq([110, 73]), 60, 60)
	await _to(Missing.sq([133, 91]), 60, 60)
	for i in 300:
		_well()
		if Run.talk_to == "missing:sled": break
		t.main.world.test_input = {"move": (Missing.sled_at(Missing.w.sled) + Vector2(0, -80) - Run.P.position).normalized(), "run": true}
		await t.step(6)
	print("      fight %.1f, talk «%s», at %s, sled %s, near %s" % [Run.fight, Run.talk_to, Run.P.position / 48, Missing.sled_at(Missing.w.sled) / 48, Run.E.filter(func(e): return e.position.distance_to(Run.P.position) < 700).map(func(e): return e.def.id)])
	t.check(Run.talk_to == "missing:sled", "you catch it, with %.0f%% of its way done" % (100 * Missing.w.sled / Missing.way_long()))
	await _still()
	await t.tap("interact")
	await _answer([W.Q_ALIVE, W.Q_LEAVE_IT, W.Q_SHORE if how == "won" else W.Q_RUN])
	await t.step(10)
	t.check(Missing.state() == "push", "the block is yours (%s)" % Missing.state())
	if t.failures: return
	await _bring(how)
	Grip.let_go()
	t.check(Missing.state() == "home", "ashore (%s)" % Missing.state())
	if t.failures: return
	if how == "dead": Missing._d().light = 1
	await _to(Missing.block() + Vector2(84, 10), 30, 8)
	await _still()
	print("      zone %s mode %s hp %s pulse %s" % [Run.zone.id, Run.mode, Run.P.hp, Pulse.w.size()])
	for i in 400:
		_well()
		for e in Run.E.duplicate(): if e.trouble == "" and e.position.distance_to(Run.P.position) < 900: e.no_death = true; e.hp = 0
		var clock: float = Pulse.w["t"]
		if how == "dead" and clock > PulseData.EVERY - 5 or how != "dead" and clock > .3 and clock < 3: break
		await t.step(6)
	await _to(Missing.block() + Vector2(84, 10), 30, 2)      # (a creature may have knocked you off)
	await _still()
	print("      me %s block %s, held %s, room %s" % [Run.P.position / 48, Missing.block() / 48, Grip.held.keys(), Run.mode])
	t.check(Run.talk_to == "missing:open", "beside him (%s)" % Run.talk_to)
	await t.tap("interact")
	for i in 60:
		_well()
		await t.step(10)
	await t.step(360 if how == "dead" else 30)
	t.check(Missing.state() == "woken", "out of the ice (%s)" % Missing.state())
	if how == "dead": await _talk("sunniva", [W.Q_SORRY, W.Q_ON, W.Q_LEAVE])
	else: await _talk("sunniva", [W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, "Take it"])
	t.check(Missing.state() == "done" and Missing.end() == ("dead" if how == "dead" else "alive"), "it ends: %s" % Missing.end())
	await t.step(30)
	t.check(Purse.coins() - coins == (20 if how == "dead" else 60), "paid %d" % (Purse.coins() - coins))
	t.check(ZoneMarks.away("ragna") == (how != "won"), "and Ragna is %s" % ("here" if how == "won" else "gone"))

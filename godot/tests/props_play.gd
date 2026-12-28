extends "res://tests/missing_play.gd"
## "Props" (v0.165) from beginning to end with the keys: with water of your own and Ragna there (whole); with your hands and the village's
## buckets, and without her (hands); with frost, two of the three, and nobody talked into anything (part). node tools/godot/test.mjs props_play <whole | hands | part> [es]

const MINE := ["whole", "hands", "part"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in MINE)
	for part in MINE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _it(part)
	t.main.world.test_input = {}


## Whoever comes is thrown back into the ice by you, a moment after they arrive.
func _guard() -> void:
	_well()
	for e in Run.E.duplicate(): if e.trouble == "" and e.hp > 0 and e.position.distance_to(Run.P.position) < 420 and e.get_meta("seen", 0.0) < Run.time - 2.5:
		if not e.has_meta("seen"): e.set_meta("seen", Run.time)
		else: e.no_death = true; e.hp = 0


## Fill a box until it stands.
func _fill(id: String, by: String) -> void:
	var b: Dictionary = Props.w.box[id]
	var from := Run.time
	while not Props.stands(id) and Run.time - from < 150 and not t.failures:
		_guard()
		Run.P.mana = Run.P.max_mana
		if by != "" and b.water < .99 - Props._d().ice[id]:
			t.main.world.test_input = {"aim": b.p}
			await t.tap("cast_1")
			await t.step(24)
			t.main.world.test_input = {}
		elif by == "frost" and b.water > .9 - Props._d().ice[id]:
			t.main.world.test_input = {"aim": b.p}
			await t.tap("cast_2")
			await t.step(24)
			t.main.world.test_input = {}
		else: await t.step(20)
	print("      %s stands after %.0f s (%.2f)" % [id, Run.time - from, Props._d().ice[id]])
	t.check(Props.stands(id), "%s: it stands" % id)


func _blocks() -> void:
	var from := Run.time
	while not Props.w.blocks.is_empty() and Run.time - from < 150:
		_guard()
		var k: Dictionary = Props.w.blocks[0]
		var m := Props.sq(PropsData.MOUTH)
		for q in Props.w.blocks: if q.p.distance_to(m) < k.p.distance_to(m): k = q
		var lane := 83.3 * 48
		var d: Vector2 = Vector2(lane, m.y) - k.p
		var side: Vector2 = Vector2(signf(d.x), 0) if absf(d.x) > 14 and absf(k.p.y - m.y) > 14 else Vector2(0, signf(d.y)) if absf(k.p.y - m.y) > 14 else Vector2.LEFT
		if not Grip.pushing():
			var stand: Vector2 = Grip._stand(k.thing, side)
			await _to(stand, 44, 8)
			for i in 20:      # (and the last step, straight to it)
				if Run.P.position.distance_to(stand) < 8: break
				t.main.world.test_input = {"move": (stand - Run.P.position).normalized()}
				await t.step(3)
			await _still()
			await t.tap("interact")
			if not Grip.pushing():
				await t.step(10)
				continue
		if Grip.held.way.dot(side) < .9:
			Grip.let_go()
			continue
		t.main.world.test_input = {"move": side}
		await t.step(4)
	t.main.world.test_input = {}
	print("      the blocks: %.0f s" % (Run.time - from))
	t.check(Props._d().seated == 3, "the three blocks are in (%s)" % [Props.w.blocks.map(func(k): return k.p / 48)])


func _it(how: String) -> void:
	var W := PropsWords
	await t.from_save("mid", "rime", Vector2(108, 63) * 48, {"slots": [{"el": "water", "form": "orb"}, {"el": "frost", "form": "orb"}, {"el": null, "form": null}, {"el": null, "form": null}]})
	Props.rehearse(t.main.world, "call", "late" if how == "hands" else "alive")
	for el in ["water", "frost"]: Save.d.xp[el] = maxf(Save.d.xp.get(el, 0), Rules.xp_for_level(el, 6))
	Rules.invalidate()
	shielded = true
	Purse._d().thanked.append("frozenwell")
	t.main.world.enter_zone("rime", Vector2(98, 58) * 48)
	await t.step(100)
	var coins := Purse.coins()
	t.check(Props.calls(), "Leif calls you")
	await _talk("leif", [W.Q_ON, W.Q_FRONT, W.Q_TIMBER, W.Q_BOARDS, W.Q_ON, W.Q_ON, W.Q_GO])
	t.check(Props.state() == "told", "three boxes")
	if t.failures: return
	if OS.get_environment("CUT") != "":
		for id in ["street", "lake"]:
			Props.w.box[id].water = 1.0
			Props.freeze(id)
		await _to(Props.sq([91, 41]), 60, 40)
		await _to(Props.sq([87.6, 33.4]), 40, 40)
		await _blocks()
		await _to(Props.sq([82.4, 33.8]), 26, 12)
		await _still()
		await _fill("cut", "")
		for i in 40:
			await t.step(30)
			var q: Vector2 = Run.people.leif.at / 48
			t.check(q.x > 81.5 and (q.y < 37 or q.y > 64 or q.x > 87), "Leif goes round (%s)" % q)
		t.check(Run.people.leif.at.distance_to(Props.sq(PropsData.LEIF_AT)) < 20, "and gets there")
		return
	# the street
	await _to(Props.sq([87.9, 64.0]), 26, 30)
	await _still()
	if how == "hands": Pulse.w.t = 1.0
	await _fill("street", "" if how == "hands" else "frost" if how == "part" else "water")
	if t.failures: return
	# who goes up (once they have put the buckets down and gone home)
	await t.step(700)
	if how != "part":
		await _talk("gro", [W.Q_UP, W.Q_YES.gro, W.BYE])
		await _talk("ilse", [W.Q_UP, W.Q_NO.ilse, W.BYE])
		t.check(Props._d().up == ["gro"] and Props._d().no == ["ilse"], "one goes, one stays")
		await _talk("ilse", [W.Q_UP, W.Q_YES.ilse, W.BYE])
		await _talk("anders", [W.Q_UP, W.Q_YES.anders, W.BYE])
		var key := PropsTalk._her()
		await _talk("sunniva", [W.Q_UP, W.Q_YES["sunniva_" + key], W.BYE])
		t.check(Props.all_up(), "and then all of them")
		await _talk("eskil", [W.Q_UP_ESKIL, W.Q_BELL, W.BYE])
	if t.failures: return
	# the lake
	await _to(Props.sq([96, 78]), 60, 40)
	await _to(Props.sq([89.6, 88.6]), 26, 40)
	await _still()
	if how == "part": await _fill("lake", "frost")
	else:
		await _to(Props.sq([89.2, 88.0]), 14, 12)
		await _still()
		for i in 24:
			if Props.w.box.lake.hole >= 1: break
			_guard()
			if Run.talk_to != "props:strike":      # (it is ice: you slide off)
				await _to(Props.sq([89.2, 88.0]), 20, 12)
				await _still()
			await t.tap("interact")
			await t.step(26)
		print("      bar: %s, hole %.2f water %.2f at %s busy %s" % [Run.talk_to, Props.w.box.lake.hole, Props.w.box.lake.water, Run.P.position / 48, Grip.busy()])
		t.check(Props.w.box.lake.hole >= 1, "the bar opens it")
		await _fill("lake", "")
	if t.failures: return
	if how != "part":
		# the cut
		await _to(Props.sq([97, 72]), 60, 40)
		await _to(Props.sq([97, 57]), 60, 40)
		await _to(Props.sq([91, 41]), 60, 40)
		await _to(Props.sq([87.6, 33.4]), 40, 40)
		await _blocks()
		if t.failures: return
		await _to(Props.sq([82.4, 33.8]), 26, 12)
		await _still()
		await _fill("cut", "" if how == "hands" else "water")
		t.check(Props.state() == "set", "all three")
		await _to(Props.sq([90, 38]), 60, 30)
		await _to(Props.sq([97, 55]), 60, 40)
		await _to(Props.sq([95, 62]), 60, 40)
		await t.step(400)
		await _talk("leif", [W.Q_ON, W.Q_ON, W.Q_ON, "Take it"])
	else:
		await _to(Props.sq([97, 72]), 60, 40)
		await _to(Props.sq([88.6, 65]), 60, 40)
		await _talk("leif", [W.Q_ENOUGH, W.Q_SURE, W.Q_ON, W.Q_ON, "Take it"])
	await t.step(60)
	t.check(Props.state() == "done" and Props.end() == ("part" if how == "part" else "whole"), "it ends: %s" % Props.end())
	t.check(Purse.coins() - coins == (25 if how == "part" else 40), "paid %d" % (Purse.coins() - coins))
	print("      in all, %.0f s" % Run.time)

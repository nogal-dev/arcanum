extends "res://tests/sinking.gd"
## "The one who freezes it" (v0.126), piece by piece. Whole, with the keys: tests/witch_play.gd. One part: node tools/godot/test.mjs witch <part> [es]

const ALL_OF_IT := ["house", "scenes", "trail", "blind", "holes", "trial", "betray", "mercy", "kill", "after", "early", "belt"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in ALL_OF_IT)
	for part in ALL_OF_IT:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_t_" + part)
	main.world.test_input = {}


func _case(what: String, extra := {}) -> void:
	await _go(93.4, 67.6, extra)
	Witch.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0


## Until she turns her back; you, out of reach of everything.
func _turns(most := 1500) -> bool:
	for i in most:
		if Witch.w.back >= 0: return true
		_well()
		Run.P.iframes = 9
		await t.step(1)
	return false
func _strike(e: Enemy, el := "fire", form := "orb") -> void: Combat.hit_enemy(e, 12, el, Rules.mods_for(el, form), {"form": form})


func _t_house() -> void:
	await _case("house", {"artifacts": {"have": [], "worn": []}})
	await t.step(20)
	t.check(Witch.in_house(Run.P.position) and not Run.zone.bad_step(Run.P.position, 12), "inside her house")
	await t.shot("witch-house.png")
	t.check(Marks_away("halla"), "she isn't in")
	Run.P.position = Witch.at_home(WitchData.TABLE) + Vector2(20, 56).rotated(Settle.lean("marsh", "witch"))
	await t.step(4)
	t.check(Run.talk_to == "witch:plan", "the plan, from beside the table (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	t.check(main.front.visible, "seen from close")
	t.check(not Witch._d().knew, "you know nothing yet")
	await t.tap("interact")
	await t.step(20)
	t.check(Witch._d().knew, "and now you do")
	await t.shot("witch-plan.png")
	main.front.close()
	Run.P.position = Witch.at_home(WitchData.SHELF) + Vector2(0, 50).rotated(Settle.lean("marsh", "witch"))
	await t.step(4)
	t.check(Run.talk_to == "witch:shelf", "the shelf (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	t.check(main.front.scene.spots.has("cap"), "Perkin's cap is there")
	await t.tap("interact")
	await t.step(10)
	await t.shot("witch-shelf.png")
	await t.tap("interact")
	await t.step(4)
	t.check(Witch._d().pipe, "the pipe is yours")
	main.front.close()
	await t.step(3)
	t.check(Witch.now() == WitchWords.STEPS.pipe, "the Journal says what there is to do with it")


func Marks_away(id: String) -> bool: return ZoneMarks.away(id)


func _t_scenes() -> void:
	await _case("piles")
	Witch.row()
	await t.step(40)
	t.check(main.front.visible and main.front.scene.with_wystan(), "under the boards, with him")
	for i in 3:
		main.front.scene.at = "pile%d" % [1, 0, 2][i]
		await t.tap("interact")
		await t.step(8)
		if i == 0: await t.shot("witch-piles.png")
	var s: String = main.front.scene.conjure("fire")
	t.check(s == WitchWords.U_HOT_WY, "he stops your hand")
	await t.step(6)
	await t.shot("witch-piles-hot.png")
	main.front.close()
	await t.step(60)
	t.check(Witch._d().wystan == "seen" and Witch._d().knew, "he has seen it, and so have you")
	t.check(main.dialog.visible, "and he talks")
	# by yourself, from a boat at low water
	await _case("knowing")
	Tide.set_high(false)
	Tide.w.boats[0].p = Tide._afloat(Witch.sq(WitchData.PILES))
	t.check(Tide.w.boats[0].p.distance_to(Witch.sq(WitchData.PILES)) < 150, "a boat floats there at low water (%.0f)" % Tide.w.boats[0].p.distance_to(Witch.sq(WitchData.PILES)))
	Run.P.position = Tide.w.boats[0].p
	Tide.w.on = 0
	Witch._d().knew = false
	await t.step(4)
	t.check(Run.talk_to == "witch:piles", "from there you can look under it (%s)" % Run.talk_to)
	await t.shot("witch-boat.png")


func _t_trail() -> void:
	await _case("knowing")
	Tide.set_high(true)
	Run.P.position = Witch.w.plates[-1]
	await t.step(3)
	await t.shot("witch-trail.png")
	var n: int = Witch.w.plates.size()
	var wet := 0
	for i in range(n - 1, -1, -1):
		for k in 200:
			_well()
			if Run.P.position.distance_to(Witch.w.plates[i]) < 12: break
			main.world.test_input = {"move": _aim(Witch.w.plates[i])}
			await t.step(1)
			if Tide.deep(Run.zone, Run.P.position): wet += 1
	main.world.test_input = {}
	t.check(Run.P.position.distance_to(Witch.w.plates[0]) < 30 and wet == 0, "along her plates, at high water, to the foot of the hill (%d wet)" % wet)
	await t.shot("witch-foot.png")
	t.check(await _to(Vector2(105, 183.6) * 48, 900) or Heights.level(Run.zone, Run.P.position) > 0, "and up the steps")


func _t_blind() -> void:
	await _case("blind")
	var e: Enemy = Witch.w.e
	t.check(e != null and Witch.mode() == "", "she is on her ice, and doesn't know you")
	Run.P.position = Witch.sq([163.0, 118.6])
	await t.step(4)
	t.check(Witch.mode() == "fight" and not Witch.w.trial and Witch.w.say.text == Witch.T(WitchWords.H_STOP), "she tells you to go back, and it begins")
	await t.step(30)
	await t.shot("witch-fight.png")
	t.check(await _turns(), "she turns her back")
	await t.step(40)
	await t.shot("witch-back.png")
	var had := e.hp
	_strike(e)
	t.check(e.hp < had and Witch.w.back >= 0, "you can hit her, and she doesn't turn")
	var turns: int = Witch.w.turns
	await _until(func():
		_well()
		return Witch.w.back < 0, 500)
	t.check(Witch.w.turns == turns + 1 and Witch.mode() == "fight", "and it goes on")


func _t_holes() -> void:
	await _case("blind")
	Run.P.position = Witch.sq([163.0, 118.6])
	await t.step(4)
	Witch.w.next = 99.0
	Run.P.iframes = 0.0
	t.check(await _until(func():
		Run.P.hp = Run.P.max
		return Witch.w.holes.size() > 0, 900), "the ice cracks")
	var h: Dictionary = Witch.w.holes[0]
	Run.P.position = h.p
	Run.P.iframes = 0.0
	await t.step(20)
	await t.shot("witch-crack.png")
	await _until(func():
		Run.P.position = h.p if h.t < 0 else Run.P.position
		Run.P.iframes = 0.0
		return h.t > 0, 200)
	await t.step(2)
	t.check(Run.P.position.distance_to(h.p) > h.r - 4, "it opens, and throws you to its edge")
	t.check(Tide.deep(Run.zone, h.p), "with water in it")
	await t.step(14)
	await t.shot("witch-hole.png")
	Sight.noise(h.p, "frost")
	await t.step(90)
	t.check(not Tide.deep(Run.zone, h.p), "your frost closes it")


func _t_trial() -> void:
	await _case("knowing", {"quests": {"q2": {"state": "active", "n": 0}}, "artifacts": {"have": [], "worn": []}})
	Run.P.position = Witch.w.e.position + Vector2(-90, 0)
	await t.step(5)
	t.check(Witch.mode() == "calm" and Run.talk_to == "witch:talk", "she waits (%s, %s)" % [Witch.mode(), Run.talk_to])
	await t.shot("witch-calm.png")
	Witch.start(true)
	var e: Enemy = Witch.w.e
	Combat.deal(e, e.max * 2, Color.WHITE, true)
	t.check(e.hp > 0, "on trial she doesn't fall")
	t.check(await _turns(200), "and turns sooner")
	await t.step(20)
	for i in 3:
		Witch.w.struck = -9.0
		_strike(Witch.w.hold, "steel", "lance")
		await t.step(1)
	await t.step(12)
	t.check(Witch.w.turns == 1 and Witch.w.holds == 1, "held with her, it takes less (%d, %d)" % [Witch.w.turns, Witch.w.holds])
	t.check(await _turns(), "again")
	_strike(Witch.w.hold, "fire")
	t.check(Witch.w.held == 0, "fire holds nothing")
	await _until(func():
		_well()
		return Witch.mode() == "after", 700)
	t.check(Witch.end() == "trust" and Witch.w.e == null, "she trusts you")
	t.check(Save.d.quests.q2.state == "ready", "it counts for Tobin")
	await _until(func(): return main.dialog.visible, 300)
	await t.step(20)
	await t.shot("witch-pass.png")
	main.dialog.close()
	Witch.go_home()
	t.check(Artifacts.has("rope"), "her rope")
	t.check(Witch.home("halla").distance_to(Witch.at_home([3, 2.5])) < 120, "and she goes home")


func _t_betray() -> void:
	await _case("knowing")
	Run.P.position = Witch.w.e.position + Vector2(-90, 0)
	await t.step(5)
	Witch.start(true)
	await _turns()
	_strike(Witch.w.e)
	t.check(Witch.w.trial, "what was already on its way doesn't count")
	Witch.w.turned -= 2.0
	_strike(Witch.w.e)
	t.check(not Witch.w.trial and Witch.w.cross, "from behind, it is no trial any more")
	for i in 3: Witch.hit(Witch.w.hold, "earth", "orb")
	t.check(not Witch.w.trial, "nor does holding the road make it one again")


func _t_mercy() -> void:
	await _case("knowing")
	Run.P.position = Witch.w.e.position + Vector2(-90, 0)
	await t.step(5)
	Witch.start(true)
	await t.step(10)
	Run.P.hp = -50
	await t.step(3)
	t.check(Run.mode == "play" and Run.P.hp > 0 and Witch.mode() == "calm", "she stops before your last breath")
	t.check(not Tide.deep(Run.zone, Run.P.position), "on dry ground")


func _t_kill() -> void:
	await _case("blind", {"artifacts": {"have": [], "worn": []}, "karma": 0.0})
	Run.P.position = Witch.sq([163.0, 118.6])
	await t.step(5)
	Combat.deal(Witch.w.e, 1e6, Color.WHITE, true)
	await t.step(80)
	t.check(Witch.mode() == "dying" and Witch.end() == "dead", "she falls")
	t.check(Karma.value() == 0.0, "you didn't know")
	await t.shot("witch-die.png")
	await _until(func(): return Witch.w.die > WitchData.DIES.flame + 1.6, 900)
	await t.shot("witch-flame.png")
	await _until(func(): return Witch.w.die > WitchData.DIES.house + .8, 900)
	await t.shot("witch-burning.png")
	await _until(func(): return Witch.w.die > WitchData.DIES.back - .3, 900)
	await t.shot("witch-burnt.png")
	await _until(func(): return Witch.mode() == "", 900)
	t.check(Artifacts.has("frostheart") and Quests.def(WitchData.QUEST) != null and Save.d.quests.witch.state == "ready", "the heart, and Sanna waits")
	Witch.dinner()
	await t.step(5)
	t.check(Witch.mode() == "falls", "dinner, and then the road")
	await _until(func(): return Witch.w.fall > 1.0, 400)
	await t.shot("witch-falls.png")
	await _until(func(): return main.dialog.visible, 900)
	t.check(Witch._d().sunk and Tide.deep(Run.zone, Sinking.point(Witch.w.lost[1][0] + 100)) or not Tide.deck(Sinking.point(Witch.w.lost[1][0] + 100)), "it is gone")
	t.check(main.dialog._text.text == Witch.T(WitchWords.S_FELL), "and Sanna asks what she was doing out there")
	main.dialog.close()
	Witch.finish("dead")
	Run.P.position = Sinking.point(Witch.w.lost[0][0] - 90)
	Run.fade = 0
	await t.step(20)
	await t.shot("witch-gone.png")
	# knowing, it weighs
	await _case("knowing", {"karma": 0.0})
	Witch.start(false)
	Combat.deal(Witch.w.e, 1e6, Color.WHITE, true)
	await t.step(10)
	t.check(Karma.value() < -5, "if you knew, it weighs (%.0f)" % Karma.value())


func _t_after() -> void:
	for what in ["truth", "lie", "wystan_told", "dead"]:
		await _case(what)
		var told: String = Witch._d().told
		for id in ["sanna", "wystan", "tilde", "abel"]:
			var box := WitchTalk.talk(id, Quests._npc(id), func(): pass, func(): pass)
			t.check(id != "sanna" or not box.is_empty() and WitchWords.A.sanna[told].any(func(x): return box.text == Witch.T(x)), "%s, %s" % [id, told])
		t.check(Witch.w.e == null and ZoneMarks.away("halla") == (what == "dead"), "she isn't on her ice (%s)" % what)
		if what == "dead":
			Run.P.position = Witch.at_home([3, 7.2])
			await t.step(30)
			await t.shot("witch-ruin.png")
			t.check(not Settle.doors.any(func(d): return d.home == "witch"), "her door is gone")
		if what != "truth": continue
		await t.step(30)
		await t.shot("witch-home.png")
		Run.P.position = Witch.at_home(WitchData.BED) + Vector2(44, 0).rotated(Settle.lean("marsh", "witch"))
		await t.step(4)
		t.check(Run.talk_to == "witch:bed", "there is a bed (%s)" % Run.talk_to)
		Save.d.artifacts.spent = true
		Run.P.hp = 5
		await t.tap("interact")
		await t.step(3)
		t.check(Run.P.hp == Run.P.max and not Save.d.artifacts.spent, "you sleep, and the rope is tied again")


## Settled before anybody asked you.
func _t_early() -> void:
	await _case("door")
	t.check(Witch.due(), "Sanna has something to ask")
	Witch._d().end = "dead"
	var box := WitchTalk.talk("sanna", Quests._npc("sanna"), func(): pass, func(): pass)
	t.check(box.options.any(func(o): return o.label == Witch.T(WitchWords.Q_DONE)), "and you can tell her it's done already")
	Witch._d().end = "trust"
	box = WitchTalk.talk("sanna", Quests._npc("sanna"), func(): pass, func(): pass)
	t.check(box.options.any(func(o): return o.label == Witch.T(WitchWords.Q_LIE)), "or lie to her")
	# dead before the salt cart and the lanterns: the road waits for them
	Witch._d().merge({"end": "dead", "sunk": false}, true)
	Save.d.reeds = {}
	main.world.enter_zone("marsh", Witch.sq(WitchData.DOOR))
	await t.step(4)
	t.check(not Witch._d().sunk, "the road stands while the other quests need it")
	ReedNight._d().state = "done"
	main.world.enter_zone("marsh", Witch.sq(WitchData.DOOR))
	await t.step(4)
	t.check(Witch._d().sunk, "and then it goes")


func _t_belt() -> void:
	await _case("blind", {"artifacts": {"have": ["rope", "frostheart"], "worn": ["rope"]}})
	Artifacts._d().worn = ["rope"]
	Artifacts._d().have = ["rope", "frostheart"]
	Run.P.position = Witch.sq([163.0, 118.6])
	await t.step(5)
	var at := Run.P.position
	Run.P.hp = -50
	await t.step(45)
	t.check(Run.mode == "play" and Run.P.hp > 0 and Run.P.position.distance_to(at) > 100, "the rope pulls you out (%.0f)" % Run.P.position.distance_to(at))
	await t.shot("witch-rope.png")
	Run.P.hp = -50
	await t.step(2)
	t.check(Run.mode == "dead", "once")
	await _until(func(): return Run.mode == "play", 400)
	t.check(not Artifacts._d().spent, "until you wake up in Hollowmere")
	await _case("blind")
	Artifacts._d().have = ["frostheart"]
	Artifacts._d().worn = ["frostheart"]
	var e := Enemy.make("tide", Run.P.position + Vector2(60, 0), 3)
	main.world.add_creature(e)
	Run.P.iframes = 0
	Combat.hit_player(3, "water", "orb", {"x": e.x, "y": e.y, "who": "tide"})
	t.check(e.frozen > .3, "whoever hits you from close up freezes (%.2f)" % e.frozen)
	Artifacts.shown = {}
	main.book.open_section("self", "belt")
	await t.step(20)
	await t.shot("witch-belt.png")
	main.book.close()

extends "res://tests/witch.gd"
## "Three flashes" (v0.127), piece by piece. Whole, with the keys: tests/beacon_play.gd. One part: node tools/godot/test.mjs beacon <part> [es]

const LAMPS := ["island", "table", "crates", "signal", "stairs", "lit", "trap", "alone", "taken", "saved", "sold", "blind", "glass", "village", "mud"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in LAMPS)
	for part in LAMPS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_t_" + part)
	main.world.test_input = {}


func _case(what: String, extra := {}) -> void:
	await _go(93.4, 67.6, extra)
	Beacon.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
func _fell(e: Enemy) -> void: Combat.deal(e, 9999, Color.WHITE, true)
func _say(label: String) -> bool:
	for o in main.dialog._box.options if main.dialog.get("_box") is Dictionary else []:
		if o.label == tr(label):
			o.fn.call()
			return true
	return false


func _t_island() -> void:
	await _case("head")
	await t.step(30)
	t.check(Beacon.ours().size() == 6, "Lisle and five more (%d)" % Beacon.ours().size())
	t.check(Beacon.polite() and Run.fight <= 0, "and nobody is after you")
	for q in [BeaconData.DOOR, BeaconData.MEN[4].at]: t.check(not Run.zone.bad_step(Beacon.sq(q), 12), "%s can be stood on" % str(q))
	for q in BeaconData.MEN: t.check(not Run.zone.bad_step(Beacon.sq(q.at), 12), "so can %s's place" % q.id)
	for q in BeaconData.EVE + [{"id": "you", "at": BeaconData.YOU}, {"id": "abel", "at": BeaconData.ABEL}]:
		t.check(not Run.zone.bad_step(Beacon.sq(q.at), 12), "and the evening's %s" % q.id)
	await t.shot("beacon-quay.png")
	Run.P.position = Beacon.sq([196.6, 71.0])
	await t.step(30)
	await t.shot("beacon-tower.png")
	Run.P.position = Beacon.sq(BeaconData.DOOR)
	await t.step(4)
	t.check(Run.talk_to == "beacon:shut", "the tower is barred (%s)" % Run.talk_to)


func _t_table() -> void:
	await _case("head")
	var l := Beacon.by("lisle")
	Run.P.position = Settle.spot("marsh", "keeper", 3.4, 2.7)
	await t.step(20)
	t.check(Settle.in_house("marsh", Run.P.position) and Settle.in_house("marsh", l.position), "both inside")
	t.check(Run.talk_to == "beacon:lisle", "you can sit down (%s)" % Run.talk_to)
	await t.shot("beacon-table.png")
	await t.tap("interact")
	await t.step(10)
	await t.shot("beacon-lisle.png")
	main.dialog.close()
	var box := BeaconTalk.talk("beacon:lisle", {}, func(): pass, func(): pass)
	t.check(box.options.size() == 3, "three things to say to him")
	box.options[1].fn.call()
	t.check(Beacon._d().offer == BeaconData.SHARE, "and he makes his offer")
	Beacon._d().crates = true
	box = BeaconTalk.talk("beacon:lisle", {}, func(): pass, func(): pass)
	box.options[0].fn.call()
	t.check(Beacon._d().offer == BeaconData.SHARE_MORE, "which goes up if you ask about the irons")
	Run.dialog_next = {}


func _t_crates() -> void:
	await _case("head")
	Run.P.position = Beacon.sq(BeaconData.CRATES) + Vector2(20, -40)
	await t.step(6)
	t.check(Run.talk_to == "beacon:crates", "the crates (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(20)
	t.check(Beacon._d().crates and Beacon.polite(), "irons; and they are still polite")
	await t.shot("beacon-crates.png")


## The alarm: one runs up, lights it, and more come.
func _t_signal() -> void:
	await _case("head")
	Run.P.position = Beacon.sq([199.4, 71.0])
	await t.step(4)
	_strike(Beacon.by("tower"))
	await t.step(4)
	t.check(not Beacon.polite() and Beacon.by("lisle").aggro, "strike one and they are all on you")
	var had := Beacon.ours().size()
	for i in 1500:
		Run.P.hp = Run.P.max
		Run.P.iframes = 1
		await t.step(1)
		if Beacon.w.flash >= 0: break
	t.check(Beacon.w.flash >= 0, "somebody has got to the lamp")
	await t.step(8)
	await t.shot("beacon-flash.png")
	for i in 1500:
		Run.P.hp = Run.P.max
		Run.P.iframes = 1
		await t.step(1)
		if Beacon.ours().size() > had: break
		if i == 500: await t.shot("beacon-barge.png")
	t.check(Beacon.by("crew0") != null and Beacon.by("crew2") != null, "three more land")
	for e in Beacon.ours(): if e.role != "lisle": _fell(e)
	await t.step(6)
	t.check(Beacon.state() == "asked", "not over while Lisle stands")
	var l := Beacon.by("lisle")
	Combat.deal(l, l.hp - l.max * .2, Color.WHITE, true)
	await t.step(6)
	t.check(l.yielded == "asking", "he gives up before he dies (%s)" % l.yielded)
	Bandits.choose(l, BanditData.BIND)
	await t.step(20)
	t.check(Beacon.end() == "out" and Beacon.state() == "tell", "and it is done (%s, %s)" % [Beacon.end(), Beacon.state()])
	t.check(Beacon._d().lisle == "tied", "Lisle is tied (%s)" % Beacon._d().lisle)
	Run.P.position = l.position + Vector2(40, 0)
	await t.step(6)
	t.check(Run.talk_to == "beacon:lisle", "and can be asked (%s)" % Run.talk_to)


func _t_stairs() -> void:
	await _case("fight")
	for i in 900:
		Run.P.hp = Run.P.max
		Run.P.iframes = 1
		await t.step(1)
		if not Beacon.w.up.is_empty(): break
	t.check(not Beacon.w.up.is_empty(), "one is in the tower")
	t.check(Beacon.now() == BeaconWords.STEPS.up, "the Journal says so")
	Run.P.position = Beacon.sq(BeaconData.DOOR) + Vector2(0, 20)
	await t.step(3)
	t.check(Run.talk_to == "beacon:up", "you can go up (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(40)
	t.check(Beacon.w.flash < 0 and Beacon.w.boat.is_empty(), "no flashes, no boat")
	for e in Beacon.ours(): _fell(e)
	await t.step(20)
	t.check(Beacon.end() == "out", "over (%s)" % Beacon.end())


func _t_lit() -> void:
	await _case("light", {"artifacts": {"have": [], "worn": []}})
	Beacon.up()
	await t.step(40)
	t.check(main.front.visible, "up at the lamp")
	await t.shot("beacon-lamp-dark.png")
	main.front.scene.conjure("water")
	await t.step(120)
	await t.shot("beacon-lamp.png")
	t.check(Beacon.el() == "water", "it burns blue")
	main.front.close()
	await t.step(90)
	t.check(Run.mode == "dialog" or main.dialog.visible, "Abel is beside you with something to say")
	await t.shot("beacon-abel.png")
	main.dialog.close()
	Beacon.finish()
	await t.step(5)
	t.check(Beacon.state() == "done" and Artifacts.has("glass"), "it is done, and the glass is yours")
	Run.P.position = Beacon.sq([199.0, 73.0])
	await t.step(60)
	await t.shot("beacon-home.png")


func _t_trap() -> void:
	await _case("quay_trap")
	t.check(Beacon.friends().size() >= 3, "those who owe you: %s" % str(Beacon.friends()))
	t.check(Sight.night and Tide.aboard(), "at night, rowing")
	await t.step(20)
	await t.shot("beacon-row.png")
	for i in 600:
		main.world.test_input = {"move": (Beacon.sq(BeaconData.QUAY) - Run.P.position).normalized()}
		await t.step(1)
		if Beacon.w.ph == "meet": break
	main.world.test_input = {}
	t.check(Beacon.w.ph == "meet", "you land")
	await t.step(100)
	await t.shot("beacon-meet.png")
	main.dialog.close()
	Beacon.spring()
	await t.step(30)
	await t.shot("beacon-trap.png")
	t.check(Beacon.w.pals.size() == Beacon._d().help.size() and Beacon.ours().size() == 5, "they come out of the boats")
	var m: Mate = Beacon.w.pals[0]
	Beacon.died(m)
	t.check(Beacon.fallen(m.id) and ReedNight.lost(m.id), "one of them can die, everywhere")
	for e in Beacon.ours(): _fell(e)
	await t.step(20)
	t.check(Beacon.end() == "trap" and Beacon.state() == "tell", "and it is done (%s)" % Beacon.end())
	var box := BeaconTalk.talk("abel", Quests._npc("abel"), func(): pass, func(): pass)
	t.check(box.text.contains(tr(Quests._npc(m.id).name)), "he says the name: %s" % box.get("text", ""))


func _t_alone() -> void:
	await _case("offer")
	Beacon._d().help = []
	Beacon.evening("trap")
	await t.step(5)
	Tide.w.boats[0].p = Beacon.sq([203.6, 82.0])
	await t.step(5)
	t.check(Beacon.w.ph == "meet", "alone, it can be done too")
	Beacon.spring()
	Run.P.hp = -50
	await t.step(5)
	t.check(Run.mode == "dead", "and lost")
	await t.step(220)
	t.check(Beacon.mode() == "eve" and Beacon.w.how == "trap" and Beacon.rowing(), "then the evening starts again")


func _to_quay() -> void:
	await _case("quay_sell")
	Tide.w.boats[0].p = Beacon.sq([203.6, 82.0])
	await t.step(5)
	Run.talk_now = {}
	main.dialog.close()


func _t_taken() -> void:
	await _to_quay()
	Beacon.w.abel.still_as = "held"
	Beacon.stop()
	for i in 1400:
		Run.P.hp = Run.P.max
		Run.P.iframes = 1
		await t.step(1)
		if i == 200: await t.shot("beacon-taking.png")
		if Beacon.w.has("lost"): break
	t.check(Beacon.w.has("lost"), "do nothing, and they get away with him")
	for e in Beacon.ours(): _fell(e)
	await t.step(20)
	t.check(Beacon.end() == "lost" and Beacon.state() == "done", "lost (%s)" % Beacon.end())
	await t.step(260)
	t.check(Beacon.mode() == "" and ZoneMarks.away("abel"), "the next morning he isn't there")


func _t_saved() -> void:
	await _to_quay()
	Beacon.stop()
	await t.step(60)
	for id in ["left", "right"]: _fell(Beacon.by(id))
	await t.step(5)
	t.check(Beacon.w.taking < 0 and Beacon.w.abel != null, "without those two, he stays")
	for e in Beacon.ours(): _fell(e)
	await t.step(20)
	t.check(Beacon.end() == "out" and Beacon.state() == "tell", "and it ends as if you had never")


func _t_sold() -> void:
	await _to_quay()
	var c := Purse.coins()
	Beacon.sold()
	await t.step(10)
	t.check(Beacon.end() == "sold" and Purse.coins() == c + BeaconData.SHARE_MORE and Artifacts.has("blind"), "paid, and the lantern")
	t.check(ZoneMarks.away("abel"), "Abel is gone")
	t.check(not BeaconTalk.talk("sanna", Quests._npc("sanna"), func(): pass, func(): pass).is_empty(), "Sanna asks")
	Run.P.position = Beacon.sq([199.4, 71.0])
	await t.step(5)
	t.check(Beacon.ours().size() == 6 and Beacon.polite(), "they are still there, and still polite")
	Beacon.fight()
	for e in Beacon.ours(): _fell(e)
	await t.step(20)
	t.check(Beacon._d().later, "you can throw them out after all")
	Run.P.position = Beacon.sq(BeaconData.DOOR)
	await t.step(5)
	t.check(Run.talk_to == "beacon:light", "and light it yourself (%s)" % Run.talk_to)


func _t_blind() -> void:
	await _go(60, 60, {"artifacts": {"have": ["blind"], "worn": ["blind"]}})
	var e: Enemy = Enemy.make("bandit", Run.P.position + Vector2(300, 0), 3, "normal")
	main.world.add_creature(e)
	Sight.give(e, PI)
	var before := Sight.sees(e, Run.P.position)
	Hearth.conjure({"do": "campfire", "p": Run.P.position + Vector2(80, 0)})
	await t.tap("belt")
	await t.step(30)
	t.check(Artifacts.dark() and Hearth.camp.is_empty(), "it's lit, and your fire is out")
	t.check(before > 0 and Sight.sees(e, Run.P.position) == 0.0, "he saw you, and now he doesn't (%s)" % before)
	await t.shot("beacon-blind.png")
	await t.tap("belt")
	await t.step(5)
	t.check(not Artifacts.dark(), "and off")


func _t_glass() -> void:
	await _go(60, 60, {"artifacts": {"have": ["glass"], "worn": ["glass"]}})
	await t.tap("belt")
	t.check(Artifacts.looking.is_empty(), "no fire yet, nothing to see")
	var fire := Run.P.position + Vector2(60, 0)
	Hearth.conjure({"do": "campfire", "p": fire})
	main.world.enter_zone("quarry", Vector2(90, 150) * 48)
	await t.step(10)
	Run.fight = 0.0
	var was := Run.P.position
	await t.tap("belt")
	t.check(not Artifacts.looking.is_empty(), "you look through it")
	await t.step(40)
	await t.shot("beacon-glass.png")
	await t.step(80)
	t.check(Run.zone.id == "marsh" and Run.P.position.distance_to(fire) < 120 and not Rest.ash.is_empty() and not Rest.on(), "by the ash of your fire, standing")
	for e in Run.E: e.hp = 0
	await t.step(10)
	Run.fight = 0.0
	await t.tap("belt")
	await t.step(120)
	t.check(Run.zone.id == "quarry" and Run.P.position.distance_to(was) < 90, "and back (%s)" % Run.zone.id)
	main.book.open_section("self", "belt")
	await t.step(20)
	await t.shot("beacon-belt.png")
	main.book.close()


func _t_mud() -> void:
	await _case("door")
	Tide.set_high(false)
	Beacon.w.world.enter_zone("marsh", Beacon.sq([142.6, 88.6]))
	await t.step(10)
	var es: Array = Run.E.filter(func(e): return e.has_meta("mud"))
	t.check(es.size() == 5, "five wisps on the mud (%d)" % es.size())
	Hearth.conjure({"do": "wisp", "p": Beacon.sq([150.6, 80.4])})
	await t.step(300)
	t.check(es.all(func(e): return not e.aggro), "they leave you alone")
	t.check(es.filter(func(e): return e.position.distance_to(Hearth.wisp.p) < 170).size() >= 3, "and go to your light")
	Run.P.position = Beacon.sq([147.4, 83.0])
	await t.step(30)
	t.check(not Tide.deep(Run.zone, Run.P.position), "and the mud holds you")
	await t.shot("beacon-mud.png")


func _t_village() -> void:
	await _case("lit")
	Run.P.position = Vector2(116, 75.5) * 48
	await t.step(60)
	await t.shot("beacon-ship.png")
	t.check(Run.people.abel.at.distance_to(Beacon.sq(BeaconData.AT_HOME)) < 60, "Abel lives in his lighthouse")
	t.check(not Tide.floats(Beacon.sq(BeaconData.SHIP), Tide.level()), "no boat goes through the ship")
	for id in ["sanna", "wystan", "tilde", "perkin", "gil", "corbin"]:
		var n := 0
		for i in 12: if not BeaconTalk._after(id, Quests._npc(id), func(): pass).is_empty(): n += 1
		t.check(n > 0, "%s has something to say of it" % id)
	Run.P.position = Beacon.sq([150, 77])
	await t.step(60)
	await t.shot("beacon-beam.png")

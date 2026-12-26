extends RefCounted
## "The door from inside" (v0.138), piece by piece. One part: node tools/godot/test.mjs porter <part> [es]. Played whole: porter_play.

const PIECES := ["asks", "kneels", "leash", "early", "piece", "sits", "sold", "wheel", "blocked", "dig", "river", "tunnel", "keeper", "after", "goats", "counts"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES)
	for part in PIECES:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_k_" + part)
	main.world.test_input = {}


func _put(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Porter.rehearse(main.world, what)
	await _still()


func _still(all := false) -> void:
	await t.step(8)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for e in Run.E.duplicate(): if e.trouble == "" and (all or not Porter.is_it(e)): e.no_death = true; e.hp = 0
	await t.step(4)
	Run.fight = 0


func _go(q: Vector2) -> void:
	Run.P.position = q
	await t.step(4)
	Run.fight = 0
	await t.step(1)


func _guard() -> Enemy:
	for e in Run.E: if Porter.is_it(e) and e.hp > 0: return e
	return null
func _box(who := "aldous") -> Dictionary: return Quests.talk(who, func(): pass, func(): pass)
## Through a talk by its buttons.
func _say(who: String, labels: Array) -> String:
	var b := _box(who)
	for l in labels:
		var o: Array = b.options.filter(func(x): return x.label.begins_with(tr(l).get_slice("  (", 0)))
		t.check(not o.is_empty(), "%s offers '%s' (%s)" % [who, l, b.options.map(func(x): return x.label)])
		if o.is_empty(): return ""
		Run.dialog_next = {}
		o[0].fn.call()
		b = Run.dialog_next
		Run.dialog_next = {}
	return b.get("text", "")
func _hold(secs: float) -> void:
	await _press_down()
	await t.step(int(secs * 60))
	Input.action_release("interact")
	await t.step(2)
func _press_down() -> void:
	Input.action_press("interact")
	Porter.use(Run.talk_to)
	await t.step(1)


func _k_asks() -> void:
	await _put("with")
	t.check(Porter.state() == "", "nobody has asked you anything")
	await _say("aldous", [PorterWords.Q_FORGE, PorterWords.Q_ON, PorterWords.Q_COME])
	t.check(Porter.state() == "asked" and Save.d.quests.wheel.state == "active", "he wants to be the one to tell it")
	t.check(Porter.comes() and Porter.home("aldous") == Porter.sq(PorterData.WAITS), "and goes up there")
	print("      ", Porter.now())


func _k_kneels() -> void:
	await _put("alone")
	Smoke._d().out = true
	await _go(Porter.sq([205, 79]))
	Run.P.max = 99999.0
	Run.P.hp = 99999.0
	var g := _guard()
	t.check(g != null, "it is in front of the door")
	g.aggro = true
	await t.step(30)
	await t.shot("porter-fight.png")
	Combat.deal(g, g.max * 5, Color.WHITE, true)
	await t.step(4)
	t.check(is_instance_valid(g) and g.hp > 0 and g.yielded == "kneels", "whatever you throw at it, it doesn't break: it kneels")
	t.check(Porter.how() == "", "it isn't settled until he gets there")
	await t.step(200)
	await t.shot("porter-kneels.png")
	var i := 0
	while Porter.w.kneel.size() > 0 and i < 40:
		i += 1
		await t.step(60)
	t.check(Porter.how() == "kneels" and _guard() == null, "he tells it, and it steps aside (%d s)" % i)
	t.check(Run.boss_down.get("warden", false), "it counts as beaten")
	await _go(Porter.sq([219, 77]))
	await t.step(60)
	await t.shot("porter-keeper.png")
	t.check(_box().text == tr(PorterWords.C_AFTER), "he has something to say about it")
	await _say("aldous", [PorterWords.Q_WHY, PorterWords.Q_ON, PorterWords.Q_GO])
	t.check(Porter._d().told, "and says where the wheel is")
	main.world.enter_zone("cinder", Porter.sq([205, 79]))
	await _still()
	t.check(_guard() == null, "it doesn't come back to fight")


func _k_leash() -> void:
	await _put("alone")
	await _go(Porter.sq([207, 79]))
	var g := _guard()
	g.aggro = true
	g.hp = g.max * .5
	await t.step(60)
	Run.P.position = Porter.sq([196, 70])
	await t.step(20)
	t.check(not g.aggro, "it doesn't leave its door")
	await t.step(400)
	t.check(g.position.distance_to(Porter.sq(PorterData.POST)) < 70 and g.hp > g.max * .5, "it goes back, and mends")


func _k_early() -> void:
	await _put("alone")
	Save.d.spill.end = ""
	Save.d.porter = {}
	Smoke._d().out = true
	var g := _guard()
	t.check(not Porter.comes(), "before the great night he doesn't come")
	g.hp = 1.0
	Combat.deal(g, 50, Color.WHITE, true)
	await t.step(6)
	t.check(Porter.how() == "broken", "and it breaks")


func _k_piece() -> void:
	await _put("alone")
	print("      ", Porter.now())
	var g := _guard()
	g.hp = 1.0
	Combat.deal(g, 50, Color.WHITE, true)
	await t.step(6)
	await _still()
	t.check(Porter.how() == "broken" and Porter.wants_piece(), "without him, it breaks")
	print("      ", Porter.now())
	await _go(Porter.scrap() + Vector2(40, 50))
	t.check(Run.talk_to == "porter:piece", "you can take a piece (%s)" % Run.talk_to)
	await t.shot("porter-scrap.png")
	await t.tap("interact")
	t.check(Porter._d().piece == "got", "you have it")
	print("      ", Porter.now())
	main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
	await _still()
	await _say("aldous", [PorterWords.Q_PIECE, PorterWords.Q_ON, PorterWords.Q_WHY, PorterWords.Q_ON, PorterWords.Q_GO])
	t.check(Porter._d().piece == "given" and Porter._d().told, "he puts it by the stove, and speaks of the wheel")
	print("      ", Porter.now())


func _k_sits() -> void:
	await _put("sits")
	Save.d.porter.state = ""
	Save.d.quests.erase("wheel")
	await t.step(200)
	t.check(Run.people.aldous.at.distance_to(Porter.scrap()) < 90, "he sits by what is left of it (%d)" % Run.people.aldous.at.distance_to(Porter.scrap()))
	await _go(Porter.scrap() + Vector2(-150, 60))
	await t.shot("porter-sits.png")
	var said := await _say("aldous", [PorterWords.Q_FORGE])
	t.check(said == tr(PorterWords.A_FORGE_BROKEN), "and doesn't scold you")


func _k_sold() -> void:
	await _put("wheel")
	Save.d.spill.deal = true
	Save.d.spill.drained = false
	Save.d.porter = {"how": "broken"}
	Save.d.quests.erase("wheel")
	await _go(Porter.sq(PorterData.WHEEL) + Vector2(60, 0))
	await _hold(3.0)
	t.check(Porter._d().tried and not Porter.cold() and Porter.state() == "", "after what Bryn wanted it never turns, and there's nobody to ask")


func _k_wheel() -> void:
	await _put("wheel")
	await _go(Porter.sq(PorterData.WHEEL) + Vector2(64, 0))
	t.check(Run.talk_to == "porter:wheel", "the wheel is there (%s)" % Run.talk_to)
	await t.shot("porter-hall.png")
	await _hold(1.5)
	t.check(Porter._d().turns == 0 and Porter.w.k > 0, "half a turn")
	await t.step(120)
	t.check(Porter.w.k == 0, "let go, it runs back")
	await _hold(5.4)
	t.check(Porter._d().turns == 2, "two turns (%d)" % Porter._d().turns)
	t.check(Run.E.any(func(e): return e.aggro and e.hp > 0), "and something comes up out of the pit")
	await _still(true)
	await _go(Porter.sq(PorterData.WHEEL) + Vector2(64, 0))
	await _press_down()
	await t.step(400)
	await t.shot("porter-turning.png")
	await t.step(120)
	Input.action_release("interact")
	t.check(Porter.cold() and Save.d.quests.wheel.state == "ready", "five, and it shuts")
	await t.step(100)
	await t.shot("porter-shut.png")
	print("      ", Porter.now())


func _k_blocked() -> void:
	await _put("blocked")
	await _go(Porter.sq(PorterData.WHEEL) + Vector2(64, 0))
	await _hold(3.0)
	t.check(Porter._d().tried and Porter._d().turns == 0, "it gives a hand and pushes back")
	print("      ", Porter.now())
	main.world.enter_zone("cinder", Porter.sq([205, 79]))
	await _still()
	await _say("aldous", [PorterWords.Q_ON, PorterWords.Q_DIG])
	t.check(Porter._d().dig == "on" and Porter.w.crew.size() >= 3, "they go up with bars (%d)" % Porter.w.crew.size())


func _k_dig() -> void:
	await _put("dig")
	await _go(Porter.sq(PorterData.LEVER) + Vector2(0, 30))
	t.check(Porter.w.crew.size() == 3, "three of them (%s)" % str(Porter.w.crew.map(func(m): return m.id)))
	await t.step(120)
	await t.shot("porter-dig.png")
	var k: float = Porter.w.dig.k
	t.check(k > .01, "it moves (%.3f)" % k)
	await _go(Porter.sq(PorterData.LEVER) + Vector2(0, 30))
	t.check(Run.talk_to == "porter:lever", "there's a place for you (%s)" % Run.talk_to)
	await _hold(2.0)
	t.check(Porter.w.dig.k - k > .028, "with you it goes faster (%.3f)" % (Porter.w.dig.k - k))
	Combat.hit_enemy(Porter.w.stands[0], 20, "water", Rules.mods_for("water", "orb"), {"form": "orb"})
	t.check(Porter.w.dig.cool > 4, "and cool, more")
	await t.step(600)
	t.check(Run.E.any(func(e): return e.trouble == "" and e.hp > 0), "something wakes under it")
	await _still(true)
	print("      ", Porter.now())
	Porter.w.dig.k = .995
	await t.step(60)
	t.check(Porter.drained() and Porter._d().dig == "done", "the long stone goes over")
	await t.step(200)
	await t.shot("porter-dug.png")
	print("      ", Porter.now())


func _k_river() -> void:
	await _put("cold")
	t.check(not Run.zone.in_lava(Porter.sq([178, 60])) and not Run.zone.in_lava(Porter.sq([166, 99])), "nothing burns in the river nor the lake")
	t.check(Crossing.all.is_empty(), "nor is there anything to cross")
	await _go(Porter.sq([176, 62]))
	await t.step(20)
	await t.shot("porter-river.png")
	Run.P.position = Porter.sq([184, 58])
	main.world.test_input = {"move": Vector2.LEFT, "run": true}
	await t.step(260)
	main.world.test_input = {}
	t.check(Run.P.position.x < 173 * 48, "you walk across (%d)" % (Run.P.position.x / 48))
	await _go(Porter.sq([128, 69.6]))
	await t.step(10)
	t.check(Run.talk_to == "porter:house", "a house dug out (%s)" % Run.talk_to)
	await t.shot("porter-house.png")
	await _go(Porter.sq([54, 59]))
	await t.shot("porter-stake.png")


func _k_tunnel() -> void:
	await _put("cold")
	await _go(Porter.sq(PorterData.EAST) + Vector2(0, 60))
	await t.step(10)
	await t.shot("porter-mouth-e.png")
	t.check(Run.talk_to == "porter:down:e", "a way down (%s)" % Run.talk_to)
	await t.tap("interact")
	await _still(true)
	t.check(Run.zone.id == "tube", "the empty tunnel")
	await t.shot("porter-tube.png")
	for k in PorterData.LOOKS:
		await _go(Porter.sq(PorterData.LOOKS[k]) + Vector2(0, 40))
		t.check((Run.talk_to == "porter:see:" + k) or Run.talk_to == "vale:crack", "you can look at %s (%s)" % [k, Run.talk_to])
		await t.shot("porter-see-%s.png" % k)
	await _still(true)
	Run.P.position = Porter.sq(PorterData.TUBE_IN.e)
	var from := Run.time
	for q in [[45, 18.6], [35, 15], [25, 18], [15, 13.6], [6.4, 17]]:
		var i := 0
		while Run.P.position.distance_to(Porter.sq(q)) > 40 and i < 400:
			main.world.test_input = {"move": (Porter.sq(q) - Run.P.position).normalized(), "run": true}
			i += 1
			await t.step(1)
	main.world.test_input = {}
	await _still(true)
	await _go(Porter.sq(PorterData.UP_W) + Vector2(40, 30))
	Run.fight = 0
	await t.step(2)
	t.check(Run.talk_to == "porter:up:w", "you walk it from end to end in %.0f s (%s)" % [Run.time - from, Run.talk_to])
	await t.tap("interact")
	await _still()
	t.check(Run.zone.id == "cinder" and Run.P.position.distance_to(Porter.sq(PorterData.WEST)) < 90, "and come out by the farm")
	await t.shot("porter-mouth-w.png")


func _k_keeper() -> void:
	await _put("cold")
	await _go(Porter.sq(PorterData.ASIDE) + Vector2(-60, 40))
	t.check(Run.talk_to == "porter:knock", "you can knock on it (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.shot("porter-knock.png")
	var e := Enemy.make("imp", Porter.sq(PorterData.ASIDE) + Vector2(-150, 0), 3, "normal")
	main.world.add_creature(e)
	await t.step(50)
	t.check(e.position.distance_to(Porter.sq(PorterData.ASIDE)) > 190, "nothing comes near its door (%d)" % e.position.distance_to(Porter.sq(PorterData.ASIDE)))


func _k_after() -> void:
	await _put("cold")
	for id in PorterWords.AFTER:
		var s: String = _box(id).get("text", "")
		t.check(s == tr(PorterWords.AFTER[id][0]), "%s speaks of it (%s)" % [id, s.left(40)])
	await _say("aldous", [PorterWords.Q_ON, PorterWords.Q_TAKE])
	t.check(Porter.state() == "done" and Save.d.quests.wheel.state == "done", "he pays, at the end of the day")
	print("      ", _box().text)


func _k_goats() -> void:
	await _put("wheel")
	Save.d.herd = {}
	Porter._shuts()
	main.world.enter_zone("cinder", Vector2(82, 28) * 48)
	await _still()
	t.check(Herd.state() == "done" and Herd.w.goats.size() == 6, "they walked off that rock by themselves")
	for i in 12: _box("tansy")
	t.check(Run.zone != null, "and Tansy can speak of it")


func _k_counts() -> void:
	await _put("cold")
	for q in WorldData.QUESTS: if q.goal.kind == "boss" and q.goal.enemy is Array: Save.d.quests[q.id] = {"state": "active", "n": 0}
	main.world.enter_zone("cinder", Porter.sq([205, 79]))
	await _still()
	t.check(Save.d.quests.q2.state == "ready" and Save.d.quests.q4.got.has("warden"), "it counts for Tobin, though he asks later")
	Save.d.witch = {"state": "done", "end": "ally"}
	Save.d.colossus = {"state": "done"}
	main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(4)
	t.check(Save.d.quests.q4.got.has("witch") and Save.d.quests.q4.got.has("colossus"), "and so do the Rime Witch and the Colossus (%s)" % str(Save.d.quests.q4.got))

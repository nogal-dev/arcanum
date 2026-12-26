extends "res://tests/flow.gd"
## "The goats on the rock" (v0.134), piece by piece. One part: node tools/godot/test.mjs herd <part> [es]. Played whole: camp_play.

const PIECES_HE := ["begins", "site", "obsidian", "glass", "ice", "plank", "old", "sinks", "ends", "leaves", "lone", "talks", "pics"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES_HE)
	for part in PIECES_HE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_h_" + part)
	main.world.test_input = {}


func _hat(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Herd.rehearse(main.world, what)
	await _quiet()


func _quiet() -> void:
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for e in Run.E.duplicate(): if e.trouble == "": e.hp = 0


## A way of this kind, from the east bank, formed.
func _make(as_: String, secs := 0.0) -> Dictionary:
	var c := Herd.ring()
	var p := c.nearest(Vector2(200, 91) * 48)
	var x := {"as": as_, "p": p, "n": (p - Vector2(200, 91) * 48).normalized(), "k": .99, "until": Save.d.played + secs if secs > 0 else 0.0, "going": false, "told": false}
	c.list.append(x)
	await t.step(8)
	return x


func _till(f: Callable, secs: float) -> bool:
	for i in int(secs * 10):
		if f.call(): return true
		Run.P.hp = Run.P.max
		await t.step(6)
	return f.call()


func _h_begins() -> void:
	await _hat("camp")
	t.check(Herd.state() == "", "far away, nothing begins")
	Run.P.position = Vector2(199.6, 81.6) * 48
	await t.step(20)
	t.check(Herd.state() == "runs" and Save.d.quests.herd.state == "active", "seeing the rock, it begins")
	t.check(Run.people.joss.at.distance_to(Herd.sq(HerdData.JOSS)) < 60, "Joss is on the rock")
	t.check(Herd.w.goats.size() == 6 and Herd.w.kid.rock != null, "six goats and a kid")
	await t.shot("herd-begins.png")


func _h_site() -> void:
	await _hat("rock")
	t.check(Crossing.all.size() == 2, "two places to cross in this zone")
	Run.P.position = Vector2(198.6, 88.2) * 48
	await t.step(10)
	t.check(Crossing.live.site.id == "goatring", "by the ring, the ring answers")
	var a := Crossing.answers("water", "create")
	t.check(not a.is_empty() and not a.has("none"), "water has something to do there")
	Crossing.conjure("water", "create", a)
	t.check(await _till(func(): return not Herd._way().is_empty(), 6), "and a way forms")
	var e := Herd._ends(Herd._way())
	t.check(Herd._on_rock(e[0]) and not Herd._on_rock(e[1]), "from the bank to the rock")
	Run.P.position = e[1]
	main.world.test_input = {"move": (e[0] - e[1]).normalized()}
	await t.step(70)
	t.check(Herd._on_rock(Run.P.position), "you walk across")
	t.check(Run.P.hp > Run.P.max * .9, "without burning")
	main.world.test_input = {}
	Run.P.position = Vector2(180, 74) * 48
	await t.step(10)
	t.check(Crossing.live.site.id == "cinderflow", "by the river, the river does")


func _h_obsidian() -> void:
	await _hat("rock")
	await _make("obsidian")
	t.check(await _till(func(): return Herd.out() == 5, 30), "five cross by themselves (%d)" % Herd.out())
	await _till(func(): return not Herd._joss_on(), 12)
	t.check(not Herd._joss_on(), "and Joss after them")
	t.check(Herd.w.told.has("stays") and Herd.w.goats[5].st == "rock", "the old one stays")
	await t.shot("herd-stays.png")


func _h_glass() -> void:
	await _hat("rock")
	var x := await _make("glass")
	t.check(await _till(func(): return Herd.w.goats.any(func(g): return g.st == "mid"), 14), "on glass, one slips and stops")
	await t.step(120)
	t.check(Herd.out() == 0, "and doesn't go on by itself")
	var g: Dictionary = Herd.w.goats.filter(func(q): return q.st == "mid")[0]
	for i in 60:
		if g.st != "mid": break
		var u: Vector2 = (g.way[0] - g.p).normalized()
		Run.P.position = g.p - u * 36
		await t.step(4)
	t.check(await _till(func(): return Herd.out() == 1, 5), "pushed, it is out")
	t.check(x.k >= 1, "the glass holds")


func _h_ice() -> void:
	await _hat("rock")
	await _make("icecrust", 20.0)
	await _till(func(): return Herd.out() >= 2 and Herd.w.told.has("balks"), 16)
	t.check(Herd.out() == 2, "on frost two cross (%d)" % Herd.out())
	t.check(Herd.w.told.has("balks"), "and the rest won't")
	await _make("icecrust", 20.0)
	await t.step(200)
	t.check(Herd.out() == 2, "nor on another")


func _h_plank() -> void:
	await _hat("rock")
	var way: Vector2 = Herd.w.plank.n
	Run.P.position = Herd.w.plank.p - way * (HerdData.LONG + 34)
	await t.step(6)
	t.check(Run.talk_to == "grip", "the walkway can be pushed")
	await t.shot("herd-plank.png")
	Grip.press()
	main.world.test_input = {"move": way}
	t.check(await _till(func(): return Herd._d().plank, 16), "until it drops onto the rock")
	main.world.test_input = {}
	await t.step(10)
	t.check(not Herd._way().is_empty() and Herd._way()["as"] == "gangway", "and it is a way")
	t.check(await _till(func(): return Herd.out() == 5, 30), "the goats use it")
	await t.shot("herd-plank2.png")


func _h_old() -> void:
	await _hat("old")
	t.check(Herd.out() == 5, "five are out")
	var k: Dictionary = Herd.w.kid.rock
	Run.P.position = k.p + Vector2(34, 0)
	await t.step(5)
	t.check(Run.talk_to == "grip", "the kid can be picked up")
	Grip.press()
	await t.step(10)
	t.check(Herd.w.goats[5].st == "after", "she comes behind")
	t.check(Herd.w.told.has("sinks"), "and the way begins to go")
	await t.shot("herd-kid.png")
	var e := Herd._ends(Herd._way())
	for p in [e[0], e[1], Herd.sq(HerdData.GATHER)]:
		for i in 90:
			if Run.P.position.distance_to(p) < 14: break
			main.world.test_input = {"move": (p - Run.P.position).normalized()}
			await t.step(4)
	main.world.test_input = {}
	t.check(Herd._d().kid, "the kid is out")
	t.check(await _till(func(): return Herd.state() == "back", 10), "and she is too")
	t.check(Herd.end() == "all", "all of them")
	await t.step(30)
	await t.shot("herd-all.png")


func _h_sinks() -> void:
	await _hat("old")
	Run.P.position = Herd.w.kid.rock.p + Vector2(34, 0)
	await t.step(5)
	Grip.press()
	await t.step(6)
	for i in 12:
		Herd.w.clock += 5
		for x in Herd.ring().list: x.until = maxf(.01, x.until - 5)
		await t.step(20)
	t.check(Herd._way().is_empty(), "the way has gone")
	t.check(await _till(func(): return Herd.state() == "back", 20), "and the rock after it")
	t.check(Herd.end() == "some" and not Herd._d().kid, "the old one and the kid with it")
	t.check(not Grip.carrying(), "nothing in your arms")
	await t.shot("herd-gone.png")


func _h_ends() -> void:
	await _hat("rock")
	Herd.w.clock = HerdData.CLOCK - 4
	await _till(func(): return Herd.state() == "back", 25)
	t.check(Herd.end() == "joss" and Herd._d().burnt, "with nothing to walk on, only Joss, who jumps")
	t.check(not Herd._joss_on(), "and he is out")
	for e in ["all", "some", "joss"]:
		await _hat(e)
		var n: int = {"all": 6, "some": 3, "joss": 0}[e]
		t.check(Herd.w.goats.size() == n, "%s: %d goats in the pen" % [e, n])
		Run.P.position = Vector2(3890, 1290)
		Run.fight = 0.0
		await t.step(6)
		t.check(Run.talk_to == "tansy", "Tansy")
		var xp = Save.d.quests.herd.state
		Herd.thanks()
		t.check(xp == "active" and Save.d.quests.herd.state == "done" and Herd.state() == "done", "thanked, it is done")
		Run.P.position = Herd.sq(HerdData.PEN) + Vector2(190, 60)
		await t.step(50)
		await t.shot("herd-pen-%s.png" % e)
		if e == "all":
			Run.P.position = Vector2(100, 40) * 48
			t.check(await _till(func(): return Herd.w.kid.p.distance_to(Run.P.position) < 90, 14), "the kid comes with you")


func _h_leaves() -> void:
	await _hat("rock")
	main.world.enter_zone("hub", Vector2(1500, 1500))
	await t.step(5)
	main.world.enter_zone("cinder", Vector2(4060, 1560))
	await t.step(5)
	t.check(Herd.state() == "asked" and Herd.w.goats.size() == 6, "leave before there is a way, and they are still there")
	Run.P.position = Vector2(199.6, 81.6) * 48
	await t.step(10)
	await _make("obsidian")
	await _till(func(): return Herd.out() >= 2, 20)
	var n := Herd.out()
	main.world.enter_zone("hub", Vector2(1500, 1500))
	await t.step(5)
	main.world.enter_zone("cinder", Vector2(4060, 1560))
	await t.step(5)
	t.check(Herd.state() == "back" and Herd.end() == "some" and Herd.w.goats.size() == n, "leave halfway, and those are the ones (%d)" % n)


func _h_lone() -> void:
	await _hat("rock")
	Run.P.position = Herd.sq(HerdData.ROCK) + Vector2(50, 20)
	Herd.w.clock = HerdData.CLOCK - 1
	await _till(func(): return Herd.state() == "back", 25)
	await t.step(420)
	t.check(Herd.burns(Run.zone, Run.P.position), "stay on it, and it burns")


func _h_talks() -> void:
	for q in ["camp", "rock", "old", "all", "some", "joss"]:
		await _hat(q)
		for id in ["tansy", "joss"]: t.check(not CampTalk.talk(id, Quests._npc(id), func(): pass, func(): pass).is_empty(), "%s: %s" % [q, id])


func _h_pics() -> void:
	await _hat("rock")
	main.world.camera.zoom = Vector2(.7, .7)
	Run.P.position = Vector2(197.8, 88.6) * 48
	Herd.w.clock = 200.0
	await _make("slabs", 90.0)
	await t.step(150)
	await t.shot("herd-cross.png")
	main.world.camera.zoom = Vector2.ONE

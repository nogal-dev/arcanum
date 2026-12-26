extends RefCounted
## "The wall" and "The pasture" (v0.136), piece by piece. node tools/godot/test.mjs favour <part ...>
var t
var main
const PARTS := ["asks", "magic", "tread", "hand", "tell", "grass", "wind", "night", "dog", "refuse", "work", "leave", "hay", "gather", "quarrel", "lines", "looks", "places"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	main.world.test_input = {}


func _at(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	for k in ["favour", "smoke"]: Save.d.erase(k)
	Favour.rehearse(main.world, what)
	await t.step(20)


func _box(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
## Say something by its words, and get the next box.
func _choose(box: Dictionary, label: String) -> Dictionary:
	for o in box.options:
		if o.label.begins_with(tr(label).get_slice("{", 0)):
			Run.dialog_next = {}
			o.fn.call()
			var n := Run.dialog_next
			Run.dialog_next = {}
			return n
	t.check(false, "nobody lets you say \"%s\" (%s)" % [label, box.options.map(func(o): return o.label)])
	return {}


func _strike(what: String, el: String, n := 1) -> void:
	for e in Run.E:
		if e.trouble == what:
			for k in n:
				Combat.hit_enemy(e, 5.0, el, {"form": "orb"})
				await t.step(10)


func _foes_gone() -> void:
	for e in Run.E: if e.has_meta("favour"): e.no_death = true; e.hp = 0
	await t.step(3)


func _asks() -> void:
	await _at("wall")
	var W := FavourWords
	t.check(Favour.offers("wall") and Favour.offers("pasture"), "both have something to ask")
	Run.fight = 0
	var b := _box("wenna")
	b = _choose(b, W.Q_ON)
	b = _choose(b, W.Q_HOW)
	t.check(b.text == tr(W.WALL_HOW), "Wenna says who would know")
	_choose(b, W.Q_WALL)
	t.check(Favour.pick() == "wall" and Save.d.quests.wallwork.state == "active", "you take the wall")
	t.check(not Favour.offers("pasture"), "and the other favour goes")
	b = _box("tansy")
	t.check(b.options.any(func(o): return o.label == tr(W.Q_ASK_WALL)), "but Tansy can be asked for help")


func _magic() -> void:
	await _at("string")
	await _strike("favour-part0", "fire", 4)
	t.check(Favour._d().parts[0][0] == 0, "fire raises nothing")
	await _strike("favour-part0", "earth", 4)
	t.check(Favour._d().parts[0][0] >= 1, "earth raises a stretch (%.2f)" % Favour._d().parts[0][0])
	Favour.conjure("steel", "create", 1)
	Favour.conjure("frost", "create", 2)
	await t.step(10)
	t.check(Favour._foes().size() == 3, "with two up, they come (%d)" % Favour._foes().size())
	await _foes_gone()
	for i in [3, 4]: Favour.conjure("sand", "create", i)
	await t.step(6)
	await _foes_gone()
	for i in 6: Favour.conjure("earth", "create", i)
	await t.step(6)
	await _foes_gone()
	await t.step(6)
	t.check(Favour.state() == "tell" and Favour.wall() == "magic", "all six: it's up (%s, %s)" % [Favour.state(), Favour._d().parts])
	Run.P.position = Favour.sq([42, 50])
	await t.step(10)
	t.check(Favour.w.body != null, "and it stands in the way")


func _tread() -> void:
	await _at("string")
	Run.P.position = Favour.sq([40, 57])
	Favour.conjure("sand", "create", 0)
	Favour.conjure("steel", "create", 3)
	await t.step(5)
	var low := [1.0, 1.0]
	for i in 260:
		await t.step(4)
		low = [minf(low[0], Favour._d().parts[0][0]), minf(low[1], Favour._d().parts[3][0])]
	print("      · " + "sand is left at %.2f, steel at %.2f; %d still about" % [low[0], low[1], Favour._foes().size()])
	print("      %s" % [Favour._d().parts])
	t.check(low[0] < .9 and low[1] > low[0], "they tread it down, the sand most")
	t.check(Favour._foes().is_empty(), "and go on their way")


func _hand() -> void:
	await _at("string")
	Run.P.position = Favour.sq(FavourData.HEAP) + Vector2(0, 60)
	await t.step(6)
	t.check(Run.talk_to == "favour:stone", "the heap (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(6)
	t.check(Grip.carrying(), "a stone in your arms")
	Run.P.position = Favour.part(2) + Vector2(-40, 0)
	await t.step(6)
	await t.tap("interact")
	t.check(not Grip.carrying() and Favour._d().parts[2][0] == .5, "half a stretch")
	t.check(Favour.w.help.size() == 2, "Wat and Nell come")
	var secs := 0.0
	while Favour.state() == "do" and secs < 90:
		await _foes_gone()
		await t.step(27)
		secs += .5
		if int(secs * 2) == 30: await t.shot("favour-hand.png")
	print("      · " + "the two of them alone take %.0f s" % secs)
	t.check(Favour.wall() == "hand", "and it goes up by hand")


func _tell() -> void:
	await _at("up")
	Favour._d().state = "tell"
	Save.d.quests.wallwork.state = "ready"
	var b := _box("wenna")
	_choose(b, FavourWords.Q_TAKE)
	t.check(Favour.state() == "done" and Save.d.quests.wallwork.state == "done", "Wenna thanks you, and it's over")


func _grass() -> void:
	await _at("grass")
	t.check(Favour.w.goats.size() == 6 and Herd.w.goats.is_empty(), "the goats are on the last of the green")
	await t.step(30)
	await t.shot("favour-grass.png")
	for i in 6: Favour.conjure("plant" if i % 2 else "water", "create", i)
	t.check(Favour.w.grass.all(func(g): return g.ash <= 0), "all of it clean")
	await t.step(200)
	await t.shot("favour-grass2.png")
	for i in 60:
		if Favour.state() == "tell": break
		await t.step(10)
	t.check(Favour.how() == "washed", "they eat")
	_choose(_box("tansy"), FavourWords.Q_TAKE)
	t.check(Save.d.quests.pasture.state == "done", "and Tansy says four days")


func _wind() -> void:
	await _at("grass")
	Favour.conjure("water", "create", 0)
	Favour.w.grass[1].ash = .1
	Favour.conjure("wind", "create", 0)
	t.check(Favour.w.grass[1].ash < .2, "nothing to blow from clean grass")
	Favour.w.grass[2].ash = 1.0
	Favour.w.grass[3].ash = 0.0
	Favour.conjure("wind", "create", 2)
	t.check(Favour.w.grass[2].ash <= 0 and Favour.w.grass[3].ash > .5, "the wind takes it to the next bit")


func _night() -> void:
	await _at("night")
	t.check(Sight.night and Favour.w.goats.size() == 6, "at night, with the goats")
	t.check(Run.E.all(func(e): return e.trouble != ""), "and nothing else about")
	t.check(ZoneMarks.away("wenna"), "everybody's in bed")
	await t.step(20)
	await t.shot("favour-night.png")
	await _lead(false)
	t.check(Favour.how() == "night" and not Favour._d().caught, "they eat, and the dog sleeps on (%s)" % Favour.how())
	t.check(Favour.cold(), "the farm won't speak to you")
	t.check(_box("wenna").text in FavourWords.COLD.wenna.map(func(s): return tr(s)), "Wenna neither")
	_choose(_box("tansy"), FavourWords.Q_TAKE)
	Run.P.position = Favour.sq([33, 52])
	await t.step(10)
	await t.shot("favour-eaten.png")


## Along the way round the north end, stopping whenever he stirs.
func _lead(run_: bool) -> void:
	var way := [[62, 36], [54, 32], [45.4, 31.4], [42.4, 34], [36.4, 41.6], [32.6, 42.8]]
	var secs := 0.0
	for q in way:
		while Run.P.position.distance_to(Favour.sq(q)) > 30 and secs < 100 and Favour.mode() == "night":
			var still: bool = not run_ and (Favour.w.dog.wake > .3 or Favour.w.goats.any(func(g): return g.p.distance_to(Run.P.position) > 300))
			# (somebody has been left behind: go back a little)
			main.world.test_input = {"move": Vector2.ZERO if still and Favour.w.dog.wake > .3 else (Favour.sq(q) - Run.P.position).normalized() * (.55 if still else 1.0), "run": run_}
			await t.step(12)
			secs += .2
	main.world.test_input = {}
	print("      · " + "%.0f s to get there; %d with you; the dog at %.2f" % [secs, Favour.fed(), Favour.w.dog.wake if Favour.mode() == "night" else -1.0])
	await t.shot("favour-meadow.png")
	if Favour.mode() == "night": print("      goats %s, meadow %s" % [Favour.w.goats.map(func(g): return (g.p / 48).round()), FavourData.MEADOW])
	for i in 120:
		if Favour.mode() == "": break
		await t.step(15)


func _dog() -> void:
	await _at("night")
	Run.P.position = Favour.sq([34, 44])
	for k in Favour.w.goats.size(): Favour.w.goats[k].p = Favour.sq([35.5, 43]) + Vector2(k * 22, 0)
	for i in 90:
		if Favour.w.ends >= 0: break
		main.world.test_input = {"move": Vector2.LEFT if i % 16 < 8 else Vector2.RIGHT, "run": true}
		await t.step(6)
	main.world.test_input = {}
	t.check(Favour._d().caught, "run about there and he wakes")
	await t.step(150)
	await t.shot("favour-caught.png")
	for i in 150:
		if Favour.mode() == "": break
		await t.step(15)
	t.check(Favour.state() == "tell" and Favour._d().caught, "and Wenna has seen you")


func _refuse() -> void:
	await _at("string")
	Save.d.herd.state = "asked"
	Save.d.erase("spout")
	t.check(not Favour.trusts("camp"), "without having helped them")
	Save.d.herd.state = "done"
	Save.d.herd.end = "joss"
	var b := _choose(_box("tansy"), FavourWords.Q_ASK_WALL)
	t.check(b.text == tr(FavourWords.WHO.camp), "who are you to ask")
	Save.d.herd.end = "all"
	b = _choose(_box("tansy"), FavourWords.Q_ASK_WALL)
	b = _choose(b, FavourWords.Q_ON)
	t.check(b.text == tr(FavourWords.ASK_WALL2), "not for them: for you")


func _carry(n: int) -> void:
	for k in n:
		for i in 60:
			if Favour.near(Run.P.position) == "favour:load": break
			Run.P.position = Favour.from() + Vector2(20, 54)
			await t.step(4)
		await t.step(4)
		t.check(Run.talk_to == "favour:load", "the load (%s)" % Run.talk_to)
		await t.tap("interact")
		await t.step(4)
		Run.P.position = Favour.dest() + Vector2(40, 40)
		await t.step(4)
		await t.tap("interact")
		await t.step(6)
	t.check(Favour.w.work.n == n, "%d given" % Favour.w.work.n)


func _through(kind: String) -> void:
	await t.step(300)
	await t.shot("favour-%s-rows.png" % kind)
	await _carry(4)
	for i in 100:
		if Favour.w.work.st == "fight": break
		await t.step(15)
	t.check(Favour.w.work.st == "fight" and Favour._foes().size() == 5, "then they come")
	await t.step(240)
	await t.shot("favour-%s-fight.png" % kind)
	for i in 40:
		await _foes_gone()
		if Favour.w.work.st != "fight": break
		await t.step(20)
	t.check(Favour.w.work.st == "whistle", "and are seen off")
	for i in 120:
		if Favour.w.work.st == "chain" and Favour.w.work.way.size() > 3: break
		await t.step(15)
	await t.shot("favour-%s-chain.png" % kind)
	for i in 120:
		if Favour.w.work.st == "bread" and Favour.w.scene.is_empty(): break
		await t.step(15)
	t.check(Favour.w.work.st == "bread" and Favour.together(), "nobody needs you any more")
	Run.P.position = Favour.sq(FavourData.WORK[kind].loaf) + Vector2(0, 66)
	await t.step(200)
	t.check(Run.talk_to == "favour:bread", "the bread (%s)" % Run.talk_to)
	await t.shot("favour-%s-bread.png" % kind)
	await t.tap("interact")
	await t.step(6)
	t.check(Favour.state() == "done", "and it's over")
	t.check(_box("odger").text in FavourWords.ROUND.odger.map(func(s): return tr(s)), "Odger wasn't whistling to the goats")
	main.world.enter_zone("cinder", Favour.sq([33, 45]))
	await t.step(20)
	t.check(Herd.w.goats.size() == 6 and Herd.w.goats[0].p.distance_to(Favour.sq(FavourData.ORCHARD)) < 200, "the goats winter under the trees")
	t.check(Favour.wall() == "black", "and the slanted wall is there")


func _work() -> void:
	await _at("work")
	await _through("wall")


func _hay() -> void:
	await _at("hay")
	await _through("hay")


func _leave() -> void:
	await _at("work")
	await t.step(40)
	main.world.enter_zone("cinder", Favour.sq([80, 30]))
	await t.step(10)
	t.check(Favour.state() == "do" and Favour.mode() == "", "you left: nothing is done")
	Favour._d().agreed = true
	t.check(_box("tansy").text == tr(FavourWords.AGAIN), "but they would come again")


func _gather() -> void:
	await _at("gather")
	t.check(Mates.by("aldous") != null, "he has come down")
	await t.step(700)
	await t.shot("favour-gather.png")
	for i in 200:
		if Favour.met(): break
		await t.step(15)
	t.check(Favour.met(), "Bess says it")
	t.check(_box("wenna").text == tr(FavourWords.MET.wenna[0]), "and Wenna has a number now")


func _quarrel() -> void:
	await _at("quarrel")
	for i in 200:
		if Favour._d().met == "quarrel": break
		await t.step(15)
	t.check(Favour._d().met == "quarrel" and not Favour.met(), "they shout over his head")
	main.world.enter_zone("cinder", Smoke.sq(SmokeData.UP))
	await t.step(10)
	t.check(_box("aldous").text == tr(FavourWords.A_QUARREL[0]), "he told you so")


func _lines() -> void:
	for what in ["up", "after"]:
		await _at(what)
		for id in FavourTalk.FARM + FavourTalk.CAMP:
			for k in 6:
				var b := _box(id)
				if b.text == "": t.check(false, "%s has nothing to say" % id)
	Save.d.smoke = {}
	Smoke._d().merge({"state": "done", "post": true}, true)
	main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
	await t.step(10)
	t.check(true, "everybody has something to say")


func _looks() -> void:
	for q in [["wall", [30, 54]], ["string", [50, 50]], ["up", [50, 50]], ["black", [54, 52]], ["after", [33, 44]]]:
		await _at(q[0])
		if q[0] == "string":
			var k := 0
			for el in ["earth", "steel", "sand", "frost"]:
				Favour._d().parts[k] = [1.0, el]
				k += 1
			Favour._d().parts[4] = [.5, "stone"]
		if q[0] == "up": Favour._d().parts = range(6).map(func(_i): return [1.0, "stone"])
		Run.P.position = Favour.sq(q[1])
		await t.step(40)
		await t.shot("favour-look-%s.png" % q[0])
	Run.P.position = Favour.sq([72, 40])
	await t.step(40)
	await t.shot("favour-look-camp.png")


## Nobody stands in a wall, and nothing is put where you can't get to it.
func _places() -> void:
	await _at("work")
	var z: Zone = main.world.zone
	var bad := []
	var W := FavourData.WORK
	var list := [FavourData.HEAP, FavourData.JOSS, FavourData.NIGHT_YOU, FavourData.MEET_YOU, FavourData.MEADOW, FavourData.FROM]
	for k in W:
		list.append_array([W[k].you, W[k].came, W[k].loaf] + W[k].chain)
		for id in W[k].who: list.append(W[k].who[id])
	for id in FavourData.ROUND: list.append(FavourData.ROUND[id])
	list.append_array(FavourData.PATCHES)
	for q in list: if z.bad_step(Favour.sq(q), 12): bad.append(q)
	for q in bad: for r in range(1, 5): for k in 8:
		var c := Vector2(q[0], q[1]) + Vector2.from_angle(k * TAU / 8) * r * .5
		if not z.bad_step(c * 48, 14): print("near ", q, " free ", c)
	t.check(bad.is_empty(), "every place is clear: %s" % [bad])

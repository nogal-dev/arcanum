extends RefCounted
## "The great night" (v0.137), piece by piece. node tools/godot/test.mjs spill <part ...>
var t
var main
const PARTS := ["bryn", "aldous", "neck", "walls", "heaps", "fork", "wake", "wall", "dig", "fall", "gone", "camp", "farm", "table", "stake", "iron", "door", "looks", "mornings"]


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
	for k in ["favour", "smoke", "spill", "spout"]: Save.d.erase(k)
	Spill.rehearse(main.world, what)
	await t.step(20)


func _box(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _choose(box: Dictionary, label: String) -> Dictionary:
	for o in box.get("options", []):
		if o.label.begins_with(tr(label).get_slice("{", 0)):
			Run.dialog_next = {}
			o.fn.call()
			var n := Run.dialog_next
			Run.dialog_next = {}
			return n
	t.check(false, "nobody lets you say \"%s\" (%s)" % [label, box.get("options", []).map(func(o): return o.label)])
	return {}


## A wall anywhere else: it holds for a moment; and just below the thin bank, it sends it through the ravine.
func _walls() -> void:
	await _at("house")
	Save.d.vale = {}
	Spill.w.head = 20.0
	Spill._heaps_up(22.0, "earth", 1.0)
	for i in 60:
		if Spill.w.climbs > 0: break
		await t.step(10)
	t.check(Spill.w.climbs > 0, "a wall across the bed holds it")
	Run.P.position = Spill.at(22) + Vector2(-60, 280)
	await t.step(20)
	await t.shot("spill-wall.png")
	for i in 60:
		if Spill.w.walls.is_empty(): break
		await t.step(10)
	t.check(Spill.w.walls.is_empty() and Spill.w.head < 23, "but not for long")
	main.world.test_input = {"aim": Spill.at(Spill.w.head + 6)}
	Run.P.position = Spill.at(Spill.w.head + 6) + Vector2(0, 250)
	await t.step(4)
	await _strike("spill-bed", "sand", 4)
	t.check(Spill.w.walls.size() == 1 and Spill.w.walls[0].k >= 1, "and your spells raise one where you aim (%s)" % [Spill.w.walls])
	main.world.test_input = {}
	Spill.w.walls.clear()
	Spill.w.head = AshSecretData.PASSES + 3
	Spill._heaps_up(AshSecretData.PASSES + 5, "earth", 1.0)
	for i in 60:
		if AshSecrets._d().mesa: break
		await t.step(10)
	t.check(AshSecrets._d().mesa, "just below the thin bank, it breaks through into the ravine")


func _strike(what: String, el: String, n := 1, form := "orb") -> void:
	for e in Run.E.duplicate():
		if e.trouble == what:
			for k in n:
				Combat.hit_enemy(e, 5.0, el, {"form": form})
				await t.step(10)


func _bryn() -> void:
	await _at("bryn")
	var W := SpillWords
	t.check(Spill.bryn_waits(), "Bryn has something to ask")
	t.check(Run.people.bryn.at.distance_to(Spill.sq(SpillData.BRYN)) < 60, "and waits by the road")
	var b := _choose(_box("bryn"), W.Q_ON)
	b = _choose(b, W.Q_ON)
	t.check(b.options.size() == 2, "yes or no, without the letter")
	Smoke._d().letter = "mine"
	b = _choose(_choose(_box("bryn"), W.Q_ON), W.Q_ON)
	_choose(b, W.Q_LETTER)
	t.check(Spill.bryn() == "letter" and Smoke.letter() == "bryn" and Spill.helps(), "he has read it")
	t.check(not Spill.bryn_waits(), "and asks for nothing")


func _aldous() -> void:
	await _at("ask")
	var W := SpillWords
	for k in 12:
		var x := _box("aldous")
		if x.options.any(func(o): return o.label == tr(W.Q_TIME)): break
	var b := _choose(_box("aldous"), W.Q_TIME)
	b = _choose(b, W.Q_ON)
	b = _choose(b, W.A_NEITHER)
	t.check(b.text == tr(W.A_YES) and b.options.size() == 3, "with both peoples there is the drain")
	Save.d.favour = {"pick": "wall", "state": "done", "how": "hand"}
	b = _choose(_choose(_choose(_box("aldous"), W.Q_TIME), W.Q_ON), W.A_NEITHER)
	t.check(b.text == tr(W.A_NO), "without them, no")
	Save.d.herd.state = "runs"
	b = _choose(_box("aldous"), W.Q_TIME)
	t.check(b.text == tr(W.A_HALF), "and not with the goats half done")
	Save.d.herd.state = "done"
	_choose(_choose(_choose(_box("aldous"), W.Q_TIME), W.Q_ON), W.Q_TONIGHT)
	await t.step(30)
	t.check(Spill.night() and Spill.w.how == "house", "the night begins")


func _neck() -> void:
	await _at("house")
	var h: float = Spill.w.head
	await t.step(60)
	t.check(Spill.w.head > h, "it comes (%.2f)" % (Spill.w.head - h))
	await _strike("spill-neck", "fire", 6)
	t.check(Spill.w.hold <= 0, "fire doesn't hold it")
	await _strike("spill-neck", "water", 6)
	t.check(Spill.w.hold > 15, "water does (%.1f)" % Spill.w.hold)
	h = Spill.w.head
	await t.step(60)
	t.check(Spill.w.head == h, "and it stands")
	Spill.w.hold = .05
	await t.step(10)
	t.check(Spill.w.hold <= 0 and Spill.w.rest > 0, "it breaks")
	await t.step(240)
	Run.P.position = Spill.sq([163, 48])
	t.check(Spill.answers("frost", "create").get("what", "") == "neck", "the book answers there")
	Spill.conjure("frost", "create", "neck")
	t.check(Spill.w.hold > 10 and Spill.w.hold < 20, "the second lasts less (%.1f)" % Spill.w.hold)
	t.check(not Spill.burns(main.world.zone, Spill.sq([163, 52])) and Spill.burns(main.world.zone, Spill.at(Spill.w.head - 4)), "it burns where it is")


func _heaps() -> void:
	await _at("house")
	Run.P.position = Spill.sq(SpillData.HEAPS[0]) + Vector2(0, 66)
	await t.step(5)
	t.check(Run.talk_to == "spill:heap0", "a heap (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(110)
	t.check(Spill.w.hold > 15 and Spill.w.heaps == [0], "thrown down, it holds (%.1f)" % Spill.w.hold)


func _fork() -> void:
	await _at("house")
	Run.P.position = Spill.sq(SpillData.WHEEL) + Vector2(0, 50)
	await t.step(5)
	t.check(Run.talk_to == "spill:wheel" and Spill.w.way == "farm", "the wheel (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(150)
	t.check(Spill.w.way == "camp", "the blade the other way")
	await _strike("spill-mouth-camp", "earth", 5)
	t.check(Spill.w.way == "farm", "a bank at the camp's mouth sends it back")
	Spill.w.head = Spill.map().fork - 1.3
	await t.step(30)
	t.check(Spill.w.past, "it takes one")
	await _strike("spill-mouth-farm", "earth", 6)
	t.check(Spill.w.way == "farm", "and then there's no changing it")


func _wake() -> void:
	await _at("house")
	Run.P.position = Spill.sq(SpillData.WAKES.farm) + Vector2(0, 50)
	await t.step(5)
	t.check(Run.talk_to == "spill:farm", "the bell (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(20)
	t.check(Spill.w.woke.farm and Mates.by("wenna") != null and Mates.by("tansy") == null, "the farm is up")
	Spill.w.each.farm = SpillData.EACH - .5
	await t.step(60)
	t.check(Spill.w.saved.farm == ["seeds"], "the seed is out")
	await t.shot("spill-wake.png")


func _wall() -> void:
	await _at("house")
	Spill.w.head = Spill.map().wall - .3
	Spill.w.past = true
	Run.P.position = Spill.sq([52, 60])
	await t.step(40)
	t.check(Spill.w.wall > 5, "the straight wall holds it (%.1f)" % Spill.w.wall)
	await t.shot("spill-wall.png")
	Spill.w.wall = .1
	await t.step(60)
	t.check(Spill.w.wall == 0 and Spill.w.head > Spill.map().wall, "and goes")


func _dig() -> void:
	await _at("drain")
	t.check(Spill.diggers().size() == 4, "four at the bars (%d)" % Spill.diggers().size())
	await t.step(30)
	var k: float = Spill.w.dig.k
	await t.step(120)
	var hot: float = Spill.w.dig.k - k
	await _strike("spill-rock", "water", 3)
	t.check(Spill.w.dig.cool > 5, "the stone is cool")
	k = Spill.w.dig.k
	await t.step(120)
	t.check(Spill.w.dig.k - k > hot * 1.6, "and goes faster (%.4f, %.4f)" % [hot, Spill.w.dig.k - k])
	Run.P.position = Spill.sq(SpillData.HIDES) + Vector2(-60, 0)
	await t.step(5)
	t.check(Run.talk_to == "spill:hide", "the hides (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(6)
	t.check(Grip.carrying(), "one in your arms")
	Run.P.position = Spill.sq(SpillData.ROCK) + Vector2(-110, 0)
	Spill.w.dig.cool = 0.0
	await t.step(6)
	await t.tap("interact")
	await t.step(6)
	t.check(not Grip.carrying() and Spill.w.dig.cool > 12, "on the stone (%.1f)" % Spill.w.dig.cool)
	Spill.w.dig.foes = 0.0
	await t.step(60)
	t.check(Run.E.any(func(e): return e.has_meta("spill")), "they come")
	await t.shot("spill-drain.png")
	Mates.hurt(Mates.by("wat"), 9999, "fire", Vector2.ZERO)
	await t.step(3)
	t.check(Spill.calls().size() == 1, "Wat down")
	OpenDoor.dies(Mates.by("wat"))
	t.check(Spill.dead("wat"), "and dead")
	Spill.w.dig.k = .999
	Spill.w.dig.cool = 20.0
	for e in Run.E: if e.has_meta("spill"): e.no_death = true; e.hp = 0
	await t.step(200)
	t.check(Spill.end() == "drain" and Spill._d().drained, "the drain is clear")
	Spill.w.since = 40.0
	await t.step(60)
	t.check(Run.zone.id == "cinder" and Spill.w.ph == "morn" and Mates.by("tansy") != null and Mates.by("wat") == null, "one table, and somebody missing")
	await t.shot("spill-table.png")
	t.check(ZoneMarks.away("wat"), "for good")
	var b := _choose(_box("wenna"), SpillWords.Q_ON)
	_choose(b, SpillWords.Q_TAKE)
	t.check(Spill.state() == "done" and Artifacts.has("stake") and Save.d.quests.spill.state == "done", "the stake")


func _fall() -> void:
	await _at("house")
	Spill.wake("camp")
	Spill._send("camp")
	Spill.w.head = 40.0
	Spill.w.heaps = [1]
	Run.P.hp = -50
	await t.step(260)
	t.check(Run.P.hp > 0 and Spill.night() and Spill.w.head > 45 and Spill.w.way == "camp" and Spill.w.woke.camp and Spill.w.heaps == [1], "you wake up, and it hasn't waited (%.1f)" % Spill.w.head)


func _loses(way: String, woke: bool) -> void:
	Spill._send(way)
	if woke:
		Spill.wake(way)
		Spill.w.saved[way] = SpillData.THINGS[way].slice(0, 3)
	Spill.w.past = true
	Spill.w.wall = 0.0
	Spill.w.head = Spill.long() - 3
	Run.P.position = Spill.sq([64, 40] if way == "camp" else [15, 63])
	await t.step(420)
	await t.shot("spill-over-%s.png" % way)
	t.check(await _wait(func(): return Spill.over(), 900), "it is over them")


func _wait(f: Callable, frames: int) -> bool:
	for i in frames / 10:
		if f.call(): return true
		Run.P.hp = Run.P.max
		await t.step(10)
	return f.call()


func _gone() -> void:
	await _at("house")
	Spill._d().bryn = "yes"
	await _loses("camp", false)
	t.check(Spill.deal() and Spill.dead("odger"), "Bryn's, and Odger")
	t.check(await _wait(func(): return Spill.w.ph == "morn", 2400), "morning")
	t.check(ZoneMarks.away("tansy") and ZoneMarks.away("joss"), "they have gone")
	var b := _box("bryn")
	t.check(b.options.size() == 3, "there's something to say to him")
	_choose(_choose(b, SpillWords.Q_ODGER), SpillWords.Q_IRON)
	t.check(Artifacts.has("iron") and Spill.state() == "done", "the iron")
	t.check(_box("bess").text == tr(SpillWords.BESS_WHISTLES), "Bess whistles")


func _camp() -> void:
	await _at("house")
	Save.d.spout = {"state": "done", "end": "whistle"}
	await _loses("camp", true)
	t.check(Spill.end() == "camp" and Spill._d().saved.size() == 3 and not Spill.dead("odger") and Spill.state() == "done", "three things, and all of them")
	t.check(await _wait(func(): return Spill.w.ph == "morn", 2400), "morning")
	await t.shot("spill-camp-morning.png")
	t.check(Run.people.tansy.at.distance_to(Spill.sq(SpillData.NEW_CAMP.road.tansy)) < 80, "camped by the road")
	t.check(not Run.zone.bad_step(Spill.sq([78, 24]), 8), "nothing stands under the black")
	t.check("3" in _box("joss").text, "Joss counts them")


func _farm() -> void:
	await _at("house")
	await _loses("farm", true)
	t.check(Spill.end() == "farm" and Spill._d().saved.size() == 3, "the farm")
	t.check(await _wait(func(): return Spill.w.ph == "morn", 2400), "morning")
	await t.shot("spill-farm-morning.png")
	Run.P.position = Spill.sq([16, 60])
	await t.step(30)
	await t.shot("spill-farm-black.png")


func _table() -> void:
	await _at("table")
	await t.step(60)
	await t.shot("spill-table2.png")
	for id in ["wenna", "bess", "odger", "aldous"]: t.check(not _box(id).is_empty(), "%s has something to say" % id)


func _artifact(id: String) -> Array:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	for e in Run.E.duplicate(): if e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(5)
	Save.d.artifacts = {"have": [id], "worn": [id]}
	Artifacts.full = 1.0
	var out := []
	for i in 3:
		var e := Enemy.make("imp", Run.P.position + Vector2(90 + 60 * i, 30 * i - 30), 1)
		main.world.add_creature(e)
		e.aggro = true
		out.append(e)
	await t.step(3)
	return out


func _stake() -> void:
	var foes: Array = await _artifact("stake")
	Artifacts.use()
	t.check(not Artifacts.planted.is_empty() and Artifacts.full == 0, "planted")
	await t.step(60)
	await t.shot("spill-stake.png")
	t.check(foes.all(func(e): return e.position.distance_to(Artifacts.planted.p) > ArtifactData.STAKE_R), "nobody inside")
	Artifacts.planted.t = .05
	await t.step(10)
	t.check(Artifacts.planted.is_empty(), "and it goes")
	Artifacts.use()
	t.check(Artifacts.planted.is_empty(), "not without filling it")


func _iron() -> void:
	var foes: Array = await _artifact("iron")
	var hp: float = foes[0].hp
	Run.P.aim = foes[0].position
	Artifacts.use()
	t.check(Artifacts.branded == foes[0], "marked")
	Run.P.position += Vector2(-300, 0)
	await t.step(20)
	t.check(foes[1].after == foes[0] and foes[0].after != null, "they turn on each other")
	await t.step(300)
	await t.shot("spill-iron.png")
	t.check(foes[0].hp < hp and foes[0].hp >= 1, "it is hurt a little (%.1f of %.1f)" % [foes[0].hp, hp])
	await t.step(200)
	t.check(Artifacts.branded == null and foes[1].after == null, "and it wears off")


func _door() -> void:
	await _at("bryn")
	var ex: Dictionary = {"to": "forge1"}
	t.check(Spill.holds(ex) != "", "the Forge is shut")
	Save.d.spill = {"end": "drain"}
	Spill._d()
	t.check(Spill.holds(ex) == "", "until it's over")


func _looks() -> void:
	await _at("house")
	Spill.w.head = 34.0
	Run.P.position = Spill.sq([160, 49.6])
	await t.step(60)
	await t.shot("spill-neck.png")
	Spill.conjure("water", "create", "neck")
	await t.step(90)
	await t.shot("spill-held.png")
	Spill.w.hold = 0.0
	Spill.w.head = 62.0
	Run.P.position = Spill.sq([117, 52.6])
	await t.step(60)
	await t.shot("spill-fork.png")
	Spill.w.head = 90.0
	Spill.w.past = true
	Spill.w.way = "camp"
	Spill.wake("camp")
	Run.P.position = Spill.sq([82, 30])
	await t.step(60)
	await t.shot("spill-camp.png")


func _mornings() -> void:
	for what in ["gone", "camp", "farm"]:
		await _at(what)
		var q: Array = Spill.map().pools[Spill.end()]
		Run.P.position = Vector2(q[0], q[1]) + Vector2(0, q[2] * .5)
		await t.step(40)
		await t.shot("spill-morn-%s.png" % what)

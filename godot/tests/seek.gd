extends RefCounted
## Those somebody is looking for (v0.179), each played whole, once per ending.
## node tools/godot/test.mjs seek [agda | scare | given | hid | paid | marsh | crag | quarry | board] [es]

const PARTS := ["agda", "scare", "given", "hid", "paid", "marsh", "crag", "quarry", "board"]
var t
var _n := 0


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _go(what: String) -> void:
	Adventurers.rehearse(t.main.world, what)
	await t.step(30)
	t.player().hp = t.player().max


func _move(way: Vector2) -> void:
	t.main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + (way if way != Vector2.ZERO else Vector2.RIGHT) * 100, "run": false, "dash": false}
	await t.step(1)
	t.main.world.test_input = {}
	if OS.get_environment("FILM") != "" and Engine.get_process_frames() % 2 == 0:
		_n += 1
		await t.shot("vivo/%s/f%04d.png" % [OS.get_environment("FILM"), _n])


func _walk(to: Vector2, most := 700, near := 10.0) -> bool:
	var P: Player = t.player()
	for i in most:
		if P.position.distance_to(to) < near: break
		P.hp = P.max
		await _move(P.position.direction_to(to))
	return P.position.distance_to(to) < near + 4


func _stay(secs: float) -> void: for i in int(secs * 60): await _move(Vector2.ZERO)


## The talk that is open: its words are looked at, and the option that starts so is chosen.
func _say(id: String, label: String) -> bool:
	var close := func(): pass
	var box: Dictionary = AdventurerTalk.talk(id, close, close)
	for o in box.get("options", []): if o.label == TranslationServer.translate(label):
		o.fn.call()
		return true
	print("      no \"%s\" in %s" % [label, box.get("options", []).map(func(o): return o.label)])
	return false


func _agda() -> void:
	await _go("agda")
	var P: Player = t.player()
	t.check(Seek.has("agda") and Seek.w.agda.m != null, "at night she is on the jetty")
	if OS.get_environment("FILM") == "": await t.shot("seek-agda.png")
	var m: Mate = Seek.w.agda.m
	t.check(await _walk(m.position + Vector2(30, 52)), "you can get to her")
	await t.step(2)
	t.check(Run.talk_to == "adv:agda", "and talk (%s)" % Run.talk_to)
	t.check(_say("adv:agda", SeekWords.Q_WAIT), "you wait with her")
	for i in 18:
		await _stay(1)
		if OS.get_environment("FILM") == "" and i == 9: await t.shot("seek-boats.png")
	t.check(Seek.w.agda.st == "home" and m.mind == "follow", "she comes along (%s)" % Seek.w.agda.st)
	for q in [[2560, 1800], [2560, 1340], [2380, 1330]]: await _walk(Vector2(q[0], q[1]), 900, 30)
	await _stay(5)
	t.check(Adventurers.mine("agda").get("state", "") == "back", "and is home (%s, %s)" % [Seek.w.agda.st, m.position / 48 if is_instance_valid(m) else "gone"])
	var had := Purse.coins()
	AdventurerTalk._paid("agda", Quests._npc("odile"), func(): pass, func(): pass)
	t.check(Purse.coins() - had == 30, "30 crowns")


func _scare() -> void:
	await _go("agda")
	var P: Player = t.player()
	for i in 3:
		var m: Mate = Seek.w.agda.m
		P.position = m.position + Vector2(50, 40)
		await t.step(3)
		t.check(Run.talk_to == "adv:agda" and _say("adv:agda", SeekWords.Q_LAKE), "you tell her there is no lake (%d)" % (i + 1))
		await _stay(9 if i < 2 else 1)
		if i < 2: t.check(Seek.w.agda.st == "waits" and m.position.distance_to(Seek._wait_at(i + 1)) < 40, "she waits somewhere else (%s)" % (m.position / 48))
	t.check(Seek.w.agda.m == null and Adventurers.active("agda"), "and then she goes home without you, and the paper stands")
	await _stay(8)
	t.check(Seek.w.agda.m == null, "not again tonight")
	Daytime._pass(DaytimeData.DAY)
	await t.step(20)
	t.check(Seek.w.agda.m != null, "but tomorrow (%s)" % Daytime.hour())


func _found() -> void:
	await _go("fitch")
	var P: Player = t.player()
	if OS.get_environment("FILM") == "": await t.shot("seek-fitch.png")
	for i in 3: t.check(Seek.w.fitch.barrels[i].distance_to(Seek.sq(Adventurers.where("fitch").barrels[i])) < 60, "barrel %d stands where it was put" % i)
	for i in [1, 0]:
		P.position = Adventurers._free(Seek.w.fitch.barrels[i] + Vector2(0, 48), 14)
		await t.step(3)
		t.check(Run.talk_to == "adv:barrel-%d" % i, "you can knock (%s)" % Run.talk_to)
		var who := Adventurers.use(Run.talk_to)
		t.check(who == ("adv:fitch" if i == Seek.w.fitch["in"] else ""), "barrel %d: %s" % [i, who])
	await _stay(1)
	if OS.get_environment("FILM") == "": await t.shot("seek-barrel.png")


func _given() -> void:
	for k in 3:
		await _go("fitch")
		Adventurers._d().done.fitch = [k, -9]
		Adventurers._d().mine.fitch.spot = k
		var s: Dictionary = SeekData.FITCH[k]
		t.main.world.enter_zone(s.zone, Seek.sq(s.to))
		await t.step(20)
		var P: Player = t.player()
		P.hp = P.max
		Seek.knock(Seek.w.fitch["in"])
		P.position = Adventurers._free(Seek.barrel() + Vector2(0, 80), 14)
		await _stay(.5)
		t.check(_say("adv:fitch", SeekWords.Q_GUILD), "%s: he comes with you" % s.zone)
		await _walk(Seek.sq(s.to), 700, 60)
		if OS.get_environment("FILM") == "": await t.shot("seek-led-%s.png" % s.zone)
		await _stay(3)
		t.check(Adventurers.mine("fitch").get("how", "") == "given", "%s: he is on the coach (%s from it)" % [s.zone, Seek.w.fitch.m.position.distance_to(Seek.sq(s.to)) if is_instance_valid(Seek.w.fitch.m) else "gone"])
	t.main.world.enter_zone("capgate", Vector2(2025, 3560))
	await t.step(30)
	t.check(Seek.on() and Seek.w.has("door"), "the two of them wait outside")
	t.player().position = Seek.w.pair[0].position + Vector2(0, 60)
	await t.step(3)
	t.check(Run.talk_to == "adv:pair", "and you can talk to them (%s)" % Run.talk_to)
	await t.shot("seek-door.png")
	t.main.world.enter_zone("advhall", Vector2(560, 400))
	await t.step(30)
	t.check(not ZoneMarks.gone("fitch"), "he is in the hall")
	await t.shot("seek-hall.png")
	var had := Purse.coins()
	AdventurerTalk._paid("fitch", Quests._npc("odile"), func(): pass, func(): pass)
	t.check(Purse.coins() - had == 30, "30 crowns")
	Adventurers._d().fitch_day -= 1
	t.main.world.enter_zone("advhall", Vector2(560, 400))
	await t.step(10)
	t.check(ZoneMarks.gone("fitch"), "and the next day he isn't there")


func _hid() -> void:
	await _found()
	t.check(_say("adv:fitch", SeekWords.Q_HIDE), "he stays where he is")
	t.player().position = Seek.w.pair[0].position + Vector2(20, 60)
	await t.step(3)
	t.check(Run.talk_to == "adv:pair" and _say("adv:pair", SeekWords.Q_NO), "you say he isn't there")
	await _stay(2)
	var had := Purse.coins()
	AdventurerTalk._paid("fitch", Quests._npc("odile"), func(): pass, func(): pass)
	t.check(Purse.coins() == had and Adventurers._d().fitch == "hid" and Seek.can("fitch"), "nobody pays, and he will owe again")


func _paid() -> void:
	await _found()
	var had := Purse.coins()
	t.player().position = Seek.w.pair[0].position + Vector2(20, 60)
	await t.step(3)
	t.check(_say("adv:pair", SeekWords.Q_PAY), "you pay")
	t.check(had - Purse.coins() == 25, "25 crowns")
	await _stay(2)
	AdventurerTalk._paid("fitch", Quests._npc("odile"), func(): pass, func(): pass)
	t.check(not Seek.can("fitch"), "he never owes again")
	Adventurers._d().fitch_day -= 3
	t.main.world.enter_zone("advhall", Vector2(560, 400))
	await t.step(20)
	t.check(not ZoneMarks.gone("fitch"), "and sweeps the hall from then on")


## Over the water, with what the book makes.
func _over(what: String, bank: Vector2) -> void:
	await _go(what)
	var P: Player = t.player()
	P.position = bank
	await t.step(10)
	var id: String = Adventurers.where("osgood").site
	t.check(Seek.has("osgood") and Crossing.by(id) != null, "he is over there")
	if OS.get_environment("FILM") == "": await t.shot("seek-%s.png" % what)
	Crossing.live = Crossing.by(id)
	var a := Crossing.answers("frost", "create")
	t.check(not a.is_empty() and not a.has("none"), "frost can cross (%s)" % a.keys())
	Crossing.conjure("frost", "create", a)
	await _stay(3)
	if OS.get_environment("FILM") == "": await t.shot("seek-%s-comes.png" % what)
	for i in 14: if Seek.w.osgood.st != "out": await _stay(1)
	t.check(Seek.w.osgood.st == "out", "he comes over (%s at %s)" % [Seek.w.osgood.st, Seek.w.osgood.m.position / 48])
	await _talk()


func _talk() -> void:
	var m: Mate = Seek.w.osgood.m
	t.player().position = Adventurers._free(m.position + Vector2(50, 20), 14)
	await t.step(3)
	t.check(Run.talk_to == "adv:osgood" and _say("adv:osgood", SeekWords.Q_PLANT), "he shows you what he went for (%s)" % Run.talk_to)
	t.check(Adventurers.mine("osgood").state == "back", "and is out of there")
	await _stay(4)


func _marsh() -> void:
	for phase in [100.0, 300.0]:
		await _go("osgood")
		Tide.phase = phase
		await _over("osgood", Seek.sq([91.4, 104.9]))
func _quarry() -> void: await _over("osgood3", Seek.sq([76.6, 77.6]))


func _crag() -> void:
	for el in ["fire", "earth", "steel", "plant", "frost", "wind"]:
		await _go("osgood2")
		var P: Player = t.player()
		P.position = Seek.sq([111.4, 199.2])
		await t.step(5)
		t.check(not Seek.answers(el, "create").is_empty(), "%s: the crack answers" % el)
		if el == "fire" and OS.get_environment("FILM") == "": await t.shot("seek-crack.png")
		Seek.conjure(el, "create")
		if el == "fire":
			t.check(Seek.w.osgood.up.is_empty(), "fire does nothing there")
			continue
		await _stay(2.2)
		if OS.get_environment("FILM") == "": await t.shot("seek-crack-%s.png" % el)
		await _stay(2)
		t.check(Seek.w.osgood.st == "out", "%s: he is up" % el)
	await _talk()


func _board() -> void:
	Adventurers.rehearse(t.main.world, "board")
	await t.step(20)
	var d := Adventurers._d()
	d.up = ["agda", "fitch", "osgood"]
	d.day = Adventurers.today()
	t.player().position = Adventurers.sq([11.5, 4.2])
	await t.step(4)
	Run.front_now = "board"
	await t.step(40)
	await t.shot("seek-board.png")
	for id in SeekData.IDS:
		t.main.front.scene.at = id
		t.main.front.scene.press()
		await t.step(30)
		await t.shot("seek-paper-%s.png" % id)
		t.main.front.scene.back()
		await t.step(20)
	for id in SeekData.IDS:
		t.check(Adventurers.bars(id) == "", "%s can be taken" % id)
		Adventurers.take(id)
	print(Adventurers.now(AdventurerData.QUEST))

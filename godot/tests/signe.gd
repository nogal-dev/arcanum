extends "res://tests/door.gd"
## "Three and one" (v0.120, docs/zona-cantera-misiones.md §4): Thora asks, the board, the chalk, the gallery with its three lamps and its
## door, what Rook knows, each thing you can tell and what comes of it, and the days after. Run one part alone:
## node tools/godot/test.mjs signe <part>   (parts named look... only take pictures)

const MINE := ["ask", "mine", "board", "gallery", "rook", "thora", "truth", "lie", "lamp", "none", "guide", "pay", "north", "early", "look", "look2", "look3", "look4", "fit", "marks"]
const W = preload("res://data/signe_words.gd")


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in MINE)
	for part in MINE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = true
			Run.fixed_random = .5
			Run.dialog_next = {}
			Run.talk_now = {}
			if t.main.dialog.visible: t.main.dialog.close()
			TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
			await call("_s_" + part)


func _at(what: String) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268), {"seals": []})
	Signe.rehearse(t.main.world, what)
	await t.step(4)
	_ready_()
func tt(s: String) -> String: return TranslationServer.translate(s)
func _wait(ok: Callable, most := 900) -> bool:
	for i in most:
		if ok.call(): return true
		await t.step(1)
	return false
func _go(p: Vector2) -> void:
	P.position = p
	await t.step(3)
func _press() -> void:
	await t.step(2)
	Signe.use(Run.talk_to) if Run.talk_to.begins_with("signe:") else QuarrySecrets.use(Run.talk_to)
	await t.step(2)
## Go through a talk by what you answer; the last text.
func _talk(id: String, picks: Array) -> String:
	var said := _hear(id)
	for q in picks:
		if not _pick(said, q): return "no '%s' in %s" % [q, said.get("options", []).map(func(o): return o.label)]
		if Run.dialog_next.is_empty(): return "closed"
		said = _next()
	Run.dialog_next = {}
	return said.get("text", "")


func _s_ask() -> void:
	await _at("ask")
	t.check(Signe.due(), "with the quarry at work, she can ask")
	var said := _hear("thora")
	t.check(said.text == tt(W.T_ASK), "Thora asks for two things")
	t.check(_talk("thora", [W.Q_WHO]) == tt(W.T_WHO), "and says who the four were")
	var a := _talk("thora", [W.Q_TAKE])
	t.check(a.contains(tt(W.T_CANARY)) and Artifacts.has("canary"), "she gives you the canary")
	t.check(Signe.state() == "asked" and Save.d.quests.three.state == "active", "the quest begins")
	t.check(Signe.now() == W.STEPS.ask, "and the Journal says what to do")
	t.check(W.T_YET.map(tt).has(_hear("thora").text), "until you know something she only waits")


func _s_mine() -> void:
	await _at("ask")
	Signe.begin()
	t.main.world.enter_zone("deep1", Signe.sq([57.5, 91]))
	await t.step(4)
	t.check(Signe.near(P.position) == "signe:board", "the board is by the way in")
	Signe.use("signe:board")
	t.check(Signe._d().board, "with three tags on four hooks")
	var c := Signe.sq(SigneData.CHALK)
	var free := false
	for a in 12: if not t.main.world.zone.bad_step(c + Vector2.from_angle(a * TAU / 12) * 50, 14): free = true
	t.check(free, "you can get to the chalk")
	Signe.use("signe:chalk")
	t.check(Signe._d().chalk, "her name, by her weight")


func _s_gallery() -> void:
	await _at("gallery")
	t.check(t.main.world.zone.id == "covered" and Signe.inside(), "in the gallery")
	for q in SigneData.LAMPS:
		await _go(Signe.sq([q[1], q[2]]) + Vector2(0, 30))
		t.check(Run.talk_to == "signe:lamp:" + q[0], "the lamp of %s: %s" % [q[0], Run.talk_to])
	await _go(Signe.w.c + Vector2(0, 90))
	t.check(t.main.world.zone.bad_step(Signe.w.c, 10), "the door is shut")
	await _go(Signe.w.c + Vector2(0, 46))
	t.check(Run.talk_to == "signe:bar", "the bar is on this side: %s" % Run.talk_to)
	await _press()
	t.check(await _wait(func(): return Signe.w.k >= 1, 200), "it opens")
	t.check(not t.main.world.zone.bad_step(Signe.w.c, 10), "and you can go in")
	await _go(Signe.sq(SigneData.SHE) + Vector2(-20, 44))
	t.check(Run.talk_to == "signe:she", "she is there: %s" % Run.talk_to)
	await _press()
	t.check(Run.talk_to == "signe:take", "you can take her tag: %s" % Run.talk_to)
	await _press()
	t.check(Signe.tag() and Signe.now() == W.STEPS.tag, "you have it")
	await _go(Signe.marks() + Vector2(24, 0))
	t.check(Run.talk_to == "signe:marks", "the marks can be read: %s" % Run.talk_to)
	t.main.world.enter_zone("covered", Signe.sq(SigneData.SPAWN))
	await t.step(3)
	t.check(Signe.w.k >= 1, "it stays open")
	t.main.world.enter_zone("quarry", Vector2(3966, 812))
	await t.step(4)
	t.check(not t.main.world.zone.bad_step(P.position, 14), "outside there is room")
	t.check(Run.talk_to == "signe:in", "and the way back in: %s" % Run.talk_to)


func _s_rook() -> void:
	await _at("ask")
	Signe.begin()
	OpenDoor._d().rook = "tied"
	t.check(_talk("rook", [W.Q_THREE]) == tt(W.R_THREE), "Rook knows, and it has a price")
	t.check(_talk("rook", [W.Q_THREE, W.Q_CUT]) == tt(W.R_TELL), "he tells you for his rope")
	var said := _hear("rook")
	OpenDoor._d().rook = "tied"
	Signe._d().rook = false
	_pick(_hear("rook"), W.Q_THREE)
	_pick(_next(), W.Q_CUT)
	_pick(_next(), QuarryWords.Q_BYE)
	t.check(OpenDoor._d().rook == "free" and Quarry.absent("rook", t.main.world.zone), "and he is gone")
	t.check(not said.is_empty(), "(he spoke)")


## Days later, by what was told.
func _later(n: float) -> void:
	Signe._d().at = Save.d.played - n * KarmaData.DAY
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(2)
	t.main.world.enter_zone("quarry", Vector2(4590, 2350))
	await t.step(4)


func _s_thora() -> void:
	await _at("tag")
	t.check(_talk("thora", [W.Q_TELL, W.Q_LAMPS, W.Q_FOUR]) == tt(W.T_FOUR), "you tell her all of it")
	t.check(Signe.told() == "thora" and People.noted("thora", "signe_thora"), "it is written down")
	await _later(.4)
	t.check(Signe.gone() and Mates.by("dunstan").position.distance_to(Signe.sq(SigneData.OLD)) < 60, "Dunstan sleeps in the old quarry")
	t.check(QuarryHomes.words("dunstan") == W.EMPTY, "his house is empty")
	t.check(Signe.buried(), "and Signe has a grave")
	Run.fixed_random = .5
	t.check(W.AFTER.thora.dunstan.map(tt).has(_hear("dunstan").text), "he talks of it")
	t.check(W.AFTER.thora.roald.map(tt).has(_hear("roald").text), "and Roald brings him his pot")
	Run.fixed_random = .5
	await _later(3.6)
	t.check(Signe.cleared() and not Signe.waits(), "they clear the north, and nobody has anything to hold against you")
	t.check(_hear("thora").text == tt(W.T_CLEARED), "she went in by herself")


func _s_truth() -> void:
	await _at("tag")
	t.check(_talk("dunstan", [W.Q_TAG]) == tt(W.D_TAG), "you give Dunstan the tag")
	t.check(_talk("dunstan", [W.Q_TAG, W.Q_TRUTH]) == tt(W.D_TRUTH), "and the truth")
	t.check(_hear("dunstan").text == tt(W.D_SOON), "he needs until tomorrow")
	await _later(.7)
	t.check(Mates.by("dunstan").position.distance_to(Mates.by("thora").position) < 200, "now he works three steps from her")
	t.check(not t.main.world.zone.bad_step(Signe.sq(SigneData.BESIDE), 12), "where there is room")
	await _later(3.6)
	t.check(not Signe.waits(), "the marks tell her nothing new")


func _s_lie() -> void:
	await _at("lie")
	t.check(Signe.cleared() and Signe.waits(), "you lied to him, and the marks are found")
	t.check(Mates.by("thora").position.distance_to(Signe.sq(SigneData.WAITS)) < 40, "she waits for you by the road")
	P.position = Signe.sq(SigneData.WAITS) + Vector2(60, 110)
	t.check(await _wait(func(): return t.main.dialog.visible, 120), "she stops you")
	t.main.dialog.close()
	t.check(_talk("thora", [W.Q_SPARE]) == tt(W.T_TOO.dunstan), "you too")
	t.check(_talk("thora", [W.Q_SPARE, W.Q_SILENT]) == tt(W.T_GO), "the row isn't yours any more")
	t.check(Signe.cold() and _hear("jory").text == tt(W.COLD.jory), "nobody talks to you")
	t.check(Settle.doors.any(func(x): return x.home == "old" and x.locked and x.say == W.SHUT), "and the doors are barred")
	t.check(Save.d.quests.three.state == "done", "there is no reward to wait for")
	await _later(4)
	t.check(Mates.by("thora").position.distance_to(Colossus.sq(ColossusData.WORK.thora)) < 60, "she is back at work")


func _s_lamp() -> void:
	await _at("tag")
	t.check(_talk("thora", [W.Q_LAMP, W.Q_QUICK]) == tt(W.T_QUICK), "you give her the lamp, and a kinder story")
	await _later(1)
	t.check(Signe.lamp_hangs() and not Signe.buried(), "it hangs by her door")
	await _go(Signe.lamp() + Vector2(0, 34))
	t.check(Run.talk_to == "signe:lamp", "lit: %s" % Run.talk_to)
	Run.fixed_random = .5
	t.check(W.AFTER.lamp.dunstan.map(tt).has(_hear("dunstan").text), "Dunstan knows that you know")
	Run.fixed_random = .5
	await _later(3.6)
	t.check(Signe.waits(), "until they clear the north")
	t.check(_talk("thora", [W.Q_SILENT]) == tt(W.T_TOO.lamp), "and then she knows as well")
	_talk("thora", [W.Q_SILENT, W.Q_SILENT])
	t.check(Signe.gone() and not Signe.lamp_hangs(), "Dunstan has to go, and the lamp isn't there")


func _s_none() -> void:
	await _at("ask")
	Signe.begin()
	t.check(not _pick(_hear("thora"), W.Q_UP), "with nothing seen there is nothing to say")
	Signe._d().chalk = true
	t.check(_talk("thora", [W.Q_UP]) == tt(W.T_UP), "her weight was up")
	t.check(Signe.told() == "none", "that is all you told")
	Signe._d().tag = true
	t.check(_talk("thora", [W.Q_TELL]) == tt(W.T_TELL), "if you find her afterwards you can still say it")


func _s_guide() -> void:
	await _at("none")
	t.check(Signe.waits() and _hear("thora").text == tt(W.T_GUIDE), "they found a door, and she hasn't opened it")
	_pick(_hear("thora"), W.Q_COME)
	await t.step(6)
	t.check(t.main.world.zone.id == "covered" and Mates.by("thora") != null, "you go in together")
	t.check(await _wait(func(): return t.main.dialog.visible, 240), "before the door she speaks")
	t.main.dialog.close()
	await _go(Signe.w.c + Vector2(0, 46))
	t.check(Run.talk_to == "signe:bar", "you lift the bar: %s" % Run.talk_to)
	await _press()
	P.position = Signe.w.c + Vector2(20, 40)
	t.check(await _wait(func(): return Signe.w.has("saw"), 700), "she goes in")
	t.check(await _wait(func(): return t.main.dialog.visible, 200), "and sees her")
	t.main.dialog.close()
	t.check(_pick(_hear("thora"), W.Q_HELP), "you help her")
	await t.step(6)
	t.check(t.main.world.zone.id == "quarry" and Signe.buried() and Signe.gone(), "Signe is buried, and Dunstan is gone")
	t.check(not t.main.world.zone.bad_step(P.position, 12), "you stand by the grave")
	t.check(not Signe.waits() and Signe.told() == "thora", "nothing is left unsaid")


func _s_pay() -> void:
	await _at("tag")
	Signe.tell("thora")
	t.check(Signe.now() == W.STEPS.heart, "one thing is left")
	Save.d.seals.append("stone")
	t.check(Signe.now() == W.STEPS.pay, "and with the stone still, none")
	var said := _hear("thora")
	t.check(said.text == tt(W.T_QUIET), "she gives you the first crate")
	said.options[0].fn.call()
	t.check(Signe.state() == "paid" and Save.d.quests.three.state == "done", "it is done")
	await _go(Signe.sq(SigneData.CRATE) + Vector2(0, 50))
	t.check(Run.talk_to == "signe:crate", "the crate is there: %s" % Run.talk_to)


func _s_north() -> void:
	await _at("tag")
	var shut: int = t.main.world.zone.map.turned.size()
	Signe.tell("thora")
	await _later(4)
	t.check(t.main.world.zone.map.turned.size() == shut - 22, "the two falls in the north are gone")
	t.check(ResourceLoader.exists("res://assets/maps/quarry/north/1-0.webp"), "and drawn without them")


## Found before anybody asked for it, and the stone quiet too.
func _s_early() -> void:
	await _at("ask")
	Signe._d().merge({"chalk": true, "door": true, "met": true, "tag": true}, true)
	Save.d.seals.append("stone")
	t.check(_hear("thora").text == tt(W.T_ASK_QUIET), "she knows that it is quiet")
	t.check(_pick(_hear("thora"), W.Q_TAKE), "you say yes")
	t.check(_pick(_next(), W.Q_TELL), "and can tell her there and then")
	Run.dialog_next = {}


func _s_look() -> void:
	await _at("gallery")
	Run.toasts.clear()
	P.position = Signe.sq([11.6, 17.4])
	await t.step(40)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe1.png")
	Signe.use("signe:bar")
	await t.step(110)
	P.position = Signe.sq([11.6, 13.4])
	await t.step(20)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe2.png")
	t.main.world.enter_zone("quarry", Vector2(3966, 830))
	await t.step(50)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe3.png")


func _s_look2() -> void:
	await _at("tag")
	t.main.world.enter_zone("deep1", Signe.sq([57.4, 91.4]))
	await t.step(50)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe4.png")
	P.position = Signe.sq(SigneData.CHALK) + Vector2(0, 60)
	await t.step(30)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe5.png")


func _s_look3() -> void:
	await _at("tag")
	Signe.tell("lamp")
	await _later(1)
	await _go(Signe.lamp() + Vector2(-20, 90))
	await t.step(40)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe6.png")
	Signe._d().told = "thora"
	await _later(1)
	P.position = Signe.sq(SigneData.OLD) + Vector2(10, 110)
	await t.step(40)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe7.png")


func _s_look4() -> void:
	await _at("tag")
	Signe.tell("thora")
	Save.d.seals.append("stone")
	Signe.pay()
	await _later(4)
	P.position = Signe.sq(SigneData.GRAVE) + Vector2(0, 70)
	await t.step(40)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe8.png")
	P.position = Vector2(59 * 48, 21 * 48)
	await t.step(40)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe9.png")
	P.position = Signe.sq(SigneData.CRATE) + Vector2(-30, 70)
	await t.step(40)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("signe10.png")


## (measure) where a crate fits beside Thora: level ground, off every wall.
func _s_fit() -> void:
	await _at("ask")
	var z: Zone = t.main.world.zone
	var h: Vector2 = Mates.by("thora").position
	print("   thora ", h / 48, " level ", Heights.level(z, h))
	for y in range(-6, 8):
		var s := ""
		for x in range(-6, 8):
			var p := h + Vector2(x, y) * 48
			s += "#" if z.bad_step(p, 34) else str(Heights.level(z, p))
		print("   %5.1f  %s" % [p_(h.y / 48 + y), s])
func p_(v: float) -> float: return v


## (v0.151) The board, from the front: three tags; and once she is buried, four.
func _s_board() -> void:
	await _at("ask")
	var f = t.main.front
	f.open("tags")
	await t.step(60)
	t.check(not f.scene.hung("signe") and f.scene.turned("dunstan"), "hers is missing, and Dunstan's looks at the wood")
	await t.shot("tags-three.png")
	for id in SigneWords.TAGS: t.check(tr(SigneWords.TAGS[id]) != "", id)
	await t.tap("ui_right")
	await t.step(20)
	f.scene.at = "dunstan"
	await t.tap("interact")
	t.check(f.scene._said == "dunstan", "there is something to say of his")
	await t.step(6)
	await t.shot("tags-dunstan.png")
	f.close()
	await t.step(25)
	Signe._d().merge({"told": "dunstan", "at": -99999.0, "heard": true, "north": true}, true)
	t.check(Signe.buried(), "days later")
	f.open("tags")
	await t.step(60)
	t.check(f.scene.hung("signe") and not f.scene.turned("dunstan"), "hers is there, and his has been turned round")
	await t.shot("tags-four.png")
	f.close()
	await t.step(20)


## (v0.131) The inside of the door, from the front: what is cut into it, and once she is out, what is said of that.
func _s_marks() -> void:
	await _at("gallery")
	t.main.front.open("marks")
	await t.step(80)
	t.check(t.main.front.visible, "the door is seen from the front")
	await t.shot("signe-marks.png")
	t.main.front.close()
	await t.step(20)

extends RefCounted
## Whoever you pay to go with you, the coaches and the flask (v0.169), part by part.
## node tools/godot/test.mjs hired [deal | dare | shoot | mana | down | bled | left | twice | evil | time | solo | lost | home | coach | stops | flask | look] [es]

const PARTS := ["deal", "dare", "shoot", "mana", "down", "bled", "left", "twice", "evil", "time", "solo", "lost", "home", "coach", "stops", "flask", "look", "dungeons", "outside", "master", "brida", "gorm", "bastian", "ranks"]
const W := preload("res://data/hired_words.gd")
const D := preload("res://data/hired_data.gd")
const C := preload("res://data/coach_data.gd")
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			Run.dialog_next = {}
			await call("_" + p)


func _go(what: String) -> void:
	Hired.rehearse(t.main.world, what)
	await t.step(20)
	t.player().hp = t.player().max


func _say(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _tr(s: String) -> String: return t.main.tr(s)
func _has(d: Dictionary, q: String) -> bool: return d.options.any(func(o): return o.label.begins_with(_tr(q).split("{")[0]))
func _pick(d: Dictionary, q: String) -> Dictionary:
	for o in d.options: if o.label.begins_with(_tr(q).split("{")[0]):
		o.fn.call()
		var n := Run.dialog_next
		Run.dialog_next = {}
		return n
	t.check(false, "no «%s» in %s" % [q, d.options.map(func(o): return o.label)])
	return {"text": "", "options": []}
func _foe(kind: String, at: Vector2, tier := "normal") -> Enemy:
	var e := Enemy.make(kind, at, 3, tier)
	e.aggro = true
	t.main.world.add_creature(e)
	return e
func _clear() -> void:
	for e in Run.E: if WorldData.ENEMIES.has(e.def.get("id", "")) and e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(3)
func _drop() -> void:
	Mates.hurt(Hired.m, 1e5, "", Hired.m.position + Vector2(0, 40))
	await t.step(4)


func _deal() -> void:
	await _go("money")
	var d := _say("hobb")
	t.check(_has(d, W.Q_COME), "with a badge, he can come")
	d = _pick(d, W.Q_COME)
	t.check(d.options.size() == D.DAYS.size() + 1, "one, two, three or five days (%s)" % [d.options.map(func(o): return o.label)])
	var had := Purse.coins()
	d.options[1].fn.call()
	Run.dialog_next = {}
	t.check(had - Purse.coins() == 80 and Hired.who() == "hobb" and is_equal_approx(Save.d.hired.left, 2 * D.DAY), "two days for eighty")
	t.check(_say("hobb").text.contains("1 h 20"), "he says how long: %s" % _say("hobb").text)
	t.check(_pick(_say("lisbet"), W.Q_COME).text == _tr(W.OTHER.lisbet), "one at a time")
	await t.step(60)
	t.check(is_equal_approx(Save.d.hired.left, 2 * D.DAY) and Hired.m == null, "in the hall his time stands still, and he sits in his place")
	d = _pick(_say("hobb"), W.Q_MORE)
	d.options[0].fn.call()
	Run.dialog_next = {}
	t.check(is_equal_approx(Save.d.hired.left, 3 * D.DAY), "a day more")
	d = _pick(_pick(_say("hobb"), W.Q_ALONE), W.Q_SURE)
	t.check(Hired.who() == "" and d.text == _tr(W.BYE.hobb), "and he can be left at home")
	Purse._d().coins = 10
	d = _pick(_say("hobb"), W.Q_COME)
	d.options[0].fn.call()
	t.check(Hired.who() == "" and Purse.coins() == 10 and Run.dialog_next.text.begins_with(_tr(W.NO_MONEY)), "not without the money")
	Run.dialog_next = {}
	Purse._d().coins = 600
	Adventurers._d().sister = "thanked"
	Adventurers._d().ros = "hid"
	t.check(Hired.price("lisbet") == 20, "Lisbet, grateful, comes for half")
	Adventurers._d().badge = ""
	Adventurers._d().trial = ""
	t.check(not _has(_say("hobb"), W.Q_COME), "nobody goes with somebody who has no badge")


func _dare() -> void:
	await _go("hobb")
	await _clear()
	var P: Player = t.player()
	t.check(Hired.here() and Hired.m.position.distance_to(P.position) < 140, "he is beside you out there")
	var all := []
	for i in 3: all.append(_foe("imp", P.position + Vector2(200, -80 + 80 * i)))
	Run.E.back().angry = Run.time
	await t.step(40)
	t.check(all.all(func(e): return Hired.dares(e)) and Mates.prey(all[2]) == Hired.m, "he shouts, and they all go for him, even what you had struck")
	t.check(Hired.mana() < 80, "it costs him (%d)" % Hired.mana())
	await t.shot("hired_dare.png")
	var h: float = Hired.m.hp
	await t.step(400)
	t.check(Hired.m.hp < h, "he bears it (%d of %d)" % [Hired.m.hp, Hired.m.max])
	print("   you ", P.hp, "/", P.max, " foes ", Run.E.map(func(e): return "%d/%d" % [e.hp, e.max]))


func _shoot() -> void:
	await _go("lisbet")
	await _clear()
	var P: Player = t.player()
	var a := _foe("brute", P.position + Vector2(180, -90))
	var b := _foe("brute", P.position + Vector2(300, 100))
	b.angry = Run.time
	await t.step(6)
	t.check(Hired.foe(Hired.m) == b, "she aims at what you have struck, not at the nearest")
	var hit := false
	var back := false
	for i in 150:
		if i % 30 == 0: b.angry = Run.time
		await t.step(1)
		if b.hp < b.max: hit = true
		if b.kx > 60: back = true
		if i == 40: await t.shot("hired_shoot.png")
	t.check(hit and back, "her arrow gets there and throws it back")
	t.check(b.max - b.hp < b.max * .12, "without doing much (%.1f of %d)" % [b.max - b.hp, b.max])
	a.hp = 0


func _mana() -> void:
	await _go("hobb")
	Save.d.hired.mana = 0.0
	Run.fight = 0.0
	await _clear()
	Run.fight = 0.0
	await t.step(120)
	var calm := Hired.mana()
	Save.d.hired.mana = 0.0
	for i in 120:
		Run.fight = 5.0
		await t.step(1)
	t.check(calm > 2.5 and Hired.mana() < calm * .15, "at rest a minute fills it, in a fight hardly (%.2f, %.2f)" % [calm, Hired.mana()])


func _down() -> void:
	await _go("hobb")
	await _clear()
	await _drop()
	t.check(Hired.m.mind == "down" and Hired.calls().size() == 1, "on the ground, and it is pointed at")
	await t.shot("hired_down.png")
	t.player().position = Hired.m.position + Vector2(40, 0)
	for i in 400:
		await t.step(1)
		if Hired.m.mind != "down": break
	t.check(Hired.m.mind == "follow" and Hired.m.hp > 0, "with you beside him, he gets up and goes on")
	t.player().position += Vector2(300, 0)
	await t.step(160)
	t.check(Hired.m.position.distance_to(t.player().position) < 200, "and after you")


func _bled() -> void:
	await _go("hobb")
	await _clear()
	await _drop()
	t.player().position += Vector2(260, 0)
	Hired.m.bled = Hired.m.lasts - .1
	await t.step(20)
	t.check(Hired.who() == "" and Hired.hurt("hobb") and not Hired.buried("hobb"), "nobody in time: back at the guild, hurt, and the days are lost")
	t.main.world.enter_zone("advhall", Adventurers.sq([12.5, 6]))
	t.check(_say("hobb").text == _tr(W.HURT.hobb) and not _has(_say("hobb"), W.Q_COME), "he can't come today")
	Save.d.played += KarmaData.DAY * 1.1
	t.check(_has(_say("hobb"), W.Q_COME), "tomorrow he can")
	Save.d.hired = {"id": "hobb", "left": 900.0, "mana": 50.0}
	t.main.world.enter_zone("quarry", Vector2(100, 138) * 48)
	await t.step(5)
	await _drop()
	t.player().hp = 0
	await t.step(5)
	t.main.world.respawn()
	t.check(Hired.hurt("hobb") and not Hired.buried("hobb"), "if it was you who fell, he gets home by himself")


func _left() -> void:
	await _go("hobb")
	await _clear()
	await _drop()
	t.check(Hired.holds() != "", "at the way out you are told")
	t.check(Hired.holds() != "", "and pushing on is no answer")
	await t.step(70)
	var k := Karma.value()
	t.check(Hired.holds() == "", "coming back to it is")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(5)
	t.check(Hired.buried("hobb") and Hired.who() == "" and Karma.value() < k, "he is dead, and you know it")
	t.check(Hired.double() and Hired.price("lisbet") == 80, "and everybody charges double")
	t.main.world.enter_zone("advhall", Adventurers.sq([12.5, 6]))
	await t.step(5)
	t.check(ZoneMarks.gone("hobb"), "his chair is empty")
	t.check(_say("marshal").text == _tr(W.M_ONE) and _say("marshal").text != _tr(W.M_ONE), "the master says it, once")
	t.check(Adventurers.badge() == "D", "you still have the badge")


func _twice() -> void:
	await _go("left")
	t.check(Hired.buried("lisbet"), "one")
	Save.d.hired = {"id": "hobb", "left": 900.0, "mana": 50.0}
	t.main.world.enter_zone("quarry", Vector2(100, 138) * 48)
	await t.step(5)
	Adventurers.take("hole")
	await _drop()
	t.player().position = Hired.m.position + Vector2(D.LEFT + 200, 0)
	Hired.m.bled = Hired.m.lasts - .05
	Hired.m.set_process(true)
	await t.step(20)
	t.check(Hired.buried("hobb"), "running off counts too")
	t.check(Adventurers.badge() == "" and Adventurers._d().mine.is_empty(), "two, and no badge nor papers")
	t.main.world.enter_zone("advhall", Adventurers.sq([12.5, 6]))
	await t.step(3)
	t.check(_say("marshal").text == _tr(W.M_OUT) and _say("odile").text == _tr(W.O_OUT), "nor anybody who wants to see you")


func _evil() -> void:
	await _go("lisbet")
	await _clear()
	Karma.shift(-1.0)
	t.check(Hired.who() == "lisbet", "something small goes by")
	var n: int = Save.d.get("word", []).size()
	Karma.shift(-6.0)
	t.check(Hired.who() == "" and Hired.sour("lisbet") and Save.d.word.size() > n, "she has seen it: she goes, and tells")
	await t.step(20)
	await t.shot("hired_evil.png")
	await t.step(260)
	t.check(Mates.by("lisbet") == null, "and is out of sight")
	t.main.world.enter_zone("advhall", Adventurers.sq([12.5, 6]))
	t.check(_say("lisbet").text == _tr(W.SOUR.lisbet), "and wants nothing with you for a while")


func _time() -> void:
	await _go("hobb")
	await _clear()
	Save.d.hired.left = 1.0
	Run.fight = 3.0
	await t.step(100)
	t.check(Hired.who() == "hobb", "not in the middle of a fight")
	await t.step(200)
	t.check(Hired.who() == "", "his time is over, and he goes")


func _solo() -> void:
	await _go("hobb")
	await _clear()
	Hired._away(true)
	var left: float = Save.d.hired.left
	Hired._away(false)
	await _go("lisbet")
	t.main.world.enter_zone("advhall", Adventurers.sq([12.5, 6]))
	left = Save.d.hired.left
	await t.step(60)
	t.check(Save.d.hired.left == left, "no time goes by in a safe place")
	OpenDoor.rehearse(t.main.world, "night")
	await t.step(30)
	print("   night: ", OpenDoor.night(), " alone ", Hired.alone())
	if OpenDoor.night():
		left = Save.d.hired.left
		await t.step(60)
		t.check(Hired.off and Hired.m.alpha < .1 and Save.d.hired.left == left, "nor in a night that is yours alone")


func _lost() -> void:
	await _go("hobb")
	await _clear()
	t.player().position = Hired.m.position + Vector2(700, 60)
	Hired.m.limp = 0.0
	await t.step(200)
	t.check(Hired.m.position.distance_to(t.player().position) < 160, "left behind, he turns up (%d)" % Hired.m.position.distance_to(t.player().position))


func _home() -> void:
	await _go("hobb")
	await _clear()
	Run.fight = 0.0
	t.player().position = Hired.m.position + Vector2(44, 0)
	await t.step(30)
	t.check(Run.talk_to == "hired:talk", "you can talk to him (%s)" % Run.talk_to)
	await t.shot("hired_talk.png")
	_pick(_say("hired:talk"), W.Q_WAIT)
	t.player().position += Vector2(700, 0)
	await t.step(200)
	t.check(Hired.wait and Hired.m.position.distance_to(t.player().position) > 500, "he waits where you say")
	_pick(_say("hired:talk"), W.Q_HOME)
	t.check(Hired.who() == "", "or goes home")


func _coach() -> void:
	await _go("money")
	Save.d.went = ["hub", "quarry", "capgate"]
	Adventurers._d().mine = {}
	var w = t.main.world
	w.enter_zone("capgate", Vector2(C.STOPS.capgate.at[0], C.STOPS.capgate.at[1] + 40))
	await t.step(20)
	t.check(Run.talk_to == "carter", "Rusk, in his yard (%s)" % Run.talk_to)
	await t.shot("coach_yard.png")
	var d := Coach.talk("carter", _say("carter"), func(): pass, func(): pass)
	d = _pick(d, C.ASK)
	t.check(d.options.size() == 3, "only to where you have been: %s" % [d.options.map(func(o): return o.label)])
	var had := Purse.coins()
	d.options[0].fn.call()
	await t.step(5)
	t.check(Run.zone.id in ["hub", "quarry"] and had - Purse.coins() in [10, 15, 20], "and there you are, %d poorer (%s)" % [had - Purse.coins(), Run.zone.id])
	Run.fight = 5.0
	t.check(Coach.bars() == C.FIGHT, "not with a fight behind you")
	Run.fight = 0.0
	Adventurers.take("flasks")
	t.check(Coach.bars() == C.PARCEL, "nor with a parcel")
	Adventurers._d().mine = {}
	t.check(Coach.bars() == "", "otherwise, yes")


func _stops() -> void:
	var w = t.main.world
	for z in C.STOPS:
		Save.d.went = C.STOPS.keys()
		w.enter_zone(z, Vector2(C.STOPS[z].at[0], C.STOPS[z].at[1] + 46))
		await _clear()
		await t.step(20)
		var P: Player = t.player()
		t.check(not Run.zone.bad_step(P.position, P.r), "%s: you get off on your feet" % z)
		t.check(Run.talk_to == C.STOPS[z].who, "and by whoever drives (%s)" % Run.talk_to)
		await t.shot("coach_%s.png" % z)


func _flask() -> void:
	await _go("money")
	t.main.world.enter_zone("capgate", Vector2(2025, 3560))
	var n: Dictionary = Quests._npc("herbalist")
	var box := func() -> Dictionary: return Purse._counter("herbalist", Quests._say(n, "", []), "", func(): pass, func(): pass)
	var d: Dictionary = box.call()
	var had := Purse.coins()
	t.check(Purse.most() == 3, "three of each")
	_pick(d, PurseData.FLASK)
	t.check(Purse.most() == 4 and had - Purse.coins() == Purse.price("herbalist", 250), "and four with the flask (%d)" % (had - Purse.coins()))
	d = box.call()
	t.check(not _has(d, PurseData.FLASK), "there is only one")
	Purse._d().life = []
	for i in 5: Purse.add("life", "herbal")
	for i in 5: Purse.add("mana", "watered")
	t.check(Purse.carries("life") == 4, "four go in")
	await t.step(5)
	await t.shot("flask_hud.png")


func _look() -> void:
	await _go("hobb")
	await _clear()
	await t.shot("hired_hobb.png")
	t.player().position += Vector2(200, 0)
	await t.step(25)
	await t.shot("hired_walk.png")


## He keeps up in the places where the ground is hardest, and never stands where he couldn't.
func _keeps(z: String, spots: Array) -> void:
	Save.d.hired = {"id": "hobb", "left": 2000.0, "mana": 100.0}
	t.main.world.enter_zone(z, spots[0])
	await t.step(10)
	await _clear()
	for p in spots:
		t.player().hp = t.player().max
		t.player().position = p
		await t.step(330)
		var m: Mate = Hired.m
		t.check(m != null and Hired.who() == "hobb", "%s: he is there" % z)
		if m == null: return
		var d: float = m.position.distance_to(t.player().position)
		t.check(d < 420 and not Run.zone.bad_step(m.position, m.r * .6), "%s %s: near you (%d) and on his feet (%s, %s)" % [z, p, d, m.mind, m.position])


func _spots(z: String, n: int) -> Array: return WorldData.ZONES[z].spawns.slice(0, n).map(func(q): return Vector2(q.x, q.y))


func _dungeons() -> void:
	await _go("money")
	for z in ["spire1", "spireboss", "forge2", "forgeboss", "deep1", "deepboss", "archive1", "archiveboss"]:
		var at := _spots(z, 3)
		if at.is_empty(): at = [Vector2(WorldData.ZONES[z].w / 2.0, WorldData.ZONES[z].h / 2.0)]
		await _keeps(z, at)


func _outside() -> void:
	await _go("money")
	for z in ["marsh", "cinder", "crag", "rime"]: await _keeps(z, [Vector2(C.STOPS[z].at[0], C.STOPS[z].at[1] + 46)] + _spots(z, 3))
	Save.d.hired = {"id": "hobb", "left": 2000.0, "mana": 100.0}
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(10)
	t.check(Hired.m == null, "in a town he isn't behind you")


func _master() -> void:
	await _go("hobb")
	await _clear()
	var P: Player = t.player()
	var e := _foe("golem" if WorldData.ENEMIES.has("golem") else "brute", P.position + Vector2(200, 0), "boss")
	for i in 600:
		await t.step(1)
		P.hp = P.max
	print("   hobb %d/%d mana %d, master %d/%d, mind %s" % [Hired.m.hp, Hired.m.max, Hired.mana(), e.hp, e.max, Hired.m.mind])
	t.check(e.hp > e.max * .85, "alone, he only holds a master")


## Before you; what passes by her shield stays there for her next blow; and a lunge ends at her.
func _brida() -> void:
	await _go("brida")
	await _clear()
	var P: Player = t.player()
	P.max = 9999.0
	P.hp = 9999.0
	var f := _foe("brute", P.position + Vector2(330, 0))
	await t.step(70)
	var m := Hired.m
	t.check(m.position.distance_to(f.position) < P.position.distance_to(f.position), "she stands between you and it")
	m.position = P.position + Vector2(60, 0)
	t.check(Hired.covers({"kind": "line", "x": P.x + 300, "y": P.y, "x2": P.x - 60, "y2": P.y, "w": 20.0}), "from in front, yes")
	t.check(not Hired.covers({"kind": "line", "x": P.x - 300, "y": P.y, "x2": P.x + 30, "y2": P.y, "w": 20.0}), "from behind, no")
	Hired._skill = 0.0
	f.position = m.position + Vector2(48, 0)
	var hp := f.hp
	var fire := false
	for i in 200:
		if Hired._echo == "" and i % 30 == 0 and not fire: Spells._orb("fire", .01, Rules.mods_for("fire", "orb"), f.x, f.y)
		if Hired._echo != "": fire = true
		if i == 60: await t.shot("hired_brida.png")
		await t.step(1)
	t.check(fire and Hired._echo == "", "a spell of yours stays in her shield, and she gives it back")
	t.check(f.hp < hp - 4, "and it is felt (%.1f)" % (hp - f.hp))
	t.check(Hired.mana() < 90, "it costs her (%d)" % Hired.mana())


func _gorm() -> void:
	await _go("gorm")
	await _clear()
	var P: Player = t.player()
	var f := _foe("brute", Hired.m.position + Vector2(50, 0))
	f.dmg = 1.0
	await t.step(80)
	var plain := f.max - f.hp
	t.check(plain > 0 and plain < f.max * .15, "by himself he hits little (%.1f of %.0f)" % [plain, f.max])
	t.check(Hired.mana() > 95, "and spends nothing")
	f.frozen = 3.0
	var hp := f.hp
	for i in 90:
		await t.step(1)
		if hp - f.hp > f.max * .14: break
	t.check(hp - f.hp > f.max * .14, "frozen, he breaks it (%.1f of %.0f)" % [hp - f.hp, f.max])
	await t.shot("hired_gorm.png")
	var at := Hired.m.position
	Mates.hurt(Hired.m, 1.0, "", at + Vector2(20, 0))
	await t.step(4)
	t.check(Vector2(Hired.m.kx, Hired.m.ky).length() < 1, "nobody moves him")


func _bastian() -> void:
	await _go("bastian")
	await _clear()
	var P: Player = t.player()
	P.hp = P.max * .5
	Hired._skill = 0.0
	var hp := P.hp
	await t.step(10)
	t.check(P.hp > hp + P.max * .15, "he mends you (%.0f of %.0f)" % [P.hp - hp, P.max])
	await t.shot("hired_bastian.png")
	hp = P.hp
	P.hp = P.max * .5
	await t.step(60)
	t.check(P.hp < P.max * .6, "and not again for a good while")
	P.hp = -50
	await t.step(4)
	t.check(P.hp > P.max * .25 and Run.mode == "play", "you fall, and he gets you up (%.0f, %s)" % [P.hp, Run.mode])
	await t.step(20)
	await t.shot("hired_raised.png")
	t.check(not Hired.raises(), "once a day")
	Save.d.hired.left -= D.DAY
	Save.d.hired.raised = Save.d.hired.left + D.DAY + 1
	t.check(Hired.raises(), "the next day, again")


func _ranks() -> void:
	await _go("money")
	var d := _pick(_say("bastian"), W.Q_COME)
	t.check(d.text == _tr(AdventurerWords.LOW), "Bastian doesn't go out under a D")
	t.check(not _has(_say("brida"), W.Q_COME), "nor Brida or Gorm")
	Adventurers._d().badge = "C"
	t.check(_pick(_say("bastian"), W.Q_COME).options.size() == D.DAYS.size() + 1, "with a C, he does")
	Adventurers.found("brida", "Us")
	d = _pick(_say("brida"), W.Q_COME)
	t.check(d.options[0].label == _tr(AdventurerWords.FREE_DAY), "yours, a day for nothing")
	d.options[0].fn.call()
	Run.dialog_next = {}
	t.check(Hired.who() == "brida", "and she comes")
	Hired._dies()
	t.check(Adventurers.mate() == "" and Adventurers.group().name == "Us", "left on the ground, the group is a name and an empty chair")
	Run.dialog_next = {}
	t.check(_say("gorm").text == _tr(AdventurerWords.NOT_NOW.gorm), "and the other one won't sit in it")

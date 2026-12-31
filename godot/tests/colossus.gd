extends "res://tests/door.gd"
## "A heap of stones" (v0.119, docs/zona-cantera-misiones.md §3): who starts it, the heap that gets up, the crack their stones open, the
## wedge somebody drives in while you cover them, the water, the three that split it, who falls; it alone, before; and the quarry at work.
## Run one part alone: node tools/godot/test.mjs colossus <part>   (parts named look... only take pictures; bout is a measure)

const MINE := ["due", "ready", "heap", "alone", "morning", "crack", "front", "kneel", "shield", "stop", "bait", "wet", "bucket", "lost", "split", "falls", "deal", "wake", "over", "tobin", "works", "incline", "wagon", "talk",
	"look", "look2", "look3", "look4", "look5", "poses", "hub", "bout", "bout_not"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in MINE)
	for part in MINE:
		if part.begins_with("bout") and not only.has(part): continue
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			Run.fixed_random = -1
			Run.dialog_next = {}
			if t.main.dialog.visible: t.main.dialog.close()
			TranslationServer.set_locale("en")
			await call("_c_" + part)


## Somewhere in it, as the test panel begins it.
func _at(what: String, extra := {}) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268), extra)
	Colossus.rehearse(t.main.world, what)
	await t.step(4)
	_ready_()


func _c() -> Dictionary: return Colossus.w
func _calm() -> void:      # (nobody but the one a check is about)
	for m in Mates.people(): m.cd = 999.0
func _hit(el := "fire", form := "orb") -> void: Combat.hit_enemy(_c().e, 40.0, el, Rules.mods_for(el, form), {"form": form})
func _back(far := 150.0) -> Vector2: return _c().at - Vector2.from_angle(_c().face) * far


func _c_due() -> void:
	await _at("thora")
	t.check(Colossus.due() and Colossus.state() == "", "with the night over, Thora wants to go down")
	t.check(_c().mode == "sleep" and _c().e != null, "and there is a heap of stones at the bottom")
	var said := _hear("thora")
	t.check(said.text == Quarry.T(ColossusWords.T_FIRST.unseen), "she says it")
	t.check(_pick(said, ColossusWords.Q_READY) and _next().text.contains(Quarry.T(ColossusWords.T_READY)), "and what they are taking")
	Run.dialog_next = {}
	t.check(_pick(_hear("thora"), ColossusWords.Q_GO), "you go with them")
	await t.step(6)
	t.check(Colossus.state() == "fight" and Save.d.quests.pile.state == "active", "and down you all are")
	t.check(P.position.distance_to(_c().at) < 520 and Mates.people().all(func(m): return m.position.distance_to(_c().at) < 520), "round the heap, the eight of them")
	t.check(PeopleData.LOG.has("pile") and Save.d.people.thora.log.any(func(q): return str(q).contains("pile")), "the journal knows")
	t.check(Colossus.now().contains("bottom"), "and what comes now: %s" % Colossus.now())


func _c_ready() -> void:
	await _at("lie")
	t.check(OpenDoor.turned() and Colossus.due(), "three days after the lie she calls you as well")
	t.check(_hear("thora").text == Quarry.T(ColossusWords.T_FIRST.turned), "with other words")
	t.check(Mates.by("ansel") == null, "Ansel isn't there")


## Nobody is in it while the quest before says there isn't a creature left: only stones, and solid.
func _c_heap() -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	Quarry.rehearse(t.main.world, "held")
	await t.step(4)
	_ready_()
	t.check(_c().mode == "heap" and _c().e == null, "with the pit empty, it is only stones")
	P.position = _c().at + Vector2(0, 140)
	t.main.world.test_input = {"move": Vector2.UP}
	await t.step(60)
	t.main.world.test_input = {}
	t.check(P.position.distance_to(_c().at) > 60 and _c().mode == "heap", "you can't walk through it, nor does it wake")


## By yourself: it gets up, fights as it always did, can be beaten, and is there again another day.
func _c_alone() -> void:
	await t.from_save("mid", "quarry", _c_free())
	_ready_()
	t.check(Colossus.state() == "" and _c().mode == "sleep", "a heap of stones")
	var was: float = _c().e.hp
	_hit()
	t.check(_c().e.hp < was or _c().mode == "rise", "your magic wakes it")
	P.position = _c().at + Vector2(0, 260)
	safe = true
	t.check(await _until(func(): return _c().mode == "up"), "it gets up when you are near")
	t.check(await _until(func(): return _c().swing > 0, 700), "and fights with its magic")
	was = _c().e.hp
	_hit("water")
	t.check(_c().e.hp < was, "and your magic wears it down")
	_c().e.hp = 0
	await t.step(6)
	t.check(Run.boss_down.has("colossus") and _c().mode == "gone", "beaten, it falls to pieces")
	t.check(Colossus.state() == "", "and nobody has asked for anything")
	Run.boss_down.erase("colossus")
	t.main.world.enter_zone("quarry", _c_free())
	await t.step(3)
	t.check(_c().mode == "sleep", "its stones come together again")


func _c_free() -> Vector2: return Vector2(84.0, 60.0) * T


func _c_morning() -> void:
	await _at("morning")
	t.check(_c().mode == "sleep" and not Colossus.fighting(), "they look at it")
	t.check(await _until(func(): return Mates.by("roald").say_text == Quarry.T(ColossusWords.V_LOOK), 200), "Roald sees good stone")
	t.check(await _until(func(): return _c().mode == "rise", 1200), "his pick wakes it")
	t.check(Colossus._d().awake, "and it stays awake")
	t.check(await _until(func(): return Colossus.fighting(), 300), "the fight begins")
	t.check(Mates.people().all(func(m): return m.position.distance_to(_c().at) > 60), "nobody is under it")
	t.check(Colossus.now().contains("0"), "and the journal counts the wedges")


## Their stones, always at the same place; yours do nothing until then.
func _c_crack() -> void:
	await _at("up")
	safe = true
	P.position = _back(260)
	await t.step(30)
	t.check(Colossus.fighting(), "it is up already")
	_calm()
	var hp: float = _c().e.hp
	_c().crack = 0.0
	_hit()
	t.check(_c().e.hp == hp and _c().crack <= ColossusData.CHIP + .001, "your magic does nothing to it")
	for i in 14: if _c().crack < 1: Colossus.stone()
	t.check(_c().crack >= 1, "fourteen stones open it")
	_c().crack = 0.0
	for m in Mates.people(): m.cd = .1
	var from := Run.time
	t.check(await _until(func(): return _c().crack >= 1 or _c().mode != "up", 3000), "thrown by them, they do (%.2f)" % _c().crack)
	print("   in %.1f s" % (Run.time - from))
	t.check(_c().e.hp == hp, "and it doesn't lose any health by it")


func _open_it() -> void:
	safe = true
	await t.step(20)
	_calm()
	_c().crack = 1.0
	_c().cd = 99.0
	_c().stomp = 99.0
	Colossus._drop_arm()


func _c_front() -> void:
	await _at("up")
	await _open_it()
	P.position = _c().at + Vector2.from_angle(_c().face) * 200
	for i in 3: _hit("fire", "lance")
	t.check(_c().mode == "up", "from the front, its arms are in the way")
	P.position = _back()
	await t.step(1)
	_hit("fire", "lance")
	t.check(_c().mode == "kneel", "from behind, a lance brings it down on its knees")
	await _at("up")
	await _open_it()
	P.position = _back()
	for i in 40: if _c().mode == "up":
		_hit("fire", "channel")
		await t.step(3)
	t.check(_c().mode == "kneel", "and what is held, in a moment")


func _c_kneel() -> void:
	await _at("kneel")
	safe = true
	P.position = _back(330)
	t.check(await _until(func(): return _c().man != null, 60), "somebody runs to it")
	t.check(_c().man.id in ColossusData.WEDGERS, _c().man.id)
	t.check(await _until(func(): return _c().drive > .05, 500), "gets to it")
	var from := Run.time
	_c().cd = 99.0
	t.check(await _until(func(): return _c().wedge == "dry", 400), "and drives the wedge in")
	t.check(absf(Run.time - from - ColossusData.DRIVES) < .6, "in some four seconds (%.1f)" % (Run.time - from))


## The arm comes for whoever is at it. Your shield covers them.
func _c_shield() -> void:
	await _at("kneel")
	safe = true
	P.position = _back(330)
	await _until(func(): return _c().drive > .05, 500)
	var m: Mate = _c().man
	_c().cd = 0.0
	t.check(await _until(func(): return not _c().arm.is_empty(), 60) and _c().arm.at.distance_to(m.position) < 40, "it goes for whoever drives the wedge")
	var tele: Dictionary = _c().arm.tele
	P.position = m.position + (m.position - _c().at).normalized() * 40
	var hp := m.hp
	Run.shield = {"t": 3.0, "age": .5, "ang": (_c().at - P.position).angle(), "half": 1.2, "el": "earth", "mods": {}, "base": 0.0, "dmg": 0.0, "k": 1.0, "touched": {}, "R": 60.0}
	Shields.raise(Run.shield)
	var mine := P.hp
	tele.t = -.01
	Colossus.land(tele)
	Run.TE.erase(tele)
	t.check(m.hp == hp and P.hp == mine, "your shield covers them, and you")
	Run.shield.t = 0.0
	Colossus.land(tele)
	t.check(m.hp < hp, "without it, it lands on them (%d of %d)" % [m.hp, m.max])


func _c_stop() -> void:
	await _at("kneel")
	safe = true
	P.position = _back(330)
	await _until(func(): return _c().drive > .05, 500)
	_c().cd = 0.0
	await _until(func(): return not _c().arm.is_empty(), 60)
	_hit("steel", "lance")
	t.check(_c().arm.is_empty() and not Run.TE.any(func(q): return q.has("colossus")), "a good blow stops the arm")


func _c_bait() -> void:
	await _at("kneel")
	safe = true
	await _until(func(): return _c().drive > .05, 500)
	P.position = _c().at + Vector2.from_angle(_c().face) * 150
	_c().cd = 0.0
	await _until(func(): return not _c().arm.is_empty(), 60)
	t.check(_c().arm.at.distance_to(P.position) < 60, "in front of its eyes, it would rather have you")


func _c_wet() -> void:
	for q in [["water", true], ["steam", true], ["frost", true], ["fire", false], ["plant", false]]:
		await _at("kneel")
		safe = true
		P.position = _back(330)
		_c().wedge = "dry"
		_c().bucket.m = null
		_hit(q[0])
		t.check((Colossus.wedges() == 1) == q[1], "%s: %s" % [q[0], "the wedge swells" if q[1] else "nothing"])
		if q[1]: t.check(await _until(func(): return _c().mode == "up", 200) and _c().crack < .5 and Colossus.wedges() == 1, "it gets up with it in")


func _c_bucket() -> void:
	await _at("kneel")
	safe = true
	P.position = _back(330)
	_c().cd = 99.0
	t.check(_c().bucket.m == Mates.by("berit"), "Berit has the bucket")
	t.check(await _until(func(): return Colossus.wedges() == 1, 1000), "and with nobody else, she wets it")
	t.check(await _until(func(): return _c().bucket.stage == "full" and not _c().bucket.m.busy, 2400), "then she goes and fills it again")


func _c_lost() -> void:
	await _at("kneel")
	safe = true
	P.position = _back(330)
	_c().bucket.m = null
	_c().cd = 99.0
	t.check(await _until(func(): return _c().wedge == "dry", 900), "the wedge is in")
	t.check(await _until(func(): return _c().mode == "up", 1200), "nobody wets it, and it gets up")
	t.check(Colossus.wedges() == 0, "with the wedge shaken out")
	t.check(absf(_c().crack - ColossusData.STAYS) < .15, "and part of the crack still open")


func _c_split() -> void:
	await _at("last")
	t.check(Colossus.wedges() == 2, "with two in")
	await _open_it()
	P.position = _back(180)
	_hit("fire", "lance")
	_c().wedge = "dry"
	var kills: int = Save.d.kills
	_hit("water")
	t.check(Colossus.wedges() == 3 and await _until(func(): return _c().mode == "split", 200), "the third splits it")
	t.check(await _until(func(): return Colossus.state() == "over", 400), "and it is over")
	await t.step(4)
	t.check(_c().mode == "gone" and Save.d.kills == kills + 1 and Run.boss_down.has("colossus"), "a guardian fallen, counted once")
	t.check(Bestiary.rec("colossus").done, "its page is complete")
	t.check(await _until(func(): return t.main.dialog.visible, 500), "Thora has something to say")
	t.check(t.main.dialog._text.text.begins_with("Eight."), t.main.dialog._text.text.left(60))
	t.check(Mates.people().all(func(m): return m.position.distance_to(_c().at) < 330), "and they are all round what is left of it")


## Whoever bleeds with nobody beside them, dies, and is not there afterward.
func _c_falls() -> void:
	await _at("up")
	safe = true
	P.position = _back(420)
	await t.step(20)
	_calm()
	_c().cd = 99.0
	_c().stomp = 99.0
	var m := Mates.by("ansel")
	var o := Mates.by("jory")
	Mates.hurt(m, 9999, "earth", _c().at)
	Mates.hurt(o, 9999, "earth", _c().at)
	t.check(m.mind == "down" and OpenDoor.calls().has(m), "Ansel is on the ground, and calls you")
	P.position = m.position + Vector2(20, 0)
	for k in 200:
		if m.standing(): break
		_c().cd = 99.0
		_c().stomp = 99.0
		P.position = m.position + Vector2(20, 0)
		await t.step(2)
	t.check(m.standing(), "with you beside him, he gets up")
	Mates.hurt(m, 9999, "earth", _c().at)
	for q in Mates.people(): if q != m: q.position = m.position + Vector2(400, 0)
	P.position = m.position + Vector2(-500, 0)
	t.check(await _until(func(): return OpenDoor.fell("ansel"), 900), "alone, he doesn't")
	t.check(Colossus._d().dead == ["ansel"], "and it was here")
	t.check(not OpenDoor.fell("jory"), "the boy always gets up")
	Colossus._d().state = "over"
	Save.d.quests.pile.state = "ready"
	t.check(_hear("thora").text == Quarry.T(ColossusWords.T_OVER.lost), "Thora takes it as you would think")


func _c_deal() -> void:
	await _at("lie")
	Colossus.down()
	await t.step(5)
	_ready_()
	safe = true
	t.check(_c().mode == "up" and not Colossus.fighting(), "it is up already, and you start at the barrier")
	t.check(P.position.distance_to(Colossus.sq(ColossusData.AGAIN)) < 60, "there")
	t.check(Run.E.filter(func(e): return e.trouble == "" and e.def.id != "colossus" and e.position.distance_to(_c().at) < 900).is_empty(), "with none of those that came out with it")
	for m in Mates.people(): if m.id != "berit": m.position = Colossus._free(_back(200) + Vector2.from_angle(hash(m.id)) * 60, 12)
	P.position = _back(300)
	t.check(await _until(func(): return Colossus.fighting(), 60), "near it, with them, it begins")
	t.check(Mates.by("berit").position.distance_to(_c().at) > 1500, "Berit hasn't come")
	t.check(_c().bucket.m == Mates.by("jory") and _c().bucket.stage == "empty", "Jory has to go for the water")
	for m in Mates.people(): if m.id != "berit": m.position = Colossus._free(_back(200) + Vector2.from_angle(hash(m.id)) * 60, 12)
	_c().crack = 1.0
	Colossus._kneel()
	_c().cd = 99.0
	P.position = _back(330)
	t.check(await _until(func(): return Colossus.wedges() == 1, 1100), "and he gets there in time, if nothing goes wrong")


func _c_wake() -> void:
	await _at("last")
	P.position = _back(200)
	await t.step(20)
	t.check(Colossus.fighting(), "in the fight")
	P.hp = -999
	t.check(await _until(func(): return Run.mode == "dead", 60) and await _until(func(): return Run.mode == "play", 400), "you fall")
	await t.step(3)
	t.check(P.position.distance_to(Colossus.sq(ColossusData.AGAIN)) < 80 and Colossus.wedges() == 2 and not Colossus.fighting(), "and wake behind the barrier, with the wedges still in it")
	t.check(_hear("thora").text == Quarry.T(ColossusWords.T_AGAIN), "Thora waits")


func _c_over() -> void:
	await _at("up")
	Colossus._d().merge({"state": "over", "lies": [3600.0, 2500.0]}, true)
	Save.d.quests.pile.state = "ready"
	t.main.world.enter_zone("quarry", Vector2(3650, 2620))
	await t.step(5)
	t.check(_c().mode == "gone" and _c().e == null, "saved in between, it is still in pieces")
	var said := _hear("thora")
	t.check(said.text == Quarry.T(ColossusWords.T_OVER.all), "and she still has it to say")
	_pick(said, ColossusWords.Q_NOW)
	var xp: float = 0.0
	t.check(_pick(_next(), DoorWords.Q_TAKE.get_slice("{", 0)) or _take(_next()), "and now?")
	await t.step(5)
	t.check(Colossus.works() and Save.d.quests.pile.state == "done", "the quarry is at work")
	t.check(Save.d.people.thora.log.size() > 0, "it goes in the journal")
func _take(d: Dictionary) -> bool:
	if d.get("options", []).is_empty(): return false
	d.options[0].fn.call()
	return true


## Tobin asks for a guardian after it has been broken for ever: it counts all the same.
func _c_tobin() -> void:
	await _at("works")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(3)
	Save.d.quests.erase("q2")
	Save.d.quests.erase("q3")
	Save.d.quests.erase("q4")
	Save.d.quests.q1 = {"state": "done", "n": 12}
	_pick(_hear("tobin"), "Accept")
	t.check(Save.d.quests.get("q2", {}).get("state", "") == "ready", "one guardian: it is done already")
	Save.d.quests.q2.state = "done"
	Save.d.quests.q3 = {"state": "done", "n": 1}
	_pick(_hear("tobin"), "Accept")
	t.check(Quests.progress("q4") == "1/4", "all four: %s" % Quests.progress("q4"))


func _c_works() -> void:
	await _at("works")
	t.check(Quarry.line() == 3 and _c().e == null and _c().mode == "", "the barrier is in front of the mine, and nothing gets up")
	t.check(OpenDoor.w.door == "working", "the mine's door is a working one")
	t.check(Quarry.w.gates.size() == 1 and Quarry.w.units.size() > 4, "one gate")
	for m in Mates.people(): t.check(not Run.zone.bad_step(m.position, 11), "%s has where to stand" % m.id)
	P.position = Vector2(73.15, 47.0) * T
	t.check(await _walk_up(), "you get to the mine through its gate")
	await t.step(90)
	for id in ColossusData.HAMMERS: t.check(QuarryWorks.w.beat[id] <= ColossusData.HAMMERS[id] * 1.1, "%s's hammer" % id)
	var s: float = QuarryWorks.w.cart.s
	await t.step(60)
	t.check(QuarryWorks.w.cart.s != s, "the cart goes along the road")
	for k in range(0, int(QuarryWorks.length(ColossusData.CART)), 40): t.check(Heights.level(Run.zone, QuarryWorks.at(ColossusData.CART, k)) == 3 and not Run.zone.bad_step(QuarryWorks.at(ColossusData.CART, k), 16), "and it can (%d, %s)" % [k, QuarryWorks.at(ColossusData.CART, k) / T])
func _walk_up() -> bool:
	t.main.world.test_input = {"move": Vector2.UP}
	var got := await _until(func(): return P.position.y < 40.4 * T, 300)
	t.main.world.test_input = {}
	return got


## The incline: shut by three falls before, open now, for you and for whoever looks for the way.
func _c_incline() -> void:
	for what in ["thora", "works"]:
		await _at(what)
		var bad := 0
		var L := QuarryWorks.length(ColossusData.LINE)
		var last := -1
		for s in range(0, int(L), 24):
			var p := QuarryWorks.at(ColossusData.LINE, s)
			if Run.zone.bad_step(p, 14) and p.distance_to(QuarryWorks.at(ColossusData.LINE, 0)) > 70:
				bad += 1
				if what == "works": print("   shut at ", p / T)
		t.check((bad == 0) == (what == "works"), "%s: %d of its stretches are shut" % [what, bad])


func _c_wagon() -> void:
	await _at("works")
	var far := QuarryWorks._far()
	P.position = QuarryWorks.wagon() + Vector2(-60, 10)
	await t.step(3)
	t.check(Run.talk_to == "quarry:wagon", "at its foot, get in (%s)" % Run.talk_to)
	await t.shot("colossus-wagon.png")
	await t.tap("interact")
	await t.step(30)
	t.check(QuarryWorks.riding(), "in it")
	var from := Run.time
	t.check(await _until(func(): return not QuarryWorks.riding(), 1200), "up it goes")
	t.check(QuarryWorks.w.s == far and Heights.level(Run.zone, P.position) == 3, "to the top, in %.0f s" % (Run.time - from))
	t.check(not Run.zone.bad_step(P.position, P.r), "and you have somewhere to stand")
	P.position = QuarryWorks.at(ColossusData.LINE, 0) + Vector2(-60, 10)
	await t.step(3)
	t.check(Run.talk_to == "quarry:call", "from the other end you ring for it")
	await t.tap("interact")
	t.check(await _until(func(): return QuarryWorks.w.s == 0, 1200), "and down it comes")


func _c_talk() -> void:
	await _at("works")
	for lang in ["en", "es"]:
		TranslationServer.set_locale(lang)
		for id in QuarryData.PEOPLE:
			for k in 12:
				var said := _hear(id)
				if said.is_empty(): t.check(false, id)
			await t.step(1)
	t.check(true, "everybody has something to say")
	Save.d.colossus.dead = ["ansel"]
	Save.d.open_door.dead = ["ansel"]
	var got := {}
	for k in 60: got[_hear("berit").text] = true
	t.check(got.has(Quarry.T(ColossusWords.LOST_ONE.berit[0]) if TranslationServer.get_locale() == "es" else ColossusWords.LOST_ONE.berit[0]), "and one plate too many")


# ---------------------------------------------------------------- pictures

func _pics(n: String) -> void: await t.shot("colossus-" + n + ".png")

func _c_look() -> void:
	await _at("morning")
	await t.step(80)
	await _pics("heap")
	await _until(func(): return _c().st > 11.2, 1200)
	await _pics("pick")
	await _until(func(): return _c().mode == "rise", 1200)
	for i in 3:
		await t.step(36)
		await _pics("rise%d" % i)


func _c_look2() -> void:
	await _at("up")
	safe = true
	P.position = _back(230)
	for i in 6:
		await _until(func(): return not _c().arm.is_empty() and _c().arm.t > _c().arm.total * [.3, .55, .8, .4, .6, .9][i], 400)
		await _pics("up%d" % i)
		await t.step(50)


## Every posture side by side, drawn by hand.
func _c_poses() -> void:
	await _at("works")
	P.position = Vector2(120 * 48, 30 * 48)
	await t.step(5)
	Run.banner.t = 0.0
	var n := Node2D.new()
	n.z_index = 60
	t.main.world.zone.add_child(n)
	n.draw.connect(func():
		n.draw_rect(Rect2(P.position - Vector2(700, 400), Vector2(1400, 800)), Color("#6b645a"))
		var at := func(i: int) -> Vector2: return P.position + Vector2(-440 + 290 * (i % 4), -170 + 330 * (i / 4))
		var up := -PI / 2
		ColossusArt.standing(n, at.call(0), up)
		ColossusArt.standing(n, at.call(1), up, 0, {}, .4, 1, 0, .2)
		ColossusArt.standing(n, at.call(2), up, 0, {"side": 1, "up": 1.0, "out": Vector2(1.95, -.75), "go": 1.0}, .8, 1)
		ColossusArt.standing(n, at.call(3), up, 0, {"side": -1, "up": 0.0, "out": Vector2(-.4, -2.4), "go": 1.0}, 0)
		ColossusArt.standing(n, at.call(4), up, 1.0, {}, 1.0, 1, .5)
		ColossusArt.standing(n, at.call(5), PI / 3, 1.0, {"side": 1, "up": 0.0, "out": Vector2(2.2, .8), "go": 1.0}, 1.0, 2)
		ColossusArt._splits(n, at.call(6), up, 1.0)
		ColossusArt._broken(n, at.call(7), up))
	await t.step(3)
	await _pics("poses")


func _c_look3() -> void:
	await _at("kneel")
	safe = true
	P.position = _back(190)
	await t.step(40)
	await _pics("kneel")
	await _until(func(): return _c().drive > .5, 600)
	await _pics("wedge")
	await _until(func(): return not _c().arm.is_empty() and _c().arm.t > .8, 300)
	await _pics("swipe")
	await _until(func(): return _c().wedge == "dry", 600)
	await t.step(40)
	await _pics("dry")


func _c_look4() -> void:
	await _at("last")
	await _open_it()
	P.position = _back(180)
	await t.step(30)
	await _pics("open")
	_hit("fire", "lance")
	_c().wedge = "dry"
	_hit("water")
	await _until(func(): return _c().mode == "split" and _c().t > 2.75, 400)
	await _pics("split")
	await _until(func(): return _c().mode == "gone", 200)
	await t.step(50)
	await _pics("gone")
	await _until(func(): return t.main.dialog.visible, 500)
	await _pics("thora")


func _c_hub() -> void:
	await _at("works")
	t.main.world.enter_zone("hub", Vector2(1230, 700))
	await t.step(20)
	t.check(Run.zone.id == "hub", "the new stone in Hollowmere")
	await t.shot("colossus-hub1.png")
	t.player().position = Vector2(1960, 1150)
	await t.step(60)
	await t.shot("colossus-hub2.png")


func _c_look5() -> void:
	await _at("works")
	await t.step(30)
	await _pics("works")
	for q in [["mine", 72, 46], ["foot", 96, 54], ["mid", 118, 63], ["rim", 143, 67], ["road", 104, 142], ["pit", 84, 55]]:
		P.position = Colossus._free(Vector2(q[1], q[2]) * T, 12) if q[0] != "mid" else Vector2(q[1], q[2]) * T
		await t.step(30)
		await _pics("works-" + q[0])


## Measures: the whole fight by somebody who shoots the crack and wets the wedges, and covers whoever drives them with the shield
## (bout), or never (bout_not).
func _c_bout_not() -> void: await _c_bout(false)
func _c_bout(covers := true) -> void:
	await _at("up")
	safe = true
	var from := Run.time
	var was := ""
	P.position = _back(240)
	while Colossus.state() == "fight" and Run.time - from < 240:
		if _c().mode != was:
			was = _c().mode
			print("   [%5.1f] %s, %d wedges; down: %s" % [Run.time - from, was, Colossus.wedges(), Mates.people().filter(func(m): return m.mind in ["down", "gone"]).map(func(m): return m.id)])
		P.hp = P.max
		if _c().mode in ["up", "kneel"]: P.position = _back(240)
		if _c().mode == "up" and _c().crack >= 1: _hit("fire", "orb")
		if _c().mode == "kneel" and _c().wedge == "dry": _hit("water")
		var m = _c().man
		if covers and _c().mode == "kneel" and m != null and is_instance_valid(m) and _c().wedge == "":
			P.position = m.position + (m.position - _c().at).normalized() * 30
			Run.shield = {"t": 1.0, "age": .5, "ang": (_c().at - P.position).angle(), "half": 1.2, "el": "earth", "mods": {}, "base": 0.0, "dmg": 0.0, "k": 1.0, "touched": {}, "R": 60.0}
			Shields.raise(Run.shield)
		await t.step(6)
	print("   %.0f s; fallen for good: %s" % [Run.time - from, Colossus._d().dead])

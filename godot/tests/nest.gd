extends RefCounted
## "The nest" (v0.145): the chain between the two, his hands full each time she pulls, his name, the basket, the ring, Hesper, the chain
## opened or nailed, and Corin's crown. node tools/godot/test.mjs nest [pics fight name hand hesper loose nail magic corin shout sold days door panel nobird knot]
var t
const T := 48.0


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var all := {"pics": _pics, "fight": _fight, "name": _name, "hand": _hand, "hesper": _hesper, "loose": _loose, "nail": _nail, "magic": _magic, "corin": _corin, "shout": _shout, "sold": _sold, "days": _days, "door": _door, "panel": _panel, "nobird": _nobird, "knot": _knot, "wide": _wide, "empty": _empty, "talk": _talk}
	var some := false
	for k in all: if OS.get_cmdline_user_args().has(k):
		some = true
		await all[k].call()
	if not some: for k in all: await all[k].call()


func _in(what: String, at := Vector2.ZERO) -> void:
	await t.from_save("mid", "crag", Vector2(60, 40) * T)
	await t.step(2)
	Nest.rehearse(t.main.world, what)
	await t.step(3)
	for e in Run.E.duplicate(): if not Nest.is_it(e) and e.trouble == "":
		Run.E.erase(e)
		e.queue_free()
	if at != Vector2.ZERO: Run.P.position = at * T
	Run.P.hp = Run.P.max
	await t.step(3)


func _until(f: Callable, frames: int) -> bool:
	for i in frames:
		if f.call(): return true
		await t.step(1)
	return f.call()


func _pics() -> void:
	await _in("first", Vector2(60, 20))
	Run.P.iframes = 99
	await _until(func(): return Nest.w.hold > 0 and Nest.w.hold < 2.6, 900)
	t.main.world.player.iframes = 99
	await t.shot("nest_hold.png")
	await _until(func(): return Nest.w.hold <= 0, 300)
	await t.step(70)
	await t.shot("nest_free.png")
	await _in("hand", Vector2(61, 20.5))
	await t.step(30)
	await t.shot("nest_hand.png")
	await _in("door")
	await t.shot("nest_door.png")
	await _in("loose", Vector2(66, 20))
	Nest._d().stones = true
	await t.step(60)
	await t.shot("nest_loose.png")
	await _in("nailed", Vector2(65, 20.6))
	await t.step(60)
	await t.shot("nest_nailed.png")
	await _in("still", Vector2(66, 20))
	await t.step(60)
	await t.shot("nest_still.png")


## The longest of what they say, in its box (run it in Spanish: it is longer).
func _talk() -> void:
	await _in("hesper")
	await t.tap("interact")
	await t.step(30)
	Run.dialog_next = Quests._say(Quests._npc("hesper"), tr(NestWords.H_ONE), [{"label": tr(NestWords.Q_GO), "fn": func(): pass}])
	t.main.dialog.open("hesper")
	await t.step(60)
	await t.shot("nest_talk.png")
	t.check(t.main.dialog.visible, "said")


func _wide() -> void:
	for q in [["first", "a"], ["loose", "b"], ["still", "c"]]:
		await _in(q[0], Vector2(64, 21))
		Run.quiet = true
		t.main.world.camera.zoom = Vector2.ONE * .55
		if q[1] == "a": await _until(func(): return Nest.w.wings > .97, 900)
		else: await t.step(40)
		await t.shot("nest_wide_%s.png" % q[1])
	Run.quiet = false
	t.main.world.camera.zoom = Vector2.ONE * GameWorld.ZOOM


func _fight() -> void:
	await _in("first", Vector2(58, 18))
	var e: Enemy = Nest.w.e
	t.check(e != null and e.aggro and Save.d.quests.has("nest"), "he sees you, and it begins")
	Run.P.iframes = 999
	var a := Nest.sq(NestData.ANCHOR)
	Run.P.position = Vector2(51.6, 20) * T
	var most := 0.0
	var free := 0
	var shots := 0
	for i in 420:
		Run.P.iframes = 9
		await t.step(1)
		most = maxf(most, e.position.distance_to(a))
		shots = maxi(shots, Run.PR.size() + Run.TE.size())
	t.check(most < NestData.CHAIN * T + 12, "no farther than the chain (%.0f of %.0f)" % [most, NestData.CHAIN * T])
	t.check(shots > 0, "but his magic reaches you")
	await _until(func(): return Nest.w.hold > 0, 900)
	t.check(Nest.w.hold > 3.5, "she pulls")
	t.check(Run.TE.any(func(x): return x.dmg > e.dmg * 1.4), "the chain goes tight between them")
	var was := e.hp
	Combat.deal(e, 10, Color.WHITE, true)
	var full := was - e.hp
	var at := e.position
	await t.step(60)
	t.check(e.position.distance_to(at) < 40, "he holds her, and doesn't move")
	await _until(func(): return Nest.w.hold <= 0, 300)
	was = e.hp
	Combat.deal(e, 10, Color.WHITE, true)
	t.check(full > (was - e.hp) * 2, "and is hit much harder meanwhile (%.1f, %.1f)" % [full, was - e.hp])
	# on the chain when it goes tight
	await _until(func(): return Nest.w.hold > 0, 900)
	Run.P.iframes = 0
	Run.P.hp = Run.P.max
	Run.P.position = a.lerp(e.position, .5)
	var from := Run.P.position
	await t.step(80)
	t.check(Run.P.hp < Run.P.max and Run.P.position.distance_to(from) > 25, "it takes whoever is on it (%.0f)" % Run.P.position.distance_to(from))


func _name() -> void:
	await _in("first", Vector2(58, 18))
	var e: Enemy = Nest.w.e
	Run.P.iframes = 99
	t.check(e.shown_name() == tr("Tempest Lord"), "nobody knows his name")
	await _until(func(): return Run.talk_to == "nest:call", 400)
	t.check(Run.talk_to == "nest:call", "you can call him (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Nest.w.look > 4 and e.shown_name() == NestWords.NAME, "he stops and looks at you")
	var p := e.position
	await t.step(100)
	t.check(e.position.distance_to(p) < 6, "still")
	await _until(func(): return Nest.w.look <= 0, 400)
	t.check(Nest.near(Run.P.position) != "nest:call", "only once")
	Run.P.position = Vector2(59, 17) * T
	await _until(func(): return Run.talk_to == "nest:put", 60)
	await t.tap("interact")
	var b := Nest.basket()
	t.check(b != Vector2.ZERO and Nest._d().basket == "left", "the basket on the ground")
	var near_ := 1e9
	Run.P.position = b
	for i in 500:
		Run.P.iframes = 9
		await t.step(1)
		if i > 90 and Nest.w.hold <= 0: near_ = minf(near_, e.position.distance_to(b))
	t.check(near_ > NestData.BASKET_R - 24, "he doesn't tread there (%.0f)" % near_)
	Combat.deal(e, 99999, Color.WHITE, true)
	await t.step(2)
	if e != null and is_instance_valid(e) and e.hp <= 0 and Nest._d().ivo == "": await t.step(30)
	t.check(Nest._d().ivo == "fell" and not Nest.alive(), "he falls")
	t.check(Nest._d().at.size() == 2, "and stays there")


func _hand() -> void:
	await _in("hand", Vector2(62, 18.2))
	t.check(Run.talk_to == "nest:hand", "his hand (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Nest._d().ivo == "open" and Nest.w.say != "", "the ring")
	await t.step(40)
	await t.shot("nest_ring.png")
	await t.step(5)
	t.check(Run.talk_to == "nest:stones", "stones (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Nest._d().stones, "over him")
	t.check(T_name() == NestWords.NAME, "his page has his name")
	t.main.world.enter_zone("crag", Vector2(60, 30) * T)
	await t.step(4)
	t.check(not Run.E.any(func(e): return Nest.is_it(e)), "he isn't there again")
func T_name() -> String: return Bestiary.name_of("tempest")


func _ask(id: String) -> Dictionary: return Quests.talk(id, func(): Run.dialog_next = {}, func(): pass)
func _pick(d: Dictionary, label: String) -> Dictionary:
	for o in d.options: if o.label == tr(label):
		o.fn.call()
		var next: Dictionary = Run.dialog_next
		Run.dialog_next = {}
		return next
	t.check(false, "%s is among %s" % [label, d.options.map(func(o): return o.label)])
	return {"options": []}


func _hesper() -> void:
	await _in("hesper")
	t.check(Run.talk_to == "hesper", "Hesper (%s, %s, %s, fight %s, %s)" % [Run.talk_to, Run.people.hesper.at / T, Run.P.position / T, Run.fight, Kite.w.keys()])
	var d := _pick(_ask("hesper"), NestWords.Q_BASKETS)
	d = _pick(d, NestWords.Q_GO)
	d = _pick(d, NestWords.Q_GO)
	t.check(Nest._d().story and Nest._d().basket == "got" and Save.d.quests.nest.state == "active", "the whole story, and the basket")
	await _in("tell")
	d = _pick(_pick(_ask("hesper"), NestWords.Q_BEEN), NestWords.Q_LIE)
	t.check(d.text == tr(NestWords.H_LIE) and Nest._d().told == "lie", "a lie")
	t.check(_ask("hesper").text in NestWords.H_LIED.map(func(s): return tr(s)), "she goes on with it")
	_pick(_ask("hesper"), NestWords.Q_LATE)
	t.check(Nest.told(), "and it can be put right")
	await _in("tell")
	d = _pick(_pick(_ask("hesper"), NestWords.Q_BEEN), NestWords.Q_TRUTH)
	t.check(d.text == tr(NestWords.H_TRUTH) and Save.d.quests.nest.state == "active", "the truth; the chain is still to be settled")
	Save.d.played += KarmaData.DAY
	Run.P.position = Nest.sq(NestData.HESPER_DOOR) + Vector2(-34, 20)
	await t.step(5)
	t.check(Nest.near(Run.P.position) == "nest:basket", "the next day, her basket on the door")
	await t.shot("nest_basket.png")


func _loose() -> void:
	await _in("chain", Vector2(63.4, 20.3))
	t.check(Run.talk_to == "nest:chain", "the chain (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(t.main.dialog.visible, "what to do with it")
	t.main.dialog.close()
	_pick(_ask("nest:chain"), NestWords.C_LOOSE)
	t.check(Nest._d().plan == "loose" and Nest.chain() == "", "you say it, and then you do it")
	Run.P.position = Nest.sq(NestData.ANCHOR) + Vector2(-50, 46)
	await t.step(5)
	t.check(Run.talk_to == "nest:shackle", "the shackle (%s)" % Run.talk_to)
	await t.tap("interact")
	t.main.world.test_input = {"hold": true}
	Nest.w.work = true
	await t.step(120)
	await t.shot("nest_work.png")
	await _until(func(): return Nest.chain() == "loose", 1500)
	t.main.world.test_input = {}
	t.check(Nest.chain() == "loose", "open")
	t.check(Nest.door_free() and Nest.holds({"to": "spire1"}) == "", "the Spire opens")
	await _in("chain", Vector2(65.6, 57.4))
	Nest.settle("loose")
	await t.step(5)
	t.check(_ask("corin").text == tr(NestWords.R_LOOSE), "Corin")
	Nest._d().told = "truth"
	Nest._check()
	t.check(Save.d.quests.nest.state == "done", "done")
	await t.step(60)
	t.check(Purse._d().paid.has("nest"), "paid")


func _nail() -> void:
	await _in("chain", Vector2(63.4, 20.3))
	_pick(_ask("nest:chain"), NestWords.C_NAIL)
	await t.step(5)
	t.check(Run.talk_to == "nest:hammer", "the anchor (%s)" % Run.talk_to)
	t.main.world.test_input = {"hold": true}
	Nest.w.work = true
	Nest.w.from = Run.P.position
	await _until(func(): return Nest.chain() == "nailed", 900)
	t.main.world.test_input = {}
	t.check(Nest.chain() == "nailed", "nailed")
	Run.P.position = Vector2(65.6, 57.4) * T
	await t.step(5)
	_pick(_ask("corin"), NestWords.Q_EAT)
	await t.step(10)
	t.check(Nest._d().dined and Save.d.rested > 100, "dinner")
	Run.P.position = Vector2(63.4, 20.3) * T
	await t.step(5)
	t.check(Run.talk_to == "nest:chain", "and it can still be opened")
	Save.d.seals.append("gales")
	var d := _pick(_ask("nest:chain"), NestWords.C_LOOSE)
	t.check(d.text == tr(NestWords.C_WARN), "with the Spire open, it warns you")


func _magic() -> void:
	await _in("chain", Vector2(63.4, 20.3))
	Nest.hit(null, "steel", "orb")
	t.check(Nest.w.k == 0 and Nest.chain() == "", "a spell alone decides nothing")
	_pick(_ask("nest:chain"), NestWords.C_LOOSE)
	for el in ["water", "steel", "fire", "frost"]:
		var was: float = Nest.w.k
		Nest.hit(Nest.w.ent, el, "orb")
		t.check((Nest.w.k > was or Nest.chain() == "loose") == (el != "water"), "%s on the shackle" % el)
		await t.step(25)
	t.check(Nest.chain() == "loose", "three blows")


func _corin() -> void:
	await _in("corin")
	Run.P.position = Nest.sq(NestData.CORIN) + Vector2(-20, 52)
	await t.step(4)
	t.check(Run.talk_to == "corin", "on the last bridge (%s, %s)" % [Run.talk_to, Run.people.corin.at / T])
	await t.shot("nest_corin.png")
	var d := _pick(_ask("corin"), NestWords.Q_CRACK)
	t.check(d.text == tr(NestWords.R_ASK), "what he wants")
	t.check(_pick(d, NestWords.Q_THINK).is_empty() and _ask("corin").text == tr(NestWords.R_AGAIN), "you can think about it")
	_pick(_ask("corin"), NestWords.Q_NO)
	t.check(Nest._d().corin == "no", "no")
	t.check(Nest.home("corin") != null, "he stays while you're there")
	Run.P.position = Vector2(60, 29) * T
	await t.step(5)
	t.check(Nest.home("corin") == null and Run.people.corin.at.distance_to(Vector2(83.4, 72.2) * T) < 60, "and then he goes home, and doesn't insist")
	await _in("corin")
	_pick(_pick(_ask("corin"), NestWords.Q_CRACK), NestWords.Q_YES)
	t.check(Nest.w.trap.step == "put", "yes")


func _crown() -> void:
	await _in("trap")
	Run.P.position = Nest.sq(NestData.SPOT) + Vector2(40, 0)
	await t.step(5)
	t.check(Run.talk_to == "nest:crown", "a crown on the ground (%s)" % Run.talk_to)
	var had := Purse.coins()
	await t.tap("interact")
	t.check(Purse.coins() == had - 1, "yours")
	await t.step(120)
	t.check(Nest.w.trap.step == "back", "she doesn't come while you're by it")
	Run.P.position = Nest.sq(NestData.SPOT) + Vector2(190, 20)


func _shout() -> void:
	await _crown()
	await _until(func(): return Nest.w.trap.step == "waits", 400)
	await t.step(10)
	await t.shot("nest_waits.png")
	t.check(Run.talk_to == "nest:shout", "you can shout (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Nest._d().corin == "scared" and Save.d.chick.wary and not Chick.lost(), "she lives")
	await t.step(240)
	t.check(Nest.w.trap.is_empty() and Nest.chain() == "", "and nothing is settled")


func _sold() -> void:
	await _crown()
	var k: float = Save.d.karma
	await _until(func(): return Nest.w.trap.is_empty() or Nest.w.trap.step == "net", 900)
	await t.step(50)
	await t.shot("nest_net.png")
	await _until(func(): return Nest.chain() == "sold", 600)
	t.check(Nest.chain() == "sold" and Chick.lost() and not Chick.friend(), "sold")
	t.check(Save.d.karma < k - 20, "it weighs")
	await _until(func(): return t.main.dialog.visible, 200)
	t.check(t.main.dialog.visible, "Corin has something to say")
	t.main.dialog.close()
	Save.d.played += KarmaData.DAY * 1.1
	var d := _ask("corin")
	t.check(d.text == tr(NestWords.R_KNOT), "the next day, the knot")
	d.options[0].fn.call()
	t.check(Artifacts.has("knot"), "yours")


func _days() -> void:
	await _in("sold")
	t.check(Nest.breath() == 1.0, "she pulls all afternoon")
	Save.d.played += KarmaData.DAY * 1.1
	t.check(Nest.breath() == .5, "less, the next day")
	Save.d.played += KarmaData.DAY
	Peaks.w.t = 100.0
	var blows := false
	for i in 900:
		await t.step(1)
		if Peaks.gust(Run.P.position)[0] != "": blows = true
	t.check(not blows and Nest.breath() == 0.0, "and then no air")
	for id in NestWords.AFTER.sold: t.check(_ask(id).text == tr(NestWords.AFTER.sold[id][0]) or id == "corin", "%s: %s" % [id, _ask(id).text])


func _door() -> void:
	await _in("door")
	t.check(Run.talk_to == "nest:door", "the chain in the door (%s)" % Run.talk_to)
	t.main.world.test_input = {"move": Vector2.UP}
	await t.step(140)
	t.main.world.test_input = {}
	t.check(Run.zone.id == "crag" and Save.d.quests.has("nest"), "it doesn't open, and it sends you up")
	Nest.settle("nailed")
	t.main.world.test_input = {"move": Vector2.UP}
	await _until(func(): return Run.zone.id == "spire1", 400)
	t.main.world.test_input = {}
	t.check(Run.zone.id == "spire1", "now it does")


func _panel() -> void:
	for what in ["door", "hesper", "first", "hand", "chain", "tell", "corin", "trap", "nailed", "loose", "sold", "still"]:
		await _in(what)
		await t.step(20)
		t.check(Run.zone.id == "crag" and Nest.on() and Run.P.drop.is_empty(), "%s (%s)" % [what, Run.P.position / T])
		t.check(Nest.now() != "", Nest.now())


func _nobird() -> void:
	await _in("chain", Vector2(62, 20))
	Save.d.erase("chick")
	t.main.world.enter_zone("crag", Vector2(60, 24) * T)
	await t.step(3)
	t.check(Nest.w.guest != Vector2.ZERO, "the young one, by her mother")
	await t.shot("nest_guest.png")
	Run.P.position = Nest.w.guest + Vector2(-120, 120)
	await _until(func(): return Nest.w.guest == Vector2.ZERO, 500)
	t.check(Nest.w.guest == Vector2.ZERO, "goes off down the mountain")
	Run.P.position = Vector2(65.6, 57.4) * T
	await t.step(5)
	t.check(_pick(_ask("corin"), NestWords.Q_CRACK).text == tr(NestWords.R_NOBIRD), "Corin knows of her")


func _knot() -> void:
	await _in("first", Vector2(58, 18))
	Artifacts.give("knot")
	Save.d.artifacts.worn = ["knot"]
	Run.P.iframes = 999
	await _until(func(): return Run.PR.any(func(p): return p.team == "enemy"), 900)
	Artifacts.full = 1.0
	Artifacts.use()
	var p: Dictionary = Run.PR[0]
	var at := Vector2(p.x, p.y)
	await t.step(60)
	t.check(Run.PR.has(p) and Vector2(p.x, p.y) == at, "it hangs in the air")
	await t.shot("nest_knot.png")
	await t.step(150)
	t.check(not Run.PR.has(p) or Vector2(p.x, p.y) != at, "and goes on")


## Once she has flown, you can walk into her nest over the planks, and only there.
func _empty() -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T)
	Skies.rehearse(t.main.world, "calma")
	await t.step(5)
	t.main.world.enter_zone("crag", Vector2(65.6, 19.6) * T)
	await t.step(5)
	for e in Run.E.duplicate(): if e.trouble == "":
		Run.E.erase(e)
		e.queue_free()
	var way: Vector2 = Nest.sq([70.4, 13.2]) - Nest.sq([66.6, 18.8])
	t.check(range(36).all(func(i): return not Run.zone.bad_step(Nest.sq([66.6, 18.8]) + way * i / 35.0, 13)), "you can walk in over the planks")
	Run.P.position = Nest.sq([70.4, 13.2])
	await t.step(20)
	await t.shot("nest_empty.png")
	var shut := 0
	for i in 26:
		var r := Vector2.from_angle(i * TAU / 26) * Vector2(NestData.RIM[0], NestData.RIM[1]) * T
		if Run.zone.bad_step(Nest.sq(NestData.NEST) + r, 13): shut += 1
	t.check(shut >= 20 and shut <= 25, "and its rim is shut elsewhere (%d of 26)" % shut)

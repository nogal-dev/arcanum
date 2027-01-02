extends RefCounted
## The adventurers' hunts and the two loads (v0.170): each creature's rule, its two endings, the trail, and what is paid.

const H := preload("res://data/hunt_data.gd")
const W := preload("res://data/hunt_words.gd")
const PARTS := ["board", "iron", "iron_back", "iron_cold", "beats", "beats_out", "heap", "heap_back", "ember", "ice", "looks", "company", "book"]
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for p in PARTS: if only.is_empty() or only.has(p): await call("_" + p)


func _go(what: String) -> void:
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	Run.dialog_next = {}
	Adventurers.rehearse(t.main.world, what)
	await t.step(20)


func _at(p: Vector2) -> void:
	Run.P.position = p
	Run.P.velocity = Vector2.ZERO
	await t.step(3)


func _key() -> void: await t.tap("interact")
func _say(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _hit(el: String, form := "orb", dmg := 100.0) -> float:
	var e := Hunts.beast()
	var was := e.hp
	e.st.merge({"fire": 0.0, "water": 0.0, "frost": 0.0, "steam": 0.0, "sand": 0.0, "plant": 0.0, "lightning": 0.0, "wind": 0.0, "earth": 0.0, "steel": 0.0}, false)
	seed(3)
	Combat.hit_enemy(e, dmg, el, Rules.mods_for(el, form), {"form": form})
	return was - e.hp
func _safe() -> void:
	Run.P.max = 99999.0
	Run.P.hp = 99999.0


## Walks the trail, looks at the four signs, and comes to the lair.
func _trail(id: String) -> void:
	var h := Hunts.place(id)
	for i in 4:
		await _at(Hunts.sq(h.signs[i]) + Vector2(0, 30))
		t.check(Run.talk_to == "adv:sign-%d" % i, "%s: there is something to look at (%d: %s)" % [id, i, Run.talk_to])
		var said: Dictionary = _say("adv:sign-%d" % i)
		t.check(said.text != "" and Adventurers.mine(id).signs.size() == i + 1, "and it is noted")
	t.check(Adventurers.notes(AdventurerData.QUEST).size() == 4, "four notes")


func _pays(id: String, how: String, pay: int) -> void:
	t.check(Adventurers.mine(id).get("state", "") == "back" and Hunts.end(id) == how, "%s: over, %s" % [id, how])
	t.check(Bestiary.stage(H.BEAST[id]) == Bestiary.UNDERSTOOD, "its page is finished")
	var had := Purse.coins()
	Run.dialog_next = {}
	AdventurerTalk._paid(id, Quests._npc("odile"), func(): pass, func(): pass)
	t.check(Purse.coins() - had == pay, "%s: %d crowns (%d)" % [id, pay, Purse.coins() - had])
	t.check(not Adventurers._can(id), "and it never goes up again")


func _board() -> void:
	await _go("board")
	Save.d.beasts.erase("imp")
	Save.d.beasts.erase("rimeling")
	t.check(not Adventurers._can("iron") and not Adventurers._can("beats"), "not before you know the ordinary ones")
	for k in ["imp", "rimeling"]: Bestiary._open(k, "cinder")
	Save.d.went = ["rime"]
	Adventurers._d().done["hole"] = [1, 0]
	t.check(Adventurers._can("iron") and Adventurers._can("beats") and Adventurers._can("ember") and Adventurers._can("iceblock"), "then they can go up")
	t.check(not Adventurers._can("heap") and Adventurers.bars("heap") == AdventurerWords.RANK_C, "the Heap is for rank C")
	Adventurers._d().day = -1
	Adventurers._d().up = []
	Adventurers.deal()
	print("   up: ", Adventurers._d().up)
	t.check(Adventurers._d().up.size() == AdventurerData.UP.size() and Adventurers._d().up.any(func(i): return i in ["iron", "beats"]), "one hunt among them")
	Adventurers._d().up = ["iron", "beats", "ember", "iceblock", "hole"]
	Run.front_now = "board"
	await t.step(50)
	await t.shot("hunt-board.png")
	var f = t.main.front.scene
	if f != null:
		for id in ["iron", "beats", "heap", "ember", "iceblock"]:
			f.at = id
			f.big = id
			f._near = 0.0
			await t.step(30)
			await t.shot("hunt-paper-%s.png" % id)


func _iron() -> void:
	await _go("iron")
	_safe()
	var e := Hunts.beast()
	t.check(e != null and not Hunts.cold() and e.shown_name() == t.main.tr("The iron salamander"), "she is there")
	await t.step(10)
	await t.shot("hunt-iron-0.png")
	await _trail("iron")
	await _at(e.position + Vector2(-190, 40))
	await t.step(20)
	t.check(e.aggro, "from close she minds you")
	var cold := _hit("steel")
	await t.shot("hunt-iron-1.png")
	Hunts.w.heat = 1.0
	var hot := _hit("steel")
	t.check(hot > cold * 10, "cold nothing gets in: %.1f, hot %.1f" % [cold, hot])
	Hunts.w.heat = 0.0
	for i in 3: _hit("fire", "orb", 1.0)
	t.check(Hunts.w.heat >= H.RED, "three of fire and she is red hot (%.2f)" % Hunts.w.heat)
	await t.step(6)
	t.check(e.sp > e.def.sp * 1.6, "and she runs")
	await t.shot("hunt-iron-2.png")
	_hit("water", "orb", 1.0)
	t.check(Hunts.w.heat == 0, "water puts her out")
	Hunts.w.heat = 1.0
	e.hp = 1.0
	_hit("steel")
	await t.step(20)
	await t.shot("hunt-iron-3.png")
	_pays("iron", "dead", 80)


## Led to the lava by walking, and then let be.
func _iron_back() -> void:
	await _go("iron")
	_safe()
	var e := Hunts.beast()
	# stand where the river is between you and her
	var edge := Vector2.INF
	for k in range(0, 60):
		for i in 24:
			var q := e.position + Vector2.from_angle(TAU * i / 24) * k * 24
			if edge == Vector2.INF and t.main.world.zone.in_lava(q): edge = q
	print("   lava at ", edge / 48.0, " she at ", e.position / 48.0)
	await _at(edge + (edge - e.position).normalized() * 30)
	Run.P.iframes = 99.0
	e.aggro = true
	var n := 0
	while Hunts.beast() != null and n < 3000:
		await t.step(10)
		n += 10
		_safe()
		if n % 200 == 0: print("   %.1f s heat %.2f home %s at %s" % [n / 60.0, Hunts.w.heat, Hunts.w.home, e.position / 48.0])
		if n == 400: await t.shot("hunt-iron-4.png")
	await t.step(20)
	await t.shot("hunt-iron-5.png")
	_pays("iron", "alive", 50)


func _iron_cold() -> void:
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	Save.d.porter = {"state": "done", "shut": true, "how": "broken"}
	print("   cold: ", Porter.cold())
	if not Porter.cold(): return t.check(false, "the river has gone out")
	Adventurers.rehearse(t.main.world, "iron")
	await t.step(20)
	_safe()
	await _trail("iron")
	var e := Hunts.beast()
	await t.step(240)
	t.check(Hunts.w.heat > .5, "the springs heat her (%.2f)" % Hunts.w.heat)
	await _at(e.position + Vector2(30, -80))
	await t.shot("hunt-iron-6.png")


func _beats() -> void:
	await _go("beats")
	_safe()
	var e := Hunts.beast()
	await t.shot("hunt-beats-0.png")
	await _trail("beats")
	await _at(e.position + Vector2(-150, 30))
	await t.step(20)
	var dry := _hit("steel")
	e.st.water = 5.0
	Hunts.w.beat = .02
	await t.step(4)
	t.check(e.frozen > 2, "wet, its beat freezes it (%.1f)" % e.frozen)
	await t.shot("hunt-beats-1.png")
	var held := _hit("steel")
	t.check(held > dry * 3, "frozen it breaks: %.1f, before %.1f" % [held, dry])
	# you too
	Run.P.st.water = 3.0
	Hunts.w.beat = .02
	await t.step(4)
	t.check(Run.P.frozen > 0, "and you, if you are wet")
	await t.step(100)
	# the pools do it without any water of yours
	e.frozen = 0
	e.st.water = 0
	var pool := Hunts.sq(H.HUNTS.beats.pools[0])
	e.position = pool
	Hunts.w.stiff = -99.0
	Hunts.w.beat = 1.0
	await t.step(6)
	t.check(e.st.water > 0, "the thaw's water wets it")
	Hunts.w.beat = .02
	await t.step(3)
	t.check(e.frozen > 2, "and it freezes")
	await t.shot("hunt-beats-2.png")
	e.hp = 1.0
	_hit("steel")
	await t.step(10)
	await t.shot("hunt-beats-3.png")
	t.check(not Treasures.has("splinter"), "the splinter broke")
	_pays("beats", "dead", 80)


func _beats_out() -> void:
	await _go("beats")
	_safe()
	var e := Hunts.beast()
	await _at(e.position + Vector2(-60, 0))
	e.st.water = 5.0
	Hunts.w.beat = .02
	await t.step(4)
	await _at(e.position + Vector2(-56, 0))
	Run.P.frozen = 0
	await t.step(2)
	t.check(Run.talk_to == "adv:pull", "you can reach it (%s)" % Run.talk_to)
	await _key()
	await t.step(15)
	await t.shot("hunt-beats-4.png")
	t.check(Hunts.beast() == null and Treasures.has("splinter"), "it is out")
	_pays("beats", "alive", 50)


func _heap() -> void:
	await _go("heap")
	_safe()
	var e := Hunts.beast()
	await t.shot("hunt-heap-0.png")
	await _trail("heap")
	await _at(e.position + Vector2(170, 20))
	await t.step(30)
	await t.shot("hunt-heap-1.png")
	var whole := _hit("steel")
	t.check(Hunts.w.loose == 0, "steel doesn't part it")
	await t.step(6)
	_hit("wind", "orb", 1.0)
	t.check(Hunts.w.loose > 0, "wind does")
	await t.step(40)
	await t.shot("hunt-heap-2.png")
	var apart := _hit("steel")
	t.check(apart > whole * 5, "together %.1f, apart %.1f" % [whole, apart])
	await t.step(2)
	t.check(Hunts.w.voles.size() == Hunts._left(e) and Hunts.w.voles.size() < H.MANY, "fewer: %d" % Hunts.w.voles.size())
	Hunts.w.loose = .02
	await t.step(12)
	_hit("wind", "orb", 1.0)
	t.check(Hunts.w.loose == 0 and Hunts.w.tight > 0, "just closed, nothing parts it")
	# its two blows
	var hurt := 0.0
	for a in 2:
		Hunts.w.act = ""
		e.atk_idx = a
		e.cd = 0
		await _at(e.position + Vector2(100 if a == 0 else 200, 0))
		Run.P.hp = Run.P.max
		Run.P.iframes = 0
		await t.step(4)
		t.check(Hunts.w.act == ["rear", "aim"][a], "blow %d (%s)" % [a, Hunts.w.act])
		await t.step(50)
		await t.shot("hunt-heap-%d.png" % (3 + a))
		await t.step(24)
		hurt = Run.P.max - Run.P.hp
		t.check(hurt > 0, "it lands: %.0f" % hurt)
	e.hp = e.max * .15
	Hunts.w.loose = 3.0
	_hit("steel")
	await t.step(20)
	await t.shot("hunt-heap-5.png")
	_pays("heap", "dead", 120)


func _heap_back() -> void:
	await _go("heap")
	_safe()
	var e := Hunts.beast()
	await _at(e.position + Vector2(100, 0))
	_hit("wind", "orb", 1.0)
	Hunts.w.loose = 30.0
	for k in 2:
		var ok := false
		for i in 30:
			var whites: Array = Hunts.w.voles.filter(func(v): return v.c < 0)
			Run.P.position = e.position + whites[0].p
			Run.P.velocity = Vector2.ZERO
			await t.step(2)
			if Run.talk_to == "adv:catch":
				await _key()
				ok = true
				break
		t.check(ok and Hunts.w.caught.size() == k + 1, "white one %d" % (k + 1))
	t.check(Hunts.w.lead, "they come with you")
	t.check(Adventurers.step("heap") == W.SHORT_LEAD, "and the journal says it")
	Hunts.w.loose = 0.0
	# walked back along its own trail
	var way: Array = H.HUNTS.heap.trail.duplicate()
	way.reverse()
	var n := 0
	for q in way:
		var to := Hunts.sq(q)
		while Run.P.position.distance_to(to) > 8 and n < 4000:
			Run.P.position = Run.P.position.move_toward(to, 190.0 / 60)
			await t.step(1)
			n += 1
			if n == 500: await t.shot("hunt-heap-6.png")
	await t.step(60)
	print("   %d frames, it is %.0f away" % [n, e.position.distance_to(Run.P.position)])
	t.check(Run.talk_to == "adv:free", "here you can put them down (%s)" % Run.talk_to)
	await _key()
	await t.step(30)
	await t.shot("hunt-heap-7.png")
	_pays("heap", "alive", 80)


func _ember() -> void:
	await _go("ember")
	t.check(not Adventurers.loaded() and Adventurers.step("ember") == W.SHORT_FROM.ember, "first you fetch it")
	await _at(Hunts.sq(H.LOADS.ember.at) + Vector2(0, 60))
	t.check(Run.talk_to == "adv:load_ember", "at their fire (%s)" % Run.talk_to)
	await _key()
	t.check(Adventurers.loaded(), "it is on your back")
	Run.E.clear()
	await _at(Hunts.sq(H.LOADS.ember.at) + Vector2(-150, 160))
	await t.step(300)
	var k: float = Adventurers.mine("ember").k
	t.check(k > .7 and k < .85, "five seconds: %.2f" % k)
	await t.shot("hunt-ember.png")
	Input.action_press("interact")
	await t.step(70)
	Input.action_release("interact")
	t.check(Adventurers.mine("ember").k > .95, "blown on: %.2f" % Adventurers.mine("ember").k)
	Hunts.jolt("ember", -2.0)
	t.check(not Adventurers.loaded() and Adventurers.active("ember"), "out: back for another")
	Hunts.load_up("ember")
	var d: Dictionary = _say("harl")
	t.check(d.text == t.main.tr(W.TO.harl), "Harl wants it")
	d.options[0].fn.call()
	t.check(Adventurers.mine("ember").state == "back" and Adventurers.pay_of("ember") == 40, "and it is paid")


func _ice() -> void:
	await _go("iceblock")
	await _at(Hunts.sq(H.LOADS.iceblock.at) + Vector2(0, 60))
	t.check(Run.talk_to == "adv:load_iceblock", "by the cut blocks (%s)" % Run.talk_to)
	await _key()
	Run.E.clear()
	await t.step(120)
	t.check(Adventurers.mine("iceblock").k == 1, "in the snow it keeps")
	await t.shot("hunt-ice.png")
	Adventurers.mine("iceblock").k = .5
	t.check(Adventurers.pay_of("iceblock") == 23, "half of it, half the money (%d)" % Adventurers.pay_of("iceblock"))
	var d: Dictionary = _say("ysolde")
	t.check(d.text == t.main.tr(W.TO.ysolde), "Ysolde wants it")
	Adventurers.mine("iceblock").k = .2
	t.check(_say("ysolde").text == t.main.tr(W.TO.ysolde_little), "even a little")


func _looks() -> void:
	await _go("iron")
	for id in ["ironimp", "beatling", "heap"]: Bestiary.complete(id)
	t.check(["ironimp", "beatling", "heap"].all(func(id): return Bestiary.tier(id) == "elite" and Bestiary.sized(id) == 3), "one of each is enough")


## With somebody you have paid: they fight it too, and it goes for them.
func _company() -> void:
	for id in ["iron", "beats", "heap"]:
		await _go(id)
		Save.d.hired = {"id": "hobb", "left": 2400.0, "mana": 100.0}
		var e := Hunts.beast()
		await t.main.world.enter_zone(Run.zone.id, e.position + Vector2(-210, 30))
		_safe()
		await t.step(500)
		e = Hunts.beast()
		t.check(Hired.here() and e != null and e.aggro and e.hp < e.max, "%s: Hobb is at it (%.0f of %.0f)" % [id, e.hp if e != null else -1.0, e.max if e != null else 0.0])
		await t.shot("hunt-with-%s.png" % id)


## Their pages, and the splinter's.
func _book() -> void:
	await _go("iron")
	Save.d.been = ["cinder", "rime", "marsh"]
	for id in ["ironimp", "beatling", "heap"]:
		var r := Bestiary._open(id, Run.zone.id)
		r.n = 1
		r.lv = 5
		for a in Bestiary.attacks(id): r.atk[Bestiary.key(id, a.el, a.form)] = Bestiary.need(id)
		r.facts = BestiaryData.FACTS[id].map(func(f): return f[0])
		r.done = true
		t.main.book.open_section("journal", "beasts")
		t.main.book.gsel = id
		t.main.book.refresh()
		await t.step(60)
		await t.shot("hunt-page-%s.png" % id)
		t.main.book.close()
		await t.step(40)
	Treasures.give("splinter")
	t.main.book.open_section("self", "treasures")
	t.main.book.gsel = "splinter"
	t.main.book.refresh()
	await t.step(60)
	await t.shot("hunt-page-splinter.png")
	t.main.book.close()
	await t.step(20)

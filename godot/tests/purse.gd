extends RefCounted
## Money (0.1): chests, what quests and people pay, potions and those who sell them, and the felt soles.
## Run one part alone: node tools/godot/test.mjs purse <part>

const PARTS := ["data", "places", "chests", "camp", "pay", "thanks", "drink", "shop", "soles", "look"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	var only := args.filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			TranslationServer.set_locale("es" if args.has("es") else "en")
			await call("_" + part)


func _labels(d: Dictionary) -> Array: return d.options.map(func(o): return o.label)
## What someone would say now, with what the purse adds.
func _talk(npc: String) -> Dictionary: return Purse.talk(npc, {"name": npc, "text": "...", "options": [{"label": "a", "fn": func(): pass}, {"label": "bye", "fn": func(): pass}]}, func(): pass, func(): pass)
func _choose(d: Dictionary, part: String) -> Dictionary:
	Run.dialog_next = {}
	for o in d.options:
		if o.label.contains(part):
			o.fn.call()
			var n: Dictionary = Run.dialog_next
			Run.dialog_next = {}
			return n
	t.check(false, "there is a choice with '%s' in %s" % [part, _labels(d)])
	return {}


func _data() -> void:
	await t.from_save("new")
	t.check(PurseData.PAY.keys().all(func(id): return not Quests.def(id).is_empty()), "every pay is a real quest's")
	var none := WorldData.QUESTS.filter(func(q): return Purse.pays(q.id) <= 0 and not q.id in ["sled", "board"]).map(func(q): return q.id)
	t.check(none.is_empty(), "and every quest pays something, but Wren's, who gives you the sled, and the board, that pays by the paper %s" % [none])
	t.check(PurseData.THANKS.keys().all(func(id): return TroubleData.TROUBLES.any(func(x): return x.id == id)), "the thanks are for real troubles")
	t.check(PurseData.SELLERS.keys().all(func(id): return not Quests._npc(id).is_empty()), "the sellers exist")
	var ids := Chests.all().map(func(c): return c.id)
	t.check(ids.all(func(id): return ids.count(id) == 1), "no two chests share a name")


## You can stand by every chest, and walk to it from where the zone begins.
func _places() -> void:
	for c in PurseData.CHESTS:
		await t.from_save("late", c.zone, Vector2.ZERO, {"seals": ["stone", "embers", "tides", "gales"], "gale": {"snow": "down"}, "rime": {"ice": true}})
		if c.get("camp", false): _break_camp(c.zone)
		await t.step(40)
		var n = Run.zone.get_node_or_null("Chest_" + c.id)
		t.check(n != null, "%s is there" % c.id)
		if n == null: continue
		var free := 0
		for i in 16:
			if not Run.zone.bad_step(n.position + Vector2.from_angle(TAU * i / 16) * 42, 12): free += 1
		t.check(free >= 5, "%s can be reached: %d of 16 sides free" % [c.id, free])
		main.world.player.position = n.position + Vector2(0, 58)
		main.world.camera.reset_smoothing()
		await t.step(20)
		await t.shot("purse-%s" % c.id)


func _break_camp(zone: String) -> void:
	if not Save.d.get("camps") is Dictionary: Save.d.camps = {}
	Save.d.camps[zone] = Save.d.played


func _chests() -> void:
	var c := Chests.def("ashen")
	await t.from_save("new", c.zone, Vector2(c.x, c.y + 40))
	await t.step(20)
	t.check(Run.talk_to == "chest:ashen", "beside a bag you can pick it up (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(10)
	t.check(Purse.coins() == c.coins, "and what is in it is yours (%d)" % Purse.coins())
	t.check(Chests.opened("ashen") and Run.talk_to != "chest:ashen", "once")
	Chests.open("ashen")
	t.check(Purse.coins() == c.coins, "only once")
	t.check(not Chests.there(Chests.def("forge_m")), "a master's chest isn't there while the master is")


func _camp() -> void:
	await t.from_save("bandits", "quarry")
	await t.step(40)
	t.check(Run.zone.get_node_or_null("Chest_camp_quarry") == null, "a camp that stands keeps its box")
	_break_camp("quarry")
	t.check(Bandits.broken("quarry"), "(the camp is broken)")
	await t.step(60)
	t.check(Run.zone.get_node_or_null("Chest_camp_quarry") != null, "a broken one leaves it")


func _pay() -> void:
	await t.from_save("new")
	Save.d.quests.q1 = {"state": "active", "n": 0}
	await t.step(40)
	t.check(Purse.coins() == 0, "nobody pays before the work is done")
	Save.d.quests.q1.state = "done"
	await t.step(40)
	t.check(Purse.coins() == 20, "a quest done pays (%d)" % Purse.coins())
	await t.step(80)
	t.check(Purse.coins() == 20, "once")
	await t.shot("purse-paid")


func _thanks() -> void:
	await t.from_save("new")
	Save.d.troubles.farmfire = {"state": "done", "at": 0, "el": "water", "fit": "good"}
	var d := _talk("pell")
	t.check(d.options.size() == 2 and d.text != "...", "Pell offers what he has")
	_choose(d, "Take")
	t.check(Purse.coins() == 20 and _talk("pell").text == "...", "you take it, and he offers it once")
	Save.d.troubles.dryfield = {"state": "done", "at": 0, "el": "water", "fit": "good"}
	var k := Karma.value()
	_choose(_talk("wenna"), "Keep")
	t.check(Purse.coins() == 20, "or you leave it with them")
	t.check(Karma.value() > k, "which says something of you")


func _drink() -> void:
	await t.from_save("new", "crag")
	for e in Run.E.duplicate(): e.hp = 0
	var P := Run.P
	t.check(not Purse.any(), "nothing on the screen before the first")
	Purse.add("life", "watered")
	Purse.add("life", "herbal")
	Purse.add("life", "watered")
	t.check(not Purse.add("life", "herbal"), "three of each and no more")
	Purse.add("mana", "watered")
	P.hp = P.max
	await t.tap("drink_life")
	t.check(Purse.carries("life") == 3, "you don't drink one for nothing")
	P.hp = 10.0
	await t.tap("drink_life")
	t.check(Purse.carries("life") == 2 and Purse.best("life") == "watered", "the best goes first")
	P.mana = 0.0
	await t.tap("drink_mana")
	t.check(Purse.carries("mana") == 1, "and not another at once")
	await t.shot("purse-hud")
	await t.step(190)
	t.check(P.hp > 85 or P.hp >= P.max - 1, "eighty of health in three seconds (%d of %d)" % [P.hp, P.max])
	await t.step(440)
	P.mana = 0.0
	await t.tap("drink_mana")
	t.check(Purse.carries("mana") == 0 and P.mana >= 19, "ten seconds later, the other (%d)" % P.mana)


func _shop() -> void:
	await t.from_save("new", "hub")
	var d := _choose(_talk("ysolde"), PurseData.ASK)
	t.check(d.options.size() == 3, "Ysolde has two kinds %s" % [_labels(d)])
	d = _choose(d, "health")
	t.check(Purse.carries("life") == 0 and d.text.contains(PurseData.NO_MONEY), "without money, nothing")
	Purse.gain(100)
	for i in 3: d = _choose(d, "health" if i < 2 else "mana")
	t.check(Purse.coins() == 70 and Purse.carries("life") == 2 and Purse.carries("mana") == 1, "three at ten (%d)" % Purse.coins())
	t.check(d.options.size() == 1 and Purse.left("ysolde") == 0, "and then she has none")
	Save.d.played += KarmaData.DAY
	t.check(Purse.left("ysolde") == 3, "until the caravan passes")
	Save.d.troubles.fogroad = {"state": "done", "at": 0, "el": "wind", "fit": "good"}
	t.check(Purse.left("ysolde") == 5 and Purse.price("ysolde", 10) == 8, "with Odo saved, more and cheaper")
	Save.d.troubles.fogroad.state = "lost"
	t.check(Purse.left("ysolde") == 2, "with Odo lost, fewer")
	# the window itself
	Save.d.troubles.erase("fogroad")
	var n: Dictionary = Quests._npc("ysolde")
	main.world.player.position = Vector2(n.x, n.y + 44)
	await t.step(20)
	await t.tap("interact")
	await t.step(20)
	await t.shot("purse-talk")
	Run.dialog_next = Purse._counter("ysolde", {"name": n.name, "role": n.get("role", ""), "c": n.get("c", "#ffffff"), "text": ""}, "", main.dialog.close, main.dialog._show)
	main.dialog._show()
	await t.step(150)
	await t.shot("purse-shop")
	main.dialog.close()
	await t.from_save("rep-feared")
	t.check(not _labels(_talk("ysolde")).has(PurseData.ASK), "whoever fears you sells you nothing")


func _soles() -> void:
	await t.from_save("late", "capgate")
	Purse.gain(320)
	var d := _choose(_talk("tailor"), PurseData.ASK)
	var before := Purse.coins()
	d = _choose(d, "Felt")
	t.check(Artifacts.has("soles") and Purse.coins() < before, "Ines sells you the soles (%d)" % Purse.coins())
	t.check(d.options.size() == 1, "she only had the one pair")
	t.check(Artifacts.worn("soles"), "and they go on the free hook")


func _look() -> void:
	await t.from_save("late", "capgate")
	Purse.gain(345)
	Artifacts.give("soles")
	for w: String in Purse.POTS:
		for k in ["herbal", "watered"]: Purse.add(w, k)
	await t.step(20)
	await t.shot("purse-worn")
	main.book.sel_tab.self = "belt"
	main.book.open_section("self")
	await t.step(60)
	await t.shot("purse-belt")

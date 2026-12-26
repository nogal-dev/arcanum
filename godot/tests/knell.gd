extends "res://tests/beacon.gd"
## "The drowned bell" (v0.128), piece by piece. Whole, with the keys: tests/knell_play.gd. One part: node tools/godot/test.mjs knell <part> [es]

const PIECES_K := ["place", "tie", "lift", "tow", "bite", "alongside", "hang", "monks", "boat", "handbell", "dried", "words"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES_K)
	for part in PIECES_K:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_k_" + part)
	main.world.test_input = {}


func _say(label: String) -> bool:
	var d = main.dialog
	if not d.visible: return false
	d._finish()
	for b in d._opts.get_children():
		if not b.is_queued_for_deletion() and b.text.contains(tr(label).get_slice("{", 0).strip_edges()):
			b.pressed.emit()
			return true
	return false


func _bell_case(what: String, extra := {}) -> void:
	await _go(93.4, 67.6, extra)
	Knell.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0


func _k_place() -> void:
	await _bell_case("monks")
	for id in ["cuthbert", "bede", "odell"]:
		var n := Quests._npc(id)
		t.check(not Run.zone.bad_step(Vector2(n.x, n.y), 12), "%s stands on the rock" % n.name)
		t.check(TideData.LEVEL.high < Tide.ground(Vector2(n.x, n.y)), "and dry")
	await t.shot("knell-monks.png")
	Run.P.position = Knell.sq(KnellData.WINDOW) + Vector2(50, 0)
	await t.step(60)
	await t.shot("knell-window.png")
	await _bell_case("church")
	t.check(Tide.levels().low - Tide.ground(Knell.bell()) < 0, "at low water the bell is dry")
	t.check(Tide.floats(Knell.bell(), TideData.LEVEL.high), "and at high water it could float")
	for k in Knell.w.loose: Grip.drop_rock(k)
	await t.step(3)
	for q in KnellData.CASKS: t.check(not Run.zone.bad_step(Knell.sq(q), 14) and Tide.ground(Knell.sq(q)) > TideData.LEVEL.low, "a cask you can reach at %s" % str(q))
	for id in KnellData.HOMES:
		var h: Dictionary = KnellData.HOMES[id]
		t.check(Tide.floats(Knell.sq(h.land), TideData.LEVEL.high), "a boat gets to %s" % id)
		t.check(Tide.ground(Knell.sq(h.at)) > TideData.LEVEL.high and not Run.zone.bad_step(Knell.sq(h.at), 20), "and there is dry ground for the frame")
	for q in KnellData.LANDINGS: t.check(Tide._afloat(Knell.sq(q)).distance_to(Knell.sq(q)) < 260, "water by the landing %s (%d)" % [str(q), Tide._afloat(Knell.sq(q)).distance_to(Knell.sq(q))])
	Run.P.position = Knell.bell() + Vector2(0, 74)
	await t.step(20)
	t.check(Run.talk_to == "knell:look", "the bell can be looked at (%s)" % Run.talk_to)
	await t.shot("knell-church.png")
	await t.tap("interact")
	t.check(Knell.state() == "asked", "which begins it")


func _k_tie() -> void:
	await _bell_case("church")
	for i in 4:
		var k: Dictionary = Knell.w.loose[0]
		Run.P.position = k.p + Vector2(0, 34)
		Run.P.aim = k.p
		await t.step(4)
		await t.tap("interact")
		await t.step(4)
		t.check(Grip.in_hand(k), "cask %d in your arms" % (i + 1))
		Run.P.position = Knell.bell() + Vector2(20, 78)
		await t.step(4)
		if i == 2: await t.shot("knell-tie.png")
		await t.tap("interact")
		await t.step(4)
	t.check(Knell.casks() == 4 and not Grip.busy(), "the four on it (%d)" % Knell.casks())
	await t.shot("knell-tied.png")


func _k_lift() -> void:
	await _bell_case("tied")
	var boat: Vector2 = Tide.w.boats[0].p
	await t.step(120)
	t.check(Tide.w.boats[0].p.distance_to(boat) < 2, "the boat waits by it on the mud")
	t.check(not Knell.afloat(), "dry, it doesn't float")
	await t.shot("knell-low.png")
	Tide.phase = TideData.TIDE.low
	Run.P.position = boat
	await t.step(4)
	await t.tap("interact")
	t.check(Tide.aboard(), "aboard before the water comes")
	await t.step(1000)
	await _row(Knell.bell() + Vector2(100, 110))
	main.world.test_input = {}
	await t.step(30)
	t.check(Knell.afloat(), "the sea lifts it")
	t.check(Run.talk_to == "knell:rope", "and you can take its rope (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Knell.towing(), "towing")
	await t.shot("knell-lift.png")


func _row(to: Vector2, most := 2400) -> bool:
	for i in most / 6:
		Run.P.hp = Run.P.max
		if Run.P.position.distance_to(to) < 70: return true
		main.world.test_input = {"move": (to - Run.P.position).normalized()}
		await t.step(6)
		if Knell.w.wys.get("st", "") == "talks" or main.dialog.visible: return false
	return false


func _k_tow() -> void:
	await _bell_case("tow")
	for e in Run.E: e.no_death = true; e.hp = 0      # (only those that it calls)
	var casks := Knell.casks()
	Knell.w.went = 9.0
	for q in [[124, 125.4], [129, 121]]: await _row(Knell.sq(q))
	main.world.test_input = {"move": Vector2(-1, .4), "slots": [true, false, false, false]}
	var mine := func() -> int: return Run.PR.filter(func(p): return p.team != "enemy").size()
	await t.step(20)
	t.check(mine.call() == 0, "no spells with the rope in your hands")
	await t.shot("knell-tow.png")
	t.check(Knell.w.went > 8, "it has come a way (%.1f squares)" % Knell.w.went)
	t.check(Run.E.any(func(e): return e.has_meta("knell")), "and something has heard it")
	print("      went ", Knell.w.went, " came ", Knell.w.came, " at ", Run.P.position / 48)
	print("      casks %d of %d, %s" % [Knell.casks(), casks, Run.E.filter(func(e): return e.has_meta("knell")).map(func(e): return [e.def.id, roundi(e.position.distance_to(Knell.bell()))])])


func _k_bite() -> void:
	await _bell_case("tow")
	t.check(Knell.stirred(), "once under way, it can be bitten")
	Knell._come(["tide", "tide", "lurker"])
	main.world.test_input = {}
	for i in 90:
		await t.step(20)
		Run.P.hp = Run.P.max
		if i % 15 == 0: print("      ", main.world.process_mode, " ", main.dialog.visible, " ", Run.dead if "dead" in Run else "", " hp ", Run.P.hp, " t ", Run.time, " tow ", Knell.w.tow, " p ", Run.P.position / 48, " te ", Run.TE.size(), " ", Knell.casks(), " ", roundi(Knell.w.bell.hp), " ", Run.E.filter(func(e): return e.has_meta("knell")).map(func(e): return [e.def.id, roundi(e.position.distance_to(Knell.bell())), e.aggro, roundi(e.hp), e.prey == Knell.w.bell]))
		if Knell.casks() < 4 and Knell.towing(): await t.shot("knell-bite.png")
		if Knell.w.to != null or not Knell.towing(): break
	t.check(Knell.casks() < 3, "they tear the casks off if you let them (%d, bell %d)" % [Knell.casks(), Knell.w.bell.hp])
	for i in 60:
		await t.step(20)
		if Knell.w.to == null: break
	t.check(Tide.ground(Knell.bell()) > TideData.LEVEL.low, "it lies where the tide uncovers it")
	t.check(Knell.w.loose.size() == 4 - Knell.casks(), "with its casks round it (%d)" % Knell.w.loose.size())
	Run.E.map(func(e): e.no_death = true; e.hp = 0)
	Tide.set_high(false)
	Tide.w.on = -1
	Run.P.position = Knell.bell() + Vector2(0, 80)
	await t.step(30)
	t.check(Knell.w.loose.all(func(k): return not Tide.deep(Run.zone, k.p)), "all of them within reach at low water")
	await t.shot("knell-bank.png")


func _k_alongside() -> void:
	await _bell_case("wystan")
	main.world.test_input = {"move": Vector2(-.6, .5)}
	for i in 60:
		await t.step(20)
		if main.dialog.visible: break
	t.check(main.dialog.visible, "Wystan comes alongside")
	await t.shot("knell-wystan.png")
	main.world.test_input = {}
	for s in [KnellWords.Q_ASKED, KnellWords.Q_SEE, KnellWords.Q_ON]:
		t.check(_say(s), "you can answer «%s»" % s)
		await t.step(10)
	t.check(Knell._d().wystan and Knell.w.wys.get("st", "") == "goes", "and he rows off")


func _k_hang() -> void:
	for id in ["hermitage", "village"]:
		await _bell_case("tow")
		var h: Dictionary = KnellData.HOMES[id]
		Tide.w.boats[0].p = Knell.sq(h.land)
		Run.P.position = Knell.sq(h.land)
		Knell.w.bell.position = Knell.sq(h.land) + (Vector2(100, 20))
		await t.step(4)
		t.check(Run.talk_to == "knell:" + id, "there you can hand it over (%s)" % Run.talk_to)
		await t.tap("interact")
		await t.step(30)
		t.check(Knell.end() == id and not Tide.aboard() and not Tide.deep(Run.zone, Run.P.position), "it hangs there, and you are ashore")
		Run.fade = 0.0
		await t.step(20)
		await t.shot("knell-%s.png" % id)
		var who := "cuthbert" if id == "hermitage" else "wystan"
		main.dialog.open(who)
		await t.step(4)
		for i in 4:
			if Knell.state() == "done": break
			main.dialog._finish()
			main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[0].pressed.emit()
			await t.step(4)
		t.check(Knell.state() == "done", "%s has something for you" % who)
		t.check(Artifacts.has("handbell") == (id == "hermitage") and Tide.w.has("mine") == (id == "village"), "the bell or the boat, and never both")
		await t.step(20)
		if id == "hermitage":
			Run.P.position = Knell.sq(KnellData.WINDOW) + Vector2(60, 0)
			await t.step(60)
			await t.shot("knell-open.png")


func _k_monks() -> void:
	await _bell_case("monks")
	for q in [["odell", KnellWords.Q_WINDOW, KnellWords.Q_WENT]]:
		main.dialog.open(q[0])
		await t.step(4)
		for i in range(1, q.size()):
			t.check(_say(q[i]), "Odell answers «%s»" % q[i])
			await t.step(4)
	await t.shot("knell-odell.png")
	t.check(Knell._d().truth, "he tells you what they did")
	main.dialog.close()
	await t.step(4)
	main.dialog.open("cuthbert")
	await t.step(4)
	t.check(_say(KnellWords.Q_KNOW), "and you can tell Cuthbert that you know")
	main.dialog.close()


func _k_boat() -> void:
	await _bell_case("village")
	t.check(Tide.w.has("mine") and Tide.w.boats.size() == 4, "your boat is there (%d)" % Tide.w.boats.size())
	var b: Dictionary = Tide.w.boats[Tide.w.mine]
	Run.P.position = b.p + Vector2(-90, 60)
	await t.step(60)
	await t.shot("knell-boat.png")
	Run.P.position = Knell.sq([194.6, 70.4])
	await t.step(30)
	t.check(b.p.distance_to(Knell.sq(KnellData.LANDINGS[2])) < 260, "and at the lighthouse when you go down there (%s)" % str(b.p / 48))
	Tide._keep()
	Tide.waking = true
	main.world.enter_zone("marsh", Run.P.position)
	t.check(Tide.w.boats.size() == 4 and Tide.w.boats[3].p.distance_to(b.p) < 4, "and where you left it when you load the game")


func _k_handbell() -> void:
	await _bell_case("hermitage")
	Artifacts.hang("handbell")
	main.world.enter_zone("marsh", Vector2(36, 26) * 48)
	await t.step(10)
	for e in Run.E: e.no_death = true; e.hp = 0
	await t.step(10)
	var P := Run.P
	var es := []
	for i in 5: es.append(main.world.add_creature(Enemy.make("tide", P.position + Vector2.from_angle(i * TAU / 5) * 190, 5)))
	for e in es:
		e.aggro = true
		e.max = 9999.0
		e.hp = 9999.0
	Artifacts.use()
	t.check(not es[0].has_meta("dazed"), "empty, it doesn't ring")
	Artifacts.full = 0.0
	for i in 14:
		await t.step(12)
		P.hp = P.max
		Combat.hit_enemy(es[0], 1, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	t.check(Artifacts.full >= 1 and Artifacts.tint == "fire", "fourteen blows fill it (%.2f, %s)" % [Artifacts.full, Artifacts.tint])
	await t.tap("belt")
	print("      after: full ", Artifacts.full, " tolled ", Artifacts.tolled, " meta ", es.map(func(e): return [e.has_meta("dazed"), roundi(e.position.distance_to(P.position)), e.yielded, e.trouble]))
	await t.step(12)
	t.check(es.all(func(e): return e.has_meta("dazed") and not e.aggro), "and all of them lose you")
	await t.shot("knell-toll.png")
	Combat.hit_enemy(es[1], 1, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	t.check(not es[1].has_meta("dazed") and es[2].has_meta("dazed"), "the one you hit wakes up, and the rest don't")
	await t.step(200)
	t.check(not es[2].has_meta("dazed"), "it wears off")
	main.book.open_section("self", "belt")
	await t.step(40)
	await t.shot("knell-belt.png")
	main.book.close()


func _k_dried() -> void:
	await _bell_case("dry")
	main.dialog.open("cuthbert")
	await t.step(4)
	for s in [KnellWords.Q_DRY, KnellWords.Q_CART]:
		t.check(_say(s), "with the marsh dry you can say «%s»" % s)
		await t.step(8)
	t.check(Knell.end() == "hermitage" and Knell.state() == "tell", "and it hangs there")


func _k_words() -> void:
	for id in ["hermitage", "village"]:
		await _bell_case(id)
		for who in KnellWords.A["village" if id == "village" else "theirs"]:
			var n := 0
			for i in 20: if not KnellTalk._after(who, Quests._npc(who), func(): pass).is_empty(): n += 1
			t.check(n > 0, "%s has something to say of it" % who)
		for who in ["cuthbert", "bede", "odell"]:
			main.dialog.open(who)
			await t.step(3)
			t.check(main.dialog.visible, "%s talks" % who)
			main.dialog.close()
			await t.step(3)

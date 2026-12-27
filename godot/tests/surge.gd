extends "res://tests/knell.gd"
## "The great tide" (v0.129), piece by piece, and whole in "play". One part: node tools/godot/test.mjs surge <part> [es]

const PIECES_S := ["window", "places", "dyke", "gave", "row", "late", "wystan", "nobody", "dead", "tell", "inside", "out", "hooks", "words", "fall", "play"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES_S)
	for part in PIECES_S:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_s_" + part)
	main.world.test_input = {}


func _sea(what: String, extra := {}) -> void:
	await t.from_save("late", "marsh", Vector2(93.4, 67.6) * 48, {"seals": []}.merged(extra, true))
	Surge.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0


func _s_window() -> void:
	await _sea("window")
	t.check(Surge.due() and Surge.mode() == "", "it waits for you")
	Run.P.position = Surge.sq([173.4, 118.4])
	Run.fight = 0.0
	await t.step(20)
	t.check(Surge.mode() == "opens", "near the window, it begins")
	await t.step(200)
	t.check(Tide.level() > TideData.LEVEL.high, "the water comes higher than any tide (%.2f)" % Tide.level())
	await t.shot("surge-opens.png")
	await t.step(200)
	t.check(Surge.mode() == "dyke" and Run.P.position.distance_to(Surge.sq(SurgeData.DYKE_YOU)) < 60, "and you are on the dyke")


func _s_places() -> void:
	await _sea("dyke")
	var z: Zone = Run.zone
	for g in SurgeData.GAPS: t.check(not z.bad_step(Surge.sq(g) + Vector2(0, -52), 12) and Tide.depth(z, Surge.sq(g) + Vector2(0, -52)) == 0, "you can stand by the breach at %s" % str(g))
	t.check(Tide.floats(Surge.sq(SurgeData.BOAT), SurgeData.LEVEL), "the boat floats by the dyke")
	for q in SurgeData.POSTS:
		t.check(range(16).any(func(i): return Tide.floats(Surge.sq(q) + Vector2.from_angle(TAU * i / 16) * 84, SurgeData.LEVEL)), "a boat gets near the post at %s" % str(q))
	for id in SurgeData.CROWD: t.check(Tide.depth(z, Surge.sq(SurgeData.CROWD[id])) < TideData.DEEP and not z.bad_step(Surge.sq(SurgeData.CROWD[id]), 10), "%s has somewhere to stand" % id)
	var spots := {"boat": Surge.sq(SurgeData.BOAT)}
	for i in 3: spots[i] = Surge.sq(SurgeData.POSTS[i])
	for a in spots: for b in spots: if str(a) < str(b):
		var way := _sea_way(spots[a], spots[b])
		var long := 0.0
		for i in range(1, way.size()): long += way[i - 1].distance_to(way[i])
		print("      %s -> %s: %.1f s" % [a, b, long / TideData.ROW])
	t.check(Tide.deck(Surge.sq(SurgeData.BOARDS)) and Tide.deck(Surge.sq(SurgeData.YOU)), "she and you are on the boards")
	t.check(Tide.deep(z, Surge.sq(SurgeData.SEA)), "and the wave leaves her in deep water")
	t.check(not z.bad_step(Surge.sq(SurgeData.DAWN), 12), "morning finds you somewhere dry")
	for h in SurgeData.HOUSES: for id in ["sanna", "wystan", "abel", "gil", "nessa", "tilde", "marl", "perkin"]:
		var n := Quests._npc(id)
		var q := (Vector2(n.x, n.y) - Surge.sq(h)).rotated(-deg_to_rad(h[4])) / 48
		if absf(q.x) < h[2] - .4 and absf(q.y) < h[3] - .4: t.check(false, "%s stands on a house the sea takes" % id)
	main.world.enter_zone("archive1", Vector2(700, 860))
	await t.step(4)
	t.check(not Run.zone.bad_step(Surge.sq(SurgeData.DOOR), 12), "there is room by the Archive's door")


func _s_dyke() -> void:
	await _sea("dyke")
	await t.shot("surge-dyke0.png")
	for i in 5:
		for e in Run.E: if e.trouble.begins_with("surge-gap1"): Combat.hit_enemy(e, 1, "frost", Rules.mods_for("frost", "orb"), {"form": "orb"})
		await t.step(12)
	t.check(Surge.w.gaps[1].k >= 1, "five spells that hold shut one (%.2f)" % Surge.w.gaps[1].k)
	for e in Run.E: if e.trouble.begins_with("surge-gap0"): Combat.hit_enemy(e, 1, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	t.check(Surge.w.gaps[0].el == "", "fire holds nothing")
	for i in 230:
		await t.step(20)
		if i < 0: print("      ", Surge.w.gaps.map(func(g): return snappedf(g.k, .01)), Mates.people().map(func(m): return [m.id, m.mind, m.position.round(), m.home.round(), m.fear]))
		Run.P.hp = Run.P.max
		for e in Run.E: if e.trouble == "": e.no_death = true; e.hp = 0
		if i == 20: await t.shot("surge-dyke.png")
		if Surge.mode() != "dyke": break
	t.check(Surge._d().gaps == 0 and Surge.mode() == "row", "covered, Tilde and Marl fill the others (%.0f s)" % Surge.w.t)


func _s_gave() -> void:
	await _sea("dyke")
	Surge.w.st = SurgeData.DYKE - .5
	await t.step(60)
	t.check(Surge.mode() == "row" and Surge._d().gaps == 3, "late, the sea gets through the three")


func _s_row() -> void:
	await _sea("row")
	t.check(Surge.w.water.size() == 3, "three in the water %s" % str(Surge.w.water.map(func(k): return k.id)))
	await t.shot("surge-row.png")
	for k in Surge.w.water.duplicate():
		Tide.w.boats[0].p = k.m.position + Vector2(70, 40)
		Run.P.position = Tide.w.boats[0].p
		await t.step(6)
		t.check(Run.talk_to == "surge:hand:" + k.id, "%s within reach (%s)" % [k.id, Run.talk_to])
		await t.tap("interact")
		await t.step(4)
		t.check(k.st == "out", "and out")
	await t.step(170)
	t.check(Surge.mode() == "wave" and Surge._d().drowned.is_empty(), "nobody is lost, and the wave comes")


func _s_late() -> void:
	await _sea("row")
	for k in Surge.w.water: k.left = minf(k.left, .2)
	await t.step(30)
	t.check(Surge._d().drowned.size() == 3, "nobody goes, and three drown")
	t.main.world.enter_zone("marsh", Surge.sq(SurgeData.POSTS[1]) + Vector2(-70, 0))
	Save.d.surge.merge({"state": "done"}, true)
	await t.step(6)
	print("   mode '%s', %d" % [Surge.mode(), Surge._d().drowned.size()])
	for i in 130:
		Run.P.position = Surge.sq(SurgeData.POSTS[1]) + Vector2(-70, 0)
		Run.P.hp = Run.P.max_hp if "max_hp" in Run.P else 200.0
		await t.step(2)
	await t.shot("surge-candles.png")
	await t.step(200)
	t.check(Mates.by("nessa") == null and Mates.by("gil") == null, "and they aren't on the boards")
	t.check(ReedNight.lost("nessa"), "nor anywhere, after")


func _s_wystan() -> void:
	await _sea("wystan")
	for q in [[200, "ice"], [310, "ice2"], [36, "wave"], [114, "swept"], [190, "jump"], [80, "got"]]:
		await t.step(q[0])
		Run.fade = 0.0
		await t.shot("surge-%s.png" % q[1])
	await t.step(300)
	t.check(Surge.halla() == "saved" and Surge.state() == "tell", "Wystan gets her out (%s)" % Surge.halla())
	t.check(Surge._d().houses == 0, "no house is lost")
	await t.step(60)
	t.check(main.dialog.visible, "Sanna comes to you")
	await t.shot("surge-morning.png")


func _s_nobody() -> void:
	await _sea("nobody")
	await t.step(1240)
	t.check(Surge.halla() == "lost", "nobody goes, and she is in the Archive")
	main.dialog.close()
	await t.step(4)
	t.check(Witch.on() and Surge.absent("halla", Run.zone), "she isn't at home")


func _s_dead() -> void:
	await _sea("dead")
	await t.step(1240)
	t.check(Surge.halla() == "dead" and Surge._d().houses == 4, "a breach and no Halla: four houses go (%d)" % Surge._d().houses)
	main.dialog.close()
	Run.P.position = Vector2(104.8, 84.6) * 48
	await t.step(30)
	Run.fade = 0.0
	Run.banner.t = 0.0
	await t.shot("surge-houses.png")


func _s_tell() -> void:
	await _sea("tell")
	main.dialog.open("sanna")
	await t.step(6)
	await t.shot("surge-sanna.png")
	for s in [SurgeWords.Q_ON, SurgeWords.Q_ON, SurgeWords.Q_ON, SurgeWords.Q_BELT]:
		t.check(_say(s), "Sanna goes on («%s»)" % s)
		await t.step(6)
	t.check(Surge.state() == "done" and Artifacts.hooks() == 2, "and gives you the belt")


func _s_inside() -> void:
	await _sea("inside")
	Run.P.position = Surge.sq(SurgeData.DOOR) + Vector2(0, 60)
	await t.step(20)
	t.check(Run.talk_to == "surge:halla", "she is by the door (%s)" % Run.talk_to)
	await t.shot("surge-inside.png")
	await t.tap("interact")
	await t.step(10)
	t.check(main.dialog.visible and _say(SurgeWords.Q_COME), "and she won't come yet")
	main.dialog.close()


func _s_out() -> void:
	await _sea("out")
	t.check(Surge.halla() == "out" and Surge.houses() == 0, "with the Archive quiet she comes out, and so do the houses")
	main.dialog.open("halla")
	await t.step(6)
	t.check(main.dialog.visible and main.dialog._text.text.length() > 10, "she says something of it")
	main.dialog.close()


func _s_hooks() -> void:
	await _sea("tell")
	Run.fight = 0.0
	for id in ["glass", "handbell", "plumb"]: Artifacts.give(id)
	Surge.belt()
	Artifacts._d().worn = []
	Run.fight = 0.0
	Artifacts.hang("glass")
	Artifacts.hang("plumb")
	t.check(Artifacts._d().worn == ["glass", "plumb"], "two hang at once %s" % str(Artifacts._d().worn))
	Artifacts.hang("handbell")
	t.check(Artifacts._d().worn == ["plumb", "handbell"], "but only one of those with a key %s" % str(Artifacts._d().worn))
	Run.E.map(func(e): e.no_death = true; e.hp = 0)
	Run.talk_now = {}
	main.dialog.close()
	await t.step(6)
	main.book.open_section("self", "belt")
	await t.step(40)
	await t.shot("surge-belt.png")
	main.book.close()


func _s_words() -> void:
	await _sea("tell")
	Surge._d().state = "done"
	for h in SurgeWords.A:
		Surge._d().halla = h
		for who in SurgeWords.A[h]:
			var said := range(24).any(func(_i): return not SurgeTalk.talk(who, Quests._npc(who), func(): pass, func(): pass).is_empty())
			t.check(said, "%s, %s" % [who, h])


## You go down in the middle of it, or try to leave.
func _s_fall() -> void:
	await _sea("row")
	t.check(Surge.holds({"to": "stormcrag"}) == SurgeWords.NOT_NOW, "nobody leaves with the sea on the village")
	Surge.w.water[0].left = .1
	await t.step(12)
	main.world.respawn()
	await t.step(20)
	t.check(Run.zone.id == "marsh" and Surge.mode() == "dyke", "you come to on the dyke, and it starts again (%s)" % Surge.mode())
	t.check(Surge.open_gaps().size() == 3 and Surge._d().drowned.is_empty(), "from the beginning")
	t.check(Mates.people().size() == 2, "with Tilde and Marl once each (%d)" % Mates.people().size())


## From the window to the morning, with nothing done by hand but moving, casting and the button.
func _s_play() -> void:
	await _sea("window")
	Run.fight = 0.0
	for i in 40:
		main.world.test_input = {"move": Vector2.RIGHT}
		await t.step(10)
		if Surge.mode() != "": break
	main.world.test_input = {}
	await t.step(380)
	t.check(Surge.mode() == "dyke", "from the window to the dyke")
	for i in 260:
		Run.P.hp = Run.P.max
		for e in Run.E: if e.trouble == "" and e.position.distance_to(Run.P.position) < 900: e.no_death = true; e.hp = 0
		await t.step(20)
		if Surge.mode() != "dyke": break
	t.check(Surge.mode() == "row", "the dyke is over (%d open)" % Surge._d().gaps)
	for i in 40:
		main.world.test_input = {"move": Run.P.position.direction_to(Tide.w.boats[0].p)}
		await t.step(6)
		if Run.talk_to.begins_with("tide:boat"): break
	main.world.test_input = {}
	await t.tap("interact")
	await t.step(4)
	t.check(Tide.aboard(), "aboard, below the dyke (%s)" % str(Run.P.position / 48))
	var secs := 0.0
	for k in [Surge.w.water[1], Surge.w.water[0], Surge.w.water[2]]:
		for q in _sea_way(Run.P.position, k.m.position):
			while k.st == "in" and Run.P.position.distance_to(q) > 40 and secs < 200:
				if Run.talk_to == "surge:hand:" + k.id: break
				Run.P.hp = Run.P.max
				main.world.test_input = {"move": Run.P.position.direction_to(q), "run": true}
				await t.step(6)
				secs += .1
			if Run.talk_to == "surge:hand:" + k.id: break
		main.world.test_input = {}
		await t.tap("interact")
		await t.step(3)
		print("      %s: %s at %.0f s" % [k.id, k.st, Surge.w.st])
	t.check(Surge._d().drowned.is_empty(), "rowing straight, there is time for the three")
	await t.step(1500)
	t.check(Surge.state() == "tell", "and the night is over")


func _sea_way(from: Vector2, to: Vector2) -> Array:
	var g := AStarGrid2D.new()
	g.region = Rect2i(85, 35, 90, 80)
	g.cell_size = Vector2(48, 48)
	g.offset = Vector2(24, 24)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for y in range(35, 115): for x in range(85, 175): if not Tide.floats(Vector2(x + .5, y + .5) * 48, SurgeData.LEVEL): g.set_point_solid(Vector2i(x, y))
	for p in [from, to]: g.set_point_solid(Vector2i(p / 48), false)
	return Array(g.get_point_path(Vector2i(from / 48), Vector2i(to / 48), true))


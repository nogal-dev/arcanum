extends "res://tests/surge.gd"
## "What grows down there" (v0.130), piece by piece, and whole in "play_kill" and "play_move". One part: node tools/godot/test.mjs hermit <part> [es]

const PIECES_H := ["cave", "tide", "breath", "front", "charge", "kill", "tow", "moves", "house", "halla", "shell", "hooks", "look", "play_kill", "play_move"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES_H)
	for part in PIECES_H:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_h_" + part)
	main.world.test_input = {}


func _her(what: String) -> void:
	await t.from_save("late", "marsh", Vector2(93.4, 67.6) * 48, {"seals": []})
	Hermit.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0


func _calm() -> void:
	for e in Run.E: if e.def.id != "hermit": e.hp = 0
	await t.step(4)


func _hit(from: Vector2) -> float:
	var e: Enemy = Hermit.w.him.e
	Run.P.position = from
	var was := e.hp
	Combat.hit_enemy(e, 20, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	return was - e.hp


## A way on foot, over the zone's own ground.
func _walk_way(from: Vector2, to: Vector2) -> Array:
	var z: Zone = Run.zone
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, int(z.size.x / 24), int(z.size.y / 24))
	g.cell_size = Vector2(24, 24)
	g.offset = Vector2(12, 12)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for y in g.region.size.y: for x in g.region.size.x: if z.bad_step(Vector2(x + .5, y + .5) * 24, 17): g.set_point_solid(Vector2i(x, y))
	for p in [from, to]: g.set_point_solid(Vector2i(p / 24), false)
	return Array(g.get_point_path(Vector2i(from / 24), Vector2i(to / 24)))


func _h_cave() -> void:
	await _her("mouth")
	t.check(Hermit.near(Hermit.sq(HermitData.LEDGE_YOU)) == "hermit:in", "from the beach you can go in")
	t.check(not Run.zone.bad_step(Hermit.sq(HermitData.LEDGE_YOU), 12), "and there is room to stand")
	await t.shot("hermit-mouth.png")
	Run.P.position = Hermit.sq(HermitData.LEDGE_YOU)
	await t.step(4)
	await t.tap("interact")
	await t.step(8)
	t.check(Run.zone.id == "seacave", "the button takes you in")
	for q in [HermitData.SPAWN, HermitData.DRY, HermitData.HOLE, HermitData.HALL]:
		t.check(not Run.zone.bad_step(Hermit.sq(q), 14), "there is room at %s" % str(q))
		t.check(not _walk_way(Hermit.sq(HermitData.SPAWN), Hermit.sq(q)).is_empty(), "and you can walk there")
	for k in Hermit.w.little: t.check(not Run.zone.bad_step(k.p, 12), "the small one with the %s has room" % k.what)
	Run.fade = 0.0
	Run.banner.t = 0.0
	await t.shot("hermit-cave.png")
	Run.P.position = Hermit.sq([14, 31])
	await t.step(20)
	await t.shot("hermit-pools.png")
	Run.P.position = Vector2(893, 2500)
	main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(60)
	main.world.test_input = {}
	t.check(Run.zone.id == "marsh", "and you walk out")
	t.check(not Run.zone.bad_step(Run.P.position, 12) and Tide.depth(Run.zone, Run.P.position) < TideData.DEEP, "onto the beach")


func _h_tide() -> void:
	await _her("flood")
	await _calm()
	Hermit.w.him.e.position = Hermit.sq([18, 8])
	Run.P.position = Hermit.sq([20, 38.4])
	Hermit.w.clock = HermitData.TIDE.low + HermitData.TIDE.rise * .5
	await t.step(10)
	await t.shot("hermit-rising.png")
	Hermit.w.clock = HermitData.TIDE.low + HermitData.TIDE.rise
	await t.step(60)
	t.check(Run.P.position.distance_to(Hermit.sq(HermitData.DRY)) < 60, "deep water carries you inward")
	t.check(Hermit.holds({}) != "", "and the mouth is shut")
	t.check(Hermit.depth(Run.P.position) == 0, "it is dry there")
	await t.shot("hermit-dry.png")
	Hermit.w.clock = 0.0
	t.check(Hermit.holds({}) == "", "with the water down it is open")


func _h_breath() -> void:
	await _her("flood")
	await _calm()
	Hermit.w.clock = HermitData.TIDE.low + HermitData.TIDE.rise + 1
	Run.P.position = Hermit.sq(HermitData.HOLE)
	t.check(Hermit.depth(Run.P.position) < HermitData.DEEP, "under the hole you keep your feet")
	Hermit.w.breath = 1.2
	await t.step(30)
	await t.shot("hermit-hole.png")
	await t.step(60)
	t.check(Run.zone.id == "marsh" and Run.P.position.distance_to(Hermit.sq(HermitData.BLOW_YOU)) < 60, "the breath takes you up to the hill")
	t.check(not Run.zone.bad_step(Run.P.position, 12), "where there is room")
	await _her("blow")
	Hermit.w.breath = .2
	await t.step(30)
	t.check(Hermit.w.has("puff"), "and from the hill you see it breathe")
	await t.shot("hermit-blow.png")


func _h_front() -> void:
	await _her("him")
	await _calm()
	Run.P.position = Hermit.sq([18, 15.6])
	await t.step(10)
	var k: Dictionary = Hermit.w.him
	t.check(k.mode != "sits" and Hermit._d().met, "he sees you")
	k.face = PI / 2
	t.check(_hit(k.e.position + Vector2(0, 150)) == 0, "from the front the prow takes it")
	t.check(_hit(k.e.position + Vector2(0, -150)) > 0, "from behind it hurts")
	await t.shot("hermit-him.png")


func _h_charge() -> void:
	await _her("him")
	await _calm()
	var k: Dictionary = Hermit.w.him
	Run.P.position = k.e.position + Vector2(205, 0)
	var seen := {}
	for i in 900:
		Run.P.hp = Run.P.max
		if not seen.has(k.mode):
			seen[k.mode] = i
			await t.step(12 if k.mode != "stuck" else 24)
			await t.shot("hermit-%s.png" % k.mode)
			if k.mode == "stuck":
				t.check(_hit(k.e.position + Vector2.from_angle(k.face) * 150) > 0, "stuck, he can be hit from anywhere")
		await t.step(1)
		if k.mode == "rests" and seen.has("stuck"): break
		if k.mode == "rests": Run.P.position = k.e.position + Vector2(205 if k.e.position.x < 18 * 48 else -205, -10)
	t.check(seen.has("aims") and seen.has("rushes") and seen.has("stuck"), "aims, charges and gets stuck: %s" % str(seen.keys()))
	t.check(not Run.zone.bad_step(k.e.position, 10), "and never leaves the floor")


func _h_kill() -> void:
	await _her("him")
	await _calm()
	var k: Dictionary = Hermit.w.him
	Hermit._wakes()
	k.e.hp = 5
	k.face = PI / 2
	_hit(k.e.position + Vector2(0, -150))
	await t.step(20)
	t.check(Hermit.end() == "dead" and Hermit.state() == "prow", "he dies")
	await t.step(80)
	await t.shot("hermit-dead.png")
	var had: int = Purse.coins()
	Run.P.position = Hermit.w.lies + Vector2(0, 100)
	await t.step(4)
	t.check(Run.talk_to == "hermit:prow", "his shell can be looked into (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(120)
	t.check(Artifacts.has("shell") and Purse.coins() == had + PurseData.PAY.hermit, "a shell and the pay")
	t.check(Save.d.quests.hermit.state == "done", "and it is done")
	main.world.enter_zone("seacave", Hermit.sq(HermitData.SPAWN))
	await t.step(6)
	t.check(Hermit.w.him.is_empty() and Hermit.near(Hermit.w.lies) == "", "and nobody is there again")


func _row_to(way: Array, limit: int) -> void:
	var i := 0
	for f in limit:
		if i >= way.size(): break
		var P := Run.P
		if P.position.distance_to(way[i]) < 60: i += 1
		else: main.world.test_input = {"move": P.position.direction_to(way[i]), "run": true}
		if Tide.phase > TideData.TIDE.low + TideData.TIDE.rise + TideData.TIDE.high - 5: Tide.set_high(true)
		for e in Run.E: e.hp = 0
		await t.step(1)
	main.world.test_input = {}


func _sea_road(from: Vector2, to: Vector2) -> Array:
	var g := AStarGrid2D.new()
	g.region = Rect2i(95, 140, 90, 48)
	g.cell_size = Vector2(48, 48)
	g.offset = Vector2(24, 24)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for y in range(140, 188): for x in range(95, 185):
		var p := Vector2(x + .5, y + .5) * 48
		if not Tide._afloat(p) or not range(8).all(func(i): return Tide.floats(p + Vector2.from_angle(TAU * i / 8) * 60, Tide.level())): g.set_point_solid(Vector2i(x, y))
	for p in [from, to]: g.set_point_solid(Vector2i(p / 48), false)
	return Array(g.get_point_path(Vector2i(from / 48), Vector2i(to / 48), true))


func _h_tow() -> void:
	await _her("hull")
	await t.shot("hermit-hull.png")
	Run.P.position = Hermit.sq([155.4, 160.4])
	await t.step(3)
	t.check(Hermit.near(Run.P.position) == "hermit:hull", "on the sand you can look at it (%s)" % Hermit.near(Run.P.position))
	t.check(Hermit.bars(Hermit.w.hull.p), "a boat doesn't go through it")
	Tide.set_high(true)
	await t.step(3)
	var b: Dictionary = Tide.w.boats[0]
	t.check(Tide.floats(b.p, Tide.level()), "your boat floats by it")
	Tide.w.on = 0
	Run.P.position = b.p
	await t.step(3)
	t.check(Run.talk_to == "hermit:rope", "from the boat you can tie it (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(3)
	t.check(Hermit.towing() and not Hermit.bars(Hermit.w.hull.p), "tied")
	var way := _sea_road(b.p, Hermit.sq(HermitData.LAND))
	t.check(way.size() > 5, "there is water all the way (%d)" % way.size())
	var secs := Run.time
	await _row_to(way.slice(0, 14), 2400)
	await t.shot("hermit-tow.png")
	await _row_to(way.slice(14), 6000)
	print("      %.0f s with it behind" % (Run.time - secs))
	t.check(Hermit.near(Run.P.position) == "hermit:leave", "it gets to the mouth (you %s, hull %s)" % [Run.P.position / 48, Hermit.w.hull.p / 48])
	t.check(Hermit.w.hull.p.distance_to(Run.P.position) < HermitData.ROPE + 80, "and it has come with you")


func _h_moves() -> void:
	await _her("tow")
	Hermit.w.hull.p = Hermit.sq([116.6, 175.6])
	Tide.w.boats[0].p = Hermit.sq([115.6, 171.2])
	Run.P.position = Tide.w.boats[0].p
	await t.step(3)
	t.check(Run.talk_to == "hermit:leave", "by the mouth you can leave it (%s)" % Run.talk_to)
	await t.tap("interact")
	for s in [180, 200, 150, 100, 220]:
		await t.step(s)
		await t.shot("hermit-moves%d.png" % int(Hermit.w.scene.get("t", 0)))
	await t.step(460)
	t.check(Hermit.end() == "moved" and Hermit.state() == "prow", "he moves in and goes")
	Tide.w.on = -1
	Run.P.position = Hermit.sq(HermitData.PROW) + Vector2(60, 20)
	Tide.phase = 0.0
	await t.step(4)
	t.check(Run.talk_to == "hermit:prow", "the old one is on the beach (%s)" % Run.talk_to)
	t.check(not Run.zone.bad_step(Run.P.position, 12) and Tide.depth(Run.zone, Run.P.position) < TideData.DEEP, "where you can stand at low water")
	await t.shot("hermit-prow.png")
	await t.tap("interact")
	await t.step(4)
	t.check(Artifacts.has("shell") and Hermit.state() == "done", "with the shell in it")
	Run.P.position = Hermit.sq(HermitData.LOOKOUT)
	Hermit.w.deck = 0.0
	await t.step(900)
	t.check(Hermit.w.has("passes"), "and from up there you see it go by")
	await t.shot("hermit-passes.png")


func _h_house() -> void:
	await _her("gone")
	t.check(Hermit.worn() == "house", "nobody saw to it, and it took a house")
	t.check(not Run.zone.map.turned.any(func(q): return Vector2(q[0], q[1]).distance_to(Hermit.sq(HermitData.TAKEN)) < 60), "with its walls")
	Run.P.position = Hermit.sq([99.6, 64])
	await t.step(20)
	await t.shot("hermit-gone.png")
	await t.step(360)
	t.check(Hermit._d().seen, "you are told once")
	t.check(Hermit.near(Hermit.sq(HermitData.HULL_AFTER)) in ["hermit:hull", ""], "the hull has drifted")
	await _her("house")
	await _calm()
	Run.P.position = Hermit.sq([18, 16])
	await t.step(30)
	await t.shot("hermit-house.png")


func _h_halla() -> void:
	await _her("halla")
	t.check(Witch.end() == "trust", "she lives there")
	main.dialog.open("halla")
	await t.step(3)
	t.check(Hermit._d().warned and Hermit.state() == "asked", "she warns you")
	t.check(_say(HermitWords.Q_AND), "and goes on")
	await t.step(3)
	t.check(_say(HermitWords.Q_SEE), "and you go")
	await t.step(3)
	Hermit._d().state = "done"
	Hermit._d().end = "moved"
	main.dialog.open("halla")
	await t.step(3)
	main.dialog._finish()
	await t.shot("hermit-halla.png")
	t.check(Hermit._d().halla == HermitWords.H_MOVED, "afterwards she has something to say")


func _h_shell() -> void:
	await _her("mouth")
	t.check(ArtifactData.IDS.has("shell"), "it is one of the artifacts")
	Artifacts.give("shell")
	if not Artifacts.worn("shell"): Artifacts.hang("shell")
	t.check(Artifacts.worn("shell"), "on the belt")
	for z in ["marsh", "quarry", "hub", "archive1", "rime"]: print("      %s: %s" % [z, Hermit.secret_in(z)])
	Runes._d().chests = Chests.all().map(func(c): return c.id)
	ReedNight._d().lowen = "seen"
	t.check(not Hermit.secret_in("marsh"), "with everything found it is quiet")
	ReedNight._d().lowen = ""
	t.check(Hermit.secret_in("marsh") == (ReedNight.state() == "done"), "with something left it isn't")


func _h_hooks() -> void:
	await _her("mouth")
	t.check(Commission.now(HermitData.QUEST) == HermitWords.STEPS.find, "it says what to do")
	Hermit._d().met = true
	t.check(Commission.now(HermitData.QUEST) == HermitWords.STEPS.him, "and then what about him")
	t.check(Surge.due(), "the great tide still waits")
	for what in ["halla", "blow", "mouth", "him", "flood", "hull", "tow", "gone", "house"]:
		Hermit.rehearse(main.world, what)
		await t.step(8)
		t.check(Hermit.on() and not Run.zone.bad_step(Run.P.position, 8) or Tide.aboard(), "the panel starts at %s" % what)


func _h_look() -> void:
	await _her("him")
	await _calm()
	Hermit._wakes()
	Run.P.position = Hermit.sq([18, 16.4])
	await t.step(30)
	await t.shot("hermit-look.png")


func _go_on(way: Array, limit := 1500) -> void:
	var i := 0
	for f in limit:
		if i >= way.size(): break
		if Run.P.position.distance_to(way[i]) < 22: i += 1
		else: main.world.test_input = {"move": Run.P.position.direction_to(way[i])}
		Run.P.hp = Run.P.max
		await t.step(1)
	main.world.test_input = {}


## From the beach with nothing told, to the shell, by the keys.
func _h_play_kill() -> void:
	await _her("mouth")
	Save.d.hermit = {}
	Save.d.quests.erase("hermit")
	Tide.phase = 0.0
	await t.step(6)
	await t.tap("interact")
	await t.step(8)
	t.check(Run.zone.id == "seacave" and Hermit.state() == "asked", "finding the cave begins it")
	await _calm()
	await _go_on(_walk_way(Run.P.position, Hermit.sq([18, 16.6])))
	t.check(Run.P.position.distance_to(Hermit.sq([18, 16.6])) < 60, "you walk to the end")
	var k: Dictionary = Hermit.w.him
	var f := 0
	while Hermit.end() == "" and f < 9000:
		if f % 900 == 0: print("      %d: %s, %d of %d" % [f / 60, k.mode, k.e.hp, k.e.max])
		var e: Enemy = k.e
		var from: Vector2 = Run.P.position - e.position
		var mid := Hermit.sq(HermitData.HALL)
		var go := Vector2.ZERO
		if from.length() < 175: go = (from.normalized() * .6 + Run.P.position.direction_to(mid).orthogonal() * .8).normalized()
		elif from.length() > 235: go = -from.normalized()
		if Run.P.position.distance_to(mid) > 260: go = Run.P.position.direction_to(mid)
		if k.mode == "aims": go = Vector2.from_angle(k.face).orthogonal() * (1 if (mid - Run.P.position).dot(Vector2.from_angle(k.face).orthogonal()) > 0 else -1)
		var open: bool = k.mode == "stuck"
		main.world.test_input = {"move": Vector2.ZERO if open else go, "aim": e.position, "slots": [open, false, false, false]}
		Run.P.hp = Run.P.max
		Run.P.mana = Rules.max_mana()
		await t.step(1)
		f += 1
	main.world.test_input = {}
	print("      %.0f s of fight" % (f / 60.0))
	t.check(Hermit.end() == "dead", "and beat him by the way he charges")
	await t.step(10)
	await _go_on(_walk_way(Run.P.position, Hermit.w.lies + Vector2(0, 90)))
	await t.step(4)
	await t.tap("interact")
	await t.step(4)
	t.check(Artifacts.has("shell") and Hermit.state() == "done", "the shell")


func _h_play_move() -> void:
	await _h_tow()
	await t.tap("interact")
	await t.step(60 * 22)
	t.check(Hermit.end() == "moved", "he moves in")
	t.check(Tide.aboard(), "you are still in your boat")
	var way := _sea_road(Run.P.position, Hermit.sq([113.4, 173.4]))
	await _row_to(way, 900)
	await t.step(4)
	print("      at %s: %s" % [Run.P.position / 48, Run.talk_to])
	if Run.talk_to != "hermit:prow":
		await t.tap("interact")
		await t.step(4)
		await _go_on([Hermit.sq(HermitData.PROW) + Vector2(70, 0)], 400)
		await t.step(3)
	t.check(Run.talk_to == "hermit:prow", "and get to the prow (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(4)
	t.check(Artifacts.has("shell") and Hermit.state() == "done", "the shell")

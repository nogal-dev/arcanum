extends "res://tests/beacon_play.gd"
## "The drowned bell" (v0.128) from beginning to end with the keys, once per ending: node tools/godot/test.mjs knell_play <monks|village> [es]

const WAYS := ["monks", "village"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in WAYS)
	for part in WAYS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _whole(part)
	t.main.world.test_input = {}


func _aboard(i: int) -> void:
	for n in 3:
		if Tide.aboard(): return
		await _walk(Tide.w.boats[i].p, func():
			_well()
			return Run.talk_to == "tide:row", 60)
		await t.tap("interact")
		await t.step(6)


func _whole(way: String) -> void:
	await t.from_save("late", "marsh", Vector2(93.4, 67.6) * 48, {"seals": []})
	Knell.rehearse(t.main.world, "monks")
	await t.step(20)
	if way == "monks": await _talk("odell", [KnellWords.Q_WINDOW, KnellWords.Q_WENT, KnellWords.BYE])
	await _talk("cuthbert", [KnellWords.Q_HOW, KnellWords.Q_DO, KnellWords.BYE])
	t.check(Knell.state() == "asked", "Cuthbert asks for the bell")
	# (the way there by boat is the marsh's test)
	Tide.set_high(false)
	Run.P.position = Knell.sq([133.6, 110.6])
	Tide.w.boats[0].p = Knell.sq([136.4, 110.4])
	await t.step(6)
	while Knell.casks() < 4:
		var had := Knell.casks()
		var k: Dictionary = Knell.w.loose[0]
		t.check(await _walk(k.p, func():
			_well()
			return Run.P.position.distance_to(k.p) < 46, 60), "you get to a cask")
		Run.P.aim = k.p
		await t.step(3)
		await t.tap("interact")
		await t.step(6)
		t.check(Grip.in_hand(k), "and take it up")
		await _walk(Knell.bell(), func():
			_well()
			return k.has("place"), 60)
		t.main.world.test_input = {}
		await t.step(3)
		await t.tap("interact")
		await t.step(6)
		if Knell.casks() == had:
			t.check(false, "tied on")
			break
	t.check(Knell.casks() == 4, "the four of them on the bell")
	await _aboard(0)
	t.check(Tide.aboard(), "you wait aboard")
	Tide.phase = TideData.TIDE.low      # (the sea turns by itself)
	for i in 65:
		_well()
		await t.step(20)
	t.check(Knell.afloat(), "the bell comes up")
	await _row([Knell.bell().x / 48 + 4.4, Knell.bell().y / 48 + 1.4], 30)
	await t.tap("interact")
	t.check(Knell.towing(), "you take its rope")
	var on: Dictionary = KnellData.HOMES["hermitage" if way == "monks" else "village"]
	var path := _water(Run.P.position, Knell.sq(on.land))
	t.check(not path.is_empty(), "there is a way by water (%d squares)" % path.size())
	var secs := 0.0
	var asked := false
	for q in path:
		while Run.P.position.distance_to(q) > 40 and secs < 400:
			_well()
			if not Knell.on(): return t.check(false, "still in the marsh")
			if t.main.dialog.visible:
				asked = true
				t.main.world.test_input = {}
				await _answer([KnellWords.Q_ASKED, KnellWords.Q_SEE, KnellWords.Q_ON])
			if Tide.phase > TideData.TIDE.low + TideData.TIDE.rise + 60: Tide.phase = TideData.TIDE.low + TideData.TIDE.rise + 1
			Knell._d().casks = 4      # (you would be keeping them off)
			Knell.w.bell.hp = Knell.w.bell.max
			t.main.world.test_input = {"move": Run.P.position.direction_to(q)}
			await t.step(6)
			secs += .1
		if not Knell.towing():
			t.check(false, "the rope held as far as %s" % str(q / 48))
			break
	t.main.world.test_input = {}
	await t.step(6)
	print("      %d seconds of rowing, %.0f squares, %d calls" % [secs, Knell.w.went, Knell.w.came])
	t.check(asked, "Wystan came alongside on the way")
	await t.tap("interact")
	await t.step(140)
	t.check(Knell.end() == ("hermitage" if way == "monks" else "village"), "and there it hangs")
	Run.E.map(func(e): e.no_death = true; e.hp = 0)
	if way == "monks": await _talk("cuthbert", [KnellWords.Q_ON, KnellWords.Q_TAKE])
	else: await _talk("wystan", [KnellWords.Q_ON, KnellWords.Q_BOAT])
	await t.step(10)
	t.check(Knell.state() == "done" and Save.d.quests.knell.state == "done", "it is over")
	t.check(Artifacts.has("handbell") == (way == "monks") and Tide.w.has("mine") == (way == "village"), "with what they give you")
	Tide.set_high(false)
	await t.step(10)
	Tide.phase = TideData.TIDE.low - .1
	await t.step(60)
	t.check(Knell.w.t - Knell.w.rang < 3, "and it rings when the tide turns")


## Over the water, square by square, keeping off the shores where it can.
func _water(from: Vector2, to: Vector2) -> Array:
	var g := AStarGrid2D.new()
	g.region = Rect2i(80, 60, 90, 95)
	g.cell_size = Vector2(48, 48)
	g.offset = Vector2(24, 24)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for y in range(60, 155):
		for x in range(80, 170):
			var p := Vector2(x + .5, y + .5) * 48
			if not Tide.floats(p, TideData.LEVEL.high): g.set_point_solid(Vector2i(x, y))
			elif [Vector2(60, 0), Vector2(-60, 0), Vector2(0, 60), Vector2(0, -60)].any(func(o): return not Tide.floats(p + o, TideData.LEVEL.high)): g.set_point_weight_scale(Vector2i(x, y), 6)
	g.set_point_solid(Vector2i(from / 48), false)
	return Array(g.get_point_path(Vector2i(from / 48), Vector2i(to / 48), true))

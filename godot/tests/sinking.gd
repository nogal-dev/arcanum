extends "res://tests/marsh.gd"
## "The sinking road" (v0.123), piece by piece: Sanna's door, the march, each light, the loose board, and what the one you leave
## for last has done. Whole, with the keys: tests/sinking_play.gd. Run one part: node tools/godot/test.mjs sinking <part> [es]

const PIECES := ["door", "march", "yellow", "caught", "seen", "pale", "blue", "fell", "board", "melted", "men", "sea", "boy", "late", "home", "back", "looks"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES)
	for part in PIECES:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_t_" + part)
	main.world.test_input = {}


## In the village, the quest as the test panel starts it.
func _start(what: String, extra := {}) -> void:
	await _go(93.4, 67.6, extra)
	Sinking.rehearse(main.world, what)
	await t.step(6)
	if what == "lights": await _until(func(): return Sinking.w.road.has("yellow"))
	Run.banner.t = 0.0


func _aim(p: Vector2) -> Vector2: return Run.P.position.direction_to(p)
func _until(f: Callable, most := 900) -> bool:
	for i in most:
		if f.call(): return true
		await t.step(1)
	return false
## Walking to a place in a straight line.
func _to(p: Vector2, most := 900) -> bool:
	for i in most:
		if Run.P.position.distance_to(p) < 14: break
		main.world.test_input = {"move": _aim(p)}
		await t.step(1)
	main.world.test_input = {}
	return Run.P.position.distance_to(p) < 30
func _well() -> void:
	Run.P.hp = Run.P.max
	Run.P.iframes = 4.0


func _t_door() -> void:
	await _go(97.4, 66.2, {"troubles": {}})
	t.check(Sinking.behind("sanna"), "Sanna is behind her door")
	t.check(not Rumours.settled("lights"), "the rumour isn't settled")
	await _until(func(): return Run.fade <= 0.01, 300)
	await t.step(30)
	await t.shot("sinking-door.png")
	Run.talk_to = "sanna"
	t.check(ZoneMarks.away("sanna") == false, "you can talk to her through it")
	await _go(97.4, 66.2)
	t.check(not Sinking.behind("sanna"), "but if you helped Corbin she comes out")
	await _start("cart")
	t.check(not Sinking.behind("sanna") and Mates.by("tilde") != null and Mates.by("marl") != null and Mates.by("perkin") != null, "asked, she comes out, and the three are by the cart")
	t.check(Rumours.settled("lights"), "the rumour is settled")
	t.check(Commission.now(SinkingData.QUEST) == SinkingWords.STEPS.asked, "the Journal says where the cart is")
	Run.P.position = Sinking.sq([95.0, 70.8])
	await t.step(30)
	await t.shot("sinking-cart.png")


func _t_march() -> void:
	await _start("cart")
	Sinking.begin()
	var stuck := 0
	for i in 2400:
		var back := Sinking.point(maxf(0, Sinking.w.s - 130))
		main.world.test_input = {"move": _aim(back) if Run.P.position.distance_to(back) > 20 else Vector2.ZERO}
		var was: float = Sinking.w.s
		await t.step(1)
		if Sinking.w.s <= was: stuck += 1
		if i == 700: await t.shot("sinking-march.png")
		if Sinking.phase() != "go": break
	t.check(Sinking.phase() == "stop", "the cart gets to where the lights are")
	t.check(stuck < 420, "without stopping long (%d frames)" % stuck)
	t.check(Sinking.w.fog > .9 and Hearth.is_dark(), "in the fog")
	t.check(["tilde", "marl"].all(func(k): return Mates.by(k).position.distance_to(Sinking.w.cart.position) < 90), "and they with it")
	for i in 42:
		await t.step(10)
		if Run.P.hp < Run.P.max or Run.mode != "play" or not Sinking.out():
			print("   hurt: ", i, " ", Run.P.hp, " ", Run.mode, " ", Run.E.filter(func(e): return e.aggro).map(func(e): return [e.type, e.position / SQ, e.has_meta("pale")]), " you ", Run.P.position / SQ)
	await t.shot("sinking-three.png")
	t.check(Sinking.out(), "and you can stand by the cart without falling")
	t.check(Sinking.w.road.has("yellow") and Sinking.left().size() == 3, "there are three")


func _t_yellow() -> void:
	await _start("lights")
	await t.step(30)
	var y: Dictionary = Sinking.w.road.yellow
	# straight after him, over the mud: he draws off, and those who lie there get up
	await _to(Sinking.sq([127, 95]))
	var from: Vector2 = y.p
	t.check(y.i > 0 or from.distance_to(Sinking.sq(SinkingData.YELLOW[0])) > 30, "he draws off before you")
	await t.shot("sinking-yellow.png")
	Run.P.position = Sinking.mud() + Vector2(110, -60)
	await t.step(2)
	t.check(Combat.speed_factor(Run.P, false) < .5, "the mud holds you")
	Run.P.position = Sinking.mud()
	await t.step(5)
	t.check(Sinking.w.road.foes.size() == 2 and Sinking.w.road.foes[0].aggro, "in the soft ground, two get up")
	await t.shot("sinking-ambush.png")
	_well()
	Combat.hit_enemy(y.body, 5, "frost", {}, {"form": "orb"})
	await t.step(3)
	t.check(Sinking.w.road.solved == ["yellow"] and Sinking.w.road.foes.size() == 3, "a spell puts his lantern out, and he is one more")
	t.check(Sinking.w.get("ruts", false), "and there are ruts to be seen")


func _t_seen() -> void:
	await _start("lights")
	var y: Dictionary = Sinking.w.road.yellow
	Run.P.position = y.p + Vector2.from_angle(y.look) * 260
	await t.step(20)
	t.check(Sinking._sees(y), "in front of him, he sees you")
	t.check(Sinking.near(y.p) != "sinking:grab", "and you can't take him")
	Run.P.position = y.p + Vector2.from_angle(y.look + PI) * 50
	t.check(not Sinking._sees(y) and Sinking.near(Run.P.position) == "sinking:grab", "from behind you can")


func _t_caught() -> void:
	await _start("lights")
	var y: Dictionary = Sinking.w.road.yellow
	await t.step(40)
	# round by the north, along the planks and down behind him
	Run.P.position = y.p + Vector2.from_angle(y.look + PI) * 52
	await t.step(3)
	t.check(Run.talk_to == "sinking:grab", "the prompt is there")
	await t.shot("sinking-grab.png")
	await t.tap("interact")
	await t.step(8)
	t.check(Sinking.w.road.solved == ["yellow"], "you have him")
	var e: Enemy = Sinking.w.road.foes[0]
	t.check(Sinking.w.road.foes.size() == 1 and e.yielded == "asking", "he yields, and nobody else gets up")
	Run.P.position = e.position + Vector2(40, 0)
	await t.step(4)
	t.check(Run.talk_to == "foe", "and you say what becomes of him")


func _t_pale() -> void:
	await _start("lights")
	Run.P.position = Sinking.point(90.0 * SQ)
	await t.step(60)
	t.check(Sinking.w.road.pale.es.size() == 6 and Sinking.w.road.pale.got == 0.0, "six of them, going nowhere")
	t.check(Hearth.is_dark(), "in the fog you can conjure a light")
	Hearth.conjure({"do": "wisp", "p": Sinking.sq([141, 88.6])})
	await t.step(5)
	t.check(not Hearth.lights().is_empty(), "a light of yours")
	var ok: bool = await _until(func(): return Sinking.w.road.pale.flash >= 0, 1500)
	t.check(ok, "they go to it")
	await t.shot("sinking-pale.png")
	await t.step(50)
	await t.shot("sinking-flash.png")
	t.check(await _until(func(): return Sinking.w.road.solved.has("pale"), 500), "and then to three flashes")


func _t_blue() -> void:
	await _start("lights")
	await t.step(60)
	Run.P.position = Sinking.point(105.0 * SQ)
	await t.step(100)
	t.check(Sinking.w.plates.size() > 3, "there is ice to step on")
	await t.shot("sinking-blue.png")
	await _to(Sinking.sq([148.1, 97.5]))
	await _to(Sinking.sq([150.8, 97.0]))
	t.check(not Tide.w.get("swept", false) and Run.P.position.distance_to(Sinking.sq([150.8, 97.0])) < 60, "and it holds you")
	t.check(await _until(func(): return Sinking.w.road.solved.has("blue"), 700), "the road falls behind you")
	await t.step(20)
	await t.shot("sinking-falls.png")
	t.check(Sinking.gone(Sinking.point(107.0 * SQ)) and not Tide.deck(Sinking.point(107.0 * SQ)), "there is water where it was")
	t.check(Run.P.position.distance_to(Sinking.sq([150.8, 97.0])) < 80, "you are where you were")
	await t.step(330)
	t.check(not Sinking.gone(Sinking.point(107.0 * SQ)), "they lay the spare planks")
	await t.shot("sinking-planks.png")


func _t_fell() -> void:
	await _start("lights")
	Run.P.position = Sinking.point(106.0 * SQ)
	t.check(await _until(func(): return Sinking.w.road.solved.has("blue"), 700), "it falls with you on it")
	await t.step(150)
	t.check(Run.P.position.distance_to(Sinking.point(100.0 * SQ)) < 260, "the water leaves you on the planks before it (%s)" % (Run.P.position / SQ))


func _t_board() -> void:
	await _start("lights")
	Run.P.position = Sinking.board() + Vector2(-20, -30)
	await t.step(4)
	t.check(Run.talk_to == "sinking:lift", "the loose board")
	await t.shot("sinking-board.png")
	await t.tap("interact")
	await t.step(5)
	t.check(Sinking._d().ice, "you have seen the ice")
	await t.shot("sinking-ice.png")
	Sinking.hit(Sinking.w.pile, "water", "orb")
	t.check(not Sinking._d().melted, "water does nothing to it")


func _t_melted() -> void:
	await _start("lights")
	Run.P.position = Sinking.board() + Vector2(-60, -90)
	Sinking._lift()
	Sinking.hit(Sinking.w.pile, "fire", "orb")
	await t.step(30)
	await t.shot("sinking-melt.png")
	t.check(Sinking._d().melted and Sinking.w.road.solved == ["blue"], "fire melts it, and the road goes")
	t.check(Sinking.gone(Sinking.point(102.4 * SQ)), "all of it")
	await t.step(330)
	t.check(not Sinking.gone(Sinking.point(102.4 * SQ)), "and they lay planks")


## The one that was left for last: what has happened when the fog opens.
func _last(what: String) -> void:
	await _start(what)
	t.check(await _until(func(): return Sinking.w.white > .9, 300), "the fog closes")
	t.check(await _until(func(): return Sinking.phase() == what and Sinking.w.white <= 0, 900), "and opens")
	await t.step(20)


func _t_men() -> void:
	await _last("yellow")
	await t.shot("sinking-left-1.png")
	t.check(Mates.by("marl") == null and Mates.by("tilde") != null, "they have taken Marl")
	Run.P.position = Sinking.sq(SinkingData.TILDE_LOST) + Vector2(34, -26)
	await t.step(20)
	t.check(Run.talk_to == "tilde", "Tilde is there (%s, %s, %s)" % [Run.talk_to, Mates.by("tilde").position / SQ, Run.P.position / SQ])
	await t.shot("sinking-men.png")
	Sinking.over()
	t.check(Sinking._d().salt == "men" and not Sinking._d().marl and Sinking.state() == "tell", "and so it is kept")


func _t_sea() -> void:
	await _last("blue")
	await t.shot("sinking-sea.png")
	t.check(Mates.list.filter(func(m): return m.kind == "person").size() == 3, "all three are there")
	Sinking.over()
	t.check(Sinking._d().salt == "sea" and Sinking._d().marl and Sinking._d().perkin, "and so it is kept")


func _t_boy() -> void:
	await _last("pale")
	t.check(Mates.by("perkin").position.distance_to(Sinking.sq(SinkingData.DROWNING)) < 5, "he is in the water")
	# as anybody would go: over the planks, on to the end, and up through the wood
	for k in [101, 103, 105, 107, 109, 111]:
		await _to(Sinking.point(k * SQ), 300)
		_well()
	for q in [ [149.6, 106.4], [152.9, 101.6], [153.0, 99.1]]:
		t.check(await _to(Sinking.sq(q), 1100), "you get to %s (%s)" % [q, Run.P.position / SQ])
		_well()
	t.check(Sinking.w.road.has("drown"), "in time (%.0f s left)" % Sinking.w.road.get("drown", 0))
	await t.shot("sinking-boy.png")
	t.check(Run.talk_to == "sinking:hand", "you can give him your hand (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	t.check(Sinking.w.road.get("saved", false) and Sinking.phase() == "back", "he is out")
	for q in [[152.4, 101.6], [149.6, 106.4]]:
		await _to(Sinking.sq(q), 900)
		_well()
	for k in [112, 110, 108, 106, 104, 102]:
		await _to(Sinking.point(k * SQ), 300)
		_well()
	await t.step(120)
	t.check(Mates.by("perkin").position.distance_to(Run.P.position) < 400, "and comes after you (%s)" % (Mates.by("perkin").position / SQ))


func _t_late() -> void:
	await _last("pale")
	Sinking.w.road.drown = 1.0
	await t.step(200)
	t.check(Mates.by("perkin") == null and Sinking.w.road.get("dead", false), "too late")
	Sinking.go_on()
	t.check(await _until(func(): return Sinking.phase() == "cross", 1200), "the two of them push on without him")
	Sinking.over()
	t.check(not Sinking._d().perkin, "and he is gone for good")


func _t_home() -> void:
	await _last("pale")
	Sinking._hand()
	Run.P.position = Sinking.point(93.0 * SQ)
	Mates.by("perkin").position = Sinking.point(91.0 * SQ)
	Sinking.go_on()
	t.check(await _until(func(): return Sinking.phase() == "cross", 900), "to the planks")
	await t.step(20)
	await t.shot("sinking-edge.png")
	Run.P.position = Sinking.point(Sinking.w.s - 74)
	await t.step(5)
	await t.tap("interact")
	await t.step(5)
	t.check(Grip.pushing(), "you have hold of it")
	for i in 1500:
		main.world.test_input = {"move": Sinking.along(Sinking.w.s)}
		await t.step(1)
		if i == 260: await t.shot("sinking-cross.png")
		if Sinking.phase() != "cross": break
	main.world.test_input = {}
	t.check(Sinking.phase() == "last", "over the planks (%.1f)" % (Sinking.w.s / SQ))
	t.check(await _until(func(): return Sinking.phase() == "end", 700), "to the end")
	await t.step(380)
	await t.shot("sinking-boat.png")
	t.check(Mates.list.filter(func(m): return m.kind == "person" and m.position.distance_to(Sinking.w.cart.position) < 420).size() == 3, "all of them across (%s)" % [Mates.list.map(func(m): return [m.id, m.mind, m.position / SQ])])
	t.check(not ZoneMarks.away("tilde"), "and Tilde has something to say")
	Sinking.over()
	t.check(Sinking._d().salt == "ship" and Save.d.quests[SinkingData.QUEST].state == "ready", "the salt is on the ship")
	await t.step(400)
	t.check(Sinking.w.fog < .1, "the fog lifts")


func _t_back() -> void:
	await _start("lights")
	Run.P.hp = 0
	var to := Sinking.wake_at("marsh")
	t.check(to.get("zone", "") == "marsh" and Sinking._d().tries == 1, "if you fall, you wake in the village")
	main.world.enter_zone("marsh", Vector2(to.x, to.y))
	await t.step(5)
	t.check(not Sinking.out() and Sinking.state() == "asked" and absf(Sinking.w.s - SinkingData.START * SQ) < 1, "and the cart is back too")


func _t_looks() -> void:
	for q in ["ship", "dead", "men", "sea"]:
		await _start(q)
		for id in ["sanna", "wystan", "abel", "tilde", "marl", "perkin"]:
			if ZoneMarks.away(id): continue
			var d: Dictionary = Quests.talk(id, func(): pass, func(): pass)
			t.check(d.get("text", "") != "", "%s: %s says something" % [q, id])
		if q == "men":
			Run.P.position = Sinking.sq([119.6, 100.0])
			await t.step(30)
			await _until(func(): return Run.fade <= 0.01, 300)
			await t.step(30)
			await t.shot("sinking-after-men.png")
		if q == "sea":
			Run.P.position = Sinking.point(100.0 * SQ)
			await t.step(30)
			await t.step(40)
			await t.shot("sinking-after-sea.png")

extends "res://tests/flow.gd"
## "The big one" (v0.134), piece by piece. One part: node tools/godot/test.mjs springs <part> [es]. Played whole: camp_play.

const PIECES_SP := ["throws", "foes", "caps", "stones", "weak", "hot", "whistle", "wheel", "bath", "talks", "pics"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES_SP)
	for part in PIECES_SP:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_s_" + part)
	main.world.test_input = {}


func _sat(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	Spout.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for e in Run.E.duplicate(): if e.trouble == "": e.hp = 0


## Set a mouth at a moment of its round: blowing (true) or just quiet.
func _moment(i: int, blows: bool) -> void:
	for k in 4000:
		Spout.w.clock[i] = k * .01
		if blows and absf(Vale.jet(i, Spout.w.clock[i]) - .1) < .02: return
		if not blows and Vale.jet(i, Spout.w.clock[i]) > 1 and Vale.jet(i, Spout.w.clock[i] - .06) <= 1 and k > 10: return


func _s_throws() -> void:
	await _sat("first")
	var i: int = SpoutData.MOUTHS[0]
	_moment(i, false)
	Run.P.position = Spout.vent(i) + Vector2(20, 10)
	await t.step(20)
	var hp: float = Run.P.hp
	t.check(hp == Run.P.max, "quiet, it does nothing to you")
	_moment(i, true)
	await t.step(3)
	t.check(Run.P.hp < hp, "it blows, and burns you (%d of %d)" % [hp - Run.P.hp, Run.P.max])
	t.check(not Run.P.hop.is_empty(), "and throws you")
	await t.step(50)
	var far: float = Run.P.position.distance_to(Spout.vent(i)) / 48
	t.check(far > 1.6 and not Run.zone.in_lava(Run.P.position), "%.1f squares away, on your feet" % far)
	for m in 4: t.check(not Run.zone.bad_step(Spout.mouth(m) + Vector2(60, 0), 14) or not Run.zone.bad_step(Spout.mouth(m) - Vector2(60, 0), 14), "you can stand by mouth %d" % m)


func _s_foes() -> void:
	await _sat("first")
	var i: int = SpoutData.MOUTHS[1]
	_moment(i, false)
	Run.P.position = Spout.vent(i) + Vector2(260, 60)
	var e: Enemy = main.world.add_creature(Enemy.make("imp", Spout.vent(i) + Vector2(10, 8), 3))
	e.stun = 9
	await t.step(6)
	var hp: float = e.hp
	_moment(i, true)
	await t.step(30)
	t.check(not is_instance_valid(e) or e.hp < hp, "it burns a creature too")
	t.check(not is_instance_valid(e) or e.position.distance_to(Spout.vent(i)) > 40, "and throws it")


func _s_caps() -> void:
	await _sat("asked")
	Run.P.position = Spout.mouth(0) + Vector2(150, 0)
	var n := 0
	for q in [[0, "earth"], [1, "steel"], [2, "plant"]]:
		_moment(SpoutData.MOUTHS[q[0]], false)
		for k in 5:
			var e = Spout.w.ents[q[0]]
			if e != null: await _hit(e, q[1])
		n += 1
		t.check(Spout._d().caps[q[0]] == q[1], "%s stops a mouth" % q[1])
		t.check(Spout.capped() == n, "%d stopped" % n)
	t.check(Spout.end() == "", "with one left it isn't over")
	var a: float = Spout.w.clock[SpoutData.MOUTHS[3]]
	await t.step(60)
	t.check(Spout.w.clock[SpoutData.MOUTHS[3]] - a > 1.9, "the last one goes quicker (%.2f)" % (Spout.w.clock[SpoutData.MOUTHS[3]] - a))


func _loose() -> Array: return Grip.rocks.filter(func(r): return r.has("spout"))


func _s_stones() -> void:
	await _sat("asked")
	var k: Dictionary = Grip.rocks[0]
	t.check(_loose().size() == SpoutData.STONES.size(), "there are loose stones")
	for r in _loose(): t.check(Heights.level(Run.zone, r.p) == Heights.level(Run.zone, Spout.mouth(0)), "the stone at %s is on the mouths' step" % (r.p / 48))
	Run.P.position = k.p + Vector2(38, 0)
	await t.step(4)
	t.check(Run.talk_to == "grip", "a stone can be taken")
	Grip.press()
	await t.step(4)
	Run.P.position = Spout.mouth(0) + Vector2(62, 0)
	_moment(SpoutData.MOUTHS[0], false)
	await t.step(3)
	t.check(Grip.carrying() and Grip.held.rock.has("place"), "with it by a mouth, the button stops it")
	await t.shot("spout-stone.png")
	Grip.press()
	await t.step(4)
	t.check(Spout._d().caps[0] == "stone" and not Grip.carrying(), "and it stays in")
	main.world.enter_zone("cinder", Vector2(104, 79.4) * 48)
	await t.step(10)
	t.check(_loose().size() == SpoutData.STONES.size() - 1 and Spout.capped() == 1, "back later, the same")


func _s_weak() -> void:
	await _sat("asked")
	Run.P.position = Spout.mouth(0) + Vector2(150, 0)
	var i: int = SpoutData.MOUTHS[0]
	_moment(i, false)
	for q in ["sand", "fire", "water"]: await _hit(Spout.w.ents[0], q, 2)
	t.check(Spout._d().caps[0] == "" and Spout.w.k[0] == 0, "sand, fire and water do nothing")
	_moment(i, true)
	await _hit(Spout.w.ents[0], "earth", 1)
	t.check(Spout.w.k[0] == 0, "nothing holds while it blows")
	_moment(i, false)
	Spout.push(0, "frost", 1.0)
	t.check(Spout.w.ice[0] > 10 and Spout._d().caps[0] == "" and Spout.jet(i) == 2.0, "ice holds for a while")
	Spout.w.ice[0] = .05
	await t.step(10)
	t.check(Spout.jet(i) != 2.0, "and is spat out")


func _s_hot() -> void:
	await _sat("three")
	_moment(SpoutData.MOUTHS[3], false)
	Run.P.position = Spout.mouth(3) + Vector2(120, 0)
	Spout.push(3, "steel", 1.0)
	t.check(Spout.end() == "hot" and Save.d.quests.spout.state == "done", "the four stopped, and it is done")
	await t.step(30)
	t.check(Spout.jet(0) != 2.0, "the great one comes back")
	Run.P.position = Spout.vent(0) + Vector2(20, 0)
	Run.P.hp = Run.P.max
	main.world.test_input = {"move": Vector2(0, -1), "aim": Run.P.position + Vector2(0, -300)}
	_moment(0, true)
	await t.step(3)
	var from: Vector2 = Run.P.hop.get("from", Vector2.ZERO)
	t.check(not Run.P.hop.is_empty() and Run.P.hp == Run.P.max, "it carries you and doesn't hurt")
	main.world.test_input = {}
	await t.step(60)
	t.check(Run.P.position.distance_to(from) > 4 * 48, "%.1f squares" % (Run.P.position.distance_to(from) / 48))


func _s_whistle() -> void:
	await _sat("three")
	var box: Dictionary = CampTalk.talk("odger", Quests._npc("odger"), func(): pass, func(): pass)
	t.check(box.options.size() == 1, "Odger remembers")
	box.options[0].fn.call()
	var two: Dictionary = Run.dialog_next
	t.check(two.options.size() == 2, "and you choose")
	two.options[0].fn.call()
	t.check(Spout.end() == "whistle" and Spout.high(0) == .5, "one is left open, and the great one is half as high")
	t.check(Spout.jet(SpoutData.MOUTHS[3]) == Vale.jet(SpoutData.MOUTHS[3], Spout.w.clock[SpoutData.MOUTHS[3]]), "the open one goes on")
	await t.step(10)


func _s_wheel() -> void:
	await _sat("asked")
	Run.P.position = Spout.mouth(1) + Vector2(70, 0)
	_moment(SpoutData.MOUTHS[1], false)
	await t.step(2)
	t.check(Spout.answers("earth", "create") == 1, "with the book, by a mouth")
	Spout.conjure("earth", "create", 1)
	t.check(Spout._d().caps[1] == "earth", "one conjuring stops it")


func _s_bath() -> void:
	for e in ["hot", "whistle"]:
		await _sat(e)
		Run.P.position = Spout.sq(SpoutData.TUB) + Vector2(0, 62)
		Run.P.hp = 10.0
		Run.fight = 0.0
		await t.step(6)
		t.check(Run.talk_to == "spout:tub", "the tub in the camp (%s, fight %.1f, %.0f away)" % [Run.talk_to, Run.fight, Run.P.position.distance_to(Spout.sq(SpoutData.TUB))])
		Spout.use("spout:tub")
		t.check(Run.P.hp == Run.P.max if e == "hot" else (Run.P.hp > 11 and Run.P.hp < Run.P.max), "%s: %d of %d" % [e, Run.P.hp, Run.P.max])
		t.check(not Spout.ready(), "and it has to heat up again")
		await t.shot("spout-tub-%s.png" % e)


func _s_talks() -> void:
	for q in ["first", "asked", "three", "hot", "whistle"]:
		await _sat(q)
		Run.P.position = Spout.sq(SpoutData.ODGER) + Vector2(0, 60)
		await t.step(6)
		t.check(Run.talk_to == "odger", "%s: Odger is there" % q)
		var box: Dictionary = CampTalk.talk("odger", Quests._npc("odger"), func(): pass, func(): pass)
		t.check(not box.is_empty(), "and has something to say")


func _s_pics() -> void:
	await _sat("three")
	main.world.camera.zoom = Vector2(.62, .62)
	Run.P.position = Vector2(104, 89) * 48
	_moment(1, false)
	_moment(5, true)
	await t.step(8)
	await t.shot("spout-three.png")
	Spout.finish("hot")
	Spout._d().caps[3] = "steel"
	_moment(0, true)
	await t.step(5)
	await t.shot("spout-hot.png")
	main.world.camera.zoom = Vector2.ONE

extends RefCounted
## "The mirror" (v0.143): the young bird of wind, winning her over, the five mirrors and the path of light through the cloud.

var t
const T := 48.0
const PARTS := ["places", "steals", "runs", "hurt", "gifts", "mirrors", "ills", "guides", "light", "creatures", "odo", "poor", "back", "panel", "looks", "looks2"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS or a == "room")
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)
	if OS.get_cmdline_user_args().has("room"): await _room()


func _calm() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


func _in(what: String, at = null) -> void:
	await t.from_save("mid", "crag", Vector2(113, 193) * T, {"kite": {"state": "done"}, "troubles": {"fogroad": {"state": "done", "at": 0, "el": "wind", "fit": "good"}}})
	Chick.rehearse(t.main.world, what)
	await t.step(3)
	_calm()
	Peaks.w.t = -100000.0
	if at != null: Run.P.position = at
	await t.step(2)


func _move(v: Vector2, run := false) -> void: t.main.world.test_input = {"slots": [false, false, false, false], "move": v, "run": run}


func _until(f: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if f.call(): return true
		await t.step(1)
	return f.call()


func _places() -> void:
	await _in("first")
	var z: Zone = Run.zone
	var levels := []
	for i in 5:
		var p := Chick.mirror(i)
		levels.append(Heights.level(z, p))
		var free := 0
		for k in 16: if not z.bad_step(p + Vector2.from_angle(TAU * k / 16) * 66, 14): free += 1
		t.check(free >= 9, "you can stand round mirror %d (%d of 16)" % [i, free])
		var from: Vector2 = Chick.w.way[ChickData.MIRRORS[i].from]
		t.check(Heights.level(z, from) == levels[i], "mirror %d is on the height you leave the way from (%s, %s)" % [i, levels[i], Heights.level(z, from)])
	print("   levels ", levels)
	for q in ChickData.PERCH: t.check(not z.bad_step(Chick.sq(q), 16), "she can sit at %s" % [q])
	t.check(range(16).any(func(k): return not z.bad_step(Chick.sq(ChickData.MIRRORS[2].lies) + Vector2.from_angle(TAU * k / 16) * 44, 14)) and Heights.level(z, Chick.sq(ChickData.MIRRORS[2].lies)) == levels[2], "the third lies where you can reach it")


func _steals() -> void:
	await _in("first")
	t.check(Chick.state() == "", "nothing yet")
	t.check(await _until(func(): return Chick.state() == "seen", 5), "she takes a mirror in front of you")
	t.check(Save.d.quests.mirror.state == "active" and Chick.w.carries, "and the quest begins")
	await t.step(20)
	await t.shot("chick-steals.png")
	t.check(await _until(func(): return Chick.w.mode == "perch", 6), "she sits down in the meadow")
	t.check(not Chick.w.carries, "and has left it somewhere")


func _runs() -> void:
	await _in("seen")
	t.check(await _until(func(): return Chick.w.mode == "perch", 6), "she is there")
	var at: Vector2 = Chick.w.at
	Run.P.position = at + Vector2(7 * T, 0)
	_move(Vector2.LEFT, true)
	t.check(await _until(func(): return Chick.w.mode == "fly" and Chick.w.then == "gone", 4), "run at her and she goes")
	t.check(Run.P.position.distance_to(at) > ChickData.SHY * T, "long before you get there")
	_move(Vector2.ZERO)
	await t.step(240)
	t.check(Chick.w.mode == "gone", "for a good while")
	t.check(await _until(func(): return Chick.w.mode == "perch", 14), "and she comes back")


func _hurt() -> void:
	await _in("seen")
	await _until(func(): return Chick.w.mode == "perch", 6)
	Chick._d().trust = 2
	for k in 16:      # (from somewhere with nothing in between)
		var way := Vector2.from_angle(TAU * k / 16)
		if range(1, 11).all(func(u): return not Run.zone.bad_step(Chick.w.at + way * u * 24, 14)):
			Run.P.position = Chick.w.at + way * 5 * T
			break
	await t.step(3)
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": Chick.w.at, "move": Vector2.ZERO}
	t.check(await _until(func(): return Chick.w.mode == "fly", 3), "your magic frightens her")
	_move(Vector2.ZERO)
	t.check(Chick._d().trust == 1 and Chick.w.wait > 15, "she trusts you less, and is longer in coming back")


func _gifts() -> void:
	await _in("seen")
	var had := Purse.coins()
	for n in 3:
		t.check(await _until(func(): return Chick.w.mode == "perch", 8), "she sits")
		Run.P.position = Chick.w.at + Vector2(5.5 * T, 10)
		await t.step(3)
		t.check(Run.talk_to == "chick:leave", "you can leave her something (%s)" % Run.talk_to)
		await t.tap("interact")
		await t.step(2)
		t.check(Chick.w.gift != null and Purse.coins() == had - n - 1, "a crown on the ground")
		await t.step(70)
		t.check(Chick.w.mode == "perch", "she waits while you are by it")
		if n == 0: await t.shot("chick-gift.png")
		_move(Vector2.RIGHT)
		t.check(await _until(func(): return Chick.w.mode == "takes", 6), "step back and she comes")
		_move(Vector2.ZERO)
		await t.step(30)
		if n == 0: await t.shot("chick-takes.png")
		t.check(await _until(func(): return Chick._d().gave == n + 1, 4), "and takes it (%d)" % (n + 1))
	t.check(Chick._d().trust == 3 and Chick.w.mode == "perch", "the third time she stays")
	_move((Chick.w.at - Run.P.position).normalized())
	t.check(await _until(func(): return Run.talk_to == "chick:hand", 8), "and lets you walk up to her")
	_move(Vector2.ZERO)
	await t.tap("interact")
	await t.step(3)
	t.check(NamePad.me.visible and Run.mode == "menu", "you give her a name")
	await t.shot("chick-name.png")
	NamePad.me._end("  ")
	await t.step(3)
	t.check(Chick.state() == "seen" and Run.mode == "play", "with none, you can think it over")
	await t.tap("interact")
	await t.step(3)
	NamePad.me._end("Brisa")
	await t.step(3)
	t.check(Chick.state() == "friend" and Chick.name_() == "Brisa" and Chick.now().contains("Brisa"), "and she has one: %s" % Chick.now())


## Turns a mirror with the stick until it looks where it should.
func _turn(i: int) -> bool:
	Run.P.position = Chick.mirror(i) + Vector2(0, 68)
	for k in 16:
		if not Run.zone.bad_step(Run.P.position, 14): break
		Run.P.position = Chick.mirror(i) + Vector2.from_angle(TAU * k / 16) * 68
	await t.step(3)
	if Run.talk_to != "chick:turn:%d" % i:
		print("   talk_to ", Run.talk_to, " fight ", Run.fight)
		return false
	await t.tap("interact")
	for s in 60 * 14:
		if Chick.is_set(i): break
		if Chick.w.hand != i: return false
		var a: float = angle_difference(Chick.w.turn[i], (Chick.next(i) - Chick.mirror(i)).angle())
		var u := Vector2.from_angle(Chick.w.turn[i]).orthogonal() * -1.0
		_move(u * signf(a) if absf(a) > .012 else Vector2.ZERO)
		await t.step(1)
		if s == 40 and i == 0: await t.shot("chick-turning.png")
	_move(Vector2.ZERO)
	return Chick.is_set(i)


func _mirrors() -> void:
	await _in("mirrors")
	Chick._d().well = [true, true, true, true, true]
	var was: Vector2 = Run.P.position
	t.check(await _turn(0), "the first looks at the second")
	t.check(Chick.w.hand == -1 and Run.talk_to != "chick:turn:0", "and stays as it is")
	await t.step(50)
	t.check(Chick.w.look.length() < 30, "the view comes back")
	Run.P.position = Chick.mirror(1) + Vector2(0, 68)
	await t.step(3)
	await t.tap("interact")
	var at: Vector2 = Run.P.position
	_move(Vector2.RIGHT)
	await t.step(60)
	t.check(Run.P.position.distance_to(at) < 3, "with your hands on one you don't walk")
	await t.tap("interact")
	await t.step(20)
	t.check(Chick.w.hand == -1 and Run.P.position.distance_to(at) > 10, "let go and you do")
	_move(Vector2.ZERO)
	for i in [1, 2, 3]: t.check(await _turn(i), "mirror %d looks at the next" % i)
	t.check(Chick.wanted() == 4, "one left")


func _ills() -> void:
	await _in("mirrors", Chick.sq([58, 172]) + Vector2(0, 70))
	await t.step(3)
	t.check(Run.talk_to == "chick:branch", "a branch over the second")
	Chick.w.world.test_input = {"slots": [false, true, false, false], "aim": Chick.mirror(1), "move": Vector2.ZERO}
	t.check(await _until(func(): return Chick.well(1), 4), "a spell takes it off")
	_move(Vector2.ZERO)
	await _until(func(): return Run.fight <= 0, 8)
	await t.step(2)
	t.check(Run.talk_to == "chick:turn:1", "and now it turns (%s)" % Run.talk_to)
	Run.P.position = Chick.sq(ChickData.MIRRORS[2].lies) + Vector2(-34, 0)
	await t.step(3)
	t.check(Run.talk_to == "grip", "the third is on the ground")
	await t.tap("interact")
	await t.step(2)
	t.check(Grip.carrying(), "in your arms")
	Run.P.position = Chick.mirror(2) + Vector2(-68, 0)
	await t.step(3)
	await t.shot("chick-carried.png")
	await t.tap("interact")
	await t.step(3)
	t.check(Chick.well(2) and not Grip.busy() and Run.talk_to == "chick:turn:2", "and back on its rock (%s)" % Run.talk_to)
	Run.P.position = Chick.mirror(3) + Vector2(0, 68)
	await t.step(3)
	t.check(Run.talk_to == "chick:wipe", "the fourth is misted")
	await t.tap("interact")
	t.check(await _until(func(): return Chick.well(3), 3), "wiped")
	await t.step(2)
	t.check(Run.talk_to == "chick:turn:3", "and it turns")


## Follow her up the mountain, on foot: she always waits where you can see her, and ends at the mirror.
func _guides() -> void:
	await _in("mirrors")
	Chick._d().well = [true, true, true, true, true]
	for i in 5:
		Chick._d().set = range(5).map(func(k): return k < i)
		var u0 := Chick._along(Run.P.position)
		var goal := Chick._along(Chick.w.way[ChickData.MIRRORS[i].from])
		var far := 0.0
		var u := u0
		while absf(goal - u) > 20:
			u = move_toward(u, goal, 9.0)
			Run.P.position = Chick._point(u)
			_calm()
			await t.step(2)
			if Chick.w.mode != "gone": far = maxf(far, Chick.w.at.distance_to(Run.P.position))
		t.check(far < 760, "to mirror %d she never gets out of sight (%.0f)" % [i, far])
		Run.P.position = Chick.mirror(i) + Vector2(60, 60)
		t.check(await _until(func(): return Chick.w.mode == "perch" and Chick.w.at.distance_to(Chick.mirror(i)) < 90, 6), "and she waits by it")
		if i == 4: await t.shot("chick-cloud.png")


func _light() -> void:
	await _in("last")
	t.check(Peaks.in_cloud(Vector2(70, 116.4) * T), "in the cloud")
	t.check(await _turn(4), "the last one looks at the lip of the cloud")
	t.check(await _until(func(): return Chick.w.show >= 0, 8), "and she begins")
	await t.step(100)
	await t.shot("chick-light1.png")
	await t.step(150)
	await t.shot("chick-light2.png")
	await t.step(170)
	await t.shot("chick-light3.png")
	t.check(await _until(func(): return Chick.state() == "done", 12), "the path is open")
	t.check(not Peaks.in_cloud(Vector2(70, 116.4) * T) and Peaks.in_cloud(Vector2(30, 117) * T), "there is no cloud on it, and there is off it")
	t.check(Save.d.quests.mirror.state == "done" and Chick.w.show < 0, "done")
	await t.step(90)
	await t.shot("chick-path.png")
	t.check(Chick.w.look.length() < 5, "and you are back where you were")


func _creatures() -> void:
	await _in("done", Vector2(56, 118.4) * T)
	var e: Enemy = t.main.world.add_creature(Enemy.make("hawk", Vector2(66, 117.2) * T, 2))
	e.r = 12
	Run.P.iframes = 99
	await t.step(80)
	t.check(not is_instance_valid(e) or Chick._off_lane(e.position)[0] > 60, "it keeps off the light (%.0f)" % (Chick._off_lane(e.position)[0] if is_instance_valid(e) else -1.0))


func _odo() -> void:
	await _in("seen")
	var no := func(): pass
	var a := Quests.talk("odo", no, no)
	t.check(a.text == tr(ChickWords.O_SEEN[0]) and a.options.size() == 2, "Odo blames the hawks")
	a.options[0].fn.call()
	var b := Quests.talk("odo", no, no)
	t.check(b.text.contains(tr(ChickWords.O_HAWK)), "and tells you how you make friends with a mule")
	Chick._d().state = "friend"
	Chick._d().name = "Brisa"
	t.check(Quests.talk("odo", no, no).text.contains("Brisa"), "he hears her name")
	Chick._d().state = "done"
	t.check(Quests.talk("odo", no, no).text == tr(ChickWords.O_DONE[0]), "and sees the light")


func _poor() -> void:
	await _in("seen")
	Purse._d().coins = 0
	await _until(func(): return Chick.w.mode == "perch", 6)
	Run.P.position = Chick.w.at + Vector2(5.5 * T, 10)
	await t.step(3)
	t.check(Run.talk_to != "chick:leave", "with nothing that shines, nothing to leave")
	var no := func(): pass
	Quests.talk("odo", no, no).options[0].fn.call()
	Quests.talk("odo", no, no)
	t.check(Chick._d().buttons == ChickData.BUTTONS, "Odo gives you buttons")
	await t.step(3)
	t.check(Run.talk_to == "chick:leave", "and they will do")
	await t.tap("interact")
	t.check(Chick._d().buttons == ChickData.BUTTONS - 1, "one less")


func _back() -> void:
	await _in("last")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(5)
	t.check(not Chick.on(), "not in Hollowmere")
	t.main.world.enter_zone("crag", Vector2(80, 113) * T)
	await t.step(5)
	t.check(Chick._d().set.count(true) == 4 and Chick.friend(), "back later, the same")
	_calm()
	t.check(await _until(func(): return Chick.w.mode == "perch", 8), "and she comes to you")


func _panel() -> void:
	for q in ["first", "seen", "hand", "mirrors", "last", "done"]:
		await _in(q)
		await t.step(20)
		t.check(Run.zone.id == "crag" and not Run.zone.bad_step(Run.P.position, 12), "F1: %s" % q)


func _looks() -> void:
	await _in("mirrors")
	await _until(func(): return Chick.w.mode == "perch", 6)
	await t.step(60)
	await t.shot("chick-mirror1.png")
	Run.P.position = Chick.mirror(1) + Vector2(90, 60)
	await t.step(120)
	await t.shot("chick-mirror2.png")
	Run.P.position = Chick.mirror(3) + Vector2(90, 60)
	await t.step(120)
	await t.shot("chick-mirror4.png")


func _looks2() -> void:
	await _in("done")
	await t.step(60)
	await t.shot("chick-lane1.png")
	Run.P.position = Vector2(48, 134) * T
	await t.step(60)
	await t.shot("chick-lane2.png")
	Run.P.position = Vector2(66, 93) * T
	await t.step(90)
	await t.shot("chick-rest.png")


## (to find room for things when the map changes) node tools/godot/test.mjs chick room
func _room() -> void:
	await _in("first")
	for q in ChickData.PERCH + [ChickData.MIRRORS[2].lies]:
		var out := []
		for r in range(1, 9):
			for k in 16:
				var p := Chick.sq(q) + Vector2.from_angle(TAU * k / 16) * r * 24
				if out.size() < 5 and not Run.zone.bad_step(p, 30) and Heights.level(Run.zone, p) == Heights.level(Run.zone, Chick.sq(q)): out.append((p / T).snappedf(.1))
		print("   room by ", q, " ", out)

extends "res://tests/door_play.gd"
## "A heap of stones" played whole (v0.119) with the keys, from Thora at the stakes to the quarry at work and its wagon: covering those
## who run to it and picking up whoever falls (all), leaving them to it (alone), and after having lied about the night (lie).
## About a minute and a half each: node tools/godot/test.mjs colossus_play <all | alone | lie> [es]

const WAYS := ["all", "alone", "lie"]
var kind_ := true
var by_hand := {"covered": 0, "shots": 0}


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in WAYS)
	for part in WAYS:
		if not only.is_empty() and not only.has(part): continue
		print("   -- %s" % part)
		kind_ = part != "alone"
		await _play_through(part)


func _play_through(how: String) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	Colossus.rehearse(t.main.world, "lie" if how == "lie" else "thora")
	await t.step(4)
	_ready_()
	t.check(await _walk(Mates.by("thora").position, func(): return Run.talk_to == "thora", 40), "you get to Thora")
	await t.tap("interact")
	await _answer([ColossusWords.Q_READY, ColossusWords.Q_GO])
	await t.step(20)
	t.check(Colossus.state() == "fight" and Run.mode == "play", "and down you go")
	if how == "lie":
		t.check(await _walk(Vector2(76.0, 48.6) * T, func(): return Colossus.fighting(), 60), "by the ramp, with them behind you")
	else:
		t.check(await _until(func(): return Colossus.fighting(), 1600), "Roald and his pick")
	await _bout()
	await _answer([ColossusWords.Q_NOW, DoorWords.Q_TAKE], 1200)
	await t.step(150)
	P = t.player()
	t.check(Colossus.works() and Run.mode == "play", "six days later")
	_log("fell that day: %s; in all: %s" % [Colossus._d().dead, OpenDoor._d().dead])
	_all_say()
	# to the mine, by the gate of the new barrier; then up the incline, sitting down
	t.check(await _walk(OpenDoor.w.adit + Vector2(0, 100), func(): return t.player().position.distance_to(OpenDoor.w.adit) < 130, 60), "through the new gate to the mine")
	t.check(await _walk(QuarryWorks.wagon() + Vector2(0, 60), func(): return Run.talk_to == "quarry:wagon", 60), "and to the wagon")
	await t.tap("interact")
	await t.step(20)
	t.check(QuarryWorks.riding(), "you get in")
	t.check(await _until(func(): return not QuarryWorks.riding(), 1500), "and up")
	t.check(Heights.level(Run.zone, t.player().position) == 3, "to the rim")


## Somebody of sorts playing it.
func _bout() -> void:
	var secs := 0.0
	var from := Run.time
	var low := 1.0
	var stage := ""
	while secs < 230 and Colossus.state() == "fight":
		await t.step(3)
		secs += .05
		P = t.player()
		if Run.mode == "dead":
			_log("you fall")
			await _until(func(): return Run.mode == "play" and t.player().hp > 0, 900)
			await _walk(Vector2(76.0, 48.6) * T, func(): return Colossus.fighting(), 60)
			continue
		low = minf(low, P.hp / P.max)
		var w := Colossus.w
		var now := "%s, %d wedges, %s" % [w.mode, Colossus.wedges(), w.wedge]
		if now != stage:
			stage = now
			_log("%s; on the ground: %s" % [now, Mates.people().filter(func(m): return m.mind == "down").map(func(m): return m.id)])
		var at: Vector2 = w.at
		var behind: Vector2 = at - Vector2.from_angle(w.face) * 230
		var go := behind
		var aim := at
		var slots := [false, false, false, false]
		var down := OpenDoor.calls()
		down.sort_custom(func(a, b): return a.position.distance_to(P.position) < b.position.distance_to(P.position))
		if w.mode == "up": slots[0] = P.position.distance_to(at) < 330
		if kind_ and down.size() and w.mode == "up": go = down[0].position
		elif w.mode == "kneel" and w.wedge == "dry":
			go = at - Vector2.from_angle(w.face) * 95
			slots[2] = P.position.distance_to(at) < 130
		elif w.mode == "kneel" and kind_ and w.man != null and is_instance_valid(w.man):
			go = w.man.position + (w.man.position - at).normalized() * 34
			slots[3] = not w.arm.is_empty() and w.arm.tele.t < .35      # (a shield lasts little: as it comes down)
		# round it, not through it
		if P.position.distance_to(at) < 260 and (go - P.position).length() > 60 and Geometry2D.get_closest_point_to_segment(at, P.position, go).distance_to(at) < 90:
			var u := (P.position - at).normalized()
			go = at + u.rotated(.7 * signf(u.angle_to(go - at))) * 200
		var move := _toward(go) if P.position.distance_to(go) > 22 else Vector2.ZERO
		var dash := false
		for q in Run.TE: if q.t < .25 and not slots[3] and Vector2(q.x, q.y).distance_to(P.position) < q.r + 10: dash = true
		t.main.world.test_input = {"move": move, "run": move != Vector2.ZERO, "dash": dash, "aim": aim, "slots": slots}
	t.main.world.test_input = {}
	_log("%.0f s of fighting, %d%% of your health at the lowest" % [Run.time - from, low * 100])
	t.check(Colossus.state() == "over", "it is in pieces")

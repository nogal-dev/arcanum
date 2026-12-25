extends "res://tests/witch_play.gd"
## "Three flashes" played whole (v0.127) with the keys, from Abel's door to what is left: throwing them out by day, the trap, handing him over,
## and changing your mind on the quay. node tools/godot/test.mjs beacon_play <out | trap | sold | stop> [es]

const ENDINGS := ["out", "trap", "sold", "stop"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in ENDINGS)
	for part in ENDINGS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			await _all(part)


## With your spells, on whoever is nearest; those who have Abel first, and up the tower after whoever went.
func _brawl() -> void:
	var secs := 0.0
	while secs < 150 and not Beacon.w.get("won", false):
		_well()
		Run.P.mana = Run.P.max_mana
		await t.step(4)
		secs += .067
		if Run.talk_to == "beacon:up" or Run.talk_to == "foe":
			t.main.world.test_input = {}
			var foe := Run.talk_to == "foe"
			await t.tap("interact")
			if foe: await _answer([BanditData.BIND.label], 60)
			await t.step(4)
			continue
		var P_ := Run.P
		var up: bool = not Beacon.w.up.is_empty() and Beacon.w.up.t < BeaconData.LIGHTS
		var foes: Array = Run.E.filter(func(e): return e.camp == BeaconData.CAMP and e.hp > 0 and e.yielded in ["", "asking"])
		if foes.is_empty() and not up: continue
		foes.sort_custom(func(a, b): return a.position.distance_to(P_.position) - (900 if a.has_meta("drags") else 0) < b.position.distance_to(P_.position) - (900 if b.has_meta("drags") else 0))
		var e: Enemy = foes[0] if not foes.is_empty() else null
		var to: Vector2 = Beacon.sq(BeaconData.DOOR) if up else e.position
		var d := P_.position.distance_to(to)
		var way := _find(P_.position, to)
		t.main.world.test_input = {"move": P_.position.direction_to(way[0] if way.size() else to) if d > (30 if up or e.yielded == "asking" else 200) else Vector2.ZERO, "aim": e.position if e != null else to, "slots": [not up and e.yielded == "", false, false, false]}
	t.main.world.test_input = {}
	_log("%.0f s of fighting" % secs)
	t.check(Beacon.w.get("won", false), "none of them is left")


func _light() -> void:
	t.check(await _until(func(): return t.main.front.visible, 300), "up at the lamp")
	await t.step(40)
	await t.tap("conjure")
	await t.step(30)
	await t.tap("move_right")
	await t.step(5)
	await t.tap("cast_1")
	await t.step(150)
	t.check(Beacon.lit(), "you light it with the element in front of you (%s)" % Beacon.el())
	await t.tap("ui_cancel")
	t.check(await _until(func(): return t.main.dialog.visible, 300), "Abel, beside you")
	await _on()
	t.check(Beacon.state() == "done" and Artifacts.has("glass") and Save.d.quests.beacon.state == "done", "it is done, and the glass is yours")


func _cross() -> void:
	t.check(await _to_spot(Vector2(113.4, 75.6) * 48, 40), "to the village's quay")
	if not Run.talk_to.begins_with("tide:boat"): await _straight(Tide.w.boats[0].p, func(): return Run.talk_to.begins_with("tide:boat"))
	await t.tap("interact")
	await t.step(10)
	t.check(Tide.aboard(), "aboard (%s)" % Run.talk_to)
	for q in [[112.6, 70.6], [117.5, 70.6]]: await _row(q, 12)
	await _over_there()
## (the long middle of the way, which the marsh's own tests row whole, is passed over)
func _over_there() -> void:
	await _row([122, 74], 12)
	Tide.w.boats[Tide.w.on].p = Vector2(190, 81) * 48
	await _row([203.6, 82.2], 25)


func _step_out(to: Vector2) -> void:
	for i in 80:
		_well()
		if Run.talk_to == "tide:out": await t.tap("interact")
		if not Tide.aboard(): break
		t.main.world.test_input = {"move": Run.P.position.direction_to(to), "aim": to}
		await t.step(4)
	t.main.world.test_input = {}
	t.check(not Tide.aboard(), "you step out")


func _all(how: String) -> void:
	await t.from_save("late", "marsh", Vector2(93.4, 67.6) * 48, {"artifacts": {"have": [], "worn": []}, "karma": 60.0})
	Beacon.rehearse(t.main.world, "door")
	shielded = true
	Tide.set_high(true)
	await t.step(20)
	await _talk("abel", [BeaconWords.Q_FLASH, BeaconWords.Q_DO, BeaconWords.BYE])
	t.check(Beacon.state() == "asked" and Save.d.quests.beacon.state == "active", "it is asked")
	Tide.set_high(true)
	await _cross()
	await _step_out(Beacon.sq([202.8, 78.0]))
	for q in [[201.4, 75.2], [198.9, 71.2]]: await _straight(Beacon.sq(q), func(): return Run.P.position.distance_to(Beacon.sq(q)) < 24)
	t.check(Beacon.polite(), "and nobody stops you")
	var door = Settle.doors.filter(func(d): return d.home == "keeper")[0]
	t.check(await _to_spot(door.step(), 30), "his door")
	if not door.open:
		await _straight(door.middle(), func(): return Run.talk_to.begins_with("door"))
		t.check(Run.talk_to.begins_with("door"), "it opens (%s)" % Run.talk_to)
		await t.tap("interact")
		await t.step(30)
	for p in [door.middle(), door.middle() * 2 - door.step()]: await _straight(p, func(): return Run.P.position.distance_to(p) < 12)
	await _straight(Settle.spot("marsh", "keeper", 4.4, 2.2), func(): return Run.talk_to == "beacon:lisle")
	t.check(Run.talk_to == "beacon:lisle", "a chair left for you (%s)" % Run.talk_to)
	await t.tap("interact")
	if how == "out":
		await _answer([BeaconWords.Q_DARK, BeaconWords.Q_OUT, BeaconWords.Q_ON])
		await _brawl()
		t.check(Beacon.end() == "out" and Beacon.state() == "tell", "thrown out")
		Run.P.position = Vector2(93.4, 67.6) * 48
		await t.step(20)
		await _talk("abel", [BeaconWords.Q_LIGHT])
		await _light()
		return
	await _answer([BeaconWords.Q_WANT, BeaconWords.Q_YES, BeaconWords.BYE])
	t.check(Beacon._d().offer == BeaconData.SHARE and Beacon._d().yes, "a deal")
	Run.P.position = Vector2(93.4, 67.6) * 48
	await t.step(20)
	if how == "trap":
		await _talk("abel", [BeaconWords.Q_OFFER, BeaconWords.Q_TRAP] + Beacon.friends().reduce(func(a, id): return a + ["%s" % tr(BeaconWords.Q_ASK).format({"name": tr(Quests._npc(id).name)}), BeaconWords.Q_ON], []) + [BeaconWords.Q_TONIGHT])
		t.check(Beacon._d().help.size() == Beacon.friends().size(), "all of them come (%s)" % str(Beacon._d().help))
	else: await _talk("abel", [BeaconWords.Q_OFFER, BeaconWords.Q_SELL, BeaconWords.Q_ROW])
	await t.step(20)
	t.check(Beacon.rowing() and Tide.aboard(), "that evening, in the boat")
	await _over_there()
	t.check(Beacon.w.get("ph", "") == "meet", "they are on the quay")
	var purse := Purse.coins()
	match how:
		"trap":
			await _answer([BeaconWords.Q_ON, BeaconWords.Q_NOW])
			await _brawl()
			t.check(Beacon.end() == "trap", "the trap worked (%s)" % Beacon.end())
			await _answer([BeaconWords.Q_LIGHT])
			await _light()
		"sold":
			await _answer([BeaconWords.Q_ON, BeaconWords.Q_ON, BeaconWords.Q_ON, BeaconWords.Q_SILENT, BeaconWords.Q_TAKE_IT])
			await t.step(20)
			t.check(Beacon.end() == "sold" and Purse.coins() == purse + BeaconData.SHARE and Artifacts.has("blind"), "sold, and paid")
			await _talk("sanna", [BeaconWords.Q_TRUTH])
			t.check(Beacon._d().told == "truth", "Sanna knows")
		"stop":
			await _answer([BeaconWords.Q_ON, BeaconWords.Q_ON, BeaconWords.Q_ON, BeaconWords.Q_STOP])
			await _brawl()
			t.check(Beacon.end() in ["out", "lost"], "one way or the other (%s)" % Beacon.end())
			if Beacon.end() == "out":
				await _answer([BeaconWords.Q_LIGHT])
				await _light()

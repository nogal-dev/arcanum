extends "res://tests/flow_play.gd"
## "A drop" (v0.155) from beginning to end with the keys, once per ending: two proofs (some), three (all), and the lie (dead).
## node tools/godot/test.mjs drop_play <some | all | dead> [es]

const HOWS := ["some", "all", "dead"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in HOWS)
	for part in HOWS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _all(part)
	t.main.world.test_input = {}


func _all(how: String) -> void:
	var W := DropWords
	await t.from_save("mid", "rime", Vector2(108, 57) * 48, {"slots": [{"el": "fire", "form": "orb"}, {"el": "water", "form": "orb"}, {"el": null, "form": null}, {"el": null, "form": null}]})
	Save.d.erase("drop")
	shielded = true
	await t.step(60)
	var coins := Purse.coins()
	t.check(Drop.state() == "", "nobody has asked you anything")
	await _to(Vector2(92.6, 56.6) * 48, 30)
	await _talk("ilse", [W.Q_YES, W.Q_ON, W.Q_WHO, W.Q_HOW, W.Q_LOOK])
	t.check(Drop.state() == "asked", "Ilse asks you to look")
	if t.failures: return
	await _wall(1080, "solveig")
	await _talk("ilse", [W.Q_SEEN, W.BYE])
	t.check(Drop._d().paper == "have", "she gives you the drawing")
	if t.failures: return
	await _drawing()
	await _talk("ilse", [W.Q_HAND, W.Q_ON, W.BYE])
	if t.failures: return
	if how == "all": await _fish()
	if t.failures: return
	await _wall(2660, "carter")
	await _watch()
	await _talk("ilse", ([W.Q_FISH] if how == "all" else []) + [W.Q_WATCH, W.Q_ON, W.Q_BELL])
	t.check(Drop.state() == "sure", "she is sure")
	if t.failures: return
	await _to(Drop.sq([105.7, 57.2]), 20)
	await _still()
	await t.step(6)
	t.check(Run.talk_to in ["drop:bell", "ilse"], "you get to the belfry (%s)" % Run.talk_to)
	if Run.talk_to != "drop:bell":
		Run.P.position = Drop.sq([105.7, 56.6])
		await t.step(6)
	await t.tap("interact")
	t.check(Drop.state() == "rung", "and ring the bell (%s)" % Run.talk_to)
	await t.step(420)
	for id in ["gro", "eskil", "leif"]: t.check(Run.people[id].at.distance_to(Drop.sq(DropData.RALLY[id])) < 60, "%s has come" % id)
	if how == "dead":
		await _talk("ilse", [W.Q_DEAD, W.Q_ON, W.Q_LEAVE])
		Save.d.troubles.frozenwell = {"state": "done", "at": 0, "el": "fire", "fit": "perfect", "look": ""}
		Run.trouble = {}
	else: await _talk("ilse", [W.Q_ALIVE, W.Q_ON, W.Q_ON, W.Q_ON, "Take it"] if how == "all" else [W.Q_ALIVE, W.Q_ON, W.Q_ON, "Take it"])
	t.check(Drop.told() == how and Save.d.quests.drop.state == "done", "it ends: %s" % Drop.told())
	await t.step(30)
	t.check(Purse.coins() - coins == (0 if how == "dead" else 40), "paid %d" % (Purse.coins() - coins))
	if how == "dead":
		await t.step(200)
		await _to(Vector2(107.6, 57.4) * 48, 30)
		await _talk("ilse", [PurseData.REFUSE])      # (what the well was worth, first)
		if t.main.dialog.visible: await t.tap("ui_cancel")
		await t.step(10)
		await _talk("ilse", [W.Q_SORRY, W.Q_ON, W.Q_LEAVE])
		t.check(Drop.told() == "late", "and you can still own up")


func _enter(x: float):
	await _to(Drop.sq([88.0, 62 - x / DropData.WIDE * 14]), 22)
	await _still()
	await t.step(6)
	if Run.talk_to != "drop:wall":      # (Ilse is beside it)
		Run.P.position = Drop.sq([87.0, 62 - x / DropData.WIDE * 14 - .9])
		await t.step(6)
	await t.tap("interact")
	await t.step(24)
	t.check(t.main.front.visible, "you look into the ice (%s)" % Run.talk_to)
	return t.main.front.scene


func _leave() -> void:
	for i in 3: if t.main.front.visible:
		await t.tap("ui_cancel")
		await t.step(14)


func _wall(x: float, id: String) -> void:
	var s = await _enter(x)
	if s == null: return
	if s.cam > s.on_him(id, s.FACE).x - 300: s.cam = maxf(0, s.on_him(id, s.FACE).x - 800)
	s.hand = s.on_him(id, s.FACE) - Vector2(s.cam, 0)
	await t.step(2)
	Run.P.mana = Run.P.max_mana
	await t.tap("conjure")
	await t.step(24)
	t.main.front.choose("water")
	await t.step(100)
	t.check(s.found(id), "you see %s (%.2f)" % [id, s.covered(id)])
	if id != "carter": await _leave()


func _drawing() -> void:
	var s = await _enter(1080)
	if s == null: return
	await t.tap("belt")
	await t.step(2)
	s.hand = s.on_him("solveig", Vector2(300, 480)) - Vector2(s.cam, 0)
	await t.step(2)
	await t.tap("interact")
	s.hand = s.on_him("solveig", s.ARM) - Vector2(s.cam, 0)
	await t.step(2)
	await t.tap("interact")
	t.check(Drop._d().paper == "known", "the hand has moved (%s)" % s.mode)
	await _leave()


func _watch() -> void:
	var s = t.main.front.scene
	s.hand = s.on_him("carter", s.WATCH) - Vector2(s.cam, 0)
	await t.step(2)
	await t.tap("interact")
	await t.step(20)
	Pulse.w.t = .5      # (the longest wait there is)
	var secs := 0.0
	while not Drop._d().watch and secs < 30:
		await t.step(6)
		secs += .1
	print("   the watch: %.1f s" % secs)
	t.check(secs < 9, "you don't wait long for it (%.1f s)" % secs)
	t.check(Drop._d().watch, "one second (%s)" % s.mode)
	await _leave()


func _fish() -> void:
	await _to(Vector2(110.6, 70) * 48, 40)
	await _to(Vector2(110.5, 75.3) * 48, 20, 12)
	await _still()
	for i in 40:
		if Drop.w.ent == null: break
		if Run.talk_to == "drop:strike": await t.tap("interact")
		await t.step(25)
	t.check(Drop.w.rock != null, "with the bar, you get the fish out (%.2f, %s, at %s, fight %s)" % [Drop.w.cut, Run.talk_to, Run.P.position / 48, Run.fight])
	if Drop.w.rock == null: return
	for i in 20:
		if Grip.carrying(): break
		await t.tap("interact")
		await t.step(6)
	t.check(Grip.carrying(), "and take it up")
	await _to(Vector2(110.6, 70) * 48, 40)
	await _to(Vector2(94.6, 56.6) * 48, 40)
	await _to(Drop.PAIL_AT() + Vector2(46, 10), 24)
	await t.tap("interact")
	t.check(Drop._d().fish == "pail", "in the bucket")
	for i in 60:
		if Drop._d().fish == "alive": break
		await t.step(60)
	t.check(Drop._d().fish == "alive", "it splashes")


func _still() -> void:
	t.main.world.test_input = {}
	await t.step(8)

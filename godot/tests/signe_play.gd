extends "res://tests/door_play.gd"
## "Three and one" played whole (v0.120) with the keys: Thora's question, the mine's board and her name, the way into the covered gallery
## from above, the door, and what you tell: all of it (thora), a lie to Dunstan (lie) or that you found nothing (none). And the stone
## that walks, all the way home behind you (stone). Only the mine's puzzles, the days and the Stoneheart are skipped.
## About a minute each: node tools/godot/test.mjs signe_play <thora | lie | none | stone> [es]

const WAYS := ["thora", "lie", "none", "stone"]
const W = preload("res://data/signe_words.gd")


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in WAYS)
	for part in WAYS:
		if not only.is_empty() and not only.has(part): continue
		print("   -- %s" % part)
		if part == "stone": await _stone()
		else: await _whole(part)


## Go up to it and press the button.
func _use(at: Vector2, what: String, most := 40.0) -> void:
	var ok: bool = await _walk(at, func(): return Run.talk_to == what, most)
	t.check(ok, "you get to %s (%s)" % [what, Run.talk_to])
	if ok: await t.tap("interact")
	await t.step(6)
## Straight on, until you are somewhere else.
func _on(way: Vector2, zone: String) -> bool:
	t.main.world.test_input = {"move": way}
	var ok: bool = await _until(func(): return Run.zone.id == zone, 240)
	t.main.world.test_input = {}
	return ok
func _calm_() -> void: for e in Run.E: if e.trouble == "": e.position = Vector2(-4000, -4000)
func _to(zone: String, at: Vector2) -> void:
	t.main.world.enter_zone(zone, at)
	await t.step(6)
	_ready_()
	_calm_()
func _days(n: float) -> void:
	Signe._d().at -= n * KarmaData.DAY
	await _to("hub", Vector2(1500, 1268))
	await _to("quarry", Signe.sq([118.0, 166.0]))


func _whole(how: String) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268), {"seals": []})
	Signe.rehearse(t.main.world, "ask")
	await t.step(4)
	_ready_()
	_calm_()
	await _use(Mates.by("thora").position, "thora")
	await _answer([W.Q_WHO, W.Q_TAKE, QuarryWords.Q_BYE])
	await t.step(10)
	t.check(Signe.state() == "asked" and Artifacts.worn("canary"), "you take it on, with the canary on your belt")
	await _walk(OpenDoor.w.adit + Vector2(0, 130), func(): return t.player().position.distance_to(OpenDoor.w.adit) < 140, 60)
	t.check(await _on(Vector2.UP, "deep1"), "into the mine")
	await t.step(20)
	_ready_()
	_calm_()
	await _use(Signe.sq(SigneData.BOARD) + Vector2(-20, 0), "signe:board")
	t.check(t.main.front.visible and t.main.front.scene.what == "tags", "the board is seen from the front")
	await t.step(30)
	await t.tap("interact")
	t.check(t.main.front.scene._said == "signe", "and hers is the empty hook")
	await t.tap("ui_cancel")
	await t.step(30)
	t.check(not t.main.front.visible, "you step back")
	P.position = Signe.sq(SigneData.CHALK) + Vector2(10, 130)
	await _use(Signe.sq(SigneData.CHALK) + Vector2(0, 20), "signe:chalk")
	if how != "none":
		# from the north rim of the pit, down over the edge to the high step
		await _to("quarry", Vector2(82.5 * T, 9.0 * T))
		await _use(Signe.outside(), "signe:in")
		await _until(func(): return Run.zone.id == "covered" and Run.fade <= 0, 200)
		P = t.player()
		t.check(Run.zone.id == "covered", "into the gallery")
		await _use(Signe.w.c + Vector2(0, 40), "signe:bar")
		await _until(func(): return Signe.w.k >= 1, 200)
		await _use(Signe.sq(SigneData.SHE) + Vector2(-26, 40), "signe:she")
		await _until(func(): return Run.talk_to == "signe:take", 300)
		await t.tap("interact")
		await t.step(10)
		t.check(Signe.tag(), "with her tag and her lamp")
		await _use(Signe.marks() + Vector2(24, 6), "signe:marks")
		await t.step(30)
		await t.tap("ui_cancel")
		await t.step(30)
		t.check(not t.main.front.visible, "you step back from the door")
		t.check(await _walk(Signe.sq([13.2, 37.6]), func(): return Run.zone.id == "quarry", 40), "and out again")
		await t.step(20)
	await _to("quarry", Vector2(92.0 * T, 50.0 * T))
	if how == "lie":
		await _use(Mates.by("dunstan").position, "dunstan")
		await _answer([W.Q_TAG, W.Q_LIE, QuarryWords.Q_BYE])
	else:
		await _use(Mates.by("thora").position, "thora")
		await _answer([W.Q_UP, QuarryWords.Q_BYE] if how == "none" else [W.Q_TELL, W.Q_LAMPS, W.Q_FOUR, QuarryWords.Q_BYE])
	await t.step(10)
	t.check(Signe.told() == {"thora": "thora", "lie": "dunstan", "none": "none"}[how], "you have told: %s" % Signe.told())
	await _days(4)
	if how == "thora":
		t.check(Signe.cleared() and Signe.gone() and Signe.buried(), "days later")
		await _to("quarry", Vector2(92.0 * T, 50.0 * T))
		await _use(Mates.by("thora").position, "thora")
		await _answer([QuarryWords.Q_BYE])
		Save.d.seals.append("stone")
		Run.talk_to = ""
		await t.step(20)
		await _use(Mates.by("thora").position, "thora")
		await _until(func(): return t.main.dialog.visible, 100)
		await _answer([QuarryWords.Q_TAKE])
		t.check(Signe.state() == "paid", "and paid")
	elif how == "lie":
		t.check(await _walk(Signe.sq(SigneData.WAITS), func(): return t.main.dialog.visible, 30), "she is waiting for you by the road")
		await _answer([W.Q_SPARE, W.Q_SILENT, QuarryWords.Q_BYE])
		await t.step(10)
		t.check(Signe.cold(), "you too")
		_all_say()
	else:
		if not t.main.dialog.visible: t.check(await _walk(Signe.sq(SigneData.WAITS), func(): return t.main.dialog.visible or Run.talk_to == "thora", 30), "she is waiting for you by the road")
		if not t.main.dialog.visible: await t.tap("interact")
		await _answer([W.Q_COME])
		await _until(func(): return Run.zone.id == "covered" and Run.fade <= 0, 300)
		P = t.player()
		await _answer([W.Q_SILENT])
		await _use(Signe.w.c + Vector2(0, 40), "signe:bar")
		t.check(await _walk(Signe.w.c + Vector2(30, 40), func(): return Signe.w.has("saw"), 30) or await _until(func(): return Signe.w.has("saw"), 900), "she goes in")
		await _answer([W.Q_HELP])
		await _until(func(): return Run.zone.id == "quarry" and Run.fade <= 0, 400)
		t.check(Signe.buried() and Signe.gone(), "and the two of you carry her out")
	t.check(Run.mode == "play", "it ends with you on your feet")


## All the way home, walking and looking ahead, as anybody would who wants to see whether it still comes.
func _stone() -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	QuarrySecrets.rehearse(t.main.world, "stone")
	await t.step(4)
	_ready_()
	_calm_()
	var S := QuarrySecrets.live
	var from: Vector2 = S.stone.p
	P.position = from + Vector2(0, -60)
	await t.step(5)
	var way := _find(P.position, QuarrySecrets.sq([26.0, 22.0]))
	t.check(way.size() > 60, "there is a way (%d steps)" % way.size())
	var secs := 0.0
	var farthest := 0.0
	var pushed := 0
	while secs < 130 and not QuarrySecrets._d().home:
		while way.size() > 1 and P.position.distance_to(way[0]) < 26: way.pop_front()
		var u: Vector2 = (way[0] - P.position).normalized()
		var there := P.position.distance_to(way[-1]) < 30
		var gap: float = S.stone.p.distance_to(P.position)
		farthest = maxf(farthest, gap)
		if S.stone.back >= 0: pushed += 1
		t.main.world.test_input = {"move": Vector2.ZERO if there or gap > 480 else u, "aim": P.position + (P.position - S.stone.p).normalized() * 200}
		await t.step(3)
		secs += .05
	t.main.world.test_input = {}
	_log("%.0f s; the farthest it was from you: %d; pushed: %d; it is at %s" % [secs, farthest, pushed, S.stone.p / T])
	t.check(QuarrySecrets._d().home and pushed == 0, "it follows you all the way home")
	await _until(func(): return S.stone.sink >= 1, 400)
	await _use(QuarrySecrets.sq(SecretData.RING) + Vector2(0, 20), "secret:down")
	await _until(func(): return Run.zone.id == "under" and Run.fade <= 0, 300)
	P = t.player()
	await _use(QuarrySecrets.sq(SecretData.HANGS) + Vector2(0, 30), "secret:hang")
	t.check(Artifacts.has("plumb"), "and the plumb line is yours")
	t.check(await _walk(Vector2(Run.zone.size.x / 2, Run.zone.size.y - 20), func(): return Run.zone.id == "quarry", 40), "and up again")

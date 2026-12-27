extends "res://tests/flow_play.gd"
## "The smoke" (v0.135) from beginning to end with the keys: down the chimney, the iron post, the wages, the house below, the ledge and the letter,
## that goes to each of the three. node tools/godot/test.mjs smoke_play <aldous | wenna | bryn> [es]

const TO := ["aldous", "wenna", "bryn"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in TO)
	for part in TO:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _all(part)
	t.main.world.test_input = {}


func _all(who: String) -> void:
	var W := SmokeWords
	await t.from_save("late", "cinder", Vector2(140, 74) * 48, {"seals": [], "flow": {"state": "done"}, "troubles": {"dryfield": {"state": "done", "at": 0.0, "el": "water", "fit": "perfect", "look": "", "by": "you"}}})
	Save.d.erase("smoke")
	shielded = true
	await t.step(60)
	t.check(Smoke.state() == "", "nobody has told you anything")
	await _to(Smoke.sq(SmokeData.UP), 30)
	t.check(Run.talk_to == "smoke:down", "you get to the chimney that smokes")
	await t.tap("interact")
	await t.step(80)
	t.check(Run.zone.id == "vega", "and climb down")
	if t.failures: return
	await _talk("aldous", [W.Q_SMOKE, W.Q_DOOR, W.Q_ON, W.Q_NOISE, W.Q_DRAIN, W.Q_WHY, W.Q_DO, W.Q_COUNT])
	t.check(Smoke.state() == "asked", "he asks you to count the rings")
	if t.failures: return
	if who == "aldous": await _below()
	if t.failures: return
	await _up()
	if t.failures: return
	t.check(await _to(Smoke.sq([222.9, 45.2]), 30, 120), "you walk to the valley door")
	await t.step(6)
	await _still()
	t.check(Run.talk_to == "smoke:post", "the post is there (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Smoke.state() == "read", "you have looked at it")
	await t.step(60)
	t.check(t.main.front.visible and t.main.front.scene.what == "gauge", "from the front")
	await t.tap("ui_cancel")
	await t.step(30)
	t.check(not t.main.front.visible, "and you step back")
	if t.failures: return
	await _ledge()
	if t.failures: return
	await _to(Smoke.sq(SmokeData.UP), 30, 120)
	await _still()
	await t.tap("interact")
	await t.step(80)
	if who == "aldous":
		await _talk("aldous", [W.Q_NOT, W.Q_ONE, W.Q_ON, W.Q_ON, W.Q_KNOW, W.Q_ON, "Take it"])
		t.check(Smoke.state() == "done", "he pays you")
		await _up()      # (having said nothing, he doesn't ask again until you come back)
		await _to(Smoke.sq(SmokeData.UP), 30)
		await _still()
		await t.tap("interact")
		await t.step(80)
		await _talk("aldous", [W.Q_SHOW, W.Q_ON, W.Q_ON, W.Q_ARM])
		await t.step(80)
		t.check(Run.zone.id == "cinder" and Smoke.out(), "and he climbs out with you")
		await _talk("aldous", [W.BYE])
		await t.shot("smoke-play-out.png")
	else:
		await _talk("aldous", [W.Q_NOT, W.Q_ONE, W.Q_ON, W.Q_ON, W.Q_ON, "Take it"])
		t.check(Smoke.state() == "done", "he pays you")
		await _up()
		if t.failures: return
		await _to(Vector2(40, 58) * 48, 40, 150)
		await _still()
		Purse._d().thanked.append("dryfield")      # (she would thank you for the field first)
		await _talk(who, [W.Q_SHOW, W.Q_ON, W.Q_ON, W.BYE] if who == "wenna" else [W.Q_ON, W.Q_ON, SpillWords.Q_LETTER, W.Q_ON])
		t.check(Smoke.letter() == who, "the letter is with %s" % who)
	t.check(Save.d.quests.smoke.state == "done", "and it is over")


func _still() -> void:
	for i in 60:
		if Run.fight <= 0: break
		for e in Run.E.duplicate(): if e.trouble == "": e.no_death = true; e.hp = 0
		_well()
		await t.step(12)


func _up() -> void:
	await _to(Smoke.sq([5.0, 10.6]), 30)
	await t.step(4)
	t.check(Run.talk_to == "smoke:up", "you go back to the irons (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(80)
	t.check(Run.zone.id == "cinder", "and out")


## The cupboard, the ash by hand, and what hangs behind the last door.
func _below() -> void:
	var c := Smoke.sq(SmokeData.CUPBOARD)
	t.check(await _to(c + Vector2(-4, 86), 34), "you get to the cupboard")
	for i in 12:
		if Run.talk_to == "grip": break
		t.main.world.test_input = {"move": Vector2.UP}
		await t.step(3)
	t.main.world.test_input = {}
	t.check(Run.talk_to == "grip", "and take hold of it")
	await t.tap("interact")
	for i in 60:
		if Smoke._d().open: break
		t.main.world.test_input = {"move": Vector2.UP}
		await t.step(6)
	t.main.world.test_input = {}
	t.check(Smoke._d().open, "there's a hole behind")
	if t.failures: return
	await t.tap("interact")
	await t.step(10)
	t.check(await _to(Smoke.sq([18.9, 15.9]), 26), "through to the table laid for six")
	for i in 10:
		if Smoke._d().ash <= 0: break
		await t.tap("interact")
		await t.step(30)
	t.check(Smoke._d().ash <= 0, "you dig through the ash")
	if t.failures: return
	t.check(await _to(Smoke.sq([32.6, 24.2]), 30), "through the beds to the last house")
	await t.step(4)
	if Run.talk_to != "smoke:nail": await _to(Smoke.sq([33.3, 24.4]), 14)
	t.check(Run.talk_to == "smoke:nail", "and the nail (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Artifacts.has("bellows"), "the bellows are yours")


## The spout that throws you up, the letter, and the way down.
func _ledge() -> void:
	var v := Spout.vent(SmokeData.VENT)
	t.check(await _to(v, 60, 60), "you get to the lone spout")
	await _still()
	for i in 200:
		if Storeys.height(Run.P) > 0 and Run.P.hop.is_empty(): break
		Run.P.hp = Run.P.max
		await t.step(6)
	t.check(Storeys.height(Run.P) > 0, "it throws you up")
	await _to(Smoke.sq(SmokeData.STAKE) + Vector2(-20, 30), 20)
	await _still()
	t.check(Run.talk_to == "smoke:letter", "the stake, and its letter (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	t.main.paper.close()
	await t.step(20)
	t.check(Smoke.letter() == "mine", "you have it")
	if t.failures: return
	for i in 60:
		if Storeys.height(Run.P) <= 0 and Run.P.hop.is_empty(): break
		t.main.world.test_input = {"move": Vector2.DOWN}
		await t.step(6)
	t.main.world.test_input = {}
	t.check(Storeys.height(Run.P) <= 0, "and jump down")

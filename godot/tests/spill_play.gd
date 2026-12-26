extends "res://tests/camp_play.gd"
## "The great night" (v0.137) from beginning to end with the keys, once per ending: node tools/godot/test.mjs spill_play
## <camp | farm | deal | drain> [es]

const WAYS_S := ["camp", "farm", "deal", "drain"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in WAYS_S)
	for part in WAYS_S:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _great(part)
	t.main.world.test_input = {}


func _start_at(at: Vector2) -> void:
	await t.from_save("late", "cinder", at, {"seals": []})
	for k in ["favour", "smoke", "spill", "spout"]: Save.d.erase(k)
	Spill.rehearse(t.main.world, "bryn")
	await t.step(20)
	Save.d.favour = {"pick": "wall", "state": "done", "how": "black", "asked": true, "met": "yes"}
	Save.d.smoke.out = true
	Save.d.slots[0] = {"el": "earth", "form": "orb"}
	Save.d.slots[1] = {"el": "water", "form": "orb"}
	shielded = true
	t.main.world.enter_zone("cinder", at)
	await t.step(80)


func _press_e(what: String) -> bool:
	var ready: bool = await _until(func(): return Run.talk_to == what, 120)
	t.check(ready, "you can use %s (%s)" % [what, Run.talk_to])
	if not ready: return false
	await t.tap("interact")
	await t.step(6)
	return true


func _kill() -> void:
	for e in Run.E: if e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(4)


func _great(way: String) -> void:
	var W := SpillWords
	var K := SpillData
	await _start_at(Spill.sq(K.BRYN) + Vector2(-90, 0))
	await _kill()
	await _talk("bryn", [W.Q_ON, W.Q_ON, W.Q_YES if way == "deal" else W.Q_NO, W.BYE])
	t.check(Spill.bryn() == ("yes" if way == "deal" else "no"), "you've answered Bryn")
	Run.P.position = Run.people.aldous.at + Vector2(-90, 60)
	await t.step(10)
	await _kill()
	if way == "drain": Save.d.favour.how = "together"
	await _talk("aldous", [W.Q_TIME, W.Q_ON, W.A_NEITHER, W.Q_DRAIN if way == "drain" else W.Q_TONIGHT])
	t.check(await _hold(func(): return Spill.night(), 300), "the night")
	if t.failures: return
	var from := Run.time
	if way == "drain": await _drain()
	else: await _down(way)
	if t.failures: return
	_log("%s after %.0f s" % [Spill.end(), Run.time - from])
	t.check(await _hold(func(): return Spill.w.get("ph", "") == "morn", 4200), "morning")
	await t.step(60)
	if way == "deal":
		t.check(Spill.deal() and Spill.dead("odger"), "his, and Odger")
		await _to(Run.people.bryn.at + Vector2(-60, 0), 30)
		await _talk("bryn", [W.Q_ODGER, W.Q_IRON])
		t.check(Artifacts.has("iron"), "the iron")
	elif way == "drain":
		await _talk(Spill.elder(), [W.Q_ON, W.Q_TAKE])
		t.check(Artifacts.has("stake"), "the stake")
	else: t.check(Spill.lost(way) and Spill._d().saved.size() >= 2, "%s lost, and %d things out" % [way, Spill._d().saved.size()])
	t.check(Spill.state() == "done" and Save.d.quests.spill.state == "done", "and done")


func _down(way: String) -> void:
	var K := SpillData
	var to := "farm" if way == "farm" else "camp"
	if way != "deal":
		# held where it comes out: a heap, then with magic
		await _to(Spill.sq(K.HEAPS[0]) + Vector2(0, 62), 30)
		await _press_e("spill:heap0")
		t.check(await _hold(func(): return Spill.w.hold > 0, 300), "the heap holds it")
	await _to(Spill.sq(K.WHEEL) + Vector2(0, 50), 26, 90)
	if Spill.w.way != to: await _press_e("spill:wheel")
	t.check(await _hold(func(): return Spill.w.way == to, 300), "toward the %s" % to)
	if way == "deal": return t.check(await _hold(func(): return Spill.over(), 16000), "and not a word")
	await _to(Spill.sq(K.WAKES[to]) + Vector2(0, 50), 26, 90)
	await _press_e("spill:%s" % to)
	t.check(Spill.w.woke[to], "they're awake, the lava at %.0f" % Spill.w.head)
	await t.step(60)
	Run.P.position = Spill.sq([99, 46] if to == "camp" else [52, 60])
	t.check(await _hold(func(): return Spill.over(), 20000), "it comes")


func _drain() -> void:
	var K := SpillData
	Spill.w.dig.k = .6      # (six more minutes of the same)
	for i in 60:
		if Spill.over(): break
		await _kill()
		if Spill.w.dig.cool < 4:
			await _to(Spill.sq(K.HIDES) + Vector2(-60, 0), 20)
			if Run.talk_to == "spill:hide":
				await t.tap("interact")
				await t.step(6)
				await _to(Spill.sq(K.ROCK) + Vector2(-112, 0), 24)
				await t.tap("interact")
		await _hold(func(): return Spill.over() or Spill.w.dig.cool < 2, 900)
	t.check(Spill.end() == "drain" and Spill._d().dead.is_empty(), "the drain, and all of them")

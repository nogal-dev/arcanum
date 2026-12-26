extends "res://tests/camp_play.gd"
## "The wall" and "The pasture" (v0.136) from beginning to end with the keys, once per way: node tools/godot/test.mjs favour_play
## <magic | hand | black | washed | night | hay | meet> [es]

const WAYS_F := ["magic", "hand", "black", "washed", "night", "hay", "meet"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in WAYS_F)
	for part in WAYS_F:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _whole(part)
	t.main.world.test_input = {}


func _start_at(at: Vector2) -> void:
	await t.from_save("late", "cinder", at, {"seals": [], "flow": {"state": "done", "end": "held", "led": [[0, "gate"], [1, "sand"], [2, "crust"]]}, "herd": {"state": "done", "end": "all", "out": [0, 1, 2, 3, 4, 5], "kid": true},
		"troubles": {"dryfield": {"state": "done", "at": 0.0, "el": "water", "fit": "perfect", "look": "", "by": "you"}}})
	for k in ["favour", "spout", "smoke"]: Save.d.erase(k)
	Purse._d().thanked.append("dryfield")
	Save.d.slots[0] = {"el": "earth", "form": "orb"}
	shielded = true
	t.main.world.enter_zone("cinder", at)
	await t.step(80)


func _clear() -> void:
	for e in Run.E: if e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(6)


func _whole(way: String) -> void:
	var W := FavourWords
	var wall := way in ["magic", "hand", "black", "meet"]
	await _start_at(Vector2(38, 56) * 48 if wall else Vector2(80, 29) * 48)
	await _clear()
	if wall: await _talk("wenna", [W.Q_ON, W.Q_HOW, W.Q_WALL])
	else: await _talk("tansy", [W.Q_ON, W.Q_HOW, W.Q_PASTURE])
	t.check(Favour.state() == "do", "you take the favour")
	if t.failures: return
	match way:
		"magic":
			await _to(Favour.sq([41.6, 50.0]), 30)
			for i in 6: await _cast(Favour.part(i), func(): return Favour._d().parts[i][0] >= 1 or Favour.state() == "tell", 20)
			for k in 12:
				if Favour.state() == "tell": break
				await _clear()
				var i := Favour.gap_near(Favour.part(3), 999)
				if i >= 0: await _cast(Favour.part(i), func(): return Favour._d().parts[i][0] >= 1 or Favour.state() == "tell", 20)
			t.check(Favour.how() == "magic", "the wall is up")
		"hand":
			for k in 7:
				if Favour.state() == "tell": break
				await _to(Favour.sq(FavourData.HEAP) + Vector2(10, 66), 26)
				await _clear()
				await t.tap("interact")
				await t.step(6)
				var i := Favour.gap_near(Run.P.position, 9999)
				if i < 0: break
				await _to(Favour.part(i) + Vector2(-50, 0), 28)
				await t.tap("interact")
				await t.step(6)
			await _hold(func():
				for e in Run.E: if e.has_meta("favour"): e.no_death = true; e.hp = 0
				return Favour.state() == "tell", 1800)
			t.check(Favour.how() == "hand", "the wall is up")
		"washed":
			t.check(await _to(Favour.sq([54, 36.4]), 40, 90), "you get to the grass")
			Save.d.slots[0] = {"el": "water", "form": "orb"}
			for k in 30:
				if Favour.w.grass.all(func(g): return g.ash <= FavourData.CLEAN): break
				var bad: Array = Favour.w.grass.filter(func(g): return g.ash > FavourData.CLEAN)
				var g: Dictionary = bad[0]
				await _to(g.p + Vector2(60, 120), 70)
				await _cast(g.p, func(): return g.ash <= FavourData.CLEAN, 6)
			await _hold(func(): return Favour.state() == "tell", 900)
			t.check(Favour.how() == "washed", "they eat")
		"night":
			await _talk("tansy", [W.Q_NIGHT, W.Q_GO])
			await t.step(80)
			t.check(Favour.mode() == "night", "you wait for the dark")
			if t.failures: return
			for q in [[62, 36], [54, 32], [45.4, 31.4], [42.4, 34], [36.4, 41.6], [32.6, 42.8]]:
				for i in 200:
					if Favour.mode() != "night" or Run.P.position.distance_to(Favour.sq(q)) < 34: break
					t.main.world.test_input = {"move": Vector2.ZERO if Favour.w.dog.wake > .3 else (Favour.sq(q) - Run.P.position).normalized()}
					await t.step(8)
			t.main.world.test_input = {}
			await _hold(func(): return Favour.mode() == "", 1500)
			await t.step(60)
			t.check(Favour.how() == "night" and not Favour._d().caught, "they eat, and nobody has seen you")
		_:
			if wall:
				t.check(await _to(Vector2(80, 29) * 48, 60, 120), "you walk up to the camp")
				await _still_here()
				await _talk("tansy", [W.Q_ASK_WALL, W.Q_ON, W.Q_COME])
			else:
				t.check(await _to(Vector2(38, 55) * 48, 60, 120), "you walk down to the farm")
				await _still_here()
				await _talk("wenna", [W.Q_ASK_HAY, W.Q_ON, W.Q_COME])
			await t.step(80)
			t.check(Favour.mode() == "work", "and they come")
			if t.failures: return
			await _rows()
	if t.failures: return
	if way in ["magic", "hand", "washed", "night"]:
		await _still_here()
		await t.shot("favour-play-%s.png" % way)
		_log("at %s, fight %.1f, body %s" % [Run.P.position / 48, Run.fight, Favour.w.body])
		await _talk("wenna" if wall else "tansy", [W.Q_TAKE])
	t.check(Favour.state() == "done" and Save.d.quests[FavourData.QUESTS[Favour.pick()]].state == "done", "and it is over")
	if way != "meet" or t.failures: return
	Save.d.smoke = {"state": "done", "post": true}
	t.main.world.enter_zone("vega", Smoke.sq(SmokeData.SPAWN))
	await t.step(60)
	await _talk("aldous", [W.Q_DOWN, W.Q_COME])
	await t.step(60)
	t.check(Favour.mode() == "gather", "Aldous comes down with you")
	await _hold(func(): return Favour.met(), 4000)
	t.check(Favour.met(), "and they have somebody to ask")


func _still_here() -> void:
	for i in 10:
		await _clear()
		if Run.fight <= 0: break
		await t.step(30)


func _rows() -> void:
	for k in 4:
		t.check(await _to(Favour.from() + (Vector2(-10, 60) if Favour.w.work.kind == "wall" else Vector2(20, 74)), 24, 20), "to the load")
		await t.step(4)
		await t.tap("interact")
		await t.step(6)
		t.check(Grip.carrying(), "you take one (%s)" % Run.talk_to)
		if t.failures: return
		var d := Favour.dest()
		await _to(d + Vector2(46, 30), 34, 20)
		await t.tap("interact")
		await t.step(6)
		t.check(Favour.w.work.n == k + 1, "and give it")
		if t.failures: return
	await _hold(func(): return Favour.w.work.st == "fight", 1500)
	await t.step(200)
	var from := Run.time
	await _hold(func():
		for e in Run.E: if e.has_meta("favour"): e.hp -= .4
		return Favour.w.work.st == "whistle", 3000)
	_log("the fight took %.0f s" % (Run.time - from))
	await _hold(func(): return Favour.w.work.st == "bread" and Favour.w.scene.is_empty(), 4000)
	t.check(await _to(Favour.sq(FavourData.WORK[Favour.w.work.kind].loaf) + Vector2(0, 80), 40, 20), "to the bread")
	await t.step(6)
	await t.tap("interact")
	await t.step(20)
	t.check(Favour.w.work.st == "after", "you eat with them (%s)" % Run.talk_to)

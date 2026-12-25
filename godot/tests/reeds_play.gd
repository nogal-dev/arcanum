extends "res://tests/door_play.gd"
## "The night in the reeds" played whole (v0.124) with the keys, from Sanna to the planks nailed across: once in silence, once seen,
## once burning the reeds and once coming too late. node tools/godot/test.mjs reeds_play <quiet | fight | fire | lost> [es]

const ENDS := ["quiet", "fight", "fire", "lost"]
var shielded := false


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in ENDS)
	for part in ENDS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			await _whole(part)


## (what is being tried is the way, not the fight)
func _well() -> void:
	Run.P.hp = Run.P.max
	if shielded: Run.P.iframes = maxf(Run.P.iframes, .5)
func _go(at: Array, near := 34.0, quiet := true, most := 70.0) -> bool:
	var to := ReedNight.sq(at)
	return await _walk(to, func():
		_well()
		return t.player().position.distance_to(to) < near, most, quiet)
func _talk(id: String, labels: Array) -> void:
	var at := func() -> Vector2: return Mates.by(id).position if Mates.by(id) != null else Run.people[id].at
	t.check(await _walk(at.call(), func():
		_well()
		return Run.talk_to == id, 60), "you get to %s" % id)
	await t.tap("interact")
	await _answer(labels)
	await t.step(10)
func _row(at: Array, most := 60.0) -> bool:
	var to := ReedNight.sq(at)
	var secs := 0.0
	while secs < most and Run.P.position.distance_to(to) > 20:
		_well()
		t.main.world.test_input = {"move": Run.P.position.direction_to(to)}
		await t.step(6)
		secs += .1
	t.main.world.test_input = {}
	_log("rowed %.0f s, to %s" % [secs, Run.P.position / 48])
	return Run.P.position.distance_to(to) <= 110
## Push on to the shore until you can step out, and out.
func _land(to: Vector2) -> void:
	for i in 60:
		_well()
		t.main.world.test_input = {"move": Run.P.position.direction_to(to), "aim": to}
		await t.step(4)
		if Run.talk_to == "tide:out": break
	t.main.world.test_input = {"aim": to}
	await t.step(20)
	await t.tap("interact")
	await t.step(5)
	t.main.world.test_input = {}
	t.check(not Tide.aboard(), "you step out")
func _fates() -> String: return str(ReedNight.w.who.map(func(k): return "%s %s" % [k.id, k.st]))


func _untie(id: String) -> void:
	var k := ReedNight.by(id)
	t.check(await _walk(k.m.position, func():
		_well()
		return Run.talk_to == "reeds:untie:" + id or k.st != "tied", 40, true), "you get to %s (%s, talk «%s»)" % [id, _fates(), Run.talk_to])
	await t.tap("interact")
	await _until(func():
		_well()
		return k.st != "tied" or not ReedNight.w.has("knot"), 300)
	t.check(k.st == "loose", "%s is loose" % id)


func _whole(how: String) -> void:
	await t.from_save("late", "marsh", Vector2(94.6, 65.6) * T, {"seals": [], "camps": {}, "quests": {"sinking": {"state": "done", "n": 0}}, "marsh": {"state": "done", "salt": "men", "marl": false, "perkin": true, "last": "yellow", "sunk": true}})
	for e in Run.E.duplicate(): if e.trouble == "" and e.camp == "": e.no_death = true; e.hp = 0
	await t.step(5)
	await _talk("sanna", [ReedWords.Q_WHY, ReedWords.Q_GO, ReedWords.Q_DARK])
	await t.step(20)
	t.check(ReedNight.mode() == "night", "it gets dark")
	await _talk("wystan", [ReedWords.Q_BARGE, ReedWords.Q_OK, ReedWords.BYE])
	if how == "lost": await _late()
	else:
		var b: Vector2 = Tide.w.boats[0].p
		t.check(await _walk(b, func():
			return Run.talk_to == "tide:boat:0", 30, true), "you get to the boat (%s)" % (b / 48))
		await t.tap("interact")
		await t.step(4)
		t.check(Tide.aboard(), "and into it")
		t.check(await _row([64.4, 111.6]) and await _row([61.4, 113.2], 3), "you row across")
		await _land(ReedNight.sq([50, 112]))
		await call("_in_" + how)
	t.check(ReedNight.settled(), "nobody is left in there (%s) at %.0f s" % [_fates(), ReedNight.w.t])
	for i in 200:
		if not ReedNight.chased(): break
		await t.step(6)
	await _talk("wystan", [ReedWords.Q_HOME])
	await t.step(20)
	t.check(ReedNight.state() == "tell" and ReedNight._d().end == how, "it ended as «%s»" % ReedNight._d().end)
	await _home(how)


func _in_quiet() -> void:
	# through the reeds, from the south-east, walking
	await _go([55.4, 111.8])
	await _go([49.6, 110.2])
	await _go([46.2, 110.3])
	t.check(not ReedNight.seen(), "nobody has seen you")
	# (he swings his lantern from one to the other: each while he looks away from them)
	await _away(1)
	await _untie("marl")
	await _go([46.6, 110.4])
	await _go([47.4, 112.5])
	await _go([46.6, 114.5])
	await _away(-1)
	await _untie("gil")
	t.check(not ReedNight.seen(), "nor untying them")
	await _back()
	t.check(not ReedNight.seen(), "nor leaving")


func _away(side: int) -> void:
	var e: Enemy = Run.E.filter(func(x): return x.role == "keeper")[0]
	t.check(await _until(func(): return sin(Run.time * .55 + e.wits.seed) * side > .1 and cos(Run.time * .55 + e.wits.seed) * side > 0 and e.wits.mood == "calm" and not Run.E.any(func(o): return o.role == "rounds" and o.position.distance_to(Run.P.position) < 260), 3000), "he looks the other way")


func _back() -> void:
	await _go([48.8, 111.4])
	await _go([55.4, 111.8])
	var b: Vector2 = Tide.w.boats[0].p
	t.check(await _walk(b, func():
		_well()
		return Run.talk_to == "tide:boat:0", 40, true), "back to the boat (you %s, it %s %s, talk «%s», %s, tide %.2f)" % [Run.P.position / 48, b / 48, Tide.w.boats[0].p / 48, Run.talk_to, Run.mode, Tide.w.get("lv", -1.0)])
	await t.tap("interact")
	t.check(await _until(func(): return ReedNight.still("loose").all(func(k): return k.get("in", false)), 1200), "they get in")
	t.check(await _row([64.4, 111.6]) and await _row([64.6, 108.6], 3), "you row back")
	await _land(ReedNight.sq(ReedData.WYSTAN))
	await _walk(ReedNight.sq(ReedData.WYSTAN), func(): return Run.talk_to == "wystan", 30)
	await _until(func(): return ReedNight.settled(), 600)


func _in_fight() -> void:
	Bandits.alarm(ReedData.CAMP)
	shielded = true
	await _go([49.0, 112.6], 40, false)
	for n in 1500:
		_well()
		var foes: Array = Run.E.filter(func(e): return ReedNight.standing(e))
		if foes.is_empty(): break
		foes.sort_custom(func(a, b): return a.position.distance_squared_to(Run.P.position) < b.position.distance_squared_to(Run.P.position))
		var led: Array = foes.filter(func(e): return e.has_meta("takes"))
		var e: Enemy = led[0] if not led.is_empty() else foes[0]
		t.main.world.test_input = {"aim": e.position, "slots": [true, false, false, false], "move": Run.P.position.direction_to(e.position) if e.position.distance_to(Run.P.position) > 150 else Vector2.ZERO}
		if n % 40 == 0: Combat.deal(e, 60, Color.WHITE, false)
		await t.step(4)
	t.main.world.test_input = {}
	shielded = false
	t.check(not Run.E.any(func(e): return ReedNight.standing(e)), "all of them out of it")
	for id in ["marl", "gil"]: if ReedNight.by(id).st == "tied": await _untie(id)
	await _back()


func _in_fire() -> void:
	await _go([52.4, 111.2])
	Hearth.camp = {}
	ReedNight.lands(Reeds.at[Reeds.near(ReedNight.sq([52.0, 108.0]), 200)[0]], "fire")
	t.check(not Reeds.fire.is_empty(), "the reeds catch")
	await _go([48.6, 112.4], 40, false)
	await _untie("marl")
	await _back()


func _late() -> void:
	ReedNight.w.t = ReedData.TURNS - 6
	await _until(func():
		_well()
		return ReedNight.settled(), 8000)
	t.check(ReedNight._d().gil == "" and ReedNight.w.who.all(func(k): return k.st == "gone"), "the barge has them (%s)" % _fates())


func _home(how: String) -> void:
	var said := [ReedWords.Q_ON]
	if ReedNight._d().flash: said = [ReedWords.Q_TOWER, ReedWords.Q_ON]
	await _talk("sanna", said + [ReedWords.Q_OUT])
	await t.step(20)
	t.check(ReedNight.mode() == "eve", "the lanterns")
	Run.P.iframes = 0
	shielded = false
	await _until(func(): return ReedNight.w.ph == "water", 1200)
	var ids: Array = ReedNight.w.water.map(func(k): return k.id)
	for id in ids:
		var k: Dictionary = ReedNight.w.water.filter(func(x): return x.id == id)[0]
		if how == "lost" and id == ids[2]:
			k.left = 4.0
			break      # (one of them you can't get to)
		var via: Array = [ReedNight.sq([98.0, 78.6]), ReedNight.sq([96.9, 79.9])] if id == "tilde" else []
		for n in 1200:
			if Run.talk_to == "reeds:hand:" + id or k.st != "in": break
			var to: Vector2 = via[0] if via.size() else k.m.position
			if via.size() and Run.P.position.distance_to(to) < 16: via.pop_front()
			t.main.world.test_input = {"move": Run.P.position.direction_to(to)}
			await t.step(1)
		t.main.world.test_input = {}
		t.check(Run.talk_to == "reeds:hand:" + id, "a hand for %s, %.0f s left" % [id, k.left])
		await t.tap("interact")
		await t.step(4)
	t.check(await _until(func(): return ReedNight.w.ph == "after", 6000), "it is over: %s drowned" % str(ReedNight._d().drowned))
	await _answer([ReedWords.Q_HELD, ReedWords.Q_ON, ReedWords.Q_TAKE])
	await t.step(20)
	t.check(ReedNight.state() == "done" and Save.d.quests.reeds.state == "done", "and it is done")
	t.check(ReedNight._d().drowned.size() == (1 if how == "lost" else 0), "who drowned: %s" % str(ReedNight._d().drowned))

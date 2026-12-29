extends RefCounted
## What is to be taken alive (v0.178). hay, fold and trough play each one whole; the rest look at one thing.
## node tools/godot/test.mjs cage [places | board | hay | fire | fold | trough | dry | hurt | dead | swamp] [es]

const PARTS := ["places", "board", "hay", "fire", "fold", "trough", "dry", "hurt", "dead", "swamp"]
var t
var _n := 0


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _go(what: String) -> void:
	Adventurers.rehearse(t.main.world, what)
	await t.step(20)
	t.player().hp = t.player().max
	t.check(Cage.on() and Cage.busy(), "it is there (%s)" % what)


func _hit(el: String, hurt := 5.0) -> void: Combat.hit_enemy(Cage.w.e, hurt, el, Rules.mods_for(el, "orb"), {"form": "orb"})


func _move(way: Vector2) -> void:
	t.main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + (way if way != Vector2.ZERO else Vector2.RIGHT) * 100, "run": false, "dash": false}
	await t.step(1)
	t.main.world.test_input = {}
	if OS.get_environment("FILM") != "" and Engine.get_process_frames() % 2 == 0:
		_n += 1
		await t.shot("vivo/%s/f%04d.png" % [OS.get_environment("FILM"), _n])


## Walks you there, and says whether you got there.
func _walk(to: Vector2, most := 400, near := 8.0) -> bool:
	var P: Player = t.player()
	for i in most:
		if P.position.distance_to(to) < near: break
		P.hp = P.max
		await _move(P.position.direction_to(to))
	return P.position.distance_to(to) < near + 4


func _places() -> void:
	for id in CageData.JOBS:
		await _go(id)
		var c := Cage.cage()
		var bad := []
		for i in 12: if Run.zone.bad_step(c + Vector2.from_angle(TAU * i / 12) * 80, 13): bad.append(i)
		t.check(bad.size() <= 3, "%s: there is room round the cage %s" % [id, bad])
		t.check(not Run.zone.bad_step(Cage.w.e.position, 8), "and where it is")
		for k in Cage.w.buckets: t.check(not Run.zone.bad_step(k.p + Vector2(0, 34), 12), "and by a bucket")
		var P: Player = t.player()
		P.position = Adventurers._free(c.lerp(Cage.w.e.position, .5) + Vector2(0, 90), 13)
		await t.step(30)
		await t.shot("cage_%s.png" % id)


func _board() -> void:
	await _go("hay")
	Save.d.went = ["quarry", "cinder", "crag", "marsh", "hub", "rime"]
	var d := Adventurers._d()
	d.mine = {}
	var seen := {}
	for day in 12:
		d.day = -1
		Save.d.sky = float(Save.d.get("sky", 0.0)) + DaytimeData.DAY
		Adventurers.deal()
		for id in d.up: if Adventurers.job(id).kind == "alive": seen[id] = true
	t.check(seen.size() == 3, "the three come up on the board %s" % [seen.keys()])
	d.up = ["hole", "flasks", "corwen", "flour", "hay", "trough"]
	d.gone = ["fold"]
	d.day = Adventurers.today()
	await t.main.world.enter_zone("advhall", Adventurers.sq([11.5, 5]))
	await t.step(20)
	Run.front_now = "board"
	await t.step(70)
	await t.shot("cage_board.png")
	d.up[5] = "fold"
	d.gone = []


func _hay() -> void:
	await _go("hay")
	var e: Enemy = Cage.w.e
	var P: Player = t.player()
	P.position = e.position + Vector2(-60, 60)
	await t.step(30)
	t.check(Cage.w.woke and e.aggro, "it wakes")
	_hit("water")
	await t.step(4)
	t.check(Cage.cold(), "water makes it cold")
	t.check(await _walk(e.position + Vector2(-30, 10), 200, 14) or P.position.distance_to(e.position) < 50, "you get to it")
	await t.step(4)
	t.check(Run.talk_to == "grip", "and can pick it up (%s)" % Run.talk_to)
	await t.shot("cage_hay_cold.png")
	Grip.press()
	await t.step(20)
	t.check(Grip.carrying() and e.sunk, "you have it in your arms")
	await t.shot("cage_hay_arms.png")
	var from := Run.time
	await _walk(Cage.cage(), 800, 80)
	await t.step(5)
	print("   carried in %.1f s, %.1f left" % [Run.time - from, Cage.w.cool])
	t.check(Cage.w.done and Adventurers.mine("hay").state == "back" and Adventurers.pay_of("hay") == 50, "it is in, and Odile pays 50 (%d)" % Adventurers.pay_of("hay"))
	for i in 40: await _move(Vector2.ZERO)
	await t.shot("cage_hay_in.png")
	# too slow: it is hot again in your arms
	await _go("hay")
	var k: Dictionary = Cage.w.buckets[0]
	P.position = k.p + Vector2(0, 32)
	await t.step(4)
	Grip.press()
	await t.step(4)
	t.check(Grip.in_hand(k), "a bucket")
	P.position = Cage.w.e.position + Vector2(-50, 40)
	await t.step(8)
	Grip.press()
	await t.step(4)
	t.check(Cage.cold() and not Grip.busy() and Cage.w.buckets.size() == 1, "thrown over it, it is cold too")
	Grip.target = {"what": "carry", "rock": Cage.w.rock}
	Grip.press()
	P.hp = P.max
	Cage.w.cool = .3
	await t.step(24)
	t.check(not Grip.busy() and not Cage.w.e.sunk and P.hp < P.max, "hot again it burns you and gets away")


func _fire() -> void:
	await _go("hay")
	Combat.hit_enemy(Cage.w.hay, 5.0, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	await t.step(60)
	t.check(Cage.w.fire > .5, "fire lights the hay")
	t.player().position = Adventurers._free(Cage.sq(CageData.STACK) + Vector2(0, 150), 13)
	await t.step(100)
	await t.shot("cage_fire.png")
	Combat.hit_enemy(Cage.w.hay, 5.0, "water", Rules.mods_for("water", "orb"), {"form": "orb"})
	t.check(Cage.w.fire < 0 and not Cage.w.burnt, "and water puts it out")
	Cage.light()
	Cage.w.e.stun = 99.0
	await t.step(60 * 15)
	t.check(Cage.w.burnt and Cage.w.fire < 0, "left alone, there is no hay")
	await t.shot("cage_burnt.png")
	Cage._chill()
	Cage.w.e.position = Cage.cage() + Vector2(30, 0)
	await t.step(3)
	t.check(Adventurers.pay_of("hay") == 35, "35 (%d)" % Adventurers.pay_of("hay"))


func _fold() -> void:
	await _go("fold")
	var e: Enemy = Cage.w.e
	var P: Player = t.player()
	P.position = Adventurers._free(e.position + Vector2(150, -20), 13)
	var goes := 0
	var shots := 0
	for i in 60 * 45:
		P.hp = P.max
		if Cage.w.done: break
		if Cage.bare() and not Grip.busy():
			var way := e.position.direction_to(Cage.cage())
			var side := Vector2(signf(way.x), 0) if absf(way.x) > absf(way.y) else Vector2(0, signf(way.y))
			var to := e.position - side * (e.r + P.r + GripData.GAP)
			if P.position.distance_to(to) > 10: await _move(P.position.direction_to(to))
			else:
				Grip.press()
				goes += 1
				await t.step(1)
				if shots == 0: await t.shot("cage_fold_push.png")
				shots += 1
		elif Grip.pushing():
			var way: Vector2 = Cage.cage() - e.position
			var push: Vector2 = Grip.held.way
			await _move(push)
			if way.dot(push) <= 20 and Grip.pushing(): Grip.let_go()
		else: await t.step(1)
	print("   %d goes, %.1f s" % [goes, Cage.w.t])
	t.check(Cage.w.done and Adventurers.pay_of("fold") == 50, "pushed in while it had no fist")
	t.check(goes >= 2, "it takes more than one go (%d)" % goes)
	for i in 40: await _move(Vector2.ZERO)
	await t.shot("cage_fold_in.png")


func _lead(water: bool) -> float:
	await _go("trough")
	var e: Enemy = Cage.w.e
	var P: Player = t.player()
	P.position = Adventurers._free(e.position + Vector2(80, 60), 13)
	await t.step(10)
	var a := e.position
	var b := Cage.cage()
	var left := 1.0
	for i in 60 * 40:
		P.hp = P.max
		if e.hp > 0: left = e.hp / e.max
		if Cage.w.done or e.hp <= 0: break
		var k := clampf((e.position - a).dot(b - a) / (b - a).length_squared(), 0, 1)
		var next := a.lerp(b, minf(1.12, k + .2)) + (b - a).normalized().orthogonal() * 60 * k
		if water and i % 90 == 0 and not Cage.wet(e.position + e.position.direction_to(next) * 60): Cage._puddle(e.position + e.position.direction_to(next) * 75, CageData.WET, CageData.LASTS)
		var by := next - P.position
		await _move(by.normalized() if by.length() > 8 else Vector2.ZERO)
		if i == 200: await t.shot("cage_trough_%s.png" % ("wet" if water else "dry"))
	print("   %.1f s, %d%% of it left" % [Cage.w.t, 100 * left])
	return Cage.w.t


func _trough() -> void:
	await _lead(true)
	t.check(Cage.w.done and Adventurers.pay_of("trough") == 50, "wet all the way it gets there whole (%d)" % Adventurers.pay_of("trough"))
	for i in 40: await _move(Vector2.ZERO)
	await t.shot("cage_trough_in.png")
	await _go("trough")
	var n: int = Cage.w.wet.size()
	Cage.cast("water")
	Cage.cast("fire")
	t.check(Cage.w.wet.size() == n + 1, "water on the ground makes a puddle, and nothing else does")


func _dry() -> void:
	await _lead(false)
	t.check(Cage.w.done and Adventurers.pay_of("trough") == 35, "across the dry it gets there badly hurt (%d)" % Adventurers.pay_of("trough"))


func _hurt() -> void:
	await _go("fold")
	var e: Enemy = Cage.w.e
	var was := e.hp
	_hit("steel", 9999)
	_hit("steel", 9999)
	t.check(absf(was - e.hp - e.max * CageData.CAP) < 1, "no blow takes more than a fifth (%d of %d)" % [was - e.hp, e.max])
	await t.step(40)
	for i in 2:
		_hit("steel", 9999)
		await t.step(40)
	t.check(e.hp > 0 and e.hp < e.max * .5, "three leave it badly hurt")
	Cage.w.bare = 3.0
	e.position = Cage.cage() + Vector2(40, 0)
	await t.step(3)
	t.check(Adventurers.pay_of("fold") == 35, "35 for it (%d)" % Adventurers.pay_of("fold"))
	var d := Quests.talk("odile", func(): pass, func(): pass)
	t.check(d.has("options"), "and Odile has something to say")


func _dead() -> void:
	await _go("fold")
	for i in 6:
		if is_instance_valid(Cage.w.e) and Cage.w.e.hp > 0: _hit("steel", 9999)
		await t.step(40)
	t.check(Cage.w.done and Cage.w.has("empty") and Adventurers.mine("fold").state == "back" and Adventurers.pay_of("fold") == 0, "dead, it pays nothing")
	await t.step(20)


## With somebody hired beside you, they leave it to you.
func _swamp() -> void:
	await _go("trough")
	var high := Tide.phase
	Tide.phase = TideData.TIDE.low + TideData.TIDE.rise + 5
	var c := Cage.cage()
	t.check(Tide.depth(Run.zone, c) < .01 and Tide.depth(Run.zone, Cage.w.e.position) < .01, "the tide doesn't get there (%.2f)" % Tide.depth(Run.zone, c))
	Tide.phase = high
	t.check(Cage.left_alone(Cage.w.e), "and your company leaves it to you")

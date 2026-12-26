extends RefCounted
## The Cinder Road made again (v0.132): the ways of the plan, the lava and its bridge, the steps to the springs, what is shut, and
## how it looks. Run one part alone: node tools/godot/test.mjs ash <part>

const PARTS := ["look", "look2", "road", "camp", "springs", "lava", "shut", "doors", "jets", "warden"]
const SQ := 48.0
const ROAD := [[2, 60], [14, 62], [30, 58], [46, 60], [62, 66], [80, 60], [98, 64], [116, 70], [134, 72], [150, 66], [166, 68], [173, 71.2], [184, 75.6], [192, 78], [206, 80], [218, 76], [224.6, 74]]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	main.world.test_input = {}


func _go(x: float, y: float, extra := {}, quiet := true) -> void:
	main.world.test_input = {}
	await t.from_save("late", "cinder", Vector2(x, y) * SQ, {"troubles": {"dryfield": {"state": "done", "at": 0.0, "el": "water", "fit": "perfect", "look": ""}}}.merged(extra, true))
	await t.step(3)
	if quiet: for e in Run.E.duplicate(): if e.trouble == "": e.hp = 0
	await t.step(3)
	Run.banner.t = 0.0
	Run.P.hp = Run.P.max


func _put(x: float, y: float) -> void:
	Run.P.position = Vector2(x, y) * SQ
	main.world.camera.reset_smoothing()
	await t.step(4)


## Walks along the places of a way, one after another; how many it got to.
func _follow(name: String, way: Array) -> void:
	await _put(way[0][0], way[0][1])
	var got := 1
	for q in way.slice(1):
		var to := Vector2(q[0], q[1]) * SQ
		var n := 0
		while Run.P.position.distance_to(to) > 26 and n < 900 and Run.zone.id == "cinder":
			main.world.test_input = {"move": Run.P.position.direction_to(to), "slots": [false, false, false, false], "aim": to, "run": true, "dash": false}
			Run.P.hp = Run.P.max
			await t.step(6)
			n += 6
		if n >= 900: break
		got += 1
	main.world.test_input = {}
	t.check(got == way.size(), "%s: you walk all of it (%d of %d, stopped at %s)" % [name, got, way.size(), Run.P.position / SQ])


func _shots(list: Array) -> void:
	await _go(4, 60)
	for q in list:
		await _put(q[1], q[2])
		await t.step(40)
		await t.shot("ash-%s.png" % q[0])


func _look() -> void: await _shots([["farm", 33, 54], ["camped", 71, 59], ["wall", 47, 55], ["camp", 82, 26], ["springs", 104, 90], ["village", 136, 72]])
func _look2() -> void: await _shots([["bridge", 176, 69], ["goats", 182, 90], ["lake", 160, 92], ["door", 222, 72], ["gate", 222, 54], ["north", 189, 9], ["ravine", 150, 38], ["sea", 207, 103]])


func _road() -> void:
	await _go(2, 60)
	await _follow("the road", ROAD)


func _camp() -> void:
	await _go(80, 60)
	await _follow("to the camp", [[80, 60], [84, 48], [86, 38], [83.4, 28]])
	await _follow("the old road north", [[152, 66], [159, 58], [167, 47], [173, 34], [182, 24], [188.4, 9]])
	await _follow("to the drain and the sea", [[193, 78.4], [201, 88], [207, 94], [207, 105], [207, 94], [216, 94], [224, 91]])


func _springs() -> void:
	await _go(98, 64)
	await _follow("up to the springs", [[98, 64], [102, 71], [103.6, 75], [103.6, 80], [98.6, 79], [94.4, 81.2], [89.8, 86.4], [92.4, 88.6], [98.4, 88.6], [103, 90.4]])
	t.check(Heights.level(Run.zone, Run.P.position) == 2, "and you are two steps up (%s)" % Heights.level(Run.zone, Run.P.position))


func _lava() -> void:
	await _go(170, 60)
	Run.P.hp = Run.P.max
	Run.P.position = Vector2(177.4, 62) * SQ
	await t.step(50)
	t.check(Run.P.hp < Run.P.max, "the lava burns (%d of %d)" % [Run.P.hp, Run.P.max])
	Run.P.hp = Run.P.max
	Run.P.position = Vector2(178.1, 73.3) * SQ
	await t.step(240)      # (you go on burning for a while)
	Run.P.hp = Run.P.max
	await t.step(50)
	t.check(Run.P.hp == Run.P.max, "and the bridge doesn't")
	Run.P.position = Vector2(166, 99) * SQ
	await t.step(50)
	t.check(Run.P.hp < Run.P.max, "the lake does")


## What is shut: the diggers' road, the way on to the sea, the drain, the ravine and the goats' rock.
func _shut() -> void:
	await _go(189, 12)
	for q in [["north", 189.2, 9, 190, -2], ["sea", 207, 105, 207, 114], ["drain", 225, 91, 236, 95], ["ravine", 150.6, 40, 151, 28], ["gate", 226, 54, 232, 50]]:
		await _put(q[1], q[2])
		var to := Vector2(q[3], q[4]) * SQ
		for i in 40:
			main.world.test_input = {"move": Run.P.position.direction_to(to), "slots": [false, false, false, false], "aim": to, "run": true, "dash": i % 12 == 0}
			Run.P.hp = Run.P.max
			await t.step(6)
		main.world.test_input = {}
		t.check(Run.P.position.distance_to(to) > 3 * SQ and Run.zone.id == "cinder", "%s: shut (%s)" % [q[0], Run.P.position / SQ])


func _doors() -> void:
	await _go(224, 74)
	for q in [["forge1", Vector2(1, 0)], ["cinder", Vector2(0, 1)]]:
		for i in 60:
			if Run.zone.id == q[0]: break
			main.world.test_input = {"move": q[1], "slots": [false, false, false, false], "aim": Run.P.position + q[1] * 100, "run": true, "dash": false}
			await t.step(6)
		main.world.test_input = {}
		t.check(Run.zone.id == q[0], "through the door to %s" % q[0])
		await t.step(20)
	t.check(Run.P.position.distance_to(Vector2(225, 74) * SQ) < 60, "you come out before the Forge (%s)" % (Run.P.position / SQ))
	await _go(3, 60)
	for q in [["hub", Vector2(-1, 0)], ["cinder", Vector2(1, 0)]]:
		for i in 60:
			if Run.zone.id == q[0]: break
			main.world.test_input = {"move": q[1], "slots": [false, false, false, false], "aim": Run.P.position + q[1] * 100, "run": true, "dash": false}
			await t.step(6)
		main.world.test_input = {}
		t.check(Run.zone.id == q[0], "by the road to %s" % q[0])
		await t.step(20)
	t.check(Run.P.position.distance_to(Vector2(2, 60) * SQ) < 90, "and back in by the west (%s)" % (Run.P.position / SQ))


## The springs, each at its own time: the great one is caught blowing.
func _jets() -> void:
	await _go(104.4, 91.4)
	var v: Vale = Run.zone.get_node("Vale")
	for i in Vale.JETS.size():
		var seen := {}
		for k in 400: seen["blows" if Vale.jet(i, k * .1) in [0.0] or (Vale.jet(i, k * .1) >= 0 and Vale.jet(i, k * .1) <= 1) else "warns" if Vale.jet(i, k * .1) < 0 else "quiet"] = true
		t.check(seen.size() == 3, "jet %d blows, rests and warns" % i)
	v.t = Vale.JETS[0][0] - .8
	await t.step(1)
	await t.shot("ash-jet-warn.png")
	v.t = Vale.JETS[0][0] + 1.2
	await t.step(8)
	await t.shot("ash-jet.png")


## The guardian stands before the Forge's door, and no pack starts inside anything.
func _warden() -> void:
	await _go(210, 86, {"seals": []}, false)
	var w := Run.E.filter(func(e): return e.def.id == "warden")
	t.check(w.size() == 1 and w[0].position.distance_to(Vector2(213, 79) * SQ) < 200, "the Guardian is before the door")
	var stuck := Run.E.filter(func(e): return e.trouble == "" and Run.zone.blocks_magic(e.position, 4))
	t.check(stuck.is_empty(), "nobody starts inside a wall (%s)" % [stuck.map(func(e): return e.position / SQ)])
	t.check(Run.E.size() > 50, "%d creatures" % Run.E.size())

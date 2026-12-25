extends RefCounted
## The Saltmarsh made again (v0.122): the tide, the bells, being washed out, the boats, the hill with its cliff, and every place
## of the plan. Run one part alone: node tools/godot/test.mjs marsh <part>

const PARTS := ["look", "tide", "swept", "boat", "hill", "folk", "road", "reeds", "hilltop", "river"]
const SQ := 48.0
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


## (Corbin's cart is out of the mud already, or his call would cut in)
func _go(x: float, y: float, extra := {}, quiet := true) -> void:
	main.world.test_input = {}
	await t.from_save("late", "marsh", Vector2(x, y) * SQ, {"seals": [], "witch": {"end": "trust"} if quiet else {}, "troubles": {"cartmud": {"state": "done", "at": 0.0, "el": "earth", "fit": "perfect", "look": ""}}}.merged(extra, true))
	await t.step(3)
	if quiet: for e in Run.E.duplicate(): if e.trouble == "": e.hp = 0
	await t.step(3)
	Run.banner.t = 0.0
	Run.P.hp = Run.P.max


func _put(x: float, y: float) -> void:
	Run.P.position = Vector2(x, y) * SQ
	await t.step(4)


## Walking that way for so many frames: how far you got, in squares.
func _walk(dir: Vector2, n: int) -> float:
	var from: Vector2 = Run.P.position
	main.world.test_input = {"move": dir.normalized(), "slots": [false, false, false, false], "aim": from + dir * 100, "run": false, "dash": false}
	await t.step(n)
	main.world.test_input = {}
	return from.distance_to(Run.P.position) / SQ


func _look() -> void:
	await _go(98, 74)
	for high in [false, true]:
		Tide.set_high(high)
		for q in [["village", 98, 74], ["pans", 122, 28], ["church", 138, 110], ["ring", 170, 118], ["light", 197, 72], ["reeds", 44, 104], ["monks", 100, 145], ["cliff", 100, 163], ["bar", 150, 160], ["wood", 146, 82]]:
			await _put(q[1], q[2])
			Tide.w.sink = -99.0
			await t.step(6)
			await t.shot("marsh-%s-%s.png" % [q[0], "high" if high else "low"])


func _tide() -> void:
	await _go(130, 112)
	var z: Zone = Run.zone
	t.check(Tide.on(z) and Tide.level() == TideData.LEVEL.low, "you come in with the tide out")
	t.check(not Tide.wades(z, Run.P.position) and Tide.ground(Run.P.position) < TideData.LEVEL.high, "the flats are mud, and dry")
	t.check(Tide.deep(z, Vector2(90, 76.4) * SQ), "the channel is deep all the same")
	Run.P.position = Tide.bell(1) + Vector2(0, 40)
	await t.step(3)
	t.check(Run.talk_to == "tide:bell:1", "by the bell of the causeway's end you can ring it (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(60)
	var a := Tide.level()
	await t.step(60 * 18)
	t.check(a < Tide.level() and Tide.level() == TideData.LEVEL.high, "rung, the sea comes in")
	t.check(Tide.deep(z, Vector2(130, 112) * SQ), "over the flats")
	t.check(Tide.depth(z, Vector2(128, 86) * SQ) == 0, "not over the planks")
	Tide.set_high(false)
	Save.d.seals.append("tides")
	Tide.set_high(true)
	t.check(Tide.level() == TideData.AFTER.high, "and once the Archive is quiet it never comes so high again")
	Save.d.seals.erase("tides")


func _swept() -> void:
	await _go(118, 87.6)
	await t.step(5)
	var dry: Vector2 = Run.P.position
	await _put(130, 112)
	var hp: float = Run.P.hp
	Tide._ring(1)
	var n := 0
	while n < 1300 and Run.P.position.distance_to(dry) > 10:
		await t.step(5)
		n += 5
	t.check(Run.P.position.distance_to(dry) < 10 and Run.P.hp < hp, "caught on the mud, the water leaves you where you were last dry (%d frames)" % n)
	# walking, you stop at deep water
	await _put(98.5, 70)
	Tide.set_high(true)
	await _put(117, 86)
	await _walk(Vector2(0, 1), 120)
	t.check(not Tide.deep(Run.zone, Run.P.position), "on foot you stop at the edge of the deep")


func _boat() -> void:
	await _go(114.3, 74)
	t.check(Tide.w.boats.all(func(b): return Tide.floats(b.p, TideData.LEVEL.low)), "three boats, all afloat with the tide out")
	print("      ", Tide.w.boats.map(func(b): return (b.p / SQ).snapped(Vector2(.1, .1))))
	t.check(Run.talk_to.begins_with("tide:boat"), "from the quay you can take one (%s)" % Run.talk_to)
	await t.shot("marsh-quay.png")
	await t.tap("interact")
	t.check(Tide.aboard(), "you are aboard")
	await _walk(Vector2(1, 0), 60)
	await t.shot("marsh-rowing.png")
	# down the channel to the sea and round to the hermitage
	# (with the tide out, the tongue of mud to the lighthouse is in the way: v0.127)
	Tide.set_high(true)
	await t.step(30)
	for q in [[122, 70.4], [136, 74], [152, 85], [168, 87], [188, 96], [203, 104], [206, 140], [186, 152], [172, 162], [150, 174], [122, 176], [114.5, 166], [117, 156], [111, 147]]:
		if q[0] == 188: Tide.set_high(false)
		var to := Vector2(q[0], q[1]) * SQ
		var n := 0
		while Run.P.position.distance_to(to) > 60 and n < 900:
			await _walk(to - Run.P.position, 10)
			n += 10
		if n >= 900:
			t.check(false, "the boat got stuck on the way to %s, at %s" % [q, Run.P.position / SQ])
			await t.shot("marsh-stuck.png")
			break
	t.check(Run.P.position.distance_to(Vector2(111, 147) * SQ) < 90, "and rows to the hermitage")
	await t.shot("marsh-landing.png")
	await t.step(5)
	t.check(Run.talk_to == "tide:out", "there you can step out (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(not Tide.aboard() and not Tide.deep(Run.zone, Run.P.position), "on your own feet")
	var at: Vector2 = Tide.w.boats[0].p if Tide.w.boats[0].p.distance_to(Run.P.position) < 200 else Tide.w.boats[1].p
	# the tide comes in and goes out: the boat is never left on the mud
	Tide.set_high(true)
	await t.step(30)
	Tide.set_high(false)
	await t.step(240)
	var mine: Array = Tide.w.boats.filter(func(b): return b.p.distance_to(at) < 900)
	t.check(not mine.is_empty() and Tide.floats(mine[0].p, Tide.level()), "whatever the tide does, it waits for you afloat")
	# and it is there when the game is loaded again
	var was: Vector2 = Tide.w.boats[0].p
	Tide._keep()
	Tide.waking = true
	main.world.enter_zone("marsh", Run.P.position)
	t.check(Tide.w.boats[0].p.distance_to(was) < 2, "and where you left it when you come back to the game")


func _hill() -> void:
	await _go(47, 150)
	var z: Zone = Run.zone
	var hp: float = Run.P.hp
	t.check(Heights.level(z, Vector2(40, 160) * SQ) == 1 and Heights.level(z, Vector2(70, 170) * SQ) == 2 and Heights.level(z, Vector2(90, 176) * SQ) == 3, "three levels")
	await _put(26, 175)
	t.check(Heights.level(z, Run.P.position) == 0, "below, in the reeds")
	var far := await _walk(Vector2(1, 0), 60 * 16)
	print("      walked ", far, " to ", Run.P.position / SQ, " level ", Heights.level(z, Run.P.position))
	t.check(Heights.level(z, Run.P.position) >= 2 and Run.P.hp >= hp, "up its gentle side you walk without noticing")
	await _walk(Vector2(-1, 0), 60 * 8)
	t.check(Run.P.hp >= hp, "and down again, with no fall")
	await _put(76, 160)
	await t.shot("marsh-lip.png")
	var lip := Run.P.position
	await _walk(Vector2(.5, -1), 200)
	t.check(Heights.level(z, Run.P.position) >= 1, "over the cliff there is nowhere to land: it stops you (%s)" % [Run.P.position / SQ])
	await _put(108, 183.8)
	await _walk(Vector2(1, 0), 90)
	t.check(Heights.level(z, Run.P.position) == 0 and Run.P.position.x > 110.5 * SQ, "by the steps you go down to the ledge (%s)" % [Run.P.position / SQ])
	await _walk(Vector2(-1, 0), 150)
	t.check(Heights.level(z, Run.P.position) == 3, "and up")


func _folk() -> void:
	await _go(98, 74, {}, false)
	var z: Zone = Run.zone
	var bad := []
	for e: Enemy in Run.E:
		if e.trouble != "" or e.camp != "": continue
		if z.bad_step(e.position, e.r - 1, -1, Tide.swims(e)): bad.append([e.def.id, (e.position / SQ).snapped(Vector2(.1, .1))])
	t.check(bad.is_empty(), "every creature stands somewhere (%s)" % [bad])
	for n in z.def.npcs: t.check(not z.bad_step(Vector2(n.x, n.y), 12), "%s too" % n.name)
	for ex in WorldData.ZONES.marsh.exits: t.check(true, ex.to)
	for id in WorldData.ZONES:
		for ex in WorldData.ZONES[id].exits:
			if ex.to == "marsh": t.check(not z.bad_step(Vector2(ex.tx, ex.ty), 12), "from %s you arrive on open ground" % id)
	# creatures that swim follow you into the water; at high tide too
	Tide.set_high(true)
	await _put(128, 86)
	var e := Enemy.make("tide", Vector2(130, 95) * SQ, 3, "normal")
	main.world.add_creature(e)
	e.aggro = true
	var d: float = e.position.distance_to(Run.P.position)
	await t.step(80)
	t.check(e.position.distance_to(Run.P.position) < d - 30, "a tide caller comes at you over the water")
	Run.P.hp = Run.P.max
	await _put(39, 118)
	await t.step(20)
	await t.shot("marsh-camp.png")
	await _put(61, 41)
	await t.step(20)
	await t.shot("marsh-cart.png")


func _road() -> void:
	await _go(46, 3)
	await _follow("to the village and the causeway's end", [[46, 14], [52, 28], [66, 40], [80, 52], [92, 66], [98, 76], [106, 84], [116, 88], [128, 86], [140, 90], [146, 100], [150, 112]])
	await _follow("to the Archive, at low tide", [[152, 115], [162, 117.4], [170, 118.6], [177, 119], [179.4, 119]])
	t.check(Run.zone.id == "archive1", "the window lets you in (%s)" % Run.zone.id)


func _reeds() -> void:
	await _go(66, 40)
	await _follow("to the saltpans", [[84, 34], [100, 30], [111, 29]])
	await _put(98, 77)
	await _follow("to the reeds", [[92, 83], [90.7, 80.5], [84.7, 84.6], [76, 90], [62, 96], [50, 104], [43, 108]])


func _hilltop() -> void:
	await _go(41, 117)
	await _follow("to the witch's house", [[48, 120], [51, 125], [51, 131], [49, 144], [47, 154], [54, 164], [66, 162], [72, 172], [84, 178], [90, 175.8]])
	await _follow("to the steps", [[84, 178], [94, 184], [103, 183.8], [112, 183.8]])


## On foot, along a way of the plan, as anybody would.
func _follow(name: String, way: Array) -> void:
	for q in way:
		var to := Vector2(q[0], q[1]) * SQ
		var n := 0
		while Run.zone.id == "marsh" and Run.P.position.distance_to(to) > 14 and n < 700:
			await _walk(to - Run.P.position, 4)
			Run.P.hp = Run.P.max
			n += 4
		if n >= 700:
			t.check(false, "%s: stuck at %s, on the way to %s" % [name, Run.P.position / SQ, q])
			await t.shot("marsh-way-%s.png" % str(q[0]))
			return
	t.check(true, name)


func _river() -> void:
	await _go(30, 76)
	var c := Crossing.live
	for high in [false, true]:
		Tide.set_high(high)
		var q: Vector2 = c.nearest(Vector2(30, 76) * SQ)
		var a: Array = c.at_length(c.along(q))
		var n: Vector2 = a[1].orthogonal()
		for side in [-1, 1]: t.check(not Tide.wades(Run.zone, q + n * side * (c.reach() + 14)), "its bank is dry, %s tide" % ("high" if high else "low"))
		t.check(Tide.deep(Run.zone, q), "and its middle deep")

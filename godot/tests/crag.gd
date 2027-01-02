extends RefCounted
## The Galecrag (v0.142): from the road at its foot to the nest, on foot; its bridges, its chasm, its drop and its ways out.

var t
const T := 48.0
const PARTS := ["ground", "foot", "pines", "scree", "village", "round", "snow", "chasm", "gap", "drop", "lee", "trades", "exits", "back", "panel", "look", "looks"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(at: Vector2, calm := true) -> void:
	await t.from_save("mid", "crag", at * T, {"kite": {"state": "done"}, "troubles": {"fogroad": {"state": "done", "at": 0, "el": "wind", "fit": "good"}}})
	for e in Run.E: e.queue_free()
	Run.E.clear()
	await t.step(5)
	if calm: Peaks.w.t = -100000.0
	Run.P.hp = Run.P.max


## Walks from point to point; false if it gets stuck on the way.
func _walk(pts: Array) -> bool:
	for q in pts:
		var to: Vector2 = Vector2(q[0], q[1]) * T
		var most := int(Run.P.position.distance_to(to) / 1.6) + 90
		for i in most:
			var d: Vector2 = to - Run.P.position
			if d.length() < 14: break
			t.main.world.test_input = {"slots": [false, false, false, false], "move": d.normalized(), "run": true}
			await t.step(1)
		t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}
		if Run.P.position.distance_to(to) > 30:
			print("   stuck at ", Run.P.position / T, " going to ", q)
			return false
	await t.step(1)
	return true


func _lv() -> float: return Heights.level(Run.zone, Run.P.position)


func _ground() -> void:
	await _in(Vector2(136, 195.6))
	var z: Zone = Run.zone
	t.check(z.def.name == "Galecrag" and tr("Galecrag") != "", "it is the Galecrag: %s" % tr("Galecrag"))
	for q in [[136, 195, 0], [121, 100, 0], [50, 172, 1], [56, 150, 2], [60, 134, 2], [60, 116, 3], [70, 103, 4], [64, 91, 5], [58, 74, 6], [19, 58.4, 6], [59, 41, 7], [40, 30, 8], [66, 17, 9]]:
		t.check(Heights.level(z, Vector2(q[0], q[1]) * T) == q[2], "height %d at %s,%s" % [q[2], q[0], q[1]])
	t.check(Heights.in_void(z, Vector2(45, 66) * T) and Heights.in_void(z, Vector2(4, 60) * T), "nothing between the crags, nor to the west")
	var bad := []
	for s in z.def.spawns: if Heights.in_void(z, Vector2(s.x, s.y)) or z.blocks_magic(Vector2(s.x, s.y), 10): bad.append(s)
	t.check(bad.is_empty(), "every pack has ground under it %s" % [bad])


func _foot() -> void:
	await _in(Vector2(136, 195.6))
	t.check(await _walk([[128, 194], [123.5, 189.8], [114, 189.8], [112, 192], [96, 193], [86, 187], [79.6, 182], [78, 178.4], [78, 169.4]]), "along the road and up to the first height")
	t.check(_lv() == 1, "the first height (%s)" % _lv())
	t.check(await _walk([[66, 169], [53, 167], [48.4, 162.4], [48.2, 153.8]]) and _lv() == 2, "up to the pines")


func _pines() -> void:
	await _in(Vector2(48.2, 155))
	t.check(await _walk([[53, 151], [57.5, 147.8], [57.5, 139], [54, 134], [48, 130], [46.5, 128.4], [46.5, 119.8]]), "over the old hanging bridge and up into the cloud")
	t.check(_lv() == 3 and Peaks.in_cloud(Run.P.position), "in the cloud")


func _scree() -> void:
	await _in(Vector2(46.5, 120.4))
	t.check(await _walk([[56, 118.4], [70, 116.4], [80, 112], [81, 109.6], [81, 102.4], [76, 101], [68, 100], [66, 98.4], [66, 91.4]]), "through the cloud and out of it")
	t.check(_lv() == 5, "over it (%s)" % _lv())


func _village() -> void:
	await _in(Vector2(66, 91.4))
	t.check(await _walk([[62.6, 89.4], [60.7, 88.2], [60, 78], [58.6, 74.4], [64, 72.6], [69.6, 73], [78.4, 70.9], [80.8, 67.6], [74.6, 60.6], [66.4, 57.4], [65.6, 55.2], [62.6, 46.6], [59, 43]]), "bridge after bridge through La Calma, and up to the snow")
	t.check(_lv() == 7, "the snow (%s)" % _lv())


func _round() -> void:
	await _in(Vector2(58.6, 74.4))
	t.check(await _walk([[52, 74.4], [45.8, 73.7], [37.6, 72.5], [28.4, 70.4], [27.6, 68.2], [23.2, 61], [17, 58.6]]), "to the farthest crag")
	var c = Zone.new()
	c.free()
	t.check(Vector2(725, 2765).distance_to(Run.P.position) < 170, "where the hawks keep what shines")
	t.check(await _walk([[23.4, 61.4], [27.8, 68.6], [32, 71], [35.6, 68.4], [41.6, 61.8], [46, 61.4], [53.6, 59], [64, 58.4]]), "and round by the north")


func _snow() -> void:
	await _in(Vector2(59, 43))
	t.check(await _walk([[52, 39.4], [51, 36], [51, 28.8], [42, 28], [34.4, 28], [31.4, 26]]) and _lv() == 8, "to the Spire's door")
	t.check(await _walk([[42, 28], [51, 28.6], [58, 31], [60, 29.6], [60, 22.6]]) and _lv() == 9, "and to the nest")


func _chasm() -> void:
	await _in(Vector2(70, 149.6))
	await _push(Vector2.UP, 160)
	t.check(Run.P.position.y / T > 146.5 and Run.P.drop.is_empty(), "the chasm stops you (%.1f)" % (Run.P.position.y / T))
	t.check(Crossing.all.size() == 1 and Crossing.here(), "and can be crossed by conjuring")
	await t.shot("crag-chasm.png")


func _push(dir: Vector2, n: int) -> void:
	t.main.world.test_input = {"slots": [false, false, false, false], "move": dir}
	await t.step(n)
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}


## The crack by Odo's road: you can't walk into it.
func _gap() -> void:
	await _in(Vector2(116, 196))
	await _push(Vector2.DOWN, 200)
	t.check(Run.P.position.y / T < 200.6, "nor into the crack by the road (%.1f)" % (Run.P.position.y / T))


func _drop() -> void:
	await _in(Vector2(50, 76.6))
	Run.P.hp = Run.P.max
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2(-.5, 1).normalized()}
	for i in 200:
		await t.step(1)
		if not Run.P.drop.is_empty(): break
	t.check(not Run.P.drop.is_empty(), "off the edge of La Calma")
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}
	for i in 300:
		await t.step(1)
		if Run.P.drop.is_empty(): break
	t.check(_lv() == 4 and Run.P.hp > 0 and Run.P.hp < Run.P.max * .5, "through the cloud and onto the ledges, badly hurt (%s, %d of %d)" % [_lv(), Run.P.hp, Run.P.max])


func _lee() -> void:
	await _in(Vector2(58.6, 74.4), false)
	var most := func(p: Vector2) -> float:
		var m := 0.0
		for i in 600:
			Peaks.w.t = 100.0 + i * .05
			m = maxf(m, Peaks.force(p * T))
		return m
	var calm: float = most.call(Vector2(58, 74))
	var high: float = most.call(Vector2(59, 42))
	var low: float = most.call(Vector2(130, 194))
	print("   gusts: La Calma %d, the snow %d, the road %d" % [calm, high, low])
	t.check(calm < high * .35 and low < high * .35, "the wind hardly gets to La Calma, nor to the foot")


func _trades() -> void:
	await t.from_save("fog")
	t.check(Run.zone.id == "crag" and _lv() == 0, "Odo is at the foot, by the road")
	t.check(Run.P.position.distance_to(Vector2(5568, 9240)) < 420, "beside his caravan")
	await t.shot("crag-fog.png")


func _exits() -> void:
	for q in [["hub", Vector2(137, 195.5), Vector2.RIGHT], ["rime", Vector2(23.2, 220), Vector2.DOWN], ["rise", Vector2(119.4, 3), Vector2.UP], ["spire1", Vector2(31, 26), Vector2.UP]]:
		await _in(q[1])
		Nest._d().chain = "nailed"      # (the Spire is shut until the chain is settled: tests/nest.gd)
		t.main.world.test_input = {"slots": [false, false, false, false], "move": q[2], "run": true}
		var to := ""
		for i in 420:
			await t.step(1)
			if Run.zone.id != "crag":
				to = Run.zone.id
				break
		t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}
		t.check(to == q[0], "the way to %s (%s, %s)" % [q[0], to, Run.P.position / T])


## Coming in from each neighbour you stand on ground, and don't go straight back.
func _back() -> void:
	for z in ["hub", "rime", "rise", "spire1"]:
		for ex in WorldData.ZONES[z].exits:
			if ex.to != "crag": continue
			await _in(Vector2(ex.tx, ex.ty) / T)
			await t.step(40)
			t.check(Run.zone.id == "crag" and Run.P.position.distance_to(Vector2(ex.tx, ex.ty)) < 12 and Run.P.drop.is_empty(), "from %s you come out at %s, height %s" % [z, Run.P.position / T, _lv()])


func _panel() -> void:
	await t.from_save("mid", "hub")
	for q in [Vector2(136, 195.6), Vector2(121, 100), Vector2(56, 149), Vector2(70, 114.6), Vector2(64, 91), Vector2(59, 74), Vector2(59, 41), Vector2(31.4, 28), Vector2(60, 24)]:
		t.main.world.enter_zone("crag", q * T)
		await t.step(30)
		t.check(Run.zone.id == "crag" and Run.P.drop.is_empty() and Run.P.position.distance_to(q * T) < 60, "the F1 panel's start at %s" % q)


func _shots(list: Array) -> void:
	for q in list:
		await _in(q[1])
		await t.step(40)
		await t.shot("crag-%s.png" % q[0])


func _look() -> void: await _shots([["road", Vector2(120, 193)], ["camp", Vector2(100, 188.5)], ["pines", Vector2(50, 166)], ["bridge", Vector2(57.5, 144)], ["cloud", Vector2(70, 114.6)], ["ledge", Vector2(62, 90.4)]])
func _looks() -> void: await _shots([["calma", Vector2(59, 74.4)], ["west", Vector2(32, 70.6)], ["snow", Vector2(59, 42)], ["spire", Vector2(31.4, 27.4)], ["nest", Vector2(60, 24)], ["paved", Vector2(121, 60)]])

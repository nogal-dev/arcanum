extends RefCounted
## The capital's first quarter (v0.95): in by the Sunward Rise, up the stairs to the market, the house you pass through,
## doors that look every way, the hidden court, and the borders that are still closed.

var t
const T := 48.0
const PARTS := ["visit", "walls", "porches", "speed"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _visit() -> void:
	var t0 := Time.get_ticks_msec()
	await t.from_save("rocks", "rise", Vector2(3200, 1152), {})
	await t.step(5)
	await _walk(Vector2(3280, 1152), Vector2(300, 0), 40)
	t.check(Run.zone.def.id == "capgate", "the road past the tower leads to the capital (%s)" % Run.zone.def.id)
	print("   ", "entered after %d ms" % (Time.get_ticks_msec() - t0))
	await t.step(60)
	await t.shot("capital-road.png")
	var P: Player = t.player()
	t.check(Run.zone.def.get("safe", false) and Run.E.is_empty(), "safe, and no creatures")
	# up the grand stair, walking
	t.check(await _go([[23, 67], [31, 70], [40, 74.2]]), "in by the gate to the foot of the stairs")
	await t.shot("capital-stairs.png")
	t.check(Heights.level(Run.zone, P.position) == 0, "the gate is on the lowest terrace")
	t.check(await _go([[45, 74.2], [52, 73.7], [60.2, 73.1]]), "up the grand stair to the market")
	t.check(Heights.level(Run.zone, P.position) == 1, "one terrace up")
	await t.step(20)
	await t.shot("capital-market.png")
	t.check(await _go(Run.zone.map.walks.filter(func(q): return q[0] == Run.zone.map.walks[6][-1])[0].map(func(q): return [q[0] / T, q[1] / T])), "and on up to the crown's gate")
	t.check(Heights.level(Run.zone, P.position) == 2, "two terraces up")
	# every open house: stand on its step, open, go in, its roof gone
	# (those upstairs: tests/homes.gd)
	for d in Settle.doors.filter(func(q): return q.storey == 0): await _door(d)
	# the court behind the bell tower
	t.check(not Run.zone.bad_step(Vector2(75, 38.3) * T, 14), "the hidden court is open ground")
	await _walk(Vector2(66, 36.6) * T, Vector2(200, 60), 60)
	t.check(not Lamps.in_yard(P.position), "and fenced off from the street (%s)" % (P.position / T))
	await _walk(Vector2(78, 27.5) * T, Vector2(-60, 200), 70)
	t.check(not Lamps.in_yard(P.position), "and from the avenue (%s)" % (P.position / T))
	# the borders
	await _walk(Vector2(68.5, 28) * T, Vector2(0, -190), 120)
	t.check(P.position.y > 18 * T, "the north avenue is closed at its far side (%.1f)" % (P.position.y / T))
	await t.shot("capital-avenue.png")
	for n in Run.zone.def.npcs: t.check(not _stuck(Vector2(n.x, n.y)), "%s has room to stand" % n.id)
	await _sights()
	t.check(Run.zone.has_node("Townsfolk") and Run.zone.get_node("Townsfolk")._all.size() > 20, "people come and go")


## Houses at every angle: whichever way you push from inside, their walls hold and stop magic; and what is indoors turns with them.
func _walls() -> void:
	for q in [["capgate", "baker"], ["capgate", "home1"], ["capgate", "books"], ["workshops", "weaver"], ["workshops", "potter"]]:
		await t.from_save("rocks", q[0], Vector2(3438, 5250) if q[0] == "capgate" else Vector2(2150, 1950), {"lamps": {"state": "done"}})
		await t.step(4)
		var h: Dictionary = Run.zone.map.houses.filter(func(e): return e.id == q[1])[0]
		var size := Vector2(h.w, h.h) / T
		var there := func(p: Vector2) -> Vector2: return Settle.spot(q[0], q[1], p.x, p.y)
		var mid := Vector2.ZERO
		for k in 200:                                         # (the clearest place to start from: they are furnished)
			var c := Vector2(.6 + (size.x - 1.2) * fmod(k * .618, 1.0), .6 + (size.y - 1.2) * (k / 200.0))
			if not Run.zone.bad_step(there.call(c), 22) and (mid == Vector2.ZERO or c.distance_to(size / 2) < mid.distance_to(size / 2)): mid = c
		t.check(mid != Vector2.ZERO, "%s has room to stand in" % q[1])
		var bad := []
		for k in 12:
			Run.P.position = there.call(mid)
			await t.step(1)
			for n in 55:
				t.main.world.test_input = {"move": Vector2.from_angle(TAU * k / 12.0), "run": true}
				await t.step(1)
			if not Settle.in_house(q[0], Run.P.position): bad.append(k * 30)
		t.main.world.test_input = {}
		t.check(bad.is_empty(), "%s, turned %d degrees: its walls hold whichever way you push%s" % [q[1], roundi(h.turn), "" if bad.is_empty() else " (not towards %s)" % str(bad)])
		var open := []
		for side in [[Vector2(0, 0), Vector2(size.x, 0)], [Vector2(size.x, 0), size], [Vector2(0, size.y), size], [Vector2.ZERO, Vector2(0, size.y)]]:
			for k in 9:
				var p: Vector2 = side[0].lerp(side[1], (k + 1) / 10.0)
				if not Run.zone.blocks_magic(there.call(p), 6): open.append(p)
		t.check(open.is_empty(), "and stop magic all the way round %s" % str(open))


## A porch belongs to its house: you walk onto it, and its little roof goes with the big one.
func _porches() -> void:
	for z in ["capgate", "workshops"]:
		await t.from_save("rocks", z, Vector2(3438, 5250) if z == "capgate" else Vector2(2150, 1950), {"lamps": {"state": "done"}})
		await t.step(4)
		var n := 0
		for h in Run.zone.map.houses:
			var own := Rect2(h.x, h.y, h.w, h.h).grow(2)
			for q in h.wings:
				var r := Rect2(q[0], q[1], q[2], q[3])
				if h.id == "gate" or own.encloses(r): continue
				n += 1
				var at: Vector2 = Settle.way(h) * r.get_center()
				t.check(not _stuck(at), "%s: you can stand on its porch" % h.id)
				t.teleport(at)
				await t.step(40)
				var roof: Array = Run.zone.find_child("Roofs", true, false).rects.filter(func(it): return it.size() > 2 and it[2].get("id", "") == h.id)
				t.check(roof.size() == 1 and roof[0][0].modulate.a < .05, "%s: and its roof goes" % h.id)
				await t.shot("capital-porch-%s-%s.png" % [z, h.id])
		t.check(n > 1, "%s has porches you can walk on (%d)" % [z, n])
		# the court its neighbours share, in from the street
		var way: Array = {"capgate": [[33.4, 64.6], [37.0, 64.5], [41.5, 64.6], [43.6, 62.9]], "workshops": [[61.29, 29.36], [59.75, 30.46], [58.36, 31.44]]}[z]
		t.teleport(Vector2(way[0][0], way[0][1]) * T)
		t.check(await _go(way.slice(1)), "you can walk into the neighbours' court")
		await t.step(40)
		await t.shot("capital-neighbours-%s.png" % z)


func _stuck(p: Vector2) -> bool: return Run.zone.bad_step(p, 10)


func _walk(from: Vector2, v: Vector2, frames: int) -> void:
	var P: Player = t.player()
	P.position = from
	t.main.world.test_input = {"move": v.normalized()}
	await t.step(frames)
	t.main.world.test_input = {}


## Walk along points (in squares) with the real controls' speed; false if something stops you.
func _go(pts: Array) -> bool:
	var P: Player = t.player()
	for q in pts:
		var to := Vector2(q[0], q[1]) * T
		var left := 900
		while P.position.distance_to(to) > 12 and left > 0:
			t.main.world.test_input = {"move": (to - P.position).normalized()}
			left -= 1
			await t.step(1)
		if left == 0:
			t.main.world.test_input = {}
			print("   ", "stopped at %.1f, %.1f on the way to %s" % [P.position.x / T, P.position.y / T, q])
			return false
	t.main.world.test_input = {}
	return true


func _door(d) -> void:
	var out: Vector2 = Vector2(0, 1).rotated(d.rotation)
	await _walk(d.step(), Vector2.ZERO, 2)
	var i: int = Settle.doors.find(d)
	t.check(Run.talk_to == "door:%d" % i, "%s: beside its door (%s)" % [d.home, Run.talk_to])
	await t.tap("interact")
	t.check(d.open, "%s: it opens" % d.home)
	await _walk(d.step(), -out, 30)
	var P: Player = t.player()
	t.check((P.position - d.middle()).dot(out) < -20, "%s: and you walk in" % d.home)


## What it looks like: an inn with you in it, the way through the house on the cliff, the court, the gate.
func _sights() -> void:
	t.teleport(Vector2(41.49, 53.17) * T)
	await t.step(40)
	await t.shot("capital-inn.png")
	# in at the bottom of the hill, out at the top
	for d in Settle.doors: if d.home == "cross" and not d.open: d.turn(true)
	var way := [[-1, 1.5], [.8, 1.5], [.55, 4.6], [.6, 5.5], [5.6, 5.5], [6.2, 1.5], [8.6, 1.5]].map(func(q): return Settle.spot("capgate", "cross", q[0], q[1]) / T)
	t.teleport(way[0] * T)
	t.check(await _go(way.slice(1)), "through the house on the cliff, up its stairs")
	t.check(Heights.level(Run.zone, t.player().position) == 1, "and out on the terrace above")
	t.teleport(Vector2(50.25, 42.81) * T)
	await t.step(40)
	await t.shot("capital-cross.png")
	t.teleport(Vector2(75, 38.3) * T)
	await t.step(40)
	await t.shot("capital-court.png")
	t.teleport(Vector2(38, 85) * T)
	await t.step(40)
	await t.shot("capital-yard.png")
	t.teleport(Vector2(18.5, 67) * T)
	await t.step(40)
	await t.shot("capital-gate.png")


## How long the zone takes to load, and to draw at its busiest.
func _speed() -> void:
	await t.from_save("rocks", "rise", Vector2(3200, 1152), {})
	await t.step(5)
	for z in ["capgate", "rise", "capgate"]:
		var t0 := Time.get_ticks_usec()
		t.main.world.enter_zone(z, Vector2(3300, 3400) if z == "capgate" else Vector2(1776, 2300))
		print("    %s: %d ms" % [z, (Time.get_ticks_usec() - t0) / 1000])
		await t.step(60)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var n := 0
	var a := Time.get_ticks_usec()
	while Time.get_ticks_usec() - a < 3000000:
		await t.get_tree().process_frame
		n += 1
	print("    %.0f frames a second; video memory %d MB" % [n / 3.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576])
	t.check(n / 3.0 > 100, "it runs fast enough")

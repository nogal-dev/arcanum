extends RefCounted
## The capital's first quarter (v0.95): in by the Sunward Rise, up the stairs to the market, the house you pass through,
## doors that look every way, the hidden court, and the borders that are still closed.

var t
const T := 48.0
const PARTS := ["visit", "speed"]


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
	t.check(await _go([[23, 67.5], [31, 68.5], [32.5, 74]]), "in by the gate to the foot of the stairs")
	await t.shot("capital-stairs.png")
	t.check(Heights.level(Run.zone, P.position) == 0, "the gate is on the lowest terrace")
	t.check(await _go([[58, 74], [66, 74], [70, 70]]), "up the grand stair to the market")
	t.check(Heights.level(Run.zone, P.position) == 1, "one terrace up")
	await t.step(20)
	await t.shot("capital-market.png")
	t.check(await _go([[80, 69], [81.5, 65], [93, 65], [96, 65]]), "and on up to the crown's gate")
	t.check(Heights.level(Run.zone, P.position) == 2, "two terraces up")
	# every open house: stand on its step, open, go in, its roof gone
	for d in Settle.doors: await _door(d)
	# the court behind the bell tower
	t.check(not Run.zone.bad_step(Vector2(73.5, 37) * T, 14), "the hidden court is open ground")
	await _walk(Vector2(66, 36) * T, Vector2(200, 0), 50)
	t.check(P.position.x < 69.5 * T, "and fenced off from the street (%.1f)" % (P.position.x / T))
	await _walk(Vector2(78, 34) * T, Vector2(0, 200), 60)
	t.check(P.position.y < 38 * T and not (P.position.x < 79 * T and P.position.y > 36.5 * T), "and from the avenue (%s)" % (P.position / T))
	# the borders
	await _walk(Vector2(68.5, 28) * T, Vector2(0, -190), 120)
	t.check(P.position.y > 18 * T, "the north avenue is closed at its far side (%.1f)" % (P.position.y / T))
	await t.shot("capital-avenue.png")
	for n in Run.zone.def.npcs: t.check(not _stuck(Vector2(n.x, n.y)), "%s has room to stand" % n.id)
	await _sights()
	t.check(Run.zone.has_node("Townsfolk") and Run.zone.get_node("Townsfolk")._all.size() > 20, "people come and go")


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
	t.teleport(Vector2(41, 52) * T)
	await t.step(40)
	await t.shot("capital-inn.png")
	# in at the bottom of the hill, out at the top
	for d in Settle.doors: if d.home == "cross" and not d.open: d.turn(true)
	t.teleport(Vector2(50.5, 48.8) * T)
	t.check(await _go([[50.5, 51.5], [49.5, 53.5], [52, 53.5], [55, 53.5]]), "through the house on the cliff, up its stairs")
	t.check(Heights.level(Run.zone, t.player().position) == 1, "and out on the terrace above")
	t.teleport(Vector2(51, 53.5) * T)
	await t.step(40)
	await t.shot("capital-cross.png")
	t.teleport(Vector2(73.5, 37) * T)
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

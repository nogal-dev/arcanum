extends RefCounted
## The capital's second quarter, the workshops (v0.99): shut until the lamps burn, in by the four streets from the market,
## its terraces, bridges, water, doors and people, and what moves and sounds there.

var t
const T := 48.0
const PARTS := ["shut", "ways", "streets", "round", "doors", "life", "sights", "speed"]
static func done() -> Dictionary: return {"lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": []}}


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(at: Vector2) -> void:
	await t.from_save("rocks", "workshops", at * T, done())
	await t.step(10)


func _shut() -> void:
	await t.from_save("rocks", "capgate", Vector2(3438, 5250), {"lamps": {"state": ""}})
	await t.step(20)
	t.check(not Workshops.open(), "the avenue is shut before the lamps' quest")
	await t.shot("workshops-shut.png")
	var ex: Dictionary = WorldData.ZONES.capgate.exits[2]
	await _walk(Portals.middle(ex) - Portals.outward(ex, Run.zone.size) * 120, Portals.outward(ex, Run.zone.size), 90)
	await t.shot("workshops-stakes.png")
	t.check(Run.zone.def.id == "capgate", "and the stakes keep you in the market's quarter")
	t.check(Run.zone.get_children().any(func(c): return String(c.name).begins_with("Stakes")), "you can see them")
	Workshops.clear()
	await t.step(3)
	t.check(not Run.zone.get_children().any(func(c): return String(c.name).begins_with("Stakes")), "they go when the lamps burn")


## Each of the four streets, there and back.
func _ways() -> void:
	await t.from_save("rocks", "capgate", Vector2(3438, 5250), done())
	await t.step(10)
	await t.shot("workshops-open.png")
	for ex in WorldData.ZONES.capgate.exits.filter(func(e): return e.to == "workshops"):
		if Run.zone.def.id != "capgate": t.main.world.enter_zone("capgate", Vector2(3438, 5250))
		await t.step(4)
		var out := Portals.outward(ex, Run.zone.size)
		await _walk(Portals.middle(ex) - out * 70, out, 40)
		t.check(Run.zone.def.id == "workshops", "down the street at %d you reach the workshops" % ex.x)
		await t.step(4)
		t.check(not _stuck(t.player().position), "on open ground")
		var at: Vector2 = t.player().position
		var back: Dictionary = Run.zone.def.exits.filter(func(e): return e.to == "capgate" and Portals.middle(e).distance_to(at) < 260)[0]
		out = Portals.outward(back, Run.zone.size)
		var to := (Portals.middle(back) - out * 60) / T
		t.check(await _go([[to.x, to.y]]), "from there to its way back")
		await _walk(t.player().position, out, 60)
		t.check(Run.zone.def.id == "capgate", "and up it to the market's quarter")
		t.check(not _stuck(t.player().position), "on open ground too")


func _walk(from: Vector2, v: Vector2, frames: int) -> void:
	var P: Player = t.player()
	P.position = from
	t.main.world.test_input = {"move": v.normalized()}
	await t.step(frames)
	t.main.world.test_input = {}


## The straight streets, on foot: down the hill by their stairs and over their bridges.
func _streets() -> void:
	await _in(Vector2(45, 38))
	for w in [7, 8, 10, 11]:
		var pts: Array = Run.zone.map.walks[w].map(func(q): return [q[0] / T, q[1] / T])
		t.teleport(Vector2(pts[0][0], pts[0][1]) * T)
		await t.step(2)
		t.check(await _go(pts), "you can walk from %s to %s" % [Vector2(pts[0][0], pts[0][1]).round(), Vector2(pts[-1][0], pts[-1][1]).round()])


## Round the quarter: terraces, stairs, bridges, and the water in between.
func _round() -> void:
	await _in(Vector2(45, 38))
	t.check(Run.zone.def.get("safe", false) and Run.E.is_empty(), "safe, and no creatures")
	for walk in Run.zone.map.walks:
		var clear := true
		for i in walk.size() - 1:
			var a := Vector2(walk[i][0], walk[i][1])
			var b := Vector2(walk[i + 1][0], walk[i + 1][1])
			for k in ceili(a.distance_to(b) / 16): if Run.zone.bad_step(a.move_toward(b, k * 16.0), 14):
				if clear: print("   blocked at %s by %s" % [a.move_toward(b, k * 16.0) / T, _what(a.move_toward(b, k * 16.0))])
				clear = false
		t.check(clear, "the street from %s to %s is clear" % [(Vector2(walk[0][0], walk[0][1]) / T).round(), (Vector2(walk[-1][0], walk[-1][1]) / T).round()])
	var seen := {}
	for y in 128: for x in 128:
		if not Run.zone.bad_step(Vector2(x + .5, y + .5) * T, 10): seen[Heights.level(Run.zone, Vector2(x + .5, y + .5) * T)] = true
	t.check(seen.size() >= 3, "it stands on several terraces (%s)" % str(seen.keys()))
	# the water stops you, the bridges don't
	var f: Dictionary = Run.zone.map.flow
	for b in f.bridges:
		var a := Vector2(b[0][0], b[0][1])
		var c := Vector2(b[1][0], b[1][1])
		var clear := true
		for i in 21: if Run.zone.bad_step(a.lerp(c, i / 20.0), 14): clear = false
		t.check(clear, "the bridge at %s is clear" % (a / T).round())
	var wet := 0
	var n := 0
	for q in f.canals:
		for p in q.pts:
			var at := Vector2(p[0], p[1])
			if at.x > 128 * T - 40 or Workshops.live._on_bridge(at): continue
			n += 1
			if Run.zone.bad_step(at, 10): wet += 1
	t.check(wet >= n - 2, "you can't walk on the canals (%d of %d places)" % [wet, n])
	t.check(Run.zone.bad_step(Vector2(f.dock[0], f.dock[1]), 10), "nor on the dock's water")


func _go(pts: Array) -> bool:
	var P: Player = t.player()
	for q in pts:
		var to := Vector2(q[0], q[1]) * T
		var left := 1800
		while P.position.distance_to(to) > 14 and left > 0:
			t.main.world.test_input = {"move": (to - P.position).normalized()}
			left -= 1
			await t.step(1)
		if left == 0:
			t.main.world.test_input = {}
			print("   ", "stopped at %.1f, %.1f on the way to %s" % [P.position.x / T, P.position.y / T, q])
			return false
	t.main.world.test_input = {}
	return true


func _what(p: Vector2) -> Array:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = 14
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = Zone.L_WALK
	return Run.zone.get_world_2d().direct_space_state.intersect_shape(q).map(func(h): return [h.collider.get_path(), h.collider.shape_owner_get_owner(h.collider.shape_find_owner(h.shape)).position / T])


func _stuck(p: Vector2) -> bool: return Run.zone.bad_step(p, 10)


func _doors() -> void:
	await _in(Vector2(45, 38))
	# (those upstairs: tests/homes.gd)
	var below := Settle.doors.filter(func(q): return q.storey == 0)
	t.check(below.size() == 17, "seventeen houses with a door (%d)" % below.size())
	var shut := Settle.doors.filter(func(d): return d.locked)
	t.check(shut.size() == 4, "the key houses and the mill among them, locked (%d)" % shut.size())
	for d in shut: d.locked = false                 # (to see that you could walk in)
	for d in below: await _door(d)
	for n in Run.zone.def.npcs: t.check(not _stuck(Vector2(n.x, n.y)), "%s has room to stand" % n.id)
	# everyone answers, with a portrait
	for n in Run.zone.def.npcs:
		t.check(WorldData.VILLAGER_LINES.has(n.id) or n.id.contains("guard"), "%s has something to say" % n.id)
		t.check(ResourceLoader.exists("res://assets/people/portraits/%s.png" % n.portrait), "%s has a portrait" % n.id)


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


## What moves and sounds, and how a terrace is hushed.
func _life() -> void:
	await _in(Vector2(40, 64))
	var w := Workshops.live
	t.check(w != null and w._runs.size() == 3 and w._falls.size() == 3 and w._wheels.size() == 3, "three canals, three falls, three wheels")
	t.check(w._wheels.map(func(q): return q.lvl).all(func(l): return l >= 0), "each wheel on its terrace (%s)" % str(w._wheels.map(func(q): return q.lvl)))
	for q in w._wheels: t.check(not w._on_bridge(q.p), "a wheel stands in the water, clear of the bridges")
	for b in w._boats: t.check(Run.zone.bad_step(b[1], 10) and not w._on_bridge(b[1]), "a boat lies on the water at %s" % (b[1] / T))
	Sound.played.erase("hammer")
	await t.step(600)
	t.check(int(Sound.played.get("hammer", 0)) > 3, "you hear the foundry's hammers (%d)" % int(Sound.played.get("hammer", 0)))
	t.check(Sound.looping("furnace"), "and its fire")
	var lvl: int = w._noises[0].lvl
	for l in 4: Workshops.hushed[l] = true
	await t.step(120)
	Sound.played.erase("hammer")
	await t.step(300)
	t.check(int(Sound.played.get("hammer", 0)) == 0 and not Sound.looping("furnace"), "and nothing once its terrace is hushed (%d)" % lvl)
	Workshops.hushed.clear()
	t.teleport(w._falls[0][0] + Vector2(-230, 40))
	await t.step(30)
	t.check(Sound.looping("falls") and Sound.looping("canal"), "the water sounds by the falls")
	t.main.world.enter_zone("rise", Vector2(1776, 2300))
	await t.step(5)
	t.check(not Sound.looping("falls"), "and stops when you leave")


func _sights() -> void:
	await _in(Vector2(45, 38))
	for q in [["avenue", 45, 38], ["foundry", 26.4, 60.5], ["kilns", 51.8, 74.8], ["plaza", 64, 56.5], ["dock", 58.6, 92.2], ["dock-east", 70.2, 81.2], ["dock-street", 54.5, 80.5], ["fall-low", 62, 76], ["fall-mid", 84, 44], ["fall-top", 95, 23], ["dyers", 102, 61.6], ["wire", 98.6, 91.3], ["wheel", 66.9, 50.6], ["glass", 51, 46], ["gardens", 113, 70], ["canteen", 97, 76.3], ["proving", 110.4, 76.6], ["low", 104, 104.5]]:
		t.teleport(Vector2(q[1], q[2]) * T)
		await t.step(50)
		await t.shot("workshops-%s.png" % q[0])
	var cam: Camera2D = t.main.world.camera
	var z := cam.zoom
	cam.zoom = z * .55
	t.teleport(Vector2(61, 94.2) * T)
	await t.step(60)
	await t.shot("workshops-basin.png")
	cam.zoom = z


func _speed() -> void:
	await _in(Vector2(72, 66))
	for z in ["capgate", "workshops"]:
		var t0 := Time.get_ticks_usec()
		t.main.world.enter_zone(z, Vector2(3438, 5250) if z == "capgate" else Vector2(76, 84) * T)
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

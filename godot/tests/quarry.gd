extends RefCounted
## v0.115: the Greystone Quarry as a real pit, its picture in tiles and its heights by outlines. You stop at the lip, go
## over by pushing on or dashing, land past the face and never climb it; the ramps are ways; creatures come round by them;
## the picture has no hole wherever you are; the mine, the village road, the camp and the rockslide are where they should be.
## Run one part alone: node tools/godot/test.mjs quarry <part>

const PARTS := ["tiles", "lip", "ways", "stuck", "chase", "doors", "sleep", "hollows", "places"]
const T := 48.0
var t
var main
var P: Player
var zone: Zone


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await t.from_save("mid", "quarry", Vector2(118, 164) * T, {})
			zone = main.world.zone
			P = main.world.player
			P.hp = P.max
			await call("_" + part)
	main.world.test_input = {}


func _quiet() -> void:
	for e in Run.E: e.hp = 0
	await t.step(2)


func _go(dir: Vector2, frames: int) -> void:
	main.world.test_input = {"move": dir}
	await t.step(frames)
	main.world.test_input = {}


func _lv(p: Vector2) -> int: return int(Heights.level(zone, p))


## Along a line of points, by walking.
func _follow(line: Array, frames := 900) -> bool:
	for p in line:
		var n := 0
		while P.position.distance_to(p * T) > 16 and n < frames:
			main.world.test_input = {"move": P.position.direction_to(p * T), "run": true}
			await t.step(1)
			n += 1
		if n >= frames:
			main.world.test_input = {}
			print("      stopped at %s on the way to %s" % [P.position / T, p])
			return false
	main.world.test_input = {}
	return true


func _tiles() -> void:
	await _quiet()
	var pic: TiledPicture = zone.get_node("Tiles")
	var most := 0
	for p in [Vector2(118, 164), Vector2(100, 128), Vector2(72, 72), Vector2(72, 40), Vector2(8, 8), Vector2(172, 160), Vector2(108, 102), Vector2(28, 70)]:
		t.teleport(p * T)
		await t.step(3)
		var seen: Rect2 = pic.get_canvas_transform().affine_inverse() * pic.get_viewport_rect()
		t.check(pic.over(seen).all(func(c): return pic.held.has(c) and (pic.held[c].texture.get_size() * pic.held[c].scale).is_equal_approx(Vector2(pic.tiles.w, pic.tiles.h))), "the picture is whole at %s" % p)
		await t.step(20)
		most = maxi(most, pic.held.size())
	t.check(most <= 12, "never more than a dozen tiles at once: %d" % most)


func _lip() -> void:
	await _quiet()
	# the high step's inner edge, looking for its line from inside out, all the way round
	var from := Vector2(75, 64)
	var held := 0
	var fell := 0
	var foot := 0
	var back := 0
	var n := 0
	for i in 24:
		var dir := Vector2.from_angle(i * TAU / 24)
		var r := 0.0
		while _lv((from + dir * r) * T) < 2: r += .1
		var lip := (from + dir * r) * T
		var out := lip + dir * 40
		if zone.bad_step(out, 14) or zone.bad_step(lip - dir * 90, 16) or Heights.way_at(zone, lip) >= 0 or Heights.way_at(zone, out) >= 0 or _lv(lip - dir * 90) != 1: continue
		n += 1
		t.teleport(out)
		P.hop = {}
		await _go(-dir, 14)
		if _lv(P.position) == 2: held += 1
		await _go(-dir, 60)
		await t.step(50)
		if _lv(P.position) < 2: fell += 1
		var o := Heights._outlines(zone)
		var d := INF
		for e in o.edges: d = minf(d, P.position.distance_to(Geometry2D.get_closest_point_to_segment(P.position, e[0], e[1])) - float(o.walls[e[3]]))
		if d > 0: foot += 1
		else: print("      at %s, %.1f from the foot (lip %s)" % [P.position / T, d, lip / T])
		await _go(dir, 60)
		if _lv(P.position) < 2: back += 1
	t.check(n >= 10, "enough places to try: %d" % n)
	t.check(held == n, "you stop at the lip: %d of %d" % [held, n])
	t.check(fell == n, "pushing on takes you over: %d of %d" % [fell, n])
	t.check(foot == n, "and you land past the face: %d of %d" % [foot, n])
	t.check(back == n, "which you can't climb: %d of %d" % [back, n])


func _ways() -> void:
	await _quiet()
	for id in ["rockslide"]: Troubles.leave()
	var W: Array = zone.map.heights.ways
	for i in W.size():
		var a := Vector2(W[i][0], W[i][1]) / T
		var b := Vector2(W[i][2], W[i][3]) / T
		var u := (b - a).normalized()
		var low := a - u * 1.6
		var high := b + u * 1.6
		t.teleport(low * T)
		var ok: bool = await _follow([a + u, high], 400)
		var want: bool = not i in [4, 5, 6]      # (the incline is buried)
		t.check(ok == want, "way %d %s" % [i, "goes up" if want else "is buried"])
		if not want: continue
		t.check(_lv(P.position) == _lv(low * T) + 1, "a level up")
		t.check(await _follow([a + u, low], 400), "and down again")


## Going anywhere, at random, falling and dashing: never left standing on a face, nor stuck.
func _stuck() -> void:
	await _quiet()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var o := Heights._outlines(zone)
	var bad := 0
	var frozen := 0
	for k in 40:
		var e: Array = o.edges[rng.randi() % o.edges.size()]
		var at: Vector2 = (e[0] + e[1]) / 2 - e[2] * 30
		if zone.bad_step(at, 14): continue
		t.teleport(at)
		P.hop = {}
		await _go((e[2] as Vector2).rotated(rng.randf_range(-1.2, 1.2)), 45)
		for j in 2: await _go(Vector2.from_angle(rng.randf() * TAU), 15)
		await t.step(30)
		for f in o.edges:
			var q := Geometry2D.get_closest_point_to_segment(P.position, f[0], f[1])
			if P.position.distance_to(q) < float(o.walls[f[3]]) - 4 and Geometry2D.is_point_in_polygon(P.position, o.polys[f[3]]) and Heights.way_at(zone, P.position) < 0 and Heights.way_at(zone, q) < 0:
				bad += 1
				print("      on a face at %s" % (P.position / T))
				break
		var was := P.position
		var free := false
		for d in 4:
			P.position = was
			await _go(Vector2.from_angle(d * TAU / 4), 12)
			if P.position.distance_to(was) > 15: free = true
		if not free:
			frozen += 1
			print("      stuck at %s" % (was / T))
	t.check(bad == 0, "nobody is left on a face: %d" % bad)
	t.check(frozen == 0, "nor stuck: %d" % frozen)


func _chase() -> void:
	await _quiet()
	# you in the pit; it on the middle step, by the lip above you: it has to go round by the ramp
	t.teleport(Vector2(84, 46) * T)
	var e: Enemy = main.world.add_creature(Enemy.make("pebble", Vector2(100, 56) * T, 1, "normal"))
	e.set("aggro", true)
	var worst := 0
	var n := 0
	while n < 1500 and _lv(e.position) != 0:
		var t0 := Time.get_ticks_usec()
		Heights.toward_player(zone, e.position)
		worst = maxi(worst, Time.get_ticks_usec() - t0)
		P.hp = P.max
		await t.step(1)
		n += 1
	print("      %d frames, at %s; the way round took at most %.1f ms in a frame" % [n, e.position / T, worst / 1000.0])
	t.check(_lv(e.position) == 0, "it comes down by the ramp")


func _doors() -> void:
	await _quiet()
	t.teleport(Vector2(71.4, 39.5) * T)
	await _go(Vector2(0, -1), 90)
	t.check(Save.d.zone == "deep1", "into the mine by its mouth: %s" % Save.d.zone)
	await t.step(10)
	await _go(Vector2(0, 1), 150)
	t.check(Save.d.zone == "quarry", "and out: %s" % Save.d.zone)
	await t.step(20)
	zone = main.world.zone
	t.check(_lv(P.position) == 0, "at the bottom of the pit, %s" % (P.position / T))
	await t.shot("quarry-mine.png")
	t.teleport(Vector2(118, 167) * T)
	await _go(Vector2(0, 1), 90)
	t.check(Save.d.zone == "hub", "and the road south to Hollowmere: %s" % Save.d.zone)
	await t.step(10)
	await _go(Vector2(0, -1), 90)
	t.check(Save.d.zone == "quarry", "and back")


## The creatures far from you sleep, and wake as you come near.
func _sleep() -> void:
	await t.step(5)
	var P2 := P.position
	var awake: Array = Run.E.filter(func(e): return e.is_processing() and e.trouble == "")
	t.check(awake.size() < Run.E.size() / 2, "most of them sleep: %d of %d awake" % [awake.size(), Run.E.size()])
	t.check(awake.all(func(e): return e.position.distance_to(P2) < Creatures.SLEEP + 200), "the ones near you don't")
	var e: Enemy = Run.E.filter(func(q): return not q.is_processing() and q.trouble == "" and q.camp == "" and q.tier != "boss")[0]
	t.teleport(e.position + Vector2(200, 0))
	await t.step(20)
	t.check(e.is_processing() and e.aggro, "come near and it notices you")


## The three hollows by the stone road: you walk across the dry ones, on the level, and the one with water stops you.
func _hollows() -> void:
	await _quiet()
	Run.banner.t = 0.0
	Save.d.pinned = []
	for c in [["green", Vector2(145.4, 46.6), true], ["rushes", Vector2(137.6, 9.4), true], ["water", Vector2(162.6, 29.6), false]]:
		var from: Vector2 = c[1] - Vector2(7.5, 0)
		t.teleport(from * T)
		await t.step(24)
		t.check(await _follow([c[1] + Vector2(7.5, 0)], 240) == c[2], "the hollow with %s: %s" % [c[0], "you walk across" if c[2] else "its water stops you"])
		t.check(_lv(from) == _lv(c[1]), "and it is no level of its own")
		t.teleport(from * T)      # (from the side, so that all of it is in the picture)
		await t.step(24)
		await t.shot("quarry-hollow-%s.png" % c[0])


func _places() -> void:
	print("      %d creatures" % Run.E.size())
	Save.d.troubles.rockslide = {"state": "done", "at": -1e9, "el": "earth", "fit": "perfect"}
	main.world.enter_zone("quarry", Vector2(105, 146) * T)
	zone = main.world.zone
	Run.banner.t = 0.0
	Save.d.pinned = []
	await t.step(30)
	for c in [["south", Vector2(105, 146)], ["trench", Vector2(98, 126)], ["yard", Vector2(66, 103)], ["ramp", Vector2(97, 107)], ["steps", Vector2(94, 92)], ["pit", Vector2(70, 43)], ["pool", Vector2(70, 69.5)], ["camp", Vector2(32, 72)],
			["flood", Vector2(77, 78)], ["incline", Vector2(121, 63)], ["old", Vector2(148, 133)], ["stones", Vector2(28, 20)], ["collapse", Vector2(61, 24)], ["shepherd", Vector2(134, 151)]]:
		t.teleport(c[1] * T)
		P.hp = P.max
		await t.step(24)
		P.hp = P.max
		await t.shot("quarry-%s.png" % c[0])
	t.check(true, "seen")

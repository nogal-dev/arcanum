extends RefCounted
## The travellers' fields (v0.149): in each of the four zones there is room for a company, nothing stands on it and no creature is near.
## node tools/godot/test.mjs fields <zone>

const PARTS := ["quarry", "marsh", "cinder", "crag"]
const T := 48.0
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part):
		print("   -- %s" % part)
		await _field(part)


func _field(id: String) -> void:
	await t.from_save("late", id, Vector2(20, 20) * T)
	var f: Dictionary = Run.zone.map.get("field", {})
	t.check(not f.is_empty() and f.wagons.size() == 5 and f.stalls.size() == 4 and f.tents.size() == 3, "%s: what a company needs" % id)
	var fire := Vector2(f.fire[0], f.fire[1])
	Run.P.position = fire + Vector2(0, 90)
	Run.P.iframes = 99
	await t.step(30)
	# room for each: wagons of two squares by three, stalls and tents of two by two
	var stuck := []
	for k in [["wagons", 70.0], ["stalls", 46.0], ["tents", 60.0]]:
		for q in f[k[0]]: if Run.zone.bad_step(Vector2(q[0], q[1]), k[1]): stuck.append([k[0], Vector2(q[0], q[1]) / T])
	t.check(stuck.is_empty(), "nothing in the way (%s)" % [stuck])
	var edge := PackedVector2Array()
	for i in range(0, f.edge.size(), 2): edge.append(Vector2(f.edge[i], f.edge[i + 1]))
	var near := []
	for e in Run.E: if e.trouble == "":
		var d := INF
		for p in edge: d = minf(d, p.distance_to(e.position))
		if d < 5 * T or Geometry2D.is_point_in_polygon(e.position, edge): near.append([e.def.id, e.position / T])
	t.check(near.is_empty(), "no creature lives by it (%s)" % [near])
	var walls := Run.E.filter(func(e): return e.trouble == "" and not e.def.id.begins_with("bandit") and Run.zone.blocks_magic(e.position, 4))
	t.check(walls.is_empty(), "and none starts inside something (%s)" % [walls.map(func(e): return [e.def.id, e.position / T])])
	Run.quiet = true
	Run.banner.t = 0.0
	t.main.world.camera.zoom = Vector2.ONE * .62
	await t.step(20)
	await t.shot("field-%s.png" % id)
	Run.quiet = false
	t.main.world.camera.zoom = Vector2.ONE * GameWorld.ZOOM

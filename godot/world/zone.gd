class_name Zone
extends Node2D
## One zone: its picture from the Dungeon Cartographer and its solids as physics shapes (solids.ts in the browser).
## The kinds are the same as tools/carto/shapes.py:
##   TALL  trees, boulders, walls, buildings: block walking and magic (layers walk + magic), so they give cover.
##   LOW   small rocks, stumps, logs, water, chasms: block walking; magic flies over them (layer walk).
##   LAVA  you can walk into it, but it burns (an area on layer lava, 4 units inside the edge, as the browser checks it).
##   ICE   you can walk on it, but you slide (an area on layer ice).

const TALL := 0
const LOW := 1
const LAVA := 2
const ICE := 3
## Physics layers (project.godot names them).
const L_WALK := 1
const L_MAGIC := 2
const L_ICE := 4
const L_LAVA := 8

var id := ""
## The zone's table in WorldData.ZONES.
var def: Dictionary
## The map file (godot/zones/<map>.json): size, solids, places, layout.
var map: Dictionary
var size := Vector2.ZERO


## Can this zone be entered? (Every zone can since v0.52; an old save could name one that no longer exists.)
static func ready_to_enter(zone_id: String) -> bool:
	return WorldData.ZONES.has(zone_id)


func setup(zone_id: String) -> void:
	id = zone_id
	name = "Zone_" + zone_id
	def = WorldData.ZONES[zone_id]
	size = Vector2(def.w, def.h)
	var marks := ZoneMarks.new()
	marks.name = "Marks"
	marks.zone = self
	add_child(marks)
	if def.has("map"):
		map = JSON.parse_string(FileAccess.get_file_as_string("res://zones/%s.json" % def.map))
		QuarryWorks.on_map(map)
		Hermit.on_map(map)
		Flow.on_map(map)
		Spill.on_map(map)
		Porter.on_map(map)
		AshSecrets.on_map(map)
		GaleSecrets.on_map(map)
		Pulse.on_map(map)
		RimeSecrets.on_map(map)
	else:
		# Dungeon floors have no Cartographer picture yet: plain ground with specks, and rocks that are tall solids.
		map = {"rects": [], "circles": def.get("rocks", []).map(func(r): return [r[0], r[1], r[2], TALL])}
		# the Sky Spire's floors (v0.71) build themselves from SpireData
		if def.has("spire"): Spire.build(self)
		# and so do the Ember Forge's (v0.77), from ForgeData
		if def.has("forge"): Forge.build(self)
		_add_solids()
		return

	# indoors, around the walls (the picture is clear there): the zone's own dark ground
	if def.get("indoors", false):
		var back := ColorRect.new()
		back.name = "Ground"
		back.color = Color(def.ground)
		back.size = size
		back.z_index = -11
		add_child(back)
	if map.has("tiles"):
		var pic := TiledPicture.new(map.tiles)
		pic.name = "Tiles"
		pic.show_round(TiledPicture.round_about(Vector2(Save.d.px, Save.d.py)))
		add_child(pic)
		# (the marsh, v0.122: what stands out of its water is painted apart, and lies over it)
		if map.has("over"):
			var top := TiledPicture.new(map.tiles.merged({"dir": map.tiles.dir + "over/"}, true))
			top.name = "Over"
			top.only = map.over
			top.z_index = -8
			top.show_round(TiledPicture.round_about(Vector2(Save.d.px, Save.d.py)))
			add_child(top)
	else:
		var pic := Sprite2D.new()
		pic.name = "Picture"
		pic.texture = load(map.img)
		pic.centered = false
		pic.scale = Vector2.ONE * (size.x / pic.texture.get_width())
		pic.z_index = -10
		add_child(pic)
	MagicMarks.lay(self)      # (after the map's picture, or it would be under it)
	# Stoneheart Deep's workings (v0.87), from DeepData
	if def.has("deep"): Deep.build(self)
	if def.has("heart"): DeepHeart.build(self)
	# the Drowned Archive's water and workings (v0.91), from ArchiveData
	if def.has("flood"): Archive.build(self)
	_add_solids()


func _add_solids() -> void:
	var tall := _body("Tall", L_WALK | L_MAGIC)
	var low := _body("Low", L_WALK)
	var lava := _area("Lava", L_LAVA)
	var ice := _area("Ice", L_ICE)
	var by_kind := {TALL: tall, LOW: low, LAVA: lava, ICE: ice}
	for r in map.rects:
		var k := int(r[4]) if r.size() > 4 else TALL
		var pad := -4.0 if k == LAVA else 0.0
		var s := RectangleShape2D.new()
		s.size = Vector2(r[2], r[3]) + Vector2.ONE * pad * 2
		_add(by_kind[k], s, Vector2(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0))
	_kinds = by_kind
	for q in map.get("turned", []):  # what stands at an angle (the houses of a curved street): [middle x, y, w, h, degrees, kind]
		var s := RectangleShape2D.new()
		s.size = Vector2(q[2], q[3])
		_add(by_kind[int(q[5])], s, Vector2(q[0], q[1]), deg_to_rad(q[4]))
	for t in map.get("tris", []): add_tri(t)
	for c in map.circles:
		var k := int(c[3]) if c.size() > 3 else TALL
		var s := CircleShape2D.new()
		s.radius = c[2] - (4.0 if k == LAVA else 0.0)
		if s.radius > 0: _add(by_kind[k], s, Vector2(c[0], c[1]))


var _kinds := {}

## A half square on a diagonal (v0.68.1), from the Cartographer's half squares: [x1, y1, x2, y2, x3, y3, kind].
func add_tri(t: Array) -> void:
	var k := int(t[6])
	var pts := PackedVector2Array([Vector2(t[0], t[1]), Vector2(t[2], t[3]), Vector2(t[4], t[5])])
	var mid := (pts[0] + pts[1] + pts[2]) / 3.0
	if k == LAVA:
		for i in 3: pts[i] = pts[i].move_toward(mid, 5.0)
	var s := ConvexPolygonShape2D.new()
	s.points = PackedVector2Array([pts[0] - mid, pts[1] - mid, pts[2] - mid])
	_add(_kinds[k], s, mid)


func _body(n: String, layer: int) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.name = n
	b.collision_layer = layer
	b.collision_mask = 0
	add_child(b)
	return b


func _area(n: String, layer: int) -> Area2D:
	var a := Area2D.new()
	a.name = n
	a.collision_layer = layer
	a.collision_mask = 0
	a.monitoring = false
	add_child(a)
	return a


func _add(owner_node: CollisionObject2D, shape: Shape2D, at: Vector2, turn := 0.0) -> void:
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = at
	cs.rotation = turn
	owner_node.add_child(cs)


func _point(p: Vector2, mask: int, areas: bool) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p
	q.collision_mask = mask
	q.collide_with_areas = areas
	q.collide_with_bodies = not areas
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func on_ice(p: Vector2) -> bool: return (_point(p, L_ICE, true) or Archive.iced(self, p)) and not Pulse.rough(self, p)
func in_lava(p: Vector2) -> bool: return _point(p, L_LAVA, true) or Forge.burns(self, p) or Crossing.burns(self, p) or Flow.burns(self, p) or Spill.burns(self, p) or Herd.burns(self, p) or AshSecrets.burns(self, p)


## Does magic of radius r at p hit something tall? (Checked at 60% of the radius, as in the browser.) storey: on which storey
## of a house (yours, unless you say).
func blocks_magic(p: Vector2, r: float, storey := -1) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = maxf(.5, r * .6)
	q.shape = s
	q.transform = Transform2D(0, p)
	# (past the edge of a terrace, over the wall it stands on)
	q.collision_mask = Storeys.magic(Storeys.here(p, storey, r * .6 + 7))
	return not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


## Would a creature of radius r standing at p touch something that stops walking, or lava? (badStep: creatures
## step around lava, only touching it at half their radius.)
## (swims: deep water is no bar to it)
func bad_step(p: Vector2, r: float, storey := -1, swims := false) -> bool:
	if not swims and Tide.deep(self, p): return true
	var space := get_world_2d().direct_space_state
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = r
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = Storeys.walk(Storeys.here(p, storey))
	if not space.intersect_shape(q, 1).is_empty() or Forge.burns(self, p) or Crossing.hole(self, p): return true
	s.radius = maxf(.5, r * .5)
	q.collision_mask = L_LAVA
	q.collide_with_bodies = false
	q.collide_with_areas = true
	return not space.intersect_shape(q, 1).is_empty()


## The ground of a zone with no picture (dungeon floors), and the pits in it (the part of drawWorld before exits and people).
func _draw() -> void:
	if not def.has("map") and not def.has("spire") and not def.has("forge"):
		draw_rect(Rect2(Vector2.ZERO, size), Color(def.ground))
		var speck := Color(def.speck)
		for gx in range(0, int(size.x) + 48, 48):
			for gy in range(0, int(size.y) + 48, 48):
				var h := sin(gx * 12.9898 + gy * 78.233) * 43758.5453
				var f := h - floorf(h)
				if f < .35: draw_rect(Rect2(gx + f * 40, gy + fmod(f * 97, 1) * 40, 3, 3), speck)
		for r in def.get("rocks", []):
			draw_circle(Vector2(r[0] + 5, r[1] + 6), r[2], Color(0, 0, 0, .33))
			draw_circle(Vector2(r[0], r[1]), r[2], speck)
	for q in def.get("pits", []):
		var c := Vector2(q[0], q[1])
		for k in 10:
			var f := 1.0 - k / 10.0
			draw_circle(c, q[2] * f, Color("#2a3048").lerp(Color.BLACK, minf(1, (1 - f) * 1.4)))


## A zone's name in the player's language (dungeon floors are "<dungeon>, floor <n>").
static func shown_name(d: Dictionary) -> String:
	var m := RegEx.create_from_string("^(.*), floor (\\d)$").search(d.name)
	if m: return TranslationServer.translate("{name}, floor {n}").format({"name": TranslationServer.translate(m.get_string(1)), "n": m.get_string(2)})
	return TranslationServer.translate(d.name)


## Where you arrive when you wake up or start here.
func spawn_point() -> Vector2:
	var s = def.get("spawn")
	return Vector2(s[0], s[1]) if s else size / 2

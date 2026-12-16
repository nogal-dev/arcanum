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


## Can this zone be entered in the Godot version yet? (Zones drawn from the Cartographer can; dungeons come in v0.52.)
static func ready_to_enter(zone_id: String) -> bool:
	return WorldData.ZONES.has(zone_id) and WorldData.ZONES[zone_id].has("map")


func setup(zone_id: String) -> void:
	id = zone_id
	name = "Zone_" + zone_id
	def = WorldData.ZONES[zone_id]
	map = JSON.parse_string(FileAccess.get_file_as_string("res://zones/%s.json" % def.map))
	size = Vector2(def.w, def.h)

	var pic := Sprite2D.new()
	pic.name = "Picture"
	pic.texture = load(map.img)
	pic.centered = false
	pic.scale = Vector2.ONE * (size.x / pic.texture.get_width())
	pic.z_index = -10
	add_child(pic)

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
	for c in map.circles:
		var k := int(c[3]) if c.size() > 3 else TALL
		var s := CircleShape2D.new()
		s.radius = c[2] - (4.0 if k == LAVA else 0.0)
		if s.radius > 0: _add(by_kind[k], s, Vector2(c[0], c[1]))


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


func _add(owner_node: CollisionObject2D, shape: Shape2D, at: Vector2) -> void:
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = at
	owner_node.add_child(cs)


func _point(p: Vector2, mask: int, areas: bool) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p
	q.collision_mask = mask
	q.collide_with_areas = areas
	q.collide_with_bodies = not areas
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func on_ice(p: Vector2) -> bool: return _point(p, L_ICE, true)
func in_lava(p: Vector2) -> bool: return _point(p, L_LAVA, true)


## Does magic of radius r at p hit something tall? (Checked at 60% of the radius, as in the browser.)
func blocks_magic(p: Vector2, r: float) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = maxf(.5, r * .6)
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = L_MAGIC
	return not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


## Would a creature of radius r standing at p touch something that stops walking, or lava? (badStep: creatures
## step around lava, only touching it at half their radius.)
func bad_step(p: Vector2, r: float) -> bool:
	var space := get_world_2d().direct_space_state
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = r
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = L_WALK
	if not space.intersect_shape(q, 1).is_empty(): return true
	s.radius = maxf(.5, r * .5)
	q.collision_mask = L_LAVA
	q.collide_with_bodies = false
	q.collide_with_areas = true
	return not space.intersect_shape(q, 1).is_empty()


## Where you arrive when you wake up or start here.
func spawn_point() -> Vector2:
	var s = def.get("spawn")
	return Vector2(s[0], s[1]) if s else size / 2

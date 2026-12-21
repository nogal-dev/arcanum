class_name Settle
## The settlements' pieces laid on a zone (v0.75): each house, shed, fence and cart from the Cartographer, with its
## solids (tall walls stop magic too, low ones only walking). Bases lie over the zone's picture and under the people;
## roofs go over everyone and fade while you are under one.

const DIR := "res://assets/settle/"
static var _data = null


static func data() -> Dictionary:
	if _data == null: _data = JSON.parse_string(FileAccess.get_file_as_string(DIR + "settle.json"))
	return _data


static func lay(zone: Zone) -> void:
	var list: Array = SettleData.ZONES.get(zone.def.id, [])
	if list.is_empty() or zone.has_node("Settle"): return
	var node := Node2D.new()
	node.name = "Settle"
	node.z_index = 1  # over the zone picture, under the people
	var roofs := Roofs.new()
	roofs.z_index = 6
	roofs.z_as_relative = false
	for it in list:
		if it.has("fence"):
			for f in fence_pieces(it): _piece(node, roofs, f.p, Vector2(f.x, f.y))
		else: _piece(node, roofs, it.p, Vector2(it.x, it.y))
	node.add_child(roofs)
	zone.add_child(node)


## A fence row along x as rails, one per square, with a gate at the square nearest `gate`.
static func fence_pieces(it: Dictionary) -> Array:
	var T := TroubleArt.TILE
	var out := []
	var n := int(round((float(it.to) - float(it.from)) / T))
	var gi := clampi(int((float(it.gate) - float(it.from)) / T), 0, n - 1) if it.has("gate") else -1
	for i in n:
		var c := float(it.from) + (i + .5) * T
		var p := "fenceGate-closed" if i == gi else "fenceRail"
		out.append({"p": p, "x": c, "y": float(it.y)})
	return out


static func _piece(node: Node2D, roofs: Roofs, name: String, at: Vector2) -> void:
	var d: Dictionary = data().pieces[name]
	var T := TroubleArt.TILE
	var corner := at - Vector2(d.w, d.h) / 2.0 * T  # the piece's own corner; its picture has a margin around it
	var m: float = d.get("margin", .5)
	var s := Sprite2D.new()
	s.texture = load(DIR + d.base)
	s.centered = false
	s.scale = Vector2.ONE * TroubleArt.SCALE
	s.position = corner - Vector2.ONE * m * T
	node.add_child(s)
	if d.has("roof"):
		var r := Sprite2D.new()
		r.texture = load(DIR + d.roof)
		r.centered = false
		r.scale = s.scale
		r.position = s.position
		roofs.add_child(r)
		roofs.rects.append([r, Rect2(corner, Vector2(d.w, d.h) * T)])
	for k in ["tall", "low"]:
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK | (Zone.L_MAGIC if k == "tall" else 0)
		b.collision_mask = 0
		for o in d.solids:
			if o.kind != k: continue
			var cs := CollisionShape2D.new()
			var rs := RectangleShape2D.new()
			if o.get("shape", "") == "segment":
				var a := Vector2(o.x1, o.y1)
				var e := Vector2(o.x2, o.y2)
				var th: float = o.get("thick", .2)
				rs.size = (Vector2(absf(e.x - a.x), absf(e.y - a.y)) + Vector2(th, th)) * T
				cs.position = corner + (a + e) / 2.0 * T
			else:
				rs.size = Vector2(o.w, o.h) * T
				cs.position = corner + Vector2(o.x + o.w / 2.0, o.y + o.h / 2.0) * T
			cs.shape = rs
			b.add_child(cs)
		if b.get_child_count() > 0: node.add_child(b)
		else: b.free()


## The roofs, over everyone: one fades while you stand under it.
class Roofs extends Node2D:
	var rects: Array = []

	func _process(dt: float) -> void:
		var P = Run.P
		if P == null: return
		for it in rects:
			var under: bool = (it[1] as Rect2).grow(10).has_point(P.position)
			var want := .35 if under else 1.0
			(it[0] as Sprite2D).modulate.a = move_toward((it[0] as Sprite2D).modulate.a, want, dt * 3)

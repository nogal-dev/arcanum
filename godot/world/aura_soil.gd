class_name AuraSoil
## The ground that is there, cut up (v0.215, AuraFX): what earth's aura lifts is a piece of the zone's own picture, and what sand's splits is the whole of it, in plates nailed to the world (aura_mud.gdshader).
## Where there is no picture to cut (the dungeons of our own, the floors above), earth lifts plain stone and sand lays its cracks over what there is. Whatever has something solid on it, or water, stays as it is.

const SQ := 48.0
const SIDE := 12        # (the plates repeat every twelve squares)
## The outline of each of earth's pieces, all round it, in squares.
const RIMS := [[0.102, 0.109, 0.102, 0.098, 0.105, 0.09, 0.09, 0.105, 0.098, 0.102, 0.109, 0.105, 0.09, 0.094, 0.105, 0.098, 0.113, 0.105, 0.098, 0.098, 0.094, 0.09], [0.172, 0.156, 0.16, 0.156, 0.148, 0.145, 0.168, 0.164, 0.156, 0.176, 0.156, 0.145, 0.164, 0.152, 0.156, 0.164, 0.168, 0.152, 0.152, 0.168, 0.141, 0.164], [0.18, 0.18, 0.195, 0.168, 0.172, 0.191, 0.184, 0.191, 0.191, 0.188, 0.164, 0.184, 0.188, 0.168, 0.203, 0.191, 0.176, 0.184, 0.172, 0.176, 0.18, 0.207], [0.18, 0.188, 0.176, 0.168, 0.199, 0.191, 0.184, 0.199, 0.176, 0.176, 0.18, 0.191, 0.18, 0.191, 0.199, 0.172, 0.184, 0.184, 0.164, 0.191, 0.195, 0.188], [0.219, 0.195, 0.215, 0.23, 0.227, 0.215, 0.23, 0.215, 0.188, 0.227, 0.223, 0.215, 0.238, 0.227, 0.207, 0.207, 0.215, 0.207, 0.215, 0.25, 0.207, 0.223], [0.141, 0.148, 0.168, 0.156, 0.156, 0.168, 0.152, 0.148, 0.148, 0.16, 0.148, 0.168, 0.164, 0.141, 0.156, 0.152, 0.145, 0.16, 0.164, 0.156, 0.145, 0.156], [0.164, 0.18, 0.18, 0.156, 0.184, 0.16, 0.152, 0.184, 0.168, 0.176, 0.18, 0.184, 0.156, 0.16, 0.176, 0.156, 0.176, 0.191, 0.164, 0.168, 0.168, 0.156], [0.227, 0.207, 0.207, 0.207, 0.199, 0.184, 0.207, 0.215, 0.199, 0.227, 0.215, 0.191, 0.207, 0.203, 0.203, 0.207, 0.23, 0.199, 0.191, 0.215, 0.188, 0.207], [0.242, 0.23, 0.254, 0.219, 0.227, 0.238, 0.246, 0.242, 0.25, 0.254, 0.215, 0.23, 0.246, 0.219, 0.254, 0.258, 0.23, 0.23, 0.234, 0.23, 0.219, 0.262], [0.188, 0.188, 0.188, 0.168, 0.199, 0.199, 0.184, 0.207, 0.188, 0.18, 0.172, 0.199, 0.188, 0.188, 0.207, 0.172, 0.184, 0.191, 0.172, 0.188, 0.203, 0.199], [0.297, 0.27, 0.27, 0.289, 0.301, 0.277, 0.293, 0.293, 0.25, 0.289, 0.285, 0.277, 0.305, 0.305, 0.281, 0.266, 0.293, 0.27, 0.27, 0.324, 0.281, 0.277], [0.305, 0.285, 0.344, 0.324, 0.32, 0.332, 0.324, 0.293, 0.301, 0.344, 0.309, 0.34, 0.352, 0.289, 0.312, 0.32, 0.301, 0.316, 0.34, 0.336, 0.301, 0.336], [0.211, 0.23, 0.242, 0.215, 0.242, 0.223, 0.199, 0.227, 0.23, 0.227, 0.23, 0.246, 0.215, 0.207, 0.238, 0.207, 0.223, 0.246, 0.227, 0.219, 0.219, 0.215], [0.266, 0.262, 0.254, 0.254, 0.25, 0.223, 0.246, 0.27, 0.238, 0.27, 0.262, 0.238, 0.238, 0.246, 0.25, 0.242, 0.277, 0.254, 0.227, 0.262, 0.234, 0.238], [0.359, 0.328, 0.363, 0.332, 0.312, 0.332, 0.355, 0.344, 0.344, 0.375, 0.312, 0.324, 0.352, 0.32, 0.352, 0.363, 0.348, 0.324, 0.336, 0.336, 0.305, 0.367], [0.367, 0.375, 0.383, 0.324, 0.379, 0.398, 0.363, 0.398, 0.383, 0.355, 0.344, 0.387, 0.367, 0.363, 0.426, 0.363, 0.355, 0.379, 0.355, 0.363, 0.391, 0.402], [0.391, 0.367, 0.355, 0.371, 0.422, 0.379, 0.398, 0.414, 0.344, 0.375, 0.391, 0.379, 0.402, 0.41, 0.395, 0.344, 0.391, 0.371, 0.355, 0.426, 0.402, 0.375]]
## What is under the grass, by what the zone is like: what the grey sides are tinted with, and the straw it dries to.
const EARTHS := {"": ["#b3966a", "#d6b873"], "rime": ["#dfe8f2", "#d8dfe6"], "cinder": ["#6d6058", "#8f8276"], "gale": ["#b3966a", "#d6b873"], "capgate": ["#aaa59b", "#cbbf9f"], "workshops": ["#aaa59b", "#cbbf9f"]}

static var plates := []       # [[its middle, how many corners], ...]
static var mesh: ArrayMesh
static var root: Node2D
static var copies := {}       # (aura's seed and which twelve squares: {nodes, stays, seen})


static func _about() -> Array: return EARTHS.get(Run.zone.id, EARTHS[""])
static func earth() -> Color: return Color(_about()[0])


# ---------- the picture under a place: [its texture, where it lies], or nothing

static func under(p: Vector2) -> Array:
	var z := Run.zone
	if z == null or (Storeys.on() and Storeys.yours_now() > 0): return []
	if z.has_node("Tiles"):
		var T: TiledPicture = z.get_node("Tiles")
		var c := Vector2i(floori(p.x / T.tiles.w), floori(p.y / T.tiles.h))
		if T.held.has(c): return [T.held[c].texture, Rect2(c.x * T.tiles.w, c.y * T.tiles.h, T.tiles.w, T.tiles.h)]
	elif z.has_node("Picture"): return [z.get_node("Picture").texture, Rect2(Vector2.ZERO, z.size)]
	return []


## Solid, water, lava or nothing at all: that isn't ground to be cut.
static func firm(p: Vector2, r: float) -> bool:
	var z := Run.zone
	return not z.blocks_magic(p, r, 0) and not z.in_lava(p) and not z.on_ice(p) and not (Tide.on(z) and Tide.depth(z, p) > 0) and not Heights.in_void(z, p)


# ---------- earth

static func turf(fx: OrbFX, q: Dictionary, at: Vector2, turn: float, k: float) -> void:
	var g := under(q.from)
	if g.is_empty():
		AuraFX.pic(fx, "cap_stone", q.i, at, turn, k)
		return
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	var rim: Array = RIMS[q.i]
	for j in rim.size():
		var d: Vector2 = Vector2.from_angle(j * TAU / rim.size()) * rim[j] * SQ
		pts.append(at + d.rotated(turn) * k)
		uv.append((q.from + d - g[1].position) / g[1].size)
	fx._flush()
	fx.draw_colored_polygon(pts, Color.WHITE, uv, g[0])
	# (the light on the side it comes from)
	for m in [[Color(1, .97, .86, .55), 9], [Color(.16, .10, .05, .4), 20]]:
		var L := PackedVector2Array()
		for j in 10: L.append(pts[(m[1] + j) % pts.size()])
		fx.draw_polyline(L, m[0], 1.6, true)


# ---------- sand

static func ready() -> void:
	if mesh != null: return
	var D: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/spells/auras/plates.json"))
	var P := PackedVector2Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	for i in D.size():
		var c := Vector2(D[i][0][0], D[i][0][1])
		var L := PackedVector2Array(D[i][1].map(func(q): return Vector2(q[0], q[1])))
		var near := 9.0
		for j in L.size(): near = minf(near, c.distance_to(Geometry2D.get_closest_point_to_segment(c, L[j], L[(j + 1) % L.size()])))
		plates.append([c, L])
		var say := Color(0, i / 255.0, 0, 1)
		var along := 0.0
		for j in L.size():
			var b := L[(j + 1) % L.size()]
			for q in [[c, near], [L[j], 0.0], [b, 0.0]]:
				P.append(q[0])
				uv.append(Vector2(q[1], along))
				col.append(say)
			along += L[j].distance_to(b)
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = P
	A[Mesh.ARRAY_TEX_UV] = uv
	A[Mesh.ARRAY_COLOR] = col
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	# (the shader makes it forty-eight times as big: otherwise it would be taken for out of sight)
	mesh.custom_aabb = AABB(Vector3(-SQ * 2, -SQ * 2, 0), Vector3((SIDE + 4) * SQ, (SIDE + 4) * SQ, 1))


static func _piece(layer: int, tex: Texture2D) -> MeshInstance2D:
	var n := MeshInstance2D.new()
	n.mesh = mesh
	n.texture = tex
	var m := ShaderMaterial.new()
	m.shader = load("res://world/aura_mud.gdshader")
	m.set_shader_parameter("layer", layer)
	m.set_shader_parameter("mids", PackedVector2Array(plates.map(func(q): return q[0])))
	n.material = m
	root.get_child(layer).add_child(n)
	return n


static func lay(w: Dictionary, x: float) -> void:
	ready()
	if not is_instance_valid(root):
		root = Node2D.new()
		root.name = "AuraSoil"
		for i in 5: root.add_child(Node2D.new())
		root.z_as_relative = false
		root.z_index = -9
		copies = {}
		Run.zone.add_child(root)
	# the last dozen steps, a tenth of a second each, less and less
	var s: Dictionary = w.s
	var L: Array = s.get_or_add("steps", [[w.t, w.o]])
	if x < 0 and w.t - L[0][0] >= .1: L.push_front([w.t, w.o])
	while L.size() > 11: L.pop_back()
	var path := PackedVector2Array([w.o / SQ])
	var much := PackedFloat32Array([1.0])
	for q in L:
		path.append(q[1] / SQ)
		much.append(1 - eio((((w.t if x < 0 else w.ended) - q[0]) - .1) / 1.1))
	while path.size() < 12:
		path.append(w.o / SQ)
		much.append(0.0)
	var R: float = (w.R if x < 0 else w.shut) / SQ * 1.06
	if under(w.o).is_empty():
		_over(w, x)
		return
	var near := Rect2(w.o, Vector2.ZERO).grow((R + 1.6) * SQ)
	var big := SIDE * SQ
	for cy in range(floori(near.position.y / big), floori(near.end.y / big) + 1):
		for cx in range(floori(near.position.x / big), floori(near.end.x / big) + 1):
			var key := "%d:%d:%d" % [w.get_or_add("soil", randi()), cx, cy]
			var q: Dictionary = copies.get_or_add(key, {"nodes": [], "tops": {}, "stays": [], "at": Vector2(cx, cy) * big})
			q.seen = Engine.get_process_frames()
			if q.nodes.is_empty(): for i in 3: q.nodes.append(_piece(i, null))
			if q.stays.is_empty():
				q.stays.resize(plates.size())
				q.stays.fill(-1.0)
			for i in plates.size():
				if q.stays[i] < 0 and (q.at + plates[i][0] * SQ).distance_to(w.o) < (R + 2.2) * SQ: q.stays[i] = _stays(q.at, plates[i])
			var all: Array = q.nodes.duplicate()
			for g in _pictures(near.intersection(Rect2(q.at, Vector2(big, big)).grow(SQ * 2))):
				var id := "%d:%d" % [g[1].position.x, g[1].position.y]
				if not q.tops.has(id):
					var n := _piece(3, g[0])
					n.material.set_shader_parameter("tile", Vector4(g[1].position.x / SQ, g[1].position.y / SQ, g[1].size.x / SQ, g[1].size.y / SQ))
					n.material.set_shader_parameter("straw", Color(_about()[1], .5))
					q.tops[id] = n
				all.append(q.tops[id])
			for n in all:
				n.position = q.at
				var m: ShaderMaterial = n.material
				m.set_shader_parameter("path", path)
				m.set_shader_parameter("much", much)
				m.set_shader_parameter("t", w.t * Auras.pace(w))
				m.set_shader_parameter("shut", x)
				m.set_shader_parameter("reach", R)
				m.set_shader_parameter("stays", PackedFloat32Array(q.stays.map(func(v): return absf(v))))


static func eio(x: float) -> float: return smoothstep(0, 1, clampf(x, 0, 1))


## Does it come away (1), or is there something on it (0)?
static func _stays(at: Vector2, plate: Array) -> float:
	var c: Vector2 = plate[0]
	if not firm(at + c * SQ, 12): return 0.0
	var n: int = plate[1].size()
	for i in 8: if not firm(at + c.lerp(plate[1][i * n / 8], .92) * SQ, 5): return 0.0
	return 1.0


## Each of the zone's pictures a stretch of ground is on.
static func _pictures(r: Rect2) -> Array:
	if not r.has_area(): return []
	var z := Run.zone
	if z.has_node("Picture"): return [under(r.get_center())]
	var T: TiledPicture = z.get_node("Tiles")
	var out := []
	for c in T.over(r): if T.held.has(c): out.append([T.held[c].texture, Rect2(c.x * T.tiles.w, c.y * T.tiles.h, T.tiles.w, T.tiles.h)])
	return out


## Nothing to cut: the cracks alone, over it.
static func _over(w: Dictionary, x: float) -> void:
	var key := "over:%d" % w.get_or_add("soil", randi())
	if not copies.has(key):
		var s := Sprite2D.new()
		s.texture = AuraFX._tex("cracks")
		s.scale = Vector2.ONE * 9 * SQ / s.texture.get_width()
		root.get_child(4).add_child(s)
		copies[key] = {"nodes": [s], "tops": {}}
	copies[key].seen = Engine.get_process_frames()
	var n: Sprite2D = copies[key].nodes[0]
	n.position = w.o
	n.scale = Vector2.ONE * 9 * SQ / n.texture.get_width() * w.R / AuraData.R
	n.modulate.a = eio((w.t - .1) / .8) * (1 - eio(x / 1.6) if x >= 0 else 1.0)


## What is no longer seen goes.
static func bare() -> void:
	if copies.is_empty(): return
	var now := Engine.get_process_frames()
	for k in copies.keys():
		if now - copies[k].seen < 2: continue
		for n in copies[k].nodes + copies[k].tops.values(): if is_instance_valid(n): n.queue_free()
		copies.erase(k)

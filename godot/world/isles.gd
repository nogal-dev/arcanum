class_name Isles
## The way from one place to another in La Calma (v0.146): its rocks stand by themselves over nothing, joined by bridges of rope, with
## houses in the middle. People who go about in it (world/storm.gd) ask here, so that nobody walks through a wall or off an edge.

const GROW := 26.0
static var _zone = null
static var _nodes: PackedVector2Array
static var _links := []        # [[other node, how far, bridge or -1], ...] of each
static var _boxes := []


static func bridge(i: int) -> Array:
	var q: Array = _zone.map.peaks.bridges[i]
	return [Vector2(q[0], q[1]), Vector2(q[2], q[3])]


static func _ready_(zone: Zone) -> void:
	if is_same(_zone, zone): return
	_zone = zone
	_boxes = []
	for i in 8:
		var h: Array = zone.map.turned[i]
		_boxes.append([Vector2(h[0], h[1]), Vector2(h[2], h[3]) / 2, deg_to_rad(h[4])])
	_nodes = PackedVector2Array()
	var over := []
	for i in 8:
		var b := bridge(i)
		var u: Vector2 = b[0].direction_to(b[1])
		over.append([_nodes.size(), _nodes.size() + 1, i])
		_nodes.append(b[0] - u * 24)
		_nodes.append(b[1] + u * 24)
	for b in _boxes:
		for k in 4:
			var c: Vector2 = b[0] + (Vector2([-1, 1, 1, -1][k], [-1, -1, 1, 1][k]) * (b[1] + Vector2(GROW, GROW))).rotated(b[2])
			if not zone.bad_step(c, 9): _nodes.append(c)
	# (and all over each rock, a few steps apart)
	for x in range(11, 93, 3): for y in range(53, 82, 3):
		var p := Vector2(x, y) * 48.0
		if not Heights.in_void(zone, p) and Heights.bridge_at(zone, p) < 0 and not zone.bad_step(p, 15): _nodes.append(p)
	# (between two houses of the plaza there is only room for one, and behind the last one as well)
	for q in [[48.5, 73.9], [50, 73.8], [51.5, 73.7], [53, 73.75], [54.5, 73.9], [56, 73.6], [57.2, 73.2], [73.4, 59.6], [75.6, 57.4], [76, 56.6]]:
		var p := Vector2(q[0], q[1]) * 48.0
		if not zone.bad_step(p, 11) and not Heights.in_void(zone, p): _nodes.append(p)
	_links = []
	for i in _nodes.size(): _links.append([])
	for i in _nodes.size(): for j in range(i + 1, _nodes.size()):
		if maxi(i, j) > 47 and _nodes[i].distance_to(_nodes[j]) > 340 or not _sees(zone, _nodes[i], _nodes[j]): continue
		var d := _nodes[i].distance_to(_nodes[j])
		_links[i].append([j, d, -1])
		_links[j].append([i, d, -1])
	for o in over:
		var d := _nodes[o[0]].distance_to(_nodes[o[1]])
		_links[o[0]].append([o[1], d, o[2]])
		_links[o[1]].append([o[0], d, o[2]])


## Straight there, with ground all the way and no house in it.
static func _sees(zone: Zone, a: Vector2, b: Vector2) -> bool:
	var d := a.distance_to(b)
	if d > 1500: return false
	for q in _boxes:
		var s := Rect2(-q[1] - Vector2(12, 12), (q[1] + Vector2(12, 12)) * 2)
		var u: Vector2 = (a - q[0]).rotated(-q[2])
		var v: Vector2 = (b - q[0]).rotated(-q[2])
		for k in 9: if s.has_point(u.lerp(v, k / 8.0)): return false
		var c := [s.position, Vector2(s.end.x, s.position.y), s.end, Vector2(s.position.x, s.end.y)]
		for k in 4: if Geometry2D.segment_intersects_segment(u, v, c[k], c[(k + 1) % 4]) != null: return false
	var h := Heights.level(zone, a)
	for k in range(1, int(d / 30) + 1):
		var p := a.lerp(b, k * 30 / d) if k * 30 < d else b
		if Heights.in_void(zone, p) or Heights.bridge_at(zone, p) >= 0 or absf(Heights.level(zone, p) - h) > .6: return false
		# (nor through the pot, the table or a rock; but whatever they are going to is often against something)
		if k * 30 > 34 and d - k * 30 > 34 and zone.bad_step(p, 11): return false
	return true


## The points to go through, the last one where they are going; [] if there is no way, with those bridges down.
static func way(zone: Zone, from: Vector2, to: Vector2, shut := []) -> Array:
	_ready_(zone)
	if _sees(zone, from, to): return [to]
	var n := _nodes.size()
	var best := []
	var back := []
	var done := []
	for i in n:
		best.append(from.distance_to(_nodes[i]) if _sees(zone, from, _nodes[i]) else INF)
		back.append(-1)
		done.append(false)
	# (halfway over a bridge: to either end)
	var on := Heights.bridge_at(zone, from)
	if on >= 0: for i in 8:
		var b := bridge(i)
		if Geometry2D.get_closest_point_to_segment(from, b[0], b[1]).distance_to(from) > 60: continue
		for k in 2: best[i * 2 + k] = from.distance_to(_nodes[i * 2 + k])
	while true:
		var i := -1
		for k in n: if not done[k] and best[k] < INF and (i < 0 or best[k] < best[i]): i = k
		if i < 0: return []
		done[i] = true
		if _sees(zone, _nodes[i], to):
			var out := [to]
			while i >= 0:
				out.push_front(_nodes[i])
				i = back[i]
			return out
		for l in _links[i]:
			if l[2] in shut or best[i] + l[1] >= best[l[0]]: continue
			best[l[0]] = best[i] + l[1]
			back[l[0]] = i
	return []


## A clear piece of rock near a point, for whoever is hauled up again.
static func firm(zone: Zone, p: Vector2) -> Vector2:
	_ready_(zone)
	var out := _nodes[0]
	for q in _nodes: if q.distance_to(p) < out.distance_to(p): out = q
	return out

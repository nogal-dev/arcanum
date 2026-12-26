class_name Heights
## Heights inside one zone (v0.68): each square has a level (0 to 3); ramps and stairs join a level to the one above.
## The zone's map carries them as "heights": {"w", "h", "cells": [...], "open": "0101...", "ramps": [[x, y, dx, dy], ...]}
## in squares of TILE game units (convert.py writes them from the Cartographer's 'el' and 'ck'): "open" marks a high
## square whose edge is a step or a slope (walked), every other edge is a cliff; a ramp square (stairs, a ramp, a ladder)
## is a way up along its line (dx, dy is the way it goes up). "diag" (v0.68.1) holds the half squares the Cartographer
## draws on the corners of round terraces: "x,y" -> [corner, level], the corner (0 NW, 1 NE, 2 SE, 3 SW) whose triangle
## is down at that level, so the edge you meet is the diagonal line you see. Rules and numbers in HeightData:
##  - walking: up a cliff never; down one, only by pushing on at the edge for a moment, or by dashing over it;
##  - creatures never walk off an edge, but a push can throw them over (and they find their way round by the ramps);
##  - a fall hurts by the levels fallen; magic flies over every cliff; higher ground hits harder and reaches farther.
## The capital's hill is round (v0.112), so its zones give no squares but circles: {"w", "h", "c": [x, y], "rings": [r, ...],
## "ways": [[x, y, x, y, wide], ...]}, in game units: a level more inside each ring, and stairs at any angle, from foot to top.
## You slide along a round wall; where it has a parapet, the parapet itself (a low solid) keeps you from jumping.
## A pit or a hill of any shape (the quarry, v0.115) gives its outlines: {"w", "h", "top": level, "cuts": [{"pts": [x, y, ...],
## "wall": how much ground its drawn face takes up, below the lip}, ...], "ways": as above, "links": "..."}: a level less inside each
## cut. From above you stop at the lip; from below, at the foot of the face; and whoever goes over slides down it to the foot.
## A hill is the same the other way round ("up": a level more inside), and may be a cliff only along its first edges ("hard": how
## many): the rest of its outline is a gentle side you walk up and down without noticing (the marsh's, v0.122).
## A mountain (the Galecrag, v0.141) says the height of each of its outlines ("lv", the last one a point is in counts), how much ground
## each stretch's wall takes up ("walls", 0 where nobody gets to it), and which is the drop ("void"): nobody stands there, and whoever
## goes over falls through the cloud (world/peaks.gd). A way over the drop is a bridge: along it you are as high as its nearer end.
## links (tools/carto/reach.py): for each square, whether a creature can walk to the one on its right (1) and below it (2).

const TILE := 48.0
## The level of the drop.
const VOID := -1


static func has(zone: Zone) -> bool: return zone != null and zone.map.get("heights") != null


static func _cell(zone: Zone, p: Vector2) -> Vector2i:
	var h: Dictionary = zone.map.heights
	return Vector2i(clampi(int(p.x / TILE), 0, int(h.w) - 1), clampi(int(p.y / TILE), 0, int(h.h) - 1))


static func _lv(zone: Zone, c: Vector2i) -> int:
	var h: Dictionary = zone.map.heights
	return int(h.cells[c.y * int(h.w) + c.x])


## The ramps of a zone by square, built once: Vector2i -> the way up.
static func _ramps(zone: Zone) -> Dictionary:
	var h: Dictionary = zone.map.heights
	if not h.has("_by"):
		var by := {}
		for r in h.get("ramps", []): by[Vector2i(int(r[0]), int(r[1]))] = Vector2i(int(r[2]), int(r[3]))
		h._by = by
	return h._by


static func round_(zone: Zone) -> bool: return zone.map.heights.has("rings")
static func cut_(zone: Zone) -> bool: return zone.map.heights.has("cuts")
## Its stairs and ramps are lines at any angle, not squares.
static func free_(zone: Zone) -> bool: return zone.map.heights.has("ways")


## The outlines of a pit, ready to use, built once: polys, walls, edges ([a, b, inward, which cut]), and which edges are
## near each square.
const NEAR := 110.0
static func _outlines(zone: Zone) -> Dictionary:
	var h: Dictionary = zone.map.heights
	if h.has("_cuts"): return h._cuts
	var o := {"up": [], "soft": false, "polys": [], "walls": [], "edges": [], "near": {}, "lv": {}, "sets": [], "ways": {}}
	for c in h.cuts:
		var q := PackedVector2Array()
		for i in range(0, c.pts.size(), 2): q.append(Vector2(c.pts[i], c.pts[i + 1]))
		var k: int = o.polys.size()
		o.polys.append(q)
		o.walls.append(float(c.wall))
		o.up.append(c.get("up", false))
		o.sets.append(int(c.lv) if c.has("lv") else null)
		if c.get("void", false): continue
		var walls: Array = c.get("walls", [])
		var hard := int(c.get("hard", q.size()))
		if hard < q.size(): o.soft = true
		var side := -1.0 if Geometry2D.is_polygon_clockwise(q) else 1.0
		for i in q.size():
			var a := q[i]
			var b := q[(i + 1) % q.size()]
			if a.is_equal_approx(b): continue
			var n := (b - a).normalized().orthogonal() * side
			var mid := (a + b) / 2
			if Geometry2D.is_point_in_polygon(mid + n * 2, q) == o.up[k]: n = -n      # (toward the low side)
			var wall: float = float(c.wall) if walls.is_empty() else float(walls[i])
			if not walls.is_empty() and wall <= 0: continue
			var far := NEAR + maxf(0, wall - 60)
			var e: int = o.edges.size()
			if i < hard: o.edges.append([a, b, n, k, wall])
			var box := Rect2(a, Vector2.ZERO).expand(b).grow(far)
			for y in range(int(box.position.y / TILE), int(box.end.y / TILE) + 1):
				for x in range(int(box.position.x / TILE), int(box.end.x / TILE) + 1):
					var m := Vector2(x + .5, y + .5) * TILE
					if m.distance_to(Geometry2D.get_closest_point_to_segment(m, a, b)) > far + TILE * .71: continue
					var s := Vector2i(x, y)
					if not o.near.has(s): o.near[s] = PackedInt32Array()
					if i < hard: o.near[s].append(e)
	h._cuts = o
	return o


static func _cut_lv(zone: Zone, p: Vector2) -> int:
	var o := _outlines(zone)
	var s := Vector2i(floori(p.x / TILE), floori(p.y / TILE))
	var far: bool = not o.near.has(s)      # (away from every edge, the whole square is on one level)
	if far and o.lv.has(s): return o.lv[s]
	var n := int(zone.map.heights.top)
	for i in o.polys.size():
		if not Geometry2D.is_point_in_polygon(p, o.polys[i]): continue
		if o.sets[i] != null: n = o.sets[i]
		else: n += 1 if o.up[i] else -1
	if far: o.lv[s] = n
	return n


## From a to b, is it only by a hill's gentle side that the level changes?
static func gentle(zone: Zone, a: Vector2, b: Vector2) -> bool:
	if not has(zone) or not cut_(zone): return false
	var o := _outlines(zone)
	if not o.soft: return false
	for p in [a, b]:
		for i in o.near.get(Vector2i(floori(p.x / TILE), floori(p.y / TILE)), []):
			if Geometry2D.segment_intersects_segment(a, b, o.edges[i][0], o.edges[i][1]) != null: return false
	return true


## Which stairs of a round hill this point is on, their foot and head included; -1 if none.
static func way_at(zone: Zone, p: Vector2) -> int:
	var ways: Array = zone.map.heights.get("ways", [])
	for i in ways.size():
		var q: Array = ways[i]
		var foot := Vector2(q[0], q[1])
		var up := (Vector2(q[2], q[3]) - foot)
		var u := (p - foot).dot(up.normalized())
		if u > -TILE and u < up.length() + TILE * 1.5 and absf((p - foot).cross(up.normalized())) < float(q[4]) / 2: return i
	return -1


## The level under a point; 0 in a zone without heights. In a half square, the corner triangle is the lower level.
static func level(zone: Zone, p: Vector2) -> float:
	if not has(zone): return 0.0
	var n := _lv_at(zone, p)
	if n == VOID and bridge_at(zone, p) >= 0: return float(roundf(along(zone, p)))
	return float(n)


## The bridge over the drop that is under a point, or -1.
static func bridge_at(zone: Zone, p: Vector2) -> int: return way_at(zone, p) if _lv_at(zone, p) == VOID else -1


## Is there nothing under this point?
static func in_void(zone: Zone, p: Vector2) -> bool:
	return has(zone) and cut_(zone) and _cut_lv(zone, p) == VOID and way_at(zone, p) < 0


## How high a point is with the slope of its stairs or bridge counted in: 2.4 is almost halfway up from the second height.
static func along(zone: Zone, p: Vector2) -> float:
	if not has(zone): return 0.0
	var i := way_at(zone, p) if free_(zone) else -1
	if i < 0: return float(_lv_at(zone, p))
	var q: Array = zone.map.heights.ways[i]
	var foot := Vector2(q[0], q[1])
	var head := Vector2(q[2], q[3])
	var up := foot.direction_to(head)
	if not zone.map.heights.has("_ends"): zone.map.heights["_ends"] = {}
	var ends: Dictionary = zone.map.heights["_ends"]
	if not ends.has(i): ends[i] = [float(_lv_at(zone, foot - up * 12)), float(_lv_at(zone, head + up * 12))]
	return lerpf(ends[i][0], ends[i][1], clampf((p - foot).dot(up) / foot.distance_to(head), 0, 1))


static func _lv_at(zone: Zone, p: Vector2) -> int:
	# (the Drowned Archive's water, rafts and ice have levels of their own, v0.91)
	if Archive.on(zone): return Archive.lv(zone, p)
	if round_(zone):
		var h: Dictionary = zone.map.heights
		var d := p.distance_to(Vector2(h.c[0], h.c[1]))
		var n := 0
		for R in h.rings: if d < float(R): n += 1
		return n
	if cut_(zone): return _cut_lv(zone, p)
	var c := _cell(zone, p)
	var dg = _diag(zone).get(c)
	if dg != null and in_corner(p / TILE - Vector2(c), int(dg[0])): return int(dg[1])
	return _lv(zone, c)


## Is the point u (0..1 inside a square) in the triangle of corner k (0 NW, 1 NE, 2 SE, 3 SW)?
static func in_corner(u: Vector2, k: int) -> bool:
	match k:
		0: return u.x + u.y < 1
		1: return u.y < u.x
		2: return u.x + u.y > 1
		_: return u.x < u.y


static func _diag(zone: Zone) -> Dictionary:
	var h: Dictionary = zone.map.heights
	if not h.has("_dg"):
		var by := {}
		for k in h.get("diag", {}):
			var xy: PackedStringArray = k.split(",")
			by[Vector2i(int(xy[0]), int(xy[1]))] = h.diag[k]
		h._dg = by
	return h._dg


## Is this high square's edge walked (a step or a slope) rather than a cliff?
static func _open(zone: Zone, c: Vector2i) -> bool:
	var o: String = zone.map.heights.get("open", "")
	var i := c.y * int(zone.map.heights.w) + c.x
	return i < o.length() and o[i] == "1"


## Going from a to b (one step): 0 if you may walk it, -1 if a cliff stops you, or how many levels you would fall.
static func step(zone: Zone, a: Vector2, b: Vector2) -> int:
	if not has(zone): return 0
	var ca := _cell(zone, a)
	var cb := _cell(zone, b)
	var la := _lv_at(zone, a)
	var lb := _lv_at(zone, b)
	if lb == la: return 0
	if free_(zone):
		if gentle(zone, a, b): return 0
		var way := way_at(zone, a)
		return 0 if way >= 0 and way == way_at(zone, b) else -1 if lb > la else la - lb
	# a step or a slope is walked, up or down (the high side's square says which)
	if _open(zone, ca if la > lb else cb): return 0
	if ca == cb: return -1 if lb > la else la - lb
	# stairs, ramps, ladders: a way up and down along their line
	var R := _ramps(zone)
	var axis := cb - ca
	for c in [ca, cb]:
		if R.has(c) and (R[c] == axis or R[c] == -axis): return 0
	return -1 if lb > la else la - lb


## How far the velocity v may take a body at p this frame: each axis that would cross a cliff is stopped. drop is
## whether this body may go over an edge now (pushing long enough, dashing, or thrown). Returns [velocity, levels fallen].
static func gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, drop: bool) -> Array:
	if not has(zone): return [v, 0]
	if cut_(zone): return _cut_gate(zone, p, v, dt, r, drop)      # (standing still too: you may be on a face)
	if v == Vector2.ZERO: return [v, 0]
	if round_(zone): return _round_gate(zone, p, v, dt, r, drop)
	var out := v
	var fall := 0
	for axis in [0, 1]:
		var d := Vector2(v.x, 0) if axis == 0 else Vector2(0, v.y)
		if d == Vector2.ZERO: continue
		# look a body's radius ahead, so it stops at the edge rather than half over it
		var ahead := p + d * dt + d.normalized() * r
		var s := step(zone, p, ahead)
		if s == 0: continue
		if s > 0 and drop:
			fall = maxi(fall, s)
			continue
		if axis == 0: out.x = 0
		else: out.y = 0
	return [out, fall]


## The same on a round hill: only what goes in or out through a ring is stopped, so you slide along its wall.
static func _round_gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, drop: bool) -> Array:
	var h: Dictionary = zone.map.heights
	var c := Vector2(h.c[0], h.c[1])
	var out := p.direction_to(c) * -1
	var d := p.distance_to(c)
	var fall := 0
	for ring in h.rings:
		var R := float(ring)
		var vn := v.dot(out)
		if absf(d - R) > r + absf(vn) * dt + 1 or (d < R) != (vn > 0) or vn == 0: continue
		if way_at(zone, c + out * R) >= 0: continue
		if d < R:
			if d + vn * dt + r <= R: continue
			if drop:
				fall = 1
				continue
			v -= out * (vn - maxf(0, (R - r - d) / dt))
		elif d + vn * dt - r < R: v -= out * (vn + maxf(0, (d - r - R) / dt))
	return [v, fall]


## The same along an outline of any shape. Over the lip, a body slides down the face to its foot (HeightData.SLIDE), so nobody
## stands on a wall; and nobody goes over where there is nowhere to land (a boulder at the foot, water).
static func _cut_gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, drop: bool) -> Array:
	var o := _outlines(zone)
	var near = o.near.get(Vector2i(floori(p.x / TILE), floori(p.y / TILE)))
	if near == null or way_at(zone, p) >= 0: return [v, 0]
	var inside := {}
	var fall := 0
	for i in near:
		var e: Array = o.edges[i]
		var k: int = e[3]
		var q := Geometry2D.get_closest_point_to_segment(p, e[0], e[1])
		var d := p.distance_to(q)
		var stop: float = e[4] + r * .5
		if d > stop + r + v.length() * dt or way_at(zone, q) >= 0: continue
		if not inside.has(k): inside[k] = Geometry2D.is_point_in_polygon(p, o.polys[k]) != o.up[k]      # (on the low side)
		if inside[k]:
			var n: Vector2 = (p - q) / d if d > .5 else e[2]
			var vn := -v.dot(n)
			if d < stop - 3: v += n * maxf(0, HeightData.SLIDE + vn)
			elif d - vn * dt < stop: v += n * (vn - maxf(0, (d - stop) / dt))
		else:
			var n: Vector2 = (q - p) / d if d > .5 else e[2]
			var vn := v.dot(n)
			if vn <= 0 or d - vn * dt >= r: continue
			# (nobody goes over into the drop but whoever can fall into it: Peaks)
			if drop and (Peaks.may_fall if in_void(zone, q + n * 8) else not zone.bad_step(q + n * (stop + 4), r * .8)):
				fall = 1
				continue
			v -= n * (vn - maxf(0, (d - r) / dt))
	return [v, fall]


## Is there an edge you could jump from just ahead of p, the way you are going? (For the push-and-hold.)
static func at_edge(zone: Zone, p: Vector2, dir: Vector2, r: float) -> bool:
	if not has(zone) or dir == Vector2.ZERO: return false
	return step(zone, p, p + dir.normalized() * (r + 6)) > 0


## Damage of a fall of n levels for a body with this much maximum health.
static func fall_damage(n: int, max_hp: float) -> float:
	return float(HeightData.FALL[clampi(n, 0, HeightData.FALL.size() - 1)]) * max_hp


## How much harder a blow from level a lands on level b.
static func adv(a: float, b: float) -> float:
	return 1.0 + HeightData.DMG * clampf(floorf(a - b), 0, HeightData.MAX_DIFF)


## Extra reach of a spell cast from p toward the aim point t (share, added to the spell's range).
static func reach(zone: Zone, p: Vector2, t: Vector2) -> float:
	if not has(zone): return 0.0
	return HeightData.RANGE * clampf(floorf(level(zone, p) - level(zone, t)), 0, HeightData.MAX_DIFF)


## The way round for creatures: a map of how many squares each square is from the player's, walking only where the
## rules let a creature walk (ramps, same level). Built again when the player moves to another square.
static var _flow := {}
static var _flow_from := Vector2i(-1, -1)
static var _flow_zone: Zone = null

static func toward_player(zone: Zone, e: Vector2) -> Vector2:
	var P := Run.P
	if not has(zone) or P == null: return Vector2.ZERO
	if zone.map.heights.has("links"): return _linked(zone, e, P.position)
	var pc := _cell(zone, P.position)
	if pc != _flow_from or _flow_zone != zone: _build(zone, pc)
	var c := _cell(zone, e)
	if not _flow.has(c): return Vector2.ZERO
	var best := c
	var bd: int = _flow[c]
	# straight steps only: a diagonal could cut the corner of a cliff
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n: Vector2i = c + d
		if _flow.has(n) and _flow[n] < bd:
			best = n
			bd = _flow[n]
	if best == c: return Vector2.ZERO
	return ((Vector2(best) + Vector2(.5, .5)) * TILE - e).normalized()


## The same in a zone that says which squares join (links): far bigger zones, worked out a part at a time, a few thousand
## squares a frame, while creatures go on by the last one.
const FLOW_FAR := 90
const FLOW_STEP := 2500
static var _dist := PackedInt32Array()
static var _next := PackedInt32Array()
static var _queue := PackedInt32Array()
static var _done := 0
static var _frame := -1

static func _linked(zone: Zone, e: Vector2, to: Vector2) -> Vector2:
	var h: Dictionary = zone.map.heights
	var W := int(h.w)
	if _flow_zone != zone:
		_flow_zone = zone
		_flow_from = Vector2i(-1, -1)
		_dist = PackedInt32Array()
		_queue = PackedInt32Array()
	if _frame != Engine.get_physics_frames():
		_frame = Engine.get_physics_frames()
		if _queue.is_empty():
			var c := _joined_square(zone, _own_square(zone, to), to, W, int(h.h))
			if c != _flow_from:
				_flow_from = c
				_next.resize(W * int(h.h))
				_next.fill(-1)
				_next[c.y * W + c.x] = 0
				_queue = PackedInt32Array([c.y * W + c.x])
				_done = 0
		if not _queue.is_empty(): _spread(h.links.to_utf8_buffer() if not h.has("_links") else h._links, h, W)
	if _dist.is_empty(): return Vector2.ZERO
	var c := _own_square(zone, e)
	var best := c
	var bd := _dist[c.y * W + c.x]
	if bd < 0: return _beside(zone, e, W, int(h.h))
	if bd == 0: return Vector2.ZERO
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n: Vector2i = c + d
		if n.x < 0 or n.y < 0 or n.x >= W or n.y >= int(h.h): continue
		var a := c if d.x + d.y > 0 else n
		if (int(h._links[a.y * W + a.x]) - 48) & (1 if d.x != 0 else 2) == 0: continue
		var nd := _dist[n.y * W + n.x]
		if nd >= 0 and nd < bd:
			best = n
			bd = nd
	# (first to the middle of its own square, if it stands in another on whose middle there is a different level)
	if best == c and c == _cell(zone, e): return Vector2.ZERO
	return ((Vector2(best) + Vector2(.5, .5)) * TILE - e).normalized()


## A square that something half fills joins none, and nobody could get to you there: the nearest one that does, on your level.
static func _joined_square(zone: Zone, c: Vector2i, p: Vector2, W: int, H: int) -> Vector2i:
	var L: PackedByteArray = zone.map.heights._links if zone.map.heights.has("_links") else zone.map.heights.links.to_utf8_buffer()
	zone.map.heights._links = L
	var joins := func(x: int, y: int) -> bool: return L[y * W + x] > 48 or (x > 0 and (L[y * W + x - 1] - 48) & 1) or (y > 0 and (L[(y - 1) * W + x] - 48) & 2)
	if joins.call(c.x, c.y): return c
	var best := c
	var near := INF
	var lv := _lv_at(zone, p)
	for y in range(maxi(0, c.y - 2), mini(H, c.y + 3)):
		for x in range(maxi(0, c.x - 2), mini(W, c.x + 3)):
			var m := Vector2(x + .5, y + .5) * TILE
			if m.distance_to(p) >= near or not joins.call(x, y) or _lv_at(zone, m) != lv: continue
			near = m.distance_to(p)
			best = Vector2i(x, y)
	return best


## From a square half taken up by something, which joins none: to the nearest one by it from which there is a way.
static func _beside(zone: Zone, e: Vector2, W: int, H: int) -> Vector2:
	var c := _cell(zone, e)
	var lv := _lv_at(zone, e)
	var to := e
	var near := INF
	for y in range(maxi(0, c.y - 2), mini(H, c.y + 3)):
		for x in range(maxi(0, c.x - 2), mini(W, c.x + 3)):
			var m := Vector2(x + .5, y + .5) * TILE
			if _dist[y * W + x] < 0 or m.distance_to(e) >= near or _lv_at(zone, m) != lv: continue
			near = m.distance_to(e)
			to = m
	return e.direction_to(to)


static func _spread(links: PackedByteArray, h: Dictionary, W: int) -> void:
	h._links = links
	var all := links.size()
	var n := 0
	while _done < _queue.size() and n < FLOW_STEP:
		var c := _queue[_done]
		_done += 1
		n += 1
		var d := _next[c] + 1
		if d > FLOW_FAR: continue
		var l := links[c] - 48
		if l & 1 and _next[c + 1] < 0:
			_next[c + 1] = d
			_queue.append(c + 1)
		if l & 2 and _next[c + W] < 0:
			_next[c + W] = d
			_queue.append(c + W)
		if c % W > 0 and links[c - 1] - 48 & 1 and _next[c - 1] < 0:
			_next[c - 1] = d
			_queue.append(c - 1)
		if c >= W and links[c - W] - 48 & 2 and _next[c - W] < 0:
			_next[c - W] = d
			_queue.append(c - W)
	if _done >= _queue.size():
		_dist = _next.duplicate()
		_queue = PackedInt32Array()


## The square a body counts as standing on: its own, or, by a wall, the nearest whose middle is on its level.
static func _own_square(zone: Zone, p: Vector2) -> Vector2i:
	var c := _cell(zone, p)
	var lv := _lv_at(zone, p)
	if _lv_at(zone, (Vector2(c) + Vector2(.5, .5)) * TILE) == lv: return c
	var best := c
	var bd := INF
	for y in range(-1, 2):
		for x in range(-1, 2):
			var m := (Vector2(c + Vector2i(x, y)) + Vector2(.5, .5)) * TILE
			if m.distance_to(p) < bd and _lv_at(zone, m) == lv:
				best = c + Vector2i(x, y)
				bd = m.distance_to(p)
	return best.clamp(Vector2i.ZERO, Vector2i(int(zone.map.heights.w) - 1, int(zone.map.heights.h) - 1))


static func _build(zone: Zone, from: Vector2i) -> void:
	_flow = {from: 0}
	_flow_from = from
	_flow_zone = zone
	var h: Dictionary = zone.map.heights
	var W := int(h.w)
	var H := int(h.h)
	var q := [from]
	var i := 0
	while i < q.size():
		var c: Vector2i = q[i]
		i += 1
		var dc: int = _flow[c]
		if dc > 80: continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= W or n.y >= H or _flow.has(n): continue
			# walked from n toward c: allowed only where a creature may walk (no cliffs, no jumping down)
			if step(zone, (Vector2(n) + Vector2(.5, .5)) * TILE, (Vector2(c) + Vector2(.5, .5)) * TILE) != 0: continue
			_flow[n] = dc + 1
			q.append(n)

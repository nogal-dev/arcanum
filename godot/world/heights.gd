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

const TILE := 48.0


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
	return float(_lv_at(zone, p))


static func _lv_at(zone: Zone, p: Vector2) -> int:
	# (the Drowned Archive's water, rafts and ice have levels of their own, v0.91)
	if Archive.on(zone): return Archive.lv(zone, p)
	if round_(zone):
		var h: Dictionary = zone.map.heights
		var d := p.distance_to(Vector2(h.c[0], h.c[1]))
		var n := 0
		for R in h.rings: if d < float(R): n += 1
		return n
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
	if round_(zone):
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
	if not has(zone) or v == Vector2.ZERO: return [v, 0]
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

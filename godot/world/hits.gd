class_name Hits
## Where blows land (v0.153, docs/golpes.md). What a creature stands on (its circle, r) and where it can be hit are two things: the second is
## its drawing, posture by posture: body, head, arms, claws; not smoke or light, nor a weapon in the hand. Each picture has its handful of
## circles (assets/hits.json, measured by tools/carto/hits.py), and whoever draws a creature says as it does so where each picture of it went
## (`lay`), so the two can't come apart. Who has none (the plain round ones, for now) is hit in its circle, as ever.
## You have one shape, whatever you are doing and whatever your race: hat and shoulders, a little inside their edge. So do your companions.

## Off, all is hit in its old circle (parity with the browser, which knows no other).
static var on := true
## Painted over everything (the F1 panel).
static var show := false

const YOU := [[0.0, 0.0, 12.0], [-8.0, 5.0, 8.5], [0.0, 5.0, 8.5], [8.0, 5.0, 8.5]]
const OLD_YOU := 4.0          # (what enemy orbs were given for free, before)

static var _table := {}
static var _of := {}          # the same, by picture
static var _now: Enemy = null
static var _from := Vector2.ZERO
static var _laid: Array = []


static func table() -> Dictionary:
	if _table.is_empty(): _table = JSON.parse_string(FileAccess.get_file_as_string("res://assets/hits.json"))
	return _table


# ---------------------------------------------------------------- while it is drawn

## This creature is being drawn from here on; `from`: where its middle is in what is drawn.
static func begin(e: Enemy, from := Vector2.ZERO) -> void:
	_now = e
	_from = from
	_laid = []


static func end() -> void:
	if _now == null: return
	_now.hits = _laid
	_now.hits_out = 0.0
	for q in _laid: _now.hits_out = maxf(_now.hits_out, q[0].length() + q[1])
	_now = null


## A picture of it goes here: p, its turn, its size (in units for each of its pixels), and the pixel of it that falls on p (its middle).
static func lay(t: Texture2D, p: Vector2, turn: float, k: Vector2, origin := Vector2.INF) -> void:
	if _now == null: return
	if not _of.has(t): _of[t] = table().get(t.resource_path.trim_prefix("res://assets/").get_basename())
	var mine = _of[t]
	if mine == null: return
	if origin == Vector2.INF: origin = t.get_size() / 2
	var big := (absf(k.x) + absf(k.y)) / 2
	for c in mine: _laid.append([p + ((Vector2(c[0], c[1]) - origin) * k).rotated(turn) - _from, c[2] * big])


## The same for what is drawn line by line: a round part, and a limb along its points.
static func round_(p: Vector2, r: float) -> void:
	if _now != null: _laid.append([p - _from, r])
static func limb(pts: PackedVector2Array, half: float) -> void:
	if _now == null: return
	for i in pts.size() - 1:
		var n := maxi(1, ceili(pts[i].distance_to(pts[i + 1]) / half))
		for j in n: _laid.append([pts[i].lerp(pts[i + 1], float(j) / n) - _from, half])
	_laid.append([pts[-1] - _from, half])


# ---------------------------------------------------------------- creatures

static func shaped(e: Enemy) -> bool: return on and not e.hits.is_empty()


## How far a point is from its edge; less than nothing, inside.
static func away(e: Enemy, p: Vector2) -> float:
	var d := p - e.position
	if not shaped(e): return d.length() - e.r
	var best := INF
	for q in e.hits: best = minf(best, d.distance_to(q[0]) - q[1])
	return best


## Does something round, of this size, touch it?
static func touch(e: Enemy, x: float, y: float, r: float) -> bool:
	if e.sunk: return false
	if not shaped(e): return Vector2(e.x - x, e.y - y).length() < r + e.r
	var d := Vector2(x, y) - e.position
	if d.length() > e.hits_out + r: return false
	return e.hits.any(func(q): return d.distance_to(q[0]) < r + q[1])


## Does a line this wide (half) go through it? How far along it first does, or -1.
static func along(e: Enemy, x: float, y: float, x2: float, y2: float, half: float) -> float:
	if e.sunk: return -1.0
	if not shaped(e): return Run.on_segment(e.x, e.y, x, y, x2, y2, half + e.r)
	return _along(e.hits, e.hits_out, e.position, x, y, x2, y2, half)


static func _along(parts: Array, out: float, at: Vector2, x: float, y: float, x2: float, y2: float, half: float) -> float:
	if Geometry2D.get_closest_point_to_segment(at, Vector2(x, y), Vector2(x2, y2)).distance_to(at) > out + half: return -1.0
	var best := -1.0
	for q in parts:
		var s := Run.on_segment(at.x + q[0].x, at.y + q[0].y, x, y, x2, y2, half + q[1])
		if s >= 0 and (best < 0 or s < best): best = s
	return best


## Does a front, going along `way` and this wide (half), run over it?
static func front(e: Enemy, x: float, y: float, way: Vector2, deep: float, half: float) -> bool:
	return not e.sunk and _front(e.hits if shaped(e) else [[Vector2.ZERO, e.r]], e.position, Vector2(x, y), way, deep, half)


static func _front(parts: Array, at: Vector2, p: Vector2, way: Vector2, deep: float, half: float) -> bool:
	return parts.any(func(q):
		var d: Vector2 = at + q[0] - p
		return absf(d.dot(way)) < deep + q[1] and absf(d.cross(way)) < half + q[1])


## The middle of the part of it that is nearest: where what struck it there bursts.
static func struck(e: Enemy, p: Vector2) -> Vector2:
	if not shaped(e): return e.position
	var best := INF
	var at := Vector2.ZERO
	for q in e.hits:
		var d: float = (p - e.position).distance_to(q[0]) - q[1]
		if d < best:
			best = d
			at = q[0]
	return e.position + at


# ---------------------------------------------------------------- you, and who is with you

static func _turned(a: float) -> Array: return YOU.map(func(q): return [Vector2(q[0], q[1]).rotated(a), q[2]])
static func yours() -> Array: return _turned(Run.P.facing()) if on else [[Vector2.ZERO, Run.P.r]]
static func theirs(m: Mate) -> Array: return _turned(m.look + PI / 2) if on and m.kind != "cart" else [[Vector2.ZERO, m.r]]


static func you_away(x: float, y: float) -> float: return _away(yours(), Run.P.position, Vector2(x, y))
static func you_touch(x: float, y: float, r: float, orb := false) -> bool: return you_away(x, y) < r + (OLD_YOU if orb and not on else 0.0)
static func you_along(x: float, y: float, x2: float, y2: float, half: float) -> float: return _along(yours(), 22.0, Run.P.position, x, y, x2, y2, half)
static func you_front(x: float, y: float, way: Vector2, deep: float, half: float) -> bool: return _front(yours(), Run.P.position, Vector2(x, y), way, deep, half)

static func mate_touch(m: Mate, p: Vector2, r: float, orb := false) -> bool: return _away(theirs(m), m.position, p) < r + (OLD_YOU if orb and (not on or m.kind == "cart") else 0.0)
static func mate_along(m: Mate, a: Vector2, b: Vector2, half: float) -> float: return _along(theirs(m), maxf(22.0, m.r), m.position, a.x, a.y, b.x, b.y, half)
static func mate_front(m: Mate, x: float, y: float, way: Vector2, deep: float, half: float) -> bool: return _front(theirs(m), m.position, Vector2(x, y), way, deep, half)


static func _away(parts: Array, at: Vector2, p: Vector2) -> float:
	var best := INF
	for q in parts: best = minf(best, (p - at).distance_to(q[0]) - q[1])
	return best


# ---------------------------------------------------------------- to see it

## Over everything, while it is wanted: where each can be hit, what they stand on, and how big what flies is.
class Paint extends Node2D:
	func _init() -> void: z_index = 60

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if not Hits.show or Run.P == null: return
		for e: Enemy in Run.E:
			if e.hp <= 0: continue
			_one(e.position, e.hits if Hits.shaped(e) else [[Vector2.ZERO, e.r]], Color(1, .2, .15) if Hits.shaped(e) else Color(1, .65, .1), e.r)
		_one(Run.P.position, Hits.yours(), Color(.2, .8, 1), Run.P.r)
		for m in Mates.list: _one(m.position, Hits.theirs(m), Color(.35, 1, .5), m.r)
		for p in Run.PR: draw_circle(Vector2(p.x, p.y), p.r, Color(.5, .9, 1, .5) if p.team == "player" else Color(1, .3, .6, .5))

	func _one(at: Vector2, parts: Array, c: Color, r: float) -> void:
		for q in parts: draw_circle(at + q[0], q[1], Color(c, .3))
		draw_arc(at, r, 0, TAU, 32, Color(1, 1, 1, .7), 1.2, true)

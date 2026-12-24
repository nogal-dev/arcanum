class_name Storeys
## Houses whose floors stand one over the other in the same map (docs/pisos.md): no loading, you walk up the stairs.
## Everybody has a storey (Body.storey; 0 is the ground and the street) and only touches what is on it. What stands on
## the ground floor is the zone's as ever; each floor above brings its picture, what is solid on it and its doors, from
## the house's entry in the zone's file (floors, stairs, solids by storey). An open floor is a terrace: seen from the
## street like any roof, and walked on by whoever is up there.

const SLOW := .82          # climbing, beside walking
const HOP := .24           # seconds over a parapet
const PARAPET := 10.6      # its width
const DOWN := 6            # where a floor that covers you is drawn (a roof), over everyone
const UNDER := -3          # and where the one you stand on is
const BELOW := -5          # and those who are under it
const VEIL := .3           # how dark the street gets while you are upstairs, indoors

static var houses: Array = []
static var stairs: Array = []
static var view: View
## Is the creature way() was last asked about already at the mouth of its stair? (Then it goes straight, without feeling its way.)
static var close := false


static func on() -> bool: return not houses.is_empty()
## The physics layers of a storey: what stops walking on it, and what stops magic too.
static func walk(s: int) -> int: return Zone.L_WALK if s <= 0 else 16 << ((s - 1) * 2)
static func magic(s: int) -> int: return Zone.L_MAGIC if s <= 0 else 32 << ((s - 1) * 2)


static func lay(zone: Zone) -> void:
	houses = zone.map.get("houses", []).filter(func(h): return h.has("floors"))
	stairs = []
	view = null
	if not on(): return
	for h in houses:
		for s in h.stairs:
			var up := Vector2(s.up[0], s.up[1])
			var box := Rect2(s.x, s.y, s.w, s.h)
			var long := absf(box.size.dot(up))
			stairs.append({"foot": box.get_center() - up * long / 2, "up": up, "long": long, "half": absf(box.size.dot(up.orthogonal())) / 2, "lo": int(s.lo), "hi": int(s.hi), "box": box, "house": h})
		for k in h.solids:
			for tall in [true, false]:
				var b := StaticBody2D.new()
				b.collision_layer = walk(int(k)) | (magic(int(k)) if tall else 0)
				b.collision_mask = 0
				for r in h.solids[k].rects:
					if (int(r[4]) == Zone.TALL) != tall: continue
					var rs := RectangleShape2D.new()
					rs.size = Vector2(r[2], r[3])
					_shape(b, rs, Vector2(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0))
				for c in h.solids[k].circles:
					if (int(c[3]) == Zone.TALL) != tall: continue
					var cs := CircleShape2D.new()
					cs.radius = c[2]
					_shape(b, cs, Vector2(c[0], c[1]))
				zone.add_child(b)
	view = View.new()
	view.name = "Storeys"
	zone.add_child(view)


static func _shape(b: StaticBody2D, s: Shape2D, at: Vector2) -> void:
	var c := CollisionShape2D.new()
	c.shape = s
	c.position = at
	b.add_child(c)


static func _in(list: Array, p: Vector2, pad := 0.0) -> bool:
	for q in list:
		if p.x >= q[0] - pad and p.y >= q[1] - pad and p.x < q[0] + q[2] + pad and p.y < q[1] + q[3] + pad: return true
	return false


## The floor of storey s at p, or {} where there is none (the street, a stairwell). pad: how far past its edge still counts.
static func floor_at(p: Vector2, s: int, pad := 0.0) -> Dictionary:
	if s <= 0: return {}
	for h in houses:
		for f in h.floors:
			if int(f.lv) == s and _in(f.area, p, pad) and not _in(f.holes, p): return f
	return {}


## The storey you would be on at p coming from storey s: that one if it has a floor there, or the first one below.
static func under(p: Vector2, s: int, pad := 0.0) -> int:
	if not on(): return 0
	while s > 0 and floor_at(p, s, pad).is_empty(): s -= 1
	return s


## Whose storey a question about the world means when nobody says: yours, or what lies under it at p.
static func here(p: Vector2, s := -1, pad := 0.0) -> int: return under(p, s if s >= 0 else (Run.P.storey if Run.P != null else 0), pad) if on() else 0


## Can magic cast on storey s reach b? It flies on over the street, and falls on whoever is down there; never up.
static func reaches(s: int, b: Body) -> bool:
	if not on(): return true
	if not b.stair.is_empty() and s in [b.stair.lo, b.stair.hi]: return true
	return b.storey == under(b.position, s)


## Two bodies who can see and touch each other: on the same storey, on a stair of it, or out in the open below.
static func together(a: Body, b: Body) -> bool:
	if not on(): return true
	if not a.stair.is_empty() and reaches(int(a.stair.hi), b): return true
	return reaches(a.storey, b)


static func put(b: Body, s: int, stair := {}) -> void:
	b.storey = s
	b.stair = stair
	# on a stair its own rails hold you: no walls of either floor
	b.collision_mask = walk(s) if stair.is_empty() else 0


# ---- climbing

## Where p is on a stair: how far up from its foot, and how far from its middle line.
static func _along(s: Dictionary, p: Vector2) -> Vector2:
	var d: Vector2 = p - s.foot
	return Vector2(d.dot(s.up), d.dot(s.up.orthogonal()))


## 0 at the foot of the stair you are on, 1 at its top.
static func climb(b: Body) -> float: return clampf(_along(b.stair, b.position).x / b.stair.long, 0, 1) if not b.stair.is_empty() else 0.0


## The velocity v of a body this frame, by the stairs: onto one through its foot or its top, and along it once there.
static func gate(b: Body, v: Vector2, dt: float) -> Vector2:
	if not on() or v == Vector2.ZERO: return v
	if b.stair.is_empty():
		for s in stairs:
			var a := _along(s, b.position)
			var n := _along(s, b.position + v * dt)
			if absf(n.y) > s.half - 4: continue
			if (b.storey == s.lo and a.x < 0 and n.x >= 0 and n.x < s.long) or (b.storey == s.hi and a.x > s.long and n.x <= s.long and n.x > 0):
				put(b, b.storey, s)
				break
		if b.stair.is_empty(): return v
	var up: Vector2 = b.stair.up
	var side := up.orthogonal()
	var at := _along(b.stair, b.position)
	var room := maxf(0, b.stair.half - b.r - 3)
	var to := clampf(at.y + v.dot(side) * dt, -room, room)
	return up * v.dot(up) * SLOW + side * clampf((to - at.y) / dt, -170, 170)


## After moving: off the stair at either end, and down where there is no floor. How many storeys you fell.
static func settle(b: Body) -> int:
	if not on(): return 0
	if not b.stair.is_empty():
		var x := _along(b.stair, b.position).x
		if x < 0: put(b, int(b.stair.lo))
		elif x > b.stair.long: put(b, int(b.stair.hi))
		return 0
	var s := under(b.position, b.storey)
	var fell := b.storey - s
	if fell > 0: put(b, s)
	return fell


## Over the parapet of a terrace, the way you push: where you would land, or null.
static func over(b: Body, dir: Vector2) -> Variant:
	if not on() or b.storey <= 0 or not b.stair.is_empty() or dir == Vector2.ZERO: return null
	var f := floor_at(b.position, b.storey)
	if f.is_empty() or not f.open: return null
	# (straight over the side you are against, not along it)
	var d := Vector2(signf(dir.x), 0) if absf(dir.x) > absf(dir.y) else Vector2(0, signf(dir.y))
	# (a flowerpot or a planter against the parapet is no reason not to)
	for pot in [0.0, 14.0, 24.0]:
		if under(b.position + d * (b.r + PARAPET + 5 + pot), b.storey) == b.storey: continue
		var to: Vector2 = b.position + d * (b.r * 2 + PARAPET + 9 + pot)
		var s := under(to, b.storey)
		return to if s < b.storey and not Run.zone.bad_step(to, b.r, s) else null
	return null


## The way creature e takes to a body on another storey: the nearest stair that goes there, by its mouth.
static func way(e: Body, to: Body) -> Vector2:
	var goal: int = to.storey if to.stair.is_empty() else int(to.stair.hi if e.storey > to.storey else to.stair.lo)
	close = true
	if not e.stair.is_empty(): return e.stair.up * (1 if goal >= int(e.stair.hi) or (not to.stair.is_empty() and climb(to) > climb(e)) else -1)
	close = false
	var best := Vector2.ZERO
	var bd := 1e9
	for s in stairs:
		var rise: bool = s.lo == e.storey
		if not (rise or s.hi == e.storey) or (rise and to.storey < e.storey) or (not rise and to.storey >= e.storey): continue
		var a := _along(s, e.position)
		var mouth: Vector2 = s.foot - s.up * (e.r + 5) if rise else s.foot + s.up * (s.long + e.r + 5)
		var d := e.position.distance_to(mouth)
		if d >= bd: continue
		bd = d
		close = d < 50
		var facing: bool = absf(a.y) < s.half - e.r * .6 and (a.x < 0 if rise else a.x > s.long) and d < 60
		best = (s.up if rise else -s.up) if facing else (mouth - e.position).normalized()
	return best


# ---- what you see

## Are you inside this house, on any of its floors (a terrace is outside)?
static func inside(h: Dictionary) -> bool:
	var P := Run.P
	if P == null: return false
	if not P.stair.is_empty(): return P.stair.house == h and _in(h.under, P.position)
	if P.storey == 0: return _in(h.under, P.position)
	return h.floors.any(func(f): return int(f.lv) == P.storey and not f.open and _in(f.area, P.position))


## How much of floor f shows, 0 to 1.
static func shown(h: Dictionary, f: Dictionary) -> float:
	var P := Run.P
	if P.storey >= int(f.lv): return 1.0
	if not inside(h): return 1.0 if f.open else 0.0
	# half way up its stair the floor above is there, all at once: stopping on a step never leaves it a ghost
	if P.stair.is_empty() or int(P.stair.hi) < int(f.lv): return 0.0
	return 1.0 if climb(P) > (.45 if f.get("a", 0.0) > .5 else .55) else 0.0


## Is this floor under your feet (or about to be), rather than over your head?
static func beneath(h: Dictionary, f: Dictionary) -> bool:
	var P := Run.P
	return P.storey >= int(f.lv) or not f.open or (not P.stair.is_empty() and P.stair.house == h)


## Where to draw whoever stands at p on storey s, who would be drawn at z: under the floor over them, or over their own.
static func z_at(s: int, p: Vector2, z: int, pad := 0.0) -> int:
	for h in houses:
		for f in h.floors:
			if not _in(f.area, p, pad) or _in(f.holes, p): continue
			if s < int(f.lv): return BELOW if f.get("z", DOWN) == UNDER and f.get("a", 0.0) > .02 else z
			if s == int(f.lv): return z if f.z == UNDER else DOWN + 1
	return z


## Can whoever stands at p on storey s be seen from where you are? (The ones on the ground are covered, not hidden.)
static func seen(s: int, p: Vector2) -> bool:
	if not on(): return true
	if s <= 0: return z_at(0, p, 0) != BELOW
	var f := floor_at(p, s)
	return not f.is_empty() and f.get("a", 0.0) > .5


class View extends Node2D:
	var _floors: Array = []
	var _veil: Node2D
	var _dark := 0.0

	func _ready() -> void:
		z_as_relative = false
		for h in Storeys.houses:
			for f in h.floors:
				var s := Sprite2D.new()
				s.texture = load(f.img)
				s.centered = false
				s.position = Vector2(f.box[0], f.box[1])
				s.scale = Vector2.ONE * (float(f.box[2]) / s.texture.get_width())
				s.z_as_relative = false
				add_child(s)
				_floors.append([h, f, s])
		_veil = Node2D.new()
		_veil.z_index = 6
		_veil.z_as_relative = false
		_veil.draw.connect(_draw_veil)
		add_child(_veil)
		_process(10.0)

	func _process(dt: float) -> void:
		if Run.P == null or is_queued_for_deletion() or get_parent().is_queued_for_deletion(): return
		for it in _floors:
			var f: Dictionary = it[1]
			f.a = move_toward(f.get("a", 0.0), Storeys.shown(it[0], f), dt * 5)
			f.z = Storeys.UNDER if Storeys.beneath(it[0], f) else Storeys.DOWN
			it[2].modulate.a = f.a
			it[2].z_index = f.z
		for d in Settle.doors:
			d.z_as_relative = false
			d.z_index = -2 if d.storey > 0 else Storeys.z_at(0, d.middle(), 1, 8.0)
			d.modulate.a = 1.0 if d.storey == 0 else _door_shows(d)
		for e in Run.E:
			e.z_as_relative = false
			e.z_index = Storeys.z_at(e.storey, e.position, 2)
			e.modulate.a = 1.0 if e.storey == 0 or Storeys.seen(e.storey, e.position) else 0.0
		var up := 0.0
		for it in _floors:
			if not it[1].open and Storeys.inside(it[0]): up = maxf(up, it[1].a)
		_dark = move_toward(_dark, up, dt * 4)
		_veil.visible = _dark > 0
		if _veil.visible: _veil.queue_redraw()

	## A door upstairs goes with the room it closes.
	func _door_shows(d: Settle.Door) -> float:
		for it in _floors:
			var b: Array = it[1].box
			if int(it[1].lv) == d.storey and not it[1].open and Rect2(b[0], b[1], b[2], b[3]).grow(8).has_point(d.middle()): return it[1].a
		return 0.0

	## The street, darker while you are upstairs indoors: it is down there. (Not the terrace: that is on your floor.)
	func _draw_veil() -> void:
		var c := Color(.03, .03, .1, Storeys.VEIL * _dark)
		var boxes: Array = _floors.filter(func(it): return it[1].a > 0 and it[1].z == Storeys.UNDER).map(func(it): return Rect2(it[1].box[0], it[1].box[1], it[1].box[2], it[1].box[3]))
		var xs := [-600.0, Run.zone.size.x + 600]
		var ys := [-600.0, Run.zone.size.y + 600]
		for b: Rect2 in boxes:
			xs.append_array([b.position.x, b.end.x])
			ys.append_array([b.position.y, b.end.y])
		xs.sort()
		ys.sort()
		for i in xs.size() - 1:
			for j in ys.size() - 1:
				var q := Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j])
				if q.has_area() and not boxes.any(func(b: Rect2): return b.has_point(q.get_center())): _veil.draw_rect(q, c)

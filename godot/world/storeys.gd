class_name Storeys
## Houses whose floors stand one over the other in the same map (docs/pisos.md): no loading, you walk up the stairs.
## Everybody has a storey (Body.storey; 0 is the ground and the street) and only touches what is on it. What stands on
## the ground floor is the zone's as ever; each floor above brings its picture, what is solid on it and its doors, from
## the house's entry in the zone's file (floors, stairs, solids by storey). An open floor is a terrace: seen from the
## street like any roof, and walked on by whoever is up there.
##
## A house of the capital faces its street, at any angle (v0.114): all of this is told as if it stood straight, and `h.way`
## (Settle.way) turns it. So a point of the world is asked about by its place in the house: h.inv * p.
##
##   floors: {lv, img, box, area: [rect], holes: [rect], open (a terrace), gallery (it looks onto the floor below)}
##   stairs: {x, y, w, h, up, lo, hi}
##   sills:  {x, y, out: [x, y], lv}: a door upstairs that gives onto a street, where the house stands against a slope
##   solids: {storey: {rects, circles}}

const SLOW := .82          # climbing, beside walking
const HOP := .24           # seconds over a parapet
const PARAPET := 10.6      # its width
const LEAP := 100.0        # how far the next roof may be, to jump onto it
const DOORSTEP := 10.0     # how far from the wall you are already on the storey of a door that gives onto the street
const DOWN := 6            # where a floor that covers you is drawn (a roof), over everyone
const UNDER := -3          # and where the one you stand on is
const BELOW := -5          # and those who are under it
const VEIL := .3           # how dark the street gets while you are upstairs, indoors
const AIRY := .25          # of that, up in a belfry, open on every side

static var houses: Array = []
static var stairs: Array = []
static var sills: Array = []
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
	sills = []
	view = null
	if not on(): return
	for h in houses:
		h.way = Settle.way(h)
		h.inv = h.way.affine_inverse()
		h.mid = Vector2(h.x + h.w / 2.0, h.y + h.h / 2.0)
		h.far = Vector2(h.w, h.h).length() / 2 + 60 if not h.has("under") else _reach(h)
		var u: Array = h.under[0]
		h.base = Heights.level(zone, h.way * Vector2(u[0] + u[2] / 2.0, u[1] + u[3] / 2.0))
		for s in h.stairs:
			var up := Vector2(s.up[0], s.up[1])
			var box := Rect2(s.x, s.y, s.w, s.h)
			var long := absf(box.size.dot(up))
			stairs.append({"foot": h.way * (box.get_center() - up * long / 2), "up": h.way.basis_xform(up), "long": long, "half": absf(box.size.dot(up.orthogonal())) / 2, "lo": int(s.lo), "hi": int(s.hi), "house": h})
		for s in h.get("sills", []): sills.append({"at": h.way * Vector2(s.x, s.y), "out": h.way.basis_xform(Vector2(s.out[0], s.out[1])), "half": 24.0, "lv": int(s.lv), "house": h})
		for k in h.solids:
			for tall in [true, false]:
				var b := StaticBody2D.new()
				b.transform = h.way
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


## How far from its middle a house's floors go (all of them, in the trial house wider than its roof).
static func _reach(h: Dictionary) -> float:
	var out := 0.0
	for q in h.under + h.floors.reduce(func(a, f): return a + f.area, []):
		for c in [Vector2(q[0], q[1]), Vector2(q[0] + q[2], q[1]), Vector2(q[0], q[1] + q[3]), Vector2(q[0] + q[2], q[1] + q[3])]: out = maxf(out, c.distance_to(h.mid))
	return out + 30


static func _shape(b: StaticBody2D, s: Shape2D, at: Vector2) -> void:
	var c := CollisionShape2D.new()
	c.shape = s
	c.position = at
	b.add_child(c)


## The house with floors whose entry has this name, or {}.
static func house(id: String) -> Dictionary:
	for h in houses: if h.id == id: return h
	return {}


## Is p (as the house sees it, straight) in one of these boxes?
static func _in(list: Array, p: Vector2, pad := 0.0) -> bool:
	for q in list:
		if p.x >= q[0] - pad and p.y >= q[1] - pad and p.x < q[0] + q[2] + pad and p.y < q[1] + q[3] + pad: return true
	return false


## The house p is in or beside, among those with floors, or {}.
static func _by(p: Vector2, pad := 0.0) -> Array:
	return houses.filter(func(h): return p.distance_squared_to(h.mid) < (h.far + pad) * (h.far + pad))


## The floor of storey s at p, or {} where there is none (the street, a stairwell). pad: how far past its edge still counts.
static func floor_at(p: Vector2, s: int, pad := 0.0) -> Dictionary:
	if s <= 0: return {}
	for h in houses:
		if p.distance_squared_to(h.mid) > (h.far + pad) * (h.far + pad): continue
		var o: Vector2 = h.inv * p
		for f in h.floors:
			if int(f.lv) == s and _in(f.area, o, pad) and not _in(f.holes, o): return f
	return {}


## The house whose floor of storey s is at p, or {}.
static func house_at(p: Vector2, s: int) -> Dictionary:
	for h in _by(p):
		var o: Vector2 = h.inv * p
		if s <= 0 and _in(h.under, o): return h
		if s > 0 and h.floors.any(func(f): return int(f.lv) == s and _in(f.area, o)): return h
	return {}


## The storey you would be on at p coming from storey s: that one if it has a floor there, or the first one below.
static func under(p: Vector2, s: int, pad := 0.0) -> int:
	if not on(): return 0
	while s > 0 and floor_at(p, s, pad).is_empty(): s -= 1
	return s


## Whose storey a question about the world means when nobody says: yours, or what lies under it at p.
static func here(p: Vector2, s := -1, pad := 0.0) -> int: return under(p, s if s >= 0 else (Run.P.storey if Run.P != null else 0), pad) if on() else 0


## How high up a body is, in levels: the hill's, and the floors of the house it is in, which don't follow the hill.
static func height(b: Body) -> float:
	if b.storey <= 0 or not on(): return Heights.level(Run.zone, b.position)
	var h := house_at(b.position, b.storey)
	return (float(h.base) if not h.is_empty() else Heights.level(Run.zone, b.position)) + b.storey
## Is the hill under its feet? (Not upstairs, nor on a stair.)
static func outdoors(b: Body) -> bool: return b.storey <= 0 and b.stair.is_empty()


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
			if b.position.distance_squared_to(s.foot) > (s.long + 90) * (s.long + 90): continue
			var a := _along(s, b.position)
			var n := _along(s, b.position + v * dt)
			if absf(n.y) > s.half - 4: continue
			if (b.storey == s.lo and a.x < 0 and n.x >= 0 and n.x < s.long) or (b.storey == s.hi and a.x > s.long and n.x <= s.long and n.x > 0):
				# (a stair may be closed to you: Homes says)
				if b == Run.P and b.storey == s.lo and Homes.shut(s.house, s):
					Homes.refuse(s)
					return v - s.up * maxf(0, v.dot(s.up))
				put(b, b.storey, s)
				if b == Run.P and s.lo == b.storey: Homes.climbed(s.house)
				break
		if b.stair.is_empty(): return v
	var up: Vector2 = b.stair.up
	var side := up.orthogonal()
	var at := _along(b.stair, b.position)
	var room := maxf(0, b.stair.half - b.r - 3)
	var to := clampf(at.y + v.dot(side) * dt, -room, room)
	return up * v.dot(up) * SLOW + side * clampf((to - at.y) / dt, -170, 170)


## After moving: off the stair at either end, over the doorstep of a door upstairs, and down where there is no floor.
## How many storeys you fell.
static func settle(b: Body) -> int:
	if not on(): return 0
	if not b.stair.is_empty():
		var x := _along(b.stair, b.position).x
		if x < 0: put(b, int(b.stair.lo))
		elif x > b.stair.long: put(b, int(b.stair.hi))
		return 0
	for s in sills:
		var d: Vector2 = b.position - s.at
		var o := d.dot(s.out)
		if absf(d.cross(s.out)) > s.half or o <= 0 or o > b.r + DOORSTEP or b.storey not in [0, s.lv]: continue
		if b.storey == 0 and b.velocity.dot(s.out) < 0: put(b, s.lv)
		b.sill = b.storey > 0
		return 0
	var s := under(b.position, b.storey)
	var fell := b.storey - s
	if fell > 0:
		put(b, s)
		if b.sill: fell = 0                # (off the doorstep, which is level with the street)
	b.sill = false
	return fell


## How many levels a body has come down this frame, by the hill or by the floors: was, its height before moving; out, whether it had the
## hill under its feet. (Stairs and doorsteps are no fall.)
static func came_down(b: Body, was: float, out: bool, from: Vector2 = Vector2.INF) -> int:
	var fell := settle(b)
	if fell == 0 and out and from != Vector2.INF and was > height(b) and Heights.gentle(Run.zone, from, b.position): return 0
	return maxi(0, int(floorf(was - height(b)))) if fell > 0 or (out and outdoors(b)) else 0


## Over the parapet of a terrace, or the rail of a gallery, the way you push: where you would land, or null.
static func over(b: Body, dir: Vector2) -> Variant:
	if not on() or b.storey <= 0 or not b.stair.is_empty() or dir == Vector2.ZERO: return null
	var f := floor_at(b.position, b.storey)
	if f.is_empty() or not (f.open or f.get("gallery", false)): return null
	var h := house_at(b.position, b.storey)
	# (straight over the side you are against, not along it)
	var l: Vector2 = h.inv.basis_xform(dir)
	var d: Vector2 = h.way.basis_xform(Vector2(signf(l.x), 0) if absf(l.x) > absf(l.y) else Vector2(0, signf(l.y)))
	# (a flowerpot or a planter against the parapet is no reason not to)
	for pot in [0.0, 14.0, 24.0]:
		if under(b.position + d * (b.r + PARAPET + 5 + pot), b.storey) == b.storey: continue
		var roof = _next_roof(b, d, h)
		if roof != null: return roof
		var to: Vector2 = b.position + d * (b.r * 2 + PARAPET + 9 + pot)
		var s := under(to, b.storey)
		if f.get("gallery", false) and not _in(h.under, h.inv * to, -b.r): return null
		return to if s < b.storey and not Run.zone.bad_step(to, b.r, s) else null
	return null


## The roof of the house beside this one, as high, that way: where you would land on it, or null.
static func _next_roof(b: Body, d: Vector2, from: Dictionary) -> Variant:
	var best = null
	var bd := 1e9
	for far in range(30, int(LEAP) + 1, 10):
		for aside in [0.0, -14.0, 14.0, -28.0, 28.0, -42.0, 42.0]:
			var p: Vector2 = b.position + d * (b.r + PARAPET + far) + d.orthogonal() * aside
			var f := floor_at(p, b.storey)
			if f.is_empty() or not f.open or is_same(house_at(p, b.storey), from) or Run.zone.bad_step(p, b.r + 2, b.storey): continue
			var q := far + absf(aside) * 1.5
			if q < bd:
				bd = q
				best = p
	return best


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
	if P == null or P.position.distance_squared_to(h.mid) > h.far * h.far: return false
	var o: Vector2 = h.inv * P.position
	if not P.stair.is_empty(): return P.stair.house == h and _in(h.under, o)
	if P.storey == 0: return _in(h.under, o)
	return h.floors.any(func(f): return int(f.lv) == P.storey and not f.open and _in(f.area, o))


## The house you are inside of, or {}.
static func yours() -> Dictionary:
	for h in houses: if inside(h): return h
	return {}


## How much of floor f shows, 0 to 1.
static func shown(h: Dictionary, f: Dictionary) -> float:
	var P := Run.P
	var lv := int(f.lv)
	# half way up its stair the floor above is there, all at once (and half way down it is gone): stopping on a step never leaves it a ghost
	if not P.stair.is_empty() and P.stair.house == h and int(P.stair.hi) <= lv:
		return 1.0 if int(P.stair.hi) == lv and climb(P) > (.45 if f.get("a", 0.0) > .5 else .55) else 0.0
	if P.storey >= lv: return 1.0
	return 1.0 if f.open and not inside(h) else 0.0


## Is this floor under your feet (or about to be), rather than over your head?
static func beneath(h: Dictionary, f: Dictionary) -> bool:
	var P := Run.P
	return P.storey >= int(f.lv) or not f.open or (not P.stair.is_empty() and P.stair.house == h)


## Where to draw whoever stands at p on storey s, who would be drawn at z: under the floor over them, or over their own.
static func z_at(s: int, p: Vector2, z: int, pad := 0.0) -> int:
	for h in _by(p, pad):
		var o: Vector2 = h.inv * p
		for f in h.floors:
			if not _in(f.area, o, pad) or _in(f.holes, o): continue
			if s < int(f.lv):
				if f.get("z", DOWN) == UNDER and f.get("a", 0.0) > .02: return BELOW
			elif s == int(f.lv): return z if f.z == UNDER else DOWN + 1
	return z


## Can whoever stands at p on storey s be seen from where you are? (The ones on the ground are covered, not hidden.)
static func seen(s: int, p: Vector2) -> bool:
	if not on(): return true
	if s <= 0: return z_at(0, p, 0) != BELOW
	var f := floor_at(p, s)
	return not f.is_empty() and f.get("a", 0.0) > .5 and z_at(s, p, 0) != BELOW


## Your traps, clouds and summons stay on the floor where they were made (each creature's say so themselves).
static func tag() -> void:
	if not on(): return
	for list in [Run.ZN, Run.TR, Run.SU]:
		for q in list: if not q.has("storey"): q.storey = under(Vector2(q.x, q.y), Run.P.storey)
## The storey a spell of yours strikes on just now: that of the trap or the cloud whose turn it is, or your own.
static var acting := -1
static func yours_now() -> int: return acting if acting >= 0 else Run.P.storey


## Is there room at p on this storey for something r wide: nothing in the way, and floor under all of it?
static func room(p: Vector2, r: float, s: int) -> bool:
	for i in 8: if under(p + Vector2.from_angle(i * PI / 4) * r, s) != s: return false
	var q := PhysicsShapeQueryParameters2D.new()
	var c := CircleShape2D.new()
	c.radius = r
	q.shape = c
	q.transform = Transform2D(0, p)
	q.collision_mask = walk(s)
	return Run.zone.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


## A thing left on a floor (a torch, a rock): drawn only while that floor is, and not under another.
static func shows(s: int, p: Vector2) -> bool: return seen(s, p) and (s > 0 or not on() or z_at(0, p, 0) == 0)


class View extends Node2D:
	var _floors: Array = []
	var _veil: Node2D
	var _dark := 0.0
	var _at := {}

	func _ready() -> void:
		z_as_relative = false
		for h in Storeys.houses:
			for f in h.floors:
				var s := Sprite2D.new()
				s.texture = load(f.img)
				s.centered = false
				s.position = h.way * Vector2(f.box[0], f.box[1])
				s.rotation = h.way.get_rotation()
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
			it[2].visible = f.a > 0
			it[2].z_index = f.z
			# (as things have turned out for whoever lives there)
			if f.has("alts"):
				var look := Homes.look_of(it[0], f)
				if look != f.get("look", ""):
					f.look = look
					it[2].texture = load(f.alts[look] if look != "" else f.img)
		for d in Settle.doors:
			d.z_as_relative = false
			d.z_index = 1 if d.sill else -2 if d.storey > 0 else Storeys.z_at(0, d.middle(), 1, 8.0)
			d.modulate.a = 1.0 if d.storey == 0 else _door_shows(d)
		for e in Run.E:
			e.z_as_relative = false
			e.z_index = Storeys.z_at(e.storey, e.position, 2)
			e.modulate.a = 1.0 if e.storey == 0 or Storeys.seen(e.storey, e.position) else 0.0
		var h := Storeys.yours()
		var up := 0.0
		if not h.is_empty():
			_at = h
			for f in h.floors: if not f.open and Storeys.beneath(h, f): up = maxf(up, f.a * (AIRY if f.get("airy", false) else 1.0))
		_dark = move_toward(_dark, up, dt * 4)
		_veil.visible = _dark > 0 and not _at.is_empty()
		if _veil.visible: _veil.queue_redraw()

	## A door upstairs goes with the room it closes. One that gives onto the street is always there, but from the room under it.
	func _door_shows(d: Settle.Door) -> float:
		if d.sill: return 0.0 if Run.P.storey == 0 and Storeys.inside(d.of) and Run.P.stair.is_empty() else 1.0
		for it in _floors:
			if not is_same(it[0], d.of) or int(it[1].lv) != d.storey or it[1].open: continue
			return it[1].a
		return 0.0

	## The street, darker while you are upstairs indoors: it is down there. (Not this house: its floors hide what is under them.)
	func _draw_veil() -> void:
		var c := Color(.03, .03, .1, Storeys.VEIL * _dark)
		_veil.draw_set_transform_matrix(_at.way)
		var boxes: Array = _at.floors.filter(func(f): return f.a > 0 and f.z == Storeys.UNDER).map(func(f): return Rect2(f.box[0], f.box[1], f.box[2], f.box[3]))
		var far := 2600.0
		var xs := [_at.mid.x - far, _at.mid.x + far]
		var ys := [_at.mid.y - far, _at.mid.y + far]
		for b: Rect2 in boxes:
			xs.append_array([b.position.x, b.end.x])
			ys.append_array([b.position.y, b.end.y])
		xs.sort()
		ys.sort()
		for i in xs.size() - 1:
			for j in ys.size() - 1:
				var q := Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j])
				if q.has_area() and not boxes.any(func(b: Rect2): return b.has_point(q.get_center())): _veil.draw_rect(q, c)

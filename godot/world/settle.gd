class_name Settle
## The settlements' pieces laid on a zone (v0.75): each house, shed, fence and cart from the Cartographer, with its
## solids (tall walls stop magic too, low ones only walking). Bases lie over the zone's picture and under the people;
## roofs go over everyone and fade while you are under one. The houses come furnished (v0.76.1: their furniture is
## solid, low), and their doors open and close with the interact button.

const DIR := "res://assets/settle/"
static var _data = null
## The doors of the zone you are in; Run.talk_to is "door:<index>" beside one.
static var doors: Array = []


static func data() -> Dictionary:
	if _data == null: _data = JSON.parse_string(FileAccess.get_file_as_string(DIR + "settle.json"))
	return _data


static func lay(zone: Zone) -> void:
	doors = []
	var list: Array = SettleData.ZONES.get(zone.def.id, [])
	var town: Array = zone.map.get("houses", [])  # houses drawn in the zone's own picture (the capital, v0.95)
	if (list.is_empty() and town.is_empty()) or zone.has_node("Settle"): return
	var node := Node2D.new()
	node.name = "Settle"
	node.z_index = 1  # over the zone picture, under the people
	var roofs := Roofs.new()
	roofs.name = "Roofs"
	roofs.z_index = 6
	roofs.z_as_relative = false
	for it in list:
		if it.has("pen"):
			for f in pen_pieces(it): _piece(node, roofs, f.p, Vector2(f.x, f.y))
		else:
			if zone.id == FlowData.ZONE and Flow.took(it.p): continue      # (the lava had it)
			_piece(node, roofs, it.p, Vector2(it.x, it.y))
			if data().pieces[it.p].has("doorPiece"): _door(node, it)
	for h in town: _town_house(node, roofs, h)
	node.add_child(roofs)
	zone.add_child(node)


## A house of a town drawn whole by our own tools (tools/carto/capital.py): the picture has its floor and furniture and
## the zone its walls, so only its roof and its doors, which may look any way, are laid here. With `turn` (degrees) the house
## stands at an angle, to face its street: x, y, w, h and wings are as if it stood straight, and all of it turns round its
## middle; the doors come already in their place.
static func _town_house(node: Node2D, roofs: Roofs, h: Dictionary) -> void:
	var r := Sprite2D.new()
	r.texture = load(h.roof)
	r.centered = false
	r.scale = Vector2.ONE * ((h.w + h.margin * 2) / r.texture.get_width())
	var turn := way(h)
	r.position = turn * Vector2(h.x - h.margin, h.y - h.margin)
	r.rotation = turn.get_rotation()
	roofs.add_child(r)
	var wings: Array = h.wings.map(func(q): return Rect2(q[0], q[1], q[2], q[3]))
	roofs.rects.append([r, wings, h])
	for q in h.doors:
		var door := Door.new()
		door.piece = data().pieces["houseDoor-plain"]
		door.house = Rect2(h.x, h.y, h.w, h.h)
		door.way = turn
		door.rotation_degrees = q.rot
		door.position = Vector2(q.x, q.y) - (Vector2(.5, .5) * TroubleArt.TILE).rotated(door.rotation)
		door.home = h.id
		door.storey = int(q.get("lv", 0))
		door.sill = q.get("sill", false)
		door.of = h
		doors.append(door)
		node.add_child(door)


## How a house of a town is turned from standing straight.
static func way(h: Dictionary) -> Transform2D:
	var mid := Vector2(h.x + h.w / 2.0, h.y + h.h / 2.0)
	return Transform2D(deg_to_rad(h.get("turn", 0.0)), mid) * Transform2D(0, -mid)


## A town's house by its name, from the zone you are in or, if you aren't there yet, from its file.
static var _towns := {}
static func town_house(zone_id: String, id: String) -> Dictionary:
	if not _towns.has(zone_id):
		var map: Dictionary = Run.zone.map if Run.zone != null and Run.zone.id == zone_id else JSON.parse_string(FileAccess.get_file_as_string("res://zones/%s.json" % WorldData.ZONES[zone_id].map))
		_towns[zone_id] = {}
		for h in map.get("houses", []): _towns[zone_id][h.id] = h
	return _towns[zone_id][id]
## Where a place in one of those houses is: in squares from its north-west corner, as if it stood straight. So what happens in
## a house goes with it, however it is turned and wherever its quarter is drawn again. lean: how far it is turned, in radians.
static func spot(zone_id: String, id: String, x: float, y: float) -> Vector2:
	var h := town_house(zone_id, id)
	return way(h) * (Vector2(h.x, h.y) + Vector2(x, y) * 48.0)
static func lean(zone_id: String, id: String) -> float: return deg_to_rad(town_house(zone_id, id).get("turn", 0.0))


## Is p inside one of a zone's houses or sheds, or against its walls? (From the table: creatures are placed first.)
static func in_house(zone_id: String, p: Vector2) -> bool:
	for it in SettleData.ZONES.get(zone_id, []):
		if it.has("pen") or not data().pieces[it.p].has("roof"): continue
		var s: Vector2 = Vector2(data().pieces[it.p].w, data().pieces[it.p].h) * TroubleArt.TILE
		if Rect2(Vector2(it.x, it.y) - s / 2, s).grow(20).has_point(p): return true
	if Run.zone != null and Run.zone.def.id == zone_id:
		for h in Run.zone.map.get("houses", []):
			var o := way(h).affine_inverse() * p
			if h.wings.any(func(q): return Rect2(q[0], q[1], q[2], q[3]).grow(10).has_point(o)): return true
	return false


## The house you are in: [its middle, how far its corners are], or [].
static func room_at(zone_id: String, p: Vector2) -> Array:
	for it in SettleData.ZONES.get(zone_id, []):
		if it.has("pen") or not data().pieces[it.p].has("roof"): continue
		var s: Vector2 = Vector2(data().pieces[it.p].w, data().pieces[it.p].h) * TroubleArt.TILE
		if Rect2(Vector2(it.x, it.y) - s / 2, s).has_point(p): return [Vector2(it.x, it.y), s.length() * .7]
	if Run.zone != null and Run.zone.def.id == zone_id:
		for h in Run.zone.map.get("houses", []):
			var o := way(h).affine_inverse() * p
			for q in h.wings: if Rect2(q[0], q[1], q[2], q[3]).has_point(o): return [way(h) * Vector2(q[0] + q[2] / 2.0, q[1] + q[3] / 2.0), Vector2(q[2], q[3]).length() * .7]
	return []


## A town's closed houses, which are part of its picture (map.shut: [middle x, y, wide, long, turned], in degrees), each as a
## transform and the box it turns, `more` units larger.
static func shut_boxes(map: Dictionary, more := 0.0) -> Array:
	return map.get("shut", []).map(func(q): return [Transform2D(deg_to_rad(q[4]), Vector2(q[0], q[1])).affine_inverse(), Rect2(-q[2] / 2.0, -q[3] / 2.0, q[2], q[3]).grow(more)])
static func in_boxes(boxes: Array, p: Vector2) -> bool: return boxes.any(func(b): return b[1].has_point(b[0] * p))


static func _door(node: Node2D, it: Dictionary) -> void:
	var d: Dictionary = data().pieces[it.p]
	var T := TroubleArt.TILE
	var door := Door.new()
	door.piece = data().pieces["houseDoor-" + String(it.p).get_slice("-", 1)]
	door.house = Rect2(Vector2(it.x, it.y) - Vector2(d.w, d.h) / 2.0 * T, Vector2(d.w, d.h) * T)
	door.position = door.house.position + Vector2(d.doorPiece.x, d.doorPiece.y) * T
	door.home = it.get("home", "")
	door.hide_at = it.get("hide", []).map(func(q): return door.house.position + Vector2(q[0], q[1]) * T)
	doors.append(door)
	node.add_child(door)


## The door you can open or close from p (its index), or -1.
static func near_door(p: Vector2) -> int:
	for i in doors.size():
		if not doors[i].at_hand(Run.P) or doors[i].cloth: continue
		if p.distance_to(doors[i].middle()) < Door.NEAR and (not doors[i].open or doors[i].clear()): return i
	return -1


## The interact button at a door.
static func use_door(i: int) -> void:
	var d: Door = doors[i]
	if d.locked: Sound.play("door_locked", d.middle())
	else: d.turn(not d.open)


## The door of the house where this villager lives, if it stands in this zone.
static func home_of(npc: String) -> Door:
	for d in doors:
		if d.home == npc or d.storey == 0 and Bedtime.owner(d) == npc: return d
	return null


## A fenced pen as pieces, one per square around [x0, y0, x1, y1] (whole squares): a corner at each corner, rails
## between, and an open gate on side `gate` ("n", "e", "s" or "w") at the square nearest `at`.
static func pen_pieces(it: Dictionary) -> Array:
	var T := TroubleArt.TILE
	var r: Array = it.pen
	var nx := int(round((float(r[2]) - float(r[0])) / T))
	var ny := int(round((float(r[3]) - float(r[1])) / T))
	var cx := func(i: int) -> float: return float(r[0]) + (i + .5) * T
	var cy := func(j: int) -> float: return float(r[1]) + (j + .5) * T
	var side: String = it.get("gate", "s")
	var at: float = it.get("at", 0.0)
	var gi := clampi(int(((at - float(r[0])) if side in ["n", "s"] else (at - float(r[1]))) / T), 1, (nx if side in ["n", "s"] else ny) - 2)
	var out := []
	# corners: rot 0 has its bars east and south, 90 south and west, 180 west and north, 270 north and east
	out.append({"p": "fenceCorner-0", "x": cx.call(0), "y": cy.call(0)})
	out.append({"p": "fenceCorner-90", "x": cx.call(nx - 1), "y": cy.call(0)})
	out.append({"p": "fenceCorner-180", "x": cx.call(nx - 1), "y": cy.call(ny - 1)})
	out.append({"p": "fenceCorner-270", "x": cx.call(0), "y": cy.call(ny - 1)})
	for i in range(1, nx - 1):
		for s in ["n", "s"]:
			out.append({"p": ("fenceGate-open-0" if s == side and i == gi else "fenceRail-0"), "x": cx.call(i), "y": cy.call(0 if s == "n" else ny - 1)})
	for j in range(1, ny - 1):
		for s in ["w", "e"]:
			out.append({"p": ("fenceGate-open-90" if s == side and j == gi else "fenceRail-90"), "x": cx.call(0 if s == "w" else nx - 1), "y": cy.call(j)})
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
	s.set_meta("piece", at)
	node.add_child(s)
	if d.has("roof"):
		var r := Sprite2D.new()
		r.texture = load(DIR + d.roof)
		r.centered = false
		r.scale = s.scale
		r.position = s.position
		r.set_meta("piece", at)
		roofs.add_child(r)
		roofs.rects.append([r, [Rect2(corner, Vector2(d.w, d.h) * T)]])
	for b in solids(d.solids, corner):
		b.set_meta("piece", at)
		node.add_child(b)


## A piece that is there no more (what the lava takes): whatever was laid for it, at that place.
static func drop_piece(node: Node, at: Vector2) -> void:
	for c in node.get_children():
		if c.has_meta("piece") and c.get_meta("piece").distance_to(at) < 60: c.queue_free()
		elif c is Roofs:
			for q in c.rects.duplicate():
				if not q[0].has_meta("piece") or q[0].get_meta("piece").distance_to(at) >= 60: continue
				c.rects.erase(q)
				q[0].queue_free()


## Bodies for a piece's solids (in squares from its corner): one for the tall ones, one for the low ones.
static func solids(list: Array, corner: Vector2) -> Array:
	var T := TroubleArt.TILE
	var out := []
	for k in ["tall", "low"]:
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK | (Zone.L_MAGIC if k == "tall" else 0)
		b.collision_mask = 0
		for o in list:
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
		if b.get_child_count() > 0: out.append(b)
		else: b.free()
	return out


## A house door (v0.76.1): its leaf turns on its hinge, under the jambs (a picture each, from the Cartographer). Closed it stops walking and magic; open, its leaf stands outside. Locked, it stays shut (breaking doors down
## is for later).
class Door extends Node2D:
	const NEAR := 46.0
	const SWING := .22  # seconds to open or close

	var piece: Dictionary
	var house: Rect2  # the house it belongs to, as if it stood straight
	var way := Transform2D.IDENTITY  # and how it is turned
	var home := ""  # the villager who lives there
	var hide_at: Array = []  # the way in to where they hide
	var open := false
	var locked := false
	var say := SettleData.LOCKED  # what it says while locked
	var note := ""  # a paper nailed to it
	var storey := 0  # the floor it is on, in a house with several
	var sill := false  # up there, but giving onto the street behind (the hill is higher there)
	var of := {}  # the town house it belongs to
	var cloth := false  # no leaf: a blanket hangs in the doorway, and you go through it
	var _sway := 0.0
	var _k := 0.0  # 0 closed, 1 open
	var _leaf: Texture2D
	var _jambs: Texture2D
	var _shut: StaticBody2D
	var _wide: StaticBody2D
	var _label: Node2D

	func _ready() -> void:
		_leaf = load(Settle.DIR + piece.leaf)
		_jambs = load(Settle.DIR + piece.jambs)
		_shut = Settle.solids(piece.solids, Vector2.ZERO)[0]
		_wide = Settle.solids(piece.openSolids, Vector2.ZERO)[0]
		add_child(_shut)
		add_child(_wide)
		_solid()
		_label = Node2D.new()
		_label.z_index = 7  # over the roof
		_label.z_as_relative = false
		_label.visibility_layer = GameWorld.LABELS
		_label.position = Vector2(.5, .5) * TroubleArt.TILE
		_label.rotation = -rotation  # the words stay upright whichever way the door looks
		_label.draw.connect(_draw_label)
		add_child(_label)

	## Is it on the floor that body is on?
	func at_hand(b: Body) -> bool: return b.stair.is_empty() and (b.storey == storey or (sill and b.storey == 0 and not indoors(b.position)))
	func indoors(p: Vector2) -> bool: return house.has_point(way.affine_inverse() * p)
	func middle() -> Vector2: return transform * (Vector2(.5, .5) * TroubleArt.TILE)
	func step() -> Vector2: return middle() + Vector2(0, 40).rotated(rotation)  # where you stand before it

	## Nobody stands in the doorway, so it can close.
	func clear() -> bool:
		var way := Rect2(Vector2(0, .4) * TroubleArt.TILE, Vector2(1, .2) * TroubleArt.TILE)
		for e in [Run.P] + Run.E:
			if e != null and e.hp > 0 and at_hand(e) and way.grow(e.r).has_point(transform.affine_inverse() * e.position): return false
		return true

	func turn(to_open: bool) -> void:
		if open == to_open: return
		open = to_open
		_solid()
		Sound.play("door_open" if open else "door_close", middle())

	func _solid() -> void:
		var on := Storeys.walk(storey) | Storeys.magic(storey) | (Storeys.walk(0) | Storeys.magic(0) if sill else 0)
		_shut.collision_layer = 0 if open else on
		_wide.collision_layer = on if open else 0

	## Its leaf is gone (Greystone Quarry, v0.117).
	func hang() -> void:
		cloth = true
		open = true
		locked = false
		_k = 1.0
		_solid()
		queue_redraw()

	func _process(dt: float) -> void:
		if cloth:
			# pushed aside by whoever goes through, and back a little past its place
			var p: Vector2 = transform.affine_inverse() * Run.P.position / TroubleArt.TILE - Vector2(.5, .5) if Run.P != null else Vector2(9, 9)
			var to := signf(p.y) * -.55 * smoothstep(1.1, .2, p.length())
			_sway = lerpf(_sway, to, minf(1, dt * 9))
			if p.length() < 5: queue_redraw()
		var k := move_toward(_k, 1.0 if open else 0.0, dt / SWING)
		if k != _k:
			_k = k
			queue_redraw()
		_label.queue_redraw()

	func _draw() -> void:
		var s := Vector2.ONE * TroubleArt.SCALE
		var hinge := Vector2(piece.hinge.x, piece.hinge.y) * TroubleArt.TILE
		var corner: Vector2 = -Vector2.ONE * float(piece.margin) * TroubleArt.TILE  # the pictures have a margin round the square
		if cloth:
			draw_set_transform(corner, 0, s)
			draw_texture(_jambs, Vector2.ZERO)
			draw_set_transform(Vector2.ZERO)
			_draw_cloth()
			return
		draw_set_transform(hinge, smoothstep(0.0, 1.0, _k) * PI / 2, s)
		draw_texture(_leaf, (corner - hinge) / TroubleArt.SCALE)
		draw_set_transform(corner, 0, s)
		draw_texture(_jambs, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)

	## Dunstan's blanket (the Cartographer's, v0.131): on its pole, and its hem out to the side it is pushed to.
	func _draw_cloth() -> void:
		var t := Quarry.pic("blanket")
		var out := clampf(1.0 - _sway * 5.2, -1.9, 1.9) + sin(Run.time * 1.3) * .05
		if absf(out) < .12: out = .12
		draw_set_transform(Vector2(24, 25), 0, Vector2(TroubleArt.TILE / 64.0, TroubleArt.TILE / 64.0 * out))
		draw_texture(t, -Vector2(t.get_width() / 2.0, t.get_height() / 2.0 + 4))
		draw_set_transform(Vector2.ZERO)

	func _draw_label() -> void:
		if Run.quiet or not Run.talk_to.begins_with("door:") or Settle.doors.find(self) != int(Run.talk_to.substr(5)): return
		var text := tr(say) if locked else tr(SettleData.CLOSE if open else RuneData.OPEN).format({"key": Controls.prompt("interact")})
		# on the far side of the door from you, so it never covers you
		var off := 40.0 if Run.P != null and Run.P.position.y < middle().y else -34.0
		Look.wtext(_label, Look.BODY, 13, text, Vector2(0, off), Color("#c9b8a0") if locked else Color("#ffd76a"))
		if note != "": Look.wtext(_label, Look.BODY, 13, tr(note), Vector2(0, off + (18 if off > 0 else -18)), Color("#c9b8a0"))


## The roofs, over everyone: one fades while you stand under it.
class Roofs extends Node2D:
	var rects: Array = []

	## p, as the house of this roof would see it if it stood straight.
	func _straight(it: Array, p: Vector2) -> Vector2: return Settle.way(it[2]).affine_inverse() * p if it.size() > 2 and it[2].get("turn", 0.0) != 0 else p

	## Someone under a closed roof: their name would only peep out from under its edge.
	func hides(p: Vector2) -> bool:
		return rects.any(func(it):
			if (it[0] as Sprite2D).modulate.a <= .6: return false
			var o := _straight(it, p)
			return it[1].any(func(q: Rect2): return q.has_point(o)))

	func _process(dt: float) -> void:
		var P = Run.P
		if P == null: return
		for it in rects:
			var at := _straight(it, P.position)
			var under: bool = it[1].any(func(q: Rect2): return q.grow(10).has_point(at))
			var want := .0 if it[1].any(func(q: Rect2): return q.has_point(at)) else .35 if under else 1.0
			# a house with floors over the ground: on by what you are inside of, not by where you stand (its terrace is outside)
			if it.size() > 2 and it[2].has("floors"): want = 0.0 if Storeys.inside(it[2]) else minf(want, .35) if P.storey == 0 and P.stair.is_empty() and under else 1.0
			(it[0] as Sprite2D).modulate.a = move_toward((it[0] as Sprite2D).modulate.a, want, dt * 3)

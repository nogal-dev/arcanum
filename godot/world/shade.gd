class_name Shade
extends Node
## The shadows the game puts under what moves, all of one tone: where two of them cross it is no darker (owner, 27 December: «eso no puede
## pasar»). Whoever has one doesn't draw it: it says its shape here (tex, oval), and they are all painted black into one group for each height
## of the drawing (z), just under what stands there, and the group is seen through at TONE.
## What lies still draws its own, at the same tone, and says so too: those shapes are taken out of the group, so that a creature's shadow over
## a crate's is no darker either. The shadows in the maps' own pictures are in the picture: nothing can be done about those here.

const TONE := .3

static var live: Shade = null
## What each has said since it was last drawn, by its instance id: {ci, takes, z, list, open, copies}
static var _of := {}
static var groups := {}      # z -> {"node": CanvasGroup, "add": Node2D, "cut": Node2D}
static var _soft: GradientTexture2D


## Its place among the drawings, over all its parents'.
static func height(ci: CanvasItem) -> int:
	var z := 0
	var n: Node = ci
	while n is CanvasItem:
		z += n.z_index
		if not n.z_as_relative: break
		n = n.get_parent()
	return z


## Is this one's shadow painted here? Creatures' always; others', if they ask (join).
static func takes(ci: CanvasItem) -> bool: return here(ci) and (ci is Enemy or ci.has_meta("shade"))
## (not in the scenes seen from the front, nor in the book: those are other canvases)
static func here(ci: CanvasItem) -> bool: return live != null and ci.is_inside_tree() and ci.get_canvas() == (live.get_parent() as CanvasItem).get_canvas()
## All that this one draws with a shadow has it here from now on. Only for what stands straight on the ground: its shadow goes under everything
## else at its own height.
static func join(ci: CanvasItem) -> void: ci.set_meta("shade", true)


static func _said(ci: CanvasItem) -> Array:
	var id := ci.get_instance_id()
	if not _of.has(id):
		_of[id] = {"ci": ci, "list": [], "open": false, "copies": {}}
		ci.draw.connect(_drawn.bind(id))
	var o: Dictionary = _of[id]
	if not o.open:
		o.open = true
		o.list = []
		_shut.call_deferred(id)
	return o.list


## It is drawn again: what it said last time no longer holds.
static func _drawn(id: int) -> void:
	if _of.has(id) and not _of[id].open:
		_of[id].list = []
		_again(_of[id])
static func _shut(id: int) -> void:
	if not _of.has(id): return
	_of[id].open = false
	_again(_of[id])
static func _again(o: Dictionary) -> void:
	for k in o.copies: if is_instance_valid(o.copies[k]): o.copies[k].queue_redraw()


## A picture's outline: laid as `x`, its box `r` before that; `from`, the part of it, if not all. False: draw it yourself (at TONE).
static func tex(ci: CanvasItem, t: Texture2D, x: Transform2D, r: Rect2, k := 1.0, from := Rect2()) -> bool:
	if here(ci): _said(ci).append({"t": t, "x": x, "r": r, "k": k, "from": from})
	return takes(ci)
## The shadow of what stands on the ground begins at its feet: its outline, a few times over, from where it is to `off` (v0.212; the
## Cartographer's rule). What is in the air has it apart, and only once.
static func drag(ci: CanvasItem, t: Texture2D, turn: float, k: Vector2, off: Vector2, r: Rect2, from := Rect2(), air := false) -> void:
	var n := 1 if air else clampi(ceili(off.length() / 4.0), 1, 3)
	for i in n: tex(ci, t, Transform2D(turn, k, 0, off * (i + 1) / n), r, 1.0, from)
static func oval(ci: CanvasItem, p: Vector2, r: float, k := 1.0, squash := Vector2.ONE, turn := 0.0) -> bool:
	if here(ci): _said(ci).append({"c": r, "x": Transform2D(turn, squash, 0, p), "k": k})
	return takes(ci)


## The simple shapes, whoever paints them in the end. They are said with no turn set on ci.
static func disc(ci: CanvasItem, p: Vector2, r: float, k := 1.0) -> void:
	if not oval(ci, p, r, k): ci.draw_circle(p, r, Color(0, 0, 0, TONE * k), true, -1, true)
static func shape(ci: CanvasItem, pts: PackedVector2Array, k := 1.0) -> void:
	if here(ci): _said(ci).append({"p": pts, "x": Transform2D.IDENTITY, "k": k})
	if not takes(ci): ci.draw_colored_polygon(pts, Color(0, 0, 0, TONE * k))
static func box(ci: CanvasItem, r: Rect2, k := 1.0) -> void:
	shape(ci, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), k)
static func line(ci: CanvasItem, a: Vector2, b: Vector2, wide: float, k := 1.0) -> void:
	var o := (b - a).normalized().orthogonal() * wide / 2
	if o != Vector2.ZERO: shape(ci, PackedVector2Array([a + o, b + o, b - o, a - o]), k)
static func soft(ci: CanvasItem, p: Vector2, r: float, k := 1.0) -> bool:
	if _soft == null:
		_soft = GradientTexture2D.new()
		_soft.width = 64
		_soft.height = 64
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(.5, .5)
		_soft.fill_to = Vector2(1, .5)
		_soft.gradient = Gradient.new()
		_soft.gradient.set_color(0, Color.WHITE)
		_soft.gradient.set_color(1, Color(1, 1, 1, 0))
		_soft.gradient.add_point(.45, Color.WHITE)
	return tex(ci, _soft, Transform2D(0, p), Rect2(-Vector2.ONE * r, Vector2.ONE * r * 2), k)


func _enter_tree() -> void:
	live = self
	_of = {}
	groups = {}
	process_priority = 1000
func _exit_tree() -> void: if live == self: live = null


func _group(z: int) -> Dictionary:
	if not groups.has(z):
		var g := CanvasGroup.new()
		g.name = "Shade%d" % z
		g.z_index = z
		g.self_modulate = Color(1, 1, 1, TONE)
		get_parent().add_child(g)
		var add := Node2D.new()
		var cut := Node2D.new()
		g.add_child(add)
		g.add_child(cut)
		groups[z] = {"node": g, "add": add, "cut": cut}
	return groups[z]


func _process(_dt: float) -> void:
	var need := {}
	for id in _of.keys():
		var ci = _of[id].ci
		if not is_instance_valid(ci):
			for k in _of[id].copies: if is_instance_valid(_of[id].copies[k]): _of[id].copies[k].queue_free()
			_of.erase(id)
			continue
		_of[id].z = height(ci)
		_of[id].takes = Shade.takes(ci)
		_of[id].on = not _of[id].list.is_empty() and ci.is_visible_in_tree() and not ci.has_meta("shadowless")
		if _of[id].on and _of[id].takes: need[_of[id].z - 1] = true
	for z in need: _group(z)
	for z in groups:
		var g: CanvasGroup = groups[z].node
		g.visible = need.has(z)
		# (after whatever the zone has at this height)
		if g.get_index() < get_parent().get_child_count() - groups.size(): get_parent().move_child(g, -1)
	for id in _of:
		var o: Dictionary = _of[id]
		var mine: int = o.z - 1
		for z in groups:
			var here: bool = o.on and need.has(z) and (z == mine if o.takes else o.z >= 0 and o.z <= z)
			# (and what another height already darkens, below this one)
			if o.on and o.takes and need.has(z) and mine < z: here = true
			var c: Node2D = o.copies.get(z)
			if not here:
				if c != null: c.visible = false
				continue
			if c == null:
				c = Copy.new()
				c.of = o
				if not (o.takes and z == mine): c.material = Shade._rub()
				groups[z]["add" if o.takes and z == mine else "cut"].add_child(c)
				o.copies[z] = c
			c.visible = true
			c.transform = o.ci.get_global_transform()
			c.modulate.a = o.ci.modulate.a


static var _rubs: CanvasItemMaterial
static func _rub() -> CanvasItemMaterial:
	if _rubs == null:
		_rubs = CanvasItemMaterial.new()
		_rubs.blend_mode = CanvasItemMaterial.BLEND_MODE_SUB
	return _rubs


## The shapes one of them has said, in black.
class Copy extends Node2D:
	var of: Dictionary

	func _draw() -> void:
		for q in of.list:
			var c := Color(0, 0, 0, q.k)
			draw_set_transform_matrix(q.x)
			if q.has("p"): draw_colored_polygon(q.p, c)
			elif q.has("c"): draw_circle(Vector2.ZERO, q.c, c, true, -1, true)
			elif q.from.has_area(): draw_texture_rect_region(q.t, q.r, q.from, c)
			else: draw_texture_rect(q.t, q.r, false, c)

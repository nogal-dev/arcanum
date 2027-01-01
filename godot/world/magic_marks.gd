class_name MagicMarks
extends Node2D
## Where magic stops, it leaves its mark (v0.200): a hit on one of the zone's big rocks, or on the loose pieces of a trouble (the rocks of the
## slide, Corbin's cart), goes to the HitMarks of that thing. The zones' big rocks are laid here too: the
## Cartographer's new ones, each over the old one that is painted in the tiles (tools/carto/rocks.py), so they take marks but don't move. What is
## the small stones and the pebbles (v0.201), which nothing stops at: they take no marks. What is
## left goes with the zone: nothing here is saved, and nothing here decides anything.

const SIDE := 48.0
const ROCK := 37.0      # how far a big rock's body goes
## A held or repeated blow marks the same thing no oftener than this.
const EVERY := .12
static var _all: Dictionary = {}
static var _images := {}      # the zone's sheet and its faces, to cut pieces out of
static var now: MagicMarks

var rocks: Array = []      # [[where, HitMarks or null, its Sprite2D], ...]
var sheet := {}
var _last := {}


static func here() -> MagicMarks:
	return lay(Run.zone) if is_instance_valid(Run.zone) else null


static func lay(z: Zone) -> MagicMarks:
	if is_instance_valid(now) and now.get_parent() == z: return now
	now = MagicMarks.new()
	now.name = "MagicMarks"
	now.z_index = -8 if z.map.has("over") else -10      # (over the map, and under the lava that may come over it; the marsh's stand out of its water)
	z.add_child(now)
	if _all.is_empty(): _all = JSON.parse_string(FileAccess.get_file_as_string("res://assets/rocks/rocks.json"))
	now.sheet = _all.get(MarkData.SHEET.get(z.id, ""), {})
	_images = {}
	if now.sheet.is_empty(): return now
	var all: Texture2D = load("res://assets/rocks/%s.webp" % MarkData.SHEET[z.id])
	for i in now.sheet.at.size():
		var s := Sprite2D.new()
		s.texture = all
		s.region_enabled = true
		s.region_rect = now._cell(i)
		s.position = Vector2(now.sheet.at[i][0], now.sheet.at[i][1])
		s.scale = Vector2.ONE * SIDE / now.sheet.px
		now.add_child(s)
		now.rocks.append([s.position, null, s])
	_stones(z)
	return now


## The small ones, in pieces of ground, so that only those in sight are painted.
const GROUND := 16 * SIDE
static func _stones(z: Zone) -> void:
	var tex: Texture2D = load("res://assets/rocks/%s-small.webp" % MarkData.SHEET[z.id])
	var by := {}
	for q: Array in now.sheet.small:
		var c := Vector2i(int(q[0] / GROUND), int(q[1] / GROUND))
		if not by.has(c): by[c] = []
		by[c].append(q)
	for c: Vector2i in by:
		var v := Node2D.new()
		v.name = "Stones%d-%d" % [c.x, c.y]
		v.draw.connect(func() -> void:
			for q: Array in by[c]:
				var w: float = q[4] * SIDE / now.sheet.px
				v.draw_texture_rect_region(tex, Rect2(q[0] - w / 2, q[1] - w / 2, w, w), Rect2(q[2], q[3], q[4], q[4])))
		now.add_child(v)


## Something of that element was stopped at p, going that way. Returns where it really touched, to burst there (p, if it was none of these).
static func hit(el: String, p: Vector2, way: Vector2, big := 1.0) -> Vector2:
	var m := here()
	if m == null or m.rocks.is_empty() or way == Vector2.ZERO or not HitMarks.KIND.has(el): return p
	var d := way.normalized()
	var best := -1
	for i in m.rocks.size():
		var c: Vector2 = m.rocks[i][0]
		if c.distance_squared_to(p) > 76 * 76 or Geometry2D.get_closest_point_to_segment(c, p, p + d * 60).distance_to(c) > ROCK + 4: continue
		if best < 0 or c.distance_squared_to(p) < m.rocks[best][0].distance_squared_to(p): best = i
	if best < 0 or not m._due("%d%s" % [best, el]): return p
	return m._of(best).hit(el, p, d, big)


## What opens all round c (a nova, a trap) has got from a to b: the rocks it reaches meanwhile, on the side that looks at it.
static func ring(el: String, c: Vector2, a: float, b: float) -> void:
	var m := here()
	if m == null or b <= a: return
	for q in m.rocks:
		var far: float = maxf(0, q[0].distance_to(c) - ROCK)
		if far < b and (far >= a or a <= 0): hit(el, q[0].move_toward(c, ROCK + 8), c.direction_to(q[0]), 1.3)


## A trouble took a blow (Combat): on its piece nearest to where it came from.
static func trouble(e: Enemy, el: String, opts: Dictionary) -> void:
	var m := here()
	if m == null or not MarkData.SCENES.has(e.trouble) or not HitMarks.KIND.has(el) or not m._due(e.trouble + el): return
	for s: TroubleScene in m.get_tree().get_nodes_in_group("marked"):
		if s.def.id != e.trouble: continue
		var from := Run.P.position
		s.struck(el, opts.get("at", from.move_toward(e.position, maxf(0, from.distance_to(e.position) - e.r))), opts.get("fly", opts.get("way", Vector2.ZERO)))


func _due(key: String) -> bool:
	if Run.time - _last.get(key, -9.0) < EVERY: return false
	_last[key] = Run.time
	return true


func _cell(i: int) -> Rect2i:
	var n := int(sheet.side)
	return Rect2i(i % int(sheet.cols) * n, i / int(sheet.cols) * n, n, n)


func _of(i: int) -> HitMarks:
	if rocks[i][1] != null: return rocks[i][1]
	var id: String = MarkData.SHEET[Run.zone.id]
	for k in ["", "-faces"]: if not _images.has(k): _images[k] = HitMarks._read(load("res://assets/rocks/%s%s.webp" % [id, k]))
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(_images[""].get_region(_cell(i)))
	s.position = rocks[i][0]
	s.scale = Vector2.ONE * SIDE / sheet.px
	add_child(s)
	var h := HitMarks.new(sheet.px)
	h.fixed = true
	h.add(s, ImageTexture.create_from_image(_images["-faces"].get_region(_cell(i))))
	rocks[i][1] = h
	rocks[i][2].visible = false
	return h


func _process(dt: float) -> void:
	for q in rocks:
		if q[1] == null: continue
		if q[1].busy(): q[1].tick(dt)
		elif q[1].list.is_empty():      # (clean again)
			q[1].parts[0].s.queue_free()
			q[2].visible = true
			q[1] = null

class_name AshArt
## The Cartographer's pieces for the Cinder Road and what came after (v0.144.1; tools/carto/pieces.cjs writes them, with how many pixels a square each has), and
## how they are laid: by the middle, turned, so many times their size, with a shadow of their own outline for what moves.

const DIR := "res://assets/ash/"
static var _tex := {}
static var _book := {}


## "block": of the Cinder Road; "crag/stand": of another folder of pieces.
static func pic(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load(("res://assets/" if n.contains("/") else DIR) + n + ".webp")
	return _tex[n]


static func _of(n: String) -> Array:
	var at := n.get_slice("/", 0) if n.contains("/") else "ash"
	if not _book.has(at): _book[at] = JSON.parse_string(FileAccess.get_file_as_string("res://assets/%s/pieces.json" % at))
	return _book[at][n.get_file()]


## shade: how far its shadow falls, in units (0: it has its own, or none).
static func put(ci: CanvasItem, n: String, p: Vector2, turn := 0.0, k := 1.0, tint := Color.WHITE, shade := 0.0) -> void:
	var t := pic(n)
	var s := t.get_size() * 48.0 / float(_of(n)[0])
	Hits.lay(t, p, turn, Vector2.ONE * k * 48.0 / float(_of(n)[0]))
	if shade > 0 and not Shade.tex(ci, t, Transform2D(turn, Vector2.ONE * k, 0, p + Vector2(.7, 1) * shade), Rect2(-s / 2, s), tint.a):
		ci.draw_set_transform(p + Vector2(.7, 1) * shade, turn, Vector2.ONE * k)
		ci.draw_texture_rect(t, Rect2(-s / 2, s), false, Color(0, 0, 0, .3 * tint.a))
	ci.draw_set_transform(p, turn, Vector2.ONE * k)
	ci.draw_texture_rect(t, Rect2(-s / 2, s), false, tint)
	ci.draw_set_transform(Vector2.ZERO)


## A part of what was drawn along a line of the map (a wall, a root): the corners of that part, where they are in the zone.
static func along(ci: CanvasItem, n: String, corners: PackedVector2Array, tint := Color.WHITE) -> void:
	var t := pic(n)
	var b := _of(n)
	var uv := PackedVector2Array()
	for q in corners: uv.append((q / 48.0 - Vector2(b[1], b[2])) * float(b[0]) / t.get_size())
	ci.draw_polygon(corners, PackedColorArray([tint]), uv, t)


## The Forge's iron walkway, as long and as wide as the box (in whatever axes are set): half from each of its ends.
static func plank(ci: CanvasItem, b: Rect2, a: float) -> void:
	var t := pic("walkway-ground")      # (it is 6 squares by 1.6, with half a square of nothing all round, 64 pixels each)
	var wide := 1.6 * 64
	var long := 6.0 * 64
	var top := (t.get_height() - wide) / 2
	var take := minf(long / 2, b.size.x / 2 * wide / b.size.y)
	ci.draw_texture_rect_region(t, Rect2(b.position, Vector2(b.size.x / 2, b.size.y)), Rect2((t.get_width() - long) / 2, top, take, wide), Color(1, 1, 1, a))
	ci.draw_texture_rect_region(t, Rect2(b.position + Vector2(b.size.x / 2, 0), Vector2(b.size.x / 2, b.size.y)), Rect2((t.get_width() + long) / 2 - take, top, take, wide), Color(1, 1, 1, a))

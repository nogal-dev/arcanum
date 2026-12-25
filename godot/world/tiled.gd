class_name TiledPicture
extends Node2D
## The picture of a zone too big to hold whole (the quarry, v0.115): the map gives "tiles" ({"dir", "w", "h", "cols", "rows"},
## in game units; tools/carto/land.py draws them so that they meet without a seam) in place of "img", and only the ones round
## what you see are held. They come in the background, well before they show; if you get somewhere all at once, they wait for
## nothing: what is in sight is loaded there and then.

## How far beyond what you see they are asked for, and beyond which they are let go.
const COMES := 500.0
const GOES := 1100.0

var tiles: Dictionary
## Only these, if it says so ("column-row"): a layer that is mostly empty.
var only := []
## Vector2i -> its sprite; and the ones on their way.
var held := {}
var asked := {}


func _init(t: Dictionary = {}) -> void:
	tiles = t
	z_index = -10


## (some are different now: "other" are the folders with those that are)
func path(c: Vector2i) -> String:
	for more in tiles.get("other", []):
		var o := "%s%s%d-%d.webp" % [tiles.dir, more, c.x, c.y]
		if ResourceLoader.exists(o): return o
	return "%s%d-%d.webp" % [tiles.dir, c.x, c.y]


## The tiles that touch a rectangle.
func over(r: Rect2) -> Array:
	var out := []
	for y in range(maxi(0, floori(r.position.y / tiles.h)), mini(int(tiles.rows), floori(r.end.y / tiles.h) + 1)):
		for x in range(maxi(0, floori(r.position.x / tiles.w)), mini(int(tiles.cols), floori(r.end.x / tiles.w) + 1)):
			if only.is_empty() or only.has("%d-%d" % [x, y]): out.append(Vector2i(x, y))
	return out


## What is seen when you stand at p (the zone, before its first frame).
static func round_about(p: Vector2) -> Rect2: return Rect2(p, Vector2.ZERO).grow_individual(960, 600, 960, 600)


## A place whose picture is being taken, however far off (GameWorld._snap_area).
static var also := Rect2()


func show_round(seen: Rect2) -> void:
	if also.has_area(): for c in over(also): if not held.has(c): _put(c, load(path(c)))
	for c in over(seen): if not held.has(c): _put(c, ResourceLoader.load_threaded_get(path(c)) if asked.has(c) else load(path(c)))
	for c in over(seen.grow(COMES)):
		if held.has(c): continue
		if not asked.has(c):
			ResourceLoader.load_threaded_request(path(c))
			asked[c] = true
		elif ResourceLoader.load_threaded_get_status(path(c)) == ResourceLoader.THREAD_LOAD_LOADED: _put(c, ResourceLoader.load_threaded_get(path(c)))
	var far := seen.grow(GOES)
	for c in held.keys():
		var here := Rect2(c.x * tiles.w, c.y * tiles.h, tiles.w, tiles.h)
		if far.intersects(here) or (also.has_area() and also.intersects(here)): continue
		held[c].queue_free()
		held.erase(c)


func _put(c: Vector2i, tex: Texture2D) -> void:
	asked.erase(c)
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = Vector2(c.x * tiles.w, c.y * tiles.h)
	s.scale = Vector2(tiles.w, tiles.h) / tex.get_size()
	add_child(s)
	held[c] = s


func _process(_dt: float) -> void:
	show_round(get_canvas_transform().affine_inverse() * get_viewport_rect())


## What was still coming is picked up, or it would be held for ever.
func _exit_tree() -> void:
	for c in asked: ResourceLoader.load_threaded_get(path(c))
	asked = {}

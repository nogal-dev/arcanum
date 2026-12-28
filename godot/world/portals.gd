class_name Portals
extends Node2D
## The gates of the capital's big buildings (docs/capital-edificios.md): an exit marked "ask" doesn't take you by walking
## into it; beside it the interact button does (Run.talk_to "enter:<index>"). Its map's picture loads in the background as
## you come near, and the one you leave is kept, so going out is as quick as going in.

## zone id -> its picture's path; the paths asked for; the pictures held.
static var _img := {}
static var _asked := {}
static var _held := {}


static func _picture(id: String) -> String:
	if not _img.has(id):
		var d: Dictionary = WorldData.ZONES.get(id, {})
		_img[id] = JSON.parse_string(FileAccess.get_file_as_string("res://zones/%s.json" % d.map)).get("img", "") if d.has("map") else ""
	return _img[id]


static func middle(ex: Dictionary) -> Vector2: return Vector2(ex.x + ex.w / 2.0, ex.y + ex.h / 2.0)
## A way out may lie across a street that runs at an angle: its rectangle turns about its middle ("turn", degrees).
static func frame(ex: Dictionary) -> Transform2D: return Transform2D(deg_to_rad(ex.get("turn", 0.0)), middle(ex))
## Which way you go to leave by it: across its long side, towards the edge of the zone it is nearest to.
static func outward(ex: Dictionary, size: Vector2) -> Vector2:
	var u := Vector2(0, -1 if ex.y < size.y / 2 else 1) if ex.w > ex.h else Vector2(-1 if ex.x < size.x / 2 else 1, 0)
	return u.rotated(deg_to_rad(ex.get("turn", 0.0)))


static func near(zone: Zone, p: Vector2) -> String:
	if Hush.on() and (Hush.quiet() or Hush.w.wake >= 0): return ""      # (nobody is in there: they are all out listening)
	for i in zone.def.exits.size():
		var ex: Dictionary = zone.def.exits[i]
		if ex.get("ask", false) and not Bedtime.hall_shut(ex.to) and p.distance_to(middle(ex)) < HallData.NEAR: return "enter:%d" % i
	return ""


static func update(zone: Zone, p: Vector2) -> void:
	for ex in zone.def.exits:
		if not ex.get("ask", false) or p.distance_to(middle(ex)) > HallData.LOAD_AT: continue
		var path := _picture(ex.to)
		if path == "" or _held.has(path) or _asked.has(path): continue
		_asked[path] = true
		ResourceLoader.load_threaded_request(path)


## Before a zone is laid: what was loading for it is picked up; the picture of the one you leave stays, if a gate joins them.
static func change(from: Zone, id: String) -> void:
	var keep := {}
	if from != null and from.map.has("img") and _joined(from.def, id):
		var s := from.get_node_or_null("Picture") as Sprite2D
		if s != null: keep[from.map.img] = s.texture
	var path := _picture(id)
	if _asked.has(path): keep[path] = ResourceLoader.load_threaded_get(path)
	elif _held.has(path): keep[path] = _held[path]
	for q in _asked: if q != path: ResourceLoader.load_threaded_get(q)      # (asked for and not used: let go)
	_asked = {}
	_held = keep


## As the game closes: what was still coming is picked up and nothing is kept (the engine breaks on its way out otherwise).
static func let_go() -> void:
	for q in _asked: ResourceLoader.load_threaded_get(q)
	_asked = {}
	_held = {}


static func _joined(a: Dictionary, id: String) -> bool:
	return a.exits.any(func(ex): return ex.to == id and ex.get("ask", false)) or WorldData.ZONES[id].exits.any(func(ex): return ex.to == a.id and ex.get("ask", false))


## The gates to draw in a zone: [where, looking which way, half its width], outside and inside of the same wall. A gate looks
## south, turned by its exit's "turn" (degrees; the house stands at an angle); from inside, it looks the way you go out.
static func _gates(zone: Zone) -> Array:
	var out := []
	for ex in zone.def.exits:
		var back: bool = ex.get("inner", false) and WorldData.ZONES[ex.to].exits.any(func(q): return q.to == zone.id and q.get("ask", false))
		if not ex.get("ask", false) and not back: continue
		if ex.has("turn"):
			out.append([Transform2D(deg_to_rad(ex.turn), middle(ex)), 62.0])
			continue
		var east: bool = back and ex.dir[0] > 0
		var at := Vector2(ex.x + 8.0, ex.y + ex.h / 2.0) if east else Vector2(ex.x + ex.w / 2.0, ex.y + 8.0)
		out.append([Transform2D(-PI / 2 if east else 0.0, at), 62.0 if not back else (ex.h if east else ex.w) / 2.0])
	return out


static func lay(zone: Zone) -> void:
	if _gates(zone).is_empty(): return
	var v := Portals.new()
	v.name = "Gates"
	v.z_index = 1
	v._at = _gates(zone)
	v._inside = zone.def.get("indoors", false)
	zone.add_child(v)


var _at := []
var _inside := false


func _process(_dt: float) -> void: queue_redraw()


## A big building's gate, from above: steps of stone, two pillars with a fire on each, and its leaves thrown open to the street,
## which from here are only their upper edge. The light from inside lies on the steps.
func _draw() -> void:
	var ink := Color("#15131a")
	for g in _at:
		var base: Transform2D = g[0]
		draw_set_transform_matrix(base)
		var c := Vector2.ZERO
		var W: float = g[1]
		var glow := .55 + .1 * sin(Run.time * 5.3) + .07 * sin(Run.time * 13.1)
		for i in 3:                                    # the steps, the widest lowest
			var r := Rect2(c.x - W - 34 + i * 12, c.y - 6, (W + 34 - i * 12) * 2, 58 - i * 15)
			draw_rect(Rect2(r.position + Vector2(5, 6), r.size), Color(0, 0, 0, .25))
			draw_rect(r.grow(2), ink)
			draw_rect(r, Color("#857f73").lightened(.09 * i))
			for k in range(1, 6): draw_line(Vector2(r.position.x + r.size.x * k / 6 + (i % 2) * 9, r.end.y - 14), Vector2(r.position.x + r.size.x * k / 6 + (i % 2) * 9, r.end.y), Color("#5c574e"), 1.4)
		if not _inside:                                # the doorway, and what comes out of it
			draw_rect(Rect2(c.x - W, c.y - 16, W * 2, 14), Color("#2a1712"))
			draw_rect(Rect2(c.x - W, c.y - 16, W * 2, 14), Color(1, .5, .16, .5 * glow))
			for k in 4: draw_colored_polygon(PackedVector2Array([c + Vector2(-W, -4), c + Vector2(W, -4), c + Vector2(W + 6 + k * 5, 16 + k * 13), c + Vector2(-W - 6 - k * 5, 16 + k * 13)]), Color(1, .56, .2, .075 * glow))
		for s in [-1, 1]:
			# a leaf, on its hinge at the pillar
			draw_set_transform_matrix(base * Transform2D(PI / 2 - s * .32, Vector2(s * W, 2)))
			draw_rect(Rect2(3, 1, W, 9), Color(0, 0, 0, .3))
			draw_rect(Rect2(-2, -5, W + 4, 10), ink)
			draw_rect(Rect2(0, -3, W, 6), Color("#8a5a32"))
			for k in [.12, .5, .88]: draw_rect(Rect2(W * k - 4, -5, 8, 10), Color("#5a5c66"))
			draw_set_transform_matrix(base)
			var p := Rect2(c.x + s * (W + 18) - 20, c.y - 27, 40, 40)
			draw_rect(Rect2(p.position + Vector2(7, 9), p.size), Color(0, 0, 0, .32))
			draw_rect(p.grow(2.6), ink)
			draw_rect(p, Color("#a8a194"))
			draw_rect(p.grow(-5), ink)
			draw_rect(p.grow(-6.5), Color("#938c80"))
			var m := p.get_center()                    # its bowl of fire
			draw_circle(m, 12, ink)
			draw_circle(m, 10, Color("#4a4c54"))
			draw_circle(m, 7.5, Color("#d9591c"))
			draw_circle(m + Vector2(sin(Run.time * 7 + s), cos(Run.time * 9)) * 1.4, 5 + sin(Run.time * 11 + s * 2) * .7, Color("#ffb347"))
			draw_circle(m, 2.4, Color("#fff2c4"))
			for k in 3: draw_circle(m, 26 + k * 13, Color(1, .6, .2, .05 * glow))
	draw_set_transform(Vector2.ZERO)


static func enter(world: GameWorld, i: int) -> void:
	var ex: Dictionary = world.zone.def.exits[i]
	Sound.play("door_open", middle(ex))
	world.enter_zone(ex.to, Vector2(ex.tx, ex.ty))

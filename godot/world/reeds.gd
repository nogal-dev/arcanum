class_name Reeds
extends Node2D
## The marsh's reeds, one by one (v0.124; where each stands comes from tools/carto/marsh.py reeds): they hide whoever is in them,
## are drawn again over people, shake when you run through them, and those round the camp burn, once and for ever.

static var zone: Zone
static var side := 121.0
static var at := PackedVector2Array()
static var kinds := PackedByteArray()
static var _grid := {}
static var _hot := PackedByteArray()      # which of them can burn
static var box := Rect2()                 # the picture of it burnt
## The fire: {} or {t, when: one time for each square, size, tex}. When it is over, or in a saved game, `burnt` is all there is.
static var fire := {}
static var burnt := false
static var _shaken := {}                  # reeds somebody has just run through: how much is left of it
var _over: Node2D
var _ash: Sprite2D

const SHADER := "shader_type canvas_item;
uniform sampler2D times : filter_linear;
uniform float now = 1000.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = now - texture(times, UV).r * 200.0 + (c.r - .15) * 5.0;
	float a = smoothstep(.0, 1.2, d);
	float edge = smoothstep(.0, .5, d) * (1.0 - smoothstep(1.0, 7.0, d));
	COLOR = vec4(mix(c.rgb, vec3(1.0, .42, .1), edge * .75), c.a * a);
}"


static func clear() -> void:
	zone = null
	fire = {}
	burnt = false


static func lay(z: Zone, already_burnt: bool) -> void:
	clear()
	if z.id != ReedData.ZONE: return
	zone = z
	burnt = already_burnt
	_shaken = {}
	if at.is_empty():
		var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/marsh/tufts.json"))
		side = q.side
		box = Rect2(Vector2(q.burnt[0], q.burnt[1]) * ReedData.T, Vector2(q.burnt[2], q.burnt[3]) * ReedData.T)
		var edge := PackedVector2Array()
		for i in range(0, q.burn.size(), 2): edge.append(Vector2(q.burn[i], q.burn[i + 1]) * ReedData.T)
		for i in range(0, q.at.size(), 3):
			var p := Vector2(q.at[i], q.at[i + 1]) * ReedData.T / 100.0
			var c := Vector2i(p / ReedData.T)
			if not _grid.has(c): _grid[c] = PackedInt32Array()
			_grid[c].append(at.size())
			at.append(p)
			kinds.append(int(q.at[i + 2]))
			_hot.append(1 if Geometry2D.is_point_in_polygon(p, edge) else 0)
	var n := Reeds.new()
	n.name = "Reeds"
	z.add_child(n)


## Those within r of p that still stand.
static func near(p: Vector2, r: float) -> Array:
	var out := []
	var a := Vector2i(((p - Vector2.ONE * r) / ReedData.T).floor())
	var b := Vector2i(((p + Vector2.ONE * r) / ReedData.T).floor())
	for y in range(a.y, b.y + 1):
		for x in range(a.x, b.x + 1):
			for i in _grid.get(Vector2i(x, y), []):
				if at[i].distance_squared_to(p) < r * r and not gone(i): out.append(i)
	return out


static func gone(i: int) -> bool: return _hot[i] == 1 and (burnt or not fire.is_empty() and fire.t > when(at[i]) + 1.0)
static func on() -> bool: return zone != null and is_instance_valid(zone) and Run.zone == zone
## Whoever stands here can't be made out, whatever light there is.
static func covers(p: Vector2) -> bool: return on() and near(p, ReedData.HIDE).size() >= ReedData.HIDE_BY
static func can_burn(p: Vector2) -> bool: return on() and not burnt and fire.is_empty() and near(p, 40).any(func(i): return _hot[i] == 1)


static func shake(p: Vector2) -> void:
	for i in near(p, 60): _shaken[i] = 1.0


# ---------------------------------------------------------------- the fire

static func _cell(p: Vector2) -> Vector2i: return Vector2i((p - box.position) / ReedData.T)
static func when(p: Vector2) -> float:
	if fire.is_empty(): return INF
	var c := _cell(p)
	if c.x < 0 or c.y < 0 or c.x >= fire.w or c.y >= fire.h: return INF
	return fire.when[c.y * fire.w + c.x]
static func burning(p: Vector2) -> bool:
	if fire.is_empty(): return false
	var k := when(p)
	return fire.t > k and fire.t < k + ReedData.BURNS


## It starts here, and everywhere else in its time: it jumps a path, never the water.
static func light(p: Vector2) -> void:
	var w_ := int(box.size.x / ReedData.T)
	var h_ := int(box.size.y / ReedData.T)
	var hot := PackedByteArray()
	hot.resize(w_ * h_)
	for i in at.size():
		if _hot[i] == 0: continue
		var c := _cell(at[i])
		if c.x >= 0 and c.y >= 0 and c.x < w_ and c.y < h_: hot[c.y * w_ + c.x] = 1
	var t := PackedFloat32Array()
	t.resize(w_ * h_)
	t.fill(INF)
	var from := _cell(p)
	var open := []
	for y in h_:
		for x in w_:
			if hot[y * w_ + x] == 1 and Vector2(x, y).distance_to(from) < 1.6:
				t[y * w_ + x] = 0.0
				open.append(Vector2i(x, y))
	var reach := ceili(ReedData.JUMP)
	while not open.is_empty():
		var best := 0
		for k in open.size(): if t[open[k].y * w_ + open[k].x] < t[open[best].y * w_ + open[best].x]: best = k
		var c: Vector2i = open[best]
		open.remove_at(best)
		var here: float = t[c.y * w_ + c.x]
		for dy in range(-reach, reach + 1):
			for dx in range(-reach, reach + 1):
				var n := c + Vector2i(dx, dy)
				var d := Vector2(dx, dy).length()
				if d == 0 or d > ReedData.JUMP or n.x < 0 or n.y < 0 or n.x >= w_ or n.y >= h_: continue
				var i := n.y * w_ + n.x
				if hot[i] == 0: continue
				var to := here + (d if d < 1.5 else d * 1.7) * (.7 + .6 * fposmod(sin(i * 12.9898) * 43758.5, 1.0)) / ReedData.SPREAD
				if to < t[i]:
					if t[i] == INF: open.append(n)
					t[i] = to
	# (for the picture: what lies round the reeds takes the time of the nearest)
	var im := Image.create(w_, h_, false, Image.FORMAT_RF)
	var last := 0.0
	for y in h_:
		for x in w_:
			var v: float = t[y * w_ + x]
			if v < INF: last = maxf(last, v)
			else:
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						if x + dx >= 0 and y + dy >= 0 and x + dx < w_ and y + dy < h_: v = minf(v, t[(y + dy) * w_ + x + dx])
			im.set_pixel(x, y, Color(minf(v, 199.0) / 200.0, 0, 0))
	fire = {"t": 0.0, "when": t, "w": w_, "h": h_, "tex": ImageTexture.create_from_image(im), "last": last, "p": p}


## A handful of its flames, for the light they give.
static func lights() -> Array:
	var out := []
	if fire.is_empty() or burnt or Run.P == null: return out
	var by := {}
	for y in fire.h:
		for x in fire.w:
			var k: float = fire.t - fire.when[y * fire.w + x]
			if k < 0 or k > ReedData.BURNS: continue
			var c := Vector2i(x / 6, y / 6)
			var p: Vector2 = box.position + Vector2(x + .5, y + .5) * ReedData.T
			if not by.has(c): by[c] = [Vector2.ZERO, 0]
			by[c][0] += p
			by[c][1] += 1
	var all := []
	for c in by: all.append([by[c][0] / by[c][1], 430.0, minf(1, .35 + by[c][1] * .07), null, "#ff8a3a"])
	all.sort_custom(func(a, b): return a[0].distance_squared_to(Run.P.position) < b[0].distance_squared_to(Run.P.position))
	return all.slice(0, 7)


static func update(dt: float) -> void:
	if not on(): return
	for i in _shaken.keys():
		_shaken[i] -= dt * 1.4
		if _shaken[i] <= 0: _shaken.erase(i)
	if fire.is_empty() or burnt: return
	fire.t += dt
	if fire.t > fire.last + ReedData.BURNS + 1: burnt = true


# ---------------------------------------------------------------- drawing

func _ready() -> void:
	z_index = 1
	_ash = Sprite2D.new()
	_ash.centered = false
	_ash.position = box.position
	_ash.scale = Vector2.ONE * ReedData.T / 64.0
	_ash.visible = false
	add_child(_ash)
	_over = Node2D.new()
	_over.z_index = 3
	_over.z_as_relative = false
	_over.draw.connect(_draw_over)
	add_child(_over)


func _process(_dt: float) -> void:
	if zone != get_parent() or Run.zone != zone: return
	if (burnt or not fire.is_empty()) and _ash.texture == null:
		_ash.texture = load("res://assets/marsh/burnt.webp")
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SHADER
		_ash.material = m
		if fire.is_empty(): _ash.material = null
		else: m.set_shader_parameter("times", fire.tex)
		_ash.visible = true
	if _ash.material != null: _ash.material.set_shader_parameter("now", 1000.0 if burnt else fire.t)
	_over.queue_redraw()


func _draw_over() -> void:
	if zone != get_parent() or Run.zone != zone or Run.P == null: return
	var tex: Texture2D = preload("res://assets/marsh/tufts.png")
	var done := {}
	var k := ReedData.T / 64.0
	var here := (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(60)
	var all := ([] if Tide.aboard() else [Run.P]) + Run.E.filter(func(e): return e.trouble == "" and e.def.has("person")) + Mates.people()
	for b in all:
		if not here.has_point(b.position): continue
		for i in near(b.position, 52):
			if done.has(i): continue
			done[i] = true
			var s: float = _shaken.get(i, 0.0)
			_over.draw_set_transform(at[i], sin(Run.time * 21 + i) * .16 * s, Vector2.ONE * k)
			_over.draw_texture_rect_region(tex, Rect2(-side / 2, -side / 2, side, side), Rect2((kinds[i] % 6) * side, (kinds[i] / 6) * side, side, side), Color(1, 1, 1, .93))
	for i in _shaken:
		if done.has(i): continue
		_over.draw_set_transform(at[i], sin(Run.time * 21 + i) * .16 * _shaken[i], Vector2.ONE * k)
		_over.draw_texture_rect_region(tex, Rect2(-side / 2, -side / 2, side, side), Rect2((kinds[i] % 6) * side, (kinds[i] / 6) * side, side, side))
	_over.draw_set_transform(Vector2.ZERO)
	if fire.is_empty() or burnt: return
	for y in fire.h:
		for x in fire.w:
			var v: float = fire.t - fire.when[y * fire.w + x]
			if v < 0 or v > ReedData.BURNS: continue
			var i: int = y * fire.w + x
			var p: Vector2 = box.position + Vector2(x + .5 + .3 * sin(i * 7.0), y + .5 + .3 * cos(i * 5.0)) * ReedData.T
			if not here.has_point(p): continue
			Hearth._flame(_over, p, 34 * sin(PI * clampf(v / ReedData.BURNS, 0, 1)) + 5, i * 1.7, .9)

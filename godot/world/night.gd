class_name Night
extends Node2D
## The dark of a quest's night (v0.118): where the light falls is what they see (Sight), so every light is drawn with the
## shadows of whatever hides you. The lights are painted, each cut out by what is in its way, on a small picture of what the
## screen shows; and that picture darkens the world, over everything but words. Since v0.172 it is also the light of every hour out of doors, with its own colours and town lights
## (Daytime). Any place can have it: Sight.night turns
## it on, and Sight.lights() says what shines.

## How much smaller than the world its picture is, and how far past what stops it a light still shows (the face of a block).
const FINE := .4
const DEEP := 26.0
## The dark itself; and the little you see round you, which nobody else does.
const DARK := Color(.125, .165, .3)
const YOURS := [170.0, .3, "#aebcff"]
const GLIMMER := .45
## Each edge of a cliff is a wall for the lights below it, and none for those above (one layer for each outline).
const LIP_LAYER := 20

const SHADER := "shader_type canvas_item;
render_mode blend_mul, unshaded;
void fragment() {
	vec2 p = TEXTURE_PIXEL_SIZE * 1.25;
	vec3 c = texture(TEXTURE, UV).rgb * .28;
	c += (texture(TEXTURE, UV + vec2(p.x, 0.)).rgb + texture(TEXTURE, UV - vec2(p.x, 0.)).rgb + texture(TEXTURE, UV + vec2(0., p.y)).rgb + texture(TEXTURE, UV - vec2(0., p.y)).rgb) * .12;
	c += (texture(TEXTURE, UV + p).rgb + texture(TEXTURE, UV - p).rgb + texture(TEXTURE, UV + vec2(p.x, -p.y)).rgb + texture(TEXTURE, UV + vec2(-p.x, p.y)).rgb) * .06;
	COLOR = vec4(min(c, vec3(1.)), 1.);
}"

## What shines too little to be seen by, for the eye only: the same as Sight.lights().
static var faint := Callable()
static var _shapes := {}      # the picture of a light, by how wide its beam is (0: all round)
var _view: SubViewport
var _ground: Node2D
var _shine: Node2D
var _box := Rect2()
var _kept := {}               # what a light that stays put is cut out by: found once
var _ray := PhysicsRayQueryParameters2D.new()
var _polys: Array = []


static func lay(zone: Zone) -> void:
	if zone.has_node("NightLight"): return
	var n := Night.new()
	n.name = "NightLight"
	zone.add_child(n)


func _ready() -> void:
	z_index = 6
	z_as_relative = false
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHADER
	material = m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_view = SubViewport.new()
	_view.disable_3d = true
	_view.world_2d = World2D.new()
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_ground = Node2D.new()
	_ground.draw.connect(func(): _ground.draw_rect(_box, DARK if Sight.night else Daytime.tint()))
	_view.add_child(_ground)
	_shine = Node2D.new()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_shine.material = add
	_shine.draw.connect(_draw_lights)
	_view.add_child(_shine)
	_lips()


## The edges of the cliffs, as walls for light, a hair outside: the face under them is lit.
func _lips() -> void:
	var zone: Zone = get_parent()
	if not Heights.has(zone) or not Heights.cut_(zone): return
	var o := Heights._outlines(zone)
	_polys = o.polys
	var by := {}
	for e in o.edges:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var many := maxi(1, ceili(a.distance_to(b) / 40.0))
		for i in many:
			var p := a.lerp(b, i / float(many))
			var q := a.lerp(b, (i + 1) / float(many))
			if Heights.way_at(zone, (p + q) / 2) >= 0: continue      # (a ramp: light goes up it like anybody)
			if not by.has(e[3]): by[e[3]] = PackedVector2Array()
			by[e[3]].append(p - e[2] * 7)
			by[e[3]].append(q - e[2] * 7)
	for k in by:
		var body := StaticBody2D.new()
		body.collision_mask = 0
		body.collision_layer = 1 << (LIP_LAYER + k)
		var cs := CollisionShape2D.new()
		var s := ConcavePolygonShape2D.new()
		s.segments = by[k]
		cs.shape = s
		body.add_child(cs)
		add_child(body)


func _process(_dt: float) -> void:
	var on := get_parent() == Run.zone and Run.P != null and (Sight.night or Daytime.tint() != Color.WHITE)
	visible = on
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on: return
	var back := get_viewport().get_canvas_transform().affine_inverse()
	var a := back * Vector2.ZERO
	_box = Rect2(a, back * get_viewport().get_visible_rect().size - a).grow(48)
	var size := Vector2i((_box.size * FINE).ceil())
	if _view.size != size: _view.size = size
	_view.canvas_transform = Transform2D(0, Vector2.ONE * FINE, 0, -_box.position * FINE)
	_ground.queue_redraw()
	_shine.queue_redraw()
	queue_redraw()
	# (what is said and written is over the dark)
	for b in Run.E + Mates.list: if b._labels != null and b._labels.z_as_relative:
		b._labels.z_as_relative = false
		b._labels.z_index = 7


func _draw() -> void:
	if _box.has_area(): draw_texture_rect(_view.get_texture(), _box, false)


## A light's own picture: how it falls off, the same way Sight counts it.
static func shape(half: float) -> ImageTexture:
	var k := snappedf(half, .01)
	if _shapes.has(k): return _shapes[k]
	var n := 192
	var im := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var v := Vector2(x + .5, y + .5) / n * 2 - Vector2.ONE
			var f := Sight.fade(1 - v.length())
			if half < 0: f = smoothstep(0, 1, 1 - v.length())      # (one with no edge at all: windows, and what you see round you)
			if half > 0: f *= Sight.beam(absf(v.angle()), half)
			im.set_pixel(x, y, Color(f, f, f, 1))
	_shapes[k] = ImageTexture.create_from_image(im)
	return _shapes[k]


func _draw_lights() -> void:
	var see := _box.grow(30)
	if not Sight.night:
		_by_hour(see)
		return
	_paint([Run.P.position, YOURS[0], YOURS[1], null, YOURS[2]], false)
	for l in Sight.lights():
		if see.grow(l[1]).has_point(l[0]): _paint(l, true)
	if faint.is_valid():
		for l in faint.call(): if see.grow(l[1]).has_point(l[0]): _paint(l, true)
	for p in Run.PR:
		if p.team == "player" and p.el != "" and not SightData.GLOWS.has(p.el): _paint([Vector2(p.x, p.y), SightData.GLIMMER, GLIMMER, null, MagicData.ELEMENTS[p.el].c], false)
	if Engine.get_process_frames() % 240 == 0:
		for k in _kept.keys(): if Run.time - _kept[k].t > 4: _kept.erase(k)


## Outside a quest's night: what you see round you, the lamps of the place, and what you and they carry, as much as the hour lets it shine.
func _by_hour(see: Rect2) -> void:
	var k := Daytime.glow()
	if k <= 0: return
	_paint([Run.P.position, DaytimeData.YOURS[0], DaytimeData.YOURS[1] * k, null, DaytimeData.YOURS[2], -1.0], false)
	for l in Daytime.lights(see): _paint(l, l[1] < 260 and l[1] > 200)
	for l in Sight.lights():
		if not see.grow(l[1]).has_point(l[0]): continue
		var q: Array = l.duplicate()
		q[2] *= k
		_paint(q, true)
	for p in Run.PR + Run.EO:
		var el: String = p.get("el", "") if p is Dictionary else p.el
		if el != "" and MagicData.ELEMENTS.has(el): _paint([Vector2(p.x, p.y), SightData.GLIMMER * 1.4, GLIMMER * k, null, MagicData.ELEMENTS[el].c], false)


## One light: a fan of triangles from it to whatever stops it, with its own picture over.
func _paint(l: Array, shadows: bool) -> void:
	var p: Vector2 = l[0]
	var reach: float = l[1]
	var half: float = l[5] if l.size() > 5 else 0.0
	var turn: float = l[3] if l[3] != null else 0.0
	var fan: PackedVector2Array
	if not shadows:
		fan = PackedVector2Array()
		for i in 25: fan.append(Vector2.from_angle(i * TAU / 24) * reach * 1.01)
	elif half > 0: fan = _fan(p, reach, turn - half, turn + half, .07)
	elif reach < 100: fan = _fan(p, reach, 0, TAU, .16)      # (the little a lantern lights round whoever carries it)
	else:
		var key := Vector3(roundf(p.x * 2), roundf(p.y * 2), roundf(reach))
		if not _kept.has(key): _kept[key] = {"fan": _fan(p, reach, 0, TAU, .055), "t": 0.0}
		_kept[key].t = Run.time
		fan = _kept[key].fan
	var n := fan.size()
	if n < 3: return
	var at := PackedVector2Array([p])
	var uv := PackedVector2Array([Vector2(.5, .5)])
	var back := Transform2D(-turn, Vector2.ZERO)
	for v in fan:
		at.append(p + v)
		uv.append((back * v) / (2 * reach) + Vector2(.5, .5))
	var idx := PackedInt32Array()
	for i in range(1, n): idx.append_array(PackedInt32Array([0, i, i + 1]))
	var c := Color(l[4])
	var cols := PackedColorArray([Color(c.r * l[2], c.g * l[2], c.b * l[2])])
	RenderingServer.canvas_item_add_triangle_array(_shine.get_canvas_item(), idx, at, cols, uv, PackedInt32Array(), PackedFloat32Array(), shape(half).get_rid())


## How far each ray gets, from one angle to another, looking closer wherever something begins or ends.
func _fan(p: Vector2, reach: float, from: float, to: float, step: float) -> PackedVector2Array:
	var n := maxi(6, ceili((to - from) / step))
	var far := reach / cos((to - from) / n / 2)
	_ray.from = p
	_ray.collision_mask = Zone.L_MAGIC
	for k in _polys.size(): if Geometry2D.is_point_in_polygon(p, _polys[k]): _ray.collision_mask |= 1 << (LIP_LAYER + k)
	var space := (get_parent() as Zone).get_world_2d().direct_space_state
	var out := PackedVector2Array()
	var la := 0.0
	var ld := 0.0
	for i in n + 1:
		var a := from + (to - from) * i / n
		var d := _to(space, p, a, far)
		if i > 0 and absf(d - ld) > 30:
			var lo := la
			var hi := a
			var dl := ld
			var dh := d
			for q in 4:
				var m := (lo + hi) / 2
				var dm := _to(space, p, m, far)
				if absf(dm - dl) < absf(dm - dh):
					lo = m
					dl = dm
				else:
					hi = m
					dh = dm
			out.append(Vector2.from_angle(lo) * dl)
			out.append(Vector2.from_angle(hi) * dh)
		out.append(Vector2.from_angle(a) * d)
		la = a
		ld = d
	return out


func _to(space: PhysicsDirectSpaceState2D, p: Vector2, a: float, far: float) -> float:
	_ray.to = p + Vector2.from_angle(a) * far
	var hit := space.intersect_ray(_ray)
	if hit.is_empty(): return far
	var past: float = 3.0 if (hit.collider as CollisionObject2D).collision_layer >= 1 << LIP_LAYER else DEEP
	return minf(far, p.distance_to(hit.position) + past)

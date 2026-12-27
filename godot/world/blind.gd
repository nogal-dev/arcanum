class_name Blind
extends Node2D
## What the blind lantern does to what you see (v0.127): the light goes out round you, and whoever is near is only their shape.

const SHADER := "shader_type canvas_item;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() { COLOR = vec4(tint.rgb, texture(TEXTURE, UV).a * tint.a); }"

var _shapes: Node2D
var _k := 0.0
static var _hole: GradientTexture2D


static func lay(zone: Zone) -> void:
	var b := Blind.new()
	b.name = "Blind"
	b.z_index = 6
	b.z_as_relative = false
	zone.add_child(b)


func _ready() -> void:
	if _hole == null:
		var g := Gradient.new()
		g.set_color(0, Color(.02, .03, .07, .34))
		g.set_color(1, Color(.02, .03, .07, .9))
		g.add_point(.3, Color(.02, .03, .07, .5))
		_hole = GradientTexture2D.new()
		_hole.gradient = g
		_hole.fill = GradientTexture2D.FILL_RADIAL
		_hole.fill_from = Vector2(.5, .5)
		_hole.fill_to = Vector2(1, .5)
		_hole.width = 256
		_hole.height = 256
	_shapes = Node2D.new()
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHADER
	_shapes.material = m
	_shapes.draw.connect(_draw_shapes)
	add_child(_shapes)


func _process(dt: float) -> void:
	_k = move_toward(_k, 1.0 if Artifacts.dark() and get_parent() == Run.zone else 0.0, dt * 2.5)
	visible = _k > 0 and Run.P != null
	if not visible: return
	queue_redraw()
	_shapes.queue_redraw()


func _draw() -> void:
	var r := 1500.0
	draw_texture_rect(_hole, Rect2(Run.P.position - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, _k))


func _draw_shapes() -> void:
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "" or not e.visible: continue
		var a := _seen(e.position)
		if a <= 0: continue
		var c := Color("#8fb4ff", a * (.8 if e.aggro else .55)) if not e.aggro else Color("#ff9ab0", a * .8)
		if e.def.has("person"): _person(e._picture(), e.position, e.rotation_face, c)
		else: _shapes.draw_circle(e.position, StoneArt.edge(e) * .8 if StoneArt.is_it(e) else e.r + 2, c, true, -1, true)
	for m: Mate in Mates.list: _person(Mate.pic(m.id, ""), m.position, m.look, Color("#8fffd0", .5 * _seen(m.position)))


func _seen(p: Vector2) -> float: return _k * (1 - smoothstep(ArtifactData.DARK_SEES * .7, ArtifactData.DARK_SEES, p.distance_to(Run.P.position)))


func _person(t: Texture2D, p: Vector2, face: float, c: Color) -> void:
	if t == null or c.a <= 0: return
	_shapes.draw_set_transform(p, face + PI / 2, Vector2.ONE * Player.SPR)
	_shapes.draw_texture(t, Vector2(-71, -72), c)
	_shapes.draw_set_transform(Vector2.ZERO)

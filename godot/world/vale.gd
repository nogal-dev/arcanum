class_name Vale
extends Node2D
## What moves in the Cinder Road's valley (v0.132, docs/zona-ceniza.md): the lava that comes out of the volcano's flank, the old bridge
## over it, the springs that blow, each at its own time, and the one chimney of the buried village that still smokes. The places come
## with the zone's map ("ash", from tools/carto/ash.py). It is only to be seen: what the springs do to you, and which are stopped, is Spout's.

const DIR := "res://assets/cinder/"
## The springs that blow: seconds from one time to the next, how long it lasts, how high (in units). The same order as the map's.
const JETS := [[17.0, 4.2, 210.0], [7.0, 1.6, 90.0], [9.0, 1.8, 100.0], [8.0, 1.5, 84.0], [11.0, 2.0, 110.0], [8.6, 1.6, 92.0], [7.6, 1.7, 150.0]]
const WARN := 1.6                     # it bubbles this long before
const PUFF := 5.0
const FAR := 1300.0
const STEAM := Color(.95, .95, .93)

static var _soft: Texture2D

var ash: Dictionary
var t := 0.0
var _air: Node2D


static func lay(zone: Zone) -> void:
	if not zone.map.has("ash"): return
	var v := Vale.new()
	v.name = "Vale"
	v.ash = zone.map.ash
	v.z_index = 1
	zone.add_child(v)


## Where a jet is in its round: from 0 to 1 while it blows, below 0 (from -1) while it bubbles before it, 2 while it is quiet.
static func jet(i: int, at: float) -> float:
	var j: Array = JETS[i % JETS.size()]
	var k := fmod(at + i * 2.7, j[0])
	if k < j[1]: return k / j[1]
	return (k - j[0]) / WARN if k > j[0] - WARN else 2.0


func _ready() -> void:
	if _soft == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0, .45, 1])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, .55), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(.5, .5)
		tex.fill_to = Vector2(1, .5)
		tex.width = 64
		tex.height = 64
		_soft = tex
	var q: Array = ash.lava
	var pane := ColorRect.new()
	pane.name = "LavaFlow"
	pane.position = Vector2(q[0], q[1])
	pane.size = Vector2(q[2], q[3])
	pane.z_as_relative = false
	pane.z_index = -9
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/ash_lava.gdshader")
	m.set_shader_parameter("plan", load(DIR + "lava.png"))
	m.set_shader_parameter("squares", pane.size / 48.0)
	m.set_shader_parameter("cold", 1.0 if Porter.cold() else 0.0)
	pane.material = m
	add_child(pane)
	var bridge := Sprite2D.new()
	bridge.name = "Bridge"
	bridge.texture = load(DIR + "bridge.webp")
	bridge.position = Vector2(ash.bridge[0], ash.bridge[1])
	bridge.rotation_degrees = ash.bridge[2]
	bridge.scale = Vector2.ONE * (7.2 * 48.0 / bridge.texture.get_width())
	bridge.z_as_relative = false
	bridge.z_index = -8
	add_child(bridge)
	_air = Node2D.new()
	_air.z_as_relative = false
	_air.z_index = 7                                          # over people and roofs
	_air.draw.connect(_steam)
	add_child(_air)


func _process(dt: float) -> void:
	if Run.mode != "play": return
	t += dt
	queue_redraw()
	_air.queue_redraw()
	_air.modulate = Daytime.tint()


## The valley's gate, in the volcano's side.
const GATE := [229.0, 50.0]


func _near(p: Vector2) -> bool: return Run.P != null and Run.P.position.distance_to(p) < FAR
func _blob(c: CanvasItem, p: Vector2, r: float, col: Color) -> void: c.draw_texture_rect(_soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, col)


## On the ground: the water that wells up in a vent's mouth, and what falls round it.
func _draw() -> void:
	var g := Vector2(GATE[0], GATE[1]) * 48
	if _near(g): AshArt.put(self, "gate-out-down" if Porter.cold() else "gate-out-up", g, PI / 2, 1.12)      # (the valley's gate, that the lava comes out of)
	for i in ash.vents.size():
		var v: Array = ash.vents[i]
		var p := Vector2(v[0], v[1])
		if not _near(p): continue
		var k := Spout.jet(i)
		if k > 1: continue
		var r: float = v[2] * 48
		var up := clampf(k + 1, 0, 1) if k < 0 else 1.0 - k * k
		draw_circle(p, r * .92 * up, Color(.47, .74, .74, .85 * up))
		for b in 7:
			var a: float = b * 2.4 + i
			var h := fmod(t * 1.7 + b * .37, 1.0)
			draw_circle(p + Vector2(cos(a), sin(a)) * r * .62 * up, r * (.06 + .14 * h), Color(.93, .97, .95, (1 - h) * up))
		if k < 0: continue
		draw_circle(p, r * 1.75, Color(.45, .55, .50, .16 * (1 - k)))
		for b in 14:      # it falls round the mouth and leaves the stone wet for a moment
			var a: float = b * 2.399 + i
			var h := fmod(k * 3 + b * .213, 1.0)
			draw_arc(p + Vector2(cos(a), sin(a)) * r * (1.2 + .8 * fmod(b * .618, 1.0)), 2 + 9 * h, 0, TAU, 12, Color(.85, .95, .95, .55 * (1 - h) * (1 - k * .5)), 1.5)


## In the air: steam over the pools, the jets, the chimney's smoke and what the lava throws up.
func _steam() -> void:
	for i in ash.pools.size():
		var v: Array = ash.pools[i]
		var p := Vector2(v[0], v[1])
		if not _near(p): continue
		for b in 4:
			var h := fmod(t / PUFF + b * .25 + i * .13, 1.0)
			var off := Vector2(sin(b * 2.1 + i) * v[2] * 20 + h * 22, cos(b * 3.3 + i) * v[2] * 14 - h * 46)
			_blob(_air, p + off, v[2] * (14 + 26 * h), Color(STEAM, .20 * sin(h * PI)))
	for i in ash.vents.size():
		var v: Array = ash.vents[i]
		var p := Vector2(v[0], v[1])
		if not _near(p): continue
		var k := Spout.jet(i)
		var r: float = v[2] * 48
		var tall: float = JETS[i % JETS.size()][2] * Spout.high(i)
		if k > 1 or k < 0:      # between times, a thread of steam
			if Spout.stopped(i): continue
			for b in 3:
				var h := fmod(t / 3.4 + b / 3.0, 1.0)
				_blob(_air, p + Vector2(h * 16 + sin(t + b) * 3, -h * 52), r * (.35 + .5 * h), Color(STEAM, .16 * sin(h * PI)))
			continue
		var up := tall * minf(1, k * 7) * (1 - smoothstep(.72, 1.0, k))
		var fade := 1 - smoothstep(.8, 1.0, k)
		# its shadow on the pale stone, toward the south-east like everybody's
		for b in 7:
			var h := b / 7.0
			_blob(_air, p + Vector2(.8, .75) * up * .7 * h + Vector2(r, r) * .3, r * (.7 + .5 * h), Color(.24, .17, .12, .20 * fade))
		# seen from above, a column comes toward you: it leans away from the middle a little and opens as it rises
		for b in 16:
			var h := fmod(b / 16.0 + t * 1.9, 1.0)
			var at := p + Vector2(sin(b * 5.1 + t * 7) * r * .26 * (1 + h), -up * h)
			_blob(_air, at, r * (.5 + .85 * h), Color(.40, .68, .74, (.55 - .25 * h) * fade))
			_blob(_air, at + Vector2(-r * .12, -r * .1), r * (.3 + .5 * h), Color(.93, .99, 1, (.8 - .35 * h) * fade))
		for b in 18:
			var h := fmod(b * .618 + t * 1.3, 1.0)
			var a: float = b * 2.399
			var q := p + Vector2(cos(a) * r * (.3 + 1.7 * h), sin(a) * r * .9 * h - up * 4 * h * (1 - h) * (.7 + .3 * sin(b)))
			_air.draw_circle(q, 3.4 - 1.4 * h, Color(.36, .60, .66, .7 * fade * (1 - h * h)))
			_air.draw_circle(q - Vector2(.6, .8), 2.2 - 1.0 * h, Color(.95, 1, 1, .95 * fade * (1 - h * h)))
		for b in 6:
			var h := fmod(b / 6.0 + t * .4, 1.0)
			_blob(_air, p + Vector2(h * 60 + sin(b * 2.0) * r * .5, -up * .8 - h * 50), r * (.7 + 1.2 * h), Color(STEAM, .30 * sin(h * PI) * fade))
	var s := Vector2(ash.smoke[0], ash.smoke[1])
	if _near(s):
		for b in 14:
			var h := fmod(t / 9.0 + b / 14.0, 1.0)
			var at := s + Vector2(h * h * 130 + sin(h * 6 + b) * 5, -h * 230)
			# (he burns damp wood, so that it shows)
			_blob(_air, at + Vector2(4, 6), 10 + 34 * h, Color(.1, .09, .1, .34 * sin(minf(1, h * 1.25 + .08) * PI)))
			_blob(_air, at, 9 + 32 * h, Color(.86, .84, .82, .62 * sin(minf(1, h * 1.25 + .08) * PI)))
	var l := Vector2(ash.lake[0], ash.lake[1])
	if _near(l) and not Porter.cold():
		for b in 14:      # sparks over the lake
			var h := fmod(t * .23 + b * .618, 1.0)
			var a: float = b * 2.399 + floorf(t * .23 + b * .618) * 1.7
			var at: Vector2 = l + Vector2(cos(a), sin(a) * .5) * ash.lake[2] * sqrt(fmod(b * .37 + .1, 1.0)) * .8
			_air.draw_circle(at + Vector2(h * 18 + sin(h * 9 + b) * 4, -h * 64), 2.0 * (1 - h * .6), Color(1, .62 - .3 * h, .2, sin(h * PI) * .9))

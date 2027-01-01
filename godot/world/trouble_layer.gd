class_name TroubleLayer
extends Node2D
## How troubles look in the world: each one is a scene of its own (EndingScene, SlideScene, CartScene), made here. A layer over everything holds the bar and the bubbles.

var over: Node2D


func _ready() -> void:
	z_index = 1
	over = Node2D.new()
	over.z_index = 8      # (over the fog)
	over.visibility_layer = GameWorld.LABELS  # left out of the book's pictures
	over.draw.connect(_over)
	add_child(over)


func _process(_dt: float) -> void:
	over.queue_redraw()
	_scenes()


var _scene_zone := ""
var _scene_save: Dictionary = {}


## The zone's scene troubles (the cart in the mud...), each its own node, made again when you change zones or games.
func _scenes() -> void:
	if Save.d.zone == _scene_zone and is_same(Save.d, _scene_save): return
	_scene_zone = Save.d.zone
	_scene_save = Save.d
	for c in get_children():
		if c is TroubleScene:
			c.remove_from_group("marked")
			c.queue_free()
	for d in TroubleData.TROUBLES:
		if d.zone == Save.d.zone:
			var s: TroubleScene = {"rockslide": SlideScene, "cartmud": CartScene, "frozenwell": WellScene, "dryfield": FieldScene, "fogroad": FogScene, "farmfire": FarmScene}[d.id].new()
			add_child(s)
			s.setup(d)


## Over everything: the fire's bar and countdown, and speech bubbles (left out of the book's pictures).
func _over() -> void:
	if Run.quiet: return
	var t: Dictionary = Run.trouble
	if not t.is_empty() and t.def.zone == Save.d.zone and t.after < 0:
		var k := Troubles.kind_of(t.def)
		var a: Array = t.def.area
		var bw := 200.0
		var bx: float = t.def.x - bw / 2
		var by: float = a[1] - 56
		var danger: bool = t.v >= 100
		Look.rrect(over, Rect2(bx - 2, by - 2, bw + 4, 14), 7, Color(0, 0, 0, .67))
		var c := (Color("#ff4030") if sin(Run.time * 10) > 0 else Color("#ff9a40")) if danger else Color(k.get("color", "#ff8a3a"))
		if t.v > 0: Look.rrect(over, Rect2(bx, by, maxf(10, bw * t.v / 100), 10), 5, c)
		var name := Troubles.T(t.def.name)
		var s := Troubles.cap(Troubles.T(k.danger)).format({"name": name, "n": ceili(k.grace - t.down)}) if danger else "%s · %s" % [Troubles.T(k.bar), Troubles.cap(name)]
		Look.wtext(over, Look.BODY_BOLD, 14, s, Vector2(t.def.x, by - 8), Color.WHITE)
	var b: Dictionary = Run.bubble
	if b.is_empty(): return
	for n in WorldData.ZONES[Save.d.zone].get("npcs", []):
		if n.id == b.who: _bubble(ZoneMarks.where(n) + Vector2(0, -50), b.text, minf(1, b.t * 3))


## A speech bubble over someone, pointing down at them.
func _bubble(at: Vector2, text: String, alpha: float) -> void: bubble_on(over, at, text, alpha)


static func bubble_on(over: CanvasItem, at: Vector2, text: String, alpha: float) -> void:
	var f := Look.BODY_BOLD
	var lines := _wrap(f, text, 230)
	var w := 0.0
	for l in lines: w = maxf(w, f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
	w += 22
	var h := lines.size() * 18 + 12.0
	var paper := Color("#f6efdc", alpha)
	var ink := Color("#3a2c20", alpha)
	var r := Rect2(at.x - w / 2, at.y - h, w, h)
	Look.rrect(over, r.grow(2), 9, ink)
	Look.rrect(over, r, 8, paper)
	over.draw_colored_polygon(PackedVector2Array([at + Vector2(-9, -1), at + Vector2(9, -1), at + Vector2(0, 11)]), ink)
	over.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -2), at + Vector2(6, -2), at + Vector2(0, 8)]), paper)
	for i in lines.size():
		var lw := f.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		over.draw_string(f, Vector2(at.x - lw / 2, at.y - h + 20 + i * 18), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#3a2210", alpha))


static func _wrap(f: Font, text: String, max_w: float) -> Array:
	var out := []
	var cur := ""
	for word in text.split(" "):
		var nx := word if cur == "" else cur + " " + word
		if cur != "" and f.get_string_size(nx, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > max_w:
			out.append(cur)
			cur = word
		else: cur = nx
	if cur != "": out.append(cur)
	return out


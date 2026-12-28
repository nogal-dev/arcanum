class_name BeastBeside
extends Control
## A creature and you, side by side at their true sizes, in pencil (the owner's idea, v0.159): the first time, the pencil goes over the page and
## draws them; from then on they are there. Your lower half is a stand-in (tools/front/legs.py) until the Cartographer has people down to their feet.

const FIRST := .85         # seconds: it, you, and the measures
const SECOND := .85
const LAST := .35
## Pixels as tall as a human mage in the creatures' portraits (tools/carto/foe_fronts.py keeps them all on one frame).
const FRAME_MAGE := 276.9
const MARK := Color("#8a4a1c")
const LEAD := Color("#3b2a1c")

static var _them := {}
static var _you := {}
var id := ""
var t := 99.0
var _it: TextureRect
var _me: TextureRect


static func T(s: String) -> String: return TranslationServer.translate(s)
static func can(who: String) -> bool: return BestiaryPages.FRONTS.has(who) and Bestiary.sized(who) == 3


static func of(who: String, fresh: bool) -> BeastBeside:
	var c := BeastBeside.new()
	c.id = who
	if fresh: c.t = 0.0
	c.custom_minimum_size = Vector2(Kit.px(440), Kit.px(400))
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## The creature from the front, cut to itself, and how tall and wide it is in human mages.
static func them(who: String) -> Dictionary:
	if not _them.has(who):
		var im: Image = load("res://assets/foes/front-%s.webp" % who).get_image()
		if im.is_compressed(): im.decompress()
		im = im.get_region(im.get_used_rect())
		im.generate_mipmaps()
		_them[who] = {"tex": ImageTexture.create_from_image(im), "size": Vector2(im.get_size()) / FRAME_MAGE}
	return _them[who]


## You from the front, whole: your portrait, with a robe's skirt and boots under it.
static func you() -> Dictionary:
	var race: String = Save.d.get("race", "human")
	var n := Player.art(race, str(Save.d.get("robe", "purple")))
	if not _you.has(n):
		var bust: Image = load("res://assets/people/portraits/%s.png" % n).get_image()
		if bust.is_compressed(): bust.decompress()
		bust.convert(Image.FORMAT_RGBA8)
		bust = bust.get_region(bust.get_used_rect())
		var low := bust.get_region(Rect2i(0, bust.get_height() - 60, bust.get_width(), 60)).get_used_rect()
		var legs: Image = load("res://assets/front/legs.webp").get_image()
		if legs.is_compressed(): legs.decompress()
		legs.convert(Image.FORMAT_RGBA8)
		var k := low.size.x / 462.0 * .98
		var tall: float = {"dwarf": .66, "halfling": .8}.get(race, 1.0)
		legs.resize(roundi(legs.get_width() * k), roundi(legs.get_height() * k * tall), Image.INTERPOLATE_LANCZOS)
		var w := maxi(bust.get_width(), legs.get_width())
		var top := bust.get_height() - 26
		var im := Image.create_empty(w, top + legs.get_height(), false, Image.FORMAT_RGBA8)
		im.blend_rect(legs, Rect2i(Vector2i.ZERO, legs.get_size()), Vector2i((w - bust.get_width()) / 2 + low.get_center().x - legs.get_width() / 2, top))
		im.blend_rect(bust, Rect2i(Vector2i.ZERO, bust.get_size()), Vector2i((w - bust.get_width()) / 2, 0))
		im = im.get_region(im.get_used_rect())
		im.generate_mipmaps()
		var h: float = SizeData.RACES.get(race, SizeData.MAGE) / SizeData.MAGE
		_you[n] = {"tex": ImageTexture.create_from_image(im), "size": Vector2(h * im.get_width() / im.get_height(), h)}
	return _you[n]


func _ready() -> void:
	_it = _sketch(them(id).tex)
	_me = _sketch(you().tex)
	resized.connect(_lay)
	_lay()
	if t < 1:
		Sound.play("page")
		set_process(true)
	else: set_process(false)


func _sketch(tex: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.show_behind_parent = true
	var m := ShaderMaterial.new()
	m.shader = preload("res://ui/pencil.gdshader")
	r.material = m
	add_child(r)
	return r


func _lay() -> void:
	var a: Vector2 = them(id).size
	var b: Vector2 = you().size
	var room := size - Vector2(Kit.px(24), Kit.px(76))
	var k := minf(room.x / (a.x + b.x + .3), room.y / maxf(a.y, b.y))
	var ground := size.y - Kit.px(50)
	var from := (size.x - (a.x + b.x + .3) * k) / 2
	_it.size = a * k
	_it.position = Vector2(from, ground - a.y * k)
	_me.size = b * k
	_me.position = Vector2(from + (a.x + .3) * k, ground - b.y * k)
	for r: TextureRect in [_it, _me]: r.material.set_shader_parameter("box", r.size)
	_show()


func _process(dt: float) -> void:
	t += minf(dt, .05)
	_show()
	if t > FIRST + SECOND + LAST: set_process(false)


func _show() -> void:
	_it.material.set_shader_parameter("done", clampf(t / FIRST, 0, 1))
	_me.material.set_shader_parameter("done", clampf((t - FIRST) / SECOND, 0, 1))
	queue_redraw()


func _draw() -> void:
	var ground := _it.position.y + _it.size.y
	draw_line(Vector2(Kit.px(4), ground + 2), Vector2(size.x - Kit.px(4), ground), Color(LEAD, .6), 1.6, true)
	var f := clampf((t - FIRST - SECOND) / LAST, 0, 1)
	if f > 0:
		var fs := Kit.fs(15)
		var tall := Measures.tall(id)
		var top := _it.position.y
		var mine := _me.position.y
		# (each says its height at its own end, so that two of a height don't write over each other)
		draw_dashed_line(Vector2(Kit.px(4), top), Vector2(_it.position.x + _it.size.x, top), Color(MARK, .7 * f), 1, 5)
		draw_string(Look.BODY_ITALIC, Vector2(Kit.px(4), top - Kit.px(5)), Measures.metres(tall), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(MARK, f))
		draw_dashed_line(Vector2(_me.position.x, mine), Vector2(size.x - Kit.px(4), mine), Color(MARK, .7 * f), 1, 5)
		draw_string(Look.BODY_ITALIC, Vector2(0, mine - Kit.px(5)), Measures.metres(_me.size.y / _it.size.y * them(id).size.y * SizeData.MAGE), HORIZONTAL_ALIGNMENT_RIGHT, size.x - Kit.px(4), fs, Color(MARK, f))
		draw_string(Look.BODY_ITALIC, Vector2(_me.position.x, ground + Kit.px(22)), T(SizeData.ME), HORIZONTAL_ALIGNMENT_CENTER, _me.size.x, fs, Color(LEAD, f))
		var y := ground + Kit.px(16)
		var x0 := _it.position.x
		var x1 := x0 + _it.size.x
		draw_line(Vector2(x0, y), Vector2(x1, y), Color(MARK, .8 * f), 1, true)
		for x: float in [x0, x1]: draw_line(Vector2(x, y - 5), Vector2(x, y + 5), Color(MARK, .8 * f), 1, true)
		draw_string(Look.BODY_ITALIC, Vector2(x0 - Kit.px(40), y + Kit.px(19)), Measures.metres(Measures.wide(id)), HORIZONTAL_ALIGNMENT_CENTER, x1 - x0 + Kit.px(80), fs, Color(MARK, f))
	# the pencil, going over what it draws
	if t < FIRST + SECOND: _pencil(_it if t < FIRST else _me, fmod(t, FIRST) / (FIRST if t < FIRST else SECOND))


func _pencil(on: TextureRect, f: float) -> void:
	var rows := 6.0
	var o := clampf(f * 1.55 if f < .645 else (f - .34) * 1.55, 0, .999) * rows
	var x := fmod(o, 1.0)
	if int(o) % 2 == 1: x = 1 - x
	var tip := on.position + Vector2(x, (floorf(o) + .5 + .3 * sin(t * 60)) / rows) * on.size
	var way := Vector2(.62, -.78)
	var side := way.orthogonal() * Kit.px(5)
	var neck := tip + way * Kit.px(15)
	var end := tip + way * Kit.px(92)
	draw_colored_polygon([neck + side, neck - side, end - side, end + side], Color("#7a3b2a"))
	draw_colored_polygon([tip, neck - side, neck + side], Color("#d9b98a"))
	draw_colored_polygon([tip, tip + (neck - tip) * .35 - side * .35, tip + (neck - tip) * .35 + side * .35], LEAD)
	draw_line(neck, end, Color("#96503c"), Kit.px(3), true)
	draw_polyline([tip, neck - side, end - side, end + side, neck + side, tip], Color("#2a1a12"), 1.4, true)


## What you know of a creature's size, and how you write it.
class Measures:
	static func T(s: String) -> String: return TranslationServer.translate(s)
	static func tall(who: String) -> float: return SizeData.TALL[who] / 100.0 * SizeData.MAGE
	static func wide(who: String) -> float: return SizeData.WIDE.get(who, 0.0) * SizeData.SQUARE


	static func varies(who: String) -> float:
		if Bestiary.tier(who) == "boss" or BestiaryData.ONCE.has(who): return 0.0
		return SizeData.PEOPLE_VARY if not SizeData.WIDE.has(who) else SizeData.VARIES


	static func mine() -> float: return SizeData.RACES.get(Save.d.get("race", "human"), SizeData.MAGE)


	## Beside you, by eye.
	static func eye(who: String) -> String:
		for q in SizeData.BY_EYE: if tall(who) / mine() <= q[0]: return T(q[1])
		return ""


	static func _n(m: float) -> String:
		if m < 1: return str(roundi(m * 20) * 5)
		var s := "%.1f" % (roundf(m * 10) / 10)
		return s.replace(".", ",") if TranslationServer.get_locale().begins_with("es") else s


	static func _unit(m: float) -> String: return T("centimetres") if m < 1 else T("metres")


	static func metres(m: float) -> String: return "%s %s" % [_n(m), "cm" if m < 1 else "m"]


	## "some 2.5 metres", or once you are sure, "between 2.4 and 2.7 metres".
	static func say(m: float, by: float) -> String:
		var a := m * (1 - by)
		var b := m * (1 + by)
		if by <= 0 or _n(a) == _n(b): return T(SizeData.SOME).format({"a": _n(m), "unit": _unit(m)})
		if a < 1 and b >= 1: return T(SizeData.BETWEEN).format({"a": metres(a), "b": _n(b), "unit": _unit(b)})
		return T(SizeData.BETWEEN).format({"a": _n(a), "b": _n(b), "unit": _unit(b)})

class_name TroubleLayer
extends Node2D
## How troubles look in the world, the still part: the building in its damage state (intact, scorched, burnt,
## ruins: the Cartographer's pictures over the zone's, fading from one to the next as the fire grows), and the marks
## each element leaves on what it saved, made of the Cartographer's stamps (puddles, sand, frost, mud, ash, rubble).
## A trouble without art from the Cartographer falls back to marks drawn in code. Everything that moves (fire,
## smoke, light, steam, embers) is TroubleFX, a child. A layer over everything holds the fire's bar and bubbles.

var over: Node2D
var fx: TroubleFX
var house: Array = []  # per state (the one below, the one fading in): its base, the element's marks on it, its roof, the marks on the roof
var groups: Array = []  # each state's base and roof fade together, so the inside never shows through the roof


func _ready() -> void:
	z_index = 1
	for g in 2:
		var cg := CanvasGroup.new()
		cg.show_behind_parent = true  # under the marks drawn here
		cg.visible = false
		add_child(cg)
		groups.append(cg)
		for k in 4:
			var s := Sprite2D.new()
			s.centered = false
			s.scale = Vector2.ONE * TroubleArt.SCALE
			cg.add_child(s)
			house.append(s)
	fx = TroubleFX.new()
	add_child(fx)
	over = Node2D.new()
	over.z_index = 5
	over.visibility_layer = GameWorld.LABELS  # left out of the book's pictures
	over.draw.connect(_over)
	add_child(over)


func _process(_dt: float) -> void:
	queue_redraw()
	over.queue_redraw()
	_house()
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
		if d.zone == Save.d.zone and d.has("scene") and (d.id in ["rockslide", "cartmud", "frozenwell", "dryfield"] or TroubleArt.has_scene(d.id)):
			var s: TroubleScene = SlideScene.new() if d.id == "rockslide" else CartScene.new() if d.id == "cartmud" else WellScene.new() if d.id == "frozenwell" else FieldScene.new() if d.id == "dryfield" else TroubleScene.new()
			add_child(s)
			s.setup(d)


## The building's damage state, from the Cartographer: the fire chars it as it grows (intact, then scorched, then
## burnt through), it keeps what the fire did once it is out, the scorch of a close call stays while the aftermath
## lasts, and a lost one is ruins. Over each state, the marks of the element that has done most to it (Cartographer
## v890: all ten leave their own: wind's streak downwind, plant's vines, lightning's stars, steel's blades...), as
## grown as what it did; a saved building wears its saviour's marks, a razed one its destroyer's. The saved building
## fades back to the zone's picture as the aftermath wears off.
func _house() -> void:
	var d: Dictionary = {}
	for x in TroubleData.TROUBLES:
		if x.zone == Save.d.zone and TroubleArt.has_building(x.id): d = x
	var show := []  # [state below, state fading in, how far, alpha of it all]
	var thorns := ""  # the dry brambles plant ran to the neighbour's house: "dry" while it burns, "charred" after
	var el := ""
	var amount := 0.0
	var dir := "e"
	if not d.is_empty():
		var t: Dictionary = Run.trouble
		var st = Troubles.state(d.id)
		if not t.is_empty() and t.def == d:
			var p: float = maxf(t.v if t.after < 0 else 0.0, t.peak) / 100
			if p < .3: show = ["intact", "scorch", p / .3, 1.0]
			elif p < .7: show = ["scorch", "burnt", (p - .3) / .4, 1.0]
			else: show = ["burnt", "burnt", 0.0, 1.0]
			for e in t.marks:
				if e != "fire" and t.marks[e] > amount:
					el = e
					amount = t.marks[e]
			el = Troubles.look_el(t, el)
			dir = t.wind
			if absf(t.cdid.get("create:plant", 0.0)) > 0: thorns = "dry"
		elif Troubles.ruined(d):
			show = ["ruin", "ruin", 0.0, 1.0]
			if st != null:
				el = st.get("show", st.get("by", ""))
				if el == "c:plant": thorns = "charred"
				amount = st.get("mark", 0.0)
				dir = st.get("wind", "e")
		elif st != null and st.state == "done" and Troubles.aftermath_left(d.id) > 0:
			var base := "scorch" if st.get("scar", 0.0) > .35 else "intact"
			el = st.get("show", st.get("el", ""))
			amount = st.get("mark", 1.0)
			# steam leaves only a damp, fading haze of it; frost melts
			var A := Troubles.aftermath_left(d.id) * (.6 if el == "steam" else 1.0)
			if el == "frost": A *= maxf(.35, 1 - (Save.d.played - st.at) / 400)
			show = [base, base, 0.0, A]
	for g in groups: g.visible = not show.is_empty()
	_thorns(d, thorns)
	if show.is_empty(): return
	var at := TroubleArt.building_rect(d.id).position
	var mat := TroubleArt.marks_rect(d.id).position if el != "" else at
	var layers := ["base", "roof"]
	for g in 2:
		var state: String = show[g]
		for k in 2:
			var s: Sprite2D = house[g * 4 + k * 2]
			s.position = at
			s.texture = TroubleArt.building(d.id, state, layers[k])
			var m: Sprite2D = house[g * 4 + k * 2 + 1]
			m.position = mat
			m.texture = TroubleArt.mark(d.id, state, el, amount, layers[k], dir) if el != "" else null
	var all: float = show[3]
	groups[0].self_modulate.a = all
	groups[1].self_modulate.a = clampf(show[2], 0, 1) * all
	groups[1].visible = show[2] > 0


static func hh(n: float) -> float:
	var v := sin(n * 12.9898) * 43758.5453
	return v - floorf(v)


## A soft round glow (a radial gradient from c at the centre to transparent).
func _glow(ci: CanvasItem, at: Vector2, r: float, c: Color, steps := 6) -> void:
	for i in steps:
		var f := 1.0 - float(i) / steps
		ci.draw_circle(at, r * f, Color(c, c.a / steps * 1.6))


func _draw() -> void:
	var zid: String = Save.d.zone
	for d in TroubleData.TROUBLES:
		if d.zone != zid: continue
		var a: Array = d.area
		var st = Troubles.state(d.id)
		var left := Troubles.aftermath_left(d.id)
		var t: Dictionary = Run.trouble
		var art := TroubleArt.has_building(d.id)
		if st != null and st.state == "done" and left > 0 and (t.is_empty() or t.def != d or t.after >= 0):
			if art: _aftermath_art(d, st.el, st.get("scar", 0.0), left)
		if art and Troubles.ruined(d) and (t.is_empty() or t.def != d): _ruins_art(d)

static func _ellipse(ci: CanvasItem, at: Vector2, rx: float, ry: float, rot: float, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var an := TAU * i / 24
		pts.append(at + Vector2(cos(an) * rx, sin(an) * ry).rotated(rot))
	ci.draw_colored_polygon(pts, c)


## A stamp from the Cartographer centred on a point, turned by rot, faded by alpha.
func _stamp(kind: String, n: int, at: Vector2, alpha: float, rot := 0.0) -> void:
	var tex := TroubleArt.stamp(kind, n)
	if tex == null or alpha <= 0: return
	draw_set_transform(at, rot, Vector2.ONE * TroubleArt.SCALE)
	draw_texture(tex, -tex.get_size() / 2, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)


## A point just outside the walls (the same ones every time for the same i).
static func _edge(a: Array, i: int, out := 14.0) -> Vector2:
	var f := hh(i + 330)
	match floori(hh(i + 300) * 4):
		0: return Vector2(a[0] + a[2] * f, a[1] - out)
		1: return Vector2(a[0] + a[2] * f, a[1] + a[3] + out)
		2: return Vector2(a[0] - out, a[1] + a[3] * f)
		_: return Vector2(a[0] + a[2] + out, a[1] + a[3] * f)


## What each element left on a building it saved, from the Cartographer's stamps: a large patch over it, smaller
## ones against the walls, and a few things left lying about; ash and charred wood from a close call.
func _aftermath_art(d: Dictionary, el: String, scar: float, left: float) -> void:
	var a: Array = d.area
	var c := Vector2(a[0] + a[2] / 2.0, a[1] + a[3] / 2.0)
	var A := left
	# (the building and the ground against its walls are the Cartographer's covers, in _house: these lie further out)
	match el:
		"water":
			for i in 3: _stamp("patchWater", i, _edge(a, i, 50), A)
			_stamp("bucketTipped", 0, Vector2(a[0] + a[2] + 40, a[1] + a[3] - 20), A, .5)
		"sand":
			_stamp("patchSand", 1, _edge(a, 2, 55), A)
			_stamp("sandbags", 0, Vector2(a[0] + a[2] + 40, a[1] + a[3] * .3), A, 1.57)
			_stamp("sandbag", 0, Vector2(a[0] + a[2] * .3, a[1] + a[3] + 44), A, .3)
			_stamp("sandbag", 1, Vector2(a[0] - 40, a[1] + a[3] * .7), A, -.4)
		"frost":
			var melt := maxf(.35, 1 - (Save.d.played - Troubles.state(d.id).at) / 400)
			for i in 2: _stamp("patchFrost", 1 + i, _edge(a, i + 5, 50), A * melt)
		"earth":
			for i in 3: _stamp("patchMud", 1 + i, _edge(a, i + 9, 55), A)
		"steam":
			_stamp("patchWater", 1, _edge(a, 4, 50), A * .7)
	if scar > .7:
		# a very close call: some of the roof came down
		_stamp("charredBeam", 0, _edge(a, 21, 70), A, .4)
		_stamp("brokenPlanks", 0, _edge(a, 23, 60), A, -.7)


## Around the ruins: ash heaps, charred beams, planks and thatch thrown out by the fire, a dropped bucket.
func _ruins_art(d: Dictionary) -> void:
	var a: Array = d.area
	for i in 2: _stamp("ashPile", i, _edge(a, i + 40, 20), 1)
	for i in 3: _stamp("charredBeam", i, _edge(a, i + 44, 34), 1, hh(i + 7) * 3)
	_stamp("brokenPlanks", 0, _edge(a, 48, 30), 1, .8)
	_stamp("brokenPlanks", 1, _edge(a, 49, 30), 1, -.5)
	for i in 2: _stamp("roofBits", i, _edge(a, i + 51, 40), 1, hh(i + 3) * 3)
	_stamp("bucketTipped", 0, Vector2(a[0] + a[2] + 30, a[1] + a[3] - 20), 1, 2.2)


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


var _thorn: Sprite2D


func _thorns(d: Dictionary, state: String) -> void:
	if _thorn == null:
		_thorn = Sprite2D.new()
		_thorn.centered = false
		_thorn.scale = Vector2.ONE * TroubleArt.SCALE
		_thorn.z_index = 1
		_thorn.z_as_relative = false
		add_child(_thorn)
	var b := TroubleArt.brambles(d.id, state) if state != "" and not d.is_empty() else []
	_thorn.visible = not b.is_empty()
	if b.is_empty(): return
	_thorn.texture = b[0]
	_thorn.position = b[1]

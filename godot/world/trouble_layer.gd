class_name TroubleLayer
extends Node2D
## How troubles look in the world, the still part: the building in its damage state (intact, scorched, burnt,
## ruins: the Cartographer's pictures over the zone's, fading from one to the next as the fire grows), and the marks
## each element leaves on what it saved, made of the Cartographer's stamps (puddles, sand, frost, mud, ash, rubble).
## A trouble without art from the Cartographer falls back to marks drawn in code. Everything that moves (fire,
## smoke, light, steam, embers) is TroubleFX, a child. A layer over everything holds the fire's bar and bubbles.

var over: Node2D
var fx: TroubleFX
## What each element leaves on a building it saved, as the Cartographer's covers.
const COVER := {"water": "wet", "steam": "wet", "sand": "sand", "frost": "frost", "earth": "mud"}

var house: Array = []  # the building's state: base and roof of the state below, base and roof of the one fading in
var groups: Array = []  # each state's base and roof fade together, so the inside never shows through the roof


func _ready() -> void:
	z_index = 1
	for g in 2:
		var cg := CanvasGroup.new()
		cg.show_behind_parent = true  # under the marks drawn here
		cg.visible = false
		add_child(cg)
		groups.append(cg)
		for k in 2:
			var s := Sprite2D.new()
			s.centered = false
			s.scale = Vector2.ONE * TroubleArt.SCALE
			cg.add_child(s)
			house.append(s)
	fx = TroubleFX.new()
	add_child(fx)
	over = Node2D.new()
	over.z_index = 5
	over.draw.connect(_over)
	add_child(over)


func _process(_dt: float) -> void:
	queue_redraw()
	over.queue_redraw()
	_house()


## The building's damage state, from the Cartographer: the fire chars it as it grows (intact, then scorched, then
## burnt through), it keeps what the fire did once it is out, the scorch of a close call stays while the aftermath
## lasts, under what the element that saved it left on it (its cover, shaped to the building), and a lost one is
## ruins. The saved building fades back to the zone's picture as the aftermath wears off.
func _house() -> void:
	var d: Dictionary = {}
	for x in TroubleData.TROUBLES:
		if x.zone == Save.d.zone and TroubleArt.has_building(x.id): d = x
	var show := []  # [state below, state fading in, how far]
	if not d.is_empty():
		var t: Dictionary = Run.trouble
		var st = Troubles.state(d.id)
		if not t.is_empty() and t.def == d:
			var p: float = maxf(t.v if t.after < 0 else 0.0, t.peak) / 100
			if p < .3: show = ["intact", "scorch", p / .3]
			elif p < .7: show = ["scorch", "burnt", (p - .3) / .4]
			else: show = ["burnt", "burnt", 0.0]
		elif Troubles.ruined(d): show = ["ruin", "ruin", 0.0]
		elif st != null and st.state == "done" and Troubles.aftermath_left(d.id) > 0:
			var cover: String = COVER.get(st.get("el", ""), "")
			var base := "intact" if cover == "" else cover
			if st.get("scar", 0.0) > .35: base = "scorch" if cover == "" else "scorch+" + cover
			# steam leaves only a damp, fading haze of it; frost melts
			var A := Troubles.aftermath_left(d.id) * (.6 if st.get("el") == "steam" else 1.0)
			if st.get("el") == "frost": A *= maxf(.35, 1 - (Save.d.played - st.at) / 400)
			show = [base, base, 0.0, A]
	for g in groups: g.visible = not show.is_empty()
	if show.is_empty(): return
	var at := TroubleArt.building_rect(d.id).position
	var layers := ["base", "roof", "base", "roof"]
	for i in 4:
		var s: Sprite2D = house[i]
		s.position = at
		s.texture = TroubleArt.building(d.id, show[0 if i < 2 else 1], layers[i])
	var all: float = show[3] if show.size() > 3 else 1.0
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
			else: _aftermath(d, st.el, st.get("scar", 0.0), left)
		if art and Troubles.ruined(d) and (t.is_empty() or t.def != d): _ruins_art(d)
		if Troubles.ruined(d):
			# (the char and the embers are TroubleFX)
			# razed with wind: ash blown in long streaks across the yard
			if st.get("razed", false) and st.get("by", "") == "wind":
				for i in 14:
					var at := Vector2(a[0] + a[2] * (.6 + hh(i + 90) * .9), a[1] + a[3] * hh(i + 120))
					_ellipse(self, at, 40 + hh(i) * 70, 5 + hh(i + 3) * 6, -.08, Color(.16, .14, .13, .45))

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


## What is left on a building after a fire was put out: the mark of the element that did it (the scorch of a close call is TroubleFX).
func _aftermath(d: Dictionary, el: String, scar: float, left: float) -> void:
	var a: Array = d.area
	var ax: float = a[0]
	var ay: float = a[1]
	var aw: float = a[2]
	var ah: float = a[3]
	var age: float = Save.d.played - Troubles.state(d.id).at
	modulate.a = 1
	var A := left
	var blob := func(i: float, x: float, y: float, rx: float, ry: float, c: Color, rim := Color(0, 0, 0, .18)):
		var rot := (hh(i) - .5) * .5
		var ry2 := minf(ry, rx * .7)
		_ellipse(self, Vector2(x, y), rx, ry2, rot, Color(c.darkened(.12), c.a * .8 * A))
		_ellipse(self, Vector2(x - rx * .12, y - ry2 * .18), rx * .7, ry2 * .65, rot, Color(c, c.a * A * .9))
		var pts := PackedVector2Array()
		for k in 25:
			var an := TAU * k / 24
			pts.append(Vector2(x, y) + Vector2(cos(an) * rx, sin(an) * ry2).rotated(rot))
		draw_polyline(pts, Color(rim, rim.a * A), 1.5, true)
	# around the walls: puddles, drifts, heaps...
	var edge := func(i: float) -> Vector2:
		var side := floori(hh(i + 300) * 4)
		var ff := hh(i + 330)
		match side:
			0: return Vector2(ax + aw * ff, ay - 14)
			1: return Vector2(ax + aw * ff, ay + ah + 14)
			2: return Vector2(ax - 14, ay + ah * ff)
			_: return Vector2(ax + aw + 14, ay + ah * ff)
	var box := Rect2(ax, ay, aw, ah)
	match el:
		"water":
			draw_rect(box, Color(.12, .22, .35, .32 * A))
			for i in 12:
				var p: Vector2 = edge.call(i)
				var r := 14 + 18 * hh(i + 7)
				blob.call(i, p.x, p.y, r, r * .62, Color(.31, .55, .82, .5), Color(.78, .9, 1, .45))
		"sand":
			draw_rect(box, Color(.84, .73, .49, .38 * A))
			for i in 18: blob.call(i, ax + aw * hh(i + 11), ay + ah * hh(i + 13), 20 + 26 * hh(i + 15), 14 + 14 * hh(i + 17), Color(.91, .81, .59, .85), Color(.59, .43, .24, .35))
			for i in 16:
				var p: Vector2 = edge.call(i)
				blob.call(i + 5, p.x, p.y, 30 + 26 * hh(i + 19), 16 + 10 * hh(i + 21), Color(.89, .78, .54, .92), Color(.59, .43, .24, .4))
			for i in 90: draw_circle(Vector2(ax - 20 + (aw + 40) * hh(i + 400), ay - 20 + (ah + 40) * hh(i + 500)), 1.6, Color(.67, .51, .27, .55 * A))
		"frost":
			var melt := maxf(.25, 1 - age / 400)
			draw_rect(box, Color(.84, .93, 1, .45 * melt * A))
			for i in 18:
				var c := Vector2(ax + aw * hh(i + 31), ay + ah * hh(i + 33))
				var r := 10 + 14 * hh(i + 35)
				for k in 3:
					var an := k * PI / 3
					draw_line(c - Vector2(cos(an), sin(an)) * r, c + Vector2(cos(an), sin(an)) * r, Color(1, 1, 1, .6 * melt * A), 1.5)
			for i in 16:
				var x := ax + aw * (i + .5) / 16
				var h := (8 + 12 * hh(i + 37)) * melt
				draw_colored_polygon(PackedVector2Array([Vector2(x - 4, ay + ah), Vector2(x + 4, ay + ah), Vector2(x, ay + ah + h)]), Color(.88, .96, 1, .9 * melt * A))
			for i in 7:
				var p: Vector2 = edge.call(i + 3)
				var r := 14 + 16 * hh(i + 39)
				blob.call(i, p.x, p.y, r, r * .62, Color(.78, .92, 1, .7 * melt), Color(1, 1, 1, .6))
		"steam":
			for i in 12: blob.call(i, ax + aw * hh(i + 51), ay + ah * hh(i + 53), 26 + 30 * hh(i + 55), 16 + 16 * hh(i + 57), Color(.16, .16, .18, .28))
		"earth":
			draw_rect(box, Color(.31, .22, .13, .3 * A))
			for i in 20: blob.call(i, ax + aw * hh(i + 61), ay + ah * hh(i + 63), 12 + 20 * hh(i + 65), 10 + 14 * hh(i + 67), Color(.41, .29, .18, .92) if i % 3 else Color(.52, .38, .24, .92), Color(.16, .1, .05, .5))
			for i in 12:
				var p: Vector2 = edge.call(i + 7)
				blob.call(i + 9, p.x, p.y, 26 + 20 * hh(i + 69), 15 + 10 * hh(i + 71), Color(.38, .26, .16, .92), Color(.16, .1, .05, .5))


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
		var c := (Color("#ff4030") if sin(Run.time * 10) > 0 else Color("#ff9a40")) if danger else Color("#ff8a3a")
		if t.v > 0: Look.rrect(over, Rect2(bx, by, maxf(10, bw * t.v / 100), 10), 5, c)
		var name := Troubles.T(t.def.name)
		var s := Troubles.cap(Troubles.T("{name} is burning down! {n}s")).format({"name": name, "n": ceili(k.grace - t.down)}) if danger else "%s · %s" % [Troubles.T(k.bar), Troubles.cap(name)]
		Look.wtext(over, Look.BODY_BOLD, 14, s, Vector2(t.def.x, by - 8), Color.WHITE)
	var b: Dictionary = Run.bubble
	if b.is_empty(): return
	for n in WorldData.ZONES[Save.d.zone].get("npcs", []):
		if n.id == b.who: _bubble(Vector2(n.x, n.y - 50), b.text, minf(1, b.t * 3))


## A speech bubble over someone, pointing down at them.
func _bubble(at: Vector2, text: String, alpha: float) -> void:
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

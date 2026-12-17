class_name HeldBook
## Your grimoire, floating over your outstretched hand (the owner's idea, replacing the staff): open at the page of the
## spell you cast, the page lit in its element's colour with its form's glyph; it turns its pages when you change
## spells, flutters while you hold a spell, closes while you run. It grows with you: a thin, worn notebook at first,
## a thick tome with gilded corners and a ribbon per element you have mastered at the end.
## Drawn top-down, in the sprite's own space (the mage faces up). A first version, for the prototype sheet.


## Draw the book centred at c. open: 0 closed .. 1 open; turn: a page turning (0..1, or <0 for none);
## growth: 0 notebook .. 1 tome; ribbons: element colours; glow: how lit the page is. A turn below 0 (but not -1)
## turns a page back: -0.01 .. -1 from the left page over to the right.
static func draw(ci: CanvasItem, c: Vector2, s: float, open: float, form: String, col: Color, glow: float,
		growth: float, ribbons: Array = [], turn := -1.0, flutter := 0.0) -> void:
	var w := (18.0 + 8 * growth) * s  # one page
	var h := (24.0 + 10 * growth) * s
	var thick := (1.5 + 4.5 * growth) * s
	# the cover is your grimoire's leather (the colour chosen on the Mirror page), its edge wider as the book grows
	var cover := leather()
	var edge := (2.5 + 3.5 * growth) * s
	# light brightens the gold
	var gold := Color("#d8b25a").lerp(Color("#fff0b0"), Karma.light() * .7)
	var paper := Color("#f1e6c8").lerp(Color("#f7efd8"), growth)
	# the shadow on the ground below: it floats
	# (an ellipse drawn as a polygon, so the caller's own transform stays in place)
	var sr := (w + 4 * s) * (1.0 if open > .5 else .7)
	var ell := PackedVector2Array()
	for i in 24: ell.append(c + Vector2(4, 9) * s + Vector2(cos(i * TAU / 24) * sr, sin(i * TAU / 24) * sr * .55))
	_poly(ci, ell, Color(0, 0, 0, .22))
	if open < .5:
		# closed: the cover, with your circle on it
		var r := Rect2(c - Vector2(w, h) / 2, Vector2(w, h))
		_box(ci, Rect2(r.position + Vector2(thick, thick) * .5, r.size), cover.darkened(.4))
		_box(ci, r, cover)
		_rim(ci, r, cover.darkened(.45), s)
		_rim(ci, r.grow(-2 * s), Color(gold, .25 + .6 * growth), s)
		ci.draw_arc(c, w * .32, 0, TAU, 32, Color(gold, .5 + .5 * growth), maxf(1, 1.2 * s), true)
		ci.draw_arc(c, w * .2, 0, TAU, 24, Color(gold, .4 + .5 * growth), maxf(1, s), true)
		_ribbons(ci, c + Vector2(0, h / 2), s, ribbons, h)
		return
	# open: only a faint halo when lit (the colour is on the page; glow there blurs the glyph's detail)
	if glow > 0:
		for i in 3: ci.draw_circle(c, (w * 1.5) * (1 - i / 4.0), Color(col, .03 * glow), true, -1.0, true)
	# the covers, a little wider than the pages, and the block of pages (thicker as the book grows)
	var cw := w + edge
	var cr := Rect2(c + Vector2(-cw, -h / 2 - edge), Vector2(cw * 2, h + 2 * edge))
	_box(ci, cr, cover)
	_rim(ci, cr, cover.darkened(.45), s)
	if growth > .5:
		var g := 5 * s
		for k in [Vector2(-cw, -h / 2 - edge), Vector2(cw - g, -h / 2 - edge), Vector2(-cw, h / 2 + edge - g), Vector2(cw - g, h / 2 + edge - g)]:
			_box(ci, Rect2(c + k, Vector2(g, g)), gold)
	for i in range(int(thick / s), 0, -1):
		_box(ci, Rect2(c + Vector2(-w, -h / 2 + i * .6 * s), Vector2(w * 2, h)), paper.darkened(.08 + .03 * i))
	var lp := Rect2(c + Vector2(-w, -h / 2), Vector2(w, h))
	var rp := Rect2(c + Vector2(0, -h / 2), Vector2(w, h))
	_box(ci, lp, paper)
	_box(ci, rp, paper)
	ci.draw_line(c + Vector2(0, -h / 2), c + Vector2(0, h / 2), paper.darkened(.3), maxf(1, s), true)
	# the left page: lines of writing; the right: the glyph, lit
	for i in 6:
		var y := -h / 2 + h * (.18 + .12 * i)
		ci.draw_line(c + Vector2(-w * .85, y), c + Vector2(-w * (.15 + .2 * fmod(i * .37, 1)), y), Color(.35, .28, .2, .45), maxf(1, .8 * s), true)
	var gc := rp.get_center()
	# the glyph is written in ink, and takes its element's colour only while the spell is cast
	# darkness turns the ink to dried blood
	var ink := Color("#3b2a20").lerp(Color("#7a1620"), Karma.dark())
	if glow > 0: ci.draw_circle(gc, w * .44, Color(col, .10 * glow), true, -1.0, true)
	var lit := on_paper(col)
	FormGlyph.draw(ci, form, gc, w * .36, Color(ink.lerp(lit, glow), .8 + .2 * glow), maxf(1, 1.2 * s))
	# a page turning over (changing spells), or pages fluttering (holding a spell)
	if turn > -1:
		var back := turn < 0
		var tt := absf(turn)
		var fx := cos(tt * PI) * (-1 if back else 1)  # forward: right .. left; back: left .. right
		var tp := PackedVector2Array([c + Vector2(0, -h / 2), c + Vector2(w * fx, -h / 2 - 3 * s * sin(tt * PI)), c + Vector2(w * fx, h / 2 - 3 * s * sin(tt * PI)), c + Vector2(0, h / 2)])
		_poly(ci, tp, paper.darkened(.05 + .15 * absf(fx)))
	if flutter > 0:
		for i in 3:
			var f := sin(flutter * 9 + i * 2.1) * .5 + .5
			var fx := 1.0 - 2 * f
			_poly(ci, PackedVector2Array([c + Vector2(0, -h / 2), c + Vector2(w * fx * .9, -h / 2 - 2 * s), c + Vector2(w * fx * .9, h / 2 - 2 * s), c + Vector2(0, h / 2)]), Color(paper.darkened(.1), .7))
	_ribbons(ci, c + Vector2(0, h / 2), s, ribbons, h)


## The book over one hand and the other hand casting, drawn in the mage sprite's space (centre at `at`, facing up).
## sc: the race's size; side 1: book in the right hand; cast: the casting hand's glow (0..1).
static func on_mage(ci: CanvasItem, at: Vector2, sc: float, side: int, open: float, form: String, col: Color, glow: float,
		growth: float, ribbons: Array, turn: float, flutter: float, cast: float, robe: Color, skin: Color, bob := 0.0) -> void:
	var P := func(x: float, y: float) -> Vector2: return at + Vector2(x, y) * sc
	var outline := Color("#1a0f12")
	# the book hand: forward, palm up, the book floating over it (beside you, closed, while you run)
	var hand := Vector2(side * 19.0, -19) if open > .5 else Vector2(side * 18.0, -10)
	_arm(ci, P.call(side * 16.0, -4), P.call(hand.x, hand.y + 2), P.call(hand.x, hand.y), sc, robe, skin, outline)
	var bc: Vector2 = P.call(side * 21.0, -33 + bob) if open > .5 else P.call(side * 21.0, -17 + bob)
	draw(ci, bc, sc * .72, open, form, col, glow, growth, ribbons, turn, flutter)
	# the casting hand, forward on the other side, glowing with the element as you cast
	var ch := Vector2(-side * 14.0, -25) if cast > 0 else Vector2(-side * 17.0, -10)
	_arm(ci, P.call(-side * 16.0, -4), P.call(ch.x, ch.y + 2), P.call(ch.x, ch.y), sc, robe, skin, outline)
	if cast > 0:
		for k in 5: ci.draw_circle(P.call(ch.x, ch.y - 2), (10 - k * 1.7) * sc, Color(col, .12 * cast), true, -1.0, true)
		ci.draw_circle(P.call(ch.x, ch.y - 7), 3.8 * sc * (.6 + .4 * cast), Color(col.lerp(Color.WHITE, .4), .95 * cast), true, -1.0, true)


static func _arm(ci: CanvasItem, from: Vector2, to: Vector2, hand: Vector2, sc: float, robe: Color, skin: Color, outline: Color) -> void:
	ci.draw_line(from, to, outline, 7 * sc, true)
	ci.draw_line(from, to, robe.darkened(.12), 4.8 * sc, true)
	ci.draw_circle(hand, 3.9 * sc, outline, true, -1.0, true)
	ci.draw_circle(hand, 3.0 * sc, skin, true, -1.0, true)


## Your grimoire's leather: its own colour, or your robe's, blackening as darkness takes you.
static func leather() -> Color:
	var l: String = Save.d.get("leather", "robe")
	return Color(Rules.ROBES.get(l if l != "robe" else Save.d.get("robe", "purple"), "#7d5cc0")).lerp(Color("#1a1014"), Karma.dark() * .7)


## Filled shapes with a thin smoothed outline of the same colour, so their edges don't look jagged when the mage
## turns (Godot doesn't smooth filled shapes; it smooths lines).
static func _poly(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	ci.draw_colored_polygon(pts, col)
	if col.a < .95: return  # see-through shapes (the shadow) would show the outline as a ring
	var loop := pts.duplicate()
	loop.append(pts[0])
	ci.draw_polyline(loop, col, 1.0, true)


static func _box(ci: CanvasItem, r: Rect2, col: Color) -> void:
	_poly(ci, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), col)


## A darker line round the cover, so its colour reads against any ground.
static func _rim(ci: CanvasItem, r: Rect2, col: Color, s: float) -> void:
	var p := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position])
	ci.draw_polyline(p, col, maxf(1, .9 * s), true)


## An element's colour as it shows on the pale page: the light ones (lightning's yellow, wind, steam, sand, frost)
## would vanish on it, so they are made deeper and richer, keeping their hue.
static func on_paper(col: Color) -> Color:
	var c := Color.from_hsv(col.h, clampf(col.s * 1.35 + .15, 0, 1), minf(col.v, .82))
	if col.s < .15: c = Color.from_hsv(.57, .35, .6)  # wind, near white: a cool slate blue
	return c


## How grown your grimoire is (0 a thin notebook .. 1 a gilded tome), from your total mastery.
static func growth() -> float: return clampf(Rules.total_mastery() / 400.0, 0, 1)


## A ribbon for each element at mastery 10 or more, in its colour.
static func ribbons() -> Array:
	var out := []
	for e in MagicData.ELEMENTS:
		if Rules.level_of(e) >= 10: out.append(MagicData.ELEMENTS[e].c)
	return out


## The bookmarks hanging from the spine, one per element mastered.
static func _ribbons(ci: CanvasItem, at: Vector2, s: float, ribbons: Array, h: float) -> void:
	for i in ribbons.size():
		var x := (i - (ribbons.size() - 1) / 2.0) * 3.2 * s
		var l := h * (.35 + .1 * fmod(i * .61, 1))
		ci.draw_line(at + Vector2(x, 0), at + Vector2(x + 1.5 * s * sin(i * 1.7), l), Color(ribbons[i]), maxf(1, 1.8 * s))

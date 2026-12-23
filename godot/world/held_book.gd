class_name HeldBook
## Your grimoire, floating over your outstretched hand (the owner's idea, replacing the staff): open at the page of the
## spell you cast, the page lit in its element's colour with its form's glyph; it turns its pages when you change
## spells, flutters while you hold a spell, closes while you run. It grows with you: a thin, worn notebook at first,
## a thick tome with gilded corners and a ribbon per element you have mastered at the end.
## Drawn top-down, in the sprite's own space (the mage faces up). A first version, for the prototype sheet.


## Draw the book centred at c. open: 0 closed .. 1 open (between them its cover turns over); turn: a page turning (0..1, or <0 for none);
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
	if open > .01 and open < .99:
		_opening(ci, c, w, h, s, open, cover, paper, gold, edge, growth, form, glow, col)
		_ribbons(ci, c + Vector2(lerpf(-w / 2, 0, open), h / 2), s, ribbons, h)
		return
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


## The book halfway open: the pages lie still and the cover turns over its spine, coming up toward you as it goes
## round, while the spine slides from the closed book's edge to the open one's middle.
static func _opening(ci: CanvasItem, c: Vector2, w: float, h: float, s: float, open: float, cover: Color, paper: Color,
		gold: Color, edge: float, growth: float, form: String, glow: float, col: Color) -> void:
	var o := smoothstep(0.0, 1.0, open)
	var x := lerpf(-w / 2, 0, o)
	var e := edge * o
	_box(ci, Rect2(c + Vector2(x, -h / 2 - e), Vector2(w + e, h + 2 * e)), cover)
	_box(ci, Rect2(c + Vector2(x, -h / 2), Vector2(w, h)), paper)
	if o > .3: FormGlyph.draw(ci, form, c + Vector2(x + w / 2, 0), w * .36, Color(Color("#3b2a20").lerp(on_paper(col), glow), .8), maxf(1, 1.2 * s))
	var fx := cos(o * PI)
	var up := sin(o * PI)
	var far := x + (w + e) * fx
	var tall := (h / 2 + e) * (1 + .14 * up)
	var quad := func(k: float, grow: float) -> PackedVector2Array:
		return PackedVector2Array([c + Vector2(x, -h / 2 - e + grow), c + Vector2(lerpf(x, far, k), -lerpf(h / 2 + e, tall, k) + grow - 2 * up * s),
				c + Vector2(lerpf(x, far, k), lerpf(h / 2 + e, tall, k) - grow - 2 * up * s), c + Vector2(x, h / 2 + e - grow)])
	if absf(fx) > .04:
		_poly(ci, quad.call(1.0, 0.0), cover.darkened(.25 * up))
		if fx > 0:
			ci.draw_set_transform_matrix(Transform2D(Vector2(fx, 0), Vector2(0, 1), c + Vector2((x + far) / 2, -up * s)))
			ci.draw_arc(Vector2.ZERO, w * .32, 0, TAU, 24, Color(gold, .5 + .5 * growth), maxf(1, 1.2 * s), true)
			ci.draw_set_transform_matrix(Transform2D.IDENTITY)
		else:
			_poly(ci, quad.call(1.0 - .12 * o, e), paper.darkened(.12 * up))
			for i in 6:
				var y := -h / 2 + h * (.18 + .12 * i) - up * s
				ci.draw_line(c + Vector2(x + w * fx * .85, y), c + Vector2(x + w * fx * (.15 + .2 * fmod(i * .37, 1)), y), Color(.35, .28, .2, .45), maxf(1, .8 * s), true)


# ---------- your belt and the way to your hand (the owner's idea, 23 December) ----------
# A book weighs: when nothing is going on it hangs from your belt by a strap, and flies to your hand by itself when
# you need it. Everything here is in the sprite's own pixels, for a human; sc is the race's size.
const HIP := Vector2(31.5, 11)     # the middle of the book on your belt, on the side of the hand that holds it
const HANG := .52               # how much of the cover you see from above: it hangs, leaning out over your robe
const LEAN := .2                # turned a little with the curve of your robe
const INK := Color("#1d1013")   # the dark line the Cartographer draws its people with
const SWING := Vector2(54, -14) # where its way to the hand bends: out from your side, so that you see it go


## The book on your belt, seen from above: the top of its pages against your robe, its cover leaning out and the
## strap that holds it. sway: how it swings as you walk.
static func hung(ci: CanvasItem, sc: float, side: int, growth: float, ribbons: Array, sway := 0.0) -> void:
	_tilted(ci, Vector2(HIP.x * side, HIP.y) * sc, sc * .72, side * (LEAN - PI / 2) + sway, HANG, 1.0, growth, ribbons, 1.0)


## The book on its way between your belt (k 0) and your hand (k 1, at `hand`): it swings out, turns once round and
## faces up, leaving a few sparks of the element behind.
static func flying(ci: CanvasItem, hand: Vector2, sc: float, side: int, k: float, col: Color, growth: float, ribbons: Array) -> void:
	var at := func(q: float) -> Vector2:
		var a := Vector2(HIP.x * side, HIP.y) * sc
		var b := Vector2(SWING.x * side, SWING.y) * sc
		return a.lerp(b, q).lerp(b.lerp(hand, q), q)
	var up := sin(k * PI)
	for i in 7:
		var q := k - .07 * (i + 1)
		if q <= 0: break
		var p: Vector2 = at.call(q) + Vector2(sin(i * 2.4), cos(i * 3.1)) * 3 * sc
		ci.draw_circle(p, (3.2 - i * .35) * sc, Color(col.lerp(Color.WHITE, .35), .75 * (1 - i / 7.0) * up), true, -1.0, true)
	var from := side * (LEAN - PI / 2)
	_tilted(ci, at.call(k), sc * .72 * (1 + .22 * up), lerpf(from, side * TAU, k), lerpf(HANG, 1.0, smoothstep(0.0, .6, k)), 1 + 2.5 * up, growth, ribbons,
			1 - smoothstep(0.0, .25, k))


## A closed book turned by `rot` and leaning away from you (squash 1: lying flat), its shadow `drop` times as far
## below it; strap: how much of the belt's strap still holds it.
static func _tilted(ci: CanvasItem, at: Vector2, s: float, rot: float, squash: float, drop: float, growth: float, ribbons: Array, strap: float) -> void:
	var w := (18.0 + 8 * growth) * s
	var h := (24.0 + 10 * growth) * s
	var thick := (2.5 + 4.5 * growth) * s
	var cover := leather()
	var gold := Color("#d8b25a").lerp(Color("#fff0b0"), Karma.light() * .7)
	ci.draw_set_transform(at + Vector2(2, 4) * s * drop, rot, Vector2(1, squash))
	_poly(ci, PackedVector2Array([Vector2(-w, -h) / 2, Vector2(w, -h) / 2, Vector2(w, h) / 2, Vector2(-w, h) / 2]), Color(0, 0, 0, .24))
	ci.draw_set_transform(at, rot, Vector2(1, squash))
	# a dark line all round while you wear it, like the one round your robe, so that it reads as something you carry
	if strap > 0:
		var g := 2.4 * s
		var top0 := -h / 2 - thick / squash
		_box(ci, Rect2(-w / 2 - g, top0, w + 2 * g, h / 2 - top0 + g / squash), Color(INK, strap))
	# the top of the pages, as thick as the book, seen whole while it hangs
	if squash < .98:
		var deep := thick / squash * (1 - squash) * 1.6
		_box(ci, Rect2(-w / 2, -h / 2 - deep, w, deep), cover.darkened(.4))
		_box(ci, Rect2(-w / 2 + 1.5 * s, -h / 2 - deep * .85, w - 2.5 * s, deep * .7), Color("#e6d9b4"))
	var r := Rect2(-Vector2(w, h) / 2, Vector2(w, h))
	_box(ci, r, cover)
	_rim(ci, r, cover.darkened(.45), s)
	_rim(ci, r.grow(-2 * s), Color(gold, .25 + .6 * growth), s)
	ci.draw_arc(Vector2.ZERO, w * .32, 0, TAU, 28, Color(gold, .5 + .5 * growth), maxf(1, 1.2 * s), true)
	if strap <= 0: _ribbons(ci, Vector2(0, h / 2), s, ribbons, h * .7)
	else:
		var b := 4.6 * s
		var top := -h / 2 - thick / squash
		_box(ci, Rect2(-b / 2, top, b, h / 2 - top + 1.5 * s), Color(Color("#5b3a22"), strap))
		_box(ci, Rect2(-b * .8, -b * .2, b * 1.6, b * 1.3), Color(Color("#d2a24a"), strap))
		_box(ci, Rect2(-b * .35, b * .12, b * .7, b * .6), Color(Color("#5b3a22"), strap))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## The book over one hand and the other hand casting, drawn in the mage sprite's space (centre at `at`, facing up).
## sc: the race's size; side 1: book in the right hand; cast: the casting hand's glow (0..1).
## The grimoire on your mage, in the sprite's own pixels (origin at the body's centre): floating over the book hand
## (book), or held closed in it while you run (open 0); the other hand (cast) glows with the element as you cast.
## The hands themselves are in the sprite (Cartographer v899+); palms.json says where they are in each pose.
static func on_hands(ci: CanvasItem, book: Vector2, hand: Vector2, sc: float, side: int, open: float, form: String, col: Color,
		glow: float, growth: float, ribbons: Array, turn: float, flutter: float, cast: float, bob := 0.0) -> void:
	var bc := palm_spot(book, sc, side, open, bob)
	draw(ci, bc, sc * .72, open, form, col, glow, growth, ribbons, turn, flutter)
	hand_light(ci, hand, sc, col, cast)


## The casting hand's glow, whether the book has reached the other one or not.
static func hand_light(ci: CanvasItem, hand: Vector2, sc: float, col: Color, cast: float) -> void:
	if cast > 0:
		for k in 5: ci.draw_circle(hand, (10 - k * 1.7) * sc, Color(col, .12 * cast), true, -1.0, true)
		ci.draw_circle(hand + Vector2(0, -5) * sc, 3.8 * sc * (.6 + .4 * cast), Color(col.lerp(Color.WHITE, .4), .95 * cast), true, -1.0, true)


## Where the book's middle goes over the hand that holds it: shut on the palm, floating a little ahead when open.
static func palm_spot(book: Vector2, sc: float, side: int, open: float, bob := 0.0) -> Vector2:
	return book + Vector2(side * 3.0, -2 + bob * .5).lerp(Vector2(side * 2.0, -14 + bob), clampf(open, 0, 1)) * sc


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

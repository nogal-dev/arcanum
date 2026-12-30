class_name HeldBook
## Your grimoire, seen from above (the owner's idea, replacing the staff): it hangs from your belt while nothing is going
## on, flies to your hand by itself and floats over it, open at the page of the spell you cast, the page lit in its
## element's colour with its form's glyph. It turns its pages when you change spells, flutters while you hold one and
## closes while you run. It grows with you, in three ages: a thin notebook, a book, a gilded tome.
## Drawn in the sprite's own space (the mage faces up, 70 px a square), with the Cartographer's pieces (v0.113.1,
## tools/carto/grimoire.cjs): each is its leather, grey, coloured here, and the rest over it. It is never seen leaning:
## it hangs with its spine up, so from above only its spine shows; it comes straight ahead like that, then lies down on
## your hand with its spine to the left, as any book does, whichever hand holds it (docs/libro-cinturon.jpg).

const ART := "res://assets/book/held/%s-%d%s.png"
const SQ := 70.0                 # sprite pixels a square: each piece is a square's frame with the book's middle at its own
# Where things are inside that frame, in sprite pixels from its middle, by age.
const COVER := [Rect2(-7.5, -9.75, 14.5, 19.5), Rect2(-9, -11.75, 17.5, 23.5), Rect2(-10.5, -13.75, 20.5, 27.5)]
const SPINE := [Rect2(-3.5, -9.5, 7, 19), Rect2(-4.5, -11.5, 9, 23), Rect2(-5.5, -13.5, 11, 27)]
const OPEN := [Vector2(15.75, 11.25), Vector2(19.25, 13.25), Vector2(22.75, 15.75)]     # half of the open book
const PAGE := [Vector2(10.75, 13), Vector2(13.75, 16.5), Vector2(16.5, 20.5)]           # a page, from the middle out
const AGES := [.2, .6]           # how grown it is at its second age and its third
const GAP := 2.5                 # from your hip to the spine of the hanging book
const INK := Color("#3b2a20")

static var _art := {}


## Draw the book centred at c. open: 0 closed .. 1 open (between them its cover turns over); turn: a page turning
## (0..1, or -1 for none), below 0 (but not -1) a page turning back; growth: 0 notebook .. 1 tome; ribbons: element
## colours; glow: how lit the page is.
static func draw(ci: CanvasItem, c: Vector2, s: float, open: float, form: String, col: Color, glow: float,
		growth: float, ribbons: Array = [], turn := -1.0, flutter := 0.0) -> void:
	var a := age(growth)
	var o := smoothstep(0.0, 1.0, clampf(open, 0, 1))
	var cover: Rect2 = COVER[a]
	var half: Vector2 = OPEN[a]
	_shadow(ci, c + Vector2(3, 7) * s, Vector2(lerpf(cover.size.x * .62, half.x * 1.02, o), half.y * .8) * s)
	if o <= 0:
		_ribbons(ci, c + Vector2(.5, cover.end.y - 1.5) * s, s, ribbons, cover.size.x * .62)
		_piece(ci, "cover", a, c, s)
		_piece(ci, "clasp", a, c, s)
		return
	if o < 1:
		_opening(ci, c, s, o, a, form, glow, col)
		return
	_piece(ci, "claspLoose", a, c, s)
	_ribbons(ci, c + Vector2(0, half.y - 1.5) * s, s, ribbons, cover.size.x)
	if glow > 0:
		for i in 3: ci.draw_circle(c, half.x * 1.4 * s * (1 - i / 4.0), Color(col, .03 * glow), true, -1.0, true)
	_piece(ci, "open", a, c, s)
	var page: Vector2 = PAGE[a] * s
	for i in 5:
		var y := page.y * (-.32 + .15 * i)
		ci.draw_line(c + Vector2(-page.x * .84, y), c + Vector2(-page.x * (.2 + .25 * fmod(i * .37, 1)), y), Color(.35, .28, .2, .5), maxf(.6, .7 * s), true)
	_glyph(ci, c + Vector2(page.x / 2, 0), page.x, form, glow, col, s)
	# a page turning over (changing spells), or pages fluttering (holding a spell)
	if turn > -1: _leaf(ci, a, c, s, cos(absf(turn) * PI) * (-1 if turn < 0 else 1), 1.0)
	if flutter > 0:
		for i in 3: _leaf(ci, a, c, s, 1 - 2 * (sin(flutter * 9 + i * 2.1) * .5 + .5), .7)


## A page standing up on its way over: across 1 lies on the right, -1 on the left.
static func _leaf(ci: CanvasItem, a: int, c: Vector2, s: float, across: float, alpha: float) -> void:
	if absf(across) < .05: return
	var up := sqrt(1 - across * across)
	var shade := Color.WHITE.darkened(.06 + .12 * absf(across))
	_piece(ci, "page", a, c + Vector2(0, -1.6 * up) * s, s, across, 0.0, 1 + .1 * up, Color(shade, alpha))


## The spell's form on the right page, written in ink; it takes its element's colour only while the spell is cast.
## Darkness turns the ink to dried blood.
static func _glyph(ci: CanvasItem, at: Vector2, w: float, form: String, glow: float, col: Color, s: float) -> void:
	var ink := INK.lerp(Color("#7a1620"), Karma.dark())
	if glow > 0: ci.draw_circle(at, w * .46, Color(col, .12 * glow), true, -1.0, true)
	FormGlyph.draw(ci, form, at, w * .37, Color(ink.lerp(on_paper(col), glow), .85 + .15 * glow), maxf(.8, s))


## The book halfway open: its pages lie still and the cover turns over the spine to the left, coming up toward you as
## it goes round, while the spine slides from the shut book's edge to the open one's middle.
static func _opening(ci: CanvasItem, c: Vector2, s: float, o: float, a: int, form: String, glow: float, col: Color) -> void:
	var cover: Rect2 = COVER[a]
	var ax := lerpf(cover.position.x, 0, o)              # where the spine is now
	var at := c + Vector2(ax, 0) * s
	var fit := lerpf(cover.size.x / (OPEN[a] as Vector2).x, 1.0, o)
	var tall := lerpf(cover.size.y / 2 / (OPEN[a] as Vector2).y, 1.0, o)
	_half(ci, "claspLoose", a, at, s, fit, tall)
	_half(ci, "open", a, at, s, fit, tall)
	if o > .3: _glyph(ci, at + Vector2((PAGE[a] as Vector2).x / 2 * s * fit, 0), (PAGE[a] as Vector2).x * s, form, glow, col, s)
	var across := cos(o * PI)
	var up := sin(o * PI)
	if across > .04: _piece(ci, "cover", a, at - Vector2(cover.position.x, 2.5 * up) * s, s, across, cover.position.x, 1 + .12 * up, Color.WHITE.darkened(.25 * up))
	elif across < -.04: _piece(ci, "inner", a, at - Vector2(0, 2.5 * up) * s, s, -across, 0.0, 1 + .12 * up, Color.WHITE.darkened(.2 * up))


# ---------- your belt and the way to your hand (the owner's idea, 23 December) ----------

## Where the book hangs, from the body's middle: beside your hip, on the side of the hand that holds it.
static func at_belt(hip: Vector2, sc: float, side: int, a: int) -> Vector2:
	return hip + Vector2(side * (GAP + (SPINE[a] as Rect2).size.x / 2), 0) * sc


## The book on your belt: its spine, and the strap over it, which goes in under your robe. sway: how it swings to and
## fro as you walk. When it is in your hand (there false), only the strap is left.
static func hung(ci: CanvasItem, hip: Vector2, sc: float, side: int, growth: float, there: bool, sway := 0.0) -> void:
	var a := age(growth)
	var at := at_belt(hip, sc, side, a)
	if there:
		_shadow(ci, at + Vector2(1.5, 3) * sc, (SPINE[a] as Rect2).size * Vector2(.62, .52) * sc)
		_piece(ci, "spine", a, at + Vector2(0, sway) * sc, sc)
	# the strap comes from your body, so for a left-handed mage it is the other way round
	ci.draw_set_transform(at, 0, Vector2(side, 1))
	_piece(ci, "belt" if there else "beltEmpty", a, Vector2.ZERO, sc)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## The book on its way between your belt (k 0) and your hand (k 1, at `hand`): straight ahead, standing on its pages,
## and then it lies down to the left, spine first, leaving a few sparks of the element behind.
static func flying(ci: CanvasItem, hip: Vector2, hand: Vector2, sc: float, side: int, k: float, col: Color, growth: float, ribbons: Array) -> void:
	var a := age(growth)
	var from := at_belt(hip, sc, side, a)
	var at := func(q: float) -> Vector2: return Vector2(lerpf(from.x, hand.x, smoothstep(.45, 1.0, q)), lerpf(from.y, hand.y, smoothstep(0.0, .62, q)))
	var up := sin(k * PI)
	for i in 7:
		var q := k - .06 * (i + 1)
		if q <= 0: break
		var p: Vector2 = at.call(q) + Vector2(sin(i * 2.4) * 2.5, cos(i * 3.1) * 2.5 + 8) * sc
		ci.draw_circle(p, (2.6 - i * .28) * sc, Color(col.lerp(Color.WHITE, .35), .75 * (1 - i / 7.0) * up), true, -1.0, true)
	var c: Vector2 = at.call(k)
	var th := smoothstep(.45, 1.0, k) * PI / 2
	var s := sc * (1 + .1 * up)
	var spine: Rect2 = SPINE[a]
	var cover: Rect2 = COVER[a]
	var ws := spine.size.x * cos(th)
	var wc := cover.size.x * sin(th)
	_shadow(ci, c + Vector2(3 + 4 * up, 7 + 6 * up) * s, Vector2((ws + wc) * .55, cover.size.y * .42) * s)
	var left := c.x - (ws + wc) / 2 * s
	if wc > .6:
		_piece(ci, "cover", a, Vector2(left + (ws - 1.2 - cover.position.x) * s, c.y), s, wc / cover.size.x, cover.position.x)
		_piece(ci, "clasp", a, Vector2(left + (ws - 1.2 - cover.position.x) * s, c.y), s, wc / cover.size.x, cover.position.x)
	if ws > .6: _piece(ci, "spine", a, Vector2(left - spine.position.x * s, c.y), s, ws / spine.size.x, spine.position.x)


## The book over one hand and the other hand casting, in the mage sprite's space (origin at the body's centre).
## sc: the race's size; side 1: book in the right hand; open 0: held shut; cast: the casting hand's glow (0..1).
## The hands themselves are in the sprite; palms.json says where they are in each pose.
static func on_hands(ci: CanvasItem, book: Vector2, hand: Vector2, sc: float, side: int, open: float, form: String, col: Color,
		glow: float, growth: float, ribbons: Array, turn: float, flutter: float, cast: float, bob := 0.0) -> void:
	draw(ci, palm_spot(book, sc, side, open, bob), sc, open, form, col, glow, growth, ribbons, turn, flutter)
	hand_light(ci, hand, sc, col, cast)


## The casting hand's glow, whether the book has reached the other one or not.
static func hand_light(ci: CanvasItem, hand: Vector2, sc: float, col: Color, cast: float) -> void:
	if cast > 0:
		for k in 5: ci.draw_circle(hand, (10 - k * 1.7) * sc, Color(col, .12 * cast), true, -1.0, true)
		ci.draw_circle(hand + Vector2(0, -5) * sc, 3.8 * sc * (.6 + .4 * cast), Color(col.lerp(Color.WHITE, .4), .95 * cast), true, -1.0, true)


## Clapped shut: a breath of dust out of its pages, in the element's colours.
static func puff(ci: CanvasItem, hand: Vector2, sc: float, q: float, ink: Array) -> void:
	for i in 13:
		var a := i * TAU / 13 + OrbFX.rnd(i) * .5
		var far := (7 + 21 * OrbFX.rnd(i * 3) * (1 - pow(1 - q, 2.4))) * sc
		ci.draw_circle(hand + Vector2(cos(a), sin(a) * .8) * far, (3.6 - 1.6 * OrbFX.rnd(i * 7)) * sc * (1 - q * q), ink[i % 3], true, -1.0, true)


## Where the book's middle goes over the hand that holds it: shut on the palm, floating a little ahead when open.
static func palm_spot(book: Vector2, sc: float, side: int, open: float, bob := 0.0) -> Vector2:
	return book + Vector2(side * 3.0, -5 + bob * .5).lerp(Vector2(side * 2.0, -14 + bob), clampf(open, 0, 1)) * sc


## Your grimoire's leather: its own colour, or your robe's, blackening as darkness takes you.
static func leather() -> Color:
	var l: String = Save.d.get("leather", "robe")
	return Color(Rules.ROBES.get(l if l != "robe" else Save.d.get("robe", "purple"), "#7d5cc0")).lerp(Color("#1a1014"), Karma.dark() * .7)


## An element's colour as it shows on the pale page: the light ones (lightning's yellow, wind, steam, sand, frost)
## would vanish on it, so they are made deeper and richer, keeping their hue.
static func on_paper(col: Color) -> Color:
	var c := Color.from_hsv(col.h, clampf(col.s * 1.35 + .15, 0, 1), minf(col.v, .82))
	if col.s < .15: c = Color.from_hsv(.57, .35, .6)  # wind, near white: a cool slate blue
	return c


## How grown your grimoire is (0 a thin notebook .. 1 a gilded tome), from your total mastery.
static func growth() -> float: return clampf(Rules.total_mastery() / 400.0, 0, 1)


## Which of its three ages (0..2) a grimoire this grown is.
static func age(grown: float) -> int: return 0 if grown < AGES[0] else 1 if grown < AGES[1] else 2


## A ribbon for each element at mastery 10 or more, in its colour.
static func ribbons() -> Array:
	var out := []
	for e in MagicData.ELEMENTS:
		if Rules.level_of(e) >= 10: out.append(MagicData.ELEMENTS[e].c)
	return out


# ---------- the pieces ----------

static func _tex(piece: String, a: int, layer: String) -> Texture2D:
	var key := ART % [piece, a + 1, layer]
	if not _art.has(key): _art[key] = load(key)
	return _art[key]


## One of the Cartographer's pieces with its frame's middle at `at`. across and tall squeeze it, sideways about the
## line `axis` of the frame (in sprite pixels from its middle), up and down about its middle.
static func _piece(ci: CanvasItem, piece: String, a: int, at: Vector2, s: float, across := 1.0, axis := 0.0, tall := 1.0, tint := Color.WHITE) -> void:
	var w := SQ * across
	var x := axis + (-SQ / 2 - axis) * across
	if across < 0:           # turned over: the same frame from its other end
		w = -w
		x -= w
	var r := Rect2(at + Vector2(x, -SQ / 2 * tall) * s, Vector2(w, SQ * tall) * s)
	_lay(ci, piece, a, r, Rect2(0, 0, 1, 1), tint, across < 0)


## Only the right half of a piece, from the spine out: `at` is the spine, fit and tall how much it is squeezed.
static func _half(ci: CanvasItem, piece: String, a: int, at: Vector2, s: float, fit: float, tall: float) -> void:
	_lay(ci, piece, a, Rect2(at + Vector2(0, -SQ / 2 * tall) * s, Vector2(SQ / 2 * fit, SQ * tall) * s), Rect2(.5, 0, .5, 1), Color.WHITE)


## The two layers: the leather, grey (its body #c4c4c4), in your grimoire's colour, and the rest, which light brightens.
static func _lay(ci: CanvasItem, piece: String, a: int, r: Rect2, part: Rect2, tint: Color, over := false) -> void:
	if over: r.size.x = -r.size.x       # (which draws it turned over, in the same place)
	if piece not in ["belt", "beltEmpty", "page"]:
		var hide := leather()
		var k := 255.0 / 196.0
		var t := _tex(piece, a, "-leather")
		ci.draw_texture_rect_region(t, r, Rect2(part.position * t.get_size(), part.size * t.get_size()), Color(hide.r * k * tint.r, hide.g * k * tint.g, hide.b * k * tint.b, tint.a))
	var u := _tex(piece, a, "")
	var shine := 1 + .14 * Karma.light()
	ci.draw_texture_rect_region(u, r, Rect2(part.position * u.get_size(), part.size * u.get_size()), Color(tint.r * shine, tint.g * shine, tint.b, tint.a))


## The shadow on the ground below: an ellipse drawn as a polygon, so the caller's own transform stays in place.
static func _shadow(ci: CanvasItem, at: Vector2, half: Vector2) -> void:
	var ell := PackedVector2Array()
	for i in 24: ell.append(at + Vector2(cos(i * TAU / 24) * half.x, sin(i * TAU / 24) * half.y))
	ci.draw_colored_polygon(ell, Color(0, 0, 0, .22))


## The bookmarks that show under the book's lower edge, one per element mastered, as many as fit `wide` side by side.
static func _ribbons(ci: CanvasItem, at: Vector2, s: float, ribbons: Array, wide: float) -> void:
	var gap := minf(2.4, wide / maxf(1, ribbons.size() - 1))
	for i in ribbons.size():
		var from := at + Vector2((i - (ribbons.size() - 1) / 2.0) * gap, 0) * s
		var to := from + Vector2(.5 * sin(i * 1.7), 4.2 + 1.6 * fmod(i * .61, 1)) * s
		ci.draw_line(from, to, Color(ribbons[i]).darkened(.45), 1.7 * s, true)
		ci.draw_line(from, to - Vector2(0, .4 * s), Color(ribbons[i]), 1.1 * s, true)

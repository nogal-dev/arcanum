class_name PurseArt
## How money and potions look: drawn by code until the Cartographer's arrive (a coin, a little pile, a bag, a nest with what the
## hawks took, a small bottle). `at` is the middle and `s` the size of each.

const DARK := Color("#17110d")
const GOLD := Color("#e8b340")


static func coin(ci: CanvasItem, at: Vector2, r: float) -> void:
	ci.draw_circle(at, r, DARK, true, -1, true)
	ci.draw_circle(at, r * .86, GOLD.darkened(.28), true, -1, true)
	ci.draw_circle(at + Vector2(-.05, -.07) * r, r * .74, GOLD, true, -1, true)
	# a small crown struck on it
	var p := PackedVector2Array()
	for q in [[-.4, .3], [-.46, -.2], [-.2, .02], [0, -.36], [.2, .02], [.46, -.2], [.4, .3]]: p.append(at + Vector2(q[0], q[1]) * r)
	ci.draw_colored_polygon(p, GOLD.darkened(.42))
	ci.draw_arc(at, r * .7, 3.5, 4.6, 10, Color(1, .96, .75, .8), r * .12, true)


static func bottle(ci: CanvasItem, at: Vector2, s: float, c: Color, full := 1.0, a := 1.0) -> void:
	var glass := PackedVector2Array()
	for i in 21:
		var k := -PI / 2 + .42 + (TAU - .84) * i / 20.0
		glass.append(at + Vector2(cos(k) * .32, .14 + sin(k) * .32) * s)
	ci.draw_rect(Rect2(at + Vector2(-.12, -.34) * s, Vector2(.24, .22) * s), Color(.8, .88, .95, .35 * a))
	ci.draw_colored_polygon(glass, Color(.1, .1, .16, .75 * a))
	if full > 0:
		# (what is in it, up to its level)
		var liquid := PackedVector2Array()
		var top := .42 - .5 * full
		for q in glass: liquid.append(Vector2(q.x, maxf(q.y, at.y + top * s)))
		ci.draw_colored_polygon(liquid, Color(c, a))
		ci.draw_circle(at + Vector2(.09, .24) * s, .05 * s, Color(1, 1, 1, .35 * a), true, -1, true)
	var line := glass.duplicate()
	line.append(at + Vector2(-.12, -.32) * s)
	line.insert(0, at + Vector2(.12, -.32) * s)
	ci.draw_polyline(line, Color(DARK, a), .09 * s, true)
	ci.draw_polyline(line, Color(.85, .92, 1, .75 * a), .04 * s, true)
	ci.draw_rect(Rect2(at + Vector2(-.11, -.46) * s, Vector2(.22, .15) * s), Color("#a8794a", a))
	ci.draw_arc(at + Vector2(0, .14) * s, .23 * s, 2.7, 3.9, 10, Color(1, 1, 1, .6 * a), .045 * s, true)


static func bag(ci: CanvasItem, at: Vector2, s: float, empty: bool) -> void:
	ci.draw_circle(at + Vector2(.06, .12) * s, .4 * s, Color(0, 0, 0, .3), true, -1, true)
	var p := PackedVector2Array()
	for i in 24:
		var k := TAU * i / 24
		p.append(at + Vector2(cos(k) * .4, sin(k) * (.2 if empty else .36) + .06) * s * (1 + .05 * sin(k * 5)))
	_blob(ci, p, Color("#7a5836"), s)
	if empty: return
	var n := PackedVector2Array()
	for q in [[-.1, -.24], [-.2, -.44], [0, -.36], [.18, -.46], [.1, -.24]]: n.append(at + Vector2(q[0], q[1]) * s)
	_blob(ci, n, Color("#8d6a44"), s)
	ci.draw_line(at + Vector2(-.13, -.24) * s, at + Vector2(.13, -.24) * s, Color("#d2b27a"), .07 * s, true)
	ci.draw_arc(at + Vector2(0, .05) * s, .27 * s, 3.4, 4.5, 10, Color(1, .9, .7, .25), .06 * s, true)
	coin(ci, at + Vector2(.42, .3) * s, .1 * s)
	coin(ci, at + Vector2(.28, .4) * s, .1 * s)


static func nest(ci: CanvasItem, at: Vector2, s: float, empty: bool) -> void:
	ci.draw_circle(at + Vector2(.08, .12) * s, .52 * s, Color(0, 0, 0, .3), true, -1, true)
	ci.draw_circle(at, .5 * s, Color("#3a2b1c"), true, -1, true)
	ci.draw_circle(at, .32 * s, Color("#1e160e"), true, -1, true)
	if not empty:
		for q in [[-.12, -.06], [.1, .1], [.02, -.16], [-.05, .13], [.17, -.07]]: coin(ci, at + Vector2(q[0], q[1]) * s, .085 * s)
		# a piece of one of Odo's mirrors
		var m := PackedVector2Array()
		for q in [[-.2, .03], [-.06, -.03], [-.04, .11], [-.17, .17]]: m.append(at + Vector2(q[0], q[1]) * s)
		ci.draw_colored_polygon(m, Color("#cfe6f2"))
		ci.draw_line(m[0], m[2], Color.WHITE, .02 * s, true)
	# twigs laid round it, each its own way
	for i in 34:
		var k := TAU * i / 34 + sin(i * 7.3) * .1
		var r := .41 + .06 * sin(i * 3.1)
		var c := at + Vector2.from_angle(k) * r * s
		var u := Vector2.from_angle(k + PI / 2 + .35 * sin(i * 2.7)) * .15 * s
		ci.draw_line(c - u, c + u, Color("#6e5234").lerp(Color("#a58557"), .5 + .5 * sin(i * 5.7)), .035 * s, true)


static func _blob(ci: CanvasItem, p: PackedVector2Array, c: Color, s: float) -> void:
	ci.draw_colored_polygon(p, c)
	p.append(p[0])
	ci.draw_polyline(p, DARK, .05 * s, true)

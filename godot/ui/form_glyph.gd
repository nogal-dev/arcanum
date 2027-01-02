class_name FormGlyph
## A spell form as one simple shape inside a circle, in its element's colour (the owner's idea): the shape says the
## form, the colour the element, so a page of the grimoire (or anything small) reads at a glance.
## orb: a fat dot · lance: a line · nova: a ring · trap: a diamond with a dot · channel: a wavy line ·
## shield: a thick arc · chain: four dots down a lightning bolt · orbit: a dot with three circling it ·
## barrier: three thick arcs shut round a dot · ring: three short thick arcs round a dot · armour: the two halves of a breastplate under a dot · beam: two thick parallel lines · aura: a dot in a dashed ring · wave: three arcs rolling outward.


## Draw the glyph of a form centred at c, of radius r, with lines w wide.
static func draw(ci: CanvasItem, form: String, c: Vector2, r: float, col: Color, w := 2.0, ring := true) -> void:
	if ring: ci.draw_arc(c, r, 0, TAU, 56, col, w, true)
	var k := r * .55
	match form:
		"orb":
			ci.draw_circle(c, r * .3, col, true, -1.0, true)
		"lance":
			var a := c + Vector2(-k, k) * .9
			var b := c + Vector2(k, -k) * .9
			ci.draw_line(a, b, col, w * 1.9, true)
		"nova":
			ci.draw_arc(c, r * .45, 0, TAU, 40, col, w * 1.6, true)
		"trap":
			ci.draw_polyline(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k, 0), c + Vector2(0, k), c + Vector2(-k, 0), c + Vector2(0, -k)]), col, w * 1.5, true)
			ci.draw_circle(c, r * .12, col, true, -1.0, true)
		"channel":
			var pts := PackedVector2Array()
			for i in 25:
				var f := i / 24.0
				pts.append(c + Vector2(-k + 2 * k * f, sin(f * TAU * 1.5) * r * .2))
			ci.draw_polyline(pts, col, w * 1.6, true)
		"shield":
			ci.draw_arc(c + Vector2(0, r * .25), r * .55, PI * 1.2, PI * 1.8, 24, col, w * 2.6, true)
		"chain":
			# four points down a lightning bolt, the spell jumping from one to the next
			var p := PackedVector2Array([c + Vector2(k * .4, -k), c + Vector2(-k * .3, -k * .3), c + Vector2(k * .3, k * .3), c + Vector2(-k * .4, k)])
			ci.draw_polyline(p, col, w * 1.3, true)
			for q in p: ci.draw_circle(q, r * .12, col, true, -1.0, true)
		"orbit":
			ci.draw_circle(c, r * .16, col, true, -1.0, true)
			ci.draw_arc(c, r * .5, 0, TAU, 40, Color(col, col.a * .6), w, true)
			for i in 3: ci.draw_circle(c + Vector2(r * .5, 0).rotated(-.8 + i * TAU / 3), r * .12, col, true, -1.0, true)
		"ring":
			ci.draw_circle(c, r * .15, col, true, -1.0, true)
			for i in 3:
				var q := i * TAU / 3 - PI / 2
				ci.draw_arc(c, r * .55, q - .42, q + .42, 12, col, w * 3.4, true)
		"armour":
			ci.draw_circle(c + Vector2(0, -r * .5), r * .14, col, true, -1.0, true)
			for s: float in [-1.0, 1.0]: ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s * r * .06, -r * .18), c + Vector2(s * r * .6, -r * .28), c + Vector2(s * r * .5, r * .12), c + Vector2(s * r * .36, r * .18), c + Vector2(s * r * .32, r * .6), c + Vector2(s * r * .06, r * .74)]), col)
		"barrier":
			ci.draw_circle(c, r * .17, col, true, -1.0, true)
			for i in 3: ci.draw_arc(c, r * .55, i * TAU / 3 - PI / 2 + .14, (i + 1) * TAU / 3 - PI / 2 - .14, 18, col, w * 2.6, true)
		"beam":
			for s in [-1, 1]: ci.draw_line(c + Vector2(s * r * .17, k), c + Vector2(s * r * .17, -k), col, w * 2.0, true)
		"aura":
			ci.draw_circle(c, r * .17, col, true, -1.0, true)
			for i in 12: ci.draw_arc(c, r * .55, i * TAU / 12, i * TAU / 12 + TAU / 24, 6, col, w * 1.3, true)
		"wave":
			for i in 3: ci.draw_arc(c + Vector2(-r * .35, 0), r * (.25 + .22 * i), -PI * .3, PI * .3, 16, col, w * 1.5, true)

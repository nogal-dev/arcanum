class_name HushMarks
## The marks of the six workshops that drink from Osanna's pipes, in ink: on her taps and in her book.

## In a square of s units around c.
static func draw(ci: CanvasItem, id: String, c: Vector2, s: float, ink: Color) -> void:
	var u := s / 24.0
	var w := 2.2 * u
	var P := func(a: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for q in a: out.append(c + Vector2(q[0], q[1]) * u)
		return out
	match id:
		"bell":
			ci.draw_colored_polygon(P.call([[-8, 6], [-5.6, 2], [-4.8, -4], [-2.4, -8], [2.4, -8], [4.8, -4], [5.6, 2], [8, 6]]), ink)
			ci.draw_line(c + Vector2(-9, 7) * u, c + Vector2(9, 7) * u, ink, w, true)
			ci.draw_circle(c + Vector2(0, 9.4) * u, 2.1 * u, ink)
		"glass":
			ci.draw_colored_polygon(P.call([[-6.5, -9], [6.5, -9], [4.6, -1.5], [1.2, 1.4], [-1.2, 1.4], [-4.6, -1.5]]), ink)
			ci.draw_line(c + Vector2(0, 0) * u, c + Vector2(0, 9) * u, ink, w, true)
			ci.draw_line(c + Vector2(-5.4, 9) * u, c + Vector2(5.4, 9) * u, ink, w, true)
		"tiles":
			for q in [[-5.4, 6.5], [5.4, 6.5], [0, -.6]]:
				var m := c + Vector2(q[0], q[1]) * u
				ci.draw_arc(m, 5.2 * u, PI, TAU, 14, ink, w, true)
				ci.draw_line(m - Vector2(5.2, 0) * u, m + Vector2(5.2, 0) * u, ink, w * .8, true)
			ci.draw_line(c + Vector2(-9, -9) * u, c + Vector2(9, -9) * u, ink, w * .8, true)
		"wire":
			for q in 3: ci.draw_arc(c + Vector2(-1, 0) * u, (3.4 + 2.7 * q) * u, .5 - .1 * q, TAU - .3, 26, ink, 1.6 * u, true)
			ci.draw_line(c + Vector2(6.6, 4.4) * u, c + Vector2(10.4, 9) * u, ink, 1.6 * u, true)
		"loom":
			ci.draw_colored_polygon(P.call([[-10, 0], [-4, -4.4], [4, -4.4], [10, 0], [4, 4.4], [-4, 4.4]]), ink)
			for q in [-1.6, 1.6]: ci.draw_line(c + Vector2(-3.6, q) * u, c + Vector2(3.6, q) * u, Color(1, 1, 1, .75), 1.1 * u, true)
			ci.draw_polyline(P.call([[10, 0], [11, 5], [6, 8.4], [-2, 7.4], [-8, 9]]), ink, 1.3 * u, true)
		"knives":
			for f in [-1.0, 1.0]:
				ci.draw_colored_polygon(P.call([[f * 8.5, -9.5], [f * 6.8, -4.4], [f * -1.2, 3.6], [f * -3, 1.8]]), ink)
				ci.draw_line(c + Vector2(f * -3, 3.6) * u, c + Vector2(f * -7.6, 8.4) * u, ink, 3.4 * u, true)

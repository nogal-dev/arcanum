class_name TreasureArt
## What each treasure looks like on its page (v0.167): stand-ins, drawn by code. c: the middle; k: how big, 1 for some 200 across.

static func draw(ci: CanvasItem, id: String, c: Vector2, k: float) -> void:
	ci.draw_set_transform(c, 0, Vector2.ONE * k)
	match id:
		"splinter":
			var beat := maxf(0, 1 - fposmod(Time.get_ticks_msec() / 1000.0, 6.0) / .6)
			for i in 4: ci.draw_arc(Vector2(0, -6), 58 + i * 9, 0, TAU, 40, Color("#8fdcff", .22 * beat * (1 - i * .2)), 5, true)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-14, -96), Vector2(26, -30), Vector2(12, 90), Vector2(-30, 18)]), Color("#143a5c"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-12, -86), Vector2(20, -28), Vector2(9, 78), Vector2(-24, 16)]), Color("#4fa8de").lerp(Color("#c8f2ff"), beat))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-12, -86), Vector2(2, -20), Vector2(-4, 40), Vector2(-24, 16)]), Color("#a8e2fa"))
			ci.draw_line(Vector2(3, -52), Vector2(12, -26), Color("#f2fdff"), 4, true)
		"knife":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-92, 45), Vector2(-60, 13), Vector2(2, -22), Vector2(15, 0), Vector2(-52, 37)]), Color("#221a14"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-85, 41), Vector2(-58, 17), Vector2(4, -18), Vector2(12, -2), Vector2(-54, 33)]), Color("#9aa1a6"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-85, 41), Vector2(-56, 27), Vector2(9, -9), Vector2(12, -2), Vector2(-54, 33)]), Color("#d3d9dc"))
			for q in [[-52, 23, 7], [-34, 10, 9], [-10, -6, 8], [-24, 9, 5], [-64, 31, 4]]: ci.draw_circle(Vector2(q[0], q[1]), q[2], Color("#a5552f", .85), true, -1, true)
			ci.draw_line(Vector2(10, -8), Vector2(80, -46), Color("#1f150e"), 32, true)
			ci.draw_line(Vector2(10, -8), Vector2(79, -45), Color("#a5805a"), 25, true)
			ci.draw_line(Vector2(12, -14), Vector2(75, -48), Color("#d8b98f"), 6, true)
			ci.draw_circle(Vector2(9, -7), 7, Color("#5a5f66"), true, -1, true)
			ci.draw_set_transform(c + Vector2(45, -27) * k, -.5, Vector2.ONE * k)
			ci.draw_string(Look.TITLE, Vector2(-6, 8), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#2d1a0d"))
		"whistle":
			ci.draw_colored_polygon(Pulse._rough(Vector2(0, 2), 104, 3.0, .07), Color("#8d7453"))
			ci.draw_colored_polygon(Pulse._rough(Vector2(0, 0), 98, 3.0, .07), Color("#a58a64"))
			ci.draw_polyline(PackedVector2Array([Vector2(-74, 32), Vector2(-90, 6), Vector2(-60, -14), Vector2(-46, 14)]), Color("#5c3c26"), 5, true)
			RimeSecretArt._bone(ci, Vector2(-84, 40), Vector2(86, -40), 3.2)
		"letter":
			ci.draw_set_transform(c, -.08, Vector2.ONE * k)
			ci.draw_rect(Rect2(-62, -76, 128, 160), Color(0, 0, 0, .2))
			ci.draw_rect(Rect2(-68, -82, 128, 160), Color("#7a6644"))
			ci.draw_rect(Rect2(-66, -80, 124, 156), Color("#f1e7ca"))
			for i in 8: ci.draw_line(Vector2(-52, -56 + i * 15), Vector2([40, 34, 42, 26, 38, 43, 30, -8][i], -56 + i * 15 + (i % 2)), Color("#4a3a55", .75), 2.6, true)
			ci.draw_line(Vector2(-66, -3), Vector2(58, -3), Color("#c4b48c"), 2)
			ci.draw_line(Vector2(14, 60), Vector2(44, 56), Color("#4a3a55"), 3.4, true)
	ci.draw_set_transform(Vector2.ZERO)

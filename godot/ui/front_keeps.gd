extends FrontWitch
## Her shelf: what she took out of the water, dry and with a label each; and beside it, the notches in the wall.

const BOARDS := [330.0, 600.0]


func build() -> void:
	what = "shelf"
	Witch._d().house = true
	var list := ["boots", "glasses", "ring", "cup"]
	if not Sinking._d().get("perkin", true) and Witch._d().cap == "": list.append("cap")
	if not ReedNight._d().get("drowned", []).is_empty(): list.append("lantern")
	for i in list.size():
		var row := i / 3
		spots[list[i]] = Rect2(320 + (i % 3) * 330, BOARDS[row] - 190, 250, 190)
	spots.marks = Rect2(1430, 130, 210, 660)
	at = "boots"


func _can_take() -> bool: return read.get("last", "") == at and (at == "boots" and not Witch._d().pipe or at == "cap" and Witch._d().cap == "")
func hints() -> Array:
	if at == "": return []
	if _can_take(): return [["interact", WitchWords.TAKE_PIPE if at == "boots" else WitchWords.TAKE_CAP]]
	return [["interact", WitchWords.P_READ if at != "marks" else WitchWords.U_LOOK]]


func press() -> bool:
	if at == "": return false
	if _can_take():
		if at == "boots":
			Witch._d().pipe = true
			view.say(WitchWords.TOOK_PIPE, Color("#ffe0a0"))
			People.add("wystan", "witch_pipe")
		else:
			Witch._d().cap = "taken"
			view.say(WitchWords.TOOK_CAP, Color("#ffe0a0"))
			spots.erase("cap")
			at = "boots"
			read.erase("last")
		Sound.play("latch")
		Save.save()
		return true
	read.last = at
	Sound.play("page")
	return true


func _draw() -> void:
	_boards_(Rect2(Vector2.ZERO, SIZE), Color("#8d6a48"), 118, 3)
	for y: float in BOARDS:
		draw_rect(Rect2(250, y + 34, 1080, 26), Color(0, 0, 0, .28))
		draw_rect(Rect2(250, y, 1080, 34), Color("#4a3120"))
		draw_rect(Rect2(250, y, 1080, 9), Color("#7a5636"))
		for x: float in [330.0, 1240.0]: draw_colored_polygon(PackedVector2Array([Vector2(x - 13, y + 34), Vector2(x + 13, y + 34), Vector2(x, y + 104)]), Color("#3a2618"))
	for id in spots:
		if id == "marks": continue
		var r: Rect2 = spots[id]
		_ringed(r, id == at)
		_thing(id, Vector2(r.get_center().x, r.end.y))
		# its label, hanging from the board
		var l := Rect2(r.get_center().x - 74, r.end.y + 8, 148, 46)
		draw_rect(l, Color("#e9dfc6"))
		draw_rect(l, Color("#6d5636"), false, 2)
		for i in 2: draw_line(l.position + Vector2(14, 16 + i * 14), l.position + Vector2(130 - i * 44, 15 + i * 14), Color(INK, .8), 3, true)
	_notches()
	if read.has("last"):
		var s: String = T(WitchWords.L[read.last])
		if read.last == "lantern": s = s.format({"names": ", ".join(PackedStringArray(ReedNight._d().drowned.map(func(x): return T(Quests._npc(x).name))))})
		_strip(s)


func _notches() -> void:
	var r: Rect2 = spots.marks
	_ringed(r, at == "marks")
	for i in 11:
		var y := r.end.y - 40 - i * i * 2.6 - i * 26
		draw_line(Vector2(r.position.x + 30, y), Vector2(r.position.x + 128 + (i % 2) * 14, y - 3), Color("#2c1c10"), 8, true)
		draw_line(Vector2(r.position.x + 32, y + 6), Vector2(r.position.x + 126 + (i % 2) * 14, y + 3), Color("#c9a37a"), 3, true)
		draw_line(Vector2(r.position.x + 154, y - 4), Vector2(r.position.x + 194, y - 5), Color("#2c1c10", .8), 3, true)


## Each thing, standing on its board (c is the middle of its foot).
func _thing(id: String, c: Vector2) -> void:
	var p := func(q: Array) -> PackedVector2Array: return PackedVector2Array(q.map(func(v): return c + Vector2(v[0], v[1])))
	var shape := func(q: Array, col: String) -> void:
		var pts: PackedVector2Array = p.call(q)
		draw_colored_polygon(pts, Color(col))
		pts.append(pts[0])
		draw_polyline(pts, Color("#1a120c"), 5, true)
	match id:
		"boots":
			for x: float in [-84.0, 0.0]:
				shape.call([[x, 0], [x, -138], [x + 46, -142], [x + 48, -46], [x + 84, -30], [x + 88, 0]], "#5a3d28")
				draw_line(c + Vector2(x + 2, -120), c + Vector2(x + 46, -123), Color("#8a6544"), 6, true)
			if not Witch._d().pipe:
				draw_line(c + Vector2(96, -8), c + Vector2(60, -62), Color("#1a120c"), 13, true)
				draw_line(c + Vector2(96, -8), c + Vector2(60, -62), Color("#c9a56a"), 7, true)
				shape.call([[86, 0], [82, -34], [116, -36], [112, 0]], "#7a3f24")
		"glasses":
			for x: float in [-44.0, 44.0]:
				draw_circle(c + Vector2(x, -46), 38, Color("#bcd8e4", .5), true, -1, true)
				draw_arc(c + Vector2(x, -46), 38, 0, TAU, 36, Color("#1a120c"), 11, true)
				draw_arc(c + Vector2(x, -46), 38, 0, TAU, 36, Color("#a88a4a"), 6, true)
				draw_arc(c + Vector2(x, -46), 26, 3.6, 4.6, 10, Color.WHITE, 4, true)
			draw_arc(c + Vector2(0, -44), 9, PI, TAU, 12, Color("#a88a4a"), 6, true)
		"ring":
			shape.call([[-60, 0], [-52, -24], [52, -24], [60, 0]], "#7d8f6a")
			draw_arc(c + Vector2(0, -56), 28, 0, TAU, 36, Color("#1a120c"), 17, true)
			draw_arc(c + Vector2(0, -56), 28, 0, TAU, 36, Color("#e0b84a"), 10, true)
			draw_arc(c + Vector2(0, -56), 30, 3.7, 4.7, 12, Color("#fff0b8"), 4, true)
		"cup":
			draw_arc(c + Vector2(52, -52), 26, -PI / 2, PI / 2, 18, Color("#1a120c"), 17, true)
			draw_arc(c + Vector2(52, -52), 26, -PI / 2, PI / 2, 18, Color("#8d99a2"), 9, true)
			shape.call([[-46, 0], [-52, -98], [52, -98], [46, 0]], "#9aa7b0")
			draw_line(c + Vector2(-34, -90), c + Vector2(-30, -12), Color("#d6e0e6"), 8, true)
		"cap":
			shape.call([[-78, 0], [-70, -44], [-34, -84], [22, -88], [62, -50], [70, 0]], "#8f7420")
			shape.call([[-86, 0], [-84, -22], [74, -22], [78, 0]], "#c39a34")
			draw_circle(c + Vector2(-4, -92), 12, Color("#5a3a24"), true, -1, true)
		"lantern":
			shape.call([[-40, 0], [-40, -14], [40, -14], [40, 0]], "#3a4046")
			shape.call([[-30, -14], [-34, -100], [34, -100], [30, -14]], "#dcd3b0")
			for x: float in [-12.0, 12.0]: draw_line(c + Vector2(x, -14), c + Vector2(x, -100), Color("#3a4046"), 5, true)
			shape.call([[-42, -100], [0, -138], [42, -100]], "#3a4046")
			draw_arc(c + Vector2(0, -146), 14, 0, TAU, 20, Color("#3a4046"), 5, true)

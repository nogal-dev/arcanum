extends FrontWitch
## The plan on her table: the causeway from above, in brown ink, with the date of every stretch that gave way.

var _road := PackedVector2Array()
var _marks := {}


func build() -> void:
	what = "plan"
	var map: Dictionary = Run.zone.map.quest
	for i in range(0, map.route.size(), 2): _road.append(_at(Vector2(map.route[i], map.route[i + 1])))
	if Sinking._d().get("sunk", false): _marks.first = [map.gives[0], map.gives[2]]
	if ReedNight._d().get("fell", false): _marks.second = map.second
	_marks.hold = [map.lost[0][0], map.lost[2][1]]
	for id in _marks:
		var c := _at(Sinking.point((_marks[id][0] + _marks[id][1]) / 2))
		var size_ := Vector2(300, 86) if id == "hold" else Vector2(130, 96)
		spots[id] = Rect2(c - size_ / 2, size_)
	spots.window = Rect2(_at(Vector2(177, 118.8) * 48) - Vector2(56, 56), Vector2(112, 112))
	at = "hold"


## The marsh, on her sheet.
func _at(p: Vector2) -> Vector2: return Vector2(300, 170) + (p / 48.0 - Vector2(62, 36)) * Vector2(10.6, 7.2)


func hints() -> Array: return [["interact", WitchWords.P_READ]] if at != "" else []
func press() -> bool:
	if at == "": return false
	read.last = at
	Sound.play("page")
	if at == "hold": Witch.know()
	return true


func _draw() -> void:
	_boards_(Rect2(Vector2.ZERO, SIZE), Color("#6b4a2e"), 150)
	var sheet := Rect2(230, 90, 1460, 850)
	draw_rect(Rect2(sheet.position + Vector2(14, 20), sheet.size), Color(0, 0, 0, .4))
	draw_rect(sheet, Color("#e2d3ae"))
	for i in 26: draw_circle(sheet.position + Vector2(fmod(i * 397.0, sheet.size.x), fmod(i * 223.0, sheet.size.y)), 26 + (i * 13) % 60, Color(.55, .42, .22, .035))
	draw_rect(sheet.grow(-22), Color(INK, .5), false, 3)
	# the water, in short strokes, and the land it leaves
	for y in range(150, 920, 34): for x in range(280, 1650, 74):
		var p := Vector2(x + (y / 34 % 2) * 37, y)
		var w_ := (p - Vector2(300, 170)) / Vector2(10.6, 7.2) + Vector2(62, 36)
		if Tide.ground(w_ * 48) < .16: draw_arc(p, 11, PI + .4, TAU - .4, 8, Color("#5d86a0", .7), 2.4, true)
	# the road, both its sides and its boards
	for side: float in [-9.0, 9.0]:
		var l := PackedVector2Array()
		for i in _road.size(): l.append(_road[i] + (_road[mini(i + 1, _road.size() - 1)] - _road[maxi(i - 1, 0)]).normalized().orthogonal() * side)
		draw_polyline(l, INK, 4, true)
	for i in range(0, _road.size() - 1, 2):
		var n := (_road[i + 1] - _road[i]).normalized().orthogonal() * 9
		draw_line(_road[i] - n, _road[i] + n, Color(INK, .7), 2, true)
	# the Archive, and its window
	var w := spots.window as Rect2
	draw_rect(w.grow(-16), Color("#e2d3ae"))
	draw_rect(w.grow(-16), INK, false, 5)
	for i in 4: draw_line(w.position + Vector2(18, 24 + i * 24), w.position + Vector2(44 + i * 8, 18 + i * 20), Color(INK, .5), 2)
	draw_arc(w.get_center(), 15, 0, TAU, 20, Color("#a03a24"), 5, true)
	for id in _marks:
		var g: Array = _marks[id]
		var blue: bool = id == "hold"
		for part in (Run.zone.map.quest.lost if blue else [g]):
			var l := PackedVector2Array()
			for k in 9: l.append(_at(Sinking.point(lerpf(part[0], part[1], k / 8.0))))
			if blue: draw_polyline(l, BLUE.darkened(.25), 24, true)
			else:
				var c := _at(Sinking.point((g[0] + g[1]) / 2))
				for a: float in [-1.0, 1.0]: draw_line(c + Vector2(-26, -26 * a), c + Vector2(26, 26 * a), Color("#a03a24"), 7, true)
		var c := (spots[id] as Rect2)
		for i in 2: draw_line(c.position + Vector2(10, -16 - i * 13), c.position + Vector2(c.size.x * (.9 - i * .3), -18 - i * 13), Color(INK, .8), 3, true)
	for id in spots: _ringed(spots[id], id == at)
	if read.has("last"): _strip(T(WitchWords.P[read.last]))

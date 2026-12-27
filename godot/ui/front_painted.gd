extends FrontWitch
## What La Calma used to paint (v0.146), in the room behind the three bowls: the bird, the clouds behind her, the rain, and people glad of
## it. A stand-in, by code, as the wall of names is.

var _page := 0
var _t := 0.0


func build() -> void: what = "painted"
func lit() -> bool: return false
func hints() -> Array: return [["interact", StormWords.P_READ]] if _page == 0 else []
func press() -> bool:
	if _page > 0: return false
	_page = 1
	_t = 0.0
	Sound.play("page")
	Basins.looked()
	return true
func update(dt: float) -> void:
	_t += dt
	queue_redraw()


func _blob(p: Vector2, r: Vector2, c: Color, seed_: int) -> void:
	var n := RandomNumberGenerator.new()
	n.seed = seed_
	var pts := PackedVector2Array()
	for i in 26: pts.append(p + Vector2(cos(i * TAU / 26) * r.x, sin(i * TAU / 26) * r.y) * n.randf_range(.88, 1.08))
	draw_colored_polygon(pts, c)


func _stroke(pts: Array, c: Color, wide: float) -> void:
	var line := PackedVector2Array()
	for q in pts: line.append(Vector2(q[0], q[1]))
	line = NestArt._smooth(line)
	draw_polyline(line, c, wide, true)
	draw_circle(line[0], wide / 2, c, true, -1, true)
	draw_circle(line[-1], wide / 2, c, true, -1, true)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#6d6258"))
	# (closer: down to where the people are)
	var k := smoothstep(0, 1.5, _t) if _page > 0 else 0.0
	var zoom := lerpf(1.0, 1.75, k)
	draw_set_transform(Vector2(-640 * k, -870 * k), 0, Vector2.ONE * zoom)
	var r := RandomNumberGenerator.new()
	r.seed = 21
	for i in 150: _blob(Vector2(r.randf() * 1920, r.randf() * 1200), Vector2(r.randf_range(40, 170), r.randf_range(12, 60)), Color(0, 0, 0, .05) if i % 2 else Color(1, .95, .85, .05), i)
	var white := Color("#ece5d6", .93)
	var ochre := Color("#a8743a", .9)
	var red := Color("#8e3a2a", .9)
	var blue := Color("#4d6f86", .85)
	var green := Color("#5d7a45", .88)
	# the land, green as far as it goes
	for i in 13: _blob(Vector2(80 + i * 150, 985 + 24 * sin(i * 1.3)), Vector2(130, 62), green.darkened(.08 * (i % 3)), 40 + i)
	for i in 70: _stroke([[30 + i * 27, 955 + 20 * sin(i * .7)], [36 + i * 27, 930 + 20 * sin(i * .7)], [44 + i * 27, 912 + 20 * sin(i * .7)]], green.lightened(.16), 5)
	# clouds in a line, like sheep, and the rain under them
	for i in 7:
		var c := Vector2(1330 + (i % 4) * 150 - i * 40, 250 + (i % 3) * 92 + i * 14)
		for j in 5: _blob(c + Vector2(cos(j * 1.3) * 52, sin(j * 1.3) * 26), Vector2(48, 36), Color("#cfd3d2", .92).darkened(.05 * (j % 2)), i * 9 + j)
		_stroke([[c.x - 60, c.y + 52], [c.x - 10, c.y + 60], [c.x + 58, c.y + 50]], blue, 6)
	for i in 110:
		var p := Vector2(760 + fmod(i * 97.0, 1080), 470 + fmod(i * 61.0, 400))
		_stroke([[p.x, p.y], [p.x - 7, p.y + 17], [p.x - 11, p.y + 34]], blue, 4)
	# her, from one side to the other
	for s in [-1, 1]:
		var side := Vector2(760, 330)
		for i in 9:
			var a: float = lerpf(.25, 1.15, i / 8.0)
			var far := side + Vector2(s * cos(a - .55), -.55 + sin(a) * .78) * lerpf(640, 250, i / 8.0)
			var mid := side.lerp(far, .55) + Vector2(0, -88 + i * 9)
			_stroke([[side.x + s * 26, side.y - 16 + i * 5], [mid.x, mid.y], [far.x, far.y]], white if i % 3 else Color("#c9cfd2", .92), 34 - i * 1.6)
			_stroke([[side.x + s * 40, side.y + i * 5], [mid.x, mid.y + 16], [far.x, far.y + 9]], Color("#6d6258", .55), 4)
	_blob(Vector2(760, 372), Vector2(78, 158), white, 3)
	for i in 5: _stroke([[760, 500], [760 + (i - 2) * 34, 590], [760 + (i - 2) * 62, 690]], white, 25)
	_blob(Vector2(748, 206), Vector2(52, 47), white, 4)
	_stroke([[700, 214], [662, 226], [640, 244]], ochre, 18)
	for i in 3: _stroke([[776, 176], [812 + i * 12, 146 - i * 14], [852 + i * 16, 132 - i * 20]], red, 9)
	draw_circle(Vector2(734, 200), 9, Color("#1f1a16"), true, -1, true)
	# people, with their arms up; one has a drum
	for i in 15:
		var p := Vector2(330 + i * 92, 868 + 30 * sin(i * 2.1))
		var c: Color = [red, ochre, Color("#3d2b20", .92)][i % 3]
		var j := 9 * sin(i * 1.7)
		_stroke([[p.x, p.y - 46], [p.x + j * .3, p.y - 12]], c, 15)
		draw_circle(p + Vector2(0, -66), 11, c, true, -1, true)
		_stroke([[p.x, p.y - 12], [p.x - 13 + j, p.y + 10], [p.x - 17, p.y + 30]], c, 8)
		_stroke([[p.x, p.y - 12], [p.x + 15, p.y + 6], [p.x + 11 + j, p.y + 30]], c, 8)
		if i == 6:
			_blob(p + Vector2(38, -22), Vector2(25, 21), ochre, 90)
			_stroke([[p.x + 18, p.y - 34], [p.x + 38, p.y - 42], [p.x + 57, p.y - 34]], c, 5)
			for s in [-1, 1]: _stroke([[p.x, p.y - 44], [p.x + 17, p.y - 58 + s * 7], [p.x + 34, p.y - 46 + s * 5]], c, 7)
			continue
		for s in [-1, 1]: _stroke([[p.x, p.y - 42], [p.x + s * 17, p.y - 62], [p.x + s * (21 + j * .4), p.y - 94]], c, 7)
	# whoever painted it, in the corner
	var h := Vector2(1560, 1010)
	_blob(h, Vector2(62, 66), red, 8)
	for i in 4: _stroke([[h.x - 40 + i * 27, h.y - 40], [h.x - 52 + i * 34, h.y - 92], [h.x - 60 + i * 39, h.y - 138 + absf(i - 1.4) * 14]], red, 25)
	_stroke([[h.x - 44, h.y + 14], [h.x - 86, h.y - 12], [h.x - 112, h.y - 46]], red, 24)
	draw_set_transform(Vector2.ZERO)
	if _t > .5: _strip(T(StormWords.B_PAINT if _page == 0 else StormWords.B_PAINT2))

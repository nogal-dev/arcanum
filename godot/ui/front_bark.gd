extends FrontWitch
## The big tree of the glass wood once its ice has gone (v0.167, "Yrsa's joke"): what she cut in it on the morning of the water. Stand-in, by code.

var _in := 0.0
var _r := RandomNumberGenerator.new()


func build() -> void:
	super.build()
	what = "bark"
	RimeSecrets._d().bark = true
	Save.save()


func lit() -> bool: return true
func hints() -> Array: return [["interact", RimeSecretWords.H_KNIFE]] if not Treasures.found("knife") else []
func press() -> bool:
	if Treasures.found("knife"): return false
	Treasures.give("knife")
	Sound.play("latch", null, -4, 1.4)
	return true
func update(dt: float) -> void:
	_in += dt
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#b9d4e2"))
	for i in 14: draw_rect(Rect2(0, i * 90, SIZE.x, 90), Color(.55, .72, .82, .5 * (1 - i / 14.0)))
	_r.seed = 7
	# the trunk, as wide as the scene, with its bark in long plates
	var l := 250.0
	var r := 1670.0
	draw_rect(Rect2(l - 26, 0, r - l + 52, SIZE.y), Color("#2a1c12"))
	draw_rect(Rect2(l, 0, r - l, SIZE.y), Color("#6e4e33"))
	for i in 150:
		var x := _r.randf_range(l + 10, r - 10)
		var y := _r.randf_range(-100, SIZE.y)
		var long := _r.randf_range(90, 300)
		var bow := _r.randf_range(-16, 16)
		var pts := PackedVector2Array()
		for k in 7: pts.append(Vector2(x + bow * sin(k / 6.0 * PI) + 5 * sin(k * 2.1 + i), y + long * k / 6.0))
		draw_polyline(pts, Color("#3b2718", .8), _r.randf_range(5, 13), true)
		for k in pts.size(): pts[k] += Vector2(7, 2)
		draw_polyline(pts, Color("#94704c", .55), 3.5, true)
	for i in 16:
		draw_rect(Rect2(l + i * 13, 0, 13, SIZE.y), Color(.08, .04, .02, .62 * (1 - i / 16.0)))
		draw_rect(Rect2(r - (i + 1) * 20, 0, 20, SIZE.y), Color(.08, .04, .02, .7 * (1 - i / 16.0)))
	# what she shaved smooth, to write on
	var bare := PackedVector2Array()
	for i in 40:
		var a := i * TAU / 40
		bare.append(Vector2(960, 470) + Vector2(signf(cos(a)) * pow(absf(cos(a)), .55) * 590, signf(sin(a)) * pow(absf(sin(a)), .6) * 320) * (1 + .018 * sin(i * 2.7)))
	draw_colored_polygon(bare, Color("#4a3220"))
	for i in bare.size(): bare[i] = Vector2(960, 474) + (bare[i] - Vector2(960, 470)) * .975
	draw_colored_polygon(bare, Color("#c49a68"))
	for i in 26:
		var y := 200 + i * 21.0
		draw_line(Vector2(440 + 22 * sin(i * 1.9), y), Vector2(1480 + 22 * sin(i * 2.3), y + 6 * sin(i * 1.0)), Color("#a87d4e", .45), 3, true)
	var C := RimeSecretWords.CARVED
	_cut(T(C[0]), 280, 96)
	_cut(T(C[1]), 410, 47)
	_cut(T(C[2]), 505, 47)
	_cut(T(C[3]), 640, 42)
	# some of the ice is still on it
	for q in [[l + 40, 90, 120], [r - 90, 250, 90], [l + 70, 930, 150], [r - 60, 860, 130], [l + 10, 430, 70]]:
		draw_colored_polygon(Pulse._rough(Vector2(q[0], q[1]), q[2], q[2], .16), Color(.72, .91, .98, .8))
		draw_colored_polygon(Pulse._rough(Vector2(q[0] - 10, q[1] - 14), q[2] * .66, q[2], .16), Color(.93, .99, 1, .85))
	var k := Vector2(1300, 668)
	draw_line(k + Vector2(-15, -7), k + Vector2(15, 7), Color("#25160c"), 9, true)
	if not Treasures.found("knife"):
		draw_line(k + Vector2(18, 22), k + Vector2(150, 118), Color(0, 0, 0, .3), 34, true)
		draw_line(k, k + Vector2(44, 25), Color("#221a14"), 29, true)
		draw_line(k, k + Vector2(44, 25), Color("#a3aaae"), 20, true)
		draw_line(k + Vector2(4, -4), k + Vector2(44, 19), Color("#dbe1e4"), 6, true)
		for q in [[12, 12, 5], [30, 20, 6]]: draw_circle(k + Vector2(q[0], q[1]), q[2], Color("#a5552f", .85), true, -1, true)
		draw_line(k + Vector2(48, 27), k + Vector2(156, 88), Color("#1f150e"), 42, true)
		draw_line(k + Vector2(48, 27), k + Vector2(155, 87), Color("#a5805a"), 31, true)
		draw_line(k + Vector2(54, 24), k + Vector2(152, 79), Color("#d5b487"), 8, true)
		draw_circle(k + Vector2(48, 27), 9, Color("#5a5f66"), true, -1, true)
		draw_set_transform(k + Vector2(104, 60), .51)
		draw_string(Look.TITLE, Vector2(-9, 11), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#2d1a0d"))
		draw_set_transform(Vector2.ZERO)
	if _in > .6: _strip(T(RimeSecretWords.BARK if not Treasures.found("knife") else RimeSecretWords.BARK_AFTER))


## Cut with a knife: each letter a little off, dark inside, with its lit edge below.
func _cut(s: String, y: float, size_: int) -> void:
	var f := Look.TITLE
	while f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x > 1010: size_ -= 1
	var x := 960 - f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x / 2
	for i in s.length():
		var c := s[i]
		var off := Vector2(x, y + 3.5 * sin(i * 2.3 + y))
		draw_string(f, off + Vector2(2, 3.5), c, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, Color("#ecc794"))
		draw_string_outline(f, off, c, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 3, Color("#3a2010"))
		draw_string(f, off, c, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, Color("#3a2010"))
		x += f.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x

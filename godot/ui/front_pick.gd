extends FrontWitch
## The giant's pick, in the stopped waterfall (v0.167), looked at from close: the name and the sign on its head, and what hangs from it. Stand-in, by code.

var _in := 0.0
var _r := RandomNumberGenerator.new()


func build() -> void:
	super.build()
	what = "pick"


func lit() -> bool: return true
func hints() -> Array: return [["interact", RimeSecretWords.H_WHISTLE]] if not Treasures.found("whistle") else []
func press() -> bool:
	if Treasures.found("whistle"): return false
	Treasures.give("whistle")
	Sound.play("organ", null, -4, .5)
	return true
func update(dt: float) -> void:
	_in += dt
	queue_redraw()


func _draw() -> void:
	_r.seed = 3
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#3b86a6"))
	for i in 70:
		var x := _r.randf_range(-40, SIZE.x)
		draw_rect(Rect2(x, 0, _r.randf_range(10, 70), SIZE.y), Color(["#2f7797", "#64b0ca", "#a9deee", "#4b9bb9"][i % 4], .4))
	# the handle, going off to the right
	var a := Vector2(620, 560)
	var b := Vector2(2040, 760)
	draw_line(a + Vector2(20, 60), b + Vector2(20, 60), Color(0, .1, .2, .35), 210, true)
	draw_line(a, b, Color("#22160d"), 206, true)
	draw_line(a, b, Color("#80593a"), 184, true)
	draw_line(a + Vector2(0, -50), b + Vector2(0, -50), Color("#a87d52"), 52, true)
	for i in 34:
		var k := _r.randf()
		var o := _r.randf_range(-80, 80)
		draw_line(a.lerp(b, k * .9) + Vector2(0, o), a.lerp(b, k * .9 + .1) + Vector2(0, o), Color("#5d3e25", .55), 4, true)
	for k in [.34, .84]:
		draw_line(a.lerp(b, k - .11), a.lerp(b, k + .11), Color("#d8b384"), 158, true)
		for i in 5: draw_line(a.lerp(b, k - .09 + i * .042) + Vector2(4, -76), a.lerp(b, k - .09 + i * .042) + Vector2(-8, 76), Color("#b58d5c"), 7, true)
	# the head
	var h := PackedVector2Array([Vector2(300, -80), Vector2(560, 90), Vector2(700, 330), Vector2(742, 560), Vector2(706, 800), Vector2(570, 1040), Vector2(320, 1240), Vector2(330, 860), Vector2(300, 560), Vector2(330, 260)])
	var out := PackedVector2Array()
	for p in h: out.append(Vector2(520, 560) + (p - Vector2(520, 560)) * 1.045)
	draw_colored_polygon(out, Color("#12161a"))
	draw_colored_polygon(h, Color("#717c87"))
	draw_colored_polygon(PackedVector2Array([Vector2(560, 90), Vector2(700, 330), Vector2(742, 560), Vector2(706, 800), Vector2(570, 1040), Vector2(640, 800), Vector2(668, 560), Vector2(634, 330)]), Color("#b8c4cd"))
	for i in 46:
		var p := Vector2(_r.randf_range(350, 640), _r.randf_range(140, 980))
		draw_line(p, p + Vector2(_r.randf_range(-30, 30), _r.randf_range(-50, 50)), Color(["#8f9aa4", "#59636d"][i % 2], .5), 3, true)
	for q in [["#dfe8ee", Vector2(3, 5)], ["#20262c", Vector2.ZERO]]:
		RimeSecretArt.sign_(self, Vector2(486, 790) + q[1], 82, Color(q[0]), 15)
		draw_set_transform(Vector2(530, 690) + q[1], -PI / 2)
		draw_string(Look.TITLE, Vector2.ZERO, "HRODVAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 92, Color(q[0]))
		draw_set_transform(Vector2.ZERO)
	# and the ice that has it
	for q in [[240, 120, 210], [230, 420, 170], [215, 720, 185], [250, 1020, 220]]:
		draw_colored_polygon(Pulse._rough(Vector2(q[0], q[1]), q[2], q[1], .1), Color("#5fb0cc"))
		draw_colored_polygon(Pulse._rough(Vector2(q[0] - 22, q[1] - 16), q[2] * .86, q[1], .1), Color("#c4ecf8"))
	draw_rect(Rect2(-900, 0, 1070, SIZE.y), Color("#c4ecf8"))
	# what hangs from it
	var s := a.lerp(b, .62)
	draw_line(s + Vector2(-8, -100), s + Vector2(-14, 98), Color("#2b1c12"), 20, true)
	draw_line(s + Vector2(-8, -100), s + Vector2(-14, 98), Color("#6a452b"), 12, true)
	var d := 10 * sin(_in * 1.3)
	draw_line(s + Vector2(-14, 98), s + Vector2(-14 + d * .4, 140), Color("#4a301d"), 10, true)
	if not Treasures.found("whistle"): RimeSecretArt._bone(self, s + Vector2(-190, 156 + d), s + Vector2(200, 168 - d), 8.5)
	draw_set_transform(Vector2(0, 100))
	if _in > .6: _strip(T(RimeSecretWords.PICK if not Treasures.found("whistle") else RimeSecretWords.PICK_AFTER))
	draw_set_transform(Vector2.ZERO)

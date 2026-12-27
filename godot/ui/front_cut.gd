extends FrontWitch
## Ragna's cut from close (v0.157, "One is missing"): a face of ice sawn in blocks as long as an arm, and one hole as long as a man, with the end
## of a scarf left at its edge. Drawn by code over the wall's own ice, stand-ins.

const LONG := Rect2(560, 390, 940, 300)
const SCARF := Vector2(1470, 610)
var _said := ""


func lit() -> bool: return true
func build() -> void:
	super.build()
	what = "cut"
	spots = {"small": Rect2(250, 420, 230, 230), "marks": Rect2(620, 410, 420, 110), "long": Rect2(620, 530, 620, 150), "scarf": Rect2(SCARF - Vector2(90, 90), Vector2(190, 200))}
	at = "long"
	_said = "start"


func hints() -> Array: return [["interact", MissingWords.H_LOOK]]


func press() -> bool:
	_said = at
	read[at] = true
	if at == "scarf" and Missing.state() in ["", "told"]:
		Sound.play("latch", Vector2.INF, -2, .8)
		Missing.find()
	else: Sound.play("latch", Vector2.INF, -12, 1.6)
	return true


func update(dt: float) -> void:
	var was := at
	super.update(dt)
	if was != at and _said != "scarf": _said = ""


func _draw() -> void:
	draw_texture_rect_region(tex("wall-ice"), Rect2(Vector2.ZERO, SIZE), Rect2(Vector2.ZERO, tex("wall-ice").get_size() * Vector2(.5, 1)))
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(.55, .80, .90, .16))
	# the blocks she has taken, an arm long each, in rows
	for q in [[60, 150], [310, 150], [560, 130], [810, 140], [1060, 130], [1310, 150], [1560, 160], [30, 420], [250, 420], [1600, 430], [120, 720], [400, 740], [680, 735], [960, 740], [1240, 735], [1520, 740]]: _gap(Rect2(q[0], q[1], 226, 214))
	_gap(LONG)
	# the saw went round it: fine lines, all one way, still sharp
	for i in 46: draw_line(LONG.position + Vector2(14 + i * 20, 12), LONG.position + Vector2(24 + i * 20, 92 + 9 * sin(i * 1.7)), Color(.90, .99, 1, .34), 2.4, true)
	# the smoothed hollow his back left, and what was left of the scarf
	for i in 5: draw_circle(LONG.get_center() + Vector2(-190 + i * 95, 44), 74 - 6 * absf(i - 2), Color(.02, .10, .16, .16), true, -1, true)
	if Missing.state() in ["", "told"]: _scarf(SCARF)
	elif _said == "scarf": _scarf(Vector2(960, 640), 2.1)
	if at != "" and not (_said == "scarf" and at == "scarf"):
		var r: Rect2 = spots[at]
		for k in 3: draw_rect(r.grow(10 + k * 4), Color(1, .84, .42, .6 - k * .18), false, 4)
	if _said == "start": _strip(T(MissingWords.CUT_START))
	elif _said != "": _strip(T(MissingWords.CUT_SPOTS[_said]))


func _gap(r: Rect2) -> void:
	draw_rect(r, Color(.03, .15, .22, .88))
	draw_rect(Rect2(r.position + Vector2(20, 24), r.size - Vector2(20, 24)), Color(.07, .27, .37, .92))
	for i in 4: draw_line(r.position + Vector2(24, 40 + i * r.size.y / 5), r.position + Vector2(r.size.x - 8, 34 + i * r.size.y / 5), Color(.60, .88, .96, .16), 3, true)
	draw_polyline(PackedVector2Array([r.position + Vector2(0, r.size.y), r.position, r.position + Vector2(r.size.x, 0)]), Color(.03, .12, .18, .9), 7, true)
	draw_polyline(PackedVector2Array([r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]), Color(.90, 1, 1, .85), 7, true)


## A hand's breadth of red wool: rows of stitches, a fringe on one side and a clean cut on the other.
func _scarf(p: Vector2, k := 1.0) -> void:
	draw_set_transform(p, -.22, Vector2.ONE * k)
	var ink := Color("#2a0f12")
	draw_rect(Rect2(-72, -36, 130, 92), Color(0, 0, 0, .3))
	for i in 7:
		draw_line(Vector2(48, -36 + i * 13), Vector2(76 + 6 * sin(i * 2.0), -34 + i * 13), ink, 9, true)
		draw_line(Vector2(48, -36 + i * 13), Vector2(76 + 6 * sin(i * 2.0), -34 + i * 13), Color("#c2403c"), 5, true)
	draw_rect(Rect2(-80, -46, 132, 94), ink)
	draw_rect(Rect2(-76, -42, 124, 86), Color("#a93431"))
	for y in 6: for x in 9:
		var q := Vector2(-70 + x * 13.4, -36 + y * 14)
		draw_line(q, q + Vector2(5, 9), Color("#d8625a"), 3, true)
		draw_line(q + Vector2(10, 0), q + Vector2(5, 9), Color("#d8625a"), 3, true)
	draw_line(Vector2(-78, -46), Vector2(-78, 48), Color("#f0e2d8"), 4)
	draw_set_transform(Vector2.ZERO)

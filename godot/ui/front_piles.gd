extends FrontWitch
## Under the causeway, at low water, from a boat: the piles that should have given years ago, and what holds them.

const PILE := [430.0, 960.0, 1490.0]
var _melt := 0.0
var _new := 0.0
var _seen := {}


func build() -> void:
	what = "piles"
	for i in 3: spots["pile%d" % i] = Rect2(PILE[i] - 130, 300, 260, 430)
	at = "pile1"


func _exit_tree() -> void: if not read.is_empty() or with_wystan(): Witch.seen_piles()


func hints() -> Array: return [["interact", WitchWords.U_LOOK]] if at != "" else []
func press() -> bool:
	if at == "": return false
	if not _seen.has(at): _seen[at] = mini(_seen.size(), 2)
	read.last = at
	Sound.play("page")
	return true


func conjures() -> bool: return true
func target() -> Vector2: return spots[at if at != "" else "pile1"].get_center()
func conjure(el: String) -> String:
	if el in ["fire", "steam", "lightning"]:
		_melt = 1.0
		return WitchWords.U_HOT_WY if with_wystan() else WitchWords.U_HOT
	if el == "frost":
		_new = 1.0
		return WitchWords.U_COLD
	return WitchWords.U_NONE


func update(dt: float) -> void:
	_melt = maxf(0, _melt - dt * .3)
	super.update(dt)


func _draw() -> void:
	# the dark under there, and the light that comes in from the far side
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#12202a"))
	for i in 8: draw_rect(Rect2(0, 300 + i * 26, SIZE.x, 500 - i * 52), Color(.35, .5, .56, .05))
	for i in 5: draw_rect(Rect2(180 + i * 370, 260, 44, 480), Color("#1b2c36"))
	# the water, with their light on it
	draw_rect(Rect2(0, 730, SIZE.x, 470), Color("#0f2a38"))
	for i in 40:
		var x := fmod(i * 397.0 + sin(t * .6 + i) * 30, SIZE.x)
		var y := 745 + fmod(i * 71.0, 300)
		draw_line(Vector2(x, y), Vector2(x + 90 + (i % 4) * 30, y), Color(.45, .72, .85, .22), 4, true)
	# the boards overhead: they give a little where it melts
	var sag := 16 * smoothstep(0, 1, _melt)
	draw_rect(Rect2(0, 0, SIZE.x, 230 + sag), Color("#2a1b10"))
	for x in range(-20, 1960, 96):
		draw_rect(Rect2(x, 0, 88, 218 + sag * (.5 + .5 * sin(x * .01))), Color("#4a3220").lightened(.03 * sin(x)))
		draw_line(Vector2(x + 92, 0), Vector2(x + 92, 214), Color(.6, .8, .9, .2), 3)
	draw_rect(Rect2(0, 218 + sag, SIZE.x, 44), Color("#38251a"))
	draw_rect(Rect2(0, 218 + sag, SIZE.x, 8), Color("#5a4030"))
	for i in 3: _pile(i)
	if with_wystan(): _his_hand()
	# the edge of the boat you are in
	draw_colored_polygon(PackedVector2Array([Vector2(0, 1200), Vector2(0, 1060), Vector2(500, 1010), Vector2(1420, 1010), Vector2(1920, 1060), Vector2(1920, 1200)]), Color("#6b4a2c"))
	draw_polyline(PackedVector2Array([Vector2(0, 1060), Vector2(500, 1010), Vector2(1420, 1010), Vector2(1920, 1060)]), Color("#a07a4c"), 14, true)
	if read.has("last"):
		var n: int = _seen[read.last]
		_strip(T(WitchWords.U[n]) + (" " + T(WitchWords.U_WY[n]) if with_wystan() else ""))


func _pile(i: int) -> void:
	var x: float = PILE[i]
	var id := "pile%d" % i
	# rotten to the heart: it is eaten away in the middle, and only the ice joins its two ends
	draw_colored_polygon(PackedVector2Array([Vector2(x - 58, 250), Vector2(x + 58, 250), Vector2(x + 44, 420), Vector2(x + 10, 470), Vector2(x - 30, 440), Vector2(x - 50, 400)]), Color("#4a3626"))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 50, 760), Vector2(x - 40, 610), Vector2(x - 6, 560), Vector2(x + 34, 600), Vector2(x + 52, 760)]), Color("#3b2b1f"))
	for k in 5: draw_line(Vector2(x - 40 + k * 20, 260), Vector2(x - 34 + k * 16, 400), Color("#2c1f15"), 4, true)
	var out := PackedVector2Array()
	for k in 24:
		var a := TAU * k / 24
		var big := 1.0 + .06 * sin(k * 3.1 + i) + (.05 * sin(k * 7.0) if i == 1 else 0.0) + .05 * _new
		out.append(Vector2(x + cos(a) * 116 * big, 520 + sin(a) * 236 * big))
	out.append(out[0])
	for k in 4: draw_colored_polygon(PackedVector2Array(Array(out).slice(0, 24).map(func(v): return Vector2(x, 520) + (v - Vector2(x, 520)) * (1.24 - k * .07))), Color(BLUE, .05))
	draw_colored_polygon(out.slice(0, 24), Color(.6, .84, .95, .56 - .12 * _melt))
	draw_polyline(out, Color("#e4f6ff", .9), 5, true)
	for k in 6: draw_polyline(PackedVector2Array([Vector2(x - 80 + k * 26, 380 + (k * 53) % 120), Vector2(x - 66 + k * 28, 470 + (k * 31) % 90), Vector2(x - 84 + k * 30, 560 + (k * 47) % 80)]), Color(1, 1, 1, .4), 3, true)
	if i == 1: for side: float in [-1.0, 1.0]: _hand(Vector2(x + side * 46, 500), side, Color("#24506a", .75), 1.0)
	else: for k in 15: draw_line(Vector2(x - 74, 360 + k * 21), Vector2(x - 50 - (k % 3) * 5, 360 + k * 21), Color("#24506a", .7), 4, true)
	if _melt > 0: for k in 6: draw_circle(Vector2(x - 80 + k * 32, 720 + fmod(t * 240 + k * 53, 60)), 5, Color("#d8f2ff", _melt))
	if id == at: draw_polyline(PackedVector2Array(Array(out).map(func(v): return Vector2(x, 520) + (v - Vector2(x, 520)) * 1.06)), Color(1, .84, .42, .8), 6, true)


## An open hand, pressed on the ice.
func _hand(c: Vector2, side: float, col: Color, k: float) -> void:
	draw_circle(c, 27 * k, col, true, -1, true)
	for f in 4:
		var a := -PI / 2 + (f - 1.5) * .27
		draw_line(c + Vector2.from_angle(a) * 18 * k, c + Vector2.from_angle(a) * (64 - absf(f - 1.5) * 7) * k, col, 13 * k, true)
	draw_line(c + Vector2(-side * 14, 6) * k, c + Vector2(-side * 46, -22) * k, col, 14 * k, true)


func _his_hand() -> void:
	if _seen.is_empty(): return
	var c := Vector2(PILE[1] + 46, 500)
	draw_line(Vector2(1500, 1040), c + Vector2(26, 46), Color("#1c2a34"), 92, true)
	draw_line(Vector2(1500, 1040), c + Vector2(26, 46), Color("#4d6a80"), 78, true)
	_hand(c, 1.0, Color("#2a1a12"), 1.24)
	_hand(c, 1.0, Color("#c89a78"), 1.12)

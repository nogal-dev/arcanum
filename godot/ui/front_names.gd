extends FrontWitch
## La Calma's wall (v0.144): the names the storm took, autumn by autumn, and then smooth stone. A stand-in, by code.

const NAMES := ["ORLA", "BERN", "HALVAR", "TILL", "SIGRUN", "OTTO", "EDDA", "KARR", "MILA", "JORUN", "ASK", "BIRGIT", "TORVALD", "LISE", "ROLF", "INGA", "KNUT", "ELLIS", "GRETE", "AMUND", "SOLVEIG", "PETTER", "RUNA", "HAAKON", "DAGFINN", "MARET", "ULF", "ASTRID"]
## How many each autumn took.
const AUTUMNS := [2, 1, 3, 1, 5, 2, 1, 4, 2, 1, 1, 3, 2]
var _page := 0
var _t := 0.0


func build() -> void: what = "names"
func lit() -> bool: return false
func hints() -> Array: return [["interact", WitchWords.P_READ]] if _page == 0 else []
func press() -> bool:
	if _page > 0: return false
	_page = 1
	_t = 0.0
	Sound.play("page")
	return true
func update(dt: float) -> void:
	_t += dt
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#c3d0da"))
	# (reading on, your eyes go along to where it ends)
	var off := -760.0 * (smoothstep(0, 1.6, _t) if _page > 0 else 0.0)
	draw_rect(Rect2(90 + off, 96, 2600, 1010), Color("#2c2a28"))
	draw_rect(Rect2(100 + off, 106, 2580, 990), Color("#8f8b81"))
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 260:
		var p := Vector2(r.randf_range(110, 2660) + off, r.randf_range(116, 1086))
		draw_line(p, p + Vector2(r.randf_range(12, 60), r.randf_range(-5, 5)), Color(0, 0, 0, .05) if i % 2 else Color(1, 1, 1, .07), r.randf_range(2, 7), true)
	for x in [864.0, 1790.0]:
		draw_line(Vector2(x + off, 106), Vector2(x + 8 + off, 1096), Color("#4a4742"), 5, true)
		draw_line(Vector2(x + 5 + off, 106), Vector2(x + 13 + off, 1096), Color(1, 1, 1, .16), 3, true)
	var at := Vector2(190, 230)
	var n := 0
	for i in AUTUMNS.size():
		if at.y + AUTUMNS[i] * 62 > 1010: at = Vector2(at.x + 372, 230)
		# a leaf for each autumn
		draw_line(at + Vector2(off - 34, -30), at + Vector2(off - 34, AUTUMNS[i] * 62 - 50), Color(0, 0, 0, .34), 5, true)
		for k in AUTUMNS[i]:
			_cut(NAMES[n % NAMES.size()], at + Vector2(off, k * 62), 46, .62 + .3 * i / AUTUMNS.size())
			n += 1
		at.y += AUTUMNS[i] * 62 + 34
	if _t > .5: _strip(T(KiteWords.WALL if _page == 0 else KiteWords.WALL2))


## Letters cut into the stone: dark, with their lower edge catching the light.
func _cut(s: String, p: Vector2, size: int, k: float) -> void:
	draw_string(Look.TITLE if "TITLE" in Look else Look.BODY_BOLD, p + Vector2(2, 3), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 1, 1, .4 * k))
	draw_string(Look.TITLE if "TITLE" in Look else Look.BODY_BOLD, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(.16, .15, .14, k))

extends FrontWitch
## The inside of the door that was barred on Signe (v0.131): the Cartographer's, seen from the front, with the hammer's marks. You look at it as
## she had it, from low down, by the light you bring.

var _t := 0.0
var _page := 0


func build() -> void: what = "marks"
func lit() -> bool: return false
func hints() -> Array: return [["interact", WitchWords.P_READ]] if Signe.buried() and _page == 0 else []
func press() -> bool:
	if not Signe.buried() or _page > 0: return false
	_page = 1
	Sound.play("page")
	return true
func update(dt: float) -> void:
	_t += dt
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#0c0907"))
	var t: Texture2D = preload("res://assets/front/signe-door.webp")
	draw_texture(t, Vector2((SIZE.x - t.get_width()) / 2, -130 - 40 * smoothstep(0, 2.2, _t)))
	# (your light falls low, where the marks are)
	for i in 12: draw_rect(Rect2(0, i * 26, SIZE.x, 26), Color(.03, .02, .02, .72 * (1 - i / 12.0)))
	for s in 12:
		draw_rect(Rect2(s * 14, 0, 14, SIZE.y), Color(.03, .02, .02, .6 * (1 - s / 12.0)))
		draw_rect(Rect2(SIZE.x - (s + 1) * 14, 0, 14, SIZE.y), Color(.03, .02, .02, .6 * (1 - s / 12.0)))
	if _t > .5: _strip(T(SigneWords.NOBODY if _page > 0 else SigneWords.MARKS))

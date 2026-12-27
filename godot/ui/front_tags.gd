extends FrontWitch
## The board by the way into the mine (v0.151, "Three and one"): four hooks with a name burnt over each. What is written on it says what a tag on
## its hook means; the rest is to be seen, and from close there is something to say of each. Art by tools/front/close.py.

const WHO := ["signe", "dunstan", "ansel", "rook"]
const HOOK := Vector2(382, 600)       # the first hook, and from one to the next
const STEP := 380.0
const HOLE := Vector2(110, 40)        # in the tag's picture
const BURNT := Color("#1f1009")

var _said := ""
var _swing := [0.0, 0.0, 0.0, 0.0]


func build() -> void:
	super.build()
	what = "tags"
	for i in 4: spots[WHO[i]] = Rect2(hook(i) + Vector2(-120, -170), Vector2(240, 360))
	at = "signe"


func lit() -> bool: return true
func hook(i: int) -> Vector2: return HOOK + Vector2(STEP * i, 0)
func hung(id: String) -> bool: return id != "signe" or Signe.buried()
## Dunstan's looks at the wood, until he has told it himself.
func turned(id: String) -> bool: return id == "dunstan" and not (Signe.told() == "dunstan" and Signe.buried())
func hints() -> Array: return [["interact", WitchWords.U_LOOK]]
func says(id: String) -> String:
	if id == "signe" and hung(id): return SigneWords.TAGS.signe_back
	return SigneWords.TAGS.dunstan_out if id == "dunstan" and not turned(id) else SigneWords.TAGS[id]


func press() -> bool:
	_said = at
	if hung(at):
		_swing[WHO.find(at)] = 1.0
		Sound.play("latch", Vector2.INF, -8, 1.9)
	return true


func update(dt: float) -> void:
	for i in 4: _swing[i] = maxf(0, _swing[i] - dt * .55)
	super.update(dt)
	if _said != at: _said = ""


func _draw() -> void:
	draw_texture(tex("tags-board"), Vector2.ZERO)
	_burn(T(SigneWords.RULE), Vector2(960, 298), 46)
	for i in 4:
		var id: String = WHO[i]
		var p := hook(i)
		_burn(id.to_upper(), p + Vector2(0, -88), 46)
		draw_texture(tex("tags-plate"), p - Vector2(45, 72))
		if not hung(id):
			# where hers used to hang, the wood hasn't darkened
			draw_circle(p + Vector2(8, 84), 100, Color(.96, .80, .56, .17), true, -1, true)
			draw_arc(p + Vector2(8, 84), 101, 0, TAU, 60, Color(.10, .05, .03, .42), 4, true)
		if at == id: for k in 4: draw_arc(p + Vector2(8, 84), 114 + k * 4, 0, TAU, 60, Color(1, .84, .42, .5 - k * .11), 4, true)
		if hung(id):
			var ang: float = (.16 if id == "rook" else 0.0) + .13 * _swing[i] * _swing[i] * sin(t * 9)
			draw_set_transform(p + Vector2(8, 14), ang)
			draw_circle(Vector2(9, 82), 104, Color(0, 0, 0, .34), true, -1, true)
			draw_texture(tex("tags-back" if turned(id) else "tags-face"), -HOLE, Color(1.14, 1.12, 1.06) if id == "signe" else Color.WHITE)
			if not turned(id):
				var n := str(i + 1)
				var w := Look.TITLE.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x
				draw_string(Look.TITLE, Vector2(-w / 2 + 1.5, 118), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 92, Color(1, .86, .55, .55))
				draw_string(Look.TITLE, Vector2(-w / 2, 116), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 92, Color("#3d2711"))
			draw_set_transform(Vector2.ZERO)
		draw_texture(tex("tags-hook"), p - Vector2(45, 72))
	draw_set_transform(Vector2(0, 105))
	if _said != "": _strip(T(says(_said)))
	draw_set_transform(Vector2.ZERO)


## Letters burnt in with an iron: brown round the edge, black in the middle.
func _burn(s: String, c: Vector2, size_: int) -> void:
	var w := Look.TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x
	var p := c - Vector2(w / 2, 0)
	draw_string_outline(Look.TITLE, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 11, Color(.20, .09, .03, .28))
	draw_string_outline(Look.TITLE, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 4, Color(BURNT, .55))
	draw_string(Look.TITLE, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, BURNT)

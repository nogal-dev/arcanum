class_name FrontWitch
extends FrontScene
## The three things "The one who freezes it" has to be looked at from close (v0.126): the plan on her table, the shelf with what she took out of
## the water, and the piles under the causeway. In each, a few places to look at, one after another. Stand-ins, drawn by code.

const HOP := .24
const INK := Color("#4a3626")
const BLUE := Color("#8fcdf0")

var what := ""
var at := ""
var spots := {}      # id: Rect2
var read := {}
var _hop := 0.0
var _mouse := Vector2.INF
var _wood: Array = []


func lit() -> bool: return what == "piles"
func build() -> void: resized.connect(queue_redraw)


func with_wystan() -> bool: return Witch._d().wystan == "rowing"


func update(dt: float) -> void:
	_point(dt)
	queue_redraw()


func _point(dt: float) -> void:
	var m := view.pointer()
	if _mouse == Vector2.INF: _mouse = m
	if m.distance_to(_mouse) > 3:
		_mouse = m
		for id in spots: if spots[id].grow(8).has_point(m): at = id
	var v := Controls.move_vector()
	if v.length() < .5: v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	_hop -= dt
	if v.length() < .5: _hop = 0.0
	elif _hop <= 0:
		_hop = HOP
		at = _next(Vector2(signf(v.x), 0) if absf(v.x) >= absf(v.y) else Vector2(0, signf(v.y)))


func _next(way: Vector2) -> String:
	var best := at
	var least := INF
	var c: Vector2 = spots[at].get_center() if at != "" else SIZE / 2
	for id in spots:
		var d: Vector2 = spots[id].get_center() - c
		if at != "" and (id == at or d.dot(way) < 20): continue
		var far := d.length() if at == "" else d.dot(way) + 1.6 * absf(d.dot(way.orthogonal()))
		if far < least:
			least = far
			best = id
	return best


## What there is to say of the place you have read, on a strip of paper along the bottom: it stays until you go on to another.
func _strip(s: String, on: CanvasItem = self) -> void:
	if s == "": return
	var f := Look.BODY
	var lines := []
	var line := ""
	for word in s.split(" "):
		if f.get_string_size(line + " " + word, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x > 1240 and line != "":
			lines.append(line)
			line = word
		else: line = word if line == "" else line + " " + word
	lines.append(line)
	var h := 44.0 * lines.size() + 44
	var r := Rect2(SIZE.x / 2 - 680, 900 - h / 2, 1360, h)
	on.draw_rect(Rect2(r.position + Vector2(8, 12), r.size), Color(0, 0, 0, .35))
	on.draw_rect(r, Color("#e9dfc6"))
	on.draw_rect(r.grow(-9), Color("#b79f74"), false, 2)
	for i in lines.size(): on.draw_string(f, Vector2(r.position.x, r.position.y + 57 + 44 * i), lines[i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 34, Color("#33261a"))


## Boards, side by side, each a little different.
func _boards_(r: Rect2, c: Color, across: float, seed_ := 0) -> void:
	var y := r.position.y
	var i := seed_
	while y < r.end.y:
		var h := minf(across, r.end.y - y)
		draw_rect(Rect2(r.position.x, y, r.size.x, h), c.lightened(.05 * sin(i * 2.3)).darkened(.03 * (i % 3)))
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), c.darkened(.45), 4)
		for k in 3: draw_line(Vector2(r.position.x + fmod(i * 311.0 + k * 577, r.size.x * .8), y + h * (.25 + .25 * k)), Vector2(r.position.x + fmod(i * 311.0 + k * 577, r.size.x * .8) + 200, y + h * (.27 + .25 * k)), c.darkened(.14), 2)
		y += across
		i += 1


func _ringed(r: Rect2, on: bool) -> void:
	if on: for k in 4: draw_rect(r.grow(6 + k * 4), Color(1, .84, .42, .5 - k * .11), false, 4)

extends FrontWitch
## The iron post by the valley door, from its bank (v0.151, "The smoke"): five rings, and a lake of lava that goes up and down. Only what it
## never reaches is dry; what has just been under still glows. Nobody counts them for you: Aldous asks. Art by tools/front/close.py.

const EYE := 150.0                    # how high on the screen your eyes are
const AT := Vector2(830, 110)         # the post's picture, and its size
const TALL := 1040.0
const RING := 230.0                   # its first ring, and from one to the next
const STEP := 170.0
const BREATH := 13.0                  # seconds from one swell to the next; how far down it goes, one time and the next
const FALLS := [290.0, 200.0]
const ROW := 20.0
const COOLS := .09                    # what a wet ring loses in a second, and what it never loses while it goes on being wet
const EMBER := .42

var heat := PackedFloat32Array()
var _lava: ColorRect
var _mat: ShaderMaterial


func build() -> void:
	super.build()
	what = "gauge"
	var back := TextureRect.new()
	back.texture = tex("gauge-back")
	back.size = back.texture.get_size()
	back.show_behind_parent = true
	if Porter.cold(): back.modulate = Color(.62, .66, .78)
	add_child(back)
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://ui/front_gauge.gdshader")
	_lava = ColorRect.new()
	_lava.material = _mat
	_lava.position = Vector2(0, EYE)
	_lava.size = Vector2(SIZE.x, SIZE.y - EYE)
	_lava.show_behind_parent = true
	add_child(_lava)
	_mat.set_shader_parameter("cold", 1.0 if Porter.cold() else 0.0)
	for i in int(TALL / ROW):
		var y := AT.y + (i + .5) * ROW
		heat.append(0.0 if y < top() else .22 if Porter.cold() else .7 if y < level() else 1.0)


func lit() -> bool: return true
## The highest it gets: halfway between the last dry ring and the next.
func top() -> float: return RING + STEP * (Smoke.dry() - .5)
## Where it is now on the post. You find it low, with more rings out than are dry.
func level() -> float:
	if Porter.cold(): return RING + STEP * 4.5
	var s := t / BREATH + .5
	return top() + FALLS[int(s) % FALLS.size()] * (.5 - .5 * cos(s * TAU))
func out_now() -> int: return clampi(floori((level() - 30 - RING) / STEP) + 1, 0, SmokeData.RINGS)


func update(dt: float) -> void:
	var y := level()
	_mat.set_shader_parameter("deep", y - EYE)
	if not Porter.cold():
		for i in heat.size():
			if AT.y + (i + .5) * ROW > y: heat[i] = 1.0
			elif heat[i] > 0: heat[i] = maxf(EMBER, heat[i] - COOLS * dt)
	queue_redraw()


func _draw() -> void:
	var cold := Porter.cold()
	var y := level()
	var foot := Vector2(AT.x + 130, y)
	if not cold: for k in 5: _oval(foot, Vector2(250 - 38 * k, 46 - 6 * k), Color(1, .62, .2, .11))
	var a := tex("gauge-cold")
	var b := tex("gauge-hot")
	for i in heat.size():
		var up := AT.y + i * ROW
		if up > y + 10: break
		var h := minf(ROW, y + 10 - up)
		var to := Rect2(AT.x, up, a.get_width(), h)
		var from := Rect2(0, i * ROW, a.get_width(), h)
		draw_texture_rect_region(a, to, from)
		if heat[i] > 0: draw_texture_rect_region(b, to, from, Color(.30, .27, .28, .8) if cold else Color(1, .55 + .45 * heat[i], .5 + .5 * heat[i], minf(1, heat[i] * 1.25)))
	# where it goes in
	_oval(foot + Vector2(0, 9), Vector2(50, 13), Color("#17121a") if cold else Color("#ffb34e"))
	if not cold:
		_oval(foot + Vector2(0, 13), Vector2(62, 13), Color("#e8651d"))
		for k in 3: _oval(foot + Vector2(0, 12), Vector2(80 + 30 * k, 18 + 6 * k), Color(1, .5, .14, .16))
	draw_texture(tex("gauge-near"), Vector2(0, 900), Color(.8, .8, .86) if cold else Color(1, .93, .88))
	if not cold: draw_texture(tex("gauge-edge"), Vector2(0, 900), Color(1, 1, 1, .7 + .2 * sin(t * .9)))
	draw_set_transform(Vector2(0, 110))
	if t > .6: _strip(T(SmokeWords.GAUGE_COLD if cold else SmokeWords.GAUGE))
	draw_set_transform(Vector2.ZERO)


func _oval(c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40: pts.append(c + Vector2.from_angle(i * TAU / 40) * r)
	draw_colored_polygon(pts, col)

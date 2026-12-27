extends FrontWitch
## The wall of ice at Rimewater, from the front (v0.155, "A drop"): two screens wide, with five people in it at five depths. You rub off the
## snow at once and the cloudiness little by little; fire, steam and water clear a wide patch. The beat goes on here, and clouds it a little.
## With Ilse's drawing you find what has moved; and the carter's watch, looked at while it beats, goes on one second. Art by tools/front/wall.py.

const COLS := 240                    # the cover's picture: one cell every 16 units
const ROWS := 75
const CELL := 16.0
const HAND := 124.0                  # how wide your hand rubs
const WIPE := .22                    # how much cloud goes with each step of it
const WARM := 350.0                  # and what warm water clears
const HASTE := 6.0                   # with your eyes on the watch, time goes by faster, until just before the beat
const SPEED := 950.0                 # the hand, with a stick; and the view, at its edges
const EDGE := 330.0
const PEOPLE := {"osmund": [110, 190, .86], "solveig": [760, 150, 1.0], "yrsa": [1700, 250, .78], "carter": [2380, 170, .92], "marte": [3180, 200, .86]}
const FACE := Vector2(320, 285)      # their faces in their pictures, and what has to be clear round them
const SEEN := .34
const PAPER := Vector2(640, 1000)
const SNAP := 46.0
const ARM := Vector2(518, 350)       # her hand, between how it was and how it is
const ARM_R := 118.0
const WATCH := Vector2(408, 566)

var mode := ""                       # "" / "paper" / "laid" / "watch"
var hand := SIZE / 2                 # on the screen
var cam := 0.0
var paper := Vector2.ZERO            # its corner, on the wall
var words := ""
var _land: Control
var _cover: ColorRect
var _mat: ShaderMaterial
var _tex: ImageTexture
var _img: Image
var _was := Vector2.INF
var _dirty := false
var _look := 0.0
var _beaten := 9.0
var _sound := 0.0
var _seen := ""                      # who is in the middle of being looked at


func lit() -> bool: return true


func build() -> void:
	super.build()
	what = "wall"
	_land = Control.new()
	_land.show_behind_parent = true
	_land.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_land)
	_put("wall-ice", Vector2.ZERO, Vector2(DropData.WIDE, SIZE.y))
	for id in ["yrsa", "osmund", "marte", "carter", "solveig"]:
		var q: Array = PEOPLE[id]
		if Thaw.gone(id):      # (the hollow they have left)
			_put("wall-" + id, Vector2(q[0], q[1]), PAPER * q[2]).self_modulate = Color(.05, .13, .18, .9)
			if id == "solveig": _put("wall-hand", Vector2(q[0], q[1]), PAPER * q[2]).self_modulate = Color(.05, .13, .18, .9)
			continue
		_put("wall-" + id, Vector2(q[0], q[1]), PAPER * q[2])
		if id == "solveig": _put("wall-hand", Vector2(q[0], q[1]), PAPER * q[2])
	_put("wall-veins", Vector2.ZERO, Vector2(DropData.WIDE, SIZE.y))
	if not Drop.w.has("mask"): Drop.w.mask = _fresh()
	_img = Drop.w.mask
	_tex = ImageTexture.create_from_image(_img)
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://ui/front_wall.gdshader")
	_mat.set_shader_parameter("mask", _tex)
	_mat.set_shader_parameter("snow", tex("wall-snow"))
	_mat.set_shader_parameter("frost", tex("wall-frost"))
	_cover = ColorRect.new()
	_cover.material = _mat
	_cover.size = Vector2(DropData.WIDE, SIZE.y)
	_cover.mouse_filter = MOUSE_FILTER_IGNORE
	_land.add_child(_cover)
	# (it opens on the stretch you are standing before)
	var f: Array = DropData.FACE
	cam = clampf((f[1] - Run.P.position.y / DropData.T) / (f[1] - f[2]) * DropData.WIDE - SIZE.x / 2, 0, DropData.WIDE - SIZE.x)
	_land.position.x = -cam
	words = DropWords.LOOK if Drop._d().found.is_empty() else ""


func _put(part: String, at_: Vector2, z: Vector2) -> TextureRect:
	var q := TextureRect.new()
	q.texture = tex(part)
	q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	q.position = at_
	q.size = z
	q.mouse_filter = MOUSE_FILTER_IGNORE
	_land.add_child(q)
	return q


## How it is when nobody has touched it: three are swept every day; the carter, never, and hardly anybody dares with Yrsa.
static func _fresh() -> Image:
	var img := Image.create(COLS, ROWS, false, Image.FORMAT_RG8)
	var n := FastNoiseLite.new()
	n.seed = 155
	n.frequency = .035
	for y in ROWS: for x in COLS:
		var p := Vector2(x + .5, y + .5) * CELL
		var snow := .62 + .55 * n.get_noise_2d(x, y) + .25 * (p.y / SIZE.y)
		var cloud := .82 + .3 * n.get_noise_2d(x + 500, y)
		for id in ["solveig", "osmund", "marte"]:
			var q: Array = PEOPLE[id]
			var far: float = ((p - Vector2(q[0], q[1]) - PAPER * q[2] / 2) / (PAPER * q[2] * .5)).length()
			var k := 1.0 - smoothstep(.55, 1.15, far + .2 * n.get_noise_2d(x * 2, y * 2))
			snow -= .8 * k
			cloud -= (.10 if id == "solveig" else .02) * k
		var c: Array = PEOPLE.carter
		snow += .5 * (1.0 - smoothstep(.6, 1.2, ((p - Vector2(c[0], c[1]) - PAPER * c[2] / 2) / (PAPER * c[2] * .5)).length()))
		img.set_pixel(x, y, Color(clampf(snow, 0, 1), clampf(cloud, .6, 1), 0))
	return img


func on_wall() -> Vector2: return hand + Vector2(cam, 0)
func on_him(id: String, p: Vector2) -> Vector2: return Vector2(PEOPLE[id][0], PEOPLE[id][1]) + p * float(PEOPLE[id][2])
func found(id: String) -> bool: return Drop._d().found.has(id)
func _over_watch() -> bool: return mode == "" and found("carter") and not Thaw.gone("carter") and on_wall().distance_to(on_him("carter", WATCH)) < 74


# ---------------------------------------------------------------- rubbing

func _wipe(p: Vector2, r: float, k: float, snow := 1.0) -> void:
	var a := ((p - Vector2(r, r)) / CELL).floor()
	var b := ((p + Vector2(r, r)) / CELL).ceil()
	for y in range(maxi(0, int(a.y)), mini(ROWS, int(b.y))): for x in range(maxi(0, int(a.x)), mini(COLS, int(b.x))):
		var far := (Vector2(x + .5, y + .5) * CELL).distance_to(p) / r
		if far >= 1: continue
		var c := _img.get_pixel(x, y)
		var soft := 1.0 - smoothstep(.45, 1.0, far)
		var left := maxf(0, c.r - snow * soft)
		_img.set_pixel(x, y, Color(left, maxf(0, c.g - k * soft * (1.0 if left < .35 else .25)), 0))
	_dirty = true


func _rub() -> void:
	var p := on_wall()
	if _was == Vector2.INF: _was = p
	var d := _was.distance_to(p)
	if d < 14: return
	var n := ceili(d / 30.0)
	for i in n: _wipe(_was.lerp(p, (i + 1.0) / n), HAND, WIPE * minf(1, d / n / 30.0), .5)
	_was = p
	if _sound <= 0:
		_sound = .16
		Sound.play("hit_sand", null, -14, 1.5)


## How much covers somebody's face (0 to 1).
func covered(id: String) -> float:
	var c := on_him(id, FACE) / CELL
	var r := 100.0 * float(PEOPLE[id][2]) / CELL
	var sum := 0.0
	var n := 0
	for y in range(int(c.y - r), int(c.y + r) + 1): for x in range(int(c.x - r), int(c.x + r) + 1):
		if Vector2(x + .5, y + .5).distance_to(c) > r: continue
		var q := _img.get_pixel(x, y)
		sum += maxf(q.r, q.g)
		n += 1
	return sum / n


func _beat() -> void:
	_beaten = 0.0
	Sound.play("heart", null, 0, .7)
	for y in ROWS: for x in COLS:
		var c := _img.get_pixel(x, y)
		if c.g < .5: _img.set_pixel(x, y, Color(c.r, minf(.5, c.g + (.16 if mode in ["", "watch"] else .03)), 0))
	_dirty = true
	if mode != "watch": return
	var d := Drop._d()
	d.ticks += 1
	Sound.play("latch", null, 0, 1.6)
	words = DropWords.TICKED if not d.watch else DropWords.TICKED_ON
	if not d.watch: Drop.prove("watch")


# ---------------------------------------------------------------- each frame

func update(dt: float) -> void:
	_sound -= dt
	_beaten += dt
	_look = move_toward(_look, 1.0 if mode == "watch" else 0.0, dt / .3)
	# your hand, and the view that goes after it
	var m := view.pointer()
	if _mouse == Vector2.INF: _mouse = m
	if m.distance_to(_mouse) > 2:
		_mouse = m
		hand = m
	if not view.raised and view.cast < 0 and mode != "watch":
		var v := Controls.move_vector()
		if v.length() < .2: v = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
		hand += v * SPEED * (.45 if mode == "paper" else 1.0) * dt
		hand = hand.clamp(Vector2(110, 130), Vector2(SIZE.x - 110, SIZE.y - 130))
		if mode != "laid":
			var push := smoothstep(SIZE.x - EDGE, SIZE.x - 120, hand.x) - (1.0 - smoothstep(120, EDGE, hand.x))
			cam = clampf(cam + push * SPEED * dt, 0, DropData.WIDE - SIZE.x)
	_land.position.x = -cam
	if mode == "" and not view.raised and view.cast < 0 and (Input.is_action_pressed("interact") or Input.is_action_pressed("cast_1") or Input.is_action_pressed("ui_accept")): _rub()
	else: _was = Vector2.INF
	if mode == "" and not view.raised and _has_paper() and Input.is_action_just_pressed("belt"):
		mode = "paper"
		words = ""
		Sound.play("page")
	elif mode == "" and not view.raised and _begins() != "" and Input.is_action_just_pressed("belt"):
		if ThawData.WHO.has(_begins()):
			Thaw.w.pick = _begins()
			view.close()
			Run.front_now = "thaw"
			return
		words = ThawWords.NOT_YET
	if mode == "paper": paper = on_wall() - PAPER / 2
	# the world waits, but not this
	var calm: bool = Pulse.w.t < PulseData.EVERY - PulseData.WARN
	Pulse.w.t += dt * (HASTE if mode == "watch" and _look >= 1 and calm else 1.0)
	if Pulse.w.t >= PulseData.EVERY:
		Pulse.w.t -= PulseData.EVERY
		_beat()
	var warn: float = clampf((Pulse.w.t - PulseData.EVERY + PulseData.WARN) / PulseData.WARN, 0, 1)
	_mat.set_shader_parameter("glow", maxf(warn * .6, 1.0 - _beaten / 1.4))
	if _dirty:
		_dirty = false
		_tex.update(_img)
		if mode == "": _discover()
	queue_redraw()


func _discover() -> void:
	for id in PEOPLE:
		if found(id) or Thaw.gone(id) or absf(on_him(id, FACE).x - cam - SIZE.x / 2) > SIZE.x / 2 or covered(id) > SEEN: continue
		Drop.found(id)
		words = DropWords.PEOPLE[id]
		_seen = id
		Sound.play("learn", null, -8)


func _has_paper() -> bool: return Drop._d().paper == "have" and found("solveig")


func hints() -> Array:
	match mode:
		"paper": return [["interact", DropWords.H_LAY]]
		"laid": return [["interact", DropWords.H_POINT]] if Drop._d().paper == "have" else []
		"watch": return []
	var out := [["interact", DropWords.H_WATCH if _over_watch() else DropWords.H_RUB]]
	if _has_paper(): out.append(["belt", DropWords.H_PAPER])
	elif _begins() != "": out.append(["belt", ThawWords.H_BEGIN])
	return out


## Whoever is under your hand, once one of them has to be the first.
func _begins() -> String:
	if Thaw.state() != "met": return ""
	for id in PEOPLE: if found(id) and absf(on_wall().x - on_him(id, PAPER / 2).x) < 300: return id
	return ""


func press() -> bool:
	match mode:
		"paper":
			if paper.distance_to(on_him("solveig", Vector2.ZERO)) > SNAP:
				words = DropWords.NOT_HERE
				return true
			paper = on_him("solveig", Vector2.ZERO)
			cam = clampf(paper.x + PAPER.x / 2 - SIZE.x / 2, 0, DropData.WIDE - SIZE.x)
			mode = "laid"
			words = DropWords.LAID
			Sound.play("latch")
		"laid":
			if Drop._d().paper != "have": return false
			var p := on_wall() - paper
			if not Rect2(Vector2.ZERO, PAPER).has_point(p): return false
			if p.distance_to(ARM) < ARM_R:
				words = DropWords.MOVED
				Drop.prove("hand")
			else: words = DropWords.FITS
		"":
			if not _over_watch(): return false
			mode = "watch"
			words = DropWords.WATCHING if not Drop._d().watch else ""
			Sound.play("latch", null, -6, 1.4)
	return true


func back() -> bool:
	if mode == "": return false
	mode = ""
	words = ""
	return true


func conjures() -> bool: return mode == ""
func target() -> Vector2: return hand
func conjure(el: String) -> String:
	if not el in ["fire", "steam", "water"]: return DropWords.NOTHING
	_wipe(on_wall(), WARM, 1.6, 1.6)
	Sound.play("hit_water")
	return DropWords.CLEARED


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if mode in ["paper", "laid"]:
		var r := Rect2(paper - Vector2(cam, 0), PAPER)
		draw_rect(Rect2(r.position + Vector2(10, 14), r.size), Color(0, 0, 0, .18))
		draw_texture_rect(tex("wall-paper"), r, false, Color(1, 1, 1, .60 if mode == "paper" else .5))
		if mode == "laid" and Drop._d().paper == "known": for k in 3: draw_arc(r.position + ARM, ARM_R + 8 + k * 5, 0, TAU, 60, Color(1, .84, .42, .6 - k * .17), 5, true)
	if _look > 0: _watch(smoothstep(0, 1, _look))
	elif not view.raised and view.cast < 0: _palm(hand, mode == "" and _was != Vector2.INF)
	if t > .5 and words != "" and not view.raised: _strip(T(words))


## Your hand: a glove as they wear here, flat on the ice; a finger out when there is something to point at.
func _palm(p: Vector2, down: bool) -> void:
	var c := Color("#8a5f3e")
	var ink := Color("#1d1218")
	var points := mode == "laid" or _over_watch()
	var tips := [[Vector2(-34, -28), 15.0], [Vector2(-14, -52 if not points else -72), 16.0], [Vector2(9, -50 if not points else -22), 16.0], [Vector2(31, -38 if not points else -16), 15.0], [Vector2(-50, 6), 15.0]]
	var o := Vector2.ZERO if down else Vector2(5, 7)
	for q in tips: draw_line(p + o, p + q[0] + o, Color(0, 0, 0, .22), q[1] * 2 + 9, true)
	draw_circle(p + o, 41, Color(0, 0, 0, .22), true, -1, true)
	for q in tips:
		draw_line(p, p + q[0], ink, q[1] * 2 + 9, true)
		draw_circle(p + q[0], q[1] + 4.5, ink, true, -1, true)
	draw_line(p, p + Vector2(8, 74), ink, 70)
	draw_circle(p, 40, ink, true, -1, true)
	for q in tips:
		draw_line(p, p + q[0], c, q[1] * 2, true)
		draw_circle(p + q[0], q[1], c, true, -1, true)
	draw_circle(p, 35, c, true, -1, true)
	draw_line(p, p + Vector2(7, 62), c, 60)
	draw_line(p + Vector2(-26, 66), p + Vector2(41, 58), ink, 26)
	draw_line(p + Vector2(-23, 66), p + Vector2(38, 58), Color("#e9e1d0"), 17)
	draw_arc(p + Vector2(0, 2), 22, -2.6, -.5, 18, c.darkened(.25), 4, true)


## The carter's watch, as near as your nose lets you.
func _watch(k: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(.03, .12, .17, .72 * k))
	var c := Vector2(SIZE.x / 2, 470)
	draw_set_transform(c, 0, Vector2.ONE * lerpf(.3, 1, k))
	var ink := Color("#1d1218")
	draw_circle(Vector2(0, -392), 44, ink, true, -1, true)
	draw_circle(Vector2(0, -392), 28, Color("#a98a45"), true, -1, true)
	draw_circle(Vector2.ZERO, 366, ink, true, -1, true)
	draw_circle(Vector2.ZERO, 350, Color("#b7974c"), true, -1, true)
	draw_circle(Vector2(-8, -10), 330, Color("#d3b564"), true, -1, true)
	draw_circle(Vector2.ZERO, 306, ink, true, -1, true)
	draw_circle(Vector2.ZERO, 296, Color("#dfe6df"), true, -1, true)
	for i in 60:
		var u := Vector2.from_angle(i * TAU / 60)
		draw_line(u * (246 if i % 5 == 0 else 268), u * 284, ink, 11 if i % 5 == 0 else 4, true)
	var sec: float = 23 + Drop._d().ticks
	# (it jumps, and trembles a moment)
	var shake := .05 * exp(-_beaten * 7) * sin(_beaten * 46) if Drop._d().ticks > 0 else 0.0
	for h in [[4.0 / 12 + 9.0 / 720, 158, 20], [9.0 / 60, 232, 14]]:
		var u := Vector2.from_angle(h[0] * TAU - PI / 2)
		draw_line(-u * 30, u * h[1], ink, h[2], true)
	var s := Vector2.from_angle(sec * TAU / 60 - PI / 2 + shake)
	draw_line(-s * 54, s * 262, Color("#a8342c"), 7, true)
	draw_circle(Vector2.ZERO, 22, ink, true, -1, true)
	draw_circle(Vector2.ZERO, 9, Color("#d3b564"), true, -1, true)
	# the ice that lies between
	draw_circle(Vector2.ZERO, 366, Color(.35, .68, .78, .20), true, -1, true)
	var g := maxf(clampf((Pulse.w.t - PulseData.EVERY + PulseData.WARN) / PulseData.WARN, 0, 1) * .6, 1.0 - _beaten / 1.4)
	if g > 0: draw_circle(Vector2.ZERO, 366, Color(.75, .95, 1, .32 * g), true, -1, true)
	draw_polyline(PackedVector2Array([Vector2(-340, 90), Vector2(-210, 40), Vector2(-130, 96), Vector2(30, 20), Vector2(120, -90), Vector2(330, -120)]), Color(.9, 1, 1, .5), 5, true)
	draw_set_transform(Vector2.ZERO)

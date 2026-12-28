class_name FrontView
extends Control
## Seen from the front (v0.104, docs/vista-de-frente.md; the owner's idea). The game is seen from above, and some things
## only make sense from the front: a mirror, the spines of some books. Up close, the button takes you to a scene of theirs
## that fills the screen; B leaves. What is common is here: the scene fitted to the screen, its light, the buttons along
## the bottom, and conjuring: your book comes up from below, in your hands, with your elements in an arc over it.
## The world waits meanwhile; what goes on in a scene goes on by itself.

const SCENES := {"mirror": "res://ui/front_mirror.gd", "books": "res://ui/front_shelf.gd", "ledger": "res://ui/front_ledger.gd",
	"plan": "res://ui/front_plan.gd", "shelf": "res://ui/front_keeps.gd", "piles": "res://ui/front_piles.gd", "lamp": "res://ui/front_lamp.gd", "marks": "res://ui/front_marks.gd", "names": "res://ui/front_names.gd", "painted": "res://ui/front_painted.gd", "lookout": "res://ui/front_lookout.gd",
	"gauge": "res://ui/front_gauge.gd", "tags": "res://ui/front_tags.gd", "wall": "res://ui/front_wall.gd", "thaw": "res://ui/front_thaw.gd", "cut": "res://ui/front_cut.gd", "bark": "res://ui/front_bark.gd", "pick": "res://ui/front_pick.gd", "board": "res://ui/front_board.gd"}
const SAFE := Vector2(1720, 960)
const COME := .3        # seconds for the scene to come up
const RISE := .35       # and for the book
const FORM := .45       # the element gathers on the page
const FLY := .55        # and crosses to what you look at
const ARC := Vector2(560, 250)
## Stand-in hands: white, tinted with the mage's own skin and robe. The final ones come drawn for each.
const SKIN := {"human": "#e8b88a", "elf": "#efc9a0", "dwarf": "#e0a67c", "halfling": "#e6b288", "orc": "#8fae5a"}
const ROBE := {"purple": "#8a68c4", "blue": "#5b8ed0", "red": "#c45757", "green": "#5a9c6a", "teal": "#4fabab", "black": "#544c62", "white": "#e6e0d2", "gold": "#cfa552"}

var scene: FrontScene
## Your book is up; the element you point at; and the conjuring going on (its seconds, -1 with none).
var raised := false
var pick := ""
var cast := -1.0

var _el := ""
var _burst := 0.0    # what is left of its burst, where it landed
var _stage: Control
var _shade: TextureRect
var _over: Control
var _soft: GradientTexture2D  # a soft round light, tinted as needed
var _come := 0.0
var _lift := 0.0
var _quieted := false
var _say := ""
var _say_c := Color.WHITE
var _say_t := 0.0
var _mouse := Vector2.ZERO       # where the mouse is, on the screen
var _mouse_from := Vector2.ZERO
var _scale := 1.0


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var dark := ColorRect.new()
	dark.color = Color("#07060c")
	dark.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dark.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(dark)
	_stage = Control.new()
	_stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stage)
	_soft = GradientTexture2D.new()
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_soft.width = 128
	_soft.height = 128
	var sg := Gradient.new()
	sg.offsets = PackedFloat32Array([0, .35, 1])
	sg.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .5), Color(1, 1, 1, 0)])
	_soft.gradient = sg
	# your light, short of the corners
	_shade = TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(.5, .46)
	g.fill_to = Vector2(1.08, 1.02)
	g.width = 256
	g.height = 160
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0, .42, 1])
	gr.colors = PackedColorArray([Color(1, .78, .5, .04), Color(.05, .03, .06, .06), Color(.03, .02, .06, .8)])
	g.gradient = gr
	_shade.texture = g
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_shade)
	_over = Control.new()
	_over.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_over.mouse_filter = MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_over)
	add_child(_over)
	hide()


func open(what: String) -> void:
	scene = load(SCENES[what]).new()
	scene.view = self
	scene.size = FrontScene.SIZE
	scene.mouse_filter = MOUSE_FILTER_IGNORE
	_stage.add_child(scene)
	scene.build()
	_shade.visible = not scene.lit()
	Run.mode = "menu"
	_quieted = not Run.quiet
	Run.quiet = true
	_come = 0.0
	_lift = 0.0
	_burst = 0.0
	raised = false
	pick = ""
	cast = -1.0
	_say_t = 0.0
	_mouse = get_viewport().get_mouse_position()
	_mouse_from = _mouse
	Sound.play("page")
	show()
	_fit()


func close() -> void:
	if scene == null: return
	scene.queue_free()
	scene = null
	FrontScene.let_go()
	hide()
	if _quieted: Run.quiet = false
	_quieted = false
	Run.mode = "play"
	Conjure.eat()  # (the button that left casts nothing)


## Something to say here, for a moment (the world's notices are hidden).
func say(s: String, c: Color) -> void:
	_say = FrontScene.T(s)
	_say_c = c
	_say_t = 2.6


## Where the pointer is, on the scene's canvas.
func pointer() -> Vector2: return (_mouse - _stage.position) / _scale


func on_screen(p: Vector2) -> Vector2: return _stage.position + p * _scale


## The scene covers the screen, as long as what matters in it stays whole.
func _fit() -> void:
	var z := FrontScene.SIZE
	_scale = minf(maxf(size.x / z.x, size.y / z.y), minf(size.x / SAFE.x, size.y / SAFE.y))
	_scale *= 1.0 + .05 * pow(1.0 - _come, 3)
	_stage.scale = Vector2.ONE * _scale
	_stage.position = (size - z * _scale) / 2


func _process(dt: float) -> void:
	if not visible or scene == null: return
	_come = minf(1, _come + dt / COME)
	modulate.a = smoothstep(0, 1, _come)
	_fit()
	scene.t += dt
	_say_t = maxf(0, _say_t - dt)
	_burst = maxf(0, _burst - dt)
	_lift = move_toward(_lift, 1.0 if raised else 0.0, dt / RISE)
	if raised and cast < 0: _point()
	if cast >= 0:
		cast += dt
		if cast > FORM: raised = false
		if cast >= FORM + FLY:
			cast = -1.0
			_burst = .5
			var words := scene.conjure(_el)
			if words != "": say(words, Color(MagicData.ELEMENTS[_el].c).lightened(.3))
	scene.update(dt)  # (it may close the view)
	_over.queue_redraw()


# ---------------------------------------------------------------- conjuring

static func elements() -> Array: return Conjure.wheel()


## The middle of the top of the book, on the screen, and how big a scene's unit is there.
func _book_top() -> Vector2: return Vector2(size.x / 2, size.y - 208 * _unit() * smoothstep(0, 1, _lift) + 60 * _unit() * (1 - smoothstep(0, 1, _lift)))
func _unit() -> float: return minf(size.x / SAFE.x, size.y / 1080.0)


## Where each element stands over the book, on the screen.
func spots() -> Array:
	var n := elements().size()
	var step := (PI - .4) / 9.0
	return range(n).map(func(i):
		var a: float = -PI / 2 + (i - (n - 1) / 2.0) * step
		return _book_top() + (Vector2(0, 60) + Vector2.from_angle(a) * ARC) * _unit())


func _point() -> void:
	var at := spots()
	var els := elements()
	if Controls.device == Controls.Device.PAD:
		var s := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
		if s.length() < .5: s = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if s.length() < .5: return
		var from := _book_top() + Vector2(0, 60) * _unit()
		var best := 9.0
		for i in at.size():
			var a: float = absf(angle_difference(s.angle(), ((at[i] - from) / ARC).angle()))
			if a < best:
				best = a
				pick = els[i]
		return
	var m := _mouse
	if m.distance_to(_mouse_from) < 6: return
	_mouse_from = m
	pick = ""
	for i in at.size(): if m.distance_to(at[i]) < 62 * _unit(): pick = els[i]


func _raise() -> void:
	if elements().is_empty() or cast >= 0: return
	raised = true
	pick = ""
	_mouse_from = _mouse
	Sound.play("book_open")


func _lower() -> void:
	raised = false
	Sound.play("book_close")


## The one next to it, for whoever goes by keys.
func _turn(by: int) -> void:
	var els := elements()
	var i := els.find(pick)
	pick = els[posmod(i + by, els.size())] if i >= 0 else els[0 if by > 0 else -1]


func choose(el: String) -> void:
	if not raised or cast >= 0 or el == "": return
	if Run.P.mana < TroubleData.CONJURE.mana:
		say("Not enough mana to conjure.", Color("#a29dc8"))
		return
	Run.P.mana -= TroubleData.CONJURE.mana
	pick = el
	_el = el
	cast = 0.0
	_say_t = 0.0
	Sound.play("cast")


func _input(e: InputEvent) -> void:
	if e is InputEventMouse: _mouse = e.position


func _unhandled_input(e: InputEvent) -> void:
	if not visible or scene == null: return
	var done := true
	var back := e.is_action_pressed("conjure_back") or e.is_action_pressed("ui_cancel") or e.is_action_pressed("book")
	if back:
		if raised and cast < 0: _lower()
		elif cast < 0 and not scene.back(): close()
	elif raised:
		if e.is_action_pressed("conjure") or e.is_action_pressed("ui_accept") or e.is_action_pressed("cast_1"): choose(pick)
		elif e.is_action_pressed("conjure_verb") or _key(e, "right"): _turn(1)
		elif _key(e, "left"): _turn(-1)
		else: done = false
	elif e.is_action_pressed("conjure") and scene.conjures(): _raise()
	elif e.is_action_pressed("interact") or e.is_action_pressed("ui_accept") or e.is_action_pressed("cast_1"): scene.press()
	else: done = false
	if done: get_viewport().set_input_as_handled()


## (a stick points by itself, see _point)
func _key(e: InputEvent, way: String) -> bool: return not e is InputEventJoypadMotion and (e.is_action_pressed("move_" + way) or e.is_action_pressed("ui_" + way))


# ---------------------------------------------------------------- drawing: the book, the element, the buttons

func _draw_over() -> void:
	if scene == null: return
	if _lift > 0: _draw_book()
	if cast >= 0: _draw_flight()
	if _burst > 0:
		var g := 1.0 - _burst / .5
		_light(on_screen(scene.target()), (260 + 620 * g) * _scale, Color(Color(MagicData.ELEMENTS[_el].c).lightened(.4), .6 * (1 - g)))
	_draw_hints()


func _light(p: Vector2, r: float, c: Color) -> void: _over.draw_texture_rect(_soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)


func _draw_book() -> void:
	var u := _unit()
	var top := _book_top()
	var a := smoothstep(0, 1, _lift)
	var c := Color(MagicData.ELEMENTS[pick].c) if pick != "" else Color("#b9a8ff")
	var at := spots()
	_light(top + Vector2(0, 90) * u, 720 * u, Color(c, .4 * a))
	# (drawn with its top at 952 of the canvas)
	for part in ["book", "hands-sleeve", "hands-skin"]:
		var r := FrontScene.place(part)
		var tint := Color.WHITE
		if part == "hands-sleeve": tint = Color(ROBE.get(Save.d.get("robe", "purple"), ROBE.purple))
		elif part == "hands-skin": tint = Color(SKIN.get(Save.d.get("race", "human"), SKIN.human))
		_over.draw_texture_rect(FrontScene.tex(part), Rect2(top + (r.position - Vector2(960, 952)) * u, r.size * u), false, tint)
	# the left page: the circle of what you point at (on the right one go the buttons, see _draw_hints)
	var pc := top + Vector2(-225, 118) * u
	var ink := Color("#6a43a8")
	_over.draw_set_transform(pc, 0, Vector2(1, .72))
	var full := clampf(cast / FORM, 0, 1) if cast >= 0 else 0.0
	if full > 0: _over.draw_circle(Vector2.ZERO, 92 * u * full, Color(c, .45))
	_over.draw_arc(Vector2.ZERO, 92 * u, 0, TAU, 64, ink, 5 * u, true)
	_over.draw_arc(Vector2.ZERO, 76 * u, 0, TAU, 64, ink, 2.2 * u, true)
	for s in 2:
		var tri := PackedVector2Array()
		for i in 4: tri.append(Vector2.from_angle(-PI / 2 + s * PI + i * TAU / 3) * 76 * u)
		_over.draw_polyline(tri, Color(ink, .8), 2.4 * u, true)
	if pick != "": Icons.draw(_over, pick, Vector2.ZERO, 62 * u, Color("#4a2d80"))
	_over.draw_set_transform(Vector2.ZERO)
	# the elements over it
	var els := elements()
	for i in els.size():
		var on: bool = els[i] == pick
		var ec := Color(MagicData.ELEMENTS[els[i]].c)
		var p: Vector2 = at[i]
		var fade := a * (1.0 if cast < 0 or on else .35)
		if on: _light(p, 130 * u, Color(ec, .8 * a))
		_over.draw_circle(p, (54 if on else 42) * u, Color("#2c2350" if on else "#140f28", fade * .95))
		_over.draw_arc(p, (54 if on else 42) * u, 0, TAU, 48, Color("#ffd772", fade) if on else Color(ec.darkened(.25), fade), (5 if on else 3.4) * u, true)
		Icons.draw(_over, els[i], p, (62 if on else 46) * u, Color(ec, fade))
	if pick != "" and cast < 0: Ink.draw(_over, Look.TITLE, roundi(38 * u), tr(MagicData.ELEMENTS[pick].name), top + Vector2(0, -50) * u, Color("#fff0c8", a), roundi(9 * u))


## The element leaves the page and goes to what you look at.
func _draw_flight() -> void:
	var u := _unit()
	var c := Color(MagicData.ELEMENTS[_el].c)
	var from := Vector2(size.x / 2 - 225 * u, size.y - 90 * u)
	var to := on_screen(scene.target())
	var mid := (from + to) / 2 + Vector2(-120, -40) * u
	var k := (cast - FORM) / FLY
	for i in 46:
		var late := Effects.hh(i * 1.7)
		var f := k * 1.5 - late * .5
		if f <= 0 or f >= 1: continue
		f = smoothstep(0, 1, f)
		var p := from.lerp(mid, f).lerp(mid.lerp(to, f), f)
		p += Vector2.from_angle(i * 2.4 + cast * 5) * (18 + 46 * late) * u * (.3 + f)
		var r := (5 + 11 * Effects.hh(i * 5.3)) * u
		_light(p, r * 3.2, Color(c, .55))
		_over.draw_circle(p, r, Color(c.lightened(.25), .75))


func _draw_hints() -> void:
	var all := []
	if raised or cast >= 0:
		if cast < 0:
			if pick != "": all.append(["cast_1" if Controls.device == Controls.Device.KEYBOARD else "conjure", "Conjure", Color("#ffd772")])
			all.append(["conjure_back", "Lower the book", Color("#ff8f8f")])
	else:
		for h in scene.hints(): all.append([h[0], h[1], Color("#9fe08a")])
		if scene.conjures(): all.append(["conjure", "Conjure", Color("#ffd772")])
		if not scene.stays(): all.append(["book" if Controls.device == Controls.Device.KEYBOARD else "conjure_back", "Step back", Color("#ff8f8f")])
	var u := size.y / 1080.0 * Save.hud_scale()
	var fs := roundi(30 * u)
	var gap := 26 * u
	var wide := all.map(func(h): return _hint_w(h, u, fs))
	if raised:
		# (on the page, one under the other)
		var page := _book_top() + Vector2(245, 0) * _unit()
		for i in all.size(): _hint(Rect2(page.x - wide[i] / 2, page.y + (74 + 74 * (i + 2 - all.size())) * _unit() - 31 * u, wide[i], 62 * u), all[i], u, fs)
		all = []
	var x: float = (size.x - wide.reduce(func(s, w): return s + w, 0.0) - gap * (all.size() - 1)) / 2
	var y := size.y - 56 * u
	for i in all.size():
		_hint(Rect2(x, y - 31 * u, wide[i], 62 * u), all[i], u, fs)
		x += wide[i] + gap
	if _say_t > 0:
		var a := minf(1, _say_t / .5)
		var w := Look.BODY.get_string_size(_say, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 60 * u
		var r := Rect2((size.x - w) / 2, y - 112 * u, w, 58 * u)
		Look.rrect(_over, r, 10 * u, Color(.05, .04, .1, .88 * a))
		Ink.draw(_over, Look.BODY, fs, _say, r.get_center(), Color(_say_c, a))


func _key_w(k: String, u: float) -> float:
	if k in ["LMB", "RMB"]: return 40 * u
	return maxf(42 * u, Look.BODY_BOLD.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(22 * u)).x + 22 * u)


func _hint_w(h: Array, u: float, fs: int) -> float:
	return _key_w(Controls.prompt(h[0]), u) + Look.BODY.get_string_size(tr(h[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 54 * u


func _hint(r: Rect2, h: Array, u: float, fs: int) -> void:
	Look.rrect(_over, r, 17 * u, Color(.07, .055, .14, .92))
	Look.rrect_line(_over, r, 17 * u, Look.BRASS, 2.6 * u)
	var k := Controls.prompt(h[0])
	var kw := _key_w(k, u)
	var kr := Rect2(r.position.x + 18 * u, r.get_center().y - 21 * u, kw, 42 * u)
	if k in ["LMB", "RMB"]: _over.draw_texture_rect(Hud.MOUSE[0 if k == "LMB" else 1], kr, false)
	else:
		Look.rrect(_over, kr, 21 * u, Color("#241d44"))
		Look.rrect_line(_over, kr, 21 * u, h[2], 2.6 * u)
		Ink.draw(_over, Look.BODY_BOLD, roundi(22 * u), k, kr.get_center(), h[2])
	var tw := Look.BODY.get_string_size(tr(h[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var by := r.get_center().y + (Look.BODY.get_ascent(fs) - Look.BODY.get_descent(fs)) / 2
	_over.draw_string(Look.BODY, Vector2(kr.end.x + 15 * u, by), tr(h[1]), HORIZONTAL_ALIGNMENT_LEFT, tw + 4, fs, Look.INK)

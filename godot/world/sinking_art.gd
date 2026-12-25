class_name SinkingArt
extends Node2D
## How "The sinking road" looks (v0.123; what happens is in Sinking): the stretch that gives way, the spare planks, the ice, the
## ruts and the soft mud on the ground; the fog over it all; and the lights, that shine through it. All of it stands in for the
## Cartographer's but the stretch itself, which is cut out of the causeway (tools/carto/marsh.py stretch).

const T := SinkingData.T
var _fog: ColorRect
var _shine: Node2D
var _words: Node2D
var _high: Node2D
var _soft: GradientTexture2D


## (kept: a picture nobody holds is let go of before it gets drawn)
static var _kept := {}
static func _pic(path: String) -> Texture2D:
	if not _kept.has(path): _kept[path] = load("res://assets/" + path)
	return _kept[path]


static func lay(zone: Zone) -> void:
	var v := SinkingArt.new()
	v.name = "Sinking"
	v.z_index = 1
	zone.add_child(v)


func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(.35, Color(1, 1, 1, .42))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_soft.width = 128
	_soft.height = 128
	_high = _layer(3, _draw_high)
	_fog = ColorRect.new()
	_fog.z_index = 6
	_fog.z_as_relative = false
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/marsh_fog.gdshader")
	_fog.material = m
	add_child(_fog)
	_shine = _layer(7, _draw_shine)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_shine.material = add
	_words = _layer(8, _draw_words)
	_words.visibility_layer = GameWorld.LABELS


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_index = z
	n.z_as_relative = false
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return get_parent() == Run.zone and Sinking.on() and Run.P != null


func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _high, _shine, _words]: n.queue_redraw()
	var q := Sinking.w
	_fog.visible = q.fog > .003 or q.white > 0
	if not _fog.visible: return
	var r := (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(40)
	_fog.position = r.position
	_fog.size = r.size
	var m: ShaderMaterial = _fog.material
	for k in [["from", r.position], ["size", r.size], ["you", Run.P.position], ["clear", SinkingData.CLEAR], ["dens", q.fog], ["white", q.white]]: m.set_shader_parameter(k[0], k[1])


func _seen(p: Vector2, far := 1100.0) -> bool: return Run.P.position.distance_squared_to(p) < far * far


# ---------------------------------------------------------------- on the ground

func _draw() -> void:
	if not _here(): return
	var q := Sinking.w
	_draw_stretch()
	if q.get("ruts", false): _draw_ruts()
	if Sinking.out() and q.road.has("yellow") and _seen(Sinking.mud()): _draw_mud()
	for k in q.plates: _draw_plate(k)
	if Sinking.out() and q.road.has("yellow") and q.road.yellow.out and not q.road.has("last"): _draw_pole(q.road.yellow.p, q.road.yellow.look)
	if Sinking.out() or Sinking.state() == "asked": _draw_boat()
	var cap = q.get("capped", q.road.get("capped"))
	if cap != null:
		var c: Vector2 = cap + Vector2(sin(Run.time * .7) * 5, cos(Run.time * .5) * 4)
		draw_arc(c, 17 + 3 * sin(Run.time * 1.4), 0, TAU, 24, Color(.85, .95, 1, .3), 1.6, true)
		for s in [[9.0, "#1d140c"], [7.6, "#7a5236"], [4.0, "#8f6545"]]: draw_circle(c, s[0], Color(s[1]))


## The stretch while it stands, going down, or gone; and what they laid over the hole.
func _draw_stretch() -> void:
	var q := Sinking.w
	var g: Array = q.gives
	if not _seen(Sinking.point(g[1]), 1400): return
	var gone: Array = Sinking.fallen()
	var at := Vector2(140, 90) * T
	for n in ["far", "near"]:
		var down: float = q.fall.get(n, -1.0)
		if down < 0 and (Sinking._d().melted if n == "near" else Sinking._d().sunk): down = 9.0
		var t: Texture2D = _pic("marsh/stretch-%s.webp" % n)
		if down < 0:
			draw_texture_rect(t, Rect2(at, Vector2(10, 14) * T), false)
			continue
		# it goes down in pieces, each at its own angle, and the water closes over it
		var a: float = g[0] if n == "near" else g[1]
		var b: float = g[1] if n == "near" else g[2]
		var many := maxi(1, roundi((b - a) / 100.0))
		for i in many:
			var s := lerpf(a, b, (i + .5) / many)
			var k := clampf((down - i * .13) / 1.7, 0, 1)
			var c := Sinking.point(s) + Vector2(sin(i * 2.7), cos(i * 1.9)) * 16 * k
			var u := Sinking.along(s).angle() + sin(i * 4.1 + 1.3) * .3 * k
			var tone := Color(1, 1, 1).lerp(Color(.24, .37, .40), k)
			tone.a = lerpf(1.0, .5, k)
			_boards(c, u, (b - a) / many + 2, 50 * (1 - .07 * k), tone)
		if down < 2.4:
			for i in 7:
				var c := Sinking.point(lerpf(a, b, fmod(i * .381 + .1, 1.0))) + Vector2(sin(i * 9.1), cos(i * 5.3)) * 44
				draw_arc(c, 8 + down * 26, 0, TAU, 26, Color(.9, .98, 1, .5 * (1 - down / 2.4)), 2.4, true)
	if gone.is_empty(): return
	_ends(gone)
	if Sinking.bridged(): _planks(gone)


## Broken ends, where it tore off.
func _ends(gone: Array) -> void:
	for e in [[gone[0], 1.0], [gone[1], -1.0]]:
		var u := Sinking.along(e[0]) * float(e[1])
		for i in 5:
			var c: Vector2 = Sinking.point(e[0]) + u.orthogonal() * (-44 + i * 22)
			var L: float = [13.0, 24.0, 8.0, 19.0, 11.0][i]
			var side := u.orthogonal() * 7
			var pts := PackedVector2Array([c - side - u * 5, c + side - u * 5, c + side * .5 + u * L * .7, c + u * L, c - side * .7 + u * L * .6])
			draw_colored_polygon(pts, Color("#8a5f38"))
			draw_polyline(pts + PackedVector2Array([pts[0]]), Color("#34210f"), 1.8, true)


## The spare planks: two lengths side by side, overlapping in the middle.
func _planks(gone: Array) -> void:
	var from: float = gone[0] - 30
	var to: float = gone[1] + 30
	var mid := (from + to) / 2
	for half in [[from, mid + 26], [mid - 26, to]]:
		var a := Sinking.point(half[0])
		var b := Sinking.point(half[1])
		var u := (b - a).normalized()
		var n := u.orthogonal()
		draw_set_transform((a + b) / 2 + Vector2(6, 9), u.angle())
		draw_rect(Rect2(-a.distance_to(b) / 2, -33, a.distance_to(b), 66), Color(0, .04, .08, .34))
		for s: float in [-22.0, 0.0, 22.0]:
			var L := a.distance_to(b) + sin(s + half[0]) * 9
			draw_set_transform((a + b) / 2 + n * s, u.angle() + sin(s * 3.0 + half[1]) * .012)
			draw_rect(Rect2(-L / 2, -10.6, L, 21.2), Color("#2b1c10"))
			draw_rect(Rect2(-L / 2 + 1.6, -9, L - 3.2, 18), Color("#a8794a").lightened(.05 * sin(s + half[0])))
			for v: float in [-4.0, 3.0]: draw_line(Vector2(-L / 2 + 9, v), Vector2(L / 2 - 14, v + 1), Color("#8d633a"), 1.4, true)
			for v in [-L / 2 + 8, L / 2 - 8]: draw_circle(Vector2(v, 0), 2, Color("#2b1c10"))
		draw_set_transform(Vector2.ZERO)


## Some boards of the causeway, across the way.
func _boards(c: Vector2, a: float, long: float, half: float, tone: Color) -> void:
	draw_set_transform(c, a)
	var n := maxi(2, roundi(long / 17.0))
	for i in n:
		var x := -long / 2 + long * i / n
		draw_rect(Rect2(x, -half, long / n - 1, half * 2), Color("#3a2615") * tone)
		draw_rect(Rect2(x + 1.2, -half + 1.2, long / n - 3.4, half * 2 - 2.4), Color("#a67a4a").lightened(.06 * sin(i * 2.3 + c.x)) * tone)
	draw_set_transform(Vector2.ZERO)


## Its ruts, from the planks to where it stopped, and those of other wheels on to the reeds.
func _draw_ruts() -> void:
	var a := Sinking.point((SinkingData.STOP - 1.2) * T)
	var ways := [[a, a + Vector2(-70, 60), Sinking.sq(SinkingData.YELLOW[0]), Sinking.sq(SinkingData.YELLOW[1]), Sinking.sq([121.8, 103.4]), Sinking.sq(SinkingData.CART_LOST)] if Sinking.w.has("cart") and Sinking.w.cart.position.distance_to(Sinking.sq(SinkingData.CART_LOST)) < 60 else [],
		[Sinking.sq([116.6, 103.4]), Sinking.sq([111, 104.6]), Sinking.sq([105, 104.0]), Sinking.sq([98, 106.4]), Sinking.sq([90, 106.0])]]
	for i in 2:
		if ways[i].is_empty(): continue
		var c := Curve2D.new()
		for k in ways[i].size():
			var p: Vector2 = ways[i][k]
			var t: Vector2 = (ways[i][mini(k + 1, ways[i].size() - 1)] - ways[i][maxi(k - 1, 0)]) / 6.0
			c.add_point(p, -t, t)
		var pts := c.get_baked_points()
		for s in [-1, 1]:
			var line := PackedVector2Array()
			for k in range(0, pts.size(), 6):
				var u: Vector2 = (pts[mini(k + 6, pts.size() - 1)] - pts[maxi(k - 6, 0)]).normalized()
				line.append(pts[k] + u.orthogonal() * s * 19 + Vector2(sin(k * .31), cos(k * .23)) * 1.6)
			if line.size() < 2: continue
			draw_polyline(line, Color(.16, .12, .07, .42), 8.0, true)
			for v in line.size(): line[v] += Vector2(1.8, 2.2)
			draw_polyline(line, Color(.72, .64, .47, .22), 2.0, true)


## Soft ground: darker, wet, and it breathes.
func _draw_mud() -> void:
	var c := Sinking.mud()
	var r: float = SinkingData.MUD[2] * T
	for q in [[1.0, .32], [.86, .3], [.68, .34]]:
		var pts := PackedVector2Array()
		for i in 40:
			var a := TAU * i / 40
			pts.append(c + Vector2.from_angle(a) * r * float(q[0]) * (1 + .09 * sin(a * 3 + q[0] * 5) + .05 * sin(a * 7 + 1)))
		draw_colored_polygon(pts, Color(.16, .13, .08, q[1]))
	for i in 9:
		var t := fmod(Run.time * .35 + i * .37, 1.0)
		var p := c + Vector2.from_angle(i * 2.4) * r * (.18 + .075 * i)
		if t < .7: draw_circle(p, 3 + t * 7, Color(.34, .29, .20, .8 * (1 - t)))
		else: draw_arc(p, 8 + (t - .7) * 34, 0, TAU, 18, Color(.62, .56, .42, .8 * (1 - t)), 1.6, true)
	draw_arc(c + Vector2(-r * .2, -r * .28), r * .4, 3.5, 5.1, 20, Color(.7, .74, .7, .20), 5, true)


## One of her plates of ice, uneven, with its cracks.
func _draw_plate(k: Dictionary) -> void:
	if k.k <= 0: return
	var r: float = SinkingData.PLATE * (.35 + .65 * k.k)
	var pts := PackedVector2Array()
	for i in 9: pts.append(k.p + Vector2.from_angle(k.a + TAU * i / 9) * r * (1 + .13 * sin(i * 2.7 + k.a * 3)))
	var low := pts.duplicate()
	for i in low.size(): low[i] += Vector2(4, 6)
	draw_colored_polygon(low, Color(0, .06, .12, .3 * k.k))
	draw_colored_polygon(pts, Color(.80, .91, .96, .94 * k.k))
	draw_polyline(pts + PackedVector2Array([pts[0]]), Color(.45, .67, .80, k.k), 2.2, true)
	for i in 3:
		var u := Vector2.from_angle(k.a + i * 2.2)
		draw_polyline(PackedVector2Array([k.p + u * 3, k.p + u * r * .4 + u.orthogonal() * 4, k.p + u * r * .8]), Color(.6, .79, .89, .8 * k.k), 1.4, true)


func _draw_pole(p: Vector2, a: float) -> void:
	var u := Vector2.from_angle(a + .7)
	draw_line(p + u * 10 + Vector2(3, 4), p + u * 92 + Vector2(3, 4), Color(0, 0, 0, .3), 6)
	draw_line(p + u * 10, p + u * 92, Color("#2b1c10"), 6.4, true)
	draw_line(p + u * 11, p + u * 91, Color("#8a6438"), 3.6, true)
	_lantern(self, p + u * 98, false)


func _lantern(ci: CanvasItem, p: Vector2, lit: bool) -> void:
	for q in [[9.0, "#1d140c"], [7.4, "#8a6a3a"], [5.0, "#ffe9a8" if lit else "#3c3a34"], [2.4, "#fffbe6" if lit else "#24231f"]]: ci.draw_circle(p, q[0], Color(q[1]))


## The ship's boat at the end of the causeway, with two of them in it.
func _draw_boat() -> void:
	var q := Sinking.w
	var p := Sinking.sq(SinkingData.BOAT)
	if not _seen(p): return
	var tex: Texture2D = preload("res://assets/quests/rowboat.png")
	var a := deg_to_rad(SinkingData.BOAT[2])
	p += Vector2(sin(Run.time * .8), cos(Run.time * .6)) * 1.6
	var k := 150.0 / tex.get_height()
	for pass_ in 2:
		draw_set_transform(p + (Vector2(6, 8) if pass_ == 0 else Vector2.ZERO), a + PI / 2, Vector2.ONE * k)
		draw_texture(tex, -tex.get_size() / 2, Color(0, .05, .1, .3) if pass_ == 0 else Color.WHITE)
	var man: Texture2D = _pic("people/shipmate.png")
	for s in [-22.0, 26.0]:
		draw_set_transform(p + Vector2.from_angle(a) * s, 0.0 if s < 0 else .5, Vector2.ONE * Player.SPR * .94)
		draw_texture(man, Vector2(-71, -72))
	draw_set_transform(Vector2.ZERO)
	if q.get("empty", false):
		for i in 4: _sack(self, p + Vector2.from_angle(a) * (-4 + i * 9) + Vector2(0, (i % 2) * 6), i)


static func _sack(ci: CanvasItem, p: Vector2, i: int, tone := Color.WHITE) -> void:
	ci.draw_circle(p + Vector2(2, 3), 8.6, Color(0, 0, 0, .3 * tone.a))
	ci.draw_circle(p, 8.8, Color("#33291c") * tone)
	ci.draw_circle(p, 7.4, Color("#cfc3a4").darkened(.05 * (i % 3)) * tone)
	ci.draw_circle(p + Vector2(-1.6, -2), 3.4, Color("#e6dcc2") * tone)
	ci.draw_line(p + Vector2(-2, 4), p + Vector2(3, 5), Color("#7d6f52") * tone, 1.6)


# ---------------------------------------------------------------- the cart

## The salt cart: its bed is the quarry's empty one, with sacks on it while there are any.
static func draw_cart(m: Mate) -> void:
	var tex := _pic("quarry/cart-empty.webp")
	var sunk: bool = m.has_meta("sunk")
	var loaded: bool = not Sinking.w.get("empty", false) and Sinking._d().salt in ["", "sea"] and not (Sinking.phase() == "yellow")
	var tone := Color(.36, .52, .56, .62) if sunk else Color.WHITE
	var k := SinkingData.T / 64.0
	var a := m.look + PI / 2 + (.34 if sunk else 0.0)
	var tilt := (.16 if Sinking.phase() == "yellow" or Sinking._d().salt == "men" else 0.0)
	if not sunk:
		m.draw_set_transform(Vector2(6, 9), a + tilt, Vector2.ONE * k)
		m.draw_texture(tex, -tex.get_size() / 2, Color(0, 0, 0, .28))
	m.draw_set_transform(Vector2.ZERO, a + tilt, Vector2.ONE * k)
	m.draw_texture(tex, -tex.get_size() / 2, tone)
	if loaded:
		m.draw_set_transform(Vector2.ZERO, a + tilt)
		for i in 9: _sack(m, Vector2(-15 + (i % 3) * 15, -14 + (i / 3) * 15) + Vector2(sin(i * 3.0), cos(i * 5.0)) * 2, i, tone)
	m.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- over people

func _draw_high() -> void:
	if not _here(): return
	var q := Sinking.w
	# what is loose is lifted, and what it hid
	if Sinking._board_there() and _seen(Sinking.board()): _draw_board()
	# she has not opened: a line of light down the edge of the door, and somebody in it
	if Sinking.behind("sanna"):
		var p := Sinking.sq(SinkingData.DOOR)
		_high.draw_line(p + Vector2(30, -13), p + Vector2(33, 13), Color("#1a120a"), 7)
		_high.draw_line(p + Vector2(30, -11), p + Vector2(33, 11), Color("#ffd48a", .8 + .1 * sin(Run.time * 3)), 3.4)
	if not Sinking.out(): return
	var R: Dictionary = q.road
	# he, with his lantern out on the end of a pole
	if R.has("yellow") and not R.yellow.out:
		var y: Dictionary = R.yellow
		var t: Texture2D = _pic("people/foes/lookout%s.png" % ("-walk%d" % (1 + int(y.walked / 17.0) % 2) if y.step else ""))
		var back: float = PI if y.step else 0.0      # (he goes with his back to you, and the pole over his shoulder)
		_high.draw_set_transform(y.p, y.look + back + PI / 2, Vector2.ONE * Player.SPR)
		_high.draw_texture(t, Vector2(-71, -72))
		_high.draw_set_transform(Vector2.ZERO)
		var tip := _tip(y)
		_high.draw_line(y.p + Vector2.from_angle(y.look) * 6, tip, Color("#2b1c10"), 6.0, true)
		_high.draw_line(y.p + Vector2.from_angle(y.look) * 7, tip, Color("#8a6438"), 3.4, true)
		_lantern(_high, tip, true)
	# the boy, up to his chest
	var b := Mates.by("perkin")
	if b != null and R.has("drown"):
		var c := b.position + Vector2(0, 3)
		_high.draw_arc(c, 19, 0, TAU, 28, Color(.16, .27, .29, .62), 13, true)
		for i in 2: _high.draw_arc(c, 23 + fmod(Run.time * 9 + i * 8, 16.0), 0, TAU, 28, Color(.85, .95, 1, .34 * (1 - fmod(Run.time * 9 + i * 8, 16.0) / 16)), 1.6, true)
	if b != null and not R.has("dead"): _lantern(_high, b.position + Vector2.from_angle(b.look + .7) * 17, true)


func _tip(y: Dictionary) -> Vector2: return y.p + Vector2.from_angle(y.look + .16) * 58


func _draw_board() -> void:
	var q := Sinking.w
	var c := Sinking.board()
	var u := Sinking.along(SinkingData.BOARD * T)
	var a := u.angle() + PI / 2
	if q.lift:
		_high.draw_set_transform(c, a)
		_high.draw_rect(Rect2(-33, -9, 66, 18), Color("#0b1a20"))
		# the pile's top, black and soft, and round it the ice
		for s in [[15.0, "#7fb4d0"], [13.2, "#c9e6f2"], [9.4, "#8ec3da"], [7.6, "#1c130c"], [5.8, "#4a3424"], [3.0, "#2c1e14"]]: _high.draw_circle(Vector2(2, 0), s[0], Color(s[1]))
		for i in 5: _high.draw_line(Vector2(2, 0) + Vector2.from_angle(i * 1.3) * 9, Vector2(2, 0) + Vector2.from_angle(i * 1.3 + .3) * 13.5, Color(1, 1, 1, .8), 1.4, true)
		_high.draw_set_transform(Vector2.ZERO)
	var at := c + (u * 34 if q.lift else u * 2)
	_high.draw_set_transform(at + Vector2(4, 6) * (1.0 if q.lift else .5), a + (.22 if q.lift else .07))
	_high.draw_rect(Rect2(-35, -8, 70, 16), Color(0, 0, 0, .32))
	_high.draw_set_transform(at, a + (.22 if q.lift else .07))
	_high.draw_rect(Rect2(-35, -8, 70, 16), Color("#2b1c10"))
	_high.draw_rect(Rect2(-33.6, -6.6, 67.2, 13.2), Color("#94683d"))
	for v: float in [-2.4, 2.8]: _high.draw_line(Vector2(-28, v), Vector2(26, v + .8), Color("#7a5430"), 1.4, true)
	_high.draw_circle(Vector2(-28, 0), 2, Color("#1b120a"))      # (one nail left of two)
	_high.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- the lights, through the fog

func _glow(p: Vector2, r: float, c: Color, a: float) -> void: _shine.draw_texture_rect(_soft, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(c.r * a, c.g * a, c.b * a))


func _draw_shine() -> void:
	if not _here() or not Sinking.out(): return
	var q := Sinking.w
	var R: Dictionary = q.road
	var F: float = q.fog * (1.0 - q.white)
	if F <= 0: return
	var b := Mates.by("perkin")
	if b != null:
		var p := b.position + Vector2.from_angle(b.look + .7) * 17
		_glow(p, 190 + 6 * sin(Run.time * 7), Color("#ffb45a"), .42 * F)
		_glow(p, 46, Color("#ffe0a0"), .7 * F)
	if not R.has("yellow"): return
	if not R.yellow.out:
		var p := _tip(R.yellow) + Vector2(sin(Run.time * 1.9), cos(Run.time * 2.3)) * 2
		_glow(p, 230 + 8 * sin(Run.time * 5.1), Color("#ffb834"), .55 * F)
		_glow(p, 60, Color("#ffe48a"), .9 * F)
	for e in R.pale.es:
		if not is_instance_valid(e) or e.hp <= 0: continue
		var i: int = e.get_meta("pale")
		var p: Vector2 = e.position + Vector2(sin(Run.time * 1.3 + i * 2), cos(Run.time * 1.7 + i)) * 6
		var a: float = e.modulate.a * (.8 + .2 * sin(Run.time * 2.4 + i * 1.7))
		_glow(p, 105, Color("#dceef2"), .38 * a * F)
		_glow(p, 26, Color.WHITE, .75 * a * F)
	if R.blue.a > 0:
		var p: Vector2 = R.blue.p + Vector2(sin(Run.time * .8) * 9, sin(Run.time * 1.3) * 6)
		_glow(p, 250 + 14 * sin(Run.time * 1.6), Color("#2f8cff"), .62 * R.blue.a * F)
		_glow(p, 74, Color("#8fd0ff"), .9 * R.blue.a * F)
		_glow(p, 20, Color.WHITE, R.blue.a * F)
	# three flashes, far off: only the glow of them comes through
	if R.pale.flash >= 0:
		var u := (Sinking.sq(SinkingData.LIGHTHOUSE) - Run.P.position).normalized()
		for i in 3:
			var t: float = R.pale.flash - .5 - i * .95
			if t < 0 or t > .7: continue
			var a := sin(minf(1, t / .7) * PI)
			for s in 3: _glow(Run.P.position + u * (430 + s * 150), 200 + s * 90, Color("#fff0c0"), .26 * a * F)


# ---------------------------------------------------------------- words

func _draw_words() -> void:
	if not _here() or Run.quiet: return
	var key := {"key": Controls.prompt("interact")}
	var gold := Color("#ffd76a")
	match Run.talk_to:
		"sinking:grab": Look.wtext(_words, Look.BODY, 14, tr(SinkingWords.GRAB).format(key), Sinking.w.road.yellow.p + Vector2(0, -44), gold)
		"sinking:hand": Look.wtext(_words, Look.BODY, 14, tr(SinkingWords.HAND).format(key), Mates.by("perkin").position + Vector2(0, 50), gold)
		"sinking:lift": Look.wtext(_words, Look.BODY, 14, tr(SinkingWords.LIFT).format(key), Sinking.board() + Vector2(0, -32), gold)
	var R: Dictionary = Sinking.w.road
	if R.has("drown") and Mates.by("perkin") != null:
		var p := Mates.by("perkin").position
		_words.draw_arc(p, 31, 0, TAU, 32, Color(0, 0, 0, .5), 5, true)
		_words.draw_arc(p, 31, -PI / 2, -PI / 2 + TAU * clampf(R.drown / SinkingData.LASTS, 0, 1), 32, Color("#8ecbff"), 3, true)
	if Sinking.w.has("shout"): TroubleLayer.bubble_on(_words, Sinking.sq(SinkingData.BOAT) + Vector2(0, -52), Sinking.w.shout.s, minf(1, Sinking.w.shout.t * 3))

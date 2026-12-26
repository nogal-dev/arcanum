class_name SpillArt
extends Node2D
## How the great night looks (v0.137): the lava, on a pane of its own over what it covers (spill.gdshader); where it can be held; the blade in
## the fork and the embers that run ahead of it into the bed it is going to take; the farm's bell and the camp's horn; what they carry out; the rock
## in the drain, its bars and the hides; and the morning after. Drawn by code until the Cartographer's pieces arrive.

const INK := Color("#1d1713")
const EMBER := Color(1, .62, .2)
var _mat: ShaderMaterial
var _pane: ColorRect
var _way := ""
var _up: Node2D
var _high: Node2D
var _words: Node2D


static func lay(zone: Zone) -> void:
	var v := SpillArt.new()
	v.name = "Spill"
	v.z_index = -1
	zone.add_child(v)


func _ready() -> void:
	var box: Array = Spill.map().box
	_pane = ColorRect.new()
	_pane.position = Vector2(box[0], box[1])
	_pane.size = Vector2(box[2], box[3])
	_pane.z_as_relative = false
	_pane.z_index = 1
	_pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://world/spill.gdshader")
	_mat.set_shader_parameter("squares", _pane.size / SpillData.T)
	_mat.set_shader_parameter("wide", SpillData.WIDE)
	_mat.set_shader_parameter("neck", (Spill.sq(SpillData.NECK) - _pane.position) / SpillData.T)
	_pane.material = _mat
	add_child(_pane)
	_up = _layer(1, _draw_up)
	_high = _layer(7, _draw_high)
	_words = _layer(8, _draw_words)
	_words.visibility_layer = GameWorld.LABELS
	_feed()


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return get_parent() == Run.zone and Spill.on() and Run.P != null
func _seen(p: Vector2, r := 1400.0) -> bool: return Run.P.position.distance_to(p) < r
func _process(_dt: float) -> void:
	if not _here(): return
	_feed()
	for n in [self, _up, _high, _words]: n.queue_redraw()


func _feed() -> void:
	var w := Spill.w
	_pane.visible = w.head > 0
	if not _pane.visible: return
	if _way != w.way:
		_way = w.way
		_mat.set_shader_parameter("main_map", load("res://assets/cinder/spill-%s.png" % _way))
		_mat.set_shader_parameter("way_map", load("res://assets/cinder/spill-%s-way.png" % _way))
		var q: Array = Spill.map().pools[_way]
		_mat.set_shader_parameter("pool_at", (Vector2(q[0], q[1]) - _pane.position) / SpillData.T)
	_mat.set_shader_parameter("head", w.head)
	_mat.set_shader_parameter("pool", w.pool)
	_mat.set_shader_parameter("cold", w.cold)
	_mat.set_shader_parameter("skin", clampf(w.hold / 1.2, 0, 1) if w.hold > 0 else w.skin * .6)


static func _r(i: float) -> float: return fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
static func _oval(c: Vector2, rx: float, ry: float, wob := 0.0, sd := 0.0) -> PackedVector2Array: return FavourArt._oval(c, rx, ry, wob, sd)


func _draw() -> void:
	if not _here(): return
	var w := Spill.w
	if _seen(Spill.sq(SpillData.WHEEL)): _blade()
	for i in SpillData.HEAPS.size(): if _seen(Spill.sq(SpillData.HEAPS[i])) and not w.heaps.has(i) and not Spill.over(): _heap(Spill.sq(SpillData.HEAPS[i]), i)
	if not Spill.lost("farm") and _seen(Spill.sq(SpillData.WAKES.farm)): _bell(Spill.sq(SpillData.WAKES.farm))
	if not Spill.lost("camp") and _seen(Spill.sq(SpillData.WAKES.camp)): _horn(Spill.sq(SpillData.WAKES.camp))
	if _seen(Spill.sq(SpillData.ROCK)): _drain()
	for q in w.walls: if _seen(Spill.at(q.s)): FlowArt.bank_on(self, Spill.at(q.s), Spill.along(q.s).orthogonal().angle(), q.k, Color("#d8b878") if q.el == "sand" else Color("#7d6248"))
	if w.ph in ["night", "ends"]:
		for side in ["farm", "camp"]: if _seen(Spill.sq(SpillData.PILE[side])): _pile(Spill.sq(SpillData.PILE[side]), w.saved[side])
	elif Spill.over(): _after()


## Over the lava: what stands on the black, and what is alight.
func _draw_up() -> void:
	if not _here(): return
	var w := Spill.w
	if w.ph == "night":
		for id in SpillData.FOLK.farm + SpillData.FOLK.camp:
			var k = w.get("trip:" + id)
			if k == null or not k.out: continue
			var m := Mates.by(id)
			if m == null or m.going.length() < 20 or not _seen(m.position): continue
			_bundle(_up, m.position + Vector2.from_angle(m.look) * 20, hash(id))
	if w.dig.has("k") and _seen(Spill.sq(SpillData.ROCK)): _bars()


# ---------------------------------------------------------------- the fork

## An iron plate on a pivot in the middle of the fork, leaning into one mouth or the other, and the wheel that swings it, on the bank.
func _blade() -> void:
	var w := Spill.w
	if Spill.over() and w.head > Spill.map().fork: return      # (it is under it)
	var c := Vector2(113.2, 44.0) * SpillData.T
	var to: Vector2 = Spill.sq(SpillData.MOUTHS["camp" if w.way == "farm" else "farm"])
	var from: Vector2 = Spill.sq(SpillData.MOUTHS["farm" if w.way == "farm" else "camp"])
	var u := smoothstep(0, 1.2, w.t - float(w.get("turned", -9.0)))
	if not w.work.is_empty() and w.work.what == "spill:wheel": u = 1.0
	var a := lerp_angle((from - c).angle(), (to - c).angle(), u)
	var q := Spill.sq(SpillData.WHEEL)
	# the chain, from the wheel to the plate
	for i in 11: draw_circle(q.lerp(c, (i + .5) / 11.0) + Vector2(0, 2), 3.2, Color("#241f1d"), false, 2, true)
	draw_set_transform(c + Vector2(5, 7), a)
	draw_rect(Rect2(-14, -8, 176, 16), Color(0, 0, 0, .3))
	draw_set_transform(c, a)
	draw_rect(Rect2(-16, -9, 178, 18), INK)
	draw_rect(Rect2(-14, -7, 174, 14), Color("#5a4a42"))
	draw_rect(Rect2(-14, -7, 174, 4), Color("#80685a"))
	for i in 7: draw_circle(Vector2(6 + i * 24, 2), 2.6, Color("#2e2623"), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	draw_circle(c, 15, INK, true, -1, true)
	draw_circle(c, 12, Color("#6d5a50"), true, -1, true)
	draw_circle(c, 5, INK, true, -1, true)
	for b in [w.bank]:
		if b.k <= .02 or b.side == "": continue
		var p := Spill.sq(SpillData.MOUTHS[b.side])
		var tone := Color("#d8b878") if b.el == "sand" else Color("#7d6248")
		draw_set_transform(p, (p - c).angle() + PI / 2)
		draw_colored_polygon(_oval(Vector2(5, 7), 190 * (.3 + .7 * b.k), 44 * (.4 + .6 * b.k), .06), Color(0, 0, 0, .28))
		draw_colored_polygon(_oval(Vector2.ZERO, 190 * (.3 + .7 * b.k), 44 * (.4 + .6 * b.k), .06), tone.darkened(.35))
		draw_colored_polygon(_oval(Vector2(-2, -4), 176 * (.3 + .7 * b.k), 32 * (.4 + .6 * b.k), .07, 2), tone)
		for i in int(30 * b.k): draw_circle(Vector2((_r(i) - .5) * 320, (_r(i + 40) - .5) * 44) * b.k, 4 + 6 * _r(i + 9), tone.lerp(INK, .2 + .2 * _r(i + 3)), true, -1, true)
		draw_set_transform(Vector2.ZERO)
	_wheel(q, w.work.get("t", 0.0) * 2.4 if w.work.get("what", "") == "spill:wheel" else 0.0)


func _wheel(p: Vector2, a: float) -> void:
	draw_circle(p + Vector2(5, 7), 27, Color(0, 0, 0, .3), true, -1, true)
	draw_rect(Rect2(p - Vector2(12, 12), Vector2(24, 24)), Color("#4a4340"))
	draw_circle(p, 25, INK, false, 9, true)
	draw_circle(p, 25, Color("#8a6a4a"), false, 5, true)
	for i in 6: draw_line(p, p + Vector2.from_angle(a + TAU * i / 6) * 25, INK, 7, true)
	for i in 6:
		draw_line(p, p + Vector2.from_angle(a + TAU * i / 6) * 31, Color("#8a6a4a"), 3.4, true)
		draw_circle(p + Vector2.from_angle(a + TAU * i / 6) * 31, 4, Color("#a88460"), true, -1, true)
	draw_circle(p, 7, Color("#3a3431"), true, -1, true)


# ---------------------------------------------------------------- where it comes out

## Rock piled behind a couple of props, ready to be let go.
func _heap(p: Vector2, i: int) -> void:
	draw_colored_polygon(_oval(p + Vector2(6, 9), 56, 40, .06, i), Color(0, 0, 0, .3))
	for k in 26:
		var a := k * 2.4 + i
		var r := 44.0 * sqrt(k / 26.0)
		FavourArt._stone(self, p + Vector2(cos(a) * r, sin(a) * r * .74), 9 + 7 * _r(k + i * 9), k + i * 30, Color("#6e6560"))
	var up := (Spill.sq(SpillData.NECK) - p).normalized()
	for s in [-1, 1]:
		var q: Vector2 = p + up * 44 + up.orthogonal() * 26 * s
		draw_line(q - up.orthogonal() * 24, q + up.orthogonal() * 24, INK, 9, true)
		draw_line(q - up.orthogonal() * 23, q + up.orthogonal() * 23, Color("#8a6844"), 5.4, true)


# ---------------------------------------------------------------- the bell and the horn

func _bell(p: Vector2) -> void:
	var w := Spill.w
	var sw := sin((w.t - float(w.rang.get("farm", -9.0))) * 9) * 8 * maxf(0, 1 - (w.t - float(w.rang.get("farm", -9.0))) / 5.0)
	draw_line(p + Vector2(-24, 6), p + Vector2(34, 12), Color(0, 0, 0, .3), 8, true)
	for s in [-1, 1]:
		draw_circle(p + Vector2(28 * s, 0), 8, INK, true, -1, true)
		draw_circle(p + Vector2(28 * s, 0), 5.6, Color("#8a6844"), true, -1, true)
	draw_line(p + Vector2(-28, 0), p + Vector2(28, 0), INK, 8, true)
	draw_line(p + Vector2(-28, 0), p + Vector2(28, 0), Color("#a07c52"), 4.6, true)
	var b := p + Vector2(0, sw)
	draw_circle(b, 16, INK, true, -1, true)
	draw_circle(b, 13.6, Color("#b88a3e"), true, -1, true)
	draw_circle(b - Vector2(2, 3), 8, Color("#d8b060"), true, -1, true)
	draw_circle(b, 4, Color("#6a4c22"), true, -1, true)
	draw_line(b, b + Vector2(5, 26), Color("#cbb58a"), 2.4, true)


func _horn(p: Vector2) -> void:
	draw_circle(p + Vector2(4, 6), 9, Color(0, 0, 0, .3), true, -1, true)
	draw_circle(p, 8, INK, true, -1, true)
	draw_circle(p, 5.6, Color("#8a6844"), true, -1, true)
	var pts := PackedVector2Array()
	for i in 12:
		var a := lerpf(-.5, 1.9, i / 11.0)
		pts.append(p + Vector2(-6, 4) + Vector2(cos(a) * 24, sin(a) * 20))
	for i in 11:
		draw_line(pts[i], pts[i + 1], INK, 5.5 + i * .95, true)
	for i in 11:
		draw_line(pts[i], pts[i + 1], Color("#d8c49a").lerp(Color("#6a5238"), i / 14.0), 2.8 + i * .8, true)
	draw_circle(pts[11], 5.4, Color("#2a1f16"), true, -1, true)


static func _bundle(ci: CanvasItem, p: Vector2, sd: int) -> void:
	var c: Color = [Color("#8a6844"), Color("#a08a5c"), Color("#7a5a5c"), Color("#5c7268")][absi(sd) % 4]
	ci.draw_colored_polygon(_oval(p + Vector2(2, 3), 12, 9, .06, sd), Color(0, 0, 0, .3))
	ci.draw_colored_polygon(_oval(p, 12, 9.5, .06, sd), INK)
	ci.draw_colored_polygon(_oval(p, 10, 7.6, .06, sd), c)
	ci.draw_line(p + Vector2(-9, 0), p + Vector2(9, 0), c.darkened(.4), 1.8, true)


## What they have got out, side by side on the ground.
func _pile(p: Vector2, list: Array) -> void:
	for i in list.size(): thing(self, list[i], p + Vector2(-66 + 46 * i, 12 * (i % 2)))


static func thing(ci: CanvasItem, what: String, p: Vector2) -> void:
	var box := func(size: Vector2, c: Color) -> void:
		ci.draw_rect(Rect2(p - size / 2 + Vector2(4, 6), size), Color(0, 0, 0, .3))
		ci.draw_rect(Rect2(p - size / 2 - Vector2(2, 2), size + Vector2(4, 4)), INK)
		ci.draw_rect(Rect2(p - size / 2, size), c)
	match what:
		"seeds":
			for q in [Vector2(-9, 0), Vector2(9, -3), Vector2(1, 10)]:
				ci.draw_colored_polygon(_oval(p + q, 12, 10, .07, q.x), INK)
				ci.draw_colored_polygon(_oval(p + q, 10, 8, .07, q.x), Color("#b89a68"))
				ci.draw_circle(p + q + Vector2(6, -2), 2.4, Color("#6a5232"), true, -1, true)
		"hives":
			for q in [Vector2(-11, 0), Vector2(11, 4)]:
				for r in [[13.0, INK], [11.0, Color("#c99a48")], [7.0, Color("#dcb468")], [3.0, Color("#8a6428")]]: ci.draw_circle(p + q, r[0], r[1], true, -1, true)
		"chest":
			box.call(Vector2(36, 24), Color("#7a5232"))
			for x in [-12, 12]: ci.draw_line(p + Vector2(x, -12), p + Vector2(x, 12), Color("#4a4340"), 3, true)
			ci.draw_line(p + Vector2(-18, 3), p + Vector2(18, 3), Color("#523620"), 2, true)
		"door":
			box.call(Vector2(26, 44), Color("#8f6a42"))
			for x in [-5, 4]: ci.draw_line(p + Vector2(x, -22), p + Vector2(x, 22), Color("#5e4228"), 1.6, true)
			for i in 5: ci.draw_line(p + Vector2(8, -14 + i * 6), p + Vector2(12, -14 + i * 6), Color("#e8dcc0"), 1.4, true)
		"glass":
			box.call(Vector2(32, 24), Color("#8a6844"))
			for i in 6: ci.draw_circle(p + Vector2(-10 + 10 * (i % 3), -5 + 10 * (i / 3)), 4, [Color("#8ac8b8"), Color("#a8d0e0"), Color("#d8b070")][i % 3], true, -1, true)
		"sieves":
			for q in [Vector2(-6, -3), Vector2(7, 4)]:
				ci.draw_circle(p + q, 14, INK, true, -1, true)
				ci.draw_circle(p + q, 12, Color("#a07c52"), true, -1, true)
				ci.draw_circle(p + q, 9, Color("#d0c6b0"), true, -1, true)
				for k in 4: ci.draw_line(p + q + Vector2(-6 + 4 * k, -7), p + q + Vector2(-6 + 4 * k, 7), Color("#8a8272"), 1, true)
		"sledges":
			for x in [-10, 10]: ci.draw_line(p + Vector2(x, -22), p + Vector2(x, 22), INK, 6, true)
			for x in [-10, 10]: ci.draw_line(p + Vector2(x, -21), p + Vector2(x, 21), Color("#a07c52"), 3.4, true)
			for y in [-12, 0, 12]: ci.draw_line(p + Vector2(-13, y), p + Vector2(13, y), Color("#8a6844"), 4, true)
		"tents":
			ci.draw_colored_polygon(_oval(p, 22, 12, .05), INK)
			ci.draw_colored_polygon(_oval(p, 20, 10, .05), Color("#d8c08a"))
			for x in [-12, -4, 4, 12]: ci.draw_line(p + Vector2(x, -8), p + Vector2(x, 8), Color("#a83c30"), 3.4, true)


# ---------------------------------------------------------------- the drain

func _drain() -> void:
	var w := Spill.w
	var p := Spill.sq(SpillData.ROCK)
	var k: float = 1.0 if Spill._of("drained", false) else w.dig.get("k", 0.0)
	if k >= 1:      # the long stone on its side, out of the way, and the dark behind it
		draw_colored_polygon(_oval(p + Vector2(16, 0), 70, 56, .1, 3), Color("#0c0808"))
		draw_colored_polygon(_oval(p + Vector2(20, 0), 54, 42, .1, 4), Color(.9, .3, .08, .25 + .1 * sin(Run.time * 2)))
		_long_stone(p + Vector2(-84, 74), .5, 0)
		return
	if not w.dig.has("k"): return
	var o := Vector2(-12, 5) * k + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (1.4 if k > .5 else 0.0)
	_long_stone(p + o, 1.25 + .2 * k, clampf(1 - w.dig.cool / 8.0, 0, 1))
	var h := Spill.sq(SpillData.HIDES)      # a trough, and hides soaking in it
	draw_rect(Rect2(h - Vector2(34, 18) + Vector2(5, 7), Vector2(68, 36)), Color(0, 0, 0, .3))
	draw_rect(Rect2(h - Vector2(34, 18), Vector2(68, 36)), INK)
	draw_rect(Rect2(h - Vector2(31, 15), Vector2(62, 30)), Color("#7a5a3a"))
	draw_rect(Rect2(h - Vector2(26, 11), Vector2(52, 22)), Color("#3c5c68"))
	for i in 3: draw_colored_polygon(_oval(h + Vector2(-14 + 14 * i, 2 - 4 * (i % 2)), 13, 9, .12, i * 3), [Color("#6a4a34"), Color("#84644a"), Color("#5a4232")][i])


func _long_stone(p: Vector2, a: float, red: float) -> void:
	var o := PackedVector2Array()
	var s := PackedVector2Array()
	var t := PackedVector2Array()
	for i in 18:
		var g := TAU * i / 18
		var q := (Vector2(cos(g) * 74, sin(g) * 31) * (1 + .1 * sin(g * 3 + 1) + .05 * sin(g * 7))).rotated(a)
		s.append(p + q * 1.03 + Vector2(6, 9))
		o.append(p + q)
		t.append(p + q * .74 - Vector2(3, 5))
	draw_colored_polygon(s, Color(0, 0, 0, .35))
	draw_colored_polygon(o, Color("#4b4442").lerp(Color("#8a3018"), red * .55))
	draw_colored_polygon(t, Color("#675e5a").lerp(Color("#c04a1c"), red * .6))
	draw_polyline(o + PackedVector2Array([o[0]]), INK, 2.6, true)
	for i in 4:
		var b := p + Vector2(-46 + 30 * i, -8 + 10 * (i % 2)).rotated(a)
		draw_line(b, b + Vector2(16, 13).rotated(a), Color("#2a2422").lerp(Color("#ffb040"), red * (.7 + .3 * sin(Run.time * 3 + i))), 2.4, true)


## The iron bars, from each of them to the stone.
func _bars() -> void:
	if Spill.w.dig.k >= 1: return
	var p := Spill.sq(SpillData.ROCK)
	for m in Spill.diggers():
		if not Spill.digging(m): continue
		var u: Vector2 = (p - m.position).normalized()
		var push := 5.0 * sin(Spill.w.t * 4.8 + hash(m.id) % 10)
		var a: Vector2 = m.position + u * 12 + u.orthogonal() * push
		var b: Vector2 = p - u * 44
		_up.draw_line(a, b, INK, 6, true)
		_up.draw_line(a, b, Color("#8d8680"), 3.2, true)


static func hide_of(ci: CanvasItem, p: Vector2, size: float, a: float) -> void:
	ci.draw_set_transform(p, a, Vector2.ONE * size)
	ci.draw_colored_polygon(_oval(Vector2.ZERO, 13, 19, .13, 2), INK)
	ci.draw_colored_polygon(_oval(Vector2.ZERO, 11, 17, .13, 2), Color("#6a4a34"))
	ci.draw_colored_polygon(_oval(Vector2(-2, -3), 6, 10, .13, 4), Color("#84644a"))
	ci.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- the morning after

func _after() -> void:
	var e := Spill.end()
	if e == "drain":
		if Spill.w.ph == "morn" and _seen(Spill.sq(SpillData.TABLE)): _table(Spill.sq(SpillData.TABLE))
		for i in Spill._of("dead", []).size(): _cairn(Spill.sq(SpillData.GRAVE.farm) + Vector2(44 * i, 0), i)
		return
	var saved: Array = Spill._of("saved", [])
	if e == "camp" and Spill.deal():
		_fence()
		return
	if e == "camp":
		var k := Spill.new_camp()
		for q in SpillData.NEW_TENTS[k]: if _seen(Spill.sq(q)): _tent(Spill.sq(q), deg_to_rad(q[2]), Color(q[3]))
		_pile(Spill.sq(SpillData.NEW_CAMP[k].tansy) + Vector2(20, 74), saved)
		if Spill.dead("odger"): _cairn(Spill.sq(SpillData.GRAVE.camp), 0)
	else:
		var p := Spill.sq(SpillData.FARM_AT.wenna) + Vector2(-60, -90)
		_tent(p, .2, Color("#b8a47c"))
		_pile(p + Vector2(70, 72), saved)


static func _shape(p: Vector2, a: float, list: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in list: out.append(p + Vector2(q[0], q[1]).rotated(a))
	return out


## Seen from above: two slopes of canvas from the ridge, and its pegs.
func _tent(p: Vector2, a: float, c: Color) -> void:
	draw_colored_polygon(_shape(p + Vector2(9, 13), a, [[-50, -38], [50, -38], [54, 38], [-54, 38]]), Color(0, 0, 0, .3))
	draw_colored_polygon(_shape(p, a, [[-52, -40], [52, -40], [55, 40], [-55, 40]]), INK)
	draw_colored_polygon(_shape(p, a, [[-50, -38], [50, -38], [52, 0], [-52, 0]]), c.lightened(.1))
	draw_colored_polygon(_shape(p, a, [[-52, 0], [52, 0], [53, 38], [-53, 38]]), c.darkened(.22))
	draw_line(p + Vector2(-54, 0).rotated(a), p + Vector2(54, 0).rotated(a), c.darkened(.5), 3.4, true)
	for x in [-26, 0, 26]: draw_line(p + Vector2(x, -36).rotated(a), p + Vector2(x, 36).rotated(a), c.darkened(.3), 1.4, true)
	for q in [[-52, -40], [52, -40], [55, 40], [-55, 40]]:
		var v := Vector2(q[0], q[1])
		draw_line(p + v.rotated(a), p + (v * 1.32).rotated(a), Color("#cbb58a"), 1.6, true)
		draw_circle(p + (v * 1.32).rotated(a), 3, Color("#4a3624"), true, -1, true)


func _cairn(p: Vector2, i: int) -> void:
	draw_colored_polygon(_oval(p + Vector2(4, 6), 17, 27, .06, i), Color(0, 0, 0, .28))
	for k in 15:
		var a := k * 2.4
		var r := sqrt(k / 15.0)
		FavourArt._stone(self, p + Vector2(cos(a) * r * 13, sin(a) * r * 23), 6 + 3.5 * _r(k + i * 7), k + i * 20, Color("#a39a8e"))


## Bryn's: stakes and two ropes all round what is his now.
func _fence() -> void:
	var q: Array = Spill.map().pools.camp
	var c := Vector2(q[0], q[1])
	var n := 30
	for i in n:
		var a: Vector2 = c + Vector2.from_angle(TAU * i / n) * (q[2] + 60)
		var b: Vector2 = c + Vector2.from_angle(TAU * (i + 1) / n) * (q[2] + 60)
		if not _seen(a): continue
		if i != 8: for o in [-3, 4]: draw_line(a + Vector2(0, o), b + Vector2(0, o), Color("#cbb58a"), 1.8, true)
		draw_circle(a + Vector2(3, 4), 6, Color(0, 0, 0, .3), true, -1, true)
		draw_circle(a, 6, INK, true, -1, true)
		draw_circle(a, 4.2, Color("#b08a5a"), true, -1, true)


## Wenna's table, out by the wall, laid for everybody.
func _table(p: Vector2) -> void:
	var s := Vector2(196, 66)
	draw_rect(Rect2(p - s / 2 + Vector2(6, 9), s), Color(0, 0, 0, .3))
	draw_rect(Rect2(p - s / 2 - Vector2(2, 2), s + Vector2(4, 4)), INK)
	draw_rect(Rect2(p - s / 2, s), Color("#9a7448"))
	for i in 4: draw_line(p + Vector2(-s.x / 2, -s.y / 2 + 16 * (i + .6)), p + Vector2(s.x / 2, -s.y / 2 + 16 * (i + .6)), Color("#6e5030"), 1.6, true)
	for i in 8:
		var q := p + Vector2(-78 + 52 * (i % 4), -20 if i < 4 else 20)
		draw_circle(q, 10, Color("#4a3a2c"), true, -1, true)
		draw_circle(q, 8.4, Color("#cfc4ae"), true, -1, true)
		draw_circle(q, 5, Color("#a8794a") if i % 3 else Color("#8a9a5a"), true, -1, true)
	draw_colored_polygon(_oval(p, 22, 13, .04), Color("#6a4424"))
	draw_colored_polygon(_oval(p - Vector2(1, 2), 19, 10, .04), Color("#c98c4c"))


# ---------------------------------------------------------------- over everybody

func _draw_high() -> void:
	if not _here(): return
	var w := Spill.w
	if w.ph != "night": return
	# embers that run ahead of it down the bed it is going to take: a glance says which
	var fork: float = Spill.map().fork
	for i in 16:
		var u := fposmod(w.t * .16 + i / 16.0, 1.0)
		var s: float = w.head + u * 15 if w.past else fork - 1 + u * 15
		var q := Spill.at(s)
		if s > Spill.long() or not _seen(q, 900): continue
		q += Spill.along(s).orthogonal() * (_r(i) - .5) * 190 + Vector2(0, -8 * sin(w.t * 3 + i))
		_high.draw_circle(q, 7, Color(EMBER, .16 * sin(u * PI)), true, -1, true)
		_high.draw_circle(q, 2.8, Color(EMBER.lightened(.3), sin(u * PI)), true, -1, true)
	# steam where it is made to stop
	var n := Spill.sq(SpillData.NECK)
	if _seen(n) and (w.hold > 0 or w.skin > .02):
		for i in 14:
			var u := fposmod(w.t * .4 + _r(i), 1.0)
			_high.draw_circle(n + Vector2((_r(i + 3) - .5) * 260, (_r(i + 8) - .5) * 260 - u * 70), 10 + 22 * u, Color(.9, .88, .86, .24 * sin(u * PI)), true, -1, true)
	# sparks ahead of its front
	var f := Spill.at(w.head)
	if _seen(f, 1000): for i in 9:
		var u := fposmod(w.t * .7 + _r(i + 20), 1.0)
		_high.draw_circle(f + Vector2((_r(i) - .5) * 300, (_r(i + 5) - .5) * 200 - u * 90), 2.4 * (1 - u) + .6, Color(1, .75, .35, 1 - u), true, -1, true)
	if w.how == "drain" and w.dig.cool > 0 and _seen(Spill.sq(SpillData.ROCK)): for i in 5:
		var u := fposmod(w.t * .5 + _r(i), 1.0)
		_high.draw_circle(Spill.sq(SpillData.ROCK) + Vector2((_r(i + 3) - .5) * 120, -u * 60), 6 + 14 * u, Color(.9, .9, .9, .2 * sin(u * PI)), true, -1, true)


func _draw_words() -> void:
	if not _here() or Run.quiet: return
	var w := Spill.w
	if Run.talk_to.begins_with("spill:"): Look.wtext(_words, Look.BODY, 14, tr(Spill.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, -52), Color("#ffd76a"))
	if w.ph != "night": return
	if not w.work.is_empty(): _dial(Run.P.position + Vector2(0, -60), w.work.t / w.work.secs, Color("#ffd76a"))
	var n := Spill.sq(SpillData.NECK)
	if _seen(n, 900):
		if w.hold > 0: _dial(n, w.hold / maxf(w.held_for, .1), Color("#cfe8b0"), 20)
		elif w.skin > .02: _dial(n, w.skin, Color("#e8e0d8"), 20)
	if w.how == "drain" and _seen(Spill.sq(SpillData.ROCK), 800):
		var p := Spill.sq(SpillData.ROCK) + Vector2(0, -74)
		_dial(p, w.dig.k, Color("#ffd9a8"), 15)
		if w.dig.cool > 0: _dial(p, w.dig.cool / SpillData.COOL_MOST, Color("#8fd0f4"), 21)


func _dial(p: Vector2, k: float, c: Color, r := 12.0) -> void:
	_words.draw_arc(p, r, 0, TAU, 32, Color(0, 0, 0, .55), 6, true)
	_words.draw_arc(p, r, -PI / 2, -PI / 2 + TAU * clampf(k, 0, 1), 32, c, 3.4, true)

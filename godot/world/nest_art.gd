class_name NestArt
extends Node2D
## How the nest of the Galecrag looks (v0.145): stand-ins drawn by code until the Cartographer's arrive (the ring of branches, the chain,
## her, and the baskets), and him, a stand-in of its people. She is seen from above as everything is: her back, her wings and her head.

const S := NestData.T
const INK := Color("#22262c")
static var _pics := {}
var _ring: Node2D        # what never moves: the nest, and the chain down to the Spire's door
var _low: Node2D
var _mum: Node2D
var _high: Node2D
var _had := ""


static func sq(q: Array) -> Vector2: return Nest.sq(q)


static func lay(zone: Zone) -> void:
	var v := NestArt.new()
	v.name = "NestArt"
	zone.add_child(v)
	v._ring = v._layer(-6, v._draw_ring)
	v._low = v._layer(1, v._draw_low)
	v._mum = v._layer(3, v._draw_mum)
	v._high = v._layer(6, v._draw_high)


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _process(_dt: float) -> void:
	if not _here(): return
	var free := str(Nest.door_free())
	if free != _had:
		_had = free
		_ring.queue_redraw()
	for n in [_low, _mum, _high]: n.queue_redraw()
	# (she flies: the same drawing, carried about whole)
	var f := Storm.flight()
	_mum.visible = not f.has("gone")
	if f.has("at"):
		var home := Transform2D(NestData.MUM_LOOKS, sq(NestData.MUM))
		_mum.transform = Transform2D(f.a, Vector2.ONE * f.k, 0, f.at) * home.affine_inverse()
		_mum.modulate.a = f.f
		_mum.z_index = 7 if f.up else 3


func _here() -> bool: return Nest.on() and is_same(Nest.w.zone, get_parent()) and Run.P != null
static func _sees(p: Vector2, by := 1500.0) -> bool: return Run.P.position.distance_to(p) < by


static func pic(n: String) -> Texture2D:
	if not _pics.has(n): _pics[n] = load("res://assets/people/calma/%s.png" % n)
	return _pics[n]


# ---------------------------------------------------------------- the nest

func _draw_ring() -> void:
	if not Nest.on(): return
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 1451
	var c := Vector2(NestData.RING[0], NestData.RING[1]) * S
	var gap := sq(NestData.RAMP)
	var browns := [Color("#6b4d33"), Color("#7d5d3e"), Color("#5a4230"), Color("#8a6c4a"), Color("#776a5a")]
	# down in it, feathers and moss that forty years have trodden flat
	for i in 90:
		var a := rnd.randf() * TAU
		var p := c + Vector2(cos(a) * NestData.RING[2], sin(a) * NestData.RING[3]) * S * sqrt(rnd.randf()) * .92
		_ring.draw_set_transform(p, rnd.randf() * TAU)
		_ring.draw_line(Vector2(-22, 0), Vector2(22, 0), Color("#5b5247", .5), rnd.randf_range(3, 6), true)
	_ring.draw_set_transform(Vector2.ZERO)
	for layer in 3:
		for i in 190:
			var a := (i + rnd.randf()) * TAU / 190
			var k := 1.0 + (rnd.randf() - .5) * (.20 - .04 * layer) + .02 * layer
			var p := c + Vector2(cos(a) * NestData.RING[2], sin(a) * NestData.RING[3]) * S * k
			if p.distance_to(gap) < 170: continue
			var along := Vector2(-sin(a) * NestData.RING[2], cos(a) * NestData.RING[3]).angle() + rnd.randf_range(-.42, .42)
			var h := rnd.randf_range(34, 74)
			var wide := rnd.randf_range(4.0, 9.5)
			var u := Vector2.from_angle(along)
			var bend := u.orthogonal() * rnd.randf_range(-9, 9)
			var line := PackedVector2Array([p - u * h, p + bend, p + u * h])
			_ring.draw_polyline(PackedVector2Array([line[0] + Vector2(4, 6), line[1] + Vector2(4, 6), line[2] + Vector2(4, 6)]), Color(0, 0, 0, .16), wide + 2)
			_ring.draw_polyline(line, Color("#241a12"), wide + 3, true)
			_ring.draw_polyline(line, browns[rnd.randi() % 5].darkened(.22 - .1 * layer), wide, true)
			# what the wind has brought up here, caught between them
			if layer == 2 and i % 17 == 4:
				var rag := Color(PeaksData.FLAGS[rnd.randi() % 5]).darkened(.12)
				_ring.draw_colored_polygon(PackedVector2Array([p - u * 9, p + u * 9, p + u * 5 + bend.normalized() * 24, p - u * 6 + bend.normalized() * 19]), rag)
	for i in 9:
		var a := rnd.randf() * TAU
		var p := c + Vector2(cos(a) * NestData.RING[2], sin(a) * NestData.RING[3]) * S * rnd.randf_range(.45, .86)
		_feather(_ring, p, rnd.randf() * TAU, rnd.randf_range(54, 86), 13, Color("#a7adb3"), .9)
	if Nest.door_free(): return
	var way := PackedVector2Array()
	for q in NestData.TAIL: way.append(sq(q))
	for q in NestData.RINGS: way.append(sq(q))
	_chain(_ring, _smooth(way), .9)
	for q in NestData.RINGS:
		_ring.draw_arc(sq(q), 13, 0, TAU, 24, INK, 8, true)
		_ring.draw_arc(sq(q), 13, 0, TAU, 24, Color("#8b7a5c"), 4.4, true)


static func _smooth(p: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in p.size() - 1:
		var a := p[maxi(0, i - 1)]
		var z := p[mini(p.size() - 1, i + 2)]
		for k in 8: out.append(p[i].cubic_interpolate(p[i + 1], a, z, k / 8.0))
	out.append(p[-1])
	return out


## Links, one flat and one on its edge, all along a line.
static func _chain(ci: CanvasItem, line: PackedVector2Array, size := 1.0) -> void:
	var step := 15.0 * size
	var u := 0.0
	var n := 0
	for i in line.size() - 1:
		var L := line[i].distance_to(line[i + 1])
		var d := line[i].direction_to(line[i + 1])
		while u < L:
			var p := line[i] + d * u
			ci.draw_set_transform(p, d.angle())
			if n % 2 == 0:
				ci.draw_style_box(_link(INK, 5.4 * size), Rect2(Vector2(-12, -8.5) * size, Vector2(24, 17) * size))
				ci.draw_style_box(_link(Color("#7f8a94"), 2.8 * size), Rect2(Vector2(-10.6, -7.1) * size, Vector2(21.2, 14.2) * size))
			else:
				ci.draw_line(Vector2(-9, 0) * size, Vector2(9, 0) * size, INK, 8.4 * size, true)
				ci.draw_line(Vector2(-7.6, 0) * size, Vector2(7.6, 0) * size, Color("#a3adb6"), 5 * size, true)
			u += step
			n += 1
		u -= L
	ci.draw_set_transform(Vector2.ZERO)
static var _links := {}
static func _link(c: Color, wide: float) -> StyleBoxFlat:
	var k := "%s%.1f" % [c.to_html(), wide]
	if not _links.has(k):
		var b := StyleBoxFlat.new()
		b.draw_center = false
		b.border_color = c
		b.set_border_width_all(maxi(2, roundi(wide)))
		b.set_corner_radius_all(9)
		b.anti_aliasing = true
		_links[k] = b
	return _links[k]


## A feather from its root, the way it points.
static func _feather(ci: CanvasItem, p: Vector2, a: float, long: float, wide: float, c: Color, alpha := 1.0) -> void:
	var u := Vector2.from_angle(a)
	var n := u.orthogonal() * wide / 2
	var pts := PackedVector2Array([p - n * .35, p + u * long * .3 - n * .92, p + u * long * .72 - n, p + u * long * .93 - n * .55, p + u * long, p + u * long * .93 + n * .55, p + u * long * .72 + n, p + u * long * .3 + n * .92, p + n * .35])
	ci.draw_colored_polygon(pts, Color(c, alpha))
	pts.append(pts[0])
	ci.draw_polyline(pts, Color(INK, .85 * alpha), 2.2, true)
	ci.draw_line(p + u * long * .1, p + u * long * .86, Color(c.darkened(.28), .8 * alpha), 1.8, true)


# ---------------------------------------------------------------- the chain between them, him, and what lies about

## Where his end of it is.
static func _hand() -> Vector2:
	var d := Nest._d()
	if Nest.alive():
		return Nest.w.e.position + Vector2.from_angle(Nest.w.face) * (30 if Nest.w.hold > 0 else 14) + (Vector2.from_angle(Nest.w.face).orthogonal() * -20 if Nest.w.hold <= 0 else Vector2.ZERO)
	if d.ivo == "fell": return Vector2(d.at[0], d.at[1]) + Vector2.from_angle(float(d.get("face", 0.0))) * 38
	return sq(NestData.CRACK)


func _between() -> PackedVector2Array:
	var a := sq(NestData.ANCHOR)
	var z := _hand()
	var slack: float = clampf(1 - a.distance_to(z) / (NestData.CHAIN * S), 0.0, 1.0) * (1 - float(Nest.w.pull))
	var n := (z - a).orthogonal().normalized() * (a.distance_to(z) * .16 + 170 * slack) * (1 - float(Nest.w.pull))
	var out := PackedVector2Array()
	for i in 25:
		var u := i / 24.0
		out.append(a.lerp(z, u) + n * sin(u * PI * 2) * .55 + Vector2(randf() - .5, randf() - .5) * 2.4 * float(Nest.w.pull))
	return out


func _draw_low() -> void:
	if not _here(): return
	var d := Nest._d()
	if _sees(sq(NestData.ANCHOR)):
		if d.chain in ["", "nailed", "sold"]: _chain(_low, _between())
		else:
			_chain(_low, _smooth(PackedVector2Array([sq(NestData.ANCHOR) + Vector2(-24, 14), sq([66.0, 18.6]), sq([64.8, 17.6]), sq(NestData.CRACK)])))
		var c := sq(NestData.CRACK)
		# what he has behind him, down to where the rest of it lies
		if not Nest.door_free():
			var h := _hand()
			var first := sq(NestData.TAIL[0])
			_chain(_low, _smooth(PackedVector2Array([h, h.lerp(first, .5) + (first - h).orthogonal() * .14, first])))
		if d.ivo == "open":
			_low.draw_polyline(PackedVector2Array([c + Vector2(-46, -20), c + Vector2(-18, -4), c + Vector2(4, 3), c + Vector2(26, 20), c + Vector2(52, 24)]), Color("#1b1d21"), 9, true)
			if d.chain == "nailed": _anchor(c)
			else: _chain(_low, PackedVector2Array([c, c + Vector2(16, 26), c + Vector2(6, 48)]))
		if d.ivo != "": _lies(Vector2(d.at[0], d.at[1]), float(d.get("face", 0.0)), d)
		var b := Nest.basket()
		if b != Vector2.ZERO: basket(_low, b, d.ivo == "")
		if Nest.alive(): _him()
	if Nest.told() and _sees(sq(NestData.HESPER_DOOR)) and Save.d.played - float(d.told_at) > KarmaData.DAY * .25: basket(_low, sq(NestData.HESPER_DOOR), false)
	if not Nest.w.trap.is_empty(): _net_low()


## Driven in up to its arms.
func _anchor(c: Vector2) -> void:
	_low.draw_set_transform(c, .5)
	for q in [[INK, 14.0, 9.0], [Color("#76808a"), 8.0, 0.0]]:
		_low.draw_arc(Vector2(0, -6), 34, .35, PI - .35, 22, q[0], q[1], true)
		_low.draw_line(Vector2(0, 30), Vector2(0, -34), q[0], q[1], true)
		_low.draw_line(Vector2(-19, -24), Vector2(19, -24), q[0], q[1] * .8, true)
		_low.draw_arc(Vector2(0, -44), 10, 0, TAU, 20, q[0], q[1] * .8, true)
	_low.draw_set_transform(Vector2.ZERO)
	for i in 7: _low.draw_circle(c + Vector2(cos(i * 1.9) * 30, 18 + sin(i * 2.6) * 14), 5 + i % 3, Color("#6d7178"), true, -1, true)


## A cloak the wind has been at for forty years, and him in it.
func _him() -> void:
	var e: Enemy = Nest.w.e
	var f: float = Nest.w.face
	var held: bool = Nest.w.hold > 0
	var p := e.position + (Vector2(randf() - .5, randf() - .5) * 2 if held else Vector2.ZERO)
	_low.draw_circle(p + Vector2(6, 9), 34, Color(0, 0, 0, .26), true, -1, true)
	_cloak(p, f + PI, 1.0, 1.0)
	var pose := "push%d" % (1 + int(Run.time * 1.6) % 3) if held else "walk%d" % (1 + int(Run.time * 4) % 3) if e.velocity.length() > 22 else ""
	_low.draw_set_transform(p, f + PI / 2, Vector2.ONE * Player.SPR * 1.5)
	_low.draw_texture(pic("ivo" + ("-" + pose if pose != "" else "")), Vector2(-71, -72), Color(.75, .92, 1) if e.frozen > 0 else Color.WHITE)
	_low.draw_set_transform(Vector2.ZERO)
	# the wind that goes round him while his hands are free
	if held or Nest.w.look > 0: return
	for i in 5:
		var a := Run.time * 2.1 + i * TAU / 5
		_low.draw_arc(p, 48 + 5 * sin(Run.time * 3 + i * 2), a, a + .8, 12, Color(1, 1, 1, .42), 2.6, true)


func _cloak(p: Vector2, a: float, k: float, alpha: float) -> void:
	var u := Vector2.from_angle(a)
	var n := u.orthogonal()
	var pts := PackedVector2Array([p + n * 24 * k, p - n * 24 * k])
	for i in 7:
		var v := i / 6.0
		pts.append(p + u * ((46 if i % 2 else 62) + 7 * sin(Run.time * 5 + i * 1.3)) * k - n * lerpf(34, -34, v) * k)
	_low.draw_colored_polygon(pts, Color("#6f7a86", alpha))
	pts.append(pts[0])
	_low.draw_polyline(pts, Color(INK, alpha), 3, true)


func _lies(p: Vector2, f: float, d: Dictionary) -> void:
	if d.stones:
		var rnd := RandomNumberGenerator.new()
		rnd.seed = 77
		_low.draw_circle(p + Vector2(5, 8), 48, Color(0, 0, 0, .25), true, -1, true)
		for i in 34:
			var k := 1 - i / 34.0
			var q := p + Vector2.from_angle(rnd.randf() * TAU) * 44 * k * Vector2(1.15, .8)
			var r := rnd.randf_range(9, 15)
			var c := Color("#8d9298").lightened(rnd.randf_range(-.12, .16))
			_low.draw_circle(q, r + 2, INK, true, -1, true)
			_low.draw_circle(q, r, c, true, -1, true)
			_low.draw_circle(q - Vector2(r, r) * .25, r * .5, c.lightened(.18), true, -1, true)
		return
	_cloak(p, f + PI, 1.0, 1.0)
	_low.draw_set_transform(p, f + PI, Vector2.ONE * Player.SPR * 1.5)
	_low.draw_texture(pic("ivo-down"), Vector2(-71, -72))
	_low.draw_set_transform(Vector2.ZERO)


## One of Hesper's, with its cloth; hot, or not.
static func basket(ci: CanvasItem, p: Vector2, hot: bool) -> void:
	ci.draw_circle(p + Vector2(3, 5), 17, Color(0, 0, 0, .28), true, -1, true)
	ci.draw_circle(p, 17, Color("#2a1c10"), true, -1, true)
	ci.draw_circle(p, 15, Color("#a97f48"), true, -1, true)
	for i in 14: ci.draw_line(p + Vector2.from_angle(i * TAU / 14) * 11, p + Vector2.from_angle(i * TAU / 14 + .16) * 15, Color("#7b5a30"), 2, true)
	if hot:
		ci.draw_circle(p, 11, Color("#d8d2c0"), true, -1, true)
		for i in 3: ci.draw_line(p + Vector2(-9, -5 + i * 5), p + Vector2(9, -5 + i * 5), Color("#b85a48"), 1.6, true)
	else: ci.draw_circle(p, 11, Color("#5a3f22"), true, -1, true)
	ci.draw_arc(p, 15, -2.6, -.5, 14, Color("#2a1c10"), 5, true)
	ci.draw_arc(p, 15, -2.6, -.5, 14, Color("#c69a5c"), 2.6, true)
	if hot: for i in 3:
		var k := fmod(Run.time * .5 + i / 3.0, 1)
		ci.draw_circle(p + Vector2(sin(k * 5 + i) * 6, -10 - 28 * k), 4 + 6 * k, Color(1, 1, 1, .26 * (1 - k)), true, -1, true)


# ---------------------------------------------------------------- her

## In her own axes: ahead is +x, and her left is up.
static func _at(x: float, y: float) -> Vector2: return sq(NestData.MUM) + Vector2(x, y).rotated(NestData.MUM_LOOKS) * S


static func _tone() -> Color:
	match Nest.chain():
		"loose": return Color("#c3d0dc")
		"sold": return Color("#83888e")
	return Color("#979ea6")


func _draw_mum() -> void:
	if not _here() or not Storm.glancing() and not _sees(sq(NestData.MUM), 1900): return
	var c := _tone()
	var a := NestData.MUM_LOOKS
	var alive_: bool = Nest.breath() > 0
	var breath := sin(Run.time * 1.1) * .03 if alive_ else 0.0
	var open: float = Nest.w.wings
	_mum.draw_set_transform(sq(NestData.MUM) + Vector2(16, 24), a, Vector2(5.0, 2.7) * S)
	_mum.draw_circle(Vector2.ZERO, 1, Color(0, 0, 0, .24), true, -1, true)
	_mum.draw_set_transform(Vector2.ZERO)
	# her leg, out to the shackle, or drawn in
	var hip := _at(.6, 1.6)
	var foot := sq(NestData.ANCHOR) if Nest.chain() != "loose" else _at(1.9, 2.5)
	for q in [[INK, 21.0], [Color("#b9a05c"), 14.0]]: _mum.draw_line(hip, foot, q[0], q[1], true)
	for i in [-1, 0, 1]:
		var u := hip.direction_to(foot).rotated(i * .55)
		for q in [[INK, 15.0], [Color("#b9a05c"), 9.0]]: _mum.draw_line(foot, foot + u * 40, q[0], q[1], true)
		_mum.draw_line(foot + u * 38, foot + u * 54, INK, 6, true)
	if Nest.chain() != "loose":
		var by := foot.move_toward(hip, 12)
		_mum.draw_arc(by, 19, 0, TAU, 26, INK, 12, true)
		_mum.draw_arc(by, 19, 0, TAU, 26, Color("#7a5a44"), 7, true)
	else: for i in 3: _mum.draw_arc(foot.move_toward(hip, 16), 12 + i, 0, TAU, 20, Color("#8f6f5a", .4), 2, true)      # (where it was)
	# her tail
	for i in [-3, 3, -2, 2, -1, 1, 0]: _feather(_mum, _at(-3.4, i * .22), a + PI + i * .11, (4.5 - absf(i) * .28) * S, .92 * S, c.darkened(.12 + .03 * absf(i)))
	if open < .5: for side in [-1, 1]: _wing(_mum, side, open, c)
	# her back: rows of small feathers over it, from the tail to the neck
	_mum.draw_set_transform(sq(NestData.MUM), a, Vector2(1, 1 + breath))
	_mum.draw_set_transform_matrix(Transform2D(a, sq(NestData.MUM)) * Transform2D(0, Vector2(4.1, 2.0 * (1 + breath)) * S, 0, Vector2.ZERO))
	_mum.draw_circle(Vector2.ZERO, 1.03, INK, true, -1, true)
	_mum.draw_circle(Vector2.ZERO, 1.0, c, true, -1, true)
	_mum.draw_set_transform(Vector2.ZERO)
	for r in 9:
		var x := -3.2 + r * .78
		var half := 1.72 * sqrt(maxf(0, 1 - pow(x / 4.3, 2)))
		var n := 7 if r % 2 else 6
		for i in n:
			var y := lerpf(-half, half, (i + .5) / n)
			_feather(_mum, _at(x + .5, y * (1 + breath)), a + PI + y * .1, 1.32 * S, .60 * S, c.lightened(.06 * ((i * 5 + r * 3) % 4) - .04))
	if open >= .5: for side in [-1, 1]: _wing(_mum, side, open, c)
	_head(c, open)
	if Nest.chain() == "sold": _snow()


## Her wing, folded along her back (0) or spread (1).
static func _wing(ci: CanvasItem, side: int, k: float, c: Color) -> void:
	var a := NestData.MUM_LOOKS
	var e := k * k * (3 - 2 * k)
	var s := Vector2(1.9, lerpf(1.35, .95, e) * side)
	var arm := lerpf(2.95, 1.35, e) * side      # (which way the arm goes, from ahead)
	var wrist := s + Vector2.from_angle(arm) * lerpf(1.0, 4.6, e)
	for row in 2:
		var n := 13 if row == 0 else 11
		for i in n:
			var u := i / float(n - 1)
			var p := s.lerp(wrist, u)
			var to := lerpf(PI - .05 * side, lerpf(PI * side + .12 * side, 1.72 * side + .1 * side, u), e) if side > 0 else -lerpf(PI - .05, lerpf(PI + .12, 1.82, u), e)
			var long: float = lerpf(4.3 + .9 * u, 3.0 + 2.1 * sin(u * 2.2), e) * (1.0 if row == 0 else .52)
			var q := _at(p.x, p.y + side * lerpf(.26 * (1 - u), 0, e))
			_feather(ci, q, a + to, long * S, lerpf(.62, .98, e) * S * (1.0 if row == 0 else .8), c.darkened(.16 if row == 0 else .04).lightened(.05 * (i % 3)))
	var a0 := _at(s.x, s.y)
	var a1 := _at(wrist.x, wrist.y)
	ci.draw_line(a0, a1, INK, 22, true)
	ci.draw_circle(a1, 11, INK, true, -1, true)
	ci.draw_line(a0, a1, c.lightened(.1), 17, true)
	ci.draw_circle(a1, 8.5, c.lightened(.1), true, -1, true)
	# small ones over the bone, thicker toward the shoulder, so that it grows out of her back
	for row in 2: for i in 12:
		var u := i / 11.0
		var to := lerpf(PI - .05, lerpf(PI + .12, 1.82, u), e) * (1 if side > 0 else -1)
		_feather(ci, a0.lerp(a1, u) - Vector2.from_angle(a + to) * (20 - 16 * row), a + to, lerpf(74, 46, u), lerpf(38, 26, u), c.lightened(.05 + .05 * ((i + row) % 3)))


func _head(c: Color, open: float) -> void:
	var state := Nest._bird()
	var low: bool = state in ["sold2", "sold3"]
	var a := NestData.MUM_LOOKS
	# she turns it to you, once she isn't pulling
	if state in ["open", "loose"] and not Storm.glancing(): a += clampf(angle_difference(NestData.MUM_LOOKS, _at(4.2, 0).angle_to_point(Run.P.position)), -.7, .7)
	elif low: a += .55
	if Nest.w.work: a -= .8      # (out of the way of your hands)
	var n := _at(3.6, 0)
	var h := n + Vector2.from_angle(a) * (1.55 + .35 * open) * S
	_mum.draw_line(n, h, INK, 88, true)
	_mum.draw_line(n, h, c, 82, true)
	for i in 5: for j in [-1, 0, 1]: _feather(_mum, n.lerp(h, .1 + i * .2) + Vector2.from_angle(a).orthogonal() * j * 24, a + PI + j * .2, 46, 25, c.lightened(.05 * ((i + j + 3) % 3)))
	var u := Vector2.from_angle(a)
	var v := u.orthogonal()
	# beak
	var beak := PackedVector2Array([h + u * 42 - v * 24, h + u * 78 - v * 13, h + u * 104, h + u * 78 + v * 13, h + u * 42 + v * 24])
	_mum.draw_colored_polygon(beak, Color("#c9a24a") if Nest.chain() != "sold" else Color("#a08c5c"))
	beak.append(beak[0])
	_mum.draw_polyline(beak, INK, 4, true)
	_mum.draw_line(h + u * 46, h + u * 96, Color("#8a6a28"), 3, true)
	for j in [-1, 1]: _mum.draw_circle(h + u * 58 + v * 7 * j, 2.6, INK, true, -1, true)
	_mum.draw_circle(h, 53, INK, true, -1, true)
	_mum.draw_circle(h, 49.5, c.lightened(.14), true, -1, true)
	# her crest, laid back
	for j in [-2, 2, -1, 1, 0]: _feather(_mum, h - u * 6 + v * j * 11, a + PI + j * .16, 92 - absf(j) * 12, 21, c.lightened(.26 if j % 2 else .16))
	for j in [-1, 1]:
		var e: Vector2 = h + u * 16 + v * 33 * j
		_mum.draw_circle(e, 13, INK, true, -1, true)
		if low or fmod(Run.time + 1, 6.2) < .16: _mum.draw_line(e - u * 10, e + u * 10, c.lightened(.1), 8, true)
		else:
			_mum.draw_circle(e, 10, Color("#e8b84a"), true, -1, true)
			_mum.draw_circle(e + u * 2, 5, INK, true, -1, true)
			_mum.draw_circle(e + u * 4 - v * 3, 1.9, Color.WHITE, true, -1, true)
			if state == "": _mum.draw_line(e - u * 11 - v * 5 * j, e + u * 11 - v * 5 * j, c.lightened(.06), 9, true)      # (heavy lids)


## It doesn't melt any more.
func _snow() -> void:
	var k := clampf((Save.d.played - float(Nest._of("when", 0.0))) / KarmaData.DAY / 2.0, 0, 1)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	if Peaks._soft == null: return
	for i in int(150 * k):
		var x := rnd.randf_range(-7.0, 3.2)
		var half := 1.9 * sqrt(maxf(.12, 1 - pow((x + 1.6) / 6.0, 2)))
		var r := rnd.randf_range(30, 74)
		var p := _at(x, rnd.randf_range(-half, half))
		_mum.draw_texture_rect(Peaks._soft, Rect2(p + Vector2(3, 5) - Vector2(r, r), Vector2(r, r) * 2), false, Color("#9fb0c4", .30))
		_mum.draw_texture_rect(Peaks._soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color("#f6fafd", .72))


# ---------------------------------------------------------------- over everybody

func _draw_high() -> void:
	if not _here(): return
	var q := Nest.w
	if q.guest != Vector2.ZERO:
		var fly: float = q.get("fly", 0.0)
		AshArt.put(_high, "crag/chick-" + ("fly%d" % (1 + int(Run.time * 11) % 4) if fly > 0 else "mirror" if fmod(Run.time, 5) > 2 else "sit"), q.guest + Vector2(0, -50 * minf(1, fly)), (PI if fly > 0 else NestData.MUM_LOOKS + PI / 2), 1.1 + .2 * minf(1, fly))
	if q.trap.is_empty() or not q.trap.has("at") or q.trap.step in ["back", "net"]: return
	var k: Dictionary = q.trap
	if Peaks._soft != null: _high.draw_texture_rect(Peaks._soft, Rect2(k.at + Vector2(10 + 26 * k.h, 14 + 34 * k.h) - Vector2(34, 26), Vector2(68, 52)), false, Color(0, 0, 0, .34 * (1 - .4 * minf(1, k.h))))
	AshArt.put(_high, "crag/chick-" + ("fly%d" % (1 + int(Run.time * 11) % 4) if k.h > .3 or k.step in ["comes", "flees"] else "look" if k.step == "trusts" and k.t > .8 else "sit"), k.at + Vector2(0, -34 * k.h), k.face + PI / 2, 1.12 + .2 * k.h)


func _net_low() -> void:
	var k: Dictionary = Nest.w.trap
	var c := sq(NestData.SPOT)
	if k.step == "put":
		var glow := .5 + .3 * sin(Run.time * 3)
		_low.draw_arc(c, 26, 0, TAU, 30, Color("#ffe9a8", glow), 2.4, true)
	elif k.step in ["back", "comes", "waits", "hops", "trusts", "flees"]:
		_low.draw_circle(c + Vector2(1.5, 2), 6.5, Color(0, 0, 0, .3), true, -1, true)
		_low.draw_circle(c, 6.5, Color("#6b4a14"), true, -1, true)
		_low.draw_circle(c, 5.2, Color("#e8bf55"), true, -1, true)
	elif k.step == "net":
		var t: float = k.t
		if t < 3.4: AshArt.put(_low, "crag/chick-net", k.at + (Vector2(sin(Run.time * 30), cos(Run.time * 24)) * 3 * maxf(0, 1 - t / 2.6)), k.face + PI / 2, 1.15 + .5 * maxf(0, 1 - t * 5))
		else:
			var p: Vector2 = k.at
			_low.draw_circle(p + Vector2(4, 6), 25, Color(0, 0, 0, .28), true, -1, true)
			_low.draw_circle(p, 25, Color("#2a1f14"), true, -1, true)
			_low.draw_circle(p, 22, Color("#9a7f55"), true, -1, true)
			for i in 5: _low.draw_line(p + Vector2(-14 + i * 7, -16), p + Vector2(-9 + i * 5, 17), Color("#7a6240"), 2, true)
			_low.draw_circle(p + Vector2(-20, -16), 9, Color("#2a1f14"), true, -1, true)
			_low.draw_circle(p + Vector2(-20, -16), 6.5, Color("#b89a6a"), true, -1, true)

class_name ReedArt
extends SinkingArt
## How "The night in the reeds" looks (v0.124; what happens is in ReedNight): ropes and boxes, the barge, the second stretch of the
## causeway as it goes, the lanterns, who is in the water, and the boat somebody hid. Stand-ins but the stretch and the barge.


static func lay(zone: Zone) -> void:
	var v := ReedArt.new()
	v.name = "ReedNight"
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
	_high = _layer(3, _draw_over)
	_shine = _layer(7, _draw_far)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_shine.material = add
	_words = _layer(8, _draw_prompts)
	_words.visibility_layer = GameWorld.LABELS


func _here() -> bool: return get_parent() == Run.zone and ReedNight.on() and Run.P != null


func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _high, _shine, _words]: n.queue_redraw()


func _draw() -> void:
	if not _here(): return
	_second()
	if _seen(ReedNight.sq(ReedData.HEAP)): _heap()
	match ReedNight.mode():
		"night":
			_box(ReedNight.sq(ReedData.BOXES))
			for k in ReedNight.still("tied"): _tied(k.m.position)
			if not ReedNight.w.barge.is_empty(): _barge()
		"eve": for k in ReedNight.w.water: if k.plate > 0: _draw_plate({"p": k.m.position if k.st == "in" else k.get("p", k.to), "k": k.plate, "a": k.all})


## The second stretch: whole, going down, or gone; and the planks, once somebody has nailed them.
func _second() -> void:
	var q := ReedNight.w
	var g: Array = q.second
	if not _seen(Sinking.point(g[0]), 1400): return
	if not ReedNight._d().fell:
		draw_texture_rect(_pic("marsh/stretch-second.webp"), Rect2(Vector2(97, 75) * T, Vector2(9, 9) * T), false)
		return
	var down: float = q.fall if q.mode == "eve" else 9.0
	var many := roundi((g[1] - g[0]) / 40.0)
	for i in many:
		var s := lerpf(g[0], g[1], (i + .5) / many)
		var k := clampf((down - (i * 5 % many) * .16) / 1.6, 0, 1)
		var c := Sinking.point(s) + Vector2(sin(i * 2.7), cos(i * 1.9)) * 18 * k
		var tone := Color.WHITE.lerp(Color(.24, .37, .40), k)
		tone.a = lerpf(1.0, .5, k)
		_boards(c, Sinking.along(s).angle() + sin(i * 4.1 + 1.3) * .34 * k, (g[1] - g[0]) / many + 2, 50 * (1 - .07 * k), tone)
	if down < 2.4:
		for i in 7: draw_arc(Sinking.point(lerpf(g[0], g[1], fmod(i * .381 + .1, 1.0))) + Vector2(sin(i * 9.1), cos(i * 5.3)) * 44, 8 + down * 26, 0, TAU, 26, Color(.9, .98, 1, .5 * (1 - down / 2.4)), 2.4, true)
	_ends(g)
	if q.mode != "eve": _planks(g)


## A stake, and the rope from it round whoever is tied there.
func _tied(p: Vector2) -> void:
	var c := p + Vector2(14, -16)
	draw_circle(c + Vector2(3, 4), 7, Color(0, 0, 0, .3))
	draw_circle(c, 6.5, Color("#2b1c10"))
	draw_circle(c, 5, Color("#8a6438"))
	draw_circle(c, 2.4, Color("#6a4a28"))
	draw_polyline(PackedVector2Array([c, c + Vector2(-2, 8), p + Vector2(6, -4), p]), Color("#2b2116"), 4.4, true)
	draw_polyline(PackedVector2Array([c, c + Vector2(-2, 8), p + Vector2(6, -4), p]), Color("#c9b083"), 2.4, true)


## Two boxes, one of them open: irons, and a paper nailed in the lid.
func _box(p: Vector2) -> void:
	for b in [[Vector2(-20, -14), .12, false], [Vector2(12, 4), -.08, true]]:
		draw_set_transform(p + b[0] + Vector2(4, 6), b[1])
		draw_rect(Rect2(-20, -14, 40, 28), Color(0, 0, 0, .3))
		draw_set_transform(p + b[0], b[1])
		draw_rect(Rect2(-20, -14, 40, 28), Color("#2b1c10"))
		draw_rect(Rect2(-18, -12, 36, 24), Color("#8a6438") if not b[2] else Color("#1c130c"))
		if not b[2]:
			for x: float in [-9.0, 0.0, 9.0]: draw_line(Vector2(x, -12), Vector2(x, 12), Color("#5a3f22"), 1.6)
			continue
		for i in 7: draw_arc(Vector2(-12 + (i % 4) * 8, -5 + (i / 4) * 10), 5, 0, TAU, 14, Color("#8d9199") if i % 2 else Color("#6c7078"), 2.4, true)
		# the lid, laid back, with the table of tides
		draw_rect(Rect2(-20, -40, 40, 24), Color("#2b1c10"))
		draw_rect(Rect2(-18, -38, 36, 20), Color("#9a7142"))
		draw_rect(Rect2(-10, -36, 20, 16), Color("#e6dcc2"))
		for i in 4: draw_line(Vector2(-7, -33 + i * 3.4), Vector2(3, -33 + i * 3.4), Color("#7d6f52"), 1)
		draw_line(Vector2(6, -23), Vector2(6, -30), Color("#4a3424"), 2)
		for i in 3: draw_line(Vector2(3 + i * 3, -32), Vector2(3 + i * 3, -34.5), Color("#a03a24"), 1.2)
	draw_set_transform(Vector2.ZERO)


func _barge() -> void:
	var b: Dictionary = ReedNight.w.barge
	if not _seen(b.p, 1500): return
	var t: Texture2D = _pic("capital/work-barge.png")
	var k := 210.0 / t.get_height()
	for i in 2:
		draw_set_transform(b.p + (Vector2(8, 11) if i == 0 else Vector2(sin(Run.time * .8), cos(Run.time * .6)) * 1.5), b.ang + PI / 2, Vector2.ONE * k)
		draw_texture(t, -t.get_size() / 2, Color(0, .05, .1, .3) if i == 0 else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	# whoever they have put in it
	var u := Vector2.from_angle(b.ang)
	for i in b.load.size():
		draw_set_transform(b.p - u * (10 + i * 34), b.ang + PI / 2, Vector2.ONE * Player.SPR)
		draw_texture(Mate.pic(b.load[i], "cower"), Vector2(-71, -72))
	draw_set_transform(Vector2.ZERO)
	_lantern(self, b.p + u * 84, true)


## Lowen's boat: a heap of cut reeds, until you pull them off.
func _heap() -> void:
	var p := ReedNight.sq(ReedData.HEAP)
	var a := deg_to_rad(ReedData.HEAP[2])
	var open: bool = ReedNight._d().lowen != ""
	var t: Texture2D = preload("res://assets/quests/rowboat.png")
	var k := 122.0 / t.get_height()
	draw_set_transform(p + Vector2(4, 6), a + PI / 2, Vector2.ONE * k)
	draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, .3))
	draw_set_transform(p, a + PI / 2, Vector2.ONE * k)
	draw_texture(t, -t.get_size() / 2, Color(.72, .74, .68))
	draw_set_transform(p, a)
	if open:
		draw_arc(Vector2(-6, 5), 5.5, 0, TAU, 18, Color("#1b1d20"), 4, true)
		draw_arc(Vector2(-6, 5), 5.5, 0, TAU, 18, Color("#9aa0a8"), 2, true)
		var rope := PackedVector2Array([Vector2(56, 0), Vector2(68, 5), Vector2(74, -4), Vector2(84, 2)])
		draw_polyline(rope, Color("#2b2116"), 4.6, true)
		draw_polyline(rope, Color("#c9b083"), 2.6, true)
		draw_line(Vector2(82, -3), Vector2(86, 6), Color("#f0e2bd"), 2.4)
	# (the reeds: over it, or thrown to one side)
	for i in 46:
		var h := fposmod(sin(i * 12.9898) * 43758.5, 1.0)
		var g := fposmod(sin(i * 78.233) * 12543.1, 1.0)
		var c := Vector2(lerpf(-62, 62, h), lerpf(-24, 24, g)) + (Vector2(-8, 62 + g * 12) if open else Vector2.ZERO)
		var u := Vector2.from_angle(PI / 2 + (h - .5) * 1.1 + (.9 if open else .0)) * (24 + 10 * g)
		draw_line(c - u, c + u, Color("#3b3a1e"), 5, true)
		draw_line(c - u, c + u, Color("#a39a56").lerp(Color("#7d8344"), g), 3, true)
	draw_set_transform(Vector2.ZERO)


func _draw_over() -> void:
	if not _here(): return
	if ReedNight.mode() == "eve":
		for s in ReedData.LANTERNS: _post(ReedNight.lantern(s))
		for k in ReedNight.w.water:
			if k.st != "in": continue
			# up to the chest, or on her ice
			if k.plate > .5: continue
			var c: Vector2 = k.m.position + Vector2(0, 3)
			_high.draw_arc(c, 19, 0, TAU, 28, Color(.16, .27, .29, .66), 14, true)
			for i in 2: _high.draw_arc(c, 23 + fmod(Run.time * 9 + i * 8, 16.0), 0, TAU, 28, Color(.85, .95, 1, .34 * (1 - fmod(Run.time * 9 + i * 8, 16.0) / 16)), 1.6, true)
	elif ReedNight.state() == "done": for i in 2: _post(ReedNight.lantern(ReedData.LANTERNS[2 + i]))


func _post(p: Vector2) -> void:
	_high.draw_circle(p + Vector2(3, 4), 8, Color(0, 0, 0, .3))
	_high.draw_circle(p, 6.4, Color("#2b1c10"))
	_high.draw_circle(p, 4.8, Color("#8a6438"))
	var at := p + Vector2(0, -11)
	_high.draw_line(p, at, Color("#2b1c10"), 4)
	_lantern(_high, at, true)


## Three flashes, a long way over the sea.
func _draw_far() -> void:
	if not _here() or not ReedNight.w.has("flash") or ReedNight.w.flash < 0: return
	var r := (get_canvas_transform().affine_inverse() * get_viewport_rect())
	var u := (Sinking.sq(SinkingData.LIGHTHOUSE) - Run.P.position).normalized()
	var at := r.get_center() + u * r.size.x * .47
	for i in 3:
		var t: float = ReedNight.w.flash - .5 - i * .95
		if t < 0 or t > .7: continue
		var a := sin(minf(1, t / .7) * PI)
		_glow(at, 420, Color("#fff0c0"), .5 * a)
		_glow(at, 120, Color("#fff8e0"), .8 * a)


func _draw_prompts() -> void:
	if not _here() or Run.quiet: return
	var key := {"key": Controls.prompt("interact")}
	var gold := Color("#ffd76a")
	var a := Run.talk_to.split(":")
	if a[0] == "reeds":
		var said := {"untie": ReedWords.UNTIE, "hand": ReedWords.HAND, "boxes": ReedWords.LOOK, "chief": ReedWords.TALK, "heap": ReedWords.HEAP}[a[1]] as String
		var at := Run.P.position + Vector2(0, -44)
		if a[1] == "untie" and not ReedNight.by(a[2]).is_empty(): at = ReedNight.by(a[2]).m.position + Vector2(0, 48)
		elif a[1] == "hand" and Mates.by(a[2]) != null: at = Mates.by(a[2]).position + Vector2(0, 50)
		elif a[1] == "boxes": at = ReedNight.sq(ReedData.BOXES) + Vector2(0, 44)
		elif a[1] == "heap": at = ReedNight.sq(ReedData.HEAP) + Vector2(0, -52)
		Look.wtext(_words, Look.BODY, 14, tr(said).format(key), at, gold)
	if ReedNight.w.has("knot"):
		var c: Vector2 = ReedNight.by(ReedNight.w.knot.id).m.position
		_words.draw_arc(c, 27, 0, TAU, 32, Color(0, 0, 0, .5), 5, true)
		_words.draw_arc(c, 27, -PI / 2, -PI / 2 + TAU * ReedNight.w.knot.t / ReedData.KNOT, 32, Color("#ffd76a"), 3, true)
	if ReedNight.mode() != "eve": return
	for k in ReedNight.w.water:
		if k.st != "in": continue
		var p: Vector2 = k.m.position
		_words.draw_arc(p, 31, 0, TAU, 32, Color(0, 0, 0, .5), 5, true)
		_words.draw_arc(p, 31, -PI / 2, -PI / 2 + TAU * clampf(k.left / k.all, 0, 1), 32, Color("#8ecbff"), 3, true)

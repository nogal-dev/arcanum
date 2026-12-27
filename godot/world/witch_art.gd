class_name WitchArt
extends SinkingArt
## How "The one who freezes it" looks (v0.126; what happens is in Witch): her, with her blue lantern; the plates of ice over the water, the
## ice that opens, the road she holds, the flame that goes to her house, and what is left of both. Stand-ins but the house and the causeway.

const BLUE := Color("#7fd0ff")
const WARM := Color("#e8f8ff")


static func lay(zone: Zone) -> void:
	var v := WitchArt.new()
	v.name = "Witch"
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
	_shine = _layer(7, _draw_glow)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_shine.material = add
	_words = _layer(8, _draw_says)
	_words.visibility_layer = GameWorld.LABELS


func _here() -> bool: return get_parent() == Run.zone and Witch.on() and Run.P != null
func _seen(p: Vector2, far := 1100.0) -> bool: return (Run.P.position + Witch.look_away()).distance_squared_to(p) < far * far


func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _high, _shine, _words]: n.queue_redraw()


# ---------------------------------------------------------------- on the ground

func _draw() -> void:
	if not _here(): return
	var q := Witch.w
	for i in q.plates.size():
		var p: Vector2 = q.plates[i]
		if _seen(p): _floe(p, i)
	_lost()
	for h in q.holes: if _seen(h.p): _hole(h)
	_house()
	if Witch._d().wystan == "edge" and _seen(Witch.sq(WitchData.EDGE)): _wystan_boat()
	# the end of the old road, when it gives: the slabs part, and her ice runs through them
	if q.mode == "fight" and q.back >= 0: _strain()
	if q.mode == "dying" and q.die < WitchData.DIES.house: _fallen(q.spot)


## A plate of ice, each its own shape.
func _floe(p: Vector2, i: int) -> void:
	var pts := PackedVector2Array()
	for k in 9: pts.append(p + Vector2.from_angle(TAU * k / 9 + i * 1.3) * WitchData.PLATE * (.86 + .16 * sin(i * 3.1 + k * 2.4)))
	var low := PackedVector2Array(Array(pts).map(func(v): return v + Vector2(3, 5)))
	draw_colored_polygon(low, Color(.1, .24, .34, .45))
	draw_colored_polygon(pts, Color("#b9dcec"))
	draw_colored_polygon(PackedVector2Array(Array(pts).map(func(v): return p + (v - p) * .74 - Vector2(2, 3))), Color("#d3ebf5"))
	pts.append(pts[0])
	draw_polyline(pts, Color("#7fa9c0"), 2, true)
	draw_polyline(PackedVector2Array([pts[1].lerp(p, .1), p + Vector2(sin(i * 2.0) * 7, 3), pts[5].lerp(p, .3)]), Color("#96bdd1"), 1.4, true)


## The ice under your feet: it cracks, opens onto the water, and closes again.
func _hole(h: Dictionary) -> void:
	var ring := func(r: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for k in 13: pts.append(h.p + Vector2.from_angle(TAU * k / 13 + h.s) * r * (.9 + .13 * sin(k * 2.7 + h.s * 5)))
		return pts
	if h.t < 0:
		var k: float = 1 + h.t / WitchData.HOLE_WARNS
		for i in 7:
			var u := Vector2.from_angle(TAU * i / 7 + h.s)
			var side := u.orthogonal() * sin(i * 5.1 + h.s) * 13
			draw_polyline(PackedVector2Array([h.p + u * 4, h.p + u * h.r * .5 * k + side, h.p + u * h.r * k]), Color("#2f5f7d"), 2 + 1.6 * k, true)
		draw_arc(h.p, h.r, 0, TAU, 40, Color("#2f5f7d", .35 + .5 * k), 2.5, true)
		return
	var open := smoothstep(0, .16, h.t) * (1 - smoothstep(WitchData.HOLE_STAYS, WitchData.HOLE_STAYS + 1.1, h.t))
	if open <= .08: return
	draw_colored_polygon(ring.call(h.r * open + 5), Color("#e6f5fc"))
	draw_colored_polygon(ring.call(h.r * open), Color("#17384c"))
	draw_colored_polygon(PackedVector2Array(Array(ring.call(h.r * open * .86)).map(func(v): return v + Vector2(3, 5))), Color("#214e66"))
	if open > .3: for i in 5:      # pieces of it, afloat
		var a: float = h.s + i * 1.31
		var c: Vector2 = h.p + Vector2.from_angle(a) * h.r * open * (.34 + .3 * fmod(i * .41, 1.0)) + Vector2(sin(Run.time * .9 + i), cos(Run.time * .7 + i * 2)) * 2.5
		var s := (8.0 + 3 * (i % 3)) * open
		draw_colored_polygon(PackedVector2Array([c + Vector2(-s, -s * .5).rotated(a), c + Vector2(s * .6, -s * .8).rotated(a), c + Vector2(s, s * .4).rotated(a), c + Vector2(-s * .3, s * .8).rotated(a)]), Color("#c7e4f0"))


func _strain() -> void:
	var c := Witch.sq(WitchData.HOLD)
	var k := smoothstep(0, .5, WitchData.BACK - Witch.w.back)
	for i in 9:
		var a := TAU * i / 9 + .4
		var pts := PackedVector2Array([c])
		for j in 4: pts.append(c + Vector2.from_angle(a + sin(i * 3.7 + j * 2.1) * .3) * (24 + 24 * j) * k)
		draw_polyline(pts, Color("#1c2830"), 6 - i % 3, true)
		draw_polyline(pts, BLUE.lerp(WARM, .3 + .7 * clampf(Witch.w.held, 0, 1)), 3, true)
	draw_arc(c, 86, 0, TAU, 40, Color(BLUE, .35 * k), 3, true)
	if Witch.w.held > 0: draw_arc(c, 86, -PI / 2, -PI / 2 + TAU * minf(1, Witch.w.held), 40, WARM, 5, true)


## The stretches she held: whole, going down, or gone.
func _lost() -> void:
	var q := Witch.w
	for i in q.lost.size():
		var g: Array = q.lost[i]
		if not _seen(Sinking.point((g[0] + g[1]) / 2), 1500): continue
		var down: float = 9.0 if Witch._d().sunk else q.fall - i * WitchData.GOES if q.fall >= 0 else -1.0
		var b: Array = q.lost_at[i]
		if down < 0:
			draw_texture_rect(_pic("marsh/stretch-lost%d.webp" % i), Rect2(Vector2(b[0], b[1]) * T, Vector2(b[2], b[3]) * T), false)
			continue
		var many := maxi(2, roundi((g[1] - g[0]) / 44.0))
		for j in many:
			var s := lerpf(g[0], g[1], (j + .5) / many)
			var k := clampf((down - (j * 5 % many) * .13) / 1.6, 0, 1)
			var tone := Color.WHITE.lerp(Color(.24, .37, .40), k)
			tone.a = lerpf(1.0, .42, k)
			_boards(Sinking.point(s) + Vector2(sin(j * 2.7 + i), cos(j * 1.9)) * 20 * k, Sinking.along(s).angle() + sin(j * 4.1 + i) * .36 * k, (g[1] - g[0]) / many + 2, 50 * (1 - .08 * k), tone)
		if down < 2.4: for j in 6: draw_arc(Sinking.point(lerpf(g[0], g[1], fmod(j * .381 + .1, 1.0))) + Vector2(sin(j * 9.1), cos(j * 5.3)) * 44, 8 + down * 26, 0, TAU, 26, Color(.9, .98, 1, .5 * (1 - down / 2.4)), 2.4, true)
		_ends(g)


## The plan on her table, and what she took out of the water on its shelf (the Cartographer's; close by, they are seen from the front).
func _things() -> void:
	var turn := Settle.way(Settle.town_house(WitchData.ZONE, WitchData.HOUSE)).get_rotation()
	for q in [["plan", WitchData.TABLE, .2, .06], ["shelf-full", WitchData.SHELF, .3, 0.0]]:
		var t := Tide.pic(q[0])
		draw_set_transform(Witch.at_home(q[1]), turn + q[3], Vector2.ONE * q[2])
		draw_texture(t, -t.get_size() / 2)
	draw_set_transform(Vector2.ZERO)


## What is left of her house.
func _house() -> void:
	var h := Settle.town_house(WitchData.ZONE, WitchData.HOUSE)
	if not _seen(Vector2(h.x, h.y), 1600): return
	_things()
	if not Witch.burnt(): return
	var k := 1.0
	if Witch.w.mode == "dying": k = smoothstep(WitchData.DIES.house + .9, WitchData.DIES.house + 2.4, Witch.w.die)
	if k <= 0: return
	for r in get_parent().get_node("Settle/Roofs").rects: if r[2].id == WitchData.HOUSE: r[0].self_modulate.a = 1 - k
	draw_set_transform_matrix(Settle.way(h))
	draw_texture_rect(_pic("marsh/burnt-witch.webp"), Rect2(h.x - h.margin, h.y - h.margin, h.w + h.margin * 2, h.h + h.margin * 2), false, Color(1, 1, 1, k))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _wystan_boat() -> void: Tide.punt(self, Witch.sq(WitchData.EDGE), deg_to_rad(WitchData.EDGE[2]))


## Her, down on the ice.
func _fallen(p: Vector2) -> void:
	draw_set_transform(p, .5, Vector2.ONE * Player.SPR * 1.15)
	draw_texture(_pic("people/marsh/halla-down.png"), Vector2(-71, -72))
	draw_set_transform(Vector2.ZERO)
	if Witch.w.die < WitchData.DIES.flame: _lamp(self, p + Vector2(34, 14))


static func _lamp(ci: CanvasItem, p: Vector2) -> void:
	for s in [[8.5, "#16222b"], [6.6, "#5a6a74"], [4.8, "#9fe0ff"], [2.4, "#f4fcff"]]: ci.draw_circle(p, s[0], Color(s[1]), true, -1, true)


## Standing (Enemy draws itself with this): she looks where she looks, and leans on the air when she holds the road.
static func draw_it(e: Enemy) -> void:
	var on := Witch.on()
	var a: float = Witch.w.look if on else -PI / 2
	var back: bool = on and Witch.w.back >= 0
	var pose := "push%d" % (1 + int(Run.time * 1.4) % 3) if back else "walk%d" % (1 + int(Run.time * 4.4) % 3) if e.velocity.length() > 22 else ""
	e.draw_circle(Vector2(4, 6), 23, Color(0, .05, .1, .22))
	e.draw_set_transform(Vector2.ZERO, a + PI / 2, Vector2.ONE * Player.SPR * 1.15)
	var t := _pic("people/marsh/halla%s.png" % ("-" + pose if pose != "" else ""))
	Hits.lay(t, Vector2.ZERO, a + PI / 2, Vector2.ONE * Player.SPR * 1.15, Vector2(71, 72))
	e.draw_texture(t, Vector2(-71, -72), Color.WHITE if e.frozen <= 0 else Color(.7, .9, 1))
	e.draw_set_transform(Vector2.ZERO)
	_lamp(e, Vector2(14, 21).rotated(a))


# ---------------------------------------------------------------- over people, and light

func _draw_over() -> void: pass


func _light(p: Vector2, r: float, c: Color, a: float) -> void: _shine.draw_texture_rect(_soft, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(c, a))


func _draw_glow() -> void:
	if not _here(): return
	var q := Witch.w
	if q.e != null and _seen(q.e.position):
		var lamp: Vector2 = q.e.position + Vector2(14, 21).rotated(q.look)
		_light(lamp, 120, BLUE, .34 + .05 * sin(Run.time * 3))
		if q.back >= 0: _beam(q.e.position + Vector2.from_angle(q.look) * 24, Witch.sq(WitchData.HOLD))
	if q.mode != "dying": return
	var D: Dictionary = WitchData.DIES
	if q.die < D.flame: _light(q.spot + Vector2(34, 14), 120 + 60 * smoothstep(D.two, D.flame, q.die), BLUE, .4 + .4 * smoothstep(D.two, D.flame, q.die))
	elif q.die < D.house:      # it crosses the marsh, with a tail
		for i in 12:
			var u: float = smoothstep(D.flame, D.house, q.die - i * .045)
			_light((q.spot as Vector2).lerp(Witch.at_home([3, 2.5]), u) + Vector2(sin(i * .8 + Run.time * 6), cos(i * 1.1 + Run.time * 5)) * i * 1.6, 90 - i * 5, BLUE.lerp(WARM, .6 if i == 0 else 0.0), .6 - i * .045)
	else: _burning(q.die - D.house, 1 - smoothstep(D.back - 1.2, D.back, q.die))


func _beam(a: Vector2, b: Vector2) -> void:
	var u := (b - a).normalized().orthogonal()
	for j in 4:
		var pts := PackedVector2Array()
		for i in 13: pts.append(a.lerp(b, i / 12.0) + u * sin(i * 1.1 + Run.time * 9 + j * 1.7) * (3 + j * 3) * sin(PI * i / 12.0))
		_shine.draw_polyline(pts, Color(BLUE, .5 - j * .08), 5.0 - j, true)
	_light(b, 130, BLUE, .5 + .1 * sin(Run.time * 11))


## A fire with no heat in it: blue, tall and slow.
func _burning(t: float, k: float) -> void:
	k *= smoothstep(0, .7, t)
	var h := Settle.town_house(WitchData.ZONE, WitchData.HOUSE)
	var way := Settle.way(h)
	_light(way * Vector2(h.x + h.w / 2.0, h.y + h.h / 2.0), 420, BLUE, .5 * k)
	for i in 34:
		var p: Vector2 = way * (Vector2(h.x, h.y) + Vector2(fmod(i * .618, 1.0) * h.w, fmod(i * .377, 1.0) * h.h))
		var s := 26.0 + 20 * fmod(i * .73, 1.0)
		var up := fmod(Run.time * .8 + i * .29, 1.0)
		_light(p + Vector2(sin(Run.time * 2.4 + i) * 7, -up * 60), s * (1.5 - up), BLUE.lerp(WARM, .5 * (1 - up)), .75 * k * (1 - up * .8))


func _draw_says() -> void:
	if not _here() or Run.quiet: return
	var q := Witch.w
	if not q.say.is_empty():
		var at: Vector2 = q.e.position if q.e != null else q.get("spot", Run.P.position)
		TroubleLayer.bubble_on(_words, at + Vector2(0, -58), q.say.text, minf(1, q.say.t * 4) * minf(1, (q.say["for"] - q.say.t) * 3))
	var W := WitchWords
	var s: String = {"witch:talk": W.TALK, "witch:plan": W.SEE_PLAN, "witch:shelf": W.SEE_SHELF, "witch:bed": W.BED, "witch:piles": W.SEE_PILES, "witch:ruin": HomeData.LOOK}.get(Run.talk_to, "")
	if s != "" and q.mode in ["", "calm"]: Look.wtext(_words, Look.BODY, 13, tr(s).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

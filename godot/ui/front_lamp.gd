extends FrontWitch
## The lamp of the lighthouse from close up, at dusk: you light it, and your element is its colour from then on (v0.127). A stand-in.

const MID := Vector2(960, 505)
var _said := ""
var _since := 9.0


func build() -> void:
	what = "lamp"
	_said = BeaconWords.F_WAIT if Beacon.lit() else BeaconWords.F_ALONE if Beacon.gone_abel() else BeaconWords.F_LOOK


func _exit_tree() -> void: Beacon.came_down()


func update(dt: float) -> void:
	_since += dt
	queue_redraw()


func hints() -> Array: return []
func press() -> bool: return false
func conjures() -> bool: return not Beacon.lit()
func target() -> Vector2: return MID
func conjure(el: String) -> String:
	if Beacon.lit(): return BeaconWords.F_WAIT
	Beacon.light(el)
	_since = 0.0
	_said = BeaconWords.COLOUR[el]
	Sound.play("learn")
	return ""


func _draw() -> void:
	var on := Beacon.lit()
	var k := smoothstep(0, 1.6, _since) if on else 0.0
	var c := Color(MagicData.ELEMENTS[Beacon.el()].c).lightened(.25) if on else Color("#8aa0b0")
	# dusk over the sea, through the panes
	for i in 30: draw_rect(Rect2(0, i * 25, SIZE.x, 26), Color("#16213a").lerp(Color("#8a5a62"), pow(i / 30.0, 1.6)))
	draw_rect(Rect2(0, 740, SIZE.x, 460), Color("#14283a"))
	for i in 46:
		var x := fmod(i * 397.0 + sin(t * .5 + i) * 26, SIZE.x)
		var y := 750 + fmod(i * 71.0, 260)
		draw_line(Vector2(x, y), Vector2(x + 40 + (y - 740) * .5, y), Color(.65, .6, .68, .18), 3, true)
	# the beam, that turns past you
	if k > 0:
		var a := t * .5
		for side in 2:
			var u := cos(a + side * PI)
			var far := 1500.0 * u
			var wide := 120 + 420 * absf(sin(a))
			for j in 4: draw_colored_polygon(PackedVector2Array([MID + Vector2(0, -60), MID + Vector2(far + signf(u) * 60, -wide * (1 - j * .2)), MID + Vector2(far + signf(u) * 60, wide * (1 - j * .2)), MID + Vector2(0, 60)]) if absf(far) > 40 else PackedVector2Array([MID + Vector2(-30, 0), MID + Vector2(0, -30), MID + Vector2(30, 0)]), Color(c, .07 * k))
		for j in 8: draw_circle(MID, 620 - j * 62, Color(c, .035 * k), true, -1, true)
	# the frame of the lantern room
	for x: float in [150, 560, 1360, 1770]:
		draw_rect(Rect2(x - 17, 0, 34, 860), Color("#171310"))
		draw_rect(Rect2(x - 11, 0, 10, 860), Color("#4a4038").lerp(c, .3 * k))
	for y: float in [70, 800]: draw_rect(Rect2(0, y, SIZE.x, 26), Color("#231c17"))
	_boards_(Rect2(0, 860, SIZE.x, 340), Color("#4a3524").lerp(c.darkened(.4), .22 * k), 62)
	# its foot
	draw_colored_polygon(PackedVector2Array([Vector2(820, 830), Vector2(1100, 830), Vector2(1150, 950), Vector2(770, 950)]), Color("#1d1712"))
	draw_colored_polygon(PackedVector2Array([Vector2(832, 838), Vector2(1088, 838), Vector2(1130, 938), Vector2(790, 938)]), Color("#8a6428").lerp(c, .15 * k))
	draw_line(Vector2(824, 868), Vector2(1096, 868), Color("#d9a441"), 8, true)
	# the glass: rings of prisms round a bull's eye, taller than wide
	var glass := func(rx: float, ry: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for i in 48: o.append(MID + Vector2(cos(TAU * i / 48) * rx, sin(TAU * i / 48) * ry))
		return o
	draw_colored_polygon(glass.call(262, 352), Color("#1d1712"))
	draw_colored_polygon(glass.call(248, 338), Color("#9a7230"))
	draw_colored_polygon(glass.call(232, 322), Color("#26343c").lerp(c.darkened(.35), .8 * k))
	for i in 6:
		var r := 1 - i * .145
		var ring: PackedVector2Array = glass.call(226 * r, 314 * r)
		ring.append(ring[0])
		draw_polyline(ring, Color("#9fc0cc", .55).lerp(c.lightened(.5), k), 9 - i, true)
		draw_arc(MID, 200 * r, -2.5, -1.5, 14, Color(1, 1, 1, .14 + .3 * k), 5, true)
	if not on:      # (black with six weeks of bad oil)
		for i in 26:
			var b := i * 2.4
			draw_circle(MID + Vector2(cos(b) * (40 + i * 6), sin(b) * (50 + i * 8.5) - 40), 30 + (i % 5) * 9, Color(.05, .04, .04, .17), true, -1, true)
	# the wick, and what burns on it
	draw_rect(Rect2(MID + Vector2(-34, 74), Vector2(68, 60)), Color("#2a1d10"))
	draw_rect(Rect2(MID + Vector2(-28, 78), Vector2(56, 50)), Color("#b98a3a"))
	draw_rect(Rect2(MID + Vector2(-9, 54), Vector2(18, 26)), Color("#e6d8b8") if not on else Color("#4a3a2a"))
	if on:
		var core := Color(MagicData.ELEMENTS[Beacon.el()].c)
		for j in 5:
			var s := (1 - j * .19) * maxf(k, .4)
			var f := PackedVector2Array()
			for i in 16:      # (a drop, its point up)
				var u := sin(TAU * i / 16 + PI / 2)
				f.append(MID + Vector2(cos(TAU * i / 16 + PI / 2) * 46 * s * (.55 + .45 * u) + sin(t * 9 + i * .4) * 2 * (1 - u), 62 - (1 - u) * 78 * s))
			draw_colored_polygon(f, core.lerp(Color.WHITE, j / 4.2))
	_strip(T(_said))

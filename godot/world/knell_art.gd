class_name KnellArt
extends SinkingArt
## How "The drowned bell" looks (v0.128; what happens is in Knell): the bell from above with the casks tied round it, its rope, the
## frames where it can hang, the monks' window, Wystan's boat and the stripe of yours. Stand-ins for the Cartographer's.

const BRONZE := Color("#a87c3c")
const GREEN := Color("#5f9382")
const DARK := Color("#2a1f12")


static func lay(zone: Zone) -> void:
	var v := KnellArt.new()
	v.name = "Knell"
	v.z_index = -1
	zone.add_child(v)


func _ready() -> void:
	_high = _layer(2, _draw_high)
	_words = _layer(8, _draw_prompts)
	_words.visibility_layer = GameWorld.LABELS


func _here() -> bool: return get_parent() == Run.zone and Knell.on() and Run.P != null


func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _high, _words]: n.queue_redraw()


# ---------------------------------------------------------------- the pieces

## The bell seen from above: its lip, its shoulder and the crown with the iron ring; green where the water has been at it.
static func bell(ci: CanvasItem, p: Vector2, r: float, turn: float, clean := false) -> void:
	var green := GREEN.lerp(BRONZE, .75) if clean else GREEN
	ci.draw_circle(p, r + 2.5, DARK, true, -1, true)
	ci.draw_circle(p, r, BRONZE.darkened(.28), true, -1, true)
	ci.draw_arc(p, r * .93, 0, TAU, 48, BRONZE.lightened(.12), r * .09, true)
	for i in 9:      # (verdigris, in runs down its side)
		var a := turn + i * TAU / 9 + sin(i * 7.3) * .25
		ci.draw_line(p + Vector2.from_angle(a) * r * .5, p + Vector2.from_angle(a) * r * (.72 + .16 * sin(i * 3.1)), Color(green, .8), r * (.09 + .05 * sin(i * 5.7)), true)
	ci.draw_circle(p, r * .66, BRONZE.darkened(.05), true, -1, true)
	ci.draw_arc(p, r * .66, 0, TAU, 40, Color(DARK, .6), 1.6, true)
	ci.draw_circle(p, r * .5, BRONZE.lightened(.1).lerp(green, .35), true, -1, true)
	ci.draw_arc(p, r * .78, PI * 1.08, PI * 1.5, 16, Color(1, .93, .7, .5), r * .06, true)
	var u := Vector2.from_angle(turn)
	ci.draw_line(p - u * r * .3, p + u * r * .3, DARK, r * .3, true)
	ci.draw_line(p - u * r * .27, p + u * r * .27, Color("#6a6460"), r * .2, true)
	ci.draw_arc(p, r * .14, 0, TAU, 18, Color("#17110d"), r * .1, true)


## A cask lying down, from above: staves, two hoops and its bung.
static func cask(ci: CanvasItem, p: Vector2, k: float, a: float) -> void:
	var u := Vector2.from_angle(a)
	var v := u.orthogonal()
	var side := func(s: float, more: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 9:
			var x := -1 + i / 4.0
			pts.append(p + (u * x * (21 + more) + v * s * (15.5 - 4.5 * x * x + more)) * k)
		return pts
	for q in [[2.2, DARK], [0.0, Color("#9a6a38")]]:
		var ring: PackedVector2Array = side.call(1.0, q[0])
		var back: PackedVector2Array = side.call(-1.0, q[0])
		back.reverse()
		ring.append_array(back)
		ci.draw_colored_polygon(ring, q[1])
	for s: float in [-.62, -.25, .15, .55]: ci.draw_polyline(side.call(s, 0.0), Color("#6f4a26"), 1.2 * k, true)
	for x: float in [-.62, .62]: ci.draw_line(p + (u * x * 21 + v * 14) * k, p + (u * x * 21 - v * 14) * k, Color("#4a4642"), 3.4 * k, true)
	ci.draw_circle(p - v * 2 * k, 2.4 * k, Color("#4a3018"), true, -1, true)


func _draw() -> void:
	if not _here(): return
	var q := Knell.w
	if q.bell != null and _seen(q.bell.position, 1500): _drowned(q.bell)
	if Knell.end() != "":
		var h: Dictionary = KnellData.HOMES[Knell.end()]
		if _seen(Knell.sq(h.at), 1500): _frame(Knell.sq(h.at), deg_to_rad(h.turn))
	if _seen(Knell.sq(KnellData.WINDOW), 1500): _window()


func _drowned(B: Mate) -> void:
	var q := Knell.w
	var p: Vector2 = B.position
	var up: bool = q.up
	var bob := Vector2(sin(q.t * 1.1), cos(q.t * .8)) * (2.2 if up else 0.0)
	var turn: float = sin(q.t * .45) * (.12 if up else 0.0) + .5
	var under: float = clampf(Tide.level() - Tide.ground(p), 0, .4) if not up else 0.0
	if not up:      # its bed in the mud
		draw_circle(p, 46, Color(.17, .13, .09, .45), true, -1, true)
		draw_circle(p + Vector2(-2, -3), 40, Color(.24, .19, .13, .6), true, -1, true)
	else: draw_circle(p + bob + Vector2(6, 9), 50, Color(0, .05, .1, .28), true, -1, true)
	bell(self, p + bob, 31, turn)
	for i in Knell.casks():
		var a := turn + TAU * i / KnellData.NEED + PI / 4
		var at := p + bob + Vector2.from_angle(a) * 48
		draw_line(p + bob, at, Color("#3a2a18"), 5, true)
		draw_line(p + bob, at, Color("#c4a878"), 3, true)
		cask(self, at, 1.0, a + PI / 2)
	if under > .02: draw_circle(p, 74, Color(.2, .38, .44, minf(.62, under * 2.4)), true, -1, true)
	elif up: draw_arc(p + bob, 72, 0, TAU, 44, Color(.93, .97, .95, .22 + .08 * sin(q.t * 2)), 2, true)


## Two posts and a beam with a little roof, and the bell under it.
func _frame(p: Vector2, a: float) -> void:
	var s: float = Knell.w.t - float(Knell.w.rang)
	var swing := sin(s * 5) * 7 * exp(-s * .8) if s < 6 else 0.0
	draw_set_transform(p + Vector2(8, 12), a)
	draw_rect(Rect2(-64, -26, 128, 52), Color(0, 0, 0, .26))
	draw_set_transform(p, a)
	for x: float in [-60.0, 60.0]:
		draw_rect(Rect2(x - 10, -30, 20, 60), DARK)
		draw_rect(Rect2(x - 8, -28, 16, 56), Color("#7a5230"))
		draw_line(Vector2(x - 3, -26), Vector2(x - 3, 26), Color("#5c3c20"), 1.5, true)
	bell(self, Vector2(0, swing), 29, 0, true)
	draw_rect(Rect2(-72, -7, 144, 14), DARK)
	draw_rect(Rect2(-70, -5, 140, 10), Color("#8f6238"))
	draw_line(Vector2(-68, -2), Vector2(68, -2), Color("#b98a58"), 1.6, true)
	draw_circle(Vector2.ZERO, 6, Color("#4a4642"), true, -1, true)
	draw_set_transform(Vector2.ZERO)


## Bricks in it, or none, and a lamp on the sill; or the books on the grass, tied up to go.
func _window() -> void:
	var p := Knell.sq(KnellData.WINDOW)
	var open := Knell.end() == "hermitage"
	draw_set_transform(p, deg_to_rad(KnellData.WINDOW[2]))
	draw_rect(Rect2(-26, -9, 52, 18), DARK)
	if open:
		draw_rect(Rect2(-24, -7, 48, 14), Color("#f0c470"))
		draw_line(Vector2(0, -7), Vector2(0, 7), DARK, 2.5)
	else:
		draw_rect(Rect2(-24, -7, 48, 14), Color("#c8bca8"))
		for r in 2: for i in 5:
			var x := -24 + i * 10.4 - (5 if r else 0)
			var from := maxf(-24, x)
			draw_rect(Rect2(from, -7 + r * 7.2, minf(24, x + 9.4) - from, 6.2), [Color("#9c5a42"), Color("#a8654a"), Color("#8c4e3a")][(i + r) % 3])
	draw_set_transform(Vector2.ZERO)
	if open:      # the bricks, in a heap below it
		for i in 9: _brick(p + Vector2((i * 17) % 40 - 14, -26 - (i * 23) % 26), i * 1.1)
	elif Knell.end() == "village":
		for i in 5: _books(p + Vector2((i % 3) * 30 - 20, -34 - (i / 3) * 30 - (i % 2) * 6), i)


func _brick(p: Vector2, a: float) -> void:
	draw_set_transform(p, a)
	draw_rect(Rect2(-7, -4, 14, 8), DARK)
	draw_rect(Rect2(-6, -3, 12, 6), Color("#a8654a"))
	draw_set_transform(Vector2.ZERO)


func _books(p: Vector2, i: int) -> void:
	draw_set_transform(p, i * .7)
	draw_rect(Rect2(-11 + 3, -13 + 4, 22, 26), Color(0, 0, 0, .25))
	draw_rect(Rect2(-12, -14, 24, 28), DARK)
	draw_rect(Rect2(-10.5, -12.5, 21, 25), [Color("#6a3a34"), Color("#3c5468"), Color("#5a6a3c"), Color("#7a5c30"), Color("#54406a")][i])
	draw_line(Vector2(-11, 0), Vector2(11, 0), Color("#d8c59a"), 2, true)
	draw_line(Vector2(0, -13), Vector2(0, 13), Color("#d8c59a"), 2, true)
	draw_set_transform(Vector2.ZERO)


## Over the water: the rope, Wystan in his boat, the stripe of yours and the sound of it.
func _draw_high() -> void:
	if not _here(): return
	var q := Knell.w
	if q.tow and Tide.aboard():
		var b: Dictionary = Tide.w.boats[Tide.w.on]
		var from: Vector2 = b.p - Vector2.from_angle(b.ang) * 56
		var to: Vector2 = q.bell.position
		var slack := clampf(1 - from.distance_to(to) / KnellData.ROPE, 0, 1) * 40
		var pts := PackedVector2Array()
		for i in 13:
			var u := i / 12.0
			pts.append(from.lerp(to, u) + Vector2(0, sin(u * PI) * slack))
		_high.draw_polyline(pts, Color("#3a2a18"), 5, true)
		_high.draw_polyline(pts, Color("#d2b888"), 2.8, true)
	if not q.wys.is_empty():
		var t: Texture2D = preload("res://assets/quests/rowboat.png")
		var k := 122.0 / t.get_height()
		_high.draw_set_transform(q.wys.p + Vector2(5, 7), q.wys.ang + PI / 2, Vector2.ONE * k)
		_high.draw_texture(t, -t.get_size() / 2, Color(0, .05, .1, .28))
		_high.draw_set_transform(q.wys.p, q.wys.ang + PI / 2, Vector2.ONE * k)
		_high.draw_texture(t, -t.get_size() / 2)
		var m := Mate.pic("wystan", "pole1" if fmod(q.t, 1.6) < .8 or q.wys.st == "talks" else "pole2")
		_high.draw_set_transform(q.wys.p, q.wys.ang + PI / 2, Vector2.ONE * 48 / 70)
		_high.draw_texture(m, -Vector2(71, 72))
		_high.draw_set_transform(Vector2.ZERO)
	var s: float = q.t - q.rang
	if s < 1.8:
		var at: Vector2 = q.bell.position if q.bell != null else Knell.sq(KnellData.HOMES[q.home].at) if q.home != "" else Vector2.INF
		if at != Vector2.INF and _seen(at, 1500):
			for r in 3:
				var x := s * 1.1 - r * .22
				if x > 0 and x < 1.4: _high.draw_arc(at, 40 + x * 190, 0, TAU, 56, Color(.98, .88, .58, .42 * (1 - x / 1.4)), 2.6, true)


## (Tide) The stripe along yours, in the colour of your first element.
static func stripe(ci: CanvasItem, p: Vector2, a: float) -> void:
	var c := Color(MagicData.ELEMENTS[Save.d.first].c)
	ci.draw_set_transform(p, a)
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 13:
			var x := -46 + i * 7.8
			pts.append(Vector2(x, s * 19.5 * sqrt(maxf(0, 1 - pow(maxf(0, x + 12) / 66, 2))) * (1.0 if x > -34 else .9)))
		ci.draw_polyline(pts, DARK, 6, true)
		ci.draw_polyline(pts, c, 3.8, true)
	ci.draw_set_transform(Vector2.ZERO)


func _draw_prompts() -> void:
	if not _here() or Run.quiet or not Run.talk_to.begins_with("knell:"): return
	var W := KnellWords
	var s: String = {"look": W.P_LOOK, "rope": W.P_ROPE, "loose": W.P_LOOSE, "hermitage": W.P_HERMITAGE, "village": W.P_VILLAGE}.get(Run.talk_to.substr(6), "")
	if s != "": Look.wtext(_words, Look.BODY, 14, tr(s).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, -62 if Tide.aboard() else 50), Color("#ffd76a"))

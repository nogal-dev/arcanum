class_name FrontLedger
extends FrontScene
## Osanna's book, open on her desk (v0.111, docs/capital-silencio.md): three spreads to read. What the water costs and who
## closed; what each workshop takes, and all who signed; and the red column, what is missing each morning. Drawn by code,
## as a stand-in (the final art comes with the other front views'). Words in HushWords.

const INK := Color("#33251c")
const FADED := Color("#7a6248")
const RED := Color("#a8261c")
const LEFT := Rect2(290, 210, 640, 760)
const RIGHT := Rect2(990, 210, 640, 760)
const SHARES := {"bell": 22, "glass": 9, "tiles": 14, "wire": 11, "loom": 5, "knives": 7}
## Night, what comes in, what goes out; what is missing is the rest.
const NIGHTS := [[1, 71, 68], [2, 73, 68], [3, 75, 68], [4, 79, 68], [5, 84, 68], [6, 91, 68], [7, 101, 68], [8, 114, 68]]
## Twelve hands signed: each a scrawl of its own, [x, y, how long, how tall, slant, letters].
const HANDS := [[0, 0, 150, 20, -.1, 9], [205, -6, 120, 26, .06, 6], [395, 4, 170, 15, -.04, 11], [20, 58, 110, 17, .1, 7], [180, 62, 160, 24, -.12, 8], [400, 56, 130, 19, .03, 6],
	[-6, 116, 170, 15, .02, 12], [220, 120, 100, 28, -.05, 5], [390, 112, 150, 18, .08, 9], [30, 172, 130, 22, -.08, 7], [215, 176, 170, 14, .04, 12], [430, 170, 90, 25, -.1, 4]]

var page := 0
var _turn := 1.0     # 0 to 1, a page going over
var _light: GradientTexture2D


func build() -> void:
	_light = GradientTexture2D.new()
	_light.fill = GradientTexture2D.FILL_RADIAL
	_light.fill_from = Vector2(.5, .5)
	_light.fill_to = Vector2(1, .5)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0, .4, 1])
	g.colors = PackedColorArray([Color(1, .82, .5, .55), Color(1, .7, .35, .22), Color(1, .6, .2, 0)])
	_light.gradient = g


func update(dt: float) -> void:
	_turn = minf(1, _turn + dt / .4)
	queue_redraw()


func hints() -> Array: return [["interact", HushWords.TURN_PAGE if page < HushWords.PAGES - 1 else HushWords.TURN_BACK]]


func press() -> bool:
	if _turn < 1: return true
	page = (page + 1) % HushWords.PAGES
	_turn = 0.0
	Sound.play("page")
	if page == HushWords.PAGES - 1 and not Hush._d().read:
		Hush._d().read = true
		Save.save()
	return true


func _exit_tree() -> void: Hush.heard_out()


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	_desk()
	_book()
	var a := smoothstep(.35, 1, _turn)
	match page:
		0: _prices(a)
		1: _shares(a)
		2: _nights(a)
	# the page going over: a sheet that narrows to the spine and opens on the other side
	if _turn < 1:
		var k := cos(_turn * PI)
		var x := 960 + (RIGHT.end.x + 24 - 960) * k
		var top := 172.0 - 46 * sin(_turn * PI)
		var sheet := PackedVector2Array([Vector2(960, 172), Vector2(x, top), Vector2(x, 1000 - 30 * sin(_turn * PI)), Vector2(960, 1008)])
		draw_colored_polygon(sheet, Color("#e6d8b6").darkened(.12 * sin(_turn * PI)))
		sheet.append(sheet[0])
		draw_polyline(sheet, Color("#5b452f"), 3.0, true)
	draw_texture_rect(_light, Rect2(1180, -160, 1100, 1000), false)


func _desk() -> void:
	draw_rect(Rect2(-200, -200, 2320, 1600), Color("#4a301c"))
	for i in 9:
		var y := -100.0 + i * 160
		draw_rect(Rect2(-200, y, 2320, 156), Color("#6b4527").darkened(.07 * ((i * 5) % 4)))
		for j in 7:
			var pts := PackedVector2Array()
			for s in 25: pts.append(Vector2(-200 + s * 97, y + 14 + j * 20 + 5 * sin(s * .7 + j * 2.1 + i)))
			draw_polyline(pts, Color(.2, .11, .05, .16), 2.0, true)
	# a candle, a pen, and rings where cups have stood
	for q in [[1770, 260], [170, 930]]: draw_arc(Vector2(q[0], q[1]), 62, .4, 5.6, 48, Color(.16, .08, .03, .35), 7.0, true)
	var c := Vector2(1738, 330)
	draw_circle(c + Vector2(8, 12), 66, Color(0, 0, 0, .3))
	draw_circle(c, 64, Color("#241a14"))
	draw_circle(c, 59, Color("#a6824a"))
	draw_circle(c, 40, Color("#241a14"))
	draw_circle(c, 36, Color("#efe4c6"))
	draw_circle(c, 12 + 1.5 * sin(t * 9), Color("#ffb347"))
	draw_circle(c, 6, Color("#fff4cf"))
	var a := Vector2(120, 300)
	var b := Vector2(214, 660)
	draw_line(a + Vector2(8, 10), b + Vector2(8, 10), Color(0, 0, 0, .3), 12.0, true)
	draw_line(a, b, Color("#241a14"), 12.0, true)
	draw_line(a, b, Color("#d8cfc0"), 7.0, true)
	var along := (b - a).normalized()
	for side in [-1.0, 1.0]:
		var vane := PackedVector2Array([a - along * 26])
		for i in 13:
			var wide := (30.0 if side > 0 else 21.0) * sin(PI * (i + 2.0) / 17.0) + (5 if i in [4, 9] else 0)
			vane.append(a.lerp(b, i / 20.0) + along.orthogonal() * wide * side)
		vane.append(a.lerp(b, .66))
		draw_colored_polygon(vane, Color("#efe8da") if side > 0 else Color("#cfc6b6"))
		vane.append(vane[0])
		draw_polyline(vane, Color("#241a14"), 3.0, true)
		for i in 12: draw_line(a.lerp(b, i / 20.0 + .03), a.lerp(b, i / 20.0) + along.orthogonal() * 20 * side * sin(PI * (i + 2.0) / 17.0), Color(.35, .28, .22, .3), 1.6, true)
	draw_line(a - along * 26, b, Color("#8a7a66"), 3.4, true)


func _book() -> void:
	draw_rect(Rect2(232, 160, 1476, 884), Color(0, 0, 0, .32))
	draw_rect(Rect2(216, 142, 1488, 890), Color("#1f1712"))
	draw_rect(Rect2(222, 148, 1476, 878), Color("#5a3a22"))
	for i in 5:       # the thickness of its pages
		draw_rect(Rect2(240 + i * 4, 162 + i * 2, 1440 - i * 8, 852 - i * 3), Color("#cbb98f").darkened(.05 * (4 - i)))
	draw_rect(Rect2(262, 172, 698, 836), Color("#eee2c4"))
	draw_rect(Rect2(960, 172, 698, 836), Color("#f0e5c9"))
	for s in 14:
		draw_rect(Rect2(960 - 6 * (s + 1), 172, 6, 836), Color(.3, .2, .1, .16 * (1 - s / 14.0)))
		draw_rect(Rect2(960 + 6 * s, 172, 6, 836), Color(.3, .2, .1, .16 * (1 - s / 14.0)))
	# damp has got at its corners: stains one over another, darker at the edge of the page
	for q in [[262, 1008, 170, 110], [1658, 172, 130, 84], [1658, 1008, 210, 150], [262, 172, 90, 60]]:
		for k in 5:
			var pts := PackedVector2Array()
			for i in 40:
				var u := Vector2.from_angle(i * TAU / 40)
				pts.append((Vector2(q[0], q[1]) + Vector2(u.x * q[2], u.y * q[3]) * (1 - .17 * k) * (1 + .10 * sin(i * .94 + q[0]) + .05 * sin(i * 2.2 + k))).clamp(Vector2(262, 172), Vector2(1658, 1008)))
			if Geometry2D.triangulate_polygon(pts).size() > 0: draw_colored_polygon(pts, Color(.42, .30, .13, .045))
	draw_rect(Rect2(262, 172, 1396, 836), Color("#4b3725"), false, 3.0)


func _write(s: String, p: Vector2, size: int, c: Color, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	draw_string(font if font != null else Look.BODY_ITALIC, p, s, align, width, size, c)


## As big as fits in so much room.
func _fit(s: String, p: Vector2, size: int, width: float, c: Color, font: Font = null) -> void:
	var f := font if font != null else Look.BODY_ITALIC
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_write(s, p, size if w <= width else floori(size * width / w), c, f)


## A line drawn by hand: it doesn't quite keep straight.
func _stroke(a: Vector2, b: Vector2, c: Color, w := 3.0) -> void:
	var pts := PackedVector2Array()
	var n := (b - a).normalized().orthogonal()
	var k := clampf(a.distance_to(b) / 260.0, .12, 1)
	for i in 13: pts.append(a.lerp(b, i / 12.0) + n * k * (1.8 * sin(i * 1.7 + a.x) + sin(i * .6 + a.y)))
	draw_polyline(pts, c, w, true)


func _prices(a: float) -> void:
	var ink := Color(INK, a)
	var x := LEFT.position.x + 30
	_fit(T(HushWords.BOOK_PRICE), Vector2(x, 292), 40, 570, ink)
	_stroke(Vector2(x, 316), Vector2(x + 560, 314), ink)
	for i in 3:
		var y := 430.0 + i * 150
		var l: Array = HushWords.BOOK_PRICES[i]
		_write(T(l[0]), Vector2(x, y), 46, ink)
		_write(T(l[1]), Vector2(x + 330, y), 46, ink)
		for k in [2, 3, 5][i]:                      # in coins, for those who don't read
			var p := Vector2(x + 26 + k * 50, y + 50)
			draw_circle(p, 19, Color(INK, a))
			draw_circle(p, 16.5, Color(Color("#b06a34"), a))
			draw_arc(p, 11, 0, TAU, 24, Color(Color("#e0a060"), a), 2.0, true)
		if i < 2: _stroke(Vector2(x + 320, y + 12 - 26), Vector2(x + 520, y - 18), Color(INK, a), 4.0)
	x = RIGHT.position.x + 40
	var lines := HushWords.BOOK_GONE.map(T)
	for i in lines.size():
		var y := 330.0 + i * 130
		_fit(lines[i], Vector2(x, y), 42, 560, ink)
		if i < 2: _stroke(Vector2(x - 8, y - 8), Vector2(x + minf(560, Look.BODY_ITALIC.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x) + 10, y - 16), Color(INK, a), 4.0)
	_fit(T(HushWords.BOOK_NEVER), Vector2(x, 800), 62, 540, Color(RED, a), Look.BODY_BOLD)
	_stroke(Vector2(x, 822), Vector2(x + 430, 818), Color(RED, a), 5.0)
	_stroke(Vector2(x + 6, 836), Vector2(x + 400, 833), Color(RED, a), 4.0)


func _shares(a: float) -> void:
	var ink := Color(INK, a)
	var x := LEFT.position.x + 20
	_fit(T(HushWords.BOOK_SHARE), Vector2(x, 282), 36, 590, ink)
	_stroke(Vector2(x, 304), Vector2(x + 590, 302), ink)
	var i := 0
	for id in SHARES:
		var y := 366.0 + i * 100
		HushMarks.draw(self, id, Vector2(x + 34, y + 12), 58, ink)
		_fit(T(HushWords.BOOK_NAMES[id]), Vector2(x + 86, y + 6), 36, 250, ink)
		var n: int = SHARES[id]
		for k in n:                                  # tallied, in fives
			var g := k / 5
			var p := Vector2(x + 92 + g * 62 + (k % 5) * 11, y + 20)
			if k % 5 == 4: _stroke(p + Vector2(-46, 24), p + Vector2(-2, 2), ink, 2.6)
			else: _stroke(p, p + Vector2(-2, 26), ink, 2.6)
		_write(str(n), Vector2(x + 470, y + 22), 48, ink, Look.BODY_BOLD, HORIZONTAL_ALIGNMENT_RIGHT, 100)
		i += 1
	x = RIGHT.position.x + 34
	_fit(T(HushWords.BOOK_SIGN), Vector2(x, 330), 36, 580, ink)
	_stroke(Vector2(x, 356), Vector2(x + 570, 353), ink)
	for q in HANDS: _sign(Vector2(x + 14, 470) + Vector2(q[0], q[1] * 2.0), q, a)


## A signature: loops of its own, and a flourish.
func _sign(p: Vector2, q: Array, a: float) -> void:
	var pts := PackedVector2Array()
	var seed := float(q[0]) * .13 + float(q[1]) * .31
	var n := int(q[5]) * 12
	for i in n + 1:
		var u := i / float(n)
		var h := float(q[3]) * (.55 + .45 * sin(seed + floorf(u * q[5]) * 2.3)) * (1.7 if u < .14 else 1.0)
		var ph := u * int(q[5]) * TAU
		pts.append(p + Vector2(u * q[2] + 7 * cos(ph), -h * .5 * sin(ph) + q[4] * u * q[2]))
	pts.append(pts[-1] + Vector2(24, -14))
	pts.append(p + Vector2(q[2] * .3, 26 + q[4] * 40))
	draw_polyline(pts, Color([INK, Color("#2d3a63"), INK, Color("#4a3320")][int(seed * 7) % 4], a), 2.8, true)


func _nights(a: float) -> void:
	var ink := Color(INK, a)
	var x := LEFT.position.x + 14
	var cols := [[HushWords.BOOK_NIGHT, 0.0, 120.0], [HushWords.BOOK_IN, 130.0, 150.0], [HushWords.BOOK_OUT, 290.0, 150.0], [HushWords.BOOK_LOST, 452.0, 160.0]]
	for i in 4:
		var c: Array = cols[i]
		var f: Font = Look.BODY_BOLD
		var s := T(c[0])
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
		var z := 34 if w <= c[2] else floori(34 * c[2] / w)
		_write(s, Vector2(x + c[1], 278), z, Color(RED if i == 3 else INK, a), f, HORIZONTAL_ALIGNMENT_CENTER, c[2])
	_stroke(Vector2(x, 300), Vector2(x + 612, 298), ink)
	for i in 3: _stroke(Vector2(x + [125, 285, 446][i], 240), Vector2(x + [125, 285, 446][i], 950), Color(FADED, .6 * a), 2.0)
	for i in NIGHTS.size():
		var y := 362.0 + i * 80
		var r: Array = NIGHTS[i]
		var v := [r[0], r[1], r[2], r[1] - r[2]]
		for k in 4: _write(str(v[k]), Vector2(x + cols[k][1], y), 46 + (i * 3 if k == 3 else 0), Color(RED if k == 3 else INK, a), Look.BODY_BOLD if k == 3 else Look.BODY_ITALIC, HORIZONTAL_ALIGNMENT_CENTER, cols[k][2])
	# and in water, on the other page: a bucket that empties faster each night
	x = RIGHT.position.x + 40
	for i in NIGHTS.size():
		var lost: float = NIGHTS[i][1] - NIGHTS[i][2]
		var p := Vector2(x + 14 + i * 70, 640)
		var h := 8.0 + lost * 7.2
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -h), p + Vector2(46, -h - 4), p + Vector2(46, 0), p]), Color(RED, .62 * a))
		_stroke(p + Vector2(0, -h), p + Vector2(46, -h - 4), Color(RED, a), 3.0)
	_stroke(Vector2(x, 644), Vector2(x + 574, 642), ink)
	_fit(T(HushWords.BOOK_WHY), Vector2(x, 730), 40, 560, ink)
	_stroke(Vector2(x - 4, 720), Vector2(x + minf(560, Look.BODY_ITALIC.get_string_size(T(HushWords.BOOK_WHY), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x) + 6, 714), ink, 3.4)
	_fit(T(HushWords.BOOK_MORE), Vector2(x, 800), 40, 560, Color(RED, a))
	# your own words, under it
	var b := smoothstep(.8, 1.8, t if _turn >= 1 else 0.0)
	draw_multiline_string(Look.BODY_ITALIC, Vector2(x, 892), T(HushWords.BOOK_MINE), HORIZONTAL_ALIGNMENT_LEFT, 566, 34, 3, Color(Color("#6a43a8"), a * b))

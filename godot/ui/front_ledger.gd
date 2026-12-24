class_name FrontLedger
extends FrontScene
## Osanna's book, open on her desk (v0.111, docs/capital-silencio.md): three spreads to read. What the water costs and who
## closed; what each workshop takes, and all who signed; and the red column, what is missing each morning. The desk, the
## book, the leaf and the candle are the Cartographer's (tools/front/ledger.cjs); what is written is ours, words in HushWords.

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

## Where the pages meet, and the middle of their height; the candle's wick.
const SPINE := 960.0
const MID := 592.0
const WICK := Vector2(180, 113)
## How long a leaf takes to go over.
const TURN := .55

var page := 0
var _from := 0
var _turn := 1.0     # 0 to 1, a leaf going over
var _mine := 0.0     # and what you write under it all
var _shine: TextureRect
var _dark: GradientTexture2D


func lit() -> bool: return true


func build() -> void:
	_shine = TextureRect.new()                        # (what a candle does is add)
	_shine.texture = _glow([0, .1, .42, 1], [Color(1, .72, .34, .3), Color(1, .66, .3, .24), Color(1, .6, .26, .10), Color(1, .5, .2, 0)])
	_shine.material = CanvasItemMaterial.new()
	(_shine.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_shine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shine.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_shine)
	_dark = _glow([0, .34, 1], [Color(.06, .03, .08, 0), Color(.06, .03, .08, .06), Color(.05, .03, .09, .66)])


func _glow(at: Array, cols: Array) -> GradientTexture2D:
	var q := GradientTexture2D.new()
	q.width = 256
	q.height = 256
	q.fill = GradientTexture2D.FILL_RADIAL
	q.fill_from = Vector2(.5, .5)
	q.fill_to = Vector2(1, .5)
	q.gradient = Gradient.new()
	q.gradient.offsets = PackedFloat32Array(at)
	q.gradient.colors = PackedColorArray(cols)
	return q


func update(dt: float) -> void:
	_turn = minf(1, _turn + dt / TURN)
	if page == HushWords.PAGES - 1 and _turn >= 1: _mine = minf(1, _mine + dt / 1.1)
	queue_redraw()


func hints() -> Array: return [["interact", HushWords.TURN_PAGE if page < HushWords.PAGES - 1 else HushWords.TURN_BACK]]


func press() -> bool:
	if _turn < 1: return true
	_from = page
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
	for part in ["table", "book"]: _lay("ledger-" + part)
	var back := page < _from                          # (from the last to the first the leaves go the other way)
	var lo := mini(page, _from) if _turn < 1 else page
	var hi := maxi(page, _from) if _turn < 1 else page
	var s := smoothstep(0, 1, 1 - _turn if back else _turn)
	_left(lo)
	_right(hi)
	if _turn < 1:
		# the leaf: its near side has the page you leave, its far side the one you come to
		var k := cos(s * PI)
		var up := sin(s * PI)
		var outer := SPINE + (1676 - SPINE) * k
		var side := signf(k)
		var far := clampf(outer + side * 190 * up, 262, 1658)      # its shade on the page it goes over
		var deep := Color(.16, .08, .04, .34)
		if absf(far - outer) > 2: draw_polygon(PackedVector2Array([Vector2(outer, 178), Vector2(far, 178), Vector2(far, 1003), Vector2(outer, 1003)]), PackedColorArray([deep, Color(deep, 0), Color(deep, 0), deep]))
		_leaf(k, up)
		draw_set_transform_matrix(Transform2D(Vector2(absf(k), 0), Vector2(0, 1 + .02 * up), Vector2(SPINE * (1 - absf(k)), -MID * .02 * up)))
		if k > 0: _right(lo)
		else: _left(hi)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	_lay("ledger-props")
	var f := .5 + .5 * sin(t * 9.0) * sin(t * 5.3 + 1)
	draw_texture_rect(_dark, Rect2(WICK - Vector2(2150, 2150), Vector2(4300, 4300)), false)
	var r := 1160.0 + 30 * f
	_shine.position = WICK - Vector2(r, r)
	_shine.size = Vector2(r, r) * 2
	_shine.modulate.a = .86 + .14 * f
	# the flame leans and stretches from its wick
	var q := place("ledger-flame")
	draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(.10 * sin(t * 3.1) + .05 * sin(t * 7.7), 1.04 + .10 * f), WICK))
	draw_texture_rect(tex("ledger-flame"), Rect2(q.position - WICK, q.size), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _lay(part: String) -> void: draw_texture_rect(tex(part), place(part), false)


## The leaf at an angle: narrower, and its edge a little nearer to you. k: 1 flat on the right, -1 flat on the left.
func _leaf(k: float, up: float) -> void:
	var part := "ledger-leaf-right" if k > 0 else "ledger-leaf-left"
	var r := place(part)
	var shade := Color.WHITE.darkened(.20 * up if k > 0 else .10 * up)
	const N := 10
	for i in N:
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		for c in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 1]]:
			var u: float = c[0] / float(N)
			var x := r.position.x + r.size.x * u
			var y: float = r.position.y + r.size.y * c[1]
			var out := absf(x - SPINE) / 716.0
			pts.append(Vector2(SPINE + (x - SPINE) * absf(k), MID + (y - MID) * (1 + .055 * up * out)))
			uvs.append(Vector2(u, c[1]))
		draw_primitive(PackedVector2Array([pts[0], pts[1], pts[2]]), PackedColorArray([shade, shade, shade]), PackedVector2Array([uvs[0], uvs[1], uvs[2]]), tex(part))
		draw_primitive(PackedVector2Array([pts[0], pts[2], pts[3]]), PackedColorArray([shade, shade, shade]), PackedVector2Array([uvs[0], uvs[2], uvs[3]]), tex(part))


func _left(n: int) -> void: [_prices, _shares, _nights][n].call()
func _right(n: int) -> void: [_gone, _signed, _why][n].call()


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


func _prices() -> void:
	var ink := INK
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
			draw_circle(p, 19, INK)
			draw_circle(p, 16.5, Color("#b06a34"))
			draw_arc(p, 11, 0, TAU, 24, Color("#e0a060"), 2.0, true)
		if i < 2: _stroke(Vector2(x + 320, y + 12 - 26), Vector2(x + 520, y - 18), INK, 4.0)


func _gone() -> void:
	var ink := INK
	var x := RIGHT.position.x + 40
	var lines := HushWords.BOOK_GONE.map(T)
	for i in lines.size():
		var y := 330.0 + i * 130
		_fit(lines[i], Vector2(x, y), 42, 560, ink)
		if i < 2: _stroke(Vector2(x - 8, y - 8), Vector2(x + minf(560, Look.BODY_ITALIC.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x) + 10, y - 16), INK, 4.0)
	_fit(T(HushWords.BOOK_NEVER), Vector2(x, 800), 62, 540, RED, Look.BODY_BOLD)
	_stroke(Vector2(x, 822), Vector2(x + 430, 818), RED, 5.0)
	_stroke(Vector2(x + 6, 836), Vector2(x + 400, 833), RED, 4.0)


func _shares() -> void:
	var ink := INK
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


func _signed() -> void:
	var ink := INK
	var x := RIGHT.position.x + 34
	_fit(T(HushWords.BOOK_SIGN), Vector2(x, 330), 36, 580, ink)
	_stroke(Vector2(x, 356), Vector2(x + 570, 353), ink)
	for q in HANDS: _sign(Vector2(x + 14, 470) + Vector2(q[0], q[1] * 2.0), q)


## A signature: loops of its own, and a flourish.
func _sign(p: Vector2, q: Array) -> void:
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
	draw_polyline(pts, [INK, Color("#2d3a63"), INK, Color("#4a3320")][int(seed * 7) % 4], 2.8, true)


func _nights() -> void:
	var ink := INK
	var x := LEFT.position.x + 14
	var cols := [[HushWords.BOOK_NIGHT, 0.0, 120.0], [HushWords.BOOK_IN, 130.0, 150.0], [HushWords.BOOK_OUT, 290.0, 150.0], [HushWords.BOOK_LOST, 452.0, 160.0]]
	for i in 4:
		var c: Array = cols[i]
		var f: Font = Look.BODY_BOLD
		var s := T(c[0])
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
		var z := 34 if w <= c[2] else floori(34 * c[2] / w)
		_write(s, Vector2(x + c[1], 278), z, RED if i == 3 else INK, f, HORIZONTAL_ALIGNMENT_CENTER, c[2])
	_stroke(Vector2(x, 300), Vector2(x + 612, 298), ink)
	for i in 3: _stroke(Vector2(x + [125, 285, 446][i], 240), Vector2(x + [125, 285, 446][i], 950), Color(FADED, .6), 2.0)
	for i in NIGHTS.size():
		var y := 362.0 + i * 80
		var r: Array = NIGHTS[i]
		var v := [r[0], r[1], r[2], r[1] - r[2]]
		for k in 4: _write(str(v[k]), Vector2(x + cols[k][1], y), 46 + (i * 3 if k == 3 else 0), RED if k == 3 else INK, Look.BODY_BOLD if k == 3 else Look.BODY_ITALIC, HORIZONTAL_ALIGNMENT_CENTER, cols[k][2])


## And in water, on the other page: a bucket that empties faster each night.
func _why() -> void:
	var ink := INK
	var x := RIGHT.position.x + 40
	for i in NIGHTS.size():
		var lost: float = NIGHTS[i][1] - NIGHTS[i][2]
		var p := Vector2(x + 14 + i * 70, 640)
		var h := 8.0 + lost * 7.2
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -h), p + Vector2(46, -h - 4), p + Vector2(46, 0), p]), Color(RED, .62))
		_stroke(p + Vector2(0, -h), p + Vector2(46, -h - 4), RED, 3.0)
	_stroke(Vector2(x, 644), Vector2(x + 574, 642), ink)
	_fit(T(HushWords.BOOK_WHY), Vector2(x, 730), 40, 560, ink)
	_stroke(Vector2(x - 4, 720), Vector2(x + minf(560, Look.BODY_ITALIC.get_string_size(T(HushWords.BOOK_WHY), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x) + 6, 714), ink, 3.4)
	_fit(T(HushWords.BOOK_MORE), Vector2(x, 800), 40, 560, RED)
	# your own words, under it
	draw_multiline_string(Look.BODY_ITALIC, Vector2(x, 892), T(HushWords.BOOK_MINE), HORIZONTAL_ALIGNMENT_LEFT, 566, 34, 3, Color(Color("#5d3a9c"), smoothstep(0, 1, _mine)))

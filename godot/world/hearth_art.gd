class_name HearthArt
## How the campfire, what comes with it and the lights look (v0.199), in the Cartographer's drawings (assets/hearth, by tools/carto/hearth.cjs).
## What has a shape is a strip of frames; fire, sparks, breeze, the will-o'-wisp and the earth the wall breaks are painted here, so they never
## repeat. Measures are the drawings': squares from the middle of the thing, seconds since it began. Nothing here decides anything.

const S := 48.0                # a square, in units
const PX := 96.0               # and in the pictures
const INK := Color("#15100c")
const FLAME := [[Color("#a82c14"), 1.0], [Color("#f0662a"), .84], [Color("#ffab2b"), .6], [Color("#fff0b0"), .33]]
const EARTH := [Color("#6b5434"), Color("#4c3b26"), Color("#7d6440"), Color("#5d4a30")]
const DUST := [Color("#c9b08c"), Color("#b89f78")]
## The wall: how far its middle is from the fire, half its thickness, which drawing each piece is, and its times.
const WR := 89.0 / 48.0
const ORDER := [0, 3, 1, 4, 2, 0, 3, 2, 4, 1, 3, 0, 2, 4, 1]
const LAG := .62               # the last piece starts this long after the first
const RISE := .45              # and each takes this long
const SINK := .5
## Where the water is: by itself, and when it comes out of the wall.
const SPRING := 1.444
const FOUNT := WR - .262 - .25
const CAPS := [[[0, 0, .17], [.23, .09, .115], [-.18, .15, .125], [-.06, -.24, .1], [.19, -.17, .07], [.07, .26, .065]],
	[[-.1, .02, .16], [.14, -.1, .135], [.12, .17, .1], [-.15, -.21, .08], [.3, .05, .06], [-.28, .13, .065]],
	[[.05, -.06, .18], [-.2, -.02, .11], [-.06, .2, .12], [.22, .14, .085], [-.21, -.2, .06]],
	[[-.17, -.1, .13], [.06, .03, .15], [.24, -.13, .1], [-.05, -.27, .075], [-.14, .17, .09], [.2, .21, .07], [.02, .29, .05]]]

static var _tex := {}
static var _info := {}
static var _glow: GradientTexture2D
static var _wall := {}             # the earth and the shade of a wall that is up

# the mesh being put together, in units from _o
static var _o := Vector2.ZERO
static var _p := PackedVector2Array()
static var _c := PackedColorArray()
static var _i := PackedInt32Array()


# ---------------------------------------------------------------- numbers

static func rnd(n: float) -> float: return fposmod(sin(n * 127.1 + 311.7) * 43758.5453, 1.0)
static func seg(t: float, a: float, b: float) -> float: return clampf((t - a) / (b - a), 0, 1)
static func eo(x: float) -> float: return 1 - pow(1 - x, 3)
static func ei(x: float) -> float: return x * x * x
static func eio(x: float) -> float: return 2 * x * x if x < .5 else 1 - 2 * (1 - x) * (1 - x)
static func lens(x: float) -> float: return maxf(0, sin(PI * x))
## A smooth wander between -1 and 1.
static func no(x: float) -> float:
	var i := floorf(x)
	var f := x - i
	return lerpf(rnd(i), rnd(i + 1), f * f * (3 - 2 * f)) * 2 - 1


# ---------------------------------------------------------------- pictures

static func pic(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://assets/hearth/%s.png" % n)
	return _tex[n]


static func info(n: String) -> Dictionary:
	if _info.is_empty(): _info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/hearth/pieces.json"))
	return _info[n]


static func secs(n: String) -> float: return float(info(n).n) / float(info(n).fps)


## The frame of a strip at t; before it begins, nothing; once over, its last one.
static func strip(ci: CanvasItem, n: String, t: float, p: Vector2, turn := 0.0, k := 1.0, col := Color.WHITE) -> void:
	if t < 0 or col.a <= 0: return
	_cell(ci, n, mini(int(t * float(info(n).fps)), int(info(n).n) - 1), p, turn, k, col)


## One that runs for ever, from its tenth frame: that is where the one before it leaves it.
static func roll(ci: CanvasItem, n: String, t: float, p: Vector2, turn := 0.0) -> void:
	_cell(ci, n, (int(t * float(info(n).fps)) + 10) % int(info(n).n), p, turn, 1.0, Color.WHITE)


static func _cell(ci: CanvasItem, n: String, i: int, p: Vector2, turn: float, k: float, col: Color) -> void:
	var g := Vector2(float(info(n).w), float(info(n).h))
	var z := g / PX * S
	ci.draw_set_transform(p, turn, Vector2.ONE * k)
	ci.draw_texture_rect_region(pic(n), Rect2(-z / 2, z), Rect2(Vector2(i % 8, i / 8) * g, g), col)
	ci.draw_set_transform(Vector2.ZERO)


## Warm light on the ground, for places that aren't dark.
static func glow(ci: CanvasItem, p: Vector2, r: float, c: Color, a: float) -> void:
	if a <= 0 or r <= 1: return
	if _glow == null:
		_glow = GradientTexture2D.new()
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(.5, .5)
		_glow.fill_to = Vector2(1, .5)
		_glow.width = 128
		_glow.height = 128
		_glow.gradient = Gradient.new()
		_glow.gradient.offsets = PackedFloat32Array([0, .35, 1])
		_glow.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, .55), Color(1, 1, 1, 0)])
	ci.draw_texture_rect(_glow, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(c, a))


# ---------------------------------------------------------------- shapes

static func _start(o: Vector2) -> void: _o = o

static func _flush(ci: CanvasItem) -> void:
	if not _i.is_empty(): RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _i, _p, _c)
	_p = PackedVector2Array()
	_c = PackedColorArray()
	_i = PackedInt32Array()


## A band through these points (squares), this wide to each side at each of them, with clean edges.
static func band(pts: PackedVector2Array, wide: PackedFloat32Array, col: Color) -> void:
	var n := pts.size()
	var clear := Color(col, 0)
	var from := _p.size()
	for i in n:
		var side := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized().orthogonal()
		var w: float = maxf(wide[i] * S, .05)
		var q := _o + pts[i] * S
		var far := side * (w + .5)
		var near := side * maxf(w - .25, 0)
		var full := Color(col, col.a * minf(1, w / .5))
		_p.append_array([q - far, q - near, q + near, q + far])
		_c.append_array([clear, full, full, clear])
		if i == 0: continue
		var e := from + (i - 1) * 4
		_i.append_array([e, e + 1, e + 4, e + 1, e + 5, e + 4, e + 1, e + 2, e + 5, e + 2, e + 6, e + 5, e + 2, e + 3, e + 6, e + 3, e + 7, e + 6])


## Whatever closes round its middle: how far its edge is at each of n angles.
static func blob(p: Vector2, r: PackedFloat32Array, col: Color, turn := 0.0) -> void:
	var n := r.size()
	var clear := Color(col, 0)
	var from := _p.size()
	_p.append(_o + p * S)
	_c.append(col)
	for i in n:
		var d := Vector2.from_angle(turn + i * TAU / n)
		_p.append_array([_o + p * S + d * maxf(r[i] * S - .25, 0), _o + p * S + d * (r[i] * S + .5)])
		_c.append_array([col, clear])
		var a := from + 1 + i * 2
		var b := from + 1 + ((i + 1) % n) * 2
		_i.append_array([from, a, b, a, a + 1, b, a + 1, b + 1, b])


static func disc(p: Vector2, r: float, col: Color, n := 14) -> void:
	if r <= 0: return
	var out := PackedFloat32Array()
	out.resize(n)
	out.fill(r)
	blob(p, out, col)


static func clump(p: Vector2, r: float, n: float, col: Color) -> void:
	if r < .008: return
	var out := PackedFloat32Array()
	for i in 8: out.append(r * (.7 + .55 * rnd(n + i * 1.7)) * .94)
	blob(p, out, col)


## Dust where something breaks the ground.
static func dust(p: Vector2, u: float, n: float, r := .2) -> void:
	if u <= 0 or u >= 1: return
	for i in 6:
		var a := i * TAU / 6 + rnd(n + i)
		clump(p + Vector2.from_angle(a) * r * (.35 + .9 * eo(u)), (.06 + .07 * rnd(n + i * 2)) * (1 - .75 * u), n + i, Color(DUST[1 - i % 2], .94 * (1 - u * u * u * u)))


static func star(p: Vector2, r: float, col: Color, edge: Color) -> void:
	if r < .012: return
	for q in [[r + .018, edge], [r, col]]:
		var out := PackedFloat32Array()
		for i in 8: out.append(float(q[0]) * (.32 if i % 2 else 1.0))
		blob(p, out, q[1])


# ---------------------------------------------------------------- fire

## Flames from above: uneven tongues that grow from the middle, one colour inside another. k: how much it burns; sw: how the breeze winds them,
## and spin how far it has turned them.
static func flame(p: Vector2, r: float, t: float, k := 1.0, n := 9, sd := 1.0, sw := 0.0, spin := 0.0) -> void:
	if k <= .03: return
	var R := r * (.25 + .75 * k)
	var m := 8
	var ways: Array[PackedVector2Array] = []
	var fat: Array = []
	for i in n:
		var h := rnd(sd + i * 3.7)
		var z := t * (.9 + .5 * h) + h * 7
		var f := pow(maxf(0, sin(PI * (z - floorf(z)))), .7)
		var a := float(i) / n * TAU + .6 * (h - .5) + .25 * no(t * 1.1 + i * 5 + sd) + spin
		var l := .5 + .42 * f * (.6 + .6 * rnd(sd + i * 5)) + .12 * no(t * 4 + i * 3)
		var b := (.8 + .35 * sw + .45 * rnd(sd + i * 2)) * (-1.0 if rnd(sd + i * 11) < .22 - .2 * sw else 1.0) + .35 * no(t * 2 + i * 7)
		var w := .15 + .07 * rnd(sd + i * 7)
		var way := PackedVector2Array()
		var wide := PackedFloat32Array()
		for j in m:
			var u := j / float(m - 1)
			way.append(Vector2.from_angle(a + b * u * u + .12 * sin(t * 6 + a * 3 - u * 5) * u) * R * l * u)
			wide.append(R * w * (1.0 if u < .35 else pow(maxf(0, 1 - (u - .35) / .65), .75)) * (1 + .12 * sin(u * 9 - t * 7 + a)))
		ways.append(way)
		fat.append(wide)
	for q in [[Color("#4a1408"), 1.0, .024]] + FLAME:
		var c: Color = q[0]
		var big: float = q[1]
		var more: float = q[2] if q.size() > 2 else 0.0
		for i in n:
			var pts := PackedVector2Array()
			var wide := PackedFloat32Array()
			for j in m:
				pts.append(p + ways[i][j] * big)
				wide.append(float(fat[i][j]) * (.35 + .65 * big) + more * minf(1, (1 - j / float(m - 1)) * 5))
			band(pts, wide, c)
		var out := PackedFloat32Array()
		for i in 16:
			var a := i * TAU / 16
			out.append(R * .36 * big * (1 + .12 * sin(a * 3 + t * 5) + .08 * sin(a * 5 - t * 7)) + more)
		blob(p, out, c)


## Little tongues let go from it: seen from above they drift outward as they climb, and go out.
static func sparks(p: Vector2, r: float, t: float, k := 1.0, n := 9, sd := 3.0, sw := 0.0, far := 1.0) -> void:
	if k <= 0: return
	for i in n:
		var s := t / (1.1 + .9 * rnd(sd + i * 3)) + rnd(sd + i)
		var c := floorf(s)
		var u := s - c
		if rnd(c * 7 + i) > k: continue
		var a := TAU * rnd(sd + i * 5 + c * 3) + sw * 2.2 * u + .3 * sin(u * 6 + i)
		var z := (.016 + .014 * rnd(i + c)) * (1 - u * u)
		var at := p + Vector2.from_angle(a) * r * (.3 + 1.5 * far * u)
		var way := Vector2.from_angle(a + .5 * sw)
		var pts := PackedVector2Array()
		var edge := PackedFloat32Array()
		var wide := PackedFloat32Array()
		for j in 6:
			pts.append(at + way * (j / 5.0 - .5) * z * 4.2)
			wide.append(z * .75 * lens(.08 + .84 * j / 5.0))
			edge.append(wide[j] + .008)
		band(pts, edge, Color("#7a230c"))
		band(pts, wide, Color("#ffe08a") if u < .3 else Color("#ffab2b") if u < .7 else Color("#f0662a"))


## Embers that breathe between the logs.
static func _embers(t: float, em: float) -> void:
	if em <= 0: return
	for i in 13:
		var p := Vector2.from_angle(rnd(i * 3.3) * TAU) * .27 * sqrt(rnd(i * 7))
		var b := .6 + .4 * sin(t * (2 + rnd(i) * 2) + i * 2)
		clump(p, (.032 + .026 * rnd(i * 5)) * em, i, Color("#8a2410").lerp(Color("#ff8a2a"), b * em))
		if b > .7: disc(p, .014 * em, Color("#ffe08a"), 8)


## A flame by itself, this big (a lamp, a burning barrel): what Hearth._flame was, for whoever still asks for one.
static func alone(ci: CanvasItem, p: Vector2, s: float, sd: float, k := 1.0) -> void:
	if s < 3 or k <= .03: return
	_start(p)
	flame(Vector2.ZERO, s * 1.25 / S, Run.time + sd, clampf(k, 0, 1), 7, fposmod(sd, 50) + 1)
	_flush(ci)


# ---------------------------------------------------------------- the campfire

## s: seconds since it began; gone: since you got up, or -1. own: yours, with its stones and logs (a travellers' field has its own there).
static func camp(ci: CanvasItem, p: Vector2, s: float, gone: float, wind: bool, own: bool) -> void:
	var e := maxf(0, gone)
	if own:
		if gone < 0: strip(ci, "camp-born", s, p)
		else: strip(ci, "camp-end", e, p)
	var t := Run.time
	var burn := seg(s, .95, 1.5) * (1 - seg(e, 0, .55)) if own else seg(s, 0, .5) * (1 - seg(e, 0, .55))
	var w := eio(seg(s, 1.5, 2.1)) * (1 - seg(e, 0, .4)) if wind else 0.0
	_start(p)
	_embers(t, seg(s, .75, 1.1) * (1 - seg(e, .3, 1.25)))
	flame(Vector2.ZERO, .41 + .1 * w, t, burn * (.45 + .55 * seg(s, 1, 1.7)), 11 if wind else 9, 1.0, .55 * w, .275 * maxf(0, s - 1.8) if wind else 0.0)
	sparks(Vector2.ZERO, .42, t, burn * (.7 + .3 * w), 18 if wind else 9, 3.0, w, 1 + .5 * w)
	_flush(ci)


## The breeze: streams that are born, run round the fire, curl and fade, and a few leaves it carries.
static func breeze(ci: CanvasItem, p: Vector2, s: float, gone: float, ready: float) -> void:
	var k := seg(s, 0, .5) * (1 - seg(gone, 0, .6))
	if s <= 0 or k <= 0: return
	_start(p)
	for i in 7:
		var z := s / 2.3 + i / 7.0
		var c := floorf(z)
		var u := z - c
		if c < 1 and s < .05 + i * .08: continue
		var r := .72 + .62 * rnd(i * 3 + c * 5)
		var a0 := rnd(i * 7 + c * 3) * TAU + 2.5 * eio(minf(1, u * 1.15))
		var l := 1.5 * lens(minf(1, u * 1.02)) + .1
		var w := (.042 + .02 * rnd(i + c)) * lens(u)
		var a := k * pow(lens(minf(1, u)), .6)
		if a <= .02: continue
		for q in [[-1.0, .5], [1.0, .6], [0.0, .9]]:
			var m: float = q[0]
			var pts := PackedVector2Array()
			var wide := PackedFloat32Array()
			var edge := PackedFloat32Array()
			for j in 12:
				var v := j / 11.0
				var rr := r + m * (.02 + .085 * pow(1 - v, 1.3)) + .07 * sin(v * 5 + i + m) + .1 * u - .22 * pow(v, 7) * seg(u, .45, .9)
				pts.append(Vector2.from_angle(a0 + l * (v - 1) + .05 * m * (1 - v)) * rr)
				wide.append(w * float(q[1]) * .62 * pow(lens(.02 + .96 * v), .9))
				edge.append(wide[j] + .009)
			band(pts, edge, Color("#6d929c", .5 * a))
			band(pts, wide, Color("#d6e6eb", .7 * a) if m != 0 else Color("#f4fafc", .88 * a))
			if m == 0 and ready > 0 and i % 2: star(pts[10], .06 * lens(u) * ready, Color("#ffffff"), Color("#6d929c"))
	for i in 4:
		var a := s * (1.3 + .25 * rnd(i)) + i * 1.9
		var at := Vector2.from_angle(a) * (.85 + .16 * i + .06 * sin(s * 2 + i))
		_leaf(at, a + 1.9 + .5 * sin(s * 4 + i) + .12 * sin(s * 1.7), .13, k)
	_flush(ci)


static func _leaf(p: Vector2, a: float, l: float, k: float) -> void:
	var d := Vector2.from_angle(a)
	for q in [[INK, .36, .018, 0.0], [Color("#6fae3d"), .36, 0.0, 0.0], [Color("#a5d664"), .14, 0.0, .07]]:
		var pts := PackedVector2Array()
		var wide := PackedFloat32Array()
		for j in 8:
			var v := j / 7.0
			pts.append(p + d * l * v - d.orthogonal() * l * float(q[3]))
			wide.append(l * float(q[1]) * pow(lens(.04 + .96 * v), .7) + float(q[2]))
		band(pts, wide, Color(q[0], k))


# ---------------------------------------------------------------- the wall

## When piece i begins to come up, as a share of the whole wall's time; 0 is the farthest from you.
static func lag(i: int, n: int) -> float: return minf(i, n - i) / floorf(n / 2.0)
static func rise_secs() -> float: return LAG + RISE


## wall: Rest's pieces; up: 0 to 1; gone: seconds since you got up, or -1; fount: the angle the water comes out at, or null.
static func wall(ci: CanvasItem, p: Vector2, pieces: Array, up: float, gone: float, ready: float, fount = null) -> void:
	if pieces.is_empty() or up <= 0: return
	var n := HearthData.WALL_N
	var step := TAU / n
	var L := []
	var tall := PackedFloat32Array()
	tall.resize(n)
	for w in pieces:
		var o := lag(w.i, n)
		var u := clampf((up * rise_secs() - LAG * o) / RISE, 0, 1)
		var d := seg(gone, .35 * (1 - o), .35 * (1 - o) + SINK) if gone >= 0 else 0.0
		if u <= 0 or d >= 1: continue
		L.append([u, d, w])
		tall[w.i] = eo(seg(u, .2, 1)) * (1 - d)
	# (once it is all up nothing of this changes, so it is kept)
	var still := up >= 1 and gone < 0 and _wall.get("of") != null and is_same(_wall.of, pieces)
	_start(p)
	if still:
		_p = _wall.p
		_c = _wall.c
		_i = _wall.i
	# the earth that opens and stays heaped along it
	for q in ([] if still else L):
		var k := minf(eo(minf(1, float(q[0]) * 2)), 1 - ei(seg(q[1], .55, 1)))
		var w: Dictionary = q[2]
		for m in 11:
			var a: float = w.a + (m / 10.0 - .5) * step * 1.1
			var side := 1 if m % 2 else -1
			if side < 0 and fount != null and absf(angle_difference(a, fount)) < .5 / (WR - .262): continue
			clump(Vector2.from_angle(a) * (WR + side * (.29 + .07 * rnd(w.i * 7 + m)) * k), (.05 + .05 * rnd(w.i * 3 + m)) * k, m + w.i, EARTH[0 if m % 3 else 1])
	# the shade it throws, the same all round, each end as tall as the next piece
	for q in ([] if still else L):
		var w: Dictionary = q[2]
		var i: int = w.i
		var ends := [(tall[posmod(i - 1, n)] + tall[i]) / 2, tall[i], (tall[i] + tall[(i + 1) % n]) / 2]
		for side: float in [-1.0, 1.0]:
			var from := _p.size()
			for m in 5:
				var h: float = lerpf(ends[m / 2], ends[mini(2, m / 2 + 1)], (m % 2) / 2.0)
				var d := Vector2.from_angle(w.a + step * (m / 4.0 - .5) * 1.004) * S
				for x in [[0.0, .45], [.36, .45], [.57, 0.0]]:
					_p.append(_o + d * (WR + side * float(x[0]) * h))
					_c.append(Color("#0c0a06", float(x[1]) * minf(1, h * 3)))
				if m == 0: continue
				for x in 2:
					var e := from + (m - 1) * 3 + x
					_i.append_array([e, e + 1, e + 3, e + 1, e + 4, e + 3])
	if up >= 1 and gone < 0 and not still: _wall = {"of": pieces, "p": _p, "c": _c, "i": _i}
	_flush(ci)
	L.sort_custom(func(a, b): return a[0] < b[0])
	for q in L:
		var u: float = q[0]
		var w: Dictionary = q[2]
		var out := eo(seg(u, .15, 1)) * (1 - ei(q[1]))
		if out <= .02: continue
		var thick := .36 * sqrt(out)
		var z := maxf(.98, .66 + .34 * out + (.05 * lens(seg(u, .5, 1)) if q[1] <= 0 else 0.0))
		var mid := Vector2.from_angle(w.a) * WR
		var pts := PackedVector2Array()
		var uv := PackedVector2Array()
		for side in [1, -1]:
			for m in 9:
				var at: Vector2 = Vector2.from_angle(w.a + side * step * 1.12 * (m / 8.0 - .5)) * (WR + side * thick)
				var x: Vector2 = (at - mid).rotated(-(w.a + PI / 2)) / z
				pts.append(p + at * S)
				uv.append(Vector2(x.x / 1.3 + .5, x.y + .5))
		var tone := Color("#6b5f54").lerp(Color.WHITE, out)
		if ready > 0: tone = tone.lerp(Color(1.16, 1.04, .78), ready * (.45 + .35 * sin(Run.time * 2.4)))
		ci.draw_colored_polygon(pts, tone, uv, pic("wall-%d" % ORDER[w.i % ORDER.size()]))
		if out < .97:
			_start(p)
			for m in 16:
				var side := 1 if m % 2 else -1
				clump(Vector2.from_angle(w.a + (floorf(m / 2.0) / 7 - .5) * step * 1.08) * (WR + side * .33 * sqrt(out)), .05 + .05 * rnd(w.i * 5 + m), m + w.i, EARTH[0 if m % 4 < 2 else 1])
			_flush(ci)
	_start(p)
	for q in L:
		var w: Dictionary = q[2]
		if ready > 0:
			var z := Run.time * .5 + rnd(w.i * 3)
			var c := floorf(z)
			star(Vector2.from_angle(w.a + (rnd(w.i + c * 3) - .5) * .3) * (WR + .36 * (rnd(w.i * 5 + c) - .5)), .075 * lens(z - c) * ready, Color("#fff3c4"), Color("#7a5410"))
		for u: float in [q[0], q[1]]:
			for side in [-1, 1]: dust(Vector2.from_angle(w.a) * (WR + .3 * side), u, w.i * 3 + side, .24)
	_flush(ci)


# ---------------------------------------------------------------- the water

## what: {as: spring or fountain, a: at what angle}. s and gone as ever.
static func water(ci: CanvasItem, p: Vector2, what: Dictionary, s: float, gone: float, wind: bool, ready: float) -> void:
	if what.is_empty() or s <= 0: return
	var n: String = what["as"]
	var spring := n == "spring"
	var at := p + Vector2.from_angle(what.a) * (SPRING if spring else FOUNT) * S
	var turn: float = 0.0 if spring else what.a + PI / 2
	var born := secs(n + "-born")
	if gone >= 0: strip(ci, n + "-end", gone, at, turn, 1.0, Color(1, 1, 1, 0.0 if gone >= secs(n + "-end") else 1.0))
	elif s < born: strip(ci, n + "-born", s, at, turn)
	else: roll(ci, n + "-wind" if wind and not spring else n, s - born, at, turn)
	if ready <= 0 or gone >= 0: return
	_start(at)
	for i in 6:
		var z := Run.time * .45 + rnd(i * 5)
		var c := floorf(z)
		star(Vector2.from_angle(rnd(i * 3 + c) * TAU) * (.05 + .3 * rnd(i * 7 + c)), .05 * lens(z - c) * ready, Color("#eaf8ff"), Color("#12305c"))
	_flush(ci)


# ---------------------------------------------------------------- the lights

## The stalk: it opens green, dries to straw, and at the end the wind takes it.
static func stalk(ci: CanvasItem, p: Vector2, age: float, left: float) -> void:
	var f := secs("stalk-falls") - left
	if f >= 0: strip(ci, "stalk-falls", f, p)
	else: strip(ci, "stalk", age, p)


## on: seconds since fire took it; off: since it was put out, or -1.
static func torch(ci: CanvasItem, p: Vector2, on: float, off: float) -> void:
	var t := Run.time + p.x
	if off < 0: strip(ci, "torch", on, p)
	else: strip(ci, "torch-out", off, p)
	var k := seg(on, .1, .9) * (1 - seg(off, 0, .6))
	if k <= 0 and on > 1.2: return
	_start(p)
	# the fire climbs the dry leaves to the head
	if on < 1.15:
		for i in 9:
			var u := clampf((on - .04 * i) / .75, 0, 1)
			if u > 0 and u < 1: flame(Vector2.from_angle(i * 2.4) * (.03 + (.15 + .09 * rnd(i)) * (1 - u)), .11 * lens(u) + .02, t + i, 1.0, 4, i + 4)
	flame(Vector2.ZERO, .28, t, k, 7, 5.0)
	sparks(Vector2.ZERO, .22, t, k, 6, 9.0)
	_flush(ci)


static func shrooms(ci: CanvasItem, p: Vector2, v: int, age: float) -> void:
	var born := secs("shrooms-born-%d" % v)
	if age < born: strip(ci, "shrooms-born-%d" % v, age, p)
	else: _cell(ci, "shrooms-%d" % v, int((age - born) * 10) % 40, p, 0.0, 1.0, Color.WHITE)


## Spores that drift up from them, in the dark.
static func spores(ci: CanvasItem, p: Vector2, k: float) -> void:
	if k <= 0: return
	_start(p)
	for i in 7:
		var z := (Run.time + p.x) * .28 + rnd(i * 3)
		var c := floorf(z)
		var u := z - c
		var w := .014 * lens(u) * k
		var at := Vector2.from_angle(rnd(i * 5 + c) * TAU + u * 1.2) * .5 * (.2 + .9 * u)
		disc(at, w + .008 * k, Color("#0f4450"), 8)
		disc(at, w, Color("#c4ffec"), 8)
	_flush(ci)


## The outlines of what is about to be put down.
static func caps(v: int) -> Array: return CAPS[v].map(func(c):
	var pts := PackedVector2Array()
	for q in 14: pts.append((Vector2(c[0], c[1]) + Vector2.from_angle(q * TAU / 14) * float(c[2])) * S)
	return pts)


static func rock_ring(v: int, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 11:
		var d := Vector2.from_angle(i * TAU / 11 + .3 * (rnd(v * 7 + i) - .5)) * r / .604 * .6 * (.86 + .24 * rnd(v * 11 + i * 3))
		pts.append(Vector2(d.x * (1 + .06 * (v % 3 - 1)), d.y))
	return pts


## A rock of yours. fresh: nobody has moved it since it broke the ground, and the earth is still heaped round it.
static func rock(ci: CanvasItem, p: Vector2, r: float, k: float, v: int, age: float, fresh: bool, ground: bool) -> void:
	var z := r / (.604 * S)
	if fresh and ground: return strip(ci, "rock-born-%d" % v, age, p, 0.0, z * k)
	if ground:
		var out := PackedVector2Array()
		for q in rock_ring(v, r): out.append(p + (q * 1.04 + Vector2(3, 4) * z) * k)
		Shade.shape(ci, out)
	var g := Vector2.ONE * 1.6 * S * z * k
	ci.draw_texture_rect(pic("rock-%d" % v), Rect2(p - g / 2, g), false)


## Caught sparks in a ball. k: how much of it there is; weak: 0 to 1, as your mana ends. from: you, whose mana goes to it.
static func lantern(ci: CanvasItem, p: Vector2, from: Vector2, age: float, weak: float) -> void:
	var k := eo(seg(age, 0, .5))
	var t := Run.time
	_start(Vector2.ZERO)
	for i in 5:
		if age < .7 or i / 5.0 < weak * 1.1 - .1: continue
		var u := fposmod(t * .9 + i / 5.0, 1.0)
		var w := .023 * pow(lens(.05 + .9 * u), .6)
		var pts := PackedVector2Array()
		for j in 7:
			var v := maxf(0, u - .16 + .16 * j / 6.0)
			var o := (i % 3 - 1) * .07 * sin(PI * v)
			pts.append(from.lerp(p, .3 + .55 * v) / S + Vector2(o, -o))
		for q in [[.016, Color("#123a7a"), Color("#123a7a")], [0.0, Color("#4f9cf0"), Color("#bfe0ff")]]:
			var wide := PackedFloat32Array()
			for j in 7: wide.append(w * j / 6.0 + float(q[0]))
			band(pts, wide, q[1])
			disc(pts[6], w + float(q[0]), q[2], 8)
	_flush(ci)
	if weak > .02: _cell(ci, "lantern-weak", clampi(int(weak * 23) - int(t * 12) % 3, 0, 23), p, 0.0, k, Color.WHITE)
	else: _cell(ci, "lantern", int(t * 20) % 40, p, 0.0, k, Color.WHITE)


# ---------------------------------------------------------------- the will-o'-wisp

const WISP := [[Color("#e8611f"), 1.0], [Color("#ffab2b"), .78], [Color("#ffe27a"), .54], [Color("#fffdf0"), .3]]

## One small closed flame with a life of its own; its tail is where it has just been. was(secs ago) -> Vector2. st: the wind that stirs it, 0 to 1.
static func wisp(ci: CanvasItem, was: Callable, age: float, k: float, st: float, stirred: float) -> void:
	if k <= .03: return
	var t := Run.time
	var p: Vector2 = was.call(0.0)
	_start(p)
	var here := func(b: float) -> Vector2: return ((was.call(b) as Vector2) - p) / S
	# what it drops along its way
	for i in range(1, 9 + int(4 * st)):
		var b := fposmod(t * 9, 1.0) / 9 + i / 9.0
		var u := b / (1 + .35 * st)
		if u >= 1 or b > age: continue
		var q := floorf(t * 9) - i
		var z := (.032 + .022 * rnd(q)) * (1 - u) * k
		var at: Vector2 = here.call(b) + Vector2(rnd(q * 3) - .5, rnd(q * 5) - .5) * .09 * (1 + 2 * u)
		clump(at, z + .012 * k, q, Color("#6b2208"))
		clump(at, z, q, Color("#ffe27a") if u < .4 else Color("#ffab2b"))
	# the wind, round it
	if st > 0:
		for i in 5:
			if stirred < i * .1: continue
			var z := stirred * (.8 + .25 * rnd(i)) + i / 5.0
			var c := floorf(z)
			var u := z - c
			var a := i * 2.5 + c * 1.7 + fposmod(stirred * 4.5, TAU)
			var r := .18 + .04 * rnd(i + c) + .1 * u
			var l := .9 + 1.3 * rnd(i * 3 + c)
			for m in [-1, 0, 1]:
				var pts := PackedVector2Array()
				var wide := PackedFloat32Array()
				var edge := PackedFloat32Array()
				for j in 12:
					var v := j / 11.0
					pts.append(Vector2.from_angle(a + l * (v - 1)) * (r + .05 * v + m * .03 * (1.1 - v)))
					wide.append(.011 * lens(.04 + .94 * v))
					edge.append(wide[j] + .006)
				var al := lens(u) * st * (.55 if m else .9)
				band(pts, edge, Color("#6d929c", .6 * al))
				band(pts, wide, Color("#eef6f8", al))
	# itself (its tail is never longer than half a square, however fast it goes)
	var back := .34
	var gone := ((here.call(.02) as Vector2) - (here.call(.1) as Vector2)).length() / .08
	back = minf(back, .55 / maxf(gone, .1))
	var R := (.12 + .055 * st) * k
	var tail := PackedVector2Array()
	for i in 12:
		var u := i / 11.0
		var a: Vector2 = here.call(back * u)
		var d := a - (here.call(back * u + .03) as Vector2)
		tail.append(a + d.normalized().orthogonal() * .05 * u * sin(t * 11 - u * 5) * minf(1, d.length() * 30))
	var edge := Color("#6b2208")
	_lick(t, R, 1.0, .025, edge)
	_body(tail, t, R, 1.0, .025, edge, st)
	_lick(t, R, 1.0, 0.0, WISP[0][0])
	for q in WISP: _body(tail, t, R, q[1], 0.0, q[0], st)
	_flush(ci)


static func _body(tail: PackedVector2Array, t: float, R: float, m: float, e: float, col: Color, st: float) -> void:
	var n := maxi(3, ceili(12 * (.35 + .65 * m)))
	var wide := PackedFloat32Array()
	for i in n: wide.append(R * m * .94 * pow(1 - i / float(n - 1), 1.15) + e)
	band(tail.slice(0, n), wide, col)
	var out := PackedFloat32Array()
	for i in 24:
		var a := i * TAU / 24
		out.append(R * m * (1 + .08 * sin(a * 3 + t * 6) + .05 * sin(a * 5 - t * 8.3) + .07 * st * sin(a * 4 + t * 9)) + e)
	blob(Vector2.ZERO, out, col)


static func _lick(t: float, R: float, m: float, e: float, col: Color) -> void:
	for i in 4:
		var z := t * (1.5 + .4 * rnd(i)) + rnd(i * 3)
		var u := z - floorf(z)
		var a := i * TAU / 4 + floorf(z) * 1.9 + .9 * u
		var pts := PackedVector2Array()
		var wide := PackedFloat32Array()
		for j in 8:
			var v := j / 7.0
			pts.append(Vector2.from_angle(a + .7 * v * v) * R * (1 + .75 * lens(u)) * v)
			wide.append(R * .3 * m * pow(1 - v, .8) + e * minf(1, (1 - v) * 6))
		band(pts, wide, col)

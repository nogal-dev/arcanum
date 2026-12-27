class_name QuestArt
## The capital's quest pieces in the Cartographer's art (v0.116; exported by tools/carto/quests.cjs to assets/quests): how
## Foundry, Glassworks, Hush and Cellar draw them. Every picture is centred on its frame. What turns comes without a shadow
## and gets one here, from its own outline, so that it always falls the same way.

const PX := 96.0              # the pictures' pixels a square
const K := 48.0 / PX
const SHADE := Color(0, 0, 0, .3)

static var _texs := {}
static var _info := {}


static func tex(file: String) -> Texture2D:
	if not _texs.has(file): _texs[file] = load("res://assets/quests/" + file + ".webp")
	return _texs[file]


static func info() -> Dictionary:
	if _info.is_empty(): _info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/quests/quests.json"))
	return _info


## A piece centred on p. size: a number, or how much along and across it. shade: how far its shadow falls (none by default).
static func pic(ci: CanvasItem, file: String, p: Vector2, turn := 0.0, size: Variant = 1.0, col := Color.WHITE, shade := Vector2.ZERO) -> void:
	var t := tex(file)
	var s: Vector2 = (size if size is Vector2 else Vector2.ONE * float(size)) * K
	if shade != Vector2.ZERO and not Shade.tex(ci, t, Transform2D(turn, s, 0, p + shade), Rect2(-t.get_size() / 2, t.get_size()), col.a):
		ci.draw_set_transform(p + shade, turn, s)
		ci.draw_texture(t, -t.get_size() / 2, Color(SHADE, SHADE.a * col.a))
	ci.draw_set_transform(p, turn, s)
	ci.draw_texture(t, -t.get_size() / 2, col)
	ci.draw_set_transform(Vector2.ZERO)


## A strip along one of the game's paths, where it was drawn: at is its corner, in squares.
static func strip(ci: CanvasItem, file: String, at: Array) -> void:
	var t := tex(file)
	ci.draw_texture_rect(t, Rect2(Vector2(at[0], at[1]) * 48.0, t.get_size() * K), false)


## What holds things, filling a crack from end to end: one mass that follows it, thinner towards its ends. half: how far it
## reaches to each side; up: how much of it is there (0 to 1).
static func hold(ci: CanvasItem, el: String, line: PackedVector2Array, half: float, up: float, col := Color.WHITE) -> void:
	var way := Curve2D.new()
	for i in line.size():
		var turn := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]) * .14
		way.add_point(line[i], -turn, turn)
	var long := way.get_baked_length()
	var hard := el in ["frost", "steel"]
	var step := 12.0
	var n := int(long / step)
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for i in n + 1:
		var d := i * long / n
		var to := way.sample_baked(minf(long, d + 3)) - way.sample_baked(maxf(0, d - 3))
		var side := to.orthogonal().normalized()
		var end := sqrt(clampf(minf(d, long - d) / 40.0, .02, 1))
		var k := (.2 * sin(i * 2.9) if hard else .12 * sin(i * .9) + .07 * sin(i * 2.3))
		var q := (.2 * sin(i * 3.7 + 2) if hard else .12 * sin(i * 1.1 + 2) + .07 * sin(i * 2.7 + 1))
		top.append(way.sample_baked(d) - side * half * up * end * (.92 + k))
		low.append(way.sample_baked(d) + side * half * up * end * (.92 + q))
	var out := top.duplicate()
	for i in range(low.size() - 1, -1, -1): out.append(low[i])
	var dark := PackedVector2Array()
	for p in out: dark.append(p + Vector2(3, 5))
	ci.draw_polyline(dark, Color(0, 0, 0, .22 * col.a), 6, true)
	var at := 0.0
	var v := 0
	for i in n:                                        # its pictures, one after another, bent with it
		var t := tex("hold-%s%d" % [el, [3, 1, 2][v % 3]])
		var L := t.get_width() * K * .82
		var a := .09 + .82 * at / L
		var b := minf(.91, .09 + .82 * (at + long / n) / L)
		var three := PackedColorArray([col, col, col])
		ci.draw_primitive(PackedVector2Array([top[i], top[i + 1], low[i + 1]]), three, PackedVector2Array([Vector2(a, .14), Vector2(b, .14), Vector2(b, .86)]), t)
		ci.draw_primitive(PackedVector2Array([top[i], low[i + 1], low[i]]), three, PackedVector2Array([Vector2(a, .14), Vector2(b, .86), Vector2(a, .86)]), t)
		at += long / n
		if at >= L - step * .5:
			at = 0.0
			v += 1
	out.append(out[0])
	ci.draw_polyline(out, Color(.08, .07, .1, col.a), 2.6, true)


## The same as a heap, with an outline of its own: splintered what is hard, rounded what isn't. half: how far it
## reaches along and across.
static func heap(ci: CanvasItem, el: String, at: Vector2, turn: float, half: Vector2, col := Color.WHITE) -> void:
	if half.x < 2 or half.y < 2: return
	var hard := el in ["frost", "steel"]
	var n := 11 if hard else 30
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var dark := PackedVector2Array()
	for i in n:
		var a := i * TAU / n
		var r := 1 + (.17 * sin(i * 2.4 + at.x) if hard else .06 * sin(a * 5 + at.x) + .05 * sin(a * 3 - at.y))
		var u := Vector2.from_angle(a) * r
		pts.append(at + (u * half).rotated(turn))
		dark.append(pts[-1] + Vector2(3, 5))
		uvs.append(Vector2.ONE / 2 + u * Vector2(half.x / half.y * .2, .34).min(Vector2(.38, .34)))
	ci.draw_colored_polygon(dark, Color(SHADE, SHADE.a * col.a))
	ci.draw_polygon(pts, PackedColorArray([col]), uvs, tex("hold-%s3" % el))
	pts.append(pts[0])
	ci.draw_polyline(pts, Color(.08, .07, .1, col.a), 2.4, true)

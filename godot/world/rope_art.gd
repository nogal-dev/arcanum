class_name RopeArt
extends Object
## La Calma's ropework, in the Cartographer's drawings (v0.220; godot/assets/crag, by tools/carto/pieces.cjs): what sways or fills with the wind is its own
## picture laid on a band that bends (a bridge's boards, a windbreak, a string of flags). Used by Peaks, StormArt, Calma, Kite and Skies.

const S := 48.0


## A picture (or the part of it from "from" to "to", in its own 0 to 1) between two lines: "a" is its edge u (or v) = 0 and "b" the other one.
## across: the lines run along its height instead of along its width.
static func band(ci: CanvasItem, n: String, a: PackedVector2Array, b: PackedVector2Array, from := 0.0, to := 1.0, across := false, cols := PackedColorArray()) -> void:
	var at := PackedVector2Array()
	var uv := PackedVector2Array()
	var k := PackedColorArray()
	var idx := PackedInt32Array()
	var last := a.size() - 1
	if last < 1: return
	for i in a.size():
		var u := lerpf(from, to, float(i) / last)
		at.append(a[i])
		at.append(b[i])
		uv.append(Vector2(0, u) if across else Vector2(u, 0))
		uv.append(Vector2(1, u) if across else Vector2(u, 1))
		var c := cols[i] if i < cols.size() else Color.WHITE
		k.append(c)
		k.append(c)
		if i < last: idx.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2])
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, at, k, uv, PackedInt32Array(), PackedFloat32Array(), AshArt.pic("crag/" + n).get_rid())


## One of them by its middle, with its two sizes apart (negative: the other way round).
static func put(ci: CanvasItem, n: String, p: Vector2, turn := 0.0, k := Vector2.ONE, tint := Color.WHITE, shade := 0.0) -> void:
	var t := AshArt.pic("crag/" + n)
	var s := t.get_size() * S / float(AshArt._of("crag/" + n)[0])
	if shade > 0:
		ci.draw_set_transform(p + Vector2(.7, 1) * shade, turn, k)
		ci.draw_texture_rect(t, Rect2(-s / 2, s), false, Color(0, 0, 0, .28 * tint.a))
	ci.draw_set_transform(p, turn, k)
	ci.draw_texture_rect(t, Rect2(-s / 2, s), false, tint)
	ci.draw_set_transform(Vector2.ZERO)


## Flags along a rope that is already somewhere: each point of it, and where the wind takes them there. They are as far apart as they were drawn.
static func flags(ci: CanvasItem, line: PackedVector2Array, fly: PackedVector2Array, old := false) -> void:
	var long := 0.0
	for i in line.size() - 1: long += line[i].distance_to(line[i + 1])
	var up := PackedVector2Array()
	var low := PackedVector2Array()
	for i in line.size():
		var d := fly[i].normalized()
		up.append(line[i] - d * 3.4)      # (their rope is a little way into the picture)
		low.append(line[i] + fly[i])
	band(ci, "pennants-faded" if old else "pennants-new", up, low, 0, minf(1, long / (11 * S)))


## The flags blown along: how far at each moment, for a string that hangs toward "side".
static func blown(side: Vector2, wind: Vector2, t: float, k: float) -> Vector2: return side * 7 + wind + Vector2(sin(t * 5 + k), cos(t * 4 + k * 2)) * (1 + .12 * wind.length())


## A windbreak between its two posts. swell: 0 to 1, how full of wind; loose: it flaps; up: 0 on the ground.
static func net(ci: CanvasItem, i: int, a: Vector2, b: Vector2, up: float, swell: float, loose: bool, t: float) -> void:
	var n := (b - a).orthogonal().normalized()
	if n.y < 0: n = -n
	var steps := 24
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	var dark := PackedVector2Array()
	var kind := "down" if up <= .05 else "slack" if loose or up < .8 else "up"
	var deep := 1.4 * S if kind == "down" else .6 * S
	for k in steps + 1:
		var u := k / float(steps)
		var arc := pow(sin(u * PI), .7)
		var flap := sin(t * 9 + u * 8) * (16 if swell > .1 else 7) * u if loose else 0.0
		var belly := 0.0 if kind == "down" else (52 * swell + 3 * sin(t * 2 + i)) * arc * up
		var p := a.lerp(b, u)
		top.append(p - n * (.14 * S - belly * .25))
		low.append(p + n * (deep - .14 * S + belly + flap + (18 * u if loose else 0.0)))
		dark.append(low[-1] + Vector2(9, 18) * up)
	if kind != "down": for k in steps:      # (its shadow, farther the more it swells)
		ci.draw_primitive(PackedVector2Array([a.lerp(b, k / float(steps)) + Vector2(5, 8), a.lerp(b, (k + 1) / float(steps)) + Vector2(5, 8), dark[k]]), PackedColorArray([Color(0, 0, 0, .13), Color(0, 0, 0, .13), Color(0, 0, 0, .13)]), PackedVector2Array())
		ci.draw_primitive(PackedVector2Array([a.lerp(b, (k + 1) / float(steps)) + Vector2(5, 8), dark[k + 1], dark[k]]), PackedColorArray([Color(0, 0, 0, .13), Color(0, 0, 0, .13), Color(0, 0, 0, .13)]), PackedVector2Array())
	band(ci, "windnet-%s%d" % [kind, i], top, low)


## Its two posts, each with its stays on its own side, and what has been put at their feet.
static func posts(ci: CanvasItem, a: Vector2, b: Vector2, k := 1.0, foot := "") -> void:
	var turn := a.angle_to_point(b)
	if absf(turn) > PI / 2: turn = wrapf(turn + PI, -PI, PI)
	for p in [a, b]:
		if foot != "": put(ci, "postanchor-" + foot, p)
		put(ci, "windpost", p, turn, Vector2(k if p == a else -k, k), Color.WHITE, 6)

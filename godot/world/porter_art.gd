class_name PorterArt
extends Node2D
## How v0.138 looks (what happens is in Porter), drawn by code until the Cartographer's pieces come: the Guardian, whose arms are the two leaves of a
## door, fighting, on its knees, in pieces and as a doorkeeper; the wheel and the valley's door from inside; the two holes that go down to the empty
## tunnel, and what is in it; the house they have dug out; and the stake that went farther back.

const INK := Color("#1a1310")
const IRON := Color("#4c4644")
const PALE := Color("#6e6661")
const HOT := Color("#ff8a3a")
var _house: Texture2D = load("res://assets/cinder/dug.webp")


func _ready() -> void: z_index = 1      # (over the crusts, under whoever walks)
func _process(_dt: float) -> void: queue_redraw()
static func _r(i: float) -> float: return fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
static func _oval(c: Vector2, rx: float, ry: float, wob := 0.0, sd := 0.0) -> PackedVector2Array: return FavourArt._oval(c, rx, ry, wob, sd)
func _seen(p: Vector2, r := 900.0) -> bool: return Run.P != null and Run.P.position.distance_to(p) < r


func _draw() -> void:
	if not Porter.on() or get_parent() != Run.zone: return
	if Porter.inside(): return _hall()
	if Porter.below(): return _tube()
	var D := PorterData
	if Porter.cold():
		for q in [D.EAST, D.WEST]: if _seen(Porter.sq(q)): _hole(Porter.sq(q))
		var h := Vector2(D.HOUSE[0], D.HOUSE[1]) * 48
		if _seen(h) and _house != null: draw_texture(_house, h - _house.get_size() / 2)
		if _seen(Porter.sq(D.STAKE)) and not Spill.dead("wenna"): _stake(Porter.sq(D.STAKE))
	if Porter.how() == "broken" and _seen(Porter.scrap()): _scrap(Porter.scrap())
	if Porter.how() == "kneels":
		var k: Dictionary = Porter.w.kneel
		var p: Vector2 = k.p if k.has("p") else Porter.sq(D.ASIDE)
		if not _seen(p): return
		var a: float = (Porter.sq(D.ASIDE) - p).angle() if not k.is_empty() and p.distance_to(Porter.sq(D.ASIDE)) > 8 else PI
		var hit: float = clampf(1 - (Run.time - float(Porter.w.get("swing", -9.0))) * 2, 0, 1)
		guard(self, p, a, lerpf(Porter.w.open, 0, hit), .55 + .15 * sin(Run.time * 1.7), 0.0)


# ---------------------------------------------------------------- the Guardian

static func draw_it(e: Enemy) -> void:
	var down := 0.0
	var open := .55 + .2 * sin(Run.time * 1.3)
	if e.yielded != "":
		down = 1.0
		open = .25
	elif e.aggro:
		# the leaves draw back, and come together with the blow
		open = lerpf(.75, 1.15, smoothstep(.7, .15, e.cd)) if e.cd < .7 else lerpf(.05, .75, clampf((float(e.def.attacks[(e.atk_idx + e.def.attacks.size() - 1) % e.def.attacks.size()].cd) * .8 - e.cd) * 2.2, 0, 1))
	var to: Vector2 = Run.P.position - e.position
	var a := to.angle() if e.aggro or down > 0 else PI
	guard(e, Vector2.ZERO, a, open, .15 if down > 0 else 1.0, down, Color(.75, .9, 1) if e.frozen > 0 else Color.WHITE)


## From above, facing a: a furnace on two feet, with the fire showing through its grate, and a door leaf for each arm. open: 0, shut in front of it;
## 1, flung wide. glow: how alive its fire is. down: on its knees.
static func guard(ci: CanvasItem, p: Vector2, a: float, open: float, glow: float, down: float, tint := Color.WHITE) -> void:
	var s := 1.16 if down > 0 else 1.24
	ci.draw_set_transform(p + Vector2(7, 10) * s, a, Vector2.ONE * s)
	ci.draw_colored_polygon(_oval(Vector2.ZERO, 36, 41), Color(0, 0, 0, .36))
	ci.draw_set_transform(p, a, Vector2.ONE * s)
	# its feet
	for sd in [-1, 1]:
		var f := Vector2(8 - 12 * down, 17 * sd)
		ci.draw_rect(Rect2(f - Vector2(15, 9), Vector2(32, 18)), INK)
		ci.draw_rect(Rect2(f - Vector2(13, 7), Vector2(28, 14)), Color("#37312f") * tint)
	# the leaves, hinged at the shoulders
	for sd in [-1, 1]:
		var hinge := Vector2(5, 33 * sd)
		var turn: float = sd * lerpf(-.56, .95, open)
		var t := Transform2D(a, Vector2.ONE * s, 0, p) * Transform2D(turn, hinge)
		ci.draw_set_transform_matrix(t)
		ci.draw_rect(Rect2(-4, -9, 64, 18), INK)
		ci.draw_rect(Rect2(-2, -7, 60, 14), IRON * tint)
		ci.draw_rect(Rect2(-2, -7, 60, 4.5), PALE * tint)
		for i in 3:
			ci.draw_rect(Rect2(8 + 19 * i, -9, 6, 18), INK)
			ci.draw_rect(Rect2(9 + 19 * i, -8, 4, 16), Color("#2e2927") * tint)
			for y in [-4.5, 4.5]: ci.draw_circle(Vector2(11 + 19 * i, y), 1.5, Color("#a89c92") * tint)
		ci.draw_circle(Vector2.ZERO, 9, INK)
		ci.draw_circle(Vector2.ZERO, 7, PALE * tint)
		ci.draw_circle(Vector2.ZERO, 3, INK)
	# its body: riveted plates round a grate
	ci.draw_set_transform(p, a, Vector2.ONE * s)
	ci.draw_colored_polygon(_oval(Vector2.ZERO, 29, 35), INK)
	ci.draw_colored_polygon(_oval(Vector2.ZERO, 26.5, 32.5), IRON * tint)
	ci.draw_colored_polygon(_oval(Vector2(-4, -3), 20, 25), PALE * tint)
	for i in 10:
		var g := TAU * i / 10
		ci.draw_circle(Vector2(cos(g) * 23.5, sin(g) * 29), 1.7, Color("#b0a49a") * tint)
	var fire := HOT.lerp(Color("#ffd98a"), .5 + .5 * sin(Run.time * 5)) if glow > .4 else HOT
	ci.draw_rect(Rect2(3, -15, 15, 30), INK)
	ci.draw_rect(Rect2(5, -13, 11, 26), Color(.12, .06, .05).lerp(fire, glow))
	for i in 4: ci.draw_line(Vector2(4, -9 + 6 * i), Vector2(17, -9 + 6 * i), INK, 2.4)
	# and a chimney, where a head would be
	ci.draw_circle(Vector2(-9, 0), 9.5, INK)
	ci.draw_circle(Vector2(-9, 0), 7.6, Color("#5c5552") * tint)
	ci.draw_circle(Vector2(-9, 0), 4.6, Color(.09, .06, .06).lerp(HOT, glow * .5))
	ci.draw_set_transform(Vector2.ZERO)
	if glow > .3:
		for i in 3:
			var h := fposmod(Run.time * .5 + i / 3.0, 1.0)
			ci.draw_circle(p + Vector2(-9, 0).rotated(a) + Vector2(h * 12, -h * 44), 4 + 9 * h, Color(.5, .47, .46, .28 * glow * (1 - h)))
	if down > 0:
		for i in 5:
			var h := fposmod(Run.time * .7 + _r(i), 1.0)
			ci.draw_circle(p + Vector2(18, 0).rotated(a) + Vector2(20 * (_r(i + 9) - .5), -26 * h), 1.7 * (1 - h), Color(1, .6, .2, 1 - h))


func _scrap(p: Vector2) -> void:
	draw_colored_polygon(_oval(p + Vector2(4, 6), 66, 46, .16, 2), Color(0, 0, 0, .22))
	draw_colored_polygon(_oval(p, 60, 41, .18, 5), Color("#2b2524"))
	for q in [[Vector2(-46, 26), -.5, 1.0], [Vector2(40, -28), .9, .9]]:
		draw_set_transform(p + q[0], q[1], Vector2.ONE * q[2])
		draw_rect(Rect2(-28, -6, 64, 18), Color(0, 0, 0, .3))
		draw_rect(Rect2(-32, -9, 64, 18), INK)
		draw_rect(Rect2(-30, -7, 60, 14), IRON)
		draw_rect(Rect2(-30, -7, 60, 4.5), PALE)
		for i in 3: draw_rect(Rect2(-20 + 19 * i, -8, 4, 16), Color("#2e2927"))
	for q in [[Vector2(-10, -4), .4, 0], [Vector2(16, 12), 2.9, 1]]:      # its body, open like a nut
		draw_set_transform(p + q[0], q[1])
		var half := PackedVector2Array()
		for i in 13: half.append(Vector2(cos(PI * i / 12) * 30, sin(PI * i / 12) * 26))
		draw_colored_polygon(half, INK)
		var h2 := PackedVector2Array()
		for i in 13: h2.append(Vector2(cos(PI * i / 12) * 26, 2 + sin(PI * i / 12) * 21))
		draw_colored_polygon(h2, IRON if q[2] == 0 else Color("#3d3735"))
		for i in 5: if not (q[2] == 0 and i == 3 and Porter._d().piece != ""): draw_circle(Vector2(cos(PI * (i + 1) / 6.0) * 22, 2 + sin(PI * (i + 1) / 6.0) * 17), 1.8, Color("#a89c92"))
	draw_set_transform(p + Vector2(34, 22), .3)
	draw_rect(Rect2(-10, -15, 20, 30), INK)
	for i in 4: draw_line(Vector2(-8, -10 + 6.5 * i), Vector2(8, -10 + 6.5 * i), PALE, 2.6)
	draw_set_transform(Vector2.ZERO)
	for i in 9: draw_circle(p + Vector2((_r(i) - .5) * 120, (_r(i + 20) - .5) * 84), 2.0 + 2 * _r(i + 4), Color("#6e6661"))


# ---------------------------------------------------------------- the last hall

func _hall() -> void:
	var D := PorterData
	var d := Porter._d()
	var q: Array = D.DOOR
	var b := Rect2(q[0] * 48, q[1] * 48, q[2] * 48, q[3] * 48)
	var shut: float = 1.0 if d.shut else (d.turns + (Porter.w.k if Porter.drained() else Porter.w.k * .3)) / D.TURNS
	# the opening in the wall, and the lake's light behind it
	draw_rect(b.grow(9), INK)
	draw_rect(b.grow(6), Color("#5a5250"))
	draw_rect(b, Color("#140b09"))
	var fl := .8 + .2 * sin(Run.time * 2.3)
	if shut < 1:
		for i in 24: draw_rect(Rect2(b.position, Vector2(b.size.x * (1 - i / 24.0), b.size.y)), Color(1, .34 + .016 * i, .08, .055 * fl))
		for i in 5: draw_colored_polygon(_oval(Vector2(b.end.x + 10, b.get_center().y), 60 + 34 * i, 120 + 20 * i, .06, i), Color(1, .42, .12, .035 * fl * (1 - shut)))
	# the leaf, that comes across it
	var l := Rect2(b.position, Vector2(b.size.x, b.size.y * shut))
	if shut > .01:
		draw_rect(l, INK)
		draw_rect(l.grow(-3), IRON)
		draw_rect(Rect2(l.position + Vector2(3, 3), Vector2(l.size.x * .35, maxf(0, l.size.y - 6))), PALE)
		var y := l.end.y - 22
		while y > l.position.y + 4:
			draw_rect(Rect2(l.position.x + 3, y, l.size.x - 6, 9), Color("#2e2927"))
			for x in 4: draw_circle(Vector2(l.position.x + 12 + 19 * x, y + 4.5), 2.2, Color("#a89c92"))
			y -= 46
	# the chain, from the leaf to the wheel
	var at := Porter.sq(D.WHEEL)
	var turn: float = TAU * (d.turns + Porter.w.k)
	for sd in [-1, 1]:
		var a := Vector2(b.end.x + 4, b.position.y + 34 if sd < 0 else b.end.y - 34)
		var z := at + Vector2(-10, 20 * sd)
		var n := int(a.distance_to(z) / 9)
		draw_line(a + Vector2(3, 5), z + Vector2(3, 5), Color(0, 0, 0, .3), 7)
		for i in n:
			var c := a.lerp(z, fposmod(i + turn, float(n)) / n)
			draw_circle(c, 4.6, INK)
			draw_circle(c, 3, Color("#8a807a") if i % 2 else Color("#5f5753"))
		draw_circle(a, 9, INK)
		draw_circle(a, 6.5, PALE)
	draw_colored_polygon(_oval(at + Vector2(7, 10), 50, 50), Color(0, 0, 0, .3))
	draw_circle(at, 25, INK)
	draw_circle(at, 22, Color("#3a3432"))
	for i in 6:
		var u := Vector2.from_angle(turn + TAU * i / 6)
		draw_line(at + u * 6, at + u * 49, INK, 10, true)
		draw_line(at + u * 6, at + u * 47, PALE, 6, true)
		draw_circle(at + u * 48, 6.5, INK)
		draw_circle(at + u * 48, 4.6, Color("#8a6a44"))
	draw_arc(at, 33, 0, TAU, 40, INK, 10, true)
	draw_arc(at, 33, 0, TAU, 40, IRON, 6, true)
	draw_circle(at, 12, INK)
	draw_circle(at, 9.5, PALE)
	draw_circle(at, 4, INK)
	if Porter.w.work or Porter.w.k > 0: draw_arc(at, 62, -PI / 2, -PI / 2 + TAU * Porter.w.k, 40, Color("#ffd9a8"), 5, true)


# ---------------------------------------------------------------- the tunnel's two mouths, and inside it

func _hole(p: Vector2) -> void:
	draw_colored_polygon(_oval(p + Vector2(0, -8), 68, 50, .16, p.x), Color("#4a4141"))
	draw_colored_polygon(_oval(p + Vector2(0, -9), 58, 41, .2, p.x), Color("#241c1c"))
	draw_colored_polygon(_oval(p + Vector2(2, -4), 49, 32, .2, p.x), Color("#0a0606"))
	for i in 7:      # slabs of the roof that fell in, going down like steps
		var k := i / 7.0
		var c := p + Vector2((_r(i + p.x) - .5) * 22, 44 - 58 * k)
		var o := _oval(c, 21 - 9 * k, 10 - 3 * k, .2, i)
		draw_colored_polygon(o, INK)
		draw_colored_polygon(_oval(c - Vector2(0, 2), 18 - 8 * k, 8 - 3 * k, .2, i), Color("#6d6160").lerp(Color("#1b1414"), k))
	for i in 9:
		var g := TAU * _r(i * 3 + p.y)
		draw_circle(p + Vector2(cos(g) * 74, sin(g) * 52 - 8), 3 + 4 * _r(i), Color("#544a49"))


func _tube() -> void:
	var D := PorterData
	for q in [D.UP_W, D.UP_E]:      # daylight, on the slabs you climb by
		var p := Porter.sq(q)
		for i in 5: draw_colored_polygon(_oval(p, 30 + 17 * i, 24 + 14 * i, .08, i), Color(1, .95, .82, .06))
		for i in 6:
			var c := p + Vector2((_r(i) - .5) * 40, 26 - 13 * i)
			draw_colored_polygon(_oval(c, 27 - 2 * i, 12, .2, i), INK)
			draw_colored_polygon(_oval(c - Vector2(0, 3), 24 - 2 * i, 9, .2, i), Color("#4c4343").lerp(Color("#d8cbb2"), i / 7.0))
	var y := Porter.sq(D.LOOKS.lines) + Vector2(0, -20)
	for i in 5: draw_line(y + Vector2(-70, -9 * i), y + Vector2(70 - 9 * i, -9 * i + 4 * sin(i * 2.0)), Color(.10, .07, .07, .8), 2.4, true)
	var g := Porter.sq(D.LOOKS.drops)
	for i in 15:
		var c := g + Vector2((_r(i) - .5) * 170, (_r(i + 30) - .5) * 60)
		draw_circle(c + Vector2(2, 4), 6 + 5 * _r(i + 7), Color(0, 0, 0, .35))
		draw_circle(c, 5 + 5 * _r(i + 7), Color("#2b2323"))
		draw_circle(c - Vector2(1.5, 2), 2.4 + 2 * _r(i + 7), Color("#6b5c5a"))
	var s := Porter.sq(D.LOOKS.stake)
	draw_set_transform(s, 1.1)
	draw_line(Vector2(-20, 0), Vector2(17, 0), INK, 11, true)
	draw_line(Vector2(-18, 0), Vector2(15, 0), Color("#4b3a30"), 6.5, true)
	for i in 5: draw_line(Vector2(-12 + 5 * i, -4), Vector2(-12 + 5 * i, 4), INK, 1.6)
	draw_set_transform(Vector2.ZERO)
	var f := Porter.sq(D.LOOKS.leaf)      # the crack, high up, and what the light through it falls on
	for i in 5: draw_colored_polygon(_oval(f + Vector2(0, 8), 12 + 13 * i, 20 + 13 * i, .1, i), Color(.74, .92, .55, .075))
	draw_polyline(PackedVector2Array([f + Vector2(-3, -34), f + Vector2(4, -18), f + Vector2(-2, -4), f + Vector2(3, 12)]), Color("#e6f6c4"), 4.5, true)
	for i in 4: draw_colored_polygon(_oval(f + Vector2(-14 + 10 * i, 24 + 5 * (i % 2)), 5, 3, 0, 0), [Color("#7fa046"), Color("#97b75a"), Color("#6a8a3a"), Color("#a9c46a")][i])


func _stake(p: Vector2) -> void:
	draw_line(p + Vector2(0, 14), p + Vector2(34, 36), Color(0, 0, 0, .3), 8, true)
	draw_line(p + Vector2(0, 18), p + Vector2(3, -26), INK, 13, true)
	draw_line(p + Vector2(0, 16), p + Vector2(3, -24), Color("#f3e2b8"), 8.5, true)
	for y in [-6, -13]: draw_line(p + Vector2(-2, y), p + Vector2(6, y), Color("#8a5f38"), 2.2)
	for i in 5: draw_circle(p + Vector2(-9 + 5 * i, 19 + 3 * (i % 2)), 3.4, Color("#5c4a3a"))

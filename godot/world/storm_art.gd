class_name StormArt
extends Node2D
## How "The storm" looks (v0.146): stand-ins drawn by code until the Cartographer's arrive (the windbreaks up, the long table, the pegs, the
## cave's mouth, the houses without a roof), and what never keeps still: the blows, the rain, what flies. Everything seen from above.

const S := StormData.T
const INK := Color("#2a2119")
const ROPE := Color("#c2a670")
var _low: Node2D
var _nets: Node2D
var _high: Node2D
var _words: Node2D
var _t := 0.0


static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * S


static func lay(zone: Zone) -> void:
	var v := StormArt.new()
	v.name = "StormArt"
	zone.add_child(v)
	v._low = v._layer(1, v._draw_low)
	v._nets = v._layer(5, v._draw_nets)
	v._high = v._layer(7, v._draw_high)
	v._words = v._layer(9, v._draw_words)
	v._words.visibility_layer = GameWorld.LABELS


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return Run.P != null and get_parent() == Run.zone and (Storm.on() or Prep.on())
func _outside() -> bool: return Run.zone.id == StormData.ZONE
static func _sees(p: Vector2, by := 1400.0) -> bool: return (Run.P.position + Storm.look_away()).distance_to(p) < by


func _process(dt: float) -> void:
	if not _here(): return
	_t += dt
	for n in [_low, _nets, _high, _words]: n.queue_redraw()


# ---------------------------------------------------------------- on the ground

func _draw_low() -> void:
	if not _here(): return
	if not _outside(): return _cave()
	if _sees(sq(StormData.TABLE)): _table(sq(StormData.TABLE))
	for h in Storm.roofs(): if _sees(Storm.house(h)): _torn(h)
	if _sees(sq(StormData.HEAP)): _mouth(sq(StormData.HEAP))
	if Storm.state() in ["work", "night"]:
		for i in StormData.TIES.size(): for j in 2: if _sees(sq(StormData.TIES[i].at[j])): _tie(i, j)


## Boards on trestles, two benches, and what has been put in the middle of it.
func _table(p: Vector2) -> void:
	for s in [-1, 1]:
		_low.draw_rect(Rect2(p + Vector2(-70 + 4, s * 37 - 7 + 5), Vector2(140, 14)), Color(0, 0, 0, .25))
		_low.draw_rect(Rect2(p + Vector2(-70, s * 37 - 7), Vector2(140, 14)), INK)
		_low.draw_rect(Rect2(p + Vector2(-68, s * 37 - 5), Vector2(136, 10)), Color("#86643c"))
	_low.draw_rect(Rect2(p + Vector2(-78, -20), Vector2(166, 52)), Color(0, 0, 0, .28))
	_low.draw_rect(Rect2(p + Vector2(-83, -25), Vector2(166, 50)), INK)
	for i in 4:
		_low.draw_rect(Rect2(p + Vector2(-81, -23 + i * 11.6), Vector2(162, 10.6)), Color(PeaksData.WOOD[i]).lightened(.08))
		_low.draw_line(p + Vector2(-70 + i * 9, -18 + i * 11.6), p + Vector2(40 + i * 7, -18 + i * 11.6), Color(0, 0, 0, .13), 1.4)
	for i in 6:
		var q := p + Vector2(-62 + i * 25, -13 if i % 2 else 14)
		_low.draw_circle(q, 7, INK, true, -1, true)
		_low.draw_circle(q, 5.8, Color("#b59a78"), true, -1, true)
		_low.draw_circle(q, 4, Color("#b0763a") if i % 3 else Color("#6b5138"), true, -1, true)
	var on: Array = Storm._d().proofs
	if on.has("soil"):
		var q := p + Vector2(-14, 1)
		_low.draw_circle(q + Vector2(2, 3), 12, Color(0, 0, 0, .2), true, -1, true)
		for k in 9: _low.draw_circle(q + Vector2.from_angle(k * 2.4) * k * 1.2, 5.4 - k * .3, Color("#8d8984").darkened(.06 * (k % 4)), true, -1, true)
	if on.has("ivo"):
		_low.draw_arc(p + Vector2(22, -1), 5, 0, TAU, 20, INK, 4.4, true)
		_low.draw_arc(p + Vector2(22, -1), 5, 0, TAU, 20, Color("#e0c070"), 2.4, true)


## A peg by the wall, and its rope up over the eaves: hanging, straight, or fraying.
func _tie(i: int, j: int) -> void:
	var q: Dictionary = StormData.TIES[i]
	var peg := sq(q.at[j])
	var k := Prep.taut(i, j)
	var to: Vector2
	if q.has("house"): to = peg.move_toward(Storm.house(q.house), 74)
	else:
		var b: Array = Peaks.w.map.bridges[q.bridge]
		var a := Vector2(b[0], b[1])
		var z := Vector2(b[2], b[3])
		to = (a.lerp(z, .16) if a.distance_to(peg) < z.distance_to(peg) else z.lerp(a, .16))
	var working: bool = Prep.on() and Prep.w.do.get("kind", "") == "tie" and Prep.w.do.i == i and Prep.w.do.j == j
	var shiver := Vector2(randf() - .5, randf() - .5) * (3.0 if k > 1.24 and working else 1.2 if k > .84 and working else 0.0)
	var sag := maxf(0, 1 - k)
	var n := (to - peg).orthogonal().normalized()
	var line := PackedVector2Array()
	for m in 13:
		var u := m / 12.0
		line.append(peg.lerp(to, u) + n * (sin(u * PI) * 24 * sag + sin(u * PI * 3) * 9 * sag) + shiver * sin(u * PI))
	_low.draw_polyline(line, INK, 5.4, true)
	_low.draw_polyline(line, ROPE.lightened(.12) if k > .84 else ROPE, 3.2, true)
	if working and k > 1.2:      # (strands give, one after another)
		for m in int((k - 1.2) * 34):
			var at := line[4 + m % 5]
			_low.draw_line(at, at + Vector2.from_angle(m * 2.1) * 9, ROPE, 1.4, true)
	_low.draw_circle(peg + Vector2(3, 4), 8, Color(0, 0, 0, .28), true, -1, true)
	for c in [[8.0, INK], [6.4, Color("#7d5c38")], [3.4, Color("#a07c50")]]: _low.draw_circle(peg, c[0], c[1], true, -1, true)
	if k > .1: _low.draw_arc(peg, 5, 0, TAU, 14, ROPE, 2.2, true)


## The old cave's mouth: a heap of stones, or steps down.
func _mouth(p: Vector2) -> void:
	var open: bool = Storm._d().cave > 0
	if open or Storm.state() == "done":
		_low.draw_circle(p + Vector2(0, -4), 37, Color("#262422"), true, -1, true)
		_low.draw_circle(p + Vector2(0, -4), 33, Color("#0d0c10"), true, -1, true)
		for i in 4: _low.draw_rect(Rect2(p + Vector2(-22 + i, 17 - i * 11), Vector2(44 - i * 2, 9)), Color("#76716a").darkened(.22 * i))
	var left := 1 - (1.0 if open else float(Storm._d().heap))
	var r := RandomNumberGenerator.new()
	r.seed = 33
	for i in 30:
		var a := r.randf() * TAU
		var far := r.randf()
		var c := Color("#8d897f").lightened(r.randf_range(-.14, .12))
		var q := p + Vector2.from_angle(a) * sqrt(far) * 38
		if i / 30.0 >= left: q = p + Vector2.from_angle(a) * (50 + far * 20)      # (taken off it, round about)
		var by := r.randf_range(8, 15) * (.7 if i / 30.0 >= left else 1.0)
		if i / 30.0 >= left and i % 2: continue
		_low.draw_circle(q + Vector2(3, 4), by, Color(0, 0, 0, .25), true, -1, true)
		_low.draw_circle(q, by + 1.6, Color("#262422"), true, -1, true)
		_low.draw_circle(q, by, c, true, -1, true)
		_low.draw_circle(q - Vector2(by, by) * .25, by * .5, c.lightened(.13), true, -1, true)


## A house with the sky in it: its walls, its beams, and what there was.
func _torn(h: int) -> void:
	var q: Array = Run.zone.map.turned[h]
	var half := Vector2(q[2], q[3]) / 2 + Vector2(10, 10)
	var late: bool = Storm.end() == "late" or Storm.mode() == "run"
	var r := RandomNumberGenerator.new()
	r.seed = 50 + h
	_low.draw_set_transform(Vector2(q[0], q[1]), deg_to_rad(q[4]))
	_low.draw_rect(Rect2(-half, half * 2), INK)
	_low.draw_rect(Rect2(-half + Vector2(2, 2), half * 2 - Vector2(4, 4)), Color("#8b8478"))
	var In := half - Vector2(13, 13)
	_low.draw_rect(Rect2(-In, In * 2), INK)
	var rows := int(In.y * 2 / 15)
	for i in rows: _low.draw_rect(Rect2(-In.x + 2, -In.y + 2 + i * (In.y * 2 - 2) / rows, In.x * 2 - 4, (In.y * 2 - 2) / rows - 1.6), Color("#5f4a35").lightened(.05 * ((i * 3) % 4)))
	# a table, a bed, wet
	_low.draw_rect(Rect2(-In.x + 14, -In.y + 12, 34, 56), Color("#2a2119"))
	_low.draw_rect(Rect2(-In.x + 16, -In.y + 14, 30, 52), Color(PeaksData.FLAGS[h % 4]).darkened(.2))
	_low.draw_rect(Rect2(-In.x + 16, -In.y + 14, 30, 13), Color("#c9c2b2"))
	_low.draw_circle(Vector2(In.x * .35, 6), 23, INK, true, -1, true)
	_low.draw_circle(Vector2(In.x * .35, 6), 21, Color("#80603c"), true, -1, true)
	for i in 5: _low.draw_circle(Vector2(r.randf_range(-In.x, In.x) * .8, r.randf_range(-In.y, In.y) * .8), r.randf_range(9, 20), Color("#7fa0b4", .24), true, -1, true)
	# the beams that stayed, and those that broke
	for i in 6:
		var x := lerpf(-half.x + 8, half.x - 8, i / 5.0)
		var gone: bool = r.randf() < (.75 if late else .4)
		var end := lerpf(-half.y, half.y, r.randf_range(.2, .5)) if gone else half.y
		var lean := r.randf_range(-14, 14) if gone else 0.0
		_low.draw_line(Vector2(x + 4, -half.y + 5), Vector2(x + lean + 4, end + 5), Color(0, 0, 0, .3), 9)
		_low.draw_line(Vector2(x, -half.y), Vector2(x + lean, end), INK, 9, true)
		_low.draw_line(Vector2(x, -half.y), Vector2(x + lean, end), Color("#8a6844"), 6, true)
	if not late: _low.draw_line(Vector2(-half.x, 0), Vector2(half.x, 0), INK, 9, true)
	if not late: _low.draw_line(Vector2(-half.x, 0), Vector2(half.x, 0), Color("#9a7750"), 6, true)
	# what is left of its roof, in its colour, along the walls and thrown about
	for i in 15:
		var at := Vector2(r.randf_range(-half.x, half.x) * 1.25, half.y + r.randf_range(-6, 60))
		_low.draw_set_transform(Vector2(q[0], q[1]) + at.rotated(deg_to_rad(q[4])), r.randf() * TAU)
		_low.draw_rect(Rect2(-13, -6, 26, 12), INK)
		_low.draw_rect(Rect2(-11.4, -4.6, 22.8, 9.2), Color(["#8d6a42", "#a4513c", "#7d5c38", "#5a7f92"][(h + i) % 4]).darkened(r.randf() * .15))
	_low.draw_set_transform(Vector2.ZERO)


## In the old cave: benches worn round, lines scratched in fives, and a row of children's capes.
func _cave() -> void:
	for q in StormData.BENCHES:
		_low.draw_set_transform(sq(q), deg_to_rad(q[2]))
		_low.draw_style_box(_stone("#1b1a1d", 9), Rect2(-62, -15, 130, 38))
		_low.draw_style_box(_stone("#7b756c", 8), Rect2(-62, -18, 124, 34))
		_low.draw_style_box(_stone("#908a80", 8), Rect2(-56, -14, 112, 20))
		for i in 11: if i % 6 < 5: _low.draw_line(Vector2(-48 + i * 5, 8), Vector2(-48 + i * 5, 14), Color("#4a4640"), 1.4, true)
	var p := sq(StormData.CAPES)
	_low.draw_set_transform(Vector2.ZERO)
	_low.draw_rect(Rect2(p + Vector2(-20, -10), Vector2(236, 9)), INK)
	_low.draw_rect(Rect2(p + Vector2(-19, -9), Vector2(234, 6)), Color("#7d5c38"))
	for i in 5:
		var k := [1.0, .92, .84, .9, .66][i] as float
		var q := p + Vector2(6 + i * 47, 0)
		var c := Color(["#8b8a4a", "#6d7f8e", "#9a6a48", "#7d8a6a", "#a4513c"][i]).darkened(.1)
		var pts := PackedVector2Array([q + Vector2(-9, -2) * k, q + Vector2(9, -2) * k, q + Vector2(21, 36) * k, q + Vector2(9, 41) * k, q + Vector2(0, 37) * k, q + Vector2(-10, 42) * k, q + Vector2(-20, 35) * k])
		_low.draw_colored_polygon(pts, c)
		for x in [-8, 3, 11]: _low.draw_line(q + Vector2(x * .5, 4) * k, q + Vector2(x * 1.2, 36) * k, c.darkened(.22), 2, true)
		pts.append(pts[0])
		_low.draw_polyline(pts, INK, 2.6, true)
		_low.draw_circle(q + Vector2(0, -4), 3.6, Color("#c9a24a"), true, -1, true)
static func _stone(c: String, r: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = Color(c)
	b.set_corner_radius_all(r)
	return b


# ---------------------------------------------------------------- the windbreaks

func _draw_nets() -> void:
	if not _here() or not _outside() or not Storm.state() in ["work", "night"]: return
	for i in 5:
		var a := sq(StormData.NETS[i].a)
		var b := sq(StormData.NETS[i].b)
		if _sees((a + b) / 2, 1700): _net(i, a, b)


## Two tall posts and what hangs between them. Up, it leans out with the wind and shows its belly; down, it lies in folds.
func _net(i: int, a: Vector2, b: Vector2) -> void:
	var night: bool = Storm.mode() == "night"
	var up: float = 1.0
	var swell := 0.0
	var loose := false
	if night:
		up = 1.0 if Storm.stands(i) else 0.0
		swell = Storm.w.strain[i]
		loose = Storm.w.loose[i]
	elif Prep.on() and Prep.w.has("nets"):
		up = Prep.w.nets[i].k
		swell = Prep.w.nets[i].swell
		if Prep.w.nets[i].brace: for p in [a, b]: _brace(p, Prep.w.nets[i].get("by", "steel"))
	else: up = 1.0 if Storm._d().nets[i] > 0 else 0.0
	var n := Vector2(0, 1)
	var steps := 24
	var belly := (10 + 58 * swell + 3 * sin(_t * 2 + i)) * up
	var foot := PackedVector2Array()
	var top := PackedVector2Array()
	for k in steps + 1:
		var u := k / float(steps)
		var arc := pow(sin(u * PI), .7)
		var flap := sin(_t * 9 + u * 8) * (16 if swell > .1 else 7) * u if loose else 0.0
		foot.append(a.lerp(b, u) + n * arc * belly * .30)
		top.append(a.lerp(b, u) + n * (arc * belly + 5 * up + flap + (22 * u if loose else 0.0)) + n * (1 - up) * (4 * sin(k * 1.9)))
	if up > .05:
		# (in triangles: flat, or folded over itself, it isn't a polygon)
		for k in steps:
			var s1 := Vector2(6, 10)
			var s2 := Vector2(12, 26) * up
			_three(foot[k] + s1, foot[k + 1] + s1, top[k] + s2, Color(0, 0, 0, .16))
			_three(foot[k + 1] + s1, top[k + 1] + s2, top[k] + s2, Color(0, 0, 0, .16))
			if belly <= 14: continue
			_three(foot[k], foot[k + 1], top[k], Color(.76, .67, .47, .30))
			_three(foot[k + 1], top[k + 1], top[k], Color(.76, .67, .47, .30))
		for k in range(0, steps, 1):
			_nets.draw_line(foot[k], top[k + 1], INK, 3.0, true)
			_nets.draw_line(foot[k + 1], top[k], INK, 3.0, true)
			_nets.draw_line(foot[k], top[k + 1], ROPE, 1.7, true)
			_nets.draw_line(foot[k + 1], top[k], ROPE, 1.7, true)
	else:
		for f in 3:
			var fold := PackedVector2Array()
			for k in steps + 1: fold.append(a.lerp(b, k / float(steps)) + n * (sin(k * (1.1 + f * .4) + f * 2) * 9 + f * 6 - 4))
			_nets.draw_polyline(fold, INK, 8, true)
			_nets.draw_polyline(fold, ROPE.darkened(.12 * f), 5, true)
	for l in [foot, top]:
		_nets.draw_polyline(l, INK, 6, true)
		_nets.draw_polyline(l, ROPE.lightened(.05), 3.8, true)
	# rags on its upper rope: they say which way it blows
	if up > .5: for k in range(2, steps - 1, 3):
		var q := top[k]
		var to := Vector2(4 * sin(_t * 5 + k), 11 + 17 * swell)
		_nets.draw_colored_polygon(PackedVector2Array([q - Vector2(5, 0), q + Vector2(5, 0), q + to]), Color(PeaksData.FLAGS[(k + i) % 5]))
	for p in [a, b]:
		_nets.draw_circle(p + Vector2(5, 8), 12, Color(0, 0, 0, .28), true, -1, true)
		for c in [[12.0, INK], [10.0, Color("#7d5c38")], [6.2, Color("#a07c50")], [2.4, Color("#7d5c38")]]: _nets.draw_circle(p, c[0], c[1], true, -1, true)


func _three(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void: _nets.draw_primitive(PackedVector2Array([a, b, c]), PackedColorArray([col, col, col]), PackedVector2Array())


func _brace(p: Vector2, el: String) -> void:
	for k in 5:
		var u := Vector2.from_angle(k * TAU / 5 + .4)
		if el == "steel":
			_nets.draw_line(p, p + u * 32, INK, 8, true)
			_nets.draw_line(p, p + u * 31, Color("#a9b4bd"), 5, true)
		else:
			var root := NestArt._smooth(PackedVector2Array([p, p + u * 16 + u.orthogonal() * 7, p + u * 27 - u.orthogonal() * 4, p + u * 39]))
			_nets.draw_polyline(root, INK, 8, true)
			_nets.draw_polyline(root, Color("#5f7a3c"), 5, true)


# ---------------------------------------------------------------- in the air

func _box() -> Rect2: return (get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()).grow(80)


func _draw_high() -> void:
	if not _here() or not _outside(): return
	if Prep.has_bird(): _young()
	var ph := Storm.mode()
	if ph == "flies" and Storm.w.t > StormData.OPENS:      # (what comes up out of the Spire)
		_column(clampf((Storm.w.t - StormData.OPENS) / 1.4, 0, 1))
	if not Storm.rains(): return
	var b := _box()
	var dark := {"night": Color(.09, .12, .21, .50), "run": Color(.09, .11, .20, .46), "light": Color(.55, .36, .16, .17), "out": Color(.30, .28, .30, .12)}[ph] as Color
	if ph == "light": dark = Color(.09, .12, .21, .50).lerp(dark, smoothstep(.6, 5.0, Storm.w.t))
	_high.draw_rect(b, dark)
	if ph in ["night", "run"]: _blow(b)
	_rain(b, 1.0 if ph in ["night", "run"] else .6)
	if ph in ["light", "out"]: _sun(b, smoothstep(1.0, 6.0, Storm.w.t) if ph == "light" else 1.0)
	for q in Storm.w.get("fly", []):
		var p: Vector2 = q.p
		_high.draw_set_transform(p + Vector2(10, 22), q.a)
		_high.draw_rect(Rect2(-q.long / 2, -5, q.long, 10), Color(0, 0, 0, .28))
		_high.draw_set_transform(p, q.a)
		_high.draw_rect(Rect2(-q.long / 2, -6, q.long, 12), INK)
		_high.draw_rect(Rect2(-q.long / 2 + 1.6, -4.4, q.long - 3.2, 8.8), Color("#9a7750"))
	_high.draw_set_transform(Vector2.ZERO)
	var d: Dictionary = Storm.w.get("do", {})
	if ph == "night" and not d.is_empty(): _bar(Run.P.position + Vector2(0, 44), d.k)


func _bar(at: Vector2, k: float) -> void:
	_high.draw_rect(Rect2(at + Vector2(-52, 0), Vector2(104, 9)), Color("#1a1410", .85))
	_high.draw_rect(Rect2(at + Vector2(-50, 2), Vector2(100 * minf(1, k), 5)), Color("#e8c078"))


## A blow on its way: the air in one lane goes pale and draws long; and then all of it runs.
func _blow(b: Rect2) -> void:
	var q: Dictionary = Storm.w.blow
	if q.is_empty(): return
	var S_ := StormData
	var x := Storm.lane(q.i)
	var warn: float = clampf(q.t / S_.WARN, 0, 1)
	var run: float = clampf((q.t - S_.WARN) / S_.BLOW, 0, 1)
	var on: bool = q.t > S_.WARN
	var r := RandomNumberGenerator.new()
	r.seed = Storm.w.n * 7 + 3
	var d := S_.WIND.normalized()
	var strong := sin(run * PI) if on else 0.0
	if not on:
		for side in [x.x, x.y]:
			for k in 3: _high.draw_line(Vector2(side, b.position.y), Vector2(side - .1 * b.size.y, b.end.y), Color(1, 1, 1, (.05 + .10 * warn) * (1 - k * .3)), 3 + k * 9, true)
	for i in (64 if on else 26):
		var px := lerpf(x.x, x.y, r.randf())
		var speed := (r.randf_range(900, 1500) if on else r.randf_range(130, 230))
		var span := b.size.y + 700
		var y := b.position.y - 350 + fmod(r.randf() * span + _t * speed, span)
		var long := r.randf_range(150, 330) if on else r.randf_range(50, 110)
		var at := Vector2(px, y)
		# (behind a net that holds there is only what gets through it)
		var a := (.55 * strong if on else .30 * warn) * (.16 if Storm.w.ph == "night" and Storm.behind(q.i, at) else 1.0)
		_high.draw_line(at, at + d * long, Color(.93, .97, 1, a), 3.0 if on else 1.8, true)


func _rain(b: Rect2, much: float) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 4
	var blow := sin(PI * clampf((Storm.w.get("blow", {}).get("t", 0.0) - StormData.WARN) / StormData.BLOW, 0, 1))
	var d := Vector2(-.16 - .1 * blow, 1)
	for i in int(210 * much):
		var span := b.size + Vector2(260, 200)
		var v := r.randf_range(950, 1300)
		var q := Vector2(r.randf() * span.x, r.randf() * span.y)
		# (it belongs to the place, not to the screen)
		var p := Vector2(fposmod(q.x + _t * v * d.x - b.position.x, span.x), fposmod(q.y + _t * v - b.position.y, span.y)) + b.position - Vector2(130, 100)
		_high.draw_line(p, p + d * r.randf_range(20, 38), Color(.80, .89, .97, .34), 1.6, true)
	for i in int(70 * much):
		var life := fmod(_t * 2.4 + r.randf(), 1.0)
		var turn := floori(_t * 2.4 + i * .137)
		var s := RandomNumberGenerator.new()
		s.seed = hash([i, turn])
		var p := b.position + Vector2(s.randf(), s.randf()) * b.size
		if Heights.in_void(Run.zone, p): continue
		_high.draw_arc(p, 2 + 7 * life, 0, TAU, 12, Color(.86, .93, 1, .42 * (1 - life)), 1.3, true)


## Late in the day, in under the cloud.
func _sun(b: Rect2, k: float) -> void:
	for i in 5:
		var x := b.position.x + b.size.x * (.08 + i * .22) + 30 * sin(_t * .15 + i)
		var w := 60.0 + 34 * (i % 3)
		_high.draw_polygon(PackedVector2Array([Vector2(x, b.end.y), Vector2(x + w * 2.2, b.end.y), Vector2(x + w + 330, b.position.y), Vector2(x + 330, b.position.y)]),
			PackedColorArray([Color(1, .80, .46, .17 * k), Color(1, .80, .46, .17 * k), Color(1, .86, .6, .02 * k), Color(1, .86, .6, .02 * k)]))


func _column(k: float) -> void:
	var p := sq([30.6, 22.4])
	for i in 16:
		var u := fmod(_t * .8 + i / 16.0, 1.0)
		_high.draw_arc(p, 40 + 420 * u, i * 1.1 + _t * 3, i * 1.1 + _t * 3 + 1.7, 20, Color(1, 1, 1, .5 * k * (1 - u)), 5 * (1 - u) + 1.5, true)


func _young() -> void:
	var q: Dictionary = Prep.w.bird
	var beat: bool = q.t > 1.6 and q.t < StormData.PROVES
	if Peaks._soft != null: _high.draw_texture_rect(Peaks._soft, Rect2(q.at + Vector2(-10, 40) - Vector2(34, 26), Vector2(68, 52)), false, Color(0, 0, 0, .25))
	AshArt.put(_high, "crag/chick-fly%d" % (1 + int(_t * (17 if beat else 11)) % 4), q.at, q.face + PI / 2, 1.3)
	if beat: for i in 6:
		var u := fmod(_t * 1.8 + i / 6.0, 1.0)
		_high.draw_arc(q.at, 30 + 130 * u, .7, PI - .7, 20, Color(1, 1, 1, .5 * (1 - u)), 2.4, true)


# ---------------------------------------------------------------- words

func _draw_words() -> void:
	if not _here() or Run.quiet: return
	var p := Run.P.position
	var q: Dictionary = Storm.w if Storm.on() else Prep.w
	var what := Run.talk_to
	if q.get("say", "") != "": TroubleLayer.bubble_on(_words, p + Vector2(0, -40), q.say, minf(1, q.say_t * 5))
	elif what.begins_with("storm:") or what.begins_with("prep:"):
		var s := Storm.prompt(what) if what.begins_with("storm:") else StormWords.P_UP if what == "prep:up" else Prep.prompt(what)
		Look.wtext(_words, Look.BODY, 14, Storm.T(s).format({"key": Controls.prompt("interact")}), p + Vector2(0, 54), Color("#ffd76a"))
	if not Prep.on() or Prep.w.has("in") or Prep.w.do.is_empty(): return
	var d: Dictionary = Prep.w.do
	if d.kind == "tie": return Look.wtext(_words, Look.BODY, 15, Storm.T(StormWords.T_TAUT), p + Vector2(0, 62), Color("#fff3c4"))
	var k: float = d.k if d.kind == "net" else float(Storm._d().heap)
	_words.draw_rect(Rect2(p + Vector2(-52, 46), Vector2(104, 9)), Color("#1a1410", .85))
	_words.draw_rect(Rect2(p + Vector2(-50, 48), Vector2(100 * minf(1, k), 5)), Color("#e8c078"))
	if d.kind == "net" and Peaks.gust(p)[0] == "warn": Look.wtext(_words, Look.BODY_BOLD, 15, Storm.T(StormWords.N_WAIT), p + Vector2(0, 80), Color("#ffb09a"))

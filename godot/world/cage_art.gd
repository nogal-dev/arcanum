class_name CageArt
## How what is to be taken alive looks (v0.178): the cage, the haystack and its fire, the trough, the puddles. All of it drawn by code until the
## Cartographer's pieces come; the sheep and the buckets are already its own.

const INK := Color("#1d1512")
const COLD := Color(.62, .72, .84)
const WOOD := [Color("#6a4a2c"), Color("#8f6a40"), Color("#a8814f")]
const IRON := [Color("#2c2a2e"), Color("#5a5a62"), Color("#8c8d96")]
const HAY := [Color("#a87a2c"), Color("#c99a3e"), Color("#e0b656"), Color("#f0d07c")]
const WATER := [Color("#2f5f86"), Color("#4a86b0"), Color("#8cc4dc")]


static func _hh(x: float) -> float: return Effects.hh(x)


## A creature that isn't about any more: in your arms, behind bars.
static func beast(ci: CanvasItem, id: String, p: Vector2, turn: float, k := 1.0, tint := Color.WHITE, dress := "") -> void:
	var t: Texture2D
	var from: Rect2
	var s: float
	if id == "pebble":
		t = StoneArt.pic("pebble%s-idle" % dress)
		from = Rect2(Vector2.ZERO, t.get_size())
		s = 48.0 / float(StoneArt.KINDS.pebble)
	else:
		t = ForgeFoes.pic(id + dress)
		from = ForgeFoes.cell(id + dress, ForgeFoes.at(id, "idle", Run.time))
		s = 48.0 / ForgeFoes.px(id) * (ForgeFoeData.SCALE.get(id, 1.0) if id == "imp" else WaterFoeData.SCALE[id])
	ci.draw_set_transform(p, turn, Vector2.ONE * s * k)
	ci.draw_texture_rect_region(t, Rect2(-from.size / 2, from.size), from, tint)
	ci.draw_set_transform(Vector2.ZERO)


static func draw(v: Node2D) -> void:
	var w := Cage.w
	for q in w.wet: _puddle(v, q)
	if w.id == "trough": _trough(v, Cage.sq(CageData.JOBS.trough.at) + Vector2(0, -34))
	if w.id == "hay": _stack(v)
	for s in w.sheep:
		var goes: bool = s.walk != s.was
		s.was = s.walk
		QuarrySecrets._pic(v, "flock-walk" if goes and fmod(s.walk * 3, 1) > .5 else "flock-still", s.p, s.dir + PI / 2 + .06 * sin(s.walk * 11), .92, Color.WHITE, Vector2(3, 5))
	_cage(v, false)
	if w.done and not w.has("empty"): beast(v, w.c.what, Cage.cage(), float(w.c.turn) + PI / 2 + w.look + .12 * sin(Run.time * .9), 1.0, Color.WHITE, w.get("dress", ""))


static func over(v: Node2D) -> void:
	var w := Cage.w
	_cage(v, true)
	if w.fire >= 0: _burn(v, w.fire)
	# (cold it steams, and more as it warms)
	if Cage.cold():
		var p: Vector2 = Run.P.position + (Run.P.aim - Run.P.position).normalized() * 22 if w.e.sunk else w.e.position
		var hot: float = 1 - clampf(w.cool / CageData.WARNS, 0, 1)
		for i in 3 + int(hot * 4):
			var t := fposmod(Run.time * (.5 + hot) + i * .31, 1)
			v.draw_circle(p + Vector2(sin(i * 2.3 + t * 2) * 9, -6 - 30 * t), 3 + 5 * t, Color(Color("#e8eef2").lerp(Color("#ffb070"), hot), .5 * (1 - t)))


static func _puddle(v: Node2D, q: Dictionary) -> void:
	var k := minf(1, q.t / .25) * (1.0 if q.last == INF else clampf((q.last - q.t) / 4, 0, 1))
	if k <= .02: return
	for lay in [[1.0, Color("#3a3a22"), .55], [.92, WATER[0], .85], [.74, WATER[1], .85]]:
		var pts := PackedVector2Array()
		for i in 40:
			var a := TAU * i / 40
			pts.append(q.p + Vector2.from_angle(a) * q.r * lay[0] * sqrt(k) * (.92 + .05 * sin(a * 2 + q.a) + .05 * sin(a * 3 - q.a * 2.3) + .025 * sin(a * 5 + q.a * 4)))
		v.draw_colored_polygon(pts, Color(lay[1], lay[2]))
	for i in 2: v.draw_arc(q.p + Vector2(-.2 + .4 * i, -.18 + .3 * i) * q.r, q.r * .22 * sqrt(k), PI + .3 + .1 * sin(Run.time + i), TAU - .5, 8, Color(WATER[2], .75), 2.0, true)


## Two horses can drink from it side by side.
static func _trough(v: Node2D, p: Vector2) -> void:
	v.draw_rect(Rect2(p + Vector2(-48, -11), Vector2(104, 34)), Color(0, 0, 0, .28))
	v.draw_rect(Rect2(p - Vector2(53, 18), Vector2(106, 36)), INK)
	v.draw_rect(Rect2(p - Vector2(50, 15), Vector2(100, 30)), WOOD[1])
	v.draw_line(p + Vector2(-50, -13), p + Vector2(50, -13), WOOD[2], 3)
	v.draw_rect(Rect2(p - Vector2(44, 9), Vector2(88, 19)), INK)
	v.draw_rect(Rect2(p - Vector2(42, 7), Vector2(84, 15)), Color("#27455c"))
	v.draw_line(p + Vector2(-30, 3), p + Vector2(4, 3), Color(WATER[1], .8), 2, true)      # (little is left in it)
	for x: float in [-50, 50]: for y: float in [-13, 13]: v.draw_circle(p + Vector2(x * .95, y), 2, IRON[1])


static func _stack(v: Node2D) -> void:
	var w := Cage.w
	var c := Cage.sq(CageData.STACK)
	var R := CageData.STACK_R
	var gone: float = clampf((w.fire - CageData.SPREADS) / (CageData.ASH - CageData.SPREADS), 0, 1) if w.fire >= 0 else 1.0 if w.burnt else 0.0
	if gone > 0:
		var pts := PackedVector2Array()
		for i in 26: pts.append(c + Vector2.from_angle(TAU * i / 26) * R * (1.0 + .2 * _hh(i * 2.1)))
		v.draw_colored_polygon(pts, Color("#2a2522"))
		for i in 30: v.draw_circle(c + Vector2.from_angle(i * 2.4) * R * sqrt(i / 30.0), 3 + 3 * _hh(i * 3.7), [Color("#4a443f"), Color("#6b645d"), Color("#1c1816")][i % 3])
	if gone >= 1: return
	var k := 1 - .75 * gone
	if gone == 0: v.draw_circle(c + Vector2(9, 13), R * 1.02, Color(0, 0, 0, .26))
	for lay in [[1.0, INK], [.955, HAY[0]], [.80, HAY[1]], [.52, HAY[2]], [.2, HAY[3]]]:
		var pts := PackedVector2Array()
		for i in 48: pts.append(c + Vector2(-3, -4) * (1 - lay[0]) + Vector2.from_angle(TAU * i / 48) * R * k * lay[0] * (.95 + .07 * _hh(i * 5.3 + lay[0] * 40)))
		v.draw_colored_polygon(pts, lay[1].darkened(.5 * gone))
	# the straws, from the top down all round
	for i in 110:
		var a := i * 2.399
		var r := R * k * (.16 + .74 * sqrt(i / 110.0))
		var from := c + Vector2.from_angle(a) * r
		v.draw_line(from, from + Vector2.from_angle(a + (_hh(i * 1.3) - .5) * .9) * (7 + 6 * _hh(i * 4.1)), [HAY[0].darkened(.15), HAY[3], HAY[2]][i % 3].darkened(.5 * gone), 1.6, true)
	# where it sleeps, on the west side
	if gone == 0:
		var d := (Cage.sq(CageData.JOBS.hay.at) - c).normalized()
		v.draw_circle(c + d * R * .86, 17, INK)
		v.draw_circle(c + d * R * .86, 14.5, Color("#5a3f1a"))


static func _burn(v: Node2D, t: float) -> void:
	var c := Cage.sq(CageData.STACK)
	var grow := clampf(t / CageData.SPREADS, .15, 1) * (1 - clampf((t - CageData.ASH + 3) / 3, 0, 1))
	var n := int(4 + 12 * grow)
	for i in n:
		var a := i * 2.399 + 2.6
		var p := c + Vector2.from_angle(a) * CageData.STACK_R * .8 * sqrt(i / 16.0)
		var h := (15 + 15 * grow) * (.7 + .3 * sin(Run.time * 9 + i * 2.1))
		for lay in [[1.0, INK], [.88, Color("#c93a1c")], [.62, Color("#f08a28")], [.34, Color("#ffe08a")]]:
			var s: float = h * lay[0]
			var lean := 3 * sin(Run.time * 6 + i)
			v.draw_colored_polygon(PackedVector2Array([p + Vector2(-s * .45, 0), p + Vector2(-s * .36, -s * .5), p + Vector2(lean, -s * 1.15), p + Vector2(s * .36, -s * .45), p + Vector2(s * .45, 0), p + Vector2(0, s * .3)]), lay[1])


## A crate of wood and iron, seen from above; its door is a grille that slides shut. For the drop, a tub with a lid of slats.
static func _cage(v: Node2D, high: bool) -> void:
	var w := Cage.w
	var c := Cage.cage()
	var a: float = w.c.turn
	var shut: float = w.shut if w.done and not w.has("empty") else 0.0
	if w.id == "trough":
		if not high:
			v.draw_circle(c + Vector2(6, 9), 36, Color(0, 0, 0, .28))
			for q in [[36.0, INK], [33.5, WOOD[1]], [31.0, WOOD[2]], [28.0, INK], [26.5, WATER[0]], [20.0, WATER[1]]]: v.draw_circle(c, q[0], q[1], true, -1, true)
			for i in 14: v.draw_line(c + Vector2.from_angle(TAU * i / 14) * 28.5, c + Vector2.from_angle(TAU * i / 14) * 34, INK, 1.4, true)
			v.draw_arc(c, 35, 0, TAU, 40, IRON[1], 2, true)
			v.draw_arc(c + Vector2(-4, -4), 13, PI + .4, TAU - .6, 10, WATER[2], 2, true)
			return
		var at := c + Vector2.from_angle(a + PI) * 58 * (1 - shut)      # (the lid lies beside it until it is needed)
		v.draw_set_transform(at, a)
		if shut < 1: v.draw_rect(Rect2(-27, -22, 60, 56), Color(0, 0, 0, .22))
		for i in 5:
			var y := -26.0 + i * 13
			var half := sqrt(maxf(0, 34 * 34 - y * y)) + 1
			v.draw_rect(Rect2(-half - 1.5, y - 4.5, half * 2 + 3, 9), INK)
			v.draw_rect(Rect2(-half, y - 3, half * 2, 6), WOOD[1 + i % 2])
		for x: float in [-15, 15]:
			v.draw_line(Vector2(x, -30), Vector2(x, 30), INK, 7)
			v.draw_line(Vector2(x, -29), Vector2(x, 29), IRON[1], 4)
		v.draw_set_transform(Vector2.ZERO)
		return
	v.draw_set_transform(c, a)
	if not high:
		v.draw_rect(Rect2(-30, -24, 74, 70), Color(0, 0, 0, .28))
		v.draw_rect(Rect2(-37, -35, 74, 70), INK)
		for i in 5: v.draw_rect(Rect2(-34, -32 + i * 12.8, 68, 12), WOOD[0] if i % 2 else WOOD[0].lightened(.06))
		for i in 16: v.draw_line(Vector2(-30 + 60 * _hh(i * 1.9), -28 + 56 * _hh(i * 3.1)), Vector2(-30 + 60 * _hh(i * 1.9), -28 + 56 * _hh(i * 3.1)) + Vector2.from_angle(i * 1.7) * 8, Color(HAY[1], .8), 1.6, true)
	else:
		for i in 5:
			var x := -27.0 + i * 13.5
			v.draw_line(Vector2(x, -33), Vector2(x, 33), INK, 3.6)
			v.draw_line(Vector2(x, -33), Vector2(x, 33), IRON[2], 1.6)
		for y: float in [-33, 33]:
			v.draw_rect(Rect2(-38, y - 5, 76, 10), INK)
			v.draw_rect(Rect2(-36, y - 3, 72, 6), WOOD[1])
			v.draw_line(Vector2(-35, y - 2), Vector2(35, y - 2), WOOD[2], 1.5)
		v.draw_rect(Rect2(-41, -37, 9, 74), INK)
		v.draw_rect(Rect2(-39, -35, 5, 70), WOOD[1])
		# the grille: drawn out to one side while it is open
		var off := 62.0 * (1 - shut)
		v.draw_rect(Rect2(32, -35 + off, 9, 70), INK)
		v.draw_rect(Rect2(34, -33 + off, 5, 66), IRON[1])
		for i in 5: v.draw_circle(Vector2(36.5, -27 + i * 13.5 + off), 2.1, IRON[2])
	v.draw_set_transform(Vector2.ZERO)

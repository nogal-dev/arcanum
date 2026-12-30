class_name HuntArt
## How the hunts look (v0.170): the iron salamander (her ordinary kin's pictures in iron, and red hot over them: tools/hunts/iron.py), the one
## that beats and the Heap (by code), the trails, and what is carried. Stand-ins until the Cartographer has drawn them.

const T := 48.0
const INK := Color("#15131a")
## The one that beats, from above, looking to -y. Its own half is mirrored. Sizes in game units.
const BODY := [[0, -21], [9, -20], [17, -12], [19, -1], [14, 11], [6, 19], [0, 17]]
const ARM := [[14, -12], [25, -15], [30, -26], [27, -35], [23, -29], [21, -21], [11, -17]]
const LEG := [[10, 9], [19, 13], [23, 23], [18, 29], [14, 21], [6, 16]]
const HEAD := [[0, -38], [6, -34], [9, -26], [6, -19], [0, -17]]
const FUR := [Color("#7c5c40"), Color("#8c6a4a"), Color("#6a4e38"), Color("#96785a")]


static func draw_it(e: Enemy) -> void:
	match e.def.id:
		"ironimp": _iron(e)
		"beatling": _beatling(e)
		"heap": _heap(e)
		"deaf": DeafArt.beast(e)
		"sickles": Sickles.draw_it(e)


static func _pts(a: Array, m := 1.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in a: out.append(Vector2(q[0] * m, q[1]))
	return out


# ---------------------------------------------------------------- the iron salamander

static func _iron(e: Enemy) -> void:
	StoneArt._face(e)
	var dt := e.get_process_delta_time()
	var v := e.velocity.length()
	e.act.ph = e.act.get("ph", 0.0) + dt * clampf(v / 62.0 / HuntData.IRON_SCALE, .4, 1.6)
	var n := ForgeFoes.at("imp", "idle", Run.time * .7) if v < 8 or StoneArt.dazed(e) else ForgeFoes.at("imp", "walk", e.act.ph)
	if not StoneArt.dazed(e):
		var c: Dictionary = ForgeFoes.book("imp").clips.spit
		var ago := Run.time - e.cast_at
		if ago < (c.n - c.strike) * c.ms / 1000.0: n = ForgeFoes.at("imp", "spit", ago + (c.strike + .01) * c.ms / 1000.0)
		elif StoneArt.winding(e): n = ForgeFoes.at("imp", "spit", StoneArt.lead(e) - e.cd)
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	var turn := e.rotation_face + Traps.spin(e) + PI / 2
	var size := Vector2.ONE * HuntData.IRON_SCALE
	var hot := smoothstep(.15, HuntData.RED, Hunts.heat(e))
	ForgeFoes.paint(e, "imp", n, up, turn, size, "ironimp")
	if hot > 0 and e.frozen <= 0:
		var from := ForgeFoes.cell("imp", n)
		e.draw_set_transform(up, turn, size * T / ForgeFoes.px("imp"))
		e.draw_texture_rect_region(ForgeFoes.pic("ironimp-hot"), Rect2(-from.size / 2, from.size), from, Color(1, 1, 1, hot * (.92 + .08 * sin(Run.time * 7))))
		e.draw_set_transform(Vector2.ZERO)
	# hot, the air over her: a few sparks
	if hot > .6: for i in 5:
		var q := fposmod(Run.time * .8 + OrbFX.rnd(i), 1.0)
		var p := up + Vector2(OrbFX.rnd(i * 5) * 50 - 25, OrbFX.rnd(i * 9 + 2) * 50 - 25) + Vector2(4, -16) * q
		e.draw_circle(p, 2.2 * (1 - q), Color("#ffd27a"), true, -1, true)


# ---------------------------------------------------------------- the one that beats

## What a beat of its lights up, from 0 to 1: it gathers for a second before each.
static func glow() -> float:
	var w := Hunts.w
	if not Hunts.on() or w.id != "beats": return 0.0
	return clampf(1 - w.beat / HuntData.WARN, 0, 1) if w.beat < HuntData.WARN else maxf(0, 1 - (HuntData.BEAT - w.beat) / .5)


static func ice(ci: CanvasItem, step: float, heart: float, stiff := false, cast := 0.0) -> void:
	var rim := Color("#1d3a55")
	var mid := Color("#bfe6f5") if not stiff else Color("#eef9ff")
	var dark := Color("#7fbfdc") if not stiff else Color("#cfeaf6")
	var lit := Color("#eafaff")
	for m: float in [-1.0, 1.0]:
		var swing := sin(step + (0.0 if m > 0 else PI)) * 3.5
		for part in [[LEG, -swing], [ARM, swing - cast * 6]]:
			var pts := _pts(part[0], m)
			for i in pts.size(): pts[i].y += part[1]
			_shard(ci, pts, dark, rim)
			ci.draw_line(pts[0].lerp(pts[1], .5), pts[2].lerp(pts[4], .4), Color(lit, .7), 1.6, true)
	var body := _pts(BODY)
	for i in range(BODY.size() - 2, 0, -1): body.append(Vector2(-BODY[i][0], BODY[i][1]))
	_shard(ci, body, mid, rim)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -21), Vector2(9, -20), Vector2(17, -12), Vector2(19, -1), Vector2(14, 11), Vector2(4, -2)]), Color(dark, .75))
	# spines along its back, and its head
	for q in [[-9, -8, 8], [8, -11, 7], [-10, 4, 7], [6, 10, 6]]: _shard(ci, PackedVector2Array([Vector2(q[0] - 4, q[1] + 3), Vector2(q[0], q[1] - q[2]), Vector2(q[0] + 4, q[1] + 3), Vector2(q[0], q[1] + 5)]), lit, rim, 1.4)
	var head := _pts(HEAD)
	for i in range(HEAD.size() - 2, 0, -1): head.append(Vector2(-HEAD[i][0], HEAD[i][1]))
	_shard(ci, head, lit if stiff else Color("#d6f1fb"), rim)
	for m in [-1, 1]: ci.draw_circle(Vector2(m * 4.2, -29), 1.9, Color("#12283c"), true, -1, true)
	if heart < 0: return
	# the splinter, under the ice of its back, and the cracks that light up from it
	var k := .35 + .65 * heart
	for i in 6:
		var a := i * 1.1 + .4
		var b := Vector2(0, 1) + Vector2.from_angle(a) * 5
		ci.draw_polyline(PackedVector2Array([b, b + Vector2.from_angle(a + .3) * 6 * k, b + Vector2.from_angle(a - .1) * 13 * k]), Color("#e8fbff", .35 + .65 * heart), 1.2 + 1.4 * heart, true)
	_shard(ci, PackedVector2Array([Vector2(-1, -11), Vector2(4.5, -2), Vector2(1.5, 12), Vector2(-4, 2)]), Color("#2f8fd0").lerp(Color("#f4feff"), heart), Color("#0f3f6a").lerp(Color("#4fc3ff"), heart), 1.8)
static func _shard(ci: CanvasItem, pts: PackedVector2Array, c: Color, rim: Color, wide := 2.4) -> void:
	ci.draw_colored_polygon(pts, c)
	var r := pts.duplicate()
	r.append(pts[0])
	ci.draw_polyline(r, rim, wide, true)


static func _beatling(e: Enemy) -> void:
	StoneArt._face(e)
	var v := e.velocity.length()
	e.act.ph = e.act.get("ph", 0.0) + e.get_process_delta_time() * (v / 9.0)
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	var turn := e.rotation_face + Traps.spin(e) + PI / 2
	Shade.oval(e, Vector2(4, 5), 26, 1.0, Vector2(1, .95))
	var stiff := e.frozen > 0
	var k := 1.12 + .05 * glow()
	e.draw_set_transform(up, turn, Vector2.ONE * k)
	ice(e, e.act.ph if v > 8 else 0.0, glow(), stiff, maxf(0, 1 - (Run.time - e.cast_at) / .3))
	e.draw_set_transform(Vector2.ZERO)
	if stiff:      # held in its own ice
		var pts := PackedVector2Array()
		for i in 11: pts.append(up + Vector2.from_angle(TAU * i / 11 + .2) * (38 + 7 * OrbFX.rnd(i * 3 + 1)))
		e.draw_colored_polygon(pts, Color(.80, .95, 1, .38))
		pts.append(pts[0])
		e.draw_polyline(pts, Color("#f2fcff", .95), 2.6, true)
	Hits.round_(up, 22 * k)
	Hits.round_(up + Vector2(0, -28).rotated(turn) * k, 9 * k)
	for m in [-1, 1]: Hits.limb([up + Vector2(m * 14, -14).rotated(turn) * k, up + Vector2(m * 26, -28).rotated(turn) * k], 5 * k)


# ---------------------------------------------------------------- the Heap

static func _heap(e: Enemy) -> void:
	if not Hunts.on() or Hunts.w.get("voles", []).is_empty(): return
	var w := Hunts.w
	var apart: bool = w.loose > 0
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	if w.act == "rear": up += Vector2(-3, -20) * smoothstep(0, HuntData.REAR * .8, w.act_t)
	# those at the back first, so that they lie one over another
	var all: Array = w.voles.duplicate()
	if not apart: all.sort_custom(func(a, b): return a.p.length_squared() > b.p.length_squared())
	for v in all:
		var high: float = 0.0 if apart else (1 - minf(1, v.p.length() / HuntData.WIDE)) * 11.0
		Shade.oval(e, v.p + Vector2(2, 3) - up * .25, 7.5 if apart else 10.0, 1.0)
		v.h = high
	for v in all:
		var p: Vector2 = v.p + up + Vector2(-.6, -1) * float(v.h)
		vole(e, p, v.a, v.c, v.n, 1.0 + v.h * .012, e.frozen > 0)
		if apart: Hits.round_(p, 7.5)
	if apart: return
	var n: int = w.voles.size()
	var r := HuntData.WIDE * lerpf(.6, 1.0, float(n) / HuntData.MANY)
	Hits.round_(up, r * .72)
	for i in 6: Hits.round_(up + Vector2.from_angle(TAU * i / 6) * r * .55, r * .42)


## What the drawing is turned by before anything of its own (its picture is stuck to the page askew).
static var askew := Transform2D()

static func vole(ci: CanvasItem, p: Vector2, a: float, c: int, n: int, k := 1.0, cold := false) -> void:
	var col: Color = Color("#f3ece0") if c < 0 else FUR[c]
	if cold: col = col.lerp(Color("#cdeaf8"), .6)
	var f := Vector2.from_angle(a)
	var s := f.orthogonal()
	var tail := p - f * 7 * k
	var wag := sin(Run.time * 11 + n) * 2.5
	ci.draw_polyline(PackedVector2Array([tail, tail - f * 5 + s * wag * .5, tail - f * 9 + s * wag]), Color("#2c1f18"), 1.8, true)
	ci.draw_set_transform_matrix(askew * Transform2D(a, Vector2(1.45, 1.0) * k, 0, p))
	ci.draw_circle(Vector2.ZERO, 6.4, Color("#22170f"), true, -1, true)
	ci.draw_circle(Vector2.ZERO, 5.3, col, true, -1, true)
	ci.draw_circle(Vector2(-1.2, -1.4), 2.7, col.lightened(.16), true, -1, true)
	ci.draw_set_transform_matrix(askew)
	for m in [-1, 1]:
		ci.draw_circle(p + (f * 4.4 + s * m * 3.6) * k, 1.9 * k, col.darkened(.3) if c >= 0 else Color("#e8b8b0"), true, -1, true)
		ci.draw_circle(p + (f * 7.2 + s * m * 1.9) * k, .9 * k, Color("#140e0c") if c >= 0 else Color("#c03a4a"), true, -1, true)


# ---------------------------------------------------------------- on the ground

static func ground(v: Node2D) -> void:
	var w := Hunts.w
	var id: String = w.id
	var here := Rect2(Run.P.position - Vector2(1150, 720), Vector2(2300, 1440))
	for q in w.prints:
		if not here.has_point(q[0]): continue
		match id:
			"iron": _belly(v, q)
			"beats": _step(v, q)
			"heap": _many(v, q)
			"sickles": _three(v, q)
			"deaf": if not Deaf.busy(): DeafArt.slab(v, q[0], q[1], 1.0, int(q[2] * 400))
	var h := Hunts.place(id)
	for i in h.signs.size():
		var p := Hunts.sq(h.signs[i])
		if here.has_point(p): _sign(v, id, i, p)
	if id == "beats": for q in h.pools: _pool(v, Hunts.sq(q), q[2])
	if id == "deaf": return DeafArt.ground(v)
	for b in w.bits: _bit(v, id, b)
	if id == "heap" and w.lead:      # (where they came from: nothing marks it but their own prints, thick there)
		for i in 26: v.draw_circle(Hunts.shore() + Vector2.from_angle(i * 2.4) * 12 * sqrt(i), 2.4, Color(.16, .11, .08, .4), true, -1, true)


## Iron dragged along: a groove between two rows of toes; hot, near the start and past the fire, the ground is scorched.
static func _belly(v: Node2D, q: Array) -> void:
	var p: Vector2 = q[0]
	var f := Vector2.from_angle(q[1])
	var s := f.orthogonal()
	var warm: bool = q[2] < .12 or q[2] > .55 and q[2] < .7
	v.draw_line(p - f * 15, p + f * 15, Color(.10, .06, .05, .34 if warm else .22), 17, true)
	v.draw_line(p - f * 15 + s * 9, p + f * 15 + s * 9, Color(1, .93, .84, .16), 2, true)
	var o: Vector2 = p + s * q[3] * 27
	for t in 4: v.draw_circle(o + f * (5 - absf(t - 1.5) * 1.5) + s * (t - 1.5) * 4.6, 2.5, Color(.10, .06, .05, .55), true, -1, true)
	v.draw_circle(o - f * 3, 4.6, Color(.10, .06, .05, .42), true, -1, true)


static func _step(v: Node2D, q: Array) -> void:
	var p: Vector2 = q[0]
	var f := Vector2.from_angle(q[1])
	var s := f.orthogonal()
	var o: Vector2 = p + s * q[3] * 11
	var snow: bool = p.x < HuntData.SNOW * T
	var c := Color(.16, .30, .44, .42) if snow else Color(.88, .97, 1, .75)
	v.draw_colored_polygon(PackedVector2Array([o + f * 9, o + s * 5 + f, o + s * 3 - f * 7, o - s * 3 - f * 7, o - s * 5 + f]), c)
	for t in [-1, 0, 1]: v.draw_line(o + f * 7 + s * t * 4, o + f * 14 + s * t * 6, c, 2, true)


static func _many(v: Node2D, q: Array) -> void:
	var p: Vector2 = q[0]
	var f := Vector2.from_angle(q[1])
	var s := f.orthogonal()
	var o: Vector2 = p + s * q[3] * 32
	var g := absi(int(p.x * 3 + p.y))
	var pads := [[Vector2(-6, 0), 17.0], [Vector2(17, -13), 7.0], [Vector2(21, 0), 7.5], [Vector2(17, 13), 7.0]]
	for b in pads:
		var c: Vector2 = o + f * b[0].x + s * b[0].y
		v.draw_circle(c, b[1], Color(.14, .10, .07, .16), true, -1, true)
		for i in int(b[1] * 1.3):
			var a := i * 2.4 + g
			v.draw_circle(c + Vector2.from_angle(a) * b[1] * sqrt((i + .5) / (b[1] * 1.3)), 1.5, Color(.12, .08, .06, .6), true, -1, true)


## Three abreast, and light.
static func _three(v: Node2D, q: Array) -> void:
	var f := Vector2.from_angle(q[1])
	var s := f.orthogonal()
	for k in 3: _paw(v, q[0] + s * ((k - 1) * 17 + q[3] * 3.5) + f * (k % 2) * 9, q[1], .5)
static func _paw(v: Node2D, p: Vector2, a: float, k: float, c := Color(.13, .09, .06)) -> void:
	v.draw_circle(p, 2.7, Color(c, k), true, -1, true)
	for i in 4: v.draw_circle(p + Vector2.from_angle(a + (i - 1.5) * .5) * 4.9, 1.2, Color(c, k), true, -1, true)


static func _blot(v: Node2D, c: Vector2, r: float, col: Color, seed_ := 0) -> void:
	v.draw_colored_polygon(Pulse._rough(c, r, seed_), col)


static func _sign(v: Node2D, id: String, i: int, p: Vector2) -> void:
	match id + str(i):
		"iron0":
			for k in 9:
				var o := p + Vector2(OrbFX.rnd(k) * 90 - 45, OrbFX.rnd(k + 20) * 60 - 20)
				v.draw_circle(o + Vector2(1.5, 2), 4.6 + 3 * OrbFX.rnd(k + 5), Color(0, 0, 0, .3), true, -1, true)
				v.draw_circle(o, 4.2 + 3 * OrbFX.rnd(k + 5), Color("#2b2c32"), true, -1, true)
				v.draw_circle(o - Vector2(1.2, 1.4), 2.2 + 1.4 * OrbFX.rnd(k + 5), Color("#aab3bb"), true, -1, true)
		"iron1":
			for k in 5: _rock(v, p + Vector2([-20, 12, 34, -44, 2][k], [-6, -16, 8, 12, 16][k]), [24.0, 20.0, 14.0, 13.0, 15.0][k], k)
			for k in 4: v.draw_polyline(PackedVector2Array([p + Vector2(-38 + k * 9, -20), p + Vector2(-24 + k * 9, -4), p + Vector2(-18 + k * 10, 14)]), Color("#b05a2c"), 2.6, true)
		"iron2":
			_blot(v, p, 34, Color(.08, .06, .06, .5), 3)
			_blot(v, p, 23, Color("#8d867f"), 5)
			for k in 7:
				var a := k * .9
				v.draw_line(p + Vector2.from_angle(a) * 8, p + Vector2.from_angle(a + .2) * 31, INK, 9, true)
				v.draw_line(p + Vector2.from_angle(a) * 9, p + Vector2.from_angle(a + .2) * 29, Color("#4a3a30"), 5.4, true)
			for k in 8: _rock(v, p + Vector2.from_angle(k * TAU / 8 + .3) * (42 + 16 * OrbFX.rnd(k)), 7, k + 9)
		"iron3", "beats3", "deaf3", "sickles3", "sickles4": pass
		"sickles0":      # a boot on its side, open down the leg
			var pts := PackedVector2Array([Vector2(-9, -24), Vector2(8, -25), Vector2(8, 0), Vector2(20, 6), Vector2(22, 14), Vector2(-9, 15)])
			var xf := Transform2D(.7, p)
			Shade.shape(v, Transform2D(0, Vector2(4, 6)) * (xf * pts))
			_shard(v, xf * pts, Color("#6a4730"), INK, 2.6)
			_shard(v, xf * PackedVector2Array([Vector2(-11, 13), Vector2(23, 13), Vector2(23, 17), Vector2(-11, 17)]), Color("#3a2a20"), INK, 1.6)
			v.draw_colored_polygon(xf * PackedVector2Array([Vector2(-2, -25), Vector2(4, -25), Vector2(1, -2)]), INK)
			v.draw_line(xf * Vector2(-6, -21), xf * Vector2(-6, 8), Color("#8f6546"), 2.4, true)
		"sickles1":
			for k in 3: for s in 5: _paw(v, p + Vector2(-34 + s * 17, (k - 1) * 17 + 3 * sin(s * 2.0 + k)), PI, .7)
			for k in 16: v.draw_line(p + Vector2.from_angle(k * .39) * (46 + 7 * OrbFX.rnd(k)), p + Vector2.from_angle(k * .39 + .22) * (52 + 9 * OrbFX.rnd(k)), Color(.20, .15, .08, .4), 2, true)
		"sickles2":
			_rock(v, p, 19, 4)
			for q in [[-5, -7, 6.0], [2, -4, 5.0], [8, 1, 3.4], [-9, -1, 3.0]]: v.draw_circle(p + Vector2(q[0], q[1]), q[2], Color("#7fb07a"), true, -1, true)
			v.draw_circle(p + Vector2(-6, -9), 2, Color("#c4e2b4"), true, -1, true)
			_paw(v, p + Vector2(27, 10), 2.6, .55, Color("#5c9560"))
		"deaf0", "deaf1", "deaf2": DeafArt.sign_(v, i, p)
		"beats0":
			var pts := PackedVector2Array([p + Vector2(-34, -24), p + Vector2(8, -30), p + Vector2(4, -17), p + Vector2(15, -11), p + Vector2(8, -2), p + Vector2(19, 7), p + Vector2(12, 24), p + Vector2(-30, 22)])
			Shade.shape(v, Transform2D(0, Vector2(9, 12)) * pts)
			_shard(v, pts, Color("#5fb2dd"), Color("#1d4a6c"), 2.6)
			v.draw_line(p + Vector2(-26, -16), p + Vector2(-4, -20), Color("#d9f4ff"), 3, true)
			for k in 7: _shard(v, _tri(p + Vector2(30 + 26 * OrbFX.rnd(k), -22 + 48 * OrbFX.rnd(k + 9)), 5, k), Color("#a9dcf2"), Color("#1d4a6c"), 1.4)
		"beats1": for k in 3: _frost_ring(v, p, 26.0 + 22 * k, .75 - k * .15)
		"beats2":
			_blot(v, p, 46, Color("#4f7f9c"), 4)
			_blot(v, p, 42, Color("#d5eef8"), 4)
			v.draw_set_transform(p, .7, Vector2.ONE)
			for a in [BODY, ARM, LEG, HEAD]: for m: float in [-1.0, 1.0]: v.draw_colored_polygon(_pts(a, m), Color("#5b93b4"))
			v.draw_set_transform(Vector2.ZERO)
			for k in 6: _shard(v, _tri(p + Vector2.from_angle(k * 1.1) * (44 + 14 * OrbFX.rnd(k)), 7, k + 3), Color("#eefaff"), Color("#4f7f9c"), 1.6)
		"heap0": for k in 90: v.draw_circle(p + Vector2.from_angle(k * 2.4) * 6.2 * sqrt(k), 1.7, Color(.12, .08, .06, .55), true, -1, true)
		"heap1":
			_blot(v, p, 58, Color(.30, .24, .13, .5), 2)
			for k in 70: v.draw_circle(p + Vector2.from_angle(k * 2.4) * (18 + 4.4 * sqrt(k)), 1.6, Color(.12, .08, .06, .5), true, -1, true)
			for k in 11: v.draw_line(p + Vector2.from_angle(k * .57) * 9, p + Vector2.from_angle(k * .57) * 17 + Vector2(0, -3), Color("#7a9a4a"), 2.2, true)
			_rock(v, p, 11, 2)
		"heap2":
			v.draw_line(p + Vector2(-22, 4), p + Vector2(-46, 17), INK, 13, true)
			v.draw_line(p + Vector2(-22, 4), p + Vector2(-44, 16), Color("#b4562a"), 9, true)
			v.draw_circle(p + Vector2(-47, 18), 5, Color("#efe6d8"), true, -1, true)
			for q in [[Vector2(-12, 6), Vector2(-16, 22)], [Vector2(-4, 8), Vector2(-2, 24)], [Vector2(12, 6), Vector2(20, 20)], [Vector2(17, 2), Vector2(29, 14)]]:
				v.draw_line(p + q[0], p + q[1], INK, 6.5, true)
				v.draw_line(p + q[0], p + q[1], Color("#6e2f18"), 3.6, true)
			v.draw_set_transform(p, -.12, Vector2(2.1, 1))
			v.draw_circle(Vector2.ZERO, 12.4, INK, true, -1, true)
			v.draw_circle(Vector2.ZERO, 10.8, Color("#b4562a"), true, -1, true)
			v.draw_set_transform(Vector2.ZERO)
			_shard(v, PackedVector2Array([p + Vector2(20, -12), p + Vector2(24, -19), p + Vector2(31, -12), p + Vector2(46, -6), p + Vector2(31, 1), p + Vector2(20, 2)]), Color("#c4683a"), INK, 2.2)
			for k in 22: v.draw_circle(p + Vector2(OrbFX.rnd(k) * 40 - 20, OrbFX.rnd(k + 40) * 16 - 8), 1.4, Color("#5e1512"), true, -1, true)
		"heap3":
			for k in 60: v.draw_circle(p + Vector2(26, 10) + Vector2.from_angle(k * 2.4) * 3.4 * sqrt(k), 1.8, Color("#dcb766"), true, -1, true)
			Shade.oval(v, p + Vector2(4, 5), 19)
			_shard(v, PackedVector2Array([p + Vector2(-22, -12), p + Vector2(2, -17), p + Vector2(17, -7), p + Vector2(14, 1), p + Vector2(20, 9), p + Vector2(3, 17), p + Vector2(-20, 12), p + Vector2(-27, 3), p + Vector2(-34, 6), p + Vector2(-34, -5), p + Vector2(-27, -2)]), Color("#b0935f"), INK, 2.6)
			v.draw_line(p + Vector2(-14, -8), p + Vector2(6, -10), Color("#d0b684"), 3, true)
			for k in 30: v.draw_circle(p + Vector2(OrbFX.rnd(k) * 120 - 70, OrbFX.rnd(k + 60) * 90 - 45), 1.6, Color(.12, .08, .06, .5), true, -1, true)


static func _tri(p: Vector2, r: float, n: int) -> PackedVector2Array:
	var a := n * 1.9
	return PackedVector2Array([p + Vector2.from_angle(a) * r * 1.4, p + Vector2.from_angle(a + 2.2) * r, p + Vector2.from_angle(a + 4.0) * r])
static func _rock(v: Node2D, p: Vector2, r: float, n: int) -> void:
	_blot(v, p + Vector2(3, 4), r + 1, Color(0, 0, 0, .3), n)
	_blot(v, p, r + 2, INK, n)
	_blot(v, p, r, Color("#7d7872"), n)
	_blot(v, p - Vector2(r, r) * .2, r * .58, Color("#99948d"), n + 1)
static func _frost_ring(v: Node2D, p: Vector2, r: float, k: float) -> void:
	for i in 26:
		var a := TAU * i / 26 + r
		var o := p + Vector2.from_angle(a) * (r + 4 * sin(i * 2.7))
		v.draw_line(o - Vector2.from_angle(a + 1.2) * 5, o + Vector2.from_angle(a + 1.2) * 5, Color(.86, .96, 1, k), 2.2, true)


## Water of the thaw; white and hard for a while after each beat.
static func _pool(v: Node2D, p: Vector2, r: float) -> void:
	var ago: float = Run.time - Hunts.w.stiff
	var set_ := clampf(1 - (ago - HuntData.STIFF_POOL) / .5, 0, 1) if ago < HuntData.STIFF_POOL + .5 else 0.0
	if ago < .2: set_ = ago / .2
	var n := int(p.x)
	_blot(v, p, r + 5, Color("#4a4436", .55), n)
	_blot(v, p, r, Color("#3f7fa6").lerp(Color("#d9f1fa"), set_), n)
	_blot(v, p + Vector2(-r, -r) * .12, r * .66, Color("#5b9dc2").lerp(Color("#f0fbff"), set_), n + 2)
	if set_ < .5:
		for i in 3:
			var q := fposmod(Run.time * .35 + i / 3.0, 1.0)
			v.draw_arc(p + Vector2(OrbFX.rnd(i + n) - .5, OrbFX.rnd(i + n + 3) - .5) * r * .6, 4 + 16 * q, 0, TAU, 18, Color(.88, .97, 1, .55 * (1 - q)), 1.8, true)
	else: for i in 5:
		var a := OrbFX.rnd(n + i) * TAU
		v.draw_line(p + Vector2.from_angle(a) * r * .15, p + Vector2.from_angle(a + .4) * r * .7, Color("#7fb6d2", .7), 1.6, true)


static func _bit(v: Node2D, id: String, b: Dictionary) -> void:
	var k := minf(1, b.t)
	if id == "heap":
		v.draw_set_transform(b.p, b.a + PI, Vector2(1.4, 1))
		v.draw_circle(Vector2.ZERO, 6, Color("#22170f", k), true, -1, true)
		v.draw_circle(Vector2.ZERO, 5, Color(FUR[b.c].darkened(.25), k), true, -1, true)
		return v.draw_set_transform(Vector2.ZERO)
	var iron := id == "iron"
	var pts := _tri(b.p, 8 + 4 * sin(b.a * 7), int(b.a * 10))
	v.draw_colored_polygon(pts, Color(Color("#6d7680") if iron else Color("#c4e9f6"), k))
	pts.append(pts[0])
	v.draw_polyline(pts, Color(INK if iron else Color("#2f6486"), k), 2, true)


# ---------------------------------------------------------------- over everything

static func over(v: Node2D) -> void:
	var w := Hunts.w
	if w.id == "deaf": return DeafArt.over(v)
	if w.ring >= 0 and w.e != null and is_instance_valid(w.e):
		var r: float = HuntData.BEAT_R * (1 - pow(1 - w.ring, 2))
		var c := Color("#e9fbff")
		v.draw_arc(w.e.position, r, 0, TAU, 64, Color(c, 1 - w.ring), 5, true)
		v.draw_arc(w.e.position, r * .9, 0, TAU, 64, Color("#7fd0f4", .7 * (1 - w.ring)), 3, true)
	for q in w.off:
		var k := minf(1, q.t / .8)
		if k <= 0: continue
		match q.what:
			"vole": if q.t > .2: vole(v, q.p, q.a, q.c, int(q.t * 0 + q.p.x) % 7)
			"imp":
				var from := ForgeFoes.cell("imp", ForgeFoes.at("imp", "walk", Run.time * 1.4))
				var t := ForgeFoes.pic("imp")
				v.draw_set_transform(q.p, q.a + PI / 2, Vector2.ONE * T / ForgeFoes.px("imp") * HuntData.IRON_SCALE * .92)
				v.draw_texture_rect_region(t, Rect2(-from.size / 2, from.size), from, Color(1, .86, .7, k))
				v.draw_set_transform(Vector2.ZERO)
			"rimeling":
				v.draw_set_transform(q.p, q.a + PI / 2, Vector2.ONE * .62)
				ice(v, Run.time * 16, -1.0)
				v.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- on your back

static func load_(v: Node2D, id: String) -> void:
	var k: float = Adventurers.mine(id).get("k", 1.0)
	if id == "ember":
		v.draw_circle(Vector2(0, 3), 13, INK, true, -1, true)
		v.draw_circle(Vector2(0, 3), 11.2, Color("#8a5a3c"), true, -1, true)
		v.draw_circle(Vector2(0, 3), 8.6, Color("#5f5a58"), true, -1, true)
		var c := Color("#4a2018").lerp(Color("#ff8a30"), k)
		var beat := .5 + .5 * sin(Run.time * (3 + 9 * (1 - k)))
		v.draw_circle(Vector2(0, 3), 5.6, INK, true, -1, true)
		v.draw_circle(Vector2(0, 3), 4.8, c.lerp(Color("#ffc060"), beat * k * .6), true, -1, true)
		v.draw_circle(Vector2(-1.2, 1.8), 2.2, Color("#ffe6a0", k), true, -1, true)
		if Adventurers.w.get("blowing", false): for i in 4:
			var q := fposmod(Run.time * 1.8 + i * .25, 1.0)
			v.draw_circle(Vector2(sin(i * 3.0) * 6, 3 - q * 20), 1.8 * (1 - q), Color("#ffd27a"), true, -1, true)
		return
	var h := lerpf(5.0, 13.0, k)
	v.draw_rect(Rect2(-15, -7, 30, 22), INK)
	v.draw_rect(Rect2(-13, -5, 26, 18), Color("#c9a858"))
	for i in 7: v.draw_line(Vector2(-12 + i * 4, -4), Vector2(-10 + i * 3.6, 12), Color("#9a7a38"), 1.4, true)
	_shard(v, PackedVector2Array([Vector2(-h, 4 - h * .55), Vector2(h * .9, 4 - h * .6), Vector2(h, 4 + h * .5), Vector2(-h * .92, 4 + h * .55)]), Color("#9fdcf2"), Color("#1d4a6c"), 1.8)
	v.draw_line(Vector2(-h * .6, 4 - h * .2), Vector2(h * .1, 4 - h * .3), Color("#eefbff"), 2, true)
	if Run.zone != null and k < .95: for i in 2:
		var q := fposmod(Run.time * .9 + i * .5, 1.0)
		v.draw_circle(Vector2(-8 + i * 15, 14 + q * 7), 1.7 * (1 - q), Color("#7fc4e8"), true, -1, true)


# ---------------------------------------------------------------- in the bestiary

## Those that have no picture of their own, as you would draw them from above; without colour until you understand them.
static func page(c: CanvasItem, id: String, at: Vector2, r: float) -> void:
	if id == "beatling":
		c.draw_set_transform_matrix(askew * Transform2D(0, Vector2.ONE * r / 36.0, 0, at + Vector2(0, r * .06)))
		ice(c, .6, .55)
		return c.draw_set_transform_matrix(askew)
	if id == "deaf": return DeafArt.page(c, at, r)
	for i in range(HuntData.MANY - 1, -1, -1):
		var q := Vector2.from_angle(i * 2.39996) * r * .9 * sqrt((i + .5) / HuntData.MANY)
		vole(c, at + q, sin(i * 2.7) * .5 - PI / 2, -1 if i in [2, 5] else i % 4, i, r / 62.0)

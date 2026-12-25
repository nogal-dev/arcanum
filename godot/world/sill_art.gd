class_name SillArt
## How "One single stone" looks (v0.121): the sill in the capital's gate, one for each way it can have come; the bed with its nine
## wedges; the six the capital never fetched, and the dust on them; and what is left where a Quiet One stood. The big block is the
## Cartographer's (tools/carto/quarry.py sill); the five sills are stand-ins until its own arrive.

const T := 48.0
## How big the Cartographer's block is in its picture (squares), and drawn to fill the four by two and a half it stands for.
const ART := Vector2(3.61, 2.11)
const K := 1.1
const RED := Color("#8e2f22")
const LINE := Color("#1f1c18")
## Where the Cartographer's cracked block is cracked: parts of its width and height.
const CRACK := [[.40, 0.0], [.46, .34], [.5, .47], [.5, .66], [.55, .79], [.57, 1.0]]


static func _pic(ci: CanvasItem, n: String, at: Vector2, a: float, k := 1.0, tone := Color.WHITE, shade := Vector2.ZERO) -> void: QuarrySecrets._pic(ci, n, at, a, k, tone, shade)
static func _crack(k := 1.0) -> PackedVector2Array: return PackedVector2Array(CRACK.map(func(q): return (Vector2(q[0], q[1]) - Vector2(.5, .5)) * ART * K * T * k))
static func _rough(size: Vector2, by: float, seed_: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var c := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i in 4:
		for j in 7:
			var p: Vector2 = (c[i] as Vector2).lerp(c[(i + 1) % 4], j / 7.0) * size / 2
			pts.append(p + Vector2(Effects.hh(i * 7.3 + j * 1.7 + seed_) - .5, Effects.hh(i * 3.1 + j * 2.9 + seed_ + 40) - .5) * by)
	return pts
static func _shut(p: PackedVector2Array) -> PackedVector2Array:
	var out := p.duplicate()
	out.append(p[0])
	return out


# ---------------------------------------------------------------- the capital's gate

static func gate(ci: Sill) -> void:
	var s := Sill.state()
	var at := Sill.sill_at()
	var turn := PI / 2
	var how := Sill.how() if s in ["laid", "done"] else "old"
	# the bed it lies in, in the cobbles; and, if it has gone for a walk, the hole it leaves behind
	ci.draw_set_transform(SillData.SILL, turn)
	ci.draw_colored_polygon(_rough(ART * K * T + Vector2(11, 11), 4, 3), Color("#2a2724"))
	if how == "quiet":
		ci.draw_colored_polygon(_rough(SillData.SIZE * T + Vector2(4, 4), 6, 8), Color("#3a3128"))
		for i in 26: ci.draw_circle(Vector2(Effects.hh(i * 1.3) - .5, Effects.hh(i * 2.7 + 9) - .5) * SillData.SIZE * T * .9, 2 + 3 * Effects.hh(i + 3.0), Color("#52463a"))
		_leaves(ci, at)
		_drag(ci, at)
	match how:
		"old": _split(ci, at, turn, Color(.66, .64, .61), 7.0, true)
		"quiet": _quiet(ci, at)
		_:
			var tone := Color(.9, .88, .84)
			if Sill.split(): _split(ci, at, turn, tone, 5.0, false)
			else:
				_pic(ci, "big-loose", at, turn, K, tone)
				if not Sill._g("good", true):
					ci.draw_set_transform(at, turn)
					ci.draw_polyline(_crack(), Color("#5d564a", .55), 1.2, true)
			if how == "cut" and Sill._g("good", true): _signed(ci, at, turn)
			elif how == "found": _marks(ci, at, turn, int(Sill._g("number", 31)), "arch", .5)
	ci.draw_set_transform(Vector2.ZERO)
	if Sill.fresh(): for q in SillData.STACKS: _pic(ci, q[3], Vector2(q[0], q[1]), deg_to_rad(q[2]), q[4], Color(.93, .91, .87), Vector2(5, 7))


## In two, leaning toward each other, with the ruts that run into the gap.
static func _split(ci: CanvasItem, at: Vector2, turn: float, tone: Color, gap: float, worn: bool) -> void:
	_pic(ci, "big-cracked", at, turn, K, tone)
	ci.draw_set_transform(at, turn)
	var c := _crack()
	var wide := PackedVector2Array()
	for i in c.size(): wide.append(c[i] - Vector2(gap * (.5 + .4 * Effects.hh(i * 2.1)), 0))
	for i in range(c.size() - 1, -1, -1): wide.append(c[i] + Vector2(gap * (.5 + .4 * Effects.hh(i * 3.7 + 5)), 0))
	for s in [-1, 1]:
		var lean := PackedVector2Array()
		for p in c: lean.append(p)
		for i in range(c.size() - 1, -1, -1): lean.append(c[i] + Vector2(s * 30, 0))
		ci.draw_colored_polygon(lean, Color(0, 0, 0, .16))
	ci.draw_colored_polygon(wide, Color("#15120f"))
	ci.draw_polyline(_shut(wide), LINE, 1.6, true)
	if worn:
		for x in [-46.0, 40.0]:
			for k in 3: ci.draw_line(Vector2(x + k * 1.5, -SillData.SIZE.y * T / 2 + 2), Vector2(x + 3 - k * 1.5, SillData.SIZE.y * T / 2 - 2), Color(.1, .08, .06, .2), 9 - k * 3.0, true)
		for i in 9: ci.draw_circle(Vector2(Effects.hh(i * 1.9) - .5, Effects.hh(i * 4.1 + 2) - .5) * SillData.SIZE * T * .85, 1.4 + 1.6 * Effects.hh(i + 7.0), Color(.12, .1, .08, .5))


## A wedge and a J, in the corner.
static func _signed(ci: CanvasItem, at: Vector2, turn: float) -> void:
	ci.draw_set_transform(at + Vector2(-36, 78), 0)
	for by in [[Vector2(.8, .9), Color(1, 1, 1, .5)], [Vector2.ZERO, Color("#2c2721")]]:
		var o: Vector2 = by[0]
		ci.draw_polyline(PackedVector2Array([Vector2(-9, -6) + o, Vector2(-3, -6) + o, Vector2(-6, 7) + o, Vector2(-9, -6) + o]), by[1], 1.7, true)
		ci.draw_polyline(PackedVector2Array([Vector2(2, -6) + o, Vector2(8, -6) + o, Vector2(6, -6) + o, Vector2(6, 3) + o, Vector2(4.4, 6) + o, Vector2(1.6, 6) + o, Vector2(.4, 3.4) + o]), by[1], 1.7, true)


## Its number and what it is for, in red paint; a the more or less there is left of it.
static func _marks(ci: CanvasItem, at: Vector2, turn: float, n: int, mark: String, a: float) -> void:
	ci.draw_set_transform(at, turn)
	var c := Color(RED, a)
	ci.draw_string(Look.BODY_BOLD, Vector2(22, 16), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, c)
	var m := Vector2(-60, 4)
	if mark.contains("arch"):
		ci.draw_arc(m, 14, PI, TAU, 16, c, 4, true)
		for x in [-14, 14]: ci.draw_line(m + Vector2(x, 0), m + Vector2(x, 15), c, 4, true)
	else:
		for y in [-7, 5]:
			var w := PackedVector2Array()
			for i in 17: w.append(m + Vector2(-20 + i * 2.5, y + sin(i / 16.0 * TAU * 1.5) * 5))
			ci.draw_polyline(w, c, 4, true)
	if mark.contains("cross"):
		for s in [-1, 1]: ci.draw_line(Vector2(-29, -19 * s), Vector2(9, 21 * s), Color(RED, a * 1.1), 5.5, true)


## Dark, without a straight edge, with its spiral and its moss.
static func _quiet(ci: CanvasItem, at: Vector2) -> void:
	ci.draw_set_transform(at, PI / 2 + .02)
	var s := SillData.SIZE * T
	var rim := PackedVector2Array()
	for i in 22:
		var a := TAU * i / 22
		var u := Vector2(cos(a), sin(a))
		# (between an oval and a slab)
		var k := 1.0 / pow(pow(absf(u.x), 5) + pow(absf(u.y), 5), .2)
		rim.append(u * k * s / 2 * (.95 + .09 * Effects.hh(i * 1.9 + 4)))
	var low := PackedVector2Array()
	for p in rim: low.append(p + Vector2(4, -4))
	ci.draw_colored_polygon(low, Color(0, 0, 0, .35))
	ci.draw_colored_polygon(rim, Color("#54535e"))
	var top := PackedVector2Array()
	for i in rim.size(): top.append(rim[i] * (.8 + .06 * Effects.hh(i * 2.3)))
	for i in rim.size():
		var j := (i + 1) % rim.size()
		var lit := (rim[i] + rim[j]).normalized().rotated(PI / 2).dot(Vector2(-.7, -.7))
		ci.draw_colored_polygon(PackedVector2Array([rim[i], rim[j], top[j], top[i]]), Color("#6d6c78").lerp(Color("#3d3c47"), .5 - .5 * lit))
	ci.draw_colored_polygon(top, Color("#5f5e6a"))
	for i in 34: ci.draw_circle(Vector2(Effects.hh(i * 1.7 + 2) - .5, Effects.hh(i * 3.3 + 6) - .5) * s * .74, .8 + 1.2 * Effects.hh(i + 1.0), Color("#45444f", .8))
	for by in [[Vector2(1, 1.4), Color("#858492", .6)], [Vector2.ZERO, Color("#2f2e38")]]:
		var sp := PackedVector2Array()
		for i in 46:
			var a := i * .34
			sp.append(Vector2(-14, 2) + Vector2.from_angle(a) * (2 + a * 2.15) + by[0])
		ci.draw_polyline(sp, by[1], 2.6, true)
	for i in 30:
		var a := TAU * Effects.hh(i * 5.1)
		var p := Vector2(cos(a) * s.x * .43, sin(a) * s.y * .41) * (.8 + .2 * Effects.hh(i * 2.2))
		ci.draw_circle(p, 2.5 + 5 * Effects.hh(i * 1.3 + 8), Color("#5f7038").lerp(Color("#7d8b4a"), Effects.hh(i * 3.9)) * Color(1, 1, 1, .85))
	ci.draw_polyline(_shut(rim), LINE, 2.4, true)


## The gate's two leaves, against it.
static func _leaves(ci: CanvasItem, at: Vector2) -> void:
	ci.draw_set_transform(Vector2.ZERO)
	for s in [-1, 1]:
		var hinge: Vector2 = SillData.SILL + Vector2(-112, s * 142)
		var a := (at + Vector2(-58, s * 92) - hinge).angle()
		var u := Vector2.from_angle(a)
		ci.draw_line(hinge + Vector2(4, 5), hinge + u * 126 + Vector2(4, 5), Color(0, 0, 0, .3), 13)
		ci.draw_line(hinge - u * 2, hinge + u * 127, LINE, 14)
		ci.draw_line(hinge, hinge + u * 125, Color("#6f4d2c"), 10)
		ci.draw_line(hinge + u.orthogonal() * 2.5, hinge + u * 125 + u.orthogonal() * 2.5, Color("#8a6438"), 2)
		for k in 3: ci.draw_line(hinge + u * (22 + 40 * k) - u.orthogonal() * 6, hinge + u * (22 + 40 * k) + u.orthogonal() * 6, Color("#3b3a40"), 4)


static func _drag(ci: CanvasItem, at: Vector2) -> void:
	ci.draw_set_transform(Vector2.ZERO)
	var by := SillData.SILL.x - at.x
	if by < 4: return
	for i in 9:
		var y := at.y - 84 + i * 21 + 6 * Effects.hh(i * 2.9)
		ci.draw_line(Vector2(at.x + 40, y), Vector2(SillData.SILL.x + 50, y + 3 * Effects.hh(i + 2.0)), Color(.12, .1, .08, .35), 3, true)


# ---------------------------------------------------------------- the quarry

static func hill(ci: Sill) -> void:
	for i in SillData.STONES.size(): _one_of_six(ci, i)
	if Colossus.works(): _bank(ci)
	if Sill._g("cut", "") == "bench": _pic(ci, "big-cracked", Sill.sq(SillData.BENCH), deg_to_rad(SillData.BENCH[2]), K, Color(1.02, 1.0, .96), Vector2(6, 9))
	if Sill.broken(): _hole(ci)
	elif ci.fell > 0:
		var at := Sill.sq(SillData.QUIET)
		for i in ci.fell: ci.draw_arc(at, 24.0 + i * 4, .6 + i * .3, 3.4 + i * .5, 20, Color("#1c140d", .55), 5 + i * 1.5, true)


static func _one_of_six(ci: Sill, i: int) -> void:
	var q: Array = SillData.STONES[i]
	var at := Sill.sq(q)
	var turn := deg_to_rad(q[2])
	if Sill.taken(i) and ci.leaving == "":
		# the ground it kept dry for twenty years
		ci.draw_set_transform(at, turn)
		ci.draw_colored_polygon(_rough(SillData.SIZE * T, 9, i), Color("#6f6450", .5))
		ci.draw_colored_polygon(_rough(SillData.SIZE * T * .9, 12, i + 5), Color("#8f8268", .5))
		ci.draw_set_transform(Vector2.ZERO)
		for k in 2: _pic(ci, "roller", at + Vector2(118 + k * 26, 20 - k * 34), 1.4 + k * .3)
		return
	_pic(ci, "big-rollers" if Sill.taken(i) else "big-loose", at, turn, K, Color(.95, .93, .89), Vector2(6, 9))
	_marks(ci, at, turn, q[3], q[4], .72)
	if Sill.taken(i):
		ci.draw_arc(Vector2(40, 6), 30, 0, TAU, 28, Color("#f2efe6", .8), 3, true)
	# the dust: it dances where the stone sings, and lies where it doesn't
	var n: Dictionary = ci.knock
	if n.get("i", -1) == i:
		var a: float = clampf(1 - (n.t - 1.8) / .8, 0, 1)
		var crack: float = 99.0 if i == Sill._d().sound else q[5]
		for k in 90:
			var p := Vector2(Effects.hh(k * 1.31 + i) - .5, Effects.hh(k * 2.17 + i * 3) - .5) * SillData.SIZE * T * .94
			var near := clampf(absf(p.x / T - crack) / 1.1, 0, 1)
			# (and in a crack it goes in, and stays)
			if near < 1: p.x = lerpf(crack * T + sin(p.y * .13) * 4, p.x, lerpf(1, near, minf(1, n.t * 1.6)))
			var hop: float = absf(sin(n.t * (17 + 7 * Effects.hh(k * 3.3)) + k)) * 9 * n.r * near * exp(-n.t * 1.5 / maxf(n.r, .15))
			if hop > .6: ci.draw_circle(p + Vector2(hop * .3, hop * .4), 1.3, Color(0, 0, 0, .22 * a))
			ci.draw_circle(p - Vector2(0, hop), 1.7, Color("#fbf6e8", .9 * a))
	ci.draw_set_transform(Vector2.ZERO)


## The bed: a trench round three sides, and nine wedges along the fourth.
static func _bank(ci: Sill) -> void:
	var c := Sill.sq(SillData.BANK)
	var size: Vector2 = SillData.BANK_SIZE * T
	var k := SillData.BANK_SIZE.x / ART.x
	var cut: String = Sill._g("cut", "")
	var out := cut == "bench" or (Sill.how() == "cut" and ci.leaving == "")
	ci.draw_set_transform(c)
	# chips along its edges
	for i in 46:
		var e := i % 3
		var f := Effects.hh(i * 2.3)
		var p: Vector2 = [Vector2(-size.x / 2 - 18 - 14 * Effects.hh(i + 5.0), (f - .5) * size.y * 1.2), Vector2(size.x / 2 + 18 + 14 * Effects.hh(i + 5.0), (f - .5) * size.y * 1.2), Vector2((f - .5) * size.x * 1.15, size.y / 2 + 20 + 14 * Effects.hh(i + 6.0))][e]
		ci.draw_circle(p, 1.6 + 2.2 * Effects.hh(i * 4.7), Color("#b9b09c", .7))
	var pit := _rough(size + Vector2(26, 13), 5, 11)
	for i in pit.size(): pit[i] += Vector2(0, 7)
	var top := -size.y / 2 - 2
	for i in pit.size(): pit[i].y = maxf(pit[i].y, top)
	ci.draw_colored_polygon(pit, Color("#3b352c") if not out else Color("#4b4438"))
	ci.draw_polyline(_shut(pit), LINE, 2, true)
	if out:
		for i in 40: ci.draw_circle(Vector2((Effects.hh(i * 1.9) - .5) * size.x * .95, (Effects.hh(i * 3.7) - .5) * size.y * .9 + 6), 1.2 + 2 * Effects.hh(i + 2.0), Color("#6d6453", .8))
		ci.draw_rect(Rect2(-size.x / 2 - 10, top, size.x + 20, 11), Color("#8d8370"))
		for i in SillData.WEDGES: ci.draw_circle(Vector2((i - 4) * SillData.GAP, top + 9), 3.2, Color("#241f19"))
		ci.draw_set_transform(Vector2.ZERO)
		return
	ci.draw_set_transform(Vector2.ZERO)
	var free: float = minf(1, bank_t(ci.bank.get("loose", -1.0)) / .7) if Sill.looking() or Sill.how() == "cut" else 0.0
	if cut == "good" and ci.bank.get("loose", -1.0) < 0: free = 1.0
	var at := c + Vector2(0, 5 * free)
	if Sill.how() == "cut":
		_pic(ci, "big-rollers", at, 0, k, Color(.88, .86, .82))
	else: _pic(ci, "big-cracked" if cut == "cracked" else "big-loose", at, 0, k, Color(.88, .86, .82))
	# the line it comes away by, wider where they have drunk more
	var wet: Array = ci.bank.get("wet", [])
	if wet.is_empty(): return
	var y := c.y - size.y / 2 - 2
	for i in range(-1, SillData.WEDGES):
		var a: float = wet[maxi(i, 0)]
		var b: float = wet[mini(i + 1, SillData.WEDGES - 1)]
		var x0 := c.x + (i - 4) * SillData.GAP
		for j in 4:
			var f := j / 4.0
			ci.draw_line(Vector2(x0 + f * SillData.GAP, y + 2 * sin((i * 4 + j) * 1.9)), Vector2(x0 + (f + .25) * SillData.GAP, y + 2 * sin((i * 4 + j + 1) * 1.9)), Color("#17130f"), .8 + 3.6 * lerpf(a, b, f) + 3 * free, true)
	if cut in ["", "good"] and Sill.how() != "cut":
		for i in SillData.WEDGES: _wedge(ci, Sill.wedge(i), wet[i])
	# and where it is going, if one has drunk too much
	var pull: float = ci.bank.get("strain", 0.0)
	if ci.bank.get("on", false) and pull > .02:
		var from := Sill.wedge(ci.bank.to)
		var run := PackedVector2Array([from])
		for i in range(1, 9): run.append(from + Vector2(((c.x - from.x) * .25) * i / 8.0 + 7 * sin(i * 2.3 + ci.bank.to), size.y * pull * i / 8.0))
		ci.draw_polyline(run, Color("#17130f"), 1.4 + 2.6 * pull, true)


static func bank_t(v: float) -> float: return maxf(0, v)


## Oak: pale and thin when it is dry, dark and fat when it has drunk.
static func _wedge(ci: CanvasItem, p: Vector2, wet: float) -> void:
	if wet > .03: ci.draw_circle(p, 10 + 3 * wet, Color(.1, .1, .12, .3 * wet))
	var s := Vector2(9 + 5 * wet, 6 + 5 * wet)
	ci.draw_rect(Rect2(p - s / 2 - Vector2(1.5, 1.5), s + Vector2(3, 3)), LINE)
	ci.draw_rect(Rect2(p - s / 2, s), Color("#d3a866").lerp(Color("#6e4a28"), wet))
	ci.draw_line(p + Vector2(-s.x / 2 + 1.5, -.5), p + Vector2(s.x / 2 - 1.5, -.5), Color(0, 0, 0, .3), 1)


static func _hole(ci: CanvasItem) -> void:
	var at := Sill.sq(SillData.QUIET)
	# the grass it was dragged over, toward the road
	for i in 14:
		var p := at.lerp(at + Vector2(30, 150), i / 14.0).lerp((at + Vector2(30, 150)).lerp(at + Vector2(190, 250), i / 14.0), i / 14.0)
		var j := (i + 1) / 14.0
		var q := at.lerp(at + Vector2(30, 150), j).lerp((at + Vector2(30, 150)).lerp(at + Vector2(190, 250), j), j)
		ci.draw_line(p, q, Color(.24, .2, .1, .34 * (1 - i / 15.0)), 46, true)
	for r in [[27.0, "#3a2f20", .75], [21.0, "#221a11", .9], [14.0, "#120d08", .95]]:
		var pts := PackedVector2Array()
		for i in 18: pts.append(at + Vector2.from_angle(TAU * i / 18) * r[0] * (.84 + .3 * Effects.hh(i * 1.7 + 3)))
		ci.draw_colored_polygon(pts, Color(r[1], r[2]))


# ---------------------------------------------------------------- over the creatures

static func over(ci: CanvasItem, s: Sill) -> void:
	if s.get_parent() != Run.zone or Run.zone.id != QuarryData.ZONE: return
	if Sill.looking():
		var b := Sill.sq(SillData.BARREL)
		ci.draw_circle(b + Vector2(4, 6), 18, Color(0, 0, 0, .3))
		ci.draw_circle(b, 18, LINE)
		ci.draw_circle(b, 16, Color("#7a5530"))
		ci.draw_circle(b, 12.5, LINE)
		ci.draw_circle(b, 11.5, Color("#3f7f94"))
		ci.draw_arc(b, 7 + sin(Run.time * 1.6), -2.4, -.9, 10, Color("#bfe2ea", .7), 1.6, true)
	if not s.bank.get("on", false): return
	# how much each has drunk, over it
	var most: int = s.bank.to
	for i in SillData.WEDGES:
		var p := Sill.wedge(i) + Vector2(-3, -34)
		var v: float = s.bank.wet[i]
		ci.draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(9, 23)), Color(0, 0, 0, .6))
		var hot: bool = i == most and s.bank.strain > .02
		ci.draw_rect(Rect2(p + Vector2(0, 20 * (1 - v)), Vector2(6, 20 * v)), Color("#ff7a5a") if hot else Color("#7ec8e6"))
	if s.bank.bucket > 0 and Run.P != null:
		var p := Run.P.position + Vector2(20, 10)
		ci.draw_circle(p, 8, LINE)
		ci.draw_circle(p, 6.5, Color("#8a6238"))
		ci.draw_circle(p, 5, Color("#4f94aa") if s.bank.bucket == SillData.POURS else Color("#3f7486"))

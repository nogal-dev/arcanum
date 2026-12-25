class_name ColossusArt
## How the Colossus looks (v0.119): cut blocks of the quarrymen's, put together. One table says where each is, asleep (a heap), on its
## feet, on its knees and in pieces, and it goes from one to the other block by block. The crack runs across its back, from side to
## side: the wedges go in it, and there it splits. A stand-in until the Cartographer's own comes, with the same places.

const T := 48.0
## [picture, size, asleep, up, on its knees, broken], each place [x, y, turn] in squares, it looking up (-y). Drawn in this order.
const PARTS := [
	["block-1-2", 1.0, [-.95, .75, 12], [-1.42, .12, 8], [-1.36, -.1, 14], [-2.2, .9, 40]],
	["block-1-1", 1.0, [1.0, .7, -9], [1.42, .12, -8], [1.36, -.1, -14], [2.3, .8, -25]],
	["block-2-1", 1.0, [-.1, 1.0, 3], [0, .62, 0], [0, .62, 0], [.3, 1.6, 9]],
	["block-1-1", .84, [-1.3, -.2, 80], [-1.62, -.62, 10], [-1.5, -.95, 18], [-2.5, -.5, 70]],
	["block-1-2", .84, [1.35, -.1, 96], [1.62, -.62, -10], [1.5, -.95, -18], [2.6, -.6, 110]],
	["block-2-2", 1.0, [.1, -.55, 178], [0, -.42, 180], [0, -.42, 180], [-.2, -1.7, 168]],
	["block-1.5-2", .92, [-.35, .2, 86], [-.62, .1, 90], [-.6, .1, 90], [-1.3, -.9, 60]],
	["block-1.5-1", .92, [.75, .15, 95], [.62, .1, 90], [.6, .1, 90], [1.2, .95, 118]],
	["block-1-1", .74, [.2, .1, 30], [0, -.72, 0], [0, -1.0, 0], [.9, -1.5, 35]],
]
## Its two hands, over everything else: they go where the arm goes.
const HANDS := [["block-1-2", .96, [-.5, -.95, -14], [-1.55, -1.38, 6], [-1.2, -1.95, 12], [-1.7, -2.2, -20]], ["block-1-1", .96, [.95, -.85, 20], [1.55, -1.38, -6], [1.2, -1.95, -12], [2.0, -2.1, 50]]]
const TONE := Color(.84, .82, .78)      # (it has lain at the bottom of a pit)


static func _pic(ci: CanvasItem, n: String, at: Vector2, a: float, k := 1.0, tone := TONE, shade := Vector2(5, 7)) -> void:
	var t := Quarry.pic(n)
	for pass_ in (2 if shade != Vector2.ZERO else 1):
		var low := shade != Vector2.ZERO and pass_ == 0
		ci.draw_set_transform(at + (shade if low else Vector2.ZERO), a, Vector2.ONE * k * T / 64.0)
		ci.draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, .32 * tone.a) if low else tone)
	ci.draw_set_transform(Vector2.ZERO)


## Between two of the places in the table.
static func _mix(p: Array, i: int, j: int, u: float) -> Array:
	var a: Array = p[2 + i]
	var b: Array = p[2 + j]
	return [Vector2(a[0], a[1]).lerp(Vector2(b[0], b[1]), u), lerp_angle(deg_to_rad(a[2]), deg_to_rad(b[2]), u)]


## The whole of it, at `at`: from pose i to pose j. arm: {side, up 0..1, out: where the fist goes, in its own squares}.
static func body(ci: CanvasItem, at: Vector2, face: float, i: int, j: int, u: float, arm := {}, crack := 0.0, wedges := 0, dry := 0.0, wide := 0.0) -> void:
	var turn := face + PI / 2
	var n := 0
	var x := Transform2D(turn, at)
	var shake: float = Colossus.w.get("shake", 0.0)
	for p in PARTS + HANDS:
		# (each block takes its own time to get there)
		var late := .5 * fmod(n * .37, 1.0)
		var v := smoothstep(late, late + .5, u)
		var q := _mix(p, i, j, v)
		var c: Vector2 = q[0]
		# split: what is before the crack goes one way, and what is behind it the other
		if wide > 0 and i != 3: c.y += wide * (.55 if c.y > .05 else -.55)
		var k: float = p[1]
		var up := 0.0
		if n >= PARTS.size() and not arm.is_empty() and arm.side == (-1 if n == PARTS.size() else 1):
			c = c.lerp(arm.out, arm.go)
			up = arm.up
			k *= 1 + .28 * up
		if shake > 0: c += Vector2(sin(Run.time * 71 + n * 2), cos(Run.time * 83 + n)) * .022 * shake
		var lift := .25 if i == 1 or j == 1 else 0.0
		_pic(ci, p[0], x * (c * T), turn + q[1], k, TONE, Vector2(5, 7) * (1 + lift * 2 + up * 2.4))
		n += 1
		if n == PARTS.size() - 1 and (crack > 0 or wedges > 0) and i != 3: _crack(ci, x, crack, wedges, dry, wide)


## Across its back: dark, with what beats in it showing the wider it is; and the wedges, in a row.
static func _crack(ci: CanvasItem, x: Transform2D, k: float, wedges: int, dry: float, wide: float) -> void:
	var pts := PackedVector2Array()
	for q in 13: pts.append(x * (Vector2(-1.08 + q * .18, .1 + .09 * (Effects.hh(q * 3.7) - .5) * (1 if q % 2 else -1)) * T))
	var open := maxf(k, .25 * wedges)
	var beat := .75 + .25 * sin(Run.time * (3 + 5 * k))
	if k >= 1 or wide > 0: for z in [34.0, 20.0]: ci.draw_polyline(pts, Color(1, .5, .16, .13 * beat), z, true)
	ci.draw_polyline(pts, Color("#0e0a08"), 3 + 8 * open + wide * 40, true)
	if open > .1: ci.draw_polyline(pts, Color(1, .42 + .25 * k, .16, (.25 + .7 * k) * beat), 1 + 4.6 * open + wide * 26, true)
	for i in 3:
		var in_ := i < wedges
		if not in_ and not (i == wedges and dry > 0): continue
		var p: Vector2 = x * (Vector2((i - 1) * .62, .1) * T)
		_pic(ci, "wedge-wet" if in_ else "wedge-dry", p, x.get_rotation() + PI / 2, 1.15 if in_ else 1.75 - .6 * dry, Color.WHITE, Vector2(2, 3))


## What the arm does now: up, over and down on where it lands.
static func _arm(at: Vector2, face: float) -> Dictionary:
	var a: Dictionary = Colossus.w.arm
	if a.is_empty(): return {}
	var u := clampf(a.t / a.total, 0, 1.0)
	var target: Vector2 = Transform2D(face + PI / 2, at).affine_inverse() * a.at / T
	var held := target.normalized() * minf(target.length(), 2.5)
	var home := Vector2(a.side * 1.1, .1)
	if a.kind == "stomp": return {"side": a.side, "up": sin(u * PI) * .8, "out": Vector2(a.side * .5, -1.5), "go": 1.0}
	if a.kind == "throw":
		var k := smoothstep(.0, .3, u)
		return {"side": a.side, "up": k * (1 - smoothstep(.5, .7, u)), "out": home.lerp(held, smoothstep(.45, .62, u)), "go": k * (1 - smoothstep(.75, 1.0, u))}
	return {"side": a.side, "up": smoothstep(0, .5, u) * (1 - smoothstep(.86, 1.0, u)), "out": home.lerp(held, smoothstep(.8, 1.0, u)), "go": smoothstep(0, .4, u) * (1 - smoothstep(0, .25, a.t - a.total))}


## The creature itself (Enemy._draw).
static func draw_it(e: Enemy) -> void:
	var w := Colossus.w
	var W := Colossus.wedges() if Colossus.together() else 0
	var face: float = w.face
	var at := Vector2.ZERO
	match w.mode:
		"sleep": body(e, at, face, 0, 0, 1)
		"rise": body(e, at, face, 0, 1, clampf(w.t / ColossusData.RISES, 0, 1), {}, .4)
		"up":
			var step := sin(w.walked / 44 * PI) * .05
			var arm := _arm(e.position, face)
			if arm.is_empty() and w.swing > 0: arm = {"side": 1 if w.atk % 2 else -1, "up": sin(w.swing / .7 * PI), "out": Vector2(.3, -2.0), "go": sin(w.swing / .7 * PI)}
			body(e, at, face + step, 2 if w.t < .5 and Colossus.together() and w.scene == "" else 1, 1, clampf(w.t / .5, 0, 1) if Colossus.together() else 1.0, arm, w.glow, W)
		"kneel": body(e, at, face, 1, 2, clampf(w.t / .45, 0, 1) if w.wedge != "wet" else 1.0, _arm(e.position, face), 1.0, W, w.drive if w.wedge in ["", "dry"] else 0.0)
		"split": body(e, at, face, 2, 2, 1, {}, 1.0, 3, 0, smoothstep(.72, 1.0, w.t / ColossusData.SPLITS) * .9 + .05 * w.t)


## Its name, and in place of how much it bears, the wedges it has in it.
static func labels(e: Enemy, L: Node2D) -> void:
	var w := Colossus.w
	if w.mode == "sleep" or not Colossus.together(): return
	Look.wtext(L, Look.BODY_BOLD, 13, "%s · %d" % [e.shown_name(), e.lvl], Vector2(0, -e.r - 40), Color.WHITE)
	for i in 3:
		var p := Vector2((i - 1) * 20, -e.r - 28)
		L.draw_circle(p, 6.5, Color(0, 0, 0, .65))
		L.draw_circle(p, 4.6, Color("#ffd76a") if i < Colossus.wedges() else Color("#5a5048"))


## On the ground: the blocks lying about, what is left of those it threw, and the heap when there is nobody in it.
static func ground(ci: Node2D) -> void:
	var w := Colossus.w
	if Run.P == null: return
	QuarryWorks.ground(ci)
	if Run.P.position.distance_squared_to(w.at) > 2200.0 * 2200.0: return
	for b in w.blocks: _pic(ci, b.n, b.p, b.a, 1.0, TONE)
	for s in w.shards: _pic(ci, s.n, s.p, s.a, s.s, Color(.78, .75, .7), Vector2(2, 3))
	match w.mode:
		"heap": body(ci, w.at, w.face, 0, 0, 1)
		"gone": _broken(ci, w.at, w.face)
	for d in w.dust:
		var k: float = d.t / d.total
		ci.draw_circle(d.p + d.v * (1 - k), d.r * (1.4 - .4 * k), Color("#b8a88e", .26 * k))


static func _broken(ci: Node2D, at: Vector2, face: float) -> void:
	for i in 14: _pic(ci, "block-1-%d" % (1 + i % 2), at + Vector2.from_angle(i * 2.4) * (30 + 9 * i), i * 1.7, .24 + .1 * Effects.hh(i * 3.1), Color(.78, .75, .7), Vector2(2, 3))
	body(ci, at, face, 2, 3, clampf(Colossus.w.t / .5, 0, 1))


## Over everybody: the blocks in the air.
static func over(ci: Node2D) -> void:
	if Colossus.w.is_empty() or ci.get_parent().get_parent() != Run.zone: return
	QuarryWorks.over(ci)
	var w := Colossus.w
	for f in w.flying:
		var u: float = f.t / f.total
		var hand: Vector2 = w.at + Vector2.from_angle(w.face).rotated(f.side * .55) * 66
		if u < .3: _pic(ci, f.n, f.from.lerp(hand, smoothstep(0, .3, u)), f.spin, 1 + .25 * u / .3, TONE, Vector2(8, 12) * u / .3)
		elif u < .5: _pic(ci, f.n, hand, f.spin, 1.25, TONE, Vector2(10, 16))
		else:
			var v := (u - .5) / .5
			var h := sin(v * PI) * 70
			_pic(ci, f.n, hand.lerp(f.to, v) - Vector2(0, h), f.spin + v * 5, 1.25 + .2 * sin(v * PI) - .25 * v, TONE, Vector2(8, 12 + h))

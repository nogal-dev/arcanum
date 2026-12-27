class_name ColossusArt
## How the Colossus looks (the Cartographer's since v0.120, tools/carto/quarry.py secrets): cut blocks of the quarrymen's, put together.
## Whole pictures for asleep and getting up; on its feet and on its knees, its body, the light in its crack and its two arms, each from
## its shoulder; and broken, the rubble and the blocks that were its own. The wedges go along the crack, and there it splits.

const T := 48.0
## Its body's drawing is 3.6 squares by 2.8, looking up: where the shoulders and the crack are in it. An arm's is 1.6 by 2.5.
const BODY := [3.6, 2.8]
const SHOULDERS := {-1: [.85, .95], 1: [2.76, .99]}
const PIVOT := [.8, 1.95]
const ARM := [1.6, 2.5]
const CRACK := [[1.28, 1.01], [1.44, 1.11], [1.59, 1.21], [1.75, 1.27], [1.9, 1.28], [2.06, 1.35], [2.22, 1.45], [2.32, 1.53]]
const REACH := {"fist": 1.48, "open": 1.52}
const SIZE := 1.12          # (as big as its blows are)
## Where each of its blocks falls: [picture, x, y, turn] in squares from its middle, it looking up.
const FALLEN := [["block-1-2", -1.7, .6, 40], ["block-1-1", 1.8, .5, -25], ["block-2-1", .2, 1.3, 9], ["block-1-1", -1.9, -.7, 70], ["block-1-2", 2.0, -.7, 110], ["block-2-2", -.1, -1.4, 168], ["block-1.5-2", -.5, -.2, 60], ["block-1.5-1", .8, .2, 118]]
const TONE := Color(.84, .82, .78)      # (it has lain at the bottom of a pit)


static func _pic(ci: CanvasItem, n: String, at: Vector2, a: float, k := 1.0, tone := TONE, shade := Vector2(5, 7)) -> void:
	var t := Quarry.pic(n)
	Hits.lay(t, at, a, Vector2.ONE * k * T / 64.0)
	for pass_ in (2 if shade != Vector2.ZERO else 1):
		var low := shade != Vector2.ZERO and pass_ == 0
		if low and Shade.tex(ci, t, Transform2D(a, Vector2.ONE * k * T / 64.0, 0, at + shade), Rect2(-t.get_size() / 2, t.get_size()), tone.a): continue
		ci.draw_set_transform(at + (shade if low else Vector2.ZERO), a, Vector2.ONE * k * T / 64.0)
		ci.draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, Shade.TONE * tone.a) if low else tone)
	ci.draw_set_transform(Vector2.ZERO)


## A point of its body's drawing, from its middle, in game units.
static func _of(q: Array) -> Vector2: return Vector2(q[0] - BODY[0] / 2, q[1] - BODY[1] / 2) * T * SIZE


## One of its arms, turned at the shoulder so that its hand goes to `to` (in its own units); lifted, it is bigger, and its shadow further.
static func _limb(ci: CanvasItem, x: Transform2D, side: int, to: Vector2, hand: String, up: float) -> void:
	var from := _of(SHOULDERS[side])
	var v := to - from
	var far := clampf(v.length() / (REACH[hand] * T * SIZE), .8, 1.55)
	var t := Quarry.pic("colossus-%s-%s" % ["left" if side < 0 else "right", hand])
	var pivot := Vector2(PIVOT[0] - ARM[0] / 2, PIVOT[1] - ARM[1] / 2) * 64.0
	var turn := v.angle() + PI / 2 - (.22 if hand == "fist" else -.12) * -side
	Hits.lay(t, x * from, x.get_rotation() + turn, Vector2(1 + .16 * up, far) * SIZE * T / 64.0, t.get_size() / 2 + pivot)
	for low in [true, false]:
		var at := x * from + (Vector2(5, 7) * (1.2 + 2.4 * up) if low else Vector2.ZERO)
		if low and Shade.tex(ci, t, Transform2D(x.get_rotation() + turn, Vector2(1 + .16 * up, far) * SIZE * T / 64.0, 0, at), Rect2(-t.get_size() / 2 - pivot, t.get_size())): continue
		ci.draw_set_transform(at, x.get_rotation() + turn, Vector2(1 + .16 * up, far) * SIZE * T / 64.0)
		ci.draw_texture(t, -t.get_size() / 2 - pivot, Color(0, 0, 0, Shade.TONE) if low else TONE)
	ci.draw_set_transform(Vector2.ZERO)


## On its feet, or down on its hands: down 0..1. arm: {side, up 0..1, out: where the fist goes, in squares, go: how much of the way}.
static func standing(ci: CanvasItem, at: Vector2, face: float, down := 0.0, arm := {}, crack := 0.0, wedges := 0, dry := 0.0, sway := 0.0) -> void:
	var x := Transform2D(face + PI / 2, at)
	var shake: float = Colossus.w.get("shake", 0.0)
	if shake > 0: x.origin += Vector2(sin(Run.time * 71), cos(Run.time * 83)) * 1.2 * shake
	for side in [-1, 1]:
		var to := _of(SHOULDERS[side]) + Vector2(side * (12 + 4 * down), -62 - 14 * down + sway * side * 60) * SIZE
		var up := 0.0
		if not arm.is_empty() and arm.side == side:
			to = to.lerp(arm.out * T, arm.go)
			up = arm.up
		_limb(ci, x, side, to, "open" if down > .5 else "fist", up)
	var open := maxf(crack, .3 * wedges)
	var k := 2 if open > .55 else 1 if open > .08 else 0
	var low := Vector2(5, 7) * (1.4 - .5 * down)
	_pic(ci, "colossus-body-%d" % k, x.origin, x.get_rotation(), SIZE, TONE, low)
	if k > 0: _pic(ci, "colossus-light-%d" % k, x.origin, x.get_rotation(), SIZE, Color(1, 1, 1, clampf(open, .25, 1) * (.72 + .28 * sin(Run.time * (3 + 5 * crack)))), Vector2.ZERO)
	_wedges(ci, x, wedges, dry)


static func _wedges(ci: CanvasItem, x: Transform2D, wedges: int, dry: float) -> void:
	var line := CRACK.map(_of)
	for i in 3:
		var in_ := i < wedges
		if not in_ and not (i == wedges and dry > 0): continue
		var j: int = [1, 3, 6][i]
		var along: Vector2 = line[mini(j + 1, 7)] - line[j - 1]
		_pic(ci, "wedge-wet" if in_ else "wedge-dry", x * line[j], x.get_rotation() + along.angle() + PI / 2, .82 if in_ else 1.4 - .58 * dry, Color.WHITE, Vector2(2, 3))


## Split along its crack: the two halves of its body go apart, and come to pieces.
static func _splits(ci: CanvasItem, at: Vector2, face: float, u: float) -> void:
	var wide := smoothstep(.55, 1.0, u)
	standing(ci, at, face, 1.0, {}, 1.0, 3)
	if wide <= 0: return
	var x := Transform2D(face + PI / 2, at)
	var pts := PackedVector2Array(CRACK.map(func(q): return x * _of(q)))
	var beat := .8 + .2 * sin(Run.time * 21)
	for q in [[42.0, .14], [24.0, .22]]: ci.draw_polyline(pts, Color(1, .5, .16, q[1] * beat * wide), q[0], true)
	ci.draw_colored_polygon(_gash(pts, 5 + 11 * wide), Color("#0e0a08"))
	ci.draw_colored_polygon(_gash(pts, 2 + 7 * wide), Color(1, .55, .16, beat))
	ci.draw_colored_polygon(_gash(pts, 3 * wide), Color(1, .86, .5, beat))


## A gash along a line: widest in the middle, uneven, down to nothing at its two ends.
static func _gash(pts: PackedVector2Array, w: float) -> PackedVector2Array:
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	var n := pts.size() - 1
	for i in pts.size():
		var side := (pts[mini(i + 1, n)] - pts[maxi(i - 1, 0)]).normalized().orthogonal()
		var k := sin(PI * (i + .15) / (n + .3)) * w
		a.append(pts[i] + side * k * [1.0, .7, 1.15, .8][i % 4])
		b.append(pts[i] - side * k * [.8, 1.1, .75, 1.0][i % 4])
	b.reverse()
	a.append_array(b)
	return a


## What the arm does now: up, over and down on where it lands.
static func _arm(at: Vector2, face: float) -> Dictionary:
	var a: Dictionary = Colossus.w.arm
	if a.is_empty(): return {}
	var u := clampf(a.t / a.total, 0, 1.0)
	var target: Vector2 = Transform2D(face + PI / 2, at).affine_inverse() * a.at / T
	var held := target.normalized() * minf(target.length(), 2.5)
	var home := Vector2(a.side * 1.95, -.75)      # (lifted, out to its side)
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
		"sleep": _pic(e, "colossus-sleep", at, face + PI / 2, SIZE)
		"rise":
			var u := clampf(w.t / ColossusData.RISES, 0, 1)
			var hop := Vector2(sin(Run.time * 60), cos(Run.time * 47)) * 1.5
			if u < .72: _pic(e, "colossus-sleep" if u < .16 else "colossus-rise1" if u < .44 else "colossus-rise2", at + hop, face + PI / 2, SIZE)
			else: standing(e, at + hop, face, 1 - smoothstep(.72, 1.0, u), {}, .2)
		"up":
			var arm := _arm(e.position, face)
			if arm.is_empty() and w.swing > 0: arm = {"side": 1 if w.atk % 2 else -1, "up": sin(w.swing / .7 * PI), "out": Vector2(.3, -2.0), "go": sin(w.swing / .7 * PI)}
			var step := sin(w.walked / 44 * PI)
			standing(e, at, face + step * .05, 1 - smoothstep(0, .5, w.t) if Colossus.together() and w.scene == "" and W > 0 else 0.0, arm, w.glow, W, 0.0, step * .22)
		"kneel": standing(e, at, face, smoothstep(0, .45, w.t) if w.wedge != "wet" else 1.0, _arm(e.position, face), 1.0, W, w.drive if w.wedge in ["", "dry"] else 0.0)
		"split": _splits(e, at, face, w.t / ColossusData.SPLITS)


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
		"heap": _pic(ci, "colossus-sleep", w.at, w.face + PI / 2, SIZE)
		"gone": _broken(ci, w.at, w.face)
	for d in w.dust:
		var k: float = d.t / d.total
		ci.draw_circle(d.p + d.v * (1 - k), d.r * (1.4 - .4 * k), Color("#b8a88e", .26 * k))


## Rubble, and its blocks thrown a little way from where they were.
static func _broken(ci: Node2D, at: Vector2, face: float) -> void:
	_pic(ci, "colossus-rubble", at, face + PI / 2, SIZE, TONE, Vector2(2, 3))
	var u := smoothstep(0, .5, Colossus.w.t)
	var x := Transform2D(face + PI / 2, at)
	for q in FALLEN: _pic(ci, q[0], x * (Vector2(q[1], q[2]) * T * (.45 + .55 * u)), x.get_rotation() + deg_to_rad(q[3]) * u, 1.0)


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

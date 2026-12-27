class_name NestArt
extends Node2D
## How the nest of the Galecrag looks (v0.145): she, the nest, the chain, the shackle and the anchor
## are the Cartographer's; he and the baskets are stand-ins. She is seen from above as everything is: her back, her wings and her head.

const S := NestData.T
const INK := Color("#22262c")
var _ring: Node2D        # what never moves: the nest, and the chain down to the Spire's door
var _low: Node2D
var _front: Node2D
var _mum: Node2D
var _high: Node2D
var _had := ""


static func sq(q: Array) -> Vector2: return Nest.sq(q)


static func lay(zone: Zone) -> void:
	var v := NestArt.new()
	v.name = "NestArt"
	zone.add_child(v)
	v._ring = v._layer(-6, v._draw_ring)
	v._low = v._layer(1, v._draw_low)
	v._front = v._layer(3, v._draw_front)
	v._mum = v._layer(3, v._draw_mum)
	for n in [v._low, v._mum]: Shade.join(n)
	v._high = v._layer(6, v._draw_high)


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _process(dt: float) -> void:
	if not _here(): return
	var free := str(Nest.door_free())
	if free != _had:
		_had = free
		_ring.queue_redraw()
	_swing(dt)
	for n in [_low, _mum, _high]: n.queue_redraw()
	# (she flies: the same drawing, carried about whole)
	var f := Storm.flight()
	_mum.visible = not f.has("gone")
	if f.has("at"):
		var home := Transform2D(NestData.MUM_LOOKS, sq(NestData.MUM))
		_mum.transform = Transform2D(f.a, Vector2.ONE * f.k, 0, f.at) * home.affine_inverse()
		_mum.modulate.a = f.f
		_mum.z_index = 7 if f.up else 3


func _here() -> bool: return Nest.on() and is_same(Nest.w.zone, get_parent()) and Run.P != null
static func _sees(p: Vector2, by := 1500.0) -> bool: return Run.P.position.distance_to(p) < by


# ---------------------------------------------------------------- the nest

## What she has dropped about: where, which way, which.
const FALLEN := [[58.4, 14.2, .5, "long"], [61.4, 20.6, 2.4, "broken"], [64.6, 21.4, -.6, "curved"], [57.2, 19.4, 4.0, "curved"], [66.2, 23.0, 1.3, "long"], [60.6, 11.2, 5.3, "broken"], [74.2, 20.8, .2, "long"]]


## The front of its rim, over whatever is in it, but not over her.
func _draw_front() -> void: if Nest.on(): AshArt.put(_front, "crag/nestfront", sq(NestData.NEST))


func _draw_ring() -> void:
	if not Nest.on(): return
	AshArt.put(_ring, "crag/nest", sq(NestData.NEST))
	for q in FALLEN: AshArt.put(_ring, "crag/feather-" + q[3], sq(q), q[2], 1.5)
	if Nest.door_free(): return
	var way := PackedVector2Array()
	for q in NestData.TAIL: way.append(sq(q))
	for q in NestData.RINGS: way.append(sq(q))
	_chain(_ring, _smooth(way), .9)
	for q in NestData.RINGS:
		_ring.draw_arc(sq(q), 13, 0, TAU, 24, INK, 8, true)
		_ring.draw_arc(sq(q), 13, 0, TAU, 24, Color("#8b7a5c"), 4.4, true)


static func _smooth(p: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in p.size() - 1:
		var a := p[maxi(0, i - 1)]
		var z := p[mini(p.size() - 1, i + 2)]
		for k in 8: out.append(p[i].cubic_interpolate(p[i + 1], a, z, k / 8.0))
	out.append(p[-1])
	return out


## Links, one flat and one on its edge, all along a line.
static func _chain(ci: CanvasItem, line: PackedVector2Array, size := 1.0) -> void:
	var k := .78 * size
	var step := S * .5 * k
	var at := []
	var u := 0.0
	for i in line.size() - 1:
		var L := line[i].distance_to(line[i + 1])
		var d := line[i].direction_to(line[i + 1])
		while u < L:
			at.append([line[i] + d * u, d.angle()])
			u += step
		u -= L
	# (those on edge go through the flat ones, so they come after)
	for odd in 2: for n in range(odd, at.size(), 2): AshArt.put(ci, "crag/chain-" + ("edge" if odd else "flat"), at[n][0], at[n][1], k)


## A feather from its root, the way it points.
static func _feather(ci: CanvasItem, p: Vector2, a: float, long: float, wide: float, c: Color, alpha := 1.0) -> void:
	var u := Vector2.from_angle(a)
	var n := u.orthogonal() * wide / 2
	var pts := PackedVector2Array([p - n * .35, p + u * long * .3 - n * .92, p + u * long * .72 - n, p + u * long * .93 - n * .55, p + u * long, p + u * long * .93 + n * .55, p + u * long * .72 + n, p + u * long * .3 + n * .92, p + n * .35])
	ci.draw_colored_polygon(pts, Color(c, alpha))
	pts.append(pts[0])
	ci.draw_polyline(pts, Color(INK, .85 * alpha), 2.2, true)
	ci.draw_line(p + u * long * .1, p + u * long * .86, Color(c.darkened(.28), .8 * alpha), 1.8, true)


# ---------------------------------------------------------------- the chain between them, him, and what lies about

## Where his end of it is.
static func _hand() -> Vector2:
	var d := Nest._d()
	if Nest.alive(): return _fist(0 if wrapf(Nest.w.e.position.angle_to_point(sq(NestData.ANCHOR)) - Nest.w.face, -PI, PI) < 0 else 1)
	if d.ivo == "fell": return Vector2(d.at[0], d.at[1]) + Vector2(-.15, -1.62).rotated(float(d.get("face", 0.0)) + PI / 2) * S
	return sq(NestData.CRACK) - (Vector2(.49, .71) * S if d.chain == "nailed" else Vector2.ZERO)


## Her foot in the shackle, and the shackle's eye, where the chain begins.
static func _hip() -> Vector2: return _on(Vector2(-1.4, -.1))
static func _eye() -> Vector2: return sq(NestData.ANCHOR) + _hip().direction_to(sq(NestData.ANCHOR)) * 18


func _between() -> PackedVector2Array:
	var a := _eye()
	var z := _hand()
	var slack: float = clampf(1 - a.distance_to(z) / (NestData.CHAIN * S), 0.0, 1.0) * (1 - float(Nest.w.pull))
	var n := (z - a).orthogonal().normalized() * (a.distance_to(z) * .16 + 170 * slack) * (1 - float(Nest.w.pull))
	var out := PackedVector2Array()
	for i in 25:
		var u := i / 24.0
		out.append(a.lerp(z, u) + n * sin(u * PI * 2) * .55 + Vector2(randf() - .5, randf() - .5) * 2.4 * float(Nest.w.pull))
	return out


func _draw_low() -> void:
	if not _here(): return
	var d := Nest._d()
	if _sees(sq(NestData.ANCHOR)):
		if d.chain in ["", "nailed", "sold"]:
			var line := _between()
			line.reverse()      # (from his hand, so that it is there that no link is missing)
			_chain(_low, line)
		else:
			AshArt.put(_low, "crag/shackle-open", sq(NestData.ANCHOR), -1.9, 1.1)
			_chain(_low, _smooth(PackedVector2Array([sq(NestData.ANCHOR) + Vector2(-18, 5), sq([66.0, 18.6]), sq([64.8, 17.6]), sq(NestData.CRACK)])))
		var c := sq(NestData.CRACK)
		# what he has behind him, down to where the rest of it lies
		if not Nest.door_free():
			var h := _hand()
			if Nest.alive(): h = _fist(1 if h == _fist(0) else 0)
			elif d.ivo == "fell": h = Vector2(d.at[0], d.at[1]) + Vector2(.13, -1.5).rotated(float(d.get("face", 0.0)) + PI / 2) * S
			var first := sq(NestData.TAIL[0])
			_chain(_low, _smooth(PackedVector2Array([h, h.lerp(first, .5) + (first - h).orthogonal() * .14, first])))
		if d.ivo == "open":
			if d.chain != "nailed": _low.draw_polyline(PackedVector2Array([c + Vector2(-46, -20), c + Vector2(-18, -4), c + Vector2(4, 3), c + Vector2(26, 20), c + Vector2(52, 24)]), Color("#1b1d21"), 9, true)
			# (its ring is up on the left of it)
			var ring := c + (Vector2(-.49, -.71) * S if d.chain == "nailed" else Vector2(18, 34))
			if d.chain != "nailed": _chain(_low, PackedVector2Array([c, ring]))
			AshArt.put(_low, "crag/anchor-" + ("driven" if d.chain == "nailed" else "loose"), ring + Vector2(.49, .71) * S)
		if d.ivo != "": _lies(Vector2(d.at[0], d.at[1]), float(d.get("face", 0.0)), d)
		var b := Nest.basket()
		if b != Vector2.ZERO: basket(_low, b, d.ivo == "")
		if Nest.alive(): _him()
	if Nest.told() and _sees(sq(NestData.HESPER_DOOR)) and Save.d.played - float(d.told_at) > KarmaData.DAY * .25: basket(_low, sq(NestData.HESPER_DOOR), false)
	if not Nest.w.trap.is_empty(): _net_low()


## Ivo, in the Cartographer's art (v0.148.1): his body, and each arm on its shoulder. Holding her he leans back with both hands ahead; free,
## the arm on her side is drawn back by the chain and the other swings as he walks.
const SHOULDERS := {"pull": [[-.46, .28], [.46, .28]], "brace": [[-.35, .56], [.5, .22]]}
const ARM := 1.63
const BODY := .42      # (his body is that far behind the middle of the drawing: it is his body that is where he is)
static var _arms := [0.0, 0.0]
func _stance() -> String: return "pull" if Nest.w.hold > 0 else "brace"


func _swing(dt: float) -> void:
	if not Nest.alive(): return
	var e: Enemy = Nest.w.e
	var f: float = Nest.w.face
	var to := [.12, -.12]
	if Nest.w.hold <= 0:
		var back := wrapf(e.position.angle_to_point(sq(NestData.ANCHOR)) - f, -PI, PI)
		var step := sin(Run.time * 6) * .3 if e.velocity.length() > 22 else sin(Run.time * 1.6) * .06
		var strikes := Run.TE.any(func(t): return t.get("who", "") == NestData.WHO)
		to = [-.4 + step, .4 + step]
		if strikes: to = [-.08, .08]
		# (she is behind his back: that arm goes as far round as an arm goes)
		to[0 if back < 0 else 1] = clampf(back, -1.9, -.35) if back < 0 else clampf(back, .35, 1.9)
	for i in 2: _arms[i] = lerp_angle(_arms[i], to[i], 1 - exp(-9 * dt))


## The end of one of his arms, left (0) or right (1), where the chain goes on.
static func _fist(i: int) -> Vector2:
	var e: Enemy = Nest.w.e
	var f: float = Nest.w.face
	var q: Array = SHOULDERS["pull" if Nest.w.hold > 0 else "brace"][i]
	return e.position + Vector2(q[0], q[1] - BODY).rotated(f + PI / 2) * S + Vector2.from_angle(f + _arms[i]) * ARM * S


func _him() -> void:
	var e: Enemy = Nest.w.e
	var f: float = Nest.w.face
	var held: bool = Nest.w.hold > 0
	var p := e.position + (Vector2(randf() - .5, randf() - .5) * 2 if held else Vector2.ZERO)
	p += Vector2.from_angle(f) * BODY * S
	var tint := Color(.75, .92, 1) if e.frozen > 0 else Color.WHITE
	var sway := .07 * sin(Run.time * 6) if not held and e.velocity.length() > 22 else 0.0
	Shade.disc(_low, e.position + Vector2(7, 10), 36)
	Hits.begin(e, e.position)
	AshArt.put(_low, "crag/lord-" + _stance(), p, f + PI / 2 + sway, 1.0, tint)
	for i in 2:
		var q: Array = SHOULDERS[_stance()][i]
		var at := p + Vector2(q[0], q[1]).rotated(f + PI / 2) * S
		# (its joint is .83 of a square behind the middle of the piece)
		AshArt.put(_low, "crag/lordarm-" + ["left", "right"][i], at + Vector2.from_angle(f + _arms[i]) * .83 * S, f + _arms[i] + PI / 2, 1.0, tint)
	Hits.end()
	# the wind that goes round him while his hands are free
	if held or Nest.w.look > 0: return
	for i in 5:
		var a := Run.time * 2.1 + i * TAU / 5
		_low.draw_arc(p, 74 + 5 * sin(Run.time * 3 + i * 2), a, a + .8, 12, Color(1, 1, 1, .42), 2.6, true)


func _lies(p: Vector2, f: float, d: Dictionary) -> void:
	if d.stones:
		var rnd := RandomNumberGenerator.new()
		rnd.seed = 77
		# (as long as he was)
		_low.draw_set_transform(p + Vector2(5, 8), f, Vector2(1.6, 1))
		_low.draw_circle(Vector2.ZERO, 46, Color(0, 0, 0, .25), true, -1, true)
		_low.draw_set_transform(Vector2.ZERO)
		for i in 58:
			var k := sqrt(1 - i / 58.0)
			var q := p + (Vector2.from_angle(rnd.randf() * TAU) * 42 * k * Vector2(1.7, .9)).rotated(f)
			var r := rnd.randf_range(9, 15)
			var c := Color("#8d9298").lightened(rnd.randf_range(-.12, .16))
			_low.draw_circle(q, r + 2, INK, true, -1, true)
			_low.draw_circle(q, r, c, true, -1, true)
			_low.draw_circle(q - Vector2(r, r) * .25, r * .5, c.lightened(.18), true, -1, true)
		return
	AshArt.put(_low, "crag/lord-fallen", p, f + PI / 2)


## One of Hesper's, with its cloth; hot, or not.
static func basket(ci: CanvasItem, p: Vector2, hot: bool) -> void:
	Shade.disc(ci, p + Vector2(3, 5), 17)
	ci.draw_circle(p, 17, Color("#2a1c10"), true, -1, true)
	ci.draw_circle(p, 15, Color("#a97f48"), true, -1, true)
	for i in 14: ci.draw_line(p + Vector2.from_angle(i * TAU / 14) * 11, p + Vector2.from_angle(i * TAU / 14 + .16) * 15, Color("#7b5a30"), 2, true)
	if hot:
		ci.draw_circle(p, 11, Color("#d8d2c0"), true, -1, true)
		for i in 3: ci.draw_line(p + Vector2(-9, -5 + i * 5), p + Vector2(9, -5 + i * 5), Color("#b85a48"), 1.6, true)
	else: ci.draw_circle(p, 11, Color("#5a3f22"), true, -1, true)
	ci.draw_arc(p, 15, -2.6, -.5, 14, Color("#2a1c10"), 5, true)
	ci.draw_arc(p, 15, -2.6, -.5, 14, Color("#c69a5c"), 2.6, true)
	if hot: for i in 3:
		var k := fmod(Run.time * .5 + i / 3.0, 1)
		ci.draw_circle(p + Vector2(sin(k * 5 + i) * 6, -10 - 28 * k), 4 + 6 * k, Color(1, 1, 1, .26 * (1 - k)), true, -1, true)


# ---------------------------------------------------------------- her

## In her own axes: ahead is +x, and her left is up.
static func _at(x: float, y: float) -> Vector2: return sq(NestData.MUM) + Vector2(x, y).rotated(NestData.MUM_LOOKS) * S


## A place on her, in squares of her pieces: her right is +x, behind her is +y.
static func _on(q: Vector2) -> Vector2: return sq(NestData.MUM) + q.rotated(NestData.MUM_LOOKS + PI / 2) * NestData.MUM_K * S


## One of her pieces: which, where its joint is (from its middle), where that goes on her, and how far it is turned on it.
func _part(n: String, joint: Vector2, at: Vector2, turn := 0.0, tint := Color.WHITE, off := Vector2.ZERO, k := 1.0) -> void:
	if tint == Color.BLACK:      # (her shadow: whole, however many pieces she is made of)
		var t := AshArt.pic("crag/mum" + n)
		var s := t.get_size() * 48.0 / float(AshArt._of("crag/mum" + n)[0])
		Shade.tex(_mum, t, Transform2D(NestData.MUM_LOOKS + PI / 2 + turn, Vector2.ONE * NestData.MUM_K * k, 0, _on(at - joint.rotated(turn) * k) + off), Rect2(-s / 2, s))
		return
	AshArt.put(_mum, "crag/mum" + n, _on(at - joint.rotated(turn) * k) + off, NestData.MUM_LOOKS + PI / 2 + turn, NestData.MUM_K * k, tint)


## Forty years on a chain have left her grey; let go, she is as she was.
func _draw_mum() -> void:
	if not _here() or not Storm.glancing() and not _sees(sq(NestData.MUM), 1900): return
	var chained: bool = Nest.chain() != "loose"
	var look := "dim" if chained else "awake"
	var open: float = Nest.w.wings
	var spread := smoothstep(.06, .9, open)
	var neck := -1.55 if chained else -2.65
	# her leg, out to the shackle (drawn in, it is under her)
	if chained:
		var to := _hip().angle_to_point(sq(NestData.ANCHOR)) - NestData.MUM_LOOKS - PI
		_part("leg-" + look, Vector2(0, -1.25), Vector2(-1.4, -.1), to)
		var foot := _on(Vector2(-1.4, -.1) + Vector2(0, 1.6).rotated(to))
		AshArt.put(_mum, "crag/shackle-closed", foot, _hip().angle_to_point(foot) + PI / 2, 1.05)
	if open < .06:
		var lies := "lies-%s-%s" % ["hunched" if chained else "watching", look]
		_part(lies, Vector2.ZERO, Vector2.ZERO, 0, Color(0, 0, 0, 1), Vector2(12, 18))
		var breath := 1 + (.012 * sin(Run.time * 1.1) if Nest.breath() > 0 else 0.0)
		AshArt.put(_mum, "crag/mum" + lies, sq(NestData.MUM), NestData.MUM_LOOKS + PI / 2, NestData.MUM_K * breath)
	else:
		var c := Vector2(0, neck + 1.7)      # (the middle of her body, so that her neck stays where it was)
		for shade in [true, false]:
			var tint := Color(0, 0, 0, 1) if shade else Color.WHITE
			var off := Vector2(16, 24) if shade else Vector2.ZERO
			_part("tail-" + look, Vector2(0, -1.35), c + Vector2(0, 1.5), 0, tint, off)
			for side in [-1, 1]:
				var n := "l-" if side < 0 else "r-"
				# folded, the wing goes back along her; the hand goes in under the arm, so that they never come apart
				var fold: float = side * lerpf(1.25, -.22, spread)
				var shoulder := c + Vector2(.8 * side, -1.55)
				var wrist := shoulder + Vector2(1.9 * side, .3).rotated(fold)
				_part("wingout" + n + look, Vector2(-2.0 * side, -.65), wrist, fold + side * lerpf(.15, .52, spread), tint, off, 1.3)
				_part("wingin" + n + look, Vector2(-1.55 * side, -.8), shoulder, fold, tint, off)
			_part("body-" + look, Vector2.ZERO, c, 0, tint, off)
	_head(look, neck - .06 * spread)
	if Nest.chain() == "sold": _snow()


func _head(look: String, neck: float) -> void:
	var state := Nest._bird()
	var low: bool = state in ["sold2", "sold3"]
	var a := 0.0
	# she turns it to you, once she isn't pulling
	if state in ["open", "loose"] and not Storm.glancing(): a = clampf(angle_difference(NestData.MUM_LOOKS, _at(3, 0).angle_to_point(Run.P.position)), -.8, .8)
	elif low: a = .5
	if Nest.w.work: a = .7      # (out of the way of your hands)
	# (grey, her eyes are shut in the drawing: while she can still look, it is the other one, darkened)
	var shut: bool = low or fmod(Run.time + 1, 6.2) < .16
	var tint := Color.WHITE if look == "awake" or shut else Color(.70, .68, .63)
	_part("head-" + ("dim" if shut else "awake"), Vector2(0, .84), Vector2(0, neck + (.25 if low else 0.0)), a, tint)


## It doesn't melt any more.
func _snow() -> void:
	var k := clampf((Save.d.played - float(Nest._of("when", 0.0))) / KarmaData.DAY / 2.0, 0, 1)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	if Peaks._soft == null: return
	for i in int(46 * k):
		var x := rnd.randf_range(-3.6, 2.2)
		var half := 2.1 * sqrt(maxf(.1, 1 - pow((x - .4) / 4.6, 2)))
		var r := rnd.randf_range(24, 56)
		var p := _at(x, rnd.randf_range(-half, half))
		_mum.draw_texture_rect(Peaks._soft, Rect2(p + Vector2(3, 5) - Vector2(r, r), Vector2(r, r) * 2), false, Color("#9fb0c4", .30))
		_mum.draw_texture_rect(Peaks._soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color("#f6fafd", .72))


# ---------------------------------------------------------------- over everybody

func _draw_high() -> void:
	if not _here(): return
	var q := Nest.w
	if q.guest != Vector2.ZERO:
		var fly: float = q.get("fly", 0.0)
		AshArt.put(_high, "crag/chick-" + ("fly%d" % (1 + int(Run.time * 11) % 4) if fly > 0 else "mirror" if fmod(Run.time, 5) > 2 else "sit"), q.guest + Vector2(0, -50 * minf(1, fly)), (PI if fly > 0 else NestData.MUM_LOOKS + PI / 2), 1.1 + .2 * minf(1, fly))
	if q.trap.is_empty() or not q.trap.has("at") or q.trap.step in ["back", "net"]: return
	var k: Dictionary = q.trap
	if Peaks._soft != null: _high.draw_texture_rect(Peaks._soft, Rect2(k.at + Vector2(10 + 26 * k.h, 14 + 34 * k.h) - Vector2(34, 26), Vector2(68, 52)), false, Color(0, 0, 0, .34 * (1 - .4 * minf(1, k.h))))
	AshArt.put(_high, "crag/chick-" + ("fly%d" % (1 + int(Run.time * 11) % 4) if k.h > .3 or k.step in ["comes", "flees"] else "look" if k.step == "trusts" and k.t > .8 else "sit"), k.at + Vector2(0, -34 * k.h), k.face + PI / 2, 1.12 + .2 * k.h)


func _net_low() -> void:
	var k: Dictionary = Nest.w.trap
	var c := sq(NestData.SPOT)
	if k.step == "put":
		var glow := .5 + .3 * sin(Run.time * 3)
		_low.draw_arc(c, 26, 0, TAU, 30, Color("#ffe9a8", glow), 2.4, true)
	elif k.step in ["back", "comes", "waits", "hops", "trusts", "flees"]:
		Shade.disc(_low, c + Vector2(1.5, 2), 6.5)
		_low.draw_circle(c, 6.5, Color("#6b4a14"), true, -1, true)
		_low.draw_circle(c, 5.2, Color("#e8bf55"), true, -1, true)
	elif k.step == "net":
		var t: float = k.t
		if t < 3.4: AshArt.put(_low, "crag/chick-net", k.at + (Vector2(sin(Run.time * 30), cos(Run.time * 24)) * 3 * maxf(0, 1 - t / 2.6)), k.face + PI / 2, 1.15 + .5 * maxf(0, 1 - t * 5))
		else:
			var p: Vector2 = k.at
			Shade.disc(_low, p + Vector2(4, 6), 25)
			_low.draw_circle(p, 25, Color("#2a1f14"), true, -1, true)
			_low.draw_circle(p, 22, Color("#9a7f55"), true, -1, true)
			for i in 5: _low.draw_line(p + Vector2(-14 + i * 7, -16), p + Vector2(-9 + i * 5, 17), Color("#7a6240"), 2, true)
			_low.draw_circle(p + Vector2(-20, -16), 9, Color("#2a1f14"), true, -1, true)
			_low.draw_circle(p + Vector2(-20, -16), 6.5, Color("#b89a6a"), true, -1, true)

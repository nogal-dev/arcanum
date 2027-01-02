class_name ChannelSeekFX
## Channels with the Seeking rune as they are seen (v0.194, after the owner's own drawings): each is painted straight, as ChannelFX does, and then bent along its way
## (OrbFX.warp), one for each it has hooked. What has a shape of its own (the circuit, the points of light, the furrows) is painted here.

static func has(w: Dictionary) -> bool: return not w.get("arms", []).is_empty()


## A copy of it that is only the stream, `L` long and straight, with nobody at the end.
static func _bare(w: Dictionary, L: float, more := {}) -> Dictionary:
	var v := w.duplicate()
	v.merge({"end": L, "cuts": [], "marks": [], "rows": [], "bare": true}, true)
	v.erase("tip")
	v.merge(more, true)
	return v


## `f` paints a channel; it comes out along that way. `L`: how far it is seen.
static func _along(fx: OrbFX, w: Dictionary, a: Dictionary, t: float, f: Callable, more := {}, L := -1.0) -> void:
	if a.pts.is_empty() or a.len < 12: return
	var n := fx.laid()
	var v := _bare(w, L if L >= 0 else ChannelSeeker.seen(a), more)
	v.o = a.pts[0]
	f.call(fx, v, t)
	fx.warp(n, v.o, v.way, a.pts, a.L)


## The same way nearer another, `k` of the way there.
static func _nearer(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var c := {"pts": PackedVector2Array(), "r": lerpf(a.r, b.r, k), "short": lerpf(a.get("short", 0.0), b.get("short", 0.0), k)}
	for i in a.pts.size(): c.pts.append(a.pts[i].lerp(b.pts[i], k))
	c.L = ChannelSeeker._long(c.pts)
	c.len = c.L[-1]
	return c


static func ground(fx: OrbFX, w: Dictionary, t: float) -> bool:
	match w.el:
		"earth":
			if not w.s.has("heads") or w.s.heads.is_empty(): return false
			fx.lines(func():
				if w.s.has("ring"): for r in ChannelSeeker.rings(w): ChannelFX._furrow(fx, _head(w, {"path": r, "e": null, "there": false, "ring": true}), t)
				for a in w.s.heads: ChannelFX._furrow(fx, _head(w, a), t))
			return true
		"water":
			if ChannelFX._off(w) > .1: fx.lines(func(): for a in w.arms: _along(fx, w, a, 0.0, func(f, v, _t): ChannelFX._wet(f, v), {"narrow": .3}))
			return true
		"lightning": return w.ended >= 0
	return false


static func top(fx: OrbFX, w: Dictionary, t: float) -> bool:
	match w.el:
		"fire": fx.lines(_fire.bind(fx, w, t))
		"water": fx.lines(_water.bind(fx, w, t))
		"earth":
			if not w.s.has("heads") or w.s.heads.is_empty(): return false
			fx.lines(func():
				for i in w.s.heads.size():
					var v := _head(w, w.s.heads[i])
					if i > 0: v.marks = []
					ChannelFX._stones(fx, v, t))
		"lightning": if w.ended < 0: fx.lines(_circuit.bind(fx, w, t))
		"steel": fx.lines(func():
			var a: Dictionary = w.arms[0]
			var more: float = w.end - a.len if w.s.out > 0 else 0.0
			_along(fx, w, a, t, ChannelFX._drill, {"rows": w.rows, "s": w.s.merged({"out": 0.0}, true)}, w.end if more > 0 else ChannelSeeker.seen(a))
			ChannelFX._pierces(fx, w))
		"frost": fx.lines(_breath.bind(fx, w, t))
		"steam": fx.lines(func():
			_along(fx, w, w.arms[0], t, ChannelFX._jet)
			ChannelFX._billows(fx, w))
		"light": fx.lines(_light.bind(fx, w, t))
		"dark": fx.lines(_dark.bind(fx, w, t))
		_: return false
	return true


static func _head(w: Dictionary, a: Dictionary) -> Dictionary:
	var v := w.duplicate()
	v.s = {"path": a.path, "on": a.e, "there": a.there}
	if a.has("ring"): v.s.ring = true
	v.seed = w.seed + int(a.get("seed", 0))
	return v


# ---- fire: tongues that join into one, thicker and lighter

static func _fire(fx: OrbFX, w: Dictionary, t: float) -> void:
	var p := Channels.shut(w)
	var main: Dictionary = w.arms[0]
	var k := smoothstep(.45, .8, p)
	for i in range(w.arms.size() - 1, -1, -1):
		if i > 0 and k >= 1: continue
		var a: Dictionary = w.arms[i] if i == 0 else _nearer(w.arms[i], main, k)
		_along(fx, w, a, t + i * .37, ChannelFX._flame, {"narrow": lerpf(.34, 1.0, p), "seed": w.seed + i * 17})


# ---- water

static func _water(fx: OrbFX, w: Dictionary, t: float) -> void:
	for i in range(w.arms.size() - 1, -1, -1): _along(fx, w, w.arms[i], t + i * .31, ChannelFX._river, {"narrow": .3, "seed": w.seed + i * 13})


# ---- lightning: out through all of them and back to your hand

static func _circuit(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := LanceFX.inks("lightning")
	var edge := ChannelFX._edge(w, Color("#6e4a08"))
	var st := int(t * 15)
	var on: Array = w.s.on
	var L: Array = w.s.get("legs", [])
	if on.is_empty() or L.is_empty(): return
	var k: float = [1.0, .8, .7, .62][on.size() - 1]
	for i in L.size():
		var l: Dictionary = L[i]
		if l.r < 8 or l.get("none", false): continue
		var back := i == L.size() - 1
		var wide := (4.4 * k + .7) * (.5 if back else 1.0)
		# (straight, and then bent along its way)
		var o: Vector2 = l.pts[0]
		var n := fx.laid()
		var from := ChannelFX.HAND if i == 0 else 4.0
		var to := minf(l.r, l.len - (ChannelFX.HAND if back else 4.0))
		if to < from + 8: continue
		fx.bolt(o + Vector2(from, 0), o + Vector2(to, 0), wide, st * 3 + i * 40, ink, edge, false)
		for j in 2:
			var x := lerpf(from, to, .2 + .3 * j + .2 * OrbFX.rnd(st + j + i))
			var way := Vector2.RIGHT.rotated((.8 if OrbFX.rnd(st + j + i) > .5 else -.8))
			fx.bolt(o + Vector2(x, 0), o + Vector2(x, 0) + way * (9 + 12 * OrbFX.rnd(st + j * 3)), wide * .42, st * 5 + j, ink, edge)
		# a spark that runs along it, so that it is seen which way it goes
		var q := fposmod(t * 1.7 + i * .37, 1.0)
		if l.r >= l.len - 2: LateFX._star(fx, o + Vector2(lerpf(from, to, q), 0), 7.5 * (.75 if back else 1.0), t * 9, Color("#fffdf0"))
		fx.warp(n, o, Vector2.RIGHT, l.pts, l.L)
	for i in range(on.size() - 1, -1, -1):
		if is_instance_valid(on[i]) and w.rows.any(func(q): return is_same(q[0], on[i])): ChannelFX._cage(fx, on[i], i, k, st, ink, edge)
	for m in w.marks: if m.k == "arc":
		var q: float = (Run.time - m.t) / m.life
		for j in 5: fx.bolt(m.p, m.p + Vector2.from_angle(j * TAU / 5 + m.t) * (m.r + 16) * (.6 + .4 * q), 2.4 * (1 - q), st + j, ink, edge)
	var hand := ChannelFX._hand(w)
	ChannelFX._dot(fx, hand, 4.6 + OrbFX.rnd(st), edge)
	ChannelFX._dot(fx, hand, 3.6 + OrbFX.rnd(st), ink[0])


# ---- plant

## The roots of one it has: its own, or all four plaited when there is nobody else.
static func sought(fx: OrbFX, w: Dictionary, h: Dictionary, k: float, green: float, sinks: float, t: float) -> void:
	var a: Dictionary = h.arm
	if a.len < 14 or k <= .02: return
	var alone: bool = w.s.net.filter(func(o): return not o.has("gone")).size() == 1
	var tight := smoothstep(.2, 1.1, Run.time - h.at) if alone else 0.0
	for i in (4 if alone else 3):
		var n := fx.laid()
		var o: Vector2 = a.pts[0]
		var wide: float = lerpf([26.0, -22.0, 9.0, -8.0][i], 0, tight) if alone else [0.0, 11.0, -12.0][i] * minf(1, a.len / 120)
		if tight > 0: _plait(fx, w, o, a.len, k, i, wide, tight, green, sinks, t)
		else: ChannelFX._root(fx, o, o + Vector2(a.len, 0), k, wide, h.seed + i * 5, [3.6, 2.7, 2.4, 2.4][i] * (1 + .25 * green), green, sinks, t, w)
		fx.warp(n, o, Vector2.RIGHT, a.pts, a.L)


## One of four that wind round each other and slide as they do.
static func _plait(fx: OrbFX, w: Dictionary, o: Vector2, L: float, k: float, i: int, wide: float, tight: float, green: float, al: float, t: float) -> void:
	var ink := ChannelFX._ink("root", ChannelFX.ROOT)
	var leaf := LanceFX.inks("plant")
	var n := clampi(int(L * k / 7), 5, 34)
	var pts := []
	var ws := []
	for j in n + 1:
		var u := k * j / n
		pts.append(o + Vector2(L * u, sin(u * PI) * wide + tight * 7.5 * sin(u * L / 17 + i * TAU / 4 - t * 1.6) * minf(1, u * 5 + .2) * minf(1, (1 - u) * 5 + .3)))
		ws.append((3.1 + .4 * green) * lerpf(1, .75, u))
	fx.ribbon(pts.map(func(q): return q + Vector2(2, 3)), ws, Color(.05, .04, .02, .22 * al))
	fx.ribbon(pts, ws.map(func(x): return x + 1.4), Color(ChannelFX._edge(w, ChannelFX.BARK), al))
	fx.ribbon(pts, ws, Color(ink[2 if i % 2 else 1].lerp(leaf[2 if i % 2 else 1], green), al))
	fx.ribbon(pts.map(func(q): return q - Vector2(.5, .8)), ws.map(func(x): return x * .4), Color(ink[0].lerp(leaf[0], green), al))
	for j in range(3 + i, n, 6):
		var d: Vector2 = pts[j - 1].direction_to(pts[j]).rotated(1.1 if i % 2 else -1.1)
		NovaFX._frond(fx, pts[j] + d * 3, d.angle(), 6 + 3 * green, leaf, al)
		if green > .2: fx.ribbon([pts[j], pts[j] - d * (6 + 4 * green)], [1.8 * green, 0.0], Color(Color("#f3f0b8"), al))


## One that is still on its way.
static func running(fx: OrbFX, w: Dictionary, a: Dictionary, t: float) -> void:
	if a.r < 14: return
	for i in 3:
		var n := fx.laid()
		var o: Vector2 = a.pts[0]
		ChannelFX._root(fx, o, o + Vector2(a.len, 0), clampf(a.r / a.len * (1 - .09 * i), 0, .97), [0.0, 9.0, -10.0][i], a.seed + i * 5, [3.4, 2.6, 2.2][i], 0, 1, t, w)
		fx.warp(n, o, Vector2.RIGHT, a.pts, a.L)


# ---- frost

static func _breath(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var ink := LanceFX.inks("frost")
	var rim := ChannelFX._edge(w, Color("#2c5a80"))
	_along(fx, w, w.arms[0], t, ChannelFX._breath)
	if w.ended < 0:
		for j in s.get("hunt", []):
			if j.r < 8: continue
			var n := fx.laid()
			var o: Vector2 = j.pts[0]
			var L := ChannelSeeker.seen(j)
			ChannelFX._puffs(fx, w, t + j.seed, o, Vector2.RIGHT, L, 0, ink, rim, .62)
			ChannelFX._slivers(fx, w, t + j.seed, o, Vector2.RIGHT, L, 0, 9, .8, ink, 3.0)
			fx.warp(n, o, Vector2.RIGHT, j.pts, j.L)
		if s.get("back") != null: _gusts(fx, w, t, ink, rim)
	ChannelFX._frozen(fx, w)


## Gusts that come out behind him, turn round and strike him, one after another.
static func _gusts(fx: OrbFX, w: Dictionary, t: float, ink: Array, rim: Color) -> void:
	var b: Dictionary = w.s.back
	for i in 3:
		var x: float = (w.t - b.t) * 1.25 - i / 3.0
		if x < 0: continue
		var m := floori(x)
		var q := x - m
		var sd := 1.0 if (i + m) % 2 else -1.0
		var u := Vector2.from_angle(b.a + sd * (.25 + .5 * OrbFX.rnd(w.seed + i + m * 3)))
		var far: float = 62 + 16 * OrbFX.rnd(i * 5 + m)
		# out, round, and back in from behind
		var c: Vector2 = b.p + u * (b.r * .8)
		var path := ChannelSeeker.line([c, b.p + u * (b.r + far * .8), b.p + u.rotated(sd * .62) * (b.r + far * .72), b.p + Vector2.from_angle(b.a) * b.r * .8], u, -Vector2.from_angle(b.a), .8, .6)
		var a := {"pts": path, "L": ChannelSeeker._long(path)}
		for pass_ in 3:
			for j in 7:
				var z := q * 1.35 - j * .05
				if z < 0 or z > 1: continue
				var p := ChannelSeeker.at(a, z * a.L[-1]) + Vector2.from_angle(j * 2.4 + t) * 4
				var r: float = (4.0 + 5.5 * sin(PI * minf(1, z * .8 + .15))) * (1 - .07 * j)
				if pass_ == 0: ChannelFX._dot(fx, p, r + 1.5, Color(rim, .6))
				elif pass_ == 1: ChannelFX._dot(fx, p, r, Color(ink[2], .85))
				else: ChannelFX._dot(fx, p - Vector2(1, 1.4), r * .66, Color(ink[1], .95))
		for j in 5:
			var z := q * 1.35 + .06 - j * .055
			if z < 0 or z > 1: continue
			var p := ChannelSeeker.at(a, z * a.L[-1])
			var v := p.direction_to(ChannelSeeker.at(a, minf(1, z + .04) * a.L[-1]))
			NovaFX._shard(fx, p + v.orthogonal() * (OrbFX.rnd(i * 7 + j) - .5) * 13, v.angle(), 8.0, 2.0, ink, 1)


# ---- sand: the two ends that run on by themselves

static func runners(fx: OrbFX, w: Dictionary, t: float) -> void:
	var ink := ChannelFX._ink("dune", ChannelFX.DUNE)
	for l in ChannelSeeker.ends(w):
		var p: Vector2 = l[-1]
		ChannelFX._dot(fx, p, 11.5, Color("#6d4c26"))
		ChannelFX._dot(fx, p, 10, ink[1])
		ChannelFX._dot(fx, p - Vector2(2, 3), 6, ink[0])
		for i in 9:
			var q := fposmod(t * 3 + OrbFX.rnd(i), 1.0)
			ChannelFX._dot(fx, p + Vector2.from_angle(i * 2.4 + t) * (8 + 16 * q), 2.8 * (1 - q), ink[i % 3])


# ---- light

static func _light(fx: OrbFX, w: Dictionary, t: float) -> void:
	var s: Dictionary = w.s
	var off := maxf(ChannelFX._off(w), 0) / ChannelData.KINDS.light.after
	var B: Array = s.get("bends", [])
	if off >= 1 or B.size() < 2: return
	var al := 1 - off
	var rim := ChannelFX._edge(w, LateFX.RIM)
	var n: int = s.from.size()
	var hand: Vector2 = B[0] + (B[0] as Vector2).direction_to(B[1]) * ChannelFX.HAND
	for h in s.from: ChannelFX._ray(fx, h, s.at, 2.0 * al, al, t + h.x, rim)
	var end := B[0] as Vector2
	for i in range(1, B.size()):
		if s.r <= s.far[i - 1]: break
		var a: Vector2 = hand if i == 1 else B[i - 1]
		end = (B[i - 1] as Vector2).move_toward(B[i], s.r - s.far[i - 1])
		ChannelFX._ray(fx, a, end, maxf(2.2, 3.6 + .25 * n - .45 * (i - 1)) * al * minf(1, w.t * 6), al, t + i, rim)
	LateFX._ball(fx, hand, 6.5 * al, al, .2 * sin(t * 9))
	for i in range(1, B.size() - 1):
		if s.r < s.far[i]: break
		# (a point of light, where it turns)
		LateFX._ball(fx, B[i], (6.0 + .6 * sin(t * 8 + i)) * al, al, .2 * sin(t * 7 + i))
	var r := (7.5 + 1.5 * n) * (1 + .09 * sin(t * 10)) * al
	fx.disc(end, r * 1.6, Color(LateFX.SOFT, .22 * al))
	for i in 8: LateFX._ray(fx, end, Vector2.from_angle(i * TAU / 8 + t * .8), 2, r * (1.7 if i % 2 else 1.2) * (.85 + .25 * sin(t * 8 + i * 2)), 2.6 * al, LateFX.PALE if i % 2 else LateFX.GOLD, Color(rim, al))
	fx.disc(end, r * .5, Color(LateFX.WHITE, al))


# ---- darkness

static func _dark(fx: OrbFX, w: Dictionary, t: float) -> void:
	var a: Dictionary = w.arms[0]
	_along(fx, w, a, t, ChannelFX._thief)
	if w.ended >= 0 or w.s.on == null or not is_instance_valid(w.s.on) or w.rows.is_empty(): return
	var b := Channels.tip(w)
	var pull: float = clampf(w.s.tear / ChannelData.KINDS.dark.tears, 0, 1)
	for i in 7:
		var u := Vector2.from_angle(i * TAU / 7 + sin(t * 3 + i) * .3)
		var p: Vector2 = w.s.on.position + u * w.s.on.r
		fx.ribbon([p, p.lerp(b, .35) + u * 5, b], [1.6 * pull + .3, 1.2, 0.0], Color(LateFX.PURPLE, .8))

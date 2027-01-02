class_name OrbSeekFX
## What an orb with the Seeking rune shows of its own (v0.187, OrbSeeker), after the drawings the owner approved: how each one turns, what it sheds as it does and how it
## strikes. The orb itself is the usual one (OrbFX, LateFX), but for frost's long crystal. Colours are OrbFX's.

## Frost's crystal from above: one flank (the other is the same turned over), its darker edge and its ridge. Its point is at +x.
const HALF := [Vector2(.62, 0), Vector2(.2, -.2), Vector2(-.3, -.17), Vector2(-.5, 0)]
const SHADE := [Vector2(.2, -.2), Vector2(-.3, -.17), Vector2(-.5, 0), Vector2(-.22, -.05), Vector2(.14, -.06)]


static func _rnd(n: int) -> float: return OrbFX.rnd(n)


## Something it leaves behind, on the ground or over them.
static func leave(kind: String, at: Vector2, life: float, more := {}, over := false) -> void:
	var f := {"type": "sought", "kind": kind, "over": over, "x": at.x, "y": at.y, "x2": 0.0, "y2": 0.0, "r": 10.0, "c": Color.WHITE, "w": 0.0, "life": life, "t": life, "ang": 0.0, "seed": randi() % 997, "who": null}
	f.merge(more, true)
	Run.FX.append(f)


## How high it is (0 to 1): its shadow goes off that much.
static func high(p: Dictionary) -> float: return p.get("sk", {}).get("high", 0.0)


## Its tail as it was: points from the newest back, `n` at most, no older than `old`, each moved aside by `side`.
static func _tail(s: Dictionary, old: float, side := 0.0) -> Array:
	var out := []
	var T: Array = s.tail
	var last := Vector2.INF
	for i in range(T.size() - 1, -1, -1):
		if s.t - T[i][1] > old: break
		if last != Vector2.INF and last.distance_to(T[i][0]) < 5 and i > 0: continue
		var q: Vector2 = T[i][0]
		if side != 0:
			var b: Vector2 = T[maxi(0, i - 1)][0]
			var a: Vector2 = T[mini(T.size() - 1, i + 1)][0]
			q += (a - b).normalized().orthogonal() * side
		out.append(q)
		last = T[i][0]
	return out


static func _thread(fx: OrbFX, pts: Array, w: float, c: Color, front := .5) -> void:
	if pts.size() < 3: return
	# (rounded: at this speed it turns a good deal from one frame to the next)
	var P := []
	for i in pts.size() - 1:
		var a: Vector2 = pts[maxi(0, i - 1)]
		var d: Vector2 = pts[mini(pts.size() - 1, i + 2)]
		P.append(pts[i])
		P.append((pts[i] as Vector2).cubic_interpolate(pts[i + 1], a, d, .5))
	P.append(pts[-1])
	pts = P
	var wide := []
	for i in pts.size():
		var u := float(i) / (pts.size() - 1)
		wide.append(w * minf(1, front + u * 4) * pow(1 - u, .8))
	fx.ribbon(pts, wide, c)


## Where it was `ago` seconds ago.
static func _was(s: Dictionary, ago: float) -> Vector2:
	var T: Array = s.tail
	for i in range(T.size() - 1, -1, -1): if s.t - T[i][1] >= ago: return T[i][0]
	return T[0][0]


# ---- in the air

static func air(ci: CanvasItem, fx: OrbFX, p: Dictionary, tier: int, t: float) -> void:
	var s: Dictionary = p.sk
	if s.tail.is_empty(): return
	var at := Vector2(p.x, p.y)
	var way := Vector2(p.vx, p.vy).normalized()
	var k: float = (p.r + 5) / 12.0
	var ink := OrbFX.inks(p.el)
	match p.el:
		"fire":
			# (its head has turned already, and its flames come round late, on the outside)
			var lag := Vector2.from_angle(s.lag)
			var off: float = absf(way.angle_to(lag))
			fx.lines(func():
				for i in 9:
					var ago := .05 + .035 * i
					if s.t < ago: break
					fx.disc(_was(s, ago) + way.orthogonal() * (_rnd(s.seed + i + int(s.t * 9)) - .5) * 7, (3.4 - i * .3) * k, ink[1 + i % 2]))
			if off > .15: fx.low(func():
				for i in 4:
					var d := Vector2.from_angle(lerp_angle(way.angle(), s.lag, 1.0 + i * .22) + PI)
					var L: float = (30 + 9 * _rnd(s.seed * 3 + i + int(t * 14))) * k * minf(1, off * 1.6)
					fx.ribbon([at, at + d * L * .5 + d.orthogonal() * 3, at + d * L], [4.6 * k, 3.4 * k, 0.0], OrbFX.DARK)
					fx.ribbon([at, at + d * L * .5 + d.orthogonal() * 3, at + d * (L - 3)], [3.6 * k, 2.4 * k, 0.0], ink[2 - i % 2]))
			Effects.orb(ci, at, p.r, "fire", tier, t, "orb", lag, 0.0)
		"water":
			# (squashed against the bend; tongues of it go off outward)
			var b: float = absf(s.bend)
			var xf := Transform2D(way.angle(), at) * Transform2D(0, Vector2(1 - .22 * b, 1 + .16 * b), 0, Vector2.ZERO) * Transform2D(-way.angle(), Vector2.ZERO) * Transform2D(0, -at)
			var out: Vector2 = way.orthogonal() * signf(s.bend)
			fx.lines(func():
				for i in 7:
					var ago := .05 + .03 * i + .02 * _rnd(s.seed * 3 + i)
					if s.t < ago: break
					var u := i / 7.0
					var q: Vector2 = _was(s, ago) + out * b * (8 + 24 * u) + way.orthogonal() * (_rnd(s.seed + i) - .5) * 20
					var r := (1.2 + 3.4 * _rnd(s.seed * 7 + i)) * (1 - u * .6) * k
					fx.disc(q, r + 1, ink[2])
					fx.disc(q - Vector2(.5, .6), r, ink[1])
					fx.disc(q - Vector2(1.0, 1.2), r * .45, ink[0])
				if b > .25: for i in 3:
					var a: Vector2 = at - way * (3 + i * 5) * k + out * 7 * k
					var e: Vector2 = a - way * (15 + 5 * i) * k + out * (9 - 2 * i) * k
					fx.ribbon([a, a.lerp(e, .5) + out * 4, e], [3.4 * k, 2.8 * k, 0.0], ink[2])
					fx.ribbon([a, a.lerp(e, .5) + out * 4, e - (e - a) * .1], [2.2 * k, 1.6 * k, 0.0], ink[i % 2]))
			Effects.orb(ci, at, p.r, "water", tier, t, "orb", way, 0.0, xf)
		"earth":
			# (higher, nearer to you; as it lands it's flattened a little)
			Effects.orb(ci, at - Vector2(3, 7) * s.high, p.r * (1 + .34 * s.high) * (.9 if s.stage == "land" else 1.0), "earth", tier, t, "orb", way, 0.0)
		"wind":
			fx.lines(func():
				for i in 4: _thread(fx, _tail(s, .30 - .045 * i, (i - 1.5) * 5.5 * k), 2.6 * k, Color(ink[1], .75), .8)
				for i in 3: _thread(fx, _tail(s, .24 - .05 * i, (i - 1) * 5.5 * k + 1.2), 1.3 * k, ink[0], .8))
			Effects.orb(ci, at, p.r, "wind", tier, t, "orb", way, 0.0)
		"lightning":
			fx.lines(func():
				var c: Array = s.get("corners", [])
				var a := at
				for i in range(c.size() - 1, -2, -1):
					var from: Vector2 = c[i][0] if i >= 0 else s.tail[0][0]
					var old: float = 0.0 if i == c.size() - 1 else s.t - c[i + 1][1]
					if old > .16 or (i < 0 and c.size() > 1): break
					if from.distance_to(a) > 6: fx.bolt(a, from, (2.0 - old * 8) * k, s.seed + i + int(t * 20), ink, ink[2], false)
					a = from)
			Effects.orb(ci, at, p.r, "lightning", tier, t, "orb", way, 0.0)
		"steel":
			fx.lines(func():
				for i in 3:
					var side: float = [-9.0, 1.0, 9.0][i] * k
					_thread(fx, _tail(s, [.20, .13, .17][i], side), 2.4 * k, OrbFX.DARK, .2)
					_thread(fx, _tail(s, [.19, .12, .16][i], side), 1.7 * k, ink[0], .2))
			Effects.orb(ci, at, p.r, "steel", tier, t, "orb", Vector2.from_angle(s.look), 0.0)
		"plant":
			if s.goal != null and OrbSeeker.live(s.goal) and s.stage != "":
				fx.lines(_tendril.bind(fx, at, s, ink, k))
			Effects.orb(ci, at, p.r, "plant", tier, t, "orb", way, p.gone if s.stage == "" else 0.0)
		"frost":
			if tier >= 2: fx.disc(at, p.r * 2.4, Color(Effects.rim("frost"), .25))
			fx.lines(_ice.bind(fx, at, s, ink, k, tier))
		"sand":
			var b: float = absf(s.bend)
			var xf := Transform2D(way.angle(), at) * Transform2D(0, Vector2(1, 1 - .38 * b), 0, Vector2.ZERO) * Transform2D(-way.angle(), Vector2.ZERO) * Transform2D(0, -at)
			var out: Vector2 = way.orthogonal() * (signf(s.bend) if s.bend != 0 else 0.0)
			fx.lines(func():
				for i in 14:
					var ago := .03 + .02 * i
					if s.t < ago: break
					var q: Vector2 = _was(s, ago) + out * (4 + i * 1.6) + way.orthogonal() * (_rnd(s.seed + i * 3) - .5) * 9
					if i % 3 == 0 and (b > .1 or i > 4): fx._bit(q, 5.0 * k * (1 - i / 16.0), s.seed + i + t * 6, ink[1 + i / 3 % 2], true, 1.2)
					else: fx.disc(q, (2.4 - i * .12) * k, ink[i % 3]))
			Effects.orb(ci, at, p.r, "sand", tier, t, "orb", way, 0.0, xf)
		"steam":
			fx.lines(func():
				for i in 5:
					var ago := .06 + .07 * i
					if s.t < ago: break
					var q := _was(s, ago)
					var r := (6.5 - i * .9) * k
					for j in 3: fx.disc(q + Vector2.from_angle(j * 2.1 + i) * r * .7, r + .9, ink[2])
					for j in 3: fx.disc(q + Vector2.from_angle(j * 2.1 + i) * r * .7, r, ink[1])
					fx.disc(q + Vector2(-1, -2) * k, r * .6, ink[0]))
			Effects.orb(ci, at, p.r * s.swell, "steam", tier, t, "orb", way, 0.0)
		"light":
			fx.lines(func():
				for i in 6:
					var ago := .05 + .045 * i
					if s.t < ago: break
					LateFX._star(fx, _was(s, ago), (5.4 - i * .7) * k, i + t * 3, LateFX.GOLD if i % 2 else LateFX.PALE)
				if s.stage == "sees" and OrbSeeker.live(s.goal):
					var to: Vector2 = at.direction_to(s.goal.position)
					var q: float = clampf(s.since / RuneData.SEEK_ORB.light.looks, 0, 1)
					for i in 5: LateFX._ray(fx, at, to.rotated((i - 2) * .34), 15 * k, (19 + 9 * q + (2 - absf(i - 2)) * 3) * k, 1.9 * k, LateFX.GOLD, LateFX.RIM))
			Effects.orb(ci, at, p.r * (1.2 if s.stage == "sees" else 1.0), "light", tier, t, "orb", way, 0.0)
		"dark":
			var held: bool = s.stage == "drag"
			fx.lines(func():
				for i in 4:
					var pts := [at]
					for j in 4: pts.append(_was(s, minf(s.t, .052 * (j + 1))) + way.orthogonal() * ((i - 1.5) * (6 + j * .8) + sin(t * 13 + i * 2 + j) * 2.6) * k - way * j * 6 * k)
					_thread(fx, pts, 5.6 * k, LateFX.PURPLE, 1.0)
					_thread(fx, pts, 4.0 * k, LateFX.INK, 1.0))
			Effects.orb(ci, at, p.r, "dark", tier, t, "orb", way, 0.0)
			if s.goal != null and OrbSeeker.live(s.goal) and s.stage != "": fx.lines(_hand.bind(fx, at, s, held, k))


static func _crystal(fx: OrbFX, at: Vector2, a: float, L: float, ink: Array, edge: Color) -> void:
	var x := Transform2D(a, at)
	var put := func(v: Vector2, flip: bool, big: float) -> Vector2: return x * (Vector2(v.x, -v.y if flip else v.y) * L * big)
	for flip in [false, true]:
		var h: Array = HALF.map(func(v): return put.call(v, flip, 1.0) + (put.call(v, flip, 1.0) - at).normalized() * 2.0)
		fx._plain([h[0], h[1], h[2], h[3]], edge)
	for flip: bool in [false, true]:
		# (the flank that looks up and to the left is the pale one)
		var n := Vector2.from_angle(a + (PI / 2 if flip else -PI / 2))
		var lit: bool = n.dot(Vector2(-.6, -.8)) > 0
		var h: Array = HALF.map(func(v): return put.call(v, flip, 1.0))
		var d: Array = SHADE.map(func(v): return put.call(v, flip, 1.0))
		fx._plain([h[0], h[1], h[2], h[3]], ink[0].lerp(ink[1], .25) if lit else ink[1])
		var dark: Color = ink[1] if lit else ink[1].lerp(ink[2], .6)
		fx._plain([d[0], d[1], d[3], d[4]], dark)
		fx._plain([d[1], d[2], d[3]], dark)
	fx.ribbon([x * (Vector2(.6, 0) * L), x * (Vector2(.1, 0) * L), x * (Vector2(-.46, 0) * L)], [.3, .02 * L, .3], Color.WHITE)


static func _ice(fx: OrbFX, at: Vector2, s: Dictionary, ink: Array, k: float, tier: int) -> void:
	var d := Vector2.from_angle(s.look)
	if s.stage == "shoot":
		for i in 3: fx.ribbon([at - d * 12 * k + d.orthogonal() * (i - 1) * 5 * k, at - d * minf(60 - absf(i - 1) * 18, s.since * 900) * k + d.orthogonal() * (i - 1) * 8 * k], [2.0 * k, 0.0], ink[i % 2])
	elif s.stage in ["stop", "turn"]:
		# glints that gather round it
		var q: float = clampf((s.since + (RuneData.SEEK_ORB.frost.stops * s.brief if s.stage == "turn" else 0.0)) / (.24 * s.brief), 0, 1)
		for i in 9: LateFX._star(fx, at + Vector2.from_angle(i * TAU / 9 + s.t * 5) * lerpf(34, 15, q) * k * (.8 + .4 * _rnd(s.seed + i)), 4.6 * sin(PI * clampf(q * .9 + .08, 0, 1)) * k, s.t * 3 + i, ink[0] if i % 2 else ink[1])
	else:
		for i in 5:
			var ago := .05 + .04 * i
			if s.t < ago: break
			fx._bit(_was(s, ago) + d.orthogonal() * (_rnd(s.seed + i) - .5) * 14, 2.6 * k, s.look, ink[i % 2], false, 1.8)
	_crystal(fx, at, s.look, 46 * k, ink, Effects.rim("frost") if tier > 0 else Color("#20445f"))


static func _tendril(fx: OrbFX, at: Vector2, s: Dictionary, ink: Array, k: float) -> void:
	var e: Enemy = s.goal
	var q: float = clampf(s.since / RuneData.SEEK_ORB.plant.throws, 0, 1) if s.stage == "throw" else 1.0
	var v: Vector2 = e.position - at
	var to: Vector2 = at + v.normalized() * maxf(0, v.length() - e.r * .8) * q
	var side := v.normalized().orthogonal() * (22 * (1 - q * .4) if s.stage == "throw" else 9 * maxf(0, 1 - s.since / .12))
	var pts := []
	for i in 13:
		var u := i / 12.0
		pts.append(at.lerp(to, u) + side * sin(u * TAU * (1.0 if s.stage == "throw" else 1.5)))
	var wide := func(w: float) -> Array: return range(13).map(func(i): return w * (1 - .35 * i / 12.0))
	fx.ribbon(pts, wide.call(3.3 * k), OrbFX.DARK)
	fx.ribbon(pts, wide.call(2.3 * k), ink[1])
	fx.ribbon(pts.map(func(u): return u + Vector2(-.6, -.8)), wide.call(.8 * k), ink[0])
	for i in [3, 6, 9]:
		var a: float = (pts[i + 1] - pts[i - 1]).angle() + (1.1 if i % 2 else -1.1)
		var m: Vector2 = pts[i] + Vector2.from_angle(a) * 5 * k
		fx._leaf(m, a, 5.2 * k, OrbFX.DARK)
		fx._leaf(m, a, 4.0 * k, ink[i % 2])
	if s.stage != "reel": return
	# (it has hold of him: two turns round)
	var g := clampf(s.since / .08, 0, 1)
	for j in 2:
		var r: float = e.r + 3 + j * 3
		var loop := range(17).map(func(i): return e.position + (Vector2(cos(i / 16.0 * TAU * g), sin(i / 16.0 * TAU * g) * (.62 - .2 * j)) * r).rotated(.5 - 1.3 * j))
		var w := range(17).map(func(i): return 1.0)
		fx.ribbon(loop, w.map(func(_x): return 2.3), OrbFX.DARK)
		fx.ribbon(loop, w.map(func(_x): return 1.5), ink[1])


## Darkness's hand: open on its way, shut on the orb once it has it.
static func _hand(fx: OrbFX, at: Vector2, s: Dictionary, held: bool, k: float) -> void:
	var a := arm(s, at)
	var tip: Vector2 = a[-1]
	var d: Vector2 = (tip - a[-3]).normalized()
	if held:
		tip = at - d * 8 * k
		for i in 4:
			var ang := d.angle() + (i - 1.5) * .62
			var root: Vector2 = tip + Vector2.from_angle(d.angle() + (i - 1.5) * .9) * 4 * k
			var pts := [root, root + Vector2.from_angle(ang) * 8 * k, root + Vector2.from_angle(ang - (i - 1.5) * .5) * 15 * k]
			fx.ribbon(pts, [4.0 * k, 3.6 * k, .8], LateFX.LIT)
			fx.ribbon(pts, [3.0 * k, 2.6 * k, .2], LateFX.PURPLE)
	else:
		for i in 5:
			var ang := d.angle() + (i - 2) * .55
			var pts := [tip, tip + Vector2.from_angle(ang) * 7 * k, tip + Vector2.from_angle(ang + (i - 2) * .12) * (15 - absf(i - 2) * 1.6) * k]
			fx.ribbon(pts, [4.0 * k, 3.4 * k, .8], LateFX.LIT)
			fx.ribbon(pts, [3.0 * k, 2.4 * k, .2], LateFX.PURPLE)
	fx.disc(tip, 6.6 * k, LateFX.LIT)
	fx.disc(tip, 5.5 * k, LateFX.PURPLE)


## His shadow's arm, from him to where its hand is.
static func arm(s: Dictionary, at: Vector2) -> Array:
	var e: Enemy = s.goal
	var q: float = 1.0
	if s.stage == "arm": q = 1 - pow(1 - clampf(s.since / (RuneData.SEEK_ORB.dark.arm * s.brief), 0, 1), 2)
	var v: Vector2 = (at - e.position) * q
	var side: Vector2 = v.orthogonal().normalized() * minf(26, v.length() * .16) * s.side * (1.0 if s.stage == "arm" else maxf(.25, 1 - s.since / .3))
	var pts := []
	for i in 13:
		var u := i / 12.0
		pts.append(e.position + v * u + side * (sin(u * PI) + .5 * sin(u * TAU)))
	return pts


# ---- under everybody

static func under(fx: OrbFX, p: Dictionary, _t: float) -> void:
	var s: Dictionary = p.sk
	if p.el != "dark" or s.goal == null or not OrbSeeker.live(s.goal) or s.stage == "": return
	fx.lines(func():
		var e: Enemy = s.goal
		var q: float = clampf(s.since / .1, 0, 1) if s.stage == "arm" else 1.0
		var pts := arm(s, Vector2(p.x, p.y))
		var wide := range(13).map(func(i): return lerpf(e.r * .7, 4.4, sqrt(i / 12.0)))
		fx.disc(e.position + Vector2(2, 4), (e.r + 5) * q + 1.8, LateFX.LIT)
		fx.ribbon(pts, wide.map(func(w): return w + 1.8), LateFX.LIT)
		fx.disc(e.position + Vector2(2, 4), (e.r + 5) * q, LateFX.INK)
		fx.ribbon(pts, wide, LateFX.INK)
		fx.ribbon(pts, wide.map(func(w): return w * .22), LateFX.DEEP))


# ---- as it strikes, and what it leaves

static func landed(p: Dictionary, e: Enemy, hit: Vector2) -> void:
	var a := atan2(p.vy, p.vx)
	var k: float = p.r / MagicData.ORB_SIG[p.el].r
	match p.el:
		"fire":
			for o in Run.enemies_near(hit.x, hit.y, p.sr): if o != e: leave("drop", hit, .16, {"who": o}, true)
		"earth":
			if e.trouble == "": leave("furrow", e.position, .9, {"who": e, "r": e.r, "ang": a})
			leave("chunks", hit, 1.1, {"ang": a, "r": 34 * k})
			if e.trouble == "": leave("stars", e.position, .7, {"who": e, "r": e.r}, true)
		"wind": if e.has_meta("aloft"): leave("swirl", e.position, LanceData.LIFT, {"who": e, "r": e.r + 15, "ang": 1.0 * p.sk.side}, true)
		"steel": leave("cut", hit, .16, {"ang": a, "r": 26 * k}, true)
		"plant": if e.trouble == "": leave("bound", e.position, 1.0, {"who": e, "r": e.r}, true)
		"frost": leave("needles", hit, .8, {"ang": a, "r": 25 * k, "who": e, "from": e.r * .75}, true)
		"steam": leave("pop", hit, .3, {"r": 42 * k}, true)


## Steel comes apart into its four blades and its middle, split in two.
static func broken(p: Dictionary) -> void: leave("blades", Vector2(p.x, p.y), .85, {"ang": atan2(p.vy, p.vx), "r": 30.0})


static func left(fx: OrbFX, f: Dictionary, x: float) -> void:
	var c := Vector2(f.x, f.y)
	if f.who != null and is_instance_valid(f.who) and f.who.hp > 0 and f.kind != "furrow" and f.kind != "drop": c = f.who.position
	var q: float = clampf(x / f.life, 0, 1)
	var fade := 1 - smoothstep(.7, 1.0, q)
	var n: int = f.seed
	match f.kind:
		"wet": fx.disc(c, f.r, Color(.10, .14, .16, .26 * (1 - q)))
		"burn":
			fx.disc(c, f.r, Color(.10, .07, .05, .5 * fade))
			fx.disc(c + Vector2(2, 1), f.r * .7, Color(.10, .07, .05, .3 * fade))
		"spark":
			var ink := OrbFX.inks("lightning")
			LateFX._star(fx, c, 11 * (1 - q), .4, ink[2])
			LateFX._star(fx, c, 9 * (1 - q), .4, ink[0])
			for i in 5: fx._bit(c + Vector2.from_angle(f.ang + (_rnd(n + i) - .5) * 1.5) * (6 + 26 * q * (.6 + .5 * _rnd(n * 3 + i))), 3.4 * (1 - q), f.ang + (_rnd(n + i) - .5) * 1.5, ink[i % 2 + 1], false, 2.0)
		"pit":
			var g := minf(1, x / .05)
			for i in 9:
				var a := i * TAU / 9 + _rnd(n + i)
				fx.disc(c + Vector2.from_angle(a) * f.r * (.75 + .3 * _rnd(n * 3 + i)) * g, f.r * .42, Color(Color("#7a5b38"), .8 * fade))
			for i in 6: fx.disc(c + Vector2.from_angle(i * 1.05) * f.r * .32 * g, f.r * (.5 + .12 * _rnd(n + i)), Color(Color("#3b2817"), fade))
			fx.disc(c + Vector2(1, 1.5), f.r * .5 * g, Color(Color("#21150c"), fade))
			for i in 4: fx.disc(c + Vector2.from_angle(i * 1.6 + n) * f.r * 1.5, 1.8, Color(Color("#5a4128"), fade))
		"dust":
			for i in 10:
				var a := i * TAU / 10 + _rnd(n + i)
				fx.disc(c + Vector2.from_angle(a) * f.r * (.7 + 1.0 * (1 - pow(1 - q, 2))), f.r * .42 * (1 - q), Color(Color("#cbbd97"), .75))
			fx.bits(c, q, 6, 26, 3.4, OrbFX.inks("earth"), f, .9)
		"furrow":
			if not is_instance_valid(f.who): return
			var to: Vector2 = f.who.position
			if to.distance_to(c) < 6: return
			var o: Vector2 = (to - c).normalized().orthogonal() * f.r * .5
			for i in 2:
				var m: Vector2 = o * (1 if i else -1)
				fx.ribbon([c + m, c.lerp(to, .5) + m, to + m], [0.0, 2.6, 2.0], Color(Color("#3b2817"), .6 * fade))
		"chunks":
			var ink := OrbFX.inks("earth")
			for i in 8:
				var a: float = f.ang + PI + (_rnd(n + i) - .5) * 3.6
				var go := 1 - pow(1 - minf(1, x / .3), 2)
				var at: Vector2 = c + Vector2.from_angle(a) * f.r * (.3 + .7 * _rnd(n * 5 + i)) * go
				var r := (3.4 + 3.4 * _rnd(n * 7 + i)) * (1 - smoothstep(.75, 1.0, q + .1 * _rnd(i)))
				if r < .5: continue
				fx._bit(at, r, i * 2.0 + go * 2, ink[1], true)
				fx.disc(at + Vector2(-.25, -.3) * r, r * .4, ink[0])
		"stars":
			for i in 3:
				var a := i * TAU / 3 + x * 5
				var at := c + Vector2(cos(a) * (f.r + 6), sin(a) * (f.r + 6) * .8)
				LateFX._star(fx, at, 6.6 * fade, x * 4, Color("#6d4f31"))
				LateFX._star(fx, at, 5.2 * fade, x * 4, Color("#ffe9a6"))
		"drop":
			if not is_instance_valid(f.who): return
			var ink := OrbFX.inks("fire")
			var at := c.lerp(f.who.position, smoothstep(0, 1, q))
			var d := c.direction_to(f.who.position)
			fx.ribbon([at + d * 3, at - d * 4, at - d * 17], [5.2, 5.0, 0.0], OrbFX.DARK)
			fx.ribbon([at + d * 2, at - d * 4, at - d * 14], [4.0, 3.8, 0.0], ink[2])
			fx.disc(at, 3.0, ink[0])
		"cut":
			var ink := OrbFX.inks("steel")
			for i in 6: fx._bit(c + Vector2.from_angle(f.ang + (i - 2.5) * .32) * (10 + f.r * q), 5.0 * (1 - q), f.ang + (i - 2.5) * .32, ink[0], true, 1.8)
		"blades":
			var ink := OrbFX.inks("steel")
			var go := 1 - pow(1 - minf(1, x / .25), 2.4)
			var small := 1 - smoothstep(.72, 1.0, q)
			for i in 4:
				var a: float = f.ang + PI + (i - 1.5) * .75 + (_rnd(n + i) - .5) * .4
				var at: Vector2 = c + Vector2.from_angle(a) * f.r * go * (.75 + .4 * _rnd(n * 3 + i))
				var d := Vector2.from_angle(a + go * (2.2 + i) * (1 if i % 2 else -1))
				var o := d.orthogonal() * 2.0
				for m in 2:
					var w := [4.6, 3.3] if m == 0 else [3.2, 2.1]
					fx.ribbon([at - d * 9 * small, at + o, at + d * 10 * small], [w[1] * small, w[0] * small, 0.0], OrbFX.DARK if m == 0 else ink[1])
				fx.ribbon([at - d * 7 * small + o * .4, at + o * 1.3, at + d * 8 * small], [0.0, 1.1 * small, 0.0], ink[0])
			for i in 2: LateFX._arcs(fx, c + Vector2.from_angle(f.ang + PI + (1.2 if i else -1.2)) * 9 * go, 4.0 * small, 1, 2.8, 2.6 * small, f.ang + i * PI + go, ink[2])
			if x < .2: for i in 3: LateFX._star(fx, c + Vector2.from_angle(n + i * 2.1) * 12, 5 * (1 - x / .2), 0, ink[0])
		"swirl":
			# (its last ring stays round whoever it holds up)
			var ink := OrbFX.inks("wind")
			if is_instance_valid(f.who): c += Vector2(-4, -26) * Artifacts.lift(f.who)
			var a: float = f.ang * x * 13
			var r: float = f.r * (1 + .06 * sin(x * 9)) * (1 - .35 * smoothstep(.8, 1.0, q))
			for i in 2: LateFX._arcs(fx, c, r - i * 7, 3 + i, f.ang * 1.75, (3.6 - i * .9) * fade, a * (1 - .25 * i) + i, Color("#7f98a4"), 2.5)
			for i in 2: LateFX._arcs(fx, c, r - i * 7, 3 + i, f.ang * 1.7, (2.4 - i * .7) * fade, a * (1 - .25 * i) + i + .02, ink[0], 2.5)
			LateFX._arcs(fx, c, r + 5, 5, f.ang * .5, 1.3 * fade, a * .7, Color("#cdb27a"), 1.0)
		"bound":
			# stalks that go over him and drive into the ground at both sides; at the end they draw back
			var ink := OrbFX.inks("plant")
			var g := (1 - pow(1 - clampf(x / .13, 0, 1), 3)) * (1 - smoothstep(.8, 1.0, q))
			if g < .03: return
			for i in 4:
				var a := i * PI / 4 + (_rnd(n + i) - .5) * .4
				var d := Vector2.from_angle(a)
				var o: Vector2 = d.orthogonal() * f.r * (.5 + .35 * _rnd(n * 3 + i)) * (1 if i % 2 else -1)
				var L: float = f.r + 9 + 5 * _rnd(n * 5 + i)
				var pts := []
				var wide := []
				for j in 11:
					var u := lerpf(-1, -1 + 2 * g, j / 10.0)
					pts.append(c + d * L * u + o * (1 - u * u) + d.orthogonal() * sin(u * 4 + i) * 2.5)
					wide.append(1.7 * (1 - .25 * absf(u)))
				fx.disc(c - d * L, 3.4 * g, Color("#3b2817"))
				if g > .9: fx.disc(c + d * L, 3.4, Color("#3b2817"))
				fx.ribbon(pts, wide.map(func(w): return w + .8), OrbFX.DARK)
				fx.ribbon(pts, wide, ink[1])
				fx.ribbon(pts.map(func(u): return u + Vector2(-.5, -.7)), wide.map(func(w): return w * .3), ink[0])
				if g > .7:
					var m: Vector2 = pts[3 + i]
					fx._leaf(m, a + 1.2, 5.0 * g, OrbFX.DARK)
					fx._leaf(m, a + 1.2, 3.8 * g, ink[i % 2])
		"needles":
			var ink := OrbFX.inks("frost")
			var g := 1 - pow(1 - clampf(x / .08, 0, 1), 3)
			var gone := smoothstep(.75, 1.0, q)
			for i in 5:
				var a: float = f.ang + (i - 2) * .34
				var d := Vector2.from_angle(a)
				var L: float = f.r * (1 - .16 * absf(i - 2)) * g * (1 - gone)
				var w := d.orthogonal() * 4.0 * (1 - gone)
				var b: Vector2 = c + d * f.from
				fx._plain([b + w * 1.35, b + d * (L + 3), b - w * 1.35], ink[2])
				fx._plain([b + w, b + d * L, b], ink[0])
				fx._plain([b, b + d * L, b - w], ink[1])
			if gone > 0: fx.bits(c, gone * .98, 12, f.r + 8, 4.4, ink, f, .9)
		"pop":
			var ink := OrbFX.inks("steam")
			LateFX._arcs(fx, c, f.r * (.5 + .5 * (1 - pow(1 - q, 2))), 6, .6, 3.0 * (1 - q), n, Color("#a8605f"), 2.0)
			LateFX._arcs(fx, c, f.r * (.45 + .5 * (1 - pow(1 - q, 2))), 6, .5, 1.8 * (1 - q), n + .4, ink[0], 2.0)

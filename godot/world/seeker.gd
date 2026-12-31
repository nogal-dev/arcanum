class_name Seeker
## A lance with the Seeking rune (v0.185, `docs/lanzas-orbes.md`): it goes from one enemy to the next, each element in its own way. This is its way: a list of points
## every STEP pixels (w.path), whose part ahead of the tip follows whoever it is after while they move. Lances asks here where it is; a lance without the rune has none.
## Of its way: `goals` [{e, s (how far along)}], still ahead; `turns` where it stops an instant or passes a circle [{s, c, a0, a1, hold, k (what), out}].

const STEP := 6.0
const PLACE := 60.0
const PIVOT := 52.0      # (frost: from its middle to its point)


## Is there anybody for it to go after? Then it has a way of its own.
static func plan(w: Dictionary, long: float) -> void:
	var goals := chain(w, w.o, w.way, long, RuneData.SEEK_CONE, most(w))
	if goals.is_empty(): return
	w.path = [w.o]
	w.times = [0.0]
	w.goals = goals.map(func(e): return {"e": e, "at": e.position, "s": 0.0})
	w.turns = []
	w.cap = long
	w.hold = 0.0
	w.pace = 1.0
	w.ver = 0
	w.passed = 0
	w.stage = 0
	w.under = false
	ahead(w)


static func most(w: Dictionary) -> int:
	var n: int = LanceData.KINDS.sand.eats if w.el == "sand" else LanceData.MOST
	return n - w.n


## Those it will go for, in order: the nearest within `cone` of where it is going, then the nearest to that one, never further than SEEK_NEXT nor back the way it came.
static func chain(w: Dictionary, from: Vector2, way: Vector2, long: float, cone: float, n: int) -> Array:
	var out := []
	var p := from
	var u := way
	var left := long
	var near: float = RuneData.SEEK_LEAST.get(w.el, 0.0)
	while out.size() < n:
		var best: Enemy = null
		var bd := INF
		for e: Enemy in Run.E:
			if not good(w, e) or out.has(e) or w.met.has(e): continue
			var v := e.position - p
			var d := v.length()
			var first: bool = out.is_empty() and w.n == 0
			if d > (left if first else minf(left, RuneData.SEEK_NEXT)) or (d < near and not first): continue
			var a := absf(u.angle_to(v))
			if a > cone: continue
			var worth := d * (1 + .5 * a)
			if worth >= bd or (w.el != "earth" and w.el != "sand" and Lances._free(p, v / maxf(d, 1), d, w.storey) < d - e.r - 8): continue
			bd = worth
			best = e
		if best == null: break
		out.append(best)
		var v := best.position - p
		left -= v.length()
		u = v.normalized()
		p = best.position
		cone = PI / 2 + .02
	return out


static func good(w: Dictionary, e: Enemy) -> bool:
	return Lances._here(e) and e.trouble == "" and not e.sunk and not e.has_meta("borne") and Storeys.reaches(maxi(0, w.storey) if w.storey >= 0 else Run.P.storey, e)


## Its way from the tip on, again.
static func ahead(w: Dictionary) -> void:
	w.ver += 1
	var i := int(w.d / STEP)
	w.path = w.path.slice(0, i + 1)
	w.turns = w.turns.filter(func(q): return q.s <= w.d)
	var pts: Array = [w.path[-1]]
	var u: Vector2 = w.way
	var left: float = w.cap - w.d
	var add := func(p: Vector2) -> void: pts.append(p)
	var at: float = i * STEP      # (how far along pts gets)
	var from: Vector2 = pts[0]
	if w.el in RuneData.SEEK_BENDS:
		var A := [from - u * PLACE, from]
		for g in w.goals: A.append(g.at)
		var v: Vector2 = (A[-1] - A[-2]).normalized()
		A.append(A[-1] + v * PLACE)
		if w.el != "fire" and w.el != "wind" and w.el != "water": A.append(A[-1] + v * PLACE)
		A.append(A[-1] + v * PLACE)
		# (through all of them but the last, which only says how it leaves)
		var end := A.size() - 2
		if w.el == "fire" and not w.goals.is_empty(): end -= 1
		for j in range(1, end):
			var a: Vector2 = A[j - 1]
			var b: Vector2 = A[j]
			var c: Vector2 = A[j + 1]
			var d: Vector2 = A[j + 2] if j + 2 < A.size() else c + (c - b)
			var last_fire: bool = w.el == "fire" and j == end - 1 and not w.goals.is_empty()
			if last_fire: c = _beside(w, b, c)
			for k in range(1, 25): add.call(_curve(a, b, c, d, k / 24.0))
			if last_fire: _coil(pts, A[j + 1], signf((c - b).cross(A[j + 1] - b)))
		if w.el in ["plant", "steam"] or (w.goals.is_empty() and w.n == 0):
			v = (pts[-1] - pts[-2]).normalized()
			add.call(pts[-1] + v * maxf(0, w.cap))
	else:
		var ring := at                 # (steel: how far from its last circle)
		if not w.turns.is_empty(): ring = w.turns[-1].s
		var p := from
		for j in w.goals.size():
			var g: Dictionary = w.goals[j]
			var v: Vector2 = p.direction_to(g.at) if p.distance_to(g.at) > 1 else u
			var next = w.goals[j + 1] if j + 1 < w.goals.size() else null
			var to: Vector2 = g.at
			match w.el:
				"steel":
					var leg := p.distance_to(to)
					if leg - (ring - at) > LanceData.KINDS.steel.every + 30 and w.stage + w.turns.filter(func(q): return q.s > w.d).size() < 3:
						ring = maxf(ring + LanceData.KINDS.steel.every, at + 10)
						if ring < at + leg - 40: w.turns.append({"s": ring, "c": p + v * (ring - at), "a0": v.angle(), "a1": v.angle(), "hold": 0.0, "k": "ring", "out": ring})
					if next != null:
						to = g.at + v * minf(50, Lances._free(g.at, v, 50, w.storey) - 14)
				"frost": if next != null: to = g.at + v * 42
				"sand": if next != null: to = g.at + v * minf(74, maxf(30, Lances._free(g.at, v, 74, w.storey) - 10))
			at += p.distance_to(to)
			add.call(to)
			if next != null:
				var t: Vector2 = to.direction_to(next.at)
				match w.el:
					"steel":
						w.turns.append({"s": at, "c": to, "a0": v.angle(), "a1": t.angle(), "hold": .24, "k": "ring", "out": at})
						ring = at
					"frost":
						# (it turns about its middle: its point goes from one side of it to the other)
						t = g.at.direction_to(next.at)
						var o: Vector2 = g.at + t * PIVOT - v * 10
						w.turns.append({"s": at, "c": g.at - v * 10, "a0": v.angle(), "a1": t.angle(), "hold": .3, "k": "needle", "out": at + to.distance_to(o)})
						at += to.distance_to(o)
						add.call(o)
						to = o
					"dark": w.turns.append({"s": at, "c": to, "a0": v.angle(), "a1": t.angle(), "hold": .1, "k": "dive", "out": at})
					"light": w.turns.append({"s": at, "c": to, "a0": v.angle(), "a1": t.angle(), "hold": .05, "k": "bounce", "out": at})
					"lightning": w.turns.append({"s": at, "c": to, "a0": v.angle(), "a1": t.angle(), "hold": .03, "k": "bounce", "out": at})
					"earth": w.turns.append({"s": at, "c": to, "a0": v.angle(), "a1": t.angle(), "hold": 0.0, "k": "star", "out": at})
					"sand": w.turns.append({"s": at, "c": to, "a0": v.angle(), "a1": t.angle(), "hold": 0.0, "k": "in", "out": at - g.at.distance_to(to)})
			p = to
			u = v
		var tail: float = {"sand": 0.0, "lightning": 0.0, "dark": 26.0, "light": 54.0}.get(w.el, maxf(40, w.cap - at)) if w.n > 0 or not w.goals.is_empty() else maxf(0, w.cap - at)
		if w.el == "steel":
			var had: int = w.stage + w.turns.filter(func(q): return q.s > w.d).size()
			ring = maxf(ring + LanceData.KINDS.steel.every, at + 34)
			while had < 3 and ring < at + tail - 20:
				w.turns.append({"s": ring, "c": p + u * (ring - at), "a0": u.angle(), "a1": u.angle(), "hold": 0.0, "k": "ring", "out": ring})
				had += 1
				ring += LanceData.KINDS.steel.every
		if tail > 0: add.call(p + u * tail)
	_walk(w, pts, i)
	# (a bend may run into what a straight way would clear: then straight it goes)
	if w.wall and w.el in RuneData.SEEK_BENDS and w.goals.any(func(g): return at(w, far(w, g.at, w.d - 20)).distance_to(g.at) > 48):
		w.path = w.path.slice(0, i + 1)
		var legs: Array = [from]
		for g in w.goals: legs.append(g.at)
		legs.append(legs[-1] + (legs[-2] as Vector2).direction_to(legs[-1]) * (maxf(60, w.cap) if w.el in ["plant", "steam"] else 60.0))
		_walk(w, legs, i)
	for g in w.goals: g.s = far(w, g.at, w.d - 20)
	if w.goals.is_empty() and w.n > 0 and w.el in ["water", "wind", "fire"]: w.L = minf(w.L, w.d + 70)


## Catmull-Rom.
static func _curve(a: Vector2, b: Vector2, c: Vector2, d: Vector2, u: float) -> Vector2:
	return .5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u * u * u)


## (Fire) Where it goes by the last of them, before it coils round it.
static func _beside(w: Dictionary, from: Vector2, c: Vector2) -> Vector2:
	var v := from.direction_to(c)
	return c + v.orthogonal() * (1 if w.seed % 2 else -1) * 42


static func _coil(pts: Array, c: Vector2, turn: float) -> void:
	var a := (pts[-1] - c as Vector2).angle()
	for j in range(1, 31): pts.append(c + Vector2.from_angle(a + turn * j * .165) * lerpf(42, 27, j / 30.0))


## Evenly spaced from the i-th on, until it has gone as far as it can or something stops it.
static func _walk(w: Dictionary, pts: Array, i: int) -> void:
	# (what it takes to turn doesn't count: a coil, a circle, a hole)
	var most: float = w.cap + {"fire": 240.0, "steel": 130.0, "frost": 180.0, "sand": 160.0}.get(w.el, 0.0)
	var left := STEP
	w.wall = false
	for j in range(1, pts.size()):
		var p: Vector2 = pts[j - 1]
		var q: Vector2 = pts[j]
		var d := p.distance_to(q)
		while d >= left and d > 0:
			p = p.move_toward(q, left)
			if (w.path.size()) * STEP > most: break
			if w.path.size() * STEP > 16 and w.path.size() * STEP > w.d and Run.zone.blocks_magic(p, 6, w.storey):
				w.wall = true
				break
			w.path.append(p)
			d = p.distance_to(q)
			left = STEP
		if w.wall: break
		left -= d
	w.L = maxf(w.d, (w.path.size() - 1) * STEP)
	w.far = w.L + (60 if w.wall else 0)
	if w.el == "light" and w.wall and w.L > w.d + 14: w.L -= 14


# ---- where it is

static func at(w: Dictionary, s: float) -> Vector2:
	var n: int = w.path.size()
	if n < 2 or s <= 0: return w.path[0] + w.first * s
	var f := s / STEP
	var i := int(f)
	if i >= n - 1: return w.path[-1] + (w.path[-1] - w.path[-2]).normalized() * (s - (n - 1) * STEP)
	return w.path[i].lerp(w.path[i + 1], f - i)


## Its point (turning, frost's goes round its middle).
static func tip(w: Dictionary) -> Vector2:
	if w.hold > 0 and w.turns[w.passed - 1].k == "needle": return w.turns[w.passed - 1].c + w.way * PIVOT
	return at(w, w.d)


static func dir(w: Dictionary, s: float) -> Vector2:
	var n: int = w.path.size()
	if n < 2: return w.way
	var i := clampi(int(s / STEP), 0, n - 1)
	var r := 2 if w.el in RuneData.SEEK_BENDS else 1
	var v: Vector2 = w.path[mini(n - 1, i + r)] - w.path[maxi(0, i - r + 1 if i < n - 1 else i - r)]
	return v.normalized() if v != Vector2.ZERO else w.way


## How far along it `p` is.
static func far(w: Dictionary, p: Vector2, from := 0.0) -> float:
	var best := 0.0
	var bd := INF
	for i in range(maxi(0, int(from / STEP)), w.path.size()):
		var d: float = w.path[i].distance_squared_to(p)
		if d < bd:
			bd = d
			best = i * STEP
	return best


## When its tip was there, or will be.
static func when(w: Dictionary, s: float) -> float:
	if s > w.d: return w.t + (s - w.d) / (w.v * w.pace)
	var f := maxf(0, s) / STEP
	var i := mini(int(f), w.times.size() - 1)
	return lerpf(w.times[i], w.times[i + 1], f - i) if i + 1 < w.times.size() else w.times[i]


## Is it on that stretch of it?
static func on(w: Dictionary, e: Enemy, half: float, a: float, b: float) -> bool:
	var s := maxf(0, a)
	while true:
		var p := at(w, minf(s, b))
		if absf(p.x - e.position.x) < 150 and absf(p.y - e.position.y) < 150 and Hits.touch(e, p.x, p.y, half): return true
		if s >= b: return false
		s += 12
	return false


# ---- its tip goes on

static func step(w: Dictionary, dt: float) -> void:
	var quick: float = maxf(.2, 1 + w.mods.speed)
	if w.hold > 0:
		var q: Dictionary = w.turns[w.passed - 1]
		w.hold -= dt * quick
		var k := smoothstep(.12, 1, 1 - maxf(0, w.hold) / q.hold)
		if q.k == "needle": w.way = Vector2.from_angle(lerp_angle(q.a0, q.a1, k))
		w.side = w.way.orthogonal() * -1
		if w.hold > 0: return
		w.hold = 0.0
		_log(w, q.out)
		w.d = q.out
		w.way = Vector2.from_angle(q.a1)
	_follow(w)
	var to: float = minf(w.L, w.d + w.v * w.pace * dt)
	var q = w.turns[w.passed] if w.passed < w.turns.size() else null
	if q != null and to >= q.s:
		to = minf(q.s, w.L)
		w.passed += 1
		q.t = w.t
		w.hold = q.hold
		match q.k:
			"ring":
				w.stage = mini(3, w.stage + 1)
			"dive":
				# (it runs on as a shadow, and leaps out of the next one's)
				w.under = not w.under
				w.pace = .5 if w.under else 1.0
	_log(w, to)
	w.d = to
	if w.hold <= 0 or w.el in RuneData.SEEK_BENDS: w.way = dir(w, w.d)
	w.side = w.way.orthogonal() * -1


static func _log(w: Dictionary, to: float) -> void:
	while w.times.size() * STEP <= to: w.times.append(w.t)


## Whoever it is after may have moved, or be gone.
static func _follow(w: Dictionary) -> void:
	w.goals = w.goals.filter(func(g): return not (w.met.has(g.e) and g.s <= w.d))
	if w.goals.is_empty(): return
	var g: Dictionary = w.goals[0]
	if is_instance_valid(g.e) and w.met.has(g.e): return
	# (what it is about to do beyond the one it has just gone through comes first)
	if w.passed < w.turns.size() and w.turns[w.passed].k != "ring" and w.turns[w.passed].s < g.s - 1: return
	var gone: bool = w.goals.any(func(o): return not good(w, o.e))
	if gone:
		var left := chain(w, Lances.tip(w), w.way, maxf(0, w.cap - w.d), RuneData.SEEK_CONE if w.n == 0 else PI / 2, most(w))
		w.goals = left.map(func(e): return {"e": e, "at": e.position, "s": 0.0})
	elif not w.goals.any(func(o): return o.e.position.distance_to(o.at) > 6): return
	for o in w.goals: o.at = o.e.position
	ahead(w)


## Who its tip has just gone through, from `a` to where it is.
static func through(w: Dictionary, a: float, half: float) -> Array:
	var last: bool = w.d >= w.L
	return Run.E.filter(func(e):
		if e.hp <= 0 or w.met.has(e) or not on(w, e, half, a, w.d): return false
		return last or far(w, e.position, a - 40) <= w.d + 3)

class_name OrbitSeeker
## Your orbits with the Seeking rune (v0.188, after the owner's drawings; numbers in OrbitData.SEEK, drawn by OrbitSeekFX). The ring stays with you, and what goes
## round leaves it for whoever has noticed you, each element in its own way, and comes back. Damage is as ever by the second. Orbits calls this when w.seek.
## Ways are laid from the middle of the orbit, so that they go with you; `turn` (how fast the orbit goes) hurries all of it.

const SQ := 48.0
const S := OrbitData.SEEK


static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eio(x: float) -> float: return smoothstep(0, 1, x)
static func lens(x: float) -> float: return sin(clampf(x, 0, 1) * PI)
static func wide(w: Dictionary) -> float: return w.R / OrbitData.KINDS[w.el].r      # (how much bigger than plain it is)
static func reach(w: Dictionary) -> float: return S.far.get(w.el, S.reach) * wide(w)


## Has `a` gone past `gate` in this step (turning the way the ring does)?
static func _past(was: float, now: float, gate: float) -> bool:
	var left := angle_difference(was, gate)
	return left >= 0 and left < .6 and angle_difference(now, gate) < 0


static func _can(w: Dictionary, e, more := 0.0) -> bool:
	return is_instance_valid(e) and Orbits._here(e) and e.aggro and Storeys.reaches(Storeys.yours_now(), e) and w.o.distance_to(e.position) - e.r < reach(w) + more and Channels._seen(w.o, e, w.storey)


## Those it can go for, the nearest first. `off`: only those the ring itself doesn't get to.
static func foes(w: Dictionary, off := 0.0) -> Array:
	var L := Run.E.filter(func(e): return _can(w, e) and w.o.distance_to(e.position) - e.r > off)
	L.sort_custom(func(a, b): return w.o.distance_squared_to(a.position) < w.o.distance_squared_to(b.position))
	return L


static func _ring_end(w: Dictionary) -> float:
	var z = OrbitData.KINDS[w.el].size
	return w.R + (z[0] if z is Array else z) * Orbits.big(w)


## The one it goes for, as long as it lasts; then the next.
static func _keep(w: Dictionary, off: float, on = null) -> Enemy:
	if _can(w, on, 24.0) and w.o.distance_to(on.position) - on.r > off - 10: return on
	var L := foes(w, off)
	return L[0] if not L.is_empty() else null


## One blow of its own: `every`, how long until the next, for what the element does by chance.
static func _strike(w: Dictionary, e: Enemy, share: float, every: float, seen := {}) -> void:
	var o := {"no_proc": Run.rand() > every / .4}
	Orbits._blow(w, e, share, 0.0, 7, o)
	var m := {"k": "hit", "p": e.position, "t": Run.time, "life": .28, "seed": randi() % 1000, "r": e.r}
	m.merge(seen, true)
	w.marks.append(m)


# ---------- ways

## A way measured along its length: {pts, at (how far each is), len}.
static func way(P: Array) -> Dictionary:
	var at := PackedFloat32Array([0.0])
	for i in range(1, P.size()): at.append(at[i - 1] + P[i - 1].distance_to(P[i]))
	return {"pts": P, "at": at, "len": at[at.size() - 1]}


static func on(W: Dictionary, d: float) -> Vector2:
	var P: Array = W.pts
	var i := clampi(W.at.bsearch(d), 1, P.size() - 1)
	var a: float = W.at[i - 1]
	return P[i - 1].lerp(P[i], clampf((d - a) / maxf(.001, W.at[i] - a), 0, 1))


## A smooth line through all of these.
static func through(P: Array, m := 8) -> Array:
	var L := []
	for i in P.size() - 1:
		for j in m: L.append(P[i].cubic_interpolate(P[i + 1], P[maxi(0, i - 1)], P[mini(P.size() - 1, i + 2)], j / float(m)))
	L.append(P[-1])
	return L


static func go(w: Dictionary, d: Dictionary, dt: float) -> void:
	match w.el:
		"fire": _fire(w, d, dt)
		"water": _water(w, d, dt)
		"earth": _earth(w, d, dt)
		"wind": _wind(w, d, dt)
		"lightning": Orbits._lightning(w, d, dt)
		"steel": _steel(w, d, dt)
		"plant": _plant(w, d)
		"frost": _frost(w, d, dt)
		"sand": _sand(w, d, dt)
		"steam": _steam(w, d, dt)
		"light": _light(w, d, dt)
		"dark": Orbits._dark(w, d, dt)


# ---------- fire: out of the ring, once round him the other way, and home: an eight

static func eight(w: Dictionary, to: Vector2, r: float) -> Dictionary:
	var c: Vector2 = to - w.o
	var D := maxf(c.length(), w.R + r + 6)
	var b := c.angle()
	var f := acos((w.R + r) / D)
	var P := [_dir(b - f) * w.R]
	for i in 25: P.append(_dir(b) * D + _dir(b - f + PI - (TAU - 2 * f) * i / 24.0) * r)
	P.append(_dir(b + f) * w.R)
	var W := way(P)
	W.merge({"b": b, "f": f, "mid": W.at[1] + (TAU - 2 * f) * r * .42})
	return W


static func _fire(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var pace := Orbits.turn(w)
	var balls: Array = s.balls.filter(func(b): return b.gone < 0)
	var n := balls.size()
	var more := 1 if Orbits.M("Satellite") else 0
	var dps: float = lerpf(d.dmg[0], d.dmg[1], clampf((n - d.from) / float(d.most - d.from), 0, 1))
	var ways := {}
	for e in foes(w, _ring_end(w)): ways[e] = eight(w, e.position, maxf(S.round, e.r + 14))
	var struck = null
	var them := Orbits._them(w, w.R * OrbitData.OUTER)
	for b in balls:
		var got := false
		var who = b.get("on")
		if who == null:
			var a: float = w.a + b.off
			for e in ways:
				var W: Dictionary = ways[e]
				if not _past(b.get("a", a), a, W.b - W.f): continue
				b.merge({"on": e, "W": W, "u": 0.0, "hit": false}, true)
				break
			b.a = a
			b.x = _dir(a) * w.R * minf(1, w.t / .25)
			if not b.has("on"):
				var p: Vector2 = w.o + b.x
				for e in them:
					if Orbits._touch(w, e, p, d.size * Orbits.big(w)) and Orbits._blow(w, e, dps * TAU / (n * d.turn), .95 * TAU / (n * d.turn * pace)):
						got = true
						w.marks.append({"k": "hit", "p": Hits.struck(e, p), "t": Run.time, "life": .28, "seed": randi() % 1000})
		if b.has("on"):
			var alive: bool = is_instance_valid(b.on) and ways.has(b.on)
			if alive: b.W = ways[b.on]
			var W: Dictionary = b.W
			# (the one behind waits, where the two halves of the eight cross and on another's heels)
			var x: Vector2 = on(W, b.u + 24)
			var slow := balls.any(func(o): return not is_same(o, b) and o.has("on") and is_same(o.on, b.on) and o.u > b.u and (o.u - b.u < .72 * SQ or o.u - b.u > 1.5 * SQ and o.get("x", Vector2.INF).distance_to(x) < .6 * SQ))
			b.u += S.flies * wide(w) * pace * (.45 if slow else 1.0) * dt
			if b.u >= W.mid and not b.hit:
				b.hit = true
				if alive:
					got = true
					# (its share is that of a whole lap, with the way there and back in it)
					var lap: float = (TAU - 2 * W.f) / d.turn + W.len / S.flies
					_strike(w, b.on, dps * lap / n, lap / n, {"p": Hits.struck(b.on, w.o + b.x)})
			if b.u >= W.len:
				b.off = W.b + W.f + (b.u - W.len) / w.R - w.a
				b.a = w.a + b.off
				b.x = _dir(b.a) * w.R
				b.erase("on")
			elif b.u < 0: b.x = _dir(W.b - W.f + b.u / w.R) * w.R
			else: b.x = on(W, b.u)
		if got: struck = b
	s.quiet = 0.0 if struck != null else s.quiet + dt
	if struck != null and n < d.most + more and w.t - s.added > .1:
		s.added = w.t
		var b := {"off": struck.off - .12, "off2": struck.get("off2", struck.off) - .12, "t": w.t, "gone": -1.0, "x": struck.x}
		if struck.has("on"): b.merge({"on": struck.on, "W": struck.W, "u": struck.u - .62 * SQ, "hit": false})
		s.balls.append(b)
	if s.quiet >= d.loses and n > d.from + more:
		s.quiet -= d.loses
		var least = null
		for b in balls: if least == null or b.t > least.t: least = b
		least.gone = w.t
	s.balls = s.balls.filter(func(b): return b.gone < 0 or w.t - b.gone < .3)
	var home: Array = s.balls.filter(func(b): return not b.has("on"))
	_order(home, "off")
	Orbits._room(home, dt)
	for b in s.balls:
		var T: Array = b.get_or_add("trail", [])
		# (pushed back by the others, it doesn't fold over itself)
		while T.size() > 2 and b.has("x") and (T[0] - T[1]).dot(b.x - T[0]) < 0: T.pop_front()
		if T.is_empty() or T[0].distance_to(b.get("x", T[0])) > 2.5: T.push_front(b.get("x", Vector2.ZERO))
		if T.size() > 30: T.pop_back()
	# Gemini's other ring stays a ring
	if Orbits.has_rune(w, "gemini"):
		for b in s.balls: b.get_or_add("off2", b.off)
		var out: Array = s.balls.map(func(b): return {"off": b.off2, "b": b})
		_order(out, "off")
		Orbits._room(out, dt)
		for o in out: o.b.off2 = o.off
		for o in out:
			var p: Vector2 = w.o + _dir(-(w.a + o.off)) * w.R * OrbitData.OUTER
			for e in them: if Orbits._touch(w, e, p, d.size * Orbits.big(w)): Orbits._blow(w, e, dps * TAU / (n * d.turn), .95 * TAU / (n * d.turn * pace), 1)
	# what it has scorched
	if w.t > .5:
		s.get_or_add("burnt", [])
		if s.burnt.is_empty() or Run.time - s.burnt[-1][1] > .035:
			var b: Dictionary = s.balls[randi() % s.balls.size()]
			if b.has("x"): s.burnt.append([w.o + b.x + _dir(randf() * TAU) * 5, Run.time, 4 + 6 * randf()])
		while not s.burnt.is_empty() and Run.time - s.burnt[0][1] > 1.6: s.burnt.pop_front()


static func _order(L: Array, k: String) -> void:
	for b in L: b[k] = fposmod(b[k], TAU)
	L.sort_custom(func(a, b): return a[k] < b[k])


# ---------- water: a bend of the river grows until it shuts behind him, and brings him along as the tide falls

## The closed way of the river, `k` of the way out to him (0 a circle); the same number of points always, evenly spread.
static func river(w: Dictionary) -> Dictionary:
	var g: Dictionary = w.s.get("bend", {})
	if g.is_empty() or g.k < .02: return {}
	if g.get("at", -1.0) == w.t: return g.way
	var R: float = w.R
	var r: float = lerpf(.35, .92, g.k) * SQ
	var D: float = g.d * g.k
	if D <= R - r + 2: return {}
	var y := acos(clampf((R - r) / D, -1, 1))
	var E := _dir(g.b) * D
	var P := []
	for i in 26: P.append(_dir(g.b + PI + (PI - y) * i / 25.0) * R)
	var side := .32 * SQ * seg(g.k, .4, 1)
	var a0 := _dir(g.b - y)
	for i in range(1, 9): P.append((a0 * R).lerp(E + a0 * r, i / 9.0) + _dir(g.b + PI / 2) * side * pow(lens(i / 9.0), 1.5))
	for i in 21: P.append(E + _dir(g.b - y + 2 * y * i / 20.0) * r)
	var b0 := _dir(g.b + y)
	for i in range(1, 9): P.append((E + b0 * r).lerp(b0 * R, i / 9.0) + _dir(g.b - PI / 2) * side * pow(lens(i / 9.0), 1.5))
	for i in 26: P.append(_dir(g.b + y + (PI - y) * i / 25.0) * R)
	for n in 3:
		var Q := P.duplicate()
		var m := P.size()
		for i in m: P[i] = (Q[i - 1] + 2 * Q[i] + Q[(i + 1) % m]) / 4
	P.append(P[0])
	var W := way(P)
	W.from = g.b + PI      # (which angle of the ring its first point is)
	g.at = w.t
	g.way = W
	return W


## Where the river is at `u` (an angle of the ring) and `d` units further on, `off` to its outer side.
static func bank(w: Dictionary, W: Dictionary, u: float, d := 0.0, off := 0.0) -> Vector2:
	if W.is_empty(): return w.o + _dir(u + d / w.R) * (w.R + off)
	var l := fposmod((u - W.from) / TAU * W.len + d, W.len)
	var p := on(W, l)
	if off == 0: return w.o + p
	var v := on(W, fposmod(l + 3, W.len)) - on(W, fposmod(l - 3, W.len))
	return w.o + p + Vector2(v.y, -v.x).normalized() * off


static func _water(w: Dictionary, d: Dictionary, dt: float) -> void:
	Orbits._water(w, d, dt)
	var g: Dictionary = w.s.get_or_add("bend", {"k": 0.0, "b": 0.0, "d": 0.0, "on": null, "last": null, "rose": false})
	var t: float = fposmod(w.t * Orbits.turn(w), d.tide * 2)      # (it rises for the first half)
	var up: bool = t < d.tide
	if up and g.k <= .02 and t < d.tide * .5:
		var L := foes(w, _ring_end(w))
		if L.size() > 1: L = L.filter(func(e): return not is_same(e, g.last))
		g.on = L[0] if not L.is_empty() else null
		if g.on != null: g.last = g.on
	var ok: bool = _can(w, g.on, 30.0) and w.o.distance_to(g.on.position) > w.R * .8
	if g.on != null and ok:
		var v: Vector2 = g.on.position - w.o
		g.b = v.angle() if g.k <= .02 else lerp_angle(g.b, v.angle(), minf(1, dt * 10))
		g.d = v.length() + g.on.r * .3 if g.k <= .02 else move_toward(g.d, v.length() + g.on.r * .3, dt * 260)
	else: g.on = null
	var want := 1.0 if g.on != null and up else 0.0
	g.k = move_toward(g.k, want, dt * Orbits.turn(w) / (.8 if want > 0 else (1.7 if g.on != null else .5)))
	g.e = eio(g.k)
	var k0: float = g.k
	g.k = g.e
	g.at = -1.0
	var W := river(w)
	if g.on != null and not W.is_empty():
		if g.k > .75 or not up:
			if Orbits._blow(w, g.on, d.dmg[0] * d.every * S.floods, d.every / Orbits.turn(w)): w.marks.append({"k": "hit", "p": g.on.position, "t": Run.time, "life": .3, "seed": randi() % 1000, "r": g.on.r})
		if not up and g.on.position.distance_to(w.o) > w.R: Orbits._shove(g.on, g.on.position.direction_to(w.o) * d.push * 1.1 * lens(t / d.tide - 1) * dt * Orbits.turn(w), dt)
	# (and whoever its arms go over)
	if not W.is_empty():
		for e in Orbits._them(w, g.d + SQ):
			if is_same(e, g.on) or not W.pts.any(func(p): return e.position.distance_to(w.o + p) < 17 + e.r) or not Channels._seen(w.o, e, w.storey): continue
			if Orbits._blow(w, e, d.dmg[0] * d.every, d.every / Orbits.turn(w)): w.marks.append({"k": "hit", "p": e.position, "t": Run.time, "life": .3, "seed": randi() % 1000, "r": e.r})
	g.shown = g.k
	g.k = k0


# ---------- earth: a sling. The lap stretches toward him, with you at one end: slow out there, very fast as it comes past you

static func _earth(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	if not s.has("th"): s.merge({"th": range(s.n).map(func(j): return w.a + j * TAU / s.n), "e": 0.0, "ax": w.a, "on": null})
	s.on = _keep(w, w.R + d.size * Orbits.big(w) * .6, s.on if is_instance_valid(s.on) else null)
	var near: float = S.close * wide(w)
	var want := 0.0
	if s.on != null:
		var v: Vector2 = s.on.position - w.o
		var far := maxf(w.R, v.length() - 5)
		want = (far - near) / (far + near)
		if s.e < .04: s.ax = v.angle()
		var off := angle_difference(s.ax, v.angle())
		if absf(off) > .5: want *= .45
		s.ax += clampf(off, -dt * 6, dt * 6)
	s.e = move_toward(s.e, want, dt * .6)
	s.pe = lerpf(w.R, near, minf(1, s.e / .35))
	var p: float = s.pe * (1 + s.e)
	var A: float = p / (1 - s.e * s.e)
	var h: float = TAU * A * A * sqrt(1 - s.e * s.e) * d.turn * Orbits.turn(w) / TAU      # (a lap takes as long however far it goes)
	for j in s.n: s.th[j] += h / pow(sling(w, s.th[j]), 2) * dt
	Orbits._earth(w, d, dt)


static func sling(w: Dictionary, a: float) -> float: return w.s.pe * (1 + w.s.e) / (1 - w.s.e * cos(a - w.s.ax))


# ---------- wind: a gust comes off the ring, goes round behind him and throws him aside

static func _wind(w: Dictionary, d: Dictionary, dt: float) -> void:
	Orbits._wind(w, d, dt)
	var s: Dictionary = w.s
	s.get_or_add("gusts", [])
	var pace := Orbits.turn(w)
	if w.t - s.get("blew", -9.0) > S.gust_every / pace and w.t > .4:
		for e in foes(w, _ring_end(w)):
			if s.get_or_add("told", {}).get(e, -9.0) > w.t - S.gust_each / pace: continue
			s.told[e] = w.t
			s.blew = w.t
			s.gusts.append({"t": w.t, "on": e, "o": w.o, "to": e.position, "a": w.o.angle_to_point(e.position), "r": maxf(.8 * SQ, e.r + 18), "hit": false, "seed": randi() % 1000})
			break
	for g in s.gusts:
		var x: float = (w.t - g.t) * pace / S.gust
		if not g.hit and is_instance_valid(g.on) and Orbits._here(g.on): g.to = g.on.position
		if not g.hit or not g.has("W"): g.W = _gust(g, w.R)
		if x > .7 and not g.hit:
			g.hit = true
			if not is_instance_valid(g.on) or not Orbits._here(g.on): continue
			_strike(w, g.on, lerpf(d.dmg[0], d.dmg[1], s.fast) * S.gust_each, S.gust_each, {"life": .38})
			if is_instance_valid(g.on): Orbits._shove(g.on, _dir(g.a - 1.3) * S.throws)
	s.gusts = s.gusts.filter(func(g): return (w.t - g.t) * pace < S.gust + .42)


static func _gust(g: Dictionary, R: float) -> Dictionary:
	var P := []
	for q: Array in [[-1.35, .85], [-.62, 1.09]]: P.append(g.o + _dir(g.a + q[0]) * R * q[1])
	for x: float in [-1.35, -.6, .15, .9, 1.65, 2.4, 2.9]: P.append(g.to + _dir(g.a + x) * g.r)
	var X: Vector2 = P[-1]
	for x: float in [.55, 1.1, 1.7, 2.4]: P.append(X + _dir(g.a - 1.45) * x * SQ + _dir(g.a + .1) * .1 * x * SQ)
	return way(through(P, 6))


# ---------- steel: the sword that comes by in front of him turns its point, stabs and is back in its place

## Where the middle of a sword is, and which way it points.
static func sword(w: Dictionary, b: Dictionary) -> Array:
	var a: float = w.a + b.off
	var p: Vector2 = w.o + _dir(a) * w.R
	var h := a + PI / 2 - .28
	var g: Dictionary = b.get("stab", {})
	if g.is_empty(): return [p, h]
	var x: float = (w.t - g.t) * Orbits.turn(w) / S.stab
	var to: float = w.o.angle_to_point(g.to)
	var D: float = maxf(w.o.distance_to(g.to) - g.r * .5 - OrbitData.KINDS.steel.long * Orbits.big(w) * .5, w.R)
	var q := eio(x / .36) if x < .36 else 1.0 if x < .46 else 1 - eio(seg(x, .46, 1))
	return [p.lerp(w.o + _dir(to) * D, q), lerp_angle(h, to, eio(seg(x, 0, .3)) * (1 - eio(seg(x, .66, 1))))]


static func _steel(w: Dictionary, d: Dictionary, dt: float) -> void:
	var L := foes(w, _ring_end(w))
	var n: int = maxi(3, w.s.swords.size())
	for b in w.s.swords:
		var a: float = w.a + b.off
		var was: float = b.get("a", a)
		b.a = a
		if b.has("stab"):
			var g: Dictionary = b.stab
			var x: float = (w.t - g.t) * Orbits.turn(w) / S.stab
			var ok: bool = is_instance_valid(g.on) and Orbits._here(g.on)
			if ok and x < .46: g.to = g.on.position
			if x >= .36 and not g.hit:
				g.hit = true
				if ok: _strike(w, g.on, d.dmg[0] * TAU / (n * d.turn), TAU / (n * d.turn), {"p": Hits.struck(g.on, w.o)})
			if x >= 1: b.erase("stab")
		elif w.t - b.t > .35:
			for e in L:
				if not _past(was, a, w.o.angle_to_point(e.position) - .35): continue
				b.stab = {"on": e, "t": w.t, "to": e.position, "r": e.r, "hit": false}
				break
	Orbits._steel(w, d, dt)


## Let go: they share out whoever is there, and each stays stuck beside its own.
static func loose(w: Dictionary, d: Dictionary) -> bool:
	var L := foes(w)
	if L.is_empty(): return false
	var n := 0
	for ring in Orbits.rings(w).size():
		for b in w.s.swords:
			var q := sword(w, b)
			if ring > 0: q = [w.o + _dir(-(w.a + b.off)) * w.R * OrbitData.OUTER, -(w.a + b.off) - PI / 2 + .28]
			var e: Enemy = L[n % L.size()]
			w.s.fly.append({"p": q[0], "goal": e, "nth": n / L.size(), "to": e.position, "way": q[0].direction_to(e.position), "from": q[1], "t": -.14 - S.shares * n, "stuck": -1.0, "seed": randi() % 1000})
			n += 1
	w.gone = d.stuck + 1.0 + S.shares * n
	if n >= d.claps: Channels._clap({"el": "steel"})
	Sound.play("hit_steel", w.o, 0, 1.2)
	return true


# ---------- plant: a flower goes out on a stem of its own, strikes, and brings the fruit back

## Where the flower that is out has its root and where it is: {S, tip, q (how far out), x (how much of its way is done)}.
static func bloom(w: Dictionary) -> Dictionary:
	var g: Dictionary = w.s.get("go", {})
	if g.is_empty(): return {}
	var x: float = ((w.t if w.ended < 0 else w.ended) - g.t) * Orbits.turn(w) / S.stem
	var a: float = w.a + g.i * TAU / OrbitData.KINDS.plant.flowers
	var root: Vector2 = w.o + _dir(a) * w.R
	var to: Vector2 = g.to - w.o.direction_to(g.to) * (g.r + 6)
	var q := 1 - pow(1 - x / .32, 2.2) if x < .32 else 1.0 if x < .46 else 1 - eio(seg(x, .46, 1))
	if w.ended >= 0: q *= 1 - eio(seg(w.t - w.ended, 0, .3))
	return {"S": root, "tip": root.lerp(to, q), "q": q, "x": x, "a": a}


static func _plant(w: Dictionary, d: Dictionary) -> void:
	var g: Dictionary = w.s.get_or_add("go", {})
	var pace := Orbits.turn(w)
	if not g.is_empty():
		var x: float = (w.t - g.t) * pace / S.stem
		var ok: bool = is_instance_valid(g.on) and Orbits._here(g.on)
		if ok and x < .46: g.to = g.on.position
		if x >= .32 and not g.hit:
			g.hit = true
			if ok:
				g.fruit = true
				_strike(w, g.on, d.dmg[0] * S.stem_every, S.stem_every, {"life": .6, "p": Hits.struck(g.on, w.o)})
		if x >= 1:
			if g.fruit:
				var f := bloom(w)
				var at: Vector2 = w.o + _dir(f.a) * 20
				if Run.zone.bad_step(at, 6, maxi(0, w.storey)): at = w.o
				Orbits.fruits.append({"p": at, "from": f.tip, "t": 0.0, "storey": w.storey, "seed": randi() % 1000, "eaten": -1.0, "trod": -1.0})
				w.s.fruit = w.t
			w.s.go = {}
	elif w.t > .7 and w.t - w.s.get("went", -9.0) > S.stem_every / pace:
		for e in foes(w, _ring_end(w)):
			var b: float = w.o.angle_to_point(e.position)
			for i in d.flowers:
				if w.s.go.is_empty() and absf(angle_difference(w.a + i * TAU / d.flowers, b - .55)) < .09:
					w.s.go = {"i": i, "on": e, "t": w.t, "to": e.position, "r": e.r, "hit": false, "fruit": false}
					w.s.went = w.t
	Orbits._plant(w, d)


# ---------- frost: only the full one leaves the ring, straight at him, and another is born in its place

static func _frost(w: Dictionary, d: Dictionary, dt: float) -> void:
	Orbits._frost(w, d, dt)
	var s: Dictionary = w.s
	s.get_or_add("out", [])
	for b in s.balls:
		var a: float = w.a + b.off
		var was: float = b.get("a", a)
		b.a = a
		if b.fat < .99 or w.t - s.get("left", -9.0) < S.full_every / Orbits.turn(w) or not s.out.is_empty(): continue
		for e in foes(w, _ring_end(w)):
			var v: Vector2 = e.position - w.o
			# (where its way round points at him)
			if not _past(was, a, v.angle() - acos(clampf(w.R / v.length(), -1, 1))): continue
			var i: int = s.balls.find(b)
			var p: Vector2 = w.o + _dir(a) * w.R
			s.out.append({"p": p, "way": p.direction_to(e.position), "on": e, "r": d.size[1] * Orbits.big(w), "t": w.t, "gone": 0.0, "b": s.rolls[i].b if s.has("rolls") else Basis(), "trail": [], "stop": -1.0})
			s.left = w.t
			b.merge({"fat": 0.0, "born": w.t + .35, "last": w.t + .35}, true)
			if s.has("rolls"): s.rolls[i].trail = []
			break
	fly(w, d, dt)


## Those already on their way, also once you have let go.
static func fly(w: Dictionary, d: Dictionary, dt: float) -> void:
	for q in w.s.get("out", []):
		if q.stop >= 0: continue
		if is_instance_valid(q.on) and Orbits._here(q.on): q.way = _dir(rotate_toward(q.way.angle(), q.p.angle_to_point(q.on.position), dt * 7))
		var step: float = S.rolls * dt * minf(1.4, Orbits.turn(w))
		q.p += q.way * step
		q.gone += step
		var v: Vector2 = q.way * step
		q.b = (Basis(Vector3(-v.y, v.x, 0).normalized(), step / q.r) * q.b).orthonormalized()
		if q.trail.is_empty() or q.trail[-1][0].distance_to(q.p) > 9: q.trail.append([q.p, Run.time, q.r])
		var hit = null
		for e in Run.E:
			if not Orbits._here(e) or not Storeys.reaches(maxi(0, w.storey), e) or not Hits.touch(e, q.p.x, q.p.y, q.r): continue
			if hit == null or q.p.distance_squared_to(e.position) < q.p.distance_squared_to(hit.position): hit = e
		if hit != null:
			Run.fx_ctx = {"tier": w.tier, "el": "frost"}
			Orbits._blow(w, hit, d.dmg[1], 0.0, 7, {"no_proc": false})
			if is_instance_valid(hit) and Orbits._here(hit): Combat.freeze_e(hit, d.freezes)
			Run.fx_ctx = {}
		if hit != null or q.gone > reach(w) * 1.7 or Run.zone.blocks_magic(q.p, 10, w.storey):
			q.stop = w.t
			if hit == null: MagicMarks.hit("frost", q.p, q.way)
			w.marks.append({"k": "burst", "p": q.p + q.way * 8, "t": Run.time, "life": .5, "seed": randi() % 1000, "r": q.r, "full": true})
	if w.s.has("out"): w.s.out = w.s.out.filter(func(q): return q.stop < 0 or w.t - q.stop < .8)


# ---------- sand: a second circle opens under him, and the sand runs to it through a neck

static func _sand(w: Dictionary, d: Dictionary, dt: float) -> void:
	Orbits._sand(w, d)
	var g: Dictionary = w.s.get_or_add("far", {"k": 0.0, "p": w.o, "on": null, "t": 0.0, "seed": 0.0})
	var R := Orbits.circle(w)
	var stays: bool = _can(w, g.on, 20.0) and w.o.distance_to(g.on.position) > R + g.on.r * .5
	if g.on != null and not stays: g.on = null
	if g.on == null and g.k <= 0 and w.t > d.opens:
		var L := foes(w).filter(func(e): return w.o.distance_to(e.position) > R + e.r * .5)
		if not L.is_empty():
			g.on = L[0]
			g.p = g.on.position
			g.t = w.t
	if g.on != null: g.p = g.p.lerp(g.on.position, minf(1, dt * 9))
	g.k = move_toward(g.k, 1.0 if g.on != null else 0.0, dt * Orbits.turn(w) / (.6 if g.on != null else .3))
	var r := second(w)
	if r < 8: return
	for e in Orbits._them(w, reach(w) + r):
		if e.position.distance_to(g.p) < r + e.r * .5 and Channels._seen(w.o, e, w.storey): Orbits._blow(w, e, d.dmg[0] * d.every, d.every / Orbits.turn(w))


static func second(w: Dictionary) -> float:
	var g: Dictionary = w.s.get("far", {})
	return 0.0 if g.is_empty() else S.second * wide(w) * eio(g.k) * (1 - eio(seg(w.t - w.ended, .1, .4)) if w.ended >= 0 else 1.0)


# ---------- steam: both arms bend toward him, plaited, and close round him, one on each side

static func _steam(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	if not s.has("born"): s.merge({"born": [], "went": 0.0, "bend": 0.0, "to": w.o, "on": null, "r": 14.0, "n": 0})
	if not _can(w, s.on, 40.0) or w.o.distance_to(s.on.position) < 1.35 * SQ:
		s.on = null
		var L := foes(w, 1.35 * SQ)
		if not L.is_empty(): s.on = L[0]
	if s.on != null:
		if s.bend <= 0: s.to = s.on.position
		s.to = s.to.move_toward(s.on.position, dt * 9 * SQ)
		s.r = move_toward(s.r, s.on.r, dt * 40)
	s.bend = move_toward(s.bend, 1.0 if s.on != null else 0.0, dt / .8)
	var v := Orbits.speed(w) * lerpf(1, S.hurries, eio(s.bend))
	s.went += v * dt
	var every: float = 5.1
	while s.went - (s.born[-1][1] if not s.born.is_empty() else -every) >= every:
		s.n += 1
		s.born.append([w.a, s.born[-1][1] + every if not s.born.is_empty() else 0.0, s.n])
	var most := lerpf(w.R, w.o.distance_to(s.to) + 2 * SQ, eio(s.bend))
	while not s.born.is_empty() and s.went - s.born[0][1] > maxf(most, w.R) + 20: s.born.pop_front()
	# who is in it: him all the time it holds him; the rest as it goes over them
	var lap: float = TAU / (d.turn * d.arms) 
	var L := puffs(w, 3)
	for e in Orbits._them(w, maxf(most, w.R)):
		var share: float = lerpf(d.dmg[0], d.dmg[1], smoothstep(1.5, 3.0, w.o.distance_to(e.position) / SQ))
		if is_same(e, s.on) and s.bend > .7:
			if s.went > w.o.distance_to(e.position) + 4: Orbits._blow(w, e, share * .4, .4 / Orbits.turn(w), 7)
			continue
		if L.any(func(q): return Hits.touch(e, q[0].x, q[0].y, q[1])) and Channels._seen(w.o, e, w.storey): Orbits._blow(w, e, share * lap, lap / Orbits.turn(w))


## Every puff of it (or one in `each`): [where, how big, how far along].
static func puffs(w: Dictionary, each := 1) -> Array:
	var out := []
	var s: Dictionary = w.s
	if not s.has("born"): return out
	var c: Vector2 = s.to - w.o
	var D := maxf(c.length(), 1.35 * SQ)
	var b := c.angle()
	var bd := eio(s.bend)
	var hug: float = maxf(.8 * SQ, s.r + 20)
	var lim := lerpf(w.R, D + hug * PI * .8, bd)
	var off: float = w.t - w.ended if w.ended >= 0 else -1.0
	var big := Orbits.big(w)
	for q in s.born:
		var i: int = q[2]
		if i % each: continue
		var r: float = 14 + s.went - q[1]
		var far := eio(seg(r, lim * lerpf(.78, .86, bd), lim * 1.04))
		var bent := bd * eio(seg(r, .75 * SQ, 3.1 * SQ if D > 3.6 * SQ else D * .8))
		for j in s.arms:
			var sd := i * 4 + int(j)
			var a: float = q[0] + j * TAU / s.arms
			var side := 1.0 if j % 2 else -1.0
			var thick := .5 + .5 * sin(i * .9 + j * 2 + 1.3 * sin(i * .31))
			var wisp := OrbFX.rnd(sd + 17) < .15
			var sc: float = (OrbFX.rnd(sd + 11) - .5) * lerpf(10 + .36 * r, .36 * SQ, bent) * (.75 + .5 * thick) * (1.6 if wisp else 1.0)
			var size: float = Orbits.puff(w, r) * lerpf(1, .82, bent) * (.62 + .5 * OrbFX.rnd(sd * 3)) * (.85 + .25 * thick) * (.42 if wisp else 1.0) * minf(1, (r - 13) / 14.0) * (1 - far)
			if off >= 0: size *= 1 - eio(seg(off, .1 + .5 * r / D * bd + .15 * OrbFX.rnd(sd + 5), .4 + .5 * r / D * bd + .15 * OrbFX.rnd(sd + 5)))
			if size < 1: continue
			var p: Vector2
			if bd > .02 and r > D:      # (round him, each arm by its side)
				var turn := (r - D) / hug * bd
				p = w.o + _dir(b) * D + _dir(b + side * (PI / 2 - turn)) * (hug + sc * .5)
			else:
				var close := eio(seg(r, D - 1.7 * SQ, D - .1 * SQ))
				var snake: float = bent * lerpf(.42 * SQ * sin(r / SQ * 2.1 - w.t * 1.6 + j * PI), side * hug, close)
				var u := _dir(a + angle_difference(a, b) * bent)
				p = w.o + u * r + u.orthogonal() * (sc + snake)
			out.append([p, size, r])
	return out


# ---------- light: a flame goes off to turn round each of them, without letting go of its thread

static func flame(w: Dictionary, b: Dictionary) -> Vector2:
	var p: Vector2 = w.o + _dir(w.a + b.off) * w.R
	var g: Dictionary = b.get("round", {})
	if g.is_empty(): return p
	var x: float = (w.t if w.ended < 0 else w.ended) - g.t
	return p.lerp(g.to + _dir(g.b - 1.75 + S.circles * Orbits.turn(w) * maxf(0, x - .32)) * g.r, eio(g.k))


static func _light(w: Dictionary, d: Dictionary, dt: float) -> void:
	var L := foes(w, _ring_end(w))
	var all: Array = w.s.flames
	var n := all.size()
	var taken := all.filter(func(b): return b.has("round") and b.round.on != null).map(func(b): return b.round.on)
	var out := taken.size()
	for b in all:
		var a: float = w.a + b.off
		var was: float = b.get("a", a)
		b.a = a
		if b.has("round"):
			var g: Dictionary = b.round
			if g.on != null and not (_can(w, g.on, 24.0) and w.o.distance_to(g.on.position) - g.on.r > _ring_end(w) - 10): g.on = null
			if g.on != null: g.to = g.on.position
			g.k = move_toward(g.k, 1.0 if g.on != null else 0.0, dt / .45)
			if g.on != null and g.k >= 1 and w.t - g.hit >= S.sears / Orbits.turn(w):
				g.hit = w.t
				_strike(w, g.on, (d.dmg[0] + d.dmg[1] * maxi(0, n - d.from)) * S.sears, S.sears, {"p": Hits.struck(g.on, flame(w, b)), "life": .3})
			if g.on == null and g.k <= 0: b.erase("round")
		elif w.t > .5 and out < n - 1:
			for e in L:
				if taken.any(func(o): return is_same(o, e)) or not _past(was, a, w.o.angle_to_point(e.position) - .75): continue
				b.round = {"on": e, "t": w.t, "to": e.position, "r": maxf(S.round, e.r + 14), "b": w.o.angle_to_point(e.position), "k": 0.0, "hit": -9.0}
				taken.append(e)
				out += 1
				break
	Orbits._light(w, d, dt)


# ---------- darkness: your shadow stops going round you: it stretches out to him, claws, and comes back

## (Orbits._dark) Where the shadow is, if it has gone for somebody. Is it there?
static func stretch(w: Dictionary, b: Dictionary, dt: float) -> bool:
	var i: int = w.s.shades.find(b)
	var L := foes(w)
	var on_ = b.get("prey")
	if not _can(w, on_, 24.0) or b.away > 0: on_ = null
	if on_ == null and not L.is_empty() and w.t > .5 and b.away <= 0: on_ = L[mini(i, L.size() - 1)]
	b.prey = on_
	b.out = move_toward(b.get("out", 0.0), 1.0 if on_ != null else 0.0, dt / (.42 if on_ != null else .55))
	if on_ != null: b.at = on_.position if b.out < .1 else b.at.move_toward(on_.position, dt * 10 * SQ)
	if b.out <= 0: return false
	var v: Vector2 = b.at - w.o
	var u := v.normalized()
	# (from one side of him to the other, all the time)
	var p: Vector2 = w.o + u * maxf(20, v.length() - S.arm) + u.orthogonal() * .42 * SQ * sin(w.t * 3.6 * Orbits.turn(w) + i * PI)
	b.p = b.p.lerp(p, eio(b.out))
	return on_ != null and b.out > .9

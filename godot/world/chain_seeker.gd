class_name ChainSeeker
## A chain with the Seeking rune (v0.193, docs/cadenas.md): it goes first to those it hasn't touched, round a corner if it has to; and with nobody new left it comes back to
## one it has touched, or to the only one there is, until its jumps run out. Each element comes back in its own way (numbers in ChainData.SEEK, seen by ChainFX).
## A leg of its own has a way: `mids` (the points it goes through, from which both ends are seen) or `petal` (which way it goes out of him before it comes back in, and `R`,
## how far). The rest of Chains asks here only when w.seek.

const WIDE := 1.3


static func K() -> Dictionary: return ChainData.SEEK
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)


## What the n-th touch of the same one does (0: the first), at jump i.
static func share(w: Dictionary, n: int, i: int) -> float:
	if Chains.M("Return") and i >= w.n - 1 and w.el in K().back: return K().fade[2]
	return K().fade[mini(n, 2)]


# ---------- whom, and which way

## A point from which both are seen, no further round than `reach`; `least`: how far aside it has to be. INF if there is none.
static func via(w: Dictionary, p: Vector2, q: Vector2, reach: float, least := 0.0) -> Vector2:
	var o := p.direction_to(q).orthogonal()
	for off: float in [36.0, 60.0, 88.0, 120.0, 156.0]:
		if off < least: continue
		for side: float in ([1.0, -1.0] if w.seed % 2 else [-1.0, 1.0]):
			for u: float in [.5, .3, .7]:
				var m := p.lerp(q, u) + o * off * side
				if p.distance_to(m) + m.distance_to(q) > reach or Run.zone.blocks_magic(m, 20, w.storey): continue
				if clear(w, p, m) and clear(w, q, m): return m
	return Vector2.INF


static func clear(w: Dictionary, p: Vector2, q: Vector2) -> bool:
	var far := p.distance_to(q)
	return far < 20 or Novas.lit(p, p.direction_to(q), far, w.storey) >= far


## {e, mids} or {e, self}: whoever it hasn't touched and is nearest by the way it would go; then those it has, the least touched first; then the same one again.
## `had`: how many times each has been touched ({e: n}); `most`: no more than this on the same one.
static func next(w: Dictionary, p: Vector2, cur, had: Dictionary, fresh := false, most := 99) -> Dictionary:
	var L: Array = Run.E.filter(func(e): return Chains._here(e) and not is_same(e, cur) and p.distance_to(e.position) < w.reach and (not Storeys.on() or Storeys.reaches(Storeys.yours_now(), e)))
	L.sort_custom(func(a, b): return p.distance_squared_to(a.position) < p.distance_squared_to(b.position))
	var taken: Array = Chains._ivied() if w.el == "plant" else []
	var best := {}
	var bn := 99
	var bd := INF
	for e: Enemy in L:
		var n: int = had.get(e, 0)
		if n > bn or n >= most or fresh and n > 0 or n == 0 and e in taken: continue
		var d := p.distance_to(e.position)
		if n == bn and d >= bd: continue
		var mids := []
		if not Chains._seen(p, e):
			# (coming back, it takes the corner a little wider, so that the two don't lie one on the other)
			var m := via(w, p, e.position, w.reach, 58.0) if n > 0 else Vector2.INF
			if m == Vector2.INF: m = via(w, p, e.position, w.reach)
			if m == Vector2.INF: continue
			mids = [m]
			d = p.distance_to(m) + m.distance_to(e.position)
			if n == bn and d >= bd: continue
		best = {"e": e, "mids": mids}
		bn = n
		bd = d
	if best.is_empty() and not fresh and Chains._here(cur) and int(had.get(cur, 0)) < most: return {"e": cur, "self": true}
	return best


# ---------- its legs

static func leg(w: Dictionary, a: Vector2, to: Dictionary, i: int, more := {}) -> Dictionary:
	var l := Chains._leg(w, a, to.e, i, more)
	var d: Dictionary = Chains.K(w.el)
	if to.has("self"):
		w.petals = int(w.get("petals", -1)) + 1
		var from: float = more.get("out", w.o.angle_to_point(l.b) + K().out + K().turn * w.petals)
		var R: float = K().far
		l.petal = from
		l.R = 0.0
		for k in 6:
			var g: float = from + k * PI / 3
			var free := minf(R, Novas.lit(l.b, _dir(g), R + 16, w.storey) - 16)
			if free <= l.R + 6: continue
			l.R = free
			l.petal = g
		l.R = maxf(l.R, 24)
	elif not to.get("mids", []).is_empty(): l.mids = to.mids
	else: return l
	if d.has("leg"): l.d = maxf(.02, d.leg * far(l) / ChainData.LEG * (1.4 if l.has("petal") else 1.0) / w.v) if w.el != "lightning" else l.d
	else: l.d = far(l) / d.fast / w.v
	return l


static func bent(l: Dictionary) -> bool: return l.has("petal") or l.has("mids")


## Its way as it is now, evenly spaced: [points, how far along each is].
static func _way(l: Dictionary) -> Array:
	if l.has("_p") and l._a == l.a and l._b == l.b: return l._p
	var pts := PackedVector2Array()
	if l.has("petal"):
		for i in 29:
			var u := i / 28.0
			pts.append(l.b + _dir(l.petal + WIDE * (u - .5)) * l.R * pow(sin(PI * u), .8))
	else:
		var A: Array = [l.a * 2 - l.mids[0], l.a] + l.mids + [l.b, l.b * 2 - l.mids[-1]]
		for j in range(1, A.size() - 2):
			for i in 14: pts.append(Seeker._curve(A[j - 1], A[j], A[j + 1], A[j + 2], i / 14.0))
		pts.append(l.b)
	var L := PackedFloat32Array([0.0])
	for i in range(1, pts.size()): L.append(L[-1] + pts[i - 1].distance_to(pts[i]))
	l._a = l.a
	l._b = l.b
	l._p = [pts, L]
	return l._p


static func far(l: Dictionary) -> float: return _way(l)[1][-1] if bent(l) else l.a.distance_to(l.b)


static func at(l: Dictionary, q: float) -> Vector2:
	var w := _way(l)
	var pts: PackedVector2Array = w[0]
	var L: PackedFloat32Array = w[1]
	var s := clampf(q, 0, 1) * L[-1]
	var i := clampi(L.bsearch(s), 1, L.size() - 1)
	return pts[i - 1].lerp(pts[i], clampf((s - L[i - 1]) / maxf(L[i] - L[i - 1], .001), 0, 1))


## The same, between where its two ends are now.
static func held(l: Dictionary, q: float, from: Vector2, to: Vector2) -> Vector2:
	if not bent(l): return from.lerp(to, q)
	return at(l, q) + (from - l.a) * (1 - q) + (to - l.b) * q


# ---------- touching

## It has got to e: the blow, less each time, and what is known of it (one for each of them, however many times).
static func touch(w: Dictionary, l: Dictionary, dmg: float, opts := {}) -> Dictionary:
	var e: Enemy = l.e
	var had: Dictionary = w.had
	var n: int = had.get(e, 0)
	had[e] = n + 1
	var h := {}
	for o in w.on: if is_same(o.e, e): h = o
	if h.is_empty():
		h = {"e": e, "p": e.position, "t": w.t, "r": e.r, "seed": l.seed, "side": l.side, "i": l.i, "n": 0}
		w.on.append(h)
	h.n += 1
	h.last = w.t
	h.i = l.i
	var by := dmg * share(w, n, l.i)
	if n == 0: Chains._strike(w, e, by, l.i, opts)
	else:
		var o := {"again": true, "no_proc": true}
		o.merge(opts, true)
		Chains._bursting = true      # (steam: its own touch doesn't set it off)
		Chains._hit(w, e, by * (pow(ChainData.OVER, l.i) if Chains.M("Overcharge") else 1.0), o)
		Chains._bursting = false
	return h


## (Chains._land) On to the next; or that was all.
static func go_on(w: Dictionary, l: Dictionary, h) -> void:
	if l.i + 1 < w.n:
		var to := next(w, l.b, l.e, w.had)
		if not to.is_empty():
			if w.el == "dark" and to.has("self") and Chains._here(l.e) and not Umbra.risen(l.e): Umbra._raise(l.e, w.base * ChainData.HIT, w.mods)
			leg(w, l.b, to, l.i + 1, {"t0": w.t + maxf(Chains.K(w.el).gap, K().stops.get(w.el, 0.0)) / w.v})
			return
	Chains._finish(w, l.e)
	Chains._last(w, l, h)


# ---------- water: it goes past him, turns round and strikes him from behind

static func wave(w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var d: Dictionary = Chains.K("water")
	if w.t > K().tires: return Chains._spent(w)
	if s.to != null and not Chains._here(s.to):
		s.to = null
		s.pts = []
		if s.push < 0: s.push = s.go      # (somebody else, or nobody)
	if s.to == null and s.push >= 0 and s.go >= s.push: _turns(w)
	if w.ended >= 0: return
	var way := Vector2.from_angle(s.a)
	var step: float = d.fast * w.v * dt
	if s.to != null:
		if s.pts.is_empty() and not Chains._seen(s.p, s.to):
			var m := via(w, s.p, s.to.position, w.reach)
			if m == Vector2.INF: return Chains._spent(w)
			s.pts = [m]
		var goal: Vector2 = s.pts[0] if not s.pts.is_empty() else s.to.position
		var u: Vector2 = goal - s.p
		s.a = rotate_toward(s.a, u.angle(), dt * w.v * (7 + 300 / maxf(u.length(), 22)))
		way = Vector2.from_angle(s.a)
		if not s.pts.is_empty() and (u.length() < 24 or u.length() < 60 and way.dot(u) < 0): s.pts.pop_front()
	elif s.go > 20 and Run.zone.blocks_magic(s.p + way * 20, 6, w.storey) or s.wall:
		s.face = s.p + way * (Novas.lit(s.p, way, 60, w.storey))
		if not s.wall: MagicMarks.hit(w.el, s.face, way)
		s.wall = true
		if not w.on.is_empty(): Chains._finish(w, w.on[-1].e)
		return Chains._spent(w)
	s.p += way * step
	s.go += step
	s.trail.append([s.p, s.a, w.t])
	while s.trail.size() > 2 and w.t - s.trail[0][2] > .34: s.trail.pop_front()
	if s.to == null:
		if s.left > 0:
			s.left -= step
			if s.left <= 0: Chains._spent(w)
		return
	if not s.pts.is_empty() or s.p.distance_to(s.to.position) > s.to.r + 15: return
	var e: Enemy = s.to
	var i: int = s.n
	s.n += 1
	touch(w, {"e": e, "i": i, "seed": randi() % 1000, "side": false}, d.dmg[0], {"way": way})
	w.met[e] = true
	var to := next(w, e.position, e, w.had) if s.n < w.n else {}
	_takes(w, e, INF)
	s.to = null
	if to.is_empty():
		# the last: whoever is there goes along, and they all come together
		for o in w.had: if not is_same(o, e) and Chains._here(o) and o.position.distance_to(s.p) < 70: _takes(w, o, INF)
		Chains._finish(w, e)
		if w.had.size() > 1 and w.had.keys().filter(func(o): return Chains._here(o) and o.position.distance_to(e.position) < 80).size() > 1:
			for o in w.had: if Chains._here(o) and o.position.distance_to(e.position) < 80: Chains._hit(w, o, d.knock, {"again": true, "no_proc": true, "no_status": true})
			Run.shake = maxf(Run.shake, .12)
			Sound.play("hit_water", e.position, 3, .8)
			s.heap = true
			return Chains._spent(w)
		s.left = d.alone
		if e.has_meta("borne"): Crash.fling(e, Crash.FAIR, w)
	elif to.has("self") or to.e in s.carry: s.push = s.go + K().carry
	else:
		s.to = to.e
		s.pts = to.mids.duplicate()


static func _takes(w: Dictionary, e: Enemy, until: float) -> void:
	if e.tier == "boss" or not Chains._here(e) or e.has_meta("borne"): return
	Novas.cut(e)
	e.set_meta("borne", {"w": w, "chain": true, "until": w.s.go + K().carry * .5 if e.tier == "elite" else until})
	w.s.carry.append(e)


## It leaves them there, goes on past and comes round.
static func _turns(w: Dictionary) -> void:
	var s: Dictionary = w.s
	var way := Vector2.from_angle(s.a)
	s.push = -1.0
	for e in s.carry.duplicate():
		if not is_instance_valid(e) or not e.has_meta("borne"): continue
		Chains._drop(e)
		e.kx = way.x * 60
		e.ky = way.y * 60
	s.carry = []
	var to := next(w, s.p, w.on[-1].e if not w.on.is_empty() else null, w.had) if s.n < w.n else {}
	if to.is_empty(): return Chains._spent(w)
	s.to = to.e
	s.pts = to.get("mids", []).duplicate()
	if int(w.had.get(to.e, 0)) == 0 or s.p.distance_to(to.e.position) > 90: return
	var o := way.orthogonal() * (1 if (w.seed + s.n) % 2 else -1)
	var k := clampf((Novas.lit(s.p, way, 130, w.storey) - 24) / 106, .25, 1)
	s.pts = [Vector2(58, -20), Vector2(94, -14), Vector2(98, 24), Vector2(66, 34)].map(func(v): return s.p + way * v.x * k + o * v.y).filter(func(q): return clear(w, s.p, q))


# ---------- earth: its pieces bounce off the ground and come back, one by each side

static func bounce(w: Dictionary, l: Dictionary, j: int) -> void:
	var e = l.e if Chains._here(l.e) else null
	if e == null:
		var to := next(w, l.b, null, w.had)
		if to.is_empty() or w.s.one:
			w.s.crumbs.append({"p": l.b, "way": _dir(j * 2.4 + w.seed), "t": w.t + Chains.K("earth").crack, "r": 14.0, "seed": l.seed + j})
			return
		leg(w, l.b, to, 1, {"t0": w.t + Chains.K("earth").crack, "home": j})
		return
	leg(w, l.b, {"e": e, "self": true}, 1, {"t0": w.t + Chains.K("earth").crack + .05 * j, "home": j, "out": l.a.angle_to_point(l.b) + [-.8, .95, PI][mini(j, 2)]})


static func home(w: Dictionary, l: Dictionary) -> void:
	if Chains._there(l.e): Chains._hit(w, l.e, K().rock, {"again": true, "no_proc": true})
	var way: Vector2 = w.o.direction_to(l.b)
	if w.s.one and l.home < 2: Chains._halves(w, l.b, l.e.r if is_instance_valid(l.e) else 16.0, way, l.home)
	else: for k in 3: w.s.crumbs.append({"p": l.b, "way": _dir(way.angle() + 2.0 * k + l.home), "t": w.t, "r": 9.0, "seed": l.seed + k})


# ---------- sand: every time it comes by it leaves another you, and each takes one blow

static func ghost(w: Dictionary, e: Enemy, i: int) -> void:
	if not Chains._here(e): return
	var most: int = K().ghosts.get(e.tier, 3)
	var pairs: Array = w.s.get_or_add("pairs", [])
	if pairs.filter(func(q): return is_same(q[0], e)).size() >= most: return
	var d: Dictionary = Chains.K("sand")
	var at := e.position
	var toward := e.position.angle_to_point(Run.P.position)
	for k in 6:
		var a: float = toward + [1.15, -2.0, -.5, 2.6, .4, PI][(i + k) % 6]
		at = e.position + _dir(a) * (d.ghost + e.r)
		if clear(w, e.position, at) and not Run.zone.bad_step(at, 12) and not pairs.any(func(q): return q[1].body != null and is_instance_valid(q[1].body) and q[1].body.position.distance_to(at) < 34): break
	var body := Body.new()
	body.team = "ally"
	body.storey = e.storey
	body.position = at
	var m := {"on": null, "body": body, "from": Run.time, "till": Run.time + d.lasts, "w": w, "p": at}
	pairs.append([e, m])
	if e.has_meta("mirage") and is_same(e.get_meta("mirage").w, w): e.get_meta("mirage").get_or_add("more", []).append(m)
	else:
		if e.has_meta("mirage"): Chains._forget(e)
		e.set_meta("mirage", m)


## (Chains._last) Those it has touched and see another take him for you first, as ever.
static func mirages(w: Dictionary) -> void:
	var on: Array = w.on.filter(func(h): return Chains._here(h.e))
	for i in on.size():
		var e: Enemy = on[i].e
		var to = on[(i + 1) % on.size()].e if on.size() > 1 and e.tier != "boss" else null
		if to != null and not Chains._seen(e.position, to): to = null
		var mine: Array = w.s.get_or_add("pairs", []).filter(func(q): return is_same(q[0], e))
		if to == null:
			if mine.is_empty(): ghost(w, e, i)
			continue
		var m := {"on": to, "body": null, "from": Run.time, "till": Run.time + Chains.K("sand").lasts, "w": w, "p": e.position, "more": mine.map(func(q): return q[1])}
		if e.has_meta("mirage") and not is_same(e.get_meta("mirage").w, w): Chains._forget(e)
		e.set_meta("mirage", m)
		w.s.pairs.append([e, m])
	if not w.s.has("pairs"): w.s.pairs = []
	for q in w.s.pairs: q[1].till = maxf(q[1].till, Run.time + Chains.K("sand").lasts)
	if w.s.pairs.is_empty(): Chains._over(w)


# ---------- light: with nobody else to make the figure, it nails its own points to the ground

static func _node(n: Dictionary) -> Vector2: return n.h.p if n.has("h") else n.p


static func _to_spot(w: Dictionary, a: Vector2, p: Vector2, i: int, more: Dictionary) -> void:
	var l := Chains._leg(w, a, null, i, {"spot": p, "t0": w.t + Chains.K("light").gap / w.v, "bend": 0.0})
	l.b = p
	l.d = maxf(.05, Chains.K("light").leg * clampf(a.distance_to(p) / ChainData.LEG, .35, 2.2) / w.v)
	l.merge(more, true)


static func star(w: Dictionary, l: Dictionary) -> void:
	if l.has("closes"): return Chains._shuts(w)
	var nodes: Array = w.s.nodes
	if l.has("spot"):
		nodes.append({"p": l.b, "t": w.t})
		if l.has("then"):
			if Chains._here(l.then): Chains._leg(w, l.b, l.then, l.i, {"t0": w.t + .03})
			else: _figure(w)
		elif not l.rest.is_empty(): _to_spot(w, l.b, l.rest[0], l.i, {"rest": l.rest.slice(1)})
		else: _shut(w)
		return
	if Chains._there(l.e): nodes.append({"h": touch(w, l, Chains.K("light").dmg[0]), "t": w.t})
	var to := next(w, l.b, l.e, w.had, true) if l.i + 1 < w.n else {}
	if to.is_empty(): return _figure(w)
	if to.mids.is_empty(): Chains._leg(w, l.b, to.e, l.i + 1, {"t0": w.t + Chains.K("light").gap / w.v})
	else: _to_spot(w, l.b, to.mids[0], l.i + 1, {"then": to.e})


static func _figure(w: Dictionary) -> void:
	Chains._finish(w, null if w.on.is_empty() else w.on[-1].e)
	w.s.since = w.t
	var nodes: Array = w.s.nodes
	if nodes.is_empty(): return
	var a := _node(nodes[-1])
	var b := _node(nodes[0])
	var most: float = Chains.K("light").shuts * (1 + w.mods.range) * 1.6
	if nodes.size() == 1:
		var from: float = w.o.angle_to_point(a)
		var R: float = K().nail
		for k in 6:
			var two := [-.55, .55].map(func(x): return a + _dir(from + k * PI / 3 + x) * R)
			if two.all(func(p): return clear(w, a, p) and not Run.zone.blocks_magic(p, 8, w.storey)) and clear(w, two[0], two[1]):
				return _to_spot(w, a, two[0], 1, {"rest": [two[1]]})
		return
	if nodes.size() > 2 and not _flat(w) and clear(w, a, b) and a.distance_to(b) < most: return _shut(w)
	var m := via(w, a, b, most, 84.0)
	if m != Vector2.INF: _to_spot(w, a, m, w.n, {"rest": []})


static func _flat(w: Dictionary) -> bool:
	var a := _node(w.s.nodes[-1])
	var o := a.direction_to(_node(w.s.nodes[0])).orthogonal()
	return not w.s.nodes.any(func(n): return absf((_node(n) - a).dot(o)) > Chains.K("light").flat)


static func _shut(w: Dictionary) -> void:
	if _flat(w): return
	_to_spot(w, _node(w.s.nodes[-1]), _node(w.s.nodes[0]), w.n, {"closes": true})


# ---------- darkness: each time the cord comes back, his own shadow claws him

static func claw(w: Dictionary, l: Dictionary) -> void:
	var e: Enemy = l.e
	var up := Umbra.risen(e)
	var late := .1 if up else .3
	var n: int = w.had.get(e, 0)
	w.marks.append({"k": "claw", "e": e, "p": e.position, "r": e.r, "t": Run.time, "life": late + .4, "late": late, "up": up, "pic": Umbra.shape(e), "face": e.rotation_face, "side": 1 if n % 2 else -1})
	if up: Run.after(late - .05, func(): for s in Run.SHADES: if is_same(s.of, e): s.claws = Run.time)
	w.had[e] = n + 1
	for h in w.on: if is_same(h.e, e):
		h.n += 1
		h.last = w.t
	var by: float = Chains.K("dark").dmg[0] * share(w, n, l.i) * (pow(ChainData.OVER, l.i) if Chains.M("Overcharge") else 1.0)
	Run.after(late, func():
		if not Chains._there(e): return
		Chains._hit(w, e, by, {"again": true, "no_proc": true})
		Sound.play("hit_dark", e.position, 0, 1.1))

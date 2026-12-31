class_name ChannelSeeker
## A channel with the Seeking rune (v0.194, docs/canalizaciones.md): what you hold hooks onto whoever is near your aim, bends to follow them though you both move, and goes
## round corners; each element does it in its own way (numbers in ChannelData.SEEK, seen by ChannelSeekFX). With nobody near your aim it is a plain channel.
## w.arms holds its ways, the main one first: {e, pts (NP points, evenly spaced), L (how far along each is), len, r (how far it has got), mids, ...}. The rest of Channels
## asks here only when the rune is on.

const NP := 29

static func K() -> Dictionary: return ChannelData.SEEK
static func on(w: Dictionary) -> bool: return HeldRunes.has(w, "seeking") and w.el != "sand"
static func _here(e) -> bool: return Channels._here(e)
static func reach(w: Dictionary) -> float: return maxf(w.full, K().reach * (1 + w.mods.range))
static func most(w: Dictionary) -> int: return K().many.get(w.el, K().most)
static func off(w: Dictionary, e) -> float: return absf(angle_difference(w.a, (e.position - w.o).angle()))
static func big(e: Enemy) -> bool: return e.tier == "boss" or e.r >= ChannelData.KINDS.wind.huge


# ---------- which way

## The points it goes by to get there and how long that is, no more than `far` and two corners; empty if there is no way.
static func route(w: Dictionary, p: Vector2, q: Vector2, far: float) -> Dictionary:
	var d := p.distance_to(q)
	if d > far: return {}
	if w.el == "earth" or ChainSeeker.clear(w, p, q): return {"mids": [], "len": d}
	var m := ChainSeeker.via(w, p, q, far)
	if m != Vector2.INF: return {"mids": [m], "len": p.distance_to(m) + m.distance_to(q)}
	var a := (q - p).angle()
	for L: float in [70.0, 125.0]:
		for t: float in [1.2, -1.2, .6, -.6]:
			var n := p + Vector2.from_angle(a + t) * L
			if L + n.distance_to(q) > far or Run.zone.blocks_magic(n, 16, w.storey) or not ChainSeeker.clear(w, p, n): continue
			m = ChainSeeker.via(w, n, q, far - L)
			if m != Vector2.INF: return {"mids": [n, m], "len": L + n.distance_to(m) + m.distance_to(q)}
	return {}


## A smooth line through all of them that leaves along `out` and comes in along `inn` (`k`, `k2`: how much each pulls it aside), as NP points evenly spaced.
static func line(A: Array, out: Vector2, inn := Vector2.ZERO, k := 1.0, k2 := .8) -> PackedVector2Array:
	var n := A.size()
	var first: Vector2 = A[1] - out * 2 * k * A[0].distance_to(A[1])
	if inn == Vector2.ZERO: inn = A[n - 2].direction_to(A[n - 1])
	var last: Vector2 = A[n - 2] + inn * 2 * k2 * A[n - 2].distance_to(A[n - 1])
	var P: Array = [first] + A + [last]
	var raw := PackedVector2Array()
	for j in range(1, n):
		for i in 12: raw.append(Seeker._curve(P[j - 1], P[j], P[j + 1], P[j + 2], i / 12.0))
	raw.append(A[n - 1])
	return even(raw)


static func even(raw: PackedVector2Array) -> PackedVector2Array:
	var L := _long(raw)
	var out := PackedVector2Array()
	var j := 1
	for i in NP:
		var s: float = L[-1] * i / (NP - 1.0)
		while j < L.size() - 1 and L[j] < s: j += 1
		out.append(raw[j - 1].lerp(raw[j], clampf((s - L[j - 1]) / maxf(L[j] - L[j - 1], .001), 0, 1)))
	return out


static func _long(pts: PackedVector2Array) -> PackedFloat32Array:
	var L := PackedFloat32Array([0.0])
	for i in range(1, pts.size()): L.append(L[-1] + pts[i - 1].distance_to(pts[i]))
	return L


static func passes(w: Dictionary, pts: PackedVector2Array) -> bool:
	if w.el == "earth": return true
	for i in range(2, NP - 2, 2): if Run.zone.blocks_magic(pts[i], 5, w.storey): return false
	return true


static func at(a: Dictionary, s: float) -> Vector2:
	var L: PackedFloat32Array = a.L
	var i := clampi(L.bsearch(clampf(s, 0, L[-1])), 1, L.size() - 1)
	return a.pts[i - 1].lerp(a.pts[i], clampf((s - L[i - 1]) / maxf(L[i] - L[i - 1], .001), 0, 1))


static func dir(a: Dictionary, s: float) -> Vector2: return at(a, maxf(0, minf(s, a.len) - 6)).direction_to(at(a, minf(a.len, maxf(s, 0) + 6)))
static func seen(a: Dictionary) -> float: return clampf(minf(a.r, a.len - a.get("short", 0.0)), 0, a.len)


static func fresh(e, o: Vector2, way: Vector2) -> Dictionary:
	var pts := PackedVector2Array()
	var far: float = minf(o.distance_to(e.position), 90) if e != null else 60.0
	for i in NP: pts.append(o + way * far * i / (NP - 1.0))
	var L := _long(pts)
	return {"e": e, "o": o, "q": pts[-1], "pts": pts, "L": L, "len": L[-1], "r": 0.0, "mids": [], "gap": 0.0, "bow": 1.0, "seed": randi() % 1000, "at": Run.time}


## It bends toward `goal`, all of it going along with you at one end and with him at the other.
static func bend(w: Dictionary, a: Dictionary, goal: PackedVector2Array, q: Vector2, dt: float, quick := 13.0) -> void:
	var u0: Vector2 = goal[0] - a.o
	var u1: Vector2 = q - a.q if a.has("was") and is_same(a.was, a.e) else Vector2.ZERO
	var k := minf(1, dt * quick)
	for i in NP:
		var u := i / (NP - 1.0)
		a.pts[i] = (a.pts[i] + u0 * (1 - u) + u1 * u).lerp(goal[i], k)
	a.pts[0] = goal[0]
	a.o = goal[0]
	a.q = q
	a.was = a.e
	a.L = _long(a.pts)
	a.len = a.L[-1]
	a.r = minf(a.len, a.r + MagicData.TRAVEL.channel * (1 + w.mods.speed) * dt)


## To whoever it has. `side`: how far aside of him it leaves (radians), for the ones that come in from a side.
static func follow(w: Dictionary, a: Dictionary, dt: float, side := 0.0) -> void:
	var p: Vector2 = a.e.position
	var out: Vector2 = w.way
	if side != 0: out = Vector2.from_angle((p - w.o).angle() + side)
	var A: Array = [w.o] + a.mids + [p]
	if Run.time >= a.get("look", 0.0):
		a.look = Run.time + .09
		a.bow = 0.0
		for k: float in [1.0, .45]:
			if passes(w, line(A, out, Vector2.ZERO, k)):
				a.bow = k
				break
	var goal := line(A, out, Vector2.ZERO, a.bow) if a.bow > 0 else line(A, w.o.direction_to(A[1]), Vector2.ZERO, .5)
	a.short = a.e.r * .7
	bend(w, a, goal, p, dt)


static func there(a: Dictionary) -> bool: return a.r >= a.len - a.e.r - 6 and a.pts[NP - 1].distance_to(a.e.position) < a.e.r + 16


# ---------- whom

## Those it is hooked to, `n` at most: the first within a hand of your aim, and the others a little further aside. It lets go of whoever is too far aside or away,
## or can't be got to for a moment. `any`: however far aside (steam, which you steer by aiming).
static func hooks(w: Dictionary, dt: float, n: int, any := false) -> Array:
	var k := K()
	var A: Array = w.get_or_add("arms", [])
	var out: Array = A.filter(func(a): return not _here(a.e) or not Channels._reach(a.e))
	if Run.time >= w.get("scan", 0.0):
		w.scan = Run.time + .1
		for a in A:
			if a in out: continue
			var way := {} if not any and off(w, a.e) > k.keep else route(w, w.o, a.e.position, k.loose / k.reach * reach(w))
			if way.is_empty():
				a.gap += .1
				if not any and off(w, a.e) > k.keep or w.o.distance_to(a.e.position) > k.loose / k.reach * reach(w) or a.gap >= k.lost: out.append(a)
				continue
			a.gap = 0.0
			a.mids = way.mids
		A = A.filter(func(a): return not a in out)
		# pointing right at somebody else is choosing him
		if not A.is_empty() and n == 1 and off(w, A[0].e) > k.cone:
			var o = pick(w, [A[0].e], .14)
			if o != null: turn(w, A[0], o)
		while A.size() < n:
			var o = pick(w, A.map(func(a): return a.e), (k.keep if any else k.cone) if A.is_empty() else k.beside)
			if o == null: break
			var a := fresh(o.e, w.o, w.way)
			a.mids = o.mids
			A.append(a)
	else: A = A.filter(func(a): return not a in out)
	w.arms = A
	return A


## Whoever is nearest your aim, within `cone` of it, that it can get to: {e, mids}, or null. `least`: how many times it has had each; the fewest first.
static func pick(w: Dictionary, but: Array, cone: float, least := {}):
	var L := []
	for e: Enemy in Run.E:
		if not _here(e) or e in but or not Channels._reach(e) or e.position.distance_to(w.o) > reach(w) + e.r: continue
		var o := off(w, e)
		if o <= cone: L.append([o + .16 * e.position.distance_to(w.o) / reach(w) + 10 * int(least.get(e, 0)), e])      # (of two in a line, the one before)
	L.sort_custom(func(p, q): return p[0] < q[0])
	# (whoever it found no way to isn't looked for again until a moment later)
	var none: Dictionary = w.get_or_add("none", {})
	L = L.filter(func(q): return Run.time >= none.get(q[1], 0.0))
	for q in L.slice(0, 4):
		var way := route(w, w.o, q[1].position, reach(w) + q[1].r)
		if not way.is_empty(): return {"e": q[1], "mids": way.mids}
		none[q[1]] = Run.time + .3
	return null


static func turn(_w: Dictionary, a: Dictionary, to: Dictionary) -> void:
	a.e = to.e
	a.mids = to.mids
	a.gap = 0.0


## Whoever else one of its ways goes over.
static func along(a: Dictionary, thick: float, but: Array) -> Array:
	var out := []
	var far := seen(a)
	for e: Enemy in Run.E:
		if e in but or not _here(e) or not Channels._reach(e) or e.position.distance_to(a.o) > a.len + e.r + 20: continue
		for i in range(0, NP - 2, 2):
			if a.L[i] > far: break
			if Hits.along(e, a.pts[i].x, a.pts[i].y, a.pts[i + 2].x, a.pts[i + 2].y, thick) >= 0:
				out.append(e)
				break
	return out


# ---------- a frame of it

## True if it has hooked somebody: whom it hurts and where it ends are said here, and not by the plain one.
static func go(w: Dictionary, d: Dictionary, dt: float) -> bool:
	match w.el:
		"fire": _fire(w, d, dt)
		"water": _water(w, d, dt)
		"earth": return _earth(w, d, dt)
		"wind": return _wind(w, d, dt)
		"lightning": _lightning(w, d, dt)
		"steel": return _steel(w, d, dt)
		"plant": return false
		"frost": _frost(w, d, dt)
		"steam": return _steam(w, d, dt)
		"light": _light(w, d, dt)
		"dark": _dark(w, d, dt)
	if w.arms.is_empty(): return false
	var a: Dictionary = w.arms[0]
	w.end = seen(a)
	w.tip = at(a, w.end)
	w.into = dir(a, a.len)
	return true


static func drop(w: Dictionary) -> void:
	w.arms = []
	for k in ["tip", "into"]: w.erase(k)


# ---- fire: a tongue to each, which join into one as it closes; round the only one there is

static func _fire(w: Dictionary, d: Dictionary, dt: float) -> void:
	var p := Channels.shut(w)
	var A := hooks(w, dt, most(w) if p < .6 else 1)
	if A.is_empty(): return
	if A.size() > 1: w.s.many = w.t
	var alone: bool = w.t - w.s.get("many", -9.0) > .5
	for i in A.size():
		var a: Dictionary = A[i]
		if i == 0 and alone: _coil(w, a, dt)
		else: follow(w, a, dt)
	var share: float = lerpf(d.dmg[0], d.dmg[1], p)
	for a in A: if there(a): w.rows.append([a.e, share])
	if p <= d.closed:
		for a in A:
			for e in along(a, 9, w.rows.map(func(q): return q[0]) + A.map(func(q): return q.e)): w.rows.append([e, share])
	w.glow = lerpf(.35, 1.1, p)


## It gets to his side and goes on round him, further and further.
static func _coil(w: Dictionary, a: Dictionary, dt: float) -> void:
	var e: Enemy = a.e
	var from: Vector2 = a.mids[-1] if not a.mids.is_empty() else w.o
	var b := (from - e.position).angle()
	var sd := 1.0 if a.seed % 2 else -1.0
	var r: float = e.r + 15
	var round_ := 3.5 * smoothstep(.35, 1.9, w.t)
	if round_ < .1 or from.distance_to(e.position) < r + 30:
		follow(w, a, dt)
		a.short = e.r * .7
		return
	var b0 := b + sd * 1.05
	var A: Array = [w.o] + a.mids + [e.position + Vector2.from_angle(b0) * r]
	var goal := line(A, w.way, Vector2.from_angle(b0 + sd * PI / 2), .6, .7)
	for i in range(1, 13): goal.append(e.position + Vector2.from_angle(b0 + sd * round_ * i / 12) * r)
	goal = even(goal)
	if not passes(w, goal):
		follow(w, a, dt)
		return
	bend(w, a, goal, e.position, dt)
	a.short = 0.0
	a.r = maxf(a.r, a.len * .75)


# ---- water: a thin jet to one; as it opens, an arm that pushes each. The only one there is, it takes from a side

static func _water(w: Dictionary, d: Dictionary, dt: float) -> void:
	var p := Channels.open(w)
	w.glow = lerpf(1.0, .5, p)
	var A := hooks(w, dt, 1 if p < .06 else most(w))
	if A.is_empty(): return
	if A.size() > 1: w.s.many = w.t
	for i in A.size(): follow(w, A[i], dt, (1.1 if w.seed % 2 else -1.1) if A.size() == 1 and not w.s.has("many") else 0.0)
	for i in A.size():
		var a: Dictionary = A[i]
		if not there(a): continue
		w.rows.append([a.e, lerpf(d.dmg[0], d.dmg[1], p)])
		var u: Vector2 = w.o.direction_to(a.e.position) * lerpf(d.push[0], d.push[1], minf(1, p / .3)) * dt
		Combat.shove(a.e, u.x, u.y, dt)
		if p < .3 and a.e.tier != "boss": Crash.fling(a.e, Crash.FAIR, w)
	if p < .3: return
	for a in A:
		for e in along(a, 10, w.rows.map(func(q): return q[0])):
			w.rows.append([e, lerpf(d.dmg[0], d.dmg[1], p)])
			var u: Vector2 = w.o.direction_to(e.position) * d.push[1] * dt
			Combat.shove(e, u.x, u.y, dt)


# ---- earth: the furrow splits, one to each; round the only one there is, a broken one that trips whoever comes near

static func _earth(w: Dictionary, d: Dictionary, dt: float) -> bool:
	var s: Dictionary = w.s
	var A := hooks(w, dt, most(w))
	if A.is_empty():
		s.heads = []
		s.erase("ring")
		return false
	for a in A:
		if a.has("path"): continue
		a.merge({"head": w.o, "path": [], "there": false, "for": a.e}, true)
	for i in A.size():
		var a: Dictionary = A[i]
		if not is_same(a.for, a.e): a.merge({"for": a.e, "there": false}, true)
		a.head = (a.head as Vector2).move_toward(a.e.position, d.runs * (1 + w.mods.speed) * dt)
		if a.head.distance_to(a.e.position) < 12: a.there = true
		_furrow(w, a, dt)
		if a.there: w.rows.append([a.e, d.dmg[0]])
	s.heads = A
	s.on = A[0].e
	s.there = A[0].there
	s.path = A[0].path
	s.head = A[0].head
	if A.size() > 1 or not A[0].there: s.erase("ring")
	else:
		if not s.has("ring"): s.ring = {"t": w.t, "a": (w.o - A[0].e.position).angle(), "p": A[0].e.position}
		s.ring.p = (s.ring.p as Vector2).lerp(A[0].e.position, minf(1, dt * 6))
		s.ring.k = clampf((w.t - s.ring.t - .3) / 1.0, 0, 1)
	w.glow = .5 + (.45 * pow(absf(sin(w.t * 6 * PI)), 6) if s.there else .1)
	var ways: Array = A.map(func(a): return a.path)
	if s.has("ring"): ways.append_array(rings(w))
	Channels._trips(w, d, ways, A.map(func(a): return a.e))
	w.end = w.o.distance_to(s.head)
	w.into = w.o.direction_to(s.head)
	w.tip = s.head
	return true


## They all leave your feet as one, and part on the way.
static func _furrow(w: Dictionary, a: Dictionary, dt: float) -> void:
	var n := 25
	var to: Vector2 = a.head
	var L: float = w.o.distance_to(to)
	var side: Vector2 = w.o.direction_to(to).orthogonal()
	var C: Vector2 = w.o + w.way * L * .5
	for i in n:
		var u := i / float(n - 1)
		var q: Vector2 = w.o.lerp(C, u).lerp(C.lerp(to, u), u) + side * sin(u * PI) * sin(u * 5 + a.seed) * 8 * minf(1, L / 120)
		if a.path.size() < n: a.path.append(q)
		else: a.path[i] = a.path[i].lerp(q, minf(1, dt * (18 if i > 20 or i < 3 else 9)))


## The three pieces of the furrow round the only one there is, as far as they have got.
static func rings(w: Dictionary) -> Array:
	var h: Dictionary = w.s.ring
	var out := []
	for q in [[.35, 1.95], [2.15, 3.75], [3.95, 5.5]]:
		var end: float = minf(q[1], h.k * 5.5)
		if end - q[0] < .25: continue
		var n := maxi(5, int((end - q[0]) * 9))
		out.append(range(n).map(func(i):
			var x: float = lerpf(q[0], end, i / (n - 1.0))
			return h.p + Vector2.from_angle(h.a + x) * (K().ring + 3 * sin(x * 7 + w.seed))))
	return out


# ---- wind: its mouth goes by itself from one to the next, and round corners; let go, and they are all thrown where you aim

static func _wind(w: Dictionary, d: Dictionary, dt: float) -> bool:
	var s: Dictionary = w.s
	var k := K()
	s.on = s.on.filter(func(h): return _here(h.e) and h.e.has_meta("hooked"))
	var n: int = s.on.size()
	if Run.time >= w.get("scan", 0.0):
		w.scan = Run.time + .1
		var to = s.get("to")
		if to != null and (not _here(to) or to.has_meta("hooked") or off(w, to) > k.keep or w.o.distance_to(to.position) > k.loose or Run.time < float(to.get_meta("slipped", -9.0))): to = null
		if to == null and n < most(w):
			var but: Array = Run.E.filter(func(e): return e.has_meta("hooked") or e.has_meta("borne") or Run.time < float(e.get_meta("slipped", -9.0)) or big(e))
			var o = pick(w, but, k.cone if n == 0 else k.beside)
			# (the huge can't be carried: it only stays on them if there is nobody else)
			if o == null and n == 0: o = pick(w, [], k.cone)
			if o != null: to = o.e
		s.to = to
		s.via = null
		var goal: Vector2 = to.position if to != null else _aimed(w, d)
		if not ChainSeeker.clear(w, s.tip, goal):
			var way := route(w, s.tip, goal, k.loose * 1.5)
			if not way.is_empty() and not way.mids.is_empty(): s.via = way.mids[0]
		var back := route(w, w.o, s.tip, k.loose * 1.3)
		s.gap = 0.0 if not back.is_empty() else s.get("gap", 0.0) + .1
		if not back.is_empty(): s.mids = back.mids
	if s.get("to") == null and n == 0 and s.get("mids", []).is_empty():
		drop(w)
		return false
	var to: Vector2 = s.via if s.get("via") != null and s.tip.distance_to(s.via) > 14 else s.to.position if s.to != null and is_instance_valid(s.to) else _aimed(w, d)
	var step: Vector2 = s.tip.move_toward(to, d.fast * K().hunts * Channels.flip(w) * (1 + w.mods.speed * .5) / (1 + d.heavy * maxi(0, n - 1)) * dt)
	# (it slides along a wall)
	for p: Vector2 in [step, Vector2(step.x, s.tip.y), Vector2(s.tip.x, step.y)]:
		if Run.zone.blocks_magic(p, 4, w.storey): continue
		s.tip = p
		break
	if s.get("gap", 0.0) >= k.lost:
		s.tip = s.tip.move_toward(w.o, 900 * dt)
		s.mids = []
	if w.get("arms", []).is_empty(): w.arms = [fresh(null, w.o, w.way)]
	var a: Dictionary = w.arms[0]
	if s.tip.distance_to(w.o) > 12: bend(w, a, line([w.o] + s.get("mids", []) + [s.tip], w.way, Vector2.ZERO, .8), s.tip, dt, 20)
	a.r = a.len
	w.end = w.o.distance_to(s.tip)
	w.tip = s.tip
	w.into = dir(a, a.len)
	Channels._hooks(w, d)
	return true


static func _aimed(w: Dictionary, d: Dictionary) -> Vector2:
	var far: float = clampf(minf(w.aim.distance_to(w.o), w.full), d.near, maxf(d.near, w.full))
	return w.o + w.way * maxf(20, minf(far, w.free - 14))


# ---- lightning: a circuit, through all of them and back to you

static func _lightning(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var was: Array = s.on
	var A := hooks(w, dt, most(w))
	if A.is_empty():
		s.on = []
		s.from = []
		s.legs = []
		return
	# (slow lightning takes its time from one to the next)
	if Channels.flip(w) < 1 and A.size() > 1 and A.size() > was.size() and w.t - s.get("joined", 0.0) < .2 / Channels.flip(w):
		A = A.slice(0, maxi(1, was.size()))
		w.arms = A
	elif A.size() > was.size(): s.joined = w.t
	s.on = A.map(func(a): return a.e)
	var n := A.size() - 1
	for i in A.size():
		var e: Enemy = A[i].e
		if not e in was and i > 0:
			e.set_meta("jolted", Run.time)
			Sound.play("hit_lightning", e.position)
	# round they go, one after another as they lie about you
	var ring: Array = s.on.duplicate()
	ring.sort_custom(func(p, q): return angle_difference(w.a, (p.position - w.o).angle()) < angle_difference(w.a, (q.position - w.o).angle()))
	if w.seed % 2: ring.reverse()
	var L: Array = s.get_or_add("legs", [])
	while L.size() > ring.size() + 1: L.pop_back()
	while L.size() < ring.size() + 1:
		var o: Vector2 = w.o if L.is_empty() else ring[mini(L.size() - 1, ring.size() - 1)].position
		L.append(fresh(ring[mini(L.size(), ring.size() - 1)], o, w.way))
	var got := true
	for i in L.size():
		var l: Dictionary = L[i]
		var p: Vector2 = w.o if i == 0 else ring[i - 1].position
		var last := i == ring.size()
		var q: Vector2 = w.o if last else ring[i].position
		l.e = null if last else ring[i]
		if Run.time >= l.get("look", 0.0):
			l.look = Run.time + .1
			var way := route(w, p, q, K().loose * 1.3)
			l.none = way.is_empty()
			l.mids = way.get("mids", [])
		var u := p.direction_to(q)
		var bow := (.34 if ring.size() > 1 else .62) * (1 if w.seed % 2 else -1)
		var goal := line([p] + l.mids + [q], u.rotated(bow), u.rotated(-bow) if l.mids.is_empty() else Vector2.ZERO, .9, .9)
		if not l.mids.is_empty() or not passes(w, goal): goal = line([p] + l.mids + [q], u if l.mids.is_empty() else p.direction_to(l.mids[0]), Vector2.ZERO, .5)
		if not got: l.r = 0.0
		var r: float = l.r
		bend(w, l, goal, q, dt, 18)
		l.r = minf(l.len, r + K().bolt * Channels.flip(w) * dt) if got else 0.0
		got = got and l.r >= l.len - 1 and not l.none
	for i in s.on.size():
		var e: Enemy = s.on[i]
		var l: Dictionary = L[ring.find(e)]
		if l.r < l.len - e.r: continue
		w.rows.append([e, d.main[n] if i == 0 else d.rest[n]])
		if i == 0:
			Channels._slow(e, "current", d.boss if e.tier == "boss" else maxf(d.elite, d.pace[n]) if e.tier == "elite" else d.pace[n])
			e.clutched = maxf(e.clutched, Run.time + .1)
		elif Run.time - float(e.get_meta("jolted", -9.0)) > d.every[n]:
			e.set_meta("jolted", Run.time)
			Combat.stun_e(e, d.jolt)
	# whoever crosses its way back
	if got:
		for e in along(L[-1], 8, s.on):
			if Run.time - float(e.get_meta("arced", -9.0)) < K().arc_each: continue
			e.set_meta("arced", Run.time)
			Channels._blow(w, e, K().arc)
			w.marks.append({"k": "arc", "p": e.position, "t": Run.time, "life": .25, "r": e.r})
	var a: Dictionary = A[0]
	a.merge({"pts": L[0].pts, "L": L[0].L, "len": L[0].len, "r": L[0].r, "o": w.o}, true)
	w.glow = [1.1, .85, .72, .6][n] + (.12 * sin(w.t * 9) if n else 0.0)


# ---- steel: through one, and on to the next without shrinking; or round the only one there is, and through him from behind

static func _steel(w: Dictionary, d: Dictionary, dt: float) -> bool:
	var s: Dictionary = w.s
	s.merge({"n": 0, "last": -9.0, "idle": 9.0, "bits": {}, "had": {}, "behind": false})
	var A := hooks(w, dt, 1)
	w.glow = lerpf(.35, 1.0, Channels.grown(w))
	var a: Dictionary = {} if A.is_empty() else A[0]
	if not a.is_empty():
		if not is_same(a.e, s.on):
			s.on = a.e
			s.through = -1.0
			s.behind = false
		if s.behind: _behind(w, a, dt)
		else: follow(w, a, dt)
	if a.is_empty() or not there(a):
		s.idle += dt
		if s.idle > K().wait: s.g = maxf(0, s.g - dt * 2.5)
		s.out = move_toward(s.out, 0, dt * 6)
		if a.is_empty():
			s.on = null
			s.through = -1.0
			drop(w)
			return true      # (straight, where you aim)
		w.end = seen(a)
		w.tip = at(a, w.end)
		w.into = dir(a, a.len)
		return true
	var e: Enemy = a.e
	s.idle = 0.0
	s.g += dt * Channels.flip(w)
	s.bits[e] = s.bits.get(e, 0.0) + dt * Channels.flip(w)
	w.into = dir(a, a.len)
	w.end = a.len - e.r * .7
	w.rows = [[e, lerpf(d.dmg[0], d.dmg[1], Channels.grown(w))]]
	e.set_meta("cracked", [maxf(Channels.cracked(e) if e.has_meta("cracked") else 0.0, minf(d.most, d.crack * s.bits[e])), Run.time + d.lasts])
	if s.g >= d.grows and s.through < 0 and w.t >= s.last + K().pierce / Channels.flip(w):
		s.through = Run.time
		w.marks.append({"k": "pierce", "p": e.position, "t": Run.time, "life": .55, "a": w.into.angle(), "r": e.r})
		Sound.play("overcrit", e.position)
		Sound.play("hit_steel", e.position, 4, .8)
		Run.shake = maxf(Run.shake, .3)
		Channels._blow(w, e, d.blow * (1.0 if s.n == 0 else K().again))
		s.n += 1
		s.last = w.t
		s.had[e] = s.had.get(e, 0) + 1
	if s.through >= 0:
		s.out = move_toward(s.out, 1, dt * 9)
		w.glow = 1.0 + .35 * maxf(0, 1 - (Run.time - s.through) / .4)
		w.end = a.len + (e.r + d.out) * s.out
		var beyond: Vector2 = e.position + w.into * (e.r + d.near)
		for o: Enemy in Run.E:
			if is_same(o, e) or not _here(o) or not Channels._reach(o) or Hits.along(o, e.x, e.y, beyond.x, beyond.y, 14) < 0: continue
			w.rows.append([o, d.dmg[1] * d.behind])
			break
		if Run.time - s.through >= K().inside:
			# (he is left aside, and it goes on)
			s.through = -1.0
			var o = pick(w, [e], K().beside, s.had)
			if o != null:
				if _here(e) and not big(e):
					var u: Vector2 = w.into.orthogonal() * (-1 if w.into.orthogonal().dot(o.e.position - e.position) > 0 else 1) * K().aside
					Combat.shove(e, u.x, u.y)
				turn(w, a, o)
			else: s.behind = not s.behind
	w.tip = at(a, minf(w.end, a.len)) + w.into * maxf(0, w.end - a.len)
	return true


## Out beyond him and back in from the other side.
static func _behind(w: Dictionary, a: Dictionary, dt: float) -> void:
	var e: Enemy = a.e
	var u := w.o.direction_to(e.position) as Vector2
	for sd: float in ([1.0, -1.0] if w.seed % 2 else [-1.0, 1.0]):
		var o := u.orthogonal() * sd
		var g := line([w.o] + a.mids + [e.position + o * (e.r + 48) + u * 4, e.position + u * (e.r + 44) + o * 22, e.position], w.way, -u.rotated(.25 * sd), .7, .6)
		if not passes(w, g): continue
		a.short = e.r * .7
		bend(w, a, g, e.position, dt, 9)
		return
	follow(w, a, dt)


# ---- plant: a root to each at once; all of them round the only one there is

## In place of the legs that run out from your feet. True while there is somebody for them.
static func roots(w: Dictionary, d: Dictionary, dt: float, held: Array, tried: Array) -> bool:
	var s: Dictionary = w.s
	var L: Array = s.get_or_add("runs", [])
	L = L.filter(func(a): return _here(a.e) and not a.e in held and off(w, a.e) <= K().keep)
	if Run.time >= w.get("scan", 0.0):
		w.scan = Run.time + .1
		for a in L:
			var way := route(w, w.o, a.e.position, K().loose)
			a.gap = 0.0 if not way.is_empty() else a.gap + .1
			if not way.is_empty(): a.mids = way.mids
		L = L.filter(func(a): return a.gap < K().lost)
		while L.size() + held.size() < d.most:
			var but: Array = held + L.map(func(a): return a.e) + Run.E.filter(func(e): return Spire.flyer(e))
			var o = pick(w, but, K().cone if L.is_empty() and held.is_empty() else K().beside)
			if o == null: break
			var a := fresh(o.e, w.o, w.way)
			a.mids = o.mids
			L.append(a)
	for a in L.duplicate():
		var r: float = a.r
		follow(w, a, dt)
		a.r = minf(a.len, r + d.runs * (1 + w.mods.speed) * Channels.flip(w) * dt)
		if a.r < a.len - a.e.r or held.size() >= d.most: continue
		held.append(a.e)
		L.erase(a)
		Channels._catch(w, a.e, null)
		w.s.net[-1].arm = a
	for h in tried:
		if not h.has("arm") or not is_same(h.arm.e, h.e): continue
		if Run.time >= h.arm.get("way_t", 0.0):
			h.arm.way_t = Run.time + .12
			var way := route(w, w.o, h.p, K().loose * 1.2)
			if not way.is_empty(): h.arm.mids = way.mids
		follow(w, h.arm, dt)
		h.arm.r = h.arm.len
	s.runs = L
	return not L.is_empty() or tried.any(func(h): return h.has("arm"))


# ---- frost: what comes off the frozen one looks for the rest; or turns round and strikes him from behind

static func _frost(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var A := hooks(w, dt, 1)
	s.jets = []
	if A.is_empty(): return
	var a: Dictionary = A[0]
	follow(w, a, dt)
	w.end = seen(a)
	w.tip = at(a, w.end)
	var e: Enemy = a.e
	var chilled := {}
	if there(a):
		w.rows = [[e, d.dmg[0]]]
		chilled[e] = 1.0
	var block = Channels._ice_of(w, e)
	if block != null and there(a):
		var into := dir(a, a.len)
		var J: Array = s.get_or_add("hunt", []).filter(func(j): return _here(j.e) and not is_same(j.e, e) and j.e.position.distance_to(e.position) < d.far + 30 + j.e.r)
		if J.size() < 3:
			for o in Run.enemies_near(e.x, e.y, d.far):
				if J.size() >= 3: break
				if is_same(o, e) or not _here(o) or not Channels._reach(o) or J.any(func(j): return is_same(j.e, o)) or not Channels._seen(e.position, o, w.storey): continue
				J.append(fresh(o, e.position, into))
		J.sort_custom(func(p, q): return angle_difference(into.angle(), (p.e.position - e.position).angle()) < angle_difference(into.angle(), (q.e.position - e.position).angle()))
		for i in J.size():
			var j: Dictionary = J[i]
			var u := into.rotated((i - (J.size() - 1) / 2.0) * d.fan)
			var goal := line([e.position + u * e.r, j.e.position], u, Vector2.ZERO, 1.1)
			if not passes(w, goal): goal = line([e.position + e.position.direction_to(j.e.position) * e.r, j.e.position], e.position.direction_to(j.e.position))
			j.short = j.e.r * .7
			var r: float = j.r
			bend(w, j, goal, j.e.position, dt)
			j.r = minf(j.len, r + K().breath * dt)
			if not there(j): continue
			w.rows.append([j.e, d.dmg[1]])
			chilled[j.e] = .5
		s.hunt = J
		# (and with nobody else there, all three come back to him)
		s.back = {"p": e.position, "r": e.r, "a": into.angle(), "t": s.back.t if s.get("back") != null else w.t} if J.is_empty() else null
		if J.is_empty(): w.rows[0][1] += K().back * smoothstep(.2, .5, w.t - s.back.t)
	else:
		s.hunt = []
		s.back = null
	Channels._chill(w, d, dt, e, chilled)


# ---- steam: the first of it goes where you aim, and pushes you; the rest bends to whoever is after you

static func _steam(w: Dictionary, d: Dictionary, dt: float) -> bool:
	var A := hooks(w, dt, 1, true)
	if not A.is_empty() and Run.time >= w.get("swap_t", 0.0):
		w.swap_t = Run.time + .15
		var a: Dictionary = A[0]
		var gap: float = w.o.distance_to(a.e.position) - K().nearer
		for e: Enemy in Run.E:
			if is_same(e, a.e) or not _here(e) or not Channels._reach(e) or w.o.distance_to(e.position) > gap: continue
			var way := route(w, w.o, e.position, reach(w))
			if way.is_empty(): continue
			gap = w.o.distance_to(e.position)
			turn(w, a, {"e": e, "mids": way.mids})
	Channels._steam(w, d, dt)
	if A.is_empty():
		drop(w)
		return true
	var a: Dictionary = A[0]
	follow(w, a, dt)
	w.rows = []
	if there(a): w.rows.append([a.e, lerpf(d.dmg[0], d.dmg[1], clampf(a.len / w.full, 0, 1))])
	for e in along(a, 10, [a.e]): w.rows.append([e, lerpf(d.dmg[0], d.dmg[1], clampf(w.o.distance_to(e.position) / w.full, 0, 1))])
	for q in w.rows: if q[0].tier != "boss": w.s.near[q[0]] = Run.time
	w.end = seen(a)
	w.tip = at(a, w.end)
	w.into = dir(a, a.len)
	return true


# ---- light: straight stretches that turn at points of light, through all of them; or back from beyond the only one there is

static func _light(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var A := hooks(w, dt, most(w))
	if A.is_empty():
		s.bends = []
		return
	# the nearest first, and from him to the nearest of those left
	var left: Array = A.map(func(a): return a.e)
	var order := []
	var p: Vector2 = w.o
	while not left.is_empty():
		left.sort_custom(func(q, r): return p.distance_squared_to(q.position) < p.distance_squared_to(r.position))
		var e = left.pop_front()
		order.append(e)
		p = e.position
	var goal := [w.o]      # (each point it turns at)
	var met := []          # ([whom, which stretch, back])
	var from: Vector2 = w.o
	for i in order.size():
		var e: Enemy = order[i]
		var way := route(w, from, e.position, K().loose * 1.3)
		if way.is_empty(): continue
		goal.append_array(way.mids)
		var c: Vector2 = goal[-1]
		var u := c.direction_to(e.position)
		met.append([e, goal.size() - 1])
		var last := i == order.size() - 1
		if last and order.size() > 1:
			goal.append(e.position)
			break
		# (it turns a little beyond him, where the next can be seen from)
		var out: float = maxf(4, Lances._free(e.position, u, e.r + (K().beyond if last else 40.0), w.storey) - 8)
		# (and to one side, if he is the last: so that its way back is another one)
		var t: Vector2 = e.position + u.rotated((.42 if w.seed % 2 else -.42) if last else 0.0) * out
		if last and not ChainSeeker.clear(w, t, e.position): t = e.position + u * out
		if not last and not ChainSeeker.clear(w, t, order[i + 1].position): t = e.position
		goal.append(t)
		from = t
		if last:
			met.append([e, goal.size() - 1])
			goal.append(e.position + u * e.r * .6)
	var B: Array = s.get("bends", [])
	if B.size() != goal.size(): B = range(goal.size()).map(func(i): return B[i] if i < B.size() - 1 else goal[i])
	for i in goal.size(): B[i] = (B[i] as Vector2).lerp(goal[i], minf(1, dt * 16))
	B[0] = w.o
	s.bends = B
	s.r = s.get("r", 0.0) + MagicData.TRAVEL.channel * (1 + w.mods.speed) * dt
	var far := [0.0]
	for i in range(1, B.size()): far.append(far[-1] + B[i - 1].distance_to(B[i]))
	s.r = minf(s.r, far[-1])
	s.far = far
	var main: Enemy = A[0].e
	s.at = main.position
	Channels._lit(w, d)
	var got := {}
	for m in met:
		var e: Enemy = m[0]
		if s.r < far[m[1]] + B[m[1]].distance_to(e.position) - e.r - 6: continue
		if got.has(e): w.rows[got[e]][1] += K().light
		else:
			got[e] = w.rows.size()
			w.rows.append([e, d.dmg[0] + (d.flame * s.from.size() if is_same(e, main) else 0.0)])
	w.rows.sort_custom(func(q, _r): return is_same(q[0], main))
	w.glow = .5 + .08 * s.from.size()
	var a: Dictionary = A[0]
	a.pts = even(PackedVector2Array([w.o, w.o.lerp(main.position, .5), main.position]))
	a.L = _long(a.pts)
	a.len = a.L[-1]
	a.r = a.len
	a.short = main.r * .7


# ---- darkness: once their shadow is off, the hand goes on to the next

static func _dark(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var A := hooks(w, dt, 1)
	w.glow = .4
	if A.is_empty():
		s.on = null
		s.tear = 0.0
		return
	var a: Dictionary = A[0]
	follow(w, a, dt)
	if not is_same(a.e, s.on):
		s.on = a.e
		s.tear = 0.0
	if not there(a): return
	w.rows = [[a.e, d.dmg[0]]]
	w.end = seen(a)
	w.tip = at(a, w.end)
	if not Channels._tear(w, d, dt, a.e): return
	var had: Dictionary = s.get_or_add("had", {})
	had[a.e] = had.get(a.e, 0) + 1
	var o = pick(w, [], K().beside, had)
	if o != null and not is_same(o.e, a.e): turn(w, a, o)


# ---- sand: half a turn, and the two ends run on by themselves to close behind them

## `part`: what you have drawn. They go round on the far side of it.
static func closing(w: Dictionary, part: Array) -> void:
	var a: Vector2 = part[-1]
	var b: Vector2 = part[0]
	var m := (a + b) / 2
	var c: Vector2 = part.reduce(func(q, p): return q + p, Vector2.ZERO) / part.size()
	var r := a.distance_to(b) / 2
	var u := m.direction_to(a)
	var n := u.orthogonal() * (-1.0 if u.orthogonal().dot(c - m) > 0 else 1.0)
	# (far enough to take in whoever is just behind)
	var deep := r * .88
	for e: Enemy in Run.E:
		var v := e.position - m
		if _here(e) and absf(v.dot(u)) < r and v.dot(n) > 0 and v.dot(n) < r * 1.35: deep = maxf(deep, v.dot(n) + e.r + 12)
	var arc := range(1, 24).map(func(i): return m + u * r * cos(PI * i / 24.0) + n * deep * sin(PI * i / 24.0))
	w.s.closing = {"part": part, "arc": arc, "t": Run.time}


## The two ends, as far as they have run.
static func ends(w: Dictionary) -> Array:
	var h: Dictionary = w.s.closing
	var k := int(ceilf(h.arc.size() / 2.0 * clampf((Run.time - h.t) / K().closes, 0, 1)))
	return [[h.part[-1]] + h.arc.slice(0, k), [h.part[0]] + range(k).map(func(i): return h.arc[-1 - i])]

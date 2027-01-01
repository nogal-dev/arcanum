class_name NovaSeeker
## A nova with the Seeking rune (v0.198, docs/novas.md): it opens as ever, and to each one just outside something of its own goes: a piece of the ring, an arm of the whirlpool, a
## crack, the free spike... Whoever it gets to takes what those inside take, once. It goes round one corner at most; earth and plant go under walls, lightning and light have to see
## them. Numbers in NovaData.SEEK, drawn by NovaSeekFX. w.tongues holds what has left: {e, q (where they are), t0, t1 (when it leaves and arrives), pts, L, len, mids, hit, lost, ...}.

static func K() -> Dictionary: return NovaData.SEEK
static func seg(x: float, a: float, b: float) -> float: return clampf((x - a) / (b - a), 0, 1)
static func eio(x: float) -> float: return smoothstep(0.0, 1.0, x)


static func edge(w: Dictionary) -> float: return w.far if w.el == "steam" else w.R * NovaData.KINDS.light.far if w.el == "light" else w.R
static func sought(w: Dictionary, e) -> Dictionary:
	for q in w.tongues: if is_same(q.e, e): return q
	return {}


static func update(w: Dictionary) -> void:
	if w.el == "light": return
	var from: float = maxf(.05, K().from[w.el] + w.open - NovaData.KINDS[w.el].open)
	# (the whirlpool goes on reaching out while there is time to bring them in)
	var till: float = NovaData.KINDS.water.spin - .7 if w.el == "water" else maxf(from, w.open) + .06
	if w.t >= from and (w.t < till or not w.has("sent")):
		w.sent = true
		_look(w)
	for q in w.tongues: _goes(w, q)


static func _look(w: Dictionary) -> void:
	var c := Novas._c(w)
	var far := edge(w)
	for e in Run.enemies_near(c.x, c.y, far * RuneData.TONGUES):
		if w.met.has(e) or e.trouble != "" or not Novas._here(e) or not Storeys.reaches(maxi(0, w.storey), e) or not sought(w, e).is_empty() or Hits.touch(e, c.x, c.y, far): continue
		var q := {"e": e, "q": e.position, "t0": w.t, "t1": w.t, "mids": [], "hit": false, "seed": randi() % 1000, "look": Run.time + .12, "boss": e.tier == "boss", "src": null}
		if not _finds(w, q, 1.0): continue
		if w.el == "steel":
			var u := c.angle_to_point(e.position)
			var free: Array = w.spikes.filter(func(s): return s.on == null)
			if free.is_empty(): w.spikes.append({"a": u, "on": null, "to": null, "at": 0.0})      # (all twelve are in somebody already)
			q.spike = w.spikes[-1] if free.is_empty() else free.reduce(func(a, b): return b if absf(angle_difference(b.a, u)) < absf(angle_difference(a.a, u)) else a)
			q.spike.on = e
			q.spike.tongue = q
		_bends(w, q)
		q.t1 = w.t + (float(K().takes[w.el]) if K().takes.has(w.el) else (K().turns if w.el == "steel" else 0.0) + clampf(q.len / K().fast[w.el], K().quickest.get(w.el, K().least), K().slowest.get(w.el, K().most)))
		w.tongues.append(q)
		w.life = maxf(w.life, q.t1 + K().after[w.el])
		if w.el == "lightning": w.blow = maxf(w.get("blow", NovaData.KINDS.lightning.blow), q.t1 + K().goes_off)


## Is there a way to them? It notes which.
static func _finds(w: Dictionary, q: Dictionary, more: float) -> bool:
	var c := Novas._c(w)
	var p: Vector2 = q.e.position
	var me := {"el": "earth" if w.el in ["earth", "plant"] else w.el, "seed": w.seed, "storey": w.storey}
	if w.el == "lightning":      # (from whoever it has hit that is nearest; if there is none, from its ring)
		var L: Array = w.met.filter(func(e): return Novas._here(e) and not is_same(e, q.e) and e.position.distance_to(p) < K().leap and ChainSeeker.clear(me, e.position, p))
		L.sort_custom(func(a, b): return a.position.distance_squared_to(p) < b.position.distance_squared_to(p))
		q.src = null if L.is_empty() else L[0]
		return q.src != null or ChainSeeker.clear(me, c, p)
	var r := ChannelSeeker.route(me, c, p, edge(w) * RuneData.TONGUES * K().corner * more + q.e.r)
	if r.is_empty() or r.mids.size() > 1: return false
	q.mids = r.mids
	return true


static func _clear(w: Dictionary, pts: PackedVector2Array) -> bool:
	for i in range(2, pts.size() - 2, 2): if Run.zone.blocks_magic(pts[i], 5, w.storey): return false
	return true


## The line it goes by, from where it comes loose to them.
static func _bends(w: Dictionary, q: Dictionary) -> void:
	var c := Novas._c(w)
	var p: Vector2 = q.e.position if is_instance_valid(q.e) else q.q
	var to: Vector2 = p if q.mids.is_empty() else q.mids[0]
	var a := c.angle_to_point(to)
	var d := c.distance_to(to)
	var R := edge(w)
	var P := func(off: float, r: float) -> Vector2: return c + Vector2.from_angle(a + off) * r
	var A: Array = [P.call(0.0, minf(R * .88, d * .8))]
	match w.el:
		"earth": A = [P.call(0.0, minf(R * .3, d * .4))]
		"plant": A = [P.call(0.0, 20.0), P.call(.22, d * .42), P.call(-.1, d * .72)]
		"steel": A = [c + Vector2.from_angle(q.spike.a) * (R - 15)]
		"lightning": A = [q.src.position] if Novas._here(q.src) else [P.call(0.0, R * .9)]
		"fire", "wind", "frost", "steam", "water":
			var s: float = K().starts[w.el]
			var r0 := .66 if w.el == "frost" else .86
			var swirl: Array = [P.call(-s, R * r0), P.call(-s * .6, R * (r0 + .14))]
			if q.mids.is_empty(): swirl.append(P.call(-s * .24, lerpf(R * (r0 + .1), d, .62)))
			if _clear(w, ChannelSeeker.line(swirl + q.mids + [p], swirl[0].direction_to(swirl[1]))): A = swirl
	A = A + q.mids + [p]
	q.pts = ChannelSeeker.line(A, A[0].direction_to(A[1])) if A.size() > 2 else ChannelSeeker.even(PackedVector2Array(A))
	if A.size() > 2 and w.el != "plant" and not _clear(w, q.pts): q.pts = ChannelSeeker.even(PackedVector2Array(A))
	q.L = ChannelSeeker._long(q.pts)
	q.len = q.L[-1]
	q.q = p


static func at(q: Dictionary, u: float) -> Vector2: return ChannelSeeker.at(q, q.len * u)
static func dir(q: Dictionary, u: float) -> Vector2: return ChannelSeeker.dir(q, q.len * u)


static func _goes(w: Dictionary, q: Dictionary) -> void:
	if q.hit:
		if w.el == "steam": _stays(w, q)
		return
	if Novas._here(q.e):
		if Run.time > q.look and q.mids.size() + int(q.q.distance_to(q.e.position) > 4) > 0:
			q.look = Run.time + .12
			_finds(w, q, 1.3)      # (once it is after them, a step more doesn't save them)
		_bends(w, q)
	if w.t < q.t1: return
	q.hit = true
	if not Novas._here(q.e) or w.met.has(q.e):
		q.lost = true
		return
	w.met.append(q.e)
	match w.el:
		"steam":
			w.ticks[q.e] = [1, w.t]
			Sound.play("hit_steam", q.q, 0, .8)
			Novas._hit(w, q.e, NovaData.KINDS.steam.hit)
		"sand":
			q.ang = (q.q - Novas._c(w)).angle()
			q.far = Novas._c(w).distance_to(q.q)
			if not q.boss: w.side[q.e] = true
			Novas._met(w, q.e)
		_: Novas._met(w, q.e, dir(q, 1.0))


## (Steam) The wisp stays round where they were: whoever doesn't get out goes on scalding, as in the ring.
static func _stays(w: Dictionary, q: Dictionary) -> void:
	if q.has("lost") or not Novas._here(q.e) or w.t > q.t1 + K().stays: return
	var d: Dictionary = NovaData.KINDS.steam
	var n: Array = w.ticks.get(q.e, [1, q.t1])
	if n[0] > d.times or w.t - n[1] < d.every or q.e.position.distance_to(q.q) > K().cloud + q.e.r: return
	w.ticks[q.e] = [n[0] + 1, w.t]
	Novas._hit(w, q.e, d.stay)


# ---------- sand: the wall bulges over them and shuts behind

## How much farther than its circle the wall is, that way.
static func bulge(w: Dictionary, a: float) -> float:
	var m := 0.0
	var c := Novas._c(w)
	for q in w.tongues:
		var d: float = q.far if q.has("far") else c.distance_to(q.q)
		var up := eio(seg(w.t, q.t0, q.t1 + .02))
		if q.boss or q.has("lost"): up *= 1 - eio(seg(w.t, q.t1 + .03, q.t1 + .4))      # (nothing shuts a master in: it has gone over them, and goes back)
		if up <= 0: continue
		var o := absf(angle_difference(a, float(q.ang) if q.has("ang") else c.angle_to_point(q.q)))
		var r: float = q.e.r if is_instance_valid(q.e) else 14.0
		m = maxf(m, (d + r + K().past - w.R) * up * exp(-pow(o / K().wide, 3.2)))
	return m


## How far outside the wall that is (from its middle), and which way is out.
static func off(w: Dictionary, v: Vector2) -> Array:
	var L := maxf(v.length(), 1)
	var u := v / L
	if w.tongues.is_empty(): return [L - w.R, u]
	var a := v.angle()
	var b := bulge(w, a)
	var slope := (bulge(w, a + .02) - bulge(w, a - .02)) / .04 / L
	var n := u - Vector2(-u.y, u.x) * slope
	return [(L - w.R - b) / n.length(), n.normalized()]


# ---------- light: longer over them; and if they are all to one side, there and back

static func lights(w: Dictionary) -> Array:
	var c := Novas._c(w)
	var far := edge(w) * RuneData.TONGUES
	return Run.enemies_near(c.x, c.y, far).filter(func(e): return e.trouble == "" and Novas._here(e) and Novas.lit(c, c.direction_to(e.position), c.distance_to(e.position), w.storey) >= c.distance_to(e.position) - e.r - 4)


## Once, as the beams light: do they turn, or swing?
static func swings(w: Dictionary) -> void:
	w.sent = true
	var c := Novas._c(w)
	var L: Array = lights(w).map(func(e): return fposmod(c.angle_to_point(e.position), TAU))
	if L.is_empty(): return
	L.sort()
	var gap := 0.0
	var first := 0
	for i in L.size():      # (the widest empty stretch: they are all in what is left)
		var g: float = L[i] - L[i - 1] if i > 0 else L[0] + TAU - L[-1]
		if g > gap:
			gap = g
			first = i
	var span := TAU - gap
	if span > K().arc: return
	var m: float = L[first] + span / 2
	var A: float = maxf(K().alone, span / 2 + K().beyond)
	if absf(angle_difference(w.way.angle(), m + A)) < absf(angle_difference(w.way.angle(), m - A)): A = -A
	w.swing = {"m": m, "A": A}
	w.life = ends(w) + .25


static func ends(w: Dictionary) -> float:
	var d: Dictionary = NovaData.KINDS.light
	return d.from + (2 * K()["pass"] + K().gap if w.has("swing") else d.turn)


static func swing(w: Dictionary, s: float) -> float: return w.swing.m - w.swing.A * cos(PI * clampf(s / K()["pass"], 0, 2))


## Where beam 0 or 1 looks, and how bright it is.
static func beam(w: Dictionary, x: float, i: int) -> Vector2:
	var d: Dictionary = NovaData.KINDS.light
	if not w.has("swing"): return Vector2(Novas.turned(w, x) + i * PI, smoothstep(0, d.from, x) * (1 - smoothstep(ends(w), ends(w) + .14, x)))
	var s: float = x - d.from - i * K().gap
	return Vector2(swing(w, s), smoothstep(-.1, .03, s) * (1 - smoothstep(2 * K()["pass"] - .03, 2 * K()["pass"] + .1, s)))


## Which passes have gone over p between those two moments: 0 and 1, each beam on its way there; 2 and 3, on its way back.
static func passes(w: Dictionary, was: float, c: Vector2, p: Vector2, r: float, far: float) -> Array:
	var v := p - c
	var L := v.length()
	if L > far + r: return []
	var half := PI if L < r + 8 else asin(clampf((r + 7) / L, 0, 1))
	var out := []
	for i in 2:
		for leg in 2:
			var T: float = K()["pass"]
			var a := maxf(was - NovaData.KINDS.light.from - i * K().gap, leg * T)
			var b := minf(w.t - NovaData.KINDS.light.from - i * K().gap, (leg + 1) * T)
			if b <= a: continue
			var x := swing(w, a)
			var y := swing(w, b)
			if absf(angle_difference((x + y) / 2, v.angle())) <= half + absf(y - x) / 2: out.append(i + leg * 2)
	return out if out.is_empty() or L < 20 or Novas.lit(c, v / L, L, w.storey) >= L - r - 4 else []


## How much farther a beam gets when it looks that way. `L`: what `far_ones` gives.
static func far_ones(w: Dictionary) -> Array:
	var c := Novas._c(w)
	return lights(w).filter(func(e): return c.distance_to(e.position) + e.r >= edge(w)).map(func(e): return c.angle_to_point(e.position))
static func stretch(L: Array, a: float) -> float:
	var most := 0.0
	for b in L: most = maxf(most, 1 - smoothstep(.1, .7, absf(angle_difference(a, b))))
	return lerpf(1.0, RuneData.TONGUES, most)

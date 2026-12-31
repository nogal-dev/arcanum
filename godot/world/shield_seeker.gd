class_name ShieldSeeker
## A shield with the Seeking rune (v0.195, docs/escudos.md): it is seen turning to meet the blow, each element in its own way, and if the blow came from afar what the
## shield does goes all the way to whoever it was, round corners (earth and plant under the walls). Close up it does what it always does, and with nobody to answer too.
## Numbers in ShieldData.SEEK, drawn by ShieldSeekFX. b.far, in the blow (Shields): {e (who), q (where they are), pts, L, len, t0, t1 (when it leaves and arrives), ...}.

const NP := 40

static func K() -> Dictionary: return ShieldData.SEEK
static func on(w: Dictionary) -> bool: return Shields.has_rune(w, "seeking")
static func _here(e) -> bool: return Shields._here(e)
static func eio(x: float) -> float: return smoothstep(0.0, 1.0, x)


# ---------- it turns

## `secs`: how long it is seen turning. What it covers, it covers at once.
static func turn(w: Dictionary, a: float, secs: float) -> void:
	var was := seen(w)
	var d := wrapf(a - was, -PI, PI)
	var T: Dictionary = w.get("turn", {})
	Shields._turns(w, a)
	if absf(d) < K().least: return
	if not T.is_empty() and w.T < T.at + T.secs and absf(wrapf(a - T.to, -PI, PI)) < K().least:      # (already on its way there)
		T.to = a
		T.secs = minf(T.secs, w.T - T.at + secs)
		return
	w.turn = {"d": d, "at": w.T, "secs": secs, "to": a, "c": Shields.o(w)}


## 0 to 1; 1 when it isn't turning.
static func turned(w: Dictionary) -> float:
	var T: Dictionary = w.get("turn", {})
	return 1.0 if T.is_empty() else clampf((w.T - T.at) / T.secs, 0, 1)


static func seen(w: Dictionary) -> float:
	if w.has("twin"): return seen(w.twin) + PI if w.twin.has("turn") else w.ang
	return w.ang - w.turn.d * (1 - eio(turned(w))) if w.has("turn") else w.ang


## (Shields.update) What is about to reach you, and how soon.
static func looks(w: Dictionary) -> void:
	var c := Shields.o(w)
	var best = null
	var soon := .55
	for p in Run.PR:
		if p.team != "enemy" or p.hit.has(Run.P): continue
		var v := c - Vector2(p.x, p.y)
		var sp := Vector2(p.vx, p.vy).length()
		if v.length() > ShieldData.SEES or sp < 1 or v.dot(Vector2(p.vx, p.vy)) <= 0: continue
		var s := maxf(0, v.length() - w.R) / sp
		if s < soon:
			soon = s
			best = Vector2(p.x, p.y)
	if best == null:
		for q in Run.TE:
			if q.t < .4 and q.t < soon and q.kind != "ring" and (q.kind == "chain" or Hits.you_along(q.x, q.y, q.x2, q.y2, q.w) >= 0):
				soon = q.t
				best = Vector2(q.x, q.y)
	if best == null: return
	var a: float = (best - c).angle()
	# (with one behind you as well, the nearer of the two)
	if absf(wrapf(a - w.ang, -PI, PI)) > PI / 2 and Run.SHIELDS.any(func(q): return is_same(q.get("twin"), w)): a += PI
	turn(w, a, clampf(soon - .03, .07, K().turn[1 if w.age < ShieldData.PERFECT else 0]))


# ---------- the way there

static func _under(w: Dictionary) -> bool: return w.el == "earth" or w.el == "plant"


static func _route(w: Dictionary, p: Vector2, q: Vector2, far: float) -> Dictionary:
	return ChannelSeeker.route({"el": "earth" if _under(w) else w.el, "seed": w.seed, "storey": w.storey}, p, q, far)


static func even(raw: PackedVector2Array, n := NP) -> PackedVector2Array:
	var L := ChannelSeeker._long(raw)
	var out := PackedVector2Array()
	var j := 1
	for i in n:
		var s: float = L[-1] * i / (n - 1.0)
		while j < L.size() - 1 and L[j] < s: j += 1
		out.append(raw[j - 1].lerp(raw[j], clampf((s - L[j - 1]) / maxf(L[j] - L[j - 1], .001), 0, 1)))
	return out


static func _clear(w: Dictionary, pts: PackedVector2Array) -> bool:
	if _under(w): return true
	for i in range(2, pts.size() - 2, 2): if Run.zone.blocks_magic(pts[i], 5, w.storey): return false
	return true


## Straight to him it has a bend of its own (K().bends: a belly, or an S); round a corner, a smooth line.
static func _line(w: Dictionary, F: Dictionary, a0: Vector2, q: Vector2) -> PackedVector2Array:
	if not F.mids.is_empty():
		var A: Array = [a0] + F.mids + [q]
		if w.el != "steel":
			var pts := even(ChannelSeeker.line(A, a0.direction_to(A[1]), Vector2.ZERO, .6))
			if _clear(w, pts): return pts
		return even(PackedVector2Array(A))
	var bend: Array = K().bends.get(w.el, [0.0, 0.0])
	var side: Vector2 = (q - a0).orthogonal() * F.side
	for k: float in ([1.0, .4] if bend[0] != 0 or bend[1] != 0 else []):
		var raw := PackedVector2Array()
		for i in NP:
			var u := i / (NP - 1.0)
			raw.append(a0.lerp(q, u) + side * k * sin(u * PI) * (bend[0] + bend[1] * sin(u * TAU)))
		if _clear(w, raw): return even(raw)
	return even(PackedVector2Array([a0, q]))


## Wind: round you, nearly all the way, and off along the tangent.
static func _round(w: Dictionary, b: Dictionary, F: Dictionary, q: Vector2) -> PackedVector2Array:
	var c := Shields.o(w)
	var R: float = K().round
	var to: Vector2 = q if F.mids.is_empty() else F.mids[0]
	var h := (to - c).angle()
	var end: float = h - F.side * acos(clampf(R / maxf(c.distance_to(to), R), 0, 1))
	var sweep: float = fposmod(F.side * (end - b.a), TAU)
	if sweep < PI: sweep += TAU
	var raw := PackedVector2Array()
	for i in 37: raw.append(c + Vector2.from_angle(b.a + F.side * sweep * i / 36.0) * R)
	for m in F.mids: raw.append(m)
	raw.append(q)
	return even(raw, 64)


static func _bends(w: Dictionary, b: Dictionary, F: Dictionary, q: Vector2) -> void:
	if w.el == "wind": F.pts = _round(w, b, F, q)
	else: F.pts = _line(w, F, F.from, q)
	F.L = ChannelSeeker._long(F.pts)
	F.len = F.L[-1]
	F.q = q
	F.c = Shields.o(w)


static func at(F: Dictionary, s: float) -> Vector2: return ChannelSeeker.at(F, s)
static func dir(F: Dictionary, s: float) -> Vector2: return ChannelSeeker.dir(F, s)


# ---------- it answers

## (Shields.block) Does it go after them? Then b.far says how.
static func sends(w: Dictionary, b: Dictionary) -> void:
	if not on(w) or b.near or b.only or b.by == null or w.el in ["lightning", "sand"]: return      # (the bolt finds them anyway; sand answers nobody)
	if b.back and w.el in ["water", "wind", "steel"]: return
	if w.el != "water" and w.get("sent", 0) >= K().most or not Storeys.reaches(w.storey, b.by): return
	var c := Shields.o(w)
	var i := 1 if b.pf else 0
	var far: float = K().far * (1 + w.mods.get("range", 0.0)) + b.by.r
	if w.el == "steam" and b.pf:      # (your shape is enough, however far he is)
		if c.distance_to(b.by.position) <= far: b.fooled = true
		return
	var from: Vector2 = c + Vector2.from_angle(b.a) * (8.0 if w.el == "dark" else K().from)
	var r := _route(w, from, b.by.position, far)
	if r.is_empty(): return
	var F := {"e": b.by, "from": from, "mids": r.mids, "side": 1 if b.seed % 2 else -1, "look": Run.time + .12, "far": far}
	if w.el == "wind":
		var way := 0
		for s in [F.side, -F.side]:
			if range(1, 9).all(func(n): return not Run.zone.blocks_magic(c + Vector2.from_angle(b.a + s * n * .6) * K().round, 5, w.storey)):
				way = s
				break
		if way == 0: return
		F.side = way
	_bends(w, b, F, b.by.position)
	var d: Array = K().runs[w.el]
	F.t0 = float(d[i])
	if w.el == "earth": F.t0 = maxf(.01, ShieldData.KINDS.earth.falls[i] - (w.fell.e if w.has("fell") else 0.0))      # (the slab comes down first)
	F.t1 = F.t0 + (F.len / (d[2 + i] * ShieldData.SQ) if w.el == "wind" else d[2 + i] * maxf(F.len / K().drawn, K().short.get(w.el, .35)))
	b.far = F
	b.life = maxf(b.life, F.t1 + K().after[w.el] + (ShieldData.KINDS.plant.holds[i] if w.el == "plant" else 0.0))
	w.sent = w.get("sent", 0) + 1
	if w.el == "light": _shares(w, b, far)


## How far along it has got, 0 to 1.
static func gone(w: Dictionary, b: Dictionary) -> float:
	var u := clampf((b.e - b.far.t0) / (b.far.t1 - b.far.t0), 0, 1)
	match w.el:
		"fire": return pow(u, 1.25)
		"water": return u * (.55 + .45 * u)
		"dark": return smoothstep(0.0, 1.0, u)
	return u


## (Shields._on) Every frame, while there is something of it.
static func goes(w: Dictionary, b: Dictionary) -> void:
	var F: Dictionary = b.far
	var i := 1 if b.pf else 0
	var e = F.e if _here(F.e) else null
	var acts: float = F.t1 + K().acts.get(w.el, [0.0, 0.0])[i]
	var holds: float = F.t1 + K().follows.get(w.el, 0.0)      # (until when it goes along with him)
	if e != null and b.e < holds:
		var q: Vector2 = e.position
		if q.distance_to(F.q) > 2 or w.el == "wind" and Shields.o(w).distance_to(F.c) > 1:
			if Run.time > F.look:
				F.look = Run.time + .12
				var r := _route(w, Shields.o(w) if w.el == "wind" else F.from, q, F.far * 1.3)
				if not r.is_empty(): F.mids = r.mids
			_bends(w, b, F, q)
	if w.el == "light":
		for a in F.rays: if _here(a.e): a.q = a.e.position
	if b.e >= F.t0 and not F.has("left"):
		F.left = b.e
		if w.el == "water" and b.pf and not w.has("clapped"):
			w.clapped = true
			Channels._clap({"el": "water"})
	if b.e < acts or F.has("done"): return
	F.done = b.e
	_lands(w, b, e, i)


## Only once to the same one, from the same shield.
static func _once(w: Dictionary, e) -> bool:
	var L: Array = w.get_or_add("caught", [])
	if e in L: return false
	L.append(e)
	return true


static func _lands(w: Dictionary, b: Dictionary, e, i: int) -> void:
	var F: Dictionary = b.far
	var d := Shields.K(w.el)
	var k: float = w.get("k", 1.0)
	var v := dir(F, F.len)
	match w.el:
		"fire":
			var B: Dictionary = K().burst
			var a: Vector2 = F.q - v * 12
			Sound.play("hit_fire", F.q, 0, .9)
			for o in Shields._all(w):
				if not is_same(o, e) and Hits.along(o, a.x, a.y, a.x + v.x * B.long[i], a.y + v.y * B.long[i], B.half[i]) < 0: continue
				if b.pf:
					Combat.shove(o, v.x * d.throw * k, v.y * d.throw * k)
					Crash.fling(o, Crash.FAIR, b)
				Shields._hit(w, o, d.dmg[i])
		"water", "steel", "wind":
			if e == null: return
			var more: float = {"water": [1.0, d.get("more", 1.0)], "steel": [1.0, 1.0], "wind": K().wind}[w.el][i]
			Sound.play("hit_" + b.shot.el, F.q, 0, 1.0)
			Combat.hit_enemy(e, b.shot.dmg * more * k, b.shot.el, Spells.ZERO, {"form": "orb", "no_proc": true, "at": F.q - v * e.r, "fly": v * 400})
		"earth":
			# a smaller slab has come up behind him, and falls toward you
			Sound.play("hit_earth", F.q, 0, .85)
			var S: Dictionary = K().slab
			var foot: Vector2 = F.q + v * S.behind
			var to: Vector2 = foot - v * S.long[i]
			for o in Shields._all(w):
				if Hits.along(o, foot.x, foot.y, to.x, to.y, S.half[i]) < 0: continue
				Shields._hit(w, o, S.dmg[i] / 1.3, {"no_status": true})      # (earth always hits a third harder; its own stun would be longer than this one's)
				if _once(w, o): Combat.stun_e(o, S.stun[i] * k)
		"plant":
			if e != null and _once(w, e):
				Combat.root_e(e, d.holds[i] * k)
				F.held = e.st.plant
				Sound.play("hit_plant", F.q, 0, .9)
		"frost": Shields.ice.append({"p": F.q, "R": d.ice[i], "t": 0.0, "storey": w.storey, "seed": b.seed, "pf": b.pf})
		"steam": if e != null and _once(w, e): Shields.lose(e, d.lost * k)
		"light":
			var got := {}
			for a in F.rays: if _here(a.e): got[a.e] = got.get(a.e, 0) + 1
			for o in got:
				if b.pf: Shields.lose(o, d.blind * k, true)
				Shields._hit(w, o, d.dmg[0] * mini(got[o], d.most))
		"dark":
			if e == null: return
			Shields._hit(w, e, d.dmg[i])
			if b.pf: Umbra.darken(e, w.base * ShieldData.HIT, w.mods)


# ---------- light: five rays that open, turn at a point of light and close on them

static func _shares(w: Dictionary, b: Dictionary, far: float) -> void:
	var F: Dictionary = b.far
	var c := Shields.o(w)
	var who := [F.e, F.e, F.e, F.e, F.e]
	if b.pf:
		var near: Array = Shields._all(w).filter(func(e): return not is_same(e, F.e) and c.distance_to(e.position) < far)
		near.sort_custom(func(x, y): return x.position.distance_squared_to(F.q) < y.position.distance_squared_to(F.q))
		var two := []
		for e in near:
			if two.size() < 2 and not _route(w, F.from, e.position, far).is_empty(): two.append(e)
		two.sort_custom(func(x, y): return wrapf((x.position - c).angle() - b.a, -PI, PI) < wrapf((y.position - c).angle() - b.a, -PI, PI))
		if two.size() == 2:
			who[0] = two[0]
			who[4] = two[1]
		elif two.size() == 1: who[0 if wrapf((two[0].position - c).angle() - b.a, -PI, PI) < 0 else 4] = two[0]
	F.rays = []
	for j in 5:
		var way := Vector2.from_angle(b.a + (j - 2) * K().star[0])
		var p: Vector2 = F.from + way * maxf(6, Lances._free(F.from, way, minf(K().star[1], F.from.distance_to(F.q) * .5), w.storey) - 6)
		var r := _route(w, p, who[j].position, far * 1.3)
		F.rays.append({"e": who[j], "q": who[j].position, "star": p, "mids": F.mids if r.is_empty() else r.mids})


# ---------- sand: a hand that catches the next one before it gets to you

static func hand(dt: float) -> void:
	var g := Shields.guard
	if g.is_empty() or not g.get("seek", false): return
	var c := Run.P.position
	var H: Dictionary = g.get_or_add("hand", {"a": 0.0, "out": 0.0, "shut": -9.0})
	if Run.time - H.shut < K().shuts: return
	var best := {}
	if g.n > 0 and Run.time < g.till and g.get("foe") == null and Shields.ups().is_empty():
		for p in Run.PR:
			if p.team != "enemy" or p.hit.has(Run.P): continue
			var v := c - Vector2(p.x, p.y)
			if v.length() < ShieldData.SEES and v.dot(Vector2(p.vx, p.vy)) > 0 and absf(v.cross(Vector2(p.vx, p.vy).normalized())) < 34 and (best.is_empty() or v.length() < c.distance_to(Vector2(best.x, best.y))): best = p
	if best.is_empty():
		H.out = move_toward(H.out, 0.0, dt / .2)
		return
	var v := Vector2(best.x, best.y) - c
	H.a = v.angle() if H.out < .05 else lerp_angle(H.a, v.angle(), 1 - exp(-18 * dt))
	H.out = move_toward(H.out, 1.0, dt / .2)
	if v.length() > K().hand + best.r: return
	H.a = v.angle()
	H.out = 1.0
	H.shut = Run.time
	H.el = best.el
	Run.PR.erase(best)
	Shields._guarded(v.angle(), c)

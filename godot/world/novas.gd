class_name Novas
## Your novas while they unfold (v0.175, docs/novas.md, numbers in NovaData, drawn by NovaFX): each element does something of its own to whoever is round you.
## Run.NOVAS holds them: {el, x, y, R, t, k (1, or .5 the second time), base, mods, met: who it has reached, out: whom it has hurt, ...}. Creatures' novas are their own.
## What a hit does "per hit" happens once per nova: all but the first blow on each are marked `again`.


## `R`: how far. `follow`: it goes with you (water's, unless the Distance rune set it elsewhere).
static func open(el: String, at: Vector2, R: float, base: float, mods: Dictionary, k: float, follow: bool) -> Dictionary:
	var d: Dictionary = NovaData.KINDS[el]
	var P := Run.P
	var seeks: bool = mods.get("runes", []).has("seeking")
	if seeks and el in ["water", "sand"]: R = minf(R * RuneData.TONGUES, Kilns.flame(at))
	var pace: float = mods.get("flip", 1.0)
	var w := {"el": el, "x": at.x, "y": at.y, "R": R, "t": 0.0, "k": k, "base": base, "mods": mods, "met": [], "out": [], "life": d.life, "open": d.open / (1 + mods.speed) * pace if el != "steam" else d.open,
		"tier": int(mods.get("tier", 0)), "seed": randi() % 1000, "storey": Storeys.yours_now() if Storeys.on() else -1, "follow": follow, "way": _way(at), "r": 0.0,
		"age": 0.0, "pace": pace, "seeks": seeks, "tongues": []}
	match el:
		"water": w.merge({"ride": [], "stay": [], "spot": Vector2.ZERO})
		"wind": w.swept = []
		"steel":
			w.spikes = []
			for i in d.spikes: w.spikes.append({"a": w.way.angle() + i * TAU / d.spikes, "on": null, "to": null, "at": 0.0})
		"plant": w.merge({"ring": [], "rest": {}, "alone": false})
		"frost": w.merge({"ice": [], "shards": [], "bursts": []})
		"sand": w.merge({"side": {}, "touch": {}, "marks": []})
		"light": w.merge({"seen": {}, "small": []})
		"steam":
			w.far = minf(R * d.far, Kilns.flame(at))
			w.ticks = {}
	Run.NOVAS.append(w)
	return w


## (Inversion) Until when the other pace lasts: while it opens. What it leaves standing lasts as ever.
static func _opens(w: Dictionary) -> float:
	var d: Dictionary = NovaData.KINDS[w.el]
	return d.crash if w.el == "water" else d.home if w.el == "steel" else w.open


## How many real seconds there are to that moment of it.
static func secs(w: Dictionary, till: float) -> float:
	var o := _opens(w)
	return maxf(0, minf(till, o) - w.t) / w.pace + maxf(0, till - maxf(w.t, o))


static func _way(at: Vector2) -> Vector2:
	var v: Vector2 = Run.P.aim - at
	if v.length() < 24: v = at - Run.P.position
	return v.normalized() if v.length() > 1 else Vector2.RIGHT


static func _c(w: Dictionary) -> Vector2: return Vector2(w.x, w.y)
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == ""
static func _alive(l: Array) -> Array: return l.filter(func(e): return _here(e))


## Your blow on one of them. The first is a hit like any other; those after it leave nothing and set nothing off.
static func _hit(w: Dictionary, e: Enemy, share: float, bare := false) -> void:
	if not _here(e): return
	var first: bool = not w.out.has(e)
	var o := {"form": "nova", "from_nova": true}
	if first:
		w.out.append(e)
		if Rules.mile("nova", "Edge") and _c(w).distance_to(e.position) > w.R * .65: w.get_or_add("edge", []).append(e)
	else: o.again = true
	if w.k < 1 or not first: o.no_proc = true
	if not first or bare: o.no_status = true
	Combat.hit_enemy(e, w.base * share * (1.5 if e in w.get("edge", []) else 1.0), w.el, w.mods, o)
	if first and e.trouble == "": _step(w)
	if not first or not _here(e): return
	if Rules.mile("nova", "Recoil") and w.el != "water":
		var u: Vector2 = _c(w).direction_to(e.position)
		Combat.shove(e, u.x * 260, u.y * 260)
	if Rules.mile("nova", "Shockwave"): Combat.stun_e(e, .4)


## What it was about to do, it doesn't (not a master).
static func cut(e: Enemy) -> void:
	if e.tier == "boss": return
	Run.TE = Run.TE.filter(func(t): return t.get("who", "") != e.def.id or Vector2(t.x, t.y).distance_to(e.position) > 70)
	if ForgeFoes.is_it(e): ForgeFoes.drop(e)
	if WaterFoes.is_it(e): WaterFoes.drop(e)
	if NightFoes.is_it(e): NightFoes.drop(e)
	e.cd = maxf(e.cd, .6)


static func update(dt: float) -> void:
	for w in Run.NOVAS:
		var was: float = w.t
		w.age += dt
		w.t += dt * (w.pace if w.t < _opens(w) else 1.0)
		Storeys.acting = w.storey
		Run.fx_ctx = Spells.ctx_of(w)
		if w.follow and w.t < NovaData.KINDS[w.el].get("spin", INF):
			w.x = Run.P.x
			w.y = Run.P.y
		_spread(w)
		if w.seeks: _tongues(w)
		_go(w, was)
	Storeys.acting = -1
	Run.fx_ctx = {}
	Run.NOVAS = Run.NOVAS.filter(func(w): return w.t < w.life)


## (Seeking) To each one just outside, a tongue of it, once it has opened. Light's are its own beams, that stretch (`stretch`).
static func _tongues(w: Dictionary) -> void:
	if w.el in ["water", "sand", "light"]: return
	var edge: float = w.far if w.el == "steam" else w.R
	var c := _c(w)
	if w.t >= w.open and not w.has("sent"):
		w.sent = true
		for e in Run.enemies_near(c.x, c.y, edge * RuneData.TONGUES):
			if w.met.has(e) or e.trouble != "" or not _here(e) or not Storeys.reaches(maxi(0, w.storey), e): continue
			var L: float = c.distance_to(e.position)
			if lit(c, c.direction_to(e.position), L, w.storey) < L - e.r - 6: continue
			var q := {"e": e, "t0": w.t, "at": e.position, "edge": edge, "hit": false}
			if w.el == "steel":
				var u := c.angle_to_point(e.position)
				var free: Array = w.spikes.filter(func(s): return s.on == null)
				if not free.is_empty():
					q.spike = free.reduce(func(a, b): return b if absf(angle_difference(b.a, u)) < absf(angle_difference(a.a, u)) else a)
					q.spike.on = e
					q.spike.tongue = q
			w.tongues.append(q)
		if not w.tongues.is_empty(): w.life = maxf(w.life, w.t + .6)
	for q in w.tongues:
		if _here(q.e) and not q.hit: q.at = q.e.position
		if q.hit or w.t < q.t0 + RuneData.TONGUE_T * w.pace: continue
		q.hit = true
		if not _here(q.e) or w.met.has(q.e): continue
		w.met.append(q.e)
		if w.el == "steam": _hit(w, q.e, NovaData.KINDS.steam.hit)
		else: _met(w, q.e)


## How much farther light's beams get when they look that way.
static func stretch(w: Dictionary, a: float) -> float:
	if not w.seeks: return 1.0
	var c := _c(w)
	var far: float = w.R * NovaData.KINDS.light.far
	var most := 0.0
	for e in Run.enemies_near(c.x, c.y, far * RuneData.TONGUES):
		if e.trouble != "" or not _here(e) or c.distance_to(e.position) + e.r < far: continue
		var off := absf(wrapf(c.angle_to_point(e.position) - a, -PI / 2, PI / 2))
		most = maxf(most, 1 - smoothstep(.12, .5, off))
	return lerpf(1.0, RuneData.TONGUES, most)


## (Step) The first time it hits anybody: you, at its edge, the way you were aiming. What went with you stays where it was.
static func _step(w: Dictionary) -> void:
	if w.has("stepped") or w.k < 1 or not w.mods.get("runes", []).has("step"): return
	w.stepped = true
	if Spells.step_cd > 0: return
	var c := _c(w)
	w.follow = false
	Spells.step_to(w.mods, c + w.way * maxf(0, Lances._free(c, w.way, w.R, w.storey) - 14))


## Its edge goes out, and touches each of them once.
static func _spread(w: Dictionary) -> void:
	var d: Dictionary = NovaData.KINDS[w.el]
	var x: float = w.t
	var late := 0.0
	if w.el == "light": return
	if w.el == "steam":
		if x > d.open: return
		w.r = lerpf(w.R * d.from, w.far, x / d.open)
		for e in Run.enemies_near(w.x, w.y, w.r + d.wide):
			var n: Array = w.ticks.get(e, [0, -9.0])
			if n[0] > d.times or x - n[1] < d.every or _c(w).distance_to(e.position) + e.r < w.r - d.wide: continue
			if e.trouble != "" and n[0] > 0: continue
			w.ticks[e] = [n[0] + 1, x]
			if n[0] == 0: w.met.append(e)
			_hit(w, e, 1.0 if e.trouble != "" else d.hit if n[0] == 0 else d.stay)
		return
	if w.el in ["earth", "steel"]: late = d.fall if w.el == "earth" else d.go
	if x < late: return
	# (the whirlpool goes on catching whoever walks into it)
	if x > w.open + .06 and not (w.el == "water" and x < d.spin - .35): return
	var q := clampf((x - late) / maxf(.05, w.open - late), 0, 1)
	w.r = w.R * (1 - pow(1 - q, 1.7))
	for e in Run.enemies_near(w.x, w.y, w.r):
		if w.met.has(e): continue
		w.met.append(e)
		if e.trouble != "": _hit(w, e, 1.0)      # (what isn't a creature takes it all at once)
		else: _met(w, e)
	if w.el == "wind": _sweep(w)


static func _met(w: Dictionary, e: Enemy) -> void:
	var d: Dictionary = NovaData.KINDS[w.el]
	var v: Vector2 = e.position - _c(w)
	var u := v.normalized() if v.length() > 1 else w.way as Vector2
	match w.el:
		"fire":
			var left: float = e.burn_dps * e.burn_stacks * e.st.fire if e.st.fire > 0 else 0.0
			_hit(w, e, d.hit, left > 0)
			if left > 0 and _here(e):
				w.get_or_add("reaped", []).append([e, w.t, e.position])
				Combat.deal(e, left, Combat.C("fire"), true, true, w.tier)
				if e.hp > 0:
					e.st.fire = 0.0
					e.burn_stacks = 0
				Sound.play("hit_fire", e.position)
		"water":
			_hit(w, e, d.hit)
			if not _here(e): return
			if e.tier == "boss": w.stay.append(e)
			else:
				if e.has_meta("whirl"): return      # (another one has it)
				cut(e)
				# as far round as it takes for it to end behind where you aim, a whole turn at least if it was in time
				var left := fposmod(w.way.angle() - 1.1 - u.angle(), TAU)
				if w.t < .5: left += PI if left < PI else 0.0
				w.ride.append(e)
				e.set_meta("whirl", {"w": w, "a": u.angle(), "left": left, "rad": v.length()})
				_line_up(w)
		"earth":
			cut(e)
			# (1.3: earth always hits a third harder, and these are what it comes to)
			_hit(w, e, lerpf(d.mid, d.edge, clampf(v.length() / w.R, 0, 1)) / 1.3)
		"wind":
			_hit(w, e, d.hit)
			if _here(e):
				Combat.shove(e, u.x * d.throw, u.y * d.throw)
				Crash.fling(e, Crash.HARD)
		"steel":
			_hit(w, e, d.hit)
			var best := -1
			for i in w.spikes.size():
				if w.spikes[i].on == null and (best < 0 or absf(angle_difference(w.spikes[i].a, u.angle())) < absf(angle_difference(w.spikes[best].a, u.angle()))): best = i
			if best >= 0: w.spikes[best].on = e
		"plant":
			# (they walk again as soon as they are tied: only then are they rooted)
			var held: float = e.st.plant
			_hit(w, e, d.hit)
			if _here(e): e.st.plant = maxf(held, minf(e.st.plant, d.tie - w.t))
		"frost":
			_hit(w, e, d.hit)
			if not _here(e): return
			var till: float = w.t + d.shut + d.each * w.ice.size()
			w.ice.append({"e": e, "till": till, "from": w.t, "at": e.position, "r": e.r, "hit": false})
			if e.tier == "boss": e.mag.frost = maxf(e.mag.frost, 1.8)
			else:
				cut(e)
				Combat.freeze_e(e, secs(w, till))
		"sand": _hit(w, e, d.hit)
		"dark": Umbra.loom(w, e)


static func _go(w: Dictionary, was: float) -> void:
	var d: Dictionary = NovaData.KINDS[w.el]
	var now: float = w.t
	var at := func(s: float) -> bool: return was <= s and now > s
	match w.el:
		"water":
			if now < d.spin:
				var way := _way(_c(w))
				var turned: float = angle_difference(w.way.angle(), way.angle())
				w.way = way
				for e in w.ride:
					if _here(e) and e.has_meta("whirl"):
						var m: Dictionary = e.get_meta("whirl")
						m.left = maxf(0, m.left + turned)
			if at.call(d.spin):
				w.ride = _alive(w.ride)
				var far: float = clampf(_c(w).distance_to(Run.P.aim) if w.follow else INF, w.R * d.near, w.R * d.far)
				w.spot = _c(w) + w.way * far
				for i in w.ride.size():
					var e: Enemy = w.ride[i]
					var to: Vector2 = w.spot + (Vector2.from_angle(i * 2.4) * (e.r * .7 + 7) if w.ride.size() > 1 else Vector2.ZERO)
					# (just fast enough to be there when they meet)
					var k: float = 6.0 / (1 - exp(-6 * (d.crash - d.spin) / w.pace)) * (1.0 if e.tier == "normal" else MagicData.CONTROL[e.tier].moveTake)
					e.kx = (to.x - e.x) * k
					e.ky = (to.y - e.y) * k
					e.get_meta("whirl").gone = true
					Crash.fling(e, Crash.FAIR, w)
				for e in w.stay: _hit(w, e, d.clash)
			if at.call(d.crash):
				w.ride = _alive(w.ride)
				if not w.ride.is_empty():
					var mid := Vector2.ZERO
					for e in w.ride: mid += e.position / w.ride.size()
					w.spot = mid
					Sound.play("hit_water", mid)
					Run.shake = maxf(Run.shake, .14)
				for e in w.ride:
					e.remove_meta("whirl")
					e.kx *= .12
					e.ky *= .12
					_hit(w, e, d.clash)
		"earth":
			if at.call(d.fall):
				Sound.play("boom", _c(w))
				Run.shake = maxf(Run.shake, .26)
		"lightning":
			if at.call(d.blow):
				var on := _alive(w.met.filter(func(e): return is_instance_valid(e) and e.trouble == ""))
				w.on = on.map(func(e): return e.position)
				var share: float = minf(d.most, d.hit + d.more * (on.size() - 1))
				for e in on: _hit(w, e, share)
		"steel":
			if at.call(d.turn): _turn_back(w)
			for s in w.spikes:
				if s.to != null and was <= s.at and now > s.at:
					if s.has("share") and _here(s.to): _hit(w, s.to, s.share)
		"plant": _tie(w, was)
		"frost":
			for c in w.ice:
				if c.has("gone"): continue
				if _here(c.e): c.at = c.e.position
				if now >= c.till or c.hit or not _here(c.e): _break(w, c)
		"light": _beams(w, was)
		"dark":
			if at.call(d.claw):
				Sound.play("hit_dark", _c(w))
				for e in w.met.filter(func(q): return _here(q) and q.trouble == ""):
					_hit(w, e, d.hit)
					if _here(e): Umbra.darken(e, w.base, w.mods)
		"sand": pass


## (Light) Which way the first beam looks; the other, right behind you.
static func turned(w: Dictionary, t: float) -> float:
	var d: Dictionary = NovaData.KINDS.light
	return w.way.angle() + TAU * clampf((t - d.from) / d.turn, 0, 1)


## How far a beam gets that way: walls, trees and rocks cut it.
static func lit(from: Vector2, way: Vector2, far: float, storey: int) -> float:
	var at := 20.0
	while at < far:
		if Run.zone.blocks_magic(from + way * at, 4, storey): return at
		at += 12
	return far


## Has a beam gone over p between those two angles? 1 or 2: which of them; 0, neither.
static func _swept(c: Vector2, p: Vector2, r: float, a: float, b: float, far: float, storey: int) -> int:
	var v := p - c
	var L := v.length()
	if L > far + r: return 0
	if L < r + 8: return 1
	var half := asin(clampf((r + 7) / L, 0, 1))
	for i in 2:
		var x := fposmod(v.angle() - a - i * PI + half, TAU)
		if x > b - a + half * 2: continue
		return i + 1 if lit(c, v / L, L, storey) >= L - r - 4 else 0
	return 0


static func _beams(w: Dictionary, was: float) -> void:
	var d: Dictionary = NovaData.KINDS.light
	var c := _c(w)
	var far: float = w.R * d.far * (RuneData.TONGUES if w.seeks else 1.0)
	if w.t < d.from: return
	if was < d.from + d.turn:
		var a := turned(w, was)
		var b := turned(w, w.t)
		for e in Run.enemies_near(c.x, c.y, far):
			if e.trouble != "" or not _here(e): continue
			var n: Array = w.seen.get_or_add(e, [-9.0, -9.0])
			var i := _swept(c, e.position, e.r, a, b, far, w.storey)
			# (against you, one and the other all the same)
			if i > 0 and c.distance_to(e.position) < e.r + 8 and n[0] > 0: i = 2 if w.t - n[0] > d.turn / 2 else 0
			if i == 0 or n[i - 1] > 0: continue
			n[i - 1] = w.t
			w.met.append(e)
			w.get_or_add("glints", []).append([e, w.t, e.position])
			_hit(w, e, d.hit)
		for f in Run.FLAMES:
			if f.t < w.age - .05: continue      # (not those this very nova has lit)
			if w.small.any(func(q): return is_same(q.f, f)) or _swept(c, f.p, 6, a, b, far, w.storey) == 0: continue
			w.small.append({"f": f, "p": f.p, "t": w.t, "a": (f.p - c).angle(), "hit": []})
			w.life = maxf(w.life, w.t + d.turn + .25)
	for q in w.small:
		var x: float = w.t - q.t
		if x > d.turn: continue
		var a: float = q.a + TAU * maxf(0, x - (w.t - was)) / d.turn
		var b: float = q.a + TAU * x / d.turn
		for e in Run.enemies_near(q.p.x, q.p.y, d.small_far):
			if q.hit.has(e) or e.trouble != "" or not _here(e) or _swept(q.p, e.position, e.r, a, b, d.small_far, w.storey) == 0: continue
			q.hit.append(e)
			w.get_or_add("glints", []).append([e, w.t, e.position])
			Combat.hit_enemy(e, w.base * d.small, "light", w.mods, {"form": "nova", "from_nova": true, "again": true, "no_proc": true, "no_status": true})
	if was < d.from + d.turn and w.t >= d.from + d.turn and w.met.is_empty(): Flames.put(c + Vector2(0, 14), w.base, w.mods)


## In the whirlpool: one behind another, so that they come out of it together.
static func _line_up(w: Dictionary) -> void:
	var l: Array = _alive(w.ride)
	l.sort_custom(func(a, b): return a.get_meta("whirl").left < b.get_meta("whirl").left)
	for i in l.size(): l[i].get_meta("whirl").lag = i * minf(NovaData.KINDS.water.gap, 2.4 / l.size())


## The spikes that hit nobody turn round, each to whoever is nearest it, and share out what is left between them.
static func _turn_back(w: Dictionary) -> void:
	var d: Dictionary = NovaData.KINDS.steel
	var foes := Run.enemies_near(w.x, w.y, w.R * d.reach).filter(func(e): return e.trouble == "" and _here(e))
	if foes.is_empty(): return
	var free: Array = w.spikes.filter(func(s): return s.on == null)
	var many := {}
	for i in free.size():
		var s: Dictionary = free[i]
		var from: Vector2 = _c(w) + Vector2.from_angle(s.a) * w.R
		s.to = foes.reduce(func(a, b): return b if b.position.distance_to(from) < a.position.distance_to(from) else a)
		many[s.to] = many.get(s.to, 0) + 1
		s.at = d.home + .06 * many[s.to]
		# (one blow each, with all those that go for it)
		if many[s.to] == 2: s.share = 0.0
	for e in many:
		var l: Array = free.filter(func(s): return s.to == e)
		for s in l: s.erase("share")
		l[l.size() / 2].share = d.rest * l.size() / free.size()


## Who is tied to whom: those still standing, by where they are round the middle.
static func _tie(w: Dictionary, was: float) -> void:
	var d: Dictionary = NovaData.KINDS.plant
	if w.t < d.tie or w.t > d.hold:
		# (where each vine was when they let go, for whoever draws them)
		if not w.ring.is_empty(): w.torn = pairs(w).map(func(q): return [q[0].position, q[1].position, q[0].r, q[1].r] if _here(q[0]) and _here(q[1]) else [])
		w.ring = []
		return
	var l: Array = _alive(w.met.filter(func(e): return is_instance_valid(e) and e.trouble == ""))
	if l.size() == 1:
		if not w.alone: Combat.root_e(l[0], d.hold - w.t)
		w.alone = true
	if l.size() != w.ring.size():
		# (somebody has fallen, or it has just closed: whoever was on either side of them take each other's)
		var c := _c(w)
		l.sort_custom(func(a, b): return (a.position - c).angle() < (b.position - c).angle())
		w.ring = l
	for q in pairs(w):
		var a: Enemy = q[0]
		var b: Enemy = q[1]
		var key := _pair(a, b)
		if not w.rest.has(key): w.rest[key] = maxf(a.position.distance_to(b.position), a.r + b.r + 14)


## Each vine: from whom to whom. Two have one between them, and more than two close a ring.
static func pairs(w: Dictionary) -> Array:
	var n: int = w.ring.size()
	return range(n if n > 2 else maxi(0, n - 1)).map(func(i): return [w.ring[i], w.ring[(i + 1) % n]])


static func _pair(a: Enemy, b: Enemy) -> String: return "%d:%d" % [mini(a.get_instance_id(), b.get_instance_id()), maxi(a.get_instance_id(), b.get_instance_id())]


## A block of ice bursts: whoever was in it, and whoever is beside it, once from all the others.
static func _break(w: Dictionary, c: Dictionary) -> void:
	c.gone = w.t
	var d: Dictionary = NovaData.KINDS.frost
	var e = c.e
	w.bursts.append([c.at, w.t])
	Sound.play("hit_frost", c.at)
	w.life = maxf(w.life, w.t + .75)
	if _here(e):
		if e.tier != "boss": e.frozen = 0.0
		_hit(w, e, d.burst)
	for o in Run.enemies_near(c.at.x, c.at.y, d.near):
		if is_same(o, e) or o.trouble != "" or w.shards.has(o): continue
		w.shards.append(o)
		_hit(w, o, d.burst)


## (Combat) Something else of yours has struck it: its ice doesn't wait.
static func struck(e: Enemy, opts: Dictionary) -> void:
	if opts.has("from_nova") or not opts.has("form"): return
	for w in Run.NOVAS:
		if w.el != "frost": continue
		for c in w.ice: if is_same(c.e, e) and w.t > c.from + .12: c.hit = true


## What was flying at you when wind's edge reached it: turned aside. It hurts nobody any more, nor is it thrown back: that is a shield's business.
static func _sweep(w: Dictionary) -> void:
	var c := _c(w)
	var d: Dictionary = NovaData.KINDS.wind
	for p in Run.PR:
		if p.team != "enemy" or p.life <= 0 or p.has("swept") or c.distance_to(Vector2(p.x, p.y)) > w.r + p.r: continue
		var v: Vector2 = c.direction_to(Vector2(p.x, p.y)).rotated(d.turn) * maxf(260, Vector2(p.vx, p.vy).length())
		p.merge({"vx": v.x, "vy": v.y, "swept": true, "homing": false, "life": .55, "near": INF}, true)
		p.hit.append(Run.P)
		w.swept.append(p)
	for q in Run.WV:
		if q.team != "enemy" or q.has("swept") or c.distance_to(Vector2(q.x, q.y)) > w.r + 14: continue
		var u: Vector2 = c.direction_to(Vector2(q.x, q.y)).rotated(d.turn)
		q.merge({"dx": u.x, "dy": u.y, "swept": true, "dist": maxf(q.dist, q.max - 130)}, true)
		q.hit.append(Run.P)


# ---- how they move while it lasts

## (Creatures) Going round in the water nobody does anything else.
static func whirled(e: Enemy, dt: float, zone: Zone) -> bool:
	var m: Dictionary = e.get_meta("whirl")
	if not Run.NOVAS.any(func(w): return is_same(w, m.w)) or m.w.t > NovaData.KINDS.water.crash + .1:
		e.remove_meta("whirl")
		return false
	e.move(dt, Vector2.ZERO, zone)
	return true


## (Enemy.move) What a nova does to its walk: the whirlpool carries it, the vines pull at it.
static func underfoot(e: Enemy, walk: Vector2, dt: float) -> Vector2:
	if e.has_meta("whirl"):
		var m: Dictionary = e.get_meta("whirl")
		if m.has("gone"): return Vector2.ZERO
		var w: Dictionary = m.w
		var D: Dictionary = NovaData.KINDS.water
		var left: float = maxf(.02, (D.spin - w.t) / w.pace)
		var go: float = maxf(0, m.left - m.get("lag", 0.0))
		var step: float = go * minf(1, dt / left)
		m.a += step
		m.left -= step
		m.rad = move_toward(m.rad, w.R * D.ride, 190 * dt)
		var to: Vector2 = _c(w) + Vector2.from_angle(m.a) * m.rad
		# (caught on something, the current goes on without it for a moment)
		return ((to - e.position) / maxf(dt, .001)).limit_length(760) * (1.0 if e.tier == "normal" else .85)
	if e.tier == "boss": return walk
	for w in Run.NOVAS:
		if w.el != "plant" or w.ring.size() < 2: continue
		var i: int = w.ring.find(e)
		if i < 0: continue
		var most := Vector2.ZERO
		for j in [i - 1, i + 1]:
			if w.ring.size() == 2 and (j < 0 or j > 1): continue
			var o = w.ring[posmod(j, w.ring.size())]
			if not is_instance_valid(o): continue
			var v: Vector2 = o.position - e.position
			var over: float = v.length() - w.rest.get(_pair(e, o), INF)
			# (only the side that pulls hardest counts, and a master at the other end is an anchor)
			if over > 1 and over * NovaData.KINDS.plant.pull > most.length(): most = v.normalized() * minf(over * NovaData.KINDS.plant.pull * (1.6 if o.tier == "boss" else 1.0), 560)
		walk += most * (1.0 if e.tier == "normal" else MagicData.CONTROL[e.tier].moveTake)
	return walk


## (Enemy.move) The wall of sand: nobody goes through it, on their feet or thrown.
static func gate(e: Enemy, v: Vector2, dt: float) -> Vector2:
	var d: Dictionary = NovaData.KINDS.sand
	for w in Run.NOVAS:
		if w.el != "sand" or w.t < w.open or w.t > d.hold or w.has("broken") or not Storeys.reaches(maxi(0, w.storey), e): continue
		var c := _c(w)
		var from: Vector2 = e.position - c
		var far := from.length()
		var room: float = d.thick + e.r * .7
		if not w.side.has(e) or absf(far - w.R) > room + 40: w.side[e] = far < w.R
		var in_: bool = w.side[e]
		var next := (from + v * dt).length()
		if in_ and next < w.R - room or not in_ and next > w.R + room: continue
		if e.tier == "boss":
			# (nothing holds a master)
			w.broken = w.t
			w.life = minf(w.life, w.t + .5)
			_hit(w, e, d.wall)
			return v
		var u := from.normalized() if far > 1 else Vector2.RIGHT
		var back: float = -1.0 if in_ else 1.0
		if v.dot(u) * back < 0: v -= u * v.dot(u)
		v += u * back * 70
		var k := Vector2(e.kx, e.ky)
		if k.dot(u) * back < 0:
			k -= u * k.dot(u)
			e.kx = k.x
			e.ky = k.y
		if w.t - float(w.touch.get(e, -9.0)) > d.every:
			w.touch[e] = w.t
			w.marks.append([c + u * w.R, w.t])
			_hit(w, e, d.wall)
			Combat.shove(e, u.x * back * d.push, u.y * back * d.push, .3)
	return v

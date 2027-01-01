class_name Orbits
## Your orbits while you hold them, and what is left of them when you let go (v0.186, docs/orbitas.md, numbers in OrbitData, drawn by OrbitFX).
## Run.ORBITS holds them: {el, o (the middle: you, or where the Distance rune planted it), t, ended (when you let go, or -1), a (how far round it has gone), R (how far out it is
## now), k (how big and strong), got ({whom: when it was last hit}), marks (what is only to be seen), s (each element's own), ...}. Creatures' orbits are their own (Run.EO).
## What isn't a creature (a wedge, a wall of ice) is only touched, every so often, and nothing of the element's own happens there.

static var fruits := []      # (the plant's, on the ground: {p, t, storey, seed, eaten, trod})
static var healed := -9.0


static func K(el: String) -> Dictionary: return OrbitData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("orbit", n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func has_rune(w: Dictionary, r: String) -> bool: return w.mods.get("runes", []).has(r)


static func wipe() -> void:
	fruits = []
	healed = -9.0


## Is this slot the one you can keep up while you run?
static func sails(i: int) -> bool: return Save.d.slots[i].el == "wind" and Save.d.slots[i].form == "orbit"


## (Spells.hold_slot) A frame of holding it.
static func hold(ch: Dictionary, el: String, base: float, mods: Dictionary, to: Vector2, dt: float) -> void:
	var w: Dictionary = ch.get("orbit", {})
	if w.is_empty() or w.ended >= 0 or w.el != el or not Run.ORBITS.any(func(o): return is_same(o, w)):
		if not w.is_empty() and w.ended < 0: _let_go(w)
		if mods.get("runes", []).has("step"): _step(mods, to)
		w = _open(el, mods, ch.get("at"))
		ch.orbit = w
		Sound.play("cast", w.o)
	w.fresh = true
	w.base = base
	w.mods = mods
	w.tier = int(mods.get("tier", 0))
	w.aim = to
	_go(w, dt)
	HeldRunes.held(w, dt, w.o if w.trods.is_empty() or w.trods[-1].distance_to(w.o) > 34 or w.get("trod", 0.0) > 3 else null, MagicData.FORM_BASE.orbit.mana)
	if w.get("trod", 1.0) == 0.0: w.trods = [w.o]


## (Step) As you light it, beside whoever you aim at.
static func _step(mods: Dictionary, to: Vector2) -> void:
	var P := Run.P
	var on = null
	var best := RuneData.STEP_AIM
	for e: Enemy in Run.E:
		if not _here(e) or not Storeys.reaches(Storeys.yours_now(), e) or e.position.distance_to(P.position) > RuneData.STEP_ORBIT + e.r: continue
		var far: float = e.position.distance_to(to) - e.r
		if far < best and Channels._seen(P.position, e, Storeys.yours_now() if Storeys.on() else -1):
			best = far
			on = e
	Spells.step_by(mods, on)


## (Inversion) How much faster or slower it all goes; each blow does that much less or more.
static func flip(w: Dictionary) -> float: return w.mods.get("flip", 1.0)


static func _open(el: String, mods: Dictionary, at) -> Dictionary:
	var d := K(el)
	var a: float = (Run.P.aim - Run.P.position).angle()
	var w := {"el": el, "o": at if at != null else Run.P.position, "at": at, "t": 0.0, "ended": -1.0, "a": a, "R": d.r, "k": 1.0, "got": {}, "marks": [], "base": 0.0, "mods": mods, "aim": Run.P.aim,
		"tier": 0, "seed": randi() % 1000, "storey": Storeys.yours_now() if Storeys.on() else -1, "fresh": true, "trods": [], "still": 0.0, "inner": 0.0, "s": {}, "seek": mods.get("runes", []).has("seeking")}
	var more := 1 if M("Satellite") else 0
	var twice: int = 2 if mods.get("runes", []).has("gemini") and not el in OrbitData.OUTSIDE else 1
	match el:
		"fire": w.s = {"balls": range(d.from + more).map(func(i): return {"off": i * TAU / (d.from + more), "t": 0.0, "gone": -1.0}), "quiet": 0.0, "added": 0.0}
		"earth": w.s = {"n": (1 + more) * twice, "shape": randi() % 3}
		"wind": w.s = {"fast": 0.0, "path": []}
		"lightning": w.s = {"sparks": range((d.sparks + more) * twice).map(func(i): return {"i": i, "is": "home", "t": -.15 - .19 * (i % 5), "on": null, "from": w.o, "p": w.o, "seed": randi() % 1000})}
		"steel": w.s = {"swords": [], "next": .05, "fly": []}
		"plant": w.s = {"fruit": -9.0}
		"frost": w.s = {"balls": range((d.balls + more) * twice).map(func(i): return {"off": i * TAU / ((d.balls + more) * twice), "fat": 0.0, "born": 0.0, "last": -9.0})}
		"steam": w.s = {"arms": d.arms * twice}
		"light": w.s = {"flames": range(d.from + more).map(func(i): return {"off": i * TAU / (d.from + more), "t": 0.0, "seed": randi() % 1000}), "coming": [], "tug": -9.0}
		"dark": w.s = {"shades": range(twice).map(func(i): return {"off": i * TAU / twice, "p": w.o, "look": a, "claw": -9.0, "hand": 1, "on": w.o, "n": 0, "met": null, "pays": 0, "away": 0.0})}
	Run.ORBITS.append(w)
	return w


static func update(dt: float) -> void:
	Run.orbs = []
	for w in Run.ORBITS:
		if w.ended < 0:
			if not w.fresh: _let_go(w)
			w.fresh = false
		if w.ended >= 0:
			w.t += dt
			_after(w, dt)
		w.marks = w.marks.filter(func(m): return Run.time - m.t < m.life)
	Run.ORBITS = Run.ORBITS.filter(func(w): return w.ended < 0 or w.t - w.ended < w.gone)
	_fruits(dt)


# ---------- what they all share

## The rings it has: [how much farther out, which way it turns].
static func rings(w: Dictionary) -> Array: return [[1.0, 1], [OrbitData.OUTER, -1]] if has_rune(w, "gemini") and w.el in OrbitData.OUTSIDE else [[1.0, 1]]
static func turn(w: Dictionary) -> float: return (1.4 if M("Swift orbit") else 1.0) * (1 + w.mods.speed)
static func big(w: Dictionary) -> float: return (1 + w.mods.area * .5) * (1.41 if M("Planetary") else 1.0)
static func _strong(w: Dictionary) -> float:
	var k := (1.3 if M("Heavy orbit") else 1.0) * (2.0 if M("Planetary") else 1.0) * (RuneData.TWIN_K if has_rune(w, "gemini") else 1.0)
	if M("Satellite") and w.el in ["water", "wind", "plant", "sand", "steam", "dark"]: k *= OrbitData.SATELLITE
	if has_rune(w, "gemini") and w.el == "sand": k *= 2      # (twice the sand, in the same circle)
	return k / flip(w)


## Where everything that can be counted is: [[where, how big, which ring], ...].
static func spots(w: Dictionary) -> Array:
	var out := []
	var d := K(w.el)
	var g := rings(w)
	for i in g.size():
		var R: float = w.R * g[i][0]
		var s: int = g[i][1]
		var put := func(a: float, r: float) -> void: out.append([w.o + _dir(s * a) * R, r * big(w), i])
		match w.el:
			"fire": for b in w.s.balls:
				if b.gone >= 0: continue
				if w.seek and i == 0: out.append([w.o + b.get("x", Vector2.ZERO), d.size * big(w), 0, b.has("on")])
				else: put.call(w.a + b.get("off2", b.off), d.size)
			"earth": for j in w.s.n:
				if w.s.has("th"): out.append([w.o + _dir(w.s.th[j]) * OrbitSeeker.sling(w, w.s.th[j]), d.size * big(w), 0])
				else: put.call(w.a + j * TAU / w.s.n, d.size)
			"plant": for j in d.flowers:
				if i == 0 and w.s.get("go", {}).get("i", -1) == j: out.append([OrbitSeeker.bloom(w).tip, d.size * big(w), 0, true])
				else: put.call(w.a + j * TAU / d.flowers, d.size)
			"steel": for b in w.s.swords:
				if i == 0 and b.has("stab"): out.append([OrbitSeeker.sword(w, b)[0], d.size * big(w), 0, true])
				else: put.call(w.a + b.off, d.size)
			"frost": for b in w.s.balls: put.call(w.a + b.off, lerpf(d.size[0], d.size[1], b.fat))
			"light": for b in w.s.flames:
				if i == 0 and b.has("round"): out.append([OrbitSeeker.flame(w, b), d.size * big(w), 0, true])
				else: put.call(w.a + b.off, d.size)
			"lightning": for b in w.s.sparks: out.append([b.p, d.size * big(w), 0])
			"dark": for b in w.s.shades: out.append([b.p, d.size * big(w), 0])
			"steam" when w.seek: for q in OrbitSeeker.puffs(w, 5): out.append([q[0], q[1], 0])
			"steam": for j in w.s.arms: for r: float in [1.2, 2.4, 3.5]: if r * OrbitData.SQ < w.R: out.append([arm(w, j, r * OrbitData.SQ), puff(w, r * OrbitData.SQ), 0])
			_: for j in 3: put.call(w.a + j * TAU / 3, d.size)
	return out


## Does it touch it, from close to you out to there?
static func _touch(w: Dictionary, e: Enemy, p: Vector2, r: float) -> bool:
	var v: Vector2 = p - w.o
	var in_: Vector2 = w.o + v.normalized() * minf(OrbitData.INNER, v.length()) if v.length() < K(w.el).r * 1.3 else p - v.normalized() * r
	return (Hits.touch(e, p.x, p.y, r) or Hits.along(e, in_.x, in_.y, p.x, p.y, r) >= 0) and Channels._seen(w.o, e, w.storey)


## All that are there to be hurt.
static func _them(w: Dictionary, far: float) -> Array:
	return Run.E.filter(func(e): return _here(e) and Storeys.reaches(Storeys.yours_now(), e) and e.position.distance_to(w.o) < far + e.r + 60)


## One blow, if it has had none (of this ring) for `every`. Did it land?
static func _blow(w: Dictionary, e: Enemy, share: float, every: float, ring := 0, opts := {}) -> bool:
	var had: Dictionary = w.got.get_or_add(ring, {})
	if w.t - had.get(e, -9.0) < every: return false
	had[e] = w.t
	var o := {"form": "orbit", "no_proc": Run.rand() > every / .4}
	if w.el in ["plant", "sand"]: o.no_status = true      # (their own would root them, or slow them twice)
	o.merge(opts, true)
	Combat.hit_enemy(e, w.base * OrbitData.HIT * share * _strong(w), w.el, w.mods, o)
	return true


static func _shove(e: Enemy, v: Vector2, weight := 1.0) -> void: Combat.shove(e, v.x, v.y, weight)


static func _go(w: Dictionary, dt: float) -> void:
	var d := K(w.el)
	w.t += dt
	if w.at == null: w.o = Run.P.position
	var far: float = (1.3 if M("Wide orbit") else 1.0) * (1 + w.mods.range)
	w.R = d.r * far
	if not w.el in ["wind", "dark"]: w.a += d.turn * turn(w) * dt
	if w.seek: OrbitSeeker.go(w, d, dt)
	else: match w.el:
		"fire": _fire(w, d, dt)
		"water": _water(w, d, dt)
		"earth": _earth(w, d, dt)
		"wind": _wind(w, d, dt)
		"lightning": _lightning(w, d, dt)
		"steel": _steel(w, d, dt)
		"plant": _plant(w, d)
		"frost": _frost(w, d, dt)
		"sand": _sand(w, d)
		"steam": _steam(w, d)
		"light": _light(w, d, dt)
		"dark": _dark(w, d, dt)
	if M("Twin rings"): _within(w, dt)
	if M("Gravity"):
		for e in _them(w, w.R + 80): if w.el != "water" or not rising(w): _shove(e, e.position.direction_to(w.o) * minf(1, e.position.distance_to(w.o) / 60) * 900 * dt, dt)
	if M("Shield"): _stops(w)
	# what isn't a creature
	w.still -= dt
	if w.still <= 0 and not w.el in MagicData.LATE:
		w.still = .4 / (1 + w.mods.cdr)
		for e: Enemy in Run.E:
			if e.trouble == "" or e.hp <= 0 or not Storeys.reaches(Storeys.yours_now(), e): continue
			var p: Vector2 = w.o + w.o.direction_to(e.position) * w.R
			if Hits.along(e, w.o.x, w.o.y, p.x, p.y, 12) >= 0: Combat.hit_enemy(e, w.base * _strong(w), w.el, w.mods, {"form": "orbit", "at": p})


## Twin rings: three plain orbs closer in, the other way.
static func _within(w: Dictionary, dt: float) -> void:
	w.inner -= dt * 3 * turn(w)
	var R: float = minf(w.R, 1.7 * OrbitData.SQ) * .55
	for i in 3:
		var p: Vector2 = w.o + _dir(w.inner + i * TAU / 3) * R
		Run.orbs.append({"x": p.x, "y": p.y, "r": 8.0 * big(w), "el": w.el, "tier": w.tier})
		for e in _them(w, R): if Hits.touch(e, p.x, p.y, 8 * big(w)): _blow(w, e, .3, .4 / flip(w), 9)


## The Shield milestone: what they throw is lost on what goes round.
static func _stops(w: Dictionary) -> void:
	var all := spots(w)
	for q in Run.PR:
		if q.team != "enemy" or q.life <= 0: continue
		for s in all:
			if s[0].distance_to(Vector2(q.x, q.y)) > s[1] + q.r + 4: continue
			q.life = 0.0
			q.hit.append(Run.P)
			Run.ring(q.x, q.y, 14, Color(MagicData.ELEMENTS[w.el].c), .2)
			break


## Those that make room for one another as they go round.
static func _room(all: Array, dt: float) -> void:
	var n := all.size()
	if n < 2: return
	var was := all.map(func(b): return b.off)
	for i in n:
		var next: float = was[(i + 1) % n] + (TAU if i == n - 1 else 0.0)
		var last: float = was[i - 1] - (TAU if i == 0 else 0.0)
		all[i].off += 5.0 * ((next - was[i]) - (was[i] - last)) / 2 * dt


# ---------- fire

static func _fire(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var on: Array = s.balls.filter(func(b): return b.gone < 0)
	var n := on.size()
	var more := 1 if M("Satellite") else 0
	var passes: float = d.turn * turn(w) / TAU
	var share: float = lerpf(d.dmg[0] / (d.from * d.turn), d.dmg[1] / (d.most * d.turn), clampf((n - d.from) / float(d.most - d.from), 0, 1)) * TAU
	var struck = null
	var them := _them(w, w.R * OrbitData.OUTER)
	for q in spots(w):
		for e in them:
			if _touch(w, e, q[0], q[1]) and _blow(w, e, share, .95 / (n * passes), q[2]):
				struck = q[0]
				w.marks.append({"k": "hit", "p": Hits.struck(e, q[0]), "t": Run.time, "life": .28, "seed": randi() % 1000})
	s.quiet = 0.0 if struck != null else s.quiet + dt
	if struck != null and n < d.most + more and w.t - s.added > .1:
		# (a new one behind the one that struck, small)
		s.added = w.t
		var at := 0
		for i in s.balls.size(): if absf(angle_difference(w.a + s.balls[i].off, (struck - w.o).angle())) < absf(angle_difference(w.a + s.balls[at].off, (struck - w.o).angle())): at = i
		s.balls.insert(at, {"off": s.balls[at].off - .12, "t": w.t, "gone": -1.0})
	if s.quiet >= d.loses / flip(w) and n > d.from + more:
		s.quiet -= d.loses / flip(w)
		var least = on[0]
		for b in on: if b.t > least.t: least = b
		least.gone = w.t
	s.balls = s.balls.filter(func(b): return b.gone < 0 or w.t - b.gone < .3)
	_room(s.balls, dt)


# ---------- water

static func rising(w: Dictionary) -> bool: return fposmod((w.t if w.ended < 0 else w.ended) * turn(w), K("water").tide * 2) < K("water").tide

static func _water(w: Dictionary, d: Dictionary, dt: float) -> void:
	w.R += -d.sway * cos(PI * w.t * turn(w) / d.tide) * w.R / d.r
	var way := 1.0 if rising(w) else -1.0
	# (hardest half way, still as it turns)
	var pull := absf(sin(PI * w.t * turn(w) / d.tide))
	for g in rings(w).size():
		var R: float = w.R * rings(w)[g][0]
		for e in _them(w, R):
			var u: Vector2 = w.o.direction_to(e.position)
			var a: Vector2 = w.o + u * (R - d.size * big(w))
			var b: Vector2 = w.o + u * (R + d.size * big(w))
			if Hits.along(e, a.x, a.y, b.x, b.y, 3) < 0 or not Channels._seen(w.o, e, w.storey): continue
			if _blow(w, e, d.dmg[0] * d.every, d.every / turn(w), g): w.marks.append({"k": "hit", "p": e.position, "t": Run.time, "life": .3, "seed": randi() % 1000, "r": e.r})
			# (never quite on top of you)
			if way > 0 or e.position.distance_to(w.o) > e.r + 34: _shove(e, u * way * d.push * pull * dt * turn(w), dt)


# ---------- earth

## What rolls round you: how each has turned over so far, and the trail it leaves where it has been: {b (Basis), trail [[where, when, how wide], ...]}.
static func _rolls(w: Dictionary, all: Array, dt: float, long: float) -> void:
	var L: Array = w.s.get_or_add("rolls", [])
	while L.size() < all.size(): L.append({"b": Basis(), "trail": [], "p": all[L.size()][0]})
	for i in all.size():
		var b: Dictionary = L[i]
		var p: Vector2 = all[i][0]
		var v: Vector2 = p - b.p
		b.p = p
		if dt > 0 and v.length() > .01: b.b = (Basis(Vector3(-v.y, v.x, 0).normalized(), v.length() / maxf(all[i][1], 6)) * b.b).orthonormalized()
		if w.t > .2 and (b.trail.is_empty() or b.trail[-1][0].distance_to(p) > 9): b.trail.append([p, Run.time, all[i][1]])
		while not b.trail.is_empty() and Run.time - b.trail[0][1] > long: b.trail.pop_front()


static func _earth(w: Dictionary, d: Dictionary, dt: float) -> void:
	_rolls(w, spots(w), dt, 1.35 / turn(w))
	var them := _them(w, w.R)
	for q in spots(w):
		for e in them:
			if not _touch(w, e, q[0], q[1]) or not _blow(w, e, d.dmg[0] / 1.3, d.again / turn(w) / w.s.n): continue
			var u: Vector2 = w.o.direction_to(q[0])
			_shove(e, (w.o.direction_to(e.position) + u.orthogonal() * -.45).normalized() * d.throw)
			if e.tier != "boss": Crash.fling(e, Crash.FAIR)
			Novas.cut(e)
			w.marks.append({"k": "hit", "p": Hits.struck(e, q[0]), "t": Run.time, "life": .5, "seed": randi() % 1000})
			Run.shake = maxf(Run.shake, .14)


# ---------- wind

static func _wind(w: Dictionary, d: Dictionary, dt: float) -> void:
	var fast := clampf((Run.P.velocity.length() - 15) / (Player.WALK * 1.4 - 15), 0, 1)
	w.s.fast = move_toward(w.s.fast, fast, dt * 3.5)
	# (where you have been: the air you leave behind)
	w.s.path.append([Run.P.position, Run.time])
	while Run.time - w.s.path[0][1] > .55: w.s.path.pop_front()
	w.a += lerpf(d.turn[0], d.turn[1], w.s.fast) * turn(w) * dt
	for g in rings(w).size():
		var R: float = w.R * rings(w)[g][0]
		for e in _them(w, R):
			var u: Vector2 = w.o.direction_to(e.position)
			if not _touch(w, e, w.o + u * R, d.size * big(w)): continue
			if _blow(w, e, lerpf(d.dmg[0], d.dmg[1], w.s.fast) * d.every, d.every / turn(w), g):
				_shove(e, (u + u.orthogonal() * .5 * rings(w)[g][1]).normalized() * d.push * (.55 + .45 * w.s.fast))
				w.marks.append({"k": "hit", "p": e.position, "t": Run.time, "life": .35, "seed": randi() % 1000, "r": e.r})


# ---------- lightning

## Where a spark is when it has nowhere to go: each at its own pace.
static func home(w: Dictionary, b: Dictionary) -> Vector2:
	var n: int = w.s.sparks.size()
	var t: float = w.t
	return w.o + _dir(w.a + b.i * TAU / n + .35 * sin(t * (2.1 + .3 * b.i) + b.i * 2)) * w.R * (1 + .21 * sin(t * (3.3 + .41 * b.i) + b.i * 1.7))


static func _lightning(w: Dictionary, d: Dictionary, dt: float) -> void:
	var pace := turn(w)
	var reach: float = OrbitSeeker.reach(w) if w.seek else d.reach * w.R / d.r
	for b in w.s.sparks:
		b.t += dt * pace
		var at := home(w, b)
		match b.is:
			"home":
				b.p = at
				if b.t < d.rests: continue
				var on = null
				var bd := INF
				for e in _them(w, reach):
					# (whoever hasn't noticed you is left alone)
					if not e.aggro or w.o.distance_to(e.position) - e.r > reach or not Channels._seen(w.o, e, w.storey): continue
					var score: float = w.got.get(0, {}).get(e, -9.0) * 100 + b.p.distance_to(e.position) * .01
					if score < bd:
						bd = score
						on = e
				if on == null: continue
				# (as soon as it is chosen the next one looks elsewhere)
				w.got.get_or_add(0, {})[on] = w.t
				b.merge({"is": "out", "t": 0.0, "on": on, "from": b.p, "start": b.p, "seed": randi() % 1000, "share": 1.0}, true)
				if w.seek:      # (three at most, one after another: what it does is shared out, and it is longer away)
					var n := clampi(OrbitSeeker.foes(w).size(), 1, 3)
					b.merge({"left": n - 1, "been": [on], "share": (.83 + .17 * n) / n}, true)
			"out":
				if is_instance_valid(b.on): b.to = b.on.position
				b.p = b.from.lerp(b.get("to", b.from), clampf(b.t / d.out, 0, 1))
				if b.t < d.out: continue
				b.is = "stays"
				b.t = 0.0
				if _here(b.on):
					_blow(w, b.on, d.dmg[0] / d.sparks * b.share, 0.0, 1 + b.i)
					w.marks.append({"k": "hit", "p": b.to, "t": Run.time, "life": .25, "seed": b.seed, "r": b.on.r})
			"stays":
				if is_instance_valid(b.on): b.to = b.on.position
				b.p = b.to + b.to.direction_to(at) * 6
				if b.t >= d.stays and b.get("left", 0) > 0:
					var L := OrbitSeeker.foes(w).filter(func(e): return not e in b.been)
					b.left = b.left - 1 if not L.is_empty() else 0
					if not L.is_empty():
						L.sort_custom(func(m, n): return b.p.distance_squared_to(m.position) < b.p.distance_squared_to(n.position))
						b.get_or_add("bolts", []).append([b.from, b.p, Run.time, b.seed])
						b.been.append(L[0])
						w.got.get_or_add(0, {})[L[0]] = w.t
						b.merge({"is": "out", "t": 0.0, "on": L[0], "from": b.p, "start": b.p, "seed": randi() % 1000}, true)
						continue
				if b.t >= d.stays:
					b.is = "back"
					b.t = 0.0
					b.from = b.p
			"back":
				var q := smoothstep(0, 1, clampf(b.t / d.back, 0, 1))
				b.p = b.from.lerp(at, q) + (at - b.from).orthogonal() * .28 * sin(q * PI) * (1 if b.i % 2 else -1)
				if b.t >= d.back:
					b.is = "home"
					b.t = 0.0


# ---------- steel

static func _steel(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var most: int = d.most + (1 if M("Satellite") else 0)
	s.next -= dt * (1 + w.mods.cdr)
	if s.next <= 0 and s.swords.size() < most:
		s.next += d.every / flip(w)
		var i: int = s.swords.size()
		# (one across from the last)
		s.swords.append({"off": ([0, 4, 2, 6, 1, 5, 3, 7][i] if most == 8 else i * 4 % 9) * TAU / most, "t": w.t})
		Sound.play("hit_steel", w.o, -9, 1.5)
	s.next = maxf(s.next, 0)
	var n: int = maxi(3, s.swords.size())
	var passes: float = d.turn * turn(w) / TAU
	var them := _them(w, w.R * OrbitData.OUTER)
	for q in spots(w):
		if q.size() < 4: for e in them: if _touch(w, e, q[0], q[1]) and _blow(w, e, d.dmg[0] / (n * d.turn / TAU), .95 / (n * passes), q[2]): w.marks.append({"k": "hit", "p": Hits.struck(e, q[0]), "t": Run.time, "life": .25, "seed": randi() % 1000})


## They all go to where you aim, side by side.
static func _loose(w: Dictionary, d: Dictionary) -> void:
	var all := spots(w)
	if all.is_empty() or w.seek and OrbitSeeker.loose(w, d): return
	var v: Vector2 = w.aim - w.o
	var to: Vector2 = w.o + v.normalized() * clampf(v.length(), 1.6 * OrbitData.SQ, d.far)
	var side := v.normalized().orthogonal()
	# (each to the place on its own side, so that they don't cross)
	all.sort_custom(func(a, b): return (a[0] - w.o).dot(side) < (b[0] - w.o).dot(side))
	for i in all.size():
		var on: Vector2 = to + side * ((i - (all.size() - 1) / 2.0) * 7.0 + (OrbFX.rnd(w.seed + i) - .5) * 5) + v.normalized() * (OrbFX.rnd(w.seed * 3 + i) - .5) * 34
		w.s.fly.append({"p": all[i][0], "to": on, "way": all[i][0].direction_to(on), "from": (all[i][0] - w.o).angle() + PI / 2 * (1 if all[i][2] == 0 else -1), "t": -.02 * (i % 4), "stuck": -1.0, "seed": randi() % 1000})
	w.gone = d.far * 1.5 / d.flies + d.stuck + .6
	if all.size() >= d.claps and not w.has("echo"): Channels._clap({"el": "steel"})
	Sound.play("hit_steel", w.o, 0, 1.2)


static func _flying(w: Dictionary, d: Dictionary, dt: float) -> void:
	for b in w.s.fly:
		b.t += dt
		if b.stuck >= 0 or b.t < .16: continue
		var goal = b.get("goal")
		if goal != null and is_instance_valid(goal) and _here(goal): b.to = goal.position
		if goal != null: b.way = b.p.direction_to(b.to) if b.p.distance_to(b.to) > 4 else b.way
		var step: float = minf(d.flies * dt, b.p.distance_to(b.to))
		var next: Vector2 = b.p + b.way * step
		var tip: Vector2 = next + b.way * 18
		var on = null
		for e in _them(w, 700):
			if Hits.along(e, b.p.x, b.p.y, tip.x, tip.y, 6) >= 0 and (on == null or b.p.distance_squared_to(e.position) < b.p.distance_squared_to(on.position)): on = e
		if on != null:
			Combat.hit_enemy(on, w.base * OrbitData.HIT * d.dmg[1] * _strong(w) * flip(w) * (1.5 if M("Fling") else 1.0), "steel", w.mods, {"form": "orbit"})
			w.marks.append({"k": "hit", "p": Hits.struck(on, b.p), "t": Run.time, "life": .25, "seed": b.seed})
			# (through it, and into the ground just behind)
			next = on.position + b.way * (on.r + 7) + b.way.orthogonal() * (OrbFX.rnd(b.seed) - .5) * on.r * 1.8
			if goal != null: next = on.position + b.way.rotated([1.0, -1.0, .1, 1.9, -1.9][b.nth % 5]) * (on.r + 11)      # (round him, none on top of another)
		var wall: bool = Run.zone.blocks_magic(next, 4, w.storey)
		if wall: MagicMarks.hit("steel", next, b.way, .7)
		b.p = next if not wall else b.p
		if on != null or wall or step < d.flies * dt * .99:
			b.stuck = w.t
			Sound.play("hit_steel", b.p, -8, 1.3)


## The blades of yours that are stuck in the ground: metal, for lightning.
static func blades() -> Array:
	var out := []
	for w in Run.ORBITS: if w.el == "steel" and w.ended >= 0: for b in w.s.fly: if b.stuck >= 0 and w.t - b.stuck < K("steel").stuck: out.append(b.p)
	return out


# ---------- plant

static func _plant(w: Dictionary, d: Dictionary) -> void:
	var passes: float = d.flowers * d.turn / TAU
	var them := _them(w, w.R * OrbitData.OUTER)
	for q in spots(w):
		if q.size() > 3: continue
		for e in them:
			if not _touch(w, e, q[0], q[1]) or not _blow(w, e, d.dmg[0] / passes, .95 / passes / turn(w), q[2]): continue
			var on := Hits.struck(e, q[0])
			w.marks.append({"k": "hit", "p": on, "t": Run.time, "life": .6, "seed": randi() % 1000})
			if w.t - w.s.fruit < d.fruit: continue
			w.s.fruit = w.t
			# (beside whoever it struck, not under their feet)
			var u: Vector2 = w.o.direction_to(e.position)
			var at: Vector2 = e.position + u.orthogonal() * (e.r + 19)
			if Run.zone.bad_step(at, 6, maxi(0, w.storey)): at = e.position - u.orthogonal() * (e.r + 19)
			if Run.zone.bad_step(at, 6, maxi(0, w.storey)): at = w.o + u * 30
			fruits.append({"p": at, "from": on, "t": 0.0, "storey": w.storey, "seed": randi() % 1000, "eaten": -1.0, "trod": -1.0})


static func _fruits(dt: float) -> void:
	var d := K("plant")
	for f in fruits:
		f.t += dt
		if f.eaten >= 0 or f.trod >= 0 or f.t < .3: continue
		if Run.P.hp > 0 and Run.P.position.distance_to(f.p) < Run.P.r + 13 and (f.storey < 0 or f.storey == Storeys.yours_now()):
			f.eaten = f.t
			healed = Run.time
			Run.P.hp = minf(Run.P.max, Run.P.hp + Run.P.max * d.heals)
			var gain := "+%d" % maxi(1, roundi(Run.P.max * d.heals))
			Run.txt(Run.P.x, Run.P.y - 26, gain, Color("#c9ea7a"))
		elif f.t > .5:
			for e in Run.E: if _here(e) and e.position.distance_to(f.p) < e.r + 2:
				f.trod = f.t
				break
	fruits = fruits.filter(func(f): return f.t < d.lasts and (f.eaten < 0 or f.t - f.eaten < .1) and (f.trod < 0 or f.t - f.trod < .7))


# ---------- frost

static func _frost(w: Dictionary, d: Dictionary, dt: float) -> void:
	var them := _them(w, w.R + 30)
	_rolls(w, spots(w), dt, .8)
	for b in w.s.balls:
		b.fat = minf(1, b.fat + dt / d.fat * turn(w))
		var p: Vector2 = w.o + _dir(w.a + b.off) * w.R
		var r: float = lerpf(d.size[0], d.size[1], b.fat) * big(w)
		for e in them:
			if w.t - b.last < .12 or not _touch(w, e, p, r) or not _blow(w, e, lerpf(d.dmg[0], d.dmg[1], b.fat), d.again): continue
			var full: bool = b.fat >= .99
			if full and _here(e): Combat.freeze_e(e, d.freezes)
			w.marks.append({"k": "burst", "p": p, "t": Run.time, "life": .5, "seed": randi() % 1000, "r": r, "full": full})
			b.fat = 0.0
			b.last = w.t
			b.born = w.t
			break


# ---------- sand

static func circle(w: Dictionary) -> float: return w.R * (1 - pow(1 - clampf(w.t * flip(w) / K("sand").opens, 0, 1), 2)) if w.ended < 0 else 0.0

static func _sand(w: Dictionary, d: Dictionary) -> void:
	var R := circle(w)
	for e in _them(w, R):
		if e.position.distance_to(w.o) < R + e.r * .5 and Channels._seen(w.o, e, w.storey): _blow(w, e, d.dmg[0] * d.every, d.every / turn(w))


## How fast time goes there for them (Creatures.update: their steps, what they are about to do; Spells: what they have thrown).
static func clock(p: Vector2, by = null) -> float:
	for w in Run.ORBITS:
		if w.el != "sand" or w.ended >= 0 or p.distance_to(w.o) > circle(w) and not (w.seek and w.s.has("far") and p.distance_to(w.s.far.p) < OrbitSeeker.second(w)): continue
		var strong: bool = by is Enemy and is_instance_valid(by) and by.tier != "normal"
		return 1 - K("sand").slow * (.5 if strong else 1.0)
	return 1.0


# ---------- steam

## Where arm `j` is, that far from the middle: what left it turning goes on straight out.
static func arm(w: Dictionary, j: int, r: float) -> Vector2:
	var d := K("steam")
	return w.o + _dir(w.a - d.turn * turn(w) * r / speed(w) + j * TAU / w.s.arms) * r
static func speed(w: Dictionary) -> float: return K("steam").goes * (w.R / K("steam").r) * turn(w)
static func puff(w: Dictionary, r: float) -> float: return (7 + 13 * minf(1, r / (3.2 * OrbitData.SQ))) * big(w)
static func front(w: Dictionary) -> float: return minf(w.R, 14 + w.t * speed(w))

static func _steam(w: Dictionary, d: Dictionary, from := 14.0) -> void:
	var F := front(w)
	var lap: float = TAU / (d.turn * turn(w) * d.arms)
	for e in _them(w, F):
		var r: float = w.o.distance_to(e.position)
		var share: float = lerpf(d.dmg[0], d.dmg[1], smoothstep(1.5, 3.0, r / OrbitData.SQ)) * TAU / (d.turn * d.arms)
		for j in w.s.arms:
			var got := false
			for x: float in [-.7, 0.0, .7]:
				var at := clampf(r + x * e.r, from, F)
				var p := arm(w, j, at)
				if Hits.touch(e, p.x, p.y, puff(w, at) * .85): got = true
			if got and Channels._seen(w.o, e, w.storey): _blow(w, e, share, lap * .6, j % maxi(1, w.s.arms / int(d.arms)))


# ---------- light

static func _light(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var P := Run.P
	var most: int = d.most + (1 if M("Satellite") else 0)
	for f in Run.FLAMES:
		if s.flames.size() + s.coming.size() >= most: break
		if f.big or f.t < .7 or f.t > f.life - .1 or f.storey != Flames._storey() or f.p.distance_to(w.o) > d.calls: continue
		s.coming.append({"from": f.p, "t": 0.0, "seed": f.seed})
		f.life = f.t
	for c in s.coming:
		c.t += dt
		if c.t < d.flies: continue
		# (it goes in where it arrives, and the others make room)
		var off := fposmod((c.from - w.o).angle() - w.a, TAU)
		var i := 0
		var base: float = s.flames[0].off
		off = base + fposmod(off - base, TAU)
		while i < s.flames.size() and s.flames[i].off < off: i += 1
		s.flames.insert(i, {"off": off, "t": w.t, "seed": c.seed})
		s.tug = w.t
	s.coming = s.coming.filter(func(c): return c.t < d.flies)
	_room(s.flames, dt)
	var n: int = s.flames.size()
	var passes: float = n * d.turn / TAU
	var share: float = (d.dmg[0] + d.dmg[1] * maxi(0, n - d.from)) / passes
	var them := _them(w, w.R * OrbitData.OUTER)
	for q in spots(w):
		if q.size() < 4: for e in them: if _touch(w, e, q[0], q[1]) and _blow(w, e, share, .95 / passes / turn(w), q[2]): w.marks.append({"k": "hit", "p": Hits.struck(e, q[0]), "t": Run.time, "life": .3, "seed": randi() % 1000})
	for b in [P] + Mates.list.filter(func(m): return m.kind == "person" and m.standing()):
		if b.hp > 0 and b.position.distance_to(w.o) < w.R + 20 and not Flames.near(b.position): Flames._heal(b, d.heals * dt)


## (Flames.lights) They light the dark as those on the ground do.
static func lights() -> Array:
	var out := []
	for w in Run.ORBITS:
		if w.el == "light" and w.ended < 0: out.append([w.o, w.o, LateData.SHINES[0] + 14 * w.s.flames.size(), .7 * minf(1, w.t / .25)])
	return out


# ---------- darkness

static func _dark(w: Dictionary, d: Dictionary, dt: float) -> void:
	var them := _them(w, w.R + 40 if not w.seek else OrbitSeeker.reach(w) + 60)
	var pace: float = d.turn * turn(w)
	# (your shadow and the shield's are one and the same: raise it, and it comes and stands before you)
	w.s.shades[0].away = move_toward(w.s.shades[0].away, 1.0 if Run.SHIELDS.any(ShieldFX.holds_shadow) else 0.0, dt / .14)
	for b in w.s.shades:
		# those within its reach: it lingers there, unless it has had enough of them and there are others
		var near := them.filter(func(e): return Hits.touch(e, b.p.x, b.p.y, d.size * big(w)) and Channels._seen(w.o, e, w.storey))
		if near.is_empty(): b.n = 0
		var busy: bool = b.get("out", 0.0) <= 0 and not near.is_empty() and (b.n < 3 or them.all(func(e): return e in near))
		b.off += pace * (d.waits if busy else 1.0) * dt
		b.p = w.o + _dir(w.a + b.off) * w.R
		if w.seek:
			if OrbitSeeker.stretch(w, b, dt):
				near = near.filter(func(e): return not is_same(e, b.prey))
				near.push_front(b.prey)
			elif b.out > 0: near = []
		var face: float = w.a + b.off + PI / 2
		if busy or b.get("out", 0.0) > .1 and not near.is_empty(): face = b.p.angle_to_point(near[0].position)
		b.look = lerp_angle(b.look, face, minf(1, dt * 11))
		if near.is_empty() or b.away > 0 or w.t - b.claw < d.every / turn(w): continue
		b.claw = w.t
		b.hand = -b.hand
		b.on = near[0].position
		b.n += 1
		b.pays += 1
		# (every other claw darkens theirs)
		for e in near: _blow(w, e, d.dmg[0] * d.every, 0.0, 1, {} if b.pays % 2 else {"again": true, "no_proc": true, "no_status": true})


## The shadow that goes round you, if there is one: the shield borrows it.
static func shadow() -> Dictionary:
	for w in Run.ORBITS: if w.el == "dark" and w.ended < 0 and not w.has("echo"): return w.s.shades[0]
	return {}


## (Spells.cast_slot) What you cast, your shadow casts from where it is, in its own darkness.
static func copy(form: String, el: String, base: float, mods: Dictionary, to: Vector2) -> void:
	if form == "shield": return
	for w in Run.ORBITS:
		if w.el != "dark" or w.ended >= 0 or w.has("echo"): continue
		var m := mods.duplicate()
		m.erase("at")
		m.merge({"runes": [], "slot": -1}, true)
		for b in w.s.shades:
			Run.after(OrbitData.SEEK.copies if w.seek else K("dark").copies, func():
				if w.ended >= 0: return
				var P := Run.P
				var was := P.position
				b.look = b.p.angle_to_point(to)
				b.claw = maxf(b.claw, w.t - K("dark").every * .6)
				b.cast = w.t
				w.marks.append({"k": "cast", "p": b.p, "t": Run.time, "life": .3, "seed": 1})
				# (every spell leaves from where you are: for this one, that is where it is)
				P.position = b.p
				Run.fx_ctx = {"tier": m.get("tier", 0), "el": "dark"}
				Spells._form(form, "dark" if form in LateData.FORMS else el, base * OrbitData.COPY * (RuneData.TWIN_K if w.s.shades.size() > 1 else 1.0), m, to.x, to.y)
				Run.fx_ctx = {}
				P.position = was)


# ---------- letting go

static func _let_go(w: Dictionary) -> void:
	var d := K(w.el)
	w.ended = w.t
	w.gone = d.after
	HeldRunes.let_go(w, "orbit")
	Run.fx_ctx = {"tier": w.tier, "el": w.el}
	if w.seek and w.el in ["frost", "steam", "wind", "light"]: w.gone = {"frost": 2.0, "steam": 1.25, "wind": .75, "light": .6}[w.el]
	match w.el:
		"steel": _loose(w, d)
		"light":
			for q in spots(w): if q[2] == 0: Flames.put(q[0], w.base, w.mods)
			for c in w.s.coming: Flames.put(c.from, w.base, w.mods)
	var P := Run.P
	if M("Fling") and w.el != "steel":
		var r := 8 * big(w)
		for q in spots(w).filter(func(q): return q[2] == 0).slice(0, 9):
			var u: Vector2 = w.o.direction_to(q[0])
			Run.PR.append(Spells.proj({"x": q[0].x, "y": q[0].y, "vx": u.x * 480, "vy": u.y * 480, "life": .8, "el": w.el, "form": "orbit", "dmg": w.base * 2.0, "r": r, "mods": w.mods, "pierce": 1, "child": true, "sr": 20.0}))
	if M("Collapse"):
		Run.ring(w.o.x, w.o.y, 220, "#b9a8ff", .3)
		for e in Run.enemies_near(w.o.x, w.o.y, 220): _shove(e, (w.o - e.position) * 4)
	Run.fx_ctx = {}


static func _after(w: Dictionary, dt: float) -> void:
	match w.el:
		"steel":
			Run.fx_ctx = {"tier": w.tier, "el": w.el}
			_flying(w, K("steel"), dt)
			Run.fx_ctx = {}
		"frost": OrbitSeeker.fly(w, K("frost"), dt)

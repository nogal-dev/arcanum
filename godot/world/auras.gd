class_name Auras
## Your auras while you hold them, and what is left of them when you let go (v0.215, docs/auras.md, numbers in AuraData, drawn by AuraFX).
## Run.AURAS holds them: {el, o (the middle: you, or where the Distance rune planted it, or wherever Seeking has taken it), at (planted there, or null), t, ended (when you let go, or -1),
## R (how far it reaches now), got ({whom: when}), marks (what is only to be seen), s (each element's own), of (Gemini's other one: whose it is), ...}.
## An aura goes with you, and running puts it out (GameWorld). Nothing in it is to be used by walking about inside it.

static var rhythm := 0.0      # (steam's: how long your other spells still come back twice as fast)


static func K(el: String) -> Dictionary: return AuraData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("aura", n)
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func has_rune(w: Dictionary, r: String) -> bool: return w.mods.get("runes", []).has(r)
static func live(w: Dictionary) -> bool: return Run.AURAS.any(func(o): return is_same(o, w))
## Are you holding one?
static func on() -> bool: return Run.AURAS.any(func(w): return w.ended < 0 and not w.has("echo"))
## How fast it does what it does in its own time (growing, rising, turning, beating, biting); the damage a second is the same but for the mastery.
static func pace(w: Dictionary) -> float: return w.mods.get("flip", 1.0) * (1 + w.mods.get("speed", 0.0)) * (AuraData.QUICK if M("Fast pulse") else 1.0)
## And how much less each of its blows does when they come at another pace.
static func evens(w: Dictionary) -> float: return 1.0 / w.mods.get("flip", 1.0)
static func wide(w: Dictionary) -> float: return (1 + w.mods.get("area", 0.0)) * (AuraData.WIDER if M("Wider aura") else 1.0)
static func strong(w: Dictionary) -> float: return (AuraData.POTENT if M("Potent") else 1.0) * (RuneData.TWIN_K if has_rune(w, "gemini") else 1.0)


static func wipe() -> void:
	rhythm = 0.0
	if Run == null: return
	for w in Run.AURAS: _free(w)


static func _free(w: Dictionary) -> void:
	for f in w.s.get("figures", []): if is_instance_valid(f.body): f.body.free()


## (Spells.hold_slot) A frame of holding it.
static func hold(ch: Dictionary, el: String, base: float, mods: Dictionary, to: Vector2, dt: float) -> void:
	var w: Dictionary = ch.get("aura", {})
	if w.is_empty() or w.ended >= 0 or w.el != el or not live(w):
		if not w.is_empty() and w.ended < 0: _let_go(w)
		if mods.get("runes", []).has("step"): Orbits._step(mods, to)
		w = _open(el, mods, ch.get("at"))
		ch.aura = w
		Sound.play("cast", w.o)
		if mods.get("runes", []).has("gemini"):
			var q := _open(el, mods, null)
			q.of = w
			q.b = (to - Run.P.position).angle()
			w.twin = q
			_follow(q, 0.0)
	for q in [w, w.get("twin")]:
		if q == null: continue
		q.merge({"fresh": true, "base": base, "mods": mods, "tier": int(mods.get("tier", 0)), "aim": to}, true)
		_go(q, dt)
	# (Trail: where you have been; standing still, one is enough for a while)
	HeldRunes.held(w, dt, w.o if w.trods.is_empty() or w.trods[-1].distance_to(w.o) > 34 or w.get("trod", 0.0) > 3 else null, MagicData.FORM_BASE.aura.mana * (AuraData.KINDS.dark.costs if el == "dark" else 1.0))
	if w.get("trod", 1.0) == 0.0: w.trods = [w.o]


static func _open(el: String, mods: Dictionary, at) -> Dictionary:
	var P := Run.P
	var w := {"el": el, "o": at if at != null else P.position, "at": at, "t": 0.0, "ended": -1.0, "R": 0.0, "got": {}, "marks": [], "base": 0.0, "mods": mods, "aim": P.aim, "tier": 0, "seed": randi() % 1000,
		"storey": Storeys.yours_now() if Storeys.on() else -1, "fresh": true, "trods": [], "still": 0.0, "well": 0.0, "seek": mods.get("runes", []).has("seeking"), "v": Vector2.ZERO, "s": {}}
	w.was = w.o
	match el:
		"fire": w.s = {"k": 0.0, "burnt": []}
		"water": w.s = {"fish": Leviathan.make(w)}
		"earth": w.s = {"stones": []}
		"wind": w.s = {"pins": {}, "turned": {}}
		"lightning": w.s = {"were": {}, "walked": {}, "sparks": [], "load": {}}
		"steel": w.s = {"to": []}
		"plant": w.s = {"in": {}, "caps": []}
		"frost": w.s = {"figures": []}
		"sand": w.s = {"in": [], "gain": 0.0}
		"steam": w.s = {"puffs": [], "next": .05, "held": 0.0}
		"light": w.s = {"next": .25, "beats": []}
		"dark": w.s = {"bites": [], "hungry": 0.0, "fed": 0.0, "next": {}}
	Run.AURAS.append(w)
	return w


static func update(dt: float) -> void:
	rhythm = maxf(0, rhythm - dt)
	for w in Run.AURAS:
		if w.ended < 0:
			if not w.fresh: _let_go(w)
			w.fresh = false
		if w.ended >= 0:
			w.t += dt
			_after(w, dt)
		w.marks = w.marks.filter(func(m): return Run.time - m.t < m.life)
	for w in Run.AURAS: if w.ended >= 0 and w.t - w.ended >= K(w.el).after: _free(w)
	Run.AURAS = Run.AURAS.filter(func(w): return w.ended < 0 or w.t - w.ended < K(w.el).after)
	AuraFX.ready_all()


## Where its middle goes: with you; where it was planted; round whoever is nearest (Seeking); or a little ahead of you (Gemini).
static func _follow(w: Dictionary, dt: float) -> void:
	var P := Run.P
	var home: Vector2 = w.at if w.at != null else P.position
	if w.has("of"):
		var aim: float = (w.aim - P.position).angle() if w.aim.distance_to(P.position) > 8 else w.b
		w.b = rotate_toward(w.b, aim, 2.6 * dt)
		home = (w.of.o if w.of.at != null else P.position) + _dir(w.b) * AuraData.TWIN_AWAY
	if w.seek:
		var best = null
		var bd := INF
		for e in Run.E:
			if not _here(e) or not Storeys.reaches(Storeys.yours_now(), e) or e.position.distance_to(home) > AuraData.SEEK + e.r: continue
			# (it stays with the one it has, unless another is clearly nearer)
			var d: float = e.position.distance_to(home) * (.75 if is_same(e, w.s.get("prey")) else 1.0)
			if d < bd:
				bd = d
				best = e
		w.s.prey = best
		var to: Vector2 = best.position if best != null else home
		w.o = w.o.move_toward(to, (AuraData.SEEK_V + (P.velocity.length() if best == null else 0.0)) * dt)
	else: w.o = home
	w.v = (w.o - w.was) / dt if dt > 0 else Vector2.ZERO
	w.was = w.o


## All there are to be hurt, as far as `far` from its middle.
static func them(w: Dictionary, far: float, sees := true) -> Array:
	return Run.E.filter(func(e): return _here(e) and Storeys.reaches(Storeys.yours_now(), e) and e.position.distance_to(w.o) < far + e.r * .6 and (not sees or Channels._seen(w.o, e, w.storey)))


static func _hit(w: Dictionary, e: Enemy, share: float, opts := {}) -> void:
	var o := {"form": "aura"}
	o.merge(opts, true)
	Combat.hit_enemy(e, w.base * AuraData.HIT * share * strong(w) / (1.3 if w.el == "earth" else 1.0), w.el, w.mods, o)


## What burns on and on: a quarter of a second of it at a time. Was it time?
static func _burns(w: Dictionary, e: Enemy, a_second: float, opts := {}) -> bool:
	var every: float = AuraData.EVERY * evens(w) / (1 + w.mods.get("cdr", 0.0))
	var last: float = w.got.get(e, -9.0)
	if w.t - last < every - .001: return false
	w.got[e] = last + every if w.t - last < every * 2 else w.t
	var o := {"no_proc": Run.rand() > AuraData.EVERY / .4}
	o.merge(opts, true)
	_hit(w, e, a_second * AuraData.EVERY * evens(w), o)
	return true


static func _go(w: Dictionary, dt: float) -> void:
	var d := K(w.el)
	w.t += dt
	_follow(w, dt)
	w.R = (AuraData.R if d.get("r") == null or d.r is Array else d.r) * wide(w) * (1 - pow(1 - clampf(w.t / AuraData.OPENS, 0, 1), 3))
	match w.el:
		"fire": _fire(w, d, dt)
		"water": _water(w, d, dt)
		"earth": _earth(w, d)
		"wind": _wind(w, d, dt)
		"lightning": _lightning(w, d, dt)
		"steel": _steel(w, d)
		"plant": _plant(w, d)
		"frost": _frost(w, d)
		"sand": _sand(w, d, dt)
		"steam": _steam(w, d, dt)
		"light": _light(w, d)
		"dark": _dark(w, d, dt)
	_masteries(w, dt)
	# what isn't a creature is only touched, every so often
	w.still -= dt
	if w.still > 0 or w.el in MagicData.LATE: return
	w.still = .4 / (1 + w.mods.get("cdr", 0.0))
	for e: Enemy in Run.E:
		if e.trouble == "" or e.hp <= 0 or not Storeys.reaches(Storeys.yours_now(), e) or not Hits.touch(e, w.o.x, w.o.y, w.R): continue
		Combat.hit_enemy(e, w.base * strong(w), w.el, w.mods, {"form": "aura", "at": w.o + w.o.direction_to(e.position) * minf(w.R, w.o.distance_to(e.position))})


static func _masteries(w: Dictionary, dt: float) -> void:
	var P := Run.P
	var out := M("Repel")
	var in_ := M("Gravity well")
	if out and in_:
		out = fposmod(w.t, 2.0) < 1
		in_ = not out
	if out or in_:
		for e in them(w, w.R):
			var u: Vector2 = w.o.direction_to(e.position)
			if in_ and e.position.distance_to(w.o) < e.r + 34: continue
			Combat.shove(e, u.x * AuraData.PUSH * dt * (1 if out else -1), u.y * AuraData.PUSH * dt * (1 if out else -1), dt)
	if w.has("of") or w.has("echo"): return
	if M("Mana well"): P.mana = minf(P.max_mana, P.mana + minf(AuraData.WELL, them(w, w.R).size()) * dt)
	if M("Sanctum") and P.hp > 0: P.hp = minf(P.max, P.hp + P.max * AuraData.SANCTUM * dt)


static func _mark(w: Dictionary, k: String, p: Vector2, life: float, more := {}) -> Dictionary:
	var m := {"k": k, "p": p, "t": Run.time, "life": life, "seed": randi() % 1000}
	m.merge(more, true)
	w.marks.append(m)
	return m


static func _let_go(w: Dictionary) -> void:
	w.ended = w.t
	w.shut = w.R
	if not w.has("of"): HeldRunes.let_go(w, "aura")
	Run.fx_ctx = {"tier": w.tier, "el": w.el}
	match w.el:
		"wind": _flung(w, K("wind"))
		"steam": if not w.has("of"): rhythm = maxf(rhythm, minf(K("steam").most, w.s.held * K("steam").lends))
		"frost": for f in w.s.figures: if f.gone < 0: f.gone = w.t + .05 * f.i
	if M("Release"):
		Run.ring(w.o.x, w.o.y, w.R * AuraData.RELEASE_R, Color(MagicData.ELEMENTS[w.el].c), .45)
		for e in them(w, w.R * AuraData.RELEASE_R): _hit(w, e, AuraData.RELEASE)
	Run.fx_ctx = {}


static func _after(w: Dictionary, _dt: float) -> void:
	match w.el:
		"earth": if not w.s.has("fell") and w.t - w.ended >= K("earth").drop: _fall(w, K("earth"))
		"frost": _keep(w, false)


# ---------- fire

static func _fire(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	# (a dodge doesn't count as walking)
	var walks: bool = w.v.length() > 22 and Run.P.iframes <= 0
	s.k = clampf(s.k + dt * (-1 / d.shrinks if walks else 1 / d.grows) * pace(w), 0, 1)
	w.R = lerpf(d.r[0], d.r[1], s.k) * wide(w) * (1 - pow(1 - clampf(w.t / AuraData.OPENS, 0, 1), 3))
	var burns: float = lerpf(d.dmg[0], d.dmg[1], s.k)
	for e in them(w, w.R):
		var edge: bool = e.position.distance_to(w.o) > w.R - d.edge
		if _burns(w, e, burns * (1.0 if edge else d.inside)): e.set_meta("ablaze", [Run.time, 1.0 if edge else .55])
	# (what it has gone over stays singed)
	if s.burnt.is_empty() or s.burnt[-1][0].distance_to(w.o) > 26 or s.burnt[-1][2] > w.R + 12 or s.burnt[-1][2] < w.R - 12: s.burnt.append([w.o, Run.time, w.R])
	s.burnt[-1][1] = Run.time
	while Run.time - s.burnt[0][1] > 2.4: s.burnt.pop_front()


# ---------- water

static func _water(w: Dictionary, d: Dictionary, dt: float) -> void:
	for e in them(w, w.R, false):
		if Spire.flyer(e) and not down(e): continue
		e.set_meta("wading", Run.time)
		if e.tier != "boss": Channels._slow(e, "lake", d.slow if e.tier == "normal" else d.strong)
	Leviathan.swim(w, d, dt)


## (Spire.flyer) Pulled down into the water, for a while.
static func down(e: Enemy) -> bool: return e.has_meta("downed") and Run.time < float(e.get_meta("downed"))


static func bitten(w: Dictionary, d: Dictionary, e: Enemy) -> void:
	_hit(w, e, d.dmg[0] * evens(w))
	if Spire.flyer(e) and e.tier != "boss": e.set_meta("downed", Run.time + d.downs * (.5 if e.tier == "elite" else 1.0))
	for o in them(w, w.R + AuraData.SQ): if o != e and not Spire.flyer(o) and o.position.distance_to(e.position) < d.beside + o.r + e.r * .5: _hit(w, o, d.splash * evens(w), {"no_proc": true})
	Run.shake = maxf(Run.shake, .1)


# ---------- earth

static func _earth(w: Dictionary, d: Dictionary) -> void:
	var L: Array = w.s.stones
	while L.size() < d.stones and w.t * pace(w) >= AuraFX.CLODS[L.size()][2]:
		var c: Array = AuraFX.CLODS[L.size()]
		var p: Vector2 = w.o + c[0] * AuraData.SQ * wide(w)
		var ok: bool = not Run.zone.blocks_magic(p, c[1] * AuraData.SQ, maxi(0, w.storey))
		L.append({"i": L.size(), "off": c[0] * AuraData.SQ * wide(w), "r": c[1] * AuraData.SQ, "from": p, "t": w.t, "broke": -1.0 if ok else w.t - 9, "none": not ok})
	for e in them(w, w.R, false): _burns(w, e, d.dmg[0], {"no_status": true})


static func lifted(w: Dictionary, q: Dictionary) -> float: return smoothstep(0, 1, clampf((minf(w.t, w.ended if w.ended >= 0 else w.t) - q.t) * pace(w) / K("earth").rises, 0, 1))
static func stone_at(w: Dictionary, q: Dictionary) -> Vector2: return q.from.lerp((w.o if w.ended < 0 else w.was) + q.off, lifted(w, q))


static func _fall(w: Dictionary, d: Dictionary) -> void:
	w.s.fell = Run.time
	var up: Array = w.s.stones.filter(func(q): return q.broke < 0)
	if up.is_empty(): return
	var k: float = float(up.size()) / d.stones * clampf(w.ended * pace(w) / d.full, 0, 1)
	Run.fx_ctx = {"tier": w.tier, "el": w.el} if w.tier > 0 else {}
	for e in them(w, w.shut, false):
		_hit(w, e, lerpf(d.falls[0], d.falls[1], k))
		if e.tier != "boss": Novas.cut(e)
	Run.fx_ctx = {}
	Run.shake = maxf(Run.shake, .12 + .3 * k)
	Sound.play("hit_earth", w.o, 2 * k, 1.1 - .3 * k)


# ---------- what they throw

## (Spells.update_spells) One of their bolts: true if it goes no further.
static func meets(p: Dictionary, dt: float) -> bool:
	var at := Vector2(p.x, p.y)
	for w in Run.AURAS:
		if w.ended >= 0 or (w.storey >= 0 and int(p.get("storey", w.storey)) != w.storey): continue
		match w.el:
			"earth":
				for q in w.s.stones:
					if q.broke >= 0 or lifted(w, q) < .35 or stone_at(w, q).distance_to(at) > q.r + p.r + 5: continue
					q.broke = w.t
					q.where = stone_at(w, q)
					q.way = Vector2(p.vx, p.vy).angle()
					_lost(p)
					return true
			"wind":
				var r := at.distance_to(w.o)
				var d := K("wind")
				if r > d.r[0] * wide(w) * .8 and r < d.r[1] * wide(w):
					var v := Vector2(p.vx, p.vy)
					var round_: Vector2 = -w.o.direction_to(at).orthogonal()
					v = v.rotated(clampf(v.angle_to(round_), -1, 1) * 3.2 * dt)
					p.vx = v.x
					p.vy = v.y
			"frost":
				for f in w.s.figures:
					if f.up < .5 or f.gone >= 0 or f.p.distance_to(at) > p.r + K("frost").girth: continue
					_shatter(w, f, p.get("by"))
					_lost(p)
					return true
	return false


static func _lost(p: Dictionary) -> void:
	p.life = 0.0
	p.hit.append(Run.P)


# ---------- wind

static func lap(w: Dictionary, r: float) -> float:
	var d := K("wind")
	return TAU / lerpf(d.laps[0], d.laps[1], clampf((r / wide(w) - d.r[0]) / (d.r[1] - d.r[0]), 0, 1)) * pace(w)


static func _wind(w: Dictionary, d: Dictionary, dt: float) -> void:
	w.R = d.r[1] * wide(w) * (1 - pow(1 - clampf(w.t / AuraData.OPENS, 0, 1), 3))
	var in_: float = d.r[0] * wide(w)
	var pins: Dictionary = w.s.pins
	for e in them(w, w.R, false):
		var v: Vector2 = e.position - w.o
		var r := v.length()
		if r < in_ - e.r * .5: continue
		_burns(w, e, d.dmg[0], {"no_status": true})
		if e.tier == "boss" or e.has_meta("borne") or e.has_meta("nailed"): continue
		# pressed against what stopped it, until it gets off by itself
		if pins.has(e):
			if e.position.distance_to(pins[e]) < 20: continue
			pins.erase(e)
		var u := -v.normalized().orthogonal()
		# (right behind a rock there is no wind)
		if Run.zone.blocks_magic(e.position - u * (e.r + 26), 9, maxi(0, e.storey)): continue
		var turned: Dictionary = w.s.turned
		if w.t - turned.get(e, [0, -9.0])[1] > .3: turned[e] = [w.t, w.t]
		turned[e][1] = w.t
		var k := clampf((w.t - turned[e][0]) / d.speeds, 0, 1) * (.5 if e.tier == "elite" else 1.0) * (2.0 if Spire.flyer(e) else 1.0)
		var go: Vector2 = w.o + v.rotated(lap(w, r) * k * dt) - e.position
		e.set_meta("whirled", [Run.time, go / dt])
		if _free_step(e, e.position + go): e.position += go
		else:
			# a graze slides off; full on, it crashes and stays there
			var side: Vector2 = go.orthogonal().normalized()
			var slid := false
			for z: float in [1.0, -1.0]:
				var to: Vector2 = e.position + side * z * go.length() + go * .35
				if _free_step(e, to) and _free_step(e, e.position + side * z * e.r * .55 + go.normalized() * 6):
					e.position = to
					slid = true
					break
			if slid: continue
			pins[e] = e.position
			if k > .25:
				Crash.blow(e, d.spins)
				_mark(w, "crash", e.position + go.normalized() * e.r, .6, {"a": go.angle()})


static func _free_step(e: Enemy, to: Vector2) -> bool:
	if Run.zone.bad_step(to, e.r * .9, e.storey, true): return false
	if Spire.flyer(e): return true
	return Heights.step(Run.zone, e.position, to) == 0 and (not Storeys.on() or Storeys.reaches(Storeys.yours_now(), e))


## Let go: each one straight on, the way it was going; those by the eye the farthest.
static func _flung(w: Dictionary, d: Dictionary) -> void:
	var in_: float = d.r[0] * wide(w)
	for e in them(w, w.R + 20, false):
		var v: Vector2 = e.position - w.o
		if v.length() < in_ - e.r * .5 or e.tier == "boss": continue
		var far: float = lerpf(d.throws[0], d.throws[1], clampf((v.length() - in_) / maxf(1, w.R - in_), 0, 1))
		var u := -v.normalized().orthogonal()
		e.kx = 0
		e.ky = 0
		Combat.shove(e, u.x * far * 6, u.y * far * 6)
		Crash.fling(e, d.flings)
		e.set_meta("whirled", [Run.time, u * 300])


# ---------- lightning

static func _lightning(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	for e in s.load: s.load[e] = maxf(0, s.load[e] - (d.most - d.dmg[0]) * dt)
	var now := {}
	for e in them(w, w.R, false):
		_burns(w, e, d.dmg[0], {"no_status": true})
		now[e] = e.position
		if not s.were.has(e): continue
		var went: float = e.position.distance_to(s.were[e])
		if went > 3 * AuraData.SQ: continue
		var every: float = AuraData.SQ * evens(w)
		s.walked[e] = s.walked.get(e, .4 * every) + went
		if s.walked[e] < every: continue
		s.walked[e] -= every
		# (so much a second and no more)
		if s.load.get(e, 0.0) > d.step: continue
		s.load[e] = s.load.get(e, 0.0) + d.step * evens(w)
		_hit(w, e, d.step * evens(w))
		_mark(w, "spark", e.position, 2.8, {"on": e, "r": e.r, "from": w.o})
	s.were = now


# ---------- steel

static func _steel(w: Dictionary, d: Dictionary) -> void:
	var L := them(w, d.reach * wide(w) + 8)
	L.sort_custom(func(a, b): return a.position.distance_to(w.o) - a.r < b.position.distance_to(w.o) - b.r)
	L = L.slice(0, 3)
	for e in L: _burns(w, e, d.shares[L.size() - 1])
	# (each one it reaches for, and how far it has gone over to it)
	for q in w.s.to: q.on = L.has(q.e)
	for e in L: if not w.s.to.any(func(q): return is_same(q.e, e)): w.s.to.append({"e": e, "k": 0.0, "on": true, "p": e.position, "r": e.r})
	for q in w.s.to:
		if _here(q.e): q.p = q.e.position
		q.k = move_toward(q.k, 1.0 if q.on else 0.0, get_dt() * 5)
	w.s.to = w.s.to.filter(func(q): return q.on or q.k > 0)


static func get_dt() -> float: return 1.0 / 60


# ---------- plant

static func _plant(w: Dictionary, d: Dictionary) -> void:
	for e in w.s["in"].keys(): if not is_instance_valid(e) or w.t - w.s["in"][e][1] > .2: w.s["in"].erase(e)
	for e in them(w, w.R, false):
		var q: Array = w.s["in"].get_or_add(e, [w.t - d.every * .55 / pace(w), w.t])
		q[1] = w.t
		if w.t - q[0] < d.every / pace(w): continue
		q[0] = w.t
		Poison.dose(e, w.base * AuraData.HIT * d.dmg[0] * strong(w) * evens(w) * (1 + w.mods.dmg), d.most)
		e.get_meta("poison").spores = true
		# (the breath itself is next to nothing, but it teaches)
		_hit(w, e, .02, {"no_status": true, "no_proc": true})


# ---------- frost

static func _frost(w: Dictionary, d: Dictionary) -> void:
	for e in them(w, w.R): _burns(w, e, d.dmg[0], {"no_status": true})
	_keep(w, true)
	for f in w.s.figures:
		if f.up < .6 or f.gone >= 0: continue
		# whoever is thrown against one breaks it, and it is a crash like any other
		for e in Run.E:
			if not _here(e) or not e.has_meta("hurled") or e.position.distance_to(f.p) > e.r + d.girth or Vector2(e.kx, e.ky).length() < 140: continue
			Crash.blow(e, e.get_meta("hurled")[1])
			e.remove_meta("hurled")
			e.kx *= .2
			e.ky *= .2
			_shatter(w, f, e)
			break


## The three of them: where each stands, and when the next one comes up.
static func _keep(w: Dictionary, holds: bool) -> void:
	var d := K("frost")
	var F: Array = w.s.figures
	if F.is_empty():
		for i in 3:
			var q := Body.new()
			q.team = "ally"
			q.hp = 1.0
			F.append({"i": i, "body": q, "up": 0.0, "from": w.t + .3 + .12 * i, "gone": -1.0, "broke": -9.0, "p": w.o, "hits": []})
	for f in F:
		if holds:
			f.p = w.o + _dir(-.55 + f.i * TAU / 3) * d.away * wide(w)
			if f.gone >= 0 and w.t - f.gone > d.again / pace(w): f.merge({"gone": -1.0, "from": w.t}, true)
			if Run.zone.blocks_magic(f.p, d.girth, maxi(0, w.storey)): f.from = w.t      # (no room for it)
			f.up = clampf((w.t - f.from) / .45, 0, 1) if f.gone < 0 else 0.0
		f.body.position = f.p
		f.body.storey = Run.P.storey


static func _shatter(w: Dictionary, f: Dictionary, by = null) -> void:
	var d := K("frost")
	f.merge({"gone": w.t, "up": 0.0, "broke": Run.time, "where": f.p}, true)
	_mark(w, "ice", f.p, .8)
	Sound.play("hit_frost", f.p, 1, 1.15)
	Run.fx_ctx = {"tier": w.tier, "el": w.el} if w.tier > 0 else {}
	for e in Run.E:
		if not _here(e) or not Storeys.reaches(Storeys.yours_now(), e): continue
		if not is_same(e, by) and e.position.distance_to(f.p) > d.blast + e.r: continue
		if is_same(e, by) and e.position.distance_to(f.p) > 2.2 * AuraData.SQ + e.r: continue
		_hit(w, e, d.bursts, {"no_status": true})
		if e.tier != "boss": Channels._slow(e, "shards", d.slow, d.secs)
	Run.fx_ctx = {}


## (Creatures.update) They don't know which one is you: each goes for the nearest. Strong ones are taken in half the time; masters never.
static func bait(e: Enemy, q: Body) -> Body:
	if e.tier == "boss" or not q == Run.P: return q
	for w in Run.AURAS:
		if w.el != "frost" or w.ended >= 0: continue
		if e.tier == "elite" and int(Run.time / 2.5 + e.get_instance_id() % 7) % 2 == 0: continue
		var best := q
		var bd := q.position.distance_to(e.position)
		for f in w.s.figures:
			if f.up >= 1 and f.p.distance_to(e.position) < bd:
				bd = f.p.distance_to(e.position)
				best = f.body
		return best
	return q


## (Creatures.update) It has begun to strike at one of them: this is when it lands.
static func fooled(e: Enemy, q: Body, secs: float) -> void:
	for w in Run.AURAS:
		if w.el != "frost": continue
		for f in w.s.figures:
			if not is_same(f.body, q): continue
			Run.after(secs, func(): if live(w) and w.ended < 0 and f.up >= 1 and is_instance_valid(e) and e.hp > 0 and e.stun <= 0: _shatter(w, f, e))


# ---------- sand

static func parched(e: Enemy) -> bool: return AuraData.PARCHED.any(func(n): return e.def.id in NatureData.NATURES[n].who)


static func _sand(w: Dictionary, d: Dictionary, dt: float) -> void:
	var L := them(w, w.R, false)
	w.s["in"] = L
	var wet := 0
	for e in L:
		_burns(w, e, d.dmg[0], {"no_status": true})
		e.set_meta("dried", [Run.time, minf(1, (e.get_meta("dried")[1] if e.has_meta("dried") else 0.0) + dt)])
		if not parched(e): wet += 1
	w.s.wet = wet
	if w.has("echo"): return
	# (two of them, and there are still five at most)
	if w.has("of"): wet = clampi(wet, 0, d.most - mini(d.most, w.of.s.get("wet", 0)))
	Run.P.mana = minf(Run.P.max_mana, Run.P.mana + mini(d.most, wet) * d.mana * dt)


## (Combat.tick_status) On whoever is dry, your fire goes at half the pace.
static func dry(t: Body) -> float:
	if not t.has_meta("dried"): return 1.0
	if Run.time - t.get_meta("dried")[0] > K("sand").dry:
		t.remove_meta("dried")
		return 1.0
	return K("sand").fire


# ---------- steam

static func _steam(w: Dictionary, d: Dictionary, dt: float) -> void:
	w.s.held += dt
	w.s.next -= dt * pace(w)
	if w.s.next <= 0:
		var q := clampf(w.t * pace(w) / d.builds, 0, 1)
		w.s.next += lerpf(d.paces[0], d.paces[1], pow(q, .8))
		w.s.puffs.append([w.t, lerpf(.35, 1, q), (w.aim - w.o).angle()])
		Sound.play("hit_steam", w.o, -16 + 6 * q, 1.0 + .35 * q)
	while w.s.puffs.size() > 7: w.s.puffs.pop_front()
	for e in them(w, w.R): _burns(w, e, d.dmg[0], {"no_status": Run.rand() > .3})


# ---------- light

## How many rounds of light fall on it: [yours, flames].
static func rounds(w: Dictionary, p: Vector2, r: float) -> Array:
	var n := 0
	for o in Run.AURAS: if o.el == "light" and o.ended < 0 and not o.has("echo") == not w.has("echo") and o.o.distance_to(p) < o.R + r * .6: n += 1
	var f := 0
	for q in Run.FLAMES: if q.t > .15 and q.t < q.life and q.storey == Flames._storey() and q.p.distance_to(p) < K("light").flame * wide(w) + r * .6: f += 1
	return [n, f]


static func _light(w: Dictionary, d: Dictionary) -> void:
	if w.has("of"): return      # (both beat as one)
	if w.t * pace(w) < w.s.next: return
	w.s.next += d.beat
	w.s.beats.append(w.t)
	if w.s.beats.size() > 2: w.s.beats.pop_front()
	Sound.play("hit_light", w.o, -12, .8)
	for e in Run.E:
		if not _here(e) or not Storeys.reaches(Storeys.yours_now(), e): continue
		var n := rounds(w, e.position, e.r)
		var share: float = 0.0
		if n[0] > 0: share = d["with"][mini(n[0] - 1 + n[1], 4)]
		else: share = d.without[mini(n[1], 5)]
		if share <= 0: continue
		_hit(w, e, share * evens(w))
		# (and a flame at its feet, once every two seconds)
		if n[0] > 0 and not w.has("echo") and w.t - w.got.get(e, -9.0) >= d.leaves - .1:
			w.got[e] = w.t
			Flames.put(e.position + Vector2(0, e.r * .7), w.base, w.mods)
		_mark(w, "lit", e.position, .6, {"on": e, "n": mini(5, n[0] + n[1]), "r": e.r})


# ---------- dark

static func _dark(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var P := Run.P
	var L := them(w, w.R, false)
	for e in L:
		if not s.next.has(e): s.next[e] = w.t + .38 + .25 * Run.rand()
		if w.t < s.next[e]: continue
		s.next[e] = w.t + d.every / pace(w)
		s.bites.append({"on": e, "p": e.position, "t": w.t + d.opens, "a": Run.rand() * TAU, "r": clampf(e.r * 1.25 + 9, 23, 62), "done": false})
	for b in s.bites:
		if b.done: continue
		if b.on != null and _here(b.on): b.p = b.on.position
		elif b.on == null: b.p = P.position
		if w.t < b.t: continue
		b.done = true
		if b.on != null and _here(b.on):
			_hit(w, b.on, d.dmg[0] * evens(w))
			s.fed = w.t
	s.bites = s.bites.filter(func(b): return w.t - b.t < .9)
	if w.has("of") or w.has("echo"): return
	# what it eats, you live on; and if there is nobody, it eats you
	# (those you practise on don't feed it)
	var food := L.any(func(e): return e.def.get("xp", 0) > 0)
	if not food and w.has("twin"): food = them(w.twin, w.twin.R, false).any(func(e): return e.def.get("xp", 0) > 0)
	if food:
		s.hungry = 0.0
		if P.hp > 0: P.hp = minf(P.max, P.hp + P.max * d.heal * dt)
		return
	s.hungry += dt
	if s.hungry < d.waits or P.hp <= 0: return
	if w.t - s.get("gnaw", -9.0) > .85:
		s.gnaw = w.t
		s.bites.append({"on": null, "p": P.position, "t": w.t + .1, "a": Run.rand() * TAU, "r": 39.0, "done": false})
	P.hp -= P.max * d.hunger * dt
	if P.hp < P.max * d.least:
		P.hp = maxf(P.hp, 1)
		s.shuts = true


## (Spells.hold_slot) Has it just shut by itself? Then it asks for the key to be pressed again.
static func refuses(ch: Dictionary) -> bool: return ch.get("aura", {}).get("s", {}).get("shuts", false)


## (Flames.lights) What lights the dark round you.
static func lights() -> Array:
	var out := []
	for w in Run.AURAS:
		if w.ended >= 0: continue
		match w.el:
			"fire": out.append([w.o, w.o, w.R * 1.9, .95])
			"light": out.append([w.o, w.o, w.R * 1.5, .95 * minf(1, w.t / .4)])
			"lightning": out.append([w.o, w.o, w.R * 1.2, .35 + .2 * sin(Run.time * 31)])
	return out

class_name Chains
## Your chains while they go from one enemy to the next (v0.183, docs/cadenas.md, numbers in ChainData, drawn by ChainFX).
## Run.LINKS holds them: {el, o (where you cast it), t, ended (when it had nothing left to do, or -1), n (how many it may touch), legs (its ways from one place to
## another), on (those it has touched, in order: {e, p, t, ...}), met, s (each element's own), ...}.
## A leg: {a (from), e (to whom, or null: to you), b (where that is), t0, d (how long it takes), at (when it got there, or -1), i (which one), side (it goes no further)}.
## What isn't a creature (a commission's, a wedge, a wall of ice) is struck as by any spell, and nothing of the element's own happens there (`plain`).
## Creatures' chains are their own (Creatures.attack). With the Seeking rune (w.seek), whom it goes to and how it comes back is ChainSeeker's.

static var rocks := []      # (earth's two halves: {p, from, t, fall, till, j, seed, body, ex, broke})
static var _was := [false, false, false, false]
static var _eaten := [false, false, false, false]
static var _bursting := false


static func K(el: String) -> Dictionary: return ChainData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("chain", n)
static func _there(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and not e.sunk
static func _here(e) -> bool: return _there(e) and e.trouble == ""
static func _live(w: Dictionary) -> bool: return Run.LINKS.any(func(o): return is_same(o, w))


static func wipe(links: Array) -> void:
	for w in links: if w.el == "sand": for q in w.s.get("pairs", []): _pours(q[1])
	for r in rocks: if is_instance_valid(r.body): r.body.free()
	rocks = []
	_eaten = [false, false, false, false]


# ---------- whom

static func _seen(p: Vector2, e: Enemy) -> bool:
	if e.trouble != "": return true
	var far := p.distance_to(e.position) - e.r - 4
	return far < 20 or Novas.lit(p, p.direction_to(e.position), far, Storeys.yours_now() if Storeys.on() else -1) >= far


## The nearest to p that isn't in `skip` and has no wall before it, seen from `from`.
static func _nearest(p: Vector2, r: float, skip: Array, from: Vector2, any := false) -> Enemy:
	var best: Enemy = null
	var bd := r
	for e: Enemy in Run.E:
		if not _there(e) or not any and e.trouble != "" or e in skip or Storeys.on() and not Storeys.reaches(Storeys.yours_now(), e): continue
		var d := p.distance_to(e.position)
		if d < bd and _seen(from, e):
			bd = d
			best = e
	return best


static func _first(to: Vector2, mods: Dictionary, skip := []) -> Enemy:
	var P := Run.P
	# (Distance: whoever you aim at, whatever there is in between)
	if mods.get("runes", []).has("distance"):
		to = Spells.far_point(to, mods)
		var there := _nearest(to, ChainData.NEAR, skip, to, true)
		if there != null: return there
	var e := _nearest(to, 240.0 if mods.get("runes", []).has("seeking") else ChainData.NEAR, skip, P.position, true)
	return e if e != null else _nearest(P.position, ChainData.FROM_YOU, skip, P.position, true)


static func _next(w: Dictionary, p: Vector2, skip = null) -> Enemy: return _nearest(p, w.reach, w.met.keys() if skip == null else skip, p, w.plain)


# ---------- casting it

static func open(el: String, base: float, mods: Dictionary, to: Vector2) -> Dictionary:
	var first := _first(to, mods, _ivied() if el == "plant" else [])
	if first == null and el == "plant": first = _first(to, mods)
	if first == null: return {}
	var P := Run.P
	var plain := first.trouble != ""
	# (and it starts right before them)
	var o: Vector2 = P.position
	if mods.get("runes", []).has("distance"): o = first.position.move_toward(o, minf(first.r + 34, first.position.distance_to(o)))
	var w := {"el": el, "o": o, "t": 0.0, "ended": -1.0, "base": base, "mods": mods, "tier": int(mods.get("tier", 0)), "seed": randi() % 1000, "slot": int(mods.get("slot", -1)),
		"storey": Storeys.yours_now() if Storeys.on() else -1, "v": 1.0 + mods.speed, "legs": [], "on": [], "met": {}, "plain": plain, "web": Spells.web_id, "first": first, "marks": [],
		"seek": not plain and mods.get("runes", []).has("seeking"), "had": {},
		"n": ChainData.MOST + (1 if M("Arc") else 0) + (2 if M("Storm chain") else 0),
		"reach": ChainData.NEAR * (1 + mods.range) * (1.4 if M("Long arc") else 1.0) * (RuneData.SEEK_REACH if mods.get("runes", []).has("seeking") else 1.0), "s": {}}
	Spells.web_id += 1
	# (those that have no side ways of their own go to one more)
	if M("Fork") and el in ["water", "wind", "lightning", "light", "plant"]: w.n += 1
	if w.seek and M("Return") and el in ChainData.SEEK.back: w.n += 1
	if not plain:
		match el:
			"water": w.s = {"p": o, "a": o.angle_to_point(first.position), "to": first, "from": o, "carry": [], "trail": [], "over": -1.0, "wall": false, "go": 0.0, "left": -1.0}
			"earth": w.s = {"one": _nearest(first.position, w.reach, [first], first.position) == null, "crumbs": []}
			"wind": w.s = {"pass": 1, "caught": false, "wait": -1.0, "got": []}
			"lightning": w.s = {"count": {}, "left": K(el).jumps + w.n - ChainData.MOST}
			"steel": w.s = {"since": -1.0, "pulled": -1.0}
			"plant": w.s = {"ivy": []}
			"frost": w.s = {"ice": null}
			"steam": w.s = {"got": {}}
			"light": w.s = {"since": -1.0, "shut": -1.0, "crossed": {}}
			"dark": w.s = {"since": -1.0, "felt": []}
	if w.seek:
		match el:
			"water": w.s.merge({"pts": [], "push": -1.0, "n": 0})
			"earth": w.s.one = ChainSeeker.next(w, first.position, first, {}, true).is_empty()
			"lightning": if M("Return"): w.s.left += 1
			"light": w.s.nodes = []
	Run.LINKS.append(w)
	if el != "water" or plain: _leg(w, o, first, 0)
	return w


static func _leg(w: Dictionary, a: Vector2, e, i: int, more := {}) -> Dictionary:
	var d: Dictionary = K(w.el)
	var b: Vector2 = Run.P.position if e == null else e.position
	var secs: float
	if d.has("leg"): secs = d.leg * (1.0 if w.el == "lightning" else clampf(a.distance_to(b) / ChainData.LEG, .35, 2.2))
	else: secs = a.distance_to(b) / d.fast
	var l := {"a": a, "e": e, "b": b, "t0": w.t, "d": maxf(.02, secs / w.v), "at": -1.0, "i": i, "side": false, "bend": .13 * (1 if (w.legs.size() + w.seed) % 2 else -1), "seed": randi() % 1000}
	l.merge(more, true)
	w.legs.append(l)
	if e != null and not l.has("again"): w.met[e] = true
	return l


static func _hit(w: Dictionary, e: Enemy, share: float, opts := {}) -> void:
	var o := {"form": "chain"}
	o.merge(opts, true)
	Combat.hit_enemy(e, w.base * ChainData.HIT * share / (ChainData.ROCK if w.el == "earth" else 1.0), w.el, w.mods, o)


## The first time it touches somebody: the blow, and what mastery adds to it.
static func _strike(w: Dictionary, e: Enemy, share: float, i := 0, opts := {}) -> void:
	_hit(w, e, share * (pow(ChainData.OVER, i) if M("Overcharge") else 1.0), opts)
	if M("Leech"): Run.P.mana = minf(Run.P.max_mana, Run.P.mana + 1)
	if e.trouble != "": return
	if M("Web"):
		e.web = 3
		e.web_id = w.web
	if M("Static web"): Combat.stun_e(e, .3)
	if is_same(e, w.first) and M("Double strike") and not w.has("twice"):
		w.twice = true
		Run.after(.12, func(): if _here(e): _extra(w, e, share))


## A second blow of the same one, that doesn't set off what the first has just left.
static func _extra(w: Dictionary, e: Enemy, share: float) -> void:
	_bursting = true
	_hit(w, e, share, {"no_proc": true, "again": true})
	_bursting = false


## It has nobody left to go to.
static func _finish(w: Dictionary, last) -> void:
	if w.has("finished"): return
	w.finished = true
	if last != null and is_instance_valid(last):
		Spells.trail(w.el, w.mods, last.x, last.y)
		Spells.step_by(w.mods, last)
	if w.seek:
		if M("Return") and w.el in ["earth", "light", "plant"] and _there(w.first): _extra(w, w.first, K(w.el).dmg[0] * ChainData.SEEK.fade[2])
		return
	if M("Return") and not is_same(last, w.first) and _there(w.first) and w.el != "wind":
		_extra(w, w.first, K(w.el).dmg[0])
		w.marks.append({"k": "back", "p": last.position if is_instance_valid(last) else w.o, "to": w.first.position, "t": Run.time, "life": .25})


static func _over(w: Dictionary) -> void: if w.ended < 0: w.ended = w.t


# ---------- a frame of them

static func update(dt: float) -> void:
	_rocks(dt)
	if Run.LINKS.is_empty(): return
	for w in Run.LINKS:
		w.t += dt
		Storeys.acting = w.storey
		Run.fx_ctx = {"tier": w.tier, "el": w.el}
		for h in w.on: if is_instance_valid(h.e) and h.e.hp > 0: h.p = h.e.position
		if w.ended < 0:
			for l in w.legs.duplicate():
				if l.at >= 0: continue
				if l.has("spot"): pass
				elif l.e == null: l.b = Run.P.position
				elif is_instance_valid(l.e) and l.e.hp > 0: l.b = l.e.position
				if l.has("petal"): l.a = l.b
				if w.t >= l.t0 + l.d:
					l.at = w.t
					_land(w, l)
			if w.plain:
				if not w.legs.any(func(l): return l.at < 0): _over(w)
			else: match w.el:
				"fire": _fire(w)
				"water":
					if w.seek: ChainSeeker.wave(w, dt)
					else: _water(w, dt)
				"earth": if not w.legs.any(func(l): return l.at < 0): _over(w)
				"wind": _wind(w)
				"steel": _steel(w)
				"plant": _plant(w, dt)
				"frost": _frost(w)
				"steam": _steam(w)
				"light": _light(w)
				"sand": if not w.legs.any(func(l): return l.at < 0) and w.s.get("pairs", []).all(func(q): return q[1].has("gone")): _over(w)
				"dark": if w.s.since >= 0 and w.t - w.s.since > K("dark").lasts or w.on.is_empty() and not w.legs.any(func(l): return l.at < 0): _over(w)
				_: if not w.legs.any(func(l): return l.at < 0): _over(w)
		w.marks = w.marks.filter(func(m): return Run.time - m.t < m.life)
	Storeys.acting = -1
	Run.fx_ctx = {}
	Run.LINKS = Run.LINKS.filter(func(w): return w.ended < 0 or w.t - w.ended < K(w.el).after)


static func _land(w: Dictionary, l: Dictionary) -> void:
	var e = l.e
	var up := _there(e)
	var d: Dictionary = K(w.el)
	if w.plain:
		if up: _strike(w, e, 1 / ChainData.HIT * pow(.85, l.i), l.i)
		var to := _next(w, l.b)
		if l.i + 1 < w.n and to != null: _leg(w, l.b, to, l.i + 1, {"t0": w.t + .05})
		else: _finish(w, e)
		return
	match w.el:
		"earth": return _breaks(w, l)
		"wind": return _blown(w, l)
		"lightning": return _bolt(w, l)
		"plant": return _clings(w, l)
		"light":
			if w.seek: return ChainSeeker.star(w, l)
			if l.has("closes"): return _shuts(w)
	var h := {"e": e, "p": l.b, "t": w.t, "r": e.r if is_instance_valid(e) else 14.0, "seed": l.seed, "side": l.side, "i": l.i}
	if up and w.seek:
		if w.el == "dark" and w.had.has(e): ChainSeeker.claw(w, l)
		else:
			h = ChainSeeker.touch(w, l, d.dmg[0])
			_marks(w, h)
			if w.el == "sand" and (h.n > 1 or ChainSeeker.next(w, l.b, e, w.had).get("self", false)): ChainSeeker.ghost(w, e, l.i)
	elif up:
		w.on.append(h)
		_strike(w, e, d.dmg[0], l.i)
		_marks(w, h)
	if l.side: return
	if l.i == 0 and M("Fork") and w.el in ["fire", "steel", "frost", "sand", "steam", "dark"]:
		var other := _next(w, l.b)
		if other != null:
			var way := _next(w, l.b, w.met.keys() + [other])
			if way != null: _leg(w, l.b, way, 1, {"side": true, "t0": w.t + d.gap / w.v})
	if w.seek: return ChainSeeker.go_on(w, l, h if up else null)
	var to := _next(w, l.b)
	if l.i + 1 < w.n and to != null: _leg(w, l.b, to, l.i + 1, {"t0": w.t + d.gap / w.v})
	else:
		_finish(w, e)
		_last(w, l, h if up else null)


## What the blow leaves on whoever it has just struck.
static func _marks(w: Dictionary, h: Dictionary) -> void:
	var e: Enemy = h.e
	match w.el:
		"frost":
			var d := K("frost")
			Channels._slow(e, "kiss", d.slow[mini(h.i, 1)], d.for)
		"steam": if e.hp > 0: e.set_meta("boil", {"w": w, "h": h})
		"steel": Sound.play("hit_steel", h.p, -3, 1.2)


## It has got to the last one.
static func _last(w: Dictionary, l: Dictionary, h) -> void:
	var d: Dictionary = K(w.el)
	match w.el:
		"fire": w.s = {"boom": w.t + d.wait, "h": h, "p": l.b, "jumps": maxi(0, w.legs.size() - 1)}
		"frost":
			if h == null: return
			if w.on.size() < 2 and h.get("n", 1) < 2 or w.seek and h.e.tier == "boss": Channels._slow(h.e, "kiss", d.alone, d.alone_for)
			elif h.e.hp > 0:
				Novas.cut(h.e)
				Combat.freeze_e(h.e, d.freezes)
				w.s.ice = {"h": h, "t": w.t, "till": w.t + maxf(h.e.frozen, .2)}
				Sound.play("hit_frost", h.p, 3, .8)
		"sand":
			if w.seek: ChainSeeker.mirages(w)
			else: _mirage(w)
		"steel":
			w.s.since = w.t
			if w.on.is_empty(): _over(w)
		"light":
			w.s.since = w.t
			_close(w)
		"dark":
			w.s.since = w.t
			if w.on.size() == 1 and _here(w.on[0].e) and not Umbra.risen(w.on[0].e): Umbra._raise(w.on[0].e, w.base * ChainData.HIT, w.mods)


# ---------- fire

static func _fire(w: Dictionary) -> void:
	if not w.s.has("boom"): return
	if w.s.h != null: w.s.p = w.s.h.p
	if w.t < w.s.boom: return
	var d := K("fire")
	var R: float = d.blow[1 if w.s.jumps > 0 else 0] * (1 + w.mods.area)
	w.s.R = R
	Sound.play("hit_fire", w.s.p, 4, .75)
	Run.shake = maxf(Run.shake, .16)
	for e in Run.enemies_near(w.s.p.x, w.s.p.y, R): _hit(w, e, d.blast + d.more * w.s.jumps, {"again": true, "no_proc": true})
	_over(w)


# ---------- water

## (Lances.borne) Where the wave takes whoever it carries.
static func borne(e: Enemy, m: Dictionary, dt: float, zone: Zone) -> bool:
	var w: Dictionary = m.w
	var s: Dictionary = w.s
	if e.hp <= 0 or w.ended >= 0 or not _live(w) or s.go > m.until:
		_drop(e)
		return false
	var way := Vector2.from_angle(s.a)
	var i: int = s.carry.find(e)
	var to: Vector2 = s.p + way * (16 + e.r * .5 + (18 if i == 2 else 0)) + way.orthogonal() * [0, -26, 26, -13, 13][clampi(i, 0, 4)] * minf(1, s.carry.size() - 1)
	var v := ((to - e.position) / maxf(dt, .001)).limit_length(620)
	e.kx = v.x
	e.ky = v.y
	e.rotation_face += sin(Run.time * 13 + i * 2) * dt * 2
	if e.has_meta("hurled"): e.get_meta("hurled")[0] = Run.time
	var had: float = e.get_meta("crashed", -9.0)
	e.move(dt, Vector2.ZERO, zone)
	if s.to == null and float(e.get_meta("crashed", -9.0)) > had: s.wall = true      # (it has crashed)
	e.kx = 0.0
	e.ky = 0.0
	# (something holds it: the wave goes on without it)
	if e.position.distance_to(to) > 70 + e.r: _drop(e)
	return true


static func _drop(e: Enemy) -> void:
	var m: Dictionary = e.get_meta("borne")
	m.w.s.carry.erase(e)
	e.remove_meta("borne")
	if e.has_meta("hurled"): e.remove_meta("hurled")


static func _water(w: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var d := K("water")
	var v: float = d.fast * w.v
	if s.to != null and not _here(s.to): s.to = _next(w, s.p)
	if s.to == null and s.left < 0:
		if w.on.is_empty(): return _spent(w)
		s.left = d.alone
	var way := Vector2.from_angle(s.a)
	if s.to != null:
		var u: Vector2 = s.to.position - s.p
		s.a = rotate_toward(s.a, u.angle(), dt * (6 + 260 / maxf(u.length(), 20)))
		way = Vector2.from_angle(s.a)
	var step := v * dt
	if s.go > 20 and Run.zone.blocks_magic(s.p + way * 20, 6, w.storey) or s.wall:
		s.face = s.p + way * (Novas.lit(s.p, way, 60, w.storey))
		if not s.wall: MagicMarks.hit(w.el, s.face, way)
		s.wall = true
		return _spent(w)
	s.p += way * step
	s.go += step
	s.trail.append([s.p, s.a, w.t])
	while s.trail.size() > 2 and w.t - s.trail[0][2] > .34: s.trail.pop_front()
	if s.to == null:
		s.left -= step
		if s.left <= 0: _spent(w)
		return
	if w.t > 4: return _spent(w)
	if s.p.distance_to(s.to.position) > s.to.r + 15: return
	var e: Enemy = s.to
	var h := {"e": e, "p": e.position, "t": w.t, "r": e.r, "seed": randi() % 1000, "i": w.on.size()}
	w.met[e] = true
	w.on.append(h)
	_strike(w, e, d.dmg[0], h.i, {"way": way})
	s.to = _next(w, e.position) if w.on.size() < w.n else null
	if s.to == null and w.on.size() > 1:
		# the last: they all come together
		for o in s.carry.duplicate() + [e]: if _here(o): _hit(w, o, d.knock, {"again": true, "no_proc": true, "no_status": true})
		Run.shake = maxf(Run.shake, .12)
		Sound.play("hit_water", e.position, 3, .8)
		_finish(w, e)
		s.heap = true
		return _spent(w)
	if s.to == null: _finish(w, e)
	if e.tier == "boss" or e.hp <= 0 or e.has_meta("borne"): return
	var far: float = e.position.distance_to(s.to.position) if s.to != null else d.alone
	Novas.cut(e)
	e.set_meta("borne", {"w": w, "chain": true, "until": s.go + far * .5 if e.tier == "elite" else INF})
	s.carry.append(e)
	if s.to == null: Crash.fling(e, Crash.FAIR, w)


## The wave has run out of push.
static func _spent(w: Dictionary) -> void:
	var s: Dictionary = w.s
	var way := Vector2.from_angle(s.a)
	for e in s.carry.duplicate():
		if not is_instance_valid(e) or not e.has_meta("borne"): continue
		_drop(e)
		e.kx = way.x * 90
		e.ky = way.y * 90
	s.over = w.t
	if not w.on.is_empty(): _finish(w, w.on[-1].e)
	_over(w)


# ---------- earth

static func _breaks(w: Dictionary, l: Dictionary) -> void:
	if l.has("home"): return ChainSeeker.home(w, l)
	var d := K("earth")
	var gen: int = mini(l.i, 2)
	if _there(l.e):
		w.on.append({"e": l.e, "p": l.b, "t": w.t, "r": l.e.r, "seed": l.seed, "i": gen})
		w.had[l.e] = 1
		_strike(w, l.e, d.dmg[gen], 0)
		if gen == 0: Run.shake = maxf(Run.shake, .16)
	var way: Vector2 = l.a.direction_to(l.b)
	if w.s.one and w.seek:
		_finish(w, l.e)
		for j in 3 if M("Fork") else 2: ChainSeeker.bounce(w, l, j)
		return
	if w.s.one:
		_finish(w, l.e)
		return _halves(w, l.b, l.e.r if is_instance_valid(l.e) else 16.0, way)
	var pieces := 0 if gen == 2 else 3 if gen == 0 and M("Fork") else 2
	# (Arc and the like: some of the smallest go on to one more)
	if gen == 2 and int(w.s.get("on", 0)) < w.n - ChainData.MOST:
		w.s.on = int(w.s.get("on", 0)) + 1
		pieces = 1
	var any := false
	for j in pieces:
		if w.seek:
			var go := ChainSeeker.next(w, l.b, l.e, w.met, true)
			if not go.is_empty():
				any = true
				ChainSeeker.leg(w, l.b, go, l.i + 1, {"t0": w.t + d.crack})
				continue
			if gen == 0:
				any = true
				ChainSeeker.bounce(w, l, j)
				continue
		var to := _next(w, l.b)
		if to == null:
			w.s.crumbs.append({"p": l.b, "way": way.rotated((j - .5) * 1.1), "t": w.t + d.crack, "r": d.r[mini(gen + 1, 2)], "seed": l.seed + j})
			continue
		any = true
		_leg(w, l.b + l.b.direction_to(to.position) * 12, to, l.i + 1, {"t0": w.t + d.crack})
	if not any: _finish(w, l.e)


## Nobody else to hit: its two halves come down behind him, nearly at once, and stay.
static func _halves(w: Dictionary, p: Vector2, r: float, way: Vector2, only := -1) -> void:
	var d := K("earth")
	for o in rocks: if o.broke < 0 and not is_same(o.w, w): o.till = minf(o.till, Run.time)
	for j in 2 if only < 0 else [only]:
		var side: Vector2 = way.orthogonal() * (-1 if j else 1) * d.apart
		var at: Vector2 = p
		var ok := false
		for k in 8:
			at = p + way * (r + d.behind + d.stone - k * 9) + side
			if not Run.zone.bad_step(at, d.stone) and Novas.lit(p, p.direction_to(at), p.distance_to(at), w.storey) >= p.distance_to(at):
				ok = true
				break
		if not ok:
			w.s.crumbs.append({"p": p, "way": (way + side.normalized()).normalized(), "t": w.t + d.crack, "r": d.r[1], "seed": w.seed + j})
			continue
		rocks.append({"p": at, "from": p + side * .3, "t": Run.time + d.crack, "fall": d.falls - .06 * j, "till": Run.time + d.falls + d.stays + .12 * j, "j": j, "seed": w.seed, "body": null, "ex": [], "broke": -1.0, "w": w,
			"way": way, "storey": w.storey, "side": side, "from_a": 0.0})


static func _rocks(_dt: float) -> void:
	# (a mirage nobody has struck at in all its time)
	for w in Run.LINKS: if w.el == "sand": for q in w.s.get("pairs", []): if not q[1].has("gone") and (not is_instance_valid(q[0]) or q[0].hp <= 0 or Run.time > q[1].till):
		if is_instance_valid(q[0]) and q[0].has_meta("mirage") and is_same(q[0].get_meta("mirage"), q[1]): _forget(q[0])
		elif is_instance_valid(q[0]) and q[0].hp > 0 and q[0].has_meta("mirage") and q[0].get_meta("mirage").get("more", []).any(func(o): return is_same(o, q[1])): q[1].till = Run.time + .5
		else: _pours(q[1])
	if rocks.is_empty(): return
	for r in rocks:
		var down: bool = Run.time >= r.t + r.fall and r.broke < 0 and Run.time < r.till
		if down and r.body == null:
			r.body = _solid(r)
			Sound.play("hit_earth", r.p, -4, .8 + .12 * r.j)
			Run.shake = maxf(Run.shake, .07)
		elif not down and is_instance_valid(r.body):
			r.body.queue_free()
			r.body = null
		# (whoever was where it fell can get out of it)
		if is_instance_valid(r.body):
			for b in r.ex.duplicate():
				if is_instance_valid(b) and b.position.distance_to(r.p) < b.r + K("earth").stone + 1: continue
				if is_instance_valid(b): r.body.remove_collision_exception_with(b)
				r.ex.erase(b)
	rocks = rocks.filter(func(r): return Run.time < (r.broke if r.broke >= 0 else r.till) + .9)


static func _solid(r: Dictionary) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(maxi(0, r.storey))
	b.set_meta("boulder", r)
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = K("earth").stone
	s.shape = c
	b.add_child(s)
	b.position = r.p
	Run.zone.add_child(b)
	var all := [Run.P] + Run.E + Mates.list
	for o in all:
		if is_instance_valid(o) and o.position.distance_to(r.p) < o.r + K("earth").stone + 1:
			b.add_collision_exception_with(o)
			r.ex.append(o)
	return b


## (Crash.check) Somebody has been thrown against it.
static func broke(b: Object) -> void:
	var r: Dictionary = b.get_meta("boulder")
	r.broke = Run.time
	Sound.play("hit_earth", r.p, 4, .7)


# ---------- wind

static func _blown(w: Dictionary, l: Dictionary) -> void:
	var d := K("wind")
	var s: Dictionary = w.s
	if l.e == null:      # (back in your hand)
		s.wait = w.t
		if s.caught: _again(w)
		return
	if _there(l.e):
		if not w.on.any(func(h): return is_same(h.e, l.e)): w.on.append({"e": l.e, "p": l.b, "t": w.t, "r": l.e.r, "seed": l.seed, "i": l.i})
		if w.seek and s.got.has(l.e): _hit(w, l.e, d.dmg[0] * ChainData.SEEK.fade[1], {"no_proc": true, "again": true})
		elif s.pass == 1: _strike(w, l.e, d.dmg[0], l.i)
		else: _hit(w, l.e, d.dmg[0], {"no_proc": true})
		w.marks.append({"k": "puff", "p": l.b, "r": l.e.r, "t": Run.time, "life": .3})
	s.got.append(l.e)
	if w.seek:
		var had := {}
		for e in s.got: had[e] = 1
		var go := ChainSeeker.next(w, l.b, l.e, had, s.get("back", false)) if s.got.size() < w.n else {}
		if not go.is_empty():
			if go.has("self") or had.has(go.e): s.back = true      # (once on each trip, on its way home)
			ChainSeeker.leg(w, l.b, go, l.i + 1, {"out": w.o.angle_to_point(l.b) + .25} if go.has("self") else {})
			return
		if s.pass == 1: _finish(w, l.e)
		var via := Vector2.INF if ChainSeeker.clear(w, l.b, Run.P.position) else ChainSeeker.via(w, l.b, Run.P.position, 900)
		ChainSeeker.leg(w, l.b, {"e": null, "mids": [] if via == Vector2.INF else [via]}, l.i + 1, {"bend": -.2 * signf(l.bend)})
		return
	var to := _next(w, l.b, s.got) if s.got.size() < w.n else null
	if to != null: _leg(w, l.b, to, l.i + 1)
	else:
		if s.pass == 1: _finish(w, l.e)
		_leg(w, l.b, null, l.i + 1, {"bend": -.2 * signf(l.bend)})


static func _again(w: Dictionary) -> void:
	var s: Dictionary = w.s
	s.caught = false
	s.wait = -1.0
	var e := _nearest(Run.P.aim, ChainData.NEAR, [], Run.P.position)
	if e == null: e = _nearest(Run.P.position, ChainData.FROM_YOU, [], Run.P.position)
	w.marks.append({"k": "caught", "t": Run.time, "life": .3, "p": Run.P.position})
	Sound.play("cast", Run.P.position, 0, 1.15 + .12 * s.pass)
	if e == null: return _over(w)
	s.pass += 1
	s.got = []
	s.back = false
	if w.slot >= 0: Run.cast_on_book("chain", w.slot)
	Controls.rumble(.15, .3, .08)
	_leg(w, Run.P.position, e, 0)


static func _wind(w: Dictionary) -> void: if w.s.wait >= 0 and (w.s.pass >= K("wind").passes or w.t - w.s.wait > K("wind").late): _over(w)


## Is this the moment to catch it?
static func in_time(w: Dictionary) -> bool:
	if w.el != "wind" or w.plain or w.ended >= 0 or w.s.pass >= K("wind").passes: return false
	if w.s.wait >= 0: return true
	return w.legs.any(func(l): return l.e == null and l.at < 0 and l.t0 + l.d - w.t < K("wind").early)


# ---------- lightning

static func _bolt(w: Dictionary, l: Dictionary) -> void:
	var d := K("lightning")
	var s: Dictionary = w.s
	if w.seek and l.i == 0: s.self = ChainSeeker.next(w, l.b, l.e, w.had).get("self", false)
	var alone: bool = l.i == 0 and not w.seek and _next(w, l.b) == null
	s.alone = alone
	var each: float = ChainData.SEEK.bolt if s.get("self", false) else d.dmg[0]
	s.left -= 1
	if _there(l.e):
		var n: int = s.count.get(l.e, 0)
		s.count[l.e] = n + 1
		if n == 0:
			w.on.append({"e": l.e, "p": l.b, "t": w.t, "r": l.e.r, "seed": l.seed, "i": l.i})
			_strike(w, l.e, d.alone if alone else each, 0)
		else: _hit(w, l.e, each, {"no_proc": true, "again": true})
	if alone or s.left <= 0: return _finish(w, l.e)
	if w.seek:
		var go := ChainSeeker.next(w, l.b, l.e, s.count, false, 99 if s.self else d.same)
		if go.is_empty(): return _finish(w, l.e)
		ChainSeeker.leg(w, l.b, go, l.i + 1, {"t0": w.t + (ChainData.SEEK.beat if go.has("self") else d.gap) / w.v})
		return
	# whoever it has struck least, and the nearest of them
	var best: Enemy = null
	var bn: int = d.same
	for k in d.same:
		var skip: Array = [l.e] + s.count.keys().filter(func(e): return s.count[e] > k)
		best = _next(w, l.b, skip)
		if best != null: break
	if best == null or bn <= 0: return _finish(w, l.e)
	_leg(w, l.b, best, l.i + 1, {"t0": w.t + d.gap / w.v})


# ---------- steel

static func _steel(w: Dictionary) -> void:
	var s: Dictionary = w.s
	var d := K("steel")
	if s.since < 0: return
	if not w.on.any(func(h): return _there(h.e)): return pull(w, true)
	if w.t - s.since > d.holds or Run.P.position.distance_to(w.on[0].p) > d.far: pull(w, true)


## You tear it out of them (or it comes away by itself, for half).
static func pull(w: Dictionary, loose := false) -> void:
	var s: Dictionary = w.s
	var d := K("steel")
	s.pulled = w.t
	s.loose = loose
	var share: float = (d.alone if w.on.size() == 1 else d.dmg[1]) * (d.half if loose else 1.0)
	Run.fx_ctx = {"tier": w.tier, "el": w.el}
	for h in w.on: if _there(h.e): _hit(w, h.e, share + ChainData.SEEK.barb * (h.get("n", 1) - 1) * (d.half if loose else 1.0), {"again": true, "no_proc": true})
	Run.fx_ctx = {}
	Sound.play("hit_steel", w.on[0].p, 0 if loose else 4, .85)
	if not loose:
		Channels._clap(w)
		Run.shake = maxf(Run.shake, .16)
	_over(w)


# ---------- the key that casts it, pressed again

## (GameWorld) True if the key is for the chain you already have out, or is still down from having been so.
static func button(i: int, down: bool) -> bool:
	var pressed: bool = down and not _was[i]
	_was[i] = down
	if not down: _eaten[i] = false
	if _eaten[i]: return true
	var out := Run.LINKS.filter(func(w): return w.slot == i and w.ended < 0 and not w.plain and w.el in ["wind", "steel"])
	if out.is_empty(): return false
	if pressed:
		for w in out:
			if w.el == "steel":
				if w.s.since >= 0:
					pull(w)
					_eaten[i] = true
			elif in_time(w):
				if w.s.wait >= 0: _again(w)
				else: w.s.caught = true
	return down


# ---------- plant

static func _ivied() -> Array:
	var out := []
	for w in Run.LINKS: if w.el == "plant" and w.ended < 0 and not w.plain: out.append_array(w.s.ivy.filter(func(h): return h.off < 0).map(func(h): return h.e))
	return out


static func _clings(w: Dictionary, l: Dictionary) -> void:
	_holds(w, l)
	if not w.seek or l.i + 1 >= w.n or l.i > 0 and not l.has("run"): return
	# (with Seeking it doesn't wait for somebody to brush against it)
	var go := ChainSeeker.next(w, l.b, l.e, w.had)
	if not go.is_empty(): ChainSeeker.leg(w, l.b, go, l.i + 1, {"t0": w.t + ChainData.SEEK.stops.plant / w.v, "run": true})


static func _holds(w: Dictionary, l: Dictionary) -> void:
	if not _there(l.e): return
	w.had[l.e] = int(w.had.get(l.e, 0)) + 1
	for h in w.s.ivy: if is_same(h.e, l.e) and h.off < 0:
		h.stems.append([w.t, l.a.angle_to_point(l.b) if not ChainSeeker.bent(l) else (l.petal if l.has("petal") else (l.mids[-1] as Vector2).angle_to_point(l.b) + PI)])
		return
	# (only one at a time on each of them)
	for o in Run.LINKS: if o.el == "plant" and not o.plain: for h in o.s.ivy: if is_same(h.e, l.e) and h.off < 0: h.off = o.t
	var h := {"e": l.e, "p": l.b, "t": w.t, "r": l.e.r, "seed": l.seed, "i": l.i, "tick": 0.0, "n": 0, "off": -1.0, "dead": false, "from": l.a, "stems": []}
	w.s.ivy.append(h)
	w.on.append(h)
	w.met[l.e] = true
	Sound.play("hit_plant", l.b)


static func _plant(w: Dictionary, dt: float) -> void:
	var d := K("plant")
	var ivy: Array = w.s.ivy
	for h in ivy.duplicate():
		if h.off >= 0: continue
		if not _there(h.e):
			h.off = w.t
			h.dead = true
			for j in d.to + w.n - ChainData.MOST:
				var to := _next(w, h.p, w.met.keys() + _ivied())
				if to == null: break
				_leg(w, h.p, to, h.i + 1, {"bend": .14 * (1 if j % 2 else -1)})
			continue
		h.p = h.e.position
		h.tick -= dt
		if h.tick <= 0 and h.n < roundi(d.lasts / d.each):
			h.tick += d.each
			var o := {"no_status": true, "no_proc": true}
			if h.n > 0: o.again = true
			var share: float = ChainData.SEEK.sap[mini(h.stems.size(), 2)] * d.each
			if h.n == 0: _strike(w, h.e, share, h.i, o)
			else: _hit(w, h.e, share, o)
			h.n += 1
		if w.t - h.t > d.lasts:
			h.off = w.t
			continue
		# whoever brushes against it
		for e: Enemy in Run.E:
			if not _here(e) or w.met.has(e) or e.position.distance_to(h.p) > e.r + h.r + d.brush or not Storeys.together(e, h.e) or e in _ivied(): continue
			_leg(w, h.p, e, h.i + 1, {"d": .2, "bend": .05})
	if not w.legs.any(func(l): return l.at < 0) and not ivy.any(func(h): return h.off < 0):
		_finish(w, null if ivy.is_empty() else ivy[-1].e)
		_over(w)


# ---------- frost

static func _frost(w: Dictionary) -> void:
	if w.legs.any(func(l): return l.at < 0): return
	var ice = w.s.ice
	if ice == null:
		if w.on.is_empty() or w.t - w.on[-1].t > K("frost").alone_for: _over(w)
		return
	if w.t < ice.till and _there(ice.h.e) and ice.h.e.frozen > 0: return
	ice.till = w.t
	Sound.play("hit_frost", ice.h.p, 0, 1.3)
	_over(w)


# ---------- sand

static func _mirage(w: Dictionary) -> void:
	var on: Array = w.on.filter(func(h): return _here(h.e))
	w.s.pairs = []
	for i in on.size():
		var e: Enemy = on[i].e
		var to = on[(i + 1) % on.size()].e if on.size() > 1 and e.tier != "boss" else null
		_forget(e)
		var body: Body = null
		if to == null:
			# (nobody there: a you made of sand, a couple of steps to one side)
			body = Body.new()
			body.team = "ally"
			body.storey = e.storey
			var out := e.position.direction_to(Run.P.position).rotated(1.15 * (1 if w.seed % 2 else -1))
			body.position = e.position + out * (K("sand").ghost + e.r)
		var m := {"on": to, "body": body, "from": Run.time, "till": Run.time + K("sand").lasts, "w": w, "p": e.position}
		e.set_meta("mirage", m)
		w.s.pairs.append([e, m])
	if w.s.pairs.is_empty(): _over(w)


static func _forget(e: Enemy) -> void:
	if not e.has_meta("mirage"): return
	var m: Dictionary = e.get_meta("mirage")
	_pours(m)
	e.remove_meta("mirage")
	# (with Seeking there may be another you waiting behind)
	var more: Array = m.get("more", []).filter(func(o): return not o.has("gone"))
	if more.is_empty() or e.hp <= 0: return
	more[0].more = more.slice(1)
	more[0].till = maxf(more[0].till, Run.time + ChainData.SEEK.waits)
	e.set_meta("mirage", more[0])
static func _pours(m: Dictionary) -> void:
	if m.has("gone"): return
	if m.body != null and is_instance_valid(m.body):
		m.p = m.body.position
		m.body.free()
	m.body = null
	m.gone = Run.time


## (Creatures.update) Whom it takes for you.
static func bait(e: Enemy, q: Body) -> Body:
	var m: Dictionary = e.get_meta("mirage")
	if Run.time > m.till or m.has("gone") or m.body == null and not _here(m.on):
		_forget(e)
		return q
	return m.body if m.body != null else m.on


## (Creatures.update) It has begun its blow: that one is for whoever it took for you.
static func misled(e: Enemy, lists: Array, had: Array) -> void:
	var m: Dictionary = e.get_meta("mirage")
	var on = m.on
	var own: float = K("sand").own
	var late := -1.0
	var any := false
	for i in lists.size():
		for k in range(had[i], lists[i].size()):
			var o: Dictionary = lists[i][k]
			any = true
			o.stray = e
			if i == 1 or o.get("kind", "") == "line": continue      # (those hurt their own by themselves: OrbWays)
			if o.get("kind", "") == "chain": o.took = {"x": o.x2, "y": o.y2}
			late = maxf(late, float(o.get("t", .4)))
	if not any: late = .8
	if on != null and late >= 0:
		var dmg := e.dmg * 1.3 * own
		Run.after(late, func():
			if _here(on) and is_instance_valid(e) and e.position.distance_to(on.position) < 320: Combat.deal(on, dmg, Color("#e8dcc0"), true))
	m.till = minf(m.till, Run.time + .25)


# ---------- steam

## (Combat.hit_enemy) Something of yours has struck one that is swollen.
static func struck(e: Enemy) -> void:
	if _bursting: return
	var m: Dictionary = e.get_meta("boil")
	if m.h.get("pop", -1.0) < 0: m.h.pop = m.w.t


static func _steam(w: Dictionary) -> void:
	var d := K("steam")
	for h in w.on:
		if h.has("burst"): continue
		if not is_instance_valid(h.e) or h.e.hp <= 0: h.pop = minf(h.get("pop", w.t), w.t) if h.get("pop", -1.0) >= 0 else w.t
		if h.get("pop", -1.0) < 0:
			if w.t - h.get("last", h.t) > d.lasts:
				h.burst = -1.0      # (it lets it go, and nothing happens)
				_cool(w, h)
			continue
		if w.t < h.pop: continue
		h.burst = w.t
		_cool(w, h)
		for o in w.on: if not o.has("burst") and o.get("pop", -1.0) < 0:
			o.pop = w.t + d.to_next
			o.by = h.p
		Sound.play("hit_steam", h.p, 4, .8)
		Run.shake = maxf(Run.shake, .1)
		_bursting = true
		for e in Run.enemies_near(h.p.x, h.p.y, d.blow * (1 + w.mods.area)):
			if not _here(e) or w.s.got.get(e, 0) >= d.most: continue
			w.s.got[e] = w.s.got.get(e, 0) + 1
			_hit(w, e, d.dmg[1] * (1 + ChainData.SEEK.swells * (h.get("n", 1) - 1)), {"again": true, "no_proc": true, "no_status": true})
		_bursting = false
	if not w.legs.any(func(l): return l.at < 0) and not w.on.any(func(h): return not h.has("burst")): _over(w)


static func _cool(w: Dictionary, h: Dictionary) -> void: if is_instance_valid(h.e) and h.e.has_meta("boil") and is_same(h.e.get_meta("boil").w, w): h.e.remove_meta("boil")


# ---------- light

## The threads there are now: [[from, to], ...]. The first, from where you cast it.
static func threads(w: Dictionary) -> Array:
	var out := []
	if w.s.has("nodes"):
		var N: Array = w.s.nodes.map(func(n): return ChainSeeker._node(n))
		for i in N.size(): out.append([w.o if i == 0 else N[i - 1], N[i]])
		if w.s.shut >= 0 and N.size() > 2: out.append([N[-1], N[0]])
		return out
	for i in w.on.size(): out.append([w.o if i == 0 else w.on[i - 1].p, w.on[i].p])
	if w.s.shut >= 0: out.append([w.on[-1].p, w.on[0].p])
	return out


## From the last back to the first, if there is a figure to close.
static func _close(w: Dictionary) -> void:
	if w.on.size() < 3 or w.seek: return
	var a: Vector2 = w.on[-1].p
	var b: Vector2 = w.on[0].p
	if a.distance_to(b) > K("light").shuts * (1 + w.mods.range) or not _here(w.on[0].e) or not _seen(a, w.on[0].e): return
	if not w.on.any(func(h): return absf((h.p - a).dot(a.direction_to(b).orthogonal())) > K("light").flat): return
	_leg(w, a, w.on[0].e, w.on.size(), {"closes": true, "again": true, "bend": 0.0})


static func _shuts(w: Dictionary) -> void:
	w.s.shut = w.t
	w.s.since = w.t
	Sound.play("hit_light", w.on[0].p, 4, .9)
	Run.shake = maxf(Run.shake, .1)
	var got: Array = w.on.map(func(h): return h.e)
	for e in _crossing(w): got.append(e)
	for e in got: if _here(e): _hit(w, e, K("light").dmg[2], {"again": true, "no_proc": true})


static func _crossing(w: Dictionary) -> Array:
	var all := threads(w)
	return Run.E.filter(func(e): return _here(e) and not w.met.has(e) and Storeys.reaches(maxi(0, w.storey), e) and all.any(func(q): return Hits.along(e, q[0].x, q[0].y, q[1].x, q[1].y, K("light").half) >= 0))


static func _light(w: Dictionary) -> void:
	for e in _crossing(w):
		if w.s.crossed.has(e): continue
		w.s.crossed[e] = w.t
		w.marks.append({"k": "burnt", "p": e.position, "r": e.r, "t": Run.time, "life": .4})
		_hit(w, e, K("light").dmg[1], {"again": true, "no_proc": true})
	if w.s.since >= 0 and w.t - w.s.since > K("light").lasts or w.on.is_empty() and not w.legs.any(func(l): return l.at < 0): _over(w)


# ---------- darkness

## (Combat.hit_enemy) What you do to one, those tied to it feel.
static func felt(e: Enemy, done: float) -> void:
	if done <= 0: return
	for w in Run.LINKS:
		if w.el != "dark" or w.plain or w.ended >= 0 or w.s.since < 0 or w.on.size() < 2 or not w.on.any(func(h): return is_same(h.e, e)): continue
		w.s.felt.append({"e": e, "t": Run.time})
		for h in w.on: if not is_same(h.e, e) and _here(h.e): Combat.deal(h.e, done * K("dark").shares, Color("#b78bff"), true, false)
		w.s.felt = w.s.felt.filter(func(f): return Run.time - f.t < .6)

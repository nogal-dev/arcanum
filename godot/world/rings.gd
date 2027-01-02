class_name Rings
## Your circling shields (v0.217, docs/escudos-giratorios.md; numbers in RingData, drawn by RingFX): three go round you by themselves; each stops a blow or is thrown, one at a time.
## Run.RINGS holds them: {el, c (their middle), of (whom they go round, if not you), t, life, ones: [{i, a (where it is), on ("on", "out" or "gone"), ...}], out (those thrown, and what they
## leave: {k, p, a, ...}), fx (what is only seen: {k, p, a, t, life, ...}), later ([when, what]), left (steam: blows still to stop), base, mods, tier, slot, storey, seed}.
## They are not your shield: what they stop is no block, and teaches nothing. Yours goes first, and with it up none is spent.

static var _was := [false, false, false, false]
static var _eaten := [false, false, false, false]
static var _round := -99.0      # (Second round: when it last brought three more)


static func K(el: String) -> Dictionary: return RingData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("ring", n)
static func rune(w: Dictionary, id: String) -> bool: return w.mods.get("runes", []).has(id)
static func haste(w: Dictionary) -> float: return clampf(1 + w.mods.get("speed", 0.0), .3, 3.0)
static func _here(e) -> bool: return is_instance_valid(e) and e is Enemy and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)
static func _blows() -> int: return K("steam").blows + (1 if M("Fourth shield") else 0)
static func many() -> int: return RingData.N + (1 if M("Fourth shield") else 0)
static func on(w: Dictionary) -> Array: return w.ones.filter(func(r): return r.on == "on")
static func live(w: Dictionary) -> bool: return w.ones.any(func(r): return r.on != "gone")
## How far out they go, and where one of them is.
static func R(w: Dictionary) -> float: return RingData.ROUND if w.of == null or not is_instance_valid(w.of) else maxf(RingData.ROUND, w.of.r + 26)
static func grown(w: Dictionary, r: Dictionary) -> float: return 1 - pow(1 - clampf((w.t - r.i * .1) / RingData.BORN, 0, 1), 3)
static func at(w: Dictionary, r: Dictionary) -> Vector2: return w.c + _dir(r.a) * R(w) * (.25 + .75 * grown(w, r))
## Plant: 0 green, 1 ripe, 2 rotten, and what lies between.
static func age(w: Dictionary) -> float:
	var x: float = w.t * haste(w)
	var d := K("plant")
	return clampf((x - d.ripe + .8) / .8, 0, 1) + clampf((x - d.rots + 1.2) / 1.2, 0, 1)


static func wipe() -> void:
	_was = [false, false, false, false]
	_eaten = [false, false, false, false]


# ---------- out they come

static func cast(el: String, base: float, mods: Dictionary, aim: Vector2) -> void:
	for w in Run.RINGS: _ends(w)      # (three at a time)
	var who = null
	if mods.get("runes", []).has("distance"):
		for e in Run.E:
			if _here(e) and e.position.distance_to(aim) < RingData.AIM + e.r and e.position.distance_to(Run.P.position) < RuneData.FAR * (1 + mods.get("range", 0.0)) + e.r and (who == null or e.position.distance_to(aim) < who.position.distance_to(aim)): who = e
	raise(el, base, mods, {"of": who})


static func raise(el: String, base: float, mods: Dictionary, more := {}) -> Dictionary:
	var P := Run.P
	var w := {"el": el, "c": P.position, "of": null, "t": 0.0, "life": RingData.LASTS + (RingData.LONGER if M("Long dance") else 0.0), "ones": [], "out": [], "fx": [], "later": [], "left": _blows(), "base": base, "mods": mods,
		"tier": int(mods.get("tier", 0)), "slot": int(mods.get("slot", -1)), "storey": Storeys.yours_now() if Storeys.on() else -1, "seed": randi() % 1000, "ticks": {}, "last": {}, "sooner": 0.0, "trails": 0, "shots": [], "threw": -9.0, "bound": {}}
	w.merge(more, true)
	if w.of != null: w.c = w.of.position
	var n: int = more.get("n", many())
	var a0: float = (P.aim - P.position).angle() + PI * .7
	for i in n: w.ones.append({"i": i, "a": a0 + i * TAU / n, "on": "on", "n": 0, "red": -1.0, "full": {}, "times": 0, "struck": -9.0})
	Run.RINGS.append(w)
	Sound.play("hit_" + el, w.c, -8, 1.2)
	return w


# ---------- what they stop

static func _owner(from: Dictionary):
	var by = from.get("by", from.get("owner"))
	return by if is_instance_valid(by) and by is Enemy else null


## Which one answers what comes from there.
static func _pick(w: Dictionary, a: float):
	var best = null
	var near := 99.0
	for r in on(w):
		if grown(w, r) < .6 or (w.el == "steam" and (w.left <= 0 or r.red >= 0)) or not r.full.is_empty(): continue
		var off: float = absf(wrapf(r.a - a, -PI, PI)) - (r.n * 10.0 if w.el == "steam" else 0.0)
		if off < near:
			near = off
			best = r
	return best


## (Combat.hit_player) How much of this reaches you: nothing, half of it, or all.
static func takes(dmg: float, _form, from: Dictionary) -> float:
	if from.get("hazard", false): return 1.0
	var by = _owner(from)
	if by == null and from.get("who", "") == "" and not from.has("kind") and not from.has("vx"): return 1.0
	if by != null and by.has_meta("masked"): return 0.0      # (it isn't after you)
	for w in Run.RINGS:
		if Run.time < w.get("breath", -9.0): return 0.0
		if w.of != null and not is_same(w.of, by): continue
		if w.of == null and w.c.distance_to(Run.P.position) > 30: continue
		if w.storey >= 0 and Storeys.on() and w.storey != Storeys.yours_now(): continue
		if by != null and is_same(w.last.get("by"), by) and w.t - w.last.t < RingData.SAME: return 0.0
		var o := _from(w, by, from)
		var r = _pick(w, (o - w.c).angle())
		if r == null: continue
		if from.has("arrow"): MarshArt.snap(from)
		_stop(w, r, dmg, by, from, (o - w.c).angle())
		return .5 if by != null and by.tier == "boss" and dmg >= by.dmg * RingData.GREAT else 0.0
	return 1.0


static func _from(w: Dictionary, by, from: Dictionary) -> Vector2:
	if w.of != null: return w.c + w.c.direction_to(Run.P.position) * 50      # (it leaves it, toward you)
	if from.has("vx"): return Vector2(from.x, from.y) - Vector2(from.vx, from.vy) * .2
	return by.position if by != null else Vector2(from.get("x", w.c.x), from.get("y", w.c.y - 1))


## (Spells.update_spells) One of their bolts, on its way to you: true if it goes no farther.
static func meets(p: Dictionary) -> bool:
	var P := Run.P
	if p.hit.has(P) or p.has("dud") or P.iframes > 0: return false
	if not Shields.guard.is_empty() and Shields.guard.n > 0 and Run.time < Shields.guard.till: return false
	if Run.shield.t > 0 and Run.shield_faces(p.x, p.y): return false
	var q := Vector2(p.x, p.y)
	var v := Vector2(p.vx, p.vy)
	for w in Run.RINGS:
		if w.storey >= 0 and int(p.get("storey", w.storey)) != w.storey: continue
		var far := q.distance_to(w.c)
		if w.of != null:
			if not is_same(w.of, _owner(p)) or far < R(w) - 12: continue
		else:
			if far > R(w) + p.r or v.dot(w.c - q) <= 0: continue
			if absf((w.c - q).cross(v.normalized())) > 20 + p.r: continue      # (it goes by)
		if takes(p.dmg, p.form, p) >= 1: continue
		p.hit.append(P)
		match w.el:
			"sand": p.merge({"dud": "falls", "life": .6}, true)
			"steam":
				v = v.bounce(w.c.direction_to(q)).rotated(Run.rand() * .7 - .35) * .7
				p.merge({"vx": v.x, "vy": v.y, "dud": "bounces", "life": .4, "pierce": 0}, true)
			_: p.life = 0.0
		return true
	return false


## (Mates.hurt) Light also covers whoever fights beside you.
static func halo(m: Mate, dmg: float, from: Vector2) -> bool:
	for w in Run.RINGS:
		if w.el != "light" or w.of != null or w.c.distance_to(m.position) > RingData.FAR: continue
		var r = _pick(w, (m.position - w.c).angle())
		if r == null: continue
		r.on = "gone"
		_fx(w, "opens", m.position + m.position.direction_to(from) * 30, (from - m.position).angle(), .95, {"who": m})
		m.hp = minf(m.max, m.hp + dmg * K("light").heal)
		Flames.put(m.position + Vector2(24, 18), 0, {})
		_after(w)
		return true
	return false


static func _plus(x: float) -> String:
	var gain := "+%d" % maxi(1, roundi(x))
	return gain


static func _fx(w: Dictionary, k: String, p: Vector2, a: float, life: float, more := {}) -> Dictionary:
	var f := {"k": k, "p": p, "a": a, "t": 0.0, "life": life, "seed": randi() % 1000}
	f.merge(more, true)
	w.fx.append(f)
	return f


static func _later(w: Dictionary, secs: float, what: Callable) -> void: w.later.append([w.t + secs, what])


static func _stop(w: Dictionary, r: Dictionary, dmg: float, by, from: Dictionary, a: float) -> void:
	var d := K(w.el)
	var P := Run.P
	var p: Vector2 = w.c + _dir(a) * R(w)
	var near: bool = by != null and not from.has("vx") and by.position.distance_to(w.c) < R(w) + by.r + 70
	var shot := {"el": from.get("el", "") if from.get("el", "") != "" else "steel", "r": clampf(float(from.get("r", 7.0)), 5, 11), "dmg": dmg}
	r.a = a
	r.struck = w.t
	w.last = {"by": by, "t": w.t}
	Sound.play("hit_" + w.el, p, -2, 1.05)
	Run.shake = maxf(Run.shake, .1)
	if M("Spoils"): P.mana = minf(P.max_mana, P.mana + RingData.SPOILS)
	if M("Ready again"): w.sooner += RingData.SOONER
	if M("Breather"): w.breath = Run.time + RingData.BREATH
	var spent := true
	match w.el:
		"fire":
			if near:
				_fx(w, "blast", p + _dir(a) * 8, a, .6, {"R": .8})
				_hit(w, by, d.stop, true)
			else: _fx(w, "blast", p, a, .5, {"R": .45})
		"water":
			if near:
				_bubble(w, by, d.floats, Vector2.ZERO)
				_fx(w, "pop", p, a, .6, {"R": .4})
			else:
				r.full = shot
				spent = false
		"earth":
			if near or w.shots.size() >= d.most:
				_fx(w, "crumble", p, a, 1.5, {"R": .9})
				if near:
					_hit(w, by, d.stop, true)
					if _here(by): Combat.shove(by, cos(a) * d.push, sin(a) * d.push)
			else:
				w.shots.append({"a": a, "t": w.t, "el": shot.el, "r": shot.r, "i": w.shots.size()})
				spent = false
		"wind":
			if near: _spin(w, by, d.stop, by.position, true)
			else: _fx(w, "twirl", p, a, .8, {"shot": shot})
			_fx(w, "whirl", p, a, .7, {"R": .75 if near else .48})
		"lightning":
			if by != null:
				_fx(w, "zap", p, a, .34, {"who": by, "to": by.position})
				_hit(w, by, d.stop, true)
		"steel":
			if near:
				_hit(w, by, d.stop, true)
				if _here(by):
					Combat.stun_e(by, d.open)
					Combat.shove(by, cos(a) * d.push, sin(a) * d.push)
			else:
				var to: Vector2 = by.position if by != null else p + _dir(a) * 200
				var v: Vector2 = p.direction_to(to) * d.back
				Run.PR.append(Spells.proj({"x": p.x, "y": p.y, "vx": v.x, "vy": v.y, "life": 1.3, "el": shot.el, "form": "orb", "dmg": dmg, "r": shot.r, "child": true, "homing": by != null, "mark": by, "turn": 6.0}))
			_fx(w, "broken", p, a, 1.0)
		"plant":
			var g := age(w)
			_fx(w, "scraps", p, a, .95, {"n": 0 if g < .5 else 1 if g < 1.5 else 2})
			if g >= .95 and g < 1.5:
				var heal: float = P.max * d.heal * (1 + RingData.SHARP if M("Sharp edge") else 1.0)
				P.hp = minf(P.max, P.hp + heal)
				Run.txt(P.x, P.y - 44, _plus(heal), "#9be07a")
				_fx(w, "juice", p, a, .9)
		"frost":
			_fx(w, "chips", p, a, .55, {"R": .6})
			if near:
				_hit(w, by, d.stop, true)
				if _here(by): Channels._slow(by, "arm", lerpf(1, d.slow, Combat.control(by, "move")), d.chills)
			_bits(w, a)
		"sand":
			if near:
				_hit(w, by, d.stop, true)
				if _here(by) and by.tier != "boss":
					Novas.cut(by)
					var side := a + (1.05 if Run.rand() < .5 else -1.05)
					by.kx = 0
					by.ky = 0
					by.set_meta("aloft", [Run.time, Run.time + .42, .9])
					Combat.shove(by, cos(side) * d.aside * 7, sin(side) * d.aside * 7)
					_fx(w, "grabs", p, a, .8, {"who": by})
					_later(w, .44, func():
						if not _here(by): return
						Combat.stun_e(by, d.down)
						Run.shake = maxf(Run.shake, .12)
						_fx(w, "fell", by.position, side, d.down + .3, {"R": .8}))
				else: _fx(w, "grains", p, a, .9)
			else: _fx(w, "palm", p, a, 1.0)
		"steam":
			spent = false
			r.n += 1
			w.left -= 1
			_fx(w, "puff", p + _dir(a) * 14, a, .8, {"R": .25 + .07 * r.n})
			if r.n >= d.blows: r.red = w.t
		"light":
			var heal: float = dmg * d.heal * (1 + RingData.SHARP if M("Sharp edge") else 1.0)
			P.hp = minf(P.max, P.hp + heal)
			_fx(w, "opens", p, a, .95)
			_later(w, .55, func(): Run.txt(P.x, P.y - 44, _plus(heal), "#ffe08a"))
			Flames.put(p, 0, {})
		"dark":
			_fx(w, "swallow", p, a, .8, {"i": r.i % 3})
			_through(w, by, dmg)
	# (Trail: at the feet of whoever struck, or where the shot ended)
	if spent or w.el == "steam": _trail(w, by.position if near else p)
	if spent:
		r.on = "gone"
		_after(w)


static func _trail(w: Dictionary, p: Vector2) -> void:
	if not rune(w, "trail") or w.trails >= RingData.TRAILS: return
	w.trails += 1
	Spells.trail(w.el, w.mods, p.x, p.y)


static func _hit(w: Dictionary, e, share: float, stops := false, opts := {}) -> void:
	if not is_instance_valid(e) or e.hp <= 0: return
	var o := {"form": "ring"}
	if w.el == "plant": o.no_status = true      # (its own would root them)
	o.merge(opts, true)
	var k := 1.0
	if stops: k = 1 + RingData.SHARP if M("Sharp edge") else 1.0
	elif M("Heavy hand"): k = 1 + RingData.HEAVY
	var had := Run.fx_ctx
	Run.fx_ctx = {"tier": w.tier, "el": w.el} if w.tier > 0 else {}
	Combat.hit_enemy(e, w.base * RingData.HIT * share * k / (1.3 if w.el == "earth" else 1.0), w.el, w.mods, o)
	Run.fx_ctx = had


static func _near(w: Dictionary, p: Vector2, far: float) -> Array: return Run.E.filter(func(e): return _here(e) and e.position.distance_to(p) < far + e.r and (w.storey < 0 or e.storey == w.storey))
static func _first(w: Dictionary, p: Vector2, far: float, skip := []):
	var l := _near(w, p, far).filter(func(e): return not skip.has(e))
	l.sort_custom(func(a, b): return a.position.distance_squared_to(p) < b.position.distance_squared_to(p))
	return l[0] if not l.is_empty() else null


# ---- water: shut up in a bubble, off the ground

static func _bubble(w: Dictionary, e, secs: float, v: Vector2) -> void:
	if not _here(e) or e.tier == "boss" or e.has_meta("borne"): return
	var s: float = secs * Combat.control(e, "stun")
	if s < .15: return
	Novas.cut(e)
	e.kx = 0
	e.ky = 0
	e.set_meta("aloft", [Run.time, Run.time + s, .55])
	w.out.append({"k": "bubble", "e": e, "p": e.position, "v": v, "t": 0.0, "till": s, "size": (e.r + 15) / 48.0})


# ---- wind: round and out

static func _spin(w: Dictionary, e, share: float, c: Vector2, stops := false) -> void:
	_hit(w, e, share, stops)
	if not _here(e) or e.tier == "boss" or e.has_meta("borne"): return
	var d := K("wind")
	Novas.cut(e)
	e.kx = 0
	e.ky = 0
	e.set_meta("aloft", [Run.time, Run.time + d.spins, .7, 1 if Run.rand() < .5 else -1])
	var out := Run.P.position.direction_to(e.position) if c.distance_to(e.position) < 4 else c.direction_to(e.position)
	_later(w, d.spins * .8, func():
		if not _here(e): return
		if e.has_meta("aloft"): e.remove_meta("aloft")
		Combat.shove(e, out.x * d.back * 7, out.y * d.back * 7)
		Crash.fling(e, Crash.HARD, w))


# ---- frost: what the broken ones leave

static func _bits(w: Dictionary, a: float) -> void:
	var s: Array = w.get_or_add("bits", [])
	for i in K("frost").bits: s.append({"a": a + (i - 1) * .5, "t": w.t, "from": w.c + _dir(a + (i - 1) * .5) * (R(w) + 16 + 8 * i), "had": {}, "j": s.size()})


static func bit_at(w: Dictionary, s: Dictionary) -> Vector2:
	var q := smoothstep(0, 1, clampf((w.t - s.t - .16) / .56, 0, 1))
	var in_: Vector2 = w.c + _dir(s.a) * (K("frost").in + 2 * sin(w.t * 2.7 + s.j * 1.9))
	return s.from.lerp(in_, q)


static func _cuts(w: Dictionary, dt: float) -> void:
	var l: Array = w.get("bits", [])
	var n := l.size()
	for i in n:
		var s: Dictionary = l[i]
		var want: float = l[0].a + i * TAU / n if i > 0 else s.a
		s.a += (RingData.TURNS * 1.15 * haste(w) + clampf(wrapf(want - s.a, -PI, PI) * 4, -3, 3)) * dt
		if w.t - s.t < .7: continue
		var p := bit_at(w, s)
		for e in Run.E:
			if not _here(e) or s.had.has(e) or not Hits.touch(e, p.x, p.y, 9): continue
			s.had[e] = true
			_hit(w, e, K("frost").shard, true, {"no_proc": true, "again": true})


# ---- darkness: out through somebody else's shadow

static func _through(w: Dictionary, by, dmg: float) -> void:
	var d := K("dark")
	var to = _first(w, by.position if by != null else w.c, d.takes, [by])
	if to == null: to = by
	if to == null: return
	var side: Vector2 = to.position + _dir(Run.rand() * TAU) * (to.r + 22)
	_fx(w, "fist", side, (to.position - side).angle(), 1.2, {"who": to})
	_later(w, d.out, func(): if _here(to):
		_hit(w, to, dmg / maxf(.01, w.base * RingData.HIT), true)
		if _here(to): Combat.shove(to, side.direction_to(to.position).x * 200, side.direction_to(to.position).y * 200))


## (Creatures.update) Whoever wears the mask goes for its own.
static func masked(e: Enemy, dt: float, zone: Zone) -> bool:
	var m: Dictionary = e.get_meta("masked")
	if Run.time >= m.till or e.hp <= 0:
		e.remove_meta("masked")
		e.cd = maxf(e.cd, .6)
		return false
	if e.stun > 0 or e.frozen > 0 or e.has_meta("aloft"): return false
	e.cd = maxf(e.cd, .6)
	var to = null
	for o in Run.E:
		if _here(o) and o != e and Storeys.together(o, e) and o.position.distance_to(e.position) < K("dark").takes and (to == null or o.position.distance_to(e.position) < to.position.distance_to(e.position)): to = o
	if to == null:
		# (alone: itself, once)
		if Run.time >= m.next:
			if m.n == 0: _claws(e, e, m)
			m.till = Run.time + .4
			m.next = INF
		e.move(dt, Vector2.ZERO, zone)
		return true
	var v: Vector2 = to.position - e.position
	e.rotation_face = lerp_angle(e.rotation_face, v.angle(), minf(1, dt * 9))
	if v.length() > e.r + to.r + 14: e.move(dt, Creatures.steer(e, v.normalized(), zone) * maxf(e.sp, 80) * 1.7 * Combat.speed_factor(e, true), zone)
	else:
		e.move(dt, Vector2.ZERO, zone)
		if Run.time >= m.next:
			m.next = Run.time + K("dark").again
			_claws(e, to, m)
	return true


static func _claws(e: Enemy, to: Enemy, m: Dictionary) -> void:
	m.n += 1
	m.hit = Run.time
	Sound.play("hit_dark", to.position)
	m.marks.append([to.position - e.position.direction_to(to.position) * to.r * .5, Run.time])
	Combat.deal(to, e.dmg * K("dark").hits, Color("#b78bff"), true)
	if to != e and _here(to):
		to.aggro = true
		var v := e.position.direction_to(to.position) * 190
		Combat.shove(to, v.x, v.y)


# ---------- throwing one

## (GameWorld) The key that raised them, pressed again.
static func button(i: int, down: bool) -> bool:
	var pressed: bool = down and not _was[i]
	_was[i] = down
	if not down: _eaten[i] = false
	if _eaten[i]: return true
	var out := Run.RINGS.filter(func(w): return w.slot == i and live(w))
	if out.is_empty(): return false
	if pressed and Run.P.stun <= 0 and Run.P.frozen <= 0 and Run.shield.t <= 0:
		for w in out:
			if w.t < RingData.LEAST or w.t - w.threw < RingData.EVERY: continue
			throw(w, Waves.aim if Waves.aim != Vector2.ZERO else Run.P.aim)
			_eaten[i] = true
	return down


static func throw(w: Dictionary, aim: Vector2, who = null) -> void:
	var P := Run.P
	var way: float = (aim - w.c).angle() if aim.distance_to(w.c) > 6 else P.velocity.angle()
	var r = null
	for q in on(w): if r == null or absf(wrapf(q.a - way, -PI, PI)) < absf(wrapf(r.a - way, -PI, PI)): r = q
	if r == null:
		if w.el == "frost" and not w.get("bits", []).is_empty(): _all_bits(w, aim, way)
		return
	var d := K(w.el)
	var from := at(w, r)
	w.threw = w.t
	r.on = "gone"
	# (straight to where you aim; what is too near is only a direction)
	var a: float = (aim - from).angle() if aim.distance_to(w.c) > R(w) + 40 else way
	Sound.play("cast", from)
	if w.el != "wind":      # (with a rock in between, it leaves from you)
		for i in 9:
			if Run.zone.blocks_magic(from.lerp(w.c + _dir(a) * R(w), i / 8.0), 8, w.storey):
				from = w.c + _dir(a) * 14
				break
	if w.el == "wind":
		_leap(w, from)
		_after(w)
		return
	var q := {"k": w.el, "p": from, "from": from, "a": a, "a0": r.a, "d": 0.0, "t": 0.0, "far": RingData.FAR * (1 + w.mods.get("range", 0.0)) * (1 + RingData.ARM if M("Long arm") else 1.0), "on": -1.0, "i": r.i, "had": [], "k_": 1.0, "aim": aim, "who": who, "seed": randi() % 1000}
	match w.el:
		"fire": q.n = clampi(2 - on(w).size(), 0, 2)
		"water": q.full = r.full
		"earth":
			q.shots = w.shots
			for s in w.shots: s.at = shot_at(w, s)
			w.shots = []
		"steel":
			r.times += 1
			r.on = "out"
			q.merge({"r": r, "last": r.times >= 2, "n": 0, "to": null}, true)
		"plant": q.n = clampi(roundi(age(w)), 0, 2)
		"frost":
			q.bits = w.get("bits", [])
			for s in q.bits: s.at = bit_at(w, s)
			w.bits = []
		"steam":
			q.n = mini(r.n, 3)
			if r.red < 0: w.left = maxi(0, w.left - 1)
		"light": q.far = minf(q.far, maxf(aim.distance_to(from), 60)) if who == null else q.far
	if rune(w, "gemini"):
		q.k_ = RuneData.TWIN_K
		var other := q.duplicate(true) if w.el != "steel" else q.duplicate()
		if w.el == "steel": other.merge({"r": {}, "last": true, "had": []}, true)
		if other.has("shots"): other.shots = []
		if other.has("bits"): other.bits = []
		other.a += RuneData.TWIN_A * 1.6
		q.a -= RuneData.TWIN_A * 1.6
		w.out.append(other)
	w.out.append(q)
	_after(w)


## Frost, with no flake left: the splinters by themselves, each to one of those who are there.
static func _all_bits(w: Dictionary, aim: Vector2, way: float) -> void:
	var l: Array = w.bits
	for s in l: s.at = bit_at(w, s)
	w.bits = []
	w.threw = w.t
	w.out.append({"k": "frost", "bare": true, "p": w.c, "from": w.c, "a": way, "a0": way, "d": 0.0, "t": 0.0, "far": RingData.FAR * (1 + w.mods.get("range", 0.0)), "on": -1.0, "i": 0, "had": [], "k_": 1.0, "aim": aim, "who": null, "seed": w.seed, "bits": l})
	_after(w)


## Wind: it is you who goes.
static func _leap(w: Dictionary, from: Vector2) -> void:
	var P := Run.P
	var d := K("wind")
	var v: Vector2 = P.move.normalized() if P.move.length() > .1 else (P.aim - P.position).normalized()
	# (Step: toward where you aim, and farther)
	var far: float = d.leaps * (1.5 if rune(w, "step") else 1.0)
	if rune(w, "step"): v = (P.aim - P.position).normalized()
	var was := P.position
	w.out.append({"k": "wind", "p": was, "a": v.angle(), "t": 0.0, "had": [], "on": 0.0, "k_": RuneData.TWIN_K if rune(w, "gemini") else 1.0, "from": from})
	if rune(w, "gemini"): w.out.append({"k": "wind", "p": was + v * d.leaps, "a": v.angle(), "t": 0.0, "had": [], "on": 0.0, "k_": RuneData.TWIN_K, "from": from})
	_fx(w, "gust", was, v.angle(), .6)
	_trail(w, was)
	if P.ride.is_empty() and not Tide.aboard() and not Grip.busy():
		P.kx += v.x * far * 7
		P.ky += v.y * far * 7
		P._own += v * far * 7
		P.iframes = maxf(P.iframes, .35)


## One has gone: is there any left?
static func _after(w: Dictionary) -> void:
	if live(w) or w.has("over") or not w.get("bits", []).is_empty(): return
	if M("Second round") and not w.has("echo") and Run.time - _round > RingData.ROUND_EVERY:
		_round = Run.time
		var l: Array = w.ones.map(func(r): return {"i": r.i, "a": r.a, "on": "on", "n": 0, "red": -1.0, "full": {}, "times": 0, "struck": -9.0})
		w.ones = l
		w.left = _blows()
		w.life += w.t
		w.t = 0.0
		for f in w.later: f[0] = .3
		return
	w.over = w.t
	if w.has("echo"): return
	if w.slot >= 0:
		var s: Dictionary = Save.d.slots[w.slot]
		if s.form == "ring" and s.el == w.el: Run.cds[w.slot] = maxf(.5, Spells.cooldown_of(w.el, "ring") - w.sooner)
	if rune(w, "resonance"):
		var el: String = w.el
		var base: float = w.base
		var mods: Dictionary = w.mods
		var of = w.of
		Run.after(RuneData.ECHO_T, func(): raise(el, base * RuneData.ECHO_K, mods, {"echo": true, "life": RingData.ECHO, "n": 1, "of": of if _here(of) else null}))


## Their time is up, or three more come.
static func _ends(w: Dictionary) -> void:
	for r in w.ones:
		if r.on != "on": continue
		if M("Parting shot") and w.el != "wind" and not w.has("echo"):
			var e = _first(w, w.c, RingData.FAR)
			if e != null:
				throw(w, e.position, e)
				continue
		_fx(w, "goes", at(w, r), r.a, .35, {"i": r.i, "n": r.n, "age": age(w)})
		r.on = "gone"
	for s in w.get("bits", []): _fx(w, "chips", bit_at(w, s), 0, .4, {"R": .2})
	w.bits = []
	w.shots = []
	_after(w)


# ---------- while they go round

static func shot_at(w: Dictionary, s: Dictionary) -> Vector2:
	var q := smoothstep(0, 1, clampf((w.t - s.t) / .5, 0, 1))
	return w.c + _dir(s.a) * (R(w) + lerpf(4, 20 + 4 * (s.i % 3), q))


static func update(dt: float) -> void:
	for q in Save.d.slots: if q.get("form") == "ring" and q.get("el"): RingFX.ready(q.el)
	if Run.RINGS.is_empty(): return
	for w in Run.RINGS:
		w.t += dt
		Storeys.acting = w.storey
		# (round you, or round whoever it is; if that one falls, they come back)
		if w.of != null and not _here(w.of): w.of = null
		var c: Vector2 = w.of.position if w.of != null else Run.P.position
		w.c = c if w.c.distance_to(c) < 900 * dt + 3 or w.t < .1 or (w.of == null and not w.has("home")) else w.c.move_toward(c, 900 * dt)
		if w.of != null: w.home = true
		elif w.c == c: w.erase("home")
		if live(w):
			if w.slot >= 0 and not w.has("echo"): Run.cds[w.slot] = 0.0
			_turn(w, dt)
			if w.t >= w.life and w.ones.any(func(r): return r.on == "on"): _ends(w)
		elif not w.get("bits", []).is_empty() and w.t >= w.life: _ends(w)
		if not w.get("bits", []).is_empty(): _cuts(w, dt)
		for s in w.shots: s.a += 3.1 * dt * (1 - .08 * s.i)
		for f in w.later.duplicate():
			if w.t >= f[0]:
				w.later.erase(f)
				f[1].call()
		for q in w.out.duplicate():
			q.t += dt
			_goes(w, q, dt)
			if q.has("done"): w.out.erase(q)
		if w.el == "lightning": _cables(w, dt)
		if w.el == "steam":
			for r in on(w): if r.red >= 0 and w.t - r.red > K("steam").red:
				r.on = "gone"
				_bursts(w, at(w, r), 3, 0.0, K("steam").self)
				_after(w)
		for f in w.fx: f.t += dt
		w.fx = w.fx.filter(func(f): return f.t < f.life)
	Storeys.acting = -1
	Run.RINGS = Run.RINGS.filter(func(w): return live(w) or not w.get("bits", []).is_empty() or not w.out.is_empty() or not w.fx.is_empty() or not w.later.is_empty())


static func _turn(w: Dictionary, dt: float) -> void:
	var l := on(w)
	if l.is_empty(): return
	var n := l.size()
	# evenly apart, whoever is left
	var mean := 0.0
	for k in n: mean += wrapf(l[k].a - l[0].a - k * TAU / n, -PI, PI)
	mean /= n
	var called := _threats(w)
	var go := {}
	for q in called:
		var r = _pick(w, q[0])
		if r != null and not go.has(r.i): go[r.i] = q
	for k in n:
		var r: Dictionary = l[k]
		if go.has(r.i):
			var q: Array = go[r.i]
			r.a += wrapf(q[0] - r.a, -PI, PI) * minf(1, dt / maxf(q[1] - .05, dt) * 1.5)
			r.called = w.t
		else:
			var want: float = l[0].a + mean + k * TAU / n
			r.a += RingData.TURNS * haste(w) * dt + wrapf(want - r.a, -PI, PI) * (1 - exp(-4 * dt))


## What is about to land on you: [from where, in how long].
static func _threats(w: Dictionary) -> Array:
	var l := []
	for p in Run.PR:
		if p.team != "enemy" or p.has("dud") or p.hit.has(Run.P) or w.of != null: continue
		var q := Vector2(p.x, p.y)
		var v := Vector2(p.vx, p.vy)
		if v.length() < 20 or v.dot(w.c - q) <= 0 or absf((w.c - q).cross(v.normalized())) > 24 + p.r: continue
		var secs: float = maxf(0, q.distance_to(w.c) - R(w)) / v.length()
		if secs < RingData.LEAD: l.append([(q - w.c).angle(), secs])
	for t in Run.TE:
		if t.t > RingData.LEAD or t.get("hazard", false) or (w.of != null and not is_same(t.get("by"), w.of)): continue
		var hits: bool = Hits.you_along(t.x, t.y, t.x2, t.y2, t.w) >= 0 if t.kind == "line" else Hits.you_touch(t.x, t.y, t.r) if t.kind == "ring" else Vector2(t.x, t.y).distance_to(Run.P.position) < t.r
		if hits: l.append([(_from(w, _owner(t), t) - w.c).angle(), t.t])
	return l


## Lightning: whoever touches the cables, those round you and those of the ones you have thrown.
static func lines(w: Dictionary) -> Array:
	var stuck: Array = w.out.filter(func(q): return q.k == "lightning" and q.on >= 0)
	var l := []
	for i in stuck.size():
		l.append([Run.P.position, stuck[i].p, stuck[i]])
		if i > 0: l.append([stuck[i - 1].p, stuck[i].p, stuck[i]])
	return l


static func _cables(w: Dictionary, dt: float) -> void:
	var d := K("lightning")
	w.tick = w.get("tick", 0.0) - dt
	if w.tick > 0: return
	w.tick = d.every
	var l := lines(w)
	var round_: bool = on(w).size() > 1 and w.t > .6
	for e in Run.E:
		if not _here(e) or (w.storey >= 0 and e.storey != w.storey): continue
		var k := 0.0
		if round_ and absf(e.position.distance_to(w.c) - R(w)) < e.r + d.near: k = 1.0
		for q in l:
			if k > 0: break
			if Geometry2D.get_closest_point_to_segment(e.position, q[0], q[1]).distance_to(e.position) < e.r + d.near: k = q[2].k_
		if k > 0:
			_hit(w, e, d.cable * d.every * k, false, {"no_proc": true, "again": w.ticks.has(e)})
			w.ticks[e] = w.t


# ---------- those you have thrown

static func _goes(w: Dictionary, q: Dictionary, dt: float) -> void:
	var d := K(w.el)
	match q.k:
		"bubble": return _floats(w, q)
		"wind": return _stays(w, q, dt)
		"steel": return _bounces(w, q, dt)
	if q.on >= 0: return _holds(w, q, dt)
	var v: float = d.v * haste(w) * (1 + RingData.ARM if M("Long arm") else 1.0) * (.35 + .65 * minf(1, q.t * 6))
	_seeks(w, q, dt)
	var to: Vector2 = q.p + _dir(q.a) * v * dt
	q.d += v * dt
	if Run.zone.blocks_magic(to, 8, w.storey): return _lands(w, q, null)
	q.p = to
	for e in Run.E:
		if not _here(e) or not Hits.touch(e, q.p.x, q.p.y, d.r) or (w.storey >= 0 and e.storey != w.storey): continue
		if w.of != null and is_same(e, w.of) and q.d < 20: continue
		return _lands(w, q, e)
	# (somebody in trouble feels it too)
	for e in Run.E:
		if e.hp > 0 and e.trouble != "" and not q.had.has(e) and Hits.touch(e, q.p.x, q.p.y, d.r):
			q.had.append(e)
			_hit(w, e, d.dmg[mini(q.get("n", 0), d.dmg.size() - 1)] * q.k_)
			return _lands(w, q, null)
	if q.d >= q.far: _lands(w, q, null)


static func _seeks(w: Dictionary, q: Dictionary, dt: float) -> void:
	var to = q.who if _here(q.who) else null
	if to == null:
		if not rune(w, "seeking"): return
		var best := 9e9
		for e in _near(w, q.p, RingData.SEEKS):
			if q.had.has(e): continue
			var off := absf(wrapf((e.position - q.p).angle() - q.a, -PI, PI))
			if off > 1.7: continue
			var far: float = e.position.distance_to(q.p) * (1 + off)
			if far < best:
				best = far
				to = e
	if to == null: return
	q.a += clampf(wrapf((to.position - q.p).angle() - q.a, -PI, PI), -7 * dt * haste(w), 7 * dt * haste(w))
	if w.el == "light": q.far = maxf(q.far, q.d + to.position.distance_to(q.p))


static func _lands(w: Dictionary, q: Dictionary, e) -> void:
	var d := K(w.el)
	var P := Run.P
	var p: Vector2 = q.p
	var k: float = q.k_
	q.done = true
	Sound.play("hit_" + w.el, p)
	Sight.noise(p, w.el)
	_trail(w, p)
	match w.el:
		"fire":
			var far: float = d.wide[q.n] * (1 + w.mods.get("area", 0.0))
			_fx(w, "blast", p, q.a, .6 + .25 * q.n, {"R": far / RingData.SQ, "burns": true})
			Run.shake = maxf(Run.shake, [.12, .2, .4][q.n])
			for o in _near(w, p, far): _hit(w, o, d.dmg[q.n] * k * (1.0 if is_same(o, e) else d.near), false, {} if is_same(o, e) else {"no_proc": true})
		"water":
			_fx(w, "pop", p, q.a, 1.2, {"R": .5})
			if e != null:
				_hit(w, e, (d.dmg[0] + (0.0 if q.full.is_empty() else d.more)) * k)
				_bubble(w, e, d.drifts, _dir(q.a) * d.speed)
		"earth":
			_fx(w, "crumble", p, q.a, 1.6, {"R": 1.0})
			if e != null:
				_hit(w, e, d.dmg[0] * k)
				if _here(e): Combat.shove(e, cos(q.a) * 300, sin(q.a) * 300)
			for i in q.shots.size():
				var s: Dictionary = q.shots[i]
				_fx(w, "after", s.at, q.a, .12 + .1 * i, {"shot": s, "to": p, "who": e})
				if e != null: _later(w, .12 + .1 * i, func(): if _here(e): _hit(w, e, d.more * k, false, {"again": true, "no_proc": true}))
		"lightning":
			if e != null: _hit(w, e, d.dmg[0] * k)
			q.erase("done")
			q.on = 0.0
			q.e = e if _here(e) else null
		"plant":
			_fx(w, "scraps", p, q.a, .95, {"n": q.n})
			if q.n == 2:
				var far: float = d.wide * (1 + w.mods.get("area", 0.0))
				_fx(w, "spores", p, q.a, 3.0, {"R": far / RingData.SQ})
				for o in _near(w, p, far):
					if is_same(o, e): _hit(w, o, d.dmg[2] * k)
					for i in d.doses: Poison.dose(o, w.base * RingData.HIT * d.dose * k * (1 + w.mods.get("dmg", 0.0)), d.doses)
			else:
				_fx(w, "splash", p, q.a, 1.6, {"n": q.n})
				if e != null: _hit(w, e, d.dmg[q.n] * k)
		"frost": _shatters(w, q, e)
		"sand":
			if e == null or e.tier == "boss" or e.has_meta("borne"):
				if e != null: _hit(w, e, d.dmg[0] * k)
				_fx(w, "grains", p, q.a, .9)
			else:
				_hit(w, e, d.dmg[0] * k)
				if not _here(e):
					_fx(w, "grains", p, q.a, .9)
					return
				Novas.cut(e)
				q.erase("done")
				q.on = 0.0
				q.e = e
				e.kx = 0
				e.ky = 0
				e.set_meta("aloft", [Run.time, Run.time + d.holds * 2, .8])
		"steam": _bursts(w, p, q.n, q.a, d.dmg[q.n] * k)
		"light":
			q.erase("done")
			q.on = 0.0
			if e != null: q.p = e.position
		"dark":
			if e == null: _fx(w, "smoke", p, q.a, .75, {"R": .5})
			else:
				_hit(w, e, d.dmg[0] * k)
				_fx(w, "smoke", p, q.a, .5, {"R": .35})
				if _here(e) and d.wears.has(e.tier):
					Novas.cut(e)
					e.set_meta("masked", {"from": Run.time, "till": Run.time + d.wears[e.tier], "next": Run.time + d.first, "n": 0, "hit": -9.0, "i": q.i % 3, "marks": []})
	if rune(w, "step") and e != null and not w.has("echo"): Spells.step_to(w.mods, p + (P.position - p).limit_length(40))


## Steam: to pieces, whoever is near.
static func _bursts(w: Dictionary, p: Vector2, n: int, a: float, share: float) -> void:
	var d := K("steam")
	var far: float = d.wide[n] * (1 + w.mods.get("area", 0.0))
	_fx(w, "pot", p, a, 1.5, {"R": far / RingData.SQ, "hot": n >= 3})
	Run.shake = maxf(Run.shake, .1 + .1 * n)
	Sound.play("hit_steam", p, 2, .8)
	for o in _near(w, p, far):
		_hit(w, o, share)
		if n >= 2 and _here(o):
			var v: Vector2 = p.direction_to(o.position) * d.push
			Combat.shove(o, v.x, v.y)


## Frost: the flake on the first one, and each splinter on one of those who are there.
static func _shatters(w: Dictionary, q: Dictionary, e) -> void:
	var d := K("frost")
	var far: float = d.wide * (1 + w.mods.get("area", 0.0))
	var there := _near(w, q.p, far)
	if e != null:
		there.erase(e)
		there.push_front(e)
		if not q.has("bare"): _hit(w, e, d.dmg[0] * q.k_)
	_fx(w, "chips", q.p, q.a, .55, {"R": .9})
	var many_: int = q.bits.size()
	if many_ >= d.six: _fx(w, "rime", q.p, q.a, 2.2, {"R": far / RingData.SQ})
	for i in many_:
		var s: Dictionary = q.bits[i]
		var to = there[i % there.size()] if not there.is_empty() else null
		_fx(w, "after", s.at, q.a, .1 + .055 * i, {"bit": i, "to": q.p + _dir(i * TAU / many_) * 24, "who": to})
		if to != null: _later(w, .1 + .055 * i, func(): if _here(to): _hit(w, to, d.shard * q.k_, false, {"again": true, "no_proc": true}))
	if many_ >= d.six:
		_later(w, .12, func(): for o in there: if _here(o): Combat.freeze_e(o, d.ices))


## Those that stay a while where they landed.
static func _holds(w: Dictionary, q: Dictionary, dt: float) -> void:
	var d := K(w.el)
	q.on += dt
	match w.el:
		"lightning":
			if q.e != null:
				if _here(q.e): q.p = q.e.position
				else: q.e = null
			if q.on > d.stays or q.p.distance_to(Run.P.position) > 14 * RingData.SQ: q.done = true
		"sand":
			var e = q.e
			if not _here(e):
				_fx(w, "grains", q.p, q.a, .9)
				q.done = true
				return
			var aim: Vector2 = Waves.aim if Waves.aim != Vector2.ZERO else Run.P.aim
			if q.who != null or w.has("echo"): aim = e.position + _dir(q.a) * 300
			var way: float = (aim - e.position).angle() if aim.distance_to(e.position) > 8 else q.a
			q.turn = lerp_angle(q.get("turn", q.a), way, 1 - exp(-9 * dt))
			q.p = e.position
			if q.on >= d.holds:
				var far: float = clampf(aim.distance_to(e.position), 1.5 * RingData.SQ, d.hurls) * (1.0 if e.tier == "normal" else .5)
				if e.has_meta("aloft"): e.remove_meta("aloft")
				Combat.shove(e, cos(way) * far * 7, sin(way) * far * 7)
				Crash.fling(e, Crash.HARD, w)
				_fx(w, "grains", q.p, way, .9)
				q.done = true
		"light":
			if q.on >= d.opens + d.falls and not q.has("shut"):
				q.shut = true
				Run.shake = maxf(Run.shake, .2)
				for o in _near(w, q.p, d.wide * (1 + w.mods.get("area", 0.0))):
					_hit(w, o, d.dmg[0] * q.k_)
					if _here(o): Combat.root_e(o, d.roots)
			if q.on > d.opens + d.falls + .8: q.done = true


static func _floats(w: Dictionary, q: Dictionary) -> void:
	var e = q.e
	if _here(e) and q.t < q.till:
		q.p = e.position
		if q.v != Vector2.ZERO:
			e.kx = q.v.x
			e.ky = q.v.y
		return
	q.done = true
	if _here(e) and e.has_meta("aloft"): e.remove_meta("aloft")
	_fx(w, "pop", q.p, 0, 1.6, {"R": q.size})
	Sound.play("hit_water", q.p, -6)


## Wind: the whirl that stays where you were.
static func _stays(w: Dictionary, q: Dictionary, _dt: float) -> void:
	var d := K("wind")
	if q.t > d.stays:
		q.done = true
		return
	if q.t < .15 or q.t > d.stays - .25: return
	for e in Run.E:
		if not _here(e) or q.had.has(e) or e.position.distance_to(q.p) > d.takes + e.r * .5: continue
		q.had.append(e)
		_spin(w, e, d.dmg[0] * q.k_, q.p)


## Steel: from one to the next, and back to you.
static func _bounces(w: Dictionary, q: Dictionary, dt: float) -> void:
	var d := K("steel")
	var v: float = d.v * haste(w) * (1 + RingData.ARM if M("Long arm") else 1.0)
	if q.get("rest", 0.0) > 0:
		q.rest -= dt
		return
	if q.has("home"):
		var c: Vector2 = Run.P.position
		var left: float = maxf(.05, d.home / haste(w) - q.t)
		q.p = q.p.move_toward(c, maxf(v, q.p.distance_to(c) / left) * dt)
		q.a = (c - q.p).angle()
		if q.p.distance_to(c) < RingData.ROUND + 4:
			q.done = true
			if q.r.get("on", "") == "out":
				q.r.on = "on"
				q.r.a = (q.p - c).angle()
				if w.t >= w.life: _ends(w)
		return
	if q.to == null: _seeks(w, q, dt)
	elif q.to is Vector2:      # (past it, to come back at the same one)
		if q.p.distance_to(q.to) < 12: q.to = q.again if _here(q.again) else null
	elif not _here(q.to): q.to = null
	if q.to != null: q.a = ((q.to if q.to is Vector2 else q.to.position) - q.p).angle()
	var to: Vector2 = q.p + _dir(q.a) * v * dt
	q.d += v * dt
	if Run.zone.blocks_magic(to, 8, w.storey): return _home(w, q)
	q.p = to
	for e in Run.E:
		if not _here(e) or not Hits.touch(e, q.p.x, q.p.y, d.r) or (q.to != null and not is_same(e, q.to)) or (w.storey >= 0 and e.storey != w.storey): continue
		q.n += 1
		q.rest = .06
		q.had.append(e)
		_fx(w, "sparks", q.p + _dir(q.a) * 12, q.a, .3)
		_hit(w, e, d.dmg[0] * q.k_, false, {"again": q.n > 1, "no_proc": q.n > 1})
		Sound.play("hit_steel", q.p, -2, .95 + .1 * q.n)
		if q.n == 1 and rune(w, "step"): Spells.step_to(w.mods, q.p + (Run.P.position - q.p).limit_length(40))
		if q.n >= d.bounces: return _home(w, q)
		var next = null
		for o in _near(w, q.p, d.hops): if not q.had.has(o) and Waves._sees(w, q.p, o.position) and (next == null or o.position.distance_to(q.p) < next.position.distance_to(q.p)): next = o
		if next == null:      # (no new one: back at the nearest other, or at this one again)
			for o in _near(w, q.p, d.hops): if not is_same(o, e) and (next == null or o.position.distance_to(q.p) < next.position.distance_to(q.p)): next = o
		if next != null: q.to = next
		elif _here(e):
			q.again = e
			var L: float = Lances._free(q.p, _dir(q.a), 1.6 * RingData.SQ + e.r, w.storey)
			q.to = q.p + _dir(q.a) * maxf(14, L - 10)
		else: return _home(w, q)
		return
	# (somebody in trouble feels it too)
	for e in Run.E: if e.hp > 0 and e.trouble != "" and not q.had.has(e) and Hits.touch(e, q.p.x, q.p.y, d.r):
		q.had.append(e)
		_hit(w, e, d.dmg[0] * q.k_)
		return _home(w, q)
	if q.d >= q.far * (1.0 if q.n == 0 else 3.0): _home(w, q)


static func _home(w: Dictionary, q: Dictionary) -> void:
	_trail(w, q.p)
	if not q.last:
		q.home = true
		return
	q.done = true
	_fx(w, "broken", q.p, q.a, 1.0)
	if not q.r.is_empty():
		q.r.on = "gone"
		_after(w)

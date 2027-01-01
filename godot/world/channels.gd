class_name Channels
## Your channels while you hold them, and what is left of them when you let go (v0.181, docs/canalizaciones.md, numbers in ChannelData, drawn by ChannelFX).
## Run.CHANS holds them: {el, o (where you are), a and way (where to), aim (the very spot), t, ended (when you let go, or -1), full (how far it may get), R (how far it
## has), end (where what is seen ends), rows ([[whom, share], ...]: whom it is hurting, the main one first), s (each element's own), ...}. Creatures' channels are their own.
## What isn't a creature (a commission's glass, a wedge, a wall of ice) is only reached along the middle of it, and nothing of the element's own happens there.

static var pressure := -9.0      # (steam: when its last cannon shot was)
static var breathing := false    # (frost: it freezes in its own time, whatever mastery says)
static var slam := -9.0          # (when the book last clapped shut by itself, and in which element)
static var slam_el := "sand"


static func K(el: String) -> Dictionary: return ChannelData.KINDS[el]
static func _ease(q: float) -> float:
	q = clampf(q, 0, 1)
	return q * q * (3 - 2 * q)
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and e.trouble == "" and not (e.sunk and not e.has_meta("entombed"))
static func _reach(e: Enemy) -> bool: return Storeys.reaches(Storeys.yours_now(), e)
static func tip(w: Dictionary) -> Vector2: return w.get("tip", w.o + w.way * w.end)


## (Spells.hold_slot) A frame of holding it. `per`: the mana it costs a second.
static func hold(ch: Dictionary, el: String, base: float, mods: Dictionary, to: Vector2, dt: float, per: float) -> void:
	var w: Dictionary = ch.get("w", {})
	if w.is_empty() or w.ended >= 0 or w.el != el or not Run.CHANS.any(func(o): return is_same(o, w)):
		if not w.is_empty() and w.ended < 0: _let_go(w)
		var P := Run.P
		var from: Vector2 = Spells._free_point(Spells.far_point(to, mods)) if mods.get("runes", []).has("distance") else P.position
		w = _open(el, from + (to - P.position), from)
		ch.w = w
		Sound.play("cast", Run.P.position)
	w.fresh = true
	w.base = base
	w.mods = mods
	w.tier = int(mods.get("tier", 0))
	w.aim = to
	w.per = per
	_go(w, dt)
	var on = null
	if not w.rows.is_empty(): on = w.rows[0][0].position
	HeldRunes.held(w, dt, on, per)
	if not w.rows.is_empty() and w.stand == null: w.last = [w.rows[0][0], w.t]


static func _open(el: String, to: Vector2, from: Vector2) -> Dictionary:
	var w := {"el": el, "o": from, "a": (to - from).angle(), "way": Vector2.RIGHT, "aim": to, "t": 0.0, "ended": -1.0, "full": 0.0, "R": 0.0, "end": 0.0, "rows": [], "tick": 0.0,
		"stand": null, "fresh": true, "base": 0.0, "mods": {}, "per": 15.0, "tier": 0, "seed": randi() % 1000, "storey": Storeys.yours_now() if Storeys.on() else -1, "surge": 3.0, "glow": .3, "marks": [], "s": {}}
	match el:
		"earth": w.s = {"head": from, "path": [], "on": null, "there": false}
		"wind": w.s = {"tip": from, "was": [], "on": [], "len": 0.0}
		"lightning": w.s = {"on": [], "from": []}
		"steel": w.s = {"on": null, "g": 0.0, "through": -1.0, "out": 0.0}
		"plant": w.s = {"net": [], "L": 0.0, "a": w.a, "next": null, "last": 0.0, "feet": from}
		"frost": w.s = {"cold": {}, "ice": [], "jets": []}
		"sand": w.s = {"tip": from + Vector2.from_angle(w.a) * 40, "pts": [], "shut": null, "old": []}
		"steam": w.s = {"push": 0.0, "shots": [], "near": {}, "hit": -9.0, "touch": null, "fast": 0.0, "puffs": []}
		"light": w.s = {"from": []}
		"dark": w.s = {"on": null, "tear": 0.0}
	Run.CHANS.append(w)
	return w


static func update(dt: float) -> void:
	Run.P.thrust = Run.P.thrust.move_toward(Vector2.ZERO, 620 * dt) if not Run.CHANS.any(func(w): return w.el == "steam" and w.ended < 0 and not w.has("at")) else Run.P.thrust
	Run.P.propelled = false
	if Run.CHANS.is_empty():
		Run.book_glow = 1.0
		return
	for w in Run.CHANS:
		if w.ended < 0:
			if not w.fresh: _let_go(w)
			else:
				if w.el == "steam" and not w.has("at"): Run.P.propelled = w.s.push > .1
				if not w.has("echo"): Run.book_glow = clampf(w.glow, .12, 1.35)
				# (the last second of mana trembles)
				if Run.P.mana < w.per: Run.book_glow *= .72 + .28 * sin(Run.time * 21)
			w.fresh = false
		if w.ended >= 0:
			w.t += dt
			_after(w)
		w.marks = w.marks.filter(func(m): return Run.time - m.t < m.life)
	Run.CHANS = Run.CHANS.filter(func(w): return w.ended < 0 or w.t - w.ended < w.gone)


static func _go(w: Dictionary, dt: float) -> void:
	var P := Run.P
	var d: Dictionary = K(w.el)
	w.t += dt
	w.dt = dt
	if HeldRunes.has(w, "distance"): HeldRunes.circle(w, dt)
	else:
		w.o = w.get("at", P.position)
		if w.aim.distance_to(w.o) > 4: w.a = (w.aim - w.o).angle()
	w.way = Vector2.from_angle(w.a)
	w.full = d.reach * (1 + w.mods.range) * (1.2 if Rules.mile("channel", "Steady") else 1.0)
	w.R = minf(w.full, w.R + MagicData.TRAVEL.channel * (1 + w.mods.speed) * dt)
	w.free = Lances._free(w.o, w.way, w.full, w.storey)
	w.rows = []
	w.end = minf(w.R, w.free)
	var first := _ray(w, 14)
	w.stand = null
	# (something that isn't a creature, and nobody before it)
	if not first.is_empty() and first[0][0].trouble != "":
		w.stand = first[0][0]
		w.end = first[0][1]
		if Glassworks.is_stand_in(w.stand): w.end = w.o.distance_to(Glassworks.where(w.way, w.stand.position))
		w.rows = [[w.stand, 1.0]]
		w.glow = .7
		if w.el == "steam": w.s.push = 0.0
		ChannelSeeker.drop(w)
	elif ChannelSeeker.on(w) and ChannelSeeker.go(w, d, dt): pass
	else:
		ChannelSeeker.drop(w)
		match w.el:
			"fire": _fire(w, d)
			"water": _water(w, d, dt)
			"earth": _earth(w, d, dt)
			"wind": _wind(w, d, dt)
			"lightning": _lightning(w, d)
			"steel": _steel(w, d, dt)
			"plant": _plant(w, d, dt)
			"frost": _frost(w, d, dt)
			"sand": _sand(w, d, dt)
			"steam": _steam(w, d, dt)
			"light": _light(w, d)
			"dark": _dark(w, d, dt)
	# (on a rock that stops it; the furrow goes under, and sand is only drawn on the ground)
	if w.stand == null and w.rows.is_empty() and w.free < w.full and w.end >= w.free - 1 and not w.el in ["earth", "sand"] and w.storey <= 0: MagicMarks.hit(w.el, w.o + w.way * w.free, w.way, .8)
	if w.el in ["fire", "water", "steam"]: _cuts(w)
	w.tick = maxf(w.tick - dt, -dt)
	if w.tick <= 0 and not w.rows.is_empty():
		w.tick += ChannelData.EACH / (1 + w.mods.cdr)      # (what is left over isn't lost)
		_strike(w)


## How far each side of a fan gets before a wall (only for the eye: whom it hurts is looked at one by one).
static func _cuts(w: Dictionary) -> void:
	if w.t < w.get("cut_t", 0.0): return
	w.cut_t = w.t + .08
	var d := K(w.el)
	var h: float = d.wide if w.el == "steam" else lerpf(d.wide[0], d.wide[1], shut(w) if w.el == "fire" else open(w))
	w.cuts = range(7).map(func(i): return Lances._free(w.o, Vector2.from_angle(w.a + (i / 3.0 - 1) * h), w.full, w.storey) + 6)


## Whom a line `half` thick along the aim touches, the nearest first, with how far away each is: [[whom, far], ...]. Walls stop it.
static func _ray(w: Dictionary, half: float, far := -1.0) -> Array:
	var out := []
	var L: float = w.R if far < 0 else far
	var past := maxf(w.free + 60, minf(L, 260))      # (what isn't a creature may stand in a wall, or behind something)
	for e: Enemy in Run.E:
		if e.hp <= 0 or not _reach(e): continue
		if e.trouble == "" and (e.yielded != "" or e.sunk): continue
		if e.trouble != "" and w.el in MagicData.LATE: continue
		var l: float = minf(L, w.free) if e.trouble == "" else minf(L, past)
		var s := Hits.along(e, w.o.x, w.o.y, w.o.x + w.way.x * l, w.o.y + w.way.y * l, half)
		if s >= 0: out.append([e, s])
	out.sort_custom(func(p, q): return p[0].position.distance_squared_to(w.o) < q[0].position.distance_squared_to(w.o))
	return out


## The same, for a fan `h` wide to each side.
static func _fan(w: Dictionary, h: float, thick: float) -> Array:
	var out := []
	for e: Enemy in Run.E:
		if not _here(e) or not _reach(e): continue
		var v := e.position - w.o as Vector2
		if v.length() > w.R + e.r + 60: continue
		var b := Vector2.from_angle(w.a + clampf(angle_difference(w.a, v.angle()), -h, h))
		var s := Hits.along(e, w.o.x, w.o.y, w.o.x + b.x * w.R, w.o.y + b.y * w.R, thick)
		if s < 0 or not _seen(w.o, e, w.storey): continue
		out.append([e, s])
	out.sort_custom(func(p, q): return p[1] < q[1])
	return out


## No wall between p and it.
static func _seen(p: Vector2, e: Enemy, storey: int) -> bool:
	var far := p.distance_to(e.position) - e.r - 4
	return far < 20 or Novas.lit(p, p.direction_to(e.position), far, storey) >= far


# ---------- what it hurts

static func _strong(w: Dictionary) -> float:
	return (1 + (minf(.5, w.t * .1) if Rules.mile("channel", "Intensify") else 0.0)) * (1.2 if Rules.mile("channel", "Focus point") else 1.0) * (RuneData.TWIN_K if w.mods.get("runes", []).has("gemini") else 1.0)


static func _hit(w: Dictionary, e: Enemy, share: float, opts := {}) -> void:
	var o := {"form": "channel", "no_proc": Run.rand() > .3}
	if w.el == "plant": o.no_status = true      # (its own would root them)
	o.merge(opts, true)
	breathing = w.el == "frost"
	Combat.hit_enemy(e, w.base * share, w.el, w.mods, o)
	breathing = false


## All at once, once: a pierced enemy, a crushed one.
static func _blow(w: Dictionary, e: Enemy, share: float) -> void:
	Run.fx_ctx = {"tier": w.tier, "el": w.el}
	_hit(w, e, share * ChannelData.BLOW * _strong(w), {"no_proc": true})
	Run.fx_ctx = {}


static func _strike(w: Dictionary) -> void:
	var P := Run.P
	var k := _strong(w)
	var main: Enemy = w.rows[0][0]
	var share: float = w.rows[0][1]
	var got: Array = w.rows.map(func(q): return q[0])
	var c := OrbFX.inks(w.el)[1] as Color
	for i in w.rows.size():
		if w.rows[i][0].hp > 0: _hit(w, w.rows[i][0], w.rows[i][1] * k, {"way": w.get("into", w.way)} if i == 0 else {})
	# Gemini: another stream to the next enemy
	if w.mods.get("runes", []).has("gemini"):
		var o := Run.nearest_enemy(w.o.x, w.o.y, w.full, got)
		if o and _seen(w.o, o, w.storey):
			Run.line(w.o.x, w.o.y, o.x, o.y, c, 3 + Run.rand() * 2, .1)
			got.append(o)
			_hit(w, o, share * k)
	if Rules.mile("channel", "Siphon"): P.mana = minf(P.max_mana, P.mana + P.max_mana * .02)
	if Rules.mile("channel", "Penetrate"):
		for q in (_ray(w, 14, w.full) if not w.has("into") else _past(w, main)):
			if q[0] in got or q[0].trouble != main.trouble and main.trouble == "": continue
			got.append(q[0])
			_hit(w, q[0], share * k * .7, {"no_proc": true})
			break
	if Rules.mile("channel", "Split stream") and w.stand == null:
		var o := Run.nearest_enemy(main.x, main.y, 100, got)
		if o:
			Run.line(main.x, main.y, o.x, o.y, c, 3, .08)
			_hit(w, o, share * k * .5, {"no_proc": true})
	if Rules.mile("channel", "Torrent") and w.t >= w.surge:
		w.surge += 3.0
		Run.ring(main.x, main.y, 40, c, .3)
		_hit(w, main, 3.0)


## (Seeking) Whoever is behind the one it has hooked.
static func _past(w: Dictionary, main: Enemy) -> Array:
	var to: Vector2 = main.position + w.into * 110
	return Run.E.filter(func(e): return not is_same(e, main) and _here(e) and _reach(e) and Hits.along(e, main.x, main.y, to.x, to.y, 14) >= 0 and _seen(main.position, e, w.storey)).map(func(e): return [e, 0.0])


# ---------- how it slows them

## Slower by `key` until a moment from now, whoever else slows them besides.
static func _slow(e: Enemy, key: String, f: float, secs := .12) -> void:
	var m: Dictionary = e.get_meta("paced") if e.has_meta("paced") else {}
	m[key] = [Run.time + secs, f]
	e.set_meta("paced", m)


## (Combat.speed_factor) `already`: what sand's own status leaves it, which the strip doesn't add to.
static func pace(e: Body) -> float:
	var f := 1.0
	var m: Dictionary = e.get_meta("paced")
	for key in m:
		if Run.time > m[key][0]: continue
		f *= maxf(m[key][1], .84) if key == "strip" and e.st.sand > 0 else m[key][1]
	return f


## (Combat.taken_mult) How cracked steel has left it.
static func cracked(e: Body) -> float:
	var m: Array = e.get_meta("cracked")
	return m[0] if Run.time < m[1] else 0.0


# ---------- fire

## The Inversion rune: how much faster or slower it closes, opens or spreads.
static func flip(w: Dictionary) -> float: return w.mods.get("flip", 1.0)

static func shut(w: Dictionary) -> float: return _ease((w.t if w.ended < 0 else w.ended) * flip(w) / K("fire").shuts)

static func _fire(w: Dictionary, d: Dictionary) -> void:
	var p := shut(w)
	var on := _fan(w, lerpf(d.wide[0], d.wide[1], p), lerpf(d.thick[0], d.thick[1], p))
	if p > d.closed:
		on = on.slice(0, 1)
		if not on.is_empty(): w.end = minf(w.end, on[0][1] + 4)
	else: w.end = w.R
	w.rows = on.map(func(q): return [q[0], lerpf(d.dmg[0], d.dmg[1], p)])
	w.glow = lerpf(.35, 1.1, p)


# ---------- water

static func open(w: Dictionary) -> float: return _ease(((w.t if w.ended < 0 else w.ended) * flip(w) - K("water").from) / (K("water").opens - K("water").from))

static func _water(w: Dictionary, d: Dictionary, dt: float) -> void:
	var p := open(w)
	w.glow = lerpf(1.0, .5, p)
	if p < .3:
		var on := _ray(w, 12)
		if on.is_empty(): return
		var e: Enemy = on[0][0]
		w.end = on[0][1] + 4
		w.rows = [[e, d.dmg[0]]]
		Combat.shove(e, w.way.x * d.push[0] * dt, w.way.y * d.push[0] * dt, dt)
		if e.tier != "boss": Crash.fling(e, Crash.FAIR, w)
		return
	w.end = w.R
	for q in _fan(w, lerpf(d.wide[0], d.wide[1], p), d.thick[1]):
		w.rows.append([q[0], lerpf(d.dmg[0], d.dmg[1], p)])
		var u: Vector2 = w.o.direction_to(q[0].position) * d.push[1] * dt
		Combat.shove(q[0], u.x, u.y, dt)


# ---------- earth

static func _earth(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	# whom: the one you aim at, if you do; or else the one it had, while you go on aiming that way; or else the first
	var best = null
	var bd := 1e9
	for e: Enemy in Run.E:
		if not _here(e) or not _reach(e) or e.position.distance_to(w.o) > w.full + e.r or absf(Heights.level(Run.zone, e.position) - Heights.level(Run.zone, w.o)) >= .5: continue
		var off := absf(angle_difference(w.a, (e.position - w.o).angle()))
		var near := e.position.distance_to(w.aim)
		var v := near if near < e.r + 46 else 1000 + e.position.distance_to(w.o) if is_same(e, s.on) and off < .5 else 2000 + e.position.distance_to(w.o) if off < .14 + asin(clampf(e.r / maxf(e.position.distance_to(w.o), 1), 0, 1)) else 1e9
		if v < bd:
			bd = v
			best = e
	if not is_same(best, s.on):
		s.on = best
		s.there = false
	var to: Vector2 = best.position if best else w.o + w.way * clampf(w.aim.distance_to(w.o), 60, w.full)
	s.head = s.head.move_toward(to, d.runs * (1 + w.mods.speed) * dt)
	if best and s.head.distance_to(to) < 12: s.there = true
	# the furrow: from your feet to there, bent, and it follows with some delay
	var n := 25
	var side: Vector2 = w.o.direction_to(s.head).orthogonal()
	var L: float = w.o.distance_to(s.head)
	for i in n:
		var u := i / float(n - 1)
		var q: Vector2 = w.o.lerp(s.head, u) + side * sin(u * PI) * (sin(u * 5 + w.seed) * 9 + 7 * (1 if w.seed % 2 else -1)) * minf(1, L / 120)
		if s.path.size() < n: s.path.append(q)
		else: s.path[i] = s.path[i].lerp(q, minf(1, dt * (18 if i > 20 or i < 3 else 9)))
	if best and s.there: w.rows = [[best, d.dmg[0]]]
	w.glow = .5 + (.45 * pow(absf(sin(w.t * 6 * PI)), 6) if s.there else .1)
	_trips(w, d, [s.path], [best])


## Whoever treads on a furrow trips.
static func _trips(w: Dictionary, d: Dictionary, ways: Array, but: Array) -> void:
	for e: Enemy in Run.E:
		if e in but or not _here(e) or Spire.flyer(e) or not _reach(e): continue
		var off := 1e9
		for k in ways.size():
			var path: Array = ways[k]
			for i in range(4 if k < but.size() else 0, path.size()): off = minf(off, e.position.distance_to(path[i]))
		if off > 11 + e.r * .6: continue
		if e.tier == "boss":
			_slow(e, "furrow", d.boss)
			continue
		_slow(e, "furrow", d.slow)
		if Run.time - float(e.get_meta("tripped", -9.0)) < d.again: continue
		e.set_meta("tripped", Run.time)
		Novas.cut(e)
		Combat.stun_e(e, d.trip)
		w.marks.append({"k": "trip", "p": e.position, "t": Run.time, "life": .5, "r": e.r})
		Sound.play("hit_earth", e.position, -5)


# ---------- wind

static func _wind(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	s.on = s.on.filter(func(h): return _here(h.e) and h.e.has_meta("hooked"))
	var n: int = s.on.size()
	# its tip goes where you aim, slower the more it carries; walls stop it
	var to: Vector2 = w.o + w.way * clampf(minf(w.aim.distance_to(w.o), w.full), d.near, maxf(d.near, w.full))
	s.tip = s.tip.move_toward(to, d.fast * (1 + ((1 + w.mods.speed) / flip(w) - 1) * .5) * flip(w) / (1 + d.heavy * maxi(0, n - 1)) * dt)
	var v: Vector2 = s.tip - w.o
	if v.length() > 1:
		var free := Lances._free(w.o, v.normalized(), v.length() + 14, w.storey) - 10
		if free < v.length(): s.tip = w.o + v.normalized() * maxf(free, 14)
	w.end = w.o.distance_to(s.tip)
	_hooks(w, d)


## Whoever its mouth touches is caught.
static func _hooks(w: Dictionary, d: Dictionary) -> void:
	var s: Dictionary = w.s
	var n: int = s.on.size()
	s.was.append([w.t, s.tip - w.o])
	while s.was.size() > 2 and w.t - s.was[0][0] > d.trail: s.was.pop_front()
	for e: Enemy in Run.E:
		if not _here(e) or e.has_meta("hooked") or not _reach(e) or not Hits.touch(e, s.tip.x, s.tip.y, d.tip): continue
		# (the huge, and masters, are only hurt)
		if e.tier == "boss" or e.r >= d.huge:
			w.rows.append([e, d.dmg[0]])
			continue
		if e.has_meta("borne") or Run.time < float(e.get_meta("slipped", -9.0)): continue
		Novas.cut(e)
		e.set_meta("hooked", {"w": w, "i": n, "t": w.t})
		s.on.append({"e": e})
		n += 1
		Sound.play("hit_wind", e.position)
	for h in s.on:
		if h.e.tier == "elite" and w.t - h.e.get_meta("hooked").t > d.elite:
			h.e.remove_meta("hooked")
			h.e.set_meta("slipped", Run.time + 3)
			continue
		w.rows.append([h.e, d.dmg[0]])
	if n > 1: Run.P.mana = maxf(0, Run.P.mana - w.per * d.more * (n - 1) * w.dt)
	w.glow = .3 + .24 * mini(n, 4)


## (Creatures.update) It turns at the tip and does nothing else.
static func hooked(e: Enemy, dt: float, zone: Zone) -> bool:
	var m: Dictionary = e.get_meta("hooked")
	var w: Dictionary = m.w
	if e.hp <= 0 or w.ended >= 0 or not Run.CHANS.any(func(o): return is_same(o, w)):
		e.remove_meta("hooked")
		return false
	var a: float = w.t * 9 + m.i * 2.4
	var u: Vector2 = w.o.direction_to(w.s.tip)
	var to: Vector2 = w.s.tip + u.orthogonal() * cos(a) * 21 + u * (6 + 8 * sin(a))
	var v := ((to - e.position) / maxf(dt, .001)).limit_length(1000)
	e.kx = v.x
	e.ky = v.y
	e.rotation_face += dt * 8
	if e.has_meta("hurled"): e.remove_meta("hurled")
	e.move(dt, Vector2.ZERO, zone)
	e.kx = 0.0
	e.ky = 0.0
	return true


static func _throw(w: Dictionary) -> void:
	var s: Dictionary = w.s
	var d := K("wind")
	var on: Array = s.on.filter(func(h): return _here(h.e) and h.e.has_meta("hooked"))
	var v := Vector2.ZERO
	if s.was.size() > 1: v = (s.was[-1][1] - s.was[0][1]) / maxf(w.t - s.was[0][0], .08)
	var swung: bool = v.length() > d.swung
	w.s.flown = []
	# (Seeking: all together, where you aim)
	var all := HeldRunes.has(w, "seeking")
	var spot: Vector2 = s.tip + w.way * 190
	for h in on:
		var e: Enemy = h.e
		e.remove_meta("hooked")
		var u: Vector2 = v.normalized() * clampf(v.length() * 1.5, d.throw[0], d.throw[1]) if swung else w.o.direction_to(e.position) * d.shove
		if all: u = e.position.direction_to(spot) * ChannelData.SEEK.throw
		e.kx = u.x
		e.ky = u.y
		Crash.fling(e, Crash.HARD if swung or all else Crash.FAIR, w)
		w.s.flown.append(e)
	if not on.is_empty(): _clap(w)


# ---------- lightning

static func _lightning(w: Dictionary, d: Dictionary) -> void:
	var s: Dictionary = w.s
	s.on = s.on.filter(func(e): return _here(e) and _reach(e))
	var main: Enemy = null if s.on.is_empty() else s.on[0]
	var keeps := false
	if main:
		var v: Vector2 = main.position - w.o
		keeps = v.length() < w.full + main.r + 24 and absf(angle_difference(w.a, v.angle())) < .3 + asin(clampf(main.r / maxf(v.length(), 1), 0, 1)) and _seen(w.o, main, w.storey)
	var on := _ray(w, 14)
	if not on.is_empty() and (not keeps or w.aim.distance_to(on[0][0].position) + 30 < w.aim.distance_to(main.position)):
		main = on[0][0]
		keeps = true
	if not keeps:
		s.on = []
		s.from = []
		w.glow = .45
		return
	var was: Array = s.on
	var net := [main]
	var from := [-1]
	# those it already had, while they stay near; and then whoever comes near
	for pass_ in 2:
		for e: Enemy in (was if pass_ == 0 else Run.E):
			if net.size() >= 4: break
			if e in net or not _here(e) or not _reach(e): continue
			var j := -1
			var bd: float = d.loose if pass_ == 0 else d.near
			for i in net.size():
				var far: float = net[i].position.distance_to(e.position) - e.r - net[i].r
				if far < bd:
					bd = far
					j = i
			if j < 0 or not _seen(net[j].position, e, w.storey): continue
			# (slow lightning takes its time from one to the next)
			if pass_ == 1 and flip(w) < 1:
				if w.t - s.get("joined", 0.0) < .2 / flip(w): continue
				s.joined = w.t
			net.append(e)
			from.append(j)
			if pass_ == 1:
				e.set_meta("jolted", Run.time)
				Sound.play("hit_lightning", e.position)
	s.on = net
	s.from = from
	var n := net.size() - 1
	w.end = maxf(0, w.o.distance_to(main.position) - main.r * .4)
	for i in net.size():
		var e: Enemy = net[i]
		w.rows.append([e, d.main[n] if i == 0 else d.rest[n]])
		if i == 0:
			_slow(e, "current", d.boss if e.tier == "boss" else maxf(d.elite, d.pace[n]) if e.tier == "elite" else d.pace[n])
			e.clutched = maxf(e.clutched, Run.time + .1)      # (it can't walk, but what it throws it throws)
		elif Run.time - float(e.get_meta("jolted", -9.0)) > d.every[n]:
			e.set_meta("jolted", Run.time)
			Combat.stun_e(e, d.jolt)
	w.glow = [1.1, .85, .72, .6][n] + (.12 * sin(w.t * 9) if n else 0.0)


# ---------- steel

static func grown(w: Dictionary) -> float: return clampf(w.s.g / K("steel").grows, 0, 1)
static func girth(w: Dictionary) -> float: return lerpf(8, 38, pow(grown(w), 1.15)) * (1 + .5 * w.mods.get("area", 0.0))

static func _steel(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var on := _ray(w, lerpf(8, 20, grown(w)))
	if on.is_empty():
		s.g = maxf(0, s.g - dt * 2.5)
		s.on = null
		s.through = -1.0
		s.out = move_toward(s.out, 0, dt * 6)
		w.glow = lerpf(.35, 1.0, grown(w))
		return
	var e: Enemy = on[0][0]
	if not is_same(e, s.on):
		s.on = e
		s.g = 0.0
		s.through = -1.0
		s.out = 0.0
	s.g += dt * flip(w)
	w.end = maxf(30, on[0][1] + 5)
	w.rows = [[e, lerpf(d.dmg[0], d.dmg[1], grown(w))]]
	e.set_meta("cracked", [minf(d.most, d.crack * s.g), Run.time + d.lasts])
	w.glow = lerpf(.35, 1.0, grown(w))
	if s.g >= d.grows and s.through < 0:
		s.through = Run.time
		w.marks.append({"k": "pierce", "p": e.position, "t": Run.time, "life": .55, "a": w.a, "r": e.r})
		Sound.play("overcrit", e.position)
		Sound.play("hit_steel", e.position, 4, .8)
		Run.shake = maxf(Run.shake, .3)
		_blow(w, e, d.blow)
	if s.through >= 0:
		s.out = move_toward(s.out, 1, dt * 9)
		w.glow = 1.0 + .35 * maxf(0, 1 - (Run.time - s.through) / .4)
		w.end = w.o.distance_to(e.position) + e.r + d.out * s.out
		# and whoever is right behind
		var beyond := Vector2(w.o + w.way * w.end)
		for o: Enemy in Run.E:
			if o == e or not _here(o) or not _reach(o) or Hits.along(o, e.x, e.y, beyond.x + w.way.x * (d.near - d.out), beyond.y + w.way.y * (d.near - d.out), 14) < 0: continue
			w.rows.append([o, d.dmg[1] * d.behind])
			break


# ---------- plant

## How the legs that run out from your feet lie: [angle off, pace, bend].
static func legs(w: Dictionary) -> Array: return range(7).map(func(i): return [(i - 3) * .105 + (OrbFX.rnd(w.seed + i) - .5) * .06, .72 + .38 * OrbFX.rnd(w.seed * 3 + i), (OrbFX.rnd(w.seed * 5 + i) - .5) * 22])
static func leg_long(w: Dictionary, leg: Array) -> float: return minf(w.s.L * leg[1], w.full)

static func _foot(w: Dictionary, h: Dictionary) -> Vector2: return w.s.feet if h.from == null else h.from.p

static func _catch(w: Dictionary, e: Enemy, from) -> void:
	w.s.net.append({"e": e, "from": from, "p": e.position, "secs": 0.0, "r": e.r, "at": Run.time, "free": -1.0, "seed": randi() % 1000})
	w.s.last = w.t
	w.s.next = null
	Novas.cut(e)
	Sound.play("hit_plant", e.position)

static func _plant(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	s.feet = w.o
	var tried := []
	for h in s.net:
		if h.has("gone"): continue
		if not is_instance_valid(h.e) or h.e.hp <= 0:
			# (its roots burst there, and the net goes on from the place)
			h.gone = true
			_burst(w, h, true)
			continue
		if _here(h.e):
			h.p = h.e.position
			h.secs += dt
			if h.p.distance_to(_foot(w, h)) > d.tear + (w.full - d.reach):
				h.torn = true
				h.gone = true
				for o in s.net: if is_same(o.from, h): o.from = h.from
				w.marks.append({"k": "torn", "p": h.p, "t": Run.time, "life": .4, "r": h.r})
				continue
			_slow(h.e, "weeds", 1 - minf(d.slowest, d.slow * h.secs) * (.5 if h.e.tier == "boss" else 1.0))
			tried.append(h)
		else: h.gone = true
	s.net = s.net.filter(func(h): return not h.has("torn") and not (h.has("gone") and not s.net.any(func(o): return is_same(o.from, h))))
	for h in tried: w.rows.append([h.e, d.dmg[0] if w.rows.is_empty() else d.dmg[1]])
	var held: Array = tried.map(func(h): return h.e)
	var full: bool = held.size() >= d.most
	# those at your feet: toward the first they had, or where you aim
	var busy: bool = tried.any(func(h): return h.from == null and absf(angle_difference(w.a, (h.p - w.o).angle())) < .5)
	s.L = move_toward(s.L, 0.0 if busy or full else w.full * 1.4, d.runs * (3 if busy else 1) * (1 + w.mods.speed) * dt)
	s.a = lerp_angle(s.a, w.a, minf(1, dt * 7))
	var near := []
	if not full: near = Run.E.filter(func(e): return _here(e) and _reach(e) and not e in held and e.position.distance_to(w.o) < 900 and not Spire.flyer(e))
	var sought: bool = ChannelSeeker.on(w) and ChannelSeeker.roots(w, d, dt, held, tried)
	if sought: s.L = move_toward(s.L, 0, d.runs * 3 * dt)
	elif not busy and not full:
		for leg in legs(w):
			var u := Vector2.from_angle(s.a + leg[0])
			var L := minf(leg_long(w, leg), Lances._free(w.o, u, leg_long(w, leg), w.storey))
			for e in near:
				if held.size() >= d.most or e in held or Hits.along(e, w.o.x, w.o.y, w.o.x + u.x * L, w.o.y + u.y * L, 7) < 0: continue
				held.append(e)
				_catch(w, e, null)
	# whoever treads on one that is out
	for h in tried:
		var f := _foot(w, h)
		if Run.time - h.at < .25: continue
		for e in near:
			if held.size() >= d.most or e in held: continue
			var c := Geometry2D.get_closest_point_to_segment(e.position, f, h.p)
			if c.distance_to(e.position) > e.r * .6 + 6 or c.distance_to(f) < 30 and h.from == null: continue
			held.append(e)
			_catch(w, e, h)
	# and from them on to the next, one by one
	if not tried.is_empty() and held.size() < d.most:
		if s.next != null and (not _here(s.next.e) or s.next.e in held or s.next.from.has("gone") or s.next.e.position.distance_to(s.next.from.p) > d.spread * 1.5): s.next = null
		if s.next == null:
			var bd: float = d.spread
			for h in tried: for e in near:
				if e in held: continue
				var far: float = h.p.distance_to(e.position) - e.r - h.r
				if far < bd and _seen(h.p, e, w.storey):
					bd = far
					s.next = {"e": e, "from": h, "q": 0.0, "seed": randi() % 1000}
		if s.next != null:
			s.next.q += dt / d.each * (1 + w.mods.speed)
			if s.next.q >= 1: _catch(w, s.next.e, s.next.from)
	else: s.next = null
	w.glow = .3 + .16 * mini(tried.reduce(func(m, h): return maxf(m, h.secs), 0.0), 5) + .25 * maxf(0, 1 - (w.t - s.last) / .3) * float(not tried.is_empty())


static func _burst(w: Dictionary, h: Dictionary, alone := false) -> void:
	var d := K("plant")
	w.marks.append({"k": "thorns", "p": h.p, "t": Run.time, "life": .5, "r": h.r, "seed": h.seed})
	if alone:
		for o in Run.enemies_near(h.p.x, h.p.y, h.r + 42):
			if _here(o) and not is_same(o, h.e): _blow(w, o, d.blow * minf(h.secs, 5))
	elif _here(h.e): _blow(w, h.e, d.blow * h.secs)


static func _bramble(w: Dictionary) -> void:
	var s: Dictionary = w.s
	var d := K("plant")
	var on: Array = s.net.filter(func(h): return _here(h.e) and not h.has("gone"))
	w.gone = d.after
	s.next = null
	if on.is_empty(): return
	var most: float = clampf(d.root * on[0].secs, .25, d.held)
	for i in on.size():
		var h: Dictionary = on[i]
		# (from the last to the first, one just after another)
		h.free = most - d.gap * i / maxf(1, on.size()) if most > d.gap else most * (1 - .6 * i / on.size())
		if h.e.tier != "boss": Combat.root_e(h.e, h.free)
		_burst(w, h)
	if on.size() == 1 and on[0].has("arm") and not ChannelSeeker.big(on[0].e): on[0].pull = true
	for h in s.net: if h.free < 0: h.free = most
	s.held = most
	w.gone = most + d.back + .12
	_clap(w)


# ---------- frost

static func _frost(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var on := _ray(w, 15)
	var e: Enemy = null if on.is_empty() else on[0][0]
	var chilled := {}
	s.jets = []
	if e:
		w.end = on[0][1] + 6
		w.rows = [[e, d.dmg[0]]]
		chilled[e] = 1.0
	var block = _ice_of(w, e)
	if block != null:
		# it bounces off and comes out behind, in three
		for i in 3:
			var u: Vector2 = w.way.rotated((i - 1) * d.fan)
			var L := Lances._free(e.position, u, e.r + d.far, w.storey)
			var got: Enemy = null
			var gd := L
			for o: Enemy in Run.E:
				if o == e or not _here(o) or not _reach(o): continue
				var q := Hits.along(o, e.x, e.y, e.x + u.x * L, e.y + u.y * L, 12)
				if q >= 0 and q < gd:
					gd = q
					got = o
			s.jets.append({"p": e.position + u * e.r, "way": u, "L": maxf(10, gd - e.r + 4), "on": got})
			if got and not w.rows.any(func(r): return is_same(r[0], got)):
				w.rows.append([got, d.dmg[1]])
				chilled[got] = .5
	_chill(w, d, dt, e, chilled)


static func _chill(w: Dictionary, d: Dictionary, dt: float, e: Enemy, chilled: Dictionary) -> void:
	var s: Dictionary = w.s
	var block = _ice_of(w, e)
	# the smoke at its end chills as well
	for o in Run.enemies_near(tip(w).x, tip(w).y, d.smoke):
		if _here(o) and o != e and not Combat.warm(o):
			o.st.frost = maxf(o.st.frost, 1.0)
			o.mag.frost = maxf(o.mag.frost, 1.0)
	var rate: float = dt * flip(w) * (d.deep if Rules.mile("frost", "Deep freeze") else 1.0)
	for o in chilled:
		if o.tier == "boss" or Run.time < float(o.get_meta("thawed", -9.0)) or _ice_of(w, o) != null: continue
		s.cold[o] = s.cold.get(o, 0.0) + rate * chilled[o]
		if s.cold[o] < d.freezes: continue
		s.cold[o] = 0.0
		Combat.control(o, "freeze")
		s.ice.append({"e": o, "p": o.position, "r": o.r, "t": Run.time, "till": Run.time + (d.elite if o.tier == "elite" else d.holds), "a": w.a, "seed": randi() % 1000})
		Novas.cut(o)
		Sound.play("hit_frost", o.position, 3, .8)
		Run.txt(o.x, o.y - 30, "Frozen", Combat.C("frost"), true)
	for o in s.cold.keys(): if not is_instance_valid(o) or not chilled.has(o): s.cold[o] = maxf(0, s.cold[o] - dt * .5) if is_instance_valid(o) else 0.0
	for b in s.ice.duplicate():
		if not _here(b.e): _thaw(w, b)
		elif Run.time >= b.till: _thaw(w, b)
		else:
			b.p = b.e.position
			b.e.frozen = maxf(b.e.frozen, .1)
	var c: float = s.cold.get(e, 0.0) / d.freezes if e else 0.0
	w.glow = 1.0 + .3 * maxf(0, 1 - (Run.time - block.t) / .35) if block != null else .35 + .55 * c


static func _ice_of(w: Dictionary, e):
	for b in w.s.ice: if is_same(b.e, e): return b
	return null


static func _thaw(w: Dictionary, b: Dictionary) -> void:
	w.s.ice.erase(b)
	w.marks.append({"k": "shards", "p": b.p, "t": Run.time, "life": .5, "r": b.r, "seed": b.seed})
	if not _here(b.e): return
	var d := K("frost")
	b.e.frozen = minf(b.e.frozen, .05)
	b.e.set_meta("thawed", Run.time + d.numb)
	_slow(b.e, "numb", d.pace, d.numb)


# ---------- sand

static func _dry(p: Vector2) -> bool:
	var z := Run.zone
	return not z.in_lava(p) and not Tide.wades(z, p) and not Archive.wades(z, p) and not Heights.in_void(z, p) and not z.blocks_magic(p, 4, Storeys.yours_now() if Storeys.on() else -1)


static func _sand(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	_strip(w, d, dt)
	if s.shut != null:
		var h: Dictionary = s.shut
		w.glow = .85 + .35 * clampf((Run.time - h.t) / d.holds, 0, 1)
		if _grip(w, d): _crush(w)      # (it closes by itself, and you go on pouring)
		return
	if s.get("closing") != null:
		w.glow = .7
		if Run.time - s.closing.t >= ChannelData.SEEK.closes: _shut_in(w, d, s.closing.part + s.closing.arc)
		return
	var pad := Controls.device == Controls.Device.PAD
	var free: float = w.free - 8 if w.free < w.full else w.full
	var to: Vector2 = w.o + w.way * clampf(w.aim.distance_to(w.o), 30, maxf(30, free))
	s.tip = s.tip.move_toward(to, (d.calm if pad else d.fast) * flip(w) * dt)
	if s.tip.distance_to(w.o) > w.full + 30: s.tip = w.o + (s.tip - w.o).limit_length(w.full + 30)
	w.end = w.o.distance_to(s.tip)
	w.glow = .32
	if not _dry(s.tip):
		s.old.append_array(s.pts)
		s.pts = []
		return
	if s.pts.is_empty() or s.pts[-1].p.distance_to(s.tip) >= d.gap:
		# (a quick hand leaves no holes)
		var from: Vector2 = s.pts[-1].p if not s.pts.is_empty() and s.pts[-1].p.distance_to(s.tip) < 90 else s.tip
		var n := maxi(1, int(from.distance_to(s.tip) / d.gap))
		for i in n: s.pts.append({"p": from.lerp(s.tip, (i + 1.0) / n), "t": Run.time})
		_closes(w, d, pad)
	for e: Enemy in Run.E:
		if _here(e) and _reach(e) and Hits.touch(e, s.tip.x, s.tip.y, d.wide): w.rows.append([e, d.dmg[0]])


## The strip gets old, and whoever treads on it goes at half the pace.
static func _strip(w: Dictionary, d: Dictionary, _dt: float) -> void:
	var s: Dictionary = w.s
	s.pts = s.pts.filter(func(q): return Run.time - q.t < d.lasts)
	s.old = s.old.filter(func(q): return Run.time - q.t < d.lasts)
	var all: Array = s.pts + s.old
	if all.is_empty(): return
	for e: Enemy in Run.E:
		if not _here(e) or Spire.flyer(e) or e.position.distance_to(w.o) > 700: continue
		for i in range(0, all.size(), 2):
			if all[i].p.distance_to(e.position) < d.wide * .8 + e.r * .5:
				_slow(e, "strip", lerpf(d.slow, 1, .5) if e.tier == "boss" else d.slow)
				break


## Has the end touched something it drew before? Any figure will do.
static func _closes(w: Dictionary, d: Dictionary, pad: bool) -> void:
	var pts: Array = w.s.pts
	var n := pts.size()
	if n < 12: return
	var last: Vector2 = pts[-1].p
	var from := -1
	var L := 0.0
	for i in range(n - 2, -1, -1):
		L += pts[i].p.distance_to(pts[i + 1].p)
		if L > d.least and pts[i].p.distance_to(last) < d.near[1 if pad else 0]:
			from = i
			break
	if from < 0 and HeldRunes.has(w, "seeking"):
		# (half a turn, wherever it began: the shortest that will do, and its ends run on by themselves)
		for start in range(n - 12, -1, -3):
			var part := pts.slice(start).map(func(q): return q.p)
			var round_ := 0.0
			for i in range(3, part.size() - 3, 3): round_ += angle_difference((part[i] - part[i - 3]).angle(), (part[i + 3] - part[i]).angle())
			if absf(round_) > PI * .8 and _area(part) > d.area * 1.5:
				ChannelSeeker.closing(w, part)
				return
	if from < 0 and pad:
		# (with a stick, three quarters of the way round are enough: it goes the rest by itself)
		for start in [0, n / 4, n / 2]:
			var part := pts.slice(start).map(func(q): return q.p)
			if part.size() < 12: continue
			var c: Vector2 = part.reduce(func(m, q): return m + q, Vector2.ZERO) / part.size()
			var turned := 0.0
			for i in range(1, part.size()): turned += angle_difference((part[i - 1] - c).angle(), (part[i] - c).angle())
			if absf(turned) >= TAU * d.turn and _area(part) > d.area * 1.5:
				from = start
				break
	if from < 0: return
	var ring: Array = pts.slice(from).map(func(q): return q.p)
	if _area(ring) >= d.area: _shut_in(w, d, ring)


## The figure is closed: whoever is inside goes under.
static func _shut_in(w: Dictionary, d: Dictionary, ring: Array) -> void:
	w.s.closing = null
	var c: Vector2 = ring.reduce(func(m, q): return m + q, Vector2.ZERO) / ring.size()
	# (its corners worn down: the sand slides)
	var m := ring.size()
	for _pass in 4: ring = range(m).map(func(i): return ring[(i + m - 1) % m] * .25 + ring[i] * .5 + ring[(i + 1) % m] * .25)
	var shape := PackedVector2Array(ring)
	w.s.shut = {"ring": ring, "c": c, "t": Run.time, "on": [], "seed": randi() % 1000}
	w.s.pts = []
	Sound.play("hit_sand", c, 3, .7)
	Run.shake = maxf(Run.shake, .12)
	for e: Enemy in Run.E:
		if not _here(e) or not _reach(e) or Spire.flyer(e) or not Geometry2D.is_point_in_polygon(e.position, shape): continue
		if e.tier == "boss":
			_blow(w, e, d.boss)
			_slow(e, "limp", .75, d.limp)
			continue
		Novas.cut(e)
		if e.has_meta("hurled"): e.remove_meta("hurled")
		Combat.control(e, "root")
		e.set_meta("entombed", Run.time)
		w.s.shut.on.append({"e": e, "p": e.position, "r": e.r, "till": Run.time + (d.elite if e.tier == "elite" else d.holds)})


static func _area(ring: Array) -> float:
	var a := 0.0
	for i in ring.size(): a += ring[i].cross(ring[(i + 1) % ring.size()])
	return absf(a) / 2


## Those it has under it keep still. True once its time is up.
static func _grip(w: Dictionary, d: Dictionary) -> bool:
	var h: Dictionary = w.s.shut
	for q in h.on.duplicate():
		if not _here(q.e):
			h.on.erase(q)
			continue
		q.e.stun = maxf(q.e.stun, .1)
		q.e.kx = 0.0
		q.e.ky = 0.0
		if Run.time >= q.till and q.till < h.t + d.holds:
			h.on.erase(q)
			_press(w, d, q)
	return Run.time - h.t >= d.holds


static func _press(w: Dictionary, d: Dictionary, q: Dictionary) -> void:
	q.e.remove_meta("entombed")
	q.e.stun = minf(q.e.stun, .1)
	_slow(q.e, "limp", d.slow, d.limp)
	_blow(w, q.e, lerpf(d.crush[0], d.crush[1], clampf((Run.time - w.s.shut.t) / d.holds, 0, 1)))


static func _crush(w: Dictionary) -> void:
	var h: Dictionary = w.s.shut
	var d := K("sand")
	w.marks.append({"k": "crush", "p": h.c, "t": Run.time, "life": .9, "ring": h.ring, "on": h.on.map(func(q): return [q.p, q.r]), "seed": h.seed, "since": Run.time - h.t})
	for q in h.on: if _here(q.e): _press(w, d, q)
	w.s.shut = null
	Sound.play("hit_earth", h.c, 3, .7)
	Run.shake = maxf(Run.shake, .3)
	_clap(w)


# ---------- steam

static func _loaded(w: Dictionary) -> bool: return Run.time - pressure >= K("steam").loads[1 if w.s.push >= 1 else 0] or w.s.push >= 1.9


static func _steam(w: Dictionary, d: Dictionary, dt: float) -> void:
	var P := Run.P
	var s: Dictionary = w.s
	var still: bool = Run.zone.id == "glass" or w.has("at")      # (in Ilvo's workshop it doesn't move you, nor from a circle of its own)
	var on := _fan(w, d.wide, d.thick)
	w.end = w.R
	for q in on:
		w.rows.append([q[0], lerpf(d.dmg[0], d.dmg[1], clampf(q[1] / w.full, 0, 1))])
		if q[0].tier != "boss": s.near[q[0]] = Run.time
	var v := P.thrust
	# the first burst, if there is pressure
	if w.t <= dt * 1.5 and _loaded(w) and not still:
		var R: float = w.R
		w.R = w.full      # (it is there at once)
		var near: Array = _fan(w, d.wide + .22, 14).filter(func(q): return q[0].position.distance_to(w.o) - q[0].r - P.r < d.near)
		w.R = R
		if not w.get("arms", []).is_empty() and w.arms[0].e.position.distance_to(w.o) - w.arms[0].e.r - P.r < d.near: near = [[w.arms[0].e, 0.0]]
		if not near.is_empty():
			var far: float = clampf((near[0][0].position.distance_to(w.o) - near[0][0].r - P.r) / d.near, 0, 1)
			_cannon(w, near[0][0], d.blow * (1 - .5 * far), d.throw * (1 - .5 * far))
			P.thrust = -w.way * d.kick
			v = P.thrust
	if still:
		w.glow = .7
		if w.has("at"): s.push = minf(2, s.push + dt * flip(w))
		return
	s.push = minf(2, s.push + dt * flip(w))
	var fast: float = d.walk * s.push if s.push < 1 else lerpf(d.walk, d.run, s.push - 1)
	# (you turn at once; your body takes a moment)
	P.thrust = v.lerp(-w.way * maxf(fast, minf(v.length(), d.run) if v.dot(-w.way) > 0 else 0.0), minf(1, dt * 3.6))
	s.fast = P.thrust.length()
	w.glow = lerpf(.35, 1.1, s.push / 2) + .3 * maxf(0, 1 - (Run.time - pressure) / .3)
	if s.fast > 60 and (s.puffs.is_empty() or s.puffs[-1].p.distance_to(P.position) > 15): s.puffs.append({"p": P.position, "t": Run.time, "r": 7 + 7 * randf()})
	s.puffs = s.puffs.filter(func(q): return Run.time - q.t < .9)
	_bump(w, d)


static func _cannon(w: Dictionary, e: Enemy, share: float, k: float) -> void:
	pressure = Run.time
	w.marks.append({"k": "cannon", "p": w.o + w.way * 20, "t": Run.time, "life": .55, "a": w.a, "seed": randi() % 1000})
	Sound.play("hit_steam", w.o, 5, .6)
	Run.shake = maxf(Run.shake, .3)
	_blow(w, e, share)
	if e.hp <= 0: return
	Combat.shove(e, w.way.x * k, w.way.y * k)
	if e.tier != "boss": Crash.fling(e, Crash.HARD, w)


## Backwards into somebody, or a wall.
static func _bump(w: Dictionary, d: Dictionary) -> void:
	var P := Run.P
	var s: Dictionary = w.s
	var v := P.thrust
	var u := v.normalized()
	if s.touch != null:
		# (a tenth of a second late still counts)
		P.thrust = s.touch.v
		if _turned(w, d, s.touch.e): return
		if Run.time - s.touch.t > d.late: _crashed(w, d, s.touch.e)
		else: P.thrust = s.touch.v * .02      # (you are stopped against it)
		return
	if v.length() < d.walk * 1.02 or Run.time - s.hit < 1: return
	for e: Enemy in Run.E:
		if not _here(e) or not Storeys.together(e, P): continue
		var to := e.position - P.position
		var gap := to.length() - e.r - P.r
		if gap > d.in_time or to.normalized().dot(u) < .55: continue
		if _turned(w, d, e): return
		if gap < 5:
			s.touch = {"e": e, "t": Run.time, "v": v}
			P.thrust = v * .02
			return
	for i in P.get_slide_collision_count():
		if u.dot(P.get_slide_collision(i).get_normal()) < -.6:
			_crashed(w, d, null)
			return


static func _turned(w: Dictionary, d: Dictionary, e) -> bool:
	if not _here(e) or not _loaded(w) and w.s.push < 1: return false
	var to: Vector2 = e.position - Run.P.position
	if absf(angle_difference(w.a, to.angle())) > .5 + asin(clampf(e.r / maxf(to.length(), 1), 0, 1)): return false
	if to.normalized().dot(Run.P.thrust.normalized()) < .3: return false
	var fast: float = maxf(Run.P.thrust.length(), d.walk)
	w.s.touch = null
	_cannon(w, e, d.turned, d.turned_throw)
	Run.P.thrust = -w.way * fast
	Run.txt(Run.P.x, Run.P.y - 30, "In time!", Combat.C("steam"), true)
	return true


static func _crashed(w: Dictionary, d: Dictionary, e) -> void:
	var P := Run.P
	var u := P.thrust.normalized()
	w.s.touch = null
	w.s.hit = Run.time
	w.s.push = 0.0
	P.thrust = -u * 150
	if not Run.safe(): Combat.deal(P, P.max * d.hurt, Color("#ff8080"), false)
	Run.shake = maxf(Run.shake, .25)
	Sound.play("hit_earth", P.position)
	w.marks.append({"k": "bump", "p": P.position + u * P.r, "t": Run.time, "life": .35})
	if not _here(e): return
	Crash.blow(e, d.hurt)
	if e.tier != "boss" and e.r < K("wind").huge: Combat.shove(e, u.x * 420, u.y * 420)


# ---------- light

static func _light(w: Dictionary, d: Dictionary) -> void:
	var on := _ray(w, 10)
	var e: Enemy = null if on.is_empty() else on[0][0]
	if e: w.end = on[0][1] + 6
	else: w.end = minf(w.end, maxf(40, w.aim.distance_to(w.o)))
	w.s.at = e.position if e else tip(w)
	_lit(w, d)
	if e: w.rows = [[e, d.dmg[0] + d.flame * w.s.from.size()]]
	w.glow = .5 + .08 * w.s.from.size()


## The flames on the ground that join in.
static func _lit(w: Dictionary, d: Dictionary) -> void:
	w.s.from = []
	for f in Run.FLAMES:
		if f.t >= f.life or f.storey != w.storey: continue
		var h := Flames.heart(f)
		var far: float = h.distance_to(w.s.at)
		if far > d.from or far > 24 and Novas.lit(h, h.direction_to(w.s.at), far - 20, f.storey) < far - 20: continue
		w.s.from.append(h)
		if flip(w) < 1 and w.s.from.size() > w.t * flip(w) / .15: break


# ---------- darkness

static func torn(e: Enemy) -> bool: return Run.CHANS.any(func(w): return w.el == "dark" and w.ended < 0 and is_same(w.s.on, e))
## (Umbra) Whom its shadows fight: the one you hold.
static func prey(w):
	return w.s.on if w is Dictionary and w.ended < 0 and _here(w.s.on) else null


static func _dark(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var on := _ray(w, 12)
	var e: Enemy = null if on.is_empty() else on[0][0]
	if not is_same(e, s.on):
		s.on = e
		s.tear = 0.0
	w.glow = .4
	if e == null: return
	w.end = on[0][1] + 6
	w.rows = [[e, d.dmg[0]]]
	_tear(w, d, dt, e)


## True when it comes off.
static func _tear(w: Dictionary, d: Dictionary, dt: float, e: Enemy) -> bool:
	var s: Dictionary = w.s
	s.tear += dt * flip(w)
	w.glow = .4 + .6 * s.tear / d.tears
	s.pic = Umbra.shape(e)
	if s.tear < d.tears: return false
	s.tear = 0.0
	Umbra._raise(e, w.base * ChannelData.BLOW * _strong(w), w.mods)
	Run.SHADES[-1].thief = w
	Run.SHADES[-1].p = e.position.lerp(w.get("tip", w.o), .4) if w.has("tip") else e.position.lerp(w.o, .4)
	return true


# ---------- letting go

static func _let_go(w: Dictionary) -> void:
	w.ended = w.t
	w.gone = K(w.el).after
	HeldRunes.let_go(w, "channel")
	if w.has("last") and w.t - w.last[1] < .35 and is_instance_valid(w.last[0]) and Run.P.hp > 0 and Run.P.stun <= 0 and Run.P.frozen <= 0: Spells.step_by(w.mods, w.last[0])
	match w.el:
		"wind": _throw(w)
		"plant": _bramble(w)
		"frost":
			for b in w.s.ice.duplicate(): _thaw(w, b)
			w.s.jets = []
		"sand":
			if w.s.get("closing") != null: _shut_in(w, K("sand"), w.s.closing.part + w.s.closing.arc)
			if w.s.shut != null: _crush(w)
			w.gone = K("sand").lasts + .5
		"steam":
			w.gone = .95
			if w.s.push >= 1:
				# (they have lost you in the cloud)
				for e in w.s.near:
					if not _here(e) or Run.time - w.s.near[e] > 1.2 or e.camp != "": continue
					e.set_meta("dazed", Run.time + K("steam").lost)
					e.set_meta("dazed_a", randf() * TAU)


static func _after(w: Dictionary) -> void:
	match w.el:
		"sand": _strip(w, K("sand"), 0.0)
		"plant":
			for h in w.s.net:
				# (all four roots draw back, and he comes a step with them)
				if h.has("pull") and w.t - w.ended >= h.free:
					h.erase("pull")
					if _here(h.e):
						var u: Vector2 = h.e.position.direction_to(w.s.feet) * minf(ChannelData.SEEK.pull, maxf(0, h.e.position.distance_to(w.s.feet) - 60) * 6)
						Combat.shove(h.e, u.x, u.y)
			for h in w.s.net: if is_instance_valid(h.e) and h.free >= 0 and w.t - w.ended < h.free and h.e.hp > 0: h.p = h.e.position


## Your book claps shut, and that is what sets it off: a dull thump, a puff of dust and a touch on the controller.
static func _clap(w: Dictionary) -> void:
	if w.has("echo"): return      # (it isn't your book that sounds)
	slam = Run.time
	slam_el = w.el
	Sound.play("book_close", Run.P.position, 4, .75)
	Controls.rumble(.3, .7, .14)


## (Run.clear_zone)
static func wipe() -> void:
	pressure = -9.0
	slam = -9.0

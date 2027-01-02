class_name Beams
## Your beams while you hold them, and what is left of them when you let go (v0.213, docs/haces.md, numbers in BeamData, drawn by BeamFX).
## Run.BEAMS holds them: {el, o (where you are), a and way (where to), aim (the very spot), t, ended (when you let go, or -1), gone (how long after that there is something to see),
## full, R, free, end, rows ([[whom, share a second], ...]), s (each element's own)...}. Gemini and Twin rays are two of them. Creatures' beams are their own.
## What isn't a creature is only reached along the line, and nothing of the element's own happens there.

static var on := {}      # (what a beam has left on each of them: {pollen, flower, doze, wear, lit, load...})


static func K(el: String) -> Dictionary: return BeamData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("beam", n)
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func _reach(e: Enemy) -> bool: return Storeys.reaches(Storeys.yours_now(), e)
static func live(w: Dictionary) -> bool: return Run.BEAMS.any(func(o): return is_same(o, w))
static func mark(e: Enemy) -> Dictionary: return on.get_or_add(e, {})
static func has_rune(w: Dictionary, r: String) -> bool: return w.mods.get("runes", []).has(r)
## How fast everything in it goes: spell speed, and Inversion.
static func haste(w: Dictionary) -> float: return maxf(.3, 1 + w.mods.speed)
static func big(w: Dictionary) -> float: return (1 + w.mods.area * .5) * (1.25 if M("Wide beam") else 1.0) * (1.6 if M("Sunbeam") else 1.0)


## (Run.clear_zone)
static func wipe(list: Array) -> void:
	for w in list: if w.s.get("wall") != null and is_instance_valid(w.s.wall.body): w.s.wall.body.queue_free()
	on = {}


# ---------- holding it

## (Spells.hold_slot) A frame of holding it. `per`: the mana it costs a second. Returns false if there is nothing to hold just now (and nothing to pay).
static func hold(ch: Dictionary, el: String, base: float, mods: Dictionary, to: Vector2, dt: float, per: float) -> bool:
	var P := Run.P
	var ws: Array = ch.get("ws", [])
	var fresh: bool = ch.held <= dt + .0001
	if fresh:
		ch.spent = false
		ch.wait = 0.0
		if el == "frost" and _burst_walls(): ch.wait = K("frost").again
	if ch.get("spent", false) or ch.held < ch.get("wait", 0.0): return false
	if fresh or ws.is_empty() or ws[0].ended >= 0 or ws[0].el != el or not live(ws[0]):
		for w in ws: if w.ended < 0: _let_go(w)
		ws = []
		var from: Vector2 = Spells._free_point(Spells.far_point(to, mods)) if mods.get("runes", []).has("distance") else P.position
		var aim := from + (to - P.position)
		var sides := [-BeamData.TWIN, BeamData.TWIN] if M("Twin rays") else [0.0]
		var turns := [-BeamData.GEMINI, BeamData.GEMINI] if mods.get("runes", []).has("gemini") else [0.0]
		for s: float in sides:
			for u: float in turns:
				var w := _open(el, aim, from)
				w.merge({"side": s, "turn": u, "k": (.6 if sides.size() > 1 and not Rules.merged("beam", 14) else 1.0) * (RuneData.TWIN_K if turns.size() > 1 else 1.0), "slot": int(mods.get("slot", -1)), "ch": ch}, true)
				if el == "steam": w.s.p = clampf(ch.get("press", 0.0) - (Run.time - ch.get("press_t", -9.0)) / K("steam").drops, 0, 1)
				ws.append(w)
		ch.ws = ws
		Sound.play("cast", P.position)
	for i in ws.size():
		var w: Dictionary = ws[i]
		if w.ended >= 0: continue
		w.merge({"fresh": true, "base": base, "mods": mods, "tier": int(mods.get("tier", 0)), "aim": to, "per": per}, true)
		_go(w, dt)
		if w.ended >= 0: continue
		if i == 0:
			var at = null
			if not w.rows.is_empty(): at = w.rows[0][0].position
			HeldRunes.held(w, dt, at, per)
		if not w.rows.is_empty(): w.last = [w.rows[0][0], w.t]
	if ws.all(func(w): return w.ended >= 0): ch.spent = true      # (it let go by itself: press again)
	return true


static func _open(el: String, to: Vector2, from: Vector2) -> Dictionary:
	var w := {"el": el, "o": from, "a": (to - from).angle(), "way": Vector2.RIGHT, "aim": to, "t": 0.0, "ended": -1.0, "gone": 0.0, "full": 0.0, "R": 0.0, "free": 0.0, "end": 0.0, "rows": [], "tick": 0.0, "wide": 1.0,
		"fresh": true, "base": 0.0, "mods": {}, "per": 20.0, "tier": 0, "seed": randi() % 1000, "storey": Storeys.yours_now() if Storeys.on() else -1, "side": 0.0, "turn": 0.0, "k": 1.0, "burn": {}, "flare": 2.0, "flash": -9.0,
		"slot": -1, "branch": [], "s": {}}
	match el:
		"fire": w.s = {"tip": null, "path": [], "gone": 0.0, "last": -9.0, "blasts": [], "hit": {}, "rest": 0.0}
		"water": w.s = {"p": null, "pools": []}
		"earth": w.s = {"in": []}
		"wind": w.s = {"spin": 0.0, "by": 0.0, "was": w.a}
		"lightning": w.s = {"pts": [], "nodes": [], "pools": [], "sparked": {}}
		"steel": w.s = {"n": null, "nailed": -1.0, "was": null, "cut": {}, "slits": [], "back": null, "done": {}}
		"plant": w.s = {}
		"frost": w.s = {"wall": null}
		"sand": w.s = {"tick": 0.0, "sum": {}}
		"steam": w.s = {"p": 0.0, "bad": false}
		"light": w.s = {"pops": [], "jumps": []}
		"dark": w.s = {"e": null, "rel": null, "held": {}, "left": [], "tracks": []}
	Run.BEAMS.append(w)
	return w


static func update(dt: float) -> void:
	if not on.is_empty(): _marks(dt)
	if Run.BEAMS.is_empty(): return
	for w in Run.BEAMS:
		if w.ended < 0:
			if not w.fresh: _let_go(w)
			w.fresh = false
		if w.ended >= 0:
			w.t += dt
			_after(w, dt)
	Run.BEAMS = Run.BEAMS.filter(func(w): return w.ended < 0 or w.t - w.ended < w.gone)


static func _go(w: Dictionary, dt: float) -> void:
	var P := Run.P
	var d: Dictionary = K(w.el)
	w.t += dt
	w.full = d.long * (1 + w.mods.range) * (1.3 if M("Long beam") else 1.0)
	if has_rune(w, "distance"):
		HeldRunes.circle(w, dt)
		w.aim = w.o + Vector2.from_angle(w.a) * minf(w.full, BeamData.AHEAD.get(w.el, 300.0))
	else: w.o = w.get("at", P.position)
	if w.turn != 0: w.aim = w.o + (w.aim - w.o).rotated(w.turn)
	if has_rune(w, "seeking"): w.aim = _sought(w)
	if w.side != 0:
		var off: Vector2 = w.o.direction_to(w.aim).orthogonal() * w.side
		w.o += off
		w.aim += off
	var to: float = (w.aim - w.o).angle() if w.aim.distance_to(w.o) > 4 else w.a
	if w.el == "steam" and w.t > dt + .0001:
		var most: float = lerpf(d.turns[0], d.turns[1], w.s.p) * dt
		to = w.a + clampf(angle_difference(w.a, to), -most, most)
	w.a = to
	w.way = Vector2.from_angle(w.a)
	w.R = minf(w.full, w.R + d.goes * haste(w) * dt)
	w.free = Lances._free(w.o, w.way, w.full, w.storey)
	w.end = minf(w.R, w.free)
	w.rows = []
	w.wide = big(w)
	match w.el:
		"fire": _fire(w, d, dt)
		"water": _water(w, d, dt)
		"earth": _earth(w, d, dt)
		"wind": _wind(w, d, dt)
		"lightning": _lightning(w, d)
		"steel": _steel(w, d, dt)
		"plant": _plant(w, d, dt)
		"frost": w.rows = _line(w, d.half).map(func(e): return [e, d.dmg[0]])
		"sand": _sand(w, d, dt)
		"steam": _steam(w, d, dt)
		"light": _light(w, d, dt)
		"dark": _dark(w, d, dt)
	if w.ended >= 0: return
	if w.free < w.full and w.end >= w.free - 1 and w.storey <= 0 and not w.el in ["fire", "water", "steel", "dark", "lightning"]: MagicMarks.hit(w.el, w.o + w.way * w.free, w.way, .8)
	_branches(w)
	w.tick -= dt
	if w.tick <= 0:
		w.tick = maxf(w.tick, -dt) + BeamData.EACH / (1 + w.mods.cdr)
		_strike(w)
	if M("Overheat") and w.t >= w.flare:
		w.flare += 2.0
		w.flash = Run.time
		for e in _line(w, d.half * 2): _hit(w, e, 1.0, {"no_proc": true})


## Those the line touches (creatures only), the nearest first.
static func _line(w: Dictionary, half: float, far := -1.0) -> Array:
	return Channels._ray(w, half * w.wide, far).filter(func(q): return q[0].trouble == "").map(func(q): return q[0])


## Seeking: toward whoever is nearest your aim, and right onto them if they are close to it.
static func _sought(w: Dictionary) -> Vector2:
	var best: Enemy = null
	var bd := INF
	for e: Enemy in Run.E:
		if not _here(e) or not _reach(e): continue
		var v: Vector2 = e.position - w.o
		if v.length() > w.full + e.r: continue
		var off := absf(angle_difference((w.aim - w.o).angle(), v.angle()))
		if off > RuneData.SEEK_CONE: continue
		var q: float = off * 260 + e.position.distance_to(w.aim) * .25
		if q < bd:
			bd = q
			best = e
	return best.position if best else w.aim


# ---------- what it hurts

static func _strong(w: Dictionary) -> float: return w.k * (1.2 if M("Focus") else 1.0)


static func _mods(w: Dictionary) -> Dictionary:
	if not M("Ignite"): return w.mods
	var m: Dictionary = w.mods.duplicate()
	m.statusDur += 1
	return m


## One blow of it. `share`: of a normal one.
static func _hit(w: Dictionary, e: Enemy, share: float, opts := {}) -> void:
	if not _here(e) and e.trouble == "": return
	var o := {"form": "beam", "no_proc": Run.rand() > .3}
	if w.el == "plant": o.no_status = true      # (its own would root them)
	o.merge(opts, true)
	if M("Lens") and Run.rand() < .25:
		var m: Dictionary = w.mods.duplicate()
		m.tier = int(m.get("tier", 0)) + 1
		w = w.duplicate()
		w.mods = m
	var had := Run.fx_ctx
	Run.fx_ctx = {"tier": w.tier, "el": w.el} if w.tier > 0 else {}
	Channels.breathing = w.el == "frost"
	Combat.hit_enemy(e, w.base * BeamData.HIT * share * _strong(w) / (1.3 if w.el == "earth" else 1.0), w.el, _mods(w), o)
	Channels.breathing = false
	Run.fx_ctx = had


static func _strike(w: Dictionary) -> void:
	var got := []
	for q in w.rows:
		var e: Enemy = q[0]
		got.append(e)
		var n: int = w.burn.get(e, 0) + 1
		w.burn[e] = n
		_hit(w, e, q[1] * BeamData.EACH * (minf(2, 1 + n * .08) if M("Burn-in") else 1.0))
		# (darkness counts one blow a second)
		if w.el == "dark" and _here(e) and Run.time - float(mark(e).get("night", -9.0)) >= 1:
			mark(e).night = Run.time
			Umbra.darken(e, w.base * BeamData.HIT, w.mods)
	for e in w.burn.keys(): if not got.has(e): w.burn.erase(e)
	for b in w.branch:
		for e in Spells._line_hits(b[0].x, b[0].y, b[1].x, b[1].y, K(w.el).half):
			if e.trouble != "" or got.has(e) or not _here(e): continue
			got.append(e)
			_hit(w, e, K(w.el).dmg[0] * BeamData.EACH * BeamData.PRISM_K, {"no_proc": true})
	if w.el in MagicData.LATE: return
	for q in Channels._ray(w, 12, w.full):
		if q[0].trouble != "": Combat.hit_enemy(q[0], w.base * _strong(w), w.el, w.mods, {"form": "beam", "no_proc": true, "way": w.way})


## Prism: at its end it splits in two.
static func _branches(w: Dictionary) -> void:
	w.branch = []
	if not M("Prism") or w.R < w.full * .98 or w.free < w.full and not w.el in ["fire", "water", "steel", "dark"]: return
	var from := tip(w)
	for da: float in [-.45, .45]:
		var u := Vector2.from_angle(w.a + da)
		w.branch.append([from, from + u * Lances._free(from, u, BeamData.PRISM, w.storey)])


## Where it ends.
static func tip(w: Dictionary) -> Vector2:
	match w.el:
		"fire": if w.s.tip != null: return w.s.tip
		"water": if w.s.p != null: return w.s.p
		"steel": if w.s.n != null: return w.s.n
		"dark": if w.s.e != null: return w.s.e
		"lightning": if not w.s.pts.is_empty(): return w.s.pts[-1]
	return w.o + w.way * w.end


# ---------- fire

static func _fire(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var to: Vector2 = w.o + w.way * minf(clampf(w.aim.distance_to(w.o), 30, w.full), w.free)
	if s.tip == null:
		s.tip = w.o + w.way * 22
		s.path = [[s.tip, w.t]]
	var was: Vector2 = s.tip
	s.tip = was.move_toward(to, d.goes * haste(w) * dt)
	# (the line goes to where its point has got to)
	if s.tip.distance_to(w.o) > 8: w.a = (s.tip - w.o).angle()
	w.way = Vector2.from_angle(w.a)
	w.free = Lances._free(w.o, w.way, w.full, w.storey)
	w.end = minf(s.tip.distance_to(w.o), w.free)
	s.tip = w.o + w.way * w.end
	w.R = maxf(w.end, w.full if M("Prism") else 0.0)
	w.rows = _line(w, d.half, w.end).map(func(e): return [e, d.dmg[0]])
	var gone: float = was.distance_to(s.tip)
	s.gone += gone
	if gone > .4:
		s.path.append([s.tip, w.t])
		s.rest = 0.0
	else: s.rest += dt
	while s.gone >= d.apart:
		s.gone -= d.apart
		_fuse(w, s.tip - was.direction_to(s.tip) * minf(s.gone, gone))
	if s.rest > .05 and w.t - s.last >= d.still: _fuse(w, s.tip)
	_blasts(w, d)


static func _fuse(w: Dictionary, p: Vector2) -> void:
	w.s.last = w.t
	w.s.blasts.append({"p": p, "t": w.t + K("fire").fuse / haste(w), "done": false, "seed": randi() % 1000, "lone": w.s.rest > .05})


static func _blasts(w: Dictionary, d: Dictionary) -> void:
	var s: Dictionary = w.s
	var R: float = d.round * (1 + w.mods.area)
	for b in s.blasts:
		if b.done or w.t < b.t: continue
		b.done = true
		Sight.noise(b.p, "fire")
		Sound.play("hit_fire", b.p, -2, 1.0 + .2 * OrbFX.rnd(b.seed))
		for e in Run.enemies_near(b.p.x, b.p.y, R):
			if not _here(e) or w.t - float(s.hit.get(e, -9.0)) < d.rest: continue
			s.hit[e] = w.t
			_hit(w, e, d.dmg[1], {"at": b.p})
	s.blasts = s.blasts.filter(func(b): return w.t - b.t < 2.2)
	while s.path.size() > 2 and w.t - s.path[1][1] > d.fuse / haste(w) + .1: s.path.pop_front()


# ---------- water

static func _water(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var to := Spells._free_point(w.o + w.way * clampf(w.aim.distance_to(w.o), 56, w.full))
	s.p = to if s.p == null else (s.p as Vector2).move_toward(to, d.goes * haste(w) * dt)
	w.end = w.o.distance_to(s.p)
	if w.t < d.falls: return
	if s.pools.is_empty() or s.pools[-1].off >= 0 or s.pools[-1].p.distance_to(s.p) > d.moved:
		if not s.pools.is_empty() and s.pools[-1].off < 0: s.pools[-1].off = w.t
		s.pools.append({"p": s.p, "t": w.t, "off": -1.0, "seed": randi() % 1000})
	_pool(w, d)


static func pool_r(w: Dictionary, q: Dictionary) -> float:
	var d := K("water")
	return lerpf(d.pool[0], d.pool[1], clampf(((w.t if q.off < 0 else q.off) - q.t) * haste(w) / d.grows, 0, 1)) * w.wide


static func _pool(w: Dictionary, d: Dictionary) -> void:
	w.s.pools = w.s.pools.filter(func(q): return q.off < 0 or w.t - q.off < d.dries)
	if w.s.pools.is_empty() or w.s.pools[-1].off >= 0: return
	var q: Dictionary = w.s.pools[-1]
	w.rows = Run.enemies_near(q.p.x, q.p.y, pool_r(w, q)).filter(func(e): return _here(e)).map(func(e): return [e, d.dmg[0]])


# ---------- earth

static func _earth(w: Dictionary, d: Dictionary, dt: float) -> void:
	w.s.in = _line(w, d.half)
	for e in w.s.in:
		w.rows.append([e, d.dmg[0]])
		var m := mark(e)
		m.load = minf(d.most, m.get("load", 0.0) + dt * haste(w))
		m.load_t = Run.time


static func _knees(w: Dictionary, d: Dictionary) -> void:
	for e in w.s.in:
		if not _here(e): continue
		var m := mark(e)
		m.fell = Run.time
		if e.tier == "boss":
			if e.def.id in BeamData.PEOPLE or e.def.has("person"): Combat.stun_e(e, d.person)
			continue
		Novas.cut(e)
		var secs: float = d.knees * clampf(m.get("load", 0.0) / d.most, .2, 1)
		Combat.stun_e(e, secs)
		m.knees = Run.time + secs
	if not w.s.in.is_empty(): Sound.play("hit_earth", w.s.in[0].position, 2, .8)


# ---------- wind

static func tube(w: Dictionary, x: float) -> float: return BeamData.SQ * (.3 + .3 * pow(clampf(x / w.full, 0, 1), .7)) * w.wide


static func _wind(w: Dictionary, d: Dictionary, dt: float) -> void:
	w.s.by = angle_difference(w.s.was, w.a)
	w.s.was = w.a
	w.s.spin = lerpf(w.s.spin, absf(w.s.by) / maxf(dt, .001), minf(1, dt * 14))
	w.rows = _line(w, d.half).map(func(e): return [e, d.dmg[0]])


## (Spells.update) What flies through a tube of wind, before it moves.
static func pipe(p: Dictionary, dt: float) -> void:
	for w in Run.BEAMS:
		if w.el != "wind" or w.ended >= 0: continue
		var d := K("wind")
		var v: Vector2 = Vector2(p.x, p.y) - w.o
		var x := v.dot(w.way)
		var y := v.dot(w.way.orthogonal())
		if x < -6 or x > w.end or absf(y) > tube(w, x) + p.r * .5: continue
		if p.team == "enemy":
			if not p.has("swept"): p.swept = signf(y) if absf(y) > 3 else (1.0 if randi() % 2 else -1.0)
			var go := Vector2(p.vx, p.vy)
			var out: Vector2 = w.way.orthogonal() * p.swept + w.way * .35
			go = Vector2.from_angle(go.angle() + clampf(angle_difference(go.angle(), out.angle()), -d.sweeps * dt, d.sweeps * dt)) * go.length()
			p.vx = go.x
			p.vy = go.y
			continue
		if not p.has("piped"):
			p.merge({"piped": w, "vx": p.vx * d.fast, "vy": p.vy * d.fast, "life": p.life * d.farther / d.fast, "dmg": p.dmg * (1 + d.more * w.k), "loose": false}, true)
		if p.loose or not is_same(p.piped, w): continue
		if w.s.spin > d.turns:
			p.loose = true
			continue
		# (it goes round with the tube)
		var at: Vector2 = w.o + v.rotated(w.s.by)
		var fast := Vector2(p.vx, p.vy).length()
		var to := Vector2.from_angle(lerp_angle(Vector2(p.vx, p.vy).angle() + w.s.by, w.a, minf(1, dt * 8))) * fast
		p.merge({"x": at.x, "y": at.y, "vx": to.x, "vy": to.y}, true)


## (Spells.cast_slot) A lance, a wave or a chain sent along the tube.
static func blown(mods: Dictionary, from: Vector2, to: Vector2, form: String) -> void:
	if not form in ["lance", "wave", "chain"]: return
	for w in Run.BEAMS:
		if w.el != "wind" or w.ended >= 0 or from.distance_to(w.o) > 40 or absf(angle_difference(w.a, (to - from).angle())) > .3: continue
		var d := K("wind")
		mods.speed = (1 + mods.speed) * d.fast - 1
		mods.dmg = (1 + mods.dmg) * (1 + d.more) - 1
		mods.range = (1 + mods.range) * d.farther - 1
		return


# ---------- lightning

## What draws it: [[where, and, if it is a thread, where it ends], ...].
static func _metal() -> Array:
	var out := Orbits.blades().map(func(p): return [p])
	for w in Run.BEAMS: if w.el == "steel" and w.ended < 0 and w.s.nailed >= 0: out.append([w.s.n, w.o + w.way * 20])
	for l in Run.LANCES: if l.el == "steel" and is_instance_valid(l.s.get("body")): out.append([Lances.end(l), Lances.foot(l)])
	for c in Run.LINKS:
		if c.el != "steel" or c.ended >= 0: continue
		for e in c.met: if Chains._here(e): out.append([e.position])
	return out


## Water on the ground: [[where, how big], ...].
static func puddles() -> Array:
	var out := []
	for w in Run.BEAMS: if w.el == "water": for q in w.s.pools: if q.off < 0 or w.t - q.off < .8: out.append([q.p, pool_r(w, q)])
	for w in Run.AURAS: if w.el == "water" and w.ended < 0: out.append([w.o, w.R])      # (the lake of your aura too)
	for z in Run.ZN: if z.kind == "whirl": out.append([Vector2(z.x, z.y), z.r])
	for q in Run.SPRUNG: if q.el == "water": out.append([Vector2(q.x, q.y), q.R])
	return out


static func _lightning(w: Dictionary, d: Dictionary) -> void:
	var s: Dictionary = w.s
	var left: float = w.R
	var metal := _metal()
	var p: Vector2 = w.o
	var way: Vector2 = w.way
	var pts := [p]
	var nodes := []
	var first := true
	for step in 16:
		if left < 6: break
		var wall := Lances._free(p, way, left, w.storey)
		var hit := wall < left
		var ice := _ice_ahead(p, way, wall)
		# the nearest piece of metal it can go to
		var best := -1
		var near := INF
		for i in metal.size():
			var m: Vector2 = metal[i][0]
			var v := m - p
			var x := v.dot(way)
			var y := absf(v.dot(way.orthogonal()))
			if first and (x < 10 or y > d.near or y > x * .9) or not first and v.length() > d.near and (x < 10 or y > d.near * .5): continue
			if v.length() < 4 or v.length() > left or v.length() > near: continue
			if Lances._free(p, v.normalized(), v.length(), w.storey) < v.length() - 14: continue
			near = v.length()
			best = i
		if best >= 0:
			var m: Array = metal.pop_at(best)
			way = p.direction_to(m[0])
			left -= near
			p = m[0]
			pts.append(p)
			nodes.append(p)
			if m.size() > 1 and p.distance_to(m[1]) <= left:      # (it runs the whole thread)
				way = p.direction_to(m[1])
				left -= p.distance_to(m[1])
				p = m[1]
				pts.append(p)
			first = false
			continue
		first = false
		if ice >= 0:
			wall = ice
			hit = true
		var to := p + way * wall
		pts.append(to)
		left -= wall
		if not hit: break
		nodes.append(to)
		s.n = s.get("n", 0) + 1
		if s.n > d.times: break
		way = way.bounce(_ice_side(p, way) if ice >= 0 else _wall_side(to, way, w.storey))
		p = to + way * 5
		if left > 6: MagicMarks.hit("lightning", to, way, .5)
	s.n = 0
	s.pts = pts
	s.nodes = nodes
	w.end = p.distance_to(w.o)
	# whom it goes through, once or twice
	var n := {}
	s.pools = puddles()
	var wet := []
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		for e: Enemy in Run.E:
			if _here(e) and _reach(e) and Hits.along(e, a.x, a.y, b.x, b.y, d.half * w.wide) >= 0: n[e] = n.get(e, 0) + 1
		for q in s.pools: if not wet.has(q) and Geometry2D.get_closest_point_to_segment(q[0], a, b).distance_to(q[0]) < q[1]: wet.append(q)
	s.pools = wet
	for q in wet: for e in Run.enemies_near(q[0].x, q[0].y, q[1]): if _here(e) and not n.has(e): n[e] = 1
	for e in n: w.rows.append([e, d.dmg[0] * mini(2, n[e])])
	w.rows.sort_custom(func(x, y): return x[0].position.distance_squared_to(w.o) < y[0].position.distance_squared_to(w.o))
	for q in nodes:
		for e in Run.enemies_near(q.x, q.y, d.round):
			if not _here(e) or w.t - float(s.sparked.get(e, -9.0)) < d.rest: continue
			s.sparked[e] = w.t
			_hit(w, e, d.spark, {"no_proc": true, "again": true})


## Which way the wall there looks.
static func _wall_side(p: Vector2, way: Vector2, storey: int) -> Vector2:
	var out := Vector2.ZERO
	for i in 16:
		var u := Vector2.from_angle(i * TAU / 16)
		if Run.zone.blocks_magic(p + way * 4 + u * 15, 3, storey): out -= u
	return out.normalized() if out.length() > .3 else -way


## A wall of your ice in the way: how far, or -1.
static func _ice_ahead(p: Vector2, way: Vector2, L: float) -> float:
	var best := -1.0
	for w in Run.BEAMS:
		if not stands(w): continue
		for c in w.s.wall.cells:
			if c.out >= 0: continue
			var v: Vector2 = c.p - p
			var x := v.dot(way)
			if x < 24 or x > L or absf(v.dot(way.orthogonal())) > 13: continue
			if best < 0 or x - 10 < best: best = x - 10
	return best
static func _ice_side(p: Vector2, way: Vector2) -> Vector2:
	for w in Run.BEAMS: if stands(w):
		var u: Vector2 = Vector2.from_angle(w.s.wall.a).orthogonal()
		return u * -signf(u.dot(way)) if absf(u.dot(way)) > .02 else -way
	return -way


# ---------- steel

static func _steel(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	if s.n == null:
		s.n = w.o + w.way * minf(clampf(w.aim.distance_to(w.o), 60, w.full), w.free)
		s.to = w.o.distance_to(s.n) / (d.goes * haste(w))
		s.len = w.o.distance_to(s.n)
	var v: Vector2 = s.n - w.o
	w.a = v.angle()
	w.way = Vector2.from_angle(w.a)
	w.end = v.length()
	if w.t < s.to: return
	if s.nailed < 0:
		s.nailed = w.t
		Sound.play("hit_steel", s.n, -2, 1.2)
	w.free = Lances._free(w.o, w.way, w.end, w.storey)
	# (too far, or round a corner: it lets go by itself)
	if w.end > maxf(w.full, s.len) + 10 or w.free < w.end - 30:
		_let_go(w)
		return
	w.rows = _line(w, d.half, w.end).map(func(e): return [e, d.dmg[0]])
	if s.was != null and s.was.distance_to(w.o) > .2:
		var moved: float = s.was.distance_to(w.o)
		var many := clampi(ceili(moved / 8), 1, 8)
		for e: Enemy in Run.E:
			if not _here(e) or not _reach(e) or w.t - float(s.cut.get(e, -9.0)) < d.rest: continue
			for i in many:
				var a: Vector2 = s.was.lerp(w.o, (i + 1.0) / many)
				if Hits.along(e, a.x, a.y, s.n.x, s.n.y, d.half) < 0: continue
				# how fast the thread goes by there
				var u := clampf(1 - a.distance_to(e.position) / maxf(1, a.distance_to(s.n)), 0, 1)
				var fast: float = absf((w.o - s.was).dot(w.way.orthogonal())) / maxf(dt, .001) * u
				if fast < d.least: break
				s.cut[e] = w.t
				s.slits.append({"e": e, "a": w.a, "t": w.t})
				_hit(w, e, d.dmg[1] * clampf(fast / d.sweep, 0, 1), {"no_proc": true})
				break
	s.was = w.o


static func tight(w: Dictionary) -> float: return clampf(((w.t if w.ended < 0 else w.ended) - w.s.nailed) * haste(w) / K("steel").tight, 0, 1) if w.s.nailed >= 0 else 0.0


## The blade flies back along the thread to your hand.
static func _returns(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	if s.back == null or s.has("home"): return
	var hand := Run.P.position if not w.has("at") else w.o as Vector2
	var was: Vector2 = s.back
	s.back = was.move_toward(hand, d.back * dt)
	for e: Enemy in Run.E:
		if not _here(e) or not _reach(e) or s.done.has(e) or Hits.along(e, was.x, was.y, s.back.x, s.back.y, 14) < 0: continue
		s.done[e] = true
		s.slits.append({"e": e, "a": (hand - was).angle(), "t": w.t})
		_hit(w, e, lerpf(d.returns[0], d.returns[1], tight(w)), {"no_proc": false})
	if s.back.distance_to(hand) < 20:
		s.home = w.t
		w.gone = w.t - w.ended + .45
		Sound.play("hit_steel", hand, -8, 1.6)


# ---------- plant

static func _plant(w: Dictionary, d: Dictionary, dt: float) -> void:
	if w.t < d.opens:
		w.R = 0.0
		w.end = 0.0
		return
	for e in _line(w, d.half):
		var m := mark(e)
		if dozes_now(e): continue
		w.rows.append([e, d.boss if e.tier == "boss" else d.dmg[0]])
		if m.get("flower", -9.0) > Run.time: continue
		m.pollen = m.get("pollen", 0.0) + dt * haste(w)
		m.pollen_t = Run.time
		if m.pollen < d.blooms: continue
		m.pollen = 0.0
		m.flower0 = Run.time
		m.flower = Run.time + d.flower
		var secs: float = d.sleeps[e.tier]
		Sound.play("hit_plant", e.position, 0, .8)
		if secs <= 0: continue
		m.flower = Run.time + secs
		m.doze = Run.time + secs
		m.doze0 = Run.time
		m.look = e.rotation_face
		Novas.cut(e)


static func dozes_now(e) -> bool: return on.has(e) and on[e].get("doze", -9.0) > Run.time


## (Creatures.update) Asleep: it does nothing else.
static func dozes(e: Enemy, dt: float, zone: Zone) -> bool:
	if e.hp <= 0 or not dozes_now(e): return false
	e.cd = maxf(e.cd, .4)
	e.move(dt, Vector2.ZERO, zone)
	return true


## (Combat.hit_enemy) A blow of another spell pulls the flower off: half as much again, and it wakes.
static func plucked(e: Enemy, base: float, el: String, opts: Dictionary) -> float:
	if not on.has(e) or opts.get("form", "") == "beam" and el == "plant": return base
	var m: Dictionary = on[e]
	if m.get("flower", -9.0) <= Run.time: return base
	m.flower = -9.0
	m.doze = -9.0
	m.pop = Run.time
	m.pop_at = e.position
	return base * K("plant").more


# ---------- frost

static func stands(w: Dictionary) -> bool: return w.el == "frost" and w.s.wall != null and w.s.wall.brk < 0 and w.s.wall.melt < 0


## What is left of the line, standing up.
static func _rise(w: Dictionary, d: Dictionary) -> void:
	if w.has("echo") or w.ended < d.sets: return
	for o in Run.BEAMS: if stands(o) and not is_same(o, w) and Run.time - o.s.wall.at > .05: _melt(o)
	var cells := []
	var x := 50.0
	while x < w.end - 4:
		var p: Vector2 = w.o + w.way * x + w.way.orthogonal() * 9 * (OrbFX.rnd(cells.size() * 3 + w.seed) - .5)
		if p.distance_to(Run.P.position) > 30 and not Mates.list.any(func(m): return m.position.distance_to(p) < 26):
			cells.append({"d": x, "p": p, "r": BeamData.SQ * (.26 + .2 * OrbFX.rnd(cells.size() * 5 + w.seed)), "i": cells.size(), "hp": d.knocks, "out": -1.0, "shape": null})
		x += 21
	if cells.is_empty(): return
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(maxi(0, w.storey))
	b.collision_mask = 0
	for c in cells:
		var q := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(24, 24)
		q.shape = r
		q.position = w.o + w.way * c.d
		q.rotation = w.a
		b.add_child(q)
		c.shape = q
	w.s.wall = {"cells": cells, "body": b, "a": w.a, "t": w.t, "at": Run.time, "brk": -1.0, "melt": -1.0, "in": [], "knocks": {}, "stops": []}
	w.gone = d.stands + d.melts + .3
	for e in _line(w, 16):
		if e.tier == "boss":
			_hit(w, e, d.bursts, {"no_proc": true})
			_gap(w, e.position, e.r + 20)
			continue
		Novas.cut(e)
		b.add_collision_exception_with(e)
		Combat.control(e, "freeze")
		w.s.wall.in.append({"e": e, "till": w.t + d.holds[e.tier], "big": e.r})
		Run.txt(e.x, e.y - 30, "Frozen", Combat.C("frost"), true)
	for e: Enemy in Run.E: if _here(e) and cells.any(func(c): return c.p.distance_to(e.position) < e.r + 14): b.add_collision_exception_with(e)
	Run.zone.add_child(b)
	Sound.play("hit_frost", w.o + w.way * w.end * .5, 4, .7)


static func _gap(w: Dictionary, p: Vector2, r: float) -> void:
	var some := false
	for c in w.s.wall.cells:
		if c.out >= 0 or c.p.distance_to(p) > r: continue
		some = true
		c.out = w.t
		if is_instance_valid(c.shape): c.shape.set_deferred("disabled", true)
	if some: Sound.play("hit_frost", p, 2, 1.1)


static func _wall(w: Dictionary, d: Dictionary, dt: float) -> void:
	var k: Dictionary = w.s.wall
	for q in k.in.duplicate():
		if not _here(q.e): k.in.erase(q)
		elif w.t >= q.till or k.brk >= 0 or k.melt >= 0:
			k.in.erase(q)
			q.e.frozen = minf(q.e.frozen, .05)
			if k.brk < 0 and k.melt < 0: _gap(w, q.e.position, q.e.r + 14)
		else: q.e.frozen = maxf(q.e.frozen, .1)
	if not stands(w): return
	if w.t - w.ended >= d.stands: return _melt(w)
	# whoever wants to get through strikes it
	for e: Enemy in Run.E:
		if not _here(e) or not e.aggro or e.frozen > 0 or e.stun > 0 or dozes_now(e) or k.in.any(func(q): return is_same(q.e, e)): continue
		var near: Dictionary = {}
		for c in k.cells: if c.out < 0 and c.p.distance_to(e.position) < e.r + 26 and (near.is_empty() or c.p.distance_to(e.position) < near.p.distance_to(e.position)): near = c
		if near.is_empty() or (near.p - e.position).dot(Run.P.position - e.position) <= 0: continue
		k.knocks[e] = k.knocks.get(e, 0.0) + dt
		if k.knocks[e] < d.every: continue
		k.knocks[e] = 0.0
		near.hp -= 3 if e.tier == "boss" else 1
		near.hurt = w.t
		Sound.play("hit_frost", near.p, -2, 1.3)
		if near.hp <= 0: _gap(w, near.p, d.gap)


static func _melt(w: Dictionary) -> void:
	w.s.wall.melt = w.t
	w.gone = w.t - w.ended + K("frost").melts
	if is_instance_valid(w.s.wall.body): w.s.wall.body.queue_free()
	for q in w.s.wall.in: if is_instance_valid(q.e): q.e.frozen = minf(q.e.frozen, .05)


## Pressed again: it bursts.
static func _burst_walls() -> bool:
	var some := false
	for w in Run.BEAMS:
		if not stands(w): continue
		some = true
		var d := K("frost")
		var k: Dictionary = w.s.wall
		k.brk = w.t
		w.gone = w.t - w.ended + 1.0
		if is_instance_valid(k.body): k.body.queue_free()
		var cells: Array = k.cells.filter(func(c): return c.out < 0)
		for q in k.in: if is_instance_valid(q.e): q.e.frozen = minf(q.e.frozen, .05)
		for e: Enemy in Run.E:
			if _here(e) and _reach(e) and cells.any(func(c): return Hits.touch(e, c.p.x, c.p.y, d.round + 8)): _hit(w, e, d.bursts, {"no_proc": false})
		Run.shake = maxf(Run.shake, .15)
		Sound.play("hit_frost", k.cells[k.cells.size() / 2].p, 6, .9)
	return some


## (Spells.update) Does something of theirs run into the ice?
static func halts(p: Dictionary) -> bool:
	for w in Run.BEAMS:
		if not stands(w): continue
		for c in w.s.wall.cells:
			if c.out >= 0 or c.p.distance_to(Vector2(p.x, p.y)) > p.r + 15: continue
			w.s.wall.stops.append({"p": Vector2(p.x, p.y), "t": w.t})
			return true
	return false


# ---------- sand

static func _sand(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var them := _line(w, d.half)
	for e in them:
		var m := mark(e)
		m.wear = minf(d.grows, m.get("wear", 0.0) + dt * haste(w))
		m.wear_t = Run.time
		_blunt(e, m)
		if not w.rows.any(func(q): return is_same(q[0], e)): w.rows.append([e, 0.0])
	s.tick -= dt
	if s.tick > 0: return
	s.tick += d.every / (1 + w.mods.cdr)
	for e in them:
		var m := mark(e)
		# ten scratches a second, but only one number, which goes up; and what sets something off counts once
		var whole: bool = Run.time - float(m.get("whole", -9.0)) >= 1
		if whole: m.whole = Run.time
		var n := Run.TX.size()
		var hp: float = e.hp
		_hit(w, e, lerpf(d.dmg[0], d.dmg[1], m.wear / d.grows) * d.every, {} if whole else {"no_proc": true, "no_status": true, "again": true})
		var all: Dictionary = s.sum.get(e, {})
		var said := Run.TX.slice(n)
		Run.TX.resize(n)
		for q in said: if not q.s.is_valid_float(): Run.TX.append(q)
		if all.is_empty() or not Run.TX.any(func(q): return is_same(q, all.tx)):
			Run.txt(e.x, e.y - e.r - 8, "0", Combat.C("sand"), false, .8, w.tier)
			all = {"n": 0.0, "tx": Run.TX[-1]}
			s.sum[e] = all
		all.n += maxf(0, hp - e.hp)
		all.tx.merge({"s": str(roundi(all.n)), "t": .7, "x": e.x, "y": e.y - e.r - 8}, true)
	w.tick = maxf(w.tick, .0)


## How much of its blows is left. (It doesn't add to what steam takes off: the greater counts.)
static func _blunt(e: Enemy, m: Dictionary) -> void:
	if not m.has("dmg0"): m.dmg0 = e.dmg
	var left: float = 1 - minf(K("sand").most[e.tier], m.wear * K("sand").wears)
	e.dmg = m.dmg0 * (minf(1, left / .75) if e.st.steam > 0 else left)


# ---------- steam

static func _steam(w: Dictionary, d: Dictionary, dt: float) -> void:
	w.s.p = minf(1, w.s.p + dt * haste(w) / d.fills)
	if w.has("ch"):
		w.ch.press = w.s.p
		w.ch.press_t = Run.time
	var p: float = w.s.p
	var half := lerpf(d.half, d.wide, p)
	w.rows = _line(w, half).map(func(e): return [e, lerpf(d.dmg[0], d.dmg[1], p)])
	if p > .5 and not w.has("echo"): Controls.rumble(.25 * p, .5 * (p - .5), .05)
	if p < 1: return
	# it bursts in your hands: nobody is hurt, and you go without it for a while
	w.s.bad = true
	_let_go(w)
	if w.has("ch"):
		w.ch.press = 0.0
		for o in w.ch.ws: if o.ended < 0:
			o.s.bad = true
			_let_go(o)
	if w.slot >= 0 and not w.has("echo"): Run.cds[w.slot] = d.fails
	Run.shake = maxf(Run.shake, .2)
	Controls.rumble(.6, .9, .25)
	Sound.play("hit_steam", w.o, 6, .6)


# ---------- light

static func _light(w: Dictionary, d: Dictionary, dt: float) -> void:
	for e in _line(w, d.half):
		w.rows.append([e, d.dmg[0]])
		var m := mark(e)
		m.lit = m.get("lit", 0.0) + dt * haste(w) / d.fills
		m.lit_t = Run.time
		if m.lit >= 1: _pop(w, e, {})
	_pops(w)


static func _pops(w: Dictionary) -> void:
	for q in w.s.pops: if not q.done and w.t >= q.t:
		q.done = true
		if _here(q.e): _pop(w, q.e, q.chain)
	w.s.pops = w.s.pops.filter(func(q): return not q.done)
	w.s.jumps = w.s.jumps.filter(func(j): return w.t - j.t < .6)


## One of them bursts. `chain`: how many others' bursts each has taken in this one.
static func _pop(w: Dictionary, e: Enemy, chain: Dictionary) -> void:
	var d := K("light")
	var m := mark(e)
	m.lit = 0.0
	m.burst = Run.time
	m.burst_at = e.position
	Sound.play("hit_light", e.position, 2, 1.1)
	for o in Run.enemies_near(e.x, e.y, d.round):
		if is_same(o, e) or not _here(o) or chain.get(o, 0) >= d.most: continue
		chain[o] = chain.get(o, 0) + 1
		w.s.jumps.append({"a": e.position, "b": o, "t": w.t, "seed": randi() % 1000})
		var k := mark(o)
		if Run.time - float(k.get("burst", -9.0)) >= d.rest:
			k.lit = minf(1, k.get("lit", 0.0) + d.gives)
			k.lit_t = Run.time
			if k.lit >= 1: w.s.pops.append({"e": o, "t": w.t + d.chain, "chain": chain, "done": false})
		_hit(w, o, d.dmg[2], {"no_proc": true})
	_hit(w, e, d.dmg[1], {"no_proc": false})


# ---------- darkness

static func _dark(w: Dictionary, d: Dictionary, dt: float) -> void:
	var s: Dictionary = w.s
	var P := Run.P
	var rel: Vector2 = w.aim - P.position
	if s.e == null: s.e = w.o + w.way * 20
	var was: Vector2 = s.e
	var some: bool = not s.held.is_empty()
	# while it holds somebody only your aim moves them, not your steps
	var to: Vector2 = w.aim
	var still: bool = s.rel != null and rel.distance_to(s.rel) < .5
	if some and s.rel != null and not w.has("at"): to = s.want + (rel - s.rel)
	s.rel = rel
	var v: Vector2 = to - w.o
	if some and still and v.length() > w.full + 24: for e in s.held.keys(): _free(w, e)      # (you have walked too far from them)
	to = w.o + v.normalized() * clampf(v.length(), d.least, w.full)
	s.want = to
	s.e = was.move_toward(to, (d.drags if some else d.goes) * haste(w) * dt)
	v = s.e - w.o
	w.a = v.angle()
	w.way = Vector2.from_angle(w.a)
	w.free = Lances._free(w.o, w.way, w.full, w.storey)
	w.end = minf(v.length(), w.free)
	if w.free < v.length(): s.e = w.o + w.way * w.free
	w.R = maxf(w.end, w.full if M("Prism") else 0.0)
	var by: Vector2 = s.e - was
	for e in _line(w, d.half, w.end + 14):
		if e.tier == "boss": w.rows.append([e, d.boss])
		elif not s.held.has(e) and Run.time >= float(mark(e).get("freed", -9.0)):
			s.held[e] = {"t": w.t, "k": clampf((e.position - w.o).dot(w.way) / maxf(20, w.end), .15, 1)}
			Novas.cut(e)
	for e in s.held.keys():
		if not _here(e) or w.t - s.held[e].t > d.holds or e.position.distance_to(w.o) > w.full + 40:
			_free(w, e)
			continue
		w.rows.append([e, d.dmg[0]])
		e.clutched = maxf(e.clutched, Run.time + .1)      # (it can't walk, but what it throws it throws)
		Channels._slow(e, "hands", 0.0)
		var go: Vector2 = (by * s.held[e].k / maxf(dt, .001)).limit_length(520)
		e.kx = go.x
		e.ky = go.y
		if go.length() > Crash.SLOW: Crash.fling(e, Crash.FAIR, w)
		if go.length() > 20: s.tracks.append({"p": e.position, "a": go.angle(), "t": w.t, "e": e})
	while s.tracks.size() > 160: s.tracks.pop_front()


static func _free(w: Dictionary, e) -> void:
	if is_instance_valid(e): w.s.left.append({"e": e, "t": w.t, "was": w.s.held[e].t})
	w.s.held.erase(e)
	if not is_instance_valid(e): return
	mark(e).freed = Run.time + K("dark").rest
	e.kx = 0.0
	e.ky = 0.0


# ---------- letting go

static func _let_go(w: Dictionary) -> void:
	if w.ended >= 0: return
	var d := K(w.el)
	w.ended = w.t
	w.gone = d.after
	HeldRunes.let_go(w, "beam")
	if w.has("last") and w.t - w.last[1] < .35 and is_instance_valid(w.last[0]) and Run.P.hp > 0 and Run.P.stun <= 0 and Run.P.frozen <= 0: Spells.step_by(w.mods, w.last[0])
	match w.el:
		"fire": w.gone = d.fuse / haste(w) + 1.9
		"earth": _knees(w, d)
		"steel":
			w.s.back = w.s.n if w.s.nailed >= 0 else w.o + w.way * minf(w.end, w.t * d.goes * haste(w))
			w.gone = 2.0
		"frost": _rise(w, d)
		"steam": if w.s.bad: w.gone = 1.1
		"light": w.gone = 2.0
		"dark":
			for e in w.s.held.keys(): _free(w, e)
			w.gone = 1.0


static func _after(w: Dictionary, dt: float) -> void:
	var d := K(w.el)
	match w.el:
		"fire": _blasts(w, d)
		"water":
			w.rows = []
			if w.t - w.ended < d.falls:      # (what was in the air still falls)
				_pool(w, d)
				w.tick -= dt
				if w.tick <= 0:
					w.tick += BeamData.EACH
					_strike(w)
			elif not w.s.pools.is_empty() and w.s.pools[-1].off < 0: w.s.pools[-1].off = w.t
		"steel": _returns(w, d, dt)
		"frost": if w.s.wall != null: _wall(w, d, dt)
		"light":
			_pops(w)
			if w.s.pops.is_empty() and w.s.jumps.is_empty() and w.t - w.ended > d.after: w.gone = 0.0


## What it has left on each of them goes little by little.
static func _marks(dt: float) -> void:
	for e in on.keys():
		if not is_instance_valid(e) or e.hp <= 0 or e.yielded != "":
			on.erase(e)
			continue
		var m: Dictionary = on[e]
		if m.get("pollen", 0.0) > 0 and Run.time - m.pollen_t > .1: m.pollen = maxf(0, m.pollen - dt * K("plant").blooms / K("plant").fades)
		if m.get("lit", 0.0) > 0 and Run.time - m.lit_t > K("light").keeps: m.lit = maxf(0, m.lit - dt / (K("light").fades - K("light").keeps))
		if m.get("load", 0.0) > 0:
			if Run.time - m.load_t > .1: m.load = maxf(0, m.load - dt * K("earth").most)
			Channels._slow(e, "stones", lerpf(1, K("earth").boss if e.tier == "boss" else K("earth").slow, m.load / K("earth").most))
		if m.has("dmg0"):
			if Run.time - m.wear_t > K("sand").lasts:
				e.dmg = m.dmg0
				m.erase("dmg0")
				m.wear = 0.0
			else: _blunt(e, m)

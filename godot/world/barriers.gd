class_name Barriers
## Your barriers (v0.214, docs/barreras.md; numbers in BarrierData, drawn by BarrierFX): a wall all round you that stays where you raised it, stands three blows and bursts when it opens.
## Run.BARRIERS holds them: {el, c (its middle), R, t, life, n (blows stopped), blows: [{a (from where), e (since), by, near, flies, p}], due (when it opens by itself, or -1),
## open (when it did, or -1), a (where you aimed then), s (what each has of its own), base, k, mods, tier, slot, storey, seed}.
## It is not your shield: what it stops is no block, and teaches nothing.

static var _was := [false, false, false, false]
static var _eaten := [false, false, false, false]
static var _last := -99.0      # (Last wall: when it last rose by itself)


static func K(el: String) -> Dictionary: return BarrierData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("barrier", n)
static func rune(w: Dictionary, id: String) -> bool: return w.mods.get("runes", []).has(id)
static func haste(w: Dictionary) -> float: return clampf(1 + w.mods.get("speed", 0.0), .3, 3.0)
static func _here(e) -> bool: return is_instance_valid(e) and e is Enemy and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func _held(e: Enemy) -> bool: return e.has_meta("borne") or e.has_meta("aloft") or e.has_meta("hooked") or e.has_meta("whirl") or e.sunk
static func _live(w: Dictionary) -> bool: return Run.BARRIERS.any(func(o): return is_same(o, w))
static func shut(w: Dictionary) -> bool: return w.open < 0
static func most() -> int: return BarrierData.BLOWS + (1 if M("Fourth blow") else 0)
## Since it opened, at its own pace.
static func since(w: Dictionary) -> float: return (w.t - w.open) * haste(w) if w.open >= 0 else -1.0
## How big it is just now, as it rises.
static func size(w: Dictionary) -> float: return w.R * (1 - pow(1 - clampf(w.t * haste(w) / BarrierData.RISES, 0, 1), 3))
static func reach(w: Dictionary) -> float:
	return K(w.el).get("reach", BarrierData.REACH) * (1 + w.mods.get("area", 0.0)) * (1 + BarrierData.WIDE if M("Wide burst") else 1.0) * (RuneData.TONGUES if rune(w, "seeking") else 1.0)


static func wipe() -> void:
	_was = [false, false, false, false]
	_eaten = [false, false, false, false]
	if Run != null and is_instance_valid(Run.P) and Run.P.ride.has("bar"): Run.P.ride = {}


# ---------- raising it

static func cast(el: String, base: float, mods: Dictionary, to: Vector2) -> void:
	for w in Run.BARRIERS: if shut(w): open(w)      # (one at a time)
	var P := Run.P
	var c: Vector2 = Spells.far_point(to, mods) if mods.get("runes", []).has("distance") else P.position
	if mods.get("runes", []).has("gemini"):
		raise(el, c, base * RuneData.TWIN_K, mods)
		var way := (to - P.position).normalized() if to.distance_to(P.position) > 4 else Vector2.RIGHT
		raise(el, c + way * BarrierData.R * 2.15, base * RuneData.TWIN_K, mods, {"twin": true})
	else: raise(el, c, base, mods)


static func raise(el: String, c: Vector2, base: float, mods: Dictionary, more := {}) -> Dictionary:
	var w := {"el": el, "c": c, "R": BarrierData.R, "t": 0.0, "life": BarrierData.LASTS + (BarrierData.LONGER if M("Lasting walls") else 0.0), "n": 1 if M("Primed") else 0, "blows": [], "due": -1.0, "open": -1.0, "a": 0.0,
		"s": {}, "base": base, "mods": mods, "tier": int(mods.get("tier", 0)), "slot": int(mods.get("slot", -1)), "storey": Storeys.yours_now() if Storeys.on() else -1, "seed": randi() % 1000, "ticks": {}, "mine": {}, "at": Run.time,
		"bosses": Run.E.filter(func(e): return e.tier == "boss" and e.position.distance_to(c) < BarrierData.R + e.r)}
	w.merge(more, true)
	for i in w.n: w.blows.append({"a": -2.2 + i * 2.1, "e": 0.0, "by": null, "near": true, "flies": false, "p": Vector2.ZERO, "free": true})
	Run.BARRIERS.append(w)
	Sound.play("hit_" + el, c, -8, .8)
	return w


## (Combat) Below a third of your life it rises by itself.
static func _by_itself() -> void:
	var P := Run.P
	if not M("Last wall") or P.hp <= 0 or P.hp > P.max * BarrierData.LAST_AT or Run.fight <= 0 or Run.time - _last < BarrierData.LAST_EVERY or Run.BARRIERS.any(shut): return
	for i in 4:
		var q: Dictionary = Save.d.slots[i]
		if q.form != "barrier" or q.el == null or not Rules.unlocked(q.el) or not Rules.unlocked("barrier"): continue
		_last = Run.time
		var mods := Spells._mods_of_slot(i, q.el, "barrier")
		mods.slot = i
		raise(q.el, P.position, float(MagicData.FORM_BASE.barrier.dmg), mods)
		return


# ---------- what it stops

static func inside(w: Dictionary, p: Vector2) -> bool: return p.distance_to(w.c) < w.R and (w.storey < 0 or not Storeys.on() or w.storey == Storeys.yours_now())
## Is it round you and standing? (earth goes on covering you as it walks)
static func covers(w: Dictionary) -> bool:
	if w.el == "earth" and riding(w): return true
	return shut(w) and w.t * haste(w) > .12 and inside(w, Run.P.position)
static func round_you() -> Dictionary:
	for w in Run.BARRIERS: if covers(w): return w
	return {}


static func _owner(from: Dictionary):
	var by = from.get("by", from.get("owner"))
	return by if is_instance_valid(by) and by is Enemy else null
static func _is_blow(from: Dictionary) -> bool: return _owner(from) != null or from.get("who", "") != "" or from.get("hazard", false) or from.has("kind")


## (Combat.hit_player) Does one of them stop this?
static func stops(dmg: float, form, from: Dictionary) -> bool:
	if not _is_blow(from): return false
	var by = _owner(from)
	var P := Run.P
	for w in Run.BARRIERS:
		if covers(w):
			# (wind has no wall: a blade in there is a blade)
			if w.el == "wind" and by != null and by.position.distance_to(w.c) < w.R + by.r and (form == null or form in ["strike", "stab"]): return false
			blow(w, dmg, by, from)
			return true
		# (or it is in between)
		if not shut(w) or w.el == "dark" or not from.has("x") or from.get("kind", "") == "ring" or from.get("hazard", false): continue
		var o: Vector2 = by.position if by != null else Vector2(from.x, from.y)
		if o.distance_to(w.c) > w.R and Geometry2D.segment_intersects_circle(o, P.position, w.c, w.R) >= 0:
			blow(w, dmg, by, from)
			return true
	return false


static func blow(w: Dictionary, dmg: float, by, from: Dictionary) -> void:
	var at := Vector2(from.get("x", w.c.x), from.get("y", w.c.y))
	var o: Vector2 = by.position if by != null else at
	if from.has("vx") and by == null: o = at - Vector2(from.vx, from.vy)
	var a: float = (o - w.c).angle() if o.distance_to(w.c) > 2 else Run.rand() * TAU
	if not shut(w): return
	for b in w.blows: if by != null and is_same(b.by, by) and w.t - b.e < BarrierData.SAME and not b.get("free", false): return
	var near: bool = by != null and by.position.distance_to(w.c) < w.R + by.r + 62
	var b := {"a": a, "e": w.t, "by": by, "near": near, "flies": by != null and Spire.flyer(by), "p": w.c + Vector2.from_angle(a) * w.R, "dmg": dmg}
	w.blows.append(b)
	w.n = mini(w.n + 1, most())
	w.R = BarrierData.R
	Sound.play("hit_" + w.el, b.p, -3, 1.0 + .08 * w.n)
	Run.shake = maxf(Run.shake, .08)
	if M("Ready again") and w.slot >= 0: Run.cds[w.slot] = maxf(0, Run.cds[w.slot] - BarrierData.SOONER)
	var great: bool = by != null and by.tier == "boss" and dmg >= by.dmg * BarrierData.GREAT
	_answers(w, b, dmg)
	if w.el == "earth": return
	if great:
		w.n = most()
		open(w)
	elif w.n >= most() and w.due < 0: w.due = w.t + BarrierData.DUE


## (Spells.update_spells) One of their bolts: true if it goes no further this frame.
static func meets(p: Dictionary, dt: float) -> bool:
	if p.has("dud"):      # (turned aside, or fallen: it is nothing any more)
		p.r = maxf(1, p.r - 5 * dt)
		if p.dud == "falls":
			p.vx *= exp(-5 * dt)
			p.vy *= exp(-5 * dt)
		return true
	if p.hit.has(Run.P): return false
	var q := Vector2(p.x, p.y)
	var v := Vector2(p.vx, p.vy)
	for w in Run.BARRIERS:
		if not shut(w) or w.t * haste(w) < .12 or (w.storey >= 0 and int(p.get("storey", w.storey)) != w.storey): continue
		if w.el == "dark":
			if inside(w, Run.P.position) and Hits.you_touch(p.x, p.y, p.r, true):
				blow(w, p.dmg, _owner(p), p)
				p.hit.append(Run.P)
			continue
		var far := q.distance_to(w.c)
		if far > size(w) + p.r or v.dot(w.c - q) <= 0 or far < w.R - 34: continue
		blow(w, p.dmg, _owner(p), p)
		p.hit.append(Run.P)
		match w.el:
			"steel", "steam":
				var n: Vector2 = w.c.direction_to(q)
				v = v.bounce(n).rotated(Run.rand() * .7 - .35) * .7
				p.merge({"vx": v.x, "vy": v.y, "dud": "bounces", "life": .4, "pierce": 0}, true)
			"wind": p.merge({"dud": "falls", "life": .7}, true)
			_: p.life = 0.0
		return true
	return false


## (Spells.update_spells) One of their waves.
static func wave(w0: Dictionary) -> bool:
	for w in Run.BARRIERS:
		if not shut(w) or w.el == "dark" or Vector2(w0.x, w0.y).distance_to(w.c) > w.R + 10: continue
		blow(w, w0.dmg, _owner(w0), w0)
		w0.hit.append(Run.P)
		w0.dist = w0.max
		return true
	return false


# ---------- while it is shut

static func _k(w: Dictionary) -> float: return BarrierData.THORN if M("Thorned walls") and shut(w) else 1.0


static func _hit(w: Dictionary, e: Enemy, share: float, opts := {}) -> void:
	if not is_instance_valid(e) or e.hp <= 0: return
	var o := {"form": "barrier"}
	if w.el == "plant": o.no_status = true      # (its own would root them)
	o.merge(opts, true)
	var had := Run.fx_ctx
	Run.fx_ctx = {"tier": w.tier, "el": w.el} if w.tier > 0 else {}
	Combat.hit_enemy(e, w.base * BarrierData.HIT * share * _k(w) * (1 + BarrierData.PENT if M("Pent-up") and not shut(w) else 1.0) / (1.3 if w.el == "earth" else 1.0), w.el, w.mods, o)
	Run.fx_ctx = had


## What it does to whoever has just struck it.
static func _answers(w: Dictionary, b: Dictionary, dmg: float) -> void:
	var d := K(w.el)
	var e = b.by
	match w.el:
		"fire": if e != null and b.near: _burn(w, e)
		"steel":
			if e != null and b.near:
				for o in Run.E: if _here(o) and (o == e or o.position.distance_to(e.position) < o.r + e.r + d.beside): Combat.stun_e(o, d.stun * _k(w))
		"frost": _block_back(w, b)
		"sand": _tower(w, b)
		"steam":
			if e != null and b.near:
				var v: Vector2 = w.c.direction_to(e.position) * d.back
				Combat.shove(e, v.x, v.y)
		"light":
			var near := _nearest(w.c, 9 * BarrierData.SQ, d.rays)
			b.to = near
			for o in near: _share(w, o, dmg * d.shares / maxi(1, near.size()))
		"dark": if e != null: Umbra.darken(e, w.base * BarrierData.HIT, w.mods)


## Light: part of what you would have taken, as it is.
static func _share(w: Dictionary, e: Enemy, dmg: float) -> void: _hit(w, e, dmg / maxf(.01, w.base * BarrierData.HIT), {"no_proc": true, "no_status": true, "again": true})


static func _nearest(p: Vector2, far: float, n: int, skip := []) -> Array:
	var l := Run.enemies_near(p.x, p.y, far).filter(func(e): return _here(e) and not skip.has(e))
	l.sort_custom(func(a, b): return a.position.distance_squared_to(p) < b.position.distance_squared_to(p))
	return l.slice(0, n)


static func _burn(w: Dictionary, e: Enemy) -> void:
	if w.t - w.ticks.get(e, -9.0) < K("fire").every: return
	w.ticks[e] = w.t
	_hit(w, e, K("fire").shut, {"no_proc": true})


static func _shut(w: Dictionary, dt: float) -> void:
	var d := K(w.el)
	var P := Run.P
	if w.t * haste(w) < BarrierData.RISES * .6: return
	var close: float = d.get("near", BarrierData.TOUCH)
	match w.el:
		"fire": for e in Run.E: if _here(e) and e.position.distance_to(w.c) < w.R + e.r + close: _burn(w, e)
		"water", "lightning":
			w.s.on = Run.E.filter(func(e): return _here(e) and e.position.distance_to(w.c) < w.R + e.r + close)
			if w.el == "water": for e in w.s.on: e.cd += dt * .5      # (its arm asleep)
			w.s.tick = w.s.get("tick", 0.0) - dt
			if w.s.tick <= 0:
				w.s.tick = d.every
				for e in w.s.on: _hit(w, e, d.shut * d.every, {"no_proc": true, "again": w.s.has("first")})
				if not w.s.on.is_empty(): w.s.first = true
		"wind":
			for e in Run.E:
				if not _here(e) or e.position.distance_to(w.c) > w.R: continue
				Channels._slow(e, "vacuum", d.slow if e.tier != "boss" else lerpf(1, d.slow, .5), .15)
				var a: Dictionary = e.def.attacks[e.atk_idx % e.def.attacks.size()] if not e.def.attacks.is_empty() else {}
				if not a.get("form", "") in ["strike", "stab"]: e.cd = maxf(e.cd, .15)
		"plant":
			if inside(w, P.position): P.hp = minf(P.max, P.hp + P.max * d.heal * _k(w) * dt) if P.hp > 0 else 0.0
			for m in Mates.list: if m.kind == "person" and m.standing() and m.position.distance_to(w.c) < w.R: m.hp = minf(m.max, m.hp + m.max * d.heal * dt)
		"frost": _blocks(w, dt)
	if M("Haven") and inside(w, P.position): P.mana = minf(P.max_mana, P.mana + P.mana_back() * dt)


## (GameWorld, after the creatures have moved) Nobody gets in.
static func walls() -> void:
	for w in Run.BARRIERS:
		if w.el == "plant" and not shut(w):
			if since(w) < K("plant").opens + K("plant").sweep + K("plant").stands: _out(w, K("plant").trunk)
		elif shut(w) and w.el != "wind": _out(w, size(w))
		elif w.el == "earth" and since(w) < K("earth").opens: _out(w, w.R)


static func _out(w: Dictionary, R: float) -> void:
	for e in Run.E:
		if not _here(e) or _held(e) or w.bosses.has(e) or (w.storey >= 0 and e.storey != w.storey): continue
		var v: Vector2 = e.position - w.c
		var least: float = R + e.r
		if v.length() >= least: continue
		var u := v.normalized() if v.length() > 1 else Vector2.from_angle(Run.rand() * TAU)
		var to: Vector2 = w.c + u * least
		# (with a wall behind, round it)
		if Run.zone.bad_step(to, e.r, e.storey, true):
			for da: float in [.4, -.4, .8, -.8, 1.3, -1.3, 2.0, -2.0]:
				if not Run.zone.bad_step(w.c + u.rotated(da) * least, e.r, e.storey, true):
					to = w.c + u.rotated(da) * least
					break
		if Run.zone.bad_step(to, e.r, e.storey, true): continue
		e.position = e.position.move_toward(to, 14)
		if (Vector2(e.kx, e.ky)).dot(u) < 0:
			e.kx = 0
			e.ky = 0


# ---------- opening it

## (GameWorld) The key that raised it, pressed again.
static func button(i: int, down: bool) -> bool:
	var pressed: bool = down and not _was[i]
	_was[i] = down
	if not down: _eaten[i] = false
	if _eaten[i]: return true
	var out := Run.BARRIERS.filter(func(w): return w.slot == i and shut(w))
	if out.is_empty(): return false
	if pressed and out.any(func(w): return w.t > BarrierData.LEAST):
		for w in out: open(w)
		_eaten[i] = true
	return down


static func open(w: Dictionary) -> void:
	if not shut(w): return
	w.open = w.t
	w.due = -1.0
	var P := Run.P
	var aim: Vector2 = Waves.aim if Waves.aim != Vector2.ZERO else P.aim
	w.a = (aim - w.c).angle() if aim.distance_to(w.c) > 6 else (aim - P.position).angle()
	w.in = inside(w, P.position)
	Sight.noise(w.c, w.el)
	Run.shake = maxf(Run.shake, .15)
	if rune(w, "trail"):
		Spells.trail(w.el, w.mods, w.c.x, w.c.y)
		for b in w.blows.filter(func(b): return not b.get("free", false)).slice(0, 2): Spells.trail(w.el, w.mods, b.p.x, b.p.y)
	if rune(w, "step") and not w.in and not w.has("twin") and not w.has("echo"): Spells.step_to(w.mods, w.c)
	if rune(w, "resonance") and not w.has("echo"):
		var el: String = w.el
		Run.after(RuneData.ECHO_T, func(): raise(el, w.c, w.base * RuneData.ECHO_K, w.mods, {"echo": true, "life": 2.0, "slot": -1}))
	var d := K(w.el)
	match w.el:
		"fire": w.s.merge({"had": {}, "r": w.R, "path": []}, true)
		"water": w.s.merge({"in": _within(w), "blown": false}, true)
		"earth":
			w.s.merge({"from": w.c, "went": 0.0, "had": {}, "end": -1.0, "feet": 0.0}, true)
			if w.in and Run.P.ride.is_empty() and not Tide.aboard() and not Grip.busy():
				P.ride = {"bar": w}
				w.s.ride = true
		"wind": w.s.merge({"in": _within(w).filter(func(e): return e.tier != "boss"), "all": _within(w), "done": false}, true)
		"lightning": w.s.merge({"bolts": 0, "had": [], "to": []}, true)
		"steel": w.s.tolls = 0
		"plant": w.s.merge({"had": {}, "slaps": [], "next": 0.0}, true)
		"frost": _launch(w)
		"sand": w.s.merge({"down": false, "fell": false}, true)
		"steam": w.s.merge({"p": w.c, "from": w.c, "on": null, "to": w.c, "u": 1.0, "left": d.times + d.each * w.n, "all": d.times + d.each * w.n, "had": {}, "way": Vector2.from_angle(w.a), "trail": [], "flat": -1.0}, true)
		"light": w.s.to = []
		"dark":
			w.s.to = _nearest(w.c, reach(w), d.most).map(func(e): return {"e": e, "p": e.position, "n": 0})
	# (somebody in trouble feels it too)
	for e in Run.E:
		if e.hp > 0 and e.trouble != "" and e.position.distance_to(w.c) < reach(w) + e.r: _hit(w, e, d.dmg)
	if M("Aftershock"): Run.after(.5 + d.opens / haste(w), func(): _shock(w))


static func _within(w: Dictionary) -> Array: return Run.enemies_near(w.c.x, w.c.y, reach(w)).filter(func(e): return _here(e))
static func _worth(w: Dictionary) -> float: return K(w.el).dmg + K(w.el).get("blow", 0.0) * w.n


static func _shock(w: Dictionary) -> void:
	Run.ring(w.c.x, w.c.y, BarrierData.REACH, Spells.C(w.el), .4)
	for e in Run.enemies_near(w.c.x, w.c.y, BarrierData.REACH): if _here(e): _hit(w, e, _worth(w) * BarrierData.AFTER, {"again": true, "no_proc": true})


static func update(dt: float) -> void:
	_by_itself()
	for q in Save.d.slots: if q.get("form") == "barrier" and q.get("el"): BarrierFX.ready(q.el)
	if Run.BARRIERS.is_empty(): return
	for w in Run.BARRIERS:
		w.t += dt
		if shut(w):
			_shut(w, dt)
			if w.due >= 0 and w.t >= w.due or w.t >= w.life: open(w)
			continue
		var x := since(w)
		match w.el:
			"fire": _fire(w, x, dt)
			"water": _water(w, x, dt)
			"earth": _earth(w, x, dt)
			"wind": _wind(w, x, dt)
			"lightning": _lightning(w, x)
			"steel": _steel(w, x)
			"plant": _plant(w, x, dt)
			"frost": _blocks(w, dt)
			"sand": _sand(w, x)
			"steam": _steam(w, x, dt)
			"light": _light(w, x)
			"dark": _dark(w, x)
	Run.BARRIERS = Run.BARRIERS.filter(func(w): return shut(w) or (w.t - w.open) * (1.0 if w.s.has("stays") else haste(w)) < K(w.el).end + w.s.get("longer", 0.0))


# ---- fire: once round you, and whoever it goes past takes it, however far out they are

static func bird(w: Dictionary, x: float) -> Array:      # (which way it is, and how far out if nobody calls it)
	var u := clampf((x - K("fire").opens) / K("fire").lap, 0, 1)
	return [w.a - .9 - K("fire").turn * u, lerpf(BarrierData.SQ, reach(w) - 26, pow(u, .85)), u]


static func _fire(w: Dictionary, x: float, dt: float) -> void:
	var d := K("fire")
	if x < d.opens: return
	var q := bird(w, x)
	var was := bird(w, maxf(d.opens, x - dt * haste(w)))
	var want: float = q[1]
	# (it leans toward whoever comes next)
	var near := 1.1
	for e in _within(w):
		if w.s.had.has(e): continue
		var ahead := fposmod(q[0] - (e.position - w.c).angle(), TAU)
		if ahead < near:
			near = ahead
			want = clampf(e.position.distance_to(w.c), 40, reach(w))
	w.s.r = lerpf(w.s.r, want, 1 - exp(-9 * dt * haste(w)))
	w.s.p = w.c + Vector2.from_angle(q[0]) * w.s.r
	if x < d.opens + d.lap:
		w.s.path.append([w.s.p, w.t])
		if w.s.path.size() > 260: w.s.path.pop_front()
		for e in _within(w):
			if w.s.had.has(e): continue
			var by := fposmod(was[0] - (e.position - w.c).angle(), TAU)
			if by <= was[0] - q[0] + .02:
				w.s.had[e] = w.t
				_hit(w, e, _worth(w))


# ---- water: in, and out

static func _draw_in(e: Enemy, to: Vector2, left: float, k := 1.0) -> void:
	if e.tier == "boss": return
	var v := ((to - e.position) / maxf(left, .05)).limit_length(900) * (k if e.tier == "normal" else k * .6)
	e.kx = v.x
	e.ky = v.y


static func _water(w: Dictionary, x: float, dt: float) -> void:
	var d := K("water")
	if not w.s.has("drew"):
		w.s.drew = true
		for e in w.s.in:
			_hit(w, e, d.pull)
			if _here(e): Novas.cut(e)
	if x < d.opens:
		for e in w.s.in:
			if _here(e) and not _held(e):
				var u: Vector2 = w.c.direction_to(e.position).rotated(-.5 * dt * 6)
				_draw_in(e, w.c + u * (w.R * .55 + e.r), (d.opens - x) / haste(w))
	elif not w.s.blown:
		w.s.blown = true
		Run.shake = maxf(Run.shake, .25)
		for e in _within(w):
			_hit(w, e, _worth(w), {"again": true})
			if not _here(e): continue
			var v: Vector2 = w.c.direction_to(e.position) * d.throws
			e.kx = 0
			e.ky = 0
			Combat.shove(e, v.x, v.y)
			Crash.fling(e, Crash.FAIR, w)


# ---- earth: off it goes, with you on its back

static func riding(w := {}) -> bool: return Run.P != null and Run.P.ride.has("bar") and (w.is_empty() or is_same(Run.P.ride.bar, w))
## (GameWorld) You can't cast: shut in with the tortoise, or up on it.
static func ties() -> bool:
	if Run.BARRIERS.is_empty(): return false
	return riding() or Run.BARRIERS.any(func(w): return w.el == "earth" and shut(w) and inside(w, Run.P.position) and w.t > .1)


## (Player.step) It takes you along; a dash gets you off.
static func carry(P: Player, dash: bool) -> Vector2:
	var w: Dictionary = P.ride.bar
	if dash or not _live(w) or w.s.end >= 0:
		P.ride = {}
		w.s.ride = false
		return Vector2.ZERO
	return ((w.c - P.position) * 60).limit_length(700)


static func _earth(w: Dictionary, x: float, dt: float) -> void:
	var d := K("earth")
	if w.s.end < 0: w.s.longer = 99.0      # (it lasts as long as it walks)
	if x < d.opens or w.s.end >= 0: return
	var u := clampf((x - d.opens) / d.walk, 0, 1)
	if rune(w, "seeking"):
		var l := _nearest(w.c, 6 * BarrierData.SQ, 1, w.s.had.keys())
		if not l.is_empty(): w.a += clampf(wrapf((l[0].position - w.c).angle() - w.a, -PI, PI), -2.6 * dt, 2.6 * dt)
	var far: float = d.far * (1 + w.mods.get("range", 0.0))
	var went: float = far * (u - .06 * sin(u * TAU) / TAU)
	var way := Vector2.from_angle(w.a)
	var step: float = went - w.s.went
	var to: Vector2 = w.c + way * step
	w.s.went = went
	# (it is big: what counts is that its middle and both its shoulders can go on)
	var stop := [0.0, -44.0, 44.0].any(func(o): return Run.zone.blocks_magic(to + way * (34.0 if o == 0 else 10.0) + way.orthogonal() * o, 10, w.storey)) or Run.zone.bad_step(to, 14, maxi(0, w.storey), true) or Heights.step(Run.zone, w.c, to + way * 20) != 0
	if stop: w.s.bumped = true
	else: w.c = to
	for e in Run.E:
		if not _here(e) or w.s.had.has(e): continue
		var v: Vector2 = (e.position - w.c).rotated(-w.a)
		if absf(v.y) > d.half + e.r * .7 or v.x < -d.half - e.r or v.x > d.half + 34 + e.r: continue
		w.s.had[e] = w.t
		_hit(w, e, _worth(w))
		if not _here(e): continue
		var s := 1.0 if v.y >= 0 else -1.0
		var push = (way.orthogonal() * s + way * .35) * d.aside
		Combat.shove(e, push.x, push.y)
	if stop or u >= 1:
		w.s.end = w.t
		w.s.longer = x      # (from here on, its stones)
		Run.shake = maxf(Run.shake, .2)
		Sound.play("hit_earth", w.c, 0, .7)
		if riding(w): carry(Run.P, true)


# ---- wind: the air comes back

static func _wind(w: Dictionary, x: float, dt: float) -> void:
	var d := K("wind")
	if x < d.opens:
		for i in w.s.in.size():
			var e = w.s.in[i]
			if _here(e) and not _held(e):
				if x < .08: Novas.cut(e)
				_draw_in(e, w.c + Vector2.from_angle(i * 2.4) * (e.r * .6 + 6), (d.opens - x) / haste(w))
	elif not w.s.done:
		w.s.done = true
		var there: Array = w.s.in.filter(func(e): return _here(e) and e.position.distance_to(w.c) < 80 + e.r)
		for e in w.s.all: if _here(e): _hit(w, e, _worth(w))
		for e in there:
			if not _here(e): continue
			if there.size() > 1: Crash.blow(e, Crash.HARD)
			e.kx = 0
			e.ky = 0
			var v: Vector2 = w.c.direction_to(e.position) * 200
			Combat.shove(e, v.x, v.y)
		Run.shake = maxf(Run.shake, .25)


# ---- lightning

static func _lightning(w: Dictionary, x: float) -> void:
	var d := K("lightning")
	if x < d.opens: return
	if not w.s.has("burst"):
		w.s.burst = w.t
		w.s.all = _within(w)
		w.s.at = w.s.all.map(func(e): return [e, e.position])
		for e in w.s.all: _hit(w, e, d.dmg)
		Run.shake = maxf(Run.shake, .25)
	while w.s.bolts < w.n and x >= d.opens + d.bolts[w.s.bolts]:
		w.s.bolts += 1
		var l := _nearest(w.c, reach(w), 1, w.s.had)
		if l.is_empty():
			w.s.had.clear()      # (all have had theirs: round again)
			l = _nearest(w.c, reach(w), 1)
		if l.is_empty(): continue
		w.s.had.append(l[0])
		w.s.to.append([l[0], l[0].position, w.t])
		Sound.play("hit_lightning", l[0].position)
		_hit(w, l[0], d.bolt)


# ---- steel

static func _steel(w: Dictionary, x: float) -> void:
	var d := K("steel")
	if w.s.tolls == 0 and x >= d.opens:
		w.s.tolls = 1
		Sound.play("hit_steel", w.c, 3, .5)
		Run.shake = maxf(Run.shake, .3)
		for e in _within(w):
			_hit(w, e, _worth(w))
			if _here(e): Combat.stun_e(e, d.daze)
	elif w.s.tolls == 1 and x >= d.opens + d.again:
		w.s.tolls = 2
		Sound.play("hit_steel", w.c, 0, .55)


# ---- plant: four branches

static func arm(w: Dictionary, k: int, x: float) -> float:
	var d := K("plant")
	return .5 + k * TAU / 4 + w.a - .38 * smoothstep(0, 1, clampf(x / d.opens, 0, 1)) + 1.95 * smoothstep(0, 1, clampf((x - d.opens) / d.sweep, 0, 1))


static func _plant(w: Dictionary, x: float, dt: float) -> void:
	var d := K("plant")
	w.s.stays = true
	if haste(w) > 1: w.s.longer = 0.0
	if x < d.opens: return
	if x < d.opens + d.sweep:
		for e in _within(w):
			if w.s.had.has(e): continue
			var a: float = (e.position - w.c).angle()
			for k in 4:
				if absf(wrapf(arm(w, k, x) - a, -PI, PI)) < .2:
					w.s.had[e] = w.t
					_hit(w, e, _worth(w))
					if _here(e):
						var v = Vector2.from_angle(a + .45) * d.knock
						Combat.shove(e, v.x, v.y)
					break
		return
	var stood: float = w.t - w.open - (d.opens + d.sweep) / haste(w)
	if not w.s.has("swept"):
		w.s.swept = true
		for e in _within(w): if not w.s.had.has(e): _hit(w, e, _worth(w))
	if stood > d.stands: return
	w.s.slaps = w.s.slaps.filter(func(q): return w.t - q.t < 1.0)
	for e in Run.E:
		if not _here(e) or e.position.distance_to(w.c) > d.slaps + e.r or w.t - w.ticks.get(e, -9.0) < 1: continue
		# (the nearest branch that isn't busy)
		var best := -1
		var near := 9.0
		for k in 4:
			if w.s.slaps.any(func(q): return q.k == k): continue
			var off := absf(wrapf((e.position - w.c).angle() - arm(w, k, x), -PI, PI))
			if off < near:
				near = off
				best = k
		if best < 0: break
		w.ticks[e] = w.t
		w.s.slaps.append({"k": best, "t": w.t, "e": e, "a": (e.position - w.c).angle(), "done": false})
	for q in w.s.slaps:
		if q.done or w.t - q.t < .28: continue
		q.done = true
		if _here(q.e) and q.e.position.distance_to(w.c) < d.slaps + 50 + q.e.r: _hit(w, q.e, d.slap, {"no_proc": true})


# ---- frost: blocks. Each: {i, a (which way), p, go (since when, or -1), to, v, r, dead (when it broke), back}

static func block_a(w: Dictionary, i: int) -> float: return (i + .5) * TAU / K("frost").blocks
static func gone(w: Dictionary) -> Array: return w.s.get("out", [])


static func _block_back(w: Dictionary, b: Dictionary) -> void:
	var d := K("frost")
	var out: Array = w.s.get_or_add("out", [])
	# the nearest one to where it came from
	var best := -1
	var near := 9.0
	for i in d.blocks:
		if out.has(i): continue
		var off := absf(wrapf(block_a(w, i) - b.a, -PI, PI))
		if off < near:
			near = off
			best = i
	if best < 0: return
	out.append(best)
	w.s.get_or_add("fly", []).append({"i": best, "a": b.a, "p": w.c + Vector2.from_angle(block_a(w, best)) * w.R * .88, "go": w.t + .1, "e": b.by, "back": true, "d": 0.0, "far": 9 * BarrierData.SQ, "dead": -1.0, "had": []})


static func _launch(w: Dictionary) -> void:
	var d := K("frost")
	var out: Array = w.s.get_or_add("out", [])
	var fly: Array = w.s.get_or_add("fly", [])
	var goes := {}
	var near := _nearest(w.c, d.far + w.R, 30)
	for i in d.blocks:
		if out.has(i): continue
		var a := block_a(w, i)
		var who = null
		var off := 1.1 if rune(w, "seeking") else .8
		for e in near:
			if goes.get(e, 0) >= d.most: continue
			var o := absf(wrapf((e.position - w.c).angle() - a, -PI, PI))
			if o < off:
				off = o
				who = e
		if who != null: goes[who] = goes.get(who, 0) + 1
		fly.append({"i": i, "a": a, "p": w.c + Vector2.from_angle(a) * w.R * .88, "go": w.t + d.opens / haste(w), "e": who, "back": false, "d": 0.0, "far": d.far * (1 + w.mods.get("range", 0.0)), "dead": -1.0, "had": []})
	w.s.hits = {}


static func _blocks(w: Dictionary, dt: float) -> void:
	var d := K("frost")
	if not shut(w) and since(w) >= d.opens and not w.s.has("iced"):
		w.s.iced = true
		Shields.ice.append({"p": w.c, "R": reach(w), "t": ShieldData.KINDS.frost.lasts - d.ice, "storey": w.storey, "seed": w.seed, "big": true})
	for q in w.s.get("fly", []):
		if q.dead >= 0 or w.t < q.go: continue
		var x: float = (w.t - q.go) * haste(w)
		var v: float = 900.0 if q.back else q.far * 2.1 / d.slides * pow(maxf(0, 1 - x / d.slides), 1.1)
		if _here(q.e):
			var want: float = (q.e.position - q.p).angle()
			q.a += clampf(wrapf(want - q.a, -PI, PI), -9 * dt, 9 * dt) if not q.back else wrapf(want - q.a, -PI, PI)
		var way := Vector2.from_angle(q.a)
		q.p += way * v * dt
		q.d += v * dt
		for e in Run.E:
			if not _here(e) or q.had.has(e) or not Hits.touch(e, q.p.x, q.p.y, 22): continue
			if q.back and q.e != null and not is_same(e, q.e): continue
			if not q.back and w.s.hits.get(e, 0) >= d.most: continue
			if not q.back: w.s.hits[e] = w.s.hits.get(e, 0) + 1
			q.had.append(e)
			q.dead = w.t
			_hit(w, e, d.shut if q.back else d.dmg, {"no_proc": q.back})
			if q.back and _here(e): Combat.shove(e, way.x * d.back, way.y * d.back)
			break
		if q.dead < 0 and (q.d > q.far or (not q.back and x > d.slides) or Run.zone.blocks_magic(q.p, 12, w.storey)): q.dead = w.t
	if w.s.has("fly"): w.s.fly = w.s.fly.filter(func(q): return q.dead < 0 or w.t - q.dead < .7)


# ---- sand: a tower for each blow

static func _tower(w: Dictionary, b: Dictionary) -> void:
	var a: float = b.a
	# (two on the same side, next to one another)
	for o in w.s.get_or_add("towers", []):
		var off := wrapf(a - o.a, -PI, PI)
		if absf(off) < .78: a = o.a + (.78 if off >= 0 else -.78)
	w.s.towers.append({"a": a, "e": w.t, "by": b.by, "q": Vector2.ZERO})
	if b.by != null and not b.flies and b.by.tier != "boss":
		var s: float = K("sand").knees * _k(w) * Combat.control(b.by, "root")
		b.by.set_meta("buried", Run.time + s)
		b.by.set_meta("mired", [Run.time, Run.time + s])
		b.by.clutched = maxf(b.by.clutched, Run.time + s)


static func _sand(w: Dictionary, x: float) -> void:
	var d := K("sand")
	if not w.s.down and x >= d.opens:
		w.s.down = true
		Run.shake = maxf(Run.shake, .2)
		for e in _within(w): _hit(w, e, d.dmg)
		for o in w.s.get("towers", []):      # (over on whoever raised it, if it can still see them)
			if _here(o.by) and o.by.position.distance_to(w.c) < reach(w) + 2 * BarrierData.SQ: o.a = lerp_angle(o.a, (o.by.position - w.c).angle(), 1.0)
	if w.s.down and not w.s.fell and x >= d.opens + d.falls:
		w.s.fell = true
		var had := {}
		for o in w.s.get("towers", []):
			var a: Vector2 = w.c + Vector2.from_angle(o.a) * 1.62 * BarrierData.SQ
			var b: Vector2 = a + Vector2.from_angle(o.a) * d.long
			o.q = b
			for e in Run.E:
				if not _here(e) or had.has(e): continue
				if Geometry2D.get_closest_point_to_segment(e.position, a, b).distance_to(e.position) > 34 + e.r and not (is_same(e, o.by) and e.position.distance_to(b) < 2 * BarrierData.SQ): continue
				had[e] = true
				if is_same(e, o.by): o.q = e.position
				_hit(w, e, d.tower, {"again": true})
				if not _here(e) or e.tier == "boss": continue
				var s: float = d.buried * Combat.control(e, "root")
				e.stun = maxf(e.stun, s)
				e.set_meta("buried", Run.time + s)
				e.set_meta("under", [Run.time, Run.time + s])
		if not w.s.get("towers", []).is_empty(): Run.shake = maxf(Run.shake, .3)


# ---- steam: off by itself

static func balloon(w: Dictionary) -> float: return lerpf(BarrierData.R * .99, 20, pow(clampf(1 - (w.s.left + w.s.u * 0) / float(w.s.all), 0, 1), .42))


static func _steam(w: Dictionary, x: float, dt: float) -> void:
	var d := K("steam")
	w.s.longer = 0.0 if w.s.flat >= 0 else 99.0
	if x < d.opens: return
	if w.s.flat >= 0: return
	if w.s.u >= 1:
		if w.s.left <= 0:
			w.s.flat = w.t
			w.s.longer = x
			return
		_bounce(w, d)
	var was: Vector2 = w.s.p
	w.s.u = minf(1, w.s.u + dt * haste(w) / w.s.takes)
	var q0: Vector2 = w.s.from.lerp(w.s.mid, w.s.u)
	w.s.p = q0.lerp(w.s.mid.lerp(w.s.to, w.s.u), w.s.u)
	if w.s.p.distance_to(was) > .5: w.s.way = was.direction_to(w.s.p)
	w.s.trail.append([w.s.p, w.t, balloon(w)])
	while not w.s.trail.is_empty() and w.t - w.s.trail[0][1] > .25: w.s.trail.pop_front()
	# whoever it touches on the way
	var r := balloon(w) * .8
	for e in Run.E:
		if not _here(e) or w.t - w.s.had.get(e, [-9.0])[0] < .3 or not Hits.touch(e, w.s.p.x, w.s.p.y, r if w.s.left < w.s.all - 1 or is_same(e, w.s.on) else 30.0): continue
		var first: bool = not w.s.had.has(e)
		w.s.had[e] = [w.t]
		_hit(w, e, d.dmg if first else d.more, {} if first else {"no_proc": true, "again": true})


static func _bounce(w: Dictionary, d: Dictionary) -> void:
	w.s.left -= 1
	w.s.from = w.s.p
	var near := _nearest(w.s.p, d.seeks, 6, [w.s.on] if w.s.on != null else []).filter(func(e): return Waves._sees(w, w.s.p, e.position))
	# (those it hasn't touched, before the rest)
	var fresh := near.filter(func(e): return not w.s.had.has(e))
	var to: Enemy = fresh[0] if not fresh.is_empty() else near[0] if not near.is_empty() else null
	w.s.on = to
	var r := balloon(w)
	if to != null: w.s.to = to.position - w.s.p.direction_to(to.position) * (to.r * .5)
	else:
		# off a wall, or a turn in the air
		var a: float = w.s.way.angle() + PI + Run.rand() * 1.6 - .8
		var L: float = Lances._free(w.s.p, Vector2.from_angle(a), 3.2 * BarrierData.SQ, w.storey)
		w.s.to = w.s.p + Vector2.from_angle(a) * maxf(20, L - r * .5)
	var v: Vector2 = w.s.to - w.s.from
	w.s.mid = w.s.from + v * .5 + v.orthogonal().normalized() * (.35 + .4 * Run.rand()) * BarrierData.SQ * (1 if w.s.left % 2 else -1)
	w.s.u = 0.0
	w.s.takes = d.leg * clampf(v.length() / 170, .6, 1.3)
	w.s.struck = w.t
	Sound.play("hit_steam", w.s.p, -4, 1.0 + .5 * (1 - float(w.s.left) / w.s.all))


# ---- light

static func _light(w: Dictionary, x: float) -> void:
	var d := K("light")
	if x < d.opens or w.s.has("shone"): return
	w.s.shone = w.t
	w.s.to = _nearest(w.c, reach(w), d.most).map(func(e): return [e, e.position])
	for q in w.s.to: _hit(w, q[0], _worth(w))


# ---- darkness

static func _dark(w: Dictionary, x: float) -> void:
	var d := K("dark")
	var P := Run.P
	for q in w.s.to:
		if _here(q.e): q.p = q.e.position
		if q.n >= d.ticks or x < d.flies + q.n * d.bites / d.ticks: continue
		q.n += 1
		if not _here(q.e): continue
		_hit(w, q.e, d.dmg / d.ticks, {"again": true, "no_proc": true})
		if q.n == 1 and _here(q.e): Umbra.darken(q.e, w.base * BarrierData.HIT, w.mods)
		if P.hp > 0: P.hp = minf(P.max, P.hp + P.max * (d.heal + d.more * w.n) / d.ticks * (RuneData.TWIN_K if rune(w, "gemini") else 1.0))
		q.drop = w.t

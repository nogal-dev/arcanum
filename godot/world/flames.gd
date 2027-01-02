class_name Flames
## Light's flames (v0.177, docs/luz-oscuridad.md, numbers in LateData, drawn by LateFX): every light spell leaves one at the feet of whoever it hits, or where it goes
## out if it hits nobody. When you cast light each of them fires a flash with you, and beside one you and yours heal.
## Run.FLAMES holds them: {p, t, life, seed, storey, shot (when it last fired), big (the lance's standard), way}.

static var bolts := []      # (flashes on their way: {a, on, to, t, dmg, mods, big})
static var sparks := []     # (the orb's, on its way back: {a, to, t})
static var healed := []     # ([who, when])
static var _held := {}


static func clear() -> void:
	Run.FLAMES = []
	wipe()


static func wipe() -> void:
	bolts = []
	sparks = []
	healed = []
	_held = {}


static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and e.trouble == ""


## (Combat.hit_enemy) One of your light spells has struck it.
static func hit(e: Enemy, base: float, mods: Dictionary, opts: Dictionary) -> void:
	if opts.has("again") or e.trouble != "" or opts.get("form", "") == "shield": return
	if opts.get("form", "") in MagicData.HELD:
		if Run.time - _held.get(e, -9.0) < LateData.HELD_EVERY: return
		_held[e] = Run.time
	# (at its feet, on your side of it, so that it can be seen)
	put(e.position + e.position.direction_to(Run.P.position) * (e.r + 9), base, mods)


static func put(p: Vector2, _base: float, _mods) -> void:
	var at := p
	for i in 12:
		if not Run.FLAMES.any(func(f): return f.p.distance_to(at) < LateData.APART) and not Run.zone.blocks_magic(at, 4, _storey()): break
		at = p + Vector2.from_angle(i * 2.4) * (LateData.APART + i * 3)
	var small := Run.FLAMES.filter(func(f): return not f.big)
	if small.size() >= LateData.MOST: small[0].life = minf(small[0].life, small[0].t)
	Run.FLAMES = Run.FLAMES.filter(func(f): return f.t < f.life)
	Run.FLAMES.append({"p": at, "t": 0.0, "life": LateData.BURNS, "seed": randi() % 1000, "storey": _storey(), "shot": -9.0, "big": false, "way": Vector2.RIGHT})


static func _storey() -> int: return Storeys.yours_now() if Storeys.on() else -1


## The lance's standard, stuck at the end. One at a time.
static func stand(p: Vector2, way: Vector2, _base: float, _mods: Dictionary) -> void:
	for f in Run.FLAMES: if f.big: f.life = minf(f.life, f.t + .25)
	Run.FLAMES.append({"p": p, "t": 0.0, "life": LateData.STANDS, "seed": randi() % 1000, "storey": _storey(), "shot": -9.0, "big": true, "way": way})


## (Spells.cast_slot) You cast light: all those already burning fire with you.
static func fire(base: float, mods: Dictionary) -> void:
	# (while your aura of light beats they beat with it, and nothing else)
	if Run.AURAS.any(func(w): return w.el == "light" and w.ended < 0): return
	for f in Run.FLAMES:
		if f.t >= f.life or f.storey != _storey(): continue
		var from := heart(f)
		var best = null
		var bd := INF
		for e in Run.E:
			if not _here(e) or not Storeys.reaches(Storeys.yours_now(), e): continue
			var d: float = f.p.distance_to(e.position) - e.r
			if d > LateData.REACH: continue
			# (those already in the fight, before waking anybody else)
			if not e.aggro: d += 1000
			if d < bd and Novas.lit(f.p, f.p.direction_to(e.position), f.p.distance_to(e.position), f.storey) >= f.p.distance_to(e.position) - e.r - 24:
				bd = d
				best = e
		if best == null: continue
		f.shot = Run.time
		bolts.append({"a": from, "on": best, "to": best.position, "t": 0.0, "dmg": base * (LateData.FLASH_BIG if f.big else LateData.FLASH), "mods": mods, "big": f.big})


## Where its light is: on the ground, or up on the standard.
static func heart(f: Dictionary) -> Vector2: return f.p - f.way * 56 + Vector2(0, -8) if f.big else f.p


## The orb's spark goes back to you, or to whoever fights beside you and is worst hurt.
static func spark(from: Vector2) -> void:
	var to: Body = Run.P
	for m in Mates.list:
		if m.kind == "person" and m.standing() and m.position.distance_to(from) < 700 and m.hp / m.max < to.hp / to.max: to = m
	sparks.append({"a": from, "to": to, "t": 0.0, "side": 1 if randi() % 2 else -1})


static func _heal(b: Body, share: float) -> void: b.hp = minf(b.max, b.hp + b.max * share)


static func near(p: Vector2) -> bool: return Run.FLAMES.any(func(f): return f.p.distance_to(p) < LateData.BESIDE)


static func update(dt: float) -> void:
	for f in Run.FLAMES: f.t += dt
	if not Run.FLAMES.is_empty():
		Run.FLAMES = Run.FLAMES.filter(func(f): return f.t < f.life)
		if Run.P.hp > 0 and near(Run.P.position): _heal(Run.P, LateData.HEAL * dt)
		for m in Mates.list: if m.kind == "person" and m.standing() and near(m.position): _heal(m, LateData.HEAL * dt)
	for b in bolts:
		b.t += dt
		if is_instance_valid(b.on): b.to = b.on.position
		if b.t >= LateData.FLIES and not b.has("done"):
			b.done = true
			if _here(b.on): Combat.hit_enemy(b.on, b.dmg, "light", b.mods, {"again": true, "no_proc": true, "no_status": true})
	bolts = bolts.filter(func(b): return b.t < LateData.FLIES + .16)
	for s in sparks:
		s.t += dt
		if s.t >= LateData.SPARK and not s.has("done"):
			s.done = true
			if is_instance_valid(s.to) and s.to.hp > 0:
				_heal(s.to, LateData.SPARK_HEAL)
				healed.append([s.to, Run.time])
	sparks = sparks.filter(func(s): return s.t < LateData.SPARK)
	healed = healed.filter(func(h): return is_instance_valid(h[0]) and Run.time - h[1] < .5)


## (Hearth.lights) They light the dark, and give you away in it.
static func lights() -> Array:
	var out := Orbits.lights()
	out.append_array(Auras.lights())
	for f in Run.FLAMES:
		if f.p.distance_to(Run.P.position) > 1300: continue
		var s: Array = LateData.SHINES_BIG if f.big else LateData.SHINES
		var k := minf(1, f.t / .2) * clampf((f.life - f.t) / 1.0, 0, 1)
		out.append([heart(f), heart(f), s[0] * (1 + .02 * sin(Run.time * 8 + f.seed)), s[1] * k])
	# (and the trap of light, a lantern)
	for r in Run.TR: if r.el == "light": out.append([Vector2(r.x, r.y), Vector2(r.x, r.y), LateData.SHINES[0] * Traps.stage(r)[0], LateData.SHINES[1]])
	for w in Run.SPRUNG: if w.el == "light": out.append([Vector2(w.x, w.y), Vector2(w.x, w.y), LateData.SHINES_BIG[0], LateData.SHINES_BIG[1] * (1.0 if w.boom < 0 else maxf(0, 1 - (w.t - w.boom) / .5))])
	return out

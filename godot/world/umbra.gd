class_name Umbra
## What darkness does with their shadows (v0.177, docs/luz-oscuridad.md, numbers in LateData, drawn by LateFX). Each of your dark blows darkens the shadow of whoever it
## hits; at the third it rises, in that creature's own shape, and fights it. If its owner falls, it goes for the next one for as long as it has left.
## Run.SHADES holds those that have risen: {of (whose), on (whom it fights), p, t, dmg (a second), pic (its shape, as Shade was told it), body (what creatures see), ...}.

static var holes := []      # (the orb's, while they are open: {main, p, r, t, on: [[who, from]], base, mods, alone})


static func clear() -> void:
	wipe(Run.SHADES)
	Run.SHADES = []


static func wipe(all: Array) -> void:
	for s in all: if is_instance_valid(s.body): s.body.free()
	holes = []


static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == "" and e.trouble == ""


## (Combat.hit_enemy) One of your dark spells has struck it.
static func hit(e: Enemy, base: float, mods: Dictionary, opts: Dictionary) -> void:
	if opts.has("again") or e.trouble != "" or opts.get("form", "") in ["channel", "beam"]: return      # (a channel pulls it off: Channels; a beam counts one a second: Beams)
	darken(e, base, mods)


## How dark its shadow is: 0, 1 or 2 (at the third it rises).
static func dark(e: Enemy) -> int:
	if not e.has_meta("darkened"): return 0
	var m: Array = e.get_meta("darkened")
	return m[0] if Run.time - m[1] < LateData.FORGETS else 0


static func risen(e: Enemy) -> bool: return Run.SHADES.any(func(s): return is_same(s.of, e))


static func darken(e: Enemy, base: float, mods: Dictionary) -> void:
	if not _here(e): return
	var n := dark(e) + 1
	if n >= LateData.BLOWS:
		if risen(e): n = LateData.BLOWS - 1      # (ready for when the one it has goes)
		else:
			n = 0
			_raise(e, base, mods)
	e.set_meta("darkened", [n, Run.time])


static func _raise(e: Enemy, base: float, mods: Dictionary) -> void:
	var b := Body.new()
	b.team = "ally"
	b.position = e.position
	b.storey = e.storey
	var out := e.position.direction_to(Run.P.position).rotated(2.2 if randi() % 2 else -2.2)
	Run.SHADES.append({"of": e, "on": e, "p": e.position + out * e.r, "side": out, "t": 0.0, "dmg": base * (1 + mods.dmg) * LateData.HURTS, "tick": LateData.RISES, "pic": shape(e), "r": e.r,
		"face0": e.rotation_face, "look": (-out).angle(), "boss": e.tier == "boss", "body": b, "claws": -9.0, "lit": false, "size": 1.0, "seed": randi() % 1000, "life": LateData.FIGHTS})
	Sound.play("hit_dark", e.position)


## Its outline, as it is now.
static func shape(e: Enemy) -> Array:
	var id := e.get_instance_id()
	var l: Array = Shade._of[id].list.duplicate() if Shade._of.has(id) else []
	if l.is_empty() and e.def.has("person"):
		var t := e._picture()
		if t != null: l = [{"t": t, "x": Transform2D(e.rotation_face + PI / 2, Vector2.ONE * Player.SPR * (1.3 if e.tier == "elite" else 1.0), 0, Vector2.ZERO), "r": Rect2(Vector2(-71, -72), t.get_size()), "k": 1.0, "from": Rect2()}]
	if l.is_empty(): l = [{"c": e.r, "x": Transform2D.IDENTITY, "k": 1.0}]
	return l


static func update(dt: float) -> void:
	_holes(dt)
	for s in Run.SHADES: _fight(s, dt)
	for s in Run.SHADES: if s.t >= s.life and is_instance_valid(s.body): s.body.free()
	Run.SHADES = Run.SHADES.filter(func(s): return s.t < s.life)
	# (whoever's shadow is somewhere else has none at its feet)
	for e in Run.E:
		var away: bool = e.has_meta("nailed") or not Run.SHADES.is_empty() and risen(e) or _pulled(e) or _loomed(e) or Channels.torn(e)
		if away != e.has_meta("shadowless"):
			if away: e.set_meta("shadowless", true)
			else: e.remove_meta("shadowless")


static func _pulled(e: Enemy) -> bool: return holes.any(func(h): return h.t < LateData.SHUTS and (is_same(h.main, e) or h.on.any(func(q): return is_same(q[0], e))))
static func _loomed(e: Enemy) -> bool: return Run.NOVAS.any(func(w): return w.el == "dark" and w.get("loom", []).any(func(l): return is_same(l.e, e) and w.t < l.claw + .6))


static func _fight(s: Dictionary, dt: float) -> void:
	s.t += dt
	if is_instance_valid(s.of) and s.of.hp > 0 and not s.of.sunk:
		var now := shape(s.of)
		s.pic = now
		s.face0 = s.of.rotation_face
	var held = Channels.prey(s.get("thief"))      # (torn off by hand, it goes for the one you hold)
	if held != null and not is_same(held, s.on):
		s.on = held
		s.side = held.position.direction_to(s.p)
	if not _here(s.on):
		var next = null
		for e in Run.E:
			if not _here(e) or e.sunk or not Storeys.reaches(maxi(0, s.body.storey), e) or s.p.distance_to(e.position) > LateData.NEXT: continue
			if next == null or s.p.distance_to(e.position) < s.p.distance_to(next.position): next = e
		s.on = next
		if next == null:
			s.life = minf(s.life, s.t + .4)
			return
		s.side = next.position.direction_to(s.p)
	var e: Enemy = s.on
	s.lit = Flames.near(s.p)
	var want: float = (LateData.BY_LIGHT_BIG if s.lit else 1.0) * (LateData.BOSS_SIZE if s.boss else 1.0)
	s.size = move_toward(s.size, want, dt * 2)
	# round it slowly, facing it
	s.side = s.side.rotated(dt * .55 * (1 if s.seed % 2 else -1))
	var to: Vector2 = e.position + s.side * (e.r + s.r * s.size * .8 + 3)
	var slow := smoothstep(0, LateData.RISES, s.t)
	s.p = s.p.move_toward(to, LateData.FAST * slow * dt)
	s.look = lerp_angle(s.look, (e.position - s.p).angle(), minf(1, dt * 12))
	s.body.position = s.p
	if s.t < s.tick or s.p.distance_to(to) > 26: return
	s.tick = s.t + LateData.EVERY
	s.claws = Run.time
	Combat.deal(e, s.dmg * LateData.EVERY * (LateData.BY_LIGHT if s.lit else 1.0) * (ChannelData.KINDS.dark.yours if is_same(held, e) else 1.0), Color("#b78bff"), true)
	if e.yielded == "": e.aggro = true


## (Creatures.update) Whom it goes for: the shadow that is on it, or one that is nearer than you. A master isn't fooled.
static func bait(e: Enemy, q: Body) -> Body:
	if e.tier == "boss": return q
	var bd: float = minf(LateData.LURES, e.position.distance_to(q.position))
	for s in Run.SHADES:
		if s.t < LateData.RISES or s.t > s.life - .15 or not is_instance_valid(s.body): continue
		if is_same(s.on, e): return s.body
		if e.aggro and e.position.distance_to(s.p) < bd and Storeys.together(e, s.body):
			bd = e.position.distance_to(s.p)
			q = s.body
	return q


# ---- nailed by its shadow

static func nail(e: Enemy, secs: float, close := false) -> void:
	if not _here(e): return
	var s := secs * Combat.control(e, "root")
	if s < .1: return
	var off := Vector2(.72, .62) * (e.r + 30.0)
	if close: off *= .45
	e.set_meta("nailed", [e.position + off, Run.time + s, off.length() + (4.0 if close else 14.0), Run.time, shape(e)])


static func leash(e: Enemy, v: Vector2, dt: float) -> Vector2:
	var m: Array = e.get_meta("nailed")
	if Run.time >= m[1] or e.hp <= 0:
		e.remove_meta("nailed")
		return v
	var u: Vector2 = e.position - m[0]
	var far := u.length()
	if far < 1 or (e.position + v * dt - m[0]).length() <= m[2]: return v
	u /= far
	if v.dot(u) > 0: v -= u * v.dot(u)
	var k := Vector2(e.kx, e.ky)
	if k.dot(u) > 0:
		k -= u * k.dot(u)
		e.kx = k.x
		e.ky = k.y
	return v - u * clampf((far - m[2]) * 9, 0, 260)


# ---- the orb's hole

static func hole(main: Enemy, _at: Vector2, base: float, mods: Dictionary) -> void:
	var r: float = LateData.PULL * (1 + mods.area)
	var on := Run.enemies_near(main.x, main.y, r).filter(func(e): return e != main and _here(e))
	for e in on: darken(e, base, mods)
	if on.is_empty(): nail(main, LateData.ALONE, true)
	holes.append({"main": main, "boss": main.tier == "boss", "p": main.position, "r": r, "t": 0.0, "on": on.map(func(e): return [e, e.position, shape(e)]), "base": base, "mods": mods, "seed": randi() % 1000})


static func _holes(dt: float) -> void:
	for h in holes:
		var was: float = h.t
		h.t += dt
		if _here(h.main): h.p = h.main.position
		if h.t > LateData.DRAGS[0] and was < LateData.DRAGS[1]:
			for q in h.on:
				var e = q[0]
				if not _here(e) or e.tier == "boss" or e.has_meta("borne"): continue
				var u: Vector2 = h.p.direction_to(q[1])
				var to: Vector2 = h.p + u * maxf(28, (e.r + (h.main.r if is_instance_valid(h.main) else 12.0)) * .9)
				if e.tier == "elite": to = q[1].lerp(to, .5)
				var left := maxf(dt, LateData.DRAGS[1] - h.t)
				var v: Vector2 = ((to - e.position) / left * 1.6).limit_length(900)
				e.kx = v.x
				e.ky = v.y
		if was < LateData.SHUTS and h.t >= LateData.SHUTS:
			var o := {"form": "orb", "again": true, "no_proc": true, "no_status": true}
			for q in h.on:
				if not _here(q[0]): continue
				if q[0].tier != "boss":
					q[0].kx *= .15
					q[0].ky *= .15
				Combat.hit_enemy(q[0], h.base * LateData.DRAGGED, "dark", h.mods, o)
			if h.boss and _here(h.main): Combat.hit_enemy(h.main, h.base * LateData.DRAGGED, "dark", h.mods, o)
	holes = holes.filter(func(h): return h.t < LateData.SHUTS + .25)


## (Novas) Midnight has reached it: its shadow begins to rise.
static func loom(w: Dictionary, e: Enemy) -> void:
	var claw: float = maxf(NovaData.KINDS.dark.claw, w.t + NovaData.SEEK.rises)
	w.life = maxf(w.life, claw + .89)
	w.get_or_add("loom", []).append({"e": e, "t": w.t, "claw": claw, "pic": shape(e), "face": e.rotation_face, "side": -1 if w.get("loom", []).size() % 2 else 1})

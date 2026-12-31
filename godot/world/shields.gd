class_name Shields
## What happens to whoever strikes your shield (v0.182, docs/escudos.md; numbers in ShieldData, drawn by ShieldFX). Combat.blocked tells of every blow stopped.
## Run.SHIELDS holds those raised, until nothing is left of them: {el, t (what is left of it), total, age, ang, half, R, base, mods, T (since it rose), down (T when
## it dropped, or -1), hits: [{a (where round you), e (since), pf (perfect), near, by (who), shot (what they threw), ...}]}. The one that is up is Run.shield.

static var streak := 0        # (perfect blocks one after another: each a note higher)
static var edge := -9.0       # (steel: until when your next spell is a critical)
static var guard := {}        # (sand that stayed with you: {n, from, till, stops: [[angle, when]]})
static var decoy := {}        # (steam: {body, p, from, till, look, storey, pic, hits})
static var ice := []          # (frost: {p, R, t, storey, seed})
static var white := 0.0       # (the frame of the impact)
static var _nudge := [9.0, Vector2.ZERO]
static var _gives := [-9.0, Vector2.ZERO, false]
static var _paused := -9.0
static var _lit = null
static var _dt := 0.0
static var struck := {}       # (the one that has just stopped something, for Combat.blocked)


static func K(el: String) -> Dictionary: return ShieldData.KINDS[el]
static func _here(e) -> bool: return is_instance_valid(e) and e is Enemy and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)


## Where its middle is: you, unless it was raised elsewhere, or you left it behind.
static func o(w: Dictionary) -> Vector2: return w.at if w.get("at") != null else Run.P.position
static func has_rune(w: Dictionary, r: String) -> bool: return w.get("mods") is Dictionary and w.mods.get("runes", []).has(r)
## Those that are up: yours, and those that Gemini and Resonance add.
static func ups() -> Array: return Run.SHIELDS.filter(func(w): return w.t > 0 and (w.get("extra", false) or is_same(w, Run.shield)))


static func over(w: Dictionary, p: Vector2, r := -1.0) -> bool:
	var v := p - o(w)
	return (r < 0 or v.length() <= w.R + r + 10) and absf(wrapf(v.angle() - w.ang, -PI, PI)) <= w.half


## (Run.shield_covers, shield_faces) Does one of them stop what is there? Without `r`, only where it comes from counts, and it has to be one round you.
static func stops(p: Vector2, r := -1.0) -> bool:
	if Run.SHIELDS.is_empty(): return false
	var all := ups()
	if r < 0: all = all.filter(func(w): return w.get("at") == null)
	for w in all:
		if over(w, p, r):
			struck = w
			return true
	for w in all:      # (Seeking: it turns to meet it)
		if not has_rune(w, "seeking") or w.has("twin") or r >= 0 and p.distance_to(o(w)) > w.R + r + 10: continue
		_turns(w, (p - o(w)).angle())
		struck = w
		return true
	return false


static func which() -> Dictionary:
	var w: Dictionary = struck if struck.get("t", 0.0) > 0 else Run.shield
	struck = {}
	return w


# ---- the runes (docs/runas-formas.md)

## (Spells._shield) What its runes make of it, and up it goes.
static func dress(w: Dictionary, aim: Vector2, echo: bool) -> void:
	w.k = 1.0
	if echo:
		w.merge({"echo": true, "extra": true})
		w.k = RuneData.ECHO_K
	var twice := has_rune(w, "gemini")
	if twice: w.k *= RuneData.TWIN_K
	w.base *= w.k
	w.dmg *= w.k
	if has_rune(w, "distance"): _far(w, aim, [])
	if not echo: Run.shield = w
	raise(w)
	if not twice: return
	var b := w.duplicate()
	b.merge({"extra": true, "twin": w, "ang": w.ang + PI, "touched": {}, "hits": [], "seed": randi() % 1000}, true)
	if has_rune(w, "distance"):      # (before another of them, or on his other side)
		b.erase("foe")
		_far(b, aim, [w.foe] if w.has("foe") else [])
		if not b.has("foe") and w.has("foe"):
			b.foe = w.foe
			b.ang = w.ang + PI
			_before(b)
		elif not b.has("foe"): b.at = w.at + _dir(w.ang) * w.R * 2
	raise(b)


## Distance: right before whoever you aim at, facing them; or where you aim, if there is nobody.
static func _far(w: Dictionary, aim: Vector2, skip: Array) -> void:
	var P := Run.P
	var most: float = RuneData.FAR * (1 + w.mods.get("range", 0.0))
	var best: Enemy = null
	for e in Run.E:
		if not _here(e) or skip.has(e) or not Storeys.reaches(P.storey, e) or P.position.distance_to(e.position) > most + e.r: continue
		var d: float = aim.distance_to(e.position) - e.r
		if d < RuneData.SHIELD_AIM * (2 if not skip.is_empty() else 1) and (best == null or d < aim.distance_to(best.position) - best.r): best = e
	if best != null:
		w.foe = best
		w.ang = (best.position - P.position).angle()
		_before(w)
	else: w.at = Spells.far_point(aim, w.mods) - _dir(w.ang) * w.R


static func _before(w: Dictionary) -> void: w.at = w.foe.position - _dir(w.ang) * (w.foe.r + w.R + ShieldData.BEFORE)


## Distance: whoever it is in front of can do nothing, to you or to anybody. (Spells.update_spells, Creatures.resolve_tele)
static func halts(q: Dictionary, shot := false) -> bool:
	var by = q.get("by")
	if not is_instance_valid(by) or not by is Enemy or q.has("colossus"): return false
	if shot and Vector2(q.x, q.y).distance_to(by.position) > by.r + 80: return false      # (that one had already left)
	for w in ups():
		if not is_same(w.get("foe"), by): continue
		struck = w
		Combat.blocked(q.get("el", ""), q.get("form"), q.get("who", by.def.id), q)
		return true
	if guard.get("n", 0) > 0 and Run.time <= guard.till and is_same(guard.get("foe"), by):
		_guarded((Vector2(q.x, q.y) - by.position).angle() if shot else (Run.P.position - by.position).angle(), by.position)
		return true
	return false


## Seeking: what is about to reach you, and it turns that way before it does.
static func _looks(w: Dictionary, dt: float) -> void:
	var c := o(w)
	var best = null
	var bd := ShieldData.SEES
	for p in Run.PR:
		if p.team != "enemy": continue
		var v := c - Vector2(p.x, p.y)
		if v.length() < bd and v.dot(Vector2(p.vx, p.vy)) > 0:
			bd = v.length()
			best = Vector2(p.x, p.y)
	if best == null:
		for q in Run.TE:
			if q.t < .4 and q.kind != "ring" and (q.kind == "chain" or Hits.you_along(q.x, q.y, q.x2, q.y2, q.w) >= 0): best = Vector2(q.x, q.y)
	if best != null: _turns(w, lerp_angle(w.ang, (best - c).angle(), 1 - exp(-20 * dt)))


static func _turns(w: Dictionary, a: float) -> void:
	w.ang = a
	for q in Run.SHIELDS: if is_same(q.get("twin"), w): q.ang = a + PI


## Trail: where it struck, or where its shot stopped.
static func _trail(w: Dictionary, b: Dictionary) -> void:
	if not has_rune(w, "trail") or w.get("trails", 0) >= RuneData.SHIELD_TRAILS or Run.time - w.get("trailed", -9.0) < .25: return
	w.trails = w.get("trails", 0) + 1
	w.trailed = Run.time
	var p: Vector2 = b.last if b.near else o(w) + _dir(b.a) * (w.R + 16)
	Spells.trail(w.el, w.mods, p.x, p.y)


## Step: behind whoever it was. The shield stays where it was, and drops.
static func _behind(w: Dictionary, by) -> void:
	var P := Run.P
	if by == null or P.position.distance_to(by.position) > RuneData.SHIELD_STEP + by.r or not Storeys.together(by, P): return
	var was := P.position
	Spells.step_to(w.mods, by.position + was.direction_to(by.position) * (by.r + P.r + 20))
	if P.position == was: return
	for q in Run.SHIELDS:
		if q.down >= 0 or q.get("at") != null: continue
		q.at = was
		q.t = minf(q.t, .1)


## (Run.clear_zone)
static func wipe() -> void:
	if decoy.has("body") and is_instance_valid(decoy.body): decoy.body.free()
	decoy = {}
	guard = {}
	struck = {}
	ice = []
	edge = -9.0
	_paused = -9.0
	_unlight()


## (Spells._shield) It is up.
static func raise(w: Dictionary) -> void:
	w.merge({"T": 0.0, "down": -1.0, "hits": [], "seed": randi() % 1000, "storey": Storeys.yours_now()})
	Run.SHIELDS.append(w)


# ---- a blow

## (Combat.blocked) `from`: what was stopped, or where it came from. With a speed it is something thrown.
static func block(el: String, form, who: String, from: Dictionary, pf: bool, w: Dictionary = Run.shield) -> void:
	if not w.has("hits"): return
	var by = from.get("by")
	var thrown: bool = from.has("vx")
	var at := Vector2(from.get("x", o(w).x + cos(w.ang) * 60), from.get("y", o(w).y + sin(w.ang) * 60))
	if not _here(by): by = _whose(who, at)
	var close: bool = by != null and (by.position.distance_to(o(w)) - by.r <= ShieldData.CLOSE or form == "strike" or from.has("body"))
	var b := _mark(w, at, pf)
	b.near = close and not thrown or by != null and is_same(w.get("foe"), by)      # (right in front of him, all he does is a blow struck there)
	b.by = by
	if by != null: b.last = by.position
	if not b.near:
		b.shot = {"el": el if el != "" else "steel", "form": form, "dmg": float(from.get("dmg", by.dmg if by != null else 0.0)), "r": clampf(from.get("r", 7.0) if thrown else 7.0, 5, 12)}
	b.back = thrown and Spells.M("shield", "Reflect")      # (it goes back as it is: the element doesn't return it too)
	_feel(w, b)
	var was := Storeys.acting
	Storeys.acting = w.storey
	_struck(w, b)
	_trail(w, b)
	b.step = has_rune(w, "step") and b.by != null
	Storeys.acting = was


## Only what is seen of it (the proving house's rams).
static func show(at: Vector2, pf: bool) -> void:
	var w: Dictionary = Run.shield
	if not w.has("hits") or w.el == "earth": return
	var b := _mark(w, at, pf)
	b.only = true
	_feel(w, b, false)


static func _mark(w: Dictionary, at: Vector2, pf: bool) -> Dictionary:
	var a: float = w.ang + clampf(wrapf((at - o(w)).angle() - w.ang, -PI, PI), -w.half * .92, w.half * .92)
	var b := {"a": a, "e": 0.0, "pf": pf, "near": true, "by": null, "last": at, "shot": {}, "back": false, "only": false, "life": K(w.el).after, "seed": randi() % 1000, "did": {}, "p": o(w)}
	w.hits.append(b)
	return b


## Whose blow it was, if nobody says: the nearest of its kind.
static func _whose(who: String, at: Vector2) -> Enemy:
	var best: Enemy = null
	for e in Run.E:
		if who == "" or not _here(e) or e.def.id != who: continue
		if best == null or e.position.distance_to(at) < best.position.distance_to(at): best = e
	return best


const NOTES := [1.0, 1.125, 1.26, 1.5]

## How it feels: a little if you were only in time, a lot if it was perfect.
static func _feel(w: Dictionary, b: Dictionary, sound := true) -> void:
	var v := _dir(b.a)
	if w.get("at") == null: _gives = [Run.time, v, b.pf]
	if not b.pf:
		streak = 0
		if sound: Sound.play("hit_" + w.el, o(w) + v * 40, 0, randf_range(1.05, 1.2))
		Controls.rumble(.3, 0, .06)
		return
	if sound:
		Sound.play("hit_" + w.el, o(w) + v * 40, 4, randf_range(.72, .8))
		Sound.play("bell", Run.P.position, -9, 2 * NOTES[mini(streak, 3)])
	streak += 1
	if Run.time - _paused > ShieldData.RUN:
		Run.hitstop = maxf(Run.hitstop, ShieldData.PAUSE)
		white = ShieldData.WHITE
		_nudge = [0.0, v]
		_unlight()
		if b.by != null:
			_lit = b.by
			_lit.modulate = Color(7, 7, 7)
	_paused = Run.time
	Controls.rumble(.25, .9, .12)


static func _unlight() -> void:
	if is_instance_valid(_lit): _lit.modulate = Color.WHITE
	_lit = null


## (GameWorld._process) What goes on while everything is still.
static func real(dt: float) -> void:
	_nudge[0] += dt
	if white > 0: white = maxf(0, white - dt)
	if white <= 0 and _lit != null: _unlight()


## (GameWorld._process) A short push of the view toward where the blow came from.
static func look_away() -> Vector2:
	var q: float = _nudge[0] / .26
	return _nudge[1] * 13 * sin(q * PI) * (1 - q) if q < 1 and Save.settings.get("shake", true) else Vector2.ZERO


## (Player) Your arm gives a little; with a perfect block you hold your ground.
static func gives() -> Vector2:
	var q: float = (Run.time - _gives[0]) / .2
	return -_gives[1] * (2.0 if _gives[2] else 4.5) * (1 - q) * (1 - q) if q >= 0 and q < 1 else Vector2.ZERO
static func planted() -> float: return clampf((Run.time - _gives[0]) / .42, 0, 1) if _gives[2] else 1.0


# ---- what each one does

static func _hit(w: Dictionary, e: Enemy, share: float, opts := {}) -> void:
	var o := {"form": "shield"}
	o.merge(opts)
	Combat.hit_enemy(e, w.base * ShieldData.HIT * share, w.el, w.mods, o)


## At the moment of the blow.
static func _struck(w: Dictionary, b: Dictionary) -> void:
	var d := K(w.el)
	var P := Run.P
	var c := o(w)
	var k: float = w.get("k", 1.0)
	var i := 1 if b.pf else 0
	var v := _dir(b.a)
	var by = b.by
	match w.el:
		"water":
			if b.near: Combat.shove(by, v.x * d.push[i] * k, v.y * d.push[i] * k)
			elif not b.back: b.held = true
		"earth":
			if not w.has("fell"):
				w.fell = {"p": c, "a": b.a, "e": 0.0, "pf": b.pf, "on": false}
				w.t = minf(w.t, d.falls[i])      # (it covers you until it is on the ground)
		"wind":
			if b.pf: P.dash_cd = 0.0
			if not b.near:
				if not b.back: b.bend = {"way": 1 if wrapf((P.aim - c).angle() - b.a, -PI, PI) > 0 else -1, "at": c + v * 50, "on": true}
			elif by.tier == "boss" and not (by.stun > 0 and by.r <= d.huge) or by.r > d.huge:
				# (a master holds its ground; one your size gives a step)
				if by.r <= d.huge: Combat.shove(by, v.x * d.step * k, v.y * d.step * k)
			else: _turn(w, by, b, d)
		"steel":
			if b.near:
				Combat.stun_e(by, d.open * k)
				Combat.shove(by, v.x * d.push * k, v.y * d.push * k)
			elif not b.back:
				var side := 1 if randf() < .5 else -1
				_throw(b.shot, c + v * 50, _dir(b.a + side * randf_range(.6, 1.05)) * d.speed, 1.0, b.shot.dmg * k, w, by)
			if b.pf: edge = Run.time + d.edge
		"plant":
			if b.near: Combat.root_e(by, d.holds[i] * k)
			var heal: float = d.heals[i] * k - w.get("healed", 0.0)      # (once for each shield, and the best of them)
			if heal > 0:
				w.healed = d.heals[i] * k
				P.hp = minf(P.max, P.hp + P.max * heal)
				var gain := "+%d" % maxi(1, roundi(P.max * heal))
				Run.txt(P.x, P.y - 44, gain, "#9be07a")
		"frost":
			if b.near and not b.pf: Channels._slow(by, "arm", lerpf(1, d.slow, Combat.control(by, "move")), d.chills * k)
		"sand": guard = {"n": maxi(d.blows[i], guard.get("n", 0) if Run.time < guard.get("till", 0.0) else 0), "from": Run.time, "till": Run.time + d.stays * k, "stops": [], "foe": by if is_same(w.get("foe"), by) else null}
		"steam":
			var at := c + v * 40
			for e in Run.E:
				if _here(e) and Storeys.reaches(w.storey, e) and (is_same(e, by) or e.position.distance_to(at) < d.cloud + e.r): lose(e, d.lost * k)
			if b.pf: _shape(w, b, d)
		"light":
			if not w.has("lit"):
				w.lit = true
				Flames.put(c + _dir(b.a + PI * .6) * 34, 0, {})


## What comes a moment after.
static func _on(w: Dictionary, b: Dictionary) -> void:
	var d := K(w.el)
	var P := Run.P
	if b.get("step", false) and _due(b, "step", ShieldData.STEPS): _behind(w, b.by if _here(b.by) else null)
	var c := o(w)
	var k: float = w.get("k", 1.0)
	var i := 1 if b.pf else 0
	var v := _dir(b.a)
	var by = b.by if _here(b.by) else null
	if by != null: b.last = by.position
	if b.only: return
	match w.el:
		"fire":
			if _due(b, "burst", d.at):
				b.from = c + v * 40
				b.long = Lances._free(b.from, v, d.long[i], w.storey)
				b.edge = c
				for e in _all(w):
					if Hits.along(e, b.from.x, b.from.y, b.from.x + v.x * b.long, b.from.y + v.y * b.long, d.half[i]) < 0: continue
					if b.pf:
						Combat.shove(e, v.x * d.throw * k, v.y * d.throw * k)
						Crash.fling(e, Crash.FAIR, b)
					_hit(w, e, d.dmg[i])
		"water":
			if b.get("held", false) and (w.down >= 0 or b.pf and b.e >= d.back):
				b.held = false
				var n: int = w.get("let", 0)
				w.let = n + 1
				var to: Vector2 = by.position if by != null and has_rune(w, "seeking") else P.aim
				var a: float = (to - c).angle() + [0.0, .13, -.13, .26, -.26][n % 5]
				_throw(b.shot, c + _dir(a) * 40, _dir(a) * d.speed, 1.15, b.shot.dmg * (d.more if b.pf else 1.0) * k, w, by)
				if b.pf and n == 0: Channels._clap({"el": "water"})
		"wind": if b.has("bend"): _bends(w, b, d)
		"lightning":
			if by != null and _due(b, "bolt", .02):
				b.arcs = [[null, by, by.position, b.e]]
				if b.pf: Novas.cut(by)
				_hit(w, by, d.dmg[i])
				if b.pf:
					var near := _all(w).filter(func(e): return not is_same(e, by) and e.position.distance_to(b.last) < d.near)
					near.sort_custom(func(x, y): return x.position.distance_squared_to(b.last) < y.position.distance_squared_to(b.last))
					b.next = near.slice(0, d.others)
			if b.has("next"):
				for n in b.next.size():
					var e = b.next[n]
					if _here(e) and _due(b, "next%d" % n, .1 + .07 * n):
						b.arcs.append([b.arcs[0][1], e, e.position, b.e, b.last])
						_hit(w, e, d.next)
		"frost":
			if b.near:
				if b.pf and by != null and _due(b, "freeze", .13): Combat.freeze_e(by, d.freezes * k)
			elif _due(b, "ice", .2): ice.append({"p": b.p + v * 65, "R": d.ice[i], "t": 0.0, "storey": w.storey, "seed": b.seed})
		"light":
			if _due(b, "rays", .02):
				b.from = c + v * 42
				b.rays = []
				for j in d.rays: b.rays.append(Lances._free(b.from, _dir(b.a + (j - 2) * d.fan), d.long, w.storey))
				for e in _all(w):
					var n := 0
					for j in d.rays:
						var to: Vector2 = b.from + _dir(b.a + (j - 2) * d.fan) * b.rays[j]
						if Hits.along(e, b.from.x, b.from.y, to.x, to.y, 5) >= 0: n += 1
					if n == 0 and not is_same(e, by): continue
					if b.pf and n > 0: lose(e, d.blind * k, true)
					if n > 0: _hit(w, e, d.dmg[0] * mini(n, d.most))
		"dark":
			if by == null: return
			if b.pf:
				if by.position.distance_to(c) < d.far and _due(b, "through", d.goes):
					b.gone = true
					_hit(w, by, d.dmg[1])
					Umbra.darken(by, w.base * ShieldData.HIT, w.mods)
			elif b.near and _due(b, "claw", d.claw): _hit(w, by, d.dmg[0])


static func _due(b: Dictionary, what: String, at: float) -> bool:
	if b.e < at or b.did.has(what): return false
	b.did[what] = b.e
	return true


static func _all(w: Dictionary) -> Array: return Run.E.filter(func(e): return _here(e) and Storeys.reaches(w.storey, e))


## Something they threw, thrown on: it does the damage it came with.
static func _throw(shot: Dictionary, at: Vector2, v: Vector2, life: float, dmg: float, w := {}, by = null) -> void:
	Run.PR.append(Spells.proj({"x": at.x, "y": at.y, "vx": v.x, "vy": v.y, "life": life, "el": shot.el, "form": "orb", "dmg": dmg, "r": shot.r, "child": true}))
	if by != null and has_rune(w, "seeking"): Run.PR[-1].merge({"homing": true, "mark": by, "turn": 8.0, "life": life * 1.3}, true)


## It has lost you. A master only holds back for a moment (blind, it may miss).
static func lose(e: Enemy, secs: float, blind := false) -> void:
	if blind:
		e.set_meta("grit", Run.time + secs)
		e.set_meta("blind", Run.time + secs)
	if e.tier == "boss" or e.camp != "":
		e.cd = maxf(e.cd, secs / 2 if e.tier == "boss" else secs)
		return
	Novas.cut(e)
	e.set_meta("dazed", Run.time + secs * Combat.control(e, "stun"))
	e.set_meta("dazed_a", randf() * TAU)


static func update(dt: float) -> void:
	_dt = dt
	for q in ice: q.t += dt
	ice = ice.filter(func(q): return q.t < K("frost").lasts)
	if not decoy.is_empty() and Run.time > decoy.till + .45:
		if is_instance_valid(decoy.body): decoy.body.free()
		decoy = {}
	if Run.SHIELDS.is_empty(): return
	for w in Run.SHIELDS:
		w.T += dt
		if w.down < 0 and (w.t <= 0 or not w.get("extra", false) and not is_same(w, Run.shield)): w.down = w.T
		if w.down < 0 and w.hits.is_empty() and _here(w.get("foe")): _before(w)
		if w.down < 0 and not w.has("twin") and not w.has("fell") and has_rune(w, "seeking") and w.hits.all(func(b): return b.e > .15): _looks(w, dt)
		if w.down < 0 and _here(w.get("foe")): _waves(w)
		Storeys.acting = w.storey
		Run.fx_ctx = Spells.ctx_of(w)
		if w.has("fell"): _falls(w, dt)
		for b in w.hits:
			b.e += dt
			_on(w, b)
	Storeys.acting = -1
	Run.fx_ctx = {}
	Run.SHIELDS = Run.SHIELDS.filter(func(w): return w.down < 0 or w.T - w.down < .7 or w.hits.any(func(b): return b.e < b.life))


## Distance: a wave of his dies as it leaves.
static func _waves(w: Dictionary) -> void:
	for q in Run.WV.duplicate():
		if q.team != "enemy" or not is_same(q.get("by"), w.foe) or q.dist > 60: continue
		struck = w
		Run.WV.erase(q)
		Combat.blocked(q.el, "wave", w.foe.def.id, {"x": w.foe.x, "y": w.foe.y, "by": w.foe, "dmg": q.dmg})


# ---- earth: the slab

static func _falls(w: Dictionary, dt: float) -> void:
	var f: Dictionary = w.fell
	var d := K("earth")
	var i := 1 if f.pf else 0
	f.e += dt
	if f.on or f.e < d.falls[i]: return
	f.on = true
	var v := _dir(f.a)
	var a: Vector2 = f.p + v * d.from
	var to: Vector2 = a + v * d.long[i]
	Sound.play("hit_earth", to, 3, .7)
	Run.shake = maxf(Run.shake, .3 if f.pf else .18)
	for e in _all(w):
		if Hits.along(e, a.x, a.y, to.x, to.y, d.half - 4) < 0: continue
		_hit(w, e, d.dmg[0] / 1.3)      # (earth always hits a third harder)
		Combat.stun_e(e, d.stun[i] * w.get("k", 1.0))


# ---- wind: round you and away

static func _turn(w: Dictionary, e: Enemy, b: Dictionary, d: Dictionary) -> void:
	var P := Run.P
	var c := o(w)
	var a0: float = (e.position - c).angle()
	var r: float = maxf(P.r + e.r + 6, minf(e.position.distance_to(c), P.r + e.r + 26))
	var best := 0.0
	for way in ([1, -1] if randf() < .5 else [-1, 1]):
		var turn: float = way * d.slip
		if b.pf:
			# (it leaves where you aim: about three quarters of a turn)
			var ends: float = (P.aim - c).angle() - way * PI / 2
			turn = way * fposmod(way * (ends - a0), TAU)
			if absf(turn) < PI * .75: turn += way * TAU
		if _room(c, a0, turn, r, e):
			if best == 0 or absf(absf(turn) - PI * 1.5) < absf(absf(best) - PI * 1.5): best = turn
	Novas.cut(e)
	if best == 0:
		if b.pf: _fling(w, e, b, d)
		return
	b.turn = [a0, best, r]
	b.life = 1.2
	e.set_meta("spun", {"b": b, "w": w, "a": a0, "turn": best, "r": r, "t": 0.0, "secs": d.turns * clampf(absf(best) / (PI * 1.5), .75, 1.35) if b.pf else d.slips, "back": -1.0, "was": e.aggro})


static func _room(c: Vector2, a0: float, turn: float, r: float, e: Enemy) -> bool:
	for i in range(1, 9):
		if Run.zone.blocks_magic(c + _dir(a0 + turn * i / 8) * r, e.r * .6, Storeys.yours_now()): return false
	return true


static func _fling(w: Dictionary, e: Enemy, b: Dictionary, d: Dictionary) -> void:
	var v: Vector2 = o(w).direction_to(Run.P.aim) * d.throw * w.get("k", 1.0) * Combat.control(e, "move")
	e.kx = v.x
	e.ky = v.y
	b.flung = [Run.time, e.position, v.angle()]
	Crash.fling(e, Crash.HARD, b)


## (Creatures.update) It goes round you, and then stands with its back to you or flies off.
static func spun(e: Enemy, dt: float, zone: Zone) -> bool:
	var m: Dictionary = e.get_meta("spun")
	var d := K("wind")
	var c := o(m.w)
	m.t += dt
	if e.hp <= 0:
		e.remove_meta("spun")
		return false
	e.aggro = false
	if m.back >= 0:
		e.rotation_face = (e.position - c).angle()
		e.move(dt, Vector2.ZERO, zone)
		if m.t > m.back:
			e.remove_meta("spun")
			e.aggro = true
		return true
	var q := clampf(m.t / m.secs, 0, 1)
	var a: float = m.a + m.turn * (q if m.b.pf else 1 - (1 - q) * (1 - q))
	var v = ((c + _dir(a) * m.r - e.position) / maxf(dt, .001)).limit_length(1500)
	e.kx = v.x
	e.ky = v.y
	e.rotation_face = a + PI / 2 * signf(m.turn)
	if e.has_meta("hurled"): e.remove_meta("hurled")
	e.move(dt, Vector2.ZERO, zone)
	e.kx = 0.0
	e.ky = 0.0
	if q < 1: return true
	if m.b.pf:
		e.remove_meta("spun")
		e.aggro = true
		_fling(m.w, e, m.b, d)
	else:
		m.back = d.back * m.w.get("k", 1.0) * Combat.control(e, "stun")
		m.t = 0.0
	return true


## What was thrown at you, going round.
static func _bends(w: Dictionary, b: Dictionary, d: Dictionary) -> void:
	var B: Dictionary = b.bend
	if not B.on: return
	var c := o(w)
	var k: float = w.get("k", 1.0)
	var by = b.by if _here(b.by) and has_rune(w, "seeking") else null
	var v := _dir(b.a)
	var run: float = d.speed * (1.0 if b.pf else .8) * b.e
	var r := 50.0
	var quarter := r * PI / 2 * (3 if b.pf and by != null else 1)      # (with Seeking it goes nearly all the way round, and back at whoever threw it)
	B.p = B.get("p", B.at)
	if run < quarter: B.at = c + _dir(b.a + B.way * run / r) * r
	elif b.pf:
		# out the other side, with all its strength
		B.on = false
		_throw(b.shot, B.at, B.at.direction_to(by.position if by != null else c - v * 240) * d.speed, d.far / d.speed, b.shot.dmg * k, w, by)      # (straight out behind you, not to one side)
		return
	else: B.at += -v * minf(1, 1.25 - (run - quarter) / d.drop) * d.speed * .8 * _dt
	if not b.pf:
		for e in _all(w):
			if run > quarter * .6 and Hits.touch(e, B.at.x, B.at.y, b.shot.r):
				B.on = false
				Combat.hit_enemy(e, b.shot.dmg * k, b.shot.el, Spells.ZERO, {"form": "orb", "no_proc": true})
				return
		if run > quarter + d.drop:
			B.on = false
			B.fell = b.e


# ---- sand that stays

## (Combat.hit_player) It stops this one by itself.
static func guarded(from: Dictionary) -> bool:
	if guard.is_empty() or guard.n <= 0 or Run.time > guard.till or guard.get("foe") != null: return false
	_guarded((Vector2(from.get("x", Run.P.x), from.get("y", Run.P.y - 1)) - Run.P.position).angle(), Run.P.position)
	return true


static func _guarded(a: float, at: Vector2) -> void:
	guard.n -= 1
	guard.stops.append([a, Run.time])
	if guard.n <= 0: guard.till = minf(guard.till, Run.time + .3)
	Sound.play("hit_sand", at)
	Run.txt(at.x, at.y - 26, "Blocked", "#fbe9bd")


# ---- your shape in the steam

static func _shape(w: Dictionary, b: Dictionary, d: Dictionary) -> void:
	if decoy.has("body") and is_instance_valid(decoy.body): decoy.body.free()
	var q := Body.new()
	q.team = "ally"
	q.position = o(w)
	q.storey = Run.P.storey
	q.hp = 1.0
	decoy = {"body": q, "p": q.position, "from": Run.time, "till": Run.time + d.stays * w.get("k", 1.0), "look": w.ang, "storey": w.storey, "pic": yours("cast1"), "hits": [], "seed": b.seed}


## (Creatures.update) Whom it goes for. A master is taken in for half as long.
static func bait(e: Enemy, q: Body) -> Body:
	if not is_instance_valid(decoy.get("body")) or Run.time > decoy.till or not Storeys.together(e, decoy.body): return q
	if e.tier == "boss" and Run.time - decoy.from > K("steam").stays / 2: return q
	return decoy.body if e.position.distance_to(decoy.p) < K("steam").fools else q


## (Creatures.update) It strikes at it.
static func fooled(q: Body, at: Vector2) -> void:
	if not decoy.is_empty() and is_same(q, decoy.body): decoy.hits.append([Run.time + .35, (at - decoy.p).angle()])


## (Spells.update_spells) What they throw at it is lost in it.
static func mist(p: Dictionary) -> bool:
	if decoy.is_empty() or Run.time > decoy.till or Vector2(p.x, p.y).distance_to(decoy.p) > p.r + 15: return false
	decoy.hits.append([Run.time, atan2(p.y - decoy.p.y, p.x - decoy.p.x)])
	return true


## Your outline in one of your poses, as Shade takes them.
static func yours(pose: String) -> Array:
	var t := Run.P.posed(pose)
	return [{"t": t, "x": Transform2D(PI / 2, Vector2.ONE * Player.SPR, 0, Vector2.ZERO), "r": Rect2(Vector2(-71, -72), t.get_size()), "k": 1.0, "from": Rect2()}]


# ---- the rest

## (Spells.cast_slot) Steel's: is this spell a critical? Only one.
static func sharp(form: String) -> bool:
	if form == "shield" or Run.time > edge: return false
	edge = -9.0
	return true


## (Traps.underfoot) Ice of yours under its feet.
static func slips(e: Enemy) -> bool: return ice.any(func(q): return q.p.distance_to(e.position) < q.R and Storeys.reaches(q.storey, e))

class_name Sickles
extends Node2D
## The three sickles (v0.180, docs/criaturas-noche.md; numbers in SickleData, words in SickleWords): three weasels that a healer brought up, alone on
## the Galecrag. She died last winter. The third does what she saw her do; the others cut, so that she has somebody to heal.
## One of the Hunts (its trail, signs and notes are theirs), but it only happens at night: you wait at the travellers' clearing, and they come inside
## one whirl of wind. One trips you, one cuts you, the last heals you, and sits down. Strike any of them, at any moment, and it is a fight; let them
## finish, and you can speak to them. Afterwards, if you did, they come to whoever is hurt up there at night: you too, once a night.
##
## w.state: "" / "come" / "trip" / "cut" / "heal" / "stay" / "fight" / "go". w.kind: "hunt" / "visit". w.they {who: Enemy}; while they are inside the
## whirl, or only visiting, they are pictures (w.ghosts). Save.d.adventurers: mine.sickles.down, those you have killed; tended, the last night they came.

static var w := {}
var _over: Node2D
var _roof: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SickleData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func is_it(e: Enemy) -> bool: return e.def.id == "sickles"
static func who(e: Enemy) -> String: return e.act.get("who", "pull")
static func hut(q: Array) -> Vector2: return sq(SickleData.HUT) + (Vector2(q[0], q[1]) * SickleData.T).rotated(SickleData.TURN)
static func hunting() -> bool: return on() and Adventurers.active("sickles")
static func kind_now() -> bool: return Hunts.end("sickles") == "alive"
static func calm(e: Enemy) -> bool: return is_it(e) and on() and w.state != "fight"
## In the middle of it with you.
static func busy() -> bool: return on() and w.kind == "hunt" and w.state != ""
static func they() -> Array: return w.they.values().filter(func(e): return is_instance_valid(e) and e.hp > 0) if on() else []
static func one(k: String) -> Enemy:
	var e = w.they.get(k) if on() else null
	return e if e != null and is_instance_valid(e) and e.hp > 0 else null


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.def.id != SickleData.ZONE: return
	w = {"world": world, "zone": zone, "state": "", "kind": "hunt", "s": 0.0, "wait": 0.0, "again": 0.0, "they": {}, "ghosts": {}, "at": Vector2.ZERO, "from": Vector2.ZERO, "to": Vector2.ZERO, "took": 0.0, "hp": 0.0,
		"seat": 0.0, "jar": {}, "bodies": [], "roof": 1.0, "drops": [], "lost": 0.0, "told": -99.0, "landed": false}
	for q in SickleData.WALLS: _wall(zone, hut([q[0], q[1]]), Vector2(q[2], q[3]) * SickleData.T)
	var v := Sickles.new()
	v.name = "Sickles"
	zone.add_child(v)


static func _wall(zone: Zone, p: Vector2, size: Vector2) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	b.position = p
	b.rotation = SickleData.TURN
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	zone.add_child(b)


func _ready() -> void:
	_over = _layer(7, func(): _draw_over())
	_roof = _layer(6, func(): if Sickles.w.roof > 0: AshArt.put(_roof, "crag/healerroof", Sickles.sq(SickleData.HUT), SickleData.TURN, 1.0, Color(1, 1, 1, Sickles.w.roof)))


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_index = z
	n.z_as_relative = false
	n.draw.connect(func(): if Sickles.on(): f.call())
	add_child(n)
	return n


func _process(_dt: float) -> void: if Sickles.on(): for n in [self, _over, _roof]: n.queue_redraw()


# ---------------------------------------------------------------- they come

static func _to(s: String) -> void:
	w.state = s
	w.s = 0.0
	w.landed = false


## Is it a night and a moment for them?
static func _waiting() -> bool:
	return hunting() and Daytime.night() and Run.P.hp > 0 and Run.fight <= 0 and w.again <= 0 and Run.P.position.distance_to(sq(SickleData.FIRE)) < SickleData.WAIT_R


static func _hurt() -> bool:
	var P := Run.P
	return kind_now() and Daytime.night() and P.hp > 0 and P.hp < P.max * SickleData.HURT and Run.fight <= 0 and int(Adventurers._of("tended", -1)) != Daytime.day() and P.hop.is_empty()


static func _come(kind: String) -> void:
	w.kind = kind
	var P := Run.P
	w.to = P.position + Vector2(110, -20)
	if w.zone.bad_step(w.to, 20): w.to = P.position + Vector2(-110, -20)
	w.from = P.position + SickleData.FAR_OFF
	w.at = w.from
	var down := _down()
	w.ghosts = {}
	for k in SickleData.WHO: if kind == "visit" or not down.has(k): w.ghosts[k] = {"p": w.from, "a": 0.0}
	Sound.play("hit_wind", w.to, -4, .7)
	_to("come")


static func _down() -> Array: return Adventurers.mine("sickles").get("down", []) if Adventurers.active("sickles") else []


## Out of the whirl, one here and another there.
static func _step_out() -> void:
	var P := Run.P
	var out := P.position.direction_to(w.to).angle()
	for k: String in w.ghosts:
		var p := Adventurers._free(w.to + Vector2.from_angle(out + {"pull": PI, "cut": -1.3, "jar": 1.3}[k]) * 26, 14)
		var e := Enemy.make("sickles", p, int(Rules.zone_levels(SickleData.ZONE)[0]) + int(HuntData.HUNTS.sickles.lv), "elite")
		e.r = SickleData.R
		e.act = {"who": k, "do": "", "t": 0.0, "ph": randf() * 2, "R": NightFoeData.FAR, "side": 1 if randf() < .5 else -1, "round": 0.0, "h": 0.0, "hp": -1.0, "wait": 1.0, "tend": 3.0, "off": 0.0}
		e.rotation_face = (P.position - p).angle()
		w.world.add_creature(e)
		w.they[k] = e
	w.ghosts = {}
	Bestiary.met("sickles")
	if _down().is_empty(): _to("trip")
	else: _fight()


static func _go_off() -> void:
	w.at = Vector2.ZERO
	var n := 0
	for k in w.they:
		var e = w.they[k]
		if e == null or not is_instance_valid(e) or e.hp <= 0: continue
		w.ghosts[k] = {"p": e.position, "a": e.rotation_face}
		w.at += e.position
		n += 1
		NightFoes.drop(e)
		Run.E.erase(e)
		e.queue_free()
	for k in w.ghosts: if n == 0: w.at = w.ghosts[k].p
	if n > 0: w.at /= n
	w.they = {}
	w.from = w.at
	w.to = w.at - Vector2(SickleData.FAR_OFF.x, -SickleData.FAR_OFF.y)
	w.again = SickleData.AGAIN
	Sound.play("hit_wind", w.at, -4, .8)
	_to("go")


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	var P := Run.P
	var inside: Vector2 = (P.position - sq(SickleData.HUT)).rotated(-SickleData.TURN) / SickleData.T
	w.roof = move_toward(w.roof, 0.0 if absf(inside.x) < 2.7 and absf(inside.y) < 2.2 else 1.0, dt * 3.5)
	w.s += dt
	w.again = maxf(0, w.again - dt)
	for q in w.drops: q.t -= dt
	w.drops = w.drops.filter(func(q): return q.t > 0)
	match w.state:
		"":
			var due := "hunt" if _waiting() else "visit" if _hurt() else ""
			w.wait = w.wait + dt if due != "" else 0.0
			if w.wait > (SickleData.WAIT if due == "hunt" else SickleData.SETTLED):
				w.wait = 0.0
				_come(due)
		"come":
			var k := smoothstep(0, 1, w.s / SickleData.COMES)
			w.at = w.from.lerp(w.to, k) + Vector2(0, sin(k * PI * 2) * 40)
			if w.s >= SickleData.COMES:
				if w.kind == "hunt": _step_out()
				else: _to("heal")
		"trip", "cut", "heal": _their_way(dt)
		"stay":
			for e in they(): _sit(e, dt)
			if w.s > SickleData.STAY or not Daytime.night(): _go_off()
			elif P.position.distance_to(w.to) > SickleData.LEFT: _left()
		"fight": _still_there(dt)
		"go":
			var k: float = w.s / SickleData.GOES
			w.at = w.from.lerp(w.to, k * k)
			if k >= 1:
				w.ghosts = {}
				_to("")
	w.hp = P.hp
	if not w.jar.is_empty():
		w.jar.p += w.jar.v * dt
		w.jar.v *= exp(-3.4 * dt)
		w.jar.a += w.jar.v.length() * dt * .05
		w.jar.t += dt


## What they do to everybody, one after another. Nobody is angry here.
static func _their_way(dt: float) -> void:
	var P := Run.P
	if w.kind == "visit": return _visiting(dt)
	if P.hp <= 0 or P.position.distance_to(w.to) > SickleData.LEFT or not Daytime.night(): return _left()
	for e: Enemy in they():
		e.aggro = false
		if e.hp < e.max - .5: return _fight()
	var e := one({"trip": "pull", "cut": "cut", "heal": "jar"}[w.state])
	if e == null: return _fight()
	for o in they(): if o != e: _sit(o, dt)
	var d := P.position.distance_to(e.position)
	match w.state:
		"trip":
			if e.act.do == "" and _nears(e, dt, 92): _shove(e)
			elif e.act.do == "shove" and _shoving(e, dt): _to("cut")
		"cut":
			if e.act.do == "" and _nears(e, dt, 72): NightFoes._cuts(e, (P.position - e.position).angle())
			elif e.act.do == "cut" and NightFoes._weasel(e, dt, w.zone, P) and e.act.do == "off":
				e.act.do = ""
				_to("heal")
		"heal":
			if e.act.do == "":
				if d < SickleData.NEAR_IT + 4 or _nears(e, dt, SickleData.NEAR_IT): _do(e, "heal")
			else:
				e.act.t += dt
				e.move(dt, Vector2.ZERO, w.zone)
				if e.act.t >= SickleData.HEAL_AT and not w.landed:
					w.landed = true
					var lost := minf(w.took, P.max * SickleData.HEAL_YOU)
					if d > SickleData.NEAR_IT * 2.2: return _do(e, "")
					if P.hp > P.max - 1 or lost < 1: Run.toast(T(SickleWords.NOTHING), Color("#e8dcc0"))
					else:
						_mend(P, maxf(lost, P.max * .1))
						Run.toast(T(SickleWords.HEALED), Color("#cfe8b0"))
				if e.act.t >= SickleData.HEAL_T:
					_do(e, "")
					w.to = P.position
					w.seat = (e.position - P.position).angle()
					_to("stay")
	w.took += maxf(0, w.hp - P.hp) if w.hp > 0 else 0.0


static func _do(e: Enemy, what: String) -> void: e.act.merge({"do": what, "t": 0.0}, true)


## (To within so much of you. True: there.)
static func _nears(e: Enemy, dt: float, by: float) -> bool:
	var to := Run.P.position - e.position
	e.act.ph += dt
	if to.length() <= by:
		e.move(dt, Vector2.ZERO, w.zone)
		return true
	e.move(dt, Creatures.steer(e, to.normalized(), w.zone) * SickleData.PACE * Combat.speed_factor(e, true), w.zone)
	return false


static func _mend(b: Body, n: float) -> void:
	b.hp = minf(b.max, b.hp + n)
	Run.txt(b.x, b.y - 40, T(SickleWords.MENDED).format({"n": roundi(n)}), Color("#a8e06a"), true)
	Sound.play("hit_plant", b.position, -4, 1.3)
	for i in 9: w.drops.append({"p": b.position + Vector2.from_angle(TAU * i / 9) * (10 + 12 * OrbFX.rnd(i)), "t": .9 + .3 * OrbFX.rnd(i + 4), "n": i})


## In a row beside you, looking at you.
static func _sit(e: Enemy, dt: float) -> void:
	var P := Run.P
	var i: int = SickleData.WHO.find(who(e)) - 1
	var away: Vector2 = (e.position - P.position).normalized()
	if w.state == "stay": away = Vector2.from_angle(w.seat)
	var to: Vector2 = w.to + away * 104 + away.orthogonal() * i * 42 - e.position if w.state == "stay" else away * maxf(0, 150 - e.position.distance_to(P.position))
	if to.length() < 14: to = Vector2.ZERO
	if to != Vector2.ZERO: e.act.ph += dt
	e.move(dt, Creatures.steer(e, to.normalized(), w.zone) * minf(SickleData.PACE * .7, to.length() * 4) if to != Vector2.ZERO else Vector2.ZERO, w.zone)


static func _left() -> void:
	if w.told < w.s + Run.time - 30:
		w.told = Run.time
		Run.toast(T(SickleWords.GONE), Color("#cfd8e0"))
	_go_off()


## They have come to heal you, no more: nobody to strike, and gone at once.
static func _visiting(_dt: float) -> void:
	var P := Run.P
	if P.hp <= 0 or Run.fight > 0: return _go_off()
	var by := P.position + Vector2(36, -6)
	for k in w.ghosts:
		var g: Dictionary = w.ghosts[k]
		var at: Vector2 = by if k == "jar" else P.position + Vector2(120, -46 if k == "pull" else 44)
		g.p = g.p.lerp(at, .14)
		g.a = (P.position - g.p).angle()
	if w.s >= SickleData.HEAL_AT and not w.landed:
		w.landed = true
		_mend(P, P.max * SickleData.TENDS)
		var d := Adventurers._d()
		if not d.has("tended"): Run.toast(T(SickleWords.TENDED), Color("#cfe8b0"))
		d.tended = Daytime.day()
		Save.save()
	if w.s >= SickleData.HEAL_T + .3: _go_off()


# ---------------------------------------------------------------- the one that trips

static func _shove(e: Enemy) -> void:
	_do(e, "shove")
	var ang := (Run.P.position - e.position).angle()
	e.cast_ang = ang
	e.cast_at = Run.time
	e.cast_len = SickleData.TRIP_WARN
	NightFoes._last_cut = Run.time
	NightFoes.mark(e, {"kind": "line", "t": SickleData.TRIP_WARN, "el": "wind", "form": "strike", "dmg": NightFoes.dmg_of(e) * SickleData.TRIP}).merge({"x2": e.x + cos(ang) * SickleData.TRIP_LEN, "y2": e.y + sin(ang) * SickleData.TRIP_LEN, "w": SickleData.TRIP_W}, true)
	e.act.was = Run.P.hp
	Sound.play("latch", e.position, -8, 1.2)


## True: it is over.
static func _shoving(e: Enemy, dt: float) -> bool:
	var P := Run.P
	var W := SickleData.TRIP_WARN
	if StoneArt.dazed(e) and e.act.t < W:
		NightFoes.drop(e)
		e.move(dt, Vector2.ZERO, w.zone)
		return false
	e.act.t += dt
	var s = e.act.get("tele")
	var left: float = W - e.act.t
	if left > .25:
		e.cast_ang = lerp_angle(e.cast_ang, (P.position - e.position).angle(), 1 - exp(-dt * 8))
		if s != null and not s.has("stray"): s.merge({"x": e.x, "y": e.y, "x2": e.x + cos(e.cast_ang) * SickleData.TRIP_LEN, "y2": e.y + sin(e.cast_ang) * SickleData.TRIP_LEN}, true)
	e.move(dt, NightFoes._spring(e, w.zone) * 54 / .16 if left > 0 and left < .16 else Vector2.ZERO, w.zone)
	if left > 0: e.act.was = P.hp
	elif not e.act.get("done", false) and P.hp < e.act.was - .5:
		# you go down, and the one that cuts was waiting for it
		e.act.done = true
		Combat.stun_e(P, SickleData.DOWN)
		Run.txt(P.x, P.y - 44, T(SickleWords.TRIPPED), Color("#ffcf8a"), true)
		var c := one("cut")
		if c != null and w.state == "fight" and c.act.do in ["", "off"]:
			_do(c, "")
			c.act.merge({"R": NightFoeData.CLOSE, "round": NightFoeData.TIRES + 1}, true)
			NightFoes._last_cut = -9.0
	if e.act.t < W + .5: return false
	e.act.merge({"do": "", "t": 0.0, "tele": null, "done": false, "wait": SickleData.TRIPS}, true)
	return true


# ---------------------------------------------------------------- the fight

static func _fight() -> void:
	if w.state == "fight": return
	for e: Enemy in they():
		e.aggro = true
		if e.act.do in ["heal"]: _do(e, "")
	_to("fight")


## A spell of yours has landed on one of them (Hunts.struck).
static func struck(e: Enemy, el: String) -> void:
	if not on(): return
	if w.state in ["trip", "cut", "heal", "stay"]: _fight()
	if who(e) != "jar": return
	if e.act.do == "heal" and w.state == "fight" and e.act.t < SickleData.HEAL_AT:
		_do(e, "")
		e.act.tend = SickleData.TEND * .7
		Run.txt(e.x, e.y - 44, T(SickleWords.STOPPED), Color("#ffe0a0"), true)
		Bestiary._fact(e, "stopped")
	if el == "wind" and w.jar.is_empty():
		var u: Vector2 = Run.P.position.direction_to(e.position)
		w.jar = {"p": e.position, "v": u * SickleData.JAR_FLIES * 3.4, "a": 0.0, "t": 0.0}
		e.act.off = SickleData.JAR_LOST
		if e.act.do == "heal": _do(e, "")
		Run.txt(e.x, e.y - 44, T(SickleWords.JAR_OFF), Color("#a8e06a"), true)
		Bestiary._fact(e, "jar")


## Creatures: True, it has thought for itself, and moved.
static func mind(e: Enemy, dt: float) -> bool:
	if not on(): return false
	if w.state != "fight": return true      # (they are moved from here: _their_way)
	e.aggro = true
	# (hurt, with the jar on its way: it keeps still for her)
	e.act.held = maxf(0, float(e.act.get("held", 0.0)) - dt)
	if e.act.held > 0 and e.act.do == "":
		e.move(dt, Vector2.ZERO, w.zone)
		return true
	match who(e):
		"pull": _puller(e, dt)
		"cut": if not NightFoes._weasel(e, dt, w.zone, Run.P): e.move(dt, Creatures.steer(e, e.position.direction_to(Run.P.position), w.zone) * SickleData.PACE * Combat.speed_factor(e, true), w.zone)
		"jar": _healer(e, dt)
	return true


static func _puller(e: Enemy, dt: float) -> void:
	var P := Run.P
	if e.act.do == "shove":
		_shoving(e, dt)
		return
	if StoneArt.dazed(e): return e.move(dt, Vector2.ZERO, w.zone)
	e.act.wait -= dt
	var f := Combat.speed_factor(e, true)
	var to := P.position - e.position
	var in_: bool = e.act.wait <= 0
	if in_ and to.length() < 100 and f > 0 and P.hp > 0 and Run.time - NightFoes._last_cut > NightFoeData.APART: return _shove(e)
	var way: Vector2 = to if in_ and to.length() > 84 else P.position + Vector2.from_angle((-to).angle() + e.act.side * .55) * SickleData.RIM - e.position
	var v := Creatures.steer(e, way.normalized(), w.zone)
	if v == Vector2.ZERO or v.dot(way.normalized()) < -.2: e.act.side = -e.act.side
	e.act.ph += dt * f
	e.move(dt, v * SickleData.PACE * f, w.zone)


static func _healer(e: Enemy, dt: float) -> void:
	var P := Run.P
	e.act.tend -= dt
	e.act.off = maxf(0, e.act.off - dt)
	if StoneArt.dazed(e):
		if e.act.do == "heal": _do(e, "")
		return e.move(dt, Vector2.ZERO, w.zone)
	var f := Combat.speed_factor(e, true)
	var others := they().filter(func(o): return o != e)
	var to := Vector2.ZERO
	if e.act.do == "heal":
		var o = one(e.act.get("whom", ""))
		e.act.t += dt
		if o != null and o.act.do == "": o.act.held = .2
		if o == null and not e.act.get("dead", false): _do(e, "")
		elif o != null and e.act.t >= SickleData.HEAL_AT and e.act.t - dt < SickleData.HEAL_AT and o.position.distance_to(e.position) < SickleData.NEAR_IT * 3: _mend(o, o.max * SickleData.MENDS)
		if e.act.t >= SickleData.HEAL_T:
			_do(e, "")
			e.act.tend = SickleData.TEND - SickleData.HEAL_T
		return e.move(dt, Vector2.ZERO, w.zone)
	if not w.jar.is_empty():
		# after her jar, before anything
		to = w.jar.p - e.position
		if to.length() < 24 and w.jar.t > .8:
			w.jar = {}
			Sound.play("latch", e.position, -4, 1.4)
	elif others.is_empty() and not w.bodies.is_empty():
		# nobody left to heal: from one to the other of them, all the same
		var b: Vector2 = w.bodies[int(Run.time / 5.0) % w.bodies.size()].p
		to = b + Vector2(30, 0) - e.position
		if to.length() < 14:
			e.act.dead = true
			return _do(e, "heal")
	else:
		var worst = null
		for o in others: if o.hp < o.max * .97 and (worst == null or o.hp / o.max < worst.hp / worst.max): worst = o
		if worst != null and e.act.tend <= 0 and e.act.off <= 0:
			to = worst.position - e.position
			if to.length() < 210 and worst.act.do == "": worst.act.held = .2
			if to.length() < SickleData.NEAR_IT + 14:
				e.act.whom = who(worst)
				return _do(e, "heal")
		else:
			var away := e.position - P.position
			if away.length() < SickleData.KEEPS - 30: to = away
			elif away.length() > SickleData.KEEPS + 90: to = -away
			else: to = away.orthogonal() * e.act.side * .5
	if to == Vector2.ZERO: return e.move(dt, Vector2.ZERO, w.zone)
	e.act.ph += dt * f
	var v := Creatures.steer(e, to.normalized(), w.zone)
	if v == Vector2.ZERO: e.act.side = -e.act.side
	e.move(dt, v * SickleData.PACE * f * (.8 if others.is_empty() else 1.0), w.zone)


static func _still_there(dt: float) -> void:
	var left := they()
	if left.is_empty(): return
	var P := Run.P
	var far: bool = left.all(func(e): return e.position.distance_to(P.position) > 800)
	w.lost = w.lost + dt if far or P.hp <= 0 else 0.0
	if left.size() == 1 and who(left[0]) == "jar" and w.told < Run.time - 20:
		w.told = Run.time
		Run.toast(T(SickleWords.ALONE), Color("#cfd8e0"))
	if w.lost < 1.5 and Daytime.night(): return
	if left.size() == 1 and who(left[0]) == "jar" and P.hp > 0: _end("dead")
	_go_off()


## (Hunts.fell)
static func fell(e: Enemy) -> void:
	if not on(): return
	var k := who(e)
	w.bodies.append({"p": e.position, "a": e.rotation_face, "who": k})
	w.they.erase(k)
	if k == "jar": w.jar = {}
	if not Adventurers.active("sickles"): return
	var m := Adventurers.mine("sickles")
	if not m.has("down"): m.down = []
	if not m.down.has(k): m.down.append(k)
	if they().filter(func(o): return o != e).is_empty(): _end("dead")
	Save.save()


static func _end(how: String) -> void:
	if how == "alive": Karma.shift(HuntData.KARMA)
	Hunts._over("sickles", how)
	Save.save()


# ---------------------------------------------------------------- talking to them, and about them

static func near(p: Vector2) -> String:
	return "adv:three" if on() and w.state == "stay" and hunting() and they().any(func(e): return e.position.distance_to(p) < SickleData.BY) else ""


static func talk(close: Callable, reopen: Callable) -> Dictionary:
	var W := SickleWords
	var n := {"name": W.NAME, "role": "", "c": "#d9c39a"}
	w.s = 0.0
	var next := func(box: Dictionary):
		Run.dialog_next = box
		reopen.call()
	var last := func(): next.call(Quests._say(n, T(W.HURT), [{"label": T(W.GO), "fn": func():
		_end("alive")
		_go_off()
		close.call()}]))
	var ask := [{"label": T(W.Q_HURT), "fn": last}]
	if _saw(4): ask.push_front({"label": T(W.Q_HERS), "fn": func(): next.call(Quests._say(n, T(W.HERS), [{"label": T(W.Q_HURT), "fn": last}]))})
	return Quests._say(n, T(W.STAND), [{"label": T(W.Q_WHY), "fn": func(): next.call(Quests._say(n, T(W.WHY), ask + [{"label": T(W.LEAVE), "fn": close}]))}, {"label": T(W.LEAVE), "fn": close}])


## Which of the signs you have looked at (3, inside her hut; 4, the stones behind it).
static func _saw(i: int) -> bool:
	var s: Array = Adventurers.mine("sickles").get("signs", []) + Adventurers._of("hut", [])
	return s.has(i) or s.has(float(i))


static func asks(id: String, n: Dictionary, _close: Callable, reopen: Callable) -> Array:
	if not id in ["hesper", "dagny"] or not (_saw(3) or _saw(4)): return []
	var W := SickleWords
	var bye := [{"label": T(KiteWords.BYE), "fn": _close}]
	var d := Adventurers._d()
	var told: Array = d.get("aslaug", [])
	var out := []
	var say := func(q: String, s: String, key: String) -> Dictionary: return {"label": T(q), "fn": func():
		d.aslaug = d.get("aslaug", []) + [key]
		Run.dialog_next = Quests._say(n, T(s), bye)
		Save.save()
		reopen.call()}
	if _saw(4) and not told.has(id + "-dead"): out.append(say.call(W.Q_DEAD, W.HESPER_DEAD if id == "hesper" else W.DAGNY_DEAD, id + "-dead"))
	if not told.has(id): out.append(say.call(W.Q_HUT, W.HESPER if id == "hesper" else W.DAGNY, id))
	return out


# ---------------------------------------------------------------- how it looks

static func now(e: Enemy) -> int:
	var id: String = SickleData.SHEET[who(e)]
	var t: float = e.act.t
	match String(e.act.do):
		"cut": return ForgeFoes.at(id, "cut", maxf(0, t - NightFoeData.WARN + WaterFoes.strikes(id, "cut") + .005))
		"shove": return ForgeFoes.at(id, "shove", maxf(0, t - SickleData.TRIP_WARN + WaterFoes.strikes(id, "shove") + .005))
		"heal": return ForgeFoes.at(id, "heal", t)
	if StoneArt.dazed(e): return ForgeFoes.at(id, "idle", 0.0)
	if e.velocity.length() < 10: return ForgeFoes.at(id, "look" if on() and w.state == "stay" else "idle", Run.time + e.hx)
	return ForgeFoes.at(id, "walk", e.act.ph)


static func draw_it(e: Enemy) -> void:
	if not StoneArt.dazed(e):
		var to := (Run.P.position - e.position).angle()
		if e.act.do in ["cut", "shove"]: to = e.cast_ang
		elif e.act.do == "heal" and w.state == "fight":
			var o = one(e.act.get("whom", ""))
			if o != null: to = (o.position - e.position).angle()
			elif not w.bodies.is_empty(): to = PI
		elif e.velocity.length() > 8: to = e.velocity.angle()
		e.rotation_face = lerp_angle(e.rotation_face, to, 1 - exp(-e.get_process_delta_time() * 12))
	var id: String = SickleData.SHEET[who(e)]
	ForgeFoes.paint(e, id, now(e), Vector2(-4, -26) * Artifacts.lift(e), e.rotation_face + Traps.spin(e) + PI / 2, Vector2.ONE * SickleData.SCALE, "sicklebare" if who(e) == "jar" and on() and not w.jar.is_empty() else "")


## One of them where there is no creature: in the whirl, come to see you, or dead.
static func _ghost(ci: CanvasItem, k: String, n: int, p: Vector2, turn: float, tint := Color.WHITE, high := 0.0) -> void:
	var id: String = SickleData.SHEET[k]
	var t := ForgeFoes.pic(id)
	var from := ForgeFoes.cell(id, n)
	var m := SickleData.SCALE * SickleData.T / ForgeFoes.px(id)
	var box := Rect2(-from.size / 2, from.size)
	ci.draw_set_transform(p + Vector2(4, 6), turn, Vector2.ONE * m)
	ci.draw_texture_rect_region(t, box, from, Color(0, 0, 0, .28 * tint.a))
	ci.draw_set_transform(p - Vector2(0, high), turn, Vector2.ONE * m)
	ci.draw_texture_rect_region(t, box, from, tint)
	ci.draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if not on(): return
	if Run.P.position.distance_to(sq(SickleData.HUT)) < 1500: _hut()
	for b in w.bodies: _ghost(self, b.who, ForgeFoes.at(SickleData.SHEET[b.who], "idle", 0), b.p, b.a + PI / 2, Color(.62, .6, .62))


func _hut() -> void:
	AshArt.put(self, "crag/healer", sq(SickleData.HUT), SickleData.TURN)
	# her jars: empty, until somebody has a use for them again
	for i in SickleData.JARS.size(): _jar(self, hut(SickleData.JARS[i]), 5.6 + 1.2 * OrbFX.rnd(i), i % 3 != 1 and kind_now())
	# the stones, and one more jar where her head would be
	var m := hut(SickleData.MOUND)
	var g := HuntArt
	g._blot(self, m, 44, Color(.24, .18, .12, .55), 6)
	for i in 6: for s in [-1, 1]:      # (scratched together, by small paws)
		var a := OrbFX.rnd(i * 3 + s) * .5 + (0.0 if s > 0 else PI)
		for t in 3: draw_line(m + Vector2(s * (30 + 5 * OrbFX.rnd(i)), -34 + i * 13 + t * 3.4), m + Vector2(s * (30 + 5 * OrbFX.rnd(i)), -34 + i * 13 + t * 3.4) + Vector2.from_angle(a) * 14, Color(.15, .10, .07, .6), 1.6, true)
	for i in 19:
		var y := -32 + (i % 7) * 10.6 + 3 * OrbFX.rnd(i)
		var x := (-13 + (i / 7) * 13) * (1.0 if absf(y) < 24 else .6) + 4 * OrbFX.rnd(i + 30)
		g._rock(self, m + Vector2(x, y), 6.5 + 2.6 * OrbFX.rnd(i + 9), i)
	_jar(self, m + Vector2(2, -50), 6.5, kind_now())


static func _jar(ci: CanvasItem, p: Vector2, r: float, full: bool) -> void:
	ci.draw_circle(p + Vector2(1.6, 2.4), r, Color(0, 0, 0, .3), true, -1, true)
	ci.draw_circle(p, r, HuntArt.INK, true, -1, true)
	ci.draw_circle(p, r - 1.4, Color("#7fb07a") if full else Color("#c2cfc6"), true, -1, true)
	ci.draw_circle(p, r * .5, Color("#5c9560") if full else Color("#8d9c94"), true, -1, true)
	ci.draw_circle(p - Vector2(r, r) * .36, r * .2, Color("#f4fbf4"), true, -1, true)


func _draw_over() -> void:
	if not w.jar.is_empty(): _jar(_over, w.jar.p, 7.5, true)
	for q in w.drops:
		var k: float = 1 - q.t
		var p: Vector2 = q.p + Vector2(sin(q.n + k * 5) * 5, -26 * k)
		var s := 4.2 * minf(1, q.t * 2)
		for a in [0.0, PI / 2]:      # (a green cross: herbs)
			_over.draw_line(p - Vector2.from_angle(a) * s * 1.4, p + Vector2.from_angle(a) * s * 1.4, Color("#23401c"), s * 1.2, true)
		for a in [0.0, PI / 2]: _over.draw_line(p - Vector2.from_angle(a) * s, p + Vector2.from_angle(a) * s, Color("#a8e06a"), s * .7, true)
	if w.ghosts.is_empty(): return
	if w.state == "heal":
		for k in w.ghosts:
			var g: Dictionary = w.ghosts[k]
			_ghost(_over, k, ForgeFoes.at(SickleData.SHEET[k], "heal" if k == "jar" else "look", w.s), g.p, g.a + PI / 2)
		return
	# one whirl, and the three going round inside it
	var gone: float = clampf(1 - (w.s / SickleData.GOES - .75) * 4, 0, 1) if w.state == "go" else 1.0
	var fx := OrbFX.on(_over)
	fx.square(OrbFX.WHIRL, "wind", w.at, SickleData.WHIRL * (.9 + .1 * sin(Run.time * 9)), 0, 1, 7, Run.time, 0, 1, gone)
	var i := 0
	for k in w.ghosts:
		var a := Run.time * 11 + TAU * i / 3.0
		_ghost(_over, k, ForgeFoes.at(SickleData.SHEET[k], "spin", Run.time + i * .2), w.at + Vector2.from_angle(a) * SickleData.RING, a + PI, Color(1, 1, 1, gone), 8)
		i += 1

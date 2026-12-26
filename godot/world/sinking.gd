class_name Sinking
## The Saltmarsh's first quest, "The sinking road" (v0.123, docs/zona-marisma-misiones.md; places and numbers in SinkingData, words
## in SinkingWords, who says what in SinkingTalk, how it looks in SinkingArt): a cart of salt goes out along the causeway, the fog comes
## down, and there are three lights in it. You can only follow one at a time, and the one you leave for last has already happened
## when you come back.
##
## Save.d.marsh.state: "" nobody has asked you; "asked" the cart waits in the village; "tell" Sanna wants to know; "done".
## The road itself is one go: nothing of it is kept until it is over (if you fall, or leave, the cart turns back).

## What is going on: {world, zone, route, at, long, gives, cart, road: {} or {...}}.
static var w := {}
static var _full = null

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SinkingData.T
static func _d() -> Dictionary:
	var d = Save.d.get("marsh")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.marsh = {}
	Save.d.marsh.merge({"state": "", "tries": 0, "last": "", "salt": "", "marl": true, "perkin": true, "sunk": false, "melted": false, "ice": false, "corbin": false})
	_full = Save.d.marsh
	return Save.d.marsh
static func state() -> String: return _d().state
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
## Out on the causeway with the cart.
static func out() -> bool: return on() and not w.road.is_empty()
static func phase() -> String: return w.road.phase if out() else ""
static func foggy() -> bool: return on() and w.fog > .5
static func helped() -> bool:
	var st = Troubles.state("cartmud")
	return st != null and st.state == "done" and not st.get("razed", false)
## Sanna has not opened her door to you.
static func behind(id: String) -> bool: return id == "sanna" and state() == "" and not helped() and on()
static func called(n: Dictionary) -> String: return SinkingWords.VOICE if behind(n.id) else n.name


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != SinkingData.ZONE: return
	var q: Dictionary = zone.map.quest
	var way := PackedVector2Array()
	for i in range(0, q.route.size(), 2): way.append(Vector2(q.route[i], q.route[i + 1]))
	var at := [0.0]
	for i in range(1, way.size()): at.append(at[-1] + way[i - 1].distance_to(way[i]))
	w = {"world": world, "zone": zone, "route": way, "at": at, "long": at[-1], "gives": q.gives, "road": {}, "fog": 0.0, "white": 0.0, "fall": {}, "plates": [], "lift": false, "t": 0.0, "rows": []}
	w.box = Rect2(point(q.gives[0]), Vector2.ZERO).expand(point(q.gives[1])).expand(point(q.gives[2])).grow(90)
	var d := _d()
	var lvl := int(Rules.zone_levels(zone.id)[0]) + 2
	for id in SinkingData.CREW:
		if (id == "marl" and not d.marl) or (id == "perkin" and not d.perkin) or ReedNight.taken(zone.id) or Beacon.taken(zone.id) or ReedNight.lost(id): continue
		var post: Array = SinkingData.CREW[id]
		var m := Mates.add(world, Mate.make(id, sq(post), Mate.pic(id, ""), lvl))
		m.look = deg_to_rad(post[2])
		m.set_meta("look", m.look)
	if state() in ["", "asked"] or d.salt == "ship": _cart(SinkingData.START * SinkingData.T)
	elif d.salt == "men": _cart_lost()
	else:
		_cart(SinkingData.SUNK_CART * SinkingData.T)
		w.cart.set_meta("sunk", true)
	SinkingArt.lay(zone)


static func _cart(s: float) -> void:
	if not w.has("cart"):
		var m := Mate.make("salt", point(s), null, 1)
		m.kind = "cart"
		m.r = 34.0
		m.z_index = -1
		w.cart = Mates.add(w.world, m)
	w.s = s
	w.roll = 0.0
	w.cart.position = point(s)
	w.cart.look = along(s).angle()


static func _cart_lost() -> void:
	_cart(0.0)
	w.cart.position = sq(SinkingData.CART_LOST)
	w.cart.look = deg_to_rad(SinkingData.CART_LOST[2])
	w.ruts = true


# ---------------------------------------------------------------- the way

static func point(s: float) -> Vector2:
	var at: Array = w.at
	s = clampf(s, 0, w.long)
	var i := clampi(at.bsearch(s), 1, at.size() - 1)
	return w.route[i - 1].lerp(w.route[i], (s - at[i - 1]) / maxf(.001, at[i] - at[i - 1]))
static func along(s: float) -> Vector2: return (point(s + 14) - point(s - 14)).normalized()
static func where_on(p: Vector2) -> float:
	var best := 0.0
	var bd := INF
	for i in range(1, w.route.size()):
		var q := Geometry2D.get_closest_point_to_segment(p, w.route[i - 1], w.route[i])
		if q.distance_to(p) < bd:
			bd = q.distance_to(p)
			best = w.at[i - 1] + w.route[i - 1].distance_to(q)
	return best


## The part of the causeway that is under the water by now: from where to where, or [] while it all stands.
static func fallen() -> Array:
	var near: bool = w.fall.has("near") or _d().melted
	var far: bool = w.fall.has("far") or _d().sunk
	return [w.gives[0] if near else w.gives[1], w.gives[2]] if far else []
## The spare planks lie across (since there is a hole, but for the first moments).
static func bridged() -> bool: return not fallen().is_empty() and (not w.fall.has("far") or w.fall.has("planks"))


## What the tide asks (world/tide.gd): is there no road here any more; and is there ice of hers under you.
static func gone(p: Vector2) -> bool:
	if not on() or not w.box.has_point(p): return false
	var f := fallen()
	if f.is_empty(): return false
	var s := where_on(p)
	return s > f[0] and s < f[1] and not (bridged() and point(s).distance_to(p) < 34)
static func frozen(p: Vector2) -> bool:
	if not on() or w.plates.is_empty(): return false
	return w.plates.any(func(k): return k.k > .3 and k.p.distance_to(p) < SinkingData.PLATE)


# ---------------------------------------------------------------- setting out

static func begin() -> void:
	# (whoever lay about by the road has the fog too, and other things to do)
	for e: Enemy in Run.E:
		if e.trouble == "" and e.camp == "" and e.tier != "boss" and e.position.distance_to(point(where_on(e.position))) < 1000:
			e.no_death = true
			e.hp = 0
	w.road = {"phase": "go", "t": 0.0, "stop": SinkingData.STOP * SinkingData.T, "said": {}, "solved": [], "foes": []}
	Tide.set_high(false)
	Mates.by("tilde").say(T(SinkingWords.WALK["42"][1]), true)


static func say(id: String, s: String) -> void:
	var m := Mates.by(id)
	if m != null and m.standing(): m.say(s, true)
static func _once(key: String, every := 1e9) -> bool:
	if w.road.t - float(w.road.said.get(key, -1e9)) < every: return false
	w.road.said[key] = w.road.t
	return true


static func _go(m: Mate, p: Vector2, run := 130.0) -> void:
	var d := m.position.distance_to(p)
	if d < 10:
		if m.mind != "push": m.mind = "stay"
		m.home = m.position
		return
	m.mind = "go"
	m.sp = MateData.RUN if d > run else MateData.WALK
	m.to = [p]
	m.home = p      # (and there they stay, once there)


## Along the causeway to there, and not across the water.
static func _walk_to(m: Mate, s: float) -> void:
	var from := where_on(m.position)
	var by := signf(s - from)
	if absf(s - from) < 12: return _go(m, point(s))
	m.mind = "go"
	m.sp = MateData.RUN
	m.to = []
	var k := from + by * 40
	while (s - k) * by > 0:
		m.to.append(point(k))
		k += by * 40
	m.to.append(point(s))
	m.home = point(s)


## The cart rolls on by this much.
static func _roll(by: float) -> void:
	w.s += by
	w.cart.position = point(w.s)
	w.cart.look = along(w.s).angle()
	w.roll += by
	if int(w.roll / 90) != int((w.roll - by) / 90): Sound.play("creak", w.cart.position, -9, randf_range(.6, .9))


## Tilde and Marl behind it, the boy ahead with the lantern. How many hands are on it.
static func _crew(pushing: bool) -> int:
	var u := along(w.s)
	var hands := 0
	for q in [["tilde", -13.0], ["marl", 13.0]]:
		var m := Mates.by(q[0])
		if m == null: continue
		var place := point(w.s - 66) + u.orthogonal() * float(q[1])
		if m.position.distance_to(place) < 18 and pushing:
			m.mind = "push"
			m.position = place
			m.look = u.angle()
			hands += 1
		elif not pushing and m.mind == "push":
			m.mind = "stay"
			m.home = m.position
		elif pushing and m.position.distance_to(place) > 160: _walk_to(m, w.s - 66)
		elif pushing: _go(m, place)
	var p := Mates.by("perkin")
	if p != null and pushing: _walk_to(p, minf(w.s + 150, w.long - 20))
	return hands


static func _march(dt: float) -> void:
	var R: Dictionary = w.road
	var far: bool = Run.P.position.distance_to(w.cart.position) > SinkingData.FAR
	if far and _once("far", 12.0): say("tilde", SinkingWords.FAR)
	var left: float = R.stop - w.s
	if left <= 1:
		_crew(false)
		if R.phase == "go":
			R.phase = "stop"
			R.t2 = 0.0
			_lights()
		elif R.phase == "on": _at_edge()
		elif R.phase == "last": _arrive()
		return
	var hands := _crew(not far)
	if hands > 0 and not far: _roll(minf(left, SinkingData.SPEED * (1.0 if hands == 2 else .6) * dt))
	if R.phase == "go": for k in SinkingWords.WALK: if w.s > float(k) * SinkingData.T and int(k) > 42 and _once("walk" + k): say(SinkingWords.WALK[k][0], SinkingWords.WALK[k][1])


# ---------------------------------------------------------------- three lights

static func _lights() -> void:
	var R: Dictionary = w.road
	var world: GameWorld = w.world
	R.yellow = {"p": sq(SinkingData.YELLOW[0]), "i": 0, "out": false, "look": 0.0, "last": point(w.s), "lost": 0.0, "walked": 0.0, "step": false}
	R.yellow.body = Spire._stand_in(world, R.yellow.p, .55, "sinking-yellow")
	R.pale = {"es": [], "got": 0.0, "flash": -1.0}
	for i in SinkingData.PALES: R.pale.es.append(_wisp(sq(SinkingData.PALE) + Vector2.from_angle(TAU * i / SinkingData.PALES) * 80, i))
	R.blue = {"p": sq(SinkingData.BLUE), "t": -1.0, "out": false, "a": 0.0}


static func _wisp(at: Vector2, i: int) -> Enemy:
	var lv := Rules.zone_levels(SinkingData.ZONE)
	var e: Enemy = w.world.add_creature(Enemy.make("wisp", at, roundi(lerpf(lv[0], lv[1], .4))))
	e.set_meta("pale", i)
	e.modulate.a = 0.0
	return e


static func left() -> Array: return ["yellow", "pale", "blue"].filter(func(k): return not w.road.solved.has(k)) if out() else []


static func _solve(which: String, said: String) -> void:
	var R: Dictionary = w.road
	if R.solved.has(which) or R.solved.size() >= 2: return
	R.solved.append(which)
	R.calm = 0.0
	Run.toast(T(said), {"yellow": Color("#ffd98a"), "pale": Color("#e4f0f4"), "blue": Color("#8ecbff")}[which])


## With two of them found out, the third has had its way. You hear it; when the fog opens again it has been.
static func _third(dt: float) -> void:
	var R: Dictionary = w.road
	if R.solved.size() < 2 or R.has("last"): return
	var foes: bool = Run.E.any(func(e): return e.get_meta("lure", false) and e.hp > 0 and e.yielded == "" and e.aggro)
	var busy: bool = foes or Run.talk_to == "foe" or w.plates.size() > 0 and frozen(Run.P.position) and Tide.ground(Run.P.position) < Tide.level() - TideData.DEEP
	R.calm = 0.0 if busy else R.calm + dt
	if R.calm < 4.5: return
	R.last = left()[0]
	R.phase = "white"
	R.t2 = 0.0
	Run.toast(T(SinkingWords.THICK), Color("#cfd8dc"))


static func _white(dt: float) -> void:
	var R: Dictionary = w.road
	var was: float = R.t2
	R.t2 += dt
	var at := func(t: float) -> bool: return was < t and R.t2 >= t
	w.white = clampf(minf(R.t2 / 1.3, (7.6 - R.t2) / 1.6), 0, 1)
	var lines: Array = SinkingWords.WHITE[R.last]
	for i in 2: if at.call([2.0, 3.9][i]): Run.toast(T(SinkingWords.HEARD).format({"name": T(Quests._npc(lines[i][0]).name), "line": T(lines[i][1])}), Color("#e8e0d0"))
	if at.call(4.6): _left_for_last()
	if R.t2 >= 7.6: w.white = 0.0


static func _left_for_last() -> void:
	var R: Dictionary = w.road
	_put_lights_out()
	match R.last:
		"yellow":
			_cart_lost()
			var t := Mates.by("tilde")
			t.position = sq(SinkingData.TILDE_LOST)
			t.home = t.position
			t.mind = "stay"
			t.look = deg_to_rad(188)
			Mates.drop(Mates.by("marl"))
			var p := Mates.by("perkin")
			p.position = point(SinkingData.STOP * SinkingData.T)
			p.home = p.position
			p.mind = "stay"
			R.phase = "yellow"
		"blue":
			sink(true)
			w.fall.planks = 0.0
			_cart(SinkingData.SUNK_CART * SinkingData.T)
			w.cart.set_meta("sunk", true)
			for q in [["tilde", 97.6, -14.0], ["marl", 98.4, 16.0], ["perkin", 96.2, 8.0]]:
				var m := Mates.by(q[0])
				var s: float = q[1] * SinkingData.T
				m.position = point(s) + along(s).orthogonal() * float(q[2])
				m.home = m.position
				m.mind = "stay"
				m.look = along(s).angle()
			R.phase = "blue"
		"pale":
			var p := Mates.by("perkin")
			p.position = sq(SinkingData.DROWNING)
			p.home = p.position
			p.mind = "work"
			p.busy = true
			p.look = PI / 2
			R.drown = SinkingData.LASTS
			p.still_as = "water"
			R.phase = "pale"
			R.pale = {"es": [], "got": 0.0, "flash": -1.0}
			for i in 5: R.pale.es.append(_wisp(p.position + Vector2.from_angle(TAU * i / 5) * 90, i))


static func _put_lights_out() -> void:
	var R: Dictionary = w.road
	R.yellow.out = true
	R.blue.out = true
	if is_instance_valid(R.yellow.get("body")):
		R.yellow.body.no_death = true
		R.yellow.body.hp = 0
	for e in R.pale.es: if is_instance_valid(e) and e.hp > 0:
		e.no_death = true
		e.hp = 0


# ---- the yellow one

## Does he see you? In front of him, not too far; or he hears you, running.
static func _sees(y: Dictionary) -> bool:
	var to: Vector2 = Run.P.position - y.p
	if to.length() > SinkingData.SEES: return false
	if Run.P.running and to.length() < SinkingData.HEARS: return true
	return absf(angle_difference(y.look, to.angle())) < deg_to_rad(SinkingData.CONE)


static func _yellow(dt: float) -> void:
	var R: Dictionary = w.road
	var y: Dictionary = R.yellow
	if y.out: return
	var P := Run.P
	var d := P.position.distance_to(y.p)
	y.step = false
	if _sees(y):
		y.last = P.position
		y.lost = 0.0
		var goal := sq(SinkingData.YELLOW[mini(y.i, SinkingData.YELLOW.size() - 1)])
		if d < SinkingData.AHEAD:
			if y.p.distance_to(goal) < 12:
				y.i += 1
				if y.i >= SinkingData.YELLOW.size():
					# (as far as he goes: here is where the others are)
					_ambush(true)
					return
			else:
				var v: float = SinkingData.LEAD[1] if d < 220 else SinkingData.LEAD[0]
				y.p = y.p.move_toward(goal, v * dt)
				y.walked += v * dt
				y.step = true
	else:
		# he has lost you: he holds the lantern up toward where you were, and looks a little to each side
		y.lost += dt
	var face: float = (y.last - y.p).angle() + (sin(y.lost * .9) * .35 if y.lost > 2 else 0.0)
	y.look = lerp_angle(y.look, face, minf(1, dt * 5))
	if is_instance_valid(y.body): y.body.position = y.p
	if P.position.distance_to(mud()) < SinkingData.MUD[2] * SinkingData.T * .8 and R.foes.is_empty(): _ambush(false)


static func mud() -> Vector2: return sq(SinkingData.MUD)
static func mired(p: Vector2) -> bool: return out() and w.road.has("yellow") and p.distance_to(mud()) < SinkingData.MUD[2] * SinkingData.T
## How fast one goes here (Combat.speed_factor).
static func pace(p: Vector2) -> float: return SinkingData.MIRE if on() and mired(p) and Run.P != null and p == Run.P.position else 1.0


static func _outlaw(type: String, at: Vector2) -> Enemy:
	var lv := Rules.zone_levels(SinkingData.ZONE)
	var e: Enemy = w.world.add_creature(Enemy.make(type, at, roundi(lerpf(lv[0], lv[1], .4))))
	e.set_meta("lure", true)
	return e


## Those who were lying there get up. If he is found out too, his lantern goes with him.
static func _ambush(him: bool) -> void:
	var R: Dictionary = w.road
	if R.foes.is_empty():
		var some: Array = SinkingData.LURKING[0 if Rules.zone_levels(SinkingData.ZONE)[0] < 4 else 1]
		for q in some:
			var e := _outlaw(q[0], sq([q[1], q[2]]))
			e.aggro = true
			R.foes.append(e)
		R.foes[0].say(T(SinkingWords.MIRED))
		Run.ring(Run.P.x, Run.P.y, 60, Color("#8a7a58"), .4)
	if him: _lantern_out(false)


## His light is out: by a spell, by your hand, or because he has done with it.
static func _lantern_out(by_hand: bool) -> void:
	var R: Dictionary = w.road
	var y: Dictionary = R.yellow
	if y.out: return
	y.out = true
	if is_instance_valid(y.body):
		y.body.no_death = true
		y.body.hp = 0
	Sound.play("latch", y.p, 0, .8)
	var e := _outlaw("bandit", y.p)
	e.set_meta("lantern", true)
	e.rotation_face = y.look
	if by_hand:
		e.yielded = "asking"
		e.yield_rolled = true
		e.say(T(SinkingWords.GRABBED))
	else:
		e.aggro = true
		if R.foes.is_empty(): _ambush(false)
		e.say(T(SinkingWords.PUT_OUT))
	R.foes.append(e)
	w.ruts = true
	_solve("yellow", SinkingWords.YELLOW)


# ---- the white ones

## They go round whatever shines, if there is something of yours that does (Creatures.update asks here first).
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not out() or not e.has_meta("pale"): return false
	e.modulate.a = minf(1, e.modulate.a + dt)
	var R: Dictionary = w.road
	var i: int = e.get_meta("pale")
	if R.pale.flash >= 0:
		# gone to the three flashes
		e.aggro = false
		e.move(dt, (sq(SinkingData.LIGHTHOUSE) - e.position).normalized() * 230, zone)
		if R.pale.flash > 4.6:
			e.no_death = true
			e.hp = 0
		return true
	var to = _shines(e.position)
	if to == null:
		if e.hp < e.max or Run.P.position.distance_to(e.position) < 190: return false
		to = sq(SinkingData.PALE) if R.phase != "pale" else Mates.by("perkin").position if Mates.by("perkin") != null else e.position
	e.aggro = false
	var spot: Vector2 = to + Vector2.from_angle(TAU * i / 6.0 + Run.time * .9) * (74.0 + 16 * (i % 2))
	var go: Vector2 = spot - e.position
	e.move(dt, go.limit_length(1.0) * minf(200, go.length() * 3), zone)
	return true


## The light of yours nearest to them.
static func _shines(p: Vector2) -> Variant:
	var best = null
	var bd := SinkingData.PALE_SEES
	for l in Hearth.lights():
		var d: float = p.distance_to(l[0])
		if d < bd:
			bd = d
			best = l[0]
	return best


static func _pale(dt: float) -> void:
	var R: Dictionary = w.road
	var q: Dictionary = R.pale
	if q.flash >= 0:
		var was: float = q.flash
		q.flash += dt
		for i in 3: if was < .5 + i * .95 and q.flash >= .5 + i * .95: Sound.play("heart", Run.P.position, -4, 1.7)
		if q.flash > 4.7: _solve("pale", SinkingWords.PALE)
		return
	if R.solved.has("pale"): return
	var alive: Array = q.es.filter(func(e): return is_instance_valid(e) and e.hp > 0)
	var at: int = alive.filter(func(e):
		var l = _shines(e.position)
		return l != null and l.distance_to(e.position) < 130).size()
	q.got = q.got + dt if at >= mini(3, alive.size()) and at > 0 else 0.0
	if q.got >= SinkingData.GATHER or alive.size() <= 2: q.flash = 0.0


# ---- the blue one

static func _blue(dt: float) -> void:
	var R: Dictionary = w.road
	var b: Dictionary = R.blue
	for i in w.plates.size():
		var k: Dictionary = w.plates[i]
		k.t += dt
		k.k = minf(1, k.t * 3) if not b.out or b.t < SinkingData.MELTS else maxf(0, k.k - dt * .5)
	if b.out:
		if b.t >= 0: b.t += dt
		b.a = maxf(0, b.a - dt * .7)
		if b.t > SinkingData.MELTS + 3: w.plates = []
		if w.fall.get("far", 0.0) > 4.5 and not w.fall.has("planks"):
			w.fall.planks = 0.0
			say("marl", SinkingWords.PLANKS)
			Sound.play("creak", point(w.gives[1]), 0, .8)
		return
	b.a = minf(1, b.a + dt)
	var P := Run.P
	var s := where_on(P.position)
	var there: bool = s > w.gives[0] and s < w.gives[2] and P.position.distance_to(point(s)) < 60
	if b.t < 0:
		if there:
			b.t = 0.0
			Sound.play("creak", P.position, 2, .55)
		return
	b.t += dt
	# it draws back over the water, and where it goes there is ice to put your foot on
	var n := mini(SinkingData.PLATES.size(), 1 + int(b.t / .32))
	while w.plates.size() < n:
		var q := sq(SinkingData.PLATES[w.plates.size()])
		w.plates.append({"p": q, "t": 0.0, "k": 0.0, "a": randf() * TAU})
		Sound.play("hit_frost", q, -12, 1.4)
	b.p = b.p.lerp(sq(SinkingData.PLATES[-1]) + Vector2(70, -20), minf(1, dt * .8))
	if fmod(b.t, 1.25) < dt: Sound.play("creak", point(clampf(s, w.gives[1], w.gives[2])), 1, randf_range(.5, .7))
	if there: Run.shake = maxf(Run.shake, .03 + .02 * b.t)
	if b.t < SinkingData.GIVES: return
	sink(false)
	b.out = true
	_solve("blue", SinkingWords.BLUE_FELL if there else SinkingWords.BLUE if s > w.gives[0] and P.position.x > point(s).x else SinkingWords.BLUE_SEEN)


## The stretch goes. (With `quiet` it already has.)
static func sink(quiet: bool, near := false) -> void:
	for k in (["near", "far"] if near else ["far"]):
		if w.fall.has(k) or (k == "far" and _d().sunk): continue
		w.fall[k] = 9.0 if quiet else 0.0
	Tide.w.safe = point((SinkingData.EDGE - 1) * SinkingData.T)
	Heights._flow_from = Vector2i(-1, -1)
	if quiet: return
	var c := point((w.gives[1] + w.gives[2]) / 2)
	Sound.play("groan", c, 3, .8)
	Sound.play("hit_water", c, 4, .6)
	Run.shake = maxf(Run.shake, .4)
	for i in 4: Run.ring(c.x + randf_range(-60, 60), c.y + randf_range(-90, 90), 50 + i * 20, Color("#cfe8ee"), .7)


# ---- the loose board

static func board() -> Vector2: return point(SinkingData.BOARD * SinkingData.T) + along(SinkingData.BOARD * SinkingData.T).orthogonal() * -16
static func _board_there() -> bool: return (state() in ["tell", "done"] or phase() in ["stop", "lights", "yellow", "blue", "pale", "on", "cross"]) and not _d().melted and not w.fall.has("near")
static func _lift() -> void:
	w.lift = true
	_d().ice = true
	Sound.play("creak", board(), 0, 1.1)
	Run.toast(T(SinkingWords.ICE), Color("#bfe4ff"))
	Save.save()
	if not w.has("pile"): w.pile = Spire._stand_in(w.world, board(), .5, "sinking-pile")


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("sinking-")
static func hit(e: Enemy, el: String, _form: String) -> void:
	if not on(): return
	if e.trouble == "sinking-yellow":
		if out(): _lantern_out(false)
	elif el in ["fire", "steam"] and w.lift and not w.fall.has("near"):
		# what held it up is gone, and it was you
		e.no_death = true
		e.hp = 0
		w.lift = false
		_d().melted = true
		var was: bool = _d().sunk or w.fall.has("far")
		sink(false, true)
		if not was: w.fall.planks_in = 4.0
		_d().sunk = _d().sunk or not out()
		Run.toast(T(SinkingWords.MELT), Color("#ffb08a"))
		if out() and w.road.has("blue") and not w.road.blue.out:
			w.road.blue.out = true
			w.road.blue.t = 0.0
			_solve("blue", SinkingWords.BLUE_SEEN)
		Save.save()


# ---------------------------------------------------------------- the boy

static func _drowning(dt: float) -> void:
	var R: Dictionary = w.road
	var m := Mates.by("perkin")
	if m == null or not R.has("drown"): return
	m.hp = m.max
	m.fear = 0.0
	var on_him: bool = Run.E.any(func(e): return e.hp > 0 and e.has_meta("pale") and e.position.distance_to(m.position) < 170)
	var was: float = R.drown
	R.drown -= dt * (SinkingData.PRESSED if on_him else SinkingData.EASED)
	if int(was / 13) != int(R.drown / 13): m.say(SinkingWords.P_CRIES[int(R.drown / 13) % SinkingWords.P_CRIES.size()], true)
	if R.drown > 0: return
	R.erase("drown")
	R.dead = true
	R.capped = m.position
	Mates.drop(m)
	Sound.play("hit_water", R.capped, -4, .6)
	Run.toast(T(SinkingWords.P_GONE), Color("#b9c4c8"))
	R.phase = "back"


static func _hand() -> void:
	var R: Dictionary = w.road
	var m := Mates.by("perkin")
	R.erase("drown")
	m.still_as = ""
	m.busy = false
	m.position = Run.P.position + (m.position - Run.P.position).limit_length(26)
	m.mind = "follow"
	m.say(SinkingWords.P_OUT, true)
	Sound.play("hit_water", m.position, -2, 1.1)
	Run.ring(m.x, m.y, 44, Color("#cfe8ee"), .5)
	R.saved = true
	R.phase = "back"


# ---------------------------------------------------------------- over the planks, and out

static func go_on() -> void:
	w.road.phase = "on"
	w.road.stop = SinkingData.EDGE * SinkingData.T
	var p := Mates.by("perkin")
	if p != null: p.mind = "stay"


static func _at_edge() -> void:
	w.road.phase = "cross"
	say("tilde", SinkingWords.T_PUSH)
	var m: Mate = w.cart
	Grip.things.append({"r": 40.0, "at": func() -> Vector2: return m.position, "sides": func() -> Array: return [along(w.s)], "say": SinkingWords.PUSH, "pull": false, "cart": true,
		"free": func() -> bool: return phase() == "cross", "speed": func() -> float: return SinkingData.YOU_PUSH,
		"shift": func(_way: Vector2, by: float) -> bool:
			if by <= 0: return false
			_roll(by)
			return true,
		"turn": func(_way: Vector2) -> Vector2: return along(w.s)})


static func _crossing() -> void:
	# they come over behind you, one by one
	var s := where_on(Run.P.position)
	for q in [["tilde", 130.0], ["marl", 190.0], ["perkin", 250.0]]:
		var m := Mates.by(q[0])
		if m == null: continue
		var to: float = minf(s, w.s) - float(q[1])
		if where_on(m.position) < to - 12: _walk_to(m, to)
	if w.s < SinkingData.OVER * SinkingData.T: return
	Grip.let_go()
	w.road.phase = "last"
	w.road.stop = SinkingData.END * SinkingData.T


static func _arrive() -> void:
	var R: Dictionary = w.road
	R.phase = "end"
	R.t2 = 0.0


static func _ship(dt: float) -> void:
	var R: Dictionary = w.road
	var was: float = R.t2
	R.t2 += dt
	for i in 2: if was < [.3, 3.4][i] and R.t2 >= [.3, 3.4][i]: w.shout = {"s": T(SinkingWords.SHIP[i]), "t": 3.0}
	if was < 5.5 and R.t2 >= 5.5: w.empty = true


## It is over, however it ended; now it is kept.
static func over() -> void:
	var R: Dictionary = w.road
	var d := _d()
	d.last = R.last
	d.salt = {"yellow": "men", "blue": "sea", "pale": "ship"}[R.last]
	if R.last == "yellow": d.marl = false
	if R.get("dead", false): d.perkin = false
	d.sunk = true
	d.state = "tell"
	for q in [["yellow", ["tilde", "marl"], "sinking_men"], ["blue", ["tilde", "marl", "perkin"], "sinking_sea"], ["pale", ["tilde", "marl"], "sinking_dead" if R.get("dead", false) else "sinking_ship"]]:
		if q[0] == R.last: for who in q[1]: People.add(who, q[2])
	if R.last == "pale": People.add("perkin", "sinking_hand" if d.perkin else "sinking_late")
	if R.has("capped"): w.capped = R.capped
	w.road = {}
	Commission.ready(SinkingData.QUEST)
	Karma.word(SinkingData.ZONE, "good", SinkingData.WORD[d.salt])
	Save.save()


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != SinkingData.ZONE or not out(): return {}
	_d().tries += 1
	return {"zone": SinkingData.ZONE, "x": 93.4 * SinkingData.T, "y": 67.6 * SinkingData.T, "say": SinkingWords.BACK}


# ---------------------------------------------------------------- each frame

static func now() -> String:
	var S: Dictionary = SinkingWords.STEPS
	if state() == "tell": return S.tell
	match phase():
		"": return S.asked
		"go": return S.go
		"stop", "lights": return S.lights if w.road.solved.is_empty() else S.two if w.road.solved.size() == 1 else S.wait
		"white": return S.wait
		"yellow": return S.yellow
		"blue": return S.blue
		"pale": return S.pale
		"back": return S.back
		"on", "last": return S.go
		"cross": return S.cross
	return S.end


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	for k in ["near", "far", "planks"]: if w.fall.has(k): w.fall[k] += dt
	if w.fall.has("planks_in"):
		w.fall.planks_in -= dt
		if w.fall.planks_in <= 0:
			w.fall.erase("planks_in")
			w.fall.planks = 0.0
	var foggy_: bool = out() and (w.road.phase != "go" or w.s > SinkingData.FOG * SinkingData.T)
	w.fog = move_toward(w.fog, 1.0 if foggy_ else 0.0, dt / SinkingData.FOG_SECS)
	if out(): _road(dt)
	for m in Mates.list:
		if m.kind != "person" or not SinkingData.CREW.has(m.id) or ReedNight.mode() != "" or Beacon.mode() != "" or Surge.mode() != "": continue
		if Run.people.has(m.id):
			Run.people[m.id].at = m.position
			Run.people[m.id].to = m.position
		if out(): continue
		var post: Array = SinkingData.CREW[m.id]
		var home := sq(post)
		if m.position.distance_to(home) > 300 and m.position.distance_to(Run.P.position) > 760:
			m.position = home
			m.home = home
			m.mind = "stay"
		if m.mind == "stay" and m.going.length() < 3 and Run.P.position.distance_to(m.position) > 130: m.look = lerp_angle(m.look, m.get_meta("look"), dt * 3)
	if w.has("shout"):
		w.shout.t -= dt
		if w.shout.t <= 0: w.erase("shout")


static func _road(dt: float) -> void:
	var R: Dictionary = w.road
	R.t += dt
	Tide.phase = minf(Tide.phase, 1.0)      # (the tide waits for the salt, for once)
	if R.has("yellow"):
		# (with two found out, the third is left to itself)
		var open: bool = R.solved.size() < 2
		if open: _yellow(dt)
		if open or R.solved.has("blue"): _blue(dt)
		if open or R.pale.flash >= 0: _pale(dt)
	match R.phase:
		"go", "on", "last": _march(dt)
		"stop":
			var was: float = R.t2
			R.t2 += dt
			for q in SinkingWords.STOPS: if was < q[0] and R.t2 >= q[0]: say(q[1], q[2])
			if R.t2 > 10: R.phase = "lights"
			_third(dt)
		"lights":
			if Run.P.position.distance_to(w.cart.position) < 420 and _once("still", 26.0) and R.solved.size() < 2: say(["tilde", "perkin", "marl"][randi() % 3], SinkingWords.STILL[randi() % SinkingWords.STILL.size()])
			_third(dt)
		"white": _white(dt)
		"yellow":
			if Run.P.position.distance_to(point(SinkingData.STOP * SinkingData.T)) < 420 and _once("which", 14.0): say("perkin", SinkingWords.PERKIN_WAITS)
		"pale": _drowning(dt)
		"cross": _crossing()
		"end": _ship(dt)
	if w.road.get("phase", "") != "white": w.white = maxf(0, w.white - dt)


static func near(p: Vector2) -> String:
	if not on(): return ""
	if out() and w.road.has("yellow"):
		var y: Dictionary = w.road.yellow
		if not y.out and p.distance_to(y.p) < SinkingData.GRAB and not _sees(y): return "sinking:grab"
		if w.road.has("drown") and Mates.by("perkin") != null and p.distance_to(Mates.by("perkin").position) < 100: return "sinking:hand"
	if not w.lift and _board_there() and p.distance_to(board()) < 44: return "sinking:lift"
	return ""


static func use(what: String) -> void:
	match what:
		"sinking:grab": _lantern_out(true)
		"sinking:hand": _hand()
		"sinking:lift": _lift()


## Those who are here as bodies of their own (world/mates.gd), and those you can't talk to now.
static func mate(id: String) -> Mate: return Mates.by(id) if on() and SinkingData.CREW.has(id) else null
static func absent(id: String, zone: Zone) -> bool:
	if zone == null or zone.id != SinkingData.ZONE or not SinkingData.CREW.has(id): return false
	var m := mate(id)
	if m == null: return true
	if not out(): return false
	match w.road.phase:
		"yellow", "back": return id != "tilde"
		"pale": return id != "tilde"
		"blue": return id == "perkin"
		"end": return id != "tilde" or w.road.t2 < 5.5
	return true


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.marsh = {}
	var d := _d()
	Save.d.quests.erase(SinkingData.QUEST)
	if what != "door":
		d.state = "asked"
		Save.d.quests[SinkingData.QUEST] = {"state": "active", "n": 0}
	if what in ["men", "sea", "ship", "dead"]:
		d.merge({"state": "tell", "salt": "ship" if what == "dead" else what, "marl": what != "men", "perkin": what != "dead", "sunk": true, "last": {"men": "yellow", "sea": "blue"}.get(what, "pale")}, true)
		Save.d.quests[SinkingData.QUEST].state = "ready"
	world.enter_zone(SinkingData.ZONE, sq([93.4, 67.6]))
	if what in ["lights", "yellow", "pale", "blue"]: jump(what)


## On the road already, before the three lights; or with two of them found out, and that one left for last.
static func jump(what: String) -> void:
	begin()
	_cart((SinkingData.STOP - .2) * SinkingData.T)
	for q in [["tilde", -70.0], ["marl", -70.0], ["perkin", 140.0]]:
		Mates.by(q[0]).position = point(w.s + float(q[1]))
		Mates.by(q[0]).home = Mates.by(q[0]).position
	w.fog = 1.0
	Run.P.position = point(w.s - 150)
	w.world.camera.reset_smoothing()
	if what == "lights": return
	_lights()
	w.road.phase = "lights"
	for k in ["yellow", "pale", "blue"]: if k != what: w.road.solved.append(k)
	if what != "blue":
		sink(true)
		w.fall.planks = 0.0
	w.road.calm = 4.0
	_put_lights_out()

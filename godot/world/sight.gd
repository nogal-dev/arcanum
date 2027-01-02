class_name Sight
## How the outlaws notice you (v0.118; numbers and words in SightData): by day, what is in front of them; by night, what
## the light falls on. Walls, blocks and the edge of a cliff hide you, and hardly anybody looks up. They hear you run, and
## your spells where they land. First they doubt: they turn, ask who's there, and one comes to look; the alarm is raised
## when they are sure of you, or when they find one of theirs tied up. From behind, they give up without a fight.
## Those with `wits` (Enemy) go by this until the alarm; from then on, by the creatures' own mind (creatures.gd).
##
## wits: face (where they look at rest), sweep (how far they look about), stays (doesn't leave their place), route (their
## rounds), lamp (carries a lantern), far (how much of what the others see: whoever looks into a fire sees less), sure (0 to 1, that it is you), at (where they think you are), mood ("calm", "doubt",
## "go", "look"), t (time left of it), errand (something to do there instead of looking: {secs, done}).

## In the dark (a quest's night, drawn by world/night.gd): then only the light counts. lamps() gives the place's own lights, each
## [point, how far it reaches, how strong, which way it shines (null: all round), its colour, how wide (for those that shine one way)].
static var night := false
static var lamps := Callable()
static var _bark := -99.0
static var _heard := [Vector2.INF, -9.0]
static var _stride := 0.0
static var _was := Vector2.INF
static var _lit := [-9.0, 0.0]
static var _eyes := [-9.0, 0, false]
## Is there anybody here to see or hear anything?
static var _any := false


## Dark enough for only the light to count: a quest's night, or any night out of doors.
static func dark() -> bool: return night or Daytime.night()


static func T(s: String) -> String: return TranslationServer.translate(s)


static func clear() -> void:
	night = false
	lamps = Callable()
	Night.faint = Callable()
	_bark = -99.0
	_heard = [Vector2.INF, -9.0]
	_was = Vector2.INF
	_lit = [-9.0, 0.0]
	_any = false


static func give(e: Enemy, face: float, sweep := .5, more := {}) -> void:
	e.wits = {"face": face, "sweep": sweep, "stays": false, "route": [], "leg": 0, "pause": 0.0, "lamp": false, "sure": 0.0, "at": Vector2.INF, "mood": "calm", "t": 0.0, "goes": false,
		"errand": {}, "next": 0.0, "rate": 0.0, "best": INF, "stuck": 0.0, "found": false, "seed": randf() * TAU, "saw": -99.0}
	e.wits.merge(more, true)
	e.rotation_face = face


## Everybody who still has no idea.
static func calm() -> Array: return Run.E.filter(func(e): return aware(e))
static func aware(e: Enemy) -> bool: return not e.wits.is_empty() and e.hp > 0 and not e.aggro and e.yielded == ""


# ---------------------------------------------------------------- the light

## Every light that can give you away, each as in lamps().
static func lights() -> Array:
	var out := []
	if lamps.is_valid(): out.append_array(lamps.call())
	elif not night and _any: out.append_array(Daytime.campfire())
	for e in Run.E:
		if e.wits.is_empty() or not e.wits.lamp or e.hp <= 0 or e.yielded != "": continue
		var L: Dictionary = e.wits.lamp if e.wits.lamp is Dictionary else SightData.LANTERN
		var f := Vector2.from_angle(e.rotation_face)
		var hand: Vector2 = e.position + f * 17 - f.orthogonal() * 16
		out.append([hand, L.reach, L.strength, e.rotation_face, L.c, L.half])
		out.append([hand, L.round, L.glow, null, L.c])
	for l in Hearth.lights(): out.append([l[0], l[2], absf(l[3]), null, "#ffd9a0" if l[3] > 0 else "#e6f0ff"])
	for p in Run.PR:
		if p.team == "player" and SightData.GLOWS.has(p.el): out.append([Vector2(p.x, p.y), SightData.GLOWS[p.el], .8, null, MagicData.ELEMENTS[p.el].c])
	# (the blind lantern: what is near it goes out)
	return out if not Artifacts.dark() else out.filter(func(l): return l[0].distance_to(Run.P.position) > ArtifactData.DARK_OUT)


## How much light one of them throws on a point, walls apart.
static func falls(l: Array, p: Vector2) -> float:
	var d := p.distance_to(l[0])
	if d >= l[1]: return 0.0
	var k: float = fade(1 - d / l[1]) * l[2]
	if l[3] == null or d < 1: return k
	return k * beam(absf(wrapf((p - l[0]).angle() - l[3], -PI, PI)), l[5])


## How a light falls off, from its edge (0) to its middle (1): soon enough to be seen by, so that its edge is plain to see.
static func fade(k: float) -> float: return .36 * smoothstep(0, .15, k) + .64 * smoothstep(0, 1, k) if k > 0 else 0.0
## A lantern's beam, by the angle from its middle: whole inside, gone at its edge.
static func beam(a: float, half: float) -> float: return 1 - smoothstep(half * .8, half, a)


## How much light falls on a point (1 by day).
static func lit(p: Vector2) -> float:
	if not dark(): return 1.0
	var sum := 0.0
	var up := Heights.has(Run.zone)
	var my := Heights.level(Run.zone, p) if up else 0.0
	for l in lights():
		var k := falls(l, p)
		# (no light climbs over the edge of a cliff; up a ramp it does)
		if k > .03 and not (up and my > Heights.level(Run.zone, l[0]) + .95) and clear_line(l[0], p): sum += k
	return minf(1, sum)


static func you_lit() -> float:
	if Run.time - _lit[0] > .05 or Run.time < _lit[0]: _lit = [Run.time, lit(Run.P.position)]
	return _lit[1]


# ---------------------------------------------------------------- the eyes

## Nothing between them: no wall or block, and no edge of a cliff that hides one from the other.
static func clear_line(a: Vector2, b: Vector2) -> bool:
	var zone := Run.zone
	if a.distance_squared_to(b) < 4: return true
	var q := PhysicsRayQueryParameters2D.create(a, b, Zone.L_MAGIC)
	if not zone.get_world_2d().direct_space_state.intersect_ray(q).is_empty(): return false
	if not Heights.has(zone): return true
	var la := Heights.level(zone, a)
	var lb := Heights.level(zone, b)
	if absf(la - lb) < .5 or Heights.way_at(zone, a) >= 0 or Heights.way_at(zone, b) >= 0: return true
	# from the one above: how far they are from the lip, and how far from it the one below
	var top := a if la > lb else b
	var foot := b if la > lb else a
	var hi := maxf(la, lb)
	var L := top.distance_to(foot)
	var u := (foot - top) / L
	var lip := 0.0
	while lip < L and Heights.level(zone, top + u * lip) > hi - .5: lip += 12.0
	return L - lip >= maxf(0, lip - 12) * SightData.LIP * (hi - minf(la, lb))


## How fast this one becomes sure of what is at p (0: they don't see it).
static func sees(e: Enemy, p: Vector2, light := -1.0) -> float:
	var d := e.position.distance_to(p)
	if d < SightData.BUMP: return SightData.SURE[0]
	var black := dark()
	if d > (SightData.FAR_NIGHT if black else SightData.FAR): return 0.0
	if absf(wrapf((p - e.position).angle() - e.rotation_face, -PI, PI)) > SightData.HALF: return 0.0
	var up := 1.0
	if Heights.has(Run.zone) and Heights.level(Run.zone, p) > Heights.level(Run.zone, e.position) + .5: up = SightData.UP
	var far: float = (SightData.FAR_NIGHT if black else SightData.FAR) * up * e.wits.get("far", 1.0) * (ArtifactData.DARK_FAR if Artifacts.dark() and p.distance_to(Run.P.position) < 40 else 1.0)
	if d > far: return 0.0
	var k := 1.0
	if black and d > SightData.TOUCH:
		var l := light if light >= 0 else lit(p)
		if l < SightData.LIT: return 0.0
		k = clampf(l / SightData.LIT_FULL, .25, 1)
	if d > SightData.TOUCH and hidden(p): return 0.0
	if not clear_line(e.position, p): return 0.0
	return lerpf(SightData.SURE[0], SightData.SURE[1], clampf(d / minf(far, 520), 0, 1)) * k


## Among reeds, whatever light there is; but not with a light of your own beside you.
static func hidden(p: Vector2) -> bool: return Reeds.covers(p) and not Hearth.lights().any(func(l): return l[3] > 0 and p.distance_to(l[0]) < 90)


# ---------------------------------------------------------------- the ears

## Something is heard at p from that far. The nearest who may leave their place goes to look; the others turn.
static func hear(p: Vector2, r: float) -> void:
	if Run.time - _heard[1] < .25 and p.distance_to(_heard[0]) < 40: return
	_heard = [p, Run.time]
	call_over(p, r)


## A spell of yours that lands: loud or soft, by its element.
static func noise(p: Vector2, el: String) -> void:
	Nightlife.noise(p, el)
	ReedNight.lands(p, el)
	Witch.lands(p, el)
	Pulse.lands(p, el)
	Deaf.lands(p, el)
	RimeFoes.lands(p, el)
	if not _any or Run.P == null: return
	hear(p, SightData.LOUD if el in SightData.LOUD_ONES else SightData.SOFT)


## errand: what whoever goes does there, instead of looking about ({secs, done}).
static func call_over(p: Vector2, r: float, errand := {}) -> Enemy:
	var who: Enemy = null
	var best := INF
	for e in Run.E:
		if not aware(e) or Bandits.is_friend(e): continue
		var d: float = e.position.distance_to(p)
		if d > r: continue
		if e.wits.mood in ["go", "look"]:
			# (already on their way: there, now)
			if errand.is_empty() and e.wits.errand.is_empty():
				_off(e, p)
				who = e
				best = -1.0
			continue
		doubt(e, p, false)
		if not e.wits.stays and d < best:
			best = d
			who = e
	if who != null and best >= 0:
		who.wits.goes = true
		who.wits.t = SightData.LOOKS
		who.wits.errand = errand
		speak(who, errand.get("say", SightData.WHO))
	return who


static func speak(e: Enemy, lines: Array) -> void:
	if Run.time - _bark < SightData.BARK and Run.time >= _bark: return
	_bark = Run.time
	e.say(T(lines[randi() % lines.size()]))


# ---------------------------------------------------------------- their mind

static func doubt(e: Enemy, p: Vector2, goes: bool) -> void:
	var s := e.wits
	s.mood = "doubt"
	s.at = p
	s.goes = goes and not s.stays
	s.t = SightData.LOOKS if s.goes else SightData.WAITS + randf()


static func _off(e: Enemy, p: Vector2) -> void:
	e.wits.mood = "go"
	e.wits.at = p
	e.wits.best = INF
	e.wits.stuck = 0.0


## One frame of somebody who hasn't noticed you: their eyes, and what they do meanwhile. False once they are sure.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	var s := e.wits
	var P := Run.P
	s.next -= dt
	if s.next <= 0:
		s.next = .08
		s.rate = sees(e, P.position, you_lit()) if P.hp > 0 and e.stun <= 0 and e.frozen <= 0 and Storeys.together(e, P) else 0.0
		_tied(e)
	if s.rate > 0:
		s.sure = minf(1, s.sure + s.rate * dt)
		s.saw = Run.time
		if s.sure >= SightData.DOUBT:
			if s.mood == "calm":
				doubt(e, P.position, true)
				speak(e, SightData.WHO)
			elif s.errand.is_empty(): s.at = P.position
	elif s.mood != "doubt": s.sure = maxf(0, s.sure - SightData.FORGET * dt)
	if s.sure >= 1:
		e.aggro = true
		return false
	var walk := Vector2.ZERO
	var look: float = e.rotation_face
	match s.mood:
		"calm":
			var to := Vector2(e.hx, e.hy)
			if not s.route.is_empty():
				to = s.route[s.leg]
				var left := e.position.distance_to(to)
				if left < s.best - 6:
					s.best = left
					s.stuck = 0.0
				else: s.stuck += dt
				if left < 26 or s.stuck > SightData.STUCK * 2:
					s.pause += dt
					if s.pause > 1.6 or s.stuck > SightData.STUCK * 2:
						s.pause = 0.0
						s.best = INF
						s.stuck = 0.0
						s.leg = (s.leg + 1) % s.route.size()
			var d := to - e.position
			if d.length() > 22:
				walk = d.normalized() * SightData.ROUNDS
				look = d.angle() + (.35 * sin(Run.time * 1.1 + s.seed) if s.route.size() > 0 else 0.0)
			else: look = (e.rotation_face if not s.route.is_empty() else float(s.face)) + (s.sweep * sin(Run.time * .55 + s.seed) if s.route.is_empty() else sin(Run.time * 1.7) * dt * 3)
		"doubt":
			look = (s.at - e.position).angle()
			s.t -= dt
			if s.t <= 0:
				if s.goes:
					_off(e, s.at)
					if s.errand.is_empty(): speak(e, SightData.GOES)
				else: s.mood = "calm"
		"go":
			var d: Vector2 = s.at - e.position
			look = d.angle()
			walk = d.normalized() * SightData.WALK
			# (there, or as near as they can get)
			if d.length() < s.best - 6:
				s.best = d.length()
				s.stuck = 0.0
			else: s.stuck += dt
			if d.length() < (30.0 if s.errand.is_empty() else 46.0) or s.stuck > SightData.STUCK:
				s.mood = "look"
				s.face_at = d.angle()
				s.t = SightData.SEARCH if s.errand.is_empty() else float(s.errand.secs)
		"look":
			s.t -= dt
			if s.errand.is_empty(): look = s.face_at + sin((SightData.SEARCH - s.t) * 2.1) * 1.5
			if s.t <= 0:
				if s.errand.is_empty(): speak(e, SightData.NOTHING)
				elif s.errand.done.is_valid(): s.errand.done.call(e)
				s.errand = {}
				s.mood = "calm"
				s.goes = false
				s.best = INF
				s.stuck = 0.0
	e.rotation_face = lerp_angle(e.rotation_face, look, minf(1, dt * SightData.TURN))
	if walk != Vector2.ZERO: walk = Creatures.steer(e, walk, zone)
	e.move(dt, walk * e.sp * Combat.speed_factor(e, true), zone)
	return true


## One of theirs tied up, or with their hands in the air: whoever sees it raises the alarm.
static func _tied(e: Enemy) -> void:
	for o in Run.E:
		if o == e or o.camp != e.camp or not o.yielded in ["tied", "asking"] or o.wits.get("found", true): continue
		if sees(e, o.position) <= 0: continue
		o.wits.found = true
		e.aggro = true
		e.say(T(SightData.FOUND[randi() % SightData.FOUND.size()]))
		Bandits.alarm(e.camp)
		return


## You run, and you are heard at every stride; you fall, and too.
static func update(dt: float) -> void:
	_any = Run.E.any(func(e): return aware(e))
	if not _any: return
	var P := Run.P
	if _was == Vector2.INF or P.position.distance_to(_was) > 60: _was = P.position
	if P.running and not Artifacts.worn("soles"): _stride += P.position.distance_to(_was)
	_was = P.position
	if _stride > 80:
		_stride = 0.0
		hear(P.position, SightData.RUNNING)


# ---------------------------------------------------------------- from behind

## Whoever has their back to you, within reach, and no idea.
static func back_to(p: Vector2) -> Enemy:
	for e in Run.E:
		if not aware(e) or e.position.distance_to(p) > SightData.BEHIND or Bandits.is_friend(e) or (e.def.get("hidden", false) and e.hidden_t >= 0): continue
		if absf(wrapf((p - e.position).angle() - e.rotation_face, -PI, PI)) > SightData.BEHIND_ANGLE and Heights.step(Run.zone, p, e.position) == 0 and Storeys.together(e, Run.P): return e
	return null


## Is one of theirs looking at this one? Whoever sees them with their hands up, or tied, raises the alarm.
static func watched(e: Enemy) -> bool:
	if _eyes[1] != e.get_instance_id() or Run.time - _eyes[0] > .12 or Run.time < _eyes[0]:
		var l := lit(e.position)
		_eyes = [Run.time, e.get_instance_id(), Run.E.any(func(o): return o != e and o.camp == e.camp and aware(o) and sees(o, e.position, l) > 0)]
	return _eyes[2]


static func take() -> void:
	var e := back_to(Run.P.position)
	if e == null: return
	e.yielded = "asking"
	e.yield_rolled = true
	e.wits.quiet = true
	e.say(T(SightData.TAKEN[randi() % SightData.TAKEN.size()]))
	Sound.play("latch", e.position)
	Run.talk_to = "foe"


# ---------------------------------------------------------------- how it shows

## Over their head: how sure they are.
static func draw_sign(L: CanvasItem, e: Enemy) -> void:
	var s: Dictionary = e.wits
	if e.yielded != "" or Bandits.is_friend(e): return
	if e.aggro: return
	var k: float = maxf(s.sure, SightData.DOUBT if s.mood in ["doubt", "go", "look"] and s.errand.is_empty() else 0.0)
	if k > .06: Look.wtext(L, Look.BODY_BOLD, 20, "?", Vector2(0, -e.r - 20), Color("#e8e0d0").lerp(Color("#ff8a3a"), smoothstep(SightData.DOUBT, 1.0, k)) * Color(1, 1, 1, minf(1, k * 3)))
	# (on the side you aren't; and whether one of theirs is looking)
	if Run.talk_to == "behind" and back_to(Run.P.position) == e:
		var under := Run.P.position.y < e.position.y
		var y: float = e.r + 26 if under else -e.r - 42
		Look.wtext(L, Look.BODY, 14, T(SightData.TAKE).format({"key": Controls.prompt("interact")}), Vector2(0, y), Color("#ffd76a"))
		if watched(e): Look.wtext(L, Look.BODY, 14, T(SightData.WATCHED), Vector2(0, y + (19 if under else -19)), Color("#ff9a7a"))

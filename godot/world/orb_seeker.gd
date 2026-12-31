class_name OrbSeeker
## An orb of yours with the Seeking rune (v0.187, `docs/lanzas-orbes.md`; numbers in RuneData.SEEK_ORB): each element goes after its enemy in a way of its own. This moves it;
## what it does when it strikes is any orb's (Spells.update_spells), and how it looks is OrbSeekFX's. Going round never makes it arrive later than a plain orb:
## what it has lost (`due` - `got`) it makes up for by going faster. Its state, p.sk: {goal, t, v (a plain orb's speed), way (where it is going), at (where it is),
## stage, since (in that stage), tail [[where, when]]}.


static func _sig(el: String) -> Dictionary: return RuneData.SEEK_ORB[el]


static func begin(p: Dictionary) -> void:
	var v := Vector2(p.vx, p.vy)
	p.sk = {"goal": null, "t": 0.0, "v": v.length(), "way": v.normalized(), "at": Vector2(p.x, p.y), "mid": Vector2(p.x, p.y), "stage": "", "since": 0.0, "due": 0.0, "got": 0.0, "had": 0.0,
		"n": 0, "side": 1 if randi() % 2 else -1, "seed": randi() % 997, "leg": 0.0, "lag": v.angle(), "bend": 0.0, "tail": [], "high": 0.0, "look": v.angle(), "brief": 1.0, "swell": 1.0}


static func live(e) -> bool: return e != null and is_instance_valid(e) and e.hp > 0 and not e.sunk


## The one it goes for: the nearest it can get to, never behind it.
static func choose(p: Dictionary, near: float, cone: float) -> Enemy:
	var s: Dictionary = p.sk
	var best: Enemy = null
	var bd := INF
	var floor_: int = p.get("storey", -1)
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.sunk or p.hit.has(e) or (Storeys.on() and not Storeys.reaches(Storeys.yours_now(), e)): continue
		var v: Vector2 = e.position - s.mid
		var d := v.length()
		if d > near: continue
		var a := absf(s.way.angle_to(v))
		if a > cone: continue
		var worth := d * (1 + .4 * a)
		if worth >= bd or Lances._free(s.mid, v / maxf(d, 1), d, floor_) < d - e.r - 10: continue
		bd = worth
		best = e
	return best


static func _go(s: Dictionary, stage: String) -> void:
	s.stage = stage
	s.since = 0.0


static func move(p: Dictionary, dt: float) -> void:
	if p.get("sk", {}).is_empty(): begin(p)
	var s: Dictionary = p.sk
	var D := RuneData.SEEK_ORB
	s.t += dt
	s.since += dt
	if s.goal != null and not live(s.goal):
		s.goal = null
		if s.stage != "past": _go(s, "")
	if s.goal == null and not s.stage in ["past", "straight"]:
		s.goal = choose(p, D.near if s.n == 0 else D.steel.far, D.cone)
		s.had = 0.0
		if s.goal != null and p.el == "wind" and s.due <= s.got + 1: s.due += s.v * D.wind.shuts      # (its last ring takes time: it hurries for it from the start)
		if s.goal != null: s.brief = clampf(s.mid.distance_to(s.goal.position) / 190, .35, 1)
		if s.goal != null: s.far = s.mid.distance_to(s.goal.position)
	if s.goal != null:
		s.had += dt
		# (it has seen it: it gets there, though not for ever)
		if s.had < D.chase: p.life = maxf(p.life, dt * 2 + .02)
	# how much it owes
	var late: float = s.due - s.got
	var v: float = s.v * clampf(1 + maxf(0, late) / 80, 1, _sig(p.el).get("most", D.most))
	s.due += s.v * dt
	var was: Vector2 = s.mid
	var before := Vector2(p.x, p.y)
	match p.el:
		"fire": _fire(p, s, v, dt)
		"water": _water(p, s, v, dt)
		"earth": _earth(p, s, v, dt)
		"wind": _wind(p, s, v, dt)
		"lightning": _lightning(p, s, v, dt)
		"steel": _steel(p, s, v, dt)
		"plant": _plant(p, s, v, dt)
		"frost": _frost(p, s, v, dt)
		"sand": _sand(p, s, v, dt)
		"steam": _steam(p, s, v, dt)
		"light": _light(p, s, v, dt)
		"dark": _dark(p, s, v, dt)
	if s.goal != null:
		var far: float = s.mid.distance_to(s.goal.position)
		s.got += s.far - far
		s.far = far
	else: s.got += was.distance_to(s.mid)
	# (its loops and sways don't take it into a wall it would have passed by)
	if s.at != s.mid and Run.zone.blocks_magic(s.at, p.r, int(p.get("storey", -1))): s.at = s.mid
	p.x = s.at.x
	p.y = s.at.y
	var way: Vector2 = s.at - before
	if way.length() > .05: way = way.normalized()
	else: way = s.way
	# (what it does as it strikes goes by where it is going, at a plain orb's speed)
	if p.el in ["wind", "steam", "light"]: way = s.way
	p.vx = way.x * s.v
	p.vy = way.y * s.v
	s.lag = lerp_angle(s.lag, way.angle(), 1 - exp(-dt * (7 if p.el == "fire" else 9)))
	s.tail.append([s.at, s.t])
	while s.tail.size() > 2 and s.t - s.tail[0][1] > .42: s.tail.pop_front()


## Does it wait before it strikes that one? (wind, until its last ring has shut)
static func waits(p: Dictionary, e: Enemy) -> bool:
	return p.el == "wind" and p.sk.get("goal") == e and p.sk.stage != "shut" and p.sk.get("had", 0.0) < RuneData.SEEK_ORB.chase


## (it has gone through somebody and has blows left)
static func through(p: Dictionary) -> void:
	p.sk.goal = null
	p.sk.n += 1
	p.sk.due = 0.0
	p.sk.got = 0.0
	_go(p.sk, "past")
	if p.el != "steel": _go(p.sk, "")


static func _turn(s: Dictionary, rate: float, dt: float) -> void:
	s.bend = 0.0
	if s.goal == null: return
	var d: float = s.way.angle_to(s.mid.direction_to(s.goal.position))
	# (close by it turns as sharply as it has to: nothing goes round somebody for ever)
	rate *= 1 + 60 / maxf(20, s.mid.distance_to(s.goal.position)) + s.had
	var by := clampf(d, -rate * dt, rate * dt)
	s.way = s.way.rotated(by)
	s.bend = clampf(by / dt / 6, -1, 1)


static func _on(s: Dictionary, by: float) -> void:
	s.mid += s.way * by
	s.at = s.mid


# ---- one by one

static func _fire(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	_turn(s, _sig(p.el).turn, dt)
	_on(s, v * dt)
static func _water(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	_fire(p, s, v, dt)
	if s.t - s.leg > (.035 if s.bend != 0 else .09):
		s.leg = s.t
		OrbSeekFX.leave("wet", s.at - s.way * 14 + s.way.orthogonal() * (s.bend * 13 + randf_range(-6, 6)), 1.0, {"r": randf_range(2.0, 4.8)})
static func _sand(p: Dictionary, s: Dictionary, v: float, dt: float) -> void: _fire(p, s, v, dt)


## Side to side, in spurts, and it swells as it gets near.
static func _steam(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	_turn(s, _sig(p.el).turn, dt)
	s.mid += s.way * v * (1 + .65 * sin(s.t * 21)) * dt
	var near: float = clampf(1 - (s.mid.distance_to(s.goal.position) - 20) / 170, 0, 1) if s.goal != null else 0.0
	s.swell = lerpf(.85, 1.55, near)
	s.at = s.mid + s.way.orthogonal() * sin(s.t * 10.5) * _sig(p.el).sway * s.side * minf(1, s.t * 6) * (1 - near * .7)


## It can't turn in the air: it bounces, and each bounce puts it right.
static func _earth(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	if s.stage == "land":
		s.high = 0.0
		if s.since < D.land: return
		_go(s, "")
		s.leg = 0.0
		s.n += 1
	if s.leg == 0.0:
		s.hop = D.hop
		if s.goal != null:
			var to: Vector2 = s.mid.direction_to(s.goal.position)
			if s.n > 0 or absf(s.way.angle_to(to)) < .2: s.way = to
			else: s.hop = D.first
	var by := v * dt
	s.leg += by
	_on(s, by)
	s.high = sin(PI * clampf(s.leg / s.hop, 0, 1)) * (.6 + .4 * s.hop / D.hop)
	if s.leg >= s.hop:
		_go(s, "land")
		OrbSeekFX.leave("pit", s.mid, 1.5, {"r": p.r * 1.15, "ang": s.way.angle()})
		OrbSeekFX.leave("dust", s.mid, .45, {"r": p.r * 1.4, "ang": s.way.angle()}, true)


## Loop after loop round the line it follows, and the last one round whoever it was after.
static func _wind(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	var k: float = sqrt(s.v / 620)
	if s.stage == "ring":
		var q: float = clampf(s.since / (D.shuts / k), 0, 1)
		s.mid = s.goal.position
		s.leg += s.side * dt * TAU * 1.05 / (D.shuts / k)
		s.at = s.mid + Vector2.from_angle(s.leg) * lerpf(s.wide, s.goal.r * .35, smoothstep(.35, 1.0, q))
		s.way = Vector2.from_angle(s.leg + s.side * PI / 2)
		if q >= 1:
			s.at = s.mid
			_go(s, "shut")
		return
	if s.stage == "shut":
		s.mid = s.goal.position if live(s.goal) else s.mid + s.way * v * dt
		s.at = s.mid
		return
	_turn(s, 9.0, dt)
	s.mid += s.way * v * dt
	if s.n == 0:
		s.n = 1
		s.leg = s.way.angle() - s.side * PI / 2
	s.leg += s.side * dt * D.laps * k
	var ring: float = D.ring * minf(1, s.t * 7 * k)
	s.at = s.mid + Vector2.from_angle(s.leg) * ring
	if s.goal != null and s.mid.distance_to(s.goal.position) < ring + s.goal.r + 4:
		_go(s, "ring")
		var out: Vector2 = s.at - s.goal.position
		s.leg = out.angle()
		# (the way it was already turning round him)
		var going: Vector2 = s.at - Vector2(p.x, p.y)
		if absf(out.cross(going)) > 1: s.side = int(signf(out.cross(going)))
		s.wide = clampf(out.length(), s.goal.r + 14, s.goal.r + 34)


## Straight stretches with sharp corners, first to one side and then to the other.
static func _lightning(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	s.leg += v * dt
	_on(s, v * dt)
	if s.leg < D.leg * (.8 + .4 * OrbFX.rnd(s.seed + s.n)): return
	s.leg = 0.0
	s.n += 1
	if s.goal == null: return
	var to: Vector2 = s.mid.direction_to(s.goal.position)
	if s.mid.distance_to(s.goal.position) > D.leg * 1.25: to = to.rotated(D.aside * s.side)
	s.side = -s.side
	s.way = to
	if not s.has("corners"): s.corners = []
	s.corners.append([s.mid, s.t])
	OrbSeekFX.leave("burn", s.mid, .9, {"r": 5.5})
	OrbSeekFX.leave("spark", s.mid, .2, {"ang": s.way.angle(), "r": 15.0}, true)


## Through the first, round, and back for the second. With nobody else there it flies straight on.
static func _steel(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	s.look += dt * 17
	if s.stage == "past":
		if s.goal == null and s.since > .02:
			s.goal = choose(p, D.far, PI)
			if s.goal == null:
				_go(s, "straight")
				p.life = maxf(p.life, .3)
			else:
				s.far = s.mid.distance_to(s.goal.position)
				s.had = 0.0
		if s.goal != null and s.since * v > D.past: _go(s, "back")
	elif s.stage != "straight": _turn(s, D.back if s.stage == "back" else D.turn, dt)
	_on(s, v * dt)


## It throws him a tendril, and once it has hold of him it reels itself in.
static func _plant(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	if s.goal != null and s.stage == "": _go(s, "throw")
	if s.stage == "throw" and s.since > D.throws: _go(s, "reel")
	if s.stage == "reel":
		s.way = s.way.slerp(s.mid.direction_to(s.goal.position), 1 - exp(-dt * 26)).normalized()
		v = maxf(v, s.v * lerpf(.35, D.reel, clampf(s.since / .2, 0, 1)))
		if s.since > .35: s.way = s.mid.direction_to(s.goal.position)
	elif s.stage == "throw": v = s.v * .7
	_on(s, v * dt)


## It stops dead, turns its point toward him and shoots off.
static func _frost(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	if s.goal != null:
		var to: Vector2 = s.mid.direction_to(s.goal.position)
		if s.stage == "":
			if absf(s.way.angle_to(to)) < .12: _go(s, "shoot")
			else: _go(s, "stop")
			s.from = s.way
		match s.stage:
			"stop":
				var q: float = clampf(s.since / (D.stops * s.brief), 0, 1)
				_on(s, s.v * (1 - q) * dt)
				s.look = s.way.angle()
				if q >= 1: _go(s, "turn")
				return
			"turn":
				s.look = lerp_angle(s.from.angle(), to.angle(), smoothstep(0, D.turns * .85 * s.brief, s.since))
				if s.since >= D.turns * s.brief:
					s.way = to
					_go(s, "shoot")
				return
			"shoot": s.way = to
	s.look = s.way.angle()
	_on(s, v * dt)


## In starts, like a firefly: it flies, stops, looks; and when it sees him, straight there.
static func _light(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	if s.goal != null and s.stage != "sees" and s.stage != "goes" and s.leg <= 0: _go(s, "sees")
	if s.stage == "sees":
		if s.since > D.looks:
			_go(s, "goes")
		return
	if s.stage == "goes":
		s.way = s.mid.direction_to(s.goal.position)
		_on(s, maxf(v, s.v * 1.35) * dt)
		return
	s.leg += dt
	if s.leg > D.dash:
		if s.leg > D.dash + D.rest:
			s.leg = .0001
			s.side = -s.side
			s.n += 1
		else:
			if s.goal != null: s.leg = 0.0
			return
	# (its darts go a little to one side and the other of its line)
	var gain: float = s.v * (D.dash + D.rest) / D.dash
	s.mid += s.way * gain * dt
	var q: float = clampf(s.leg / D.dash, 0, 1)
	s.at = s.mid + s.way.orthogonal() * s.side * 11 * lerpf(-1, 1, smoothstep(0, 1, q)) * minf(1, s.t * 5)


## The other way round: his own shadow reaches for it, takes it in its hand and drags it to him, faster and faster.
static func _dark(p: Dictionary, s: Dictionary, v: float, dt: float) -> void:
	var D := _sig(p.el)
	if s.goal != null and s.stage == "": _go(s, "arm")
	if s.stage == "arm" and s.since > D.arm * s.brief: _go(s, "drag")
	if s.stage == "drag":
		s.way = s.way.slerp(s.mid.direction_to(s.goal.position), 1 - exp(-dt * 16)).normalized()
		if s.since > .3: s.way = s.mid.direction_to(s.goal.position)
		v = s.v * lerpf(.6, D.most, pow(clampf(s.since / .5, 0, 1), 1.5))
	_on(s, v * dt)

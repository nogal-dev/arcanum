class_name Mates
## Those who fight on your side (v0.117, docs/zona-cantera-misiones.md; numbers in MateData), for any place: the stonecutters
## of the quarry are the first. A creature goes for whoever is nearest, you or them; what lands on them hurts them; and they
## crouch, throw stones or fall. With nobody in `list`, creatures behave exactly as they always did.

static var list: Array = []
## Stones in the air: {from, foe, at, t, hit, dmg}.
static var stones: Array = []
## How near something has to be to a creature on its way through (Enemy.march) for it to mind it.
const IN_THE_WAY := 120.0

static func T(s: String) -> String: return TranslationServer.translate(s)


static func clear() -> void:
	for m in list: if is_instance_valid(m): m.queue_free()
	list = []
	stones = []


static func add(world: GameWorld, m: Mate) -> Mate:
	world.creatures.add_child(m)
	list.append(m)
	return m


static func drop(m: Mate) -> void:
	list.erase(m)
	m.queue_free()


static func by(id: String) -> Mate:
	for m in list: if m.id == id: return m
	return null


## (Whoever you have hired is nobody of the place's: no quest counts on them, nor gives them anything to do.)
static func people() -> Array: return list.filter(func(m): return m.kind == "person" and m.hire == "")


## Everyone within that far of p says or does nothing here: how many still stand.
static func near(p: Vector2, r: float) -> Array: return list.filter(func(m): return m.standing() and m.hire == "" and m.position.distance_to(p) < r)


# ---------------------------------------------------------------- what the creatures see

## Whom a creature goes for: the nearest, a little rather you; what you strike turns on you.
static func prey(e: Enemy) -> Body:
	var P: Body = Run.P
	if e.yielded != "" or e.trouble != "": return P
	if e.after != null and is_instance_valid(e.after) and e.after.hp > 0: return e.after      # (set on somebody, and nothing else)
	if Hired.dares(e): return Hired.m
	if Run.time - e.angry < MateData.ANGRY and P.hp > 0: return P
	var best := P
	var bd := P.position.distance_to(e.position) if P.hp > 0 else INF
	if e.prey == P: bd *= MateData.STICK
	for m in list:
		if not m.standing() or m.id == "salt" or m.prized: continue
		var d: float = m.position.distance_to(e.position) * (MateData.CART_LESS if m.kind == "cart" else MateData.LESS * m.bait)
		if m.id == "knell":      # (it calls them, but only on the water)
			if not Knell.stirred() or not e.has_meta("knell") and not Tide.swims(e): continue
			d *= KnellData.LURES
		if e.prey == m: d *= MateData.STICK
		if d < bd:
			bd = d
			best = m
	e.prey = best
	return best


## One on its way through: along its points, and gone at the last.
static func marching(e: Enemy) -> Vector2:
	var to: Vector2 = e.march[0] - e.position
	if to.length() < 40:
		e.march.pop_front()
		if e.march.is_empty():
			e.no_death = true
			e.hp = 0
			return Vector2.ZERO
		to = e.march[0] - e.position
	return to.normalized() * 1.35


## An attack that lands (Creatures.resolve_tele): on them too. A line stops at your raised shield, and doesn't reach who is behind.
static func land(t: Dictionary) -> void:
	var a := Vector2(t.x, t.y)
	var b := Vector2(t.x2, t.y2)
	var stop := INF
	if t.kind == "line" and Run.shield_faces(t.x, t.y):
		var k := Hits.you_along(a.x, a.y, b.x, b.y, t.w)
		if k >= 0: stop = k
	for m in list:
		if not m.standing(): continue
		var hit := false
		if t.kind == "line":
			var k := Hits.mate_along(m, a, b, t.w)
			hit = k >= 0 and k < stop
		elif t.kind == "ring": hit = Hits.mate_touch(m, a, t.r)
		elif t.kind == "chain" and not t.has("took"):      # (it jumps to whoever it was aimed at, and to nobody else)
			hit = m.position.distance_to(b) < m.r + 34 and m.position.distance_to(a) < t.r + m.r
			if hit: t.took = m.position
		if hit: hurt(m, t.dmg, t.el, a)


static func bolt(p: Dictionary) -> bool:
	for m in list:
		if m.standing() and Hits.mate_touch(m, Vector2(p.x, p.y), p.r, true):
			hurt(m, p.dmg, p.el, Vector2(p.x - p.vx, p.y - p.vy))
			return true
	return false


static func wave(w: Dictionary, width: float) -> void:
	if not w.has("mates"): w.mates = []
	for m in list:
		if not m.standing() or w.mates.has(m): continue
		if Hits.mate_front(m, w.x, w.y, Vector2(w.dx, w.dy), 14, width):
			w.mates.append(m)
			hurt(m, w.dmg, w.el, Vector2(w.x - w.dx * 40, w.y - w.dy * 40))


static func burst(r: Dictionary) -> void:
	for m in list: if m.standing() and Hits.mate_touch(m, Vector2(r.x, r.y), r.r): hurt(m, r.dmg, r.el, Vector2(r.x, r.y))


static func hurt(m: Mate, dmg: float, el: String, from: Vector2) -> void:
	if not m.standing() or m.id == "salt" or m.prized or m.mind == "work" and Sinking.out(): return      # (nobody is after the salt, nor can touch it)
	if m.id == "knell" and not Knell.stirred() or m.sits > 0 and Rest.walled(): return
	if not Run.RINGS.is_empty() and Rings.halo(m, dmg, from): return
	if not Run.ARMS.is_empty():
		dmg = Armours.covers(m, dmg, from)
		if dmg <= 0: return
	dmg *= m.frail
	m.hp -= dmg
	m.hurt_at = Run.time
	Run.txt(m.x + randf_range(-7, 7), m.y - m.r - 6, str(roundi(dmg)), Color("#ffb08a"))
	Sound.play("hit_" + (el if el != "" else "earth"), m.position, -8)
	if m.kind == "cart":
		if m.id == "knell": Knell.hurt(m)
		elif m.hp <= 0: Quarry.cart_broken(m)
		return
	var push := (m.position - from).normalized() * (0.0 if m.id == "gorm" else 160.0)
	m.kx += push.x
	m.ky += push.y
	m.fear = MateData.SCARED_SECS
	m.wind = 0.0
	if m.hp <= 0:
		m.hp = 0
		m.mind = "down"
		m.down_t = MateData.DOWN
		if Deaf.leads(m): m.say(DeafWords.FALLS[m.id], true)
		elif m.hire != "": Hired._say("falls", true)
		else: m.say(QuarryWords.FALLS[randi() % QuarryWords.FALLS.size()], true)
		Run.ring(m.x, m.y, 26, Color("#c8b89a"), .4)


# ---------------------------------------------------------------- their mind

static func update(dt: float, zone: Zone) -> void:
	if list.is_empty() and stones.is_empty(): return
	_fly(dt)
	for m: Mate in list:
		m.swing = maxf(0, m.swing - dt)
		m.threw = maxf(0, m.threw - dt)
		if m.kind == "cart" or m.mind == "gone": continue
		if Run.P.position.distance_squared_to(m.position) > Creatures.SLEEP * Creatures.SLEEP and not m.mind in ["go", "follow"]:
			if m.is_processing(): m.set_process(false)
			continue
		if not m.is_processing(): m.set_process(true)
		if m.mind == "down":
			_down(m, dt, zone)
			continue
		if Deaf.leads(m):
			Deaf.mind(m, dt, zone)
			continue
		if Rest.sits(m, dt, zone): continue
		m.hp = minf(m.max, m.hp + m.max * .02 * dt) if Run.time - m.hurt_at > 8 else m.hp
		var foe := _nearest(m) if m.hire == "" else Hired.foe(m)
		var d := m.position.distance_to(foe.position) if foe != null else INF
		m.foe = foe
		m.cd -= dt
		if m.brave == 0:
			m.fear = MateData.SCARED_SECS if d < MateData.SCARED and foe.march.is_empty() or d < MateData.SCARED * .7 else maxf(0, m.fear - dt)
			if m.fear > 0:
				if foe != null: m.look = lerp_angle(m.look, (m.position - foe.position).angle(), minf(1, dt * 8))
				m.move(dt, Vector2.ZERO, zone)
				continue
		else: m.fear = 0.0
		if m.mind == "push": continue      # (their cart takes them; they let go of it to fight: "stay")
		var walk := Vector2.ZERO
		# (whoever has their hands busy doesn't throw, and stays at it whatever comes down)
		var dodge := _out_of(m) if not m.busy or m.mind != "work" else Vector2.ZERO
		if dodge != Vector2.ZERO: walk = dodge * MateData.RUN
		elif m.wind > 0:
			m.wind -= dt
			if foe != null: m.look = lerp_angle(m.look, (foe.position - m.position).angle(), minf(1, dt * 14))
			if m.wind <= 0 and foe != null:
				if m.hire != "": Hired.shoot(m, foe)
				else: _throw(m, foe)
		elif m.hire != "" and foe != null: walk = Hired.act(m, foe, d, dt)
		elif m.brave > 0 and foe != null and d < MateData.THROW and not m.busy: walk = _fight(m, foe, d)
		else: walk = _errand(m)
		walk += _apart(m)
		if walk.length() > 12:
			walk = walk.limit_length(MateData.RUN)
			var way := Creatures.steer(m, walk.normalized(), zone)
			if way == Vector2.ZERO and (m.mind == "follow" or m.busy): way = Creatures.unstick(m, walk.normalized(), zone)
			walk = way * walk.length() * m.limp
			if way != Vector2.ZERO and m.wind <= 0: m.look = lerp_angle(m.look, way.angle(), minf(1, dt * 9))
		elif walk.length() < 4: walk = Vector2.ZERO
		m.move(dt, walk, zone)


## Someone on the ground: up again by themselves, sooner with a hand.
static func _down(m: Mate, dt: float, zone: Zone) -> void:
	m.move(dt, Vector2.ZERO, zone)
	var hand := Run.P.position.distance_to(m.position) < MateData.HELP
	# (whoever has somebody in front of them has no hand to spare for one who bleeds)
	for o in list: if o != m and o.kind == "person" and o.standing() and not o.crouched() and o.position.distance_to(m.position) < MateData.HELP and (m.lasts <= 0 or o.foe == null): hand = true
	# (some won't get up unless somebody is with them, nor last for ever)
	if m.lasts > 0 and not hand:
		m.bled += dt * (MateData.PRESSED if Run.E.any(func(e): return e.aggro and e.hp > 0 and e.yielded == "" and e.position.distance_to(m.position) < MateData.HELP + e.r) else 1.0)
		if m.bled >= m.lasts:
			if m.hire != "": Hired.finished(m)
			else: OpenDoor.dies(m)
		return
	m.down_t -= dt * (MateData.HELPED if hand else 1.0)
	if m.down_t > 0: return
	m.mind = "stay"
	m.hp = m.max * MateData.UP_WITH
	m.fear = 0.0
	if m.hire != "":
		m.mind = "follow"
		m.bled = 0.0
		return Hired._say("up", true)
	if m.brave > 0: m.say(QuarryWords.UP[randi() % QuarryWords.UP.size()])


static func _nearest(m: Mate) -> Enemy:
	var best: Enemy = null
	var bd := MateData.THROW + 60.0
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "" or e.yielded != "" or Colossus.left_alone(e) or Cage.left_alone(e) or (e.camp != "" and not e.aggro): continue
		var d := e.position.distance_to(m.position)
		if d < bd:
			bd = d
			best = e
	return best


## A stone when it is due, the pick for what is on top of them, and some room between.
static func _fight(m: Mate, foe: Enemy, d: float) -> Vector2:
	var to := (foe.position - m.position) / maxf(d, 1)
	if d < MateData.PICK + foe.r:
		m.look = to.angle()
		if m.cd <= 0:
			m.cd = MateData.PICK_CD
			m.swing = .3
			if Colossus.is_it(foe) and Colossus.together(): Colossus.stone(.5)
			else: Combat.deal(foe, MateData.PICK_DMG * m.arm * pow(1.15, foe.lvl), Color("#e8dcc0"), false)
			Sound.play("hit_steel", foe.position, -8, randf_range(.9, 1.1))
		return Vector2.ZERO
	if m.cd <= 0:
		m.cd = randf_range(MateData.THROW_CD[0], MateData.THROW_CD[1])
		m.wind = MateData.WIND_UP
		return Vector2.ZERO
	m.look = lerp_angle(m.look, to.angle(), .2)
	if m.brave > 1 and d > MateData.PICK + foe.r: return to * MateData.WALK
	return -to * MateData.WALK * .8 if d < MateData.KEEP else Vector2.ZERO


## Out of what is about to land on them (a line or a ring drawn on the ground).
static func _out_of(m: Mate) -> Vector2:
	for t in Run.TE:
		if t.t > .6 or _slips(m, t): continue
		var a := Vector2(t.x, t.y)
		if t.kind == "line":
			var b := Vector2(t.x2, t.y2)
			if Run.on_segment(m.x, m.y, a.x, a.y, b.x, b.y, t.w + m.r + 6) < 0: continue
			var n := (b - a).normalized().orthogonal()
			return n * (1 if (m.position - a).dot(n) >= 0 else -1)
		if t.kind == "ring" and m.position.distance_to(a) < t.r + m.r + 6: return a.direction_to(m.position) if a.distance_to(m.position) > 1 else Vector2.RIGHT
	return Vector2.ZERO


## They don't see this one coming (each decides once).
static func _slips(m: Mate, t: Dictionary) -> bool:
	if m.clumsy <= 0: return false
	if not t.has("slips"): t.slips = {}
	if not t.slips.has(m.id): t.slips[m.id] = randf() < m.clumsy
	return t.slips[m.id]


## Where they are going when nothing is happening.
static func _errand(m: Mate) -> Vector2:
	var P := Run.P
	match m.mind:
		"go":
			if m.to.is_empty(): return Vector2.ZERO
			var d: Vector2 = m.to[0] - m.position
			var last := m.to.size() == 1
			if d.length() < (8.0 if last else 26.0):
				m.to.pop_front()
				if m.to.is_empty() and m.mind == "go": m.mind = "stay"
				return Vector2.ZERO
			var v := m.sp if m.sp > 0 else MateData.WALK
			return d.normalized() * (minf(v, maxf(40, d.length() * 6)) if last else v)
		"follow":
			var d := P.position - m.position
			if d.length() < MateData.FOLLOW: return Vector2.ZERO
			var v := MateData.RUN if d.length() > MateData.LAG else MateData.WALK * 1.15
			if Heights.has(Run.zone) and (Heights.level(Run.zone, m.position) != Heights.level(Run.zone, P.position) or d.length() > 420 or Heights.step(Run.zone, m.position, m.position + d.normalized() * 40) != 0):
				var way := Heights.toward_player(Run.zone, m.position)
				if way != Vector2.ZERO: return way * MateData.RUN
			return d.normalized() * v
		"stay":
			var d := m.home - m.position
			if d.length() > 14: return d.normalized() * minf(MateData.WALK, d.length() * 4)
			if P.position.distance_to(m.position) < 110: m.look = lerp_angle(m.look, (P.position - m.position).angle(), .12)
	return Vector2.ZERO


static func _apart(m: Mate) -> Vector2:
	var out := Vector2.ZERO
	var room := MateData.APART_FIGHT if m.foe != null and m.brave > 1 else MateData.APART
	for o in list:
		if o == m or o.kind != "person" or not o.standing(): continue
		var d: Vector2 = m.position - o.position
		if d.length() < room and d != Vector2.ZERO: out += d.normalized() * (room - d.length()) * (5 if room == MateData.APART else 9)
	var p := m.position - Run.P.position
	if p.length() < 24 and p != Vector2.ZERO: out += p.normalized() * (24 - p.length()) * 6
	return out


# ---------------------------------------------------------------- stones

static func _throw(m: Mate, foe: Enemy) -> void:
	throw_at(m, foe, randf() > MateData.MISS)


static func throw_at(m: Mate, foe: Enemy, hit := true, dmg := -1.0) -> void:
	var f := Vector2.from_angle(m.look)
	m.threw = .32
	stones.append({"from": m.position + f.orthogonal() * 10 + f * 8, "foe": foe, "at": foe.position + (Vector2.ZERO if hit else Vector2.from_angle(randf() * TAU) * (foe.r + 26)), "t": 0.0, "hit": hit,
		"dmg": dmg if dmg >= 0 else MateData.STONE * m.arm * pow(1.15, foe.lvl), "spin": randf() * TAU, "who": m.id})
	Sound.play("dash", m.position, -16, randf_range(1.3, 1.6))


static func _fly(dt: float) -> void:
	for s in stones:
		s.t += dt / MateData.FLY
		if s.hit and is_instance_valid(s.foe) and s.foe.hp > 0: s.at = s.foe.position
		if s.t < 1: continue
		if s.get("arrow", false) and is_instance_valid(s.foe) and s.foe.hp > 0: Hired.landed(s)
		Run.ring(s.at.x, s.at.y, 9, Color("#c8b89a"), .2)
		Sound.play("hit_earth", s.at, -9, randf_range(1.1, 1.4))
		if s.hit and is_instance_valid(s.foe) and s.foe.hp > 0:
			if Colossus.is_it(s.foe) and Colossus.together(): Colossus.stone()
			else: Combat.deal(s.foe, s.dmg, Color("#e8dcc0"), false)
			s.foe.aggro = true
	stones = stones.filter(func(s): return s.t < 1)


## The stones, over everyone (drawn by the zone's own layer).
static func draw_stones(ci: CanvasItem) -> void:
	for s in stones:
		var p: Vector2 = (s.from as Vector2).lerp(s.at, s.t)
		if s.get("arrow", false):
			Hired.arrow(ci, p, ((s.at as Vector2) - s.from).angle(), s.good)
			continue
		var up := sin(s.t * PI) * 34
		Shade.disc(ci, p + Vector2(3, 5), 4)
		ci.draw_circle(p - Vector2(0, up), 5.4, Color("#2a2620"))
		ci.draw_circle(p - Vector2(1, up + 1), 4.2, Color("#a59a86"))

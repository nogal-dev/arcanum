class_name Colossus
extends Node2D
## The Quarry Colossus (v0.119, docs/zona-cantera-misiones.md §3; places and numbers in ColossusData, words in ColossusWords, who says
## what in ColossusTalk, how it looks in ColossusArt). Asleep, it is a heap of cut blocks with the quarrymen's marks. Woken by you
## alone it fights as any guardian does, and its stones come together again when you go. In the quarrymen's quest, "A heap of stones",
## it can be broken for ever: their stones open a crack, you bring it down on its knees through it, one of them drives a wedge in
## while you cover them, and the wedge swells with water. Three, and it splits.
##
## Save.d.colossus: state "" (not yet), "fight", "over" (broken, and Thora has something to say), "done" (the quarry is at work:
## world/quarry_works.gd); awake: it has got up already; wedges: those that stay in it; dead: whoever fell that day; lies: where it
## was broken; at: when it was all over (Save.d.played).

## What lives while you are here: {world, zone, e, mode, t, at, face, crack...}. mode: "" (nothing there), "heap" (only stones, for now),
## "sleep", "rise", "up", "kneel", "split", "gone" (in pieces).
static var w := {}
static var _full = null
const ZONE := QuarryData.ZONE

var _over_node: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * ColossusData.T
static func _d() -> Dictionary:
	var d = Save.d.get("colossus")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.colossus = {}
	Save.d.colossus.merge({"state": "", "awake": false, "wedges": 0, "dead": [], "lies": [], "at": 0.0})
	_full = Save.d.colossus
	return Save.d.colossus
static func state() -> String: return Save.d.colossus.get("state", "") if Save.d.get("colossus") is Dictionary else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and Run.zone == w.zone
## The quarry is theirs again, and at work.
static func works() -> bool: return state() == "done"
## Thora has made up her mind, and is waiting for you.
static func due() -> bool: return state() == "" and (OpenDoor.end() in ["unseen", "seen"] or OpenDoor.turned())
static func is_it(e) -> bool: return e is Enemy and w.get("e") != null and is_instance_valid(w.e) and w.e == e
## It is the quarrymen's fight, and not only yours.
static func together() -> bool: return on() and state() == "fight"
static func fighting() -> bool: return together() and w.on
## Nobody throws anything at it: it is a heap of stones, or on its knees with one of them at it.
static func left_alone(e: Enemy) -> bool: return is_it(e) and w.mode != "up"
static func asleep(e: Enemy) -> bool: return is_it(e) and w.mode in ["sleep", "rise"]
static func boss_at() -> Vector2:
	var b: Dictionary = WorldData.ZONES[ZONE].boss
	return Vector2(b.x, b.y)
static func wedges() -> int: return int(_d().wedges)


## Whether its zone has it: 1 always (the quest needs it), -1 never again, 0 as any other guardian.
static func wanted(zone_id: String) -> int:
	if zone_id != ZONE or state() == "": return 0
	return 1 if state() == "fight" else -1


## Where the fight leaves you when you start it, come back to it or fall in it.
static func start() -> Vector2: return sq(ColossusData.YOU if not _d().awake else ColossusData.AGAIN)
static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != ZONE or state() != "fight": return {}
	var at := start()
	return {"zone": ZONE, "x": at.x, "y": at.y, "say": ColossusWords.BACK}


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != ZONE: return
	w = {"world": world, "zone": zone, "e": null, "mode": "", "t": 0.0, "at": boss_at(), "face": PI / 2, "crack": 0.0, "glow": 0.0, "blows": {"c": 0.0, "held": 0.0, "last": -9.0}, "man": null, "drive": 0.0, "wedge": "", "spot": Vector2.ZERO,
		"arm": {}, "swing": 0.0, "atk": 0, "cd": 1.5, "stomp": 5.0, "blocks": [], "flying": [], "shards": [], "dust": [], "bucket": {"m": null, "stage": ""}, "scene": "", "st": 0.0, "on": false, "call": 5.0, "said": {}, "shake": 0.0, "walked": 0.0, "body": null}
	for e: Enemy in Run.E:
		if e.def.id != "colossus": continue
		w.e = e
		e.r = ColossusData.R
		for c in e.get_children(): if c is CollisionShape2D: c.shape.radius = ColossusData.FEET
	match state():
		"":
			if w.e != null: w.mode = "sleep"
			elif OpenDoor.empty_pit(ZONE): w.mode = "heap"
			elif Run.boss_down.get("colossus", false): w.mode = "gone"
		"fight": _lay_fight()
		"over": _lay_over()
	if w.mode in ["heap", "sleep"]: _solid(true)
	if state() != "done" and w.mode != "gone":
		for q in ColossusData.LOOSE: w.blocks.append({"p": sq(q), "a": deg_to_rad(q[2]), "n": q[3], "body": Quarry._solid(zone, sq(q), deg_to_rad(q[2]), Vector2(26 if q[3].begins_with("block-1-") else 38, 26))})
	var view := Colossus.new()
	view.name = "Colossus"
	view.z_index = 1
	Shade.join(view)
	zone.add_child(view)


## While it is only a heap you walk round it.
static func _solid(there: bool) -> void:
	if w.body != null: w.body.queue_free()
	w.body = null
	if not there: return
	var b := StaticBody2D.new()
	b.collision_mask = 0
	b.collision_layer = Zone.L_WALK | Zone.L_MAGIC if w.mode == "heap" else Zone.L_WALK
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 68
	s.shape = c
	b.add_child(s)
	b.position = w.at
	w.zone.add_child(b)
	w.body = b


static func _lay_fight() -> void:
	var d := _d()
	if OpenDoor.turned(): d.awake = true      # (what came out of that door woke it days ago)
	var e: Enemy = w.e
	w.mode = "up" if d.awake else "sleep"
	w.scene = "" if d.awake else "look"
	e.no_death = false
	e.aggro = false
	for m in Mates.people():
		if m.id == "berit" and OpenDoor.turned(): continue
		var post: Array = DoorData.POSTS[m.id] if d.awake else ColossusData.POSTS[m.id]
		_put(m, sq(post), deg_to_rad(post[2]))
		m.brave = 1
		m.arm = ColossusData.ARM
		m.frail = ColossusData.FRAIL
		m.bait = ColossusData.BAIT
		m.clumsy = ColossusData.CLUMSY
		m.lasts = DoorData.BLEED if DoorData.MORTAL.has(m.id) else 0.0
		m.holds = "pick" if m.id in ["roald", "merrin", "aila", "ansel"] else ""
	w.bucket = {"m": Mates.by("jory" if OpenDoor.turned() or Mates.by("berit") == null else "berit"), "stage": "empty" if OpenDoor.turned() else "full"}


static func _put(m: Mate, at: Vector2, look: float) -> void:
	m.position = at
	m.home = at
	m.look = look
	m.set_meta("look", look)
	m.mind = "stay"
	m.to = []
	m.busy = false


## Broken: they stand round what is left.
static func _lay_over() -> void:
	w.mode = "gone"
	w.t = 9.0
	if _d().lies.size() == 2: w.at = Vector2(_d().lies[0], _d().lies[1])
	_gather()


static func _gather() -> void:
	for m in Mates.people():
		if m.mind == "gone" or (m.id == "berit" and OpenDoor.turned()): continue
		m.hp = m.max
		m.fear = 0.0
		m.wind = 0.0
		m.holds = ""
		var q: Array = ColossusData.AFTER[m.id]
		_put(m, _free(w.at + sq(q), 12), deg_to_rad(q[2]))


## The nearest place to p where a body fits.
static func _free(p: Vector2, r: float) -> Vector2:
	for far in [0, 24, 48, 72, 96, 130]:
		for a in (1 if far == 0 else 12):
			var q: Vector2 = p + Vector2.from_angle(a * TAU / 12) * far
			if not w.zone.bad_step(q, r + 2) and Heights.level(w.zone, q) < .5: return q
	return p


# ---------------------------------------------------------------- what hits it

## Your magic on it, in the quarrymen's fight: true if that is all it does. (Alone, it is a guardian like the others.)
static func shrugs(e: Enemy, el: String, form: String) -> bool:
	if not is_it(e): return false
	if not together(): return w.mode == "rise"
	if w.scene == "look": _wake()
	var held := form in SpireData.HELD_FORMS
	var k: float = SpireData.IMPULSE.get(form, .8)
	match w.mode:
		"up":
			if w.crack < 1:
				if Run.time - w.blows.last > .3:
					w.blows.last = Run.time
					w.crack = minf(.98, w.crack + ColossusData.CHIP)
					Run.ring(e.x, e.y, e.r * .8, Color("#c8b89a"), .2)
				_once("nothing", ColossusWords.NOTHING)
				return true
			if absf(angle_difference(w.face, (Run.P.position - e.position).angle())) < ColossusData.FRONT:
				if Run.time - w.get("arms_at", -9.0) > 1.6:
					w.arms_at = Run.time
					Run.txt(e.x, e.y - e.r - 20, T(ColossusWords.ARMS), "#b9b3dc", false, 1.6)
				return true
			_blow(k, held)
			if w.blows.c >= ColossusData.DOWN_WITH: _kneel()
		"kneel":
			if w.wedge == "dry" and ColossusData.SWELLS.has(el): _wet(el)
			elif not w.arm.is_empty():
				_blow(k, held)
				if w.blows.c >= ColossusData.STAGGER: _stopped()
	return true


static func _blow(k: float, held: bool) -> void:
	var b: Dictionary = w.blows
	if held: b.held = .3
	elif Run.time - b.last > .12:
		b.last = Run.time
		b.c += k
		w.shake = 1.0
		Sound.play("hit_earth", w.at, 0, .8)


static func _once(what: String, line: String) -> void:
	if w.said.has(what): return
	w.said[what] = true
	Run.toast(T(line), Color("#e8d9c0"))


## One of their stones, always in the same place.
static func stone(k := 1.0) -> void:
	if not fighting() or w.mode != "up" or w.crack >= 1: return
	w.crack = minf(1, w.crack + ColossusData.STONE[mini(wedges(), 2)] * k)
	w.shake = maxf(w.shake, .4)
	if w.crack < 1: return
	Sound.play("creak", w.at, 4, .6)
	Sound.play("hit_earth", w.at, 2, .6)
	Run.shake = maxf(Run.shake, .3)
	Run.ring(w.at.x, w.at.y, 90, Color("#ff9a4a"), .5)
	_shout(["jory", "thora", "dunstan"], ColossusWords.OPEN)


static func _shout(ids: Array, lines) -> void:
	for id in ids:
		var m := Mates.by(id)
		if m != null and m.standing(): return m.say(lines[randi() % lines.size()] if lines is Array else lines, true)


# ---------------------------------------------------------------- on its knees

static func _kneel() -> void:
	w.mode = "kneel"
	w.t = 0.0
	w.blows.c = 0.0
	w.blows.held = 0.0
	w.drive = 0.0
	w.wedge = ""
	w.man = null
	w.cd = ColossusData.SWIPE.first
	_drop_arm()
	Sound.play("groan", w.at, 4, .7)
	Sound.play("hit_earth", w.at, 5, .5)
	Run.shake = maxf(Run.shake, .7)
	for i in 3: Run.ring(w.at.x, w.at.y, 80 + i * 40, Color("#c8b89a"), .5 + i * .1)
	_puff(w.at + Vector2.from_angle(w.face) * 60, 90, 10)


## The end of the crack that is nearer to somebody, where there is room to stand.
static func _by_crack(p: Vector2, back := 0.0) -> Vector2:
	var n := Vector2.from_angle(w.face).orthogonal()
	var a: Vector2 = w.at + n * (ColossusData.R + 10) - Vector2.from_angle(w.face) * back
	var b: Vector2 = w.at - n * (ColossusData.R + 10) - Vector2.from_angle(w.face) * back
	if a.distance_to(p) > b.distance_to(p):
		var c := a
		a = b
		b = c
	return b if w.zone.bad_step(a, 12) and not w.zone.bad_step(b, 12) else a


static func _kneeling(dt: float) -> void:
	w.t += dt
	var e: Enemy = w.e
	if w.wedge == "wet":
		if w.t > 1.1: _split() if wedges() >= ColossusData.WEDGES else _stand()
		return
	if w.t > ColossusData.KNEELS: return _stand()
	# whoever runs to it, and the next one if they fall
	if w.wedge == "" and (w.man == null or not w.man.standing()):
		if w.man != null: w.man.busy = false
		w.man = null
		for id in ColossusData.WEDGERS:
			var m := Mates.by(id)
			if m == null or not m.standing() or m == w.bucket.m: continue
			if w.man == null or m.position.distance_to(w.at) < w.man.position.distance_to(w.at): w.man = m
		if w.man != null:
			w.man.busy = true
			w.man.holds = "pick"
			w.man.mind = "work"
			w.spot = _by_crack(w.man.position)
			w.man.say(ColossusWords.RUNS[randi() % ColossusWords.RUNS.size()], true)
	if w.man != null and w.wedge == "":
		var d: Vector2 = w.spot - w.man.position
		if d.length() > 12: _walk(w.man, w.spot)
		else:
			w.man.mind = "work"
			w.man.to = []
			w.man.look = lerp_angle(w.man.look, (w.at - w.man.position).angle(), minf(1, dt * 12))
			var was: float = w.drive
			w.drive += dt / ColossusData.DRIVES
			if floorf(was * 7) != floorf(w.drive * 7):
				w.man.swing = .3
				Sound.play("hit_steel", w.at, -2, .8 + .08 * w.drive * 7)
				w.shake = maxf(w.shake, .3)
			if w.drive >= 1:
				w.wedge = "dry"
				w.man.say(ColossusWords.IN[randi() % ColossusWords.IN.size()], true)
				w.man.busy = false
				w.man.mind = "stay"
	_carry(dt)
	# its arms: for whoever is working on it, unless it would rather have you
	if not w.arm.is_empty(): return
	w.cd -= dt
	if w.cd > 0: return
	var P := Run.P
	var who: Body = null
	if P.hp > 0 and P.position.distance_to(w.at) < ColossusData.LOOKS_AT and absf(angle_difference(w.face, (P.position - e.position).angle())) < .8: who = P
	elif w.man != null and w.wedge == "" and w.man.standing() and w.man.position.distance_to(w.at) < 130: who = w.man
	elif w.bucket.m != null and w.bucket.m.standing() and w.bucket.m.position.distance_to(w.at) < 130: who = w.bucket.m
	if who == null: return
	w.cd = ColossusData.SWIPE.every * (1 - ColossusData.FASTER * wedges())
	_raise("swipe", ColossusData.SWIPE, who.position)


static func _walk(m: Mate, to: Vector2) -> void:
	m.mind = "go"
	m.sp = MateData.RUN
	m.to = [to]


static func _wet(el: String) -> void:
	w.wedge = "wet"
	w.t = 0.0
	_d().wedges = wedges() + 1
	_drop_arm()
	Sound.play("creak", w.at, 6, .55)
	Run.after(.4, func(): if on(): Sound.play("creak", w.at, 6, .45))
	Run.ring(w.at.x, w.at.y, 70, Color(MagicData.ELEMENTS[el].c), .5)
	Run.shake = maxf(Run.shake, .4)
	w.shake = 1.6
	Run.toast(T(ColossusWords.SWELLS[clampi(wedges() - 1, 0, 2)]), Color("#ffd76a"))
	Save.save()


## Up again, and in no good mood. What was not wetted, it shakes out.
static func _stand() -> void:
	if w.wedge != "wet" and (w.wedge == "dry" or w.drive > .15): Run.toast(T(ColossusWords.LOST), Color("#ff9a7a"))
	w.crack = 0.0 if w.wedge == "wet" else ColossusData.STAYS
	w.mode = "up"
	w.t = 0.0
	w.wedge = ""
	w.drive = 0.0
	w.blows.c = 0.0
	w.blows.held = 0.0
	if w.man != null:
		w.man.busy = false
		w.man.mind = "stay"
	w.man = null
	_drop_arm()
	w.cd = 1.2
	w.stomp = .1
	Sound.play("groan", w.at, 5, .9)


## The bucket: straight to the crack if it is full, and by the pool first if it isn't.
static func _carry(dt: float) -> void:
	var b: Dictionary = w.bucket
	var m: Mate = b.m
	if m == null or not is_instance_valid(m) or m.mind == "gone": return
	if m.mind == "down":
		m.busy = false
		if b.stage != "": b.stage = "empty"
		return
	var wanted_: bool = w.mode == "kneel" and w.wedge != "wet" and (w.wedge == "dry" or w.drive > .1)
	match b.stage:
		"full", "waits":
			if not wanted_:
				if m.busy:
					m.busy = false
					m.mind = "stay"
				b.stage = "full"
				return
			if b.stage == "full":
				b.stage = "waits"
				m.busy = true
				m.holds = "buckets"
				m.say(ColossusWords.BUCKET, true)
			var to := _by_crack(m.position, 0.0 if w.wedge == "dry" else -30.0)
			if m.position.distance_to(to) > 26: _walk(m, to)
			elif w.wedge == "dry":
				b.stage = "empty"
				m.holds = ""
				_wet("water")
			else:
				m.mind = "work"
				m.to = []
		"empty":
			# (Berit fills it again as soon as she can; Jory only goes when there is something to wet)
			if m.id == "jory" and not wanted_: return
			if m.id == "jory" and not w.said.has("jory"):
				w.said.jory = true
				_shout(["thora", "dunstan"], ColossusWords.NO_BERIT)
				Run.after(1.3, func(): if on() and is_instance_valid(m) and m.standing(): m.say(ColossusWords.J_BUCKET, true))
			b.stage = "fill"
			b.t = 0.0
			m.busy = true
			m.holds = "buckets"
			_walk(m, sq(ColossusData.FILL))
		"fill":
			if m.position.distance_to(sq(ColossusData.FILL)) > 30: return _walk(m, sq(ColossusData.FILL))
			m.mind = "work"
			b.t += dt
			if b.t < ColossusData.FILLS: return
			Sound.play("hit_water", m.position, -6)
			b.stage = "full"
			m.busy = false
			m.mind = "stay"


# ---------------------------------------------------------------- its arms

static func _raise(kind: String, n: Dictionary, at: Vector2, late := 0.0) -> void:
	var t: float = n.t + late
	var tele := {"kind": "ring", "x": at.x, "y": at.y, "x2": 0.0, "y2": 0.0, "r": n.r, "w": 0.0, "t": t, "total": t, "el": "earth", "form": "orb" if kind == "throw" else "nova", "dmg": w.e.dmg * n.k, "who": "colossus", "colossus": kind}
	Run.TE.append(tele)
	w.blows.c = 0.0
	if kind == "throw":
		# a block from the ground, or one it tears out of the floor
		var from: Vector2 = w.at + Vector2.from_angle(w.face) * 70
		var n_ := "block-1-1"
		var best: Dictionary = {}
		for b in w.blocks: if b.p.distance_to(w.at) < ColossusData.NEAR_BLOCK and (best.is_empty() or b.p.distance_to(w.at) < best.p.distance_to(w.at)): best = b
		if not best.is_empty():
			from = best.p
			n_ = best.n
			best.body.queue_free()
			w.blocks.erase(best)
		else: _puff(from, 40, 5)
		w.flying.append({"from": from, "to": at, "t": 0.0, "total": t, "n": n_, "spin": randf() * TAU, "side": 1 if w.flying.is_empty() else -1})
		w.arm = {"kind": kind, "t": 0.0, "total": t, "at": at, "tele": tele, "side": w.flying[-1].side}
	else: w.arm = {"kind": kind, "t": 0.0, "total": t, "at": at, "tele": tele, "side": 1 if (at - w.at).dot(Vector2.from_angle(w.face).orthogonal()) >= 0 else -1}


static func _drop_arm() -> void:
	Run.TE = Run.TE.filter(func(t): return not t.has("colossus") or t.colossus == "throw")
	w.arm = {}


## Your blow has stopped it halfway.
static func _stopped() -> void:
	Run.txt(w.at.x, w.at.y - ColossusData.R - 22, T(ColossusWords.STOPPED), "#ffd76a", true)
	w.blows.c = 0.0
	w.cd = ColossusData.SWIPE.every
	w.shake = 1.4
	_drop_arm()


## Something of its lands (Creatures.resolve_tele): your raised shield, facing it, covers you and whoever is under it with you.
static func land(t: Dictionary) -> void:
	var P := Run.P
	var c := Vector2(t.x, t.y)
	Sound.play("hit_earth", c, 3, .6)
	Run.shake = maxf(Run.shake, .45)
	Run.ring(c.x, c.y, t.r, Color("#c8b89a"), .4)
	_puff(c, t.r * .7, 6)
	if t.colossus == "throw":
		for i in 6: w.shards.append({"p": c + Vector2.from_angle(i * 1.05 + randf()) * randf_range(10, 52), "a": randf() * TAU, "s": randf_range(.22, .42), "n": "block-1-%d" % (1 + i % 2)})
		while w.shards.size() > 60: w.shards.pop_front()
	var d := P.position.distance_to(c)
	var from: Vector2 = w.at if w.at.distance_to(P.position) > 4 else c
	if d < t.r + ColossusData.COVER and P.hp > 0 and Run.shield_faces(from.x, from.y):
		Combat.blocked("earth", t.form, "colossus", t)
		if Mates.list.any(func(m): return m.standing() and m.position.distance_to(c) < t.r + m.r): Run.txt(c.x, c.y - 40, T(ColossusWords.COVERED), "#ffd76a", true)
		return
	for m in Mates.list.duplicate():
		if m.standing() and Hits.mate_touch(m, c, t.r): Mates.hurt(m, t.dmg * ColossusData.TOO * (ColossusData.FELL_BY if m == w.man else 1.0), "earth", c)
	if Hits.you_touch(c.x, c.y, t.r): Combat.hit_player(t.dmg, "earth", t.form, t)
	elif d < t.r + 50: Combat.dodged("earth", t.form, false, "colossus")


static func _puff(p: Vector2, r: float, n: int) -> void:
	for i in n:
		var u := Vector2.from_angle(randf() * TAU)
		w.dust.append({"p": p + u * r * .4 * randf(), "v": u * r * .5, "r": r * randf_range(.3, .55), "t": 1.3, "total": 1.3})


# ---------------------------------------------------------------- its mind

## Asked by Creatures before anything else: true if this frame is ours.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not is_it(e): return false
	if together():
		e.aggro = w.on and w.mode in ["up", "kneel", "rise"]
		if w.mode == "up" and w.on: _go(e, dt, zone)
		else: e.move(dt, Vector2.ZERO, zone)
		w.at = e.position
		return true
	# alone: a heap until you are near, then a guardian like the others
	match w.mode:
		"sleep":
			if e.aggro or Run.P.position.distance_to(e.position) < 300:
				e.aggro = true
				_wake()
			return true
		"rise": return true
	w.at = e.position
	var Q := Run.P.position - e.position
	if e.aggro: w.face = rotate_toward(w.face, Q.angle(), ColossusData.TURN * 2 * dt)
	if e.atk_idx != w.atk:
		w.atk = e.atk_idx
		w.swing = .7
	return false


## In the quarrymen's fight: slowly round toward whoever it goes for, and its arms.
static func _go(e: Enemy, dt: float, zone: Zone) -> void:
	var Q: Body = Mates.prey(e)
	var to := Q.position - e.position
	var d := to.length()
	w.face = rotate_toward(w.face, to.angle(), ColossusData.TURN * dt * (.35 if not w.arm.is_empty() else 1.0))
	var walk := Vector2.ZERO
	if w.arm.is_empty() and d > 120: walk = Creatures.steer(e, to / maxf(d, 1), zone) * ColossusData.PACE
	e.r = ColossusData.FEET
	if walk == Vector2.ZERO and d > 120 and w.arm.is_empty(): walk = to / maxf(d, 1) * ColossusData.PACE * .5
	e.r = ColossusData.R
	var was := e.position
	e.kx = 0
	e.ky = 0
	e.move(dt, walk, zone)
	var went := was.distance_to(e.position)
	if floorf((w.walked + went) / 44) != floorf(w.walked / 44): Sound.play("hit_earth", e.position, -9, .5)
	w.walked += went
	# (what lies in its way, it kicks aside)
	for b in w.blocks.duplicate():
		if b.p.distance_to(e.position) < 52:
			b.body.queue_free()
			w.blocks.erase(b)
			_puff(b.p, 30, 3)
			for i in 3: w.shards.append({"p": b.p + Vector2.from_angle(randf() * TAU) * 20, "a": randf() * TAU, "s": .34, "n": b.n})
	w.stomp -= dt
	w.cd -= dt
	if not w.arm.is_empty() or w.cd > 0: return
	var faster := 1 - ColossusData.FASTER * wedges()
	var round_ := Mates.near(e.position, 150).size() + int(Run.P.position.distance_to(e.position) < 150)
	if w.stomp <= 0 and (round_ >= ColossusData.STOMP.crowd or w.stomp > -.3 and round_ > 0):
		w.stomp = ColossusData.STOMP.every
		w.cd = 1.8 * faster
		return _raise("stomp", ColossusData.STOMP, e.position)
	if d < e.r + 74:
		w.cd = ColossusData.FIST.every * faster
		return _raise("fist", ColossusData.FIST, Q.position)
	if d > ColossusData.THROW.far: return
	w.cd = ColossusData.THROW.every * faster
	_raise("throw", ColossusData.THROW, Q.position + (Q.velocity if Q == Run.P else Vector2.ZERO) * .35)
	# (with a wedge in it already, two at once: the second at somebody else)
	if wedges() == 0: return
	var others: Array = ([Run.P] + Mates.people()).filter(func(m): return m != Q and m.hp > 0 and (m == Run.P or m.standing()) and m.position.distance_to(e.position) < ColossusData.THROW.far)
	if others.is_empty(): return
	var arm: Dictionary = w.arm
	_raise("throw", ColossusData.THROW, others[randi() % others.size()].position, .35)
	w.arm = arm


static func _wake() -> void:
	if w.mode != "sleep": return
	w.mode = "rise"
	w.t = 0.0
	_solid(false)
	Sound.play("groan", w.at, 6, .6)
	Sound.play("hit_earth", w.at, 4, .5)
	if together():
		_d().awake = true
		w.scene = "up"
		w.st = 0.0
		Save.save()


# ---------------------------------------------------------------- it breaks

static func _split() -> void:
	w.mode = "split"
	w.t = 0.0
	w.on = true
	_shout(["thora", "dunstan", "jory"], ColossusWords.SPLIT)
	Sound.play("groan", w.at, 8, .5)
	for m in Mates.people():
		m.busy = false
		if m.standing(): m.mind = "stay"


static func _splitting(dt: float) -> void:
	var was: float = w.t
	w.t += dt
	w.shake = maxf(w.shake, w.t / ColossusData.SPLITS)
	Run.shake = maxf(Run.shake, .05 + .06 * w.t)
	if fmod(w.t, .5) < dt: Sound.play("creak", w.at, 4, randf_range(.4, .7))
	if was < ColossusData.SPLITS * .72 and w.t >= ColossusData.SPLITS * .72:
		Sound.play("hit_earth", w.at, 8, .4)
		Sound.play("grille", w.at, 2, .5)
		Run.shake = 1.0
		_puff(w.at, 150, 18)
		for i in 4: Run.ring(w.at.x, w.at.y, 90 + i * 45, Color("#c8b89a"), .6 + i * .1)
	if w.t < ColossusData.SPLITS: return
	var d := _d()
	w.mode = "gone"
	w.t = 0.0
	w.scene = "still"
	w.st = 0.0
	w.lies = w.at
	d.lies = [w.at.x, w.at.y]
	d.state = "over"
	Run.TE = []
	w.flying = []
	w.e.hp = 0      # (a guardian fallen, for Tobin and for whoever counts them)
	page()
	Commission.ready(ColossusData.QUEST)
	Save.save()


## Its page in the bestiary is complete: there won't be another.
static func page() -> void:
	if Bestiary.complete("colossus"): Run.toast(T("In your bestiary, the page of the Quarry Colossus is complete."), Color("#ffd76a"))


# ---------------------------------------------------------------- what happens round it

static func _say(id: String, text: String) -> void:
	var m := Mates.by(id)
	if m != null and m.standing(): m.say(text, true)


## The morning: they go up to it, and somebody drives the pick in.
static func _look(dt: float) -> void:
	var was: float = w.st
	w.st += dt
	var at := func(t: float) -> bool: return was < t and w.st >= t
	var who := ""
	for id in ColossusData.STRIKES: if who == "" and Mates.by(id) != null: who = id
	var m := Mates.by(who)
	if at.call(1.2): m.say(ColossusWords.V_LOOK, true)
	var other := "dunstan" if who != "dunstan" else "thora"
	if at.call(5.2): _say(other, ColossusWords.V_NEVER[other])
	if at.call(7.9): m.say(ColossusWords.V_PICK, true)
	if at.call(9.6):
		m.busy = true
		m.holds = "pick"
		_walk(m, w.at + (m.position - w.at).normalized() * 84)
	if w.st > 9.6: m.look = lerp_angle(m.look, (w.at - m.position).angle(), minf(1, dt * 10))
	for t in [10.8, 11.7]:
		if at.call(t):
			m.swing = .34
			Sound.play("hit_steel", w.at, 2, .9)
			_puff(w.at + (m.position - w.at).normalized() * 50, 24, 3)
	if at.call(11.7): w.shake = 1.0
	if at.call(12.6): Sound.play("heart", w.at, 6, .4)
	if at.call(13.2):
		m.busy = false
		m.mind = "stay"
		_wake()


## It gets up in the middle of them.
static func _rising(dt: float) -> void:
	var was: float = w.t
	w.t += dt
	Run.shake = maxf(Run.shake, .16)
	if fmod(w.t, .34) < dt:
		Sound.play("hit_earth", w.at, -2, randf_range(.5, .8))
		_puff(w.at + Vector2.from_angle(randf() * TAU) * 50, 40, 3)
	if together():
		w.face = rotate_toward(w.face, (Run.P.position - w.at).angle(), dt)
		if was < .5 and w.t >= .5: _shout(["thora", "dunstan", "merrin"], ColossusWords.V_UP)
		for m in Mates.people():
			var d: Vector2 = m.position - w.at
			if d.length() < 150:
				m.kx = d.normalized().x * 210
				m.ky = d.normalized().y * 210
	if w.t < ColossusData.RISES: return
	w.mode = "up"
	w.t = 0.0
	w.cd = 1.4
	if together(): _begin()


static func _begin() -> void:
	w.on = true
	w.scene = ""
	w.cd = maxf(w.cd, 1.6)
	for m in Mates.people():
		if m.standing() and m.position.distance_to(w.at) < ColossusData.BEGINS: m.mind = "stay"
	Run.after(1.4, func(): if fighting(): _shout(["jory", "dunstan", "thora"], ColossusWords.V_SAME_UP if OpenDoor.turned() else ColossusWords.V_SAME))


## Each keeps a stone's throw away, on their own side of it, and goes round what is in the way.
static func _ring() -> void:
	var far := ColossusData.RING + (110.0 if w.mode == "split" else 0.0)
	for m in Mates.people():
		if m.busy or not m.standing() or (m.id == "berit" and OpenDoor.turned()): continue
		# (whoever is still on the way down comes after you)
		if m.position.distance_to(w.at) > ColossusData.BEGINS: m.mind = "follow"
		elif m.mind == "follow": m.mind = "stay"
		if m.mind != "stay": continue
		var u: Vector2 = (m.position - w.at).normalized() if m.position.distance_to(w.at) > 2 else Vector2.RIGHT
		var to: Vector2 = w.at + u * far
		if Heights.level(w.zone, to) > .5 or w.zone.bad_step(to, 14): to = w.at + u.rotated(.5 if hash(m.id) % 2 else -.5) * far * .8
		m.home = to if Heights.level(w.zone, to) < .5 else m.position


static func _fight(dt: float) -> void:
	var e: Enemy = w.e
	if not is_instance_valid(e): return
	e.hp = e.max
	if w.mode == "sleep":
		if w.scene == "look": _look(dt)
		return
	if w.mode == "rise": return _rising(dt)
	if not w.on:
		# (they come down with you)
		for m in Mates.people(): if m.mind == "stay" and not (m.id == "berit" and OpenDoor.turned()) and Run.P.position.distance_to(sq(ColossusData.AGAIN)) > 200: m.mind = "follow"
		var d := Run.P.position.distance_to(w.at)
		if d < ColossusData.BEGINS and (Mates.near(w.at, ColossusData.BEGINS * 1.3).size() >= 3 or d < ColossusData.RING): _begin()
		return
	if Run.P.position.distance_to(w.at) > 1500: return
	_ring()
	if w.blows.held > 0:
		w.blows.held -= dt
		w.blows.c += ColossusData.HELD * dt
		w.shake = maxf(w.shake, .5)
		if w.mode == "up" and w.blows.c >= ColossusData.DOWN_WITH: _kneel()
		elif w.mode == "kneel" and not w.arm.is_empty() and w.blows.c >= ColossusData.STAGGER: _stopped()
	elif w.arm.is_empty(): w.blows.c = maxf(0, w.blows.c - dt * .12)
	match w.mode:
		"up": _carry(dt)
		"kneel": _kneeling(dt)
		"split": _splitting(dt)


## It lies still. They come to look, and Thora has something to say.
static func _still(dt: float) -> void:
	var was: float = w.st
	w.st += dt
	if was < 2.6 and w.st >= 2.6:
		Run.fade = 1.3
		Grip.let_go()
		_gather()
		Run.P.position = _free(w.at + sq(ColossusData.AFTER_YOU), Run.P.r)
	if was < 4.0 and w.st >= 4.0:
		w.scene = ""
		Run.talk_now = {"npc": "thora", "at": Run.time}


## Whoever fell that day and nobody was with (OpenDoor.dies).
static func died(id: String) -> void:
	if state() in ["fight", "over"] and not _d().dead.has(id): _d().dead.append(id)


static func update(dt: float) -> void:
	if not on(): return
	QuarryWorks.update(dt)
	w.shake = maxf(0, w.shake - dt * 3)
	w.swing = maxf(0, w.swing - dt)
	w.glow = lerpf(w.glow, w.crack, minf(1, dt * 6))
	for q in w.dust: q.t -= dt
	w.dust = w.dust.filter(func(q): return q.t > 0)
	for f in w.flying: f.t += dt
	w.flying = w.flying.filter(func(f): return f.t < f.total)
	if not w.arm.is_empty():
		w.arm.t += dt
		if w.arm.t > w.arm.total + .25: w.arm = {}
	if due(): _calls_you(dt)
	if w.scene == "still": return _still(dt)
	if together(): return _fight(dt)
	if w.mode == "rise": _rising(dt)
	elif w.mode == "up" and (not is_instance_valid(w.e) or w.e.hp <= 0):
		w.mode = "gone"
		w.t = 0.0
		_puff(w.at, 120, 12)
	elif w.mode == "gone": w.t += dt


static func _calls_you(dt: float) -> void:
	var m := Mates.by("thora")
	if m == null or Karma.hostile(ZONE): return
	w.call -= dt
	var d := m.position.distance_to(Run.P.position)
	if w.call > 0 or d > 420 or d < 70: return
	w.call = 14.0
	m.say(ColossusWords.T_CALL[randi() % ColossusWords.T_CALL.size()], true)


# ---------------------------------------------------------------- how it goes on

## Down you all go.
static func down() -> void:
	var d := _d()
	d.state = "fight"
	d.awake = OpenDoor.turned()
	Commission.start(ColossusData.QUEST)
	People.add("thora", "pile")
	_again(start())


static func _again(at: Vector2, title := "") -> void:
	var world: GameWorld = w.world
	world.enter_zone(ZONE, at)
	Run.fade = 1.8
	Run.banner.t = 0.0
	if title != "": Run.banner = {"name": T(title), "sub": "", "t": 3.0}


## Six days later there are hammers.
static func finish() -> void:
	var d := _d()
	var whole: bool = d.dead.is_empty()
	var q := Quests.def(ColossusData.QUEST)
	d.state = "done"
	d.at = Save.d.played
	Save.d.quests[ColossusData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != ColossusData.QUEST)
	var xp: int = q.xp + (ColossusData.EXTRA if whole else 0)
	Rules.gain_char_xp(xp)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": xp}), Color("#ffd76a"))
	Karma.word(ZONE, "good", ColossusData.WORD[whole])
	People.add("thora", "pile_done" if whole else "pile_lost")
	var at: Vector2 = Run.P.position
	_again(at, ColossusWords.DAYS)
	Run.P.position = _free(at, Run.P.r)


static func reward() -> int: return Quests.def(ColossusData.QUEST).xp + (ColossusData.EXTRA if _d().dead.is_empty() else 0)


static func now() -> String:
	if state() == "over": return ColossusWords.STEPS.over
	if not fighting(): return ColossusWords.STEPS.down
	var s: String = ColossusWords.STEPS.up if w.mode != "kneel" else ColossusWords.STEPS.dry if w.wedge == "dry" else ColossusWords.STEPS.kneel
	return T(s) + " " + T(ColossusWords.COUNT).format({"n": wedges()})


## From the test panel, or a test: Thora about to say it, that morning, the fight, it on its knees, two wedges in, the quarry at work;
## and the morning after having lied.
static func rehearse(world: GameWorld, what: String) -> void:
	OpenDoor.rehearse(world, "turned" if what == "lie" else "unseen")
	Save.d.colossus = {}
	Save.d.quests.erase(ColossusData.QUEST)
	Run.boss_down.erase("colossus")
	var d := _d()
	if what in ["thora", "lie"]: return world.enter_zone(ZONE, sq([108.0, 38.6]))
	Save.d.quests[ColossusData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [ColossusData.QUEST]
	if what == "works":
		d.state = "done"
		d.at = Save.d.played
		Save.d.quests[ColossusData.QUEST].state = "done"
		return world.enter_zone(ZONE, sq([80.6, 50.4]))
	d.state = "fight"
	d.awake = what != "morning"
	d.wedges = 2 if what == "last" else 0
	world.enter_zone(ZONE, sq([78.6, 47.0]) if d.awake else start())
	if not d.awake: return
	var i := 0
	for m in Mates.people():
		_put(m, _free(w.at + Vector2.from_angle(-1.9 + i * .55) * ColossusData.RING, 12), 0)
		i += 1
	if what == "kneel":
		w.on = true
		w.crack = 1.0
		_kneel()


# ---------------------------------------------------------------- how it looks

func _ready() -> void:
	_over_node = Node2D.new()
	_over_node.z_index = 5
	_over_node.z_as_relative = false
	_over_node.draw.connect(func(): ColossusArt.over(_over_node))
	add_child(_over_node)


func _process(_dt: float) -> void:
	queue_redraw()
	_over_node.queue_redraw()


func _draw() -> void:
	if get_parent() == Run.zone and not w.is_empty(): ColossusArt.ground(self)

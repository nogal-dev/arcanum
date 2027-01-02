class_name Cage
extends Node2D
## A creature to be taken alive (v0.178, docs/aventureros-encargos-nuevos.md; CageData, CageWords). A cage stands open not far off and shuts by itself
## once it is in. It pays less if it gets there badly hurt, and nothing if it dies; no blow takes more than a fifth of its life.
## hay: a salamander in a haystack. Cold (water, frost, a bucket) it can be carried, for twelve seconds; anything that burns near the hay lights it.
## fold: a stone sprite among sheep. Once it has thrown its fist it doesn't defend itself until it grows another, and can be pushed.
## trough: a living drop. It comes after you, but on dry ground it dries out, and has none to spit; water on the ground makes a puddle.

static var w := {}
var words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * CageData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func clear() -> void: w = {}
static func is_it(e) -> bool: return on() and is_same(w.e, e)
static func busy() -> bool: return on() and not w.done and is_instance_valid(w.e) and w.e.hp > 0
static func cage() -> Vector2: return sq(w.c.cage)
static func cold() -> bool: return busy() and w.cool > 0
static func bare() -> bool: return busy() and w.bare > 0


## Would there be anybody to ask for it?
static func can(id: String) -> bool:
	match id:
		"hay": return Flow.over() and not Spill.lost("farm") and not Karma.hostile("cinder")
		"fold": return not Karma.hostile("quarry")
	return true


static func pay(id: String, all: int) -> int:
	var m := Adventurers.mine(id)
	var how: String = m.get("how", "")
	if how == "dead": return 0
	return (CageData.PAYS if how == "hurt" else all) - (CageData.HAY if m.get("burnt", false) else 0)


static func paid(id: String) -> String:
	var m := Adventurers.mine(id)
	if m.get("how", "") == "dead": return CageWords.O_DEAD
	return CageWords.O_HAY if m.get("burnt", false) else CageWords.O_HURT if m.get("how", "") == "hurt" else CageWords.O


static func lay(world: GameWorld, zone: Zone, id: String) -> void:
	if Hired.alone() or Flow.runs() or not can(id): return
	var c: Dictionary = CageData.JOBS[id]
	w = {"world": world, "zone": zone, "id": id, "c": c, "t": 0.0, "done": false, "woke": false, "cool": 0.0, "rock": null, "bare": 0.0, "cast": -99.0, "told": {}, "cap": 0.0, "cap_t": -9.0,
		"fire": -1.0, "burnt": Adventurers.mine(id).get("burnt", false), "hay": null, "sheep": [], "wet": [], "dry": 0.0, "buckets": [], "shut": 0.0, "look": 0.0, "thing": null}
	var e := Enemy.make(c.what, sq(c.at), Rules.zone_levels(zone.id)[0] + 1, "normal")
	e.set_meta("cage", id)
	e.rotation_face = PI
	w.e = e
	world.add_creature(e)
	Quarry._solid(zone, cage(), float(c.turn), Vector2(46, 46))
	for q in c.buckets: _bucket(sq(q))
	match id:
		"hay":
			Deep._disc(zone, sq(CageData.STACK), CageData.STACK_R - 6, Zone.L_WALK)
			w.hay = Spire._stand_in(world, sq(CageData.STACK), 1.0, "cage-hay")
		"fold":
			for i in CageData.SHEEP:
				var p := Adventurers._free(sq(c.at) + Vector2.from_angle(TAU * i / CageData.SHEEP + .3) * randf_range(60, CageData.FOLD), 14)
				w.sheep.append({"p": p, "dir": randf() * TAU, "to": null, "t": randf_range(1, 6), "walk": 0.0, "was": 0.0, "runs": 0.0})
			w.thing = {"r": e.r, "at": func(): return w.e.position, "sides": Grip.four_sides, "aside": true, "speed": func(): return CageData.PUSH, "free": bare, "say": CageWords.P.push,
				"shift": func(way: Vector2, by: float) -> bool:
					var to: Vector2 = w.e.position + way * by
					if zone.bad_step(to, w.e.r - 2) and to.distance_to(cage()) > CageData.DOOR + 10: return false
					w.e.position = to
					return true}
			Grip.things.append(w.thing)
		"trough":
			# (it comes close, and not only within reach of its spit)
			e.def = e.def.duplicate(true)
			e.def.attacks[0].keep = CageData.KEEP
			e.def.attacks[0].cd = CageData.SPITS
			e.sp = CageData.HURRY
			for q in CageData.PUDDLES: w.wet.append({"p": sq(q), "r": float(q[2]), "t": 0.0, "last": INF, "a": randf() * TAU})
	var v := Cage.new()
	v.name = "Cage"
	v.z_index = -1
	zone.add_child(v)


static func _once(k: String, p: Vector2, c := Color("#ffe9a8")) -> void:
	if w.told.has(k): return
	w.told[k] = true
	Run.txt(p.x, p.y - 46, T(CageWords[k]), c, true, 2.2)


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	_puddles(dt)
	_hay(dt)
	if w.id == "fold": _flock(dt)
	if w.done:
		w.shut = minf(1, w.shut + dt / .35)
		return
	if not busy(): return
	var e: Enemy = w.e
	var P := Run.P
	if not w.woke and P.hp > 0 and P.position.distance_to(e.position) < CageData.WAKES: _wake()
	match w.id:
		"hay": _cold(dt)
		"fold":
			if e.cast_at > w.cast and Run.time - e.cast_at < .5:
				w.cast = e.cast_at
				w.bare = CageData.BARE
				_once("BARE", e.position)
			elif w.bare > 0:
				w.bare -= dt
				if w.bare <= 0:
					if Grip.pushing() and is_same(Grip.held.thing, w.thing): Grip.let_go()
					e.cd = maxf(e.cd, StoneArt.lead(e) + .3)
		"trough": _dries(dt)
	if not busy(): return
	if w.rock != null and Grip.in_hand(w.rock):
		if P.position.distance_to(cage()) < CageData.HAND_IN: _in()
	elif e.position.distance_to(cage()) < CageData.DOOR and (w.id == "trough" or cold() or bare()): _in()


static func _wake() -> void:
	w.woke = true
	w.e.aggro = true
	Sound.play("hit_steam" if w.id != "fold" else "hit_earth", w.e.position, -8, 1.3)


## (Creatures) True: it isn't after you now.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not is_it(e): return false
	if w.done or not w.woke or cold() or bare():
		e.move(dt, Vector2.ZERO, zone)
		return true
	return false


## (Combat) What it is struck with; it does what it does, whatever it hurts.
static func struck(e: Enemy, el: String) -> void:
	if not is_it(e) or w.done: return
	if not w.woke: _wake()
	if w.id == "hay" and el in CageData.COOLS: _chill()


## No blow takes more than a fifth of it, nor many together.
static func cap(t: Body, v: float) -> float:
	if not t is Enemy or not is_it(t): return v
	if Run.time - w.cap_t > CageData.CAP_T:
		w.cap_t = Run.time
		w.cap = 0.0
	v = clampf(v, 0, maxf(0, t.max * CageData.CAP - w.cap))
	w.cap += v
	return v


## Those who come with you leave it alone.
static func left_alone(e: Enemy) -> bool: return is_it(e)


static func _in() -> void:
	var e: Enemy = w.e
	w.done = true
	w.dress = e.dress
	if w.rock != null: Grip.drop_rock(w.rock)
	w.rock = null
	if Grip.pushing() and is_same(Grip.held.thing, w.thing): Grip.let_go()
	w.look = randf_range(-.5, .5)
	var how := "hurt" if e.hp < e.max * CageData.HURT else "alive"
	Adventurers._d().mine[w.id].how = how
	Bestiary.fell(e)
	e.no_death = true
	e.sunk = true
	e.hp = 0
	Sound.play("grille", cage(), -2, 1.3)
	Adventurers._back(w.id, CageWords.IN if how == "alive" else CageWords.IN_HURT)


static func fell(e: Enemy) -> void:
	if not is_it(e) or w.done: return
	w.done = true
	w.empty = true
	if w.rock != null: Grip.drop_rock(w.rock)
	w.rock = null
	Adventurers._d().mine[w.id].how = "dead"
	Adventurers._back(w.id)
	Run.toast(T(CageWords.DEAD), Color("#c97060"))


# ---------------------------------------------------------------- the salamander

static func _chill() -> void:
	var e: Enemy = w.e
	w.dress = e.dress
	var was := cold()
	w.cool = CageData.COLD
	w.told.erase("WARM")
	if was: return
	Sound.play("hit_steam", e.position, -3)
	_once("COOL", e.position)
	var k := Grip.add_rock(e.position, 14.0, 0)
	k.draw = func(ci: CanvasItem, at: Vector2, _s: float) -> void: if Grip.in_hand(k): CageArt.beast(ci, "imp", at, (Run.P.aim - Run.P.position).angle() + PI, 1.0, CageArt.COLD, w.get("dress", ""))
	k.put = func(p: Vector2) -> void: _down(p)
	k.dropped = func() -> void:
		w.rock = null
		_down(Run.P.position + Vector2(0, 26))
		if cold(): _lies()
	w.rock = k


static func _lies() -> void:
	var left: float = w.cool
	w.cool = 0.0
	_chill()
	w.cool = left


static func _down(p: Vector2) -> void:
	w.e.sunk = false
	w.e.position = Adventurers._free(p, 12)


static func _cold(dt: float) -> void:
	var e: Enemy = w.e
	# its own fire, if it spits it at the hay
	for p in Run.PR:
		if p.team != "enemy" or p.el != "fire" or w.fire >= 0 or w.burnt: continue
		var to: Vector2 = sq(CageData.STACK) - Vector2(p.x, p.y)
		if to.length() < CageData.STACK_R and to.dot(Vector2(p.vx, p.vy)) > 0: light()
	if w.cool <= 0: return
	w.cool -= dt
	var held: bool = w.rock != null and Grip.in_hand(w.rock)
	e.sunk = held
	if held: e.position = Run.P.position
	elif w.rock != null:
		w.rock.p = e.position
		w.rock.body.position = e.position
		w.rock.body.collision_layer = 0
	if w.cool < CageData.WARNS: _once("WARM", Run.P.position if held else e.position, Color("#ffb060"))
	if w.cool > 0: return
	if w.rock != null: Grip.drop_rock(w.rock)
	w.rock = null
	_down(Run.P.position + (Run.P.aim - Run.P.position).normalized() * 40 if held else e.position)
	e.aggro = true
	e.cd = 1.2
	Sound.play("hit_fire", e.position)
	Run.txt(e.x, e.y - 40, T(CageWords.HOT), Color("#ff9a5a"), true, 1.6)
	if held: Combat.deal(Run.P, minf(Run.P.max * CageData.BURNS, Run.P.hp - 1), Color("#ff9a5a"), false)


# ---------------------------------------------------------------- the hay

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "cage-hay"
static func hit(_e: Enemy, el: String) -> void:
	if not on(): return
	if el in CageData.LIGHTS: light()
	elif el in CageData.DOUSES: douse()


static func light() -> void:
	if w.fire >= 0 or w.burnt: return
	w.fire = 0.0
	Sound.play("hit_fire", sq(CageData.STACK))
	Run.txt(sq(CageData.STACK).x, sq(CageData.STACK).y - 60, T(CageWords.HAY), Color("#ff9a5a"), true, 2.0)


static func douse() -> void:
	if w.fire < 0 or w.burnt: return
	w.fire = -1.0
	Sound.play("hit_steam", sq(CageData.STACK), -2)
	Run.txt(sq(CageData.STACK).x, sq(CageData.STACK).y - 60, T(CageWords.HAY_OUT), Color("#cfe6f0"), true, 1.6)


static func _hay(dt: float) -> void:
	if w.fire < 0: return
	w.fire += dt
	if w.fire >= CageData.SPREADS and not w.burnt:
		w.burnt = true
		if Adventurers.active(w.id): Adventurers.mine(w.id).burnt = true
		Run.toast(T(CageWords.HAY_GONE), Color("#c97060"))
	if w.fire >= CageData.ASH: w.fire = -1.0


# ---------------------------------------------------------------- water

static func wet(p: Vector2) -> bool: return Tide.on(w.zone) and Tide.depth(w.zone, p) > .01 or w.wet.any(func(q): return p.distance_to(q.p) < q.r + 6)


static func _puddle(p: Vector2, r: float, last: float) -> void:
	w.wet.append({"p": p, "r": r, "t": 0.0, "last": last, "a": randf() * TAU})
	Sound.play("hit_water", p, -8, 1.2)


static func _puddles(dt: float) -> void:
	if w.wet.is_empty() and w.id != "trough": return
	for q in w.wet: q.t += dt
	w.wet = w.wet.filter(func(q): return q.t < q.last)


static func _dries(dt: float) -> void:
	if not w.woke or wet(w.e.position):
		w.dry = 0.0
		return
	# (it has no water to spare for spitting)
	w.e.cd = maxf(w.e.cd, .4)
	w.dry += dt
	if w.dry < .5: return
	w.dry -= .5
	_once("DRYING", w.e.position)
	Combat.deal(w.e, w.e.max * CageData.DRIES * .5 / maxf(.01, Combat.taken_mult(w.e, false)), Color("#cfd8c8"), false)


## (Spells) Water, on the ground, where you point.
static func cast(el: String) -> void:
	if not busy() or w.id != "trough" or el != "water": return
	var P := Run.P
	_puddle(P.position + (P.aim - P.position).limit_length(CageData.REACH), CageData.WET, CageData.LASTS)


# ---------------------------------------------------------------- by hand

static func _bucket(p: Vector2) -> void:
	var k := Grip.add_rock(p, CageData.BUCKET, 0)
	k.draw = func(ci: CanvasItem, at: Vector2, s: float) -> void: AshArt.put(ci, "bucket-full", at, 0, s)
	k.place = func() -> void: _pour(k)
	k.prompt = func() -> String: return CageWords.P.throw if _aims() != "" else CageWords.P.down
	k.dropped = func() -> void: _spill(Run.P.position)
	w.buckets.append(k)


static func _aims() -> String:
	if not on(): return ""
	var P := Run.P.position
	if w.id == "hay" and w.fire >= 0 and not w.burnt and P.distance_to(sq(CageData.STACK)) < CageData.STACK_R + CageData.THROWS: return "hay"
	if not busy(): return ""
	if w.id == "hay" and P.distance_to(w.e.position) < CageData.THROWS: return "it"
	return "ground" if w.id == "trough" else ""


static func _pour(k: Dictionary) -> void:
	var what := _aims()
	if what == "":
		var place: Callable = k.place
		k.erase("place")
		Grip.let_go()
		k.place = place
		return
	Grip.drop_rock(k)
	w.buckets.erase(k)
	var P := Run.P
	match what:
		"hay": douse()
		"it":
			if not w.woke: _wake()
			_chill()
			_spill(w.e.position)
		"ground": _spill(P.position + (P.aim - P.position).limit_length(CageData.THROWS))


static func _spill(p: Vector2) -> void: _puddle(p, CageData.WET, CageData.LASTS)


# ---------------------------------------------------------------- the sheep

static func _flock(dt: float) -> void:
	for s in w.sheep:
		s.t -= dt
		s.runs -= dt
		var from := Vector2.INF
		if Run.P.position.distance_to(s.p) < CageData.SHY: from = Run.P.position
		if is_instance_valid(w.e) and not w.done and w.woke and w.e.position.distance_to(s.p) < CageData.SHY: from = w.e.position
		for p in Run.PR: if Vector2(p.x, p.y).distance_to(s.p) < CageData.SHY: from = Vector2(p.x, p.y)
		if from != Vector2.INF and s.runs <= 0:
			for turn: float in [0.0, .7, -.7, 1.4, -1.4, 2.4]:
				var q: Vector2 = s.p + (s.p - from).normalized().rotated(turn) * 110
				if w.zone.bad_step(q, 14): continue
				s.to = q
				break
			s.runs = .7
			if randf() < .5: Sound.play("sheep", s.p, -5, randf_range(.9, 1.1))
		if s.to != null:
			s.dir = lerp_angle(s.dir, (s.to - s.p).angle(), minf(1, dt * 9))
			s.p = s.p.move_toward(s.to, (CageData.RUNS if s.runs > -1 else 26.0) * dt)
			s.walk += dt * (2.0 if s.runs > -1 else 1.0)
			if s.p.distance_to(s.to) < 3: s.to = null
		elif s.t <= 0:
			s.t = randf_range(3, 8)
			var q := sq(w.c.at) + Vector2.from_angle(randf() * TAU) * randf_range(40, CageData.FOLD)
			if not w.zone.bad_step(q, 16): s.to = q


# ---------------------------------------------------------------- as a thing in the world

func _ready() -> void:
	Shade.join(self)
	var over := Node2D.new()      # (the bars, the flames)
	over.name = "Over"
	over.z_index = 5
	over.draw.connect(func(): if on(): CageArt.over(over))
	add_child(over)


func _process(_dt: float) -> void:
	if not on(): return
	queue_redraw()
	$Over.queue_redraw()


func _draw() -> void: if on(): CageArt.draw(self)

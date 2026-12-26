class_name Herd
extends Node2D
## "The goats on the rock" (v0.134; places and numbers in HerdData, words in HerdWords). The ring of lava is one more place to cross
## (CrossData.MORE), so any way you can conjure over lava serves, and there is an old walkway of the Forge's to push for whoever can't. Not
## every goat treads on everything; the old one doesn't leave without her kid, that you take out in your arms.
##
## Save.d.herd: state "" / "asked" / "runs" / "back" (tell Tansy) / "done"; out: which goats are out; kid: it is out; iced: how many crossed on
## frost; plank: the walkway is across; tried: there was a way; burnt: Joss had to jump; end "all" / "some" / "joss".

## {world, zone, clock, goats: [{i, p, dir, walk, st "rock"/"queue"/"goes"/"mid"/"out"/"lost", way: points, c, wait, a}], kid: {p, dir, walk, rock}, trail,
## joss, joss_way, next, warned, told, plank: {p, way}, pen: they are in it, over}
static var w := {}
static var _full = null
static var _inner := PackedVector2Array()

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * HerdData.T
static func _is() -> bool: return Save.d.get("herd") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("herd")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.herd = {}
	Save.d.herd.merge({"state": "", "out": [], "kid": false, "iced": 0, "plank": false, "tried": false, "burnt": false, "end": ""})
	_full = Save.d.herd
	return Save.d.herd
static func state() -> String: return Save.d.herd.get("state", "") if _is() else ""
static func end() -> String: return Save.d.herd.get("end", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func runs() -> bool: return on() and state() == "runs"
static func mode() -> String: return "runs" if runs() and Run.P.position.distance_to(sq(HerdData.ROCK)) < 900 else ""
static func ring() -> Crossing: return Crossing.by(HerdData.SITE)
static func pen() -> Vector2: return Spill.pen() if Spill.pen() != null else Favour.sq(FavourData.ORCHARD) if Favour.wintering() else sq(HerdData.PEN)
static func out() -> int: return _d().out.size()
static func missing() -> int: return 6 - out()


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != HerdData.ZONE or not zone.map.has("ash"): return
	w = {"world": world, "zone": zone, "clock": 0.0, "goats": [], "kid": {}, "trail": [], "joss": sq(HerdData.JOSS), "joss_way": [], "next": 0.0, "warned": 0, "told": {}, "plank": {}, "pen": false, "over": 0.0, "bleat": 2.0}
	_edge()
	var d := _d()
	if state() == "runs":      # (you left, or fell, in the middle of it)
		if d.tried:
			_end()
			Run.toast(T(HerdWords.LEFT), Color("#ff9a6a"))
		else: d.state = "asked"
	if state() in ["", "asked"]:
		d.out = []
		for i in 6: w.goats.append(_goat(i, sq(HerdData.GOATS[i]), "rock"))
		_crack()
	else: _penned()
	_plank()
	var h := Herd.new()
	h.name = "Herd"
	h.z_index = -1
	zone.add_child(h)
	var hot := Node2D.new()
	var look := ShaderMaterial.new()
	look.shader = preload("res://world/herd_rise.gdshader")
	hot.material = look
	hot.draw.connect(func(): h._rise(hot))
	h.add_child(hot)
	h.set_meta("hot", hot)
	var up := Node2D.new()
	up.z_index = 1
	up.draw.connect(func(): _draw_flock(up))
	h.add_child(up)
	h.set_meta("up", up)


static func _goat(i: int, p: Vector2, st: String) -> Dictionary: return {"i": i, "p": p, "dir": randf() * TAU, "walk": 0.0, "was": 0.0, "st": st, "way": [], "c": null, "wait": 0.0, "a": 1.0, "t": randf_range(1, 4), "to": null}


## In the camp: as many as you brought.
static func _penned() -> void:
	w.pen = true
	w.goats = []
	w.over = 99.0
	for i in _d().out: w.goats.append(_goat(int(i), pen() + Vector2(-86 + 34 * int(i), -34 + 50 * (int(i) % 2)), "pen"))
	w.kid = {"p": pen() + Vector2(150, 40), "dir": 0.0, "walk": 0.0, "was": 0.0, "rock": null} if _d().kid else {}


static func _crack() -> void:
	var p := sq(HerdData.CRACK)
	w.kid = {"p": p, "dir": 1.1, "walk": 0.0, "was": 0.0, "rock": null}
	_kid_down(p)


## The kid, lying where it can be picked up.
static func _kid_down(p: Vector2) -> void:
	var k := Grip.add_rock(p, 13.0, 0)
	k.delicate = true
	k.draw = func(ci: CanvasItem, at: Vector2, size: float) -> void: goat(ci, at, w.kid.dir if not Grip.carrying() else (Run.P.aim - Run.P.position).angle() + PI / 2, .56 * size, 1.0, 0.0, false)
	k.dropped = func() -> void: _kid_down(Run.P.position if _on_rock(Run.P.position) else sq(HerdData.CRACK))
	w.kid.rock = k


static func _edge() -> void:
	_inner = PackedVector2Array()
	var line := PackedVector2Array()
	for q in CrossData.MORE.cinder[0].path: line.append(Vector2(q[0], q[1]))
	line.remove_at(line.size() - 1)
	var c := sq(HerdData.ROCK)
	for q in line: _inner.append(q + (c - q).normalized() * 40)


## How much of the rock has gone under, from the edge in.
static func gone() -> float:
	if not on() or w.pen: return 0.0
	return HerdData.RIM * clampf(w.clock / HerdData.CLOCK, 0, 1) + (1 - HerdData.RIM) * clampf(w.over / HerdData.GOES, 0, 1)
static func _left(k: float) -> PackedVector2Array:
	var out_ := PackedVector2Array()
	var c := sq(HerdData.ROCK)
	for i in _inner.size(): out_.append(_inner[i].lerp(c, minf(.999, k * (1 + .10 * sin(i * 2.1) + .05 * sin(Run.time * .8 + i)))))
	return out_
static func _on_rock(p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, _inner)
static func burns(zone: Zone, p: Vector2) -> bool:
	if not on() or w.zone != zone or w.pen or gone() <= .02 or not _on_rock(p): return false
	var c := ring()
	if c != null: for x in c.list: if Crossing.open_to_walk(x) and c.on(p, x): return false
	return not Geometry2D.is_point_in_polygon(p, _left(gone()))


# ---------------------------------------------------------------- the walkway

static func _plank() -> void:
	var c := ring()
	if c == null: return
	var from := sq(HerdData.GANGWAY)
	var q := c.nearest(from)
	var n := (q - from).normalized()
	if _d().plank:
		# (pushed across, it is there in every later visit, unless it went under)
		return
	w.plank = {"p": from, "to": q, "n": n, "body": null}
	var poly := ConvexPolygonShape2D.new()
	var a := n * HerdData.LONG
	var b := n.orthogonal() * 30
	poly.points = PackedVector2Array([-a - b, a - b, a + b, -a + b])
	var body := StaticBody2D.new()
	body.collision_layer = Zone.L_WALK
	body.collision_mask = 0
	var cs := CollisionShape2D.new()
	cs.shape = poly
	body.add_child(cs)
	body.position = from
	w.zone.add_child(body)
	w.plank.body = body
	Grip.things.append({"r": HerdData.LONG, "at": func() -> Vector2: return w.plank.p, "sides": func() -> Array: return [n], "say": HerdWords.P_PUSH, "pull": false,
		"half": func(_way: Vector2) -> float: return HerdData.LONG, "long": func(_way: Vector2) -> float: return 26.0,
		"free": func() -> bool: return on() and not _d().plank and state() in ["", "asked", "runs"], "speed": func() -> float: return HerdData.PUSHES,
		"shift": func(_way: Vector2, by: float) -> bool:
			if by <= 0 or _d().plank: return false
			w.plank.p = w.plank.p.move_toward(w.plank.to, by)
			body.position = w.plank.p
			if randf() < .06: Sound.play("millstone", w.plank.p, -8, 1.5)
			if w.plank.p.distance_to(w.plank.to) < 4: _across()
			return true})


static func _across() -> void:
	_d().plank = true      # (and it slips from your hands: Grip asks whether it is free)
	w.plank.body.queue_free()
	var c := ring()
	c.list.append({"as": "gangway", "p": w.plank.to, "n": w.plank.n, "k": .9, "until": 0.0, "going": false, "told": false})
	w.plank.laid = true
	Sound.play("drawbridge", c.list[-1].p)
	Run.shake = maxf(Run.shake, 5.0)
	Run.toast(T(HerdWords.PLANKED), Color("#cfe8b0"))
	if state() != "runs": begin()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	var P := Run.P
	if not w.pen and not w.told.has("stood") and Run.people.has("joss"):
		w.told.stood = true
		Run.people.joss.at = w.joss
	if state() in ["", "asked"] and P.hp > 0 and P.position.distance_to(sq(HerdData.ROCK)) < HerdData.SEES: begin()
	if state() == "runs": _runs(dt)
	elif not w.pen and state() in ["back", "done"]:
		w.over += dt
		if P.position.distance_to(sq(HerdData.GATHER)) > 1500: _penned()
	for g in w.goats: _walk(g, dt)
	if not w.kid.is_empty() and w.kid.rock == null: _kid(dt)
	w.bleat -= dt
	if w.bleat <= 0 and not w.goats.is_empty():
		w.bleat = randf_range(3, 8) if runs() else randf_range(9, 18)
		var g: Dictionary = w.goats[randi() % w.goats.size()]
		if g.st != "lost" and g.p.distance_to(P.position) < 800: Sound.play("sheep", g.p, -4, randf_range(1.15, 1.35))
	if not w.kid.is_empty() and runs() and not _d().kid and randf() < dt * .3: Sound.play("sheep", w.kid.p, -5, 1.7)


static func begin() -> void:
	var d := _d()
	if d.state == "": Commission.start(HerdData.QUEST)
	d.state = "runs"
	People.add("joss", "herd")
	Run.call_out(T(Quests._npc("joss").name), T(HerdWords.CALL), sq(HerdData.JOSS), Color("#ffb070"))
	Save.save()


static func _bark(s: String) -> void: Run.call_out(T(Quests._npc("joss").name), T(s), Run.people.joss.at if Run.people.has("joss") else w.joss, Color("#ffb070"))
static func _once(what: String, s: String) -> void:
	if w.told.has(what): return
	w.told[what] = true
	_bark(s)


## The way they would take now: formed, and not about to go.
static func _way() -> Dictionary:
	var c := ring()
	if c == null: return {}
	for x in c.list: if Crossing.open_to_walk(x) and not x.going and (x.until <= 0 or x.until - Save.d.played > HerdData.SPARE): return x
	return {}


## Its two ends: on the rock and out of it.
static func _ends(x: Dictionary) -> Array:
	var n: Vector2 = x.n if (sq(HerdData.ROCK) - x.p).dot(x.n) < 0 else -x.n
	return [x.p - n * 92, x.p + n * 92]


static func _runs(dt: float) -> void:
	var d := _d()
	w.clock += dt
	var left: float = HerdData.CLOCK - w.clock
	if w.warned < HerdData.WARN.size() and left < HerdData.WARN[w.warned]:
		if _joss_on(): _bark(HerdWords.WARNS[w.warned])
		w.warned += 1
	var x := _way()
	w.next -= dt
	if not x.is_empty():
		d.tried = true
		if w.next <= 0: _send(x)
	_joss(x, left)
	_carried()
	if left <= 0:
		w.over += dt
		if w.over > HerdData.GOES * .6: return finish()
	if out() == 6 and d.kid: finish()


static func _joss_on() -> bool: return Run.people.has("joss") and _on_rock(Run.people.joss.at)


static func _send(x: Dictionary) -> void:
	var here: Array = w.goats.filter(func(g): return g.st == "rock" and g.i != HerdData.OLD)
	if here.is_empty():
		if w.goats.any(func(g): return g.i == HerdData.OLD and g.st == "rock") and not _d().kid and not Grip.in_hand(w.kid.rock): _once("stays", HerdWords.STAYS)
		return
	if x["as"] == "icecrust" and _d().iced >= HerdData.BALK: return _once("balks", HerdWords.BALKS)
	if x["as"] in ["glass", "glassbar"] and w.goats.any(func(g): return g.st in ["goes", "mid"]): return
	if x["as"] == "icecrust": _d().iced += 1
	var e := _ends(x)
	here.sort_custom(func(a, b): return a.p.distance_to(e[0]) < b.p.distance_to(e[0]))
	var g: Dictionary = here[0]
	g.st = "goes"
	g.c = x
	g.way = [e[0], e[1], sq(HerdData.GATHER) + Vector2(randf_range(-90, 90), randf_range(-60, 60))]
	w.next = HerdData.EACH
	if randf() < .5: _bark(HerdWords.DRIVES[randi() % HerdWords.DRIVES.size()])


static func _go(g: Dictionary, to: Vector2, by: float) -> bool:
	if g.p.distance_to(to) > .5: g.dir = lerp_angle(g.dir, (to - g.p).angle() + PI / 2, .2)
	g.p = g.p.move_toward(to, by)
	g.walk += by
	return g.p.distance_to(to) < 5


static func _walk(g: Dictionary, dt: float) -> void:
	match g.st:
		"goes", "mid":
			var on_way: bool = g.way.size() == 2      # (past the end on the rock, not yet at the other)
			if g.way.size() == 3 and g.i == HerdData.OLD: on_way = false
			if on_way and g.c != null and (g.c.going or g.c.k < 1) and g.p.distance_to(g.c.p) < 66: return _falls(g)
			if on_way and g.st == "goes" and g.c["as"] == "glass" and g.p.distance_to(g.c.p) < 14 and not g.get("slid", false):
				g.st = "mid"
				_once("slip", HerdWords.SLIP)
			if g.st == "mid":
				var u: Vector2 = (g.way[0] - g.p).normalized()
				var from: Vector2 = g.p - Run.P.position
				if from.length() < 46 and from.normalized().dot(u) > .3:
					g.p += u * HerdData.PUSHED * dt
					g.dir += sin(Run.time * 9) * .03
					if g.p.distance_to(g.c.p) > 66:
						g.st = "goes"
						g.slid = true
				return
			if _go(g, g.way[0], HerdData.SPEED * dt):
				if g.way.size() == 2: _is_out(g)
				g.way.pop_front()
				if g.way.is_empty(): g.st = "out"
		"after":      # the old one, behind you and her kid
			if w.trail.size() > 9 or (w.kid.rock == null and not w.trail.is_empty()):
				if _go(g, w.trail[0], HerdData.SPEED * 1.45 * dt): w.trail.pop_front()
			var c := ring()
			if g.p.distance_to(c.nearest(g.p)) < 40 and Run.zone.in_lava(g.p): return _falls(g)
			if not _on_rock(g.p) and (g.p.distance_to(c.nearest(g.p)) > 58 or (w.kid.rock == null and w.trail.is_empty())):
				_is_out(g)
				g.st = "goes"
				g.c = null
				g.way = [sq(HerdData.GATHER) + Vector2(20, 60)]
		"rock":
			if gone() > .1 and not Geometry2D.is_point_in_polygon(g.p, _left(gone() + .12)): _go(g, sq(HerdData.ROCK) + (g.p - sq(HerdData.ROCK)) * .5, 60 * dt)
			elif g.i == HerdData.OLD: g.dir = lerp_angle(g.dir, (w.kid.p - g.p).angle() + PI / 2 + .3 * sin(Run.time * 1.3), .08)
			if burns(Run.zone, g.p): _falls(g)
		"lost": g.a = maxf(0, g.a - dt * 1.6)
		"pen", "out":
			g.t -= dt
			if g.to != null:
				if _go(g, g.to, 32 * dt): g.to = null
			elif g.t <= 0:
				g.t = randf_range(3, 9)
				if g.st == "pen": g.to = pen() + Vector2(randf_range(-1, 1) * (HerdData.PEN_HALF[0] * 48 - 30), randf_range(-1, 1) * (HerdData.PEN_HALF[1] * 48 - 26))


static func _is_out(g: Dictionary) -> void:
	if _d().out.has(g.i): return
	_d().out.append(g.i)
	Sound.play("latch", g.p, -6)
	Save.save()


static func _falls(g: Dictionary) -> void:
	g.st = "lost"
	Run.ring(g.p.x, g.p.y, 50, Color("#ff7a2a"), .5)
	Sound.play("hit_fire", g.p, 0, .7)
	Run.txt(g.p.x, g.p.y - 40, T(HerdWords.FALLS), Color("#ff9a7a"), true, 2.4)


## The kid in your arms: she comes behind, and what is across begins to go.
static func _carried() -> void:
	if w.kid.is_empty() or w.kid.rock == null: return
	var P := Run.P
	var old: Dictionary = w.goats[HerdData.OLD]
	if not Grip.in_hand(w.kid.rock):
		w.kid.p = w.kid.rock.p
		if old.st == "after" and _on_rock(old.p): old.st = "rock"
		if _on_rock(w.kid.p) or w.kid.p.distance_to(ring().nearest(w.kid.p)) < 50: return
		return _kid_out()
	w.kid.p = P.position
	if old.st == "rock":
		old.st = "after"
		w.trail = [P.position]
	if w.trail.is_empty() or w.trail[-1].distance_to(P.position) > 9: w.trail.append(P.position)
	if not w.told.has("sinks") and not _way().is_empty():
		w.told.sinks = true
		w.clock = maxf(w.clock, HerdData.CLOCK - HerdData.SINKS - 14)
		w.warned = HerdData.WARN.size()
		for x in ring().list:
			var stop: float = Save.d.played + HerdData.SINKS
			x.until = stop if x.until <= 0 else minf(x.until, stop)
			x.told = true
		Run.toast(T(HerdWords.SINKING), Color("#ff9a6a"))
	if not _on_rock(P.position) and P.position.distance_to(ring().nearest(P.position)) > 62: _kid_out()


static func _kid_out() -> void:
	Grip.drop_rock(w.kid.rock)
	w.kid.rock = null
	w.kid.p = Run.P.position + (Run.P.aim - Run.P.position).normalized() * 30
	_d().kid = true
	Run.toast(T(HerdWords.KID_OUT), Color("#cfe8b0"))
	Sound.play("sheep", w.kid.p, 0, 1.7)
	Save.save()


## The kid on its own feet: with its mother, or with you if it is yours.
static func _kid(dt: float) -> void:
	var P := Run.P
	var k: Dictionary = w.kid
	var to: Vector2 = pen() + Vector2(150, 40)
	var near := 12.0
	if end() == "all" and Run.fight <= 0 and (not w.pen or P.position.distance_to(pen()) < HerdData.FOLLOWS):
		to = P.position
		near = 58.0
	elif not w.pen: 
		to = sq(HerdData.GATHER) + Vector2(60, 30)
	if k.p.distance_to(to) <= near: return
	var next: Vector2 = k.p.move_toward(to, minf(220, 60 + k.p.distance_to(to)) * dt)
	if Run.zone.in_lava(next): return
	k.dir = lerp_angle(k.dir, (to - k.p).angle() + PI / 2, minf(1, dt * 8))
	k.walk += k.p.distance_to(next)
	k.p = next


## Joss drives them, and goes last: or jumps, if there is nothing to walk on.
static func _joss(x: Dictionary, left: float) -> void:
	if not Run.people.has("joss"): return
	var at: Vector2 = Run.people.joss.at
	if not w.joss_way.is_empty():
		w.joss = w.joss_way[0]
		if at.distance_to(w.joss) < 10: w.joss_way.pop_front()
		return
	if not _on_rock(at): return
	var idle: bool = not w.goats.any(func(g): return g.i != HerdData.OLD and g.st in ["rock", "goes", "mid"] and _on_rock(g.p))
	if not x.is_empty() and (idle or left < 12):
		var e := _ends(x)
		w.joss_way = [e[0], e[1], sq(HerdData.GATHER) + Vector2(-60, 70)]
	elif left < 3:
		_bark(HerdWords.JUMPS)
		_d().burnt = true
		var n := (sq(HerdData.GATHER) - at).normalized()
		w.joss_way = [at + n * 60, sq(HerdData.GATHER) + Vector2(-60, 70)]


static func _end() -> void:
	var d := _d()
	d.state = "back"
	d.end = "all" if d.out.size() == 6 and d.kid else "joss" if d.out.is_empty() else "some"


static func finish() -> void:
	if state() != "runs": return
	if Grip.in_hand(w.kid.get("rock")) if w.kid.get("rock") != null else false: Grip.let_go()
	_end()
	var lost := false
	for g in w.goats:
		if not _d().out.has(g.i) and g.st != "lost":
			g.st = "lost"
			lost = true
	if not _d().kid and not w.kid.is_empty():
		if w.kid.rock != null: Grip.drop_rock(w.kid.rock)
		w.kid = {}
	for x in ring().list: if x["as"] == "gangway" or x.until > 0: x.going = true
	ring()._keep()
	w.clock = HerdData.CLOCK
	w.joss = sq(HerdData.GATHER) + Vector2(-60, 70)
	if lost: Run.toast(T(HerdWords.LOST), Color("#ff9a6a"))
	Run.toast(T(HerdWords.DONE[end()]), Color("#ffd76a"))
	People.add("joss", "herd_" + end())
	Save.save()


## Told to Tansy.
static func thanks() -> void:
	var e := end()
	_d().state = "done"
	People.add("tansy", "herd_" + e)
	Rules.gain_char_xp(HerdData.XP)
	Save.d.quests[HerdData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != HerdData.QUEST)
	if e != "joss": Karma.word(HerdData.ZONE, "good", 3.0 if e == "all" else 2.0)
	Sound.play("learn")
	Save.save()


static func now() -> String:
	var S: Dictionary = HerdWords.STEPS
	if state() == "runs": return T(S.old if on() and w.told.has("stays") else S.runs).format({"n": out()})
	return S.back if state() == "back" else S.asked


static func home(id: String) -> Variant:
	if id != "joss" or not on() or w.pen: return null
	return w.joss
static func hurry(id: String) -> bool: return id == "joss" and on() and not w.pen


static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(HerdData.QUEST)
	Save.d.erase("herd")
	if Save.d.get("cross") is Dictionary: Save.d.cross.erase(HerdData.SITE)
	var d := _d()
	match what:
		"camp": return world.enter_zone(HerdData.ZONE, Vector2(4060, 1560))
		"rock": return world.enter_zone(HerdData.ZONE, sq([199.6, 81.6]))
		"old":
			world.enter_zone(HerdData.ZONE, sq([198.4, 88.0]))
			begin()
			d.tried = true
			for i in 5:
				w.goats[i].st = "out"
				w.goats[i].p = sq(HerdData.GATHER) + Vector2(-80 + 36 * i, 30 * (i % 2))
				d.out.append(i)
			Run.people.joss.at = sq(HerdData.GATHER) + Vector2(-60, 70)
			w.joss = Run.people.joss.at
			w.plank.p = w.plank.to
			_across()
			return
	d.state = "back"
	d.end = what
	d.out = [0, 1, 2, 3, 4, 5] if what == "all" else [1, 3, 4] if what == "some" else []
	d.kid = what == "all"
	Save.d.quests[HerdData.QUEST] = {"state": "active", "n": 0}
	world.enter_zone(HerdData.ZONE, Vector2(4060, 1560))


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	queue_redraw()
	(get_meta("up") as Node2D).queue_redraw()
	(get_meta("hot") as Node2D).queue_redraw()


func _draw() -> void:
	if not on() or get_parent() != Run.zone or Run.P == null: return
	var P := Run.P.position
	if P.distance_to(sq(HerdData.PEN)) < 1300: _pen()
	if P.distance_to(sq(HerdData.ROCK)) > 1500: return
	if w.pen: _crust()
	else:
		if not _d().kid and gone() < .9: _hole(sq(HerdData.CRACK))
	if not w.plank.is_empty() and not w.plank.has("laid"):
		draw_set_transform(w.plank.p, w.plank.n.angle())
		plank(self, Rect2(-HerdData.LONG, -34, HerdData.LONG * 2, 68), 1.0)
		draw_set_transform(Vector2.ZERO)


## The lava over the edge of the rock, inwards (drawn by a node of its own, with its shader).
func _rise(ci: Node2D) -> void:
	var k := gone()
	if w.pen or k <= .01: return
	var c := sq(HerdData.ROCK)
	var a := _left(k)
	var n := _inner.size()
	for i in n:
		var j := (i + 1) % n
		var q := PackedVector2Array([_inner[i] + (_inner[i] - c).normalized() * 34, _inner[j] + (_inner[j] - c).normalized() * 34, a[j], a[i]])
		if a[i].distance_to(a[j]) < .5: q.remove_at(2)
		var far := minf(1, q[0].distance_to(a[i]) / 60)
		var cols := PackedColorArray([Color(far, 0, 0), Color(far, 0, 0), Color(0, 0, 0), Color(0, 0, 0)].slice(0, q.size()))
		var uv := PackedVector2Array()
		for v in q: uv.append(v / HerdData.T)
		ci.draw_polygon(q, cols, uv)


## What is left of the place: a black crust, with the red still in its cracks.
func _crust() -> void:
	draw_colored_polygon(_inner, Color("#241f20"))
	var c := sq(HerdData.ROCK)
	for i in _inner.size():
		if i % 3 == 0: draw_polyline(PackedVector2Array([_inner[i], _inner[i].lerp(c, .4) + Vector2(14 * sin(i), 12 * cos(i * 2)), _inner[i].lerp(c, .75)]), Color("#0e0b0c"), 4, true)
		if i % 5 == 0: draw_line(_inner[i].lerp(c, .3), _inner[i].lerp(c, .5) + Vector2(12 * cos(i), 0), Color("#d0501c", .35 + .2 * sin(Run.time + i)), 2, true)


func _hole(p: Vector2) -> void:
	var out_ := PackedVector2Array([p + Vector2(-46, -14), p + Vector2(-14, -18), p + Vector2(20, -13), p + Vector2(50, 4), p + Vector2(18, 17), p + Vector2(-20, 15)])
	draw_colored_polygon(out_, Color("#191516"))
	out_.append(out_[0])
	draw_polyline(out_, Color("#4c4544"), 3, true)


## The Forge's walkway: an iron frame with cross bars, rusted. In its own axes.
static func plank(ci: CanvasItem, b: Rect2, a: float) -> void:
	ci.draw_rect(b, Color("#17120f", a))
	var n := maxi(4, int(b.size.x / 15))
	for i in n:
		var x := b.position.x + 5 + i * (b.size.x - 10) / n
		ci.draw_rect(Rect2(x, b.position.y + 8, (b.size.x - 10) / n - 3, b.size.y - 16), Color("#5b4a40", a) if i % 3 else Color("#6b5344", a))
		ci.draw_line(Vector2(x + 1.5, b.position.y + 9), Vector2(x + 1.5, b.end.y - 9), Color("#8a705c", a * .8), 1.4, true)
	for y in [b.position.y + 5, b.end.y - 5]:
		ci.draw_line(Vector2(b.position.x, y), Vector2(b.end.x, y), Color("#17120f", a), 10)
		ci.draw_line(Vector2(b.position.x + 2, y), Vector2(b.end.x - 2, y), Color("#4b5056", a), 6)
		for i in 7: ci.draw_circle(Vector2(lerpf(b.position.x + 8, b.end.x - 8, i / 6.0), y), 2.2, Color("#99826e", a))


## The pen: a low fence of dead branches, with its gate on the east side.
func _pen() -> void:
	var c := sq(HerdData.PEN)
	var h := Vector2(HerdData.PEN_HALF[0], HerdData.PEN_HALF[1]) * 48
	draw_rect(Rect2(c - h, h * 2), Color("#6b5a45", .35))
	var corners := [c + Vector2(-h.x, -h.y), c + Vector2(h.x, -h.y), c + Vector2(h.x, h.y), c + Vector2(-h.x, h.y)]
	for s in 4:
		var a: Vector2 = corners[s]
		var b: Vector2 = corners[(s + 1) % 4]
		if s == 1:      # (its gate, ajar)
			_rail(a, a.lerp(b, .3), s)
			_rail(a.lerp(b, .7), b, s + 7)
			_rail(a.lerp(b, .3), a.lerp(b, .3) + Vector2(52, 34), s + 3)
		else: _rail(a, b, s)


func _rail(a: Vector2, b: Vector2, sd: int) -> void:
	var n := maxi(1, int(a.distance_to(b) / 46))
	var side := (b - a).normalized().orthogonal()
	draw_line(a + Vector2(4, 6), b + Vector2(4, 6), Color(0, 0, 0, .25), 9, true)
	for r in 2:
		var line := PackedVector2Array()
		for i in n + 1: line.append(a.lerp(b, i / float(n)) + side * ((r * 2 - 1) * 3 + 2 * sin(i * 2.3 + sd + r)))
		draw_polyline(line, Color("#1f1710"), 8, true)
		draw_polyline(line, Color("#8a6f52") if r else Color("#75593f"), 4.6, true)
	for i in n + 1:
		draw_circle(a.lerp(b, i / float(n)), 7, Color("#1f1710"))
		draw_circle(a.lerp(b, i / float(n)), 5, Color("#97795a"))


static func _draw_flock(ci: CanvasItem) -> void:
	if not on() or Run.P == null: return
	var P := Run.P.position
	for g in w.goats: if g.a > 0 and g.p.distance_to(P) < 1500: goat(ci, g.p, g.dir, (1.08 if g.i == HerdData.OLD else .96) * (.6 + .4 * g.a), g.a, g.walk, true, g.i)
	if not w.kid.is_empty() and w.kid.rock == null and w.kid.p.distance_to(P) < 1500: goat(ci, w.kid.p, w.kid.dir, .56, 1.0, w.kid.walk, true, 9)


## A goat from above, looking up (its turn is added): a narrow body, ears out to the sides and horns that sweep back.
static func goat(ci: CanvasItem, p: Vector2, turn: float, k: float, a: float, walk: float, shade: bool, i := 9) -> void:
	var coat: Color = [Color("#cfc4b2"), Color("#8c6f55"), Color("#e4ddd0"), Color("#5d4d44"), Color("#b79a78"), Color("#a9a29b"), Color("#fff"), Color("#fff"), Color("#fff"), Color("#d9c7ad")][i]
	coat.a = a
	var ink := Color(.12, .09, .08, a)
	if shade:
		ci.draw_set_transform(p + Vector2(4, 6), turn, Vector2(k, k))
		ci.draw_colored_polygon(_oval(Vector2(0, 4), 13, 25), Color(0, 0, 0, .26 * a))
	ci.draw_set_transform(p, turn, Vector2(k, k))
	var s := sin(walk * .16)
	for q in [[-9, -10, s], [9, -10, -s], [-9, 17, -s], [9, 17, s]]:
		ci.draw_circle(Vector2(q[0], q[1] + q[2] * 6), 4.6, ink)
		ci.draw_circle(Vector2(q[0], q[1] + q[2] * 6), 2.8, coat.darkened(.45))
	ci.draw_line(Vector2(0, 26), Vector2(s * 3, 33), ink, 7, true)
	ci.draw_line(Vector2(0, 26), Vector2(s * 3, 32), coat, 3.5, true)
	ci.draw_colored_polygon(_oval(Vector2(0, 5), 14, 24), ink)
	ci.draw_colored_polygon(_oval(Vector2(0, 5), 11.5, 21.5), coat)
	ci.draw_line(Vector2(0, -12), Vector2(0, 24), coat.darkened(.3), 3, true)
	for t in [-1, 1]:
		ci.draw_line(Vector2(5 * t, -24), Vector2(14 * t, -20), ink, 7, true)
		ci.draw_line(Vector2(5 * t, -24), Vector2(13 * t, -20.4), coat.darkened(.15), 3.6, true)
	ci.draw_colored_polygon(_oval(Vector2(0, -26), 8.5, 12.5), ink)
	ci.draw_colored_polygon(_oval(Vector2(0, -26), 6.3, 10.3), coat.lightened(.08))
	ci.draw_circle(Vector2(0, -35), 3, coat.darkened(.5))
	for t in [-1, 1]:
		var horn := PackedVector2Array([Vector2(3 * t, -25), Vector2(6 * t, -18), Vector2(9 * t, -9)] if i != 9 else [Vector2(3 * t, -25), Vector2(4 * t, -21)])
		ci.draw_polyline(horn, ink, 6, true)
		ci.draw_polyline(horn, Color(.55, .49, .42, a), 3, true)
	ci.draw_set_transform(Vector2.ZERO)


static func _oval(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for q in 20: o.append(c + Vector2(cos(TAU * q / 20) * rx, sin(TAU * q / 20) * ry))
	return o

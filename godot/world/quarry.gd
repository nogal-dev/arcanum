class_name Quarry
extends Node2D
## Greystone Quarry's quest, "Three mouths" (v0.117, docs/zona-cantera-misiones.md; places and numbers in QuarryData, words in
## QuarryWords, who says what in QuarryTalk): the barrier the stonecutters hold, the three mouths the creatures come out of, and
## the way down with three carts, where somebody throws the first stone. The people are Mates, here and always.
##
## Save.d.quarry.state:
##   ""       nobody has asked you (a mouth you shut counts all the same)
##   "mouths" you are shutting them; with the three shut, Thora waits for your word to go down
##   "held"   the barrier is at the head of the pit's ramp

## What is going on: {world, route, long, mouths: {id: {...}}, gates, units, crane, crack, march, clock...}.
static var w := {}
static var _full = null

var _over: Node2D
var _words: Node2D
var _soft: GradientTexture2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * QuarryData.T
static func _d() -> Dictionary:
	var d = Save.d.get("quarry")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.quarry = {}
	Save.d.quarry.merge({"state": "", "mouths": {"east": "", "west": "", "north": ""}, "carts": 3, "tries": 0, "first": false, "led": false, "fetched": false, "wet": 0.0, "bowls": {}})
	_full = Save.d.quarry
	return Save.d.quarry
static func state() -> String: return _d().state
static func on() -> bool: return not w.is_empty() and Run.zone != null and Run.zone.id == QuarryData.ZONE
static func marching() -> bool: return on() and not w.march.is_empty()
static func mouth(id: String) -> String: return _d().mouths[id]
static func shut() -> int: return _d().mouths.values().filter(func(m): return m != "").size()
static func badly() -> int: return _d().mouths.values().filter(func(m): return m == "half").size()
static func line() -> int: return 2 if state() == "held" else 1
## Did you bring the hill down on their road?
static func razed() -> bool: return Troubles.state("rockslide") != null and Troubles.state("rockslide").get("razed", false)


## How many of a pack are left (Creatures.populate): each lives off the heat of a mouth, and goes when it is shut.
static func pack(zone_id: String, i: int, n: int) -> int:
	if zone_id != QuarryData.ZONE: return n
	for id in QuarryData.PACKS:
		if QuarryData.PACKS[id].has(i): return 0 if state() == "held" or mouth(id) == "whole" else ceili(n / 2.0) if mouth(id) == "half" else n
	return n


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	Mates.clear()
	QuarryHomes.lay(zone)
	if zone.id != QuarryData.ZONE: return
	var q: Dictionary = zone.map.quest
	w = {"world": world, "zone": zone, "mouths": {}, "gates": [], "units": [], "corners": [], "march": {}, "crane": {}, "crack": {}, "cool": {}, "debris": [], "clock": 0.0, "lead": false, "fetch": 0.0, "t": 0.0}
	for i in 3:
		var id: String = QuarryData.MOUTHS[i]
		var u := Vector2.from_angle(deg_to_rad(q.mouths[i][2]))
		w.mouths[id] = {"id": id, "i": i, "c": Vector2(q.mouths[i][0], q.mouths[i][1]), "u": u, "a": deg_to_rad(q.mouths[i][2]), "next": 3.0}
	var way := PackedVector2Array()
	for i in range(0, q.route.size(), 2): way.append(Vector2(q.route[i], q.route[i + 1]))
	w.route = way
	w.at = [0.0]
	for i in range(1, way.size()): w.at.append(w.at[-1] + way[i - 1].distance_to(way[i]))
	w.long = w.at[-1]
	_barrier(zone)
	_east(world)
	_west(world, zone)
	_people(world, zone)
	# what you left behind you in the gallery
	if _d().get("north", "") != "" and mouth("north") == "": close("north", _d().north)
	var view := Quarry.new()
	view.name = "Quarry"
	view.z_index = 1
	zone.add_child(view)


static func _people(world: GameWorld, zone: Zone) -> void:
	var lvl := int(Rules.zone_levels(zone.id)[0]) + 2
	for id in QuarryData.PEOPLE:
		var post: Array = QuarryData.POSTS[line()][id]
		var at := sq(post)
		# (Dunstan is still by his cart until the road is clear, and there he waits for you to follow him up)
		if id == "dunstan" and Troubles.state("rockslide") == null and state() == "": continue
		if id == "dunstan" and leads(): at = Run.people.dunstan.at if Run.people.has("dunstan") else at
		var m := Mates.add(world, Mate.make(id, at, load("res://assets/people/quarry/%s.png" % id), lvl))
		m.look = deg_to_rad(post[2])
		m.brave = 1 if _d().first else 0
		m.holds = "pick" if id in ["roald", "merrin", "aila"] else ""
		m.set_meta("look", m.look)


## Dunstan has the road clear and hasn't taken you up yet.
static func leads() -> bool:
	var st = Troubles.state("rockslide")
	return st != null and st.state == "done" and not razed() and not _d().led and state() == ""


# ---------------------------------------------------------------- the barrier

static func _barrier(zone: Zone) -> void:
	for b in QuarryData.BARRIERS[line()]:
		var out := Vector2.from_angle(deg_to_rad(b.out))
		for i in range(1, b.pts.size() - 1):
			var a := (sq(b.pts[i]) - sq(b.pts[i - 1])).normalized() - (sq(b.pts[i + 1]) - sq(b.pts[i])).normalized()
			w.corners.append({"c": sq(b.pts[i]), "out": (a.normalized() if a.length() > .05 else out).angle() if a.dot(out) >= 0 else (-a).angle()})
		for i in b.pts.size() - 1:
			var p := sq(b.pts[i])
			var e := sq(b.pts[i + 1])
			var u := (e - p).normalized()
			var n := u.orthogonal()
			if n.dot(out) < 0: n = -n
			var from := 0.0
			var L := p.distance_to(e)
			var cuts: Array = b.gates.filter(func(g): return (sq(g) - p).dot(u) > 0 and (sq(g) - p).dot(u) < L and absf((sq(g) - p).dot(n)) < 40)
			cuts.sort_custom(func(x, y): return (sq(x) - p).dot(u) < (sq(y) - p).dot(u))
			for g in cuts + [null]:
				var to: float = L if g == null else (sq(g) - p).dot(u) - float(g[2]) * QuarryData.T / 2
				if to - from > 14:
					# stretches of three and of two, as many as make it up, a hair longer or shorter
					var many := maxi(1, roundi((to - from) / QuarryData.T))
					var k := (to - from) / many
					var at := from
					while many > 0:
						var wide := 3 if many == 3 or many >= 5 else mini(2, many)
						w.units.append({"c": p + u * (at + wide * k / 2), "out": n.angle(), "wide": wide, "k": k / QuarryData.T, "s": w.units.size()})
						at += wide * k
						many -= wide
					_solid(zone, p + u * (from + to) / 2, u.angle(), Vector2(to - from, 26))
				if g == null: break
				from = to + float(g[2]) * QuarryData.T
				var c: Vector2 = p + u * (to + float(g[2]) * QuarryData.T / 2)
				var wide := float(g[2]) * QuarryData.T
				# its two blocks stand; only the frame between them swings
				var free: float = QuarryData.GATES[int(g[2])].free * QuarryData.T
				for s in [-1, 1]: _solid(zone, c + u * s * (wide + free) / 4, u.angle(), Vector2((wide - free) / 2, 26))
				w.gates.append({"c": c, "u": u, "n": n, "w": wide, "size": int(g[2]), "k": 0.0, "open": false, "body": _solid(zone, c, u.angle(), Vector2(free, 22))})


static func _solid(zone: Zone, c: Vector2, a: float, size: Vector2) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_mask = 0
	b.collision_layer = Zone.L_WALK
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	b.add_child(s)
	b.position = c
	b.rotation = a
	zone.add_child(b)
	return b


## Someone opens for you, and shuts behind you; not with a creature at the gate. For the carts it stays open.
static func _gates(dt: float) -> void:
	for g in w.gates:
		var near: bool = Run.P.position.distance_to(g.c) < (QuarryData.GATE_NEAR if not g.open else QuarryData.GATE_NEAR + 40)
		for m in Mates.list: if m.mind in ["go", "push", "follow"] and m.position.distance_to(g.c) < QuarryData.GATE_NEAR + 20: near = true
		for m in Mates.list: if m.kind == "cart" and m.position.distance_to(g.c) < 180: near = true
		var bad: bool = Run.E.any(func(e): return e.hp > 0 and e.trouble == "" and e.position.distance_to(g.c) < 70)
		var want: bool = near and not (bad and not g.open)
		if want != g.open:
			g.open = want
			Sound.play("door_open" if want else "door_close", g.c, -2, .7)
		g.k = move_toward(g.k, 1.0 if g.open else 0.0, dt / QuarryData.GATE_SWING)
		g.body.collision_layer = 0 if g.k > .5 else Zone.L_WALK


# ---------------------------------------------------------------- the mouths

static func close(id: String, how: String) -> void:
	if mouth(id) != "": return
	_d().mouths[id] = how
	if on():
		Run.toast(T(QuarryWords.CLOSED[how]), Color("#ffd76a") if how == "whole" else Color("#e0b98a"))
		Run.after(2.2, func(): Run.toast(T(QuarryWords.COOLS), Color("#cfc9ef")))
		_cool(id, how)
	# nobody asked you to, and you go on: somebody comes to ask why
	if state() == "" and razed() and shut() == 2 and not _d().fetched: _d().fetched = true
	Save.save()


## Its stretch goes cold: those that lived on it lose interest and leave, the way the heat went.
static func _cool(id: String, how: String) -> void:
	var c: Vector2 = w.mouths[id].c
	for e: Enemy in Run.E:
		if e.trouble != "" or e.camp != "" or e.tier == "boss" or e.position.distance_to(c) > 1700: continue
		var nearest := "" 
		var bd := INF
		for k in w.mouths: if w.mouths[k].c.distance_to(e.position) < bd:
			bd = w.mouths[k].c.distance_to(e.position)
			nearest = k
		if nearest != id or (how == "half" and Run.rand() < .5): continue
		w.cool[e.get_instance_id()] = {"e": e, "t": randf_range(.6, 3.0)}


static func _leaving(dt: float) -> void:
	for k in w.cool.keys():
		var q: Dictionary = w.cool[k]
		if not is_instance_valid(q.e) or q.e.hp <= 0:
			w.cool.erase(k)
			continue
		q.t -= dt
		if q.t > 0: continue
		var e: Enemy = q.e
		e.aggro = false
		e.set_meta("calm", true)
		e.modulate.a -= dt * .5
		if e.modulate.a <= 0:
			e.no_death = true
			e.hp = 0


## What still comes up while it is open and you are near.
static func _mouths(dt: float) -> void:
	for id in w.mouths:
		var m: Dictionary = w.mouths[id]
		if mouth(id) != "" or state() == "held" or Run.P.position.distance_to(m.c) > QuarryData.MOUTH_NEAR: continue
		m.next -= dt
		if m.next > 0: continue
		m.next = randf_range(QuarryData.COMES[0], QuarryData.COMES[1])
		if Run.E.filter(func(e): return e.hp > 0 and e.get_meta("mouth", "") == id).size() >= QuarryData.AT_ONCE: continue
		var e := _rise(["pebble", "pebble", "spiker"][randi() % 3], m.c + m.u * QuarryData.T * 2.4 + m.u.orthogonal() * randf_range(-24, 24))
		e.set_meta("mouth", id)


## Out of the rock, in a burst of dust.
static func _rise(type: String, at: Vector2, tier := "normal") -> Enemy:
	var lv := Rules.zone_levels(QuarryData.ZONE)
	var e: Enemy = w.world.add_creature(Enemy.make(type, at, roundi(lerpf(lv[0], lv[1], .5)), tier))
	Run.ring(at.x, at.y, e.r + 18, Color("#b8a88c"), .45)
	Sound.play("hit_earth", at, -4, .7)
	return e


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("quarry-")
static func hit(e: Enemy, el: String, form: String, at: Vector2) -> void:
	if not on(): return
	match e.trouble:
		"quarry-crack": _on_wedges(el, form)
		"quarry-block": _on_block(el, form, at)


# the east one: oak wedges in a row, that swell
static func _east(world: GameWorld) -> void:
	var m: Dictionary = w.mouths.east
	var c: Vector2 = m.c - m.u * QuarryData.T * QuarryData.CRACK_UP
	w.crack = {"c": c, "wet": float(_d().wet), "blows": 0, "fall": -1.0, "seen": 0.0, "jory": 0.0, "last": -9.0, "warned": false}
	if mouth("east") == "": w.crack.body = Spire._stand_in(world, c, 1.25, "quarry-crack")


static func wedge(i: int) -> Vector2:
	var m: Dictionary = w.mouths.east
	return w.crack.c + m.u.orthogonal() * (i - 2) * -26.0


static func _on_wedges(el: String, form: String) -> void:
	var k: Dictionary = w.crack
	if mouth("east") != "" or k.fall >= 0: return
	if QuarryData.SWELLS.has(el):
		# (what is held wets them little by little)
		var by: float = QuarryData.SWELLS[el] * (.22 if form in ["channel", "beam", "orbit", "aura"] else 1.0)
		_wet(by, el)
	elif QuarryData.BREAKS.has(el):
		if Run.time - k.last < .25: return
		k.last = Run.time
		k.blows += 1
		Sound.play("hit_earth", k.c, 0, .8)
		Run.ring(k.c.x, k.c.y, 40, Color("#c8b89a"), .25)
		if k.blows == 2: Run.txt(k.c.x, k.c.y - 50, T(QuarryWords.CHIPS), "#e8dcc0", false, 3.0)
		if k.blows >= QuarryData.BLOWS: _drop_rock("half")
	elif Run.time - k.last > 2.5:
		k.last = Run.time
		Run.txt(k.c.x, k.c.y - 50, T(QuarryWords.NOTHING), "#b9b3dc", false, 2.0)


static func _wet(by: float, el := "water") -> void:
	var k: Dictionary = w.crack
	var was := int(k.wet)
	k.wet = minf(QuarryData.WEDGES, k.wet + by)
	_d().wet = k.wet
	if int(k.wet) > was:
		Sound.play("creak", k.c, 0, .75 - .05 * int(k.wet))
		var p := wedge(int(k.wet) - 1)
		Run.ring(p.x, p.y, 20, Color(MagicData.ELEMENTS[el].c), .35)
	if k.wet >= QuarryData.WEDGES: _drop_rock("whole")


static func _drop_rock(how: String) -> void:
	var k: Dictionary = w.crack
	if k.fall >= 0: return
	k.fall = 0.0
	k.how = how
	Sound.play("groan", k.c, 2, .8)


static func _crack(dt: float) -> void:
	var k: Dictionary = w.crack
	if k.is_empty(): return
	if k.fall >= 0 and mouth("east") == "":
		k.fall += dt
		if k.how == "whole" and fmod(k.fall, .55) < dt: Sound.play("creak", k.c, 2, randf_range(.6, .9))
		Run.shake = maxf(Run.shake, .04 + .05 * k.fall)
		if k.fall >= (QuarryData.GIVES if k.how == "whole" else .7): _landed("east", k.how)


## Rock comes down on a mouth: whoever is under it, creature or not, pays for it.
static func _landed(id: String, how: String) -> void:
	var m: Dictionary = w.mouths[id]
	var c: Vector2 = m.c + m.u * QuarryData.T * 1.6
	Run.shake = maxf(Run.shake, .55)
	Sound.play("hit_earth", c, 6, .5)
	Sound.play("grille", c, 0, .5)
	for i in 3: Run.after(i * .08, func(): Run.ring(c.x, c.y, 70 + i * 34, Color("#c8b89a"), .6))
	for e in Run.E: if e.trouble == "" and e.hp > 0 and e.position.distance_to(c) < 92: Combat.deal(e, e.max * 1.2, Color("#e8dcc0"), true)
	if Run.P.position.distance_to(c) < 80: Combat.hit_player(Run.P.max * .45, "", null, {"x": m.c.x, "y": m.c.y})
	if id == "east":
		if w.crack.has("body"): w.crack.body.hp = 0
		if w.crack.has("body"): w.crack.body.no_death = true
		var j := Mates.by("jory")
		if j != null and w.crack.jory > 0:
			j.holds = ""
			go_home(j)
			j.say(QuarryWords.J_WHOLE if how == "whole" else QuarryWords.J_HALF, true)
			if how == "whole": People.add("jory", "wedges")
	close(id, how)


## Jory and his two buckets: he comes behind you, and wets them one by one while nothing is near him.
static func jory_comes() -> void:
	var j := Mates.by("jory")
	if j == null: return
	j.mind = "follow"
	j.holds = "buckets"
	j.say(QuarryWords.J_WITH, true)


## Back behind the barrier: from the east by Aila's gate. (Once you don't see them, they are there.)
static func go_home(m: Mate) -> void:
	m.mind = "go"
	m.sp = MateData.RUN
	m.to = [m.home]
	if m.position.x > 117 * QuarryData.T: m.to = QuarryData.BY_EAST.map(func(q): return sq(q)) + m.to


static func jory_out() -> bool:
	var j := Mates.by("jory") if on() else null
	return j != null and j.holds == "buckets"


static func _jory(dt: float) -> void:
	var j := Mates.by("jory")
	if j == null or j.holds != "buckets" or mouth("east") != "" or w.crack.fall >= 0: return
	if j.mind == "down" or j.hp < j.max * .35:
		j.holds = ""
		j.say(QuarryWords.J_HURT, true)
		if j.mind != "down":
			go_home(j)
		return
	var spot: Vector2 = wedge(mini(4, int(w.crack.wet))) - w.mouths.east.u * 30
	if j.position.distance_to(spot) < 330 and Heights.level(w.zone, j.position) == Heights.level(w.zone, spot):
		if j.position.distance_to(spot) > 12:
			j.mind = "go"
			j.to = [spot]
			return
		j.mind = "work"
		j.look = w.mouths.east.a
		if j.fear > 0: return
		w.crack.jory += dt
		if w.crack.jory >= QuarryData.JORY_SECS:
			w.crack.jory = .01
			j.say(QuarryWords.J_WORK[mini(4, int(w.crack.wet))], true)
			_wet(1.0)
	else:
		if j.mind == "work" or (j.mind == "go" and j.to.is_empty()): j.mind = "follow"
		if j.position.distance_to(spot) < 330: j.say(QuarryWords.J_TOP)      # (below it)


# the west one: the crane that was left with its block hanging
static func _west(world: GameWorld, zone: Zone) -> void:
	var foot := sq(QuarryData.CRANE.foot)
	var c := {"foot": foot, "a": deg_to_rad(QuarryData.CRANE.rest if mouth("west") == "" else 12.0), "v": 0.0, "push": 0.0, "drop": -1.0, "gone": mouth("west") != "", "at": Vector2.ZERO}
	w.crane = c
	Deep._disc(zone, foot, 26, Zone.L_WALK)
	if c.gone: return
	c.body = Spire._stand_in(world, tip(), .7, "quarry-block")
	Grip.things.append({"r": 26.0, "at": func() -> Vector2: return foot, "sides": func() -> Array: return Grip.four_sides(), "say": QuarryWords.WHEEL, "crane": true,
		"free": func() -> bool: return not c.gone and c.drop < 0, "speed": func() -> float: return 1.0,
		"shift": func(_way: Vector2, by: float) -> bool:
			c.push = signf(by)
			return false})


static func tip() -> Vector2: return w.crane.foot + Vector2.from_angle(w.crane.a) * QuarryData.CRANE.arm * QuarryData.T
## Where the block has to be: over the ground before the mouth.
static func mark() -> Vector2: return w.mouths.west.c + w.mouths.west.u * QuarryData.T * 1.45


static func _on_block(el: String, form: String, at: Vector2) -> void:
	var c: Dictionary = w.crane
	if c.gone or c.drop >= 0: return
	if QuarryData.CUTS.has(el):
		Sound.play("hit_" + el, tip())
		_let_block_go()
	elif el == "wind":
		var n := Vector2.from_angle(c.a).orthogonal()
		var from: Vector2 = at if at.distance_to(tip()) > 4 else Run.P.position
		c.v += QuarryData.GUST * (.2 if form in ["channel", "beam", "orbit", "aura"] else 1.0) * signf((tip() - from).dot(n))
		Sound.play("creak", tip())


static func _let_block_go() -> void:
	var c: Dictionary = w.crane
	if c.gone or c.drop >= 0: return
	c.drop = 0.0
	c.at = tip()
	Sound.play("latch", c.foot, 2, .8)
	Grip.let_go()


static func _crane(dt: float) -> void:
	var c: Dictionary = w.crane
	var C := QuarryData.CRANE
	if c.is_empty(): return
	if c.drop >= 0 and not c.gone:
		c.drop += dt
		if c.drop >= QuarryData.FALLS:
			c.gone = true
			c.body.no_death = true
			c.body.hp = 0
			var good: bool = c.at.distance_to(mark()) <= C.near * QuarryData.T
			c.shift = Vector2.ZERO if good else c.at - mark()
			_landed("west", "whole" if good else "half")
	if c.gone and absf(c.v) < .001: return
	c.v += c.push * C.push * dt
	c.push = 0.0
	c.v *= exp(-C.drag * dt)
	c.v = clampf(c.v, -C.top, C.top)
	c.a += c.v * dt
	if c.a < deg_to_rad(C.from) or c.a > deg_to_rad(C.to):
		c.a = clampf(c.a, deg_to_rad(C.from), deg_to_rad(C.to))
		if absf(c.v) > .1: Sound.play("grille", c.foot, -8, 1.2)
		c.v *= -.25
	if absf(c.v) > .06 and fmod(Run.time, 1.1) < dt: Sound.play("creak", c.foot, -5, .7 + absf(c.v))
	if c.has("body") and not c.gone and is_instance_valid(c.body): c.body.position = tip()


static func near(p: Vector2) -> String:
	if not on() or marching(): return ""
	var c: Dictionary = w.crane
	if not c.gone and c.drop < 0 and p.distance_to(lever()) < 46 and not Grip.pushing(): return "quarry:lever"
	if mouth("north") == "" and p.distance_to(outside()) < 62: return "quarry:in"
	return QuarryHomes.near(p)
## Before the north mouth.
static func outside() -> Vector2:
	var m: Array = _quest().mouths[1]
	return Vector2(m[0], m[1]) + Vector2.from_angle(deg_to_rad(m[2])) * QuarryData.T * 2.5
static var _map := {}
static func _quest() -> Dictionary:
	if _map.is_empty(): _map = JSON.parse_string(FileAccess.get_file_as_string("res://zones/quarry.json")).quest
	return _map
static func lever() -> Vector2: return w.crane.foot + Vector2(-52, 34)
static func use(what: String) -> void:
	if what == "quarry:lever": _let_block_go()
	elif what.begins_with("quarry:pot") or what.begins_with("quarry:look"): QuarryHomes.use(what)
	elif what == "quarry:in": w.world.enter_zone(BurrowData.ZONE, Vector2(BurrowData.SPAWN[0], BurrowData.SPAWN[1]) * QuarryData.T)


# ---------------------------------------------------------------- the way down with the carts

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


static func begin_march() -> void:
	var d := _d()
	var top := where_on(Vector2(w.zone.map.quest.ramps[2][3], w.zone.map.quest.ramps[2][4]))
	var lvl := int(Rules.zone_levels(QuarryData.ZONE)[0]) + 2
	w.march = {"t": 0.0, "carts": [], "phase": "go", "wave": {}, "yours": -9.0, "end": w.long - 40.0, "said": {}, "done": -1.0, "crossing": where_on(sq(QuarryData.WAVE_AT))}
	for i in 3:
		var m := Mate.make("cart%d" % i, point(top - QuarryData.START_BACK - i * QuarryData.GAP), null, lvl)
		m.kind = "cart"
		m.r = 34.0
		m.max = MateData.CART_HP * pow(MateData.GROWS, lvl)
		m.hp = m.max * (QuarryData.WORSE if d.tries > 0 else 1.0)
		m.z_index = -1
		Mates.add(w.world, m)
		var cart := {"m": m, "i": i, "s": top - QuarryData.START_BACK - i * QuarryData.GAP, "crew": QuarryData.CREW[i], "roll": 0.0}
		w.march.carts.append(cart)
		if i == 2:
			Grip.things.append({"r": 74.0, "at": func() -> Vector2: return m.position, "sides": func() -> Array: return [along(cart.s)], "say": QuarryWords.PUSH, "pull": false, "cart": true,
				"free": func() -> bool: return marching() and m.hp > 0 and w.march.phase == "go" and not _danger(m), "speed": func() -> float: return QuarryData.YOU_PUSH,
				"shift": func(_way: Vector2, by: float) -> bool: return _push(cart, by), "turn": func(_way: Vector2) -> Vector2: return along(cart.s)})
	# (loading them took a while: everyone is where they are needed)
	Run.fade = 1.0
	for c in w.march.carts: for k in 2:
		var who := Mates.by(c.crew[k])
		who.position = point(c.s + (94 if k == 0 else -92))
		who.mind = "go"
		who.to = [who.position]
	for id in ["thora", "jory"]:
		Mates.by(id).mind = "go"
		Mates.by(id).position = point(top + 60) if id == "thora" else point(top - QuarryData.START_BACK - 2 * QuarryData.GAP) + Vector2(0, 70)
	Mates.by("thora").say(QuarryWords.GO, true)
	Sound.play("creak", point(top), 2, .7)
	for m in Mates.list: if m.kind == "person" and m.hp <= 0: _raise(m)


static func _raise(m: Mate) -> void:
	m.hp = m.max
	m.mind = "stay"


static func _alive() -> Array: return w.march.carts.filter(func(c): return c.m.hp > 0)
static func _danger(m: Mate) -> bool: return Run.E.any(func(e): return e.hp > 0 and e.trouble == "" and e.yielded == "" and (e.aggro or not e.march.is_empty()) and e.position.distance_to(m.position) < QuarryData.LET_GO)


## A cart goes on by that much, if the one before leaves it room.
static func _push(cart: Dictionary, by: float) -> bool:
	var ahead := _alive().filter(func(c): return c.i < cart.i)
	var most: float = ahead[-1].s - QuarryData.CLOSE if not ahead.is_empty() else w.march.end
	if by <= 0 or cart.s >= most: return false
	var was: float = cart.s
	cart.s = minf(most, cart.s + by)
	cart.m.position = point(cart.s)
	cart.m.look = along(cart.s).angle()
	cart.roll += cart.s - was
	if int(cart.roll / 90) != int((cart.roll - (cart.s - was)) / 90): Sound.play("creak", cart.m.position, -9, randf_range(.6, .9))
	return true


static func _march(dt: float) -> void:
	var M: Dictionary = w.march
	M.t += dt
	var carts := _alive()
	if M.done >= 0:
		M.done += dt
		if M.done > 1.2: (_arrive if not carts.is_empty() else retreat).call()
		return
	if carts.is_empty():
		M.done = 0.0
		Mates.by("thora").say(QuarryWords.RETREAT, true)
		return
	var first: Dictionary = carts[0]
	var last: Dictionary = carts[-1]
	var P := Run.P
	if M.phase == "wave": _wave(dt)
	elif M.wave.is_empty() and first.s >= M.crossing - 40: _wave_starts()
	var hold: bool = M.phase == "wave"
	var far: bool = P.position.distance_to(first.m.position) > QuarryData.WAIT_FOR_YOU and P.position.distance_to(last.m.position) > QuarryData.WAIT_FOR_YOU
	if far and not hold: _line("far", "thora", QuarryWords.FAR, 12.0)
	if Grip.pushing() and Grip.held.thing.has("cart"): M.yours = Run.time
	for c in carts:
		var m: Mate = c.m
		m.look = along(c.s).angle()
		var mine: bool = c.i == 2 and Run.time - M.yours < 1.4
		var free: bool = hold or _danger(m)
		var hands := 0
		for k in 2:
			var who := Mates.by(c.crew[k])
			if who == null or not who.standing(): continue
			var u := along(c.s)
			var place := point(c.s + 94) if k == 0 else point(c.s - 92)
			if mine: place = m.position + u.orthogonal() * (74 if k == 0 else -74) - u * 20
			who.set_meta("pulls", k == 0)
			if free or who.fear > 0:
				if who.mind == "push" or who.mind == "go":
					who.mind = "stay"
					who.home = who.position if who.position.distance_to(m.position) < 150 else m.position + u.orthogonal() * (60 if k == 0 else -60)
				continue
			if not mine and who.position.distance_to(place) < 16:
				who.mind = "push"
				who.position = place
				who.look = u.angle()
				hands += 1
			else:
				who.mind = "go"
				who.sp = MateData.RUN if who.position.distance_to(place) > 90 else MateData.WALK
				who.to = [place]
		if mine or free or far or hands == 0: continue
		if c.i < last.i and c.s - last.s > QuarryData.STRUNG + (last.i - c.i - 1) * 60: continue
		_push(c, QuarryData.SPEED[c.i] * (1.0 if hands == 2 else .6) * dt)
	if not hold:
		var t := Mates.by("thora")
		var j := Mates.by("jory")
		for q in [[t, point(first.s + 210) + along(first.s).orthogonal() * 26], [j, last.m.position + along(last.s).orthogonal() * 66]]:
			if q[0].standing() and q[0].fear <= 0:
				q[0].mind = "go"
				q[0].sp = MateData.RUN if q[0].position.distance_to(q[1]) > 130 else MateData.WALK
				q[0].to = [q[1]]
	if first.s >= M.end - 10 and last.s >= M.end - (carts.size() - 1) * QuarryData.CLOSE - 26 and not hold: M.done = 0.0


static func _line(key: String, who: String, text: String, every := 1e9) -> void:
	if Run.time - float(w.march.said.get(key, -1e9)) < every: return
	w.march.said[key] = Run.time
	var m := Mates.by(who)
	if m != null and m.standing(): m.say(text, true)


# ---------------------------------------------------------------- those that were left without a mouth

static func _wave_starts() -> void:
	w.march.phase = "wave"
	w.march.wave = {"t": 0.0, "next": 0, "at": 2.6, "scene": -1.0, "brute": null, "last": 0.0, "behind": badly(), "shown": _d().first}
	for m in Mates.people(): if m.mind == "go" or m.mind == "push":
		m.mind = "stay"
		m.home = m.position
	Grip.let_go()
	Sound.play("heart", sq(QuarryData.WAVE_FROM), 4, .5)
	Run.shake = maxf(Run.shake, .18)
	Mates.by("merrin").say(QuarryWords.RUMBLE[0], true)
	Run.after(1.3, func(): if marching(): _say("roald", QuarryWords.RUMBLE[1]))
	Run.after(3.1, func(): if marching(): _say("thora", QuarryWords.RUMBLE[2]))


static func _say(id: String, s: String) -> void:
	var m := Mates.by(id)
	if m != null and m.standing(): m.say(s, true)


static func _wave(dt: float) -> void:
	var v: Dictionary = w.march.wave
	v.t += dt
	if fmod(v.t, .9) < dt and v.t < 24: Run.shake = maxf(Run.shake, .07)
	if v.scene >= 0:
		_first_stone(dt)
		if not v.shown: return
	if v.next < QuarryData.WAVES.size() and v.t >= v.at:
		var kinds: Array = QuarryData.WAVES[v.next]
		for i in kinds.size(): Run.after(i * .55, func(): if marching(): _tumble(kinds[i], i))
		v.next += 1
		v.at = v.t + QuarryData.WAVE_GAP
		v.last = v.t
		# the first time, one of them stops before Berit
		if v.next == 1 and not v.shown:
			v.scene = 0.0
			v.at = INF
	elif v.next >= QuarryData.WAVES.size() and v.behind > 0 and v.t >= v.at:
		# from a mouth badly shut, behind you
		v.behind -= 1
		v.at = v.t + QuarryData.WAVE_GAP * .7
		v.last = v.t
		var from := point(_alive()[-1].s - 520) if not _alive().is_empty() else sq(QuarryData.WAVE_FROM)
		for i in QuarryData.BEHIND.size(): Run.after(i * .5, func(): if marching():
			var e := _rise(QuarryData.BEHIND[i], from + Vector2(randf_range(-40, 40), randf_range(-40, 40)))
			e.march = [point(_alive()[-1].s) if not _alive().is_empty() else from, sq(QuarryData.WAVE_TO[1]), sq(QuarryData.WAVE_TO[2])])
	var left: Array = Run.E.filter(func(e): return e.hp > 0 and e.trouble == "" and e.get_meta("wave", false))
	if v.next >= QuarryData.WAVES.size() and v.behind <= 0 and v.t > v.last + 4 and (left.is_empty() or v.t > v.last + QuarryData.WAVE_LONGEST):
		for e in left:
			e.no_death = true
			e.hp = 0
		w.march.phase = "go"
		Mates.by("ansel").say(QuarryWords.AFTER[0], true)
		Run.after(1.8, func(): if marching(): _say("jory", QuarryWords.AFTER[1]))
		Run.after(3.8, func(): if marching(): _say("thora", QuarryWords.AFTER[2]))


## Down the rails, over the rubble, toward the warm.
static func _tumble(type: String, i: int) -> Enemy:
	var e := _rise(type, sq(QuarryData.WAVE_FROM) + Vector2(randf_range(-14, 14), randf_range(-34, 34)))
	e.march = QuarryData.WAVE_TO.map(func(q): return sq(q) + Vector2(0, (i % 3 - 1) * 30.0))
	e.set_meta("wave", true)
	return e


## One of them stops before Berit, who doesn't move; and a boy of fifteen picks up a stone.
static func _first_stone(dt: float) -> void:
	var v: Dictionary = w.march.wave
	var was: float = v.scene
	v.scene += dt
	var at := func(t: float) -> bool: return was < t and v.scene >= t
	var berit := Mates.by("berit")
	var jory := Mates.by("jory")
	var thora := Mates.by("thora")
	if at.call(1.4): _say("aila", QuarryWords.FREEZE[0])
	if at.call(2.2):
		var u := (sq(QuarryData.WAVE_FROM) - berit.position).normalized()
		v.brute = _rise("brute", berit.position + u * 190)
		v.brute.set_meta("wave", true)
		v.brute.aggro = true
		v.brute.after = berit
		v.brute.cd = 99.0
		berit.brave = 0
		berit.fear = 9.0
	if at.call(3.0): _say("ansel", QuarryWords.STARE[0])
	if at.call(4.2): _say("roald", QuarryWords.STARE[1])
	if at.call(4.6) and jory.standing():
		jory.mind = "work"
		jory.brave = 1
		jory.cd = 99.0
		jory.look = (berit.position - jory.position).angle()
	var foe: Enemy = v.brute if v.brute != null and is_instance_valid(v.brute) and v.brute.hp > 0 else null
	var to: Vector2 = foe.position if foe != null else berit.position
	if v.scene > 4.6 and v.scene < 7.4:
		jory.look = lerp_angle(jory.look, (to - jory.position).angle(), .1)
		jory.wind = maxf(.02, MateData.WIND_UP * (1 - clampf((v.scene - 5.2) / 1.6, 0, 1)))
	if at.call(6.0): _say("jory", QuarryWords.LEAVE_HER)
	if at.call(7.0):
		jory.wind = 0.0
		jory.swing = .3
		if foe != null:
			Mates.throw_at(jory, foe, true, foe.max * .16)
			foe.after = jory
		_d().first = true
		Save.save()
	if at.call(8.2): _say("jory", QuarryWords.LOOKED)
	if at.call(8.9):
		thora.brave = 1
		thora.look = (to - thora.position).angle()
		if foe != null: Mates.throw_at(thora, foe, true, foe.max * .16)
		thora.say(QuarryWords.HANDS, true)
	if at.call(9.8):
		for m in Mates.people():
			m.brave = 1
			m.fear = 0.0
			m.cd = randf_range(.1, 1.4)
			if m.mind == "work": m.mind = "stay"
		if foe != null:
			foe.after = null
			foe.cd = 1.0
		_say("roald", QuarryWords.FIGHT[0])
		v.shown = true
		v.at = v.t + 1.5


static func cart_broken(m: Mate) -> void:
	w.debris.append({"p": m.position, "a": m.look})
	Sound.play("hit_earth", m.position, 4, .6)
	Sound.play("hit_plant", m.position, 2, .6)
	Run.shake = maxf(Run.shake, .3)
	for i in 3: Run.ring(m.position.x, m.position.y, 40 + i * 22, Color("#b89a6a"), .5)
	if Grip.pushing() and Grip.held.thing.has("cart"): Grip.let_go()
	m.mind = "gone"
	m.hide()
	if marching(): _say("roald", QuarryWords.LOST_CART)


## Down at last: the barrier goes up at the head of the pit's ramp, with what arrived.
static func _arrive() -> void:
	var d := _d()
	d.carts = _alive().size()
	d.state = "held"
	d.first = true
	Commission.ready(QuarryData.QUEST)
	_again(sq([108.2, 37.4]))
	Run.talk_now = {"npc": "thora", "at": Run.time + 1.6}


## Not one cart left: up again, and another day with what there is.
static func retreat() -> void:
	_d().tries += 1
	Save.save()
	_again(sq([92.4, 104.6]))


static func _again(at: Vector2) -> void:
	var world: GameWorld = w.world
	world.enter_zone(QuarryData.ZONE, at)
	Run.banner.t = 0.0


## From the test panel: the mouths open and the quest taken, the three shut, or the barrier already at the pit.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.troubles.rockslide = {"state": "done", "el": "earth", "fit": "good", "at": 0.0, "razed": false}
	Save.d.quarry = {}
	_d().state = "held" if what == "held" else "mouths"
	Save.d.quests[QuarryData.QUEST] = {"state": "done" if what == "held" else "active", "n": 0}
	if what != "mouths": _d().mouths = {"east": "whole", "west": "half", "north": "whole"}
	if what == "held": _d().merge({"carts": 2, "first": true}, true)
	world.enter_zone(QuarryData.ZONE, sq([106.0, 39.6] if what == "held" else [92.4, 104.6]))


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != BurrowData.ZONE and (zone_id != QuarryData.ZONE or not marching()): return {}
	return {"zone": QuarryData.ZONE, "x": 92.4 * QuarryData.T, "y": 104.6 * QuarryData.T, "say": QuarryWords.BACK}


# ---------------------------------------------------------------- each frame

static func now() -> String:
	if state() == "held": return QuarryWords.STEPS.held
	if marching(): return QuarryWords.STEPS.march
	return QuarryWords.STEPS.down if shut() == 3 else T(QuarryWords.STEPS.mouths).format({"n": shut()})


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	_gates(dt)
	_mouths(dt)
	_crack(dt)
	_crane(dt)
	_leaving(dt)
	_jory(dt)
	_lead(dt)
	_fetch(dt)
	if marching(): _march(dt)
	if not on(): return      # (the carts arrived, and everything has been laid again)
	# whoever is seen here stands where their mate stands: names, prompts and marks go with them
	for m in Mates.people():
		if Run.people.has(m.id):
			Run.people[m.id].at = m.position
			Run.people[m.id].to = m.position
		if not marching() and m.mind in ["go", "stay"] and m.holds != "buckets" and not (m.id == "dunstan" and w.lead) and m.position.distance_to(m.home) > 300 and m.position.distance_to(Run.P.position) > 760:
			m.position = m.home
			m.mind = "stay"
			m.to = []
		if m.fear > 0 and m.brave == 0 and not marching() and randf() < dt * .12: m.say(QuarryWords.FEAR[randi() % QuarryWords.FEAR.size()])
		if m.mind == "stay" and m.going.length() < 3 and m.foe == null and m.has_meta("look") and Run.P.position.distance_to(m.position) > 130 and not marching(): m.look = lerp_angle(m.look, m.get_meta("look"), dt * 3)


## Dunstan goes ahead of you up to the barrier, and waits when you lag.
static func _lead(_dt: float) -> void:
	if not w.lead: return
	var m := Mates.by("dunstan")
	if m == null: return
	if m.to.is_empty():
		w.lead = false
		_d().led = true
		m.mind = "stay"
		m.home = sq(QuarryData.POSTS[1].dunstan)
		m.say(QuarryWords.D_HERE, true)
		Save.save()
		return
	m.sp = MateData.WALK * 1.25 if Run.P.position.distance_to(m.position) < QuarryData.LEAD_WAIT else 1.0
static func lead() -> void:
	var m := Mates.by("dunstan")
	w.lead = true
	m.mind = "go"
	m.to = QuarryData.LEAD.map(func(q): return sq(q))
	m.say(QuarryWords.D_COME, true)


## You shut two mouths and nobody had asked: the boy comes to ask why.
static func _fetch(_dt: float) -> void:
	if state() != "" or not _d().fetched: return
	var j := Mates.by("jory")
	if j == null or j.holds == "buckets" or w.fetch < 0: return
	if j.mind == "stay": j.mind = "follow"
	j.brave = maxi(j.brave, 1)      # (he has been told to come, and he comes)
	if j.position.distance_to(Run.P.position) < 100 and Run.talk_now.is_empty():
		w.fetch = -1.0
		Run.talk_now = {"npc": "jory", "at": Run.time + .2}


## Those of the zone who are here as mates (ZoneMarks draws only their names), and those you can't talk to now.
static func mate(id: String) -> Mate: return Mates.by(id) if on() else null
static func absent(id: String, zone: Zone) -> bool:
	if zone == null or zone.id != QuarryData.ZONE or not QuarryData.PEOPLE.has(id): return false
	var m := Mates.by(id)
	return (m == null and id != "dunstan") or (m != null and (marching() or not m.standing() or m.fear > 0 or m.mind in ["go", "work"] or (m.foe != null and m.foe.aggro)))


# ---------------------------------------------------------------- how it looks

static var _tex := {}
static func pic(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load("res://assets/quarry/%s.webp" % n)
	return _tex[n]


func _ready() -> void:
	for spec in [["_over", 5], ["_words", 7]]:
		var n := Node2D.new()
		n.z_index = spec[1]
		n.z_as_relative = false
		n.draw.connect(_draw_over if spec[0] == "_over" else _draw_words)
		if spec[0] == "_words": n.visibility_layer = GameWorld.LABELS
		add_child(n)
		set(spec[0], n)
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_soft.width = 128
	_soft.height = 128


func _process(_dt: float) -> void:
	queue_redraw()
	_over.queue_redraw()
	_words.queue_redraw()


func _seen(p: Vector2, far := 900.0) -> bool: return Run.P != null and Run.P.position.distance_squared_to(p) < far * far


func _draw() -> void:
	if get_parent() != Run.zone or w.is_empty(): return
	var k := QuarryData.T / 64.0
	for id in w.mouths:
		var m: Dictionary = w.mouths[id]
		if not _seen(m.c, 1200): continue
		var how: String = Quarry.mouth(id)
		if how != "":
			var t := pic("mouth-%d-%s" % [m.i, how])
			draw_set_transform(m.c + m.u * QuarryData.T, m.a - PI / 2, Vector2.ONE * k)
			draw_texture(t, -t.get_size() / 2)
			draw_set_transform(Vector2.ZERO)
		# the warmth that comes out of it
		if how != "whole":
			var a := (.30 + .06 * sin(Run.time * 1.7 + m.i) + .03 * sin(Run.time * 5.3)) * (.4 if how == "half" else 1.0)
			var c: Vector2 = m.c + m.u * QuarryData.T * 1.4
			for q in [[260, .5], [130, 1.0]]: draw_texture_rect(_soft, Rect2(c - Vector2.ONE * q[0] / 2, Vector2.ONE * q[0]), false, Color(1, .5, .18, a * q[1]))
	_draw_crack()
	_draw_crane_low()
	for q in w.debris: _draw_debris(q)
	for q in w.units: if _seen(q.c, 1100): _draw_unit(q)
	for q in w.corners: if _seen(q.c, 1100): _piece("corner", q.c, q.out + PI / 4)
	for g in w.gates: if _seen(g.c, 1100): _draw_gate(g)


func _draw_crack() -> void:
	var c: Dictionary = w.crack
	if c.is_empty() or not _seen(c.c, 1200): return
	var m: Dictionary = w.mouths.east
	var how: String = Quarry.mouth("east")
	var t := pic("crack-fallen" if how != "" else "crack-swollen" if c.wet >= 3 or c.fall >= 0 else "crack-dry")
	var shiver: Vector2 = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (1.6 * c.fall if c.fall >= 0 and how == "" else 0.0)
	draw_set_transform(c.c + shiver, m.a - PI / 2, Vector2.ONE * QuarryData.T / 64.0)
	draw_texture(t, -t.get_size() / 2)
	draw_set_transform(Vector2.ZERO)
	if how != "": return
	for i in QuarryData.WEDGES:
		if i >= int(c.wet): continue
		var p := Quarry.wedge(i)
		draw_circle(p, 9, Color(.25, .45, .6, .35))
		draw_circle(p + Vector2(-2, -2), 2.2, Color(.85, .95, 1, .8))


## A piece of the Cartographer's, turned so that its south looks out; with its shadow, cast always the same way.
func _piece(n: String, at: Vector2, out: float, size := Vector2.ONE, shade := Vector2(6, 8)) -> void:
	var t := pic(n)
	var k := QuarryData.T / 64.0
	for pass_ in 2:
		draw_set_transform(at + (shade if pass_ == 0 else Vector2.ZERO), out - PI / 2, size * k)
		draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, .3) if pass_ == 0 else Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func _draw_unit(q: Dictionary) -> void:
	var how := "whole"
	# what a poor journey left: one stretch with its stakes gone, and Dunstan's front door in another
	if Quarry.line() == 2 and Quarry._d().carts == 1 and q.s == 1: how = "damaged"
	if Quarry.line() == 2 and Quarry._d().carts <= 2 and q.s == w.units.size() - 1: return _draw_door(q)
	_piece("barrier-%d-%s-%d" % [maxi(2, q.wide), how, 1 + int(q.s) % (3 if how == "whole" else 1)], q.c, q.out, Vector2(q.k * (.5 if q.wide == 1 else 1.0), 1))


## The door of a house, on its side against two blocks.
func _draw_door(q: Dictionary) -> void:
	var L: float = q.wide * q.k * QuarryData.T
	for s in [-1, 1]:
		var at: Vector2 = q.c + Vector2.from_angle(q.out + PI / 2) * s * (L / 2 - 14)
		draw_set_transform(at, q.out - PI / 2)
		draw_rect(Rect2(-15, -13, 30, 26), Color("#221e1b"))
		draw_rect(Rect2(-13, -11, 26, 22), Color("#a49c8c"))
	draw_set_transform(q.c + Vector2(5, 8), q.out - PI / 2)
	draw_rect(Rect2(-L / 2 + 8, 2, L - 16, 17), Color(0, 0, 0, .3))
	draw_set_transform(q.c, q.out - PI / 2 + .03)
	draw_rect(Rect2(-L / 2 + 8, 1, L - 16, 17), Color("#1d140c"))
	for i in 3: draw_rect(Rect2(-L / 2 + 10, 3 + i * 4.6, L - 20, 4), Color("#8a4a34").lightened(.08 * i))
	for s in [-.6, .55]: draw_rect(Rect2(s * L / 2 - 3, 1, 6, 17), Color("#3a3d44"))
	draw_set_transform(Vector2.ZERO)


func _draw_gate(g: Dictionary) -> void:
	var out: float = (g.n as Vector2).angle()
	_piece("gate-%d-posts" % g.size, g.c, out)
	# the frame turns on its pivot, inward, and lies folded behind the block
	var G: Dictionary = QuarryData.GATES[int(g.size)]
	var t := pic("gate-%d-frame" % g.size)
	var base := Transform2D(out - PI / 2, g.c) * Transform2D(0, Vector2.ONE * QuarryData.T / 64.0, 0, Vector2.ZERO)
	var piv := (Vector2(G.pivot[0], G.pivot[1]) - Vector2(g.size / 2.0, .5)) * 64.0
	var turn := deg_to_rad(170.0) * smoothstep(0.0, 1.0, g.k)
	for pass_ in 2:
		var m := base * Transform2D(0, piv) * Transform2D(turn, Vector2.ZERO) * Transform2D(0, -piv)
		if pass_ == 0: m.origin += Vector2(6, 8)
		draw_set_transform_matrix(m)
		draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, .3) if pass_ == 0 else Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func _draw_debris(q: Dictionary) -> void:
	for i in 7:
		var p: Vector2 = q.p + Vector2.from_angle(i * 2.4 + q.a) * (14 + 9 * i)
		var a: float = q.a + i * 1.9
		if i % 2:
			draw_set_transform(p, a)
			draw_rect(Rect2(-19, -4, 38, 8), Color("#1d140c"))
			draw_rect(Rect2(-17.6, -2.6, 35.2, 5.2), Color("#8a6438"))
		else:
			draw_set_transform(p, a)
			draw_rect(Rect2(-13, -9, 26, 18), Color("#221e1b"))
			draw_rect(Rect2(-11, -7, 22, 14), Color("#a49c8c"))
	draw_set_transform(Vector2.ZERO)


## The shadow of the hanging block on the ground, which says where it would fall; and the block once it has.
func _draw_crane_low() -> void:
	var c: Dictionary = w.crane
	if c.is_empty() or not _seen(c.foot, 1200): return
	if not c.gone:
		var at: Vector2 = c.at if c.drop >= 0 else Quarry.tip()
		var near: bool = at.distance_to(Quarry.mark()) <= QuarryData.CRANE.near * QuarryData.T
		var low := clampf(c.drop / QuarryData.FALLS, 0, 1) if c.drop >= 0 else 0.0
		var s := lerpf(30, 38, low)
		draw_set_transform(at, c.a)
		draw_rect(Rect2(-s, -s * .7, s * 2, s * 1.4), Color(0, 0, 0, .34 + .2 * low + (.08 if near else 0.0)))
		draw_set_transform(Vector2.ZERO)


## The crane itself, over everyone's heads. (A stand-in: the Cartographer is making it.)
func _draw_over() -> void:
	if get_parent() != Run.zone or w.is_empty(): return
	Mates.draw_stones(_over)
	var c: Dictionary = w.crane
	if c.is_empty() or not _seen(c.foot, 1200): return
	var L := _over
	var u := Vector2.from_angle(c.a)
	var n := u.orthogonal()
	var T_ := QuarryData.T
	var foot: Vector2 = c.foot
	var end: Vector2 = foot + u * QuarryData.CRANE.arm * T_
	L.draw_line(foot - u * 50 + Vector2(8, 12), end + Vector2(8, 12), Color(0, 0, 0, .2), 14)
	for z in [[19, "#1d140c"], [14, "#7c5830"], [5, "#a07848"]]: L.draw_line(foot - u * 50, end, Color(z[1]), z[0] * .8)
	for s in [-1, 1]: L.draw_line(foot + n * s * 20, foot + u * 150, Color("#1d140c"), 7)
	for s in [-1, 1]: L.draw_line(foot + n * s * 20, foot + u * 150, Color("#8a6438"), 4)
	# the wheel at its foot, that you turn
	L.draw_circle(foot, 25, Color("#1d140c"))
	L.draw_circle(foot, 22, Color("#8a6438"))
	L.draw_circle(foot, 13, Color("#6b4a28"))
	for i in 6: L.draw_line(foot + Vector2.from_angle(c.a * 6 + i * TAU / 6) * 6, foot + Vector2.from_angle(c.a * 6 + i * TAU / 6) * 33, Color("#1d140c"), 7)
	for i in 6: L.draw_line(foot + Vector2.from_angle(c.a * 6 + i * TAU / 6) * 6, foot + Vector2.from_angle(c.a * 6 + i * TAU / 6) * 32, Color("#a07848"), 4)
	L.draw_circle(foot, 7, Color("#3a3d44"))
	var lv := Quarry.lever()
	L.draw_circle(lv, 9, Color("#1d140c"))
	L.draw_circle(lv, 7, Color("#5b5f68"))
	L.draw_line(lv, lv + (Vector2(20, -14) if c.gone or c.drop >= 0 else Vector2(-20, -14)), Color("#1d140c"), 7)
	L.draw_line(lv, lv + (Vector2(20, -14) if c.gone or c.drop >= 0 else Vector2(-20, -14)), Color("#a8adb5"), 4)
	L.draw_circle(end, 8, Color("#3a3d44"))
	if c.gone: return
	var at: Vector2 = c.at if c.drop >= 0 else end
	var fall := clampf(c.drop / QuarryData.FALLS, 0, 1) if c.drop >= 0 else 0.0
	var k := 1.12 - .3 * fall * fall
	L.draw_set_transform(at, c.a, Vector2.ONE * k)
	L.draw_rect(Rect2(-36, -26, 72, 52), Color("#221e1b"))
	L.draw_rect(Rect2(-33, -23, 66, 46), Color("#8d8676"))
	L.draw_rect(Rect2(-28, -18, 56, 36), Color("#aaa290"))
	if c.drop < 0:
		for s in [-1, 1]: L.draw_line(Vector2(s * 30, -26), Vector2(s * 30, 26), Color("#3b2c1a"), 5)
		for s in [-1, 1]: L.draw_line(Vector2(s * 30, 0), Vector2.ZERO, Color("#c0a068"), 3)
		L.draw_circle(Vector2.ZERO, 6, Color("#3a3d44"))
	L.draw_set_transform(Vector2.ZERO)


static func draw_cart(m: Mate) -> void:
	if m.mind == "gone" or m.hp <= 0: return
	var t := pic("cart-stakes" if m.id == "cart1" else "cart-loaded")
	m.draw_set_transform(Vector2(6, 9), m.look + PI / 2, Vector2.ONE * QuarryData.T / 64.0)
	m.draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, .28))
	var hurt := Run.time - m.hurt_at < .15
	m.draw_set_transform(Vector2.ZERO, m.look + PI / 2, Vector2.ONE * QuarryData.T / 64.0)
	m.draw_texture(t, -t.get_size() / 2, Color(1.4, 1.2, 1.1) if hurt else Color.WHITE)
	m.draw_set_transform(Vector2.ZERO)


func _draw_words() -> void:
	if get_parent() != Run.zone or w.is_empty() or Run.quiet or Run.P == null: return
	if Run.talk_to == "quarry:in": Look.wtext(_words, Look.BODY, 14, tr(BurrowData.WORDS["in"]).format({"key": Controls.prompt("interact")}), Quarry.outside() + Vector2(0, -46), Color("#ffd76a"))
	if Run.talk_to == "quarry:lever": Look.wtext(_words, Look.BODY, 14, tr(QuarryWords.LEVER).format({"key": Controls.prompt("interact")}), Quarry.lever() + Vector2(0, -34), Color("#ffd76a"))

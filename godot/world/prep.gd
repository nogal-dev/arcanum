class_name Prep
extends Object
## What has to be ready in La Calma before the storm (v0.146, docs/zona-stormcrag-misiones.md §6; places in StormData): five nets hauled
## up between the rocks while it isn't blowing, four roofs and three bridges tied taut, and the old cave under the wall of names opened
## and emptied. The young bird tries the nets with her wings; the next gust, or your own wind, tries the knots.
## What is done is kept in Save.d.storm: nets (0 on the ground, 1 up, 2 tried), ties (each knot: 0 undone, 1 taut, 2 slack, 3 tried and
## good), heap (how much of the stones is gone), cave (0 shut, 1 open, 2 empty).

## {world, zone, nets: [{k, brace}], do: {kind, i, j, k, from}, bird: {at, h, face, i, t}, ...}; {} when there is no work to do here.
static var w := {}


static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * StormData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func _d() -> Dictionary: return Storm._d()
static func below() -> bool: return Run.zone != null and Run.zone.id == StormData.CAVE


static func nets() -> int: return _d().nets.count(2)
static func tied(i: int) -> bool: return _d().ties[i * 2] == 3 and _d().ties[i * 2 + 1] == 3
static func ties() -> int: return range(7).filter(func(i): return tied(i)).size()
static func ready() -> bool: return nets() == 5 and ties() == 7 and _d().cave == 2
static func _check() -> void:
	if not ready() or _d().get("all", false): return
	_d().all = true
	Run.toast(T(StormWords.ALL_READY), Color("#ffd76a"))
	Sound.play("learn")
	Save.save()


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id == StormData.CAVE:
		w = {"world": world, "zone": zone, "in": true, "do": {}}
		return StormArt.lay(zone)
	if Storm.state() != "work" or Storm.taken(zone.id): return
	if zone.id != StormData.ZONE: return
	w = {"world": world, "zone": zone, "nets": [], "do": {}, "bird": {}, "was": "", "blew": -9.0, "bark": 0.0, "n": 0, "pop": [], "crew": 0.0}
	for i in 5:
		w.nets.append({"k": 1.0 if _d().nets[i] > 0 else 0.0, "brace": false, "swell": 0.0, "t": 0.0, "e": null})
		if _d().nets[i] == 0: w.nets[i].e = Spire._stand_in(world, sq(StormData.NETS[i].a), .8, "prep-net%d" % i)
	for i in 7: if not tied(i): Spire._stand_in(world, (sq(StormData.TIES[i].at[0]) + sq(StormData.TIES[i].at[1])) / 2, 1.4, "prep-tie%d" % i)
	if _d().cave == 0: Spire._stand_in(world, sq(StormData.HEAP), .8, "prep-heap")
	for id in ["ansgar", "brill", "tove"]:
		if nets() == 5: break
		var n := Quests._npc(id)
		var m := Mates.add(world, Mate.make(id, Vector2(n.x, n.y), Mate.pic(id, ""), 4))
		m.busy = true
		m.brave = 1
		m.prized = true
static func mate(id: String) -> Mate: return Mates.by(id) if on() and not w.has("in") else null


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Run.fight > 0 or Grip.busy() or not w.do.is_empty(): return ""
	if w.has("in"):
		if p.distance_to(sq(StormData.CAPES) + Vector2(80, 60)) < 130: return "prep:capes"
		if p.y > sq(StormData.CAVE_IN).y - 10: return ""
		for q in StormData.BENCHES: if p.distance_to(sq(q)) < 80: return "prep:bench"
		return ""
	var best := [StormData.NEAR, ""]
	for i in 5: if _d().nets[i] == 0:
		for k in ["a", "b"]:
			var x := p.distance_to(sq(StormData.NETS[i][k]))
			if x < best[0]: best = [x, "prep:net:%d" % i]
	for i in 7: for j in 2: if _d().ties[i * 2 + j] == 0:
		var x := p.distance_to(sq(StormData.TIES[i].at[j]))
		if x < best[0]: best = [x, "prep:tie:%d:%d" % [i, j]]
	if _d().cave == 0 and p.distance_to(sq(StormData.HEAP)) < 84: return "prep:heap"
	return best[1]


static func prompt(what: String) -> String:
	match what.get_slice(":", 1):
		"net": return StormWords.P_PULL
		"tie": return StormWords.P_TIE
		"heap": return StormWords.P_DIG
	return StormWords.P_LOOK


static func use(what: String) -> void:
	if not on(): return
	match what.get_slice(":", 1):
		"capes": Storm.say(StormWords.CAPES)
		"bench": Storm.say(StormWords.CAVE_ROOM)
		var kind: w.do = {"kind": kind, "i": int(what.get_slice(":", 2)), "j": int(what.get_slice(":", 3)), "k": 0.0, "from": Run.P.position, "clack": 0.0}


static func holding() -> bool: return Input.is_action_pressed("interact") or w.world.test_input.get("hold", false)


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	if w.has("in"):
		if _d().cave == 1 and Run.time - float(w.get("since", Run.time)) > 1.5 and not Run.E.any(func(e): return e.hp > 0 and e.trouble == ""):
			_d().cave = 2
			Run.toast(T(StormWords.CLEAN), Color("#cfe8b0"))
			_check()
			Save.save()
		if not w.has("since"): w.since = Run.time
		return
	_does(dt)
	_wind(dt)
	_bird(dt)
	_crew(dt)


static func _does(dt: float) -> void:
	var q: Dictionary = w.do
	var net: Dictionary = w.nets[q.i] if q.get("kind", "") == "net" else {}
	for i in 5: if _d().nets[i] == 0 and not is_same(w.nets[i], net): w.nets[i].k = maxf(0, w.nets[i].k - dt * .35)
	if q.is_empty(): return
	var P := Run.P
	if not holding() or P.hp <= 0 or Run.fight > 0:
		if q.kind == "tie": _lets_go(q)
		w.do = {}
		return
	P.kx = 0
	P.ky = 0
	P.position = q.from
	q.clack -= dt
	if q.clack <= 0:
		q.clack = .85 if q.kind != "tie" else .32
		Sound.play("hit_earth" if q.kind == "heap" else "creak", P.position, -6, .8 + .7 * q.k)
	match q.kind:
		"net":
			var far := sq(StormData.NETS[q.i].b if P.position.distance_to(sq(StormData.NETS[q.i].a)) < P.position.distance_to(sq(StormData.NETS[q.i].b)) else StormData.NETS[q.i].a)
			var helped := Mates.near(far, 110).size() > 0
			net.k += dt / (StormData.PULLS if helped else StormData.ALONE)
			q.k = net.k
			if net.k < 1: return
			net.k = 1.0
			_up(q.i)
			w.do = {}
		"tie":
			q.k += dt / StormData.TIGHTENS
			if q.k < 1: return
			Run.txt(P.x, P.y - 40, T(StormWords.T_SLIPS), "#ffb09a", true)
			Sound.play("dash", P.position, -6, .6)
			w.do = {}
		"heap":
			_dig(dt / StormData.DIGS)
			if _d().cave > 0: w.do = {}


static func _up(i: int) -> void:
	_d().nets[i] = 1
	w.nets[i].t = 0.0
	Run.toast(T(StormWords.N_UP), Color("#e8dcc0"))
	Sound.play("hit_steel", sq(StormData.NETS[i].a), -4, .7)
	if w.nets[i].e != null:
		Run.E.erase(w.nets[i].e)
		w.nets[i].e.queue_free()
		w.nets[i].e = null
	Save.save()


static func _lets_go(q: Dictionary) -> void:
	if q.k < .12: return
	var well: bool = q.k >= StormData.TAUT[0] and q.k <= StormData.TAUT[1]
	_d().ties[q.i * 2 + q.j] = 1 if well else 2
	Sound.play("latch", Run.P.position, -4, 1.1 if well else .8)
	Save.save()


## How taut a rope looks: 0 undone, 1 as it should be, for whoever draws it.
static func taut(i: int, j: int) -> float:
	if on() and w.do.get("kind", "") == "tie" and w.do.i == i and w.do.j == j: return w.do.k / .7
	return [0.0, 1.0, .55, 1.0][_d().ties[i * 2 + j]]


# ---------------------------------------------------------------- the wind tries it all

static func _wind(dt: float) -> void:
	var blows := false
	for i in 5:
		var n: Dictionary = w.nets[i]
		var a := (sq(StormData.NETS[i].a) + sq(StormData.NETS[i].b)) / 2
		var g: Array = Peaks.gust(a)
		n.swell = lerpf(n.swell, 1.0 if g[0] == "blow" or n.get("beat", 0.0) > 0 else 0.0, 1 - exp(-7 * dt))
		n.beat = maxf(0, n.get("beat", 0.0) - dt)
		if g[0] == "blow": blows = true
		if _d().nets[i] == 0 and g[0] == "blow" and n.k > .04 and not n.brace:
			n.k = 0.0
			if w.do.get("kind", "") == "net" and w.do.i == i: w.do = {}
			Run.toast(T(StormWords.N_FALLS), Color("#ffb09a"))
			Sound.play("fall", a, 0, .8)
			_bark(StormWords.A_FELL)
		if _d().nets[i] == 1:
			n.t += dt
			if g[0] == "blow" and g[1] > .6: _proves(i)
	for i in 7:
		var p := (sq(StormData.TIES[i].at[0]) + sq(StormData.TIES[i].at[1])) / 2
		var g: Array = Peaks.gust(p)
		if g[0] == "blow" and g[1] > .5: _tries(i)
	if blows and w.was == "": _bark(StormWords.A_NET)
	w.was = "blow" if blows else ""


static func _proves(i: int) -> void:
	if _d().nets[i] != 1: return
	_d().nets[i] = 2
	Run.toast(T(StormWords.N_HOLDS), Color("#cfe8b0"))
	Sound.play("creak", sq(StormData.NETS[i].a), 0, .7)
	_bark(StormWords.A_GOOD)
	_check()
	Save.save()


## Both ends tied, and it blows: what was badly done comes undone.
static func _tries(i: int) -> void:
	var t: Array = _d().ties
	var p := (sq(StormData.TIES[i].at[0]) + sq(StormData.TIES[i].at[1])) / 2
	var bad := false
	var good := false
	for j in 2:
		if w.do.get("kind", "") == "tie" and w.do.i == i and w.do.j == j: continue
		if t[i * 2 + j] == 2:
			t[i * 2 + j] = 0
			bad = true
		elif t[i * 2 + j] == 1:
			t[i * 2 + j] = 3
			good = true
	if not bad and not good: return
	Run.txt(p.x, p.y - 30, T(StormWords.T_DANCES if bad else StormWords.T_HOLDS), "#ffb09a" if bad else "#cfe8b0", true, 2.6)
	Sound.play("creak", p, -2, 1.3 if bad else .8)
	if tied(i): _check()
	Save.save()


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("prep-")
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or Run.time - float(e.get_meta("at", -9.0)) < .25: return
	e.set_meta("at", Run.time)
	if e.trouble == "prep-heap":
		if not el in StormData.DIG_BY:
			if Run.time - float(w.get("not_at", -9.0)) > 6:
				w.not_at = Run.time
				Run.txt(e.x, e.y - 40, T(StormWords.NOT_STONE), "#c9b9a4", true)
			return
		Run.ring(e.x, e.y, 60, Color(MagicData.ELEMENTS[el].c), .4)
		return _dig(StormData.BY_MAGIC * (.3 if form in SpireData.HELD_FORMS else 1.0))
	var i := int(e.trouble.right(1))
	if e.trouble.begins_with("prep-net"):
		if not el in StormData.BRACES or w.nets[i].brace: return
		w.nets[i].brace = true
		w.nets[i].by = el
		Run.ring(e.x, e.y, 60, Color(MagicData.ELEMENTS[el].c), .4)
		Run.toast(T(StormWords.N_BRACED), Color("#cfe8b0"))
	elif el == "wind": _tries(i)


static func _dig(by: float) -> void:
	if _d().cave > 0: return
	_d().heap = minf(1, float(_d().heap) + by)
	if _d().heap < 1: return
	_d().cave = 1
	for e in Run.E.duplicate(): if e.trouble == "prep-heap":
		Run.E.erase(e)
		e.queue_free()
	Run.shake = maxf(Run.shake, .25)
	Sound.play("hit_earth", sq(StormData.HEAP), 3, .6)
	Storm.say(StormWords.DUG)
	Save.save()


# ---------------------------------------------------------------- the young one, and those who pull at the other end

## She goes to a net that is up and beats her wings at it.
static func _bird(dt: float) -> void:
	var b: Dictionary = w.bird
	if b.is_empty():
		if not Chick.friend() or Save.d.chick.get("wary", false): return
		for i in 5: if _d().nets[i] == 1 and w.nets[i].t > 1.0:
			var mid := (sq(StormData.NETS[i].a) + sq(StormData.NETS[i].b)) / 2
			w.bird = {"i": i, "t": 0.0, "to": mid + Vector2(0, -130), "at": mid + Vector2(-900, -700), "from": mid + Vector2(-900, -700), "h": 1.0, "face": .7}
			Sound.play("gust", mid, -6, 1.9)
			return
		return
	b.t += dt
	var was: Vector2 = b.at
	if b.t < 1.6: b.at = b.from.lerp(b.to, smoothstep(0, 1, b.t / 1.6))
	elif b.t < StormData.PROVES:
		if not b.has("beat"):
			b.beat = true
			w.nets[b.i].beat = 1.0
			Sound.play("gust", b.to, 0, 1.5)
		b.face = lerp_angle(b.face, PI / 2, 1 - exp(-9 * dt))
		if b.t > 2.4: _proves(b.i)
		return
	else: b.at += Vector2(260, -420) * dt
	if b.at != was: b.face = (b.at - was).angle()
	if b.t > 5.5: w.bird = {}
## (GameWorld) Both hands on something: no magic meanwhile.
static func hands() -> bool: return on() and not w.do.is_empty()
## (Calma) The hammock it has been isn't there while it is a windbreak.
static func hoisted(hammock: int) -> bool:
	if not Storm.state() in ["work", "night"]: return false
	for i in 5: if StormData.NETS[i].was == hammock: return _d().nets[i] > 0 or on() and not w.has("in") and w.nets[i].k > .04
	return false
static func has_bird() -> bool: return on() and not w.has("in") and not w.bird.is_empty()


## They go where you are working: to the other post of the net you are nearest.
static func _crew(dt: float) -> void:
	w.bark = maxf(0, w.bark - dt)
	w.crew -= dt
	var P := Run.P.position
	var men := ["ansgar", "brill", "tove"].map(func(id): return Mates.by(id)).filter(func(m): return m != null)
	for m: Mate in men:
		Run.people[m.id].at = m.position
		if m.mind == "stay" and m.has_meta("post"):
			var at: Vector2 = m.get_meta("post")
			m.look = lerp_angle(m.look, at.angle_to_point(sq(StormData.NETS[m.get_meta("net")].a if at.distance_to(sq(StormData.NETS[m.get_meta("net")].b)) < 90 else StormData.NETS[m.get_meta("net")].b)), .1)
			m.still_as = "push%d" % (1 + int(Run.time * 2.4) % 3) if w.do.get("kind", "") == "net" and w.do.i == m.get_meta("net") else ""
		else: m.still_as = ""
	if w.crew > 0: return
	w.crew = .5
	var best := [16.0 * StormData.T, -1, ""]
	for i in 5: if _d().nets[i] == 0:
		for k in ["a", "b"]:
			var x := P.distance_to(sq(StormData.NETS[i][k]))
			if x < best[0]: best = [x, i, "b" if k == "a" else "a"]
	if best[1] < 0: return
	var post := sq(StormData.NETS[best[1]][best[2]])
	for j in men.size():
		var m: Mate = men[j]
		var at := Isles.firm(w.zone, post) if w.zone.bad_step(post, 12) else post
		at += Vector2([0, -26, 24][j], [30, 40, 44][j])
		if w.zone.bad_step(at, 12): at = post + Vector2([0, -30, 30][j], 12)
		if m.has_meta("net") and m.get_meta("net") == best[1] and m.get_meta("post").distance_to(at) < 8: continue
		var way := Isles.way(w.zone, m.position, at)
		if way.is_empty(): continue
		m.set_meta("net", best[1])
		m.set_meta("post", at)
		m.home = at
		m.sp = MateData.RUN
		m.to = way
		m.mind = "go"


static func _bark(list: Array) -> void:
	if w.bark > 0: return
	var men := ["ansgar", "brill", "tove"].map(func(id): return Mates.by(id)).filter(func(m): return m != null and m.position.distance_to(Run.P.position) < 900)
	if men.is_empty(): return
	w.bark = 6.0
	men[w.n % men.size()].say(list[w.n % list.size()])
	w.n += 1

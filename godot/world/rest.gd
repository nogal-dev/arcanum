class_name Rest
## Resting by a fire (v0.197, docs/conjurar-en-el-mundo.md section 8): lighting a campfire sits you down. You don't walk or cast; you heal while
## the world goes on, and choose what to do (ui/rest_view.gd). Get up and the fire goes out, the wall comes down, and only ash is left. With earth
## the wall is a real one: nothing on foot, nor what it throws, gets in, and you go on healing. Numbers and texts in HearthData; the state is
## Hearth.camp; its drawing, HearthArt.

## What is left where you rested: {zone, p, age: since you got up, s: how long it had burnt, wall: the pieces, as they come down, g: how tall it was, els, water, wt}.
static var ash := {}
## After you get up (or are made to) you stay where you are until you let go of the stick, or for this long; and your dash, until you let go of it.
static var _held := 0.0
static var _dash := false
static var _clack := -9.0

static func T(s: String) -> String: return TranslationServer.translate(s)


static func on() -> bool: return not Hearth.camp.is_empty()


static func fresh() -> void:
	ash = {}
	_held = 0.0


static func lay(zone: Zone) -> void:
	_held = 0.0
	# (only the last fire you lit under the sky leaves its mark for good: the lighthouse glass takes you to it)
	var f: Dictionary = Artifacts._d().get("fire", {})
	ash = {"zone": zone.id, "p": Vector2(f.x, f.y), "age": 99.0, "s": 9.0, "wall": [], "g": 0.0, "els": [], "water": {}, "wt": 0.0} if f.get("zone", "") == zone.id else {}


# ---------------------------------------------------------------- down, and up

## What a fire of yours is made with, besides fire: the base elements you have.
static func parts() -> Array: return ["earth", "water", "wind"].filter(func(e): return Rules.unlocked(e))


## A fire, and you beside it. own: one you have conjured (a travellers' one gives warmth, and nothing that is yours).
static func sit(p: Vector2, own := true) -> void:
	var P := Run.P
	var u := p.direction_to(P.position) if p.distance_to(P.position) > 4 else Vector2.DOWN
	var seat := p + u * HearthData.SEAT
	if Run.zone.bad_step(seat, P.r): seat = P.position
	var els := parts() if own else []
	var wall := _pieces(p, (seat - p).angle()) if els.has("earth") else []
	Hearth.camp = {"p": p, "age": 0.0, "rest": 0.0, "els": els, "own": own, "seat": seat, "from": P.position, "wall": wall, "up": 0.0, "wt": 0.0, "warned": false, "foe": null,
		"water": _water(p, (seat - p).angle(), wall) if els.has("water") else {}, "on_ash": not ash.is_empty() and ash.zone == Run.zone.id and ash.p == p}
	ash = {}
	Grip.let_go()
	for i in 4: Spells.release(i)
	if own: Artifacts.remember(p)


## hit: a blow did it.
static func rise(hit := false) -> void:
	if not on(): return
	var C: Dictionary = Hearth.camp
	Hearth._leave()
	if C.own: ash = {"zone": Run.zone.id, "p": C.p, "age": 0.0, "s": C.age, "wall": C.wall, "g": C.up, "els": C.els, "water": C.water, "wt": C.wt}
	Hearth.camp = {}
	_held = HearthData.HELD
	_dash = true
	Run.eat_click = true
	for i in 4: if Input.is_action_pressed("cast_%d" % (i + 1)): Run.eat_slots[i] = true
	Sound.play("fizzle", C.p, -6)
	if not C.wall.is_empty(): Sound.play("hit_earth", C.p, -6, .8)
	if not hit: Save.save()


## (GameWorld) What you may do with the stick this frame.
static func walks(mv: Vector2, dt: float) -> Vector2:
	if on(): return Vector2.ZERO
	if _held <= 0: return mv
	_held -= dt
	if mv.length() < .2: _held = 0.0
	return Vector2.ZERO


static func dashes(down: bool) -> bool:
	if on(): return false
	if _dash and down: return false
	_dash = false
	return down


## A fire to sit by: your own ash, or a travellers' field's. "rest:ash", "rest:field" or "".
static func near(p: Vector2) -> String:
	if on(): return ""
	if not ash.is_empty() and ash.age > 1 and p.distance_to(ash.p) < DaytimeData.NEAR: return "rest:ash"
	var f: Dictionary = Run.zone.map.get("field", {})
	if f.has("fire") and p.distance_to(Vector2(f.fire[0], f.fire[1])) < DaytimeData.NEAR + 20: return "rest:field"
	return ""


static func use(what: String) -> void:
	if Run.fight > 0: return Run.toast(T(HearthData.HUNTED), Color("#ff9a7a"))
	if what == "rest:ash": return Hearth.conjure({"do": "campfire", "p": ash.p})
	var f: Dictionary = Run.zone.map.field
	sit(Vector2(f.fire[0], f.fire[1]), false)
	Sound.play("hit_fire", Hearth.camp.p, -8)


# ---------------------------------------------------------------- every frame

static func update(dt: float) -> void:
	if not ash.is_empty(): ash.age += dt
	if not on(): return
	var C: Dictionary = Hearth.camp
	var P := Run.P
	C.age += dt
	# (the water came up, the reeds burn, you are somewhere else: nobody rests there)
	if Tide.deep(Run.zone, C.p) or Reeds.burning(P.position) or P.position.distance_to(C.seat) > 130 or not P.hop.is_empty() or not P.drop.is_empty(): return rise()
	P.position = C.from.lerp(C.seat, smoothstep(0, 1, minf(1, C.age / .35)))
	P.kx = 0
	P.ky = 0
	P.slide = Vector2.ZERO
	P.thrust = Vector2.ZERO
	P.velocity = Vector2.ZERO
	# the wall waits a moment for whoever comes with you
	if not C.wall.is_empty() and (C.up > 0 or C.age > HearthData.WALL_WAITS or C.age > .5 and mates().all(func(m): return m.position.distance_to(C.p) < HearthData.RING - 30)):
		if C.up <= 0:
			for m: Mate in mates():
				if m.position.distance_to(C.p) < HearthData.RING - 30: continue
				m.position = _seat(m)
				if m.hire != "": m.alpha = 0.0
		var was: float = C.up
		C.up = minf(1, C.up + dt / HearthData.WALL_UP)
		C.wt += dt
		for w in C.wall:
			if was <= w.at and C.up > w.at: Sound.play("hit_earth", w.p, -10, randf_range(.7, .9))
	if walled():
		_keep_out()
		for t in Run.TE: _cut(t, dt)
	# somebody has seen you
	var hunted := Run.fight > 0
	if not hunted:
		C.warned = false
		C.foe = null
	elif not C.warned:
		C.warned = true
		C.foe = _foe()
		if not walled(): Sound.play("gust_warn", null, -2, 1.5)
	if hunted and not walled(): return
	warm(dt, dt)
	for m: Mate in mates(): if m.sits >= 1: m.hp = minf(m.max, m.hp + m.max * HearthData.CAMP_HP * _quick() * dt)


static func _quick() -> float:
	var els: Array = Hearth.camp.els
	return (HearthData.CAMP_EARTH if els.has("earth") else 1.0) * (HearthData.CAMP_WIND if els.has("wind") else 1.0)


## What that long by the fire gives you; rest: how much of it counts toward its gifts.
static func warm(secs: float, rest: float) -> void:
	var P := Run.P
	var C: Dictionary = Hearth.camp
	C.rest += rest
	P.hp = minf(P.max, P.hp + P.max * (HearthData.CAMP_HP * _quick() + (HearthData.CAMP_WATER if C.els.has("water") else 0.0)) * secs)
	P.mana = minf(P.max_mana, P.mana + P.max_mana * HearthData.CAMP_MANA * _quick() * secs)
	if C.els.has("water"): for s in P.st: P.st[s] = 0.0


static func _foe() -> Enemy:
	var best: Enemy = null
	for e: Enemy in Run.E:
		if e.hp > 0 and e.aggro and e.trouble == "" and (best == null or e.position.distance_to(Run.P.position) < best.position.distance_to(Run.P.position)): best = e
	return best


## Which way you look: at the fire, or at whoever is coming.
static func facing() -> Variant:
	if not on(): return null
	var C: Dictionary = Hearth.camp
	var to: Vector2 = C.p
	if C.warned and is_instance_valid(C.foe) and C.foe.hp > 0: to = C.foe.position
	return (to - Run.P.position).angle()


# ---------------------------------------------------------------- the wall

## Its pieces, those that fit, from the one farthest from your seat round: {i, p, a, at: when it comes up (0 to 1)}.
static func _pieces(c: Vector2, seat: float) -> Array:
	var out := []
	var n := HearthData.WALL_N
	var lv := Heights.level(Run.zone, c)
	for i in n:
		var a := seat + PI + TAU * i / n
		var p := c + Vector2.from_angle(a) * (HearthData.RING - HearthData.WALL_R)
		if Run.zone.bad_step(p, HearthData.WALL_R * .6) or absf(Heights.level(Run.zone, p) - lv) > .2 or Tide.deep(Run.zone, p): continue
		out.append({"i": i, "p": p, "a": a, "at": HearthArt.LAG * HearthArt.lag(i, n) / HearthArt.rise_secs()})
	return out


## Where the water comes up (the owner's idea): out of a joint of the wall, to one side of whoever sits; with no wall there, from the ground.
static func _water(c: Vector2, seat: float, wall: Array) -> Dictionary:
	var n := HearthData.WALL_N
	var has := func(i: int) -> bool: return wall.any(func(w): return w.i == posmod(i, n))
	var first := {}
	for i in [2, 12, 1, 13, 3, 11]:
		var a: float = seat + PI + TAU * (i + .5) / n
		if has.call(i) and has.call(i + 1): return {"as": "fountain", "a": a}
		if has.call(i) or has.call(i + 1): continue
		var spot := {"as": "spring", "a": a}
		if first.is_empty(): first = spot
		if not Run.zone.bad_step(c + Vector2.from_angle(a) * HearthArt.SPRING * HearthArt.S, 18): return spot
	return first


static func walled() -> bool: return on() and not Hearth.camp.wall.is_empty() and Hearth.camp.up > .5


static func _keep_out() -> void:
	var p: Vector2 = Hearth.camp.p
	for e in Run.E:
		if e.trouble != "" or Spire.flyer(e): continue
		var d: Vector2 = e.position - p
		var least: float = HearthData.RING + e.r
		if d.length() < least: e.position = p + (d.normalized() if d.length() > 1 else Vector2.DOWN) * least


## A line drawn at you ends at the wall, its warning too.
static func _cut(t: Dictionary, dt: float) -> void:
	if t.kind != "line" or not stops(t): return
	var c: Vector2 = Hearth.camp.p
	var a := Vector2(t.x, t.y)
	var u := a.direction_to(Vector2(t.x2, t.y2))
	var k := Geometry2D.segment_intersects_circle(a, Vector2(t.x2, t.y2), c, HearthData.RING)
	if k < 0 or k >= 1 or a.distance_to(c) < HearthData.RING:
		if t.has("walled") and t.t <= dt: knock(t)
		return
	var b := a + (Vector2(t.x2, t.y2) - a) * k + u * 3
	t.x2 = b.x
	t.y2 = b.y
	t.walled = true
	if t.t <= dt: knock(t)


## Does the wall stop this (a blow, a bolt, a wave)? Not what flies over it, nor what nobody throws: a rock that falls, falls.
static func stops(from: Dictionary) -> bool:
	if not walled() or from.get("hazard", false): return false
	var by = from.get("by", from.get("owner"))
	if is_instance_valid(by) and by is Enemy: return not Spire.flyer(by)
	var who: String = from.get("who", "")
	return who != "" and not SpireData.FLYERS.has(who)


## A bolt or a wave at the wall: it ends there.
static func meets(p: Dictionary) -> bool:
	if not stops(p) or Vector2(p.x, p.y).distance_to(Hearth.camp.p) > HearthData.RING + p.get("r", 10.0): return false
	knock(p)
	return true


static func knock(from: Dictionary) -> void:
	if Run.time - _clack < .08: return
	_clack = Run.time
	var c: Vector2 = Hearth.camp.p
	var q := c + c.direction_to(Vector2(from.get("x", c.x), from.get("y", c.y + 1))) * HearthData.RING
	Run.ring(q.x, q.y, 16, Color("#c8b89a"), .25)
	Sound.play("hit_earth", q, -7, randf_range(.9, 1.1))


## (Combat) A blow got to you.
static func struck() -> void: if on(): rise(true)


# ---------------------------------------------------------------- whoever comes with you

static func mates() -> Array: return Mates.list.filter(func(m): return m.mind == "follow" and m.standing())


static func _seat(m: Mate) -> Vector2:
	var C: Dictionary = Hearth.camp
	var i := mates().find(m)
	var a: float = (C.seat - C.p).angle() + 1.35 * (1 + i / 2) * (1 if i % 2 == 0 else -1)
	return C.p + Vector2.from_angle(a) * (HearthData.SEAT + 4)


## They come to the fire and sit; if somebody comes and there is no wall, up they get. True while they are at it.
static func sits(m: Mate, dt: float, zone: Zone) -> bool:
	if not on() or m.mind != "follow" or Run.fight > 0 and Hearth.camp.wall.is_empty():
		m.sits = maxf(0, m.sits - dt * 5)
		return false
	var d := _seat(m) - m.position
	m.foe = null
	if d.length() > 9:
		m.sits = maxf(0, m.sits - dt * 5)
		var v := minf(MateData.RUN, 60 + d.length() * 4)
		var way := Creatures.steer(m, d.normalized(), zone) if d.length() > 60 else d.normalized()
		m.look = lerp_angle(m.look, way.angle(), minf(1, dt * 9))
		m.move(dt, way * v, zone)
		return true
	m.look = lerp_angle(m.look, (Hearth.camp.p - m.position).angle(), minf(1, dt * 6))
	m.sits = minf(1, m.sits + dt * 3)
	m.move(dt, Vector2.ZERO, zone)
	return true


# ---------------------------------------------------------------- drawing

static func draw(ci: CanvasItem) -> void:
	if not ash.is_empty() and ash.zone == Run.zone.id: _all(ci, ash, ash.s, ash.age, ash.g)
	if on():
		var C: Dictionary = Hearth.camp
		# (lit again on its own ash)
		if C.on_ash: HearthArt.strip(ci, "camp-end", 99.0, C.p, 0.0, 1.0, Color(1, 1, 1, 1 - HearthArt.seg(C.age, .3, .9)))
		_all(ci, C, C.age, -1.0, C.up)


## All of it, as the drawings order it: the wall, the water, the fire, and the breeze over them.
static func _all(ci: CanvasItem, c: Dictionary, s: float, gone: float, up: float) -> void:
	var wind: bool = c.els.has("wind")
	var ready := HearthArt.seg(c.rest, HearthData.REST - .8, HearthData.REST) if gone < 0 and Hearth.ready() else 0.0
	var out: Dictionary = c.water
	var fount: bool = out.get("as", "") == "fountain"
	if gone < 1: HearthArt.wall(ci, c.p, c.wall, up, gone, ready, out.a if fount else null)
	if gone < 1.5: HearthArt.water(ci, c.p, out, c.wt - .3 if fount else s - .7, gone, wind, ready)
	HearthArt.camp(ci, c.p, s, gone, wind, c.get("own", true))
	if wind: HearthArt.breeze(ci, c.p, s - 1.3, gone, ready)

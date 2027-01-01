class_name Rest
## Resting by a fire (v0.197, docs/conjurar-en-el-mundo.md section 8): lighting a campfire sits you down. You don't walk or cast; you heal while
## the world goes on, and choose what to do (ui/rest_view.gd). Get up and the fire goes out, the wall comes down, and only ash is left. With earth
## the wall is a real one: nothing on foot, nor what it throws, gets in, and you go on healing. Numbers and texts in HearthData; the state is
## Hearth.camp; stand-in drawing (it is being drawn).

## What is left where you rested: {zone, p, age: since you got up, wall: the pieces, as they come down, g: how tall it was}.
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
	ash = {"zone": zone.id, "p": Vector2(f.x, f.y), "age": 99.0, "wall": [], "g": 0.0} if f.get("zone", "") == zone.id else {}


# ---------------------------------------------------------------- down, and up

## A fire, and you beside it. own: one you have conjured (a travellers' one gives warmth, and nothing that is yours).
static func sit(p: Vector2, own := true) -> void:
	var P := Run.P
	var u := p.direction_to(P.position) if p.distance_to(P.position) > 4 else Vector2.DOWN
	var seat := p + u * HearthData.SEAT
	if Run.zone.bad_step(seat, P.r): seat = P.position
	var els := ["earth", "water", "wind"].filter(func(e): return Rules.unlocked(e)) if own else []
	Hearth.camp = {"p": p, "age": 0.0, "rest": 0.0, "els": els, "own": own, "seat": seat, "from": P.position, "wall": _pieces(p) if els.has("earth") else [], "up": 0.0, "warned": false, "foe": null}
	ash = {}
	Grip.let_go()
	for i in 4: Spells.release(i)
	if own: Artifacts.remember(p)


## hit: a blow did it.
static func rise(hit := false) -> void:
	if not on(): return
	var C: Dictionary = Hearth.camp
	Hearth._leave()
	if C.own: ash = {"zone": Run.zone.id, "p": C.p, "age": 0.0, "wall": C.wall, "g": C.up, "els": C.els}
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
	if not C.wall.is_empty() and (C.up > 0 or C.age > HearthData.WALL_WAITS or C.age > .3 and mates().all(func(m): return m.position.distance_to(C.p) < HearthData.RING - 30)):
		if C.up <= 0:
			for m: Mate in mates():
				if m.position.distance_to(C.p) < HearthData.RING - 30: continue
				m.position = _seat(m)
				if m.hire != "": m.alpha = 0.0
		var was: float = C.up
		C.up = minf(1, C.up + dt / HearthData.WALL_UP)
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

## Its pieces, those that fit: {p, a, r, seed, at: when it comes up (0 to 1)}.
static func _pieces(c: Vector2) -> Array:
	var out := []
	var n := HearthData.WALL_N
	var lv := Heights.level(Run.zone, c)
	for i in n:
		var a := TAU * i / n + .2
		var p := c + Vector2.from_angle(a) * (HearthData.RING - HearthData.WALL_R)
		if Run.zone.bad_step(p, HearthData.WALL_R * .6) or absf(Heights.level(Run.zone, p) - lv) > .2 or Tide.deep(Run.zone, p): continue
		out.append({"p": p, "a": a, "seed": i * 7.3 + c.x, "at": float(i) / n * .7})
	return out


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
	var a: float = (C.seat - C.p).angle() + 1.15 * (1 + i / 2) * (1 if i % 2 == 0 else -1)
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


# ---------------------------------------------------------------- drawing (stand-ins)

static func draw(ci: CanvasItem) -> void:
	if not ash.is_empty() and ash.zone == Run.zone.id:
		var k: float = minf(1, ash.age / .8)
		var p: Vector2 = ash.p
		for q in 5: ci.draw_circle(p, (26 - 4 * q) * k, Color("#77716b").darkened(.09 * q), true, -1, true)
		for q in 9:
			var h := Effects.hh(q * 5.1 + p.x)
			ci.draw_circle(p + Vector2.from_angle(q * TAU / 9 + h) * (19 + 11 * h) * k, 2.2 + 2.4 * h, Color("#8f8982") if q % 2 else Color("#3a322c"))
		if ash.age < 1:
			for w in ash.wall: _piece(ci, w, clampf((ash.g - w.at) / .3, 0, 1) * (1 - smoothstep(w.at * .4, w.at * .4 + .5, ash.age)))
	if on():
		for w in Hearth.camp.wall: _piece(ci, w, smoothstep(w.at, w.at + .3, Hearth.camp.up))


## A block of the wall, k of it out of the ground.
static func _piece(ci: CanvasItem, w: Dictionary, k: float) -> void:
	if k <= .01: return
	var R := HearthData.WALL_R
	var out := Vector2.from_angle(w.a)
	var side := out.orthogonal()
	var long: float = PI * (HearthData.RING - R) / HearthData.WALL_N + 2.5
	var pts := PackedVector2Array()
	for q in [[-1, -.8], [-.5, -1], [.45, -1], [1, -.75], [1, .7], [.5, 1], [-.4, 1], [-1, .8]]:
		var h: float = Effects.hh(w.seed + q[0] * 3.1 + q[1] * 5.7)
		pts.append(w.p + (side * q[0] * long * (.86 + .16 * h) + out * q[1] * R * (.8 + .24 * h)) * (.55 + .45 * k))
	# (the ground it broke, and its shadow)
	ci.draw_circle(w.p, long * 1.05 * k, Color("#4a4038", .35 * k))
	Shade.shape(ci, Transform2D(0, Vector2(5, 7) * k) * pts)
	ci.draw_colored_polygon(pts, Color("#55493f", k))
	var face := PackedVector2Array()
	for q in pts: face.append(w.p + (q - w.p) * .84 - Vector2(1.5, 2.5) * k)
	ci.draw_colored_polygon(face, Color("#8a7a68").darkened(.14 * Effects.hh(w.seed)).lerp(Color("#e0b070"), .16 if Hearth.ready() else .05) * Color(1, 1, 1, k))
	var lit := PackedVector2Array()
	for q in pts: lit.append(w.p + (q - w.p) * .5 - Vector2(4, 5) * k)
	ci.draw_colored_polygon(lit, Color("#a89782", .55 * k))
	pts.append(pts[0])
	ci.draw_polyline(pts, Color("#1d1712", k), 2.2, true)

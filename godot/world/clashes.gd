class_name Clashes
## Orb against orb in the air (v0.223, docs/cruce-hechizos.md; numbers in ClashData, how it looks in ClashFX). Each orb reacts once, and only if they really touch. The element
## says who wins, whoever threw it, and what wins goes on the way it was going: nothing goes back to whoever threw it (that is the shield's). Hitting an orb teaches nothing.

## What is left lying: halves of rocks and glass rods; and what is only seen for a while.
static var halves: Array = []
static var rods: Array = []
static var marks: Array = []
static var _zone = null


static func any() -> bool: return not (halves.is_empty() and rods.is_empty() and marks.is_empty())
static func _v(p: Dictionary) -> Vector2: return Vector2(p.vx, p.vy)
static func _at(p: Dictionary) -> Vector2: return Vector2(p.x, p.y)
static func size(p: Dictionary) -> float: return (p.r + 5) / 15.0


static func wipe() -> void:
	for h in halves: if is_instance_valid(h.body): h.body.queue_free()
	halves = []
	rods = []
	marks = []


static func _mark(k: String, p: Vector2, life: float, more := {}) -> Dictionary:
	var m := {"k": k, "p": p, "t": Run.time, "life": life, "seed": randi() % 50}
	m.merge(more, true)
	marks.append(m)
	return m


# ---- they meet

static func pair(a: String, b: String) -> String:
	for k in [a + "-" + b, b + "-" + a]: if k in ClashData.PAIRS: return k
	return ""


static func _can(p: Dictionary) -> bool: return p.form == "orb" and p.life > 0 and not p.has("met")


## (Spells.update_spells) Before they move: did any two touch in the step just taken?
static func meet(dt: float) -> void:
	if Artifacts.still(): return
	var theirs := Run.PR.filter(func(p): return p.team == "enemy" and _can(p))
	if theirs.is_empty(): return
	for p in Run.PR:
		if p.team == "enemy" or not _can(p): continue
		for q in theirs:
			if q.has("met"): continue
			var k := pair(p.el, q.el)
			if k == "" or (Storeys.on() and int(p.get("storey", -1)) != int(q.get("storey", -1))): continue
			ClashFX.ready(k)
			var d := _at(q) - _at(p)
			var w := (_v(q) - _v(p)) * dt
			var u := clampf(d.dot(w) / maxf(w.length_squared(), .001), 0, 1)
			if (d - w * u).length() > p.r + q.r: continue
			var first: bool = p.el == k.get_slice("-", 0)
			_clash(k, p if first else q, q if first else p)
			break


## a and b are in the order of the pair's name.
static func _clash(k: String, a: Dictionary, b: Dictionary) -> void:
	for p in [a, b]:
		p.met = k
		p.look = ""
	var c: Vector2 = (_at(a) * b.r + _at(b) * a.r) / (a.r + b.r)
	match k:
		"earth-fire":
			_ends(b)
			a.hot = Run.time
			a.rolled = a.get("gone", 0.0)
			_mark("flare", c, .16, {"way": _v(a).angle(), "size": size(a)})
			Sound.play("hit_fire", c, -3, 1.15)
		"steel-earth":
			_ends(b)
			a.pierce = maxi(0, a.pierce - 1)
			_halve(a, b)
			Sound.play("hit_steel", c, 1)
			Sound.play("hit_earth", c, -3, 1.2)
		"sand-lightning":
			_ends(a)
			_ends(b)
			_rod(a, b, c)
			Sound.play("hit_lightning", c, 1, .85)
			Sound.play("hit_frost", c, -8, 1.5)
		"wind-fire":
			_ends(a)
			_turn(a, b)
			Sound.play("hit_wind", c, 1, .9)


## Spent in the air: it does nothing where it ends, and you haven't dodged it.
static func _ends(p: Dictionary) -> void:
	p.life = 0.0
	p.ended = true
	p.zoned = true
	p.hit.append(Run.P)
	if p.team == "player": Sight.noise(_at(p), p.el)


# ---- earth and fire: the rock goes on, red hot

## (Spells._seen) Where it breaks. True if this is all there is to see.
static func breaks(p: Dictionary, at: Vector2) -> bool:
	if not p.has("hot"): return false
	_mark("smash", at, ClashData.SMASHED, {"way": _v(p).angle(), "size": size(p)})
	Sound.play("hit_fire", at, -2, .85)
	return true


## Whoever it strikes burns, besides its blow.
static func burns(p: Dictionary, e: Body) -> void:
	if p.has("hot") and e.hp > 0 and (e == Run.P or e.trouble == ""): Combat.apply_status(e, "fire", 0.0, null, e != Run.P, e.x, e.y)


# ---- steel and earth: a half to each side of the cut

static func _halve(a: Dictionary, b: Dictionary) -> void:
	var d := ClashData.HALF
	var way := _v(a).normalized()
	var k := size(b)
	var left := way.x < 0      # (drawn with its light where it should be: turned over, not upside down)
	for m in [-1, 1]:
		var side: Vector2 = way.orthogonal() * m * (1 if left else -1)
		var from := _at(b) + side * .108 * ClashData.SQ * k
		var at: Vector2 = _at(b) + side * d.apart + way * -d.back[0 if m < 0 else 1]
		var fits := false
		for i in 5:
			var to := _at(b).lerp(at, 1 - i * .18)
			if Run.zone.bad_step(to, 13 * k) or Run.zone.blocks_magic(to, 4): continue
			at = to
			fits = true
			break
		if not fits: at = _at(b) + side * 10
		# (with no room for it, it goes to pieces as it lands)
		halves.append({"p": at, "from": from, "t": Run.time, "till": Run.time + d.lies + (d.stays + (.15 if m > 0 else 0.0) if fits else 0.0), "m": m, "way": way.angle(), "k": k,
			"storey": int(b.get("storey", -1)), "body": null, "ex": [], "broke": -1.0, "seed": randi() % 50})


static func _solid(h: Dictionary) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(maxi(0, h.storey))
	b.set_meta("boulder", h)      # (whoever is thrown against it breaks it: Crash.check)
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 13.5 * h.k
	s.shape = c
	b.add_child(s)
	b.position = h.p
	Run.zone.add_child(b)
	for o in [Run.P] + Run.E + Mates.list:
		if is_instance_valid(o) and o.position.distance_to(h.p) < o.r + c.radius + 1:
			b.add_collision_exception_with(o)
			h.ex.append(o)
	return b


## When it goes to gravel: of its own, or struck.
static func gone_at(h: Dictionary) -> float: return h.broke if h.broke >= 0 else h.till


static func _lying() -> void:
	var d := ClashData.HALF
	for h in halves:
		var down: bool = Run.time >= h.t + d.lies and h.broke < 0 and Run.time < h.till
		if not h.has("thud") and Run.time >= h.t + d.falls:
			h.thud = true
			Sound.play("hit_earth", h.p, -5, 1.0 + .1 * h.m)
		if down and h.body == null: h.body = _solid(h)
		elif not down and is_instance_valid(h.body):
			h.body.queue_free()
			h.body = null
		if is_instance_valid(h.body):
			for o in h.ex.duplicate():
				if is_instance_valid(o) and o.position.distance_to(h.p) < o.r + 13.5 * h.k + 1: continue
				if is_instance_valid(o): h.body.remove_collision_exception_with(o)
				h.ex.erase(o)
	halves = halves.filter(func(h): return Run.time < gone_at(h) + d.goes)


# ---- sand and lightning: a glass rod

static func _rod(a: Dictionary, b: Dictionary, c: Vector2) -> void:
	_mark("melt", c, .72)
	var mine: Dictionary = a if a.team == "player" else b
	var his: Dictionary = b if a.team == "player" else a
	rods.append({"p": c + ClashData.ROD.foot, "t": Run.time, "till": Run.time + ClashData.ROD.ready + ClashData.ROD.stays, "broke": -1.0, "way": null, "storey": int(a.get("storey", -1)),
		"dmg": mine.dmg / MagicData.ORB_SIG[mine.el].dmg * ClashData.ROD.cut, "yours": his.dmg * ClashData.ROD.cut, "seed": randi() % 50})


static func _stuck() -> void:
	var d := ClashData.ROD
	for r in rods:
		if r.broke >= 0 or Run.time < r.t + d.ready: continue
		if Run.time >= r.till:
			_shatter(r, null)
			continue
		var P := Run.P
		if P.hp > 0 and P.iframes <= 0 and P.position.distance_to(r.p) < P.r + d.near and (not Storeys.on() or Storeys.yours_now() == r.storey):
			_shatter(r, P)
			Combat.deal(P, r.yours, Color("#bfe6d6"), false)
			Sound.play("hurt", P.position)
			continue
		for e: Enemy in Run.E:
			if e.hp <= 0 or e.trouble != "" or e.yielded != "" or e.sunk or Spire.flyer(e) or e.position.distance_to(r.p) > e.r + d.near or not Storeys.reaches(r.storey, e): continue
			_shatter(r, e)
			Combat.deal(e, r.dmg, Color("#bfe6d6"), true)
			break
	rods = rods.filter(func(r): return r.broke < 0 or Run.time < r.broke + d.stump + d.goes)


## Broken toward where they were going, or by itself.
static func _shatter(r: Dictionary, e) -> void:
	r.broke = Run.time
	if e != null: r.way = e.velocity.angle() if e.velocity.length() > 12 else e.position.direction_to(r.p).angle()
	Sound.play("hit_frost", r.p, 1 if e != null else -5, 1.6)


# ---- wind and fire: taken round and let go askew

static func _turn(wind: Dictionary, fire: Dictionary) -> void:
	var d := ClashData.TURN
	var u := _v(fire).normalized()
	var off := u.cross(_at(wind) - _at(fire))
	var m := (1 if off > 0 else -1) if absf(off) > 2.5 else (1 if Run.rand() < .5 else -1)
	var a := PI + deg_to_rad(lerpf(d.askew[0], d.askew[1], Run.rand()))
	fire.merge({"homing": false, "seek": false, "scatter": -1.0, "bounce": 0, "wall": 0, "turned": Run.time}, true)
	fire.swing = {"t": 0.0, "from": _at(fire), "u": u, "m": m, "a": a, "v": _v(fire).length(), "c": _at(fire) + u * d.on + u.orthogonal() * -m * d.r}
	# (one that isn't yours can now strike one of its own: OrbWays.own)
	if fire.team == "enemy": fire.stray = fire.get("by")
	_mark("whirl", fire.swing.c, .575, {"m": m, "at": _at(wind)})


## (Spells.update_spells) True while the whirl has it: it strikes nobody until it is let go.
static func swing(p: Dictionary, dt: float) -> bool:
	if not p.has("swing"):
		# (and it bursts where it lands, if it has met nobody)
		if p.life <= dt: _lands(p)
		return false
	var d := ClashData.TURN
	var s: Dictionary = p.swing
	s.t += dt
	var way: float = d.on + s.a * d.r
	var l: float = minf(way, s.t / d.secs * way)
	var at: Vector2 = s.from + s.u * minf(l, d.on)
	if l > d.on: at = s.c + (s.u.orthogonal() * s.m * d.r).rotated(s.m * (l - d.on) / d.r)
	p.x = at.x
	p.y = at.y
	if l < way: return true
	var v: Vector2 = s.u.rotated(s.m * s.a) * s.v
	p.erase("swing")
	p.merge({"vx": v.x, "vy": v.y, "life": d.far / s.v}, true)
	return true


static func _lands(p: Dictionary) -> void:
	var at := _at(p)
	p.life = 0.0
	OrbFX.burst("fire", at, _v(p).angle(), p.r / MagicData.ORB_SIG.fire.r, p.sr)
	Sound.play("hit_fire", at, -2)
	if p.team == "enemy": p.hit.append(Run.P)
	elif p.sr > 0:
		for o in Run.enemies_near(at.x, at.y, p.sr): Combat.hit_enemy(o, p.dmg * (p.spct if p.spct else .5), "fire", p.mods if p.mods != null else Spells.ZERO, {"no_proc": true, "no_status": true})


# ---- every frame

static func update(_dt: float) -> void:
	if not is_same(_zone, Run.zone):
		_zone = Run.zone
		wipe()
	_throws()
	if not any(): return
	_lying()
	_stuck()
	marks = marks.filter(func(m): return Run.time < m.t + m.life)


## (the F1 panel) One that stays where it is and throws you orbs of one element.
static func thrower(el: String, at: Vector2, lv: int) -> Enemy:
	var e := Enemy.make("pebble", at, lv, "normal").make_dummy()
	e.max *= 40
	e.hp = e.max
	e.set_meta("throws", el)
	return e


static func _throws() -> void:
	for e: Enemy in Run.E:
		if not e.has_meta("throws") or e.hp <= 0 or Run.time < float(e.get_meta("next_throw", 0.0)) or e.position.distance_to(Run.P.position) > ClashData.THROWER.far: continue
		e.set_meta("next_throw", Run.time + ClashData.THROWER.every)
		var el: String = e.get_meta("throws")
		var v: Vector2 = e.position.direction_to(Run.P.position) * 260 * (1 + MagicData.EL_SPEED.get(el, 0.0))
		Run.PR.append(Spells.proj({"team": "enemy", "x": e.x, "y": e.y, "vx": v.x, "vy": v.y, "life": (ClashData.THROWER.far + 80) / v.length(), "el": el, "dmg": ClashData.THROWER.dmg, "r": 7.0, "child": true, "by": e, "who": e.def.id}))

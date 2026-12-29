class_name OrbWays
## What the orbs of wind and sand do besides hitting (v0.176, docs/lanzas-orbes.md; numbers in LanceData). Wind's holds whoever it hits up in the air, and what
## strikes them there sends them flying. Sand's leaves dust in which nobody sees: from inside it they miss, and now and then hit one of their own.


# ---- wind

## Up it goes, and what it was doing with it. A master doesn't.
static func lift(e: Enemy) -> void:
	if e.tier == "boss" or e.hp <= 0 or e.has_meta("aloft") or e.has_meta("borne"): return
	Novas.cut(e)
	var s: float = LanceData.LIFT * Combat.control(e, "stun")
	if s < .1: return
	e.kx = 0
	e.ky = 0
	e.set_meta("aloft", [Run.time, Run.time + s, LanceData.LIFT_HIGH, 1 if randi() % 2 else -1])
	e.set_meta("upheld", [Run.time, Run.time + s])


## (Combat.hit_enemy) Struck while it is up there, it goes off the way the blow was going.
static func struck(e: Enemy, opts: Dictionary) -> void:
	var m: Array = e.get_meta("upheld")
	if Run.time > m[1]: return e.remove_meta("upheld")
	if Run.time - m[0] < .1 or not opts.has("form") or opts.has("again") or e.has_meta("borne"): return
	e.remove_meta("upheld")
	var way: Vector2 = opts.fly.normalized() if opts.has("fly") else Run.P.position.direction_to(e.position)
	Combat.shove(e, way.x * LanceData.BLOWN, way.y * LanceData.BLOWN)
	Crash.fling(e, Crash.HARD)


# ---- sand

static func _dust(p: Vector2) -> Dictionary:
	for z in Run.ZN: if z.kind == "dust" and p.distance_to(Vector2(z.x, z.y)) < z.r: return z
	return {}


static func blinded(e: Enemy) -> bool:
	return (e.has_meta("grit") and Run.time < e.get_meta("grit")) or not _dust(e.position).is_empty()


## (Creatures.update) What it has just thrown, `had` being how many there were of each kind: does it go astray? What strikes all round it doesn't.
static func astray(e: Enemy, lists: Array, had: Array) -> void:
	if not blinded(e) or Run.rand() >= LanceData.MISS[e.tier]: return
	if e.has_meta("grit"): e.remove_meta("grit")
	var a := lerpf(LanceData.ASTRAY[0], LanceData.ASTRAY[1], Run.rand()) * (1 if Run.rand() < .5 else -1)
	var any := false
	for i in lists.size():
		for k in range(had[i], lists[i].size()):
			var o: Dictionary = lists[i][k]
			if o.has("owner"): continue
			var at := Vector2(o.x, o.y) - e.position
			# (what lands somewhere else than where it stands)
			if o.get("kind", "") != "line" and not o.has("vx") and not o.has("dx"):
				if at.length() < e.r + 12 and o.get("kind", "") != "chain": continue
				at = at.rotated(a)
				o.x = e.x + at.x
				o.y = e.y + at.y
			for q: Array in [["vx", "vy"], ["dx", "dy"]]:
				if not o.has(q[0]): continue
				var v := Vector2(o[q[0]], o[q[1]]).rotated(a)
				o[q[0]] = v.x
				o[q[1]] = v.y
			if o.get("kind", "") == "line":
				var v := (Vector2(o.x2, o.y2) - Vector2(o.x, o.y)).rotated(a)
				o.x2 = o.x + v.x
				o.y2 = o.y + v.y
			if o.get("kind", "") == "chain": o.r = 0.0
			o.stray = e
			any = true
	if any:
		e.cast_ang += a
		e.set_meta("rubs", Run.time + .7)


## A shot of theirs that went astray can hit one of them.
static func own(p: Dictionary) -> bool:
	for o: Enemy in Run.E:
		if o.hp <= 0 or o.trouble != "" or o.yielded != "" or is_same(o, p.stray) or not Hits.touch(o, p.x, p.y, p.r): continue
		Combat.deal(o, p.dmg * 1.5, OrbFX.inks(p.el)[1], true)
		return true
	return false
static func own_line(t: Dictionary) -> void:
	for o: Enemy in Run.E:
		if o.hp <= 0 or o.trouble != "" or o.yielded != "" or is_same(o, t.stray) or Hits.along(o, t.x, t.y, t.x2, t.y2, t.w) < 0: continue
		Combat.deal(o, t.dmg * 1.5, Color("#e8dcc0"), true)


## The clever ones (people, and the strong) that shoot get out of it to aim. Which way, or nothing.
static func out_of(e: Enemy, reach: float) -> Vector2:
	if reach < 130 or not (e.def.has("person") or e.tier == "elite"): return Vector2.ZERO
	var z := _dust(e.position)
	if z.is_empty(): return Vector2.ZERO
	var v := e.position - Vector2(z.x, z.y)
	return v.normalized() if v.length() > 2 else Vector2.RIGHT


## Sand in its eyes: grains that turn round its head.
static func draw(fx: OrbFX) -> void:
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.sunk or not (e.has_meta("rubs") and Run.time < e.get_meta("rubs") or e.has_meta("grit") and Run.time < e.get_meta("grit")): continue
		var ink := OrbFX.inks("sand")
		for i in 7:
			var a := Run.time * 7 + i * TAU / 7
			fx.disc(e.position + Vector2(cos(a) * (e.r * .8 + 4), sin(a) * (e.r * .45 + 3) - e.r * .3), 1.9, ink[2])
			fx.disc(e.position + Vector2(cos(a) * (e.r * .8 + 4), sin(a) * (e.r * .45 + 3) - e.r * .3), 1.2, ink[i % 2])

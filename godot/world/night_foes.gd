class_name NightFoes
## The creatures of the night in the Cartographer's art (v0.180, docs/criaturas-noche.md). On the Galecrag: the wind weasel, that runs round you
## closer and closer and cuts as she closes the ring; and the nightjar, that lies on the warm road like a stone until somebody treads on it.
## (The three sickles of the hunt are drawn from here too: world/sickles.gd.) Sheets in assets/foes/night (tools/carto/night_foes.cjs and .py), read
## as the Forge's are (ForgeFoes). `e.act`: what it is in the middle of ("do"), and how long it has been at it.

const T := 48.0
const SHEETS := ["windweasel", "nightjar", "sicklepull", "sicklecut", "sicklejar", "sicklebare", "frostworm", "frosthole", "icespider", "icethread"]

static var _last_cut := -9.0      # (one of them at a time)


static func is_it(e: Enemy) -> bool: return NightFoeData.OUT.has(e.def.id)
static func _grown(e: Enemy) -> float: return NightFoeData.ELITE if e.tier == "elite" else 1.0
static func big(e: Enemy) -> float: return NightFoeData.SCALE[e.def.id] * _grown(e)
static func doing(e: Enemy) -> String: return e.act.get("do", "")
static func strikes(id: String, clip: String) -> float: return WaterFoes.strikes(id, clip)


static func born(e: Enemy) -> void:
	e.r = NightFoeData.FEET[e.def.id] * _grown(e)
	e.act = {"do": "", "t": 0.0, "ph": randf() * 2, "R": NightFoeData.FAR, "side": 1 if randf() < .5 else -1, "round": 0.0, "h": 0.0, "hp": -1.0}
	_last_cut = minf(_last_cut, Run.time)
	if RimeFoes.is_it(e.def.id): RimeFoes.born(e)
	ForgeFoes.pic(e.def.id + e.dress)


## Nobody would tell it from a stone, unless its eyes shine or it has got up.
## Lying there, with nothing done to it: no bar over a stone.
static func asleep(e: Enemy) -> bool: return e.def.id == "icespider" and doing(e) == "hang" or e.def.id == "nightjar" and doing(e) == "" and e.hp >= e.max
static func unseen(e: Enemy) -> bool: return e.def.id == "nightjar" and doing(e) == "" and not glints(e)


## Its own mind. True: it has thought for itself, and moved.
static func mind(e: Enemy, dt: float, zone: Zone, Q: Body) -> bool:
	if not is_it(e): return false
	if RimeFoes.is_it(e.def.id): return RimeFoes.mind(e, dt, zone, Q)
	if e.def.id == "nightjar": return _jar(e, dt, zone)
	return _weasel(e, dt, zone, Q)


static func _to(e: Enemy, what: String) -> void: e.act.merge({"do": what, "t": 0.0}, true)


## A mark on the ground of its own (the drawing does the rest).
static func mark(e: Enemy, t: Dictionary) -> Dictionary:
	t.merge({"x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": 0.0, "w": 0.0, "who": e.def.id, "by": e, "lv": Storeys.height(e), "body": true})
	t.total = t.t
	if Storeys.on(): t.storey = e.storey
	Natures.shorten(e, t)
	e.nat.shrink = -9.0
	var had := [Run.TE.size()]
	Run.TE.append(t)
	OrbWays.astray(e, [Run.TE], had)
	e.act.tele = t
	return t


## What it was about to do goes with it.
static func drop(e: Enemy) -> void:
	if e.act.get("tele") != null and e.act.tele.t > 0: Run.TE = Run.TE.filter(func(q): return not is_same(q, e.act.tele))
	e.act.tele = null
	if RimeFoes.is_it(e.def.id): return RimeFoes.drop(e)
	if e.def.id == "nightjar" and doing(e) in ["", "fly"]: return
	if doing(e) != "": _to(e, "")
	e.act.R = NightFoeData.FAR


## It falls.
static func died(e: Enemy) -> void:
	drop(e)
	if RimeFoes.is_it(e.def.id): RimeFoes.died(e)


static func dmg_of(e: Enemy) -> float: return e.dmg * (.75 if e.st.steam > 0 else 1.0)


# ---------------------------------------------------------------- the wind weasel

static func _weasel(e: Enemy, dt: float, zone: Zone, Q: Body) -> bool:
	var D := NightFoeData
	var clip := doing(e)
	if StoneArt.dazed(e):
		if clip == "cut" and e.act.t < D.WARN: drop(e)
		e.move(dt, Vector2.ZERO, zone)
		return true
	var f := Combat.speed_factor(e, true)
	var dv := Q.position - e.position
	var d := dv.length()
	var flat := absf(Heights.level(zone, e.position) - Heights.level(zone, Q.position)) < .1
	if clip == "" and (not e.aggro or Q.hp <= 0 or d > D.COMES or not flat or not Storeys.together(e, Q)):
		# far from you she comes as any other does, and casts nothing
		e.cd = maxf(e.cd, .2)
		e.act.R = D.FAR
		e.act.round = 0.0
		e.act.ph += dt * clampf(e.velocity.length() / 170.0, .3, 1.5)
		return false
	e.act.t += dt
	var v := Vector2.ZERO
	match clip:
		"":
			e.act.round += dt
			e.act.R = maxf(D.CLOSE, e.act.R - dt * f * (D.FAR - D.CLOSE) / D.TURNS)
			var a: float = (-dv).angle() + e.act.side * .55
			var way: Vector2 = Q.position + Vector2.from_angle(a) * e.act.R - e.position
			var to := Creatures.steer(e, way.normalized(), zone)
			if to == Vector2.ZERO or to.dot(way.normalized()) < -.2:
				# (a wall or an edge: round the other way)
				e.act.side = -e.act.side
			v = to * D.PACE * f * _grown(e)
			if e.stun <= 0 and f > 0 and Run.time - _last_cut > D.APART and (e.act.R <= D.CLOSE + 2 and d < D.REACH - 18 or e.act.round > D.TIRES and d < D.REACH): _cuts(e, dv.angle())
		"cut":
			var left: float = D.WARN - e.act.t
			var s = e.act.tele
			if left > D.FIXED and s != null and not s.has("stray"):
				e.cast_ang = lerp_angle(e.cast_ang, dv.angle(), 1 - exp(-dt * 9))
				var to: Vector2 = e.position + Vector2.from_angle(e.cast_ang) * D.REACH * _grown(e)
				s.merge({"x": e.x, "y": e.y, "x2": to.x, "y2": to.y}, true)
			if left > 0 and left < D.LEAP: v = _spring(e, zone) * D.SPRINGS / D.LEAP
			if e.act.t - dt < D.WARN and left <= 0: _slash(e)
			if e.act.t >= D.WARN + .45:
				e.act.merge({"tele": null, "R": D.FAR, "round": 0.0, "side": e.act.side if randf() < .6 else -e.act.side}, true)
				_to(e, "off")
		"off":
			var away := Creatures.steer(e, (-dv).normalized().rotated(e.act.side * .5), zone)
			v = away * D.PACE * f
			if e.act.t >= D.AFTER or d > D.FAR: _to(e, "")
	if clip != "cut": e.act.ph += dt * clampf(v.length() / 170.0, .3, 1.5)
	e.cd = maxf(e.cd, .2)
	e.move(dt, v, zone)
	return true


## (Not over an edge, however much she wants to.)
static func _spring(e: Enemy, zone: Zone) -> Vector2:
	var u := Vector2.from_angle(e.cast_ang)
	return u if not zone.bad_step(e.position + u * 34, e.r) and Heights.step(zone, e.position, e.position + u * 40) == 0 else Vector2.ZERO


static func _cuts(e: Enemy, ang: float) -> void:
	var D := NightFoeData
	_to(e, "cut")
	_last_cut = Run.time
	e.cast_at = Run.time
	e.cast_ang = ang
	e.cast_len = D.WARN
	var to: Vector2 = e.position + Vector2.from_angle(ang) * D.REACH * _grown(e)
	mark(e, {"kind": "line", "t": D.WARN, "el": "wind", "form": "strike", "dmg": dmg_of(e)}).merge({"x2": to.x, "y2": to.y, "w": D.WIDE * _grown(e)}, true)
	Sound.play("latch", e.position, -8, 1.6)


## The cut itself, no longer nor wider than it hurts.
static func _slash(e: Enemy) -> void:
	var s = e.act.tele
	if s == null: return
	Sound.play("hit_wind", e.position, 0, 1.35)
	cut_air(Vector2(s.x, s.y), Vector2(s.x2, s.y2), s.w)
static func cut_air(a: Vector2, b: Vector2, wide: float) -> void:
	Run.FX.append({"type": "slash", "x": a.x, "y": a.y, "x2": b.x, "y2": b.y, "w": wide, "r": 0.0, "c": Color.WHITE, "life": .34, "t": .34, "side": 1 if randf() < .5 else -1})


## A blade of air: it runs along the line and thins out behind.
static func slash(ci: CanvasItem, f: Dictionary) -> void:
	var ink := OrbFX.inks("wind")
	var x: float = 1 - f.t / f.life
	var a := Vector2(f.x, f.y)
	var b := Vector2(f.x2, f.y2)
	var d := b - a
	var n: Vector2 = d.normalized().orthogonal() * f.side
	var from := smoothstep(.25, 1.0, x)
	var to := smoothstep(0.0, .3, x)
	if to - from < .02: return
	for q: Array in [[1.0, OrbFX.DARK, 2.0], [1.0, ink[1], 0.0], [.45, ink[0], 0.0]]:
		var out := PackedVector2Array()
		var back := PackedVector2Array()
		for i in 15:
			var k := lerpf(from, to, i / 14.0)
			var bow := sin(k * PI)
			var fat: float = sin(i / 14.0 * PI) * f.w * .72 * q[0] * (1 - x * .5) + q[2]
			var p: Vector2 = a + d * k + n * (bow * f.w * .5 - f.w * .25)
			out.append(p + n * fat * .55)
			back.append(p - n * fat * .45)
		back.reverse()
		ci.draw_colored_polygon(out + back, q[1])


# ---------------------------------------------------------------- the nightjar

## Is there room to lie here, with nowhere to be thrown over from near?
static func safe(zone: Zone, p: Vector2) -> bool:
	if zone.bad_step(p, 20) or zone.in_lava(p): return false
	if not Heights.has(zone): return true
	var lv := Heights.level(zone, p)
	for r: float in [NightFoeData.EDGE * .5, NightFoeData.EDGE]:
		for i in 12:
			var q := p + Vector2.from_angle(TAU * i / 12) * r
			if Heights.in_void(zone, q) or absf(Heights.level(zone, q) - lv) > .1: return false
	return true


## Do its eyes give back a light now?
static func glints(e: Enemy) -> bool:
	return e.def.id == "nightjar" and e.hp > 0 and (Run.P.position.distance_to(e.position) < NightFoeData.GLINT or Sight.lit(e.position) > .12)


static func _jar(e: Enemy, dt: float, zone: Zone) -> bool:
	var D := NightFoeData
	if e.act.hp < 0: e.act.hp = e.hp
	var hurt: bool = e.hp < e.act.hp - .01
	e.act.hp = e.hp
	var clip := doing(e)
	e.aggro = clip != ""
	if StoneArt.dazed(e):
		if clip in ["wake", "burst"] and e.act.get("tele") != null and e.act.tele.t > 0: drop(e)
		e.move(dt, Vector2.ZERO, zone)
		return true
	e.act.t += dt
	var whole := .4 + strikes("nightjar", "burst")
	match clip:
		"":
			var near: bool = Run.P.hp > 0 and Run.P.position.distance_to(e.position) < D.TREAD + Run.P.r and Storeys.together(e, Run.P)
			near = near or Mates.list.any(func(m): return m.hp > 0 and m.position.distance_to(e.position) < D.TREAD)
			if near or hurt:
				_to(e, "wake")
				e.cast_at = Run.time
				e.cast_len = whole
				mark(e, {"kind": "ring", "t": whole, "el": "wind", "form": "nova", "dmg": dmg_of(e), "push": D.PUSH}).r = D.BURST
				Run.txt(e.x, e.y - 40, "!", "#ffd76a", true)
			e.move(dt, Vector2.ZERO, zone)
		"wake", "burst":
			if clip == "wake" and e.act.t >= .4: e.act.merge({"do": "burst", "t": e.act.t - .4}, true)
			elif clip == "burst" and e.act.t - dt < strikes("nightjar", "burst") and e.act.t >= strikes("nightjar", "burst"):
				OrbFX.burst("wind", e.position, 0, D.BURST / 52.0)
				Sound.play("hit_wind", e.position, 2, 1.1)
			elif clip == "burst" and e.act.t >= ForgeFoes.length("nightjar", "burst") * .72: _off(e, zone)
			e.move(dt, Vector2.ZERO, zone)
			if e.act.get("tele") != null: e.act.tele.merge({"x": e.x, "y": e.y}, true)
		"fly":
			var to: Vector2 = e.act.to - e.position
			var left := to.length()
			e.act.h = move_toward(e.act.h, D.HIGH if left > 90 else 0.0, dt * 2.6)
			var step := minf(left, D.WINGS * dt * (1.0 if left > 60 else .6))
			e.position += to.normalized() * step
			e.velocity = to.normalized() * D.WINGS
			if left < 4 and e.act.h <= .01:
				e.velocity = Vector2.ZERO
				_to(e, "")
				e.hx = e.x
				e.hy = e.y
	return true


## Off, to lie down somewhere else.
static func _off(e: Enemy, zone: Zone) -> void:
	var D := NightFoeData
	var at := Vector2(e.hx, e.hy)
	var from := (e.position - Run.P.position).angle()
	for i in 40:
		var p := e.position + Vector2.from_angle(from + (randf() - .5) * (1.6 + i * .12)) * randf_range(D.FLIES[0], D.FLIES[1])
		if safe(zone, p):
			at = p
			break
	e.act.to = at
	e.act.tele = null
	_to(e, "fly")


## The eyes, for the dark: each as in Sight.lamps(). Not enough to see by.
static func lights(box: Rect2) -> Array:
	var out := []
	for e: Enemy in Run.E: if e.def.id == "nightjar" and box.has_point(e.position) and glints(e): out.append([e.position + Vector2(0, -12).rotated(e.rotation_face + PI / 2), 30.0, .55, null, "#ffb45a", -1.0])
	return out


# ---------------------------------------------------------------- how they look

static func now(e: Enemy) -> int:
	var id: String = e.def.id
	var t: float = e.act.t
	if id == "nightjar":
		match doing(e):
			"wake": return ForgeFoes.at(id, "wake", t)
			"burst": return ForgeFoes.at(id, "burst", t)
			"fly": return ForgeFoes.at(id, "walk", Run.time)
		return ForgeFoes.at(id, "idle", Run.time + e.hx)
	if doing(e) == "cut":
		# (it lands on its own stroke)
		return ForgeFoes.at(id, "cut", maxf(0, t - NightFoeData.WARN + strikes(id, "cut") + .005))
	if StoneArt.dazed(e) or e.velocity.length() < 10: return ForgeFoes.at(id, "idle", 0.0 if StoneArt.dazed(e) else Run.time + e.hx)
	return ForgeFoes.at(id, "walk", e.act.ph)


static func draw_it(e: Enemy) -> void:
	_face(e)
	var turn := e.rotation_face + Traps.spin(e) + PI / 2
	var up := Vector2(-4, -26) * (Artifacts.lift(e) + float(e.act.h))
	if RimeFoes.is_it(e.def.id): return RimeFoes.draw_it(e, turn, up)
	ForgeFoes.paint(e, e.def.id, now(e), up, turn, Vector2.ONE * big(e))
	if e.def.id != "nightjar" or doing(e) != "" or not glints(e): return
	var k := .75 + .25 * sin(Run.time * 1.3 + e.hx)
	for q in ForgeFoes.book("nightjar").frames[now(e)].eyes:
		var p := up + Vector2(q[0], q[1]).rotated(turn)
		e.draw_circle(p, 3.4, Color(NightFoeData.EYE, .35 * k), true, -1, true)
		e.draw_circle(p, 1.9, Color(NightFoeData.EYE, k), true, -1, true)


static func _face(e: Enemy) -> void:
	if StoneArt.dazed(e): return
	var to := e.rotation_face
	var clip := doing(e)
	if RimeFoes.is_it(e.def.id): to = RimeFoes.face(e)
	elif clip == "cut": to = e.cast_ang
	elif clip == "fly" or e.def.id != "nightjar" and e.velocity.length() > 8: to = e.velocity.angle()
	elif e.def.id != "nightjar" and e.aggro and Run.P != null: to = (StoneArt._whom(e).position - e.position).angle()
	e.rotation_face = lerp_angle(e.rotation_face, to, 1 - exp(-e.get_process_delta_time() * 12))


# ---------------------------------------------------------------- where the lone ones lie

## So many of the places, another lot each night.
static func lone(zone: Zone) -> Array:
	if not NightFoeData.LONE.has(zone.def.id): return []
	var L: Array = NightFoeData.LONE[zone.def.id]
	var at: Array = L[1].map(func(q): return Vector2(q[0], q[1]) * T).filter(func(p): return safe(zone, p) if L[0][0] == "nightjar" else not zone.bad_step(p, 14))
	var g := RandomNumberGenerator.new()
	g.seed = hash([zone.def.id, Daytime.day()])
	for i in range(at.size() - 1, 0, -1):
		var j := g.randi() % (i + 1)
		var q: Vector2 = at[i]
		at[i] = at[j]
		at[j] = q
	return at.slice(0, L[0][1]).map(func(p): return [p, L[0][0]])

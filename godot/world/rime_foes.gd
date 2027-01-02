class_name RimeFoes
## The frost worm and the icicle spider, the two that come out at night in Rimewater (v0.212, docs/criaturas-noche.md). Drawn and read as the
## others of the night (NightFoes). What they are in the middle of is in `e.act.do`.
## The worm: "" (under the ice), rise, warn, bite, out, hide. The spider: hang, fall, "", weave, warn, bite, off.

const T := 48.0
const D := preload("res://data/rime_foe_data.gd")

static var held := 0.0            # seconds you are still caught in a thread
static var threads := []          # {p, a (its angle), t, left, by, home, end ("", broken, melted), e (the stand-in your magic hits)}
static var _up := -9.0            # when the last worm came up
static var _n := 0
static var world: GameWorld


static func is_it(id: String) -> bool: return id == "frostworm" or id == "icespider"
static func caught() -> bool: return held > 0
static func _to(e: Enemy, what: String) -> void: e.act.merge({"do": what, "t": 0.0}, true)


static func born(e: Enemy) -> void:
	_up = minf(_up, Run.time)
	if e.def.id == "frostworm":
		e.sunk = true
		e.act.merge({"wait": randf_range(D.WAITS[0], D.WAITS[1]), "stuck": 0.0}, true)
	else: e.act.merge({"do": "hang", "next": 1.2, "laid": false}, true)


static func clear(at: GameWorld) -> void:
	world = at
	held = 0.0
	threads = []
	_up = -9.0


static func mind(e: Enemy, dt: float, zone: Zone, Q: Body) -> bool:
	e.cd = maxf(e.cd, .2)
	return _worm(e, dt, zone, Q) if e.def.id == "frostworm" else _spider(e, dt, zone, Q)


## A stun, the bell, or whatever carries it off: what it was about to do goes with it.
static func drop(e: Enemy) -> void:
	if e.def.id == "frostworm":
		if e.act.do in ["rise", "warn", "bite"]: _to(e, "out")
	elif e.act.do in ["weave", "warn", "bite", "hang"]: _to(e, "")


# ---------------------------------------------------------------- the frost worm

## It holds on to its hole: nothing carries it off.
static func rooted(e: Enemy) -> bool: return e.def.id == "frostworm"
static func clings(e: Enemy) -> void:
	for m in ["borne", "hooked", "whirl", "spun", "aloft", "scared"]: if e.has_meta(m): e.remove_meta(m)
	e.kx = 0
	e.ky = 0


static func _fire_near(p: Vector2) -> bool:
	if not Hearth.camp.is_empty() and Hearth.camp.p.distance_to(p) < D.FIRE: return true
	return Hearth.kept().any(func(k): return k["as"] == "torch" and k.lit and Hearth._at(k).distance_to(p) < D.FIRE)


## Somewhere near you to come up, on the ground you stand on and with nothing between: INF, nowhere.
static func _spot(e: Enemy, zone: Zone, Q: Body) -> Vector2:
	var from := (e.position - Q.position).angle()
	for i in 14:
		var p := Q.position + Vector2.from_angle(from + (randf() - .5) * (1.2 + i * .4)) * (D.FROM_YOU + randf() * 10) * NightFoes.big(e)
		if zone.bad_step(p, 20) or zone.in_lava(p) or _fire_near(p) or not Sight.clear_line(p, Q.position): continue
		if Heights.has(zone) and (Heights.in_void(zone, p) or absf(Heights.level(zone, p) - Heights.level(zone, Q.position)) > .1): continue
		if Run.E.any(func(o): return o != e and o.hp > 0 and not o.sunk and o.position.distance_to(p) < 44): continue
		return p
	return Vector2.INF


static func _under(e: Enemy) -> void:
	e.sunk = true
	_to(e, "")
	e.act.merge({"wait": randf_range(D.WAITS[0], D.WAITS[1]), "stuck": 0.0}, true)


static func _worm(e: Enemy, dt: float, zone: Zone, Q: Body) -> bool:
	clings(e)
	var clip: String = e.act.do
	if clip != "" and StoneArt.dazed(e):
		if clip in ["rise", "warn", "bite"]: NightFoes.drop(e)
		e.act.t = minf(e.act.t, .1)
		e.velocity = Vector2.ZERO
		return true
	e.act.t += dt * (Combat.speed_factor(e, true) if clip in ["warn", "hide"] else 1.0)
	var t: float = e.act.t
	var dv := Q.position - e.position
	e.velocity = Vector2.ZERO
	match clip:
		"":
			var d := dv.length()
			if not e.aggro:
				if d < D.NOTICES and Q.hp > 0 and e.act.t > 1.5 and Storeys.together(e, Q) and not _fire_near(Q.position) and not zone.bad_step(Q.position, 12):
					for o: Enemy in Run.E: if o.def.id == "frostworm" and o.position.distance_to(e.position) < 260: o.aggro = true
				return true
			if d > D.LOSES or Q.hp <= 0:
				e.aggro = false
				return true
			if d > 50: e.position += dv / d * minf(D.UNDER * dt, d - 50)
			e.act.wait -= dt
			if e.act.wait > 0 or Run.time - _up < D.APART or d > D.FROM_YOU * 2.2: return true
			var p := _spot(e, zone, Q)
			if p == Vector2.INF:
				e.act.stuck += .15
				e.act.wait = .15
				if e.act.stuck > D.GIVES_UP:
					e.aggro = false
					_under(e)
				return true
			_up = Run.time
			e.position = p
			e.sunk = false
			e.rotation_face = (Q.position - p).angle()
			_to(e, "rise")
			Sound.play("hit_frost", p, -7, .7)
		"rise": if t >= ForgeFoes.length("frostworm", "rise"):
			_to(e, "warn")
			Dress.strikes(e)
			e.cast_at = Run.time
			e.cast_len = D.WARN
			e.cast_ang = dv.angle()
			var to: Vector2 = e.position + Vector2.from_angle(e.cast_ang) * D.REACH * NightFoes.big(e)
			NightFoes.mark(e, {"kind": "line", "t": D.WARN, "el": "frost", "form": "strike", "dmg": NightFoes.dmg_of(e)}).merge({"x2": to.x, "y2": to.y, "w": D.WIDE * NightFoes.big(e)}, true)
		"warn", "bite":
			# (it still turns with you a little, and then no more)
			var s = e.act.tele
			if s == null: _to(e, "out")
			elif s.t > .3 and not s.has("stray"):
				e.cast_ang = lerp_angle(e.cast_ang, dv.angle(), 1 - exp(-dt * 3))
				var to: Vector2 = e.position + Vector2.from_angle(e.cast_ang) * D.REACH * NightFoes.big(e)
				s.merge({"x2": to.x, "y2": to.y}, true)
			if clip == "warn" and s != null and s.t <= NightFoes.strikes("frostworm", "bite"):
				_to(e, "bite")
				Sound.play("hit_frost", e.position, -4, 1.2)
			elif clip == "bite" and t >= ForgeFoes.length("frostworm", "bite"): _to(e, "out")
		"out": if t >= D.OUT or _fire_near(e.position):
			e.act.tele = null
			_to(e, "hide")
		"hide": if t >= ForgeFoes.length("frostworm", "hide"): _under(e)
	return true


## It melts in its own hole.
static func died(e: Enemy) -> void:
	if e.def.id == "frostworm" and not e.sunk:
		Run.FX.append({"type": "thaw", "x": e.x, "y": e.y, "r": 0.0, "c": Color.WHITE, "life": D.THAW, "t": D.THAW, "turn": e.rotation_face + PI / 2, "k": NightFoes.big(e), "tr": {"x": e.x, "y": e.y, "storey": e.storey}})
	for h in threads: if is_same(h.by, e): _cut(h, "melted")


static func thaw(ci: CanvasItem, f: Dictionary) -> void:
	var age: float = f.life - f.t
	var b := ForgeFoes.book("frostworm")
	var from := ForgeFoes.cell("frostworm", ForgeFoes.at("frostworm", "melt", age))
	var k: float = T / float(b.px) * f.k
	_hole(ci, Vector2(f.x, f.y), f.turn, f.k, 1.0, 1 - smoothstep(.6, 1.2, age))
	ci.draw_set_transform(Vector2(f.x, f.y) + Vector2(0, -D.HOLE * f.k).rotated(f.turn), f.turn, Vector2.ONE * k)
	ci.draw_texture_rect_region(ForgeFoes.pic("frostworm"), Rect2(-from.size / 2, from.size), from, Color(1, 1, 1, 1 - smoothstep(f.life - .5, f.life, age)))
	ci.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- the icicle spider

static func _mine(e: Enemy, home := false) -> Array: return threads.filter(func(h): return h.end == "" and is_same(h.by, e) and h.home == home)


static func _spider(e: Enemy, dt: float, zone: Zone, Q: Body) -> bool:
	if not e.act.laid:
		e.act.laid = true
		_web(e, zone)
	var clip: String = e.act.do
	if StoneArt.dazed(e):
		NightFoes.drop(e)
		e.move(dt, Vector2.ZERO, zone)
		return true
	var f := Combat.speed_factor(e, true)
	var dv := Q.position - e.position
	var d := maxf(1, dv.length())
	e.act.t += dt
	var t: float = e.act.t
	var v := Vector2.ZERO
	match clip:
		"hang":
			if (d < D.DROPS and Q.hp > 0 and Storeys.together(e, Q)) or e.hp < e.max or caught():
				e.aggro = true
				_to(e, "fall")
				Run.txt(e.x, e.y - 40, "!", "#ffd76a", true)
			return true
		"fall":
			if t >= D.FALLS:
				_to(e, "")
				Sound.play("step", e.position, 2, .7)
			return true
		"":
			if not e.aggro or Q.hp <= 0 or not Storeys.together(e, Q): return false
			var sees := absf(Heights.level(zone, e.position) - Heights.level(zone, Q.position)) < .1 and Sight.clear_line(e.position, Q.position)
			var prey := Q == Run.P and caught()
			e.act.next -= dt * (1.0 if f > 0 else 0.0)
			if sees and f > 0 and (d < D.NEAR_FREE or prey and d < D.TEETH + 4): _bites(e, dv.angle())
			elif prey: v = Creatures.steer(e, dv / d, zone) * e.sp * D.RUSH * f
			elif sees and e.act.next <= 0 and d < 330 and d > 110 and f > 0 and _mine(e).size() < D.THREADS: _to(e, "weave")
			elif d > D.KEEPS * 1.25 or not sees:
				var way := dv / d
				if Heights.has(zone) and (not sees or Heights.step(zone, e.position, e.position + way * 40) != 0):
					var by := Heights.toward_player(zone, e.position)
					if by != Vector2.ZERO: way = by
				v = Creatures.steer(e, way, zone) * e.sp * f
			elif d < D.KEEPS * .7: v = Creatures.steer(e, -dv / d, zone) * e.sp * .8 * f
			else: v = Creatures.steer(e, (dv / d).orthogonal() * e.act.side, zone) * e.sp * .6 * f
		"weave":
			if t - dt < D.SPINS * .5 and t >= D.SPINS * .5: _weave(e, zone, Q)
			if t >= D.SPINS:
				e.act.next = D.WEAVES
				if randf() < .4: e.act.side = -e.act.side
				_to(e, "")
		"warn", "bite":
			var s = e.act.tele
			if s != null and s.t > .25 and not s.has("stray"):
				e.cast_ang = lerp_angle(e.cast_ang, dv.angle(), 1 - exp(-dt * 6))
				var to: Vector2 = e.position + Vector2.from_angle(e.cast_ang) * D.TEETH * NightFoes.big(e)
				s.merge({"x": e.x, "y": e.y, "x2": to.x, "y2": to.y}, true)
			if clip == "warn" and (s == null or s.t <= NightFoes.strikes("icespider", "bite")): _to(e, "bite")
			elif clip == "bite" and t >= ForgeFoes.length("icespider", "bite"):
				e.act.tele = null
				_to(e, "off")
		"off":
			v = Creatures.steer(e, -dv / d, zone) * e.sp * f
			if t >= D.AFTER: _to(e, "")
	e.act.ph += dt * clampf(v.length() / 90.0, .3, 2.0)
	e.move(dt, v, zone)
	return true


static func _bites(e: Enemy, ang: float) -> void:
	_to(e, "warn")
	Dress.strikes(e)
	e.cast_at = Run.time
	e.cast_len = D.BITES
	e.cast_ang = ang
	var to: Vector2 = e.position + Vector2.from_angle(ang) * D.TEETH * NightFoes.big(e)
	NightFoes.mark(e, {"kind": "line", "t": D.BITES, "el": "frost", "form": "strike", "dmg": NightFoes.dmg_of(e)}).merge({"x2": to.x, "y2": to.y, "w": D.JAW * NightFoes.big(e)}, true)


# ---------------------------------------------------------------- its threads

static func _ends(h: Dictionary) -> Array:
	var u := Vector2.from_angle(h.a) * .9 * T * D.LONG
	return [h.p - u, h.p + u]


## Those already there round its tree, at different distances.
static func _web(e: Enemy, zone: Zone) -> void:
	var from := randf() * TAU
	for i in D.HOME:
		for k in 8:
			var u := Vector2.from_angle(from + TAU * i / D.HOME + k * .2)
			var p: Vector2 = e.position + u * (105 + 28 * (i % 2))
			if _room(zone, p, u.angle() + PI / 2):
				_lay(e, p, u.angle() + PI / 2, INF)
				break


static func _room(zone: Zone, p: Vector2, a: float) -> bool:
	for q in _ends({"p": p, "a": a}) + [p]:
		if zone.bad_step(q, 6) or Heights.has(zone) and absf(Heights.level(zone, q) - Heights.level(zone, p)) > .1: return false
	return not threads.any(func(h): return h.end == "" and h.p.distance_to(p) < 52)


## Across the way between the two of you, never under your feet.
static func _weave(e: Enemy, zone: Zone, Q: Body) -> void:
	var dv := Q.position - e.position
	var d := dv.length()
	# (ahead of you, if you are walking somewhere)
	var go := Q.velocity.normalized() if Q.velocity.length() > 40 and randf() < .6 else -dv / maxf(d, 1)
	for k in 6:
		var u := go.rotated((randf() - .5) * (.6 + k * .5))
		var p := Q.position + u * (78 + 7 * k)
		if _room(zone, p, u.angle() + PI / 2): return _lay(e, p, u.angle() + PI / 2, D.LASTS)


static func _lay(e: Enemy, p: Vector2, a: float, left: float) -> void:
	_n += 1
	var h := {"p": p, "a": a, "t": 0.0 if left < INF else 9.0, "left": left, "by": e, "home": left == INF, "end": "", "gone": 0.0, "e": null}
	h.e = Spire._stand_in(world, p, .55, "icethread-%d" % _n)
	threads.append(h)
	if left < INF: Sound.play("hit_frost", p, -12, 1.7)


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("icethread-")
static func hit(e: Enemy, el: String) -> void:
	for h in threads: if is_same(h.e, e) and h.end == "": _undone(h, el)


## Your magic breaks it, whatever it is made of, and that is one way of getting round it.
static func _undone(h: Dictionary, el: String) -> void:
	_cut(h, "melted" if el in ["fire", "steam"] else "broken")
	if h.t >= D.GROWS and h.p.distance_to(Run.P.position) < 260: Bestiary.faced("icespider", "frost", "trap", BestiaryData.DODGE)


static func _cut(h: Dictionary, how: String) -> void:
	if h.end != "": return
	h.merge({"end": how, "gone": 0.0}, true)
	Sound.play("hit_frost" if how == "broken" else "hit_water", h.p, -9, 1.9)
	if is_instance_valid(h.e):
		Run.E.erase(h.e)
		h.e.queue_free()
	h.e = null


## A spell of yours lands.
static func lands(p: Vector2, el: String) -> void:
	for h in threads:
		if h.end != "": continue
		var q := _ends(h)
		if Geometry2D.get_closest_point_to_segment(p, q[0], q[1]).distance_to(p) < 34: _undone(h, el)


static func update(dt: float) -> void:
	var P := Run.P
	held = maxf(0, held - dt) if P.hp > 0 else 0.0
	if threads.is_empty(): return
	for h in threads:
		h.t += dt
		if h.end != "":
			h.gone += dt
			continue
		h.left -= dt
		if h.left <= 0 or not is_instance_valid(h.by): _cut(h, "melted")
		if h.end != "" or h.t < D.GROWS: continue
		var q := _ends(h)
		for p in Run.PR:
			if p.team == "player" and h.end == "" and Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.y), q[0], q[1]).distance_to(Vector2(p.x, p.y)) < p.r + 5: _undone(h, p.el)
		if h.end != "" or P.hp <= 0 or Geometry2D.get_closest_point_to_segment(P.position, q[0], q[1]).distance_to(P.position) > 9: continue
		if Storeys.on() and not Storeys.reaches(maxi(0, h.by.storey), P): continue
		if P.iframes > 0:
			# (a dash goes through it)
			_cut(h, "broken")
			Combat.dodged("frost", "trap", true, "icespider")
		elif Combat.warm(P):
			_cut(h, "melted")
			Artifacts.breathes()
		else: _catch(h)
	threads = threads.filter(func(h): return h.end == "" or h.gone < 1.6)


static func _catch(h: Dictionary) -> void:
	_cut(h, "broken")
	held = D.HOLDS
	Sound.play("hit_frost", Run.P.position, 0, 1.3)
	Run.txt(Run.P.x, Run.P.y - 30, "Caught", MagicData.ELEMENTS.frost.c, true)
	Bestiary.faced("icespider", "frost", "trap", BestiaryData.HIT)
	Bestiary.touched({"by": h.by, "who": "icespider"})
	var k := 1.5 * (1 + Rules.race_fx("hitLearn"))
	for id in ["frost", "trap"]: Combat.learn_by_facing(id, k)
	if is_instance_valid(h.by) and h.by.hp > 0:
		h.by.aggro = true
		if h.by.act.do == "off": _to(h.by, "")


## Seen better with some light on them; never quite invisible.
static func draw_threads(ci: CanvasItem) -> void:
	for h in threads:
		if Run.P.position.distance_to(h.p) > 900: continue
		var clip := "grow" if h.t < D.GROWS else "idle"
		var a := 1.0
		if h.end != "":
			clip = h.end
			a = 1 - smoothstep(.7, 1.6, h.gone)
		else: a = lerpf(.5, 1.0, smoothstep(.05, .5, Sight.lit(h.p)))
		if h.left < 1 and h.end == "": a *= .5 + .5 * h.left
		var n := ForgeFoes.at("icethread", clip, h.t)
		var from := ForgeFoes.cell("icethread", n)
		var k := T / ForgeFoes.px("icethread")
		ci.draw_set_transform(h.p, h.a, Vector2(k * D.LONG, k))
		ci.draw_texture_rect_region(ForgeFoes.pic("icethread"), Rect2(-from.size / 2, from.size), from, Color(1, 1, 1, a))
		if h.end == "" and h.t > D.GROWS:
			# a glint that runs along it now and then
			var x := fposmod(Run.time * .35 + h.p.x * .01, 1.0) * 3
			if x < 1: ci.draw_circle(Vector2(lerpf(-.85, .85, x) * ForgeFoes.px("icethread"), 4), 7, Color(1, 1, 1, .85 * sin(x * PI)), true, -1, true)
		ci.draw_set_transform(Vector2.ZERO)


## What is round you while it holds you.
static func bound(ci: CanvasItem) -> void:
	if not caught(): return
	var k := minf(1, held / .2)
	var at := Run.P.position
	for i in 3:
		var a := i * 1.1 + .4
		var u := Vector2.from_angle(a)
		var n := u.orthogonal()
		var pts := PackedVector2Array()
		for j in 9:
			var x := j / 4.0 - 1
			pts.append(at + u * x * 19 + n * (sin(x * 3 + i) * 3 + (1 - x * x) * (i - 1) * 7))
		ci.draw_polyline(pts, Color(Color("#2a5a78"), k), 4.2, true)
		ci.draw_polyline(pts, Color(Color("#dff4ff"), k), 2.2, true)


# ---------------------------------------------------------------- how they look

static func now(e: Enemy) -> int:
	var id: String = e.def.id
	var t: float = e.act.t
	var clip: String = e.act.do
	if id == "frostworm":
		match clip:
			"rise", "bite", "hide": return ForgeFoes.at(id, clip, t)
			"warn": return ForgeFoes.at(id, "warn", (Run.time - e.cast_at) / (D.WARN - NightFoes.strikes(id, "bite")) * ForgeFoes.length(id, "warn"))
		return ForgeFoes.at(id, "idle", t)
	match clip:
		"hang", "fall": return ForgeFoes.at(id, "hang", Run.time)
		"weave": return ForgeFoes.at(id, "weave", t)
		"warn": return ForgeFoes.at(id, "warn", t)
		"bite": return ForgeFoes.at(id, "bite", t)
	return ForgeFoes.at(id, "idle", Run.time + e.hx) if StoneArt.dazed(e) or e.velocity.length() < 10 else ForgeFoes.at(id, "walk", e.act.ph)


## The whole of its hole, under it: its front edge comes with each of its pictures, and goes over it.
static func _hole(ci: CanvasItem, at: Vector2, turn: float, k: float, grown: float, a: float) -> void:
	var t := ForgeFoes.pic("frosthole")
	ci.draw_set_transform(at, turn, Vector2.ONE * k * grown * T / ForgeFoes.px("frosthole"))
	ci.draw_texture(t, -t.get_size() / 2, Color(1, 1, 1, a))
	ci.draw_set_transform(Vector2.ZERO)


static func draw_it(e: Enemy, turn: float, up: Vector2) -> void:
	var size := Vector2.ONE * NightFoes.big(e)
	if e.def.id == "frostworm":
		if e.sunk: return
		_hole(e, Vector2.ZERO, turn, size.y, 1.0 if e.act.do != "rise" else smoothstep(0, .25, e.act.t), 1 - smoothstep(.1, .4, e.act.t) if e.act.do == "hide" else 1.0)
		return ForgeFoes.paint(e, e.def.id, now(e), up, turn, size, "", Vector2(0, -D.HOLE * size.y).rotated(turn))
	var high := 0.0
	if e.act.do == "hang": high = 1.0
	elif e.act.do == "fall": high = 1 - pow(clampf(e.act.t / D.FALLS, 0, 1), 2)
	up += Vector2(-6, -38) * high
	if high > 0:
		# (the thread it hangs by, from the branches over it)
		e.draw_line(up, up + Vector2(-5, -70), Color(.16, .35, .47, .9 * high), 2.6, true)
		e.draw_line(up, up + Vector2(-5, -70), Color(.9, .97, 1, high), 1.3, true)
	ForgeFoes.paint(e, e.def.id, now(e), up, turn, size)


static func face(e: Enemy) -> float:
	var clip: String = e.act.do
	if clip in ["warn", "bite"]: return e.cast_ang
	if e.def.id == "frostworm": return e.cast_ang if clip in ["out", "hide"] else e.rotation_face
	if clip == "weave": return (e.position - Run.P.position).angle()      # (its back to you: the thread leaves from behind)
	if clip == "off" and e.velocity.length() > 8: return e.velocity.angle()
	return (StoneArt._whom(e).position - e.position).angle() if e.aggro and Run.P != null else e.velocity.angle() if e.velocity.length() > 8 else e.rotation_face

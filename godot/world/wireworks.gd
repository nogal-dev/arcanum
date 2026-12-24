class_name Wireworks
extends Node2D
## The wire house (docs/capital-trefileria.md; numbers and words in WireData): the workshops' fourth commission, the lance's.
## Three plates on carts have to be pierced in one shot, so that their holes look at each other and a copper wire can run
## through them. You slide a ring along the boards, a string shows where your lance will go, and you put the carts on it.
## Each funnel squeezes the lance: it comes out thinner and flies as far again. The wide plate goes first.
##
## The save: Save.d.wire = {state: "" | "on" | "ready" | "done", round, el, ring, at: [[x, y], ...]} (where your three
## plates stayed). The house stands in the quarter, turned to its street: all in here is reckoned on its floor, as if it stood
## straight (WireData's squares), and there and here go between that and the zone.

static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * WireData.T
static func state() -> String: return _d().state

static var _way := Transform2D.IDENTITY
static func there(p: Vector2) -> Vector2: return _way * p
static func here(p: Vector2) -> Vector2: return _way.affine_inverse() * p
static func me() -> Vector2: return here(Run.P.position)
static func lean() -> float: return _way.get_rotation()
## Where the wire goes over the canal: from the house to its post.
static func cable() -> Array: return [there(sq(WireData.CABLE[0])), sq(WireData.CABLE[1])]


static func _d() -> Dictionary:
	if not Save.d.get("wire") is Dictionary: Save.d.wire = {}
	Save.d.wire.merge({"state": "", "round": 0, "el": "", "ring": 0.0, "at": []})
	Save.d.wire.round = int(Save.d.wire.round)
	return Save.d.wire


static func on() -> bool: return not w.is_empty() and Run.zone != null and Run.zone.id == "workshops"
static func working() -> bool: return not w.is_empty() and (state() == "on" or w.practice)
static func house() -> Rect2: return Rect2(sq(WireData.HOUSE), Vector2(WireData.HOUSE[2], WireData.HOUSE[3]) * WireData.T)
static func inside() -> bool: return house().has_point(me())
static func round_() -> Dictionary: return WireData.ROUNDS[2 if w.practice or state() != "on" else mini(_d().round, 2)]
static func ring() -> Vector2: return Vector2(WireData.RING.x * WireData.T, w.ring)
static func bead() -> Vector2: return sq(round_().bead)
## The height of the string at x.
static func string_y(x: float) -> float:
	var a := ring()
	var b := bead()
	return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
## Where a cart has to be for the string to go through the middle of its plate.
static func due(q: Dictionary) -> float: return string_y(q.p.x + PLATE_X)
static func on_string(q: Dictionary, tol := WireData.TOL) -> bool:
	return absf(due(q) - q.p.y) <= tol and q.p.x > ring().x + 20 and q.p.x < bead().x


# ---------------------------------------------------------------- laying it out

static func lay(_world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != "workshops": return
	var h := Settle.town_house("workshops", "wire")
	_way = Settle.way(h) * Transform2D(0, Vector2(h.x, h.y) - sq(WireData.HOUSE))
	w = {"carts": [], "ring": WireData.RING.first * WireData.T, "practice": false, "shot": {}, "bits": [], "wait": 0.0, "then": "", "said": -9.0, "away": 0.0, "bead": -9.0, "warm": -9.0, "dark": 0.0, "pull": -1.0, "turn": 0.0, "look": Vector2.ZERO, "slid": false, "fog": []}
	if _d().has("run"):
		_d().erase("run")
		_d().state = "ready"
		Commission.ready(WireData.QUEST)
	if state() in ["ready", "done"] and _d().ring > 0: w.ring = float(_d().ring)
	for i in 3: w.carts.append(_cart(zone, i))
	_set_out(false)
	Grip.things.append({"r": 8.0, "at": func() -> Vector2: return there(ring()), "aside": true, "push": false, "pull": false, "say": WireData.RING_SAY,
		"sides": func() -> Array: return [Vector2.RIGHT.rotated(lean())],
		"shift": _slide_ring, "speed": func() -> float: return WireData.RING_PUSH,
		"free": func() -> bool: return working() and _still()})
	for q in DRUMS: Deep._disc(zone, there(sq(q)), 44.0, Zone.L_WALK)      # (the wheels were only drawn)
	var view := Wireworks.new()
	view.name = "Wireworks"
	view.z_index = 1
	view.transform = _way
	zone.add_child(view)
	if state() == "done": _hang(zone)


static func _hang(zone: Zone) -> void:
	if zone.has_node("WireCable"): return
	var c := Cable.new()
	c.name = "WireCable"
	c.z_index = 5
	zone.add_child(c)
	Deep._disc(zone, cable()[1], 11.0, Zone.L_WALK)


static func _cart(zone: Zone, i: int) -> Dictionary:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2.ONE * WireData.CART
	cs.shape = sh
	b.add_child(cs)
	b.rotation = lean()
	zone.add_child(b)
	var q := {"i": i, "size": i, "p": Vector2.ZERO, "to": Vector2.ZERO, "u": 1.0, "body": b, "bolted": false, "here": true, "hole": "", "hot": 0.0, "hop": 0.0, "lit": 0.0, "ice": 0.0, "vines": 0.0, "flash": 0.0, "scuff": 0.0, "from": Vector2.ZERO, "held": false, "way": 0.0, "roll": 0.0}
	Grip.things.append({"r": WireData.CART / 2, "at": func() -> Vector2: return there(q.p), "aside": true, "sides": func() -> Array: return Grip.four_sides().map(func(u): return u.rotated(lean())),
		"half": func(_way: Vector2) -> float: return WireData.CART / 2, "long": func(_way: Vector2) -> float: return WireData.CART / 2 - 12,
		"shift": func(way: Vector2, by: float) -> bool: return _move(q, (way * by).rotated(-lean())),
		"speed": func() -> float: return WireData.PUSH,
		"free": func() -> bool: return working() and _still() and q.here and not q.bolted and q.hot <= 0 and q.u >= 1})
	return q


## Nothing flies, and nothing is being put back.
static func _still() -> bool: return w.shot.is_empty() and w.wait <= 0


## The carts of this round, where they begin. glide: they are wheeled there before your eyes.
static func _set_out(glide: bool) -> void:
	var d := _d()
	var list: Array = round_().carts if working() else WireData.PARKED
	var kept: bool = not working() and d.at.size() == 3
	for q in w.carts: q.here = false
	for i in list.size():
		var it: Array = list[i]
		var q: Dictionary = w.carts[it[0]]
		q.here = true
		q.bolted = it.size() > 3
		q.hole = d.el if kept else ""
		q.hot = 0.0
		q.from = q.p
		q.to = sq([d.at[q.size][0], d.at[q.size][1]]) if kept else sq([it[1], it[2]])
		q.u = 0.0 if glide and q.p != Vector2.ZERO else 1.0
		if q.u >= 1: _put(q, q.to)
	for q in w.carts: q.body.collision_layer = Zone.L_WALK if q.here else 0


static func _put(q: Dictionary, p: Vector2) -> void:
	q.p = p
	q.body.position = there(p)


# ---------------------------------------------------------------- moving things

static func _clear(q: Dictionary, p: Vector2) -> bool:
	var h := Vector2.ONE * (WireData.CART / 2)
	var r := Rect2(p - h, h * 2)
	var f := Rect2(sq([WireData.FLOOR[0], WireData.FLOOR[1]]), sq([WireData.FLOOR[2] - WireData.FLOOR[0], WireData.FLOOR[3] - WireData.FLOOR[1]]))
	if not f.encloses(r): return false
	if working() and r.grow(6).has_point(bead()): return false
	var sh := RectangleShape2D.new()
	sh.size = h * 2 - Vector2.ONE
	var k := PhysicsShapeQueryParameters2D.new()
	k.shape = sh
	k.transform = Transform2D(lean(), there(p))
	k.collision_mask = Zone.L_WALK
	k.exclude = [q.body.get_rid()]
	return Run.zone.get_world_2d().direct_space_state.intersect_shape(k, 1).is_empty()


static func _move(q: Dictionary, by: Vector2) -> bool:
	if not _clear(q, q.p + by): return false
	_put(q, q.p + by)
	q.way = by.angle()
	q.held = true
	return true


static func _slide_ring(way: Vector2, by: float) -> bool:
	var y: float = w.ring + way.rotated(-lean()).y * by
	if y < WireData.RING.from * WireData.T or y > WireData.RING.to * WireData.T: return false
	w.ring = y
	w.slid = true
	return true


## Let go close to the string, a cart finds it by itself; and so does the ring, before a plate that is bolted down.
static func _settle(dt: float) -> void:
	var hand: Dictionary = Grip.held.thing if Grip.pushing() else {}
	for q in w.carts:
		if not q.here: continue
		if q.held and (hand.is_empty() or hand.at.call() != there(q.p)):
			var y := due(q)
			if not on_string(q) or q.bolted: q.held = false
			elif absf(y - q.p.y) < .6:
				q.held = false
				Sound.play("latch", there(q.p), 0, 1.5)
			elif not _clear(q, Vector2(q.p.x, move_toward(q.p.y, y, 40 * dt))): q.held = false
			else: _put(q, Vector2(q.p.x, move_toward(q.p.y, y, 40 * dt)))
		q.lit = move_toward(q.lit, 1.0 if working() and on_string(q) and q.u >= 1 and w.dark <= 0 else 0.0, dt * 5)
	if w.slid and (hand.is_empty() or hand.at.call() != there(ring())):
		w.slid = false
		for q in w.carts:
			if q.here and q.bolted and on_string(q):
				var a := ring()
				var b := bead()
				w.ring = clampf(b.y + (q.p.y - b.y) * (b.x - a.x) / (b.x - q.p.x - PLATE_X), WireData.RING.from * WireData.T, WireData.RING.to * WireData.T)
				Sound.play("latch", there(ring()), 0, 1.5)


# ---------------------------------------------------------------- the shot

## A lance is thrown (Spells._lance): true if it goes through the ring, and then it is ours.
static func takes(el: String, mods: Dictionary, to: Vector2) -> bool:
	if not on() or not working() or not inside(): return false
	var p := me()
	var u := (bead() - ring()).normalized()
	if p.distance_to(ring()) > WireData.NEAR or p.x > ring().x + 4 or absf(u.angle_to(here(to) - p)) > WireData.AIM:
		_shout("ring")
		return false
	if not _still(): return true
	Run.P.position = there(Vector2(minf(p.x, ring().x - 22), lerpf(p.y, w.ring, .8)))
	w.shot = _aim(el, 260.0 / WireData.REACH * (1 + mods.get("range", 0.0)) * (1.3 if Spells.M("lance", "Reach") else 1.0))
	w.fog = []
	for q in w.carts: for k in ["ice", "vines", "scuff"]: q[k] = 0.0      # (nothing left of the last one)
	w.shot.side = [-18, 0, 18] if Spells.M("lance", "Triple") else ([-13, 13] if Spells.M("lance", "Twin") else [0])
	Sound.play("hit_" + el, there(ring()), -5, 1.2)
	return true


## Where it will go, all worked out as it leaves: stops = [{x, q, what}], and how it ends.
static func _aim(el: String, more: float) -> Dictionary:
	var k: Dictionary = WireData.PIERCE.get(el, {})
	var a := ring()
	var b := bead()
	var u := (b - a).normalized()
	var L: float = WireData.REACH * more * k.get("reach", 1.0)
	var out := {"el": el, "a": a, "u": u, "d": 0.0, "hold": 0.0, "n": 0, "stops": [], "end": a.distance_to(b), "why": "bead", "t": 0.0, "over": -1.0}
	var forge := -1.0
	for i in 41:
		var x := lerpf(WireData.FORGE[0], WireData.FORGE[2], i / 40.0) * WireData.T
		if x > a.x and x < b.x and string_y(x) < WireData.FORGE[3] * WireData.T + WireData.EDGE:
			forge = (x - a.x) / u.x
			break
	var list: Array = w.carts.filter(func(q): return q.here and q.p.x > a.x and q.p.x < b.x)
	list.sort_custom(func(p, q): return p.p.x < q.p.x)
	var from := 0.0
	var n := 0
	for q in list + [{}]:
		var off: float = absf(due(q) - q.p.y) if not q.is_empty() else 0.0
		if not q.is_empty() and off > WireData.CART / 2 + 3: continue       # (it goes by)
		var d: float = (q.p.x - a.x) / u.x if not q.is_empty() else out.end
		var mouth := d - WireData.CART * .38 if not q.is_empty() else d
		if forge >= 0 and forge < mouth and forge <= from + L: return _ends(out, forge, "forge")
		if mouth > from + L: return _ends(out, from + L, "short")
		if q.is_empty(): break
		if WireData.NOT.has(el):
			out.first = q
			return _ends(out, minf(from + L, d + 58) if el == "earth" else d + PLATE_X - 6, WireData.NOT[el])      # (as far as the plate; earth goes underneath, and is spent)
		if off > float(k.get("tol", WireData.TOL)): return _ends(out, d - WireData.CART / 2, "side")
		if q.size != n: return _ends(out, mouth, "small")
		out.stops.append({"d": d, "q": q})
		from = d
		n += 1
	if WireData.NOT.has(el): return _ends(out, minf(L, out.end), WireData.NOT[el])
	if n < round_().carts.size(): out.why = "missed"
	return out


static func _ends(out: Dictionary, d: float, why: String) -> Dictionary:
	out.end = d
	out.why = why
	return out


static func _tip(s: Dictionary) -> Vector2: return s.a + s.u * float(s.d)


static func _fly(dt: float) -> void:
	var s: Dictionary = w.shot
	s.t += dt
	if s.over >= 0:
		s.over += dt
		if s.over > .55: w.shot = {}
		return
	if s.hold > 0:
		s.hold -= dt
		if s.hold <= 0: _out(s)
		return
	var next: float = s.stops[s.n].d if s.n < s.stops.size() else s.end
	s.d = minf(next, s.d + WireData.PACE * dt)
	if s.d < next: return
	if s.n < s.stops.size():
		s.hold = WireData.SQUEEZE
		Sound.play("creak", there(_tip(s)), -2, 1.5 + .25 * s.n)
	else: _arrives(s)


## Out of the funnel, thinner and stronger.
static func _out(s: Dictionary) -> void:
	var q: Dictionary = s.stops[s.n].q
	q.hole = s.el
	q.hot = WireData.PIERCE[s.el].get("hot", 0.0)
	q.flash = 1.0
	s.n += 1
	Run.shake = maxf(Run.shake, .14 + .05 * s.n)
	Sound.play("hammer", there(q.p), -2, 1.1 + .25 * s.n)
	Sound.play("hit_" + s.el, there(q.p), -3, .9 + .15 * s.n)
	_spray(q.p + s.u * 20, s.u, 12, Color(MagicData.ELEMENTS[s.el].c).lightened(.25), .5)
	for k in 3: _spray(q.p + s.u * 20, s.u, 4, [Color("#d3d8e2"), Color("#9aa2b2"), Color("#ffd98a")][k], .7)      # (steel, and a few sparks)


static func _arrives(s: Dictionary) -> void:
	s.over = 0.0
	var p := _tip(s)
	var col := Color(MagicData.ELEMENTS[s.el].c)
	match s.why:
		"bead", "missed":
			w.bead = Run.time
			Sound.play("bell", there(p), 0, 2.0)
			if s.why == "bead": return _through(s)
		"short": _spray(p, s.u, 10, col, 1.2)
		"under":
			for q in w.carts: if q.here and absf(due(q) - q.p.y) < WireData.CART * .8 and q.p.x < p.x: q.hop = 1.0
			Sound.play("hit_earth", there(p))
		"drag":
			var q: Dictionary = s.get("first", {})
			if not q.is_empty() and not q.bolted:
				q.from = q.p
				q.to = q.p
				for i in 13: if _clear(q, q.p - s.u * i * 2): q.to = q.p - s.u * i * 2
				q.u = 0.0
				q.scuff = 2.4
			Sound.play("gust", there(p))
		"shatter":
			_spray(p, -s.u, 22, Color("#cdefff"), 1.4)
			if s.has("first"): s.first.ice = 1.0
			Sound.play("hit_frost", there(p))
		"cling":
			if s.has("first"): s.first.vines = 1.0
			Sound.play("hit_plant", there(p))
		"fog":
			for i in 9: w.fog.append({"p": p + Vector2.from_angle(randf() * TAU) * randf() * 16, "v": Vector2.from_angle(randf() * TAU) * randf_range(6, 26), "t": 1.0})
			Sound.play("hit_steam", there(p))
		_:
			_spray(p, -s.u, 22, col.lightened(.2), 1.3)
			_spray(p, -s.u, 8, Color("#ffd98a"), 1.1)
			Run.shake = maxf(Run.shake, .2)
			Sound.play("hammer", there(p), 0, .8)
	w.dark = .7                           # (a plate that is well placed goes out for a moment: that one didn't do)
	_shout({"under": "earth", "drag": "wind", "shatter": "frost", "cling": "plant", "fog": "steam"}.get(s.why, s.why), true)
	w.wait = 1.1
	w.then = "plates"


static func _through(s: Dictionary) -> void:
	_spray(_tip(s), -s.u, 14, Color("#ffe27a"), 1.0)
	Run.shake = maxf(Run.shake, .3)
	if w.practice or _d().round >= 2:
		_shout("done", true)
		w.pull = 0.0
		w.pull_el = s.el
		w.wait = 0.0
		for v in WireData.PULL.values(): w.wait += v
		if not w.practice:                                    # (kept already: whoever leaves while it runs has done it all the same)
			_keep()
			Save.save()
		w.then = "copper"
	else:
		_shout("good", true)
		w.wait = 2.2
		w.then = "round"


static func _keep() -> void:
	var d := _d()
	d.run = true
	d.el = w.pull_el
	d.ring = w.ring
	d.at = w.carts.map(func(q): return [q.p.x / WireData.T, q.p.y / WireData.T])


## What comes after a shot.
static func _next() -> void:
	var d := _d()
	match w.then:
		"plates":
			for q in w.carts: q.hole = ""
		"round":
			d.round += 1
			Commission.say("wiredrawer", WireData.BARKS.round[d.round - 1])
			w.said = Run.time
			_set_out(true)
			Save.save()
		"copper":
			if w.practice:
				w.pull = -1.0
				for q in w.carts: q.hole = ""
			else:
				d.erase("run")
				d.state = "ready"
				w.pull = -1.0
				Commission.ready(WireData.QUEST)
	w.then = ""


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	for b in w.bits:
		b.p += b.v * dt
		b.v *= exp(-3.6 * dt)
		b.a += b.s * dt
		b.t -= dt
	w.bits = w.bits.filter(func(b): return b.t > 0)
	for f in w.fog:
		f.p += f.v * dt
		f.t -= dt * .5
	w.fog = w.fog.filter(func(f): return f.t > 0)
	for q in w.carts:
		q.hot = maxf(0, q.hot - dt)
		q.hop = maxf(0, q.hop - dt * 2.2)
		q.ice = maxf(0, q.ice - dt * .5)
		q.vines = maxf(0, q.vines - dt * .7)
		q.flash = maxf(0, q.flash - dt * 4)
		q.roll += wrapf(q.way - q.roll, -PI / 2, PI / 2) * minf(1, dt * 9)      # (its wheels turn the way it is pushed; either end first)
		q.scuff = maxf(0, q.scuff - dt * .6)
		if q.u < 1:
			q.u = minf(1, q.u + dt * 1.1)
			if q.p.distance_to(q.to) > 2: q.way = (q.to - q.p).angle()
			_put(q, (q.from as Vector2).lerp(q.to, smoothstep(0, 1, q.u)))
		if q.here and q.hot > 0 and working() and me().distance_to(q.p) < 52 and Run.time - w.warm > 2.5:
			w.warm = Run.time
			Run.txt(there(q.p).x, there(q.p).y - 40, T(WireData.HOT), "#ff9a6a")
	w.dark = maxf(0, w.dark - dt)
	if w.pull >= 0:
		_draws(dt)
		var o := me() - ring()             # (out of the way of the copper)
		if w.pull < 1.8 and o.x < 14 and o.x > -110 and absf(o.y) < 40: Run.P.position = there(Vector2(me().x, move_toward(me().y, w.ring + (-41 if w.ring > 89.4 * WireData.T else 41), 190 * dt)))
	var far := (house().get_center() - me()).rotated(lean())          # (both wheels in sight while the copper runs)
	w.look = (w.look as Vector2).lerp(far if w.pull >= 0 and house().grow(150).has_point(me()) else LOOK.rotated(lean()) if working() and me().distance_to(ring()) < 230 else Vector2.ZERO, 1 - exp(-2.5 * dt))
	if not w.shot.is_empty(): _fly(dt)
	elif w.wait > 0:
		w.wait -= dt
		if w.wait <= 0: _next()
	if not working():
		for q in w.carts: q.lit = 0.0
		return
	_settle(dt)
	# gone from the house for a while, everything goes back to where the round began
	w.away = 0.0 if house().grow(60).has_point(me()) else w.away + dt
	if w.away > 1.5 and w.shot.is_empty() and w.pull < 0:
		w.away = -1e9
		w.practice = false
		w.wait = 0.0
		w.then = ""
		w.pull = -1.0
		_set_out(false)


## The copper as it runs: its end rings at each plate, the wheels are heard to turn, and the bar's skin comes off in flakes.
static func _draws(dt: float) -> void:
	var p := WireData.PULL
	var was := _pulled(w.pull)
	var t0: float = w.pull
	w.pull += dt
	var is_ := _pulled(w.pull)
	var plates := _by_x()
	var far := 0.0
	for i in plates.size() + 1:
		far += is_.pts[i].distance_to(is_.pts[i + 1])
		if i == 0: continue
		var q: Dictionary = plates[i - 1]
		var at: Vector2 = q.p + Vector2(PLATE_X, 0)
		if was.hi < far and is_.hi >= far:
			q.flash = .6
			Sound.play("latch", there(at), -1, 1.1 + .25 * i)
			_spray(at, Vector2.RIGHT, 5, COPPER, .7)
		if is_.u > 0 and is_.lo < far and randf() < dt * WireData.FLAKES[q.size] * .5:
			var side := 1 if randf() < .5 else -1
			w.bits.append({"p": at + Vector2(-5, side * 4), "v": Vector2(randf_range(-50, 25), side * randf_range(70, 130)), "a": randf() * TAU, "s": randf_range(-12, 12), "t": .55, "c": SKIN.lerp(COPPER, randf() * .7), "r": randf_range(1.4, 2.8)})
	var end := sq(DRUMS[1])
	var over: float = p.through + p.hook + p.wind + p.tail
	if t0 < p.through and w.pull >= p.through: Sound.play("latch", there(end), 1, 1.0)
	if int(was.left * WireData.TURNS[0] * 2 + .01) != int(is_.left * WireData.TURNS[0] * 2 + .01): Sound.play("creak", there(sq(DRUMS[0])), -8, .8)
	if int(was.u * WireData.TURNS[1]) != int(is_.u * WireData.TURNS[1]): Sound.play("latch", there(end), -11, 2.1)
	if t0 < over and w.pull >= over: Sound.play("bell", there(end), -5, 1.7)


## Soft at both ends, even in between.
static func _even(x: float) -> float:
	var a := .14
	if x < a: return x * x / (2 * a * (1 - a))
	if x > 1 - a: return 1 - (1 - x) * (1 - x) / (2 * a * (1 - a))
	return (x - a / 2) / (1 - a)


## Where a line from `to` touches a wheel wound as far as r.
static func _touch(c: Vector2, to: Vector2, r: float, side: int) -> Vector2:
	return c + Vector2.from_angle((to - c).angle() + side * acos(minf(1, r / c.distance_to(to)))) * r


## The copper t seconds after it is hooked: the points it goes by, from which (lo) to which (hi) of its way there is any,
## how much is left on the thick wheel and how much the small one has taken up (u), and how far out each is wound.
static func _pulled(t: float) -> Dictionary:
	var p := WireData.PULL
	var wind: float = p.wind + p.tail
	var u := _even(clampf((t - p.through - p.hook) / wind, 0, 1))
	var spent := _even(p.wind / wind)
	var out := {"u": u, "left": 1 - minf(1, u / spent)}
	out.ra = 12 + 10 * WireData.TURNS[0] * out.left
	out.rb = 11 + 2.9 * WireData.TURNS[1] * u
	var end := sq(WireData.ROUNDS[2].bead)
	out.pts = [_touch(sq(DRUMS[0]), ring(), out.ra, 1), ring()]
	for q in _by_x(): out.pts.append(q.p + Vector2(PLATE_X, 0))
	out.pts.append(end)
	out.pts.append(_touch(sq(DRUMS[1]), end, out.rb, -1))
	var long := 0.0
	for i in out.pts.size() - 1: long += out.pts[i].distance_to(out.pts[i + 1])
	out.hi = 14 + (long - 14) * _even(clampf(t / p.through, 0, 1))
	out.lo = long * maxf(0, u - spent) / (1 - spent)
	return out


static func _shout(what: String, now := false) -> void:
	if not now and Run.time - w.said < 2.2: return
	w.said = Run.time
	Commission.say("wiredrawer", WireData.BARKS[what][randi() % WireData.BARKS[what].size()])


static func look_away() -> Vector2: return w.get("look", Vector2.ZERO)


static func _spray(p: Vector2, u: Vector2, n: int, c: Color, wide := 1.1) -> void:
	for k in n: w.bits.append({"p": p, "v": u.rotated(randf_range(-wide, wide)) * randf_range(60, 300), "a": randf() * TAU, "s": randf_range(-9, 9), "t": randf_range(.35, .8), "c": c.darkened(randf() * .25), "r": randf_range(2, 5)})


# ---------------------------------------------------------------- the talk

static func now() -> String: return WireData.NOW.get(state(), Quests.def(WireData.QUEST).desc)
static func home(id: String) -> Variant: return there(sq(WireData.YORRE)) if id == "wiredrawer" and working() else null
static func facing(id: String) -> Variant:
	if id != "wiredrawer" or not working(): return null
	return ((_tip(w.shot) if not w.shot.is_empty() else ring()) - sq(WireData.YORRE)).angle() + lean()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not on() or id != "wiredrawer": return {}
	var d := _d()
	if Karma.hostile("workshops"): return Quests._say(n, T(WireData.COLD), [{"label": T("Leave"), "fn": close}])
	var bye := [{"label": T("Farewell"), "fn": close}]
	var take := {"label": T(WireData.TAKE), "fn": func():
		begin()
		close.call()}
	match d.state:
		"":
			if not Rules.unlocked("lance"): return Quests._say(n, T(WireData.NEED), bye)
			if not WireData.PIERCE.keys().any(func(el): return Rules.unlocked(el)): return Quests._say(n, T(WireData.NEED_PIERCE), bye)
			return Quests._say(n, T(WireData.ASK), [take, {"label": T(WireData.HOW), "fn": func():
				Run.dialog_next = Quests._say(n, T(WireData.TOLD), [take, {"label": T("Not now"), "fn": close}])
				reopen.call()}, {"label": T("Not now"), "fn": close}])
		"on": return Quests._say(n, T(WireData.WORKING), [{"label": T("On my way"), "fn": close}, {"label": T(WireData.HOW), "fn": func():
			Run.dialog_next = Quests._say(n, T(WireData.TOLD), [{"label": T("On my way"), "fn": close}])
			reopen.call()}, {"label": T(WireData.AGAIN), "fn": func():
				if _still():
					_set_out(true)
					_shout("back", true)
				close.call()}])
		"ready": return Quests._say(n, T(WireData.DONE_ASK).format({"mark": T(WireData.MARK[d.el])}), [{"label": T(WireData.LEARN).format({"xp": Quests.def(WireData.QUEST).xp}), "fn": func():
			d.state = "done"
			Commission.finish(WireData.QUEST, "lance", WireData.LEARNED)
			_hang(Run.zone)
			close.call()}])
		"done": return Quests._say(n, Commission.chat(id, WireData.AFTER), [{"label": T(WireData.PRACTISE), "fn": func():
			practise()
			close.call()}] + bye)
	return {}


static func begin() -> void:
	var d := _d()
	d.state = "on"
	d.round = 0
	Commission.start(WireData.QUEST)
	_set_out(true)
	_shout("start", true)


static func practise() -> void:
	w.practice = true
	w.away = 0.0
	w.pull = -1.0
	_set_out(true)
	_shout("practise", true)


# ---------------------------------------------------------------- how it looks

const INK := Color("#18141a")
const BRASS := Color("#d9a441")
const COPPER := Color("#d07f45")
const SKIN := Color("#8a5136")                  # the bar's skin, before the first plate
const LOOK := Vector2(150, 0)
const DRUMS := [[96.0, 90.0], [114.0, 90.0]]     # the two wheels of the house's picture
const DRUM := 40.0                              # and what turns of them
const DIR := "res://assets/wire/"                # its things (tools/carto/wire.py), 3 px a unit
const PLATE_X := 9.0                            # where the plate stands, from the middle of the cart
## Each plate's half width across the throat, by size (as in wire.py).
const THROAT := [9.6, 5.4, 2.4]
## And half the hole that is left in it, by size: what the copper fills.
const HOLE := [3.5, 2.6, 1.75]

static var _tex := {}
static var _at := {}
var _pic: Texture2D = null

## One of its pictures with its middle at p.
static func pic(c: CanvasItem, name: String, p: Vector2, mod := Color.WHITE, turn := 0.0) -> void:
	if _at.is_empty(): _at = JSON.parse_string(FileAccess.get_file_as_string(DIR + "art.json"))
	if not _tex.has(name): _tex[name] = load(DIR + name + ".webp")
	if turn != 0: c.draw_set_transform(p, turn)
	c.draw_texture_rect(_tex[name], Rect2((p if turn == 0 else Vector2.ZERO) + Vector2(_at[name][0], _at[name][1]), _tex[name].get_size() / 3.0), false, mod)
	if turn != 0: c.draw_set_transform(Vector2.ZERO)


## The slant of the string: the ring turns with it, and so do the sights it goes through.
static func slant() -> float: return (sq(WireData.ROUNDS[2].bead) - ring()).angle() if not working() else (bead() - ring()).angle()


func _ready() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if not Wireworks.on() or get_parent().is_queued_for_deletion() or Run.P == null or not Wireworks.house().grow(700).has_point(Wireworks.me()): return
	var W := Wireworks.w
	var s: Dictionary = W.shot
	Wireworks.pic(self, "boards", Wireworks.sq([WireData.BOARDS[0], WireData.BOARDS[1]]))
	Wireworks.pic(self, "slider", Wireworks.ring())
	for q in W.carts: if q.here and q.scuff > 0: _scuff(q)
	if not s.is_empty() and s.el == "earth": _crack(s)
	if not s.is_empty() and s.el == "steel":                 # transmuted: a circle on the floor where it leaves, and one under each cart it opens
		var a: float = 1.0 if s.over < 0 else 1 - s.over / .55
		_circle(s.a - s.u * 6, 30, a)
		for k in s.n: _circle(s.stops[k].q.p, 38, a)
	for q in W.carts: if q.here: _bed(q)
	if Wireworks.working(): _stand()
	var mine: bool = Wireworks.state() in ["ready", "done"] and not W.practice
	var run := Wireworks._pulled(1e6 if Wireworks.state() == "ready" else W.pull)
	for q in W.carts: if q.here: _flakes(q, 1.0 if mine else minf(1, run.u * 1.25))
	_copper(run, mine)
	if not s.is_empty() and s.el != "earth": _lance(s)
	for q in W.carts: if q.here: _funnel(q)
	if Wireworks.working(): _string(W)
	Wireworks.pic(self, "hoop", Wireworks.ring(), Color.WHITE, Wireworks.slant())
	var u := Vector2.from_angle(Wireworks.slant())
	if not s.is_empty(): if s.el not in ["earth", "plant"] and s.d > 24: _mouth(s)
	if s.is_empty() and W.pull < 0 and Wireworks.working(): _thread(Wireworks.ring() + u * 11, Wireworks.ring() + u * 24)
	var to_ring: float = run.pts[0].distance_to(run.pts[1])
	if W.pull >= 0 and run.hi > to_ring + 26 and run.lo < to_ring - 26: for v in [(run.pts[2] - run.pts[1]).normalized(), (run.pts[0] - run.pts[1]).normalized()]:
		_bar(Wireworks.ring() + v * 11, Wireworks.ring() + v * 23, 8.8, true)
		_bar(Wireworks.ring() + v * 11, Wireworks.ring() + v * 26, 8.8, false, SKIN)
	for b in W.bits:
		var pts := PackedVector2Array()
		for k in 4: pts.append(Vector2.from_angle(k * TAU / 4) * b.r * (1.0 if k % 2 else .55))
		draw_set_transform(b.p, b.a)                             # (so small and so far from the map's corner, it can't be cut into triangles in place)
		draw_colored_polygon(pts, Color(b.c, minf(1, b.t * 3)))
	draw_set_transform(Vector2.ZERO)
	for f in W.fog: for k in 3: draw_circle(f.p, (10 + 34 * (1 - f.t)) * (1 - k * .28), Color(.93, .95, .96, .2 * minf(1, f.t * 2)))


## The lance as it is seen in the mouth of the ring, that is cut on the slant.
func _mouth(s: Dictionary) -> void:
	var a: float = (1.0 if s.over < 0 else 1 - s.over / .55) * {"wind": .35, "steam": .4, "sand": .75}.get(s.el, 1.0)
	var col := _hue(s.el)
	var n: Vector2 = s.u.orthogonal()
	for k in 3:
		var w: float = [10.0, 6.8, 3.2][k]
		var pts := PackedVector2Array()
		for i in 13: pts.append(s.a + s.u * (17 - 7.6 * cos((i / 12.0 - .5) * PI) * (1 - k * .12)) + n * lerpf(-w, w, i / 12.0))
		pts.append_array([s.a + s.u * 24 + n * w, s.a + s.u * 24 - n * w])
		_soft(pts, Color([col.darkened(.12), col.lightened(.18), col.lightened(.62)][k], a))


func _stand() -> void:
	var b := Wireworks.bead()
	if Wireworks.round_().bead[0] < 112: Wireworks.pic(self, "trestle", b + Vector2(17, 0))
	else: Wireworks.pic(self, "trestle-up", b)      # (no room beside it: the wheel)


## The string from the ring to the bead, over everything: it is where your lance will go.
func _string(W: Dictionary) -> void:
	var a := Wireworks.ring()
	var b := Wireworks.bead()
	var hum: float = clampf(1 - (Run.time - W.bead) / 1.6, 0, 1)
	if W.shot.is_empty() and W.pull < 0:
		draw_line(a + Vector2(2, 5), b + Vector2(2, 5), Color(0, 0, 0, .16), 2.4, true)
		_thread(a, b)
	for q in W.carts: if q.here and q.lit > 0 and q.hole == "": Wireworks.pic(self, "sight-lit", q.p + Vector2(PLATE_X, 0), Color(1, 1, 1, q.lit), Wireworks.slant())
	if hum > 0: for k in 3: draw_arc(b, 9 + (1 - hum) * 40 + k * 7, 0, TAU, 32, Color(1, .86, .45, hum * (.5 - k * .14)), 2.5, true)
	Wireworks.pic(self, "bead", b + Vector2(0, sin(Run.time * 46) * 3 * hum))


func _thread(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, Color(INK, .75), 3.2, true)
	draw_line(a, b, Color("#f3e9cf"), 1.7, true)


func _bed(q: Dictionary) -> void:
	var up: float = sin(q.hop * PI) * 9
	if not q.bolted: Wireworks.pic(self, "cart-shadow", q.p + Vector2(3, 4) + Vector2(up, up) * .6)
	if q.lit > 0: Wireworks.pic(self, "glow-bolted" if q.bolted else "glow", q.p, Color(1, 1, 1, q.lit * .62))
	if not q.bolted: for s in [Vector2(-13, -23.4), Vector2(13, -23.4), Vector2(-13, 23.4), Vector2(13, 23.4)]: Wireworks.pic(self, "wheel", q.p + s - Vector2(0, up), Color.WHITE, q.roll + .0001)
	Wireworks.pic(self, "bolted" if q.bolted else "bed", q.p - Vector2(0, up))
	Wireworks.pic(self, "way%d" % q.size, q.p - Vector2(0, up))


## Two steel cheeks that close toward the plate. They stand higher than the way through: a lance passes between them.
func _funnel(q: Dictionary) -> void:
	var p: Vector2 = q.p - Vector2(0, sin(q.hop * PI) * 9)
	var h := WireData.CART / 2
	var t: float = THROAT[q.size]
	var red: float = clampf(q.hot / 4.0, 0, 1)
	Wireworks.pic(self, "funnel%d%s" % [q.size, "" if q.hole == "" else "-open"], p)
	if q.hole == "": Wireworks.pic(self, "sight", p + Vector2(PLATE_X, 0), Color.WHITE, Wireworks.slant() * q.lit)
	else:
		_mark(q.hole, p + Vector2(PLATE_X, 0), t, HOLE[q.size])
		if red > 0: for s in [-1, 1]:                         # (red hot, and the steel beside it)
			for k in 8: draw_circle(p + Vector2(PLATE_X, s * (t + 2)), 11 - k * 1.3, Color(1, .34 + k * .065, .08 + k * .03, red * .1), true, -1, true)
			draw_line(p + Vector2(PLATE_X, s * HOLE[q.size]), p + Vector2(PLATE_X, s * (t + 2.8)), Color(Color("#ff7a2a"), red), 4.2, true)
			draw_line(p + Vector2(PLATE_X, s * HOLE[q.size]), p + Vector2(PLATE_X, s * (HOLE[q.size] + 1.6)), Color(Color("#ffd27a"), red), 4.2, true)
	if q.flash > 0: for k in 8: draw_circle(p + Vector2(PLATE_X + 3, 0), (15 - k * 1.8) * (1.3 - q.flash * .5), Color(Color(MagicData.ELEMENTS[q.hole if q.hole != "" else "steel"].c).lightened(.2 + k * .1), q.flash * .15), true, -1, true)
	if q.vines > 0: _grip(p, t, minf(1, q.vines * 2.2))
	if q.ice > 0:
		var k0: float = minf(1, q.ice * 2)
		for k in 7:
			var y := (k - 3) / 3.0 * (t + 2)
			var tip := Vector2(p.x - 10 - 8 * Effects.hh(k * 5.1), p.y + y * 1.25)
			draw_colored_polygon(PackedVector2Array([Vector2(p.x + 6, p.y + y - 2.6), tip, Vector2(p.x + 6, p.y + y + 2.6)]), Color(Color("#d9f4ff").lerp(Color("#8fd0ee"), Effects.hh(k * 2.3)), k0))


## Vines that have come as far as the plate, and hold on to both cheeks.
func _grip(p: Vector2, t: float, a: float) -> void:
	for k in 6:
		var s := -1.0 if k % 2 else 1.0
		var line := PackedVector2Array()
		for i in 13:
			var u := i / 12.0
			line.append(p + Vector2(9 - k * 2.6 - 4 * sin(u * 4.2 + k), s * lerpf(0, 21 + k % 3 * 2, minf(1, u * 1.25)) + s * 3 * sin(u * 6 + k)))
		for i in 4: line.append(line[-1] + Vector2(-1.8 - i * .4, -s * (i - .6) * 1.7))      # (its end curls round the edge)
		draw_polyline(line, Color(INK, a), 5.4, true)
		draw_polyline(line, Color(Color("#5fa84c") if k % 3 else Color("#7cc25e"), a), 3.0, true)
		for i in [4, 8]:
			var l: Vector2 = line[i]
			draw_set_transform(l + Vector2(3.4 * s, -1), .7 * s + k)
			draw_colored_polygon(PackedVector2Array([Vector2(-4.4, 0), Vector2(0, -2.6), Vector2(5, 0), Vector2(0, 2.6)]), Color(INK, a))
			draw_colored_polygon(PackedVector2Array([Vector2(-3.2, 0), Vector2(0, -1.6), Vector2(3.6, 0), Vector2(0, 1.6)]), Color(Color("#a4dc7a"), a))
			draw_set_transform(Vector2.ZERO)


## Where the wind dragged it: four dark lines on the floor behind its wheels.
func _scuff(q: Dictionary) -> void:
	var a: float = minf(1, q.scuff) * .4
	var u: Vector2 = q.p - q.from
	if u.length() < 2: return
	for s in [-1, 1]: for x in [-15, 15]: for k in 3:              # (they begin faint, and end under the wheel)
		var o := Vector2(x, s * 23)
		draw_polyline_colors(PackedVector2Array([q.from + o - u * .5, q.from + o + u * .4, q.p + o]), PackedColorArray([Color(.05, .04, .05, 0), Color(.05, .04, .05, a * .3), Color(.05, .04, .05, a * .45)]), 5.5 - k * 1.8, true)


## What each element leaves on the two ends of the plate, and on the steel beside them. c: the middle of the hole.
func _mark(el: String, c: Vector2, t: float, hole: float) -> void:
	for s in [-1, 1]:
		var tip := c + Vector2(0, s * hole)
		match el:
			"fire":                                          # (the colours steel takes when it has been hot, and a lip that ran)
				for k in 4: draw_line(tip + Vector2(-2.2, s * (1.2 + k * 1.2)), tip + Vector2(2.2, s * (1.2 + k * 1.2)), [Color("#e8b860"), Color("#b8607c"), Color("#6a5cae"), Color("#7fa6cc")][k], 1.3, true)
				draw_line(tip + Vector2(-2.6, s * .3), tip + Vector2(2.8, s * .3), Color("#6b3a22"), 1.6, true)
				for k in 3: draw_circle(c + Vector2(4, s * (t + 3)), 6.5 - k * 2, Color(.36, .2, .42, .13), true, -1, true)
			"water":                                         # (polished, and wet: flat drops lying on it)
				draw_line(tip + Vector2(-2, s * .5), tip + Vector2(2, s * .5), Color("#fbfdff"), 1.6, true)
				for k in (3 if s > 0 else (1 if t < 3 else 2)): _drop(c + Vector2([-5.6, -11.4, -17.0][k] + Effects.hh(k * 3.3 + s) * 1.6, s * (t + 4.5 + Effects.hh(k * 5.9 + s) * 4)), 2.6 + Effects.hh(k * 2.1 + s) * 1.4)
			"sand":                                          # (worn thin, with grains left about)
				draw_line(tip + Vector2(-1.6, s * .4), tip + Vector2(1.6, s * .4), Color("#e3dccb"), 1.8, true)
				for k in 16: draw_circle(c + Vector2(-19 + Effects.hh(k * 3.1 + s) * 27, s * (t + 2.4 + Effects.hh(k * 7.7 + s) * 7)), .9, Color("#ead6a4") if k % 3 else Color("#75695a"), true, -1, true)
			"lightning":                                     # (burnt black)
				for k in 5: draw_circle(tip + Vector2(0, s * 6), 5.6 - k * .9, Color(.07, .05, .08, .2), true, -1, true)
				draw_line(tip + Vector2(0, s * .4), tip + Vector2(0, s * 2.6), Color("#2a2630"), 4, true)
			"steel":                                         # (it opened by itself: a smooth lip, no cut)
				draw_line(tip + Vector2(-3.2, s * .4), tip + Vector2(3.2, s * .4), Color("#f6f8fc"), 1.7, true)


## A drop that lies flat on the steel.
func _drop(c: Vector2, r: float) -> void:
	_soft(_oval(c, Vector2(r, r * .7), .3), Color(.72, .86, .96, .55))
	draw_arc(c, r * .8, .2, 1.7, 8, Color(.2, .28, .38, .5), .8, true)      # (its edge, away from the light)


static func _oval(c: Vector2, r: Vector2, turn := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 16: pts.append(c + (Vector2.from_angle(k * TAU / 16) * r).rotated(turn))
	return pts


## A filled shape with soft edges (by itself it has none).
func _soft(pts: PackedVector2Array, c: Color) -> void:
	if Geometry2D.triangulate_polygon(pts).is_empty(): return
	draw_colored_polygon(pts, c)
	pts.append(pts[0])
	draw_polyline(pts, c, .9, true)


# ---- the lance

## The colour it is drawn with (the steam's own is a pink that says nothing here).
static func _hue(el: String) -> Color: return Color("#dfe6ea") if el == "steam" else Color(MagicData.ELEMENTS[el].c)


## One thickness from plate to plate: between a cart's mouth and its plate it is squeezed. The finer, the brighter.
func _lance(s: Dictionary) -> void:
	var a: float = 1.0 if s.over < 0 else 1 - s.over / .55
	var col := _hue(s.el)
	var solid: float = {"sand": .5, "wind": .3, "steam": .35, "plant": .0, "water": .9}.get(s.el, .95)
	var runs := []                                        # [from, to, width, how many plates it has gone through]
	var outs := []                                        # what bursts out of each hole
	var from := -14.0
	for i in s.n + 1:
		var to: float = s.d
		if i < s.stops.size(): to = minf(to, s.stops[i].d - WireData.CART / 2)
		if i > 0:                                             # (it opens a little once it is out)
			outs.append([from, to, WireData.WIDE[i], i])
			runs.append([from, minf(s.d, from + 13), HOLE[i - 1] * 2, i, WireData.WIDE[i]])
			from = minf(s.d, from + 13)
		runs.append([from, to, WireData.WIDE[i], i])
		if i < s.stops.size() and s.d > to:
			var d: float = s.stops[i].d
			runs.append([to, minf(s.d, d + PLATE_X), WireData.WIDE[i], i, HOLE[i] * 2])      # (being squeezed)
			from = d + PLATE_X
	for k in 6:
		for r in runs:
			var i: int = r[3]
			var grow: float = [17.0, 11.0, 6.0, 0.0, 0.0, 0.0][k]
			var part: float = [1.0, 1.0, 1.0, 1.0 + i * .2, .62 + i * .14, .24 + i * .2][k]
			var c: Color = [Color(col, .07), Color(col, .12), Color(col, .2), Color(col.darkened(.12), solid), Color(col.lightened(.18 + i * .06), solid), Color(col.lightened(.62 + i * .13), solid)][k]
			if s.el != "plant": _run(s, r, grow, part, Color(c, c.a * a * (1 + i * .55 if grow > 0 else 1.0)))
	var side: Array = s.get("side", [0])
	if side.size() > 1 and solid > 0:                       # two or three lances: the ring gathers them, and the first plate makes one of them
		var to: float = minf(s.d, s.stops[0].d - WireData.CART / 2 if not s.stops.is_empty() else s.d)
		for o in side: if o != 0:
			var n: Vector2 = s.u.orthogonal() * o * .4
			draw_line(s.a + n, s.a + s.u * to + n, Color(col.darkened(.15), a * solid), 5, true)
			draw_line(s.a + n, s.a + s.u * to + n, Color(col.lightened(.6), a * solid), 2.4, true)
	for r in outs: _burst(s, r, col, a)
	if s.el == "plant": _braid(s, a)
	_nature(s, runs, col, a)
	if s.el == "wind" and s.over >= 0 and s.has("first"): _parted(s, a)
	if s.hold > 0: for k in 4: draw_circle(Wireworks._tip(s) - s.u * 14, 24 - k * 5, Color(col.lightened(k * .2), .2))      # held in a funnel, it swells and glows


func _run(s: Dictionary, r: Array, grow: float, part: float, c: Color) -> void:
	if r[1] - r[0] < 1 or c.a < .01: return
	var n: Vector2 = s.u.orthogonal()
	var p: Vector2 = s.a + s.u * float(r[0])
	var q: Vector2 = s.a + s.u * float(r[1])
	var wa: float = (r[2] * part + grow) / 2
	var wb: float = ((r[4] if r.size() > 4 else r[2]) * part + grow) / 2
	var pts := PackedVector2Array([p + n * wa, q + n * wb])
	if r[1] >= s.d - .5:                                    # (its point; what glows round it is round)
		if grow == 0: pts.append(q + s.u * (4 + wb * .8))
		else: for k in range(1, 8): pts.append(q + n.rotated(-k * PI / 8 * signf(n.cross(s.u)) * -1) * wb)
	pts.append_array([q - n * wb, p - n * wa])
	draw_colored_polygon(pts, c)
	if grow == 0:                                           # (soft edges: a filled shape has none)
		draw_line(p + n * wa, q + n * wb, c, 1.2, true)
		draw_line(p - n * wa, q - n * wb, c, 1.2, true)


## Out of a plate with more strength than it went in: it bursts out of the hole, each element as it is, and harder
## after each plate.
func _burst(s: Dictionary, r: Array, col: Color, a: float) -> void:
	var p: Vector2 = s.a + s.u * float(r[0])
	var i: int = r[3]
	var long: float = minf(r[1] - r[0], 22.0 + i * 9)
	if long < 4: return
	var tick := floorf(Run.time * 18)
	for k in 5: draw_circle(p + s.u * 6, (9 + i * 4) * (1 - k * .17), Color(col.lightened(.25 + k * .15), a * .13), true, -1, true)
	match s.el:
		"fire": for k in [-2, 2, -1, 1, 0]:                     # (tongues, the longest in the middle)
			var v: Vector2 = s.u.rotated(k * (.3 + .05 * i))
			var n := v.orthogonal()
			var l: float = long * (1 - absf(k) * .22) * (.85 + .3 * Effects.hh(k * 3.1 + tick))
			_soft(PackedVector2Array([p + n * 2.4, p + v * l * .4 + n * (4.6 - absf(k)), p + v * l, p + v * l * .4 - n * (4.6 - absf(k)), p - n * 2.4]), Color([Color("#fff0c4"), Color("#ffb84e"), Color("#ff7a2a")][absi(k)], a * .92))
		"water": for k in 9:                                    # (it sprays)
			var v: Vector2 = s.u.rotated((k - 4) * (.13 + .02 * i))
			var l: float = long * (.6 + .5 * Effects.hh(k * 2.7 + tick))
			draw_line(p, p + v * l, Color(.85, .95, 1, a * .8), 1.6, true)
			draw_circle(p + v * (l + 3), 1.0 + Effects.hh(k * 5.1 + tick) * 1.2, Color(.88, .96, 1, a), true, -1, true)
		"sand": for k in 26:                                    # (a puff)
			var v: Vector2 = s.u.rotated((Effects.hh(k * 3.3 + tick) - .5) * (.9 + .2 * i))
			draw_circle(p + v * long * Effects.hh(k * 7.1 + tick), .9 + 1.3 * Effects.hh(k * 1.9), Color([Color("#fbeecb"), Color("#e2c48a"), Color("#b08d58")][k % 3], a), true, -1, true)
		"lightning": for k in 4 + i:                            # (a star of sparks)
			var v: Vector2 = s.u.rotated((k / float(3 + i) - .5) * 2.3)
			var l: float = long * (.45 + .5 * Effects.hh(k * 4.3 + tick))
			var m := p + v.rotated(.5 * (Effects.hh(k * 9.7 + tick) - .5)) * l * .5
			draw_polyline(PackedVector2Array([p, m, p + v * l]), Color(col.lightened(.3), a * .8), 3.2, true)
			draw_polyline(PackedVector2Array([p, m, p + v * l]), Color(1, 1, .94, a), 1.5, true)
		"steel": for k in [-2, 2, -1, 1]:                       # (blades that open)
			var v: Vector2 = s.u.rotated(k * (.24 + .04 * i))
			var n := v.orthogonal()
			var l: float = long * (1 - absf(k) * .16)
			_soft(PackedVector2Array([p + n * 1.2, p + v * l * .3 + n * 2.8, p + v * l, p + v * l * .3]), Color(Color("#f8faff"), a))
			_soft(PackedVector2Array([p, p + v * l * .3, p + v * l, p + v * l * .3 - n * 2.8]), Color(Color("#a3adc2"), a))


static func _wide_at(runs: Array, d: float) -> float:
	for r in runs: if d <= r[1]: return lerpf(r[2], r[4], inverse_lerp(r[0], maxf(r[1], r[0] + .01), d)) if r.size() > 4 else r[2]
	return runs[-1][2]


## A lance of plant is two vines, one round the other.
func _braid(s: Dictionary, a: float) -> void:
	var n: Vector2 = s.u.orthogonal()
	for k in 3:
		var line := PackedVector2Array()
		var d := -14.0
		while d < s.d:
			line.append(s.a + s.u * d + n * sin(d * .09 + k * TAU / 3) * 7)
			d += 6.0
		if line.size() < 2: return
		draw_polyline(line, Color(INK, a), 7, true)
		draw_polyline(line, Color([Color("#5fa84c"), Color("#7cc25e"), Color("#4a8c40")][k], a), 4.4, true)


## The wind does not go through: it opens round the plate in curls, and pulls.
func _parted(s: Dictionary, a: float) -> void:
	var p: Vector2 = s.first.p + Vector2(-WireData.CART / 2 - 4, 0)
	var k0: float = s.over / .55
	for v in [-1, 1]: for k in 3:
		var line := PackedVector2Array()
		for i in 22:
			var u := i / 21.0
			line.append(p + Vector2(-4 - k * 12, v * (6 + k * 7)) + Vector2.from_angle(v * (.2 + u * 5.2)) * (6 + k * 3) * (1.3 - u * .9) * (1 + k0) + Vector2(0, v * k0 * 16))
		draw_polyline(line, Color(.95, .99, 1, a * (.95 - k * .2)), 2.6, true)


## What it is made of, along its whole length.
func _nature(s: Dictionary, runs: Array, col: Color, a: float) -> void:
	var n: Vector2 = s.u.orthogonal()
	var d := -10.0
	var i := 0
	var last := Vector2.ZERO
	while d < s.d:
		var w := _wide_at(runs, d)
		var h := Effects.hh(i * 3.7 + floorf(Run.time * 18) * 1.3)
		var p: Vector2 = s.a + s.u * d
		var side := 1.0 if i % 2 else -1.0
		match s.el:
			"fire":                                          # (tongues that lick back along it)
				var out := w * (.62 + h * .5)
				var tongue := PackedVector2Array()
				for k in 5: tongue.append(p + s.u * (10 - k * (4.5 + h * 3)) + n * side * lerpf(w * .34, out, sqrt(k / 4.0)))      # (its back, bowed out)
				for k in 3: tongue.append(p + s.u * (10 - (3 - k) * (4.5 + h * 3)) + n * side * lerpf(w * .3, out * .72, (2 - k) / 2.6))
				draw_colored_polygon(tongue, Color(Color("#ffc85a").lerp(Color("#ff5f1c"), h), a * .85))
			"water":                                         # (it runs in ropes, and throws drops)
				draw_line(p + n * side * w * (.2 + .2 * h), p + s.u * (14 + h * 12) + n * side * w * (.2 + .2 * h), Color(.9, .97, 1, a * .85), 1.4, true)
				draw_circle(p + n * side * (w * (.55 + .5 * h) + 1), 1.2 + h * 1.5, Color(col.lightened(.35 + .4 * h), a * .9), true, -1, true)
			"sand":
				for k in 6:
					var y := Effects.hh(i * 1.9 + k * 4.1 + floorf(Run.time * 20)) - .5
					draw_circle(p + s.u * k * 1.8 + n * y * w * 1.9, 1.0 + 1.1 * Effects.hh(i + k * 2.2), Color([Color("#f4e2b4"), Color("#c9a566"), Color("#8d7140")][k % 3], a), true, -1, true)
			"lightning":
				var q := p + n * (h - .5) * (w * 1.5 + 7)
				if i > 0:
					draw_line(last, q, Color(col.lightened(.25), a), 4, true)
					draw_line(last, q, Color(1, 1, .92, a), 1.8, true)
					# forks, outwards from where it bends, up and down alike: most of them stubs, a few long and forked again
					var tk := floorf(Run.time * 18)
					if Effects.hh(i * 6.1 + tk * 2.3) > .42:
						side = 1.0 if h > .5 else -1.0
						var g := Effects.hh(i * 9.1 + tk * 1.7)
						var long: float = 6 + 34 * g * g * g
						var v: Vector2 = s.u.rotated(-side * (.25 + .95 * Effects.hh(i * 4.7 + tk)))
						var e := q + v * long * .55
						var tip := e + v.rotated((Effects.hh(i * 7.9 + tk) - .5) * 1.5) * long * .45
						draw_polyline(PackedVector2Array([q, e, tip]), Color(col.lightened(.3), a * .55), 3.0, true)
						draw_polyline(PackedVector2Array([q, e, tip]), Color(1, 1, .84, a * .9), .9 + g, true)
						if long > 17: draw_line(e, e + v.rotated(-side * .8) * long * .35, Color(1, 1, .84, a * .75), .9, true)
				last = q
			"steel":                                         # (long blades, laid along it and pointing the way it goes)
				var b: Vector2 = p + n * side * w * .36
				draw_colored_polygon(PackedVector2Array([b, b + s.u * 8 + n * side * w * (.22 + .1 * h), b + s.u * (24 + 8 * h), b + s.u * 6 - n * side * w * .1]), Color(Color("#f2f4fa") if i % 3 else Color("#aeb8cc"), a * .95))
			"frost":                                         # (crystals that have grown on it, no two alike)
				var g := Effects.hh(i * 5.7)
				var v: Vector2 = s.u.rotated(-side * (.25 + .9 * Effects.hh(i * 2.3)))
				var o: Vector2 = p + n * side * w * .36 + s.u * (g - .5) * 8
				if g > .22: _soft(PackedVector2Array([o - s.u * (2 + 3 * g), o + v * (5 + 13 * g), o + s.u * (2.4 + 2.6 * g)]), Color(Color("#eefaff") if i % 3 else Color("#a9dcf2"), a * .95))
			"plant": if i % 2 == 0:
				var l := p + n * side * 9
				draw_colored_polygon(PackedVector2Array([l - s.u * 5, l + n * side * 3.4, l + s.u * 6, l - n * side * 2.4]), Color(INK, a))
				draw_colored_polygon(PackedVector2Array([l - s.u * 3.6, l + n * side * 2, l + s.u * 4.4, l - n * side * 1.2]), Color(Color("#a4dc7a"), a))
			"wind":
				var m := PackedVector2Array()
				for k in 7: if d + k * 5 <= s.d: m.append(p + s.u * k * 5 + n * sin((d + k * 5) * .1 + side * 1.6 - Run.time * 22) * w * .75)
				if m.size() > 1: draw_polyline(m, Color(.95, .99, 1, a * (.9 if i % 2 else .6)), 2.2, true)
			"steam": draw_circle(p + n * (h - .5) * w * 1.1, 6 + 6 * h, Color(.95, .97, .98, a * .3))
		d += 11.0
		i += 1


## Earth goes under the floor: a crack, and the slabs it has lifted on both sides, that settle again.
func _crack(s: Dictionary) -> void:
	var a: float = 1.0 if s.over < 0 else 1 - s.over / .55
	var n: Vector2 = s.u.orthogonal()
	var line := PackedVector2Array()
	var d := 14.0
	var i := 0
	while d < s.d:
		line.append(s.a + s.u * d + n * (Effects.hh(i * 5.3) - .5) * 12)
		d += 13.0
		i += 1
	if line.size() < 2: return
	var from: float = (s.first.p.x - s.a.x) / s.u.x if s.has("first") else s.d + 99
	for k in line.size() - 1:
		var wide := clampf(1 - (k * 13.0 + 14 - from) / 52, .15, 1)
		draw_line(line[k], line[k + 1], Color(.05, .04, .04, a), 9 * wide, true)
		draw_line(line[k], line[k + 1], Color(Color("#5b4530"), a), 4 * wide, true)
	for k in line.size():
		var wide := clampf(1 - (k * 13.0 + 14 - from) / 52, 0, 1)
		if wide < .35: continue
		var v := 1.0 if k % 2 else -1.0
		var c: Vector2 = line[k] + n * v * (9 + 4 * Effects.hh(k * 2.9))
		var half := Vector2(5.5 + 3.5 * Effects.hh(k * 3.1), 4.5 + 2.5 * Effects.hh(k * 1.7)) * lerpf(.6, 1, wide)
		var turn := (Effects.hh(k * 4.3) - .5) * 1.1
		var pts := PackedVector2Array()                     # (a piece of the floor's own slabs, one corner broken off)
		for q in [Vector2(-1, -1), Vector2(.55, -1), Vector2(1, -.4), Vector2(1, 1), Vector2(-1, 1)]: pts.append(c + (q * half).rotated(turn))
		var low := PackedVector2Array()
		for q in pts: low.append(q + Vector2(2.2, 3.2))
		var bare := PackedVector2Array()                    # (where it was: earth)
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: bare.append(c - n * v * 5 + q * half * 1.12)
		draw_colored_polygon(bare, Color(Color("#2e251e"), a))
		draw_colored_polygon(low, Color(0, 0, 0, .35 * a))
		draw_colored_polygon(pts, Color(Color("#85827a").lerp(Color("#9b968a"), Effects.hh(k * 1.3)), a))
		draw_line(pts[0].lerp(pts[1], .06), pts[0].lerp(pts[1], .94), Color(1, 1, 1, .25 * a), 1.4, true)
		pts.append(pts[0])
		draw_polyline(pts, Color(Color("#3a3835"), a), 1.4, true)


func _circle(p: Vector2, r: float, a: float) -> void:
	var c := Color(.92, .93, 1, a * .8)
	draw_arc(p, r, 0, TAU, 40, c, 1.6, true)
	draw_arc(p, r * .78, 0, TAU, 32, c, 1, true)
	for k in 3: draw_line(p + Vector2.from_angle(k * TAU / 3 + Run.time) * r * .78, p + Vector2.from_angle((k + 1) * TAU / 3 + Run.time) * r * .78, c, 1, true)


## The copper: off the thick wheel, through the ring and the three holes, finer and brighter after each, and onto the small one.
func _copper(run: Dictionary, mine: bool) -> void:
	var W := Wireworks.w
	var a := Wireworks.sq(DRUMS[0])
	var b := Wireworks.sq(DRUMS[1])
	var pts: Array = run.pts
	var going: bool = W.pull >= 0
	var left: float = run.left
	var full: float = 1.0 if mine else run.u
	_drum(a, -(1 - left) * WireData.TURNS[0] * TAU)
	_drum(b, -full * WireData.TURNS[1] * TAU)
	var fine: float = HOLE[2] * 2 - .8
	var wide := [8.8, 8.8, HOLE[0] * 2 - .8, HOLE[1] * 2 - .8, fine, fine]
	var tone := [SKIN, SKIN, SKIN.lerp(COPPER, .75), COPPER, COPPER.lightened(.16), COPPER.lightened(.16)]
	var quick := [1.0, 1.0, 2.0, 3.6, 7.0, 7.0]             # (what is squeezed comes out longer, so it goes faster)
	var parts := []                                        # [from, to, width, colour, how fast, where it begins]
	var far := 0.0
	for i in pts.size() - 1:
		var d: float = pts[i].distance_to(pts[i + 1])
		var from: float = maxf(run.lo - far, 0)
		var to: float = minf(run.hi - far, d)
		if to > from and (going or (i == 0 and left > 0)): parts.append([pts[i].lerp(pts[i + 1], from / d), pts[i].lerp(pts[i + 1], to / d), wide[mini(i, 5)], tone[mini(i, 5)], quick[mini(i, 5)], i])
		far += d
	for r in parts: draw_line(r[0] + Vector2(2, 4), r[1] + Vector2(2, 4), Color(0, 0, 0, .22), r[2])
	if left > 0: _coil(a, run.ra, WireData.TURNS[0] * left, 10.0, 8.8, (pts[0] - a).angle(), parts[0][1], 1, SKIN)
	for ink in [true, false]:
		for r in parts: if r[5] > 0 or left <= 0: _bar(r[0], r[1], r[2], ink, r[3])
		if going and not parts.is_empty():                   # (both its ends are round)
			for e in ([parts[-1][1]] if run.hi < far - 1 else []) + ([parts[0][0]] if run.lo > 0 else []):
				var r: Array = parts[-1] if e == parts[-1][1] else parts[0]
				draw_circle(e, r[2] / 2 + (1.1 if ink else 0.0), INK if ink else r[3], true, -1, true)
	if going and run.u > 0 and run.u < 1: for r in parts:       # (it runs)
		var d: float = r[0].distance_to(r[1])
		var s := fmod(run.u * 330 * r[4], 46.0)
		while s < d:
			var e: float = minf(d, s + 12 + r[4] * 1.8)
			draw_polyline_colors(PackedVector2Array([r[0].lerp(r[1], s / d), r[0].lerp(r[1], (s + e) / 2 / d), r[0].lerp(r[1], e / d)]), PackedColorArray([Color(1, .9, .76, 0), Color(1, .9, .76, .55), Color(1, .9, .76, 0)]), r[2] * .42, true)
			s += 46
	if full > 0: _wound(b, 11 + 2.9 * WireData.TURNS[1] * full, WireData.TURNS[1] * full, (pts[-1] - b).angle(), fine)
	if going:                                               # at the end a light of your element goes once round the reel
		var k: float = 1 - W.wait / WireData.PULL.rest
		if k > 0 and k < 1:
			var col := Color(MagicData.ELEMENTS[W.pull_el].c).lightened(.45)
			for i in 12: draw_arc(b, (run.rb + 11) / 2, -k * TAU * 1.2 - 1.0 + i * .08, -k * TAU * 1.2 + 1.0 - i * .08, 24, Color(col, .075 * sin(k * PI)), run.rb - 11, true)


## The wire as the small wheel takes it up, from its hub outward: many turns, one beside the other.
func _wound(c: Vector2, r: float, turns: float, from: float, thick: float) -> void:
	var pts := PackedVector2Array()
	var n := maxi(2, int(turns * 40))
	for i in n + 1: pts.append(c + Vector2.from_angle(from - i / 40.0 * TAU) * (r - i / 40.0 * 2.9))
	draw_circle(c + Vector2(1.5, 2.5), r + 2, Color(0, 0, 0, .25), true, -1, true)
	draw_polyline(pts, INK, thick + 1.8, true)
	draw_polyline(pts, COPPER.lightened(.06), thick - .5, true)
	if turns > 1: for k in 9:                               # the light, always from the same side
		draw_arc(c, (r + 11) / 2, -2.2 - .8 + k * .085, -2.2 + .8 - k * .085, 16, Color(1, .92, .78, .055), r - 11, true)
		draw_arc(c, (r + 11) / 2, .95 - .6 + k * .06, .95 + .6 - k * .06, 16, Color(1, .92, .78, .03), r - 11, true)


## What came off the bar at a plate, on the floor on both sides of it: little curls of dark skin and a few of copper.
func _flakes(q: Dictionary, k: float) -> void:
	var n := int(WireData.FLAKES[q.size] * k)
	for i in n:
		var h: float = i + q.size * 41.7 + 1.3
		var side := -1.0 if i % 2 else 1.0
		var out: float = Effects.hh(h * 3.1)
		var p: Vector2 = q.p + Vector2(PLATE_X - 5 + (Effects.hh(h * 5.7) - .5) * (30 - out * 8), side * (27 + out * out * 15))
		var a: float = Effects.hh(h * 9.3) * TAU
		var r: float = 1.7 + Effects.hh(h * 2.3) * 1.9
		var col := SKIN.lerp(COPPER.lightened(.15), [0.0, .25, .5, 1.0][i % 4])
		draw_arc(p + Vector2(.8, 1.3), r, a, a + 2.6, 7, Color(0, 0, 0, .3), 1.7, true)
		draw_arc(p, r, a, a + 2.6, 7, INK, 2.1, true)
		draw_arc(p, r, a, a + 2.6, 7, col, 1.2, true)


## A length of copper: its outline, or the metal with its light.
func _bar(a: Vector2, b: Vector2, w: float, ink: bool, col := COPPER) -> void:
	if ink: return draw_line(a, b, INK, w + 2.2, true)
	draw_line(a, b, col, w, true)
	draw_line(a - Vector2(0, w * .22), b - Vector2(0, w * .22), col.lightened(.45 if col != SKIN else .28), w * .3, true)


## Wire wound on a wheel, from its rim inward: so many turns, so far apart, so thick. to: where it goes when it leaves
## the wheel.
func _coil(c: Vector2, r: float, turns: float, apart: float, thick: float, from: float, to := Vector2.INF, dir := 1, col := COPPER) -> void:
	var shine_c := col.lightened(.45 if col != SKIN else .28)
	var pts := PackedVector2Array()
	if to != Vector2.INF: pts.append(to)
	var n := maxi(2, int(turns * 44))
	for i in n + 1: pts.append(c + Vector2.from_angle(from + dir * i / 44.0 * TAU) * (r - i / 44.0 * apart))
	draw_polyline(pts, INK, thick + 2.2, true)
	draw_circle(pts[-1], thick / 2 + .9, INK, true, -1, true)
	draw_circle(pts[-1], thick / 2, col, true, -1, true)
	draw_polyline(pts, col, thick, true)
	var shine := PackedVector2Array()                        # (the light comes from one side)
	for i in n + 1:
		var u := Vector2.from_angle(from + dir * i / 44.0 * TAU)
		if u.dot(Vector2(-.6, -.8)) > .45: shine.append(c + u * (r - i / 44.0 * apart + thick * .16))
		else:
			if shine.size() > 1: draw_polyline(shine, shine_c, thick * .3, true)
			shine = PackedVector2Array()
	if shine.size() > 1: draw_polyline(shine, shine_c, thick * .3, true)
	if to != Vector2.INF:                                    # (and on the straight it comes up little by little)
		var up := Vector2(0, thick * .22)
		draw_polyline_colors(PackedVector2Array([pts[1] - up, pts[1].lerp(pts[0], .45) - up, pts[0] - up]), PackedColorArray([Color(shine_c, 0), shine_c, shine_c]), thick * .3, true)


## One of the house's own wheels, turned: the picture's, cut out in a circle.
func _drum(c: Vector2, turn: float) -> void:
	if turn == 0: return
	if _pic == null:
		for n in Run.zone.get_children(): if n is Sprite2D and _pic == null: _pic = n.texture
	var size: Vector2 = Run.zone.size
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var u := Vector2.from_angle(i * TAU / 40)
		pts.append(c + u.rotated(turn) * DRUM)
		uvs.append(Wireworks.there(c + u * DRUM) / size)
	draw_colored_polygon(pts, Color.WHITE, uvs, _pic)


static func _by_x() -> Array:
	var out: Array = w.carts.filter(func(q): return q.here)
	out.sort_custom(func(p, q): return p.p.x < q.p.x)
	return out


## The copper over the canal, from the house to a post on the other bank, and the basket that goes along it with the
## boatmen's lunch. It keeps something of the element that opened its way.
class Cable extends Node2D:
	var _t := 0.0
	var _u := 0.0        # how far along the basket is
	var _drops: Array = []

	func _process(dt: float) -> void:
		if Run.P == null or Run.P.position.distance_to(Wireworks.cable()[0]) > 1300: return
		_t += dt
		var go: float = WireData.BASKET.go
		var wait: float = WireData.BASKET.wait
		var k := fmod(_t, (go + wait) * 2)
		_u = .06 + .84 * (smoothstep(0, 1, k / go) if k < go else (1.0 if k < go + wait else (1 - smoothstep(0, 1, (k - go - wait) / go) if k < go * 2 + wait else 0.0)))
		for d in _drops:
			d.p += d.v * dt
			d.t -= dt
		_drops = _drops.filter(func(d): return d.t > 0)
		var el := String(Wireworks._d().el)
		if randf() < dt * {"water": 3.0, "fire": 5.0, "sand": 7.0, "lightning": .9, "steel": .8}.get(el, 0.0): _drops.append({"p": at(randf()), "v": Vector2(randf_range(-6, 6), randf_range(4, 16)), "t": 1.0, "s": randf()})
		queue_redraw()

	## Along the wire, which hangs a little: from above, it bows toward its shadow.
	func at(k: float) -> Vector2: return (Wireworks.cable()[0] as Vector2).lerp(Wireworks.cable()[1], k) + Vector2(3, 0) * sin(k * PI)
	func shade(k: float) -> Vector2: return at(k) + Vector2(20, 29) * (1 - .22 * sin(k * PI))

	func _ready() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _draw() -> void:
		if Run.zone == null or Run.zone.id != "workshops": return
		var el := String(Wireworks._d().el)
		var a: Vector2 = Wireworks.cable()[0]
		var b: Vector2 = Wireworks.cable()[1]
		var line := PackedVector2Array()
		var dark := PackedVector2Array()
		for i in 25:
			line.append(at(i / 24.0))
			dark.append(shade(i / 24.0))
		var col := Color(MagicData.ELEMENTS.get(el, {"c": "#d07f45"}).c)
		draw_polyline(dark, Color(0, 0, 0, .2), 3, true)
		Wireworks.pic(self, "post", b)
		Wireworks.pic(self, "bracket", a)
		# the basket hangs under the wire, so the wire goes over it, and its pulley over the wire
		var p := at(_u)
		var sway := sin(_t * 1.7) * .09
		Wireworks.pic(self, "basket-shadow", shade(_u))
		_turned("basket", p, sway)
		_turned("handle", p, (b - a).angle() + PI / 2 + sway)
		draw_polyline(line, INK, 4.2, true)
		draw_polyline(line, COPPER, 2.5, true)
		draw_polyline(line, COPPER.lightened(.45).lerp(col, .3), .9, true)
		var h := fmod(_t * .13, 1.0)                                   # (now and then its light runs along it)
		draw_circle(at(h), 2.2, Color(col.lightened(.5), .8 * sin(h * PI)))
		_turned("pulley", p, (b - a).angle())
		for d in _drops:
			match el:
				"lightning": for k in 4: draw_line(d.p, d.p + Vector2.from_angle(k * TAU / 4 + d.s * 6) * 9 * d.t, Color(1, 1, .7, d.t), 1.6, true)
				"steel": for k in 4: draw_line(d.p, d.p + Vector2.from_angle(k * TAU / 4) * 7 * sin(d.t * PI), Color(1, 1, 1, .9), 1.4, true)
				"fire": draw_circle(d.p, 2.2 * d.t, Color(1, .55 + .3 * d.t, .2, d.t))
				_: draw_circle(d.p, 1.9, Color(col.lightened(.3), d.t))

	func _turned(name: String, p: Vector2, turn: float) -> void:
		draw_set_transform(p, turn)
		Wireworks.pic(self, name, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)

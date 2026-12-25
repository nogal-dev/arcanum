class_name QuarryWorks
## Greystone Quarry at work again (v0.119, once the Colossus is broken: Colossus.works). The barrier is in front of the mine
## (Quarry lays it, from ColossusData.BARRIER), everyone is at their own work and it is heard, a cart goes out along the road with
## cut stone, and the incline is clear: a wagon you get in, up and down, between the bottom of the pit and the stone road.

## {s, v, dir, on, dash, body, cart: {...}, beat: {id: secs}}
static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func on() -> bool: return Colossus.on() and Colossus.works() and not w.is_empty()
static func length(line: Array) -> float:
	var out := 0.0
	for i in range(1, line.size()): out += Colossus.sq(line[i - 1]).distance_to(Colossus.sq(line[i]))
	return out
static func at(line: Array, s: float) -> Vector2:
	for i in range(1, line.size()):
		var a := Colossus.sq(line[i - 1])
		var b := Colossus.sq(line[i])
		if s <= a.distance_to(b) or i == line.size() - 1: return a.move_toward(b, s)
		s -= a.distance_to(b)
	return Colossus.sq(line[0])
static func toward(line: Array, s: float) -> Vector2: return (at(line, s + 6) - at(line, s - 6)).normalized()


## Before the zone is built (Zone.setup): its map, as it is now. The falls on the incline are solid until they clear them.
static func on_map(map: Dictionary) -> void:
	if not map.has("blocked"): return
	Signe.time_passes()
	map.turned = map.get("turned", []) + ([] if Colossus.works() else map.blocked) + ([] if Signe.cleared() else map.north)
	map.tiles.other = []
	if Colossus.works():
		map.heights.links = map.heights.links_open
		map.tiles.other.append("works/")
	# (and the two in the north, once they get to them: v0.120)
	if Signe.cleared():
		map.heights.links = map.heights.links_all
		map.tiles.other.append("north/")
	Sill.on_map(map)


static func lay(zone: Zone) -> void:
	w = {}
	if not Colossus.works(): return
	if zone.id == "hub": return _abroad(zone)
	if zone.id != QuarryData.ZONE: return
	w = {"zone": zone, "s": 0.0, "v": 0.0, "dir": 0, "on": false, "dash": 0.0, "spin": 0.0, "body": Quarry._solid(zone, at(ColossusData.LINE, 0), toward(ColossusData.LINE, 0).angle(), Vector2(70, 50)),
		"cart": {"s": length(ColossusData.CART) * .3, "dir": 1, "wait": 0.0}, "beat": {}, "hit": []}
	for q in ColossusData.STACKS: Quarry._solid(zone, Colossus.sq(q), deg_to_rad(q[2]), Vector2(84, 66))
	for id in ColossusData.HAMMERS: w.beat[id] = randf()


## Greystone stone in Hollowmere again: at the smithy, by the road it came down, and a new doorstep at the Hall of the Seven.
static func _abroad(zone: Zone) -> void:
	var n := Node2D.new()
	n.draw.connect(func():
		for q in ColossusData.ABROAD: ColossusArt._pic(n, q[3], Vector2(q[0], q[1]), deg_to_rad(q[2]), q[4], Color(.93, .91, .87), Vector2(5, 7) if q[5] else Vector2(1, 2)))
	zone.add_child(n)
	for q in ColossusData.ABROAD: if q[5]: Quarry._solid(zone, Vector2(q[0], q[1]), deg_to_rad(q[2]), Vector2(84, 66) * q[4])


static func wagon() -> Vector2: return at(ColossusData.LINE, w.s)
static func riding() -> bool: return on() and w.on
static func _far() -> float: return length(ColossusData.LINE)


## The prompt, and the button: in, or ring for it from the other end; on the way, out.
static func near(p: Vector2) -> String:
	if not on() or w.dir != 0: return ""
	if p.distance_to(wagon()) < ColossusData.WAGON.near: return "quarry:wagon"
	var here := at(ColossusData.LINE, 0.0 if w.s > 1 else _far())
	return "quarry:call" if p.distance_to(here) < ColossusData.WAGON.near else ""


static func use(what: String) -> void:
	if not on() or w.dir != 0: return
	if what == "quarry:wagon":
		if Run.E.any(func(e): return e.hp > 0 and e.aggro and e.position.distance_to(Run.P.position) < 420): return Run.toast(T(ColossusWords.CLEAR), Color("#c99a66"))
		w.on = true
		w.dash = Run.P.dash_cd
	w.dir = 1 if w.s < 1 else -1
	w.v = 0.0
	w.hit = []
	Sound.play("latch", wagon())
	Sound.play("creak", wagon(), 2, .7)


static func update(dt: float) -> void:
	if not on(): return
	_wagon(dt)
	_cart(dt)
	_hammers(dt)


static func _wagon(dt: float) -> void:
	var P := Run.P
	if w.dir != 0:
		var left: float = _far() - w.s if w.dir > 0 else w.s
		# (it brakes at the end, as Aila says)
		w.v = minf(minf(ColossusData.WAGON.most, w.v + ColossusData.WAGON.gain * dt), 40 + left * 1.6)
		var was: float = w.s
		w.s = clampf(w.s + w.v * w.dir * dt, 0, _far())
		if floorf(was / 62) != floorf(w.s / 62): Sound.play("creak" if int(w.s / 62) % 3 == 0 else "step", wagon(), -4)
		for e: Enemy in Run.E:
			if e.hp <= 0 or e.trouble != "" or w.hit.has(e) or e.position.distance_to(wagon()) > e.r + 36: continue
			w.hit.append(e)
			Combat.deal(e, e.max * .3, Color("#c8b89a"), false)
			Combat.stun_e(e, 1.0)
		if w.s <= 0 or w.s >= _far():
			w.dir = 0
			w.v = 0.0
			Sound.play("hit_earth", wagon(), -4)
			Run.shake = maxf(Run.shake, .15)
			if w.on: _off()
	w.body.position = wagon()
	w.body.rotation = toward(ColossusData.LINE, w.s).angle()
	w.body.collision_layer = Zone.L_WALK if w.dir == 0 else 0
	if not w.on: return
	if P.hp <= 0:
		w.on = false
		return
	if P.dash_cd > w.dash + .4: return _off()
	w.dash = P.dash_cd
	P.position = wagon()
	P.slide = Vector2.ZERO
	P.hop = {}
	P.kx = 0
	P.ky = 0


## Out, on whichever side there is ground: at the ends, onward; on the way, to one side.
static func _off() -> void:
	w.on = false
	var P := Run.P
	var c := wagon()
	var u := toward(ColossusData.LINE, w.s)
	for way: Vector2 in ([-u, u.orthogonal(), -u.orthogonal()] if w.s < 1 else [u, u.orthogonal(), -u.orthogonal()] if w.s > _far() - 1 else [u.orthogonal(), -u.orthogonal(), -u]):
		for far in [62.0, 84.0]:
			if w.zone.bad_step(c + way * far, P.r + 2): continue
			P.position = c + way * far
			return


## Out along the road with stone, and back with nothing.
static func _cart(dt: float) -> void:
	var c: Dictionary = w.cart
	if c.wait > 0:
		c.wait -= dt
		return
	# (it waits for you, if you are in its way)
	if Run.P.position.distance_to(at(ColossusData.CART, c.s) + toward(ColossusData.CART, c.s) * c.dir * 60) < 62: return
	c.s += c.dir * ColossusData.CARTER.pace * dt
	if c.s >= 0 and c.s <= length(ColossusData.CART): return
	c.s = clampf(c.s, 0, length(ColossusData.CART))
	c.dir = -c.dir
	c.wait = ColossusData.CARTER.waits


static func _hammers(dt: float) -> void:
	for id in ColossusData.HAMMERS:
		var m := Mates.by(id)
		if m == null or not Sill.post(id).is_empty() or not m.standing() or m.mind != "stay" or m.foe != null or m.position.distance_to(m.home) > 20: continue
		if Run.P.position.distance_to(m.position) < 90: continue      # (it stops, and listens to you)
		w.beat[id] -= dt
		if w.beat[id] > 0: continue
		w.beat[id] = ColossusData.HAMMERS[id] * randf_range(.92, 1.08)
		m.swing = .34
		var f := m.position + Vector2.from_angle(m.look) * 30
		if Run.P.position.distance_to(m.position) < ColossusData.HEARD:
			Sound.play("hit_steel", f, -9, {"roald": .8, "merrin": 1.15, "jory": 1.0}[id])
			Run.ring(f.x, f.y, 7, Color("#e8dcc0", .6), .16)


# ---------------------------------------------------------------- how it looks

static func ground(ci: Node2D) -> void:
	if not on(): return
	for q in ColossusData.STACKS: ColossusArt._pic(ci, q[3], Colossus.sq(q), deg_to_rad(q[2]), 1.0, Color(.93, .91, .87))
	for id in ColossusData.HAMMERS:
		var m := Mates.by(id)
		if m != null and Sill.post(id).is_empty(): ColossusArt._pic(ci, "block-1-%d" % (1 + hash(id) % 2), m.home + Vector2.from_angle(m.get_meta("look", 0.0)) * 46, hash(id) % 6, 1.0, Color(.93, .91, .87))
	var c: Dictionary = w.cart
	var p := at(ColossusData.CART, c.s)
	var u: Vector2 = toward(ColossusData.CART, c.s) * c.dir
	ColossusArt._pic(ci, "cart-loaded" if (c.dir > 0) == (c.wait <= 0) else "cart-empty", p, u.angle() + PI / 2, 1.0, Color.WHITE, Vector2(6, 9))
	# (somebody from outside, back at an old trade)
	var t := Mate.pic("hauler", "push%d" % (1 if c.wait > 0 else 2 + int(c.s / 17) % 2))
	if t != null:
		ci.draw_set_transform(p - u * 62, u.angle() + PI / 2, Vector2.ONE * Player.SPR)
		ci.draw_texture(t, Vector2(-71, -72))
		ci.draw_set_transform(Vector2.ZERO)
	_wagon_art(ci)


static func _wagon_art(ci: Node2D) -> void:
	MineArt.cart(ci, wagon(), toward(ColossusData.LINE, w.s).angle(), 1.05, false)


static func over(ci: Node2D) -> void:
	if not on() or Run.quiet: return
	var say: String = {"quarry:wagon": ColossusWords.GET_IN, "quarry:call": ColossusWords.CALL}.get(Run.talk_to, "")
	if say == "": return
	var p := wagon() if Run.talk_to == "quarry:wagon" else at(ColossusData.LINE, 0.0 if w.s > 1 else _far())
	Look.wtext(ci, Look.BODY, 14, T(say).format({"key": Controls.prompt("interact")}), p + Vector2(0, -54), Color("#ffd76a"))

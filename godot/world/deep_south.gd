class_name DeepSouth
extends Node2D
## Stoneheart Deep's south side (v0.89), beside Deep, which owns the floor and its save: the track (a cart you ride
## over a chasm, shooting its switches), the golems (a plate only their weight brings down, past a corridor where a
## boulder rolls), and the sand counterweight on the east side. Places, numbers and words are in DeepData.
## What lives while you are there is in Deep.w: ride, basket, roll, gol, tank, door.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func at(v) -> Vector2: return Deep.at(v)
static func done(k: String) -> bool: return Deep.done(k)


static func build(zone: Zone) -> void:
	var S := DeepData.T
	var w := Deep.w
	w.merge({"ride": {"mode": "gone" if done("track") else "wait", "s": 0.0, "v": 0.0, "on": false, "a": false, "b": false, "t": 0.0, "dash": 0.0, "hit": []},
		"basket": 1.0 if done("track") else 0.0, "sw": [{}, {}],
		"boulder": {"x": -1.0, "t": 2.0, "hit": [], "still": false},
		"gol": {"e": null, "i": 0, "next": 0, "t": .8, "bodies": [], "sink": 1.0 if done("golems") else 0.0},
		"tank": {"e": null, "c": 0.0, "held": 0.0, "last": -9.0, "say": -9.0, "k": 1.0 if Deep._d().sand else 0.0, "sway": 0.0}, "door": null}, true)
	# the chasm's solids, laid along it as in the outdoor maps (Crossing cuts them)
	var path: Array = CrossData.SITES[zone.id].path
	for i in path.size() - 1:
		var a := Vector2(path[i][0], path[i][1])
		var b := Vector2(path[i + 1][0], path[i + 1][1])
		var n := int(a.distance_to(b) / 26) + 1
		for k in n:
			var p := a.lerp(b, float(k) / n)
			zone.map.circles.append([p.x, p.y, 62.0, Zone.LOW])
	if done("track"): zone.map.circles.append([DeepData.PIT[0] * S, DeepData.PIT[1] * S, DeepData.PIT_R * S, Zone.LOW])
	for q in DeepData.SWITCHES: zone.map.circles.append([q[0] * S, q[1] * S, .35 * S, Zone.LOW])
	zone.map.circles.append([DeepData.BOULDER.to * S + 40, DeepData.BOULDER.y * S, 1.7 * S, Zone.LOW])
	zone.map.circles.append([DeepData.TANK_POST[0] * S, DeepData.TANK_POST[1] * S, .3 * S, Zone.LOW])
	if not Deep._d().sand: w.door = Forge._shut(zone, Deep.box(DeepData.DOOR))
	w.ride.body = Deep._disc(zone, at(DeepData.TRACK[0]), DeepData.CART_R * S, Zone.L_WALK if w.ride.mode == "wait" else 0)
	if done("golems"): w.gol.bodies.append({"p": at(DeepData.WEIGH) + Vector2(20, -14), "i": 0, "age": 9.0})
	var view := DeepSouth.new()
	view.name = "DeepSouth"
	view.z_index = -9
	zone.add_child(view)
	var over := Over.new()
	over.z_index = 5
	zone.add_child(over)
	var words := Words.new()
	words.z_index = 7
	words.visibility_layer = GameWorld.LABELS
	zone.add_child(words)


static func lay(world: GameWorld, _zone: Zone) -> void:
	for i in 2: Deep.w.sw[i] = {"e": Spire._stand_in(world, at(DeepData.SWITCHES[i]), .7, "switch%d" % i), "last": -9.0, "turn": 1.0 if Deep._d().sw[i] else 0.0}
	if not Deep._d().sand: Deep.w.tank.e = Spire._stand_in(world, at(DeepData.TANK), .95, "tank0")


static func is_stand_in(what: String) -> bool: return what.begins_with("switch") or what == "tank0"


static func hit(e: Enemy, el: String, held: bool, force: float) -> void:
	if e.trouble == "tank0": return _on_tank(el, held, force)
	var i := int(e.trouble.substr(6))
	var q: Dictionary = Deep.w.sw[i]
	# (a held spell throws it once, not back and forth)
	var again: bool = Run.time - q.last > DeepData.SWITCH_GAP
	q.last = Run.time
	if not again: return
	Deep._d().sw[i] = not Deep._d().sw[i]
	Sound.play("latch", e.position)
	Run.ring(e.x, e.y, 34, "#ffd9a8", .3)
	Save.save()


static func update(world: GameWorld, P: Player, dt: float) -> void:
	_ride(world, P, dt)
	_basket(P, dt)
	_roll(P, dt)
	_golems(world, P, dt)
	_sand(P, dt)
	for i in 2: Deep.w.sw[i].turn = move_toward(Deep.w.sw[i].turn, 1.0 if Deep._d().sw[i] else 0.0, dt * 6)


# ---------------------------------------------------------------- the track

## The rails as the switches stand: the way over the chasm to the pit, or one of the two dead ends.
static func route(a: bool, b: bool) -> Array:
	var all: Array = DeepData.TRACK
	if not a: return all.slice(0, 3) + [DeepData.DEAD[0]]
	if not b: return all.slice(0, 4) + [[DeepData.DEAD[1][0], all[4][1]], DeepData.DEAD[1]]
	return all


static func _path() -> Array:
	var r: Dictionary = Deep.w.ride
	var sw: Array = Deep._d().sw
	# past a switch, or on the way back, it can't change any more
	return route(r.a if r.s > DeepData.LOCKS[0] or r.mode in ["dead", "back"] else sw[0], r.b if r.s > DeepData.LOCKS[1] or r.mode in ["dead", "back"] else sw[1])


static func cart_at() -> Vector2: return Deep.rail_at(_path(), Deep.w.ride.s)
static func gap() -> float: return CrossData.SITES.deep1.path[3][0]
static func over_gap(p: Vector2) -> bool: return absf(p.x - gap()) < CrossData.SITES.deep1.w / 2 + 34
static func riding() -> bool: return Deep.on(Run.zone) and Deep.w.has("ride") and Deep.w.ride.on


static func _ride(_world: GameWorld, P: Player, dt: float) -> void:
	var r: Dictionary = Deep.w.ride
	if r.mode == "gone": return
	# (you left the game across the chasm: the cart waits for you there, not where it set off)
	r.since = r.get("since", 0.0) + dt
	if r.mode == "wait" and r.since < .3 and P.x > gap() + 60 and P.y > 55.5 * DeepData.T:
		r.merge({"mode": "dead", "a": true, "b": false, "s": Forge.length(route(true, false))}, true)
	var was: float = r.s
	match r.mode:
		"run":
			r.v = minf(DeepData.RIDE.most, r.v + DeepData.RIDE.gain * dt)
			r.s += r.v * dt
			if was <= DeepData.LOCKS[0]: r.a = Deep._d().sw[0]
			if was <= DeepData.LOCKS[1]: r.b = Deep._d().sw[1]
			_plough()
			var end := Forge.length(_path())
			if r.s >= end:
				r.s = end
				_arrive(P)
		"dead":
			r.t += dt
			# its chain hauls it back up, once nobody across the chasm could need it
			if r.t > DeepData.RIDE.wait and not r.on and (not r.a or P.x < gap()): _haul()
		"back":
			r.s = maxf(0, r.s - DeepData.RIDE.back * dt)
			if r.s == 0:
				r.mode = "wait"
				r.v = 0.0
				if r.on: _off(P)
	if r.mode == "gone": return
	var p := cart_at()
	r.body.position = p
	r.body.collision_layer = Zone.L_WALK if r.mode in ["wait", "dead"] and not r.on else 0
	if floorf(was / 1.4) != floorf(r.s / 1.4): Sound.play("creak" if int(r.s / 1.4) % 3 == 0 else "step", p)
	if not r.on: return
	if P.hp <= 0:
		r.on = false
		return
	# a dash leaps out (not over the drop)
	if P.dash_cd > r.dash + .4 and not over_gap(p):
		r.dash = P.dash_cd
		return _off(P)
	r.dash = P.dash_cd
	P.position = p
	P.slide = Vector2.ZERO
	P.kx = 0
	P.ky = 0


## Whoever is on the rails.
static func _plough() -> void:
	var p := cart_at()
	for b: Body in [Run.P] + Run.E:
		if b.hp <= 0 or (b is Enemy and b.trouble != "") or (b == Run.P and (Deep.w.ride.on or Run.P.iframes > 0)): continue
		if Deep.w.ride.hit.has(b) or b.position.distance_to(p) > b.r + 34: continue
		Deep.w.ride.hit.append(b)
		Combat.deal(b, b.max * DeepData.RIDE.plough, Color("#c8b89a"), false)
		if b != Run.P: Combat.stun_e(b, 1.0)


static func _arrive(P: Player) -> void:
	var r: Dictionary = Deep.w.ride
	var on: bool = r.on
	Sound.play("hit_earth", cart_at())
	Run.shake = maxf(Run.shake, .7)
	if r.a and r.b:
		# into the basket, and down with it: you as well, if you are still sitting there
		if on:
			_off(P)
			Combat.deal(P, P.max * DeepData.RIDE.fall, Color("#ff8080"), false)
			Run.toast(T(DeepData.LATE), Color("#ff9a7a"))
		r.mode = "gone"
		r.body.queue_free()
		_down(P)
		return
	r.mode = "dead"
	r.t = 0.0
	if on:
		_off(P)
		Combat.deal(P, P.max * DeepData.RIDE.bump, Color("#ff8080"), false)
	Run.toast(T(DeepData.DEAD_END if not r.a else DeepData.DEAD_FAR), Color("#e8d9c0"))


static func _haul() -> void:
	Deep.w.ride.mode = "back"
	Sound.play("grille", cart_at())


## Out of the cart, on whichever side there is ground.
static func _off(P: Player) -> void:
	var r: Dictionary = Deep.w.ride
	var p := cart_at()
	var d := Deep.dir_at(_path(), r.s)
	var wish := P.move.normalized() if P.move != Vector2.ZERO else (P.aim - P.position).normalized()
	var best := p
	var score := -9.0
	for a in 16:
		var way := Vector2.from_angle(a * TAU / 16)
		for far in [66.0, 92.0]:
			var q: Vector2 = p + way * far
			if over_gap(q) or Run.zone.bad_step(q, P.r): continue
			var s: float = way.dot(wish) + absf(way.dot(d.orthogonal())) * .8 - far / 200
			if s > score:
				score = s
				best = q
	r.on = false
	P.position = best


## Something heavy enough in the basket: the counterweight's own chain lets it down.
static func _basket(P: Player, dt: float) -> void:
	var w := Deep.w
	if done("track"):
		w.basket = move_toward(w.basket, 1.0, dt / 1.4)
		return
	var b := Deep.box(DeepData.BASKET)
	var n := Grip.weight_in(b)
	var on: bool = b.has_point(P.position) and not w.ride.on
	w.basket = move_toward(w.basket, .06 * (n + (1 + Grip.weight_held() if on else 0)), dt * .4)
	if on: Deep._once("basket", DeepData.BASKET_YOU)
	if n < DeepData.BASKET_NEED: return
	for k in Grip.rocks.duplicate():
		if Grip.in_hand(k) or not b.has_point(k.p): continue
		if is_same(k, Hearth.rock): Hearth.rock = {}
		for i in DeepData.LOOSE.size():
			var l: Array = Deep._d().loose.get(str(i), [])
			if not l.is_empty() and Vector2(l[0], l[1]).distance_to(k.p) < 2: Deep._d().loose.erase(str(i))
		Grip.drop_rock(k)
	if w.ride.mode != "gone":
		w.ride.mode = "gone"
		w.ride.on = false
		w.ride.body.queue_free()
	_down(P)


static func _down(P: Player) -> void:
	var c := at(DeepData.PIT)
	var R: float = DeepData.PIT_R * DeepData.T
	Deep._disc(Run.zone, c, R, Zone.L_WALK)
	if P.position.distance_to(c) < R + P.r + 4: P.position = c + (P.position - c + Vector2(0, .1)).normalized() * (R + P.r + 6)
	Deep._puff(c, 120, 8)
	# its chain drags a gangway of iron over the chasm: the way back for whoever crossed in the cart
	if Crossing.here():
		Crossing.live.list.append({"as": "steel", "p": at(DeepData.GANGWAY), "n": Vector2.RIGHT, "k": 0.0, "until": 0.0, "going": false, "told": false})
		Crossing.live._keep()
	Deep._solve("track")
	Run.toast(T(DeepData.GANGWAY_SAY), Color("#e8d9c0"))


# ---------------------------------------------------------------- the corridor: a boulder goes round and round

static func _roll(P: Player, dt: float) -> void:
	var r: Dictionary = Deep.w.boulder
	var R: Dictionary = DeepData.BOULDER
	var S := DeepData.T
	r.t -= dt
	var here: bool = P.position.distance_to(Vector2(clampf(P.x, R.from * S, R.to * S), R.y * S)) < 16 * S
	if r.x < 0:
		if r.t > 0: return
		r.x = R.from
		r.hit = []
		if here: Sound.play("grille", Vector2(R.from, R.y) * S)
	# a rock of yours, raised or left there, holds it; a loose one is swept along
	var to: float = r.x + R.speed * dt
	r.still = false
	for k in Grip.rocks:
		if Grip.in_hand(k) or absf(k.p.y / S - R.y) > R.r + k.r / S: continue
		var gap_: float = k.p.x / S - r.x - R.r - k.r / S
		if gap_ > to - r.x or k.p.x / S < r.x: continue
		if int(k.weighs) >= DeepData.HOLDS_BOULDER:
			to = r.x + maxf(0, gap_)
			r.still = true
		else:
			k.p.x += (to - r.x - gap_) * S
			k.body.position = k.p
	if r.still: Deep._once("held", DeepData.HELD_BOULDER)
	r.x = to
	var c := Vector2(r.x, R.y) * S
	for b: Body in [P] + Run.E:
		if b.hp <= 0 or (b is Enemy and b.trouble != ""): continue
		var d := b.position - c
		var least: float = R.r * S + b.r
		if d.length() > least: continue
		if r.still:
			b.position = c + d.normalized() * least
			continue
		if r.hit.has(b) or (b == P and P.iframes > 0): continue
		r.hit.append(b)
		Combat.deal(b, b.max * (R.you if b == P else R.foe), Color("#c8b89a"), false)
		if b == P: P.stun = maxf(P.stun, .35)
		else: Combat.stun_e(b, 1.2)
	if not r.still and here:
		Run.shake = maxf(Run.shake, .22 * clampf(1 - P.position.distance_to(c) / (12 * S), 0, 1))
		if floorf(r.x / 3) != floorf((r.x - R.speed * dt) / 3): Sound.play("hit_earth", c)
	if r.x >= R.to:
		Deep._puff(Vector2(R.to, R.y) * S, 90, 5)
		# (what it swept along goes back to where it lay)
		for i in DeepData.LOOSE.size():
			for k in Grip.rocks:
				if k.get("i", -1) == i and absf(k.p.y / S - R.y) < R.r and k.p.x / S > R.to - 3:
					k.p = at(DeepData.LOOSE[i])
					k.body.position = k.p
					Deep._d().loose.erase(str(i))
		r.x = -1.0
		r.t = R.rest


# ---------------------------------------------------------------- the golems

static func on_plate(p: Vector2) -> bool: return p.distance_to(at(DeepData.WEIGH)) < DeepData.WEIGH_R * DeepData.T


static func _golems(world: GameWorld, P: Player, dt: float) -> void:
	var g: Dictionary = Deep.w.gol
	for b in g.bodies: b.age += dt
	if done("golems"):
		g.sink = move_toward(g.sink, 1.0, dt)
		return
	if g.e != null and (not is_instance_valid(g.e) or g.e.hp <= 0): _fell(g)
	if g.e == null and Deep.box(DeepData.HALL).has_point(P.position):
		g.t -= dt
		if g.t <= 0: _wake(world, g)
	# what lies still on the plate, and you; a golem on its feet only shakes it
	var still := 0
	for b in g.bodies: if on_plate(b.p): still += DeepData.WEIGHS.golem
	var shakes := false
	if g.e != null and on_plate(g.e.position):
		if g.e.stun > 0 or g.e.frozen > 0 or g.e.st.plant > 0: still += DeepData.WEIGHS.golem
		else: shakes = true
	for k in Grip.rocks: if not Grip.in_hand(k) and on_plate(k.p): still += int(k.weighs)
	if on_plate(P.position):
		still += DeepData.WEIGHS.you + Grip.weight_held()
		Deep._once("weigh", DeepData.WEIGH_YOU)
	if still >= DeepData.WEIGH_NEED:
		g.sink += dt / DeepData.WEIGH_SECS * still / DeepData.WEIGH_NEED
		if g.sink >= 1: Deep._solve("golems")
	else:
		if shakes: Deep._once("shakes", DeepData.WEIGH_SHAKES)
		g.sink = move_toward(g.sink, .3 * still / DeepData.WEIGH_NEED + (.12 + .05 * sin(Run.time * 9) if shakes else 0.0), dt * .3)


static func _wake(world: GameWorld, g: Dictionary) -> void:
	g.i = g.next
	# (the one that fell and crumbled has put itself together again by its turn)
	g.bodies = g.bodies.filter(func(b: Dictionary) -> bool: return b.i != g.i)
	var p := at(DeepData.GOLEMS[g.i])
	g.e = world.add_creature(Enemy.make("minegolem", p, Rules.zone_levels(Run.zone.id)[1]))
	g.e.aggro = true
	g.e.stun = 1.0
	Deep._puff(p, 80, 6)
	Sound.play("hit_earth", p)
	Run.shake = maxf(Run.shake, .4)
	Deep._once("woke", DeepData.WOKE)


## Down it goes, and there it stays: on the plate, it is the weight; anywhere else, the next one stirs.
static func _fell(g: Dictionary) -> void:
	var p: Vector2 = g.e.position if is_instance_valid(g.e) else at(DeepData.GOLEMS[g.i])
	g.e = null
	g.bodies.append({"p": p, "i": g.i, "age": 0.0})
	g.next = (g.i + 1) % DeepData.GOLEMS.size()
	g.t = DeepData.NEXT_GOLEM
	Run.shake = maxf(Run.shake, .5)
	Deep._puff(p, 90, 6)
	if not on_plate(p): Run.toast(T(DeepData.FELL_OUT), Color("#e8d9c0"))


# ---------------------------------------------------------------- the sand counterweight

static func _on_tank(el: String, held: bool, force: float) -> void:
	var m: Dictionary = Deep.w.tank
	if Deep._d().sand: return
	m.sway = 1.0
	if el == "sand":
		Deep._strike(m, held, force)
		return
	var line: String = DeepData.TANK_SAYS.get(el, "")
	if line == "" or Run.time - m.say < 2.5: return
	m.say = Run.time
	Run.txt(m.e.x, m.e.y - 60, T(line), MagicData.ELEMENTS[el].c, true, 2.6)


static func _sand(P: Player, dt: float) -> void:
	var m: Dictionary = Deep.w.tank
	m.sway = maxf(0, m.sway - dt * .5)
	if Deep._d().sand:
		m.k = move_toward(m.k, 1.0, dt / 2.0)
		if m.k >= 1 and Deep.w.door != null:
			Deep.w.door.queue_free()
			Deep.w.door = null
		return
	# (it does not leak: what it has taken stays while you are here)
	m.held = maxf(0, m.held - dt)
	if m.held > 0: m.c += SpireData.HELD * dt
	if m.c < DeepData.TANK_NEED: return
	Deep._d().sand = true
	m.e.no_death = true
	m.e.hp = 0.0
	m.e = null
	Sound.play("grille", at(DeepData.TANK))
	Run.shake = maxf(Run.shake, .4)
	Run.toast(T(DeepData.TANK_FULL), Color("#ffe2a0"))
	Save.save()


# ---------------------------------------------------------------- what the button does here

static func near(p: Vector2) -> String:
	var r: Dictionary = Deep.w.ride
	if r.on: return "deep:jump" if not over_gap(cart_at()) else "deep:hold"
	if r.mode == "wait" and p.distance_to(cart_at()) < DeepData.NEAR: return "deep:ride"
	if r.mode == "dead" and p.distance_to(cart_at()) < DeepData.NEAR: return "deep:haul"
	return ""


static func use(what: String) -> void:
	var r: Dictionary = Deep.w.ride
	match what:
		"deep:ride", "deep:haul":
			r.on = true
			r.dash = Run.P.dash_cd
			r.hit = []
			if what == "deep:ride":
				r.mode = "run"
				r.v = .6
				Sound.play("latch", Run.P.position)
				Deep._once("ride", DeepData.RIDE_SAY)
			else: _haul()
		"deep:jump": _off(Run.P)


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Deep.w.get("ride") == null or Deep.w.sw[0].is_empty(): return
	_draw_track()
	_draw_corridor()
	_draw_weigh()
	_draw_sand()


func _draw_track() -> void:
	var S := DeepData.T
	# the trestle over the drop: beams, nothing to walk on
	var y: float = DeepData.TRACK[3][1] * S
	var half: float = CrossData.SITES.deep1.w / 2
	for x in range(-3, 4):
		var p := Vector2(gap() + x * half / 3, y)
		draw_line(p + Vector2(0, -46), p + Vector2(0, 46), Deep.WOOD_D.darkened(.25), 12)
	for o in [-40, 40]: draw_line(Vector2(gap() - half - 30, y + o), Vector2(gap() + half + 30, y + o), Deep.WOOD_D, 11)
	var sw: Array = Deep._d().sw
	Deep.draw_rail(self, route(false, false), DeepData.LOCKS[0], 999)
	Deep.draw_rail(self, route(true, false), DeepData.LOCKS[1], 999)
	Deep.draw_rail(self, route(true, true), 0, 999, 1.4)
	# the blades: the way that is set shines
	for i in 2:
		if not Deep.seen(self, at(DeepData.SWITCHES[i]), 500): continue
		var path: Array = route(sw[0], sw[1]) if i == 0 else route(true, sw[1])
		for o in [-15, 15]:
			var pts := PackedVector2Array()
			for k in 9:
				var s: float = DeepData.LOCKS[i] + k * .55
				pts.append(Deep.rail_at(path, s) + Deep.dir_at(path, s).orthogonal() * o)
			draw_polyline(pts, Color("#e8dcc0"), 5, true)
		_draw_switch(i)
	# buffers at the dead ends
	for i in 2:
		var p := at(DeepData.DEAD[i]) + Vector2(0, 46)
		draw_line(p + Vector2(-44, 4), p + Vector2(44, 4), Color(0, 0, 0, .4), 20)
		draw_line(p + Vector2(-44, 0), p + Vector2(44, 0), Deep.WOOD, 18)
		draw_line(p + Vector2(-44, 0), p + Vector2(44, 0), Color("#b8432e"), 5)
	_draw_pit()
	var r: Dictionary = Deep.w.ride
	if r.mode == "gone": return
	# the chain that hauls it up
	if r.mode == "back": Deep.chain(self, at(DeepData.TRACK[0]) + Vector2(0, -70), cart_at(), .1, .8)
	Deep.draw_cart(self, cart_at(), Deep.dir_at(_path(), r.s).angle(), 1.0, true)


## A target on a post, its arrow turned the way the rails are set.
func _draw_switch(i: int) -> void:
	var c := at(DeepData.SWITCHES[i])
	var u: float = Deep.w.sw[i].turn
	draw_circle(c + Vector2(5, 8), 30, Color(0, 0, 0, .4))
	draw_circle(c, 30, Deep.IRON_D)
	draw_circle(c, 25, Color("#a03a28"))
	draw_circle(c, 17, Color("#e8dcc0"))
	# (i 0: down or up the page; i 1: down or on)
	var a := lerp_angle(PI / 2, -PI / 2 + .01 if i == 0 else 0.0, u)
	var d := Vector2.from_angle(a)
	draw_line(c - d * 13, c + d * 9, Color("#3a1f18"), 6, true)
	draw_colored_polygon(PackedVector2Array([c + d * 17, c + d * 4 + d.orthogonal() * 9, c + d * 4 - d.orthogonal() * 9]), Color("#3a1f18"))


func _draw_pit() -> void:
	var c := at(DeepData.PIT)
	var R: float = DeepData.PIT_R * DeepData.T
	var u: float = Deep.w.basket
	draw_circle(c, R + 9, Color("#4a3c30"))
	draw_circle(c, R, Color("#0b0807"))
	var k := 1 - .75 * u
	if u < .99:
		var h: float = DeepData.BASKET[2] * DeepData.T / 2 * k
		draw_rect(Rect2(c - Vector2(h, h), Vector2(h, h) * 2), Deep.WOOD.darkened(.8 * u))
		for q in 5: draw_line(c + Vector2(-h, -h + (q + .5) * h * .4), c + Vector2(h, -h + (q + .5) * h * .4), Deep.WOOD_D.darkened(.8 * u), 3)
		draw_rect(Rect2(c - Vector2(h, h), Vector2(h, h) * 2), Deep.IRON_D, false, 7 * k)
		for q in 4: draw_line(c + Vector2.from_angle(PI / 4 + q * PI / 2) * h * 1.3, c + Vector2.from_angle(PI / 4 + q * PI / 2) * R, Color(Deep.IRON, 1 - u), 4, true)
	Deep.chain(self, c + Vector2(0, -R - 6), c + Vector2(-150, -R - 60), 0.0 if done("track") else 1.0)


func _draw_corridor() -> void:
	var S := DeepData.T
	var R: Dictionary = DeepData.BOULDER
	var y: float = R.y * S
	# the groove it has worn, and the two holes: out of one, into the other
	for o in [-1.0, 1.0]: draw_line(Vector2(R.from * S, y + o * 40), Vector2(R.to * S, y + o * 40), Color("#1a120d", .35), 7)
	draw_line(Vector2(R.from * S, y), Vector2(R.to * S, y), Color("#1a120d", .22), 84)
	for x in [R.from, R.to]:
		draw_circle(Vector2(x * S + (40 if x == R.to else -30), y), R.r * S + 10, Color("#0b0807"))
		draw_arc(Vector2(x * S + (40 if x == R.to else -30), y), R.r * S + 10, 0, TAU, 40, Color("#4a3c30"), 6, true)


func _draw_weigh() -> void:
	var g: Dictionary = Deep.w.gol
	var c := at(DeepData.WEIGH)
	var R: float = DeepData.WEIGH_R * DeepData.T
	var u: float = g.sink
	if not Deep.seen(self, c, 1100): return
	draw_circle(c, R + 14, Color("#0f0b09"))
	draw_circle(c, R * (1 - .05 * u), Deep.STONE.darkened(.1 + .35 * u))
	draw_arc(c, R - 16, 0, TAU, 72, Deep.STONE.darkened(.45), 6, true)
	for q in 12: draw_line(c + Vector2.from_angle(q * TAU / 12) * R * .5, c + Vector2.from_angle(q * TAU / 12) * (R - 20), Deep.STONE.darkened(.4), 5, true)
	# a golem carved in the middle: arms, shoulders and head
	draw_circle(c, R * .42, Deep.STONE.darkened(.32 + .2 * u))
	golem(self, c, 38, PI / 2, Deep.STONE.darkened(.12 + .3 * u), 0.0, false)
	Deep.chain(self, c + Vector2(R + 6, -20), at([46.4, 69.5]), 0.0 if done("golems") else 1.0)
	# asleep by the walls, and what is left of the ones that fell
	for i in DeepData.GOLEMS.size():
		if (g.e != null and g.i == i) or g.bodies.any(func(b: Dictionary) -> bool: return b.i == i): continue
		var p := at(DeepData.GOLEMS[i])
		draw_circle(p + Vector2(4, 8), 54, Color(0, 0, 0, .4))
		golem(self, p, 42, (at(DeepData.WEIGH) - p).angle(), Color("#8a7a6c").darkened(.2), 0.0, false)
	for b in g.bodies:
		var k: float = minf(1, b.age / .3)
		draw_circle(b.p + Vector2(4, 6), 60 * k, Color(0, 0, 0, .35))
		golem(self, b.p, 42, .7 + b.i * 2.1, Color("#5e5048").darkened(.2), .5 * k, false)
		for q in 7: Deep.stone(self, b.p + Vector2.from_angle(q * .9 + b.i) * (48 + 20 * Effects.hh(q * 3.7)) * k, 7 + 6 * Effects.hh(q * 5.1), Color("#5e5048"))


## A golem from above: two great arms, shoulders, a small head, the glow in its chest. fallen: how far its parts lie apart.
static func golem(ci: CanvasItem, p: Vector2, r: float, a: float, c: Color, fallen: float, awake: bool, swing := 0.0) -> void:
	ci.draw_set_transform(p, a)
	for s in [-1.0, 1.0]:
		var arm := Vector2(r * (.45 + .28 * swing * s + .5 * fallen), s * r * (.98 + .55 * fallen))
		ci.draw_circle(arm, r * .46, c.darkened(.4))
		ci.draw_circle(arm, r * .39, c.darkened(.08))
		ci.draw_circle(arm + Vector2(r * .38, 0), r * .27, c.darkened(.4))
		ci.draw_circle(arm + Vector2(r * .38, 0), r * .21, c.lightened(.08))
	var body := PackedVector2Array()
	for q in 9: body.append(Vector2.from_angle(q * TAU / 9 + .2) * Vector2(r * .72, r * .98) * (.92 + .16 * Effects.hh(q * 2.3)))
	ci.draw_colored_polygon(body, c.darkened(.42))
	for q in 9: body[q] *= .87
	ci.draw_colored_polygon(body, c)
	ci.draw_line(Vector2(-r * .4, -r * .5), Vector2(-r * .1, r * .1), c.darkened(.4), 3, true)
	ci.draw_line(Vector2(-r * .1, r * .1), Vector2(-r * .35, r * .55), c.darkened(.4), 3, true)
	ci.draw_circle(Vector2(r * (.34 + .8 * fallen), r * .3 * fallen), r * .34, c.darkened(.45))
	ci.draw_circle(Vector2(r * (.34 + .8 * fallen), r * .3 * fallen), r * .28, c.lightened(.14))
	if awake:
		var beat := Deep.pulse(20)
		for s in [-1.0, 1.0]: ci.draw_circle(Vector2(r * .5, s * r * .11), r * .07, Color("#ffb060"))
		ci.draw_circle(Vector2(-r * .2, 0), r * .2, Color("#ff7a3a", .5 + .5 * beat))
	ci.draw_set_transform(Vector2.ZERO)


## The mine's own creature, awake (Enemy._draw).
static func draw_golem(e: Enemy) -> void:
	e.draw_circle(Vector2(5, 9), e.r * 1.2, Color(0, 0, 0, .4))
	var c := Color("#bfe9ff") if e.frozen > 0 else (Color("#8f88a0") if e.stun > 0 else Color("#8a7a6c"))
	golem(e, Vector2.ZERO, e.r, (Run.P.position - e.position).angle() if Run.P != null else 0.0, c, 0.0, e.stun <= 0, sin(Run.time * 5) if e.stun <= 0 and e.frozen <= 0 else 0.0)


func _draw_sand() -> void:
	var S := DeepData.T
	var m: Dictionary = Deep.w.tank
	var u: float = m.k
	# the door: a slab in the rock, without a handle
	var b := Deep.box(DeepData.DOOR)
	if u < 1:
		var up := Rect2(b.position, Vector2(b.size.x, b.size.y * (1 - u)))
		draw_rect(up.grow(5), Color("#17110d"))
		draw_rect(up, Deep.STONE.darkened(.25))
		draw_rect(up.grow(-7), Deep.STONE.darkened(.12))
		if up.size.y > 40: draw_arc(up.get_center(), 16, 0, TAU, 24, Deep.STONE.darkened(.45), 4, true)
	else:
		draw_rect(Rect2(b.position, Vector2(b.size.x, 9)), Deep.STONE.darkened(.4))
	# under the tank: a torn sack, and the little sand it left
	var sack := at(DeepData.SACK)
	for q in 9: draw_circle(sack + Vector2(22 + 26 * Effects.hh(q * 1.7), 30 * (Effects.hh(q * 4.1) - .4)), 5 + 7 * Effects.hh(q * 2.9), Color("#c8a868", .75))
	var pts := PackedVector2Array()
	for q in 10: pts.append(sack + Vector2.from_angle(q * TAU / 10) * Vector2(24, 17) * (.82 + .3 * Effects.hh(q * 6.1)))
	draw_colored_polygon(pts, Color("#6a5436"))
	draw_line(sack + Vector2(6, -10), sack + Vector2(20, 8), Color("#2e2418"), 5, true)
	# (the usual small sign, when you are near)
	var near_ := clampf(1 - (Run.P.position.distance_to(at(DeepData.TANK)) - 3 * S) / (3 * S), 0, 1)
	if near_ > 0 and u == 0:
		for q in 8:
			var t := fmod(Run.time * .32 + Effects.hh(q * 9.7), 1.0)
			draw_circle(at(DeepData.TANK) + Vector2(16 * (Effects.hh(q) - .5), 26 + 40 * t), 1.8, Color("#ffe2a0", near_ * .8 * sin(t * PI)))


## Over people: the boulder, the hanging tank and its chain.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Deep.w.get("ride") == null or Run.P == null: return
		var S := DeepData.T
		var r: Dictionary = Deep.w.boulder
		var R: Dictionary = DeepData.BOULDER
		if r.x >= 0:
			var c := Vector2(r.x, R.y) * S
			var k: float = minf(1, minf((r.x - R.from) / 1.6 + .2, (R.to - r.x) / 1.2 + .25))
			var big: float = R.r * S * k
			draw_circle(c + Vector2(12, 18), big, Color(0, 0, 0, .45))
			draw_circle(c, big, Color("#3e352d"))
			draw_circle(c, big * .94, Color("#75695c"))
			draw_circle(c + Vector2(-.2, -.24) * big, big * .62, Color("#877a6b"))
			# its cracks turn with it
			for q in 7:
				var a := q * 1.9
				var turn: float = fposmod(r.x / R.r + q * .9, TAU)
				if cos(turn) < -.15: continue
				var p := c + Vector2(sin(turn), sin(a) * .8 * maxf(0, cos(turn) + .2)) * big * .84
				draw_line(p, p + Vector2.from_angle(a) * big * .3 * maxf(0, cos(turn)), Color("#3e352d"), 6, true)
			if not r.still:
				for q in 6: draw_circle(c + Vector2(-big * (.9 + .35 * q), (Effects.hh(floorf(Run.time * 8) + q) - .5) * big * 1.6), 9 + 5 * q, Color("#b8a88e", .16))
		var m: Dictionary = Deep.w.tank
		var u: float = m.k
		var c := Deep.at(DeepData.TANK) + Vector2(sin(Run.time * 5) * 14 * m.sway, 46 * u)
		var post := Deep.at(DeepData.TANK_POST)
		var door := Deep.box(DeepData.DOOR)
		draw_line(post, Deep.at(DeepData.TANK) + Vector2(0, -16), Deep.WOOD_D, 13, true)
		draw_line(post, Deep.at(DeepData.TANK) + Vector2(0, -16), Deep.WOOD, 6, true)
		draw_circle(post, 14, Deep.WOOD_D)
		Deep.chain(self, Deep.at(DeepData.TANK) + Vector2(0, -16), door.position + Vector2(door.size.x / 2, 0), .35 * (1 - u), .8)
		draw_line(Deep.at(DeepData.TANK) + Vector2(0, -16), c, Deep.IRON_D, 5, true)
		draw_circle(c + Vector2(9, 14), 40, Color(0, 0, 0, .35))
		draw_circle(c, 40, Deep.IRON_D)
		draw_circle(c, 35, Deep.WOOD)
		for q in [35, 22]: draw_arc(c, q, 0, TAU, 40, Deep.IRON_D, 4, true)
		# its narrow mouth, and what is in it
		var full := maxf(u, clampf(m.c / DeepData.TANK_NEED, 0, 1))
		draw_circle(c, 15, Color("#14100c"))
		if full > 0: draw_circle(c, 15 * sqrt(full), Color("#d8b870"))


class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Run.quiet or Run.P == null: return
		var say: String = {"deep:ride": DeepData.RIDE_IN, "deep:haul": DeepData.HAUL, "deep:jump": DeepData.JUMP}.get(Run.talk_to, "")
		if say != "": Look.wtext(self, Look.BODY, 14, tr(say).format({"key": Controls.prompt("interact")}), DeepSouth.cart_at() + Vector2(0, -54), Color("#ffd76a"))

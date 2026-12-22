class_name Deep
extends Node2D
## Stoneheart Deep (v0.87; its south side and the sand door are in deep_south.gd): the mine under Greystone Quarry, one big floor round a heart that beats. Places, numbers
## and words are in DeepData. The static part is the floor's working: the slab and its chains, the balance and its
## cart, the props and their ceiling; this node draws the floor and Over what stands above people. Props, the cart and
## the ceiling are stand-ins in Run.E; Combat.hit_enemy hands their hits to hit().
## The drawings are stand-ins, until the Cartographer's come.

## What lives while you are in the mine.
static var w := {}


static func T(s: String) -> String: return TranslationServer.translate(s)
static func on(zone: Zone) -> bool: return zone != null and zone.def.has("deep")
static func at(v) -> Vector2: return Vector2(v[0], v[1]) * DeepData.T
static func box(r) -> Rect2: return Rect2(r[0] * DeepData.T, r[1] * DeepData.T, r[2] * DeepData.T, r[3] * DeepData.T)


static var _view := Rect2()
static var _view_f := -1

## What is on the screen, with a margin: the mine is one big floor, and drawing all of it every frame halved the frame
## rate (until v0.91). For things drawn in the world's own coordinates.
static func view(ci: CanvasItem) -> Rect2:
	if _view_f != Engine.get_frames_drawn():
		_view_f = Engine.get_frames_drawn()
		_view = (ci.get_viewport().get_canvas_transform().affine_inverse() * ci.get_viewport_rect()).grow(120)
	return _view


static func seen(ci: CanvasItem, p: Vector2, r: float) -> bool: return view(ci).grow(r).has_point(p)


## The mine's part of the save: counterweights down, props gone, where the cart is, the waystone.
static func _d() -> Dictionary:
	if not Save.d.get("deep") is Dictionary: Save.d.deep = {}
	var s: Dictionary = Save.d.deep
	for k in ["done", "props"]:
		if not s.has(k): s[k] = []
	for k in ["way", "loose"]:
		if not s.has(k): s[k] = {}
	if not s.has("cart"): s.cart = DeepData.CART_AT
	if not s.has("ore"): s.ore = false
	if not s.has("sw"): s.sw = [false, false]
	if not s.has("sand"): s.sand = false
	return s


static func done(which: String) -> bool: return _d().done.has(which)
static func open() -> bool: return DeepData.OPENS.all(func(k: String) -> bool: return done(k))
static func prop_gone(i: int) -> bool: return _d().props.any(func(k) -> bool: return int(k) == i)


# ---------------------------------------------------------------- building the floor

static func build(zone: Zone) -> void:
	w = {"beat": 0.0, "beats": 0, "age": 9.0, "lift": {}, "glance": {}, "gates": {}, "cart": null, "cart_e": null, "v": 0.0, "bal": 0.0, "said": {},
		"props": [], "ceiling": null, "fall": -1.0, "shut": null, "rubble": null, "dust": [], "ropes": {}}
	for k in DeepData.CORNERS: w.lift[k] = 1.0 if done(k) else 0.0
	var S := DeepData.T
	var low := func(b: Rect2) -> void: zone.map.rects.append([b.position.x, b.position.y, b.size.x, b.size.y, Zone.LOW])
	var post := func(p, r: float) -> void: zone.map.circles.append([p[0] * S, p[1] * S, r * S, Zone.LOW])
	low.call(box(DeepData.SLAB))
	for r in DeepData.PITS: low.call(box(r))
	post.call(DeepData.WAYSTONE, .5)
	post.call(DeepData.CHUTE, .9)
	post.call(DeepData.CHUTE_LEVER, .3)
	post.call(DeepData.WINCH, .9)
	for k in DeepData.SHORTCUTS:
		w.gates[k] = null if done(k) else _disc(zone, at(DeepData.SHORTCUTS[k]), DeepData.SHORTCUT_R * S, Zone.L_WALK | Zone.L_MAGIC)
	w.cart = _disc(zone, cart_at(_d().cart), DeepData.CART_R * S, Zone.L_WALK)
	DeepSouth.build(zone)
	var view := Deep.new()
	view.name = "Deep"
	view.z_index = -9
	zone.add_child(view)
	var over := Over.new()
	over.z_index = 5
	zone.add_child(over)
	var words := Words.new()
	words.z_index = 7
	words.visibility_layer = GameWorld.LABELS
	zone.add_child(words)


static func _disc(zone: Zone, p: Vector2, r: float, layer: int) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = r
	cs.shape = sh
	b.add_child(cs)
	b.position = p
	zone.add_child(b)
	return b


static func lay(world: GameWorld, zone: Zone) -> void:
	if not on(zone): return
	w.cart_e = Spire._stand_in(world, w.cart.position, DeepData.CART_R, "cart0")
	DeepSouth.lay(world, zone)
	Grip.things.append({"r": DeepData.CART_R * DeepData.T, "at": func() -> Vector2: return cart_at(_d().cart), "sides": _cart_sides, "shift": _cart_shift,
		"turn": func(way: Vector2) -> Vector2: return rail_dir(_d().cart) * signf(way.dot(rail_dir(_d().cart))),
		"speed": func() -> float: return float(DeepData.PUSH.full if _d().ore else DeepData.PUSH.empty) * DeepData.T, "free": func() -> bool: return absf(w.bal) < .1})
	for i in DeepData.LOOSE.size():
		var where: Array = _d().loose.get(str(i), [DeepData.LOOSE[i][0] * DeepData.T, DeepData.LOOSE[i][1] * DeepData.T])
		var k := Grip.add_rock(Vector2(where[0], where[1]), DeepData.LOOSE_R, DeepData.WEIGHS.you, func(p: Vector2) -> void:
			_d().loose[str(i)] = [p.x, p.y]
			Save.save())
		k.age = 1.0
		k.i = i
	for i in DeepData.PROPS.size():
		var gone := prop_gone(i)
		w.props.append({"e": null if gone else Spire._stand_in(world, at(DeepData.PROPS[i]), DeepData.PROP_R, "prop%d" % i),
			"body": null if gone else _disc(zone, at(DeepData.PROPS[i]), .4 * DeepData.T, Zone.L_WALK), "c": 0.0, "burn": -1.0, "last": -9.0, "down": 9.0})
	if done("props"): return
	w.ceiling = {"e": Spire._stand_in(world, at(DeepData.PLATE), 1.3, "ceiling0"), "c": 0.0, "held": 0.0, "last": -9.0}
	if _held_up() == 0: w.fall = DeepData.COLLAPSE


static func is_stand_in(e: Enemy) -> bool:
	return e.trouble == "cart0" or e.trouble.begins_with("prop") or e.trouble == "ceiling0" or e.trouble == "rubble0" or DeepSouth.is_stand_in(e.trouble)


## Your magic (or a creature's, that missed you) on the mine's things.
static func hit(e: Enemy, el: String, form := "") -> void:
	var held: bool = form in SpireData.HELD_FORMS
	var force: float = SpireData.IMPULSE.get(form, .6)
	if DeepSouth.is_stand_in(e.trouble): return DeepSouth.hit(e, el, held, force)
	match e.trouble:
		"cart0":
			if el not in DeepData.SHOVES or absf(w.bal) > .1: return
			var way := _way(_d().cart, w.cart.position - Run.P.position)
			# the wind's lance drags things toward you, the cart as well
			if el == "wind" and form == "lance": way = -way
			var most: float = DeepData.SHOVE.full if _d().ore else DeepData.SHOVE.empty
			if held: w.v = way * most * .7
			elif Run.time - float(w.get("shoved", -9.0)) > SpireData.BLOW_GAP:
				w.shoved = Run.time
				w.v = clampf(w.v + way * most * force / 1.2, -most * 1.6, most * 1.6)
		"ceiling0":
			if el == "earth" and _strike(w.ceiling, held, force) >= DeepData.CEILING_NEED: _creak()
		"rubble0":
			if _strike(w.rubble, held, force) >= DeepData.SHUT_NEED: _clear_out()
		_:
			var i := int(e.trouble.substr(4))
			var p: Dictionary = w.props[i]
			if p.e == null: return
			if el == "fire":
				if p.burn < 0: p.burn = DeepData.BURNS
			elif _strike(p, held, force) >= DeepData.PROP_NEED: _knock_out(i)


## One blow, or a held form's touch, on something that has to be worn down: how much it has taken.
static func _strike(m: Dictionary, held: bool, force: float) -> float:
	if held: m.held = .35
	elif Run.time - float(m.last) > SpireData.BLOW_GAP:
		m.last = Run.time
		m.c = minf(SpireData.MOMENTUM_MAX, m.c + force)
	return m.c


# ---------------------------------------------------------------- each frame

static func update(world: GameWorld, dt: float) -> void:
	if not on(world.zone) or w.is_empty() or w.cart_e == null: return
	var P := world.player
	_heart(P, dt)
	_cart(P, dt)
	_balance(world.zone, P, dt)
	_props(world, P, dt)
	DeepSouth.update(world, P, dt)
	for k in w.lift: w.lift[k] = move_toward(w.lift[k], 1.0 if done(k) else 0.0, dt / 1.8) if w.glance.is_empty() or w.glance.t > .7 else w.lift[k]
	for d in w.dust: d.t -= dt
	w.dust = w.dust.filter(func(d: Dictionary) -> bool: return d.t > 0)
	if not w.glance.is_empty():
		w.glance.t += dt
		P.iframes = maxf(P.iframes, .2)
		if w.glance.t >= DeepData.GLANCE: w.glance = {}
	if P.position.distance_to(at(DeepData.WAYSTONE)) < DeepData.NEAR * 1.3 and _d().way.is_empty():
		var q := at(DeepData.WAKE)
		_d().way = {"zone": world.zone.id, "x": q.x, "y": q.y}
		Sound.play("waystone", at(DeepData.WAYSTONE))
		Run.toast(T(DeepData.WAYSTONE_SAY), Color("#ffd9a8"))
		Save.save()


## Where you wake after falling here (the floors under the slab as well).
static func waystone_back(zone_id: String) -> Dictionary: return _d().way if zone_id.begins_with("deep") else {}


static func _once(what: String, line: String, c := Color("#e8d9c0")) -> void:
	if w.said.has(what): return
	w.said[what] = true
	Run.toast(T(line), c)


## The heart beats faster with each corner lifted. The light leaves it at every beat; now and then a rock comes loose.
static func _heart(P: Player, dt: float) -> void:
	w.age += dt
	# (its master is down: nothing beats under the slab, until you next load the game)
	if Run.boss_down.get("stoneheart", false): return
	w.beat -= dt
	if w.beat > 0: return
	w.beat = DeepData.BEAT[mini(_d().done.size(), DeepData.BEAT.size() - 1)]
	w.beats += 1
	w.age = 0.0
	var c := at(DeepData.HEART)
	Sound.play("heart", c)
	if w.beats % DeepData.FALL_EVERY or not w.glance.is_empty() or P.position.distance_to(c) < 13 * DeepData.T: return
	var a := Run.rand() * TAU
	var p := P.position + Vector2.from_angle(a) * Run.rand() * DeepData.FALL.spread
	# (with your hands on something you can't step aside in time: beside you, never on you)
	if Grip.pushing(): p = P.position + Grip.held.way.orthogonal() * (1 if Run.rand() < .5 else -1) * (DeepData.FALL.r + P.r + 70 + 60 * Run.rand())
	var warn: float = DeepData.FALL.warn
	Run.TE.append({"kind": "ring", "x": p.x, "y": p.y, "x2": 0.0, "y2": 0.0, "r": DeepData.FALL.r, "w": 0.0, "t": warn, "total": warn, "el": "earth", "form": "ball",
		"dmg": 10 * pow(1.12, Rules.zone_levels(Run.zone.id)[1]), "hazard": true})


# ---------------------------------------------------------------- the cart

## s squares along the rails, in the world. Bends are quarter circles; s runs as if they were square, so it goes a
## little slower round them.
static func cart_at(s: float) -> Vector2: return rail_at(DeepData.RAILS, s)
static func rail_at(path: Array, s: float) -> Vector2:
	var from := 0.0
	var R := DeepData.BEND
	for i in range(1, path.size() - 1):
		var c := Vector2(path[i][0], path[i][1])
		var a := c - Vector2(path[i - 1][0], path[i - 1][1])
		var b := (Vector2(path[i + 1][0], path[i + 1][1]) - c).normalized()
		from += a.length()
		a = a.normalized()
		if absf(s - from) < R:
			var u := (s - from + R) / (2 * R) * PI / 2
			return (c - a * R + b * R - b * R * cos(u) + a * R * sin(u)) * DeepData.T
	return Forge.along(path, s) * DeepData.T


## Which way the rails run at s, toward the platform.
static func rail_dir(s: float) -> Vector2: return dir_at(DeepData.RAILS, s)
static func dir_at(path: Array, s: float) -> Vector2: return (rail_at(path, minf(Forge.length(path), s + .05)) - rail_at(path, maxf(0, minf(Forge.length(path), s) - .05))).normalized()


## Which way along the rails a push goes: 1 toward the platform, -1 toward the chute, 0 across them.
static func _way(s: float, push: Vector2) -> float:
	var k := push.normalized().dot(rail_dir(s))
	return signf(k) if absf(k) > .55 else 0.0


static func _rail() -> float: return Forge.length(DeepData.RAILS)
static func on_load() -> bool: return _d().cart >= DeepData.ON_LOAD


## From which sides hands can move it: before it and behind it, along the rails.
static func _cart_sides() -> Array: return [rail_dir(_d().cart), -rail_dir(_d().cart)]


## Your hands move it along the rails, bends and all.
static func _cart_shift(way: Vector2, by: float) -> bool:
	var was: float = _d().cart
	w.v = 0.0
	return _roll_to(was + by / DeepData.T * signf(way.dot(rail_dir(was))), false) and _d().cart != was


## Moves the cart there, unless you or a rock are in the way.
static func _roll_to(s: float, you: bool) -> bool:
	var c: Vector2 = w.cart.position
	var q := cart_at(clampf(s, 0, _rail()))
	var into := (q - c).normalized()
	var least: float = DeepData.CART_R * DeepData.T
	var stops: Array = Grip.rocks.filter(func(k: Dictionary) -> bool: return not Grip.in_hand(k)).map(func(k: Dictionary) -> Array: return [k.p, k.r])
	if you: stops.append([Run.P.position, Run.P.r])
	for k in stops:
		if q.distance_to(k[0]) < least + k[1] and into.dot(k[0] - c) > 0: return false
	w.roll = float(w.get("roll", 0.0)) + absf(s - _d().cart)
	if w.roll > 1.4:
		w.roll = 0.0
		Sound.play("creak", c)
	_d().cart = clampf(s, 0, _rail())
	w.cart.position = q
	w.cart_e.position = q
	return true


## A blow sets it rolling, and it slows.
static func _cart(_P: Player, dt: float) -> void:
	if absf(w.bal) >= .1: w.v = 0.0
	if w.v == 0: return
	var was: float = _d().cart
	if not _roll_to(was + w.v * dt, true) or _d().cart == was: w.v = 0.0
	w.v = move_toward(w.v, 0.0, DeepData.ROLL * dt)


# ---------------------------------------------------------------- the balance

## What is on the platform that takes the load, against you.
static func load_on() -> int:
	var n := 0
	if on_load(): n += DeepData.WEIGHS.cart + (DeepData.WEIGHS.ore if _d().ore else 0)
	return n + Grip.weight_in(box(DeepData.LOAD))


static func _balance(zone: Zone, P: Player, dt: float) -> void:
	var lift := box(DeepData.LIFT)
	var want := 0.0
	# a miner's brake: the platforms only run while someone stands on yours, and ease back level after
	if lift.has_point(P.position):
		# (what you carry weighs with you)
		var n: int = load_on() - DeepData.WEIGHS.you - Grip.weight_held() - Grip.weight_in(lift)
		want = 1.0 if n > 0 else (DeepData.SAG if n < 0 else 0.0)
		if n < 0: _once("lighter", DeepData.LIGHTER)
		elif n == 0: _once("even", DeepData.EVEN)
	elif w.bal >= 1 and P.position.y < lift.position.y: want = 1.0
	if w.bal != want:
		if w.bal == 0 or w.bal == 1: Sound.play("grille", lift.get_center())
		w.bal = move_toward(w.bal, want, DeepData.SWING * dt)
	var high := 1 if w.bal >= 1 else 0
	var h: Dictionary = zone.map.heights
	if int(h.cells[int(DeepData.LIFT[1]) * int(h.w) + int(DeepData.LIFT[0])]) == high: return
	for y in range(DeepData.LIFT[1], DeepData.LIFT[1] + DeepData.LIFT[3]):
		for x in range(DeepData.LIFT[0], DeepData.LIFT[0] + DeepData.LIFT[2]): h.cells[y * int(h.w) + x] = high


## Nobody steps on or off a platform on its way up or down.
static func gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float) -> Vector2:
	if not on(zone) or v == Vector2.ZERO or absf(w.get("bal", 0.0)) < .1: return v
	var out := v
	for q in [DeepData.LIFT, DeepData.LOAD]:
		# (yours is low enough to step off while it sags, and all the way up it is a piece of the ledge)
		if q == DeepData.LIFT and (w.bal < 0 or w.bal >= 1): continue
		var b := box(q)
		var inside := b.has_point(p)
		var room := b.grow(-r) if inside else b.grow(r)
		for axis in 2:
			var to := p
			to[axis] += out[axis] * dt
			if room.has_point(to) != inside and (not inside or absf(to[axis] - b.get_center()[axis]) > absf(p[axis] - b.get_center()[axis])): out[axis] = 0
	return out


## How much nearer to you a point is, for being on a platform that moves (drawn larger as it comes up).
static func size_at(p: Vector2) -> float:
	if not on(Run.zone) or w.is_empty(): return 1.0
	if box(DeepData.LOAD).has_point(p): return 1 - .11 * w.bal
	if box(DeepData.LIFT).has_point(p): return 1 + .11 * w.bal
	return 1.0


# ---------------------------------------------------------------- the props

static func _held_up() -> int:
	return range(DeepData.HOLDING).filter(func(i: int) -> bool: return not prop_gone(i)).size()


static func _props(world: GameWorld, P: Player, dt: float) -> void:
	# creatures' magic counts too: let one miss you
	for q in Run.PR:
		if q.team != "enemy" or q.get("struck", false): continue
		for p in w.props:
			if p.e != null and Vector2(q.x, q.y).distance_to(p.e.position) < p.e.r + q.r:
				q.struck = true
				hit(p.e, q.el, q.form)
				break
	for i in w.props.size():
		var p: Dictionary = w.props[i]
		p.down += dt
		if p.e == null: continue
		_wear(p, dt)
		if p.c >= DeepData.PROP_NEED: _knock_out(i)
		elif p.burn >= 0:
			p.burn -= dt
			if p.burn < 0: _knock_out(i)
	if w.rubble != null:
		_wear(w.rubble, dt)
		if w.rubble.c >= DeepData.SHUT_NEED: _clear_out()
	if w.ceiling != null:
		_wear(w.ceiling, dt)
		if w.ceiling.c >= DeepData.CEILING_NEED: _creak()
	var c := at(DeepData.PLATE)
	var near := P.position.distance_to(c) < DeepData.PLATE_R * DeepData.T
	if near and not done("props"): _once("plate", DeepData.PLATE_YOU)
	if w.fall < 0: return
	w.fall -= dt
	Run.shake = maxf(Run.shake, .5 * (1 - w.fall / DeepData.COLLAPSE))
	if w.fall <= 0: _come_down(world, c)


static func _wear(m: Dictionary, dt: float) -> void:
	m.held = maxf(0, float(m.get("held", 0.0)) - dt)
	m.c = minf(SpireData.MOMENTUM_MAX, m.c + SpireData.HELD * dt) if m.held > 0 else maxf(0, m.c - SpireData.DECAY * .5 * dt)


static func _drop(e: Enemy) -> void:
	e.no_death = true
	e.hp = 0.0


static func _knock_out(i: int) -> void:
	var p: Dictionary = w.props[i]
	if p.e == null: return
	_drop(p.e)
	p.e = null
	p.body.queue_free()
	p.down = 0.0
	_d().props.append(i)
	var c := at(DeepData.PROPS[i])
	Sound.play("hit_earth", c)
	Run.shake = maxf(Run.shake, .35)
	_puff(c, 60, 7)
	Save.save()
	if i >= DeepData.HOLDING: _shut_out()
	elif _held_up() == 0: _creak()


static func _creak() -> void:
	if w.fall >= 0 or done("props"): return
	w.fall = DeepData.COLLAPSE
	Run.toast(T(DeepData.CREAK), Color("#ffb08a"))
	Sound.play("creak", at(DeepData.PLATE))


## The ceiling is on the plate, and under it whoever stayed.
static func _come_down(world: GameWorld, c: Vector2) -> void:
	w.fall = -1.0
	var r := DeepData.CEILING_R * DeepData.T
	for e: Body in [Run.P] + Run.E:
		if e.hp <= 0 or e.position.distance_to(c) > r: continue
		if e is Enemy and e.trouble != "": continue
		Combat.deal(e, e.max * (DeepData.CRUSH if e == Run.P else DeepData.CRUSH_FOE), Color("#c8b89a"), false)
		Combat.stun_e(e, 1.0)
	for i in DeepData.HOLDING:
		if w.props[i].e != null:
			_drop(w.props[i].e)
			w.props[i].e = null
			w.props[i].body.queue_free()
			_d().props.append(i)
	_drop(w.ceiling.e)
	w.ceiling = null
	for q in 9: _puff(c + Vector2.from_angle(q * 2.4) * r * .75 * sqrt(q / 9.0), 170, 5)
	Run.shake = maxf(Run.shake, 1.0)
	Sound.play("hit_earth", c)
	_solve("props")


## You took the wrong ones: rubble in the way out, and what the noise brings.
static func _shut_out() -> void:
	if w.shut != null: return
	var b := box(DeepData.SHUT)
	w.shut = Forge._shut(Run.zone, b)
	var world: GameWorld = Run.zone.get_parent()
	w.rubble = {"e": Spire._stand_in(world, b.get_center(), 2.1, "rubble0"), "c": 0.0, "held": 0.0, "last": Run.time}
	_puff(b.get_center(), 160, 9)
	if b.grow(Run.P.r).has_point(Run.P.position):
		Combat.deal(Run.P, Run.P.max * DeepData.CRUSH * .5, Color("#c8b89a"), false)
		Run.P.position.y = b.position.y - Run.P.r - 4
	Run.shake = maxf(Run.shake, .8)
	Run.toast(T(DeepData.OUT_DOWN), Color("#ff9a7a"))
	for x in [-4.5, 4.5]:
		var e := world.add_creature(Enemy.make("pebble", b.get_center() + Vector2(x, -5.5) * DeepData.T, Rules.zone_levels(Run.zone.id)[1], "normal"))
		e.aggro = true


static func _clear_out() -> void:
	if w.shut == null: return
	_drop(w.rubble.e)
	w.rubble = null
	w.shut.queue_free()
	w.shut = null
	_puff(box(DeepData.SHUT).get_center(), 150, 9)
	Run.toast(T(DeepData.OUT_CLEAR), Color("#e8d9c0"))


static func _puff(p: Vector2, r: float, n: int) -> void:
	for i in n:
		var a := Run.rand() * TAU
		w.dust.append({"p": p + Vector2.from_angle(a) * r * .4 * Run.rand(), "v": Vector2.from_angle(a) * r * .5, "r": r * (.35 + .3 * Run.rand()), "t": 1.6, "total": 1.6})


## A rock has been set down here.
static func rock_set(p: Vector2) -> void:
	if on(Run.zone) and not done("props") and p.distance_to(at(DeepData.PLATE)) < DeepData.PLATE_R * DeepData.T: Run.toast(T(DeepData.PLATE_ROCK), Color("#e8d9c0"))


# ---------------------------------------------------------------- the slab

## A counterweight is down: its chain goes taut, its corner lifts, and the straight way to the hall opens.
static func _solve(which: String) -> void:
	if done(which): return
	_d().done.append(which)
	Sound.play("grille", Run.P.position)
	Run.toast(T(DeepData.LIFTED[which]), Color("#ffd9a8"))
	if open(): Run.toast(T(DeepData.OPENED), Color("#ffd9a8"))
	if w.gates.get(which) != null:
		w.gates[which].queue_free()
		w.gates[which] = null
	w.glance = {"t": 0.0, "to": at(DeepData.HEART)}
	Save.save()


static func glancing() -> bool: return on(Run.zone) and not w.get("glance", {}).is_empty()


## How far the view has gone from you to what it shows.
static func look_away() -> Vector2:
	if not glancing(): return Vector2.ZERO
	var t: float = w.glance.t
	var k := smoothstep(0, 1, minf(t / .7, (DeepData.GLANCE - t) / .6))
	return (w.glance.to - Run.P.position) * k


static func near(zone: Zone, p: Vector2) -> String:
	if not on(zone): return ""
	if p.distance_to(at(DeepData.CHUTE_LEVER)) < DeepData.NEAR and not _d().ore: return "deep:ore"
	if p.distance_to(at(DeepData.WINCH)) < DeepData.NEAR and not done("balance") and Heights.level(zone, p) >= 1: return "deep:winch"
	var south := DeepSouth.near(p)
	if south != "": return south
	if open() and p.distance_to(at(DeepData.DOWN.at)) < DeepData.NEAR: return "deep:down"
	return ""


static func use(what: String) -> void:
	match what:
		"deep:ore":
			if _d().cart > 1.0: Run.toast(T(DeepData.NO_CART), Color("#c99a66"))
			else:
				_d().ore = true
				Sound.play("hit_earth", at(DeepData.CHUTE))
				_puff(at(DeepData.CHUTE), 50, 5)
				Run.toast(T(DeepData.FILLED), Color("#e8d9c0"))
				Save.save()
		"deep:winch": _solve("balance")
		"deep:ride", "deep:haul", "deep:jump": DeepSouth.use(what)
		"deep:down": (Run.zone.get_parent() as GameWorld).enter_zone(DeepData.DOWN.zone, Vector2(DeepData.DOWN.x, DeepData.DOWN.y))


# ---------------------------------------------------------------- light

## How bright the veins are d squares from the heart: the beat runs outward and fades.
static func pulse(d: float) -> float:
	var t: float = w.get("age", 9.0) - d / DeepData.VEIN_SPEED
	return 0.0 if t < 0 else exp(-t / DeepData.VEIN_FADE * 2.2) * minf(1, t / .08)


## [[a, b, reach, strength]] for the darkness (Forge.Dark), beside your own lights.
static func lights() -> Array:
	var P := Run.P.position + look_away()
	var S := DeepData.T
	var c := at(DeepData.HEART)
	var out: Array = [[Run.P.position, Run.P.position, DeepData.YOUR_LIGHT, -1.0], [c, c, DeepData.HEART_LIGHT[0] * (1 + .12 * pulse(0)), DeepData.HEART_LIGHT[1] * (.6 + .4 * pulse(0))]]
	out.append_array(Hearth.lights())
	if not _d().way.is_empty(): out.append([at(DeepData.WAYSTONE), at(DeepData.WAYSTONE), 4.0 * S, -.7])
	for l in DeepData.LAMPS:
		var q := at(l)
		if q.distance_to(P) < 1500: out.append([q, q, DeepData.LAMP[0] * (1 + .03 * sin(Run.time * 7 + q.x)), DeepData.LAMP[1]])
	for q in Run.PR:
		if q.el in ["fire", "lightning"] and out.size() < 24: out.append([Vector2(q.x, q.y), Vector2(q.x, q.y), 3.5 * S, .6])
	for p in w.get("props", []):
		if p.e != null and p.burn >= 0: out.append([p.e.position, p.e.position, 5.0 * S, .7])
	for v in DeepData.VEINS:
		var d := 6.0
		for i in v.size() - 1:
			var a := at(v[i])
			var b := at(v[i + 1])
			d += a.distance_to(b) / S
			var k := pulse(d)
			if k > .06 and Geometry2D.get_closest_point_to_segment(P, a, b).distance_to(P) < 1000: out.append([a, b, 3.6 * S, .5 * k])
	return out


# ---------------------------------------------------------------- drawing (stand-ins)

const WOOD := Color("#7a5a38")
const WOOD_D := Color("#4a3420")
const IRON := Color("#8b8780")
const IRON_D := Color("#3a3734")
const STONE := Color("#8a8176")
const ROCK := Color("#6f6256")


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or w.get("cart_e") == null: return
	_draw_veins()
	_draw_rails()
	_draw_balance()
	if seen(self, at(DeepData.PLATE), DeepData.CEILING_R * DeepData.T + 100): _draw_plate()
	_draw_slab()
	for i in w.props.size():
		if seen(self, at(DeepData.PROPS[i]), 60): _draw_prop(i)
	if w.shut != null and seen(self, box(DeepData.SHUT).get_center(), 200): _heap(box(DeepData.SHUT), 5, 1 - .35 * w.rubble.c / DeepData.SHUT_NEED)
	for k in w.gates: _draw_gate(k)
	for l in DeepData.LAMPS:
		var p := at(l)
		if not seen(self, p, 0): continue
		draw_circle(p + Vector2(3, 4), 9, Color(0, 0, 0, .4))
		draw_circle(p, 9, IRON_D)
		draw_circle(p, 6, Color("#ffb347"))
		draw_circle(p, 3, Color("#fff0c0"))
	var p := at(DeepData.WAYSTONE)
	var awake: bool = not _d().way.is_empty()
	draw_circle(p + Vector2(4, 6), 24, Color(0, 0, 0, .4))
	draw_circle(p, 24, STONE.darkened(.35))
	draw_circle(p, 18, STONE)
	draw_arc(p, 11, 0, TAU, 24, Color("#bfe4ff") if awake else IRON_D, 3, true)
	draw_circle(p, 4, Color("#e8f8ff") if awake else IRON_D)
	_draw_cart()


## A wavering line through points, always the same for the same points.
static func crooked(pts: PackedVector2Array, by: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var n := maxi(1, int(pts[i].distance_to(pts[i + 1]) / 26))
		var side := (pts[i + 1] - pts[i]).normalized().orthogonal()
		for k in n: out.append(pts[i].lerp(pts[i + 1], float(k) / n) + side * (Effects.hh(pts[i].x + k * 13.7 + i) - .5) * 2 * by)
	out.append(pts[-1])
	return out


func _vein(i: int) -> PackedVector2Array:
	if not w.ropes.has(i): w.ropes[i] = crooked(PackedVector2Array(DeepData.VEINS[i].map(func(v: Array) -> Vector2: return at(v))), 11)
	return w.ropes[i]


func _draw_veins() -> void:
	var c := at(DeepData.HEART)
	var on_screen := view(self)
	for i in DeepData.VEINS.size():
		var pts := _vein(i)
		var d := pts[0].distance_to(c) / DeepData.T
		draw_polyline(pts, Color("#2a1814"), 9, true)
		draw_polyline(pts, Color("#6a2a1c"), 4, true)
		for k in pts.size() - 1:
			d += pts[k].distance_to(pts[k + 1]) / DeepData.T
			if not on_screen.has_point(pts[k]): continue
			var on_ := pulse(d)
			if on_ > .03:
				draw_line(pts[k], pts[k + 1], Color("#ff7a3a", .35 * on_), 16, true)
				draw_line(pts[k], pts[k + 1], Color("#ff9a4a").lerp(Color("#fff0c8"), on_ * .7) * Color(1, 1, 1, minf(1, on_ * 1.4)), 5, true)
			if k % 5 == 2:
				var side := (pts[k + 1] - pts[k]).normalized().rotated(.9 if k % 2 else -.9) * (16 + 18 * Effects.hh(pts[k].x))
				draw_line(pts[k], pts[k] + side, Color("#6a2a1c").lerp(Color("#ff9a4a"), on_), 2.5, true)


func _draw_rails() -> void:
	# (as far as the platform, which has its own)
	if not w.ropes.has("rails"):
		var end := 0.0
		while end < _rail() and not on_platform_way(end): end += .1
		w.ropes.rails = end
	draw_rail(self, DeepData.RAILS, 0, w.ropes.rails)
	# the chute and its lever
	var c := at(DeepData.CHUTE)
	draw_circle(c + Vector2(5, 7), 46, Color(0, 0, 0, .4))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-34, -30), c + Vector2(44, -44), c + Vector2(44, 44), c + Vector2(-34, 30)]), WOOD_D)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-28, -22), c + Vector2(38, -36), c + Vector2(38, 36), c + Vector2(-28, 22)]), WOOD)
	for q in 9: _stone(c + Vector2(4 + 24 * (Effects.hh(q * 3.1) - .3), 50 * (Effects.hh(q * 7.7) - .5)), 10, ORE)
	var lv := at(DeepData.CHUTE_LEVER)
	draw_circle(lv, 11, IRON_D)
	draw_line(lv, lv + Vector2(-20, 12) if _d().ore else lv + Vector2(20, -12), IRON, 6, true)
	draw_circle(lv + (Vector2(-20, 12) if _d().ore else Vector2(20, -12)), 6, Color("#c0503a"))


const ORE := Color("#a07c4c")

static func on_platform_way(s: float) -> bool: return cart_at(s).y < 22 * DeepData.T


func _stone(p: Vector2, r: float, c: Color) -> void: stone(self, p, r, c)


static func stone(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void:
	var pts := PackedVector2Array()
	for q in 7: pts.append(p + Vector2.from_angle(q * TAU / 7 + p.x) * r * (.78 + .3 * Effects.hh(p.x + p.y + q)))
	ci.draw_colored_polygon(pts, c.darkened(.35))
	for q in 7: pts[q] = p + (pts[q] - p) * .72 - Vector2(r, r) * .12
	ci.draw_colored_polygon(pts, c)


func _heap(b: Rect2, n: int, k: float) -> void:
	draw_rect(b.grow(-6), Color(0, 0, 0, .35))
	for y in n:
		for x in int(n * b.size.x / b.size.y) + 1:
			var h := Effects.hh(x * 7.3 + y * 3.1 + b.position.x)
			if h > k + .02: continue
			_stone(b.position + Vector2((x + .5 * (y % 2)) / int(n * b.size.x / b.size.y), (y + .5) / n) * b.size, 20 + 16 * h, ROCK.lightened(.12 * h))


## A chain from a to b: taut, or lying slack in loops.
static func chain(ci: CanvasItem, a: Vector2, b: Vector2, slack: float, size := 1.0) -> void:
	var n := int(a.distance_to(b) * (1 + .12 * slack) / (13 * size))
	var side := (b - a).normalized().orthogonal()
	var was := a
	var on_screen := view(ci)
	for i in range(1, n + 1):
		var u := float(i) / n
		var p := a.lerp(b, u) + side * sin(u * a.distance_to(b) / 26.0) * 20 * slack * sin(u * PI)
		if not on_screen.has_point(p):
			was = p
			continue
		ci.draw_line(was + Vector2(3, 6), p + Vector2(3, 6), Color(0, 0, 0, .22), 6 * size)
		if i % 2: ci.draw_line(was, p, IRON.darkened(.12 + .25 * slack), 4 * size)
		else:
			ci.draw_line(was, p, IRON_D, 9 * size)
			ci.draw_line(was, p, IRON.lightened(.15 - .3 * slack), 5 * size)
		was = p


func _platform(q: Array, size: float) -> void:
	var b := box(q)
	var hole := box([q[0] - 1, q[1] - (1 if q == DeepData.LOAD else 0), q[2] + 2, q[3] + (1 if q == DeepData.LOAD else 0)])
	draw_rect(hole, Color("#0b0807"))
	draw_rect(hole, Color("#2a211b"), false, 5)
	var c := b.get_center()
	var s := b.size * size
	if size > 1: draw_rect(Rect2(c - s / 2 + Vector2(14, 20) * (size - 1) * 9, s), Color(0, 0, 0, .45))
	var dim := minf(0, size - 1) * 4.5
	var n := 6
	for i in n:
		var r := Rect2(c + Vector2(-s.x / 2, -s.y / 2 + s.y * i / n), Vector2(s.x, s.y / n - 2))
		draw_rect(r, WOOD.lightened(.06 * (i % 2)).darkened(-dim))
	draw_rect(Rect2(c - s / 2, s), IRON_D.lightened(.1), false, 7 * size)
	for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: draw_circle(c + k * (s / 2 - Vector2(8, 8)), 7, IRON)


func _draw_balance() -> void:
	_platform(DeepData.LOAD, 1 - .11 * w.bal)
	_platform(DeepData.LIFT, 1 + .11 * w.bal)
	var b := box(DeepData.LOAD)
	var z: float = 1 - .11 * w.bal
	for o in [-15, 15]:
		draw_line(b.get_center() + Vector2(o, b.size.y / 2) * z, b.get_center() + Vector2(o, -40) * z, IRON_D, 7)
		draw_line(b.get_center() + Vector2(o, b.size.y / 2) * z, b.get_center() + Vector2(o, -40) * z, IRON, 3)
	# the winch, with the counterweight it holds over its shaft
	var c := at(DeepData.WINCH)
	var gone := done("balance")
	var shaft := c + Vector2(96, 0)
	draw_circle(shaft, 40, Color("#0b0807"))
	draw_arc(shaft, 40, 0, TAU, 32, Color("#4a3c30"), 7, true)
	if not gone:
		draw_circle(shaft + Vector2(6, 9), 33, Color(0, 0, 0, .4))
		draw_circle(shaft, 32, IRON_D)
		draw_circle(shaft, 26, IRON.darkened(.3))
		draw_circle(shaft, 7, IRON)
	chain(self, c, shaft, 0.0 if not gone else .3)
	chain(self, c + Vector2(0, 22), at([43.5, 12.6]), 0.0 if gone else 1.0)
	draw_circle(c + Vector2(4, 7), 38, Color(0, 0, 0, .4))
	draw_rect(Rect2(c - Vector2(36, 26), Vector2(72, 52)), WOOD_D)
	draw_rect(Rect2(c - Vector2(28, 18), Vector2(56, 36)), WOOD)
	var turn := .5 if not gone else 2.2
	for q in 4: draw_line(c, c + Vector2.from_angle(q * PI / 2 + turn) * 34, IRON, 6, true)
	draw_circle(c, 10, IRON_D)


func _draw_cart() -> void: draw_cart(self, w.cart.position, rail_dir(_d().cart).angle(), size_at(w.cart.position), _d().ore)


static func draw_cart(ci: CanvasItem, p: Vector2, d: float, size: float, ore: bool) -> void:
	ci.draw_set_transform(p + Vector2(5, 8), d, Vector2.ONE * size)
	ci.draw_rect(Rect2(-42, -29, 84, 58), Color(0, 0, 0, .4))
	ci.draw_set_transform(p, d, Vector2.ONE * size)
	ci.draw_rect(Rect2(-42, -29, 84, 58), IRON_D)
	ci.draw_rect(Rect2(-37, -24, 74, 48), WOOD)
	ci.draw_rect(Rect2(-31, -18, 62, 36), Color("#241a12"))
	for x in [-24, 24]: ci.draw_rect(Rect2(x - 3, -29, 6, 58), IRON)
	if ore:
		for q in 12: stone(ci, Vector2(-24 + 16 * (q % 4), -12 + 12 * floorf(q / 4.0)), 11, ORE.lightened(.1 * (q % 3)))
	ci.draw_set_transform(Vector2.ZERO)


## Rails and ties along a path, from and to so many squares along it.
static func draw_rail(ci: CanvasItem, path: Array, from: float, to: float, short := 0.0) -> void:
	var key := [path, from, to, short].hash()
	if not _laid.has(key): _laid[key] = _lay(path, from, minf(to, Forge.length(path) - short))
	var on_screen := view(ci)
	var ties: PackedVector2Array = _laid[key][0]
	for i in range(0, ties.size(), 2):
		if on_screen.has_point(ties[i]): ci.draw_line(ties[i], ties[i + 1], WOOD_D, 9)
	for pts in _laid[key][1]:
		ci.draw_polyline(pts, IRON_D, 7)
		ci.draw_polyline(pts, IRON, 3)


## Rails already worked out, by path: [ties, two by two; the two rails].
static var _laid := {}

static func _lay(path: Array, from: float, to: float) -> Array:
	var ties := PackedVector2Array()
	var s := from + .3
	while s < to:
		var a := rail_at(path, s)
		var o := dir_at(path, s).orthogonal() * 27
		ties.append_array([a - o, a + o])
		s += .72
	var both := []
	for o in [-15, 15]:
		var pts := PackedVector2Array()
		s = from
		while s < to:
			pts.append(rail_at(path, s) + dir_at(path, s).orthogonal() * o)
			s += .35
		both.append(pts)
	return [ties, both]


func _draw_plate() -> void:
	var c := at(DeepData.PLATE)
	var r := DeepData.PLATE_R * DeepData.T
	var S := DeepData.T
	var fell := done("props")
	draw_circle(c, r + 12, Color("#0f0b09"))
	draw_circle(c, r, STONE.darkened(.45 if fell else .15))
	draw_arc(c, r - 12, 0, TAU, 64, STONE.darkened(.45), 5, true)
	for q in 8: draw_line(c + Vector2.from_angle(q * TAU / 8) * r * .3, c + Vector2.from_angle(q * TAU / 8) * (r - 14), STONE.darkened(.4), 4, true)
	draw_circle(c, r * .3, STONE.darkened(.3))
	chain(self, c + Vector2(-r - 6, 10), at([83.4, 22.6]), 0.0 if fell else 1.0)
	if fell:
		for q in 46:
			var h := Effects.hh(q * 5.3)
			_stone(c + Vector2.from_angle(q * 2.4) * DeepData.CEILING_R * .86 * S * sqrt(q / 46.0), 24 + 30 * h * (1 - q / 60.0), ROCK.lightened(.15 * h))


func _draw_prop(i: int) -> void:
	var p: Dictionary = w.props[i]
	var c := at(DeepData.PROPS[i])
	if p.e == null:
		# what is left: the post lying in two
		if i < DeepData.HOLDING and done("props"): return
		var a := Effects.hh(c.x) * TAU
		for k in [0.0, 1.9]: draw_line(c + Vector2.from_angle(a + k) * 8, c + Vector2.from_angle(a + k) * 46, WOOD_D.lightened(.06), 13)
		return
	draw_circle(c + Vector2(6, 9), 24, Color(0, 0, 0, .4))
	draw_circle(c, 22, WOOD_D)
	draw_circle(c, 18, WOOD)
	for k in 3: draw_arc(c, 5 + 5 * k, 0, TAU, 20, WOOD_D, 1.5, true)
	if i >= DeepData.HOLDING:
		draw_arc(c, 21, 0, TAU, 28, Color("#e0452e"), 7, true)
		for q in [Vector2(1, 1), Vector2(1, -1)]: draw_line(c - q * 10, c + q * 10, Color("#e0452e"), 6, true)
	var hurt: float = clampf(p.c / DeepData.PROP_NEED, 0, 1)
	if hurt > 0: draw_line(c + Vector2(-14, -8), c + Vector2(12, 10), Color("#1a100a"), 5 * hurt, true)
	if p.burn >= 0: Hearth._flame(self, c, 16 + 9 * (1 - p.burn / DeepData.BURNS), c.x)


func _draw_gate(k: String) -> void:
	var c := at(DeepData.SHORTCUTS[k])
	var a := (at(DeepData.HEART) - c).angle()
	draw_set_transform(c, a)
	var up: bool = w.gates[k] == null
	for y in range(-4, 5): draw_circle(Vector2(0, y * 22), 6 if up else 9, IRON_D)
	if not up:
		for y in range(-4, 5): draw_line(Vector2(-22, y * 22), Vector2(22, y * 22), IRON, 7, true)
		for x in [-14, 14]: draw_line(Vector2(x, -96), Vector2(x, 96), IRON_D.lightened(.2), 8)
	draw_set_transform(Vector2.ZERO)


## The slab over the heart. Seen from above, a corner that lifts comes nearer: it grows outward, and shows what is under.
func _draw_slab() -> void:
	var b := box(DeepData.SLAB)
	var c := b.get_center()
	var beat := pulse(0)
	# the shaft under it, lit by the heart
	draw_rect(b.grow(10), Color("#1a0d08"))
	for q in 7: draw_rect(b.grow(-14.0 * q), Color("#ff6a2a", .07 + .09 * beat))
	draw_rect(b.grow(10), Color("#3a2c22"), false, 8)
	var pts := PackedVector2Array()
	var low := PackedVector2Array()
	for k in ["balance", "props", "track", "golems"]:
		var q := at(DeepData.CORNERS[k].at)
		var up: float = smoothstep(0, 1, w.lift[k])
		# (it swings back from the edge as it rises)
		pts.append(c + (q - c) * (1 + .03 * up) + Vector2(0, 62 * up))
		low.append(q + Vector2(14, 20 + 40 * up))
	draw_colored_polygon(low, Color(0, 0, 0, .45))
	draw_colored_polygon(pts, STONE.darkened(.12))
	var rim := pts.duplicate()
	rim.append(pts[0])
	draw_polyline(rim, STONE.lightened(.25), 7, true)
	# carved rings, and cracks the beat shines through
	var on_face := func(u: float, v: float) -> Vector2: return pts[0].lerp(pts[1], u).lerp(pts[3].lerp(pts[2], u), v)
	for r in [.4, .3]:
		var ring := PackedVector2Array()
		for q in 41: ring.append(on_face.call(.5 + r * cos(q * TAU / 40), .5 + r * sin(q * TAU / 40)))
		draw_polyline(ring, STONE.darkened(.45), 6, true)
	for q in 7:
		var a := q * TAU / 7 + .3
		var line := PackedVector2Array()
		for k in 5:
			var r := .03 + .075 * k
			line.append(on_face.call(.5 + r * cos(a + .25 * (Effects.hh(q * 5 + k) - .5)), .5 + r * sin(a + .5 * (Effects.hh(q * 3 + k * 7) - .5))))
		draw_polyline(line, Color("#1a0d08"), 8, true)
		draw_polyline(line, Color("#ff8a3a", .35 + .65 * beat), 4, true)
	var i := 0
	for k in ["balance", "props", "track", "golems"]:
		draw_circle(pts[i], 17, IRON_D)
		draw_arc(pts[i], 11, 0, TAU, 20, IRON, 5, true)
		var from := at(DeepData.CORNERS[k].from)
		chain(self, from, pts[i], 1.0 - w.lift[k], 1.25)
		draw_circle(from, 22, IRON_D)
		draw_circle(from, 14, IRON)
		draw_circle(from, 5, IRON_D)
		i += 1


## Over people: the balance's beam and chains, the ceiling that wants to fall, and dust.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Deep.w.get("cart_e") == null: return
		var S := DeepData.T
		# the chain both platforms hang from, over its two wheels
		var a := Deep.at(DeepData.WHEELS[0])
		var b := Deep.at(DeepData.WHEELS[1])
		Deep.chain(self, a, b, 0, .9)
		for q in [[DeepData.LOAD, a], [DeepData.LIFT, b]]:
			var r := Deep.box(q[0])
			var z := Deep.size_at(r.get_center())
			for x in [-1, 1]: draw_line(r.get_center() + Vector2(x * (r.size.x / 2 - 8), -r.size.y / 2 + 8) * z, q[1], Color(Deep.IRON, .8), 4, true)
			draw_circle(q[1] + Vector2(4, 7), 24, Color(0, 0, 0, .35))
			draw_circle(q[1], 24, Deep.IRON_D)
			draw_circle(q[1], 17, Deep.IRON)
			for k in 4: draw_line(q[1], q[1] + Vector2.from_angle(k * PI / 2 + Deep.w.bal * 3) * 17, Deep.IRON_D, 4, true)
		var c := Deep.at(DeepData.PLATE)
		var R := DeepData.CEILING_R * S
		if not Deep.done("props"):
			# beams from prop to prop, while both stand
			for k in [[0, 1], [2, 3], [0, 2], [1, 3], [4, 5]]:
				if Deep.w.props[k[0]].e == null or Deep.w.props[k[1]].e == null: continue
				var p := Deep.at(DeepData.PROPS[k[0]])
				var q := Deep.at(DeepData.PROPS[k[1]])
				draw_line(p + Vector2(8, 12), q + Vector2(8, 12), Color(0, 0, 0, .22), 16)
				draw_line(p, q, Color(Deep.WOOD_D, .82), 16)
				draw_line(p, q, Color(Deep.WOOD, .82), 9)
			var bad: float = 1.0 - Deep._held_up() / float(DeepData.HOLDING)
			if Deep.w.ceiling != null: bad = maxf(bad, Deep.w.ceiling.c / DeepData.CEILING_NEED)
			for q in 9:
				var pts := PackedVector2Array()
				for k in 6: pts.append(c + Vector2.from_angle(q * TAU / 9 + .5 * (Effects.hh(q * 4 + k) - .5)) * R * (.12 + .15 * k))
				draw_polyline(pts, Color(0, 0, 0, .3 + .4 * bad), 4 + 6 * bad, true)
			# its dust, always sifting down
			for q in 14:
				var u := fmod(Run.time * (.35 + .5 * bad) + Effects.hh(q) * 3, 1.0)
				var p := c + Vector2.from_angle(q * 2.4) * R * .9 * sqrt(q / 14.0)
				draw_circle(p, 3 + 9 * u, Color("#c8b89a", (.14 + .2 * bad) * (1 - u)))
			if Deep.w.fall >= 0:
				var k: float = 1 - Deep.w.fall / DeepData.COLLAPSE
				draw_circle(c, R, Color(0, 0, 0, .5 * k * k))
				draw_arc(c, R, 0, TAU, 96, Color("#ff7a4a", .5 + .4 * sin(Run.time * 18)), 5, true)
				for q in 26:
					var p := c + Vector2.from_angle(q * 2.4 + 1) * R * .92 * sqrt(q / 26.0)
					var r := (12 + 22 * Effects.hh(q * 9.1)) * k
					draw_circle(p, r, Color("#2a211b", .8 * k))
		for d in Deep.w.dust:
			var u: float = 1 - d.t / d.total
			draw_circle(d.p + d.v * (1 - (1 - u) * (1 - u)), d.r * (.6 + .8 * u), Color("#b8a88e", .34 * (1 - u)))


## The words over the mine's things, in the light.
class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Run.quiet or Run.P == null: return
		var key := {"key": Controls.prompt("interact")}
		match Run.talk_to:
			"deep:ore": _say(tr(DeepData.ORE).format(key), Deep.at(DeepData.CHUTE_LEVER) + Vector2(0, -44), Color("#ffd76a"))
			"deep:winch": _say(tr(DeepData.WINCH_SAY).format(key), Deep.at(DeepData.WINCH) + Vector2(0, -62), Color("#ffd76a"))
			"deep:down": _say(tr(DeepData.DOWN_SAY).format(key), Deep.at(DeepData.DOWN.at) + Vector2(0, 70), Color("#ffd76a"))
		if Deep.w.props.size() and Deep.w.props[4].e != null and Deep.w.props[5].e != null and not Deep.done("props"):
			var p := Deep.at([95, 33.4])
			if Run.P.position.distance_to(p) < 5.5 * DeepData.T: _say(tr(DeepData.PAINTED), p + Vector2(0, 46), Color("#ff9a80"))

	func _say(s: String, p: Vector2, c: Color) -> void: Look.wtext(self, Look.BODY, 14, s, p, c)

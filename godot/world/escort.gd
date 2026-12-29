class_name Escort
extends Node2D
## A cart you see safe along a zone's road (v0.174, docs/aventureros-encargos-nuevos.md; EscortData, EscortWords). It waits where the road comes in from
## Hollowmere and goes on by itself while you are near and nobody is on you. Three carts, each with something of its own that is lost on the way:
## flour, that small thieves run off with; lamp oil, that burns; cloth, that each gust takes (or hawks, once there are no gusts left).
## It pays by what gets there (the paper's own "n"). If you leave or fall, it turns back, with what it had (it is laid out again).

static var w := {}
var words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func going() -> bool: return on() and w.go and not w.done
static func clear() -> void: w = {}
## Does each gust still come down the mountain?
static func gusty() -> bool: return Nest.breath() > 0


## Would there be anybody to take it to, and a way to get there?
static func can(id: String) -> bool:
	match id:
		"flour": return not Quarry.razed() and not Karma.hostile("quarry")
		"oil": return Flow.over() and not Spill.lost("camp")
	return true


static func lay(world: GameWorld, zone: Zone, id: String) -> void:
	if Hired.alone() or Flow.runs() or not can(id): return
	var c: Dictionary = EscortData.CARTS[id]
	var route := _smooth(PackedVector2Array(c.way.map(func(q): return Vector2(q[0], q[1]) * EscortData.T)))
	var at := [0.0]
	for i in range(1, route.size()): at.append(at[i - 1] + route[i - 1].distance_to(route[i]))
	w = {"world": world, "zone": zone, "id": id, "c": c, "route": route, "at": at, "long": at[-1] - EscortData.HORSE, "s": 0.0, "a": 0.0, "ha": 0.0, "go": false, "done": false, "t": 0.0, "roll": 0.0,
		"stops": (c.calm if c.has("calm") and not gusty() else c.stops).duplicate(), "all": [], "loose": [], "held": [], "fire": {}, "air": [], "off": [], "fell_at": -9.0, "touch": -9.0, "stuck": 0.0,
		"say": "", "say_t": 0.0, "quiet": 0.0, "gust": false, "slots": [], "e": null}
	# (which of the six are still aboard: the ones in front)
	for i in int(Adventurers.mine(id).n): w.slots.append(i)
	w.a = along(0).angle()
	w.ha = along(EscortData.HORSE).angle()
	if c.load == "barrel": w.e = Spire._stand_in(world, point(0), 1.0, "escort-oil")
	var v := Escort.new()
	v.name = "Escort"
	v.z_index = 2
	zone.add_child(v)


## Corners cut round, so the cart turns and doesn't jump.
static func _smooth(p: PackedVector2Array) -> PackedVector2Array:
	for k in 3:
		var q := PackedVector2Array([p[0]])
		for i in range(1, p.size()):
			q.append(p[i - 1].lerp(p[i], .25))
			q.append(p[i - 1].lerp(p[i], .75))
		q.append(p[-1])
		p = q
	return p


static func point(s: float) -> Vector2:
	var at: Array = w.at
	s = clampf(s, 0, at[-1])
	var i := clampi(at.bsearch(s), 1, at.size() - 1)
	return w.route[i - 1].lerp(w.route[i], (s - at[i - 1]) / maxf(.001, at[i] - at[i - 1]))
static func along(s: float) -> Vector2: return (point(s + 14) - point(s - 14)).normalized()
static func here() -> Vector2: return point(w.s)
static func horse() -> Vector2: return point(w.s + EscortData.HORSE)
## Where the i-th thing sits in the cart: three rows of two, behind the driver.
static func slot(i: int) -> Vector2: return here() + Vector2((i % 2 - .5) * 26, -8 + floori(i / 2.0) * 24).rotated(w.a + PI / 2)
static func seat() -> Vector2: return here() + Vector2(0, -36).rotated(w.a + PI / 2)
static func who() -> String: return w.c.who


static func say(k: String, force := false) -> void:
	if not force and w.quiet > 0: return
	var a: Array = EscortWords.SAY[who()][k]
	w.say = T(a[randi() % a.size()])
	w.say_t = 2.2 + w.say.length() * .035
	w.quiet = w.say_t + 1.5


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	w.say_t = maxf(0, w.say_t - dt)
	w.quiet -= dt
	_loose(dt)
	_air(dt)
	if w.c.load == "barrel": _burn(dt)
	w.all = w.all.filter(func(e): return is_instance_valid(e) and e.hp > 0)
	if not w.go or w.done: return
	_come()
	if w.c.load == "cloth": _gust()
	var still := _waits(dt)
	if still == "":
		var by: float = w.c.speed * dt
		w.s = minf(w.long, w.s + by)
		w.roll += by
		if w.roll > 100:
			w.roll -= 100
			Sound.play("creak", here(), -14, .8 + randf() * .2)
	w.moving = still == ""
	w.a = lerp_angle(w.a, along(w.s).angle(), 1 - exp(-4 * dt))
	w.ha = lerp_angle(w.ha, along(w.s + EscortData.HORSE).angle(), 1 - exp(-4 * dt))
	if is_instance_valid(w.e): w.e.position = here()
	if w.s >= w.long: _arrive()
	elif count() == 0 and w.held.is_empty() and w.loose.is_empty() and w.all.filter(carries).is_empty(): _end()


## What is aboard.
static func count() -> int: return w.slots.size()
static func _keep() -> void:
	if Adventurers.active(w.id): Adventurers.mine(w.id).n = count()


## Why it isn't moving, or "".
static func _waits(dt: float) -> String:
	var P := Run.P.position
	if P.distance_to(here()) > EscortData.WAITS:
		if w.t > float(w.get("called", -9.0)) + 5:
			w.called = w.t
			say("wait", true)
		return "far"
	# (somebody standing before the horse)
	var f := P - horse()
	if absf(f.dot(Vector2.from_angle(w.ha).orthogonal())) < 26 and f.dot(Vector2.from_angle(w.ha)) > 0 and f.dot(Vector2.from_angle(w.ha)) < 74: return "way"
	var near: bool = w.all.any(func(e): return not carries(e) and e.position.distance_to(here()) < EscortData.FIGHT)
	var gone: bool = w.c.load != "cloth" and (not w.held.is_empty() or not w.loose.is_empty()) or w.all.any(carries)
	if w.s > w.long - 40 and not (w.held.is_empty() and w.loose.is_empty()): gone = true      # (at the gate he waits for whatever is still about)
	if not near and not gone or w.stuck > EscortData.PATIENCE and not gone or w.stuck > EscortData.PATIENCE * 3:
		if not near and not gone: w.stuck = 0.0
		return ""
	w.stuck += dt
	return "fight"


static func _arrive() -> void:
	# (nobody is left waiting on you: what is on your back goes in, what lies about is lost)
	_put_back()
	_end()


static func _end() -> void:
	w.done = true
	w.moving = false
	_keep()
	say("end" if count() > 0 else "none", true)
	Adventurers._back(w.id)
	Run.toast(T(EscortWords.DONE).format({"n": count()}) if count() > 0 else T(EscortWords.NOTHING), Color("#ffd76a") if count() > 0 else Color("#c97060"))
	for e in w.all: if not carries(e): e.aggro = true


static func _send_off(e) -> void:
	if not is_instance_valid(e) or e.hp <= 0: return
	e.no_death = true
	e.hp = 0


# ---------------------------------------------------------------- those who come

static func _come() -> void:
	if w.stops.is_empty() or w.s < w.long * float(w.stops[0][0]): return
	var them: Dictionary = w.stops.pop_front()[1]
	var lv: int = Rules.zone_levels(w.zone.id)[0] + 1
	var side := 1.0 if randf() < .5 else -1.0
	for k in them: for i in int(them[k][1]):
		var e := Enemy.make(them[k][0], _from(side), lv, "normal")
		side = -side
		e.set_meta("escort", k)
		if k == "foes": e.aggro = true
		w.world.add_creature(e)
		w.all.append(e)
	say("stop", true)


## Out of sight of the road, on that side, with a way to the cart.
static func _from(side: float) -> Vector2:
	var c := here()
	var out := along(w.s).orthogonal() * side
	for far: float in [EscortData.FROM, 350.0, 270.0]:
		for turn: float in [0.0, .4, -.4, .8, -.8, 1.2, -1.2, 2.2, -2.2, PI]:
			var p := c + out.rotated(turn) * far
			if clear_way(c + out.rotated(turn) * 84, p, 15): return p
	return Adventurers._free(c + out * 200, 15)


static func clear_way(a: Vector2, b: Vector2, r: float) -> bool:
	var n := ceili(a.distance_to(b) / 26)
	for i in n + 1:
		var q := a.lerp(b, i / float(n))
		if w.zone.bad_step(q, r) or w.zone.in_lava(q): return false
		if i > 0 and Heights.step(w.zone, a.lerp(b, (i - 1) / float(n)), q) != 0: return false
	return true


static func carries(e) -> bool: return is_instance_valid(e) and e.has_meta("sack")
## Where the arrow at the edge of the screen points: whoever is running off with something.
static func calls() -> Array: return w.all.filter(carries) if on() else []


## (Creatures) True: it is about the cart and not about you.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not e.has_meta("escort") or not on(): return false
	var k: String = e.get_meta("escort")
	if k == "foes": return false
	if k == "thieves" and not carries(e) and count() == 0 or w.done and not carries(e):
		_turns(e)
		return false
	var f := Combat.speed_factor(e, true)
	var c := here()
	var go := Vector2.ZERO
	var fast := EscortData.FLEES
	if carries(e):
		var away := (e.position - c).normalized() + (e.position - Run.P.position).normalized() * 1.4
		go = away.normalized() if away.length() > .1 else Vector2.RIGHT
		if e.position.distance_to(c) > EscortData.GONE and e.position.distance_to(Run.P.position) > 300:
			_send_off(e)
			say("lost", true)
			return true
	elif k == "thieves":
		go = e.position.direction_to(c)
		if e.position.distance_to(c) < EscortData.SNATCH + e.r and f > 0:
			e.set_meta("sack", w.slots.pop_back())
			_keep()
			Sound.play("latch", e.position, 0, .8)
			say("took", true)
	else:
		fast = e.sp
		var d := e.position.distance_to(c)
		var swell: float = e.get_meta("swell", 0.0)
		if d > EscortData.SPITS[0]:
			go = e.position.direction_to(c)
			e.set_meta("swell", 0.0)
		elif f > 0 and count() > 0:
			swell += dt * minf(1, f)
			if swell >= EscortData.SPITS[1]:
				swell = EscortData.SPITS[1] - EscortData.SPITS[2]
				w.air.append({"from": e.position, "t": 0.0, "to": w.slots[randi() % count()]})
				Sound.play("hit_fire", e.position, -4, 1.4)
			e.set_meta("swell", swell)
			e.rotation_face = e.position.angle_to_point(c)
	if go != Vector2.ZERO: go = Creatures.steer(e, go, zone)
	e.move(dt, go * fast * f, zone)
	if go != Vector2.ZERO: e.rotation_face = lerp_angle(e.rotation_face, go.angle(), 1 - exp(-10 * dt))
	return true


## It forgets the cart and goes for you.
static func _turns(e: Enemy) -> void:
	e.set_meta("escort", "foes")
	e.aggro = true


## (Combat) Whatever you hit lets go of what it had.
static func struck(e: Enemy) -> void:
	if not e.has_meta("escort") or not on(): return
	if carries(e):
		w.loose.append({"p": e.position, "v": Vector2.ZERO, "i": e.get_meta("sack"), "t": 0.0, "a": randf() * TAU})
		e.remove_meta("sack")
		Sound.play("fall", e.position, -8, 1.5)
	if e.get_meta("escort") != "foes": _turns(e)


# ---------------------------------------------------------------- what is on the ground

static func _loose(dt: float) -> void:
	var P := Run.P.position
	for l in w.loose.duplicate():
		l.t += dt
		if l.v != Vector2.ZERO:
			var to: Vector2 = l.p + l.v * dt
			# (it catches on whatever is in its way)
			if w.zone.bad_step(to, 12) or Heights.step(w.zone, l.p, to) > 0: l.v = Vector2.ZERO
			else: l.p = to
			l.v *= exp(-.75 * dt)
			l.a += dt * 3 * l.v.length() / 200
			if l.v.length() < 34: l.v = Vector2.ZERO
		if Run.P.hp > 0 and P.distance_to(l.p) < EscortData.PICK and l.t > .35:
			w.loose.erase(l)
			w.held.append(l.i)
			Sound.play("page", P, 0, .7)
			if not w.get("told", false): Run.txt(P.x, P.y - 44, T(EscortWords.PICKED), Color("#ffe9a8"), true, 1.8)
			w.told = true
		elif w.c.load == "cloth" and l.p.distance_to(here()) > EscortData.GONE:
			w.loose.erase(l)
			say("lost", true)
	if not w.held.is_empty() and P.distance_to(here()) < EscortData.BACK and not w.done:
		_put_back()
		say("back")


static func _put_back() -> void:
	if w.held.is_empty(): return
	w.slots += w.held
	w.held = []
	_keep()
	Sound.play("latch", here(), 0, .7)


## The gust as it gets to the cart: one more bolt, and those lying about go farther.
static func _gust() -> void:
	var g: Array = Peaks.gust(here())
	if g[0] != "blow" or g[1] < .25:
		w.gust = false
		return
	if w.gust: return
	w.gust = true
	var u := Peaks.way(here())
	for l in w.loose: l.v = u.rotated(randf_range(-.4, .4)) * randf_range(EscortData.BLOWS[0], EscortData.BLOWS[1])
	if count() == 0 or w.loose.size() + w.held.size() >= EscortData.LOOSE: return
	var i: int = w.slots.pop_back()
	_keep()
	w.loose.append({"p": slot(i), "v": u.rotated(randf_range(-.5, .5)) * randf_range(EscortData.BLOWS[0], EscortData.BLOWS[1]), "i": i, "t": 0.0, "a": randf() * TAU})
	say("took", true)


# ---------------------------------------------------------------- fire

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "escort-oil"
static func hit(_e: Enemy, el: String, _form: String) -> void:
	if not on() or w.done or w.t - float(w.touch) < EscortData.AGAIN: return
	if el in EscortData.DOUSES and not w.fire.is_empty():
		w.touch = w.t
		var i := worst()
		w.fire.erase(i)
		Sound.play("hit_steam", slot(i), -4)
		if w.fire.is_empty(): say("back", true)
	elif el in EscortData.LIGHTS and w.fire.size() < count():
		w.touch = w.t
		_light(w.slots.filter(func(i): return not w.fire.has(i)).pick_random())
	elif el == "wind" and not w.fire.is_empty():      # (it fans it)
		w.touch = w.t
		for i in w.fire: w.fire[i] = maxf(w.fire[i], EscortData.SPREADS - .2)


static func worst() -> int: return w.fire.keys().reduce(func(a, i): return i if w.fire[i] > w.fire[a] else a)


static func _light(i: int) -> void:
	if not w.slots.has(i) or w.fire.has(i): return
	w.fire[i] = 0.0
	Sound.play("hit_fire", slot(i), -2)
	say("took", true)


static func _air(dt: float) -> void:
	for a in w.air.duplicate():
		a.t += dt / EscortData.FLIES
		if a.t < 1: continue
		w.air.erase(a)
		_light(a.to if w.slots.has(a.to) and not w.fire.has(a.to) else w.slots[0] if not w.slots.is_empty() else -1)
	for q in w.off.duplicate():
		q.t += dt
		if q.t > 5: w.off.erase(q)


static func _burn(dt: float) -> void:
	for i in w.fire.keys():
		var was: float = w.fire[i]
		w.fire[i] = was + dt
		if was < EscortData.SPREADS and w.fire[i] >= EscortData.SPREADS:
			# (the nearest that isn't burning)
			var next: Array = w.slots.filter(func(o): return not w.fire.has(o))
			next.sort_custom(func(a, b): return slot(a).distance_to(slot(i)) < slot(b).distance_to(slot(i)))
			if not next.is_empty(): _light(next[0])
		if w.fire[i] < EscortData.LASTS: continue
		w.fire.erase(i)
		w.slots.erase(i)
		_keep()
		Sound.play("burst", slot(i), -2, .8)
		w.off.append({"p": slot(i), "from": slot(i), "t": 0.0, "gone": true})
		say("lost", true)


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or w.done: return ""
	var by := minf(p.distance_to(here()), p.distance_to(horse()))
	if not w.fire.is_empty() and by < EscortData.TALK: return "adv:burn"
	return "adv:cart" if not w.go and by < EscortData.TALK else ""


## You pull the one that burns most off the cart: that one is lost, and no other.
static func throw_off() -> void:
	if w.fire.is_empty(): return
	var i := worst()
	var at := slot(i)
	w.fire.erase(i)
	w.slots.erase(i)
	_keep()
	var side := signf((Run.P.position - here()).dot(Vector2.from_angle(w.a).orthogonal()))
	var to := here() + Vector2.from_angle(w.a).orthogonal() * (side if side != 0 else 1.0) * -110      # (over the other side from you)
	w.off.append({"p": to, "from": at, "t": 0.0, "gone": false})
	Sound.play("fall", at, -2, 1.2)
	if w.fire.is_empty(): say("back", true)


static func start() -> void:
	w.go = true
	say("go", true)
	Sound.play("creak", here(), -4)


static func talk(close: Callable) -> Dictionary:
	var W := EscortWords
	var n: Dictionary = W.WHO[who()]
	var left := count()
	var said := T(W.LESS[who()]).format({"n": left}) if left < EscortData.N else T(W.MEET.calm if w.id == "cloth" and not gusty() else W.MEET[who()])
	return Quests._say(n, said, [{"label": T(W.GO), "fn": func():
		start()
		close.call()}, {"label": T("Not now"), "fn": close}])


# ---------------------------------------------------------------- as a thing in the world

func _ready() -> void:
	Shade.join(self)
	for q in [["cart", EscortData.CART], ["horse", EscortData.HORSE_IS]]:
		var b := StaticBody2D.new()
		b.name = q[0]
		b.collision_layer = Zone.L_WALK
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(q[1][0], q[1][1])
		cs.shape = r
		b.add_child(cs)
		add_child(b)
	words = Node2D.new()
	words.z_index = 9
	words.z_as_relative = false
	words.visibility_layer = GameWorld.LABELS
	words.draw.connect(func(): EscortArt.words(words))
	add_child(words)
	var over := Node2D.new()      # (what is carried off, or on your back)
	over.name = "Over"
	over.z_index = 7
	over.z_as_relative = false
	over.draw.connect(func(): EscortArt.over(over))
	add_child(over)
	_place()


func _physics_process(_dt: float) -> void: if on(): _place()
func _place() -> void:
	$cart.position = here()
	$cart.rotation = w.a + PI / 2
	$horse.position = horse()
	$horse.rotation = w.ha + PI / 2


func _process(_dt: float) -> void:
	if not on(): return
	queue_redraw()
	words.queue_redraw()
	$Over.queue_redraw()


func _draw() -> void: if on(): EscortArt.draw(self)

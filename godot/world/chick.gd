class_name Chick
extends Node2D
## "The mirror" (v0.143; places and numbers in ChickData, words in ChickWords): the young bird of wind of the Galecrag. She steals a mirror
## from Odo's cart; you win her over with what shines, and give her a name; she takes you to the five mirrors she has set on the rocks; and
## when each looks at the next, she opens the sky over the first and flies along the light, and the cloud stays open where she has been.
##
## Save.d.chick: state "" / "seen" / "friend" / "done"; name; trust, how many of your presents she has taken; gave, how many in all;
## buttons, those Odo gave you; set: which mirrors look at the next; well: which have nothing wrong any more.

## {zone, world, at, h: how high she is, face, mode, t, from, to, perch, gift: where it lies, bird: what your magic hits, turn: each
## mirror's angle, hand: the one you have hold of, look: how far the view has gone, show: the light's clock, open: how much of the path}
static var w := {}
static var _full = null

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * ChickData.T
static func _d() -> Dictionary:
	var d = Save.d.get("chick")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.chick = {}
	Save.d.chick.merge({"state": "", "name": "", "trust": 0, "gave": 0, "buttons": 0, "set": [false, false, false, false, false], "well": [false, false, false, false, false]})
	_full = Save.d.chick
	return _full
static func state() -> String: return Save.d.chick.get("state", "") if Save.d.get("chick") is Dictionary else ""
static func name_() -> String: return str(_d().name)
static func friend() -> bool: return state() in ["friend", "done"]
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func said(s: String) -> String: return T(s).format({"name": name_(), "n": _d().set.count(true)})
static func now() -> String:
	var s := state()
	if s == "seen" and int(_d().trust) >= ChickData.TRUST: s = "hand"
	if s == "friend" and _d().set.count(true) == 5: s = "alone"
	return said(ChickWords.STEPS.get(s, ChickWords.STEPS.seen))


static func mirror(i: int) -> Vector2: return sq(ChickData.MIRRORS[i].at)
## What each has to look at.
static func next(i: int) -> Vector2: return mirror(i + 1) if i < 4 else sq(ChickData.END)
static func well(i: int) -> bool: return ChickData.MIRRORS[i].ill == "" or _d().well[i]
static func is_set(i: int) -> bool: return _d().set[i]
## Where its light falls now.
static func spot(i: int) -> Vector2: return mirror(i) + Vector2.from_angle(w.turn[i]) * mirror(i).distance_to(next(i))
## The first that doesn't look where it should, or -1.
static func wanted() -> int: return _d().set.find(false)


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != ChickData.ZONE or not Peaks.on(): return
	w = {"world": world, "zone": zone, "at": Vector2.ZERO, "h": 0.0, "face": 0.0, "mode": "gone", "t": 0.0, "from": Vector2.ZERO, "to": Vector2.ZERO, "perch": 0, "gift": null, "bird": null, "carries": false,
		"turn": [], "hand": -1, "push": 0.0, "dwell": 0.0, "look": Vector2.ZERO, "show": -1.0, "open": 0.0, "wipe": 0.0, "told": {}, "ents": {}, "rock": {}, "naming": false, "wait": 2.0, "gust": 0.0, "calm": 0.0, "hp": 0.0, "pet": 0}
	var way := PackedVector2Array()
	for q in ChickData.WAY: way.append(sq(q))
	w.way = way
	for i in 5:
		var a := (next(i) - mirror(i)).angle()
		w.turn.append(a if is_set(i) else a + float(ChickData.MIRRORS[i].off))
		Deep._disc(zone, mirror(i), ChickData.R, Storeys.walk(0))
	if state() == "done":
		w.open = 1.0
		w.at = sq(ChickData.END) + Vector2(34, -40)
		w.mode = "rest"
		w.face = (Peaks.w.nest - w.at).angle()
	if not well(1): w.ents.branch = Spire._stand_in(world, mirror(1), .8, "chick-branch")
	if not well(2): _lies()
	var v := Chick.new()
	v.name = "Chick"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	var over := Node2D.new()
	over.z_as_relative = false
	over.z_index = 6
	over.draw.connect(v._draw_over.bind(over))
	v.add_child(over)
	v._over = over
	var words := Node2D.new()
	words.z_as_relative = false
	words.z_index = 8
	words.visibility_layer = GameWorld.LABELS
	words.draw.connect(v._draw_words.bind(words))
	v.add_child(words)
	v._words = words


## The mirror that has come off its rock, to be carried back in your arms.
static func _lies() -> void:
	var k := Grip.add_rock(sq(ChickData.MIRRORS[2].lies), 18.0, 0)
	k.draw = func(ci: CanvasItem, p: Vector2, size: float) -> void: _glass(ci, p, 2, .6, size)
	k.mirror = true
	w.rock = k


# ---------------------------------------------------------------- each frame

## You don't walk: you have a mirror in your hands, she is opening the cloud, or you are giving her a name.
static func glancing() -> bool: return on() and (w.hand >= 0 or w.show >= 0 or w.naming)
static func look_away() -> Vector2: return w.look if on() else Vector2.ZERO


static func update(dt: float) -> void:
	if not on(): return
	var P := Run.P
	w.t += dt
	w.gust = maxf(0, w.gust - dt)
	_hands(dt)
	_view(dt)
	_carried()
	if w.wipe > 0:
		w.wipe -= dt
		if w.wipe <= 0:
			_d().well[3] = true
			_say("wiped", mirror(3))
			Save.save()
	if w.show >= 0: return _show(dt)
	_off_the_light(dt)
	match state():
		"":
			if w.mode == "gone" and Run.fight <= 0 and Run.trouble.is_empty() and Run.mode == "play":
				w.wait -= dt
				if w.wait <= 0 and (P.position.distance_to(sq(ChickData.CART)) < ChickData.COMES * ChickData.T or P.position.distance_to(mirror(0)) < ChickData.COMES * ChickData.T): _steals()
		"seen": _shy(dt)
		"friend": _leads(dt)
		"done": pass
	_move(dt)
	if w.bird != null and is_instance_valid(w.bird):
		w.bird.position = w.at if w.mode in ["perch", "takes"] else Vector2(-900, -900)


static func _steals() -> void:
	_d().state = "seen"
	w.at = sq(ChickData.CART) + Vector2(0, -20)
	w.carries = true
	w.gust = 1.2
	_fly(sq(ChickData.PERCH[0]))
	Run.call_out(T(Quests._npc("odo").name), T(ChickWords.TAKEN), ZoneMarks.where(Quests._npc("odo")), Color("#e8d9c0"))
	Sound.play("gust_warn", w.at, 2, 1.8)
	Commission.start(ChickData.QUEST)
	People.add("odo", "mirror")
	Save.save()


static func _bird() -> void:
	if w.bird == null or not is_instance_valid(w.bird): w.bird = Spire._stand_in(w.world, Vector2(-900, -900), .5, "chick-bird")


static func _no_bird() -> void:
	if w.bird != null and is_instance_valid(w.bird):
		Run.E.erase(w.bird)
		w.bird.queue_free()
	w.bird = null


static func _fly(to: Vector2, then := "perch") -> void:
	w.mode = "fly"
	w.from = w.at
	w.to = to
	w.then = then
	w.t = 0.0
	w.long = maxf(.5, w.from.distance_to(to) / ChickData.SPEED)


## Off with her, up and out of sight.
static func _flees(secs: float, what: String) -> void:
	_say(what, w.at)
	Sound.play("gust", w.at, -4, 1.9)
	w.gust = .8
	w.wait = secs
	w.gift = null
	_fly(w.at + (w.at - Run.P.position).normalized() * 1100 + Vector2(0, -200), "gone")


static func _shy(dt: float) -> void:
	_bird()
	var P := Run.P
	var d := P.position.distance_to(w.at)
	var knows: bool = _d().trust >= ChickData.TRUST
	match w.mode:
		"gone":
			w.wait -= dt
			if w.wait > 0: return
			# she comes back to wherever in the meadow is nearest to you, but not on top of you
			var best := 0
			for i in ChickData.PERCH.size():
				var q := sq(ChickData.PERCH[i]).distance_to(P.position)
				if q > ChickData.RUNS * ChickData.T and (q < sq(ChickData.PERCH[best]).distance_to(P.position) or sq(ChickData.PERCH[best]).distance_to(P.position) <= ChickData.RUNS * ChickData.T): best = i
			w.perch = best
			w.at = sq(ChickData.PERCH[best]) + Vector2(300, -900)
			_fly(sq(ChickData.PERCH[best]))
		"perch":
			w.face = lerp_angle(w.face, (P.position - w.at).angle(), 1 - exp(-4 * dt))
			if w.gift != null:
				if P.position.distance_to(w.gift) > ChickData.BACK * ChickData.T:
					w.calm += dt
					if w.calm > 1.1: _fly(w.gift + (w.at - w.gift).normalized() * 26, "takes")
				else:
					w.calm = 0.0
					if w.t > 2.5: _say("back", P.position + Vector2(0, -20))
			elif not knows and d < (ChickData.RUNS if P.running else ChickData.SHY) * ChickData.T: _flees(ChickData.AWAY, "runs")
			elif knows and P.running and d < ChickData.SHY * .7 * ChickData.T: _flees(4.0, "runs")
		"takes":
			w.face = lerp_angle(w.face, ((w.gift if w.t < .8 else P.position) - w.at).angle(), 1 - exp(-7 * dt))
			if P.position.distance_to(w.at) < 100: return _flees(ChickData.AWAY, "runs")
			if w.t < 1.9: return
			w.gift = null
			_d().gave += 1
			_d().trust = mini(ChickData.TRUST, _d().trust + 1)
			Sound.play("gust_warn", w.at, 0, 2.2)
			Save.save()
			if _d().trust >= ChickData.TRUST:
				_say("stays", w.at)
				w.mode = "perch"
				w.t = 0.0
			else:
				_say("takes", w.at)
				w.perch = (w.perch + 1) % ChickData.PERCH.size()
				_fly(sq(ChickData.PERCH[w.perch]))


## Your magic has touched her, or gone by her.
static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("chick-")
static func hit(e: Enemy, _el: String, _form: String) -> void:
	if not on(): return
	if e.trouble == "chick-branch": return _branch()
	if state() != "seen" or not w.mode in ["perch", "takes"]: return
	_d().trust = maxi(0, int(_d().trust) - 1)
	_flees(ChickData.HURT, "hurt")


## She goes ahead along the way, to the next mirror that wants turning, and waits.
static func _leads(dt: float) -> void:
	_no_bird()
	var P := Run.P
	if w.mode == "gone":
		w.wait -= dt
		if w.wait > 0: return
		w.at = P.position + Vector2(420, -700)
		_fly(P.position + Vector2(110, -70))
		return
	if w.mode == "fly": return
	var i := wanted()
	if w.hand >= 0:      # (she shows you where the light has to go)
		var there := next(w.hand) + Vector2(0, -8)
		if w.at.distance_to(there) > 8: _fly(there)
		return
	if i < 0:
		# all five: when you are with her, she does it
		w.wait -= dt
		if w.wait <= 0 and Run.fight <= 0 and P.position.distance_to(w.at) < 520: return _begin()
		if P.position.distance_to(w.at) > 420: _fly(P.position + Vector2(90, -60))
		return
	var to := _ahead(P.position, i)
	if w.at.distance_to(to) > 60 and (P.position.distance_to(w.at) < 230 or P.position.distance_to(w.at) > 620 or _nearer(to, P.position)): _fly(to)
	w.face = lerp_angle(w.face, (P.position - w.at).angle(), 1 - exp(-3 * dt))


static func _nearer(to: Vector2, p: Vector2) -> bool: return to.distance_to(p) + 160 < w.at.distance_to(p)


## How far along the way a place is.
static func _along(p: Vector2) -> float:
	var best := 1e9
	var out := 0.0
	var s := 0.0
	for k in w.way.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, w.way[k], w.way[k + 1])
		var d: float = p.distance_to(q) + absf(Heights.level(w.zone, p) - Heights.level(w.zone, q)) * 240
		if d < best:
			best = d
			out = s + w.way[k].distance_to(q)
		s += w.way[k].distance_to(w.way[k + 1])
	return out
static func _point(u: float) -> Vector2:
	for k in w.way.size() - 1:
		var L: float = w.way[k].distance_to(w.way[k + 1])
		if u <= L: return w.way[k].lerp(w.way[k + 1], maxf(0, u) / L)
		u -= L
	return w.way[-1]


## Where she waits: some way ahead of you, or by the mirror once you are near it.
static func _ahead(p: Vector2, i: int) -> Vector2:
	var m: Dictionary = ChickData.MIRRORS[i]
	var by := mirror(i) + Vector2(-46, -34)
	var goal := _along(w.way[m.from])
	var u := _along(p)
	if absf(goal - u) < ChickData.AHEAD * ChickData.T or p.distance_to(mirror(i)) < 430: return by
	return _point(u + signf(goal - u) * ChickData.AHEAD * ChickData.T)


static func _move(dt: float) -> void:
	if w.mode != "fly":
		w.h = move_toward(w.h, 0.0, dt * 2)
		return
	var k: float = minf(1.0, w.t / w.long)
	var u := k * k * (3 - 2 * k)
	var d: Vector2 = w.to - w.from
	var was: Vector2 = w.at
	w.at = w.from + d * u + d.orthogonal().normalized() * sin(PI * u) * minf(90, d.length() * .12)
	w.h = sin(PI * minf(1, k * 1.02)) * minf(1.0, w.long)
	if w.then == "gone": w.h = maxf(w.h, k * 1.4)
	if was.distance_to(w.at) > .2: w.face = lerp_angle(w.face, (w.at - was).angle(), 1 - exp(-10 * dt))
	if k < 1: return
	w.mode = w.then
	w.t = 0.0
	w.calm = 0.0
	w.carries = false


static func _say(what: String, p: Vector2) -> void:
	if Run.time - float(w.told.get(what, -99.0)) < 5: return
	w.told[what] = Run.time
	Run.txt(p.x, p.y - 58, said(ChickWords.TELL[what]), Color("#e4f0fa"), true, 3.4)


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or w.show >= 0 or w.naming: return ""
	if w.hand >= 0: return "chick:let"
	if Run.fight > 0 or Grip.busy(): return ""
	for i in 5:
		if is_set(i) or p.distance_to(mirror(i)) > ChickData.R + 62: continue
		if i == 1 and not well(1): return "chick:branch"
		if i == 3 and not well(3): return "chick:wipe" if w.wipe <= 0 else ""
		if well(i): return "chick:turn:%d" % i
	var d := p.distance_to(w.at)
	match state():
		"seen":
			if w.mode != "perch": return ""
			if _d().trust >= ChickData.TRUST: return "chick:hand" if d < ChickData.HAND * ChickData.T else ""
			if w.gift == null and d < ChickData.OFFER * ChickData.T and (Purse.coins() > 0 or _d().buttons > 0): return "chick:leave"
		"friend", "done":
			if w.mode in ["perch", "rest"] and d < 74: return "chick:pet"
	return ""


static func prompt(what: String) -> String:
	match what.get_slice(":", 1):
		"let": return ChickWords.P_LET
		"branch": return ChickWords.P_BRANCH
		"wipe": return ChickWords.P_WIPE
		"turn": return ChickWords.P_TURN
		"hand": return ChickWords.P_HAND
		"leave": return ChickWords.P_BUTTON if _d().buttons > 0 else ChickWords.P_LEAVE
	return ChickWords.P_PET


static func use(what: String) -> void:
	match what.get_slice(":", 1):
		"let": let()
		"branch": _branch()
		"wipe":
			w.wipe = ChickData.WIPES
			Sound.play("latch", mirror(3), -4, .7)
		"turn":
			w.hand = int(what.get_slice(":", 2))
			w.push = 0.0
			w.dwell = 0.0
			w.hp = Run.P.hp
			Sound.play("latch", Run.P.position)
		"leave": _leave()
		"hand": _name()
		"pet":
			var said_: Array = ChickWords.TELL.pet
			Run.txt(w.at.x, w.at.y - 58, said(said_[w.pet % said_.size()]), Color("#e4f0fa"), true, 3.4)
			w.pet += 1
			w.gust = .5


static func _leave() -> void:
	var d := _d()
	if d.buttons > 0: d.buttons -= 1
	elif not Purse.spend(1): return
	var P := Run.P
	var u: Vector2 = (w.at - P.position).normalized()
	w.gift = P.position + u * 34
	w.t = 0.0
	w.calm = 0.0
	Sound.play("coins", w.gift)


static func _name() -> void:
	w.naming = true
	Run.mode = "menu"
	NamePad.me.ask(ChickWords.ASK, "", "", func(s):
		Run.mode = "play"
		w.naming = false
		if s == null or str(s).strip_edges() == "": return
		var d := _d()
		d.name = str(s).strip_edges().replace("[", "(").replace("{", "(")
		d.state = "friend"
		w.wait = 0.0
		w.gust = 1.6
		w.told.erase("named")
		_say("named", w.at)
		Sound.play("learn")
		Save.save())


static func _branch() -> void:
	if well(1): return
	_d().well[1] = true
	if w.ents.has("branch") and is_instance_valid(w.ents.branch):
		Run.E.erase(w.ents.branch)
		w.ents.branch.queue_free()
	w.ents.erase("branch")
	Sound.play("hit_earth", mirror(1), -3, 1.4)
	_say("branch", mirror(1))
	Save.save()


# ---------------------------------------------------------------- the mirrors

static func let() -> void:
	w.hand = -1
	w.push = 0.0
	Conjure.eat()


## The third in your arms: by its rock, the button puts it back.
static func _carried() -> void:
	if w.rock.is_empty() or not Grip.in_hand(w.rock): return
	if Run.P.position.distance_to(mirror(2)) < ChickData.R + 66:
		w.rock.prompt = func() -> String: return ChickWords.P_BACK
		w.rock.place = func() -> void:
			Grip.drop_rock(w.rock)
			w.rock = {}
			Conjure.eat()
			_d().well[2] = true
			Sound.play("hit_earth", mirror(2), 0, 1.3)
			_say("up", mirror(2))
			Save.save()
	else:
		w.rock.erase("prompt")
		w.rock.erase("place")


## You lead the light the way you press.
static func _hands(dt: float) -> void:
	if w.hand < 0: return
	var P := Run.P
	var i: int = w.hand
	if P.hp < w.hp or P.stun > 0 or P.frozen > 0 or Run.fight > 0: return let()
	w.hp = P.hp
	var m: Vector2 = w.world.test_input.get("move", Controls.move_vector())
	var u := Vector2.from_angle(w.turn[i]).orthogonal() * -1.0      # (the way the light goes as the angle grows)
	var k := m.dot(u)
	if absf(k) < .3:
		w.push = 0.0
		var off := absf(angle_difference(w.turn[i], (next(i) - mirror(i)).angle())) * mirror(i).distance_to(next(i))
		w.dwell = w.dwell + dt if off < ChickData.NEAR * ChickData.T else 0.0
		if w.dwell > ChickData.STAYS: _sets(i)
		return
	w.dwell = 0.0
	w.push = minf(1.0, w.push + dt / ChickData.TURN_UP) if signf(k) == signf(w.get("way_k", k)) else 0.0
	w.way_k = k
	w.turn[i] += signf(k) * lerpf(ChickData.TURN, ChickData.TURN_MOST, w.push * w.push) * dt


static func _sets(i: int) -> void:
	w.turn[i] = (next(i) - mirror(i)).angle()
	_d().set[i] = true
	let()
	var p := next(i)
	Run.ring(p.x, p.y, 90, Color("#fff3c4"), .7)
	Sound.play("waystone", null, -4, 1.3)
	_say("last" if i == 4 else "set", Run.P.position)
	w.wait = 2.2
	if wanted() < 0 and state() == "friend": Run.toast(said(ChickWords.TELL.wants), Color("#e4f0fa"))
	Save.save()


## The view goes with the light, and comes back.
static func _view(dt: float) -> void:
	var to := Vector2.ZERO
	if w.hand >= 0: to = spot(w.hand) - Run.P.position
	elif w.show >= 0: to = _seen_at(w.show) - Run.P.position
	w.look = w.look.lerp(to, 1 - exp(-(4.5 if w.hand >= 0 or w.show >= 0 else 7.0) * dt))
	if w.hand < 0 and w.show < 0 and w.look.length() < 2: w.look = Vector2.ZERO


# ---------------------------------------------------------------- the light

static func _begin() -> void:
	w.show = 0.0
	w.from = w.at
	w.gust = 2.0
	Sound.play("gust_warn", null, 2, 1.2)


static func total() -> float: return ChickData.GAP + 5 * ChickData.EACH + ChickData.OPENS + ChickData.STILL
## How far the light has got: 0 to 5, a mirror at a time.
static func lit() -> float:
	if state() == "done": return 5.0
	return clampf((w.show - ChickData.GAP) / ChickData.EACH, 0, 5) if on() and w.show >= 0 else 0.0


static func lane() -> PackedVector2Array: return w.way.slice(ChickData.LANE)
static func _lane_at(k: float) -> Vector2:
	var q := lane()
	var L := 0.0
	for i in q.size() - 1: L += q[i].distance_to(q[i + 1])
	var u := L * k
	for i in q.size() - 1:
		var d := q[i].distance_to(q[i + 1])
		if u <= d: return q[i].lerp(q[i + 1], u / d)
		u -= d
	return q[-1]


static func _seen_at(t: float) -> Vector2:
	if t < ChickData.GAP: return Run.P.position.lerp(mirror(0), smoothstep(0, ChickData.GAP * .8, t))
	var k := (t - ChickData.GAP) / ChickData.EACH
	if k < 5:
		var i := int(k)
		return mirror(i).lerp(next(i), k - i)
	t -= ChickData.GAP + 5 * ChickData.EACH
	if t < ChickData.OPENS: return next(4).lerp(_lane_at(t / ChickData.OPENS), smoothstep(0, .5, t))
	return _lane_at(1.0)


static func _show(dt: float) -> void:
	var was: float = w.show
	w.show += dt
	var t: float = w.show
	Run.P.iframes = maxf(Run.P.iframes, .3)
	var from := ChickData.GAP + 5 * ChickData.EACH
	var at: Vector2 = w.at
	if t < ChickData.GAP:
		# up over the first mirror, and a beat of her wings that parts the sky
		w.at = w.from.lerp(mirror(0) + Vector2(0, -20), smoothstep(0, ChickData.GAP * .7, t))
		w.h = smoothstep(0, ChickData.GAP * .7, t) * 1.3
	elif t < from: w.at = next(4)
	elif t < from + ChickData.OPENS:
		w.open = clampf((t - from) / ChickData.OPENS, 0, 1)
		w.at = _lane_at(w.open)
		w.h = 1.0
		w.gust = .5
	else: w.h = move_toward(w.h, 0.0, dt * 1.5)
	if at.distance_to(w.at) > .3: w.face = (w.at - at).angle()
	if was < ChickData.GAP and t >= ChickData.GAP:
		Sound.play("gust", null, 3, 1.3)
		Run.shake = maxf(Run.shake, 3.0)
	for i in 5: if was < ChickData.GAP + i * ChickData.EACH and t >= ChickData.GAP + i * ChickData.EACH: Sound.play("waystone", null, -7, 1.0 + i * .12)
	if was < from and t >= from: Sound.play("gust", null, 2, 1.0)
	# and from the top, her mother
	var thud := from + ChickData.OPENS + .9
	if was < thud and t >= thud:
		Sound.play("groan", null, 5, .45)
		Run.shake = maxf(Run.shake, 9.0)
		Run.toast(T(ChickWords.TELL.thud), Color("#c8d4e0"))
	if t < total(): return
	w.show = -1.0
	w.open = 1.0
	w.at = sq(ChickData.END) + Vector2(34, -40)
	w.mode = "rest"
	w.face = (Peaks.w.nest - w.at).angle()
	finish()


static func finish() -> void:
	_d().state = "done"
	Run.toast(T(ChickWords.TELL.lit), Color("#fff3c4"))
	People.add("odo", "mirror_done")
	Rules.gain_char_xp(ChickData.XP)
	Save.d.quests[ChickData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != ChickData.QUEST)
	Sound.play("learn")
	Save.save()


## Is this place in the path the light has opened through the cloud?
static func in_light(p: Vector2, wide := ChickData.WIDE) -> bool: return on() and w.open > 0 and _off_lane(p)[0] < wide
## [how far from it, which way from it].
static func _off_lane(p: Vector2) -> Array:
	var best := 1e9
	var q := p
	var way := lane()
	for i in way.size() - 1:
		var c := Geometry2D.get_closest_point_to_segment(p, way[i], way[i + 1])
		if p.distance_to(c) < best:
			best = p.distance_to(c)
			q = c
	return [best, q.direction_to(p) if best > 1 else Vector2.RIGHT]


## Creatures don't step on it.
static func _off_the_light(dt: float) -> void:
	if w.open < 1: return
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "" or e.tier == "boss" or not Peaks.in_cloud(e.position) and not in_light(e.position, 90): continue
		var o := _off_lane(e.position)
		if o[0] > 100: continue
		var step: Vector2 = o[1] * ChickData.OFF_IT * dt
		if not w.zone.bad_step(e.position + step, e.r) and Heights.step(w.zone, e.position, e.position + step) == 0: e.position += step


## (Peaks) What the cloud lets be seen: the path, as far as she has flown it, and what is round her.
static func clears(m: ShaderMaterial) -> void:
	if not on(): return
	m.set_shader_parameter("bird", w.at if w.mode != "gone" else Vector2(-9999, -9999))
	var q := lane()
	m.set_shader_parameter("lane", q)
	m.set_shader_parameter("lanes", q.size() if w.open > 0 else 0)
	var L := 0.0
	for i in q.size() - 1: L += q[i].distance_to(q[i + 1])
	m.set_shader_parameter("open", L * w.open)
	m.set_shader_parameter("wide", ChickData.WIDE)


# ---------------------------------------------------------------- Odo

static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if id != "odo" or state() == "": return {}
	var bye := [{"label": T(ChickWords.BYE), "fn": close}]
	var W := ChickWords
	if state() == "seen":
		if _d().get("told", false) and Purse.coins() == 0 and _d().buttons == 0:
			_d().buttons = ChickData.BUTTONS
			return Quests._say(n, T(W.O_BUTTONS), bye)
		return Quests._say(n, T(W.O_SEEN[0 if not _d().get("told", false) else 1]), [{"label": T(W.Q_HAWK), "fn": func():
			_d().told = true
			var give: bool = Purse.coins() == 0 and _d().buttons == 0
			if give: _d().buttons = ChickData.BUTTONS
			Run.dialog_next = Quests._say(n, T(W.O_HAWK) + (" " + T(W.O_BUTTONS) if give else ""), bye)
			reopen.call()}] + bye)
	# (now and then; the rest of the time he has his own things to say)
	var k: String = state()
	if _d().get("heard", "") == k and Run.rand() < .6: return {}
	var list: Array = W.O_DONE if k == "done" else W.O_FRIEND
	var i := 0 if _d().get("heard", "") != k else 1
	_d().heard = k
	return Quests._say(n, said(list[i]), bye)


static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(ChickData.QUEST)
	Save.d.erase("chick")
	if Save.d.get("troubles") is Dictionary: Save.d.troubles.fogroad = {"state": "done", "at": 0, "el": "wind", "fit": "good"}
	var d := _d()
	var at := [113.6, 193.0]
	if what != "first":
		d.state = "seen"
		Save.d.quests[ChickData.QUEST] = {"state": "active", "n": 0}
		at = [101.0, 192.0]
	if what == "hand": d.trust = ChickData.TRUST
	if what in ["mirrors", "last", "done"]:
		d.trust = ChickData.TRUST
		d.name = "Vela"
		d.state = "friend"
		at = [90.0, 186.4]
	if what in ["last", "done"]:
		d.set = [true, true, true, true, false]
		d.well = [true, true, true, true, true]
		at = [80.4, 113.0]
	if what == "done":
		d.set[4] = true
		d.state = "done"
		Save.d.quests[ChickData.QUEST].state = "done"
		at = [46.5, 121.0]
	if Purse.coins() < 5: Purse._d().coins = 5
	world.enter_zone(ChickData.ZONE, sq(at))


# ---------------------------------------------------------------- drawing (all stand-ins, until the Cartographer's pieces come)

var _over: Node2D
var _words: Node2D

func _process(_dt: float) -> void:
	for n: CanvasItem in [self, _over, _words]: n.queue_redraw()


static func _sees(p: Vector2, by := 1400.0) -> bool: return (Run.P.position + w.look).distance_to(p) < by


func _draw() -> void:
	if not on() or get_parent() != Run.zone or Run.P == null: return
	for i in 5:
		var p := mirror(i)
		if not _sees(p): continue
		_stand(p, i)
		if i != 2 or well(2): _glass(self, p, i, w.turn[i], 1.0)
		if i == 1 and not well(1): _twig(p)
		if i == 3 and not well(3): draw_circle(p, 19, Color(.86, .90, .93, .8 * (w.wipe / ChickData.WIPES if w.wipe > 0 else 1.0)))
	if w.gift != null: _shiny(w.gift)


## What lights up, over the cloud: the light on the ground, the rays, and her.
func _draw_over(ci: Node2D) -> void:
	if not on() or get_parent() != Run.zone or Run.P == null: return
	for i in 5:
		if is_set(i) and lit() <= i: continue
		if lit() > i or not well(i) or Run.P.position.distance_to(mirror(i)) > 700 and w.hand != i: continue
		_patch(ci, spot(i), w.turn[i], .8 if w.hand == i else .5)
	for i in 5:
		var k := clampf(lit() - i, 0, 1)
		if k <= 0: continue
		var a := mirror(i)
		var z := a.lerp(next(i), k)
		var on_: float = 1.0 if w.show >= 0 else .55
		var breath := .9 + .1 * sin(Run.time * 1.3 + i)
		for q in [[22.0, .07], [11.0, .13], [4.0, .30]]: ci.draw_line(a, z, Color(1, .95, .74, q[1] * on_ * breath), q[0], true)
		_patch(ci, z, (z - a).angle(), .7 * on_)
	if w.mode != "gone" and w.at != Vector2.ZERO and _sees(w.at): _draw_her(ci)


func _draw_words(ci: Node2D) -> void:
	if not on() or Run.quiet or Run.P == null: return
	if w.hand >= 0:
		Look.wtext(ci, Look.BODY, 15, T(ChickWords.HINT), spot(w.hand) + Vector2(0, 92), Color("#fff3c4"))
		Look.wtext(ci, Look.BODY, 14, T(ChickWords.P_LET).format({"key": Controls.prompt("interact")}), spot(w.hand) + Vector2(0, 118), Color("#ffd76a"))
	elif Run.talk_to.begins_with("chick:"): Look.wtext(ci, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 58), Color("#ffd76a"))


## A heap of stones and twigs on a rock, put together by a bird.
func _stand(p: Vector2, i: int) -> void:
	draw_colored_polygon(_blot(p + Vector2(5, 7), ChickData.R + 5, i, .09), Color(0, 0, 0, .28))
	draw_colored_polygon(_blot(p, ChickData.R + 4, i, .09), Color("#4a463f"))
	draw_colored_polygon(_blot(p - Vector2(1.5, 2), ChickData.R + 1, i, .09), Color("#8b867b"))
	draw_colored_polygon(_blot(p - Vector2(4, 5), ChickData.R * .74, i + 1, .1), Color("#a29d90"))
	for b in 9:
		var a := b * 2.4 + i
		var q := p + Vector2.from_angle(a) * (17 + (b % 3) * 3)
		var u := Vector2.from_angle(a + 1.4 + .3 * sin(b * 3.0)) * (9 + (b * 5) % 5)
		draw_line(q - u, q + u, Color("#33261a"), 4.4, true)
		draw_line(q - u, q + u, Color("#7d5f40") if b % 2 else Color("#94754f"), 2.6, true)


## The five are different: a dressing mirror, an oval one, one with a handle, a barber's and a broken piece. Tilted up, so you see glass.
static func _glass(ci: CanvasItem, p: Vector2, i: int, a: float, size: float) -> void:
	var out := PackedVector2Array()
	match i:
		0: for q in [[-9, -15], [7, -15], [9, -13], [9, 13], [7, 15], [-9, 15]]: out.append(Vector2(q[0], q[1]))
		4: for q in [[-9, -11], [2, -16], [9, -6], [6, 4], [10, 11], [-3, 15], [-10, 6]]: out.append(Vector2(q[0], q[1]))
		_: for b in 24: out.append(Vector2(cos(TAU * b / 24) * (9 if i != 3 else 12), sin(TAU * b / 24) * (15 if i == 1 else 12)))
	ci.draw_set_transform(p, a, Vector2.ONE * size * 1.15)
	if i == 2:
		ci.draw_line(Vector2(0, 11), Vector2(-3, 27), Color("#2a1d10"), 7.5, true)
		ci.draw_line(Vector2(0, 11), Vector2(-3, 26), Color("#b08a3c"), 4.6, true)
	if i != 4:
		var rim := PackedVector2Array()
		for q in out: rim.append(q * 1.26)
		ci.draw_colored_polygon(rim, Color("#2a1d10"))
		var gold := PackedVector2Array()
		for q in out: gold.append(q * 1.17)
		ci.draw_colored_polygon(gold, [Color("#8a5a34"), Color("#c39a4a"), Color("#b08a3c"), Color("#a7adb3")][i])
	else:
		var edge := PackedVector2Array()
		for q in out: edge.append(q * 1.12)
		ci.draw_colored_polygon(edge, Color("#26343d"))
	ci.draw_colored_polygon(out, Color("#a9c6d6"))
	var lit_ := PackedVector2Array()
	for q in out: lit_.append(Vector2(q.x * .55 + 2.4, q.y * .8))
	ci.draw_colored_polygon(lit_, Color("#dceaf2"))
	ci.draw_line(Vector2(-3, -9), Vector2(4, 1), Color(1, 1, 1, .9), 2.2, true)
	ci.draw_line(Vector2(-4, -2), Vector2(1, 6), Color(1, 1, 1, .6), 1.4, true)
	ci.draw_set_transform(Vector2.ZERO)


## The branch that has come down on the second.
func _twig(p: Vector2) -> void:
	var a := p + Vector2(-44, 22)
	var z := p + Vector2(46, -18)
	draw_line(a + Vector2(4, 6), z + Vector2(4, 6), Color(0, 0, 0, .25), 9, true)
	draw_line(a, z, Color("#2b1d12"), 10, true)
	draw_line(a, z, Color("#6d4d30"), 6.6, true)
	for b in 11:
		var q := a.lerp(z, .1 + b * .085)
		var u := (z - a).normalized().rotated((.9 if b % 2 else -.9)) * (17 + (b * 7) % 9)
		draw_line(q, q + u, Color("#2e4a2c"), 7, true)
		draw_line(q, q + u, Color("#4f7a45") if b % 3 else Color("#5f8c50"), 4.4, true)


func _shiny(p: Vector2) -> void:
	draw_circle(p + Vector2(1.5, 2), 6.5, Color(0, 0, 0, .3), true, -1, true)
	draw_circle(p, 6.5, Color("#6b4a14"), true, -1, true)
	draw_circle(p, 5.2, Color("#e8bf55"), true, -1, true)
	draw_arc(p, 3.2, 0, TAU, 16, Color("#a87a24"), 1.2, true)
	var k := maxf(0, sin(Run.time * 3))
	for u in [Vector2(9, 0), Vector2(0, 9)]: draw_line(p - u * k, p + u * k, Color(1, 1, .9, .8 * k), 1.6, true)


## The light a mirror throws: soft, and longer the way it comes from.
static func _patch(ci: CanvasItem, p: Vector2, a: float, k: float) -> void:
	if Vale._soft == null and Peaks._soft == null: return
	ci.draw_set_transform(p, a, Vector2(1.5, 1))
	ci.draw_texture_rect(Peaks._soft, Rect2(-52, -52, 104, 104), false, Color(1, .93, .66, .55 * k))
	ci.draw_texture_rect(Peaks._soft, Rect2(-27, -27, 54, 54), false, Color(1, .98, .88, .9 * k))
	ci.draw_set_transform(Vector2.ZERO)


static func _blot(p: Vector2, r: float, sd: float, wob := .12) -> PackedVector2Array:
	var out := PackedVector2Array()
	for b in 26:
		var a := TAU * b / 26
		out.append(p + Vector2.from_angle(a) * r * (1 + wob * sin(a * 3 + sd * 2) + wob * .6 * sin(a * 7 + sd * 3)))
	return out


# ---- her: white and pale blue, all down and air, with a head too big for her

const SHADE := "#5d7f9c"
const DOWN := "#eef5fa"
const BLUE := "#a9cbe2"

func _draw_her(ci: Node2D) -> void:
	var fly: bool = w.h > .05 or w.mode == "fly"
	var p: Vector2 = w.at + Vector2(0, -34 * w.h)
	var size: float = 1.0 + .22 * w.h
	# her shadow, farther off the higher she is
	if Peaks._soft != null: ci.draw_texture_rect(Peaks._soft, Rect2(w.at + Vector2(10 + 26 * w.h, 14 + 34 * w.h) - Vector2(34, 26), Vector2(68, 52)), false, Color(0, 0, 0, .34 * (1 - .4 * w.h)))
	# the air she moves
	var g: float = maxf(w.gust, .25 if fly else 0.0)
	if g > 0:
		for b in 7:
			var a := Run.time * 2.6 + b * TAU / 7
			var r := 46 + 10 * sin(Run.time * 3 + b * 2) + 26 * minf(1, g)
			ci.draw_arc(p, r, a, a + .7, 10, Color(1, 1, 1, .34 * minf(1, g * 1.4)), 2.2, true)
	var beat: float = sin(Run.time * (13.0 if fly else 2.2))
	var open: float = (.86 + .14 * beat) if fly else .30 + .02 * beat
	if w.gust > 0 and not fly: open = .6 + .2 * sin(Run.time * 18)
	ci.draw_set_transform(p, w.face, Vector2.ONE * size)
	# tail: three soft feathers that come apart into air
	for s in [-1, 0, 1]:
		var way := Vector2.from_angle(PI + s * .3 + .05 * sin(Run.time * 4 + s))
		_feather(ci, way * 9, way, 25, 5.5, DOWN if s else BLUE)
	for side in [-1, 1]:
		# the wing: its feathers fan out from the shoulder
		var sh := Vector2(4, side * 8.5)
		for f in 7:
			var u := f / 6.0
			var fold := lerpf(PI * .93, PI * (.42 + .42 * u), open)
			var way := Vector2.from_angle(side * fold)
			var L := lerpf(22 - 5 * u, 41 - 17 * absf(u - .15), open)
			_feather(ci, sh + Vector2(-4 * u, 0), way, L, 5.4, BLUE if f % 2 else DOWN)
		ci.draw_circle(sh, 7.4, Color(SHADE), true, -1, true)
		ci.draw_circle(sh, 6.3, Color(DOWN), true, -1, true)
	# body and head, of tufts of down
	for q in [[-7, 0, 9.5], [0, 0, 11.5], [6, 0, 10]]: ci.draw_circle(Vector2(q[0], q[1]), q[2] + 1.4, Color(SHADE), true, -1, true)
	for q in [[-7, 0, 9.5], [0, 0, 11.5], [6, 0, 10]]: ci.draw_circle(Vector2(q[0], q[1]), q[2], Color(DOWN), true, -1, true)
	for b in 9:
		var q := Vector2.from_angle(b * 2.4) * 8.5 * sqrt((b + .5) / 9.0) - Vector2(2, 0)
		ci.draw_arc(q, 3.6, 2.2, 4.4, 6, Color(BLUE), 1.5, true)
	var hd := Vector2(16.5, 0)
	var beak := PackedVector2Array([hd + Vector2(8, -3.6), hd + Vector2(17, 0), hd + Vector2(8, 3.6)])
	ci.draw_colored_polygon(PackedVector2Array([hd + Vector2(7, -5), hd + Vector2(19, 0), hd + Vector2(7, 5)]), Color("#3a2f22"))
	ci.draw_colored_polygon(beak, Color("#e0b04c"))
	ci.draw_circle(hd, 11.2, Color(SHADE), true, -1, true)
	ci.draw_circle(hd, 10, Color("#f6fafd"), true, -1, true)
	for s in [-1, 0, 1]: _feather(ci, hd - Vector2(3, -s * 2.0), Vector2.from_angle(PI + s * .42 + .08 * sin(Run.time * 5 + s)), 13, 3.2, BLUE)
	for s in [-1, 1]:
		var e := hd + Vector2(3.6, s * 6.2)
		ci.draw_circle(e, 2.9, Color("#1c2a36"), true, -1, true)
		ci.draw_circle(e + Vector2(.9, -.8), 1.0, Color(1, 1, 1), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	if w.carries: _glass(ci, p + Vector2.from_angle(w.face) * 36, 2, w.face + .6, .75)


## A soft feather, whose tip comes apart.
static func _feather(ci: CanvasItem, from: Vector2, way: Vector2, L: float, half: float, c: String) -> void:
	var n := way.orthogonal()
	var line := func(k: float) -> PackedVector2Array:
		var h := half * k
		return PackedVector2Array([from - n * h * .5, from + way * L * .45 - n * h, from + way * L * .86 - n * h * .62, from + way * L * (.96 + .04 * k), from + way * L * .8 + n * h * .3, from + way * L * .9 + n * h * .75, from + way * L * .45 + n * h, from + n * h * .5])
	ci.draw_colored_polygon(line.call(1.28), Color(SHADE))
	ci.draw_colored_polygon(line.call(1.0), Color(c))
	ci.draw_line(from + way * L * .2, from + way * L * .72, Color(SHADE, .45), 1.0, true)

class_name Proving
extends Node2D
## The proving house (v0.103, docs/capital-pruebas.md; numbers and words in ProofData): the workshops' third commission, the
## shield's. You stand on a stone and rams come at you on their chains. A shield raised as the head crosses the brass line
## stops one dead (the perfect block of every fight); a little early, you hold and are dragged; much too early, or with a
## shield that has no body, you end in the straw. Three rounds, then the Grandmother, whom nobody has stopped.
##
## The save: Save.d.ram = {state: "" | "on" | "ready" | "done", round, el, falls}. How many you have stopped in this round
## lives while you are here (w.n).

static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * ProofData.T
static func slab() -> Vector2: return sq(ProofData.SLAB)
static func state() -> String: return _d().state


static func _d() -> Dictionary:
	if not Save.d.get("ram") is Dictionary: Save.d.ram = {}
	Save.d.ram.merge({"state": "", "round": 0, "el": "", "falls": 0})
	Save.d.ram.round = int(Save.d.ram.round)
	return Save.d.ram


static func lay(_world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id == "workshops" and state() == "done":
		var head := Trophy.new()
		head.name = "RamHead"
		head.z_index = 1
		zone.add_child(head)
		Deep._disc(zone, Trophy.at(), 40.0, Zone.L_WALK)
	if zone.id != "proof": return
	w = {"ph": "idle", "t": 0.0, "ram": 0, "weight": "even", "u": [ProofData.REST, ProofData.REST], "from": 0.0, "n": 0, "last": -1, "clicks": 0, "feints": 0, "up": -9.0, "practice": false, "fast": 1.0, "far": 0.0,
		"fly": {}, "bits": [], "flash": -1.0, "said": -9.0, "lower": 1.0, "split": 1.0 if state() in ["ready", "done"] else 0.0, "drag": Vector2.ZERO, "look": Vector2.ZERO, "hook": [0.0, 0.0], "heap": {}}
	for i in 2:
		w.hook[i] = ProofData.RAMS[i].back - ProofData.RAMS[i].long
		for d in ProofData.RAMS[i].beams:
			for s in [-1, 1]: Deep._disc(zone, slab() + way(i) * (ProofData.REST - d) + way(i).orthogonal() * s * BEAM, 8.0, Zone.L_WALK)
	var view := Proving.new()
	view.name = "Proving"
	view.z_index = 1
	zone.add_child(view)
	var over := Over.new()
	over.name = "ProvingBeams"
	over.z_index = 5
	zone.add_child(over)


static func round_() -> Dictionary: return ProofData.ROUNDS[2 if w.practice else mini(_d().round, 3)]
static func grand() -> bool: return not w.practice and state() == "on" and _d().round >= 3
static func ram(i: int) -> Dictionary: return ProofData.GRAND if i == 0 and grand() else ProofData.RAMS[i]
static func way(i: int) -> Vector2: return Vector2(ProofData.RAMS[i].dir[0], ProofData.RAMS[i].dir[1])
static func working() -> bool: return not w.is_empty() and (state() == "on" or w.practice)
static func on_stone() -> bool:
	var d: Vector2 = Run.P.position - slab()
	return absf(d.x) < ProofData.HALF + 8 and absf(d.y) < ProofData.HALF + 8


static func _shout(what: String, now := false) -> void:
	if not now and Run.time - w.said < 2.2: return
	w.said = Run.time
	Commission.say("prover", ProofData.BARKS[what][randi() % ProofData.BARKS[what].size()])


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if w.is_empty() or Run.zone == null or Run.zone.id != "proof": return
	for b in w.bits:
		b.p += b.v * dt
		b.v *= exp(-3.6 * dt)
		b.a += b.s * dt
		b.t -= dt * .8
	w.bits = w.bits.filter(func(b): return b.t > 0)
	if w.flash >= 0:
		w.flash += dt
		if w.flash > .6: w.flash = -1.0
	if w.split > 0: w.split = minf(1, w.split + dt * 1.6)
	if Run.shield.get("t", 0.0) > 0: w.up = Run.time
	w.look = (w.look as Vector2).lerp(LOOK if working() and Run.P.position.distance_to(slab()) < 260 else Vector2.ZERO, 1 - exp(-2.5 * dt))
	var P := Run.P
	if not w.fly.is_empty(): _flying(dt)
	elif w.drag != Vector2.ZERO:
		var step: Vector2 = w.drag * minf(1, dt * 9)
		if not Run.zone.bad_step(P.position + step, P.r - 2): P.position += step
		w.drag -= step
		if w.drag.length() < 1: w.drag = Vector2.ZERO
	if not working():
		for i in 2: w.u[i] = lerpf(w.u[i], ProofData.REST, 1 - exp(-3 * dt))
		return
	# between blows, standing still, you find the middle of the stone again
	if w.ph in ["idle", "wind"] and on_stone() and P.move == Vector2.ZERO and w.fly.is_empty() and w.drag == Vector2.ZERO: P.position = P.position.move_toward(slab(), 55 * dt)
	w.t += dt
	var i: int = w.ram
	match w.ph:
		"idle":
			for k in 2: w.u[k] = lerpf(w.u[k], ProofData.REST, 1 - exp(-4 * dt))
			if w.lower < 1: w.lower = minf(1, w.lower + dt / 1.7)
			if not on_stone() or not w.fly.is_empty():
				if w.practice and w.t > 5: _end_practice()
				w.t = minf(w.t, .2) if not w.practice else w.t
			elif w.t > w.get("wait", ProofData.GAP) and w.lower >= 1 and _at_lever(): _next()
		"wind":
			var long: float = ProofData.WIND * w.fast * (2.0 if grand() else 1.0)
			# the hook is thrown to it, and then it is pulled
			var tail: float = w.u[i] - ram(i).long
			w.hook[i] = lerpf(w.hook_from, tail, minf(1, w.t / HOOK))
			w.u[i] = lerpf(w.from, ram(i).back, smoothstep(HOOK / long, 1, w.t / long))
			var clicks := 5 if grand() else 3
			if w.t > long * (w.clicks + .8) / (clicks + .4) and w.clicks < clicks:
				w.clicks += 1
				Sound.play("latch", _head(i), 2, (.6 if grand() else .85) + .1 * w.clicks)
			if w.t >= long: _phase("hold")
		"hold":
			if w.t > w.hold and w.feints > 0:
				w.feints -= 1
				Sound.play("creak", _head(i), 0, 1.3)
				_phase("feint")
			elif w.t > w.hold:
				w.passed = false
				Sound.play("gust", _head(i), -6, .6 if grand() else 1.0)
				_phase("go")
		"feint":
			w.u[i] = ram(i).back + 34 * sin(minf(1, w.t / ProofData.FEINT) * PI)
			w.hook[i] = w.u[i] - ram(i).long
			if w.t > ProofData.FEINT:
				w.hold = randf_range(.25, .7)
				_phase("hold")
		"go": _going(i, dt)
		"back":
			var k: float = w.t / (ProofData.SWING + w.far)
			w.u[i] = lerpf(w.from, w.rest_to, 1 - pow(1 - minf(1, k * 1.7), 3)) if k < .6 else lerpf(w.rest_to, ProofData.REST, smoothstep(.6, 1, k))
			if k >= 1: _phase("idle")


static func _phase(p: String) -> void:
	w.ph = p
	w.t = 0.0


static func _head(i: int) -> Vector2: return slab() + way(i) * float(w.u[i])


## Which ram comes now, how heavy, and whether it lies.
static func _next() -> void:
	var r := round_()
	var i := 0
	if r.rams > 1:
		i = randi() % 2
		if w.last == i and w.get("same", 0) >= 1: i = 1 - i
	w.same = int(w.get("same", 0)) + 1 if w.last == i else 0
	w.last = i
	w.ram = i
	w.weight = "grand" if grand() else ["light", "even", "heavy"][randi() % 3] if r.get("stane", false) else "even"
	w.feints = (1 if randf() < .35 else 0) if r.get("stane", false) else 0
	w.hold = randf_range(ProofData.HOLD[0], ProofData.HOLD[1])
	w.clicks = 0
	w.from = w.u[i]
	w.hook_from = w.hook[i]
	w.wait = ProofData.GAP
	Sound.play("creak", sq(ProofData.RAMS[i].winch), -4, .5 if grand() else .8)
	_phase("wind")


static func _going(i: int, dt: float) -> void:
	var r := ram(i)
	var P := Run.P
	var long: float = ProofData.WEIGHTS[w.weight]
	var d: float = ProofData.LINE - r.back
	# it gathers pace by its weight up to the line, and from there it always comes the same
	if w.t < long: w.u[i] = r.back + d * pow(w.t / long, ProofData.PACE * long / d)
	else: w.u[i] = ProofData.LINE + ProofData.PACE * (w.t - long) if not w.passed else w.u[i] + ProofData.PACE * .5 * dt
	var me: Vector2 = P.position - slab()
	var along := me.dot(way(i))
	var side := absf(me.dot(way(i).orthogonal()))
	if not w.passed and w.u[i] >= along - ProofData.REACH:
		w.passed = true
		if side < r.wide * .5 + 16 and along > -80 and along < 130 and w.fly.is_empty(): return _blow(i)
		if along < 130: _shout("aside", true)
	if w.passed and w.u[i] > 90: _return(i, ProofData.REST - 40)


static func _return(i: int, to: float) -> void:
	w.from = w.u[i]
	w.rest_to = to
	_phase("back")


## The blow arrives: what your shield is made of, and how long it has been up.
static func _blow(i: int) -> void:
	var s := Run.shield
	var h := _head(i)
	var up: bool = s.get("t", 0.0) > 0 and Run.shield_faces(h.x, h.y)
	w.fast = 1.0
	w.far = 0.0
	if not up: return _fall(i, "dropped" if Run.time - w.up < 1.0 else "none")
	if not ProofData.SOLID.has(s.el): return _fall(i, "soft")
	var how: Dictionary = ProofData.SOLID[s.el]
	if not how.get("breaks", false) or s.age <= ProofData.PERFECT: Shields.show(h, s.age <= ProofData.PERFECT)
	if s.age <= ProofData.PERFECT: return _stop(i, s.el, how)
	if how.get("breaks", false): return _fall(i, "shatter")
	# held, but a little early: it pushes you back
	Sound.play("hit_" + s.el, h, -4)
	Sound.play("hammer", h, -4, .7)
	Run.shake = maxf(Run.shake, .2)
	Run.txt(slab().x, slab().y + 78, T("Blocked"), "#cfeeee")
	w.drag = way(i) * how.drag * (1.5 if grand() else 1.0)
	_spray(h, way(i), 6, Color(MagicData.ELEMENTS[s.el].c))
	_return(i, ProofData.REST - 30)
	var after: Vector2 = Run.P.position + w.drag - slab()
	if maxf(absf(after.x), absf(after.y)) > ProofData.HALF: _lose("off")
	else: _shout("early")


static func _stop(i: int, el: String, how: Dictionary) -> void:
	var h := _head(i)
	w.flash = 0.0
	w.hit = h
	w.hit_el = el
	w.n += 1
	w.fast = how.get("next", 1.0)
	w.far = how.get("far", 0.0)
	w.drag = way(i) * how.get("back", 0.0)
	Run.hitstop = maxf(Run.hitstop, .07)
	Run.shake = maxf(Run.shake, .5 if grand() else .25)
	Sound.play("hit_" + el, h)
	Sound.play("hammer", h, 2, .45 if grand() else .62)
	Sound.play("bell", h, -8, .8 if grand() else 1.5)
	_spray(h, -way(i), 18, Color(MagicData.ELEMENTS[el].c).lightened(.2))
	_spray(h, -way(i), 12, Color("#ffe9a8"))
	Run.txt(slab().x, slab().y + 78, T("Perfect block"), "#ffd76a", true)
	if grand(): return _split(el)
	_return(i, ram(i).back + 20)
	if w.practice:
		if w.n > 1: Run.txt(slab().x, slab().y + 100, T(ProofData.STREAK).format({"n": w.n}), "#ffe9a8")
		return
	if w.n >= round_().n: _round_done()
	elif randf() < .5: _shout("good")


static func _round_done() -> void:
	var d := _d()
	d.round += 1
	w.n = 0
	w.wait = 2.6
	w.last = -1
	for k in 3: Run.after(.3 + k * .14, func(): Sound.play("bell", slab(), -8, 1.2 + k * .3))
	if d.round >= 3:
		w.lower = 0.0
		_shout("grand", true)
	else: Commission.say("prover", ProofData.BARKS.round[d.round - 1])
	w.said = Run.time
	Save.save()


## The Grandmother, split from end to end.
static func _split(el: String) -> void:
	var d := _d()
	d.el = el
	d.state = "ready"
	w.split = .01
	w.ph = "idle"
	for k in 26: _spray(slab() + way(0) * (w.u[0] - randf() * 200), Vector2.from_angle(randf() * TAU), 1, Color("#8a5a32"))
	Run.after(.35, func(): Sound.play("fall", slab(), 0, .7))
	_shout("split", true)
	Commission.ready(ProofData.QUEST)


## Into the straw, and the round again.
static func _fall(i: int, why: String) -> void:
	var P := Run.P
	_d().falls += 1
	w.fly = {"a": P.position, "b": slab() + way(i) * ProofData.STRAW[i] + way(i).orthogonal() * randf_range(-22, 22), "t": 0.0, "to": way(i)}
	w.drag = Vector2.ZERO
	Run.shield.t = 0.0
	Sound.play("hammer", P.position, 0, .8)
	Sound.play("gust", P.position, -4)
	if why == "shatter":
		Sound.play("hit_frost", P.position)
		_spray(_head(i), way(i), 20, Color("#cdefff"))
	Run.shake = maxf(Run.shake, .35)
	_lose(why)


static func _lose(why: String) -> void:
	if why == "soft" and Run.shield.has("el"): _spray(_head(w.ram), way(w.ram), 12, Color(MagicData.ELEMENTS[Run.shield.el].c))
	w.n = 0
	w.wait = 1.0
	_shout(why, true)


static func _flying(dt: float) -> void:
	var P := Run.P
	var f: Dictionary = w.fly
	f.t += dt
	P.stun = maxf(P.stun, .12)
	if f.t < .42: P.position = f.a.lerp(f.b, 1 - pow(1 - f.t / .42, 2))
	elif not f.has("down"):
		f.down = true
		P.position = f.b
		P.stun = .75
		w.heap = {"p": f.b, "t": 0.0}
		Sound.play("hit_sand", P.position, -2)
		for k in 30: w.bits.append({"p": P.position + f.to * 14, "v": Vector2.from_angle(randf() * TAU) * randf_range(30, 210), "a": randf() * TAU, "s": randf_range(-7, 7), "t": 1.0, "c": Color("#e3c04f").darkened(randf() * .25), "r": randf_range(5, 11), "straw": true})
	if f.t > .8: w.fly = {}


## The one with the lever is at it.
static func _at_lever() -> bool:
	var who: String = "prover" if round_().get("stane", false) else "proof_hand"
	return not Run.people.has(who) or (Run.people[who].at as Vector2).distance_to(home(who)) < 12


## Working, you look a little toward where they come from, so that both are in sight.
static func look_away() -> Vector2: return w.get("look", Vector2.ZERO)


static func _spray(p: Vector2, u: Vector2, n: int, c: Color) -> void:
	for k in n: w.bits.append({"p": p, "v": u.rotated(randf_range(-1.1, 1.1)) * randf_range(60, 260), "a": randf() * TAU, "s": randf_range(-9, 9), "t": randf_range(.5, 1.0), "c": c.darkened(randf() * .3), "r": randf_range(2.5, 6.5)})


# ---------------------------------------------------------------- the talk

static func now() -> String: return ProofData.NOW.get(state(), Quests.def(ProofData.QUEST).desc)


## Where they stand while there is work: one has the lever, the other watches. In the third round Stane takes it.
static func home(id: String) -> Variant:
	if not working() or not id in ["prover", "proof_hand"]: return null
	return sq(LEVER) + Vector2(-26, -22) if (id == "prover") == bool(round_().get("stane", false)) else sq([9.6, 15.4])
static func facing(id: String) -> Variant:
	var at = home(id)
	return null if at == null else (slab() - (at as Vector2)).angle()


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null or Run.zone.id != "proof" or id != "prover": return {}
	var d := _d()
	var bye := [{"label": T("Farewell"), "fn": close}]
	if Karma.hostile("workshops"): return Quests._say(n, T(ProofData.COLD), [{"label": T("Leave"), "fn": close}])
	var take := {"label": T(ProofData.TAKE), "fn": func():
		begin()
		close.call()}
	match d.state:
		"":
			if not Rules.unlocked("shield"): return Quests._say(n, T(ProofData.NEED), bye)
			if not ProofData.SOLID.keys().any(func(el): return Rules.unlocked(el)): return Quests._say(n, T(ProofData.NEED_SOLID), bye)
			return Quests._say(n, T(ProofData.ASK), [take, {"label": T(ProofData.HOW), "fn": func():
				Run.dialog_next = Quests._say(n, T(ProofData.TOLD), [take, {"label": T("Not now"), "fn": close}])
				reopen.call()}, {"label": T("Not now"), "fn": close}])
		"on": return Quests._say(n, T(ProofData.WORKING), [{"label": T("On my way"), "fn": close}, {"label": T(ProofData.HOW), "fn": func():
			Run.dialog_next = Quests._say(n, T(ProofData.TOLD), [{"label": T("On my way"), "fn": close}])
			reopen.call()}])
		"ready": return Quests._say(n, T(ProofData.DONE_ASK).format({"mark": T(ProofData.MARK[d.el])}), [{"label": T(ProofData.LEARN).format({"xp": Quests.def(ProofData.QUEST).xp}), "fn": func():
			d.state = "done"
			Commission.finish(ProofData.QUEST, "shield", ProofData.LEARNED)
			close.call()}])
		"done": return Quests._say(n, Commission.chat(id, ProofData.AFTER), [{"label": T(ProofData.PRACTISE), "fn": func():
			practise()
			close.call()}] + bye)
	return {}


static func begin() -> void:
	var d := _d()
	d.state = "on"
	d.round = 0
	w.n = 0
	w.wait = 1.2
	_phase("idle")
	Commission.start(ProofData.QUEST)
	_shout("start", true)


## Afterwards, as many as you like: they teach nothing more, but nobody dies of them.
static func practise() -> void:
	w.practice = true
	w.n = 0
	w.wait = 1.4
	_phase("idle")
	_shout("practise", true)
static func _end_practice() -> void:
	w.practice = false
	w.n = 0


# ---------------------------------------------------------------- how it looks

const INK := Color("#15131a")
const LEVER := [9.2, 8.2]
const BEAM := 60.0            # half the length of a beam, to its posts
const HOOK := .26
const LOOK := Vector2(-40, -76)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if Proving.w.is_empty() or get_parent().is_queued_for_deletion(): return
	var W := Proving.w
	var c := Proving.slab()
	for i in 2:
		var u := Proving.way(i)
		var n := u.orthogonal()
		_worn(c, u, n, ProofData.RAMS[i].back + 20, i)
		# its brass line, let into the floor; it lights up as the head crosses it, and the edge of your stone with it
		var m: Vector2 = c + u * ProofData.LINE
		var mine: bool = W.ram == i and Proving.working()
		var now: bool = mine and W.ph == "go" and W.u[i] > ProofData.LINE - 14 and not W.get("passed", false)
		if now:
			for k in 4: draw_line(m - n * (60 + k * 3), m + n * (60 + k * 3), Color(1, .86, .4, .16), 14 + k * 9)
		draw_line(m - n * 61, m + n * 61, Color(INK, .55), 9)
		draw_line(m - n * 60, m + n * 60, Color("#fff3bf") if now else Color("#c9982f"), 7)
		for k in 5: draw_circle(m + n * (k - 2) * 27, 1.7, Color(INK, .7))      # (its nails)
		if not now: draw_line(m - n * 60 - u * 2, m + n * 60 - u * 2, Color("#e6bb55"), 1.6)
	_stone(c, W)
	if Proving.working() and W.ph in ["wind", "hold", "feint", "go"]:      # (the edge it comes to)
		var u := Proving.way(W.ram)
		var n := u.orthogonal()
		var e: Vector2 = c - u * (ProofData.HALF - 5)
		var now: bool = W.ph == "go" and W.u[W.ram] > ProofData.LINE - 14 and not W.get("passed", false)
		draw_line(e - n * (ProofData.HALF - 4), e + n * (ProofData.HALF - 4), Color("#fff3bf") if now else Color(1, .72, .28, .75), 7 if now else 4)
		if now:
			for k in 4: draw_rect(Rect2(c - Vector2.ONE * (ProofData.HALF + 2 + k * 3), Vector2.ONE * (ProofData.HALF + 2 + k * 3) * 2), Color(1, .9, .5, .5 - k * .11), false, 4)
	for i in 2: _winding(i, W)
	_lever()
	for i in 2:
		if i == 0 and (Proving.grand() or W.split > 0): continue
		_ram(i, ProofData.RAMS[i], W.u[i], W.weight if W.ram == i and Proving.working() else "even", 1.0)
	if Proving.grand(): _ram(0, ProofData.GRAND, W.u[0] if W.lower >= 1 else ProofData.REST, "grand", W.lower)
	if W.split > 0: _broken(W)
	for b in W.bits:
		var col := Color(b.c, minf(1, b.t * 2))
		if b.get("straw", false): draw_line(b.p, b.p + Vector2.from_angle(b.a) * b.r, col, 1.8, true)
		else:
			var pts := PackedVector2Array()
			for k in 4: pts.append(b.p + Vector2.from_angle(b.a + k * TAU / 4) * b.r * (1.0 if k % 2 else .6))
			draw_colored_polygon(pts, col)
	if W.flash >= 0:
		var k: float = W.flash / .6
		var col := Color(MagicData.ELEMENTS[W.hit_el].c).lightened(.4)
		draw_arc(W.hit, 12 + k * 90, 0, TAU, 48, Color(col, 1 - k), 7 * (1 - k) + 1, true)
		for q in 10: draw_line(W.hit + Vector2.from_angle(q * TAU / 10 + .2) * (14 + k * 50), W.hit + Vector2.from_angle(q * TAU / 10 + .2) * (30 + k * 84), Color(1, .95, .75, 1 - k), 4 * (1 - k) + 1, true)


## The stone, worn by feet, with a brass stud lit for each ram you have stopped.
func _stone(c: Vector2, W: Dictionary) -> void:
	var h := ProofData.HALF
	draw_rect(Rect2(c - Vector2(h - 3, h - 5), Vector2(h, h) * 2), Color(0, 0, 0, .28))
	draw_rect(Rect2(c - Vector2(h, h), Vector2(h, h) * 2), INK)
	draw_rect(Rect2(c - Vector2(h - 2.5, h - 2.5), Vector2(h - 2.5, h - 2.5) * 2), Color("#8f887b"))
	draw_rect(Rect2(c - Vector2(h - 12, h - 12), Vector2(h - 12, h - 12) * 2), Color("#7c7569"))
	draw_rect(Rect2(c - Vector2(h - 13.5, h - 13.5), Vector2(h - 13.5, h - 13.5) * 2), Color("#a39b8c"))
	for s in [-1, 1]:                                   # where so many have stood
		draw_circle(c + Vector2(s * 9, 0), 9, Color("#8d8577"))
		draw_circle(c + Vector2(s * 9, 6), 7, Color("#8d8577"))
	if not Proving.working(): return
	var n: int = 0 if W.practice else Proving.round_().n
	for k in n:
		var p := c + Vector2((k - (n - 1) / 2.0) * 13, h - 6.5)
		var lit: bool = k < W.n
		draw_circle(p, 5, INK)
		draw_circle(p, 3.6, Color("#ffe27a") if lit else Color("#5a4a2c"))
		if lit: for q in 3: draw_circle(p, 6 + q * 3, Color(1, .85, .4, .14))


## Where so many rams have passed: stone rubbed pale, and long scratches.
func _worn(c: Vector2, u: Vector2, n: Vector2, from: float, seed: int) -> void:
	for k in 3: draw_line(c + u * (from + k * 22), c + u * (-ProofData.HALF - 2), Color(.86, .83, .75, .07), 46 - k * 13)
	for k in 16:
		var a: float = from + 30 + Effects.hh(k * 7.3 + seed) * (-from - 150)
		var o := (Effects.hh(k * 3.1 + seed * 5) - .5) * 40
		draw_line(c + u * a + n * o, c + u * (a + 20 + Effects.hh(k * 1.7) * 60) + n * (o + (Effects.hh(k * 9.1) - .5) * 5), Color(.2, .19, .18, .3) if k % 3 else Color(.92, .89, .82, .28), 1.4)


## The chain that pulls it back: off the winch, round a pulley on the wall, and to the hook, which lies where it let go.
func _winding(i: int, W: Dictionary) -> void:
	var r: Dictionary = ProofData.RAMS[i]
	var p := Proving.sq(r.pulley)
	var h: Vector2 = Proving.slab() + Proving.way(i) * float(W.hook[i])
	if i == 0 and W.split > 0: h = p + Vector2(26, 0)
	var tight: bool = W.ram == i and W.ph in ["wind", "hold"] and Proving.working() and (W.ph == "hold" or W.t > HOOK)
	# it goes round the far side of the wheel, and leaves it along the ram's own line
	var out := Proving.way(i)
	var side := (Proving.sq(r.winch) - p).normalized()
	side = (side - out * side.dot(out)).normalized()
	var c: Vector2 = p + side * 10
	draw_circle(c + Vector2(4, 6), 13, Color(0, 0, 0, .28))
	Proving.chain(self, Proving.sq(r.winch), c - out * 10, tight)
	var pts := PackedVector2Array()
	for q in 9: pts.append(c + (-out * 10).slerp(-side * 10, q / 8.0))
	draw_polyline(pts, INK, 7)
	draw_polyline(pts, Color("#b9b5a9") if tight else Color("#85817a"), 3)
	if not tight: Proving.chain_shadow(self, p, h, 7.0)
	Proving.chain(self, p, h, tight, 0.0 if tight else 7.0)
	draw_circle(c, 9, INK)
	draw_circle(c, 7, Color("#5a5d68"))
	draw_arc(c, 4.6, 0, TAU, 20, Color("#8f93a0"), 1.6)
	for v in [-1, 1]:                                    # (two arms from the wall to its axle)
		draw_line(c - out * 13 + side * v * 5, c + side * v * 1.5, INK, 6)
		draw_line(c - out * 13 + side * v * 5, c + side * v * 1.5, Color("#6d717c"), 3)
	draw_circle(c, 3.6, INK)
	draw_circle(c, 2, Color("#b9bdc9"))
	# the hook: loose, it lies on the floor, close over its shadow; holding the ram, it hangs
	draw_arc(h + (Vector2(5, 8) if tight else Vector2(2.5, 3.5)), 5.5, Proving.way(i).angle() + .7, Proving.way(i).angle() + TAU - .7, 14, Color(0, 0, 0, .3 if tight else .42), 5.5)
	draw_arc(h, 5.5, Proving.way(i).angle() + .7, Proving.way(i).angle() + TAU - .7, 14, INK, 5)
	draw_arc(h, 5.5, Proving.way(i).angle() + .7, Proving.way(i).angle() + TAU - .7, 14, Color("#a9adb8"), 2.4)


## The shadow of a slack one, close under it.
static func chain_shadow(ci: CanvasItem, a: Vector2, b: Vector2, sway: float) -> void:
	var d := a.distance_to(b)
	if d < 5: return
	var side := (b - a).normalized().orthogonal()
	var pts := PackedVector2Array()
	for k in 25: pts.append(a.lerp(b, k / 24.0) + side * sin(k / 24.0 * d / 16.0) * sway * sin(k / 24.0 * PI) + Vector2(2.5, 3.5))
	ci.draw_polyline(pts, Color(0, 0, 0, .28), 6)


## Links, one flat and the next on edge. sway: how far a slack one wanders on the floor.
static func chain(ci: CanvasItem, a: Vector2, b: Vector2, light := true, sway := 0.0) -> void:
	var d := a.distance_to(b)
	if d < 5: return
	var n := maxi(1, roundi(d / 7.5))
	var side := (b - a).normalized().orthogonal()
	var at := func(f: float) -> Vector2: return a.lerp(b, f) + side * sin(f * d / 16.0) * sway * sin(f * PI)
	var c := Color("#b9b5a9") if light else Color("#85817a")
	for pass_ in 2:                                     # (those on edge first, then the flat ones over their ends)
		for k in n:
			if (k + pass_) % 2 == 0: continue
			var p: Vector2 = at.call(float(k) / n)
			var q: Vector2 = at.call(float(k + 1) / n)
			var u := (q - p).normalized()
			if pass_ == 0:
				ci.draw_line(p - u * 1.5, q + u * 1.5, INK, 5.2)
				ci.draw_line(p - u, q + u, c.darkened(.25), 2.4)
			else:
				var v := u.orthogonal() * 3.1
				var ring := PackedVector2Array([p - u * 2 + v * .5, p + v, q + v, q + u * 2 + v * .5, q + u * 2 - v * .5, q - v, p - v, p - u * 2 - v * .5])
				ring.append(ring[0])
				ci.draw_polyline(ring, INK, 4.2)
				ci.draw_polyline(ring, c, 1.7)


## A long iron arm in a slot, on a plank bolted to the floor.
func _lever() -> void:
	var p := Proving.sq(LEVER)
	var pull: bool = Proving.w.ph in ["go", "feint"]
	draw_rect(Rect2(p + Vector2(-19, -25) + Vector2(3, 5), Vector2(38, 52)), Color(0, 0, 0, .25))
	draw_rect(Rect2(p - Vector2(19, 26), Vector2(38, 52)), INK)
	for k in 3: draw_rect(Rect2(p + Vector2(-17 + k * 11.6, -24), Vector2(10.8, 48)), Color("#6b4a2c").lightened((k % 2) * .06))
	draw_rect(Rect2(p - Vector2(5, 17), Vector2(10, 34)), INK)
	for q in [[-13, -20], [13, -20], [-13, 20], [13, 20]]: draw_circle(p + Vector2(q[0], q[1]), 2.4, Color("#a9adb8"))
	var foot := p + Vector2(0, 2 if pull else -2)
	var e := p + Vector2(0, 32 if pull else -32)
	draw_line(foot + Vector2(5, 6), e + Vector2(9, 11), Color(0, 0, 0, .3), 7)
	draw_line(foot, e, INK, 9)
	draw_line(foot, e, Color("#9a9ca8"), 5)
	draw_circle(e, 7.5, INK)
	draw_circle(e, 5.6, Color("#b23a2c"))
	draw_circle(e + Vector2(-1.6, -1.8), 1.8, Color("#e98a78"))


## Which side of a ram's own axis the light falls on: always from above and to the left, whichever way it hangs.
static func lit(i: int) -> int: return -1 if i == 0 else 1


## A ram from above, measured from the front of its head: a round trunk bound with iron, and plates for its weight. It hangs:
## its shadow lies well away from it.
func _ram(i: int, r: Dictionary, u: float, weight: String, lower: float) -> void:
	var way := Proving.way(i)
	var head := Proving.slab() + way * u
	var L: float = r.long
	var hw: float = r.wide / 2
	var s := Proving.lit(i)
	var up := 1.0 - lower                               # (still being let down from the rafters)
	draw_set_transform(head + Vector2(13, 21) * (1 + up * 3), way.angle(), Vector2.ONE)
	draw_rect(Rect2(-L + 4, -hw * .92, L - 8, hw * 1.84), Color(0, 0, 0, .3 * lower))
	draw_set_transform(head, way.angle(), Vector2.ONE * (1 + up * .25))
	draw_arc(Vector2(-L - 3, 0), 5, 0, TAU, 14, INK, 5)          # (the ring the hook takes)
	draw_arc(Vector2(-L - 3, 0), 5, 0, TAU, 14, Color("#a9adb8"), 2.2)
	Proving.trunk(self, L, hw, weight == "grand", s)
	var plates: int = {"light": 0, "even": 1, "heavy": 3, "grand": 0}[weight]
	for k in plates:
		var q := Rect2(-L * .62 + k * 6 - 20, -hw * .66 + k * 3, 42 - k * 4, hw * 1.32 - k * 6)
		draw_rect(q.grow(2), INK)
		draw_rect(q, Color("#5c606c").lightened(k * .14))
		draw_rect(Rect2(q.position + Vector2(0, 0.0 if s < 0 else q.size.y - 3), Vector2(q.size.x, 3)), Color("#8f93a0").lightened(k * .1))
		if k == plates - 1:
			for v in [Vector2(4, 4), Vector2(q.size.x - 4, 4), Vector2(4, q.size.y - 4), q.size - Vector2(4, 4)]: draw_circle(q.position + v, 1.9, Color("#b9bdc9"))
	Proving.iron(self, hw, "", weight == "grand", 0.0, s)
	draw_set_transform(Vector2.ZERO)


## Oak in the round: lit along one side and dark along the other, with its grain, and hoops of dark iron.
static func trunk(ci: CanvasItem, L: float, hw: float, old := false, s := -1) -> void:
	var front := -hw * .8
	var out := PackedVector2Array([Vector2(-L + 3, -hw), Vector2(front, -hw), Vector2(front, hw), Vector2(-L + 3, hw), Vector2(-L, hw * .7), Vector2(-L, -hw * .7)])
	var base := Color("#66452b") if old else Color("#80562f")
	ci.draw_colored_polygon(out, base)
	for k in 9:                                         # its roundness
		var v := (k + .5) / 9 * 2 - 1
		var shade := cos((v - s * .35) * 1.25)
		var c := base.lightened((shade - .8) * .75) if shade > .8 else base.darkened((.8 - shade) * .7)
		ci.draw_rect(Rect2(-L + (3 if absf(v) > .7 else 0), -hw + k * hw * 2 / 9, L - hw * .8 - (3 if absf(v) > .7 else 0), hw * 2 / 9 + .6), c)
	for k in 9:                                         # its grain
		var y := (Effects.hh(k * 3.3 + L) * 2 - 1) * hw * .85
		var x := -L + 6 + Effects.hh(k * 5.9) * L * .6
		var pts := PackedVector2Array()
		for q in 5: pts.append(Vector2(minf(front - 2, x + q * L * .085), y + sin(q * 1.4 + k) * 1.3))
		ci.draw_polyline(pts, base.darkened(.38), 1.3, true)
	out.append(out[0])
	ci.draw_polyline(out, INK, 3, true)
	for t in ([.9, .68, .46, .24] if old else [.88, .56, .26]):
		ci.draw_rect(Rect2(-L * t - 6, -hw - 3.5, 12, hw * 2 + 7), INK)
		ci.draw_rect(Rect2(-L * t - 4, -hw - 1.5, 8, hw * 2 + 3), Color("#3f434e"))
		ci.draw_line(Vector2(-L * t, s * (hw * .15)), Vector2(-L * t, s * (hw * .8)), Color("#7d8290"), 4)


## The front of a head, as it is now: whole, or as a shield of el left it.
static func _front(hw: float, el: String) -> PackedVector2Array:
	var edge := PackedVector2Array()
	if el == "": edge = PackedVector2Array([Vector2(0, -hw * .62), Vector2(0, hw * .62)])
	elif el == "steel":                                  # (flattened, with a lip of iron squeezed out all along)
		for k in 13: edge.append(Vector2(-hw * (.52 - .1 * Effects.hh(k * 3.3)), lerpf(-hw * 1.22, hw * 1.22, k / 12.0)))
	else:
		for k in 15:
			var a := PI + lerpf(.88, -.88, k / 14.0)
			var rr := hw * 1.05 + (0.0 if el == "plant" else (Effects.hh(k * 4.7) - .5) * hw * (.22 if el == "earth" else .13))
			edge.append(Vector2(hw * .5, 0) + Vector2(cos(a), sin(a)) * rr)
	return edge


static func _outline(hw: float, edge: PackedVector2Array) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(-hw * 1.5, -hw * 1.2), Vector2(-hw * .56, -hw * 1.2)])
	pts.append_array(edge)
	pts.append_array(PackedVector2Array([Vector2(-hw * .56, hw * 1.2), Vector2(-hw * 1.5, hw * 1.2)]))
	return pts


## Its shadow, the shape it has now. off: where it falls, in its own axes.
static func iron_shadow(ci: CanvasItem, hw: float, el: String, off: Vector2) -> void:
	var pts := _outline(hw, _front(hw, el))
	for k in pts.size(): pts[k] += off
	ci.draw_colored_polygon(pts, Color(0, 0, 0, .32))


## Its iron head. Once a shield has stopped it (el), the front is bitten away, and what the shield was made of is still there.
static func iron(ci: CanvasItem, hw: float, el := "", old := false, t := 0.0, s := -1) -> void:
	var edge := _front(hw, el)
	var pts := _outline(hw, edge)
	var base := Color("#646873") if old else Color("#7f8490")
	ci.draw_colored_polygon(pts, base)
	ci.draw_rect(Rect2(-hw * 1.44, s * hw * 1.14 - (0.0 if s < 0 else hw * .3), hw * .92, hw * .3), base.lightened(.3))
	ci.draw_rect(Rect2(-hw * 1.44, -s * hw * 1.14 - (0.0 if s > 0 else hw * .3), hw * .92, hw * .3), base.darkened(.22))
	# the collar that holds it to the trunk, with its rivets
	ci.draw_rect(Rect2(-hw * 1.5, -hw * 1.2, hw * .32, hw * 2.4), base.darkened(.32))
	ci.draw_line(Vector2(-hw * 1.18, -hw * 1.2), Vector2(-hw * 1.18, hw * 1.2), INK, 1.8)
	for k in 4: ci.draw_circle(Vector2(-hw * 1.34, (k - 1.5) * hw * .58), hw * .075 + .8, base.lightened(.45))
	if el != "": _mark(ci, hw, el, edge, t)
	else: ci.draw_line(Vector2(-hw * .1, -hw * .58), Vector2(-hw * .1, hw * .58), base.lightened(.35), 2.4)
	pts.append(pts[0])
	ci.draw_polyline(pts, INK, 3, true)
	if el in ["earth", "plant"]: _mark(ci, hw, el, edge, t, true)


## What each shield left in the bite: stone driven into the iron, a clean polished cut, iron eaten to grains, ice in the cracks,
## or shoots. over: what stands out of it.
static func _mark(ci: CanvasItem, hw: float, el: String, edge: PackedVector2Array, t: float, over := false) -> void:
	var c := Color(MagicData.ELEMENTS[el].c)
	var n := edge.size()
	var into := func(k: int, d: float) -> Vector2:      # a point so deep behind the edge
		var p := edge[clampi(k, 0, n - 1)]
		return p + (p - Vector2(hw * .5, 0)).normalized() * d
	match el:
		"earth":
			if not over:
				for k in [2, 5, 9, 12]: ci.draw_polyline(PackedVector2Array([into.call(k, 0.0), into.call(k, hw * .3) + Vector2(0, 3), into.call(k, hw * .52)]), INK, 1.8, true)
			else:
				for k in [1, 3, 6, 8, 11, 13]:
					var p: Vector2 = into.call(k, hw * (.02 + .12 * Effects.hh(k)))
					var stone := PackedVector2Array()
					for q in 6: stone.append(p + Vector2.from_angle(q * TAU / 6 + k) * hw * (.1 + .13 * Effects.hh(k * 5.7) + .07 * Effects.hh(q * 2.1 + k)))
					ci.draw_colored_polygon(stone, c.darkened(.1 + .2 * Effects.hh(k * 1.9)))
					stone.append(stone[0])
					ci.draw_polyline(stone, INK, 1.7, true)
		"steel":
			var x0 := -hw * .98
			ci.draw_rect(Rect2(x0, -hw * 1.17, hw * .46, hw * 2.34), c.lightened(.25))
			for k in 3:                                     # (polished by the blow, deepest in the middle)
				var lens := PackedVector2Array()
				for q in 16: lens.append(Vector2(x0 + hw * .23, hw * .1) + Vector2.from_angle(q * TAU / 16) * Vector2(hw * (.19 - k * .055), hw * (.95 - k * .27)))
				ci.draw_colored_polygon(lens, [c.darkened(.12), c.lightened(.3), Color("#ffffff")][k])
			ci.draw_line(Vector2(x0, -hw * 1.17), Vector2(x0, hw * 1.17), INK, 1.8)
		"sand":
			for k in 150:
				var d := pow(Effects.hh(k * 2.7), 2.2) * hw * .66 + 1.5
				var p: Vector2 = (into.call(int(Effects.hh(k * 7.7) * n), d) as Vector2) + Vector2(0, (Effects.hh(k * 5.1) - .5) * hw * .2)
				if p.x < -hw * 1.1 or absf(p.y) > hw * 1.08: continue
				ci.draw_circle(p, .7 + hw * .022 * Effects.hh(k * 1.3), c.lightened(.15 * Effects.hh(k * 4.1)) if k % 4 else Color(INK, .7))
		"frost":
			for k in n - 1: ci.draw_colored_polygon(PackedVector2Array([into.call(k, 0.0), into.call(k + 1, 0.0), into.call(k + 1, hw * .16), into.call(k, hw * (.2 + .3 * Effects.hh(k * 3.7)))]), c.lightened(.25 * Effects.hh(k)))
			for k in [1, 4, 7, 10, 13]:
				var a: Vector2 = into.call(k, hw * .2)
				var b: Vector2 = into.call(k, hw * .5) + Vector2(0, (Effects.hh(k) - .5) * 9)
				var e := b + Vector2(-hw * .16, (Effects.hh(k * 3) - .5) * hw * .4)
				for v in [b, e]: if absf(v.y) > hw * 1.02: b = a + (b - a) * .3
				e.y = clampf(e.y, -hw * 1.02, hw * 1.02)
				ci.draw_colored_polygon(PackedVector2Array([a - Vector2(0, 2.4), b, a + Vector2(0, 2.4)]), c.lightened(.45))
				ci.draw_line(b, e, c.lightened(.3), 1.2, true)
		"plant":
			if not over: return
			for k in [1, 4, 7, 10, 13]:
				var a: Vector2 = into.call(k, -1.0)
				var u: Vector2 = (into.call(k, 10.0) - a).normalized().rotated(sin(t * 1.3 + k) * .08)
				var long: float = hw * (.42 + .3 * Effects.hh(k * 2.3))
				ci.draw_line(a, a + u * long, INK, 4.2, true)
				ci.draw_line(a, a + u * long, c.darkened(.3), 2, true)
				for q in 3:
					var p := a + u * long * (.4 + q * .3)
					var v := u.rotated((1.0 if q % 2 else -1.0) * (1.0 if q < 2 else .1))
					var leaf := PackedVector2Array([p, p + v.rotated(.5) * hw * .17, p + v * hw * .32, p + v.rotated(-.5) * hw * .17])
					ci.draw_colored_polygon(leaf, c.lightened(.12 * (q % 2)))
					leaf.append(leaf[0])
					ci.draw_polyline(leaf, INK, 1.4, true)


## What is left of the Grandmother: two uneven halves, pale inside where they tore, and her hoops burst.
func _broken(W: Dictionary) -> void:
	var c := Proving.slab() + Vector2(ProofData.REST + 44, 0)
	var k := smoothstep(0, 1, W.split)
	var hw: float = ProofData.GRAND.wide / 2
	for s in [-1, 1]:
		var L: float = ProofData.GRAND.long * (.88 if s < 0 else .76)
		var turn: float = (-.2 if s < 0 else .09) * k
		var at: Vector2 = c + (Vector2(-18, -25) if s < 0 else Vector2(8, 13)) * k
		draw_set_transform(at + Vector2(4, 7), turn, Vector2.ONE)
		draw_rect(Rect2(-L, 0 if s > 0 else -hw, L - 20, hw), Color(0, 0, 0, .3))
		draw_set_transform(at, turn, Vector2.ONE)
		var torn := PackedVector2Array()
		var x := -14.0                                      # (it tears along the grain: long slivers, and short steps back)
		var q0 := 0
		while x > -L:
			torn.append(Vector2(x, s * hw * (.36 - .2 * Effects.hh(q0 * 2.3 + s))))
			x = maxf(-L, x - 7 - 26 * Effects.hh(q0 * 5.3 + s * 2))
			torn.append(Vector2(x, s * hw * (-.16 + .3 * Effects.hh(q0 * 3.7 + s))))
			x -= 1.5
			q0 += 1
		draw_colored_polygon(PackedVector2Array([Vector2(-L, s * hw * .5), Vector2(-L, s * hw), Vector2(-14, s * hw), Vector2(-14, s * hw * .5)]), Color("#66452b") if s > 0 else Color("#7d5838"))
		for q in torn.size() - 1:                           # pale inside
			var a := torn[q]
			var b := torn[q + 1]
			draw_colored_polygon(PackedVector2Array([a, b, Vector2(b.x, s * hw * .56), Vector2(a.x, s * hw * .56)]), Color("#c99a62").darkened(.18 * Effects.hh(q * 2.9 + s)))
			if q % 2 == 0: draw_line(a.lerp(b, .15) + Vector2(0, s * 5), b + Vector2(0, s * 6), Color("#8a5f36"), 1.3, true)
		for q in 4: draw_line(Vector2(-L + 8 + q * 9, s * hw * (.66 + q * .08)), Vector2(-30 - q * 14, s * hw * (.66 + q * .08)), Color("#452e1a"), 1.4)
		var line := PackedVector2Array([Vector2(-L, s * hw * .5), Vector2(-L, s * hw), Vector2(-14, s * hw)])
		line.append_array(torn)
		line.append(line[0])
		draw_polyline(line, INK, 2.8, true)
	# her hoops, sprung open
	draw_set_transform(Vector2.ZERO)
	for q in [[-150, -4, .4], [-96, 6, 2.6], [-34, -8, 1.4]]:
		var p: Vector2 = c + Vector2(q[0], q[1]) * k
		for w2 in [[INK, 8.0], [Color("#4b4f5b"), 4.6]]: draw_arc(p, 15, q[2], q[2] + 3.6, 16, w2[0], w2[1], true)
	draw_set_transform(Vector2.ZERO)
	if Proving.state() == "ready":                      # the head, still where it stopped
		draw_set_transform(Proving.slab() + Vector2(-60 - 6 * k, 6), .16 * k, Vector2.ONE)
		Proving.iron_shadow(self, hw, Proving._d().el, Vector2(5, 8))
		for q in 9:                                         # (the wood it tore out with it)
			var y := (q - 4) * hw * .24
			var far := hw * (.2 + .45 * Effects.hh(q * 3.9))
			var sliver := PackedVector2Array([Vector2(-hw * 1.46, y - hw * .13), Vector2(-hw * 1.5 - far, y + (Effects.hh(q) - .5) * 5), Vector2(-hw * 1.46, y + hw * .13)])
			draw_colored_polygon(sliver, Color("#c99a62").darkened(.2 * Effects.hh(q * 1.3)))
			draw_polyline(sliver, INK, 1.8, true)
		Proving.iron(self, hw, Proving._d().el, true, Run.time)
		draw_set_transform(Vector2.ZERO)


## The beams they hang from, on their posts, and the chains that lean as they swing: over your head. And the straw you lie in.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if Proving.w.is_empty() or get_parent().is_queued_for_deletion(): return
		var W := Proving.w
		_heap(W)
		for i in 2:
			var gone: bool = i == 0 and W.split > 0
			var r := Proving.ram(i)
			var way := Proving.way(i)
			var n := way.orthogonal()
			var hw: float = r.wide / 2
			for d in ProofData.RAMS[i].beams:
				var at: Vector2 = Proving.slab() + way * (ProofData.REST - d)
				for s in [-1, 1]:
					var a: Vector2 = at + n * s * (Proving.BEAM - 14)
					if gone:                                # what is left of her chains
						Proving.chain(self, a, a + (n * -s * 9 + way * 7 * s) * (1.6 if d < 60 else 1.0))
						continue
					var b: Vector2 = Proving.slab() + way * (float(W.u[i]) - d) + n * s * (hw - 1)
					for q in [-13, 13]:                     # (a sling of two chains from each ring, each to its own eye in the wood)
						Proving.chain(self, a, b + way * q)
						draw_circle(b + way * q, 5, Proving.INK)
						draw_circle(b + way * q, 3.4, Color("#8f93a0"))
						draw_circle(b + way * q, 1.3, Proving.INK)
			for d in ProofData.RAMS[i].beams:
				var at: Vector2 = Proving.slab() + way * (ProofData.REST - d)
				var e := n * (Proving.BEAM + 15)
				var under: float = ProofData.REST - d + 9
				if not gone and under < W.u[i] - 4 and under > float(W.u[i]) - r.long + 4:
					var sh: Vector2 = Proving.slab() + way * under
					draw_line(sh - n * hw, sh + n * hw, Color(0, 0, 0, .3), 10)
				for s in [-1, 1]:
					var p: Vector2 = at + n * s * Proving.BEAM    # the post it rests on
					draw_rect(Rect2(p - Vector2(7, 6), Vector2(27, 30)), Color(0, 0, 0, .26))
					draw_rect(Rect2(p - Vector2(12, 12), Vector2(24, 24)), Proving.INK)
					draw_rect(Rect2(p - Vector2(9.6, 9.6), Vector2(19.2, 19.2)), Color("#6d4c2f"))
				draw_line(at - e + Vector2(14, 24), at + e + Vector2(14, 24), Color(0, 0, 0, .16), 10)
				draw_line(at - e, at + e, Proving.INK, 13)
				draw_line(at - e, at + e, Color("#5b4028"), 9)
				var l := way * (2.6 if i == 0 else 2.6)
				draw_line(at - e - l, at + e - l, Color("#7d5a38"), 2.4)
				for s in [-1, 1]:
					var p: Vector2 = at + n * s * Proving.BEAM    # an iron strap where it crosses the post
					draw_line(p - way * 6, p + way * 6, Proving.INK, 9)
					draw_line(p - way * 5, p + way * 5, Color("#6d717c"), 5)
					var a: Vector2 = at + n * s * (Proving.BEAM - 14)     # and the ring its chain goes through
					draw_circle(a, 6.4, Proving.INK)
					draw_circle(a, 4.6, Color("#8f93a0"))
					draw_circle(a, 2, Proving.INK)

	## Straw over you, until you get up and shake it off.
	func _heap(W: Dictionary) -> void:
		if W.heap.is_empty(): return
		var up: bool = W.fly.is_empty() and Run.P.stun <= 0
		if up: W.heap.t += get_process_delta_time()
		if W.heap.t > .7:
			W.heap = {}
			return
		var k: float = W.heap.t / .7
		for q in 58:
			var a := Effects.hh(q * 3.9) * TAU
			var far := pow(Effects.hh(q * 1.7), .3) * 31 * (1 + k * 1.2)
			var p: Vector2 = W.heap.p + Vector2.from_angle(a) * far
			var u := Vector2.from_angle(Effects.hh(q * 8.3) * TAU) * (6 + 7 * Effects.hh(q * 2.2))
			draw_line(p - u, p + u, Color(Color("#8a6a1e"), 1 - k), 3)
			draw_line(p - u, p + u, Color(Color("#ecc95a").darkened(.2 * Effects.hh(q)), 1 - k), 1.8)


## By the gate, on the avenue: the Grandmother's head on a block of stone, with your mark.
class Trophy extends Node2D:
	## Beside the gate, against the same wall (the gate's exit says where, and which way it looks).
	static func at() -> Vector2:
		for ex in WorldData.ZONES.workshops.exits: if ex.to == "proof": return Portals.middle(ex) + (Vector2(-2.9, .82) * ProofData.T).rotated(deg_to_rad(ex.turn))
		return Vector2.ZERO
	func _process(_dt: float) -> void: if Proving._d().el == "plant": queue_redraw()

	func _draw() -> void:
		var c := Trophy.at()
		draw_circle(c + Vector2(11, 15), 43, Color(0, 0, 0, .34))
		draw_circle(c, 43, Proving.INK)
		draw_circle(c, 40.4, Color("#b5a88f"))
		draw_arc(c, 36.5, 0, TAU, 48, Color("#8d8068"), 1.6, true)
		for k in 8: draw_line(c + Vector2.from_angle(k * TAU / 8 + .2) * 36.5, c + Vector2.from_angle(k * TAU / 8 + .2) * 40, Color("#8d8068"), 1.6)
		# a brass plate at its foot, with the stamp
		draw_set_transform(c + Vector2(0, 34), 0, Vector2.ONE)
		draw_rect(Rect2(-14, -5, 28, 10), Proving.INK)
		draw_rect(Rect2(-12.4, -3.4, 24.8, 6.8), Color("#d9a83a"))
		for k in 3: draw_line(Vector2(-8 + k * 6, 0), Vector2(-4 + k * 6, 0), Color("#6e4f16"), 1.6)
		draw_set_transform(c + Vector2(19, -7), -.24, Vector2.ONE)
		Proving.iron_shadow(self, 24, Proving._d().el, Vector2(4, 6))
		Proving.iron(self, 24, Proving._d().el, true, Run.time)
		draw_set_transform(Vector2.ZERO)

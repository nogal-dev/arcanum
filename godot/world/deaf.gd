class_name Deaf
## The Deaf One (v0.171, docs/aventureros.md), on the high step of Greystone Quarry, with Brida and Gorm: what takes you up to rank C.
## Places and numbers in DeafData, words in DeafWords, drawing in DeafArt. It is one of the Hunts: its state is in Hunts.w.
##
## Under the rock nothing touches her, and she goes to whatever touches the ground: steps, spells that land, stones. Still, you aren't there.
## She bites where she felt you (a red ring), and is out for a moment; with a stone between her teeth, for a good while.
## At two thirds of her life she blows gravel three times: nothing gets past Brida, who also takes a spell of yours on her shield and gives it
## back from close to. At one third she shuts her plates: you crack them (cold at once) and Gorm breaks them. At the end she can't go down.
##
## w.state: "meet" / "under" / "warn" / "out" / "stuck" / "held" / "dive" / "cover" / "charge" / "coil" / "split" / "down" / "spent" / "leave".

static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * DeafData.T
static func T(s: String) -> String: return TranslationServer.translate(s)
static func on() -> bool: return Hunts.on() and Hunts.w.id == "deaf" and Hunts.w.has("state")
static func w() -> Dictionary: return Hunts.w
static func busy() -> bool: return on() and Hunts.w.state != "meet" and Hunts.end("deaf") == ""
static func leads(m: Mate) -> bool: return on() and Hunts.w.with.values().any(func(x): return is_same(x, m))
static func beast() -> Enemy: return Hunts.beast() if on() else null
## What you have hired stays out of it.
static func keeps() -> bool: return on() and Hunts.end("deaf") == "" and Run.P.position.distance_to(sq(DeafData.MIDDLE)) < DeafData.APART
static func empties(zone_id: String, p: Vector2) -> bool: return zone_id == "quarry" and DeafData.EMPTY.has_point(p / DeafData.T) and Adventurers.active("deaf")
static func in_arena(p: Vector2) -> bool: return DeafData.ARENA.has_point(p / DeafData.T) and absf(Heights.level(Run.zone, p) - Hunts.w.level) < .3


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	if OpenDoor.on() and OpenDoor.night() or Quarry.marching() or Colossus.together(): return Hunts.clear()
	var W := Hunts.w
	W.merge({"state": "meet", "s": 0.0, "level": Heights.level(zone, sq(DeafData.MIDDLE)), "with": {}, "heard": {}, "step": 0.0, "idle": 0.0, "part": 0, "path": PackedVector2Array(), "a": 0.0, "b": 0.0,
		"slabs": [], "holes": [], "stones": [], "hand": false, "stick": Vector2.ZERO, "fly": {}, "bite": Vector2.ZERO, "took": -1, "lunged": false, "plant": Vector2.ZERO, "breath": 0, "gravel": [], "spell": "", "crack": 0.0,
		"broken": false, "moved": -9.0, "spike": 0.0, "hail": 0, "hints": 0.0, "knock": 0.0, "home": sq(DeafData.MIDDLE), "way": 0.0, "dug": 0.0, "at": sq(HuntData.HUNTS.deaf.lair)}, true)
	for q in DeafData.STONES: W.stones.append({"p": Adventurers._free(sq(q), DeafData.STONE_R), "n": W.stones.size()})
	for id in DeafData.MEET:
		var m := Mate.make(id, Adventurers._free(sq(DeafData.MEET[id]), 14), load("res://assets/people/town/%s.png" % id), Rules.zone_levels(zone.id)[1])
		m.hire = id
		m.brave = 2
		m.max *= 2.6
		m.hp = m.max
		m.frail = DeafData.FRAIL
		m.clumsy = .15
		m.look = PI / 2
		Mates.add(world, m)
		W.with[id] = m
	Hunts._view(zone)


static func _go() -> void:
	var W := Hunts.w
	W.state = "under"
	W.s = 0.0
	W.idle = 0.0
	var e := Enemy.make("deaf", W.at, int(Rules.zone_levels("quarry")[0]) + int(HuntData.HUNTS.deaf.lv), "elite")
	e.sunk = true
	W.world.add_creature(e)
	W.e = e
	e.aggro = true


static func _to(state: String) -> void:
	Hunts.w.state = state
	Hunts.w.s = 0.0


# ---------------------------------------------------------------- what she feels

## Something has touched the ground at p, to be noticed from that far.
static func shake(p: Vector2, r: float) -> void:
	if beast() == null or not in_arena(p): return
	var W := Hunts.w
	var k: float = r - p.distance_to(W.e.position)
	if k <= 0: return
	W.slabs.append({"p": p, "a": -1.0, "t": .5, "r": clampf(r / 20, 12, 60)})
	if not W.heard.is_empty() and W.heard.k > k: return
	W.heard = {"p": p, "k": k, "t": Run.time}


static func lands(p: Vector2, el: String) -> void:
	if not busy(): return
	if el != "": _on_shield(p, el)
	if p != Run.P.position: shake(p, DeafData.LOUD if el in SightData.LOUD_ONES else DeafData.SOFT)
static func cast(el: String) -> void:
	if not busy() or not Hunts.w.state in ["cover", "charge"]: return
	# (what isn't an orb that flies: if you are aiming through her, it goes into the shield)
	var b: Mate = Hunts.w.with.brida
	var P := Run.P
	if b.position.distance_to(P.position) < 330 and Run.on_segment(b.x, b.y, P.x, P.y, P.x + (P.aim - P.position).normalized().x * 340, P.y + (P.aim - P.position).normalized().y * 340, 26) >= 0: _load(el)
static func _on_shield(p: Vector2, el: String) -> void:
	if not Hunts.w.state in ["cover", "charge"]: return
	if p.distance_to(Hunts.w.with.brida.position) < 60 and p != Run.P.position: _load(el)
	elif p == Run.P.position: cast(el)
static func _load(el: String) -> void:
	var W := Hunts.w
	if W.spell != "" or el == "": return
	W.spell = el
	var b: Mate = W.with.brida
	Run.txt(b.x, b.y - 52, T(DeafWords.LOADED), Color(MagicData.ELEMENTS[el].c), true, 1.8)
	Run.ring(b.x, b.y, 40, Color(MagicData.ELEMENTS[el].c), .4)
	Sound.play("block", b.position, 0, 1.2)


static func _feel(dt: float) -> void:
	var W := Hunts.w
	var P := Run.P
	if not W.heard.is_empty():
		W.heard.k -= DeafData.FADES * dt
		if Run.time - W.heard.t > DeafData.FORGETS:
			W.heard = {}
			if in_arena(P.position) and P.position.distance_to(W.e.position) < 260: Run.txt(P.x, P.y - 44, T(DeafWords.LOST), Color("#cfe6d8"), false, 1.2)
	var v := P.velocity.length()
	if P.hp <= 0 or v < 24:
		W.step = 0.0
		return
	W.moved = Run.time
	W.step -= dt
	if W.step > 0: return
	W.step = DeafData.STEP
	shake(P.position, DeafData.DASH if v > 420 else DeafData.RUN if P.running else DeafData.WALK)


# ---------------------------------------------------------------- her blows, and yours

static func takes() -> float:
	var W := Hunts.w
	var k: float = DeafData.TAKES.stuck if W.state in ["stuck", "held"] else DeafData.TAKES.down if W.state == "down" else DeafData.TAKES.coil if W.state in ["coil", "split"] else DeafData.TAKES.out
	return k * (DeafData.BROKEN if W.broken else 1.0)


## None of the three parts can be skipped, however hard you hit (Combat.deal).
static func spared(t: Body) -> void:
	if not on() or not is_same(t, Hunts.w.get("e")): return
	var W := Hunts.w
	if W.state == "leave" or W.state == "spent" and W.s > 1.2: return
	var floor_: float = maxf(1.0, t.max * (DeafData.PARTS[mini(W.part, 2)] if W.state != "spent" else .02))
	if t.hp < floor_: t.hp = floor_


static func struck(el: String) -> void:
	var W := Hunts.w
	W.idle = 0.0
	if W.state != "coil": return
	var was: float = W.crack
	W.crack = minf(1, W.crack + DeafData.CRACKS.get(el, DeafData.CRACK))
	Sound.play("hit_steel" if W.crack < 1 else "hit_frost", W.e.position, -2, .7 + W.crack * .6)
	if W.crack >= 1 and was < 1: Run.txt(W.e.x, W.e.y - 60, T(DeafWords.OPEN), Color("#ffe0a0"), true, 1.6)
	elif int(W.crack * 3) > int(was * 3): Run.txt(W.e.x, W.e.y - 60, T(DeafWords.OPENS), Color("#d8d0c0"))


static func _tele(kind: String, p: Vector2, to: Vector2, r: float, secs: float, dmg: float, form: String, body := true) -> void:
	var W := Hunts.w
	var t := {"kind": kind, "x": p.x, "y": p.y, "x2": to.x, "y2": to.y, "r": r if kind == "ring" else 0.0, "w": r if kind == "line" else 0.0, "t": secs, "total": secs, "el": "", "form": form, "who": "deaf", "dmg": W.e.dmg * dmg}
	if body: t.body = true
	Run.TE.append(t)


# ---------------------------------------------------------------- how she moves

## Her body is a stretch of the way she has gone: from `a` to `b` (her nose) along `path`.
static func _long(pts: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(1, pts.size()): s += pts[i - 1].distance_to(pts[i])
	return s
static func along(s: float) -> Vector2:
	var pts: PackedVector2Array = Hunts.w.path
	for i in range(1, pts.size()):
		var d := pts[i - 1].distance_to(pts[i])
		if s <= d: return pts[i - 1].lerp(pts[i], s / maxf(d, .001))
		s -= d
	return pts[-1] if not pts.is_empty() else Hunts.w.at


static func _ok(p: Vector2) -> bool: return in_arena(p) and not Run.zone.bad_step(p, 18)


## Where she would come up to bite at p: the way she was coming, or the nearest that is rock all along.
static func _rear(p: Vector2) -> Vector2:
	var W := Hunts.w
	for k in 12:
		var a: float = W.way + PI + (1 if k % 2 == 0 else -1) * ceilf(k / 2.0) * PI / 6
		var q := p + Vector2.from_angle(a) * DeafData.REAR
		if in_arena(q) and in_arena(p.lerp(q, .5)): return q
	return p + Vector2.from_angle(W.way + PI) * 60


static func _surface(from: Vector2, to: Vector2) -> void:
	var W := Hunts.w
	W.path = PackedVector2Array([from, to])
	W.a = 0.0
	W.b = from.distance_to(to)
	W.e.sunk = false
	W.took = -1
	W.lunged = false
	_hole(from)


static func _hole(p: Vector2) -> void:
	Hunts.w.holes.append({"p": p, "t": 40.0, "n": int(Run.time * 7) % 50})
	OrbFX.burst("earth", p, 0, .9, 30)


static func think(e: Enemy, dt: float) -> bool:
	var W := Hunts.w
	e.kx = 0.0
	e.ky = 0.0
	e.aggro = not W.state in ["spent", "leave"]
	W.s += dt
	W.idle += dt
	var still := e.stun > 0 or e.frozen > 0
	match W.state:
		"under": _under(e, dt)
		"warn": if W.s >= DeafData.BITE_T: _bites(e)
		"out": _out(e, dt, still)
		"stuck", "held": if W.s >= (DeafData.STUCK if W.state == "stuck" else DeafData.HELD): _dives()
		"dive": _dive(e)
		"cover": _breathes(e)
		"charge": _charge()
		"coil": _coil(dt)
		"split": _split()
		"down": if W.s >= W.lies: _after_down()
		"leave": _leaves(e, dt)
	if not e.sunk and W.state != "coil" and W.state != "split":
		e.position = along(W.b)
		e.rotation_face = (along(W.b) - along(W.b - 20)).angle()
	return true


static func _under(e: Enemy, dt: float) -> void:
	var W := Hunts.w
	e.sunk = true
	# the next part of it, as soon as she is down
	if W.part == 0 and e.hp <= e.max * DeafData.PARTS[0] + 1: return _cover(e)
	if W.part == 1 and e.hp <= e.max * DeafData.PARTS[1] + 1: return _coils(e)
	var to: Vector2 = W.home + Vector2(cos(Run.time * .5) * 170, sin(Run.time * .37) * 380)
	var fast := DeafData.PROWL
	if not W.heard.is_empty():
		to = W.heard.p
		fast = DeafData.UNDER
	var d: Vector2 = to - e.position
	if W.s > .5 and not W.heard.is_empty() and d.length() < 20:
		W.bite = to
		W.state = "warn"
		W.s = 0.0
		W.idle = 0.0
		W.heard = {}
		_tele("ring", to, Vector2.ZERO, DeafData.BITE_R, DeafData.BITE_T, DeafData.BITE, "strike")
		Sound.play("hit_earth", to, -4, .5)
		return
	if d.length() > 2:
		var u := d.normalized()
		W.way = lerp_angle(W.way, u.angle(), 1 - exp(-dt * 9))
		e.position += u * minf(d.length(), fast * dt)
		W.dug += minf(d.length(), fast * dt)
		if W.dug > 15:
			W.dug = 0.0
			W.slabs.append({"p": e.position, "a": W.way, "t": 7.0, "n": int(e.position.x + e.position.y * 3)})
	if W.idle > DeafData.KNOCKS and W.with.gorm.standing(): _knock()


static func _knock() -> void:
	var W := Hunts.w
	var g: Mate = W.with.gorm
	W.idle = 0.0
	g.swing = .3
	g.say(DeafWords.KNOCK[randi() % DeafWords.KNOCK.size()], true)
	Sound.play("hit_steel", g.position, 0, .6)
	Run.ring(g.x, g.y, 60, Color("#d8c8a8"), .5)
	W.heard = {}
	shake(g.position, DeafData.MACE)


static func _bites(e: Enemy) -> void:
	var W := Hunts.w
	_surface(_rear(W.bite), W.bite)
	W.idle = 0.0
	Run.shake = maxf(Run.shake, .28)
	Sound.play("hit_earth", W.bite, 2, .8)
	OrbFX.burst("earth", W.bite, 0, 1.4, 60)
	for i in W.stones.size():
		if W.stones[i].p.distance_to(W.bite) > DeafData.IN_RING or W.stones[i].has("in"): continue
		W.took = i
		W.stones[i].p = W.bite
		Run.txt(W.bite.x, W.bite.y - 50, T(DeafWords.STUCK), Color("#ffe0a0"), true, 1.8)
		Sound.play("latch", W.bite, 2, .7)
		return _to("stuck")
	var g: Mate = W.with.gorm
	if g.standing() and g.position.distance_to(W.bite) < DeafData.BITE_R + 10:
		g.say(DeafWords.HELD, true)
		return _to("held")
	_to("out")


## Out, and with nothing in her mouth: she feels about for whoever moves.
static func _out(e: Enemy, dt: float, still: bool) -> void:
	var W := Hunts.w
	if still:
		W.s -= dt      # (dazed, she doesn't find the way down)
		return
	var P := Run.P
	if W.has("lunge"):
		var L: Dictionary = W.lunge
		L.t -= dt
		if L.t > 0: return
		W.b = minf(L.to, W.b + 1300 * dt)
		if W.b >= L.to: W.erase("lunge")
		return
	if not W.lunged and W.s > .7 and Run.time - W.moved < .3 and P.position.distance_to(e.position) < DeafData.NOTICES and in_arena(P.position):
		W.lunged = true
		var u := (P.position - e.position).normalized()
		var to := e.position
		for k in range(1, 11):
			var q := e.position + u * DeafData.LUNGE * k / 10
			if not in_arena(q): break
			to = q
		if to.distance_to(e.position) > 60:
			_tele("line", e.position, to, DeafData.LUNGE_W, DeafData.LUNGE_T, DeafData.LUNGE_DMG, "stab")
			W.path.append(to)
			W.lunge = {"t": DeafData.LUNGE_T, "to": _long(W.path)}
			W.s = minf(W.s, DeafData.OUT - 1.4)
			return
	if W.s >= DeafData.OUT: _dives()


static func _dives() -> void:
	var W := Hunts.w
	W.erase("lunge")
	if W.took >= 0:
		OrbFX.burst("earth", W.stones[W.took].p, 0, .7, 26)
		W.stones.remove_at(W.took)
		W.took = -1
	var head := along(W.b)
	_hole(head)
	W.a0 = W.a
	_to("dive")
	Sound.play("hit_earth", head, -3, .6)


static func _dive(e: Enemy) -> void:
	var W := Hunts.w
	W.a = lerpf(maxf(W.a0, W.b - DeafData.LONG), W.b, W.s / DeafData.DIVE)
	if W.s < DeafData.DIVE: return
	# (what she has broken coming up is one more stone to throw)
	if W.stones.size() < DeafData.STONES.size():
		var p := Adventurers._free(W.path[0] + Vector2(34, 16), DeafData.STONE_R)
		if _ok(p): W.stones.append({"p": p, "n": int(Run.time) % 9})
	e.sunk = true
	W.heard = {}
	_to("under")


# ---------------------------------------------------------------- Brida's

static func _cover(e: Enemy) -> void:
	var W := Hunts.w
	W.part = 1
	var to := (Run.P.position - e.position).normalized()
	# she comes up toward the middle, facing you
	var at: Vector2 = W.home.lerp(e.position, .3)
	if Run.P.position.distance_to(at) < 220: at = Run.P.position + (W.home - Run.P.position).normalized() * 330 if Run.P.position.distance_to(W.home) > 40 else W.home + Vector2(0, -300)
	at = _inside(at)
	to = (Run.P.position - at).normalized()
	_surface(_inside(at - to * DeafData.REAR), at)
	e.position = at
	W.face = to
	W.plant = at + to * DeafData.PLANT
	W.breath = 0
	W.spell = ""
	W.gravel = []
	_up("brida")
	W.with.brida.say(DeafWords.COVER, true)
	Run.txt(at.x, at.y - 60, T(DeafWords.COVER), Color("#ffd0a0"), true, 1.6)
	Sound.play("hit_earth", at, 2, .5)
	_to("cover")


static func _inside(p: Vector2) -> Vector2:
	var a := DeafData.ARENA.grow(-1.2)
	p = Vector2(clampf(p.x, a.position.x * DeafData.T, a.end.x * DeafData.T), clampf(p.y, a.position.y * DeafData.T, a.end.y * DeafData.T))
	return p if _ok(p) else Adventurers._free(p, 20)


static func _up(id: String) -> void:
	var m: Mate = Hunts.w.with[id]
	if m.mind == "down": m.mind = "stay"
	m.hp = maxf(m.hp, m.max * .5)


## Is p behind Brida, as her breath comes?
static func behind(p: Vector2) -> bool:
	var W := Hunts.w
	var b: Mate = W.with.brida
	var u: Vector2 = (b.position - W.e.position).normalized()
	var d: Vector2 = p - b.position
	return d.dot(u) > -14 and d.dot(u) < DeafData.BACK and absf(d.cross(u)) < DeafData.BEHIND


static func _breathes(e: Enemy) -> void:
	var W := Hunts.w
	if W.breath < DeafData.BREATHS and W.s >= DeafData.TAKE_COVER + W.breath * DeafData.EVERY:
		W.breath += 1
		W.gravel.append({"r": 20.0, "hit": false})
		Run.shake = maxf(Run.shake, .2)
		Sound.play("hit_sand", e.position, 4, .7)
	elif W.breath >= DeafData.BREATHS and W.s >= DeafData.TAKE_COVER + DeafData.BREATHS * DeafData.EVERY + .3:
		_to("charge")
		W.with.brida.say(DeafWords.GIVES if W.spell != "" else DeafWords.PLAIN, true)


static func _gravel(dt: float) -> void:
	var W := Hunts.w
	var e: Enemy = W.e
	var P := Run.P
	for g in W.gravel:
		g.r += 640 * dt
		var d := P.position.distance_to(e.position)
		if g.hit or d > g.r or d < g.r - 70 or d > DeafData.GRAVEL_R: continue
		g.hit = true
		if not in_arena(P.position): continue
		if behind(P.position):
			Combat.dodged("earth", "wave", false, "deaf")
			continue
		if Run.shield_faces(e.x, e.y):
			Combat.blocked("earth", "wave", "deaf", {"x": e.x, "y": e.y, "by": e, "dmg": e.dmg * DeafData.GRAVEL})
			continue
		Combat.hit_player(e.dmg * DeafData.GRAVEL, "earth", "wave", {"x": e.x, "y": e.y, "who": "deaf"})
	W.gravel = W.gravel.filter(func(g): return g.r < DeafData.GRAVEL_R + 80)


## She runs at her, shield first.
static func _charge() -> void:
	var W := Hunts.w
	var b: Mate = W.with.brida
	if b.position.distance_to(W.e.position) > 52 and W.s < 2.5: return
	var full: bool = W.spell != ""
	b.swing = .3
	Run.shake = .3
	if full:
		var c := Color(MagicData.ELEMENTS[W.spell].c)
		OrbFX.burst(W.spell, W.e.position, 0, 2.0, 90)
		Run.ring(W.e.x, W.e.y, 110, c, .5)
		Sound.play("hit_" + W.spell, W.e.position, 3)
		Combat.deal(W.e, W.e.max * .05, c, false)
	Sound.play("block", W.e.position, 3, .7)
	W.lies = DeafData.LOADED if full else DeafData.UNLOADED
	_to("down")


static func _after_down() -> void:
	if Hunts.w.e.hp <= Hunts.w.e.max * DeafData.PARTS[2] + 2 and Hunts.w.part >= 2: return _spent()
	if Hunts.w.path.size() < 2: _surface(_inside(Hunts.w.e.position + Vector2(0, -DeafData.REAR)), Hunts.w.e.position)
	_dives()


# ---------------------------------------------------------------- Gorm's

static func _coils(e: Enemy) -> void:
	var W := Hunts.w
	W.part = 2
	W.crack = 0.0
	W.spike = 1.2
	W.hints = 0.0
	e.position = _inside(W.home.lerp(e.position, .35))
	e.sunk = false
	W.path = PackedVector2Array()
	_up("gorm")
	OrbFX.burst("earth", e.position, 0, 1.8, 90)
	Run.txt(e.x, e.y - 66, T(DeafWords.COILS), Color("#d8d0c0"), true, 1.8)
	W.with.gorm.say(DeafWords.HINT, true)
	Sound.play("grille", e.position, 2, .7)
	_to("coil")


## Shut up, she still feels whoever moves: the rock comes up under them.
static func _coil(dt: float) -> void:
	var W := Hunts.w
	W.spike -= dt
	W.hints += dt
	var P := Run.P
	if W.spike <= 0 and Run.time - W.moved < .4 and in_arena(P.position):
		W.spike = DeafData.SPIKE_EVERY
		_tele("ring", P.position, Vector2.ZERO, DeafData.SPIKE_R, DeafData.SPIKE_T, DeafData.SPIKE, "strike", false)
	if W.hints > DeafData.HINT:
		W.hints = 0.0
		W.with.gorm.say(DeafWords.HINT, true)
	if W.e.frozen > 0: W.crack = 1.0
	if W.crack >= 1:
		_up("gorm")
		_to("split")


static func _split() -> void:
	var W := Hunts.w
	var g: Mate = W.with.gorm
	if g.position.distance_to(W.e.position) > 84 and W.s < 3: return
	g.swing = .3
	g.say(DeafWords.BREAKS, true)
	W.broken = true
	W.lies = DeafData.SPLIT
	Run.shake = .4
	Sound.play("hit_steel", W.e.position, 4, .5)
	for i in 10: W.holes.append({"p": W.e.position + Vector2.from_angle(i * 2.4) * (30 + 9 * i), "t": 60.0, "n": i, "bit": true})
	OrbFX.burst("earth", W.e.position, 0, 2.2, 110)
	_to("down")


# ---------------------------------------------------------------- the end

static func _spent() -> void:
	var W := Hunts.w
	W.erase("lunge")
	Run.TE = Run.TE.filter(func(t): return t.get("who", "") != "deaf")
	W.heard = {}
	if W.path.size() < 2: _surface(_inside(W.e.position + Vector2(-DeafData.REAR, 0)), W.e.position)
	Run.txt(W.e.x, W.e.y - 60, T(DeafWords.SPENT), Color("#ffe0a0"), true, 2.2)
	_to("spent")


static func kill() -> void:
	var W := Hunts.w
	if W.state != "spent": return
	W.s = 9.0
	W.with.gorm.swing = .3
	W.with.gorm.say(DeafWords.KILLED.gorm, true)
	Sound.play("hit_steel", W.e.position, 2, .6)
	Combat.deal(W.e, W.e.max, Color("#e8dcc0"), false)


static func leave_her() -> void:
	var W := Hunts.w
	if W.state != "spent": return
	W.with.brida.say(DeafWords.LEFT.brida, true)
	W.path = PackedVector2Array([along(W.b - DeafData.REAR), along(W.b), sq(DeafData.EAST)])
	W.a = 0.0
	W.b = W.path[0].distance_to(W.path[1])
	_to("leave")
	Karma.shift(DeafData.SPARED)
	Hunts._over("deaf", "alive")
	Run.toast(T(DeafWords.GOES), Color("#ffe9c8"))


static func _leaves(e: Enemy, dt: float) -> void:
	var W := Hunts.w
	var whole := _long(W.path)
	W.b += DeafData.AWAY * dt
	W.a = maxf(0, W.b - DeafData.LONG)
	if W.b > whole:
		if not W.has("gone"):
			W.gone = true
			_hole(W.path[-1])
			W.with.gorm.say(DeafWords.LEFT.gorm)
		if W.a >= whole - 4:
			Run.E.erase(e)
			e.queue_free()
			W.e = null


static func dead(e: Enemy) -> void:
	var W := Hunts.w
	W.corpse = {"path": W.path, "a": W.a, "b": W.b}
	W.with.brida.say(DeafWords.KILLED.brida)


# ---------------------------------------------------------------- Brida and Gorm

static func mind(m: Mate, dt: float, zone: Zone) -> void:
	var W := Hunts.w
	m.hp = minf(m.max, m.hp + m.max * .04 * dt)
	m.cd -= dt
	m.foe = null
	var e := beast()
	var to := m.position
	var hurry := MateData.RUN
	var look := Run.P.position
	if e != null:
		look = e.position
		match W.state:
			"out", "stuck", "held", "down", "spent":
				if W.state == "spent": to = e.position + Vector2(-60 if m.id == "brida" else 66, 64)
				else:
					var n := near_part(m.position)
					look = n
					m.foe = e
					if m.position.distance_to(n) > DeafData.ARM: to = n
					elif m.cd <= 0:
						m.cd = DeafData.HITS[m.id][1]
						m.swing = .3
						Combat.deal(e, DeafData.HITS[m.id][0] * pow(1.15, e.lvl), Color("#e8dcc0"), false)
						Sound.play("hit_steel", n, -8, .7 if m.id == "gorm" else .95)
			"cover":
				if m.id == "brida": to = W.plant
				elif m.position.distance_to(W.plant) > 60: to = W.plant + (W.plant - e.position).normalized() * 90 + Vector2(20, 10)
			"charge": if m.id == "brida": to = e.position
			"split": if m.id == "gorm": to = e.position
	elif W.state != "meet": to = sq(DeafData.MEET[m.id])
	var walk := Vector2.ZERO
	var dodge := Mates._out_of(m) if not W.state in ["cover", "charge", "split"] and (W.state != "warn" or m.id != "gorm" or m.position.distance_to(W.bite) > 12) else Vector2.ZERO
	if dodge != Vector2.ZERO: walk = dodge * MateData.RUN
	elif m.position.distance_to(to) > 6: walk = (to - m.position).normalized() * minf(hurry * (2.0 if W.state in ["cover", "charge", "split"] else 1.7 if W.state in ["stuck", "held", "out", "down"] else 1.0), m.position.distance_to(to) * 8)
	if walk.length() > 12:
		var way := Creatures.steer(m, walk.normalized(), zone)
		walk = way * walk.length()
	m.look = lerp_angle(m.look, (look - m.position).angle(), minf(1, dt * 9))
	m.move(dt, walk, zone)


## The part of her that is nearest to p.
static func near_part(p: Vector2) -> Vector2:
	var W := Hunts.w
	if W.path.size() < 2: return W.e.position + (p - W.e.position).normalized() * minf(46, p.distance_to(W.e.position))
	var best := along(W.b)
	for i in 9:
		var q := along(lerpf(maxf(W.a, W.b - DeafData.LONG), W.b, i / 8.0))
		if q.distance_to(p) < best.distance_to(p): best = q
	return best


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	var W := Hunts.w
	for q in W.slabs: q.t -= dt
	W.slabs = W.slabs.filter(func(q): return q.t > 0)
	for q in W.holes: q.t -= dt
	W.holes = W.holes.filter(func(q): return q.t > 0)
	if not W.fly.is_empty():
		W.fly.t += dt / DeafData.FLIES
		if W.fly.t >= 1:
			W.stones.append({"p": W.fly.to, "n": W.fly.n})
			W.fly = {}
			Sound.play("hit_earth", W.stones[-1].p)
			W.heard = {}
			shake(W.stones[-1].p, DeafData.STONE)
	if W.state == "meet":
		if W.hail < 2 and Run.P.position.distance_to(W.with.brida.position) < DeafData.HAIL * (2.0 if W.hail == 0 else 1.0):
			W.with.brida.say(DeafWords.HAIL.brida[W.hail], true)
			W.hail += 1
		return
	if beast() == null or Hunts.end("deaf") != "": return
	_feel(dt)
	_gravel(dt)
	if W.state in ["cover", "charge"]:
		for p in Run.PR:
			if p.team == "player" and p.life > 0 and Vector2(p.x, p.y).distance_to(W.with.brida.position) < 34:
				_load(p.el)
				p.life = 0.0
	if W.part >= 2 and W.broken and W.e.hp <= W.e.max * DeafData.PARTS[2] + 2 and W.state in ["out", "stuck", "held", "down"]: _spent()


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Hunts.end("deaf") != "": return ""
	var W := Hunts.w
	if W.state in ["meet", "spent"]:
		for id in W.with: if W.with[id].standing() and p.distance_to(W.with[id].position) < DeafData.BY_THEM: return "adv:" + id
	if W.state in ["meet", "spent"]: return ""
	if W.hand: return "adv:throw"
	for i in W.stones.size(): if i != W.took and p.distance_to(W.stones[i].p) < DeafData.BY_STONE: return "adv:stone-%d" % i
	return ""


static func use(k: String) -> String:
	var W := Hunts.w
	if k == "throw":
		if not W.hand: return ""
		W.hand = false
		W.fly = {"from": Run.P.position, "to": _spot(), "t": 0.0, "n": W.n}
		Sound.play("dash", Run.P.position, -6, .8)
	else:
		var i := int(k.get_slice("-", 1))
		if i >= W.stones.size() or i == W.took: return ""
		W.n = W.stones[i].n
		W.stones.remove_at(i)
		if W.took > i: W.took -= 1
		W.hand = true
		Sound.play("latch", Run.P.position, -4, .8)
	return ""


static func _spot() -> Vector2:
	var p := Conjure.pointed(50, DeafData.THROW, Hunts.w)
	return p if _ok(p) else Adventurers._free(p, DeafData.STONE_R)


static func talk(id: String, close: Callable, reopen: Callable) -> Dictionary:
	var W := Hunts.w
	var n := Quests._npc(id)
	var next := func(box: Dictionary):
		Run.dialog_next = box
		reopen.call()
	if W.state == "spent":
		return Quests._say(n, T(DeafWords.END[id]), [{"label": T(DeafWords.Q_KILL), "fn": func():
			kill()
			close.call()}, {"label": T(DeafWords.Q_LEAVE), "fn": func():
			leave_her()
			close.call()}, {"label": T(DeafWords.Q_WAIT), "fn": close}])
	var go := {"label": T(DeafWords.Q_READY), "fn": func():
		Adventurers.mine("deaf").met = true
		_go()
		W.with[id].say(DeafWords.GO[id], true)
		Save.save()
		close.call()}
	var how := {"label": T(DeafWords.Q_HOW), "fn": func(): next.call(Quests._say(n, T(DeafWords.HOW), [go, {"label": T("Not now"), "fn": close}]))}
	var others := {"label": T(DeafWords.Q_OTHERS), "fn": func(): next.call(Quests._say(n, T(DeafWords.OTHERS), [{"label": T("All right"), "fn": reopen}]))}
	return Quests._say(n, T(DeafWords.MEET.again if Adventurers.mine("deaf").get("met", false) and id == "brida" else DeafWords.MEET[id]), [go, how] + ([others] if id == "brida" else []) + [{"label": T("Not now"), "fn": close}])

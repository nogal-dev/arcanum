class_name Hunts
extends Node2D
## The adventurers' hunts (v0.170, docs/aventureros.md; numbers and places in HuntData, words in HuntWords, drawing in HuntArt). Each is a creature
## you know to which something has happened: it keeps what it did, and has one rule more, that comes from that.
##
## The iron salamander: cold, nothing gets through her iron and she is slow; hot (fire, steam, lava near her), everything does, and she runs.
## Hot, beside the lava and left alone, she goes back in, and the iron melts off her.
## The one that beats: every six seconds it freezes whatever is wet round it, itself too; frozen, it breaks, or lets you pull the splinter out.
## The Heap: a hundred small ones. Together they open round your magic; what pushes or bursts parts them, and then they don't know what to do.
## Two are white, and the others follow those.
##
## In Save.d.adventurers.mine[id]: signs, those of the trail you have looked at; how, "dead" / "alive". Save.d.adventurers.hunts {id: how}, for good.

static var w := {}
static var _near_t := 0.0

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * HuntData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func is_it(e: Enemy) -> bool: return HuntData.FOES.has(e.def.id)
static func beast() -> Enemy: return w.e if on() and w.get("e") != null and is_instance_valid(w.e) and w.e.hp > 0 else null
## Is this hunt over, and how: "" / "dead" / "alive".
static func end(id: String) -> String: return Adventurers._of("hunts", {}).get(id, "")
static func any_done() -> bool: return not Adventurers._of("hunts", {}).is_empty()
## The Cinder Road's river has gone out: she went to the springs.
static func cold() -> bool: return Porter.cold()
static func place(id: String) -> Dictionary:
	var h: Dictionary = HuntData.HUNTS[id]
	return h.merged(HuntData.COLD, true) if id == "iron" and cold() else h


# ---------------------------------------------------------------- laying it out

static func clear() -> void: w = {}


static func lay(world: GameWorld, zone: Zone, id: String) -> void:
	w = {}
	if Spill.taken(zone.id) or Favour.taken(zone.id) or Surge.taken(zone.id) or Beacon.taken(zone.id) or ReedNight.taken(zone.id): return
	var h := place(id)
	w = {"world": world, "zone": zone, "id": id, "t": 0.0, "e": null, "prints": _prints(id, h.trail), "heat": 0.0, "near": Vector2.INF, "red": false, "clang": -9.0, "in": 0.0, "home": false,
		"beat": HuntData.BEAT, "ring": -1.0, "stiff": -9.0, "voles": [], "loose": 0.0, "tight": 0.0, "caught": [], "lead": false, "act": "", "act_t": 0.0, "at": Vector2.ZERO, "face": 0.0, "off": [], "bits": [], "told": -9.0, "was": 1.0}
	if id == "deaf": return Deaf.lay(world, zone)
	if id == "sickles": return _view(zone)      # (they come by themselves, at night: Sickles)
	var e := Enemy.make(HuntData.BEAST[id], Adventurers._free(sq(h.lair), 24), int(Rules.zone_levels(zone.id)[0]) + int(h.lv), "elite")
	world.add_creature(e)
	w.e = e
	if id == "heap": _gather_all(e)
	_view(zone)


static func _view(zone: Zone) -> void:
	var v := Hunts.new()
	v.name = "Hunts"
	zone.add_child(v)


func _ready() -> void:
	var over := Node2D.new()      # (what flies off, and the ring of its beat, over the creatures)
	over.z_index = 7
	over.z_as_relative = false
	over.name = "Over"
	over.draw.connect(func(): if Hunts.on(): HuntArt.over(over))
	add_child(over)


func _process(_dt: float) -> void:
	if not Hunts.on(): return
	queue_redraw()
	get_node("Over").queue_redraw()


func _draw() -> void: if Hunts.on(): HuntArt.ground(self)


## The trail: what it left at each step, as [where, which way, how far along it (0 to 1), which side].
static func _prints(id: String, trail: Array) -> Array:
	var pts: Array = trail.map(sq)
	var whole := 0.0
	for i in pts.size() - 1: whole += pts[i].distance_to(pts[i + 1])
	var out := []
	var step: float = {"iron": 26.0, "beats": 30.0, "heap": 54.0, "deaf": 30.0, "sickles": 34.0}[id]
	var gone := 0.0
	var next := 0.0
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var long := a.distance_to(b)
		while next <= gone + long:
			var p := a.lerp(b, (next - gone) / long)
			var n := out.size()
			var dir := (b - a).angle()
			p += Vector2.from_angle(dir + PI / 2) * sin(next * .011) * 12
			out.append([p, dir, next / whole, 1 if n % 2 == 0 else -1])
			next += step
		gone += long
	return out


# ---------------------------------------------------------------- what your magic does to them

## How much of a blow gets through (Combat.taken_mult).
static func takes(e: Enemy) -> float:
	match e.def.id:
		"ironimp": return lerpf(HuntData.IRON_TAKES[0], HuntData.IRON_TAKES[1], smoothstep(.2, HuntData.RED, heat(e)))
		"beatling": return HuntData.ICE_TAKES[1 if e.frozen > 0 else 0]
		"heap": return HuntData.HEAP_TAKES[1 if loose(e) else 0]
		"deaf": return Deaf.takes()
	return 1.0


static func heat(e: Enemy) -> float: return w.heat if on() and is_same(w.get("e"), e) else 0.0
static func loose(e: Enemy) -> bool: return on() and is_same(w.get("e"), e) and w.loose > 0


## A spell of yours has landed on it (Combat.hit_enemy, before the damage).
static func struck(e: Enemy, el: String, form: String) -> void:
	if Sickles.is_it(e): return Sickles.struck(e, el)
	if not is_it(e) or not on() or not is_same(w.e, e): return
	match e.def.id:
		"deaf": Deaf.struck(el)
		"ironimp":
			if el in ["fire", "steam"]: w.heat = minf(1.2, w.heat + HuntData.HEAT_HIT)
			elif el in ["water", "frost"]: _quench()
			elif w.heat < .4 and Run.time - w.clang > 1.6:
				w.clang = Run.time
				Run.txt(e.x, e.y - StoneArt.edge(e) - 38, HuntWords.CLANG, "#c3ccd4")
				Sound.play("latch", e.position, -4, 1.7)
			Bestiary._fact(e, "hot" if w.heat >= HuntData.RED else "cold")
			w.home = false
		"beatling":
			if e.frozen <= 0 and Run.time - w.clang > 2.2 and e.st.water <= 0 and not el in ["water", "steam"]:
				w.clang = Run.time
				Run.txt(e.x, e.y - StoneArt.edge(e) - 38, HuntWords.NO_GRIP, "#bfe9ff")
			Bestiary._fact(e, "stiff" if e.frozen > 0 else "ice")
		"heap":
			w.hit_at = Run.P.position
			if w.loose <= 0 and w.tight <= 0 and (el in HuntData.PARTS or form in HuntData.PART_FORMS): _part(e)
			elif w.loose <= 0 and Run.time - w.clang > 1.8:
				w.clang = Run.time
				w.open = 1.0
				Run.txt(e.x, e.y - HuntData.WIDE - 38, HuntWords.AROUND, "#d8c2a0")
			Bestiary._fact(e, "loose" if w.loose > 0 else "whole")


static func _quench() -> void:
	if w.heat > .4:
		Run.txt(w.e.x, w.e.y - StoneArt.edge(w.e) - 38, HuntWords.WENT_COLD, "#c3ccd4", true)
		Sound.play("hit_steam", w.e.position)
		OrbFX.burst("steam", w.e.position, 0, 1.4, 60)
	w.heat = 0.0


# ---------------------------------------------------------------- each frame of theirs

## (Creatures) True: it has thought for itself, and moved.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if Sickles.is_it(e): return Sickles.mind(e, dt)
	if not is_it(e) or not on() or not is_same(w.e, e): return false
	if e.def.id == "deaf": return Deaf.think(e, dt)
	if not e.aggro and e.def.id != "heap":
		# calm, it minds you only from close; whoever goes with you starts nothing
		if Run.P.hp > 0 and Run.P.position.distance_to(e.position) < HuntData.WARY and Run.time - e.angry > HuntData.FORGETS and not w.home: e.aggro = true
	match e.def.id:
		"ironimp": return _iron(e, dt, zone)
		"beatling": return _beats(e, dt, zone)
		"heap": return _heap(e, dt, zone)
	return false


static func _rest(e: Enemy, dt: float, zone: Zone) -> bool:
	if e.aggro: return false
	var home := Vector2(e.hx, e.hy) - e.position
	e.move(dt, home.normalized() * e.sp * .4 * Combat.speed_factor(e, true) if home.length() > 24 else Vector2.ZERO, zone)
	return true


## How far its picture reaches; how long it gathers what it throws; and where that leaves from (StoneArt, Creatures).
static func edge(e: Enemy) -> float: return {"ironimp": ForgeFoeData.OUT.imp * HuntData.IRON_SCALE, "beatling": 34.0, "heap": HuntData.WIDE + 6, "deaf": 34.0, "sickles": 30.0}[e.def.id]
static func lead(e: Enemy) -> float: return ForgeFoeData.LEAD.imp if e.def.id == "ironimp" else 0.0
static func spat(e: Enemy, p: Dictionary, ang: float, whom: Body, sp: float) -> void:
	var from: Vector2 = e.position + Vector2.from_angle(ang) * (ForgeFoeData.MOUTH.imp * HuntData.IRON_SCALE if e.def.id == "ironimp" else 30.0)
	var to: Vector2 = (whom.position - from).normalized() if whom.position.distance_to(from) > 24 else Vector2.from_angle(ang)
	p.merge({"x": from.x, "y": from.y, "vx": to.x * sp, "vy": to.y * sp, "r": 9.0}, true)


# ---------------------------------------------------------------- the iron salamander

## The nearest lava within that, looked for now and then.
static func _lava(p: Vector2, zone: Zone) -> Vector2:
	for r: float in [30.0, 60.0, 90.0, HuntData.NEAR_LAVA]:
		for i in 12:
			var q := p + Vector2.from_angle(TAU * i / 12) * r
			if zone.in_lava(q): return q
	return Vector2.INF


## Water that boils, at the springs, for when there is no lava left.
static func _spring(p: Vector2, zone: Zone) -> bool:
	var a: Dictionary = zone.map.get("ash", {})
	for q in a.get("vents", []) + a.get("pools", []): if p.distance_to(Vector2(q[0], q[1])) < float(q[2]) * HuntData.T + HuntData.NEAR_LAVA * .5: return true
	return false


static func _iron(e: Enemy, dt: float, zone: Zone) -> bool:
	w.look = w.get("look", 0.0) - dt
	if w.look <= 0:
		w.look = .2
		w.near = _lava(e.position, zone) if not cold() else Vector2.INF
		w.warm = cold() and _spring(e.position, zone)
	var inside := zone.in_lava(e.position)
	w.heat = clampf(w.heat + dt * (HuntData.HEAT_IN if inside else HuntData.HEAT_NEAR if w.near != Vector2.INF or w.warm else HuntData.HEAT_BURN if e.st.fire > 0 else -HuntData.COOLS), 0, 1.2)
	if e.st.water > 0 or e.st.frost > 0: if not inside: w.heat = maxf(0, w.heat - dt * .6)
	if w.heat >= HuntData.RED and not w.red:
		w.red = true
		Run.txt(e.x, e.y - StoneArt.edge(e) - 38, HuntWords.GLOWS, "#ff9a4a", true)
		Sound.play("hit_fire", e.position)
	elif w.heat < HuntData.RED * .6: w.red = false
	e.sp = float(e.def.sp) * lerpf(HuntData.IRON_PACE[0], HuntData.IRON_PACE[1], smoothstep(.2, HuntData.RED, w.heat))
	# left alone, hot, and beside it: she goes back in
	if w.near != Vector2.INF and w.heat >= HuntData.RED and Run.time - e.angry > HuntData.FORGETS and (e.aggro or inside) and not w.home:
		w.home = true
		e.aggro = false
		Run.txt(e.x, e.y - StoneArt.edge(e) - 38, HuntWords.TURNS, "#ffcf8a", true)
	if not w.home: return _rest(e, dt, zone)
	e.aggro = false
	if inside: w["in"] += dt
	var to: Vector2 = (w.near if w.near != Vector2.INF else e.position) - e.position
	if inside: to = Vector2.from_angle(e.rotation_face)      # (on, into the middle)
	e.move(dt, to.normalized() * float(e.def.sp) * (.7 if not inside else .35) * Combat.speed_factor(e, true), zone)
	if w["in"] >= HuntData.MELTS: _goes(e, "imp")
	elif w.near == Vector2.INF and not inside: w.home = false
	return true


# ---------------------------------------------------------------- the one that beats

static func pool_at(p: Vector2) -> Array:
	for q in HuntData.HUNTS.beats.pools: if p.distance_to(sq(q)) < float(q[2]): return q
	return []


static func _beats(e: Enemy, dt: float, zone: Zone) -> bool:
	w.beat -= dt
	if w.beat <= 0:
		w.beat += HuntData.BEAT
		w.ring = 0.0
		w.stiff = Run.time
		Sound.play("heart", e.position, 2, 1.3)
		_beat(e)
	if w.ring >= 0:
		w.ring += dt / .28
		if w.ring > 1: w.ring = -1.0
	# the water of the thaw wets whoever steps in it, unless a beat has just set it
	if Run.time - w.stiff > HuntData.STIFF_POOL:
		if not pool_at(Run.P.position).is_empty(): Run.P.st.water = maxf(Run.P.st.water, 1.0)
		if e.frozen <= 0 and not pool_at(e.position).is_empty(): e.st.water = maxf(e.st.water, 2.5)
	return _rest(e, dt, zone)


## What is wet round it sets; and what is dry goes numb.
static func _beat(e: Enemy) -> void:
	for o: Enemy in Run.E:
		if o.trouble != "" or o.hp <= 0 or o.st.water <= 0 or o.position.distance_to(e.position) > HuntData.BEAT_R: continue
		o.st.water = 0
		if o == e: o.frozen = maxf(o.frozen, HuntData.HOLDS_IT)      # (its own ice, not a control of yours: nothing resists it)
		else: Combat.freeze_e(o, HuntData.HOLDS_IT)
		Run.ring(o.x, o.y, StoneArt.edge(o) + 10, Color("#dff4ff"), .4)
	var P := Run.P
	if P.hp <= 0 or P.iframes > 0 or P.position.distance_to(e.position) > HuntData.BEAT_R or Run.shield_faces(e.x, e.y): return
	if P.st.water > 0:
		Combat.freeze_e(P, HuntData.HOLDS_YOU)
		P.st.water = 0
	elif not Combat.warm(P): P.st.frost = maxf(P.st.frost, HuntData.CHILL)


## Out it comes: what is left is an ordinary one, and it runs.
static func pull() -> void:
	var e := beast()
	if e == null: return
	Treasures.give("splinter")
	_goes(e, "rimeling")


# ---------------------------------------------------------------- the Heap

## Each: p, from its middle; v; slot, its place when they are together; c, its colour. The first two are white.
static func _gather_all(e: Enemy) -> void:
	for i in HuntData.MANY:
		var r := HuntData.WIDE * sqrt((i + .5) / HuntData.MANY) * .93
		var a := i * 2.39996
		var s := Vector2.from_angle(a) * r
		if i < 2: s = Vector2(HuntData.WIDE * .72, (i * 2 - 1) * 13)      # (in front, where it would have its eyes)
		w.voles.append({"p": s, "v": Vector2.ZERO, "slot": s, "c": -1 if i < 2 else i % 4, "n": i, "a": 0.0})
	w.at = e.position


## Those that are left when so much of its health is.
static func _left(e: Enemy) -> int: return maxi(2, ceili(e.hp / e.max * HuntData.MANY))


static func _part(e: Enemy) -> void:
	w.loose = HuntData.LOOSE
	w.act = ""
	Run.TE = Run.TE.filter(func(t): return t.get("who", "") != "heap")
	Run.txt(e.x, e.y - HuntData.WIDE - 38, HuntWords.PARTED, "#ffe0a0", true)
	Sound.play("hit_plant", e.position, 3, 1.4)
	for v in w.voles: v.v = (v.p.normalized() + Vector2(randf_range(-.7, .7), randf_range(-.7, .7))) * randf_range(170, 290)


static func white_at(p: Vector2) -> int:
	if beast() == null or w.id != "heap" or w.loose <= 0 or w.lead: return -1
	for v in w.voles: if v.c < 0 and p.distance_to(w.e.position + v.p) < HuntData.BY_WHITE: return v.n
	return -1


static func _heap(e: Enemy, dt: float, zone: Zone) -> bool:
	var Q: Body = Run.P if Mates.list.is_empty() and e.after == null else Mates.prey(e)
	var d := Q.position.distance_to(e.position)
	var still := e.stun > 0 or e.frozen > 0
	w.tight = maxf(0, w.tight - dt)
	w.open = maxf(0, float(w.get("open", 0.0)) - dt * 2.2)
	e.cd = maxf(0, e.cd - dt)
	if w.loose > 0:
		w.loose -= dt
		if w.loose <= 0:
			w.loose = 0.0
			w.tight = HuntData.TIGHT
			e.cd = 1.2
			if not w.lead:
				Run.txt(e.x, e.y - HuntData.WIDE - 38, HuntWords.CLOSED, "#ffb09a")
				Sound.play("hit_plant", e.position, 0, .8)
	if not e.aggro and not w.lead and Q.hp > 0 and d < HuntData.WARY: e.aggro = true
	if e.aggro and (d > 1300 or Q.hp <= 0): e.aggro = false
	var mv := Vector2.ZERO
	if still or w.loose > 0: pass
	elif w.lead:
		e.aggro = false
		if Run.P.position.distance_to(e.position) > 96: mv = Creatures.steer(e, (Run.P.position - e.position).normalized(), zone) * HuntData.LED
	elif w.act != "": mv = _acts(e, dt)
	elif e.aggro:
		var a: Dictionary = e.def.attacks[e.atk_idx % 2]
		if d > (HuntData.REAR_R * .55 if a.form == "strike" else 250.0): mv = Creatures.steer(e, (Q.position - e.position) / maxf(1, d), zone)
		elif d < 120 and a.form == "stab": mv = -(Q.position - e.position) / maxf(1, d) * .5
		if e.cd <= 0 and d < (HuntData.REAR_R + 10 if a.form == "strike" else HuntData.RUSH_LEN): _begins(e, a, Q)
	else:
		var home := Vector2(e.hx, e.hy) - e.position
		if home.length() > 24: mv = home.normalized() * .4
	var small := lerpf(.6, 1.0, float(w.voles.size()) / HuntData.MANY)
	if mv.length() > .05: w.face = lerp_angle(w.face, mv.angle(), 1 - exp(-dt * 7))
	elif e.aggro and w.act == "": w.face = lerp_angle(w.face, (Q.position - e.position).angle(), 1 - exp(-dt * 5))
	e.rotation_face = w.face
	e.move(dt, mv * e.sp * (1 if w.act == "rush" else Combat.speed_factor(e, true)), zone)
	_run_about(e, dt, small, still)
	_fewer(e)
	return true


static func _begins(e: Enemy, a: Dictionary, Q: Body) -> void:
	var dir := (Q.position - e.position).normalized()
	e.cast_at = Run.time
	e.cast_ang = dir.angle()
	w.face = dir.angle()
	w.dir = dir
	w.act_t = 0.0
	w.act = "rear" if a.form == "strike" else "aim"
	var k: float = lerpf(.55, 1.0, float(w.voles.size()) / HuntData.MANY)      # (the fewer they are, the less it weighs)
	var t := {"x": e.x, "y": e.y, "el": "", "form": a.form, "who": "heap", "dmg": e.dmg * k * (1.5 if a.form == "strike" else 1.3)}
	if a.form == "strike": t.merge({"kind": "ring", "x2": 0.0, "y2": 0.0, "r": HuntData.REAR_R, "w": 0.0, "t": HuntData.REAR, "total": HuntData.REAR})
	else: t.merge({"kind": "line", "x2": e.x + dir.x * HuntData.RUSH_LEN, "y2": e.y + dir.y * HuntData.RUSH_LEN, "r": 0.0, "w": HuntData.RUSH_W, "t": HuntData.RUSH, "total": HuntData.RUSH})
	e.cast_len = t.total
	Run.TE.append(t)
	Sound.play("hit_plant", e.position, 0, .6)


static func _acts(e: Enemy, dt: float) -> Vector2:
	w.act_t += dt
	if w.act == "rear" and w.act_t >= HuntData.REAR:
		w.act = "fall"
		w.act_t = 0.0
		Run.shake = maxf(Run.shake, .22)
		Sound.play("hit_earth", e.position, 2, .7)
	elif w.act == "fall" and w.act_t >= .35: _ends(e)
	elif w.act == "aim" and w.act_t >= HuntData.RUSH:
		w.act = "rush"
		w.act_t = 0.0
	elif w.act == "rush":
		if w.act_t < HuntData.RUSH_T: return w.dir * HuntData.RUSH_LEN / HuntData.RUSH_T / e.sp
		_ends(e)
	return Vector2.ZERO
static func _ends(e: Enemy) -> void:
	w.act = ""
	e.cd = e.def.attacks[e.atk_idx % 2].cd
	e.atk_idx += 1


## Where each of them goes. Its middle has moved: they stay where they were on the ground, and go after it.
static func _run_about(e: Enemy, dt: float, small: float, still: bool) -> void:
	var gone: Vector2 = e.position - w.at
	w.at = e.position
	var P := Run.P.position - e.position
	var up: float = smoothstep(0, HuntData.REAR * .8, w.act_t) if w.act == "rear" else 0.0
	var flat: float = 1 - w.act_t / .35 if w.act == "fall" else 0.0
	for v in w.voles:
		v.p -= gone
		if still: continue
		if w.loose > 0:
			var run := Vector2.from_angle(sin(Run.time * 1.7 + v.n * 2.1) * 2.6 + v.n)
			var from: Vector2 = v.p - P
			if from.length() < 130: run += from.normalized() * 2.2
			if v.p.length() > 210: run -= v.p.normalized() * 2.0
			var fast: float = HuntData.VOLE * (.84 if v.c < 0 else .8 + .5 * OrbFX.rnd(v.n))
			v.v = v.v.lerp(run.normalized() * fast, 1 - exp(-dt * 4.5))
			v.p += v.v * dt
			if v.v.length() > 6: v.a = lerp_angle(v.a, v.v.angle(), 1 - exp(-dt * 12))
			continue
		var s: Vector2 = v.slot * small
		if w.act == "aim": s = Vector2(s.x * 1.25, s.y * .72)
		elif w.act == "rush": s = Vector2(s.x * 1.9 - 30, s.y * .62)
		elif w.lead: s = Vector2(s.x * 1.7, s.y * .7)
		s *= 1 - .22 * up + .3 * flat
		s = s.rotated(w.face) + Vector2(sin(Run.time * 9 + v.n * 1.9), cos(Run.time * 8 + v.n * 2.7)) * 2.2
		# (a hole where your spell goes by)
		var to_you := P.normalized() * HuntData.WIDE * .5
		var off: Vector2 = s - to_you
		if w.open > 0 and off.length() < 26: s = to_you + off.normalized() * lerpf(off.length(), 26, w.open)
		var was: Vector2 = v.p
		v.p = v.p.lerp(s, 1 - exp(-dt * (13.0 - 7.0 * OrbFX.rnd(v.n * 3 + 1) if w.act != "rush" else 9.0 - 5.0 * OrbFX.rnd(v.n))))
		var by: Vector2 = v.p - was + gone
		if by.length() > .25: v.a = lerp_angle(v.a, by.angle(), 1 - exp(-dt * 10))
		else: v.a = lerp_angle(v.a, w.face, 1 - exp(-dt * 4))


## Those your blow has reached fall: the nearest to where it came from. The white ones, never before the rest.
static func _fewer(e: Enemy) -> void:
	var left: int = _left(e) - int(w.caught.size())
	var at: Vector2 = w.get("hit_at", Run.P.position) - e.position
	while w.voles.size() > maxi(0, left) and w.voles.any(func(v): return v.c >= 0):
		var worst = null
		for v in w.voles: if v.c >= 0 and (worst == null or v.p.distance_squared_to(at) < worst.p.distance_squared_to(at)): worst = v
		w.voles.erase(worst)
		w.bits.append({"p": e.position + worst.p, "a": worst.a, "c": worst.c, "t": 5.0})
	if e.hp > 0 and e.hp / e.max <= HuntData.FEW: e.hp = 0


static func catch(n: int) -> void:
	var e := beast()
	if e == null: return
	w.caught.append(n)
	w.voles = w.voles.filter(func(v): return v.n != n)
	Sound.play("latch", Run.P.position)
	if w.caught.size() < 2: return Run.toast(T(HuntWords.ONE_WHITE), Color("#ffe9c8"))
	w.lead = true
	w.act = ""
	e.aggro = false
	Run.TE = Run.TE.filter(func(t): return t.get("who", "") != "heap")
	Run.toast(T(HuntWords.LEADS), Color("#ffe9c8"))


static func shore() -> Vector2: return sq(HuntData.HUNTS.heap.trail[0])


# ---------------------------------------------------------------- how it ends

## It goes back to being what it was, and off.
static func _goes(e: Enemy, what: String) -> void:
	var id: String = w.id
	if what == "voles":
		for v in w.voles: w.off.append({"what": "vole", "p": e.position + v.p, "v": Vector2.from_angle(OrbFX.rnd(v.n) * TAU) * 20 + (shore() - Run.P.position).normalized() * 90 + Vector2(1, .5) * 60, "t": 3.2, "a": v.a, "c": v.c})
		for i in 2: w.off.append({"what": "vole", "p": Run.P.position + Vector2(i * 10 - 5, 14), "v": Vector2(70, 40 + i * 20), "t": 3.2, "a": 0.5, "c": -1})
	else:
		var away := Vector2.from_angle(e.rotation_face) if what == "imp" else (e.position - Run.P.position).normalized()
		w.off.append({"what": what, "p": e.position, "v": away * (62.0 if what == "imp" else 150.0), "t": 5.0 if what == "imp" else 3.4, "a": away.angle(), "c": 0})
		OrbFX.burst("fire" if what == "imp" else "frost", e.position, 0, 1.8, 70)
		for i in 9:
			var a := TAU * i / 9.0 + .3
			w.bits.append({"p": e.position + Vector2.from_angle(a) * (18 + 16 * OrbFX.rnd(i)), "a": a * 3, "c": 0, "t": 60.0 if what != "imp" else 2.5})
	Run.E.erase(e)
	e.queue_free()
	w.e = null
	Karma.shift(HuntData.KARMA)
	_over(id, "alive")


static func fell(e: Enemy) -> void:
	if Sickles.is_it(e): return Sickles.fell(e)
	if not is_it(e) or not on() or not is_same(w.e, e): return
	if e.def.id == "deaf": Deaf.dead(e)
	elif e.def.id == "heap": for v in w.voles: w.off.append({"what": "vole", "p": e.position + v.p, "v": Vector2.from_angle(OrbFX.rnd(v.n + 7) * TAU) * 150, "t": 2.6, "a": v.a, "c": v.c})
	else:
		for i in 11:
			var a := TAU * i / 11.0
			w.bits.append({"p": e.position + Vector2.from_angle(a) * (8 + 30 * OrbFX.rnd(i + 3)), "a": a * 2, "c": 0, "t": 60.0})
	w.e = null
	_over(w.id, "dead")


static func _over(id: String, how: String) -> void:
	if id == "deaf": Deaf.w().erase("lunge")
	if not Adventurers.active(id): return
	var d := Adventurers._d()
	d.mine[id].how = how
	if not d.has("hunts"): d.hunts = {}
	d.hunts[id] = how
	Bestiary.complete(HuntData.BEAST[id])
	Adventurers._back(id, HuntWords.PROOF[id][how])


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.id == "deaf": Deaf.update(dt)
	for q in w.off:
		q.t -= dt
		q.p += q.v * dt
		q.a = q.v.angle()
	w.off = w.off.filter(func(q): return q.t > 0)
	for q in w.bits: q.t -= dt
	w.bits = w.bits.filter(func(q): return q.t > 0)
	if w.lead and beast() != null and Run.P.position.distance_to(w.e.position) > 620 and w.t - w.told > 14:
		w.told = w.t
		Run.toast(T(HuntWords.FOLLOW), Color("#ffe9c8"))


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on(): return ""
	if w.id == "deaf":
		var there := Deaf.near(p)
		if there != "": return there
		if Deaf.busy(): return ""
	if w.id == "sickles":
		var three := Sickles.near(p)
		if three != "" or Sickles.busy(): return three
	var e := beast()
	if e != null:
		if w.id == "beats" and e.frozen > .15 and p.distance_to(e.position) < HuntData.BY_IT + Run.P.r: return "adv:pull"
		if white_at(p) >= 0: return "adv:catch"
		if w.lead and p.distance_to(shore()) < HuntData.HUNTS.heap.shore and w.e.position.distance_to(p) < 420: return "adv:free"
	if Run.fight > 0 and e != null and e.aggro: return ""
	var signs := place(w.id).signs as Array
	for i in signs.size(): if p.distance_to(sq(signs[i])) < HuntData.BY_SIGN: return "adv:sign-%d" % i
	return ""


## Returns what there is to read, if there is.
static func use(k: String) -> String:
	if k == "pull": pull()
	elif k == "catch": catch(white_at(Run.P.position))
	elif k == "free": if beast() != null: _goes(w.e, "voles")
	elif k.begins_with("sign-"): return "adv:" + k
	return ""


## What there is to see there; and it is noted.
static func sign_text(i: int) -> String:
	var id: String = w.id
	if Adventurers.active(id):
		var m := Adventurers.mine(id)
		if not m.has("signs"): m.signs = []
		if not m.signs.has(i) and not m.signs.has(float(i)): m.signs.append(i)
		if id == "sickles" and i > 2 and not Adventurers._of("hut", []).has(i): Adventurers._d().hut = Adventurers._of("hut", []) + [i]      # (for La Calma)
		Save.save()
	var alt: Dictionary = HuntWords.SIGN_ALT.get(id, {})
	return HuntWords.SIGNS[id][i] if not (cold() and alt.has(i)) else alt[i]


## What the journal keeps: what you have seen, crossed out once it is over.
static func notes() -> Array:
	var out := []
	for id in HuntData.HUNTS:
		var how := end(id)
		if how != "": out.append([HuntWords.NOTE_DONE[id][how], true])
		elif Adventurers.active(id): for i in Adventurers.mine(id).get("signs", []): out.append([HuntWords.NOTES[id][int(i)], false])
	return out


# ---------------------------------------------------------------- what is carried

## The coal goes out and the ice melts: m.k, how much is left, from 1 to 0.
static func carry(id: String, dt: float) -> void:
	var L: Dictionary = HuntData.LOADS[id]
	var m := Adventurers.mine(id)
	var was: float = m.k
	var P := Run.P
	var blowing := false
	if id == "ember":
		blowing = can_blow() and Input.is_action_pressed("interact")
		if blowing: m.k = minf(1, m.k + dt / HuntData.BLOWS)
		else: m.k -= dt / L.lasts * (L.run if P.running else 1.0) * (L.wet if P.st.water > 0 else 1.0)
	elif Run.zone.id == "rime" and P.x < HuntData.SNOW * HuntData.T:
		if Pulse.on() and Pulse.w.ring >= 0 and m.k < 1: m.k = minf(1, m.k + dt * .25)      # (its water sets again with the beat)
	else: m.k -= dt / L.lasts
	Adventurers.w.blowing = blowing
	_low(id, was)


static func can_blow() -> bool:
	return Adventurers.parcel() == "ember" and Adventurers.loaded() and Run.talk_to == "" and Run.P.velocity.length() < 12 and float(Adventurers.mine("ember").k) < .97


## What takes something from it at once: a blow, or your own magic so close.
static func jolt(id: String, by: float) -> void:
	var m := Adventurers.mine(id)
	if not m.has("k"): return
	var was: float = m.k
	m.k = clampf(m.k + by, 0, 1)
	_low(id, was)


static func cast(el: String) -> void:
	var id := Adventurers.parcel()
	if HuntData.LOADS.has(id) and HuntData.LOADS[id].cast.has(el): jolt(id, HuntData.LOADS[id].cast[el])


static func _low(id: String, was: float) -> void:
	var m := Adventurers.mine(id)
	var P := Run.P
	var coal := id == "ember"
	if was > HuntData.DARK and m.k <= HuntData.DARK: Run.txt(P.x, P.y - 44, T(HuntWords.COAL_LOW if coal else HuntWords.ICE_LOW), Color("#ffb070") if coal else Color("#bfe9ff"), true, 1.8)
	if m.k > 0: return
	m.erase("k")
	Sound.play("hit_steam" if coal else "hit_water", P.position)
	Run.toast(T(HuntWords.COAL_OUT if coal else HuntWords.ICE_OUT), Color("#c97060"))
	Save.save()


static func load_up(id: String) -> void:
	Adventurers.mine(id).k = 1.0
	Sound.play("latch", Run.P.position)
	Run.toast(T(HuntWords.LOADED[id]), Color("#ffe9c8"))
	Save.save()

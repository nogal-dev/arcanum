class_name ArchiveMaster
extends Node2D
## The Abyssal Archivist's fight (v0.94), in the reading room (zone archiveboss), beside Archive, which owns its water.
## He hides in it: under it only his shadow shows, and he comes up to send a wave. When it goes he is on the floor with
## you; with both sluices shut at low water he is stranded, takes much more, and crawls to wrench one open. Near the end
## he breaks them: the tide runs wild, and the bookcases of the middle float round as rafts.
## Creatures walks him and casts for him out of the water; the rest is here. Numbers and words are in MasterData.
## In Archive.w: e, sluices, under, act, waves, stuck, fury...

static func T(s: String) -> String: return TranslationServer.translate(s)
static func at(v) -> Vector2: return Vector2(v[0], v[1]) * MasterData.T
static func _w() -> Dictionary: return Archive.w
static func hall() -> Dictionary: return Archive.w.rooms.hall
static func here() -> bool: return Archive.w.get("n", 0) == 4 and Archive.w.get("zone") == Run.zone
static func alive() -> bool: return _w().get("e") != null and is_instance_valid(_w().e) and _w().e.hp > 0
static func is_it(e: Body) -> bool: return e is Enemy and here() and _w().get("e") != null and is_instance_valid(_w().e) and _w().e == e
## Up out of the water for a moment, to send a wave (or after breaking the ice).
static func up() -> bool: return _w().act.k == "wave"
static func hidden() -> bool: return _w().under and not up()
static func shut() -> bool: return not _w().sluices.any(func(s: Dictionary) -> bool: return s.open)
static func stranded() -> bool: return shut() and not _w().under and hall().level < .3 and not _w().dead


static func build(zone: Zone) -> void:
	_w().merge({"e": null, "under": false, "dive": 0.0, "act": {"k": "", "t": 0.0, "way": Vector2.RIGHT}, "next": 2.0, "turn": 0, "waves": [], "stuck": false, "to": 0, "wrench": -1.0, "from": 0.0,
		"grip": MasterData.LETS_GO, "daze": 0.0, "fury": false, "smash": -1.0, "crack": 0.0, "brought": 0, "dead": false, "woke": false, "splash": [], "cases": [], "desk": null, "last": at(MasterData.AT), "through": -9.0,
		"sluices": MasterData.SLUICES.map(func(_s): return {"open": true, "turn": 1.0, "jam": 0.0, "broken": false})}, true)
	for s in MasterData.SLUICES: zone.map.circles.append([s.wheel[0] * MasterData.T, s.wheel[1] * MasterData.T, 22.0, Zone.LOW])
	for c in MasterData.CASES:
		var size := at(MasterData.CASE)
		_w().cases.append({"ang": c[0], "p": drift(c[0]), "body": Forge._shut(zone, Rect2(drift(c[0]) - size / 2, size))})
	_w().desk = Deep._disc(zone, at(MasterData.DESK), 30.0, Zone.L_WALK)
	var view := ArchiveMaster.new()
	view.name = "ArchiveMaster"
	view.z_index = -7
	zone.add_child(view)
	var over := Over.new()
	over.z_index = 5
	zone.add_child(over)


static func lay() -> void:
	for e: Enemy in Run.E:
		if e.def.id != "archivist": continue
		_w().e = e
		e.def = e.def.duplicate(true)
		e.def.attacks = MasterData.ATTACKS
		e.r = MasterData.R
		e.position = at(MasterData.AT)
		for c in e.get_children():
			if c is CollisionShape2D: c.shape.radius = MasterData.R
	# (beaten since you loaded the game: the room lies dry)
	if _w().e == null:
		_w().dead = true
		hall().level = 0.0
		hall().still = true
		hall().flow = Vector2.ZERO


## Where a raft is on the ring it drifts round.
static func drift(a: float) -> Vector2:
	var D: Dictionary = MasterData.DRIFT
	return at(D.at) + Vector2(cos(a) * D.rx, sin(a) * D.ry) * MasterData.T


# ---------------------------------------------------------------- your magic on him

static func takes() -> float:
	if hidden(): return MasterData.CONDUCTS
	return MasterData.STRANDED if stranded() else 1.0


## Under the water, only lightning gets to him.
static func shrugs(e: Enemy, el: String) -> bool:
	if not is_it(e) or not hidden(): return false
	if el == "lightning" and hall().ice <= 0:
		_once("lit", MasterData.CONDUCTED, Color("#ffe07a"))
		return false
	if Run.time - _w().through > 1.2:
		_w().through = Run.time
		Run.txt(e.x, e.y - e.r - 18, T(MasterData.UNDER), "#8fc4e0")
	e.aggro = true
	return true


static func _once(what: String, line: String, c := Color("#bfe4ff")) -> void:
	if _w().said.has(what): return
	_w().said[what] = true
	Run.toast(T(line), c)


# ---------------------------------------------------------------- the fight

static func update(world: GameWorld, dt: float) -> void:
	var w := _w()
	var P := world.player
	var r := hall()
	_waves(P, dt)
	for s in w.splash: s.t += dt
	w.splash = w.splash.filter(func(s: Dictionary) -> bool: return s.t < 1.0)
	for s in w.sluices:
		s.turn = move_toward(s.turn, 1.0 if s.open else 0.0, dt * 1.6)
		s.jam = maxf(0, s.jam - dt)
	if w.dead: return
	r.open = not shut()
	if not alive(): return _end()
	var e: Enemy = w.e
	w.dive = move_toward(w.dive, 1.0 if hidden() else 0.0, dt * 3)
	# (his shadow goes under what floats)
	e.z_index = -9 if w.dive > .5 else 0
	if not e.aggro:
		# (he reads on, whatever the water does)
		e.sp = 0
		w.under = r.level > MasterData.DIVE
		return
	if not w.woke:
		w.woke = true
		if r.level < .3 and not shut(): Archive.phase = 0.0
		Run.toast(T(MasterData.WOKE), Color("#bfe4ff"))
	if w.smash >= 0: return _smash(e, dt)
	if not w.fury and e.hp < e.max * MasterData.FURY:
		w.fury = true
		w.smash = 0.0
		w.act.k = ""
		w.wrench = -1.0
		return
	var was: bool = w.under
	w.under = r.level > (MasterData.RISE if was else MasterData.DIVE) or r.ice > 0 and was
	if was != w.under: _turn_of_the_water(e)
	if Archive.phase >= ArchiveData.TIDE.low and Archive.phase - dt * w.rush < ArchiveData.TIDE.low and not shut(): _tide_in(world)
	w.daze = maxf(0, w.daze - dt)
	if w.under: _below(e, P, dt)
	elif stranded(): _crawl(e, dt)
	else:
		w.stuck = false
		w.wrench = -1.0
		e.sp = MasterData.PACE
		# (a blow from close by is no use to him while you are up on a bookcase)
		if e.def.attacks[e.atk_idx % e.def.attacks.size()].form == "nova" and e.position.distance_to(P.position) > 170: e.atk_idx += 1
	if not w.under:
		# he is no climber: he stays on the floor of the hall
		if Heights._lv(world.zone, Heights._cell(world.zone, e.position)) > 0 or not hall().box.has_point(e.position): e.position = w.last
	w.last = e.position


static func _splash(p: Vector2, r: float) -> void:
	_w().splash.append({"p": p, "r": r, "t": 0.0})
	Sound.play("hit_water", p)


## The things that stand or float in the middle: he goes round them, and never comes up through one.
static func _off(p: Vector2, r: float) -> Vector2:
	var w := _w()
	var all := []
	for c in w.cases: if c.body != null: all.append(Rect2(c.p - at(MasterData.CASE) / 2, at(MasterData.CASE)))
	if w.desk != null: all.append(Rect2(at(MasterData.DESK) - Vector2(30, 30), Vector2(60, 60)))
	for q in w.rafts: all.append(Rect2(q.p - q.size / 2, q.size))
	for pass_ in 3:
		for b: Rect2 in all:
			var g := b.grow(r)
			if not g.has_point(p): continue
			var out := [p.x - g.position.x, g.end.x - p.x, p.y - g.position.y, g.end.y - p.y]
			match out.find(out.min()):
				0: p.x = g.position.x
				1: p.x = g.end.x
				2: p.y = g.position.y
				3: p.y = g.end.y
	return p


## The water takes him in, or leaves him on the floor.
static func _turn_of_the_water(e: Enemy) -> void:
	var w := _w()
	_splash(e.position, 90)
	w.act.k = ""
	w.act.t = 0.0
	w.next = 1.2
	w.stuck = false
	w.wrench = -1.0
	Run.TE = Run.TE.filter(func(t: Dictionary) -> bool: return not t.get("abyss", false))
	if w.under: _once("dives", MasterData.DIVES)
	else: e.position = _off(e.position, e.r + 2)


static func _tide_in(world: GameWorld) -> void:
	var w := _w()
	_once("tide", MasterData.TIDE_IN)
	var few: int = Run.E.filter(func(o: Enemy) -> bool: return o.trouble == "" and o != w.e and o.hp > 0).size()
	for i in mini(MasterData.BRINGS - few, MasterData.BRINGS_MOST - w.brought):
		w.brought += 1
		var p := at([22 + (3 if i else -3), 6.4 if w.brought % 4 < 2 else 31.4])
		var o := Enemy.make("droplet", p, w.e.lvl - 1, "normal")
		o.aggro = true
		world.add_creature(o)
		_splash(p, 40)


# ---------------------------------------------------------------- under the water

static func _below(e: Enemy, P: Player, dt: float) -> void:
	var w := _w()
	var a: Dictionary = w.act
	e.sp = 0
	e.cd = maxf(e.cd, .8)
	if hidden():
		# (the water puts him out, and nothing holds him in it)
		e.st.fire = 0.0
		e.st.plant = 0.0
	if hall().ice > 0:
		if w.crack == 0: _once("ice", MasterData.ICE_SAY)
		w.crack += dt
		if w.crack < MasterData.BREAKS_ICE: return
		w.crack = 0.0
		hall().ice = .001
		Run.shake = maxf(Run.shake, .7)
		_splash(e.position, 150)
		_strike(e.position, MasterData.ICE_BURST.r, MasterData.ICE_BURST.warn, e.dmg * MasterData.ICE_BURST.dmg)
		a.k = "wave"
		a.t = MasterData.WAVE.warn + MasterData.WAVE.up - MasterData.ICE_BURST.up
		a.sent = true
		return
	w.crack = 0.0
	if a.k == "wave":
		# up to the chest in it; stunned or frozen, he stays up
		if e.stun > 0 or e.frozen > 0: return
		var was: float = a.t
		a.t += dt
		if not a.sent:
			if a.t < MasterData.WAVE.warn * .6: a.way = (P.position - e.position).normalized()
			if a.t >= MasterData.WAVE.warn:
				a.sent = true
				var fan: Array = [-MasterData.WAVE.fan, 0.0, MasterData.WAVE.fan] if w.fury else [0.0]
				for f in fan: _send(e, a.way.rotated(f))
		if was < MasterData.WAVE.warn + MasterData.WAVE.up and a.t >= MasterData.WAVE.warn + MasterData.WAVE.up:
			a.k = ""
			_splash(e.position, 70)
		return
	# he swims to wherever he can look at you from
	var S: Array = MasterData.SWIMS
	var b := Rect2(at(S), at([S[2], S[3]]))
	var to := P.position.clamp(b.position, b.end) + Vector2(sin(Run.time * .9), cos(Run.time * 1.3)) * 34
	var way := to - e.position
	if way.length() > 6: e.position += way.normalized() * minf(way.length(), MasterData.SWIM * dt)
	var clear := _off(e.position, e.r * .8)
	e.position = e.position.move_toward(clear, MasterData.SWIM * 1.6 * dt)
	w.next -= dt
	if w.next > 0 or e.position.distance_to(clear) > 6: return
	w.next = MasterData.EVERY[1 if w.fury else 0]
	w.turn += 1
	if w.turn % 2:
		w.act = {"k": "wave", "t": 0.0, "way": (P.position - e.position).normalized(), "sent": false}
		_splash(e.position, 80)
	else:
		_strike(P.position, MasterData.REACH.r, MasterData.REACH.warn, e.dmg * MasterData.REACH.dmg)
		w.next += .5


## Up from below, where the ring closes.
static func _strike(p: Vector2, r: float, warn: float, dmg: float) -> void:
	Run.TE.append({"kind": "ring", "x": p.x, "y": p.y, "x2": 0.0, "y2": 0.0, "r": r, "w": 0.0, "t": warn, "total": warn, "el": "water", "form": "nova", "dmg": dmg, "abyss": true, "who": "archivist"})


static func _send(e: Enemy, way: Vector2) -> void:
	Sound.play("hit_water", e.position)
	_w().waves.append({"p": e.position + way * 40, "way": way, "gone": 0.0, "hit": false, "near": false, "dmg": e.dmg * MasterData.WAVE.dmg})


## His waves go over everything. A dash through one, or being out of its way, and it is gone.
static func _waves(P: Player, dt: float) -> void:
	var W: Dictionary = MasterData.WAVE
	for v in _w().waves:
		var by: float = W.v * dt
		v.p += v.way * by
		v.gone += by
		var d: Vector2 = P.position - v.p
		var along: float = d.dot(v.way)
		var side: float = absf(d.dot(v.way.orthogonal()))
		if v.hit or P.hp <= 0: continue
		if Hits.you_front(v.p.x, v.p.y, v.way, 20, W.half - 6):
			v.hit = true
			var from: Vector2 = P.position - v.way * 60
			if Run.shield_faces(from.x, from.y): Combat.blocked("water", "wave", "archivist")
			else:
				var free: bool = P.iframes > 0
				Combat.hit_player(v.dmg, "water", "wave", {"x": from.x, "y": from.y, "who": "archivist"})
				if not free: Combat.shove(P, v.way.x * W.push, v.way.y * W.push)
		elif along < -20 - P.r and not v.near:
			v.near = true
			if side < W.half + 70: Combat.dodged("water", "wave", false, "archivist")
	_w().waves = _w().waves.filter(func(v: Dictionary) -> bool: return v.gone < W.far)


# ---------------------------------------------------------------- the sluices

static func near(p: Vector2) -> String:
	if _w().dead: return ""
	for i in 2:
		if not _w().sluices[i].broken and p.distance_to(at(MasterData.SLUICES[i].wheel)) < ArchiveData.NEAR: return "archive:sluice:%d" % i
	return ""


static func use(i: int) -> void:
	var s: Dictionary = _w().sluices[i]
	if s.jam > 0 or s.broken: return
	s.open = not s.open
	Sound.play("creak", Run.P.position)
	Sound.play("latch", Run.P.position)
	hall().to = -1.0
	hall().off = 0.0
	if s.open: Run.toast(T(ArchiveData.OPEN_SAY), Color("#bfe4ff"))
	elif not shut(): Run.toast(T(MasterData.SLUICE_SHUT), Color("#bfe4ff"))
	elif hall().level < 1: Run.toast(T(MasterData.BOTH_SHUT), Color("#ffd76a"))
	else: Run.toast(T(MasterData.KEPT_HIGH), Color("#c99a66"))


## Stranded, he crawls to the nearer sluice and wrenches it open, unless he is made to let go.
static func _crawl(e: Enemy, dt: float) -> void:
	var w := _w()
	e.sp = 0
	if not w.stuck:
		w.stuck = true
		w.wrench = -1.0
		w.grip = MasterData.LETS_GO
		w.daze = MasterData.DAZED
		var d := func(i: int) -> float: return e.position.distance_to(at(MasterData.SLUICES[i].stand))
		w.to = 0 if d.call(0) < d.call(1) else 1
		_once("goes", MasterData.GOES)
	if e.stun > 0 or e.frozen > 0:
		w.wrench = -1.0
		return
	if w.daze > 0: return
	var to := at(MasterData.SLUICES[w.to].stand)
	if w.wrench < 0:
		var d: Vector2 = to - e.position
		if d.length() > 8:
			var way := Creatures.steer(e, d.normalized(), Run.zone) if d.length() > 90 else d.normalized()
			e.position += way * minf(d.length(), MasterData.CRAWL * Combat.speed_factor(e, true) * dt)
			return
		w.wrench = 0.0
		w.from = e.hp
	e.cd = maxf(e.cd, .6)
	w.wrench += dt
	if fmod(w.wrench, .6) < dt: Sound.play("creak", to)
	if w.from - e.hp > e.max * w.grip:
		w.wrench = -1.0
		w.daze = MasterData.DAZED
		w.grip *= MasterData.LETS_GO_MORE
		Run.txt(e.x, e.y - e.r - 34, T(MasterData.LET_GO), "#ffd76a", true)
		return
	if w.wrench < MasterData.WRENCH: return
	var s: Dictionary = w.sluices[w.to]
	s.open = true
	s.jam = MasterData.JAMMED
	w.wrench = -1.0
	w.stuck = false
	Sound.play("grille", to)
	Run.toast(T(MasterData.OPENED), Color("#c99a66"))


# ---------------------------------------------------------------- the end

## He tears the sluices out and brings down the bookcases.
static func _smash(e: Enemy, dt: float) -> void:
	var w := _w()
	e.sp = 0
	e.cd = maxf(e.cd, 1.0)
	var was: float = w.smash
	w.smash += dt
	if was < .5 and w.smash >= .5:
		Run.shake = maxf(Run.shake, 1.0)
		Sound.play("grille", e.position)
		Run.toast(T(MasterData.FURIOUS), Color("#ff9a8a"))
		for s in w.sluices:
			s.open = true
			s.broken = true
			s.jam = 0.0
		for i in 2: _splash(at(MasterData.SLUICES[i].wheel), 80)
	if w.smash < MasterData.SMASH: return
	w.smash = -1.0
	w.rush = MasterData.RUSH
	Archive.phase = maxf(Archive.phase, ArchiveData.TIDE.low - 1.5) if hall().level < .5 else Archive.phase
	for c in w.cases:
		if c.body == null: continue
		c.body.queue_free()
		c.body = null
		Sound.play("hit_earth", c.p)
		w.rafts.append({"room": hall(), "home": c.p, "size": at(MasterData.RAFT), "off": 0.0, "u": 0.0, "p": c.p, "ang": c.ang})
	if w.desk != null:
		w.desk.queue_free()
		w.desk = null
	Heights._flow_from = Vector2i(-1, -1)


static func _end() -> void:
	var w := _w()
	w.dead = true
	w.waves = []
	w.act.k = ""
	w.rush = 1.0
	hall().still = true
	# (and nobody's magic brings it back)
	hall().flow = Vector2.ZERO
	hall().ice = 0.0
	hall().to = 0.0
	Run.TE = Run.TE.filter(func(t: Dictionary) -> bool: return not t.get("abyss", false))
	Run.toast(T(MasterData.DRAINS), Color("#bfe4ff"))


# ---------------------------------------------------------------- light

static func lights() -> Array:
	var out := []
	var w := _w()
	if alive():
		var p: Vector2 = w.e.position
		out.append([p, p, 250.0, -.6])
	if w.desk != null: out.append([at(MasterData.DESK), at(MasterData.DESK), 260.0, .5])
	for v in w.waves:
		var a: Vector2 = v.way.orthogonal() * MasterData.WAVE.half
		out.append([v.p - a, v.p + a, 130.0, -.5])
	return out


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or not ArchiveMaster.here(): return
	var w := _w()
	for i in 2:
		var p := at(MasterData.SLUICES[i].wheel)
		var s: Dictionary = w.sluices[i]
		if s.broken: _broken(p)
		else:
			(Run.zone.get_node("Archive") as Archive)._draw_wheel_on(self, p, {"turn": s.turn, "open": s.open, "level": hall().level, "ice": hall().ice})
			if s.jam > 0: draw_line(p + Vector2(-26, 14), p + Vector2(24, -16), Archive.WOOD_D, 8, true)
	for c in w.cases: if c.body != null: _case(c.p, clampf(w.smash / MasterData.SMASH, 0, 1))
	if w.desk != null: _desk(at(MasterData.DESK))
	for s in w.splash:
		var u: float = s.t
		for k in 3: draw_arc(s.p, s.r * (.3 + u * (.7 + .25 * k)), 0, TAU, 40, Color(.8, .95, 1, .55 * (1 - u) / (k + 1)), 5 - k, true)
		for k in 9: draw_circle(s.p + Vector2.from_angle(k * TAU / 9 + s.r) * s.r * (.3 + .8 * u), 5 * (1 - u), Color(.85, .96, 1, .8 * (1 - u)))
	if alive() and up() and not w.act.sent: _lane(w.e.position, w.act)


## Torn out: a stump of the post, and water through the hole.
func _broken(p: Vector2) -> void:
	draw_circle(p + Vector2(3, 5), 24, Color(0, 0, 0, .4))
	draw_circle(p, 22, Archive.STONE.darkened(.5))
	draw_circle(p, 14, Color("#0d1a20"))
	for k in 6:
		var u := fmod(Run.time * 1.3 + k / 6.0, 1.0)
		draw_arc(p, 6 + 34 * u, k, k + 2.2, 12, Color(.75, .93, 1, .7 * (1 - u)), 3, true)
	for k in 3: draw_line(p + Vector2.from_angle(k * 2.1 + .4) * 12, p + Vector2.from_angle(k * 2.1 + .7) * 29, Archive.IRON, 5, true)


## A tall bookcase, seen from above; it shakes before it comes down.
func _case(p: Vector2, u: float) -> void:
	var s := at(MasterData.CASE)
	var r := Rect2(p - s / 2 + Vector2(sin(Run.time * 70) * 4 * u, 0), s)
	draw_rect(Rect2(r.position + Vector2(8, 16), r.size), Color(0, 0, 0, .45))
	draw_rect(r, Archive.WOOD_D)
	draw_rect(r.grow(-5), Color("#22170f"))
	var x := 7.0
	var n := 0
	while x < s.x - 14:
		var h := Effects.hh(n * 3.1 + p.x)
		for side in 2: draw_rect(Rect2(r.position + Vector2(x, 6 if side == 0 else s.y / 2 + 3), Vector2(5 + 8 * h, s.y / 2 - 10)), [Color("#7a4038"), Color("#3f5f70"), Color("#80683c"), Color("#4a6646"), Color("#5e4668")][int(Effects.hh(n + side * 7 + p.y) * 4.99)])
		x += 7 + 8 * h
		n += 1


## Where he sat: a round table, a lamp that still burns, an open book.
func _desk(p: Vector2) -> void:
	draw_circle(p + Vector2(5, 9), 32, Color(0, 0, 0, .4))
	draw_circle(p, 32, Archive.WOOD_D)
	draw_circle(p, 27, Archive.WOOD)
	for sd in [-1, 1]:
		draw_rect(Rect2(p + Vector2(-16, 1 if sd > 0 else -16), Vector2(20, 15)), Color("#cfc6a8"))
		for k in 3: draw_line(p + Vector2(-13, sd * (4 + k * 4)), p + Vector2(1, sd * (4 + k * 4)), Color("#8a8272"), 1.2)
	draw_circle(p + Vector2(15, -11), 7, Archive.BRASS)
	draw_circle(p + Vector2(15, -11), 4.5, Color("#fff0c4"))


## The way his wave will go.
func _lane(p: Vector2, a: Dictionary) -> void:
	var u: float = clampf(a.t / MasterData.WAVE.warn, 0, 1)
	var fan: Array = [-MasterData.WAVE.fan, 0.0, MasterData.WAVE.fan] if _w().fury else [0.0]
	for f in fan:
		var way: Vector2 = a.way.rotated(f)
		var side: Vector2 = way.orthogonal() * MasterData.WAVE.half
		var far := p + way * 620
		draw_colored_polygon(PackedVector2Array([p + side, p - side, far - side, far + side]), Color(.55, .85, 1, .07 + .1 * u))
		for sd in [-1, 1]: draw_line(p + side * sd, far + side * sd, Color(.75, .93, 1, .25 + .4 * u), 2.5, true)
		for k in 5:
			var c := p + way * (110 * k + fmod(u * 200, 110) + 40)
			draw_polyline(PackedVector2Array([c - side * .5 - way * 20, c, c + side * .5 - way * 20]), Color(.8, .95, 1, .4 * u), 3, true)


## The Archivist from above (Enemy._draw): a drowned monk, hooded, with too many arms and a book chained to him.
static func draw_it(e: Enemy) -> void:
	var w := _w()
	var r := e.r
	var P := Run.P.position
	var a := (P - e.position).angle()
	if not e.aggro: a = 0.0
	elif w.wrench >= 0: a = (at(MasterData.SLUICES[w.to].wheel) - e.position).angle()
	var d: float = w.dive
	var t := Run.time
	if d > .5:
		# his shadow, long and unsteady, with two lights in it
		var deep := Color(.01, .05, .09, .62)
		e.draw_set_transform(Vector2(sin(t * 1.7) * 5, cos(t * 1.3) * 4), a)
		for k in 7:
			var y := (k - 3) * r * .3
			var pts := PackedVector2Array()
			for q in 9: pts.append(Vector2(-r * .3 - q * r * .24, y * (1 + q * .1) + sin(t * 3 - q * .7 + k) * q * 2.6))
			e.draw_polyline(pts, Color(deep, .42), 9 - absf(k - 3), true)
		for k in 4: e.draw_circle(Vector2(-r * .22 * k, 0), r * (1.12 - .12 * k), Color(deep, .3))
		for sd in [-1, 1]: e.draw_circle(Vector2(r * .55, sd * r * .2), 4.5, Color(.55, .95, 1, .55 + .25 * sin(t * 4)))
		e.draw_set_transform(Vector2.ZERO)
		for k in 2:
			var u := fmod(t * .6 + k * .5, 1.0)
			e.draw_arc(Vector2.ZERO, r * (.9 + u), 0, TAU, 36, Color(.7, .92, 1, .3 * (1 - u)), 2, true)
		return
	var out: float = 1 - d
	var low := stranded()
	var limp: bool = e.stun > 0 or w.daze > 0 or not e.aggro
	var robe := Color("#bfe9ff") if e.frozen > 0 else Color("#6f7f9a") if e.stun > 0 else Color("#21424c")
	var skin := Color("#8fb5ac") if e.frozen <= 0 else Color("#d8f4ff")
	if w.under: for k in 3: e.draw_arc(Vector2.ZERO, r * (1.25 + .16 * k + .05 * sin(t * 5 + k)), 0, TAU, 40, Color(.85, .97, 1, .6 - .17 * k), 5 - k, true)
	else: e.draw_circle(Vector2(6, 11), r * 1.25, Color(0, 0, 0, .4))
	if low: for k in 6: e.draw_circle(Vector2.from_angle(k * 1.1 + 1) * r * (.9 + .3 * Effects.hh(k)), r * .34, Color(.35, .6, .68, .35))
	e.draw_set_transform(Vector2.ZERO, a, Vector2.ONE * (.82 + .18 * out))
	# the hem of his robe trails behind him in ribbons
	for k in 9:
		var y := (k - 4) * r * .25
		var pts := PackedVector2Array()
		for q in 7: pts.append(Vector2(-r * .35 - q * r * .2, y * (1 + q * .09) + (0.0 if limp else sin(t * 2.4 - q * .8 + k * 1.3) * q * 2)))
		e.draw_polyline(pts, robe.darkened(.25 + .12 * (k % 2)), 10 - absf(k - 4) * .8, true)
	# four long arms: up to send a wave, on the wheel, or loose
	var lift: float = clampf(w.act.t / MasterData.WAVE.warn, 0, 1) if up() and not w.act.sent else 0.0
	for k in 4:
		var sd: float = [-1.0, 1.0, -1.0, 1.0][k]
		var back: bool = k > 1
		var sh := Vector2(-r * .25 if back else r * .05, sd * r * .72)
		var hand := Vector2(r * (.35 if back else 1.0), sd * r * (1.5 if back else .95))
		if w.wrench >= 0: hand = Vector2(e.position.distance_to(at(MasterData.SLUICES[w.to].wheel)) / (.82 + .18 * out) - 22 + sin(t * 9 + k) * 4, sd * r * (.25 if back else .6))
		elif lift > 0: hand = Vector2(r * lerpf(1.0, -.2, lift), sd * r * lerpf(1.0, 1.85, lift))
		elif limp: hand = Vector2(r * (.2 if back else .8), sd * r * 1.25)
		else: hand += Vector2(sin(t * 2.1 + k * 1.7) * 6, cos(t * 1.7 + k) * 5)
		var elbow := (sh + hand) / 2 + Vector2(-r * .2, sd * r * .3)
		var arm := PackedVector2Array([sh, sh.lerp(elbow, .6), elbow.lerp(hand, .2), hand])
		e.draw_polyline(arm, robe.darkened(.4), 15, true)
		var up_ := Transform2D(a, Vector2.ONE * (.82 + .18 * out), 0, Vector2.ZERO)
		Hits.limb(up_ * arm, 7)
		Hits.round_(up_ * hand, 10)
		e.draw_polyline(arm, robe.lightened(.06), 10, true)
		e.draw_circle(hand, 7, skin.darkened(.25))
		for q in 3: e.draw_line(hand, hand + Vector2.from_angle((q - 1) * .5 + (hand - elbow).angle()) * 14, skin.darkened(.1), 3.5, true)
	e.draw_circle(Vector2(-r * .12, 0), r * .98, robe.darkened(.45))
	Hits.round_(Vector2(-r * .12, 0).rotated(a), r * .98 * (.82 + .18 * out))
	Hits.round_(Vector2(r * .3, 0).rotated(a), r * .5 * (.82 + .18 * out))
	e.draw_circle(Vector2(-r * .1, 0), r * .9, robe)
	for k in 5: e.draw_arc(Vector2(-r * .1, 0), r * (.28 + .13 * k), PI * .62, PI * 1.38, 16, robe.lightened(.08), 2, true)
	# the book on his back, chained
	e.draw_rect(Rect2(-r * .92, -r * .34, r * .5, r * .68), Color("#4a2a20"))
	e.draw_rect(Rect2(-r * .87, -r * .29, r * .4, r * .58), Color("#7a4632"))
	e.draw_circle(Vector2(-r * .67, 0), r * .09, Archive.BRASS)
	for sd in [-1, 1]:
		for q in 6: e.draw_circle(Vector2(-r * .62 + q * r * .2, sd * (r * .38 + q * r * .06)), 3, Archive.IRON)
	# what hangs from his face
	for k in 7:
		var y := (k - 3) * r * .13
		var pts := PackedVector2Array()
		for q in 6: pts.append(Vector2(r * .5 + q * r * .12, y * (1 + q * .22) + (0.0 if limp else sin(t * 3.4 - q + k * 1.9) * q * 1.5)))
		e.draw_polyline(pts, skin.darkened(.18 + .1 * (k % 2)), 6 - absf(k - 3) * .5, true)
	e.draw_circle(Vector2(r * .22, 0), r * .52, robe.darkened(.35))
	e.draw_circle(Vector2(r * .25, 0), r * .44, robe.lightened(.05))
	e.draw_circle(Vector2(r * .42, 0), r * .29, Color("#0a1518"))
	for sd in [-1, 1]: e.draw_circle(Vector2(r * .52, sd * r * .12), 4, Color(.55, .97, 1, .35 if limp else 1.0))
	e.draw_set_transform(Vector2.ZERO)
	if low:
		e.draw_arc(Vector2.ZERO, r * 1.5, 0, TAU, 56, Color("#ffd76a", .35 + .2 * sin(t * 5)), 3, true)
		if w.wrench >= 0: e.draw_arc(Vector2.ZERO, r * 1.5, -PI / 2, -PI / 2 + TAU * w.wrench / MasterData.WRENCH, 56, Color("#ff8a6a"), 6, true)


## Over everyone: his waves, and the word when he is stranded.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or not ArchiveMaster.here(): return
		var w := Archive.w
		for v in w.waves:
			var H: float = MasterData.WAVE.half
			var k: float = minf(1, v.gone / 60) * minf(1, (MasterData.WAVE.far - v.gone) / 160)
			var side: Vector2 = v.way.orthogonal()
			for layer in [[-46.0, Color(.1, .3, .45, .3)], [-30.0, Color(.16, .45, .62, .5)], [-15.0, Color(.35, .7, .85, .65)], [0.0, Color(.85, .97, 1, .9)]]:
				var front := PackedVector2Array()
				var rear := PackedVector2Array()
				for q in 17:
					var u := q / 8.0 - 1
					var bow: float = -26 * u * u + 4 * sin(u * 9 + Run.time * 9)
					front.append(v.p + side * u * H + v.way * (bow + layer[0] + 12))
					rear.append(v.p + side * u * H + v.way * (bow * 1.3 + layer[0] - 8 * (1 - u * u)))
				rear.reverse()
				front.append_array(rear)
				draw_colored_polygon(front, Color(layer[1], layer[1].a * k))
			for q in 10:
				var u := fmod(q * .618 + v.gone * .004, 1.0) * 2 - 1
				draw_circle(v.p + side * u * H + v.way * (18 - 26 * u * u + 8 * Effects.hh(q + floorf(v.gone / 25))), 3 + 3 * Effects.hh(q), Color(1, 1, 1, .75 * k))
		if Run.quiet or not ArchiveMaster.alive() or not ArchiveMaster.stranded() or not w.e.aggro: return
		Look.wtext(self, Look.BODY_BOLD, 15, tr(MasterData.STRANDED_WORD), w.e.position + Vector2(0, w.e.r + 40), Color("#ffd76a"))

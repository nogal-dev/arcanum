class_name Lances
## Your lances while they unfold (v0.176, docs/lanzas-orbes.md, numbers in LanceData, drawn by LanceFX): each element does something of its own to whoever is on
## its way. Run.LANCES holds them: {el, o (from where), way, side, L (how long this one is), wall (did something stop it), d (how far it has got), t, ended (when it
## got there, or -1), met, ...}. Creatures' lances are their own (Creatures.attack).
## Whoever is carried off has the meta "borne" ({w, kind, ...}) and does nothing meanwhile.

const FAST := 1150.0
static var _count := 0


## `a`: its angle; `off`: how far to one side it starts; `k`: how much of its damage; `aim`: how far away you aim.
static func open(el: String, a: float, off: float, L: float, half: float, base: float, mods: Dictionary, k: float, aim: float) -> Dictionary:
	var d: Dictionary = LanceData.KINDS[el]
	var way := Vector2.from_angle(a)
	var w := {"el": el, "way": way, "side": way.orthogonal() * -1, "o": mods.get("born", Run.P.position), "L": L, "half": half, "d": 0.0, "t": 0.0, "k": k, "base": base, "mods": mods, "met": [], "out": [],
		"n": 0, "ended": -1.0, "wall": false, "tier": int(mods.get("tier", 0)), "seed": randi() % 1000, "storey": Storeys.yours_now() if Storeys.on() else -1, "again": [], "v": LanceData.LONG / (d.reach - (d.from if el == "sand" else 0.0)) * (1 + mods.speed), "s": {}}
	w.o += w.side * off
	w.first = way
	w.when = {}
	w.id = _count
	_count += 1
	# (with the Seeking rune, from one enemy to the next: Seeker)
	if mods.get("runes", []).has("seeking"): Seeker.plan(w, L)
	if w.has("path"):
		_ready_for(w, d)
		w.life = 99.0
		Run.LANCES.append(w)
		return w
	if el in LanceData.TIPS: w.L = minf(L, maxf(LanceData.LEAST, aim + 18))
	# walls, trees and boulders stop it, as they do every other magic
	var free := _free(w.o, way, w.L, w.storey)
	w.wall = free < w.L
	# (what isn't a creature is reached as ever, although it stands in a wall or behind something)
	w.far = maxf(free + 60, minf(w.L, 260 * (1 + mods.range))) if w.wall else w.L
	w.L = free
	match el:
		"fire":
			# (it goes through the middle just where you aim, or where the first of them is)
			var on := _on_way(w)
			var to: float = _far(w, on[0]) if not on.is_empty() else clampf(aim, LanceData.LEAST, L)
			w.half_wave = maxf(to, 70) / maxf(1, roundf(to / d.half))
			w.turn = 1.0 if w.seed % 2 else -1.0
		"wind":
			var on := _on_way(w)
			if not on.is_empty():
				w.L = minf(w.L, _far(w, on[mini(on.size(), LanceData.MOST) - 1]) + 24)
				w.wall = false
		"light": if w.L > 60: w.L -= 14      # (it stands before the wall, not in it)
	_ready_for(w, d)
	w.life = d.reach / minf(1, 1 + mods.speed) + d.get("back", 0.0) + d.after
	Run.LANCES.append(w)
	return w


static func _ready_for(w: Dictionary, _d: Dictionary) -> void:
	match w.el:
		"fire", "steam": w.s = {"ticks": {}}
		"lightning": w.s = {"signs": {}, "pairs": null, "odd": null, "burst": []}
		"steel": w.s = {"body": null, "hot": -9.0}
		"plant": w.s = {"dosed": {}}
		"frost": w.s = {"on": null}
		"sand": w.s = {"in": [], "spat": []}


static func _free(o: Vector2, way: Vector2, L: float, storey: int) -> float:
	var at := 16.0
	while at < L:
		if Run.zone.blocks_magic(o + way * at, 6, storey): return maxf(20, at - 4)
		at += 9
	return L


static func _far(w: Dictionary, e: Node2D) -> float: return Seeker.far(w, e.position) if w.has("path") else (e.position - w.o).dot(w.way)
## The point `s` along it and `off` to one side; which way it goes there; and when it was there (or will be).
static func at(w: Dictionary, s: float, off := 0.0) -> Vector2:
	if not w.has("path"): return w.o + w.way * s + w.side * off
	return Seeker.at(w, s) + (Seeker.dir(w, s).orthogonal() * -off if off != 0 else Vector2.ZERO)
static func dir(w: Dictionary, s: float) -> Vector2: return Seeker.dir(w, s) if w.has("path") else w.way
static func when(w: Dictionary, s: float) -> float:
	return Seeker.when(w, s) if w.has("path") else (LanceData.KINDS.sand.from if w.el == "sand" else 0.0) + s / w.v
## Is somebody on that stretch of it?
static func _on_it(w: Dictionary, e: Enemy, half: float, a: float, b: float) -> bool:
	if w.has("path"): return Seeker.on(w, e, half, a, b)
	var p := at(w, a)
	var q := at(w, b)
	return Hits.along(e, p.x, p.y, q.x, q.y, half) >= 0
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == ""
static func tip(w: Dictionary) -> Vector2: return Seeker.tip(w) if w.has("path") else w.o + w.way * w.d
static func end(w: Dictionary) -> Vector2: return at(w, w.L)
static func _on_way(w: Dictionary) -> Array:
	var to := end(w)
	return Spells._line_hits(w.o.x, w.o.y, to.x, to.y, w.half).filter(func(e): return e.trouble == "")


## Fire's dragon, `d` along: from side to side of the straight line.
static func snake(w: Dictionary, d: float) -> Vector2:
	if w.has("path"): return Seeker.at(w, d)
	return w.o + w.way * d + w.side * w.turn * sin(PI * d / w.half_wave) * LanceData.KINDS.fire.sway * smoothstep(0, 110, d)


## How hard this blow is, before its element: which of them it is, in the order it goes through them.
static func _hard(j: int) -> float:
	return (1.25 if j == 0 and Rules.mile("lance", "Thrust") else 1.0) * (1 + .15 * j if Rules.mile("lance", "Skewer") else 1.0)


## Your blow on one of them. The first is a hit like any other; those after it leave nothing and set nothing off.
static func _hit(w: Dictionary, e: Enemy, share: float) -> void:
	if not _here(e): return
	var first: bool = not w.out.has(e)
	var o := {"form": "lance", "fly": w.way}
	if first: w.out.append(e)
	else: o.merge({"again": true, "no_proc": true, "no_status": true})
	Combat.hit_enemy(e, w.base * w.k * share, w.el, w.mods, o)


static func update(dt: float) -> void:
	Poison.update(dt)
	for w in Run.LANCES:
		w.t += dt
		Storeys.acting = w.storey
		Run.fx_ctx = Spells.ctx_of(w)
		_on(w, dt)
		_go(w, dt)
		for a in w.again: if w.t >= a[0] and not a.has("done"):
			a.append("done")
			_echo(w, a[1])
	Storeys.acting = -1
	Run.fx_ctx = {}
	for w in Run.LANCES: if w.t >= w.life: _over(w)
	Run.LANCES = Run.LANCES.filter(func(w): return w.t < w.life)


## It gets farther, and reaches whoever is there.
static func _on(w: Dictionary, dt: float) -> void:
	if w.ended >= 0: return
	var d: Dictionary = LanceData.KINDS[w.el]
	if w.el == "sand" and w.t < d.from: return
	var from: float = w.d
	if w.has("path"): Seeker.step(w, dt)
	else: w.d = minf(w.L, w.d + w.v * dt)
	var last: bool = w.d >= w.L and w.get("hold", 0.0) <= 0
	if w.d >= w.L and w.get("wall", false) and not w.has("marked"):
		w.marked = true
		MagicMarks.hit(w.el, end(w), dir(w, w.L), 1.25)
	var on: Array
	if w.el == "fire":
		var head := snake(w, w.d)
		var mid := snake(w, (from + w.d) / 2)
		var r: float = d.mouth + 3 * w.n
		on = Run.E.filter(func(e): return e.hp > 0 and Storeys.reaches(Storeys.yours_now(), e) and (Hits.touch(e, head.x, head.y, r) or Hits.touch(e, mid.x, mid.y, r)))
	elif w.has("path"): on = Seeker.through(w, from, 8.0 if w.el == "sand" else w.half)
	else:
		# (earth's fangs come up a little behind its crack)
		var to := end(w)
		on = Spells._line_hits(w.o.x, w.o.y, to.x, to.y, d.mouth if w.el == "sand" else w.half, from, w.d, w.L)
	if last and w.far > w.L:
		var a: Vector2 = at(w, maxf(0, w.L - 20)) if w.has("path") else w.o
		var b := at(w, w.far)
		on += Spells._line_hits(a.x, a.y, b.x, b.y, w.half).filter(func(e): return e.trouble != "")
	for e in on:
		if w.met.has(e) or e.yielded != "" or (w.has("path") and w.n >= LanceData.MOST): continue
		w.met.append(e)
		w.when[e] = w.t
		if e.trouble != "":
			_hit(w, e, d.get("hit", 1.15))
			continue
		_met(w, e, w.n)
		w.n += 1
		if w.n >= LanceData.MOST and not w.has("path"):
			# (it goes no farther than the fifth)
			w.L = w.d
			w.wall = false
			last = true
			break
	if last: _there(w)


static func _met(w: Dictionary, e: Enemy, j: int) -> void:
	var d: Dictionary = LanceData.KINDS[w.el]
	var m := _hard(j)
	match w.el:
		"fire":
			_hit(w, e, (d.hit + d.more * j) * m)
			w.bit = w.t
		"steel":
			var s := stage(w, _far(w, e))
			_hit(w, e, d.by[s] * m)
		"plant":
			# (it no longer holds them: that is for the others)
			var was: float = e.st.plant
			_hit(w, e, d.hit * m)
			if is_instance_valid(e) and was <= 0: e.st.plant = 0.0
			if w.has("path"):
				if not w.s.has("rings"): w.s.rings = []
				w.s.rings.append([e.position, _far(w, e), e.r, (-w.way as Vector2).angle()])
		_: _hit(w, e, d.hit * m)
	if j == 0 and Rules.mile("lance", "Impale") and _here(e): Combat.stun_e(e, .6)
	if not _here(e): return
	match w.el:
		"earth":
			Combat.stun_e(e, d.stun)
			var s: Vector2 = w.side * (1 if (e.position - at(w, minf(_far(w, e), w.d))).dot(w.side) > 0 else -1) * 130
			# (where its way breaks, out of the corner)
			if w.has("path") and w.passed < w.turns.size() and w.turns[w.passed].s < w.d + 30: s = -Vector2.from_angle(w.turns[w.passed].a1).slide(w.way).normalized() * 130
			Combat.shove(e, s.x, s.y)
		"water": _bear(w, e, "tip", {"i": j}, Crash.FAIR)
		"wind": _bear(w, e, "hook", {"i": j, "from": _far(w, e)}, Crash.FAIR)
		"dark": Umbra.nail(e, d.nail)
		"lightning": w.s.signs[e] = 1 if j % 2 == 0 else -1
		"frost": if w.s.on == null and _bear(w, e, "tip", {"i": 0}, Crash.HARD): w.s.on = e
		"sand":
			if e.tier != "boss" and w.s.in.size() < d.eats and not e.has_meta("borne"):
				w.s.in.append(e)
				e.set_meta("borne", {"w": w, "kind": "in", "half": _half(w, e)})
				Novas.cut(e)


## Carried off by it. A master isn't; a strong one, half the way.
static func _bear(w: Dictionary, e: Enemy, kind: String, more: Dictionary, crash: float) -> bool:
	if e.tier == "boss" or e.has_meta("borne") or e.trouble != "": return false
	var m := {"w": w, "kind": kind, "half": _half(w, e)}
	m.merge(more, true)
	e.set_meta("borne", m)
	Novas.cut(e)
	Crash.fling(e, crash, w)
	return true
static func _half(w: Dictionary, e: Enemy) -> float: return INF if e.tier == "normal" else (_far(w, e) + w.L) / 2


## It is there.
static func _there(w: Dictionary) -> void:
	var d: Dictionary = LanceData.KINDS[w.el]
	w.ended = w.t
	w.d = w.L
	w.life = w.t + d.get("back", 0.0) + d.after
	var at := end(w)
	Sight.noise(at, w.el)
	Spells.trail(w.el, w.mods, at.x, at.y)
	if not w.met.is_empty() and is_instance_valid(w.met[-1]): Spells.step_by(w.mods, w.met[-1])
	if Rules.mile("lance", "Recall"): w.again.append([w.t + .15, .7])
	if Rules.mile("lance", "Linger"): w.again.append([w.t + 1, .5])
	for a in w.again: w.life = maxf(w.life, a[0] + .3)
	match w.el:
		"fire": if w.has("path"): w.bit = w.t + .1
		"water":
			for e in w.met: if _borne_by(e, w):
				_drop(e)
				var v: Vector2 = w.way * (190 if w.wall else 40)
				e.kx = v.x
				e.ky = v.y
				Crash.fling(e, Crash.FAIR, w)
		"frost":
			var e = w.s.on
			if is_instance_valid(e) and _borne_by(e, w):
				if w.wall and e.has_meta("hurled"): Crash.blow(e, Crash.HARD)
				_drop(e)
				e.kx = 0
				e.ky = 0
				Combat.freeze_e(e, d.wall if w.wall else d.end)
				w.s.set = w.t
			Sound.play("hit_frost", at)
		"steel": _stick(w)
		"light":
			Flames.stand(at, w.way, w.base * w.k, w.mods)
			Sound.play("hit_light", at)
			for e in Run.enemies_near(at.x, at.y, d.round): if e.trouble == "": _hit(w, e, d.flash)


static func _borne_by(e, w: Dictionary) -> bool: return is_instance_valid(e) and e.hp > 0 and e.has_meta("borne") and is_same(e.get_meta("borne").w, w)
static func _drop(e: Enemy) -> void:
	e.remove_meta("borne")
	if e.sunk and e.has_meta("eaten"):
		e.sunk = false
		e.show()
		e.remove_meta("eaten")


static func _go(w: Dictionary, dt: float) -> void:
	var d: Dictionary = LanceData.KINDS[w.el]
	var since: float = w.t - w.ended if w.ended >= 0 else -1.0
	match w.el:
		"fire":
			for e in Run.E:
				if e.trouble != "" or not _here(e) or w.t - w.s.ticks.get(e, -9.0) < d.tick or not Storeys.reaches(Storeys.yours_now(), e) or not _burnt(w, e): continue
				w.s.ticks[e] = w.t
				Combat.hit_enemy(e, w.base * w.k * d.stay, "fire", Spells.lingering(w.mods), {"form": "lance", "no_proc": true, "again": true})
		"lightning": _poles(w, d)
		"steel":
			if since < 0: return
			if w.t - w.s.hot > .3 and _heated(w): w.s.hot = w.t
			if w.s.body != null and is_instance_valid(w.s.body):
				w.s.body.set_meta("hot", w.t - w.s.hot < LanceData.HOT and w.s.hot > 0)
				if since > d.stand: w.s.body.queue_free()
		"plant":
			if since > d.stay: return
			for e in Run.E:
				if e.trouble != "" or not _here(e) or w.t - w.s.dosed.get(e, -9.0) < 1 or not Storeys.reaches(Storeys.yours_now(), e) or not _on_it(w, e, d.wide, 0, w.d): continue
				w.s.dosed[e] = w.t
				Poison.dose(e, w.base * w.k * d.dose * (1 + w.mods.dmg), d.doses)
		"sand": _spit(w, d, since)
		"steam":
			if since < 0 or since > d.open: return
			var half := wide(w)
			for e in Run.E:
				if e.trouble != "" or not _here(e) or not Storeys.reaches(Storeys.yours_now(), e): continue
				var n: Array = w.s.ticks.get(e, [0, w.ended if w.met.has(e) else -9.0])
				if n[0] >= d.times or w.t - n[1] < d.every - .01 or not _on_it(w, e, half, 20, w.L): continue
				w.s.ticks[e] = [n[0] + 1, w.t]
				Combat.hit_enemy(e, w.base * w.k * d.stay, "steam", Spells.lingering(w.mods), {"form": "lance", "no_proc": true, "again": true})


## Is it on ground that the dragon has set alight?
static func _burnt(w: Dictionary, e: Enemy) -> bool:
	var burn: float = LanceData.KINDS.fire.burn
	if w.t > when(w, w.d) + burn + 1.2: return false
	var x := _far(w, e)
	if at(w, x).distance_to(e.position) > 110: return false
	for i in 9:
		var s := x + (i - 4) * 12.0
		if s < 10 or s > w.d or w.t - when(w, s) > burn: continue
		var p := snake(w, s)
		if Hits.touch(e, p.x, p.y, 9): return true
	return false


## (Steam) Half as wide as it is now.
static func wide(w: Dictionary) -> float:
	var d: Dictionary = LanceData.KINDS.steam
	return lerpf(d.from, d.to, clampf((w.t - w.ended) / d.open, 0, 1)) if w.ended >= 0 else d.from


## (Steel) How many circles it has been through, this far along.
static func stage(w: Dictionary, s: float) -> int:
	if w.has("path"): return w.stage
	return clampi(int(s / LanceData.KINDS.steel.every), 0, 3)


# ---- lightning

## (slowed by the Inversion rune, they are pulled together that much later)
static func _late(w: Dictionary) -> float: return maxf(0, w.ended - LanceData.KINDS[w.el].reach)

static func _poles(w: Dictionary, d: Dictionary) -> void:
	if w.ended < 0 or w.t - _late(w) < d.pull: return
	if w.s.pairs == null:
		w.s.pairs = []
		var on: Array = w.met.filter(func(e): return _here(e) and e.trouble == "" and not e.has_meta("borne"))
		for i in range(0, on.size() - 1, 2):
			var a: Enemy = on[i]
			var b: Enemy = on[i + 1]
			# (who gives way: a master never, a strong one half as much)
			var wa: float = {"normal": 1.0, "elite": .5, "boss": 0.0}[a.tier]
			var wb: float = {"normal": 1.0, "elite": .5, "boss": 0.0}[b.tier]
			w.s.pairs.append([a, b])
			if wa + wb <= 0: continue
			var u := a.position.direction_to(b.position)
			var room := maxf(0, a.position.distance_to(b.position) - a.r - b.r)
			for q: Array in [[a, u, wa], [b, -u, wb]]:
				if q[2] > 0:
					_bear(w, q[0], "pole", {"from": q[0].position, "to": q[0].position + q[1] * room * q[2] / (wa + wb)}, 0.0)
					q[0].remove_meta("hurled")
		if on.size() % 2: _alone(w, on[-1], d)
	if w.t - _late(w) >= d.meet and not w.s.has("met"):
		w.s.met = true
		for q in w.s.pairs:
			var at := []
			for e in q:
				if not _here(e): continue
				at.append(e.position)
				if _borne_by(e, w): _drop(e)
				e.kx = 0
				e.ky = 0
				_hit(w, e, d.clash)
			if not at.is_empty(): w.s.burst.append([at.reduce(func(a, b): return a + b) / at.size(), w.t])
		if not w.s.pairs.is_empty(): Sound.play("hit_lightning", end(w))


## With nobody to crash against: at the nearest wall, rock or tree, as a rubbed balloon.
static func _alone(w: Dictionary, e: Enemy, d: Dictionary) -> void:
	var to := _solid(e, d) if e.tier != "boss" else Vector2.INF
	if to == Vector2.INF:
		_hit(w, e, d.clash)
		w.s.burst.append([e.position, w.t])
		return
	w.s.odd = [e, to]
	if e.tier != "normal":
		# (half the way: it doesn't get there, and the spark falls on it)
		to = e.position.lerp(to, .5)
		_hit(w, e, d.clash)
	if _here(e): _bear(w, e, "fly", {"to": to, "till": w.t + .55}, Crash.HARD)


static func _solid(e: Enemy, d: Dictionary) -> Vector2:
	var best := Vector2.INF
	var far: float = d.alone + e.r
	# (your own blade, stuck there, draws it from farther)
	for o in Run.LANCES:
		if o.el != "steel" or o.s.body == null or not is_instance_valid(o.s.body): continue
		var p := Geometry2D.get_closest_point_to_segment(e.position, end(o), foot(o))
		if p.distance_to(e.position) < d.iron + e.r: return p
	for i in 24:
		var u := Vector2.from_angle(i * TAU / 24)
		var at := e.r
		while at < far:
			if Run.zone.blocks_magic(e.position + u * at, 6, e.storey):
				far = at
				best = e.position + u * (at + 12)
				break
			at += 9
	return best


# ---- steel

## The end of the blade that isn't stuck.
static func foot(w: Dictionary) -> Vector2: return end(w) - w.way * minf(LanceData.KINDS.steel.long[stage(w, w.L)], w.L)


## Its blade stands there a while, for them to be thrown against. You walk through it.
static func _stick(w: Dictionary) -> void:
	Sound.play("hit_steel", end(w))
	Run.shake = maxf(Run.shake, .12)
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(maxi(0, w.storey))
	b.set_meta("edge", true)
	var s := CollisionShape2D.new()
	var c := RectangleShape2D.new()
	c.size = Vector2(end(w).distance_to(foot(w)), 9)
	s.shape = c
	b.add_child(s)
	b.position = (end(w) + foot(w)) / 2
	b.rotation = w.way.angle()
	Run.zone.add_child(b)
	b.add_collision_exception_with(Run.P)
	w.s.body = b


## Does any fire of yours touch it? It glows red for a while.
static func _heated(w: Dictionary) -> bool:
	var a := end(w)
	var b := foot(w)
	var near := func(p: Vector2, r: float) -> bool: return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < r
	for p in Run.PR: if p.team == "player" and p.el == "fire" and near.call(Vector2(p.x, p.y), p.r + 10): return true
	for o in Run.LANCES: if o.el == "fire" and o.ended < 0 and near.call(snake(o, o.d), LanceData.KINDS.fire.mouth): return true
	for o in Run.NOVAS: if o.el == "fire" and near.call(Vector2(o.x, o.y), o.r): return true
	for o in Run.SPRUNG: if o.el == "fire" and o.mine and near.call(Vector2(o.x, o.y), o.R): return true
	return false


# ---- sand

static func _spit(w: Dictionary, d: Dictionary, since: float) -> void:
	# a strong one gets out half way
	for e in w.s.in.duplicate():
		if not _here(e) or not _borne_by(e, w):
			w.s.in.erase(e)
			if is_instance_valid(e) and e.has_meta("eaten"): _drop(e)
		elif w.d >= e.get_meta("borne").half and since < 0:
			w.s.in.erase(e)
			_out(w, e, tip(w), w.side * (40 if w.seed % 2 else -40))
	if since < d.spit + w.s.spat.size() * .1 or w.s.in.is_empty(): return
	var e: Enemy = w.s.in.pop_front()
	var i: int = w.s.spat.size()
	w.s.spat.append(e)
	_out(w, e, end(w), (w.way * [-.9, -.55, .8][i] + w.side * [.85, -1.0, .6][i]) * 58)


static func _out(w: Dictionary, e: Enemy, from: Vector2, off: Vector2) -> void:
	_drop(e)
	# (somewhere it can stand: there, or back along the way it came)
	var back := 0.0
	var to := from + off
	while Run.zone.bad_step(to, e.r, e.storey, Tide.swims(e)) and back < w.L:
		back += 14
		to = from - w.way * back + off * maxf(0, 1 - back / 60)
	e.position = from - w.way * back
	e.set_meta("aloft", [Run.time, Run.time + .34, 1.0, 1 if off.x > 0 else -1])
	e.set_meta("borne", {"w": w, "kind": "out", "from": e.position, "to": to, "t": Run.time})


## Half buried: it can attack, and not walk.
static func buried(e: Body) -> bool: return e.has_meta("buried") and Run.time < e.get_meta("buried")


# ---- whoever it carries

## (Creatures.update) True while it can do nothing for itself.
static func borne(e: Enemy, dt: float, zone: Zone) -> bool:
	var m: Dictionary = e.get_meta("borne")
	if m.has("chain"): return Chains.borne(e, m, dt, zone)
	if m.has("wave"): return Waves.borne(e, m, dt, zone)
	if m.has("pit"): return Traps.borne(e, m, zone)
	var w: Dictionary = m.w
	if e.hp <= 0 or not Run.LANCES.any(func(o): return is_same(o, w)):
		_drop(e)
		return false
	var to := e.position
	match m.kind:
		"in":
			if not e.has_meta("eaten"):
				e.set_meta("eaten", true)
				e.sunk = true
				e.hide()
			e.position = tip(w)
			return true
		"out":
			var q := clampf((Run.time - m.t) / .34, 0, 1)
			e.position = m.from.lerp(m.to, 1 - pow(1 - q, 2.0))
			if q >= 1:
				_drop(e)
				e.remove_meta("aloft")
				var s: float = LanceData.KINDS.sand.buried * Combat.control(e, "root")
				e.set_meta("buried", Run.time + s)
				e.clutched = Run.time + s
			return true
		"tip":
			if w.d >= m.half: return _let_go(e, w.way * 60)
			to = tip(w) + w.side * [0, 20, -20, 10, -10][m.i] + w.way * ([10, 0, 0, 24, 24][m.i] if w.el == "water" else 2.0)
		"hook":
			var back := pull(w)
			if back < 0 or back > m.from: to = e.position
			elif w.t - w.ended >= LanceData.KINDS.wind.back or (m.half < INF and back < m.from / 2): return _let_go(e, -dir(w, maxf(0, back)) * 40)
			else: to = at(w, maxf(back, LanceData.KINDS.wind.near + m.i * 16), [0, 14, -14, 20, -20][m.i])
		"pole":
			var d: Dictionary = LanceData.KINDS.lightning
			to = m.from.lerp(m.to, pow(clampf((w.t - _late(w) - d.pull) / (d.meet - d.pull), 0, 1), 1.8))
		"fly":
			to = e.position + e.position.direction_to(m.to) * 900 * dt
			if w.t > m.till or e.position.distance_to(m.to) < 14: return _let_go(e, Vector2.ZERO)
	var v := ((to - e.position) / maxf(dt, .001)).limit_length(FAST)
	e.kx = v.x
	e.ky = v.y
	var h = e.get_meta("hurled") if e.has_meta("hurled") else null
	# (waiting, or only starting, it can't crash yet)
	var flung: bool = h != null and v.length() > Crash.SLOW + 20
	if h != null and not flung: e.remove_meta("hurled")
	if flung: h[0] = Run.time
	e.move(dt, Vector2.ZERO, zone)
	if h != null and not flung: e.set_meta("hurled", h)
	if flung and not e.has_meta("hurled") and e.hp > 0 and e.has_meta("borne"):
		# (it has crashed: there it stays)
		if m.kind == "fly": Combat.stun_e(e, LanceData.KINDS.lightning.stick)
		if w.el != "frost": return _let_go(e, Vector2.ZERO)
	return true


static func _let_go(e: Enemy, v: Vector2) -> bool:
	_drop(e)
	e.kx = v.x
	e.ky = v.y
	return true


## (Wind) How far along the hook is on its way back; -1 while it is still going out.
static func pull(w: Dictionary) -> float:
	if w.ended < 0: return -1.0
	var q := clampf((w.t - w.ended) / LanceData.KINDS.wind.back, 0, 1)
	return lerpf(w.L, LanceData.KINDS.wind.near, q * q * (3 - 2 * q))


# ---- again, and over

## (Recall, Linger) All along its line once more, weaker.
static func _echo(w: Dictionary, share: float) -> void:
	var to := end(w)
	if w.has("path"): for i in int(w.L / 36):
		var a := at(w, i * 36 + 24)
		var b := at(w, minf(w.L, i * 36 + 64))
		Run.line(a.x, a.y, b.x, b.y, OrbFX.inks(w.el)[1], w.half * .5, .25)
	else: Run.line(w.o.x + w.way.x * 24, w.o.y + w.way.y * 24, to.x, to.y, OrbFX.inks(w.el)[1], w.half * .5, .25)
	var on: Array = Run.E.filter(func(e): return e.hp > 0 and Storeys.reaches(Storeys.yours_now(), e) and _on_it(w, e, w.half, 0, w.L)) if w.has("path") else Spells._line_hits(w.o.x, w.o.y, to.x, to.y, w.half)
	for e in on.slice(0, LanceData.MOST):
		var d: Dictionary = LanceData.KINDS[w.el]
		Combat.hit_enemy(e, w.base * w.k * share * (d.by[stage(w, _far(w, e))] if w.el == "steel" else d.hit), w.el, w.mods, {"form": "lance", "no_proc": true})


static func _over(w: Dictionary) -> void:
	if w.el == "steel" and w.s.body != null and is_instance_valid(w.s.body): w.s.body.queue_free()
	for e in w.met: if _borne_by(e, w): _drop(e)

class_name Waves
## Your waves while they go along the ground (v0.211, docs/olas.md, numbers in WaveData, drawn by WaveFX): each element does something of its own to what it goes over.
## Run.WAVES holds them: {el, o, a (which way it goes now), pts ([[where, which way, how much room to the left, to the right], ...], one each STEP), d (how far its front is), L, t, ended, half,
## met, s (its own), ...}. Creatures' waves, and the small ones other spells throw, are still Run.WV.
## Whoever it carries has the meta "borne" ({wave: true, w, kind, ...}).

static var aim := Vector2.ZERO      # (where you aim just now: GameWorld says so)
static var _was := [false, false, false, false]
static var _eaten := [false, false, false, false]
static var _cast := 0


static func wipe(list := []) -> void:
	_was = [false, false, false, false]
	_eaten = [false, false, false, false]
	for w in list: if w.s.get("ghost") != null and is_instance_valid(w.s.ghost): w.s.ghost.free()
	if Run != null and is_instance_valid(Run.P): Run.P.ride = {}


static func K(el: String) -> Dictionary: return WaveData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("wave", n)
static func rune(w: Dictionary, id: String) -> bool: return w.mods.get("runes", []).has(id)
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == ""


# ---------- casting it

static func cast(el: String, base: float, mods: Dictionary, to: Vector2) -> void:
	var P := Run.P
	var fan := M("Fan")
	var k := .6 if fan and not Rules.merged("wave", 14) else 1.0
	var wm := mods.duplicate()
	wm.speed = (1 + mods.speed) * (1.4 if M("Swift wave") else 1.0) - 1
	wm.statusDur = mods.statusDur + (1 if M("Erode") else 0)
	var a := (to - P.position).angle()
	_cast += 1
	var id := _cast
	# (one dune at a time, and one bank of fog)
	if el in ["sand", "steam"]: for w in Run.WAVES: if w.el == el and w.id != id and not (Run.time - w.at < .05): _end(w)
	var send := func():
		for da in ([-.5, 0.0, .5] if fan else [0.0]): open(el, mods.get("at", Run.P.position), a + da, base * k, wm, {"id": id})
	send.call()
	if M("Double"): Run.after(.3, send)


static func open(el: String, o: Vector2, a: float, base: float, mods: Dictionary, more := {}) -> Dictionary:
	var d := K(el)
	var w := {"el": el, "o": o, "a": a, "a0": a, "pts": [], "d": WaveData.START, "L": WaveData.LONG * (1 + mods.range), "t": 0.0, "ended": -1.0, "wall": false, "base": base, "mods": mods, "at": Run.time,
		"half": d.half * (1 + mods.area) * (1.3 if M("Broad") else 1.0), "tier": int(mods.get("tier", 0)), "seed": randi() % 1000, "met": {}, "slot": int(mods.get("slot", -1)), "id": 0, "back": false,
		"storey": Storeys.yours_now() if Storeys.on() else -1, "v": 0.0, "wait": 0.0, "last": null, "s": {}}
	w.merge(more, true)
	if el == "light" and not w.back: w.d = -d.behind
	if el == "steel": w.wait = d.forge * (.35 if w.back else 1.0)
	match el:
		"fire": w.s = {"in": {}, "burnt": {}}
		"water": w.s = {"carry": [], "ride": false}
		"lightning": w.s = {"rows": [], "next": 0}
		"steel": w.s = {"kill": -9.0, "sparks": []}
		"plant": w.s = {"p": o + Vector2.from_angle(a) * WaveData.START, "b": Basis.IDENTITY, "on": [], "ticks": {}, "burst": -1.0, "knocks": [], "trail": [], "had": {}, "was": {}}
		"frost": w.s = {"melt": -1.0, "sunk": {}, "tracks": [], "last": {}}
		"sand": w.s = {"stop": -1.0, "slid": {}}
		"steam": w.s = {"p": o + Vector2.from_angle(a) * 6, "ticks": {}, "ghost": null, "seen": o, "out": -1.0, "v": 0.0}
		"light": w.s = {"healed": {}}
		"dark": w.s = {}
	w.v = (w.L - w.d) / d.reach * (1 + mods.speed) if el != "plant" else d.fast * (1 + mods.speed)
	w.pts.append(_sample(w, w.o + Vector2.from_angle(a) * minf(0, w.d), a, null))
	w.from = minf(0, w.d)
	while w.from + w.pts.size() * WaveData.STEP <= w.d: _grow(w)
	Run.WAVES.append(w)
	return w


# ---------- its way

## One step of it: where, which way, and how far it can spread to either side before a wall.
static func _sample(w: Dictionary, p: Vector2, a: float, before) -> Array:
	var side := Vector2.from_angle(a).orthogonal()
	var most: float = w.half * 1.1
	var out := [p, a, most, most]
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var far := most
		var q := 10.0
		while q < most:
			if Run.zone.blocks_magic(p + side * s * q, 6, w.storey):
				far = maxf(q - 4, w.half * WaveData.LEAST)
				break
			q += 10
		if before != null: far = clampf(far, before[2 + i] - 7, before[2 + i] + 4)
		out[2 + i] = far
	return out


static func _grow(w: Dictionary) -> void:
	var q: Array = w.pts[-1]
	w.pts.append(_sample(w, q[0] + Vector2.from_angle(w.a) * WaveData.STEP, w.a, q))


## Where it is `s` along it and `off` to one side (to your right as it goes), squeezed by whatever closes it in; and which way it goes there.
static func at(w: Dictionary, s: float, off := 0.0) -> Vector2:
	var x: float = (s - w.from) / WaveData.STEP
	var n: int = w.pts.size()
	var i := clampi(int(x), 0, n - 1)
	var q: Array = w.pts[i]
	var f := x - i
	if i < n - 1 and f > 0:
		var r: Array = w.pts[i + 1]
		var u := Vector2.from_angle(lerp_angle(q[1], r[1], f))
		return q[0].lerp(r[0], f) + u.orthogonal() * off * _room(w, lerpf(q[2], r[2], f), lerpf(q[3], r[3], f), off)
	var v := Vector2.from_angle(q[1])
	return q[0] + v * f * WaveData.STEP + v.orthogonal() * off * _room(w, q[2], q[3], off)
static func _room(w: Dictionary, l: float, r: float, off: float) -> float: return minf(1, (l if off < 0 else r) / maxf(1, w.half * 1.1)) 
static func dir(w: Dictionary, s: float) -> Vector2:
	return Vector2.from_angle(w.pts[clampi(int((s - w.from) / WaveData.STEP), 0, w.pts.size() - 1)][1])
static func tip(w: Dictionary) -> Vector2: return at(w, w.d)


## Where a point is along its way: [how far along, how far to one side as if nothing squeezed it], or [] if it is nowhere near.
static func place(w: Dictionary, p: Vector2, pad := 60.0) -> Array:
	var best := -1
	var near := INF
	for i in range(0, w.pts.size(), 3):
		var k: float = p.distance_squared_to(w.pts[i][0])
		if k < near:
			near = k
			best = i
	if best < 0 or near > pow(w.half * 1.3 + pad, 2): return []
	for i in range(maxi(0, best - 3), mini(w.pts.size(), best + 4)):
		var k: float = p.distance_squared_to(w.pts[i][0])
		if k < near:
			near = k
			best = i
	var q: Array = w.pts[best]
	var v := Vector2.from_angle(q[1])
	var u: Vector2 = p - q[0]
	var off := u.dot(v.orthogonal())
	return [w.from + best * WaveData.STEP + u.dot(v), off / maxf(.05, _room(w, q[2], q[3], off))]


## How wide it is there (earth's widens; so do all with Tsunami).
static func half(w: Dictionary, s: float) -> float:
	var u := clampf(s / w.L, 0, 1)
	var h: float = w.half * (1 + .5 * u if M("Tsunami") and w.el != "earth" else 1.0)
	return h * lerpf(K("earth").from, 1, pow(u, .8)) * (1.2 if M("Tsunami") else 1.0) if w.el == "earth" else h


## What stops it: a wall, and for water also any step, drop or ground you couldn't stand on.
static func _stops(w: Dictionary, p: Vector2, ahead: Vector2) -> bool:
	if Run.zone.blocks_magic(ahead, 6, w.storey): return true
	if w.el != "water": return false
	return Run.zone.bad_step(ahead, 9.0, w.storey, true) or Heights.step(Run.zone, p, ahead) != 0 or Heights.in_void(Run.zone, ahead) or Spire.gate(Run.zone, p, p.direction_to(ahead) * 100, .1, 9, false).length() < 50


## It bends: wind, to where you aim; with Seeking, toward the nearest.
static func _steer(w: Dictionary, gone: float) -> void:
	var to = null
	var most: float = gone / WaveData.SEEK.bend
	var p := tip(w)
	if rune(w, "seeking"):
		var e := _sought(w, p)
		if e != null: to = e.position
	elif w.el == "wind" and not w.back:
		if aim.distance_to(p) > 50 and w.d > 30: to = aim
		most = minf(most, K("wind").turn * gone / maxf(1, w.v))
	if to != null: w.a = rotate_toward(w.a, p.angle_to_point(to), most)


static func _sought(w: Dictionary, p: Vector2) -> Enemy:
	var best: Enemy = null
	var near: float = WaveData.SEEK.near
	for e: Enemy in Run.E:
		if not _here(e) or e.trouble != "" or w.met.has(e) or e.has_meta("borne") or not Storeys.reaches(Storeys.yours_now(), e): continue
		var far := p.distance_to(e.position)
		if far < near and absf(angle_difference(w.a, p.angle_to_point(e.position))) < WaveData.SEEK.cone and _sees(w, p, e.position):
			near = far
			best = e
	return best


static func _sees(w: Dictionary, a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 12)
	for i in range(1, n): if Run.zone.blocks_magic(a.lerp(b, float(i) / n), 4, w.storey): return false
	return true


# ---------- as it goes

static func update(dt: float) -> void:
	for w in Run.WAVES:
		w.t += dt
		Storeys.acting = w.storey
		Run.fx_ctx = Spells.ctx_of(w)
		match w.el:
			"plant": _ball(w, dt)
			"steam": _fog(w, dt)
			"lightning": _rows(w)
			_: _advance(w, dt)
		_stay(w, dt)
	Storeys.acting = -1
	Run.fx_ctx = {}
	for w in Run.WAVES: if _over(w): _gone(w)
	Run.WAVES = Run.WAVES.filter(func(w): return not _over(w))


static func _over(w: Dictionary) -> bool: return w.ended >= 0 and w.t - w.ended >= K(w.el).after
static func _gone(w: Dictionary) -> void:
	for e in Run.E: if borne_by(e, w): _drop(e)
	if w.s.get("ghost") != null and is_instance_valid(w.s.ghost): w.s.ghost.free()


static func _advance(w: Dictionary, dt: float) -> void:
	if w.ended >= 0: return
	if w.wait > 0:
		# (steel: it is made before you, and goes where you are aiming by then)
		w.wait -= dt * (1 + w.mods.speed)
		if not w.back and not w.mods.has("at"):
			w.o = Run.P.position
			if not rune(w, "gemini") and not M("Fan"): w.a = rotate_toward(w.a, (aim - w.o).angle(), 5 * dt)
			w.pts = [_sample(w, w.o, w.a, null)]
			w.from = 0.0
			while w.pts.size() * WaveData.STEP <= w.d: _grow(w)
		if w.wait > 0: return
		Sound.play("hit_steel", tip(w))
	# it gathers way, and (but for steel) loses it at the end
	var k := minf(1, .3 + w.t / .28) if w.el != "steel" else 1.0
	if not w.el in ["steel", "wind", "light"]: k *= clampf(.45 + (w.L - w.d) / 70, .45, 1)
	var go: float = w.v * k * dt
	while go > 0 and w.ended < 0:
		var s := minf(go, 11.0)
		go -= s
		_steer(w, s)
		w.d += s
		while w.from + (w.pts.size() - 1) * WaveData.STEP < w.d:
			var p: Vector2 = w.pts[-1][0]
			if w.d > 0 and _stops(w, p, p + Vector2.from_angle(w.a) * 14):
				w.d = w.from + (w.pts.size() - 1) * WaveData.STEP
				w.wall = true
				break
			_grow(w)
		_touch(w, dt)
		if w.wall or w.d >= w.L or w.s.get("stop", -1.0) >= 0: _there(w)


## Whoever its front is on.
static func _touch(w: Dictionary, dt: float) -> void:
	var p := tip(w)
	var way := dir(w, w.d)
	var h := half(w, w.d)
	if w.el == "light":
		if w.d < 0: pass
		for b: Body in [Run.P] + Mates.list: if not w.s.healed.has(b) and b.hp > 0 and absf((b.position - p).dot(way)) < 16 and absf((b.position - p).cross(way)) < h: _dawn(w, b)
	for e: Enemy in Run.E:
		if e.hp <= 0 or w.met.has(e) or e.yielded != "" or not Hits.front(e, p.x, p.y, way, WaveData.DEEP, h) or not Storeys.reaches(Storeys.yours_now(), e): continue
		if e.trouble == "":
			# (not through a wall at its side)
			var q := place(w, e.position)
			if q.is_empty() or not _sees(w, at(w, q[0]), e.position): continue
		w.met[e] = w.t
		_met(w, e)
	# (what it hits that isn't a creature is reached although it stands in a wall)
	if w.wall: for e: Enemy in Run.E: if e.trouble != "" and not w.met.has(e) and e.hp > 0 and Hits.front(e, p.x + way.x * 26, p.y + way.y * 26, way, 40, h):
		w.met[e] = w.t
		_met(w, e)


static func _hit(w: Dictionary, e: Enemy, share: float, again := false) -> void:
	if not _here(e): return
	var o := {"form": "wave", "fly": dir(w, w.d)}
	if again: o.merge({"again": true, "no_proc": true, "no_status": true})
	Combat.hit_enemy(e, w.base * WaveData.HIT * share / (1.3 if w.el == "earth" else 1.0), w.el, w.mods, o)


static func _met(w: Dictionary, e: Enemy) -> void:
	var d := K(w.el)
	w.last = e
	if e.trouble != "": return _hit(w, e, 1.0)
	var way := dir(w, w.d)
	match w.el:
		"earth": _hit(w, e, lerpf(d.dmg[0], d.dmg[1], clampf(w.d / w.L, 0, 1)))
		"steel":
			var lacks: float = 1 - clampf(e.hp / maxf(1, e.max), 0, 1)
			_hit(w, e, lerpf(d.dmg[0], d.dmg[1], lacks))
			w.s.sparks.append([e.position, w.t, way.angle()])
			if is_instance_valid(e) and e.hp <= 0 and e.tier != "boss": _again(w)
		_: _hit(w, e, d.dmg[0])
	if not _here(e): return
	match w.el:
		"water": _bear(w, e, "crest", Crash.FAIR)
		"wind":
			Novas.cut(e)
			var v: Vector2 = Vector2.from_angle(w.a) * d.throw
			Combat.shove(e, v.x, v.y)
			Crash.fling(e, Crash.HARD, w)
		"earth":
			Combat.shove(e, way.x * 150, way.y * 150)
			w.s.get_or_add("row", []).append(e)
		"frost":
			if _chills() and e.st.frost > 0: pass
			Combat.shove(e, way.x * 60, way.y * 60)
		"dark": _fear(w, e)
	if M("Momentum") and w.el in ["fire", "frost", "light"]: Combat.shove(e, way.x * 260, way.y * 260)


## (Steel) Somebody has died of it: it is yours again at once.
static func _again(w: Dictionary) -> void:
	w.s.kill = w.t
	if w.slot >= 0 and Save.d.slots[w.slot].form == "wave" and Save.d.slots[w.slot].el == "steel":
		Run.cds[w.slot] = 0.0
		Sound.play("crit", Run.P.position)


static func _chills() -> bool: return Rules.mile("frost", "Deep freeze")


## It is there: what it does at the end, and what runes and mastery add to it.
static func _there(w: Dictionary) -> void:
	if w.ended >= 0: return
	w.ended = w.t
	var d := K(w.el)
	var p := tip(w) if not w.el in ["plant", "steam"] else Vector2(w.s.p)
	var way := dir(w, w.d)
	Sight.noise(p, w.el)
	if w.wall and not w.el in ["plant", "steam"]: for off in [-.5, 0.0, .5]: MagicMarks.hit(w.el, at(w, w.d, off * half(w, w.d)), way, 1.2)
	match w.el:
		"water":
			Sound.play("hit_water", p)
			for e in Run.E: if borne_by(e, w):
				_drop(e)
				e.kx = way.x * (230 if w.wall else 120)
				e.ky = way.y * (230 if w.wall else 120)
				Crash.fling(e, Crash.FAIR, w)
			if w.s.ride: _off(w)
		"earth":
			Sound.play("hit_earth", p)
			Run.shake = maxf(Run.shake, .2)
			for e in w.s.get("row", []): if _here(e) and w.t - w.met[e] < .3: Combat.stun_e(e, d.down)
		"steel": if w.wall: Sound.play("hit_steel", p)
		"wind": if w.wall: Run.shake = maxf(Run.shake, .1)
		"frost": Sound.play("hit_frost", p)
	if w.back: return
	Spells.trail(w.el, w.mods, p.x, p.y)
	if w.last != null and is_instance_valid(w.last) and w.last.trouble == "" and not w.s.get("ride", false): Spells.step_by(w.mods, w.last)
	if M("Crash"):
		Run.ring(p.x, p.y, 60, Spells.C(w.el))
		for e in Run.enemies_near(p.x, p.y, 60): _hit(w, e, d.dmg[0] * .5, true)
	if M("Maelstrom"): Run.SU.append({"kind": "tornado", "x": p.x, "y": p.y, "t": 3.0, "el": w.el, "dmg": w.base * WaveData.HIT * .3, "cd": 0.0})
	# (Rebound: back it comes. Not what stays where it is, nor the ball, that has come back already)
	if M("Rebound") and not w.el in ["plant", "steam", "sand", "lightning"]:
		var n := open(w.el, p, way.angle() + PI, w.base * WaveData.REBOUND, w.mods, {"back": true, "id": w.id})
		n.L = maxf(60, w.d)


# ---------- what it leaves

static func _stay(w: Dictionary, dt: float) -> void:
	var d := K(w.el)
	match w.el:
		"fire": _edges(w, d)
		"frost": _snow(w, d)
		"sand": _dune(w, d, dt)
		"light": for b in w.s.healed: if not is_instance_valid(b): w.s.healed.erase(b); break


## (Fire) Two walls of flame, and the ground between them.
static func burning(w: Dictionary, s: float) -> float:
	var since: float = w.t - when(w, s)
	return 0.0 if since < 0 or s > w.d else 1.0 if since < K("fire").burns else 0.0
## When its front went by there.
static func when(w: Dictionary, s: float) -> float:
	var T: float = w.ended if w.ended >= 0 else w.t
	return T - maxf(0, w.d - s) / maxf(1, w.v)


static func _edges(w: Dictionary, d: Dictionary) -> void:
	for e: Enemy in Run.E:
		if not _here(e) or e.trouble != "" or not Storeys.reaches(Storeys.yours_now(), e): continue
		var q := place(w, e.position)
		if q.is_empty() or q[0] < WaveData.START * .5 or burning(w, q[0]) <= 0:
			w.s.in.erase(e)
			continue
		var h := half(w, q[0])
		var on := false
		for side in [-1, 1]:
			var p := at(w, q[0], h * side)
			if Hits.touch(e, p.x, p.y, d.edge): on = true
		# (and if it jumps from one side to the other between two frames)
		var in_ := absf(q[1]) < h
		var was = w.s.in.get(e)
		w.s.in[e] = in_
		if (on or was != null and was != in_) and w.t - float(w.met.get(e, -9.0)) > .25 and w.t - float(w.s.burnt.get(e, -9.0)) > d.again:
			w.s.burnt[e] = w.t
			_hit(w, e, d.dmg[1], false)


## (Frost) Deep snow: who wades in it, and what melts it.
static func lies(w: Dictionary) -> float:
	if w.s.melt >= 0: return 0.0
	return 1.0 if w.ended < 0 or w.t - w.ended < K("frost").stays else 0.0
static func _snow(w: Dictionary, d: Dictionary) -> void:
	if w.s.melt < 0 and (w.ended >= 0 and w.t - w.ended > d.stays or w.t > .25 and _warmed(w)):
		w.s.melt = w.t
		if w.ended < 0: _there(w)
		w.ended = w.t - d.after + .9
	for e in w.s.sunk.keys(): if not is_instance_valid(e): w.s.sunk.erase(e)
	for e: Enemy in Run.E:
		if e.trouble != "": continue
		var in_ := _here(e) and lies(w) > 0 and not Spire.flyer(e) and not e.has_meta("aloft") and Storeys.reaches(maxi(0, w.storey), e) and _within(w, e.position, 6)
		var k: float = move_toward(w.s.sunk.get(e, 0.0), 1.0 if in_ else 0.0, .07)
		if k <= 0: w.s.sunk.erase(e)
		else: w.s.sunk[e] = k
		if not in_:
			if e.get_meta("snowed", -1) == w.seed: e.remove_meta("snowed")
			continue
		e.set_meta("snowed", w.seed)
		e.set_meta("snowed_at", Run.time)
		_track(w, e, e.r * .9)
	if lies(w) > 0 and _within(w, Run.P.position, 0): _track(w, Run.P, 3.0)


static func _track(w: Dictionary, b: Body, r: float) -> void:
	var p: Vector2 = w.s.last.get(b, Vector2.INF)
	if p.distance_to(b.position) < (9.0 if b != Run.P else 15.0): return
	w.s.last[b] = b.position
	w.s.tracks.append([b.position, r, b == Run.P, p.direction_to(b.position) if p != Vector2.INF else Vector2.RIGHT, w.s.tracks.size()])
	if w.s.tracks.size() > 220: w.s.tracks.pop_front()


static func _within(w: Dictionary, p: Vector2, pad: float) -> bool:
	var q := place(w, p)
	return not q.is_empty() and q[0] > WaveData.START * .6 and q[0] < w.d and absf(q[1]) < half(w, q[0]) * lerpf(.6, 1, smoothstep(20, 130, q[0])) + pad


## Any fire of yours on it?
static func _warmed(w: Dictionary) -> bool:
	for p in Run.PR: if p.team == "player" and p.el == "fire" and _within(w, Vector2(p.x, p.y), 4): return true
	for o in Run.LANCES: if o.el == "fire" and o.ended < 0 and _within(w, Lances.snake(o, o.d), 10): return true
	for o in Run.NOVAS: if o.el == "fire" and _within(w, Vector2(o.x, o.y), o.r): return true
	for o in Run.SPRUNG: if o.el == "fire" and o.mine and _within(w, Vector2(o.x, o.y), o.R): return true
	for o in Run.CHANS: if o.el == "fire" and o.ended < 0 and _within(w, o.o + o.way * 60, 20): return true
	for o in Run.WAVES: if o.el == "fire" and o.ended < 0 and _within(w, tip(o), 30): return true
	return false


## (Combat.speed_factor) How fast somebody gets along in it, and on the dune's side.
static func pace(b: Body) -> float:
	if not b is Enemy: return 1.0
	var k := 1.0
	if b.has_meta("snowed") and Run.time - float(b.get_meta("snowed_at", -9.0)) < .1: k = K("frost").pace[b.tier]
	if b.has_meta("dune") and Run.time - float(b.get_meta("dune")) < .1: k = minf(k, K("sand").climb if b.tier == "normal" else .5)
	return k
## (Combat.apply_status) In your snow your frost counts twice toward freezing.
static func chills(b: Body) -> int: return 2 if b.has_meta("snowed") and Run.time - float(b.get_meta("snowed_at", -9.0)) < .1 else 1


# ---------- sand

static func stands(w: Dictionary) -> bool: return w.el == "sand" and w.ended >= 0 and w.t - w.ended < K("sand").stays
## On the dune, and how near its crest (0 to 1); -1 off it.
static func on_dune(w: Dictionary, p: Vector2) -> float:
	var q := place(w, p)
	if q.is_empty(): return -1.0
	var d := K("sand")
	var h := half(w, w.d)
	var v: float = q[1] / h
	if absf(v) > .95: return -1.0
	var tap := sqrt(maxf(0, 1 - v * v))
	var x: float = q[0] - w.d
	if x < -d.back * tap or x > d.front * tap: return -1.0
	return 1 + x / maxf(1, d.back * tap) if x < 0 else 1 - x / maxf(1, d.front * tap)


## (Combat, Spells) You are up there, a level higher.
static func up(b: Body) -> float:
	if Run.WAVES.is_empty(): return 0.0
	for w in Run.WAVES: if stands(w) and on_dune(w, b.position) > .3: return 1.0
	return 0.0


static func _dune(w: Dictionary, d: Dictionary, dt: float) -> void:
	if w.ended < 0:
		# it pushes them along before it
		for e in w.met:
			if not _here(e) or e.trouble != "" or e.tier == "boss": continue
			var q := place(w, e.position)
			if q.is_empty() or q[0] > w.d + 30 or q[0] < w.d - 40 or absf(q[1]) > half(w, w.d): continue
			var k := 1.0 if e.tier == "normal" else .5
			var v := dir(w, w.d) * minf(w.v * 1.05, 400) * k
			e.kx = v.x
			e.ky = v.y
		return
	if not stands(w): return
	for e: Enemy in Run.E:
		if not _here(e) or e.trouble != "" or Spire.flyer(e): continue
		var k := on_dune(w, e.position)
		if k < 0: continue
		e.set_meta("dune", Run.time)
		if e.tier == "boss": continue
		# and it slips back down, the steeper the more
		var q := place(w, e.position)
		var out := dir(w, w.d) * (1 if q[0] > w.d else -1)
		var slip: float = (46.0 if q[0] > w.d else 24.0) * (.5 if e.tier == "elite" else 1.0) * dt
		if not Run.zone.bad_step(e.position + out * (slip + 1), e.r, e.storey): e.position += out * slip
		w.s.slid[e] = w.t


# ---------- steam

static func inside(w: Dictionary, p: Vector2, pad := 0.0) -> bool:
	if w.el != "steam" or w.ended >= 0: return false
	var v: Vector2 = (p - w.s.p).rotated(-w.a)
	var k := open_(w)
	return pow(v.x / (K("steam").deep * big(w) * k + pad), 2) + pow(v.y / (w.half * k + pad), 2) < 1
static func big(w: Dictionary) -> float: return w.half / K(w.el).half
static func open_(w: Dictionary) -> float: return 1 - pow(1 - clampf(w.t / K("steam").opens, 0, 1), 3)


static func _fog(w: Dictionary, dt: float) -> void:
	if w.ended >= 0: return
	var d := K("steam")
	var P := Run.P
	var in_ := inside(w, P.position)
	if rune(w, "seeking"):
		var e := _sought(w, w.s.p)
		if e != null: w.a = rotate_toward(w.a, Vector2(w.s.p).angle_to_point(e.position), 1.2 * dt)
	# it goes the way you sent it, as fast as you walk that way; without you, hardly
	var way := Vector2.from_angle(w.a)
	var want: float = d.drift * (1 + w.mods.speed)
	if in_:
		want = clampf(P.velocity.dot(way), 0, Player.WALK * 1.45)
		# (and it lets you be anywhere in it: only if you get ahead does it catch up)
		if want > 5: want *= clampf(1 + (P.position - w.s.p).dot(way) / 90, .6, 1.5)
	w.s.v = lerpf(w.s.v, want, minf(1, dt * 6))
	var to: Vector2 = w.s.p + way * w.s.v * dt
	if Run.zone.blocks_magic(to + way * d.deep * big(w) * .8, 8, w.storey): w.wall = true
	else:
		w.s.p = to
		w.wall = false
	w.o = w.s.p
	for e: Enemy in Run.E:
		if not _here(e) or not inside(w, e.position, e.r * .5) or not Storeys.reaches(Storeys.yours_now(), e): continue
		if not _sees(w, w.s.p, e.position): continue
		if w.t - float(w.s.ticks.get(e, -9.0)) < d.every: continue
		if e.trouble != "" and w.s.ticks.has(e): continue
		_hit(w, e, 1.0 if e.trouble != "" else d.dmg[0] * d.every, w.s.ticks.has(e))
		w.s.ticks[e] = w.t
		w.last = e
	# where they think you are: where they saw you last, and then anywhere about
	if in_:
		if w.s.ghost == null:
			var q := Body.new()
			q.team = "ally"
			q.hp = 1.0
			w.s.ghost = q
			w.s.seen = P.position
			w.s.out = w.t
		w.s.ghost.storey = P.storey
		w.s.ghost.hp = 1.0
		var s: float = w.t - w.s.out
		w.s.ghost.position = w.s.seen + (Vector2.from_angle(s * 1.7 + w.seed) * 46 + Vector2.from_angle(-s * 2.9 + w.seed * 3) * 30) * minf(1, s / .5)
		if w.s.seen.distance_to(w.s.p) > d.deep * 1.5: w.s.seen = w.s.seen.move_toward(w.s.p, 60 * dt)
	elif w.s.ghost != null:
		w.s.ghost.free()
		w.s.ghost = null
	if w.t >= d.life: _end(w)


## (Creatures.update) Whom it goes for: in the fog, not you. Strong ones and masters are lost half of the time.
static func bait(e: Enemy, q: Body) -> Body:
	if q != Run.P: return q
	for w in Run.WAVES:
		if w.el != "steam" or w.ended >= 0 or w.s.ghost == null or not is_instance_valid(w.s.ghost) or not inside(w, Run.P.position): continue
		var lost: float = K("steam").lost
		if e.tier != "normal" and fmod(w.t + e.hx * .01, lost * 2) > lost: return q
		return w.s.ghost
	return q


static func _end(w: Dictionary) -> void:
	if w.el == "sand" and w.ended >= 0: w.ended = minf(w.ended, w.t - K("sand").stays)
	elif w.ended < 0: _there(w)
	if w.s.get("ghost") != null:
		if is_instance_valid(w.s.ghost): w.s.ghost.free()
		w.s.ghost = null


# ---------- lightning

static func _rows(w: Dictionary) -> void:
	var d := K("lightning")
	var v: float = 1 + w.mods.speed
	var far: float = w.L / WaveData.LONG
	# (each row is chosen just before it warns)
	while w.s.next < d.rows.size() and w.ended < 0 and w.t * v >= d.first + w.s.next * d.every - d.warn:
		var r: Array = d.rows[w.s.next]
		var to: float = r[0] * WaveData.SQ * far
		while w.d < to:
			_steer(w, WaveData.STEP)
			var p: Vector2 = w.pts[-1][0]
			if _stops(w, p, p + Vector2.from_angle(w.a) * 10):
				w.wall = true
				break
			_grow(w)
			w.d += WaveData.STEP
		var h: float = r[1] * WaveData.SQ * w.half / d.half
		if w.wall and w.d < to - 30: break
		var row := {"s": w.d, "at": (d.first + w.s.next * d.every) / v, "bolts": [], "fell": false}
		for i in r[2]:
			var off := lerpf(-h, h, (i + .5) / r[2]) * 1.12 + (OrbFX.rnd(w.seed + i * 3 + w.s.next * 11) - .5) * 9
			row.bolts.append([at(w, w.d + (OrbFX.rnd(w.seed + i * 7 + w.s.next) - .5) * 20, off), w.seed + i * 17 + w.s.next * 131])
		w.s.rows.append(row)
		w.s.next += 1
	for row in w.s.rows:
		if row.fell or w.t < row.at: continue
		row.fell = true
		Sound.play("hit_lightning", at(w, row.s))
		Run.shake = maxf(Run.shake, .1)
		var R: float = d.round * (1 + w.mods.area)
		for e: Enemy in Run.E:
			if not _here(e) or not Storeys.reaches(Storeys.yours_now(), e) or not row.bolts.any(func(b): return Hits.touch(e, b[0].x, b[0].y, R)): continue
			if e.trouble != "" and w.met.has(e): continue
			var n: bool = w.met.has(e)
			w.met[e] = w.t
			w.last = e
			_hit(w, e, 1.0 if e.trouble != "" else d.dmg[0], n)
		for b in row.bolts: MagicMarks.hit("lightning", b[0], dir(w, row.s), .8)
	if w.ended < 0 and (w.s.next >= d.rows.size() or w.wall) and w.s.rows.all(func(r): return r.fell): _there(w)


# ---------- plant

static func radius(w: Dictionary) -> float:
	var d := K("plant")
	return w.half * (lerpf(d.from, 1, 1 - pow(1 - clampf(w.t / .5, 0, 1), 3)) + .05 * w.s.on.size())


static func _ball(w: Dictionary, dt: float) -> void:
	if w.ended >= 0: return
	var d := K("plant")
	var r := radius(w)
	var p: Vector2 = w.s.p
	if rune(w, "seeking") and w.s.on.size() < d.holds:
		var e := _sought(w, p)
		if e != null: w.a = rotate_toward(w.a, p.angle_to_point(e.position), 2.6 * dt)
	var go: float = w.v * minf(1, .35 + w.t / .3) * dt
	var way := Vector2.from_angle(w.a)
	# off the walls: each side by itself, so that it comes off them as a ball does
	var to := p + way * go
	var hit := Vector2.ZERO
	for i in 16:
		var u := Vector2.from_angle(i * TAU / 16)
		if u.dot(way) > .05 and Run.zone.blocks_magic(to + u * r * .86, 5, w.storey): hit += u
	if hit != Vector2.ZERO and w.t > .05:
		var n := -hit.normalized()
		if way.dot(n) < 0: way = way.bounce(n)
		w.a = way.angle()
		w.s.knocks.append([p - n * r * .9, w.t, n.angle()])
		MagicMarks.hit("plant", p - n * r * 1.1, -n, .8)
		Sound.play("hit_plant", p)
		to = p + way * go if not Run.zone.blocks_magic(p + way * (go + r * .5), 5, w.storey) else p
	w.s.p = to
	var turn := go / maxf(6, r)
	w.s.b = Basis(Vector3(-way.y, way.x, 0).normalized(), turn) * w.s.b
	w.s.trail.append([to, w.t, way.angle()])
	if w.s.trail.size() > 60: w.s.trail.pop_front()
	w.o = to
	for e: Enemy in Run.E:
		if not _here(e) or w.s.had.has(e) or not Hits.touch(e, to.x, to.y, r * .92) or not Storeys.reaches(Storeys.yours_now(), e): continue
		if e.trouble != "":
			w.s.had[e] = true
			_hit(w, e, 1.0)
			continue
		if e.tier == "boss":
			_burst(w, e)
			return
		if w.s.on.size() >= d.holds or e.has_meta("borne"): continue
		w.s.had[e] = true
		w.met[e] = w.t
		w.last = e
		w.s.on.append(e)
		_bear(w, e, "in", 0.0)
		w.s.ticks[e] = w.t
		_hit(w, e, d.dmg[0] * d.every)
	for e in w.s.on.duplicate():
		if not borne_by(e, w):
			w.s.on.erase(e)
			continue
		if w.t - w.s.ticks[e] >= d.every:
			w.s.ticks[e] = w.t
			_hit(w, e, d.dmg[0] * d.every, true)
	if w.t >= d.life / (1.0 if w.mods.speed > -.5 else .8): _burst(w)


static func _burst(w: Dictionary, boss: Enemy = null) -> void:
	var d := K("plant")
	w.s.burst = w.t
	Sound.play("hit_plant", w.s.p)
	Run.shake = maxf(Run.shake, .15)
	var on: Array = w.s.on.duplicate()
	for e in on: if is_instance_valid(e) and borne_by(e, w):
		_drop(e)
		var u: Vector2 = Vector2(w.s.p).direction_to(e.position)
		Combat.shove(e, u.x * 200, u.y * 200)
	w.s.on = []
	w.was_on = on
	if boss != null:
		w.met[boss] = w.t
		w.last = boss
		on.append(boss)
	for e in Run.E: if _here(e) and e.trouble == "" and not e in on and Hits.touch(e, w.s.p.x, w.s.p.y, radius(w)): on.append(e)
	for e in on: if _here(e): _hit(w, e, d.dmg[1], w.met.has(e) and e != boss)
	_there(w)


# ---------- light and darkness

static func _dawn(w: Dictionary, b: Body) -> void:
	w.s.healed[b] = w.t
	Flames._heal(b, K("light").heals * w.base / MagicData.FORM_BASE.wave.dmg if w.base < MagicData.FORM_BASE.wave.dmg else K("light").heals)
	for el in ["fire", "frost", "sand", "steam", "water", "wind", "steel", "lightning", "plant"]: b.st[el] = 0.0
	b.burn_stacks = 0
	b.frozen = 0.0
	if b == Run.P: Sound.play("heal", b.position)


static func _fear(w: Dictionary, e: Enemy) -> void:
	var d := K("dark")
	if Run.time - float(e.get_meta("feared", -99.0)) < d.rest: return
	e.set_meta("feared", Run.time)
	if e.tier == "boss":
		var v := dir(w, w.d) * 200
		e.kx += v.x
		e.ky += v.y
		e.cd += d.boss
		return
	Novas.cut(e)
	var s: float = d.fear * (.5 if e.tier == "elite" else 1.0)
	e.set_meta("scared", Run.time + s)


## (Creatures.update) Running from you.
static func scared(e: Enemy, dt: float, zone: Zone) -> bool:
	if Run.time >= float(e.get_meta("scared")):
		e.remove_meta("scared")
		return false
	if e.hp <= 0: return false
	var away := Run.P.position.direction_to(e.position)
	var go := Creatures.steer(e, away, zone)
	if go == Vector2.ZERO: go = Creatures.steer(e, away.orthogonal(), zone)
	e.cd = maxf(e.cd, .4)
	e.move(dt, go * maxf(e.sp, 70) * 1.35 * Combat.speed_factor(e, true), zone)
	return true


# ---------- whom it carries

static func borne_by(e, w: Dictionary) -> bool: return is_instance_valid(e) and e.has_meta("borne") and e.get_meta("borne").has("wave") and is_same(e.get_meta("borne").w, w)
static func _drop(e: Enemy) -> void: e.remove_meta("borne")


static func _bear(w: Dictionary, e: Enemy, kind: String, crash: float) -> bool:
	if e.tier == "boss" or e.has_meta("borne") or e.trouble != "": return false
	var q := place(w, e.position)
	var off: float = clampf(q[1], -w.half * .85, w.half * .85) if not q.is_empty() else 0.0
	e.set_meta("borne", {"wave": true, "w": w, "kind": kind, "off": off, "from": w.t, "at": e.position, "n": w.s.get("on", []).size(), "half": INF if e.tier == "normal" else (w.d + w.L) / 2})
	Novas.cut(e)
	if crash > 0: Crash.fling(e, crash, w)
	return true


## (Lances.borne) True while it can do nothing for itself.
static func borne(e: Enemy, m: Dictionary, dt: float, zone: Zone) -> bool:
	var w: Dictionary = m.w
	if e.hp <= 0 or not Run.WAVES.any(func(o): return is_same(o, w)) or w.ended >= 0:
		_drop(e)
		return false
	var s: float = w.t - m.from
	var to: Vector2
	if m.kind == "in":
		if e.tier == "elite" and s > K("plant").life / 2:
			_drop(e)
			var u := Vector2(w.s.p).direction_to(e.position)
			Combat.shove(e, u.x * 260, u.y * 260)
			return false
		var a: float = m.n * TAU / 3 + s * 2.1 + 1
		to = w.s.p + Vector2.from_angle(a) * w.half * (.38 if w.s.on.size() > 1 else .14) * minf(1, s / .25)
		e.kx = 0
		e.ky = 0
		e.position = Vector2(m.at).lerp(to, smoothstep(0, .2, s)) if s < .2 else to
		e.stun = maxf(e.stun, .05)
		return true
	if w.d > m.half:
		_drop(e)
		return false
	to = at(w, w.d + 9, m.off)
	var v := ((to - e.position) / maxf(dt, .001)).limit_length(620)
	e.kx = v.x
	e.ky = v.y
	var was: float = e.get_meta("crashed", -9.0)
	Crash.fling(e, Crash.FAIR, w)
	e.move(dt, Vector2.ZERO, zone)
	if e.hp > 0 and e.has_meta("borne") and float(e.get_meta("crashed", -9.0)) > was: _drop(e)      # (it has crashed: there it stays)
	return true


# ---------- the key that casts it, pressed again

## (GameWorld) True if the key is for the wave you already have out (water: you ride it; sand: it stops), or is still down from having been so.
static func button(i: int, down: bool) -> bool:
	var pressed: bool = down and not _was[i]
	_was[i] = down
	if not down: _eaten[i] = false
	if _eaten[i]: return true
	var out := Run.WAVES.filter(func(w): return w.slot == i and w.ended < 0 and w.el in ["water", "sand"] and not w.back)
	if out.is_empty(): return down and Run.WAVES.any(func(w): return w.slot == i and w.ended < 0 and w.el == "water" and w.s.ride)
	if pressed:
		for w in out:
			if w.el == "sand":
				if w.t > K("sand").least:
					w.s.stop = w.t
					_eaten[i] = true
			elif not w.s.ride and _near(w):
				_on(w)
				_eaten[i] = true
				break
	return down


static func _near(w: Dictionary) -> bool:
	if not Run.P.hop.is_empty() or not Run.P.drop.is_empty() or Tide.aboard() or Grip.busy(): return false
	var q := place(w, Run.P.position, 80)
	return not q.is_empty() and q[0] > w.d - K("water").near and q[0] < w.d + 30 and absf(q[1]) < w.half * 1.05


static func _on(w: Dictionary) -> void:
	if not Run.P.ride.is_empty(): return
	var q := place(w, Run.P.position, 80)
	w.s.ride = true
	Run.P.ride = {"w": w, "off": clampf(q[1], -w.half * .5, w.half * .5), "t": w.t}
	Sound.play("dash", Run.P.position)


static func _off(w: Dictionary) -> void:
	w.s.ride = false
	Run.P.ride = {}
	Run.P.velocity = Vector2.ZERO


static func riding() -> bool: return Run.P != null and not Run.P.ride.is_empty()


## (Player.step) Where it takes you; a dash gets you off.
static func carry(P: Player, dash: bool) -> Vector2:
	var m: Dictionary = P.ride
	var w: Dictionary = m.w
	if w.ended >= 0 or dash or not Run.WAVES.any(func(o): return is_same(o, w)):
		_off(w)
		return Vector2.ZERO
	var to := at(w, w.d - 19, m.off)
	return ((to - P.position) * 60).limit_length(900 if w.t - m.t < .25 else 760)

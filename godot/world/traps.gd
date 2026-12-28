class_name Traps
## Traps that have sprung (v0.162, docs/trampas.md, numbers in TrapData): each element does something of its own to whoever it catches.
## Run.SPRUNG holds them while they unfold: {r: the trap, el, x, y, R, t, k (1, or .5 the second time), got, ...}. A creature's only strikes; its
## drawing is the same (TrapFX).
## What a hit does "per hit" happens once per trap: all but the first strike are marked `again`.


## A trap goes off. `k`: how much of its damage (Afterburst's second time, half).
static func spring(r: Dictionary, k := 1.0) -> Dictionary:
	var d: Dictionary = TrapData.KINDS[r.el]
	var mine: bool = r.team == "player"
	var w := {"r": r, "el": r.el, "x": r.x, "y": r.y, "R": r.r, "t": 0.0, "k": k, "n": 0, "got": [], "out": [], "mine": mine, "storey": r.get("storey", -1),
		"life": d.life if mine else TrapData.THEIRS.get(r.el, d.life), "tier": int(r.mods.get("tier", 0)) if r.mods != null else 0, "seed": TrapFX.seed_of(r)}
	if not mine and r.el == "water": w.t = d.blow      # (theirs strikes at once: what is seen of it is the column)
	Run.SPRUNG.append(w)
	if not mine: return w
	var floor_: int = Storeys.acting
	Storeys.acting = w.storey
	w.got = _inside(w)
	# (what isn't a creature, a quest's thing or somebody's trouble, takes it all at once)
	for e in w.got: if e.trouble != "": _hit(w, e, 1.0)
	w.got = w.got.filter(func(e): return e.trouble == "")
	match r.el:
		"fire": for e in w.got: _hit(w, e, d.hit)
		"earth":
			for e in w.got:
				_hit(w, e, d.hit)
				if not _here(e): continue
				_toss(w, e, d.air, d.high)
				var v: Vector2 = e.position - Vector2(w.x, w.y)
				Combat.shove(e, d.drift * (v.normalized().x if v.length() > 1 else 1.0), d.drift * v.normalized().y)
		"wind":
			var i := 0
			for e in w.got:
				_toss(w, e, d.air, d.high)
				var v: Vector2 = e.position - Vector2(w.x, w.y)
				e.set_meta("ride", [w, v.angle(), v.length(), i])
				i += 1
		"steel":
			# (the great blade comes up in the middle, always: only somebody it reaches takes it)
			w.got.sort_custom(func(a, b): return _off(w, a) < _off(w, b))
			for i in w.got.size(): _hit(w, w.got[i], d.hit if i == 0 and _off(w, w.got[0]) - w.got[0].r < w.R * d.mid else d.rest)
		"steam", "frost": for e in w.got: _hit(w, e, d.hit)
	Storeys.acting = floor_
	return w


static func _off(w: Dictionary, e: Enemy) -> float: return Vector2(e.x - w.x, e.y - w.y).length()
static func _here(e) -> bool: return is_instance_valid(e) and e.hp > 0 and e.yielded == ""
static func _inside(w: Dictionary, k := 1.0) -> Array: return Run.enemies_near(w.x, w.y, w.R * k)
static func _creatures(w: Dictionary, k := 1.0) -> Array: return _inside(w, k).filter(func(e): return e.trouble == "")


## The first strike on each is a hit like any other; those after it leave nothing and set nothing off.
static func _hit(w: Dictionary, e: Enemy, share: float) -> void:
	if not _here(e): return
	var first: bool = not w.out.has(e)
	if first: w.out.append(e)
	var o := {"form": "trap"}
	if w.k < 1 or not first: o.no_proc = true
	if not first:
		o.again = true
		o.no_status = true
	Combat.hit_enemy(e, w.r.dmg * w.k * share, w.el, w.r.mods if w.r.mods != null else Spells.ZERO, o)


## Off the ground for a while: masters aren't, and the strong ones less.
static func _toss(w: Dictionary, e: Enemy, secs: float, high: float) -> void:
	if e.tier == "boss" or e.has_meta("aloft"): return
	secs *= Combat.control(e, "stun", .5) if e.tier != "normal" else 1.0
	e.set_meta("aloft", [Run.time, Run.time + secs, high, 1 if (e.position.x > w.x) else -1])


static func update(dt: float) -> void:
	for w in Run.SPRUNG:
		var was: float = w.t
		w.t += dt
		if not w.mine: continue
		Storeys.acting = w.storey
		Run.fx_ctx = Spells.ctx_of(w.r)
		_go(w, was)
	Storeys.acting = -1
	Run.fx_ctx = {}
	Run.SPRUNG = Run.SPRUNG.filter(func(w): return w.t < w.life)


static func _go(w: Dictionary, was: float) -> void:
	var d: Dictionary = TrapData.KINDS[w.el]
	var now: float = w.t
	var at := func(s: float) -> bool: return was <= s and now > s
	match w.el:
		"fire":
			if now >= d.land and now < d.gone:
				for e in _creatures(w, d.reach): if not w.out.has(e): _hit(w, e, d.far)
		"water":
			if at.call(d.pull):
				for e in _creatures(w, d.reach):
					# (all the way to the middle by the time it closes)
					var v := Vector2(w.x - e.x, w.y - e.y)
					Combat.shove(e, v.x * 6.6, v.y * 6.6)
			if at.call(d.blow):
				Sound.play("hit_water", Vector2(w.x, w.y))
				for e in _creatures(w): _hit(w, e, d.hit)
		"earth":
			for e in w.got.duplicate():
				if not is_instance_valid(e) or not e.has_meta("aloft"):
					w.got.erase(e)
					if not _here(e): continue
					_hit(w, e, d.land)
					Combat.stun_e(e, d.stun * _k(w))
		"wind":
			for e in w.got.duplicate():
				if not _here(e): w.got.erase(e)
				elif not e.has_meta("aloft") and not e.has_meta("flung"):
					# let go: each its own way
					var way: Vector2 = Vector2.from_angle(float(e.get_meta("ride")[1]) + TAU + .9) if e.has_meta("ride") else (e.position - Vector2(w.x, w.y)).normalized()
					e.remove_meta("ride")
					_hit(w, e, d.hit)
					if _here(e):
						Combat.shove(e, way.x * d.throw * _k(w), way.y * d.throw * _k(w))
						e.set_meta("flung", [Run.time, e.position])
				elif e.has_meta("flung"):
					var f: Array = e.get_meta("flung")
					var sp := Vector2(e.kx, e.ky)
					# (it was going fast and something has stopped it)
					var over: bool = Run.time - f[0] > d.watch or sp.length() < 160
					if e.get_slide_collision_count() > 0 and sp.length() >= 160:
						_hit(w, e, d.wall)
						e.kx *= .1
						e.ky *= .1
						Run.shake = maxf(Run.shake, .12)
						over = true
					if over:
						e.remove_meta("flung")
						w.got.erase(e)
			# (nobody's flight is over before its trap is)
			if not w.got.is_empty(): w.life = maxf(w.life, w.t + .1)
		"lightning":
			if w.n < d.times and now > w.n * d.every:
				w.n += 1
				for e in _creatures(w):
					if not w.got.has(e) or w.n == 1:
						if not w.got.has(e): w.got.append(e)
						Combat.stun_e(e, maxf(.15, d.hold * _k(w) - now))
					_hit(w, e, d.hit)
		"plant":
			if w.n < d.times and now > w.n * d.every:
				w.n += 1
				w.got = w.got.filter(_here)
				for e in w.got:
					_hit(w, e, d.hit)
					if w.n == 1 and _here(e):
						Combat.root_e(e, d.hold * _k(w))
						e.clutched = Run.time + d.hold
		"frost":
			if w.n < d.times and now > (w.n + 1) * d.every:
				w.n += 1
				for e in _creatures(w): _hit(w, e, d.ice)
		"sand":
			if w.n < d.times and now > w.n * d.every:
				w.n += 1
				for e in _creatures(w):
					_hit(w, e, d.hit)
					e.st.sand = maxf(e.st.sand, .5)
		"steam":
			if w.n < d.times and now > (w.n + 1) * d.every:
				w.n += 1
				for e in _creatures(w):
					_hit(w, e, d.cloud)
					if _here(e): e.st.steam = maxf(e.st.steam, .8)


## The second time holds half as long.
static func _k(w: Dictionary) -> float: return 1.0 if w.k >= 1 else .5


# ---- what is under a creature's feet

## (Enemy.move) What the ground of a trap does to its walk.
static func underfoot(e: Enemy, walk: Vector2, dt: float) -> Vector2:
	if e.has_meta("ride"):
		if not e.has_meta("aloft") or not is_instance_valid(e): return walk
		var a: Array = e.get_meta("ride")
		var up: Array = e.get_meta("aloft")
		var q := clampf((Run.time - up[0]) / maxf(.05, up[1] - up[0]), 0, 1)
		var to := Vector2(a[0].x, a[0].y) + Vector2.from_angle(a[1] + q * TAU) * lerpf(a[2], 46, minf(q * 2.5, 1))
		return ((to - e.position) / maxf(dt, .001)).limit_length(620)
	var on := false
	for w in Run.SPRUNG:
		if not w.mine or not w.el in ["frost", "sand"] or not Storeys.reaches(w.storey, e): continue
		var v := Vector2(w.x - e.x, w.y - e.y)
		if v.length() > w.R: continue
		var d: Dictionary = TrapData.KINDS[w.el]
		if w.el == "sand":
			if w.t < d.times * d.every and v.length() > 6: walk += v.normalized() * d.pull * Combat.control(e, "move", dt)
		elif w.t < d.times * d.every and not Spire.flyer(e): on = true
	if not on:
		if e.has_meta("glide"): e.remove_meta("glide")
		return walk
	# ice: it goes on the way it was going, its feet slipping under it so that it hardly gets anywhere, and turning takes it for ever
	var want: Vector2 = walk.limit_length(e.sp * TrapData.KINDS.frost.pace)
	var g: Vector2 = e.get_meta("glide") if e.has_meta("glide") else want
	g = g.move_toward(want, TrapData.KINDS.frost.grip * dt)
	e.set_meta("glide", g)
	return walk.lerp(g, 1.0 if e.tier == "normal" else MagicData.CONTROL[e.tier].moveTake)


## On a trap's ice, a push carries far.
static func slippery(e: Enemy) -> bool: return e.has_meta("glide")
## (Drawing) How far round it has turned in the air.
static func spin(e: Enemy) -> float:
	# (on a trap's ice, it staggers)
	if e.has_meta("glide") and e.stun <= 0 and e.frozen <= 0: return .38 * sin(Run.time * 7.5 + e.hx) * minf(1, (e.get_meta("glide") as Vector2).length() / 15)
	if not e.has_meta("aloft"): return 0.0
	var a: Array = e.get_meta("aloft")
	return clampf((Run.time - a[0]) / maxf(.05, a[1] - a[0]), 0, 1) * TAU * a[3] if a.size() > 3 else 0.0
## (Drawing) How far up its legs the ice of a trap has got, 0 to 1.
static func iced(e: Enemy) -> float:
	var k := 0.0
	for w in Run.SPRUNG:
		if w.el == "frost" and w.mine and w.t < 3.0 and Vector2(e.x - w.x, e.y - w.y).length() < w.R: k = maxf(k, clampf(w.t / 2.4, .15, 1))
	return k


# ---- before it springs

## How far on it is: [opened 0-1, its jolt 0-1, ready].
static func stage(r: Dictionary) -> Array:
	var arm: float = maxf(.05, r.get("arm", r.t))
	var x: float = clampf(r.get("age", 0.0) / arm, 0, 1.2)
	var jolt := maxf(0, 1 - absf(x - (TrapData.SET + TrapData.READY) / 2) / .07)
	return [1 - pow(1 - clampf(x / TrapData.SET, 0, 1), 2.2), jolt, x >= TrapData.READY]
static func ready(r: Dictionary) -> bool: return float(r.get("age", 0.0)) >= float(r.get("arm", 0.0)) * TrapData.READY

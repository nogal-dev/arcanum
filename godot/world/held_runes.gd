class_name HeldRunes
## What the runes do on what you hold, a channel or an orbit (v0.191, docs/runas-formas.md, numbers in RuneData).
## Distance moves a channel's circle (Seeking is ChannelSeeker's); Resonance plays it again by itself; Trail leaves patches; Step takes you.

static var echoes := []      # (still to sound, or sounding: {form, el, base, mods, tier, track ([[when, how far from its middle you aimed], ...]), o, storey, wait, t, long, per, w})
static var left := {}        # (Trail's patches of each spell, the oldest first)


static func wipe() -> void:
	echoes = []
	left = {}


static func has(w: Dictionary, r: String) -> bool: return w.mods.get("runes", []).has(r)


# ---------- while you hold it

## (Channels.hold, Orbits.hold) `at`: where it touches, or where you tread; null if it touches nobody.
static func held(w: Dictionary, dt: float, at, per := 0.0) -> void:
	if w.has("echo"): return
	if has(w, "resonance"):
		var L: Array = w.get_or_add("track", [])
		L.append([w.t, w.aim - w.o])
		while w.t - L[0][0] > RuneData.ECHO_LONG: L.pop_front()
		w.cost = per
	if not has(w, "trail"): return
	w.trod = w.get("trod", .7) + dt
	if at == null or w.trod < 1: return
	w.trod = 0.0
	patch(w, at)


## Three of each spell at most: the fourth takes the first one's place.
static func patch(w: Dictionary, p: Vector2) -> void:
	var L: Array = left.get_or_add("%s:%s" % [w.el, "orbit" if Run.ORBITS.any(func(o): return is_same(o, w)) else "beam" if Beams.live(w) else "aura" if Auras.live(w) else "channel"], [])
	var lists := [Run.ZN, Run.SU, Run.FLAMES]
	var was := lists.map(func(q): return q.size())
	Spells.trail(w.el, w.mods, p.x, p.y)
	for i in 3: if lists[i].size() > was[i]: L.append([i, lists[i][-1]])
	while L.size() > RuneData.PATCHES:
		var old: Array = L.pop_front()
		if old[0] == 1: old[1].t = 0.0
		else: old[1].t = maxf(old[1].t, old[1].life)


# ---------- once you let go

static func let_go(w: Dictionary, form: String) -> void:
	if w.has("echo") or not has(w, "resonance") or not w.has("track") or Run.P.hp <= 0: return
	var L: Array = w.track
	if w.t - L[0][0] < .25: return
	var m: Dictionary = w.mods.duplicate()
	m.runes = m.runes.filter(func(r): return not r in ["resonance", "trail", "step", "distance"])
	echoes = echoes.filter(func(e): return e.form != form or e.el != w.el)
	echoes.append({"form": form, "el": w.el, "base": w.base * RuneData.ECHO_K, "mods": m, "tier": w.tier, "track": L, "o": w.o, "wait": RuneData.ECHO_T, "t": 0.0, "long": w.t - L[0][0], "per": w.cost * .5, "w": {}})


## Before the channels, the beams and the orbits: it holds those that sound again.
static func update(dt: float) -> void:
	for q in echoes:
		if q.wait > 0:
			q.wait -= dt
			continue
		var P := Run.P
		q.t += dt
		if q.t > q.long or P.hp <= 0 or P.mana < q.per * dt:
			q.over = true      # (and so it lets go of it by itself)
			continue
		P.mana -= q.per * dt
		var i: int = q.track.find_custom(func(s): return s[0] - q.track[0][0] >= q.t)
		var to: Vector2 = q.o + q.track[i][1]
		Run.fx_ctx = {"tier": q.tier, "el": q.el}
		if q.w.is_empty():
			q.w = Channels._open(q.el, to, q.o) if q.form == "channel" else Beams._open(q.el, to, q.o) if q.form == "beam" else Auras._open(q.el, q.mods, q.o) if q.form == "aura" else Orbits._open(q.el, q.mods, q.o)
			q.w.merge({"echo": true, "at": q.o}, true)
			Sound.play("cast", q.o, -4, .85)
		q.w.merge({"fresh": true, "base": q.base, "mods": q.mods, "tier": q.tier, "aim": to, "per": q.per * 2}, true)
		if q.form == "channel": Channels._go(q.w, dt)
		elif q.form == "beam":
			if q.w.ended < 0: Beams._go(q.w, dt)
		elif q.form == "aura":
			if q.w.ended < 0: Auras._go(q.w, dt)
		else: Orbits._go(q.w, dt)
		Run.fx_ctx = {}
	echoes = echoes.filter(func(q): return not q.has("over"))


# ---------- a channel's own

## Distance: the open circle it comes out of goes where you aim, not all at once, and it goes on from there, away from you.
static func circle(w: Dictionary, dt: float) -> void:
	var P := Run.P
	var to := Spells._free_point(Spells.far_point(w.aim, w.mods))
	w.at = to if not w.has("at") else (w.at as Vector2).move_toward(to, RuneData.CIRCLE * dt)
	w.o = w.at
	if w.aim.distance_to(P.position) > 20: w.a = (w.aim - P.position).angle()
	w.aim = w.o + Vector2.from_angle(w.a) * RuneData.AHEAD.get(w.el, 400.0)


## The circle a spell comes out of when it isn't your hand.
static func mouth(fx: OrbFX, w: Dictionary) -> void:
	var ink := OrbFX.inks(w.el)
	var k: float = minf(1, w.t / .16) if w.ended < 0 else maxf(0, 1 - (w.t - w.ended) / .2)
	if k <= .02: return
	var r := 15.0 * (1 - pow(1 - k, 3)) * (1 + .05 * sin(w.t * 13))
	fx.disc(w.o, r, Color(ink[2].darkened(.6), .8 * k))
	fx.ring(w.o, r + 1.6, 1.5, ink[2])
	fx.ring(w.o, r, 1.5, ink[0])
	fx.ring(w.o, r * .62, .9, ink[1])
	for i in 3: fx.disc(w.o + Vector2.from_angle(w.t * 3 + i * TAU / 3) * (r + .5), 2.4 * k, ink[0])

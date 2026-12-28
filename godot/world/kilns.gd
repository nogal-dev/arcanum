class_name Kilns
extends Node2D
## Madda's three kilns (v0.108, docs/capital-hornos.md; numbers and words in KilnData): the workshops' fifth commission, the
## nova's. A wood kiln breathes: it draws air in at its mouth and the flame hides, it lets it out and the flame looks out.
## The air your nova pushes goes on along the ground in a circle, and a kiln starts its breath again when it gets to its
## fire: stand where it gets to all of them at once, and they breathe together. Then three more, each as they draw in.
##
## It all happens in the yard, in the workshops' own zone. The kilns are pictures of ours (tools/carto/kilns.py) with their
## holes left dark: the fire in them is drawn here, so that it can breathe.

static var w := {}


static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * KilnData.T
static func state() -> String: return _d().state


## What the save keeps: asked ("", on, ready, done), the round, the element of the last gust, run while the big fire burns.
static func _d() -> Dictionary:
	if not Save.d.get("kilns", {}).has("state"): Save.d.kilns = {"state": "", "round": 0, "el": ""}
	return Save.d.kilns


static func on() -> bool: return not w.is_empty() and Run.zone != null and Run.zone.id == "workshops"
static func working() -> bool: return not w.is_empty() and (state() == "on" or w.practice)
static func round_n() -> int: return 2 if w.practice else mini(int(_d().round), 2)
static func yard() -> Rect2: return Rect2(sq(KilnData.YARD), Vector2(KilnData.YARD[2], KilnData.YARD[3]) * KilnData.T)
## In the yard, and not on the terrace over it.
static func in_yard(p: Vector2) -> bool: return yard().has_point(p) and Heights.level(Run.zone, p) < .5
## The big fire: the last round, or practising it.
static func big() -> bool: return working() and round_n() == 2
## The kilns that count now.
static func lit() -> Array: return KilnData.ROUNDS[round_n()] if working() else [0, 1, 2]


# ---------------------------------------------------------------- laying it out

static func lay(_world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != "workshops": return
	w = {"k": [], "gust": {}, "lv": 0, "hot": 0.0, "tried": [], "bits": [], "fix": [], "fix_t": 0.0, "wait": 0.0, "then": "", "said": -9.0, "practice": false, "away": 0.0, "look": Vector2.ZERO, "fin": -1.0, "sing": -9.0, "miss": 0, "t": 0.0}
	if _d().has("run"):
		_d().erase("run")
		_d().state = "ready"
		Commission.ready(KilnData.QUEST)
	for i in 3:
		var q: Dictionary = KilnData.KILNS[i]
		var c := sq(q.at)
		var m := sq(q.mouth)
		w.k.append({"i": i, "c": c, "m": m, "u": (m - c).normalized(), "in": q["in"] * KilnData.T, "go": sq(q.go), "ph": KilnData.FIRST[i], "per": KilnData.OWN[i], "out": false, "asleep": false, "choke": 0.0, "col": Color.WHITE, "flash": 0.0, "hue": Color.WHITE, "rime": 0.0, "puffs": [], "long": 0.0, "wake": 1.0, "left": 0})
		Deep._disc(zone, c, KilnData.RADIUS * KilnData.T, Zone.L_WALK | Zone.L_MAGIC)
	# the old one's throat, and what stands about
	_block(zone, (w.k[2].m + w.k[2].c) / 2, Vector2(w.k[2].m.distance_to(w.k[2].c), 50), w.k[2].u.angle())
	for r in KilnData.RACKS: _block(zone, sq([r[1], r[2]]), Vector2(115 if r[0] == "rack0" else 91, 52 if r[0] == "rack0" else 45), deg_to_rad(KilnData.LEAN))
	w.walls = Settle.shut_boxes(zone.map)                     # (the closed houses are part of the picture: the gust doesn't go through them)
	for h in zone.map.houses: w.walls.append([Settle.way(h).affine_inverse(), Rect2(h.x, h.y, h.w, h.h)])
	w.walls = w.walls.filter(func(b): return (b[0].affine_inverse() * b[1].get_center()).distance_to(sq(KilnData.MIDDLE)) < 1100)
	if state() in ["ready", "done"]: _together()
	if state() == "on": _begin_round()
	var view := Kilns.new()
	view.name = "Kilns"
	view.z_index = 1
	zone.add_child(view)
	_roof(zone)


static func _block(zone: Zone, p: Vector2, size: Vector2, turn := 0.0) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	cs.shape = sh
	b.add_child(cs)
	b.position = p
	b.rotation = turn
	zone.add_child(b)


## The canteen's roof: a waxed cloth over the leaks, and once the commission is done, your tiles. It goes with the roof, so
## it fades with it when you walk in.
static func _roof(zone: Zone) -> void:
	var file := ""
	for h in zone.map.houses: if h.id == "canteen": file = h.roof
	var roofs := zone.find_child("Roofs", true, false)
	if roofs == null: return
	for s in roofs.find_children("*", "Sprite2D", true, false).filter(func(x): return x.name != "Patch" and x.texture != null and x.texture.resource_path == file):
		if s.has_node("Patch"): s.get_node("Patch").free()
		var p := Sprite2D.new()
		p.name = "Patch"
		p.texture = load(DIR + ("tiles" if state() == "done" else "tarp") + ".webp")
		p.centered = s.centered
		p.offset = s.offset
		if state() == "done": p.self_modulate = glaze(_d().el)
		s.add_child(p)


## An element's sheen on fired clay.
static func glaze(el: String) -> Color:
	return {"fire": Color("#ff7a4a"), "lightning": Color("#ffe27a"), "steam": Color("#f3dcd6"), "wind": Color("#bfe0ea")}.get(el, Color.WHITE)


## All three with one breath, for good.
static func _together() -> void:
	for k in w.k:
		k.ph = w.k[0].ph
		k.per = KilnData.BREATH


static func _begin_round() -> void:
	w.lv = 0
	w.miss = 0
	w.wait = 0.0
	w.then = ""
	w.gust = {}
	for q in w.tried: q.t = minf(q.t, 1.5)                   # (the ash falls on them again)
	for k in w.k:
		k.asleep = not lit().has(k.i)
		k.per = KilnData.OWN[k.i]
	if round_n() == 2: _together()


# ---------------------------------------------------------------- the gust

## A nova has gone off (Spells._nova_cast): the air it pushes goes on along the ground. Only one at a time, so a second nova
## that follows by itself adds nothing.
static func gust(el: String, mods: Dictionary) -> void:
	if not on(): return
	var at: Vector2 = mods.get("at", Run.P.position)
	if not in_yard(at) or not w.gust.is_empty() or w.fin >= 0: return
	var g := {"el": el, "at": at, "r": 0.0, "t": 0.0, "hue": _hue(el), "got": {}, "far": [], "hits": [], "said": false, "judge": working() and w.wait <= 0, "a": 1.0}
	for k in w.k: g.hits.append(at.distance_to(k.m))
	# how far it gets each way: to a wall, or to the terrace's edge
	var lv := Heights.level(Run.zone, at)
	for i in WAYS:
		var u := Vector2.from_angle(i * TAU / WAYS)
		var d := 0.0
		while d < KilnData.FAR and not _walled(at + u * (d + 16), lv): d += 16
		g.far.append(d)
	w.gust = g
	w.mark = {}
	for q in w.tried: if q.p.distance_to(at) < 20 and q.t > 2: w.mark = q
	if w.mark.is_empty():
		w.mark = {"p": at, "t": 1e9, "born": w.t, "a": 0.0}
		w.tried.append(w.mark)
	if w.tried.size() > 9: w.tried.pop_front()
	Sound.play("gust", at, -9, 1.25)


## How far your nova's own ring goes from there.
static func flame(at: Vector2) -> float: return KilnData.FLAME if on() and working() and in_yard(at) else INF


static func _walled(p: Vector2, lv: float) -> bool:
	return Settle.in_boxes(w.walls, p) or not is_equal_approx(Heights.level(Run.zone, p), lv)


## When the gust gets to each kiln's fire, in seconds from the first of them: the number everything hangs on.
static func lags(at: Vector2) -> Dictionary:
	var out := {}
	var first := 1e9
	for i in lit():
		out[i] = (at.distance_to(w.k[i].m) + float(w.k[i]["in"])) / KilnData.PACE
		first = minf(first, out[i])
	for i in out: out[i] -= first
	return out


static func _blow(dt: float) -> void:
	var g: Dictionary = w.gust
	g.t += dt
	g.r += KilnData.PACE * dt
	var kind: String = KilnData.NOT.get(g.el, "")
	var last := 0.0
	for k in w.k:
		if k.asleep: continue
		var d: float = g.hits[k.i] + (float(k["in"]) if kind == "" else -36.0 if kind == "burn" else 0.0)      # (what doesn't feed the fire stays at the mouth)
		last = maxf(last, d)
		if g.got.has(k.i) or g.r < d or d > KilnData.FAR: continue
		g.got[k.i] = g.t
		if kind == "": _fed(k, g)
		else: _spoilt(k, g, kind)
	if g.judge and kind == "" and g.got.size() == lit().size():
		g.judge = false
		_judge(g)
	if g.r > maxf(last + 60, 210):
		g.a -= dt * 3.2
		if g.a <= 0: w.gust = {}


## Good air gets to a fire: it flares, and the kiln draws in again from the start.
static func _fed(k: Dictionary, g: Dictionary) -> void:
	k.flash = 1.0
	k.hue = g.hue
	if k.out or k.choke > 0: return
	Sound.play("hit_fire", k.m, -7, .62 + .06 * k.i)
	_sparks(k.m, k.u, 8, g.hue)
	if big() or not working(): return                          # (once they breathe together, only a good one changes their breath)
	k.ph = 0.0


static func _spoilt(k: Dictionary, g: Dictionary, kind: String) -> void:
	if kind != "burn":
		k.flash = 1.0
		k.hue = g.hue
	if working() and not g.said:
		g.said = true
		_shout(g.el, true)
	match kind:
		"out":
			if k.out: return
			k.out = true
			k.rime = 1.0 if g.el == "frost" else 0.0
			w.fix.append(k.i)
			w.lv = 0
			for j in 7: k.puffs.append({"t": -j * .16, "dark": 1.0, "s": randf(), "big": 1.25})
			Sound.play("hit_" + g.el, k.m, -2, .8)
			Sound.play("hit_steam", k.m, 0, .7)
		"choke":
			k.choke = KilnData.BREATH * .9
			k.col = Color(KilnData.TINT[g.el])
			Sound.play("hit_" + g.el, k.m, -2, .9)
			_sparks(k.m, k.u, 10, k.col)
		"burn":
			for i in 30: w.bits.append({"p": k.m + k.u * randf_range(14, 62) + (k.u as Vector2).orthogonal() * randf_range(-34, 34), "v": Vector2(randf_range(-20, 20), randf_range(-60, -10)), "t": randf_range(.4, 1.1), "c": [Color("#ff9a34"), Color("#ffd98a"), Color("#4a5a30")][i % 3], "r": randf_range(2, 5)})
			Sound.play("hit_fire", k.m, -5, 1.2)
		"clang":
			Sound.play("hammer", k.m, -3, 1.3 + .12 * k.i)
			_sparks(k.m, k.u, 10, Color("#ffe2a0"))


## All of them have had it: together, or one of them late or early.
static func _judge(g: Dictionary) -> void:
	var l := lags(g.at)
	var ids: Array = lit()
	if ids.any(func(i): return w.k[i].out or w.k[i].choke > 0): return
	var times: Array = ids.map(func(i): return l[i])
	var spread: float = times.max()
	if spread > KilnData.TOL:
		# which one is out of step: with three, the one furthest from the one in the middle; with two, the late one
		var odd: int = ids[times.find(spread)]
		if ids.size() == 3:
			var by := ids.duplicate()
			by.sort_custom(func(a, b): return l[a] < l[b])
			odd = by[0] if l[by[1]] - l[by[0]] > l[by[2]] - l[by[1]] else by[2]
		w.miss += 1
		if w.miss % 5 == 0 and ids.size() == 3: _shout("hint", true)
		else: _shout("late" if l[odd] > spread / 2 else "early", true, KilnData.NAMES[odd])
		return
	if not big():
		w.mark.good = true
		var n := round_n()
		for i in ids:
			w.k[i].ph = 0.0
			w.k[i].per = KilnData.BREATH
		_shout("good" if n == 0 else "good2", true)
		Sound.play("burst_magic", g.at, -8)
		w.wait = KilnData.BREATH * (1.0 + KilnData.IN) + .6            # (let them be seen: a whole breath of it)
		w.then = "round"
		return
	var ph: float = w.k[ids[0]].ph
	if ph > KilnData.IN + KilnData.LEEWAY and ph < 1 - KilnData.LEEWAY:
		for i in ids: _sparks(w.k[i].m, w.k[i].u, 16, g.hue)               # (it is blown back in your face)
		_shout("when", true)
		return
	for i in ids: w.k[i].ph = 0.0
	w.lv += 1
	Sound.play("burst_magic", g.at, -10, .9 + .15 * w.lv)
	Run.shake = maxf(Run.shake, .1 * w.lv)
	if w.lv < 3:
		_shout_n("up", w.lv - 1)
		return
	_shout("done", true)
	w.fin = 0.0
	if not w.practice:                                    # (kept already: whoever leaves while it burns has done it all the same)
		_d().el = g.el
		_d().run = true
		Save.save()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	for b in w.bits:
		b.p += b.v * dt
		b.v *= exp(-2.6 * dt)
		b.t -= dt
	w.bits = w.bits.filter(func(b): return b.t > 0)
	for q in w.tried:
		q.t -= dt
		q.a = move_toward(q.a, minf(1, maxf(0, q.t) / 1.5), dt * 3)
	w.tried = w.tried.filter(func(q): return q.t > 0)
	w.hot = move_toward(w.hot, float(w.lv) if w.fin < 0 or w.fin < 4.2 else 0.0, dt * (1.6 if w.lv > w.hot else 2.6))
	for k in w.k: _breathe(k, dt)
	if not w.gust.is_empty(): _blow(dt)
	_mend(dt)
	var P := Run.P
	var here := yard().grow(40).has_point(P.position)
	w.look = (w.look as Vector2).lerp((sq(KilnData.MIDDLE) - P.position) * .8 if working() and here else Vector2.ZERO, 1 - exp(-2.5 * dt))
	if w.fin >= 0:
		w.fin += dt
		_singe()
		if w.fin > KilnData.FINISH: _out_they_come()
		return
	if w.wait > 0:
		w.wait -= dt
		if w.wait <= 0: _next()
	if not working(): return
	_singe()
	# gone from the yard for a while, the round begins again (and practice ends)
	w.away = 0.0 if here else w.away + dt
	if w.away > 2.5:
		w.away = -1e9
		w.practice = false
		if state() == "on": _begin_round()
		else:
			w.lv = 0
			for k in w.k: k.asleep = false
			_together()


static func _breathe(k: Dictionary, dt: float) -> void:
	k.flash = maxf(0, k.flash - dt * 1.7)
	k.wake = move_toward(k.wake, 0.0 if k.asleep or k.out else 1.0, dt * 1.4)
	k.rime = maxf(0, k.rime - dt * .16)
	for p in k.puffs: p.t += dt
	k.puffs = k.puffs.filter(func(p): return p.t < PUFF)
	k.choke = maxf(0, k.choke - dt)
	if k.asleep or k.out: return
	var was: float = k.ph
	k.ph += dt / k.per
	if k.ph >= 1:
		k.ph -= 1
		return
	if was < KilnData.IN and k.ph >= KilnData.IN:               # it lets it out
		var lv: int = mini(w.lv, 3) if big() or w.fin >= 0 else -1
		k.long = (KilnData.IDLE if lv < 0 else float((KilnData.OLD if k.i == 2 else KilnData.LONG)[lv])) * KilnData.T
		k.left = 5 + 2 * maxi(0, lv)
		if k.choke > 0:                                          # and out goes what was choking it
			k.choke = 0.0
			_sparks(k.m, k.u, 26, k.col)
			k.long *= .6
		var P := Run.P
		if P.position.distance_to(k.c) < 900: Sound.play("gust", k.c, -15 + 4 * maxi(0, lv), .55)
		if lv >= 0: Sound.play("hit_fire", k.m, -8 + 2 * lv, .5)
	if k.left > 0 and k.ph > KilnData.IN + .05 * (6 - mini(k.left, 6)):
		k.left -= 1
		k.puffs.append({"t": 0.0, "dark": 0.0, "s": randf(), "big": 1.0 + .13 * (w.lv if big() else 0)})
		if big() and k.left % 2 == 0: _sparks(k.c, Vector2(.6, -.5).rotated(randf_range(-2, 2)), 3, Color("#ffd98a"))


## How far a mouth's flame comes out now, in units.
static func tongue(k: Dictionary) -> float:
	if k.ph < KilnData.IN or k.asleep or k.out or k.choke > 0: return 0.0
	var e: float = (k.ph - KilnData.IN) / (1 - KilnData.IN)
	return k.long * smoothstep(0, .16, e) * (1 - smoothstep(.62, .9, e))


## How much fire shows, 0 to 1: little as it draws in, all of it as it lets it out.
static func glow(k: Dictionary) -> float:
	var a: float = lerpf(.5, .16, smoothstep(0, .8, k.ph / KilnData.IN)) if k.ph < KilnData.IN else 0.0
	if k.ph >= KilnData.IN:
		var e: float = (k.ph - KilnData.IN) / (1 - KilnData.IN)
		a = .16 + .84 * smoothstep(0, .14, e) - .5 * smoothstep(.6, 1, e)
	return clampf(a * k.wake + k.flash * .6 * k.wake, 0, 1.2) * (.25 if k.choke > 0 else 1.0)


## In the way of a tongue of the big fire: it singes you and throws you back, and the fire loses a colour. It costs no health.
static func _singe() -> void:
	var P := Run.P
	if not big() and w.fin < 0 or Run.time - w.sing < 1.1 or P.iframes > 0: return
	for k in w.k:
		var ln := tongue(k)
		if ln < 20: continue
		var d: Vector2 = P.position - k.m
		var x: float = d.dot(k.u)
		var y: float = d.dot(k.u.orthogonal())
		if x < -10 or x > ln + 8 or absf(y) > KilnData.WIDE * (1 - .35 * x / ln) + 9: continue
		w.sing = Run.time
		var push: Vector2 = (k.u.orthogonal() * (1.0 if y >= 0 else -1.0) + k.u * .35).normalized() * KilnData.PUSH
		P.kx += push.x
		P.ky += push.y
		Sound.play("hit_fire", P.position, 0, 1.1)
		_sparks(P.position, push.normalized(), 14, Color("#ffb24a"))
		Run.shake = maxf(Run.shake, .22)
		if w.fin < 0:
			w.lv = maxi(0, w.lv - 1)
			_shout("singed", true)
		return


## A kiln that was put out: Madda goes and lights it, one after another. If she isn't there to do it, it takes its time.
static func _mend(dt: float) -> void:
	if w.fix.is_empty(): return
	w.fix_t += dt
	var k: Dictionary = w.k[w.fix[0]]
	var me: Dictionary = Run.people.get("potter", {})
	var there: bool = not me.is_empty() and not me.gone and (me.at as Vector2).distance_to(k.go) < 8
	if not there: w.fix_t = minf(w.fix_t, 1.0) if not me.is_empty() and not me.gone else w.fix_t
	if w.fix_t < (2.0 if there else 7.0): return
	w.fix_t = 0.0
	w.fix.pop_front()
	k.out = false
	k.ph = w.k[0].ph if big() and k.i > 0 else 0.0
	k.flash = 1.0
	k.hue = Color("#ffb24a")
	_sparks(k.m, k.u, 12, Color("#ffb24a"))
	Sound.play("hit_fire", k.m, -4, .8)
	if w.fix.is_empty():
		if big() or state() in ["ready", "done"]: _together()
		if working(): _shout("relit", true)


static func _next() -> void:
	if w.then != "round" or state() != "on": return
	w.then = ""
	var d := _d()
	d.round = int(d.round) + 1
	_begin_round()
	_shout_n("round", int(d.round) - 1)
	Save.save()


## The big fire has burned: the tiles are out.
static func _out_they_come() -> void:
	w.fin = -1.0
	w.lv = 0
	if w.practice:
		w.practice = false
		return
	var d := _d()
	d.erase("run")
	d.state = "ready"
	for i in 26: w.bits.append({"p": sq(KilnData.PALLET) + Vector2(randf_range(-36, 36), randf_range(-24, 24)), "v": Vector2.from_angle(randf() * TAU) * randf_range(10, 60), "t": randf_range(.5, 1.1), "c": Color("#cfc6ba"), "r": randf_range(3, 7)})
	Sound.play("latch", sq(KilnData.PALLET), 0, .8)
	Commission.ready(KilnData.QUEST)


static func _shout(what: String, now := false, who := "") -> void:
	if not now and Run.time - w.said < 2.2: return
	w.said = Run.time
	var line: String = KilnData.BARKS[what][randi() % KilnData.BARKS[what].size()]
	Commission.say("potter", T(line).format({"kiln": T(who)}) if who != "" else line)


## One line of a list, by its place.
static func _shout_n(what: String, n: int) -> void:
	w.said = Run.time
	Commission.say("potter", KilnData.BARKS[what][clampi(n, 0, KilnData.BARKS[what].size() - 1)])


static func look_away() -> Vector2: return w.get("look", Vector2.ZERO)


static func _sparks(p: Vector2, u: Vector2, n: int, c: Color) -> void:
	for i in n: w.bits.append({"p": p + u.orthogonal() * randf_range(-10, 10), "v": u.rotated(randf_range(-.7, .7)) * randf_range(50, 230), "t": randf_range(.35, .85), "c": c.lightened(randf() * .3), "r": randf_range(1.4, 3.4)})


static func _hue(el: String) -> Color: return Color(KilnData.TINT[el]) if KilnData.TINT.has(el) else Color(MagicData.ELEMENTS[el].c)


# ---------------------------------------------------------------- the talk

static func now() -> String:
	if state() == "on": return KilnData.NOW.rounds[mini(int(_d().round), 2)]
	return KilnData.NOW.get(state(), Quests.def(KilnData.QUEST).desc)


## At her place in the yard while there is work, or by the kiln she has to light again.
static func home(id: String) -> Variant:
	if id != "potter" or not on(): return null
	if not w.fix.is_empty(): return w.k[w.fix[0]].go
	return sq(KilnData.MADDA) if working() else null


static func facing(id: String) -> Variant:
	if id != "potter" or not on(): return null
	if not w.fix.is_empty(): return (w.k[w.fix[0]].m - w.k[w.fix[0]].go).angle()
	return (Run.P.position - sq(KilnData.MADDA)).angle() if working() else null


static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not on(): return {}
	if id == "canteen_cook" and state() != "ready" and Run.time - w.get("soup", -99.0) > 40:
		w.soup = Run.time
		return Quests._say(n, T(KilnData.DRY if state() == "done" else KilnData.LEAKS), [{"label": T("Farewell"), "fn": close}])
	if id != "potter": return {}
	var d := _d()
	if Karma.hostile("workshops"): return Quests._say(n, T(KilnData.COLD), [{"label": T("Leave"), "fn": close}])
	var bye := [{"label": T("Farewell"), "fn": close}]
	var take := {"label": T(KilnData.TAKE), "fn": func():
		begin()
		close.call()}
	match d.state:
		"":
			if not Rules.unlocked("nova"): return Quests._say(n, T(KilnData.NEED), bye)
			if not KilnData.STOKE.any(func(el): return Rules.unlocked(el)): return Quests._say(n, T(KilnData.NEED_STOKE), bye)
			return Quests._say(n, T(KilnData.ASK), [take, {"label": T(KilnData.HOW), "fn": func():
				Run.dialog_next = Quests._say(n, T(KilnData.TOLD), [take, {"label": T("Not now"), "fn": close}])
				reopen.call()}, {"label": T("Not now"), "fn": close}])
		"on": return Quests._say(n, T(KilnData.WORKING[round_n()]), [{"label": T("On my way"), "fn": close}, {"label": T(KilnData.HOW), "fn": func():
			Run.dialog_next = Quests._say(n, T(KilnData.TOLD), [{"label": T("On my way"), "fn": close}])
			reopen.call()}])
		"ready": return Quests._say(n, T(KilnData.DONE_ASK).format({"mark": T(KilnData.MARK.get(d.el, ""))}), [{"label": T(KilnData.LEARN).format({"xp": Quests.def(KilnData.QUEST).xp}), "fn": func():
			d.state = "done"
			Commission.finish(KilnData.QUEST, "nova", KilnData.LEARNED)
			_roof(Run.zone)
			close.call()}])
		"done": return Quests._say(n, Commission.chat(id, KilnData.AFTER), [{"label": T(KilnData.PRACTISE), "fn": func():
			practise()
			close.call()}] + bye)
	return {}


static func begin() -> void:
	var d := _d()
	d.state = "on"
	d.round = 0
	Commission.start(KilnData.QUEST)
	_begin_round()
	_shout("start", true)


static func practise() -> void:
	w.practice = true
	w.away = 0.0
	_begin_round()
	_shout("practise", true)


# ---------------------------------------------------------------- how it looks

const DIR := "res://assets/kilns/"               # 3 px a unit (tools/carto/kilns.py)
const WAYS := 96                                 # the gust's circle, in this many parts
const PUFF := 5.2                                # seconds a puff of smoke lasts
const ASH := Color("#d8d0c4")

static var _tex := {}
static var _at := {}
var _light: Node2D
var _smoke: Node2D
var _puff: GradientTexture2D


static func _pic(name: String) -> Texture2D:
	if not _tex.has(name): _tex[name] = load(DIR + name + ".webp")
	return _tex[name]


## One of the pictures, with its middle at p.
static func pic(c: CanvasItem, name: String, p: Vector2, mod := Color.WHITE, px := 3.0) -> void:
	if _at.is_empty(): _at = JSON.parse_string(FileAccess.get_file_as_string(DIR + "art.json"))
	c.draw_texture_rect(_pic(name), Rect2(p + Vector2(_at[name][0], _at[name][1]), _pic(name).get_size() / px), false, mod)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_puff = GradientTexture2D.new()
	_puff.gradient = Gradient.new()
	_puff.gradient.offsets = PackedFloat32Array([0, .45, 1])
	_puff.gradient.colors = PackedColorArray([Color(1, 1, 1, .95), Color(1, 1, 1, .5), Color(1, 1, 1, 0)])
	_puff.fill = GradientTexture2D.FILL_RADIAL
	_puff.fill_from = Vector2(.5, .5)
	_puff.fill_to = Vector2(1, .5)
	_light = Node2D.new()
	_light.material = CanvasItemMaterial.new()
	(_light.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.draw.connect(_halos)
	add_child(_light)
	_smoke = Node2D.new()
	_smoke.z_as_relative = false
	_smoke.z_index = 7                                        # over the roofs
	_smoke.draw.connect(_puffs)
	add_child(_smoke)


func _process(_dt: float) -> void:
	queue_redraw()
	_light.queue_redraw()
	_smoke.queue_redraw()
	_smoke.modulate = Daytime.tint()


func _seen(far := 760.0) -> bool:
	return Kilns.on() and not get_parent().is_queued_for_deletion() and Run.P != null and Kilns.yard().grow(far).has_point(Run.P.position)


## The fire's two colours now: its body and its heart.
static func _fire(h: float) -> Array:
	var i := clampi(int(h), 0, 2)
	var f := clampf(h - i, 0, 1)
	var a: Array = KilnData.HOT[i]
	var b: Array = KilnData.HOT[i + 1]
	return [Color(a[0]).lerp(Color(b[0]), f), Color(a[1]).lerp(Color(b[1]), f)]


func _draw() -> void:
	if not _seen(): return
	var W := Kilns.w
	Kilns.pic(self, "soot", Vector2.ZERO, Color.WHITE, 1.0)
	Kilns.pic(self, "ash", Vector2.ZERO, Color.WHITE, 1.0)
	for q in W.tried: _patch(q)
	if not W.gust.is_empty(): _ring(W.gust)
	var lying := ["pallet", "fired"] if Kilns.state() == "ready" else ["pallet"]
	for r in KilnData.RACKS + lying.map(func(n): return [n, KilnData.PALLET[0], KilnData.PALLET[1]]):
		draw_set_transform(Kilns.sq([r[1], r[2]]), deg_to_rad(KilnData.LEAN))
		Kilns.pic(self, r[0], Vector2.ZERO, Kilns.glaze(Kilns._d().el) if r[0] == "fired" else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	for k in W.k: _drawn_in(k)
	for k in W.k: _tongue(k)
	for k in W.k:
		Kilns.pic(self, "kiln%d" % k.i, k.c)
		_holes(k)
	for b in W.bits: draw_circle(b.p, b.r, Color(b.c, minf(1, b.t * 2.5)))


## Where you have blown: the ash is gone, and lies in a rim round it. The one that did it stays marked in light.
func _patch(q: Dictionary) -> void:
	var r: float = 58.0 * smoothstep(0, .35, W_t() - q.born)
	if r < 2: return
	draw_circle(q.p, r, Color(.07, .06, .07, .3 * q.a))
	for i in 3: draw_arc(q.p, r + i * 2.6, 0, TAU, 56, Color(ASH, [.5, .34, .16][i] * q.a), 3.0, true)
	if q.get("good", false): draw_arc(q.p, r - 7, 0, TAU, 56, Color(1, .82, .45, .75 * q.a), 2.5, true)


static func W_t() -> float: return Kilns.w.t


## The gust along the ground: a band of lifted ash with your element in its edge, that goes round walls and falls apart.
func _ring(g: Dictionary) -> void:
	var r: float = g.r
	var a: float = g.a * smoothstep(20, 90, r) * (1 - smoothstep(KilnData.FAR * .8, KilnData.FAR, r))
	if a <= .01: return
	var hue: Color = g.hue
	var run := PackedVector2Array()
	for i in WAYS + 1:
		var j := i % WAYS
		if g.far[j] >= r:
			run.append(g.at + Vector2.from_angle(j * TAU / WAYS) * r)
			if i < WAYS: continue
		if run.size() > 1:
			draw_polyline(run, Color(.05, .04, .05, .2 * a), 34.0, true)
			for l in 3: draw_polyline(run, Color(ASH, [.16, .24, .34][l] * a), [40.0, 25.0, 12.0][l], true)
			draw_polyline(run, Color(hue, .85 * a), 5.0, true)
			draw_polyline(run, Color(hue.lightened(.7), .9 * a), 1.8, true)
		run = PackedVector2Array()
	for i in 110:                                             # and what it carries along
		var way := fmod(i * .61803, 1.0) * TAU
		var back := 6 + 42 * fmod(i * .7548, 1.0)
		var d := r - back + 8 * sin(W_t() * 9 + i)
		if d < 14 or g.far[int(way / TAU * WAYS) % WAYS] < r: continue
		var c: Color = [ASH, ASH.darkened(.25), hue][i % 3]
		draw_circle(g.at + Vector2.from_angle(way) * d, 1.5 + 2.2 * fmod(i * .37, 1.0), Color(c, a * (1 - back / 60)))


## Drawing in: the air by the mouth is seen to go to it, with the ash it lifts.
func _drawn_in(k: Dictionary) -> void:
	if k.ph > KilnData.IN or k.wake < .5 or k.choke > 0: return
	var n: Vector2 = k.u.orthogonal()
	var all: float = sin(PI * k.ph / KilnData.IN) * k.wake
	var far: float = 78.0 + 16.0 * (Kilns.w.lv if Kilns.big() else 0)
	for i in 15:
		var h := fmod(W_t() * 1.25 + i * .618, 1.0)
		var side := (fmod(i * .7548, 1.0) - .5) * 2
		var a := _air(k, n, far, side, h)
		var b := _air(k, n, far, side, minf(1, h + .16))
		draw_line(a, b, Color(1, .95, .86, .6 * all * sin(PI * h)), 2.4, true)


func _air(k: Dictionary, n: Vector2, far: float, side: float, h: float) -> Vector2:
	return k.m + k.u * (far * (1 - h) - 8 * h) + n * side * lerpf(58, 7, pow(h, .7))


## Letting it out: a tongue of flame from the mouth, over the ground.
func _tongue(k: Dictionary) -> void:
	var ln := Kilns.tongue(k)
	if ln < 5: return
	var c := Kilns._fire(Kilns.w.hot)
	var n: Vector2 = k.u.orthogonal()
	var fat := clampf(ln / 100.0, .42, 1.0)
	for l in 4:
		var pts := PackedVector2Array()
		var back := PackedVector2Array()
		var long: float = ln * [1.0, .9, .72, .5][l]
		var wide: float = KilnData.WIDE * fat * [1.18, .92, .62, .34][l]
		for i in 15:
			var t := i / 14.0
			var lick := sin(t * 9 - W_t() * 17 + k.i * 2) * 5 * t * fat
			var b := wide * pow(sin(PI * minf(1, .3 + t * .7)), .8) * (1 + .13 * sin(t * 15 - W_t() * 23 + l))
			pts.append(k.m + k.u * (long * t - 6) + n * (lick + b))
			back.append(k.m + k.u * (long * t - 6) + n * (lick - b))
		back.reverse()
		_soft(pts + back, [Color(c[0].darkened(.12), .55), Color(c[0], .9), Color(c[1], .95), Color(c[1].lightened(.65), .95)][l])


## The fire seen through the holes: the crown's, the mouth and, in the old one's throat, the grates.
func _holes(k: Dictionary) -> void:
	var g := Kilns.glow(k)
	var c := Kilns._fire(Kilns.w.hot)
	var hue: Color = c[0].lerp(k.hue, k.flash * .5)
	var heart: Color = c[1].lerp((k.hue as Color).lightened(.5), k.flash * .5)
	var n: Vector2 = k.u.orthogonal()
	var f := 1 + .06 * sin(W_t() * 11 + k.i * 2) + .04 * sin(W_t() * 23 + k.i)
	if g > .02:
		draw_circle(k.c, KilnData.HOLE, Color(hue.darkened(.35), minf(1, g * 1.5)), true, -1, true)
		for l in 3: draw_circle(k.c, minf(KilnData.HOLE - 1, (5 + 11 * g) * f) * [1.0, .72, .42][l], Color([hue, heart, heart.lightened(.6)][l], minf(1, .25 + g)), true, -1, true)
		for l in 3:
			var q: float = [1.0, .74, .46][l]
			var d: float = KilnData.DEEP - 2
			var b: float = (KilnData.HALF - 1.5) * q
			var a0: Vector2 = k.m - k.u * d + k.u * (d * (1 - q) * .5)
			var a1: Vector2 = k.m - k.u * (d * (1 - q) * .3)
			_soft(PackedVector2Array([a0 - n * b, a1 - n * b, a1 + n * b, a0 + n * b]), Color([hue.darkened(.2), heart, heart.lightened(.6)][l], minf(1, (.2 + g) * [1.0, .9, .8][l]) * minf(1, g * 3)))
	if k.i == 2:
		var gu: Dictionary = Kilns.w.gust
		var s: float = gu.r - gu.hits[2] if not gu.is_empty() else -99.0        # how far down the throat the gust is
		for e in KilnData.GRATES:
			var p: Vector2 = k.m - k.u * e
			var by := maxf(0, 1 - absf(s - e) / 26) if s > -10 and s < k["in"] + 30 and k.wake > .5 else 0.0
			var on := maxf(g * (.28 + .5 * e / 102), by)
			draw_set_transform(p, k.u.angle())
			if on > .03:
				var col := hue.lerp(gu.hue, by) if by > 0 else hue
				draw_rect(Rect2(-5.9, -7.4, 11.8, 14.8), Color(col, minf(1, on * 1.3)))
				draw_rect(Rect2(-3.4, -5, 6.8, 10), Color(heart.lerp(Color.WHITE, by * .7), minf(1, on * 1.1)))
			for b in 3: draw_line(Vector2(-6.4, -4.6 + b * 4.6), Vector2(6.4, -4.6 + b * 4.6), Color("#2b272c"), 1.7)
		draw_set_transform(Vector2.ZERO)
	if k.rime > 0:
		for i in 14: draw_circle(k.m + n * ((fmod(i * .618, 1.0) - .5) * 40) + k.u * (fmod(i * .7548, 1.0) * 16 - 8), 2 + 3 * fmod(i * .37, 1.0), Color(.9, .97, 1, .8 * k.rime))
	if k.choke > 0: Kilns.pic(self, "heap", k.m + k.u * 2, Color(k.col, minf(1, k.choke * 4)))


## The light the fire throws, round the crown and on the ground before the mouth.
func _halos() -> void:
	if not _seen(): return
	var h: float = Kilns.w.hot
	var light := Color(KilnData.LIGHT[mini(int(h), 3)]).lerp(Color(KilnData.LIGHT[mini(int(h) + 1, 3)]), h - int(h))
	var hot: float = 1 + .14 * h
	for k in Kilns.w.k:
		var g: float = Kilns.glow(k)
		if g < .03: continue
		var hue: Color = light.lerp(k.hue, k.flash * .4)
		var r := (54 + 34 * g) * hot
		_light.draw_texture_rect(_puff, Rect2(k.c - Vector2(r, r), Vector2(r, r) * 2), false, Color(hue, .3 * g))
		var ln := Kilns.tongue(k)
		var p: Vector2 = k.m + k.u * (16 + ln * .5)
		r = (92 + 70 * g) * hot + ln * .45
		_light.draw_texture_rect(_puff, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color(hue, (.42 - .05 * h) * g))


## A kiln's breath, seen from afar: a round puff from the crown each time it lets it out, carried off to the north-east.
func _puffs() -> void:
	if not _seen(1000): return
	for k in Kilns.w.k:
		for p in k.puffs:
			if p.t < 0: continue
			var h: float = p.t / PUFF
			var at: Vector2 = k.c + Vector2(h * 190 + sin(h * 7 + p.s * 9) * 12, -h * 142 + sin(h * 5 + p.s * 5) * 9)
			var r: float = (19 + 56 * pow(h, .7)) * p.big
			var a: float = smoothstep(0, .05, h) * pow(1 - h, 1.1)
			var col := Color("#d9d1c8").lerp(Color("#f6f2ec"), minf(1, h * 2.2)).lerp(Color("#221d20"), p.dark * .92)
			_smoke.draw_texture_rect(_puff, Rect2(at + Vector2(5, 7) - Vector2(r, r), Vector2(r, r) * 2), false, Color(.2, .17, .19, .3 * a))
			_smoke.draw_texture_rect(_puff, Rect2(at - Vector2(r, r), Vector2(r, r) * 2), false, Color(col, .95 * a))
	# and what is left of a singe, over you
	var ago: float = Run.time - Kilns.w.sing
	if ago < 1.6 and Run.P != null:
		for i in 5:
			var h := fmod(ago * .8 + i * .2, 1.0)
			_smoke.draw_texture_rect(_puff, Rect2(Run.P.position + Vector2(h * 26 + sin(i * 2.0) * 9, -h * 30) - Vector2.ONE * (6 + 10 * h), Vector2.ONE * 2 * (6 + 10 * h)), false, Color(.2, .18, .18, .5 * (1 - h) * minf(1, (1.6 - ago) * 2)))


## A filled shape with a smooth edge. Drawn near its own middle: so far from the map's corner small ones can't be cut up.
func _soft(pts: PackedVector2Array, c: Color) -> void:
	var o := pts[0]
	var q := PackedVector2Array()
	for p in pts: q.append(p - o)
	draw_set_transform(o)
	if Geometry2D.triangulate_polygon(q).size() > 0: draw_colored_polygon(q, c)
	q.append(q[0])
	draw_polyline(q, c, 1.0, true)
	draw_set_transform(Vector2.ZERO)

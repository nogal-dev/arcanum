class_name Surge
## "The great tide" (v0.129, docs/zona-marisma-misiones.md §5; places and numbers in SurgeData, words in SurgeWords, who says what in
## SurgeTalk, how it looks in SurgeArt). It begins by itself the first time you go near the Archive's window with the Rime Witch
## settled: the sea comes over everything, and goes for the village. A dyke with three breaches; people holding on to posts; and the
## wave. You can't lose it: you lose the village, piece by piece. What you did before is who comes.
##
## Save.d.surge: state "" (not yet), "night", "tell", "done"; gaps: how many the sea got through; drowned; houses: how many are under
## the water until the Archive is quiet; halla: "saved" (by Wystan), "lost" (in the Archive), "out", or "dead" (before this).

## {world, zone, ph "opens" / "dyke" / "row" / "wave" / "", t, st: since this part began, rise, gaps, water, hit}
static var w := {}
static var _full = null
static var _go := false

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SurgeData.T
static func _d() -> Dictionary:
	var d = Save.d.get("surge")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.surge = {}
	Save.d.surge.merge({"state": "", "gaps": 0, "drowned": [], "houses": 0, "halla": ""})
	_full = Save.d.surge
	return Save.d.surge
static func _is() -> bool: return Save.d.get("surge") is Dictionary
static func state() -> String: return Save.d.surge.get("state", "") if _is() else ""
static func halla() -> String: return Save.d.surge.get("halla", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func mode() -> String: return w.ph if on() else ""
static func taken(zone_id: String) -> bool: return zone_id == SurgeData.ZONE and _go
static func drowned(id: String) -> bool: return _is() and Save.d.surge.get("drowned", []).has(id)
static func houses() -> int: return 0 if not _is() or Save.d.seals.has("tides") else int(Save.d.surge.get("houses", 0))


## Everything it waits for: the Witch settled, and nobody else's night or work in hand.
static func due() -> bool:
	return state() == "" and not Save.d.seals.has("tides") and Witch.end() != "" and Witch.state() == "done" and ReedNight.state() == "done" and ReedNight.mode() == "" and Beacon.mode() == "" and not Knell.towing() and not Hermit.towing() and mode() == ""


## (Exits) The Archive doesn't open before the sea has had its night; and nobody leaves in the middle of it.
static func holds(ex: Dictionary) -> String:
	if mode() != "": return SurgeWords.NOT_NOW
	if String(ex.to).begins_with("archive") and Run.zone.id == SurgeData.ZONE and due():
		_open()
		return SurgeWords.SEES[0]
	return ""


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id == SurgeData.INSIDE and halla() == "lost" and not Save.d.seals.has("tides"):
		w = {"world": world, "zone": zone, "ph": "", "t": 0.0, "in": true}
		var m := Mates.add(world, Mate.make("halla", sq(SurgeData.DOOR), Mate.pic("halla", ""), 1))
		m.prized = true
		m.look = PI / 2
		return SurgeArt.lay(zone)
	if zone.id != SurgeData.ZONE:
		_go = false
		return
	w = {"world": world, "zone": zone, "ph": "", "t": 0.0, "st": 0.0, "rise": 0.0, "gaps": [], "water": [], "next": 5.0, "i": 0, "bark": 2.0, "ice": 0.0}
	if _go: _night()
	_go = false
	if state() == "tell" and Save.d.quests.has(SurgeData.QUEST): Save.d.quests[SurgeData.QUEST].state = "ready"
	# the Archive is quiet: she comes out with you
	if halla() == "lost" and Save.d.seals.has("tides"):
		_d().halla = "out"
		People.add("halla", "surge_out")
		Karma.shift(3)
		Run.toast(T(SurgeWords.OUT_TOAST), Color("#bfe4ff"))
		Save.save()
	SurgeArt.lay(zone)


## The window draws a breath.
static func _open() -> void:
	var d := _d()
	d.state = "night"
	Commission.start(SurgeData.QUEST)
	w.ph = "opens"
	w.st = 0.0
	Run.banner = {"name": T(SurgeWords.OPENS), "sub": "", "t": 3.4}
	Run.toast(T(SurgeWords.SEES[0]), Color("#bfe4ff"))
	Run.shake = maxf(Run.shake, .3)
	Sound.play("groan", sq(SurgeData.WINDOW), 6, .5)
	if Save.d.seals.is_empty() or not Rumours.holds("done:knell"): return
	Sound.play("bell", null, -10, .5)


static func _enter(at: Vector2, title := "") -> void:
	var world: GameWorld = w.world
	world.enter_zone(SurgeData.ZONE, at)
	Run.fade = 2.0
	Run.banner = {"name": T(title), "sub": "", "t": 3.0} if title != "" else {"name": "", "sub": "", "t": 0.0}


static func _night() -> void:
	Sight.night = true
	Sight.lamps = lamps
	Night.lay(w.zone)
	_d().state = "night"
	_d().drowned = []
	if Save.d.quests.has(SurgeData.QUEST): Save.d.quests[SurgeData.QUEST].state = "active"
	w.rise = 1.0
	w.ph = "dyke"
	for i in SurgeData.GAPS.size():
		var p := sq(SurgeData.GAPS[i])
		w.gaps.append({"p": p, "k": 0.0, "el": "", "e": Spire._stand_in(w.world, p, SurgeData.GAP_R, "surge-gap%d" % i)})
	for m in Mates.people(): Mates.drop(m)      # (those who live in the village: tonight they are here)
	Tide.w.boats[0].p = sq(SurgeData.BOAT)
	Tide.w.safe = sq(SurgeData.DYKE_YOU)
	for id in crew():
		var m := Mates.add(w.world, Mate.make(id, sq(SurgeData.DYKE_YOU) + Vector2(60 if id == "marl" else -60, -20), Mate.pic(id, ""), 4))
		m.busy = true
	if crew().is_empty(): Run.toast(T(SurgeWords.ALONE), Color("#e8dcc0"))
	if Knell.end() == "hermitage": Run.toast(T(SurgeWords.WARNED), Color("#e8c878"))


static func crew() -> Array: return SurgeData.CREW.filter(func(id): return not ReedNight.lost(id) and not (id == "marl" and not _marl()))
static func _marl() -> bool: return Sinking._d().marl or ReedNight._d().marl_is == "safe"
static func there(id: String) -> bool:
	if ReedNight.lost(id): return false
	match id:
		"gil": return ReedNight._d().gil == "safe"
		"abel": return not Beacon.gone_abel()
		"marl": return _marl()
		"wystan": return ReedNight._d().lowen != "told"      # (he is up the coast, asking after his brother)
	return true
## He has seen her ice with his own eyes.
static func friend() -> bool: return there("wystan") and Witch._d().wystan in ["seen", "edge", "home"]


static func lamps() -> Array:
	var out := []
	if not on() or w.ph == "": return out
	for id in ["tilde", "marl"]:
		var m := Mates.by(id)
		if m != null: out.append([m.position, 230.0, .8, null, "#ffbf6a"])
	for s in ReedData.LANTERNS: if int(s) % 2 == 0: out.append([ReedNight.lantern(s), 230.0, .8, null, "#ffbf6a"])
	for g in w.gaps: out.append([g.p, 150.0, .5, null, "#bfe4ff"])
	for k in w.water: if k.st == "in": out.append([k.m.position, 260.0 if Beacon.lit() else 90.0, .9 if Beacon.lit() else .35, null, MagicData.ELEMENTS[Beacon.el()].c if Beacon.lit() else "#ffbf6a"])
	if w.ph == "wave":
		out.append([sq(SurgeData.BOARDS), 520.0 if w.ice > 0 else 200.0, .9, null, "#9fd8ff"])
	return out


# ---------------------------------------------------------------- the water (Tide)

static func up() -> bool: return on() and w.get("rise", 0.0) > 0
static func levels(was: Dictionary) -> Dictionary:
	if not up(): return was
	var l := lerpf(Tide.w.get("before", was.high), SurgeData.LEVEL, smoothstep(0, 1, w.rise))
	return {"low": l, "high": l}
## A house of the village the sea has taken: nothing to stand on there.
static func sunk(p: Vector2) -> bool:
	if not on() or w.has("in"): return false
	for i in mini(houses(), SurgeData.HOUSES.size()):
		var h: Array = SurgeData.HOUSES[i]
		var c := sq(h)
		if p.distance_squared_to(c) > 130000: continue
		var q := (p - c).rotated(-deg_to_rad(h[4])) / SurgeData.T
		if absf(q.x) < h[2] - .4 and absf(q.y) < h[3] - .4: return true
	return false


# ---------------------------------------------------------------- the dyke

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("surge-")
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or w.ph != "dyke" or not el in SurgeData.HOLDS: return
	var g: Dictionary = w.gaps[int(e.trouble.right(1))]
	if g.k >= 1 or Run.time - float(g.get("at", -9.0)) < .1: return
	g.at = Run.time
	g.el = el
	Run.ring(e.x, e.y, 60, Color(MagicData.ELEMENTS[el].c), .4)
	_fill(g, SurgeData.FLOW if form in SpireData.HELD_FORMS else SurgeData.HIT)


static func _fill(g: Dictionary, by: float) -> void:
	if g.k >= 1: return
	g.k = minf(1, g.k + by)
	if g.k < 1: return
	Run.E.erase(g.e)
	g.e.queue_free()
	g.e = null
	Sound.play("hit_earth", g.p, 0, .7)
	Run.toast(T(SurgeWords.SHUT), Color("#cfe8b0"))


static func open_gaps() -> Array: return w.get("gaps", []).filter(func(g): return g.k < 1)


static func _dyke(dt: float) -> void:
	var open := open_gaps()
	for g in open: if g.e != null: g.e.hp = g.e.max
	# whoever fills them goes to the one that needs them, and not to the same
	for i in crew().size():
		var m := Mates.by(crew()[i])
		if m == null or not m.standing() or open.is_empty(): continue
		if not w.has("job%d" % i) or w["job%d" % i].k >= 1:
			var free := open.filter(func(g): return not range(2).any(func(j): return j != i and is_same(w.get("job%d" % j), g)))
			w["job%d" % i] = (free if not free.is_empty() else open).reduce(func(a, b): return a if a.p.distance_to(m.position) <= b.p.distance_to(m.position) else b)
		var g: Dictionary = w["job%d" % i]
		var at: Vector2 = g.p + Vector2(-34 if i == 0 else 34, -52)
		m.home = at
		var bothered := Run.E.any(func(e): return e.trouble == "" and e.hp > 0 and e.position.distance_to(m.position) < SurgeData.BOTHER)
		m.busy = not bothered
		if m.position.distance_to(at) > 26: Sinking._go(m, at, 150.0)
		elif not bothered:
			m.look = (g.p - m.position).angle()
			m.still_as = "push%d" % (1 + int(w.t * 3) % 2)
			_fill(g, SurgeData.SACKS * dt)
		if bothered or m.position.distance_to(at) > 26: m.still_as = ""
	w.bark -= dt
	if w.bark <= 0 and not crew().is_empty():
		w.bark = randf_range(7, 10)
		var id: String = crew()[w.i % crew().size()]
		var L: Array = SurgeWords.MARL if id == "marl" else SurgeWords.TILDE
		if Mates.by(id) != null and Mates.by(id).standing(): Mates.by(id).say(L[w.i % L.size()], true)
		w.i += 1
	w.next -= dt
	if w.next <= 0 and not open.is_empty():
		w.next = SurgeData.COMES
		_come(open[w.i % open.size()].p)
	if open.is_empty() or w.st > SurgeData.DYKE: _leave()


static func _come(p: Vector2) -> void:
	var lv := int(Rules.zone_levels(SurgeData.ZONE)[1]) + 1
	var types: Array = SurgeData.KINDS[w.get("lot", 0) % SurgeData.KINDS.size()]
	w.lot = w.get("lot", 0) + 1
	for i in types.size():
		var e := Enemy.make(types[i], p + Vector2(-50 + 100 * i, 300), lv)
		e.aggro = true
		w.world.add_creature(e)
		Run.ring(e.x, e.y, 40, Color("#9fd0ff"), .6)


## It holds, or the sea has got through: either way there are people in the water.
static func _leave() -> void:
	var n := open_gaps().size()
	_d().gaps = n
	for g in open_gaps():
		Run.E.erase(g.e)
		g.e.queue_free()
		g.e = null
	Run.toast(T(SurgeWords.ALL_SHUT if n == 0 else SurgeWords.GAVE), Color("#ffb08a"))
	if n > 0:
		Run.shake = maxf(Run.shake, .4)
		Sound.play("groan", Run.P.position, 4, .7)
	for id in crew(): if Mates.by(id) != null: Mates.by(id).still_as = ""
	w.ph = "row"
	w.st = 0.0
	var ids := SurgeData.PEOPLE.filter(func(id): return there(id) and not (id == "abel" and Beacon.lit()))
	ids.resize(mini(ids.size(), 2 if Knell.end() == "village" else 3))
	for i in ids.size():
		var q: Array = SurgeData.POSTS[i]
		var m := Mates.add(w.world, Mate.make(ids[i], sq(q), Mate.pic(ids[i], ""), 3))
		m.busy = true
		m.mind = "work"
		m.prized = true
		var left: float = q[2] + (SurgeData.WARNED if Knell.end() == "hermitage" else 0.0)
		w.water.append({"id": ids[i], "m": m, "left": left, "all": left, "st": "in", "cry": 1.0 + i * 1.4})
	if Knell.end() == "village": Run.toast(T(SurgeWords.INDOORS), Color("#e8c878"))
	if Beacon.lit(): Run.toast(T(SurgeWords.LIT), Color("#fff0c0"))


# ---------------------------------------------------------------- the people

static func _row(dt: float) -> void:
	for i in w.water.size():
		var k: Dictionary = w.water[i]
		if k.st != "in": continue
		var m: Mate = k.m
		m.hp = m.max
		m.still_as = "water"
		m.position = sq(SurgeData.POSTS[i]) + Vector2(sin(w.t * 1.7 + i) * 4, cos(w.t * 1.3 + i) * 4)
		k.left -= dt
		k.cry -= dt
		if k.cry <= 0:
			k.cry = randf_range(3.6, 5.4)
			m.say(SurgeWords.CRIES[randi() % SurgeWords.CRIES.size()], true)
		if k.left > 0: continue
		k.st = "gone"
		_d().drowned.append(k.id)
		People.add(k.id, "surge_drowned")
		Run.toast(T(SurgeWords.DROWNED).format({"name": T(Quests._npc(k.id).name)}), Color("#c97060"))
		Sound.play("hit_water", m.position, -2, .6)
		Mates.drop(m)
	if w.water.any(func(k): return k.st == "in"): return
	w.after = w.get("after", 0.0) + dt
	if w.after > 2.4: _wave()


static func _pull(id: String) -> void:
	for k in w.water:
		if k.id != id or k.st != "in": continue
		k.st = "out"
		k.m.say(SurgeWords.OUT[w.water.find(k)], true)
		Sound.play("hit_water", k.m.position, 0, 1.1)
		Run.ring(k.m.x, k.m.y, 44, Color("#cfe8ee"), .5)
		People.add(id, "surge_hand")


## (hud) With the lighthouse lit you know where each of them is.
static func calls() -> Array: return w.water.filter(func(k): return k.st == "in").map(func(k): return k.m) if on() and w.ph == "row" and Beacon.lit() else []


# ---------------------------------------------------------------- the wave

static func _wave() -> void:
	w.ph = "wave"
	w.st = 0.0
	Tide.w.on = -1
	for e: Enemy in Run.E.duplicate():
		if e.trouble == "": e.queue_free()
	Run.E.clear()
	Run.TE.clear()
	Run.P.position = sq(SurgeData.YOU)
	Run.fade = 1.6
	for m in Mates.people(): Mates.drop(m)
	for id in SurgeData.CROWD:
		if not there(id) or id == "abel" and Beacon.lit(): continue
		var m := Mates.add(w.world, Mate.make(id, sq(SurgeData.CROWD[id]), Mate.pic(id, ""), 3))
		m.busy = true
		m.mind = "work"
		m.look = (sq(SurgeData.BOARDS) - m.position).angle()
	if Witch.end() == "trust":
		var h := Mates.add(w.world, Mate.make("halla", sq(SurgeData.BOARDS), Mate.pic("halla", ""), 3))
		h.busy = true
		h.mind = "work"
		h.look = .2


static func _washes(dt: float) -> void:
	var was: float = w.st - dt
	var S := SurgeData
	var at := func(t: float) -> bool: return was < t and w.st >= t
	Run.P.iframes = maxf(Run.P.iframes, .3)
	var h := Mates.by("halla")
	var y := Mates.by("wystan")
	if h != null:
		if at.call(.9): h.say(SurgeWords.H_ICE[0], true)
		if at.call(S.FREEZES - .8): h.say(SurgeWords.H_ICE[1], true)
		if at.call(S.FREEZES):
			w.ice = .01
			Sound.play("hit_frost", h.position, 4, .5)
			Run.ring(h.x, h.y, 420, Color("#bfe9ff"), 1.4)
		if w.ice > 0: w.ice = minf(1, w.ice + dt / 2.2)
		if at.call(S.FREEZES + 2.0): Run.toast(T(SurgeWords.FREEZES), Color("#bfe4ff"))
	if at.call(S.BIG):
		Sound.play("groan", sq(S.SEA), 6, .4)
		var who: Mate = Mates.by("sanna")
		if who != null: who.say(SurgeWords.BIG, true)
	if at.call(S.HITS):
		Run.shake = maxf(Run.shake, .8)
		Sound.play("hit_water", sq(S.BOARDS), 8, .4)
		_d().houses = mini(S.HOUSES.size(), int(_d().gaps) * S.EACH + (0 if h != null else S.EACH))
		if h == null: Run.toast(T(SurgeWords.NO_ICE), Color("#ff9a7a"))
		else: Run.toast(T(SurgeWords.SWEPT), Color("#ff9a7a"))
	if h != null and w.st > S.HITS and not w.has("held"):
		h.still_as = "water"
		h.position = h.position.lerp(sq(S.SEA), minf(1, dt * 2.4))
	if h != null and friend() and y != null:
		if at.call(S.JUMPS - .7): y.say(SurgeWords.WY_ROPE if Artifacts.has("rope") else SurgeWords.WY_OWN, true)
		if w.st > S.JUMPS and w.st < S.GOT:
			y.position = y.position.move_toward(sq(S.SEA) + Vector2(-34, -10), 190 * dt)
			y.still_as = "water" if Tide.deep(w.zone, y.position) else ""
			y.look = (h.position - y.position).angle()
			w.rope = true
		if at.call(S.GOT - .8): y.say(SurgeWords.WY_GOT, true)
		if w.st > S.GOT:
			w.held = true
			y.position = y.position.move_toward(sq(S.BOARDS) + Vector2(-20, -30), 130 * dt)
			h.position = h.position.move_toward(sq(S.BOARDS) + Vector2(10, -14), 130 * dt)
			for m in [y, h]: m.still_as = "water" if Tide.deep(w.zone, m.position) else "cower" if m == h else ""
	elif h != null:
		if at.call(S.JUMPS + .4): Run.toast(T(SurgeWords.NOBODY), Color("#b9b3dc"))
		if at.call(S.JUMPS + 2.6):
			Mates.drop(h)
			Run.toast(T(SurgeWords.NOBODY_2), Color("#9fd8ff"))
	if w.st < S.ENDS: return
	_over()


static func _over() -> void:
	var d := _d()
	d.state = "tell"
	d.halla = "dead" if Witch.end() == "dead" else "saved" if friend() else "lost"
	Save.d.quests[SurgeData.QUEST].state = "ready"
	if d.halla == "saved":
		People.add("wystan", "surge_saved")
		People.add("halla", "surge_saved")
	elif d.halla == "lost": People.add("halla", "surge_lost")
	Save.save()
	_enter(sq(SurgeData.DAWN), SurgeWords.DAWN)
	Run.talk_now = {"npc": "sanna", "at": Run.time + 1.4}


static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[SurgeData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SurgeData.QUEST)
	Karma.word(SurgeData.ZONE, "good", SurgeData.WORD[d.halla])
	People.add("sanna", "surge_" + d.halla)
	Rules.gain_char_xp(SurgeData.XP)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": SurgeData.XP}), Color("#ffd76a"))
	belt()


static func belt() -> void:
	Artifacts._d().hooks = 2
	Sound.play("learn")
	Run.toast(T(SurgeWords.TWO), Color("#e8c878"))
	Save.save()
## The sea never came, because the Archive was quiet already: Sanna has the belt all the same.
static func owed() -> bool: return state() == "" and Save.d.seals.has("tides") and Artifacts.hooks() < 2 and ReedNight.state() == "done" and Witch.state() == "done"


# ---------------------------------------------------------------- each frame

static func now() -> String:
	var S: Dictionary = SurgeWords.STEPS
	match mode():
		"dyke": return T(S.dyke).format({"n": open_gaps().size()})
		"row": return S.row
		"wave": return S.wave
	return S.window if state() == "night" else S.halla if state() == "done" else S.tell


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.has("in"):
		var h := Mates.by("halla")
		if h != null: h.hp = h.max      # (she has waited longer than this for worse)
		return
	if w.ph == "":
		# (nobody has to touch the window: it feels you come)
		if Run.P.position.distance_to(sq(SurgeData.WINDOW)) < SurgeData.NEAR and due() and Run.fight <= 0: _open()
		return
	w.st += dt
	match w.ph:
		"opens":
			if not Tide.w.has("before"): Tide.w.before = Tide.level()
			w.rise = minf(1, w.rise + dt / SurgeData.RISES)
			Run.shake = maxf(Run.shake, .05)
			Run.P.iframes = maxf(Run.P.iframes, .3)
			if w.st > 2.6 and not w.has("said"):
				w.said = true
				Run.toast(T(SurgeWords.SEES[1]), Color("#bfe4ff"))
			if w.st > SurgeData.RISES + .6:
				_go = true
				_enter(sq(SurgeData.DYKE_YOU))
		"dyke": _dyke(dt)
		"row": _row(dt)
		"wave": _washes(dt)


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != SurgeData.ZONE or mode() == "": return {}
	_go = true
	return {"zone": SurgeData.ZONE, "x": sq(SurgeData.DYKE_YOU).x, "y": sq(SurgeData.DYKE_YOU).y, "say": SurgeWords.BACK}


static func near(p: Vector2) -> String:
	if not on(): return ""
	if w.has("in"): return "surge:halla" if p.distance_to(sq(SurgeData.DOOR)) < 84 else ""
	if w.ph != "row": return ""
	for k in w.water: if k.st == "in" and k.m.position.distance_to(p) < SurgeData.HAND: return "surge:hand:" + k.id
	return ""


static func use(what: String) -> void: if what.begins_with("surge:hand:"): _pull(what.substr(11))


## That night they are where it needs them; and she isn't at home while she is in there.
static func absent(id: String, zone: Zone) -> bool:
	if zone == null or zone.id != SurgeData.ZONE: return false
	return mode() in ["dyke", "row", "wave"] or id == "halla" and halla() == "lost"


# ---------------------------------------------------------------- the panel

static func rehearse(world: GameWorld, what: String) -> void:
	Sinking._d().merge({"state": "done", "salt": "ship", "marl": true, "last": "pale", "perkin": true, "sunk": true}, true)
	ReedNight._d().merge({"state": "done", "end": "quiet", "gil": "safe", "marl_is": "safe", "marl": true, "fell": true, "drowned": [], "flash": true, "lowen": ""}, true)
	Save.d.seals.erase("tides")
	for q in [SinkingData.QUEST, ReedData.QUEST, WitchData.QUEST]: Save.d.quests[q] = {"state": "done", "n": 0}
	Save.d.quests.erase(SurgeData.QUEST)
	Save.d.erase("surge")
	var dead: bool = what == "dead"
	var kind: bool = what in ["window", "dyke", "row", "wystan"]
	Save.d.witch = {}
	Witch._d().merge({"state": "done", "end": "dead" if dead else "trust", "name": not dead, "knew": not dead, "told": "dead" if dead else "wystan" if kind else "truth", "wystan": "home" if kind else "", "sunk": dead}, true)
	if not dead and not Artifacts.has("rope"): Artifacts._d().have.append("rope")
	var d := _d()
	if what == "window": return world.enter_zone(SurgeData.ZONE, sq([166.0, 116.6]))
	Save.d.quests[SurgeData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [SurgeData.QUEST]
	if what in ["tell", "inside", "out"]:
		d.merge({"state": "tell" if what == "tell" else "done", "halla": "lost", "gaps": 1, "houses": 2, "drowned": ["gil"]}, true)
		Save.d.quests[SurgeData.QUEST].state = "ready" if what == "tell" else "done"
		if what == "out": Save.d.seals.append("tides")
		if what == "inside": return world.enter_zone(SurgeData.INSIDE, Vector2(700, 860))
		return world.enter_zone(SurgeData.ZONE, sq(SurgeData.DAWN if what == "tell" else [174.4, 118.6]))
	d.state = "night"
	_go = true
	world.enter_zone(SurgeData.ZONE, sq(SurgeData.DYKE_YOU))
	if what == "dyke": return
	for g in w.gaps:
		if g != w.gaps[0] or not dead: _fill(g, 1)
	_leave()
	if what == "row":
		Tide.w.boats[0].p = sq([110.0, 76.6])
		Tide.w.on = 0
		Run.P.position = Tide.w.boats[0].p
		return
	for k in w.water: k.st = "out"
	_wave()

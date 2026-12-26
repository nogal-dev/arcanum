class_name Knell
## "The drowned bell", the marsh's fifth quest (v0.128, docs/zona-marisma-misiones.md §4; places and numbers in KnellData, words in
## KnellWords, who says what in KnellTalk, how it looks in KnellArt). The monks' bell lies in the mud of their sunken church. You tie
## empty casks to it at low water, call the tide, and it comes up by itself; then you row it away, and it rings, and things come to it.
## It hangs in the hermitage or in the village, and never in both.
##
## Save.d.knell: state "" (not asked), "asked", "tell" (it hangs, and they have something for you), "done"; end "hermitage" or
## "village"; casks: how many are tied to it; at: where it lies (none: where it fell); truth: Odell told you about the window;
## wystan: he has asked you for it.

## What is going on: {world, zone, bell: a Mate, tow, loose: the casks not on it, t, went: how far it has come, came: who has come to it}
static var w := {}
static var _full = null

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * KnellData.T
static func _d() -> Dictionary:
	var d = Save.d.get("knell")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.knell = {}
	Save.d.knell.merge({"state": "", "end": "", "casks": 0, "at": [], "truth": false, "wystan": false})
	_full = Save.d.knell
	return Save.d.knell
static func _is() -> bool: return Save.d.get("knell") is Dictionary
static func state() -> String: return Save.d.knell.get("state", "") if _is() else ""
static func end() -> String: return Save.d.knell.get("end", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func towing() -> bool: return on() and w.tow
## With the Archive quiet the water never comes back to it.
static func dry() -> bool: return Save.d.seals.has("tides")
static func bell() -> Vector2: return w.bell.position if on() and w.bell != null else Vector2.INF
static func casks() -> int: return _d().casks
static func afloat() -> bool: return on() and w.bell != null and w.up
## (Mates) Nothing goes for it until you have begun to row it away.
static func stirred() -> bool: return afloat() and w.went > 1
static func own_boat() -> bool: return state() == "done" and end() == "village"


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != KnellData.ZONE: return
	w = {"world": world, "zone": zone, "bell": null, "tow": false, "loose": [], "t": 0.0, "went": 0.0, "came": 0, "up": false, "beat": 0.0, "rang": -9.0, "to": null, "wys": {}, "since": 0.0, "home": ""}
	KnellArt.lay(zone)
	if end() != "": return
	if ReedNight.mode() != "" or Beacon.mode() != "" or Surge.taken(zone.id): return      # (another night's work)
	var d := _d()
	var m := Mate.make("knell", sq(KnellData.BELL) if d.at.is_empty() else sq(d.at), null, 1)
	m.kind = "cart"
	m.r = 30.0
	m.max = KnellData.CASK_HP * KnellData.NEED
	m.hp = m.max
	m.z_index = -1
	w.bell = Mates.add(world, m)
	_loose()
	w.up = _could_float()


## The casks that aren't on it lie about: where they always were, or round the bell if it has come away from there.
static func _loose() -> void:
	for k in w.loose: Grip.drop_rock(k)
	w.loose = []
	var d := _d()
	for i in range(d.casks, KnellData.NEED):
		var p := sq(KnellData.CASKS[i])
		if not d.at.is_empty(): p = _stand(bell() + Vector2.from_angle(TAU * i / KnellData.NEED + .6) * 120)
		var k := Grip.add_rock(p, KnellData.CASK_R, 1)
		k.draw = func(ci: CanvasItem, at: Vector2, size: float): KnellArt.cask(ci, at, size, .4 + i * 1.3)
		w.loose.append(k)


## The nearest place to p that you can stand on at low water.
static func _stand(p: Vector2) -> Vector2:
	for r in range(0, 900, 24):
		for i in (1 if r == 0 else 16):
			var q := p + Vector2.from_angle(TAU * i / 16) * r
			if not w.zone.bad_step(q, KnellData.CASK_R + 2) and Tide.levels().low - Tide.ground(q) < TideData.WADE and not Tide.deck(q): return q
	return p


static func _could_float() -> bool: return casks() >= (KnellData.FEWEST if w.up else KnellData.NEED) and Tide.level() - Tide.ground(bell()) >= KnellData.FLOATS


# ---------------------------------------------------------------- how it goes

static func begin(from := "") -> void:
	_d().state = "asked"
	Commission.start(KnellData.QUEST)
	if from != "": People.add(from, "knell")
	Save.save()


static func now() -> String:
	var S: Dictionary = KnellWords.STEPS
	if state() == "tell": return S[end()]
	if dry(): return S.dry
	if towing(): return S.tow
	if afloat(): return S.rope
	if casks() < KnellData.NEED and not (on() and w.up): return T(S.casks).format({"n": casks()})
	return S.wait


## One more on it.
static func tie(k: Dictionary) -> void:
	if state() == "": begin()
	Grip.drop_rock(k)
	w.loose = w.loose.filter(func(o): return not is_same(o, k))
	_d().casks += 1
	w.bell.hp = w.bell.max
	Sound.play("creak", bell(), -2, 1.3)
	Run.toast(T(KnellWords.TIED[mini(casks(), 4) - 1]), Color("#e8dcc0"))
	Save.save()


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	_mine()
	if w.bell == null: return
	var B: Mate = w.bell
	# what is in your arms can be tied on, near enough
	for k in w.loose:
		var by: bool = Grip.in_hand(k) and Run.P.position.distance_to(B.position) < KnellData.LOOKS and not w.up
		if by == k.has("place"): continue
		if by:
			k.place = func(): tie(k)
			k.prompt = func() -> String: return KnellWords.P_TIE
		else:
			k.erase("place")
			k.erase("prompt")
	if w.to != null:      # (the current takes it to a mudbank)
		B.position = B.position.move_toward(w.to, maxf(90, B.position.distance_to(w.to) * .6) * dt)
		if B.position.distance_to(w.to) < 2:
			w.to = null
			_keep()
			_loose()
		return
	var was: bool = w.up
	w.up = _could_float()
	if w.up and not was:
		Sound.play("hit_water", B.position, 0, .7)
		Run.ring(B.x, B.y, 90, Color("#cfe8ee"), .8)
		if B.position.distance_to(Run.P.position) < 1400: Run.toast(T(KnellWords.LIFTS), Color("#e8c878"))
		ring()
	elif was and not w.up:
		if w.tow: Run.toast(T(KnellWords.AGROUND), Color("#c99a66"))
		w.tow = false
		_keep()
	if w.tow: _tow(dt)
	if not w.wys.is_empty(): _wystan(dt)


## It comes behind the boat, on its rope.
static func _tow(dt: float) -> void:
	if not Tide.aboard():
		w.tow = false
		return _keep()
	var b: Dictionary = Tide.w.boats[Tide.w.on]
	var B: Mate = w.bell
	var d: Vector2 = B.position - b.p
	if d.length() > KnellData.ROPE:
		var go: Vector2 = b.p + d.normalized() * KnellData.ROPE - B.position
		var went := false
		for a: float in [0.0, .5, -.5, 1.0, -1.0, 1.4, -1.4]:
			var n := B.position + go.rotated(a) * cos(a)
			if not Tide.floats(n, Tide.level()): continue
			w.went += B.position.distance_to(n) / KnellData.T
			w.beat += dt
			B.position = n
			went = true
			break
		if not went or B.position.distance_to(b.p) > KnellData.ROPE + 6:      # (it holds you back)
			var held: Vector2 = B.position + (b.p - B.position).normalized() * (KnellData.ROPE + 6)
			if Tide.floats(held, Tide.level()):
				b.p = held
				Run.P.position = held
			b.v *= .6
	if w.beat > KnellData.STROKE:
		w.beat = 0.0
		ring()
		if _shoal(B.position): w.shoal = B.position
	if w.came < KnellData.COMES.size() and w.went > KnellData.COMES[w.came][0]: _come(KnellData.COMES[w.came][1])
	if not _d().wystan and w.went > 1.0:
		w.since += dt
		if w.since > KnellData.WYSTAN and w.wys.is_empty() and not ReedNight.lost("wystan"): _call_wystan()


## Everything about hears it.
static func ring() -> void:
	w.rang = w.t
	Sound.play("bell", bell(), 0, .55)
	for e: Enemy in Run.enemies_near(bell().x, bell().y, KnellData.HEARD): if Tide.swims(e) and not e.has_meta("mud"): e.aggro = true


static func _come(types: Array) -> void:
	w.came += 1
	var B := bell()
	var lv := int(Rules.zone_levels(KnellData.ZONE)[0]) + 2
	var a0 := randf() * TAU
	for i in types.size():
		var at := Vector2.INF
		for n in 24:      # (out of the water, and not on land)
			var p := B + Vector2.from_angle(a0 + i * .5 + n * TAU / 24) * KnellData.FROM
			if Tide.floats(p, Tide.level()):
				at = p
				break
		if at == Vector2.INF: continue
		var e := Enemy.make(types[i], at, lv)
		e.aggro = true
		e.set_meta("knell", true)
		w.world.add_creature(e)
		Run.ring(at.x, at.y, 40, Color("#9fd0ff"), .6)
	Run.toast(T(KnellWords.COMES), Color("#ffb08a"))


## (Mates) Something has bitten at the casks.
static func hurt(m: Mate) -> void:
	var left := ceili(maxf(0, m.hp) / KnellData.CASK_HP)
	if left >= casks(): return
	if casks() <= 0:
		m.hp = m.max
		return
	_d().casks = left
	Run.ring(m.x, m.y, 60, Color("#b98a58"), .5)
	Sound.play("creak", m.position, 2, .7)
	if left >= KnellData.FEWEST: return Run.toast(T(KnellWords.LOSES), Color("#ff9a7a"))
	w.up = false
	w.tow = false
	m.hp = m.max
	w.to = _bank(m.position)
	Run.toast(T(KnellWords.SINKS), Color("#ff9a7a"))
	Sound.play("hit_water", m.position, 2, .6)


## The nearest mudbank: dry at low water, and under enough of it at high.
static func _bank(p: Vector2) -> Vector2:
	for r in range(0, 720, 32):
		for i in (1 if r == 0 else 24):
			var q := p + Vector2.from_angle(TAU * i / 24) * r
			if _shoal(q): return q
	return w.get("shoal", sq(KnellData.BELL))      # (or the last it came over)


static func _shoal(q: Vector2) -> bool: return Tide.ground(q) > TideData.LEVEL.low and Tide.floats(q, TideData.LEVEL.high - .06) and not w.zone.bad_step(q, 40)


static func _keep() -> void:
	var p := bell() / KnellData.T
	_d().at = [p.x, p.y]
	Save.save()


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on(): return ""
	if w.bell == null: return ""
	if Tide.aboard():
		if w.tow:
			for id in KnellData.HOMES: if p.distance_to(sq(KnellData.HOMES[id].land)) < KnellData.LANDS: return "knell:" + id
			return "knell:loose"
		return "knell:rope" if w.up and p.distance_to(bell()) < KnellData.REACH else ""
	if state() == "" and p.distance_to(bell()) < KnellData.LOOKS and not Grip.busy(): return "knell:look"
	return ""


static func use(what: String) -> void:
	match what:
		"knell:look":
			begin()
			_d().found = true
			Run.toast(T(KnellWords.LOOK), Color("#e8dcc0"))
			ring()
		"knell:rope":
			if state() == "": begin()
			w.tow = true
			w.since = 0.0
			Sound.play("latch", bell())
		"knell:loose":
			w.tow = false
			Sound.play("latch", bell(), -4, .8)
			_keep()
		"knell:hermitage", "knell:village": deliver(what.substr(6))


## (Creatures, spells) With both hands on the rope and the oars there is no magic.
static var _said := -9.0
static func hands() -> bool:
	if not towing(): return false
	if Run.time - _said > 1.5:
		_said = Run.time
		Run.txt(Run.P.x, Run.P.y - 60, T(KnellWords.HANDS), "#b9b3dc")
	return true


## It hangs there from now on.
static func deliver(where: String) -> void:
	var d := _d()
	d.state = "tell"
	d.end = where
	Save.d.quests[KnellData.QUEST].state = "ready"
	if w.bell != null: Mates.drop(w.bell)
	for k in w.loose: Grip.drop_rock(k)
	w.merge({"bell": null, "loose": [], "tow": false, "up": false, "wys": {}, "home": where, "rang": w.t}, true)
	for e: Enemy in Run.E.duplicate():
		if e.has_meta("knell"): e.aggro = false
	if Tide.aboard():
		Tide.w.on = -1
	Run.P.position = _beside(where)
	Run.P.iframes = 1.0
	Run.fade = 1.8
	Sound.play("bell", null, 0, .55)
	Run.banner = {"name": T(KnellWords.HUNG), "sub": "", "t": 3.0}
	Save.save()


static func _beside(where: String) -> Vector2:
	var at := sq(KnellData.HOMES[where].at)
	for r in [80, 110, 140, 180]:
		for i in 16:
			var q: Vector2 = at + Vector2.from_angle(PI / 2 + TAU * i / 16) * r
			if not w.zone.bad_step(q, 14) and Tide.levels().high - Tide.ground(q) < 0: return q
	return at


static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[KnellData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != KnellData.QUEST)
	Rules.gain_char_xp(KnellData.XP)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": KnellData.XP}), Color("#ffd76a"))
	if d.end == "hermitage":
		People.add("cuthbert", "knell_theirs")
		People.add("wystan", "knell_not")
		Artifacts.give("handbell")
	else:
		People.add("wystan", "knell_ours")
		People.add("cuthbert", "knell_gone")
		Karma.word(KnellData.ZONE, "good", 6)
		if on(): Tide.launch(_landing(Run.P.position))
	Save.save()


## (Tide) It answers the sea, each time it turns.
static func tide(_going: int) -> void:
	if not on() or end() == "": return
	w.rang = w.t
	w.home = end()
	Sound.play("bell", sq(KnellData.HOMES[end()].at), -3, .55)


# ---------------------------------------------------------------- Wystan, alongside

static func _call_wystan() -> void:
	var P := Run.P.position
	var a0 := (P - bell()).angle()      # (from the side the bell isn't on)
	for i in 24:
		var p := P + Vector2.from_angle(a0 + ceili(i / 2.0) * (1 if i % 2 else -1) * TAU / 24) * KnellData.WYSTAN_FROM
		if Tide.floats(p, Tide.level()):
			w.wys = {"p": p, "ang": (P - p).angle(), "t": 0.0, "st": "comes"}
			return
	w.since = 0.0


static func _wystan(dt: float) -> void:
	var W: Dictionary = w.wys
	W.t += dt
	var to: Vector2 = Run.P.position - W.p
	match W.st:
		"comes":
			W.ang = lerp_angle(W.ang, to.angle(), minf(1, dt * 3))
			if to.length() > 118: W.p += to.normalized() * KnellData.ROWS * dt
			else:
				W.st = "talks"
				Run.talk_now = {"npc": "knell:wystan", "at": Run.time + .3}
			if W.t > 14: w.wys = {}      # (you were quicker than him)
		"goes":
			W.ang = lerp_angle(W.ang, (-to).angle(), minf(1, dt * 2))
			W.p += Vector2.from_angle(W.ang) * KnellData.ROWS * dt
			if to.length() > 1200: w.wys = {}


static func wystan_leaves() -> void:
	_d().wystan = true
	if on() and not w.wys.is_empty(): w.wys.st = "goes"
	Save.save()


static func absent(id: String, zone: Zone) -> bool: return id == "wystan" and zone != null and zone.id == KnellData.ZONE and on() and not w.wys.is_empty()


# ---------------------------------------------------------------- your own boat

static func _landing(p: Vector2) -> Vector2:
	var best := Vector2.INF
	for q in KnellData.LANDINGS: if sq(q).distance_to(p) < best.distance_to(p): best = sq(q)
	return best


## Whatever landing you go down to, there she is.
static func _mine() -> void:
	if not own_boat() or Tide.aboard() or not Tide.w.has("mine"): return
	var b: Dictionary = Tide.w.boats[Tide.w.mine]
	var P := Run.P.position
	var at := _landing(P)
	var d := at.distance_to(P)
	if d < KnellData.OFF or d > KnellData.BY or b.p.distance_to(P) < KnellData.BY or b.p.distance_to(at) < 200: return
	b.p = Tide._afloat(at)
	b.erase("to")


# ---------------------------------------------------------------- the panel

static func rehearse(world: GameWorld, what: String) -> void:
	if ReedNight.state() != "done":
		Sinking._d().merge({"state": "done", "salt": "ship", "marl": true, "last": "pale", "perkin": true, "sunk": true}, true)
		ReedNight._d().merge({"state": "done", "end": "quiet", "gil": "safe", "marl_is": "safe", "marl": true, "fell": true, "drowned": [], "flash": true}, true)
		for q in [SinkingData.QUEST, ReedData.QUEST]: Save.d.quests[q] = {"state": "done", "n": 0}
	Save.d.quests.erase(KnellData.QUEST)
	Save.d.knell = {}
	if what == "dry":
		if not Save.d.seals.has("tides"): Save.d.seals.append("tides")
	else: Save.d.seals.erase("tides")
	if Save.d.get("artifacts") is Dictionary:
		Save.d.artifacts.have.erase("handbell")
		Save.d.artifacts.worn.erase("handbell")
	var d := _d()
	var rock := Vector2(101.6, 143.4) * KnellData.T
	if what in ["monks", "dry"]: return world.enter_zone(KnellData.ZONE, rock)
	if what == "church":
		world.enter_zone(KnellData.ZONE, sq([133.6, 110.6]))
		return Tide.set_high(false)
	d.state = "asked"
	Save.d.quests[KnellData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [KnellData.QUEST]
	d.casks = 4
	match what:
		"tied":
			world.enter_zone(KnellData.ZONE, sq([133.6, 108.6]))
			Tide.set_high(false)
			Tide.w.boats[0].p = sq([136.4, 110.4])
		"tow", "wystan":
			d.wystan = what == "tow"
			d.at = [131.0, 119.0]
			world.enter_zone(KnellData.ZONE, sq([128.6, 121.4]))
			Tide.set_high(true)
			w.up = true
			Tide.w.boats[0].p = sq([128.6, 121.4])
			Tide.w.on = 0
			Run.P.position = Tide.w.boats[0].p
			w.tow = true
			w.went = 1.1
			w.since = KnellData.WYSTAN - 1.0
		"hermitage", "village":
			d.merge({"state": "done", "end": what, "wystan": true, "truth": true}, true)
			Save.d.quests[KnellData.QUEST].state = "done"
			if what == "hermitage": Artifacts.give("handbell")
			world.enter_zone(KnellData.ZONE, rock if what == "hermitage" else Vector2(112.6, 79.6) * KnellData.T)

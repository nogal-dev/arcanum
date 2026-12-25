class_name Beacon
## "Three flashes", the marsh's fourth quest (v0.127, docs/zona-marisma-misiones.md; places and numbers in BeaconData, words in
## BeaconWords, who says what in BeaconTalk, how it looks in BeaconArt, the lamp from close in ui/front_lamp.gd). Smugglers have put the
## keeper out of his lighthouse, politely. They will be as polite to you: Lisle asks you to sit down, and to bring him Abel. You throw
## them out, or you go with Abel and with friends of yours hidden in his boats, or you hand him over.
##
## Save.d.beacon: state "" (not asked), "asked", "tell" (there is something to tell Abel, or the lamp to light), "done"; end "out",
## "trap", "lost" (you changed your mind, and they got away with him), "sold"; crates: you saw what is in them; offer: 0, or what he
## offers for Abel; yes: you told him you would; help: who comes with you; dead: who of them died; lisle "", "tied", "free", "dead";
## later: driven out after selling him; el: the lamp's colour; told: what you told Sanna about him "", "stayed", "truth", "lost".

## What is going on: {world, zone, mode "" / "eve", how "trap" / "sold", ph "row", "meet", "fight", "over"; up: who went up the tower;
## boat: those who come to the light; taking: Abel being dragged off}.
static var w := {}
static var _full = null
## The evening is a single go: it is asked for, and the marsh is entered again.
static var _eve := ""

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * BeaconData.T
static func _d() -> Dictionary:
	var d = Save.d.get("beacon")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.beacon = {}
	Save.d.beacon.merge({"state": "", "end": "", "crates": false, "offer": 0, "yes": false, "help": [], "dead": [], "lisle": "", "later": false, "el": "", "told": ""})
	_full = Save.d.beacon
	return Save.d.beacon
static func _is() -> bool: return Save.d.get("beacon") is Dictionary
static func state() -> String: return Save.d.beacon.get("state", "") if _is() else ""
static func end() -> String: return Save.d.beacon.get("end", "") if _is() else ""
static func el() -> String: return Save.d.beacon.get("el", "") if _is() else ""
static func lit() -> bool: return el() != ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func mode() -> String: return w.mode if on() else ""
## Since the lanterns on the causeway: then they are about, and Abel talks of it.
static func due() -> bool: return ReedNight.state() == "done"
static func held() -> bool: return due() and not (end() in ["out", "trap", "lost"] or _is() and _d().later)
static func taken(zone_id: String) -> bool: return zone_id == BeaconData.ZONE and _eve != ""
static func fallen(id: String) -> bool: return _is() and Save.d.beacon.get("dead", []).has(id)
static func gone_abel() -> bool: return end() in ["sold", "lost"]
static func polite() -> bool: return on() and w.mode == "" and not Bandits.alarmed(BeaconData.CAMP)
static func rowing() -> bool: return mode() == "eve" and w.ph == "row"
static func standing(e) -> bool: return e != null and is_instance_valid(e) and e.hp > 0 and e.yielded == ""
static func ours() -> Array: return Run.E.filter(func(e): return e.camp == BeaconData.CAMP)


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	Bandits.quiet(BeaconData.CAMP)
	if zone.id != BeaconData.ZONE:
		_eve = ""
		return
	w = {"world": world, "zone": zone, "mode": "eve" if _eve != "" else "", "how": _eve, "ph": "row", "t": 0.0, "up": {}, "boat": {}, "taking": -1.0, "bark": 0.0, "since": -1.0, "won": false, "pals": [], "abel": null, "flash": -1.0}
	_eve = ""
	_door()
	if w.mode == "eve": _evening()
	elif held() and not ReedNight.taken(zone.id) and ReedNight.mode() == "":
		var lv := _lvl()
		for q in BeaconData.MEN: _put(q, lv)
		var t: Array = BeaconData.AT_TABLE
		var l := _put({"id": "lisle", "kind": "lisle", "at": [0, 0], "face": 0.0}, lv)
		l.position = Settle.spot(zone.id, BeaconData.HOUSE, t[0], t[1])
		l.hx = l.x
		l.hy = l.y
		l.set_meta("face", deg_to_rad(t[2]) + Settle.lean(zone.id, BeaconData.HOUSE))
		l.pose = "sit"
	if lit() and zone.has_node("Mist"): zone.get_node("Mist").modulate.a = .4
	if home("abel") != null and Run.people.has("abel"): Run.people.abel.merge({"at": home("abel"), "to": home("abel")}, true)
	if w.mode == "": for i in (BeaconData.WISPS_LIT if lit() else BeaconData.WISPS.size()):
		var e := Enemy.make("wisp", sq(BeaconData.WISPS[i]), _lvl() - 2)
		e.set_meta("mud", i)
		world.add_creature(e)
	BeaconArt.lay(zone)


## The wisps of the mud: a light of yours is worth more to them than you.
static func drawn(e: Enemy, dt: float, zone: Zone) -> bool:
	if not e.has_meta("mud") or not on(): return false
	var to = Sinking._shines(e.position)
	if to == null: return false
	e.aggro = false
	var spot: Vector2 = to + Vector2.from_angle(TAU * e.get_meta("mud") / 5.0 + Run.time * .9) * 80
	e.move(dt, (spot - e.position).limit_length(1.0) * minf(200, (spot - e.position).length() * 3), zone)
	return true


static func _lvl() -> int: return int(Rules.zone_levels(BeaconData.ZONE)[0]) + 3


## His door: shut while they don't want to be seen, and yours to open from then on.
static func _door() -> void:
	for d in Settle.doors:
		if d.home != BeaconData.HOUSE: continue
		d.locked = not due()
		d.say = BeaconWords.SHUT


static func _put(q: Dictionary, lv: int) -> Enemy:
	var e := Enemy.make(q.kind, sq(q.at), lv, "elite" if q.kind == "lisle" else "normal")
	e.camp = BeaconData.CAMP
	e.role = q.id
	e.set_meta("face", deg_to_rad(q.face))
	e.rotation_face = deg_to_rad(q.face)
	return w.world.add_creature(e)


static func by(role: String) -> Enemy:
	for e in ours(): if e.role == role: return e
	return null


# ---------------------------------------------------------------- the outlaws

## (Bandits.update asks first) True when that is all for this frame.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if e.camp != BeaconData.CAMP or not on(): return false
	if e.yielded == "up":      # (he is inside the lighthouse)
		e.position = sq(BeaconData.TOWER)
		return true
	# Lisle never dies fighting: he has always got something to sell
	if e.role == "lisle" and e.yielded == "" and e.hp < e.max * .3 and not e.yield_rolled:
		e.yield_rolled = true
		e.yielded = "asking"
		e.aggro = false
		e.say(T(BeaconWords.YIELDS))
		return true
	if e.role == "lisle" and e.yielded == "asking":      # (nor does he slip off)
		e.move(dt, Vector2.ZERO, zone)
		return true
	if e.yielded != "": return false
	if polite():
		if e.aggro or e.provoked: return _alarm(e)
		_waits(e, dt, zone)
		return true
	if w.mode == "eve" and w.ph != "fight":
		_waits(e, dt, zone)
		return true
	if e.has_meta("drags"): return _drags(e, dt, zone)
	if e.has_meta("runs"): return _runs(e, dt, zone)
	return false


## At their place, and a word when you go by.
static func _waits(e: Enemy, dt: float, zone: Zone) -> void:
	e.aggro = false
	var h := Vector2(e.hx, e.hy) - e.position
	e.move(dt, h.normalized() * e.sp * .5 if h.length() > 18 else Vector2.ZERO, zone)
	var d := e.position.distance_to(Run.P.position)
	var look: float = h.angle() if h.length() > 18 else (Run.P.position - e.position).angle() if d < 190 and e.role != "lisle" else float(e.get_meta("face"))
	e.rotation_face = lerp_angle(e.rotation_face, look, minf(1, dt * 4))
	if w.mode == "eve" or e.role == "lisle" or d > KarmaData.NEAR or Run.time < w.bark: return
	w.bark = Run.time + 9.0
	var lines: Array = BeaconWords.BARKS_SOLD if end() == "sold" else BeaconWords.BARKS
	e.say(T(lines[randi() % lines.size()]))


static func _alarm(e: Enemy, line := "") -> bool:
	for o in ours():
		o.provoked = true
		if o.yielded == "" and o.position.distance_to(Run.P.position) < 1500: o.aggro = true
		if o.pose == "sit": o.pose = ""
	Bandits.alarm(BeaconData.CAMP)
	w.since = 0.0
	for d in Settle.doors: if d.home == BeaconData.HOUSE: d.turn(true)      # (whoever is inside comes out)
	if e != null: e.say(T(line if line != "" else BeaconWords.ALARM[randi() % BeaconWords.ALARM.size()]))
	return false


## You tell them to leave.
static func fight() -> void:
	if on() and polite(): _alarm(by("lisle"))


## One of them runs to the lamp, and is in there a while before it lights.
static func _runs(e: Enemy, dt: float, zone: Zone) -> bool:
	e.aggro = false
	var to := sq(BeaconData.DOOR) - e.position
	e.rotation_face = lerp_angle(e.rotation_face, to.angle(), minf(1, dt * 8))
	if to.length() < 26:
		e.remove_meta("runs")
		e.yielded = "up"
		e.hide()
		w.up = {"e": e, "t": 0.0}
		Sound.play("door_close", e.position)
		Run.toast(T(BeaconWords.UP), Color("#ffd98a"))
		return true
	e.move(dt, Creatures.steer(e, to.normalized(), zone) * e.sp * BeaconData.HURRY * Combat.speed_factor(e, true), zone)
	return true


static func _signal(dt: float) -> void:
	if w.since < 0: return
	var was: float = w.since
	w.since += dt
	if w.mode == "" and was < BeaconData.RUNS and w.since >= BeaconData.RUNS:
		var best: Enemy = null
		for e in ours():
			if not standing(e) or e.role == "lisle": continue
			if best == null or e.position.distance_to(sq(BeaconData.DOOR)) < best.position.distance_to(sq(BeaconData.DOOR)): best = e
		if best != null:
			best.set_meta("runs", true)
			best.say(T(BeaconWords.RUNS))
			Run.toast(T(BeaconWords.GOES_UP), Color("#ffd98a"))
	if not w.up.is_empty() and w.up.t < BeaconData.LIGHTS:
		w.up.t += dt
		if w.up.t >= BeaconData.LIGHTS:
			w.flash = 0.0
			w.called = 0.0
			_comes_out(false)
			Run.toast(T(BeaconWords.LIT_IT), Color("#fff0c0"))
	if w.flash >= 0: w.flash += dt
	if w.has("called"):
		w.called += dt
		if w.called >= BeaconData.COMES and w.boat.is_empty(): w.boat = {"p": sq(BeaconData.BOAT_WAY[0]), "ang": -PI / 2, "i": 1, "in": true}
	if w.boat.is_empty() or not w.boat.in: return
	var b: Dictionary = w.boat
	var go: Vector2 = sq(BeaconData.BOAT_WAY[b.i]) - b.p
	b.ang = lerp_angle(b.ang, go.angle(), minf(1, dt * 2))
	b.p += go.limit_length(BeaconData.BOAT_SPEED * dt)
	if go.length() > 6: return
	b.i += 1
	if b.i < BeaconData.BOAT_WAY.size(): return
	b.in = false
	Sound.play("creak", b.p, 0, .7)
	for i in BeaconData.CREW.size():
		var e := _put({"id": "crew%d" % i, "kind": BeaconData.CREW[i], "at": [BeaconData.QUAY[0] - i * .5, BeaconData.QUAY[1] - i * 1.1], "face": -90.0}, _lvl())
		e.aggro = true
		e.provoked = true
		if i == 0: e.say(T(BeaconWords.LAND))


## He is out of the lighthouse: by himself, or because you went up for him.
static func _comes_out(thrown: bool) -> void:
	var e: Enemy = w.up.e
	w.up = {} if thrown else {"e": e, "t": BeaconData.LIGHTS}
	if not is_instance_valid(e): return
	e.yielded = ""
	e.show()
	e.position = sq(BeaconData.DOOR) + Vector2(0, 14)
	e.aggro = true
	if not thrown: return
	e.position += Vector2(0, 46)
	Sound.play("hit_earth", e.position, 2, .8)
	Run.shake = maxf(Run.shake, .2)
	Combat.deal(e, e.max * BeaconData.THROWN, Color("#e8dcc0"), true)
	Combat.stun_e(e, 2.6)
	Run.toast(T(BeaconWords.DOWN), Color("#9fe0b0"))


## One of them is out of it (Bandits.camp_check, Combat).
static func out(e: Enemy) -> void:
	if not on() or w.won: return
	if e.role == "lisle": _d().lisle = "tied" if e.yielded == "tied" else "free" if e.yielded in ["gone", "going"] else "dead"


static func _over() -> bool:
	if w.won or w.since < 0 or w.mode == "eve" and w.ph != "fight": return false
	if w.has("called") and (w.boat.is_empty() or w.boat.in) or not w.up.is_empty() and w.up.t < BeaconData.LIGHTS: return false
	return not ours().any(func(e): return e.hp > 0 and e.yielded in ["", "asking", "up"])


static func _won() -> void:
	w.won = true
	var d := _d()
	Karma.word(BeaconData.ZONE, "bad", BeaconData.ENEMIES, BanditData.FACTION)
	Run.TE.clear()
	if w.mode == "eve": return _after_fight()
	Run.toast(T(BeaconWords.WON), Color("#9fe0b0"))
	if end() == "sold":
		d.later = true
		Save.save()
		return
	d.end = "out"
	_tell()


static func _tell() -> void:
	var d := _d()
	if d.state == "": Commission.start(BeaconData.QUEST)
	d.state = "tell"
	Save.d.quests[BeaconData.QUEST].state = "ready"
	Karma.word(BeaconData.ZONE, "good", BeaconData.WORD.get(d.end, 0))
	Karma.shift(BeaconData.TRUST.get(d.end, 0.0))
	People.add("abel", "beacon_" + d.end)
	Save.save()


# ---------------------------------------------------------------- the evening, with Abel

## Who owes you enough to lie in the bottom of a boat for you.
static func friends() -> Array: return BeaconData.HELP.filter(func(id):
	if ReedNight.lost(id): return false
	match id:
		"corbin": return Sinking.helped()
		"tilde": return true
		"marl": return Sinking._d().marl
	return ReedNight._d().gil == "safe")


static func begin() -> void:
	_d().state = "asked"
	Commission.start(BeaconData.QUEST)
	People.add("abel", "beacon")
	Save.save()


static func evening(how: String) -> void:
	if state() == "": begin()
	_eve = how
	_enter(sq(BeaconData.START))


static func _enter(at: Vector2, title := "") -> void:
	var world: GameWorld = w.world if not w.is_empty() else Run.zone.get_parent()
	world.enter_zone(BeaconData.ZONE, at)
	Run.fade = 2.2
	Run.banner = {"name": T(title), "sub": "", "t": 3.0} if title != "" else {"name": "", "sub": "", "t": 0.0}


static func _evening() -> void:
	_d().dead = []
	Run.talk_now = {}
	Sight.night = true
	Sight.lamps = lamps
	Night.lay(w.zone)
	_high()
	Tide.w.boats[0].p = sq(BeaconData.START)
	Tide.w.boats[0].ang = 0.0
	Tide.w.on = 0
	Run.P.position = sq(BeaconData.START)
	for q in BeaconData.EVE: _put(q, _lvl())
	var a := Mates.add(w.world, Mate.make("abel", Run.P.position, Mate.pic("abel", ""), _lvl()))
	a.mind = "work"
	a.busy = true
	a.prized = true
	a.still_as = "sit"
	w.abel = a
	Run.toast(T(BeaconWords.ROWING), Color("#ffd98a"))


static func _high() -> void: Tide.phase = TideData.TIDE.low + TideData.TIDE.rise + 1


static func lamps() -> Array:
	var out := []
	if mode() != "eve": return out
	out.append([sq(BeaconData.BELL) + Vector2(0, -8), 330.0, .95 + .05 * sin(Run.time * 7), null, "#ffc070"])
	out.append([Settle.spot(BeaconData.ZONE, BeaconData.HOUSE, 3.5, -.6), 210.0, .7, null, "#ffb060"])
	if w.ph == "row" or w.ph == "meet": out.append([Run.P.position + Vector2(20, 0), 190.0, .6, null, "#ffd9a0"])
	return out


static func _row(dt: float) -> void:
	var b: Dictionary = Tide.w.boats[0]
	var a: Mate = w.abel
	a.position = b.p - Vector2.from_angle(b.ang) * 36
	a.look = b.ang
	var was: float = w.t - dt
	for q in BeaconWords.ROW + (BeaconWords.ROW_TRAP if w.how == "trap" else BeaconWords.ROW_SELL): if was < q[0] and w.t >= q[0]: a.say(q[1], true)
	if b.p.distance_to(sq(BeaconData.QUAY)) > BeaconData.LAND: return
	w.ph = "meet"
	Tide.w.on = -1
	b.v = Vector2.ZERO
	Run.P.position = sq(BeaconData.YOU)
	Run.P.iframes = 1.0
	a.still_as = ""
	a.position = sq(BeaconData.ABEL)
	a.home = a.position
	a.look = -PI * .7
	Run.fade = 1.2
	Sound.play("creak", a.position, -2, .8)
	Run.talk_now = {"npc": "beacon:meet", "at": Run.time + 1.0}


## You say the word, and the covers fly off the two boats.
static func spring() -> void:
	w.ph = "fight"
	_alarm(by("lisle"), BeaconWords.M_TRAP)
	w.sprung = 0.0
	for i in _d().help.size():
		var id: String = _d().help[i]
		var m := Mates.add(w.world, Mate.make(id, sq(BeaconData.OUT[i]), Mate.pic(id, "") if Mate.pic(id, "") != null else load("res://assets/people/%s.png" % id), _lvl()))
		m.brave = 2 if id in ["tilde", "corbin"] else 1
		m.lasts = BeaconData.LASTS
		m.holds = "pick" if id != "gil" else ""
		if id == "gil": m.limp = ReedData.LIMP
		m.home = m.position
		m.say(BeaconWords.SPRING[i], true)
		w.pals.append(m)
		Run.ring(m.x, m.y, 40, Color("#cfe8ee"), .4)
	Sound.play("hit_water", sq(BeaconData.QUAY), 0, .9)
	_cower()


static func _cower() -> void:
	w.abel.still_as = "cower"


## You won't have it, now that they have him by the arms.
static func stop() -> void:
	w.ph = "fight"
	w.how = "stop"
	w.taking = 0.0
	for id in ["left", "right"]:
		var e := by(id)
		e.set_meta("drags", true)
	_alarm(by("lisle"), BeaconWords.M_STOP)
	Run.toast(T(BeaconWords.TAKING), Color("#ff9a7a"))


## The two who have him, walking him to the end of the quay.
static func _drags(e: Enemy, dt: float, zone: Zone) -> bool:
	if w.taking < 0:
		e.remove_meta("drags")
		e.pose = ""
		e.aggro = true
		return false
	e.aggro = false
	e.pose = "seize1" if e.role == "left" else "seize2"
	var a: Mate = w.abel
	var side := Vector2.from_angle(a.look + PI / 2) * (26 if e.role == "left" else -26)
	var to := a.position + side - e.position
	e.rotation_face = a.look
	e.kx *= .3
	e.ky *= .3
	e.move(dt, to.limit_length(1.0) * minf(150, to.length() * 6), zone)
	return true


static func _taking(dt: float) -> void:
	var a: Mate = w.abel
	var by_ := ours().filter(func(e): return e.has_meta("drags") and standing(e))
	if by_.is_empty():
		w.taking = -1.0
		Run.toast(T(BeaconWords.LET_GO), Color("#9fe0b0"))
		return _cower()
	a.still_as = "held"
	var able: Array = by_.filter(func(e): return e.stun <= 0 and e.frozen <= 0)
	w.taking += dt * (1.0 if able.size() == 2 else .45 if able.size() == 1 else 0.0)
	var k: float = w.taking / BeaconData.DRAG
	var from := sq(BeaconData.ABEL)
	var to := sq([205.0, 81.0])
	a.position = from.lerp(to, minf(1, k))
	a.look = lerp_angle(a.look, (to - from).angle(), minf(1, dt * 3))
	if k < 1: return
	# (they are away with him, and those two with them)
	w.taking = -1.0
	w.lost = true
	for e in by_:
		e.no_death = true
		e.hp = 0
	Mates.drop(a)
	w.abel = null
	w.boat = {"p": to + Vector2(30, 20), "ang": .9, "i": 0, "in": false, "off": true}
	Run.toast(T(BeaconWords.TOOK), Color("#c97060"))
	Sound.play("hit_water", to)


static func _after_fight() -> void:
	var d := _d()
	w.ph = "over"
	for m in w.pals: if is_instance_valid(m) and m.mind == "down" and not m.dead: m.lasts = 0.0
	d.end = "lost" if w.has("lost") else "trap" if w.how == "trap" else "out"
	if w.how == "trap": for id in d.help: People.add(id, "beacon_dead" if d.dead.has(id) else "beacon_help")
	_tell()
	if d.end == "lost":
		d.state = "done"
		Save.d.quests[BeaconData.QUEST].state = "done"
		Rules.gain_char_xp(BeaconData.XP / 2)
		Run.toast(T("Reward: +{xp} experience.").format({"xp": BeaconData.XP / 2}), Color("#ffd76a"))
		Save.save()
		return Run.after(3.0, func(): if on() and w.mode == "eve": _enter(Vector2(93.4, 67.6) * BeaconData.T, BeaconWords.DAWN))
	if w.abel != null:
		w.abel.still_as = ""
		w.abel.fear = 0.0
	Run.talk_now = {"npc": "abel", "at": Run.time + 2.2}


## (Mates) One of yours has bled to death here. True if it was ours to say.
static func died(m: Mate) -> bool:
	if mode() != "eve" or not w.pals.has(m): return false
	m.mind = "gone"
	m.dead = true
	var d := _d()
	if not d.dead.has(m.id): d.dead.append(m.id)
	Run.toast(T(BeaconWords.DIED).format({"name": T(Quests._npc(m.id).name)}), Color("#c97060"))
	Sound.play("heart", m.position, 4, .5)
	return true


## You said nothing, and took what they gave you.
static func sold() -> void:
	var d := _d()
	d.end = "sold"
	d.state = "done"
	Save.d.quests[BeaconData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != BeaconData.QUEST)
	Karma.shift(BeaconData.SOLD_KARMA)
	People.add("abel", "beacon_sold")
	People.add("lisle", "beacon_deal")
	Purse.gain(d.offer, PurseData.PAID)
	Artifacts.give("blind")
	_enter(Vector2(113.6, 76.6) * BeaconData.T)
	Run.toast(T(BeaconWords.SOLD), Color("#a8a4b8"))
	Save.save()


# ---------------------------------------------------------------- the lamp

## Up to the lamp, with Abel or by yourself.
static func up() -> void:
	_enter(sq(BeaconData.DOOR) + Vector2(0, 20))
	Run.P.mana = Run.P.max_mana      # (ninety-one steps, and no hurry)
	Run.front_now = "lamp"
## (FrontLamp) It burns, and in your colour.
static func light(e: String) -> void:
	_d().el = e
	Save.save()
## (FrontLamp) You come down again.
static func came_down() -> void:
	if not lit(): return
	if on() and w.zone.has_node("Mist"): w.zone.get_node("Mist").modulate.a = .4
	if gone_abel():
		Run.toast(T(BeaconWords.LIT_ALONE), Color(MagicData.ELEMENTS[el()].c).lightened(.4))
		Karma.word(BeaconData.ZONE, "good", 6)
	elif state() == "tell":
		if Run.people.has("abel"): Run.people.abel.merge({"at": sq(BeaconData.AT_HOME), "to": sq(BeaconData.AT_HOME)}, true)
		Run.talk_now = {"npc": "abel", "at": Run.time + .7}


static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[BeaconData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != BeaconData.QUEST)
	People.add("abel", "beacon_lit")
	Rules.gain_char_xp(BeaconData.XP)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": BeaconData.XP}), Color("#ffd76a"))
	Artifacts.give("glass")
	Save.save()


# ---------------------------------------------------------------- each frame

static func now() -> String:
	var S: Dictionary = BeaconWords.STEPS
	if mode() == "eve" and w.ph != "over": return S.row if w.ph in ["row", "meet"] else S.taking if w.taking >= 0 else S.fight
	if state() == "tell": return S.light if mode() == "eve" else S.tell
	if on() and w.since >= 0 and not w.won: return S.up if not w.up.is_empty() and w.up.t < BeaconData.LIGHTS else S.fight
	return S.offer if _d().offer > 0 else S.go


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.has("sprung"): w.sprung += dt
	if w.mode == "eve":
		_high()
		if w.ph == "row": _row(dt)
		elif w.ph == "fight" and w.taking >= 0: _taking(dt)
		if w.boat.get("off", false): w.boat.p += Vector2.from_angle(w.boat.ang) * BeaconData.BOAT_SPEED * dt
	_signal(dt)
	if _over(): _won()


static func near(p: Vector2) -> String:
	if not on() or Tide.aboard() or w.mode == "eve" and w.ph != "over": return ""
	var l := by("lisle")
	if l != null and l.yielded == "tied" and p.distance_to(l.position) < BeaconData.TALKS * .8: return "beacon:lisle"
	if w.mode == "eve": return ""
	if not w.up.is_empty() and w.up.t < BeaconData.LIGHTS and p.distance_to(sq(BeaconData.DOOR)) < BeaconData.BY_DOOR: return "beacon:up"
	if polite():
		if l != null and p.distance_to(l.position) < BeaconData.TALKS and Settle.in_house(BeaconData.ZONE, p): return "beacon:lisle"
	if due() and not _d().crates and p.distance_to(sq(BeaconData.CRATES)) < BeaconData.NEAR: return "beacon:crates"
	if p.distance_to(sq(BeaconData.DOOR)) < BeaconData.BY_DOOR:
		if not held() and not lit() and gone_abel(): return "beacon:light"
		if held() and w.since < 0: return "beacon:shut"
	return ""


static func use(what: String) -> void:
	match what:
		"beacon:up": if not w.up.is_empty(): _comes_out(true)
		"beacon:light": up()
		"beacon:shut": Run.toast(T(BeaconWords.TOWER_SHUT), Color("#c99a66"))
		"beacon:crates":
			_d().crates = true
			Sound.play("chest", sq(BeaconData.CRATES))
			Run.toast(T(BeaconWords.CRATES), Color("#e8dcc0"))
			var e := by("crates")
			if polite() and standing(e): Run.after(1.6, func(): if on() and polite() and standing(e): e.say(T(BeaconWords.CAUGHT)))
			Save.save()


## A way you can't take now, and why ("" if you can).
static func holds() -> String: return BeaconWords.NOT_NOW if mode() == "eve" else ""
static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != BeaconData.ZONE or mode() != "eve" or w.ph == "over": return {}
	_eve = "sold" if w.how == "stop" else w.how
	return {"zone": BeaconData.ZONE, "x": sq(BeaconData.START).x, "y": sq(BeaconData.START).y, "say": BeaconWords.BACK}


## The salt ship, that comes up to the village once there is a light: no boat goes through her (Tide.floats).
static func ship(p: Vector2) -> bool:
	if not lit() or not on(): return false
	var q: Vector2 = (p - sq(BeaconData.SHIP)).rotated(-deg_to_rad(BeaconData.SHIP[2]))
	return absf(q.x) < 82 and absf(q.y) < 262


static func home(id: String) -> Variant: return sq(BeaconData.AT_HOME) if id == "abel" and Save.d.zone == BeaconData.ZONE and lit() and not gone_abel() else null
static func absent(id: String, zone: Zone) -> bool:
	if id == "lisle" or fallen(id): return true      # (he is one of the outlaws, with a body of his own)
	if zone == null or zone.id != BeaconData.ZONE or not _is(): return false
	if id == "abel" and gone_abel(): return true
	return mode() == "eve" and (id == "abel" or _d().help.has(id))


## From the test panel, at each point and each of its ends.
static func rehearse(world: GameWorld, what: String) -> void:
	Sinking._d().merge({"state": "done", "salt": "ship", "marl": true, "last": "pale", "perkin": true, "sunk": true}, true)
	ReedNight._d().merge({"state": "done", "end": "quiet", "gil": "safe", "marl_is": "safe", "marl": true, "fell": true, "drowned": [], "flash": true}, true)
	if Witch.state() != "done": Witch._d().merge({"state": "done", "end": "trust", "told": "truth", "knew": true, "name": true}, true)
	for q in [SinkingData.QUEST, ReedData.QUEST, WitchData.QUEST]: Save.d.quests[q] = {"state": "done", "n": 0}
	Save.d.quests.erase(BeaconData.QUEST)
	Save.d.beacon = {}
	if Save.d.get("artifacts") is Dictionary: for id in ["blind", "glass"]:
		Save.d.artifacts.have.erase(id)
		Save.d.artifacts.worn.erase(id)
	var d := _d()
	var village := Vector2(103.4, 78.0) * BeaconData.T
	if what == "door": return world.enter_zone(BeaconData.ZONE, village)
	d.state = "asked"
	Save.d.quests[BeaconData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [BeaconData.QUEST]
	match what:
		"head": return world.enter_zone(BeaconData.ZONE, sq([202.4, 78.4]))
		"fight":
			world.enter_zone(BeaconData.ZONE, sq([199.4, 69.6]))
			return fight()
		"offer":
			d.merge({"offer": BeaconData.SHARE_MORE, "yes": true, "crates": true}, true)
			return world.enter_zone(BeaconData.ZONE, village)
		"trap", "sell", "quay_trap", "quay_sell":
			d.merge({"offer": BeaconData.SHARE_MORE, "yes": true, "crates": true, "help": friends() if what.ends_with("trap") else []}, true)
			evening("trap" if what.ends_with("trap") else "sold")
			if what.begins_with("quay"): Tide.w.boats[0].p = sq([203.6, 84.6])
			return
		"light":
			d.merge({"state": "tell", "end": "out"}, true)
			Save.d.quests[BeaconData.QUEST].state = "ready"
			return world.enter_zone(BeaconData.ZONE, village)
	Save.d.quests[BeaconData.QUEST].state = "done"
	d.state = "done"
	match what:
		"lit": d.merge({"end": "out", "el": Save.d.first}, true)
		"dead": d.merge({"end": "trap", "el": "water", "help": ["corbin", "tilde"], "dead": ["tilde"]}, true)
		"sold": d.end = "sold"
		"lost": d.end = "lost"
	if what in ["lit", "dead"]: Artifacts.give("glass")
	if what == "sold": Artifacts.give("blind")
	world.enter_zone(BeaconData.ZONE, village if what != "lit" else sq([198.4, 72.4]))

class_name Witch
## "The one who freezes it" (v0.126, docs/zona-marisma-misiones.md): the marsh's third quest, and its guardian. Sanna wants the woman on the
## ice gone; what she does out there is told by nobody but her own house and the piles of the causeway. She fights like any guardian,
## but now and then she turns her back on you and freezes the road. Who says what is in WitchTalk, how it looks in WitchArt, what is seen
## from the front in ui/front_witch.gd; numbers in WitchData, words in WitchWords.
## Save.d.witch: state "", "asked", "tell", "done"; end "", "dead", "trust"; knew; pipe, cap ("", "taken", "given"); wystan "", "seen", "edge";
## told "", "dead", "truth", "lie", "wystan"; sunk.

## mode: "" (nothing up), "calm" (she knows that you know, and waits), "fight", "after" (on the ice, once she trusts you), "dying", "falls".
static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * WitchData.T
static func _d() -> Dictionary:
	if not Save.d.get("witch") is Dictionary: Save.d.witch = {}
	var d: Dictionary = Save.d.witch
	if not d.has("state"): d.merge({"state": "", "end": "", "knew": false, "pipe": false, "cap": "", "wystan": "", "told": "", "sunk": false})
	return d
static func state() -> String: return _d().state
static func end() -> String: return _d().end
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func mode() -> String: return w.mode if on() else ""
static func is_it(e: Enemy) -> bool: return e.def.get("id", "") == WitchData.WHO
## Her end is settled: she isn't there as a guardian any more.
static func gone(zone_id: String) -> bool: return zone_id == WitchData.ZONE and Save.d.get("witch") is Dictionary and end() != ""
static func burnt() -> bool: return Save.d.get("witch") is Dictionary and end() == "dead"
## Her name, once you have been told it.
static func named() -> bool: return Save.d.get("witch") is Dictionary and _d().get("name", false)
static func at_home(q: Array) -> Vector2: return Settle.spot(WitchData.ZONE, WitchData.HOUSE, q[0], q[1])


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != WitchData.ZONE: return
	var d := _d()
	w = {"world": world, "zone": zone, "mode": "", "e": null, "t": 0.0, "look": -PI / 2, "trial": false, "cross": false, "back": -1.0, "next": WitchData.FIRST, "turns": 0, "held": 0.0, "holds": 0, "turned": -99.0,
		"holes": [], "open": 3.0, "hold": null, "die": -1.0, "fall": -1.0, "say": {}, "greeted": false, "plates": [], "lost": zone.map.quest.lost, "lost_at": zone.map.quest.lost_at, "struck": -9.0, "thumps": {}}
	for e: Enemy in Run.E: if is_it(e): w.e = e
	if w.e != null: w.look = (sq(WitchData.YOU) - w.e.position).angle()
	if not burnt(): _trail()
	# (you left before she had finished)
	if d.end == "trust" and d.wystan == "edge":
		d.told = "wystan"
		d.wystan = "home"
	# with nobody to tell, the road goes by itself
	if burnt() and not d.sunk and _can_go() and not Save.d.quests.get(WitchData.QUEST, {}).get("state", "") in ["active", "ready"]:
		d.sunk = true
		Run.toast(T(WitchWords.MELTED), Color("#9fd0ff"))
	if burnt(): for door in Settle.doors.filter(func(x): return x.home == WitchData.HOUSE):
		Settle.doors.erase(door)
		door.queue_free()
	WitchArt.lay(zone)


## The road only goes once what is still to happen on it has happened (the salt cart and the lanterns).
static func _can_go() -> bool: return ReedNight.state() == "done"


static func _trail() -> void:
	var p := sq(WitchData.TRAIL[0])
	w.plates.append(p)
	for q in WitchData.TRAIL.slice(1):
		var to := sq(q)
		while p.distance_to(to) > WitchData.STEP:
			p = p.move_toward(to, WitchData.STEP)
			w.plates.append(p + Vector2(sin(w.plates.size() * 2.3), cos(w.plates.size() * 1.7)) * 7)


# ---------------------------------------------------------------- what the tide asks

## Her plates, over the water.
static func plate(p: Vector2) -> bool:
	if not on() or p.y < 5800 or p.x < 5300 or p.x > 7900: return false
	return w.plates.any(func(q): return p.distance_squared_to(q) < WitchData.PLATE * WitchData.PLATE)


## Open water where there was ice, or boards.
static func hole(p: Vector2) -> bool:
	if not on(): return false
	for h in w.holes: if h.t > 0 and h.t < WitchData.HOLE_STAYS and p.distance_to(h.p) < h.r - 6: return true
	return false
static func lost(p: Vector2) -> bool:
	if not on() or not (_d().sunk or w.fall >= 0) or p.y > 4500 or p.x < 4900 or p.x > 6700: return false
	var s := Sinking.where_on(p)
	if Sinking.point(s).distance_to(p) > 60: return false
	for i in w.lost.size(): if s > w.lost[i][0] and s < w.lost[i][1]: return _d().sunk or w.fall > i * WitchData.GOES
	return false


# ---------------------------------------------------------------- her mind

## (Creatures asks before anything else) True if this frame of hers is ours.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if not on() or not is_it(e): return false
	var P := Run.P
	var d := P.position.distance_to(e.position)
	if w.mode == "":
		if _d().knew:
			w.mode = "calm"
		elif e.aggro or d < WitchData.NOTICES:
			_say(WitchWords.H_STOP, 3.2)
			_fight(false)
	match w.mode:
		"calm":
			e.aggro = false
			if d < WitchData.GREETS * 1.5: w.look = rotate_toward(w.look, (P.position - e.position).angle(), dt * 3)
			if d < WitchData.GREETS and not w.greeted:
				w.greeted = true
				_say(WitchWords.H_CALM if _d().get("house", false) else WitchWords.H_CALM_ROAD, 4)
			e.move(dt, Vector2.ZERO, zone)
			return true
		"fight":
			if not e.aggro and d > 1200:      # (you left: it all begins again)
				_rest(e)
				return true
			e.aggro = true
			if w.back < 0:
				w.look = rotate_toward(w.look, (P.position - e.position).angle(), dt * 7)
				return false
			var to := sq(WitchData.HOLD) - e.position
			w.look = rotate_toward(w.look, to.angle(), dt * 9)
			e.cd = maxf(e.cd, .9)
			e.move(dt, Vector2.ZERO, zone)
			return true
	e.move(dt, Vector2.ZERO, zone)
	return true


## It begins. On trial she fights the same, and what counts is what you do when she turns.
static func _fight(trial: bool) -> void:
	w.merge({"mode": "fight", "trial": trial, "back": -1.0, "next": WitchData.FIRST, "turns": 0, "holds": 0, "open": 3.0}, true)
	if w.e != null: w.e.aggro = true
	if w.hold == null: w.hold = Spire._stand_in(w.world, sq(WitchData.HOLD), WitchData.HOLD_R, "witch-hold")


static func start(trial: bool) -> void:
	if not on() or w.e == null: return
	_fight(trial)
	w.e.cd = 1.4


## She lets it be, and goes back to the middle.
static func _rest(e: Enemy) -> void:
	e.hp = e.max
	e.position = sq(WitchData.RING)
	w.merge({"mode": "", "greeted": false, "holes": [], "cross": false, "back": -1.0}, true)
	_no_hold()


static func _no_hold() -> void:
	if w.hold == null: return
	Run.E.erase(w.hold)
	w.hold.queue_free()
	w.hold = null


## The road gives behind her: she turns to it, whatever you are doing.
static func _turn() -> void:
	w.back = WitchData.BACK
	w.turned = Run.time
	w.held = 0.0
	Sound.play("creak", sq(WitchData.HOLD), 4, .5)
	Run.shake = maxf(Run.shake, .12)
	var i: int = w.turns
	if w.trial: _say(WitchWords.H_WAIT[i % 3], 2.6)
	else:
		_say(WitchWords.H_TURN[i % 3], 3)
		if i == 0: Run.toast(T(WitchWords.CREAK), Color("#bfe4ff"))


static func _turned_back() -> void:
	w.back = -1.0
	w.turns += 1
	w.next = WitchData.EVERY
	if w.trial and (w.turns + w.holds >= WitchData.TURNS): return passed()
	_say(WitchWords.H_AGAIN[w.turns % 2], 2)


## Something of yours gets to her (Combat, before the blow).
static func struck(e: Enemy, form: String) -> void:
	if not on() or not is_it(e): return
	if w.mode in ["", "calm"]:
		var knew: bool = w.mode == "calm"
		_fight(false)
		w.cross = knew
		_say(WitchWords.H_HIT if knew else WitchWords.H_STOP, 3)
	elif w.mode == "fight" and w.trial and w.back >= 0 and Run.time - w.turned > WitchData.GRACE and form != "trap":
		w.trial = false
		w.cross = true
		_say(WitchWords.H_HIT, 4)
## What her health can't go under while she tries you (Combat.deal).
static func spared(e: Enemy) -> void:
	if not on() or not is_it(e) or not w.trial or w.mode != "fight": return
	var low := e.max * WitchData.FLOOR
	if e.hp >= low: return
	e.hp = low
	if w.back < 0: w.next = minf(w.next, .4)


## Your last breath, on trial: she stops.
static func stays_hand() -> bool:
	if mode() != "fight" or not w.trial: return false
	var P := Run.P
	P.hp = P.max * .3
	P.iframes = 2.5
	P.position = sq(WitchData.YOU)
	Run.TE.clear()
	Run.PR.clear()
	Run.fade = 1.2
	_rest(w.e)
	w.mode = "calm"
	w.greeted = true
	_say(WitchWords.H_FAIL, 5)
	return true


## The road itself, while she holds it: what bears a weight bears this one.
static func is_stand_in(e: Enemy) -> bool: return e.trouble == "witch-hold"
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or w.mode != "fight": return
	if Run.time - w.struck < .12: return
	w.struck = Run.time
	if w.back < 0 or not el in WitchData.HOLDS: return
	w.held += WitchData.HELD_FLOW if form in SpireData.HELD_FORMS else WitchData.HELD
	Run.ring(e.x, e.y, 70, Color(MagicData.ELEMENTS[el].c), .4)
	Sound.play("hit_" + el, e.position, 0, .7)
	if w.held < 1: return
	w.holds += 1
	_say(WitchWords.H_HELD, 3)
	# (whoever knows, and does this, needn't say it)
	if _d().knew and not w.cross: w.trial = true
	w.back = .05


## (Sight.noise) What lands on the ring: frost closes it.
static func lands(p: Vector2, el: String) -> void:
	if not on() or el != "frost": return
	for h in w.holes: if h.p.distance_to(p) < h.r + 40: h.t = maxf(h.t, WitchData.HOLE_STAYS)


static func _open(dt: float) -> void:
	var c := sq(WitchData.RING)
	for h in w.holes:
		var was: float = h.t
		h.t += dt
		if was >= 0 or h.t < 0: continue
		Sound.play("hit_frost", h.p, 4, .6)
		Run.ring(h.p.x, h.p.y, h.r + 14, Color("#e8f6ff"), .4)
		Run.shake = maxf(Run.shake, .14)
		if Run.P.position.distance_to(h.p) < h.r - 4 and Run.P.iframes <= 0: _fall_in(h)
	w.holes = w.holes.filter(func(h): return h.t < WitchData.HOLE_STAYS + 1.2)
	if w.mode != "fight" or w.back >= 0: return
	w.open -= dt
	if w.open > 0 or w.holes.size() >= WitchData.HOLES: return
	w.open = WitchData.HOLE_EVERY
	var at: Vector2 = Run.P.position + Run.P.velocity * .35
	if at.distance_to(c) > 350 or at.distance_to(w.e.position) < 110 or w.holes.any(func(h): return h.p.distance_to(at) < 90): return
	w.holes.append({"p": at, "r": WitchData.HOLE_R, "t": -WitchData.HOLE_WARNS, "s": randf() * TAU})
	Sound.play("creak", at, -2, 1.5)


static func _fall_in(h: Dictionary) -> void:
	var P := Run.P
	P.hp = maxf(1, P.hp - P.max * WitchData.HOLE_HURTS)
	P.st.water = maxf(P.st.water, 2.0)
	P.st.frost = maxf(P.st.frost, 2.0)
	var out: Vector2 = (P.position - h.p).normalized() if P.position.distance_to(h.p) > 2 else (sq(WitchData.RING) - h.p).normalized()
	P.position = h.p + out * (h.r + P.r + 8)
	P.kx = 0
	P.ky = 0
	Sound.play("hit_water", P.position)
	Run.txt(P.x, P.y - 34, T(WitchWords.HOLE), "#bfe4ff", true)


# ---------------------------------------------------------------- how it ends

## She trusts you.
static func passed() -> void:
	var d := _d()
	var e: Enemy = w.e
	w.merge({"mode": "after", "spot": e.position, "holes": [], "back": -1.0, "held_it": w.holds > 0}, true)
	_no_hold()
	d.end = "trust"
	d.held = w.holds > 0
	d.knew = true
	Karma.shift(WitchData.TRUST_KARMA)
	# as much as beating her, and it counts for whoever asked for the guardians
	Rules.gain_char_xp(roundi(e.def.xp * (1 + e.lvl * .35)))
	Bestiary.fell(e)
	Quests.kill(e)
	Run.TE.clear()
	Run.PR.clear()
	Run.E.erase(e)
	e.queue_free()
	w.e = null
	if d.state == "asked": _tell()
	Save.save()
	Run.talk_now = {"npc": "halla", "at": Run.time + 1.4}
	if Run.people.has("halla"): Run.people.halla.merge({"at": w.spot, "to": w.spot}, true)


static func _tell() -> void:
	_d().state = "tell"
	if Save.d.quests.has(WitchData.QUEST): Save.d.quests[WitchData.QUEST].state = "ready"


## She has said all she had to say, and goes.
static func go_home() -> void:
	Artifacts.give("rope")
	var d := _d()
	d.name = true
	if d.wystan == "edge": d.told = "wystan"
	d.wystan = "home" if d.wystan == "edge" else d.wystan
	if on() and w.mode == "after":
		w.mode = ""
		Run.fade = 1.8
		if Run.people.has("halla"): Run.people.halla.merge({"at": at_home(WitchData.AT_HOME), "to": at_home(WitchData.AT_HOME)}, true)
	Save.save()


## (Combat.enemy_died) She falls.
static func fell(e: Enemy) -> void:
	if not is_it(e) or not on(): return
	var d := _d()
	d.end = "dead"
	d.met = d.knew
	if d.knew: Karma.shift(WitchData.KNEW_KARMA)
	w.merge({"mode": "dying", "die": 0.0, "spot": e.position, "holes": [], "back": -1.0, "e": null}, true)
	_no_hold()
	Run.TE.clear()
	Run.PR.clear()
	if d.state == "asked": _tell()
	Save.save()


static func _dying(dt: float) -> void:
	var was: float = w.die
	w.die += dt
	var at := func(k: String) -> bool: return was < WitchData.DIES[k] and w.die >= WitchData.DIES[k]
	Run.P.iframes = maxf(Run.P.iframes, .3)
	if at.call("one"): _say(WitchWords.H_DIE_KNEW if _d().knew else WitchWords.H_DIE_NOT, 3.4)
	if at.call("two"): _say(WitchWords.H_DIE, 3.8)
	if at.call("flame"): Sound.play("hit_frost", w.spot, 2, .5)
	if at.call("house"):
		Sound.play("furnace", Run.P.position, 0, .6)
		Run.shake = maxf(Run.shake, .2)
	if w.die < WitchData.DIES.end: return
	w.mode = ""
	w.die = -1.0
	for door in Settle.doors.filter(func(x): return x.home == WitchData.HOUSE):
		Settle.doors.erase(door)
		door.queue_free()
	w.plates = []
	Artifacts.give("frostheart")
	Run.toast(T(WitchWords.HEART), Color("#9fd8ff"))
	Save.save()


## The view goes to her house as it burns, and to the road as it goes; and you wait.
static func glancing() -> bool: return on() and (w.mode == "falls" or w.mode == "dying" and w.die > WitchData.DIES.flame)
static func look_away() -> Vector2:
	if not glancing(): return Vector2.ZERO
	var P := Run.P.position
	if w.mode == "falls":
		var i := clampi(floori(w.fall / WitchData.GOES), 0, w.lost.size() - 1)
		var mid := func(k: int) -> Vector2: return Sinking.point((w.lost[k][0] + w.lost[k][1]) / 2)
		var from: Vector2 = P if i == 0 else mid.call(i - 1)
		var k := smoothstep(0, .7, w.fall - i * WitchData.GOES)
		var home := smoothstep(0, 1, w.fall - w.lost.size() * WitchData.GOES - 1.2)
		return from.lerp(mid.call(i), k).lerp(P, home) - P
	var q: Dictionary = WitchData.DIES
	return flame().lerp(P, smoothstep(q.back, q.end, w.die)) - P
## Where the blue flame is, from her lantern to her roof.
static func flame() -> Vector2:
	var q: Dictionary = WitchData.DIES
	return (w.spot as Vector2).lerp(at_home([3, 2.5]), smoothstep(q.flame, q.house, w.die))


# ---------------------------------------------------------------- the village

static func due() -> bool: return ReedNight.state() == "done" and ReedNight.mode() == "" and state() == ""
static func begin() -> void:
	Commission.start(WitchData.QUEST)
	_d().state = "asked"
	People.add("sanna", "witch")
	if end() != "": _tell()
	Save.save()


static func _enter(at: Vector2, title := "") -> void:
	var world: GameWorld = w.world if not w.is_empty() else Run.zone.get_parent()
	world.enter_zone(WitchData.ZONE, at)
	Run.fade = 2.2
	Run.banner = {"name": T(title), "sub": "", "t": 3.0} if title != "" else {"name": "", "sub": "", "t": 0.0}


## Dinner; and then the road.
static func dinner() -> void:
	_d().told = "dead"
	_enter(sq(WitchData.DOOR))
	if _d().sunk:
		Run.talk_now = {"npc": "sanna", "at": Run.time + .8}
		return
	Run.toast(T(WitchWords.DINNER), Color("#e8dcc0"))
	w.mode = "falls"
	w.fall = -1.6


static func _falls(dt: float) -> void:
	var was: float = w.fall
	w.fall += dt
	Run.P.iframes = maxf(Run.P.iframes, .3)
	for i in w.lost.size():
		if was < i * WitchData.GOES and w.fall >= i * WitchData.GOES:
			Sound.play("creak", Run.P.position, 5, .45)
			Sound.play("hit_water", Run.P.position, 0, .5)
			Run.shake = maxf(Run.shake, .22)
	if w.fall < w.lost.size() * WitchData.GOES + 2.4: return
	w.mode = ""
	_d().sunk = true
	Save.save()
	Run.talk_now = {"npc": "sanna", "at": Run.time + .2}


## It is over. told: what you said of her.
static func finish(told: String) -> void:
	var d := _d()
	d.told = told
	d.state = "done"
	Save.d.quests[WitchData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != WitchData.QUEST)
	Karma.word(WitchData.ZONE, "good", WitchData.WORD[told])
	People.add("sanna", "witch_" + told)
	Rules.gain_char_xp(WitchData.XP)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": WitchData.XP}), Color("#ffd76a"))
	Save.save()


## You know what she does.
static func know() -> void:
	var d := _d()
	if d.knew: return
	d.knew = true
	Run.toast(T(WitchWords.KNOWN), Color("#9fd8ff"))
	Save.save()


## With Wystan, under the boards; and back in the village when he has seen it (ui/front_witch.gd).
static func row() -> void:
	_d().wystan = "rowing"
	Tide.set_high(false)
	Run.fade = 1.6
	Run.front_now = "piles"
static func seen_piles() -> void:
	know()
	if _d().wystan != "rowing": return
	_d().wystan = "seen"
	People.add("wystan", "witch_piles")
	Save.save()
	Run.fade = 1.6
	Run.talk_now = {"npc": "wystan", "at": Run.time + .6}


# ---------------------------------------------------------------- each frame

static func _say(s: String, secs := 3.0) -> void: w.say = {"text": T(s), "t": 0.0, "for": secs}

static func now() -> String:
	var S: Dictionary = WitchWords.STEPS
	var d := _d()
	if state() == "tell": return S.tell
	if mode() == "fight" and w.trial: return S.trial
	if d.wystan == "edge": return S.wystan
	return S.go if not d.knew else S.pipe if d.pipe and d.wystan == "" else S.know


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if not w.say.is_empty():
		w.say.t += dt
		if w.say.t > w.say["for"]: w.say = {}
	_open(dt)
	if w.mode in ["calm", "after"] or w.mode == "fight" and w.trial: _keep_off(dt)
	match w.mode:
		"dying": return _dying(dt)
		"falls": return _falls(dt)
		"fight":
			var e: Enemy = w.e
			if e == null or e.hp <= 0: return
			var c := sq(WitchData.RING)
			if e.position.distance_to(c) > WitchData.REACH: e.position = c + (e.position - c).limit_length(WitchData.REACH)
			if w.back >= 0:
				w.back -= dt * (1 + w.held)
				if w.back <= 0: _turned_back()
				return
			w.next -= dt
			if w.next <= 0 and e.stun <= 0 and e.frozen <= 0: _turn()


## What there is between you two is nobody else's: whatever sets foot on her ice freezes to it.
static func _keep_off(dt: float) -> void:
	w.off = w.get("off", 0.0) - dt
	if w.off > 0: return
	w.off = .5
	for e: Enemy in Run.enemies_near(sq(WitchData.RING).x, sq(WitchData.RING).y, WitchData.REACH):
		if is_it(e) or e.trouble != "" or e.hp <= 0: continue
		e.aggro = false
		if e.frozen < .6: Combat.freeze_e(e, 3)


static func in_house(p: Vector2) -> bool:
	var h := Settle.town_house(WitchData.ZONE, WitchData.HOUSE)
	return Rect2(h.x, h.y, h.w, h.h).has_point(Settle.way(h).affine_inverse() * p)


static func near(p: Vector2) -> String:
	if not on() or w.mode in ["fight", "dying", "falls"]: return ""
	if w.mode == "calm" and w.e != null and p.distance_to(w.e.position) < WitchData.TALKS: return "witch:talk"
	if Tide.aboard():
		return "witch:piles" if Tide.level() < WitchData.LOW and p.distance_to(sq(WitchData.PILES)) < WitchData.PILES_NEAR and (not _d().knew or Tide.ashore() == null) else ""
	if not in_house(p): return ""
	if burnt(): return "witch:ruin"
	var best := ""
	var bd := 74.0
	for k in [["plan", WitchData.TABLE], ["shelf", WitchData.SHELF], ["bed", WitchData.BED]]:
		if k[0] == "bed" and end() != "trust": continue
		var l := p.distance_to(at_home(k[1]))
		if l < bd:
			bd = l
			best = "witch:" + k[0]
	return best


static func use(what: String) -> void:
	match what:
		"witch:plan", "witch:shelf":
			_d().house = true
			Run.front_now = what.substr(6)
		"witch:piles": Run.front_now = "piles"
		"witch:ruin": Run.toast(T(WitchWords.RUIN), Color("#9fd8ff"))
		"witch:bed":
			Run.P.hp = Run.P.max
			Run.P.mana = Run.P.max_mana
			Artifacts.rest()
			Run.fade = 1.8
			Run.toast(T(WitchWords.SLEPT), Color("#cfe9ff"))
			Save.save()


static func home(id: String) -> Variant:
	if not on(): return null
	if id == "halla": return w.spot if w.mode == "after" else at_home(WitchData.AT_HOME)
	return sq(WitchData.EDGE) if id == "wystan" and _d().wystan == "edge" else null
static func absent(id: String, zone: Zone) -> bool: return id == "halla" and zone != null and zone.id == WitchData.ZONE and end() != "trust"


## From the test panel, at each point and each of its ends.
static func rehearse(world: GameWorld, what: String) -> void:
	Sinking._d().merge({"state": "done", "salt": "ship", "marl": true, "last": "pale", "perkin": what != "house", "sunk": true}, true)
	ReedNight._d().merge({"state": "done", "end": "quiet", "gil": "safe", "marl_is": "", "fell": true, "drowned": []}, true)
	for q in [SinkingData.QUEST, ReedData.QUEST]: Save.d.quests[q] = {"state": "done", "n": 0}
	Save.d.quests.erase(WitchData.QUEST)
	Save.d.witch = {}
	Run.boss_down.erase(WitchData.WHO)
	if Save.d.get("artifacts") is Dictionary: for id in ["rope", "frostheart"]:
		Save.d.artifacts.have.erase(id)
		Save.d.artifacts.worn.erase(id)
	var d := _d()
	if what == "door": return world.enter_zone(WitchData.ZONE, sq(WitchData.DOOR))
	d.state = "asked"
	Save.d.quests[WitchData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [WitchData.QUEST]
	match what:
		"house": return world.enter_zone(WitchData.ZONE, Settle.spot(WitchData.ZONE, WitchData.HOUSE, 3.4, 4.2))
		"piles":
			d.merge({"knew": true, "house": true, "pipe": true}, true)
			return world.enter_zone(WitchData.ZONE, Vector2(5443, 3860))
		"blind": return world.enter_zone(WitchData.ZONE, sq(WitchData.YOU))
		"knowing", "wystan":
			d.merge({"knew": true, "house": true, "pipe": what == "wystan", "wystan": "edge" if what == "wystan" else ""}, true)
			return world.enter_zone(WitchData.ZONE, sq(WitchData.YOU))
	Save.d.quests[WitchData.QUEST].state = "done"
	d.merge({"state": "done", "end": "dead" if what == "dead" else "trust", "told": what, "knew": what != "dead", "sunk": what == "dead", "name": what != "dead", "wystan": "home" if what == "wystan_told" else ""}, true)
	if what == "wystan_told": d.told = "wystan"
	Artifacts.give("frostheart" if what == "dead" else "rope")
	world.enter_zone(WitchData.ZONE, sq(WitchData.DOOR) if what != "truth" else Settle.spot(WitchData.ZONE, WitchData.HOUSE, 3.4, 4.2))

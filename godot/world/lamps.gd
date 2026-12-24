class_name Lamps
extends Node2D
## The capital's lamps, and its first quest (v0.96; the design is in docs/capital-farolas.md, numbers and words in
## LampData). Every lamp burns with the spring's magic. Those to the north have gone out: any element lights one
## again, conjured at it or thrown, but in the night of the quest something drinks its light, which runs off under the
## paving, straight to the grate of the hidden court. There come the sips, that leave you for any light.
##
## The save: Save.d.lamps = {state: "" | "night" | "off" | "ready" | "done", trails: {lamp: element}, drunk: [lamp],
## nit: "" | "asked" | "free" | "held" | "accused", out: whether what was below is dead, told, slept, ash}. By night
## (state night or ready) the quarter is dark. The rest, in w, lives while you are in the quarter.

static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func on(zone: Zone) -> bool: return zone != null and zone.id == LampData.ZONE
static func sq(v) -> Vector2: return Vector2(v[0], v[1]) * LampData.T
static func grate() -> Vector2: return sq(LampData.GRATE)
static func tint(el: String) -> Color: return LampData.WARM if el in ["", "warm"] else Color(MagicData.ELEMENTS[el].c).lightened(.15)


static func _d() -> Dictionary:
	if Save.d.get("lamps") is Dictionary and Save.d.lamps.has("slept"): return Save.d.lamps
	if not Save.d.get("lamps") is Dictionary: Save.d.lamps = {}
	Save.d.lamps.merge({"state": "", "trails": {}, "drunk": [], "nit": "", "out": false, "told": false, "slept": -1e9})
	return Save.d.lamps


static func state() -> String: return _d().state
static func night(zone: Zone = Run.zone) -> bool: return on(zone) and state() in ["night", "ready"]
## The fight in the court is on: the quarter is not safe while it lasts.
static func fighting() -> bool: return on(Run.zone) and not w.get("fight", {}).is_empty()


# ---------------------------------------------------------------- the zone

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if not on(zone): return
	var list: Array = zone.map.get("lamps", [])
	w = {"world": world, "at": list.map(func(q): return Vector2(q[0], q[1])), "off": list.map(func(q): return int(q[2]) == 1), "lit": {}, "cold": {}, "runs": [], "seen": {},
		"aim": {}, "spots": {}, "came": 0.0, "fight": {}, "wave": 1e9, "said": {}, "hum": 0.0}
	if not _d().has("plan"): _moved()
	var view := Lamps.new()
	view.name = "Lamps"
	view.z_index = -1
	zone.add_child(view)
	var dark := Dark.new()
	dark.name = "Night"
	dark.z_index = 6
	zone.add_child(dark)
	var glow := Glow.new()
	glow.name = "LampGlow"
	glow.z_index = 6
	zone.add_child(glow)
	var words := Words.new()
	words.z_index = 7
	words.visibility_layer = GameWorld.LABELS
	zone.add_child(words)
	if night(zone): _dusk()


## A game from before the houses were turned to their streets (v0.112) knows its lamps by where they stood then: each of yours
## passes to the nearest that stands now.
static func _moved() -> void:
	var d := _d()
	var now := {}
	for i in d.trails.keys().map(func(k): return int(k)) + d.drunk.map(func(k): return int(k)):
		if now.has(i) or i >= LampData.STOOD.size(): continue
		var free := range(w.at.size()).filter(func(k): return not k in now.values())
		free.sort_custom(func(a, b): return w.at[a].distance_to(sq(LampData.STOOD[i])) < w.at[b].distance_to(sq(LampData.STOOD[i])))
		now[i] = free[0]
	var trails := {}
	for i in d.trails: if now.has(int(i)): trails[str(now[int(i)])] = d.trails[i]
	d.trails = trails
	d.drunk = d.drunk.filter(func(i): return now.has(int(i))).map(func(i): return now[int(i)])
	d.plan = 2


## The dead lamps can be struck by your spells: each has a stand-in, set aside while it can't take light.
static func _dusk() -> void:
	for i in w.at.size():
		if w.off[i] and not w.aim.has(i): w.aim[i] = Spire._stand_in(w.world, w.at[i], .5, "lamp%d" % i)


static func _find(q: Array) -> int:
	var best := -1
	for i in w.at.size():
		if best < 0 or w.at[i].distance_to(sq(q)) < w.at[best].distance_to(sq(q)): best = i
	return best


static func in_yard(p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, PackedVector2Array(LampData.YARD.map(sq)))
static func of_yard(i: int) -> bool: return in_yard(w.at[i])


## What a lamp burns with now: an element, "warm" (the spring's own light) or "" when it is dead.
static func burns(i: int) -> String:
	var d := _d()
	if _drunk(i): return ""
	if w.lit.has(i): return w.lit[i].el
	if d.state == "done" or (d.state == "ready" and w.at[i].distance_to(grate()) < w.wave): return d.trails.get(str(i), "warm")
	return "" if w.off[i] else "warm"


static func _drunk(i: int) -> bool: return _d().drunk.any(func(k): return int(k) == i)
static func _takes(i: int) -> bool: return burns(i) == "" and not _drunk(i) and not w.cold.has(i)


# ---------------------------------------------------------------- lighting and drinking

## The lamp an element could be conjured at from here: {i, p}, or {}.
static func answers(el: String, verb: String) -> Dictionary:
	if not on(Run.zone) or w.is_empty(): return {}
	var best := {}
	var d := LampData.REACH
	for i in w.at.size():
		var q: float = Run.P.position.distance_to(w.at[i])
		if q >= d: continue
		var b := burns(i)
		if verb == "create" and not _takes(i): continue
		# a warm lamp gives its fire; one of yours, the element you lit it with
		if verb == "absorb" and (b == "" or w.lit.has(i) or el != ("fire" if b == "warm" else b)): continue
		d = q
		best = {"i": i, "p": w.at[i] + Vector2(0, -6)}
	return best


static func conjure(el: String, verb: String, i: int) -> void:
	if not on(Run.zone): return
	if verb == "create":
		if not Save.d.notes.has("lamp:" + el): Save.d.notes.append("lamp:" + el)
		light(i, el)
		return
	_d().drunk.append(i)
	Karma.shift(LampData.KARMA.drunk)
	Karma.word(LampData.ZONE, "bad", LampData.WORD.drunk)
	Run.toast(T(LampData.DRUNK), Color("#c97060"))
	Conjure.offer(el, "lamp%d" % i)
	Save.save()


## One of your spells touches a dead lamp (Combat.hit_enemy).
static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("lamp")
static func hit(e: Enemy, el: String) -> void:
	var i := int(e.trouble.substr(4))
	if el != "" and _takes(i): light(i, el)


static func light(i: int, el: String) -> void:
	if not _takes(i): return
	w.lit[i] = {"el": el, "t": 0.0, "left": 1.0}
	Sound.play("hit_" + el, w.at[i])
	Run.ring(w.at[i].x, w.at[i].y, 60, MagicData.ELEMENTS[el].c, .5)
	if not night(): return
	w.el = el
	if of_yard(i) and not _d().out: _wake()


## Its light is gone: down the post and off under the street.
static func _drain(i: int) -> void:
	var el: String = w.lit[i].el
	w.lit.erase(i)
	w.cold[i] = LampData.COLD
	if state() in ["", "off"]:
		Run.toast(T(LampData.DAYLIGHT), tint(el))
		return
	if state() != "night": return
	_d().trails[str(i)] = el
	if of_yard(i):
		Save.save()
		return
	Sound.play("creak", w.at[i])
	w.runs = w.runs.filter(func(r): return r.i != i)
	w.runs.append({"i": i, "el": el, "d": 0.0, "far": trail_length(i), "done": false})


static func trail_length(i: int) -> float:
	var all: float = w.at[i].distance_to(grate())
	return all if of_yard(i) else minf(all * LampData.TRAIL_PART, LampData.TRAIL * LampData.T)


## The street lamps whose trail you have seen.
static func trails() -> Array:
	return _d().trails.keys().map(func(k) -> int: return int(k)).filter(func(i): return not of_yard(i) and not w.runs.any(func(r): return r.i == i and not r.done))


static func _run_done(i: int) -> void:
	var n := trails().size()
	if Save.d.quests.has(LampData.QUEST): Save.d.quests[LampData.QUEST].n = mini(n, LampData.NEEDED)
	Save.save()
	if n == 1: _speak("lamplighter", LampData.FIRST_RUN)
	elif n >= 2 and _d().nit == "": _guard_comes()


static func _speak(id: String, line: String) -> void:
	if not Run.people.has(id) or ZoneMarks.gone(id): return
	Run.people[id].say = T(line)
	Run.people[id].say_t = 4.0


# ---------------------------------------------------------------- Nit and the guard

## The guard comes out of the dark with the boy, to where you are.
static func _guard_comes() -> void:
	var P := Run.P.position
	var from := P + Vector2(70, 0)
	var to := P + Vector2(58, 10)
	var space := Run.zone.get_world_2d().direct_space_state
	for a in 24:
		var way := Vector2.from_angle(a * TAU / 24)
		var far := P + way * 380
		var q := PhysicsRayQueryParameters2D.create(P + way * 46, far, Zone.L_WALK)
		if Run.zone.bad_step(P + way * 62, 16) or Run.zone.bad_step(far, 16) or Heights.level(Run.zone, far) != Heights.level(Run.zone, P) or not space.intersect_ray(q).is_empty(): continue
		from = far
		to = P + way * 62
		break
	var by := (to - P).normalized().orthogonal() * 74
	if Run.zone.bad_step(to + by, 12): by = -by
	_d().nit = "asked"
	w.spots = {"tguard_n": to, "urchin": to + by}
	for id in w.spots: Run.people[id].at = from + (by if id == "urchin" else Vector2.ZERO)
	Run.call_out(T("Avenue guard"), T(LampData.GUARD_SHOUT), from)
	Run.talk_now = {"npc": "tguard_n", "at": Run.time + 2.4}
	Save.save()


static func judge(what: String) -> void:
	var d := _d()
	d.nit = what
	Karma.shift(LampData.KARMA[what])
	if LampData.WORD.has(what): Karma.word(LampData.ZONE, "good", LampData.WORD[what])
	w.came = 0.0
	Save.save()


## Where someone stands tonight, or null for their usual place.
static func home(id: String) -> Variant:
	if w.is_empty() or not on(Run.zone): return null
	if w.spots.has(id): return w.spots[id]
	if id != "urchin" or not night(): return null
	match _d().nit:
		"": return sq(LampData.NIT_WICK)
		"free": return sq(LampData.NIT_FREE)
		"held", "accused": return sq(LampData.NIT_HELD) if state() == "night" else sq(LampData.NIT_WICK)
	return null


static func hurry(id: String) -> bool: return not w.is_empty() and w.spots.has(id)


## In bed, or not in the city at all.
static func absent(id: String) -> bool:
	if id == LampData.ASH: return not (night() and Guild.member("ash"))
	return night() and id not in LampData.AWAKE


# ---------------------------------------------------------------- the quest

static func step() -> String:
	var d := _d()
	if d.state == "off": return "off"
	if d.state == "ready": return "back"
	if d.out: return "look"
	if fighting(): return "fight"
	var n: int = trails().size() if not w.is_empty() and on(Run.zone) else d.trails.size()
	return "first" if n == 0 else "more" if n < LampData.NEEDED else "door" if d.nit == "free" else "cross"


## What the journal and the screen say of the quest now.
static func now() -> String: return LampData.STEPS[step()]


static func nightfall() -> void:
	var d := _d()
	d.state = "night"
	w.cold = {}
	if not Save.d.quests.has(LampData.QUEST):
		Save.d.quests[LampData.QUEST] = {"state": "active", "n": 0}
		var pins: Array = Save.d.pinned.filter(func(x): return Save.d.quests.has(x) and Save.d.quests[x].state in ["active", "ready"])
		if pins.size() < 3: pins.append(LampData.QUEST)
		Save.d.pinned = pins
		Run.toast(T("New quest: {name}.").format({"name": T(Quests.def(LampData.QUEST).name)}), Color("#ffd76a"))
	Run.fade = 1.6
	_dusk()
	_put("urchin")
	_speak("lamplighter", LampData.WICK_GO)
	Save.save()


static func _put(id: String) -> void:
	var p = home(id)
	if p != null and Run.people.has(id): Run.people[id].at = p


## Morning again: the quest put off, or done.
static func daybreak(to: String) -> void:
	_d().state = to
	w.lit = {}
	w.runs = []
	w.spots = {}
	_stop_fight()
	for i in w.aim: w.aim[i].hp = 0
	for i in w.aim: w.aim[i].no_death = true
	w.aim = {}
	Run.fade = 1.6
	for n in Run.zone.def.npcs: if Run.people.has(n.id): Run.people[n.id].at = Vector2(n.x, n.y)
	Save.save()


## Under the grate.
static func take() -> void:
	var d := _d()
	if d.state != "night" or not d.out: return
	d.state = "ready"
	w.wave = 0.0
	w.lit = {}
	Sound.play("waystone", grate())
	Save.d.quests[LampData.QUEST].state = "ready"
	Run.toast(T("Quest completed: {name}. Go to {giver} to get your reward.").format({"name": T(Quests.def(LampData.QUEST).name), "giver": T(Quests.giver_name("lamplighter"))}), Color("#ffd76a"), LampData.QUEST)
	Save.save()


static func reward() -> void:
	var d := _d()
	var q := Quests.def(LampData.QUEST)
	Save.d.quests[LampData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != LampData.QUEST)
	Rules.gain_char_xp(q.xp)
	var used := {}
	for k in d.trails: used[d.trails[k]] = true
	for el in used: Rules.gain(el, LampData.MASTERY, false)
	Karma.shift(LampData.KARMA.done)
	Karma.word(LampData.ZONE, "good", LampData.WORD.done)
	if d.nit == "accused": Karma.word(LampData.ZONE, "bad", LampData.WORD.truth)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": q.xp}), Color("#ffd76a"))
	if Bestiary.complete_once(): Run.toast(T("In your bestiary, the pages of the Sip and the Great Gulp are complete."), BestiaryData.GOLD)
	daybreak("done")
	Workshops.clear()
	Run.toast(T(WorkData.OPENED), Color("#ffd76a"))


static func near(p: Vector2) -> String:
	if state() == "night" and _d().out and p.distance_to(grate()) < 74: return "lamps:grate"
	return ""


## The interact button beside the grate: what there is under it, as a talk.
static func under(close: Callable) -> Dictionary:
	return {"name": T(LampData.GRATE_NAME), "role": "", "c": "#9a8ab8", "portrait": "pipe_collar", "text": T(LampData.GRATE_TEXT), "options": [
		{"label": T(LampData.GRATE_TAKE), "fn": func():
			take()
			close.call()}]}


static func _pick(list: Array) -> String: return T(list[floori(Run.rand() * list.size()) % list.size()])


## What people say of all this, or {} for their usual words (Quests.talk).
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if not on(Run.zone): return {}
	var d := _d()
	var bye := [{"label": T("Farewell"), "fn": close}]
	var then := func(who: String, text: String, options: Array) -> void:
		Run.dialog_next = Quests._say(Quests._npc(who), T(text), options)
		reopen.call()
	match id:
		"lamplighter":
			if d.state == "" or d.state == "off":
				if Karma.hostile(LampData.ZONE): return {}
				return Quests._say(n, T(LampData.WICK_ASK if d.state == "" else LampData.WICK_AGAIN), [
					{"label": T(LampData.WICK_STAY), "fn": func():
						nightfall()
						close.call()},
					{"label": T("Not now"), "fn": close}])
			if d.state == "ready":
				return Quests._say(n, T(LampData.WICK_LIT), [{"label": T(LampData.WICK_SHOW), "fn": func():
					then.call(id, LampData.WICK_STAMP, [{"label": T("Take the reward (+{xp} experience)").format({"xp": Quests.def(LampData.QUEST).xp}), "fn": func():
						reward()
						close.call()}])}])
			if d.state == "night":
				var s := step()
				var text: String = LampData.WICK_FIRST if s == "first" else LampData.WICK_MORE if s == "more" else LampData.WICK_CROSS
				return Quests._say(n, T(text), [{"label": T("On my way"), "fn": close}, {"label": T(LampData.WICK_LATER), "fn": func():
					daybreak("off")
					close.call()}])
			if not d.drunk.is_empty() and Run.rand() < .5: return Quests._say(n, T(LampData.WICK_DRUNK), bye)
			var own: String = d.trails.get(str(_find(LampData.WICKS)), "")
			if own != "": return Quests._say(n, T(LampData.WICK_COLOR[own]), bye)
			return {}
		"tguard_n":
			if d.nit == "asked":
				var opts := []
				for what in ["free", "held", "accused"]:
					opts.append({"label": T(LampData.NIT_OPTS[what]), "fn": func():
						judge(what)
						var last := bye if what != "free" else [{"label": T(LampData.NIT_TURN), "fn": func(): then.call("urchin", LampData.NIT_THANKS, bye)}]
						then.call("tguard_n", LampData.GUARD_SAYS[what], last)})
				return Quests._say(n, T(LampData.GUARD_ASKS), opts)
		"urchin":
			if night():
				if d.nit == "asked": return talk("tguard_n", Quests._npc("tguard_n"), close, reopen)
				var line: String = {"": "", "free": LampData.NIT_THANKS, "held": LampData.NIT_HELD_LINE, "accused": LampData.NIT_ACCUSED}[d.nit]
				return Quests._say(n, T(line) if line != "" else _pick(LampData.NIT_LADDER), bye)
			if d.state == "done": return Quests._say(n, _pick(LampData.NIT_AFTER.get(d.nit, LampData.NIT_AFTER[""])), bye)
		"gate_sergeant":
			if d.state == "night" and d.nit == "held":
				var opts := []
				# the Order's word is enough; anyone else needs the trails to point at
				if Guild.member("sun") or trails().size() >= LampData.NEEDED:
					opts.append({"label": T(LampData.SERGEANT_VOUCH if Guild.member("sun") else LampData.SERGEANT_PROOF), "fn": func():
						judge("free")
						then.call(id, LampData.SERGEANT_FREED, bye)})
				return Quests._say(n, T(LampData.SERGEANT_HELD), opts + bye)
			if d.state == "done" and not d.told:
				return Quests._say(n, T(LampData.SERGEANT_STAMP).format({"nit": T(LampData.SERGEANT_NIT.get(d.nit, ""))}).replace("  ", " "), [{"label": T(LampData.SERGEANT_BYE), "fn": func():
					d.told = true
					Save.save()
					close.call()}])
		"innkeep":
			if d.state == "done" and not Karma.hostile(LampData.ZONE):
				var rested: bool = Save.d.played - float(d.slept) < KarmaData.DAY
				if rested: return Quests._say(n, _pick([LampData.BERTA_UP] + LampData.AFTER_LINES.innkeep), bye)
				return Quests._say(n, T(LampData.BERTA_BED), [{"label": T(LampData.BERTA_SLEEP), "fn": func():
					sleep()
					close.call()}] + bye)
		LampData.ASH:
			if not d.out: return Quests._say(n, T(LampData.ASH_BEFORE), [{"label": T(LampData.ASH_DOWN), "fn": func(): then.call(id, LampData.ASH_HINT, bye)}] + bye)
			return Quests._say(n, T(LampData.ASH_AFTER), bye)
	if night() and LampData.NIGHT_LINES.has(id): return Quests._say(n, _pick(LampData.NIGHT_LINES[id]), bye)
	if d.state == "done" and not Karma.hostile(LampData.ZONE) and LampData.AFTER_LINES.has(id) and Run.rand() < .6: return Quests._say(n, _pick(LampData.AFTER_LINES[id]), bye)
	return {}


static func sleep() -> void:
	_d().slept = Save.d.played
	Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + LampData.BED_REST)
	Run.P.hp = Run.P.max
	Run.P.mana = Run.P.max_mana
	Run.fade = 1.8
	Run.toast(T(LampData.SLEPT).format({"m": roundi(Save.d.rested / 60)}), Color("#ffe9a8"))
	Save.save()


# ---------------------------------------------------------------- what comes up through the grate

static func foe_level(big := false) -> int: return Rules.zone_levels("rise")[1] + (1 if big else 0)


static func _wake() -> void:
	if fighting() or _d().out: return
	# nobody spoke for the boy: he is taken in while you are here
	if _d().nit == "asked": judge("held")
	w.fight = {"wave": 0, "all": [], "wait": 1.6, "to_come": LampData.WAVES[0], "away": 0.0, "gulp": false}
	Sound.play("grille", grate())
	Run.toast(T(LampData.RISE), Color("#c98cff"))


static func _rise(type: String) -> void:
	var a := Run.rand() * TAU
	var e := Enemy.make(type, grate() + Vector2.from_angle(a) * (30 if type == "sip" else 8), foe_level(type == "gulp"), "boss" if type == "gulp" else "normal")
	e.def = e.def.duplicate(true)
	e.fade = 0.0
	e.cd = 1.4
	e.aggro = true
	_soak(e, w.get("el", _d().trails.values()[-1] if not _d().trails.is_empty() else "water"))
	w.world.add_creature(e)
	w.fight.all.append(e)
	Sound.play("hit_water", grate())
	Run.ring(grate().x, grate().y, e.r * 2.4, tint(e.drank), .4)


## They take the element of the light they drank.
static func _soak(e: Enemy, el: String) -> void:
	e.drank = el
	for a in e.def.attacks: a.el = el


static func is_sip(e: Body) -> bool: return e is Enemy and e.def.get("sip", false)
static func takes(e: Enemy) -> float: return LampData.DRINKING if e.drinking >= 0 else LampData.GULP_SHUT if e.def.id == "gulp" else 1.0


static func _lit_yard() -> Array: return w.lit.keys().filter(func(i): return of_yard(i))


## A frame of one of them, when a light draws it (true); otherwise it hunts you like any creature (Creatures.update).
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if Cellar.on(zone): return Cellar.mind(e, dt, zone)
	e.aggro = true
	e.fade = minf(1, e.fade + dt * 1.6)
	e.drinking = -1
	if e.fade < 1: return true
	# they don't pile up into one puddle
	for o in w.fight.get("all", []):
		if o == e or not is_instance_valid(o): continue
		var gap: Vector2 = e.position - o.position
		var room: float = e.r + o.r + 6
		if gap.length() < room: e.move_and_collide((gap.normalized() if gap.length() > .5 else Vector2.from_angle(float(e.get_instance_id() % 63) * .1)) * (room - gap.length()) * minf(1, dt * 7))
	var best := -1
	for i in _lit_yard(): if best < 0 or e.position.distance_to(w.at[i]) < e.position.distance_to(w.at[best]): best = i
	if best < 0: return false
	var to: Vector2 = w.at[best] - e.position
	var f := Combat.speed_factor(e, true)
	# (once at it, they keep drinking though the others jostle)
	if to.length() > e.r + (24 if e.def.id == "gulp" else 46):
		e.move(dt, Creatures.steer(e, to.normalized(), zone) * e.sp * LampData.HURRY * f, zone)
	else:
		e.move(dt, Vector2.ZERO, zone)
		if e.stun <= 0 and e.frozen <= 0:
			e.drinking = best
			if e.def.id == "sip": Bestiary._fact(e, "light")
			w.lit[best].left -= LampData.FUEL[e.def.id] * dt
	return true


static func _stop_fight() -> void:
	for e in w.fight.get("all", []):
		if is_instance_valid(e) and e.hp > 0:
			e.no_death = true
			e.hp = 0
	Run.TE = Run.TE.filter(func(t): return not t.get("sip", false))
	w.fight = {}


static func _update_fight(dt: float) -> void:
	var F: Dictionary = w.fight
	F.all = F.all.filter(func(e): return is_instance_valid(e) and e.hp > 0)
	F.away = 0.0 if in_yard(Run.P.position) else F.away + dt
	if F.away > LampData.AWAY:
		_stop_fight()
		Run.toast(T(LampData.BACK_DOWN), Color("#b9b3dc"))
		return
	F.wait -= dt
	if F.to_come > 0:
		if F.wait <= 0:
			F.wait = .7
			F.to_come -= 1
			_rise("sip")
		return
	if F.all.size() > (1 if F.wave < LampData.WAVES.size() - 1 else 0): return
	if F.gulp:
		_won()
		return
	F.wave += 1
	F.wait = 1.8
	if F.wave < LampData.WAVES.size(): F.to_come = LampData.WAVES[F.wave]
	else:
		F.gulp = true
		Run.shake = .5
		Sound.play("grille", grate())
		Run.toast(T(LampData.GULP_UP), Color("#c98cff"))
		_rise("gulp")


static func _won() -> void:
	_stop_fight()
	_d().out = true
	Run.toast(T(LampData.WON), Color("#ffe9a8"))
	Save.save()


# ---------------------------------------------------------------- every frame

static func update(dt: float) -> void:
	if w.is_empty() or not on(Run.zone): return
	var P := Run.P
	w.wave += 700 * dt
	for i in w.cold.keys():
		w.cold[i] -= dt
		if w.cold[i] <= 0: w.cold.erase(i)
	for i in w.lit.keys():
		var l: Dictionary = w.lit[i]
		l.t += dt
		if of_yard(i) and fighting(): l.left -= LampData.FUEL.alone * dt
		elif l.t > LampData.BURN: l.left = 0.0
		if l.left > 0: continue
		var el: String = l.el
		_drain(i)
		for e in w.fight.get("all", []):
			if not is_instance_valid(e) or e.drinking != i: continue
			_soak(e, el)
			Bestiary._fact(e, "burst" if e.def.id == "gulp" else "colour")
			if e.def.id == "gulp":
				var b: Array = LampData.BELCH
				Run.TE.append({"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": b[0], "w": 0.0, "t": b[1], "total": b[1], "el": el, "form": "nova", "dmg": e.dmg * b[2], "sip": true, "who": "gulp"})
	for r in w.runs:
		if r.done: continue
		r.d += LampData.PACE[r.el] * dt
		if r.d >= r.far:
			r.d = r.far
			r.done = true
			_run_done(r.i)
	if not night(): return
	for i in w.aim: w.aim[i].position = w.at[i] if _takes(i) else Vector2(-9000, -9000)
	# the guard and the boy go once you have answered and gone your way
	if not w.spots.is_empty():
		var off: float = P.position.distance_to(w.spots.tguard_n)
		if _d().nit == "asked" and off > 1500: judge("held")
		elif _d().nit != "asked":
			w.came += dt
			if off > 700 or w.came > 9.0:
				w.spots = {}
				_put("urchin")
				Run.people.tguard_n.at = Vector2(Quests._npc("tguard_n").x, Quests._npc("tguard_n").y)
	if fighting(): _update_fight(dt)
	elif state() == "night" and not _d().out and in_yard(P.position):
		if not w.said.has("hum"):
			w.said.hum = true
			Run.toast(T(LampData.HUM), Color("#c98cff"))
		if P.position.distance_to(grate()) < LampData.WAKES * LampData.T and P.hp > 0: _wake()
	if fighting() and not _lit_yard().is_empty() and w.fight.all.any(func(e): return is_instance_valid(e) and e.drinking >= 0) and not w.said.has("taught"):
		w.said.taught = true
		Run.toast(T(LampData.TAUGHT), Color("#ffe9a8"))


## Fallen in the court: you wake at the inn, still the same night (GameWorld.respawn).
static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != LampData.ZONE or not night(): return {}
	var door: Dictionary = Settle.town_house(zone_id, "inn").doors[0]
	var at := Vector2(door.x, door.y) + Vector2(0, 1.4 * LampData.T).rotated(deg_to_rad(door.rot))
	return {"zone": zone_id, "x": at.x, "y": at.y, "say": LampData.WAKE_INN}


# ---------------------------------------------------------------- drawing

## What the marks on the ground depend on: they are drawn again only while a light runs, or when there is one more.
static func look() -> int: return -1 if w.get("runs", []).any(func(r): return not r.done) else hash([state(), w.is_empty(), w.runs.size() if not w.is_empty() else 0, _d().trails.size()])


var _seen := 0


func _process(_dt: float) -> void:
	var now_ := look()
	if now_ == -1 or now_ != _seen: queue_redraw()
	_seen = now_


## The points of a trail, one every 12 px, but for those under a roof: [distance, point].
static func path(i: int) -> Array:
	if not w.seen.has(i):
		var out := []
		var a: Vector2 = w.at[i]
		var way := a.direction_to(grate())
		var shut := Settle.shut_boxes(Run.zone.map, 6)
		var d := 10.0
		while d < trail_length(i):
			var p := a + way * d
			if not Settle.in_house(Run.zone.id, p) and not Settle.in_boxes(shut, p): out.append([d, p])
			d += 12
		w.seen[i] = out
	return w.seen[i]


## [lamp, element, how far it has run, seconds since] for every trail on the ground tonight.
static func shown() -> Array:
	if state() != "night": return []
	var out := []
	var run := {}
	for r in w.runs: run[r.i] = r
	for k in _d().trails:
		var i := int(k)
		if of_yard(i): continue
		out.append([i, _d().trails[k], run[i].d if run.has(i) else trail_length(i), run.has(i) and not run[i].done])
	return out


## What each element leaves on the stones as its light runs under them.
func _draw() -> void:
	if w.is_empty() or get_parent() != Run.zone: return
	for t in shown():
		var c := tint(t[1])
		var side: Vector2 = w.at[t[0]].direction_to(grate()).orthogonal()
		for q in path(t[0]):
			if q[0] > t[2]: break
			var h := Effects.hh(q[0] * .37 + t[0])
			var fresh: float = clampf(1 - (t[2] - q[0]) / 170.0, 0, 1) if t[3] else 0.0
			var p: Vector2 = q[1] + side * (h - .5) * 16
			match t[1]:
				"earth", "steel":
					# slabs that rise one after another, and settle a little crooked
					if int(q[0] / 12) % 3 == 0:
						draw_set_transform(q[1] - Vector2(0, 7 * fresh), side.angle() + (h - .5) * .5)
						draw_rect(Rect2(-13, -9, 26, 18), Color(0, 0, 0, .35 + .3 * fresh))
						draw_rect(Rect2(-12, -10, 24, 17), Color("#8d8a86") if t[1] == "earth" else Color("#aab4c0"))
						draw_rect(Rect2(-12, -10, 24, 17), Color(0, 0, 0, .5), false, 1.5)
						draw_set_transform(Vector2.ZERO)
				"plant":
					draw_circle(p, 4 + 4 * h, Color("#4f8a3a", .85))
					if h > .6: draw_circle(p + Vector2(3, -2), 2.4, Color("#a6d86a"))
				"frost":
					draw_circle(p, 6 + 5 * h, Color("#dff4ff", .5))
					for k in 3: draw_line(p - Vector2.from_angle(k * PI / 3 + h) * 6, p + Vector2.from_angle(k * PI / 3 + h) * 6, Color(1, 1, 1, .8), 1.2, true)
				"sand": draw_circle(p, 5 + 6 * h, Color("#dcc68c", .55))
				"water":
					draw_circle(p, 5 + 7 * h, Color("#3f7fb0", .55))
					draw_circle(p - Vector2(1, 2), 2 + 2 * h, Color("#cfeaff", .5))
				"fire": draw_circle(p, 4 + 4 * h, Color("#1c1310", .5))
				_: draw_circle(p, 3 + 2 * h, Color(c, .22))


## The lamps' flames and halos, the light running, and the hum of the grate: light, so it adds to what is under it.
class Glow extends Node2D:
	static var _halo: GradientTexture2D
	var _trails: TrailGlow

	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		_trails = TrailGlow.new()
		_trails.material = m
		add_child(_trails)

	## A soft round light, one picture tinted and sized.
	static func halo(ci: CanvasItem, p: Vector2, r: float, c: Color) -> void:
		if _halo == null:
			_halo = GradientTexture2D.new()
			_halo.width = 64
			_halo.height = 64
			_halo.fill = GradientTexture2D.FILL_RADIAL
			_halo.fill_from = Vector2(.5, .5)
			_halo.fill_to = Vector2(1, .5)
			_halo.gradient = Gradient.new()
			_halo.gradient.set_color(0, Color.WHITE)
			_halo.gradient.set_color(1, Color(1, 1, 1, 0))
		ci.draw_texture_rect(_halo, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		var w := Lamps.w
		if w.is_empty() or get_parent() != Run.zone or Run.P == null: return
		var dark := Lamps.night()
		var eye := Run.P.position
		for i in w.at.size():
			var p: Vector2 = w.at[i]
			var b := Lamps.burns(i)
			if b == "" or p.distance_to(eye) > 900: continue
			# (the warm ones the picture already shows alight need nothing by day)
			if b == "warm" and not w.off[i] and not dark: continue
			var c := Lamps.tint(b)
			var k: float = w.lit[i].left if w.lit.has(i) else 1.0
			var f := (.85 + .15 * sin(Run.time * 9 + i * 2.1)) * (.35 + .65 * k)
			halo(self, p + Vector2(0, 5), (50 if dark else 33) * f, Color(c, .5))
			draw_circle(p + Vector2(0, 5), 6.5 * f, Color(c, .9))
			draw_circle(p + Vector2(0, 5), 3.2 * f, Color(1, 1, 1, .8))
		if not dark: return
		if Lamps.state() == "night" and not Lamps._d().out: halo(self, Lamps.grate(), 76 + 10 * sin(Run.time * 2.2), Color("#a060e0", .25))


## The trails' own light, breathing slowly.
class TrailGlow extends Node2D:
	var _seen := 0

	func _process(_dt: float) -> void:
		var now_ := Lamps.look()
		if now_ == -1 or now_ != _seen: queue_redraw()
		_seen = now_
		modulate.a = 1.0 if now_ == -1 else .9 + .22 * sin(Run.time * 1.6)

	func _draw() -> void:
		if Lamps.w.is_empty() or not Lamps.night(): return
		for t in Lamps.shown():
			var c := Lamps.tint(t[1])
			var still := .12
			for q in Lamps.path(t[0]):
				if q[0] > t[2]: break
				# brightest at its head; what is left is faint, and fainter the further it got
				var fresh: float = clampf(1 - (t[2] - q[0]) / 150.0, 0, 1) if t[3] else 0.0
				var a: float = still * (1.25 - .75 * q[0] / Lamps.trail_length(t[0])) + .5 * fresh
				Glow.halo(self, q[1], 17 + 11 * fresh, Color(c, minf(1, a * 1.7)))
				if fresh > .2 and t[1] in ["fire", "wind", "steam"]:
					var u := fmod(Run.time * 1.6 + q[0] * .13, 1.0)
					draw_circle(q[1] + Vector2(6 * sin(q[0]), -34 * u), 4 + 8 * u, Color(c, .3 * (1 - u) * fresh))
				if t[1] == "lightning" and fresh > .1: draw_line(q[1], q[1] + Vector2.from_angle(Effects.hh(q[0] + floorf(Run.time * 20)) * TAU) * 18, Color(c, fresh), 2, true)


## What the night leaves of the colours: the picture is multiplied by the light that reaches it.
class Dark extends ColorRect:
	const MAX := 48
	const SHADER := "shader_type canvas_item;
render_mode blend_mul, unshaded;
uniform vec3 at[48]; uniform vec3 tint[48]; uniform int count = 0; uniform vec2 box; uniform vec3 night;
void fragment() {
	vec2 p = UV * box; vec3 l = night;
	for (int i = 0; i < count; i++) {
		float k = 1. - clamp(distance(p, at[i].xy) / at[i].z, 0., 1.);
		l += tint[i] * k * k * (3. - 2. * k);
	}
	COLOR = vec4(min(l, vec3(1.)), 1.);
}"

	func _ready() -> void:
		size = (get_parent() as Zone).size
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SHADER
		m.set_shader_parameter("box", size)
		m.set_shader_parameter("night", Vector3(LampData.NIGHT.r, LampData.NIGHT.g, LampData.NIGHT.b))
		material = m
		visible = false

	## [point, reach, colour, strength]
	func lights() -> Array:
		var eye := Run.P.position
		var out := [[eye, LampData.YOURS[0], Color("#e8e6ff"), LampData.YOURS[1]]]
		for l in Hearth.lights(): out.append([l[0], l[2], Color("#ffd9a0") if l[3] > 0 else Color("#e6f0ff"), absf(l[3])])
		for i in Lamps.w.at.size():
			var b := Lamps.burns(i)
			if b != "": out.append([Lamps.w.at[i], LampData.LAMP_REACH, Lamps.tint(b), .95 * (Lamps.w.lit[i].left * .6 + .4 if Lamps.w.lit.has(i) else 1.0)])
		for q in LampData.WINDOWS: out.append([Lamps.sq(q), 190.0, LampData.WARM, .5])
		for t in Lamps.shown():
			if t[3]: out.append([Lamps.w.at[t[0]] + Lamps.w.at[t[0]].direction_to(Lamps.grate()) * t[2], 130.0, Lamps.tint(t[1]), .8])
		for e in Lamps.w.fight.get("all", []):
			if is_instance_valid(e) and e.hp > 0: out.append([e.position, e.r * 5.0, Lamps.tint(e.drank), .55])
		for p in Run.PR: if p.el != "": out.append([Vector2(p.x, p.y), 110.0, Lamps.tint(p.el), .6])
		if Lamps.state() == "night" and not Lamps._d().out: out.append([Lamps.grate(), 210.0, Color("#9a5ae0"), .55])
		return out.filter(func(l): return l[0].distance_to(eye) < 780 + l[1]).slice(0, MAX)

	func _process(_dt: float) -> void:
		visible = get_parent() == Run.zone and not Lamps.w.is_empty() and Run.P != null and Lamps.night()
		if not visible: return
		var at := PackedVector3Array()
		var col := PackedVector3Array()
		for l in lights():
			at.append(Vector3(l[0].x, l[0].y, l[1]))
			col.append(Vector3(l[2].r, l[2].g, l[2].b) * l[3])
		material.set_shader_parameter("count", at.size())
		material.set_shader_parameter("at", at)
		material.set_shader_parameter("tint", col)


class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Run.quiet or Run.talk_to != "lamps:grate": return
		Look.wtext(self, Look.BODY, 13, tr(LampData.GRATE_LOOK).format({"key": Controls.prompt("interact")}), Lamps.grate() + Vector2(0, 48), Color("#ffd76a"))


## A sip (Enemy._draw): a dark puddle with a mouth, coloured by what it drank; while it drinks, its tongue on the lamp.
static func draw_sip(e: Enemy) -> void:
	var c := tint(e.drank)
	var s: float = e.r * (.25 + .75 * e.fade)
	var seed := fposmod(float(e.get_instance_id() % 997), 50.0)
	var t := Run.time * (6.0 if e.drinking >= 0 else 3.0) + seed
	var blob := func(k: float, wob: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for q in 26:
			var a := q * TAU / 26
			pts.append(Vector2.from_angle(a) * s * k * (1 + wob * (.6 * sin(a * 3 + t) + .4 * sin(a * 5 - t * 1.3))))
		return pts
	if e.drinking >= 0 and (Cellar.on(Run.zone) or w.lit.has(e.drinking)):
		var to: Vector2 = (Cellar.mouth(e.drinking, e) if Cellar.on(Run.zone) else w.at[e.drinking] + Vector2(0, 5)) - e.position
		var line := PackedVector2Array()
		for q in 9: line.append(to * q / 8.0 + to.orthogonal().normalized() * 4 * sin(q * 1.4 - Run.time * 14) * sin(PI * q / 8.0))
		e.draw_polyline(line, Color(c, .9), 5 if e.r < 20 else 10, true)
	e.draw_colored_polygon(blob.call(1.3, .16), Color(c, .22))
	e.draw_colored_polygon(blob.call(1.08, .14), Color("#17101f") if e.frozen <= 0 else Color("#8fb8d0"))
	e.draw_colored_polygon(blob.call(.8, .12), c.darkened(.55))
	# the mouth, open wide when it drinks or is about to strike
	var open: float = .5 if e.drinking >= 0 else .28 + .2 * clampf(1 - e.cd, 0, 1)
	e.draw_circle(Vector2.ZERO, s * open * 1.25, Color(c, .95))
	e.draw_circle(Vector2.ZERO, s * open, Color("#0b0710"))
	for q in 3:
		var u := fposmod(t * .13 + q / 3.0, 1.0)
		e.draw_circle(Vector2.from_angle(q * 2.3 + seed) * s * (.95 - .5 * u), s * .09 * (1 - u), Color(c.lightened(.4), .9))

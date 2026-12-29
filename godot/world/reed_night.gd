class_name ReedNight
## "The night in the reeds", the marsh's second quest (v0.124, docs/zona-marisma-misiones.md; places and numbers in ReedData, words in
## ReedWords, who says what in ReedTalk, how it looks in ReedArt; the reeds themselves, and their fire, in Reeds). The outlaws of the
## reed bed keep people tied up for a barge that comes with the high water. You go in at night; what becomes of those people, of the
## camp and of the reeds is yours. The evening after, the village hangs its lanterns on the causeway, and another stretch of it goes.
##
## Save.d.reeds: state "" (not yet), "night", "tell", "done"; end "quiet", "fight", "lost", "fire"; few: their camp was already broken;
## marl: he was in there; gil, marl_is "safe", "gone", "burnt"; burnt: the reeds; boxes: you saw what is in them; flash: you saw the
## three flashes; fell: the second stretch; plate: the ice under somebody; drowned: who; lowen "", "seen", "told".

## What is going on: {world, zone, mode "" / "night" / "eve", t, ...}.
static var w := {}
static var _full = null
## The evening is a single go: it is asked for, and the marsh is entered again.
static var _eve := false

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * ReedData.T
static func _d() -> Dictionary:
	var d = Save.d.get("reeds")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.reeds = {}
	Save.d.reeds.merge({"state": "", "end": "", "few": false, "marl": false, "gil": "", "marl_is": "", "burnt": false, "boxes": false, "flash": false, "fell": false, "plate": false, "drowned": [], "killed": 0, "lowen": ""})
	_full = Save.d.reeds
	return Save.d.reeds
static func state() -> String: return _d().state if Save.d.get("reeds") is Dictionary else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func night() -> bool: return state() == "night"
static func mode() -> String: return w.mode if on() else ""
## The marsh is only what the quest puts in it (nothing else lives there tonight).
static func taken(zone_id: String) -> bool: return zone_id == ReedData.ZONE and (night() or _eve)
static func burnt(zone_id: String) -> bool: return zone_id == ReedData.ZONE and Save.d.get("reeds") is Dictionary and Save.d.reeds.get("burnt", false)
static func lost(id: String) -> bool: return Save.d.get("reeds") is Dictionary and Save.d.reeds.get("drowned", []).has(id) or Surge.drowned(id) or Beacon.fallen(id)
static func due() -> bool: return state() == "" and Sinking.state() == "done"
static func seen() -> bool: return mode() == "night" and Bandits.alarmed(ReedData.CAMP)


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	Bandits.quiet(ReedData.CAMP)
	Reeds.lay(zone, burnt(zone.id))
	if zone.id != ReedData.ZONE:
		_eve = false
		return
	w = {"world": world, "zone": zone, "mode": "night" if night() else "eve" if _eve else "", "t": 0.0, "who": [], "barge": {}, "water": [], "fall": 0.0, "was": Vector2.INF, "step": 0.0, "bark": 5.0, "talk": 7.0, "i": 0}
	_eve = false
	if state() == "tell" and w.mode == "" and Save.d.quests.has(ReedData.QUEST): Save.d.quests[ReedData.QUEST].state = "ready"
	var g: Array = zone.map.quest.second
	w.second = [float(g[0]), float(g[1])]
	if w.mode == "night": _night()
	elif w.mode == "eve": _evening()
	ReedArt.lay(zone)


static func _night() -> void:
	var d := _d()
	d.killed = 0
	Run.people.wystan.at = sq(ReedData.WYSTAN)
	Sight.night = true
	Sight.lamps = lamps
	Guild.rope_clear()
	Night.faint = glimmers
	Night.lay(w.zone)
	Tide.set_high(false)
	Tide.w.boats[0].p = sq(ReedData.BOAT)
	Tide.w.boats[0].ang = deg_to_rad(ReedData.BOAT[2])
	var lv := int(Rules.zone_levels(ReedData.ZONE)[0]) + 2
	for q in ReedData.WATCH: if not d.few or q.get("four", false): _put(q, lv, d.few)
	for id in ["gil", "marl"] if d.marl else ["gil"]:
		var at: Array = ReedData.TIED[id]
		var m := Mates.add(w.world, Mate.make(id, sq(at), Mate.pic(id, ""), lv))
		m.look = deg_to_rad(at[2])
		m.mind = "work"
		m.busy = true
		m.bait = 1.6
		m.prized = true
		if id == "gil": m.limp = ReedData.LIMP
		w.who.append({"id": id, "m": m, "st": "tied", "lead": null, "hot": 0.0})


static func _put(q: Dictionary, lv: int, nervous := false) -> Enemy:
	var e := Enemy.make(q.kind, sq(q.at), lv, "elite" if q.kind == "chief" else "normal")
	e.camp = ReedData.CAMP
	e.role = q.id
	Sight.give(e, deg_to_rad(q.face), q.sweep * (ReedData.NERVES if nervous else 1.0), {"stays": q.get("stays", false), "route": q.get("route", []).map(func(p): return sq(p)), "far": ReedData.DAZZLED if q.get("sit", false) else 1.0})
	if q.get("lamp", false): e.wits.lamp = SightData.LANTERN
	if q.get("sit", false): e.pose = "sit"
	return w.world.add_creature(e)


static func by(id: String) -> Dictionary:
	for k in w.get("who", []): if k.id == id: return k
	return {}
static func still(st: String) -> Array: return w.get("who", []).filter(func(k): return k.st == st)
static func standing(e) -> bool: return e != null and is_instance_valid(e) and e.hp > 0 and e.yielded == ""


# ---------------------------------------------------------------- the light

static func lamps() -> Array:
	var out := []
	if not on(): return out
	if w.mode == "eve":
		for s in ReedData.LANTERNS:
			var p := lantern(s)
			out.append([p, 250.0, .85 + .05 * sin(Run.time * 6 + s), null, "#ffbf6a"])
		return out
	if not Reeds.burnt: out.append([sq(ReedData.FIRE), ReedData.FIRE_LIGHT[0] * (1.25 if seen() else 1.0), ReedData.FIRE_LIGHT[1] * (1 + .05 * sin(Run.time * 9) + .04 * sin(Run.time * 23)), null, ReedData.FIRE_LIGHT[2]])
	if not w.barge.is_empty(): out.append([w.barge.p + Vector2.from_angle(w.barge.ang) * 40, ReedData.BARGE_LIGHT[0], ReedData.BARGE_LIGHT[1], null, ReedData.BARGE_LIGHT[2]])
	out.append_array(Reeds.lights())
	return out


## What is too little to be seen by: Wystan's lamp under his coat.
static func glimmers() -> Array: return [[sq(ReedData.WYSTAN) + Vector2(14, 8), 170.0, .42, null, "#ffc98a"]] if mode() == "night" else []
static func lantern(s: float) -> Vector2: return Sinking.point(s * ReedData.T) + Sinking.along(s * ReedData.T).orthogonal() * (46.0 if int(s) % 2 == 0 else -46.0)


# ---------------------------------------------------------------- what they see and hear

## (Sight.mind asks) How much of whoever is with you this one sees.
static func others(e: Enemy) -> float:
	if mode() != "night" or e.camp != ReedData.CAMP: return 0.0
	var best := 0.0
	for k in still("loose"):
		if Reeds.covers(k.m.position) and e.position.distance_to(k.m.position) > SightData.TOUCH: continue
		best = maxf(best, Sight.sees(e, k.m.position) * ReedData.THEM)
	return best


## A spell that lands on dry reeds (Sight.noise).
static func lands(p: Vector2, el: String) -> void:
	if mode() != "night" or not ReedData.LIGHTS.has(el) or not Reeds.can_burn(p): return
	Reeds.light(p)
	Run.toast(T(ReedWords.CAUGHT), Color("#ff9a4a"))
	Sound.play("hit_fire", p, 3, .6)
	w.burn = 0.0


## Reeds you run through, and water you wade in, tell on you (Sight.update has the rest of your steps).
static func _steps() -> void:
	var P := Run.P
	if w.was == Vector2.INF or P.position.distance_to(w.was) > 60: w.was = P.position
	var by_: float = P.position.distance_to(w.was)
	w.was = P.position
	var wades := Tide.wades(w.zone, P.position) and not Tide.aboard()
	var shakes: bool = P.running and Reeds.near(P.position, ReedData.HIDE).size() > 0 and not Tide.aboard()
	if shakes: Reeds.shake(P.position)
	if not wades and not shakes and not (Tide.aboard() and P.running): return
	w.step += by_
	if w.step < 90: return
	w.step = 0.0
	Sight.call_over(P.position, ReedData.SHAKE if shakes else ReedData.WADING * (1.5 if P.running else 1.0))
	if wades: Sound.play("hit_water", P.position, -16, 1.3)


# ---------------------------------------------------------------- the outlaws

## What the night changes in their minds (Bandits.update asks first). True when that is all for this frame.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	if e.camp != ReedData.CAMP or mode() != "night": return false
	if not e.yielded in ["", "asking"]:
		_burns(e, dt)
		return false
	if _burns(e, dt): return true
	# the reeds are on fire: whoever can, runs for the water
	if not Reeds.fire.is_empty() and Reeds.fire.t > 3.0 and e.yielded == "":
		if not e.has_meta("runs"):
			e.set_meta("runs", true)
			if randf() < .5: Sight.speak(e, ReedWords.FIRE)
			_drops(e)
		e.aggro = false
		e.pose = ""
		var to := sq([51.0, 121.5]) if e.position.x > 38 * ReedData.T else sq([28.0, 127.0])
		var go: Vector2 = to - e.position
		if go.length() < 60 or Reeds.fire.t > 34:
			e.fade -= dt
			if e.fade <= 0:
				e.no_death = true
				e.hp = 0
		e.rotation_face = lerp_angle(e.rotation_face, go.angle(), minf(1, dt * 8))
		e.move(dt, Creatures.steer(e, go.normalized(), zone) * e.sp * 1.7, zone)
		return true
	if e.has_meta("takes") and e.yielded == "":
		_takes(e, dt, zone)
		return true
	return false


## In the flames: it is over soon for whoever is tied up in them. True while it holds them.
static func _burns(e: Enemy, dt: float) -> bool:
	if not Reeds.burning(e.position) or Reeds.near(e.position, 50).is_empty(): return false
	e.hp -= e.max * .3 * dt
	if e.hp <= 0 and e.yielded == "tied":
		e.no_death = true
		_d().killed += 1
	return false


## Someone takes the prisoners to the water, one or the two of them, and waits there with them for the barge.
static func _takes(e: Enemy, dt: float, zone: Zone) -> void:
	e.aggro = false
	e.pose = ""
	if not seen() and not Bandits.is_friend(e):
		# (they have eyes, whatever they are doing)
		e.wits.sure = clampf(e.wits.sure + (maxf(Sight.sees(e, Run.P.position, Sight.you_lit()), others(e)) if Run.P.hp > 0 else 0.0) * dt - .05 * dt, 0, 1)
		if e.wits.sure >= 1: _alarm(e)
	var mine: Array = w.who.filter(func(k): return k.st == "led" and k.lead == e)
	var tied: Array = still("tied").filter(func(k): return k.lead == null or not standing(k.lead) or k.lead == e)
	var to: Vector2
	var slow := 1.15
	if mine.size() < 1 and not tied.is_empty() or mine.size() == 1 and not tied.is_empty() and w.who.size() > 1 and e.position.distance_to(tied[0].m.position) < 150:
		tied.sort_custom(func(a, b): return a.m.position.distance_squared_to(e.position) < b.m.position.distance_squared_to(e.position))
		var k: Dictionary = tied[0]
		k.lead = e
		to = k.m.position
		if e.position.distance_to(to) < 40:
			k.st = "led"
			Sound.play("latch", e.position, -4, .7)
	elif not mine.is_empty():
		to = sq(ReedData.LANDING) + Vector2(0, 26 if e.role == "hand1" else 0)
		slow = .62
		if e.position.distance_to(to) < 30:
			e.rotation_face = lerp_angle(e.rotation_face, 0, minf(1, dt * 6))
			e.move(dt, Vector2.ZERO, zone)
			if not w.barge.is_empty() and w.barge.st == "moored":
				for k in mine: _aboard(k)
			return
	elif e.role.begins_with("hand"):
		# (nobody left to fetch: whoever came for them wants to know why)
		if missing() and not seen() and e.position.distance_to(sq(ReedData.TIED.gil)) < 130:
			e.say(T(ReedWords.MISSING))
			_alarm(e)
		if seen() and still("led").is_empty():
			e.remove_meta("takes")
			e.aggro = true
			return
		to = sq(ReedData.LANDING) if not missing() or w.barge.get("t2", 0.0) > ReedData.WAITS else sq(ReedData.TIED.gil)
		if to == sq(ReedData.LANDING) and e.position.distance_to(to) < 34: return e.move(dt, Vector2.ZERO, zone)
	else:
		e.remove_meta("takes")
		e.aggro = true
		return
	var go := to - e.position
	e.rotation_face = lerp_angle(e.rotation_face, go.angle(), minf(1, dt * 7))
	e.move(dt, Creatures.steer(e, go.normalized(), zone) * e.sp * slow, zone)


## Somebody has gone who wasn't given to you.
static func missing() -> bool: return w.who.any(func(k): return k.st in ["loose", "safe"] and k.id != w.get("given", ""))


static func _alarm(e: Enemy) -> void:
	if Bandits.alarmed(ReedData.CAMP): return
	for o in Run.E: if o.camp == ReedData.CAMP: o.provoked = true
	Bandits.alarm(ReedData.CAMP)
	e.say(T(ReedWords.ALARM[randi() % ReedWords.ALARM.size()]))


## Whoever they had by the arm stays where they are, still tied.
static func _drops(e: Enemy) -> void:
	for k in w.who:
		if k.lead != e: continue
		k.lead = null
		if k.st == "led": k.st = "tied"


## The alarm is up: one of them goes for the prisoners instead of for you, and the barge is called in.
static func _raised(dt: float) -> void:
	if not w.has("up"):
		w.up = 0.0
		Sound.play("heart", Run.P.position, 2, .7)
		w.t = maxf(w.t, ReedData.TURNS)
	w.up += dt
	if w.up < 1.2 or still("tied").is_empty() or not Reeds.fire.is_empty(): return
	if Run.E.any(func(e): return standing(e) and e.has_meta("takes")): return
	if w.get("took", 0) >= 2: return      # (after two of them have tried, nobody else leaves the fight for it)
	var best: Enemy = null
	var bd := INF
	for e in Run.E:
		if e.camp != ReedData.CAMP or not standing(e) or e.role == "chief" or Bandits.is_friend(e): continue
		var far: float = e.position.distance_to(still("tied")[0].m.position)
		if far < bd:
			bd = far
			best = e
	if best == null: return
	w.took = w.get("took", 0) + 1
	best.set_meta("takes", true)
	best.say(T(ReedWords.TAKES))


## One of them is out of it (Bandits.camp_check).
static func out(e: Enemy) -> void:
	if mode() != "night": return
	_drops(e)
	if e.yielded == "" and e.hp <= 0: _d().killed += 1


# ---------------------------------------------------------------- the barge

static func _barge(dt: float) -> void:
	var b: Dictionary = w.barge
	if b.is_empty():
		if w.t < ReedData.TURNS + 9: return
		if w.has("sailed"): return
		w.barge = {"st": "in", "i": 1, "p": sq(ReedData.BARGE_WAY[0]), "ang": PI, "v": ReedData.BARGE_SPEED, "t2": 0.0, "load": []}
		Run.toast(T(ReedWords.COMES), Color("#ffd98a"))
		return
	match b.st:
		"in", "out":
			var to := sq(ReedData.BARGE_WAY[b.i])
			var go: Vector2 = to - b.p
			b.ang = lerp_angle(b.ang, go.angle(), minf(1, dt * 1.6))
			b.p += go.limit_length(b.v * dt)
			if fmod(Run.time, 1.5) < dt: Sound.play("hit_water", b.p, -14, .8)
			if go.length() > 6: return
			b.i += 1 if b.st == "in" else -1
			if b.st == "in" and b.i >= ReedData.BARGE_WAY.size():
				b.st = "moored"
				b.t2 = 0.0
				_moored()
			elif b.st == "out" and b.i < 0:
				w.barge = {}
				w.sailed = true
		"moored":
			b.t2 += dt
			var busy: bool = Run.E.any(func(e): return standing(e) and e.has_meta("takes") and not still("tied").is_empty()) or not still("led").is_empty()
			var fire: bool = not Reeds.fire.is_empty()
			if (not b.load.is_empty() and not busy) or b.t2 > ReedData.WAITS and not busy or fire and b.t2 > 3: _leaves()


## Two get off, for those who are waiting (or to see what the shouting is about).
static func _moored() -> void:
	Sound.play("creak", w.barge.p, 0, .7)
	if not seen():
		var lv := int(Rules.zone_levels(ReedData.ZONE)[0]) + 2
		for i in 2:
			var e := _put({"id": "hand%d" % i, "kind": ReedData.HANDS[i], "at": [ReedData.LANDING[0], ReedData.LANDING[1] + i * .6], "face": 180.0, "sweep": .4, "lamp": i == 0}, lv)
			e.set_meta("takes", true)
			if i == 0: e.say(T(ReedWords.HANDS if still("tied").size() != 1 else ReedWords.HANDS_ONE))


static func _aboard(k: Dictionary) -> void:
	k.st = "aboard"
	w.barge.load.append(k.id)
	Mates.drop(k.m)
	Sound.play("creak", w.barge.p, -2, .9)


static func _leaves() -> void:
	var b: Dictionary = w.barge
	b.st = "out"
	b.i = ReedData.BARGE_WAY.size() - 2
	for e in Run.E:
		if e.camp == ReedData.CAMP and e.role.begins_with("hand") and standing(e) and not e.aggro:
			e.no_death = true
			e.hp = 0
	for id in b.load:
		by(id).st = "gone"
		Run.toast(T(ReedWords.TAKEN_BARGE).format({"name": T(Quests._npc(id).name)}), Color("#c97060"))
	if not b.load.is_empty(): w.flash = -6.0


# ---------------------------------------------------------------- those who were tied

static func _captives(dt: float) -> void:
	var P := Run.P
	var home := sq(ReedData.WYSTAN)
	for k in w.who:
		if not k.st in ["tied", "led", "loose", "safe"] or not is_instance_valid(k.m): continue
		var m: Mate = k.m
		m.hp = maxf(m.hp, 1)
		if k.lead != null and not standing(k.lead):
			k.lead = null
			if k.st == "led": k.st = "tied"
		match k.st:
			"tied":
				m.mind = "work"
				m.busy = true
				m.fear = 1.0
				if not Reeds.fire.is_empty() and not Reeds.burnt:
					# the fire gets to them, or the smoke of it
					if range(8).any(func(i): return Reeds.burning(m.position + Vector2.from_angle(i * TAU / 8) * 84)) or k.hot > 0: k.hot += dt
					if k.hot > ReedData.TIED_LAST: _burnt(k)
			"led":
				m.mind = "work"
				m.busy = true
				m.fear = 0.0
				var to: Vector2 = k.lead.position - Vector2.from_angle(k.lead.rotation_face + (.7 if k.id == "gil" else -.7)) * 34
				var go := to - m.position
				if go.length() > 6:
					m.position += go.limit_length(130 * dt)
					m.walked += minf(go.length(), 130 * dt)
					m.look = lerp_angle(m.look, go.angle(), minf(1, dt * 7))
			"loose":
				if Tide.aboard():
					if k.get("in", false) or m.position.distance_to(P.position) < ReedData.ABOARD and Tide.w.boats[Tide.w.on].v.length() < 70:
						k.in = true
						m.mind = "work"
						m.busy = true
						m.fear = 0.0
						var b: Dictionary = Tide.w.boats[Tide.w.on]
						m.position = b.p + Vector2.from_angle(b.ang) * (34 if k.id == "gil" else -34)
						m.look = b.ang
				elif k.get("in", false):
					k.in = false
					m.position = P.position + Vector2(-20, 10 if k.id == "gil" else -10)
					m.home = m.position
				if not k.get("in", false):
					m.busy = false
					if m.mind in ["work", "stay"]: m.mind = "follow"
					if Reeds.burning(m.position): m.hurt_at = Run.time
				if m.position.distance_to(home) < ReedData.HOME and not k.get("in", false):
					k.st = "safe"
					m.mind = "go"
					m.sp = MateData.WALK
					m.to = [home + Vector2(-34 if k.id == "gil" else 30, 34)]
					m.home = m.to[0]
					Run.toast(T(ReedWords.SAFE).format({"name": T(Quests._npc(k.id).name)}), Color("#9fe0b0"))
			"safe": m.fear = 0.0
	if w.has("knot"):
		var k := by(w.knot.id)
		w.knot.t += dt
		if k.st != "tied" or P.position.distance_to(w.knot.p) > 16: w.erase("knot")
		elif w.knot.t >= ReedData.KNOT:
			w.erase("knot")
			untie(k.id)
		elif fmod(w.knot.t, .6) < dt: Sound.play("creak", P.position, -14, 1.7)
	# you hear them before you see them
	w.bark -= dt
	var near: Array = still("tied").filter(func(k): return k.m.position.distance_to(P.position) < 620 and k.m.position.distance_to(P.position) > 70)
	if w.bark <= 0 and not near.is_empty() and not seen():
		w.bark = randf_range(10, 15)
		var k: Dictionary = near[randi() % near.size()]
		var lines: Array = ReedWords.G_HEAR if k.id == "gil" else ReedWords.M_HEAR
		k.m.say(lines[w.i % lines.size()], true)
		w.i += 1


static func _burnt(k: Dictionary) -> void:
	k.st = "burnt"
	Mates.drop(k.m)
	Run.toast(T(ReedWords.BURNT).format({"name": T(Quests._npc(k.id).name)}), Color("#c97060"))
	Sound.play("heart", Run.P.position, 4, .5)


static func untie(id: String) -> void:
	var k := by(id)
	if k.is_empty() or k.st != "tied": return
	k.st = "loose"
	k.lead = null
	k.m.mind = "follow"
	k.m.busy = false
	k.m.fear = 0.0
	k.m.say(ReedWords.G_FREE if id == "gil" else ReedWords.M_FREE, true)
	Sound.play("latch", k.m.position, 0, 1.2)
	People.add(id, "reeds_free")
	# (friends or not, whoever is watching you do it won't have it)
	if Bandits.friendly(ReedData.ZONE) and w.get("given", "") != id and not seen():
		for e in Run.E:
			if e.camp == ReedData.CAMP and standing(e) and Sight.sees(e, k.m.position) > 0:
				_alarm(e)
				return


## The chief lets you have one.
static func give(id: String) -> void:
	w.given = id
	untie(id)
	for k in still("tied"): Run.after(3.4, func(): if mode() == "night" and k.st == "tied": k.m.say(ReedWords.L_LEFT, true))


## Two by the fire, when nothing is up.
static func _chatter(dt: float) -> void:
	w.talk -= dt
	if w.talk > 0 or seen() or not Reeds.fire.is_empty(): return
	w.talk = 1.0
	if sq(ReedData.FIRE).distance_to(Run.P.position) > 640: return
	var two: Array = Run.E.filter(func(e): return e.camp == ReedData.CAMP and Sight.aware(e) and e.wits.mood == "calm" and e.pose == "sit")
	if two.size() < 2: return
	var said: Array = ReedWords.CHATTER[w.i % (3 if _d().marl else 2)]
	w.i += 1
	w.talk = randf_range(9, 14)
	two[0].say(T(said[0]))
	Run.after(2.8, func(): if mode() == "night" and is_instance_valid(two[1]) and Sight.aware(two[1]): two[1].say(T(said[1])))


# ---------------------------------------------------------------- how the night goes on

## You wait for the dark with Wystan.
static func dusk() -> void:
	var d := _d()
	d.few = Bandits.broken(ReedData.ZONE)
	d.marl = not Sinking._d().marl
	d.state = "night"
	Commission.start(ReedData.QUEST)
	People.add("wystan", "reeds")
	_enter(sq(ReedData.YOU))


static func _enter(at: Vector2, title := "") -> void:
	var world: GameWorld = w.world if not w.is_empty() else Run.zone.get_parent()
	world.enter_zone(ReedData.ZONE, at)
	Run.fade = 2.2
	Run.banner = {"name": T(title), "sub": "", "t": 3.0} if title != "" else {"name": "", "sub": "", "t": 0.0}


## Nobody is left to get out, one way or the other.
static func settled() -> bool: return mode() == "night" and w.who.all(func(k): return k.st in ["safe", "gone", "burnt"])
static func chased() -> bool: return Run.E.any(func(e): return e.camp == ReedData.CAMP and standing(e) and e.aggro and e.position.distance_to(Run.P.position) < 520)


## The night is behind you: whoever you leave there goes in the barge.
static func dawn() -> void:
	var d := _d()
	var got := {}
	for k in w.who: got[k.id] = "safe" if k.st == "safe" or k.st == "loose" and k.m.position.distance_to(Run.P.position) < 260 else "burnt" if k.st == "burnt" else "gone"
	d.gil = got.gil
	d.marl_is = got.get("marl", "")
	d.burnt = Reeds.burnt or not Reeds.fire.is_empty()
	var gone: int = got.values().count("gone")
	var dealt: bool = w.has("given") and got.size() == 1 and not seen()
	d.end = "fire" if d.burnt else "lost" if gone > 0 else "fight" if seen() else "deal" if dealt else "quiet"
	if w.has("given"): Karma.word(ReedData.ZONE, "bad", ReedData.EVEN, BanditData.FACTION)
	d.state = "tell"
	if d.marl_is == "safe": Sinking._d().marl = true
	Karma.word(ReedData.ZONE, "good", ReedData.WORD[d.end])
	if got.values().has("burnt"): Karma.shift(-14)
	if w.has("given") and gone > 0: Karma.shift(-3)
	if not d.end in ["lost", "deal"] or d.few:
		var camps: Dictionary = Save.d.get("camps", {})
		camps[ReedData.ZONE] = Save.d.played
		Save.d.camps = camps
		Guild.on_camp_broken(ReedData.CAMP)
	Guild.rope_clear()
	for id in got: People.add(id, "reeds_" + got[id])
	People.add("sanna", "reeds_" + ("burnt" if got.values().has("burnt") else d.end))
	Save.d.quests[ReedData.QUEST].state = "ready"
	Save.save()
	_enter(Vector2(93.4, 67.6) * ReedData.T, ReedWords.DAWN)


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != ReedData.ZONE or mode() == "": return {}
	if mode() == "eve":
		_eve = true
		return {"zone": ReedData.ZONE, "x": Sinking.point(ReedData.WALK_YOU * ReedData.T).x, "y": Sinking.point(ReedData.WALK_YOU * ReedData.T).y, "say": ReedWords.BACK}
	return {"zone": ReedData.ZONE, "x": ReedData.YOU[0] * ReedData.T, "y": ReedData.YOU[1] * ReedData.T, "say": ReedWords.BACK}


## A way you can't take now, and why ("" if you can).
static func holds(_ex: Dictionary) -> String: return ReedWords.NOT_NOW if mode() != "" else ""


# ---------------------------------------------------------------- the lanterns

static func evening() -> void:
	_eve = true
	_enter(Sinking.point(ReedData.WALK_YOU * ReedData.T))


static func _evening() -> void:
	Sight.night = true
	Sight.lamps = lamps
	Night.lay(w.zone)
	Save.d.quests[ReedData.QUEST].state = "active"
	Tide.phase = TideData.TIDE.low + TideData.TIDE.rise
	for id in ReedData.STANDS: Run.people[id].at = sq(ReedData.STANDS[id])
	var d := _d()
	for id in ReedData.WALK:
		if id in ["marl", "perkin"] and not Sinking._d()[id] or id == "gil" and d.gil != "safe": continue
		var p := Sinking.point(ReedData.WALK[id] * ReedData.T) + Vector2(sin(ReedData.WALK[id] * 9), cos(ReedData.WALK[id] * 7)) * 18
		var m := Mates.add(w.world, Mate.make(id, p, Mate.pic(id, ""), 3))
		m.look = Sinking.along(ReedData.WALK[id] * ReedData.T).angle() + (PI if int(ReedData.WALK[id] * 10) % 2 else 0.0)
	w.ph = "walk"


static func _eve_goes(dt: float) -> void:
	var was: float = w.t - dt
	var at := func(t: float) -> bool: return was < t and w.t >= t
	Tide.phase = TideData.TIDE.low + TideData.TIDE.rise + 1
	match w.ph:
		"walk":
			for q in ReedWords.EVE: if at.call(q[0]) and Mates.by(q[1]) != null: Mates.by(q[1]).say(q[2], true)
			if at.call(9.2) or at.call(10.4):
				Sound.play("creak", Sinking.point(53 * ReedData.T), 3, .5)
				Run.shake = maxf(Run.shake, .08)
			if at.call(9.6) and Mates.by("tilde") != null: Mates.by("tilde").say(ReedWords.CREAK, true)
			if w.t >= 11.4: _falls()
		"water": _water(dt)
		"after":
			w.after += dt
			if w.after > 3.2 and not w.has("said"):
				w.said = true
				Run.talk_now = {"npc": "wystan", "at": Run.time}


static func _falls() -> void:
	w.ph = "water"
	w.fall = .01
	_d().fell = true
	var c := Sinking.point((w.second[0] + w.second[1]) / 2)
	# (you are not on it: whoever is, is on one side or the other)
	var s := Sinking.where_on(Run.P.position)
	if s > w.second[0] - 20 and s < w.second[1] + 20 and Run.P.position.distance_to(Sinking.point(s)) < 70: Run.P.position = Sinking.point(w.second[0] - 34)
	Tide.w.safe = Sinking.point(w.second[0] - 60)
	Heights._flow_from = Vector2i(-1, -1)
	Sound.play("groan", c, 4, .7)
	Sound.play("hit_water", c, 5, .5)
	Run.shake = maxf(Run.shake, .5)
	for i in 5: Run.ring(c.x + randf_range(-80, 80), c.y + randf_range(-70, 70), 60 + i * 22, Color("#cfe8ee"), .8)
	var ids: Array = ["nessa", "perkin" if Mates.by("perkin") != null else "gil", "tilde"].filter(func(id): return Mates.by(id) != null)
	for i in ids.size():
		var q: Array = ReedData.WATER[i if ids.size() == 3 or i == 0 else 2]
		var m := Mates.by(ids[i])
		m.mind = "work"
		m.busy = true
		m.position = sq(q[0])
		w.water.append({"id": ids[i], "m": m, "to": sq(q[1]), "left": q[2], "all": q[2], "st": "in", "cry": .4 + i * 1.3, "plate": 0.0})
	# whoever was beyond the hole is on the other side of it
	for id in ["gil", "marl"]:
		var m := Mates.by(id)
		if m == null or ids.has(id): continue
		m.position = Sinking.point(w.second[1] + 70 + (40 if id == "gil" else 0))
		m.home = m.position


static func _water(dt: float) -> void:
	for k in w.water:
		if k.st != "in": continue
		var m: Mate = k.m
		m.hp = m.max
		m.fear = 0.0
		m.still_as = "water" if k.plate < .5 else "cower"
		if k.plate <= 0: m.position = m.position.move_toward(k.to, 17 * dt)
		else: k.plate = minf(1, k.plate + dt * 2)
		k.left -= dt
		k.cry -= dt
		if k.cry <= 0:
			k.cry = randf_range(4, 6)
			m.say(ReedWords.CRIES[randi() % ReedWords.CRIES.size()], true)
		if k.left > 0: continue
		if not w.has("held"):
			# once: whoever it is, under there, does what she can
			w.held = true
			_d().plate = true
			k.plate = .01
			k.left = ReedData.HELD
			k.all = ReedData.HELD
			Sound.play("hit_frost", m.position, 0, .8)
			Run.toast(T(ReedWords.PLATE).format({"name": T(Quests._npc(k.id).name)}), Color("#bfe4ff"))
			continue
		k.st = "gone"
		k.p = m.position
		_d().drowned.append(k.id)
		People.add(k.id, "reeds_drowned")
		Run.toast(T(ReedWords.DROWNED).format({"name": T(Quests._npc(k.id).name)}), Color("#c97060"))
		Sound.play("hit_water", m.position, -2, .6)
		Mates.drop(m)
	if w.water.any(func(k): return k.st == "in"): return
	w.ph = "after"
	w.after = 0.0


static func _pull(id: String) -> void:
	for k in w.water:
		if k.id != id or k.st != "in": continue
		k.st = "out"
		var m: Mate = k.m
		m.still_as = ""
		m.busy = false
		m.mind = "stay"
		m.position = Run.P.position + (m.position - Run.P.position).limit_length(30).rotated(PI * .8)
		if Tide.deep(w.zone, m.position): m.position = Run.P.position
		m.home = m.position
		m.say(ReedWords.OUT[w.water.find(k)], true)
		Sound.play("hit_water", m.position, 0, 1.1)
		Run.ring(m.x, m.y, 44, Color("#cfe8ee"), .5)
		People.add(id, "reeds_hand")


## It is over, and kept.
static func finish() -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[ReedData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != ReedData.QUEST)
	Rules.gain_char_xp(ReedData.XP)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": ReedData.XP}), Color("#ffd76a"))
	Save.save()
	_enter(Vector2(93.4, 67.6) * ReedData.T, ReedWords.DAWN)


## What the tide asks: is the second stretch gone here. The day after there are planks across it.
static func hole(p: Vector2) -> bool:
	if not on() or not _d().fell: return false
	if p.distance_squared_to(Sinking.point((w.second[0] + w.second[1]) / 2)) > 40000: return false
	var s := Sinking.where_on(p)
	if s <= w.second[0] or s >= w.second[1] or Sinking.point(s).distance_to(p) > 60: return false
	return not (mode() != "eve" and Sinking.point(s).distance_to(p) < 34)


# ---------------------------------------------------------------- each frame

static func now() -> String:
	var S: Dictionary = ReedWords.STEPS
	if state() == "tell": return S.water if mode() == "eve" and w.ph == "water" else S.walk if mode() == "eve" else S.tell
	if mode() != "night": return S.night
	if settled(): return S.over
	if not Reeds.fire.is_empty(): return S.fire
	if not still("led").is_empty(): return S.barge if not seen() else S.seen
	if not still("loose").is_empty() and still("tied").is_empty(): return S.with
	return S.seen if seen() and not still("tied").is_empty() else S.barge if not w.barge.is_empty() and not still("tied").is_empty() else S.night


static func update(dt: float) -> void:
	Reeds.update(dt)
	if not on() or w.mode == "": return
	var was: float = w.t
	w.t += dt
	if w.mode == "eve":
		if w.fall > 0: w.fall += dt
		return _eve_goes(dt)
	for k in w.who: if is_instance_valid(k.m): k.m.still_as = {"tied": "tied", "led": "held"}.get(k.st, "")
	var tides: Dictionary = TideData.TIDE
	if was < ReedData.TURNS - ReedData.WARNS and w.t >= ReedData.TURNS - ReedData.WARNS and not still("tied").is_empty(): Run.toast(T(ReedWords.SOON), Color("#bfe4ff"))
	Tide.phase = clampf(Tide.phase, 0, 1) if w.t < ReedData.TURNS else minf(maxf(Tide.phase, tides.low), tides.low + tides.rise + 1)
	_steps()
	_barge(dt)
	_captives(dt)
	_chatter(dt)
	if seen(): _raised(dt)
	if w.has("burn"):
		w.burn += dt
		if Reeds.burning(Run.P.position) and not Reeds.near(Run.P.position, 50).is_empty() and Run.P.iframes <= 0 and not Tide.aboard():
			Run.P.hp -= Run.P.max * ReedData.HURTS * dt
			Run.P.st.fire = maxf(Run.P.st.fire, .4)
	elif not Hearth.camp.is_empty(): lands(Hearth.camp.p, "fire")
	if w.has("flash"):
		var f: float = w.flash
		w.flash += dt
		if f < 0 and w.flash >= 0:
			_d().flash = true
			Run.toast(T(ReedWords.FLASHES), Color("#fff0c0"))



static func near(p: Vector2) -> String:
	if not on(): return ""
	match w.mode:
		"night":
			for k in still("tied"): if k.m.position.distance_to(p) < 58: return "reeds:untie:" + k.id
			if not seen() and Bandits.friendly(ReedData.ZONE):
				for e in Run.E: if e.camp == ReedData.CAMP and e.role == "chief" and standing(e) and e.position.distance_to(p) < 62: return "reeds:chief"
			if not _d().boxes and p.distance_to(sq(ReedData.BOXES)) < 62: return "reeds:boxes"
		"eve":
			var best := ""
			var bd := ReedData.HAND
			for k in w.water:
				if k.st == "in" and k.m.position.distance_to(p) < bd:
					bd = k.m.position.distance_to(p)
					best = "reeds:hand:" + k.id
			return best
		"": if p.distance_to(sq(ReedData.HEAP)) < 74: return "reeds:heap"
	return ""


static func use(what: String) -> void:
	var a := what.split(":")
	match a[1]:
		"untie": if w.get("knot", {}).get("id", "") != a[2]: w.knot = {"id": a[2], "t": 0.0, "p": Run.P.position}
		"hand": _pull(a[2])
		"boxes":
			_d().boxes = true
			Sound.play("chest", sq(ReedData.BOXES))
			Run.toast(T(ReedWords.BOXES), Color("#e8dcc0"))
		"heap":
			var d := _d()
			if d.lowen == "":
				d.lowen = "seen"
				Sound.play("hit_plant", sq(ReedData.HEAP), 0, .8)
				People.add("wystan", "lowen_seen")
				Run.toast(T(ReedWords.BOAT), Color("#e8dcc0"))
				Save.save()
			else: Run.toast(T(ReedWords.BOAT_AGAIN), Color("#e8dcc0"))


## Who is here as a body of its own, who stands elsewhere, and who isn't here.
static func mate(id: String) -> Mate: return Mates.by(id) if mode() != "" else null
static func home(id: String) -> Variant:
	if id == "wystan" and mode() == "night": return sq(ReedData.WYSTAN)
	return sq(ReedData.STANDS[id]) if mode() == "eve" and ReedData.STANDS.has(id) else null
static func absent(id: String, zone: Zone) -> bool:
	if zone == null or zone.id != ReedData.ZONE: return false
	if lost(id): return true
	if mode() == "night": return id != "wystan"
	if mode() == "eve": return not ReedData.STANDS.has(id)
	if id == "nessa": return state() != "done"
	return id == "gil" and not (state() in ["tell", "done"] and _d().gil == "safe")


## From the test panel: before you go; by the boat; the barge about to come; seen; the reeds alight; the evening; and each of its ends.
static func rehearse(world: GameWorld, what: String) -> void:
	var with_marl: bool = what != "one"
	Save.d.marsh = {}
	Sinking._d().merge({"state": "done", "salt": "men" if with_marl else "ship", "marl": not with_marl, "last": "yellow" if with_marl else "pale", "sunk": true}, true)
	Save.d.quests[SinkingData.QUEST] = {"state": "done", "n": 0}
	Save.d.quests.erase(ReedData.QUEST)
	Save.d.reeds = {}
	_full = null
	if Save.d.get("camps") is Dictionary: Save.d.camps.erase(ReedData.ZONE)
	var d := _d()
	if what == "door": return world.enter_zone(ReedData.ZONE, Vector2(93.4, 67.6) * ReedData.T)
	d.state = "night"
	d.marl = with_marl
	Save.d.quests[ReedData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [ReedData.QUEST]
	if what in ["quiet", "lost", "fire", "eve"]:
		var how: String = "quiet" if what == "eve" else what
		d.merge({"state": "tell", "end": how, "gil": {"lost": "gone", "fire": "burnt"}.get(how, "safe"), "marl_is": {"lost": "gone", "fire": "burnt"}.get(how, "safe"), "burnt": how == "fire"}, true)
		Sinking._d().marl = d.marl_is == "safe"
		Save.d.quests[ReedData.QUEST].state = "ready"
		if what == "eve":
			_eve = true
			return world.enter_zone(ReedData.ZONE, Vector2(95.4, 71.8) * ReedData.T)
		d.state = "done"
		d.fell = true
		Save.d.quests[ReedData.QUEST].state = "done"
		return world.enter_zone(ReedData.ZONE, Vector2(93.4, 67.6) * ReedData.T if what != "fire" else sq([39, 118]))
	if what == "lowen":
		d.state = ""
		return world.enter_zone(ReedData.ZONE, sq([17.4, 113.6]))
	world.enter_zone(ReedData.ZONE, sq({"seen": [47.4, 112.4]}.get(what, ReedData.YOU)))
	if what == "barge": w.t = ReedData.TURNS - 3
	if what == "seen": Bandits.alarm(ReedData.CAMP)
	if what == "alight": lands(sq([34.0, 105.0]), "fire")

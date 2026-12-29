class_name Seek
extends Node2D
## Three people somebody is looking for (v0.179, docs/aventureros-encargos-nuevos.md; SeekData, SeekWords; who says what is SeekTalk).
## agda: at night, on an old jetty in the grass, she waits for boats that haven't come in for forty years. Wait with her and she comes home on your arm;
## tell her there is no lake and she runs off into the dark. fitch: in a barrel, with hiccups, while the two he owes money to wait for the coach.
## osgood: across the water or down in a crack, after a plant; he gets out by whatever you conjure there, and each time it is somewhere else.
##
## In the paper's own memory (Adventurers.mine): spot; agda: led, off (the day she went home by herself); fitch: found, met, plan "" / "led" / "hide",
## how "given" / "hid" / "paid"; osgood: out. In Save.d.adventurers: fitch, how his last one ended, and fitch_day.

static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SeekData.T48
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func clear() -> void: w = {}
static func has(id: String) -> bool: return on() and w.has(id) and Adventurers.active(id)
static func times(id: String) -> int: return int(Adventurers._d().done.get(id, [0, 0])[0])
static func spot(id: String) -> Dictionary: return Adventurers.where(id)
static func _mine(id: String) -> Dictionary: return Adventurers._d().mine.get(id, {})


## Is there anything of this here? (The jetty is always in Hollowmere's grass, and the two may be at the guild's door.)
static func wants(zone_id: String) -> bool: return zone_id == SeekData.HUB or zone_id == "capgate" and inside()
## Fitch is still in the hall, and the two of them outside, for the rest of that day.
static func inside() -> bool: return Adventurers._of("fitch", "") == "given" and int(Adventurers._of("fitch_day", -9)) == Adventurers.today()
static func can(id: String) -> bool: return id != "fitch" or Adventurers._of("fitch", "") != "paid"


## Where it is this time: one place after another, but never on a rock you have already laid a way to for good.
static func next_spot(id: String) -> int:
	var n := times(id)
	if id == "osgood":
		var s: Dictionary = SeekData.OSGOOD[n % SeekData.OSGOOD.size()]
		if s.site != "" and Save.d.get("cross", {}).get(s.site, {}).get("list", []).any(func(x): return float(x.until) <= 0): n += 1
	return n
## A crossing that is only there while he is on the other side (Crossing.lay).
static func laid(site: String) -> bool: return Adventurers.active("osgood") and spot("osgood").site == site


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone, ids: Array) -> void:
	w = {}
	if ids.is_empty() and not wants(zone.id): return
	w = {"world": world, "zone": zone, "t": 0.0, "off": []}
	if zone.id == "capgate" and inside():
		w.pair = []
		for i in 2: w.pair.append(_man("collector%d" % (i + 1), sq(SeekData.DOOR[i])))
		w.door = true
	for id in ids:
		match id:
			"agda": _lay_agda()
			"fitch": _lay_fitch()
			"osgood": _lay_osgood()
	var v := Seek.new()
	v.name = "Seek"
	v.z_index = 1
	zone.add_child(v)


func _ready() -> void:
	var over := Node2D.new()      # (the lamps over the meadow, whoever is in a barrel, the light of what you conjure)
	over.z_index = 8
	over.z_as_relative = false
	over.draw.connect(func(): SeekArt.over(over))
	over.name = "Over"
	add_child(over)


func _process(_dt: float) -> void:
	if not on(): return
	queue_redraw()
	get_node("Over").queue_redraw()


func _draw() -> void: if on(): SeekArt.draw(self)


static func _man(id: String, at: Vector2, free := true) -> Mate:
	var m := Mate.make(id, Adventurers._free(at, 14) if free else at, load("res://assets/people/town/%s.png" % id))
	m.look = PI / 2
	m.prized = true
	return Mates.add(w.world, m)


## Off they go, and are gone.
static func _leaves(m: Mate, to: Vector2, after := 0.0) -> void:
	m.mind = "go"
	m.to = [to]
	m.home = to
	w.off.append({"m": m, "t": after + 2.2})


static func _lay_agda() -> void:
	w.agda = {"st": "", "at": 0, "sit": 0.0, "said": 0, "frights": 0, "m": null, "walk": 3.0}
	_mine("agda").erase("led")


static func _lay_fitch() -> void:
	var s := spot("fitch")
	var m := _mine("fitch")
	if m.get("plan", "") == "led": m.plan = ""      # (you went off without him: he is back in his barrel)
	w.fitch = {"m": null, "hic": 2.0, "jolt": 0.0, "in": times("fitch") % 3, "barrels": s.barrels.map(func(q): return Adventurers._free(sq(q), 22)), "knocked": [], "said": 0, "call": 4.0}
	for p in w.fitch.barrels: Quarry._solid(w.zone, p, 0, Vector2(38, 38))
	w.pair = []
	for i in 2: w.pair.append(_man("collector%d" % (i + 1), sq(s.two) + Vector2(46 * i, 14 * i)))


static func _lay_osgood() -> void:
	var s := spot("osgood")
	w.osgood = {"st": "stuck", "call": 1.5, "m": null, "up": {}, "told": false, "way": {}}
	if s.site != "": w.osgood.m = _man("osgood", sq(s.at))


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	for o in w.off:
		o.t -= dt
		if o.t < 1: o.m.alpha = clampf(o.t, 0, 1)
		if o.t <= 0: Mates.drop(o.m)
	w.off = w.off.filter(func(o): return o.t > 0)
	if w.has("agda"): _agda(dt)
	if w.has("fitch"): _fitch(dt)
	if w.has("osgood"): _osgood(dt)


# ---------------------------------------------------------------- Agda

static func _wait_at(i: int) -> Vector2: return sq(SeekData.WAITS[i])

static func _agda(dt: float) -> void:
	var a: Dictionary = w.agda
	var W := SeekWords
	var D := SeekData
	if not Adventurers.active("agda"): return
	if a.m == null:
		if not Daytime.dark_out() or int(_mine("agda").get("off", -1)) == Daytime.day(): return
		a.m = _man("agda", _wait_at(0), false)
		a.m.look = PI
		a.m.limp = D.SLOW
		a.st = "waits"
		a.at = 0
		a.frights = 0
		return
	var m: Mate = a.m
	var P := Run.P.position
	var d := P.distance_to(m.position)
	if not Daytime.dark_out() and a.st != "home":
		if d < 600: m.say(W.A_DAWN, true)
		return _agda_off()
	match a.st:
		"flees": if m.mind == "stay":
			a.st = "waits"
			m.limp = D.SLOW
			m.look = PI
		"waits": m.look = lerp_angle(m.look, PI, minf(1, dt * 2)) if d > 120 else m.look
		"sits":
			if d > D.BESIDE + 70:
				m.say(W.A_ALONE, true)
				a.st = "waits"
				return
			m.look = lerp_angle(m.look, PI, minf(1, dt * 4))      # (she looks where they come from)
			a.sit += dt
			if a.said < D.SAYS.size() and a.sit >= D.SAYS[a.said]:
				var n := times("agda") % 3
				m.say(W.A_RAIN if n == 1 and a.said == 0 and Skies.flown() else W.A_WAITS[n][a.said], true)
				a.said += 1
			if a.sit >= D.SITS:
				a.st = "home"
				m.mind = "follow"
				m.say(W.A_BACK[times("agda") % 3], true)
				_mine("agda").led = true
				a.walk = 8.0
				Save.save()
		"home":
			a.walk -= dt
			if a.walk <= 0 and d < 260:
				a.walk = 13.0
				m.say(W.A_WALK[int(w.t / 5) % 3], true)
			if m.position.distance_to(sq(D.HOME)) < D.AT_DOOR:
				m.say(W.A_DOOR[times("agda") % 3], true)
				m.limp = D.SLOW
				_leaves(m, sq(D.HOME), 1.6)
				a.st = "in"
				_mine("agda").erase("led")
				Adventurers._back("agda", W.A_IN)


## She goes home by herself, and it won't be tonight.
static func _agda_off() -> void:
	_mine("agda").off = Daytime.day()
	_mine("agda").erase("led")
	w.agda.m.limp = 1.0
	_leaves(w.agda.m, sq(SeekData.HOME), 3.0)
	w.agda.m = null
	w.agda.st = ""
	Save.save()


static func wait_with() -> void:
	w.agda.merge({"st": "sits", "sit": 0.0, "said": 0}, true)


## "There's no lake": the second time she wants to go home, and not with you.
static func scare() -> void:
	var a: Dictionary = w.agda
	a.frights += 1
	Karma.shift(-SeekData.FRIGHT)
	if a.frights >= SeekData.WAITS.size():
		a.m.say(SeekWords.A_ENOUGH, true)
		return _agda_off()
	a.m.say(SeekWords.A_SCARED[(a.frights - 1) % 2], true)
	a.at += 1
	a.st = "flees"
	a.m.limp = 1.5
	a.m.mind = "go"
	a.m.to = [_wait_at(a.at)]
	a.m.home = _wait_at(a.at)
	Run.toast(T(SeekWords.A_GONE), Color("#a8b8d8"))


## How the lamps on the meadow are now, 0 to 1 along their way; under 0 there are none.
static func lamps() -> float:
	if not has("agda") or w.agda.st != "sits": return -1.0
	return clampf(remap(w.agda.sit, SeekData.LIT[0], SeekData.LIT[1], 0, 1), -.1, 1)


# ---------------------------------------------------------------- Fitch

static func barrel() -> Vector2: return w.fitch.barrels[w.fitch["in"]]

static func _fitch(dt: float) -> void:
	var f: Dictionary = w.fitch
	var W := SeekWords
	var P := Run.P.position
	f.jolt = maxf(0, f.jolt - dt * 3)
	if not Adventurers.active("fitch"): return
	var m := _mine("fitch")
	f.hic -= dt
	if f.hic <= 0:
		f.hic = randf_range(SeekData.HIC[0], SeekData.HIC[1])
		var at: Vector2 = barrel() if f.m == null else f.m.position
		if P.distance_to(at) < SeekData.HEARD:
			f.jolt = 1.0
			Run.txt(at.x, at.y - 34, T(W.HIC), Color("#f4e0a8"), true, 1.1)
			Sound.play("latch", at, -12, 1.7)
	if m.get("plan", "") != "led" or f.m == null: return
	var him: Mate = f.m
	# the two of them come along behind, and don't touch him while he is with you
	for i in 2:
		var c: Mate = w.pair[i]
		var to := him.position + him.position.direction_to(c.position) * (120.0 + 34 * i)
		c.mind = "go" if c.position.distance_to(him.position) > 170 + 34 * i else "stay"
		c.home = c.position
		c.to = [to]
	f.call -= dt
	if f.call <= 0:
		f.call = 5.5
		if f.said < 3 and w.pair[0].position.distance_to(him.position) < 420: w.pair[f.said % 2].say(W.T_LED[f.said], true)
		else: him.say(W.F_LED[f.said % 3], true)
		f.said += 1
	if him.position.distance_to(sq(spot("fitch").to)) < SeekData.COACH:
		him.say(W.F_COACH, true)
		w.pair[0].say(W.T_COACH, true)
		_fitch_end("given", W.F_IN)
		for x in [him] + w.pair: _leaves(x, sq(spot("fitch").to), 1.2)


static func _fitch_end(how: String, said: String) -> void:
	_mine("fitch").how = how
	_mine("fitch").erase("plan")
	Adventurers._d().fitch = how
	Adventurers._d().fitch_day = Adventurers.today()
	if SeekData.KARMA.has(how): Karma.shift(SeekData.KARMA[how])
	Adventurers._back("fitch", said)


## Out of his barrel, by its side.
static func _climbs_out() -> Mate:
	if w.fitch.m == null:
		w.fitch.m = _man("fitch", barrel() + Vector2(0, 44))
		Sound.play("latch", barrel(), -4, .8)
	return w.fitch.m


static func lead_fitch() -> void:
	_mine("fitch").plan = "led"
	_climbs_out().mind = "follow"
	Save.save()


## Sent off down the road, or paid: they go, and he comes out.
static func two_go(how: String) -> void:
	var away := sq(spot("fitch").to)
	for c in w.pair: _leaves(c, away + (away - barrel()).normalized() * 260, 1.5)
	w.fitch.jolt = 1.0
	var him := _climbs_out()
	him.say(SeekWords.F_FREE if how == "hid" else SeekWords.F_PAID, true)
	_fitch_end(how, SeekWords.F_OUT if how == "hid" else SeekWords.F_CLEAR)
	w.off.append({"m": him, "t": 9.0})


# ---------------------------------------------------------------- Osgood

static func _osgood(dt: float) -> void:
	var o: Dictionary = w.osgood
	if not Adventurers.active("osgood"): return
	var W := SeekWords
	var s := spot("osgood")
	var P := Run.P.position
	var at: Vector2 = o.m.position if o.m != null else sq(s.at)
	o.call -= dt
	if o.st == "stuck" and o.call <= 0 and o.up.is_empty() and P.distance_to(at) < SeekData.CALLS[0] and P.distance_to(at) > 120:
		o.call = SeekData.CALLS[1]
		var line: String = W.O_CALLS[randi() % W.O_CALLS.size()]
		if o.m != null: o.m.say(line, true)
		else: Run.call_out(T(W.WHO.osgood.name), T(line), at, Color(W.WHO.osgood.c))
	if s.site == "": return _climbs(dt)
	var c := Crossing.by(s.site)
	if c == null: return
	if o.st == "stuck":
		var best := {}
		for x in c.list:
			if x.going or not Crossing.open_to_walk(x): continue
			if best.is_empty() or x.p.distance_to(at) < best.p.distance_to(at): best = x
		if best.is_empty() or P.distance_to(at) > 900: return
		if best.until > 0 and best.until - Save.d.played < SeekData.SPARE:
			if not o.told: o.m.say(W.O_NOT, true)
			o.told = true
			return
		var n: Vector2 = best.n if (at - best.p).dot(best.n) > 0 else -best.n
		o.way = best
		o.st = "comes"
		o.m.say(W.O_ACROSS if (P - best.p).dot(n) > 0 else W.O_COMES, true)
		o.m.mind = "go"
		o.m.sp = 165.0
		o.m.to = [best.p + n * (c.reach() + 12), best.p - n * (c.reach() + 46)]
		o.m.home = o.m.to[1]
	elif o.st == "comes":
		if o.m.mind == "stay":
			o.st = "out"
			_mine("osgood").out = true
			return
		# (it went under with him on it: soaked, and back where he was)
		if not c.list.has(o.way) and at.distance_to(c.nearest(at)) < c.site.w / 2:
			o.m.position = Adventurers._free(sq(s.at), 14)
			o.m.st.water = 3.0
			o.m.mind = "stay"
			o.m.home = o.m.position
			o.st = "stuck"
			o.told = false


## Down in the crack: whatever you make brings him up on your side.
static func _climbs(dt: float) -> void:
	var o: Dictionary = w.osgood
	if o.up.is_empty() or o.m != null: return
	o.up.t += dt
	if o.up.t < SeekData.FORMS + SeekData.CLIMBS: return
	o.m = _man("osgood", o.up.to)
	o.st = "out"
	_mine("osgood").out = true


static func rim(p: Vector2) -> Vector2:
	var a := sq(spot("osgood").rims[0])
	var b := sq(spot("osgood").rims[1])
	return a if p.distance_to(a) < p.distance_to(b) else b


static func answers(_el: String, verb: String) -> Dictionary:
	if verb != "create" or not has("osgood") or w.osgood.st != "stuck" or not w.osgood.up.is_empty() or spot("osgood").site != "": return {}
	var at := sq(spot("osgood").at)
	return {"p": at, "name": SeekWords.HERE} if Run.P.position.distance_to(at) < SeekData.REACH else {}


static func conjure(el: String, verb: String) -> void:
	if answers(el, verb).is_empty(): return
	var note := "seek:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	var at := sq(spot("osgood").at)
	var does: bool = SeekData.UP.has(el)
	Run.txt(at.x, at.y + 84, T(SeekWords.LINES[el] if does else SeekWords.NO), MagicData.ELEMENTS[el].c if does else "#b9b3dc", true, 3.4)
	if does: w.osgood.up = {"as": SeekData.UP[el], "t": 0.0, "to": rim(Run.P.position)}


static func thanks() -> void:
	var o: Dictionary = w.osgood
	o.m.say(SeekWords.O_THANKS, true)
	Adventurers._back("osgood", SeekWords.O_IN)
	_leaves(o.m, o.m.position + (o.m.position - Run.P.position).normalized().rotated(.5) * 260, 1.6)


# ---------------------------------------------------------------- the button, and what the journal says

static func near(p: Vector2) -> String:
	if not on(): return ""
	var D := SeekData
	if w.has("door"): return "adv:pair" if p.distance_to(w.pair[0].position) < D.BY_TWO else ""
	if has("agda") and w.agda.m != null and w.agda.st == "waits" and p.distance_to(w.agda.m.position) < D.BY_TWO: return "adv:agda"
	if has("fitch") and _mine("fitch").get("plan", "") != "led":
		for i in 3: if p.distance_to(w.fitch.barrels[i]) < D.BY_BARREL: return "adv:fitch" if i == w.fitch["in"] and _mine("fitch").get("found", false) else "" if w.fitch.knocked.has(i) else "adv:barrel-%d" % i
		if p.distance_to(w.pair[0].position) < D.BY_TWO: return "adv:pair"
	if has("osgood") and w.osgood.m != null and w.osgood.st in ["stuck", "out"] and p.distance_to(w.osgood.m.position) < D.BY_HIM: return "adv:osgood"
	return ""


## A knock on a barrel: the one with somebody in it opens its lid. Returns who there is to talk to.
static func knock(i: int) -> String:
	Sound.play("mallet", w.fitch.barrels[i], -8, 1.3)
	if i == w.fitch["in"]:
		w.fitch.jolt = 1.0
		_mine("fitch").found = true
		return "adv:fitch"
	w.fitch.knocked.append(i)
	Run.txt(w.fitch.barrels[i].x, w.fitch.barrels[i].y - 34, T(SeekWords.EMPTY[w.fitch.knocked.size() % 2]), Color("#d8cfc0"), true, 2.4)
	return ""


static func step(id: String) -> String:
	var W := SeekWords
	var m := _mine(id)
	if id == "agda":
		if m.get("led", false): return W.SHORT_HOME
		if has(id) and w.agda.st == "sits": return W.SHORT_WAIT
	if id == "fitch" and m.get("plan", "") != "": return W.SHORT_COACH if m.plan == "led" else W.SHORT_HIDE
	if id == "osgood" and on() and w.has(id): return W.SHORT_TALK if w.osgood.st == "out" else W.SHORT_WAY
	return W.SHORT[id][int(m.get("spot", 0)) % 3]


## Is somebody walking with you who can't go on a coach?
static func leading() -> bool: return Adventurers.active("agda") and _mine("agda").get("led", false) or Adventurers.active("fitch") and _mine("fitch").get("plan", "") == "led"


## Her lantern, and the lamps she sees (Daytime.lights).
static func lights(k: float) -> Array:
	var out := []
	if has("agda") and w.agda.m != null: out.append([w.agda.m.position, 210.0, .8 * k, null, "#ffd890", -1.0])
	if lamps() > 0: for q in SeekArt.boats(lamps()): out.append([q[0], 170.0, .7 * k * q[1], null, "#e8f0a0", -1.0])
	return out

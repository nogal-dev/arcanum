class_name Hush
extends Node2D
## The quarter that goes quiet (v0.111, docs/capital-silencio.md; numbers and words in HushData). Whoever steals the water
## doesn't use the keys: you shut the three of them, the workshops stop one after another, and what still sounds is the
## thief. A key is a beam you walk round (Grip's "spin"); each turn stops a part of its terrace (Workshops asks pressure()).
##
## The quest's steps (what is said is in HushTalk; the cellar is Cellar; her book, ui/front_ledger.gd). Save.d.hush.state:
##   ""      nobody has told you; the key houses are locked
##   keys    you are shutting them (shut: which; seal: "" on the top door, "asked", "me" or "aldith" who broke it; fenn: he helps)
##   silent  all three shut: the quarter is quiet, and something still thumps
##   down    you knocked, and the mill's floor has burst
##   calm    nothing comes up any more (met: Osanna has told you; read: you have seen her book)
##   yard    they are all before the Wheel, and Aldith asks
##   done    end: "truth", "osanna" or "fix"; said: who has told you what they think of it

## What is going on: {keys: [...], t: seconds of silence (-1: none yet), since: seconds from the last thump, n: thumps, knock, wake...}.
static var w := {}

var _over: Node2D
var _glow: Node2D
var _ground: Node2D
var _words: Node2D
var _soft: GradientTexture2D
var _ways: Array = []

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * HushData.T
## Places in the mill and in a key house, in squares of its floor (the middle of the key if you don't say).
static func mill(q: Array) -> Vector2: return Settle.spot("workshops", "mill", q[0], q[1])
static func key_at(id: String, q := [2, 2]) -> Vector2: return Settle.spot("workshops", "key" + id, q[0], q[1])
static func state() -> String: return _d().state
static func end() -> String: return _d().end if state() == "done" else ""
## The keys are shut and nobody works.
static func quiet() -> bool: return state() in ["silent", "down", "calm", "yard"]
static func on() -> bool: return not w.is_empty() and Run.zone != null and Run.zone.id == "workshops"
## Nobody talks, walks or tolls: the third key is shut.
static func silent() -> bool: return on() and w.t >= HushData.STILL and w.wake < 0

## Whether anybody stands anywhere because of this. (Asked for each person, every frame: out at once when there is nothing.)
static func _moves() -> bool:
	var d := _d()
	return d.state != "" and (d.state != "done" or d.end == "truth" or not w.get("stay", {}).is_empty() or Run.zone == null or Run.zone.id == CellarData.ZONE)

## Is the crowd before the Wheel there? And is p where one of them stands?
static func gathered() -> bool: return on() and (state() == "yard" or (state() == "done" and not w.out.is_empty()))
static func crowded(p: Vector2) -> bool:
	for id in HushData.CROWD: if p.distance_to(sq(HushData.CROWD[id])) < 60: return true
	for q in HushData.EXTRAS: if p.distance_to(sq([q[1], q[2]])) < 60: return true
	return false

static var _full = null      # the one already filled in: this is asked hundreds of times a frame
static func _d() -> Dictionary:
	var d = Save.d.get("hush")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.hush = {}
	Save.d.hush.merge({"state": "", "shut": [], "seal": "", "end": "", "said": [], "fenn": false, "met": false, "read": false, "early": false, "warned": false})
	_full = Save.d.hush
	return Save.d.hush


## How much water still reaches something of that terrace, 1 to 0. rank: its turn to stop, 0 the first, 1 the last.
static func pressure(lvl: int, rank: float) -> float:
	if not on(): return 1.0
	return clampf((lerpf(.1, .97, rank) - float(w.keys[clampi(lvl, 0, 2)].turns) / HushData.TURNS) / .07, 0, 1)


## How far the three keys are turned, all together.
static func turned() -> float: return w.keys[0].turns + w.keys[1].turns + w.keys[2].turns if on() else 0.0


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id == "capgate" and end() == "fix": _new_lamps(zone)
	if zone.id != "workshops": return
	w = {"world": world, "keys": [], "t": -1.0, "since": 99.0, "n": 0, "knock": -1.0, "wake": -1.0, "clock": 0.0, "out": [], "nudge": 0.0, "burst": 99.0, "stay": {}, "asked": false, "called": false, "extras": state() == "yard"}
	for q in HushData.KEYS:
		var k := {"id": q.id, "lvl": q.lvl, "c": key_at(q.id), "a": deg_to_rad(q.a) + Settle.lean("workshops", "key" + String(q.id)), "turns": 0.0, "shut": state() != "done" and _d().shut.has(q.id), "vel": 0.0, "back": 0.0, "jam": 0.0, "el": "", "shake": 0.0, "creak": 0.0, "click": 0, "whole": 0, "bolt": 0.0}
		if k.shut:
			k.turns = float(HushData.TURNS)
			k.bolt = 1.0
		k.whole = int(k.turns)
		w.keys.append(k)
		Deep._disc(zone, k.c, HushData.HUB, Zone.L_WALK)
		k.beam = _beam(zone, k)
		Grip.things.append({"r": HushData.HUB, "at": func() -> Vector2: return k.c, "bar": func() -> float: return angle(k), "ring": HushData.RING, "off": HushData.OFF, "say": HushData.TAKE,
			"speed": func() -> float: return HushData.PACE, "free": func() -> bool: return state() == "keys" and not k.shut, "spin": func(by: float) -> bool: return _turn(k, by), "key": k.id})
	if state() == "silent": w.t = HushData.FIRST - 1.0
	elif quiet(): w.t = HushData.FIRST + 1.0
	if state() == "keys": _arm()
	_doors(true)
	if state() == "yard":
		for q in HushData.EXTRAS:
			var p := sq([q[1], q[2]])
			w.out.append({"p": p, "tex": load(Townsfolk.DIR + q[0] + ".png"), "a": 1.0, "turn": (sq(HushData.YARD) - p).angle()})
	elif w.t >= 0: for q in HushData.DOORS: _come_out(q[1], true)
	for id in HushData.CROWD:
		var at = _wants(id)
		if at != null and Run.people.has(id):
			Run.people[id].at = at
			w.stay[id] = at
	var view := Hush.new()
	view.name = "Hush"
	view.z_index = 1
	zone.add_child(view)


## What your magic hits of the middle wheel.
static func _arm() -> void: if not w.keys[1].shut and not w.has("aim"): w.aim = Spire._stand_in(w.world, w.keys[1].c, .62, "hush-mid")


## The doors of the key houses, the mill and those who closed, as things stand. now: without a sound, as you arrive.
static func _doors(now := false) -> void:
	for d in Settle.doors:
		if d.home.begins_with("key"):
			d.locked = not (state() == "keys" or quiet()) or (d.home == "keytop" and _d().seal in ["", "asked"])
			d.say = HushData.LOCKED
		elif d.home == "mill":
			w.mill = d
			d.locked = not (state() in ["down", "calm", "yard"] or end() == "fix")
			if end() != "": d.say = HushWords.MILL_SHUT
			if state() in ["down", "calm", "yard"] and now: _open_wide(d)
		elif HushWords.CLOSED.has(d.home) and end() == "truth":
			# (the shop is closed, not the house: v0.114)
			d.note = HushWords.CLOSED[d.home]


static func _open_wide(d: Settle.Door) -> void:
	d.open = true
	d._k = 1.0
	d._solid()
	d.queue_redraw()


static func door(home: String) -> Settle.Door:
	for d in Settle.doors: if d.home == home: return d
	return null


static func _beam(zone: Zone, k: Dictionary) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_mask = 0
	b.collision_layer = Zone.L_WALK
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(HushData.BEAM - HushData.HUB, 12)
	s.shape = r
	s.position = Vector2((HushData.BEAM + HushData.HUB) / 2, 0)
	b.add_child(s)
	b.position = k.c
	b.rotation = angle(k)
	zone.add_child(b)
	return b


static func angle(k: Dictionary) -> float: return k.a + k.turns * TAU
static func _held(k: Dictionary) -> bool: return Grip.pushing() and Grip.held.thing.get("key", "") == k.id


# ---------------------------------------------------------------- the keys

## You walk the beam round, by that many radians.
static func _turn(k: Dictionary, by: float) -> bool:
	if k.back > 0 or k.turns >= HushData.TURNS: return false
	k.jam = 0.0
	k.turns = minf(HushData.TURNS, k.turns + by / TAU)
	k.vel = 0.0
	k.creak -= absf(by)
	if k.creak <= 0:
		k.creak = randf_range(1.5, 2.3)
		Sound.play("creak", k.c, -3, randf_range(.55, .7))
	if int(k.turns * 8) != k.click:
		k.click = int(k.turns * 8)
		Sound.play("latch", k.c, -11, 1.5 if k.id == "top" else 1.15)
	if int(k.turns) > k.whole:                       # a whole turn: a part of the terrace goes dry
		k.whole = int(k.turns)
		Sound.play("drain", k.c, 0)
		Sound.play("groan", k.c, -4, .9 - .08 * k.whole)
		Run.shake = maxf(Run.shake, .12)
	if k.turns >= HushData.TURNS and k.id != "mid": _shut(k)
	return true


static func _shut(k: Dictionary) -> void:
	k.shut = true
	k.turns = float(HushData.TURNS)
	k.back = 0.0
	k.jam = 0.0
	Grip.let_go()
	Sound.play("grille", k.c, -6, .7)
	Sound.play("drain", k.c, 0, .8)
	Run.shake = maxf(Run.shake, .2)
	if not _d().shut.has(k.id): _d().shut.append(k.id)
	if k.id == "mid" and _d().fenn: Commission.say("wheel_apprentice", HushWords.FENN_PROUD)
	if w.keys.all(func(q): return q.shut):
		_d().state = "silent"
		w.t = 0.0
	Save.save()


static func _keys(dt: float) -> void:
	var was: float = w.clock
	w.clock = fmod(was + dt, HushData.BEAT)
	for k in w.keys:
		k.shake = maxf(0, k.shake - dt * 2.5)
		if k.shut: k.bolt = minf(1, k.bolt + dt * 5)
		elif state() == "keys":
			match k.id:
				"mid": _unwind(k, dt)
				"low": _kick(k, dt, was)
		k.beam.rotation = angle(k)
		# the beam is in your way only while it stands still
		var still: bool = not _held(k) and k.back <= 0 and k.vel <= 0
		var d := (Run.P.position - k.c) as Vector2
		if still and k.beam.collision_layer == 0 and absf(d.rotated(-angle(k)).y) < Run.P.r + 8 and d.length() < HushData.BEAM + 20: still = false
		k.beam.collision_layer = Zone.L_WALK if still else 0


## Let go, the middle one unwinds, slowly at first; what takes hold of it holds it for a while.
static func _unwind(k: Dictionary, dt: float) -> void:
	if _held(k) or k.turns <= 0:
		k.vel = 0.0
		k.whole = mini(k.whole, int(k.turns))
		k.erase("fenn")
		return
	if _d().fenn and k.jam <= 0 and k.turns > .4 and not k.has("fenn"):      # (once each time you let go)
		k.fenn = true
		k.jam = HushData.FENN_HOLDS
		k.el = "fenn"
		k.vel = 0.0
		Commission.say("wheel_apprentice", HushWords.FENN_HOLD)
	if k.jam > 0:
		k.jam -= dt
		k.vel = 0.0
		if k.jam < 1.6 and fmod(k.jam, .5) < dt:
			k.shake = .7
			Sound.play("creak", k.c, -4, 1.1)
		if k.jam <= 0:
			if k.el == "fenn": Commission.say("wheel_apprentice", HushWords.FENN_TIRED)
			else: Sound.play("hit_" + k.el, k.c, -4, .8)
		return
	if k.vel == 0: Sound.play("grille", k.c, -8, 1.25)
	k.vel = minf(HushData.UNWIND, k.vel + HushData.UNWIND_GAIN * dt)
	k.turns = maxf(0, k.turns - k.vel * dt)
	k.whole = mini(k.whole, int(k.turns))
	if int(k.turns * 8) != k.click:
		k.click = int(k.turns * 8)
		Sound.play("latch", k.c, -12, 1.4)


## The low one kicks at every stroke of the pump: push against it, and it takes you back; plant yourself, and it holds.
static func _kick(k: Dictionary, dt: float, was: float) -> void:
	var from := HushData.BEAT - HushData.RATTLE
	if w.clock >= from:
		k.shake = maxf(k.shake, .55)
		if int((w.clock - from) / .2) != int((was - from) / .2) or was < from: Sound.play("latch", k.c, -9, 1.9)
	if w.clock < was:
		var mine := _held(k)
		var pushing: bool = mine and Grip.held.go != 0
		k.shake = 1.0
		Sound.play("pump", k.c, -11, 1.0)
		Sound.play("groan", k.c, -9, 1.3)
		if k.turns > 0 and (pushing or not mine): k.back = minf(k.turns, HushData.KICK if pushing else HushData.KICK_LOOSE)
		if pushing:
			Run.shake = maxf(Run.shake, .3)
			Sound.play("grille", k.c, -8, 1.4)
	if k.back > 0:
		var by := minf(k.back, dt * 1.7)
		k.back -= by
		k.turns -= by
		k.whole = mini(k.whole, int(k.turns))


## The middle key's stand-in: what your magic hits.
static func is_stand_in(e: Enemy) -> bool: return e.trouble == "hush-mid"
static func hit(_e: Enemy, el: String) -> void:
	if w.is_empty(): return
	var k: Dictionary = w.keys[1]
	if k.shut or state() != "keys": return
	Sound.play("hit_" + el, k.c, -2)
	if not HushData.HOLDS.has(el): return
	k.jam = HushData.HOLD
	k.el = el
	k.vel = 0.0
	k.shake = .6


static func near(p: Vector2) -> String:
	if not on(): return ""
	var k: Dictionary = w.keys[1]
	if state() == "keys" and not k.shut and k.turns >= HushData.CATCH and not _held(k) and p.distance_to(key_at("mid", HushData.BOLT)) < HushData.BOLT_NEAR: return "hush:bolt"
	if state() == "silent" and w.t > HushData.FIRST and w.knock < 0 and p.distance_to(mill(HushData.MILL_DOOR)) < 58: return "hush:knock"
	if state() in ["down", "calm", "yard"] and w.burst > HushData.GUSH and p.distance_to(mill(HushData.HOLE)) < 70: return "hush:down"
	if state() == "keys" and _d().seal in ["", "asked"]:
		var d := door("keytop")
		if d != null and p.distance_to(d.step()) < 52 and _d().seal == "": return "hush:seal"
	return ""


static func use(what: String) -> void:
	match what:
		"hush:bolt":
			Sound.play("latch", key_at("mid", HushData.BOLT), 2, .7)
			_shut(w.keys[1])
		"hush:knock":
			w.knock = 0.0
			w.knocks = 0
		"hush:down":
			Sound.play("hit_water", mill(HushData.HOLE))
			w.world.enter_zone(CellarData.ZONE, Cellar.sq(CellarData.LAND))


# ---------------------------------------------------------------- the quest

## What it asks of you now, for the Journal and the pinned card.
static func now() -> String:
	var d := _d()
	if d.state == "keys": return HushWords.STEPS["top" if not d.shut.has("top") else "mid" if not d.shut.has("mid") else "low"]
	return HushWords.STEPS.get(d.state, Quests.def(HushData.QUEST).desc)


static func to(step: String) -> void:
	_d().state = step
	Save.save()


static func begin() -> void:
	_d().state = "keys"
	Commission.start(HushData.QUEST)
	if on():
		_arm()
		_doors()


## The avenue's guard sends for Aldith, who comes to the top door.
static func send_for() -> void:
	_d().seal = "asked"
	Run.toast(T(HushWords.GUARD_WAIT), Color("#cfe9ff"))
	Save.save()


static func unseal(by: String) -> void:
	_d().seal = by
	_doors()
	var d := door("keytop")
	if d != null:
		Sound.play("latch", d.middle(), 2, .6)
		d.turn(true)
	Save.save()


## You have heard her out and seen her book: they are waiting for you outside.
static func heard_out() -> void:
	if state() != "calm" or not _d().met or not _d().read: return
	to("yard")
	Run.call_out(T("Osanna"), T(HushWords.OSANNA_YARD), Cellar.sq(CellarData.DESK))


## Up the ladder, into the mill.
static func climb(world: GameWorld) -> void:
	Sound.play("creak", Run.P.position, -4, 1.2)
	world.enter_zone("workshops", mill(HushData.LADDER))
	if state() == "yard": Run.toast(T(HushWords.OUT_THERE), Color("#cfe9ff"))


## What you say in the yard, and what comes of it.
static func decide(what: String) -> void:
	var d := _d()
	d.state = "done"
	d.end = what
	d.shut = []
	Karma.shift(HushData.KARMA[what] + (HushData.KARMA.lie if what == "fix" and d.seal == "aldith" else 0.0))
	for q in HushData.WORD[what]: Karma.word(q[0], q[1], q[2])
	var quest := Quests.def(HushData.QUEST)
	Save.d.quests[HushData.QUEST] = {"state": "done", "n": 0}
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != HushData.QUEST)
	Rules.gain_char_xp(quest.xp)
	Run.toast(T("Reward: +{xp} experience.").format({"xp": quest.xp}), Color("#ffd76a"))
	Save.save()


## Where someone stands because of all this, or null for their usual place. Nobody is seen to cross the canal through the
## houses: they are there once you can't see either end, and stay until you can't see them.
static func home(id: String) -> Variant:
	if not _moves(): return null
	if Cellar.on(Run.zone):
		if id != "osanna": return null
		return Cellar.sq(CellarData.STAND if Cellar.fighting() else CellarData.DESK if _d().met else CellarData.REST)
	if not on(): return null
	var me = Run.people.get(id)
	if me == null: return null
	var at = _wants(id)
	if at != null:
		if w.stay.get(id) == at: return at
		if (absent(id, Run.zone, true) or _unseen(id, me.at)) and _unseen(id, at):
			w.stay[id] = at
			me.at = at
			return at
		return me.at
	if not w.stay.has(id): return null
	if not _unseen(id, w.stay[id]): return w.stay[id]
	w.stay.erase(id)
	for n in Run.zone.def.npcs: if n.id == id: me.at = Vector2(n.x, n.y)
	return null


static func _unseen(id: String, p: Vector2) -> bool:
	var d: Vector2 = (Run.P.position - p).abs()
	if id == "wheel_apprentice" and p == key_at("mid", HushData.FENN_AT): return d.length() > 190      # (under the key house's roof)
	return d.x > 780 or d.y > 510


static func _wants(id: String) -> Variant:
	if state() == "yard": return sq(HushData.CROWD[id]) if HushData.CROWD.has(id) else null
	var d := _d()
	match id:
		"gate_sergeant": if d.state == "keys" and d.seal == "asked": return _beside("keytop", 1)
		"wheel_master": if d.state == "keys" and d.shut.size() == 2: return _beside(last_door(), -1)
		"wheel_apprentice": if helping(id): return key_at("mid", HushData.FENN_AT)
		"weaver": if end() == "truth" and w.wake < 0: return _beside("weaver", 1)
	return null


## One of those still standing in the yard: so many names together can't be read.
static func in_crowd(id: String) -> bool: return on() and w.extras and w.stay.has(id)


## Fenn, with his back against the middle key: he has no hands to talk with.
static func helping(id: String) -> bool: return id == "wheel_apprentice" and state() == "keys" and _d().fenn and not _d().shut.has("mid")


static func last_door() -> String:
	for k in HushData.KEYS: if not _d().shut.has(k.id): return "key" + String(k.id)
	return ""


static func _beside(home_: String, side: int) -> Variant:
	var d := door(home_)
	if d == null: return null
	var out: Vector2 = (d.step() - d.middle()).normalized()
	return d.step() + out * 12 + out.orthogonal() * 46 * side


static func facing(id: String) -> Variant:
	if not _moves(): return null
	if Cellar.on(Run.zone) and id == "osanna" and Cellar.fighting(): return (Cellar.sq(CellarData.PUMP) - Cellar.sq(CellarData.STAND)).angle()
	if not on(): return null
	if state() == "yard" and HushData.CROWD.has(id): return (Run.P.position - sq(HushData.CROWD[id])).angle()
	if helping(id) and w.stay.has(id): return (w.keys[1].c - key_at("mid", HushData.FENN_AT)).angle()
	return null


## Not in the quarter now: the sergeant, when nothing brings her; Osanna, unless her mill turns; Sorrel, once she has closed.
static func absent(id: String, zone: Zone, bare := false) -> bool:
	if zone == null or zone.id != "workshops" or w.is_empty(): return false
	if not (id in ["gate_sergeant", "osanna", "cutler"]): return false
	if w.stay.has(id): return false
	if not bare: home(id)          # (they come, if they are wanted and you can't see)
	if w.stay.has(id): return false
	return end() == "truth" if id == "cutler" else end() != "fix" if id == "osanna" else true


## What no longer sounds: Linnet's loom and Sorrel's hammer if they closed, and the mill unless the Wheel mended it.
static func dead(who: String) -> bool:
	if who == "": return false
	return not milling() if who == "mill" else end() == "truth"
static func milling() -> bool: return end() == "fix" and (w.is_empty() or w.wake < 0 or w.wake > 7.0)
## They stop working as you go by.
static func shunned(p: Vector2) -> bool: return end() == "osanna" and on() and w.wake < 0 and Run.P.position.distance_to(p) < HushData.SHUN


## Fallen in the cellar: you wake outside, and it is all still to be done.
static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != CellarData.ZONE: return {}
	return {"zone": "workshops", "x": mill([2.7, 7]).x, "y": mill([2.7, 7]).y, "say": HushWords.BACK_IN}


static func _new_lamps(zone: Zone) -> void:
	var tex: Texture2D = load("res://assets/capital/work-lamp.png")
	for q in HushData.NEW_LAMPS:
		var s := Sprite2D.new()
		s.texture = tex
		s.scale = Vector2.ONE * HushData.T / 64.0
		s.position = sq(q)
		s.z_index = 1
		zone.add_child(s)
		Deep._disc(zone, sq(q), 9, Zone.L_WALK)


# ---------------------------------------------------------------- the silence

static func update(dt: float) -> void:
	if not on(): return
	_keys(dt)
	w.since += dt
	w.nudge = maxf(0, w.nudge - dt)
	w.burst += dt
	_meet()
	if state() == "done" and w.t >= 0 and w.wake < 0:      # (you have spoken: it all starts again)
		w.wake = 0.0
		Run.toast(T(HushWords.STARTS), Color("#ffe9a8"))
	if w.wake >= 0: return _wake(dt)
	if w.t < 0: return
	var was: float = w.t
	w.t += dt
	for i in 3:                                       # Madda shuts her kilns: they don't run on water, she does it for you
		var k: Dictionary = Kilns.w.k[i]
		if w.t < HushData.KILNS[i]: continue
		if not k.asleep:
			k.asleep = true
			if was < HushData.KILNS[i]:
				Sound.play("grille", k.m, -4, .8)
				Sound.play("hit_steam", k.m, -4, .6)
	for q in HushData.DOORS: if was < q[0] and w.t >= q[0]: _come_out(q[1])
	for q in w.out: q.a = minf(1, q.a + dt * 1.6)
	if w.knock >= 0: return _answer(dt)
	if state() in ["silent", "down"] and w.t >= HushData.FIRST + w.n * HushData.BEAT: _thump()


## Those who come up to you: Orsola before the last key, and Aldith in the yard.
static func _meet() -> void:
	var P: Vector2 = Run.P.position
	var d := _d()
	if d.state == "keys" and d.shut.size() == 2 and not d.warned and w.stay.has("wheel_master"):
		var to: float = P.distance_to(w.stay.wheel_master)
		if not w.called and to < 420:
			w.called = true
			Run.call_out(T("Orsola"), T(HushWords.CALL_LOW), w.stay.wheel_master)
		if to < HushData.ORSOLA_NEAR and Run.talk_now.is_empty(): Run.talk_now = {"npc": "wheel_master", "at": Run.time}
	if d.state == "yard" and not w.asked and P.distance_to(sq(HushData.CROWD.gate_sergeant)) < HushData.ASKS:
		w.asked = true
		Run.talk_now = {"npc": "gate_sergeant", "at": Run.time + .2}
	if w.extras and d.state == "done" and _unseen("", sq(HushData.YARD)):      # (and they go back to work)
		w.extras = false
		w.out = []



## The one thing that goes on. The lamps dip, and their light runs along the ground towards it.
static func _thump() -> void:
	w.n = int((w.t - HushData.FIRST) / HushData.BEAT) + 1
	w.since = 0.0
	w.nudge = .55
	var d := Run.P.position.distance_to(mill(HushData.MILL))
	Sound.play("pump", mill(HushData.MILL), 0, 1.0)
	Run.shake = maxf(Run.shake, lerpf(.2, .05, clampf(d / 1800, 0, 1)))


## Somebody comes to that door, and looks where everyone looks.
static func _come_out(home: String, at_once := false) -> void:
	for d in Settle.doors:
		if d.home != home: continue
		var out: Vector2 = (d.step() - d.middle()).normalized()
		if not d.open: d.turn(true)
		w.out.append({"p": d.middle() + out * 10, "tex": load(Townsfolk.DIR + HushData.LOOKS[home] + ".png"), "a": 1.0 if at_once else 0.0, "turn": (mill(HushData.MILL) - d.middle()).angle()})
		return


## You knock, and it stops. Three seconds of nothing.
static func _answer(dt: float) -> void:
	w.knock += dt
	if w.knocks < 3 and w.knock > w.knocks * .3:
		w.knocks += 1
		Sound.play("mallet", mill(HushData.MILL_DOOR), 6, .62)
	if w.knock < .9 + HushData.HEAR_NOTHING: return
	Sound.play("drain", mill(HushData.MILL), 4, .5)
	Sound.play("groan", mill(HushData.MILL), 4, .6)
	Sound.play("grille", mill(HushData.MILL), 2, .5)
	Run.shake = maxf(Run.shake, .9)
	w.knock = -1.0
	w.burst = 0.0
	w.n = int((w.t - HushData.FIRST) / HushData.BEAT) + 1
	to("down")
	_doors()
	if w.has("mill"):
		w.mill.open = true
		w.mill._solid()
	Run.toast(T(HushWords.BURST), Color("#cfe9ff"))
	var out := Vector2(0, 1).rotated(Settle.lean("workshops", "mill"))
	if Run.P.position.distance_to(mill(HushData.MILL_DOOR)) < 90:
		Run.P.kx += 420 * out.x
		Run.P.ky += 420 * out.y


## The quarter starts again from top to bottom.
static func _wake(dt: float) -> void:
	w.wake += dt
	for i in 3:
		var k: Dictionary = w.keys[2 - i]
		if w.wake > 1.0 + i * 2.2 and k.turns > 0:
			k.shut = false
			k.turns = maxf(0, k.turns - dt * 1.3)
	if not w.extras: for q in w.out: q.a = maxf(0, q.a - dt * (.8 if w.wake > 5 else 0.0))
	if w.wake < 9: return
	for k in Kilns.w.k: k.asleep = false
	if Kilns.state() in ["ready", "done"]: Kilns._together()
	for q in HushData.DOORS:
		var d := Settle.home_of(q[1])
		if d != null and d.clear(): d.turn(false)
	w.merge({"t": -1.0, "wake": -1.0, "knock": -1.0, "n": 0}, true)
	if not w.extras: w.out = []
	_doors()
	if w.has("mill") and w.mill.open and w.mill.clear(): w.mill.turn(false)
	Save.save()


## How deep into the silence it looks, 0 to 1.
static func depth() -> float:
	if not on() or w.t < 0: return 0.0
	return smoothstep(1.0, 6.0, w.t) * (1 - smoothstep(1.0, 6.5, w.wake))


## To try it from the test panel: from the top key ("keys"), the last turn of the low one ("last"), the cellar or the yard.
static func rehearse(world: GameWorld, what := "keys") -> void:
	var at := {"keys": "keys", "last": "keys", "cellar": "down", "yard": "yard"}
	Save.d.hush = {"state": at[what], "shut": [] if what == "keys" else ["top", "mid"] if what == "last" else ["top", "mid", "low"], "seal": "aldith", "warned": true, "met": what == "yard", "read": what == "yard"}
	Save.d.quests[HushData.QUEST] = {"state": "active", "n": 0}
	if what == "cellar": return world.enter_zone(CellarData.ZONE, Cellar.sq(CellarData.LAND))
	if what == "yard": return world.enter_zone("workshops", mill(HushData.LADDER))
	var last := what == "last"
	if not last: Save.d.hush.seal = ""
	var k: Dictionary = HushData.KEYS[0 if last else 2]
	world.enter_zone("workshops", key_at(k.id, [1.5, 4.5 if not last else 3.2]))
	if last: w.keys[0].merge({"turns": 2.25, "whole": 2}, true)
	else: Run.P.position = door("keytop").step()


# ---------------------------------------------------------------- drawing

func _ready() -> void:
	_soft = GradientTexture2D.new()
	_soft.gradient = Gradient.new()
	_soft.gradient.offsets = PackedFloat32Array([0, .35, 1])
	_soft.gradient.colors = PackedColorArray([Color(1, 1, 1, .9), Color(1, 1, 1, .32), Color(1, 1, 1, 0)])
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_ground = _layer(-4, _draw_ground, true)
	_over = _layer(7, _draw_dusk)
	_glow = _layer(7, _draw_glow, true)
	_words = _layer(8, _draw_words)
	_words.visibility_layer = GameWorld.LABELS


func _layer(z: int, f: Callable, add := false) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	if add:
		n.material = CanvasItemMaterial.new()
		(n.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	n.draw.connect(f)
	add_child(n)
	return n


func _live() -> bool: return Hush.on() and not is_queued_for_deletion() and get_parent() == Run.zone and Run.P != null


func _process(_dt: float) -> void:
	queue_redraw()
	_words.queue_redraw()
	# (the silence's own layers, only while there is one)
	var stir: bool = Hush.w.get("t", -1.0) >= 0
	for n in [_ground, _over, _glow]:
		n.visible = stir
		if stir: n.queue_redraw()


func _seen(p: Vector2, far := 900.0) -> bool: return p.distance_to(Run.P.position) < far


func _draw() -> void:
	if not _live(): return
	for k in Hush.w.keys: if _seen(k.c, 1100): _key(k)
	_mill()
	for q in Hush.w.out:
		if not _seen(q.p, 1100): continue
		draw_set_transform(q.p, q.turn + PI / 2, Vector2.ONE * Player.SPR)
		draw_texture(q.tex, Vector2(-71, -72), Color(1, 1, 1, q.a))
	draw_set_transform(Vector2.ZERO)


const INK := Color("#15131a")

## The mill: the hole in its floor, or the boards over it; the water that came out of its door; the Crown's boards across it;
## and the fine nailed to the doors of those who closed.
func _mill() -> void:
	var s := Hush.state()
	var h := Hush.mill(HushData.HOLE)
	if _seen(h, 1300):
		if s in ["down", "calm", "yard"]: _hole(h)
		elif Hush.end() == "fix": _boards(h)
		if s in ["down", "calm", "yard"] or Hush.w.burst < HushData.GUSH: _gush()
		if Hush.end() in ["truth", "osanna"] and Hush.w.wake < 0: _barred(Hush.door("mill"))
	if s in ["", "keys"] and Hush._d().seal in ["", "asked"]:
		var d := Hush.door("keytop")
		if d != null and _seen(d.middle()):
			var out: Vector2 = (d.step() - d.middle()).normalized()
			var p := d.middle() + out * 11
			draw_line(p - out.orthogonal() * 15, p + out.orthogonal() * 15, INK, 4.0, true)
			draw_line(p - out.orthogonal() * 15, p + out.orthogonal() * 15, Color("#8a5f36"), 2.0, true)
			QuestArt.pic(self, "seal", p, out.angle() - PI / 2, 1.1, Color.WHITE, Vector2(2, 3))
	if Hush.end() == "truth":
		for id in HushWords.CLOSED:
			var d := Hush.door(id)
			if d != null and _seen(d.middle()): _fine(d)


## Its planks, burst from below, and the black water of the cellar down there.
func _hole(at: Vector2) -> void:
	var lean := Settle.lean("workshops", "mill")
	QuestArt.pic(self, "breach-burst", at, lean)
	draw_set_transform(at, lean)
	for i in 4:
		var u := fposmod(Run.time * .3 + i * .37, 1.0)
		var p := Vector2(sin(i * 2.6) * 22, 3 + cos(i * 3.9) * 14)
		draw_arc(p, 3 + 10 * u, 0, TAU, 18, Color(.45, .72, .95, .5 * (1 - u)), 1.6, true)
	for i in 5:
		var y := -18.0 + i * 9
		draw_line(Vector2(-20 + 7 * sin(Run.time * 1.1 + i * 2), y), Vector2(-4 + 9 * sin(Run.time * .9 + i * 1.7 + 1), y + 1), Color(.35, .6, .85, .16 + .12 * sin(Run.time * 1.6 + i * 2.3)), 1.8, true)
	draw_set_transform(Vector2.ZERO)


## The Wheel's new boards over it.
func _boards(at: Vector2) -> void: QuestArt.pic(self, "breach-patched", at, Settle.lean("workshops", "mill"))


## The water that came out: a gush at first, and then what it has left in the house and on the street.
func _gush() -> void:
	draw_set_transform(Hush.door("mill").middle(), Settle.lean("workshops", "mill"))
	_flood(Hush.w.burst)
	draw_set_transform(Vector2.ZERO)


func _flood(t: float) -> void:
	var d := Vector2.ZERO
	var k := smoothstep(0, 1.4, t)
	if k > .15: for side in 2:                      # (the wall is between the two)
		var pts := PackedVector2Array()
		for i in 34:
			var a := i * TAU / 34
			var p := Vector2(cos(a) * (62 + 40 * k + 9 * sin(i * 2.2)), sin(a) * (54 * k + 9 + 6 * sin(i * 3.7)))
			pts.append(d + Vector2(p.x + (12 if side == 0 else 0), maxf(p.y + 12, 11) if side == 0 else minf(p.y * .7 - 12, -11)))
		draw_colored_polygon(pts, Color(.16, .32, .46, .46 * k))
	draw_rect(Rect2(d - Vector2(24, 13), Vector2(48, 26)), Color(.16, .32, .46, .46 * k))
	for i in 5: draw_arc(d + Vector2(-56 + i * 30, 30 + 12 * sin(i * 2.0)), 8 + 3 * sin(Run.time * 1.4 + i * 2), .4 + i, 2.6 + i, 12, Color(.85, .95, 1, .28 * k), 1.8, true)
	if t > HushData.GUSH: return
	var f := 1 - t / HushData.GUSH
	for i in 90:
		var born := fposmod(i * .7549, 1.0) * .5
		var u := fposmod(t * 1.7 + i * .6180, 1.0)
		if t < born + u * .4: continue
		var a := PI / 2 + (fposmod(i * .5698, 1.0) - .5) * 1.7 * (.35 + .65 * u)
		var p := d + Vector2((fposmod(i * .7549, 1.0) - .5) * 40 * (1 - u * .3), 4) + Vector2.from_angle(a) * (190 * u * (.6 + .4 * fposmod(i * .3247, 1.0)))
		draw_line(p, p + Vector2.from_angle(a) * (30 * (1 - u * .5)), Color(.75, .93, 1, .8 * f * (1 - u)), 6.0 * (1 - u) + 1, true)
		if i % 3 == 0: draw_circle(p, 13 * (1 - u * .4), Color(.9, .97, 1, .32 * f * (1 - u)))


## Two boards nailed across the mill's door, and the Crown's seal on them.
func _barred(door: Settle.Door) -> void:
	var lean := Settle.lean("workshops", "mill")
	var at := door.middle() + Vector2(0, 15).rotated(lean)
	QuestArt.pic(self, "boards", at, lean - .05, 1.12, Color(1.35, 1.25, 1.1), Vector2(3, 5))
	QuestArt.pic(self, "seal", at, lean + .1, 1.0, Color.WHITE, Vector2(1.5, 2.5))


func _fine(d: Settle.Door) -> void:
	var out: Vector2 = (d.step() - d.middle()).normalized()
	QuestArt.pic(self, "paper", d.middle() + out * 13, out.angle() - PI / 2 + .12, 1.0, Color.WHITE, Vector2(2, 3))


## A key: the floor worn by those who walk it, a stone collar with a ring of water that empties as it shuts, and the beam.
func _key(k: Dictionary) -> void:
	var c: Vector2 = k.c
	draw_arc(c, HushData.RING, 0, TAU, 64, Color(0, 0, 0, .10), 38.0, true)
	draw_arc(c, HushData.RING, 0, TAU, 64, Color(.95, .9, .8, .05), 22.0, true)
	var a := Hush.angle(k)
	if not k.shut:                                    # the way it goes, cut in the floor in front of the beam
		var s := a + .5
		draw_arc(c, HushData.RING, s, s + 1.0, 20, Color(0, 0, 0, .32), 5.0, true)
		var tip := c + Vector2.from_angle(s + 1.18) * HushData.RING
		var n := Vector2.from_angle(s + 1.0)
		draw_colored_polygon(PackedVector2Array([tip, c + n * (HushData.RING - 10), c + n * (HushData.RING + 10)]), Color(0, 0, 0, .32))
	QuestArt.pic(self, "key-ring", c, Settle.lean("workshops", "key" + String(k.id)))
	if k.id == "mid": _bolt(k)
	var full: float = 1 - k.turns / HushData.TURNS
	if full > .005:
		var from: float = Settle.lean("workshops", "key" + String(k.id)) - PI / 2
		draw_arc(c, 30, from, from + TAU * full, 48, Color("#3f8fd0"), 5.2, true)
		draw_arc(c, 29, from, from + TAU * full, 48, Color(.75, .92, 1, .7), 1.8, true)
	if k.jam > 0 and k.el != "fenn": _jam(k, c)
	c += Vector2(sin(Run.time * 71), cos(Run.time * 83)) * 2.2 * k.shake
	a += .02 * k.shake * sin(Run.time * 60)
	QuestArt.pic(self, "key-arm", c, a + PI / 2, 1.0, Color.WHITE, Vector2(5, 8))
	# the grip, polished by hands
	var u := Vector2.from_angle(a)
	draw_line(c + u * 50, c + u * 68, Color(1, .82, .55, .3), 7.0)
	for q in [50.0, 68.0]: draw_line(c + u * q - u.orthogonal() * 3.6, c + u * q + u.orthogonal() * 3.6, Color(INK, .6), 1.4)
	QuestArt.pic(self, "key-axle", c, a + PI / 2, 1.0, Color.WHITE, Vector2(2, 3))
	if k.id == "low" and not k.shut and k.shake > .3:
		for i in 7:
			var h := fmod(Run.time * 2.6 + i * .37, 1.0)
			draw_circle(c + Vector2.from_angle(i * 2.4) * (24 + h * 34), 3.4 * (1 - h) + .6, Color(.8, .93, 1, .75 * (1 - h)))


## The middle key's bolt, from the wall to the ring's rim: its rod draws back while it is open, and shoots home when the
## lever is let go, so that the wheel can't turn back.
func _bolt(k: Dictionary) -> void:
	var lean := Settle.lean("workshops", "keymid")
	var at := Hush.key_at("mid", HushData.BOLT)
	var back := Vector2(.16 * HushData.T * (1 - float(k.bolt)), 0).rotated(lean)
	for q in [["base", Vector2.ZERO], ["rod", back], ["staples", Vector2.ZERO], ["lever-open" if k.bolt < .5 else "lever", back]]: QuestArt.pic(self, "bolt-" + q[0], at + q[1], lean + PI)
	if k.turns >= HushData.CATCH and not k.shut: draw_arc(at + back + Vector2(2, -4).rotated(lean), 15 + 2 * sin(Run.time * 6), 0, TAU, 32, Color(1, .85, .45, .8), 2.4, true)


## What holds the wheel: your element, heaped round the beam.
func _jam(k: Dictionary, c: Vector2) -> void:
	var up := smoothstep(0, .3, HushData.HOLD - k.jam) * smoothstep(0, .5, k.jam)
	var u := Vector2.from_angle(Hush.angle(k))
	QuestArt.heap(self, k.el, c + u * 50, u.angle(), Vector2(25, 23) * up, Color(1, 1, 1, minf(1, up * 2)))
	QuestArt.heap(self, k.el, c + u * 36 + u.orthogonal() * 14, u.angle() + .6, Vector2(14, 11) * up, Color(1, 1, 1, minf(1, up * 2)))


## The quarter's light goes cool as it falls silent.
func _draw_dusk() -> void:
	var k := Hush.depth()
	if not _live() or k <= 0: return
	var c := HushData.DUSK
	c.a *= k
	_over.draw_rect(Rect2(Run.P.position - Vector2(1500, 1000), Vector2(3000, 2000)), c)


## How low the lamps are: down at once at the thump, and slowly back.
static func dip() -> float: return 1.0 if w.since > 1.9 else smoothstep(.12, 1.9, w.since) if w.since > .12 else 1 - w.since / .12


func _halo(ci: Node2D, p: Vector2, r: float, c: Color) -> void: ci.draw_texture_rect(_soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)


func _draw_glow() -> void:
	var k := Hush.depth()
	if not _live() or k <= 0: return
	var lit := .16 + .84 * Hush.dip()
	for l in get_parent().map.get("lamps", []):
		var p := Vector2(l[0], l[1])
		if not _seen(p): continue
		_halo(_glow, p + Vector2(0, 8), 118, Color(HushData.LIGHT, .55 * k * lit))
		_halo(_glow, p + Vector2(0, 8), 30, Color(1, .9, .66, .8 * k * lit))
	# where it all goes: the mill takes it in, and shows through its door and windows
	var m := Hush.mill(HushData.MILL)
	var g := smoothstep(.5, 1.1, Hush.w.since) * (1 - smoothstep(1.3, 3.2, Hush.w.since))
	if g > 0 and _seen(m, 1300):
		_halo(_glow, m, 300, Color(HushData.LIGHT, .30 * g * k))
		_halo(_glow, Hush.mill(HushData.MILL_DOOR), 70, Color(1, .82, .5, .75 * g * k))


## The way of each lamp's light, once: where it starts, which way, how far, and every 8 units whether it goes under a house,
## where it isn't seen (the closed ones are part of the zone's picture).
func _lines() -> Array:
	if not _ways.is_empty(): return _ways
	var m := Hush.mill(HushData.MILL)
	var roofs := Settle.shut_boxes(get_parent().map, 7)
	for h in get_parent().map.get("houses", []): roofs.append([Settle.way(h).affine_inverse(), Rect2(h.x, h.y, h.w, h.h).grow(7)])
	for l in get_parent().map.get("lamps", []):
		var p := Vector2(l[0], l[1])
		var u := p.direction_to(m)
		var run := minf(p.distance_to(m), 560.0)
		var under := []
		for i in int(run / 8) + 2: under.append(Settle.in_boxes(roofs, p + u * i * 8))
		_ways.append({"p": p, "u": u, "run": run, "under": under})
	return _ways


## The lamps' light, running along the ground towards the thief.
func _draw_ground() -> void:
	if not _live() or Hush.w.t < 0 or Hush.w.since > 2.0: return
	var h: float = Hush.w.since / 1.5
	if h >= 1: return
	for l in _lines():
		var p: Vector2 = l.p
		if not _seen(p, 1300): continue
		var u: Vector2 = l.u
		var head: float = l.run * ease(h, .7)
		var tail := maxf(0, head - 190 * sin(PI * minf(1, h + .12)))
		var a := smoothstep(0, .1, h) * (1 - smoothstep(.7, 1, h))
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		for i in 25:
			var d := lerpf(tail, head, i / 24.0)
			var q := p + u * d + u.orthogonal() * sin(d * .045 + p.x) * 7
			pts.append(q)
			cols.append(Color(HushData.LIGHT, 0.0 if l.under[int(d / 8)] else a * i / 24.0))
		for q in [[17.0, .28], [8.0, .5], [3.0, 1.0]]:
			var cc := cols.duplicate()
			for i in cc.size(): cc[i].a *= q[1]
			_ground.draw_polyline_colors(pts, cc, q[0], true)
		if not l.under[int(head / 8)]: _halo(_ground, pts[24], 34, Color(1, .86, .55, .8 * a))


func _draw_words() -> void:
	if not _live() or Run.quiet: return
	var at := Vector2.ZERO
	var s := ""
	match Run.talk_to:
		"hush:bolt":
			at = Hush.key_at("mid", HushData.BOLT) + Vector2(0, -34)
			s = HushData.DROP
		"hush:knock":
			at = Hush.mill(HushData.MILL_DOOR) + Vector2(0, -46)
			s = HushData.KNOCK
		"hush:down":
			at = Hush.mill(HushData.HOLE) + Vector2(0, -58)
			s = HushWords.DOWN
		"hush:seal":
			at = Hush.door("keytop").middle() + Vector2(0, -40)
			s = HushWords.SEAL
	if s == "" and Hush.end() == "fix" and Hush.w.wake < 0 and Run.P.position.distance_to(Hush.mill(HushData.HOLE)) < 90: Look.wtext(_words, Look.BODY, 13, tr(HushWords.FLOODED), Hush.mill(HushData.HOLE) + Vector2(0, -60), Color("#cfe9ff"))
	if s != "": Look.wtext(_words, Look.BODY, 14, tr(s).format({"key": Controls.prompt("interact")}), at, Color("#ffd76a"))

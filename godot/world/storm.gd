class_name Storm
## "The storm" (v0.146, docs/zona-stormcrag-misiones.md §6 and §7; places and numbers in StormData, words in StormWords, drawing in
## StormArt, the work before it in Prep). The chain is open, and she will fly as soon as the Sky Spire's current comes out at its top; then
## the first storm in forty years comes to La Calma. Before that the village can be told, at its long table, with two things that aren't
## words, and made ready. With the village convinced and its old cave open, you spend the night outside, holding the nets; without, you
## run down before it and get them out of their houses.
##
## Save.d.storm: state "" / "table" / "work" / "night" / "run" / "light" / "done"; proofs: what has been put on the table; soil "" / "got" /
## "wenna" (she comes herself); met: Dagny has said what is needed; nets, ties, heap, cave, all: see Prep; flown; end "" / "ready" / "late";
## roofs: the houses it took one from; dead; hurt: whoever was still inside.

## {world, zone, ph "" / "flies" / "night" / "run" / "light" / "out", t, ...}
static var w := {}
static var _full = null
static var _pass := false

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * StormData.T
static func _is() -> bool: return Save.d.get("storm") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("storm")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.storm = {}
	Save.d.storm.merge({"state": "", "proofs": [], "soil": "", "met": false, "nets": [0, 0, 0, 0, 0], "ties": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "heap": 0.0, "cave": 0, "all": false, "flown": false, "end": "", "roofs": [], "dead": [], "hurt": []})
	# (numbers come back from a saved game as floats, and these are compared and counted)
	Save.d.storm.nets = Save.d.storm.nets.map(func(x): return int(x))
	Save.d.storm.ties = Save.d.storm.ties.map(func(x): return int(x))
	Save.d.storm.roofs = Save.d.storm.roofs.map(func(x): return int(x))
	Save.d.storm.cave = int(Save.d.storm.cave)
	_full = Save.d.storm
	return _full
static func _of(k: String, none: Variant) -> Variant: return Save.d.storm.get(k, none) if _is() else none
static func state() -> String: return _of("state", "")
static func end() -> String: return _of("end", "")
static func flown() -> bool: return _of("flown", false)
static func dead(id: String) -> bool: return _of("dead", []).has(id)
static func roofs() -> Array: return _of("roofs", [])
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func mode() -> String: return w.ph if on() else ""
static func busy() -> bool: return mode() in ["flies", "night", "run", "light"]
## (Creatures) That night there is only what comes with it; and nothing is left in the cave once it is ready.
static func taken(zone_id: String) -> bool:
	return zone_id == StormData.ZONE and state() in ["night", "run", "light"] or zone_id == StormData.CAVE and (_of("cave", 0) == 2 or state() in ["night", "run", "light", "done"])
static func rains() -> bool: return mode() in ["night", "run", "light", "out"]
static func hands() -> bool: return mode() == "night" and not w.do.is_empty()
static func has_bird() -> bool: return busy() or mode() == "out" or Prep.has_bird()


## The chain is open and the Spire's current is out: nothing keeps her here.
static func due() -> bool: return Nest.chain() == "loose" and Save.d.seals.has("gales") and not flown()


static func begin() -> void:
	if state() != "": return
	_d().state = "table"
	Commission.start(StormData.QUEST)
	Save.save()


static func now() -> String:
	var S: Dictionary = StormWords.STEPS
	match state():
		"table": return T(S.table if _d().proofs.is_empty() else S.one)
		"night": return T(S.night)
		"run": return T(S.run)
		"light", "done": return T(S.done)
	if not Prep.ready(): return T(S.work).format({"nets": Prep.nets(), "ties": Prep.ties(), "cave": T([S.shut, S.open, S.clean][_d().cave])})
	return T(S.loose if Nest.chain() != "loose" else S.spire)


## (GameWorld._exits) Nobody leaves in the middle of it.
static func holds() -> String: return StormWords.NOT_NOW if busy() else ""


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != StormData.ZONE or not Peaks.on(): return
	if Nest.chain() == "loose" and state() == "" and not Save.d.seals.has("gales"): begin()
	w = {"world": world, "zone": zone, "ph": "", "t": 0.0, "look": Vector2.ZERO, "sit": false, "say": "", "say_t": 0.0, "put": null, "said": {}, "trail": []}
	for i in [-1, 0, 1]: Deep._disc(zone, sq(StormData.TABLE) + Vector2(i * 36, 0), 22, Storeys.walk(0))
	if _d().soil == "wenna" and state() == "table": _guest()
	match state():
		"night": _night()
		"run": _run_()
		"light": _light()
		_: if due(): _starts()
	StormArt.lay(zone)


static func _guest() -> void: _sits("wenna", StormData.GUEST)
static func _sits(id: String, at: Array) -> void:
	var m := Mates.add(w.world, Mate.make(id, sq(at), Mate.pic(id, ""), 1))
	m.busy = true
	m.prized = true
	m.mind = "work"
	m.still_as = "sit"
	m.look = (sq(StormData.TABLE) - m.position).angle()


static func say(s: String) -> void:
	var q: Dictionary = w if on() else Prep.w
	q.say = T(s)
	q.say_t = 0.0


## (ZoneMarks) Whoever isn't in their usual place: at the table, out in it, or nowhere any more.
static func absent(id: String, zone: Zone) -> bool:
	if dead(id): return true
	if zone == null: return false
	if zone.id != StormData.ZONE: return id == "wenna" and _of("soil", "") == "wenna" and state() == "table"
	return StormData.SEATS.has(id) and (busy() or on() and w.sit) or Prep.mate(id) != null
static func home(id: String) -> Variant:
	if id == "wren" and state() == "work" and on(): return sq(StormData.WREN)      # (out of the way of the ropes)
	if mode() != "out": return null
	var q: Dictionary = StormData.OUT if end() == "ready" else StormData.OUT_LATE
	return sq(q[id]) if q.has(id) else null


# ---------------------------------------------------------------- the table

static func near(p: Vector2) -> String:
	if Run.zone != null and Run.zone.id == "cinder" and state() == "table" and _d().soil == "" and Run.fight <= 0 and p.distance_to(sq(StormData.FIELD)) < 100: return "storm:soil"
	if not on(): return ""
	match w.ph:
		"night": return _near_night(p)
		"run":
			for h in StormData.DOORS.size(): if _inside(h).size() > 0 and p.distance_to(sq(StormData.DOORS[h])) < 84: return "storm:knock:%d" % h
			return ""
		"flies", "light": return ""
	if Run.fight > 0 or Grip.busy(): return ""
	if state() == "table" and p.distance_to(sq(StormData.TABLE)) < 112: return "storm:table"
	if _d().cave > 0 and p.distance_to(sq(StormData.HEAP)) < 84: return "storm:down"
	return ""


static func prompt(what: String) -> String:
	match what.get_slice(":", 1):
		"soil": return StormWords.P_SOIL
		"table": return StormWords.P_TABLE
		"down": return StormWords.P_DOWN
		"knock": return StormWords.P_KNOCK
		"fix": return StormWords.P_FIX
		"tell": return StormWords.P_TELL
		"rope": return StormWords.P_ROPE
	return StormWords.P_LOOK


## True if this one opens a talk ("storm:sat").
static func use(what: String) -> String:
	match what.get_slice(":", 1):
		"soil":
			_d().soil = "got"
			Run.toast(T(StormWords.SOIL), Color("#c9c2b4"))
			Sound.play("hit_earth", Run.P.position, -10, 1.3)
			Save.save()
		"table":
			_sit()
			return "storm:sat"
		"down": (Run.zone.get_parent() as GameWorld).enter_zone(StormData.CAVE, sq(StormData.CAVE_IN))
		"knock": _knocks(int(what.get_slice(":", 2)))
		"tell": _told()
		"fix", "rope": w.do = {"kind": what.get_slice(":", 1), "i": int(what.get_slice(":", 2)), "k": 0.0, "from": Run.P.position}
	return ""


static func _sit() -> void:
	w.sit = true
	Run.fade = 1.0
	Run.P.position = sq(StormData.TABLE) + Vector2(4, 104)
	for id in StormData.SEATS: if not dead(id): _sits(id, StormData.SEATS[id])
static func _up() -> void:
	if not on() or not w.sit: return
	w.sit = false
	Run.fade = 1.0
	for id in StormData.SEATS: if Mates.by(id) != null: Mates.drop(Mates.by(id))


## What you have for them that they haven't seen.
static func offers() -> Array:
	var d := _d()
	var out := []
	if Nest.told() and not d.proofs.has("ivo"): out.append("ivo")
	if d.soil != "" and not d.proofs.has("soil"): out.append("soil")
	if Basins.seen() and not d.proofs.has("paint"): out.append("paint")
	return out


static func _table(close: Callable, reopen: Callable) -> Dictionary:
	var W := StormWords
	var d := _d()
	var n := {"name": W.T_NAME, "role": "", "c": "#c9b48a", "portrait": "brill"}
	var leave := func():
		close.call()
		_up()
	var out := []
	for what in offers():
		out.append({"label": T({"ivo": W.Q_IVO, "soil": W.Q_WENNA if d.soil == "wenna" else W.Q_SOIL, "paint": W.Q_PAINT}[what]), "fn": func():
			var s: Array = {"ivo": W.SAY_IVO, "soil": W.SAY_WENNA if d.soil == "wenna" else W.SAY_SOIL, "paint": W.SAY_PAINT}[what]
			d.proofs.append(what)
			w.put = Run.time
			Save.save()
			var go: Callable = func(): _next(_table(close, reopen), reopen)
			if d.proofs.size() == 1 and offers().is_empty(): go = func(): _next(_says(W.NOT_ENOUGH, [{"label": T(W.BYE), "fn": leave}]), reopen)
			elif offers().is_empty(): go = func(): _agreed(leave, reopen)
			_next(_says(s, [{"label": T(W.Q_WAIT), "fn": go}]), reopen)})
	if d.proofs.size() >= StormData.NEEDS: out.append({"label": T(W.Q_WAIT), "fn": func(): _agreed(leave, reopen)})
	else: out.append({"label": T(W.Q_LATER), "fn": leave})
	var text: String = W.T_NONE if d.proofs.is_empty() and offers().is_empty() else W.T_ALL if d.proofs.is_empty() else W.T_ONE if offers().is_empty() else W.T_MORE
	return Quests._say(n, T(text), out)


static func _says(s: Array, options: Array) -> Dictionary: return Quests._say(Quests._npc(s[0]), T(s[1]), options)
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func _agreed(leave: Callable, reopen: Callable) -> void:
	var W := StormWords
	var all: bool = _d().proofs.size() == 3
	var done := func():
		leave.call()
		_convinced(all)
	var third := func(): _next(_says(W.ALL_THREE, [{"label": T(W.BYE), "fn": done}]), reopen)
	var second := func(): _next(_says(W.ENOUGH_2, [{"label": T(W.Q_WAIT if all else W.BYE), "fn": third if all else done}]), reopen)
	_next(_says(W.ENOUGH, [{"label": T(W.Q_WAIT), "fn": second}]), reopen)


static func _convinced(all: bool) -> void:
	var d := _d()
	d.state = "work"
	if all: d.ties = range(14).map(func(_i): return 3)
	Sound.play("learn")
	Run.toast(T(StormWords.CONVINCED), Color("#ffd76a"))
	if all: Run.toast(T(StormWords.VILLAGE_TIES), Color("#e8dcc0"))
	People.add("dagny", "storm_yes")
	if on(): Prep.lay(w.world, w.zone)
	Save.save()


# ---------------------------------------------------------------- who says what

static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if id == "storm:sat": return _table(close, reopen)
	var W := StormWords
	var d := _d() if _is() else {}
	if id == "wenna" and not d.is_empty(): return _wenna(n, close, reopen)
	if id != "dagny" or state() != "table" or d.met: return {}
	d.met = true
	People.add("dagny", "storm")
	return Quests._say(n, T(W.D_FIRST), [{"label": T(W.Q_WHAT), "fn": func(): _next(Quests._say(n, T(W.D_FIRST_2), [{"label": T(W.BYE), "fn": close}]), reopen)}])


static func _wenna(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := StormWords
	var d := _d()
	if state() != "table" or d.soil != "" or on() or not Flow.state() in ["", "done"]: return {}
	if _pass:
		_pass = false
		return {}
	var field = Troubles.state("dryfield")
	if field != null and field.get("razed", false): return {}
	# (whoever has her field to thank you for comes up herself, now that there is a bridge)
	var comes: bool = field != null and field.state != "lost" and Kite.done()
	return Quests._say(n, T(W.W_HELLO), [
		{"label": T(W.W_ASK), "fn": func():
			d.soil = "wenna" if comes else "got"
			Save.save()
			_next(Quests._say(n, T(W.W_COMES if comes else W.W_GIVES), [{"label": T(W.BYE), "fn": func():
				close.call()
				if comes:
					People.add("wenna", "storm")
					Run.fade = 1.0
				Run.toast(T(W.WENNA_GOES if comes else W.SOIL), Color("#ffd76a"))}]), reopen)},
		{"label": T(W.Q_ELSE), "fn": func():
			_pass = true
			reopen.call()}])


## (Calma) What they say now, before anything else of theirs.
static func says(id: String) -> Array:
	var W := StormWords
	if end() != "":
		for q in [["hesper", W.GONE_HESPER], ["corin", W.GONE_CORIN]]: if dead(q[0]) and q[1].has(id): return [q[1][id]]
		return W.AFTER[end()].get(id, [])
	if state() == "work" and Prep.ready() and id == "corin" and Nest.chain() != "loose": return []
	return W.SAYS.get(state(), {}).get(id, [])


# ---------------------------------------------------------------- she flies

static func _starts() -> void:
	if state() == "": begin()
	w.ph = "flies"
	w.t = 0.0
	Run.toast(T(StormWords.CURRENT), Color("#e4f0fa"))
	Sound.play("gust_warn", null, 2, .6)


static func glancing() -> bool: return mode() == "flies"
static func look_away() -> Vector2: return w.look if on() else Vector2.ZERO


## Where she is while she flies, for her drawing: {} on her nest; "gone" once she isn't there; or at, a, k (how near the sky she is), wings.
static func flight(t := -1.0) -> Dictionary:
	if mode() != "flies": return {"gone": true} if flown() else {}
	if t < 0: t = w.t
	var S := StormData
	var from := Nest.sq(NestData.MUM)
	var a := NestData.MUM_LOOKS
	var u := Vector2.from_angle(a)
	if t < S.FALLS: return {"at": from, "a": a, "k": 1.0, "wings": smoothstep(S.PAN, S.OPENS, t), "up": false, "f": 1.0}
	if t < S.RISES:
		var k := (t - S.FALLS) / (S.RISES - S.FALLS)
		return {"at": from + u * 620 * k * (2 - k) + Vector2(0, 120 * k), "a": a, "k": 1 - .72 * k, "wings": 1 - .7 * k, "up": false, "f": 1 - smoothstep(.6, 1, k)}
	# out of the cloud again, on what comes up from the Spire, and over everything
	var k := clampf((t - S.RISES) / (S.GONE - S.RISES), 0, 1)
	var start := from + Vector2(-1250, 500)
	var to := from + Vector2(-560, 2700)
	var q := start.lerp(to, k * k * .8 + k * .2) + Vector2(sin(k * PI) * 260, 0)
	return {"at": q, "a": (to - start).angle() - .25 * cos(k * PI), "k": .55 + 1.25 * smoothstep(0, .7, k), "wings": .8 + .2 * sin(t * 4.2), "up": true, "f": smoothstep(0, .12, k)}


static func _flies(dt: float) -> void:
	var S := StormData
	var was: float = w.t - dt
	var at := func(x: float) -> bool: return was < x and w.t >= x
	Run.P.iframes = maxf(Run.P.iframes, .4)
	var here := Run.P.position
	var goal := Nest.sq(NestData.MUM) + Vector2(-60, 40) - here
	if w.t > S.FALLS and w.t < S.RISES - .5: goal = Vector2(flight().at) - here
	if w.t > S.RISES - .5: goal = Vector2(flight(maxf(w.t, S.RISES)).at) - here
	w.look = w.look.lerp(goal, 1 - exp(-(2.6 if w.t < S.RISES else 4.0) * dt))
	if Nest.on(): Nest.w.wings = flight().get("wings", 1.0)
	if at.call(S.PAN + .4): Sound.play("gust", null, 2, .5)
	if at.call(S.FALLS): Run.toast(T(StormWords.FALLS), Color("#e4f0fa"))
	if at.call(S.RISES):
		Run.banner = {"name": T(StormWords.FLIES), "sub": "", "t": 3.4}
		Run.shake = maxf(Run.shake, .6)
		Sound.play("gust", null, 7, .45)
	if at.call(S.RISES + 1.4): Sound.play("groan", null, 2, .4)
	if w.t < S.GONE: return
	var d := _d()
	d.flown = true
	d.state = "night" if d.state == "work" and d.cave == 2 else "run"
	Save.save()
	_enter(S.YOU if d.state == "night" else S.RUN_YOU)


static func _enter(at: Array) -> void:
	var world: GameWorld = w.world
	Run.fade = 2.0
	world.enter_zone(StormData.ZONE, sq(at))


## You fell, or left the game, in the middle of it: from its beginning.
static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != StormData.ZONE or not state() in ["night", "run"]: return {}
	var q: Array = StormData.YOU if state() == "night" else StormData.RUN_YOU
	return {"zone": StormData.ZONE, "x": sq(q).x, "y": sq(q).y, "say": StormWords.AGAIN if state() == "night" else StormWords.AGAIN_RUN}


# ---------------------------------------------------------------- the blows, in both

static func _air(first: float) -> void:
	w.merge({"n": 0, "next": first, "blow": {}, "fly": [], "loose": [false, false, false, false, false], "torn": [], "strain": [0.0, 0.0, 0.0, 0.0, 0.0], "do": {}, "come": StormData.COMES * .6, "lot": 0, "at": sq(StormData.YOU), "rope": -9.0}, true)


static func lane(i: int) -> Vector2: return Vector2(StormData.NETS[i].wide[0], StormData.NETS[i].wide[1]) * StormData.T
static func stands(i: int) -> bool: return w.ph == "night" and _d().nets[i] == 2 and not w.torn.has(i)
static func net_y(i: int, x: float) -> float:
	var a := sq(StormData.NETS[i].a)
	var b := sq(StormData.NETS[i].b)
	return lerpf(a.y, b.y, clampf((x - a.x) / (b.x - a.x), 0, 1))
## In the way of this blow; and out of it all, behind a net that holds.
static func in_lane(i: int, p: Vector2) -> bool: return p.x > lane(i).x and p.x < lane(i).y
static func behind(i: int, p: Vector2) -> bool: return stands(i) and not w.loose[i] and p.y > net_y(i, p.x) - 6


## What carries off whoever stands there, now.
static func force(p: Vector2) -> float:
	var b: Dictionary = w.get("blow", {})
	if b.is_empty() or b.t < StormData.WARN: return 0.0
	var k := sin(PI * clampf((b.t - StormData.WARN) / StormData.BLOW, 0, 1))
	if not in_lane(b.i, p): return StormData.ELSE * k
	return StormData.PUSH * k * (StormData.BEHIND if behind(b.i, p) else 1.0)


static func _blows(dt: float) -> void:
	var S := StormData
	var night: bool = w.ph == "night"
	for i in 5: w.strain[i] = lerpf(w.strain[i], 1.0 if not w.blow.is_empty() and w.blow.i == i and w.blow.t > S.WARN else 0.0, 1 - exp(-8 * dt))
	if w.blow.is_empty():
		if night and w.n >= S.BLOWS.size(): return
		w.next -= dt
		if w.next > 0: return
		var b: Array = S.BLOWS[w.n % S.BLOWS.size()]
		w.n += 1
		w.next = S.EVERY - S.WARN - S.BLOW
		w.blow = {"i": b[0], "slack": b[1], "t": 0.0, "hit": false}
		Sound.play("gust_warn", Vector2((lane(b[0]).x + lane(b[0]).y) / 2, Run.P.position.y - 400), 3, .8)
		return
	var b: Dictionary = w.blow
	b.t += dt
	if b.t >= S.WARN and not b.hit:
		b.hit = true
		Run.shake = maxf(Run.shake, .3)
		Sound.play("gust", Vector2((lane(b.i).x + lane(b.i).y) / 2, Run.P.position.y - 200), 6, .6)
		if night: _hits(b.i)
		_boards(b.i)
		_sweeps(b.i)
	var P := Run.P
	var f := force(P.position)
	if f > 0 and P.drop.is_empty() and P.hop.is_empty():
		var on_ := Heights.bridge_at(w.zone, P.position)
		if night and on_ >= 0 and _swings(P.position): f = maxf(f, S.PUSH) * 1.5
		P.kx += S.WIND.x * f * 7 * dt
		P.ky += S.WIND.y * f * 7 * dt
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "": continue
		var fe := force(e.position)
		e.kx += S.WIND.x * fe * 9 * dt
		e.ky += S.WIND.y * fe * 9 * dt
	if b.t > S.WARN + S.BLOW:
		if night and b.slack and stands(b.i):
			w.loose[b.i] = true
			Run.toast(T(StormWords.LOOSE).format({"place": T(StormWords.WHERE[b.i])}), Color("#ffb09a"))
			Sound.play("creak", sq(S.NETS[b.i].a), 4, 1.4)
		w.blow = {}


## A bridge that nobody tied, under you: it throws you off.
static func _swings(p: Vector2) -> bool:
	for i in StormData.TIES.size():
		if not StormData.TIES[i].has("bridge") or Prep.tied(i): continue
		var q: Array = Peaks.w.map.bridges[StormData.TIES[i].bridge]
		if Geometry2D.get_closest_point_to_segment(p, Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(p) < 60: return true
	return false


static func _hits(i: int) -> void:
	var mid := (sq(StormData.NETS[i].a) + sq(StormData.NETS[i].b)) / 2
	var held: bool = stands(i) and not w.loose[i]
	if held: Run.txt(mid.x, mid.y - 40, T(StormWords.HOLDS), "#cfe8b0", true)
	elif stands(i):
		w.torn.append(i)
		Run.toast(T(StormWords.TORN).format({"place": T(StormWords.WHERE[i])}), Color("#ff9a7a"))
		Sound.play("fall", mid, 4, .7)
	if not held: _takes(StormData.NETS[i].house)
	# (a roof nobody tied goes, net or no net)
	for k in StormData.TIES.size():
		var q: Dictionary = StormData.TIES[k]
		if q.has("house") and not Prep.tied(k) and in_lane(i, house(q.house)): _takes(q.house)


static func house(h: int) -> Vector2:
	var q: Array = Run.zone.map.turned[h]
	return Vector2(q[0], q[1])
static func _takes(h: int) -> void:
	if _d().roofs.has(h): return
	_d().roofs.append(h)
	Run.toast(T(StormWords.ROOF if w.ph == "night" else StormWords.RUN_HOUSE), Color("#ff9a7a"))
	Run.shake = maxf(Run.shake, .5)
	Sound.play("fall", house(h), 4, .5)
	Run.ring(house(h).x, house(h).y, 190, Color("#cdb890"), .7)
	for k in 4: _throws(house(h) + Vector2(randf_range(-110, 110), randf_range(-60, 60)))


## What wasn't tied, across everything.
static func _boards(i: int) -> void:
	var n := StormData.FLIES
	if w.ph == "night": n = mini(n, 7 - Prep.ties() + 5 - Prep.nets() + w.torn.size())
	for k in n: _throws(Vector2(randf_range(lane(i).x, lane(i).y), Run.P.position.y - randf_range(620, 900)))
static func _throws(p: Vector2) -> void: w.fly.append({"p": p, "v": StormData.WIND.rotated(randf_range(-.2, .2)) * randf_range(430, 560), "a": randf() * TAU, "s": randf_range(-9, 9), "t": 0.0, "long": randf_range(26, 48)})


static func _things(dt: float) -> void:
	var P := Run.P
	for q in w.fly:
		q.p += q.v * dt
		q.a += q.s * dt
		q.t += dt
		if q.has("hit") or P.iframes > 0 or not P.drop.is_empty() or q.p.distance_to(P.position) > 26 + P.r: continue
		if range(5).any(func(i): return in_lane(i, q.p) and behind(i, q.p)): continue
		q.hit = true
		Combat.hit_player(P.max * .1, "", "strike", {"x": q.p.x, "y": q.p.y})
		P.kx += q.v.x * .5
		P.ky += q.v.y * .5
	w.fly = w.fly.filter(func(q): return q.t < 4.0)


## (Peaks) Tonight nobody falls all the way.
static func roped() -> bool: return mode() in ["night", "run"]
static func hauls(p: Vector2) -> Vector2:
	if w.ph == "night": Run.toast(T(StormWords.FALLEN), Color("#e8dcc0"))
	w.trail = []
	return Isles.firm(w.zone, w.at if w.at.distance_to(p) < 900 else p)


## The rope round your waist doesn't reach off La Calma.
static func _tether() -> void:
	var P := Run.P
	if P.position.y > 47.5 * StormData.T and P.position.y < 84.5 * StormData.T: return
	P.position.y = clampf(P.position.y, 47.6 * StormData.T, 84.4 * StormData.T)
	P.kx = 0
	P.ky = 0
	if Run.time - w.rope > 4:
		w.rope = Run.time
		Run.toast(T(StormWords.ROPE_END), Color("#e8dcc0"))


# ---------------------------------------------------------------- the night, with the village ready

static func _night() -> void:
	w.ph = "night"
	w.t = 0.0
	w.place = StormData.YOU
	_d().roofs = []
	_d().dead = []
	_air(StormData.FIRST)
	w.miss = {}
	w.begun = false
	Run.banner = {"name": T(StormWords.TITLE), "sub": "", "t": 3.4}
	Save.d.quests[StormData.QUEST].state = "active"


## Who isn't in the cave: whoever you haven't told the truth, or have told no.
static func missing() -> Array:
	var out := []
	if not Nest.told(): out.append("hesper")
	if Nest._of("corin", "") in ["no", "scared"]: out.append("corin")
	return out


static func _nights(dt: float) -> void:
	var S := StormData
	var was: float = w.t - dt
	var at := func(x: float) -> bool: return was < x and w.t >= x
	if at.call(1.6): Run.toast(T(StormWords.ROPE), Color("#e8dcc0"))
	if at.call(4.6): Run.toast(T(StormWords.HOW), Color("#cfe9ff"))
	if at.call(S.MISSED):
		for id in missing():
			var m := Mates.add(w.world, Mate.make(id, sq(S.HESPER if id == "hesper" else S.CORIN), Mate.pic(id, ""), 3))
			m.busy = true
			m.prized = true
			m.mind = "work"
			w.miss[id] = {"m": m, "st": "out", "left": S.LASTS, "cry": 1.5}
			Run.toast(T(StormWords.M_HESPER if id == "hesper" else StormWords.M_CORIN), Color("#ffb09a"))
			Sound.play("bell", null, -8, .8)
	_blows(dt)
	_things(dt)
	_tether()
	_hands(dt)
	_lost(dt)
	_comes(dt)
	if w.n < S.BLOWS.size() or not w.blow.is_empty() or w.miss.values().any(func(q): return q.st in ["out", "with"]): return
	w.over = w.get("over", 0.0) + dt
	if w.over < .1: Run.toast(T(StormWords.LULL), Color("#e4f0fa"))
	if w.over > 3.2: _ends("ready")


static func _near_night(p: Vector2) -> String:
	if not w.do.is_empty(): return ""
	for id in w.miss:
		var q: Dictionary = w.miss[id]
		if q.st == "out" and q.m.position.distance_to(p) < 84: return "storm:tell" if id == "hesper" else "storm:rope"
	for i in 5: if stands(i) and w.loose[i]:
		for k in ["a", "b"]: if p.distance_to(sq(StormData.NETS[i][k])) < 74: return "storm:fix:%d" % i
	return ""


## The rope of a net, or the one Corin won't let go of: as long as you hold the button.
static func _hands(dt: float) -> void:
	var q: Dictionary = w.do
	if q.is_empty(): return
	var P := Run.P
	if not (Input.is_action_pressed("interact") or w.world.test_input.get("hold", false)) or P.hp <= 0 or not P.drop.is_empty():
		w.do = {}
		return
	# (you have hold of something: the wind doesn't take you)
	P.kx = 0
	P.ky = 0
	P.position = q.from
	q.k += dt / (StormData.REPAIR if q.kind == "fix" else StormData.HOLDS)
	if q.k < 1: return
	w.do = {}
	if q.kind == "fix":
		if stands(q.i):
			w.loose[q.i] = false
			Run.toast(T(StormWords.FIXED), Color("#cfe8b0"))
			Sound.play("latch", P.position, 0, .8)
		return
	_follows("corin", StormWords.C_LET, StormWords.C_HAND)


static func _told() -> void:
	Nest._d().told = "late"
	Nest._d().told_at = Save.d.played
	People.add("hesper", "nest_late")
	Nest._check()
	_follows("hesper", StormWords.H_TOLD, StormWords.H_HAND)


static func _follows(id: String, first: String, then: String) -> void:
	var q: Dictionary = w.miss[id]
	q.st = "with"
	q.m.say(first, true)
	q.then = then
	q.cry = 4.0
	w.trail = []
	Run.toast(T(StormWords.STAY), Color("#ffe9a8"))


## Whoever is out there: holding on, and then behind you, step by step where you have stepped.
static func _lost(dt: float) -> void:
	var P := Run.P
	if P.drop.is_empty() and (w.trail.is_empty() or w.trail[-1].distance_to(P.position) > 22): w.trail.append(P.position)
	for id in w.miss:
		var q: Dictionary = w.miss[id]
		if not q.st in ["out", "with"]: continue
		var m: Mate = q.m
		m.hp = m.max
		q.left -= dt
		q.cry -= dt
		if q.left <= 0: _dies(id, StormWords.DIES[id])
		elif q.st == "out":
			m.still_as = "push1" if id == "corin" else ""
			m.look = PI / 2 if id == "corin" else -PI / 2
			if q.cry <= 0:
				q.cry = 7.0
				var L: Array = StormWords.C_OUT if id == "corin" else StormWords.H_OUT
				q.i = q.get("i", -1) + 1
				m.say(L[q.i % L.size()], true)
		else:
			if q.then != "" and q.cry <= 0:
				m.say(q.then, true)
				q.then = ""
			_walks(m, q, dt)
			if m.position.distance_to(sq(StormData.HEAP)) < StormData.SAFE * StormData.T: _in(id)


static func _walks(m: Mate, q: Dictionary, dt: float) -> void:
	var P := Run.P
	m.still_as = ""
	if not q.has("way"): q.way = []
	# (what you have walked since; from far off, or after a fall, they find their own way)
	if w.trail.size() > 0 and q.get("seen", null) != w.trail[-1]:
		q.seen = w.trail[-1]
		q.way.append(w.trail[-1])
	if w.trail.size() <= 1 and P.drop.is_empty(): q.way = Isles.way(w.zone, m.position, P.position)
	if m.position.distance_to(P.position) < 62 and P.drop.is_empty() and Heights.bridge_at(w.zone, m.position) == Heights.bridge_at(w.zone, P.position):
		q.way = []
		return
	if q.way.is_empty(): return
	if m.position.distance_to(q.way[0]) < 8: q.way.pop_front()
	if q.way.is_empty(): return
	m.look = lerp_angle(m.look, m.position.angle_to_point(q.way[0]), 1 - exp(-12 * dt))
	var v := MateData.RUN if m.position.distance_to(P.position) > 90 else MateData.WALK
	m.position = m.position.move_toward(q.way[0], v * dt)
	m.still_as = "walk%d" % (1 + int(w.t * v / 34) % 3)


static func _in(id: String) -> void:
	w.miss[id].st = "safe"
	Mates.drop(w.miss[id].m)
	Run.toast(T(StormWords.SAFE[id]), Color("#cfe8b0"))
	Karma.shift(3)
	People.add(id, "storm_hand")
	Save.save()


static func _dies(id: String, how: String) -> void:
	w.miss[id].st = "dead"
	var m: Mate = w.miss[id].m
	Run.ring(m.x, m.y, 40, Color("#eef4fa"), .6)
	Mates.drop(m)
	_buries(id, how)


static func _buries(id: String, how: String) -> void:
	_d().dead.append(id)
	Run.toast(T(how), Color("#c97060"))
	Sound.play("groan", Run.P.position, 0, .8)
	People.add(id, "storm_dead")
	if id == "hesper" and not Nest.told():      # (nobody is left to tell)
		Nest._d().told = "lie"
		Nest._check()


## It blows: whoever comes with you has to have hold of you.
static func _sweeps(i: int) -> void:
	for id in w.get("miss", {}):
		var q: Dictionary = w.miss[id]
		if q.st != "with" or not in_lane(i, q.m.position) or behind(i, q.m.position): continue
		if q.m.position.distance_to(Run.P.position) > StormData.STAY * StormData.T: _dies(id, StormWords.SWEPT[id])


static func _comes(dt: float) -> void:
	w.come -= dt
	if w.come > 0 or w.n >= StormData.BLOWS.size() or Run.E.filter(func(e): return e.trouble == "").size() > 3: return
	w.come = StormData.COMES
	var kinds: Array = StormData.FLOCK[w.lot % StormData.FLOCK.size()]
	w.lot += 1
	var lv := int(Rules.zone_levels(StormData.ZONE)[1])
	for i in kinds.size():
		for k in 14:
			var p := Run.P.position + Vector2.from_angle(randf() * TAU) * randf_range(230, 330)
			if Heights.in_void(w.zone, p) or w.zone.bad_step(p, 18): continue
			var e := Enemy.make(kinds[i], p, lv)
			e.aggro = true
			w.world.add_creature(e)
			Run.ring(e.x, e.y, 40, Color("#e4f0fa"), .6)
			break


# ---------------------------------------------------------------- and if nobody was warned

static func _run_() -> void:
	w.ph = "run"
	w.t = 0.0
	w.place = StormData.RUN_YOU
	_d().roofs = []
	_d().dead = []
	_d().hurt = []
	_air(4.0)
	w.at = sq(StormData.RUN_YOU)
	w.who = {}
	w.snap = []
	for id in StormData.HOMES: w.who[id] = {"st": "in", "m": null}
	Run.banner = {"name": T(StormWords.RUN_TITLE), "sub": "", "t": 3.4}
	Save.d.quests[StormData.QUEST].state = "active"


static func _inside(h: int) -> Array: return w.who.keys().filter(func(id): return StormData.HOMES[id] == h and w.who[id].st == "in")
static func snapped(i: int) -> bool: return mode() == "run" and w.snap.has(i)


static func _knocks(h: int) -> void:
	Sound.play("hammer", sq(StormData.DOORS[h]), 2, .7)
	for id in _inside(h):
		# (she isn't coming, while there is somebody up there who will want his supper)
		if id == "hesper" and not Nest.told():
			if Nest._of("ivo", "") != "" and not w.said.has("stays"):
				w.said.stays = true
				Run.call_out(T(Quests._npc(id).name), T(StormWords.RUN_STAYS), sq(StormData.DOORS[h]), Color("#ffd9a0"))
				return
			Nest._d().told = "late"
			Nest._d().told_at = Save.d.played
			People.add("hesper", "nest_late")
			Nest._check()
		_goes(id, false)


static func _goes(id: String, hurt: bool) -> void:
	var q: Dictionary = w.who[id]
	var h: int = StormData.HOMES[id]
	q.st = "out"
	var k := StormData.HOMES.keys().filter(func(x): return StormData.HOMES[x] == h).find(id)
	var at := sq(StormData.DOORS[h]) + Vector2(k * 22 - 10, k * 14)
	if w.zone.bad_step(at, 12) or Heights.in_void(w.zone, at): at = sq(StormData.DOORS[h])
	var m := Mates.add(w.world, Mate.make(id, at, Mate.pic(id, ""), 3))
	m.busy = true
	m.prized = true
	m.sp = MateData.RUN
	q.m = m
	if hurt:
		m.limp = .62
		_d().hurt.append(id)
		Run.toast(T(StormWords.RUN_HURT), Color("#ff9a7a"))
	elif StormWords.RUN_OUT.has(id): m.say(StormWords.RUN_OUT[id], true)
	_leads(id)


static func _leads(id: String) -> void:
	var m: Mate = w.who[id].m
	var i := StormData.HOMES.keys().find(id)
	var way := Isles.way(w.zone, m.position, sq(StormData.RUN_TO) + Vector2((i % 3 - 1) * 46, (i / 3) * 34), w.snap)
	if way.is_empty():      # (cut off: they got down by the ropes, and it shows)
		w.who[id].st = "safe"
		if not _d().hurt.has(id): _d().hurt.append(id)
		Mates.drop(m)
		w.who[id].m = null
		return
	m.to = way
	m.mind = "go"


static func _runs(dt: float) -> void:
	var S := StormData
	var was: float = w.t - dt
	var at := func(x: float) -> bool: return was < x and w.t >= x
	if at.call(2.4): Run.toast(T(StormWords.RUN_HOW), Color("#cfe9ff"))
	_blows(dt)
	_things(dt)
	if Run.P.drop.is_empty() and Heights.bridge_at(w.zone, Run.P.position) < 0: w.at = Run.P.position
	for i in S.SNAPS: if at.call(S.SNAPS[i]): _snaps(i)
	for h in S.FALLS_AT:
		if not at.call(S.FALLS_AT[h]): continue
		_takes(h)
		for id in _inside(h): _goes(id, true)
	if at.call(S.LAST) and w.who.hesper.st == "in":
		if Nest.told(): _goes("hesper", false)      # (she has heard it by herself)
		else:
			w.who.hesper.st = "dead"
			_buries("hesper", StormWords.DIES.hesper)
	for id in w.who:
		var q: Dictionary = w.who[id]
		if q.st != "out": continue
		q.m.hp = q.m.max
		if q.m.position.y > 88 * S.T: q.st = "safe"
		elif q.m.mind == "stay": _leads(id)
		# (whatever happens on the way, nobody is left between two rocks)
		q.went = q.get("went", 0.0) + dt
		if q.st == "out" and q.went > 75:
			q.m.position = sq(S.RUN_TO)
			q.st = "safe"
	var left: bool = w.who.values().any(func(q): return q.st in ["in", "out"])
	if w.t < S.RUN_ENDS and (left or Run.P.position.y < 86 * S.T): return
	_ends("late")


static func _snaps(i: int) -> void:
	w.snap.append(i)
	var q: Array = Peaks.w.map.bridges[i]
	var a := Vector2(q[0], q[1])
	var b := Vector2(q[2], q[3])
	Sound.play("fall", (a + b) / 2, 6, .6)
	Run.shake = maxf(Run.shake, .4)
	Run.toast(T(StormWords.RUN_BRIDGE), Color("#ff9a7a"))
	var u := a.direction_to(b)
	var off := func(p: Vector2) -> bool: return Geometry2D.get_closest_point_to_segment(p, a + u * 12, b - u * 12).distance_to(p) < 60
	if off.call(Run.P.position): Run.P.position = Isles.firm(w.zone, Run.P.position)
	for side in [-1, 0, 1]: for p in [a + u * 20, b - u * 20]: Deep._disc(w.zone, p + u.orthogonal() * side * 34, 20, Storeys.walk(0))
	for id in w.who:
		var m = w.who[id].m
		if m == null or w.who[id].st != "out": continue
		if off.call(m.position): m.position = Isles.firm(w.zone, m.position)
		_leads(id)


# ---------------------------------------------------------------- and then it only rains

static func _ends(how: String) -> void:
	var d := _d()
	d.end = how
	d.state = "light"
	if how == "late": d.roofs = StormData.FALLS_AT.keys()
	Save.save()
	_enter([60.0, 75.9] if how == "ready" else [61.6, 88.8])


static func _light() -> void:
	w.ph = "light"
	w.t = 0.0
	var q: Dictionary = StormData.OUT if end() == "ready" else StormData.OUT_LATE
	for id in q:
		if dead(id): continue
		var m := Mates.add(w.world, Mate.make(id, sq(q[id]), Mate.pic(id, ""), 3))
		m.busy = true
		m.prized = true
		m.mind = "work"
		m.look = PI / 2 + randf_range(-.7, .7)


static func _lights(dt: float) -> void:
	var was: float = w.t - dt
	var at := func(x: float) -> bool: return was < x and w.t >= x
	var W := StormWords
	var ready: bool = end() == "ready"
	# (one by one, they put their hands out)
	var i := 0
	for id in ["isa", "mirrie", "wren", "dagny", "tove", "brill", "corin", "ansgar", "hesper"]:
		var m := Mates.by(id)
		if m != null and w.t > 2.0 + i * (.8 if ready else 1.4) and (ready or i < 4): m.still_as = "reach"
		i += 1
	var says := func(id: String, s: String) -> void: if Mates.by(id) != null: Mates.by(id).say(s, true)
	if at.call(1.4): Run.toast(T(W.LIGHT), Color("#ffe9c0"))
	if at.call(2.6): says.call("isa", W.KIDS.isa)
	if at.call(5.0): says.call("mirrie", W.KIDS.mirrie if ready else W.LATE_RAIN.mirrie)
	if at.call(7.6): says.call("dagny", W.D_RAIN if ready else W.LATE_RAIN.dagny)
	if at.call(10.0): says.call("wren" if ready else "ansgar", W.KIDS.wren if ready else W.LATE_RAIN.ansgar)
	if at.call(12.4): says.call("corin", W.C_RAIN if ready else W.LATE_RAIN.corin)
	if w.t < StormData.RAIN: return
	_finish()


static func _finish() -> void:
	var d := _d()
	var S := StormData
	d.state = "done"
	Save.d.quests[S.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != S.QUEST)
	var ready: bool = d.end == "ready"
	Karma.shift(S.KARMA[d.end])
	Karma.word("crag", "good" if ready else "bad", S.WORD[d.end][0])
	Karma.word("hub", "good" if ready else "bad", S.WORD[d.end][1])
	for id in ["dagny", "corin", "wren", "hesper"]: if not dead(id): People.add(id, "storm_" + d.end)
	Rules.gain_char_xp(S.XP[d.end])
	Run.toast(T(StormWords.DONE_READY if ready else StormWords.DONE_LATE), Color("#ffe9c0"))
	Sound.play("learn" if ready else "groan", null, -4)
	if on():
		w.ph = "out"
		for m in Mates.people():
			if Run.people.has(m.id): Run.people[m.id].at = m.position
			Mates.drop(m)
	Save.save()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on():
		if Prep.on() and Prep.w.get("say", "") != "": _hush(Prep.w, dt)
		return
	w.t += dt
	_hush(w, dt)
	# (a game loaded in the middle of it starts wherever it was saved)
	if w.has("place"):
		if Run.P.position.distance_to(sq(w.place)) > 60:
			Run.P.position = sq(w.place)
			Run.P.drop = {}
			Run.fade = 1.0
		w.erase("place")
	match w.ph:
		"": if due() and Run.fight <= 0 and Run.P.drop.is_empty(): _starts()
		"flies": _flies(dt)
		"night": _nights(dt)
		"run": _runs(dt)
		"light": _lights(dt)
	if on() and w.ph == "night" and Run.P.drop.is_empty() and Heights.bridge_at(w.zone, Run.P.position) < 0: w.at = Run.P.position


static func _hush(q: Dictionary, dt: float) -> void:
	if q.get("say", "") == "": return
	q.say_t += dt
	if q.say_t > 12 or q.say_t > 3 and Run.P.move != Vector2.ZERO: q.say = ""


## (hud) Whoever is out in it, for its arrows.
static func calls() -> Array: return w.miss.values().filter(func(q): return q.st == "out").map(func(q): return q.m) if mode() == "night" else []


# ---------------------------------------------------------------- from the test panel

static func rehearse(world: GameWorld, what: String) -> void:
	Nest.rehearse(world, "loose")
	for k in ["storm", "basins"]: Save.d.erase(k)
	Save.d.quests.erase(StormData.QUEST)
	Save.d.seals.erase("gales")
	var d := _d()
	d.state = "table"
	Save.d.quests[StormData.QUEST] = {"state": "active", "n": 0}
	Save.d.pinned = [StormData.QUEST]
	var at: Array = [61.9, 77.5]
	match what:
		"dagny": at = [30.6, 69.2]
		"table": d.merge({"soil": "got", "met": true}, true)
		"wenna": d.merge({"soil": "wenna", "met": true}, true)
		"field": return world.enter_zone("cinder", sq(StormData.FIELD) + Vector2(60, 110))
		"basins":
			d.met = true
			at = [24.0, 101.0]
		"nets", "ties", "cave", "flies", "storm", "missing", "unready", "unwarned", "ready", "late": d.merge({"state": "work", "proofs": ["ivo", "soil"], "soil": "got", "met": true}, true)
	if what in ["cave", "ties"]: d.nets = [2, 2, 2, 2, 2]
	if what == "ties": at = [57.0, 75.4]
	if what == "cave": at = [23.4, 59.4]
	if what in ["flies", "storm", "missing", "ready"]: d.merge({"nets": [2, 2, 2, 2, 2], "ties": range(14).map(func(_i): return 3), "cave": 2, "all": true, "heap": 1.0}, true)
	if what == "unready": d.merge({"nets": [2, 0, 2, 0, 2], "ties": [3, 3, 0, 0, 3, 3, 0, 0, 3, 3, 0, 0, 0, 0], "cave": 2, "heap": 1.0}, true)
	if what == "missing": Nest._d().merge({"told": "lie", "corin": "no"}, true)
	if what in ["flies", "storm", "missing", "unready", "unwarned", "ready", "late"]:
		Save.d.seals.append("gales")
		at = [31.0, 28.0]
	if what in ["storm", "missing", "unready"]: d.merge({"flown": true, "state": "night"}, true)
	if what == "unwarned": d.merge({"flown": true, "state": "run"}, true)
	if what in ["ready", "late"]:
		d.merge({"flown": true, "state": "light", "end": what, "roofs": StormData.FALLS_AT.keys() if what == "late" else [3]}, true)
		at = [60.0, 75.9] if what == "ready" else [61.6, 88.8]
	if d.state == "night": at = StormData.YOU
	if d.state == "run": at = StormData.RUN_YOU
	world.enter_zone(StormData.ZONE, sq(at))

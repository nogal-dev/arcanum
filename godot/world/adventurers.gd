class_name Adventurers
extends Node2D
## The adventurers' guild (v0.168, docs/aventureros.md; places and numbers in AdventurerData, words in AdventurerWords).
##
## The house stands at the foot of the west gate's stairway, in the capital: a hall with the board (ui/front_board.gd) and, under it, the pit.
## The trial: three gates, and you beat what is behind two of them. The ground before each says what it is, and the middle one is to be left shut.
## The papers: a place to clear (a stake with a red rag stands there, and the rag is the proof), a parcel to carry, somebody to look for.
## They change each day; the stories wait. Any mage can belong, of either tower or of none, but not one who has leaned too far into the dark.
##
## Save.d.adventurers: badge "" / "D"; trial "" / "on" / "passed"; won, the gates beaten; seen, the ground looked at; mine {paper: {state "on" / "back"
## (to be paid), ...}}; done {paper: [times, day]}; day, up, gone and took, what hangs on the board; lost, how many times Corwen; dead, he is;
## rope, you have seen it; fitch and fitch_day, how his last one ended and when (Seek); hurt, sour, buried, double, struck and told, what has become of those you hired (Hired); garrod "" / "offer" / "kept" / "paid" / "out"; ros "" / "told" / "hid", ros_at; sister.

static var w := {}
static var _full = null
var words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * AdventurerData.T
static func _d() -> Dictionary:
	var d = Save.d.get("adventurers")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.adventurers = {}
	Save.d.adventurers.merge({"badge": "", "trial": "", "won": [], "seen": [], "mine": {}, "done": {}, "day": -1, "up": [], "gone": [], "took": [], "lost": 0, "dead": false,
		"rope": false, "garrod": "", "ros": "", "ros_at": 0.0, "sister": ""})
	_full = Save.d.adventurers
	return _full
static func _of(k: String, no = null) -> Variant: return Save.d.adventurers.get(k, no) if Save.d.get("adventurers") is Dictionary else no
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func badge() -> String: return _of("badge", "")
static func refused() -> bool: return Karma.value() <= AdventurerData.TOO_DARK or Karma.hostile("capgate")
static func today() -> int: return Daytime.day()
static func npc(id: String) -> Dictionary: return EscortWords.WHO.get(id, SeekWords.WHO.get(id, AdventurerData.OUTSIDE.get(id, {})))


# ---------------------------------------------------------------- the papers

static func job(id: String) -> Dictionary: return AdventurerData.JOBS.get(id, {})
static func mine(id: String) -> Dictionary: return _of("mine", {}).get(id, {})
static func active(id: String) -> bool: return mine(id).get("state", "") == "on"
## Where a paper sends you now (Corwen is never lost twice in the same place).
static func where(id: String) -> Dictionary:
	var j := job(id)
	return j.spots[int(mine(id).get("spot", _spot(id))) % j.spots.size()] if j.has("spots") else j
static func _spot(id: String) -> int: return int(_d().lost) if id == "corwen" else Seek.next_spot(id)


static func _can(id: String) -> bool:
	var d := _d()
	var j := job(id)
	if d.mine.has(id) or id == "corwen" and d.dead: return false
	if j.has("when") and not Save.d.get("went", []).has(j.when) and Save.d.zone != j.when: return false
	if j.has("after") and _paid() < int(j.after): return false
	if id == AdventurerData.RISE or id == "spikes" and Porter.cold() or id == "ledge" and (Chick.state() == "done" or Skies.flown() or Skies.still()): return false      # (that one always hangs; the mantis went with the river; and nothing stays on the ledge once the cloud has opened)
	if j.get("rank", "D") == "C" and d.badge == "D" or j.has("met") and not Save.d.beasts.has(j.met): return false
	if id == "ember" and Spill.lost("camp"): return false
	if id in SeekData.IDS and not Seek.can(id): return false
	if j.kind == "escort" and not Escort.can(id) or j.kind == "alive" and not Cage.can(id): return false
	if not d.done.has(id): return true
	return not j.get("once", false) and today() - int(d.done[id][1]) >= AdventurerData.REST


static func _paid() -> int: return _d().done.values().reduce(func(a, x): return a + int(x[0]), 0)


## Each morning Odile puts the board in order: what hangs there today, and the nail of one that somebody else took.
static func deal() -> void:
	var d := _d()
	if int(d.day) == today() and not d.up.is_empty(): return
	var was: Array = d.up.filter(func(id): return not d.took.has(id))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([today(), Save.d.name])
	var all := AdventurerData.JOBS.keys().filter(_can)
	var pool := all.filter(func(id): return job(id).get("rank", "D") == "D")
	# (rank C: the stories first, and then one after another)
	var high := all.filter(func(id): return job(id).get("rank", "D") == "C")
	if not high.is_empty():
		for i in today() % high.size(): high.append(high.pop_front())
		high.sort_custom(func(a, b): return job(a).get("once", false) and not job(b).get("once", false))
	d.high = high.slice(0, AdventurerData.HIGH)
	for i in range(pool.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var x = pool[i]
		pool[i] = pool[k]
		pool[k] = x
	# (never the same as yesterday, if there is another; and the stories first: they wait for you until you take them)
	var past: Array = d.up
	pool = pool.filter(func(id): return not past.has(id)) + pool.filter(func(id): return past.has(id))
	pool = pool.filter(func(id): return job(id).get("once", false)) + pool.filter(func(id): return not job(id).get("once", false))
	d.up = []
	for kind in AdventurerData.UP: d.up += pool.filter(func(id): return job(id).kind == kind).slice(0, AdventurerData.UP[kind])
	d.gone = was.filter(func(id): return not d.up.has(id) and not d.mine.has(id)).slice(0, 1)
	d.took = []
	d.day = today()


## What hangs under the C: to be read until you wear one, and then yours to take.
static func above() -> Array: return _d().get("high", []) if badge() == "C" else AdventurerData.ABOVE


# ---------------------------------------------------------------- your group (v0.171)

## {} until you are asked; then {name, mate, free_at}. mate "" with a name: whoever was in it is dead.
static func group() -> Dictionary: return _of("group", {})
static func mate() -> String: return group().get("mate", "")
static func found(id: String, name_: String) -> void:
	_d().group = {"name": name_, "mate": id, "free_at": -1.0}
	People.add(id, "group")
	Sound.play("learn")
	Save.save()
static func home(id: String) -> Variant:
	return sq(AdventurerData.SEAT[id]) if AdventurerData.SEAT.has(id) and mate() == id and Run.zone != null and Run.zone.def.id == AdventurerData.HALL else null
## Those who went up with you wear it too.
static func role(n: Dictionary) -> String: return AdventurerWords.ROLE_C if badge() == "C" and AdventurerData.SEAT.has(n.id) else n.role
## The master puts a C where the D was.
static func rise() -> void:
	var d := _d()
	d.badge = "C"
	d.day = -1
	deal()
	Run.toast(T(AdventurerWords.RISEN), Color("#ffd76a"))
	Sound.play("learn")
	Save.save()


## Two notices a day, of those that ask nothing.
static func notices() -> Array:
	var n := AdventurerData.NOTICES.size()
	return [AdventurerData.NOTICES[today() % n], AdventurerData.NOTICES[(today() + 2) % n]]


## Why you can't take a paper, or "".
static func bars(id: String) -> String:
	if not AdventurerData.JOBS.has(id): return AdventurerWords.RANK_C if AdventurerData.ABOVE.has(id) else "-"
	if badge() == "" or refused(): return AdventurerWords.NO_RANK
	if job(id).get("rank", "D") == "C" and badge() == "D": return AdventurerWords.RANK_C
	if id == AdventurerData.RISE and _paid() < AdventurerData.RISE_AFTER: return AdventurerWords.RISE_NOT_YET
	if _d().mine.size() >= AdventurerData.HOLDS: return AdventurerWords.FULL
	if job(id).kind == "carry" and parcel() != "": return AdventurerWords.ONE_PARCEL
	return ""


static func take(id: String) -> void:
	var d := _d()
	var m := {"state": "on"}
	var j := job(id)
	if j.has("breaks"): m.n = int(j.breaks)
	if j.has("spots") or id == "agda": m.spot = _spot(id)
	d.mine[id] = m
	d.took.append(id)
	Run.toast(T(AdventurerWords.TAKEN).format({"name": T(AdventurerWords.PAPERS[id][0])}), Color("#ffd76a"))
	Sound.play("page")
	_page(true)


## The parcel on your back.
static func parcel() -> String:
	for id in _of("mine", {}): if job(id).kind == "carry" and active(id): return id
	return ""


## Is it on your back already? (The coal and the ice are fetched first: HuntData.LOADS.)
static func loaded() -> bool: return parcel() != "" and (not HuntData.LOADS.has(parcel()) or mine(parcel()).has("k"))


## All your papers are one page of the journal: it waits to be paid as soon as one of them does.
static func _page(new := false) -> void:
	var d := _d()
	var Q := AdventurerData.QUEST
	if d.mine.is_empty():
		if Save.d.quests.has(Q): Save.d.quests[Q].state = "done"
		Save.d.pinned = Save.d.pinned.filter(func(x): return x != Q)
	elif not Save.d.quests.has(Q): Commission.start(Q)
	else:
		Save.d.quests[Q].state = "ready" if d.mine.values().any(func(m): return m.state == "back") else "active"
		if new and not Save.d.pinned.has(Q) and Save.d.pinned.size() < 3: Save.d.pinned.append(Q)
	Save.save()


static func _back(id: String, said := "") -> void:
	if not active(id): return
	_d().mine[id].state = "back"
	if said != "": Run.toast(T(said), Color("#ffd76a"))
	Sound.play("learn")
	_page()


static func _shut(id: String) -> void:
	var d := _d()
	d.mine.erase(id)
	d.done[id] = [int(d.done.get(id, [0, 0])[0]) + 1, today()]
	_page()


static func pay_of(id: String) -> int:
	var j := job(id)
	if j.kind == "hunt": return int(j.alive if mine(id).get("how", "") == "alive" else j.pay)
	if j.kind == "alive": return Cage.pay(id, int(j.pay))
	if id == "fitch" and mine(id).get("how", "given") != "given": return 0
	if id == "iceblock": return roundi(float(j.pay) * maxf(.3, float(mine(id).get("k", 1.0))))
	return roundi(float(j.pay) * float(mine(id).get("n", j.breaks)) / float(j.breaks)) if j.has("breaks") else int(j.pay)


# ---------------------------------------------------------------- what the journal says

static func now(id: String) -> String:
	var d := _d()
	var W := AdventurerWords
	if id == AdventurerData.BADGE:
		return T(W.NOW_BADGE if d.trial == "passed" else W.NOW_PIT if on() and w.has("gates") or not d.won.is_empty() else W.NOW_TALK) + "."
	var out := []
	for k in d.mine: out.append(T(step(k)) + ".")
	return "\n".join(out) if not out.is_empty() else T(W.NONE) + "."
static func step(id: String) -> String:
	var W := AdventurerWords
	var m := mine(id)
	if m.state == "back": return W.SHORT_RISE if id == AdventurerData.RISE else W.SHORT_BACK
	if m.get("quiet", false): return W.SHORT_RAG
	if m.get("led", false) and id == "corwen": return W.SHORT_LEAD
	if id in SeekData.IDS: return Seek.step(id)
	if HuntData.LOADS.has(id) and not m.has("k"): return HuntWords.SHORT_FROM[id]
	if id == "heap" and Hunts.on() and Hunts.w.lead: return HuntWords.SHORT_LEAD
	if id == "iron" and Hunts.cold(): return HuntWords.SHORT_COLD
	if HuntWords.SHORT.has(id): return HuntWords.SHORT[id]
	return W.CORWEN_WHERE[where(id).zone] if id == "corwen" else W.SHORT[id]


static func notes(id: String) -> Array:
	var d := _d()
	var W := AdventurerWords
	var out := []
	if id == AdventurerData.BADGE:
		out.append([W.NOTE_TOLD, d.badge != ""])
		for i in 3: if d.seen.has(i): out.append([W.NOTES[i], d.badge != "" or d.won.has(i)])
		if d.badge != "" and not d.won.has(AdventurerData.TOO_MUCH): out.append([W.NOTE_LEFT, true])
	elif id == AdventurerData.QUEST:
		if d.rope: out.append([W.NOTE_ROPE if d.garrod in ["", "offer", "kept"] else W.NOTE_ROPE_OUT if d.garrod == "out" else W.NOTE_ROPE_KEPT, d.garrod in ["out", "paid"]])
		if d.badge == "C" and mate() == "" and not d.get("group", {}).has("name"): out.append([W.NOTE_CHOOSE, false])
		if d.ros == "told" and _known(): out.append([W.NOTE_ROS_TOLD, true])
		elif d.ros != "" or mine("roswitha").get("met", false): out.append([W.NOTE_ROS, true])
		out += Hunts.notes()
	return out


static func _known() -> bool: return _d().ros == "told" and Save.d.played - float(_d().ros_at) > KarmaData.DAY * AdventurerData.NEWS


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	Hunts.clear()
	Escort.clear()
	Cage.clear()
	Seek.clear()
	var D := AdventurerData
	var there := []
	for id in _of("mine", {}):
		if active(id) and job(id).kind != "carry" and where(id).zone == zone.id: there.append(id)
	if not zone.id in [D.HALL, D.PIT] and there.is_empty() and parcel() == "" and not Seek.wants(zone.id): return
	w = {"world": world, "zone": zone, "t": 0.0, "pack": {}, "people": {}, "call": 2.0, "buzz": 0.0, "sting": 0, "sting_t": 0.0, "blow": -9.0, "say_t": 99.0, "stay": false, "hum": 0}
	if zone.id == D.PIT: _pit(zone)
	for id in there:
		if job(id).kind == "hunt": Hunts.lay(world, zone, id)
		elif job(id).kind == "escort": Escort.lay(world, zone, id)
		elif job(id).kind == "alive": Cage.lay(world, zone, id)
		elif job(id).kind == "clear":
			if not mine(id).get("quiet", false): _spawn(id)
		elif not id in ["wenzel"] + SeekData.IDS: _put(id)
	Seek.lay(world, zone, there.filter(func(id): return id in SeekData.IDS))
	var v := Adventurers.new()
	v.name = "Adventurers"
	v.z_index = 1
	zone.add_child(v)


func _ready() -> void:
	words = Node2D.new()
	words.z_index = 9
	words.z_as_relative = false
	words.visibility_layer = GameWorld.LABELS
	words.draw.connect(func(): AdventurerArt.words(words))
	add_child(words)
	var over := Node2D.new()      # (the parcel, over your back)
	over.z_index = 7
	over.z_as_relative = false
	over.draw.connect(func(): AdventurerArt.parcel(over))
	over.name = "Over"
	add_child(over)


func _process(_dt: float) -> void:
	if not on(): return
	queue_redraw()
	words.queue_redraw()
	get_node("Over").queue_redraw()


func _draw() -> void: if on(): AdventurerArt.draw(self)


## A free place near p for something that wide.
static func _free(p: Vector2, r: float) -> Vector2:
	for k in range(0, 14):
		for i in 12:
			var q := p + Vector2.from_angle(TAU * i / 12) * k * 14
			if not w.zone.bad_step(q, r): return q
	return p


static func _spawn(id: String) -> void:
	var j := job(id)
	var all := []
	var lv: int = Rules.zone_levels(j.zone)[0] + int(j.lv)
	var kinds := []
	for f in j.foes: for i in int(f[1]): kinds.append([f[0], f[2] if f.size() > 2 else "normal"])
	for i in kinds.size():
		var e := Enemy.make(kinds[i][0], _free(sq(j.rag) + Vector2.from_angle(TAU * i / kinds.size() + .4) * AdventurerData.PACK * (.7 + .3 * (i % 2)), 20), lv, kinds[i][1])
		e.set_meta("adv", id)
		w.world.add_creature(e)
		all.append(e)
	w.pack[id] = all


static func _put(id: String) -> void:
	var m := Mate.make(id, _free(sq(where(id).at), 14), load("res://assets/people/town/%s.png" % id), Rules.zone_levels(where(id).zone)[0] + 1)
	m.look = PI / 2
	if id == "corwen": m.lasts = AdventurerData.LASTS
	else: m.prized = true      # (nobody goes for her: she is at work, among people)
	Mates.add(w.world, m)
	w.people[id] = m
	if _d().mine[id].get("led", false): _d().mine[id].erase("led")      # (you went off without him: he is where he was)


# ---------------------------------------------------------------- the pit

static func _pit(zone: Zone) -> void:
	w.gates = []
	w.fight = {}
	for i in 3:
		var g: Array = AdventurerData.GATES[i]
		var open: bool = _d().won.has(i)
		w.gates.append({"up": 1.0 if open else 0.0, "open": open, "body": null if open else Quarry._solid(zone, sq([g[0], AdventurerData.WALL + .1]), 0, Vector2(g[1] * 2, .5) * AdventurerData.T)})


static func fighting() -> bool: return on() and not w.get("fight", {}).is_empty()
static func gate_at(i: int) -> Vector2: return sq([AdventurerData.GATES[i][0], AdventurerData.WALL + .5])


static func _raise(i: int) -> void:
	var D := AdventurerData
	var g: Dictionary = w.gates[i]
	g.open = true
	if is_instance_valid(g.body): g.body.queue_free()
	var lv: int = Rules.zone_levels(D.LEVELS)[0]
	var all := []
	var them: Array = D.BEHIND[i]
	for k in them.size():
		var at := sq([D.GATES[i][0] + (k - (them.size() - 1) / 2.0) * .95, D.WALL - 1.2 - .6 * (k % 2)])
		var e := Enemy.make(them[k][0], at, lv + int(them[k][2]), them[k][1])
		e.aggro = true
		e.cd = 1.6 + .5 * k
		e.set_meta("pit", i)
		w.world.add_creature(e)
		all.append(e)
	w.fight = {"i": i, "all": all}
	Sound.play("grille", gate_at(i))
	Run.shake = .25
	Commission.say("marshal", AdventurerWords.M_BIG if i == D.TOO_MUCH else AdventurerWords.M_TURN[0])


static func _pit_update(dt: float) -> void:
	var D := AdventurerData
	for g in w.gates: if g.open: g.up = minf(1, g.up + dt / D.LIFTS)
	for i in 3:
		if _d().trial == "on" and not _d().seen.has(i) and Run.P.position.distance_to(gate_at(i) + Vector2(0, 50)) < 110: _d().seen.append(i)
	if not fighting(): return
	w.fight.all = w.fight.all.filter(func(e): return is_instance_valid(e) and e.hp > 0)
	if not w.fight.all.is_empty() or Run.P.hp <= 0: return
	var d := _d()
	d.won.append(int(w.fight.i))
	w.fight = {}
	if d.won.size() < D.NEEDS: Commission.say("marshal", AdventurerWords.M_ONE)
	else:
		d.trial = "passed"
		Commission.say("marshal", AdventurerWords.M_TWO)
		Commission.ready(D.BADGE)
	Save.save()


## Fallen in the pit: on the bench beside it, and you can try again at once (GameWorld.respawn).
static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != AdventurerData.PIT: return {}
	var p := sq(AdventurerData.BENCH)
	return {"zone": zone_id, "x": p.x, "y": p.y, "say": AdventurerWords.M_FALL}


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.zone.id == AdventurerData.HALL: deal()
	if w.has("gates"): _pit_update(dt)
	if w.people.has("corwen"): _corwen(dt)
	if parcel() != "" and job(parcel()).get("bees", false): _bees(dt)
	Hunts.update(dt)
	Escort.update(dt)
	Cage.update(dt)
	Seek.update(dt)
	if HuntData.LOADS.has(parcel()) and loaded(): Hunts.carry(parcel(), dt)


## Corwen shouts until you find him; then he comes along, and says goodbye at the road.
static func _corwen(dt: float) -> void:
	var m: Mate = w.people.corwen
	if not is_instance_valid(m) or m.dead: return
	var W := AdventurerWords
	var P := Run.P.position
	w.call -= dt
	if not active("corwen"):
		if m.mind != "down":
			m.alpha = maxf(0, m.alpha - dt * .25)
			if m.alpha <= 0:
				w.people.erase("corwen")
				Mates.drop(m)
		return
	var led: bool = mine("corwen").get("led", false)
	if w.call <= 0 and m.standing() and P.distance_to(m.position) < AdventurerData.CALLS[0]:
		w.call = AdventurerData.CALLS[1] * (2.4 if led else 1.0)
		if led: m.say(W.C_FOLLOW[randi() % W.C_FOLLOW.size()])
		elif P.distance_to(m.position) > 130: m.say(W.C_CALLS[randi() % W.C_CALLS.size()], true)
	if not led: return
	if m.mind == "stay": m.mind = "follow"      # (up again after a fall)
	if m.standing() and m.position.distance_to(sq(where("corwen").to)) < AdventurerData.HOME:
		m.say(W.C_ROAD[randi() % W.C_ROAD.size()], true)
		m.home = sq(where("corwen").to)
		m.mind = "stay"
		m.brave = 0
		_d().mine.corwen.erase("led")
		_d().lost += 1
		_back("corwen")


## The one on the ground didn't last (OpenDoor.dies).
static func died(m: Mate) -> bool:
	if m.id != "corwen" or not active("corwen"): return false
	m.dead = true
	m.mind = "gone"
	_d().dead = true
	Run.toast(T(AdventurerWords.C_DEAD), Color("#c97060"))
	Sound.play("heart", m.position, 4, .5)
	_back("corwen")
	return true
static func calls() -> Array: return [w.people.corwen] if on() and w.people.has("corwen") and is_instance_valid(w.people.corwen) and w.people.corwen.mind == "down" and not w.people.corwen.dead else []


static func fell(e: Enemy) -> void:
	Hunts.fell(e)
	Cage.fell(e)
	if not on() or not e.has_meta("adv"): return
	var id: String = e.get_meta("adv")
	if not w.pack.has(id): return
	w.pack[id] = w.pack[id].filter(func(o): return is_instance_valid(o) and o != e and o.hp > 0)
	if not w.pack[id].is_empty() or not active(id): return
	_d().mine[id].quiet = true
	Run.toast(T(AdventurerWords.RAG_QUIET), Color("#ffe9a8"))
	Save.save()


## A blow has got to you: something in the parcel too (Combat.hit_player).
static func struck() -> void:
	var id := parcel()
	if HuntData.LOADS.has(id) and loaded() and not w.is_empty() and w.t - float(w.blow) >= AdventurerData.BLOW:
		w.blow = w.t
		return Hunts.jolt(id, -HuntData.LOADS[id].blow)
	if id == "" or not job(id).has("breaks") or w.is_empty() or w.t - float(w.blow) < AdventurerData.BLOW: return
	var m: Dictionary = _d().mine[id]
	if int(m.n) <= 0: return
	w.blow = w.t
	m.n = int(m.n) - 1
	Sound.play("hit_frost" if id != "eggs" else "latch", Run.P.position, -5, 1.6)
	Run.txt(Run.P.x, Run.P.y - 44, T(AdventurerWords.BROKE).format({"n": m.n}), Color("#ffb09a"), true, 1.8)
	if m.n == 0: Run.toast(T(AdventurerWords.BROKE_ALL), Color("#c97060"))


static func _bees(dt: float) -> void:
	var B: Dictionary = AdventurerData.BEES
	var P := Run.P
	if w.sting > 0:
		w.sting_t -= dt
		if w.sting_t <= 0 and P.hp > 0:
			w.sting -= 1
			w.sting_t = B.every
			Combat.deal(P, minf(P.max * B.bite, P.hp - 1), Color("#ffd060"), false)      # (they hurt, and never kill)
		return
	w.buzz = clampf(w.buzz + dt / (B.wake if P.running else -B.calm), 0, 1)
	var hum := 2 if w.buzz >= 1 else 1 if w.buzz > .55 else 0
	if hum > w.hum: Run.txt(P.x, P.y - 44, T(AdventurerWords.LOUD if hum == 2 else AdventurerWords.HUM), Color("#ffd060"), true, 1.6)
	w.hum = hum
	if hum < 2: return
	w.buzz = 0.0
	w.sting = B.stings
	w.sting_t = 0.0


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on(): return ""
	var D := AdventurerData
	if w.zone.id == D.HALL: return "adv:board" if p.distance_to(sq(D.AT_BOARD)) < D.BY_BOARD else ""
	if w.has("gates"):
		if _d().trial == "on" and not fighting():
			for i in 3: if not w.gates[i].open and p.distance_to(gate_at(i)) < D.BY_GATE: return "adv:gate-%d" % i
		return ""
	for id in _d().mine:
		if HuntData.LOADS.has(id) and active(id) and HuntData.LOADS[id].zone == w.zone.id and not mine(id).has("k") and p.distance_to(sq(HuntData.LOADS[id].at)) < HuntData.BY_LOAD: return "adv:load_" + id
		if not active(id) or where(id).zone != w.zone.id: continue
		if job(id).kind in ["carry", "hunt", "escort", "alive"] or id in SeekData.IDS: continue
		if job(id).kind == "clear":
			if p.distance_to(sq(job(id).rag)) < D.BY_RAG: return "adv:rag-" + id
		elif id == "wenzel":
			if p.distance_to(sq(job(id).at)) < D.BY_HIM: return "adv:wenzel"
		elif w.people.has(id) and w.people[id].standing() and w.people[id].mind == "stay" and p.distance_to(w.people[id].position) < D.BY_HIM: return "adv:" + id
	var lost := Seek.near(p)
	if lost != "": return lost
	var cart := Escort.near(p)
	return cart if cart != "" else Hunts.near(p)


## Returns what there is to talk to, if it opens a talk.
static func use(what: String) -> String:
	var k := what.get_slice(":", 1)
	if k.begins_with("load_"):
		Hunts.load_up(k.trim_prefix("load_"))
		return ""
	if k.begins_with("barrel-"): return Seek.knock(int(k.get_slice("-", 1)))
	if k == "throw" or k.begins_with("stone-"): return Deaf.use(k)
	if k in ["pull", "catch", "free"] or k.begins_with("sign-"): return Hunts.use(k)
	if k == "burn":
		Escort.throw_off()
		return ""
	if k == "board":
		deal()
		Run.front_now = "board"
	elif k.begins_with("gate-"): _raise(int(k.get_slice("-", 1)))
	elif k.begins_with("rag-"):
		var id := k.get_slice("-", 1)
		if mine(id).get("quiet", false): _back(id, AdventurerWords.RAG_DONE)
		else: Run.txt(Run.P.x, Run.P.y - 40, T(AdventurerWords.RAG_BUSY), Color("#ffb09a"), true, 1.8)
	else: return what
	return ""


# ---------------------------------------------------------------- who is where

static func absent(id: String, zone) -> bool:
	if zone == null: return false
	if id == "garrod": return _of("garrod", "") == "out"
	if id == "fitch": return not Seek.inside() and _of("fitch", "") != "paid"
	if id in ["brida", "gorm"] and active(AdventurerData.RISE): return zone.id == AdventurerData.HALL      # (they are there already)
	if Hired.buried(id): return zone.id == AdventurerData.HALL
	if id != "marshal": return false
	var down: bool = _of("trial", "") in ["on", "passed"] and badge() == ""
	if zone.id == AdventurerData.PIT: return not (down or on() and w.stay)
	return zone.id == AdventurerData.HALL and down


# ---------------------------------------------------------------- the panel (F1)

static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.adventurers = {}
	_full = null
	var d := _d()
	for q in [AdventurerData.BADGE, AdventurerData.QUEST]: Save.d.quests.erase(q)
	if Karma.value() < 0: Save.d.karma = 0.0
	if what in ["trial", "badge"]:
		d.trial = "on"
		Commission.start(AdventurerData.BADGE)
		if what == "badge":
			d.trial = "passed"
			d.won = [0, 2]
			Commission.ready(AdventurerData.BADGE)
	elif what != "house":
		d.badge = "D"
		d.trial = "passed"
		d.won = [0, 2]
		Save.d.quests[AdventurerData.BADGE] = {"state": "done", "n": 0}
	var id: String = {"sickles": "sickles", "three": "sickles", "agda": "agda", "fitch": "fitch", "osgood": "osgood", "osgood2": "osgood", "osgood3": "osgood", "hay": "hay", "fold": "fold", "trough": "trough", "flour": "flour", "oil": "oil", "cloth": "cloth", "clear": "hole", "carry": "flasks", "hive": "hive", "corwen": "corwen", "wenzel": "wenzel", "roswitha": "roswitha", "iron": "iron", "beats": "beats", "heap": "heap", "deaf": "deaf", "deaf_end": "deaf", "high": "spikes", "ember": "ember", "iceblock": "iceblock"}.get(what, "")
	if what in ["heap", "high", "choose", "group", "sickles", "three", "tended", "night"]:
		d.badge = "C"
		d.done = {"hole": [4, 0], "deaf": [1, 0]}
		d.hunts = {"deaf": "alive"}
	if what in ["deaf", "deaf_end", "rise"]: d.done = {"hole": [4, 0]}
	if what == "rise":
		take("deaf")
		d.mine.deaf.how = "alive"
		d.hunts = {"deaf": "alive"}
		_back("deaf")
	if what in ["heap", "high", "group"]:
		found("brida", "Trial")
		Purse._d().coins = maxi(Purse.coins(), 300)
	if what in ["osgood2", "osgood3"]: d.done.osgood = [int(what[-1]) - 1, -9]
	if id == "fitch": Purse._d().coins = maxi(Purse.coins(), 60)
	if id != "": take(id)
	if what == "rope":
		take("wenzel")
		d.rope = true
		_back("wenzel")
	if what == "told":
		d.ros = "told"
		d.ros_at = -9e9
	if what == "rimenight":
		world.enter_zone("rime", sq([109.5, 19.6]))
		if not Daytime.dark_out(): Daytime._pass(Daytime.until(DaytimeData.NIGHT + 60))
		return
	if what == "night":
		d.hunts.sickles = "alive"      # (only the ordinary ones)
		world.enter_zone(SickleData.ZONE, sq([78.4, 183.0]))
		if not Daytime.dark_out(): Daytime._pass(Daytime.until(DaytimeData.NIGHT + 60))
		return
	if what == "tended":
		d.hunts.sickles = "alive"
		world.enter_zone(SickleData.ZONE, sq([58, 198.4]))
		if not Daytime.dark_out(): Daytime._pass(Daytime.until(DaytimeData.NIGHT + 60))
		Run.P.hp = Run.P.max * .4
		return
	if what == "house": return world.enter_zone("capgate", Vector2(2025, 3520))
	if what in ["trial", "badge"]: return world.enter_zone(AdventurerData.PIT, sq([15, 19]))
	if job(id).get("kind", "") == "hunt":
		if id == "deaf": return _to_her(world, what)
		if what == "three":
			world.enter_zone(SickleData.ZONE, sq(SickleData.FIRE) + Vector2(-60, 90))
			if not Daytime.dark_out(): Daytime._pass(Daytime.until(DaytimeData.NIGHT + 60))
			return
		if job(id).has("met") and not Save.d.beasts.has(job(id).met): Bestiary._open(job(id).met, job(id).zone)
		for k in ["hunts"]: d.erase(k)
		var from := sq(Hunts.place(id).trail[0])
		world.enter_zone(job(id).zone, from)
		Run.P.position = _free(from + Vector2(0, 70), 16)
		return
	if job(id).get("kind", "") == "escort":
		if id == "oil" and not Flow.over(): Save.d.flow = {"state": "done", "end": "held", "led": [[0, "gate"], [1, "sand"], [2, "crust"]]}
		var from := sq(EscortData.CARTS[id].way[0])
		world.enter_zone(job(id).zone, from)
		Run.P.position = _free(from + Vector2(90, 60), 16)
		return
	if job(id).get("kind", "") == "alive":
		if id == "hay" and not Flow.over(): Save.d.flow = {"state": "done", "end": "held", "led": [[0, "gate"], [1, "sand"], [2, "crust"]]}
		if id == "hay" and Troubles.state("dryfield") == null: Save.d.troubles.dryfield = {"state": "done", "at": 0.0, "el": "water", "fit": "perfect", "look": "", "by": "you"}
		var to := sq(CageData.JOBS[id].cage).lerp(sq(CageData.JOBS[id].at), .4) + Vector2(0, 150)
		world.enter_zone(job(id).zone, to)
		Run.P.position = _free(to, 16)
		return
	if HuntData.LOADS.has(id):
		var by := sq(HuntData.LOADS[id].at)
		world.enter_zone(HuntData.LOADS[id].zone, by)
		Run.P.position = _free(by + Vector2(0, 60), 16)
		return
	if id == "" or job(id).kind == "carry": return world.enter_zone(AdventurerData.HALL, sq([12.5, 6]))
	if id == "agda" and not Daytime.dark_out(): Daytime._pass(Daytime.until(DaytimeData.NIGHT + 60))
	var at := sq(where(id).rims[0]) + Vector2(0, -210) if where(id).has("rims") else sq(where(id).at if where(id).has("at") else where(id).to if where(id).has("to") else job(id).rag)
	world.enter_zone(where(id).zone, at)
	Run.P.position = _free(at + Vector2(0, {"wenzel": 130, "roswitha": 130, "agda": 300, "fitch": 40, "osgood": -330 if where(id).zone == "marsh" else -260 if where(id).zone == "quarry" else 0}.get(id, 380)), 16)


static func _to_her(world: GameWorld, what: String) -> void:
	_d().erase("hunts")
	world.enter_zone("quarry", sq([128.2, 57.0]))
	if what != "deaf_end" or not Deaf.on(): return
	Deaf._go()
	var W := Hunts.w
	W.part = 2
	W.broken = true
	W.e.position = sq(DeafData.MIDDLE)
	W.e.hp = W.e.max * DeafData.PARTS[2]
	Deaf._spent()

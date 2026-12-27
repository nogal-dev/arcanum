class_name Spill
## "The great night" (v0.137, docs/zona-ceniza-misiones.md §5; places and numbers in SpillData, words in SpillWords, who says what in
## SpillTalk, how it looks in SpillArt). The river of lava leaves its bed and comes down the valley, and it can't be stopped: only held a
## while where it comes out, sent one way or the other at the fork, and told to those who sleep in its way. If both peoples know each other's
## names, there is one more thing: the drain, a long way off, that takes many hands. And the day before, Bryn asks you for something.
##
## Save.d.spill: state "" / "tell" (the morning after: somebody has something for you) / "done"; begun: there has been a night, and it wasn't
## seen through; bryn "" / "yes" / "no" / "letter"; end "" / "drain" / "camp" / "farm": what it took; way: the bed it went down; head: how far
## it got; deal: Bryn's, kept; drained: the drain is clear (the city of fire will know); saved, dead, whistled, back: what came of it.

## {world, zone, ph "" / "night" / "ends" / "morn", how "house" / "drain", t, head, way, skin, holds, hold, rest, heaps, bank, work, woke, saved, each, wall,
## pool, cold, dig, imps, bark, told, scene, ...}
static var w := {}
static var _next := ""
static var _full = null
## What goes on from where it was when you fall in the middle of it.
static var _resume := {}
static var _img := {}
static var _ends := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * SpillData.T
static func _is() -> bool: return Save.d.get("spill") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("spill")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.spill = {}
	Save.d.spill.merge({"state": "", "begun": false, "bryn": "", "end": "", "way": "farm", "head": 0.0, "deal": false, "drained": false, "saved": [], "dead": [], "whistled": false, "back": ""})
	_full = Save.d.spill
	return Save.d.spill
static func _of(k: String, none: Variant) -> Variant: return Save.d.spill.get(k, none) if _is() else none
static func state() -> String: return _of("state", "")
static func end() -> String: return _of("end", "")
static func over() -> bool: return end() != ""
static func bryn() -> String: return _of("bryn", "")
static func deal() -> bool: return _of("deal", false)
static func dead(id: String) -> bool: return _of("dead", []).has(id)
## The place it took, if it took one ("farm" / "camp").
static func lost(side: String) -> bool: return end() == side
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func mode() -> String: return w.ph if on() and w.ph != "morn" else ""
static func night() -> bool: return on() and w.ph == "night"
static func dark() -> bool: return on() and w.ph in ["night", "ends"]
static func taken(zone_id: String) -> bool: return zone_id == SpillData.ZONE and _next != ""
static func map() -> Dictionary: return w.zone.map.ash.spill


## Aldous has told you his story and had his wages, and nothing else in the valley is half done.
static func offered() -> bool: return not over() and Smoke.state() == "done" and Flow.over()
static func half() -> bool:
	return not Flow.state() in ["", "done"] or not Herd.state() in ["", "done"] or not Spout.state() in ["", "done"] or not Favour.state() in ["", "done"]
static func can_drain() -> bool: return Favour.together() and Favour.met()
## Bryn has something to ask, and hasn't yet.
static func bryn_waits() -> bool: return offered() and not half() and bryn() == "" and Smoke.letter() != "bryn" and not Favour.razed()
static func helps() -> bool: return bryn() == "letter" or Smoke.letter() == "bryn"


# ---------------------------------------------------------------- laying it out

## Before the zone is built: under the black there is nothing left to stand in your way.
static func on_map(m: Dictionary) -> void:
	if String(m.get("name", "")) != SpillData.ZONE or not end() in ["camp", "farm"] or not m.get("ash", {}).has("spill"): return
	var q: Array = m.ash.spill.pools[end()]
	var c := Vector2(q[0], q[1])
	for k in ["circles", "rects", "turned"]:
		if not m.has(k): continue
		m[k] = m[k].filter(func(o): return (Vector2(o[0], o[1]) if k != "rects" else Vector2(o[0] + o[2] / 2.0, o[1] + o[3] / 2.0)).distance_to(c) > q[2])


## Is this in what it covered?
static func under(p: Vector2) -> bool:
	if not end() in ["camp", "farm"] or not on(): return false
	var q: Array = map().pools[end()]
	return p.distance_to(Vector2(q[0], q[1])) < q[2]


## (Troubles, TroubleLayer) A place of somebody's that the lava has got to, on the night itself and for good.
static func has_had(d: Dictionary) -> bool:
	if d.zone != SpillData.ZONE or not on() or w.pool <= 0: return false
	var q: Array = map().pools[w.way]
	return Vector2(d.x, d.y).distance_to(Vector2(q[0], q[1])) < w.pool * SpillData.T + 40


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	var what := _next
	_next = ""
	if zone.id != SpillData.ZONE or not zone.map.has("ash") or not zone.map.ash.has("spill"): return
	w = {"world": world, "zone": zone, "ph": what, "how": "house", "t": 0.0, "head": 0.0, "way": "farm", "skin": 0.0, "holds": 0, "hold": 0.0, "rest": 0.0, "heaps": [], "bank": {"side": "", "k": 0.0, "el": ""},
		"work": {}, "woke": {"farm": false, "camp": false}, "rang": {}, "saved": {"farm": [], "camp": []}, "each": {"farm": 0.0, "camp": 0.0}, "wall": -1.0, "pool": 0.0, "cold": 1.0, "past": false, "whistled": false,
		"dig": {}, "imps": 9.0, "bark": 4.0, "i": 0, "told": {}, "scene": [], "say_t": 0.0, "since": 0.0, "said": {}, "shake": 0.0, "stands": [], "walls": [], "climbs": 0.0, "over": 0, "in_hand": null, "flash": {}}
	match what:
		"house", "drain": _night(what)
		"morn": _morning()
	if over() and w.ph != "night": _lie()
	for id in SpillData.FARM_AT.keys() + SpillData.FOLK.camp:
		var h = home(id)
		if h != null and Run.people.has(id): Run.people[id].at = h
	SpillArt.lay(zone)


## As it lies for good.
static func _lie() -> void:
	var d := _d()
	w.way = d.way
	w.head = d.head
	w.cold = 1.0
	if d.end == "drain": return
	w.pool = map().pools[d.end][2] / SpillData.T
	_swallow()
	var q: Array = map().pools[d.end]
	for n in w.zone.get_children():
		if n is StaticBody2D and n.position != Vector2.ZERO and n.position.distance_to(Vector2(q[0], q[1])) < q[2]: n.queue_free()


## The houses it has got to: their walls, their roofs, their fences.
static func _swallow() -> void:
	var n: Node = w.zone.get_node_or_null("Settle")
	if n == null: return
	var q: Array = map().pools[w.way]
	var c := Vector2(q[0], q[1])
	for o in n.get_children():
		if o.has_meta("piece") and o.get_meta("piece").distance_to(c) < w.pool * SpillData.T + 20: Settle.drop_piece(n, o.get_meta("piece"))


## Where it is after so many squares, down one bed or the other.
static func at(s: float, way := "") -> Vector2:
	if way == "": way = w.way
	var q: Array = map().ways[way]
	if not _ends.has(way):
		var l := PackedFloat32Array([0.0])
		for k in range(2, q.size(), 2): l.append(l[-1] + Vector2(q[k] - q[k - 2], q[k + 1] - q[k - 1]).length() / SpillData.T)
		_ends[way] = l
	var L: PackedFloat32Array = _ends[way]
	var i := clampi(L.bsearch(s), 1, L.size() - 1)
	var a := Vector2(q[i * 2 - 2], q[i * 2 - 1])
	return a.lerp(Vector2(q[i * 2], q[i * 2 + 1]), clampf((s - L[i - 1]) / maxf(L[i] - L[i - 1], .001), 0, 1))
static func along(s: float, way := "") -> Vector2: return (at(s + .4, way) - at(s - .4, way)).normalized()
static func long(way := "") -> float: return map().long[w.way if way == "" else way]
static func left() -> float: return long() - w.head


## (Zone.in_lava) Are you in it?
static func burns(zone: Zone, p: Vector2) -> bool:
	if not on() or w.zone != zone or w.cold >= .6 or w.head <= 0: return false
	if w.pool > 0:
		var q: Array = map().pools[w.way]
		if p.distance_to(Vector2(q[0], q[1])) < (w.pool - .3) * SpillData.T: return true
	var box: Array = map().box
	var u := (p - Vector2(box[0], box[1])) / Vector2(box[2], box[3])
	if u.x <= 0 or u.y <= 0 or u.x >= 1 or u.y >= 1: return false
	if not _img.has(w.way): _img[w.way] = (load("res://assets/cinder/spill-%s.png" % w.way) as Texture2D).get_image()
	var im: Image = _img[w.way]
	var c := im.get_pixel(int(u.x * im.get_width()), int(u.y * im.get_height()))
	var s: float = c.r8 + c.g8 / 256.0
	return c.b * 10 < SpillData.WIDE / 2 - .2 and s < w.head - .4


# ---------------------------------------------------------------- it begins

static func start(how: String) -> void:
	_resume = {}
	var d := _d()
	if helps(): d.bryn = "letter"
	d.begun = true
	if not Save.d.quests.has(SpillData.QUEST): Commission.start(SpillData.QUEST)
	People.add("aldous", "spill")
	_enter(how, sq(SpillData.YOU if how == "house" else SpillData.DRAIN_YOU))


static func _enter(what: String, p: Vector2) -> void:
	_next = what
	((Smoke.w if w.is_empty() else w).world as GameWorld).enter_zone(SpillData.ZONE, p)
	Run.fade = 2.4


const KEEPS := ["how", "head", "way", "skin", "holds", "heaps", "bank", "woke", "rang", "saved", "each", "wall", "past", "whistled", "dig", "t"]

static func _night(how: String) -> void:
	w.ph = "night"
	w.how = how
	w.cold = 0.0
	w.head = SpillData.FROM
	if how == "drain":
		w.dig = {"k": 0.0, "cool": 0.0, "foes": SpillData.FIRST, "wave": 0, "half": false, "far": false}
		w.woke = {"farm": true, "camp": true}
	if not _resume.is_empty():
		for k in KEEPS: w[k] = _resume[k]
		w.head = minf(w.head + SpillData.BACK_AGAIN, _stop() - .5)
		_resume = {}
	else:
		w.title = SpillWords.TITLE if how == "house" else SpillWords.TITLE_DRAIN
		Run.toast(T(SpillWords.BEGINS), Color("#ff9a6a"))
		Run.shake = maxf(Run.shake, .4)
		Sound.play("groan", null, 0, .5)
	_stand("neck", sq(SpillData.NECK), SpillData.NECK_R)
	for side in SpillData.MOUTHS: _stand("mouth-" + side, sq(SpillData.MOUTHS[side]), 1.9)
	_stand("bed", Vector2(-9000, -9000), .8)
	if how == "drain":
		_stand("rock", sq(SpillData.ROCK), SpillData.ROCK_R)
		for id in SpillData.DIG:
			if dead(id) or id == "bryn" and _d().bryn != "letter": continue
			var q: Array = SpillData.DIG[id]
			var m := _put(id, sq(q), SpillData.LEVEL)
			m.look = deg_to_rad(q[2])
			m.brave = SpillData.BRAVE[id]
			m.lasts = SpillData.LASTS
			m.holds = "pick"
		var a := _put("aldous", sq(SpillData.ALDOUS))
		a.look = deg_to_rad(SpillData.ALDOUS[2])
		a.prized = true
		if w.dig.k <= 0: _speaks(SpillWords.D_BEGINS)
	elif _d().bryn == "letter": _put("bryn", sq(SpillData.BRYN_NECK)).prized = true
	elif _d().bryn == "yes": _put("bryn", sq(SpillData.BRYN_FORK)).prized = true
	for side in ["farm", "camp"]: if w.woke[side]: _wakes(side)
	Sight.night = true
	Sight.lamps = _lights
	Night.faint = _glows
	Night.lay(w.zone)


static func _stand(what: String, p: Vector2, r: float) -> void: w.stands.append(Spire._stand_in(w.world, p, r, "spill-" + what))
static func _put(id: String, p: Vector2, lvl := 3) -> Mate:
	if Mates.by(id) != null: return Mates.by(id)
	var m := Mates.add(w.world, Mate.make(id, p, Mate.pic(id, ""), lvl))
	m.busy = true
	Run.people[id].at = p
	return m


## What gives light: windows once they are awake, the camp's fire, the lamp by the drain; and the lava itself, as far as you can see it.
static func _lights() -> Array:
	var out := []
	if w.get("ph", "") == "": return out
	var fl := 1 + .05 * sin(Run.time * 9)
	if w.woke.farm and w.pool <= 0: out.append([sq([27.0, 52.4]), 330.0, .9 * fl, null, "#ffd9a0"])
	if w.woke.camp and w.pool <= 0: out.append([sq([81.6, 27.4]), 330.0, .9 * fl, null, "#ffc070"])
	if w.how == "drain": out.append([sq([222.4, 90.0]), 420.0, 1.0 * fl, null, "#ffd9a0"])
	return out
static func _glows() -> Array:
	var out := []
	if w.get("ph", "") == "": return out
	var P := Run.P.position
	var hot: float = 1 - w.cold
	if hot > .05:
		var s := 2.0
		while s < w.head + 3:
			var q := at(minf(s, w.head))
			if q.distance_to(P) < 1250: out.append([q, 430.0, .95 * hot, null, "#ff8a3c"])
			s += 6.0
		if w.pool > 0: out.append([Vector2(map().pools[w.way][0], map().pools[w.way][1]), 380 + w.pool * 40, hot, null, "#ff8a3c"])
	for q in SpillData.GLOWS: if sq(q).distance_to(P) < 1500: out.append([sq(q), 460.0, .9, null, "#ff8a3c"])
	for q in [sq(SpillData.WHEEL), sq(SpillData.WAKES.farm), sq(SpillData.WAKES.camp)]: if q.distance_to(P) < 1200: out.append([q, 130.0, .5, null, "#c9d4ff"])
	if w.dig.has("k") and w.dig.cool < 6: out.append([sq(SpillData.ROCK), 170.0, .8, null, "#ff6a3c"])
	return out


# ---------------------------------------------------------------- your magic

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("spill-")


static func hit(e: Enemy, el: String, form: String) -> void:
	if not night(): return
	var held: bool = form in SpireData.HELD_FORMS
	if Run.time - float(w.told.get(e.trouble, -9.0)) < (.18 if held else .1): return
	w.told[e.trouble] = Run.time
	var what := e.trouble.trim_prefix("spill-")
	w.flash[what] = Run.time
	if what == "rock": cool(el, held)
	elif what == "bed":
		if el in SpillData.MAKES: _heaps_up(e.get_meta("s", 0.0), el, .06 if held else SpillData.HIT)
		else: _say(el, SpillWords.TELL.get(el, SpillWords.FORK_TELL[el]), e.position, el)
	elif what == "neck":
		if not SpillData.COOLS.has(el): return _say(el, SpillWords.TELL[el], e.position, el)
		if _hardens(): skin(SpillData.HELD if held else SpillData.COOLS[el], e.position)
	else:
		_say("f" + el, SpillWords.FORK_TELL[el], e.position, el)
		if el in SpillData.MAKES: bank(what.trim_prefix("mouth-"), el, .06 if held else SpillData.HIT)


static func _say(what: String, s: String, p: Vector2, el := "") -> void:
	if Run.time - float(w.told.get("say:" + what, -99.0)) < 7: return
	w.told["say:" + what] = Run.time
	Run.txt(p.x, p.y - 60, T(s), Color(MagicData.ELEMENTS[el].c) if el != "" else Color("#e8dcc0"), true, 3.2)


## Can it be made to stop just now?
static func _hardens() -> bool:
	if w.hold > 0: return false
	if w.rest <= 0: return true
	_say("again", SpillWords.AGAIN, sq(SpillData.NECK))
	return false
static func skin(by: float, _p: Vector2) -> void:
	w.skin += by
	if w.skin < 1: return
	var n: int = w.holds
	w.holds += 1
	hold(SpillData.HOLDS[n] if n < SpillData.HOLDS.size() else maxf(3.0, SpillData.HOLDS[-1] - 2.0 * (n - SpillData.HOLDS.size() + 1)))


static func hold(secs: float) -> void:
	w.skin = 0.0
	w.hold = secs * (SpillData.BRYN_HELPS if w.how == "house" and _d().bryn == "letter" else 1.0)
	w.piped = false
	w.held_for = w.hold
	var p := sq(SpillData.NECK)
	Run.txt(p.x, p.y - 80, T(SpillWords.HELD_SAY), "#cfe8b0", true, 3.0)
	Run.ring(p.x, p.y, 150, Color("#e8e0d8"), .7)
	Sound.play("fizzle", p, 2, .7)


static func _breaks() -> void:
	w.rest = SpillData.REST
	var p := sq(SpillData.NECK)
	Run.shake = maxf(Run.shake, .3)
	Run.toast(T(SpillWords.BREAKS), Color("#ff9a6a"))
	Sound.play("hit_fire", null, -2, .5)
	Run.ring(p.x, p.y, 170, Color("#ff8a3c"), .6)
	if Run.P.position.distance_to(p) < 800: _imps(p)


## A bank across one of the two mouths: it goes down the other.
static func bank(side: String, el: String, by: float) -> void:
	if w.past: return _say("late", SpillWords.LATE, sq(SpillData.WHEEL))
	var b: Dictionary = w.bank
	if b.side != side:
		b.side = side
		b.k = 0.0
	b.el = el
	b.k = minf(1, b.k + by)
	Run.ring(sq(SpillData.MOUTHS[side]).x, sq(SpillData.MOUTHS[side]).y, 60, Color(MagicData.ELEMENTS[el].c), .3)
	if b.k >= 1: _send("camp" if side == "farm" else "farm")


static func _send(way: String) -> void:
	if w.way == way or w.past: return
	w.way = way
	w.turned = w.t
	Run.toast(T(SpillWords.TURNED[way]), Color("#ffcf8a"))
	Sound.play("creak", sq(SpillData.WHEEL), 2, .6)


## The stone that everything leans on: cool, they can touch it.
static func cool(el: String, held := false, whole := false) -> void:
	_say("r" + el, SpillWords.ROCK_TELL.get(el, SpillWords.D_BEGINS[2][1]) if not SpillData.COOL_HIT.has(el) else HISS, sq(SpillData.ROCK), el)
	if not SpillData.COOL_HIT.has(el):
		if el in ["fire", "lightning"]: w.dig.cool = maxf(0, w.dig.cool - 3)
		return
	w.dig.cool = minf(SpillData.COOL_MOST, w.dig.cool + (SpillData.HIDE_COOLS if whole else SpillData.COOL_HIT[el] * (.3 if held else 1.0)))
const HISS := SpillWords.COOLED


## The same rule as with the small one (Flow): a wall anywhere across the bed holds it. But this one comes higher than the banks, and is
## over it in a moment; only the neck, between its rocks, can hold it. s: where along its way.
static func _heaps_up(s: float, el: String, by: float) -> void:
	var q = null
	for k in w.walls: if absf(k.s - s) < FlowData.APART: q = k
	if q == null:
		q = {"s": s, "k": 0.0, "el": el}
		w.walls.append(q)
	q.k = minf(1, q.k + by)
	Run.ring(at(q.s).x, at(q.s).y, 50, Color(MagicData.ELEMENTS[el].c), .35)
## The stretch of its way still dry that is nearest to there, if it is in the bed: -1, none.
static func _bed_at(p: Vector2, most := 2.6) -> float:
	for q in [SpillData.NECK] + SpillData.MOUTHS.values(): if p.distance_to(sq(q)) < 3.4 * SpillData.T: return -1.0
	var best := -1.0
	var d := most * SpillData.T
	for i in int((long() - w.head) / .5):
		var s: float = w.head + 1.0 + i * .5
		var k := at(s).distance_to(p)
		if k < d:
			d = k
			best = s
	return best
static func _aims() -> void:
	var e = null
	for o in w.stands: if is_instance_valid(o) and o.trouble == "spill-bed": e = o
	if e == null: return
	var aim: Vector2 = w.world.test_input.get("aim", Run.P.aim)
	var s := _bed_at(Run.P.position + (aim - Run.P.position).limit_length(480))
	e.position = at(s) if s > 0 else Vector2(-9000, -9000)
	e.set_meta("s", s)
	e.hx = e.position.x
	e.hy = e.position.y
## Against one of them: true while it holds.
static func _climbs(dt: float) -> bool:
	for q in w.walls:
		if w.head < q.s - .5 or q.s < w.head - 1.5: continue
		if w.climbs <= 0:
			w.climbs = SpillData.OVER_IN * q.k * pow(FlowData.SOONER, w.over)
			w.over += 1
			if q.s > AshSecretData.PASSES and q.s < AshSecretData.PASSES + SpillData.BY_BANK: AshSecrets.breaks()      # (it swells against that thin bank, and goes through)
		w.climbs -= dt
		if w.climbs > 0: return true
		w.climbs = 0.0
		w.walls = w.walls.filter(func(o): return not is_same(o, q))
		if Run.P.position.distance_to(at(q.s)) < 900: _say("over", SpillWords.OVER, at(q.s))
		Sound.play("hit_fire", at(q.s), 0, .6)
		return false
	return false


## (Conjure) What answers this element from here: {} or {what, p, name, kind}.
static func answers(el: String, verb: String) -> Dictionary:
	if not night(): return {}
	var P := Run.P.position
	var r: float = TroubleData.CONJURE.reach
	if P.distance_to(sq(SpillData.NECK)) < r + 60 and w.hold <= 0 and w.rest <= 0 and (verb == "create" and SpillData.COOLS.has(el) or verb == "absorb" and el == "fire"): return {"what": "neck", "p": sq(SpillData.NECK), "name": SpillWords.HERE_NECK}
	if verb != "create": return {}
	if w.how == "drain" and P.distance_to(sq(SpillData.ROCK)) < r and SpillData.COOL_HIT.has(el): return {"what": "rock", "p": sq(SpillData.ROCK), "name": SpillWords.HERE_ROCK}
	if w.past or not el in SpillData.MAKES: return {}
	var best := {}
	for side in SpillData.MOUTHS:
		var d := P.distance_to(sq(SpillData.MOUTHS[side]))
		if d < r + 40 and (best.is_empty() or d < best.d): best = {"what": side, "p": sq(SpillData.MOUTHS[side]), "name": SpillWords.HERE_FORK, "d": d}
	if not best.is_empty(): return best
	var s := _bed_at(P, r / SpillData.T)
	return {"what": "bed:%.1f" % s, "p": at(s), "name": FlowWords.HERE_BED} if s > 0 else {}
static func conjure(el: String, verb: String, what: String) -> void:
	var note := "spill:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	if not night(): return
	match what:
		"neck": if _hardens(): skin(1.0, sq(SpillData.NECK))
		"rock": cool(el, false, true)
		_:
			if what.begins_with("bed:"): _heaps_up(float(what.trim_prefix("bed:")), el, 1.0)
			else: bank(what, el, 1.0)


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not night() or Grip.busy() or not w.work.is_empty(): return ""
	if not w.past and p.distance_to(sq(SpillData.WHEEL)) < 84: return "spill:wheel"
	for i in SpillData.HEAPS.size(): if not w.heaps.has(i) and w.hold <= 0 and p.distance_to(sq(SpillData.HEAPS[i])) < 96: return "spill:heap%d" % i
	for side in SpillData.WAKES: if not w.woke[side] and w.pool <= 0 and p.distance_to(sq(SpillData.WAKES[side])) < 84: return "spill:" + side
	if w.how == "drain" and p.distance_to(sq(SpillData.HIDES)) < 84: return "spill:hide"
	return ""
static func prompt(what: String) -> String:
	match what:
		"spill:wheel": return SpillWords.P_WHEEL
		"spill:farm": return SpillWords.P_BELL
		"spill:camp": return SpillWords.P_HORN
		"spill:hide": return SpillWords.P_HIDE
	return SpillWords.P_HEAP


static func use(what: String) -> void:
	match what:
		"spill:farm": wake("farm")
		"spill:camp": wake("camp")
		"spill:hide": _lift()
		_:
			w.work = {"what": what, "t": 0.0, "p": Run.P.position, "secs": SpillData.TURNS if what == "spill:wheel" else SpillData.HEAP_SECS}
			Sound.play("creak", Run.P.position, 0, .7)


## With your hands, for as long as you stay at it.
static func _work(dt: float) -> void:
	var k: Dictionary = w.work
	if Run.P.position.distance_to(k.p) > 34 or k.what == "spill:wheel" and w.past:
		w.work = {}
		return
	k.t += dt
	if int(k.t * 2) != int((k.t - dt) * 2): Sound.play("creak", Run.P.position, -2, .7 + k.t * .1)
	if k.t < k.secs: return
	w.work = {}
	if k.what == "spill:wheel":
		w.bank = {"side": "", "k": 0.0, "el": ""}
		_send("camp" if w.way == "farm" else "farm")
	elif w.hold <= 0: _heap(int(k.what.right(1)))


static func _heap(i: int) -> void:
	w.heaps.append(i)
	w.rest = 0.0
	Run.shake = maxf(Run.shake, .3)
	Sound.play("hit_earth", sq(SpillData.HEAPS[i]), 3, .6)
	hold(SpillData.HEAP_HOLD)


static func _lift() -> void:
	var k := Grip.add_rock(Run.P.position, 13.0, 1)
	k.draw = func(ci: CanvasItem, p: Vector2, size: float) -> void: SpillArt.hide_of(ci, p, size, (Run.P.aim - Run.P.position).angle())
	k.place = _put_down
	k.prompt = func() -> String: return SpillWords.P_LAY if on() and Run.P.position.distance_to(sq(SpillData.ROCK)) < 150 else ""
	k.dropped = func() -> void: w.in_hand = null
	w.in_hand = k
	Grip.target = {"what": "carry", "rock": k}
	Grip.press()
static func _put_down() -> void:
	if Run.P.position.distance_to(sq(SpillData.ROCK)) >= 150: return
	Grip.drop_rock(w.in_hand)
	w.in_hand = null
	cool("water", false, true)
	Sound.play("fizzle", sq(SpillData.ROCK), 2, .8)


# ---------------------------------------------------------------- those who sleep in its way

static func wake(side: String, whistle := false) -> void:
	if w.woke[side]: return
	w.woke[side] = true
	if whistle: w.whistled = true
	else:
		w.rang[side] = w.t
		Run.toast(T(SpillWords.WOKEN[side]), Color("#ffe0a0"))
		Sound.play("bell", sq(SpillData.WAKES[side]), 2, 1.1 if side == "farm" else .5)
		Run.ring(sq(SpillData.WAKES[side]).x, sq(SpillData.WAKES[side]).y, 200, Color("#ffe0a0"), .8)
	_wakes(side)


static func _wakes(side: String) -> void:
	var i := 0
	for id in SpillData.FOLK[side]:
		if dead(id) or Mates.by(id) != null: continue      # (up at the drain)
		var m := _put(id, sq(SpillData.HOUSE[side][i % SpillData.HOUSE[side].size()]))
		m.prized = true
		w["trip:" + id] = {"n": i, "out": true, "wait": .4 * i}
		i += 1


## They carry out what they have, one thing after another; when it is upon them, they leave it.
static func _hauls(dt: float) -> void:
	for side in ["farm", "camp"]:
		if not w.woke[side]: continue
		var near_: bool = w.past and w.way == side and left() < 7.0 * (1.0 if side == "camp" else 1.6) or w.whistled and side == "camp" and not w.rang.has("camp")
		if near_ and not w.told.has("nearly:" + side):
			w.told["nearly:" + side] = Run.time
			if w.pool <= 0 and Run.P.position.distance_to(sq(SpillData.WAKES[side])) < 900: Run.toast(T(SpillWords.NEARLY), Color("#ff9a6a"))
		var who: Array = SpillData.FOLK[side].filter(func(id): return w.has("trip:" + id) and Mates.by(id) != null)
		for id in who:
			var m := Mates.by(id)
			var k: Dictionary = w["trip:" + id]
			var to := sq(SpillData.SAFE[side]) + Vector2(34 * (k.n - 1.5), 26 * (k.n % 2)) if near_ else sq(SpillData.PILE[side]) + Vector2(30 * k.n - 40, 24 * (k.n % 2)) if k.out else sq(SpillData.HOUSE[side][k.n % SpillData.HOUSE[side].size()])
			if m.position.distance_to(to) > 26: Sinking._go(m, to, 100.0 if near_ else 9999.0)
			elif not near_:
				k.wait -= dt
				if k.wait <= 0:
					k.wait = randf_range(.6, 1.6)
					k.out = not k.out
		if near_ or w.saved[side].size() >= SpillData.THINGS[side].size() or not w.rang.has(side) and w.how == "house": continue
		w.each[side] += dt * (SpillData.FEW if w.how == "drain" else 1.0)
		if w.each[side] < SpillData.EACH: continue
		w.each[side] = 0.0
		var what: String = SpillData.THINGS[side][w.saved[side].size()]
		w.saved[side].append(what)
		if w.way == side: Run.toast(T(SpillWords.SAVED[what]), Color("#cfe8b0"))
	w.bark -= dt
	if w.bark > 0: return
	w.bark = randf_range(3.5, 6.0)
	w.i += 1
	for side in ["farm", "camp"]:
		if not w.woke[side] or Run.P.position.distance_to(sq(SpillData.HOUSE[side][0])) > 1000: continue
		var who: Array = SpillData.FOLK[side].filter(func(id): return w.has("trip:" + id) and Mates.by(id) != null)
		if who.is_empty(): continue
		var id: String = who[w.i % who.size()]
		var list: Array = (SpillWords.FARM_SAY if side == "farm" else SpillWords.CAMP_SAY)[id]
		Mates.by(id).say(list[(w.i / who.size()) % list.size()], true)


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.has("title"):
		Run.banner = {"name": T(w.title), "sub": "", "t": 3.6}
		w.erase("title")
	for m in Mates.people(): if mate(m.id) != null: Run.people[m.id].at = m.position
	match w.ph:
		"night":
			if not w.work.is_empty(): _work(dt)
			_runs(dt)
			if w.ph != "night": return
			_hauls(dt)
			_bryn()
			if w.how == "drain": _digs(dt)
			_foes(dt)
		"ends": _over(dt)
		"":
			# (he is waiting for you by the road)
			if bryn_waits() and not w.told.has("call") and w.t > 1.5 and Run.mode == "play" and Run.P.position.distance_to(sq(SpillData.BRYN)) < 420 and Run.fight <= 0:
				w.told.call = Run.time
				Run.bubble = {"who": "bryn", "text": T(SpillWords.R_CALL), "t": 4.0}


## Where it is held up on its way: at the fork (nothing holds it), at the wall, at its end.
static func _stop() -> float: return map().wall if w.way == "farm" and w.head <= map().wall and w.wall != 0 and SpillData.WALLS[Favour.wall()] > 0 else long()


static func _runs(dt: float) -> void:
	w.rest = maxf(0, w.rest - dt)
	w.shake -= dt
	if w.shake <= 0:
		w.shake = randf_range(.6, 1.6)
		Sound.play("hit_earth" if randf() < .6 else "hit_fire", at(w.head), -7, randf_range(1.0, 1.6))
	if w.hold > 0:
		w.hold -= dt
		if Spout.end() == "whistle" and w.hold < SpillData.WHISTLES and w.held_for > SpillData.WHISTLES and not w.piped:
			w.piped = true
			Run.toast(T(SpillWords.WHISTLE), Color("#cfe8ff"))
			Sound.play("canary", null, 0, .5)
		if w.hold <= 0: _breaks()
		return
	w.skin = maxf(0, w.skin - .05 * dt)
	_aims()
	if _climbs(dt): return
	var fork: float = map().fork
	# the whistle of the springs wakes the camp by itself, late
	if w.past and w.way == "camp" and not w.woke.camp and Spout.end() == "whistle" and left() < 11: 
		Run.toast(T(SpillWords.WHISTLE).get_slice(":", 0) + ".", Color("#cfe8ff"))
		Sound.play("canary", null, 0, .5)
		wake("camp", true)
	if not w.past and w.head >= fork - 1.2:
		w.past = true
		w.work = {}
		Run.toast(T(SpillWords.TAKES[w.way]), Color("#ff9a6a"))
		Run.shake = maxf(Run.shake, .25)
	if w.how == "drain" and w.past and not w.told.has("rings") and _secs() < 48:
		w.told.rings = w.t
		w.rang[w.way] = w.t
		Run.toast(T(SpillWords.RINGS[w.way]), Color("#ffb070"))
		Sound.play("bell", null, 0, 1.1 if w.way == "farm" else .5)
	if w.pool > 0: return _fills(dt)
	if w.wall > 0:
		w.wall -= dt
		if w.wall <= 0:
			w.wall = 0.0
			Run.toast(T(SpillWords.WALL_GOES[Favour.wall()]), Color("#ff9a6a"))
			Run.shake = maxf(Run.shake, .4)
			Sound.play("hit_earth", at(w.head), 4, .5)
		return
	w.head += (SpillData.AFTER[w.way] if w.past else SpillData.SPEED) * dt * (AshSecrets.slows(w.way, at(w.head)) if w.past else 1.0)
	if w.way == "farm" and w.wall < 0 and w.head >= map().wall and SpillData.WALLS[Favour.wall()] > 0:
		w.wall = SpillData.WALLS[Favour.wall()]
		Run.toast(T(SpillWords.WALL[Favour.wall()]), Color("#cfe8b0"))
	if w.head < long(): return
	w.head = long()
	w.pool = SpillData.WIDE / 2
	w.saved_n = w.saved[w.way].size()
	Run.shake = maxf(Run.shake, .4)
	Sound.play("hit_fire", at(w.head), 6, .5)
	_loses()


## Seconds until it gets there, as things stand.
static func _secs() -> float:
	var s: float = left() / SpillData.AFTER[w.way] if w.past else (map().fork - w.head) / SpillData.SPEED + (long() - map().fork) / SpillData.AFTER[w.way]
	return s + maxf(0, w.hold) + (maxf(0, w.wall) if w.wall >= 0 else SpillData.WALLS[Favour.wall()] if w.way == "farm" else 0.0)


## Over what was theirs.
static func _loses() -> void:
	var side: String = w.way
	if not w.woke[side]:
		if side == "camp": w.dies = "odger"
		_wakes(side)
		for id in SpillData.FOLK[side]: if Mates.by(id) != null: Mates.by(id).position = sq(SpillData.SAFE[side]) + Vector2(randf_range(-40, 40), randf_range(-30, 30))
		w.woke[side] = true
		w.late = true
		if w.has("dies"): Mates.drop(Mates.by("odger"))
	var K: String = side + ("_late" if w.has("late") or w.whistled and side == "camp" else "")
	if w.has("dies"):
		_d().back = "kid" if Herd.state() == "done" and Herd._d().kid else "sieve"
		K = "dead" if _d().back == "kid" else "dead_sieve"
	w.lost_say = SpillWords.LOST[K]
	if Run.P.position.distance_to(sq(SpillData.SAFE[side])) < 1100: _speaks(w.lost_say)
	if w.how == "drain": Run.toast(T(SpillWords.D_LOST), Color("#ff9a7a"))


static func _fills(dt: float) -> void:
	var r: float = map().pools[w.way][2] / SpillData.T
	w.pool = minf(r, w.pool + (r - SpillData.WIDE / 2) / SpillData.FILLS * dt)
	_swallow()
	if w.pool >= r: _ends_as(w.way)


static func _foes(dt: float) -> void:
	w.imps -= dt
	if w.imps > 0: return
	w.imps = randf_range(SpillData.COMES[0], SpillData.COMES[1])
	var P := Run.P.position
	for p in [at(w.head) + along(w.head) * 60, sq(SpillData.NECK) + Vector2(0, 230)]:
		if P.distance_to(p) < 900: return _imps(p)
static func _imps(p: Vector2) -> void:
	if Run.E.filter(func(e): return e.hp > 0 and e.has_meta("spill")).size() + SpillData.KINDS.size() <= SpillData.MOST: _come(SpillData.KINDS, p)
static func _come(kinds: Array, p: Vector2) -> void:
	for i in kinds.size():
		var e := Enemy.make(kinds[i], p + Vector2(20 * (i % 2), (i - kinds.size() / 2.0 + .5) * 62), int(Rules.zone_levels(SpillData.ZONE)[0]) + 1)
		e.set_meta("spill", true)
		e.aggro = true
		w.world.add_creature(e)
		Run.ring(e.x, e.y, 40, Color("#ff9a4a"), .5)


static func _bryn() -> void:
	if w.how == "drain" or Mates.by("bryn") == null: return
	var m := Mates.by("bryn")
	if _d().bryn == "yes":
		if not w.told.has("bryn") and Run.P.position.distance_to(m.position) < 300:
			w.told.bryn = Run.time
			m.say(SpillWords.B_FORK, true)
		return
	m.still_as = ("pick1" if fmod(w.t, 1.2) < .7 else "pick2") if w.hold > 0 else ""
	if w.hold > 0 and Run.P.position.distance_to(m.position) < 600 and Run.time - float(w.told.get("bryn", -99.0)) > 24:
		w.told.bryn = Run.time
		w.told.bryn_n = int(w.told.get("bryn_n", -1)) + 1
		m.say(SpillWords.B_NECK[w.told.bryn_n % 3], true)


# ---------------------------------------------------------------- the drain

static func diggers() -> Array: return Mates.people().filter(func(m): return SpillData.DIG.has(m.id) and not m.dead)
static func digging(m: Mate) -> bool: return m.standing() and m.position.distance_to(sq(SpillData.DIG[m.id])) < 40 and not _foe_by(m)
static func _foe_by(m: Mate) -> bool: return Run.E.any(func(e): return e.hp > 0 and e.trouble == "" and e.position.distance_to(m.position) < 210)


static func _digs(dt: float) -> void:
	var D: Dictionary = w.dig
	var here := Run.P.position.distance_to(sq(SpillData.ROCK)) < 640
	if here == D.far:
		D.far = not here
		if D.far: Run.toast(T(SpillWords.D_AWAY), Color("#c9b9a4"))
	D.cool = maxf(0, D.cool - dt)
	var talks := _speak(dt)
	var n := 0
	for m in diggers():
		m.home = sq(SpillData.DIG[m.id])
		var busy := digging(m)
		m.busy = busy
		if not busy:
			if not m.mind in ["down", "gone"]: m.still_as = ""
			continue
		n += 1
		m.look = lerp_angle(m.look, (sq(SpillData.ROCK) - m.position).angle(), .2)
		m.still_as = "hidebar" + ("1" if fmod(w.t + hash(m.id) % 10 * .1, 1.3) < .8 else "2")      # (a wet hide on their backs, that night)
	if n > 0 and here and fmod(w.t, .65) < dt: Sound.play("hit_steel", sq(SpillData.ROCK), -10, randf_range(.8, 1.1))
	if w.pool > 0: return
	D.k += n * (1.0 if D.cool > 0 else SpillData.HOT) * (1.0 if here else SpillData.AWAY) / SpillData.DIG_SECS * dt
	if D.k >= .5 and not D.half:
		D.half = true
		Run.toast(T(SpillWords.D_HALF), Color("#ffd9a8"))
		Run.shake = maxf(Run.shake, .3)
	D.foes -= dt
	if D.foes <= 0:
		D.foes = randf_range(SpillData.FOES_EVERY[0], SpillData.FOES_EVERY[1])
		if Run.E.filter(func(e): return e.hp > 0 and e.has_meta("spill")).size() < 6:
			_come(SpillData.FOES[mini(D.wave, SpillData.FOES.size() - 1)], sq(SpillData.FOES_FROM))
			D.wave += 1
			Run.toast(T(SpillWords.D_FOES), Color("#ff9a7a"))
	if not talks and here:
		D.bark = float(D.get("bark", 5.0)) - dt
		if D.bark <= 0:
			D.bark = randf_range(4, 7)
			w.i += 1
			var who: Array = diggers().filter(func(m): return m.standing()) + [Mates.by("aldous")]
			var m: Mate = who[w.i % who.size()]
			m.say(SpillWords.D_SAY[m.id][(w.i / who.size()) % SpillWords.D_SAY[m.id].size()])
	if D.k < 1: return
	_d().drained = true
	Run.shake = 1.0
	Sound.play("hit_earth", sq(SpillData.ROCK), 6, .4)
	Run.toast(T(SpillWords.D_OPEN), Color("#ffd9a8"))
	Run.after(2.6, func(): if on(): Run.toast(T(SpillWords.D_FALLS), Color("#cfe8b0")))
	_speaks(SpillWords.D_LAST if w.pool <= 0 else SpillWords.D_LAST_LATE)
	_ends_as("drain")


## (OpenDoor.dies) Whoever bled too long up there.
static func died(m: Mate) -> bool:
	if not dark() or w.how != "drain": return false
	m.mind = "gone"
	m.dead = true
	var d := _d()
	if not d.dead.has(m.id): d.dead.append(m.id)
	Run.toast(T(SpillWords.DIED).format({"name": T(Quests._npc(m.id).name)}), Color("#c97060"))
	Sound.play("heart", m.position, 4, .5)
	for id in SpillWords.THEY_SEE:
		var o := Mates.by(id)
		if o != null and o.standing():
			o.say(SpillWords.THEY_SEE[id], true)
			break
	Save.save()
	return true
static func calls() -> Array: return Mates.people().filter(func(m): return m.mind == "down" and m.lasts > 0) if night() and w.how == "drain" else []


# ---------------------------------------------------------------- what is said in turn

static func _speaks(list: Array) -> void:
	w.scene = list.duplicate()
	w.say_t = -1.4
static func _speak(dt: float) -> bool:
	w.say_t += dt
	if w.say_t < 0: return true
	while not w.scene.is_empty():
		var q: Array = w.scene.pop_front()
		if dead(q[0]): continue
		var m := Mates.by(q[0])
		if m != null: m.say(q[1], true)
		w.say_t = -(1.5 + T(q[1]).length() * .038)
		return true
	return false


# ---------------------------------------------------------------- it is over

static func _ends_as(what: String) -> void:
	var d := _d()
	d.end = what
	d.way = w.way
	d.head = w.head
	d.saved = [] if what == "drain" else w.saved[what].slice(0, w.get("saved_n", 4))
	d.whistled = w.whistled
	d.deal = what == "camp" and d.bryn == "yes" and not w.rang.has("camp")
	if w.has("dies") and not d.dead.has("odger"): d.dead.append("odger")
	if d.dead.is_empty() == false: Run.fade = maxf(Run.fade, .2)
	d.state = "tell" if what == "drain" or d.deal else "done"
	Save.d.quests[SpillData.QUEST].state = "ready" if d.state == "tell" else "done"
	_deeds(d)
	if d.state == "done":
		Save.d.pinned = Save.d.pinned.filter(func(x): return x != SpillData.QUEST)
		Rules.gain_char_xp(SpillData.XP)
	w.ph = "ends"
	w.since = 0.0
	if w.in_hand != null: Grip.drop_rock(w.in_hand)
	w.in_hand = null
	for e in Run.E.duplicate():
		if e.has_meta("spill"):
			e.no_death = true
			e.hp = 0
	Save.save()


## What you are for it, and what they know.
static func _deeds(d: Dictionary) -> void:
	var z: String = SpillData.ZONE
	match d.end:
		"drain":
			Karma.shift(8)
			Karma.word(z, "good", 6.0)
			for id in ["wenna", "tansy", "wat", "joss", "aldous"]: if not d.dead.has(id): People.add(id, "spill_drain")
			for id in ["bess", "odger", "nell"]: People.add(id, "spill_below")
			if d.bryn == "letter" and not d.dead.has("bryn"): People.add("bryn", "spill_bar")
		"camp", "farm":
			if d.deal:
				Karma.shift(-14 if d.dead.is_empty() else -20)
				People.add("bryn", "spill_deal")
				People.add("tansy", "spill_gone")
			else:
				var late: bool = w.has("late") or w.whistled
				Karma.shift(d.saved.size() if not late else -4 - 6 * d.dead.size())
				if late: Karma.word(z, "bad", 2.0)
				else: Karma.word(z, "good", 1.0 + d.saved.size() * .5)
				var hurt := ["tansy", "joss"] if d.end == "camp" else ["wenna", "wat"]
				for id in hurt: People.add(id, "spill_late" if late else "spill_lost")
				People.add("wenna" if d.end == "camp" else "tansy", "spill_kept")
	if d.dead.has("odger"): People.add("odger", "spill_died")


static func _over(dt: float) -> void:
	w.since += dt
	var talks := _speak(dt)
	w.cold = clampf((w.since - 1.5) / 9.0, 0, 1)
	if w.since > 1.2 and w.dig.has("k"): for m in diggers(): m.still_as = "" if m.standing() else m.still_as
	if w.since < 9 or talks and w.since < 34: return
	dawn()


static func dawn() -> void:
	_resume = {}
	Artifacts.rest()
	var P := Run.P
	P.hp = P.max
	P.mana = P.max_mana
	var k: String = "gone" if deal() else end()
	_enter("morn", sq(SpillData.MORN[k]))
	Run.banner = {"name": T(SpillWords.DAWN[k]), "sub": "", "t": 4.4}


static func _morning() -> void:
	w.ph = "morn"
	if end() != "drain": return
	for id in SpillData.AT_TABLE:
		if dead(id) or id == "bryn" and _d().bryn != "letter" or id == "aldous" and not Smoke.out(): continue
		var m := _put(id, sq(SpillData.AT_TABLE[id]))
		m.prized = true
		m.look = (sq(SpillData.TABLE) - m.position).angle()
		m.still_as = "sit"


## Whoever gives you what there is to give.
static func elder() -> String:
	for id in ["wenna", "tansy", "wat", "joss"]: if not dead(id): return id
	return "bess"


## Whoever you go to for it.
static func payer() -> String: return "aldous" if not over() else "bryn" if deal() else elder()


static func finish(takes := true) -> void:
	var d := _d()
	d.state = "done"
	Save.d.quests[SpillData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != SpillData.QUEST)
	Rules.gain_char_xp(SpillData.XP)
	if d.deal:
		if takes:
			Artifacts.give("iron")
			Purse.gain(SpillData.PURSE, PurseData.PAID)
		else: People.add("bryn", "spill_kept_it")
	else: Artifacts.give("stake")
	Sound.play("learn")
	Save.save()


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != SpillData.ZONE or not dark(): return {}
	if w.ph == "ends":
		_next = "morn"
		return {"zone": zone_id, "x": sq(SpillData.MORN[end()]).x, "y": sq(SpillData.MORN[end()]).y, "say": SpillWords.DAWN["gone" if deal() else end()]}
	if w.pool > 0:      # (it was already on top of them)
		_ends_as(w.way)
		return wake_at(zone_id)
	for k in KEEPS: _resume[k] = w[k]
	_next = w.how
	var p := sq(SpillData.YOU if w.how == "house" else SpillData.DRAIN_YOU)
	return {"zone": zone_id, "x": p.x, "y": p.y, "say": SpillWords.NIGHT_BACK}


## (GameWorld) Nobody leaves in the middle of it; and nobody goes into the Forge until it is over.
static func holds(ex: Dictionary) -> String:
	if mode() != "": return SpillWords.NOT_NOW
	return SpillWords.DOOR_SHUT if Run.zone.id == SpillData.ZONE and String(ex.get("to", "")).begins_with("forge") and not over() and not Save.d.seals.has("embers") else ""


# ---------------------------------------------------------------- the people

static func mate(id: String) -> Mate: return Mates.by(id) if on() and w.ph != "" else null
static func helping(id: String) -> bool: return dark() or absent(id, Run.zone)
static func absent(id: String, zone: Zone) -> bool:
	if not _is(): return false
	if dead(id): return true
	if zone == null or zone.id != SpillData.ZONE:
		return id == "aldous" and dark()
	if dark(): return Mates.by(id) == null and Quests._npc(id).size() > 0
	return deal() and id in SpillData.FOLK.camp


## Where they are from then on.
static func home(id: String) -> Variant:
	if not on(): return null
	if not over(): return sq(SpillData.BRYN) if id == "bryn" and bryn_waits() else null
	match end():
		"camp":
			if deal(): return sq(SpillData.BESS_AT) if id == "bess" else null
			var q = SpillData.NEW_CAMP[new_camp()].get(id)
			return sq(q) if q != null else null
		"farm":
			var q = SpillData.FARM_AT.get(id)
			return sq(q) if q != null else null
	return null
static func new_camp() -> String: return "orchard" if Favour.together() else "road"
## Where the goats are, if not where they were; null when it makes no difference.
static func pen() -> Variant:
	if lost("camp"): return sq(SpillData.PENS[new_camp()])
	return sq(HerdData.PEN) if lost("farm") else null


static func now() -> String:
	var S: Dictionary = SpillWords.STEPS
	if state() == "tell": return S.iron if deal() else S.wenna
	if not night(): return S.ask
	if w.how == "drain": return T(S.dig).format({"n": roundi(w.dig.k * 100)})
	if not w.woke[w.way] and w.past: return T(S.wake).format({"who": T(SpillWords.WHO[w.way])})
	return T(S.goes).format({"who": T(SpillWords.WHO[w.way]), "n": w.saved[w.way].size()}) if w.woke[w.way] else S.up


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(SpillData.QUEST)
	Save.d.spill = {}
	_resume = {}
	Save.d.flow = {"state": "done", "end": "held", "led": [[0, "gate"], [1, "sand"], [2, "crust"]]}
	Save.d.herd = {"state": "done", "end": "all", "out": [0, 1, 2, 3, 4, 5], "kid": true}
	Save.d.troubles.dryfield = {"state": "done", "at": Save.d.played, "el": "water", "fit": "perfect", "look": "", "by": "you"}
	Save.d.favour = {"pick": "wall", "state": "done", "how": "together", "met": "yes"} if what in ["drain", "table", "ask"] else {"pick": "wall", "state": "done", "how": "hand", "parts": range(6).map(func(_i): return [1.0, "stone"])}
	Run.trouble = {}
	for id in ["stake", "iron"]:
		if Save.d.get("artifacts") is Dictionary:
			Save.d.artifacts.have.erase(id)
			Save.d.artifacts.worn.erase(id)
	Smoke._d().merge({"state": "done", "post": true, "out": what in ["drain", "table", "ask", "camp", "farm"]}, true)
	if Smoke._d().letter == "bryn": Smoke._d().letter = ""
	var d := _d()
	var at_: Array = [110.0, 68.0]
	match what:
		"ask":
			d.bryn = "no"
			at_ = [SmokeData.UP[0], SmokeData.UP[1]]
		"house", "drain":
			d.begun = true
			d.bryn = "no"
			Commission.start(SpillData.QUEST)
			_next = what
			at_ = SpillData.YOU if what == "house" else SpillData.DRAIN_YOU
		"table", "camp", "farm", "gone":
			d.end = "drain" if what == "table" else "camp" if what == "gone" else what
			d.way = "farm" if what == "farm" else "camp"
			d.head = 60.0 if what == "table" else (154.76 if what == "farm" else 106.52)
			d.bryn = "yes" if what == "gone" else "no"
			d.deal = what == "gone"
			d.drained = what == "table"
			d.dead = ["odger"] if what == "gone" else []
			d.saved = SpillData.THINGS[what].slice(0, 3) if what in ["camp", "farm"] else []
			d.state = "tell" if what in ["table", "gone"] else "done"
			Commission.start(SpillData.QUEST)
			Save.d.quests[SpillData.QUEST].state = "ready" if d.state == "tell" else "done"
			_next = "morn"
			at_ = SpillData.MORN["drain" if what == "table" else what]
	world.enter_zone(SpillData.ZONE, sq(at_))

class_name Flow
## "The flow" (v0.133, docs/zona-ceniza-misiones.md §1; places and numbers in FlowData, words in FlowWords, who says what in FlowTalk,
## how it looks in FlowArt): the first time you come to Wenna's farm the lava comes down the valley's old bed, slower than you walk.
## There are three hollows on its way it can be led into, each by magic or by hand; how many of them you fill decides where it stops.
## Then a night at the farm; the next morning the well is dry and her field is dying (the trouble "dryfield", which waits for this);
## and at the end, the stakes.
##
## Save.d.flow: state "" / "runs" / "cool" (that evening) / "dry" (the field) / "stakes" / "done"; led: [[which, how]...], how being "gate",
## "block", "crust" or an element ("absorb": its fire drawn out); end: "held" (three), "door" (two), "shed" (one) or "hives" (none);
## asked: Wenna has said where you sleep; razed: you ruined her field yourself.

## {world, zone, t, ph "" / "runs" / "cools", head, hold, held, hurry, bend: the next hollow, wait, arms: [{led, how, s, fill, k: how shut its
## bed is, el, e, full}], cold, side_cold, pool, block, work, imps, bark, told}
static var w := {}
static var _full = null
static var _main: Image
static var _side: Image

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * FlowData.T
static func _d() -> Dictionary:
	var d = Save.d.get("flow")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.flow = {}
	Save.d.flow.merge({"state": "", "led": [], "end": "", "asked": false, "razed": false})
	_full = Save.d.flow
	return Save.d.flow
static func _is() -> bool: return Save.d.get("flow") is Dictionary
static func state() -> String: return Save.d.flow.get("state", "") if _is() else ""
static func end() -> String: return Save.d.flow.get("end", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func runs() -> bool: return on() and w.ph == "runs"
static func mode() -> String: return w.ph if on() else ""
static func led() -> int: return Save.d.flow.led.size() if _is() else 0
static func lost(what: String) -> bool: return end() == "hives" or (what == "shed" and end() == "shed")
static func map() -> Dictionary: return w.zone.map.ash.flow
## It has come and gone (or the field was seen to in a game from before it).
static func over() -> bool: return state() in ["dry", "stakes", "done"] or Troubles.state("dryfield") != null
## Her field doesn't die before the heat of it has drunk the well.
static func waits(trouble: String) -> bool: return trouble == "dryfield" and state() in ["", "runs", "cool"] and Troubles.state("dryfield") == null


# ---------------------------------------------------------------- laying it out

## Before the zone is built: what it took has nothing left to stand in your way.
static func on_map(m: Dictionary) -> void:
	if String(m.get("name", "")) != FlowData.ZONE: return
	if lost("hives"): m.circles = m.circles.filter(func(q): return Vector2(q[0], q[1]).distance_to(sq(FlowData.HIVES)) > 170)
static func took(piece: String) -> bool: return piece.begins_with("woodShed") and lost("shed")


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != FlowData.ZONE or not zone.map.has("ash"): return
	w = {"world": world, "zone": zone, "t": 0.0, "ph": "", "head": 0.0, "hold": 0.0, "held": 0.0, "hurry": 0.0, "bend": 3, "wait": 0.0, "arms": [], "cold": 1.0, "pool": 0.0, "work": {}, "imps": 8.0, "bark": 3.0, "i": 0, "told": {}, "crack": 0.0, "stones": 0.0}
	for i in 3: w.arms.append({"led": false, "how": "", "s": 0.0, "fill": 0.0, "k": 0.0, "el": "", "e": null, "full": false, "cold": 1.0, "at": -9.0})
	if state() == "runs":      # (you left, or fell, while it was coming)
		_settle()
		Run.toast(T(FlowWords.AWAY), Color("#ff9a6a"))
	if end() != "": _lie()
	_block()
	FlowArt.lay(zone)


## As it lies once it has stopped, for good.
static func _lie() -> void:
	w.head = map().stops[end()]
	w.bend = 3
	w.cold = 1.0
	w.pool = map().pools[3][2] / FlowData.T if end() == "hives" else 0.0
	for q in _d().led:
		var a: Dictionary = w.arms[int(q[0])]
		a.merge({"led": true, "how": q[1], "s": _long(int(q[0])), "fill": map().pools[int(q[0])][2] / FlowData.T, "k": 1.0, "full": true}, true)


static func _long(i: int) -> float:
	var q: Array = map().sides[i]
	var l := 0.0
	for k in range(2, q.size(), 2): l += Vector2(q[k] - q[k - 2], q[k + 1] - q[k - 1]).length()
	return l / FlowData.T


## Where the lava is after so many squares of the bed.
static func at(s: float) -> Vector2:
	var q: Array = map().main
	var left := s * FlowData.T
	for k in range(2, q.size(), 2):
		var a := Vector2(q[k - 2], q[k - 1])
		var b := Vector2(q[k], q[k + 1])
		var l := a.distance_to(b)
		if left <= l: return a.lerp(b, left / maxf(l, .01))
		left -= l
	return Vector2(q[-2], q[-1])
static func along(s: float) -> Vector2: return (at(s + .4) - at(s - .4)).normalized()
static func aside(i: int, s: float) -> Vector2:
	var q: Array = map().sides[i]
	var left := s * FlowData.T
	for k in range(2, q.size(), 2):
		var a := Vector2(q[k - 2], q[k - 1])
		var b := Vector2(q[k], q[k + 1])
		var l := a.distance_to(b)
		if left <= l: return a.lerp(b, left / maxf(l, .01))
		left -= l
	return Vector2(q[-2], q[-1])
static func dam(i: int) -> Vector2: return sq(FlowData.BENDS[i].dam)
static func wide(s: float) -> float:
	var n := 0
	for i in 3: if w.arms[i].led and s > map().at[i]: n += 1
	return FlowData.WIDE[n]


## (Zone.in_lava) Are you in it?
static func burns(zone: Zone, p: Vector2) -> bool:
	if not on() or w.zone != zone or w.cold >= .6 or w.head <= 0: return false
	var box: Array = map().box
	var u := (p - Vector2(box[0], box[1])) / Vector2(box[2], box[3])
	if u.x <= 0 or u.y <= 0 or u.x >= 1 or u.y >= 1: return false
	if _main == null:
		_main = (load("res://assets/cinder/flow-main.png") as Texture2D).get_image()
		_side = (load("res://assets/cinder/flow-side.png") as Texture2D).get_image()
	var x := int(u.x * _main.get_width())
	var y := int(u.y * _main.get_height())
	var m := _main.get_pixel(x, y)
	var s := m.r8 + m.g8 / 256.0
	if m.b * 6 < wide(s) / 2 - .12 and s < w.head - .3: return true
	if w.pool > 0 and p.distance_to(Vector2(map().pools[3][0], map().pools[3][1])) < (w.pool - .3) * FlowData.T: return true
	for i in 3:
		var a: Dictionary = w.arms[i]
		if a.cold > .5 or a.s <= 0: continue
		if a.fill > 0 and p.distance_to(Vector2(map().pools[i][0], map().pools[i][1])) < (a.fill - .3) * FlowData.T: return true
		var c := _side.get_pixel(x, y)
		if roundi(c.g8 / 60.0) == i and c.b * 6 < 1.0 and c.r * 16 < a.s - .3: return true
	return false


# ---------------------------------------------------------------- it comes

static func begin() -> void:
	_d().state = "runs"
	Commission.start(FlowData.QUEST)
	People.add("wenna", "flow")
	w.ph = "runs"
	w.head = FlowData.FROM
	w.bend = 0
	w.cold = 0.0
	for a in w.arms: a.cold = 0.0
	w.arms[2].k = FlowData.THEIRS
	for i in 3: w.arms[i].e = Spire._stand_in(w.world, dam(i), 1.2, "flow-dam%d" % i)
	w.crust = Spire._stand_in(w.world, sq(FlowData.BENDS[2].at), .9, "flow-crust")
	w.crust_k = 0.0
	w.front = Spire._stand_in(w.world, at(w.head), 1.0, "flow-front")
	for id in FlowData.AT_DAM:
		var q: Array = FlowData.AT_DAM[id]
		var m := Mates.add(w.world, Mate.make(id, sq(q), Mate.pic(id, ""), 3))
		m.busy = true
		m.look = deg_to_rad(q[2])
	Run.banner = {"name": T(FlowWords.TITLE), "sub": "", "t": 3.4}
	Run.toast(T(FlowWords.HEAR), Color("#ff9a6a"))
	Run.call_out(T(Quests._npc("wenna").name), T(FlowWords.CALL), sq(FlowData.AT_DAM.wenna))
	mate("wenna").say(FlowWords.CALL, true)
	Run.shake = maxf(Run.shake, .3)
	Sound.play("groan", null, 0, .6)
	Save.save()


static func mate(id: String) -> Mate: return Mates.by(id) if runs() and FlowData.AT_DAM.has(id) else null


## A block that was cut to shut a bed like this one, and never got pushed the last bit.
static func _block() -> void:
	var a: Dictionary = w.arms[1]
	var to := Vector2(FlowData.BENDS[1].at[0], FlowData.BENDS[1].dam[1]) * FlowData.T
	w.block = {"p": to if a.how == "block" else sq(FlowData.BENDS[1].stand), "to": to, "body": null}
	if a.how == "block": return      # (the lava went over it)
	w.block.body = Quarry._solid(w.zone, w.block.p, 0.0, Vector2(FlowData.BLOCK[1], FlowData.BLOCK[0]) * 1.4 * FlowData.T)
	Grip.things.append({"r": 34.0, "at": func() -> Vector2: return w.block.p, "sides": func() -> Array: return [Vector2.UP], "say": FlowWords.P_BLOCK, "pull": false,
		"half": func(_way: Vector2) -> float: return FlowData.BLOCK[0] * .7 * FlowData.T, "long": func(_way: Vector2) -> float: return FlowData.BLOCK[1] * .7 * FlowData.T,
		"free": func() -> bool: return on() and w.ph != "cools" and end() == "" and not a.led and w.bend <= 1, "speed": func() -> float: return FlowData.PUSHES,
		"shift": func(_way: Vector2, by: float) -> bool:
			if by <= 0 or a.led: return false
			var b: Dictionary = w.block
			b.p.y = maxf(b.to.y, b.p.y - by)
			b.body.position = b.p
			if randf() < .06: Sound.play("millstone", b.p, -8, 1.2)
			if b.p.y - b.to.y < FlowData.HOME_AT:
				b.p = b.to
				b.body.position = b.p
				a.k = 1.0
				if runs(): lead(1, "block")
			return true})


## Led aside, there: by hand, or by what shut the bed.
static func lead(i: int, how: String) -> void:
	var a: Dictionary = w.arms[i]
	if a.led or w.bend > i or not runs(): return
	a.led = true
	a.how = how
	a.k = 1.0
	_d().led.append([i, how])
	_gone(a, "e")
	if i == 2: _gone(w, "crust")
	var p := dam(i) if not how in ["gate", "crust"] else sq(FlowData.BENDS[i].at)
	Run.toast(T(FlowWords.LED[how if FlowWords.LED.has(how) else "cool" if how in FlowData.COOL + ["absorb"] else "dam"]), Color("#cfe8b0"))
	Run.ring(p.x, p.y, 90, Color("#ffd76a"), .6)
	Run.shake = maxf(Run.shake, .25)
	Sound.play("hit_earth", p, 2, .6)
	Save.save()


static func _gone(d: Dictionary, k: String) -> void:
	if d.get(k) == null: return
	Run.E.erase(d[k])
	if is_instance_valid(d[k]): d[k].queue_free()
	d[k] = null


# ---------------------------------------------------------------- your magic

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("flow-")
## Is there lava to cool at that bend: about to get there, or standing in it.
static func hot(i: int) -> bool: return runs() and w.bend == i and map().at[i] - w.head < FlowData.HOT_FROM


static func hit(e: Enemy, el: String, form: String) -> void:
	if not runs(): return
	var held: bool = form in SpireData.HELD_FORMS
	var last: Dictionary = w.told
	var key := "at:" + e.trouble
	if Run.time - float(last.get(key, -9.0)) < (.18 if held else .1): return
	last[key] = Run.time
	var by: float = FlowData.HELD if held else FlowData.HIT
	if e.trouble == "flow-crust":
		w.crust_k += by * (2.0 if el in ["earth", "steel", "lightning"] else 1.0)
		Run.ring(e.x, e.y, 40, Color(MagicData.ELEMENTS[el].c), .35)
		if w.crust_k >= 1: lead(2, "crust")
		return
	var i: int = w.bend if e.trouble == "flow-front" else int(e.trouble.right(1))
	if e.trouble == "flow-front":
		if el in FlowData.COOL:
			if w.held < FlowData.MOST_HELD:
				w.hold = FlowData.HOLDS
				_tell("holds", e.position, el)
			else: _tell("enough", e.position, el)
		elif el in FlowData.DAM: _tell("over", e.position, el)
		if not hot(i): return _worse(el, e.position)
	if i > 2 or w.arms[i].led: return _worse(el, e.position)
	var a: Dictionary = w.arms[i]
	if el in FlowData.DAM or el in FlowData.COOL:
		if el in FlowData.COOL and not hot(i): return _tell("dry", e.position, el)
		a.k = minf(1, a.k + by)
		a.el = el
		Run.ring(a.e.x, a.e.y, 50, Color(MagicData.ELEMENTS[el].c), .35)
		if a.k >= 1: lead(i, el)
		return
	_worse(el, e.position)


## What makes it no better, and what makes it run.
static func _worse(el: String, p: Vector2) -> void:
	if el in FlowData.DAM or el in FlowData.COOL: return
	_tell(el, p, el)
	if el in ["fire", "wind", "plant"] and w.front != null and p.distance_to(w.front.position) < 420: w.hurry = FlowData.HURRY


static func _tell(what: String, p: Vector2, el: String) -> void:
	if Run.time - float(w.told.get(what, -99.0)) < 14: return
	w.told[what] = Run.time
	Run.txt(p.x, p.y - 60, T(FlowWords.TELL[what]), "#ff9a7a" if what in ["fire", "wind", "plant"] else MagicData.ELEMENTS[el].c, true, 3.4)


## (Conjure) What answers this element from here: {} or {i, p}.
static func answers(el: String, verb: String) -> Dictionary:
	if not runs(): return {}
	var best := {}
	for i in range(w.bend, 3):
		var a: Dictionary = w.arms[i]
		var d := Run.P.position.distance_to(dam(i))
		if a.led or d > TroubleData.CONJURE.reach or (not best.is_empty() and d > best.d): continue
		if (verb == "create" and (el in FlowData.DAM or (el in FlowData.COOL and hot(i)))) or (verb == "absorb" and el == "fire" and hot(i)): best = {"i": i, "p": dam(i), "d": d}
	return best
static func conjure(el: String, verb: String, i: int) -> void:
	if not runs() or w.bend > i: return
	w.arms[i].el = el
	lead(i, "absorb" if verb == "absorb" else el)
	Save.d.notes.append("flow:%s:%s" % [verb, el])


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	match w.ph:
		"runs": _runs(dt)
		"cools": _cools(dt)
		_:
			var P := Run.P.position
			if state() == "" and Troubles.state("dryfield") == null and Run.mode == "play" and w.t > 1.0 and P.distance_to(sq(FlowData.FARM)) < FlowData.NEAR * FlowData.T: begin()
			elif state() == "dry" and Run.trouble.is_empty(): _field()
	if not w.work.is_empty(): _work(dt)


static func _runs(dt: float) -> void:
	w.hurry = maxf(0, w.hurry - dt)
	_people(dt)
	_foes(dt)
	w.crack -= dt
	if w.crack <= 0:
		w.crack = randf_range(.5, 1.3)
		Sound.play("hit_earth" if randf() < .6 else "hit_fire", at(w.head), -9, randf_range(1.3, 1.9))
	for a in w.arms: if a.full: a.cold = minf(1, a.cold + dt / 14.0)
	if w.front != null: w.front.position = at(w.head)
	if w.hold > 0:
		w.hold -= dt
		w.held += dt
		return
	var i: int = w.bend
	if i < 3 and w.head >= map().at[i] - .05:
		var a: Dictionary = w.arms[i]
		if a.led: return _fills(a, i, dt)
		if w.wait == 0: Run.txt(at(w.head).x, at(w.head).y - 80, T(FlowWords.CHOOSES), "#ffd76a", true, 3.0)
		w.wait += dt
		if w.wait < FlowData.WAIT: return
		w.wait = 0.0
		w.bend += 1
		_gone(a, "e")
		if i == 2: _gone(w, "crust")
		Run.toast(T(FlowWords.PAST), Color("#ff9a6a"))
		return
	w.head += (FlowData.LAST if i > 2 else FlowData.OPEN if w.arms[i].led else FlowData.SPEED) * (FlowData.HURRIES if w.hurry > 0 else 1.0) * dt
	if i < 3: w.head = minf(w.head, map().at[i])
	if i < 3: return
	var where: String = FlowData.ENDS[led()]
	if lost_soon("shed") and w.head > map().stops.shed - 1.6 and not w.has("shed_gone"): _shed()
	if w.head < map().stops[where]: return
	w.head = map().stops[where]
	if where == "hives" and w.pool < map().pools[3][2] / FlowData.T:
		w.pool = maxf(w.pool, FlowData.WIDE[0] / 2) + dt * .5
		return
	_settle()
	w.ph = "cools"
	w.since = 0.0
	_clear()
	Run.toast(T(FlowWords.STOPS[where]), Color("#ff9a6a") if where in ["shed", "hives"] else Color("#cfe8b0"))
	Sound.play("groan", at(w.head), -4, .8)
	Save.save()


static func lost_soon(_what: String) -> bool: return led() < 2


## It runs into the hollow, and fills it; then what is left finds its way round, with less behind it.
static func _fills(a: Dictionary, i: int, dt: float) -> void:
	var l := _long(i)
	if a.s < l:
		a.s = minf(l, a.s + FlowData.ASIDE * dt)
		return
	var r: float = map().pools[i][2] / FlowData.T
	a.fill = minf(r, maxf(a.fill, 1.1) + r / FlowData.FILLS * dt)
	if a.fill < r: return
	a.full = true
	w.bend += 1
	Run.toast(T(FlowWords.FULL), Color("#ffcf8a"))


## Where it stops, by how much of it was led aside.
static func _settle() -> void:
	var d := _d()
	d.end = FlowData.ENDS[mini(3, d.led.size())]
	d.state = "cool"
	People.add("wenna", "flow_" + d.end)
	Save.save()


static func _clear() -> void:
	for a in w.arms: _gone(a, "e")
	_gone(w, "crust")
	_gone(w, "front")
	for id in FlowData.AT_DAM: if Mates.by(id) != null: Mates.drop(Mates.by(id))
	w.work = {}


static func _cools(dt: float) -> void:
	w.since += dt
	w.cold = clampf((w.since - 1.0) / FlowData.COOLS, 0, 1)
	for a in w.arms: a.cold = maxf(a.cold, w.cold)
	if w.cold >= 1: w.ph = ""


## The shed goes: its walls, its roof and what was in it.
static func _shed() -> void:
	w.shed_gone = w.t
	var n: Node = w.zone.get_node_or_null("Settle")
	if n != null: Settle.drop_piece(n, sq(FlowData.SHED))
	Run.shake = maxf(Run.shake, .35)
	Sound.play("hit_fire", sq(FlowData.SHED), 6, .5)
	Run.txt(sq(FlowData.SHED).x, sq(FlowData.SHED).y - 80, T(FlowWords.STOPS.shed).get_slice(".", 0) + ".", "#ff9a6a", true, 3.4)


## Wenna and Wat throw stones at the last bend until it is upon them; the rest call out from the house.
static func _people(dt: float) -> void:
	var a: Dictionary = w.arms[2]
	var near: bool = w.bend > 2 or map().at[2] - w.head < 3.2
	if near and not w.has("ran"):
		w.ran = true
		mate("wenna").say(FlowWords.BACK, true)
	w.stones -= dt
	for id in FlowData.AT_DAM:
		var m := mate(id)
		if m == null or not m.standing(): continue
		var to := sq(FlowData.AT_DAM[id] if not near else FlowData.BACK[id] if w.head < map().stops.held + 1 else FlowData.YARD[id])
		if m.position.distance_to(to) > 24:
			m.still_as = ""
			Sinking._go(m, to, 100.0)
			continue
		m.look = lerp_angle(m.look, ((dam(2) if not near else at(w.head)) - m.position).angle(), .2)
		if near or a.led: m.still_as = ""
		else: m.still_as = "throw1" if fmod(w.t + (0.0 if id == "wenna" else .9), 1.8) < 1.3 else "throw2"
	if not near and not a.led and a.k < FlowData.BEST and mate("wenna") != null and mate("wenna").standing(): a.k = minf(FlowData.BEST, a.k + FlowData.STONES * dt)
	w.bark -= dt
	if w.bark > 0: return
	w.bark = randf_range(4.5, 7.0)
	w.i += 1
	if w.i % 3 == 0 or near:
		var who: String = ["bess", "nell", "bryn"][randi() % 3]
		Run.bubble = {"who": who, "text": T(FlowWords.HOUSE[who][w.i % 3]), "t": 4.0}
	else:
		var id := "wenna" if w.i % 3 == 1 else "wat"
		if mate(id) != null and mate(id).standing(): mate(id).say(FlowWords.STONES[id][(w.i / 3) % 5], true)


static func _foes(dt: float) -> void:
	w.imps -= dt
	if w.imps > 0: return
	w.imps = randf_range(FlowData.COMES[0], FlowData.COMES[1])
	if Run.E.filter(func(e): return e.hp > 0 and e.has_meta("flow")).size() + FlowData.KINDS.size() > FlowData.MOST or Run.P.position.distance_to(at(w.head)) > 1200: return
	for i in FlowData.KINDS.size():
		var e := Enemy.make(FlowData.KINDS[i], at(w.head) + along(w.head) * 40 + along(w.head).orthogonal() * (-40 + 80 * i), int(Rules.zone_levels(FlowData.ZONE)[0]))
		e.aggro = true
		e.set_meta("flow", true)
		w.world.add_creature(e)
		Run.ring(e.x, e.y, 40, Color("#ff9a4a"), .5)


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on(): return ""
	if runs(): return "flow:gate" if w.bend == 0 and not w.arms[0].led and w.work.is_empty() and p.distance_to(sq(FlowData.BENDS[0].stand)) < 74 else ""
	if state() == "cool" and _d().asked and w.ph == "": return "flow:bed" if p.distance_to(bed()) < 74 else ""
	return ""
static func bed() -> Vector2: return sq(FlowData.FLOOR if lost("shed") else FlowData.HAY)
static func prompt(what: String) -> String: return FlowWords.P_GATE if what == "flow:gate" else FlowWords.P_FLOOR if lost("shed") else FlowWords.P_HAY


static func use(what: String) -> void:
	if what == "flow:gate":
		w.work = {"t": 0.0, "p": Run.P.position}
		Sound.play("creak", Run.P.position, 0, .7)
	elif what == "flow:bed": sleep()


## You turn its wheel for as long as you stay at it (being hit doesn't stop you: there are always imps about).
static func _work(dt: float) -> void:
	var k: Dictionary = w.work
	if not runs() or w.bend > 0 or w.arms[0].led or Run.P.position.distance_to(k.p) > 34:
		w.work = {}
		return
	k.t += dt
	if int(k.t * 2) != int((k.t - dt) * 2): Sound.play("creak", Run.P.position, -2, .7 + k.t * .1)
	if k.t < FlowData.GATE_SECS: return
	w.work = {}
	lead(0, "gate")


# ---------------------------------------------------------------- the night, the field and the stakes

static func sleep() -> void:
	var d := _d()
	d.state = "dry"
	w.cold = 1.0
	w.ph = ""
	Artifacts.rest()
	Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + FlowData.REST)
	Run.P.hp = Run.P.max
	Run.P.mana = Run.P.max_mana
	Run.P.position = sq(FlowData.WAKE)
	Run.fade = 2.2
	Run.toast(T(FlowWords.SLEPT_FLOOR if lost("shed") else FlowWords.SLEPT_HAY), Color("#ffe9a8"))
	Run.toast(T(FlowWords.MORNING), Color("#e8dcc0"))
	Save.save()


## How her field ended: seen to, lost, or ruined by you (and then there is nothing left to say).
static func _field() -> void:
	var st = Troubles.state("dryfield")
	if st == null: return
	var d := _d()
	if st.get("razed", false):
		d.razed = true
		_finish()
		return
	d.state = "stakes"
	Run.bubble = {"who": "wenna", "text": T(FlowWords.W_COME), "t": 5.0}
	Save.save()


static func finish() -> void:
	People.add("wenna", "stakes")
	Rules.gain_char_xp(FlowData.XP)
	_finish()
	Sound.play("learn")
static func _finish() -> void:
	_d().state = "done"
	Save.d.quests[FlowData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != FlowData.QUEST)
	Save.save()


static func now() -> String:
	var S: Dictionary = FlowWords.STEPS
	match state():
		"runs": return T(S.runs).format({"n": led()})
		"cool": return S.bed if _d().asked else S.cool
		"stakes": return S.stakes
	return S.dry


## Where they stand when it isn't where they always do.
static func home(id: String) -> Variant:
	if not on(): return null
	if id == "wenna" and state() == "stakes": return sq(FlowData.STAKES)
	return sq(FlowData.YARD[id]) if FlowData.YARD.has(id) and state() in ["runs", "cool"] else null
static func hurry(id: String) -> bool: return on() and FlowData.YARD.has(id) and state() in ["runs", "stakes"]


## From the test panel, at each point and each of its ends.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.troubles.erase("dryfield")
	Save.d.quests.erase(FlowData.QUEST)
	Run.trouble = {}
	Save.d.flow = {}
	var at_: Array = {"bend0": [96, 53.6], "bend1": [67.2, 56.4], "bend2": [58, 47], "late": [54, 53]}.get(what, [36, 57])
	if what in FlowData.ENDS + ["field", "stakes", "after", "lostfield"]:
		var n: int = FlowData.ENDS.find(what) if what in FlowData.ENDS else 2
		Save.d.flow = {"state": "cool", "end": FlowData.ENDS[n], "led": [[0, "gate"], [1, "sand"], [2, "crust"]].slice(0, n)}
		Save.d.quests[FlowData.QUEST] = {"state": "active", "n": 0}
		if what in ["field", "stakes", "after", "lostfield"]: Save.d.flow.state = "dry"
		if what in ["stakes", "after"]: Save.d.troubles.dryfield = {"state": "done", "at": Save.d.played, "el": "water", "fit": "perfect", "look": ""}
		if what == "after":
			Save.d.flow.state = "done"
			Save.d.quests[FlowData.QUEST].state = "done"
		if what == "lostfield": Save.d.troubles.dryfield = {"state": "lost", "at": Save.d.played, "el": "", "look": ""}
		at_ = [34, 53.2] if n < 2 else [36, 53.4]
	else: Save.d.flow = {"state": "far"}      # (it begins below, not on the way in)
	world.enter_zone(FlowData.ZONE, sq(at_))
	if Save.d.flow.state != "far": return
	Save.d.flow.state = ""
	if what == "farm": return
	begin()
	w.head = {"bend0": 82.0, "bend1": 108.0, "bend2": 118.0, "late": 124.0}.get(what, FlowData.FROM)
	while w.bend < 3 and w.head > map().at[w.bend]:
		_gone(w.arms[w.bend], "e")
		w.bend += 1

class_name Flow
## "The flow" (v0.133, docs/zona-ceniza-misiones.md §1; places and numbers in FlowData, words in FlowWords, who says what in FlowTalk,
## how it looks in FlowArt): the first time you come to Wenna's farm the lava comes down the valley's old bed, slower than you walk.
## One rule all along it (v0.140): whatever you put across the bed, anywhere, stops it, and it piles up behind until it finds the lowest way
## out. By one of the three hollows, where the bank is broken, it leaves by it (also from a wall further down, but then part of it goes
## over); anywhere else, over your wall. How many hollows you fill decides where it stops.
## Then a night at the farm; the next morning the well is dry and her field is dying (the trouble "dryfield", which waits for this);
## and at the end, the stakes.
##
## Save.d.flow: state "" / "runs" / "cool" (that evening) / "dry" (the field) / "stakes" / "done"; led: [[which, how]...], how being "gate",
## "block", "crust" or an element ("absorb": its fire drawn out); end: "held" (three), "door" (two), "shed" (one) or "hives" (none);
## asked: Wenna has said where you sleep; razed: you ruined her field yourself.

## {world, zone, t, ph "" / "runs" / "cools", head, hold, held, hurry, arms: [{led, how, open, s, fill, full, cold}], walls: [{s, k, el,
## theirs}], wall: the one it is against, level: how high it has climbed, gone: how many it has climbed over for nothing, into: the hollow
## it is running into, threads: [{from, head, much, cold, e}] what has gone over a wall, spilt, spot: where on the bed you aim, cold, pool,
## block, work, imps, bark, told}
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
	w = {"world": world, "zone": zone, "t": 0.0, "ph": "", "head": 0.0, "hold": 0.0, "held": 0.0, "hurry": 0.0, "arms": [], "walls": [], "wall": null, "level": 0.0, "gone": 0, "into": -1, "threads": [], "spilt": 0.0, "last": 0.0, "bed_e": null, "cold": 1.0, "pool": 0.0, "work": {}, "imps": 8.0, "bark": 3.0, "i": 0, "told": {}, "crack": 0.0, "stones": 0.0}
	for i in 3: w.arms.append({"led": false, "how": "", "open": "", "s": 0.0, "fill": 0.0, "full": false, "cold": 1.0})
	if state() == "runs":      # (you left, or fell, while it was coming)
		_settle()
		Run.toast(T(FlowWords.AWAY), Color("#ff9a6a"))
	if end() != "": _lie()
	_block()
	FlowArt.lay(zone)


## As it lies once it has stopped, for good.
static func _lie() -> void:
	w.head = map().stops[end()]
	w.cold = 1.0
	w.pool = map().pools[3][2] / FlowData.T if end() == "hives" else 0.0
	for q in _d().led:
		var a: Dictionary = w.arms[int(q[0])]
		a.merge({"led": true, "how": q[1], "open": q[1], "s": _long(int(q[0])), "fill": map().pools[int(q[0])][2] / FlowData.T, "full": true}, true)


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
	var n := 0.0
	for i in 3: if s > map().at[i]: n += thin(i)
	return wide_with(n) + swell(s)
## With so many hollows' worth of it gone. (It gets thinner little by little, as a hollow fills.)
static func wide_with(n: float) -> float: return lerpf(FlowData.WIDE[int(n)], FlowData.WIDE[mini(3, int(n) + 1)], n - int(n))
static func thin(i: int) -> float: return 0.0 if not w.arms[i].led else 1.0 if w.arms[i].full else clampf(w.arms[i].fill / (map().pools[i][2] / FlowData.T), 0, 1)
## How much it has swollen there, behind what holds it.
static func swell(s: float) -> float:
	if w.level <= 0 or s > w.head: return 0.0
	return 1.3 * w.level * clampf(1 - (w.head - s) / maxf(2.0, w.level * 16), 0, 1)


## Where on the bed that is: {s, off} in squares, or {} away from it.
static func on_bed(p: Vector2) -> Dictionary:
	var box: Array = map().box
	var u := (p - Vector2(box[0], box[1])) / Vector2(box[2], box[3])
	if u.x <= 0 or u.y <= 0 or u.x >= 1 or u.y >= 1: return {}
	_pics()
	var m := _main.get_pixel(int(u.x * _main.get_width()), int(u.y * _main.get_height()))
	return {"s": m.r8 + m.g8 / 256.0, "off": m.b * 6} if m.b * 6 < FlowData.BED else {}
static func _pics() -> void:
	if _main != null: return
	_main = (load("res://assets/cinder/flow-main.png") as Texture2D).get_image()
	_side = (load("res://assets/cinder/flow-side.png") as Texture2D).get_image()


## (Zone.in_lava) Are you in it?
static func burns(zone: Zone, p: Vector2) -> bool:
	if not on() or w.zone != zone or w.cold >= .6 or w.head <= 0: return false
	var box: Array = map().box
	var u := (p - Vector2(box[0], box[1])) / Vector2(box[2], box[3])
	if u.x <= 0 or u.y <= 0 or u.x >= 1 or u.y >= 1: return false
	_pics()
	var x := int(u.x * _main.get_width())
	var y := int(u.y * _main.get_height())
	var m := _main.get_pixel(x, y)
	var s := m.r8 + m.g8 / 256.0
	if m.b * 6 < wide(s) / 2 - .12 and s < w.head - .3: return true
	for h in w.threads: if h.cold < .5 and s > h.from and s < h.head - .2 and m.b * 6 < thick(h) / 2 - .1: return true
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
	w.cold = 0.0
	for a in w.arms: a.cold = 0.0
	_wall(on_bed(dam(2)).s, "stone", FlowData.THEIRS).theirs = true
	w.bed_e = Spire._stand_in(w.world, dam(0), .8, "flow-bed")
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
	w.block = {"home": a.how == "block", "under": a.how == "block", "p": to if a.how == "block" else sq(FlowData.BENDS[1].stand), "to": to, "body": null}
	if a.how == "block": return      # (the lava went over it)
	w.block.body = Quarry._solid(w.zone, w.block.p, 0.0, Vector2(FlowData.BLOCK[1], FlowData.BLOCK[0]) * 1.4 * FlowData.T)
	Grip.things.append({"r": 34.0, "at": func() -> Vector2: return w.block.p, "sides": func() -> Array: return [Vector2.UP], "say": FlowWords.P_BLOCK, "pull": false,
		"half": func(_way: Vector2) -> float: return FlowData.BLOCK[0] * .7 * FlowData.T, "long": func(_way: Vector2) -> float: return FlowData.BLOCK[1] * .7 * FlowData.T,
		"free": func() -> bool: return on() and w.ph != "cools" and end() == "" and not w.block.get("home", false) and w.head < _block_s() - 1.0, "speed": func() -> float: return FlowData.PUSHES,
		"shift": func(_way: Vector2, by: float) -> bool:
			if by <= 0 or w.block.get("home", false): return false
			var b: Dictionary = w.block
			b.p.y = maxf(b.to.y, b.p.y - by)
			b.body.position = b.p
			if randf() < .06: Sound.play("millstone", b.p, -8, 1.2)
			if b.p.y - b.to.y < FlowData.HOME_AT:
				b.p = b.to
				b.body.position = b.p
				b.home = true
				if runs(): _raised(_wall(_block_s(), "block", 1.0))
			return true})


static func _block_s() -> float: return on_bed(w.block.to).get("s", map().at[1] + 3.0)


# ---------------------------------------------------------------- walls

## The wall there: more of the one there is, or a new one.
static func _wall(s: float, el: String, by: float) -> Dictionary:
	for q in w.walls:
		if absf(q.s - s) > FlowData.APART: continue
		if q.s < w.head and not is_same(q, w.wall): continue
		if FlowData.HIGH[el] > FlowData.HIGH[q.el] or q.k < .5 and not q.theirs: q.el = el
		q.k = minf(1, q.k + by)
		return q
	w.walls.append({"s": s, "k": by, "el": el, "theirs": false})
	w.walls.sort_custom(func(a, b): return a.s < b.s)
	return w.walls.filter(func(q): return q.s == s)[0]


## The rocks lying across the bed there count too, each for a piece of it.
static func rocks_at(s: float) -> Array:
	return Grip.rocks.filter(func(k): return not Grip.in_hand(k) and absf(float(on_bed(k.p).get("s", -99.0)) - s) < 1.0)
static func high(q: Dictionary) -> float: return FlowData.HIGH[q.el] * q.k + FlowData.ROCK_HIGH * rocks_at(q.s).size()
static func _raised(q: Dictionary) -> void:
	var p := at(q.s)
	Run.ring(p.x, p.y, 100, Color("#ffd76a"), .6)
	Run.shake = maxf(Run.shake, .15)
	Sound.play("hit_earth", p, 2, .6)


## How high it has to get to leave by that hollow, held from there.
static func need(i: int, s: float) -> float: return (FlowData.OPENED if w.arms[i].open != "" else FlowData.SHUT) + FlowData.SLOPE * maxf(0, s - map().at[i])
## The hollow it would leave by, held there: -1, none.
static func out(s: float) -> int:
	var best := -1
	for i in 3: if not w.arms[i].led and map().at[i] <= s and (best < 0 or need(i, s) < need(best, s)): best = i
	return best
## What will hold it next: a wall, or a rock by itself.
static func _next_wall() -> Dictionary:
	for k in Grip.rocks:
		var b := on_bed(k.p)
		if not Grip.in_hand(k) and not b.is_empty() and b.s > w.head and b.s < w.head + 1.2 and not w.walls.any(func(q): return absf(q.s - b.s) < 1.0): return _wall(b.s, "earth", .0)
	for q in w.walls: if q.s >= w.head - .1: return q
	return {}


## By hand: its way in is open, and it will take it as soon as it comes.
static func open(i: int, how: String) -> void:
	var a: Dictionary = w.arms[i]
	if a.led or a.open != "" or not runs(): return
	a.open = how
	if i == 2: _gone(w, "crust")
	var p := sq(FlowData.BENDS[i].at)
	Run.toast(T(FlowWords.OPENS[how]), Color("#cfe8b0"))
	Run.ring(p.x, p.y, 90, Color("#ffd76a"), .6)
	Run.shake = maxf(Run.shake, .25)
	Sound.play("hit_earth", p, 2, .6)
	if w.head > map().at[i] + 1.0: Run.txt(p.x, p.y - 80, T(FlowWords.BELOW), "#ffd76a", true, 4.0)


## It leaves by that hollow.
static func lead(i: int, how: String) -> void:
	var a: Dictionary = w.arms[i]
	if a.led or not runs(): return
	a.led = true
	a.how = how
	a.open = how
	w.into = i
	_d().led.append([i, how])
	if i == 2: _gone(w, "crust")
	var p := sq(FlowData.BENDS[i].at)
	Run.toast(T(FlowWords.LED), Color("#cfe8b0"))
	Run.ring(p.x, p.y, 90, Color("#ffd76a"), .6)
	Run.shake = maxf(Run.shake, .25)
	Sound.play("groan", p, -2, 1.1)
	Save.save()


static func _gone(d: Dictionary, k: String) -> void:
	if d.get(k) == null: return
	Run.E.erase(d[k])
	if is_instance_valid(d[k]): d[k].queue_free()
	d[k] = null


# ---------------------------------------------------------------- your magic

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("flow-")
## You aim at the bed, or past it: where on it your magic will fall.
static func _aims() -> void:
	var P := Run.P.position
	var best := INF
	var spot := -1.0
	var aim: Vector2 = w.world.test_input.get("aim", Run.P.aim)
	for i in 15:
		var p := P.move_toward(aim, i * 34.0)
		var b := on_bed(p)
		var d := p.distance_to(aim)
		if b.is_empty() or d >= best: continue
		best = d
		spot = b.s
	var e: Enemy = w.bed_e
	if spot > 0:
		for q in w.walls: if absf(q.s - spot) < FlowData.APART and q.s > w.head: spot = q.s
		for h in w.threads: if h.cold <= 0 and absf(h.head - spot) < 1.4: spot = -1.0      # (what is there is the lava itself)
	if spot > w.head + .2 or spot > w.head - 1.6 and w.wall != null:
		e.position = at(maxf(spot, w.head + .2) if w.wall == null else maxf(spot, w.wall.s))
	else: e.position = Vector2(-9000, -9000)
	e.hx = e.position.x
	e.hy = e.position.y


static func hit(e: Enemy, el: String, form: String) -> void:
	if not runs(): return
	var held: bool = form in SpireData.HELD_FORMS
	var last: Dictionary = w.told
	var key := "at:" + e.trouble
	if Run.time - float(last.get(key, -9.0)) < (.18 if held else .1): return
	last[key] = Run.time
	var by: float = FlowData.HELD if held else FlowData.HIT
	match e.trouble:
		"flow-crust":
			w.crust_k += by * (2.0 if el in ["earth", "steel", "lightning"] else 1.0)
			Run.ring(e.x, e.y, 40, Color(MagicData.ELEMENTS[el].c), .35)
			if w.crust_k >= 1: open(2, "crust")
		"flow-bed":
			if el in FlowData.DAM or el == "steel": _builds(on_bed(e.position).get("s", w.head + 1), el, by)
			elif el in FlowData.COOL:
				if e.position.distance_to(at(w.head)) < 2.0 * FlowData.T: _cools_front(el, by)
				else: _tell("dry", e.position, el)
			else: _worse(el, e.position)
		"flow-front":
			if el in FlowData.COOL: _cools_front(el, by)
			elif el in FlowData.DAM or el == "steel": _builds(w.wall.s if w.wall != null else w.head + 1.0, el, by)
			else: _worse(el, e.position)
		_:
			for h in w.threads:
				if h.e != e: continue
				if el in FlowData.COOL: _tames(h, by / FlowData.HIT * FlowData.TAMED)
				elif el in FlowData.DAM or el == "steel": _builds(h.head + .6, el, by)
				else: _worse(el, e.position)


## A piece more of a wall, there.
static func _builds(s: float, el: String, by: float) -> void:
	var q := _wall(s, el, by)
	var p := at(q.s)
	Run.ring(p.x, p.y, 50, Color(MagicData.ELEMENTS["fire" if el == "absorb" else el].c), .35)
	if el == "steel": _tell("steel", p, el)
	if q.k >= 1 and not q.get("up", false):
		q.up = true
		_raised(q)


## Its front goes black: it stops for a moment, and with enough of it that skin is a wall.
static func _cools_front(el: String, by: float) -> void:
	if w.into >= 0: return
	if w.held < FlowData.MOST_HELD and w.wall == null:
		w.hold = maxf(w.hold, FlowData.HOLDS * by / FlowData.HIT)
		_tell("holds", at(w.head), el)
	_builds(w.wall.s if w.wall != null else w.head + .5, el, by)


## What went over a wall is thin: a few blows of cold and it is stone.
static func _tames(h: Dictionary, by: float) -> void:
	h.much -= by * .5
	h.stop = .8
	Run.ring(at(h.head).x, at(h.head).y, 40, Color("#dfeef4"), .4)
	if h.much <= .08: _stops(h)
static func _stops(h: Dictionary) -> void:
	h.done = true
	_gone(h, "e")
	Run.txt(at(h.head).x, at(h.head).y - 60, T(FlowWords.THREAD_DEAD), "#cfe8b0", true, 3.0)
	Sound.play("fizzle", at(h.head), 0, .8)
static func thick(h: Dictionary) -> float: return .7 + 1.5 * float(h.wide)


## What makes it no better, and what makes it run.
static func _worse(el: String, p: Vector2) -> void:
	_tell(el, p, el)
	if el in ["fire", "wind", "plant"] and w.front != null and p.distance_to(w.front.position) < 420: w.hurry = FlowData.HURRY


static func _tell(what: String, p: Vector2, el: String) -> void:
	if Run.time - float(w.told.get(what, -99.0)) < 14: return
	w.told[what] = Run.time
	Run.txt(p.x, p.y - 60, T(FlowWords.TELL[what]), "#ff9a7a" if what in ["fire", "wind", "plant"] else MagicData.ELEMENTS[el].c, true, 3.4)


## (Conjure) What answers this element from here: {} or {s, p, h}: a wall across the bed beside you, or the lava's front, or a thread of it.
static func answers(el: String, verb: String) -> Dictionary:
	if not runs(): return {}
	var P := Run.P.position
	var reach: float = TroubleData.CONJURE.reach
	if verb == "create" and (el in FlowData.DAM or el == "steel"):
		var s := _beside(P)
		if s <= w.head + .3 or P.distance_to(at(s)) > reach: return {}
		for q in w.walls: if absf(q.s - s) < FlowData.APART: s = q.s
		return {"s": s, "p": at(s), "h": null}
	if not (verb == "create" and el in FlowData.COOL or verb == "absorb" and el == "fire"): return {}
	for h in w.threads: if not h.done and P.distance_to(at(h.head)) < reach: return {"s": h.head, "p": at(h.head), "h": h}
	return {"s": w.head, "p": at(w.head), "h": null} if w.into < 0 and P.distance_to(at(w.head)) < reach + 60 else {}
## The stretch of the bed nearest to there.
static func _beside(p: Vector2) -> float:
	var best := -1.0
	var d := INF
	var s: float = w.head
	while s < map().stops.hives:
		var k := at(s).distance_squared_to(p)
		if k < d:
			d = k
			best = s
		s += .5
	return best
static func conjure(el: String, verb: String, a: Dictionary) -> void:
	if not runs(): return
	if a.h != null: _tames(a.h, 9.0)
	elif verb == "absorb" or el in FlowData.COOL:
		_builds(w.wall.s if w.wall != null else w.head + .5, "absorb" if verb == "absorb" else el, 1.0)
	else: _builds(a.s, el, 1.0)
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
	_aims()
	_threads(dt)
	_swallows()
	if w.hold > 0:
		w.hold -= dt
		w.held += dt
		return
	if w.into >= 0: return _fills(w.arms[w.into], w.into, dt)
	# held against a wall: it climbs, and leaves by the lowest way there is
	if w.wall != null: return _climbs(dt)
	var q := _next_wall()
	var go: float = w.head + (_speed(q) * (FlowData.HURRIES if w.hurry > 0 else 1.0)) * dt
	# an open hollow: it doesn't need telling
	for i in 3:
		var a: Dictionary = w.arms[i]
		if a.led or a.open == "" or map().at[i] > go or map().at[i] < w.head - 1.0: continue
		w.head = map().at[i]
		return lead(i, a.open)
	w.head = go
	if not q.is_empty() and w.head >= q.s - .5:
		w.head = q.s - .5
		w.wall = q
		w.level = 0.0
		if high(q) > .3: Run.txt(at(w.head).x, at(w.head).y - 80, T(FlowWords.CHOOSES), "#ffd76a", true, 3.0)
		return
	var where: String = FlowData.ENDS[count()]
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


## How many hollows it is worth: those filled, less what got to the farm over your walls.
static func count() -> int: return clampi(floori(led() - w.spilt + FlowData.COSTS), 0, 3)


## Slow while there is still something to decide; past the last hollow, or with the next one settled, it runs.
static func _speed(q: Dictionary) -> float:
	for i in 3:
		var a: Dictionary = w.arms[i]
		if a.led or map().at[i] < w.head - .2: continue
		if a.open != "": return FlowData.OPEN
		if q.is_empty() or q.s < map().at[i]: return FlowData.SPEED
		return FlowData.OPEN if q.k >= 1 and w.head < map().at[i] - 1 else FlowData.SPEED
	return FlowData.LAST if q.is_empty() or q.k < .3 else FlowData.SPEED


static func _climbs(dt: float) -> void:
	var q: Dictionary = w.wall
	var top := high(q)
	w.level += dt / FlowData.CLIMBS / pow(FlowData.SOONER, w.gone) * (FlowData.HURRIES if w.hurry > 0 else 1.0)
	var i := out(q.s)
	if i >= 0 and w.level >= need(i, q.s) and need(i, q.s) <= top:
		# the nearer the top, the more of it goes over: that is what a wall too far down costs
		var over := clampf((need(i, q.s) / top - FlowData.SLOPS) / (1 - FlowData.SLOPS), 0, 1) * FlowData.SPILLS
		lead(i, w.arms[i].open if w.arms[i].open != "" else q.el if q.el != "stone" else "earth")
		if over > .05: _over(q, over)
		return
	if w.level < top: return
	if not q.theirs or q.el != "stone":
		w.gone += 1
		_tell("over", at(q.s), "earth" if q.el in ["block", "absorb", "stone"] else q.el)
	_eats(q)


## What was a wall is under it.
static func _eats(q: Dictionary) -> void:
	for k in rocks_at(q.s):
		if is_same(k, Hearth.rock): Hearth.rock = {}
		Grip.drop_rock(k)
	if q.el == "block" and w.block.body != null:
		w.block.body.queue_free()
		w.block.body = null
		w.block.under = true
	w.walls = w.walls.filter(func(o): return not is_same(o, q))
	w.wall = null
	w.level = 0.0
	Sound.play("hit_fire", at(q.s), 0, .6)


## Stalks and whatever else grows in its way.
static func _swallows() -> void:
	var had := Hearth.stalks.size()
	Hearth.stalks = Hearth.stalks.filter(func(s): return not burns(w.zone, s.p))
	if Hearth.stalks.size() < had: Sound.play("hit_fire", at(w.head), -4, 1.2)
	if not Hearth.rock.is_empty() and not Grip.in_hand(Hearth.rock) and burns(w.zone, Hearth.rock.p):
		Grip.drop_rock(Hearth.rock)
		Hearth.rock = {}


# ---------------------------------------------------------------- what goes over

static func _over(q: Dictionary, much: float) -> void:
	var h := {"from": q.s - .6, "head": q.s + .6, "much": much, "wide": much, "cold": 0.0, "stop": 0.0, "done": false, "e": null}
	h.e = Spire._stand_in(w.world, at(h.head), .8, "flow-thread%d" % w.threads.size())
	w.threads.append(h)
	Run.toast(T(FlowWords.THREAD), Color("#ff9a6a"))
	Run.txt(at(q.s).x, at(q.s).y - 80, T(FlowWords.THREAD_SAY), "#ff9a7a", true, 4.0)
	Sound.play("hit_fire", at(q.s), 0, .8)


## On ahead by itself, down the bed: it stops against anything as high as itself, or in a hollow that is open, or when it is cooled.
static func _threads(dt: float) -> void:
	for h in w.threads:
		if h.done:
			h.cold = minf(1, h.cold + dt / 4)
			continue
		if h.e != null: h.e.position = at(h.head)
		h.stop = maxf(0, h.stop - dt)
		if h.stop > 0: continue
		var go: float = h.head + FlowData.THREAD * (FlowData.HURRIES if w.hurry > 0 else 1.0) * dt
		for q in w.walls:
			if q.s < h.head - .4 or q.s - .5 > go or is_same(q, w.wall) or q.s - .6 <= h.from: continue
			if high(q) * (.5 if q.theirs and q.el == "stone" else 1.0) >= h.much: _stops(h)
			else: q.k = maxf(0, q.k - .4 * dt)
			go = h.head
		for i in 3: if not h.done and w.arms[i].open != "" and not w.arms[i].led and h.head <= map().at[i] and go >= map().at[i]: _stops(h)
		if h.done: continue
		h.head = go
		if h.head < map().stops.held - .3: continue
		h.done = true
		_gone(h, "e")
		w.spilt += h.much
		Run.toast(T(FlowWords.THREAD_IN if h.much > FlowData.COSTS else FlowWords.THREAD_LITTLE), Color("#ff9a6a"))


static func lost_soon(_what: String) -> bool: return count() < 2


## It runs into the hollow, and fills it; then what is left finds its way round, with less behind it.
static func _fills(a: Dictionary, i: int, dt: float) -> void:
	w.level = move_toward(w.level, .3, dt * .06)
	var l := _long(i)
	if a.s < l:
		a.s = minf(l, a.s + FlowData.ASIDE * dt)
		return
	var r: float = map().pools[i][2] / FlowData.T
	a.fill = minf(r, maxf(a.fill, 1.1) + r / FlowData.FILLS * dt)
	if a.fill < r: return
	a.full = true
	w.into = -1
	if w.wall != null: _eats(w.wall)
	Run.toast(T(FlowWords.FULL), Color("#ffcf8a"))


## Where it stops, by how much of it was led aside.
static func _settle() -> void:
	var d := _d()
	d.end = FlowData.ENDS[count()]
	d.state = "cool"
	People.add("wenna", "flow_" + d.end)
	Save.save()


static func _clear() -> void:
	for h in w.threads:
		_gone(h, "e")
		h.done = true
	w.walls = []
	w.wall = null
	w.level = 0.0
	_gone(w, "bed_e")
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
	var near: bool = map().at[2] - w.head < 3.2
	var pile = null
	for q in w.walls: if q.theirs: pile = q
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
	if not near and not a.led and pile != null and pile.k < FlowData.BEST and mate("wenna") != null and mate("wenna").standing(): pile.k = minf(FlowData.BEST, pile.k + FlowData.STONES * dt)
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
	if runs(): return "flow:gate" if w.arms[0].open == "" and w.work.is_empty() and p.distance_to(sq(FlowData.BENDS[0].stand)) < 74 else ""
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
	if not runs() or w.arms[0].open != "" or Run.P.position.distance_to(k.p) > 34:
		w.work = {}
		return
	k.t += dt
	if int(k.t * 2) != int((k.t - dt) * 2): Sound.play("creak", Run.P.position, -2, .7 + k.t * .1)
	if k.t < FlowData.GATE_SECS: return
	w.work = {}
	open(0, "gate")


# ---------------------------------------------------------------- the night, the field and the stakes

static func sleep() -> void:
	var d := _d()
	d.state = "dry"
	w.cold = 1.0
	w.ph = ""
	Daytime.morning()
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
	var at_: Array = {"bend0": [96, 53.6], "bend1": [67.2, 56.4], "bend2": [58, 47], "late": [54, 53], "over": [62.4, 52.6]}.get(what, [36, 57])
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
	w.head = {"bend0": 82.0, "bend1": 108.0, "bend2": 118.0, "late": 124.0, "over": 108.0}.get(what, FlowData.FROM)
	if what == "over": _wall(map().at[1] + 9.5, "earth", 1.0)

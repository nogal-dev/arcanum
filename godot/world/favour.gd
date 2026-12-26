class_name Favour
## "The wall" and "The pasture" (v0.136, docs/zona-ceniza-misiones.md §4; places and numbers in FavourData, words in FavourWords, who says
## what in FavourTalk, how it looks in FavourArt). The farm and the ash gatherers each ask you for something, and you can only take one. It
## can be done with magic, the rough way, or by asking the others, who are the ones that know; and then two rows of people who don't speak
## have to work side by side, with everything going through your hands, until they no longer need them. And with the two of them at one
## fire, the foreman who opened the door can come down and say so.
##
## Save.d.favour: pick "" / "wall" / "pasture"; state "" / "do" / "tell" / "done"; how "magic", "hand", "washed", "night" or "together";
## parts: the wall's six stretches, [how much, of what]; agreed: the others have said yes; caught; cold: until when the farm won't speak to
## you; met: "" / "quarrel" / "yes", what came of Aldous going down.

## {world, zone, ph "" / "night" / "work" / "gather", t, parts, grass, goats, dog, work, ...}
static var w := {}
## What the next arrival is for ("night", "work", "gather", "quarrel").
static var _next := ""
static var _full = null
## You went away in the middle of it.
static var _left := false

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * FavourData.T
static func _is() -> bool: return Save.d.get("favour") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("favour")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.favour = {}
	Save.d.favour.merge({"pick": "", "state": "", "how": "", "parts": [], "agreed": false, "caught": false, "cold": 0.0, "met": ""})
	_full = Save.d.favour
	return Save.d.favour
static func _of(k: String, none: Variant) -> Variant: return Save.d.favour.get(k, none) if _is() else none
static func pick() -> String: return _of("pick", "")
static func state() -> String: return _of("state", "")
static func how() -> String: return _of("how", "")
static func met() -> bool: return _of("met", "") == "yes"
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func mode() -> String: return w.ph if on() else ""
static func doing(what: String) -> bool: return on() and w.ph == "" and pick() == what and state() == "do"
## Somebody with their hands full, who isn't there to be talked to.
static func helping(id: String) -> bool: return on() and (w.help.has(id) or w.ph in ["night", "quarrel"] or w.ph == "gather" and not met() or w.ph == "work" and w.work.st != "after")
static func taken(zone_id: String) -> bool: return zone_id == FavourData.ZONE and _next != ""

## The two peoples at one fire: both favours are seen to, the one you took and the one you didn't.
static func together() -> bool: return how() == "together" and state() in ["tell", "done"]
## What stands in the gap when the lava comes again: "" (what there was), "magic", "hand" or "black" (slanted: it turns it aside for ever).
static func wall() -> String:
	if together(): return "black"
	return how() if pick() == "wall" and state() in ["tell", "done"] else ""
static func wintering() -> bool: return together() and mode() != "work"
static func cold() -> bool: return float(_of("cold", 0.0)) > Save.d.played

## Do they trust you? The farm, for the lava and the field; the camp, for the goats or for the spout.
static func razed() -> bool:
	var f = Troubles.state("dryfield")
	return f != null and f.get("razed", false)
static func trusts(side: String) -> bool:
	if side == "farm": return Flow.state() == "done" and not razed()
	return (Herd.state() == "done" and Herd.end() != "joss") or Spout.end() != "" and Spout.state() == "done"
static func offers(what: String) -> bool:
	if pick() != "": return false
	return trusts("farm") if what == "wall" else Herd.state() == "done" and Herd.out() > 0


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	var what := _next
	_next = ""
	if zone.id != FavourData.ZONE or not zone.map.has("ash"): return
	w = {"world": world, "zone": zone, "ph": what, "t": 0.0, "parts": [], "grass": [], "goats": [], "kept": {}, "told": {}, "waves": 0, "bark": 5.0, "i": 0, "ends": -1.0, "in_hand": null, "body": null, "help": {}, "falls": FavourData.FALLS, "eats": 0.0, "items": [], "scene": []}
	match what:
		"night": _night()
		"work": _work()
		"gather", "quarrel": _meeting(what)
		_:
			if doing("wall"): _string()
			elif doing("pasture"): _grass()
	if _left and what == "" and state() == "do": Run.toast(T(FavourWords.LEFT), Color("#ff9a7a"))
	_left = false
	FavourArt.lay(zone)


static func ends_of(slant: bool) -> Array: return [sq((FavourData.SLANT if slant else FavourData.WALL)[0]), sq((FavourData.SLANT if slant else FavourData.WALL)[1])]
static func part(i: int, slant := false) -> Vector2:
	var e := ends_of(slant)
	return (e[0] as Vector2).lerp(e[1], (i + .5) / FavourData.PARTS)


static func take(what: String) -> void:
	var d := _d()
	d.pick = what
	d.state = "do"
	Commission.start(FavourData.QUESTS[what])
	People.add("wenna" if what == "wall" else "tansy", "favour")
	if offers_other(what): Run.toast(T(FavourWords.OTHER[what]), Color("#c9b9a4"))
	if what == "wall": _string()
	else: _grass()
	Save.save()
static func offers_other(what: String) -> bool: return Herd.state() == "done" and Herd.out() > 0 if what == "wall" else trusts("farm")


# ---------------------------------------------------------------- the wall

static func _string() -> void:
	var d := _d()
	while d.parts.size() < FavourData.PARTS: d.parts.append([0.0, ""])
	w.parts = []
	for i in FavourData.PARTS: w.parts.append({"e": Spire._stand_in(w.world, part(i), .62, "favour-part%d" % i), "mine": 0.0})
	w.waves = FavourData.WAVES.filter(func(n): return up() >= n).size()


static func up() -> int: return _d().parts.filter(func(q): return q[0] >= 1).size()
static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("favour-")


static func hit(e: Enemy, el: String, form: String) -> void:
	if not on(): return
	var i := int(e.trouble.right(1))
	var held: bool = form in SpireData.HELD_FORMS
	var key := e.trouble
	if Run.time - float(w.told.get(key, -9.0)) < (.18 if held else .1): return
	w.told[key] = Run.time
	if e.trouble.begins_with("favour-part"): raise(i, el, FavourData.HELD if held else FavourData.HIT)
	else: clean(i, el, held)


static func _say(what: String, s: String, p: Vector2, el := "") -> void:
	if Run.time - float(w.told.get("say:" + what, -99.0)) < 6: return
	w.told["say:" + what] = Run.time
	Run.txt(p.x, p.y - 56, T(s), Color(MagicData.ELEMENTS[el].c) if el != "" else Color("#e8dcc0"), true, 3.0)


static func raise(i: int, el: String, by: float) -> void:
	if not doing("wall"): return
	_say(el, FavourWords.TELL[el], part(i), el)
	if not el in FavourData.MAKES: return
	var q: Array = _d().parts[i]
	if q[0] >= 1 and q[1] == "stone": return      # (the stones are up, and there's no better)
	q[1] = el
	_grows(i, by)


static func _grows(i: int, by: float) -> void:
	var q: Array = _d().parts[i]
	var was: float = q[0]
	q[0] = minf(1.0, q[0] + by)
	Run.ring(part(i).x, part(i).y, 34, Color("#c9b48a"), .3)
	if q[0] >= 1 and was < 1:
		Sound.play("hit_earth", part(i), -2, .8)
		Save.save()


## With your hands: one at a time from the heap, and onto the first stretch that wants one.
static func gap_near(p: Vector2, reach := FavourData.PLACE) -> int:
	var best := -1
	var bd := reach
	for i in FavourData.PARTS:
		if _d().parts[i][0] >= 1: continue
		var d := p.distance_to(part(i))
		if d < bd:
			bd = d
			best = i
	return best


static func _lift(kind: String) -> void:
	var k := Grip.add_rock(Run.P.position, 13.0, 1)
	k.draw = func(ci: CanvasItem, p: Vector2, size: float) -> void: FavourArt.load_of(ci, kind, p, size, (Run.P.aim - Run.P.position).angle())
	k.place = _put_down
	k.prompt = _offer
	k.dropped = func() -> void: w.in_hand = null
	w.in_hand = k
	Grip.target = {"what": "carry", "rock": k}
	Grip.press()


static func _offer() -> String:
	if doing("wall"): return FavourWords.P_PUT if gap_near(Run.P.position) >= 0 else ""
	return FavourWords.P_GIVE[w.work.kind] if mode() == "work" and Run.P.position.distance_to(dest()) < FavourData.PLACE + 24 else ""


static func _put_down() -> void:
	if _offer() == "": return
	Grip.drop_rock(w.in_hand)
	w.in_hand = null
	Sound.play("hit_earth", Run.P.position, -4, 1.1)
	if doing("wall"):
		_stone(gap_near(Run.P.position), "you")
		_family()
	else: _given()


static func _stone(i: int, who: String) -> void:
	if i < 0: return
	var q: Array = _d().parts[i]
	if q[1] == "" or q[0] <= 0: q[1] = "stone"      # (a stone on ice is a stretch of ice)
	_grows(i, FavourData.STONE[who])


## Wat and Nell come as soon as they see you bend down.
static func _family() -> void:
	if not w.help.is_empty(): return
	for id in ["wat", "nell"]:
		var m := Mates.add(w.world, Mate.make(id, Run.people[id].at, Mate.pic(id, ""), 3))
		m.busy = id == "nell"
		m.prized = id == "nell"
		m.brave = 1 if id == "wat" else 0
		w.help[id] = {"m": m, "leg": "go", "t": 0.0, "i": -1}
	w.help.wat.m.say(FavourWords.WAT_COMES, true)


static func _help(dt: float) -> void:
	for id in w.help:
		var h: Dictionary = w.help[id]
		var m: Mate = h.m
		if not m.standing() or m.crouched(): continue
		match h.leg:
			"go":
				m.home = sq(FavourData.HEAP) + Vector2(-34 if id == "nell" else 6, -40)
				if m.position.distance_to(m.home) < 22:
					h.t += dt
					if h.t > FavourData.LOADS:
						h.t = 0.0
						h.i = _next_gap(id)
						h.leg = "bring" if h.i >= 0 else "wait"
			"bring":
				if h.i < 0 or _d().parts[h.i][0] >= 1: h.i = _next_gap(id)
				if h.i < 0:
					h.leg = "wait"
					continue
				m.home = part(h.i) + Vector2(-46, 0)
				if m.position.distance_to(m.home) < 24:
					_stone(h.i, id)
					h.leg = "go"
			"wait":
				h.t += dt
				if h.t > 1:
					h.t = 0.0
					h.leg = "go"
	w.bark -= dt
	if w.bark > 0: return
	w.bark = randf_range(7, 11)
	w.i += 1
	var id: String = "nell" if w.i % 3 == 2 else "wat"
	var m: Mate = w.help[id].m
	if m.standing(): m.say(FavourWords.HAND[id][(w.i / 2) % FavourWords.HAND[id].size()], true)


## Wat goes from the north end, and Nell from the south.
static func _next_gap(id: String) -> int:
	for n in FavourData.PARTS:
		var i: int = n if id == "wat" else FavourData.PARTS - 1 - n
		if _d().parts[i][0] < 1: return i
	return -1


static func _foes() -> Array: return Run.E.filter(func(e): return e.hp > 0 and e.has_meta("favour"))
static func _come(kinds: Array, from: Vector2, along: Callable, aggro := false) -> void:
	for i in kinds.size():
		var e := Enemy.make(kinds[i], from + Vector2(20 * (i % 2), (i - kinds.size() / 2.0 + .5) * 62), int(Rules.zone_levels(FavourData.ZONE)[0]) + (1 if aggro else 0))
		e.set_meta("favour", true)
		e.aggro = aggro
		if along.is_valid(): e.march = along.call(i)
		w.world.add_creature(e)
		Run.ring(e.x, e.y, 40, Color("#ff9a4a"), .5)


static func _wall(dt: float) -> void:
	if not w.help.is_empty(): _help(dt)
	var n := up()
	var foes := _foes()
	if w.waves < FavourData.WAVES.size() and n >= FavourData.WAVES[w.waves]:
		w.waves += 1
		# (over what is up, first of all)
		_come(FavourData.KINDS, sq(FavourData.FROM), func(i: int) -> Array:
			var up_ := range(FavourData.PARTS).filter(func(k): return _d().parts[k][0] > 0)
			var p := part(up_[(i + w.waves) % up_.size()])
			return [p + Vector2(60, 0), p, p + Vector2(-8, 30), p + Vector2(10, -34), p, p + Vector2(-300, 40)])
		foes = _foes()
	for i in FavourData.PARTS:
		var q: Array = _d().parts[i]
		if q[0] <= 0: continue
		for e in foes:
			if e.position.distance_to(part(i)) > FavourData.TREAD_R: continue
			q[0] = maxf(0, q[0] - FavourData.TREADS[q[1]] * dt)
			_say("trod", FavourWords.TROD, part(i))
	if n == FavourData.PARTS and foes.is_empty():
		_d().how = "hand" if _d().parts.all(func(q): return q[1] == "stone") else "magic"
		_told(FavourWords.RAISED)
		for id in w.help: w.help[id].m.home = _at(id)


static func _at(id: String) -> Vector2:
	var n: Dictionary = Quests._npc(id)
	return Vector2(n.x, n.y)


## Done: it's for whoever asked to say so.
static func _told(s: String) -> void:
	var d := _d()
	d.state = "tell"
	if w.in_hand != null: Grip.drop_rock(w.in_hand)      # (the one in your arms isn't needed)
	w.in_hand = null
	Save.d.quests[FavourData.QUESTS[d.pick]].state = "ready"
	Run.toast(T(s), Color("#cfe8b0"))
	Sound.play("learn", null, -4)
	Save.save()


# ---------------------------------------------------------------- the pasture

static func _grass() -> void:
	w.grass = []
	for i in FavourData.PATCHES.size():
		w.grass.append({"p": sq(FavourData.PATCHES[i]), "ash": 1.0, "keeps": 0.0, "new": 0.0, "burnt": 0.0, "e": Spire._stand_in(w.world, sq(FavourData.PATCHES[i]), 1.5, "favour-grass%d" % i)})
	_flock(sq([53.6, 33.8]), 120.0)


## The goats you brought out of the ring, here instead of in their pen.
static func _flock(p: Vector2, r: float) -> void:
	w.goats = []
	var all: Array = Herd._d().out
	for k in all.size():
		var a := TAU * k / all.size() + .4
		w.goats.append({"i": int(all[k]), "p": p + Vector2(cos(a), sin(a) * .7) * r, "dir": randf() * TAU, "walk": 0.0, "to": null, "t": randf_range(1, 4), "a": 1.0, "go": false, "slot": k})
	Herd.w.goats = []


static func clean(i: int, el: String, held: bool) -> void:
	if not doing("pasture"): return
	var g: Dictionary = w.grass[i]
	_say(el, FavourWords.GRASS[el], g.p, el)
	if el == "fire":
		g.ash = 1.0
		g.burnt = 1.0
		g.new = 0.0
	if not FavourData.CLEANS.has(el): return
	var was: float = g.ash
	g.ash = maxf(0, g.ash - (FavourData.CLEAN_HELD if held else FavourData.CLEANS[el]))
	g.keeps = maxf(g.keeps, FavourData.KEEPS[el])
	if el == "plant":
		g.new = minf(1, g.new + (.1 if held else .5))
		g.burnt = maxf(0, g.burnt - .5)
	if el == "wind" and was > .1:
		var o: Dictionary = w.grass[(i + 1) % w.grass.size()]
		if o.keeps <= 0: o.ash = minf(1, o.ash + (was - g.ash) * FavourData.BLOWN)
		for k in 9: w.items.append({"puff": true, "p": g.p + Vector2(randf_range(-60, 60), randf_range(-50, 50)), "to": o.p + Vector2(randf_range(-60, 60), randf_range(-50, 50)), "t": -k * .04, "secs": .9})
	Run.ring(g.p.x, g.p.y, 60, Color(MagicData.ELEMENTS[el].c), .3)


static func _pasture(dt: float) -> void:
	for g in w.grass: g.keeps = maxf(0, g.keeps - dt)
	w.falls -= dt
	if w.falls <= 0:
		w.falls = FavourData.FALLS
		var bare: Array = w.grass.filter(func(g): return g.keeps <= 0 and g.ash < 1)
		if not bare.is_empty():
			var g: Dictionary = bare[randi() % bare.size()]
			g.ash = minf(1, g.ash + FavourData.FALLEN)
			for k in 12: w.items.append({"puff": true, "p": g.p + Vector2(randf_range(40, 160), randf_range(-160, -60)), "to": g.p + Vector2(randf_range(-70, 70), randf_range(-60, 60)), "t": -k * .06, "secs": 1.3})
			_say("ash", FavourWords.ASH, g.p)
	var ok: bool = w.grass.all(func(g): return g.ash <= FavourData.CLEAN)
	w.eats = w.eats + dt if ok else 0.0
	if ok and w.eats - dt <= 0: Run.toast(T(FavourWords.EATING), Color("#cfe8b0"))
	# they go to whatever is greenest
	for g in w.goats:
		g.t -= dt
		if g.to != null:
			if _step(g, g.to, 52 * dt): g.to = null
		elif g.t <= 0:
			g.t = randf_range(3, 7)
			var list: Array = w.grass.duplicate()
			list.sort_custom(func(a, b): return a.ash < b.ash)
			g.to = list[(g.i + randi() % 2) % (list.size() if ok else 3)].p + Vector2(randf_range(-66, 66), randf_range(-50, 50))
	w.bark -= dt
	if w.bark <= 0:
		w.bark = randf_range(9, 14)
		w.i += 1
		if Run.P.position.distance_to(sq(FavourData.JOSS)) < 560: Run.bubble = {"who": "joss", "text": T(FavourWords.J_GRASS[w.i % 3]), "t": 4.0}
	if w.eats > FavourData.EATS:
		_d().how = "washed"
		_told(FavourWords.FED)


static func _step(g: Dictionary, to: Vector2, by: float) -> bool:
	if g.p.distance_to(to) > .5: g.dir = lerp_angle(g.dir, (to - g.p).angle() + PI / 2, .2)
	g.p = g.p.move_toward(to, by)
	g.walk += by
	return g.p.distance_to(to) < 5


# ---------------------------------------------------------------- the night

static func start_night() -> void: _enter("night", sq(FavourData.NIGHT_YOU))


static func _enter(what: String, at: Vector2) -> void:
	_next = what
	((Smoke.w if w.is_empty() else w).world as GameWorld).enter_zone(FavourData.ZONE, at)
	Run.fade = 2.2


static func _night() -> void:
	Sight.night = true
	Sight.lamps = func() -> Array: return FavourData.LAMPS.map(func(l): return [sq(l[0]), l[1], l[2] * (1 + .05 * sin(Run.time * 9)), null, l[3]]) + ([[_at("wenna"), 260.0, .9, null, "#ffd9a0"]] if w.get("ph", "") == "night" and w.ends >= 0 and _d().caught else [])
	Night.faint = func() -> Array: return [[sq(FavourData.DOG), 120.0, .5, null, "#c9d4ff"], [sq(FavourData.MEADOW), 330.0, .4, null, "#b8d0ff"]]
	Night.lay(w.zone)
	_flock(sq([68.0, 38.6]), 80.0)
	w.dog = {"wake": 0.0, "ear": 0}
	w.trail = []
	w.title = FavourWords.NIGHT
	Run.toast(T(FavourWords.NIGHT_SAY), Color("#cfd8ff"))


static func fed() -> int: return w.goats.filter(func(g): return g.p.distance_to(sq(FavourData.MEADOW)) < FavourData.MEADOW_R).size()


static func _nightly(dt: float) -> void:
	var P := Run.P
	if w.ends >= 0: return _ends(dt)
	var walks: bool = P.move.length() > .2
	# one after another, along where you have been
	if w.trail.is_empty() or w.trail[-1].distance_to(P.position) > 14: w.trail.append(P.position)
	if w.trail.size() > 90: w.trail.pop_front()
	var noise := 0.0
	var dog := sq(FavourData.DOG)
	for g in w.goats:
		var there: bool = g.p.distance_to(sq(FavourData.MEADOW)) < FavourData.MEADOW_R * .8 and P.position.distance_to(sq(FavourData.MEADOW)) < FavourData.MEADOW_R
		var last: bool = not there and P.position.distance_to(sq(FavourData.MEADOW)) < FavourData.MEADOW_R      # (the last ones come in by themselves)
		g.go = (walks and not P.running or last) and not there and g.p.distance_to(P.position) < FavourData.NEAR and g.p.distance_to(P.position) > (54 + 22 * g.slot if not last else 40)
		if not g.go: continue
		var to: Vector2 = P.position
		for k in range(w.trail.size() - 1, -1, -1):      # (the nearest point of your way, and on from there)
			if w.trail[k].distance_to(g.p) < 40:
				to = w.trail[mini(k + 3, w.trail.size() - 1)]
				break
		var next: Vector2 = g.p.move_toward(to + Vector2.from_angle(g.i * 2.1) * 12, FavourData.PACE * dt)
		if Run.zone.bad_step(next, 8): next = g.p.move_toward(P.position, FavourData.PACE * dt)
		if g.p.distance_to(next) > .1: g.dir = lerp_angle(g.dir, (next - g.p).angle() + PI / 2, minf(1, dt * 7))
		g.walk += g.p.distance_to(next)
		g.p = next
		noise += FavourData.GOAT * clampf(1 - g.p.distance_to(dog) / FavourData.HEARS, 0, 1) * 1.6
	if P.running and walks:
		noise += FavourData.RUNS * clampf(1.15 - P.position.distance_to(dog) / FavourData.HEARS, 0, 1)
		if randf() < dt * .7 and not w.goats.is_empty(): Sound.play("sheep", w.goats[randi() % w.goats.size()].p, -6, 1.25)
	elif walks: noise += .1 * clampf(1 - P.position.distance_to(dog) / 200, 0, 1)
	var D: Dictionary = w.dog
	D.wake = clampf(D.wake + (noise if noise > .004 else -FavourData.CALMS) * dt, 0, 1)
	var ear: int = FavourData.EARS.filter(func(k): return D.wake >= k).size()
	if ear > D.ear:
		Run.txt(dog.x, dog.y - 40, T(FavourWords.EAR if ear == 1 else FavourWords.GROWL), Color("#ffe0a0") if ear == 1 else Color("#ff9a7a"), true, 2.4)
		if P.position.distance_to(dog) > 420: Run.toast(T(FavourWords.EAR if ear == 1 else FavourWords.GROWL), Color("#ffe0a0"))
		Sound.play("groan", dog, -8 + ear * 3, 1.9)
	D.ear = ear
	if D.wake >= 1:
		_d().caught = true
		w.ends = 0.0
		w.goats.map(func(g): g.to = sq(FavourData.FIELD) + Vector2(randf_range(-90, 90), randf_range(-50, 50)))
		Run.toast(T(FavourWords.BARKS), Color("#ff9a7a"))
		for k in 3: Run.after(.35 * k, func(): Sound.play("groan", dog, 2, 2.6))
		w.scene = FavourWords.CAUGHT.duplicate()
		w.t = -1.6
		return
	if P.position.distance_to(sq(FavourData.MEADOW)) < FavourData.MEADOW_R and not walks:
		var n := fed()
		if n == w.goats.size():
			w.ends = 0.0
			w.goats.map(func(g): g.to = sq(FavourData.FIELD) + Vector2(randf_range(-110, 110), randf_range(-70, 40)))
			Run.toast(T(FavourWords.EAT), Color("#cfe8b0"))
		elif n > 0: _say("missing", FavourWords.LEAVE, P.position)


static func _ends(dt: float) -> void:
	w.ends += dt
	for g in w.goats: if g.to != null and _step(g, g.to, 60 * dt): g.to = null
	if _d().caught:
		if _speak(dt): return
	elif w.ends < FavourData.EATEN: return
	dawn()


static func dawn() -> void:
	var d := _d()
	d.how = "night"
	d.cold = Save.d.played + FavourData.COLD
	d.state = "tell"
	Save.d.quests[FavourData.QUESTS.pasture].state = "ready"
	Karma.shift(-5)
	Karma.word(FavourData.ZONE, "bad", 2.0 if d.caught else 1.0)
	People.add("wenna", "favour_caught" if d.caught else "favour_night")
	Save.save()
	_enter("", sq([71.0, 40.4]))
	Run.banner = {"name": T(FavourWords.DAWN), "sub": "", "t": 3.6}


static func wake_at(zone_id: String) -> Dictionary:
	if zone_id != FavourData.ZONE or mode() == "": return {}
	if mode() == "night":
		_next = "night"
		return {"zone": zone_id, "x": sq(FavourData.NIGHT_YOU).x, "y": sq(FavourData.NIGHT_YOU).y, "say": FavourWords.NIGHT_BACK}
	return {}


# ---------------------------------------------------------------- what is said in turn

## The next line of the scene when the last has been read. True while there is something left to say.
static func _speak(dt: float) -> bool:
	w.t += dt
	if w.t < 0: return true
	if w.scene.is_empty(): return false
	var q: Array = w.scene.pop_front()
	if q[0] == "":
		w.t = -2.6
		return true
	var s := T(q[1])
	var m := Mates.by(q[0])
	if m != null: m.say(q[1], true)
	else: Run.bubble = {"who": q[0], "text": s, "t": 2.4 + s.length() * .035}
	if q[1].begins_with("(") : Sound.play("canary", m.position if m != null else null, 0, .7)
	w.t = -(1.5 + s.length() * .038)
	return true


# ---------------------------------------------------------------- together

static func start_work() -> void:
	_d().agreed = true
	Save.save()
	_enter("work", sq(FavourData.WORK[_kind()].you))
static func _kind() -> String: return "wall" if pick() == "wall" else "hay"


static func _cast(who: Dictionary) -> void:
	for id in who:
		var q: Array = who[id]
		var m := Mates.add(w.world, Mate.make(id, sq(q), Mate.pic(id, ""), FavourData.LEVEL))
		m.look = deg_to_rad(q[2])
		m.busy = true
		m.prized = not FavourData.FIGHTS.has(id)
		Run.people[id].at = m.position


static func _work() -> void:
	var W: Dictionary = FavourData.WORK[_kind()]
	w.work = {"kind": _kind(), "n": 0, "st": "carry", "way": [], "said": 0}
	_cast(W.who)
	w.scene = FavourWords.START[_kind()].duplicate()
	w.t = -2.4
	w.title = FavourWords.TITLE[_kind()]


static func from() -> Vector2: return sq(FavourData.WORK[w.work.kind].from)
static func dest() -> Vector2:
	if w.work.kind == "hay": return sq(FavourData.WORK.hay.to)
	return part(mini(int(w.work.n * FavourData.PARTS / float(FavourData.WORK.wall.all)), FavourData.PARTS - 1), true)


static func _given() -> void:
	w.work.n += 1
	var said: Array = FavourWords.SAID[w.work.kind]
	if w.work.said < said.size():
		w.scene = said[w.work.said].duplicate()
		w.t = minf(w.t, 0.0) if w.scene.is_empty() else -.3
		w.work.said += 1
	if w.work.n >= FavourData.WORK[w.work.kind].yours: w.work.st = "sees"


static func _working(dt: float) -> void:
	var W: Dictionary = FavourData.WORK[w.work.kind]
	var K: Dictionary = w.work
	var talks := _speak(dt)
	match K.st:
		"sees":
			if not talks:
				K.st = "fight"
				K.t = 0.0
				K.said = 0
				for id in FavourData.FIGHTS:
					var m := Mates.by(id)
					m.busy = false
					m.brave = FavourData.FIGHTS[id]
				_come(FavourData.FOES, sq(W.came), Callable(), true)
				Run.shake = maxf(Run.shake, 3.0)
		"fight":
			K.t += dt
			if K.said < FavourWords.FIGHT.size() and K.t > 1.6 + 3.2 * K.said:
				var q: Array = FavourWords.FIGHT[K.said]
				Mates.by(q[0]).say(q[1], true)
				K.said += 1
			if _foes().is_empty() and K.t > 2 and Mates.people().all(func(m): return m.standing()):
				K.st = "whistle"
				w.scene = FavourWords.AFTER_FIGHT.duplicate()
				w.t = -1.4
				for id in FavourData.FIGHTS:
					Mates.by(id).brave = 0
					Mates.by(id).busy = true
		"whistle":
			if not talks:
				K.st = "chain"
				K.t = 0.0
				w.scene = FavourWords.CHAIN.duplicate()
				w.t = -.6
				_line_up(W)
		"chain":
			K.t += dt
			if K.n + K.way.size() < W.all and K.t > FavourData.PASSES:
				K.t = 0.0
				K.way.append(0.0)
			for i in K.way.size(): K.way[i] += dt / FavourData.PASSES
			if not K.way.is_empty() and K.way[0] >= W.chain.size() - 1:
				K.way.pop_front()
				K.n += 1
				Sound.play("hit_earth", dest(), -6, 1.1)
			if K.n >= W.all and not talks:
				K.st = "bread"
				w.scene = FavourWords.BREAD[K.kind].duplicate()
				w.t = -1.0
				var at := sq(W.loaf)
				var ids := ["wenna", "odger", "bess", "nell", "joss", "wat", "tansy"]
				for i in ids.size():
					var a := TAU * i / (ids.size() + 1) + PI * .75
					Mates.by(ids[i]).home = at + Vector2(cos(a) * 116, sin(a) * 98)
				_finish_work()
		"bread", "after":
			for m in Mates.people(): if m.going.length() < 8 and m.position.distance_to(m.home) < 24:
				m.look = lerp_angle(m.look, (sq(W.loaf) - m.position).angle(), .1)
				if m.id in ["odger", "bess", "nell", "joss", "wat"]: m.still_as = "sit"


## Both rows, one behind another, from the load to the place.
static func _line_up(W: Dictionary) -> void:
	var ids := ["odger", "joss", "tansy", "wat", "wenna"]
	for i in ids.size():
		var a := sq(W.chain[i])
		var b := sq(W.chain[mini(i + 1, W.chain.size() - 1)])
		var c := sq(W.chain[maxi(i - 1, 0)])
		Mates.by(ids[i]).home = a + (b - c).normalized().orthogonal() * (34 if i % 2 or i > 2 else -34)


static func _finish_work() -> void:
	var d := _d()
	d.how = "together"
	d.state = "tell"
	Save.d.quests[FavourData.QUESTS[d.pick]].state = "ready"
	for id in ["wenna", "tansy", "bess", "odger"]: People.add(id, "together")
	Karma.shift(6)
	Karma.word(FavourData.ZONE, "good", 4.0)
	Save.save()


static func eat() -> void:
	w.work.st = "after"
	var P := Run.P
	P.hp = P.max
	P.mana = P.max_mana
	Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + FavourData.REST)
	Sound.play("drink", P.position)
	Run.toast(T(FavourWords.ATE), Color("#ffe9a8"))
	finish()


## Whoever asked has said thank you (or you have eaten with all of them).
static func finish() -> void:
	var d := _d()
	d.state = "done"
	var id: String = FavourData.QUESTS[d.pick]
	Save.d.quests[id].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != id)
	Rules.gain_char_xp(FavourData.XP)
	var who := "wenna" if d.pick == "wall" else "tansy"
	if d.how != "together":
		People.add(who, "favour_" + d.how)
		Karma.word(FavourData.ZONE, "good", 2.0)
	Sound.play("learn")
	Save.save()


# ---------------------------------------------------------------- the foreman comes down

static func start_meeting() -> void: _enter("gather" if together() else "quarrel", sq(FavourData.MEET_YOU))


static func _meeting(what: String) -> void:
	Smoke._d().out = true
	var who: Dictionary = FavourData.ROUND
	if what == "quarrel": who = {"aldous": who.aldous, "wenna": who.wenna, "tansy": who.tansy}
	_cast(who)
	w.scene = (FavourWords.MEETING if what == "gather" else FavourWords.QUARREL).duplicate()
	if what == "gather" and Smoke.letter() != "wenna": w.scene[6] = ["wenna", FavourWords.NO_LETTER]
	w.t = -2.6


static func _met(dt: float) -> void:
	var d := _d()
	var last: String = "yes" if w.ph == "gather" else "quarrel"
	if _speak(dt) or d.met == last: return
	d.met = last
	if last == "yes":
		for id in ["aldous", "bess", "odger"]:
			People.add(id, "met")
			Mates.by(id).still_as = "sit"
		People.add("wenna", "met")
		Karma.shift(3)
		Sound.play("learn")
	else:
		People.add("aldous", "quarrel")
		Run.toast(T(FavourWords.QUARREL_END), Color("#ff9a7a"))
		Mates.by("wenna").home = sq([48, 58])
		Mates.by("tansy").home = sq([81, 48])
		Mates.by("aldous").home = sq([96, 62])
	Save.save()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	if w.has("title"):
		Run.banner = {"name": T(w.title), "sub": "", "t": 3.2}
		w.erase("title")
	for it in w.items: it.t += dt / it.secs
	w.items = w.items.filter(func(it): return it.t < 1)
	for m in Mates.people(): if mate(m.id) != null: Run.people[m.id].at = m.position
	match w.ph:
		"night": _nightly(dt)
		"work":
			_working(dt)
			_left = not w.work.st in ["bread", "after"]
		"gather", "quarrel": _met(dt)
		_:
			if doing("wall") and not w.parts.is_empty(): _wall(dt)
			elif doing("pasture") and not w.grass.is_empty(): _pasture(dt)
	# what is up stands in the way, once you aren't in it
	if w.body == null and wall() != "" and not Spill.lost("farm"):
		var e := ends_of(wall() == "black")
		var c: Vector2 = (e[0] + e[1]) / 2
		var clear := func(p: Vector2) -> bool: return Geometry2D.get_closest_point_to_segment(p, e[0], e[1]).distance_to(p) > FavourData.THICK
		if clear.call(Run.P.position) and (w.ph != "work" or w.work.st in ["bread", "after"]) and Mates.people().all(func(m): return clear.call(m.position)):
			w.body = Quarry._solid(w.zone, c, (e[1] - e[0]).angle(), Vector2(e[0].distance_to(e[1]), FavourData.THICK))


# ---------------------------------------------------------------- the button and the book

static func near(p: Vector2) -> String:
	if not on() or Grip.busy(): return ""
	if doing("wall") and up() < FavourData.PARTS and p.distance_to(sq(FavourData.HEAP)) < 92: return "favour:stone"
	if mode() == "work":
		if w.work.st == "carry" and p.distance_to(from()) < 112: return "favour:load"
		if w.work.st == "bread" and w.scene.is_empty() and p.distance_to(sq(FavourData.WORK[w.work.kind].loaf)) < 110: return "favour:bread"
	return ""


static func prompt(what: String) -> String:
	match what:
		"favour:load": return FavourWords.P_LOAD[w.work.kind]
		"favour:bread": return FavourWords.P_BREAD
	return FavourWords.P_STONE


static func use(what: String) -> void:
	match what:
		"favour:stone": _lift("stone")
		"favour:load": _lift("black" if w.work.kind == "wall" else "bale")
		"favour:bread": eat()


## With the book in your hands: the stretch, or the bit of grass, that is nearest.
static func answers(_el: String, verb: String) -> int:
	if not on() or verb != "create" or Run.P == null: return -1
	if doing("wall"): return gap_near(Run.P.position, 230.0)
	if not doing("pasture"): return -1
	var best := -1
	var bd := 210.0
	for i in w.grass.size():
		var d: float = Run.P.position.distance_to(w.grass[i].p)
		if d < bd:
			bd = d
			best = i
	return best
static func answer_at(i: int) -> Vector2: return part(i) if pick() == "wall" else w.grass[i].p
static func answer_name() -> String: return FavourWords.HERE if pick() == "wall" else FavourWords.HERE_GRASS
static func conjure(el: String, verb: String, i: int) -> void:
	var note := "favour:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	if pick() == "wall": raise(i, el, 1.0)
	else:
		clean(i, el, false)
		if el in ["water", "steam", "plant"]: w.grass[i].ash = 0.0


# ---------------------------------------------------------------- the people

## Those who are a body of their own just now.
static func mate(id: String) -> Mate: return Mates.by(id) if on() and (w.ph != "" or w.help.has(id)) else null
static func absent(id: String, zone: Zone) -> bool:
	if zone == null or zone.id != FavourData.ZONE or not on(): return false
	if w.ph == "night": return id != "wenna" or w.ends < 0 or not _d().caught
	return w.ph in ["gather", "quarrel"] and Mates.by(id) == null and id != "bryn"
static func home(id: String) -> Variant:
	if on() and id == "joss" and doing("pasture"): return sq(FavourData.JOSS)
	return null
static func hurry(_id: String) -> bool: return false


static func now() -> String:
	var S: Dictionary = FavourWords.STEPS
	if mode() == "night": return S.night
	if mode() == "work":
		var K: Dictionary = w.work
		if K.st in ["carry", "sees"]: return T(S.work).format({"n": K.n, "m": FavourData.WORK[K.kind].yours})
		return S.fight if K.st == "fight" else S.chain if K.st in ["whistle", "chain"] else S.bread
	if state() == "tell": return S.tell_wall if pick() == "wall" else S.tell_pasture
	return T(S.wall).format({"n": up()}) if pick() == "wall" else S.pasture


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	for id in FavourData.QUESTS.values(): Save.d.quests.erase(id)
	Save.d.favour = {}
	Save.d.flow = {"state": "done", "end": "held", "led": [[0, "gate"], [1, "sand"], [2, "crust"]]}
	Save.d.herd = {"state": "done", "end": "all", "out": [0, 1, 2, 3, 4, 5], "kid": true}
	Save.d.troubles.dryfield = {"state": "done", "at": Save.d.played, "el": "water", "fit": "perfect", "look": "", "by": "you"}
	Run.trouble = {}
	var d := _d()
	var at: Array = [46.0, 58.4]
	var to := ""
	match what:
		"wall", "pasture": at = [39.0, 54.0] if what == "wall" else [79.6, 29.6]
		"string", "grass", "night", "work", "hay", "up", "black", "after", "gather", "quarrel":
			d.pick = "pasture" if what in ["grass", "night", "hay"] else "wall"
			d.state = "do"
			Commission.start(FavourData.QUESTS[d.pick])
			if what == "string": at = [43.0, 50.0]
			if what == "grass": at = [58.0, 38.6]
			if what in ["night", "work", "hay"]:
				to = "night" if what == "night" else "work"
				at = FavourData.NIGHT_YOU if what == "night" else FavourData.WORK[_kind()].you
			if what in ["up", "black", "after", "gather"]:
				d.how = "hand" if what == "up" else "together"
				d.state = "done"
				Save.d.quests[FavourData.QUESTS.wall].state = "done"
				if what == "black": at = [56.0, 52.0]
			if what in ["gather", "quarrel"]:
				Smoke._d().merge({"state": "done", "post": true, "out": true}, true)
				at = FavourData.MEET_YOU
				to = what
	_next = to
	world.enter_zone(FavourData.ZONE, sq(at))

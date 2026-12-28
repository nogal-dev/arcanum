class_name Props
extends Node2D
## "Props" (v0.165; places and numbers in PropsData, words in PropsWords, who says what in PropsTalk): Rimewater's fourth quest. The wall of
## ice has moved, and is to be propped with the only thing they have too much of: Leif has made three boxes out of the beds, you fill them with
## water, and the beat makes a pillar of what is in them. Until then it is water, and what lives in the ice comes to it and knocks it out. The
## street's is filled with magic or with their buckets; the lake's fills by itself, once the ice in it is open; the cut's takes three blocks and
## the water between them. And, box or no box, whoever lives under the wall can be told to go up to the ledge.
##
## Save.d.props: state "" / "told" / "set" (the three stand: talk to Leif) / "done"; ice: how much of each box is frozen, 1 when it is a prop;
## seated: blocks in the cut; at: where the others lie; up: who has gone up to the ledge; no: who said they would stay; trod: you have seen them do it.

## {world, zone, rest, ring: the beat's a frame ago, box: {id: {p, half, water, hole, body, e, clock, came, hit}}, blocks: [{p, body, thing}],
## there: who is up on the ledge already, groan, say_at, bark}
static var w := {}
static var _full = null
static var live: Props = null
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * PropsData.T
static func _is() -> bool: return Save.d.get("props") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("props")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.props = {}
	Save.d.props.merge({"state": "", "ice": {"street": 0.0, "lake": 0.0, "cut": 0.0}, "seated": -1, "at": [], "up": [], "no": [], "trod": false})
	_full = Save.d.props
	return Save.d.props
static func state() -> String: return Save.d.props.get("state", "") if _is() else ""
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func open() -> bool: return Missing.state() == "done" and not Karma.hostile(PropsData.ZONE)
static func calls() -> bool: return on() and state() == "" and open() and w.rest <= 0
static func stands(id: String) -> bool: return _is() and float(_d().ice[id]) >= 1
## How many of the three hold the wall, for whoever goes in later.
static func count() -> int: return PropsData.BOXES.keys().filter(stands).size() if _is() else 0
static func end() -> String: return "" if state() != "done" else "whole" if count() == 3 else "part"
## Has everybody gone up who would?
static func all_up() -> bool: return _is() and PropsData.ASKED.all(func(id): return _d().up.has(id))
static func ragna() -> bool: return not Missing.absent("ragna")


static func gone_up(id: String) -> bool:
	if not _is(): return false
	if id == "leif": return state() == "done" and _d().up.size() >= 3
	return _d().up.has(PropsData.WITH.get(id, id))


static func home(id: String) -> Variant:
	if not on(): return null
	if id == "leif" and state() == "" and calls(): return sq(PropsData.LEIF_AT)
	if state() == "": return null
	if gone_up(id) and w.there.has(id): return sq(PropsData.UP[id])
	if id == "eskil": return sq(PropsData.ESKIL)
	if state() == "done": return null
	if id == "leif": return _way(at_cut())
	if id == "ragna" and not stands("cut"): return sq(PropsData.RAGNA_CUT if _d().seated >= 3 else PropsData.RAGNA_AT)
	return sq(PropsData.ROW[id]) if PropsData.ROW.has(id) and not stands("street") and not gone_up(id) else null
static func hurry(id: String) -> bool: return on() and state() in ["", "told", "set"] and (id == "leif" and (calls() or state() != "") or state() != "" and PropsData.ROW.has(id))
## Leif, to the quarry or back to the street: the next corner of his way.
static func _way(north: bool) -> Vector2:
	var q: Vector2 = Run.people.leif.at / PropsData.T if Run.people.has("leif") else Vector2(PropsData.LEIF_AT[0], PropsData.LEIF_AT[1])
	var W := PropsData.WAY
	if north: return sq(W[2] if q.y > 57 and q.x < 94.5 else W[1] if q.y > 56.5 else W[0] if q.y > 41 else PropsData.LEIF_CUT)
	return sq(W[0] if q.y < 39.5 else W[1] if q.y < 55.5 else W[2] if q.y < 64 and q.x > 94 else PropsData.LEIF_AT)
## Without Ragna, Leif sees to the water in the cut.
static func at_cut() -> bool: return state() == "told" and not ragna() and not stands("cut") and _d().seated >= 3


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	if zone.id != PropsData.ZONE or not zone.map.has("pulse"): return
	w = {"world": world, "zone": zone, "rest": 0.0 if open() else PropsData.REST, "ring": -1.0, "box": {}, "blocks": [], "there": PropsData.UP.keys().filter(gone_up), "groan": -1.0, "say_at": -9.0, "bark": 4.0}
	live = Props.new()
	live.name = "Props"
	zone.add_child(live)
	if state() != "": _build()


func _ready() -> void:
	z_index = 1
	Shade.join(self)
	_words = Node2D.new()
	_words.z_index = 9
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


static func tell(s: String, p := Vector2.INF, c := "#cfeaff") -> void:
	if Run.time - float(w.say_at) < 1.2: return
	w.say_at = Run.time
	var q: Vector2 = Run.P.position + Vector2(0, -60) if p == Vector2.INF else p
	Run.txt(q.x, q.y, T(s), Color(c), true, 2.6)


# ---------------------------------------------------------------- the boxes and the blocks

static func _build() -> void:
	for id in PropsData.BOXES:
		var q: Dictionary = PropsData.BOXES[id]
		var b := {"p": sq(q.p), "half": sq(q.half), "water": 0.0, "hole": 0.0, "e": null, "clock": 0.0, "came": 0, "hit": 0.0, "at": -9.0}
		b.body = Quarry._solid(w.zone, b.p, 0, b.half * 2 + Vector2(14, 14))
		if not stands(id): b.e = Spire._stand_in(w.world, b.p, 1.0, "leifbox-" + id)      # (the mine has its own props, and the Forge its moulds)
		w.box[id] = b
	var d := _d()
	if d.seated < 0:
		d.seated = 2 if ragna() else 0
		d.at = [PropsData.BLOCK_NEAR.duplicate()] if ragna() else PropsData.BLOCKS.duplicate(true)
	for q in d.at: _block(sq(q))


static func _block(p: Vector2) -> void:
	var k := {"p": p, "body": Quarry._solid(w.zone, p, 0, Vector2.ONE * PropsData.BLOCK * 2)}
	k.thing = {"r": PropsData.BLOCK, "at": func() -> Vector2: return k.p, "sides": Grip.four_sides, "aside": true,
		"speed": func() -> float: return PropsData.HELPED if Props.ragna() else PropsData.SPEED,
		"shift": func(way: Vector2, by: float) -> bool: return Props._shift(k, way, by), "say": PropsWords.P_BLOCK}
	Grip.things.append(k.thing)
	w.blocks.append(k)


static func _free(k: Dictionary, p: Vector2) -> bool:
	if Heights.step(w.zone, k.p, p) != 0: return false
	var q := PhysicsShapeQueryParameters2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2.ONE * (PropsData.BLOCK * 2 - 3)
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = Zone.L_WALK
	q.exclude = [k.body.get_rid(), w.box.cut.body.get_rid()]
	return w.zone.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


static func _shift(k: Dictionary, way: Vector2, by: float) -> bool:
	var to: Vector2 = k.p + way * by
	# (it slides in along the mouth, and nowhere else into the box)
	var m := sq(PropsData.MOUTH)
	if absf(to.x - m.x) < PropsData.IN and absf(to.y - m.y) < PropsData.IN:
		_seat(k)
		return false      # (it is out of your hands)
	var c: Dictionary = w.box.cut
	if absf(to.x - c.p.x) < c.half.x + PropsData.BLOCK and absf(to.y - c.p.y) < c.half.y + PropsData.BLOCK: return false
	if not _free(k, to): return false
	k.p = to
	k.body.position = to
	_lie()
	return true
static func _lie() -> void: _d().at = w.blocks.map(func(k): return [k.p.x / PropsData.T, k.p.y / PropsData.T])


static func _seat(k: Dictionary) -> void:
	if Grip.pushing() and is_same(Grip.held.thing, k.thing): Grip.let_go()
	Grip.things = Grip.things.filter(func(t): return not is_same(t, k.thing))
	w.blocks = w.blocks.filter(func(o): return not is_same(o, k))
	k.body.queue_free()
	_d().seated += 1
	_lie()
	Sound.play("creak", w.box.cut.p, 0, .8)
	tell(PropsWords.SEATED, w.box.cut.p + Vector2(0, -60))
	Save.save()


# ---------------------------------------------------------------- the water

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("leifbox-")
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on(): return
	var id := e.trouble.trim_prefix("leifbox-")
	var b: Dictionary = w.box[id]
	var held := form in SpireData.HELD_FORMS
	if stands(id) or not held and Run.time - float(b.at) < .1: return
	b.at = Run.time
	var k: float = PropsData.POUR_HELD if held else float(PropsData.POURS.get(form, PropsData.POUR))
	if id == "lake" and PropsData.OPENS.has(el) and b.hole < 1 and b.water <= 0: return _crack(PropsData.HELD if held else float(PropsData.OPENS[el]))
	match el:
		"water": pour(id, k)
		"steam": pour(id, k * PropsData.STEAM)
		"frost": if b.water > 0: freeze(id)
		"fire":
			var by: float = PropsData.DRIES.fire * (.12 if held else 1.0)
			if b.water > 0: b.water = maxf(0, b.water - by)
			else: _d().ice[id] = maxf(0, _d().ice[id] - by)
		_: if not held: tell(PropsWords.NOTHING, b.p + Vector2(0, -60), "#c9b9a4")


## Room left for water; in the cut, only between the blocks.
static func pour(id: String, k: float, quiet := false) -> void:
	var b: Dictionary = w.box[id]
	if id == "cut":
		if _d().seated < 3:
			if not quiet: tell(PropsWords.OPEN, b.p + Vector2(0, -60), "#c9b9a4")
			return
		k *= PropsData.GAPS
	var room: float = 1.0 - _d().ice[id]
	if b.water >= room: return
	b.water = minf(room, b.water + k)
	if not quiet: Sound.play("hit_water", b.p, -4, .8)
	if b.water >= room: tell(PropsWords.POURED, b.p + Vector2(0, -60))


## The lake's: the ice inside the box, and what is under it wants to come up.
static func _crack(by: float) -> void:
	var b: Dictionary = w.box.lake
	if b.hole >= 1: return
	b.hole = minf(1, b.hole + by)
	Sound.play("hit_frost", b.p, -4, 1.0)
	if b.hole >= 1: tell(PropsWords.HOLE, b.p + Vector2(0, -60))


static func freeze(id: String) -> void:
	var b: Dictionary = w.box[id]
	var d := _d()
	if stands(id) or b.water <= 0: return
	d.ice[id] = minf(1, d.ice[id] + b.water)
	if d.ice[id] > .985: d.ice[id] = 1.0
	b.merge({"water": 0.0, "hole": 0.0, "clock": 0.0}, true)
	Sound.play("hit_frost", b.p, 2, .7)
	Run.ring(b.p.x, b.p.y, 90, Color("#dff4ff"), .5)
	if not stands(id):
		tell(PropsWords.HALF, b.p + Vector2(0, -60))
		return Save.save()
	Run.E.erase(b.e)
	b.e.queue_free()
	b.e = null
	Sound.play("creak", b.p, 2, .6)
	Run.shake = maxf(Run.shake, .3)
	Run.toast(T(PropsWords.FROZE), Color("#cfeaff"))
	if count() == 3:
		w.groan = 2.4
		if d.state == "told": d.state = "set"
	Save.save()


## (the book)
static func answers(el: String, verb: String) -> Dictionary:
	if not on() or state() == "" or verb != "create" or not el in ["water", "frost"]: return {}
	for id in w.box:
		var b: Dictionary = w.box[id]
		if stands(id) or Run.P.position.distance_to(b.p) > TroubleData.CONJURE.reach + 80: continue
		if el == "frost" and b.water > 0 or el == "water" and b.water < 1.0 - _d().ice[id] and (id != "cut" or _d().seated >= 3): return {"p": b.p, "name": PropsWords.HERE, "id": id}
	return {}
static func conjure(el: String, verb: String, id: String) -> void:
	var note := "props:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	if el == "water": pour(id, PropsData.BOOK)
	else: freeze(id)


## (Pulse.lands) What ends on a box is the box's, and not the lake's.
static func covers(p: Vector2) -> bool:
	if not on() or not w.box.has("lake"): return false
	var b: Dictionary = w.box.lake
	return absf(p.x - b.p.x) < b.half.x + 50 and absf(p.y - b.p.y) < b.half.y + 50


# ---------------------------------------------------------------- what comes to it

static func _gap(b: Dictionary, p: Vector2) -> Vector2: return Vector2(clampf(p.x, b.p.x - b.half.x, b.p.x + b.half.x), clampf(p.y, b.p.y - b.half.y, b.p.y + b.half.y))
static func _mine(id: String) -> Array: return Run.E.filter(func(e): return e.hp > 0 and e.trouble == "" and e.get_meta("props", "") == id)


static func _drawn(id: String, dt: float) -> void:
	var b: Dictionary = w.box[id]
	var loose: bool = b.water > PropsData.WET
	if loose:
		b.clock += dt
		if b.clock >= PropsData.FIRST and b.came < PropsData.ALL and _mine(id).size() < PropsData.MOST:
			b.clock = PropsData.FIRST - PropsData.EVERY
			_climb(id)
	for e in _mine(id):
		if e.frozen > 0 or e.stun > 0: continue
		if not loose:
			if not e.march.is_empty():
				e.march = []
				e.aggro = true
			continue
		var near := _gap(b, e.position)
		if e.position.distance_to(near) < PropsData.TREAD:
			e.march = []
			e.hx = e.position.x
			e.hy = e.position.y
			e.st.water = maxf(e.st.water, 1.0)      # (so the beat catches it at it)
			b.water = maxf(0, b.water - PropsData.SPILLS * dt * (1.0 if id != "cut" else 2.0))
			_d().trod = true
			if fmod(Run.time, .5) < dt: Sound.play("hit_water", b.p, -12, 1.3)
			tell_knock(b)
		elif not e.aggro and e.march.is_empty(): e.march = [near]
static func tell_knock(b: Dictionary) -> void:
	if Run.time - float(b.hit) < 4: return
	b.hit = Run.time
	Run.txt(b.p.x, b.p.y - 64, T(PropsWords.KNOCKED), Color("#ffb0a0"), true, 2.2)


static func _climb(id: String) -> void:
	var b: Dictionary = w.box[id]
	var from: Array = PropsData.FROM[id]
	var p := sq(from[b.came % from.size()])
	b.came += 1
	var e := Enemy.make("rimeling", p, int(Rules.zone_levels(PropsData.ZONE)[0]))
	e.set_meta("props", id)
	e.march = [_gap(b, p)]
	w.world.add_creature(e)
	Run.ring(p.x, p.y, 44, Color("#dff4ff"), .5)
	Sound.play("hit_frost", p, -6, 1.2)


# ---------------------------------------------------------------- each frame, and the button

static func update(dt: float) -> void:
	if not on(): return
	if state() == "":
		if w.rest > 0 and open() and Run.trouble.is_empty(): w.rest -= dt
		return
	var P := Run.P.position
	var was: float = w.ring
	w.ring = Pulse.w.ring
	for id in w.box:
		if stands(id): continue
		var b: Dictionary = w.box[id]
		if b.water > 0 and w.ring >= 0:
			var far: float = b.p.distance_to(Pulse.w.heart)
			if far > maxf(was, 0.0 if was >= 0 else -1.0) and far <= w.ring:
				freeze(id)
				if stands(id): continue
		if P.distance_to(b.p) > PropsData.NEAR: continue
		if id == "lake" and b.hole >= 1: pour(id, PropsData.RISES * dt, true)
		if state() == "told" and not (id == "lake"): _hands(id, dt)
		_drawn(id, dt)
	if w.groan > 0:
		w.groan -= dt
		if w.groan <= 0:
			Sound.play("groan", null, 2, .5)
			Run.shake = maxf(Run.shake, .6)
			Run.toast(T(PropsWords.GROANS), Color("#cfeaff"))
	for id in PropsData.UP: if gone_up(id) and not w.there.has(id) and Run.people.has(id) and Run.talk_to != id:
		if P.distance_to(Run.people[id].at) > PropsData.UNSEEN and P.distance_to(sq(PropsData.UP[id])) > PropsData.UNSEEN:
			w.there.append(id)
			Run.people[id].at = sq(PropsData.UP[id])


## Whoever is at the buckets, and in their place.
static func crew() -> Array: return PropsData.ROW.keys().filter(func(id): return not gone_up(id) and Run.people.has(id) and Run.people[id].at.distance_to(sq(PropsData.ROW[id])) < 60) if state() == "told" and not stands("street") else []


static func _hands(id: String, dt: float) -> void:
	if id == "street": pour(id, PropsData.HAND * crew().size() * dt, true)
	elif _d().seated >= 3:
		var who := "ragna" if ragna() else "leif"
		if Run.people.has(who) and Run.people[who].at.distance_to(w.box.cut.p) < 260: pour(id, PropsData.LEIF * dt / PropsData.GAPS, true)


static func near(p: Vector2) -> String:
	if not on() or state() == "" or Grip.busy() or stands("lake"): return ""
	var b: Dictionary = w.box.lake
	return "props:strike" if b.hole < 1 and b.water <= 0 and p.distance_to(_gap(b, p)) < PropsData.BY_BAR else ""
static func use(_what: String) -> void:
	var b: Dictionary = w.box.lake
	if Run.time - float(b.at) < PropsData.STRIKE_EVERY: return
	b.at = Run.time
	Sound.play("hit_steel", b.p, -6, 1.3)
	_crack(PropsData.STRIKE)


# ---------------------------------------------------------------- what comes of it

static func begin() -> void:
	Commission.start(PropsData.QUEST)
	_d().state = "told"
	People.add("leif", "props")
	_build()
	Save.save()


static func go_up(id: String) -> void:
	var d := _d()
	d.no.erase(id)
	if not d.up.has(id): d.up.append(id)
	People.add(id, "props_up")
	if all_up(): Karma.shift(PropsData.GOOD)
	Save.save()
static func stay(id: String) -> void:
	if not _d().no.has(id): _d().no.append(id)
	Save.save()


static func finish() -> void:
	_d().state = "done"
	Save.d.quests[PropsData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != PropsData.QUEST)
	Rules.gain_char_xp(PropsData.XP)
	Karma.shift(PropsData.GOOD * count() / 3.0)
	Karma.word(PropsData.ZONE, "good", PropsData.WORD_GOOD * count() / 3.0)
	People.add("leif", "props_" + end())
	Sound.play("learn")
	Save.save()


static func now() -> String:
	var s := state()
	if s != "told": return T(PropsWords.STEPS.get(end() if s == "done" else s, ""))
	var left := PropsData.BOXES.keys().filter(func(id): return not stands(id))
	return T(PropsWords.STEPS.told) if left.size() == 3 else T(PropsWords.LEFT).format({"list": ", ".join(left.map(func(id): return T(PropsWords.PLACES[id])))})


static func notes() -> Array:
	var W := PropsWords
	var d := _d()
	var out := [[W.N_WALL, count() == 3], [W.N_EIGHT, false], [W.N_FRONT, false], [W.N_WATER, count() > 0]]
	if d.trod: out.append([W.N_TREAD, count() == 3])
	out.append([W.N_LEDGE_ALL, true] if all_up() else [W.N_LEDGE, false])
	if end() == "part": out.append([W.N_PART, false])
	return out


## From the test panel. how: how the missing one ended (Ragna is here if "alive").
static func rehearse(world: GameWorld, what: String, how := "alive") -> void:
	Save.d.erase("props")
	Save.d.quests.erase(PropsData.QUEST)
	Missing.rehearse(world, how)
	if how in ["sold", "let", "late"]: Missing.answer("lie" if how == "sold" else how)
	var at := [89.6, 61.0]
	if what != "call":
		Save.d.quests[PropsData.QUEST] = {"state": "active", "n": 0}
		_d().state = "told"
		match what:
			"lake": at = [90.4, 86.0]
			"cut": at = [85.6, 32.8]
			"last": _d().merge({"ice": {"street": 1.0, "lake": 0.0, "cut": 1.0}, "seated": 3, "at": []}, true); at = [90.4, 86.0]
			"set", "up", "done": _d().merge({"ice": {"street": 1.0, "lake": 1.0, "cut": 1.0}, "seated": 3, "at": []}, true)
			"part": _d().ice = {"street": 1.0, "lake": 1.0, "cut": 0.0}
		if what in ["set", "part"]: _d().state = "set" if what == "set" else "told"
		if what in ["up", "done"]:
			if what == "up": _d().up = PropsData.ASKED.duplicate()
			_d().state = "done"
			Save.d.quests[PropsData.QUEST].state = "done"
			if what == "up": at = [88.0, 14.6]
	world.enter_zone(PropsData.ZONE, sq(at))


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	queue_redraw()
	_words.queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null or not Props.on() or Props.state() == "": return
	var P := Run.P.position
	for id in Props.w.box: if P.distance_to(Props.w.box[id].p) < 1400: _box(id, Props.w.box[id])
	for k in Props.w.blocks: if P.distance_to(k.p) < 1400:
		Shade.box(self, Rect2(k.p - Vector2.ONE * PropsData.BLOCK + Vector2(6, 8), Vector2.ONE * PropsData.BLOCK * 2))
		_cube(k.p, 1.0)
	if P.distance_to(Props.sq(PropsData.ESKIL)) < 1300: AshArt.put(self, "chair", Props.sq(PropsData.ESKIL) + Vector2(-2, -20), 0, 1.0, Color.WHITE, 5)
	if P.distance_to(Props.sq(PropsData.UP.gro)) < 1500: _camp()
	_pails()


## A block of the flood's ice, sawn square.
func _cube(p: Vector2, k: float) -> void:
	var r := Rect2(p - Vector2.ONE * PropsData.BLOCK, Vector2.ONE * PropsData.BLOCK * 2)
	draw_rect(r, Color("#16303c"))
	draw_rect(r.grow(-2.5), Color("#7fc0d0").lerp(Color("#a9d8e2"), k))
	draw_rect(Rect2(r.position + Vector2(7, 7), r.size - Vector2(15, 15)), Color("#93cedb"))
	draw_line(r.position + Vector2(7, 7), r.position + Vector2(r.size.x - 10, 7), Color(1, 1, 1, .8), 2.5, true)
	draw_line(r.position + Vector2(7, 7), r.position + Vector2(7, r.size.y - 12), Color(1, 1, 1, .55), 2.5, true)
	for i in 3: draw_line(p + Vector2(-14 + i * 11, 12), p + Vector2(-8 + i * 11, -10), Color(.85, .98, 1, .5), 1.6, true)


static func _wavy(p: Vector2, h: Vector2, s: float, d := 2.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	var q := [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)]
	for i in 4: for j in 6:
		var a: Vector2 = q[i].lerp(q[(i + 1) % 4], j / 6.0)
		out.append(p + a + a.normalized() * d * sin(i * 6.1 + j * 2.7 + s))
	return out


func _box(id: String, b: Dictionary) -> void:
	var ice: float = Props._d().ice[id]
	var h: Vector2 = b.half
	var p: Vector2 = b.p
	if ice >= 1: return _pillar(id, p, h)
	var ink := Color("#241a16")
	var out := Rect2(p - h - Vector2(8, 8), h * 2 + Vector2(16, 16))
	var open_: bool = id == "cut" and Props._d().seated < 3
	Shade.box(self, Rect2(out.position + Vector2(6, 9), out.size))
	# inside: the ground, or the lake's ice
	draw_rect(Rect2(p - h, h * 2), Color("#2f5566") if id == "lake" else Color("#8d93a4"))
	draw_rect(Rect2(p - h, Vector2(h.x * 2, 14)), Color(0, 0, 0, .28))
	draw_rect(Rect2(p - h, Vector2(10, h.y * 2)), Color(0, 0, 0, .2))
	if id == "lake":
		var k: float = b.hole
		if k > 0: for i in 9: if Effects.hh(i * 4.3) < k + .15:
			var a := p + Vector2.from_angle(i * TAU / 9) * Vector2(16, 10)
			draw_line(a, a + (a - p) * (1.2 + sin(i * 2.0)), Color(.85, .97, 1, .85), 2 + k, true)
		if k >= 1: draw_colored_polygon(Pulse._rough(p, 24, 2.0, .16), Color(.04, .13, .21))
	if id == "cut": for i in Props._d().seated: _cube(Props.sq(PropsData.SEATS[i]), .3)
	# what has frozen already, and the water over it
	if ice > 0:
		draw_colored_polygon(Props._wavy(p, h * (.80 + .16 * ice), 1.0), Color(.80, .93, .97, .75 if id != "cut" else .35))
		for i in 4: draw_line(p + Vector2(-h.x * .7 + i * h.x * .42, -h.y * .5), p + Vector2(-h.x * .55 + i * h.x * .42, h.y * .5), Color(1, 1, 1, .7), 2, true)
	var full: float = ice + b.water
	if b.water > 0:
		draw_colored_polygon(Props._wavy(p, h * Vector2(.72 + .26 * full, .62 + .34 * full), Run.time * 2.0, 1.6), Color(.12, .38, .55, .45 + .4 * full))
		for i in 3:
			var q := fmod(Run.time * .4 + i / 3.0, 1.0)
			draw_arc(p + Vector2(h.x * (.55 * (i - 1)), 5 * sin(i * 3.0)), 4 + 16 * q, 0, TAU, 20, Color(.78, .93, 1, .55 * (1 - q)), 1.6, true)
		draw_line(p + Vector2(-h.x * .6, -h.y * .45), p + Vector2(-h.x * .1, -h.y * .5), Color(.9, .98, 1, .55), 2, true)
	# the boards of a bed, on edge, and their pegs
	var wood := [Color("#9c7350"), Color("#a97f5a"), Color("#8d6746")]
	var sides := [[Vector2(-h.x - 8, -h.y - 4), Vector2(h.x + 8, -h.y - 4)], [Vector2(-h.x - 8, h.y + 4), Vector2(h.x + 8, h.y + 4)]]
	if not open_: sides.append([Vector2(h.x + 4, -h.y - 6), Vector2(h.x + 4, h.y + 6)])
	for i in sides.size():
		draw_line(p + sides[i][0], p + sides[i][1], ink, 12, true)
		draw_line(p + sides[i][0], p + sides[i][1], wood[i], 7, true)
		draw_line(p + sides[i][0] - Vector2(0, 2), p + sides[i][1] - Vector2(0, 2), Color(1, .92, .78, .28), 1.6, true)
	for i in 4: for y in [-1.0, 1.0]:
		var a := p + Vector2(lerpf(-h.x + 8, h.x - 6, i / 3.0), y * (h.y + 12))
		draw_circle(a, 6, ink, true, -1, true)
		draw_circle(a, 3.8, Color("#c29a70"), true, -1, true)
	if id == "lake":      # (the bar that opens it)
		var a := Props.sq(PropsData.BAR)
		draw_line(a, a + Vector2(42, -12), Color("#15131a"), 9, true)
		draw_line(a, a + Vector2(41, -12), Color("#6c7480"), 5, true)
		draw_line(a + Vector2(1, -1), a + Vector2(40, -13), Color("#a9b2bd"), 1.6, true)


## New ice, nearly white, wide where the wall leans on it; the boards, off and stacked beside it.
func _pillar(id: String, p: Vector2, h: Vector2) -> void:
	var q := PackedVector2Array()
	for a in [[-1.12, -1.5], [-.8, -1.22], [-.2, -1.04], [.5, -.94], [.94, -.84], [1.05, -.5], [1.05, .5], [.94, .84], [.5, .94], [-.2, 1.04], [-.8, 1.22], [-1.12, 1.5]]: q.append(p + Vector2(a[0] * h.x, a[1] * h.y))
	Shade.shape(self, Transform2D(0, Vector2(9, 12)) * q)
	draw_colored_polygon(q, Color("#bfe2ee"))
	var top := PackedVector2Array()
	for a in q: top.append(p + (a - p) * Vector2(.93, .72) + Vector2(-2, -3))
	draw_colored_polygon(top, Color("#e6f6fb"))
	if id == "cut": for i in 3: draw_rect(Rect2(Props.sq(PropsData.SEATS[i]) - Vector2(23, 22), Vector2(46, 42)), Color(.50, .76, .84, .55))
	for i in 7:
		var x := lerpf(-h.x * .92, h.x * .8, i / 6.0)
		draw_line(p + Vector2(x, -h.y * .55), p + Vector2(x + 12 * sin(i * 2.3), h.y * .5), Color(.62, .83, .91, .7), 1.8, true)
	draw_line(top[0] + Vector2(6, 5), top[4] + Vector2(-6, 4), Color(1, 1, 1, .95), 3, true)
	q.append(q[0])
	draw_polyline(q, Color("#1b3542"), 3, true)
	for i in 3:
		var a := p + Vector2(h.x * 1.05 + 26, -14 + i * 11)
		draw_line(a, a + Vector2(54 - i * 7, 3), Color("#241a16"), 10, true)
		draw_line(a, a + Vector2(54 - i * 7, 3), [Color("#9c7350"), Color("#a97f5a"), Color("#8d6746")][i], 6, true)


## What each has carried up, in their place.
func _camp() -> void:
	var there: Array = Props.w.there
	var at := func(id: String, x: float, y: float) -> Vector2: return Props.sq(PropsData.UP[id]) + Vector2(x, y)
	if there.has("ilse"): for i in 2: AshArt.put(self, "rime/pail", at.call("ilse", -34 + 24 * i, 26), .4 - i, .8, Color.WHITE, 5)
	if there.has("gro"):
		AshArt.put(self, "pot", at.call("gro", 44, 6), 0, 1.0, Color.WHITE, 5)
		AshArt.put(self, "sack", at.call("gro", 40, -34), .5, 1.0, Color.WHITE, 5)
	if there.has("anders"):
		AshArt.put(self, "roll", at.call("anders", -44, 10), 1.2, 1.0, Color.WHITE, 5)
		var b: Vector2 = at.call("anders", 26, 8)      # (the broom)
		draw_line(b, b + Vector2(8, -58), Color("#241a16"), 7, true)
		draw_line(b, b + Vector2(8, -58), Color("#a97f5a"), 4, true)
		for i in 7: draw_line(b, b + Vector2(-11 + i * 3.4, 20), Color("#c8a55c"), 3, true)
	if there.has("sunniva"):
		AshArt.put(self, "chair", at.call("sunniva", 34, 4), -.5, 1.0, Color.WHITE, 5)
		AshArt.put(self, "chest", at.call("sunniva", 36, 46), .1, 1.0, Color.WHITE, 5)
	if there.has("leif"): AshArt.put(self, "roll", at.call("leif", 0, 34), .2, 1.0, Color.WHITE, 5)


## The buckets, from hand to hand, down to the box.
func _pails() -> void:
	if Props.state() != "told" or Props.w.box.street.water >= 1.0 - Props._d().ice.street: return
	var at: Array = Props.crew().map(func(id): return Run.people[id].at)
	if at.is_empty() or Run.P.position.distance_to(Props.w.box.street.p) > PropsData.NEAR: return
	at.push_front(Props.w.box.street.p + Vector2(60, -30))
	for i in at.size() - 1:
		var k := fmod(Run.time / 1.6 + i * .37, 1.0)
		AshArt.put(self, "rime/pail", at[i + 1].lerp(at[i], smoothstep(.1, .9, k)) + Vector2(0, 16), .2, .7)


func _draw_words() -> void:
	if Run.quiet or Run.P == null or get_parent() != Run.zone or not Props.on(): return
	if Run.talk_to.begins_with("props:"): return Look.wtext(_words, Look.BODY, 14, tr(PropsWords.P_STRIKE).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))
	var him = Run.people.get("leif")
	if him != null and Run.talk_to == "" and (Props.calls() or Props.state() == "set" and Props.w.groan <= 0):
		var d := Run.P.position.distance_to(him.at)
		if d < PropsData.CALLS and d > 120: return TroubleLayer.bubble_on(_words, him.at + Vector2(0, -40), tr(PropsWords.CRY if Props.state() == "" else PropsWords.CRY_SET), 1.0)
	var c := Props.crew()
	if c.size() > 1 and Run.talk_to == "" and Run.P.position.distance_to(Props.w.box.street.p) < 620 and Props.w.box.street.water < 1.0 - Props._d().ice.street:
		var i := int(Run.time / 9)
		if fmod(Run.time, 9) < 2.4: TroubleLayer.bubble_on(_words, Run.people[c[i % c.size()]].at + Vector2(0, -40), tr(PropsWords.PAILS[i % 4]), 1.0)

class_name Hearth
extends Node2D
## The campfire and light (v0.82): what conjuring does where nothing in the world answers. Fire makes a will-o'-wisp in
## the dark, and a campfire otherwise; a stalk burns into a torch; lightning is a lantern your mana feeds. Numbers and
## texts in data/hearth_data.gd, drawing in world/hearth_art.gd. In dark places its lights open
## the darkness (Forge.Dark asks lights()).
##
## Torches and mushrooms stay: Save.d.lights[zone] = [{as, p, lit}]. The rest lives only while the game runs.

static var live: Hearth
## The campfire you are resting by (Rest): {p, age, rest, els, ...}. The wisp: {left, total, p, stirred}. The stalks: {zone, p, left}.
static var camp := {}
static var wisp := {}
static var lantern := false
static var _lit := 0.0             # for how long your sparks have shone
static var _hang := Vector2(-36, 26)
static var _ends: Array = []       # what is coming undone: {n: its strip, p, t, k}
static var _since := {}            # when each torch was lit or put out, or the mushrooms came up, by where it is (only while you are here)
static var stalks: Array = []
## Your rock (v0.87), one at a time, among Grip.rocks. It stays until you conjure another, or leave.
static var rock := {}
static var _next := 0              # which of the four rocks, or of the mushrooms, comes next
var _over: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)


## A game begins or loads.
static func fresh() -> void:
	camp = {}
	wisp = {}
	lantern = false
	_lit = 0.0
	stalks = []
	rock = {}
	Rest.fresh()


static func lay(zone: Zone) -> void:
	if not camp.is_empty():
		_leave()
		camp = {}
	Rest.lay(zone)
	stalks = []
	_ends = []
	_since = {}
	rock = {}
	live = Hearth.new()
	live.name = "Hearth"
	live.z_index = -1
	zone.add_child(live)
	live._over = Node2D.new()
	live._over.z_index = 5
	live._over.draw.connect(live._draw_over)
	live.add_child(live._over)
	if zone.def.get("dark", false) and not Forge.on(zone):
		var dark := Forge.Dark.new()
		dark.z_index = 6
		zone.add_child(dark)


## (the capital, too, the night its lamps go out)
static func is_dark() -> bool: return Run.zone != null and (Run.zone.def.get("dark", false) or Lamps.night() or Sight.dark() or Sinking.foggy())


## The torches and mushrooms this zone keeps.
static func kept() -> Array:
	if not Save.d.get("lights") is Dictionary: Save.d.lights = {}
	if Run.zone == null: return []
	if not Save.d.lights.has(Run.zone.id): Save.d.lights[Run.zone.id] = []
	return Save.d.lights[Run.zone.id]


static func _at(k: Dictionary) -> Vector2: return Vector2(k.p[0], k.p[1])


## The nearest of these within reach of you, or {}.
static func _near(list: Array, where: Callable) -> Dictionary:
	var best := {}
	var d := HearthData.REACH
	for k in list:
		if int(k.get("storey", 0)) != Run.P.storey: continue
		var q: float = Run.P.position.distance_to(where.call(k))
		if q < d:
			d = q
			best = k
	return best


static func _stalk_near() -> Dictionary: return _near(stalks, func(k): return k.p)
static func _torch_near(lit: bool) -> Dictionary: return _near(kept().filter(func(k): return k["as"] == "torch" and k.lit == lit), _at)


# ---------------------------------------------------------------- conjuring

## Everything campfires and lights offer here with this element, each apart, so you choose (v0.85): [{do, p}], the ones
## that act on something of yours first.
static func offers(el: String, verb: String) -> Array:
	var out := []
	if Run.zone == null: return out
	var over := Run.P.position + Vector2(0, -40)
	if verb == "absorb":
		if el != "fire": return out
		var lit := _torch_near(true)
		if not lit.is_empty(): out.append({"do": "torch_out", "p": _at(lit)})
		return out
	match el:
		"earth": out.append(_place("rock", HearthData.ROCK_R))
		"fire":
			var s := _stalk_near()
			var cold := _torch_near(false)
			if not s.is_empty(): out.append({"do": "torch", "p": s.p})
			elif not cold.is_empty(): out.append({"do": "torch", "p": _at(cold)})
			if is_dark(): out.append({"do": "wisp", "p": over})
			if why_not(el, verb) == "": out.append(_place("campfire", HearthData.CAMP_ROOM))
		"plant":
			out.append(_place("stalk", 14))
			if is_dark(): out.append(_place("shrooms", 14))
		"wind":
			if not wisp.is_empty() and not wisp.stirred: out.append({"do": "stirred", "p": wisp.p})
		"lightning": out.append({"do": "lantern_off" if lantern else "lantern", "p": over})
	return out.filter(func(o): return o.has("do"))


## Why this element makes nothing of its own here ("" if it could, or never does).
static func why_not(el: String, verb: String) -> String:
	if verb != "create" or Run.zone == null or el not in ["fire", "plant", "earth"]: return ""
	if el == "fire":
		if Run.fight > 0: return HearthData.HUNTED
		if Run.zone.def.get("safe", false) or Settle.in_house(Run.zone.id, Run.P.position): return HearthData.HOMES
	var what: Array = {"fire": ["campfire", HearthData.CAMP_ROOM], "plant": ["stalk", 14.0], "earth": ["rock", HearthData.ROCK_R]}[el]
	return _place(what[0], what[1]).get("no", "")


## The spot you have chosen for it; until you choose one, a clear one in front of you, or round you.
static func _place(what: String, r: float) -> Dictionary:
	var P := Run.P
	var C: Dictionary = Run.conj
	if Conjure.is_open() and C.act == what and what in HearthData.PLACED: return {"do": what, "p": C.spot} if no_spot(what, C.spot) == "" else {"no": HearthData.NO_ROOM}
	var a := (P.aim - P.position).angle()
	for i in 12:
		var p := P.position + Vector2.from_angle(a + ceili(i / 2.0) * (1 if i % 2 else -1) * TAU / 12) * HearthData.AHEAD
		if no_spot(what, p) == "": return {"do": what, "p": p}
	return {"no": HearthData.NO_ROOM}


## Why it can't go at p ("" if it can): there is no room, or a wall between.
static func no_spot(what: String, p: Vector2) -> String:
	if what == "campfire" and Settle.in_house(Run.zone.id, p): return HearthData.HOMES
	# (your rock makes way for the next one)
	return clear_at(p, HearthData.PLACED.get(what, HearthData.CAMP_ROOM), rock.body if what == "rock" and not rock.is_empty() else null)


## Is there room at p for something this wide, in sight of you? but: a body that doesn't count.
static func clear_at(p: Vector2, r: float, but: StaticBody2D = null) -> String:
	var zone := Run.zone
	if not Rect2(Vector2.ONE * 30, zone.size - Vector2.ONE * 60).has_point(p): return HearthData.NO_ROOM
	var was := but.collision_layer if but != null else 0
	if but != null: but.collision_layer = 0
	var lv := Storeys.here(p)          # (upstairs, there are other walls, and an edge)
	var full: bool = zone.bad_step(p, r) if lv == 0 else not Storeys.room(p, r, lv)
	if but != null: but.collision_layer = was
	if full: return HearthData.NO_ROOM
	var q := PhysicsRayQueryParameters2D.create(Run.P.position, p, Storeys.magic(Run.P.storey))
	return "" if zone.get_world_2d().direct_space_state.intersect_ray(q).is_empty() else HearthData.HIDDEN


static func conjure(a: Dictionary) -> void:
	if Run.zone == null: return
	var what: String = a["do"]
	var p: Vector2 = a.p
	var el := "fire"
	match what:
		"campfire": Rest.sit(p)
		"wisp": wisp = {"p": p, "left": HearthData.WISP_SECS, "total": HearthData.WISP_SECS, "stirred": false, "age": 0.0, "wind": 0.0, "past": PackedVector2Array()}
		"stirred":
			el = "wind"
			if wisp.is_empty(): return
			wisp.merge({"stirred": true, "left": HearthData.WISP_SECS * 2, "total": HearthData.WISP_SECS * 2}, true)
		"lantern", "lantern_off":
			el = "lightning"
			lantern = what == "lantern"
		"stalk":
			el = "plant"
			stalks.append({"p": p, "left": HearthData.STALK_SECS, "age": 0.0, "storey": Storeys.here(p)})
		"rock":
			el = "earth"
			if not rock.is_empty():
				if not Grip.in_hand(rock): _ends.append({"n": "rock-breaks-%d" % rock.v, "p": rock.p, "t": -.15, "storey": rock.storey})
				Grip.drop_rock(rock)
			rock = Grip.add_rock(p, HearthData.ROCK_R, HearthData.ROCK_WEIGHS)
			rock.merge({"v": _next % 4, "fresh": p})
			_next += 1
			Sound.play("hit_earth", p)
			Deep.rock_set(p)
		"shrooms":
			el = "plant"
			_keep({"as": "shrooms", "p": [p.x, p.y], "lit": true, "storey": Storeys.here(p), "v": _next % 4})
			_next += 1
			_since[p] = Run.time
		"torch":
			stalks = stalks.filter(func(s): return s.p != p)
			var old := kept().filter(func(k): return k["as"] == "torch" and _at(k) == p)
			if old: old[0].lit = true
			else: _keep({"as": "torch", "p": [p.x, p.y], "lit": true, "storey": Storeys.here(p)})
			_since[p] = Run.time
		"torch_out":
			for k in kept(): if k["as"] == "torch" and _at(k) == p: k.lit = false
			_since[p] = Run.time
			Run.P.mana = minf(Run.P.max_mana, Run.P.mana + HearthData.DRINK)
			what = "out"
	Run.ring(p.x, p.y, 46, MagicData.ELEMENTS[el].c, .5)
	if what != "campfire": Run.txt(p.x, maxf(p.y + 62, Run.P.y + 74), T(HearthData.LINES[what]), MagicData.ELEMENTS[el].c, true, 3.0)
	_note(what)
	Save.save()


static func _note(what: String) -> void:
	if not HearthData.NOTES.any(func(n): return n.id == what) or Save.d.notes.has("hearth:" + what): return
	Save.d.notes.append("hearth:" + what)


static func _keep(k: Dictionary) -> void:
	var list := kept()
	list.append(k)
	while list.size() > HearthData.MOST: list.pop_front()


# ---------------------------------------------------------------- every frame

static func gift(el: String) -> bool:
	var g: Dictionary = Save.d.get("hearth", {})
	return not g.is_empty() and g.until > Save.d.played and g.els.has(el)


## Will leaving a fire give its gifts? (Its parts glow while it will.)
static func ready() -> bool: return Save.d.get("hearth", {}).get("ready", -1.0) <= Save.d.played


## You go from the fire: what its parts give, if you rested and it is time again.
static func _leave() -> void:
	if camp.rest >= HearthData.REST: Artifacts.rest()
	if camp.rest < HearthData.REST or camp.els.is_empty() or not ready(): return
	Save.d.hearth = {"els": camp.els.duplicate(), "until": Save.d.played + HearthData.GIFT_SECS, "ready": Save.d.played + HearthData.GIFT_WAIT}
	camp.rest = 0.0
	Run.toast(T("Rested by the fire: {what}.").format({"what": ", ".join(PackedStringArray(camp.els.map(func(e): return T(HearthData.GIFTS[e].name))))}), Color("#ffd9a8"))


## The blind lantern: what burns or shines near you, of yours, goes out.
static func go_out(_r: float) -> void:
	Rest.rise()
	wisp = {}
	lantern = false


static func update(dt: float) -> void:
	var P := Run.P
	for s in stalks:
		s.left -= dt
		s.age += dt
	stalks = stalks.filter(func(s): return s.left > 0)
	if not wisp.is_empty():
		wisp.left -= dt
		var to: Vector2 = P.position + Vector2(34 * cos(Run.time * .9), -38 + 10 * sin(Run.time * 1.7))
		wisp.p = to if wisp.p.distance_to(to) > 500 else wisp.p.lerp(to, 1 - exp(-3.2 * dt))
		wisp.age += dt
		if wisp.stirred: wisp.wind += dt
		if not wisp.past.is_empty() and wisp.past[-1].distance_to(wisp.p) > 300: wisp.past.clear()
		wisp.past.append(wisp.p)
		if wisp.past.size() > 110: wisp.past = wisp.past.slice(20)
		if wisp.left <= 0: wisp = {}
	for e in _ends: e.t += dt
	_ends = _ends.filter(func(e): return e.t < HearthArt.secs(e.n))
	if not lantern and _lit > 0:
		_ends.append({"n": "lantern-burst", "p": _hangs(), "t": 0.0, "over": true})
		_lit = 0.0
	if lantern:
		_lit += dt
		# (behind you, on the side your book isn't; it takes a moment to come round when you turn)
		_hang = Vector2.from_angle(lerp_angle(_hang.angle(), Run.P.facing() + HearthData.HANGS[0], 1 - exp(-5 * dt))) * HearthData.HANGS[1]
		P.mana -= P.mana_back() * HearthData.LANTERN_DRINKS * dt
		if P.mana <= 0:
			P.mana = 0
			lantern = false
			Run.txt(P.x, P.y - 40, T(HearthData.LINES.lantern_dry), MagicData.ELEMENTS.lightning.c)
	Rest.update(dt)


## Where your sparks hang, by your shoulder.
static func _hangs() -> Vector2: return Run.P.position + _hang + Vector2(0, 3 * sin(Run.time * 2))


## Where the wisp was that long ago.
static func _was(secs: float) -> Vector2:
	var past: PackedVector2Array = wisp.past
	if past.is_empty(): return wisp.p
	var i := maxf(0, past.size() - 1 - secs * 60)
	return past[int(i)].lerp(past[mini(int(i) + 1, past.size() - 1)], fposmod(i, 1.0))


## How long ago this was lit, put out or sprouted.
static func _ago(p: Vector2) -> float: return Run.time - float(_since.get(p, -99.0))


## [[a, b, reach, strength]] for the darkness (strength below 0: a cold light), the nearest first.
static func lights() -> Array:
	var P := Run.P
	var out := []
	if lantern: out.append([P.position, P.position, HearthData.LANTERN[0] * (1 + .02 * sin(Run.time * 31)), -HearthData.LANTERN[1]])
	if not wisp.is_empty():
		var w: Array = HearthData.WISP_WIND if wisp.stirred else HearthData.WISP
		out.append([wisp.p, wisp.p, w[0] * minf(1, wisp.left / 6.0), w[1] * minf(1, wisp.left / 4.0)])
	if not camp.is_empty(): out.append([camp.p, camp.p, HearthData.CAMP[0] * (1 + .03 * sin(Run.time * 9)), HearthData.CAMP[1] * (clampf((camp.age - .9) / .7, 0, 1) if camp.own else 1.0)])
	out.append_array(Flames.lights())
	for k in kept():
		var q := _at(k)
		if q.distance_to(P.position) > 1300 or not k.lit: continue
		if k["as"] == "torch": out.append([q, q, HearthData.TORCH[0] * (1 + .03 * sin(Run.time * 8 + q.x)), HearthData.TORCH[1] * clampf((_ago(q) - .2) / .8, .05, 1)])
		else: out.append([q, q, HearthData.SHROOMS[0], -HearthData.SHROOMS[1] * (.9 + .1 * sin(Run.time * 1.5)) * clampf((_ago(q) - .3) / .9, .05, 1)])
	return out


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	queue_redraw()
	_over.queue_redraw()


## A flame by itself, for whoever asks for one.
static func _flame(ci: CanvasItem, p: Vector2, s: float, seed: float, k := 1.0) -> void: HearthArt.alone(ci, p, s, seed, k)


## Is it where it can be seen? (Those a zone keeps may be many.)
func _seen(k: Dictionary, p: Vector2) -> bool:
	return p.distance_to(Run.P.position) < 1300 and (not Storeys.on() or Storeys.shows(int(k.get("storey", 0)), p))


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null: return
	var dark := is_dark()
	var day := .1 if dark else .34
	for k in kept():
		var p := _at(k)
		if not _seen(k, p): continue
		var ago := _ago(p)
		if k["as"] == "shrooms": HearthArt.shrooms(self, p, int(k.get("v", absi(hash(p)) % 4)), ago)
		else:
			if k.lit: HearthArt.glow(self, p, 72, Color("#ffb050"), day * clampf((ago - .3) / .7, 0, 1))
			HearthArt.torch(self, p, ago if k.lit else 99.0, -1.0 if k.lit else ago)
	for s in stalks: if _seen(s, s.p): HearthArt.stalk(self, s.p, s.age, s.left)
	for e in _ends: if not e.has("over") and _seen(e, e.p): HearthArt.strip(self, e.n, maxf(0, e.t), e.p)
	if not camp.is_empty(): HearthArt.glow(self, camp.p, 125 * (1 + .05 * sin(Run.time * 9) + .04 * sin(Run.time * 14.3)), Color("#ffb050"), day * (clampf((camp.age - 1) / .6, 0, 1) if camp.own else 1.0))
	Rest.draw(self)


## The shape of what you are about to put down, where it would go, and how far you reach: red where it can't be.
func _draw_ghost() -> void:
	var C: Dictionary = Run.conj
	if not Conjure.is_open() or C.act not in HearthData.PLACED: return
	var aiming := Conjure.step() == "spot"
	var c := Color(MagicData.ELEMENTS[C.el].c)
	draw_spot(_over, _shape(C.act), C.spot, c.lightened(.2), aiming and C.spot_no != "", HearthData.PLACE_REACH if aiming else 0.0)


## A shape where it would go (red where it can't), and how far you reach.
static func draw_spot(ci: CanvasItem, shape: Array, p: Vector2, c: Color, no: bool, reach: float) -> void:
	if reach > 0:
		ci.draw_circle(Run.P.position, reach, Color(c, .05))
		for q in 48: ci.draw_arc(Run.P.position, reach, q * TAU / 48, (q + .5) * TAU / 48, 4, Color(c, .5), 2, true)
	if no: c = Color("#ff5a4a")
	for s in shape:
		for i in s.size(): s[i] += p
		ci.draw_colored_polygon(s, Color(c, .34))
		s.append(s[0])
		ci.draw_polyline(s, Color(c, .95), 2.5, true)


## Its outline, round (0, 0), in one piece or several.
static func _shape(what: String) -> Array:
	var blob := func(at: Vector2, r: float, n: int, out: Callable) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for q in n: pts.append(at + Vector2.from_angle(q * TAU / n) * r * out.call(q))
		return pts
	match what:
		"rock": return [HearthArt.rock_ring(_next % 4, HearthData.ROCK_R)]
		"stalk": return [blob.call(Vector2.ZERO, 13.0, 30, func(q: int) -> float: return 1 + .5 * maxf(0, cos(q * TAU / 6)))]
	return HearthArt.caps(_next % 4)


## Over people: sparks, the wisp and the lantern.
func _draw_over() -> void:
	if get_parent() != Run.zone or Run.P == null or Run.quiet: return
	_draw_ghost()
	for k in kept():
		if k["as"] == "shrooms" and is_dark() and _seen(k, _at(k)): HearthArt.spores(_over, _at(k), clampf(_ago(_at(k)) - .9, 0, 1))
	for e in _ends: if e.has("over"): HearthArt.strip(_over, e.n, e.t, e.p)
	if not wisp.is_empty():
		var st := HearthArt.eo(HearthArt.seg(wisp.wind, .1, .8))
		HearthArt.glow(_over, wisp.p, 44 * (1 + .4 * st), Color("#ffb85a"), .3 * minf(1, wisp.left / 5.0))
		HearthArt.wisp(_over, _was, wisp.age, HearthArt.eo(minf(1, wisp.age / .5)) * minf(1, .25 + wisp.left / 5.0), st, wisp.wind)
	if lantern: HearthArt.lantern(_over, _hangs(), Run.P.position, _lit, 1 - clampf(Run.P.mana / (Run.P.max_mana * .15), 0, 1))

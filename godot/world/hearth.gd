class_name Hearth
extends Node2D
## The campfire and light (v0.82): what conjuring does where nothing in the world answers. Fire makes a will-o'-wisp in
## the dark, and a campfire otherwise; a stalk burns into a torch; lightning is a lantern your mana feeds. Numbers and
## texts in data/hearth_data.gd. Drawn in code until the Cartographer's pieces come. In dark places its lights open
## the darkness (Forge.Dark asks lights()).
##
## Torches and mushrooms stay: Save.d.lights[zone] = [{as, p, lit}]. The rest lives only while the game runs.

static var live: Hearth
## The campfire: {zone, p, left, age, rest, els}. The wisp: {left, total, p, stirred}. The stalks: {zone, p, left}.
static var camp := {}
static var wisp := {}
static var lantern := false
static var stalks: Array = []
## Your rock (v0.87), one at a time, among Grip.rocks. It stays until you conjure another, or leave.
static var rock := {}
var _over: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)


## A game begins or loads.
static func fresh() -> void:
	camp = {}
	wisp = {}
	lantern = false
	stalks = []
	rock = {}


static func lay(zone: Zone) -> void:
	# a campfire doesn't wait for you: leaving the place is leaving it
	if not camp.is_empty():
		_leave()
		camp = {}
	stalks = []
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
static func is_dark() -> bool: return Run.zone != null and (Run.zone.def.get("dark", false) or Lamps.night() or Sight.night or Sinking.foggy())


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
		if not camp.is_empty() and Run.P.position.distance_to(camp.p) < HearthData.REACH: out.append({"do": "camp_out", "p": camp.p})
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
			if why_not(el, verb) == "": out.append(_place("campfire", 30))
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
	var what: Array = {"fire": ["campfire", 30.0], "plant": ["stalk", 14.0], "earth": ["rock", HearthData.ROCK_R]}[el]
	return _place(what[0], what[1]).get("no", "")


## The spot you have chosen for it; until you choose one, a clear one in front of you, or round you.
static func _place(what: String, r: float) -> Dictionary:
	var P := Run.P
	var C: Dictionary = Run.conj
	if Conjure.is_open() and C.act == what: return {"do": what, "p": C.spot} if no_spot(what, C.spot) == "" else {"no": HearthData.NO_ROOM}
	var a := (P.aim - P.position).angle()
	for i in 12:
		var p := P.position + Vector2.from_angle(a + ceili(i / 2.0) * (1 if i % 2 else -1) * TAU / 12) * HearthData.AHEAD
		if no_spot(what, p) == "": return {"do": what, "p": p}
	return {"no": HearthData.NO_ROOM}


## Why it can't go at p ("" if it can): there is no room, or a wall between.
static func no_spot(what: String, p: Vector2) -> String:
	if what == "campfire" and Settle.in_house(Run.zone.id, p): return HearthData.HOMES
	# (your rock makes way for the next one)
	return clear_at(p, HearthData.PLACED[what], rock.body if what == "rock" and not rock.is_empty() else null)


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
		"campfire":
			var els := ["earth", "water", "wind"].filter(func(e): return Rules.unlocked(e))
			camp = {"p": p, "left": HearthData.CAMP_SECS, "age": 0.0, "rest": 0.0, "els": els, "near": true}
			Artifacts.remember(p)
		"wisp": wisp = {"p": p, "left": HearthData.WISP_SECS, "total": HearthData.WISP_SECS, "stirred": false}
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
			if not rock.is_empty(): Grip.drop_rock(rock)
			rock = Grip.add_rock(p, HearthData.ROCK_R, HearthData.ROCK_WEIGHS)
			Sound.play("hit_earth", p)
			Deep.rock_set(p)
		"shrooms":
			el = "plant"
			_keep({"as": "shrooms", "p": [p.x, p.y], "lit": true, "storey": Storeys.here(p)})
		"torch":
			stalks = stalks.filter(func(s): return s.p != p)
			var old := kept().filter(func(k): return k["as"] == "torch" and _at(k) == p)
			if old: old[0].lit = true
			else: _keep({"as": "torch", "p": [p.x, p.y], "lit": true, "storey": Storeys.here(p)})
		"torch_out", "camp_out":
			if what == "camp_out":
				_leave()
				camp = {}
			else:
				for k in kept(): if k["as"] == "torch" and _at(k) == p: k.lit = false
			Run.P.mana = minf(Run.P.max_mana, Run.P.mana + HearthData.DRINK)
			what = "out"
	Run.ring(p.x, p.y, 46, MagicData.ELEMENTS[el].c, .5)
	Run.txt(p.x, maxf(p.y + 62, Run.P.y + 74), T(HearthData.LINES[what]), MagicData.ELEMENTS[el].c, true, 3.0)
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
static func go_out(r: float) -> void:
	if not camp.is_empty() and camp.p.distance_to(Run.P.position) < r: camp = {}
	wisp = {}
	lantern = false


static func warm_reach() -> float: return HearthData.CAMP_WARM_WIND if camp.els.has("wind") else HearthData.CAMP_WARM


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
		if wisp.left <= 0: wisp = {}
	if lantern:
		P.mana -= P.mana_back() * HearthData.LANTERN_DRINKS * dt
		if P.mana <= 0:
			P.mana = 0
			lantern = false
			Run.txt(P.x, P.y - 40, T(HearthData.LINES.lantern_dry), MagicData.ELEMENTS.lightning.c)
	if camp.is_empty(): return
	camp.left -= dt
	camp.age += dt
	var near := P.position.distance_to(camp.p) < warm_reach()
	if near and Run.fight <= 0:
		camp.rest += dt
		var k: float = (HearthData.CAMP_EARTH if camp.els.has("earth") else 1.0) * (HearthData.CAMP_WIND if camp.els.has("wind") else 1.0)
		P.hp = minf(P.max, P.hp + P.max * (HearthData.CAMP_HP * k + (HearthData.CAMP_WATER if camp.els.has("water") else 0.0)) * dt)
		P.mana = minf(P.max_mana, P.mana + P.max_mana * HearthData.CAMP_MANA * k * dt)
		if camp.els.has("water"):
			for s in P.st: P.st[s] = 0.0
	if camp.near and not near: _leave()
	camp.near = near
	if camp.els.has("earth") and camp.age > .6:
		for e in Run.E:
			if e.trouble != "" or Spire.flyer(e): continue
			var d: Vector2 = e.position - camp.p
			var least: float = HearthData.RING + e.r
			if d.length() < least: e.position = camp.p + (d.normalized() if d.length() > 1 else Vector2.DOWN) * least
	if camp.left <= 0:
		_leave()
		camp = {}


## [[a, b, reach, strength]] for the darkness (strength below 0: a cold light), the nearest first.
static func lights() -> Array:
	var P := Run.P
	var out := []
	if lantern: out.append([P.position, P.position, HearthData.LANTERN[0] * (1 + .02 * sin(Run.time * 31)), -HearthData.LANTERN[1]])
	if not wisp.is_empty():
		var w: Array = HearthData.WISP_WIND if wisp.stirred else HearthData.WISP
		out.append([wisp.p, wisp.p, w[0] * minf(1, wisp.left / 6.0), w[1] * minf(1, wisp.left / 4.0)])
	if not camp.is_empty(): out.append([camp.p, camp.p, HearthData.CAMP[0] * (1 + .03 * sin(Run.time * 9)), HearthData.CAMP[1] * minf(1, camp.left / 5.0)])
	for k in kept():
		var q := _at(k)
		if q.distance_to(P.position) > 1300 or not k.lit: continue
		if k["as"] == "torch": out.append([q, q, HearthData.TORCH[0] * (1 + .03 * sin(Run.time * 8 + q.x)), HearthData.TORCH[1]])
		else: out.append([q, q, HearthData.SHROOMS[0], -HearthData.SHROOMS[1]])
	return out


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void:
	queue_redraw()
	_over.queue_redraw()


static func _flame(ci: CanvasItem, p: Vector2, s: float, seed: float, k := 1.0) -> void:
	if s < 3: return
	for ring in [[1.0, Color("#d8401c")], [.68, Color("#ff8a2a")], [.36, Color("#ffe08a")]]:
		var pts := PackedVector2Array()
		for q in 20:
			var a := q * TAU / 20
			pts.append(p + Vector2.from_angle(a) * s * ring[0] * (.8 + .16 * sin(a * 3 + Run.time * 7 + seed) + .1 * sin(a * 5 - Run.time * 11 + seed)))
		ci.draw_colored_polygon(pts, Color(ring[1], k))


## A soft round light on the ground, for places that aren't dark.
static func _pool(ci: CanvasItem, p: Vector2, r: float, c: Color, a: float) -> void:
	for i in 6: ci.draw_circle(p, r * (1 - i / 6.0), Color(c, a / 6))


func _draw() -> void:
	if get_parent() != Run.zone or Run.P == null: return
	var lit := .1 if is_dark() else .16
	for k in kept():
		var p := _at(k)
		if Storeys.on() and not Storeys.shows(int(k.get("storey", 0)), p): continue
		if k["as"] == "shrooms":
			for q in 5:
				var h := Effects.hh(p.x + q * 7)
				var o := p + Vector2.from_angle(q * 2.4 + p.x) * (13 + 4.5 * q)
				draw_circle(o + Vector2(2, 3), 6 + 3 * h, Color(0, 0, 0, .3))
				draw_circle(o, 6 + 3 * h, Color("#3f8f86"))
				draw_circle(o - Vector2(1, 1), 4 + 2 * h, Color("#9ff0dc"))
			continue
		_pool(self, p, 110, Color("#ffb14a"), lit if k.lit else 0.0)
		draw_circle(p + Vector2(4, 5), 11, Color(0, 0, 0, .35))
		draw_circle(p, 10, Color("#4a3524"))
		draw_circle(p, 6, Color("#2a1c12"))
		if k.lit: _flame(self, p, 13, p.x)
	for s in stalks:
		if Storeys.on() and not Storeys.shows(int(s.get("storey", 0)), s.p): continue
		var g: float = minf(1, s.age / .7)
		var dry: float = clampf(1 - s.left / 12.0, 0, 1)
		var c := Color("#8a9a4a").lerp(Color("#7a6238"), .3 + .7 * dry)
		draw_circle(s.p + Vector2(4, 5), 11 * g, Color(0, 0, 0, .3))
		for q in 5: draw_line(s.p, s.p + Vector2.from_angle(q * TAU / 5 + .4) * 19 * g, c.darkened(.25), 5, true)
		draw_circle(s.p, 9 * g, c)
		draw_circle(s.p, 5 * g, c.lightened(.25))
	if not camp.is_empty(): _draw_camp(lit)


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
		"rock": return [_rock_ring(HearthData.ROCK_R * 1.16)]
		"campfire": return [blob.call(Vector2.ZERO, 27.0, 54, func(q: int) -> float: return 1 + .11 * absf(sin(q * TAU / 12)))]
		"stalk": return [blob.call(Vector2.ZERO, 13.0, 30, func(q: int) -> float: return 1 + .5 * maxf(0, cos(q * TAU / 6)))]
	return range(5).map(func(q: int) -> PackedVector2Array: return blob.call(Vector2.from_angle(q * 2.4) * (13 + 4.5 * q), 8.0, 14, func(_i: int) -> float: return 1.0))


static func _rock_ring(R: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for q in 11: pts.append(Vector2.from_angle(q * TAU / 11) * R * (.88 + .2 * Effects.hh(q * 3.3 + 1)))
	return pts


func _draw_camp(lit: float) -> void:
	var p: Vector2 = camp.p
	var g: float = minf(1, camp.age / .8) * minf(1, camp.left / 3.0)
	var bright: float = 1.0 if ready() else 0.0
	_pool(self, p, warm_reach() * g, Color("#ffa040"), lit * 1.6)
	if camp.els.has("earth"):
		var up: float = clampf((camp.age - .3) / .7, 0, 1) * g
		for q in 22:
			var a := q * TAU / 22
			var h := Effects.hh(q * 3.7 + p.x)
			var o := p + Vector2.from_angle(a) * (HearthData.RING - 8)
			draw_circle(o + Vector2(3, 5), (12 + 3 * h) * up, Color(0, 0, 0, .3))
			draw_circle(o, (12 + 3 * h) * up, Color("#6f6256").darkened(.15 * h))
			draw_circle(o - Vector2(2, 3), (8 + 2 * h) * up, Color("#94836f").lerp(Color("#e0b070"), .3 * bright))
	if camp.els.has("water"):
		var up: float = clampf((camp.age - .6) / .8, 0, 1) * g
		var c := p + Vector2(58, 30)
		draw_circle(c, 23 * up, Color("#5d554c"))
		draw_circle(c, 18 * up, Color("#2f7fa8"))
		if bright > 0: draw_circle(c, 18 * up, Color("#9fe0ff", .16 + .08 * sin(Run.time * 2)))
		for q in 2:
			var u := fmod(Run.time * .6 + q * .5, 1.0)
			draw_arc(c, 17 * u * up, 0, TAU, 24, Color("#d8f4ff", .7 * (1 - u)), 2, true)
	for q in 9: draw_circle(p + Vector2.from_angle(q * TAU / 9) * 24 * g, 6, Color("#57504a").darkened(.1 * (q % 3)))
	for q in 3:
		var d := Vector2.from_angle(q * PI / 3 + .3) * 17 * g
		draw_line(p - d, p + d, Color("#3d2817"), 8, true)
	_flame(self, p, (22 if camp.els.has("wind") else 18) * g * (.55 + .45 * minf(1, camp.left / 12.0)), 3)
	if camp.els.has("wind"):
		for q in 3:
			var a := Run.time * 1.4 + q * TAU / 3
			draw_arc(p, 40 + 7 * sin(Run.time + q), a, a + 1.1, 16, Color("#e8fff4", (.25 + .35 * bright) * g), 2.5, true)


## Over people: sparks, the wisp and the lantern.
func _draw_over() -> void:
	if get_parent() != Run.zone or Run.P == null or Run.quiet: return
	_draw_ghost()
	if not camp.is_empty():
		for q in 6:
			var u := fmod(Run.time * .55 + q * .167, 1.0)
			_over.draw_circle(camp.p + Vector2(10 * sin(q * 2.1 + u * 5), -14 - 46 * u), 2.2 * (1 - u) + .6, Color("#ffc266", 1 - u))
		if camp.near and camp.rest < HearthData.REST and not camp.els.is_empty() and ready():
			_over.draw_arc(camp.p, 34, -PI / 2, -PI / 2 + TAU * camp.rest / HearthData.REST, 32, Color("#ffd9a8", .6), 2.5, true)
	if not wisp.is_empty():
		var k: float = minf(1, wisp.left / 5.0)
		var s := 1.4 if wisp.stirred else 1.0
		_pool(_over, wisp.p, 34 * s, Color("#ffb85a"), .5 * k)
		_over.draw_circle(wisp.p, 6.5 * s, Color("#ffd98a", k))
		_over.draw_circle(wisp.p, 3.2 * s, Color("#fffbe8", k))
	if lantern:
		var c := Run.P.position + Vector2(-30, -34 + 3 * sin(Run.time * 2))
		_pool(_over, c, 46, Color("#ffe97a"), .5)
		_over.draw_arc(c, 13, 0, TAU, 24, Color("#fff3b0", .55), 1.6, true)
		for q in 4:
			var a := floorf(Run.time * 14) * 2.4 + q * TAU / 4
			var m := c + Vector2.from_angle(a + .5) * 6
			_over.draw_polyline(PackedVector2Array([c, m, c + Vector2.from_angle(a) * 12]), Color("#fffbe0"), 1.8, true)

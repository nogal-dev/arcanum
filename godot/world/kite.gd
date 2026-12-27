class_name Kite
extends Node2D
## "The kite" (v0.144, docs/zona-stormcrag-misiones.md §2; places and numbers in KiteData, words in KiteWords): the bridge over the
## Galecrag's chasm has been down for years, and Wren, eleven, has a kite on the far side. When it blows the kite comes over to you; you
## get under it, catch its string and tie it to the old post. With the string a rope comes over, with the rope a hawser, and Ansgar and
## Brill come down from La Calma to lay the boards while you keep it tight. The bridge stays, and people go up and down by it.
##
## Save.d.kite: state "" (not met), "asked", "rope", "hawser", "boards", "done".

static var w := {}
static var _full = null
## Where people are today: they go up and down, now that they can, and change only when you come into a place.
static var _day := 0
var _over: Node2D
var _words: Node2D


static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * KiteData.T
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func _d() -> Dictionary:
	var d = Save.d.get("kite")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.kite = {}
	Save.d.kite.merge({"state": ""})
	_full = Save.d.kite
	return _full
static func state() -> String: return _d().state
static func done() -> bool: return state() == "done"
static func now() -> String:
	return T(KiteWords.STEPS["held" if on() and w.mode == "held" else state() if KiteWords.STEPS.has(state()) else "asked"])


## How much of the bridge there is, for whoever draws it (Peaks): under 0, nothing but its posts; its boards, from the north.
static func laid(i: int) -> float:
	if Storm.snapped(i): return -1.0
	if i != KiteData.BRIDGE or Run.zone == null or Run.zone.id != KiteData.ZONE or done(): return 1.0
	return (w.k if on() else 0.0) if state() == "boards" else -1.0


# ---------------------------------------------------------------- where everybody is

static func new_day() -> void: _day = int(Save.d.played / KarmaData.DAY)


## Those who have moved: Wren once she can cross, and Odo on the days he climbs up to sell.
static func home(id: String) -> Variant:
	if id == "wren" and Sled.home() != null and Run.zone != null and Run.zone.id == KiteData.ZONE: return Sled.home()
	if Run.zone == null or Run.zone.id != KiteData.ZONE or not done(): return null
	if Run.zone.id == KiteData.ZONE and Skies.moved(): return null
	if id == "wren": return w.wren if on() and w.over else sq(KiteData.WREN_HOME)
	if id == "odo" and _day % 3 == 2 and not (on() and w.over) and Chick.state() in ["friend", "done"] and Save.d.get("troubles", {}).get("fogroad", {}).get("state", "") == "done": return sq(KiteData.ODO_UP)
	return null
static func hurry(id: String) -> bool: return id == "wren" and on() and w.over


## The children are in Hollowmere on some days, and then not in La Calma.
static func absent(id: String, zone: Zone) -> bool:
	if id in KiteData.HELP: return on() and w.mates.has(id)      # (down at the chasm, with their hands busy)
	if zone == null or not id in KiteData.GO_DOWN or Skies.moved(): return false      # (they live there: world/skies.gd)
	if id == "wren" and Sled.keeps(): return zone.id == "hub"
	var down: bool = done() and _day % 2 == 1 and not (on() and w.over)
	return not down if zone.id == "hub" else down if zone.id == KiteData.ZONE else false


# ---------------------------------------------------------------- laying it out

static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != KiteData.ZONE or not Peaks.on(): return
	w = {"world": world, "zone": zone, "mode": "hover", "t": 0.0, "at": sq(KiteData.HOVER), "from": Vector2.ZERO, "to": Vector2.ZERO, "h": 1.0, "swing": 0.0, "ent": null, "miss": 0,
		"pull": false, "k": 0.0, "hp": 0.0, "slip": 0.0, "wave": 0, "body": null, "over": false, "wren": sq(KiteData.WREN), "path": [], "called": false, "far": false, "look": Vector2.ZERO, "mates": {}, "blew": false}
	if not done():
		w.body = StaticBody2D.new()
		w.body.collision_layer = Zone.L_WALK
		w.body.collision_mask = 0
		var c := CollisionPolygon2D.new()
		var pts := PackedVector2Array()
		for q in KiteData.GAP: pts.append(sq(q))
		c.polygon = pts
		w.body.add_child(c)
		zone.add_child(w.body)
	if state() in ["hawser", "boards"]: for id in KiteData.HELP: _helper(id, sq(KiteData.HELP[id]))
	var v := Kite.new()
	v.name = "Kite"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	v._over = v._layer(6, v._draw_over)
	v._words = v._layer(8, v._draw_words)
	v._words.visibility_layer = GameWorld.LABELS


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


static func _helper(id: String, at: Vector2) -> void:
	var m := Mates.add(w.world, Mate.make(id, at, Mate.pic(id, "")))
	m.prized = true
	m.busy = true
	m.look = PI / 2
	w.mates[id] = m
static func mate(id: String) -> Mate:
	var m = w.mates.get(id) if on() else null
	return m if m != null and is_instance_valid(m) else null


static func _south(p: Vector2) -> bool: return p.y > sq(KiteData.HOVER).y
static func _wren(s: String, c := Color("#ffd9a0")) -> void: Run.call_out(T(Quests._npc("wren").name), T(s), w.wren if w.over else sq(KiteData.WREN), c)


# ---------------------------------------------------------------- each frame

## Your hands are on the rope: you don't walk.
static func glancing() -> bool: return on() and w.pull
## No spells with your hands on the rope (with the string you can: something may come).
static func holds() -> bool: return glancing()
static func look_away() -> Vector2: return w.look if on() else Vector2.ZERO


static func update(dt: float) -> void:
	if not on(): return
	var P := Run.P
	w.t += dt
	var gust: Array = Peaks.gust(sq(KiteData.HOVER))
	var blows: bool = gust[0] == "blow"
	w.look = w.look.lerp(Vector2(0, -150) if w.pull else Vector2.ZERO, 1 - exp(-3 * dt))
	if w.over: _runs(dt)
	if done(): return
	if state() == "":
		if not w.called and _south(P.position) and P.position.distance_to(sq(KiteData.POST)) < KiteData.CALLS * KiteData.T and Run.fight <= 0 and Run.mode == "play":
			w.called = true
			_wren(KiteWords.W_HEY)
	_fly(dt, blows and not w.blew)
	w.blew = blows
	_haul(dt, blows)
	if w.ent != null and is_instance_valid(w.ent): w.ent.position = _seen_at() if w.mode in ["hover", "comes", "sinks"] and state() == "asked" else Vector2(-900, -900)


## Where it is seen, over the ground below it.
static func _seen_at() -> Vector2: return w.at + Vector2(0, -70 * w.h)


## The kite, on its own: over there until it blows, then across, and down; in a bush if nobody catches it, and home on its string.
static func _fly(dt: float, starts: bool) -> void:
	if not state() in ["", "asked"]: return
	var P := Run.P
	if state() == "asked" and (w.ent == null or not is_instance_valid(w.ent)): w.ent = Spire._stand_in(w.world, Vector2(-900, -900), .75, "kite-kite")
	match w.mode:
		"hover":
			w.at = sq(KiteData.HOVER) + Vector2(sin(w.t * 1.1) * 26, sin(w.t * .7 + 1) * 14)
			w.h = 1.0
			if (starts or Nest.breath() <= 0 and w.t > 9) and state() == "asked": comes()      # (with no wind left, she runs with it)
		"comes":
			var k := minf(1, w.t / KiteData.COMES)
			w.at = w.from.lerp(w.to, k * k * (3 - 2 * k))
			w.h = 1.0 + .5 * sin(PI * k)
			if k >= 1: _mode("sinks")
		"sinks":
			w.h = maxf(0, w.h - dt / KiteData.SINKS)
			w.swing += dt
			w.at = w.to + Vector2(sin(w.swing * 2.1) * KiteData.SWING * minf(1, w.h * 2), 0)
			if w.h <= 0:
				_mode("snag")
				_wren(KiteWords.W_MISS[w.miss % KiteWords.W_MISS.size()])
				w.miss += 1
				Sound.play("dash", w.at, -8, .8)
		"snag":
			if w.t > KiteData.SNAG: _home()
		"back":
			var k := minf(1, w.t / KiteData.BACK)
			w.at = w.from.lerp(sq(KiteData.HOVER), k * k * (3 - 2 * k))
			w.h = move_toward(w.h, 1.0, dt / KiteData.BACK * 1.4)
			if k >= 1: _mode("hover")
		"none":
			if w.t > KiteData.NEW: _mode("hover")
		"held":
			# it flies out behind you, wherever the wind goes
			w.at = w.at.lerp(P.position + Peaks.way(P.position) * 96 + Vector2(sin(w.t * 1.6) * 18, 0), 1 - exp(-3 * dt))
			w.h = 1.0
			if P.position.distance_to(sq(KiteData.POST)) > KiteData.LEASH * KiteData.T or P.hp <= 0:
				_wren(KiteWords.W_LOST)
				_home()


static func _mode(m: String) -> void:
	w.mode = m
	w.t = 0.0
static func _home() -> void:
	w.from = w.at
	_mode("back")


## Over the chasm, to one of the clear places on your side: never on top of you, never too far to run to.
static func comes() -> void:
	var best := []
	for q in KiteData.SPOTS: best.append([absf(sq(q).distance_to(Run.P.position) - 190), sq(q)])
	best.sort_custom(func(a, b): return a[0] < b[0])
	w.from = w.at
	w.to = best[randi() % 3][1]
	w.swing = 0.0
	_mode("comes")
	Sound.play("gust", w.at, -4, 1.3)


## Your magic has reached it. Wind carries it, one way or the other, or holds it up; fire burns it; anything else knocks it down.
static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("kite-")
static func hit(_e: Enemy, el: String, form: String) -> void:
	if not on() or state() != "asked" or not w.mode in ["hover", "comes", "sinks"]: return
	if el in ["fire", "lightning"]:
		Run.ring(_seen_at().x, _seen_at().y, 60, Color("#ff8a3a"), .5)
		Sound.play("hit_fire", w.at, -4)
		_mode("none")
		return _wren(KiteWords.W_BURN)
	if el == "wind":
		if w.mode == "sinks": w.h = minf(1.0, w.h + .3)
		elif w.mode == "hover" and form == "lance": comes()      # (wind's lance drags toward you)
		return
	if w.mode == "sinks": w.h = minf(w.h, .3)


# ---------------------------------------------------------------- the rope

static func _haul(dt: float, blows: bool) -> void:
	if not state() in ["rope", "hawser", "boards"]: return
	var P := Run.P
	w.slip = maxf(0, w.slip - dt)
	_help(dt)
	if w.wave == 1 and not Run.E.any(func(e): return e.has_meta("kite") and e.hp > 0):
		w.wave = 2
		_say("brill", KiteWords.B_AGAIN)
	if not w.pull: return
	if P.hp < w.hp or P.stun > 0 or P.frozen > 0 or Run.fight > 0: return let()
	w.hp = P.hp
	P.position = P.position.lerp(sq(KiteData.STAND) + Vector2(0, 16 * sin(w.k * 40)), 1 - exp(-8 * dt))
	var m: Vector2 = w.world.test_input.get("move", Controls.move_vector())
	if m.y < .3: return
	if blows:
		if w.slip <= 0:
			Run.txt(P.position.x, P.position.y - 58, T(KiteWords.SLIP), "#ffb09a", true, 2.0)
			Sound.play("dash", P.position, -6, .6)
			w.slip = 3.0
		w.k = maxf(0, w.k - KiteData.SLIPS * dt)
		return
	var i: int = ["rope", "hawser", "boards"].find(state())
	var was := int(w.k * 9)
	w.k = minf(1.0, w.k + KiteData.PULLS[i] * dt)
	if int(w.k * 9) != was: Sound.play("latch", P.position, -10, randf_range(.6, .8))
	if i == 2 and w.wave == 0 and w.k >= KiteData.COME_AT: return _come()
	if w.k >= 1: _next(i)


static func _next(i: int) -> void:
	w.k = 0.0
	match i:
		0:
			_d().state = "hawser"
			_wren(KiteWords.W_HAWSER)
			for id in KiteData.HELP:
				if mate(id) == null: _helper(id, sq(KiteData.FROM) + Vector2(40 if id == "brill" else 0, -30 if id == "brill" else 0))
				mate(id).to = [sq(KiteData.HELP[id])]
				mate(id).mind = "go"
			_say("ansgar", KiteWords.A_COMING)
		1:
			_d().state = "boards"
			_wren(KiteWords.W_BOARDS)
		2: return finish()
	Sound.play("learn", null, -8)
	Save.save()


static func _say(id: String, s: String) -> void:
	if mate(id) != null: mate(id).say(s, true)
	else: _wren(s)


## Ansgar and Brill kneel at the last board, and go on with it.
static func _help(dt: float) -> void:
	if state() != "boards": return
	var q: Array = Peaks.w.map.bridges[KiteData.BRIDGE]
	var a := Vector2(q[2], q[3])
	var z := Vector2(q[0], q[1])
	var side := 1
	for id in KiteData.HELP:
		var m := mate(id)
		if m == null: continue
		m.mind = "work"
		m.still_as = "pick" + ("2" if w.pull and fmod(w.t + side * .3, .9) < .3 else "1")
		if Mate.pic(id, m.still_as) == null: m.still_as = ""
		m.position = m.position.lerp(a.lerp(z, w.k) + Vector2(side * 15, -26 - 10 * side), 1 - exp(-3 * dt))
		m.look = PI / 2
		side = -1


## Halfway, up the slope behind you.
static func _come() -> void:
	w.wave = 1
	let()
	_say("brill", KiteWords.B_LOOK)
	var lv := Rules.zone_levels(KiteData.ZONE)
	for q in KiteData.WAVE:
		var e: Enemy = w.world.add_creature(Enemy.make(q[0], sq([q[1], q[2]]), int(lv[0]) + 1))
		e.set_meta("kite", true)
		e.aggro = true


static func let() -> void: w.pull = false


static func finish() -> void:
	_d().state = "done"
	let()
	if w.body != null: w.body.queue_free()
	w.body = null
	w.over = true
	w.path = [sq([57.6, 139.6]), sq([57.4, 147.6]), sq([58.8, 149.4])]
	_wren(KiteWords.W_FIRST)
	for id in KiteData.HELP:
		var m := mate(id)
		if m == null: continue
		m.still_as = ""
		m.busy = false
		m.mind = "go"
		m.to = [sq([57.5, 147.6]), sq([55.6, 148.8] if id == "ansgar" else [60.4, 148.6])]
		m.home = m.to[-1]
	People.add("wren", "kite_done")
	Rules.gain_char_xp(KiteData.XP)
	Save.d.quests[KiteData.QUEST].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != KiteData.QUEST)
	Karma.word(KiteData.ZONE, "good", 4.0)
	Run.toast(T(KiteWords.STEPS.done), Color("#fff3c4"))
	Sound.play("learn")
	Save.save()


## Wren is over the bridge before anybody.
static func _runs(dt: float) -> void:
	if w.path.is_empty(): return
	w.wren = w.wren.move_toward(w.path[0], 205 * dt)
	if w.wren.distance_to(w.path[0]) < 2: w.path.pop_front()


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or done(): return ""
	if w.pull: return "kite:let"
	if not _south(p): return ""
	var by := p.distance_to(sq(KiteData.POST))
	if state() == "" and by < 5 * KiteData.T: return "kite:answer"
	if state() == "asked":
		if w.mode == "sinks" and w.h < KiteData.LOW and p.distance_to(w.at) < KiteData.CATCH: return "kite:catch"
		if w.mode == "held" and by < 70: return "kite:tie"
	if state() in ["rope", "hawser", "boards"] and Run.fight <= 0 and w.wave != 1 and p.distance_to(sq(KiteData.STAND)) < 90: return "kite:pull"
	return ""


static func prompt(what: String) -> String:
	return {"answer": KiteWords.P_ANSWER, "catch": KiteWords.P_CATCH, "tie": KiteWords.P_TIE, "pull": KiteWords.P_PULL, "let": KiteWords.P_LET}[what.get_slice(":", 1)]


static func use(what: String) -> void:
	match what.get_slice(":", 1):
		"answer":
			ask()
			_wren(KiteWords.W_YES)
		"catch":
			_mode("held")
			_wren(KiteWords.W_CAUGHT)
			Sound.play("latch", Run.P.position)
		"tie":
			_mode("tied")
			_d().state = "rope"
			w.k = 0.0
			_wren(KiteWords.W_TIED)
			Sound.play("latch", Run.P.position, 0, .8)
			Run.toast(T(KiteWords.W_ROPE), Color("#ffd9a0"))
			Save.save()
		"pull":
			w.pull = true
			w.hp = Run.P.hp
			Sound.play("latch", Run.P.position)
		"let": let()


static func ask() -> void:
	if state() != "": return
	_d().state = "asked"
	w.called = true
	Commission.start(KiteData.QUEST)
	People.add("wren", "kite")
	Save.save()


## Wren, when you have got to her side without a bridge.
static func talk(n: Dictionary, close: Callable, _reopen: Callable) -> Dictionary:
	if state() != "": return Quests._say(n, T(KiteWords.O_NORTH2), [{"label": T(KiteWords.BYE), "fn": close}])
	return Quests._say(n, T(KiteWords.O_NORTH), [{"label": T(KiteWords.Q_KITE), "fn": func():
		ask()
		close.call()}, {"label": T(KiteWords.BYE), "fn": close}])


## From the test panel.
static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.quests.erase(KiteData.QUEST)
	Save.d.erase("kite")
	Save.d.erase("calma")
	if Save.d.get("troubles") is Dictionary: Save.d.troubles.fogroad = {"state": "done", "at": 0, "el": "wind", "fit": "good"}
	var at := [57.4, 153.0]
	if what != "first":
		_d().state = {"kite": "asked", "rope": "rope", "boards": "boards"}.get(what, "done")
		Save.d.quests[KiteData.QUEST] = {"state": "done" if done() else "active", "n": 0}
		at = {"done": [57.4, 150.6], "village": [57.6, 78.0]}.get(what, KiteData.STAND)
	if what == "down":      # (a day when the children are in Hollowmere)
		if int(Save.d.played / KarmaData.DAY) % 2 == 0: Save.d.played += KarmaData.DAY
		return world.enter_zone("hub", Vector2(1500, 1268))
	world.enter_zone(KiteData.ZONE, sq(at))


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void:
	queue_redraw()
	_over.queue_redraw()
	_words.queue_redraw()


func _mine() -> bool: return on() and is_same(w.zone, get_parent()) and Run.P != null and Run.P.position.distance_to(sq(KiteData.HOVER)) < 1500


static func _rope(ci: CanvasItem, a: Vector2, b: Vector2, sag: float, wide: float, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in 21:
		var u := i / 20.0
		pts.append(a.lerp(b, u) + Vector2(sag, 0) * 4 * u * (1 - u))
	ci.draw_polyline(pts, Color("#33281a"), wide + 2.2, true)
	ci.draw_polyline(pts, c, wide, true)


func _draw() -> void:
	if not _mine() or done(): return
	var q: Array = Peaks.w.map.bridges[KiteData.BRIDGE]
	var s := Vector2(q[0], q[1])
	var n := Vector2(q[2], q[3])
	var sway := sin(w.t * 1.7) * 5
	if state() != "boards":
		# what is left of the old one: two ends of rope over the edge, and a few boards still on them
		for x in [-1, 1]:
			var a := n + Vector2(x * 37, 3)
			_rope(self, a, a + Vector2(x * -9 + sway * .5, 62 + x * 12), 5 * x, 2.8, Color("#8f7d58"))
			_rope(self, s + Vector2(x * 37, -3), s + Vector2(x * 34, -24 - x * 7), 3 * x, 2.8, Color("#8f7d58"))
		for i in 3:
			draw_set_transform(n + Vector2(sway * .1 * i, 13 + i * 15), [.05, -.16, .34][i])
			draw_rect(Rect2(-31 + i * 4, -4.6, 60 - i * 9, 9.2), Color("#2c2117"))
			draw_rect(Rect2(-30 + i * 4, -3.6, 58 - i * 9, 7.2), Color(PeaksData.WOOD[i % 4]).darkened(.25))
		draw_set_transform(Vector2.ZERO)
		# and the new ones, coiled and waiting for eleven years
		for c in [[Vector2(66, -44), 17.0], [Vector2(98, -30), 14.0]]:
			var o: Vector2 = n + c[0]
			draw_circle(o + Vector2(4, 5), c[1] + 2, Color(0, 0, 0, .28), true, -1, true)
			for r in range(int(c[1]), 3, -4):
				draw_circle(o, r + 1.2, Color("#33281a"), true, -1, true)
				draw_circle(o, r, Color("#c2a670") if (r / 4) % 2 else Color("#ab8f5c"), true, -1, true)
			draw_circle(o, 3.2, Color("#33281a"), true, -1, true)
	var post := sq(KiteData.POST)
	var far := sq(KiteData.WREN) + Vector2(18, 18)
	if state() == "rope": 
		_rope(self, far, post, 14 + sway, 1.0, Color("#efe6d0"))
		if w.k > 0: _rope(self, far, far.lerp(post, w.k), 12 + sway, 2.8, Color("#c2a670"))
	elif state() == "hawser":
		_rope(self, far, post, 12 + sway, 2.8, Color("#c2a670"))
		if w.k > 0: _rope(self, far, far.lerp(post, w.k), 9 + sway, 5.0, Color("#b59a68"))
	if state() in ["rope", "hawser", "boards"]:
		var hands: Vector2 = Run.P.position + Vector2(0, -20) if w.pull else post + Vector2(12, 34)
		_rope(self, post, hands, 0 if w.pull else 10, 1.0 if state() == "rope" else 2.8, Color("#c2a670"))
	# the old post
	for c in [[Vector2(4, 5), 11.0, Color(0, 0, 0, .3)], [Vector2.ZERO, 11.0, Color("#33281a")], [Vector2.ZERO, 9.2, Color("#7d5c38")], [Vector2(-1.5, -1.5), 5.6, Color("#a07c50")]]: draw_circle(post + c[0], c[1], c[2], true, -1, true)


func _draw_over() -> void:
	if not _mine() or not state() in ["", "asked"] or w.mode == "none": return
	var p := _seen_at()
	if w.mode == "snag": p = w.at
	_over.draw_set_transform(w.at + Vector2(10, 14), .3)
	_over.draw_colored_polygon(_shape(17), Color(0, 0, 0, .13 + .17 * (1 - minf(1, w.h))))
	_over.draw_set_transform(Vector2.ZERO)
	# its string, back to her (or by your hand)
	var hand := sq(KiteData.WREN) + Vector2(14, 12)
	if w.mode == "held":
		_over.draw_line(hand, Run.P.position + Vector2(8, -6), Color("#fff8e4", .85), 1.4, true)
		_over.draw_line(Run.P.position + Vector2(8, -6), p, Color("#fff8e4", .85), 1.4, true)
	else: _over.draw_line(hand, p, Color("#fff8e4", .8), 1.4, true)
	var a := .3 + .16 * sin(w.t * 2.3) if w.mode != "snag" else 1.2
	var size := 25 + 9 * minf(1, w.h)
	# its tail
	var tail := PackedVector2Array()
	var down := Vector2.from_angle(a + PI / 2)
	for i in 13: tail.append(p + down * (size + i * 6.0) + down.orthogonal() * sin(w.t * 6 - i * .7) * i * .8)
	_over.draw_polyline(tail, Color("#33281a"), 3, true)
	_over.draw_polyline(tail, Color("#e6dcc4"), 1.4, true)
	for i in [3, 6, 9, 12]: _over.draw_circle(tail[i], 3.6, Color(PeaksData.FLAGS[i / 3 % 4]), true, -1, true)
	_over.draw_set_transform(p, a)
	_over.draw_colored_polygon(_shape(size + 2.4), Color("#2a2018"))
	var s := _shape(size)
	var mid := Vector2(0, -size * .28)
	for i in 4: _over.draw_colored_polygon(PackedVector2Array([mid, s[i], s[(i + 1) % 4]]), Color("#d8513c") if i % 2 else Color("#f0c65a"))
	_over.draw_line(s[0], s[2], Color("#2a2018"), 2, true)
	_over.draw_line(s[1], s[3], Color("#2a2018"), 2, true)
	_over.draw_set_transform(Vector2.ZERO)
	# (where it is going to be within reach)
	if w.mode == "sinks" and state() == "asked": _over.draw_arc(w.at, 14 + 30 * w.h, 0, TAU, 40, Color("#ffe9a8", .9 if w.h < KiteData.LOW else .45), 2.4, true)


static func _shape(s: float) -> PackedVector2Array: return PackedVector2Array([Vector2(0, -s), Vector2(s * .74, -s * .28), Vector2(0, s), Vector2(-s * .74, -s * .28)])


func _draw_words() -> void:
	if not _mine() or Run.quiet: return
	var P := Run.P
	if w.pull:
		var blows: bool = Peaks.gust(sq(KiteData.HOVER))[0] != ""
		var at := P.position + Vector2(0, 64)
		Look.wtext(_words, Look.BODY_BOLD, 15, T(KiteWords.STILL if blows else KiteWords.PULL), at, Color("#ffb09a") if blows else Color("#fff3c4"))
		_words.draw_rect(Rect2(at + Vector2(-62, 12), Vector2(124, 9)), Color("#1a1410", .85))
		_words.draw_rect(Rect2(at + Vector2(-60, 14), Vector2(120 * w.k, 5)), Color("#e8c078"))
		Look.wtext(_words, Look.BODY, 14, T(KiteWords.P_LET).format({"key": Controls.prompt("interact")}), at + Vector2(0, 40), Color("#ffd76a"))
	elif Run.talk_to.begins_with("kite:"): Look.wtext(_words, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), P.position + Vector2(0, 54), Color("#ffd76a"))

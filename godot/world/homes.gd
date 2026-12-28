class_name Homes
extends Node2D
## What there is above the capital's houses (v0.114, words and places in HomeData): whose stairs you go up and when they are
## shut to you, what there is to look at, your room at the inn, and the bell of the market, which you can ring. The floors
## themselves are Storeys.
##
## The save: Save.d.homes = {met: [houses you have been up in], looked: [what you have seen], chain: when you rang three for
## nothing, rung: {n, at}: the last strokes, four: {el, at} once you have rung four, said: [who has told you about it]}.

static var live: Homes
## The bell while it rings: {n, el, t, done: strokes sounded, over}; empty otherwise.
static var ring := {}
static var _refused := -9.0
var _say := {}            # what your mage says of what you looked at: {text, t}
var _runners: Array = []  # {spr, way: [points], i, wait, at, back, say, sent}
var _lamps := {}          # when each of the quarter's lamps answers, 0 the first and 1 the last
var _words: Node2D
var _dusk: Node2D
var _glow: Node2D
var _jolt := 0.0
var _arts := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func on() -> bool: return live != null and is_instance_valid(live) and Run.zone != null and live.get_parent() == Run.zone


static func _d() -> Dictionary:
	if not Save.d.get("homes") is Dictionary: Save.d.homes = {}
	var d: Dictionary = Save.d.homes
	if not d.has("said"): d.merge({"met": [], "looked": [], "chain": -1e9, "rung": {}, "four": {}, "said": []})
	return d


static func at(house: String, q: Array) -> Vector2: return Settle.spot(Run.zone.id, house, q[0], q[1])
static func bell_at() -> Vector2: return at("bell", HomeData.BELL)
static func hung() -> bool: return Foundry.state() == "done"
static func rung_four() -> bool: return not _d().four.is_empty()
static func chained() -> bool: return Save.d.played - float(_d().chain) < HomeData.CHAIN


static func lay(zone: Zone) -> void:
	live = null
	ring = {}
	if not zone.id in HomeData.ZONES or not Storeys.on(): return
	live = Homes.new()
	live.name = "Homes"
	live.z_as_relative = false
	live.z_index = 1          # over the floors and what they hold, under the people
	zone.add_child(live)
	if zone.id != "capgate": return
	for f in Storeys.house("bell").floors: if int(f.lv) == 2: f.airy = true
	# the bell, on its beam: you walk round it
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(2)
	b.collision_mask = 0
	var c := CircleShape2D.new()
	c.radius = HomeData.BELL_R * HomeData.T * .92
	Storeys._shape(b, c, bell_at())
	zone.add_child(b)


func _ready() -> void:
	for spec in [["_dusk", 6, 0], ["_glow", 6, 0], ["_words", 8, GameWorld.LABELS]]:
		var n := Node2D.new()
		n.z_as_relative = false
		n.z_index = spec[1]
		if spec[2]: n.visibility_layer = spec[2]
		n.draw.connect(get("_draw" + spec[0]))
		add_child(n)
		set(spec[0], n)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = m
	for k in HomeData.KEEPS: _arts[k[1]] = load("res://assets/homes/%s.webp" % k[1])
	_arts.bell_big = load("res://assets/halls/bell.png")
	_order()


## The lamps answer round the hill, ring after ring from the outside in, each ring the other way about: not in the order of the streets.
func _order() -> void:
	var zone: Zone = get_parent()
	var c := Vector2(zone.map.heights.c[0], zone.map.heights.c[1])
	var all := []
	for i in zone.map.lamps.size():
		var p := Vector2(zone.map.lamps[i][0], zone.map.lamps[i][1]) - c
		all.append([-roundi(p.length() / 520.0), p.angle_to(Vector2.LEFT if zone.id == "capgate" else Vector2.UP), i])
	for q in all: if int(q[0]) % 2: q[1] = -q[1]
	all.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	for k in all.size(): _lamps[all[k][2]] = float(k) / maxf(1, all.size() - 1)


func _exit_tree() -> void:
	if not ring.is_empty():
		_camera(GameWorld.ZOOM, 0.0)
		Run.quiet = false
	if live == self: live = null
	ring = {}


# ---------------------------------------------------------------- the stairs

static func _against() -> bool: return Karma.stage(Run.zone.id)[1] in ["guards", "alarm"] or Karma.hostile(Run.zone.id)


## Why this stair is shut to you, or "".
static func _why(h: Dictionary, s: Dictionary) -> String:
	if not on() or not HomeData.WHO.has(h.id): return ""
	if h.id == "bell" and chained() and int(s.lo) == 0: return "chain"
	if _against(): return "hostile"
	return "night" if (Lamps.night() or Daytime.night()) and ZoneMarks.away(HomeData.WHO[h.id]) else ""


static func shut(h: Dictionary, s: Dictionary) -> bool: return _why(h, s) != ""


static func refuse(s: Dictionary) -> void:
	if Run.time - _refused < 4: return
	_refused = Run.time
	Run.toast(T(HomeData.SHUT[_why(s.house, s)]), Color("#c9b8a0"))


## You set foot on a stair: the first time, whoever lives there says so.
static func climbed(h: Dictionary) -> void:
	if not on() or not HomeData.WHO.has(h.id) or _d().met.has(h.id): return
	var who: String = HomeData.WHO[h.id]
	if ZoneMarks.gone(who) or not Run.people.has(who): return
	_d().met.append(h.id)
	if Run.people[who].at.distance_to(Run.P.position) < 420: Commission.say(who, HomeData.WELCOME[h.id])
	else: Run.call_out(T(Quests._npc(who).name), T(HomeData.WELCOME[h.id]), Run.people[who].at)


## Which of its pictures a floor shows now: "" the usual one.
static func look_of(h: Dictionary, _f: Dictionary) -> String:
	match h.id:
		"home": return "" if Rumours.holds("nit:free|nit:held") else "empty"
		"cutler": return "sheets" if Hush.end() == "truth" else ""
		"weaver": return "away" if Hush.end() == "truth" else ""
	return ""


# ---------------------------------------------------------------- what is near

static func _here(house: String, lv: int) -> bool: return Run.P.storey == lv and Run.P.stair.is_empty() and Storeys.house_at(Run.P.position, lv).get("id", "") == house


static func _words_of(l: Dictionary) -> String:
	var out := ""
	for q in l.text: if Rumours.holds(q[0]): out = q[1]
	return out


static func keeps() -> Array: return HomeData.KEEPS.filter(func(k): return Rumours.holds("done:" + k[0]))


static func near(p: Vector2) -> String:
	if not on() or Run.P.storey == 0 or not ring.is_empty(): return ""
	if _here("bell", 2): return "home:bell" if p.distance_to(bell_at()) < HomeData.BELL_R * HomeData.T + 44 else ""
	var best := ""
	var d := 62.0
	if _here("inn", 1):
		if p.distance_to(at("inn", HomeData.BED)) < 66: best = "home:bed"
		for k in keeps():
			var q := p.distance_to(at("inn", k[2]))
			if q < d:
				d = q
				best = "home:keep:" + k[1]
	for l in HomeData.LOOKS:
		if not _here(l.house, l.lv) or _words_of(l) == "": continue
		var q := p.distance_to(at(l.house, l.at))
		if q < d:
			d = q
			best = "home:look:" + l.id
	return best


## Long enough since you last slept here.
static func sleepy() -> bool: return Save.d.played - float(Lamps._d().slept) >= KarmaData.DAY * .5


static func use(what: String) -> void:
	if not on(): return
	var id := what.get_slice(":", 2)
	match what.get_slice(":", 1):
		"bed":
			if not sleepy(): live._say = {"text": T(HomeData.AWAKE), "t": 0.0}
			else: Lamps.sleep()
		"keep": for k in HomeData.KEEPS: if k[1] == id: live._say = {"text": T(k[3]), "t": 0.0}
		"look":
			for l in HomeData.LOOKS: if l.id == id: live._say = {"text": T(_words_of(l)), "t": 0.0}
			if not _d().looked.has(id): _d().looked.append(id)


# ---------------------------------------------------------------- what people say

static func _once(who: String) -> bool:
	if _d().said.has(who): return false
	_d().said.append(who)
	Save.save()
	return true


## What someone has to say of all this, or {} (Quests.talk).
static func talk(id: String, n: Dictionary, close: Callable) -> Dictionary:
	if Run.zone == null or n.is_empty() or Lamps.night(): return {}
	var bye := [{"label": T("Farewell"), "fn": close}]
	if id == "bell_ringer" and chained(): return Quests._say(n, T(HomeData.CHAINED), bye)
	if rung_four() and HomeData.FOURTH.has(id) and _once(id):
		People.add(id, "four:" + id)
		return Quests._say(n, T(HomeData.FOURTH[id]), bye)
	if Karma.hostile(Run.zone.id): return {}
	if id == "bell_ringer" and not hung() and _d().rung.get("n", 0) == -1 and _once("cracked"): return Quests._say(n, T(HomeData.CRACKED), bye)
	if id == "herbalist" and _d().looked.has("jars") and _once("jars"): return Quests._say(n, T(HomeData.JARS), bye)
	if id == "innkeep" and Lamps.state() == "done" and _once("room"): return Quests._say(n, T(HomeData.ROOM), bye)
	return {}


## The strokes the two quarters are still talking about, or 0.
static func talked() -> int:
	if not Run.zone or not Run.zone.id in HomeData.ZONES: return 0
	var r: Dictionary = _d().rung
	var n := int(r.get("n", 0))
	return n if n > 0 and ring.is_empty() and Save.d.played - float(r.at) < HomeData.TALKED[n] else 0


static func _said(line: String) -> String: return T(line).format({"el": T(MagicData.ELEMENTS[Foundry._d().el].name).to_lower() if hung() else ""})
## What someone says as you go by (ZoneMarks), or [].
static func barks() -> Array:
	var n := talked()
	return HomeData.SAID[n].map(_said) if n > 0 and Run.rand() < .7 else []
## And what two of them say to each other (Gossip), or [].
static func gossip() -> Array:
	var n := talked()
	if n == 0 or Run.rand() > .65: return []
	var l: Array = HomeData.TALK[n]
	return l[floori(Run.rand() * l.size()) % l.size()]


# ---------------------------------------------------------------- the bell

## Its rope in your hand: how many times.
static func rope(close: Callable) -> Dictionary:
	var leave := {"label": T(HomeData.LEAVE), "fn": close}
	var out := {"name": T(HomeData.ROPE_NAME), "role": "", "c": "#c9a060"}
	if not hung():
		return out.merged({"text": T(HomeData.OLD), "options": [{"label": T(HomeData.OLD_RING), "fn": func():
			close.call()
			pull(1)}, leave]})
	var opts := range(3 if rung_four() else 4).map(func(i: int): return {"label": T(HomeData.TIMES[i]), "fn": func():
		close.call()
		pull(i + 1)})
	return out.merged({"text": T(HomeData.NEW_SPENT if rung_four() else HomeData.NEW), "options": opts + [leave]})


static func pull(n: int) -> void:
	if not on() or not ring.is_empty(): return
	ring = {"n": n, "el": Foundry._d().el if hung() else "", "t": 0.0, "done": 0, "since": -1.0}


## Everything stops to listen: from the fourth stroke until the last lamp.
static func still() -> bool: return on() and not ring.is_empty() and ring.n == 4 and ring.done == 4
## Seconds since the last stroke, or -1.
static func since() -> float: return ring.since if not ring.is_empty() else -1.0


static func update(dt: float) -> void:
	if not on(): return
	for d in Settle.doors: _door(d)
	live._jolt = maxf(0, live._jolt - dt)
	if not live._say.is_empty():
		live._say.t += dt
		if live._say.t > 2.0 + live._say.text.length() / 17.0: live._say = {}
	live._run(dt)
	if ring.is_empty(): return
	ring.t += dt
	if ring.done < ring.n and ring.t > .5 + ring.done * HomeData.GAP:
		ring.done += 1
		live._stroke()
		if ring.done == ring.n: ring.since = 0.0
	if ring.since < 0: return
	ring.since += dt
	if ring.n < 4 and ring.since > 1.5: _over(ring.n)
	elif ring.n == 4:
		Run.quiet = true          # (nothing on the screen but the city)
		if ring.since > HomeData.STILL and not ring.has("far"):
			ring.far = true
			live._camera(HomeData.FAR, 2.6)
		if ring.since > HomeData.FIRST and _d().four.is_empty():
			_d().four = {"el": ring.el, "at": float(Save.d.played)}
			Save.save()
		if ring.since > HomeData.OVER: _over(4)


## Two of the inn's doors are kept locked: Berta's, and yours until you have earned it. A closed shop has the Crown's paper on it.
static func _door(d: Settle.Door) -> void:
	if d.home == "inn" and d.storey == 1:
		var mine: Dictionary = d.of.doors[HomeData.DOORS.yours]
		var hers: Dictionary = d.of.doors[HomeData.DOORS.hers]
		var m := d.middle()
		if m.distance_to(Vector2(hers.x, hers.y)) < 4: _lock(d, true, HomeData.HERS)
		elif m.distance_to(Vector2(mine.x, mine.y)) < 4: _lock(d, Lamps.state() != "done", HomeData.KEPT)


static func _lock(d: Settle.Door, yes: bool, why: String) -> void:
	d.locked = yes
	d.say = why


func _stroke() -> void:
	_jolt = 1.4
	Run.shake = maxf(Run.shake, .22)
	var p := bell_at()
	if ring.el == "":
		Sound.play("bell", p, -4, HallData.PITCH * .9)
		Sound.play("grille", p, -8)
	else:
		Sound.play("bell", p, 2, HallData.PITCH)
		Run.ring(p.x, p.y, 70, MagicData.ELEMENTS[ring.el].c, .6)


## The last stroke has died away: what comes of it.
static func _over(n: int) -> void:
	var cracked: bool = ring.el == ""
	ring = {}
	var d := _d()
	if cracked:
		live._say = {"text": T(HomeData.OLD_SAY), "t": 0.0}
		d.rung = {"n": -1, "at": float(Save.d.played)}
		return
	d.rung = {"n": n, "at": float(Save.d.played)}
	match n:
		3:
			for z in HomeData.ZONES: Karma.word(z, "bad", HomeData.FALSE_ALARM)
			d.chain = float(Save.d.played)
			live._alarm()
			live._say = {"text": T(HomeData.THREE_SAY), "t": -2.5}
		4:
			Run.quiet = false
			live._camera(GameWorld.ZOOM, 2.0)
			live._say = {"text": T(HomeData.FOUR_SAY), "t": 0.0}
			Rumours.sync()
	Save.save()


func _camera(zoom: float, secs: float) -> void:
	var cam: Camera2D = Run.P.get_viewport().get_camera_2d() if Run.P != null and Run.P.is_inside_tree() else null
	if cam == null: return
	if secs <= 0: cam.zoom = Vector2.ONE * zoom
	else: create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(cam, "zoom", Vector2.ONE * zoom, secs)


# ---------------------------------------------------------------- the lamps, after four

## Has this lamp answered? The element it burns with then, or "" (Lamps.burns).
static func lamp(i: int) -> String:
	if not Run.zone or _d().four.is_empty(): return ""
	var f: Dictionary = _d().four
	if Save.d.played - float(f.at) > HomeData.FOUR: return ""
	return f.el if _answered(i) > 0 else ""


## How far into its answer a lamp is while the scene lasts: 0 not yet, 1 long lit.
static func _answered(i: int) -> float:
	if ring.is_empty() or not on(): return 1.0
	return clampf((ring.since - lerpf(HomeData.FIRST, HomeData.LAST, live._lamps.get(i, 1.0))) / 1.1, 0, 1)


# ---------------------------------------------------------------- the buckets

## They come from the streets round about: the ways that lead to the tower's door, each from its own end.
func _alarm() -> void:
	for r in _runners: r.spr.queue_free()
	_runners = []
	var door: Vector2 = Settle.home_of("bell").step()
	var ways := _ways(door)
	for k in ways.size():
		var s := Sprite2D.new()
		s.texture = load(Townsfolk.DIR + HomeData.RUNNER_LOOKS[k % HomeData.RUNNER_LOOKS.size()] + ".png")
		s.centered = false
		s.offset = Vector2(-71, -72)
		s.scale = Vector2.ONE * Player.SPR
		s.modulate.a = 0
		s.z_index = 1
		add_child(s)
		_runners.append({"spr": s, "way": ways[k], "at": ways[k][0], "i": 1, "wait": .15 * k, "stood": 0.0, "back": false, "say": k % 3 == 0, "face": 0.0})


## From the tower's door outwards, walking: every square you can get to within reach, and back along it from the far ones.
func _ways(to: Vector2) -> Array:
	const C := 48.0
	var zone: Zone = get_parent()
	var from := {Vector2i.ZERO: Vector2i.ZERO}
	var open := [Vector2i.ZERO]
	var far := []
	var lv := Heights.level(zone, to)
	while not open.is_empty():
		var a: Vector2i = open.pop_front()
		var p := to + Vector2(a) * C
		var d := p.distance_to(to)
		if d > HomeData.FROM[0]: far.append(a)
		if d > HomeData.FROM[1]: continue
		for s in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var b: Vector2i = a + s
			var q := to + Vector2(b) * C
			if from.has(b) or Heights.level(zone, q) != lv or _wall(q): continue
			from[b] = a
			open.append(b)
	var out := []
	var taken := []
	for tries in 400:
		if out.size() >= HomeData.RUNNERS or far.is_empty(): break
		var a: Vector2i = far[floori(Run.rand() * far.size()) % far.size()]
		if taken.any(func(b): return (b - a).length() < 4): continue
		taken.append(a)
		var way := []
		while a != Vector2i.ZERO:
			way.append(to + Vector2(a) * C)
			a = from[a]
		# (they stop where they find room, round about the door)
		way.resize(maxi(2, way.size() - 1 - out.size() / 3))
		out.append(way)
	return out


func _wall(p: Vector2) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var c := CircleShape2D.new()
	c.radius = 17
	q.shape = c
	q.transform = Transform2D(0, p)
	q.collision_mask = Zone.L_WALK
	return not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


func _run(dt: float) -> void:
	for r in _runners.duplicate():
		var s: Sprite2D = r.spr
		if r.wait > 0:
			r.wait -= dt
			continue
		var going: bool = r.i < r.way.size()
		s.modulate.a = move_toward(s.modulate.a, 0.0 if r.back and r.i >= r.way.size() - 2 else 1.0, dt * 2)
		if going:
			var to: Vector2 = r.way[r.i]
			r.face = (to - r.at).angle() if r.at.distance_to(to) > 1 else r.face
			r.at = r.at.move_toward(to, HomeData.RUN * (.5 if r.back else 1.0) * dt)
			if r.at.distance_to(to) < 2: r.i += 1
		elif r.back:
			_runners.erase(r)
			s.queue_free()
			continue
		else:
			r.stood += dt
			r.face = (bell_at() - r.at).angle() + .7 * sin(r.stood * 1.4 + r.way.size())
			if r.stood > HomeData.STAND:
				r.back = true
				r.way.reverse()
				r.i = 1
		s.position = r.at
		s.rotation = lerp_angle(s.rotation, r.face + PI / 2, minf(1, dt * 7))
		s.z_as_relative = false
		s.z_index = Storeys.z_at(0, r.at, 2)


# ---------------------------------------------------------------- drawing

func _process(_dt: float) -> void:
	if is_queued_for_deletion() or get_parent().is_queued_for_deletion() or Run.P == null: return
	for n in [self, _words, _dusk, _glow]: n.queue_redraw()


static func _shows(house: String, lv: int) -> bool:
	for f in Storeys.house(house).get("floors", []): if int(f.lv) == lv and not f.open: return f.get("a", 0.0) > .5
	return false


func _draw() -> void:
	if get_parent() != Run.zone: return
	if get_parent().id == "capgate":
		if _shows("bell", 2): _bell()
		if _shows("inn", 1) and Run.P.storey == 1:
			for k in keeps(): _keep(k)


func _keep(k: Array) -> void:
	var tex: Texture2D = _arts[k[1]]
	draw_set_transform(at("inn", k[2]), Settle.lean("capgate", "inn"), Vector2.ONE / 3.0)
	draw_texture(tex, -tex.get_size() / 2)
	draw_set_transform(Vector2.ZERO)


## The bell from above, on its beam from side to side of the tower, and its rope made fast by the way up, with its knots.
func _bell() -> void:
	var c := bell_at()
	var turn := Settle.lean("capgate", "bell")
	var r := HomeData.BELL_R * HomeData.T
	var sway := sin(Run.time * 9) * 5 * _jolt
	var ink := Color("#18141a")
	draw_set_transform(c, turn)
	for k in 4: draw_circle(Vector2(5 + k, 8 + k * 1.4), r * (1.02 + .03 * k), Color(0, 0, 0, .13))
	# the beam, wall to wall
	var a := (0.1 - HomeData.BELL[0]) * HomeData.T
	var b := (3.95 - HomeData.BELL[0]) * HomeData.T
	var tex: Texture2D = _arts.bell_big
	var s := r / 97.0
	var tint := Color.WHITE.lerp(Color(MagicData.ELEMENTS[Foundry._d().el].c).lightened(.3), .6) if hung() else Color("#b9aa9a")
	draw_texture_rect(tex, Rect2(Vector2(0, sway) - tex.get_size() * s / 2, tex.get_size() * s), false, tint)
	if not hung():
		# (dull, green with weather, and split from the lip to the shoulder)
		draw_circle(Vector2(0, sway), r * .97, Color(.3, .4, .37, .5))
		for q in [[-.62, .5, .2], [.3, -.66, .24], [.74, .34, .13], [-.5, -.58, .14]]: draw_circle(Vector2(q[0], q[1]) * r + Vector2(0, sway), q[2] * r, Color(.42, .66, .58, .5))
		var crack := PackedVector2Array()
		for q in [[-.84, .54], [-.66, .5], [-.6, .36], [-.44, .4], [-.32, .24]]: crack.append(Vector2(q[0], q[1]) * r + Vector2(0, sway))
		draw_polyline(crack, Color("#0c0a10"), 4.6, true)
		draw_polyline(crack, Color("#3a3026"), 1.2, true)
	draw_rect(Rect2(a, -7.5, b - a, 15), ink)
	draw_rect(Rect2(a, -6, b - a, 12), Color("#6e4c2c"))
	draw_rect(Rect2(a, -6, b - a, 4), Color("#87603a"))
	for x in [-11, 11]: draw_rect(Rect2(x - 3.5, -8.5, 7, 17), Color("#4a4c56"))
	# the rope: over the beam's end and down to its cleat
	var rope := PackedVector2Array([Vector2(0, r * .3 + sway), Vector2(16, r * .8 + sway * .6), Vector2(40, r * 1.18), Vector2(66, r * 1.24)])
	draw_polyline(rope, ink, 5.6, true)
	draw_polyline(rope, Color("#c9ac78"), 3.4, true)
	var knots := 3 if rung_four() else 4
	for i in knots:
		var p := rope[1].lerp(rope[3], .22 + i * .25)
		p.y += 2.6 * sin((.22 + i * .25) * PI)
		draw_circle(p, 5.4, ink)
		draw_circle(p, 4.1, Color("#e3c890") if i == 3 else Color("#a98a58"))
	draw_circle(rope[3], 4.4, ink)
	draw_circle(rope[3], 2.9, Color("#4a4c56"))
	draw_set_transform(Vector2.ZERO)


## The light goes down a little while the whole quarter listens, so that you see the lamps come.
func _draw_dusk() -> void:
	if since() < 0 or ring.n != 4: return
	var k := smoothstep(HomeData.STILL, HomeData.FIRST, ring.since) * (1 - smoothstep(HomeData.LAST + 1, HomeData.OVER, ring.since))
	if k > 0: _dusk.draw_rect(Rect2(Run.P.position - Vector2(3600, 2400), Vector2(7200, 4800)), Color(.02, .02, .09, .5 * k))


func _draw_glow() -> void:
	if get_parent() != Run.zone: return
	var eye := Run.P.position
	# the sound going out over the roofs
	if not ring.is_empty() and ring.el != "":
		var c := Color(MagicData.ELEMENTS[ring.el].c)
		for i in ring.done:
			var k: float = (ring.t - .5 - i * HomeData.GAP) / 3.0
			if k > 0 and k < 1: _glow.draw_arc(bell_at(), 60 + k * 1100, 0, TAU, 128, Color(c, (1 - k) * .55), 7 * (1 - k) + 1.5, true)
	if _d().four.is_empty(): return
	var scene: bool = still()
	var lamps: Array = get_parent().map.lamps
	for i in lamps.size():
		var el := lamp(i)
		if el == "": continue
		var p := Vector2(lamps[i][0], lamps[i][1])
		if p.distance_to(eye) > (3200 if scene else 1000): continue
		var c := Lamps.tint(el)
		var f := .88 + .12 * sin(Run.time * 7 + i * 2.1)
		if scene:
			# (each flares as it answers)
			var u := _answered(i)
			Lamps.Glow.halo(_glow, p, (230 + 190 * sin(u * PI)) * f, Color(c, .34 * minf(1, u * 3)))
			Lamps.Glow.halo(_glow, p, 90 * f, Color(c, .5 * minf(1, u * 3)))
			Lamps.Glow.halo(_glow, p, 34, Color(1, 1, 1, .5 * minf(1, u * 3)))
		elif get_parent().id != "capgate":
			# (the west quarter's draw their own, Lamps.Glow)
			Lamps.Glow.halo(_glow, p + Vector2(0, 5), 33 * f, Color(c, .5))
			_glow.draw_circle(p + Vector2(0, 5), 6.5 * f, Color(c, .9))
			_glow.draw_circle(p + Vector2(0, 5), 3.2 * f, Color(1, 1, 1, .8))


func _draw_words() -> void:
	if get_parent() != Run.zone or Run.quiet: return
	for r in _runners:
		if r.say and r.stood > .4 and r.stood < 5.5: TroubleLayer.bubble_on(_words, r.at + Vector2(0, -34), T(HomeData.ALARM[_runners.find(r) / 3 % HomeData.ALARM.size()]), minf(1, (5.5 - r.stood) * 2))
	if not _say.is_empty():
		if _say.t > 0: TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), _say.text, minf(1, _say.t * 5))
		return
	if not Run.talk_to.begins_with("home:"): return
	var what := {"bed": HomeData.SLEEP, "bell": HomeData.PULL}.get(Run.talk_to.get_slice(":", 1), HomeData.LOOK) as String
	Look.wtext(_words, Look.BODY, 13, T(what).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

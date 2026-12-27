class_name Basins
extends Node2D
## The three basins (v0.146, a secret of the Galecrag, docs/zona-stormcrag-misiones.md): bowls cut one under another in the rocks of the
## first steps, for a rain that hasn't come in forty years. Filled from above, the water runs from one to the next, and the last one sinks
## under its weight and moves a stone with a bird on it. Behind it, what La Calma used to paint. Places in StormData, words in StormWords.
## Save.d.basins: full: the water got to the last; seen: you have been before the painting.

static var w := {}

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * StormData.T
static func _d() -> Dictionary:
	if not Save.d.get("basins") is Dictionary: Save.d.basins = {"full": false, "seen": false}
	return Save.d.basins
static func seen() -> bool: return Save.d.basins.get("seen", false) if Save.d.get("basins") is Dictionary else false
static func open() -> bool: return Save.d.basins.get("full", false) if Save.d.get("basins") is Dictionary else false
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func inside() -> bool: return Run.zone != null and Run.zone.id == StormData.ROOM


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != StormData.ZONE and zone.id != StormData.ROOM: return
	w = {"zone": zone, "k": 0.0, "run": -1.0, "say": "", "say_t": 0.0, "t": 0.0, "door": 1.0 if open() else 0.0, "wet": 0.0}
	if zone.id == StormData.ZONE:
		# (the rain fills them by itself: it's what they are for)
		if Storm.flown() and Storm.end() != "" and not open():
			_d().full = true
			w.door = 1.0
			w.rain = true
		if not open(): Spire._stand_in(world, sq(StormData.BASINS[0]), .75, "storm-basin")
		for q in StormData.BASINS: Deep._disc(zone, sq(q), 24, Storeys.walk(0))
	var v := Basins.new()
	v.name = "Basins"
	v.z_as_relative = false
	v.z_index = 1
	zone.add_child(v)
	var words := Node2D.new()
	words.z_as_relative = false
	words.z_index = 8
	words.visibility_layer = GameWorld.LABELS
	words.draw.connect(v._words.bind(words))
	v.add_child(words)
	v.set_meta("words", words)


static func is_stand_in(e: Enemy) -> bool: return e.trouble == "storm-basin"
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or open() or w.run >= 0 or Run.time - float(w.get("at", -9.0)) < .1: return
	w.at = Run.time
	if not StormData.FILL_BY.has(el):
		if Run.time - float(w.get("not_at", -9.0)) > 5:
			w.not_at = Run.time
			Run.txt(e.x, e.y - 40, T(StormWords.B_NOTHING), "#c9b9a4", true)
		return
	w.k = minf(1.0, w.k + StormData.FILLS * float(StormData.FILL_BY[el]) * (.34 if form in SpireData.HELD_FORMS else 1.0))
	Run.ring(e.x, e.y, 40, Color("#9fd0ff"), .4)
	Sound.play("hit_water", e.position, -6, 1.2)
	if w.k < 1: return
	w.run = 0.0
	say(StormWords.B_OVER)
	for q in Run.E.duplicate(): if is_stand_in(q):
		Run.E.erase(q)
		q.queue_free()


static func say(s: String) -> void:
	w.say = T(s)
	w.say_t = 0.0


static func near(p: Vector2) -> String:
	if not on() or Run.fight > 0: return ""
	if inside(): return "basins:paint" if p.distance_to(sq(StormData.PAINTED)) < 110 else ""
	if open() and p.distance_to(sq(StormData.DOOR)) < 78: return "basins:in"
	if not open() and p.distance_to(sq(StormData.DOOR)) < 70: return "basins:door"
	for i in 3: if p.distance_to(sq(StormData.BASINS[i])) < 66: return "basins:%d" % i
	return ""


static func use(what: String) -> void:
	match what.get_slice(":", 1):
		"in": (Run.zone.get_parent() as GameWorld).enter_zone(StormData.ROOM, sq(StormData.ROOM_IN))
		"door": say(StormWords.B_DOOR)
		"paint": Run.front_now = "painted"
		"0": say(StormWords.B_RAIN if w.has("rain") else StormWords.B_FULL if open() else StormWords.B_DRY)
		"1": say(StormWords.B_FULL if open() else StormWords.B_LOWER)
		"2": say(StormWords.B_FULL if open() else StormWords.B_LAST)


## (FrontView) You have looked at all of it.
static func looked() -> void:
	if seen(): return
	_d().seen = true
	Run.toast(T(StormWords.B_SEEN), Color("#ffd76a"))
	Sound.play("learn")
	Save.save()


static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	if w.say != "":
		w.say_t += dt
		if w.say_t > 12 or w.say_t > 3 and Run.P.move != Vector2.ZERO: w.say = ""
	if inside(): return
	if open(): w.door = minf(1, w.door + dt / 1.6)
	elif w.run < 0: w.k = maxf(0, w.k - dt * .012)
	else:
		var was: float = w.run
		w.run += dt / StormData.RUNS
		for i in 2: if was < i + 1 and w.run >= i + 1: Sound.play("hit_water", sq(StormData.BASINS[i + 1]), 0, .9)
		if w.run < 2.7: return
		_d().full = true
		Run.toast(T(StormWords.B_OPEN), Color("#cfe8b0"))
		Run.shake = maxf(Run.shake, .25)
		Sound.play("groan", sq(StormData.DOOR), 2, .8)
		Save.save()


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void:
	if not on() or not is_same(w.zone, get_parent()): return
	queue_redraw()
	(get_meta("words") as Node2D).queue_redraw()


## How much water there is in each.
static func water(i: int) -> float:
	if open(): return 1.0
	if i == 0: return w.k
	return clampf(w.run - i, 0, 1) if w.run >= 0 else 0.0


func _draw() -> void:
	if not on() or Run.P == null or get_parent() != Run.zone: return
	if inside(): return _painting(sq(StormData.PAINTED))
	if Run.P.position.distance_to(sq(StormData.BASINS[1])) > 1900: return
	for j in 2: _groove(j)
	for i in 3: _bowl(i)
	_door(sq(StormData.DOOR))


func _groove(j: int) -> void:
	var line := PackedVector2Array()
	for q in StormData.SPILLS[j]: line.append(sq(q))
	line = NestArt._smooth(line)
	draw_polyline(line, Color("#2b2a2a", .75), 11, true)
	draw_polyline(line, Color("#6f6c66"), 7, true)
	draw_polyline(line, Color("#55524d"), 4, true)
	var k := 1.0 if open() else clampf(w.run - j, 0, 1) if w.run >= 0 else 0.0
	if k <= 0: return
	var n := maxi(2, int(line.size() * k))
	draw_polyline(line.slice(0, n), Color("#7fb8d8"), 5, true)
	for i in range(0, n - 1):
		if (i + int(w.t * 9)) % 5 == 0: draw_line(line[i], line[i + 1], Color(1, 1, 1, .7), 2, true)


func _bowl(i: int) -> void:
	var down: float = 4.0 * (w.door if i == 2 else 0.0)
	var p := sq(StormData.BASINS[i]) + Vector2(0, down)
	draw_circle(p + Vector2(4, 7), 39, Color(0, 0, 0, .3), true, -1, true)
	if i == 2: for s in [[42.0, "#262524"], [40.0, "#5c5954"]]: draw_circle(sq(StormData.BASINS[i]), s[0], Color(s[1]), true, -1, true)
	draw_circle(p, 38, Color("#262524"), true, -1, true)
	draw_circle(p, 35.5, Color("#9a958a"), true, -1, true)
	draw_arc(p, 33, PI, TAU, 26, Color("#b9b4a8"), 3, true)
	draw_circle(p, 27.5, Color("#262524"), true, -1, true)
	draw_circle(p, 26, Color("#4d4a46"), true, -1, true)
	draw_circle(p + Vector2(2, 3), 20, Color("#5e5a55"), true, -1, true)
	if i == 0 and not open() and w.run < 0:      # (snow that has never got round to melting)
		for q in [[-8, 5, 9], [4, 9, 11], [11, 2, 7], [-2, 0, 7]]: draw_circle(p + Vector2(q[0], q[1]), q[2] * (1 - .5 * w.k), Color("#c9cdd1"), true, -1, true)
	# the lip, on the side the groove leaves by
	if i < 2:
		var u := p.direction_to(sq(StormData.SPILLS[i][0]))
		draw_line(p + u * 25, p + u * 39, Color("#4d4a46"), 13, true)
		if open() or w.run >= i: draw_line(p + u * 22, p + u * 40, Color("#7fb8d8"), 8, true)
	var k := water(i)
	if k > .02:
		draw_circle(p, 26 * sqrt(k), Color("#5f9cc0", .92), true, -1, true)
		draw_circle(p + Vector2(-3, -4), 17 * sqrt(k), Color("#8cc3de", .5), true, -1, true)
		for j in 2:
			var r := fmod(w.t * .4 + j * .5, 1.0)
			draw_arc(p, 25 * sqrt(k) * r, 0, TAU, 24, Color(1, 1, 1, .45 * (1 - r)), 1.6, true)


## A bird cut in the rock, as wide as two doors; and, moved aside, the dark behind it.
func _door(p: Vector2) -> void:
	var k: float = smoothstep(0, 1, w.door)
	draw_rect(Rect2(p + Vector2(-54, -44), Vector2(108, 66)), Color("#1f1e1f"))
	draw_rect(Rect2(p + Vector2(-50, -40), Vector2(100, 60)), Color("#0f0e12"))
	for i in 3: draw_rect(Rect2(p + Vector2(-40 + i * 3, 4 - i * 14), Vector2(80 - i * 6, 11)), Color("#4a4640").darkened(.25 * i))
	var x := -104.0 * k
	if x < -100: x = -100
	draw_set_transform(p + Vector2(x, -10))
	draw_rect(Rect2(-50, -30, 100, 60), Color("#262524"))
	draw_rect(Rect2(-47, -27, 94, 54), Color("#87837a"))
	draw_rect(Rect2(-47, -27, 94, 9), Color("#a29d92"))
	var ink := Color("#4a4742")
	for s in [-1, 1]:
		draw_polyline(PackedVector2Array([Vector2(0, -3), Vector2(s * 15, -15), Vector2(s * 40, -11), Vector2(s * 25, -2), Vector2(s * 33, 6), Vector2(s * 16, 5), Vector2(s * 4, 11)]), ink, 3, true)
	draw_circle(Vector2(0, -12), 5, ink, true, -1, true)
	draw_polyline(PackedVector2Array([Vector2(-7, 20), Vector2(0, 8), Vector2(7, 20)]), ink, 3, true)
	draw_set_transform(Vector2.ZERO)


## The painted wall, from above: what shows of it at its foot, and the light you have brought.
func _painting(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(-120, -34), Vector2(240, 26)), Color("#2a2724"))
	for i in 12:
		draw_rect(Rect2(p + Vector2(-118 + i * 19.8, -32), Vector2(19, 21)), Color(["#d9d2c0", "#a9b7c2", "#e6e0d2", "#8aa26a", "#9fb0bd", "#c7b07c"][(i * 5) % 6]).darkened(.12))
	draw_rect(Rect2(p + Vector2(-120, -10), Vector2(240, 9)), Color(0, 0, 0, .3))


func _words(ci: Node2D) -> void:
	if not on() or Run.quiet or Run.P == null: return
	if w.say != "": TroubleLayer.bubble_on(ci, Run.P.position + Vector2(0, -40), w.say, minf(1, w.say_t * 5))
	elif Run.talk_to.begins_with("basins:"): Look.wtext(ci, Look.BODY, 14, T(StormWords.P_IN if Run.talk_to == "basins:in" else StormWords.P_LOOK).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

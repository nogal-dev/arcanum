class_name Cellar
extends Node2D
## The cellar under the shut mill (v0.111, docs/capital-silencio.md; numbers in CellarData, words in HushWords). Osanna pumps
## and must not stop; through the crack in the floor come the sips. Six pipes leave the pump, each with a tap, a basin and
## the mark of a workshop: every tap you open takes water from the crack, and the sips go to drink at its basin, where they
## are helpless. With all six open nothing more comes up. What holds things plugs the crack for a while.
##
## Nothing here is saved: Hush keeps where the quest is (Save.d.hush.state, "down" while this is still to be done).

## {taps: [{d, k: turned 0..1, open, fill, c: its tap, b: its basin, mouth}], clock, go, all: the sips, plug, el, hand: the tap
## you are turning (-1), from, said: calls made, t, spit: seconds until each still to come}
static var w := {}

const INK := Color("#15131a")

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * CellarData.T
static func on(zone: Zone) -> bool: return zone != null and zone.id == CellarData.ZONE and not w.is_empty()
static func fighting() -> bool: return on(Run.zone) and w.go
static func open_taps() -> int: return w.taps.filter(func(q): return q.open).size()


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != CellarData.ZONE: return
	var go := Hush.state() == "down"
	w = {"taps": [], "clock": CellarData.BEAT - CellarData.FIRST, "go": go, "all": [], "plug": 0.0, "el": "", "hand": -1, "from": Vector2.ZERO, "said": 0, "t": 0.0, "spit": [], "world": world, "drunk": false, "since": 9.0, "quiet": 0.0 if go else 1.0}
	Deep._disc(zone, sq(CellarData.PUMP), CellarData.PUMP_R, Zone.L_WALK)
	for d in CellarData.TAPS:
		var b := Rect2(d.basin[0], d.basin[1], d.basin[2], d.basin[3])
		b = Rect2(b.position * CellarData.T, b.size * CellarData.T)
		var pts := PackedVector2Array()
		for q in d.pipe: pts.append(sq(q))
		w.taps.append({"d": d, "k": 0.0 if go else 1.0, "open": not go, "fill": 0.0 if go else 1.0, "c": sq(d.tap), "b": b, "pts": pts})
		_box(zone, b)
	if go:
		w.aim = []
		for i in CellarData.CRACK_AT.size(): w.aim.append(Spire._stand_in(world, sq(CellarData.CRACK_AT[i]), .75, "mill-crack"))
	var v := Cellar.new()
	v.name = "Cellar"
	v.z_index = -3
	zone.add_child(v)


static func _box(zone: Zone, r: Rect2) -> void:
	var b := StaticBody2D.new()
	b.collision_mask = 0
	b.collision_layer = Zone.L_WALK
	var s := CollisionShape2D.new()
	var q := RectangleShape2D.new()
	q.size = r.size
	s.shape = q
	b.add_child(s)
	b.position = r.get_center()
	zone.add_child(b)


# ---------------------------------------------------------------- your hands

static func near(p: Vector2) -> String:
	if not on(Run.zone) or w.hand >= 0: return ""
	for i in w.taps.size():
		if not w.taps[i].open and p.distance_to(w.taps[i].c) < CellarData.TAP_NEAR: return "hush:tap:%d" % i
	if p.distance_to(sq(CellarData.LADDER)) < 54: return "hush:up"
	if Hush.state() in ["calm", "yard"] and Hush._d().met and p.distance_to(sq(CellarData.LEDGER)) < 100: return "hush:ledger"
	return ""


static func use(what: String) -> void:
	if what.begins_with("hush:tap:"):
		w.hand = int(what.substr(9))
		w.from = Run.P.position
		Sound.play("creak", w.taps[w.hand].c, -2, 1.3)
	elif what == "hush:up": Hush.climb(w.world)


## You turn it while you stand there; what you have turned stays turned.
static func _turning(dt: float) -> void:
	if w.hand < 0: return
	var q: Dictionary = w.taps[w.hand]
	if Run.P.position.distance_to(w.from) > CellarData.STRAY or Run.P.hp <= 0:
		w.hand = -1
		return
	var was: float = q.k
	q.k = minf(1, q.k + dt / CellarData.TURN)
	if int(q.k * 5) != int(was * 5): Sound.play("latch", q.c, -7, 1.0 + .1 * q.k)
	if q.k >= 1:
		w.hand = -1
		_open(q)


static func _open(q: Dictionary) -> void:
	q.open = true
	Sound.play("drain", q.c, 2, 1.15)
	Sound.play("hit_water", q.c, -2)
	Run.ring(q.b.get_center().x, q.b.get_center().y, 90, CellarData.WATER, .6)


# ---------------------------------------------------------------- the crack

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "mill-crack"


## What holds things holds this too, for a while.
static func hit(e: Enemy, el: String) -> void:
	if not fighting() or not HushData.HOLDS.has(el): return
	if w.plug <= 0: Sound.play("hit_" + el, e.position, 0)
	w.plug = CellarData.PLUG
	w.el = el


static func _crack_at() -> Vector2:
	var i := floori(Run.rand() * (CellarData.CRACK.size() - 1))
	return sq(CellarData.CRACK[i]).lerp(sq(CellarData.CRACK[i + 1]), Run.rand())


static func _rise() -> void:
	var e := Enemy.make("sip", _crack_at(), Lamps.foe_level(), "normal")
	e.def = e.def.duplicate(true)
	e.fade = 0.0
	e.cd = 1.2
	e.aggro = true
	Lamps._soak(e, "water")
	w.world.add_creature(e)
	w.all.append(e)
	Sound.play("hit_water", e.position)
	Run.ring(e.x, e.y, e.r * 2.4, CellarData.WATER, .4)


## A frame of a sip that a basin draws (true); otherwise it hunts you like any creature.
static func mind(e: Enemy, dt: float, zone: Zone) -> bool:
	e.aggro = true
	e.fade = minf(1, e.fade + dt * 1.6)
	if e.fade < 1:
		e.drinking = -1
		return true
	for o in w.all:
		if o == e or not is_instance_valid(o): continue
		var gap: Vector2 = e.position - o.position
		var room: float = e.r + o.r + 6
		if gap.length() < room: e.move_and_collide((gap.normalized() if gap.length() > .5 else Vector2.from_angle(float(e.get_instance_id() % 63) * .1)) * (room - gap.length()) * minf(1, dt * 7))
	var best := -1
	for i in w.taps.size():
		if w.taps[i].fill < .5: continue
		if w.all.filter(func(o): return o != e and is_instance_valid(o) and o.hp > 0 and o.get_meta("basin", -1) == i).size() >= CellarData.DRINKERS: continue
		if best < 0 or e.position.distance_to(mouth(i, e)) < e.position.distance_to(mouth(best, e)): best = i
	e.set_meta("basin", best)
	if best < 0:
		e.drinking = -1
		return false
	var to := mouth(best, e) - e.position
	var f := Combat.speed_factor(e, true)
	if to.length() > e.r + (34.0 if e.drinking < 0 else 48.0):
		e.drinking = -1
		e.move(dt, Creatures.steer(e, to.normalized(), zone) * e.sp * LampData.HURRY * f, zone)
	else:
		e.move(dt, Vector2.ZERO, zone)
		e.drinking = best if e.stun <= 0 and e.frozen <= 0 else -1
		if e.drinking >= 0:
			Bestiary._fact(e, "light")
			if not w.drunk:
				w.drunk = true
				Run.toast(T(HushWords.DRINK), Color("#ffe9a8"))
	return true


## Where it puts its tongue: the nearest of the basin's water.
static func mouth(i: int, e: Enemy) -> Vector2:
	var b: Rect2 = w.taps[i].b.grow(-14)
	return e.position.clamp(b.position, b.end)


# ---------------------------------------------------------------- every frame

static func update(dt: float) -> void:
	if not on(Run.zone): return
	w.t += dt
	w.since += dt
	_turning(dt)
	for q in w.taps: if q.open: q.fill = minf(1, q.fill + dt / CellarData.FILL)
	w.all = w.all.filter(func(e): return is_instance_valid(e) and e.hp > 0)
	if not w.go:
		w.quiet = minf(1, w.quiet + dt * .6)
		return
	w.plug = maxf(0, w.plug - dt)
	if w.said < HushWords.CALLS.size() and w.t > HushWords.CALLS[w.said][0]:
		var line: String = HushWords.CALLS[w.said][1]
		var skip: bool = (w.said == 1 and open_taps() > 1) or (w.said == 2 and (w.plug > 0 or open_taps() > 3 or not holds()))
		w.said += 1
		if not skip: Run.call_out(T("Osanna"), T(line), sq(CellarData.STAND))
	w.clock += dt
	var n := open_taps()
	if w.clock >= CellarData.BEAT:
		w.clock -= CellarData.BEAT
		w.since = 0.0
		Sound.play("pump", sq(CellarData.PUMP), -2, 1.12)
		Run.shake = maxf(Run.shake, .1)
		if w.plug <= 0:
			for i in mini(CellarData.SPIT[n], CellarData.MOST - w.all.size() - w.spit.size()): w.spit.append(.25 + i * .3)
	for i in w.spit.size(): w.spit[i] -= dt
	while not w.spit.is_empty() and w.spit[0] <= 0:
		w.spit.pop_front()
		_rise()
	if n == w.taps.size() and w.all.is_empty() and w.spit.is_empty(): _won()


## You have something that holds.
static func holds() -> bool: return HushData.HOLDS.any(func(el): return Rules.unlocked(el))


static func _won() -> void:
	w.go = false
	for e in w.aim: e.position = Vector2(-9000, -9000)
	Hush.to("calm")
	Sound.play("groan", sq(CellarData.PUMP), -4, .7)
	Run.toast(T(HushWords.WON), Color("#ffe9a8"))
	Run.talk_now = {"npc": "osanna", "at": Run.time + 2.6}


## [[a, b, reach, strength]] for the dark (Forge.Dark): you, her candles, the water that runs.
static func lights() -> Array:
	var P: Vector2 = Run.P.position
	var out: Array = [[P, P, 430.0, -1.0]]
	var c := sq([22.3, 17.4])
	out.append([c, c, 330.0, .55])
	var h := sq([6.0, 15.0])
	out.append([h, h, 300.0, -.6])                # what comes down through the hole
	var m := sq(CellarData.PUMP)
	out.append([m, m, 260.0, -.5])
	out.append([sq(CellarData.CRACK[0]), sq(CellarData.CRACK[-1]), 230.0, -.55 * (1 - w.quiet)])
	for q in w.taps: if q.fill > 0: out.append([q.b.get_center(), q.b.get_center(), 250.0, -.7 * q.fill])
	return out + Hearth.lights()


# ---------------------------------------------------------------- drawing

var _soft: GradientTexture2D
var _add: Node2D
var _words: Node2D


func _ready() -> void:
	_soft = GradientTexture2D.new()
	_soft.gradient = Gradient.new()
	_soft.gradient.offsets = PackedFloat32Array([0, .35, 1])
	_soft.gradient.colors = PackedColorArray([Color(1, 1, 1, .9), Color(1, 1, 1, .32), Color(1, 1, 1, 0)])
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_add = Node2D.new()
	_add.material = CanvasItemMaterial.new()
	(_add.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add.draw.connect(_draw_light)
	add_child(_add)
	_words = Node2D.new()
	_words.z_as_relative = false
	_words.z_index = 8
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)
	add_child(_words)


func _live() -> bool: return Cellar.on(Run.zone) and not is_queued_for_deletion() and get_parent() == Run.zone and Run.P != null


func _process(_dt: float) -> void:
	for n in [self, _add, _words]: n.queue_redraw()


func _draw() -> void:
	if not _live(): return
	var w := Cellar.w
	_crack()
	for q in w.taps: _pipe(q)
	for q in w.taps: _basin(q)
	for q in w.taps: _tap(q)
	_pump()


## Copper in a groove of the floor; once its tap is open, the water shows as it goes by.
func _pipe(q: Dictionary) -> void:
	QuestArt.strip(self, "pipe-" + q.d.id, QuestArt.info().pipes[q.d.id])
	if q.k <= 0 or not q.open: return
	var ln := 0.0
	for i in q.pts.size() - 1:
		var a: Vector2 = q.pts[i]
		var L := a.distance_to(q.pts[i + 1])
		var u := (q.pts[i + 1] as Vector2 - a) / L
		var s := fposmod(Run.time * 190.0 - ln, 46.0)
		while s < L:
			draw_line(a + u * s, a + u * minf(L, s + 18), Color(.62, .88, 1, .75 * q.fill), 3.2, true)
			s += 46
		ln += L


## Which way its pipe comes in: its pictures are drawn with it from the north.
func _way(q: Dictionary) -> float: return (q.pts[-1] - q.pts[-2] as Vector2).angle() - PI / 2


func _basin(q: Dictionary) -> void:
	var c: Vector2 = q.b.get_center()
	var a := _way(q)
	QuestArt.pic(self, "basin", c, a, 1.0, Color.WHITE, Vector2(6, 8))
	var f: float = q.fill
	if f <= 0: return
	draw_set_transform(c, a)
	var h := Vector2(46.5, 17.2) * Vector2(lerpf(.5, 1, f), lerpf(.4, 1, f))
	draw_rect(Rect2(-h, h * 2), Color("#1f618f", .55 + .4 * f))
	draw_rect(Rect2(-h + Vector2(3, 3), h * 2 - Vector2(6, 6)), Color("#3f97cf", .5 + .4 * f))
	for i in 5:
		var u := fposmod(Run.time * .35 + i * .31, 1.0)
		var p := Vector2(fposmod(i * .755, 1.0) * 1.4 - .7, fposmod(i * .57 + .2, 1.0) * 1.1 - .55) * h
		draw_arc(p, minf(3 + 13 * u, h.y - absf(p.y)), 0, TAU, 20, Color(.9, .98, 1, .5 * (1 - u) * f), 1.6, true)
	if q.open:                                          # what falls from the pipe's mouth
		for x in [-3.5, 0.0, 3.5]: draw_line(Vector2(x, -20), Vector2(x * 1.3, -9 + 2 * sin(Run.time * 17 + x)), Color(.78, .94, 1, .85), 3.0, true)
		draw_arc(Vector2(0, -7), 5 + 2.5 * sin(Run.time * 9), 0, TAU, 18, Color(.92, .98, 1, .6), 1.6, true)
	draw_set_transform(Vector2.ZERO)


## The tap: its box on the pipe with the wheel you turn, and a brass plate with the workshop's mark.
func _tap(q: Dictionary) -> void:
	var c: Vector2 = q.c
	var dir: Vector2 = (q.pts[-1] - q.pts[-2]).normalized()
	var side := dir.orthogonal()
	if side.y < -.5 or side.x < -.5: side = -side
	QuestArt.pic(self, "plate-" + q.d.id, c + side * 42, 0, 1.45, Color.WHITE, Vector2(2, 3))
	QuestArt.pic(self, "tap-box", c, dir.angle(), 1.15, Color.WHITE, Vector2(3, 4))
	QuestArt.pic(self, "tap-wheel", c, q.k * TAU * 1.5, 1.5, Color("#d2563f") if not q.open else Color("#57a5dc"), Vector2(3, 5))


## The crack: wet all round it, with bubbles of what is down there; or plugged.
func _crack() -> void:
	var w := Cellar.w
	var pts := PackedVector2Array()
	for q in CellarData.CRACK: pts.append(Cellar.sq(q))
	for q in 3:                                # wet all round it
		var r := 1.0 - .2 * q
		var wet := PackedVector2Array()
		for i in 40:
			var a := i * TAU / 40
			wet.append(Cellar.sq([14.1, 13.25]) + Vector2(cos(a) * (190 + 14 * sin(i * 1.3)), sin(a) * (68 + 9 * sin(i * 2.1))) * r)
		draw_colored_polygon(wet, Color(.05, .12, .2, .15))
	QuestArt.strip(self, "crack", QuestArt.info().crack)
	if w.go and w.plug <= 0:
		for i in 9:
			var h := fposmod(Run.time * .8 + i * .37, 1.0)
			var p: Vector2 = pts[i % (pts.size() - 1)].lerp(pts[i % (pts.size() - 1) + 1], fposmod(i * .618, 1.0))
			draw_circle(p, (2 + 7 * h) * (1 - h * .4), Color(.42, .7, .95, .55 * (1 - h)))
	elif w.plug > 0: _plug(pts)


func _plug(pts: PackedVector2Array) -> void:
	var w := Cellar.w
	var up := smoothstep(0, .25, CellarData.PLUG - w.plug) * smoothstep(0, .7, w.plug)
	if up < .06: return
	var j: Vector2 = Vector2(sin(Run.time * 70), cos(Run.time * 81)) * 1.8 * (1 - smoothstep(.4, 1.5, w.plug))
	for i in pts.size(): pts[i] += j
	QuestArt.hold(self, w.el, pts, 17, up)


## The pump, bolted to the floor, and the long lever Osanna leans on.
func _pump() -> void:
	var w := Cellar.w
	var c := Cellar.sq(CellarData.PUMP)
	var p := Cellar.sq(CellarData.PIVOT)
	var go: bool = w.go
	var k := exp(-3.4 * w.since) if go else 0.0        # the stroke, just done
	QuestArt.pic(self, "pump-body", c, -PI / 2, 1.0, Color.WHITE, Vector2(6, 9))
	if go: draw_arc(c, 48 + 60 * (1 - k), 0, TAU, 48, Color(.6, .85, 1, .5 * k), 3.0, true)
	# the lever, longer when it is level: at each stroke it dips and looks shorter
	var L := 1 - .13 * k
	QuestArt.pic(self, "pump-lever", p, -PI / 2, Vector2(1, L), Color.WHITE, Vector2(6, 10) * (1 - .4 * k))
	if not go or not Run.people.has("osanna"): return
	var o: Vector2 = Run.people.osanna.at
	for s in [-1, 1]:                                  # her hands on it
		var a := o + Vector2(1, 11 * s)
		var b := Vector2(p.x + CellarData.LEVER * CellarData.T * L + 1, o.y + 12 * s)
		draw_line(a, b, INK, 9)
		draw_circle(b, 4.7, INK)
		draw_line(a, b + Vector2(4, 0), Color("#4d6b45"), 5.6)
		draw_circle(b, 3.1, Color("#efb98a"))


func _halo(p: Vector2, r: float, c: Color) -> void: _add.draw_texture_rect(_soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)


func _draw_light() -> void:
	if not _live(): return
	var w := Cellar.w
	for q in w.taps: if q.fill > 0: _halo(q.b.get_center(), 130, Color(.25, .6, .95, .32 * q.fill))
	if w.go and w.plug <= 0:
		var g := .3 + .4 * exp(-2.0 * w.since)
		for q in CellarData.CRACK_AT: _halo(Cellar.sq(q), 95, Color(.2, .45, .85, g))
	# the day's light, through the hole
	_halo(Cellar.sq([6.4, 14.4]), 170, Color(.55, .62, .8, .22))


func _draw_words() -> void:
	if not _live() or Run.quiet: return
	var key := {"key": Controls.prompt("interact")}
	var gold := Color("#ffd76a")
	if Run.talk_to.begins_with("hush:tap:"): Look.wtext(_words, Look.BODY, 14, tr(HushWords.TAP).format(key), Cellar.w.taps[int(Run.talk_to.substr(9))].c + Vector2(0, -34), gold)
	elif Run.talk_to == "hush:up": Look.wtext(_words, Look.BODY, 14, tr(HushWords.UP).format(key), Cellar.sq(CellarData.LADDER) + Vector2(10, -34), gold)
	elif Run.talk_to == "hush:ledger": Look.wtext(_words, Look.BODY, 14, tr(HushWords.LOOK).format(key), Cellar.sq(CellarData.LEDGER) + Vector2(0, -42), gold)

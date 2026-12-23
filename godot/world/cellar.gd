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
	draw_polyline(q.pts, Color(0, 0, 0, .35), 24.0, true)
	draw_polyline(q.pts, INK, 17.0, true)
	for p in q.pts: draw_circle(p, 8.5, INK)
	draw_polyline(q.pts, Color("#9a5a34"), 13.0, true)
	for p in q.pts: draw_circle(p, 6.5, Color("#9a5a34"))
	var ln := 0.0
	for i in q.pts.size() - 1:
		var a: Vector2 = q.pts[i]
		var b: Vector2 = q.pts[i + 1]
		var u := (b - a).normalized()
		var n := u.orthogonal()
		var hi := -3.2 if n.y > 0 or (n.y == 0 and n.x > 0) else 3.2
		draw_line(a + n * hi, b + n * hi, Color("#d08a58"), 2.6)
		var L := a.distance_to(b)
		var d := 26.0
		while d < L - 14:                       # its joints
			draw_line(a + u * d - n * 9.5, a + u * d + n * 9.5, INK, 8.0)
			draw_line(a + u * d - n * 8, a + u * d + n * 8, Color("#b9713f"), 5.0)
			d += 72
		if q.k > 0:
			var run: float = q.fill if q.open else 0.0
			var s := fposmod(Run.time * 190.0 - ln, 46.0)
			while s < L and run > 0:
				draw_line(a + u * s, a + u * minf(L, s + 18), Color(.62, .88, 1, .75 * run), 3.4, true)
				s += 46
		ln += L


func _basin(q: Dictionary) -> void:
	var b: Rect2 = q.b
	draw_rect(Rect2(b.position + Vector2(6, 8), b.size), Color(0, 0, 0, .35))
	draw_rect(b.grow(1.5), INK)
	draw_rect(b, Color("#8b8794"))
	draw_rect(Rect2(b.position, Vector2(b.size.x, 4)), Color("#a9a5b2"))
	var in_ := b.grow(-9)
	draw_rect(in_.grow(1.8), INK)
	draw_rect(in_, Color("#33313c"))
	var f: float = q.fill
	if f > 0:
		var c := in_.get_center()
		var r := Rect2(c - in_.size * f / 2, in_.size * f)
		draw_rect(r, Color("#2f86c4"))
		draw_rect(r.grow(-3), Color("#4aa6de"))
		for i in 5:
			var h := fposmod(Run.time * .35 + i * .31, 1.0)
			var p: Vector2 = r.position + Vector2(fposmod(i * .755, 1.0) * .7 + .1, fposmod(i * .57 + .2, 1.0) * .7 + .15) * r.size
			draw_arc(p, 3 + 13 * h, 0, TAU, 20, Color(.9, .98, 1, .5 * (1 - h) * f), 1.6, true)
	# where the pipe comes in
	var e: Vector2 = q.pts[-1]
	draw_circle(e, 11, INK)
	draw_circle(e, 8.6, Color("#b9713f"))
	draw_circle(e, 5, Color("#1c2a38") if f <= 0 else Color("#9fdcff"))


## The tap: an iron plate with the workshop's mark, and the wheel you turn.
func _tap(q: Dictionary) -> void:
	var c: Vector2 = q.c
	var side: Vector2 = (q.pts[-1] - q.pts[-2]).normalized().orthogonal()
	if side.y < -.5 or side.x < -.5: side = -side
	var at := c + side * 44
	draw_circle(at + Vector2(3, 5), 21, Color(0, 0, 0, .3))
	draw_circle(at, 21, INK)
	draw_circle(at, 18.5, Color("#e9e2cf") if not q.open else Color("#cfeaff"))
	draw_arc(at, 15.6, 0, TAU, 32, Color("#a08c62") if not q.open else Color("#5a9cc8"), 1.4, true)
	HushMarks.draw(self, q.d.id, at, 23, Color("#2c2734"))
	var a: float = q.k * TAU * 1.5 + side.angle()
	draw_circle(c + Vector2(3, 4), 17, Color(0, 0, 0, .3))
	draw_circle(c, 11, INK)
	draw_circle(c, 9, Color("#7d818d"))
	draw_arc(c, 15.5, 0, TAU, 32, INK, 7.0, true)
	draw_arc(c, 15.5, 0, TAU, 32, Color("#c8503e") if not q.open else Color("#4e93c4"), 4.2, true)
	for i in 4:
		var u := Vector2.from_angle(a + i * PI / 2)
		draw_line(c, c + u * 14, INK, 5.0)
		draw_line(c, c + u * 14, Color("#e8806c") if not q.open else Color("#8cc4ea"), 2.6)
	draw_circle(c, 4, INK)


## The crack: dark, with water at its lips, and what is down there showing now and then; or plugged.
func _crack() -> void:
	var w := Cellar.w
	var pts := PackedVector2Array()
	for q in CellarData.CRACK: pts.append(Cellar.sq(q))
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	var wide := PackedVector2Array()
	for s in (pts.size() - 1) * 6 + 1:
		var i := mini(s / 6, pts.size() - 2)
		var p := pts[i].lerp(pts[i + 1], s / 6.0 - i)
		var k := sin(PI * s / ((pts.size() - 1) * 6.0))
		var j := .7 + .5 * sin(s * 2.7) * sin(s * 1.3 + 1)
		top.append(p - Vector2(0, (3 + 15 * k) * j))
		low.append(p + Vector2(0, (3 + 14 * k) * (1.5 - j * .6)))
	low.reverse()
	wide = top + low
	for q in 3:                                # wet all round it
		var r := 1.0 - .2 * q
		var wet := PackedVector2Array()
		for i in 40:
			var a := i * TAU / 40
			wet.append(Cellar.sq([14.1, 13.25]) + Vector2(cos(a) * (190 + 14 * sin(i * 1.3)), sin(a) * (68 + 9 * sin(i * 2.1))) * r)
		draw_colored_polygon(wet, Color(.05, .12, .2, .15))
	_strip(wide, Color("#0b0c14"))
	var closed := wide.duplicate()
	closed.append(wide[0])
	draw_polyline(closed, INK, 5.0, true)
	draw_polyline(closed, Color(.72, .7, .78, .5), 1.6, true)
	# bits of its slabs, broken at its lips
	for i in 26:
		var on := i % 2 == 0
		var edge := top if on else low
		var k := (i + .5) / 26.0 * (edge.size() - 1)
		var p := edge[int(k)].lerp(edge[mini(int(k) + 1, edge.size() - 1)], fposmod(k, 1.0)) + Vector2(0, (-5.0 if on else 5.0) * (1 + fposmod(i * .755, 1.0)))
		var s := 5.0 + 8 * fposmod(i * .57, 1.0)
		var sl := PackedVector2Array()
		for v in 5: sl.append(p + Vector2.from_angle(i * 1.7 + v * TAU / 5 + .3 * sin(i * 3.1 + v * 2.2)) * s * (.8 + .35 * sin(i * 2.3 + v * 1.9)) * Vector2(1.25, .85))
		draw_colored_polygon(sl, Color("#8b8780").darkened(.09 * (i % 4)))
		sl.append(sl[0])
		draw_polyline(sl, INK, 2.0, true)
	if w.go and w.plug <= 0:
		for i in 9:
			var h := fposmod(Run.time * .8 + i * .37, 1.0)
			var p: Vector2 = pts[i % (pts.size() - 1)].lerp(pts[i % (pts.size() - 1) + 1], fposmod(i * .618, 1.0))
			draw_circle(p, (2 + 7 * h) * (1 - h * .4), Color(.42, .7, .95, .55 * (1 - h)))
	elif w.plug > 0: _plug(pts)


## A band given by its two edges (one there, the other back), piece by piece.
func _strip(pts: PackedVector2Array, c: Color) -> void:
	var n := pts.size()
	for i in n / 2 - 1:
		var q := PackedVector2Array([pts[i], pts[i + 1], pts[n - 2 - i], pts[n - 1 - i]])
		if absf((q[2] - q[0]).cross(q[3] - q[1])) > 2: draw_primitive(q, PackedColorArray([c, c, c, c]), PackedVector2Array())


func _plug(pts: PackedVector2Array) -> void:
	var w := Cellar.w
	var col := Color(MagicData.ELEMENTS[w.el].c)
	var up := smoothstep(0, .25, CellarData.PLUG - w.plug) * smoothstep(0, .7, w.plug)
	if up < .06: return
	var j: Vector2 = Vector2(sin(Run.time * 70), cos(Run.time * 81)) * 1.8 * (1 - smoothstep(.4, 1.5, w.plug))
	for i in 22:
		var s := i / 21.0 * (pts.size() - 1)
		var a := mini(int(s), pts.size() - 2)
		var p := pts[a].lerp(pts[a + 1], s - a) + Vector2(0, 6 * sin(i * 2.4)) + j
		var r := (9.0 + 6 * fposmod(i * .618, 1.0)) * up
		match w.el:
			"frost", "steel":
				var u := Vector2.from_angle(i * 1.9)
				var q := PackedVector2Array([p + u * r * 1.5, p + u.orthogonal() * r * .7, p - u * r * 1.2, p - u.orthogonal() * r * .7])
				draw_colored_polygon(q, col.lightened(.12 * (i % 3)))
				q.append(q[0])
				draw_polyline(q, INK, 1.8, true)
			"plant":
				var q := PackedVector2Array()
				for z in 9: q.append(p + Vector2((z - 4) * 5.5 * up, sin(z * .9 + i) * 11 * up))
				draw_polyline(q, INK, 8.0, true)
				draw_polyline(q, col.darkened(.12 * (i % 3)), 5.2, true)
			_:
				draw_circle(p, r + 1.6, INK)
				draw_circle(p, r, col.darkened(.12 * (i % 3)))
				draw_circle(p - Vector2(2, 3), r * .4, col.lightened(.2))


## The pump: an iron barrel in the floor, and the long lever Osanna leans on.
func _pump() -> void:
	var w := Cellar.w
	var c := Cellar.sq(CellarData.PUMP)
	var go: bool = w.go
	var k := exp(-3.4 * w.since) if go else 0.0        # the stroke, just done
	draw_circle(c + Vector2(6, 9), 45, Color(0, 0, 0, .35))
	draw_circle(c, 44, INK)
	draw_circle(c, 41, Color("#4d515c"))
	for i in 12:
		var u := Vector2.from_angle(i * TAU / 12 + .13)
		draw_circle(c + u * 35, 3.8, INK)
		draw_circle(c + u * 35, 2.5, Color("#9a9eab"))
	draw_arc(c, 27, 0, TAU, 48, INK, 4.0, true)
	draw_circle(c, 25 + 2 * k, Color("#6c707c"))
	draw_circle(c, 18 - 5 * k, INK)
	draw_circle(c, 16 - 5 * k, Color("#2c5f86"))
	if go: draw_arc(c, 48 + 60 * (1 - k), 0, TAU, 48, Color(.6, .85, 1, .5 * k), 3.0, true)
	# the lever, longer when it is level: at each stroke it dips and looks shorter
	var u := Vector2(1, -.27).normalized()
	var L := 92.0 - 14 * k
	draw_line(c - u * 52 + Vector2(6, 10), c + u * L + Vector2(6, 10), Color(0, 0, 0, .32), 13.0)
	draw_line(c - u * 53.5, c + u * (L + 1.5), INK, 15.0)
	draw_line(c - u * 52, c + u * L, Color("#8a6238"), 11.0)
	draw_line(c - u * 52 + u.orthogonal() * 2.6, c + u * L + u.orthogonal() * 2.6, Color("#a57a48"), 3.2)
	for q in [-38.0, 0.0, 40.0]:
		draw_line(c + u * (q - 5), c + u * (q + 5), INK, 17.0)
		draw_line(c + u * (q - 3.4), c + u * (q + 3.4), Color("#7d818d"), 14.0)
	draw_circle(c, 7, INK)
	draw_circle(c, 5, Color("#c7cad4"))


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

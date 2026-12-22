class_name ArchiveLocks
extends Node2D
## The Archive's canal (v0.93), beside Archive, which owns the rooms' water. Four stretches from the sea to the spring with
## a gate between each two: a windlass first lets the water through until both sides are level, then opens the gate. The
## monks' boat goes up it on a tow rope, and at the top the chain takes its load of stones to lift the great gate.
## Places, numbers and words are in ArchiveData; what lives while you are there is in Archive.w: gates, boat, great.

const SHUT_IN := PI * .5 - .32     # a leaf's angle when it is shut, from the canal's line

static func T(s: String) -> String: return TranslationServer.translate(s)


## The save: how the still waters stand, the gates, the boat.
static func _d() -> Dictionary:
	var a := Archive._d()
	if not a.has("locks"): a.locks = {"lv": {}, "open": [false, false, false], "pour": [false, false, false], "x": ArchiveData.BOAT_AT, "done": false}
	return a.locks


static func room(i: int) -> Dictionary: return Archive.w.rooms[ArchiveData.CANAL[i]]
static func gate_x(i: int) -> float: return ArchiveData.GATES[i] * ArchiveData.T
static func windlass(i: int) -> Vector2: return Archive.at([ArchiveData.GATES[i], ArchiveData.WINDLASS_Y])
static func boat() -> Vector2: return Vector2(_d().x, ArchiveData.CANAL_BOX[1] + ArchiveData.CANAL_BOX[3] / 2.0) * ArchiveData.T
static func level_with(i: int) -> bool: return absf(room(i).level - room(i + 1).level) < ArchiveData.EVEN


static func build(zone: Zone) -> void:
	var w := Archive.w
	var d := _d()
	for id in ArchiveData.CANAL:
		if w.rooms[id].still and not w.rooms[id].fixed: w.rooms[id].level = float(d.lv.get(id, w.rooms[id].level))
	w.gates = range(3).map(func(i: int) -> Dictionary: return {"turn": 1.0 if d.open[i] else 0.0, "wind": 0.0, "level": false})
	w.boat = {"v": 0.0, "e": null, "last": -9.0, "say": -9.0, "up": 0.0}
	w.great = {"t": ArchiveData.HOIST if d.done else -1.0, "body": null if d.done else Forge._shut(zone, Archive.box(ArchiveData.GREAT_GATE))}
	for i in 3: zone.map.circles.append([windlass(i).x, windlass(i).y, 22.0, Zone.LOW])
	zone.map.circles.append([ArchiveData.CRANE[0] * ArchiveData.T, ArchiveData.CRANE[1] * ArchiveData.T, 20.0, Zone.LOW])
	var view := ArchiveLocks.new()
	view.name = "ArchiveLocks"
	view.z_index = -8
	zone.add_child(view)
	var over := Over.new()
	over.z_index = 5
	zone.add_child(over)


static func lay(world: GameWorld) -> void:
	if _d().done: return
	Archive.w.boat.e = Spire._stand_in(world, boat(), 1.0, "ark-boat")
	Grip.things.append({"r": 40.0, "at": boat, "say": ArchiveData.TOW_SAY, "aside": true, "push": false, "pull": false,
		"sides": func() -> Array: return [Vector2.DOWN],
		# (you hold the rope from the quay, over the rail)
		"half": func(_way: Vector2) -> float: return boat().y - (ArchiveData.CANAL_BOX[1] - .4) * ArchiveData.T,
		"long": func(_way: Vector2) -> float: return (ArchiveData.BOAT[0] - .3) * ArchiveData.T,
		"shift": func(way: Vector2, by: float) -> bool: return _tow(way.x * by),
		"speed": func() -> float: return ArchiveData.TOW,
		"free": func() -> bool: return not _d().done})


# ---------------------------------------------------------------- the boat

## The stretches the boat lies in.
static func _under() -> Array:
	var x: float = _d().x
	return range(4).map(room).filter(func(r: Dictionary) -> bool: return r.box.position.x / ArchiveData.T < x + ArchiveData.BOAT[0] and r.box.end.x / ArchiveData.T > x - ArchiveData.BOAT[0])


static func afloat() -> bool: return _under().all(func(r: Dictionary) -> bool: return r.level > ArchiveData.FLOATS and r.ice <= 0)
static func in_gate(i: int) -> bool: return absf(_d().x - ArchiveData.GATES[i]) < ArchiveData.BOAT[0] + .3


## Moves it along the canal by this many units; false if the bottom, the ice, a gate or the end holds it.
static func _slide(by: float) -> bool:
	var d := _d()
	if d.done or not afloat(): return false
	var h: float = ArchiveData.BOAT[0]
	var lo: float = ArchiveData.CANAL_BOX[0] + h + .15
	var hi: float = ArchiveData.CANAL_BOX[0] + ArchiveData.CANAL_BOX[2] - h - .15
	for i in 3:
		if d.open[i]: continue
		if d.x < ArchiveData.GATES[i]: hi = minf(hi, ArchiveData.GATES[i] - h - .3)
		else: lo = maxf(lo, ArchiveData.GATES[i] + h + .75)
	var to := clampf(d.x + by / ArchiveData.T, minf(lo, d.x), maxf(hi, d.x))
	if is_equal_approx(to, d.x): return false
	d.x = to
	return true


static func _tow(by: float) -> bool:
	Archive.w.boat.v = 0.0
	if _slide(by): return true
	if not afloat() and Run.time - Archive.w.boat.say > 3:
		Archive.w.boat.say = Run.time
		Run.toast(T(ArchiveData.ICED_IN if _under().any(func(r: Dictionary) -> bool: return r.ice > 0) else ArchiveData.AGROUND), Color("#c99a66"))
	return false


## A wave, a jet or a gust sends it along.
static func hit(el: String, form: String) -> void:
	var b: Dictionary = Archive.w.boat
	if el not in ArchiveData.SHOVES or _d().done: return
	var held: bool = form in SpireData.HELD_FORMS
	if not held and Run.time - b.last < SpireData.BLOW_GAP: return
	b.last = Run.time
	var way := signf(boat().x - Run.P.position.x)
	if el == "wind" and form == "lance": way = -way
	var force: float = .7 if held else SpireData.IMPULSE.get(form, .6)
	b.v = clampf(b.v * (0.0 if held else 1.0) + way * force * ArchiveData.SHOVE, -ArchiveData.SHOVE * 1.8, ArchiveData.SHOVE * 1.8)


# ---------------------------------------------------------------- each frame

## True while the water runs.
static func update(P: Player, dt: float) -> bool:
	var w := Archive.w
	var d := _d()
	var runs := false
	for i in 3:
		var g: Dictionary = w.gates[i]
		g.turn = move_toward(g.turn, 1.0 if d.open[i] else 0.0, dt * 1.2)
		var by := _pour(i, dt)
		if by != 0:
			runs = true
			g.wind += dt * signf(by)
		if (d.pour[i] and not d.open[i]) and not g.level and level_with(i):
			Sound.play("latch", windlass(i))
			Run.txt(windlass(i).x, windlass(i).y - 74, T(ArchiveData.LEVEL_SAY), "#bfe4ff")
		g.level = level_with(i)
	for id in ArchiveData.CANAL:
		if w.rooms[id].still and not w.rooms[id].fixed: d.lv[id] = w.rooms[id].level
	_boat(P, dt)
	return runs


## Between two stretches, through the hatch or the open gate, until they are level. How much ran up the canal.
static func _pour(i: int, dt: float) -> float:
	var d := _d()
	var a := room(i)
	var b := room(i + 1)
	if not (d.pour[i] or d.open[i]) or a.ice > 0 or b.ice > 0: return 0.0
	var diff: float = a.level - b.level
	if absf(diff) < .004: return 0.0
	var by := signf(diff) * minf(absf(diff), (ArchiveData.POUR if d.open[i] else ArchiveData.RUN) * dt)
	# (the sea and the spring give and take without end, and so does a stretch your magic is filling)
	var fa: bool = a.still and not a.fixed and a.to < 0
	var fb: bool = b.still and not b.fixed and b.to < 0
	if not fa and not fb: return 0.0
	if fa: a.level -= by * (.5 if fb else 1.0)
	if fb: b.level += by * (.5 if fa else 1.0)
	for r in [a, b]: if r.still and not r.fixed: r.run = by / dt
	return by


static func _boat(P: Player, dt: float) -> void:
	var w := Archive.w
	var b: Dictionary = w.boat
	var d := _d()
	var g: Dictionary = w.great
	if d.done:
		if g.t < ArchiveData.HOIST:
			g.t += dt
			if g.t >= ArchiveData.HOIST * .8 and g.body != null:
				g.body.queue_free()
				g.body = null
				Sound.play("grille", Archive.at(ArchiveData.CRANE))
		return
	if absf(b.v) > 1:
		if not _slide(b.v * dt): b.v = 0.0
		b.v *= exp(-ArchiveData.DRAG * dt)
	if b.e != null: b.e.position = boat()
	if d.x >= ArchiveData.DOCK and afloat():
		d.done = true
		g.t = 0.0
		if b.e != null: b.e.hp = 0
		b.e = null
		if Grip.pushing(): Grip.let_go()
		Sound.play("drawbridge", boat())
		Run.toast(T(ArchiveData.HOISTED), Color("#e8d9c0"))
		Rules.gain("water", 6)
		Save.save()


# ---------------------------------------------------------------- the windlasses

static func near(p: Vector2) -> String:
	for i in 3: if p.distance_to(windlass(i)) < ArchiveData.NEAR * .8: return "archive:gate:%d" % i
	return ""


static func word(i: int) -> String:
	var d := _d()
	if d.open[i]: return ArchiveData.GATE_CLOSE
	if level_with(i): return ArchiveData.GATE_OPEN
	return ArchiveData.GATE_STOP if d.pour[i] else ArchiveData.GATE_SHUT


static func use(i: int) -> void:
	var d := _d()
	var p := windlass(i)
	if d.open[i]:
		if in_gate(i):
			Run.toast(T(ArchiveData.IN_THE_WAY), Color("#c99a66"))
			return
		d.open[i] = false
		d.pour[i] = false
		Sound.play("creak", p)
	elif level_with(i):
		d.open[i] = true
		d.pour[i] = false
		Sound.play("drawbridge", p)
	else:
		d.pour[i] = not d.pour[i]
		Sound.play("latch", p)
		if d.pour[i] and not Archive.w.said.has("uneven"):
			Archive.w.said.uneven = true
			Run.toast(T(ArchiveData.UNEVEN), Color("#bfe4ff"))
	Save.save()


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Archive.w.get("zone") != get_parent(): return
	_draw_boat()
	for i in 3:
		if Deep.seen(self, windlass(i), 260): _draw_gate(i)
	for i in 3:
		if Deep.seen(self, windlass(i), 160): _draw_windlass(i)
	_draw_great()


## Down in the canal, things are farther, and a little smaller.
static func _down(level: float) -> float: return .88 + .04 * level


func _draw_boat() -> void:
	var under := _under()
	var lv: float = under.map(func(r: Dictionary) -> float: return r.level).max()
	var c := boat()
	if not Deep.seen(self, c, 160): return
	var S := ArchiveData.T
	var k := _down(lv)
	if lv > ArchiveData.FLOATS and under.all(func(r: Dictionary) -> bool: return r.ice <= 0): c += Vector2(0, 1.8 * sin(Run.time * 1.4))
	var L: float = ArchiveData.BOAT[0] * S * k
	var B: float = ArchiveData.BOAT[1] * S * k
	var hull := func(q: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 25:
			var u := lerpf(-1, 1, i / 24.0)
			pts.append(Vector2(u * L * q, -B * q * pow(1 - pow(absf(u), 3.2), .6)))
		for i in 25:
			var u := lerpf(1, -1, i / 24.0)
			pts.append(Vector2(u * L * q, B * q * pow(1 - pow(absf(u), 3.2), .6)))
		return pts
	draw_set_transform(c + Vector2(5, 9))
	draw_colored_polygon(hull.call(1.03), Color(0, 0, 0, .35))
	draw_set_transform(c)
	draw_colored_polygon(hull.call(1.0), Archive.WOOD_D)
	draw_colored_polygon(hull.call(.93), Archive.WOOD.lightened(.12))
	draw_colored_polygon(hull.call(.84), Archive.WOOD_D.lightened(.06))
	for i in range(-2, 3): draw_line(Vector2(-L * .74, i * B * .27), Vector2(L * .74, i * B * .27), Archive.WOOD_D.darkened(.25), 1.5, true)
	for x in [-.62, .62]: draw_line(Vector2(x * L, -B * .72), Vector2(x * L, B * .72), Archive.WOOD, 9)
	# its load: dressed stones, chained together
	var up: float = clampf(Archive.w.great.t / (ArchiveData.HOIST * .5), 0, 1)
	if up <= 0: draw_stones(self, Vector2.ZERO, k)
	draw_circle(Vector2(L * .86, 0), 5, Archive.IRON_D)
	draw_circle(Vector2(-L * .86, 0), 5, Archive.IRON_D)
	draw_set_transform(Vector2.ZERO)


## The boat's load of dressed stones.
static func draw_stones(ci: CanvasItem, p: Vector2, k: float) -> void:
	for i in 6:
		var q := p + Vector2((i % 3 - 1) * 27, (i / 3 - .5) * 27) * k
		var r := Rect2(q - Vector2(12.5, 12.5) * k, Vector2(25, 25) * k)
		ci.draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, .3))
		ci.draw_rect(r, Archive.STONE.darkened(.12 + .16 * Effects.hh(i * 3.1)))
		ci.draw_rect(Rect2(r.position + Vector2(2, 2) * k, r.size - Vector2(7, 7) * k), Archive.STONE.lightened(.04 + .1 * Effects.hh(i * 5.7)))
	for sd in [-1, 1]: ci.draw_line(p + Vector2(-42 * sd, -27) * k, p + Vector2(42 * sd, 27) * k, Archive.IRON_D, 4, true)
	ci.draw_arc(p, 7 * k, 0, TAU, 16, Archive.IRON, 3, true)


## Two leaves that meet in a point against the higher water, as in any canal. While the hatch is up, water spills to the lower side.
func _draw_gate(i: int) -> void:
	var S := ArchiveData.T
	var g: Dictionary = Archive.w.gates[i]
	var d := _d()
	var x := gate_x(i)
	var u := smoothstep(0, 1, g.turn)
	var top: float = ArchiveData.CANAL_BOX[1] * S
	var bottom: float = top + ArchiveData.CANAL_BOX[3] * S
	var a := room(i)
	var b := room(i + 1)
	if d.pour[i] and absf(a.level - b.level) > .02 and u < .1:
		var way: float = 1.0 if a.level > b.level else -1.0
		for q in 14:
			var t := fmod(Run.time * 1.6 + Effects.hh(q * 2.7), 1.0)
			var y := lerpf(top + S * 1.3, bottom - S * .7, Effects.hh(q * 7.3))
			var from := x + S * .45 + way * 10
			draw_line(Vector2(from + way * t * 74, y), Vector2(from + way * (t * 74 + 16), y + 3 * sin(q)), Color(.86, .96, 1, .75 * (1 - t)), 4 - 2 * t, true)
	for sd in [-1, 1]:
		var hinge := Vector2(x, top + 6 if sd < 0 else bottom - 6)
		var long := S * 2.02
		var ang: float = lerpf(SHUT_IN, .03, u) * -sd
		var dir := Vector2.from_angle(ang)
		var tip := hinge + dir * long
		var side := dir.orthogonal()
		draw_line(hinge + Vector2(5, 9), tip + Vector2(5, 9), Color(0, 0, 0, .35), 17)
		draw_line(hinge, tip, Archive.WOOD_D, 17)
		draw_line(hinge + side * 2, tip + side * 2, Archive.WOOD, 10)
		for q in 5: draw_line(hinge + dir * (long * (q + .6) / 5) - side * 8, hinge + dir * (long * (q + .6) / 5) + side * 8, Archive.IRON_D, 3)
		draw_rect(Rect2(hinge - Vector2(13, 13), Vector2(26, 26)), Archive.STONE.darkened(.45))
		draw_rect(Rect2(hinge - Vector2(10, 11), Vector2(20, 20)), Archive.STONE.darkened(.1))
		draw_circle(hinge, 5, Archive.IRON_D)


## The windlass, with a gauge of the water on each side of its gate.
func _draw_windlass(i: int) -> void:
	var p := windlass(i)
	var g: Dictionary = Archive.w.gates[i]
	var d := _d()
	var turn: float = g.wind * 5 + smoothstep(0, 1, g.turn) * PI * 3
	# its chain, along the floor to the gate
	draw_line(p + Vector2(0, 20), Vector2(p.x, ArchiveData.CANAL_BOX[1] * ArchiveData.T), Archive.IRON_D, 5)
	for q in 7: draw_circle(p + Vector2(0, 26 + q * 15 + fmod(turn * 4, 15)), 3.4, Archive.IRON)
	draw_circle(p + Vector2(4, 7), 26, Color(0, 0, 0, .4))
	draw_circle(p, 24, Archive.WOOD_D)
	draw_circle(p, 19, Archive.WOOD)
	draw_arc(p, 13, 0, TAU, 24, Archive.WOOD_D, 2, true)
	for q in 4:
		var dir := Vector2.from_angle(turn + q * PI / 2 + PI / 4)
		draw_line(p + dir * 6, p + dir * 33, Archive.WOOD_D, 7, true)
		draw_line(p + dir * 6, p + dir * 33, Archive.WOOD.lightened(.2), 3, true)
	draw_circle(p, 7, Archive.BRASS if d.open[i] else Archive.BRASS.darkened(.25) if d.pour[i] else Archive.IRON_D.lightened(.15))
	for sd in [0, 1]:
		var r := room(i + sd)
		var b := Rect2(p + Vector2(-64 if sd == 0 else 46, -33), Vector2(18, 66))
		draw_rect(b.grow(4), Archive.IRON_D)
		draw_rect(b, Color("#10191d"))
		var h: float = b.size.y * clampf(r.level / 3.0, 0, 1)
		draw_rect(Rect2(b.position + Vector2(0, b.size.y - h), Vector2(b.size.x, h)), Color("#bfe4f4") if r.ice > 0 else Color("#4fb0d8"))
		for q in 4: draw_line(b.position + Vector2(-4, b.size.y * q / 3.0), b.position + Vector2(7, b.size.y * q / 3.0), Archive.BRASS, 3)


## The great gate at the end of the quay: iron bars that go up into the rock.
func _draw_great() -> void:
	var b := Archive.box(ArchiveData.GREAT_GATE)
	if not Deep.seen(self, b.get_center(), 200): return
	var up: float = smoothstep(ArchiveData.HOIST * .3, ArchiveData.HOIST, Archive.w.great.t)
	for y in [b.position.y - 6, b.end.y + 6]:
		draw_rect(Rect2(b.position.x - 8, y - 14, b.size.x + 16, 28), Archive.STONE.darkened(.45))
		draw_rect(Rect2(b.position.x - 4, y - 11, b.size.x + 8, 20), Archive.STONE.darkened(.12))
	var x := b.get_center().x
	for i in 8:
		var y := b.position.y + (i + .7) * b.size.y / 8.4
		draw_circle(Vector2(x + 3, y + 5), 9, Color(0, 0, 0, .35 * (1 - up)))
		draw_circle(Vector2(x, y), lerpf(9, 5, up), Archive.IRON_D)
		if up < 1: draw_circle(Vector2(x - 2, y - 2), 5, Color(Archive.IRON, 1 - up))
	if up < 1:
		for dx in [-7, 7]: draw_line(Vector2(x + dx, b.position.y), Vector2(x + dx, b.end.y), Color(Archive.IRON_D, 1 - up), 7)
		for dx in [-8, 6]: draw_line(Vector2(x + dx, b.position.y), Vector2(x + dx, b.end.y), Color(Archive.IRON, 1 - up), 2)


## What passes over you: the crane's arm with its chain, and the rope in your hands.
class Over extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Archive.w.get("zone") != get_parent(): return
		var S := ArchiveData.T
		var foot := Archive.at(ArchiveData.CRANE)
		if Deep.seen(self, foot, 320):
			var tip := Vector2((ArchiveData.DOCK + .1) * S, ArchiveLocks.boat().y)
			var t: float = Archive.w.great.t
			var up := clampf(t / (ArchiveData.HOIST * .5), 0, 1)
			var gate := Archive.box(ArchiveData.GREAT_GATE).get_center()
			for q in [[Vector2(6, 12), Color(0, 0, 0, .3), 15.0], [Vector2.ZERO, Archive.WOOD_D, 15.0], [Vector2(-1, -2), Archive.WOOD, 8.0]]:
				draw_line(foot + q[0], tip + q[0], q[1], q[2])
			# the chain runs back over the arm to the gate
			for pair in [[tip, foot], [foot, gate]]:
				var n := int(pair[0].distance_to(pair[1]) / 11)
				for k in n: draw_circle(pair[0].move_toward(pair[1], k * 11 + fmod(maxf(t, 0) * 40, 11)), 3, Archive.IRON if k % 2 else Archive.IRON_D)
			draw_circle(foot, 19, Archive.WOOD_D)
			draw_circle(foot, 14, Archive.WOOD.lightened(.1))
			draw_circle(tip, 8, Archive.IRON_D)
			if t >= 0: ArchiveLocks.draw_stones(self, tip + Vector2(0, 4), 1 + .16 * smoothstep(0, 1, up))
			draw_arc(tip, 11, .4, PI + .9, 14, Archive.IRON, 4, true)
		if Grip.pushing() and Grip.held.thing.get("say", "") == ArchiveData.TOW_SAY:
			var a := Run.P.position + Vector2(0, 10)
			var z := ArchiveLocks.boat() + Vector2(ArchiveData.BOAT[0] * S * .75 * (1 if Run.P.position.x > ArchiveLocks.boat().x - 20 else -1), 0)
			var rope := PackedVector2Array()
			for k in 13:
				var u := k / 12.0
				rope.append(a.lerp(z, u) + Vector2(0, 16 * sin(PI * u)))
			draw_polyline(rope, Color("#4a3c26"), 5, true)
			draw_polyline(rope, Color("#c2a878"), 2.5, true)

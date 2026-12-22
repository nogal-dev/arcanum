class_name ArchiveShelves
extends Node2D
## The Archive's deep room (v0.93): bookcases on their backs that float when the water is high, and are then pushed by hand,
## sideways too, or by waves; when it goes they settle where they are, a level over the floor, to be walked on. The stone
## in the floor of the landing takes them back to where they were. Places, numbers and words are in ArchiveData.
## In Archive.w.shelves: {p (centre), home, size, u (0 settled, 1 afloat), v, body, e, t (going back: seconds), on}.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func room() -> Dictionary: return Archive.w.rooms.shelves
static func _all() -> Array: return Archive.w.get("shelves", [])
static func rect(q: Dictionary) -> Rect2: return Rect2(q.p - q.size / 2, q.size)
static func afloat(q: Dictionary) -> bool: return room().level - 1 > ArchiveData.SHELF_FLOATS and room().ice <= 0 and q.t < 0


static func build(zone: Zone) -> void:
	var w := Archive.w
	var kept: Array = Archive._d().get("shelves", [])
	w.shelves = []
	w.roll = -9.0
	w.stone = 9.0
	for i in ArchiveData.SHELVES.size():
		var s: Dictionary = ArchiveData.SHELVES[i]
		var size := Archive.at(s.size)
		var q := {"home": Archive.at(s.at), "size": size, "p": Archive.at(kept[i]) if kept.size() > i else Archive.at(s.at), "v": Vector2.ZERO, "u": 0.0, "e": null, "last": -9.0, "t": -1.0, "on": false}
		q.on = afloat(q)
		q.u = 1.0 if q.on else 0.0
		q.body = _body(zone, q.p, size, q.on)
		w.shelves.append(q)
	var view := ArchiveShelves.new()
	view.name = "ArchiveShelves"
	view.z_index = -8
	zone.add_child(view)


static func _body(zone: Zone, p: Vector2, size: Vector2, up: bool) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK if up else 0
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	cs.shape = sh
	b.add_child(cs)
	b.position = p
	zone.add_child(b)
	return b


static func lay(world: GameWorld) -> void:
	for i in _all().size():
		var q: Dictionary = _all()[i]
		q.e = Spire._stand_in(world, q.p, 1.0, "ark-shelf%d" % i)
		Grip.things.append({"r": 48.0, "at": func() -> Vector2: return q.p, "aside": true,
			"sides": Grip.four_sides,
			"half": func(way: Vector2) -> float: return absf(way.dot(q.size)) / 2,
			"long": func(way: Vector2) -> float: return absf(way.orthogonal().dot(q.size)) / 2 - 16,
			# (from the water, not from the landing over it)
			"from": func(p: Vector2) -> bool: return room().box.has_point(p) and Heights._lv(Run.zone, Heights._cell(Run.zone, p)) == 1,
			"shift": func(way: Vector2, by: float) -> bool: return _move(q, way * by, Run.P),
			"speed": func() -> float: return ArchiveData.SHELF_PUSH,
			"free": func() -> bool: return afloat(q)})


# ---------------------------------------------------------------- where they can go

## The settled shelf (or one caught in the ice) under a point: you stand on its back.
static func under(p: Vector2) -> bool:
	for q in _all(): if not q.on and q.t < 0 and rect(q).has_point(p): return true
	return false


## Can a shelf lie here? On the room's floor, clear of the stairs, the bookcases and the others.
static func _clear(q: Dictionary, p: Vector2) -> bool:
	var r := Rect2(p - q.size / 2, q.size).grow(-1)
	if not room().box.encloses(r): return false
	var a := Heights._cell(Run.zone, r.position)
	var b := Heights._cell(Run.zone, r.end)
	for y in range(a.y, b.y + 1):
		for x in range(a.x, b.x + 1):
			if Heights._lv(Run.zone, Vector2i(x, y)) != 1 or Heights._ramps(Run.zone).has(Vector2i(x, y)): return false
	for c in Run.zone.map.get("dry", []):
		if Rect2(c[0] * ArchiveData.T, c[1] * ArchiveData.T, (c[2] - c[0]) * ArchiveData.T, (c[3] - c[1]) * ArchiveData.T).intersects(r): return false
	for o in _all(): if not is_same(o, q) and rect(o).grow(-1).intersects(r): return false
	return true


## The nearest place square with the floor.
static func _square(q: Dictionary) -> Vector2:
	var c: Vector2 = q.p - q.size / 2
	return Vector2(roundf(c.x / ArchiveData.T), roundf(c.y / ArchiveData.T)) * ArchiveData.T + q.size / 2


## Moves one, and whoever stands before it; false if something holds it.
static func _move(q: Dictionary, by: Vector2, hands: Player) -> bool:
	if hands != null: q.v = Vector2.ZERO
	if not afloat(q) or not _clear(q, q.p + by): return false
	var r := Rect2(q.p + by - q.size / 2, q.size)
	for e: Body in [Run.P] + Run.E:
		if e == hands or (e is Enemy and e.trouble != "") or not r.grow(e.r * .8).has_point(e.position): continue
		var to: Vector2 = e.position + by.normalized() * (by.length() + 1)
		if Run.zone.bad_step(to, e.r * .7) or Heights._lv(Run.zone, Heights._cell(Run.zone, to)) != 1: return false
		e.position = to
	_put(q, q.p + by)
	return true


static func _put(q: Dictionary, p: Vector2) -> void:
	q.p = p
	q.body.position = p
	if q.e != null: q.e.position = p


## A wave, a jet or a gust sends one along.
static func hit(i: int, el: String, form: String) -> void:
	if i >= _all().size() or el not in ArchiveData.SHOVES: return
	var q: Dictionary = _all()[i]
	if not afloat(q): return
	var held: bool = form in SpireData.HELD_FORMS
	if not held and Run.time - q.last < SpireData.BLOW_GAP: return
	q.last = Run.time
	# (from the side you are at, whatever its shape)
	var d: Vector2 = (q.p - Run.P.position) / (q.size / 2)
	var way := Vector2(signf(d.x), 0) if absf(d.x) > absf(d.y) else Vector2(0, signf(d.y))
	if el == "wind" and form == "lance": way = -way
	q.v = way * ArchiveData.SHOVE * (.7 if held else SpireData.IMPULSE.get(form, .6))


# ---------------------------------------------------------------- each frame

static func update(P: Player, dt: float) -> void:
	Archive.w.stone += dt
	for q in _all():
		if q.t >= 0:
			_go_back(q, dt)
			continue
		var up := afloat(q)
		if up != q.on: _change(q, up, P)
		q.u = move_toward(q.u, 1.0 if up else 0.0, dt * 2.5)
		if up and q.v.length() > 6:
			if not _move(q, q.v * dt, null): q.v = Vector2.ZERO
			q.v *= exp(-ArchiveData.SHELF_DRAG * dt)
		elif not (Grip.pushing() and up and Grip.held.thing.at.call() == q.p):
			# left alone, it comes square with the floor
			q.v = Vector2.ZERO
			var to := _square(q)
			if q.p != to:
				_put(q, q.p.move_toward(to, 130 * dt))
				if q.p == to:
					_keep()
					Heights._flow_from = Vector2i(-1, -1)
	# against a floating one, from above
	if P.move.length() > .5 and Run.time - Archive.w.roll > 6 and Heights.level(Run.zone, P.position) == ArchiveData.SHELF_TOP and not Grip.busy():
		var ahead := P.position + P.move.normalized() * (P.r + 14)
		for q in _all():
			if q.on and rect(q).has_point(ahead):
				Archive.w.roll = Run.time
				Run.toast(T(ArchiveData.ROLLS), Color("#c99a66"))


## It floats off, or settles.
static func _change(q: Dictionary, up: bool, P: Player) -> void:
	q.on = up
	q.v = Vector2.ZERO
	if not up:
		_put(q, _square(q))
		_keep()
		if P.position.distance_to(q.p) < 700:
			Sound.play("hit_earth", q.p)
			Run.toast(T(ArchiveData.SETTLED), Color("#cfe0e8"))
	else: _off(q, P)
	q.body.collision_layer = Zone.L_WALK if up else 0
	Heights._flow_from = Vector2i(-1, -1)


## Whoever stood on it is put down beside it.
static func _off(q: Dictionary, P: Player) -> void:
	for e: Body in [P] + Run.E:
		if e is Enemy and e.trouble != "": continue
		if not rect(q).grow(e.r).has_point(e.position): continue
		var best := Vector2.ZERO
		var bd := 1e9
		var r := rect(q).grow(e.r + 5)
		for k in 24:
			for s in [Vector2(lerpf(r.position.x, r.end.x, k / 23.0), r.position.y), Vector2(lerpf(r.position.x, r.end.x, k / 23.0), r.end.y),
					Vector2(r.position.x, lerpf(r.position.y, r.end.y, k / 23.0)), Vector2(r.end.x, lerpf(r.position.y, r.end.y, k / 23.0))]:
				var d: float = s.distance_to(e.position)
				if d < bd and not Run.zone.bad_step(s, e.r) and not _all().any(func(o: Dictionary) -> bool: return rect(o).grow(e.r).has_point(s)):
					bd = d
					best = s
		if bd > 1e8: continue
		e.position = best
		if e == P:
			Run.ring(P.x, P.y, 50, Color("#9fd0ff"), .4)
			Sound.play("hit_water", P.position)
			Run.toast(T(ArchiveData.ROLLS), Color("#c99a66"))


static func _keep() -> void:
	Archive._d().shelves = _all().map(func(q: Dictionary) -> Array:
		var p := _square(q) / ArchiveData.T
		return [p.x, p.y])
	Save.save()


# ---------------------------------------------------------------- the stone that takes them back

static func near(p: Vector2) -> String:
	return "archive:reset" if p.distance_to(Archive.at(ArchiveData.BUTTON)) < 44 else ""


static func reset() -> void:
	if _all().any(func(q: Dictionary) -> bool: return q.t >= 0): return
	if Grip.busy(): Grip.let_go()
	Archive.w.stone = 0.0
	Sound.play("latch", Run.P.position)
	Sound.play("drawbridge", room().box.get_center())
	for q in _all():
		q.t = 0.0
		q.v = Vector2.ZERO
		q.body.collision_layer = 0
	Run.toast(T(ArchiveData.RESET_DONE), Color("#e8d9c0"))


## Down into the floor, and up again where it started.
static func _go_back(q: Dictionary, dt: float) -> void:
	var was: float = q.t
	q.t += dt
	if was < ArchiveData.RETURN / 2 and q.t >= ArchiveData.RETURN / 2: _put(q, q.home)
	if q.t < ArchiveData.RETURN: return
	q.t = -1.0
	q.on = afloat(q)
	_off(q, Run.P)
	q.body.collision_layer = Zone.L_WALK if q.on else 0
	Heights._flow_from = Vector2i(-1, -1)
	_keep()


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Archive.w.get("zone") != get_parent(): return
	_draw_stone()
	for q in _all(): if Deep.seen(self, q.p, 140): _draw_shelf(q)


## A bookcase on its back, the spines up. On the bottom you see its side; afloat, it rides the water.
func _draw_shelf(q: Dictionary) -> void:
	var gone: float = 0.0 if q.t < 0 else sin(PI * clampf(q.t / ArchiveData.RETURN, 0, 1))
	var k: float = lerpf(1.0, 1.03, q.u) * (1 - .25 * gone)
	var bob := Vector2(0, 1.8 * sin(Run.time * 1.5 + q.home.x)) if q.u > .5 and room().ice <= 0 else Vector2.ZERO
	var s: Vector2 = q.size * k
	var c: Vector2 = q.p + bob
	var r := Rect2(c - s / 2, s).grow(-2)
	var see := 1 - gone
	draw_rect(Rect2(r.position + Vector2(5, 7), r.size + Vector2(0, 8 * (1 - q.u))), Color(0, 0, 0, .38 * see))
	if q.u < 1: draw_rect(Rect2(r.position + Vector2(0, r.size.y), Vector2(r.size.x, 13 * (1 - q.u))), Color(Archive.WOOD_D.darkened(.35), see))
	else: draw_rect(r.grow(3 + 1.5 * sin(Run.time * 1.5 + q.home.x)), Color(.72, .9, .95, .22), false, 2)
	draw_rect(r, Color(Archive.WOOD_D, see))
	draw_rect(r.grow(-3), Color(Archive.WOOD, see), false, 4)
	var wide: bool = q.size.x > q.size.y
	var rows := 2
	for i in rows:
		var row := r.grow(-9)
		if wide:
			row.size.y = row.size.y / rows - 3
			row.position.y += i * (row.size.y + 6)
		else:
			row.size.x = row.size.x / rows - 3
			row.position.x += i * (row.size.x + 6)
		draw_rect(row, Color(Color("#1e1610"), see))
		var x := 2.0
		var n := 0
		var full: float = row.size.x if wide else row.size.y
		while x < full - 8:
			var h: float = Effects.hh(q.home.x + n * 3.7 + i * 19)
			var t := 6 + 9 * h
			if Effects.hh(n * 1.9 + q.home.y + i) > .14:
				var deep: float = (row.size.y if wide else row.size.x) * (.7 + .25 * Effects.hh(n * 5.1 + i))
				var b := Rect2(row.position + (Vector2(x, 2) if wide else Vector2(2, x)), Vector2(minf(t, full - x - 2), deep) if wide else Vector2(deep, minf(t, full - x - 2)))
				draw_rect(b, Color([Color("#7a4038"), Color("#3f5f70"), Color("#80683c"), Color("#4a6646"), Color("#5e4668"), Color("#8c7e64")][int(h * 5.99)].darkened(.12 * (1 - q.u)), see))
			x += t + 1.5
			n += 1


## The stone in the floor of the landing, with the shelves' places cut into it.
func _draw_stone() -> void:
	var p := Archive.at(ArchiveData.BUTTON)
	if not Deep.seen(self, p, 60): return
	var down: float = 1 - smoothstep(.25, 1.0, absf(Archive.w.stone - .3)) if Archive.w.stone < 1.3 else 0.0
	draw_circle(p, 33, Color(0, 0, 0, .45))
	draw_circle(p, 29, Archive.STONE.darkened(.38))
	draw_circle(p + Vector2(0, 3 * down), 25, Archive.STONE.darkened(.05 + .2 * down))
	var c := p + Vector2(0, 3 * down)
	var ink := Archive.STONE.darkened(.55)
	for b in [Rect2(-13, -10, 14, 7), Rect2(5, -11, 7, 14), Rect2(-11, 2, 14, 7)]: draw_rect(Rect2(c + b.position, b.size), ink, false, 2.5)
	draw_arc(c, 19, 0, TAU, 32, ink, 1.5, true)

class_name AdventurerArt
## What Adventurers draws: the chain on the stairs, the pit's gates and what the ground before them says, the stake with its red rag, Wenzel, and the
## parcel on your back. Stand-ins, by code.

const D := preload("res://data/adventurer_data.gd")
const T := 48.0
const INK := Color("#15131a")


static func draw(v: Node2D) -> void:
	var w := Adventurers.w
	if w.zone.id == D.HALL:
		_chain(v)
		_table(v)
	if w.has("gates"): _pit(v)
	for id in Adventurers._d().mine:
		if not Adventurers.active(id) or Adventurers.where(id).get("zone", "") != w.zone.id: continue
		if Adventurers.job(id).kind == "clear": _rag(v, Adventurers.sq(Adventurers.job(id).rag))
		elif id == "wenzel": _wenzel(v, Adventurers.sq(Adventurers.job(id).at))
		elif id == "roswitha": _salt(v, Adventurers.w.people[id].position + Vector2(38, 6))


## Your group's table: its name burnt into the board, a stool that is yours, and one more.
static func _table(v: Node2D) -> void:
	var g := Adventurers.group()
	if g.is_empty(): return
	var c := Adventurers.sq(D.TABLE) + Vector2(0, -42)
	v.draw_rect(Rect2(c + Vector2(-66, -13), Vector2(132, 26)), INK)
	v.draw_rect(Rect2(c + Vector2(-64, -11), Vector2(128, 22)), Color("#8a5a34"))
	v.draw_line(c + Vector2(-60, -7), c + Vector2(60, -7), Color("#a8744a"), 2, true)
	var fs := 15
	while fs > 8 and Look.BODY_BOLD.get_string_size(g.name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 118: fs -= 1
	v.draw_string(Look.BODY_BOLD, c + Vector2(-60, fs * .36), g.name, HORIZONTAL_ALIGNMENT_CENTER, 120, fs, Color("#2a1608"))
	for p in [Vector2(-88, 0), Vector2(90, 34)]:
		Shade.disc(v, c + p + Vector2(3, 4), 13)
		v.draw_circle(c + p, 13, INK, true, -1, true)
		v.draw_circle(c + p, 11, Color("#8d6240"), true, -1, true)
		v.draw_circle(c + p, 6, Color("#a3764e"), true, -1, true)


static func _chain(v: Node2D) -> void:
	var a := Vector2(3.15, 8.4) * T
	var b := Vector2(5.05, 8.4) * T
	for p in [a, b]:
		v.draw_circle(p, 7, INK)
		v.draw_circle(p, 5, Color("#8a8078"))
	for i in 15:
		var k := (i + .5) / 15.0
		var p := a.lerp(b, k) + Vector2(0, sin(k * PI) * 9)
		var h := Vector2(4.6, 2.6) if i % 2 == 0 else Vector2(4.0, 1.4)
		v.draw_rect(Rect2(p - h - Vector2(1.4, 1.4), h * 2 + Vector2(2.8, 2.8)), INK)
		v.draw_rect(Rect2(p - h, h * 2), Color("#9a928a") if i % 2 == 0 else Color("#6c6660"))


# ---------------------------------------------------------------- the pit

static func _pit(v: Node2D) -> void:
	_soot(v, Adventurers.gate_at(0))
	_gouges(v, Adventurers.gate_at(1))
	_wet(v, Adventurers.gate_at(2))
	for i in 3:
		var q: Array = D.GATES[i]
		var g: Dictionary = Adventurers.w.gates[i]
		var up: float = g.up
		var x0: float = (q[0] - q[1]) * T
		var x1: float = (q[0] + q[1]) * T
		# (you don't see into a cell until it opens)
		if up < 1: v.draw_rect(Rect2(x0 - 8, (D.WALL - D.CELL) * T - 8, x1 - x0 + 16, D.CELL * T + 6), Color(.03, .025, .04, 1 - up))
		var y := D.WALL * T + 2 - up * 5
		var tone := Color(1, 1, 1, 1 - up * .75)
		var n := roundi((x1 - x0) / 17.0)
		v.draw_rect(Rect2(x0 - 2, y + 8, x1 - x0 + 4, 9), Color(0, 0, 0, .35 * (1 - up)))
		for k in n + 1:
			var x := lerpf(x0 + 5, x1 - 5, k / float(n))
			var bent := (sin(k * 2.3) * 5 + 4) if i == D.TOO_MUCH and k in [4, 5, 6, 7] else 0.0      # (pushed out from inside)
			var c := Color("#b8b2ac") if i == D.TOO_MUCH and k in [3, 8] else Color("#6a666c")            # (and two of them new)
			v.draw_circle(Vector2(x, y + 5 + bent), 6.6, INK * tone)
			v.draw_circle(Vector2(x, y + 5 + bent), 4.6, c * tone)
			v.draw_circle(Vector2(x - 1.3, y + 3.6 + bent), 1.7, Color(1, 1, 1, .45) * tone)
		v.draw_rect(Rect2(x0 - 3, y - 4, x1 - x0 + 6, 6), INK * tone)
		v.draw_rect(Rect2(x0 - 1, y - 3, x1 - x0 + 2, 3.4), Color("#7d787c") * tone)


## Two bellies dragged out from under the gate, with their feet to each side, and what they spat.
static func _soot(v: Node2D, c: Vector2) -> void:
	for q in [[Vector2(-34, 60), 34.0], [Vector2(28, 78), 26.0], [Vector2(-6, 120), 18.0], [Vector2(52, 38), 15.0]]:
		for k in 5: v.draw_circle(c + q[0], q[1] * (1 - k * .16), Color(.07, .05, .05, .16))
		for i in 9:
			var a: float = i * .7 + q[1]
			v.draw_line(c + q[0] + Vector2.from_angle(a) * q[1] * .7, c + q[0] + Vector2.from_angle(a) * q[1] * (1.2 + .3 * sin(i * 3.0)), Color(.07, .05, .05, .3), 3)
	for s in [-1, 1]:
		var was := c + Vector2(s * 26, 10)
		for i in range(1, 22):
			var p := c + Vector2(s * (26 + i * 1.6) + sin(i * .55 + s) * 9, 10 + i * 8.4)
			v.draw_line(was, p, Color(.30, .22, .15, .42 * (1 - i / 24.0)), 9)
			if i % 3 == 0:
				var n := (p - was).orthogonal().normalized()
				for e in [-1, 1]: for t in 3: v.draw_circle(p + n * e * (15 + t * 2.0) + (p - was).normalized() * (t * 4 - 4), 1.9, Color(.16, .11, .09, .6 * (1 - i / 26.0)))
			was = p


## Flags broken where it put its feet, and four fingers dragged along the ground.
static func _gouges(v: Node2D, c: Vector2) -> void:
	for f in [Vector2(-40, 34), Vector2(34, 74), Vector2(-28, 128), Vector2(44, 176)]:
		var o: Vector2 = c + f
		_blob(v, o, 27, Color(.12, .09, .08, .32))
		_blob(v, o + Vector2(2, 3), 21, Color(.10, .07, .07, .42))
		for i in 7:
			var a: float = i * TAU / 7 + f.x
			var was := o + Vector2.from_angle(a) * 16
			for k in range(1, 4):
				var p := o + Vector2.from_angle(a + sin(i * 4.0 + k) * .28) * (16 + k * 11)
				v.draw_line(was, p, Color(.08, .06, .06, .75 - k * .15), 3.4 - k * .7, true)
				was = p
	for i in 4:
		var x := c.x - 92 + i * 15
		var pts := PackedVector2Array()
		for k in 9: pts.append(Vector2(x + k * k * .5, c.y + 26 + k * 15 + i * 5))
		v.draw_polyline(pts, Color(.98, .92, .80, .28), 8, true)
		v.draw_polyline(pts, Color(.10, .07, .07, .75), 5, true)


## Wet, and round: whatever goes there has no feet.
static func _wet(v: Node2D, c: Vector2) -> void:
	for q in [[Vector2(-20, 24), 24.0], [Vector2(20, 48), 19.0], [Vector2(-28, 76), 17.0], [Vector2(12, 104), 14.0], [Vector2(-10, 138), 11.0], [Vector2(40, 132), 9.0], [Vector2(26, 160), 7.0]]:
		_blob(v, c + q[0], q[1] + 3, Color(.14, .16, .20, .30))
		_blob(v, c + q[0], q[1], Color(.34, .50, .62, .52))
		v.draw_arc(c + q[0] - Vector2(q[1], q[1]) * .12, q[1] * .62, 3.5, 4.7, 8, Color(.85, .95, 1, .55 + .2 * sin(Run.time * 1.7 + q[1])), 2.4, true)


static func _blob(v: Node2D, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 22:
		var a := TAU * i / 22
		pts.append(c + Vector2.from_angle(a) * r * (1 + .10 * sin(a * 3 + c.x) + .06 * sin(a * 5 + c.y)))
	v.draw_colored_polygon(pts, col)


# ---------------------------------------------------------------- outside

## The guild drives a stake where the trouble is, with a red rag; whoever sorts it out brings the rag back.
static func _rag(v: Node2D, p: Vector2) -> void:
	v.draw_line(p + Vector2(3, 4), p + Vector2(34, 26), Color(0, 0, 0, .28), 7, true)
	v.draw_circle(p, 9, Color(.16, .11, .08, .45))
	var wind := sin(Run.time * 2.6) * 5
	var pts := PackedVector2Array([p + Vector2(2, -4), p + Vector2(24, -9 + wind * .5), p + Vector2(44, -3 + wind), p + Vector2(38, 4 + wind), p + Vector2(46, 11 + wind), p + Vector2(22, 8 + wind * .5), p + Vector2(2, 5)])
	var rim := pts.duplicate()
	rim.append(pts[0])
	v.draw_colored_polygon(pts, Color("#b8322c"))
	v.draw_polyline(rim, INK, 2.6, true)
	v.draw_line(p + Vector2(6, 0), p + Vector2(34, 1 + wind * .8), Color("#e0665a", .7), 2.4, true)
	v.draw_circle(p, 7.6, INK)
	v.draw_circle(p, 5.4, Color("#a87a48"))
	v.draw_circle(p, 2.8, Color("#d8ab6c"))


static func _wenzel(v: Node2D, at: Vector2) -> void:
	v.draw_set_transform(at, 0, Vector2.ONE * .78)
	var p := Vector2.ZERO
	_blob(v, p + Vector2(4, 6), 40, Color(0, 0, 0, .22))
	_blob(v, p + Vector2(0, -26), 30, INK)
	_blob(v, p + Vector2(0, -26), 27, Color("#8d8a88"))
	_blob(v, p + Vector2(-6, -31), 17, Color("#a8a5a2"))
	for q in [[Vector2(-9, 18), Vector2(-14, 40)], [Vector2(8, 18), Vector2(17, 38)]]:      # his legs, straight out
		v.draw_line(p + q[0], p + q[1], INK, 13, true)
		v.draw_line(p + q[0], p + q[1], Color("#5a5148"), 9, true)
		v.draw_circle(p + q[1], 7, INK)
		v.draw_circle(p + q[1], 5, Color("#3a2c22"))
	v.draw_circle(p + Vector2(0, 5), 20, INK)
	v.draw_circle(p + Vector2(0, 5), 17.4, Color("#66758a"))
	v.draw_circle(p + Vector2(1, -3), 11.4, INK)
	v.draw_circle(p + Vector2(1, -3), 9.2, Color("#5b4632"))
	v.draw_arc(p + Vector2(0, 6), 15, .2, PI - .2, 14, Color("#c8a868"), 4, true)      # the rope, and where it ends
	var rope := PackedVector2Array([p + Vector2(14, 10), p + Vector2(30, 18), p + Vector2(38, 34), p + Vector2(54, 38), p + Vector2(62, 30)])
	v.draw_polyline(rope, INK, 7, true)
	v.draw_polyline(rope, Color("#c8a868"), 4, true)
	v.draw_line(p + Vector2(59, 25), p + Vector2(66, 33), Color("#f4e8c8"), 3.4, true)
	for q in [[Vector2(-14, 12), 11.0], [Vector2(9, -7), 8.0], [Vector2(-3, 30), 9.0], [Vector2(-20, -30), 14.0], [Vector2(20, 26), 7.0]]: _blob(v, p + q[0], q[1], Color(.95, .97, 1, .9))
	v.draw_circle(p + Vector2(7, 12), 4.6, INK)
	v.draw_circle(p + Vector2(7, 12), 3.2, Color("#d8b45a"))
	v.draw_set_transform(Vector2.ZERO)


static func _salt(v: Node2D, p: Vector2) -> void:
	_blob(v, p + Vector2(5, 6), 19, Color(0, 0, 0, .28))
	v.draw_circle(p, 18, INK)
	v.draw_circle(p, 15.6, Color("#a07a48"))
	v.draw_arc(p, 13.6, 0, TAU, 24, Color("#6e5030"), 2, true)
	_blob(v, p, 12.6, Color("#ece4e2"))
	_blob(v, p - Vector2(3, 3), 7, Color("#ffffff"))


# ---------------------------------------------------------------- on you

static func parcel(v: Node2D) -> void:
	if not Adventurers.on() or Run.P == null or Run.P.hp <= 0: return
	var id := Adventurers.parcel()
	if id == "" or not Adventurers.loaded(): return
	var P := Run.P
	var a := (P.aim - P.position).angle()
	var sc: float = Player.SIZE.get(Save.d.get("race", "human"), 1.0)
	v.draw_set_transform(P.position - Vector2.from_angle(a) * 12 * sc, a + PI / 2, Vector2.ONE * sc)
	if HuntData.LOADS.has(id): HuntArt.load_(v, id)
	elif id == "hive":
		for q in [[13.0, INK], [11.4, Color("#c99a4e")], [8.4, Color("#a87a38")], [7.0, Color("#d8ac5e")], [3.6, Color("#a87a38")], [2.4, Color("#e6c07a")]]: v.draw_circle(Vector2(0, 3), q[0], q[1])
		var angry: float = Adventurers.w.buzz + (1.0 if Adventurers.w.sting > 0 else 0.0)
		for i in int(2 + angry * 12):
			var t := Run.time * (2 + angry * 3) + i * 2.4
			var p := Vector2(cos(t + i), sin(t * 1.3 + i * 1.7)) * (13 + angry * 12 + 4 * sin(t * 2.1))
			v.draw_circle(p, 2.3, INK)
			v.draw_circle(p, 1.4, Color("#ffcf4a"))
	else:
		v.draw_rect(Rect2(-13, -6, 26, 19), INK)
		v.draw_rect(Rect2(-11, -4, 22, 15), Color("#a9824e"))
		var n := int(Adventurers.mine(id).n)
		for i in 6:
			var p := Vector2((i % 3 - 1) * 7.0, (i / 3) * 7.0)
			if i >= n: v.draw_circle(p, 2.6, Color("#6a4c2a"))
			else:
				v.draw_circle(p, 3.2, INK)
				v.draw_circle(p, 2.4, Color("#f0e6d0") if id == "eggs" else Color("#a8dcd8"))
	v.draw_set_transform(Vector2.ZERO)


static func words(ci: CanvasItem) -> void:
	if not Adventurers.on() or Run.quiet: return
	if Hunts.can_blow(): return Look.wtext(ci, Look.BODY, 14, Adventurers.T(HuntWords.P.blow).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))
	if not Run.talk_to.begins_with("adv:"): return
	var k := Run.talk_to.get_slice(":", 1).get_slice("-", 0)
	if EscortWords.P.has(k): return
	Look.wtext(ci, Look.BODY, 14, Adventurers.T(SeekWords.P[k] if SeekWords.P.has(k) else HuntWords.P[k] if HuntWords.P.has(k) else DeafWords.P[k] if DeafWords.P.has(k) else AdventurerWords.P[k]).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

class_name HermitArt
extends SinkingArt
## How "What grows down there" looks (v0.130; what happens is in Hermit): the hull and the prow (the Cartographer's sloop, parted in
## two by tools/carto/marsh.py), the hermit crab and the small ones, the cave's water and its glows, the hill's breath. The crabs are
## stand-ins, drawn here.

const S := .75                         # those pictures have 64 pixels a square
const RED := Color("#c9603a")
const PALE := Color("#e8a878")
const INK := Color("#2a1512")


static func lay(zone: Zone) -> void:
	var v := HermitArt.new()
	v.name = "Hermit"
	v.z_index = -1
	zone.add_child(v)


func _ready() -> void:
	_high = _layer(3, _draw_high)
	_words = _layer(8, _draw_prompts)
	_words.visibility_layer = GameWorld.LABELS
	if not Hermit.w.has("in"): return
	var water := ColorRect.new()
	water.size = get_parent().size
	water.z_index = -1
	water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/cave_water.gdshader")
	m.set_shader_parameter("floor_", load("res://assets/deep/seacave-floor.png"))
	m.set_shader_parameter("squares", Vector2(HermitData.CAVE_SIZE[0], HermitData.CAVE_SIZE[1]))
	m.set_shader_parameter("pools", PackedVector3Array(HermitData.POOLS.map(func(q): return Vector3(q[0], q[1], q[2]))))
	m.set_shader_parameter("hole", Vector3(HermitData.HOLE[0], HermitData.HOLE[1], 3.2))
	m.set_shader_parameter("slope", Vector2(HermitData.SLOPE[0], HermitData.SLOPE[1]))
	water.material = m
	add_child(water)
	Hermit.w.pane = m


func _here() -> bool: return get_parent() == Run.zone and Hermit.on() and Run.P != null


func _process(_dt: float) -> void:
	if not _here(): return
	if Hermit.w.has("pane"): Hermit.w.pane.set_shader_parameter("level", Hermit.level())
	for n in [self, _high, _words]: n.queue_redraw()


## A picture laid by its middle, turned, with its shadow.
static func _lay(ci: CanvasItem, path: String, p: Vector2, a: float, tone := Color.WHITE, off := Vector2.ZERO, k := S) -> void:
	var t := _pic(path)
	var box := Rect2(-t.get_size() * k / 2 + off, t.get_size() * k)
	if tone.a >= .99:
		ci.draw_set_transform(p + Vector2(9, 12), a)
		ci.draw_texture_rect(t, box, false, Color(0, 0, 0, .3))
	ci.draw_set_transform(p, a)
	ci.draw_texture_rect(t, box, false, tone)
	ci.draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if not _here(): return
	var w := Hermit.w
	if w.has("in"):
		for q in HermitData.GLOWS:      # things in the pools and on the rock that give a little light
			var at := Hermit.sq(q)
			for i in 5:
				var p := at + Vector2.from_angle(i * 2.4 + q[0]) * (6 + i * 5)
				draw_circle(p, 7, Color(.35, .95, .85, .10 + .05 * sin(w.t * 1.3 + i)), true, -1, true)
				draw_circle(p, 2.6, Color(.7, 1, .92, .8), true, -1, true)
		for k in w.little: _little(k)
		if w.him.is_empty() and Hermit.end() == "dead": body(self, w.lies, w.get("face", .6), {"dead": true, "worn": Hermit.worn()})
		return
	if Hermit.worn() == "house":
		var b: Array = HermitData.NOHOME
		draw_texture_rect(_pic("marsh/nohome.webp"), Rect2(b[0] * T, b[1] * T, b[2] * T, b[3] * T), false)
	if Hermit.end() == "moved": _lay(self, "marsh/prow.webp", Hermit.sq(HermitData.PROW), 2.2)
	if not w.hull.is_empty() and not w.tow and w.scene.is_empty() and _seen(w.hull.p, 1700): _hull(self, w.hull.p, w.hull.ang)
	if w.has("passes"):
		var u: float = w.passes
		var p := Hermit.sq([119.0, 194.0]).lerp(Hermit.sq([116.6, 160.0]), u)
		_hull(self, p, -.065, true, clampf(minf(u, 1 - u) * 8, 0, 1))


func _hull(ci: CanvasItem, p: Vector2, a: float, lived := false, k := 1.0) -> void:
	if lived: _legs(ci, p, a, 74, 118, Hermit.w.t * 5, Color(1, 1, 1, k))
	_lay(ci, "marsh/hull.webp", p, a, Color(1, 1, 1, k))


# ---------------------------------------------------------------- crabs

## Four to a side, jointed; they step in turn.
static func _legs(ci: CanvasItem, p: Vector2, a: float, wide: float, long: float, step: float, tone := Color.WHITE, folded := false) -> void:
	ci.draw_set_transform(p, a)
	for s: float in [-1.0, 1.0]: for i in 4:
		var go := sin(step + i * PI / 2 + (PI if s > 0 else 0.0)) * long * .10
		var y := (i - 1.5) * long * .26
		var hip := Vector2(s * wide * .5, y * .8)
		var knee := Vector2(s * (wide * .5 + long * (.22 if folded else .46)), y * 1.25 - go)
		var foot := Vector2(s * (wide * .5 + long * (.02 if folded else .74)), y * 1.9 + go + long * .08)
		for z in [[long * .115, INK], [long * .07, RED]]:
			var c: Color = z[1] * tone
			ci.draw_line(hip, knee, c, z[0], true)
			ci.draw_circle(knee, z[0] * .5, c, true, -1, true)
			ci.draw_line(knee, foot, c, z[0] * .7, true)
		ci.draw_line(knee, foot, PALE * tone, long * .018, true)
	ci.draw_set_transform(Vector2.ZERO)


static func _claw(ci: CanvasItem, at: Vector2, a: float, r: float, open: float, tone: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 9:
			var u := i / 8.0
			pts.append(at + Vector2(side * sin(u * PI) * r * .62, -u * r * 1.5).rotated(a + side * open * .5))
		for i in range(7, 0, -1):
			var u := i / 8.0
			pts.append(at + Vector2(side * r * (.05 + .10 * (1 - u)) , -u * r * 1.32).rotated(a + side * open * .5))
		ci.draw_colored_polygon(pts, RED * tone)
		pts.append(pts[0])
		ci.draw_polyline(pts, INK * tone, r * .1, true)
	ci.draw_circle(at, r * .5, INK * tone, true, -1, true)
	ci.draw_circle(at, r * .4, RED.lightened(.08) * tone, true, -1, true)


## The big one, facing a: k = {step, claw: 0..1 open, out: 0..1 how far his body has come out behind, worn, dead, bare}
static func body(ci: CanvasItem, p: Vector2, a: float, k: Dictionary) -> void:
	var dead: bool = k.get("dead", false)
	var tone: Color = k.get("tone", Color(.62, .6, .62) if dead else Color.WHITE)
	var out: float = k.get("out", 0.0)
	var turn := a + PI / 2
	ci.draw_set_transform(p + Vector2(8, 12), turn, Vector2(1, 1.1))
	ci.draw_circle(Vector2.ZERO, 78, Color(0, 0, 0, .26), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	_legs(ci, p + Vector2.from_angle(a + PI) * out * 34, turn, 82, 96, k.get("step", 0.0), tone, dead)
	ci.draw_set_transform(p + Vector2.from_angle(a + PI) * out * 44, turn)
	# the soft part, that he never shows if he can help it
	for i in 4:
		var y := 26.0 + i * 17
		var r := 34.0 - i * 5.5
		ci.draw_circle(Vector2(sin(i * .7) * 7, y), r + 3, INK * tone, true, -1, true)
		ci.draw_circle(Vector2(sin(i * .7) * 7, y), r, PALE.lerp(Color("#f2cfae"), i * .25) * tone, true, -1, true)
		ci.draw_arc(Vector2(sin(i * .7) * 7, y - 3), r * .72, .5, PI - .5, 12, Color(RED * tone, .5), 3, true)
	ci.draw_circle(Vector2.ZERO, 47, INK * tone, true, -1, true)
	ci.draw_circle(Vector2.ZERO, 43, RED * tone, true, -1, true)
	ci.draw_arc(Vector2(0, 4), 30, PI + .4, TAU - .4, 18, Color(PALE * tone, .7), 5, true)
	# eyes on their stalks, out at both sides of what he wears
	for s: float in [-1.0, 1.0]:
		var e := Vector2(s * (66 if not k.get("bare", false) else 26), -34)
		ci.draw_line(Vector2(s * 30, -14), e, INK * tone, 11, true)
		ci.draw_line(Vector2(s * 30, -14), e, RED * tone, 6, true)
		ci.draw_circle(e, 9.5, INK * tone, true, -1, true)
		ci.draw_circle(e, 7, Color("#f6ecd0") * tone, true, -1, true)
		ci.draw_circle(e + Vector2(0, -2), 3.6, INK, true, -1, true)
	var open: float = k.get("claw", .25)
	_claw(ci, Vector2(-86, -30), -.25 + open * .3, 44, open, tone)
	_claw(ci, Vector2(80, -22), .3, 24, open * .8, tone)
	ci.draw_set_transform(Vector2.ZERO)
	if k.get("bare", false): return
	if k.get("worn", "prow") == "house":
		var t := _pic("marsh/roof-keeper.webp")
		var size := t.get_size() * (190.0 / maxf(t.get_width(), t.get_height()))
		ci.draw_set_transform(p, turn + .12)
		ci.draw_texture_rect(t, Rect2(-size / 2 + Vector2(5, -6), size), false, Color(0, 0, 0, .35))
		ci.draw_texture_rect(t, Rect2(-size / 2 + Vector2(0, -18), size), false, tone if dead else Color.WHITE)
		ci.draw_set_transform(Vector2.ZERO)
	else: _lay(ci, "marsh/prow.webp", p, turn, tone.lerp(Color.WHITE, .5) if dead else Color.WHITE, Vector2(0, -30))


static func draw_it(e: Enemy) -> void:
	var h: Dictionary = Hermit.w.him
	var out := 0.0
	if h.mode == "stuck": out = smoothstep(HermitData.STUCK, HermitData.STUCK - .35, h.t) * smoothstep(0, .4, h.t)
	elif h.mode == "aims": out = .25
	var shake := Vector2(sin(Run.time * 47), cos(Run.time * 53)) * (3 if h.mode == "aims" else 0)
	var claw: float = {"snaps": 1.0 - h.t / HermitData.SNAP * .3, "aims": .9, "rushes": .2, "stuck": .5 + .5 * sin(Run.time * 14)}.get(h.mode, .25 + .1 * sin(Run.time * 2))
	body(e, shake, h.face, {"step": h.walk * .09 + (Run.time * 26 if h.mode in ["rushes", "stuck"] else 0.0), "claw": claw, "out": out, "worn": Hermit.worn(), "tone": Color(1.5, 1.4, 1.4) if h.hurt > 0 and out > .1 else Color.WHITE})


func _little(k: Dictionary) -> void:
	var t: float = Hermit.w.t
	if k.hid < .6: _legs(self, k.p, k.a, 14, 21, t * (16 if k.go != Vector2.ZERO else 0) + k.home.x)
	draw_set_transform(k.p, k.a)
	if k.hid < .6:
		_claw(self, Vector2(-9, -11), -.2, 6.5, .4, Color.WHITE)
		_claw(self, Vector2(9, -10), .3, 4.5, .3, Color.WHITE)
	draw_circle(Vector2(0, -3), 9.5, INK, true, -1, true)
	draw_circle(Vector2(0, -3), 7.5, RED, true, -1, true)
	match k.what:
		"lantern":
			draw_circle(Vector2(0, 3), 13, INK, true, -1, true)
			draw_circle(Vector2(0, 3), 11, Color("#6a5a3a"), true, -1, true)
			draw_circle(Vector2(0, 3), 7.5, Color("#ffcf70"), true, -1, true)
			for i in 4: draw_line(Vector2(0, 3), Vector2(0, 3) + Vector2.from_angle(i * PI / 2 + .4) * 11, INK, 2.2, true)
			draw_circle(Vector2(0, 3), 3, Color("#8a7448"), true, -1, true)
		"bucket":
			draw_circle(Vector2(0, 3), 14, INK, true, -1, true)
			draw_circle(Vector2(0, 3), 12, Color("#9a7448"), true, -1, true)
			for i in 5: draw_line(Vector2(-9 + i * 4.5, -5 + absf(i - 2) * 1.6), Vector2(-9 + i * 4.5, 11 - absf(i - 2) * 1.6), Color("#5c4128"), 1.6, true)
			draw_arc(Vector2(0, 3), 10.5, 0, TAU, 28, Color("#b8bcc2"), 2.4, true)
		"helmet":
			draw_set_transform(k.p, k.a, Vector2(.86, 1.12))
			draw_circle(Vector2(0, 3), 14, INK, true, -1, true)
			draw_circle(Vector2(0, 3), 12, Color("#8a929c"), true, -1, true)
			draw_arc(Vector2(-3, 0), 7, PI, PI * 1.7, 12, Color(1, 1, 1, .5), 2.4, true)
			draw_line(Vector2(0, -9), Vector2(0, 14), Color("#565e68"), 3, true)
	draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- over it all

func _draw_high() -> void:
	if not _here(): return
	var w := Hermit.w
	if w.has("in"):
		_puff(Hermit.sq(HermitData.HOLE), .8)
		var at := Hermit.sq(HermitData.HOLE)      # daylight, down the hole
		for k in 5: _high.draw_circle(at, 26 + k * 13, Color(.85, .95, 1, .055), true, -1, true)
		return
	_puff(Hermit.sq(HermitData.BLOW), 1.0)
	if w.tow or not w.scene.is_empty(): _hull(_high, w.hull.p, w.hull.ang, not w.tow and w.scene.t > 11)      # (over the ice)
	if w.tow and Tide.aboard():
		var H: Dictionary = w.hull
		var from: Vector2 = Tide.w.boats[Tide.w.on].p
		var to: Vector2 = H.p + Vector2(0, -178).rotated(H.ang)
		for z in [[5.0, Color("#3a2a18")], [2.8, Color("#d2b888")]]: _high.draw_line(from, to, z[1], z[0], true)
	if w.scene.is_empty(): return
	var s: Dictionary = w.scene
	if s.t < 1.5: return
	var prow := Hermit.sq(HermitData.PROW)
	var bare: bool = s.t > 8.2
	if s.t < 11.2:
		var to: Vector2 = s.hull
		if bare: _lay(_high, "marsh/prow.webp", prow, 2.2)
		body(_high, s.p, (to - s.p).angle() if s.p.distance_to(to) > 20 else 0.0, {"step": s.t * 9, "claw": .4 + .4 * sin(s.t * 6), "bare": bare})
	else: _lay(_high, "marsh/prow.webp", prow, 2.2)


## Air and spray, out of the hole with each wave.
func _puff(at: Vector2, k: float) -> void:
	var t: float = Hermit.w.t - Hermit.w.get("puff", -9.0)
	if t > 1.6: return
	for i in 26:
		var u := clampf(t * (1.1 + .5 * fmod(i * .37, 1.0)), 0, 1)
		var p := at + Vector2.from_angle(i * 2.399) * (22 * fmod(i * .77, 1.0) + u * (34 + 60 * fmod(i * .618, 1.0))) * k
		_high.draw_circle(p, (5 + 9 * u) * k, Color(.93, .98, 1, .5 * (1 - u)), true, -1, true)


func _draw_prompts() -> void:
	if not _here(): return
	if Run.quiet or not Run.talk_to.begins_with("hermit:"): return
	Look.wtext(_words, Look.BODY, 14, tr(Hermit.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, -62 if Tide.aboard() else 50), Color("#ffd76a"))

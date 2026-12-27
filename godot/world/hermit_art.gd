class_name HermitArt
extends SinkingArt
## How "What grows down there" looks (v0.130; what happens is in Hermit): the hull and the prow (the Cartographer's sloop, parted in
## two by tools/carto/marsh.py), the hermit crab in parts and the small ones (the Cartographer's, v0.152), the cave's water and its glows,
## the hill's breath.

const S := .75                         # those pictures have 64 pixels a square
const SIZE := 58.0                       # the crab: for each of its own squares


const LID := {"lantern": .385, "bucket": .325, "helmet": .33}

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
	Hits.lay(t, p, a, Vector2.ONE * k, t.get_size() / 2 - off / k)
	if tone.a >= .99 and not Shade.tex(ci, t, Transform2D(a, p + Vector2(9, 12)), box):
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
	if Hermit.end() == "moved": _lay(self, "marsh/bow-empty.webp", Hermit.sq(HermitData.PROW), 2.2 + PI, Color.WHITE, Vector2.ZERO, .5)
	if not w.hull.is_empty() and not w.tow and w.scene.is_empty() and _seen(w.hull.p, 1700): _hull(self, w.hull.p, w.hull.ang)
	if w.has("passes"):
		var u: float = w.passes
		var p := Hermit.sq([119.0, 194.0]).lerp(Hermit.sq([116.6, 160.0]), u)
		_hull(self, p, -.065, true, clampf(minf(u, 1 - u) * 8, 0, 1))


func _hull(ci: CanvasItem, p: Vector2, a: float, lived := false, k := 1.0) -> void:
	if lived: _legs(ci, p, a, [Vector2(60, -84), Vector2(64, -44), Vector2(64, 4), Vector2(62, 48)], 84, Hermit.w.t * 5, Color(1, 1, 1, k))
	_lay(ci, "marsh/hull.webp", p, a, Color(1, 1, 1, k))


# ---------------------------------------------------------------- crabs

## The Cartographer's (v1071), in parts: each by its joint, k screen units for one of its squares. at, a: where the joint is and which way it
## points (north in its picture); flip: its mirror.
static func _part(ci: CanvasItem, path: String, pivot: Vector2, base: Vector2, turn: float, at: Vector2, a: float, k: float, tone: Color, flip := false, px := 96.0) -> void:
	var t := _pic(path)
	Hits.lay(t, base + at.rotated(turn), turn + a, Vector2(-1 if flip else 1, 1) * k / px, (pivot + Vector2(.1, .1)) * px)
	ci.draw_set_transform(base + at.rotated(turn), turn + a, Vector2(-1 if flip else 1, 1) * k / px)
	ci.draw_texture(t, -(pivot + Vector2(.1, .1)) * px, tone)
	ci.draw_set_transform(Vector2.ZERO)


## Two pairs or more, that step in turn. hips: where each one leaves him on the right side; the left ones are their mirror.
static func _legs(ci: CanvasItem, p: Vector2, turn: float, hips: Array, k: float, step: float, tone := Color.WHITE, folded := false) -> void:
	for s: float in [-1.0, 1.0]: for i in hips.size():
		var back: bool = i % 2 == 1
		var a: float = (-.38 if back else .4) + sin(step + i * PI + (PI / 2 if s > 0 else 0.0)) * .24
		if folded: a = (-1.0 if back else 1.0) * 1.15
		_part(ci, "marsh/crableg-%s.webp" % ("back" if back else "front"), Vector2(1.22, .35), p, turn, Vector2(s * hips[i].x, hips[i].y), a * s, k, tone, s > 0)


## The big one, facing a: k = {step, claw: 0..1 how far he reaches, out: 0..1 how far his body has come out behind, worn, dead, bare, hurt}. What he
## wears goes before him, its point first: that is what he puts between you and him.
static func body(ci: CanvasItem, p: Vector2, a: float, k: Dictionary) -> void:
	var dead: bool = k.get("dead", false)
	var bare: bool = k.get("bare", false)
	var tone: Color = k.get("tone", Color(.62, .6, .62) if dead else Color.WHITE)
	var out: float = k.get("out", 0.0)
	var turn := a + PI / 2
	var c := p + Vector2.from_angle(a + PI) * out * 46
	if not Shade.oval(ci, p + Vector2(8, 12), 70, 1.0, Vector2(1, 1.1), turn):
		ci.draw_set_transform(p + Vector2(8, 12), turn, Vector2(1, 1.1))
		ci.draw_circle(Vector2.ZERO, 70, Color(0, 0, 0, Shade.TONE), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	_legs(ci, c, turn, [Vector2(44, -20), Vector2(50, 14)] if bare else [Vector2(46, -30), Vector2(56, -4), Vector2(48, 20)], SIZE, k.get("step", 0.0), tone, dead)
	_part(ci, "marsh/crab-bruised.webp" if k.get("hurt", false) else "marsh/crab.webp", Vector2(1.2, 1.75), c, turn, Vector2.ZERO, 0, SIZE, tone)
	var reach: float = k.get("claw", .25)
	if bare:
		_part(ci, "marsh/crabclaw-small.webp", Vector2(.45, 1.3), c, turn, Vector2(37, -31), .38 + reach * .3, SIZE, tone)
		_part(ci, "marsh/crabclaw-big.webp", Vector2(.7, 1.95), c, turn, Vector2(-36, -37), .62 - reach * .9, SIZE, tone)
		return
	# his claws come round both sides of what he wears
	_part(ci, "marsh/crabclaw-small.webp", Vector2(.45, 1.3), p, turn, Vector2(56, -4 - 12 * reach), .5 - .35 * reach, SIZE, tone)
	_part(ci, "marsh/crabclaw-big.webp", Vector2(.7, 1.95), p, turn, Vector2(-54, 2 - 26 * reach), -.6 + .5 * reach, SIZE, tone)
	var over := tone.lerp(Color.WHITE, .5) if dead else Color.WHITE
	if k.get("worn", "prow") == "house": _lay(ci, "marsh/roofshell.webp", p, turn + PI, over, Vector2(0, 26), .52)
	else: _lay(ci, "marsh/bow-worn.webp", p, turn + PI, over, Vector2(0, 32), .50)


static func draw_it(e: Enemy) -> void:
	var h: Dictionary = Hermit.w.him
	var out := 0.0
	if h.mode == "stuck": out = smoothstep(HermitData.STUCK, HermitData.STUCK - .35, h.t) * smoothstep(0, .4, h.t)
	elif h.mode == "aims": out = .25
	var shake := Vector2(sin(Run.time * 47), cos(Run.time * 53)) * (3 if h.mode == "aims" else 0)
	var claw: float = {"snaps": 1.0 - h.t / HermitData.SNAP * .3, "aims": .9, "rushes": .2, "stuck": .5 + .5 * sin(Run.time * 14)}.get(h.mode, .25 + .1 * sin(Run.time * 2))
	body(e, shake, h.face, {"step": h.walk * .09 + (Run.time * 26 if h.mode in ["rushes", "stuck"] else 0.0), "claw": claw, "out": out, "hurt": e.hp < e.max * .5, "worn": Hermit.worn(), "tone": Color(1.5, 1.4, 1.4) if h.hurt > 0 and out > .1 else Color.WHITE})


func _little(k: Dictionary) -> void:
	var step := 1 + int(Hermit.w.t * 7 + k.home.x) % 2 if k.go != Vector2.ZERO else 1
	var t := _pic("marsh/little-%s-%d.webp" % [k.what, step])
	var size := 50.0
	var top := 0.0 if k.hid < .6 else LID[k.what] as float      # (shut in, there is only what it wears)
	var from := Rect2(0, top * t.get_height(), t.get_width(), (1 - top) * t.get_height())
	var to := Rect2(-size / 2, size * (top - .5), size, size * (1 - top))
	draw_set_transform(k.p + Vector2(3, 5), k.a)
	draw_texture_rect_region(t, to, from, Color(0, 0, 0, .3))
	draw_set_transform(k.p, k.a)
	draw_texture_rect_region(t, to, from)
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
		if bare: _lay(_high, "marsh/bow-empty.webp", prow, 2.2 + PI, Color.WHITE, Vector2.ZERO, .5)
		body(_high, s.p, (to - s.p).angle() if s.p.distance_to(to) > 20 else 0.0, {"step": s.t * 9, "claw": .4 + .4 * sin(s.t * 6), "bare": bare})
	else: _lay(_high, "marsh/bow-empty.webp", prow, 2.2 + PI, Color.WHITE, Vector2.ZERO, .5)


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

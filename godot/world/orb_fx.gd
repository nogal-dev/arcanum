class_name OrbFX
extends Node2D
## The orbs in the air and where they burst, made with effects (v0.160, docs/trampas.md): what flows (fire, water, air, sand, steam) is painted by
## magic.gdshader, square by square; bolts, roots, sparks and bits are drawn here, over it; and what is solid (stone, blade, seed, ice) is
## still its picture (Effects._orb_pic), with what it leaves behind it.
## Whoever draws asks for its own (on) while it draws, says what there is this time (fly, ground, top, zone), and this paints it over that one's drawing.

enum { FLAME, BLAST, WHIRL, DROP, FAN, PUFF, GUST, GRAINS, BOIL, CLOUD, SWIRL, POOL, SPOUT, RINK, PIT, CLOSE, BLAZE, VORTEX, DUNE, MIST }

const ELS := ["fire", "water", "earth", "wind", "lightning", "steel", "plant", "frost", "sand", "steam", "light", "dark"]      # (the shader's order)
const TONES := {"fire": ["#fff0b8", "#ffba45", "#f0662a"], "water": ["#e4f7ff", "#3f96ea", "#1f57ac"], "earth": ["#e3c391", "#b08a57", "#6d4f31"], "wind": ["#ffffff", "#b9cbd3", "#8399a3"],
	"lightning": ["#fffbd6", "#ffe14a", "#e8a21c"], "steel": ["#f4f9ff", "#b4c5d6", "#6a7d92"], "plant": ["#d6f08c", "#5fae3a", "#2c6426"], "frost": ["#ffffff", "#a9e4ff", "#4fa9dc"],
	"sand": ["#fbe9bd", "#dcb877", "#a57f45"], "steam": ["#ffffff", "#f0d9d5", "#c9a29d"],
	"light": ["#ffffff", "#fff0bd", "#f3d98a"], "dark": ["#b78bff", "#6d3fb8", "#2a1746"]}
const DARK := Color("#1c1016")
## What flies as an effect: which drawing, and how wide (times its radius and five).
const FLIES := {"fire": [FLAME, 3.5], "water": [DROP, 1.55], "wind": [WHIRL, 2.5], "sand": [GRAINS, 1.9], "steam": [BOIL, 1.7]}
## How long each burst is seen.
const LASTS := {"fire": .7, "water": .62, "wind": .55, "earth": .8, "lightning": .34, "steel": .34, "plant": .95, "frost": .95, "sand": .5, "steam": .4, "light": .4, "dark": .3}

var _squares: Node2D
var _flows: Node2D     # (what pours along the beams, under the lines: beam_flow.gdshader)
var _pours := []
var _low: Node2D      # (lines that go under the squares)
var _lows := []
var _rid := RID()      # (whose the triangles are, while they are being laid)
var _quads := []
var _lines := []
var _frame := -1
static var _inks := {}
static var spent := 0      # (microseconds spent drawing, for the orbs test)


static func inks(el: String) -> Array:
	if not _inks.has(el): _inks[el] = TONES.get(el, TONES.steel).map(func(c): return Color(c))
	return _inks[el]


static func on(ci: CanvasItem) -> OrbFX:
	var o: OrbFX = ci.get_meta("orbs") if ci.has_meta("orbs") else null
	if o == null:
		o = OrbFX.new()
		ci.set_meta("orbs", o)
		ci.add_child(o, false, Node.INTERNAL_MODE_BACK)
	if o._frame != Engine.get_process_frames():
		o._frame = Engine.get_process_frames()
		o._clear()
	return o


func _init() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_low = Node2D.new()
	_low.show_behind_parent = true
	_low.draw.connect(_draw_low)
	add_child(_low)
	_squares = Node2D.new()
	_squares.show_behind_parent = true
	var m := ShaderMaterial.new()
	m.shader = load("res://world/magic.gdshader")
	_squares.material = m
	_squares.draw.connect(_paint)
	add_child(_squares)
	_flows = Node2D.new()
	_flows.show_behind_parent = true
	var k := ShaderMaterial.new()
	k.shader = load("res://world/beam_flow.gdshader")
	_flows.material = k
	_flows.draw.connect(func():
		for q in _pours: RenderingServer.canvas_item_add_triangle_array(_flows.get_canvas_item(), q[3], q[0], q[1], q[2]))
	add_child(_flows)


func _process(_dt: float) -> void:
	# whoever draws has nothing to say any more
	if _frame < Engine.get_process_frames() - 1 and not (_quads.is_empty() and _lines.is_empty() and _lows.is_empty() and _pours.is_empty()): _clear()


func _clear() -> void:
	_quads.clear()
	_lines.clear()
	if not _pours.is_empty(): _flows.queue_redraw()
	_pours.clear()
	if not _lows.is_empty(): _low.queue_redraw()
	_lows.clear()
	queue_redraw()
	_squares.queue_redraw()


func _paint() -> void:
	var a := Time.get_ticks_usec()
	for q in _quads:
		if q.size() > 3: RenderingServer.canvas_item_add_triangle_array(_squares.get_canvas_item(), q[3], q[0], q[1], q[2])
		else: _squares.draw_primitive(q[0], q[1], q[2])
	spent += Time.get_ticks_usec() - a


func _draw_low() -> void:
	_rid = _low.get_canvas_item()
	for l in _lows: l.call()
	_flush()
	_rid = RID()


func _draw() -> void:
	var a := Time.get_ticks_usec()
	var xf := Transform2D.IDENTITY
	for l in _lines:
		if l[0] != xf:
			_flush()
			xf = l[0]
			draw_set_transform_matrix(xf)
		l[1].call()
	_flush()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	spent += Time.get_ticks_usec() - a


## All the lines, bits and discs go to the graphics card as one list of triangles: one by one, a fight's worth of them halved the frame rate.
var _p := PackedVector2Array()
var _k := PackedColorArray()
var _i := PackedInt32Array()
func _flush() -> void:
	if _i.is_empty(): return
	RenderingServer.canvas_item_add_triangle_array(_rid if _rid.is_valid() else get_canvas_item(), _i, _p, _k)
	_p.clear()
	_k.clear()
	_i.clear()


## How much has been laid so far; and what has been laid since, straight out from `o` along `way`, bent to a line: its points and how far along each is.
func laid() -> int: return _p.size()
func warp(from: int, o: Vector2, way: Vector2, pts: PackedVector2Array, L: PackedFloat32Array) -> void:
	var side := way.orthogonal()
	var n := pts.size()
	# (evenly spaced, so the place is a sum; each point's own way, so that it turns smoothly)
	var step: float = maxf(L[-1] / (n - 1), .01)
	var out := PackedVector2Array()
	for i in n: out.append(pts[maxi(0, i - 1)].direction_to(pts[mini(n - 1, i + 1)]))
	for i in range(from, _p.size()):
		var v := _p[i] - o
		var x := v.dot(way) / step
		var y := v.dot(side)
		var k := clampi(int(x), 0, n - 2)
		var f := x - k
		var u := out[k].lerp(out[k + 1], clampf(f, 0, 1))
		var at := pts[k].lerp(pts[k + 1], clampf(f, 0, 1))
		if f < 0: at += out[0] * f * step
		elif f > 1: at += out[n - 1] * (f - 1) * step
		_p[i] = at + u.orthogonal() * y


## Something that keeps still is worked out once and kept: `f` draws it round the middle (0, 0), and `key` says everything it depends on.
static var _kept := {}
func baked(key: String, at: Vector2, f: Callable) -> void:
	_flush()
	if not _kept.has(key):
		if _kept.size() > 300: _kept.clear()
		f.call()
		_kept[key] = [_p.duplicate(), _k.duplicate(), _i.duplicate()]
		_p.clear()
		_k.clear()
		_i.clear()
	var m: Array = _kept[key]
	if not m[2].is_empty(): RenderingServer.canvas_item_add_triangle_array(_rid if _rid.is_valid() else get_canvas_item(), m[2], Transform2D(0, at) * (m[0] as PackedVector2Array), m[1])


## One square of the shader: `half` its half side, `p` how far on it is, `thick` how solid.
func square(what: int, el: String, at: Vector2, half: float, turn: float, p: float, seed_: int, t: float, tier := 0, thick := 1.0, a := 1.0, xf := Transform2D.IDENTITY) -> void:
	_squares.material.set_shader_parameter("t", fmod(t, 600.0))
	var base := Vector2(what, ELS.find(el) * 2 + (1 if tier > 0 else 0)) * 2.0
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		pts.append(xf * (at + c.rotated(turn) * half))
		uv.append(base + Vector2(.5, .5) + (c + Vector2.ONE) / 2)
	var say := Color(clampf(p, 0, 1), (seed_ % 50) / 255.0, thick, a)
	_quads.append([pts, PackedColorArray([say, say, say, say]), uv])


## The same for a ring that isn't round: `more` says how much farther out it is at each angle.
func bent(what: int, el: String, at: Vector2, half: float, p: float, seed_: int, t: float, tier: int, thick: float, more: Callable) -> void:
	_squares.material.set_shader_parameter("t", fmod(t, 600.0))
	var base := Vector2(what, ELS.find(el) * 2 + (1 if tier > 0 else 0)) * 2.0 + Vector2.ONE
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	var ks := PackedColorArray()
	var ix := PackedInt32Array()
	var say := Color(clampf(p, 0, 1), (seed_ % 50) / 255.0, thick, 1.0)
	const N := 90
	for i in N + 1:
		var d := Vector2.from_angle(i * TAU / N)
		var out: float = more.call(i * TAU / N)
		for r: float in [.02, .5, 1.12]:
			pts.append(at + d * (r * half + (out if r > .1 else 0.0)))
			uv.append(base + d * r / 2)
			ks.append(say)
		if i == N: break
		var o := i * 3
		for j in 2: ix.append_array([o + j, o + j + 1, o + j + 4, o + j, o + j + 4, o + j + 3])
	_quads.append([pts, ks, uv, ix])


const STRIPS := 10
## And a stretch of a ring that has come loose, laid along a line: `mid` is the radius of the square that goes on it, `half` its size, `wide` how much of its thickness each point keeps
## (what is outside the ring goes to the left of the way it goes, and its tips stay behind).
func strip(what: int, el: String, line: Array, wide: Array, half: float, mid: float, from: float, p: float, seed_: int, t: float, tier := 0, thick := 1.0) -> void:
	_squares.material.set_shader_parameter("t", fmod(t, 600.0))
	var base := Vector2(what, ELS.find(el) * 2 + (1 if tier > 0 else 0)) * 2.0 + Vector2.ONE
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	var ks := PackedColorArray()
	var ix := PackedInt32Array()
	var say := Color(clampf(p, 0, 1), (seed_ % 50) / 255.0, thick, 1.0)
	var side := _sides(line)
	var s := 0.0
	for i in line.size():
		if i > 0: s += line[i - 1].distance_to(line[i])
		var d := Vector2.from_angle(from - s / (half * mid))
		for j in STRIPS + 1:      # (many thin rows: in big triangles a tip comes out scalloped)
			var r := mid + lerpf(-.36, .46, j / float(STRIPS))
			pts.append(line[i] + side[i] * (r - mid) * half * wide[i])
			uv.append(base + d * r / 2)
			ks.append(say)
		if i == line.size() - 1: break
		var o := i * (STRIPS + 1)
		for j in STRIPS: ix.append_array([o + j, o + j + 1, o + j + STRIPS + 2, o + j, o + j + STRIPS + 2, o + j + STRIPS + 1])
	_quads.append([pts, ks, uv, ix])


## What pours out of `o` along `way`: `kind` (beam_flow.gdshader), `L` how far and `from` where its tail has got to (squares), `half` how wide it may get, `wide` how much wider than usual.
func flow(kind: int, o: Vector2, way: Vector2, L: float, from: float, k: float, half: float, wide: float, t: float) -> void:
	_flows.material.set_shader_parameter("t", fmod(t, 600.0))
	var side := way.orthogonal()
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	for c: Vector2 in [Vector2(0, -1), Vector2(1, -1), Vector2(1, 1), Vector2(0, 1)]:
		pts.append(o + way * c.x * L * 48 + side * c.y * half * wide * 48)
		uv.append(Vector2(c.x * L, c.y * half))
	var say := Color(kind, L, from, k)
	_pours.append([pts, PackedColorArray([say, say, say, say]), uv, PackedInt32Array([0, 1, 2, 0, 2, 3])])
	_flows.queue_redraw()


## Lines under what the shader paints (no pictures nor turns there).
func low(f: Callable) -> void:
	_lows.append(f)
	_low.queue_redraw()


func lines(f: Callable, xf := Transform2D.IDENTITY) -> void: _lines.append([xf, f])


# ---- in the air

## True if all of it is an effect; false if its picture is to be drawn too. `gone`: how far it has come, so that its tail doesn't start behind you.
func fly(at: Vector2, r: float, el: String, tier: int, t: float, way: Vector2, gone := 999.0, xf := Transform2D.IDENTITY) -> bool:
	var turn := way.angle()
	var k := (r + 5) / 12.0
	if FLIES.has(el):
		var half: float = (r + 5) * FLIES[el][1]
		square(FLIES[el][0], el, at - (Vector2.from_angle(turn) * half * .4 if el == "fire" else Vector2.ZERO), half, 0.0 if el == "wind" else turn, 1.0, 7, t, tier, 1.0, 1.0, xf)
		lines(_tail.bind(at, el, k, turn, t, gone), xf)
		return true
	if el in MagicData.LATE:
		lines((LateFX.firefly if el == "light" else LateFX.hollow).bind(self, at, k, turn, t, tier, gone), xf)
		return true
	if el == "lightning":
		lines(_spark_ball.bind(at, k, turn, t, tier, gone), xf)
		return true
	lines(_tail.bind(at, el, k, turn, t, gone), xf)
	return false


func _tail(at: Vector2, el: String, k: float, turn: float, t: float, gone: float) -> void:
	if el in ["wind", "sand", "steam"]: return
	var ink := inks(el)
	var d := Vector2.from_angle(turn)
	for i in 8:
		var a := fposmod(t * 2.2 + i * .125, 1.0)
		var back := (12 + a * 52) * k
		if back > gone: continue
		var s := (1 - a) * 3.2 * k
		var p := at - d * back + d.orthogonal() * sin(i * 2.4 + a * 3) * (8 + 5 * a) * k
		match el:
			"steel": ribbon([p, p - d * 6 * k, p - d * (8 + 18 * (1 - a)) * k], [0.0, 1.2 * k, 0.0], Color(ink[0], .85))
			"plant", "fire": _bit(p, s * (1.3 if el == "plant" else .9), turn + a * 5, ink[i % 2 if el == "plant" else 1 + i % 2], false)
			_: disc(p, s, ink[i % 3])


## Lightning in the air: a small bright heart, and thin threads that leap from it and end in nothing.
func _spark_ball(at: Vector2, k: float, turn: float, t: float, tier: int, gone: float) -> void:
	var ink := inks("lightning")
	var edge: Color = Effects.rim("lightning") if tier > 0 else ink[2]
	var tick := int(t * 22)
	disc(at, 13 * k, Color(ink[1], .16))
	for i in 7:
		var a := i * TAU / 7 + rnd(tick + i * 5) * 1.3
		bolt(at + Vector2.from_angle(a) * 5 * k, at + Vector2.from_angle(a + (rnd(tick * 3 + i) - .5) * .8) * (13 + 13 * rnd(tick * 7 + i)) * k, 1.25 * k, tick * 11 + i, ink, edge)
	if gone > 34 * k:
		for i in 2: bolt(at - Vector2.from_angle(turn) * 5 * k, at - Vector2.from_angle(turn + (rnd(tick + i * 9) - .5) * .5) * (30 + 12 * i) * k, 1.4 * k, tick * 5 + i, ink, edge)
	disc(at, 7.4 * k, edge)
	disc(at, 6.2 * k, ink[1])
	disc(at + Vector2(-1, -1) * k, 3.9 * k, ink[0])


# ---- where it bursts

## An orb bursts at `at`, going toward `ang`. `k`: how big it was (1, as they come); `reach`: how far it hurts, if it does; `who`: whom it struck.
static func burst(el: String, at: Vector2, ang: float, k := 1.0, reach := 0.0, who = null, tier := 0) -> void:
	if not LASTS.has(el): return
	var life: float = LASTS[el]
	Run.FX.append({"type": "burst", "x": at.x, "y": at.y, "x2": 0.0, "y2": 0.0, "r": reach, "c": Color.WHITE, "w": 0.0, "life": life, "t": life, "el": el, "ang": ang, "k": clampf(k, .5, 2.4),
		"who": who, "tier": tier, "seed": randi() % 50})


## The bolt that jumps from one to another.
static func leap(a: Vector2, b: Vector2, tier := 0) -> void:
	Run.FX.append({"type": "leap", "x": a.x, "y": a.y, "x2": b.x, "y2": b.y, "r": 0.0, "c": Color.WHITE, "w": 0.0, "life": .26, "t": .26, "el": "lightning", "tier": tier, "seed": randi() % 50})


## The middle of a burst: whom it struck, while there is anybody there.
static func _mid(f: Dictionary) -> Vector2:
	if f.el in ["plant", "frost"] and is_instance_valid(f.get("who")) and f.who.hp > 0: return f.who.position
	return Vector2(f.x, f.y)
static func _girth(f: Dictionary) -> float: return clampf(f.who.r, 10, 60) if is_instance_valid(f.get("who")) else 14.0 * f.k


## What a burst leaves on the ground, under everybody.
func ground(f: Dictionary) -> void:
	if f.type == "sought" and not f.over: lines(OrbSeekFX.left.bind(self, f, f.life - f.t))
	if f.type != "burst": return
	lines(_ground.bind(f, _mid(f), f.life - f.t))


func _ground(f: Dictionary, c: Vector2, x: float) -> void:
	var ink := inks(f.el)
	var q: float = x / f.life
	match f.el:
		"fire": disc(c, maxf(f.r * .7, 22 * f.k) * minf(q * 6, 1), Color(.08, .05, .04, .42 * (1 - q)))
		"water": if f.r > 0: disc(c + Vector2.from_angle(f.ang) * f.r * .4, f.r * .34 * minf(x / .2, 1), Color(.10, .14, .16, .22 * (1 - q)))
		"earth":
			for i in 7: crack(c, i * TAU / 7 + rnd(f.seed + i) * .6, (24 + 16 * rnd(f.seed * 3 + i)) * f.k * minf(x / .1, 1), 2.4 * f.k, Color(.16, .10, .06, .8 * (1 - smoothstep(.55, 1.0, q))), i)
		"frost":
			var al := 1 - smoothstep(.7, 1.0, q)
			for i in 11:
				var a := i * TAU / 11 + rnd(f.seed + i) * .4
				var L: float = (_girth(f) + 7 + 13 * rnd(f.seed * 5 + i)) * minf(x / .12, 1)
				var w: Vector2 = Vector2.from_angle(a).orthogonal() * 5.5 * f.k
				var tip := c + Vector2.from_angle(a) * L
				_plain([c + w, tip, c - w], Color(ink[1], al * .95))
				_plain([c + w * .2, tip, c - w], Color(ink[2], al * .9))
				ribbon([c, c.lerp(tip, .5), tip], [1.1, .8, 0.0], Color(ink[0], al))
		"plant":
			var al := 1 - smoothstep(.75, 1.0, q)
			for i in 6: crack(c, i * TAU / 6 + .5 + rnd(f.seed + i) * .5, (_girth(f) + 8) * minf(x / .12, 1), 1.8, Color(.16, .11, .06, .7 * al), i)


## And over them.
func top(f: Dictionary, t: float) -> void:
	if f.type == "leap":
		lines(_leap.bind(f, f.life - f.t, t))
		return
	if f.type == "sought":
		if f.over: lines(OrbSeekFX.left.bind(self, f, f.life - f.t))
		return
	if f.type != "burst": return
	at_time(f, _mid(f), f.life - f.t, t)


## A burst x seconds after it began, wherever it is drawn (the game, or the page where you choose your element).
func at_time(f: Dictionary, c: Vector2, x: float, t: float, xf := Transform2D.IDENTITY) -> void:
	if x >= f.life: return
	var p: float = x / f.life
	var k: float = f.k
	var d := Vector2.from_angle(f.ang)
	match f.el:
		# (no burst is drawn farther than it reaches: v0.173)
		"fire": square(BLAST, "fire", c, maxf(f.r * 1.06, 32 * k), 0, p, f.seed, t, f.tier, 1.0, 1.0, xf)
		"water":
			if f.r > 0: square(FAN, "water", c + d * f.r * .5, f.r * .54, f.ang, p, f.seed, t, f.tier, 1.0, 1.0, xf)
			else: square(FAN, "water", c + d * 24 * k, 30 * k, f.ang, p, f.seed, t, f.tier, 1.0, 1.0, xf)
		"wind": square(GUST, "wind", c, 52 * k, f.ang, p, f.seed, t, f.tier, 1.0, 1.0, xf)
		"earth": square(PUFF, "earth", c, 46 * k, 0, p, f.seed, t, f.tier, .8, 1.0, xf)
		"frost": square(PUFF, "frost", c, 32 * k, 0, minf(p * 2.2, 1), f.seed, t, f.tier, .6, 1.0, xf)
		"steam": square(PUFF, "steam", c, 40 * k, 0, p, f.seed, t, f.tier, .7, 1.0, xf)
	lines(_top.bind(f, c, x, t), xf)


func _top(f: Dictionary, c: Vector2, x: float, t: float) -> void:
	var ink := inks(f.el)
	var k: float = f.k
	var p: float = x / f.life
	var more: float = 1.0 + .5 * f.tier
	if f.el in MagicData.LATE: return LateFX.burst(self, f, c, x)
	if f.tier > 0 and not f.el in ["fire", "water", "wind"]: ring(c, (18 + 40 * (1 - pow(1 - p, 3))) * k, 3.0, Color(Effects.rim(f.el), .8 * (1 - p)))
	match f.el:
		"fire": bits(c, clampf(x / .6, 0, 1), int(14 * more), maxf(f.r * .9, 30 * k), 2.8, ink, f, PI, 1.0, false)
		"water":
			var far: float = maxf(f.r, 44 * k)
			var g := clampf(x / .55, 0, 1)
			for i in int(12 * more):
				var at := c + Vector2.from_angle(f.ang + .75 * (rnd(f.seed + i) * 2 - 1)) * far * (.4 + .56 * rnd(f.seed * 3 + i)) * (1 - pow(1 - g, 2.2))
				var s := (4.6 - 1.5 * (i % 3)) * (1 - g * g)
				if s < .4: continue
				disc(at, s, ink[2])
				disc(at + Vector2(.5, -.7), s * .72, ink[i % 2])
		"wind":
			# threads of air torn off along its way, and what it lifts from the ground
			var g := clampf(x / .4, 0, 1)
			var go := 1 - pow(1 - g, 2.4)
			var d := Vector2.from_angle(f.ang)
			if g < 1:
				for i in 9:
					var y := (i - 4) * 5.0 * k
					var head := c + d.rotated((i - 4) * .06) * (12 + 32 * go - absf(i - 4) * 3) * k + d.orthogonal() * y * (.6 + .6 * go)
					var L: float = (16 + 16 * rnd(f.seed + i)) * k * (1 - g * .6)
					var side := d.orthogonal() * sin(i * 2.0) * 3
					ribbon([head, head - d * L * .3 + side, head - d * L * .7 - side, head - d * L], [0.0, 1.7 * (1 - g), 1.1 * (1 - g), 0.0], Color(ink[0], .95))
			bits(c, clampf(x / .55, 0, 1), int(12 * more), 39 * k, 2.6, [Color("#cdbb93"), Color("#a08a5e"), ink[0]], f, .8)
		"earth": bits(c, clampf(x / .6, 0, 1), int(13 * more), 62 * k, 6.5 * k, ink, f)
		"lightning":
			var tick := int(t * 26)
			var edge: Color = Effects.rim("lightning") if f.tier > 0 else ink[2]
			for i in 8:
				var a := i * TAU / 8 + rnd(tick + i) * .7
				bolt(c + Vector2.from_angle(a) * 5 * k, c + Vector2.from_angle(a + (rnd(tick * 3 + i) - .5) * .9) * (24 + 20 * rnd(tick * 7 + i)) * k, 1.5 * k * (1 - p * .7), tick * 9 + i, ink, edge)
			if x < .04: disc(c, 11 * k, ink[0])
			bits(c, p, int(9 * more), 50 * k, 2.2, ink, f, PI, 1.6, false)
		"steel":
			bits(c, p, int(10 * more), 62 * k, 2.8, ink, f, .9, 3.0, false)
			if x < .12:
				var d := Vector2.from_angle(f.ang - .25)
				ribbon([c - d * 34 * k, c, c + d * 48 * k], [0.0, 5.5 * k * (1 - x / .14), 0.0], ink[0])
		"frost": bits(c, clampf(x / .55, 0, 1), int(14 * more), 54 * k, 5 * k, ink, f)
		"sand": bits(c, p, int(30 * more), 66 * k, 1.9, ink, f, PI, 1.0, false)
		"plant":
			bits(c, clampf(x / .6, 0, 1), int(9 * more), 46 * k, 4.6, ink, f, PI, 1.5)
			_shoots(c, _girth(f), x, f, ink)


## Young shoots that come up round its feet, each its own length, lean in and hold: thin, with a leaf or two and thorns.
func _shoots(c: Vector2, girth: float, x: float, f: Dictionary, ink: Array) -> void:
	var n := clampi(int(girth * .42), 6, 14)
	var gone := smoothstep(f.life * .78, f.life, x)
	for i in n:
		var g := clampf((x - .03 * (i % 4)) / .2, 0, 1)
		g = (1 - pow(1 - g, 3)) * (1 - gone)
		if g <= .02: continue
		var a := i * TAU / n + (rnd(f.seed + i) - .5) * .5
		var L := (9 + 7 * rnd(f.seed * 7 + i)) * clampf(girth / 15.0, .9, 1.7) * g
		var bend := (.7 + .6 * rnd(f.seed * 5 + i)) * (1 if i % 3 else -1)
		var foot := c + Vector2.from_angle(a) * (girth + 6)
		var pts := []
		var at := foot
		for j in 8:
			pts.append(at)
			at += Vector2.from_angle(a + PI + bend * (j / 7.0 * 1.9 - .5)) * L / 7
		var w := 1.7 * minf(1, g * 1.4)
		var wide := pts.map(func(q): return w * (1 - .86 * pts.find(q) / 7.0))
		disc(foot, w + 1.0, Color(.20, .14, .08, .8 * g))
		ribbon(pts, wide.map(func(v): return v + .75), DARK)
		ribbon(pts, wide, ink[2])
		ribbon(pts.map(func(q): return q + Vector2(-.4, -.5)), wide.map(func(v): return v * .5), ink[1])
		if g > .6:
			var s := 3.0 * (g - .6) / .4
			for j in [3] if i % 2 else [5]:
				var side: float = a + PI + bend + (1.3 if (i + j) % 2 else -1.3)
				var m: Vector2 = pts[j] + Vector2.from_angle(side) * s
				_leaf(m, side, s + .9, DARK)
				_leaf(m, side, s, ink[1] if j == 3 else ink[0])


func _leaf(p: Vector2, a: float, s: float, c: Color) -> void:
	var d := Vector2.from_angle(a) * s
	_plain([p - d, p - d * .2 + d.orthogonal() * .55, p + d * 1.2, p - d * .2 - d.orthogonal() * .55], c)


func _leap(f: Dictionary, x: float, t: float) -> void:
	var ink := inks("lightning")
	var edge: Color = Effects.rim("lightning") if f.tier > 0 else ink[2]
	var a := Vector2(f.x, f.y)
	var b := Vector2(f.x2, f.y2)
	var tick := int(t * 26) + int(f.seed)
	var left: float = 1 - x / f.life
	bolt(a, b, 1.7 * left + .5, tick, ink, edge, false)
	# side branches, thinner
	for i in 3:
		var m := a.lerp(b, .2 + .25 * i + .1 * rnd(tick + i))
		bolt(m, m + (b - a).normalized().rotated((.9 if i % 2 else -.9) + rnd(tick * 3 + i) * .4) * (16 + 12 * rnd(tick + i * 7)), 1.1 * left + .3, tick * 5 + i, ink, edge)


# ---- the tools

static var _white: ImageTexture
## A white square, for what a shader paints by itself.
static func white() -> Texture2D:
	if _white == null:
		var im := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		im.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(im)
	return _white


static func rnd(n: int) -> float: return fposmod(sin(n * 91.7 + 11.3) * 4375.5453, 1.0)


## A line whose width changes along it, down to nothing, with clean edges.
func ribbon(pts: Array, wide: Array, c: Color) -> void: _band(pts, _sides(pts), wide, 1.0, 0.0, c)


static func _sides(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		var d: Vector2 = pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]
		out.append(d.normalized().orthogonal())
	return out


## The ribbon itself: each width times k, plus `more` where it isn't nothing.
func _band(pts: Array, side: PackedVector2Array, wide: Array, k: float, more: float, c: Color) -> void:
	var clear := Color(c, 0)
	var o := _p.size()
	for i in pts.size():
		var w: float = wide[i]
		w = maxf(w * k + more * minf(1, w), .05)
		var p: Vector2 = pts[i]
		var out := side[i] * (w + .55)
		var in_ := side[i] * maxf(w - .28, 0)
		_p.append(p - out)
		_p.append(p - in_)
		_p.append(p + in_)
		_p.append(p + out)
		var full := Color(c, c.a * minf(1, w / .6))
		_k.append(clear)
		_k.append(full)
		_k.append(full)
		_k.append(clear)
		if i == 0: continue
		var e := o + (i - 1) * 4
		_i.append_array([e, e + 1, e + 4, e + 1, e + 5, e + 4, e + 1, e + 2, e + 5, e + 2, e + 6, e + 5, e + 2, e + 3, e + 6, e + 3, e + 7, e + 6])


func disc(c: Vector2, r: float, col: Color) -> void:
	if r <= .1: return
	var n := clampi(int(r * .9) + 8, 8, 56)
	var o := _p.size()
	var clear := Color(col, 0)
	_p.append(c)
	_k.append(col)
	for i in n:
		var d := Vector2.from_angle(i * TAU / n)
		_p.append(c + d * maxf(r - .3, 0))
		_p.append(c + d * (r + .5))
		_k.append(col)
		_k.append(clear)
		var a := o + 1 + i * 2
		var b := o + 1 + ((i + 1) % n) * 2
		_i.append_array([o, a, b, a, a + 1, b, a + 1, b + 1, b])


func ring(c: Vector2, r: float, w: float, col: Color) -> void:
	var pts := []
	for i in 41: pts.append(c + Vector2.from_angle(i * TAU / 40) * r)
	var side := PackedVector2Array()
	for i in 41: side.append(Vector2.from_angle(i * TAU / 40))
	var wide := []
	wide.resize(41)
	wide.fill(w / 2)
	_band(pts, side, wide, 1.0, 0.0, col)


## A thin bolt from a to b: crooked, no two stretches alike, and (tapers) ending in nothing.
func zap(a: Vector2, b: Vector2, w: float, s: int, ink: Array, edge: Color, tapers := true) -> void:
	var L := a.distance_to(b)
	var n := clampi(int(L / 7), 4, 40)
	var side := (b - a).normalized().orthogonal()
	var pts := []
	var wide := []
	var sway := 0.0
	for i in n + 1:
		var u := float(i) / n
		if i > 0 and i < n: sway = sway * .55 + (rnd(s * 31 + i * 7) - .5) * minf(L * .28, 15)
		else: sway = 0.0
		pts.append(a.lerp(b, clampf(u + (rnd(s + i * 13) - .5) * .5 / n, 0, 1) if i > 0 and i < n else u) + side * sway)
		wide.append(w * (pow(1 - u, .7) if tapers else (1 - .45 * u) * (.75 + .5 * rnd(s + i))))
	var sides := _sides(pts)
	_band(pts, sides, wide, 1.35, .55, edge)
	_band(pts, sides, wide, 1.0, 0.0, ink[1])
	_band(pts, sides, wide, .5, 0.0, ink[0])


## Lightning as the owner likes it since v0.216: broken by chance, never an even zigzag. (zap, above, is still that of barriers, traps and artifacts.)
## The way from one place to another, broken again and again about its middle until no stretch is much longer than "fine".
static func broken(a: Vector2, b: Vector2, s: int, fine := 11.0) -> Array:
	var pts := [a, b]
	var n := clampi(roundi(log(maxf(a.distance_to(b), 1) / fine) / log(2.0)), 1, 6)
	for k in n:
		var more := [pts[0]]
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			var e := (rnd(s * 31 + k * 53 + i * 13) - .5) * 2
			var off := signf(e) * (.45 + .55 * absf(e)) * minf(p.distance_to(q) * .31, 9.6)
			more.append(p.lerp(q, .5 + .34 * (rnd(s * 17 + k * 101 + i * 7) - .5)) + (q - p).normalized().orthogonal() * off)
			more.append(q)
		pts = more
	return pts


## One stroke along those points: its edge, its body and its heart.
func run(pts: Array, wide: Array, ink: Array, edge: Color) -> void:
	var sides := _sides(pts)
	_band(pts, sides, wide, 1.35, .55, edge)
	_band(pts, sides, wide, 1.0, 0.0, ink[1])
	_band(pts, sides, wide, .5, 0.0, ink[0])


## A whole bolt: it swells and thins along the way, and now and then a branch leaves it.
func bolt(a: Vector2, b: Vector2, w: float, s: int, ink: Array, edge: Color, tapers := true, branches := true) -> void:
	var L := a.distance_to(b)
	if L < 2: return
	var pts := broken(a, b, s)
	var n := pts.size()
	var wide := []
	for i in n: wide.append(w * ((1 - .75 * float(i) / (n - 1)) if tapers else 1.0) * (.68 + .62 * rnd(s + i * 3)))
	if branches and L > 46:
		for j in (1 if L < 110 else 2):
			var i := 1 + int(rnd(s * 7 + j * 19) * (n - 3))
			var turn := (.45 + .6 * rnd(s + j * 5)) * (1 if rnd(s * 3 + j) > .5 else -1)
			bolt(pts[i], pts[i] + (b - a).limit_length(150).rotated(turn) * (.16 + .16 * rnd(s * 11 + j)), w * .6, s * 5 + j + 1, ink, edge, true, false)
	run(pts, wide, ink, edge)


## A crack in the ground from its middle: widest there, bent, down to a thread.
func crack(c: Vector2, a: float, L: float, w: float, col: Color, s: int) -> void:
	if L < 3: return
	var pts := []
	var wide := []
	for j in 9:
		var u := j / 8.0
		pts.append(c + Vector2.from_angle(a + .22 * sin(u * 3 + s)) * L * u + Vector2.from_angle(a + PI / 2) * (rnd(s * 9 + j) - .5) * 3.4)
		wide.append(w * (1 - u))
	ribbon(pts, wide, col)


## Three or four corners with nothing hollow between them.
func _plain(pts: Array, c: Color) -> void:
	var o := _p.size()
	for p in pts:
		_p.append(p)
		_k.append(c)
	_i.append_array([o, o + 1, o + 2] if pts.size() == 3 else [o, o + 1, o + 2, o, o + 2, o + 3])


## Any shape seen whole from its first point.
func fan(pts: Array, c: Color) -> void:
	var o := _p.size()
	for p in pts:
		_p.append(p)
		_k.append(c)
	for i in range(1, pts.size() - 1): _i.append_array([o, o + i, o + i + 1])


func _bit(p: Vector2, s: float, a: float, c: Color, dark: bool, long := 1.0) -> void:
	if s < .35: return
	var d := Vector2.from_angle(a)
	var o := d.orthogonal()
	for i in 2:
		if i == 0 and not dark: continue
		var k := s if i == 1 else s + 1.2 * minf(1, s / .9)
		_plain([p - d * k * long, p - d * k * .2 - o * k * .75, p + d * k * long - o * k * .1, p + d * k * .3 + o * k * .7], c if i == 1 else DARK)


## Bits thrown out: they fly, shrink and fall.
func bits(from: Vector2, q: float, n: int, reach: float, size: float, ink: Array, f: Dictionary, wide := PI, long := 1.0, dark := true) -> void:
	if q <= 0 or q >= 1: return
	for i in n:
		var a: float = f.ang + wide * (rnd(f.seed * 13 + i) * 2 - 1)
		var far := 5 + reach * (.4 + .6 * rnd(f.seed * 17 + i)) * (1 - pow(1 - q, 2.6))
		var s := size * (.55 + .45 * rnd(f.seed * 19 + i)) * (1 - q * q)
		_bit(from + Vector2.from_angle(a) * far, s, a if long > 1 else a + q * (6 + i % 4) * (1 if i % 2 else -1), ink[i % 3], dark, long)


## Dust and steam that stay a while: under everybody, and a thin veil over them.
func zone(z: Dictionary, t: float, over: bool) -> void:
	var p := clampf(z.t / z.life, 0, 1)
	var s := int(absf(z.x) + absf(z.y)) % 50
	var at := Vector2(z.x, z.y)
	if z.kind == "dust": square(SWIRL, "sand", at, z.r, 0, p, s, t, 0, 1.0, .45 if over else 1.0)
	else: square(CLOUD, "steam", at, z.r * 1.12, 0, p, s, t, 0, .30 if over else .85)

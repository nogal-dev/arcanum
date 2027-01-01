class_name FarmScene
extends EndingScene
## Pell's farmhouse on fire (v0.208), with an ending for each element. The fire and what it has burnt are painted live (farm_fire, farm_char and farm_smoke.gdshader), as big as
## the bar says, or as the drawing of each ending has them, twenty times a second; what each element does goes in films, one under the flames and one over them. Left as it was, the
## roof keeps what you did to it until it has been mended. Drawn out, the fire runs to your hands.

var _burnt: CanvasGroup               # the house with its roof scorched, over the one of the map
var _ruin: CanvasGroup
var _char: ColorRect
var _fire: ColorRect
var _smoke: ColorRect
var _light: PointLight2D
var _sparks: Sparks
var _tufts: Tufts
var _thorns: Sprite2D                 # brambles that have burnt, whatever came after
var _bright: Array[float] = [1.0, 1.0, 1.0, 1.0]      # how alive each one is, how hot its hole, how much it has grown
var _hot: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _grown: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _before: Array = [_bright.duplicate(), _grown.duplicate()]      # as the last ending left them
var _kept: Array = []                 # the fires that an earlier ending lit: [x, y, how far burnt]
var _more: Array = []                 # and this one's
var _there := 0.0                     # how much of it all is seen
var _fallen := 0.0
var _flows := 0.0
var _lit := 0.0


func _init() -> void: q = FarmData.SCENE


func setup(d: Dictionary) -> void:
	_burnt = _house("burnt", d)
	_char = _rect("farm_char", Rect2(-FarmData.HALF, FarmData.HALF * 2), 1)
	_ruin = _house("ruin", d)
	for x: Array in FarmData.THROWN:
		var s := Sprite2D.new()
		s.texture = TroubleArt.stamp(x[0], x[1])
		s.position = x[2] * FarmData.PX
		s.rotation = x[3]
		_ruin.add_child(s)
		_ruin.move_child(s, 0)
	_fire = _rect("farm_fire", Rect2(-FarmData.HALF, FarmData.HALF * 2), 3)
	_sparks = Sparks.new()
	_sparks.z_index = 3
	_sparks.z_as_relative = false
	add_child(_sparks)
	_tufts = Tufts.new()
	_tufts.z_index = 5
	_tufts.z_as_relative = false
	add_child(_tufts)
	var box := Rect2(-7.5, -7, 15, 13)
	_smoke = _rect("farm_smoke", box, 5)
	_smoke.material.set_shader_parameter("from", box.position)
	_smoke.material.set_shader_parameter("size", box.size)
	_light = PointLight2D.new()
	_light.texture = _glow()
	_light.texture_scale = 17.0 * FarmData.PX / 256
	_light.color = Color(1, .48, .2)
	_light.enabled = false
	add_child(_light)
	super(d)
	var st = Troubles.state(def.id)
	_there = 1.0 if _burning() else Troubles.aftermath_left(def.id) if st != null and st.state == "done" else 0.0
	_fallen = float(Troubles.ruined(def) and not _burning())
	_see(0.0)


func _house(state: String, d: Dictionary) -> CanvasGroup:
	var g := CanvasGroup.new()
	g.z_index = 1
	g.z_as_relative = false
	add_child(g)
	for l in ["base", "roof"]:
		var s := Sprite2D.new()
		s.centered = false
		s.texture = TroubleArt.building(d.id, state, l)
		s.position = (TroubleArt.building_rect(d.id).position - position_of(d)) / TroubleArt.TILE * FarmData.PX
		g.add_child(s)
	return g


static func position_of(d: Dictionary) -> Vector2: return Vector2(d.x, d.y)


static var _roof: ImageTexture
func _rect(shader: String, r: Rect2, z: int) -> ColorRect:
	if _roof == null:
		var f := FileAccess.open("res://assets/farm/roof.frames", FileAccess.READ)
		var n: Array = JSON.parse_string(f.get_line())
		_roof = ImageTexture.create_from_image(Image.create_from_data(int(n[0]), int(n[1]), false, Image.FORMAT_RGBA8, f.get_buffer(int(n[0]) * int(n[1]) * 4)))
	var c := ColorRect.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position * FarmData.PX
	c.size = r.size * FarmData.PX
	c.z_index = z
	c.z_as_relative = false
	c.light_mask = 0
	var m := ShaderMaterial.new()
	m.shader = load("res://world/%s.gdshader" % shader)
	m.set_shader_parameter("roof", _roof)
	c.material = m
	add_child(c)
	return c


## (the house is still falling in)
func _busy() -> bool: return Troubles.ruined(def) and not _burning() and _fallen < 1


static func _glow() -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(.5, .5)
	t.fill_to = Vector2(.5, 0)
	t.gradient = Gradient.new()
	t.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .35), Color(1, 1, 1, 0)])
	t.gradient.offsets = PackedFloat32Array([0, .45, 1])
	return t


## Is it on fire now?
func _burning() -> bool: return not Run.trouble.is_empty() and Run.trouble.def == def and Run.trouble.after < 0


func _lost(st: Dictionary) -> String: return "planta" if st.get("by", "") == "plant" else "peor"


func _high(e: String) -> int: return 5 if e.begins_with("vapor") else q.top


func _process(dt: float) -> void:
	super(dt)
	_see(dt)


func _begin(e: String) -> void:
	_kept = (_kept + _more).slice(-(FarmData.MOST - 9))
	_more = []
	if e in ["antes", "peor"]: _kept = []
	if _look == "planta" and _t > 2.5 and _thorns == null and e != "antes":
		_thorns = _sprite(load("res://assets/farm/planta-over.webp"), 1)
		_thorns.position = (Vector2(info("planta").over[0], info("planta").over[1]) - q.mid) * q.px
	elif e == "antes" and _thorns != null:
		_thorns.queue_free()
		_thorns = null
	super(e)
	_before = [_bright.duplicate(), _grown.duplicate()]


## The moment of the ending that is being seen.
func _now() -> float: return _film.at / _film.fps if _film != null else info(_look).get("secs", 0.0)


func _goes(from: float, until: float) -> void: if _look == "absorber": _flows = 1.0


## What goes on burning outside the roof, while there is anything left to burn.
func _alive(e: String) -> void:
	var at: Array = info(e).live
	var s := _loop(e + "-live", Vector2(at[0], at[1]) - q.mid, 3, Vector2i(4, 4))
	s.visible = _burning()
	for b in _bits: if b != s and b.z_index == 3: b.visible = not s.visible


func _see(dt: float) -> void:
	var t: Dictionary = Run.trouble
	var on := _burning()
	var mine: bool = not t.is_empty() and t.def == def
	var st = Troubles.state(def.id)
	var ruined: bool = not on and Troubles.ruined(def)
	_there = move_toward(_there, 1.0, dt / .8) if mine or ruined else Troubles.aftermath_left(def.id) if st != null and st.state == "done" else 0.0
	visible = visible and _there > 0
	_fallen = move_toward(_fallen, float(ruined), dt / (1.2 if ruined else .2))
	modulate.a = _there
	_burnt.visible = _fallen < 1
	_char.visible = _fallen < 1
	_ruin.visible = _fallen > 0
	_ruin.self_modulate.a = _fallen
	if not visible:
		_light.enabled = false
		return
	for s in _bits: if s.hframes > 1 and s.visible and not on: _alive_ends()

	# the fire, as the bar or the ending says
	var share: float = clampf(t.v / maxf(1, t.peak), 0, 1) if on else 0.0
	var lean := 0.0
	var clip := -1.0
	var smoky := 1.0
	var drift := [1.0, -1.15, .58]
	var found: bool = _look in ["antes", "peor"]
	var row: Array = [] if found else info(_look).fire[clampi(int(_now() * 20), 0, info(_look).fire.size() - 1)]
	var helps: bool = not found and not _look in FarmData.SCENE.sinks
	for i in 4:
		if found:
			var v: float = t.v if on else FarmData.FOUND
			_grown[i] = lerpf(FarmData.GROWS[0], FarmData.GROWS[1], v / FarmData.FOUND) if v < FarmData.FOUND else lerpf(FarmData.GROWS[1], FarmData.GROWS[2], (v - FarmData.FOUND) / (100 - FarmData.FOUND))
			_bright[i] = move_toward(_bright[i], float(on), dt * 2)
			_hot[i] = move_toward(_hot[i], float(on), dt)
			continue
		var new := smoothstep(0, 1.2, _now())
		# (what puts it out never makes it burn more than it did, and while it waits for more it has lost what the bar has)
		_bright[i] = move_toward(_bright[i], minf(row[0][i], _before[0][i]) * (lerpf(.45, 1, share) if on else 1.0) if helps else lerpf(_before[0][i], row[0][i], new), dt * 4)
		_hot[i] = row[1][i]
		_grown[i] = lerpf(_before[1][i], row[2][i], new)
	if not found:
		_more = row[3]
		lean = row[4]
		smoky = row[5]
		drift = row[6]
		clip = row[7]
	var all: float = (_bright[0] + _bright[1] + _bright[2] + _bright[3]) / 4
	var F := PackedVector4Array()
	var S := PackedVector4Array()
	var H := PackedFloat32Array()
	var way := PackedVector2Array()
	var you := (Run.P.position - position) / TroubleArt.TILE
	for i in 4:
		var f: Vector3 = FarmData.FIRES[i]
		F.append(Vector4(f.x, f.y, f.z * _grown[i], _bright[i]))
		H.append(_hot[i])
	for x: Array in _kept + _more:
		F.append(Vector4(x[0], x[1], x[2], minf(1, all)))
		H.append(minf(1, all * 2))
	for f in F:
		S.append(Vector4(f.x, f.y, f.z, minf(1, f.w) * smoky))
		way.append(Vector2(f.x, f.y).direction_to(you) if _look == "absorber" else Vector2.LEFT)
	if _look == "absorber": lean *= _flows
	if _fallen > 0:
		S.clear()
		for r: Vector3 in FarmData.RUIN: S.append(Vector4(r.x, r.y, r.z * (1 + (1 - _fallen)), .42 + .58 * (1 - _fallen)))
	_give(_char, F, {"hot": H})
	_give(_fire, F, {"lean": lean, "way": way, "clip": clip})
	_give(_smoke, S, {"drift": Vector2(drift[0], drift[1]), "thick": drift[2]})
	_fire.visible = all > .02 and _fallen < 1
	_fire.modulate.a = 1 - _fallen
	_sparks.list = F if _fire.visible else PackedVector4Array()
	_sparks.queue_redraw()
	_flows = move_toward(_flows, 0, dt * 2.5)
	_tufts.flow(_now() if _look == "absorber" and _film != null else -1.0, _flows, you, _before[0])

	_lit = move_toward(_lit, .75 * minf(1.2, all) if on or _fire.visible else .14 * _fallen, dt * 1.5)
	_light.enabled = _lit > .01
	_light.energy = _lit * (.85 + .15 * sin(Run.time * 13) * sin(Run.time * 7.3 + 1))


## It has burnt out, or been put out: what is left of it doesn't burn.
func _alive_ends() -> void:
	for s in _bits:
		if s.hframes > 1: s.visible = false
		elif s.z_index == 3: s.visible = true


func _give(c: ColorRect, F: PackedVector4Array, more: Dictionary) -> void:
	var m: ShaderMaterial = c.material
	m.set_shader_parameter("many", F.size())
	F = F.duplicate()
	F.resize(FarmData.MOST)
	m.set_shader_parameter("fires", F)
	for k in more:
		var v: Variant = more[k]
		if v is Array or v is PackedFloat32Array or v is PackedVector2Array: v.resize(FarmData.MOST)
		m.set_shader_parameter(k, v)


## What shines there at night, as Daytime.lights gives it.
static func lights(k: float) -> Array:
	var s := EndingScene.of("farmfire") as FarmScene
	if s == null or not s.visible or s._lit <= .02: return []
	return [[s.position, FarmData.LIGHT[0] * (.5 + .5 * minf(1, s._lit)), FarmData.LIGHT[1] * k * minf(1, s._lit * 1.4), null, FarmData.LIGHT[2], -1.0]]


## Small, bright, with no edge; they drift off and go out.
class Sparks extends Node2D:
	var list := PackedVector4Array()

	static func rnd(i: float) -> float: return fposmod(sin(i * 127.1 + 3.7) * 43758.5453, 1)

	func _draw() -> void:
		for n in list.size():
			var f := list[n]
			if f.w < .3: continue
			for i in 12:
				var z := Run.time / (1.1 + .7 * rnd(i + n)) + rnd(i * 3 + n)
				var c := floorf(z)
				var u := z - c
				if rnd(c * 7 + i + n) > f.w * .8: continue
				var a := TAU * rnd(c * 3 + i * 5 + n)
				var d := f.z * .62 * (1.2 + 1.3 * u)
				draw_circle(Vector2(f.x + cos(a) * d + .25 * u, f.y + sin(a) * d - .35 * u) * FarmData.PX, .024 * (1 - u * u) * FarmData.PX, Color("#ffe9a0") if u < .4 else Color("#ffab2b"))


## The fire that runs to your hands: each tuft keeps its size and travels, which is what makes it run. All of one colour first, and then all of the next, so that they melt into one.
class Tufts extends Node2D:
	var _list: Array = []      # [where, how big, which]
	static var _blob: Array[PackedVector2Array] = []

	func _init() -> void:
		if not _blob.is_empty(): return
		for n in 6:
			var p := PackedVector2Array()
			for i in 14:
				var a := i * TAU / 14
				p.append(Vector2.from_angle(a) * (1 + .2 * sin(a * 2 + n * 1.3) + .13 * sin(a * 3 + n * 2.9)))
			_blob.append(p)

	func flow(s: float, much: float, you: Vector2, was: Array) -> void:
		var had := not _list.is_empty()
		_list.clear()
		if s >= 0 and much > .01:
			var t := Run.time
			var hand := you + Vector2(0, -.15)
			for i in 4:
				var T: float = FarmData.DRAWN.from[i]
				var takes: float = FarmData.DRAWN.takes
				var e := smoothstep(T, T + 1.0, s)
				var a := smoothstep(T + takes - .35, T + takes + .75, s)
				if e <= .02 or a >= .99 or was[i] < .05: continue
				var f: Vector3 = FarmData.FIRES[i]
				var at := Vector2(f.x, f.y)
				var l := at.distance_to(hand)
				var side := (hand - at).orthogonal().normalized()
				var bend: Vector2 = at.lerp(hand, .45) + side * [.35, -.25, .15, -.4][i] * minf(1, l / 4)
				var wide: float = (.17 + .13 * f.z) * minf(1, (s - T) * 2.2) * (1 - .45 * smoothstep(T + 1.4, T + takes + .6, s)) * much
				var N := maxi(7, roundi(l / .15))
				var g := t * 19 + i * 3
				var z := floorf(g)
				for k in range(-1, N + 1):
					var v := (k + g - z) / N
					if v < a or v > e or v < 0 or v > 1: continue
					var p: Vector2 = at * (1 - v) * (1 - v) + bend * 2 * v * (1 - v) + hand * v * v + side * .09 * sin(v * l * 1.5 - t * 5 + i * 2) * sin(PI * v)
					_list.append([p, wide * (.75 + .55 * Sparks.rnd((k - z) * 3.7 + i * 50)) * (1 - .42 * v) * minf(1, (v - a) / .16 + .25) * minf(1, (e - v) / .1 + .3), int(k - z)])
				# and the rim is drawn into it, turning
				var w := minf(1, (s - T) * 2) * (1 - smoothstep(T + takes - .9, T + takes - .1, s)) * much
				for k in 12:
					var y := t * 1.5 + k / 12.0
					var u := y - floorf(y)
					_list.append([at + Vector2.from_angle(k * TAU / 12 + floorf(y) * 1.9 + u * 1.5) * f.z * .72 * (1 - u), .2 * w * minf(1, u * 4) * (.6 + .4 * u), k])
			# what you hold is fire, not a ball
			var h := smoothstep(.7, 1.7, s) * (1 - smoothstep(4.5, 5.2, s)) * much
			_list.append([hand, .27 * h, 3])
			_list.append([hand + Vector2(-.08, .06), .2 * h, 8])
		if had or not _list.is_empty(): queue_redraw()

	func _draw() -> void:
		for c: Array in FarmData.TUFT:
			for x: Array in _list:
				var r: float = x[1] * 1.25 * c[1] * FarmData.PX
				if r < .6: continue
				draw_set_transform(x[0] * FarmData.PX, Run.time * 2.2 * (1 if x[2] % 2 else -1) + x[2], Vector2.ONE * r)
				draw_colored_polygon(_blob[posmod(x[2], 6)], c[0])

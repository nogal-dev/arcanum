class_name TroubleFX
extends Node2D
## The living part of how a trouble looks, made with Godot's own particles, light and shaders (the still part, the
## marks each element leaves, is drawn by TroubleLayer until the Cartographer gives us its art):
## - the fire: flames that spread over the roof as it grows, sparks, smoke drifting with the wind, an orange light
##   that flickers over everything around, and the air shimmering with heat;
## - the roof itself chars under the fire (a shader on the zone's picture), with a glowing edge where it is burning
##   now, and keeps the scorch of a close call; ruins are charred through;
## - every hit shows what the element did: water bursts into steam and spray, sand into dust, frost into ice and
##   steam, earth into clods; what feeds the fire makes it flare;
## - once it is out, a column of steam; ruins keep embers and a thread of smoke;
## - what each element left behind stays alive for a while: drips and mist after water, frost that glitters, sand
##   the wind lifts, the haze after steam.
## Every value here is a first version, to be tuned by eye with the owner.

const WIND := Vector2(14, -6)  # the way smoke and dust drift
const SPOTS := 9  # places on the roof where flames can burn; more of them light up as the fire grows

static var SOFT: Texture2D
static var FLAME: Texture2D
static var NOISE: NoiseTexture2D

var cur := ""  # the trouble the emitters are placed for
var spots: Array = []
var sparks: CPUParticles2D
var smoke: CPUParticles2D
var steam: CPUParticles2D
var embers: CPUParticles2D
var wisps: CPUParticles2D
var light: PointLight2D
var haze: ColorRect
var after := {}  # the aftermath's living part, by element
var pic: Sprite2D
var burn := ShaderMaterial.new()
var last_puff := -1.0
var lit := 0.0  # the light's strength, eased so it never jumps


func _ready() -> void:
	_textures()
	burn.shader = preload("res://world/burn.gdshader")
	burn.set_shader_parameter("noise", NOISE)
	for i in SPOTS:
		var p := _emit({"tex": FLAME, "n": 22, "life": .85, "add": true, "z": 3, "rect": Vector2(26, 18),
			"dir": Vector2.UP, "spread": 14, "v": Vector2(26, 62), "g": Vector2(0, -50), "damp": Vector2(8, 16),
			"s": Vector2(.55, 1.05), "curve": [1.0, .25],
			"cols": [Color(1, .86, .55, .8), Color(1, .55, .16, .75), Color(.8, .22, .05, .45), Color(.3, .06, 0, 0)], "offs": [0, .3, .65, 1]})
		spots.append(p)
	sparks = _emit({"tex": SOFT, "n": 34, "life": 1.3, "add": true, "z": 3, "rect": Vector2(80, 60), "dir": Vector2.UP,
		"spread": 38, "v": Vector2(70, 170), "g": Vector2(10, -20), "damp": Vector2(20, 40), "s": Vector2(.05, .11),
		"cols": [Color(1, .95, .6, 1), Color(1, .55, .15, .9), Color(.8, .2, .05, 0)], "offs": [0, .5, 1]})
	smoke = _emit({"tex": SOFT, "n": 70, "life": 5.0, "add": false, "z": 5, "rect": Vector2(90, 70), "dir": Vector2.UP,
		"spread": 20, "v": Vector2(40, 75), "g": WIND * 2.2 + Vector2(0, -12), "damp": Vector2(4, 8), "s": Vector2(1.8, 3.0),
		"curve": [.3, 1.0], "cols": [Color(.12, .1, .1, 0), Color(.12, .1, .1, .72), Color(.24, .23, .24, .45), Color(.4, .4, .42, 0)], "offs": [0, .12, .55, 1]})
	steam = _emit({"tex": SOFT, "n": 40, "life": 3.2, "add": false, "z": 5, "rect": Vector2(90, 70), "dir": Vector2.UP,
		"spread": 25, "v": Vector2(40, 90), "g": WIND + Vector2(0, -8), "damp": Vector2(10, 18), "s": Vector2(1.2, 2.2),
		"curve": [.4, 1.0], "cols": [Color(.95, .96, .98, 0), Color(.93, .95, .97, .55), Color(.95, .96, .98, 0)], "offs": [0, .2, 1]})
	embers = _emit({"tex": SOFT, "n": 18, "life": 2.6, "add": true, "z": 3, "rect": Vector2(90, 70), "dir": Vector2.UP,
		"spread": 30, "v": Vector2(4, 18), "g": Vector2(3, -6), "s": Vector2(.05, .1),
		"cols": [Color(1, .5, .15, 0), Color(1, .55, .2, .95), Color(1, .35, .1, .6), Color(.6, .1, 0, 0)], "offs": [0, .2, .7, 1]})
	wisps = _emit({"tex": SOFT, "n": 8, "life": 5.0, "add": false, "z": 5, "rect": Vector2(60, 50), "dir": Vector2.UP,
		"spread": 15, "v": Vector2(14, 26), "g": WIND, "s": Vector2(.6, 1.0), "curve": [.4, 1.0],
		"cols": [Color(.3, .28, .28, 0), Color(.3, .28, .28, .28), Color(.45, .44, .45, 0)], "offs": [0, .3, 1]})
	# after water: drops from the eaves and a little mist; frost: glitter; sand: dust the wind lifts; steam: a haze
	after.water = _emit({"tex": SOFT, "n": 16, "life": .6, "add": false, "z": 2, "rect": Vector2(90, 4), "dir": Vector2.DOWN,
		"spread": 4, "v": Vector2(20, 40), "g": Vector2(0, 90), "s": Vector2(.06, .09),
		"cols": [Color(.6, .8, 1, 0), Color(.6, .8, 1, .9), Color(.7, .88, 1, 0)], "offs": [0, .2, 1]})
	after.mist = _emit({"tex": SOFT, "n": 10, "life": 4.0, "add": false, "z": 5, "rect": Vector2(90, 70), "dir": Vector2.UP,
		"spread": 20, "v": Vector2(10, 24), "g": WIND, "s": Vector2(1.2, 2.0), "curve": [.5, 1.0],
		"cols": [Color(.95, .96, .98, 0), Color(.95, .96, .98, .22), Color(.95, .96, .98, 0)], "offs": [0, .3, 1]})
	after.frost = _emit({"tex": SOFT, "n": 22, "life": 1.4, "add": true, "z": 3, "rect": Vector2(100, 80), "v": Vector2.ZERO,
		"s": Vector2(.05, .11), "curve": [.3, 1.0], "cols": [Color(.8, .95, 1, 0), Color(1, 1, 1, .95), Color(.8, .95, 1, 0)], "offs": [0, .5, 1]})
	after.sand = _emit({"tex": SOFT, "n": 14, "life": 3.0, "add": false, "z": 4, "rect": Vector2(110, 90), "dir": Vector2.RIGHT,
		"spread": 20, "v": Vector2(20, 45), "g": Vector2(4, -2), "s": Vector2(.5, 1.0), "curve": [.4, 1.0],
		"cols": [Color(.86, .74, .5, 0), Color(.86, .74, .5, .3), Color(.86, .74, .5, 0)], "offs": [0, .3, 1]})
	after.steam = _emit({"tex": SOFT, "n": 16, "life": 6.0, "add": false, "z": 5, "rect": Vector2(110, 90), "dir": Vector2.UP,
		"spread": 40, "v": Vector2(4, 12), "g": WIND * .5, "s": Vector2(2.0, 3.4), "curve": [.6, 1.0],
		"cols": [Color(.95, .95, .97, 0), Color(.95, .95, .97, .3), Color(.95, .95, .97, 0)], "offs": [0, .4, 1]})
	light = PointLight2D.new()
	var lt := GradientTexture2D.new()
	lt.width = 256
	lt.height = 256
	lt.fill = GradientTexture2D.FILL_RADIAL
	lt.fill_from = Vector2(.5, .5)
	lt.fill_to = Vector2(.5, 0)
	var lg := Gradient.new()
	lg.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .35), Color(1, 1, 1, 0)])
	lg.offsets = PackedFloat32Array([0, .45, 1])
	lt.gradient = lg
	light.texture = lt
	light.color = Color(1, .48, .2)
	light.blend_mode = Light2D.BLEND_MODE_ADD
	light.enabled = false
	add_child(light)
	haze = ColorRect.new()
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hm := ShaderMaterial.new()
	hm.shader = preload("res://world/heat_haze.gdshader")
	hm.set_shader_parameter("noise", NOISE)
	haze.material = hm
	haze.z_as_relative = false
	haze.z_index = 5
	haze.light_mask = 0
	haze.visible = false
	add_child(haze)


## The soft dot every particle is drawn with, a flame tongue, and the noise the char and the shimmer follow.
static func _textures() -> void:
	if SOFT != null: return
	var g := GradientTexture2D.new()
	g.width = 64
	g.height = 64
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(.5, .5)
	g.fill_to = Vector2(.5, 0)
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .5), Color(1, 1, 1, 0)])
	gr.offsets = PackedFloat32Array([0, .4, 1])
	g.gradient = gr
	SOFT = g
	# a tongue of flame: round at the bottom, narrowing to a tip, soft all round
	var img := Image.create(40, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 40:
			var fy := y / 63.0  # 0 at the tip, 1 at the base
			var half := 18.0 * pow(fy, .55) * (1.0 - smoothstep(.82, 1.0, fy) * .5)
			var dx := absf(x - 19.5) / maxf(half, .01)
			var a := clampf(1.0 - dx, 0, 1) * smoothstep(0, .25, fy) * (1.0 - smoothstep(.85, 1.0, fy))
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	FLAME = ImageTexture.create_from_image(img)
	NOISE = NoiseTexture2D.new()
	NOISE.width = 256
	NOISE.height = 256
	NOISE.seamless = true
	var n := FastNoiseLite.new()
	n.frequency = .012
	n.fractal_octaves = 4
	NOISE.noise = n


## A particle emitter from a short description (the keys are read below).
func _emit(s: Dictionary) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = s.tex
	p.amount = s.n
	p.lifetime = s.life
	p.local_coords = false
	p.emitting = false
	p.z_as_relative = false
	p.z_index = s.get("z", 3)
	p.light_mask = 0  # the fire's light falls on the ground and the people, not on flames, smoke or steam
	if s.has("rect"):
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = s.rect
	elif s.has("r"):
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = s.r
	p.direction = s.get("dir", Vector2.UP)
	p.spread = s.get("spread", 180.0)
	var v: Vector2 = s.get("v", Vector2.ZERO)
	p.initial_velocity_min = v.x
	p.initial_velocity_max = v.y
	p.gravity = s.get("g", Vector2.ZERO)
	var d: Vector2 = s.get("damp", Vector2.ZERO)
	p.damping_min = d.x
	p.damping_max = d.y
	var sc: Vector2 = s.get("s", Vector2.ONE)
	p.scale_amount_min = sc.x
	p.scale_amount_max = sc.y
	if s.has("curve"):
		var c := Curve.new()
		c.add_point(Vector2(0, s.curve[0]))
		c.add_point(Vector2(1, s.curve[1]))
		p.scale_amount_curve = c
	p.angle_min = s.get("ang", 0.0)
	p.angle_max = s.get("ang", 0.0) if not s.has("spin") else 360.0
	var gr := Gradient.new()
	gr.colors = PackedColorArray(s.cols)
	gr.offsets = PackedFloat32Array(s.offs)
	p.color_ramp = gr
	p.explosiveness = s.get("expl", 0.0)
	p.one_shot = s.get("once", false)
	if s.get("add", false):
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		p.material = m
	add_child(p)
	return p


## Put every emitter on a trouble's building (its area: x, y, width, height).
func _place(d: Dictionary) -> void:
	cur = d.id
	var a: Array = d.area
	var r := Rect2(a[0], a[1], a[2], a[3])
	var c := r.get_center()
	var half := r.size / 2
	for i in SPOTS:
		# spread over the roof, away from the edges, the same places every time
		spots[i].position = Vector2(r.position.x + r.size.x * (.14 + .72 * _hh(i + 11)), r.position.y + r.size.y * (.16 + .7 * _hh(i + 31)))
	for p in [sparks, smoke, steam, embers, after.frost, after.mist, after.steam]:
		p.position = c
		p.emission_rect_extents = half * .8
	wisps.position = c
	wisps.emission_rect_extents = half * .5
	after.sand.position = c
	after.sand.emission_rect_extents = half + Vector2(20, 20)
	after.water.position = Vector2(c.x, r.end.y + 4)
	after.water.emission_rect_extents = Vector2(half.x, 3)
	light.position = c
	light.texture_scale = maxf(r.size.x, r.size.y) * 3.2 / 256
	haze.position = r.position - Vector2(30, 140)
	haze.size = r.size + Vector2(60, 140)


func _process(dt: float) -> void:
	var d: Dictionary = {}
	for x in TroubleData.TROUBLES:
		if x.zone == Save.d.zone:
			d = x
			break
	_find_picture()
	if d.is_empty():
		for p in _all(): p.emitting = false
		light.enabled = false
		haze.visible = false
		if pic != null: pic.material = null
		return
	if d.id != cur: _place(d)
	var t: Dictionary = Run.trouble
	var mine: bool = not t.is_empty() and t.def == d
	# (the fire's flames, smoke, sparks and char are only for a fire; a scene's moving parts are TroubleScene's)
	var fire: bool = d.kind == "fire"
	var burning: bool = mine and t.after < 0 and fire
	var f: float = t.v / 100 if burning else 0.0
	var st = Troubles.state(d.id)
	var ruined: bool = Troubles.ruined(d) and not burning and fire
	var left := Troubles.aftermath_left(d.id)
	var done: bool = st != null and st.state == "done" and left > 0 and not burning and not (mine and t.after < 3) and fire

	# the fire: more of the roof catches as it grows
	var lit_spots := roundi(1 + f * (SPOTS - 1)) if burning else 0
	for i in SPOTS:
		var p: CPUParticles2D = spots[i]
		_on(p, i < lit_spots)
		p.scale_amount_max = 1.05 * (.75 + .5 * f)
	_on(sparks, burning and f > .12)
	sparks.modulate.a = clampf(f * 1.4, 0, 1)  # (CPU particles can't thin out without restarting)
	_on(smoke, burning)
	smoke.modulate.a = clampf(.35 + f, 0, 1)
	_on(steam, mine and t.after >= 0 and t.after < 3.5 and fire)
	var hot := 1.0 if st != null and st.get("razed", false) and st.get("by", "") == "fire" else .6
	_on(embers, ruined)
	embers.modulate.a = hot
	_on(wisps, ruined)
	# the light flickers with the fire; ruins keep a faint glow
	var want := (.22 + .55 * f) if burning else (.18 * hot if ruined else 0.0)
	lit = move_toward(lit, want, dt * 1.5)
	light.enabled = lit > .01
	light.energy = lit * (.85 + .15 * sin(Run.time * 13) * sin(Run.time * 7.3 + 1))
	haze.visible = burning and f > .05
	haze.material.set_shader_parameter("strength", f)

	# what the element that saved it left behind, alive while the mark lasts
	var el: String = st.el if done and st.get("el") != null else ""
	var age: float = Save.d.played - st.at if done else 0.0
	_on(after.water, el == "water")
	_on(after.mist, el == "water" and age < 120)
	_on(after.frost, el == "frost")
	_on(after.sand, el == "sand")
	_on(after.steam, el == "steam")
	for k in after: after[k].modulate.a = left

	# the char on the roof: as high as the fire got; a close call keeps its scorch; ruins are burnt through
	if pic != null and (TroubleArt.has_building(d.id) or not fire):
		# the Cartographer draws its damage states (TroubleLayer): no char painted over the picture
		pic.material = null
	elif pic != null:
		pic.material = burn
		var b := 0.0
		var glow := 0.0
		if burning:
			b = .15 + .6 * maxf(f, t.get("peak", 0.0) / 100)
			glow = 1.0
		elif ruined: b = 1.25
		elif mine and t.after >= 0: b = .15 + .6 * t.get("peak", 0.0) / 100
		elif st != null and st.state == "done": b = .7 * st.get("scar", 0.0) * left
		var a: Array = d.area
		burn.set_shader_parameter("rect", Vector4(a[0], a[1], a[2], a[3]))
		burn.set_shader_parameter("zsize", pic.texture.get_size() * pic.scale)
		burn.set_shader_parameter("burn", b)
		burn.set_shader_parameter("glow", glow * (.8 + .2 * sin(Run.time * 9)))

	# every hit shows what the element did
	if mine and t.has("fx"):
		for h in t.fx: if not d.id in ["rockslide", "cartmud", "frozenwell", "dryfield", "fogroad"]: _puff(h.el, h.help, h.at)      # (those show it themselves)
		t.fx.clear()


static func _hh(n: float) -> float:
	var v := sin(n * 12.9898) * 43758.5453
	return v - floorf(v)


## Emit or stop, keeping what is already in the air.
static func _on(p: CPUParticles2D, yes: bool) -> void:
	if p.emitting != yes: p.emitting = yes


func _all() -> Array:
	return spots + [sparks, smoke, steam, embers, wisps] + after.values()


func _find_picture() -> void:
	var w := get_parent().get_parent() as GameWorld
	var p: Sprite2D = w.zone.get_node_or_null("Picture") if w != null and w.zone != null else null
	if p != pic:
		if pic != null and is_instance_valid(pic): pic.material = null
		pic = p


## A burst where a spell hit the building: what the element does to a fire, made visible.
func _puff(el: String, help: bool, at: Vector2) -> void:
	if Run.time - last_puff < .07: return  # held forms hit every frame
	last_puff = Run.time
	var white := [Color(.95, .96, .98, 0), Color(.95, .96, .98, .7), Color(.95, .96, .98, 0)]
	var specs: Array = []
	if not help:
		# it feeds the fire: a flare of flame and sparks
		specs.append({"tex": FLAME, "n": 14, "life": .6, "add": true, "r": 18.0, "dir": Vector2.UP, "spread": 40, "v": Vector2(60, 130),
			"g": Vector2(0, -60), "s": Vector2(.8, 1.4), "curve": [1.0, .2], "cols": [Color(1, .95, .7, 1), Color(1, .5, .1, .8), Color(.6, .1, 0, 0)], "offs": [0, .4, 1]})
		specs.append({"tex": SOFT, "n": 16, "life": .9, "add": true, "r": 10.0, "spread": 180, "v": Vector2(80, 200), "damp": Vector2(60, 120),
			"s": Vector2(.05, .1), "cols": [Color(1, .95, .6, 1), Color(1, .5, .1, 0)], "offs": [0, 1]})
	else:
		match el:
			"water":
				specs.append({"tex": SOFT, "n": 14, "life": 1.4, "r": 16.0, "dir": Vector2.UP, "spread": 50, "v": Vector2(30, 80), "g": WIND,
					"damp": Vector2(20, 40), "s": Vector2(.9, 1.6), "curve": [.4, 1.0], "cols": white, "offs": [0, .2, 1]})
				specs.append({"tex": SOFT, "n": 18, "life": .5, "r": 8.0, "spread": 180, "v": Vector2(90, 200), "damp": Vector2(200, 300),
					"s": Vector2(.06, .12), "cols": [Color(.55, .78, 1, .95), Color(.7, .88, 1, 0)], "offs": [0, 1]})
			"sand":
				specs.append({"tex": SOFT, "n": 16, "life": 1.6, "r": 18.0, "spread": 180, "v": Vector2(30, 90), "g": WIND * .5, "damp": Vector2(40, 60),
					"s": Vector2(.8, 1.5), "curve": [.4, 1.0], "cols": [Color(.86, .74, .5, 0), Color(.84, .72, .48, .65), Color(.86, .74, .5, 0)], "offs": [0, .2, 1]})
				specs.append({"tex": SOFT, "n": 20, "life": .7, "r": 10.0, "spread": 180, "v": Vector2(60, 160), "damp": Vector2(150, 220),
					"s": Vector2(.05, .09), "cols": [Color(.72, .58, .34, 1), Color(.72, .58, .34, 0)], "offs": [0, 1]})
			"frost":
				specs.append({"tex": SOFT, "n": 18, "life": .8, "add": true, "r": 14.0, "spread": 180, "v": Vector2(40, 120), "damp": Vector2(120, 160),
					"s": Vector2(.06, .12), "cols": [Color(1, 1, 1, 1), Color(.7, .9, 1, 0)], "offs": [0, 1]})
				specs.append({"tex": SOFT, "n": 10, "life": 1.3, "r": 14.0, "dir": Vector2.UP, "spread": 50, "v": Vector2(20, 60), "g": WIND,
					"s": Vector2(.8, 1.3), "curve": [.4, 1.0], "cols": white, "offs": [0, .2, 1]})
			"earth":
				specs.append({"tex": SOFT, "n": 14, "life": 1.3, "r": 16.0, "spread": 180, "v": Vector2(30, 80), "damp": Vector2(50, 70),
					"s": Vector2(.7, 1.3), "curve": [.4, 1.0], "cols": [Color(.45, .34, .22, 0), Color(.42, .31, .2, .6), Color(.45, .34, .22, 0)], "offs": [0, .2, 1]})
				specs.append({"tex": SOFT, "n": 12, "life": .6, "r": 8.0, "spread": 180, "v": Vector2(80, 170), "damp": Vector2(200, 260),
					"s": Vector2(.08, .14), "cols": [Color(.3, .2, .12, 1), Color(.3, .2, .12, 0)], "offs": [0, 1]})
			_:
				# steam and anything else that helps: a white puff
				specs.append({"tex": SOFT, "n": 12, "life": 1.6, "r": 18.0, "dir": Vector2.UP, "spread": 60, "v": Vector2(20, 60), "g": WIND,
					"s": Vector2(1.0, 1.7), "curve": [.4, 1.0], "cols": white, "offs": [0, .2, 1]})
	for s in specs:
		s.z = 5
		s.once = true
		s.expl = .9
		var p := _emit(s)
		p.position = at
		p.emitting = true
		p.finished.connect(p.queue_free)

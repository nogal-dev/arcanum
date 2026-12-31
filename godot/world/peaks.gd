class_name Peaks
extends Node2D
## What a high mountain has that no other place does (v0.141, docs/zona-stormcrag.md): a drop with no ground under it, which you fall
## through down to the ledges below; bridges of rope over it; a cloud that shows you one thing or another by how high you are; and
## gusts that come down from the nest, stronger the higher you are, that push you, the creatures and your magic. The places come with
## the zone's map ("peaks", from tools/carto/gale.py), and the rules of its heights are Heights'. Numbers in PeaksData.

## Set for as long as a body moves, by whoever can go over into the drop (Heights.gate asks).
static var may_fall := false
## {} where there is none of this; if not, t: its clock, h: how high your eyes are, white: how much of the screen is only cloud.
static var w := {}
static var _soft: Texture2D

var _bridges: Node2D
var _air: Node2D
var _cloud: ColorRect
var _sea: ColorRect
var _grass: ColorRect


static func on() -> bool: return not w.is_empty()


static func lay(zone: Zone) -> void:
	w = {}
	may_fall = false
	if not zone.map.has("peaks"): return
	var m: Dictionary = zone.map.peaks
	w = {"zone": zone, "map": m, "t": 0.0, "h": Heights.along(zone, Vector2(Save.d.px, Save.d.py)), "white": 0.0, "nest": Vector2(m.nest[0], m.nest[1]), "blown": 0.0, "told": -1}
	var p := Peaks.new()
	p.name = "Peaks"
	zone.add_child(p)


# ---------------------------------------------------------------- the gusts

## Where the gust is in its round at a point: ["warn" | "blow" | "", how far through it, 0 to 1].
static func gust(p: Vector2) -> Array:
	if not on() or Nest.breath() <= 0: return ["", 0.0]
	var k := fmod(w.t - p.distance_to(w.nest) / PeaksData.SPEED, PeaksData.EVERY)
	if k < 0 or w.t < PeaksData.EVERY * .5: return ["", 0.0]
	var from := PeaksData.EVERY - PeaksData.WARN - PeaksData.BLOW
	if k < from: return ["", 0.0]
	if k < from + PeaksData.WARN: return ["warn", (k - from) / PeaksData.WARN]
	return ["blow", (k - from - PeaksData.WARN) / PeaksData.BLOW]


## Which way it blows at a point: out from the nest.
static func way(p: Vector2) -> Vector2: return w.nest.direction_to(p) if p.distance_to(w.nest) > 40 else Vector2.DOWN


## How fast it carries off whoever stands there, now; the wind itself, whether or not something shelters you.
static func force(p: Vector2) -> float:
	var g := gust(p)
	if g[0] != "blow": return 0.0
	var h := Heights.along(w.zone, p)
	if h < 0: h = float(w.map.inside[1]) + 2
	var f: float = (PeaksData.PUSH + PeaksData.PUSH_MORE * h) * sin(PI * g[1])
	f *= Nest.breath() * Nest.eases(p)
	# a village chose its place well: less of it gets there [x, y, w, h, how much]
	for q in w.map.get("lee", []): if Rect2(q[0], q[1], q[2], q[3]).has_point(p): f *= float(q[4])
	return f


## Out of the wind: something tall, or higher ground, between you and where it comes from.
static func sheltered(p: Vector2) -> bool:
	var d := way(p)
	var z: Zone = w.zone
	var h := Heights.level(z, p)
	for k in PeaksData.LEE_WALL: if Heights.level(z, p - d * k) > h and Heights.way_at(z, p) < 0: return true
	var q := PhysicsRayQueryParameters2D.create(p, p - d * PeaksData.LEE, Zone.L_MAGIC)
	q.hit_from_inside = true
	return not z.get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## A spell goes farther with the wind, and less far against it.
static func reach(p: Vector2, aim: Vector2) -> float:
	if not on(): return 0.0
	var f := force(p)
	return 0.0 if f <= 0 else PeaksData.REACH * minf(1.0, f / (PeaksData.PUSH + PeaksData.PUSH_MORE * 9)) * way(p).dot(p.direction_to(aim))


# ---------------------------------------------------------------- the cloud

static func in_cloud(p: Vector2) -> bool:
	if not on(): return false
	var h := Heights.level(w.zone, p)
	return Skies.veil() > .5 and h >= float(w.map.inside[0]) - Skies.lower() and h <= float(w.map.inside[1]) and not Chick.in_light(p)


## How near you must be for a creature to notice you, against elsewhere.
static func notices(e: Vector2) -> float: return PeaksData.NOTICES if in_cloud(e) else 1.0


## [how much you see it from below, from inside, from above], by how high your eyes are.
static func seen(h: float) -> Array:
	var lo := float(w.map.inside[0]) - Skies.lower()
	var hi := float(w.map.inside[1])
	var k := Skies.veil()
	return [k * (1 - smoothstep(lo - .8, lo, h)), k * smoothstep(lo - .8, lo, h) * (1 - smoothstep(hi + .15, hi + 1, h)), k * smoothstep(hi + .15, hi + 1, h)]


# ---------------------------------------------------------------- the drop

## You went over: through the cloud, and down onto a ledge under it. True while it lasts.
static func falling(P: Player, dt: float) -> bool:
	if not on() or not P.hop.is_empty() or Sled.busy(): return false
	if P.drop.is_empty():
		if not Heights.in_void(w.zone, P.position): return false
		if carried(P): return false
		for i in 4: Spells.release(i)
		P.drop = {"t": 0.0, "v": P.velocity.limit_length(160)}
		Sound.play("gust_warn", P.position)
	var d: Dictionary = P.drop
	d.t += dt
	P.iframes = .4
	P.kx = 0
	P.ky = 0
	var look := P.get_node("Look") as Node2D
	if d.t < PeaksData.FALL_T:
		var k: float = d.t / PeaksData.FALL_T
		P.position += d.v * dt * (1 - k)
		look.scale = Vector2.ONE * (1 - .62 * k * k)
		look.modulate.a = 1 - smoothstep(.55, 1.0, k)
		w.white = smoothstep(.45, 1.0, k)
		return true
	if not d.has("down"):
		d.down = true
		P.position = Storm.hauls(P.position) if Storm.roped() else landing(P.position)
		P.edge_t = 0.0
		P.slide = Vector2.ZERO
		w.h = Heights.along(w.zone, P.position)
	var k := minf(1.0, (d.t - PeaksData.FALL_T) / PeaksData.LAND_T)
	look.scale = Vector2.ONE * (1.7 - .7 * k * k)
	look.modulate.a = minf(1.0, k * 1.6)
	if k < 1: return true
	P.drop = {}
	look.scale = Vector2.ONE
	look.modulate.a = 1.0
	# as any long fall, but it never kills
	var share: float = HeightData.FALL[-1]
	if Storm.roped(): share = StormData.FALL
	P.land(HeightData.FALL.size() - 1, maxf(0, minf(share * P.max, P.hp - P.max * PeaksData.LEFT)))
	return false


## Whoever dashes off an edge with the wind behind goes with it, much farther than they could leap (v0.148).
static func carried(P: Player) -> bool:
	if P.iframes <= 0 or P.velocity.length() < PeaksData.LEAPS or Storm.roped() or Artifacts.steady(): return false
	var u := P.velocity.normalized()
	var by := Vector2.RIGHT
	if not Skies.flown():
		var g := gust(P.position)
		if g[0] != "blow" or force(P.position) < PeaksData.CARRIES: return false
		by = way(P.position)
	if u.dot(by) < PeaksData.BEHIND: return false
	var was := Heights.level(w.zone, P.position - u * 60)
	# (the farthest ground it can leave you on, more or less that way; if there is none, you fall where it lets go of you)
	for far in range(20, 7, -1): for a: float in [0.0, .1, -.1, .2, -.2, .3, -.3]:
		var q := P.position + u.rotated(a) * far * .5 * Heights.TILE
		if Heights.in_void(w.zone, q) or Heights.level(w.zone, q) > was + .2 or w.zone.bad_step(q, 18): continue
		if [Vector2(20, 0), Vector2(-20, 0), Vector2(0, 20), Vector2(0, -20)].any(func(o): return Heights.in_void(w.zone, q + o)): continue
		_leaps(P, q, was)
		return true
	var out := P.position + u * 6 * Heights.TILE
	if not Heights.in_void(w.zone, out) or w.zone.bad_step(out, 14): return false
	_leaps(P, out, was)
	return true
static func _leaps(P: Player, to: Vector2, was: float) -> void:
	P.hop = {"from": P.position, "to": to, "t": 0.0, "h": was, "long": P.position.distance_to(to) / PeaksData.FLIES}
	for i in 4: Spells.release(i)
	Sound.play("gust", P.position, 2, 1.3)


## Where you come out of the cloud: the ledge that is most under you.
static func landing(p: Vector2) -> Vector2:
	var best := Vector2.ZERO
	for q in w.map.lands:
		var c := Vector2(q[0], q[1])
		if best == Vector2.ZERO or absf(c.x - p.x) < absf(best.x - p.x): best = c
	return best


## A creature over the drop: nobody sees it again. (Masters and what flies don't go over: Enemy.move.)
static func gone(e: Enemy) -> void:
	Run.ring(e.x, e.y, e.r * 2.2, Color("#eef4fa"), .5)
	Run.ring(e.x, e.y, e.r * 1.2, Color("#ffffff"), .35)
	Combat.deal(e, e.hp * 3 + 10, Color("#eef4fa"), true)


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	var P := Run.P
	w.t += dt
	var falls := not P.drop.is_empty()
	if not falls: w.white = move_toward(w.white, 0.0, dt * 1.6)
	elif P.drop.has("down"): w.white = move_toward(w.white, 0.0, dt * 1.2)
	var h := Heights.along(w.zone, P.position)
	if Sled.riding(): h = Sled.eyes(h)
	if not falls and h >= 0: w.h = lerpf(w.h, h, 1 - exp(-6 * dt))
	Sound.loop("peaks_wind", "wind_loop", Nest.breath() > 0 or Storm.flown(), -14.0 + minf(12.0, w.h * 1.4) - 9.0 * (1 - Nest.breath()))
	var g := gust(P.position)
	var turn := int(w.t / PeaksData.EVERY) * 2 + (1 if g[0] == "blow" else 0)
	if g[0] != "" and w.told != turn:
		w.told = turn
		Sound.play("gust_warn" if g[0] == "warn" else "gust", P.position - way(P.position) * 300)
	w.blown = 0.0
	var f := force(P.position)
	if f > 0 and not falls and P.hop.is_empty() and not sheltered(P.position):
		w.blown = f
		var v := way(P.position) * f * 7.0 * dt
		P.kx += v.x
		P.ky += v.y
	for e: Enemy in Run.E:
		if e.hp <= 0 or e.trouble != "" or e.tier == "boss": continue
		var fe := force(e.position)
		if fe <= 0 or sheltered(e.position): continue
		var ve := way(e.position) * fe * 6.0 * dt
		e.kx += ve.x
		e.ky += ve.y


# ---------------------------------------------------------------- what is seen

func _ready() -> void:
	if _soft == null:
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0, .5, 1])
		gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, .5), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = gr
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(.5, .5)
		tex.fill_to = Vector2(1, .5)
		_soft = tex
	_grass = _pane(preload("res://world/peaks_grass.gdshader"), -9)
	_grass.material.set_shader_parameter("nest", w.nest)
	_grass.material.set_shader_parameter("speed", PeaksData.SPEED)
	_sea = _pane(preload("res://world/peaks_cloud.gdshader"), -8)
	_sea.material.set_shader_parameter("sea", 1.0)
	_bridges = _layer(-7, _draw_bridges)
	_air = _layer(4, _draw_air)
	_cloud = _pane(preload("res://world/peaks_cloud.gdshader"), 5)
	_cloud.material.set_shader_parameter("sees", PeaksData.SEES)
	_process(0.0)


func _pane(sh: Shader, z: int) -> ColorRect:
	var c := ColorRect.new()
	c.z_as_relative = false
	c.z_index = z
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("mask", load(w.map.cloud))
	m.set_shader_parameter("zone", w.zone.size)
	c.material = m
	add_child(c)
	return c


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


## What the screen shows, in the world. (A deed's picture may be of somewhere else, but none is taken up here yet.)
func _box() -> Rect2:
	var v := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	return v.grow(60)


var _eye := []

func _process(_dt: float) -> void:
	if not on() or w.zone != get_parent() or Run.P == null: return
	var b := _box()
	var s := seen(w.h)
	var eye := Run.P.position
	# (while the bird opens the cloud, it is seen from where the view is, not from where you stand)
	if Storm.glancing(): eye += Storm.look_away()
	if Chick.on() and Chick.w.show >= 0:
		eye += Chick.w.look
		s = seen(Heights.level(w.zone, eye))
	if _eye.is_empty() or not Chick.on() or Chick.w.show < 0 and Chick.w.look == Vector2.ZERO: _eye = [s[0], s[1], s[2]]
	else: for i in 3: _eye[i] = lerpf(_eye[i], s[i], 1 - exp(-4 * _dt))
	s = _eye
	var front := fmod(w.t, PeaksData.EVERY) - (PeaksData.EVERY - PeaksData.WARN - PeaksData.BLOW)
	# (the last one goes on down the mountain after the next has begun to be counted)
	if Nest.breath() <= 0: front = -9.0
	elif front < 0: front += PeaksData.EVERY if w.t > PeaksData.EVERY else -9.0
	for c: ColorRect in [_grass, _sea, _cloud]:
		c.position = b.position
		c.size = b.size
		c.material.set_shader_parameter("from", b.position)
		c.material.set_shader_parameter("size", b.size)
	_grass.material.set_shader_parameter("front", front)
	_sea.visible = s[2] > 0
	for c: ColorRect in [_sea, _cloud]:
		c.material.set_shader_parameter("above", s[2])
		c.material.set_shader_parameter("cam", b.get_center())
	_cloud.material.set_shader_parameter("below", s[0])
	_cloud.material.set_shader_parameter("inside_", s[1])
	_cloud.material.set_shader_parameter("you", eye)
	_cloud.material.set_shader_parameter("white", w.white)
	_cloud.material.set_shader_parameter("sees", PeaksData.SEES * Skies.thicker() * Sled.sees())
	Chick.clears(_cloud.material)
	_bridges.queue_redraw()
	_air.queue_redraw()


## Boards on two ropes, that sway by themselves, more when it blows, and give under your feet.
func _draw_bridges() -> void:
	var seen_ := _box()
	for i in w.map.bridges.size():
		var q: Array = w.map.bridges[i]
		var a := Vector2(q[0], q[1])
		var z := Vector2(q[2], q[3])
		if not seen_.intersects(Rect2(a, Vector2.ZERO).expand(z).grow(60)): continue
		var d := a.direction_to(z)
		var n := d.orthogonal()
		var L := a.distance_to(z)
		var half := float(q[4]) / 2
		var mid := (a + z) / 2
		var f := force(mid) / 200.0
		var on_it := clampf((Run.P.position - a).dot(d), -999, L + 999) if absf((Run.P.position - a).dot(n)) < half else -999.0
		var at := func(u: float, side: float) -> Vector2:
			var k := 4 * u / L * (1 - u / L)
			var s := sin(w.t * 1.7 + i * 2 + u * .014) * (1.6 + 4.5 * f) * k
			return a + d * u + n * (side + s)
		var dip := func(u: float) -> float: return exp(-pow((u - on_it) / 34.0, 2)) if on_it > -50 else 0.0
		# its shadow, only where there is rock to fall on
		var laid := Kite.laid(i)      # (one of them has been down for years: world/kite.gd)
		var boards := int(L / 11.5)
		for j in boards:
			var u := (j + .5) * L / boards
			if laid <= 1 - u / L and laid < 1: continue
			var c := Color(PeaksData.WOOD[(j * 7 + i) % 4]).darkened(.24 * dip.call(u) + .05 * ((j * 5) % 3))
			var w_ := half - 5 + ((j * 13) % 5) * .7
			var t := (((j * 11) % 7) - 3) * .012
			# (turned rectangles: a polygon of its own for each board cost more than all the rest of the mountain)
			var m: Vector2 = at.call(u, 0.0)
			_bridges.draw_set_transform(m, n.angle() + t)
			_bridges.draw_rect(Rect2(-w_, -4.6, w_ * 2, 9.2), Color("#2c2117"))
			_bridges.draw_rect(Rect2(-w_ * .97, -3.6, w_ * 1.94, 7.2), c)
			_bridges.draw_rect(Rect2(-w_ * .92, -1.8, w_ * 1.84, 1.0), c.lightened(.16))
		_bridges.draw_set_transform(Vector2.ZERO)
		for side in [-1, 1]:
			var rope := PackedVector2Array()
			for k in 25: rope.append(at.call(L * k / 24.0, side * (half + 1.5)))
			if laid >= 0:
				_bridges.draw_polyline(rope, Color("#33281a"), 5.0, true)
				_bridges.draw_polyline(rope, Color("#b59a68"), 2.8, true)
			for k in range(1, int(L / 27) if laid >= 1 else 0):
				var u := k * 27.0
				var p: Vector2 = at.call(u, side * (half + 1.5))
				var fly: Vector2 = (way(p) * (3 + 11 * f) + n * side * 7 + Vector2(sin(w.t * 5 + k), cos(w.t * 4 + k * 2)) * (1 + 2 * f))
				# (steady to the east once she is free; and with no wind left, they hang)
				if Skies.flown(): fly = Vector2(SkiesData.EAST, 0) + n * side * 6 + Vector2(sin(w.t * 6 + k), cos(w.t * 5 + k * 2)) * 1.8
				elif Skies.still(): fly = n * side * 5
				if absf(fly.dot(n)) > 1.5: _bridges.draw_colored_polygon(PackedVector2Array([p - d * 4, p + d * 4, p + fly]), Color(PeaksData.FLAGS[(k + i) % 5]))
			for end in [a - d * 5, z + d * 5]:
				var p: Vector2 = end + n * side * (half + 2)
				_bridges.draw_circle(p + Vector2(3, 3), 6.5, Color(0, 0, 0, .3), true, -1, true)
				_bridges.draw_circle(p, 6.5, Color("#33281a"), true, -1, true)
				_bridges.draw_circle(p, 5, Color("#7d5c38"), true, -1, true)
				_bridges.draw_circle(p, 2.6, Color("#a07c50"), true, -1, true)


## The gust: a few faint lines that gather, and then the wind itself, with what it carries: leaves below, snow at the top.
func _draw_air() -> void:
	var b := _box().grow(160)
	var cell := 150.0
	var turn := int(w.t / PeaksData.EVERY)
	for y in range(floori(b.position.y / cell), ceili(b.end.y / cell)):
		for x in range(floori(b.position.x / cell), ceili(b.end.x / cell)):
			var r := RandomNumberGenerator.new()
			r.seed = hash([x, y, turn])
			var p := Vector2(x + r.randf(), y + r.randf()) * cell
			var g := gust(p)
			if g[0] == "": continue
			var h := Heights.along(w.zone, p)
			if h < 0: h = w.h
			var strong := .35 + .65 * h / 9.0
			var d := way(p)
			var n := d.orthogonal()
			var blow: bool = g[0] == "blow"
			var u: float = g[1]
			var run := (u * 620 - 200) if blow else (u * 90 - 40)
			var long := (150.0 + r.randf() * 130) * strong if blow else 46.0 + r.randf() * 40
			var a := sin(PI * u) * (.5 if blow else .3) * strong
			var pts := PackedVector2Array()
			var cols := PackedColorArray()
			for k in 9:
				var v := k / 8.0
				pts.append(p + d * (run - long * (1 - v)) + n * sin(v * 5 + r.randf() * .2 + x) * 5)
				cols.append(Color(1, 1, 1, a * sin(PI * v * .9)))
			_air.draw_polyline_colors(pts, cols, 2.2 if blow else 1.5, true)
			if not blow: continue
			for k in 2:
				var c := p + d * (run * (1.1 + .3 * k) + r.randf() * 120) + n * ((r.randf() - .5) * 120 + sin(u * 9 + k * 2) * 12)
				if h > 7.5: _air.draw_texture_rect(_soft, Rect2(c - Vector2(5, 5), Vector2(10, 10)), false, Color(1, 1, 1, a * 1.7))
				elif h < 3:
					var t := u * 14 + k
					var q := Vector2(4.5, 0).rotated(t)
					var o := Vector2(0, 2.6 * absf(cos(t * 1.3)) + 1.2).rotated(t)
					_air.draw_colored_polygon(PackedVector2Array([c - q, c + o, c + q, c - o]), Color(.80, .62, .24, minf(1.0, a * 2.4)))

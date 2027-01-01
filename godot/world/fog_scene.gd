class_name FogScene
extends EndingScene
## Odo's caravan lost in the fog (v0.207), with an ending for each element. The fog is painted live (fog.gdshader) from how thick it is square by square: as the drawing of each
## ending says, second by second, or as the trouble's bar does. The caravan is the game's own: it waits in the grass, and goes back onto the road as soon as they can see it. What each
## element does over the fog is a film of its own, that goes with the one under it.

var _top: SlideFilm
var _top_pic: Sprite2D
var _fog: ColorRect
var _mat: ShaderMaterial
var _had := PackedFloat32Array()      # how thick it is, square by square, as it is seen
var _tex: Array[ImageTexture] = []
var _beat := 0.0                      # the thickness goes ten times a second, and the picture from one to the next
var _grid: Array = []                 # [wide, high, how many, step, x, y]
var _tint := {"dark": FogData.DARK, "pale": FogData.PALE, "smooth": 0.0, "dust": 0.0, "roll": 0.0, "pull": 0.0, "see": FogData.SEE}
var _left := 1.0                      # how much is left of it once they are out
var _cart := {}                       # {cart, mule, shafts: [the one on the ground, the one seen through the fog]}
var _off := {}                        # from where it stood to where the next ending begins
var _rolled := 0.0
var _body: StaticBody2D
var _guard: StaticBody2D
var _live: Array[Sprite2D] = []
var _threads: Threads
var _alone := false                   # the mule is gone (you were not here)


func _init() -> void: q = FogData.SCENE


func setup(d: Dictionary) -> void:
	_grid = thick("absorber").grid
	_had.resize(_grid[0] * _grid[1])
	for n: String in ["mule", "shafts", "cart"]:
		var two: Array[Sprite2D] = []
		for z in [3, 7]:
			var s := _sprite(load("res://assets/fog/%s.webp" % n), z)
			s.hframes = 1 if n == "shafts" else 4
			s.vframes = 2 if n == "mule" else 1
			if n == "shafts": s.offset.x = -(FogData.HINGE + .05) * FogData.PX
			two.append(s)
		_cart[n] = two
	_fog = ColorRect.new()
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fog.z_index = 6
	_fog.z_as_relative = false
	var step: float = _grid[3]
	var at := Vector2(_grid[4] - step / 2, _grid[5] - step / 2)
	_fog.position = at * FogData.PX
	_fog.size = Vector2(_grid[0], _grid[1]) * step * FogData.PX
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://world/fog.gdshader")
	_mat.set_shader_parameter("from", at)
	_mat.set_shader_parameter("size", Vector2(_grid[0], _grid[1]) * step)
	_fog.material = _mat
	add_child(_fog)
	_threads = Threads.new()
	_threads.z_index = 7
	_threads.z_as_relative = false
	add_child(_threads)
	super(d)
	var st = Troubles.state(def.id)
	if st != null and st.state == "done": _left = clampf(1 - (Save.d.played - st.at) / FogData.LIFTS, 0, 1)
	_alone = st != null and st.state == "lost"
	for i in 2: _tex.append(ImageTexture.create_from_image(_picture()))
	_mat.set_shader_parameter("was", _tex[0])
	_mat.set_shader_parameter("now", _tex[1])
	for i in 2: _next(1.0)
	_stand(0.0)


func _exit_tree() -> void:
	super()
	if _top != null: _top.close()


## How thick the fog is in an ending: {grid, bytes}, one square after another, ten times a second.
static var _thick := {}
static func thick(e: String) -> Dictionary:
	if not _thick.has(e):
		var f := FileAccess.open("res://assets/fog/%s.thick.frames" % e, FileAccess.READ)
		var g: Array = JSON.parse_string(f.get_line())
		for i in 3: g[i] = int(g[i])
		_thick[e] = {"grid": g, "bytes": f.get_buffer(g[0] * g[1] * g[2])}
	return _thick[e]


func _process(dt: float) -> void:
	super(dt)
	_beat += dt * 10
	if _beat >= 1:
		_beat = minf(_beat - 1, .99)
		_next(.5)
	_mat.set_shader_parameter("between", _beat)
	_mat.set_shader_parameter("you", (Run.P.position - position) / TroubleArt.TILE)
	var st = Troubles.state(def.id)
	if _film == null and st != null and st.state == "done": _left = maxf(0, _left - dt / FogData.LIFTS)
	elif st == null or st.state != "done": _left = 1.0
	_fog.visible = not (_look != "antes" and _film == null and _left <= 0)
	_stand(dt)
	_burn()
	for s in _bits: if s.z_index == 7: s.modulate.a = _left


# ---------------------------------------------------------------- the fog

func _picture() -> Image:
	var b := PackedByteArray()
	b.resize(_had.size())
	for i in _had.size(): b[i] = int(clampf(_had[i] * 127.5, 0, 255))
	return Image.create_from_data(_grid[0], _grid[1], false, Image.FORMAT_R8, b)


## A tenth of a second more.
func _next(k: float) -> void:
	var v := 0.0
	var t: Dictionary = Run.trouble
	var was := _had.duplicate()
	if _look in ["antes", "peor"]:
		v = FogData.FOUND + FogData.MORE * (1.0 if _look == "peor" else clampf((t.v - 50) / 50, -.3, 1) if not t.is_empty() and t.def == def and t.after < 0 else 0.0)
		for i in _had.size(): _had[i] = lerpf(_had[i], v, k if k >= 1 else .25)
	elif _look == "absorber":
		var you := (Run.P.position - position) / TroubleArt.TILE
		var s := _now()
		var i := 0
		for y: int in _grid[1]:
			for x: int in _grid[0]:
				var first: float = FogData.DRAWN.first + FogData.DRAWN.near * maxf(0, FogData.DRAWN.far - you.distance_to(Vector2(_grid[4] + x * _grid[3], _grid[5] + y * _grid[3])))
				_had[i] = lerpf(_had[i], FogData.FOUND * (1 - smoothstep(first - .25, first + .75, s)) * _left, k)
				i += 1
	else:
		var T := thick(_look)
		var n: int = _grid[0] * _grid[1]
		var from: int = clampi(roundi(_now() * 10) + 1, 0, T.grid[2] - 1) * n
		var B: PackedByteArray = T.bytes
		for i in n: _had[i] = lerpf(_had[i], B[from + i] / 127.5 * _left, k)
	if not _tex.is_empty():
		var old: ImageTexture = _tex[0]
		_tex[0] = _tex[1]
		_tex[1] = old
		_tex[1].update(_picture())
		_mat.set_shader_parameter("was", _tex[0])
		_mat.set_shader_parameter("now", _tex[1])
	# and its colour
	var to: Dictionary = FogData.TINT.get(_look, {})
	var u := smoothstep(to.over[0], to.over[1], _now()) if not to.is_empty() else 1.0
	for key: String in _tint:
		var plain: Variant = {"dark": FogData.DARK, "pale": FogData.PALE, "see": FogData.SEE}.get(key, 0.0)
		_tint[key] = lerp(_tint[key], lerp(plain, to.get(key, plain), u), .25 if k < 1 else 1.0)
		if key != "see": _mat.set_shader_parameter(key + "_" if key == "smooth" else key, _tint[key])


## The moment of the ending that is being seen.
func _now() -> float: return _film.at / _film.fps if _film != null else info(_look).get("secs", 0.0)


## How thick it is there (squares from the middle).
func cover(p: Vector2) -> float:
	var x := clampi(roundi((p.x - _grid[4]) / _grid[3]), 0, _grid[0] - 1)
	var y := clampi(roundi((p.y - _grid[5]) / _grid[3]), 0, _grid[1] - 1)
	return _had[y * _grid[0] + x]


# ---------------------------------------------------------------- over the fog

func _begin(e: String) -> void:
	_drop_top()
	for n in _cart: _off[n] = [_cart[n][0].position, _cart[n][0].rotation]
	super(e)
	for n in _off: if n != "shafts": _off[n] = [_off[n][0] - _place(n)[0], angle_difference(_place(n)[1], _off[n][1])]
	if _film == null or not info(e).get("top", false): return
	_top = SlideFilm.new()
	_top.open(e + "-top", "fog")
	_top_pic = _sprite(_top.tex, 7)
	_top_pic.position = _pic.position


func _run(dt: float, w: Array) -> void:
	super(dt, w)
	if _film == null: _drop_top()
	elif _top != null: _top.show(_film.at / _film.fps + .001)


## What is over the fog melts away.
func _drop_top() -> void:
	if _top == null: return
	_top.close()
	_top = null
	create_tween().tween_property(_top_pic, "modulate:a", 0.0, FogData.SCENE.fade)
	get_tree().create_timer(FogData.SCENE.fade + .05).timeout.connect(_top_pic.queue_free)
	_top_pic = null


func _goes(from: float, until: float) -> void:
	if _look == "absorber": _threads.fall(from, until)


## The flames and the ball of light go on by themselves while it is all still fresh.
func _burn() -> void:
	var fresh := Troubles.aftermath_left(def.id) if visible and _film == null and _look in ["fuego", "rayo"] else 0.0
	if fresh <= 0:
		for s in _live: s.queue_free()
		_live.clear()
		if _look == "rayo" and _film == null: for s in _bits: s.visible = false
		return
	if _live.is_empty():
		for p: Vector2 in FogData.FLAMES if _look == "fuego" else [FogData.BALL]:
			var s := _sprite(load("res://assets/fog/%s.webp" % ("flame" if _look == "fuego" else "ball")), 3 if _look == "fuego" else 7)
			s.hframes = 4 if _look == "fuego" else 6
			s.vframes = 4
			s.position = p * FogData.PX
			s.flip_h = _look == "fuego" and _live.size() % 2 == 1
			_live.append(s)
	for i in _live.size():
		_live[i].frame = (int(Run.time * q.live) + i * 5) % (_live[i].hframes * _live[i].vframes)
		_live[i].modulate.a = minf(1, fresh * 2)
	if _look == "rayo": for s in _bits: s.modulate.a = minf(1, fresh * 2)


## What shines there at night, as Daytime.lights gives it.
static func lights(k: float) -> Array:
	var s := EndingScene.of("fogroad") as FogScene
	if s == null: return []
	var ball := s._look == "rayo"
	return s._live.map(func(l): return [s.to_global(l.position), 300.0 if ball else 130.0, .9 * k * l.modulate.a, null, Color("#ffe890") if ball else Color("#ff9a4a"), -1.0])


# ---------------------------------------------------------------- the caravan

## Where the cart or the mule is now, without what it still carries from before: [place, turn].
func _place(n: String) -> Array:
	var J: Dictionary = info("acero" if _look in ["antes", "peor"] else _look)
	var at := 0.0 if _look in ["antes", "peor"] else _now() * 20
	var a: Array = J[n][clampi(int(at), 0, J[n].size() - 1)]
	var b: Array = J[n][clampi(int(at) + 1, 0, J[n].size() - 1)]
	var u := at - int(at)
	return [Vector2(a[0], a[1]).lerp(Vector2(b[0], b[1]), u) * FogData.PX, lerp_angle(a[2], b[2], u) if a.size() > 2 else 0.0]


## Is there any fog over the road?
static func hides() -> bool:
	if Run.zone == null or Run.zone.id != "crag": return false
	var s := EndingScene.of("fogroad") as FogScene
	return s != null and s.visible and s._fog.visible


## Where the cart is, in the world.
static func cart_at() -> Vector2:
	var s := EndingScene.of("fogroad") as FogScene
	return s.to_global(s._cart.cart[0].position) if s != null else Vector2(5730, 9280)


func _stand(dt: float) -> void:
	var see: float = _tint.see * smoothstep(.15, .5, cover((_cart.cart[0] as Sprite2D).position / FogData.PX))
	var was: Vector2 = (_cart.cart[0] as Sprite2D).position
	for n: String in ["mule", "cart"]:
		var at := _place(n)
		if _off.has(n):
			_off[n][0] = (_off[n][0] as Vector2).move_toward(Vector2.ZERO, dt * 1.3 * FogData.PX)
			_off[n][1] = move_toward(_off[n][1], 0, dt * .6)
			at = [at[0] + _off[n][0], at[1] + _off[n][1]]
		for s: Sprite2D in _cart[n]:
			s.position = at[0]
			s.rotation = at[1]
	var c: Sprite2D = _cart.cart[0]
	var m: Sprite2D = _cart.mule[0]
	_rolled += was.distance_to(c.position) / FogData.PX if dt > 0 else 0.0
	var hinge := c.position + Vector2.from_angle(c.rotation) * FogData.HINGE * FogData.PX
	for i in 2:
		_cart.shafts[i].position = hinge
		_cart.shafts[i].rotation = hinge.angle_to_point(m.position)
		_cart.cart[i].frame = int(_rolled / .0425) % 4
		_cart.mule[i].frame = int(_rolled * 6.5) % 8
		for n in _cart:
			_cart[n][i].visible = (i == 0 or see > .01) and not (_alone and n != "cart" and _look != "antes")
			if i == 1: _cart[n][i].modulate.a = see
	_feet(c, m)


## The cart and the mule stop your feet, and so does what guards the edge.
func _feet(c: Sprite2D, m: Sprite2D) -> void:
	if _body == null:
		_body = _solid()
		for z: Vector2 in [FogData.CART, FogData.MULE]:
			var s := CollisionShape2D.new()
			s.shape = RectangleShape2D.new()
			s.shape.size = z * FogData.PX
			_body.add_child(s)
	for i in 2:
		var s: CollisionShape2D = _body.get_child(i)
		s.position = [c, m][i].position
		s.rotation = [c, m][i].rotation
		s.disabled = not visible or not [c, m][i].visible
	var there: bool = visible and _look in FogData.GUARDS and _film == null
	if there == (_guard != null): return
	if not there:
		_guard.queue_free()
		_guard = null
		return
	_guard = _solid()
	for i in FogData.EDGE.size() - 1:
		var a: Vector2 = FogData.EDGE[i]
		var b: Vector2 = FogData.EDGE[i + 1]
		var s := CollisionShape2D.new()
		s.shape = CapsuleShape2D.new()
		s.shape.radius = .16 * FogData.PX
		s.shape.height = (a.distance_to(b) + .32) * FogData.PX
		s.position = (a + b) / 2 * FogData.PX
		s.rotation = a.angle_to_point(b) + PI / 2
		_guard.add_child(s)


func _solid() -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_mask = 0
	b.collision_layer = Zone.L_WALK
	add_child(b)
	return b


## Odo walks at the mule's side; once they are out, he goes back to where he always stands.
static var _odo := Vector2.INF
static func home(id: String) -> Variant:
	if id != "odo" or Run.zone == null or Run.zone.id != "crag": return null
	var s := EndingScene.of("fogroad") as FogScene
	if s == null or not s.visible or not s._cart.cart[0].is_inside_tree():
		_odo = Vector2.INF
		return null
	var st = Troubles.state("fogroad")
	var out: bool = s._film == null and st != null
	var to := (s._place("odo")[0] as Vector2) / FogData.PX * TroubleArt.TILE + s.position
	if out:
		if _odo == Vector2.INF: return null
		to = s._stays
	_odo = to if _odo == Vector2.INF else _odo.move_toward(to, 2.4 * TroubleArt.TILE * s.get_process_delta_time())
	if out and _odo == to: _odo = Vector2.INF
	return to if _odo == Vector2.INF else _odo


var _stays: Vector2:      # where he always stands
	get:
		for n in Run.zone.def.npcs: if n.id == "odo": return Vector2(n.x, n.y)
		return position


## The fog drawn out, in soft threads that run to your hands.
class Threads extends Node2D:
	var list: Array = []      # {from, t, side, w}
	var _owed := 0.0

	func fall(from: float, until: float) -> void:
		if from > FogData.DRAWN.until: return
		_owed += (until - from) * 22
		var you := to_local(Run.P.position)
		while _owed >= 1:
			_owed -= 1
			# (the furthest first)
			var far := lerpf(FogData.DRAWN.far, 1.5, clampf(from / FogData.DRAWN.until, 0, 1)) + randf_range(-.8, .8)
			list.append({"from": you + Vector2.from_angle(randf() * TAU) * Vector2(1, .75) * far * FogData.PX, "t": 0.0, "side": randf_range(-.34, .34), "w": randf_range(.1, .2) * FogData.PX})

	func _process(dt: float) -> void:
		if list.is_empty(): return
		for x in list: x.t += dt / 1.15
		list = list.filter(func(x): return x.t < 1)
		queue_redraw()

	func _draw() -> void:
		var to := to_local(Run.P.position + Vector2(0, -8))
		for m: Array in [[1.7, Color(.71, .765, .8, .30)], [1.05, Color(.875, .905, .92, .42)], [.45, Color(1, 1, 1, .5)]]:
			for x in list:
				var u := smoothstep(0, 1, x.t)
				var a := maxf(0, u - .5)
				var b := minf(1, u + .08)
				var L := PackedVector2Array()
				var R := PackedVector2Array()
				var d: Vector2 = to - x.from
				for i in 15:
					var k := i / 14.0
					var v := lerpf(a, b, k)
					var p: Vector2 = x.from + d * v + d.orthogonal() * x.side * sin(v * PI) + d.orthogonal().normalized() * sin(v * 9 + x.t * 7 + x.side * 20) * 5 * sin(v * PI)
					var w: float = x.w * m[0] * pow(k, 1.3) * sqrt(maxf(0, 1 - pow(k, 8))) * minf(1, x.t * 5) * (1.25 - v)
					var n := d.orthogonal().normalized() * (w + .4)
					L.append(p + n)
					R.append(p - n)
				R.reverse()
				L.append_array(R)
				if Geometry2D.triangulate_polygon(L).size() > 0: draw_colored_polygon(L, m[1])

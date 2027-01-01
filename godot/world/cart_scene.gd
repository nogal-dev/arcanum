class_name CartScene
extends TroubleScene
## Corbin's cart in the mud (v0.203), in the Cartographer's drawings, as SlideScene does with the rockslide: each element has an ending of its own (SlideFilm), which
## goes on a stretch with every spell and to its end once the cart is free; then the cart and the mule are the game's, and go off along the road. Left alone it
## sinks little by little. Between one thing and the next it is a cart that takes marks (HitMarks). It decides nothing: Troubles does.

var _look := ""                  # the ending that is shown or laid ("antes": only the mud; "blando": the mud, with nobody in it)
var _level := -1
var _film: SlideFilm
var _pic: Sprite2D
var _t := 0.0                    # where the film is, and how far it may go
var _to := 0.0
var _stir := 0.0
var _wait := 0.0                 # the marks go first
var _bits: Array[Sprite2D] = []  # what is laid now
var _old: Array[Sprite2D] = []   # what was there, going
var _gone := 1.0
var _cart: Sprite2D              # the ones that go along the road
var _mule: Sprite2D
var _way: Curve2D
var _along := -1.0               # how far the mule has gone, or -1
var _pace := 0.0
var _alone := false              # she goes without the cart
var _call := 0.0                 # seconds until she is back, after bolting
var _cut := -1.0                 # seconds since the cart was lost, until she is cut loose
var _side := ""                  # the last thing done to it that counts: "help" or "harm"
var _was := [0.0, 0.0]
var _since := [0.0, 0.0]
var _iced := false               # it has been frozen hard
var _drops: Drops


func setup(d: Dictionary) -> void:
	def = d
	position = Vector2(d.x, d.y)
	scale = Vector2.ONE * TroubleArt.TILE / CartData.PX
	add_to_group("marked")
	_pic = _sprite(null, 3)
	_pic.visible = false
	_cart = _strip("roll", 4)
	_mule = _strip("trot", 8)
	_drops = Drops.new()
	_drops.z_index = 5
	_drops.z_as_relative = false
	add_child(_drops)
	_way = Curve2D.new()
	var R := CartData.ROAD
	for i in R.size():
		var k: Vector2 = (R[mini(i + 1, R.size() - 1)] - R[maxi(i - 1, 0)]) / 6
		if i == 0: k = Vector2.from_angle(CartData.LEAN) * .4
		_way.add_point(R[i] * CartData.PX, -k * CartData.PX, k * CartData.PX)
	var w := _wanted()
	_lay(w[0] if w[2] else "antes")


func _exit_tree() -> void:
	if _film != null: _film.close()


## What it should look like: [which ending, how far along it (0 to 1), is it over].
func _wanted() -> Array:
	var t: Dictionary = Run.trouble
	var st = Troubles.state(def.id)
	if not t.is_empty() and t.def == def and t.after < 0:
		var help := 0.0
		var harm := 0.0
		var best := ""
		var worst := ""
		for el in t.did:
			if t.did[el] > 0:
				help += t.did[el]
				if CartData.CLEAR.has(el) or SlideScene.drawn_out(t, el): if t.did[el] > t.did.get(best, 0.0): best = el
			else:
				harm -= t.did[el]
				if CartData.WORSE.has(el) and t.did[el] < t.did.get(worst, 0.0): worst = el
		for i in 2:
			var d: float = [help, harm][i] - _was[i]
			if d > .01:
				_since[i] += d
				_since[1 - i] = 0.0
			_was[i] = [help, harm][i]
			if _since[i] >= CartData.TURN[["help", "harm"][i]] and [best, worst][i] != "": _side = ["help", "harm"][i]
		if t.state == "frozen": _iced = true
		if [best, worst][int(_side == "harm")] == "": _side = ["harm", "help"][int(_side == "harm")] if best + worst != "" else ""      # (what one element had done, it has undone)
		# (made with the book, the pond fills up at once; only the loss takes the cart under)
		if _side == "harm": return [CartData.WORSE[worst], maxf(.97 if Troubles.whole(t, worst) and t.v < 100 else 0.0, clampf((t.v - 55) / 45, 0, 1)), false]
		# (the ice it was on has been thawed)
		if _side == "help" and best == "frost" and t.state == "frozen": return ["hielo", 1.0, false]      # (frozen hard, all of it)
		if _side == "help" and best != "" and not (best == "frost" and _iced and t.state == ""): return [ending(best, SlideScene.drawn_out(t, best)), clampf(1 - t.v / maxf(1, t.peak), 0, 1), false]
		return ["antes", 0.0, false]
	_side = ""
	_iced = false
	_was = [0.0, 0.0]
	_since = [0.0, 0.0]
	if st != null and st.state == "done":
		var e := ending(st.get("el", "earth"), st.get("out", false)) if st.get("pair", "") == "" else str(st.pair)
		return [CartData.AFTER.get(e, e) if Troubles.aftermath_left(def.id) <= 0 else e, 1.0, true]
	if st != null and st.state == "lost" and Troubles.ruined(def):
		return ["quemado" if st.get("look", "") == "overdone" else CartData.WORSE.get(st.get("by", ""), "hundido"), 1.0, true]
	return ["antes", 0.0, true]


static func ending(el: String, out := false) -> String: return "absorber" if out else CartData.CLEAR.get(el, "tierra")


func _process(dt: float) -> void:
	visible = not Spill.has_had(def)
	if _marks != null and _marks.busy(): _marks.tick(dt)
	var w := _wanted()
	if _call > 0: _come_back(dt)
	elif _look != w[0] and (w[2] or _goal(w) > 0 or w[0] == "antes") and (_film == null or _wait <= 0): _begin(w[0])
	elif _film != null: _run(dt, w)
	elif _look == "antes" and _along < 0: _sink()
	if _marks != null and not _bits.is_empty():
		for p in _marks.parts:
			p.s.position = p.s.get_meta("home") + p.out[0]
			p.s.rotation = p.out[1]
			p.s.scale = Vector2.ONE * p.out[2]
	if _gone < 1:
		_gone = minf(1, _gone + dt / CartData.FADE)
		for s in _old: s.modulate.a = 1 - _gone
		if _gone >= 1:
			for s in _old: s.queue_free()
			_old.clear()
	if _cut >= 0:
		_cut += dt
		if _cut >= CartData.LOOSE: _cut_loose()
	if _along >= 0: _go(dt)


func on_its_way() -> bool:
	var w := _wanted()
	return _look != w[0] or _film != null and _t < minf(_goal(w), _film.secs) - .02


func _goal(w: Array) -> float:
	if w[2]: return INF
	if CartData.SINKS.has(w[0]): return lerpf(CartData.SINKS[w[0]], 9.0 if w[1] >= 1 else _secs(w[0]), w[1])
	var at: Array = CartData.WAITS.get(w[0], [])
	var i := int(w[1] * (at.size() + 1)) - 1
	if _side == "help" and _look in CartData.WORSE.values(): i = maxi(i, 0)      # (any help shows, on what had been made worse)
	return at[mini(i, at.size() - 1)] if i >= 0 and not at.is_empty() else 0.0


static func _secs(e: String) -> float: return info(e).secs


static var _info := {}
static func info(e: String) -> Dictionary:
	if not _info.has(e): _info[e] = JSON.parse_string(FileAccess.get_file_as_string("res://assets/cart/%s.json" % e))
	return _info[e]


func _begin(e: String) -> void:
	var had := _look
	# she had bolted, and there is work for her: she is called back first
	if had == "rayo" and not e in ["rayo", "quemado", "hundido"] and _call == 0:
		_call = (CartData.CALLED / CartData.TROTS) + CartData.TURN_ROUND
		_along = -1.0
		return
	_call = 0.0
	_mule.visible = false
	var same := _film == null and had == "antes"
	var marked: bool = _marks != null and not _marks.list.is_empty() and same
	if marked: _marks.wipe()
	_wait = .2 if marked else 0.0
	if not same or _level > 0 or e == "hundido": _leave_old()
	if _film != null: _film.close()
	_film = null
	_pic.visible = false
	_look = e
	_along = -1.0
	_cart.visible = false
	_cut = 0.0 if e in ["hundido", "agua", "vapor"] and Troubles.state(def.id) != null else -1.0
	if e in ["antes", "blando", "hundido"]:
		_lay(e)
		return
	_film = SlideFilm.new()
	_film.open(e, "cart")
	_pic.texture = _film.tex
	_pic.scale = Vector2.ONE * CartData.PX / _film.px
	_pic.position = (CartData.SIZE / 2 - CartData.MID) * CartData.PX
	_t = 0.0
	_to = 0.0
	if not _bits.is_empty() and _wait <= 0: _clear()


func _run(dt: float, w: Array) -> void:
	if _wait > 0:
		_wait -= dt
		if _wait > 0: return
	if not _bits.is_empty(): _clear()
	_pic.visible = true
	_to = maxf(_to, minf(_goal(w), _film.secs))
	if _t < _to:
		var was := _t
		_t = minf(_to, _t + dt)
		_stir = 0.0
		_film.show(_t)
		if _look == "absorber": _drops.fall(was, _t)
		var q := info(_look)
		if q.has("hand") and was < q.hand[0] and _t >= q.hand[0]: _set_off(q.hand)
	elif _t < _film.secs:
		# halfway: it strains, a little back and a little on
		_stir += dt * CartData.STIR / _film.fps
		_film.show(_t - pingpong(_stir, _film.back()))
	elif w[2]:
		_film.close()
		_film = null
		_pic.visible = false
		_lay(_look)
		if Troubles.state(def.id) != null and _look in ["agua", "vapor"]: _cut = 0.0


## Left alone it goes down little by little.
func _sink() -> void:
	var t: Dictionary = Run.trouble
	var v: float = t.v if not t.is_empty() and t.def == def and t.after < 0 else 0.0
	var n := clampi(int((v - 50) / 50 * CartData.LEVELS), 0, CartData.LEVELS - 1)
	if n == _level: return
	var keep: Array = _marks.list.duplicate() if _marks != null else []
	_leave_old()
	_level = n
	_lay("antes")
	_marks.list = keep
	for p in _marks.parts: _marks.redo(p)


func _sprite(tex: Texture2D, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.z_index = z
	s.z_as_relative = false
	add_child(s)
	return s


func _strip(name_: String, n: int) -> Sprite2D:
	var s := _sprite(load("res://assets/cart/%s.webp" % name_), 3)
	s.hframes = n
	s.visible = false
	return s


func _bit(file: String, at: Array, z: int) -> Sprite2D:
	var s := _sprite(load("res://assets/cart/%s.webp" % file), z)
	s.position = (Vector2(at[0], at[1]) - CartData.MID) * CartData.PX
	s.set_meta("home", s.position)
	_bits.append(s)
	return s


func _clear() -> void:
	for s in _bits: s.queue_free()
	_bits.clear()
	_marks = null


## What is seen now goes, as the next comes.
func _leave_old() -> void:
	for s in _old: s.queue_free()
	_old.clear()
	if _film != null and _pic.visible:
		var s: Sprite2D = _pic.duplicate()
		s.texture = ImageTexture.create_from_image(_film.tex.get_image())
		add_child(s)
		_old.append(s)
	_old.append_array(_bits)
	_bits.clear()
	_marks = null
	for s in _old: move_child(s, -1)
	_gone = 0.0


## Everything in its place, as that ending leaves it: the ground, and the cart if it is still there.
func _lay(e: String) -> void:
	_look = e
	var cart: Sprite2D = null
	if e in ["antes", "blando", "hundido"]:
		_level = CartData.LEVELS - 1 if e == "hundido" else 0 if e == "blando" else maxi(_level, 0)
		var q := info("antes")
		_bit("stuck-ground-%d" % _level, q.ground[_level], 1)
		if e != "blando":
			if e == "antes" or _cut >= 0: _bit("stuck-mule-%d" % _level, q.mule[_level], 3).set_meta("mule", true)
			cart = _bit("stuck-cart-%d" % _level, q.cart[_level], 3)
	else:
		_level = -1
		var q := info(e)
		_bit(e + "-ground", q.ground, 1)
		if q.has("mule") and not q.has("hand") and moving_from_film(): _bit(e + "-mule", q.mule, 3).set_meta("mule", true)
		if q.has("cart") and not q.has("hand"): cart = _bit(e + "-cart", q.cart, 3)
		if q.has("over"): _bit(e + "-over", q.over, 3)
	if cart != null:
		_marks = HitMarks.new(CartData.PX, false)
		_marks.heavy = MarkData.SCENES.cartmud.heavy
		_marks.held = true
		_marks.add(cart, null)
	for s in _old: move_child(s, -1)


## (the mule is in the picture only if you have just seen it happen: when you come back later she has long been cut loose)
func moving_from_film() -> bool: return _t > 0


## Out: from here on it is the game that takes the two of them along the road.
func _set_off(hand: Array) -> void:
	var m := (Vector2(hand[3], hand[4]) - CartData.MID) * CartData.PX
	_way.set_point_position(0, m)
	_along = 0.0
	_alone = false
	_pace = CartData.PACE.get(_look, CartData.ROLLS)
	_cart.position = (Vector2(hand[1], hand[2]) - CartData.MID) * CartData.PX
	_cart.visible = true
	_mule.visible = true
	_cart.modulate.a = 1.0
	_mule.modulate.a = 1.0
	_go(0.0)


func _cut_loose() -> void:
	_cut = -1.0
	for s in _bits:
		if s.has_meta("mule"):
			_way.set_point_position(0, CartData.ROAD[0] * CartData.PX)
			_mule.position = s.position
			_mule.visible = true
			_mule.modulate.a = 1.0
			s.visible = false
			_along = 0.0
			_alone = true
			_pace = .6


func _go(dt: float) -> void:
	_pace = move_toward(_pace, CartData.TROTS if _alone else CartData.ROLLS, dt * (4.0 if _alone else .8))
	_along += _pace * dt
	var at := _way.sample_baked(_along * CartData.PX, true)
	var on := _way.sample_baked((_along + .4) * CartData.PX, true)
	if _alone:
		# from where she stood to the road, and along it
		var u := smoothstep(0, 3.0, _along)
		at = (CartData.ROAD[0] * CartData.PX + Vector2.from_angle(CartData.LEAN) * (_along - 3) * CartData.PX).lerp(at, u) if u < 1 else at
		if u < 1: at = _mule.position + _mule.position.direction_to(at if _mule.position.distance_to(at) > 4 else on) * _pace * dt * CartData.PX
		_mule.rotation = lerp_angle(_mule.rotation, _mule.position.angle_to_point(at) - CartData.LEAN, minf(1, dt * 8)) if at.distance_to(_mule.position) > .1 else _mule.rotation
		_mule.position = at
	else:
		_mule.position = at
		_mule.rotation = at.angle_to_point(on) - CartData.LEAN
		_cart.position = at - _cart.position.direction_to(at) * CartData.SHAFT * CartData.PX
		_cart.rotation = _cart.position.angle_to_point(at) - CartData.LEAN
		_cart.frame = int(_along / .0425) % 4
	_mule.frame = int(_along * (4.2 if _alone else 6.5)) % 8
	var a := 1 - smoothstep(CartData.GONE[0], CartData.GONE[1], _along)
	_mule.modulate.a = a
	_cart.modulate.a = a
	if a <= 0:
		_along = -1.0
		_mule.visible = false
		_cart.visible = false


## Back along the road to her place, where she turns round.
func _come_back(dt: float) -> void:
	_call -= dt
	var home := Vector2.from_angle(CartData.LEAN) * 1.35 * CartData.PX
	var left := maxf(0, _call - CartData.TURN_ROUND) * CartData.TROTS
	_mule.visible = true
	_mule.modulate.a = minf(1, (CartData.CALLED - left) * 1.2)
	var out := CartData.ROAD[0] * CartData.PX
	var d := home.distance_to(out) / CartData.PX
	_way.set_point_position(0, out)
	var at := home.lerp(out, left / d) if left < d else _way.sample_baked((left - d) * CartData.PX, true)
	if left > 0: _mule.rotation = (_mule.position.angle_to_point(at) if _mule.position.distance_to(at) < CartData.PX else PI + CartData.LEAN) - CartData.LEAN
	else: _mule.rotation = lerp_angle(PI, TAU, 1 - maxf(0, _call) / CartData.TURN_ROUND)
	_mule.position = at
	_mule.frame = int((CartData.CALLED - left) * 4.2) % 8
	if _call <= 0:
		_call = -1.0      # (she is here)
		_begin(_wanted()[0])


## Is one of its endings being shown (until the cart drives off)?
static func moving() -> bool:
	for s in Run.zone.get_tree().get_nodes_in_group("marked"):
		if s is CartScene: return s._call > 0 or s._film != null and s._t < (info(s._look).hand[0] - .3 if info(s._look).has("hand") else s._film.secs)
	return false


## Are they on their way, still in sight (or is the mule about to be)?
static func going() -> bool:
	for s in Run.zone.get_tree().get_nodes_in_group("marked"):
		if s is CartScene: return s._cut >= 0 or s._along >= 0 and s._along < CartData.SEEN
	return false


## The water it held, running to your hands.
class Drops extends Node2D:
	var list: Array = []      # {from, t, side, r}
	var cols := [Color("#173a66"), Color("#4fa3f0"), Color("#eaf8ff")]
	var _owed := 0.0

	func fall(from: float, to: float, _how := {}) -> void:
		if from > 2.0: return
		_owed += (to - from) * 62
		while _owed >= 1:
			_owed -= 1
			var a := randf() * TAU
			var d := sqrt(randf())
			var p := Vector2(-.45 + cos(a) * 1.9 * d, sin(a) * 1.25 * d)
			if absf(p.y) < .95 and p.x > -1.9: p.y = (1.0 if randf() > .4 else -1.0) * randf_range(.98, 1.28)      # (not out of the cart)
			list.append({"from": p.rotated(CartData.LEAN) * CartData.PX, "t": 0.0, "side": randf_range(-.5, .5), "r": randf_range(.022, .052) * CartData.PX})

	func _process(dt: float) -> void:
		if list.is_empty(): return
		for q in list: q.t += dt / .75
		list = list.filter(func(q): return q.t < 1)
		queue_redraw()

	func _at(q: Dictionary, u: float, to: Vector2) -> Vector2:
		var e := clampf(u, 0, 1)
		e = e * e * .75 + .25 * e
		return (q.from as Vector2).lerp(to, e) + (to - q.from).orthogonal() * q.side * sin(e * PI) * .4

	func _draw() -> void:
		var to := to_local(Run.P.position + Vector2(0, -8))
		for k in 2:
			for q in list:
				var r: float = q.r * minf(1, q.t * 7) + (1.5 if k == 0 else 0.0)
				var c: Color = cols[k]
				var b := _at(q, q.t, to)
				var back := _at(q, q.t - .09, to)
				var n := back.direction_to(b).orthogonal() * r
				if b.distance_to(back) > 2: draw_colored_polygon([b + n, b - n, back], c)
				draw_circle(b, r, c)
				if k == 1: draw_circle(b - Vector2(r, r) * .32, r * .35, cols[2])

class_name HitMarks
extends RefCounted
## What magic does to one solid thing where it hits it: the mark it leaves, and the shake it gives it. The thing is one picture (a cart) or a
## pile of them (the rocks of a road), which share their marks and push one another. Each keeps its place: however many blows, it goes back.
##   var marks := HitMarks.new(84.0)                     # the pictures' pixels in a square
##   marks.add(sprite, faces)                            # each of them, from the lowest to the highest; faces: its map, or null
##   marks.hit("fire", where, way)                       # where it was stopped and which way it was going, in the world
##   marks.tick(dt)                                      # every frame, while marks.busy()
##   marks.wipe()                                        # the thing is about to move or break: they go in a fifth of a second

const MAX := 24
const KIND := {"fire": 0, "frost": 1, "lightning": 2, "water": 3, "earth": 4, "steel": 5, "plant": 6, "sand": 7, "wind": 8, "steam": 9, "light": 10, "dark": 11}
## In squares, for an ordinary orb.
const R := {"fire": .62, "frost": .6, "lightning": .56, "water": .66, "earth": .56, "steel": .6, "plant": .66, "sand": .7, "wind": .8, "steam": .7, "light": .64, "dark": .6}
## Seconds before it begins to go, and how long it takes; who is not here leaves something for good.
const LASTS := {"frost": 9.0, "water": 3.0, "plant": 5.0, "wind": .5, "steam": 2.5, "light": 5.0, "dark": 3.0}
const GOES := {"frost": 4.0, "water": 4.0, "plant": 3.0, "wind": .5, "steam": 3.0, "light": 3.0, "dark": 4.0}
const FOR_GOOD := ["fire", "lightning", "earth", "steel", "plant", "sand"]      # (of the plant, its moss)
## These undo others: once gone they are kept while there is something of those under them, or it would come back.
const CLEANS := ["water", "wind", "steam"]
const OLD := 14.0           # seconds: by then every mark has done all it does
const JOIN := .22            # nearer than this to one of its own, it makes that one grow

## How each one shakes it. push: squares a second for a stone of half a square; turn: how much it twists; stiff and damp: the spring that
## brings it back; and the slow ones: lift (bigger, as if raised) and shiver, with how long they take.
const SHAKE := {
	"earth": {"push": 3.8, "turn": 1.0, "stiff": 300.0, "damp": 15.0},
	"steel": {"push": 3.0, "turn": .7, "stiff": 620.0, "damp": 26.0},
	"wind": {"push": 1.7, "turn": 1.3, "stiff": 110.0, "damp": 4.5},
	"water": {"push": 1.5, "turn": .6, "stiff": 150.0, "damp": 9.0},
	"sand": {"push": .8, "turn": .2, "stiff": 260.0, "damp": 18.0},
	"lightning": {"push": .9, "shiver": .022, "time": .4, "stiff": 400.0, "damp": 20.0},
	"steam": {"shiver": .013, "time": 1.1},
	"plant": {"lift": .07, "turn": .09, "time": 2.0},
	"dark": {"lift": -.035, "time": 3.5},
	"fire": {}, "frost": {}, "light": {},
}
const MOST := .15           # squares: no blow takes it further than this

var px: float
var list: Array = []         # {el, p, h, r, way, age}
var parts: Array = []        # {s, mat, map, rest, r, off, v, a, va, stiff, damp, slow}
var heavy := 1.0             # above 1 it moves less, as a cart
var fixed := false           # it doesn't move at all (a rock whose picture is in the map too)
var held := false            # whoever owns it places it on every frame, and adds each one's "out": [how far, how turned, how big]
var stone := true            # wood and cloth do not crack with the heat nor chip
var _wipe := -1.0
var _puffs: Array = []
var _late: Array = []        # blows on their way from one stone to the next


func _init(per_square: float, is_stone := true) -> void:
	px = per_square
	stone = is_stone


func add(s: Sprite2D, faces: Texture2D = null) -> void:
	var mat := ShaderMaterial.new()
	var size := s.texture.get_size() / px
	mat.shader = preload("res://world/hit_marks.gdshader")
	mat.set_shader_parameter("squares", size)
	mat.set_shader_parameter("has_faces", faces != null)
	mat.set_shader_parameter("stone", stone)
	if faces != null: mat.set_shader_parameter("faces", faces)
	s.centered = true
	s.material = mat
	var rest := s.position
	mat.set_shader_parameter("corner", rest / s.scale.x / px - size / 2)
	parts.append({"s": s, "mat": mat, "faces": faces != null, "map": _read(faces if faces != null else s.texture), "rest": rest, "size": size, "scale": s.scale,
		"r": size.x * .37, "off": Vector2.ZERO, "v": Vector2.ZERO, "a": 0.0, "va": 0.0, "stiff": 200.0, "damp": 12.0, "slow": {}, "out": [Vector2.ZERO, 0.0, 1.0], "marked": false, "sent": -1, "last": null})


## Another picture for one of them (a scene's pieces change with its state): what it had on stays.
func redo(part: Dictionary) -> void:
	part.size = part.s.texture.get_size() / px
	if not part.faces: part.map = _read(part.s.texture)
	part.r = part.size.x * .37
	part.mat.set_shader_parameter("squares", part.size)
	part.mat.set_shader_parameter("corner", _mid(part) - part.size / 2)


func busy() -> bool: return _wipe >= 0 or not _puffs.is_empty() or not _late.is_empty() or parts.any(_moves) or list.any(func(m): return m.age < (LASTS[m.el] + GOES[m.el] if LASTS.has(m.el) else 10.0))


## Is there something of it here (in the world)? The stone on top, or null.
func at(where: Vector2):
	for i in range(parts.size() - 1, -1, -1):
		if parts[i].s.visible and _there(parts[i], _in(parts[i], where)): return parts[i]
	return null


## big: 1 for an ordinary orb. Returns where it really touched (in the world), to burst there.
func hit(el: String, where: Vector2, way: Vector2, big := 1.0) -> Vector2:
	if not KIND.has(el) or parts.is_empty(): return where
	var host: Node2D = parts[0].s.get_parent()
	var step: float = px * parts[0].scale.x * host.global_scale.x * .03
	var d := way.normalized()
	# the picture is not its solid circle: on to the first stone it finds on its way
	for i in 40:
		if at(where) != null: break
		where += d * step
	# a little further in, where there is body all round it: a mark half over a gap looks bitten
	var part = at(where)
	if part == null: return where
	var inside := where + d * step
	var best := -1
	for i in [4, 7, 10, 13]:
		var q: Vector2 = where + d * step * i
		var on = at(q)
		if on == null or parts.size() > 1 and on != part: continue
		var score := 0
		for j in 8: if at(q + Vector2.from_angle(j * TAU / 8) * step * 9) != null: score += 1
		if score > best:
			best = score
			inside = q
	var h := _height(part, _in(part, inside))
	var k: float = px * part.scale.x
	# the marks live with the thing at rest, in its own squares
	# (as the piece itself lies, wherever it is by now and however turned)
	var p: Vector2 = part.s.to_local(inside) / px + part.rest / k
	var dir: Vector2 = part.s.get_global_transform().affine_inverse().basis_xform(d).normalized()
	_shake(el, part, p, dir, big)
	var r: float = R[el] * big
	if el == "steam": _puff(host, where, dir, k * big)
	_wipe = -1.0
	for m in list:
		if m.el == el and m.p.distance_to(p) < JOIN and m.age > .05:
			# again in the same place (a channel): it grows, up to twice as big, and is as new
			m.r = minf(m.r + r * .12, R[el] * 2.0)
			m.age = minf(m.age, .5)
			list.erase(m)
			list.append(m)
			return where
	if list.size() >= MAX: list.pop_front()
	list.append({"el": el, "p": p, "h": h, "r": r, "way": dir, "age": 0.0})
	return where


## Steam does not keep to the stone: a few rounds of it leave it and come apart.
func _puff(host: Node2D, where: Vector2, dir: Vector2, k: float) -> void:
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(Image.create_empty(4, 4, false, Image.FORMAT_RGBA8))      # (only its square: the shader draws)
	s.scale = Vector2.ONE * k * 2.6 / 4
	s.material = ShaderMaterial.new()
	s.material.shader = preload("res://world/steam_puff.gdshader")
	s.material.set_shader_parameter("way", dir)
	s.material.set_shader_parameter("seed", randf() * 50)
	host.add_child(s)
	s.global_position = where
	s.z_index = 1
	_puffs.append({"s": s, "t": 0.0})


static func _read(t: Texture2D) -> Image:
	var im := t.get_image()
	if im.is_compressed(): im.decompress()
	return im


func wipe() -> void: _wipe = 0.0


func tick(dt: float) -> void:
	if _wipe >= 0:
		_wipe += dt / .2
		if _wipe >= 1:
			list.clear()
			_wipe = -1.0
	for m in list: m.age += dt
	for f in _puffs:
		f.t += dt
		if f.t > 2.6: f.s.queue_free()
		else: f.s.material.set_shader_parameter("t", f.t)
	_puffs = _puffs.filter(func(f): return f.t <= 2.6)
	list = list.filter(func(m): return m.el in FOR_GOOD or m.age < LASTS[m.el] + GOES[m.el] or m.el in CLEANS and _over_something(m))
	for q in _late: q.t -= dt
	for q in _late.filter(func(q): return q.t <= 0): _push(q.part, q.el, q.v, q.turn)
	_late = _late.filter(func(q): return q.t > 0)
	for p in parts:
		if _moves(p): _move(p, dt)
		_dress(p)


# ---------------------------------------------------------------- the shake

func _shake(el: String, part: Dictionary, at_: Vector2, dir: Vector2, big: float) -> void:
	var q: Dictionary = SHAKE[el]
	if q.is_empty() or fixed: return
	var hold := .12 if _frozen(part) else 1.0           # ice holds it to the ground
	var side: float = dir.cross(at_ - _mid(part)) * -1.0
	if q.has("time"): part.slow = {"el": el, "t": 0.0, "k": hold * big, "turn": signf(side) if side != 0 else 1.0}
	if not q.has("push"): return
	var v: Vector2 = dir * q.push * big * hold / heavy * clampf(.5 / part.r, .5, 1.5)
	_push(part, el, v, side * 4.0 * q.get("turn", 0.0) * hold / heavy)
	if el == "wind":
		# it goes by them all, and the small ones dance
		for o in parts:
			var far := (_mid(o) - at_).length()
			if o != part and far < R.wind * 1.9 * big: _late.append({"t": .04 + far * .16, "part": o, "el": el, "v": dir * q.push * clampf(.42 / o.r, .3, 2.0) * (1 - far / (R.wind * 2.4 * big)) * (.12 if _frozen(o) else 1.0), "turn": signf(dir.cross(_mid(o) - at_)) * .9 * clampf(.3 / o.r, .2, 1.6)})
		return
	# and it knocks on those beside it, the ones it is pushed against
	for o in parts:
		if o == part: continue
		var to := _mid(o) - _mid(part)
		if to.length() > part.r + o.r + .04: continue
		var k := maxf(0, to.normalized().dot(dir))
		if k > .15: _late.append({"t": .05, "part": o, "el": el, "v": to.normalized() * v.length() * k * .5 * (.12 if _frozen(o) else 1.0), "turn": side * .6})


func _push(part: Dictionary, el: String, v: Vector2, turn: float) -> void:
	part.v += v
	part.va += turn
	part.stiff = SHAKE[el].stiff
	part.damp = SHAKE[el].damp


func _moves(p: Dictionary) -> bool: return not p.slow.is_empty() or p.off.length() > .0005 or p.v.length() > .005 or absf(p.a) > .0005 or absf(p.va) > .005


func _move(p: Dictionary, dt: float) -> void:
	var n := maxi(1, ceili(dt / .008))
	for i in n:
		p.v += (-p.off * p.stiff - p.v * p.damp) * dt / n
		p.va += (-p.a * p.stiff - p.va * p.damp) * dt / n
		p.off += p.v * dt / n
		p.a += p.va * dt / n
	if not _moves(p):
		p.off = Vector2.ZERO
		p.v = Vector2.ZERO
		p.a = 0.0
		p.va = 0.0
	var off: Vector2 = p.off * MOST / (MOST + maxf(0, p.off.length() - MOST * .5))
	var a := clampf(p.a, -.07, .07)
	var big := 1.0
	if not p.slow.is_empty():
		var w: Dictionary = p.slow
		var q: Dictionary = SHAKE[w.el]
		w.t += dt
		var u: float = w.t / q.time
		if u >= 1: p.slow = {}
		else:
			if q.has("shiver"): off += Vector2(sin(w.t * 71), cos(w.t * 93)) * q.shiver * (1 - u) * w.k
			if q.has("lift"):
				# up (or down) slowly, held, and let go at the end
				var k := smoothstep(0, .45, u) * (1 - smoothstep(.72, .92, u))
				big += q.lift * k * w.k / heavy
				a += q.get("turn", 0.0) * k * w.turn * w.k / heavy
	p.out = [off * px * p.scale.x, a, big]
	if held: return
	p.s.position = p.rest + off * px * p.scale.x
	p.s.rotation = a
	p.s.scale = p.scale * big


func _frozen(p: Dictionary) -> bool: return list.any(func(m): return m.el == "frost" and m.age < LASTS.frost + 1 and m.p.distance_to(_mid(p)) < p.r + m.r * .4)
func _mid(p: Dictionary) -> Vector2: return p.rest / p.scale.x / px


# ---------------------------------------------------------------- the marks

func _dress(p: Dictionary) -> void:
	var mid := _mid(p)
	var mine := list.filter(func(m): return m.p.distance_to(mid) < p.size.x * .7 + m.r * (3.0 if m.el == "lightning" else 2.2 if m.el == "fire" else 1.5))
	if mine.is_empty() and not p.marked: return
	# nothing of it changes any more: what was sent is still good
	var still: bool = _wipe < 0 and mine.all(func(m): return m.age > OLD)
	if still and p.sent == mine.size() and p.last == mine.back(): return
	p.sent = mine.size() if still else -1
	p.last = mine.back() if still and not mine.is_empty() else null
	p.marked = not mine.is_empty()
	var at_: Array[Vector4] = []
	var how: Array[Vector4] = []
	var gone := PackedFloat32Array()
	for m in mine:
		at_.append(Vector4(m.p.x, m.p.y, m.h, m.r))
		how.append(Vector4(m.way.x, m.way.y, KIND[m.el], m.age))
		gone.append(clampf((m.age - LASTS[m.el]) / GOES[m.el], 0, 1) if LASTS.has(m.el) else 0.0)
	while at_.size() < MAX:
		at_.append(Vector4.ZERO)
		how.append(Vector4.ZERO)
		gone.append(0.0)
	p.mat.set_shader_parameter("n", mine.size())
	p.mat.set_shader_parameter("at", at_)
	p.mat.set_shader_parameter("how", how)
	p.mat.set_shader_parameter("gone", gone)
	p.mat.set_shader_parameter("clean", maxf(_wipe, 0.0))


func _over_something(w: Dictionary) -> bool:
	for m in list:
		if m == w: return false
		if m.el in FOR_GOOD and m.p.distance_to(w.p) < (m.r + w.r) * 1.3: return true
	return false


func _in(part: Dictionary, where: Vector2) -> Vector2: return part.s.to_local(where) + part.s.texture.get_size() / 2
func _there(part: Dictionary, p: Vector2) -> bool:
	var q := Vector2i(p)
	return Rect2i(Vector2i.ZERO, part.map.get_size()).has_point(q) and part.map.get_pixelv(q).a > .6
func _height(part: Dictionary, p: Vector2) -> float: return minf(part.map.get_pixelv(Vector2i(p)).b * 2.0, .9) if part.faces and _there(part, p) else 0.0

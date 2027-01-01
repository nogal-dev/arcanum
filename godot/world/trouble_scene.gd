class_name TroubleScene
extends Node2D
## A trouble that is a whole little scene rather than a building (Cartographer v891+: the cart in the mud, and
## later the dry field, the frozen well, the rockslide, the foggy road): its ground under everything, and its loose
## pieces (the cart, the mule) over the ground, where the Cartographer says they go for the scene's stage, state and
## the element that has done most to it. The ground changes by cross-fading, the pieces glide to their new places;
## a solved cart drives away down the road, a mule that bolts runs off. Laid along the road at the trouble's angle.

const FADE := .4
const TOP := {"winch": 5}
const BOLT := ["animal"]  # pieces that run off when they leave the scene (the mule); the rest just go (a blasted rock)
var def: Dictionary
var _ground: Array[Sprite2D] = []
var _pieces := {}  # name → Sprite2D
var _key := ""
var _fade := 1.0
var _leave := -1.0  # seconds since the cart drove off (solved), or -1
var _bolt := {}  # piece name → seconds since it ran off
var _extras: Array[Sprite2D] = []  # what a conjuring leaves outside the scene's own drawing (the vine rope, the channel)
var _extras_key := ""


func setup(d: Dictionary) -> void:
	def = d
	position = Vector2(d.x, d.y)
	rotation = deg_to_rad(d.get("rot", 0.0))
	scale = Vector2.ONE * TroubleArt.SCALE
	# in a zone with heights the ground lies only on the scene's own level: it never climbs a cliff over the map
	var under: Node2D = self
	if Heights.has(Run.zone):
		var clip := GroundClip.new()
		clip.lv = int(Heights.level(Run.zone, position))
		clip.z_index = 1
		clip.z_as_relative = false
		clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		add_child(clip)
		under = clip
	for i in 2:
		var s := Sprite2D.new()
		if under == self:
			s.z_index = 1
			s.z_as_relative = false
		under.add_child(s)
		_ground.append(s)
	for p in TroubleArt.scene(d.id).get("pieces", []):
		var s := Sprite2D.new()
		s.z_index = TOP.get(p, 3)  # over the creatures, under you; the well's winch over you too
		s.z_as_relative = false
		add_child(s)
		_pieces[p] = s
	_take_marks()
	if Troubles.kind_of(d).get("fog", false):
		_fog = Fog.new()
		_fog.size = Vector2(TroubleArt.scene(d.id).w, TroubleArt.scene(d.id).h) * TroubleArt.PX
		add_child(_fog)
	_update(0.0, true)


var _fog: Fog


## What magic leaves on its loose pieces, and how it shakes them (MagicMarks): their places are this scene's, so it adds the shake to them.
var _marks: HitMarks
var _home := {}      # piece name → [where, how big, its HitMarks part]


func _take_marks() -> void:
	var m: Dictionary = MarkData.SCENES.get(def.id, {})
	if m.is_empty(): return
	add_to_group("marked")
	_marks = HitMarks.new(TroubleArt.PX, m.stone)
	_marks.heavy = m.heavy
	_marks.held = true


## A spell reached it: on to the first piece that way, or toward its middle if that way there is none.
func struck(el: String, at: Vector2, way: Vector2) -> void:
	if _marks == null or _leave >= 0: return
	for d: Vector2 in [way.normalized(), at.direction_to(global_position)]:
		for i in 40:
			if d == Vector2.ZERO or _marks.at(at + d * 6 * i) == null: continue
			_marks.hit(el, at + d * 6 * maxi(0, i - 1), d)
			return


func _marked(p: String) -> bool: return _marks != null and MarkData.SCENES[def.id].pieces.any(func(k): return p.begins_with(k))


## The mask for the ground: the squares around the scene at its level, drawn in world units.
class GroundClip extends Node2D:
	var lv := 0

	func _draw() -> void:
		var z: Zone = Run.zone
		var h: Dictionary = z.map.heights
		var T := Heights.TILE
		draw_set_transform_matrix((get_parent() as Node2D).transform.affine_inverse())  # the layer sits at the world's origin
		var c := (get_parent() as Node2D).position
		var reach := 8
		var c0 := Vector2i(int(c.x / T), int(c.y / T))
		if Heights.cut_(z):
			for y in range(maxi(0, c0.y - reach) * 2, mini(int(h.h), c0.y + reach + 1) * 2):
				for x in range(maxi(0, c0.x - reach) * 2, mini(int(h.w), c0.x + reach + 1) * 2):
					if int(Heights.level(z, Vector2(x + .5, y + .5) * T / 2)) == lv: draw_rect(Rect2(x * T / 2, y * T / 2, T / 2, T / 2), Color.WHITE)
			return
		for y in range(maxi(0, c0.y - reach), mini(int(h.h), c0.y + reach + 1)):
			for x in range(maxi(0, c0.x - reach), mini(int(h.w), c0.x + reach + 1)):
				if int(h.cells[y * int(h.w) + x]) == lv: draw_rect(Rect2(x * T, y * T, T, T), Color.WHITE)


func _process(dt: float) -> void:
	if _marks != null and _marks.busy(): _marks.tick(dt)
	_update(dt, false)
	if _fog != null: _fog.want = _fog_want()


## How thick the fog is: with the bar while it lasts, thick on a road lost to it, gone once cleared.
func _fog_want() -> float:
	var t: Dictionary = Run.trouble
	var st = Troubles.state(def.id)
	if not t.is_empty() and t.def == def and t.after < 0: return .25 + t.v / 100.0 * .75
	if st != null and st.state == "lost" and Troubles.ruined(def): return 1.0
	if st != null and st.state == "done": return 0.0
	return .25 + Troubles.kind_of(def).start / 100.0 * .75


## The fog: soft white puffs drifting along the road and well past it, over everything, you included.
class Fog extends Node2D:
	const PUFFS := 46
	var size := Vector2.ONE
	var want := 0.0
	var now := -1.0
	var _p := []
	static var _tex: Texture2D

	func _ready() -> void:
		z_index = 6
		z_as_relative = false
		if _tex == null:
			var g := Gradient.new()
			g.set_color(0, Color(1, 1, 1, 1))
			g.set_color(1, Color(1, 1, 1, 0))
			var gt := GradientTexture2D.new()
			gt.gradient = g
			gt.fill = GradientTexture2D.FILL_RADIAL
			gt.fill_from = Vector2(.5, .5)
			gt.fill_to = Vector2(1, .5)
			gt.width = 128
			gt.height = 128
			_tex = gt
		for i in PUFFS:
			_p.append({"x": randf_range(-.8, .8), "y": randf_range(-1.1, 1.1), "r": randf_range(.9, 1.7), "v": randf_range(.02, .06), "a": randf_range(.5, 1.0)})

	func _process(dt: float) -> void:
		now = want if now < 0 else move_toward(now, want, dt / 2.5)
		for p in _p:
			p.x += p.v * dt
			if p.x > .85: p.x -= 1.7
		visible = now > .01
		queue_redraw()

	func _draw() -> void:
		if Run.quiet: return
		var ext := Vector2(size.x * 1.5, size.y * 2.2)
		for p in _p:
			var c := Vector2(p.x * ext.x, p.y * ext.y / 2)
			# fading at the ends of the strip, so it has no hard edge
			var edge: float = clampf((.85 - absf(p.x)) / .25, 0, 1)
			var rad: float = p.r * size.y * .55
			draw_texture_rect(_tex, Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2), false, Color(.9, .93, .96, now * p.a * edge * .7))


## What the scene looks like now: [stage, state, element, amount, pieces there?]. The stages are the kind's, from
## mild to worst (the second once the bar is past 70).
func _want() -> Array:
	var t: Dictionary = Run.trouble
	var st = Troubles.state(def.id)
	var k := Troubles.kind_of(def)
	var stages: Array = k.get("stages", ["stuck"])
	var worst: String = stages[-1]
	if not t.is_empty() and t.def == def and t.after < 0:
		var el := ""
		var amount := 0.0
		for e in t.marks:
			if t.marks[e] > amount:
				el = e
				amount = t.marks[e]
		# (help through a state keeps that state's look: the frost thawed into water, not a burnt field)
		var state: String = t.state if t.state != "" else t.via.get(el, "")
		return [worst if t.v >= 70 else stages[0], state, Troubles.look_el(t, el), amount, true]
	if st != null and st.state == "lost" and Troubles.ruined(def):
		# razed outright (the cart burnt to ash, the well burst): the wreck stays; otherwise what it sank or died into
		if st.get("look", "") == "overdone": return [worst, "overdone", st.get("by", ""), 1.0, true]
		return [worst, "", st.get("show", st.get("by", "")), st.get("mark", 0.0), not k.get("sinks", false)]
	if st != null and st.state == "done":
		# long after, it settles into how it is when all is well (a green field), or, for the cart, is gone
		if Troubles.aftermath_left(def.id) <= 0:
			if not k.has("rest"): return []
			return [stages[0], k.rest[0], k.rest[1], k.rest[2], true]
		return [stages[0], st.get("look", ""), st.get("show", st.get("el", "")), st.get("mark", 1.0), not k.get("leaves", false)]
	return [stages[0], "", "", 0.0, true]


func _update(dt: float, now: bool) -> void:
	var w := _want()
	visible = not w.is_empty() and not Spill.has_had(def)      # (the lava has it, v0.137)
	if w.is_empty(): return
	var look := TroubleArt.scene_look(def.id, w[0], w[1], w[2], w[3])
	var key: String = str(look.get("ground", ""))
	_set_extras(look.get("extras", []), now)
	if key != _key:
		# cross-fade: what was showing goes to the back sprite, the new ground fades in over it
		_ground[0].texture = _ground[1].texture if _ground[1].texture != null else TroubleArt.tex(look.get("ground"))
		_ground[1].texture = TroubleArt.tex(look.get("ground"))
		_key = key
		_fade = 1.0 if now else 0.0
	_fade = minf(1, _fade + dt / FADE)
	_ground[1].modulate.a = _fade
	var sc := TroubleArt.scene(def.id)
	var half := Vector2(sc.w, sc.h) * TroubleArt.PX / 2
	var parts: Dictionary = look.get("parts", {})
	# solved: the cart and the mule drive off east down the road, then are gone
	var st = Troubles.state(def.id)
	var solved: bool = st != null and st.state == "done" and Troubles.kind_of(def).get("leaves", false)
	if solved and _leave < 0: _leave = 0.0 if not now else 99.0
	if not solved: _leave = -1.0
	if _leave >= 0: _leave += dt
	for p in _pieces:
		var s: Sprite2D = _pieces[p]
		var info = parts.get(p)
		var tex = look.get(p)
		if info == null and s.visible and s.texture != null and not now and w[4] and BOLT.has(p):
			# gone from the scene while you watched (the mule that bolted): it runs off
			_bolt[p] = _bolt.get(p, 0.0) + dt
			s.position += Vector2(520, 0) * dt
			s.modulate.a = maxf(0, 1 - _bolt[p] / 1.4)
			if s.modulate.a <= 0: s.visible = false
			continue
		_bolt.erase(p)
		if info == null or tex == null or (not w[4] and _leave < 0) or (_leave > 4.5):
			s.visible = false
			continue
		var to := Vector2(info.x, info.y) * TroubleArt.PX - half
		if _leave >= 0: to.x += 900 * maxf(0, _leave - .6) * minf(1, _leave)
		# a conjured thing appearing as you watch grows into its place from where the conjuring's stream arrived
		if not s.visible and not now and str(w[2]).begins_with("c:"):
			var land: Vector2 = Run.cfx.get("land", Vector2.ZERO)
			s.position = to_local(land) if land != Vector2.ZERO else to
			s.scale = Vector2.ONE * .15
		s.visible = true
		var pic := TroubleArt.tex(tex)
		var other: bool = s.texture != pic
		s.texture = pic
		var h: Array = _home.get(p, [s.position, s.scale, null])
		h[0] = to if now else (h[0] as Vector2).lerp(to, minf(1, dt * 5))
		h[1] = Vector2.ONE if now else (h[1] as Vector2).lerp(Vector2.ONE, minf(1, dt * 4))
		if _marked(p):
			if h[2] == null:
				s.position = to
				s.scale = Vector2.ONE
				_marks.add(s, load(MarkData.FACES % p) if ResourceLoader.exists(MarkData.FACES % p) else null)
				h[2] = _marks.parts[-1]
			elif other: _marks.redo(h[2])
			_home[p] = h
		var out: Array = h[2].out if h[2] != null else [Vector2.ZERO, 0.0, 1.0]
		s.position = h[0] + out[0]
		s.scale = h[1] * out[2]
		s.rotation_degrees = info.rot + rad_to_deg(out[1])
		s.modulate.a = 1.0 if _leave < 0 else clampf(1 - (_leave - 3.0) / 1.5, 0, 1)


## What a conjuring leaves beyond the scene's drawing (Cartographer strips and objects, placed in scene squares):
## a strip by its top-left corner, an object by its centre. They fade in as they are made, and stay with the look.
func _set_extras(list: Array, now: bool) -> void:
	var key := str(list)
	if key == _extras_key: return
	_extras_key = key
	for s in _extras: s.queue_free()
	_extras.clear()
	var sc := TroubleArt.scene(def.id)
	var half := Vector2(sc.w, sc.h) * TroubleArt.PX / 2
	for x in list:
		var s := Sprite2D.new()
		s.texture = TroubleArt.tex(x.file)
		s.z_index = 2
		s.z_as_relative = false
		if x.has("cx"): s.position = Vector2(x.cx, x.cy) * TroubleArt.PX - half
		else:
			s.centered = false
			s.position = Vector2(x.x, x.y) * TroubleArt.PX - half
		if not now:
			s.modulate.a = 0.0
			create_tween().tween_property(s, "modulate:a", 1.0, .8)
		add_child(s)
		_extras.append(s)

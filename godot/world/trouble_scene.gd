class_name TroubleScene
extends Node2D
## A trouble that is a whole little scene rather than a building (Cartographer v891+: the cart in the mud, and
## later the dry field, the frozen well, the rockslide, the foggy road): its ground under everything, and its loose
## pieces (the cart, the mule) over the ground, where the Cartographer says they go for the scene's stage, state and
## the element that has done most to it. The ground changes by cross-fading, the pieces glide to their new places;
## a solved cart drives away down the road, a mule that bolts runs off. Laid along the road at the trouble's angle.

const FADE := .4
const TOP := {"winch": 5}
var def: Dictionary
var _ground: Array[Sprite2D] = []
var _pieces := {}  # name → Sprite2D
var _key := ""
var _fade := 1.0
var _leave := -1.0  # seconds since the cart drove off (solved), or -1
var _bolt := {}  # piece name → seconds since it ran off


func setup(d: Dictionary) -> void:
	def = d
	position = Vector2(d.x, d.y)
	rotation = deg_to_rad(d.get("rot", 0.0))
	scale = Vector2.ONE * TroubleArt.SCALE
	for i in 2:
		var s := Sprite2D.new()
		s.z_index = 1
		s.z_as_relative = false
		add_child(s)
		_ground.append(s)
	for p in TroubleArt.scene(d.id).get("pieces", []):
		var s := Sprite2D.new()
		s.z_index = TOP.get(p, 3)  # over the creatures, under you; the well's winch over you too
		s.z_as_relative = false
		add_child(s)
		_pieces[p] = s
	_update(0.0, true)


func _process(dt: float) -> void:
	_update(dt, false)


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
		return [worst if t.v >= 70 else stages[0], state, el, amount, true]
	if st != null and st.state == "lost" and Troubles.ruined(def):
		# razed outright (the cart burnt to ash, the well burst): the wreck stays; otherwise what it sank or died into
		if st.get("look", "") == "overdone": return [worst, "overdone", st.get("by", ""), 1.0, true]
		return [worst, "", st.get("by", ""), st.get("mark", 0.0), not k.get("sinks", false)]
	if st != null and st.state == "done":
		# long after, it settles into how it is when all is well (a green field), or, for the cart, is gone
		if Troubles.aftermath_left(def.id) <= 0:
			if not k.has("rest"): return []
			return [stages[0], k.rest[0], k.rest[1], k.rest[2], true]
		return [stages[0], st.get("look", ""), st.get("el", ""), st.get("mark", 1.0), not k.get("leaves", false)]
	return [stages[0], "", "", 0.0, true]


func _update(dt: float, now: bool) -> void:
	var w := _want()
	visible = not w.is_empty()
	if w.is_empty(): return
	var look := TroubleArt.scene_look(def.id, w[0], w[1], w[2], w[3])
	var key: String = str(look.get("ground", ""))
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
		if info == null and s.visible and s.texture != null and not now and w[4]:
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
		s.visible = true
		s.texture = TroubleArt.tex(tex)
		var to := Vector2(info.x, info.y) * TroubleArt.PX - half
		if _leave >= 0: to.x += 900 * maxf(0, _leave - .6) * minf(1, _leave)
		s.position = to if now or not s.visible else s.position.lerp(to, minf(1, dt * 6))
		s.rotation_degrees = info.rot
		s.modulate.a = 1.0 if _leave < 0 else clampf(1 - (_leave - 3.0) / 1.5, 0, 1)

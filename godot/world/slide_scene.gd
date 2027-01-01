class_name SlideScene
extends TroubleScene
## Dunstan's rockslide (v0.202), in the Cartographer's drawings: a fall that closes the road from wall to wall, twelve boulders and thirty stones, and for each
## element an ending of its own. Everything that helps moves that ending on (SlideFilm), which waits halfway between one spell and the next, and goes on to its end
## once the road is saved; what makes it worse brings down more. Then it is stones again, each with its marks (HitMarks). It decides nothing: Troubles does.

var _look := ""                  # the ending whose stones are laid ("antes": nobody has touched it), or the one that is being shown
var _stones: Array = []          # {k, s (Sprite2D), at (squares from the middle), r, part}
var _rest: Array[Sprite2D] = []  # what lies under them and over them
var _film: SlideFilm
var _pic: Sprite2D
var _t := 0.0                    # where the film is, and how far it may go
var _to := 0.0
var _whole := false
var _wait := 0.0                 # the marks go first
var _stir := 0.0
var _old: Array[Sprite2D] = []   # what was there, going
var _gone := 1.0
var _loose: Array = []           # those that had come down, rolling aside: {s, from, to, t}
var _extra := ""                 # the worse that was on it, for when it is over
var _coat: Sprite2D              # frozen together, or bound
var _coat_of := ""
var _crumb: Sprite2D
var _crumb_t := -1.0

static var _sheets := {}


func setup(d: Dictionary) -> void:
	def = d
	position = Vector2(d.x, d.y)
	scale = Vector2.ONE * TroubleArt.TILE / SlideData.PX
	add_to_group("marked")
	_pic = Sprite2D.new()
	_pic.z_index = 3
	_pic.z_as_relative = false
	_pic.visible = false
	add_child(_pic)
	_coat = Sprite2D.new()
	_coat.z_index = 3
	_coat.z_as_relative = false
	_coat.visible = false
	var w := _wanted()
	_lay(w[0] if w[2] else "antes")
	if w[2] and w[3] != "" and w[3] != w[0]:
		_drop(w[3])
		for q in _loose: q.t = 1.0
	add_child(_coat)
	_crumb = Sprite2D.new()
	_crumb.z_index = 3
	_crumb.z_as_relative = false
	_crumb.visible = false
	add_child(_crumb)
	_step(0.0)


func _exit_tree() -> void:
	if _film != null: _film.close()


## What it should look like: [which ending, how far along it (0 to 1), is it over, what had made it worse].
func _wanted() -> Array:
	var t: Dictionary = Run.trouble
	var st = Troubles.state(def.id)
	if not t.is_empty() and t.def == def and t.after < 0:
		var best := ""
		for el in t.did: if t.did[el] > t.did.get(best, 0.0): best = el
		for el in SlideData.WORSE:
			if t.did.get(el, 0.0) <= -SlideData.WORSE_AT: t["worse"] = SlideData.WORSE[el] if t.get("worse", "") == "" else t.worse
		if best != "" and t.did[best] >= 4 and SlideData.BEGUN.has(best) and PairData.begun(t, best): return SlideData.BEGUN[best].slice(0, 1) + [0.0, false, t.get("worse", ""), SlideData.BEGUN[best][1]]
		if best != "" and t.did[best] >= 4: return [ending(best, drawn_out(t, best)), clampf(1 - t.v / maxf(1, t.peak), 0, 1), false, t.get("worse", "")]
		return [t.get("worse", "") if t.get("worse", "") != "" else "antes", 1.0, t.get("worse", "") != "", ""]
	if st != null and st.state == "done":
		var e := ending(st.get("el", "earth"), st.get("out", false))
		if st.get("pair", "") != "": return [st.pair, 1.0, true, "" if st.pair in SlideData.HAS_MUD else st.get("worse", "")]
		return [SlideData.AFTER.get(e, e) if Troubles.aftermath_left(def.id) <= 0 else e, 1.0, true, st.get("worse", "")]
	if st != null and st.state == "lost" and Troubles.ruined(def):
		return [st.worse if st.get("worse", "") != "" else SlideData.WORSE.get(st.get("by", ""), "cae"), 1.0, true, ""]
	return ["antes", 0.0, true, ""]


static func ending(el: String, out := false) -> String: return "absorber" if out else SlideData.CLEAR.get(el, "tierra")


## Did absorbing it do most of what this element did?
static func drawn_out(t: Dictionary, el: String) -> bool: return t.get("cdid", {}).get("absorb:" + el, 0.0) * 2 > absf(t.did.get(el, 0.0))


func _process(dt: float) -> void:
	if _marks != null and _marks.busy(): _marks.tick(dt)
	_step(dt)


func _step(dt: float) -> void:
	var w := _wanted()
	if _film == null and _look != w[0]:
		# still: nothing to wait for before the first place where it can be left
		var go: float = _goal(w)
		if go > 0 or w[2]: _begin(w[0])
	elif _film != null and _look != w[0] and _wait <= 0: _begin(w[0])      # (another element has done more by now)
	if _film != null: _run(dt, w)
	for s in _stones:
		if s.part != null:
			s.s.position = s.home + s.part.out[0]
			s.s.rotation = s.part.out[1]
			s.s.scale = Vector2.ONE * s.part.out[2]
	if _gone < 1:
		_gone = minf(1, _gone + dt / SlideData.FADE)
		for s in _old: s.modulate.a = 1 - _gone
		if _gone >= 1:
			for s in _old: s.queue_free()
			_old.clear()
	for q in _loose:
		q.t = minf(1, q.t + dt / 1.1)
		var u: float = 1 - pow(1 - q.t, 2.2)
		q.s.position = q.from.lerp(q.to, u) + Vector2(0, -.22 * SlideData.PX * absf(sin(u * PI * 2)) * (1 - u))
	_dress(dt)
	_crumbs(dt)


func on_its_way() -> bool:
	var w := _wanted()
	return _look != w[0] or _film != null and _t < minf(_goal(w), _film.secs) - .02


func _goal(w: Array) -> float:
	if w[2]: return INF
	if w.size() > 4: return w[4]
	var at: Array = SlideData.WAITS.get(w[0], [])
	var i := int(w[1] * (at.size() + 1)) - 1
	return at[mini(i, at.size() - 1)] if i >= 0 and not at.is_empty() else 0.0


func _begin(e: String) -> void:
	var had := _look
	# from the first drawing of all: if it isn't what there is, one goes as the other comes
	var same := _film == null and had == "antes"
	if _marks != null and not _marks.list.is_empty() and same: _marks.wipe()
	_wait = .2 if _marks != null and not _marks.list.is_empty() else 0.0
	if not same:
		for s in _old: s.queue_free()
		_old.clear()
		_old.append_array(_take())
		if had in SlideData.WORSE.values() or had == "cae": _extra = had
		_gone = 0.0
		_wait = 0.0
	if _film != null: _film.close()
	_look = e
	if e == "antes" or SlideData.AFTER.get(had, "") == e:      # (the ice has melted, or it is all as it was before you came)
		_film = null
		_pic.visible = false
		_lay(e)
		return
	_film = SlideFilm.new()
	_film.open(e)
	_pic.texture = _film.tex
	_pic.scale = Vector2.ONE * SlideData.PX / _film.px
	_pic.position = (SlideData.SIZE / 2 - SlideData.MID) * SlideData.PX
	_t = 0.0
	_to = 0.0
	_whole = false
	if not same and _extra != "" and not e in SlideData.HAS_MUD: _drop(_extra)


func _run(dt: float, w: Array) -> void:
	if _wait > 0:
		_wait -= dt
		if _wait > 0: return
	if not _pic.visible:
		_pic.visible = true
		for s in _take(): s.queue_free()
	_to = maxf(_to, minf(_goal(w), _film.secs))
	if _t < _to:
		_t = minf(_to, _t + dt)
		_stir = 0.0
		_film.show(_t)
	elif _t < _film.secs:
		# halfway: it strains, a little back and a little on
		_stir += dt * SlideData.STIR / _film.fps
		_film.show(_t - pingpong(_stir, _film.back()))
	else:
		_film.close()
		_film = null
		_pic.visible = false
		_lay(_look)


## The sprites that are laid now, out of its hands.
func _take() -> Array[Sprite2D]:
	var L: Array[Sprite2D] = []
	if _film != null and _pic.visible:
		var s: Sprite2D = _pic.duplicate()
		s.texture = ImageTexture.create_from_image(_film.tex.get_image())
		add_child(s)
		move_child(s, 0)
		L.append(s)
	L.append_array(_rest)
	for s in _stones: L.append(s.s)
	_rest.clear()
	_stones.clear()
	_marks = null
	return L


static func sheet(e: String) -> Array:
	if not _sheets.has(e): _sheets[e] = [HitMarks._read(load("res://assets/slide/%s.webp" % e)), JSON.parse_string(FileAccess.get_file_as_string("res://assets/slide/%s.json" % e))]
	return _sheets[e]


static func _cut(im: Image, r: Array) -> ImageTexture: return ImageTexture.create_from_image(im.get_region(Rect2i(r[0], r[1], r[2], r[3])))


func _flat(im: Image, q: Dictionary, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _cut(im, q.pic)
	s.position = (Vector2(q.c[0], q.c[1]) - SlideData.MID) * SlideData.PX
	s.z_index = z
	s.z_as_relative = false
	add_child(s)
	return s


## Every stone in its place, as that ending leaves them.
func _lay(e: String) -> void:
	_look = e
	var q := sheet(e)
	_rest.append(_flat(q[0], q[1].under, 1))
	_marks = HitMarks.new(SlideData.PX, true)
	_marks.held = true
	for d in q[1].stones:
		var s := _flat(q[0], d, 3)
		_marks.add(s, _cut(q[0], d.faces))
		_stones.append({"k": d.k, "s": s, "home": s.position, "at": Vector2(d.at[0], d.at[1]) - SlideData.MID, "r": float(d.r), "part": _marks.parts[-1]})
	if q[1].has("over"): _rest.append(_flat(q[0], q[1].over, 3))
	if _coat.get_parent() != null: move_child(_coat, -1)


## What had come down when it got worse, going to the sides as the road opens.
func _drop(e: String) -> void:
	for l in _loose: l.s.queue_free()
	_loose.clear()
	var q := sheet(e)
	for d in q[1].stones:
		if not (d.k[0] in ["n", "p"]): continue
		var s := _flat(q[0], d, 3)
		var p: Vector2 = (Vector2(d.at[0], d.at[1]) - SlideData.MID).rotated(-SlideData.LEAN)
		var side := 1.0 if p.x > .1 else -1.0
		var to := Vector2(side * maxf(absf(p.x), 1.75 + .9 * fposmod(d.r * 37.0, 1.0)), p.y * 1.1)
		_loose.append({"s": s, "from": s.position, "to": s.position + (to - p).rotated(SlideData.LEAN) * SlideData.PX, "t": 0.0})


## Frozen together by a spell, or bound by roots: laid over the stones while it lasts.
func _dress(dt: float) -> void:
	var t: Dictionary = Run.trouble
	var want: String = t.get("state", "") if not t.is_empty() and t.def == def and t.after < 0 and _film == null and _look == "antes" else ""
	if want in ["frozen", "bound"] and want != _coat_of:
		_coat_of = want
		_coat.texture = load("res://assets/slide/%s.webp" % want)
		_coat.position = (SlideData.SIZE / 2 - SlideData.MID) * SlideData.PX
		_coat.modulate.a = 0.0
	_coat.modulate.a = move_toward(_coat.modulate.a, 1.0 if want != "" and want == _coat_of else 0.0, dt / .6)
	_coat.visible = _coat.modulate.a > 0 and _coat_of != ""
	if not _coat.visible: _coat_of = ""


## It has not settled: now and then a pebble lets go of the western wall and hops down to the rest.
func _crumbs(dt: float) -> void:
	if _look != "antes" or _film != null or _stones.is_empty():
		_crumb.visible = false
		return
	_crumb_t += dt
	if _crumb_t < 0: return
	if not _crumb.visible:
		_crumb.visible = true
		_crumb.texture = _stones[randi_range(0, 3)].s.texture
		_crumb.set_meta("y", randf_range(-1.0, 1.0))
	var u := _crumb_t / .9
	var hop := absf(sin(u * PI * 3)) * (1 - u) * .28
	_crumb.position = (Vector2(-3.0 + .55 * (1 - pow(1 - u, 2)), _crumb.get_meta("y")).rotated(SlideData.LEAN) + Vector2(0, -hop)) * SlideData.PX
	_crumb.scale = Vector2.ONE * .34 * (1 + hop) * minf(1, (1 - u) * 6)
	if u >= 1:
		_crumb.visible = false
		_crumb_t = -randf_range(SlideData.CRUMB[0], SlideData.CRUMB[1])


## Is there a stone under this (in the world)? You climb over them, slowly; the ice lies over them.
func stony(where: Vector2) -> bool:
	var p := (where - position) / TroubleArt.TILE
	if _film != null or _look == "hielo" and absf(p.rotated(-SlideData.LEAN).x) < 1.1: return false
	return _stones.any(func(s): return s.r >= .3 and s.at.distance_to(p) < s.r * .95)


## Is one of its endings being shown?
static func moving() -> bool:
	for s in Run.zone.get_tree().get_nodes_in_group("marked"):
		if s is SlideScene: return s._film != null and s._t < s._film.secs
	return false


static func slows(at: Vector2) -> bool:
	if Run.zone == null or not Run.zone.is_inside_tree(): return false
	for s in Run.zone.get_tree().get_nodes_in_group("marked"):
		if s is SlideScene and s.position.distance_to(at) < 240: return s.stony(at)
	return false

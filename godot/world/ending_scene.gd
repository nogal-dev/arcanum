class_name EndingScene
extends TroubleScene
## A trouble with an ending of its own for each element, in the Cartographer's drawings (v0.204; CartScene and SlideScene came before it and go their own way).
## The film of an ending (SlideFilm) goes on a stretch with every spell, and to its end once it is over; then what it leaves is laid in layers. Left alone, the
## thing gets worse in steps. It decides nothing: Troubles does. What each one is like is a table (see WellData.SCENE):
##   folder, px, size, mid       its pictures: assets/<folder>, pixels a square, the sheet in squares and where the trouble's middle is in it
##   layers                      {name: how high it lies}
##   clear, clear_out            {element: ending} that help, thrown or created, and absorbed; worse, worse_out: those that harm
##   plain                       those that do neither, but are seen
##   mild                        {ending: the one shown in its place until it is lost}
##   strikes                     in those bad ones, the stretches that are seen whole, and once
##   waits, sinks                where each can be left halfway; from where to where the bad ones go with the bar
##   begun                       {element: the second it waits at} when another conjuring may go on from it (PairData.begun)
##   levels, turn, fade, stir; film: how high the film lies (3)
##   top                         how high the second film lies, where an ending has one (<ending>-top.frames), which goes with the first

var q: Dictionary
var _look := ""                  # the ending that is shown or laid ("antes": as it was found; "peor": as bad as it gets by itself)
var _level := -1
var _film: SlideFilm
var _pic: Sprite2D
var _top: SlideFilm              # what is over the rest
var _top_pic: Sprite2D
var _t := 0.0                    # where the film is, and how far it may go
var _to := 0.0
var _stir := 0.0
var _bits: Array[Sprite2D] = []  # what is laid now
var _old: Array[Sprite2D] = []   # what was there, going
var _gone := 1.0
var _mended := false             # it took the place of another
var _side := ""                  # the last thing done to it that counts: "help" or "harm"
var _was := [0.0, 0.0]
var _since := [0.0, 0.0]


func setup(d: Dictionary) -> void:
	def = d
	position = Vector2(d.x, d.y)
	scale = Vector2.ONE * TroubleArt.TILE / q.px
	add_to_group("endings")
	_pic = _sprite(null, q.get("film", 3))
	_pic.visible = false
	var w := _wanted()
	_lay(w[0])


func _exit_tree() -> void:
	if _film != null: _film.close()
	if _top != null: _top.close()


static func of(id: String) -> EndingScene:
	for s in Run.zone.get_tree().get_nodes_in_group("endings"): if s.def.id == id and not s.is_queued_for_deletion(): return s
	return null


## Is it still on its way to how it ends?
static func moving(id: String) -> bool:
	var s := of(id)
	return s != null and (s._film != null or s._look != s._wanted()[0] or s._busy())


## Something else of its own that isn't over yet.
func _busy() -> bool: return false


static func _out(t: Dictionary, el: String) -> bool: return absf(t.get("cdid", {}).get("absorb:" + el, 0.0)) * 2 > absf(t.did.get(el, 0.0))


## Has it still to get where it is going?
func on_its_way() -> bool:
	var w := _wanted()
	return _look != w[0] or _film != null and _t < minf(_goal(w), _film.secs) - .02


func _which(t: Dictionary, el: String, side: String) -> String:
	var out: Dictionary = q.get(side + "_out", {})
	return out[el] if out.has(el) and _out(t, el) else q[side].get(el, "")


## What it should look like: [which ending, how far along it (0 to 1), is it over].
func _wanted() -> Array:
	var t: Dictionary = Run.trouble
	var st = Troubles.state(def.id)
	if not t.is_empty() and t.def == def and t.after < 0:
		var sum := [0.0, 0.0]
		var top := ["", ""]
		for el in t.did:
			var i := int(t.did[el] < 0)
			sum[i] += absf(t.did[el])
			if _which(t, el, ["clear", "worse"][i]) != "" and absf(t.did[el]) > absf(t.did.get(top[i], 0.0)): top[i] = el
		for i in 2:
			var d: float = sum[i] - _was[i]
			if d > .01:
				_since[i] += d
				_since[1 - i] = 0.0
			_was[i] = sum[i]
			if _since[i] >= q.turn[i] and top[i] != "": _side = ["help", "harm"][i]
		if _side != "" and top[int(_side == "harm")] == "": _side = ""
		if _side == "help": return [_which(t, top[0], "clear"), clampf(1 - t.v / maxf(1, t.peak), 0, 1), false] + ([q.begun[top[0]]] if q.get("begun", {}).has(top[0]) and PairData.begun(t, top[0]) else [])
		if _side == "harm":
			var e := _which(t, top[1], "worse")
			# (made with the book, and about to be put right or not: all of it, not as far as the bar says)
			if Troubles.whole(t, top[1]): return [q.mild.get(e, e), 1.0, true]
			return [q.mild.get(e, e), clampf((t.v - 55) / 45, 0, 1), false]
		for el in q.plain: if t.marks.get(el, 0.0) > 0: return [q.plain[el], clampf(t.marks[el] * 3, 0, 1), false]
		return ["antes", 0.0, false]
	_side = ""
	_was = [0.0, 0.0]
	_since = [0.0, 0.0]
	if st != null and st.state == "done" and st.get("pair", "") != "": return [st.pair, 1.0, true]
	if st != null and st.state == "done": return [q.clear_out[st.el] if st.get("out", false) and q.clear_out.has(st.el) else q.clear.get(st.get("el", ""), q.clear.values()[0]), 1.0, true]
	if st != null and st.state == "lost" and Troubles.ruined(def): return [_lost(st), 1.0, true]
	return ["antes", 0.0, true]


func _lost(st: Dictionary) -> String:
	var by: String = st.get("by", "")
	return q.worse_out[by] if st.get("out", false) and q.worse_out.has(by) else q.worse.get(by, "peor")


func _process(dt: float) -> void:
	visible = not Spill.has_had(def)
	var w := _wanted()
	if _look != w[0] and (w[2] or _goal(w) > 0 or w[0] == "antes"): _begin(w[0])
	elif _film != null: _run(dt, w)
	elif _look == "antes": _sink()
	if _gone < 1:
		_gone = minf(1, _gone + dt / q.fade)
		for s in _old: s.modulate.a = 1 - _gone
		if _gone >= 1:
			for s in _old: s.queue_free()
			_old.clear()
	for s in _bits:
		if s.hframes > 1: s.frame = int(Run.time * q.live) % (s.hframes * s.vframes)


func _goal(w: Array) -> float:
	if w[2]: return INF
	if w.size() > 3: return w[3]
	if q.sinks.has(w[0]):
		var to := lerpf(q.sinks[w[0]][0], q.sinks[w[0]][1], w[1])
		# (what falls in an instant is never left halfway: a bolt would hang there)
		for s in q.get("strikes", {}).get(w[0], []): if to > s[0] and to < s[1]: return s[1]
		return to
	if w[0] in q.plain.values() and w[1] >= 1: return INF
	var at: Array = q.waits.get(w[0], [])
	var i := int(w[1] * (at.size() + 1)) - 1
	if _side == "help" and (_mended or not _look in ["antes", w[0]]): i = maxi(i, 0)      # (any help shows, on what had been made worse)
	return at[mini(i, at.size() - 1)] if i >= 0 and not at.is_empty() else 0.0


static var _info := {}
func info(e: String) -> Dictionary:
	var f := "res://assets/%s/%s.json" % [q.folder, e]
	if not _info.has(f): _info[f] = JSON.parse_string(FileAccess.get_file_as_string(f))
	return _info[f]


func _begin(e: String) -> void:
	_drop_top()
	if _look != "antes" or _level > 0 or _film != null: _leave_old()
	if _film != null: _film.close()
	_film = null
	_pic.visible = false
	if e in ["antes", "peor"]:
		_clear()
		_lay(e)
		return
	_mended = not _look in ["antes", "peor"]
	_look = e
	_film = SlideFilm.new()
	_film.open(e, q.folder)
	_pic.texture = _film.tex
	_pic.scale = Vector2.ONE * q.px / _film.px
	_pic.position = (q.size / 2 - q.mid) * q.px
	_t = 0.0
	_to = 0.0
	if not q.has("top") or not FileAccess.file_exists("res://assets/%s/%s-top.frames" % [q.folder, e]): return
	_top = SlideFilm.new()
	_top.open(e + "-top", q.folder)
	_top_pic = _sprite(_top.tex, _high(e))
	_top_pic.position = _pic.position


func _high(_e: String) -> int: return q.top


## What is over it all melts away.
func _drop_top() -> void:
	if _top == null: return
	_top.close()
	_top = null
	create_tween().tween_property(_top_pic, "modulate:a", 0.0, q.fade)
	get_tree().create_timer(q.fade + .05).timeout.connect(_top_pic.queue_free)
	_top_pic = null


func _run(dt: float, w: Array) -> void:
	_clear()
	_pic.visible = true
	_to = maxf(_to, minf(_goal(w), _film.secs))
	if _t < _to:
		var was := _t
		_t = minf(_to, _t + dt)
		_stir = 0.0
		_film.show(_t)
		_goes(was, _t)
	elif _t < _film.secs:
		# halfway: a little back and a little on
		_stir += dt * q.stir / _film.fps
		var back: float = _film.back()
		for x in q.get("strikes", {}).get(_look, []): if _t >= x[1]: back = minf(back, _t - x[1])
		_film.show(_t - (pingpong(_stir, back) if back > .01 else 0.0))
	else:
		_drop_top()
		_film.close()
		_film = null
		_pic.visible = false
		_lay(_look)
	if _top != null: _top.show(_film.at / _film.fps + .001)


## The film has gone from here to there (for what the game adds to it).
func _goes(_from: float, _until: float) -> void: pass


## Left alone it gets worse little by little.
func _sink() -> void:
	var t: Dictionary = Run.trouble
	var v: float = t.v if not t.is_empty() and t.def == def and t.after < 0 else 0.0
	var n := clampi(int((v - 50) / 50 * q.levels), 0, q.levels - 1)
	if n == _level: return
	_leave_old()
	_level = n
	_lay("antes")


func _sprite(tex: Texture2D, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.z_index = z
	s.z_as_relative = false
	add_child(s)
	return s


func _bit(file: String, at: Array, z: int) -> Sprite2D:
	var s := _sprite(load("res://assets/%s/%s.webp" % [q.folder, file]), z)
	s.position = (Vector2(at[0], at[1]) - q.mid) * q.px
	_bits.append(s)
	return s


func _clear() -> void:
	for s in _bits: s.queue_free()
	_bits.clear()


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
	_gone = 0.0


## Everything in its place, as that ending leaves it.
func _lay(e: String) -> void:
	_look = e
	if e in ["antes", "peor"]:
		_level = q.levels - 1 if e == "peor" else maxi(_level, 0)
		var at := info("antes")
		for l in q.layers: if at.has(l): _bit("stuck-%s-%d" % [l, _level], at[l][_level], q.layers[l])
	else:
		_level = -1
		var at := info(e)
		for l in q.layers: if at.has(l): _bit("%s-%s" % [e, l], at[l], q.layers[l])
		if at.get("live", false): _alive(e)
	for s in _old: move_child(s, -1)


## What never keeps still in it: sheets of drawings that go round, over its layers.
func _alive(_e: String) -> void: pass


func _loop(file: String, at: Vector2, z: int, grid := Vector2i(10, 3)) -> Sprite2D:
	var s := _bit(file, [at.x + q.mid.x, at.y + q.mid.y], z)
	s.hframes = grid.x
	s.vframes = grid.y
	return s

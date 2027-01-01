extends RefCounted
## What magic leaves on solid things (v0.200, MagicMarks, HitMarks): node tools/godot/test.mjs marks <part>
## rocks: an orb of each element on a big rock; forms: the other forms; foe: a creature's; slide, cart: the troubles' pieces; clean: what is
## left goes by itself; zones: every rock lies over itself; stones1, stones2: and every small one; cost; film-<rock|slide|cart>-<element>[-<form>]: filmed.
const PARTS := ["rocks", "forms", "foe", "slide1", "slide2", "slide3", "slide4", "cart1", "cart2", "cart3", "cart4", "clean", "zones", "stones1", "stones2", "cost"]
const ALL := ["fire", "frost", "lightning", "water", "earth", "steel", "plant", "sand", "wind", "steam", "light", "dark"]
var t
var main
var _n := 0
var _what := ""
var _aim := Vector2.ZERO


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args:
		if a.begins_with("film-"):
			await _film(a)
			return
	var only := args.filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _at(zone: String, p: Vector2, done := true) -> void:
	var over := {"state": "done", "el": "earth", "fit": "perfect", "at": 0.0}
	await t.from_save("late", zone, p, {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "sky": 300.0, "troubles": {"rockslide": over, "cartmud": over} if done else {}})
	for el in ALL + ["orb", "lance", "nova", "channel", "chain", "trap", "orbit"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(5)
	_empty()


func _empty() -> void:
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	Run.banner.t = 0.0


## The rock nearest the middle of things in this zone with room below it, and you there.
func _rock(i := 0) -> Array:
	var m := MagicMarks.here()
	var c: Vector2 = m.rocks[i][0]
	return [c, m]


func _stand(c: Vector2, far := 150.0) -> Vector2:
	for k in 16:
		var u := Vector2.DOWN.rotated((k + 1) / 2 * (1 if k % 2 else -1) * TAU / 16)
		var p := c + u * far
		if Run.zone.bad_step(p, 16) or Novas.lit(p, -u, far + 20, -1) < far - 52: continue
		return p
	return Vector2.INF


## Which rock has room round it.
func _good() -> Vector2:
	for q in MagicMarks.here().rocks:
		if _stand(q[0]) != Vector2.INF and q[0].x > 700 and q[0].y > 500: return q[0]
	return Vector2.INF


func _cast(el: String, form: String, secs := .1, tail := 1.2) -> void:
	var P: Player = t.player()
	Save.d.slots[0] = {"el": el, "form": form, "inf": null, "carry": []}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	for i in int((secs + tail) * 60):
		P.mana = P.max_mana
		P.hp = P.max
		main.world.test_input = {"move": Vector2.ZERO, "slots": [i < secs * 60, false, false, false], "aim": _aim, "run": false, "dash": false}
		await _frame()


func _frame() -> void:
	await t.step(1)
	if _what == "": return
	Run.TX.clear()
	Run.banner.t = 0.0
	Run.calls.clear()
	Run.quiet = true
	main.world.camera.offset = (_aim - Run.P.position) * .55
	_n += 1
	if _n % 2 == 0: await t.shot("look/mk-%s-%03d.jpg" % [_what, _n / 2])


func _list(c: Vector2) -> Array:
	for q in MagicMarks.here().rocks: if q[0] == c: return q[1].list if q[1] != null else []
	return []


func _p_rocks() -> void:
	await _at("quarry", Vector2(1680, 5680))
	var c := _good()
	t.player().position = _stand(c)
	_aim = c
	for el in ALL:
		await _cast(el, "orb")
		var l := _list(c)
		t.check(l.any(func(m): return m.el == el), "an orb of %s leaves its mark (%s)" % [el, l.map(func(m): return m.el)])
	await t.shot("look/mk-all.jpg")
	t.check(_list(c).size() <= HitMarks.MAX, "never more than it can show")


func _p_forms() -> void:
	await _at("quarry", Vector2(1680, 5680))
	var c := _good()
	t.player().position = _stand(c, 130)
	_aim = c
	for q in [["lance", "fire"], ["lance", "frost"], ["lance", "light"], ["lance", "steel"], ["channel", "fire"], ["channel", "water"], ["channel", "lightning"], ["channel", "steel"], ["nova", "frost"], ["nova", "steam"], ["nova", "earth"], ["nova", "light"]]:
		MagicMarks.here().free()
		MagicMarks.here()
		await _cast(q[1], q[0], 1.0 if q[0] == "channel" else .1, 1.4)
		t.check(_list(c).any(func(m): return m.el == q[1]), "%s of %s marks it (%s)" % [q[0], q[1], _list(c).map(func(m): return m.el)])
		t.check(_list(c).size() <= 3, "%s of %s, not a heap of them (%d)" % [q[0], q[1], _list(c).size()])


func _p_foe() -> void:
	await _at("quarry", Vector2(1680, 5680))
	var c := _good()
	var p := _stand(c)
	t.player().position = c + (c - p)
	_aim = c
	MagicMarks.hit("frost", c + c.direction_to(p) * 44, p.direction_to(c))
	t.check(_list(c).size() == 1, "whoever throws it")
	MagicMarks.hit("frost", c + c.direction_to(p) * 200, p.direction_to(c))
	t.check(_list(c).size() == 1, "and what is stopped by something else beside it doesn't")


func _scene(id: String) -> TroubleScene:
	for s in main.get_tree().get_nodes_in_group("marked"): if s.def.id == id: return s
	return null


func _trouble(zone: String, id: String, off: Vector2) -> TroubleScene:
	var d: Dictionary = TroubleData.TROUBLES.filter(func(x): return x.id == id)[0]
	await _at(zone, Vector2(d.x, d.y) + off, false)
	await t.step(30)
	if Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(5)
	_empty()
	_aim = Vector2(d.x, d.y)
	return _scene(id)


## Three of the elements (slide1..slide4, cart1..cart4).
var _part := 0
func _some() -> Array: return ALL.slice(_part * 3, _part * 3 + 3)
func _p_slide1() -> void: _part = 0; await _p_slide()
func _p_slide2() -> void: _part = 1; await _p_slide()
func _p_slide3() -> void: _part = 2; await _p_slide()
func _p_slide4() -> void: _part = 3; await _p_slide()
func _p_cart1() -> void: _part = 0; await _p_cart()
func _p_cart2() -> void: _part = 1; await _p_cart()
func _p_cart3() -> void: _part = 2; await _p_cart()
func _p_cart4() -> void: _part = 3; await _p_cart()


func _p_slide() -> void:
	var most := 0.0
	var s: TroubleScene
	for el in _some():
		s = await _trouble("quarry", "rockslide", Vector2(-230, 0))
		t.check(s != null and s._marks.parts.size() == 42 and s._marks.parts.all(func(p): return p.faces), "the rocks of the slide take marks")
		var v: float = Run.trouble.v
		await _cast(el, "orb", .1, .5)
		if s._look != "antes":
			t.check(s._look in [SlideScene.ending(el), SlideData.WORSE.get(el, "")], "%s: it is already on its way (%s)" % [el, s._look])      # (how, is slide.gd's)
			continue
		for p in s._marks.parts: most = maxf(most, p.out[0].length())
		t.check(s._marks.list.any(func(m): return m.el == el), "%s, on them (%d marks)" % [el, s._marks.list.size()])
		if el in MagicData.LATE: t.check(absf(Run.trouble.v - v) < 3, "%s: and it solves nothing" % el)
		await t.shot("look/mk-slide-%s.jpg" % el)
	t.check(most <= HitMarks.MOST * TroubleArt.PX + .5, "they never go far (%.1f)" % most)
	await t.step(240)
	t.check(s._marks == null or s._marks.parts.all(func(p): return p.out[0].length() < 1), "and come back to their places")


func _p_cart() -> void:
	for el in _some():
		var s: TroubleScene = await _trouble("marsh", "cartmud", Vector2(-170, 60))
		await _cast(el, "orb", .1, .5)
		if s._look != "antes":
			t.check(s._look in [CartScene.ending(el), CartData.WORSE.get(el, "")], "%s: it is already on its way (%s)" % [el, s._look])      # (how, is cart.gd's)
			continue
		t.check(s._marks.list.any(func(m): return m.el == el), "%s, on the cart" % el)
		await t.shot("look/mk-cart-%s.jpg" % el)


func _p_clean() -> void:
	await _at("quarry", Vector2(1680, 5680))
	var c := _good()
	var u := Vector2.UP
	MagicMarks.hit("water", c - u * 44, u)
	var m := MagicMarks.here()
	t.check(m.get_child_count() > 0, "it has a picture of its own")
	await t.step(60 * 9)
	t.check(_list(c).is_empty() and m.rocks.all(func(q): return q[1] == null), "once dry, it is as it was")
	MagicMarks.hit("fire", c - u * 44, u)
	await t.step(60 * 12)
	t.check(_list(c).size() == 1 and not m.rocks.filter(func(q): return q[0] == c)[0][1].busy(), "soot stays, and costs nothing any more")
	main.world.enter_zone("marsh", Vector2(3000, 2000))
	await t.step(5)
	t.check(MagicMarks.here() != m and MagicMarks.here().rocks.size() == 15, "another zone, other rocks")


## Each zone's rocks, to look at.
func _p_zones() -> void:
	for id in MarkData.SHEET:
		await _at(id, Vector2(1680, 1680))
		var c := Vector2.INF
		for q in MagicMarks.here().rocks: if q[0].x > 700 and q[0].y > 500 and q[0].x < Run.zone.size.x - 700 and q[0].y < Run.zone.size.y - 500: c = q[0]
		t.player().position = c + Vector2(0, 90)
		await t.step(20)
		_empty()
		await t.shot("look/mk-z-%s.png" % id)
		t.check(MagicMarks.here().rocks.size() > 5, id)


func _p_stones1() -> void: await _stones(0)
func _p_stones2() -> void: await _stones(3)
func _stones(from: int) -> void:
	for id: String in MarkData.SHEET.keys().slice(from, from + 3):
		await _at(id, Vector2(1680, 1680))
		var m := MagicMarks.here()
		var n := m.get_children().filter(func(v): return str(v.name).begins_with("Stones")).size()
		t.check(m.sheet.small.size() > 50 and n > 3, "%s: %d small ones in %d pieces of ground" % [id, m.sheet.small.size(), n])
		# where most of them are seen at once
		var best := [0, Vector2.ZERO]
		for q in m.sheet.small:
			var c := Vector2(q[0], q[1])
			if c.x < 600 or c.y < 400 or c.x > Run.zone.size.x - 600 or c.y > Run.zone.size.y - 400: continue
			var k: int = m.sheet.small.filter(func(o): return absf(o[0] - c.x) < 560 and absf(o[1] - c.y) < 340).size()
			if k > best[0]: best = [k, c]
		var under: Node = Run.zone.get_node("Over" if Run.zone.map.has("over") else "Tiles")
		t.check(m.get_index() > under.get_index() and m.z_index == under.z_index, "%s: over the picture they hide" % id)
		t.player().position = best[1] + Vector2(0, 70)
		await t.step(20)
		_empty()
		await t.shot("look/mk-s-%s.png" % id)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var got := []
		for show_ in [true, false, true, false]:
			for v in m.get_children(): if str(v.name).begins_with("Stones"): v.visible = show_
			for i in 10: await main.get_tree().process_frame
			var a := Time.get_ticks_usec()
			for i in 120: await main.get_tree().process_frame
			got.append((Time.get_ticks_usec() - a) / 120000.0)
		print("   %s: %d in sight, a frame %.2f ms with them, %.2f without" % [id, best[0], minf(got[0], got[2]), minf(got[1], got[3])])
		for v in m.get_children(): v.visible = true


func _p_cost() -> void:
	await _at("quarry", Vector2(1680, 5680))
	var c := _good()
	t.player().position = _stand(c)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await t.step(30)
	var got := []
	for k in 2:
		var a := Time.get_ticks_usec()
		for i in 120: await main.get_tree().process_frame
		got.append((Time.get_ticks_usec() - a) / 120000.0)
		for i in 24: MagicMarks.here()._of(MagicMarks.here().rocks.find_custom(func(q): return q[0] == c)).list.append({"el": ALL[i % 12], "p": _mid(c) + Vector2(cos(i) * .6, sin(i * 2.0) * .6), "h": 0.0, "r": .6, "way": Vector2.UP, "age": .5})
	print("   a frame: %.2f ms with none, %.2f with 24 new marks on one rock" % got)
	t.check(got[1] - got[0] < 3, "cheap enough")


func _mid(c: Vector2) -> Vector2: return c / 48.0


func _film(a: String) -> void:
	var q := a.split("-")
	_what = ""
	match q[1]:
		"rock":
			await _at("crag", Vector2(3000, 9000))
			var c := _good()
			t.player().position = _stand(c)
			_aim = c
		"slide":
			await _trouble("quarry", "rockslide", Vector2(-230, 0))
		"cart":
			await _trouble("marsh", "cartmud", Vector2(-170, 60))
	if q[1] != "rock" and _stand(_aim, 170) != Vector2.INF: t.player().position = _stand(_aim, 170)
	main.world.camera.zoom = Vector2.ONE * 1.6
	await t.step(50)
	_empty()
	_what = a.trim_prefix("film-")
	var form: String = q[3] if q.size() > 3 else "orb"
	await _cast(q[2], form, 1.6 if form == "channel" else .1, 1.3)
	await _cast(q[2], form, .1, 2.6)

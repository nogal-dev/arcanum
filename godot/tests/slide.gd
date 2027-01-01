extends RefCounted
## Dunstan's rockslide (v0.202, SlideScene, SlideFilm): node tools/godot/test.mjs slide <part>
## ends1, ends2: every ending, conjured; spells: with spells, bit by bit; worse: what brings down more, and mending it after; lost: when nobody
## comes; states: frozen and bound; after: the ice melts, and it waits for you as you left it; walk: climbing over it; cost;
## film-<element>[-absorb|-orb|-lost|-mend]: one of them, filmed.
const PARTS := ["ends1", "ends2", "spells", "worse", "lost", "states", "after", "walk", "cost"]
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
			await _film(a.trim_prefix("film-").split("-"))
			return
	var only := args.filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _at(st := {}, off := Vector2(-20, 190)) -> SlideScene:
	var d := Troubles.def("rockslide")
	_aim = Vector2(d.x, d.y)
	await t.from_save("late", "quarry", _aim + off, {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "troubles": {} if st.is_empty() else {"rockslide": st}})
	for el in MagicData.ELS + ["orb", "lance", "nova", "channel"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if st.is_empty() and Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(3)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	return _scene()


func _scene() -> SlideScene:
	for s in main.get_tree().get_nodes_in_group("marked"): if s is SlideScene: return s
	return null


func _frame() -> void:
	await t.step(1)
	Run.fight = 0.0
	if _what == "": return
	Run.TX.clear()
	Run.banner.t = 0.0
	Run.calls.clear()
	Run.bubble = {}
	Run.quiet = true
	main.world.camera.offset = (_aim - Run.P.position) * .8
	_n += 1
	if _n % 2 != 0: return
	await RenderingServer.frame_post_draw
	var im: Image = main.get_viewport().get_texture().get_image()
	var side := im.get_height()
	var c: Vector2 = main.get_viewport().get_canvas_transform() * (_aim + Vector2(0, 45)) * im.get_width() / main.get_viewport().get_visible_rect().size.x
	im = im.get_region(Rect2i(clampi(int(c.x - side * .44), 0, im.get_width() - int(side * .88)), 0, int(side * .88), int(side * .88)))
	im.save_jpg(ProjectSettings.globalize_path("res://../test/look/sl-%s-%03d.jpg" % [_what, _n / 2]), .92)


## Until no film is running (or it waits), at most so many seconds.
func _play(s: SlideScene, secs := 7.0) -> void:
	for i in int(secs * 60):
		await _frame()
		if s._film == null and i > 20 and s._gone >= 1: return


func _conj(el: String, verb := "create", v := 30.0) -> void:
	if Run.trouble.is_empty(): return
	Run.trouble.v = v
	Run.trouble.peak = maxf(v, Run.trouble.peak)
	Run.trouble.blessed = true
	# (here only what each one leaves: the questions between one and the next are in tests/pairs.gd)
	Run.trouble.tried = true
	Run.trouble.first = ""
	Troubles.conjure(el, verb)
	if not Run.trouble.is_empty(): Run.trouble.chain = {}


func _ends(list: Array) -> void:
	for q in list:
		var s := await _at()
		t.check(s != null and s._look == "antes" and s._stones.size() == 42, "%s: it lies across the road" % q[0])
		_conj(q[0], q[1], 14.0)
		await t.step(10)
		t.check(s._film != null and s._look == q[2], "%s: its own ending begins (%s)" % [q[0], s._look])
		await _play(s)
		var st = Troubles.state("rockslide")
		t.check(st != null and st.state == "done", "%s clears it" % q[0])
		t.check(s._film == null and s._look == q[2] and s._stones.size() == SlideScene.sheet(q[2])[1].stones.size() and s._marks.parts.size() == s._stones.size(),
			"%s: and it is stones again, %d of them" % [q[0], s._stones.size()])
		await t.shot("look/sl-end-%s%s.jpg" % [q[0], "-out" if q[1] == "absorb" else ""])


func _p_ends1() -> void: await _ends([["earth", "create", "tierra"], ["steel", "create", "acero"], ["lightning", "create", "rayo"], ["earth", "absorb", "absorber"]])
func _p_ends2() -> void: await _ends([["plant", "create", "planta"], ["sand", "create", "arena"], ["fire", "create", "fuego"], ["frost", "create", "hielo"]])


func _hit(el: String, n := 1, dmg := 25.0) -> void:
	for i in n:
		if Run.trouble.is_empty() or Run.trouble.after >= 0: return
		Troubles.hit(Run.trouble.ent, dmg, el, "orb")


func _p_spells() -> void:
	for q in [["earth", "tierra"], ["lightning", "rayo"], ["water", "lodo"]]:
		var s := await _at()
		Run.trouble.v = 50.0
		Run.trouble.peak = 50.0
		_hit(q[0], 1, 8.0)
		await t.step(20)
		t.check(s._film == null and s._look == "antes", "%s: a first touch only marks it" % q[0])
		var seen: Array = []
		for i in 30:
			if Run.trouble.is_empty() or Run.trouble.after >= 0: break
			Run.trouble.recent = 0.0
			_hit(q[0], 1)
			await t.step(40)
			if s._film != null and not s._whole and Run.trouble.get("after", 0) < 0: seen.append(snappedf(s._to, .01))
		var steps := {}
		for x in seen: steps[x] = true
		t.check(q[1] == "lodo" or not steps.is_empty(), "%s: it goes on a stretch at a time %s" % [q[0], steps.keys()])
		var up := seen.duplicate()
		up.sort()
		t.check(seen == up, "never back")
		await _play(s)
		t.check(Troubles.state("rockslide").state == "done" and s._look == q[1] and s._film == null, "%s: cleared, %s" % [q[0], s._look])
		await t.shot("look/sl-spell-%s.jpg" % q[0])


func _p_worse() -> void:
	for q in [["water", "agua"], ["wind", "viento"], ["steam", "vapor"]]:
		var s := await _at()
		_conj(q[0], "create", 30.0)
		await _play(s, 6)
		t.check(s._look == q[1] and not Run.trouble.is_empty() and Run.trouble.after < 0, "%s: more on the road than before (%s)" % [q[0], s._look])
		await t.shot("look/sl-worse-%s.jpg" % q[0])
		_hit("earth", 12)
		await t.step(12)
		t.check(not s._loose.is_empty() and s._look == "tierra", "%s: and it can still be mended, what came down rolls aside (%d)" % [q[0], s._loose.size()])
		await t.step(20)
		await t.shot("look/sl-mend-%s.jpg" % q[0])
		await _play(s)
		t.check(Troubles.state("rockslide").get("worse", "") == q[1], "it is kept")
		t.check(s._loose.all(func(l): return absf(((l.to / SlideData.PX) as Vector2).rotated(-SlideData.LEAN).x) > 1.3), "the road is open")
		await t.shot("look/sl-mended-%s.jpg" % q[0])


func _p_lost() -> void:
	var s := await _at()
	Run.trouble.v = 100.0
	Run.trouble.down = 99.0
	await _play(s, 6)
	var st = Troubles.state("rockslide")
	t.check(st != null and st.state == "lost" and s._look == "cae", "nobody came: more hill comes down by itself (%s)" % s._look)
	await t.shot("look/sl-lost.jpg")
	Troubles.leave()
	st.at = -1e6
	await t.step(60)
	t.check(s._look == "antes" and s._film == null and s._stones.size() == 42, "and much later it is as it was, to be tried again")


func _p_states() -> void:
	for q in [["frost", "frozen"], ["plant", "bound"]]:
		var s := await _at()
		for i in 12:
			if Run.trouble.state != q[1]: _hit(q[0]); Run.trouble.v = 50.0
		await t.step(50)
		t.check(Run.trouble.state == q[1] and s._coat.visible and s._coat.modulate.a > .9, "%s: %s, and it shows" % q)
		await t.shot("look/sl-%s.jpg" % q[1])
		_hit("fire")
		await t.step(60)
		t.check(not s._coat.visible, "fire takes it away")


func _p_after() -> void:
	var s := await _at({"state": "done", "el": "frost", "fit": "works", "at": 0.0})
	Save.d.troubles.rockslide.at = Save.d.played
	s = await _at({"state": "done", "el": "frost", "fit": "works", "at": Save.d.played})
	t.check(s._look == "hielo" and s._film == null, "the ramp is there when you come back")
	Save.d.troubles.rockslide.at = -1e6
	await t.step(50)
	t.check(s._look == "absorber" and s._film == null, "and once it melts the middle has been carted off")
	for q in [["earth", false, "tierra"], ["earth", true, "absorber"], ["water", false, "lodo"]]:
		s = await _at({"state": "done", "el": q[0], "fit": "good", "at": -1e6, "out": q[1]})
		t.check(s._look == q[2] and not s._pic.visible, "%s: for good" % q[2])
	s = await _at({"state": "done", "el": "earth", "fit": "perfect", "at": 0.0, "worse": "viento"})
	t.check(s._loose.size() > 5 and s._loose.all(func(l): return l.t >= 1), "what had come down lies at the sides")


func _p_walk() -> void:
	var s := await _at()
	t.check(s.stony(_aim), "there is stone in the middle")
	var P: Player = t.player()
	var from := P.position.y
	var was := 0.0
	for i in 400:
		main.world.test_input = {"move": Vector2.UP, "slots": [false, false, false, false], "aim": _aim, "run": false, "dash": false}
		Run.trouble.v = 30.0
		await t.step(1)
		was = maxf(was, 1.0 if SlideScene.slows(P.position) else 0.0)
		if P.position.y < _aim.y - 190: break
	main.world.test_input = {}
	t.check(was > 0, "it slows you")
	t.check(P.position.y < _aim.y - 180, "but you get over it (%d)" % int(from - P.position.y))
	s = await _at({"state": "done", "el": "earth", "fit": "perfect", "at": 0.0})
	t.check(not s.stony(_aim), "open, you walk through")


func _p_cost() -> void:
	for e in ["acero", "fuego", "viento"]:
		var f := SlideFilm.new()
		f.open(e)
		var worst := 0.0
		var all := 0.0
		for i in f.count:
			await main.get_tree().process_frame
			await main.get_tree().process_frame
			var a := Time.get_ticks_usec()
			f.show((i + .5) / f.fps)
			var d := (Time.get_ticks_usec() - a) / 1000.0
			worst = maxf(worst, d)
			all += d
		f.close()
		print("      %s: %.2f ms a drawing, %.2f the worst" % [e, all / f.count, worst])
		t.check(all / f.count < 5, "%s runs easily" % e)
	var a := Time.get_ticks_usec()
	var s := SlideFilm.new()
	s.open("tierra")
	print("      opening one: %.1f ms" % ((Time.get_ticks_usec() - a) / 1000.0))
	s.close()
	SlideScene._sheets.clear()
	a = Time.get_ticks_usec()
	SlideScene.sheet("tierra")
	print("      reading a sheet: %.1f ms" % ((Time.get_ticks_usec() - a) / 1000.0))
	var sc := _scene() if _scene() != null else await _at()
	a = Time.get_ticks_usec()
	for x in sc._take(): x.queue_free()
	sc._lay("tierra")
	print("      laying the stones: %.1f ms" % ((Time.get_ticks_usec() - a) / 1000.0))


func _film(q: PackedStringArray) -> void:
	var way: String = q[1] if q.size() > 1 else "create"
	var s := await _at({}, Vector2(-35, 165))
	main.world.camera.zoom = Vector2.ONE * .98
	await t.step(60)
	_what = "-".join(q)
	for i in 30: await _frame()
	match way:
		"orb":
			Run.trouble.v = 55.0
			Run.trouble.peak = 55.0
			Save.d.slots[0] = {"el": q[0], "form": "orb", "inf": null, "carry": []}
			for i in 900:
				if Run.trouble.is_empty() or Run.trouble.after >= 0: break
				Run.P.mana = Run.P.max_mana
				if i % 70 == 0: Run.cds = [0.0, 0.0, 0.0, 0.0]
				main.world.test_input = {"move": Vector2.ZERO, "slots": [i % 70 < 6, false, false, false], "aim": _aim, "run": false, "dash": false}
				await _frame()
			main.world.test_input = {}
		"lost":
			Run.trouble.v = 100.0
			Run.trouble.down = 99.0
		"mend":
			_conj(q[0], "create", 30.0)
			await _play(s, 5)
			_hit("earth", 12)
		_:
			Run.trouble.v = 14.0
			Run.trouble.peak = 50.0
			Run.trouble.blessed = true
			Run.P.mana = Run.P.max_mana
			t.conjure(q[0], way)
			for i in 200:
				await _frame()
				if s._film != null: break
	await _play(s)
	for i in 40: await _frame()

extends "res://tests/slide.gd"
## Pell's farmhouse on fire (v0.208, FarmScene): node tools/godot/test.mjs farm <part>
## way1, way2, way3: every ending that puts it out, conjured; bits: with spells, bit by bit; bad1, bad2: what makes it worse, lost, and put out before that; alone: nobody comes;
## back: as you left it; price; film-<element>[-absorb|-orb|-lost|-mend|-night]: one of them, filmed.
const FARM := ["way1", "way2", "way3", "bits", "bad1", "bad2", "alone", "back", "price"]


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args:
		if a.begins_with("film-"):
			await _movie(a.trim_prefix("film-").split("-"))
			return
	var only := args.filter(func(a): return a in FARM)
	for part in FARM:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _farm(st := {}, off := Vector2(262, 10)) -> FarmScene:
	var d := Troubles.def("farmfire")
	_aim = Vector2(d.x, d.y)
	Run.open_deed = {}
	await t.from_save("fire", "hub", _aim + off, {"notes": [], "hearth": {}, "cross": {}, "deeds": [], "troubles": {} if st.is_empty() else {"farmfire": st}})
	for el in MagicData.ELS + ["orb", "lance", "nova", "channel"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if st.is_empty() and Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(60)
	Run.fight = 0.0
	return EndingScene.of("farmfire")


func _roll(s: FarmScene, secs := 9.0) -> void:
	for i in int(secs * 60):
		await _frame()
		if s._film == null and i > 20 and s._gone >= 1: return


func _shows(s: FarmScene, e: String) -> bool: return s._look == e and s._film == null


func _alight(s: FarmScene) -> float: return s._bright[0] + s._bright[1] + s._bright[2] + s._bright[3]


func _ways(list: Array) -> void:
	for q in list:
		var s := await _farm()
		t.check(s != null and s._look == "antes" and s.visible and s._fire.visible and _alight(s) > 3.8, "%s: four fires burn on the roof (%.2f)" % [q[0], _alight(s)])
		_conj(q[0], q[1], 14.0)
		await t.step(10)
		t.check(s._film != null and s._look == q[2] and EndingScene.moving("farmfire"), "%s: its own ending (%s)" % [q[0], s._look])
		for i in 3:
			await t.step(60)
			await t.shot("look/fa-%s-%d.jpg" % [q[2], i])
		await _roll(s)
		t.check(Troubles.state("farmfire").state == "done" and _shows(s, q[2]) and not EndingScene.moving("farmfire"), "%s: done, and it stays so" % q[0])
		t.check(_alight(s) < .05 and not s._fire.visible and s._burnt.visible and not s._ruin.visible, "%s: out, and the house stands (%.2f)" % [q[0], _alight(s)])
		await t.step(30)
		await t.shot("look/fa-%s-z.jpg" % q[2])


func _p_way1() -> void: await _ways([["water", "create", "agua"], ["sand", "create", "arena"], ["earth", "create", "tierra"]])
func _p_way2() -> void: await _ways([["frost", "create", "hielo"], ["steel", "create", "acero"]])
func _p_way3() -> void: await _ways([["steam", "create", "vapor"], ["fire", "absorb", "absorber"]])


func _p_bits() -> void:
	for q in [["water", "agua"], ["earth", "tierra"]]:
		var s := await _farm()
		Run.trouble.v = 60.0
		Run.trouble.peak = 60.0
		var seen: Array = []
		var lit: Array = []
		for i in 40:
			if Run.trouble.is_empty() or Run.trouble.after >= 0: break
			_hit(q[0], 1)
			await t.step(40)
			if s._film != null and not Run.trouble.is_empty() and Run.trouble.after < 0:
				seen.append(snappedf(s._to, .01))
				lit.append(_alight(s))
		await t.shot("look/fa-bits-%s.jpg" % q[1])
		var up := seen.duplicate()
		up.sort()
		t.check(seen == up and not seen.is_empty(), "%s: on, a stretch at a time, never back %s" % [q[0], seen])
		t.check(lit.size() > 1 and lit[-1] < lit[0], "%s: and the fire goes down with it %s" % [q[0], lit.map(func(x): return snappedf(x, .1))])
		await _roll(s)
		t.check(Troubles.state("farmfire").state == "done" and _shows(s, q[1]), "%s: out" % q[0])


func _bad(list: Array) -> void:
	for q in list:
		var s := await _farm()
		_conj(q[0], "create", 70.0)
		await t.step(230)
		t.check(s._look == q[1] and _alight(s) >= 3.9, "%s: worse, and it shows (%s, %.2f)" % [q[0], s._look, _alight(s)])
		await t.shot("look/fa-worse-%s.jpg" % q[1])
		_hit("water", 2)
		await t.step(70)
		t.check(s._look == "agua" and s._to > 0, "%s: and it can be put out (%s)" % [q[0], s._look])
		_conj(q[0], "create", 90.0)
		await t.step(20)
		Run.trouble.v = 100.0
		await t.step(330)
		await t.shot("look/fa-full-%s.jpg" % q[1])
		Run.trouble.v = 100.0
		Run.trouble.down = 99.0
		await t.step(30)
		await _roll(s)
		await t.step(60)
		t.check(Troubles.state("farmfire").state == "lost" and _shows(s, "planta" if q[0] == "plant" else "peor"), "%s: lost that way (%s)" % [q[0], s._look])
		t.check(s._ruin.visible and s._ruin.self_modulate.a > .99 and not s._burnt.visible and not s._fire.visible, "%s: and only ruins are left" % q[0])
		t.check(s._bits.all(func(b): return b.hframes == 1 or not b.visible), "%s: nothing goes on burning" % q[0])
		await t.shot("look/fa-lost-%s.jpg" % q[1])


func _p_bad1() -> void: await _bad([["wind", "viento"], ["fire", "fuego"]])
func _p_bad2() -> void: await _bad([["lightning", "rayo"], ["plant", "planta"]])


func _p_alone() -> void:
	var s := await _farm()
	var c: Array = []
	for v in [30, 70, 99]:
		Run.trouble.v = v
		await t.step(70)
		c.append(s._grown[3])
		await t.shot("look/fa-alone-%d.jpg" % v)
	t.check(c[0] < c[1] and c[1] < c[2], "the fire grows %s" % [c])
	Run.trouble.v = 100.0
	Run.trouble.down = 99.0
	await t.step(120)
	t.check(s._look == "peor" and s._ruin.visible, "nobody came: %s" % s._look)
	await t.shot("look/fa-alone-lost.jpg")
	Troubles.leave()
	Save.d.troubles.farmfire.at = -1e6
	await t.step(60)
	t.check(s._look == "antes" and not s._ruin.visible, "and much later it stands again, and can burn once more")


func _p_back() -> void:
	for q in [["water", "agua"], ["steel", "acero"], ["frost", "hielo"], ["sand", "arena"], ["steam", "vapor"]]:
		var s := await _farm({"state": "done", "at": 1e9, "el": q[0], "fit": "good", "out": false})
		t.check(_shows(s, q[1]) and s.visible and not s._fire.visible, "%s: as you left it" % q[0])
		await t.shot("look/fa-back-%s.jpg" % q[1])
	var s := await _farm({"state": "done", "at": -1e6, "el": "sand", "fit": "perfect", "out": false})
	t.check(not s.visible, "and in time the roof is mended")
	s = await _farm({"state": "lost", "at": 1e9, "by": "plant", "fit": "", "razed": true})
	t.check(s._look == "planta" and s._ruin.visible and not s._burnt.visible, "lost to the brambles: ruins")
	await t.shot("look/fa-back-planta.jpg")


func _p_price() -> void:
	var s := await _farm()
	var rid: RID = t.main.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	for w in ["antes", "viento"]:
		if w == "viento":
			_conj("wind", "create", 99.0)
			await t.step(240)
		var gpu := 0.0
		for i in 120:
			await t.step(1)
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid) / 120
		var with := gpu
		s.scale *= .0001
		gpu = 0.0
		await t.step(5)
		for i in 60:
			await t.step(1)
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid) / 60
		s.scale *= 10000
		t.check(with - gpu < 6, "%s: the whole fire, %.2f ms of %.2f" % [w, with - gpu, with])


func _movie(w: Array) -> void:
	var el: String = w[0]
	var way: String = w[1] if w.size() > 1 else ""
	var s := await _farm()
	Run.calls.clear()
	Run.quiet = true
	main.hud.visible = false
	var n := "sl-farm-%s%s" % [el, "-" + way if way != "" else ""]
	if way in ["lost", "mend"]: _conj(el, "create", 75.0)
	elif way == "orb": Run.trouble.v = 62.0
	else: Run.trouble.peak = 70.0
	for f in 330:
		if way in ["", "absorb"] and f == 15: _conj(el, "absorb" if way == "absorb" else "create", 14.0)
		if way == "orb" and f % 12 == 6 and f < 230 and not Run.trouble.is_empty() and Run.trouble.after < 0: _hit(el, 1)
		if way == "mend" and f == 110: _conj("water", "create", 14.0)
		if way == "lost" and f == 200 and not Run.trouble.is_empty():
			Run.trouble.v = 100.0
			Run.trouble.down = 99.0
		Run.calls.clear()
		Run.TX.clear()
		Run.bubble = {}
		Run.banner.t = 0.0
		Run.open_deed = {}
		await t.step(2)
		t.main.get_viewport().get_texture().get_image().save_jpg("res://../test/look/%s-%03d.jpg" % [n, f], .9)
	t.check(s != null, "%s: filmed" % n)

extends "res://tests/slide.gd"
## Odo's caravan in the fog (v0.207, FogScene): node tools/godot/test.mjs fog <part>
## way1, way2, way3: every ending that gets them out, conjured; bits: with spells, bit by bit; bad1, bad2: what makes it worse, lost, and mended before that; thrown: earth
## and steel; alone: nobody comes; back: as you left it; feet: what stops them; price; film-<element>[-absorb|-orb|-lost|-mend]: one of them, filmed.
const FOG := ["way1", "way2", "way3", "bits", "bad1", "bad2", "thrown", "alone", "back", "feet", "price"]


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args:
		if a.begins_with("film-"):
			await _movie(a.trim_prefix("film-").split("-"))
			return
	var only := args.filter(func(a): return a in FOG)
	for part in FOG:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _fog(st := {}, off := Vector2(-170, 78)) -> FogScene:
	var d := Troubles.def("fogroad")
	_aim = Vector2(d.x, d.y)
	Run.open_deed = {}
	await t.from_save("fog", "crag", _aim + off, {"notes": [], "hearth": {}, "cross": {}, "deeds": [], "troubles": {} if st.is_empty() else {"fogroad": st}})
	for el in MagicData.ELS + ["orb", "lance", "nova", "channel"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if st.is_empty() and Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(3)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	return EndingScene.of("fogroad")


func _roll(s: FogScene, secs := 8.0) -> void:
	for i in int(secs * 60):
		await _frame()
		if s._film == null and i > 20 and s._gone >= 1: return


func _shows(s: FogScene, e: String) -> bool: return s._look == e and s._film == null


func _whereis(s: FogScene, n := "cart") -> Vector2: return s._cart[n][0].position / FogData.PX


func _ways(list: Array) -> void:
	for q in list:
		var s := await _fog()
		t.check(s != null and s._look == "antes" and s.cover(Vector2(0, 2)) > .5 and _whereis(s).distance_to(Vector2(-1.7, 2.07)) < .1, "%s: they are in the grass, in the fog (%.2f)" % [q[0], s.cover(Vector2(0, 2))])
		_conj(q[0], q[1], 14.0)
		await t.step(10)
		t.check(s._film != null and s._look == q[2] and EndingScene.moving("fogroad"), "%s: its own ending (%s)" % [q[0], s._look])
		await t.step(160)
		await t.shot("look/fg-%s-a.jpg" % q[2])
		await _roll(s)
		t.check(Troubles.state("fogroad").state == "done" and _shows(s, q[2]) and not EndingScene.moving("fogroad"), "%s: done, and it stays so" % q[0])
		t.check(_whereis(s).distance_to(Vector2(3.37, .83)) < .1 and s.cover(Vector2(3.4, .8)) < .5, "%s: the cart is on the road and can be seen %s %.2f" % [q[0], _whereis(s), s.cover(Vector2(3.4, .8))])
		await t.shot("look/fg-%s-b.jpg" % q[2])


func _p_way1() -> void: await _ways([["steel", "create", "acero"], ["earth", "create", "tierra"], ["plant", "create", "planta"]])
func _p_way2() -> void: await _ways([["wind", "create", "viento"], ["fire", "create", "fuego"]])
func _p_way3() -> void: await _ways([["lightning", "create", "rayo"], ["steam", "absorb", "absorber"]])


func _p_bits() -> void:
	for q in [["wind", "viento"], ["fire", "fuego"]]:
		var s := await _fog()
		Run.trouble.v = 50.0
		Run.trouble.peak = 50.0
		var seen: Array = []
		var still := true
		for i in 40:
			if Run.trouble.is_empty() or Run.trouble.after >= 0: break
			_hit(q[0], 1)
			await t.step(40)
			if s._film != null and not Run.trouble.is_empty() and Run.trouble.after < 0:
				seen.append(snappedf(s._to, .01))
				still = still and _whereis(s).distance_to(Vector2(-1.7, 2.07)) < .3
		var up := seen.duplicate()
		up.sort()
		t.check(seen == up and not seen.is_empty(), "%s: on, a stretch at a time, never back %s" % [q[0], seen])
		t.check(still, "%s: they don't set off until it is clear" % q[0])
		await _roll(s)
		t.check(Troubles.state("fogroad").state == "done" and _shows(s, q[1]), "%s: out" % q[0])


func _bad(list: Array) -> void:
	for q in list:
		var s := await _fog()
		_conj(q[0], "create", 55.0)
		await t.step(230)
		t.check(s._look == q[1] and s.cover(Vector2(0, 1)) > .75, "%s: worse, and it shows (%s, %.2f)" % [q[0], s._look, s.cover(Vector2(0, 1))])
		await t.shot("look/fg-worse-%s.jpg" % q[1])
		_hit("wind", 2)
		await t.step(50)
		t.check(s._look == "viento" and s._to > 0, "%s: and it can be mended (%s)" % [q[0], s._look])
		_conj(q[0], "create", 90.0)
		Run.trouble.v = 100.0
		Run.trouble.down = 99.0
		await t.step(30)
		await _roll(s)
		t.check(Troubles.state("fogroad").state == "lost" and _shows(s, q[1]), "%s: lost that way (%s)" % [q[0], s._look])
		await t.step(20)
		await t.shot("look/fg-lost-%s.jpg" % q[1])


func _p_bad1() -> void: await _bad([["frost", "hielo"], ["water", "agua"]])
func _p_bad2() -> void: await _bad([["steam", "vapor"], ["sand", "arena"]])


func _p_thrown() -> void:
	for q in [["earth", "grietas"], ["steel", "cuchillas"]]:
		var s := await _fog()
		Run.trouble.v = 60.0
		_hit(q[0], 6)
		await t.step(200)
		t.check(s._look == q[1], "%s, thrown: worse (%s)" % [q[0], s._look])
		await t.shot("look/fg-thrown-%s.jpg" % q[0])


func _p_alone() -> void:
	var s := await _fog()
	var c: Array = []
	for v in [52, 68, 84, 99]:
		Run.trouble.v = v
		await t.step(70)
		c.append(s.cover(Vector2(0, 1)))
		await t.shot("look/fg-alone-%d.jpg" % v)
	t.check(c[0] < c[1] and c[1] < c[2] and c[2] < c[3], "thicker and thicker %s" % [c])
	Run.trouble.v = 100.0
	Run.trouble.down = 99.0
	await t.step(60)
	t.check(s._look == "peor", "nobody came: %s" % s._look)
	t.check(s._cart.mule[0].visible, "the mule doesn't go before your eyes")
	Troubles.leave()
	Save.d.troubles.fogroad.at = -1e6
	await t.step(60)
	t.check(s._look == "antes", "and much later it can be tried once more")


func _p_back() -> void:
	for q in [["steel", "acero"], ["plant", "planta"], ["fire", "fuego"], ["lightning", "rayo"]]:
		var s := await _fog({"state": "done", "at": -1e5, "el": q[0], "fit": "good", "out": false})
		await t.step(40)
		t.check(_shows(s, q[1]) and not s._fog.visible and s._live.is_empty() and _whereis(s).distance_to(Vector2(3.37, .83)) < .1, "%s: as you left it, with no fog" % q[0])
		var odo = Run.people.odo.at if Run.people.has("odo") else null
		t.check(odo is Vector2 and odo.distance_to(Vector2(5664, 9389)) < 60, "Odo where he always stands %s" % odo)
		await t.shot("look/fg-back-%s.jpg" % q[1])
	var s := await _fog({"state": "done", "at": 0, "el": "wind", "fit": "perfect"})
	Save.d.troubles.fogroad.at = Save.d.played
	t.check(s != null, "")
	s = await _fog({"state": "lost", "at": 1e9, "by": "frost", "fit": "", "razed": false})
	await t.step(20)
	t.check(s._look == "hielo" and not s._cart.mule[0].visible and s._cart.cart[0].visible, "lost to the ice: the cart is there, the mule is not")


func _p_feet() -> void:
	var s := await _fog({"state": "done", "at": -1e5, "el": "steel", "fit": "perfect", "out": false})
	await t.step(20)
	Run.P.position = _aim + Vector2(0, 5.4) * 48
	main.world.test_input = {"move": Vector2.DOWN}
	await t.step(90)
	var y: float = (Run.P.position.y - _aim.y) / 48
	t.check(y < 6.5, "the chain keeps you from the edge (%.2f)" % y)
	Run.P.position = _aim + Vector2(3.4, 3) * 48
	main.world.test_input = {"move": Vector2.UP}
	await t.step(90)
	main.world.test_input = {}
	y = (Run.P.position.y - _aim.y) / 48
	t.check(y > 1.5, "and the cart is solid (%.2f)" % y)
	t.check(FogScene.cart_at().distance_to(s.to_global(s._cart.cart[0].position)) < 1, "the bird knows where the cart is")


func _p_price() -> void:
	var s := await _fog()
	_hit("steam", 3)
	await t.step(60)
	t.check(s._fog.visible, "")
	RenderingServer.viewport_set_measure_render_time(t.main.get_viewport().get_viewport_rid(), true)
	var rid: RID = t.main.get_viewport().get_viewport_rid()
	var gpu := 0.0
	var cpu := 0.0
	for i in 120:
		await t.step(1)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid) / 120
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid) / 120
	var from := Time.get_ticks_usec()
	for i in 20: s._next(.5)
	var tick := (Time.get_ticks_usec() - from) / 20000.0
	t.check(tick < 6, "a tenth of a second of fog: %.2f ms; drawing it all: %.2f ms gpu, %.2f cpu" % [tick, gpu, cpu])


func _movie(w: Array) -> void:
	var el: String = w[0]
	var way: String = w[1] if w.size() > 1 else ""
	var s := await _fog()
	Run.calls.clear()
	Run.quiet = true
	main.hud.visible = false
	var n := "sl-fog-%s%s" % [el, "-" + way if way != "" else ""]
	if way in ["lost", "mend"]: _conj(el, "create", 60.0)
	elif way == "orb": Run.trouble.v = 62.0
	else:
		Run.trouble.v = 62.0
		Run.trouble.peak = 62.0
	for f in 330:
		if way in ["", "absorb"] and f == 15: _conj(el, "absorb" if way == "absorb" else "create", 14.0)
		if way == "orb" and f % 12 == 6 and f < 230 and not Run.trouble.is_empty() and Run.trouble.after < 0: _hit(el, 1)
		if way == "mend" and f == 110: _conj("wind", "create", 14.0)
		if way == "lost" and f == 90 and not Run.trouble.is_empty():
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

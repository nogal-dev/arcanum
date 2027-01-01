extends "res://tests/slide.gd"
## Corbin's cart (v0.203, CartScene): node tools/godot/test.mjs cart <part>
## out1, out2, out3: every ending that gets it out, conjured, and the cart off along the road; bits: with spells, bit by bit; sunk: what sinks it; bolt: the mule
## flees, and is called back; burnt; alone: when nobody comes, deeper and deeper; thaw: the ice undone; back: as you left it, when you come back; drive:
## the way out, looked at; film-<element>[-absorb|-orb|-lost|-mend]: one of them, filmed.
const ALL := ["out1", "out2", "out3", "bits", "sunk", "bolt", "burnt", "alone", "thaw", "back", "price"]


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args:
		if a.begins_with("film-"):
			await _movie(a.trim_prefix("film-").split("-"))
			return
	var only := args.filter(func(a): return a in ALL)
	for part in ALL:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _cart(st := {}, off := Vector2(-35, 130)) -> CartScene:
	var d := Troubles.def("cartmud")
	_aim = Vector2(d.x, d.y)
	Run.open_deed = {}
	await t.from_save("late", "marsh", _aim + off, {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "seals": [], "troubles": {} if st.is_empty() else {"cartmud": st}})
	for el in MagicData.ELS + ["orb", "lance", "nova", "channel"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if st.is_empty() and Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(3)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	for s in main.get_tree().get_nodes_in_group("marked"): if s is CartScene and not s.is_queued_for_deletion(): return s
	return null


func _roll(s: CartScene, secs := 7.0) -> void:
	for i in int(secs * 60):
		await _frame()
		if s._film == null and i > 20 and s._gone >= 1 and s._call <= 0: return


func _out(list: Array) -> void:
	for q in list:
		var s := await _cart()
		t.check(s != null and s._look == "antes" and s._marks.parts.size() == 1, "%s: it is stuck" % q[0])
		_conj(q[0], q[1], 14.0)
		await t.step(10)
		t.check(s._film != null and s._look == q[2], "%s: its own ending (%s)" % [q[0], s._look])
		var held := CartScene.moving()
		for i in 400:
			await t.step(1)
			if s._along >= 0: break
		t.check(held and s._along >= 0 and not CartScene.moving(), "%s: out, and off they go" % q[0])
		await t.step(50)
		await t.shot("look/ct-out-%s.jpg" % q[2])
		for i in 900:
			await t.step(1)
			if s._along < 0: break
		t.check(s._along < 0 and not s._cart.visible and s._film == null and s._look == q[2] and s._bits.size() == 1, "%s: only the ground is left" % q[0])
		t.check(Troubles.state("cartmud").state == "done", "%s: solved" % q[0])


func _p_out1() -> void: await _out([["earth", "create", "tierra"], ["steel", "create", "acero"], ["plant", "create", "planta"]])
func _p_out2() -> void: await _out([["sand", "create", "arena"], ["frost", "create", "hielo"], ["water", "absorb", "absorber"]])
func _p_out3() -> void: await _out([["fire", "create", "fuego"], ["wind", "create", "viento"]])


func _p_bits() -> void:
	for q in [["earth", "tierra"], ["fire", "fuego"], ["wind", "viento"]]:
		var s := await _cart()
		Run.trouble.v = 50.0
		Run.trouble.peak = 50.0
		_hit(q[0], 1, 8.0)
		await t.step(20)
		t.check(s._film == null and s._look == "antes", "%s: a first touch only marks it" % q[0])
		var seen: Array = []
		for i in 40:
			if Run.trouble.is_empty() or Run.trouble.after >= 0: break
			_hit(q[0], 1)
			await t.step(40)
			if s._film != null and Run.trouble.get("after", 0) < 0: seen.append(snappedf(s._to, .01))
		var up := seen.duplicate()
		up.sort()
		t.check(seen == up and (q[0] == "wind" or not seen.is_empty()), "%s: on, a stretch at a time, never back %s" % [q[0], seen])
		for i in 420:
			await t.step(1)
			if s._along >= 0: break
		t.check(Troubles.state("cartmud").state == "done" and s._along >= 0, "%s: out" % q[0])


func _p_sunk() -> void:
	for q in [["water", "agua"], ["steam", "vapor"]]:
		var s := await _cart()
		_conj(q[0], "create", 55.0)
		await t.step(200)
		t.check(s._look == q[1] and s._film != null and s._t < s._film.secs - .2, "%s: down with the bar, not all the way (%.1f of %.1f)" % [q[0], s._t, s._film.secs])
		await t.shot("look/ct-worse-%s.jpg" % q[0])
		_hit("earth", 2)
		await t.step(50)
		t.check(s._look == "tierra", "%s: and it can be mended (%s)" % [q[0], s._look])
		await t.shot("look/ct-mend-%s.jpg" % q[0])
		_conj(q[0], "create", 90.0)
		Run.trouble.v = 100.0
		Run.trouble.down = 99.0
		await _roll(s)
		t.check(Troubles.state("cartmud").state == "lost" and s._look == q[1] and s._film == null and s._bits.any(func(b): return b.has_meta("mule")), "%s: lost to the rails (%s)" % [q[0], s._look])
		await t.step(150)
		t.check(s._along > 0 and s._alone and s._mule.visible, "%s: and the mule is cut loose" % q[0])
		await t.shot("look/ct-loose-%s.jpg" % q[0])


func _p_bolt() -> void:
	var s := await _cart()
	_conj("lightning", "create", 55.0)
	await t.step(170)
	t.check(s._look == "rayo", "she bolts")
	await t.shot("look/ct-bolted.jpg")
	_conj("earth", "create", 60.0)
	await t.step(40)
	t.check(s._call > 0 and s._mule.visible and s._look == "rayo", "helped, she is called back first")
	await t.shot("look/ct-called.jpg")
	await t.step(120)
	t.check(s._look == "tierra" and not s._mule.visible and s._pic.visible, "and is put to the cart again")
	await t.shot("look/ct-again.jpg")
	_conj("earth", "create", 14.0)
	for i in 420:
		await t.step(1)
		if s._along >= 0: break
	t.check(s._along >= 0, "out")


func _p_burnt() -> void:
	var s := await _cart()
	for i in 12: if Run.trouble.get("after", 0) < 0 and not Run.trouble.is_empty(): _hit("lightning", 1, 60.0)
	await _roll(s)
	var st = Troubles.state("cartmud")
	t.check(st != null and st.get("look") == "overdone" and s._look == "quemado" and s._film == null and not s._bits.any(func(b): return b.has_meta("mule")), "burnt, and the mule gone (%s)" % s._look)
	await t.shot("look/ct-burnt.jpg")


func _p_alone() -> void:
	var s := await _cart()
	var levels := {}
	for v in [55, 70, 85, 99]:
		Run.trouble.v = v
		await t.step(40)
		levels[s._level] = true
		await t.shot("look/ct-deep-%d.jpg" % v)
	t.check(levels.size() == 4, "deeper and deeper %s" % [levels.keys()])
	MagicMarks.trouble(Run.trouble.ent, "fire", {})
	t.check(s._marks.list.size() == 1, "it takes marks")
	Run.trouble.v = 60.0
	await t.step(30)
	t.check(s._marks.list.size() == 1, "and keeps them as it moves")
	Run.trouble.v = 100.0
	Run.trouble.down = 99.0
	await t.step(60)
	t.check(s._look == "hundido", "nobody came: %s" % s._look)
	await t.step(140)
	t.check(s._alone and s._mule.visible, "the mule is cut loose")
	await t.shot("look/ct-lost.jpg")
	Troubles.leave()
	Save.d.troubles.cartmud.at = -1e6
	await t.step(60)
	t.check(s._look == "antes" and s._film == null, "and much later it is stuck again, to be tried once more")


func _p_thaw() -> void:
	var s := await _cart()
	Run.trouble.v = 90.0
	for i in 9: if Run.trouble.state != "frozen": _hit("frost")
	await t.step(60)
	t.check(Run.trouble.state == "frozen" and s._look == "hielo", "frozen, and it shows")
	_hit("fire")
	await t.step(50)
	t.check(Run.trouble.state == "" and s._look == "antes", "fire thaws it: mud again (%s)" % s._look)


func _p_back() -> void:
	for q in [["earth", false, 0.0, "tierra"], ["frost", false, 0.0, "hielo"], ["frost", false, -1e6, "blando"], ["water", true, -1e6, "absorber"], ["steel", false, -1e6, "acero"]]:
		var s := await _cart({"state": "done", "el": q[0], "fit": "good", "at": q[2], "out": q[1]})
		t.check(s._look == q[3] and s._bits.size() == 1 and s._along < 0, "%s: the ground as it was left (%s)" % [q[0], s._look])
		await t.shot("look/ct-back-%s.jpg" % q[3])
	for q in [["water", "", "agua"], ["", "", "hundido"], ["lightning", "overdone", "quemado"]]:
		var s := await _cart({"state": "lost", "razed": false, "by": q[0], "at": Save.d.played, "look": q[1]})
		Save.d.troubles.cartmud.at = Save.d.played
		await t.step(40)
		t.check(s._look == q[2] and not s._bits.any(func(b): return b.has_meta("mule")), "%s: there it lies, and the mule long gone (%s)" % [q[2], s._look])
		await t.shot("look/ct-back-%s.jpg" % q[2])


func _p_price() -> void:
	for e in ["planta", "vapor"]:
		var f := SlideFilm.new()
		var a := Time.get_ticks_usec()
		f.open(e, "cart")
		var open := (Time.get_ticks_usec() - a) / 1000.0
		var all := 0.0
		for i in f.count:
			await main.get_tree().process_frame
			await main.get_tree().process_frame
			a = Time.get_ticks_usec()
			f.show((i + .5) / f.fps)
			all += (Time.get_ticks_usec() - a) / 1000.0
		f.close()
		print("      %s: opening %.1f ms, a drawing %.2f" % [e, open, all / f.count])
		t.check(all / f.count < 5, "%s runs easily" % e)


func _movie(q: PackedStringArray) -> void:
	var way: String = q[1] if q.size() > 1 else "create"
	var s := await _cart({}, Vector2(-20, 165))
	_aim += Vector2(60, -35)
	main.world.camera.zoom = Vector2.ONE * .94
	await t.step(60)
	_what = "cart-" + "-".join(q)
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
				main.world.test_input = {"move": Vector2.ZERO, "slots": [i % 70 < 6, false, false, false], "aim": Vector2(s.position), "run": false, "dash": false}
				await _frame()
			main.world.test_input = {}
		"lost":
			Run.trouble.v = 100.0
			Run.trouble.down = 99.0
		"mend":
			_conj(q[0], "create", 60.0)
			await _roll(s, 3)
			_conj("earth", "create", 14.0)
		"burn":
			for i in 3: _hit("lightning", 1, 400.0)
		_:
			var bad := CartData.WORSE.has(q[0]) and way == "create"
			Run.trouble.v = 90.0 if bad else 14.0
			Run.trouble.peak = 90.0 if bad else 50.0
			Run.trouble.blessed = true
			Run.P.mana = Run.P.max_mana
			t.conjure(q[0], way)
			for i in 200:
				await _frame()
				if s._film != null: break
			if bad:
				Run.trouble.v = 100.0
				Run.trouble.down = 99.0
	for i in 560:
		await _frame()
		if i > 60 and s._film == null and s._along < 0 and s._cut < 0 and s._call <= 0: break
		if s._along > 8: break
	for i in 20: await _frame()

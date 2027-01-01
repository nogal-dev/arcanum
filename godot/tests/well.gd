extends "res://tests/slide.gd"
## The frozen well (v0.204, WellScene): node tools/godot/test.mjs well <part>
## open1, open2: every ending that opens it, conjured; bits: with spells, bit by bit; bad: what makes it worse, lost, and mended before that; sand; burst: struck
## too hard; alone: nobody comes; back: as you left it; feet: it stops them; film-<element>[-absorb|-orb|-lost|-mend|-burst]: one of them, filmed.
const WELL := ["open1", "open2", "bits", "bad1", "bad2", "sand", "burst", "alone", "back", "feet", "price"]


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args:
		if a.begins_with("film-"):
			await _movie(a.trim_prefix("film-").split("-"))
			return
	var only := args.filter(func(a): return a in WELL)
	for part in WELL:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _well(st := {}, off := Vector2(-20, 120)) -> WellScene:
	var d := Troubles.def("frozenwell")
	_aim = Vector2(d.x, d.y)
	Run.open_deed = {}
	await t.from_save("well", "rime", _aim + off, {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "deeds": [], "troubles": {} if st.is_empty() else {"frozenwell": st}})
	for el in MagicData.ELS + ["orb", "lance", "nova", "channel"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if st.is_empty() and Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(3)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	return EndingScene.of("frozenwell")


func _roll(s: WellScene, secs := 7.0) -> void:
	for i in int(secs * 60):
		await _frame()
		if s._film == null and i > 20 and s._gone >= 1: return


func _shows(s: WellScene, e: String) -> bool:
	return s._look == e and s._film == null and s._bits.any(func(b): return b.texture.resource_path.ends_with(e + "-ground.webp"))


func _opens(list: Array) -> void:
	for q in list:
		var s := await _well()
		t.check(s != null and s._look == "antes" and s._bits.size() == 2, "%s: it is frozen" % q[0])
		_conj(q[0], q[1], 14.0)
		await t.step(10)
		t.check(s._film != null and s._look == q[2] and EndingScene.moving("frozenwell"), "%s: its own ending (%s)" % [q[0], s._look])
		await _roll(s)
		t.check(Troubles.state("frozenwell").state == "done" and _shows(s, q[2]) and not EndingScene.moving("frozenwell"), "%s: open, and it stays so" % q[0])
		t.check(s._bits.any(func(b): return b.hframes > 1) == (q[2] != "acero"), "%s: its water moves" % q[0])
		await t.shot("look/wl-%s.jpg" % q[2])


func _p_open1() -> void: await _opens([["steam", "create", "vapor"], ["fire", "create", "fuego"], ["steel", "create", "acero"]])
func _p_open2() -> void: await _opens([["earth", "create", "tierra"], ["plant", "create", "planta"], ["frost", "absorb", "absorber-hielo"]])


func _p_bits() -> void:
	for q in [["steam", "vapor"], ["earth", "tierra"], ["plant", "planta"]]:
		var s := await _well()
		Run.trouble.v = 50.0
		Run.trouble.peak = 50.0
		var seen: Array = []
		for i in 40:
			if Run.trouble.is_empty() or Run.trouble.after >= 0: break
			_hit(q[0], 1)
			await t.step(40)
			if s._film != null and not Run.trouble.is_empty() and Run.trouble.after < 0: seen.append(snappedf(s._to, .01))
		var up := seen.duplicate()
		up.sort()
		t.check(seen == up and not seen.is_empty(), "%s: on, a stretch at a time, never back %s" % [q[0], seen])
		await _roll(s)
		t.check(Troubles.state("frozenwell").state == "done" and _shows(s, q[1]), "%s: open" % q[0])


func _bad(list: Array) -> void:
	for q in list:
		var s := await _well()
		_conj(q[0], q[1], 55.0)
		await t.step(230)
		t.check(s._look == q[2], "%s: worse, and it shows (%s)" % [q[0], s._look])
		await t.shot("look/wl-worse-%s.jpg" % q[2])
		_hit("steam", 2)
		await t.step(50)
		t.check(s._look == "vapor" and s._to > 0, "%s: and it can be mended (%s)" % [q[0], s._look])
		_conj(q[0], q[1], 90.0)
		Run.trouble.v = 100.0
		Run.trouble.down = 99.0
		await t.step(30)
		await _roll(s)
		t.check(Troubles.state("frozenwell").state == "lost" and _shows(s, q[3]), "%s: lost that way (%s)" % [q[0], s._look])
		await t.shot("look/wl-lost-%s.jpg" % q[3])


func _p_bad1() -> void: await _bad([["frost", "create", "hielo", "hielo"], ["water", "create", "agua", "agua"]])
func _p_bad2() -> void: await _bad([["wind", "create", "viento", "viento"], ["lightning", "create", "chamusco", "rayo"], ["water", "absorb", "absorber-agua", "absorber-agua"]])


func _p_sand() -> void:
	var s := await _well()
	_conj("sand", "create", 55.0)
	await t.step(30)
	await _roll(s)
	t.check(_shows(s, "arena") and absf(Run.trouble.v - 55) < 4 and Run.trouble.after < 0, "sand lies over it, and it is as frozen as it was (%.1f)" % Run.trouble.v)
	_conj("steam", "create", 20.0)
	await t.step(30)
	await _roll(s)
	t.check(_shows(s, "vapor"), "and steam opens it all the same")


func _p_burst() -> void:
	for q in [["earth", "reventado"], ["lightning", "rayo"]]:
		var s := await _well()
		_hit(q[0], 1, 80.0)
		await t.step(20)
		await _roll(s)
		var st = Troubles.state("frozenwell")
		t.check(st != null and st.razed and _shows(s, q[1]), "%s: one blow too strong bursts the rim (%s)" % [q[0], s._look])
		await t.shot("look/wl-burst-%s.jpg" % q[0])


func _p_alone() -> void:
	var s := await _well()
	var levels := {}
	for v in [52, 68, 84, 99]:
		Run.trouble.v = v
		await t.step(40)
		levels[s._level] = true
		await t.shot("look/wl-alone-%d.jpg" % v)
	t.check(levels.size() == 4, "thicker and thicker %s" % [levels.keys()])
	Run.trouble.v = 100.0
	Run.trouble.down = 99.0
	await t.step(60)
	t.check(s._look == "peor" and s._level == 8, "nobody came: %s" % s._look)
	Troubles.leave()
	Save.d.troubles.frozenwell.at = -1e6
	await t.step(60)
	t.check(s._look == "antes", "and much later it can be tried once more")


func _p_back() -> void:
	for q in [["fire", false, "fuego"], ["plant", false, "planta"], ["frost", true, "absorber-hielo"], ["lightning", false, ""]]:
		var s := await _well({"state": "done", "el": q[0], "fit": "good", "at": -1e6, "out": q[1]})
		t.check(s._film == null and (q[2] == "" or _shows(s, q[2])), "%s: as it was left (%s)" % [q[0], s._look])
	for q in [["water", true, "absorber-agua", ""], ["water", false, "agua", ""], ["", false, "peor", ""], ["earth", false, "reventado", "overdone"]]:
		var s := await _well({"state": "lost", "razed": true, "by": q[0], "at": 990, "out": q[1], "look": q[3]})
		await t.step(50)
		t.check(s._film == null and s._look == q[2], "%s: as it was lost (%s)" % [q[0], s._look])


func _p_feet() -> void:
	await _well({"state": "done", "el": "fire", "fit": "good", "at": 0}, Vector2(0, 110))
	main.world.test_input = {"move": Vector2.UP, "slots": [false, false, false, false], "aim": _aim, "run": false, "dash": false}
	await t.step(90)
	main.world.test_input = {}
	t.check(Run.P.position.y > _aim.y + 50, "you can't walk into it (%.0f)" % (Run.P.position.y - _aim.y))


func _p_price() -> void:
	for e in ["planta", "viento"]:
		var f := SlideFilm.new()
		f.open(e, "well")
		var all := 0.0
		for i in f.count:
			await main.get_tree().process_frame
			await main.get_tree().process_frame
			var a := Time.get_ticks_usec()
			f.show((i + .5) / f.fps)
			all += (Time.get_ticks_usec() - a) / 1000.0
		f.close()
		t.check(all / f.count < 5, "%s runs easily (%.2f ms a drawing)" % [e, all / f.count])


func _movie(q: PackedStringArray) -> void:
	var way: String = q[1] if q.size() > 1 else "create"
	var s := await _well({}, Vector2(-40, 125))
	_aim += Vector2(0, 0)
	main.world.camera.zoom = Vector2.ONE * 1.2
	await t.step(60)
	_what = "well-" + "-".join(q)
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
		"burst": _hit(q[0], 1, 80.0)
		_:
			var bad := way == "create" and WellData.SCENE.worse.has(q[0]) or way == "absorb" and q[0] == "water"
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
	for i in 420:
		await _frame()
		if i > 60 and s._film == null: break
	for i in 50: await _frame()

extends "res://tests/slide.gd"
## Wenna's dry field (v0.205, FieldScene): node tools/godot/test.mjs field <part>
## green1, green2, green3: every ending that waters it, conjured; bits: with spells, bit by bit; bad1, bad2, bad3: what ruins it, lost, and mended before that;
## thaw: frost, and then fire; book: the same with the book; alone: nobody comes; back: as you left it; feet: the pump stops them;
## film-<element>[-absorb|-orb|-thaw]: one of them, filmed.
const FIELD := ["green1", "green2", "green3", "bits", "bad1", "bad2", "bad3", "thaw", "book", "alone", "back", "feet", "price"]


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args:
		if a.begins_with("film-"):
			await _movie(a.trim_prefix("film-").split("-"))
			return
	var only := args.filter(func(a): return a in FIELD)
	for part in FIELD:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_p_" + part)


func _field(st := {}, off := Vector2(-150, 210)) -> FieldScene:
	var d := Troubles.def("dryfield")
	_aim = Vector2(d.x, d.y)
	Run.open_deed = {}
	await t.from_save("field", "cinder", _aim + off, {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "deeds": [], "troubles": {} if st.is_empty() else {"dryfield": st}})
	for el in MagicData.ELS + ["orb", "lance", "nova", "channel"]:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if st.is_empty() and Run.trouble.is_empty(): Troubles._begin(d)
	await t.step(3)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	return EndingScene.of("dryfield")


func _roll(s: FieldScene, secs := 8.0) -> void:
	for i in int(secs * 60):
		await _frame()
		if s._film == null and i > 20 and s._gone >= 1: return


func _shows(s: FieldScene, e: String) -> bool:
	return s._look == e and s._film == null and s._bits.any(func(b): return b.texture.resource_path.ends_with("/" + e + "-ground.webp"))


func _greens(list: Array) -> void:
	for q in list:
		var s := await _field()
		t.check(s != null and s._look == "antes" and s._bits.size() == 2, "%s: it is dry" % q[0])
		_conj(q[0], "create", 14.0)
		await t.step(10)
		t.check(s._film != null and s._look == q[1] and EndingScene.moving("dryfield"), "%s: its own ending (%s)" % [q[0], s._look])
		await _roll(s)
		t.check(Troubles.state("dryfield").state == "done" and _shows(s, q[1]) and not EndingScene.moving("dryfield"), "%s: green, and it stays so" % q[0])
		t.check(s._bits.any(func(b): return b.hframes > 1) == (q[1] in ["agua", "acero"]), "%s: water runs only where there is water" % q[0])
		await t.shot("look/fd-%s.jpg" % q[1])


func _p_green1() -> void: await _greens([["water", "agua"], ["steel", "acero"]])
func _p_green2() -> void: await _greens([["steam", "vapor"], ["plant", "planta"]])
func _p_green3() -> void: await _greens([["earth", "tierra"], ["lightning", "rayo"]])


func _p_bits() -> void:
	for q in [["water", "agua"], ["plant", "planta"], ["lightning", "rayo"]]:
		var s := await _field()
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
		t.check(Troubles.state("dryfield").state == "done" and _shows(s, q[1]), "%s: green" % q[0])


func _lose() -> void:
	Run.trouble.v = 100.0
	Run.trouble.down = 99.0


## Each way of ruining it: [element, the book or a spell, ending].
func _bad(list: Array) -> void:
	for q in list:
		var s := await _field()
		if q[1] == "spell":
			Run.trouble.v = 55.0
			_hit(q[0], 2)
		else: _conj(q[0], q[1], 55.0)
		await t.step(230)
		t.check(s._look == q[2], "%s: worse, and it shows (%s)" % [q[0], s._look])
		await t.shot("look/fd-worse-%s.jpg" % q[2])
		_hit("water", 2)
		await t.step(50)
		t.check(s._look == "agua" and s._to > 0, "%s: and it can be mended (%s)" % [q[0], s._look])
		if q[1] == "spell": _hit(q[0], 3)
		else: _conj(q[0], q[1], 90.0)
		_lose()
		await t.step(30)
		await _roll(s)
		t.check(Troubles.state("dryfield").state == "lost" and _shows(s, q[2]), "%s: lost that way (%s)" % [q[0], s._look])
		await t.shot("look/fd-lost-%s.jpg" % q[2])


func _p_bad1() -> void: await _bad([["fire", "create", "fuego"], ["sand", "create", "arena"]])
func _p_bad2() -> void: await _bad([["plant", "absorb", "absorber"], ["wind", "spell", "viento"], ["wind", "create", "viento"]])
func _p_bad3() -> void: await _bad([["frost", "create", "helado"], ["steel", "spell", "segado"]])


func _p_thaw() -> void:
	var s := await _field()
	Run.trouble.v = 50.0
	Run.trouble.peak = 50.0
	_hit("frost", 6)
	await t.step(120)
	t.check(s._look == "helado" and Run.trouble.state == "frosted", "frosted, and it shows (%s, %s)" % [s._look, Run.trouble.state])
	await t.shot("look/fd-frosted.jpg")
	for i in 20:
		if Run.trouble.is_empty() or Run.trouble.after >= 0: break
		_hit("fire", 1)
		await t.step(30)
	await _roll(s)
	var st = Troubles.state("dryfield")
	t.check(st.state == "done" and _shows(s, "deshielo"), "fire turns it into water (%s, %s)" % [st.state, s._look])
	await t.shot("look/fd-thaw.jpg")


func _p_book() -> void:
	var s := await _field()
	_conj("frost", "create", 50.0)
	t.check(Run.trouble.state == "frosted" and absf(Run.trouble.v - 70) < 2, "frost conjured makes it worse (%.0f)" % Run.trouble.v)
	await t.step(150)
	t.check(s._look == "helado", "and it is white (%s)" % s._look)
	t.check(Troubles.answers("fire", "create").fit == "good", "now fire would help")
	for i in 4:
		if Run.trouble.is_empty() or Run.trouble.after >= 0: break
		Troubles.conjure("fire", "create")
		await t.step(60)
		if i == 0: t.check(s._look == "deshielo", "the frost melts (%s)" % s._look)
	await _roll(s)
	var st = Troubles.state("dryfield")
	t.check(st != null and st.state == "done" and st.el == "fire" and st.fit == "good" and _shows(s, "deshielo"), "and that water saves it")
	t.check(tr("thawed the frost into water with fire") in Save.d.deeds[0].after.to_lower(), "the deed says how")
	t.check(not Save.d.notes.has("drought:create:fire"), "the notes don't take it for what fire does to a field")


func _p_alone() -> void:
	var s := await _field()
	var levels := {}
	for v in [52, 68, 84, 99]:
		Run.trouble.v = v
		await t.step(40)
		levels[s._level] = true
		await t.shot("look/fd-alone-%d.jpg" % v)
	t.check(levels.size() == 4, "drier and drier %s" % [levels.keys()])
	_lose()
	await t.step(60)
	t.check(s._look == "peor" and s._level == 8, "nobody came: %s" % s._look)
	Troubles.leave()
	Save.d.troubles.dryfield.at = -1e6
	await t.step(60)
	t.check(s._look == "antes", "and much later it can be tried once more")


func _p_back() -> void:
	for q in [["water", "agua"], ["steel", "acero"], ["fire", "deshielo"], ["lightning", "rayo"]]:
		var s := await _field({"state": "done", "el": q[0], "fit": "good", "at": -1e6})
		t.check(_shows(s, q[1]), "%s: as it was left (%s)" % [q[0], s._look])
	for q in [["plant", true, "absorber"], ["frost", false, "helado"], ["", false, "peor"]]:
		var s := await _field({"state": "lost", "razed": q[0] != "", "by": q[0], "at": 990, "out": q[1], "look": ""})
		await t.step(50)
		t.check(s._film == null and s._look == q[2], "%s: as it was lost (%s)" % [q[0], s._look])


func _p_feet() -> void:
	var at := FieldData.PUMP * TroubleArt.TILE
	var s := await _field({"state": "done", "el": "steel", "fit": "good", "at": 0}, at + Vector2(0, 90))
	for way in [["steel", true], ["water", false]]:
		Save.d.troubles.dryfield.el = way[0]
		await t.step(90)
		Run.P.position = _aim + at + Vector2(0, 90)
		main.world.test_input = {"move": Vector2.UP, "slots": [false, false, false, false], "aim": _aim + at, "run": false, "dash": false}
		await t.step(70)
		main.world.test_input = {}
		t.check((Run.P.position.y > _aim.y + at.y + 8) == way[1], "%s: the pump %s (%.0f)" % [way[0], "stops you" if way[1] else "isn't there", Run.P.position.y - _aim.y - at.y])
	t.check(s._pump == null, "and it is gone with its ending")


func _p_price() -> void:
	for e in ["viento", "vapor", "arena"]:
		var f := SlideFilm.new()
		f.open(e, "field")
		var all := 0.0
		for i in f.count:
			await main.get_tree().process_frame
			await main.get_tree().process_frame
			var a := Time.get_ticks_usec()
			f.show((i + .5) / f.fps)
			all += (Time.get_ticks_usec() - a) / 1000.0
		f.close()
		t.check(all / f.count < 5, "%s runs easily (%.2f ms a drawing)" % [e, all / f.count])


func _shoot(s: FieldScene, el: String, until: Callable) -> void:
	Save.d.slots[0] = {"el": el, "form": "orb", "inf": null, "carry": []}
	for i in 900:
		if Run.trouble.is_empty() or Run.trouble.after >= 0 or until.call(): break
		Run.P.mana = Run.P.max_mana
		if i % 70 == 0: Run.cds = [0.0, 0.0, 0.0, 0.0]
		main.world.test_input = {"move": Vector2.ZERO, "slots": [i % 70 < 6, false, false, false], "aim": Vector2(s.position), "run": false, "dash": false}
		await _frame()
	main.world.test_input = {}


func _movie(q: PackedStringArray) -> void:
	var way: String = q[1] if q.size() > 1 else "create"
	var s := await _field({}, Vector2(228, 24))
	_aim += Vector2(28, -42)      # (what the picture is centred on)
	main.world.camera.zoom = Vector2.ONE * 1.1
	await t.step(60)
	_what = "field-" + "-".join(q)
	for i in 30: await _frame()
	Run.trouble.peak = 55.0
	match way:
		"orb":
			Run.trouble.v = 55.0
			await _shoot(s, q[0], func(): return false)
		"ruin":
			Run.trouble.v = 58.0
			await _shoot(s, q[0], func(): return Run.trouble.v >= 97)
			if not Run.trouble.is_empty(): _lose()
		"thaw":
			Run.trouble.v = 50.0
			await _shoot(s, "frost", func(): return Run.trouble.state == "frosted" and s._look == "helado")
			for i in 50: await _frame()
			await _shoot(s, "fire", func(): return false)
		"book":
			Run.trouble.blessed = true
			Run.trouble.v = 50.0
			for el in ["frost", "fire", "fire", "fire", "fire"]:
				if Run.trouble.is_empty() or Run.trouble.after >= 0: break
				Run.P.mana = Run.P.max_mana
				t.conjure(el, "create")
				for i in 190: await _frame()
		_:
			var bad := way == "absorb" or q[0] in ["fire", "sand", "wind"]
			Run.trouble.v = 58.0 if bad else 14.0
			Run.trouble.blessed = true
			Run.P.mana = Run.P.max_mana
			t.conjure(q[0], way)
			for i in 200:
				await _frame()
				if s._film != null: break
			if bad: _lose()
	for i in 480:
		await _frame()
		if i > 60 and s._film == null: break
	for i in 50: await _frame()

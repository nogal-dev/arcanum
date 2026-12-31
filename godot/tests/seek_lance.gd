extends "res://tests/lances.gd"
## The lances with the Seeking rune (v0.185, Seeker): node tools/godot/test.mjs seek_lance <part>
## each: all twelve go through three out of line, once each, for what a lance does; rules: whom it goes for; one: with only one; wall; moving: they walk while it flies;
## gone: whoever it was after dies; hold: what each does to them; five; solo-<element>: from close (stand-ins two takes: three, and one).
const HERE := ["each", "rules", "one", "wall", "moving", "gone", "hold", "five", "twin"]
const ALL_12 := ["fire", "water", "earth", "wind", "lightning", "steel", "plant", "frost", "sand", "steam", "light", "dark"]
const ZIG := [Vector2(140, -50), Vector2(270, 60), Vector2(400, -20)]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for el in ALL_12:
		if args.has("solo-" + el):
			await _film(el)
			return
	var only := args.filter(func(a): return a in HERE)
	for part in HERE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_s_" + part)


func _rune() -> Dictionary:
	var m := _plain().duplicate(true)
	m.runes = ["seeking"]
	return m


func _go(el: String, dmg := 100.0, a := 0.0, aim := 528.0) -> Dictionary:
	return Lances.open(el, a, 0.0, LanceData.LONG, LanceData.HALF, dmg, _rune(), 1.0, aim)


func _through_it(w: Dictionary, most := 400) -> int:
	var n := 0
	while w.ended < 0 and n < most:
		await t.step(1)
		n += 1
	return n


func _s_each() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		Run.FLAMES.clear()
		await t.step(3)
		var row := ZIG.map(func(p): return _doll(p))
		var aside := _doll(Vector2(200, 230))
		await t.step(2)
		var w := _go(el)
		t.check(w.has("path") and w.goals.size() == 3, "%s has a way (%d)" % [el, w.get("goals", []).size()])
		var n := await _through_it(w)
		var got: Array = row.map(_lost)
		var ts: Array = row.map(func(e): return snappedf(w.when.get(e, -1.0), .01))
		t.check(w.met.size() == 3 and row.all(func(e): return w.met.has(e)) and _lost(aside) == 0, "%s goes through the three (%d) at %s, %d frames, %d long; lost %s" % [el, w.met.size(), ts, n, w.L, got])
		t.check(got.all(func(v): return v >= 80 and v < 190), "%s, what they lose: %s" % [el, got])
		await t.step(150)
		t.check(row.all(func(e): return not e.has_meta("borne") and e.visible), "%s lets them go" % el)
		for i in 300:
			if Run.LANCES.is_empty(): break
			await t.step(2)
		t.check(Run.LANCES.is_empty(), "%s ends" % el)


func _s_rules() -> void:
	await _open()
	for q: Array in [["within its cone", [Vector2(200, 60)], 1], ["too far aside", [Vector2(120, 110)], 0], ["the next too far", [Vector2(100, 0), Vector2(330, 0)], 1], ["behind it", [Vector2(150, 0), Vector2(60, 60)], 1],
			["a right angle", [Vector2(150, 0), Vector2(155, 120)], 2], ["none", [], 0], ["eleven squares at most", [Vector2(180, 0), Vector2(360, 0), Vector2(500, 30), Vector2(660, 0)], 3]]:
		_clean()
		await t.step(2)
		for p in q[1]: _doll(p)
		await t.step(1)
		var w := _go("light")
		t.check((w.goals.size() if w.has("path") else 0) == q[2], "%s: %d, should be %d" % [q[0], w.goals.size() if w.has("path") else 0, q[2]])
	t.check(tr(RuneData.SEEK_LANCE) != RuneData.SEEK_LANCE or TranslationServer.get_locale().begins_with("en"), "the book says it in Spanish too")


func _s_one() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		await t.step(2)
		var e := _doll(Vector2(220, 40))
		await t.step(1)
		var w := _go(el)
		await _through_it(w)
		t.check(w.met == [e] and _lost(e) >= 80, "%s with only one: %d, %d long" % [el, _lost(e), w.L])


func _s_wall() -> void:
	await _open()
	await _find(9, true)
	for el in ALL_12:
		_clean()
		await t.step(2)
		var row := [_doll(Vector2(150, 40)), _doll(Vector2(290, -30))]
		await t.step(1)
		var w := _go(el)
		await _through_it(w)
		var bad := 0
		for i in range(4, w.path.size()): if i * 6 <= w.L and Run.zone.blocks_magic(w.path[i], 2, w.storey): bad += 1
		t.check(bad == 0 and w.met.size() == 2, "%s stops at the wall (%d inside it), %d hit, wall %s" % [el, bad, w.met.size(), w.wall])


func _s_moving() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		await t.step(2)
		var row := ZIG.map(func(p): return _doll(p))
		await t.step(1)
		var w := _go(el)
		var n := 0
		while w.ended < 0 and n < 400:
			for e in row: if not w.met.has(e): e.position += Vector2(.4, 1.8)
			await t.step(1)
			n += 1
		t.check(row.all(func(e): return w.met.has(e)), "%s follows them as they walk (%d)" % [el, w.met.size()])


func _s_gone() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		await t.step(2)
		var row := ZIG.map(func(p): return _doll(p))
		var other := _doll(Vector2(280, -70))
		await t.step(1)
		var w := _go(el)
		var n := 0
		while w.met.is_empty() and n < 200:
			await t.step(1)
			n += 1
		for e in Run.E: if e in row.slice(1) and not w.met.has(e): e.hp = 0
		n = await _through_it(w)
		t.check(w.ended >= 0 and w.met.size() >= 1, "%s ends all the same, %d hit, %s the other" % [el, w.met.size(), "and" if w.met.has(other) else "not"])


func _s_hold() -> void:
	await _open()
	for el in ["water", "wind", "sand", "frost", "earth", "dark", "steel", "plant"]:
		_clean()
		await t.step(2)
		var row := ZIG.map(func(p): return _doll(p))
		await t.step(1)
		var w := _go(el, 10.0)
		var stun := 0.0
		var froze := 0.0
		var nailed := 0
		var doses := 0
		for i in 170:
			await t.step(1)
			stun = maxf(stun, row[1].stun)
			froze = maxf(froze, row[0].frozen)
			nailed = maxi(nailed, row.filter(func(e): return e.has_meta("nailed")).size())
			doses = maxi(doses, Poison.doses(row[1]))
		var c: Vector2 = Lances.end(w)
		var far: Array = row.map(func(e): return roundi(e.position.distance_to(c)))
		var home: Array = row.map(func(e): return roundi(e.position.distance_to(t.player().position)))
		match el:
			"water": t.check(far.all(func(v): return v < 80), "water leaves them all at its end: %s" % [far])
			"wind": t.check(home.all(func(v): return v < 150), "wind brings them all: %s" % [home])
			"sand": t.check(far.all(func(v): return v < 90) and row.all(func(e): return not e.sunk), "sand spits them: %s" % [far])
			"frost": t.check(froze > .3 and far[0] < 60, "frost carries off the first: %.2f, %s" % [froze, far])
			"earth": t.check(stun > .4, "earth stuns: %.2f" % stun)
			"dark": t.check(nailed == 3, "darkness nails them: %d" % nailed)
			"steel": t.check(w.stage >= 2 and w.s.body != null, "steel grows (%d) and stays" % w.stage)
			"plant": t.check(doses >= 2 and w.s.rings.size() == 3, "plant: %d doses, %d rings" % [doses, w.s.get("rings", []).size()])


func _s_five() -> void:
	await _open()
	for el in ["fire", "earth", "lightning", "sand"]:
		_clean()
		await t.step(2)
		var row := range(7).map(func(i): return _doll(Vector2(80 + i * 65, 30 * (1 if i % 2 else -1))))
		await t.step(1)
		var w := _go(el)
		await _through_it(w)
		t.check(w.met.size() <= 5 and w.met.size() >= (3 if el == "sand" else 4), "%s: %d of seven" % [el, w.met.size()])


## Six at once with ten in front, and how long a frame takes.
func _s_twin() -> void:
	await _open()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for el in ALL_12:
		_clean()
		await t.step(2)
		for i in 10: _doll(Vector2(110 + i * 42, 60 * sin(i * 2.0)))
		for i in 6: _go(el, 1.0, (i - 2.5) * .12)
		var a := Time.get_ticks_usec()
		await t.step(40)
		var ms := (Time.get_ticks_usec() - a) / 40000.0
		t.check(ms < 25, "%s, six at once: %.1f ms a frame" % [el, ms])


func _film(el: String) -> void:
	await _open()
	var P: Player = t.player()
	if el in ["frost", "steel"]: await _find(10, true)
	var c: Vector2 = P.position
	var cam := _camera(c, 1.9)
	for take in 2:
		var foes := []
		var at := [["pebble", Vector2(150, -52)], ["spiker", Vector2(270, 52)], ["pebble", Vector2(395, -26)]]
		if el in ["steel", "frost"]: at = [["pebble", Vector2(140, -48)], ["spiker", Vector2(255, 40)], ["pebble", Vector2(375, 10)]]
		if el == "lightning": at.append(["pebble", Vector2(480, 45)])
		for q in at.slice(0, 9 if take == 0 else 1): foes.append(_doll(q[1], "normal", q[0]))
		await t.step(6)
		_point(Vector2.RIGHT)
		await t.step(1)
		var w := _go(el, 5.0)
		w.seed = 211 + take * 37
		var stop := 170
		for i in stop:
			P.position = c
			cam.global_position = c + Vector2(275, 0)
			cam.reset_smoothing()
			for e in foes: if is_instance_valid(e): e.hp = 99999.0
			P.hp = P.max
			Run.TX.clear()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/seek-%s%d-%03d.jpg" % [LOOK, el, take, i], .92)
			if w.ended >= 0 and w.t > w.ended + 2.0: break
		_clean()
		await t.step(4)

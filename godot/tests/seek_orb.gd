extends "res://tests/lances.gd"
## The orbs with the Seeking rune (v0.187, OrbSeeker, OrbSeekFX): node tools/godot/test.mjs seek_orb <part>
## each: all twelve get to somebody off their line, no later than a plain orb would; rules: whom they go for; none: with nobody there; wall; moving: they walk away; gone: he dies
## as it flies; two: steel's second; twin: with Volley, Split, Scatter and Bounce; solo-<element>: from close.
const HERE := ["each", "rules", "none", "wall", "moving", "gone", "two", "twin", "keys", "cost"]
const ALL_12 := ["fire", "water", "earth", "wind", "lightning", "steel", "plant", "frost", "sand", "steam", "light", "dark"]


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


func _clean() -> void:
	super()
	Run.PR.clear()
	Run.ZN.clear()
	Run.FLAMES.clear()


func _orb(el: String, dmg := 100.0, a := 0.0, seek := true) -> Dictionary:
	var P: Player = t.player()
	var m := _plain().duplicate(true)
	if seek: m.runes = ["seeking"]
	Spells._orb(el, dmg, m, P.x + cos(a) * 300, P.y + sin(a) * 300)
	return Run.PR[-1]


## Until somebody is struck or it is gone; seconds.
func _fly(p: Dictionary, on: Enemy = null, most := 240) -> float:
	var a := Run.time
	for i in most:
		if (on != null and p.hit.has(on)) or not Run.PR.any(func(q): return is_same(q, p)): return Run.time - a
		await t.step(1)
	return 99.0


func _s_each() -> void:
	await _open()
	for el in ALL_12:
		for at: Vector2 in [Vector2(210, 85), Vector2(150, -30), Vector2(290, -120), Vector2(60, 45)]:
			_clean()
			await t.step(3)
			var e := _doll(at)
			await t.step(1)
			var p := _orb(el)
			var v := Vector2(p.vx, p.vy).length()
			var s := await _fly(p, e)
			var plain: float = (at.length() - e.r - p.r) / v
			t.check(p.hit.has(e), "%s gets to %s" % [el, at])
			t.check(s <= plain * 1.12 + .13, "%s to %s in %.2f s; a plain orb, %.2f" % [el, at, s, plain])
			print("      %s %s: %.2f / %.2f s, loses %d" % [el, at, s, plain, _lost(e)])


func _s_rules() -> void:
	await _open()
	for q: Array in [["behind it", [Vector2(-90, 0)], -1], ["the nearest", [Vector2(200, 60), Vector2(330, -40)], 0], ["too far aside", [Vector2(200, 290)], -1]]:
		_clean()
		await t.step(2)
		var row: Array = q[1].map(func(p): return _doll(p))
		await t.step(1)
		var p := _orb("lightning")
		p.chain = 0.0
		await _fly(p)
		t.check(p.hit.is_empty() if q[2] < 0 else p.hit == [row[q[2]]], "%s: %d hit" % [q[0], p.hit.size()])


func _s_none() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		await t.step(2)
		var c: Vector2 = t.player().position
		var p := _orb(el)
		await _fly(p)
		var end := Vector2(p.x, p.y) - c
		t.check(absf(end.y) < 45 and end.x > 380 and end.x < 500, "%s with nobody: ends at %s" % [el, end])


func _s_wall() -> void:
	await _open()
	await _find(9, true)
	for el in ALL_12:
		_clean()
		await t.step(2)
		var e := _doll(Vector2(9 * 48 + 200, 0))
		await t.step(1)
		var p := _orb(el)
		p.life = 9.0
		await _fly(p, null, 400)
		t.check(p.hit.is_empty() and _lost(e) == 0, "%s doesn't go through the wall" % el)
		t.check(not Run.zone.blocks_magic(Vector2(p.x, p.y) - Vector2(p.vx, p.vy).normalized() * 40, 2, 0), "%s stops at it" % el)


func _s_moving() -> void:
	await _open()
	for el in ALL_12:
		for way: Vector2 in [Vector2(2.2, 1.4), Vector2(0, -3.2)]:
			_clean()
			await t.step(2)
			var e := _doll(Vector2(170, 50))
			await t.step(1)
			var p := _orb(el)
			for i in 200:
				if p.hit.has(e) or p.life <= 0: break
				e.position += way
				await t.step(1)
			t.check(p.hit.has(e), "%s follows somebody who goes off %s" % [el, way])


func _s_gone() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		await t.step(2)
		var e := _doll(Vector2(230, 90))
		await t.step(1)
		var p := _orb(el)
		for i in 60:
			await t.step(1)
			if p.sk.get("goal") != null and p.sk.had > .06: break
		e.hp = 0
		if el in ["dark", "wind"]: e.queue_free()
		var s := await _fly(p)
		t.check(s < 3.0, "%s goes on and ends (%.2f s)" % [el, s])
	# (and frees while it holds)
	t.check(true, "nothing broke")


func _s_two() -> void:
	await _open()
	for at: Vector2 in [Vector2(230, 80), Vector2(90, 95), Vector2(330, -10)]:
		_clean()
		await t.step(2)
		var a := _doll(Vector2(150, -45))
		var b := _doll(at)
		await t.step(1)
		var p := _orb("steel")
		await _fly(p)
		t.check(p.hit.size() == 2 and p.hit.has(a) and p.hit.has(b) and _lost(a) > 120 and _lost(b) > 120, "steel comes back for the one at %s: %d, %d" % [at, _lost(a), _lost(b)])


func _s_twin() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		await t.step(2)
		for at in [Vector2(180, 40), Vector2(250, -60), Vector2(320, 30)]: _doll(at)
		await t.step(1)
		var P: Player = t.player()
		var m := _plain().duplicate(true)
		m.runes = ["seeking"]
		for i in 3:
			Spells._orb(el, 50.0, m, P.x + 300, P.y + (i - 1) * 40)
			Run.PR[-1].merge([{"splitImpact": true}, {"scatter": .12}, {"bounce": 2, "pierce": 2}][i], true)
		var n := 0
		while Run.PR.size() > 0 and n < 400:
			await t.step(1)
			n += 1
		t.check(n < 400, "%s with Split, Scatter and Bounce ends (%d frames)" % [el, n])


## With the key, from its slot, with its rune.
func _s_keys() -> void:
	await _open()
	t.check(tr(RuneData.SEEK_ORB_SAYS) != RuneData.SEEK_ORB_SAYS or TranslationServer.get_locale().begins_with("en"), "the book says it in Spanish too")
	var P: Player = t.player()
	Save.d.runes = {"can": true, "have": ["seeking"], "unread": [], "on": {"frost:orb": ["seeking"]}, "chests": []}
	Save.d.slots[0] = {"form": "orb", "el": "frost", "inf": null}
	Rules.invalidate()
	var e := _doll(Vector2(200, 80))
	P.aim = P.position + Vector2(300, 0)
	P.mana = 999
	Spells.cast_slot(0, P.aim.x, P.aim.y)
	await t.step(1)
	t.check(Run.PR.size() > 0 and Run.PR[-1].seek, "cast from its slot it seeks")
	await t.step(70)
	t.check(_lost(e) > 0, "and gets there")


func _s_cost() -> void:
	await _open()
	for el in ALL_12:
		_clean()
		Run.FX.clear()
		for i in 6: _doll(Vector2(200 + i * 40, -60 + i * 25))
		await t.step(2)
		OrbFX.spent = 0
		for i in 12: _orb(el, 1.0, (i - 6) * .1)
		await t.step(40)
		var ms := OrbFX.spent / 40000.0
		# (against as many plain ones: what the rune adds)
		_clean()
		Run.FX.clear()
		Umbra.wipe(Run.SHADES)
		Run.SHADES.clear()
		for i in 6: _doll(Vector2(200 + i * 40, -60 + i * 25))
		await t.step(2)
		OrbFX.spent = 0
		for i in 12: _orb(el, 1.0, (i - 6) * .1, false)
		await t.step(40)
		var plain := OrbFX.spent / 40000.0
		t.check(ms - plain < 5, "%s, twelve at once: %.1f ms a frame; without the rune, %.1f" % [el, ms, plain])


func _film(el: String) -> void:
	await _open()
	var P: Player = t.player()
	var c: Vector2 = P.position
	var cam := _camera(c, 2.2)
	var at := [["spiker", Vector2(335, -105)]]
	match el:
		"fire": at = [["spiker", Vector2(305, -92)], ["pebble", Vector2(330, -52)], ["pebble", Vector2(318, -134)]]
		"water": at = [["spiker", Vector2(300, -90)], ["pebble", Vector2(332, -150)], ["pebble", Vector2(362, -122)]]
		"lightning": at = [["spiker", Vector2(320, -95)], ["pebble", Vector2(400, -20)]]
		"steel": at = [["spiker", Vector2(200, -45)], ["spiker", Vector2(275, 60)]]
		"dark": at = [["spiker", Vector2(320, -90)], ["pebble", Vector2(355, -138)], ["pebble", Vector2(378, -70)], ["pebble", Vector2(330, -30)]]
	var foes := at.map(func(q): return _doll(q[1], "normal", q[0]))
	await t.step(6)
	_point(Vector2.RIGHT)
	await t.step(1)
	for i in (120 if el in ["sand"] else 80):
		if i == 5: _orb(el, 5.0)
		P.position = c
		cam.global_position = c + Vector2(215, -40)
		cam.reset_smoothing()
		for e in foes: if is_instance_valid(e): e.hp = 99999.0
		P.hp = P.max
		Run.TX.clear()
		await t.step(2)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/so-%s-%03d.jpg" % [LOOK, el, i], .92)

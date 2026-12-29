extends "res://tests/novas.gd"
## The ten lances, and the orbs of wind and sand (v0.176, Lances, LanceFX, Poison, OrbWays): node tools/godot/test.mjs lances <part>
## harm: what each takes from whoever is in its way; hold: what else it does to them; five: how many, how far; wall: what a wall does to it; poles: lightning's pairs;
## blade: steel's, left standing; strong: elites and masters; mile: with what mastery changes; lift, dust: the two orbs; solo-<element>: that one, from close; speed.
const OURS := ["harm", "hold", "five", "wall", "poles", "blade", "strong", "mile", "lift", "dust", "fps"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for el in MagicData.ELS:
		if args.has("solo-" + el):
			await _solo(el)
			return
	if args.has("solo-orbs"):
		await _solo_orbs()
		return
	var only := args.filter(func(a): return a in OURS)
	for part in OURS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _clean() -> void:
	super()
	for w in Run.LANCES: Lances._over(w)
	Run.LANCES.clear()
	for e in Run.E: for k in ["borne", "poison", "buried", "grit", "aloft", "upheld"]: if e.has_meta(k): e.remove_meta(k)


## From where there is open ground to the east: twelve squares of it.
func _open() -> void:
	await super()
	await _find(12, false)


func _find(long: int, wall: bool) -> void:
	var z: Zone = t.main.world.zone
	var spot := Vector2.ZERO
	for i in 40000:
		var p := Vector2(20 + i % 360, 20 + i / 360 * 2) * 48 + Vector2(24, 24)
		var ok := true
		for k in long * 2 + 1:
			for s in [-70, 0, 70]:
				var q := p + Vector2(k * 24, s)
				if z.bad_step(q, 14, 0, false) or z.blocks_magic(q, 6, 0) or Heights.level(z, q) != Heights.level(z, p): ok = false; break
			if not ok: break
		if ok and wall: ok = z.blocks_magic(p + Vector2(long * 48 + 60, 0), 6, 0) and z.blocks_magic(p + Vector2(long * 48 + 60, 20), 6, 0) and z.blocks_magic(p + Vector2(long * 48 + 60, -20), 6, 0)
		if ok: spot = p; break
	t.check(spot != Vector2.ZERO, "a place for it")
	t.player().position = spot
	await t.step(4)
	_clean()


func _lance(el: String, dmg := 100.0, aim := 528.0, mods := {}) -> Dictionary:
	return Lances.open(el, 0.0, 0.0, LanceData.LONG, LanceData.HALF, dmg, mods if not mods.is_empty() else _plain(), 1.0, aim)


func _harm() -> void:
	await _open()
	var want := {"fire": [100, 110, 120], "water": [85, 85, 85], "earth": [124, 124, 124], "wind": [85, 85, 85], "lightning": [150, 150, 150], "steel": [90, 115, 140], "frost": [90, 90, 90], "sand": [90, 90, 90], "plant": [85, 85, 85], "steam": [90, 90, 90]}
	for el in want:
		_clean()
		await t.step(3)
		var row := [90, 200, 330].map(func(x): return _doll(Vector2(x, 0)))
		var aside := _doll(Vector2(200, 130))
		await t.step(2)
		_lance(el)
		if el == "lightning": await _through(row, 100, false)
		# (long enough for the blow and not for what stays)
		else: for i in 66:
			for k in 3:
				_bare(row[k])
				row[k].st.plant = 0.0
				if Run.LANCES[0].out.has(row[k]) and el in ["fire", "steam", "plant"]: row[k].position.y = t.player().y - 210
				if row[k].has_meta("poison"): row[k].remove_meta("poison")
			await t.step(1)
		var got: Array = row.map(_lost)
		var ok := true
		for i in 3: if absi(got[i] - want[el][i]) > 5 and not (el in ["fire", "steam"] and got[i] >= want[el][i] and got[i] <= want[el][i] + 21): ok = false
		t.check(ok and _lost(aside) == 0, "%s: %s (and %d aside), and it should be %s" % [el, got, _lost(aside), want[el]])
	# what stays: poison, fire and steam, standing in it all the while
	for q: Array in [["plant", 420, 85 + 15 + 30 + 45 * 3, 85 + 330], ["fire", 240, 130, 178], ["steam", 260, 140, 152]]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(200, 0))
		await t.step(2)
		_lance(q[0])
		var most := 0
		for i in q[1]:
			_bare(e)
			most = maxi(most, Poison.doses(e))
			e.position = t.player().position + Vector2(200, 0)
			await t.step(1)
		t.check(_lost(e) >= q[2] and _lost(e) <= q[3], "%s, standing in it: %d in all, between %d and %d (doses %d)" % [q[0], _lost(e), q[2], q[3], most])
		if q[0] == "plant": t.check(most == 3 and e.st.plant <= 0, "three doses at the most, and it doesn't root")


func _hold() -> void:
	await _open()
	var P: Player = t.player()
	for el in ["water", "wind", "frost", "sand", "earth"]:
		_clean()
		await t.step(3)
		var row := [110, 190, 280].map(func(x): return _doll(Vector2(x, 0)))
		await t.step(2)
		var w := _lance(el, 10.0, 420.0)
		var froze := 0.0
		var swallowed := 0
		var stun := 0.0
		for i in 150:
			await t.step(1)
			froze = maxf(froze, row[0].frozen)
			stun = maxf(stun, row[2].stun)
			swallowed = maxi(swallowed, row.filter(func(e): return e.sunk).size())
			if el == "sand" and i == 130: t.check(row.all(func(e): return Lances.buried(e) and not e.sunk and Combat.speed_factor(e, 0.0) == 0), "sand: out again and buried")
		var x: Array = row.map(func(e): return roundi(e.x - P.x))
		match el:
			"water": t.check(x.all(func(v): return absf(v - 438) < 75), "water leaves them where you aim: %s" % [x])
			"wind": t.check(x.all(func(v): return v < 150), "wind brings them: %s" % [x])
			"frost": t.check(x[0] > 440 and froze > .3 and froze < .56 and absi(x[1] - 190) < 40, "frost carries off the first: %s, frozen %.2f" % [x, froze])
			"sand": t.check(swallowed == 3 and x.all(func(v): return absf(v - 528) < 90), "sand swallows %d and spits them: %s" % [swallowed, x])
			"earth": t.check(stun > .4 and x[2] < 300, "earth stuns: %.2f" % stun)
		t.check(row.all(func(e): return not e.has_meta("borne") and e.visible), "%s lets them go" % el)


func _five() -> void:
	await _open()
	var row := range(7).map(func(i): return _doll(Vector2(80 + i * 60, 0)))
	await t.step(2)
	var w := _lance("earth", 10.0)
	await t.step(80)
	t.check(row.filter(func(e): return _lost(e) > 0).size() == 5 and w.L < 380, "five of seven, and it ends there (%d)" % w.L)
	_clean()
	await t.step(3)
	var far := _doll(Vector2(515, 0))
	await t.step(2)
	_lance("earth", 10.0)
	await t.step(80)
	t.check(_lost(far) > 0, "eleven squares")


func _wall() -> void:
	await _open()
	await _find(5, true)
	for el in ["frost", "lightning", "water", "steel"]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(150, 0))
		e.max = 1000.0
		e.hp = 1000.0
		await t.step(2)
		var w := _lance(el, 10.0)
		var froze := 0.0
		for i in 100:
			_bare(e)
			froze = maxf(froze, e.frozen)
			await t.step(1)
		t.check(w.L < 330 and w.wall, "%s stops at the wall (%d)" % [el, w.L])
		var got := 1000 - e.hp
		match el:
			"frost": t.check(absf(got - 79) < 8 and froze > 1.3, "nailed to it: %.0f, frozen %.2f" % [got, froze])
			"lightning": t.check(absf(got - 80.5) < 8 or absf(got - 15) < 3, "alone, it flies at the nearest wall (or there is none near): %.0f" % got)
			"steel": t.check(w.s.body != null, "the blade is stuck in it")


func _poles() -> void:
	await _open()
	var row := [120, 220, 330, 430].map(func(x): return _doll(Vector2(x, 0)))
	await t.step(2)
	_lance("lightning", 100.0)
	await t.step(70)
	var gap := func(a: int, b: int) -> float: return row[a].position.distance_to(row[b].position)
	t.check(gap.call(0, 1) < 50 and gap.call(2, 3) < 50 and gap.call(1, 2) > 60, "two and two: %.0f, %.0f" % [gap.call(0, 1), gap.call(2, 3)])


func _blade() -> void:
	await _open()
	await _find(5, true)
	var P: Player = t.player()
	for hot in [false, true]:
		_clean()
		await t.step(3)
		var w := _lance("steel", 10.0)
		await t.step(50)
		var foot := Lances.foot(w)
		t.check(w.s.body != null and foot.distance_to(Lances.end(w)) > 40, "it stands there")
		if hot:
			var f := _lance("fire", 1.0)
			await t.step(45)
		var e := _doll((foot + Lances.end(w)) / 2 - P.position + Vector2(0, 60))
		e.max = 1000.0
		e.hp = 1000.0
		await t.step(2)
		Combat.shove(e, 0, -700)
		Crash.fling(e, Crash.HARD)
		for i in 12:
			if not hot: _bare(e)
			await t.step(1)
		t.check(absf(1000 - e.hp - (150 if hot else 120)) < 22, "thrown against its edge%s: %.0f" % [", red hot" if hot else "", 1000 - e.hp])
		if hot: t.check(e.st.fire > 0, "and alight")
	await t.step(260)
	t.check(Run.LANCES.is_empty(), "four seconds and it is gone")


func _strong() -> void:
	await _open()
	var P: Player = t.player()
	for tier in ["elite", "boss"]:
		for el in ["water", "wind", "frost", "sand", "lightning"]:
			_clean()
			await t.step(3)
			var e := _doll(Vector2(200, 0), tier)
			await t.step(2)
			_lance(el, 10.0, 440.0)
			await t.step(110)
			var x := e.x - P.x
			t.check((absf(x - 200) < 14) if tier == "boss" else (absf(x - 200) < 190), "%s, %s: from 200 to %.0f" % [tier, el, x])
			t.check(not e.has_meta("borne") and not e.sunk, "%s let go" % tier)


func _mile() -> void:
	await _open()
	var P: Player = t.player()
	for q: Array in [[{"lance:m3": 0}, "m3 a"], [{"lance:m3": 1}, "m3 b"], [{"lance:m8": 0}, "m8 a"], [{"lance:m8": 1}, "m8 b"], [{"lance:m14": 0}, "m14 a"], [{"lance:m14": 1}, "m14 b"], [{"lance:m20": 0}, "m20 a"], [{"lance:m20": 1}, "m20 b"]]:
		_clean()
		Save.d.xp.lance = Rules.xp_for_level("lance", 25)
		for k in Save.d.picks.keys(): if k.begins_with("lance"): Save.d.picks.erase(k)
		for k in q[0]: Save.d.picks[k] = q[0][k]
		Rules.invalidate()
		Save.d.slots[0] = {"el": "fire", "form": "lance", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		P.mana = P.max_mana
		var row := [100, 220].map(func(x): return _doll(Vector2(x, 0)))
		await t.step(3)
		_point(Vector2.RIGHT)
		P.aim = P.position + Vector2(200, 0)
		Spells.cast_slot(0, P.aim.x, P.aim.y)
		var most := 0
		for i in 130:
			most = maxi(most, Run.LANCES.size())
			await t.step(1)
		print("      %s: %d lances, %s" % [q[1], most, row.map(_lost)])
		t.check(most >= 1 and _lost(row[0]) > 0, "cast with %s" % q[1])


func _lift() -> void:
	await _open()
	var P: Player = t.player()
	for q: Array in [["normal", true], ["boss", false]]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(130, 0), q[0])
		await t.step(2)
		Spells._orb("wind", 10.0, _plain(), P.x + 200, P.y)
		var up := 0
		var struck := false
		for i in 80:
			await t.step(1)
			if e.has_meta("aloft"): up += 1
		t.check((up > 45 and up < 56) if q[1] else up == 0, "%s: %d frames up in the air" % [q[0], up])
	_clean()
	await t.step(3)
	var e := _doll(Vector2(130, 0))
	await t.step(2)
	Spells._orb("wind", 10.0, _plain(), P.x + 200, P.y)
	for i in 60:
		await t.step(1)
		if e.has_meta("upheld"): break
	await t.step(14)
	var x := e.x
	Combat.hit_enemy(e, 5.0, "fire", _plain(), {"form": "orb", "fly": Vector2.RIGHT})
	await t.step(30)
	t.check(e.x - x > 60, "struck up there, it goes flying: %.0f" % (e.x - x))


func _dust() -> void:
	await _open()
	var P: Player = t.player()
	var e := _doll(Vector2(150, 0))
	await t.step(2)
	Spells._orb("sand", 10.0, _plain(), P.x + 200, P.y)
	await t.step(30)
	t.check(e.has_meta("grit") and Run.ZN.any(func(z): return z.kind == "dust" and z.r > 55 and z.r < 65), "a cloud, and sand in its eyes")
	t.check(OrbWays.blinded(e) and Combat.speed_factor(e, 0.0) > .99, "it can't see, and walks as fast as ever (%.2f)" % Combat.speed_factor(e, 0.0))
	await t.step(120)
	t.check(OrbWays.blinded(e), "two seconds later, still")
	await t.step(70)
	t.check(not OrbWays.blinded(e), "and then no more")
	# how often it misses
	for tier: Array in [["normal", .5], ["elite", .333], ["boss", .2]]:
		_clean()
		await t.step(3)
		e = _doll(Vector2(150, 0), tier[0])
		var gone := 0
		for i in 600:
			Run.PR.clear()
			e.set_meta("grit", Run.time + 1)
			Run.PR.append({"x": e.x, "y": e.y, "vx": -300.0, "vy": 0.0, "team": "enemy"})
			OrbWays.astray(e, [Run.PR], [0])
			if Run.PR[0].has("stray"): gone += 1
		Run.PR.clear()
		t.check(absf(gone / 600.0 - tier[1]) < .07, "%s misses %.2f of the time" % [tier[0], gone / 600.0])
	# and one of their own takes it
	_clean()
	await t.step(3)
	var a := _doll(Vector2(200, 0))
	var b := _doll(Vector2(200, 80))
	await t.step(2)
	Run.PR.append(Spells.proj({"team": "enemy", "x": a.x, "y": a.y, "vx": 0.0, "vy": 260.0, "life": 1.0, "el": "fire", "form": "orb", "dmg": 20.0, "r": 7.0, "child": true}))
	Run.PR[0].stray = a
	await t.step(40)
	t.check(_lost(b) == 30 and _lost(a) == 0, "one that goes astray hits another of them: %d" % _lost(b))


func _fps() -> void:
	await _open()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for el in [""] + MagicData.ELS:
		_clean()
		await t.step(3)
		var row := range(5).map(func(i): return _doll(Vector2(90 + i * 85, 0)))
		if el != "": _lance(el, 1.0)
		var from := Time.get_ticks_usec()
		for i in 60:
			for e in row: if is_instance_valid(e): e.hp = 99999.0
			await t.main.get_tree().process_frame
		print("      %-9s %.1f ms a frame" % [el, (Time.get_ticks_usec() - from) / 60000.0])
	t.check(true, "measured")


func _camera(c: Vector2, zoom: float) -> Camera2D:
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * zoom
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	DirAccess.make_dir_recursive_absolute(LOOK)
	return cam


func _solo(el: String) -> void:
	await _open()
	var P: Player = t.player()
	if el in ["frost", "steel", "lightning"]: await _find(9, true)
	var c: Vector2 = P.position
	var cam := _camera(c, 2.0)
	var life: float = LanceData.KINDS[el].reach + LanceData.KINDS[el].get("back", 0.0) + LanceData.KINDS[el].after
	for take in 2:
		var foes := []
		var at := [["pebble", Vector2(120, 4)], ["spiker", Vector2(225, -6)], ["pebble", Vector2(345, 5)]]
		if el == "lightning" and take == 0: at.append(["pebble", Vector2(430, -4)])
		for q in at.slice(0, 4 if take == 0 else 1): foes.append(_doll(q[1], "normal", q[0]))
		await t.step(6)
		_point(Vector2.RIGHT)
		await t.step(1)
		var w := _lance(el, 5.0, 440.0)
		w.seed = 211 + take * 37
		if args_crit(): w.tier = 2
		for i in int(minf(life, 6) * 30) + 6:
			P.position = c
			cam.global_position = c + Vector2(330 if el == "sand" else 265, 0)
			cam.reset_smoothing()
			for e in foes: if is_instance_valid(e): e.hp = 99999.0
			P.hp = P.max
			Run.TX.clear()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/lance-%s%d-%03d.jpg" % [LOOK, el, take, i], .92)
		_clean()
		await t.step(4)


func _solo_orbs() -> void:
	await _open()
	var P: Player = t.player()
	var c: Vector2 = P.position
	var cam := _camera(c, 2.4)
	for el in ["wind", "sand"]:
		var foes := [_doll(Vector2(190, 0), "normal", "spiker"), _doll(Vector2(215, 90))]
		await t.step(6)
		Spells._orb(el, 5.0, _plain(), P.x + 200, P.y)
		for i in 120:
			P.position = c
			cam.global_position = c + Vector2(170, 10)
			cam.reset_smoothing()
			if el == "wind" and i == 16: Spells._orb("steel", 5.0, _plain(), P.x + 200, P.y)
			for e in foes: if is_instance_valid(e): e.hp = 99999.0
			Run.TX.clear()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/orb-%s-%03d.jpg" % [LOOK, el, i], .92)
		_clean()
		await t.step(4)


func args_crit() -> bool: return OS.get_cmdline_user_args().has("crit")

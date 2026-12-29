extends "res://tests/traps.gd"
## The ten novas (v0.175, Novas, NovaFX): node tools/godot/test.mjs novas <part>
## harm: what each takes from whoever it catches; hold: what else it does to them; aim: the whirlpool; sweep: what wind turns aside; gate: the wall of sand; tied: the vines;
## strong: elites and masters; mile: with what mastery changes; crash: thrown against a wall; solo-<element>: that one alone, from close; speed: how long a frame takes.
const MINE := ["harm", "hold", "aim", "sweep", "gate", "tied", "strong", "master", "mile", "mile2", "crash", "speed"]
const FAR := 110.0


func run(runner) -> void:
	t = runner
	for el in MagicData.ELS:
		if OS.get_cmdline_user_args().has("solo-" + el):
			await _solo(el)
			return
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in MINE)
	for part in MINE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _clean() -> void:
	super()
	Run.NOVAS.clear()
	for e in Run.E: for k in ["whirl", "hurled", "crashed"]: if e.has_meta(k): e.remove_meta(k)


func _nova(el: String, dmg := 100.0) -> Dictionary:
	return Novas.open(el, t.player().position, FAR, dmg, _plain(), 1.0, el == "water")


func _lost(e: Enemy) -> int: return roundi(99999.0 - e.hp)


## `n` frames, with every status taken off as it comes.
func _through(row: Array, n: int, still := true) -> void:
	var at: Array = row.map(func(e): return e.position)
	for i in n:
		for k in row.size():
			_bare(row[k])
			row[k].st.plant = 0.0
			if still: row[k].position = at[k]
		await t.step(1)


func _harm() -> void:
	await _open()
	# near, at the edge, and outside: apart from each other
	var spots := [Vector2(45, 0), Vector2(-104, 0), Vector2(0, 210)]
	var want := {"fire": [80, 80, 0], "water": [70, 70, 0], "earth": [101, 66, 0], "wind": [70, 70, 0], "lightning": [80, 80, 0], "frost": [85, 85, 0], "sand": [40, 40, 0], "plant": [75, 75, 0], "steam": [101, 101, 50]}
	for el in want:
		_clean()
		await t.step(3)
		var row := spots.map(func(p): return _doll(p))
		t.player().aim = t.player().position + Vector2(0, -100)
		await t.step(2)
		_nova(el)
		await _through(row, 250)
		var got: Array = row.map(_lost)
		var ok := true
		for i in 3: if absi(got[i] - want[el][i]) > 4 and not (el == "steam" and got[i] >= 50 and got[i] <= 104) and not (el == "sand" and i == 1): ok = false
		t.check(ok, "%s: %s, and it should be %s" % [el, got, want[el]])
	# steel: one alone, and four
	for n in [1, 4]:
		_clean()
		await t.step(3)
		var row := range(n).map(func(i): return _doll(Vector2.from_angle(i * TAU / n + .3) * 60))
		await t.step(2)
		_nova("steel")
		await _through(row, 120)
		var got: Array = row.map(_lost)
		var all: int = got.reduce(func(a, b): return a + b)
		t.check(absi(all - (60 * n + 90)) <= 6 and got.all(func(v): return v >= 60), "steel with %d: %s" % [n, got])
	# lightning, the more the harder
	for n in [1, 4, 9]:
		_clean()
		await t.step(3)
		var row := range(n).map(func(i): return _doll(Vector2.from_angle(i * TAU / n) * 70))
		await t.step(2)
		_nova("lightning")
		await _through(row, 60)
		t.check(row.all(func(e): return absi(_lost(e) - mini(120, 60 + 10 * n)) <= 4), "lightning with %d: %s" % [n, row.map(_lost)])
	# fire takes at once what was left to burn
	_clean()
	await t.step(3)
	var e := _doll(Vector2(60, 0))
	e.st.fire = 3.0
	e.burn_dps = 20.0
	e.burn_stacks = 2
	_nova("fire")
	await t.step(40)
	t.check(absi(_lost(e) - 200) <= 16 and e.st.fire <= 0, "fire: 80, and the 120 it had left to burn (%d)" % _lost(e))


func _hold() -> void:
	await _open()
	# earth cuts what they were doing
	var e := _doll(Vector2(60, 0))
	Run.TE.append({"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": 60.0, "w": 0.0, "t": 3.0, "total": 3.0, "el": "earth", "form": "nova", "dmg": 1.0, "who": e.def.id})
	_nova("earth")
	await t.step(15)
	t.check(Run.TE.size() == 1, "earth: before the foot lands, nothing")
	await t.step(25)
	t.check(Run.TE.is_empty(), "and then what it was about to do is gone")
	# frost: shut a second, and struck it bursts sooner
	for early in [false, true]:
		_clean()
		await t.step(3)
		e = _doll(Vector2(60, 0))
		var near := _doll(Vector2(92, 10))
		var w := _nova("frost")
		await t.step(30)
		t.check(e.frozen > .3 and w.ice.size() == 2, "frost: both in their ice (%.2f)" % e.frozen)
		if early:
			Combat.hit_enemy(e, 1.0, "steel", _plain(), {"form": "orb"})
			await t.step(2)
			t.check(not w.bursts.is_empty() and e.frozen <= 0, "struck, it bursts at once")
			t.check(_lost(near) >= 80, "and hurts the one beside it (%d)" % _lost(near))
		else:
			await _through([e, near], 90)
			t.check(w.bursts.size() == 2 and absi(_lost(e) - 130) <= 6 and absi(_lost(near) - 130) <= 6, "side by side each takes the other's splinters too (%d, %d)" % [_lost(e), _lost(near)])


func _aim() -> void:
	await _open()
	var P: Player = t.player()
	for way in [Vector2(0, -1), Vector2(1, 0), Vector2(-.7, .7)]:
		_clean()
		await t.step(3)
		var row := range(5).map(func(i): return _doll(Vector2.from_angle(i * TAU / 5 + .4) * (50 + i * 11)))
		await t.step(2)
		_point(way)
		await t.step(1)
		var w := _nova("water")
		var close := INF
		for i in 97:
			await t.step(1)
			for e in row:
				_bare(e)
				close = minf(close, e.position.distance_to(P.position))
		t.check(close > 34, "water: nobody is carried onto you (%.0f)" % close)
		for i in 24:
			for e in row: _bare(e)
			await t.step(1)
		var spot: Vector2 = P.position + way * minf(Controls.STICK_REACH, FAR * NovaData.KINDS.water.far)
		var off: Array = row.map(func(e): return roundi(e.position.distance_to(spot)))
		t.check(off.max() < 62, "and they all end where you aim (%s from it)" % [off])
		t.check(row.all(func(e): return absi(_lost(e) - 70) <= 4), "30 and 40 (%s)" % [row.map(_lost)])
		await t.step(10)
		t.check(row.all(func(e): return not e.has_meta("whirl")), "and it lets them go")


## (with the stick, which stays where it is left: the mouse is the owner's)
func _point(way: Vector2) -> void:
	Controls.device = Controls.Device.PAD
	Controls.last_dir = way.normalized()


func _sweep() -> void:
	await _open()
	var P: Player = t.player()
	Run.PR.append(Spells.proj({"team": "enemy", "x": P.x + 90, "y": P.y, "vx": -200.0, "vy": 0.0, "life": 3.0, "el": "fire", "form": "orb", "dmg": 5.0, "r": 7.0, "child": true}))
	Run.WV.append(Spells.wave({"team": "enemy", "x": P.x, "y": P.y - 100, "dx": 0.0, "dy": 1.0, "max": 300, "w": 50.0, "el": "water", "dmg": 5.0}))
	var hp := P.hp
	_nova("wind")
	await t.step(60)
	t.check(P.hp >= hp, "wind: neither the orb nor the wave gets to you")
	t.check(Run.PR.is_empty(), "and they fade")


func _gate() -> void:
	await _open()
	var P: Player = t.player()
	var in_ := _doll(Vector2(50, 0))
	var out := _doll(Vector2(-190, 0))
	await t.step(2)
	var c := P.position
	_nova("sand")
	await t.step(25)
	for e in [in_, out]:
		e.sp = 120.0
		e.aggro = true
	P.position = c + Vector2(430, 0)
	var far := 0.0
	var near := INF
	for i in 150:
		await t.step(1)
		for e in [in_, out]:
			_bare(e)
			e.st.sand = 0.0
		if i > 5:
			far = maxf(far, in_.position.distance_to(c))
			near = minf(near, out.position.distance_to(c))
	t.check(far < FAR and near > FAR, "sand: the one inside stays inside (%.0f) and the one outside, outside (%.0f)" % [far, near])
	t.check(_lost(in_) > 50, "and touching it hurts (%d)" % _lost(in_))
	await t.step(80)
	t.check(in_.position.distance_to(c) > FAR, "when it falls, they are free")


func _tied() -> void:
	await _open()
	var row := range(3).map(func(i): return _doll(Vector2.from_angle(i * TAU / 3) * 60))
	await t.step(2)
	var w := _nova("plant")
	await t.step(70)
	t.check(w.ring.size() == 3 and w.rest.size() == 3, "plant: three, tied one to the next")
	var was: Array = row.map(func(e): return e.position)
	for e in row: _bare(e)
	Combat.shove(row[0], 900, 0)
	await t.step(50)
	var moved: Array = range(3).map(func(i): return roundi(row[i].position.distance_to(was[i])))
	t.check(moved[0] > 50 and moved[1] > 20 and moved[2] > 20, "push one and the rest go after it (%s)" % [moved])
	row[0].hp = 0
	await t.step(8)
	t.check(w.ring.size() == 2, "one falls: the other two take each other's vine")
	await t.step(150)
	t.check(Run.NOVAS.is_empty(), "and it lets go")
	_clean()
	await t.step(3)
	var one := _doll(Vector2(60, 0))
	w = _nova("plant")
	await t.step(80)
	t.check(w.alone and one.st.plant > 1, "alone, it is tied to the ground (%.1f)" % one.st.plant)


func _strong() -> void: await _tier(["elite"])
func _master() -> void: await _tier(["boss"])


func _tier(tiers: Array) -> void:
	await _open()
	for tier in tiers:
		for el in MagicData.ELS:
			_clean()
			await t.step(3)
			var e := _doll(Vector2(60, 10), tier)
			await t.step(2)
			var at := e.position
			t.player().aim = t.player().position + Vector2(-100, 0)
			var w := _nova(el)
			await t.step(60)
			if tier == "boss":
				t.check(e.position.distance_to(at) < 40 and e.frozen <= 0, "%s: a master keeps its ground (%.0f)" % [el, e.position.distance_to(at)])
			await t.step(160)
			t.check(_lost(e) > 30, "%s, %s: %d" % [el, tier, _lost(e)])
	_clean()
	await t.step(3)
	var b := _doll(Vector2(60, 0), "boss")
	var w := _nova("sand")
	await t.step(25)
	b.sp = 200.0
	b.aggro = true
	t.player().position += Vector2(300, 0)
	await t.step(50)
	t.check(w.has("broken"), "sand: a master breaks the wall")


func _mile() -> void: await _picks(MagicData.ELS.slice(0, 5))
func _mile2() -> void: await _picks(MagicData.ELS.slice(5))


func _picks(els: Array) -> void:
	await t.from_save("late", "deep2", Vector2(400, 225), {"milestones": null})
	for e in Run.E: e.hp = 0
	await t.step(4)
	var P: Player = t.player()
	Save.d.xp.nova = Rules.xp_for_level("nova", 25)
	for el in els:
		for pick in 2:
			_clean()
			await t.step(3)
			for m in [3, 5, 8, 10, 15, 20, 25]: Save.d.picks["nova:m%d" % m] = pick
			Rules.invalidate()
			Save.d.slots[0] = {"el": el, "form": "nova", "inf": null, "carry": []}
			Run.cds = [0.0, 0.0, 0.0, 0.0]
			P.mana = P.max_mana
			P.aim = P.position + Vector2(100, 0)
			var e := _doll(Vector2(60, 0))
			var e2 := _doll(Vector2(-50, 20))
			await t.step(2)
			Run.shield.t = 0.0
			P.stun = 0.0
			P.frozen = 0.0
			P.hp = P.max
			Spells.cast_slot(0, P.aim.x, P.aim.y)
			if Run.NOVAS.is_empty(): print("      ", [P.position, P.mana, Run.cds, Rules.unlocked(el), Save.d.slots[0], P.hp])
			var most := 0
			for i in 200:
				await t.step(1)
				most = maxi(most, Run.NOVAS.size())
				for q in [e, e2]: q.position = q.position.move_toward(P.position + (Vector2(60, 0) if q == e else Vector2(-50, 20)), 20)
			t.check(most >= 1 and _lost(e) > 0 and _lost(e2) > 0, "%s, choice %d: %d at once, %d and %d" % [el, pick, most, _lost(e), _lost(e2)])


func _crash() -> void:
	await _open()
	var z: Zone = t.main.world.zone
	var P: Player = t.player()
	var spot := Vector2.ZERO
	for i in 6000:
		var p := Vector2(20 + i % 130, 20 + i / 130 * 3) * 48
		if not z.bad_step(p, 60, 0, false) and not z.bad_step(p + Vector2(60, 0), 16, 0, false) and z.bad_step(p + Vector2(130, 0), 10, 0, false) and z.bad_step(p + Vector2(160, 0), 10, 0, false) and Heights.level(z, p) == Heights.level(z, p + Vector2(160, 0)): spot = p; break
	t.check(spot != Vector2.ZERO, "a wall by some open ground")
	P.position = spot
	await t.step(4)
	_clean()
	var e := _doll(Vector2(60, 0))
	e.max = 1000.0
	e.hp = 1000.0
	await t.step(2)
	_nova("wind", 10.0)
	await _through([e], 60, false)
	t.check(absf(1000 - e.hp - 77) < 6, "wind, against a wall: seven per cent of its life more (%.0f)" % (1000 - e.hp))
	# against another
	await _open()
	var a := _doll(Vector2(60, 0))
	var b := _doll(Vector2(150, 0))
	for q in [a, b]:
		q.max = 1000.0
		q.hp = 1000.0
	await t.step(2)
	_nova("wind", 10.0)
	await _through([a, b], 60, false)
	t.check(absf(1000 - a.hp - 42) < 5 and absf(1000 - b.hp - 35) < 5, "against another: half, and both (%.0f, %.0f)" % [1000 - a.hp, 1000 - b.hp])


func _solo(el: String) -> void:
	await _open()
	var P: Player = t.player()
	var c: Vector2 = P.position
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * (1.35 if el == "steam" else 1.9)
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	DirAccess.make_dir_recursive_absolute(LOOK)
	var life: float = NovaData.KINDS[el].life
	for take in 2:
		var foes := []
		for q: Array in [["pebble", Vector2(72, -20)], ["spiker", Vector2(-58, 48)], ["pebble", Vector2(-40, -74)], ["pebble", Vector2(30, 84)]].slice(0, 4 if take == 0 else 2):
			foes.append(_doll(q[1], "normal", q[0]))
		await t.step(6)
		if el == "fire": for e in foes.slice(0, 2): e.st.fire = 4.0; e.burn_dps = 2.0; e.burn_stacks = 1
		_point(Vector2(150, -30))
		await t.step(1)
		_nova(el, 5.0)
		if not Run.NOVAS.is_empty(): Run.NOVAS[-1].seed = 211 + take * 37
		for i in int(life * 30) + 6:
			if el == "sand" and i == 14:
				for e in foes:
					e.sp = 90.0
					e.aggro = true
			if el == "plant" and i == 55: Combat.shove(foes[0], 700, -200)
			P.position = c
			cam.global_position = c
			cam.reset_smoothing()
			for e in foes: if is_instance_valid(e): e.hp = 99999.0
			P.hp = P.max
			Run.TX.clear()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/nova-%s%d-%03d.jpg" % [LOOK, el, take, i], .92)
		_clean()
		await t.step(4)
	t.check(Run.NOVAS.is_empty(), "%s: filmed" % el)


func _speed() -> void:
	await _open()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var P: Player = t.player()
	var row := range(10).map(func(i): return _doll(Vector2.from_angle(i * TAU / 10) * (55 + i * 5)))
	for el in [""] + MagicData.ELS:
		if el != "": _nova(el, 1.0)
		var from := Time.get_ticks_usec()
		for i in 60:
			for e in row: e.hp = 99999.0
			await t.main.get_tree().process_frame
		print("      %-9s %.1f ms a frame" % [el, (Time.get_ticks_usec() - from) / 60000.0])
		_clean()
		await t.step(3)
		row = range(10).map(func(i): return _doll(Vector2.from_angle(i * TAU / 10) * (55 + i * 5)))
	t.check(true, "measured")

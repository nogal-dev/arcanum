extends "res://tests/stone.gd"
## The ten traps (v0.162, Traps, TrapFX): node tools/godot/test.mjs traps <part>
## cast: thrown for real, with what mastery changes in them; harm: what each does to whoever it catches; hold: who can walk and attack; wait: those that lie in wait; again: Afterburst; theirs: a creature's;
## solo-<element>: that one alone, from close, for a video (the owner wants them one at a time);
## one, two: five elements each, frames to test/look; many: how long a frame takes.
const ALL := ["cast", "harm", "hold", "wait", "again", "theirs", "strong", "one", "two", "red", "many", "lantern", "pit", "left"]
const HALF := {"one": ["fire", "water", "earth", "wind", "lightning"], "two": ["steel", "plant", "frost", "sand", "steam"]}
const LOOK := "C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look"


func run(runner) -> void:
	t = runner
	for el in MagicData.ELS + MagicData.LATE:
		if OS.get_cmdline_user_args().has("solo-" + el):
			await _solo(el)
			return
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in ALL)
	for part in ALL:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await _start()
	_clean()


func _clean() -> void:
	for e in Run.E: e.hp = 0
	for l in [Run.TR, Run.SPRUNG, Run.TX, Run.FX, Run.ZN, Run.TE, Run.PR]: l.clear()
	Run.delayed.clear()


## No mastery, no criticals: a trap's own numbers.
func _plain() -> Dictionary:
	var m: Dictionary = Spells.ZERO.duplicate()
	m.tier = 0
	return m


func _put(el: String, at: Vector2, dmg := 100.0) -> Dictionary:
	var arm: float = MagicData.TRAVEL.trapArm
	Run.TR.append({"team": "player", "x": at.x, "y": at.y, "t": arm, "arm": arm, "age": 0.0, "trap": false, "life": 0.0, "el": el, "dmg": dmg, "r": 70.0, "mods": _plain()})
	return Run.TR[-1]


## One that stands still: it loses what the trap does to it and nothing else (statuses are taken off as they come).
func _doll(off: Vector2, tier := "normal", id := "pebble") -> Enemy:
	var e := _foe(id, off, tier)
	e.max = 99999.0
	e.hp = 99999.0
	e.sp = 0.0
	e.cd = 99.0
	e.aggro = false
	return e


func _bare(e: Enemy) -> void:
	for k in ["fire", "steel", "lightning", "wind", "water"]: e.st[k] = 0.0
	e.soak = 0
	e.steam_dps = 0.0
	e.sand_dps = 0.0
	e.root_dps = 0.0
	e.nat_again.clear()
	for k in e.nat: e.nat[k] = -9.0


func _cast() -> void:
	# (every magic at mastery 25, no milestones picked)
	await t.from_save("late", "deep2", Vector2(400, 225), {"milestones": null})
	for e in Run.E: e.hp = 0
	await t.step(4)
	var P: Player = t.player()
	var throw := func(picks: Dictionary) -> void:
		_clean()
		Save.d.xp.trap = Rules.xp_for_level("trap", 9)      # (later on, both options of a milestone are yours)
		for k in picks: Save.d.picks[k] = picks[k]
		Rules.invalidate()
		Save.d.slots[0] = {"el": "earth", "form": "trap", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		P.mana = P.max_mana
		P.aim = P.position + Vector2(150, 0)
		Spells.cast_slot(0, P.aim.x, P.aim.y)
	throw.call({"trap:m3": 1, "trap:m8": 1})
	t.check(Run.TR.size() == 1 and absf(Run.TR[0].arm * (1 + Run.TR[0].mods.speed) - 1.15) < .01, "it takes %.2f s in all" % Run.TR[0].arm)
	var e := _doll(Vector2(150, 0))
	var ks := []
	for i in 160:
		await t.step(1)
		for w in Run.SPRUNG: if not ks.has(w.k): ks.append(w.k)
	t.check(ks == [1.0, .5], "Afterburst: it goes off twice, the second time at half (%s)" % [ks])
	throw.call({"trap:m3": 0, "trap:m8": 0})
	var r: Dictionary = Run.TR[0]
	t.check(r.trap and absf(r.arm * (1 + r.mods.speed) - .69) < .01, "Quick, and lying in wait: ready in %.2f s" % (r.arm * TrapData.READY))
	await t.step(80)
	t.check(Run.TR.has(r) and r.trap, "nobody comes: it waits")
	e = _doll(Vector2(150, 0))
	await t.step(5)
	t.check(e.hp >= 99999, "somebody treads on it: a moment")
	await t.step(12)
	t.check(e.hp < 99999, "and it springs")


func _harm() -> void:
	await _open()
	var C := Vector2(0, -150)
	# in the middle, by the edge, and just outside (whom the water drags in as well)
	var want := {"fire": [110, 110, 30], "water": [110, 110, 110], "earth": [130, 130, 0], "wind": [70, 70, 0], "lightning": [90, 90, 0], "steel": [140, 60, 0], "plant": [80, 80, 0],
		"frost": [55, 55, 0], "sand": [65, 65, 0], "steam": [100, 100, 0]}
	for el in MagicData.ELS:
		_clean()
		await t.step(3)
		var foes := [_doll(C + Vector2(4, 0)), _doll(C + Vector2(-46, 0)), _doll(C + Vector2(94, 0))]
		var r := _put(el, t.player().position + C)
		var first := -1.0
		var seen := {}
		for i in 280:
			for e in foes: _bare(e)
			await t.step(1)
			if first < 0 and foes[0].hp < 99999: first = Run.time
			if i == 66: t.check(foes.all(func(e): return e.hp > 99998), "%s: nothing before it springs" % el)
		var lost: Array = foes.map(func(e): return roundi(99999.0 - e.hp))
		# (earth hits a third harder, always has: 1.3 of 85 and 15)
		var ok := true
		for i in 3: if absf(lost[i] - want[el][i]) > maxf(3, want[el][i] * .04): ok = false
		t.check(ok, "%s: %s of 100, as %s" % [el, lost, want[el]])


func _hold() -> void:
	await _open()
	for el in ["earth", "wind", "lightning", "plant", "frost", "sand"]:
		_clean()
		await t.step(3)
		var c: Vector2 = t.player().position + Vector2(0, -190)
		var e := _doll(Vector2(-22, -190), "normal", "archer")
		_put(el, c)
		await t.step(70)
		e.sp = 60.0
		e.aggro = true
		e.cd = 1.0
		var at := e.position
		var up := 0.0
		var cd := 9.0
		var still := 0
		var seen := {}
		for i in 60:
			var was := e.position
			await t.step(1)
			up = maxf(up, Artifacts.lift(e))
			if e.has_meta("glide"): seen.glide = true
			if e.position.distance_to(was) < .15: still += 1
			if not seen.has("cast") and e.cast_at > Run.time - .1: seen.cast = i
		match el:
			"earth": t.check(up > 1 and e.position.distance_to(at) < 90, "earth: up in the air (%.1f), and lands almost where it was (%.0f)" % [up, e.position.distance_to(at)])
			"wind": t.check(up > .9 and e.position.distance_to(c) > 100, "wind: up, and let go far away (%.0f)" % e.position.distance_to(c))
			"lightning": t.check(still > 45 and not seen.has("cast"), "lightning: it neither walks (%d of 60) nor attacks" % still)
			"plant": t.check(still > 45 and seen.has("cast"), "plant: it doesn't walk (%d of 60) but it attacks (%s)" % [still, seen.get("cast", "never")])
			"frost": t.check(seen.has("glide"), "frost: it slides (%.0f)" % e.position.distance_to(at))
			"sand": t.check(still < 45, "sand: it can move (%.0f away from the middle)" % e.position.distance_to(c))
	# (ice: somebody who walks right across it takes about three seconds)
	_clean()
	await t.step(3)
	var ice: Vector2 = t.player().position + Vector2(0, -190)
	var walker := _doll(Vector2(0, -250))
	_put("frost", ice)
	await t.step(68)
	walker.sp = 75.0
	walker.aggro = true
	var on := 0
	for i in 220:
		await t.step(1)
		if walker.has_meta("glide"): on += 1
	t.check(on > 140, "frost: who walks across it is on it %.1f s" % (on / 60.0))
	# sand gathers those who stand, and somebody who wants to get out does, slowly
	_clean()
	await t.step(3)
	var here: Vector2 = t.player().position + Vector2(0, -190)
	var idle := _doll(Vector2(60, -190))
	_put("sand", here)
	await t.step(69 + 110)
	t.check(idle.position.distance_to(here) < 30, "sand: whoever stands is taken to the middle (%.0f)" % idle.position.distance_to(here))
	# wind against a wall
	_clean()
	var z: Zone = t.main.world.zone
	var spot := Vector2.ZERO
	for i in 4000:
		var p := Vector2(20 + i % 130, 20 + i / 130 * 4) * 48
		if not z.bad_step(p, 80, 0, false) and z.bad_step(p + Vector2(150, 0), 10, 0, false) and z.bad_step(p + Vector2(-150, 0), 10, 0, false): spot = p; break
	if spot != Vector2.ZERO:
		t.player().position = spot
		await t.step(4)
		for e in Run.E: e.hp = 0
		var row := []
		for i in 5: row.append(_doll(Vector2.from_angle(i * TAU / 5) * 40))
		_put("wind", spot)
		for i in 170:
			for e in row: _bare(e)
			await t.step(1)
		# (a doll has 99999 of life: seven per cent of it is what the blow takes)
		var lost: Array = row.map(func(e): return roundi(99999.0 - e.hp))
		t.check(lost.any(func(v): return absi(v - 70 - 7000) <= 60) and lost.all(func(v): return absi(v - 70) <= 4 or absi(v - 70 - 7000) <= 60 or absi(v - 70 - 3500) <= 60 or absi(v - 70 - 7000) <= 60), "wind: 70, and a strong blow for who hits a wall (%s)" % [lost])


func _wait() -> void:
	await _open()
	var c: Vector2 = t.player().position + Vector2(0, -190)
	var r := _put("steel", c)
	r.trap = true
	r.t = 0.0
	r.life = 8.0
	var e := _doll(Vector2(0, -190))
	await t.step(38)
	t.check(e.hp >= 99999 and r.trap, "with somebody on it from the start, it still sets itself first")
	await t.step(30)
	t.check(e.hp < 99999, "and springs as soon as it is ready")
	_clean()
	await t.step(3)
	r = _put("steel", c)
	r.trap = true
	r.t = 0.0
	r.life = 2.0
	await t.step(100)
	t.check(r.trap and Traps.stage(r)[2], "with nobody there it waits, still")
	await t.step(30)
	t.check(not Run.SPRUNG.is_empty() or not Run.TR.has(r), "and goes off by itself at the end")


func _again() -> void:
	await _open()
	for el in ["fire", "earth", "plant", "frost"]:
		_clean()
		await t.step(3)
		var c := Vector2(0, -150)
		var e := _doll(c)
		var r := _put(el, t.player().position + c)
		r.t = 9.0
		Traps.spring(r)
		Run.after(TrapData.KINDS[el].again, func(): Traps.spring(r, .5))
		Run.TR.clear()
		for i in 300:
			_bare(e)
			if i > 40: e.position = t.player().position + c if not e.has_meta("aloft") else e.position
			await t.step(1)
		var once: float = {"fire": 110, "earth": 130, "plant": 80, "frost": 55}[el]
		t.check(absf(99999 - e.hp - once * 1.5) < once * .12, "%s twice: %.0f, half as much again as %.0f" % [el, 99999 - e.hp, once])


func _strong() -> void:
	await _open()
	for el in ["earth", "wind", "lightning"]:
		_clean()
		await t.step(3)
		var c := Vector2(0, -170)
		var es := [_doll(c + Vector2(-26, 0)), _doll(c + Vector2(26, 0), "elite"), _doll(c + Vector2(0, 30), "boss")]
		_put(el, t.player().position + c)
		var top := [0.0, 0.0, 0.0]
		var held := [0, 0, 0]
		for i in 150:
			await t.step(1)
			for j in 3:
				top[j] = maxf(top[j], Artifacts.lift(es[j]))
				if es[j].stun > 0 or es[j].has_meta("aloft"): held[j] += 1
		t.check(held[0] >= held[1] and held[1] > held[2], "%s: held %s frames (common, elite, master)" % [el, held])
		if el != "lightning": t.check(top[2] == 0.0 and top[1] > 0, "%s: a master doesn't leave the ground" % el)


## A creature's: its blow hurts you once (what it leaves: left).
func _theirs() -> void:
	await _open()
	var P: Player = t.player()
	for el in ["frost", "earth"]:
		_clean()
		await t.step(3)
		P.hp = P.max
		P.iframes = 0
		for k in P.st: P.st[k] = 0.0
		Run.TR.append({"team": "enemy", "x": P.x, "y": P.y, "t": MagicData.TRAVEL.trapArm, "arm": MagicData.TRAVEL.trapArm, "age": 0.0, "trap": false, "life": 0.0, "el": el, "dmg": 10.0, "r": 62.0, "mods": null})
		await t.step(66)
		t.check(P.hp >= P.max - .01, "%s: time to get away" % el)
		await t.step(8)
		var hp := P.hp
		t.check(hp < P.max, "%s: it hits you (%.1f)" % [el, P.max - hp])
		P.st.fire = 0.0
		hp = P.hp
		await t.step(60)
		t.check(P.hp >= hp - .01, "%s: and only once" % el)


## What a creature's trap leaves does what it looks like, to whoever treads on it once it has struck; out of it, nothing.
func _left() -> void:
	await _open()
	var P: Player = t.player()
	var at := P.position
	for el in ["fire", "frost", "plant", "lightning", "sand", "steam", "earth"]:
		for way in ["in", "out", "late"]:
			_clean()
			Traps.yours = {}
			P.position = at + Vector2(400, 0)
			await t.step(3)
			var r := {"team": "enemy", "x": at.x, "y": at.y, "t": .02, "arm": 1.15, "age": 0.0, "trap": false, "life": 0.0, "el": el, "dmg": 25.0, "r": 62.0, "mods": null}
			Run.TR.append(r)
			await t.step(4)
			P.hp = P.max
			P.iframes = 0
			P.stun = 0.0
			P.kx = 0.0
			P.ky = 0.0
			P.slide = Vector2.ZERO
			for k in P.st: P.st[k] = 0.0
			var w: Dictionary = Run.SPRUNG[0]
			if way == "late": await t.step(ceili(w.life * 60) + 2)
			P.position = at + (Vector2(w.R + 30, 0) if way == "out" else Vector2(-20, 0))
			var ice := 0
			var pace := 1.0
			var held := 0
			var weak := 1.0
			for i in 90:
				await t.step(1)
				P.hp = minf(P.hp, P.max)
				if Traps.yours.has("ice"): ice += 1
				pace = minf(pace, Traps.yours.get("pace", 1.0))
				weak = minf(weak, Traps.yours.get("weak", 1.0))
				if P.stun > 0 or P.st.plant > 0: held += 1
			var lost: float = P.max - P.hp
			if way != "in":
				t.check(lost < .01 and ice == 0 and held == 0 and pace == 1 and weak == 1, "%s, %s: nothing" % [el, way])
				continue
			print("      %s: lost %.1f, ice %d, held %d, pace %.2f, weak %.2f" % [el, lost, ice, held, pace, weak])
			match el:
				"fire": t.check(lost > 2 and lost < 7, "its embers burn")
				"frost": t.check(ice > 50 and lost < .01, "you slide on its ice")
				"plant", "lightning": t.check(held >= 25 and held <= 33, "%s holds you half a second, once" % el)
				"sand": t.check(pace == .5, "sand slows you")
				"steam": t.check(weak == .75, "in steam you hit less hard")
				"earth": t.check(lost < .01 and held == 0, "broken stone does nothing")
	# on that ice you go on the way you were going
	_clean()
	P.position = at
	Run.TR.append({"team": "enemy", "x": at.x, "y": at.y, "t": .02, "arm": 1.15, "age": 0.0, "trap": false, "life": 0.0, "el": "frost", "dmg": 0.0, "r": 200.0, "mods": null})
	await t.step(30)
	P.st.frost = 0.0
	P.slide = Vector2(180, 0)
	await t.step(12)
	t.check(P.slide.x > 100, "without moving a foot you go on (%.0f)" % P.slide.x)
	_clean()


func _one() -> void: await _film("one")
func _two() -> void: await _film("two")
func _red() -> void: await _film("red")


func _film(part: String) -> void:
	await _open()
	var best: Vector2 = t.player().position
	t.player().position = best + Vector2(0, 260)
	await t.step(20)
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * 1.45
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	var els: Array = HALF.get(part, ["fire", "frost", "earth", "steel", "water"])
	var at := []
	for i in 5: at.append(best + Vector2([-250.0, 0.0, 250.0, -125.0, 125.0][i], -105.0 if i < 3 else 100.0))
	var foes := []
	for j in 5:
		for k in 3:
			var e := _doll(at[j] - t.player().position + Vector2.from_angle(k * TAU / 3 + .4) * (34 if k else 14), "normal", ["pebble", "spiker", "brute"][k] if j % 2 == 0 else "pebble")
			e.stun = 0.0
			foes.append(e)
	await t.step(6)
	for j in 5:
		var r := _put(els[j], at[j], 5.0)
		if part == "red":
			r.team = "enemy"
			r.mods = null
			r.r = 62.0
	DirAccess.make_dir_recursive_absolute(LOOK)
	for i in 94:
		cam.global_position = best
		cam.reset_smoothing()
		for e in foes: if is_instance_valid(e): e.hp = 99999.0
		Run.TX.clear()
		await t.step(3)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/trap-%s%02d.jpg" % [LOOK, part, i], .92)
	t.check(Run.TR.is_empty() and Run.SPRUNG.is_empty(), "%s: all have sprung and gone" % part)


func _solo(el: String) -> void:
	await _open()
	var c: Vector2 = t.player().position
	t.player().position = c + Vector2(0, 300)
	await t.step(20)
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * (2.3 if not el in MagicData.LATE else 1.9)
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	for take in 3:
		# two inside, one by the edge and one just outside
		var foes := []
		var where := [["pebble", Vector2(10, 6)], ["spiker", Vector2(-42, 22)], ["pebble", Vector2(20, -46)], ["pebble", Vector2(98, 26)]]
		if el == "light": where = [["pebble", Vector2(150, 60)], ["spiker", Vector2(-40, 120)], ["pebble", Vector2(30, -125)], ["brute", Vector2(-170, -40)]]
		if el == "dark": where = [["pebble", Vector2(20, 26)], ["spiker", Vector2(-22, -14)], ["pebble", Vector2(140, 50)], ["brute", Vector2(-140, -50)]]
		for q: Array in where:
			foes.append(_doll(c + q[1] - t.player().position, "normal", q[0]))
		await t.step(6)
		_put(el, c, 5.0)
		Run.TR[-1].seed = 211 + take * 37 + MagicData.ELS.find(el) * 5
		DirAccess.make_dir_recursive_absolute(LOOK)
		for i in (140 if not el in MagicData.LATE else 230):
			# (on the ice they have to be going somewhere: that they slide is what there is to see)
			if el == "frost" and i == 26:
				for e in foes:
					e.sp = 75.0
					e.aggro = true
			cam.global_position = c
			cam.reset_smoothing()
			for e in foes: if is_instance_valid(e): e.hp = 99999.0
			Run.TX.clear()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/solo-%s%d-%03d.jpg" % [LOOK, el, take, i], .92)
		_clean()
		await t.step(4)
	t.check(Run.TR.is_empty(), "%s: filmed" % el)


func _many() -> void:
	await _open()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var c: Vector2 = t.player().position
	var mid := {}
	for part in ["empty", "waiting", "sprung"]:
		var all := []
		for i in 80:
			_clean()
			if part == "waiting":
				for j in 10:
					var r := _put(MagicData.ELS[j], c + Vector2.from_angle(j * .63) * 170)
					r.age = 1.0
			if part == "sprung":
				for j in 10:
					var r := _put(MagicData.ELS[j], c + Vector2.from_angle(j * .63) * 170)
					Run.TR.clear()
					Traps.spring(r)
					Run.SPRUNG[-1].t = fmod(i * .02, 1.0)
			var a := Time.get_ticks_usec()
			await t.get_tree().process_frame
			RenderingServer.force_sync()
			all.append((Time.get_ticks_usec() - a) / 1000.0)
		all.sort()
		mid[part] = all[40]
		print("      %s: middle %.1f ms, worst %.1f" % [part, all[40], all[-1]])
	t.check(mid.sprung < 16.6 and mid.waiting < 16.6, "ten at once: %.1f ms sprung, %.1f waiting, %.1f with none" % [mid.sprung, mid.waiting, mid.empty])


## The lantern: whom it calls, when it bursts and who is left blind.
func _lantern() -> void:
	await _open()
	var P: Player = t.player()
	var c: Vector2 = P.position
	P.position = c + Vector2(0, 330)
	await t.step(4)
	var off := c - P.position
	var near := _doll(off + Vector2(150, 0))
	var by := _doll(off + Vector2(0, -60))
	var far := _doll(off + Vector2(-260, 0))
	var elite := _doll(off + Vector2(-110, 50), "elite")
	var boss := _doll(off + Vector2(0, 120), "boss", "brute")
	var at := [far.position, boss.position]
	_put("light", c)
	for i in 72: await t.step(1)
	t.check(near.position.distance_to(c) > 145, "waiting, it calls nobody")
	var n := 0
	while not Run.SPRUNG.is_empty() and Run.SPRUNG[0].boom < 0 and n < 140:
		await t.step(1)
		n += 1
	t.check(n > 20 and n < 105, "it bursts after %.2f s" % (n / 60.0))
	t.check(near.position.distance_to(c) < 75, "the one three squares away has come (%d)" % near.position.distance_to(c))
	t.check(far.position.distance_to(at[0]) < 2 and boss.position.distance_to(at[1]) < 2, "one farther and a master have not")
	for e in [near, by]: t.check(absf(99999 - e.hp - 100) < 12, "100 (%d)" % (99999 - e.hp))
	t.check(far.hp == far.max and OrbWays.blinded(near) and OrbWays.blinded(by), "and they are blind")
	t.check(elite.hp < elite.max, "an elite comes too, slower (%d away)" % elite.position.distance_to(c))
	for i in 100: await t.step(1)
	t.check(not OrbWays.blinded(near), "a second and a half")
	_clean()
	await t.step(3)
	var still := _doll(off + Vector2(20, 120), "boss", "brute")
	_put("light", c + Vector2(20, 90))
	for i in 110: await t.step(1)
	t.check(still.hp < still.max and OrbWays.blinded(still), "a master inside is hurt and dazzled")
	for i in 32: await t.step(1)
	t.check(not OrbWays.blinded(still), "half a second")


## The pit: gone for a second, out through another's shadow, and both crash.
func _pit() -> void:
	await _open()
	var P: Player = t.player()
	var c: Vector2 = P.position
	P.position = c + Vector2(0, 330)
	await t.step(4)
	var off := c - P.position
	var a := _doll(off + Vector2(20, 0))
	var b := _doll(off + Vector2(-20, 20))
	var o := _doll(off + Vector2(150, 0))
	var u := _doll(off + Vector2(-150, 0))
	_put("dark", c)
	for i in 75: await t.step(1)
	t.check(a.sunk and b.sunk and a.hp == a.max, "they fall in")
	t.check(Run.enemies_near(c.x, c.y, 60).is_empty(), "and nothing reaches them there")
	for i in 30: await t.step(1)
	t.check(not a.visible, "gone")
	for i in 50: await t.step(1)
	t.check(not a.sunk and not b.sunk and a.visible and a.scale == Vector2.ONE and a.modulate == Color.WHITE, "out again, whole")
	var mine := [a, b].map(func(e): return minf(e.position.distance_to(o.position), e.position.distance_to(u.position)))
	t.check(mine.max() < 90 and (a.position.x - c.x) * (b.position.x - c.x) < 0, "each by another (%s)" % [mine])
	for e in [a, b]: t.check(absf(99999 - e.hp - 80 - 5000 / 1.0) < 400, "80 and a fair crash (%d)" % (99999 - e.hp))
	for e in [o, u]: t.check(absf(99999 - e.hp - 5000) < 300, "and the other, the crash (%d)" % (99999 - e.hp))
	_clean()
	await t.step(3)
	var alone := _doll(off + Vector2(30, 10))
	var from := alone.position
	_put("dark", c)
	for i in 155: await t.step(1)
	t.check(not alone.sunk and alone.position.distance_to(from) < 30, "alone, it comes out where it fell")
	t.check(Umbra.risen(alone), "with its shadow up")
	_clean()
	await t.step(3)
	var boss := _doll(off + Vector2(0, 0), "boss", "brute")
	_put("dark", c)
	for i in 75: await t.step(1)
	t.check(not boss.sunk and Umbra.risen(boss) and boss.hp < boss.max, "a master doesn't fall: its shadow rises")
	_clean()
	await t.step(3)
	var dies := _doll(off + Vector2(10, 0))
	dies.hp = 20
	_put("dark", c)
	for i in 160: await t.step(1)
	t.check(not is_instance_valid(dies) or dies.hp <= 0, "one that dies of it, dies")

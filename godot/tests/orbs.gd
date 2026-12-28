extends RefCounted
## The orbs in the air and where they burst (v0.160, OrbFX): node tools/godot/test.mjs orbs <data | one | two | crit | many>
## one, two: five elements each, thrown for real at creatures that stand still; frames go to test/look/. crit: the same with their critical tiers.
const PARTS := {"one": ["fire", "water", "earth", "wind", "lightning"], "two": ["steel", "plant", "frost", "sand", "steam"]}
const OUT := "C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look"
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in ["data", "one", "two", "crit", "many"])
	for part in only if only else ["data", "one", "two", "crit", "many"]:
		match part:
			"data": _data()
			"many": await _many()
			"crit":
				await _shoot("one", 3)
				await _shoot("two", 2)
			_: await _shoot(part, 0)


func _data() -> void:
	for el in MagicData.ELS:
		t.check(OrbFX.ELS.has(el) and OrbFX.TONES.has(el) and OrbFX.LASTS.has(el), "%s has its tones and its burst" % el)
		t.check(OrbFX.FLIES.has(el) or el == "lightning" or Effects.flying(el) != null, "%s is seen in the air" % el)


func _shoot(part: String, tier: int) -> void:
	await t.from_save("mid", "quarry", Vector2(100, 128) * 48)
	var z: Zone = t.main.world.zone
	var from := Vector2(100, 128) * 48
	var best := Vector2.ZERO
	for y in range(20, 160, 4):
		for x in range(20, 165, 4):
			var p := Vector2(x, y) * 48
			if best != Vector2.ZERO and p.distance_to(from) > best.distance_to(from): continue
			var ok := true
			for i in 12: for d: float in [0.0, 100.0, 200.0, 300.0]: if z.bad_step(p + Vector2.from_angle(i * PI / 6) * d, 24, 0, false): ok = false
			if ok: best = p
	t.player().position = best + Vector2(0, 230)
	Run.E.map(func(e): e.hp = 0)
	await t.step(30)
	t.main.hud.hide()
	Run.quiet = true
	Run.banner.t = 0.0
	Run.fade = 0.0
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * 1.6
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	var at := []
	for i in 5: at.append(best + Vector2([-195.0, 0.0, 195.0, -100.0, 100.0][i], -85.0 if i < 3 else 85.0))
	var foes := []
	for c in at:
		var e := Enemy.make("pebble", c + Vector2(42, 0), 3, "normal")
		t.main.world.add_creature(e)
		e.max = 9999.0
		foes.append(e)
	DirAccess.make_dir_recursive_absolute(OUT)
	var name := part + ("" if tier == 0 else "c")
	for i in 48:
		cam.global_position = best
		cam.reset_smoothing()
		for e in foes:
			if not is_instance_valid(e): continue
			e.hp = 9999.0
			e.cd = 9.0
			e.stun = 9.0 if i == 0 else e.stun
		if i == 2:
			for j in 5:
				var el: String = PARTS[part][j]
				var sig: Dictionary = MagicData.ORB_SIG[el]
				var m: Dictionary = Rules.mods_for(el, "orb").duplicate()
				if tier > 0: m.tier = tier
				Run.PR.append(Spells.proj({"x": at[j].x - 92, "y": at[j].y, "vx": 244.0, "life": 1.2, "el": el, "dmg": 1.0, "r": sig.r, "mods": m, "sr": sig.splash, "spct": sig.splashPct, "cone": sig.get("cone", 0.0),
					"knock": sig.get("knock", 0.0) * .5, "zone": sig.get("zone"), "pierce": sig.get("pierce", 0), "chain": sig.get("chain", 0.0)}))
		Run.TX.clear()
		await t.step(2)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/%s%02d.jpg" % [OUT, name, i], .92)
		if i == 8: t.check(Run.PR.size() == 5, "%s: five in the air" % name)
	t.check(Run.PR.is_empty() or part == "two", "%s: all have landed" % name)


## How long a frame takes with a fight's worth of them: forty in the air, thirty bursting, a dozen clouds.
func _many() -> void:
	await t.from_save("mid", "quarry", Vector2(100, 128) * 48)
	Run.E.map(func(e): e.hp = 0)
	await t.step(60)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var c: Vector2 = t.player().position
	var ms := {}
	for part in ["empty", "air", "bursts", "clouds", "full"]:
		var all := []
		OrbFX.spent = 0
		for i in 80:
			Run.PR.clear()
			Run.FX.clear()
			Run.ZN.clear()
			if part in ["air", "full"]:
				for j in 40: Run.PR.append(Spells.proj({"x": c.x + (j % 10) * 44 - 220, "y": c.y + (j / 10) * 60 - 170, "vx": 1.0, "life": 9.0, "el": MagicData.ELS[j % 10], "r": 7.0, "mods": {"area": 0.0}, "team": "player"}))
			if part in ["bursts", "full"]:
				for j in 30:
					OrbFX.burst(MagicData.ELS[j % 10], c + Vector2.from_angle(j * .7) * 160, j, 1.0, 70.0 if j % 10 < 3 else 0.0)
					Run.FX[-1].t *= 1 - fmod(i * .02 + j * .1, .9)
			if part in ["clouds", "full"]:
				for j in 12: Run.ZN.append({"kind": "dust" if j % 2 else "puff", "x": c.x + j * 40 - 240, "y": c.y + 90, "r": 55.0, "t": .5, "life": 9.0, "cd": 9.0, "el": "sand", "dmg": 0.0, "mods": Spells.ZERO})
			var a := Time.get_ticks_usec()
			await t.get_tree().process_frame
			RenderingServer.force_sync()
			all.append((Time.get_ticks_usec() - a) / 1000.0)
		all.sort()
		ms[part == "full"] = all[all.size() / 2]
		print("      %s: middle %.1f ms, worst %.1f; of it, drawing in script %.1f" % [part, all[all.size() / 2], all[-1], OrbFX.spent / 80000.0])
	await t.shot("orbs-many")
	# (what they cost, whatever else the computer is at)
	t.check(ms[true] - ms[false] < 12, "a fight's worth of them: %.1f ms a frame, %.1f without" % [ms[true], ms[false]])

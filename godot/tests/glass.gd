extends RefCounted
## Ilvo's glassworks (v0.102, docs/capital-soplador.md): its gate and its two floors, and the glass of a lantern, kept at its
## point with a real stream, then carried up to the window.

var t
const T := 48.0
const PARTS := ["gate", "warm", "elements", "wrong", "carry", "nit", "sights"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(glass := {}, zone := "glass", at := Vector2(10, 13.4), nit := "free", save := "late") -> void:
	t.main.world.test_input = {}
	Grip.held = {}
	var q := {"q1": {"state": "done", "n": 12}}
	if not glass.is_empty(): q.glass = {"state": "ready" if glass.state == "ready" else "done" if glass.state == "done" else "active", "n": 0}
	await t.from_save(save, zone, at * T, {"glass": glass, "quests": q, "lamps": {"state": "done", "out": true, "nit": nit, "told": true, "trails": {}, "drunk": [], "slept": -1e9}, "notes": []})
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for i in 4: Save.d.slots[i] = {"el": ["fire", "water", "frost", "earth"][i], "form": "channel" if i < 3 else "orb"}


func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)


## A photo takes a moment, and what you press meanwhile is lost.
func _shot(file: String) -> void:
	t.main.world.test_input = {}
	await t.shot(file)
	await t.step(6)


func _spot(i: int) -> Vector2:
	var sh := Glassworks.shape()
	return Vector2(GlassData.START * T + Glassworks.middle(i) * sh[0], Glassworks.row())


## A hand that looks and answers: the part that is worst gets the stream until it is a little past its point.
func _tend(slot: int, frames: int, until: Callable) -> int:
	var on := -1
	var held := 0
	var s := [false, false, false, false]
	for f in frames:
		if until.call(): break
		var temps: Array = Glassworks.w.temps
		if on >= temps.size(): on = -1
		if on >= 0 and temps[on] > .12: on = -1
		if on < 0:
			var worst := .14
			for i in temps.size():
				if -temps[i] > worst:
					worst = -temps[i]
					on = i
			if not Glassworks.w.begun: on = 0
		s[slot] = on >= 0
		held += 1 if on >= 0 else 0
		t.main.world.test_input = {"slots": s, "aim": _spot(maxi(on, 0))}
		await t.step(1)
	t.main.world.test_input = {}
	return held


func _walk(pts: Array) -> bool:
	for q in pts:
		var to := Vector2(q[0], q[1]) * T
		var z: String = Run.zone.def.id
		for i in 500:
			if t.player().position.distance_to(to) < 14 or Run.zone.def.id != z: break
			t.main.world.test_input = {"move": (to - t.player().position).normalized()}
			await t.step(1)
		t.main.world.test_input = {}
		if Run.zone.def.id != z: return true
		if t.player().position.distance_to(to) >= 14:
			print("   stopped at ", t.player().position / T, " on the way to ", q)
			return false
	return true


func _gate() -> void:
	await t.from_save("rocks", "workshops", Vector2(49.4, 47.1) * T, {"lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": []}})
	await t.step(20)
	t.check(Portals._asked.size() > 0, "near the yard its map begins to load")
	t.check(await _walk([[52.0, 44.9]]), "you walk up to the gate from the street")
	await t.step(5)
	t.check(Run.talk_to.begins_with("enter:"), "and the button takes you in (%s)" % Run.talk_to)
	Run.banner.t = 0.0
	await t.shot("glass-gate.png")
	var a := Time.get_ticks_usec()
	Portals.enter(t.main.world, int(Run.talk_to.substr(6)))
	print("    in: %.0f ms" % ((Time.get_ticks_usec() - a) / 1000.0))
	await t.step(5)
	t.check(Run.zone.def.id == "glass" and not Run.zone.bad_step(t.player().position, 12), "in, on open ground (%s)" % (t.player().position / T))
	for n in Run.zone.def.npcs:
		t.check(not Run.zone.bad_step(Vector2(n.x, n.y), 10), "%s has room to stand" % n.name)
		t.check(ResourceLoader.exists("res://assets/people/%s.png" % n.sprite) and ResourceLoader.exists("res://assets/people/portraits/%s.png" % n.portrait), "%s has a face" % n.name)
	t.check(await _walk([[19, 7], [15.8, 7], [12.6, 7.6], [12.4, 13.4], [8, 13.6], [4.2, 12.4], [8, 13.6], [15.6, 14], [19, 14], [21.5, 17.2], [23.6, 17.2], [23.6, 12]]), "round the shop, and up the stairs")
	t.check(Run.zone.def.id == "glassup", "to the upper floor (%s)" % Run.zone.def.id)
	await t.step(4)
	t.check(await _walk([[21, 12.4], [19, 14], [15.6, 14], [15.6, 12.8], [10, 12.8], [10, 6]]), "over to the window")
	t.check(await _walk([[10, 9], [10, 12.8], [15.6, 12.8], [15.6, 14], [19, 14], [21, 12.2], [23.6, 11.9], [23.6, 15]]) and Run.zone.def.id == "glass", "and down again")
	await t.step(4)
	t.check(await _walk([[21.5, 17.2], [19, 14], [15.6, 14], [15.8, 7], [19, 7], [23, 7], [26, 7]]) and Run.zone.def.id == "workshops", "and out to the street")
	await t.step(3)
	t.check(not Run.zone.bad_step(t.player().position, 12), "on open ground, too")


func _warm() -> void:
	await _in({}, "glass", Vector2(10, 13.4), "free", "mid")
	Save.d.xp.channel = Rules.xp_for_level("channel", 3) + 1
	Save.d.seen.append("channel")
	Rules.invalidate()
	var lv := Rules.level_of("channel")
	t.main.dialog.open("glassblower")
	await t.step(20)
	await t.shot("glass-ask.png")
	await _choose(0)
	t.check(Glassworks.state() == "on" and Save.d.quests.glass.state == "active", "Ilvo gives you the glass to keep")
	await t.step(90)
	t.check(Glassworks.w.temps[0] == 0.0, "nothing happens until you begin")
	var frames := 0
	for r in 3:
		var t0 := Run.time
		var held := await _tend(0, 3600, func(): return Save.d.glass.round > r or (Glassworks.w.g > .55 and _once(r)))
		await _shot("glass-warm-%d.png" % r)
		held += await _tend(0, 3600, func(): return Save.d.glass.round > r)
		frames += held
		print("    time %d: %.0f s, streaming %.0f%% of it, mana %.0f of %.0f" % [r + 1, Run.time - t0, held / 60.0 / (Run.time - t0) * 100, Run.P.mana, Run.P.max_mana])
		t.check(Save.d.glass.round == r + 1, "time %d is blown" % (r + 1))
	t.check(Save.d.glass.state == "touch" and Save.d.glass.spoiled == 0, "all of it (%s)" % str(Save.d.glass))
	await t.step(40)
	t.check(Glassworks.w.temps.all(func(x): return x == 0.0), "it waits at its point for your touch")
	# any element now: water, that did nothing for it before but cool it
	Save.d.slots[1] = {"el": "water", "form": "channel"}
	Save.d.xp.water = maxf(Save.d.xp.water, Rules.xp_for_level("water", 3))
	Rules.invalidate()
	t.main.world.test_input = {"slots": [false, true, false, false], "aim": _spot(1)}
	await t.step(42)
	await t.shot("glass-touch.png")
	t.main.world.test_input = {"slots": [false, true, false, false], "aim": _spot(1)}
	await t.step(60)
	t.main.world.test_input = {}
	t.check(Save.d.glass.state == "lift" and Save.d.glass.el == "water", "and it keeps your element")
	await t.step(80)
	await t.shot("glass-tray.png")
	Save.d.glass.state = "ready"
	Save.d.quests.glass.state = "ready"
	t.main.dialog.open("glassblower")
	await t.step(5)
	await _choose(0)
	t.check(Save.d.quests.glass.state == "done" and Rules.level_of("channel") == lv + 1, "Ilvo teaches you a level of the channel (%d to %d)" % [lv, Rules.level_of("channel")])


var _seen := {}
func _once(r: int) -> bool:
	if _seen.has(r): return false
	_seen[r] = true
	return true


## Each element does to glass what it would, and what has no business with it does nothing.
func _elements() -> void:
	await _in({"state": "on", "round": 1, "el": "", "spoiled": 0, "broken": 0})
	Save.d.slots[2] = {"el": "plant", "form": "channel"}
	t.main.world.test_input = {"slots": [false, true, false, false], "aim": _spot(1)}
	await t.step(40)
	t.check(not Glassworks.w.begun, "water begins nothing")
	await _tend(0, 200, func(): return Glassworks.w.begun)
	# too much of it on purpose; then water calms it
	for i in 200:
		Run.P.mana = Run.P.max_mana
		t.main.world.test_input = {"slots": [true, false, false, false], "aim": _spot(1)}
		await t.step(1)
		if Glassworks.w.temps[1] > .7: break
	var hot: float = Glassworks.w.temps[1]
	Run.P.mana = Run.P.max_mana
	t.main.world.test_input = {"slots": [false, true, false, false], "aim": _spot(1)}
	await t.step(20)
	await _shot("glass-calm.png")
	t.check(Glassworks.w.temps[1] < hot - .25, "too hot, water calms it (%.2f to %.2f)" % [hot, Glassworks.w.temps[1]])
	# plant: the glass goes on cooling as if nothing touched it
	await t.step(16)
	var was: Array = Glassworks.w.temps.duplicate()
	var t0 := Run.time
	for i in 45:
		Run.P.mana = Run.P.max_mana
		t.main.world.test_input = {"slots": [false, false, true, false], "aim": _spot(1)}
		await t.step(1)
	var want: float = was[1] - GlassData.ROUNDS[1].drift[1] * (Run.time - t0)
	t.check(absf(Glassworks.w.temps[1] - want) < .03, "plant does nothing to it (%.2f, by itself %.2f)" % [Glassworks.w.temps[1], want])
	await t.shot("glass-plant.png")
	t.main.world.test_input = {}


func _wrong() -> void:
	await _in({"state": "on", "round": 0, "el": "", "spoiled": 0, "broken": 0})
	Run.P.mana = Run.P.max_mana
	t.main.world.test_input = {"slots": [false, false, false, true], "aim": _spot(0)}
	await t.step(2)
	t.main.world.test_input = {}
	await t.step(50)
	t.check(not Glassworks.w.begun and Run.people.glassblower.get("say", "") != "", "an orb is no breath, and he says so")
	await _tend(0, 200, func(): return Glassworks.w.begun)
	var cold := false
	for i in 400:
		await t.step(1)
		if not cold and Glassworks.w.temps[0] < -.8:
			cold = true
			await _shot("glass-cold.png")
		if Save.d.glass.spoiled == 1: break
	t.check(Save.d.glass.spoiled == 1, "left alone, it cracks")
	await _shot("glass-crack.png")
	await t.step(100)
	t.check(Glassworks.w.fail < 0 and not Glassworks.w.begun and Save.d.glass.round == 0, "and there is a new gather on the pipe")
	var hot := false
	for i in 500:
		Run.P.mana = Run.P.max_mana
		t.main.world.test_input = {"slots": [true, false, false, false], "aim": _spot(0)}
		await t.step(1)
		if not hot and Glassworks.w.temps[0] > .72:
			hot = true
			await _shot("glass-hot.png")
		if Save.d.glass.spoiled == 2: break
	t.main.world.test_input = {}
	t.check(Save.d.glass.spoiled == 2, "too much of it, and it runs")


func _carry() -> void:
	await _in({"state": "lift", "round": 3, "el": "frost", "spoiled": 0, "broken": 0}, "glass", Vector2(13.6, 13.0))
	await t.step(5)
	t.check(Run.talk_to == "grip", "the button takes one from the tray (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(4)
	t.check(Grip.carrying() and Save.d.glass.state == "carry", "in your hands")
	await t.shot("glass-carry.png")
	await t.tap("interact")
	t.check(Grip.carrying(), "it isn't put down just anywhere")
	Sound.played.erase("bell")
	t.main.world.test_input = {"move": Vector2.RIGHT, "run": true}
	await t.step(40)
	t.check(int(Sound.played.get("bell", 0)) > 0 and Grip.carrying(), "running, it tinkles")
	t.main.world.test_input = {"move": Vector2.RIGHT, "dash": true}
	await t.step(3)
	t.main.world.test_input = {}
	await t.step(20)
	t.check(not Grip.busy() and Save.d.glass.state == "lift" and Save.d.glass.broken == 1, "a dash, and it falls")
	await t.shot("glass-broken.png")
	t.teleport(Vector2(13.6, 13.0) * T)
	await t.step(5)
	await t.tap("interact")
	await t.step(4)
	t.check(Save.d.glass.state == "carry", "there is another")
	t.check(await _walk([[15.6, 14], [19, 14], [21.5, 17.2], [23.6, 17.2], [23.6, 12]]) and Run.zone.def.id == "glassup", "up the stairs")
	await t.step(3)
	t.check(Grip.carrying(), "with it in your hands")
	t.check(await _walk([[21, 12.4], [19, 14], [15.6, 14], [15.6, 12.8], [10, 12.8], [10, 5.4]]), "to the window")
	await t.shot("glass-window-before.png")
	await t.tap("interact")
	await t.step(6)
	t.check(not Grip.busy() and Save.d.glass.state == "ready" and Save.d.quests.glass.state == "ready", "and there it stays")
	t.teleport(Vector2(12.4, 7) * T)
	await t.step(110)
	await t.shot("glass-window.png")
	# it doesn't leave the house in your hands
	await _in({"state": "carry", "round": 3, "el": "frost", "spoiled": 0, "broken": 0})
	t.check(Grip.carrying(), "you load the game with it in your hands")
	t.main.world.enter_zone("workshops", Vector2(51.78, 45.12) * T)
	await t.step(3)
	t.check(not Grip.busy() and Save.d.glass.state == "lift", "out in the street, you left it on the tray")


func _nit() -> void:
	for nit in ["free", "held", "accused"]:
		await _in({"state": "on", "round": 0, "el": "", "spoiled": 0, "broken": 0}, "glass", Vector2(10, 13.4), nit)
		t.check(ZoneMarks.gone("urchin") == (nit != "free") and ZoneMarks.gone("glass_girl") == (nit == "free"), "Nit %s: %s turns the pipe" % [nit, Glassworks.turner()])
		t.main.world.enter_zone("foundry", Vector2(13.5, 19) * T)
		await t.step(4)
		t.check(ZoneMarks.gone("urchin") == (nit != "accused"), "and %s the foundry" % ("sweeps" if nit == "accused" else "is not in"))
	t.main.dialog.open("urchin")
	await t.step(3)
	t.check(People.noted("urchin", "nit:sweeps"), "which goes on his page")
	t.main.dialog.hide()
	await _in({}, "glass", Vector2(10, 13.4), "free", "new")
	var only := func() -> int: return t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion()).size()
	t.main.dialog.open("glassblower")
	await t.step(3)
	t.check(only.call() == 1, "without the channel, he only tells you who teaches it")
	t.main.dialog.hide()
	for el in GlassData.HEAT: Save.d.xp[el] = 0.0
	Save.d.xp.earth = Rules.xp_for_level("earth", 3)
	Save.d.xp.channel = Rules.xp_for_level("channel", 3)
	Save.d.seen.append("channel")
	Rules.invalidate()
	t.main.dialog.open("glassblower")
	await t.step(3)
	t.check(Rules.unlocked("channel") and only.call() == 1, "and with no heat of any kind, which elements would do")
	Save.d.xp.fire = Rules.xp_for_level("fire", 3)
	Rules.invalidate()
	t.main.dialog.hide()
	t.main.dialog.open("glassblower")
	await t.step(3)
	t.check(only.call() == 3, "with fire, the glass is yours")
	t.main.dialog.hide()


func _sights() -> void:
	await _in({"state": "on", "round": 2, "el": "fire", "spoiled": 0, "broken": 0})
	await _tend(0, 200, func(): return Glassworks.w.begun)
	Glassworks.w.g = .7
	Glassworks.w.temps = [-.72, 0.0, .74]
	await t.step(20)
	await t.shot("glass-parts.png")
	await _in()
	var cam: Camera2D = t.main.world.camera
	var z := cam.zoom
	cam.zoom = z * .7
	t.teleport(Vector2(14, 12.8) * T)
	await t.step(40)
	await t.shot("glass-whole.png")
	await _in({"state": "done", "round": 3, "el": "water", "spoiled": 0, "broken": 0}, "glassup", Vector2(13, 12))
	cam.zoom = z * .7
	await t.step(40)
	await t.shot("glass-upstairs.png")
	cam.zoom = z
	for el in MagicData.ELEMENTS:
		Save.d.glass.el = el
		t.teleport(Vector2(12.2, 5.4) * T)
		await t.step(12)
		await t.shot("glass-el-%s.png" % el)

extends RefCounted
## Ottar's foundry (v0.100, docs/capital-edificios.md): its gate and how fast it opens, and the commission of the bell, played with real orbs.

var t
const T := 48.0
const PARTS := ["gate", "play", "wrong", "sights", "toll"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(bell := {}, at := Vector2(13.5, 19)) -> void:
	t.main.world.test_input = {}
	var q := {"q1": {"state": "done", "n": 12}}
	if not bell.is_empty(): q.bell = {"state": "active" if bell.state != "ready" else "ready", "n": 0}
	await t.from_save("late", "foundry", at * T, {"bell": bell, "quests": q, "lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": []}, "notes": []})
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for i in 4: Save.d.slots[i] = {"el": ["fire", "water", "frost", "earth"][i], "form": "orb" if i < 3 else "lance"}


func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)


## A throw at the middle of the pit from where you stand.
func _throw(slot := 0, wait := 45) -> void:
	Run.P.mana = Run.P.max_mana
	Run.cds[slot] = 0.0
	var s := [false, false, false, false]
	s[slot] = true
	t.main.world.test_input = {"slots": s, "aim": Foundry.pit()}
	await t.step(1)
	t.main.world.test_input = {"aim": Foundry.pit()}
	await t.step(wait)


## (a picture takes a moment, and what you press meanwhile is lost)
func _shot(file: String) -> void:
	await t.shot(file)
	await t.step(12)


func _gate() -> void:
	await t.from_save("rocks", "workshops", Vector2(25.11, 61.27) * T, {"lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": []}})
	await t.step(30)
	t.check(not Portals._asked.is_empty(), "near the gate its map begins to load")
	t.check(Run.talk_to == "", "but it isn't offered yet")
	t.teleport(Vector2(26.76, 59.98) * T)
	await t.step(20)
	t.check(Run.talk_to.begins_with("enter:"), "at the gate the button takes you in (%s)" % Run.talk_to)
	await t.shot("foundry-gate.png")
	var a := Time.get_ticks_usec()
	Portals.enter(t.main.world, int(Run.talk_to.substr(6)))
	var ms := (Time.get_ticks_usec() - a) / 1000.0
	print("    in: %.0f ms" % ms)
	t.check(Run.zone.def.id == "foundry" and ms < 60, "in, without a wait")
	await t.step(10)
	t.check(not Run.zone.bad_step(t.player().position, 12), "on open ground")
	for n in Run.zone.def.npcs:
		t.check(not Run.zone.bad_step(Vector2(n.x, n.y), 10), "%s has room to stand" % n.id)
		t.check(ResourceLoader.exists("res://assets/people/%s.png" % n.sprite) and ResourceLoader.exists("res://assets/people/portraits/%s.png" % n.portrait), "%s has a face" % n.id)
	# round the pit, and to both rooms
	for q in [[13.5, 17.5], [10, 16], [9.6, 12.2], [11, 9], [16, 9], [17, 12.2], [16.4, 16.6], [15.6, 19.4], [20.6, 19.4], [22.8, 18.6], [23.2, 16.4], [25.4, 15.4], [23.4, 15.8], [21.4, 13.4], [21.2, 9.4], [23, 9], [26, 9]]:
		t.check(await _walk_to(Vector2(q[0], q[1]) * T), "you can walk to %s" % [q])
	t.teleport(Vector2(13.5, 19.6) * T)
	a = Time.get_ticks_usec()
	t.main.world.test_input = {"move": Vector2.DOWN}
	for i in 60:
		if Run.zone.def.id != "foundry": break
		a = Time.get_ticks_usec()
		await t.step(1)
	t.main.world.test_input = {}
	print("    out: %.0f ms" % ((Time.get_ticks_usec() - a) / 1000.0))
	t.check(Run.zone.def.id == "workshops" and not Run.zone.bad_step(t.player().position, 12), "and out by the gate, onto the street")


func _walk_to(to: Vector2) -> bool:
	for i in 500:
		if t.player().position.distance_to(to) < 16: break
		t.main.world.test_input = {"move": (to - t.player().position).normalized()}
		await t.step(1)
	t.main.world.test_input = {}
	if t.player().position.distance_to(to) >= 16: print("   stopped at ", t.player().position / T)
	return t.player().position.distance_to(to) < 16


func _play() -> void:
	await _in()
	t.main.dialog.open("founder")
	await t.step(20)
	await t.shot("foundry-ask.png")
	await _choose(0)
	t.check(Foundry.state() == "on" and Save.d.quests.bell.state == "active", "Ottar gives you the bell to free")
	# the first round, still: a crack on each side
	for k in 4:
		t.teleport(Foundry.pit() + Vector2.from_angle(PI / 2 + k * PI / 2) * 4.2 * T)
		await _throw()
		if k == 0: await _shot("foundry-first.png")
	t.check(Save.d.bell.off.size() == 4 and Save.d.bell.nicks == 0, "the four cracks of the table at rest (%s)" % str(Save.d.bell.off))
	# then turning: wait for one to come round. The throw takes a moment, so aim ahead
	var throws := 0
	for i in 24:
		if Foundry.state() != "on": break
		t.teleport(Foundry.pit() + Vector2.from_angle(Foundry.angle_of(Foundry.weak()[0]) + Foundry.w.spin * .32) * 4.2 * T)
		await _throw(0, 40)
		throws += 1
		if Save.d.bell.off.size() in [7, 10]: await _shot("foundry-turning.png" if Save.d.bell.off.size() == 7 else "foundry-last.png")
	print("    %d throws for 8 pieces, %d nicks" % [throws, Save.d.bell.nicks])
	t.check(Foundry.state() == "sing", "all the clay is down (%s)" % str(Save.d.bell.off))
	await t.step(130)
	await t.shot("foundry-free.png")
	t.main.dialog.open("founder")
	await _choose(0)
	await _throw(2, 70)
	t.check(Foundry.state() == "ready" and Save.d.bell.el == "frost", "the bell sings with what strikes it")
	await t.shot("foundry-sings.png")
	await t.step(260)
	var xp: float = Save.d.xp.orb
	var lv: int = Rules.level_of("orb")
	t.main.dialog.open("founder")
	await t.step(5)
	await t.shot("foundry-thanks.png")
	await _choose(0)
	t.check(Save.d.quests.bell.state == "done" and Rules.level_of("orb") == lv + 1 and Save.d.xp.orb > xp, "and Ottar teaches you a level of the orb (%d to %d)" % [lv, Rules.level_of("orb")])
	t.main.world.enter_zone("foundry", Vector2(13.5, 19) * T)
	await t.step(20)
	t.check(not Foundry.w.has("aim"), "the pit is empty when you come back")
	await t.shot("foundry-after.png")


func _wrong() -> void:
	await _in()
	await _throw()
	t.check(Save.d.bell.off.is_empty() and Foundry.state() == "", "before you talk to him nothing falls")
	await _in({"state": "on", "off": [], "nicks": 0, "spoiled": 0, "el": ""})
	t.teleport(Foundry.pit() + Vector2(0, 4.2 * T))
	await _throw(3)
	t.check(Save.d.bell.off.is_empty() and Save.d.bell.nicks == 0, "a lance does nothing to the clay")
	t.teleport(Foundry.pit() + Vector2.from_angle(PI / 2 + PI / 6) * 4.2 * T)
	await _throw()
	t.check(Save.d.bell.off.is_empty() and Save.d.bell.nicks == 0, "sound clay holds")
	t.teleport(Foundry.pit() + Vector2(0, 4.2 * T))
	await _throw()
	t.check(Save.d.bell.off.size() == 1, "a crack gives way")
	for k in 3:
		await _throw()
		if k == 1:
			t.check(Save.d.bell.nicks == 2, "bare bronze takes a nick")
			await _shot("foundry-nick.png")
	t.check(Save.d.bell.off.is_empty() and Save.d.bell.nicks == 0 and Save.d.bell.spoiled == 1, "three, and it is cast again")
	# left half done, it waits as you left it
	await _throw()
	t.main.world.enter_zone("workshops", Vector2(26.76, 59.98) * T)
	await t.step(5)
	t.main.world.enter_zone("foundry", Vector2(13.5, 19) * T)
	await t.step(5)
	t.check(Save.d.bell.off.size() == 1 and Foundry.w.has("aim"), "and it waits for you as you left it")


func _sights() -> void:
	await _in()
	var cam: Camera2D = t.main.world.camera
	var z := cam.zoom
	cam.zoom = z * .62
	t.teleport(Vector2(16.5, 17.6) * T)
	await t.step(40)
	await t.shot("foundry-whole.png")
	cam.zoom = z
	for q in [["shop", 27, 8.6], ["bells", 27, 15], ["furnace", 11, 9.4]]:
		t.teleport(Vector2(q[1], q[2]) * T)
		await t.step(40)
		await t.shot("foundry-%s.png" % q[0])


func _toll() -> void:
	await _in({"state": "done", "off": [], "nicks": 0, "spoiled": 0, "el": "fire"})
	Save.d.quests.bell.state = "done"
	for z in ["capgate", "workshops"]:
		t.main.world.enter_zone(z, Vector2(75, 48) * T if z == "capgate" else Vector2(25.9, 60.6) * T)
		await t.step(10)
		Run.banner.t = 0.0
		var b = Run.zone.get_node_or_null("Belfry")
		t.check(b != null, "your bell is heard in %s" % z)
		if b == null: continue
		Sound.played.erase("bell")
		b.next = 0.0
		await t.step(150)
		t.check(int(Sound.played.get("bell", 0)) >= 2, "it tolls")
		if z == "capgate":
			print("    belfry at ", b.at / T)
			await t.shot("foundry-toll.png")

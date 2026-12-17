extends RefCounted
## Magic in the Godot version, seen: spells cast at a group of creatures through the real frame loop, with
## screenshots, the spell bar, the test panel, and the controller aim assist.

var t


func run(runner) -> void:
	t = runner
	await t.new_game("quarry", Vector2(3840, 1700))  # (away from the rockslide on the road)
	var world: GameWorld = t.main.world
	var P: Player = world.player
	var panel: DebugPanel = t.main.debug
	panel.open()
	await t.step(2)
	_setup(panel, [["fire", "ball", ""], ["earth", "lance", ""], ["water", "nova", ""], ["lightning", "chain", "frost"]], 12, "first")
	await t.shot("v050-panel.png")
	panel._apply()
	panel.close()
	var aim := P.position + Vector2(220, 0)
	P.aim = aim
	panel._clear()  # the zone's own packs out of the way
	panel._fight.button_pressed = false
	panel._spawn("normal")
	panel._spawn("elite")
	await t.step(2)
	var foes := Run.E.filter(func(e): return e.trouble == "")  # (the quarry's rockslide has its stand-in too)
	t.check(foes.size() == 8, "the panel set out 8 creatures: %d" % foes.size())
	var hp0: float = Run.E.reduce(func(a, e): return a + e.hp, 0.0)
	world.test_input = {"slots": [false, true, false, false], "aim": aim}
	await t.step(1)
	world.test_input = {"slots": [true, false, false, true], "aim": aim}
	await t.step(1)
	world.test_input = {"slots": [false, false, false, false], "aim": aim}
	await t.step(9)
	await t.shot("v050-ball-lance-chain.png")
	var hp1: float = Run.E.reduce(func(a, e): return a + e.hp, 0.0)
	t.check(hp1 < hp0, "the spells hurt the creatures: %.0f damage" % (hp0 - hp1))
	t.check(Run.cds[0] > 0 and Run.cds[1] > 0, "the slots are cooling down")
	world.test_input = {"slots": [false, false, true, false], "aim": aim}
	await t.step(1)
	world.test_input = {"slots": [false, false, false, false], "aim": aim}
	await t.step(8)
	await t.shot("v050-nova.png")

	# held forms and ground zones: fire channel, plant trap, steam lance, aura of frost
	_setup(panel, [["fire", "channel", ""], ["plant", "trap", ""], ["steam", "lance", ""], ["frost", "aura", ""]], 12, "first")
	panel._apply()
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	world.test_input = {"slots": [false, true, true, false], "aim": aim}
	await t.step(1)
	world.test_input = {"slots": [true, false, false, true], "aim": aim}
	await t.step(50)
	await t.shot("v050-held.png")
	t.check(Run.chan[0].on and Run.chan[3].on, "channel and aura are held")
	world.test_input = {"slots": [false, false, false, false], "aim": aim}
	await t.step(2)
	t.check(not Run.chan[0].on and Run.aura.r == 0, "letting go releases them")

	# the controller's aim assist: a stick pointed 6 degrees off a creature aims at it; 15 degrees off does not
	# (one creature alone, so the cone has a single answer)
	panel._clear()
	var e: Enemy = world.add_creature(Enemy.make("pebble", P.position + Vector2(200, 60), 3))
	await t.step(2)
	t.use_device(Controls.Device.PAD)
	var dir: Vector2 = (e.position - P.position).normalized()
	var near := Controls.spell_aim(P.position, P.position + dir.rotated(deg_to_rad(6)) * 260, "ball")
	t.check(near.distance_to(e.position) < 1, "aim assist takes a stick 6° off onto the creature")
	var far := Controls.spell_aim(P.position, P.position + dir.rotated(deg_to_rad(25)) * 260, "ball")
	t.check(far.distance_to(e.position) > 30, "but not one 25° off")
	Save.settings.aimAssist = false
	near = Controls.spell_aim(P.position, P.position + dir.rotated(deg_to_rad(6)) * 260, "ball")
	t.check(near.distance_to(e.position) > 10, "switched off, the stick aims exactly")
	Save.settings.aimAssist = true
	var trap := Controls.spell_aim(P.position, P.position + Vector2.UP * 260, "trap")
	t.check(trap.distance_to(P.position) > 1000, "a trap with nothing in the cone goes as far as it can")
	await t.shot("v050-pad.png")
	t.use_device(Controls.Device.KEYBOARD)

	# rebinding: a controller button moved to another action, kept in the settings, and reset
	Controls.rebind("cast_3", 1, ["pad:2"])
	t.check(Controls.prompt("cast_3") == "3", "the keyboard prompt is unchanged")
	t.use_device(Controls.Device.PAD)
	t.check(Controls.prompt("cast_3") == "X", "cast 3 now on X: %s" % Controls.prompt("cast_3"))
	Controls.reset_bindings()
	t.check(Controls.prompt("cast_3") == "RB", "reset: back on RB")
	t.use_device(Controls.Device.KEYBOARD)
	world.test_input = {}


func _setup(panel: DebugPanel, slots: Array, level: int, picks: String) -> void:
	for i in 4:
		panel._pick(panel._slot_el[i], slots[i][0])
		panel._pick(panel._slot_form[i], slots[i][1])
		panel._pick(panel._slot_inf[i], slots[i][2])
	panel._level.value = level
	panel._pick(panel._picks, picks)

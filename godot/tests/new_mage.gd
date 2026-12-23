extends RefCounted
## A new game (v0.110): the four steps, back and forth, with the mouse and a controller. Pictures in test/new-*.png.

const PARTS := ["steps", "pad", "looks"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for p in PARTS: if only.is_empty() or p in only: await call("_" + p)


func _open() -> NewMage:
	main.to_title()
	await t.step(2)
	main.menus._new_in(2)
	await t.step(25)
	return main.menus.new_mage


func _has(key: String) -> Button:
	for b in main.menus.new_mage._side.find_children("*", "Button", true, false):
		if b.get_meta("key", "") == key: return b
	return null


func _click(key: String) -> void:
	var b := _has(key)
	t.check(b != null and not b.disabled, "there is a button for %s" % key)
	if b: b.pressed.emit()
	await t.step(3)


func _steps() -> void:
	Save.d = Save.fresh()
	Save.slot = 2
	Save.d.started = true
	Save.d.name = "Old One"
	Save.save()
	var N := await _open()
	t.check(N.step == "race" and Save.d.race == "human", "a new mage starts with the race")
	await t.shot("new-1-race.png")
	var before: String = Save.d.name
	await _click("race:dwarf")
	t.check(Save.d.race == "dwarf" and Save.d.name != before and N.step == "race", "a race is seen, with a name of theirs (%s), and nothing goes on by itself" % Save.d.name)
	await t.step(20)
	await t.shot("new-1-dwarf.png")
	t.check(_has("step:name").disabled, "not to the end without an element")
	await _click("next")
	await _click("robe:green")
	await _click("gender:f")
	await t.step(20)
	await t.shot("new-2-looks.png")
	await _click("next")
	await t.step(30)
	t.check(_has("next").disabled, "no element is chosen for you")
	await t.shot("new-3-runes.png")
	for e in ["earth", "water", "wind", "fire"]:
		await _click("first:" + e)
		await t.step(75)
		await t.shot("new-3-%s.png" % e)
		t.check(Run.mode == "start" and N.el == e and Save.d.slots[0].el == null, "%s is only looked at" % e)
	await _click("next")
	await t.step(25)
	await t.shot("new-4-name.png")
	await _click("step:race")
	await _click("race:orc")
	await _click("step:name")
	t.check(N.step == "name" and N.el == "fire" and Save.d.robe == "green", "you can go back, and what you chose stays")
	t.check(Save.slot_meta(2) != null and Save._read(2).name == "Old One", "the old game is still in its slot")
	main.menus.new_mage.back()
	for i in 3: main.menus.new_mage.back()
	await t.step(3)
	t.check(main.menus.view == "slots" and not N.visible, "back from the first step, the slots")
	N = await _open()
	await _click("step:element")
	await t.step(20)
	# with the mouse itself
	var b := _has("first:water")
	var at: Vector2 = main.get_viewport().get_final_transform() * b.get_global_transform_with_canvas() * (b.size / 2)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
		await _frames(3)
	t.check(N.el == "water" and Run.mode == "start", "a click picks the water, and only that")
	await _click("next")
	await _click("next")
	await t.step(20)
	t.check(Run.mode == "play" and Save.d.first == "water" and Save.d.slots[0].el == "water" and Rules.unlocked("water"), "and at the end, a water mage begins in Hollowmere")
	t.check(Spellbook.made("water", "orb") and not main.birth.visible, "with a first spell already yours")
	t.check(Save._read(2).name != "Old One", "saved in its slot")
	await t.shot("new-5-begun.png")


func _frames(n: int) -> void:
	for i in n: await main.get_tree().process_frame


func _pad_press(b: JoyButton) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = down
		Input.parse_input_event(e)
		await _frames(3)


func _at() -> String:
	var f: Control = main.get_viewport().gui_get_focus_owner()
	return f.get_meta("key", "") if f else ""


## All of it with a controller.
func _pad() -> void:
	t.use_device(Controls.Device.PAD)
	var N := await _open()
	t.check(_at() == "race:human", "the focus is on your race (%s)" % _at())
	await _pad_press(JOY_BUTTON_DPAD_DOWN)
	await _pad_press(JOY_BUTTON_A)
	t.check(Save.d.race == "elf" and _at() == "race:elf", "down and A: an elf")
	await _pad_press(JOY_BUTTON_RIGHT_SHOULDER)
	await _pad_press(JOY_BUTTON_RIGHT_SHOULDER)
	await t.step(20)
	t.check(N.step == "element" and _at() == "first:earth", "RB twice, and the runes (%s)" % _at())
	await _pad_press(JOY_BUTTON_RIGHT_SHOULDER)
	t.check(N.step == "element", "RB goes no further without one")
	for d in [[JOY_BUTTON_DPAD_RIGHT, "first:fire"], [JOY_BUTTON_DPAD_DOWN, "first:water"], [JOY_BUTTON_DPAD_LEFT, "first:wind"], [JOY_BUTTON_DPAD_UP, "first:earth"]]:
		await _pad_press(d[0])
		t.check(_at() == d[1], "round the circle to %s (%s)" % [d[1], _at()])
	await _pad_press(JOY_BUTTON_A)
	t.check(N.el == "earth", "A picks it")
	await _pad_press(JOY_BUTTON_B)
	t.check(N.step == "look" and N.el == "earth", "B goes one step back")
	await _pad_press(JOY_BUTTON_RIGHT_SHOULDER)
	await _pad_press(JOY_BUTTON_RIGHT_SHOULDER)
	await t.step(20)
	t.check(N.step == "name" and _at() == "next", "at the end the focus is on Begin (%s)" % _at())
	await t.shot("new-4-pad.png")
	await _pad_press(JOY_BUTTON_A)
	await t.step(10)
	t.check(Run.mode == "play" and Save.d.first == "earth" and Save.d.race == "elf", "and A begins")
	t.use_device(Controls.Device.KEYBOARD)


## Every race, small screens and wide ones.
func _looks() -> void:
	var N := await _open()
	for r in ["elf", "halfling", "orc"]:
		await _click("race:" + r)
		await t.step(20)
		await t.shot("new-race-%s.png" % r)
	N.el = "fire"
	N.go("name")
	await t.step(25)
	await t.shot("new-4-orc.png")

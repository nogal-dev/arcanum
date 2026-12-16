extends RefCounted
## Troubles in the Godot version: Pell's farmhouse on fire, from test saves. Put out with water balls (thrown at the
## walls, which still reach it), with its deed, both pictures, the book opening on it and the aftermath; burned down on
## purpose with fire (razed: ruins, and Pell won't talk to you); lost before and burning again, put out (the card);
## what is left of a sand rescue, and what Pell says about it.
## Run one part alone: node tools/godot/test.mjs troubles <part>

const PARTS := ["saved", "razed", "again", "after"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _reset() -> void:
	Run.card = {}
	Run.open_deed = {}
	Run.snap_after = {}
	Run.snap_req = {}
	Run.fixed_random = -1


const HOUSE := Vector2(313, 1632)


## Cast slot i at the house until done() or the time runs out (seconds of game time).
func _cast_until(i: int, done: Callable, secs: float) -> void:
	var n := 0
	while not done.call() and n < secs * 60:
		Run.cds[i] = 0
		if not Run.trouble.is_empty() and Run.trouble.after < 0: Spells.cast_slot(i, HOUSE.x, HOUSE.y)
		await t.step(1)
		n += 1


func _saved() -> void:
	_reset()
	await t.from_save("fire")
	await t.step(5)
	t.check(not Run.trouble.is_empty(), "coming near Pell's farm sets it on fire")
	t.check(not Run.bubble.is_empty() and Run.bubble.who == "pell", "Pell shouts for help")
	await t.step(150)
	t.check(Run.trouble.snap != "", "a picture of the fire is taken for the book")
	await t.shot("v054-fire.png")
	var xp0: float = Save.d.xp.water
	await _cast_until(0, func(): return Run.trouble.is_empty() or Run.trouble.after >= 0, 30)
	var st = Save.d.troubles.get("farmfire")
	t.check(st != null and st.state == "done" and st.el == "water" and st.fit == "perfect", "water balls put it out: a perfect fit")
	t.check(Save.d.xp.water > xp0 + 40, "water mastery rewarded (%.0f → %.0f)" % [xp0, Save.d.xp.water])
	t.check(Save.d.notes.has("fire:water"), "the field notes learn what water does")
	t.check(Save.d.deeds.size() == 1 and Save.d.deeds[0].outcome == "saved", "the rescue is written as a deed")
	await t.step(60)
	await t.shot("v054-saved.png")
	await t.step(140)
	t.check(main.book.visible and main.book.deed_full == Save.d.deeds[0].id, "the book opens on the deed")
	t.check(Save.d.deeds[0].snap.length() > 100 and Save.d.deeds[0].snap2.length() > 100, "both pictures are in the deed")
	await t.step(30)
	await t.shot("v054-deed.png")
	main.book.close()
	await t.step(30)
	main.book.open_section("journal", "deeds")
	await t.step(30)
	await t.shot("v054-deeds.png")
	main.book.open_section("journal", "notes")
	await t.step(30)
	await t.shot("v054-notes.png")
	main.book.close()
	await t.step(30)


func _razed() -> void:
	_reset()
	await t.from_save("fire")
	await t.step(5)
	# feed it fire until it is at full strength, then let it burn down
	await _cast_until(1, func(): return Run.trouble.is_empty() or Run.trouble.v >= 100, 20)
	t.check(not Run.trouble.is_empty() and Run.trouble.v >= 100, "fire only feeds it")
	t.check(Run.trouble.bad >= 1, "Pell begs you to stop")
	Run.trouble.down = Troubles.kind_of(Run.trouble.def).grace - .5
	await _cast_until(1, func(): return Run.trouble.is_empty(), 3)
	var st = Save.d.troubles.get("farmfire")
	t.check(st != null and st.state == "lost" and st.razed and st.by == "fire", "burned to the ground on purpose: razed")
	t.check(Save.d.razed == 1 and Save.d.deeds[-1].outcome == "razed", "counted, and written as a razed deed")
	await t.step(130)
	main.book.close()
	await t.step(30)
	await t.shot("v054-ruins.png")
	var said := Quests.talk("pell", func(): pass, func(): pass)
	t.check(said.name.contains(tr("{name}, shouting from the door").format({"name": tr("Pell")}).split(",")[0]) and said.options[0].label == tr("Leave"), "Pell shouts from the door: %s" % said.text)


func _again() -> void:
	_reset()
	await t.from_save("fire-lost")
	await t.step(5)
	t.check(not Run.trouble.is_empty(), "the rebuilt farmhouse can burn again")
	await _cast_until(0, func(): return Run.trouble.is_empty() or Run.trouble.after >= 0, 30)
	t.check(Save.d.troubles.farmfire.state == "done", "put out this time")
	t.check(Save.d.deeds.size() == 1 and not Run.card.is_empty() and Run.card.good, "the deed was already written: a card instead")
	await t.step(80)
	await t.shot("v054-card.png")
	# a click on the card closes it and casts nothing (the left button is slot 1, a water ball)
	var card: Array = t.main.hud.btns.filter(func(b): return b[1] == "card")
	t.check(card.size() == 1, "the card can be clicked")
	if card.size() == 1:
		await _click(card[0][0].get_center(), 10)
		t.check(Run.card.is_empty() and Run.cds[0] == 0, "a click on the card closes it without casting")
	var icon: Array = t.main.hud.btns.filter(func(b): return b[1] == "journal")
	if icon.size() == 1:
		await _click(icon[0][0].get_center(), 3)
		t.check(t.main.book.visible, "a click on the quests icon opens the journal")


func _click(at: Vector2, hold: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	# events come in window pixels; the interface is laid out in the stretched 960x600 space
	at = t.get_viewport().get_final_transform() * at
	e.position = at
	e.global_position = at
	e.pressed = true
	Input.parse_input_event(e)
	await t.step(hold)
	var u: InputEventMouseButton = e.duplicate()
	u.pressed = false
	Input.parse_input_event(u)
	await t.step(2)


func _after() -> void:
	_reset()
	await t.from_save("fire-done", "", Vector2(540, 1810))
	await t.step(5)
	t.check(Run.trouble.is_empty(), "a farmhouse once saved does not burn again")
	await t.step(20)
	t.check(not Run.bubble.is_empty() and Run.bubble.who == "pell", "Pell, near, says something about it")
	await t.shot("v054-aftermath-sand.png")
	var said := Quests.talk("pell", func(): pass, func(): pass)
	t.check(said.text == tr(Troubles.def("farmfire").memory.soon.sand), "and remembers the sand when you talk")
	for el in ["water", "frost", "earth", "steam"]:
		Save.d.troubles.farmfire.el = el
		await t.step(3)
		await t.shot("v054-aftermath-%s.png" % el)

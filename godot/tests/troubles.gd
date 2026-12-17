extends RefCounted
## Troubles in the Godot version: Pell's farmhouse on fire, from test saves. Put out with water balls (thrown at the
## walls, which still reach it), with its deed, both pictures, the book opening on it and the aftermath; burned down on
## purpose with fire (razed: ruins, and Pell won't talk to you); lost before and burning again, put out (the card);
## what is left of a sand rescue, and what Pell says about it; the marks all ten elements leave on it (v0.56), while it
## burns, once it is saved and on its ruins. Corbin's cart stuck in the Saltmarsh mud (v0.57, the first scene):
## lifted out with earth (it drives off), frozen with frost and thawed worse with fire, burnt to ash with lightning,
## sunk with water.
## Run one part alone: node tools/godot/test.mjs troubles <part>

const PARTS := ["saved", "razed", "again", "after", "marks", "cart", "cart_frozen", "cart_lost"]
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


func _marks() -> void:
	_reset()
	# every element has its marks on the house, over the states the fire leaves (fire itself is the scorch)
	var missing := []
	for el in MagicData.ELEMENTS:
		if el != "fire" and TroubleArt.mark("farmfire", "intact", el, 1, "base", "e") == null: missing.append(el)
	t.check(missing.is_empty(), "the Cartographer's marks for all ten elements (missing: %s)" % ", ".join(missing))
	t.check(TroubleArt.mark("farmfire", "scorch", "plant", .5, "base") != TroubleArt.mark("farmfire", "scorch", "plant", 1, "base"), "marks grow with what the element did")
	await t.from_save("fire")
	await t.step(5)
	var hits := 0
	while Run.trouble.marks.get("plant", 0.0) < .5 and hits < 40:
		Troubles.hit(Run.trouble.ent, 25, "plant", "ball")
		hits += 1
	t.check(Run.trouble.marks.get("plant", 0.0) >= .5 and Run.trouble.marks.get("plant", 0.0) <= 1, "each hit grows the element's marks (%d hits)" % hits)
	for el in ["plant", "wind", "lightning", "steel"]:
		Run.trouble.marks = {el: .8}
		Run.trouble.v = 60.0
		Run.trouble.wind = "se"
		await t.step(3)
		await t.shot("v056-burning-%s.png" % el)
	Run.trouble.v = 100.0
	Run.trouble.marks = {"plant": 1.0}
	await t.step(3)
	await t.shot("v056-burnt-plant.png")
	_reset()
	await t.from_save("fire-done", "", Vector2(540, 1810))
	await t.step(150)  # the last flames of the burning shots die out
	for el in MagicData.ELEMENTS:
		Save.d.troubles.farmfire.el = el
		Save.d.troubles.farmfire.mark = 1.0
		Save.d.troubles.farmfire.scar = .2
		await t.step(3)
		await t.shot("v056-saved-%s.png" % el)
	Save.d.troubles.farmfire = {"state": "lost", "at": Save.d.played, "razed": true, "by": "wind", "mark": 1.0, "wind": "e"}
	await t.step(3)
	await t.shot("v056-ruin-wind.png")
	t.check(Troubles.ruined(Troubles.def("farmfire")), "razed with wind: ruins with its streak")


const CART := Vector2(1190, 907)


## Cast slot i at the cart until done() or the time runs out; creatures out here are sent away so they don't interfere.
func _cart_cast(i: int, done: Callable, secs: float) -> void:
	var n := 0
	while not done.call() and n < secs * 60:
		for e in Run.E.duplicate():
			if not e.trouble: e.hp = 0
		Run.cds[i] = 0
		Run.P.mana = Run.P.max_mana
		if not Run.trouble.is_empty() and Run.trouble.after < 0: Spells.cast_slot(i, CART.x, CART.y)
		await t.step(1)
		n += 1


## One hit of an element every ten frames until done().
func _cart_hit(el: String, done: Callable) -> void:
	var n := 0
	while not done.call() and n < 60:
		Troubles.hit(Run.trouble.ent, 25, el, "ball")
		await t.step(10)
		n += 1


func _cart_start() -> void:
	_reset()
	await t.from_save("cart")
	await t.step(5)


func _cart() -> void:
	await _cart_start()
	t.check(not Run.trouble.is_empty() and Run.trouble.def.id == "cartmud", "Corbin's cart is stuck in the Saltmarsh mud")
	t.check(not Run.bubble.is_empty() and Run.bubble.who == "corbin", "Corbin shouts for help")
	await t.step(40)
	await t.shot("v057-cart-stuck.png")
	Run.trouble.v = 85.0
	await t.step(30)
	await t.shot("v057-cart-sinking.png")
	Run.trouble.v = 60.0
	await _cart_cast(0, func(): return Run.trouble.is_empty() or Run.trouble.after >= 0, 30)
	var st = Save.d.troubles.get("cartmud")
	t.check(st != null and st.state == "done" and st.el == "earth" and st.fit == "perfect", "earth lifts it out: a perfect fit")
	t.check(Save.d.deeds.size() == 1 and Save.d.deeds[0].outcome == "saved", "written as a deed")
	await t.step(40)
	main.book.close()
	await t.step(5)
	await t.shot("v057-cart-leaving.png")
	await t.step(240)
	main.book.close()
	await t.step(20)
	await t.shot("v057-cart-after.png")
	var said := Quests.talk("corbin", func(): pass, func(): pass)
	t.check(said.text == tr(Troubles.def("cartmud").memory.soon.earth), "Corbin remembers the earth")


func _cart_frozen() -> void:
	await _cart_start()
	# (frost and lightning are derived: the test save hasn't unlocked them as spells, so their hits are dealt directly)
	await _cart_hit("frost", func(): return Run.trouble.is_empty() or Run.trouble.state == "frozen")
	t.check(not Run.trouble.is_empty() and Run.trouble.state == "frozen", "frost freezes the mud")
	await t.step(20)
	await t.shot("v057-cart-frozen.png")
	var v: float = Run.trouble.v
	Troubles.hit(Run.trouble.ent, 25, "fire", "ball")
	t.check(Run.trouble.state == "" and Run.trouble.v > v, "fire on frozen mud thaws it into a worse mess (%.0f → %.0f)" % [v, Run.trouble.v])


func _cart_lost() -> void:
	await _cart_start()
	await _cart_hit("lightning", func(): return Run.trouble.is_empty() or Run.trouble.marks.get("lightning", 0.0) > .4)
	await t.step(20)
	await t.shot("v057-cart-bolted.png")
	await _cart_hit("lightning", func(): return Run.trouble.is_empty())
	var st = Save.d.troubles.get("cartmud")
	t.check(st != null and st.state == "lost" and st.razed and st.look == "overdone", "lightning used too hard burns the cart to ash: razed")
	await t.step(140)
	main.book.close()
	await t.step(20)
	await t.shot("v057-cart-ash.png")
	_reset()
	await t.from_save("cart")
	await t.step(5)
	Run.trouble.v = 98.0
	await _cart_cast(1, func(): return Run.trouble.is_empty(), 40)
	st = Save.d.troubles.get("cartmud")
	t.check(st != null and st.state == "lost" and st.by == "water", "water sinks it")
	await t.step(140)
	main.book.close()
	await t.step(20)
	await t.shot("v057-cart-sunk.png")

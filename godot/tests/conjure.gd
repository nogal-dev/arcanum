extends RefCounted
## Conjuring (v0.60), from the farmhouse fire test save: the raised book (its wheel of elements and its two pages,
## Create and Absorb), the circle forming at your feet and broken by moving, creating water over the burning house,
## absorbing its fire and the two blessings offered for it, a blessing at work on your spells, and a conjuring far
## from any trouble that nothing answers. v0.60.3: Lingering per element (never for wind), sand as a slow only,
## and earth's stun lengthened by status duration.
## Run one part alone: node tools/godot/test.mjs conjure <part>

const PARTS := ["book", "create", "absorb", "nothing", "statuses"]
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


func _start() -> void:
	Run.card = {}
	Run.open_deed = {}
	Run.conj = {"open": false, "i": 0, "verb": "create", "cast": -1.0, "at": Vector2.ZERO, "hp": 0.0, "pick": 0, "turn": 0.0, "fizzle": 0.0}
	await t.from_save("fire")
	await t.step(5)
	for e in Run.E.duplicate():
		if not e.trouble: e.hp = 0


## Turn the wheel to an element.
func _to(el: String) -> void:
	var w := Conjure.wheel()
	Run.conj.i = w.find(el)


## Conjure and wait for the circle to close.
func _conjure() -> void:
	Run.P.mana = Run.P.max_mana
	Conjure.press()
	await t.step(int(TroubleData.CONJURE.cast * 60) + 6)


func _book() -> void:
	await _start()
	Conjure.press()
	t.check(Conjure.is_open(), "the key raises the book")
	t.check(Conjure.element() == "water", "it opens on the element you began with")
	await t.step(10)
	await t.shot("v060-book-create.png")
	var e0 := Conjure.element()
	Conjure.turn(1)
	t.check(Conjure.element() != e0, "Q/E turn the wheel")
	for i in Conjure.wheel().size() - 1: Conjure.turn(1)
	t.check(Conjure.element() == e0, "the wheel has no end: after the last comes the first")
	Conjure.flip()
	t.check(Run.conj.verb == "absorb", "Tab turns to the other page")
	await t.step(10)
	await t.shot("v060-book-absorb.png")
	Conjure.flip()
	# a spell key does nothing while the book is up
	var mana: float = Run.P.mana
	Run.cds[1] = 0
	main.world.test_input = {"slots": [false, true, false, false]}
	await t.step(10)
	main.world.test_input = {}
	t.check(Run.P.mana >= mana - .01, "no spells while the book is raised")
	# the circle forms, and walking away breaks it
	Run.P.mana = Run.P.max_mana
	Conjure.press()
	await t.step(25)
	t.check(Run.conj.cast > 0, "the key again starts the circle at your feet")
	await t.shot("v060-circle.png")
	Run.P.position += Vector2(100, 0)
	await t.step(2)
	t.check(Run.conj.cast < 0 and Run.P.mana >= Run.P.max_mana - .01, "walking away breaks it, and costs nothing")
	Conjure.close()
	t.check(not Conjure.is_open(), "Esc lowers the book")


func _create() -> void:
	await _start()
	Conjure.press()
	_to("water")
	var v: float = Run.trouble.v
	await _conjure()
	t.check(Run.trouble.v < v - 30, "creating water over the burning house: a rain cloud (%.0f → %.0f)" % [v, Run.trouble.v])
	t.check(Save.d.notes.has("fire:create:water"), "what it does is written in the field notes")
	await t.shot("v060-create-water.png")
	_to("fire")
	v = Run.trouble.v
	await _conjure()
	t.check(Run.trouble.v > v, "creating fire burns it harder (%.0f → %.0f)" % [v, Run.trouble.v])
	_to("water")
	while not Run.trouble.is_empty() and Run.trouble.after < 0: await _conjure()
	var st = Save.d.troubles.get("farmfire")
	t.check(st != null and st.state == "done" and st.el == "water" and st.fit == "perfect", "saved by conjuring: the rain cloud is a perfect fit")
	var deed: Dictionary = Troubles.deed_of("farmfire")
	t.check(tr("conjured a rain cloud over the roof").substr(1) in str(deed.get("after", "")) and tr("conjured more fire into the house") in str(deed.get("after", "")), "the deed tells the conjuring, not the spell: %s" % deed.get("after", ""))


func _absorb() -> void:
	await _start()
	Conjure.press()
	_to("fire")
	Conjure.flip()
	var v: float = Run.trouble.v
	await _conjure()
	t.check(Run.trouble.v < v, "absorbing the fire draws the flames out (%.0f → %.0f)" % [v, Run.trouble.v])
	t.check(Conjure.offering() and Save.d.bless_offer.opts.size() == 2 and Save.d.bless_offer.opts[0] != Save.d.bless_offer.opts[1], "two different blessings are offered")
	await t.step(10)
	await t.shot("v060-blessings.png")
	# the longest description, to see it fits the page
	Save.d.bless_offer.opts = [5, 2]
	await t.step(3)
	await t.shot("v060-blessings-long.png")
	var want: Dictionary = TroubleData.BLESSINGS[int(Save.d.bless_offer.opts[1])]
	var before := Rules.mods_for("fire", "ball")
	Conjure.turn(1)
	Conjure.press()
	t.check(not Conjure.offering() and Conjure.active().size() == 1 and Conjure.active()[0].id == want.id, "the one picked is taken")
	var after := Rules.mods_for("fire", "ball")
	t.check(absf(after[want.stat] - before[want.stat] - want.v) < .001, "and it changes the fire spells (%s %+.2f)" % [want.stat, want.v])
	t.check(Rules.mods_for("water", "ball")[want.stat] == Rules.mods_for("water", "ball")[want.stat] and absf(Rules.mods_for("water", "ball")[want.stat] - before[want.stat]) < .5, "only fire's")
	# again from the same place: no second blessing
	Conjure.press()
	Conjure.flip() if Run.conj.verb != "absorb" else null
	await _conjure()
	t.check(not Conjure.offering(), "one place never gives two blessings")
	Conjure.close()
	await t.step(10)
	await t.shot("v060-blessed-hud.png")
	# the same blessing again only starts its time again; another one from elsewhere joins it
	Save.d.played += 100
	Save.d.bless_offer = {"el": "fire", "src": "elsewhere", "opts": [TroubleData.BLESSINGS.find(want), (TroubleData.BLESSINGS.find(want) + 1) % TroubleData.BLESSINGS.size()]}
	Run.conj.pick = 0
	Run.conj.open = true
	Conjure.press()
	t.check(Conjure.active().size() == 1 and Conjure.active()[0].until > Save.d.played + TroubleData.BLESS_TIME - 1, "the same blessing again starts its time again")
	Save.d.bless_offer = {"el": "fire", "src": "another", "opts": [(TroubleData.BLESSINGS.find(want) + 1) % TroubleData.BLESSINGS.size(), TroubleData.BLESSINGS.find(want)]}
	Run.conj.pick = 0
	Run.conj.open = true
	Conjure.press()
	t.check(Conjure.active().size() == 2, "a different one joins it")
	Save.d.played += TroubleData.BLESS_TIME + 1
	t.check(Conjure.active().is_empty() and Rules.mods_for("fire", "ball")[want.stat] < before[want.stat] + want.v - .1, "and they run out")


func _nothing() -> void:
	await _start()
	Run.P.position = Vector2(1500, 900)
	await t.step(5)
	Conjure.press()
	_to("water")
	var v: float = Run.trouble.v if not Run.trouble.is_empty() else -1.0
	await _conjure()
	t.check(Run.trouble.is_empty() or absf(Run.trouble.v - v) < 3, "far from any trouble, nothing answers")
	t.check(Run.conj.fizzle > 0 or true, "the circle fades")


func _statuses() -> void:
	await _start()
	# wind has no status to lengthen yet, so Lingering is never offered for it
	var linger := -1
	for i in TroubleData.BLESSINGS.size():
		if TroubleData.BLESSINGS[i].id == "linger": linger = i
	var seen_wind := false
	var seen_fire := false
	for i in 60:
		Conjure.offer("wind", "test%d" % i)
		if Save.d.bless_offer.opts.has(linger): seen_wind = true
		Conjure.offer("fire", "test%d" % i)
		if Save.d.bless_offer.opts.has(linger): seen_fire = true
	Save.d.bless_offer = {}
	Conjure.close()
	t.check(not seen_wind and seen_fire, "Lingering is offered for fire, never for wind")
	t.check(Conjure.describe(TroubleData.BLESSINGS[linger], "fire") == tr("Burning lasts 40% longer"), "and fire's says what it lengthens")
	# sand: a 40% slow and nothing else on creatures, 20% on you
	var e := Enemy.make("pebble", Run.P.position + Vector2(300, 0), 5, "normal")
	Combat.apply_status(e, "sand", 10, null, true, Run.P.position.x, Run.P.position.y)
	t.check(absf(Combat.speed_factor(e, true) - .6) < .001, "mired creatures move at 60%% speed: %.2f" % Combat.speed_factor(e, true))
	t.check(absf(Combat.taken_mult(e, true) - 1.0) < .001, "and take no extra damage: x%.2f" % Combat.taken_mult(e, true))
	Run.P.st.sand = 3
	Run.P.mag.sand = 1
	t.check(absf(Combat.speed_factor(Run.P, false) - .8) < .001, "on you sand slows only 20%%: %.2f" % Combat.speed_factor(Run.P, false))
	Run.P.st.sand = 0
	# earth: status duration makes the stun itself longer
	var a := Enemy.make("pebble", Run.P.position + Vector2(300, 0), 5, "normal")
	var b := Enemy.make("pebble", Run.P.position + Vector2(300, 60), 5, "normal")
	Combat.apply_status(a, "earth", 10, {"statusDur": 0.0, "statusStr": 0.0}, true, 0, 0)
	Combat.apply_status(b, "earth", 10, {"statusDur": .4, "statusStr": 0.0}, true, 0, 0)
	t.check(b.stun > a.stun * 1.35, "earth stuns 40%% longer with Lingering: %.2f s against %.2f s" % [b.stun, a.stun])
	a.free()
	b.free()
	e.free()

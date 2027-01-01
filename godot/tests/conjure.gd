extends RefCounted
## Conjuring (v0.60), from the farmhouse fire test save: the raised book (its wheel of elements and its two pages,
## Create and Absorb), the circle forming at your feet and broken by moving, creating water over the burning house,
## absorbing its fire and the two blessings offered for it, a blessing at work on your spells, and a conjuring far
## from any trouble that nothing answers. v0.60.3: Lingering per element (never for wind), sand as a slow only,
## and earth's stun lengthened by status duration.
## Run one part alone: node tools/godot/test.mjs conjure <part>

const PARTS := ["book", "create", "absorb", "nothing", "statuses", "wind", "tables", "scenes", "farm", "feel"]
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
	Conjure.close()
	ConjureFX.reset()
	await t.from_save("fire")
	await t.step(5)
	for e in Run.E.duplicate():
		if not e.trouble: e.hp = 0


## The element and what to do with it, for the next _conjure().
var _el := ""
var _verb := "create"


func _to(el: String, verb := "create") -> void:
	_el = el
	_verb = verb


## Conjure and wait for the circle to close.
func _conjure() -> void:
	Run.P.mana = Run.P.max_mana
	t.conjure(_el, _verb)
	# the circle, then the stream to the scene (or back, absorbing) and the short pause where it takes hold
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.absorb) * 60) + 16)


func _ids() -> Array: return Run.conj.items.map(func(o): return o.id)


func _book() -> void:
	await _start()
	Conjure.press()
	t.check(Conjure.is_open() and Conjure.step() == "element" and Run.conj.place == "trouble" and _ids() == Conjure.wheel(), "in the village only the fire answers: straight to the elements you have")
	await t.step(30)
	await t.shot("v060-book-create.png")
	Conjure.choose("fire")
	t.check(Conjure.step() == "what" and _ids() == ["trouble", "absorb"], "then what: fire can be made or absorbed")
	Conjure.next()
	Conjure.next()
	t.check(Run.conj.pick_id == "absorb", "Tab goes through them")
	await t.step(20)
	await t.shot("v060-book-absorb.png")
	Conjure.back()
	t.check(Conjure.step() == "element", "back: the elements again")
	# a spell key does nothing while the book is up
	var mana: float = Run.P.mana
	Run.cds[1] = 0
	main.world.test_input = {"slots": [false, true, false, false]}
	await t.step(10)
	main.world.test_input = {}
	t.check(Run.P.mana >= mana - .01, "no spells while the book is raised")
	# the circle forms, and walking away breaks it
	Run.P.mana = Run.P.max_mana
	Conjure.choose("water")
	t.check(Run.conj.cast < 0 and _ids() == ["trouble"], "water has one thing to do, and still shows it first")
	Conjure.choose("trouble")
	await t.step(25)
	t.check(Run.conj.cast > 0, "the last choice starts the circle at your feet")
	await t.shot("v060-circle.png")
	Run.P.position += Vector2(100, 0)
	await t.step(2)
	t.check(Run.conj.cast < 0 and Run.P.mana >= Run.P.max_mana - .01, "walking away breaks it, and costs nothing")
	t.check(not Conjure.is_open(), "and the ring goes")
	# with one element there is nothing to choose it from
	await t.new_game("hub", Vector2(1500, 900))
	Save.d.first = "water"
	Save.d.xp.water = Rules.xp_for_level("water", 1) + .01
	Rules.invalidate()
	await t.step(5)
	Run.P.mana = Run.P.max_mana
	Conjure.press()
	t.check(Conjure.wheel().size() == 1 and Conjure.step() == "what" and Run.conj.cast < 0, "with a single element, straight to what it can do: %s" % [_ids()])
	Conjure.close()


func _create() -> void:
	await _start()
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
	_to("fire", "absorb")
	var v: float = Run.trouble.v
	await _conjure()
	t.check(Run.trouble.v < v, "absorbing the fire draws the flames out (%.0f → %.0f)" % [v, Run.trouble.v])
	t.check(Conjure.offering() and Save.d.bless_offer.opts.size() == 2 and Save.d.bless_offer.opts[0] != Save.d.bless_offer.opts[1], "two different blessings are offered")
	await t.step(10)
	await t.shot("v060-blessings.png")
	# the longest description, to see it fits the page
	Save.d.bless_offer.opts = [5, 2]
	await t.step(75)
	await t.shot("v060-blessings-long.png")
	var want: Dictionary = TroubleData.BLESSINGS[int(Save.d.bless_offer.opts[1])]
	var before := Rules.mods_for("fire", "orb")
	Conjure.choose("1")
	t.check(not Conjure.offering() and Conjure.active().size() == 1 and Conjure.active()[0].id == want.id, "the one picked is taken")
	var after := Rules.mods_for("fire", "orb")
	t.check(absf(after[want.stat] - before[want.stat] - want.v) < .001, "and it changes the fire spells (%s %+.2f)" % [want.stat, want.v])
	t.check(Rules.mods_for("water", "orb")[want.stat] == Rules.mods_for("water", "orb")[want.stat] and absf(Rules.mods_for("water", "orb")[want.stat] - before[want.stat]) < .5, "only fire's")
	# again from the same place: no second blessing
	await _conjure()
	t.check(not Conjure.offering(), "one place never gives two blessings")
	Conjure.close()
	await t.step(10)
	await t.shot("v060-blessed-hud.png")
	# the same blessing again only starts its time again; another one from elsewhere joins it
	Save.d.played += 100
	Save.d.bless_offer = {"el": "fire", "src": "elsewhere", "opts": [TroubleData.BLESSINGS.find(want), (TroubleData.BLESSINGS.find(want) + 1) % TroubleData.BLESSINGS.size()]}
	Conjure.open()
	Conjure.choose("0")
	t.check(Conjure.active().size() == 1 and Conjure.active()[0].until > Save.d.played + TroubleData.BLESS_TIME - 1, "the same blessing again starts its time again")
	Save.d.bless_offer = {"el": "fire", "src": "another", "opts": [(TroubleData.BLESSINGS.find(want) + 1) % TroubleData.BLESSINGS.size(), TroubleData.BLESSINGS.find(want)]}
	Conjure.open()
	Conjure.choose("0")
	t.check(Conjure.active().size() == 2, "a different one joins it")
	Save.d.played += TroubleData.BLESS_TIME + 1
	t.check(Conjure.active().is_empty() and Rules.mods_for("fire", "orb")[want.stat] < before[want.stat] + want.v - .1, "and they run out")


func _nothing() -> void:
	await _start()
	Run.P.position = Vector2(1500, 900)
	await t.step(5)
	_to("water")
	var v: float = Run.trouble.v if not Run.trouble.is_empty() else -1.0
	await _conjure()
	t.check(Run.trouble.is_empty() or absf(Run.trouble.v - v) < 3, "far from any trouble, nothing answers")
	t.check(Run.TX.any(func(x): return x.s == "Nothing here answers."), "nothing answers, and it says so")


func _statuses() -> void:
	await _start()
	# Lingering is offered for every element with a status (wind too since v0.60.4, when it became Eroded)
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
	t.check(seen_wind and seen_fire, "Lingering is offered for fire and for wind")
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


## v0.60.4: wind's status is Eroded, a flat amount more on every hit (rationed for held forms), and a softer push.
func _wind() -> void:
	await _start()
	var mods := Rules.mods_for("wind", "orb").duplicate()
	mods.crit = -1.0
	var a := Enemy.make("pebble", Run.P.position + Vector2(300, 0), 5, "normal")
	var b := Enemy.make("pebble", Run.P.position + Vector2(300, 60), 5, "normal")
	Combat.apply_status(a, "wind", 10, mods, true, Run.P.position.x, Run.P.position.y)
	var want: float = 3 * (1 + mods.dmg) * (1 + .03 * Rules.level_of("wind"))
	t.check(absf(a.wind_dmg - want) < .001, "eroding adds %.2f to every hit (3, grown with damage and wind mastery)" % a.wind_dmg)
	t.check(a.st.wind >= 2.99, "and lasts 3 seconds: %.1f" % a.st.wind)
	t.check(a.kx * a.kx + a.ky * a.ky < 60.0 * 60.0, "the push is softer: %.0f" % Vector2(a.kx, a.ky).length())
	var fm := Rules.mods_for("fire", "orb").duplicate()
	fm.crit = -1.0
	var ha: float = a.hp
	var hb: float = b.hp
	Combat.hit_enemy(a, 10, "fire", fm, {"form": "orb", "no_status": true, "no_proc": true})
	Combat.hit_enemy(b, 10, "fire", fm, {"form": "orb", "no_status": true, "no_proc": true})
	var extra: float = (ha - a.hp) - (hb - b.hp)
	t.check(absf(extra - a.wind_dmg * Combat.taken_mult(a, true)) < .01, "any element's hit on an eroded creature does %.2f more" % extra)
	ha = a.hp
	Combat.hit_enemy(a, 1, "fire", fm, {"form": "channel", "no_status": true, "no_proc": true})
	var first: float = ha - a.hp
	ha = a.hp
	Combat.hit_enemy(a, 1, "fire", fm, {"form": "channel", "no_status": true, "no_proc": true})
	t.check(first > (ha - a.hp) + 1, "held forms add it at most twice a second: %.2f, then %.2f" % [first, ha - a.hp])
	# on you, half as much, growing with your health
	Run.P.st.wind = 0
	Combat.apply_status(Run.P, "wind", 5, null, false, a.x, a.y)
	t.check(absf(Run.P.wind_dmg - maxf(.75, Run.P.max * .015)) < .001, "a creature's wind erodes you for %.2f a hit" % Run.P.wind_dmg)
	Run.P.st.wind = 0
	# the wind page in the book, in both languages
	Save.d.xp["wind"] = maxf(Save.d.xp.get("wind", 0.0), 200.0)
	Rules.invalidate()
	for lang in ["en", "es"]:
		TranslationServer.set_locale(lang)
		main.book.open_section("spells", "el")
		await t.step(20)
		main.book.rune = "wind"
		main.book.refresh()
		await t.step(10)
		await t.shot("v0604-wind-%s.png" % lang)
		main.book.close()
		await t.step(25)
	a.free()
	b.free()


const SCENES := {"cart": "mud", "field": "drought", "well": "ice", "rocks": "rocks", "fog": "fog"}


func _at(save: String) -> void:
	Run.card = {}
	Run.open_deed = {}
	Conjure.close()
	ConjureFX.reset()
	await t.from_save(save)
	await t.step(5)
	# stand just below the scene, so it fills the picture
	if not Run.trouble.is_empty():
		Run.P.position = Vector2(Run.trouble.def.x, Run.trouble.def.y + 150)
		await t.step(20)
	Run.conj.at = Run.P.position


## v0.61: every conjuring of the five scenes changes the trouble by its table, and leaves its state where it says.
func _tables() -> void:
	for save in SCENES:
		await _at(save)
		var k: Dictionary = TroubleData.KINDS[SCENES[save]]
		var tr_: Dictionary = Run.trouble
		t.check(not tr_.is_empty(), "%s: the trouble is there" % save)
		if tr_.is_empty(): continue
		var bad := []
		for verb in k.conjure:
			for el in k.conjure[verb]:
				var cj: Dictionary = k.conjure[verb][el]
				tr_.v = 60.0
				tr_.state = ""
				tr_.blessed = true
				Troubles.conjure(el, verb)
				if absf(tr_.v - (60.0 + cj.v)) > .01 or (cj.has("state") and tr_.state != cj.state): bad.append("%s:%s" % [verb, el])
		t.check(bad.is_empty(), "%s: all %d conjurings do what their table says %s" % [save, k.conjure.create.size() + k.conjure.get("absorb", {}).size(), bad])


## v0.61: what each conjuring leaves, grown out of the circle (its perfect one and others the Cartographer drew).
func _scenes() -> void:
	var show := {"cart": ["steel", "earth", "plant", "frost"], "field": ["water", "steel", "earth", "frost", "plant"], "well": ["fire", "steel", "frost"],
		"rocks": ["earth", "steel", "plant"], "fog": ["steel", "fire", "earth", "plant", "lightning"]}
	for save in show:
		for el in show[save]:
			await _at(save)
			if Run.trouble.is_empty(): continue
			Run.trouble.v = 80.0
			Run.trouble.blessed = true
			Troubles.conjure(el, "create")
			await t.step(12)
			if el == show[save][0]: await t.shot("v061-%s-%s-growing.png" % [save, el])
			await t.step(60)
			Run.bubble = {}
			await t.shot("v061-%s-%s.png" % [save, el])
			t.check(Troubles.look_el(Run.trouble, el) == "c:" + el, "%s: %s shows as its conjuring" % [save, el])
	# absorbing the fog draws it away and blesses steam
	await _at("fog")
	Troubles.conjure("steam", "absorb")
	t.check(Conjure.offering() and Save.d.bless_offer.el == "steam", "absorbing the fog offers a blessing on steam")
	Save.d.bless_offer = {}
	Conjure.close()


## v0.61: Pell's farmhouse shows what its conjurings make (the Cartographer's v905 art): the trench, the flattened
## grass, the steel beams, and the dry brambles plant runs to the neighbour's house.
func _farm() -> void:
	for el in ["earth", "wind", "steel", "plant"]:
		await _at("fire")
		Run.trouble.blessed = true
		Troubles.conjure(el, "create")
		await t.step(40)
		Run.bubble = {}
		await t.shot("v061-farm-%s.png" % el)
		t.check(Troubles.look_el(Run.trouble, el) == "c:" + el, "the farmhouse shows %s's conjuring" % el)


## v0.62: how conjuring feels. The circle draws itself and the motes gather; the book shrinks and fades; when the
## circle closes a stream runs to the scene and the conjuring takes hold only where it arrives, with a short pause;
## absorbing brings the element back to you; nothing answering cracks the circle; moving breaks it into pieces.
func _feel() -> void:
	await _start()
	Run.P.position = Vector2(Run.trouble.def.x + 170, Run.trouble.def.y + 250)
	await t.step(190)  # (the village's name has gone)
	Run.P.mana = Run.P.max_mana
	t.conjure("water")
	await t.step(22)
	t.check(Run.cfx.motes.size() > 3, "water drops gather into the circle (%d)" % Run.cfx.motes.size())
	await t.step(10)
	t.check(main.hud._book_k < .2, "the book shrinks and fades while the circle forms")
	await t.shot("v062-charging.png")
	var v: float = Run.trouble.v
	await t.step(int(TroubleData.CONJURE.cast * 60) - 32 + 6)
	t.check(not Run.cfx.stream.is_empty(), "the circle closes and a stream runs to the scene")
	t.check(Run.trouble.v > v - 1, "the rain has not fallen yet (%.0f → %.0f)" % [v, Run.trouble.v])
	await t.shot("v062-stream.png")
	var stops := 0
	for i in 40:
		await t.step(1)
		if Run.hitstop > 0: stops += 1
	t.check(Run.trouble.v < v - 20, "it takes hold where it arrives (%.0f → %.0f)" % [v, Run.trouble.v])
	t.check(stops > 0, "with a short pause")
	await t.step(20)
	await t.shot("v062-landed.png")
	await t.step(60)
	t.check(Conjure.is_open() and Conjure.step() == "element", "it helped: the ring comes back, for another")
	Conjure.back()
	t.check(not Conjure.is_open(), "shut it, and your hands are free")
	# absorbing: the fire runs from the house to you
	Run.P.mana = Run.P.max_mana
	t.conjure("fire", "absorb")
	await t.step(int(TroubleData.CONJURE.cast * 60) + 12)
	t.check(Run.cfx.stream.get("verb", "") == "absorb" and Run.cfx.stream.to == Run.conj.at, "absorbing: the stream runs from the house to you")
	await t.shot("v062-absorb.png")
	await t.step(40)
	t.check(Conjure.offering(), "and the blessings open when it reaches you")
	Save.d.bless_offer = {}
	Conjure.close()
	# nothing answers: the circle cracks and crumbles, and says so
	await _start()
	await t.from_save("fire", "hub", Vector2(1500, 900))
	await t.step(190)
	Run.P.mana = Run.P.max_mana
	t.conjure("fire")
	await t.step(int(TroubleData.CONJURE.cast * 60) + 8)
	t.check(not Run.cfx.crack.is_empty(), "nothing answers: the circle cracks")
	t.check(Run.P.mana > Run.P.max_mana - 1, "and takes no mana")
	await t.shot("v062-cracked.png")
	await t.step(14)
	t.check(Run.cfx.shards.size() > 5, "and crumbles")
	await t.shot("v062-crumbles.png")
	# moved: it breaks into pieces
	await t.step(60)
	Run.P.mana = Run.P.max_mana
	t.conjure("fire")
	await t.step(40)
	Run.P.position += Vector2(100, 0)
	await t.step(4)
	t.check(Run.cfx.shards.size() > 5 and Run.conj.cast < 0, "moving breaks the circle into pieces")
	await t.shot("v062-broken.png")
	Conjure.close()


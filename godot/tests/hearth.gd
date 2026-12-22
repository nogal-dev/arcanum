extends RefCounted
## The campfire and light (v0.82), from the late test save. Run one part alone: node tools/godot/test.mjs hearth <part>

const PARTS := ["camp", "gifts", "light", "torches", "dungeon", "book"]
const OPEN := Vector2(3840, 2010)  # open ground in the quarry
const DARK := Vector2(1500, 1700)  # the Ember Forge's first floor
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


func _go(zone: String, at: Vector2) -> void:
	Conjure.close()
	main.world.test_input = {}
	await t.from_save("late", zone, at, {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "troubles": {"rockslide": {"state": "done", "el": "earth", "fit": "perfect", "at": 0.0}}})
	await t.step(3)
	for e in Run.E.duplicate():
		if not e.trouble: e.hp = 0
	Run.fight = 0.0
	await t.step(3)
	Run.banner.t = 0.0


func _cast(el: String, verb := "create") -> void:
	Conjure.open()
	Run.conj.verb = verb
	Run.conj.i = Conjure.wheel().find(el)
	Run.P.mana = Run.P.max_mana
	Conjure.press()
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.absorb) * 60) + 14)
	Conjure.close()


func _camp() -> void:
	await _go("quarry", OPEN)
	await _cast("fire")
	t.check(not Hearth.camp.is_empty(), "fire on open ground lights a campfire")
	if Hearth.camp.is_empty(): return
	t.check(Save.d.notes.has("hearth:campfire"), "the field notes keep it")
	var P := Run.P
	P.hp = P.max * .3
	P.st.sand = 5.0
	await t.step(60)
	var by_fire: float = P.hp - P.max * .3
	t.check(by_fire > P.max * .04, "health comes back beside it (%.1f a second)" % by_fire)
	t.check(P.st.sand <= 0, "its spring clears what is on you")
	await t.step(60)
	await t.shot("v082-camp.png")
	var e: Enemy = main.world.add_creature(Enemy.make("pebble", Hearth.camp.p + Vector2(260, 0), 3, "normal"))
	var least := 1e9
	for i in 240:
		await t.step(1)
		if is_instance_valid(e): least = minf(least, e.position.distance_to(Hearth.camp.p))
	t.check(least >= HearthData.RING, "a creature on foot stays out of the ring (%d)" % least)
	P.hp = P.max * .3
	t.check(Run.fight > 0, "it hunts you")
	var rest: float = Hearth.camp.rest
	await t.step(30)
	t.check(Hearth.camp.rest == rest, "and then the fire doesn't warm")
	t.check(Hearth.answers("fire", "create").has("no"), "nor can you light another")
	e.hp = 0
	Run.fight = 0.0
	await t.step(5)
	var was: Vector2 = Hearth.camp.p
	P.position = OPEN + Vector2(-500, 0)
	await _cast("fire")
	t.check(Hearth.camp.p != was, "one at a time: a new one, and the old is gone")
	await _cast("fire", "absorb")
	t.check(Hearth.camp.is_empty(), "absorbing its fire puts it out")
	# not in the village
	await _go("hub", Vector2(1500, 1268))
	t.check(Hearth.answers("fire", "create").get("no", "") == HearthData.HOMES, "no campfires among people's homes")


func _gifts() -> void:
	await _go("quarry", OPEN)
	await _cast("fire")
	var P := Run.P
	Hearth.camp.rest = 3.0
	P.position = OPEN + Vector2(-500, 0)
	await t.step(3)
	t.check(not Hearth.gift("earth"), "a short stop gives nothing")
	P.position = OPEN
	await t.step(3)
	Hearth.camp.rest = 9.9
	await t.step(12)
	P.position = OPEN + Vector2(-500, 0)
	await t.step(3)
	t.check(Hearth.gift("earth") and Hearth.gift("water") and Hearth.gift("wind"), "ten seconds of rest, and leaving gives its three gifts")
	await t.shot("v082-gifts.png")
	P.iframes = 0
	var hurt := []
	for on in [true, false]:
		if not on: Save.d.hearth.until = 0.0
		P.hp = P.max
		seed(5)
		Combat.deal(P, 50, Color.WHITE, false)
		hurt.append(P.max - P.hp)
	t.check(hurt[0] < hurt[1], "Settled: less damage (%.1f against %.1f)" % hurt)
	P.position = OPEN
	Hearth.camp.rest = 20.0
	await t.step(3)
	P.position = OPEN + Vector2(-500, 0)
	await t.step(3)
	t.check(not Hearth.gift("earth"), "not again until ten minutes have gone")
	Save.d.played += HearthData.GIFT_WAIT
	P.position = OPEN
	await t.step(3)
	Hearth.camp.rest = 20.0
	P.position = OPEN + Vector2(-500, 0)
	await t.step(3)
	t.check(Hearth.gift("earth"), "then it gives them again")


func _light() -> void:
	await _go("forge1", DARK)
	await t.shot("v082-dark.png")
	await _cast("fire")
	t.check(not Hearth.wisp.is_empty() and Hearth.camp.is_empty(), "fire in the dark makes a will-o'-wisp first")
	await t.step(20)
	await t.shot("v082-wisp.png")
	Run.P.position += Vector2(200, 0)
	await t.step(120)
	t.check(Hearth.wisp.p.distance_to(Run.P.position) < 90, "it follows you")
	await _cast("wind")
	t.check(Hearth.wisp.stirred and Hearth.wisp.left > HearthData.WISP_SECS * 1.8, "wind stirs it: twice as long")
	await t.step(20)
	await t.shot("v082-stirred.png")
	await _cast("fire")
	t.check(not Hearth.camp.is_empty(), "with a wisp already, fire is a campfire")
	await t.step(60)
	await t.shot("v082-camp-dark.png")
	Hearth.camp = {}
	Hearth.wisp.left = .01
	await t.step(3)
	t.check(Hearth.wisp.is_empty(), "it goes out in time")
	await _cast("lightning")
	t.check(Hearth.lantern, "lightning is a lantern")
	var m: float = Run.P.mana
	Run.P.mana = 30.0
	await t.step(60)
	t.check(Run.P.mana < 30 + Run.P.mana_back() * .5, "that drinks more than half the mana you recover")
	await t.shot("v082-lantern.png")
	await _cast("lightning")
	t.check(not Hearth.lantern, "lightning again lets it go")
	Hearth.lantern = true
	Run.P.mana = 0.0
	Run.P.mana = -.5
	await t.step(2)
	t.check(not Hearth.lantern, "and with no mana it goes out")


func _torches() -> void:
	await _go("forge1", DARK)
	await _cast("plant")
	t.check(Hearth.stalks.size() == 1 and Hearth.kept().size() == 1, "plant in the dark: a stalk, and mushrooms that stay")
	await t.step(50)
	await t.shot("v082-stalk.png")
	await _cast("fire")
	t.check(Hearth.kept().any(func(k): return k["as"] == "torch" and k.lit) and Hearth.stalks.is_empty() and Hearth.wisp.is_empty(), "fire on the stalk: a torch")
	await t.step(30)
	await t.shot("v082-torch.png")
	await _cast("fire", "absorb")
	t.check(Hearth.kept().any(func(k): return k["as"] == "torch" and not k.lit), "absorbing puts it out")
	await _cast("fire")
	t.check(Hearth.kept().any(func(k): return k["as"] == "torch" and k.lit), "and fire lights it again")
	main.world.enter_zone("forge2", Vector2(700, 1700))
	await t.step(3)
	t.check(Hearth.kept().is_empty(), "each place keeps its own")
	main.world.enter_zone("forge1", DARK)
	await t.step(3)
	t.check(Hearth.kept().size() == 2, "and they are there when you come back")
	for i in 14: Hearth._keep({"as": "torch", "p": [100 + i * 60, 1500], "lit": true})
	t.check(Hearth.kept().size() == HearthData.MOST and Hearth.kept()[-1].p[0] == 880.0 or Hearth.kept()[-1].p[0] == 880, "twelve at most: the oldest goes")
	# a stalk left alone withers
	await _go("quarry", OPEN)
	await _cast("plant")
	t.check(Hearth.stalks.size() == 1 and Hearth.kept().is_empty(), "in daylight, a stalk alone")
	Hearth.stalks[0].left = .01
	await t.step(3)
	t.check(Hearth.stalks.is_empty(), "it withers")


func _dungeon() -> void:
	# the old dungeons are dark too, and your lights work there
	await _go("deep1", Vector2(700, 850))
	await t.step(5)
	await t.shot("v082-deep.png")
	Hearth.conjure({"do": "lantern", "p": Run.P.position})
	Hearth.conjure({"do": "torch", "p": Vector2(450, 700)})
	await t.step(30)
	await t.shot("v082-deep-lit.png")
	t.check(Run.zone.get_children().any(func(c): return c is Forge.Dark), "the mine is dark")


func _book() -> void:
	await _go("quarry", OPEN)
	Save.d.notes = ["hearth:campfire", "hearth:wisp", "hearth:torch", "river:create:earth"]
	main.book.gsel = "hearth"
	main.book.open_section("journal", "notes")
	await t.step(80)
	main.book.gsel = "hearth"
	main.book.refresh()
	await t.step(20)
	t.check(main.book.gsel == "hearth", "the field notes have a page for campfires and light")
	await t.shot("v082-book.png")

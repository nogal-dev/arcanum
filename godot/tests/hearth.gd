extends RefCounted
## The campfire and light (v0.82), from the late test save. Run one part alone: node tools/godot/test.mjs hearth <part>

const PARTS := ["camp", "gifts", "light", "torches", "dungeon", "book", "wheel", "wheelplaces", "spot"]
const OPEN := Vector2(1680, 5680)  # open ground in the quarry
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


func _cast(el: String, verb := "create", what := "") -> void:
	Run.P.mana = Run.P.max_mana
	t.conjure(el, verb, what)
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
	t.check(Hearth.why_not("fire", "create") == HearthData.HUNTED, "nor can you light another")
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
	t.check(Hearth.why_not("fire", "create") == HearthData.HOMES, "no campfires among people's homes")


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
	await _cast("fire", "create", "wisp")
	t.check(not Hearth.wisp.is_empty() and Hearth.camp.is_empty(), "fire in the dark, choosing the will-o'-wisp")
	await t.step(20)
	await t.shot("v082-wisp.png")
	Run.P.position += Vector2(200, 0)
	await t.step(120)
	t.check(Hearth.wisp.p.distance_to(Run.P.position) < 90, "it follows you")
	await _cast("wind")
	t.check(Hearth.wisp.stirred and Hearth.wisp.left > HearthData.WISP_SECS * 1.8, "wind stirs it: twice as long")
	await t.step(20)
	await t.shot("v082-stirred.png")
	await _cast("fire", "create", "campfire")
	t.check(not Hearth.camp.is_empty() and Hearth.wisp.left > HearthData.WISP_SECS, "and choosing the campfire, the wisp stays as it was")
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
	await _cast("plant", "create", "shrooms")
	t.check(Hearth.stalks.is_empty() and Hearth.kept().size() == 1, "plant in the dark, choosing the mushrooms: only them, and they stay")
	await _cast("plant", "create", "stalk")
	t.check(Hearth.stalks.size() == 1 and Hearth.kept().size() == 1, "choosing the stalk: only it")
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
	await _go("deep2", Vector2(700, 850))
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


func _ids() -> Array: return Run.conj.items.map(func(o): return o.id)


## Choosing what to conjure (v0.85): where, with what, and what for; a step with one answer is skipped.
func _wheel() -> void:
	await _go("forge1", DARK)
	Conjure.press()
	t.check(Conjure.step() == "element" and _ids() == TroubleData.WHEEL, "nothing near: straight to the elements, each in its spot")
	await t.step(30)
	await t.shot("v085-elements.png")
	Conjure.choose("fire")
	t.check(Conjure.step() == "what" and _ids() == ["wisp", "campfire"], "fire in the dark: %s" % [_ids()])
	t.check(not Run.conj.items.any(func(o): return o.new), "what you make from nothing hides no question")
	await t.step(30)
	await t.shot("v085-fire.png")
	Conjure.back()
	Conjure.choose("plant")
	t.check(_ids() == ["stalk", "shrooms"], "back, and plant: %s" % [_ids()])
	await t.step(20)
	await t.shot("v085-plant.png")
	Conjure.back()
	t.check(Conjure.step() == "element", "back to the elements")
	Conjure.back()
	t.check(not Conjure.is_open(), "and from the first step, back closes it")
	Hearth.conjure({"do": "stalk", "p": Run.P.position + Vector2(40, 0)})
	Conjure.press()
	t.check(Conjure.step() == "element", "a stalk of yours is no place apart")
	Conjure.choose("fire")
	t.check(_ids() == ["torch", "wisp", "campfire"], "by a stalk, the torch too: %s" % [_ids()])
	Conjure.choose("wisp")
	t.check(Run.conj.cast >= 0, "the last choice conjures, with no other key")
	Conjure.choose("campfire")
	t.check(Run.conj.act == "wisp", "not to be changed while the circle forms")
	await t.step(140)
	t.check(not Hearth.wisp.is_empty() and Hearth.stalks.size() == 1 and Hearth.camp.is_empty(), "only the one you chose")
	t.check(not Conjure.is_open(), "and it closes by itself")
	Hearth.camp = {"p": Run.P.position + Vector2(-90, 0), "left": 90.0, "age": 3.0, "rest": 0.0, "els": [], "near": true}
	Conjure.press()
	Conjure.choose("fire")
	t.check(_ids()[-1] == "absorb", "by a fire of yours, absorbing is one more, the last: %s" % [_ids()])
	await t.step(20)
	await t.shot("v085-absorb.png")
	Hearth.camp = {}
	Conjure.back()
	Conjure.choose("steel")
	t.check(_ids() == ["try"], "one with nothing to do here can still be tried")
	Conjure.back()
	Conjure.choose("lightning")
	t.check(Run.conj.cast < 0 and _ids() == ["lantern"], "an element with one thing to do shows it, and waits")
	await t.step(20)
	await t.shot("v085-one.png")
	Conjure.choose("lantern")
	t.check(Run.conj.cast >= 0, "until you choose it")
	Conjure.back()
	t.check(not Conjure.is_open(), "back breaks the circle")
	# pointing: the mouse (the engine reads the real one, so only the rule is tried), and the stick for real
	var two := [-PI * 3 / 4, -PI / 4]
	var none := Vector2.ZERO
	t.check([Vector2(-60, -90), Vector2(80, -60), Vector2(10, -20), Vector2(0, 120), Vector2(400, -400)].map(func(d): return Conjure.toward(d, none, two)) == [0, 1, -1, -1, -1], "the mouse on the ring chooses by where it is; over you, below or far away, nothing")
	t.check(Conjure.toward(Vector2(500, 300), Vector2(-20, -40), two) == 0 and Conjure.toward(Vector2(500, 300), Vector2(3, -9), two) == -1, "far from the ring, by which way it moves")
	Conjure.press()
	await t.step(30)
	var ways := []
	for x in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1)]:
		for ax in 2:
			var j := InputEventJoypadMotion.new()
			j.axis = JOY_AXIS_RIGHT_X if ax == 0 else JOY_AXIS_RIGHT_Y
			j.axis_value = x[ax]
			Input.parse_input_event(j)
		await t.step(4)
		ways.append(Run.conj.pick_id)
	t.check(ways[0] == "fire" and ways[1] in ["water", "plant"] and ways[2] == "wind", "and the right stick towards it: %s" % [ways])
	for ax in [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
		var off := InputEventJoypadMotion.new()
		off.axis = ax
		Input.parse_input_event(off)
	await t.step(4)
	t.check(Run.conj.pick_id == "wind", "let go, it keeps what it pointed at")
	Controls.device = Controls.Device.KEYBOARD
	Conjure.close()


## What is near is a place of its own.
func _wheelplaces() -> void:
	await _go("marsh", Vector2(1820, 3590))
	Conjure.press()
	t.check(Conjure.step() == "where" and _ids() == ["here", "crossing"], "by the river: right here, or the river")
	await t.step(40)
	await t.shot("v085-where.png")
	Conjure.choose("crossing")
	t.check(Conjure.step() == "element" and Run.conj.items.all(func(o): return o.new), "in the river, every element answers, none tried yet")
	await t.step(30)
	await t.shot("v085-river.png")
	Conjure.choose("water")
	t.check(Conjure.step() == "what" and _ids() == ["crossing", "absorb"], "water: into the river, or out of it: %s" % [_ids()])
	await t.step(20)
	await t.shot("v085-river-water.png")
	Conjure.back()
	Conjure.back()
	t.check(Conjure.step() == "where", "back, and back: the places")
	Conjure.choose("here")
	Conjure.choose("plant")
	Conjure.choose("stalk")
	t.check(Conjure.step() == "spot" and Run.conj.cast < 0, "what stays put asks for its spot")
	Conjure.put(Hearth._place("stalk", 14).get("p", Run.P.position + Vector2(-60, 0)))
	await t.step(150)
	t.check(Hearth.stalks.size() == 1 and Crossing.live.list.is_empty(), "right here: a stalk on the bank, and no bridge")
	# walking away from the river takes it off the ring
	Conjure.press()
	Conjure.choose("crossing")
	Run.P.position += Vector2(-900, 0)
	await t.step(20)
	t.check(not Run.conj.places.has("crossing") and Run.conj.place != "crossing", "walk away, and the river is no longer a choice")
	Conjure.close()
	# a secret stays one until you conjure at it
	await _go("forge2", Vector2.ZERO + Vector2(28.5, 11) * ForgeData.T)
	Save.d.forge.tries = {}
	Conjure.press()
	t.check(Forge.answers("fire", "create") == 0 and not Run.conj.places.has("break"), "the broken channel is not a choice: %s" % [Run.conj.places])
	Conjure.close()
	Run.P.mana = Run.P.max_mana
	t.conjure("fire")
	await t.step(150)
	t.check(Forge.found(0) and Hearth.wisp.is_empty(), "but takes the first conjuring made at it")
	Conjure.press()
	t.check(Run.conj.places.has("break"), "and from then on it is")
	Conjure.close()


## Choosing the spot (v0.87.1): it follows the pointer within reach, never through walls nor onto things.
func _spot() -> void:
	await _go("deep1", Vector2(95, 24) * 48)
	var P := Run.P
	Controls.device = Controls.Device.PAD
	Conjure.open()
	Conjure.choose("earth")
	Conjure.choose("rock")
	t.check(Conjure.step() == "spot" and Run.conj.cast < 0, "a rock asks where")
	Input.action_press("aim_up", 1.0)
	await t.step(5)
	t.check(absf(P.position.distance_to(Run.conj.spot) - HearthData.PLACE_REACH) < 2 and Run.conj.spot.y < P.position.y, "the stick full up: as far as you reach")
	t.check(Run.conj.spot_no == "", "there is room")
	await t.shot("v088-spot.png")
	Input.action_press("aim_up", .6)
	await t.step(5)
	var d: float = P.position.distance_to(Run.conj.spot)
	t.check(d > 90 and d < HearthData.PLACE_REACH - 30, "half way, nearer (%d)" % d)
	Input.action_release("aim_up")
	await t.step(5)
	t.check(absf(P.position.distance_to(Run.conj.spot) - d) < 2, "let go, it stays there")
	Conjure.press()
	t.check(Run.conj.cast >= 0, "the key puts it there")
	var want: Vector2 = Run.conj.spot
	await t.step(150)
	t.check(not Hearth.rock.is_empty() and Hearth.rock.p.distance_to(want) < 1, "and there it is, on the plate from outside it")
	t.check(want.distance_to(Vector2(95, 19) * 48) < DeepData.PLATE_R * 48, "(it is on the plate)")
	# by a wall: no room in the rock, nothing beyond it
	Run.P.position = Vector2(60, 70) * 48
	Conjure.open()
	Conjure.choose("earth")
	Conjure.choose("rock")
	Input.action_press("aim_left", 1.0)
	await t.step(5)
	t.check(Run.conj.spot_no != "", "not inside the wall (%s)" % Run.conj.spot_no)
	await t.shot("v088-spot-no.png")
	var mana: float = P.mana
	Conjure.press()
	await t.step(2)
	t.check(Run.conj.cast < 0 and Conjure.step() == "spot" and P.mana >= mana, "pressing there does nothing, and costs nothing")
	Input.action_release("aim_left")
	t.check(Hearth.no_spot("rock", Vector2(60, 66) * 48) == "", "there is room up the corridor")
	Run.P.position = Vector2(46.8, 48) * 48
	await t.step(2)
	t.check(Hearth.no_spot("rock", Vector2(47.6, 40.6) * 48) in [HearthData.HIDDEN, HearthData.NO_ROOM], "nor past a wall")
	Conjure.back()
	t.check(Conjure.step() == "what", "back: what to conjure")
	Conjure.close()
	Controls.device = Controls.Device.KEYBOARD
	# with the mouse, wherever it is, never on top of you nor out of reach
	Conjure.open()
	Conjure.choose("earth")
	Conjure.choose("rock")
	await t.step(3)
	d = P.position.distance_to(Run.conj.spot)
	t.check(d > HearthData.ROCK_R + P.r and d <= HearthData.PLACE_REACH + 1, "with the mouse, within the same reach (%d)" % d)
	Conjure.close()

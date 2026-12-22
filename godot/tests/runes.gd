extends RefCounted
## v0.69: spell runes. Chests, learning to read them (Brannoc in the tower's hall, Ilsabet for the Circle, Maren's
## pointer), the slots on a spell, and what each of the seven runes does when cast.
## Run one part alone: node tools/godot/test.mjs runes <part>

const PARTS := ["chest", "learn", "errand", "trial", "slots", "inversion", "seeking", "distance", "resonance", "trail", "step", "gemini", "book"]
const ALL := {"can": true, "have": ["inversion", "seeking", "distance", "resonance", "trail", "step", "gemini"], "unread": [], "on": {}, "chests": []}
var t
var main
var P: Player


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	main.world.test_input = {}


## A cleared dungeon floor, every magic at mastery 25 with no milestones picked, all seven runes readable.
func _arena(runes := ALL) -> void:
	await t.from_save("late", "deep2", Vector2(400, 225), {"milestones": null, "runes": runes.duplicate(true)})
	for e in Run.E: e.hp = 0
	await t.step(2)
	P = main.world.player
	P.mana = P.max_mana
	Spells.step_cd = 0


func _foe(at: Vector2, hp := 5000.0) -> Enemy:
	var e: Enemy = main.world.add_creature(Enemy.make("pebble", at, 4, "normal"))
	e.max = hp
	e.hp = hp
	return e


func _slot(el: String, form: String, runes: Array) -> void:
	Save.d.slots[0] = {"el": el, "form": form, "inf": null, "carry": []}
	Save.d.runes.on = {}
	for r in runes: t.check(Runes.inscribe(el, form, r), "inscribe %s on %s %s" % [r, el, form])
	Run.cds[0] = 0
	P.mana = P.max_mana


func _cast(at: Vector2) -> void:
	Run.cds[0] = 0
	P.mana = P.max_mana
	Spells.cast_slot(0, at.x, at.y)


func _chest() -> void:
	await t.from_save("mid", "gallows", Vector2(600, 1110), {})
	await t.step(3)
	t.check(main.world.zone.has_node("Chest_lookout"), "a rune chest stands on the lookout rock")
	t.check(Run.talk_to == "chest:lookout", "standing by it, you can open it")
	await t.shot("v069-chest.png")
	Chests.open("lookout")
	await t.step(2)
	t.check(Runes.unread() == ["seeking"] and not Runes.can(), "a rune you can't read yet")
	t.check(Chests.near(main.world.zone, main.world.player.position) == "", "the chest stays open and empty")


func _learn() -> void:
	await t.from_save("mid", "hub", Vector2.ZERO, {"runes": {"can": false, "have": [], "unread": ["seeking"], "on": {}, "chests": ["lookout"]}})
	var none := func(): pass
	var m := Runes.talk("maren", {"name": "Old Maren", "role": "Teacher", "c": "#fff"}, none, none)
	t.check(m.get("text", "") == tr(RuneData.MAREN), "Old Maren sends you to the tower")
	m.options[0].fn.call()
	t.check(Runes.talk("maren", {"name": "", "role": "", "c": "#fff"}, none, none).is_empty(), "once")
	# the tower's doorkeeper sends for Brannoc, who teaches the Order's own at once
	Save.d.karma = 30.0
	Save.d.guild = {"id": "sun", "contracts": []}
	var porter := {"name": "Doorkeeper", "role": "", "c": "#fff"}
	var p := Runes.talk("porter", porter, none, none)
	t.check(p.get("options", []).size() == 1, "the doorkeeper hears you out")
	p.options[0].fn.call()
	var b := Runes.talk("porter", porter, none, none)
	t.check(b.get("text", "") == tr(RuneData.BRANNOC_TEACH), "Brannoc comes down to the hall and teaches one of the Order")
	b.options[0].fn.call()
	Run.brannoc_down = false
	t.check(Runes.can() and Runes.have() == ["seeking"], "you can inscribe runes, and the one you carried is readable")
	Save.d.guild = {}
	# dark mages learn from Ilsabet, in the Circle
	Save.d.runes = {"can": false, "have": [], "unread": ["step"], "on": {}, "chests": []}
	Save.d.karma = -40.0
	t.check(Runes.talk("porter", porter, none, none).is_empty(), "the Order does not teach a dark mage")
	t.check(Runes.talk("blood_sorcerer", porter, none, none).is_empty(), "nor does Ilsabet, outside the Circle")
	Save.d.guild = {"id": "ash", "contracts": []}
	var il := Runes.talk("blood_sorcerer", porter, none, none)
	t.check(not il.is_empty(), "Ilsabet teaches the Circle's own")


## Not in the Order: Brannoc sends you for his chisels first.
func _errand() -> void:
	await t.from_save("mid", "hub", Vector2.ZERO, {"karma": 5.0, "runes": {"can": false, "have": [], "unread": ["seeking"], "on": {}, "chests": ["lookout"]}})
	var none := func(): pass
	var porter := {"name": "Doorkeeper", "role": "", "c": "#fff"}
	Runes.talk("porter", porter, none, none).options[0].fn.call()
	var b := Runes.talk("porter", porter, none, none)
	t.check(b.get("text", "") == tr(RuneData.BRANNOC_ERRAND), "outside the Order, Brannoc asks for his chisels first")
	b.options[0].fn.call()
	Run.brannoc_down = false
	t.check(Runes._d().errand == "asked" and not Runes.can(), "the errand is open, and you still can't read runes")
	t.check(Runes.talk("porter", porter, none, none).get("text", "") == tr(RuneData.ERRAND_WAIT), "the doorkeeper reminds you")
	var at: Vector2 = RuneTrial.chisels_at()
	await t.from_save("mid", "quarry", at + Vector2(0, 30), {"karma": 5.0, "runes": Save.d.runes.duplicate(true)})
	for e in Run.E: e.hp = 0
	await t.step(3)
	t.check(Run.talk_to == "chisels", "the chisels lie by the quarry camp")
	await t.shot("v070-chisels.png")
	RuneTrial.take_chisels()
	t.check(Runes._d().errand == "found", "you take them")


## The three seals: strike them in the order they light.
func _trial() -> void:
	await t.from_save("mid", "tower0", Vector2(480, 600), {"karma": 5.0, "runes": {"can": false, "have": [], "unread": ["seeking"], "on": {}, "chests": [], "errand": "found"}})
	var none := func(): pass
	var porter := {"name": "Doorkeeper", "role": "", "c": "#fff"}
	t.check(not Guild.standing("sun"), "at karma 5 the Order would not take you")
	Runes.talk("porter", porter, none, none).options[0].fn.call()
	var b := Runes.talk("porter", porter, none, none)
	t.check(b.get("text", "") == tr(RuneData.BRANNOC_TRIAL), "with the chisels back, Brannoc sets his trial")
	b.options[0].fn.call()
	Run.brannoc_down = false
	await t.step(30)
	await t.shot("v070-seals.png")
	var seals: Array = RuneTrial.state.seals
	var order: Array = RuneTrial.state.order
	# a wrong seal first ends it
	await t.step(int(RuneData.SEAL_SHOW * 3.6 * 60))
	t.check(RuneTrial.state.phase == "go", "after showing the order, it is your turn")
	Combat.hit_enemy(seals[order[1]], 10, "fire", Rules.mods_for("fire", "ball"), {})
	t.check(RuneTrial.state.is_empty() and not Runes.can(), "a seal out of order ends the trial")
	# again, with spells this time
	RuneTrial.start()
	seals = RuneTrial.state.seals
	order = RuneTrial.state.order
	await t.step(int(RuneData.SEAL_SHOW * 3.6 * 60))
	var P2: Player = main.world.player
	Save.d.slots[0] = {"el": "fire", "form": "ball", "inf": null, "carry": []}
	for i in order:
		Run.cds[0] = 0
		P2.mana = P2.max_mana
		Spells.cast_slot(0, seals[i].x, seals[i].y)
		await t.step(40)
	t.check(Runes.can() and Runes.proven(), "struck in order with fire balls: you can inscribe runes, and you are proven")
	t.check(not Guild.standing("sun"), "karma 5 is still too low, even proven")
	Save.d.karma = 12.0
	t.check(Guild.standing("sun"), "proven, the Order takes you at karma 12 (it asks 10 instead of 20)")


func _slots() -> void:
	await _arena()
	t.check(Runes.slots("ball") == 1, "one rune slot on a spell at form mastery 25")
	t.check(Runes.inscribe("fire", "ball", "seeking"), "inscribe Seeking on the fire ball")
	t.check(not Runes.inscribe("fire", "ball", "trail"), "a second needs a second slot")
	t.check(not Runes.fits("step", "nova"), "Step does not fit a nova")
	t.check(Runes.inscribe("water", "chain", "seeking") and Runes.on("fire", "ball").is_empty(), "a rune moves from one spell to another")
	Save.d.xp.ball = Rules.xp_for_level("ball", 30) + 1
	Rules.invalidate()
	t.check(Runes.slots("ball") == 2, "a second slot at form mastery 30")


func _inversion() -> void:
	await _arena()
	_slot("lightning", "ball", [])
	_cast(P.position + Vector2(300, 0))
	var fast: float = absf(Run.PR[-1].vx)
	Run.PR.clear()
	_slot("lightning", "ball", ["inversion"])
	_cast(P.position + Vector2(300, 0))
	var slow: float = absf(Run.PR[-1].vx)
	t.check(slow < fast * .6, "Inversion: lightning becomes slow (%d from %d)" % [slow, fast])
	Run.PR.clear()
	_slot("earth", "ball", [])
	_cast(P.position + Vector2(300, 0))
	var heavy: float = absf(Run.PR[-1].vx)
	Run.PR.clear()
	_slot("earth", "ball", ["inversion"])
	_cast(P.position + Vector2(300, 0))
	t.check(absf(Run.PR[-1].vx) > heavy * 1.8, "and earth very fast")


func _seeking() -> void:
	await _arena()
	var e := _foe(P.position + Vector2(260, 90))
	_slot("fire", "lance", ["seeking"])
	_cast(P.position + Vector2(300, 0))
	await t.step(30)
	t.check(e.hp < e.max, "Seeking: a lance aimed beside an enemy bends to it")
	_slot("fire", "ball", ["seeking"])
	e.hp = e.max
	_cast(P.position + Vector2(300, -120))
	await t.step(60)
	t.check(e.hp < e.max, "and a ball turns toward it")


func _distance() -> void:
	await _arena()
	var e := _foe(P.position + Vector2(330, 0))
	_slot("fire", "nova", ["distance"])
	_cast(e.position)
	await t.step(40)
	t.check(e.hp < e.max, "Distance: a nova where you aim reaches an enemy far beyond its ring")
	await t.shot("v069-distance.png")


func _resonance() -> void:
	await _arena()
	var e := _foe(P.position + Vector2(200, 0))
	_slot("steel", "lance", [])
	var plain := Spells.cooldown_of("steel", "lance")
	_slot("steel", "lance", ["resonance"])
	_cast(e.position)
	await t.step(30)
	var one := e.max - e.hp
	await t.step(70)
	var two := e.max - e.hp - one
	t.check(one > 0 and two > one * .3 and two < one * .7, "Resonance: it sounds again at half strength (%d, then %d)" % [one, two])
	t.near(Spells.cooldown_of("steel", "lance"), plain * RuneData.ECHO_CD, .01, "with a cooldown 50% longer")


func _trail() -> void:
	await _arena()
	_foe(P.position + Vector2(220, 0))
	_slot("fire", "ball", ["trail"])
	_cast(P.position + Vector2(220, 0))
	await t.step(40)
	t.check(Run.ZN.any(func(z): return z.kind == "embers"), "Trail: a fire ball leaves embers where it lands")
	await t.shot("v069-trail.png")
	_slot("earth", "lance", ["trail"])
	_cast(P.position + Vector2(0, 200))
	await t.step(50)
	t.check(Run.ZN.any(func(z): return z.kind == "mud"), "an earth lance leaves mud at its tip")


func _step() -> void:
	await _arena()
	var from := P.position
	var e := _foe(from + Vector2(260, 0))
	_slot("wind", "ball", ["step"])
	_cast(e.position)
	await t.step(60)
	t.check(P.position.distance_to(from) > 180, "Step: you go where the ball landed (%d units)" % P.position.distance_to(from))
	var at := P.position
	Spells.step_cd = 0
	_cast(at + Vector2(0, 250))
	await t.step(60)
	t.check(P.position.distance_to(at) < 5, "a ball that hits nothing does not take you")
	var e2 := _foe(at + Vector2(-250, 0))
	Spells.step_cd = 1
	_cast(e2.position)
	await t.step(60)
	t.check(P.position.distance_to(at) < 5, "not again within 3 seconds")
	Spells.step_cd = 0
	_slot("earth", "trap", ["step"])
	_cast(e2.position)
	await t.step(120)
	t.check(P.position.distance_to(e2.position) < 80, "a trap takes you when it bursts on someone")


func _gemini() -> void:
	await _arena()
	_slot("fire", "ball", ["gemini"])
	_cast(P.position + Vector2(300, 0))
	t.check(Run.PR.filter(func(p): return p.team == "player").size() == 2, "Gemini: two balls at once")
	t.check(absf(Run.PR[0].vy - Run.PR[1].vy) > 50, "in a V")
	Run.PR.clear()
	_slot("fire", "trap", ["gemini"])
	_cast(P.position + Vector2(200, 0))
	t.check(Run.TR.size() == 2, "two traps side by side")
	await t.shot("v069-gemini.png")


func _book() -> void:
	await _arena()
	_slot("fire", "ball", ["seeking"])
	Save.d.xp.ball = Rules.xp_for_level("ball", 30) + 1
	Rules.invalidate()
	Runes.inscribe("fire", "ball", "trail")
	main.book.open_section("spells")
	await t.step(10)
	for sc in main.book.find_children("*", "ScrollContainer", true, false): sc.scroll_vertical = 100000
	await t.step(5)
	await t.shot("v069-book.png")
	t._close_book()

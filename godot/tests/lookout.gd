extends RefCounted
## The Galecrag's lookout (v0.150): you get to it, look to the sides and through the glass, and what you see is your game's.
## node tools/godot/test.mjs lookout <part>

const PARTS := ["enter", "glass", "mouse", "words", "looks", "states", "after", "isle", "sides"]
const T := 48.0
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part):
		print("   -- %s" % part)
		await call("_" + part)


func _in(extra := {}, spy := true) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	GaleSecrets.rehearse(t.main.world, "post")
	for k in extra: Save.d[k] = extra[k]
	if spy: Artifacts.give("spy")
	await t.step(5)
	for e in Run.E.duplicate(): if e.trouble == "": e.hp = 0
	Run.fight = 0.0
	Run.P.drop = {}
	Run.P.position = GaleSecrets.post([-.4, .8])
	await t.step(20)


func _open(extra := {}, left := 690.0) -> FrontScene:
	await _in(extra)
	t.main.front.open("lookout")
	await t.step(30)
	var s: FrontScene = t.main.front.scene
	s.left = left
	return s


func _enter() -> void:
	await _in({}, false)
	t.check(Run.talk_to == "gale:look", "by the rail you can look out (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	var s = t.main.front.scene
	t.check(s != null and t.main.front.visible, "it opens")
	t.check(s.hints().is_empty() and not s.press(), "with no spyglass, only your eyes")
	Input.action_press("move_right")
	await t.step(60)
	Input.action_release("move_right")
	t.check(s.left > 1000, "you look to the right (%d)" % s.left)
	Input.action_press("move_right")
	await t.step(200)
	Input.action_release("move_right")
	t.check(is_equal_approx(s.left, s.WIDE - 1920), "as far as it goes (%d)" % s.left)
	await t.tap("book")
	await t.step(5)
	t.check(not t.main.front.visible and Run.mode == "play", "and step back")


func _glass() -> void:
	var s = await _open()
	await t.tap("interact")
	await t.step(30)
	t.check(s.up and s._k >= 1, "the glass is up")
	s.aim = Vector2(1650 - s.left, 850)
	await t.step(80)
	t.check(s._said == LookoutWords.HUB, "resting on Hollowmere says so (%s)" % s._said)
	await t.shot("lookout-glass.png")
	Input.action_press("move_left")
	await t.step(240)
	Input.action_release("move_left")
	t.check(s.left < 60 and s.aim.x < 700, "with it up you go all the way (%d)" % s.left)
	await t.tap("book")
	await t.step(30)
	t.check(not s.up and t.main.front.visible, "back lowers it first")
	await t.tap("book")
	await t.step(5)
	t.check(not t.main.front.visible, "and then leaves")


func _mouse() -> void:
	var s = await _open()
	await t.tap("interact")
	await t.step(25)
	t.main.front._mouse = t.main.front.on_screen(Vector2(1200, 700))
	await t.step(60)
	t.check(s.aim.distance_to(Vector2(1200, 700)) < 12, "the glass goes where the mouse is (%s)" % s.aim)


func _words() -> void:
	await _in({"seals": []})
	var L = load("res://ui/front_lookout.gd")
	var empty := []
	for id in L.SPOTS.keys() + ["calma"]: if L.words(id) == "": empty.append(id)
	t.check(empty.is_empty(), "every place has words (%s)" % [empty])
	t.check(L.words("light") == LookoutWords.LIGHT_OUT and L.words("lava") == LookoutWords.LAVA, "as it all begins")
	Save.d.beacon = {"state": "done", "end": "out", "el": "frost"}
	Save.d.porter = {"shut": true}
	Save.d.spill = {"end": "farm"}
	Save.d.witch = {"state": "done", "end": "dead"}
	Save.d.surge = {"state": "done", "houses": 2}
	t.check(L.words("light") == LookoutWords.LIGHT and L.words("lava") == LookoutWords.LAVA_COLD and L.words("farm") == LookoutWords.FARM_GONE and L.words("camp") == LookoutWords.CAMP and L.words("halla") == LookoutWords.HALLA_BURNT and L.words("stilts") == LookoutWords.STILTS_LESS, "and as you left it")
	Save.d.drop = {"state": "done", "told": "all"}
	t.check(L.words("rime") == LookoutWords.RIME_ALIVE, "you know who is in the ice")
	Save.d.erase("props")
	Props._d().merge({"state": "done", "up": PropsData.ASKED.duplicate()}, true)
	t.check(L.words("rime") == LookoutWords.RIME_UP, "and that they have moved up")
	for c in Chests.all(): if c.get("zone", "") == "quarry": Runes._d().chests.append(c.id)
	Save.d.hill = {"home": false, "split": true, "chest": true}
	t.check(Hermit.secret_in("quarry"), "the ring can still open")
	Save.d.sill = {"state": "done", "how": "quiet"}
	t.check(Sill.broken() and not Hermit.secret_in("quarry"), "with one of them taken, the shell keeps quiet")


func _looks() -> void:
	var s = await _open()
	await t.step(20)
	await t.shot("lookout-start.png")
	s.left = 0.0
	await t.step(10)
	await t.shot("lookout-left.png")
	s.left = 1880.0
	await t.step(10)
	await t.shot("lookout-right.png")
	Props._d().merge({"state": "done", "up": PropsData.ASKED.duplicate()}, true)
	await t.step(60)
	await t.shot("lookout-right-up.png")


func _states() -> void:
	var s = await _open({"beacon": {"state": "done", "end": "out", "el": "frost"}, "porter": {"shut": true}, "spill": {"end": "farm"}, "witch": {"state": "done", "end": "dead"}, "surge": {"state": "done", "houses": 2}, "reeds": {"state": "done", "burnt": true}, "colossus": {"state": "done"}}, 1880.0)
	await t.step(20)
	await t.shot("lookout-marsh.png")
	s.left = 300.0
	s.up = true
	s.aim = Vector2(400, 780)
	await t.step(40)
	await t.shot("lookout-quarry.png")


func _after() -> void:
	var s = await _open({"storm": {"state": "done", "end": "late", "flown": true, "roofs": [1, 2, 4, 5, 6]}, "played": SkiesData.ZONES.hub + 60 + SkiesData.ROUND * 3})
	await t.step(20)
	t.check(Skies.how() == "late" and s._raining("hub") > .9 and s._raining("cinder") == 0, "it is raining on Hollowmere, and nowhere else")
	await t.shot("lookout-rain.png")
	s.up = true
	s.aim = Vector2(560, 960)
	await t.step(40)
	await t.shot("lookout-calma.png")


func _isle() -> void:
	load("res://ui/front_lookout.gd").force_isle = true
	var s = await _open()
	s.t = 30.0
	await t.step(3)
	await t.shot("lookout-isle.png")
	s.up = true
	s.aim = Vector2(660 + 150 + 180 - s.left * s.SKY, 300)
	await t.step(40)
	await t.shot("lookout-isle2.png")
	t.check(s._said != "" and s._said == LookoutWords.FIRST, "nothing is said of it")
	t.check(GaleSecrets._of("isle", false), "but the game knows you have seen it")
	load("res://ui/front_lookout.gd").force_isle = false


func _sides() -> void:
	var s = await _open({}, 0.0)
	s.up = true
	s.aim = Vector2(270, 700)
	await t.step(80)
	await t.shot("lookout-prints.png")
	t.check(s._said == LookoutWords.FIRST, "nor of the hollows by the road")

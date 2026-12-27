extends RefCounted
## The Galecrag's last four secrets and Osk's spyglass (v0.148). One part: node tools/godot/test.mjs gale_secrets <part>

var t
const T := 48.0
const PARTS := ["post", "climb", "spy", "leap", "norun", "east", "sold", "rope", "blow", "pole", "carter", "two", "sit", "talk", "panel", "pics"]
var D = GaleSecretData


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(what: String) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	GaleSecrets.rehearse(t.main.world, what)
	await t.step(25)
	_calm()


func _calm() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


## No gust for a while; or one at its height where you stand.
func _still() -> void: Peaks.w.t = PeaksData.EVERY * 4 + Run.P.position.distance_to(Peaks.w.nest) / PeaksData.SPEED
func _gust(k := .45) -> void: Peaks.w.t = PeaksData.EVERY * 5 - PeaksData.BLOW * (1 - k) + Run.P.position.distance_to(Peaks.w.nest) / PeaksData.SPEED


func _post() -> void:
	await _in("post")
	_still()
	t.check(Heights.level(Run.zone, GaleSecrets.post([0, 0])) == 6, "the hut has a floor")
	t.main.world.test_input = {"move": Vector2(-.05, 1)}
	for i in 300:
		await t.step(1)
		if GaleSecrets.inside(Run.P.position): break
	t.main.world.test_input = {}
	await t.step(40)
	t.check(GaleSecrets.inside(Run.P.position) and Run.P.drop.is_empty(), "pushing over the edge you drop into it %s" % [Run.P.position / T])
	t.check(Run.P.hp >= Run.P.max * .95, "and it doesn't hurt")
	t.check(Save.d.gale.post and GaleSecrets.w.roof < .1, "its roof lets you see in")
	await t.shot("gale_post.png")
	# the rails hold you, and in a gust too
	for u in [Vector2(1, 1), Vector2(-1, 1), Vector2(0, 1)]:
		_gust(.2)
		t.main.world.test_input = {"move": u}
		await t.step(90)
		t.check(GaleSecrets.inside(Run.P.position) and Run.P.drop.is_empty(), "the rails hold %s %s" % [u, Run.P.position / T])
	t.main.world.test_input = {}
	for k in ["book", "glass", "horn", "up"]:
		var q: Array = {"book": D.BOOK, "glass": D.GLASS, "horn": D.HORN, "up": D.IRONS}[k]
		var p := GaleSecrets.post(q)
		var got := false
		for i in 12:
			var s := p + Vector2.from_angle(TAU * i / 12) * 26
			if GaleSecrets.inside(s) and not Run.zone.bad_step(s, 12) and GaleSecrets.near(s) == "gale:" + k: got = true
		t.check(got, "you can get to the " + k)


func _climb() -> void:
	await _in("post")
	_still()
	Run.P.position = GaleSecrets.post([-.7, -.6])
	await t.step(3)
	t.check(Run.talk_to == "gale:up", "the irons (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(50)
	t.check(Heights.level(Run.zone, Run.P.position) == 7 and Run.P.drop.is_empty(), "back up on the snow %s" % [Run.P.position / T])
	Run.P.position = GaleSecrets.post([.45, .1])
	await t.step(3)
	t.check(Run.talk_to == "gale:book", "the notebook (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(20)
	await t.shot("gale_book.png")
	t.check(Run.mode == "menu" and Rumours.known("post") and Rumours.settled("post"), "read")
	t.main.paper.close()


func _spy() -> void:
	await _in("post")
	_still()
	for id in Save.d.get("artifacts", {}).get("worn", []).duplicate(): Artifacts.hang(id, false)
	Artifacts.give("spy")
	Artifacts.hang("spy")
	var at := Run.P.position
	Artifacts.use()
	t.check(not Artifacts.spying.is_empty(), "up to your eye")
	t.main.world.test_input = {"move": Vector2(1, 0)}
	await t.step(60)
	t.check(Run.P.position.distance_to(at) < 30 and Artifacts.peered().x > 900, "the view goes and you stay (%s)" % [Artifacts.peered()])
	await t.shot("gale_spy.png")
	await t.step(200)
	t.check(Artifacts.peered().length() <= ArtifactData.SPY_FAR + ArtifactData.SPY_MORE * 7 + 5, "so far and no more %s" % [Artifacts.peered()])
	t.main.world.test_input = {}
	Artifacts.use()
	t.check(Artifacts.spying.is_empty() and Artifacts.peered() == Vector2.ZERO, "and down")
	Run.P.position = Vector2(120, 190) * T
	await t.step(5)
	Artifacts.use()
	t.check(Artifacts.spying.is_empty(), "not from the meadow")


func _leap() -> void:
	await _in("hawks")
	Run.P.position = Vector2(89.3, 44.6) * T
	_gust(.3)
	t.main.world.test_input = {"move": Vector2(0, 1), "dash": true}
	await t.step(3)
	t.main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(12)
	await t.shot("gale_leap.png")
	await t.step(80)
	t.main.world.test_input = {}
	t.check(Run.P.drop.is_empty() and Run.P.position.distance_to(GaleSecrets.sq(D.HAWK)) < 3.4 * T, "a dash with the gust behind you %s" % [Run.P.position / T])
	await t.step(20)
	await t.shot("gale_hawk.png")
	for id in ["hawks", "nest"]: t.check(Run.zone.has_node("Chest_" + id), "there: " + id)
	Chests.open("hawks")
	t.check(Runes.unread().has("seeking") or Runes.have().has("seeking"), "the rune of Seeking")


func _norun() -> void:
	await _in("hawks")
	Run.P.position = Vector2(89.3, 44.6) * T
	_still()
	t.main.world.test_input = {"move": Vector2(0, 1), "dash": true}
	await t.step(3)
	t.main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(30)
	t.check(not Run.P.drop.is_empty(), "without the gust you fall")
	t.main.world.test_input = {}


func _east() -> void:
	await _in("hawks")
	Skies.rehearse(t.main.world, "calma")
	await t.step(20)
	_calm()
	Run.P.position = Vector2(75.6, 58) * T
	await t.step(2)
	t.main.world.test_input = {"move": Vector2(1, 0), "dash": true}
	await t.step(3)
	t.main.world.test_input = {"move": Vector2(1, 0)}
	await t.step(80)
	t.main.world.test_input = {}
	t.check(Skies.flown() and Run.P.position.distance_to(GaleSecrets.sq(D.HAWK)) < 3.6 * T, "once she has flown, east from the last crag %s" % [Run.P.position / T])


func _sold() -> void:
	await _in("hawks")
	Nest.rehearse(t.main.world, "still")
	await t.step(20)
	_calm()
	for from in [[89.3, 44.6, 0, 1], [75.6, 58, 1, 0]]:
		Run.P.position = Vector2(from[0], from[1]) * T
		Run.P.drop = {}
		Run.P.dash_cd = 0
		await t.step(2)
		t.main.world.test_input = {"move": Vector2(from[2], from[3]), "dash": true}
		await t.step(3)
		t.main.world.test_input = {"move": Vector2(from[2], from[3])}
		await t.step(30)
		t.check(not Run.P.drop.is_empty(), "with no wind, never again %s" % [from])
		t.main.world.test_input = {}
		await t.step(100)


func _rope() -> void:
	await _in("hawks")
	Run.P.position = GaleSecrets.sq(D.ROPE[0]) + Vector2(20, -10)
	await t.step(3)
	t.check(Run.talk_to == "gale:rope", "the rope (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(100)
	t.check(Run.P.drop.is_empty() and Heights.level(Run.zone, Run.P.position) == 6 and Run.P.position.y > 65 * T, "down to the village %s" % [Run.P.position / T])
	t.check(not Run.zone.bad_step(Run.P.position, 12), "on firm ground")


func _hits(el: String, form := "ball") -> void:
	var e: Enemy = GaleSecrets.w.hits[1]
	Combat.hit_enemy(e, 10, el, {"form": form})


func _blow() -> void:
	await _in("snow")
	_still()
	await t.shot("gale_snow.png")
	t.check(not Chests.near(Run.zone, Vector2(4925, 260)) == "chest", "nothing to be seen")
	t.check(Run.zone.bad_step(Vector2(100, 7) * T, 12), "the way is shut")
	_hits("water")
	await t.step(5)
	t.check(GaleSecrets.w.crack < 0, "water does nothing")
	_hits("fire")
	await t.step(30)
	await t.shot("gale_cracks.png")
	await t.step(75)
	await t.shot("gale_goes.png")
	await t.step(110)
	t.check(GaleSecrets._of("snow") == "down" and Run.zone.has_node("Chest_carter"), "a hard blow sends it over")
	t.check(not Run.zone.bad_step(Vector2(101.6, 5.6) * T, 12), "and there is room under it")
	Run.P.position = Vector2(99.6, 11.4) * T
	await t.step(20)
	await t.shot("gale_cart.png")


func _pole() -> void:
	await _in("snow")
	_still()
	Run.P.position = GaleSecrets.sq(D.POLE) + Vector2(0, 40)
	await t.step(3)
	t.check(Run.talk_to == "gale:pole", "the post")
	Input.action_press("interact")
	await t.step(int(D.PULL_FOR * 60) + 8)
	Input.action_release("interact")
	t.check(GaleSecrets._of("snow") == "loose" and GaleSecrets.w.crack < 0, "out, and it stays")
	_gust(.1)
	await t.step(200)
	t.check(GaleSecrets._of("snow") == "down", "until the next gust")



func _carter() -> void:
	await _in("snow")
	_still()
	GaleSecrets.loosen(Vector2.ZERO)
	await t.step(190)
	Run.P.position = GaleSecrets.sq(D.CARTER) + Vector2(0, 66)
	await t.step(3)
	t.check(Run.talk_to == "gale:carter", "he is there (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(15)
	await t.shot("gale_note.png")
	t.check(Run.mode == "menu" and Rumours.settled("halfpaid"), "what he carried")
	t.main.paper.close()


func _two() -> void:
	await _in("two")
	_still()
	await t.step(40)
	t.check(GaleSecrets.hers() != Vector2.ZERO, "hers falls on the cloud")
	t.check(GaleSecrets.w.seen, "and you see two")
	await t.step(240)
	await t.shot("gale_two.png")


func _sit() -> void:
	await _in("mage")
	_still()
	await t.step(5)
	await t.shot("gale_lump.png")
	Run.P.position = GaleSecrets.sq(D.MAGE) + Vector2(10, 60)
	await t.step(3)
	t.check(Run.talk_to == "gale:brush", "something under the snow (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(70)
	var was := Rules.level_of("wind")
	t.check(Run.talk_to == "gale:sit", "a woman of stone")
	await t.tap("interact")
	await t.step(200)
	await t.shot("gale_sit.png")
	await t.step(400)
	t.check(Rules.level_of("wind") == was + 1, "one level of wind (%d, %d)" % [was, Rules.level_of("wind")])
	await t.tap("interact")
	await t.step(320)
	t.check(Rules.level_of("wind") == was + 1 and not GaleSecrets.glancing(), "once")


func _talk() -> void:
	await _in("post")
	var close := func(): pass
	GaleSecrets._d().book = true
	var o: Array = Quests.talk("dagny", close, close).options.filter(func(x): return x.label == tr(GaleSecretWords.Q_POST))
	t.check(o.size() == 1, "Dagny can be asked about him")
	o[0].fn.call()
	t.check(Run.dialog_next.text == tr(GaleSecretWords.DAGNY[0]), "Osk")
	GaleSecrets._d().mirrors = "got"
	var had: int = Save.d.get("coins", 0)
	t.check(GaleSecrets.talk("odo", Quests._npc("odo"), close, close).get("text", "") == tr(GaleSecretWords.ODO), "it was the hawks!")
	t.check(GaleSecrets._of("mirrors") == "given", "once")


func _panel() -> void:
	for what in ["post", "hawks", "snow", "two", "mage"]:
		await _in(what)
		t.check(not Run.zone.bad_step(Run.P.position, 10) and not Heights.in_void(Run.zone, Run.P.position), "the panel: " + what)


func _pics() -> void:
	await _in("post")
	_still()
	Run.P.position = Vector2(44.4, 44.0) * T
	await t.step(20)
	await t.shot("gale_roof.png")

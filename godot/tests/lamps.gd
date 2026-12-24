extends RefCounted
## The capital's first quest (v0.96): the night, a lamp for any element, the trails, the boy, the court and what comes
## up through its grate, and what is left afterwards. One part alone: node tools/godot/test.mjs lamps <part>

const T := 48.0
const PARTS := ["night", "elements", "boy", "court", "gulp", "after", "speed"]
const WALL := Vector2(39.56, 30.72)
const HIGH := Vector2(100.61, 48.43)
const WICKS := Vector2(60.12, 45.58)
const IN_COURT := Vector2(74.6, 38.4)                  # near enough to the grate to call them up
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
			t.main.dialog.close()


func _go(at: Vector2, lamps := {}, extra := {}) -> void:
	Conjure.close()
	t.main.world.test_input = {}
	var q := {"q1": {"state": "done", "n": 12}}
	if lamps.get("state", "") == "night": q.lamps = {"state": "active", "n": lamps.get("trails", {}).size()}
	await t.from_save("late", "capgate", at * T, {"lamps": lamps, "notes": [], "quests": q, "pinned": q.keys(), "word": [], "karma": 0.0}.merged(extra, true))
	await t.step(4)
	Run.banner.t = 0.0
	Run.fade = 0.0


func _i(at: Vector2) -> int: return Lamps._find([at.x, at.y])
func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)


func _light(at: Vector2, el: String) -> void:
	t.teleport(at * T + Vector2(40, 60))
	await t.step(2)
	Run.P.mana = Run.P.max_mana
	t.conjure(el, "create", "lamp")
	await t.step(100)


func _night() -> void:
	await _go(Vector2(61, 47.5))
	t.check(not Lamps.night(), "by day there is light")
	await _light(WICKS, "fire")
	t.check(Lamps.burns(_i(WICKS)) == "fire", "a dead lamp takes light by day, too")
	await t.step(220)
	t.check(Lamps.burns(_i(WICKS)) == "" and Save.d.lamps.trails.is_empty(), "and loses it, with no trail to see")
	t.main.dialog.open("lamplighter")
	await _choose(0)
	await t.step(30)
	t.check(Lamps.night() and Save.d.quests.lamps.state == "active", "Old Wick keeps you till dark, and the quest begins")
	t.check(ZoneMarks.gone("town_baker") and not ZoneMarks.gone("urchin"), "the baker is in bed, the boy holds the ladder")
	t.check(ZoneMarks.gone("lamp_ash"), "nobody from the Circle for someone who isn't in it")
	t.check(Lamps.step() == "first", "the first step: his lamp")
	t.teleport(Vector2(61.5, 48) * T)
	await t.step(300)
	await t.shot("lamps-night.png")
	await _light(WICKS, "fire")
	await t.shot("lamps-lit.png")
	await t.step(150)
	await t.shot("lamps-run.png")
	await t.step(200)
	t.check(Lamps.trails().size() == 1 and Lamps.step() == "more" and Save.d.quests.lamps.n == 1, "its light runs off, and the trail counts")
	t.check(not Lamps.path(_i(WICKS)).is_empty(), "it is seen between the houses (%d points)" % Lamps.path(_i(WICKS)).size())
	t.main.dialog.open("lamplighter")
	await _choose(1)
	await t.step(5)
	t.check(not Lamps.night() and Save.d.lamps.state == "off" and Run.E.is_empty(), "it can be left for another night")
	t.main.dialog.open("lamplighter")
	await _choose(0)
	await t.step(5)
	t.check(Lamps.night() and Lamps.trails().size() == 1, "and taken up where it was")


func _elements() -> void:
	# the ten of them, each with its own way of running
	var P := WALL
	for el in TroubleData.WHEEL:
		await _go(P + Vector2(-2.5, 1.5), {"state": "night", "nit": "free"})
		await _light(P, el)
		var i := _i(P)
		t.check(Lamps.burns(i) == el, "%s lights it" % el)
		var left := 700
		while Lamps.trails().is_empty() and left > 0:
			left -= 1
			await t.step(1)
			if Lamps.w.runs.size() and Lamps.w.runs[0].d > 330 and not Lamps.w.said.has("shot"):
				Lamps.w.said.shot = true
				t.teleport(P * T + Vector2(-150, 120))
				await t.step(1)
				await t.shot("lamps-el-%s.png" % el)
		t.check(left > 0, "%s: its light has run (%d frames)" % [el, 700 - left])
	# a spell does it as well
	await _go(P + Vector2(-3, 1), {"state": "night", "nit": "free"})
	Save.d.slots[0] = {"el": "lightning", "form": "orb"}
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": P * T}
	await t.step(5)
	t.main.world.test_input = {}
	await t.step(50)
	t.check(Lamps.burns(_i(P)) == "lightning", "a spell thrown at it lights it as well (%s)" % Lamps.burns(_i(P)))


func _boy() -> void:
	for what in ["free", "held", "accused"]:
		await _go(HIGH + Vector2(1.5, 1), {"state": "night", "trails": {"15": "fire"}})
		await _light(HIGH, "wind")
		var left := 500
		while Save.d.lamps.nit != "asked" and left > 0:
			left -= 1
			await t.step(1)
		t.check(left > 0, "at the second trail the guard comes with the boy")
		await t.step(60)
		if what == "free": await t.shot("lamps-guard.png")
		left = 200
		while not t.main.dialog.visible and left > 0:
			left -= 1
			await t.step(1)
		t.check(t.main.dialog.visible, "and asks you")
		if what == "free":
			await t.get_tree().create_timer(1.6).timeout
			await t.shot("lamps-ask.png")
		var karma: float = Save.d.karma
		await _choose(["free", "held", "accused"].find(what))
		t.check(Save.d.lamps.nit == what and signf(Save.d.karma - karma) == signf(LampData.KARMA[what]), "%s: karma %+.0f" % [what, Save.d.karma - karma])
		t.main.dialog.close()
		await t.step(640)
		var where := ZoneMarks.where(Quests._npc("urchin")) / T
		t.check((where.distance_to(Vector2(25.02, 58.16)) < 3) == (what != "free"), "%s: he is at %s" % [what, where])
		t.check(not Run.zone.bad_step(where * T, 8), "with room to stand")
	Save.d.guild = {"id": "sun", "rank": 0}
	Save.d.lamps.nit = "held"
	t.check(Lamps.talk("gate_sergeant", Quests._npc("gate_sergeant"), func(): pass, func(): pass).options.size() == 2, "the Order can vouch for him")


const TRAILS := {"15": "fire", "10": "frost", "26": "plant"}

func _court() -> void:
	await _go(Vector2(69.87, 48.57), {"state": "night", "trails": TRAILS.duplicate(), "nit": "free"})
	t.check(Lamps.step() == "door", "the boy has told you of the door")
	# in through the house, out of the back door
	for d in Settle.doors: if d.home == "pass" and not d.open: d.turn(true)
	t.teleport(Settle.doors.filter(func(d): return d.home == "pass")[1].step())
	await t.step(20)
	t.check(Lamps.w.said.has("hum") and not Lamps.fighting(), "the grate hums as you come into the court")
	await t.shot("lamps-court.png")
	t.check(Run.safe(), "it is still safe")
	t.teleport(IN_COURT * T)
	await t.step(5)
	t.check(Lamps.fighting() and not Run.safe(), "nearer, they come up")
	await t.step(330)
	t.check(Lamps.w.fight.all.size() == LampData.WAVES[0], "four of them (%d)" % Lamps.w.fight.all.size())
	Run.P.hp = Run.P.max
	Run.P.iframes = 60.0
	await t.shot("lamps-sips.png")
	var i := _i(Vector2(79.48, 40.7))
	Lamps.light(i, "frost")
	await t.step(170)
	var drink: Array = Lamps.w.fight.all.filter(func(e): return e.drinking == i)
	t.check(drink.size() >= 3, "a lamp draws them away from you (%d drinking)" % drink.size())
	if drink.size(): t.near(Combat.taken_mult(drink[0], true), LampData.DRINKING, .01, "and they take twice as much while they drink")
	await t.shot("lamps-drink.png")
	var left := 900
	while Lamps.burns(i) != "" and left > 0:
		left -= 1
		await t.step(1)
	t.check(left > 0, "they drink it dry")
	t.check(Lamps.w.fight.all.all(func(e): return e.drank == "frost" and e.def.attacks[0].el == "frost"), "and take its element")
	t.check(LampData.FOES.sip.attacks[0].el == "water", "(the table is untouched)")
	t.check(not Lamps._takes(i), "it takes no light while it is cold")
	# leaving sends them down
	t.teleport(Vector2(69.61, 49.54) * T)
	await t.step(400)
	t.check(not Lamps.fighting() and Run.E.all(func(e): return e.trouble != ""), "leave the court, and they sink back")
	# falling there
	t.teleport(IN_COURT * T)
	await t.step(20)
	Run.P.iframes = 0.0
	Run.P.hp = -50
	await t.step(2)
	t.check(Run.mode == "dead", "you fall")
	while Run.mode == "dead" and Run.dead_t > -5: await t.step(1)
	await t.step(5)
	t.check(Run.zone.id == "capgate" and Run.P.position.distance_to(Settle.home_of("inn").step()) < 60 and Lamps.night(), "if you fall, you wake at the inn, the same night")
	t.check(not Run.zone.bad_step(Run.P.position, 12), "on your feet")


func _gulp() -> void:
	await _go(IN_COURT, {"state": "night", "trails": TRAILS.duplicate(), "nit": "free"}, {"guild": {"id": "ash", "rank": 0}})
	Run.P.iframes = 600.0
	t.check(not ZoneMarks.gone("lamp_ash"), "one of the Circle waits there for its own")
	var left := 4000
	var big: Enemy = null
	while left > 0 and not Save.d.lamps.out:
		left -= 1
		await t.step(1)
		for e in Lamps.w.fight.get("all", []):
			if not is_instance_valid(e) or e.fade < 1 or e.hp <= 0: continue
			if e.def.id == "sip": e.hp = 0
			elif big == null:
				big = e
				t.near(Combat.taken_mult(e, true), LampData.GULP_SHUT, .01, "the Great Gulp takes half")
				Lamps.light(_i(Vector2(71.84, 37.15)), "lightning")
				await t.step(200)
				await t.shot("lamps-gulp.png")
				var rings := 0
				var wait := 600
				while rings == 0 and wait > 0:
					wait -= 1
					await t.step(1)
					rings = Run.TE.filter(func(q): return q.get("sip", false)).size()
				t.check(rings == 1 and big.drank == "lightning", "it drinks the lamp, and bursts with it")
				big.hp = 0
	t.check(Save.d.lamps.out and Lamps.step() == "look", "all down: look under the grate")
	t.teleport(Lamps.grate() + Vector2(0, 50))
	await t.step(5)
	t.check(Run.talk_to == "lamps:grate", "the button is for the grate")
	await t.tap("interact")
	await t.get_tree().create_timer(1.4).timeout
	await t.shot("lamps-grate.png")
	await _choose(0)
	t.main.dialog.close()
	await t.step(30)
	await t.shot("lamps-wave.png")
	await t.step(400)
	t.check(Save.d.quests.lamps.state == "ready" and range(Lamps.w.at.size()).all(func(i): return Lamps.burns(i) != ""), "the pipe found, every lamp burns again")
	t.check(Lamps.burns(_i(WICKS)) != "", "Wick's too")
	t.check(Save.d.beasts.has("gulp") and Save.d.beasts.gulp.facts.has("burst") and Bestiary.beaten("gulp") == 1 and Bestiary.stage("gulp") == Bestiary.FACED, "the Great Gulp has its page, half written (%s)" % [Save.d.beasts.get("gulp", {}).get("facts")])
	t.teleport(Vector2(61.6, 46.9) * T)
	await t.step(30)
	t.main.dialog.open("lamplighter")
	await _choose(0)
	var xp: int = Save.d.cxp + Save.d.lvl * 100000
	await _choose(0)
	t.main.dialog.close()
	await t.step(5)
	t.check(Save.d.lamps.state == "done" and Save.d.quests.lamps.state == "done" and not Lamps.night() and Save.d.cxp + Save.d.lvl * 100000 > xp, "the reward, and morning")
	for id in BestiaryData.ONCE:
		t.check(Bestiary.stage(id) == Bestiary.UNDERSTOOD and Bestiary.rec(id).facts.size() == BestiaryData.FACTS[id].size(), "%s: its page is complete with the quest" % id)
	t.check(not Bestiary.complete_once(), "once")
	# a save that ended it before there were pages
	for id in BestiaryData.ONCE: Save.d.beasts.erase(id)
	Bestiary.adopt()
	t.check(Bestiary.stage("sip") == Bestiary.UNDERSTOOD and Bestiary.beaten("sip") == 9 and Bestiary.rec("gulp").at == "capgate", "an older save finds them complete")
	t.main.book.open_section("journal", "beasts")
	await t.step(20)
	for id in BestiaryData.ONCE:
		for b in t.main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:" + id): b.pressed.emit()
		await t.step(20)
		await t.shot("lamps-page-%s.png" % id)
	t.main.book.close()


func _after() -> void:
	var at := _i(WICKS) if not Lamps.w.is_empty() else 0
	await _go(Vector2(61.5, 48), {"state": "done", "nit": "accused", "out": true, "trails": {}})
	at = _i(WICKS)
	Save.d.lamps.trails[str(at)] = "plant"
	await t.step(20)
	await t.shot("lamps-after.png")
	t.check(Lamps.burns(at) == "plant" and Lamps.burns(_i(WALL)) == "warm", "yours keep your colour; the rest, the spring's")
	for id in ["lamplighter", "urchin", "gate_sergeant", "innkeep"]:
		var d := Lamps.talk(id, Quests._npc(id), func(): pass, func(): pass)
		t.check(not d.is_empty(), "%s: %s" % [id, d.get("text", "")])
	Save.d.rested = 0.0
	Lamps.sleep()
	t.check(Save.d.rested >= LampData.BED_REST, "a bed at the inn")
	# drink one
	t.teleport(Vector2(61, 47.5) * T)
	await t.step(2)
	Run.P.mana = Run.P.max_mana
	t.conjure("plant", "absorb", "absorb")
	await t.step(150)
	t.check(Lamps.burns(at) == "" and Conjure.offering() and Save.d.karma < 0, "a lamp's light can be drunk, for a blessing and a lamp that never burns again")
	Conjure.choose("0")
	t.check(Lamps.answers("fire", "create").is_empty(), "it takes no other")


func _speed() -> void:
	await _go(IN_COURT, {"state": "night", "trails": TRAILS.duplicate(), "nit": "free"})
	Run.P.iframes = 600.0
	await t.step(300)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var n := 0
	var a := Time.get_ticks_usec()
	while Time.get_ticks_usec() - a < 3000000:
		await t.get_tree().process_frame
		n += 1
	print("    %.0f frames a second in the court, by night" % (n / 3.0))
	t.check(n / 3.0 > 100, "it runs fast enough")

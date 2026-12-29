extends "res://tests/sinking.gd"
## "The night in the reeds" (v0.124), piece by piece. Whole, with the keys: tests/reeds_play.gd. One part: node tools/godot/test.mjs reeds <part> [es]

const BITS := ["place", "hidden", "steps", "free", "barge", "seen", "alight", "deal", "eve", "drown", "after", "lowen", "few", "creek"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in BITS)
	for part in BITS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_t_" + part)
	main.world.test_input = {}


func _night(what := "boat", extra := {}) -> void:
	await _go(93.4, 67.6, extra)
	ReedNight.rehearse(main.world, what)
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
func _at(q: Array) -> void:
	Run.P.position = ReedNight.sq(q)
	Tide.w.on = -1
	await t.step(3)


func _t_place() -> void:
	await _night("boat")
	t.check(ReedNight.mode() == "night" and Sight.night, "it is night")
	var them := Run.E.filter(func(e): return e.camp == ReedData.CAMP).size()
	t.check(them == ReedData.WATCH.size(), "seven of them (%d)" % them)
	t.check(ReedNight.still("tied").size() == 2, "two tied")
	for e in Run.E.filter(func(o): return o.camp == ReedData.CAMP): t.check(not main.world.zone.bad_step(e.position, e.r) and not Tide.deep(main.world.zone, e.position), "%s stands on something" % e.role)
	for k in ReedNight.w.who: t.check(not main.world.zone.bad_step(k.m.position, 12) and not Tide.deep(main.world.zone, k.m.position), "%s too" % k.id)
	t.check(not Tide.deep(main.world.zone, Run.P.position) and not Tide.deep(main.world.zone, ReedNight.sq(ReedData.WYSTAN)), "and you, and Wystan")
	t.check(Tide.w.boats[0].p.distance_to(ReedNight.sq(ReedData.BOAT)) < 90, "the boat is where it was left (%.0f)" % Tide.w.boats[0].p.distance_to(ReedNight.sq(ReedData.BOAT)))
	await t.step(20)
	await t.shot("reeds-start.png")
	await _at([45.0, 109.6])
	Run.P.iframes = 99
	Run.talk_to = ""
	await t.shot("reeds-camp.png")
	await _at([49.0, 110.4])
	await t.shot("reeds-east.png")


func _t_hidden() -> void:
	await _night("boat")
	var spot := Vector2.INF
	for i in Reeds.at.size():
		var p := Reeds.at[i]
		if p.distance_to(ReedNight.sq(ReedData.FIRE)) < 420 and Reeds.covers(p) and not main.world.zone.bad_step(p, 12):
			spot = p
			break
	t.check(spot != Vector2.INF, "there are reeds near the fire")
	var e: Enemy = Run.E[0]
	e.position = spot + Vector2(130, 0)
	e.rotation_face = PI
	t.check(Sight.sees(e, spot, 1.0) == 0.0, "among reeds nobody sees you, whatever light falls on you")
	t.check(Sight.sees(e, spot + Vector2(130 - 40, 0), 1.0) > 0, "but close by they do")


func _t_steps() -> void:
	await _night("boat")
	var who: Enemy = Run.E.filter(func(e): return e.role == "shore")[0]
	await _at([53.0, 115.6])
	print("shore at ", who.position / 48, " wades ", Tide.wades(main.world.zone, Run.P.position), " reeds ", Reeds.near(Run.P.position, 46).size())
	main.world.test_input = {"move": Vector2(-1, 0), "run": true}
	await t.step(30)
	main.world.test_input = {}
	t.check(who.wits.is_empty() or who.wits.mood != "calm" or who.aggro, "running through them, the one on the shore hears you (%s)" % who.wits.mood)


func _t_free() -> void:
	await _night("boat")
	for e in Run.E: if not e.wits.is_empty(): e.wits.far = 0.0
	await _at([45.0, 114.6])
	await t.step(2)
	t.check(Run.talk_to.begins_with("reeds:untie"), "you can untie them (%s)" % Run.talk_to)
	await t.shot("reeds-tied.png")
	await t.tap("interact")
	await t.step(30)
	t.check(ReedNight.by("gil").st == "tied", "it takes a moment")
	t.check(await _until(func(): return ReedNight.by("gil").st == "loose", 200), "and he is loose")
	ReedNight.untie("marl")
	t.check(ReedNight.still("loose").size() == 2, "both loose")
	for e in Run.E: e.no_death = true; e.hp = 0
	var ok := true
	for q in [[47.6, 113.0], [52.0, 113.0], [57.0, 113.0], [60.0, 113.0]]: ok = await _to(ReedNight.sq(q)) and ok
	t.check(ok, "you get to the shore")
	await _until(func(): return ReedNight.still("loose").all(func(k): return k.m.position.distance_to(Run.P.position) < 170), 600)
	t.check(ReedNight.still("loose").all(func(k): return k.m.position.distance_to(Run.P.position) < 200), "and they come after you")
	Tide.w.boats[0].p = Tide._afloat(ReedNight.sq([62.4, 113.4]))
	print("boat at ", Tide.w.boats[0].p / 48, " you ", Run.P.position / 48)
	Tide.use("tide:boat:0")
	await _until(func(): return ReedNight.still("loose").all(func(k): return k.get("in", false)), 900)
	t.check(ReedNight.still("loose").all(func(k): return k.get("in", false)), "both get in with you")
	await t.shot("reeds-aboard.png")
	Tide.w.boats[0].p = Tide._afloat(ReedNight.sq(ReedData.BOAT))
	await t.step(4)
	Run.P.aim = ReedNight.sq(ReedData.WYSTAN)
	Tide.use("tide:out")
	await t.step(4)
	await _to(ReedNight.sq(ReedData.WYSTAN) + Vector2(0, 50))
	t.check(await _until(func(): return ReedNight.settled(), 900), "and to Wystan")
	t.check(ReedNight.still("safe").size() == 2, "safe, the two of them")
	Run.fade = 0
	await t.step(60)
	await t.shot("reeds-safe.png")
	Save.d.quests.c_rope = {"state": "active", "n": 0, "chief": true}
	ReedNight.dawn()
	t.check(Guild.contract_state("c_rope") == "ready", "their chief tied up that night is the Order's")
	await t.step(6)
	t.check(ReedNight.state() == "tell" and ReedNight._d().end == "quiet" and Sinking._d().marl, "quiet, and Marl is home (%s)" % ReedNight._d().end)
	t.check(Bandits.broken("marsh"), "the camp is empty")


func _t_barge() -> void:
	await _night("barge")
	await _at([49.6, 108.6])
	t.check(await _until(func(): return not ReedNight.w.barge.is_empty() and ReedNight.w.barge.st == "moored", 3000), "the barge comes in with the water")
	await t.shot("reeds-barge.png")
	t.check(Tide.level() > .4, "at high water")
	t.check(await _until(func(): return ReedNight.w.who.all(func(k): return k.st in ["aboard", "gone"]), 2400), "its two hands take them aboard (%s)" % str(ReedNight.w.who.map(func(k): return k.st)))
	t.check(await _until(func(): return ReedNight.settled(), 900), "and it goes")
	t.check(await _until(func(): return ReedNight._d().flash, 900), "three flashes")
	await t.step(50)
	await t.shot("reeds-flash.png")
	ReedNight.dawn()
	t.check(ReedNight._d().end == "lost" and ReedNight._d().gil == "gone" and not Sinking._d().marl, "lost")
	t.check(not Bandits.broken("marsh"), "and the camp is still there")


func _t_seen() -> void:
	await _night("seen")
	Run.P.iframes = 99
	t.check(await _until(func(): return Run.E.any(func(e): return e.has_meta("takes")), 400), "one of them goes for the prisoners")
	t.check(await _until(func(): return not ReedNight.still("led").is_empty(), 900), "and takes them by the arm")
	Run.P.iframes = 99
	await t.shot("reeds-led.png")
	for e in Run.E: if e.has_meta("takes"): e.hp = 0
	await t.step(3)
	t.check(ReedNight.still("led").is_empty() and ReedNight.still("tied").size() == 2, "without him they stay where they are")


func _t_alight() -> void:
	await _night("alight")
	await _at([40.0, 121.0])
	Run.P.iframes = 999
	t.check(not Reeds.fire.is_empty(), "it catches")
	print("last ", Reeds.fire.last)
	await _until(func(): return Reeds.fire.t > 14, 2000)
	Run.P.hp = Run.P.max
	await t.shot("reeds-fire1.png")
	await _until(func():
		Run.P.hp = Run.P.max
		return Reeds.fire.t > 32, 3000)
	await t.shot("reeds-fire2.png")
	t.check(await _until(func():
		Run.P.hp = Run.P.max
		return Reeds.burnt, 6000), "until there is nothing left")
	t.check(ReedNight.still("burnt").size() == 2, "nobody untied them (%s)" % str(ReedNight.w.who.map(func(k): return k.st)))
	print("others ", Run.E.filter(func(e): return ReedNight.standing(e)).map(func(e): return [e.def.name, e.camp]))
	t.check(Run.E.filter(func(e): return e.camp == ReedData.CAMP and ReedNight.standing(e)).is_empty(), "no outlaw is left")
	await t.shot("reeds-burnt.png")
	ReedNight.dawn()
	await t.step(6)
	t.check(ReedNight._d().end == "fire" and Bandits.broken("marsh") and Reeds.burnt, "black for ever")
	await _at([40.0, 121.0])
	Run.fade = 0
	await t.step(20)
	await t.shot("reeds-day-after.png")


func _t_deal() -> void:
	await _night("boat")
	Bandits._friendly = [Run.time + 1e6, "marsh", true]
	await _at([39.0, 110.8])
	Bandits._friendly = [Run.time + 1e6, "marsh", true]
	await t.step(20)
	t.check(Run.talk_to == "reeds:chief", "you can talk to the chief (%s)" % Run.talk_to)
	t.check(not Run.E.any(func(e): return e.aggro), "nobody minds you")
	await t.tap("interact")
	await t.step(10)
	await t.shot("reeds-chief.png")
	main.dialog.close()
	ReedNight.give("gil")
	await t.step(5)
	t.check(ReedNight.still("loose").size() == 1 and not ReedNight.seen(), "he gives you one")


func _t_eve() -> void:
	await _night("eve")
	t.check(ReedNight.mode() == "eve", "the evening")
	await _until(func(): return ReedNight.w.t > 7, 900)
	Run.P.position = Sinking.point(50 * 48)
	await t.step(20)
	await t.shot("reeds-eve.png")
	t.check(await _until(func(): return ReedNight.w.ph == "water", 900), "the road goes")
	for i in 40: await t.step(1)
	await t.shot("reeds-water.png")
	t.check(ReedNight.w.water.size() == 3, "three in the water")
	for i in 3:
		var k: Dictionary = ReedNight.w.water[i]
		var from := Run.P.position
		var ok := false
		if k.id == "tilde":      # (by the walkway to the side)
			await _to(ReedNight.sq([98.0, 78.6]))
			await _to(ReedNight.sq([96.9, 79.9]))
		for n in 900:
			if ReedNight.near(Run.P.position) == "reeds:hand:" + k.id:
				ok = true
				break
			main.world.test_input = {"move": _aim(k.m.position)}
			await t.step(1)
		main.world.test_input = {}
		t.check(ok, "you get to %s from %s (%s, they at %s), %.0f s left" % [k.id, from / 48, Run.P.position / 48, k.m.position / 48, k.left])
		ReedNight.use("reeds:hand:" + k.id)
		await t.step(4)
	t.check(ReedNight.w.ph == "after" and ReedNight._d().drowned.is_empty(), "all out")
	await _until(func(): return main.dialog.visible, 600)
	await t.step(10)
	await t.shot("reeds-pile.png")
	t.check(main.dialog.visible, "Wystan speaks")


func _t_drown() -> void:
	await _night("eve")
	await _until(func(): return ReedNight.w.ph == "water", 1200)
	t.check(await _until(func(): return ReedNight._d().plate, 2400), "the first to go under is held up by ice")
	await t.step(60)
	await t.shot("reeds-plate.png")
	t.check(await _until(func(): return ReedNight.w.ph == "after", 4000), "and with nobody's hand, they drown")
	t.check(ReedNight._d().drowned.size() == 3, "%s" % str(ReedNight._d().drowned))
	await t.shot("reeds-drowned.png")
	main.dialog.close()
	ReedNight.finish()
	await t.step(6)
	t.check(Mates.by("tilde") == null and ZoneMarks.away("nessa") and Mates.by("marl") != null, "and they aren't in the village any more")


func _t_after() -> void:
	for how in ["quiet", "lost", "fire"]:
		await _night(how)
		t.check(ReedNight.state() == "done", how)
		t.check(ZoneMarks.away("gil") == (how != "quiet"), "Gil is there only if you got him out")
		t.check((Mates.by("marl") != null) == (how == "quiet"), "and Marl")
		for id in ["sanna", "wystan", "abel", "tilde", "marl", "perkin", "nessa", "gil"]:
			if not ZoneMarks.gone(id) or Mates.by(id) != null: t.check(not Quests.talk(id, func(): pass, func(): pass).is_empty(), "%s has something to say" % id)
	await _night("quiet")
	for id in ["gil", "nessa"]:
		var n: Dictionary = Quests._npc(id)
		var p := Vector2(n.x, n.y)
		t.check(Tide.deck(p) or not Tide.deep(main.world.zone, p), "%s stands on planks" % id)
		t.check(not main.world.zone.bad_step(p, 12), "and in nothing")
	Run.P.position = Vector2(4760, 3340)
	await t.step(20)
	await t.shot("reeds-village.png")
	Run.P.position = Sinking.point(50 * 48)
	await t.step(20)
	await t.shot("reeds-planks.png")
	var ok := await _to(Sinking.point(53.6 * 48), 500)
	ok = await _to(Sinking.point(57 * 48), 500) and ok
	t.check(ok, "you can cross over the planks")


func _t_lowen() -> void:
	await _night("lowen")
	await _to(ReedNight.sq([16.0, 114.6]))
	await t.step(3)
	t.check(Run.talk_to == "reeds:heap", "there is a heap (%s)" % Run.talk_to)
	await t.shot("reeds-heap.png")
	await t.tap("interact")
	await t.step(20)
	t.check(ReedNight._d().lowen == "seen", "a boat")
	await t.shot("reeds-lowen.png")
	t.check(Quests.talk("wystan", func(): pass, func(): pass).options[0].label == TranslationServer.translate(ReedWords.Q_LOWEN), "and you can tell Wystan")


func _t_creek() -> void:
	await _night("boat")
	for e in Run.E: if not e.wits.is_empty(): e.wits.far = 0.0
	Run.P.iframes = 0.0
	for i in 60:
		main.world.test_input = {"move": _aim(Tide.w.boats[0].p)}
		await t.step(6)
		if i % 3 == 0: print(Run.P.position / 48, " ", snappedf(Tide.depth(main.world.zone, Run.P.position), .01), " ", Run.talk_to, " boat ", Tide.w.boats[0].p / 48)
		if Run.talk_to.begins_with("tide"): break
	main.world.test_input = {}
	t.check(Run.P.position.x > 62.0 * 48, "you reach the boat from this side")
	Run.P.aim = ReedNight.sq([50, 112])
	Tide.use("tide:boat:0")
	for q in [[64.0, 111.6], [61.4, 113.2], [64.0, 111.6], [64.6, 108.6]]:
		for i in 60:
			if Run.P.position.distance_to(ReedNight.sq(q)) < 16: break
			main.world.test_input = {"move": _aim(ReedNight.sq(q))}
			await t.step(6)
		print("rowed ", Run.P.position / 48, " ", Tide.ashore(), " ", Run.talk_to)
	main.world.test_input = {}


func _t_few() -> void:
	await _go(93.4, 67.6)
	ReedNight.rehearse(main.world, "door")
	await t.step(4)
	Save.d.camps = {"marsh": Save.d.played}
	t.check(ReedNight.due() and not Quests.talk("sanna", func(): pass, func(): pass).is_empty(), "Sanna calls you")
	ReedNight.dusk()
	await t.step(6)
	var them := Run.E.filter(func(e): return e.camp == ReedData.CAMP).size()
	t.check(them == 4, "only four came back (%d)" % them)
	Run.P.hp = 0
	await t.step(5)
	await _until(func(): return Run.mode == "play" and Run.P.hp > 0, 600)
	t.check(ReedNight.night() and Run.P.position.distance_to(ReedNight.sq(ReedData.YOU)) < 60, "fallen, you begin the night again")

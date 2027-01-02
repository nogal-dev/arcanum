extends RefCounted
## Day and night (v0.172): the clock, the light, waiting, people, creatures, outlaws and the nights quests have of their own.
## One part: node tools/godot/test.mjs daytime <part>

var t
const PARTS := ["clock", "wait", "bed", "people", "dusk", "shops", "fence", "capital", "creatures", "sleeping", "outlaws", "quest", "hired", "lights", "halls", "look", "look2", "look3", "hours", "dial", "needed", "speed"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _at(zone: String, hour: float, p := Vector2.ZERO, extra := {}) -> void:
	await t.from_save("mid", zone, p, {"night_hint": true}.merged(extra, true))
	Save.d.sky = hour - fposmod(float(Save.d.played), DaytimeData.DAY)
	t.main.world.enter_zone(zone, Run.P.position)
	await t.step(30)
	Run.fade = 0.0


func _put(hour: float) -> void: Save.d.sky = Daytime._sky() + fposmod(hour - Daytime.hour(), DaytimeData.DAY)


func _clock() -> void:
	await t.from_save("mid", "hub", Vector2.ZERO, {})
	t.check(absf(Daytime.hour() - DaytimeData.MORNING) < 3 and not Daytime.night() and Daytime.tint() == Color.WHITE, "a game begins in the morning (%.0f)" % Daytime.hour())
	var d := Daytime.day()
	var h := Daytime.hour()
	await t.step(60)
	t.check(absf(Daytime.hour() - h - 1) < .1, "a second is a second")
	_put(1500)
	t.check(Daytime.night() and Hearth.is_dark() and Sight.dark() and Daytime.day() == d, "at night it is dark, the same day")
	_put(100)
	t.check(Daytime.day() == d + 1, "and the next one comes with the sun")
	t.main.world.enter_zone("deephall" if WorldData.ZONES.has("deephall") else "vega", Vector2(400, 600))
	_put(1500)
	t.check(not Daytime.night() and Daytime.tint() == Color.WHITE, "under a roof there is no sky")


func _wait() -> void:
	await _at("quarry", 700)
	var f: Dictionary = Run.zone.map.field
	Run.P.position = Vector2(f.fire[0], f.fire[1]) + Vector2(50, 40)
	await t.step(3)
	t.check(Run.talk_to == "rest:field", "by the travellers' fire you can rest (%s)" % Run.talk_to)
	t.tap("interact")
	await t.step(30)
	t.tap("interact")
	await t.step(4)
	t.check(WaitView.me.visible and Run.mode == "menu", "sitting, you choose the hour")
	await t.shot("day-dial.png")
	var was: float = Save.d.played
	WaitView.me._go(1920.0)
	var n := 0
	while Daytime.rushing() and n < 600:
		await t.step(2)
		n += 2
	t.check(absf(Daytime.hour() - 1920) < 3 and n < 300, "the sky goes by in %d frames, to midnight" % n)
	t.check(absf(Save.d.played - was - 1220) < 12 and absf(float(Save.d.waited) - 1220) < 12, "and it counts as time")
	t.check(Save.meta_now().played < was + 12, "but not on the slot's card")
	Run.fight = 3.0
	t.check(Daytime.bars() == DaytimeData.IN_FIGHT, "not in a fight")
	Run.fight = 0.0
	Daytime.wait(60)
	await t.step(20)
	Run.fight = 3.0
	await t.step(2)
	t.check(not Daytime.rushing(), "whatever finds you stops it")


func _bed() -> void:
	await _at("crag", 1700)
	Calma.w.said.net = true
	Run.P.hp = 5
	WaitView.me.ask("calma:net")
	await t.step(3)
	t.check(WaitView.me.visible, "a bed asks until when")
	WaitView.me._go(60.0)
	await t.step(3)
	t.check(absf(Daytime.hour() - 60) < 3 and Run.P.hp > 50, "and you wake up at that hour, rested")


func _abed(id: String) -> bool: return Run.people[id].has("abed")


func _people() -> void:
	await _at("hub", 1700)
	t.check(_abed("tobin") and _abed("maren") and _abed("bram") and _abed("ysolde") and not _abed("harl"), "at night only the guard is up")
	Run.P.position = Vector2(1310, 1130)
	await t.step(3)
	t.check(Run.talk_to != "tobin", "and there is nobody to talk to")
	Run.P.position = Vector2(2800, 1120)
	await t.step(6)
	t.check(Run.people.harl.get("say", "") != "", "he says something of the hour: %s" % Run.people.harl.get("say", ""))
	_put(195)
	await t.step(4)
	t.check(not _abed("tobin") and Run.talk_to != "", "in the morning they are out again")
	for z in ["cinder", "marsh", "crag", "quarry", "rime"]:
		await _at(z, 1700)
		var up := []
		for n in Run.zone.def.npcs: if not ZoneMarks.gone(n.id): up.append(n.id)
		print("   up at ", z, ": ", up)
		t.check(up.all(func(id): return id in DaytimeData.UP[z] or Mates.by(id) != null or not _abed(id)), z)


func _dusk() -> void:
	await _at("hub", 1325, Vector2(1500, 1200))
	var from: Vector2 = Run.people.bram.at
	_put(1475)
	await t.step(30)
	t.check(not _abed("bram") and Run.people.bram.at.distance_to(from) > 10, "in front of you, he walks home")
	var n := 0
	while not _abed("bram") and n < 1500:
		await t.step(10)
		n += 10
	t.check(_abed("bram"), "and goes in (%d frames)" % n)


func _shops() -> void:
	await _at("cinder", 1700, Vector2(1500, 2500))
	var d := Settle.home_of("wenna")
	t.check(d.locked and d.say == DaytimeData.SHUT, "Wenna's door is shut")
	_put(400)
	await t.step(4)
	t.check(not d.locked, "and open in the morning")


func _fence() -> void:
	await _at("hub", 700)
	t.check(ZoneMarks.gone("fence"), "by day there is nobody on that corner")
	await _at("hub", 1700)
	t.check(not ZoneMarks.gone("fence") and not Run.zone.bad_step(ZoneMarks.where({"id": "fence"}), 12), "at night there is")
	var bye := func(): pass
	Treasures.give("whistle")
	var d := Treasures.talk("fence", Purse.talk("fence", Quests.talk("fence", bye, bye), bye, bye), bye, bye)
	t.check(d.options.size() >= 3, "he sells, and buys what you have found (%s)" % [d.options.map(func(o): return o.label)])
	Run.P.position = ZoneMarks.where({"id": "fence"}) + Vector2(40, 30)
	await t.step(20)
	await t.shot("day-fence.png")


func _capital() -> void:
	await _at("capgate", 1700, Vector2(2025, 3560), {"lamps": {"state": "done", "trails": {}, "drunk": [], "nit": "free", "out": true, "told": true, "slept": -1e9}})
	var up := []
	var bed := []
	for n in Run.zone.def.npcs: (bed if ZoneMarks.gone(n.id) else up).append(n.id)
	print("   up: ", up, "\n   abed: ", bed)
	t.check("herbalist" in up and "town_baker" in up and "innkeep" in up and "tailor" in bed and "weigher" in bed, "a few places are open, and most are shut")
	print("   doors: ", Settle.doors.map(func(d): return [Bedtime.owner(d), d.locked, d.of.get("id", ""), d.storey]))
	var shut := Settle.doors.filter(func(d): return d.locked and d.has_meta("bed")).map(func(d): return Bedtime.owner(d))
	t.check("tailor" in shut and "bath_keeper" in shut and not "town_baker" in shut, "and so are their doors (%s)" % [shut])
	await t.shot("day-capital.png")


func _creatures() -> void:
	for z in DaytimeData.NIGHT_OUT:
		await _at(z, 700)
		var day := Run.E.size()
		t.check(Nightlife.w.spots.size() >= 1, "%s: %d places where they come out" % [z, Nightlife.w.spots.size()])
		_put(1700)
		Daytime.wait(1705)
		await t.step(60)
		await _at(z, 1700)
		var more: int = Run.E.filter(func(e): return e.has_meta("nightly")).size()
		t.check(more > 0 and Run.E.filter(func(e): return e.trouble == "" or not e.def.id.begins_with("icethread")).size() == day + more, "%s: %d by day, %d more at night" % [z, day, more])
		_put(700)
		Run.P.position = Vector2(Run.zone.def.spawn[0], Run.zone.def.spawn[1])
		await t.step(40)
		var left := Run.E.filter(func(e): return e.has_meta("nightly") and Bedtime.unseen(e.position)).size()
		t.check(left == 0, "%s: gone by morning" % z)


func _sleeping() -> void:
	await _at("crag", 1700)
	var hawks := Run.E.filter(func(e): return e.def.id == "hawk")
	await t.step(4)
	t.check(hawks.all(func(e): return e.asleep), "%d hawks asleep" % hawks.size())
	var h: Enemy = hawks[0]
	Run.P.position = h.position + Vector2(170, 0)
	await t.step(20)
	t.check(not h.aggro, "you can go by quietly")
	await t.shot("day-asleep.png")
	Nightlife.noise(h.position + Vector2(100, 0), "fire")
	t.check(h.aggro and not h.asleep, "a loud spell wakes it")
	hawks[-1].aggro = false
	hawks[-1].asleep = true
	Run.P.position = hawks[-1].position + Vector2(70, 0)
	await t.step(3)
	t.check(hawks[-1].aggro, "and so does treading on it")


func _outlaws() -> void:
	await _at("quarry", 1700)
	var at = Bandits.camp_at("quarry")
	var them := Run.E.filter(func(e): return e.camp == "quarry")
	t.check(them.any(func(e): return e.wits.lamp), "%d of them, some with a lantern" % them.size())
	var fire := Bandits.fire("quarry")
	Run.P.position = at + Vector2(0, 800)
	await t.step(5)
	t.check(Sight.lit(fire + Vector2(30, 60)) > .5, "by their fire you are seen (%.2f)" % Sight.lit(fire + Vector2(30, 60)))
	t.check(Sight.lit(at + Vector2(0, 760)) < SightData.LIT, "far from it you are not")
	Run.P.position = at + Vector2(0, 330)
	await t.step(3)
	await t.shot("day-camp.png")
	_put(700)
	t.check(Sight.lit(at + Vector2(0, 760)) == 1.0, "by day, everywhere")


func _quest() -> void:
	await t.from_save("mid", "quarry", Vector2.ZERO, {})
	t.check(Daytime.hour() < 300, "in the morning")
	Sight.night = true
	await t.step(3)
	t.check(Daytime.dark_out() and Daytime.pinned() and not Daytime.night(), "a quest's night puts the clock at midnight")
	_put(2395)
	await t.step(30)
	t.check(Daytime.hour() > 2300, "and holds the dawn (%.0f)" % Daytime.hour())
	Sight.night = false
	await t.step(3)
	t.check(absf(Daytime.hour() - DaytimeData.MORNING) < 3, "until it is over: then it is morning")


func _hired() -> void:
	await _at("quarry", 700)
	Save.d.hired = {"id": "hobb", "left": 2400.0, "mana": 50.0}
	Daytime._pass(1000)
	t.check(absf(float(Save.d.hired.left) - 1400) < 5, "waiting is part of what you pay for")
	Save.d.hired = {}


func _lights() -> void:
	for z in DaytimeData.OPEN:
		await _at(z, 1700)
		var n: int = Daytime._spots.get("list", []).size() + Daytime._spots.get("lamps", []).size()
		t.check(true, "%s: %d lights" % [z, n])


func _halls() -> void:
	await _at("workshops", 1700, Vector2.ZERO, {"lamps": {"state": "done", "trails": {}, "drunk": [], "nit": "free", "out": true, "told": true, "slept": -1e9}})
	for ex in Run.zone.def.exits: if ex.get("ask", false):
		t.check((Portals.near(Run.zone, Portals.middle(ex)) == "") == (ex.to in DaytimeData.HALLS), "%s at night" % ex.to)
	Run.P.position = Vector2(2400, 3000)
	await t.step(3)
	await t.shot("day-workshops.png")


func _shots(list: Array) -> void:
	for q in list:
		await _at(q[0], q[2] if q.size() > 2 else 1750.0, Vector2(q[1][0], q[1][1]), {"lamps": {"state": "done", "trails": {}, "drunk": [], "nit": "free", "out": true, "told": true, "slept": -1e9}})
		for e in Run.E: e.aggro = false
		Run.P.hp = Run.P.max
		if not Run.banner.is_empty(): Run.banner.t = 0.0
		await t.step(20)
		if not Run.banner.is_empty(): Run.banner.t = 0.0
		Run.fade = 0.0
		await t.step(2)
		await t.shot("day-%s-%d.png" % [q[0], q[1][0]])


func _look() -> void: await _shots([["hub", [1500, 1268]], ["cinder", [7600, 3300]], ["cinder", [1500, 2550]], ["marsh", [4700, 3500]]])
func _look2() -> void: await _shots([["crag", [2800, 3150]], ["quarry", [4400, 6900]], ["rime", [4830, 2700]], ["rise", [1500, 1500]]])
func _look3() -> void: await _shots([["gallows", [1500, 1500]], ["workshops", [2600, 2700]], ["cinder", [8500, 3300]], ["capgate", [3000, 2600]]])


func _hours() -> void:
	for h in [30, 100, 1310, 1380, 1440]:
		await _at("hub", h, Vector2(1500, 1268))
		await t.step(10)
		if not Run.banner.is_empty(): Run.banner.t = 0.0
		await t.step(2)
		await t.shot("day-hour-%d.png" % h)


func _dial() -> void:
	await _at("crag", 1750, Vector2(2800, 3150))
	WaitView.me.ask()
	await t.step(20)
	await t.shot("day-dial2.png")
	WaitView.me.close()
	t.main.front.open("lookout")
	await t.step(60)
	await t.shot("day-lookout.png")
	t.main.front.scene.left = 1500.0
	await t.step(5)
	await t.shot("day-lookout2.png")


func _needed() -> void:
	await _at("rime", 1700)
	t.check(_abed("ilse") or ZoneMarks.gone("ilse"), "Ilse sleeps like anybody")
	Thaw.rehearse(t.main.world, "argue")
	await t.step(5)
	_put(1700)
	await t.step(30)
	print("   state ", Thaw.state(), " busy: ", ["ilse", "leif", "eskil", "gro"].map(func(id): return [id, Bedtime.needed(id), ZoneMarks.gone(id)]))
	t.check(ThawData.ROW.keys().all(func(id): return not Thaw.hurry(id) or not Bedtime.due(id)), "but not in the middle of what you are doing together")
	Flow.rehearse(t.main.world, "bend0")
	await t.step(10)
	t.check(Daytime.bars() != "", "nor can you wait with the lava coming (%s)" % Flow.mode())


## What the night costs where there are most lights.
func _speed() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for q in [["capgate", [3000, 2600]], ["workshops", [2600, 2700]], ["hub", [1500, 1268]], ["marsh", [4700, 3500]], ["rime", [4830, 2700]]]:
		var out := []
		for h in [700.0, 1750.0]:
			await _at(q[0], h, Vector2(q[1][0], q[1][1]), {"lamps": {"state": "done", "trails": {}, "drunk": [], "nit": "free", "out": true, "told": true, "slept": -1e9}})
			await t.step(60)
			var t0 := Time.get_ticks_usec()
			for i in 200: await t.main.get_tree().process_frame
			out.append(200e6 / (Time.get_ticks_usec() - t0))
		print("   %s: %.0f frames a second by day, %.0f at night" % [q[0], out[0], out[1]])
		t.check(out[1] > out[0] * .6, "%s: the night costs little" % q[0])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)

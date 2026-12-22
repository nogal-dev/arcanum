extends RefCounted
## v0.63.1: villagers carry themselves by what their place thinks of you. Hated, they turn their backs and step away;
## wary, they watch you from afar; famous and liked, they come to meet you; the alarm empties the village; infamous where
## there are no guards, they flee and leave a bundle that gives rest once a day.
## v0.64.1: the guard warns you once, then walks you out, and the village bars you for a day.
## Run one part alone: node tools/godot/test.mjs villagers <part>

const PARTS := ["cold", "watched", "famous", "alarm", "fear", "guard"]
const BRAM := Vector2(1560, 1250)
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.fixed_random = -1
			await call("_" + part)


func _sprite(id: String) -> Sprite2D: return main.world.zone.get_node("Marks")._people[id]


## How far the villager is looking away from you (0 = straight at you, PI = their back to you).
func _off(id: String) -> float:
	var me: Dictionary = Run.people[id]
	var to: float = (Run.P.position - me.at).angle() + PI / 2
	return absf(wrapf(_sprite(id).rotation - to, -PI, PI))


func _cold() -> void:
	await t.from_save("rep-cold", "hub", BRAM + Vector2(150, 60))
	await t.step(90)
	t.check(_off("bram") > 2.8, "hated: Bram turns his back to you (%.2f)" % _off("bram"))
	t.check(Run.people.bram.at.distance_to(BRAM) > 30 and Run.people.bram.at.distance_to(Run.P.position) > BRAM.distance_to(Run.P.position), "and steps away from you")
	t.check(Run.people.bram.get("say", "") in KarmaData.BARKS.hated.map(func(s): return tr(s)), "with a word: \"%s\"" % Run.people.bram.get("say", ""))
	await t.shot("v0631-cold.png")
	Run.P.position = BRAM + Vector2(900, 0)
	await t.step(120)
	t.check(Run.people.bram.at.distance_to(BRAM) < 3, "when you go, he goes back to his place")


func _watched() -> void:
	await t.from_save("rep-watched", "hub", BRAM + Vector2(420, 0))
	await t.step(60)
	t.check(_off("bram") < .2, "wary and knowing you: Bram watches you from afar (%.2f)" % _off("bram"))
	await t.from_save("rep-eyed", "hub", BRAM + Vector2(420, 0))
	await t.step(60)
	t.check(_off("bram") > .5, "only heard of you: from that far he doesn't bother")
	await t.shot("v0631-watched.png")


func _famous() -> void:
	await t.from_save("rep-famous", "hub", BRAM + Vector2(300, 0))
	await t.step(90)
	t.check(Run.people.bram.at.x > BRAM.x + 30, "famous: Bram comes a couple of steps to meet you")
	await t.step(1)
	await t.shot("v0631-famous.png")


func _alarm() -> void:
	await t.from_save("rep-alarm", "hub", Vector2(1500, 1268))
	await t.step(175)  # the bell rings a moment after you arrive
	await t.shot("v0631-bell.png")
	await t.step(400)
	var inside := ["tobin", "maren", "ysolde", "bram", "pell"].filter(func(id): return ZoneMarks.gone(id))
	t.check(inside.size() == 5, "the alarm: everyone runs indoors (%s)" % ", ".join(inside))
	t.check(not ZoneMarks.gone("harl"), "but the guard stays out")
	Run.P.position = Vector2(1650, 1350)
	await t.step(3)
	t.check(Run.talk_to == "", "nobody to talk to at Ysolde's spot")
	await t.shot("v0631-empty.png")


func _fear() -> void:
	var n: Dictionary = WorldData.ZONES.cinder.npcs.filter(func(x): return x.id == "wenna")[0]
	var wenna := Vector2(n.x, n.y)  # wherever the map puts her
	await t.from_save("rep-alarm", "cinder", wenna + Vector2(600, 0), {"word": [{"z": "cinder", "k": "bad", "n": 70, "at": 0, "f": "roads"}]})
	await t.step(5)
	Run.E.clear()
	Run.P.position = wenna + Vector2(300, 0)
	await t.step(30)
	t.check(Run.people.wenna.fled, "no guards here: Wenna flees when you come near")
	await t.step(45)
	Run.banner.t = 0.0
	await t.step(2)
	await t.shot("v0631-flee.png")
	# v0.76.1: home, the door locked behind her, the bundle on the step
	var door: Settle.Door = Settle.home_of("wenna")
	var opened := false
	for i in 500:
		opened = opened or door.open
		if ZoneMarks.gone("wenna"): break
		await t.step(1)
	t.check(opened and ZoneMarks.gone("wenna") and Run.people.wenna.has("inside"), "she runs home and in through her door")
	t.check(door.locked and not door.open and door.house.has_point(Run.people.wenna.at), "and locks it behind her")
	Run.P.position = door.step() + Vector2(60, 20)
	await t.step(20)
	await t.shot("v0761-locked.png")
	await t.tap("interact")
	t.check(not door.open, "you can't open it")
	var r0: float = Save.d.rested
	Run.P.position = door.step()
	await t.step(30)
	t.check(Save.d.rested > r0 and Save.d.gifts.has("wenna"), "the bundle on the step gives rest")
	# you in her house: she runs off across the fields instead
	await t.from_save("rep-alarm", "cinder", wenna + Vector2(600, 0), {"word": [{"z": "cinder", "k": "bad", "n": 70, "at": 0, "f": "roads"}]})
	await t.step(5)
	Run.E.clear()
	Run.P.position = wenna + Vector2(300, 0)
	await t.step(30)
	Run.P.position = Settle.home_of("wenna").hide_at[0]
	await t.step(150)
	t.check(ZoneMarks.gone("wenna") and not Run.people.wenna.has("inside") and not Settle.home_of("wenna").locked, "you got in first: she flees across the fields and never locks you in")
	# once a day: come back, she flees again, no bundle
	await t.from_save("rep-alarm", "cinder", wenna + Vector2(600, 0), {"word": [{"z": "cinder", "k": "bad", "n": 70, "at": 0, "f": "roads"}], "gifts": {"wenna": 0}, "rested": 0})
	await t.step(5)
	Run.E.clear()
	Run.P.position = wenna + Vector2(300, 0)
	for i in 500:
		if ZoneMarks.gone("wenna"): break
		await t.step(1)
	Run.P.position = Settle.home_of("wenna").step()
	await t.step(5)
	t.check(ZoneMarks.gone("wenna") and Save.d.rested == 0, "but only once a day")


func _guard() -> void:
	await t.from_save("rep-guards", "hub", Vector2(1500, 1268))
	var n := 0
	while not Run.people.harl.has("warned") and n < 1200:
		await t.step(10)
		n += 10
	t.check(Run.people.harl.has("warned"), "the guards are after you: Harl comes to you and warns you")
	t.check(Run.people.harl.get("say", "") == tr(KarmaData.GUARD_WARN), "\"%s\"" % Run.people.harl.get("say", ""))
	await t.shot("v0641-warned.png")
	Run.last_cast = Run.time  # a spell, in his village
	n = 0
	while Run.escort.is_empty() and n < 60:
		await t.step(2)
		n += 2
	t.check(not Run.escort.is_empty() and Karma.barred("hub"), "you cast: he walks you out, and Hollowmere bars you for a day")
	await t.step(60)
	await t.shot("v0641-escort.png")
	n = 0
	var took := 0.0
	while Save.d.zone == "hub" and n < 1800:
		took = Run.escort.get("t", took)
		await t.step(10)
		n += 10
	t.check(Save.d.zone != "hub" and Run.escort.is_empty(), "out on the road (%s)" % Save.d.zone)
	t.check(took < KarmaData.ESCORT_LONG - 1, "walked out through the streets, not put out at the end (%.1f s)" % took)
	# back to the gate: it won't let you in
	var road: String = Save.d.zone
	var back = WorldData.ZONES[road].exits.filter(func(e): return e.to == "hub")[0]
	Run.P.position = Vector2(back.x + back.w / 2.0, back.y + back.h / 2.0)
	main.world.test_input = {"move": (Run.P.position - Vector2(WorldData.ZONES[road].spawn[0], WorldData.ZONES[road].spawn[1])).normalized()}
	await t.step(30)
	main.world.test_input = {}
	t.check(Save.d.zone == road, "the gate stays shut to you until tomorrow")
	Save.d.played += KarmaData.DAY
	t.check(not Karma.barred("hub"), "a day later, it opens again")

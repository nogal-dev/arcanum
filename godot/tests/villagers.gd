extends RefCounted
## v0.63.1: villagers carry themselves by what their place thinks of you. Hated, they turn their backs and step away;
## wary, they watch you from afar; famous and liked, they come to meet you; the alarm empties the village; infamous where
## there are no guards, they flee and leave a bundle that gives rest once a day.
## Run one part alone: node tools/godot/test.mjs villagers <part>

const PARTS := ["cold", "watched", "famous", "alarm", "fear"]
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
	var wenna := Vector2(1250, 1320)
	await t.from_save("rep-alarm", "cinder", wenna + Vector2(600, 0), {"word": [{"z": "cinder", "k": "bad", "n": 70, "at": 0, "f": "roads"}]})
	await t.step(5)
	Run.E.clear()
	Run.P.position = wenna + Vector2(300, 0)
	await t.step(30)
	t.check(Run.people.wenna.fled, "no guards here: Wenna flees when you come near")
	await t.shot("v0631-flee.png")
	await t.step(120)
	t.check(ZoneMarks.gone("wenna"), "and is gone")
	var r0: float = Save.d.rested
	Run.P.position = wenna
	await t.step(5)
	t.check(Save.d.rested > r0 and Save.d.gifts.has("wenna"), "the bundle she left gives rest")
	# once a day: come back, she flees again, no bundle
	await t.from_save("rep-alarm", "cinder", wenna + Vector2(600, 0), {"word": [{"z": "cinder", "k": "bad", "n": 70, "at": 0, "f": "roads"}], "gifts": {"wenna": 0}, "rested": 0})
	await t.step(5)
	Run.E.clear()
	Run.P.position = wenna + Vector2(300, 0)
	await t.step(150)
	Run.P.position = wenna
	await t.step(5)
	t.check(Save.d.rested == 0, "but only once a day")

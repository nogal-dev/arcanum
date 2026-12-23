extends RefCounted
## A save from before v0.100.1, when the orb was called ball, loads with nothing lost.

var t


func run(runner) -> void:
	t = runner
	await t.from_save("rocks", "quarry", Vector2(3640, 2050), {})
	var s: Dictionary = JSON.parse_string(JSON.stringify(Save.d))
	s.xp.erase("orb")
	s.xp.ball = 777.0
	s.slots = [{"el": "fire", "form": "ball"}, {"el": "water", "form": "lance"}, {"el": null, "form": null}, {"el": null, "form": null}]
	s.picks = {"ball:3": 1, "fire:3": 0}
	s.runes = {"can": true, "have": ["seeking"], "unread": [], "on": {"fire:ball": ["seeking"]}, "chests": []}
	s.beasts = {"imp": {"atk": {"fire:ball": 4}, "facts": [], "lost": 0}}
	s.seen = ["ball", "lance"]
	s.name = "ball"
	s.notes = ["I threw a ball of water at it"]
	Save.use(s, 1)
	t.check(Save.d.xp.orb == 777.0 and not Save.d.xp.has("ball"), "its mastery is the orb's")
	t.check(Save.d.slots[0].form == "orb" and Save.d.slots[1].form == "lance", "its spells too")
	t.check(Save.d.picks.get("orb:3") == 1 and Save.d.picks.get("fire:3") == 0, "and what was chosen")
	t.check(Save.d.runes.on.has("fire:orb") and Save.d.beasts.imp.atk.has("fire:orb"), "the runes on it, and what you know of who throws it")
	t.check(Save.d.seen == ["orb", "lance"], "what you have seen")
	t.check(Save.d.name == "ball" and Save.d.notes[0].contains("ball"), "but not your name, nor what is written")
	var before: float = Save.d.xp.orb
	Save.use(JSON.parse_string(JSON.stringify(Save.d)), 1)
	t.check(Save.d.xp.orb == before, "and a new one loads as it is")

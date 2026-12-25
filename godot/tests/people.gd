extends RefCounted
## The Relationships tab of the Journal (docs/relaciones.md): everyone who can matter has their texts, pages open by
## dealings and not by talking, what is heard is written down, old saves are read whole, and the pages and their links.
## Run one part alone: node tools/godot/test.mjs people <part>

const PARTS := ["data", "live", "guilds", "lamps", "bell", "old", "pages"]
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


func _keys(id: String) -> Array: return People.entries(id).map(func(e): return e.k)


## Every line the game's scripts can say, to check that what we listen for is really said.
func _all_words() -> String:
	var out := ""
	for f in ["world_data", "lamp_data", "guild_data", "guild_ash_data", "hall_data", "glass_data", "proof_data", "wire_data", "kiln_data", "hush_words", "quarry_words"]: out += FileAccess.get_file_as_string("res://data/%s.gd" % f)
	return out


func _data() -> void:
	await t.from_save("new")
	var ids := []
	for g in PeopleData.GROUPS: ids += g[1]
	t.check(ids.all(func(id): return not People.npc(id).is_empty() and PeopleData.WHO.has(id) and PeopleData.WHERE.has(id) and PeoplePages.picture(id) != null), "everyone in the book exists, with a portrait and their texts")
	t.check(PeopleData.WHO.size() == ids.size() and PeopleData.WHERE.size() == ids.size(), "and nobody has texts without a place in the book (%d people)" % ids.size())
	t.check(WorldData.QUESTS.all(func(q): return ids.has(q.giver) and PeopleData.QUESTS.has(q.id)), "whoever gives a quest has a page, and every quest its lines")
	t.check(TroubleData.TROUBLES.all(func(x): return ids.has(x.who)), "whoever is in trouble has a page")
	var words := _all_words()
	var lost := PeopleData.HEARD.keys().filter(func(k): return not words.contains(PeopleData.HEARD[k].line))
	t.check(lost.is_empty(), "what can be heard is really said in the game %s" % [lost])
	t.check(PeopleData.HEARD.values().all(func(h): return ids.has(h.about) and not People.npc(h.from).is_empty()), "by someone, about someone with a page")
	TranslationServer.set_locale("es")
	var same := []
	for f in [PeopleData.WHO.values().reduce(func(a, x): return a + x.map(func(w): return w[1]), []), PeopleData.HEARD.values().map(func(h): return h.say),
		PeopleData.QUESTS.values().reduce(func(a, x): return a + x, []), PeopleData.LOG.values().reduce(func(a, x): return a + x, [])]:
		same += f.filter(func(s): return s != "" and People.T(s) == s)
	t.check(same.is_empty(), "all of it in Spanish too %s" % [same])


func _live() -> void:
	await t.from_save("new")
	t.check(People.groups().is_empty(), "a new game begins with nobody")
	Quests.talk("ysolde", func(): pass, func(): pass)
	People.sync()
	t.check(People.groups().is_empty(), "talking gives nobody a page")
	People.hear(People.T("Maren was a battle mage once, you know. She will not talk about it."))
	t.check(People.heard("maren_mage") and not People.known("maren") and People.unread() == 0, "what is said of someone is remembered before they have a page")
	# Tobin's first quest, taken by talking to him
	var d: Dictionary = Quests.talk("tobin", func(): pass, func(): pass)
	d.options[0].fn.call()
	t.check(_keys("tobin") == ["q:q1"] and People.unread() == 1 and People.pending("tobin").size() == 1, "taking his quest opens Tobin's page, with something to do %s" % [_keys("tobin")])
	Save.d.quests.q1.state = "ready"
	t.check(People.thread("tobin")[0].now and People.thread("tobin")[0].line == People.T(PeopleData.QUEST_READY), "done, it still has to be handed in")
	Save.d.quests.q1.state = "done"
	Save.d.quests.q2 = {"state": "done", "n": 1, "got": ["colossus"]}
	Save.d.played = 7300.0
	Save.save()
	t.check(_keys("tobin") == ["q:q1", "q:q2"] and People.pending("tobin").is_empty() and People.thread("tobin")[1].line.contains(People.T(WorldData.ENEMIES.colossus.name)), "the next one follows on the same thread, and says who fell")
	Save.save()
	t.check(People.entries("tobin").size() == 2 and People.entries("tobin")[1].at == 7300.0, "each thing is noted once, with its moment")
	# Maren teaches, and tells
	Save.d.lessons.append("nova")
	Save.save()
	t.check(People.told("maren").size() == 1 and People.taught("maren").size() == 1, "Maren's page opens with her lesson, and what Ysolde said was waiting in it")
	People.add("maren", "tale")
	People.add("maren", "tale")
	t.check(People.who("maren").size() == 2 and _keys("maren").count("tale") == 1, "her tale is written once in who she is")
	# a trouble, by how it ends
	Save.d.troubles.farmfire = {"state": "lost", "at": 0.0, "razed": false}
	People.sync()
	Save.d.troubles.farmfire = {"state": "done", "at": 0.0, "el": "water"}
	People.sync()
	t.check(_keys("pell") == ["t:farmfire:lost", "t:farmfire:done"] and People.thread("pell")[1].line.contains(People.T("Water").to_lower()), "Pell's fire: lost once, saved with water the next time")
	t.check(not People.known("harl") and not People.known("bram"), "nobody else has a page")


func _guilds() -> void:
	await t.from_save("mid", "", Vector2.ZERO, {"karma": 40.0})
	Guild.join("sun")
	t.check(_keys("porter") == ["join:sun"], "joining the Order opens its doorkeeper's page")
	Save.d.guild.rank = 2
	Save.d.guild.met_gm = true
	Save.d.quests.c_page = {"state": "done", "n": 1}
	Save.save()
	t.check(_keys("master") == ["q:c_page", "rank:sun:1", "rank:sun:2"] and People.known("grandmaster") and People.known("archivist"), "the work, the ranks, the Grand Master and Thessaly's page")
	Save.d.guild.cloak_off = true
	Save.save()
	Save.d.guild.cloak_off = false
	Save.save()
	Guild.leave()
	Guild.join("sun")
	t.check(_keys("porter") == ["join:sun", "off:sun", "on:sun", "left:sun", "join:sun"], "what comes and goes is noted each time %s" % [_keys("porter")])
	Save.d.runes = {"can": false, "have": [], "unread": ["trail"], "on": {}, "chests": [], "errand": "asked"}
	Save.save()
	t.check(People.pending("artificer").size() == 1, "Brannoc waits for his chisels")
	Save.d.runes.errand = "found"
	Save.d.runes.proven = true
	Save.d.runes.can = true
	Save.save()
	t.check(_keys("artificer") == ["errand", "trial", "runes"] and People.pending("artificer").is_empty() and not People.known("blood_sorcerer"), "then his trial, and the runes")
	# the stranger's letter, before you know of the Circle
	await t.from_save("new", "", Vector2.ZERO, {"karma": -45.0})
	People.sync()
	Quests.talk("contact", func(): pass, func(): pass).options[0].fn.call()
	t.check(_keys("contact") == ["letter"], "the stranger's letter opens their page")
	t.check(People.groups() == [[PeopleData.STRANGERS, ["contact"]]] and People.where("contact") == People.T(PeopleData.WHERE_UNKNOWN), "the Contact doesn't give the Circle away")
	Guild.join("ash")
	t.check(People.groups()[0][0] == "The Circle of Ash" and People.where("contact") != People.T(PeopleData.WHERE_UNKNOWN), "until you are one of them")
	Save.d.runes.can = true
	Save.save()
	t.check(_keys("blood_sorcerer") == ["runes"], "and there it is Ilsabet who teaches the runes")


func _lamps() -> void:
	await t.from_save("mid")
	Save.d.quests.lamps = {"state": "active", "n": 0}
	Save.d.lamps = {"state": "night", "trails": {}, "drunk": [], "nit": "held", "out": false, "told": false, "slept": -1e9}
	Save.save()
	t.check(_keys("urchin") == ["nit:held"] and _keys("lamplighter") == ["q:lamps"], "Wick's quest, and Nit in the barracks")
	Save.d.lamps.nit = "free"
	Save.save()
	t.check(_keys("urchin") == ["nit:held", "nit:freed"] and _keys("gate_sergeant") == ["vouch"], "getting him out is another thing, on his page and on the sergeant's")
	People.hear(People.T(LampData.SERGEANT_STAMP).format({"nit": People.T(LampData.SERGEANT_NIT.accused)}))
	t.check(People.told("urchin").size() == 1, "what is said inside a longer speech is heard too")


## The commissions of the capital's workshops: the first is Ottar's bell.
func _bell() -> void:
	await t.from_save("mid")
	Save.d.quests.bell = {"state": "active", "n": 0}
	Save.save()
	t.check(_keys("founder") == ["q:bell"] and People.pending("founder").size() == 1, "Ottar's commission opens his page")
	Save.d.quests.bell.state = "done"
	Save.save()
	t.check(_keys("founder") == ["q:bell", "throw"] and People.taught("founder").size() == 1, "and he teaches you to throw")
	Save.d.quests.glass = {"state": "done", "n": 0}
	Save.d.quests.ram = {"state": "done", "n": 0}
	Save.save()
	t.check(_keys("glassblower") == ["q:glass", "breath"] and People.taught("glassblower").size() == 1, "Ilvo, to hold and to let go")
	t.check(_keys("prover") == ["q:ram", "stand"] and People.taught("prover").size() == 1, "Stane, to stand firm")
	Save.d.quests.wire = {"state": "done", "n": 0}
	Save.save()
	t.check(_keys("wiredrawer") == ["q:wire", "past"] and People.taught("wiredrawer").size() == 1, "Yorre, to look past what you hit")
	Save.d.quests.kilns = {"state": "done", "n": 0}
	Save.save()
	t.check(_keys("potter") == ["q:kilns", "ground"] and People.taught("potter").size() == 1, "Madda, to choose your ground")


func _old() -> void:
	# a save from before: everything read, with no dates and no notices
	await t.from_save("late", "", Vector2.ZERO, {"runes": {"can": true, "have": [], "unread": [], "on": {}, "chests": [], "proven": true, "errand": "found"}})
	t.check(_keys("tobin") == ["q:q1", "q:q2", "q:q3", "q:q4"] and _keys("maren").size() == 5, "an old save has its pages: Tobin %s, Maren %s" % [_keys("tobin"), _keys("maren")])
	t.check(People.unread() == 0 and People.since("tobin") == "", "without a pile of notices, and without inventing when")
	Save.d.troubles.farmfire = {"state": "done", "at": 0.0, "el": "sand"}
	Save.save()
	t.check(People.unread() == 1 and People.since("pell") != "", "and from then on, as any other")
	var kept: Dictionary = JSON.parse_string(JSON.stringify(Save.d))
	t.check(kept.people.pell.log[0].k == "t:farmfire:done", "the pages are in the save")


func _buttons(text: String) -> Array:
	return main.book.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and b.text == People.T(text))


func _pages() -> void:
	TranslationServer.set_locale("es")
	await t.from_save("fire-done", "", Vector2.ZERO, {"played": 9000, "lessons": ["nova", "lance", "element"], "heard": ["maren_mage", "maren_bram", "wick_years", "wick_steps", "pell_fences"],
		"quests": {"q1": {"state": "done", "n": 12}, "q2": {"state": "done", "n": 1, "got": ["colossus"]}, "q3": {"state": "active", "n": 0}, "lamps": {"state": "done", "n": 3}, "c_page": {"state": "done", "n": 1}, "c_rope": {"state": "active", "n": 0}},
		"guild": {"id": "sun", "rank": 1}, "karma": 40.0, "people": {},
		"lamps": {"state": "done", "trails": {}, "drunk": [], "nit": "free", "out": true, "told": true, "slept": -1e9},
		"runes": {"can": false, "have": [], "unread": ["trail"], "on": {}, "chests": [], "errand": "asked"}})
	People.add("maren", "tale")
	for id in ["tobin", "maren", "pell", "lamplighter", "master"]:
		main.book.open_section("journal", "people")
		main.book.go("people", id)
		await t.step(40)
		await t.shot("people-%s.png" % id)
		t.check(main.book.gsel == id and not People.rec(id).new, "%s's page opens, and is read" % id)
	main.book.go("people", "tobin")
	await t.step(20)
	var see := _buttons("See the quest")
	t.check(see.size() == 1, "what is still to be done has its button")
	if see: see[0].pressed.emit()
	await t.step(30)
	t.check(main.book.tab == "quests" and main.book.gsel == "q3", "which goes to the quest")
	await t.shot("people-quest.png")
	var back := _buttons("Who gave it")
	t.check(back.size() == 1, "and the quest has a way back to who asked for it")
	if back: back[0].pressed.emit()
	await t.step(30)
	t.check(main.book.tab == "people" and main.book.gsel == "tobin", "which goes to his page")
	main.book.go("people", "pell")
	await t.step(20)
	var deed := _buttons("See the deed")
	t.check(deed.size() == 1, "a trouble goes to its deed")
	if deed: deed[0].pressed.emit()
	await t.step(20)
	t.check(main.book.tab == "deeds" and main.book.gsel == "farmfire-990", "the right one")
	await t.from_save("new")
	main.book.open_section("journal", "people")
	await t.step(30)
	await t.shot("people-empty.png")
	TranslationServer.set_locale("en")
	main.book.refresh()
	await t.step(20)
	await t.shot("people-english.png")

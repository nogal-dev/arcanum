extends RefCounted
## Karma 0.1 (v0.54.9): saving Pell's farmhouse raises karma and leaves good word in the village; harm done knowingly
## (the field notes already say what the element does) costs karma, and darkness teaches from it, while a first,
## ignorant try costs nothing; word spreads along the roads, days per road, faster the graver the deed, and word from two
## places covers faster; the village turns cold (villagers, Maren, Tobin), or greets, remembers (with gifts) and
## celebrates you; the grimoire darkens or brightens.
## v0.63: every place keeps fame and opinion (rep: one test save per cell of the table).
## Run one part alone: node tools/godot/test.mjs karma <part>

const PARTS := ["solve", "knowing", "warn", "spread", "talk", "rep", "book"]
const HOUSE := Vector2(313, 1632)
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.card = {}
			Run.open_deed = {}
			Run.fixed_random = -1
			await call("_" + part)


func _cast_until(i: int, done: Callable, secs: float) -> void:
	var n := 0
	while not done.call() and n < secs * 60:
		Run.cds[i] = 0
		if not Run.trouble.is_empty() and Run.trouble.after < 0: Spells.cast_slot(i, HOUSE.x, HOUSE.y)
		await t.step(1)
		n += 1


func _over() -> bool: return Run.trouble.is_empty() or Run.trouble.after >= 0


func _rows() -> Array:
	return Save.d.deeds[-1].rows if not Save.d.deeds.is_empty() else Run.card.get("rows", [])


func _has_row(start: String) -> bool:
	return _rows().any(func(r): return String(r[0]).begins_with(start))


func _solve() -> void:
	await t.from_save("fire")
	await t.step(5)
	t.check(Karma.value() == 0.0 and Karma.band()[1] == "Balanced", "a new mage is balanced")
	await _cast_until(0, _over, 30)
	t.check(Save.d.troubles.farmfire.fit == "perfect", "water puts it out: perfect")
	t.check(is_equal_approx(Karma.value(), KarmaData.SOLVE.perfect), "a perfect rescue gives karma (%.1f)" % Karma.value())
	t.check(_has_row(tr("Karma")), "the reward says so, on its own line")
	t.check(Karma.standing("hub") > 0 and Karma.known("hub", "good") == KarmaData.WORD_SOLVE.perfect, "good word starts in Hollowmere at once")
	t.check(Karma.known("cinder", "good") < 1, "but Cinder Road hasn't heard yet")


func _knowing() -> void:
	# You already know wind fans flames; fanning them anyway is a choice. Darkness teaches from it.
	await t.from_save("fire", "", Vector2.ZERO, {"notes": ["fire:wind"], "karma": -60.0})
	await t.step(5)
	var wind0: float = Save.d.xp.wind
	Run.trouble.v = 50
	for k in 4:
		Run.cds[2] = 0
		Spells.cast_slot(2, HOUSE.x, HOUSE.y)
		await t.step(30)
	t.check(Run.trouble.knowing.get("wind", 0.0) > 0, "harm with known wind is counted as knowing")
	t.check(Save.d.xp.wind > wind0, "darkness teaches wind from it (%.1f → %.1f)" % [wind0, Save.d.xp.wind])
	await _cast_until(0, _over, 40)
	t.check(Save.d.troubles.farmfire.state == "done", "then water saves it")
	t.check(_has_row(tr("Karma: {why}").split("{")[0]), "the reward says what it cost and why")
	t.check(_has_row(tr("Darkness taught you")), "and what darkness taught")
	t.check(Karma.value() < -60 + KarmaData.SOLVE.perfect, "karma: the harm outweighs part of the rescue (%.1f)" % Karma.value())
	t.check(Karma.known("hub", "bad") > 0, "bad word too, where it happened")
	# not knowing costs nothing: a first try with fire teaches, and only then is it known
	await t.from_save("fire")
	await t.step(5)
	Run.cds[1] = 0
	Spells.cast_slot(1, HOUSE.x, HOUSE.y)
	await t.step(30)
	t.check(Run.trouble.knowing.is_empty(), "a first, ignorant try with fire costs no karma")
	t.check(Save.d.notes.has("fire:fire"), "but now you know what fire does")


## v0.62.1: the first harm with an element warns instead of costing karma, once; the field notes keep a cracked seal;
## creating with that element shares the warning; a malign conjuring counts from the first time, unwarned.
func _warn() -> void:
	await t.from_save("fire")
	await t.step(5)
	var line: String = TroubleData.WARN.fire.fire
	Run.cds[1] = 0
	Spells.cast_slot(1, HOUSE.x, HOUSE.y)
	await t.step(24)
	t.check(Save.d.warned.has("fire:fire"), "the first fire on the farmhouse is remembered as warned")
	t.check(Run.TX.any(func(x): return x.s == line), "and the warning shows in the world")
	await t.shot("v0621-warning.png")
	var shown := Run.TX.filter(func(x): return x.s == line).size()
	t.check(shown == 1, "once (%d)" % shown)
	t.check(Run.trouble.knowing.is_empty(), "the warned try costs no karma")
	for i in 3:
		Run.cds[1] = 0
		Spells.cast_slot(1, HOUSE.x, HOUSE.y)
		await t.step(30)
	t.check(Run.trouble.knowing.get("fire", 0.0) > 0, "from then on fire on it counts")
	t.check(Run.TX.filter(func(x): return x.s == line).size() <= 1 and Save.d.warned.size() == 1, "and it doesn't warn again")
	# creating fire there shares that warning: no second warning, it counts at once
	var before: float = Run.trouble.knowing.fire
	Troubles.conjure("fire", "create")
	await t.step(2)
	t.check(Run.trouble.knowing.fire > before, "conjuring more fire counts at once, already warned")
	# a malign conjuring counts from the first time, with no warning
	await t.from_save("fire")
	await t.step(5)
	Troubles.conjure("plant", "create")
	await t.step(2)
	t.check(Run.trouble.knowing.get("plant", 0.0) > 0, "the malign brambles count from the first time")
	t.check(not Save.d.warned.has("fire:plant"), "with no warning")
	# a new case with no line of its own gets the general one
	Save.d.warned.clear()
	Troubles.warn({"id": "nowhere"}, "fire")
	t.check(Run.TX.any(func(x): return x.s == TroubleData.WARN_ANY), "a case with no line gets the general warning")
	t.check(TroubleData.WARN.values().all(func(w): return w.values().all(func(s): return tr(s) != s or TranslationServer.get_locale().begins_with("en"))), "every warning has its translation")
	# the field notes: a cracked seal beside fire
	Save.d.warned = ["fire:fire"]
	Save.d.notes = ["fire:fire", "fire:water"]
	main.book.open_section("journal", "notes")
	main.book.gsel = "fire"
	await t.step(40)
	await t.shot("v0621-notes-seal.png")
	t.check(true, "the field notes show the seal (see the picture)")
	main.book.close()
	await t.step(10)


func _spread() -> void:
	await t.from_save("fire", "", Vector2.ZERO, {"word": []})
	var day := KarmaData.DAY
	t.check(Karma.roads("cinder", "hub") == 1 and Karma.roads("cinder", "crag") == 2, "roads: Cinder is one road from Hollowmere, two from Galecrag")
	Karma.word("cinder", "bad", 20)
	var at := Karma.arrival("cinder", "hub", 20)
	t.check(at >= day * .5, "word takes at least half a day to cross a road (%.1f days)" % (at / day))
	Save.d.played += at * .5
	t.check(Karma.known("hub", "bad") == 0.0, "halfway, Hollowmere hasn't heard")
	Save.d.played += at * .5
	t.check(is_equal_approx(Karma.known("hub", "bad"), 20 * KarmaData.FALLOFF), "then it arrives, weaker for the road")
	t.check(Karma.known("crag", "bad") == 0.0, "Galecrag, one road further, hasn't heard yet")
	Save.d.played += at
	t.check(is_equal_approx(Karma.known("crag", "bad"), 20 * pow(KarmaData.FALLOFF, 2)), "a road later it has, weaker still")
	t.check(Karma.arrival("cinder", "hub", 60) < at * .6, "grave deeds travel faster")
	# two places: Saltmarsh hears from both, sooner and stronger
	Save.d.word = []
	Karma.word("cinder", "bad", 30)
	Save.d.played += day * 4
	var one := Karma.known("marsh", "bad")
	Save.d.word = []
	Save.d.played -= day * 4
	Karma.word("cinder", "bad", 30)
	Karma.word("crag", "bad", 30)
	Save.d.played += day * 4
	t.check(Karma.known("marsh", "bad") > one * 1.9, "deeds in two places cover more, like two tides joining (%.1f vs %.1f)" % [Karma.known("marsh", "bad"), one])


func _talk() -> void:
	await t.from_save("q1-ready", "hub", Vector2.ZERO, {"word": []})
	await t.step(3)
	var none := func(): pass
	Run.fixed_random = .1
	t.check(Karma.stage("hub")[1] == "unknown", "nobody has heard of you yet")
	var bram := Quests.talk("bram", none, none)
	t.check(not KarmaData.LINES.cold.has(bram.text), "Bram talks as usual")
	Karma.word("hub", "bad", 20)
	t.check(Karma.stage("hub")[1] == "cold", "bad word here: they keep away from you")
	bram = Quests.talk("bram", none, none)
	t.check(bram.text == tr(KarmaData.LINES.cold[0]), "Bram turns you away")
	t.check(Quests.talk("maren", none, none).text == tr(KarmaData.MAREN_COLD), "Maren won't teach you")
	var tobin := Quests.talk("tobin", none, none)
	t.check(tobin.text.begins_with(tr(WorldData.QUESTS[0].name)), "Tobin still pays what you finished")
	Karma.word("hub", "bad", 10)
	t.check(Karma.stage("hub")[1] == "guards", "worse: the guards are after you")
	t.check(Quests.talk("harl", none, none).text == tr(KarmaData.GUARD_LINES.guards[0]), "Harl tells you to leave")
	Save.d.word = []
	Karma.word("hub", "good", 20)
	t.check(Karma.stage("hub")[1] == "greeted", "good word: they greet you")
	t.check(Quests.talk("bram", none, none).text == tr(KarmaData.LINES.greeted[0]), "Bram greets and thanks you")
	Karma.word("hub", "good", 20)
	t.check(Karma.stage("hub")[1] == "remembered", "more: they remember you")
	var rest0: float = Save.d.rested
	t.check(Quests.talk("bram", none, none).text == tr(KarmaData.GIFT_LINES[0]), "and now and then someone gives you something for the road")
	t.check(Save.d.rested > rest0, "rest: double mastery and experience for a while")
	t.check(Quests.talk("bram", none, none).text != tr(KarmaData.GIFT_LINES[0]), "but only once a day from each person")
	# famous: the word gets to places before you do
	Save.d.word = []
	Karma.word("cinder", "good", 100)
	Save.d.played += Karma.arrival("cinder", "hub", 100)
	t.check(Karma.stage("hub")[1] == "famous", "great deeds elsewhere: you are famous here before you arrive")
	Run.fixed_random = -1


## Fame and opinion: one test save per cell of the table.
func _rep() -> void:
	var none := func(): pass
	var fames := {"greeted": "heard", "eyed": "heard", "cold": "heard", "remembered": "known", "watched": "known", "guards": "known", "famous": "famous", "feared": "famous", "alarm": "famous"}
	var views := {"greeted": "liked", "remembered": "liked", "famous": "liked", "eyed": "wary", "watched": "wary", "feared": "wary", "cold": "hated", "guards": "hated", "alarm": "hated"}
	for cell in fames:
		await t.from_save("rep-" + cell, "hub", Vector2.ZERO)
		await t.step(2)
		Run.fixed_random = .9  # no gift, and the remark comes from the first line
		var st := Karma.stage("hub")
		t.check(st[1] == cell and Karma.fame("hub")[1] == fames[cell] and Karma.view("hub")[1] == views[cell], "%s: fame %s, opinion %s (got %s, %s, %s)" % [cell, fames[cell], views[cell], st[1], Karma.fame("hub")[1], Karma.view("hub")[1]])
		var lines: Array = KarmaData.LINES.get(cell, [])
		Run.fixed_random = .1
		var said: String = Quests.talk("bram", none, none).text
		if cell in ["remembered", "famous"]: t.check(said == tr(KarmaData.GIFT_LINES[0]), "%s: Bram gives you something for the road" % cell)
		else: t.check(said == tr(lines[0]), "%s: Bram says \"%s\"" % [cell, said])
		Run.fixed_random = .9  # Maren neither gives a gift nor just chats: she teaches
		var tobin: String = Quests.talk("tobin", none, none).text
		var maren: String = Quests.talk("maren", none, none).text
		if cell in KarmaData.HOSTILE:
			t.check(tobin == tr(KarmaData.TOBIN_COLD) and maren == tr(KarmaData.MAREN_COLD), "%s: Tobin and Maren turn you away" % cell)
		elif cell in KarmaData.WARY:
			t.check(tobin.begins_with(tr(KarmaData.TOBIN_WARY)) and maren.begins_with(tr(KarmaData.MAREN_WARY)), "%s: Tobin and Maren help you, warily" % cell)
		else:
			t.check(not tobin.begins_with(tr(KarmaData.TOBIN_WARY)) and maren == tr("Magic is learned by using it and by facing it. But an old woman can save you some bruises. What would you learn?"), "%s: Tobin and Maren help you as usual" % cell)
		if cell == "watched":
			main.book.open_section("self")
			await t.step(20)
			await t.shot("v063-rep-self.png")
			main.book.close()
			await t.step(5)
	Run.fixed_random = -1
	# good and bad don't cancel out: a lot of both is fame, not oblivion
	Save.d.word = []
	Karma.word("hub", "good", 20)
	Karma.word("hub", "bad", 20)
	t.check(Karma.standing("hub") == 0.0 and Karma.stage("hub")[1] == "watched", "saving and burning in one place: they know you well, and watch you")
	# a deed to someone the place has nothing to do with only adds fame
	Save.d.word = []
	Karma.word("hub", "good", 20)
	Karma.word("hub", "bad", 50, "strangers")
	t.check(Karma.fame("hub")[1] == "famous" and Karma.view("hub")[1] == "liked", "harm to strangers makes you famous here, not hated")
	t.check(Karma.relation("roads", "roads") == 1.0 and Karma.relation("roads", "strangers") == 0.0, "a faction is its own friend, and others are not its business")


func _book() -> void:
	await t.from_save("mid", "cinder")
	await t.step(30)
	Run.E.clear()
	var cam: Camera2D = main.world.camera
	cam.zoom *= 3.5
	await t.step(60)
	var at: Vector2 = t.get_viewport().get_final_transform() * Run.P.get_global_transform_with_canvas().origin
	FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../test/karma-at.txt"), FileAccess.WRITE).store_string("%d %d" % [at.x, at.y])
	for k in [-100.0, 0.0, 100.0]:
		Save.d.karma = k
		await t.step(4)
		await t.shot("karma-book-%d.png" % roundi(k))
	Save.d.karma = -100.0
	t.check(HeldBook.leather().get_luminance() < Color(Rules.ROBES[Save.d.get("robe", "purple")]).get_luminance(), "darkness blackens the grimoire's leather")
	main.book.open_section("self")
	await t.step(20)
	await t.shot("karma-self.png")
	t.check(true, "the Self page shows what you are")
	main.book.close()
	await t.step(5)

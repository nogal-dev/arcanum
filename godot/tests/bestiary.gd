extends RefCounted
## The bestiary (docs/bestiary.md): pages that open and fill as you meet, face, defeat and understand each creature, what
## understanding gives, the red signs before an attack you understand, old saves, and the pages in the Journal.
## Run one part alone: node tools/godot/test.mjs bestiary <part>

const PARTS := ["data", "live", "learn", "masters", "signs", "old", "pages"]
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
	Save.settings.foretell = true


## A creature of our own near the mage, alone in the zone and standing still until told otherwise.
func _lone(id: String, off := Vector2(220, 0), tier := "normal") -> Enemy:
	for e in Run.E.duplicate(): e.queue_free()
	Run.E.clear()
	for l in [Run.TE, Run.PR, Run.WV, Run.TR, Run.EO]: l.clear()
	var e := Enemy.make(id, t.player().position + off, 3, tier)
	main.world.add_creature(e)
	return e


## Every creature you can meet has its notes, its lines and its place, in both languages.
func _data() -> void:
	await t.from_save("mid")
	var all := {}
	for z in WorldData.ZONES:
		for id in Bestiary.natives(Bestiary.place_of(z)): all[id] = true
	for id in BanditData.KINDS: all[id] = true
	t.check(all.keys().all(func(id): return Bestiary.has(id)), "every creature of the world has a page (without: %s)" % [all.keys().filter(func(id): return not Bestiary.has(id))])
	t.check(BestiaryData.NOTES.keys().all(func(id): return all.has(id) != BestiaryData.WAITING.has(id)), "every page belongs to a creature you can meet (lost: %s)" % [BestiaryData.NOTES.keys().filter(func(id): return not all.has(id))])
	print("   %d creatures" % all.size())
	var no_line := []
	for id in all:
		for a in Bestiary.attacks(id):
			if not BestiaryData.FORMS.has(a.form) or (a.el == "" and not BestiaryData.BLOWS.has(a.form)): no_line.append(id + ":" + a.form)
	t.check(no_line.is_empty(), "every attack has its line %s" % [no_line])
	var was: String = Save.settings.lang
	var same := []
	TranslationServer.set_locale("es")
	for id in BestiaryData.NOTES:
		for n in BestiaryData.NOTES[id]:
			if Bestiary.T(n) == n: same.append(id)
	t.check(same.is_empty() and Bestiary.T("Continue") == "Continuar", "both tables of words answer in Spanish %s" % [same])
	Save.d.gender = "f"
	t.check(Bestiary.T("{el} mage") == "Maga de {el}", "and words still change with your mage's gender: %s" % Bestiary.T("{el} mage"))
	TranslationServer.set_locale("en")
	t.check(Bestiary.T("Understood attack") == "Understood", "the English table is read too")
	TranslationServer.set_locale(was if was != "" else "es")


## In the game: seeing it opens its page; its orb, taken, writes down that attack; the count goes up when it falls.
func _live() -> void:
	await t.from_save("mid", "quarry")
	Save.d.beasts = {}
	var e := _lone("imp", Vector2(900, 0))
	await t.step(5)
	t.check(Bestiary.stage("imp") == Bestiary.UNKNOWN, "far away it is still unknown")
	e.position = t.player().position + Vector2(230, 0)
	await t.step(5)
	t.check(Bestiary.stage("imp") == Bestiary.GLIMPSED and Bestiary.rec("imp").at == "quarry", "in sight: glimpsed, at the place where you met it")
	e.cd = 0
	for i in 40:
		await t.step(10)
		t.player().hp = 100
		if Bestiary.points("imp", "fire", "orb") > 0: break
	t.check(Bestiary.points("imp", "fire", "orb") >= 1 and Bestiary.stage("imp") == Bestiary.FACED, "its orb reached you: faced (%d points)" % Bestiary.points("imp", "fire", "orb"))
	e.hp = 1
	Combat.hit_enemy(e, 50, "water", Rules.mods_for("water", "orb"))
	await t.step(3)
	t.check(Bestiary.beaten("imp") == 1 and int(Bestiary.rec("imp").lv) == 3, "defeated once, at level 3")
	# each kind of attack remembers who cast it
	for q in [["brute", "TE", "nova"], ["devil", "WV", "wave"], ["lurker", "TR", "trap"]]:
		var id: String = q[0]
		var b := _lone(id, Vector2(90, 0))
		b.cd = 0
		b.aggro = true
		var ok := false
		for i in 60:
			await t.step(1)
			t.player().hp = 100
			if Run.get(q[1]).any(func(x): return x.get("who", "") == id): ok = true
			if ok: break
		t.check(ok, "the %s of a %s remembers who cast it" % [q[2], id])


## Points: a hit 1, a dodge or a block 2, a perfect one 3; understanding all and defeating it once teaches its magic, once.
func _learn() -> void:
	await t.from_save("new", "quarry", Vector2.ZERO, {"levels": {"fire": 2, "orb": 2}})
	Save.d.beasts = {}
	Bestiary.faced("imp", "fire", "orb", BestiaryData.HIT)
	Combat.dodged("fire", "orb", false, "imp")
	Combat.dodged("fire", "orb", true, "imp")
	t.check(Bestiary.points("imp", "fire", "orb") == 6, "a hit, a dodge and a perfect dodge: 1 + 2 + 3 = %d" % Bestiary.points("imp", "fire", "orb"))
	Bestiary.faced("imp", "frost", "orb", 5)
	t.check(Bestiary.rec("imp").atk.size() == 1, "an attack it doesn't have is not written")
	Combat.dodged("fire", "orb", true, "imp")
	Combat.dodged("fire", "orb", true, "imp")
	t.check(Bestiary.reads("imp", "fire", "orb") and Bestiary.stage("imp") == Bestiary.FACED, "its attack understood, but it hasn't been defeated")
	var f0: float = Save.d.xp.fire
	var b0: float = Save.d.xp.orb
	Bestiary.fell(Enemy.make("imp", Vector2.ZERO, 4))
	t.check(Bestiary.stage("imp") == Bestiary.UNDERSTOOD, "defeated: understood")
	t.check(Save.d.xp.fire - f0 >= BestiaryData.GAIN and Save.d.xp.orb - b0 >= BestiaryData.GAIN, "it taught fire (+%.0f) and orb (+%.0f)" % [Save.d.xp.fire - f0, Save.d.xp.orb - b0])
	f0 = Save.d.xp.fire
	Bestiary.fell(Enemy.make("imp", Vector2.ZERO, 5, "elite"))
	t.check(Save.d.xp.fire == f0 and Bestiary.rec("imp").elite == 1 and Bestiary.beaten("imp") == 2, "only once; the elite is counted apart")
	# outlaws: their blows can be understood and teach nothing; the cultist's magic does, whatever its element
	var x0: float = Save.d.xp.values().reduce(func(a, b): return a + b, 0.0)
	for i in 4: Combat.dodged("", "strike", true, "thug")
	Bestiary.fell(Enemy.make("thug", Vector2.ZERO, 4))
	t.check(Bestiary.stage("thug") == Bestiary.UNDERSTOOD and is_equal_approx(x0, Save.d.xp.values().reduce(func(a, b): return a + b, 0.0)), "a thug understood teaches no magic")
	f0 = Save.d.xp.fire
	for i in 4:
		Bestiary.faced("cultist", "fire", "orb", 3)
		Bestiary.faced("cultist", "fire", "lance", 3)
	Bestiary.fell(Enemy.make("cultist", Vector2.ZERO, 4))
	t.check(Bestiary.stage("cultist") == Bestiary.UNDERSTOOD and Save.d.xp.fire > f0, "a cultist of fire teaches fire")
	# derived magic you haven't opened stops at the cap of facing it
	for a in Bestiary.attacks("rimeheart"):
		for i in 4: Bestiary.faced("rimeheart", a.el, a.form, 3)
	Bestiary.fell(Enemy.make("rimeheart", Vector2.ZERO, 6, "boss"))
	t.check(Bestiary.stage("rimeheart") == Bestiary.UNDERSTOOD and Rules.level_of("frost") <= Combat.FACING_CAP and Save.d.xp.frost > 0, "a guardian's derived magic keeps the facing cap (frost %d)" % Rules.level_of("frost"))
	# saved and read back
	Save.save()
	Save.load_slot(3)
	Rules.invalidate()
	t.check(Bestiary.stage("imp") == Bestiary.UNDERSTOOD and Bestiary.reads("imp", "fire", "orb") and Bestiary.beaten("imp") == 2, "the pages are in the save")


## The masters' own mechanics are written down when your magic shows them; dying to one counts.
func _masters() -> void:
	await t.from_save("mid", "quarry")
	Save.d.beasts = {}
	Bestiary.met("forgemother")
	var e := Enemy.make("forgemother", Vector2.ZERO, 7, "boss")
	Bestiary._fact(e, "cold")
	Bestiary._fact(e, "cold")
	t.check(Bestiary.rec("forgemother").facts == ["cold"], "a mechanic is written once")
	e.free()
	for id in BestiaryData.MASTERS: t.check(Bestiary.attacks(id).size() >= 3, "%s has its attacks: %s" % [id, Bestiary.attacks(id).map(func(a): return a.form)])
	Bestiary.last_foe = "forgemother"
	Bestiary.lost()
	t.check(int(Bestiary.rec("forgemother").lost) == 1, "it has beaten you once")


## The red signs: only for attacks you understand, just before they come, and only if you want them.
func _signs() -> void:
	await t.from_save("mid", "quarry")
	Save.d.beasts = {}
	Save.settings.foretell = true
	var e := _lone("imp")
	await t.step(3)
	e.aggro = true
	e.cd = .3
	t.check(Foretell.near(e) == 0, "no sign for an attack you don't understand")
	for i in 4: Bestiary.faced("imp", "fire", "orb", 3)
	t.check(Foretell.near(e) > .3, "once understood, its sign comes before the attack (%.2f)" % Foretell.near(e))
	e.cd = 1.5
	t.check(Foretell.near(e) == 0, "not too soon")
	e.cd = .3
	e.stun = 1
	t.check(Foretell.near(e) == 0, "nor while it is stunned")
	e.stun = 0
	Save.settings.foretell = false
	t.check(Foretell.near(e) == 0, "nor with the option off")
	Save.settings.foretell = true
	# seen in the world: a nova, an orb, a wave and a lance about to come
	for q in [["brute", Vector2(120, -10)], ["imp", Vector2(200, 0)], ["devil", Vector2(190, 0)], ["archer", Vector2(210, 0)]]:
		var b := _lone(q[0], q[1])
		await t.step(2)
		for a in Bestiary.attacks(q[0]):
			for i in 4: Bestiary.faced(q[0], a.el, a.form, 3)
		b.aggro = true
		b.cd = .22
		b.sp = 0
		t.player().hp = 100
		await t.step(3)
		await t.shot("bestiary-sign-%s.png" % q[0])
	# all of them side by side
	var sheet := SignSheet.new()
	var layer := CanvasLayer.new()
	layer.layer = 90
	layer.add_child(sheet)
	main.add_child(layer)
	await t.step(3)
	await t.shot("bestiary-signs.png")
	layer.queue_free()


class SignSheet extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 600), Color("#4a5a3a"))
		var forms := BestiaryData.FORMS.keys()
		for i in forms.size():
			var at := Vector2(70 + (i % 4) * 235, 95 + (i / 4) * 195)
			var to := at + Vector2(125, 0)
			draw_circle(at, 16, Color("#8a6a4a"), true, -1, true)
			draw_circle(to, 11, Color("#7d5cc0"), true, -1, true)
			Foretell.sign_of(self, forms[i], at, 16, to, 330.0 if forms[i] not in ["nova", "aura"] else 75.0, .65)
			draw_string(Look.BODY_BOLD, at + Vector2(-30, 85), forms[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)


## A save from before the bestiary: the master whose seal you hold and the guardians of your quests start faced.
func _old() -> void:
	await t.from_save("mid")
	t.check(Bestiary.stage("stoneheart") == Bestiary.FACED and Bestiary.beaten("stoneheart") == 1, "the Stoneheart, by its seal")
	t.check(Save.d.kills == 210 and Save.d.beasts.size() >= 1, "the old total stays (%d pages)" % Save.d.beasts.size())
	var n: int = Save.d.beasts.size()
	Bestiary.fell(Enemy.make("stoneheart", Vector2.ZERO, 7, "boss"))
	Bestiary.adopt()
	t.check(Bestiary.beaten("stoneheart") == 2 and Save.d.beasts.size() == n, "and it is not adopted twice")


## The Journal's page: empty, and with every stage in it.
func _pages() -> void:
	await t.from_save("new")
	Save.d.beasts = {}
	Save.d.been = []
	main.book.open_section("journal", "beasts")
	await t.step(25)
	await t.shot("bestiary-empty.png")
	await t.from_save("mid")
	Save.d.beasts = {}
	Save.d.been = ["cinder", "forge", "marsh", "deep"]
	for id in ["imp", "devil", "brute", "warden"]: _write(id, "cinder", 12 if id != "brute" else 7, 41 if id == "imp" else 3)
	_write("cinderling", "forge", 12, 9)
	_write("flarecaller", "forge", 0, 0)
	_write("forgemother", "forge", 7, 0)
	Save.d.beasts.forgemother.facts = ["cold", "hot"]
	Save.d.beasts.forgemother.lost = 2
	Save.d.beasts.forgemother.atk.erase("fire:lance")
	Save.d.beasts.imp.elite = 3
	_write("wisp", "marsh", 4, 2)
	_write("minegolem", "deep", 12, 5)
	_write("stoneheart", "deep", 12, 1)
	_write("bandit", BestiaryData.OUTLAWS, 12, 14)
	_write("thug", BestiaryData.OUTLAWS, 7, 4)
	_write("chief", BestiaryData.OUTLAWS, 12, 1)
	_write("assassin", BestiaryData.OUTLAWS, 0, 0)
	_write("cultist", BestiaryData.OUTLAWS, 3, 1)
	main.book.open_section("journal", "beasts")
	await t.step(25)
	for id in ["imp", "flarecaller", "forgemother", "minegolem", "stoneheart", "thug", "chief", "cultist", "warden"]:
		var b = main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:" + id)
		t.check(b.size() == 1, "%s has its card" % id)
		if b.is_empty(): continue
		b[0].grab_focus()
		await t.step(2)
		b[0].pressed.emit()
		await t.step(20)
		var card: Control = main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:" + id)[0]
		var up: Node = card
		while not up is ScrollContainer: up = up.get_parent()
		t.check(up.get_global_rect().grow(1).encloses(card.get_global_rect()), "in view on the left page")
		t.check(main.book.gsel == id and not Save.d.beasts[id].new, "and its page opens")
		await t.shot("bestiary-%s.png" % id)
	# down the left page, to the outlaws
	for s in main.book.find_children("*", "ScrollContainer", true, false): s.scroll_vertical = 9999
	await t.step(3)
	await t.shot("bestiary-below.png")


func _write(id: String, place: String, pts: int, n: int) -> void:
	var r := Bestiary._open(id, place)
	r.n = n
	r.lv = 5 if n else 0
	if pts: for a in Bestiary.attacks(id): r.atk[Bestiary.key(id, a.el, a.form)] = mini(pts, BestiaryData.NEED)
	r.done = pts >= BestiaryData.NEED and n > 0

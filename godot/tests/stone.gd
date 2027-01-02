extends RefCounted
## The spells' icons and the creatures of stone (v0.158): node tools/godot/test.mjs stone <part>

const PARTS := ["bar", "book", "flight", "throw", "far", "poses", "land", "fronts", "size", "beside"]
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _start() -> void:
	await t.from_save("mid", "quarry", Vector2(100, 128) * 48)
	for e in Run.E: e.hp = 0
	await t.step(4)
	for el in MagicData.ELS: Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
	Rules.invalidate()
	Run.banner.t = 0.0
	Run.fade = 0.0
	# open ground, with nothing in the way
	var z: Zone = t.main.world.zone
	var best := Vector2.ZERO
	for y in range(20, 160, 4):
		for x in range(20, 165, 4):
			var p := Vector2(x, y) * 48
			if best != Vector2.ZERO and p.distance_to(Vector2(100, 128) * 48) > best.distance_to(Vector2(100, 128) * 48): continue
			var ok := true
			for i in 8:
				for d: float in [0.0, 70.0, 130.0, 190.0]:
					var q := p + Vector2.from_angle(i * PI / 4) * d
					if z.bad_step(q, 24, 0, false) or Heights.level(z, q) != Heights.level(z, p): ok = false
			if ok: best = p
	t.check(best != Vector2.ZERO, "an open place (%s)" % [best / 48])
	t.player().position = best
	await t.step(40)
	for e in Run.E: e.hp = 0
	await t.step(4)


func _foe(id: String, off: Vector2, tier := "normal") -> Enemy:
	var e := Enemy.make(id, t.player().position + off, 3, tier)
	t.main.world.add_creature(e)
	e.hp = 9999.0
	e.max = 9999.0
	return e


func _bar() -> void:
	await _start()
	t.check(MagicData.ELS.all(func(el): return Icons.of_spell(el, "orb") != null and Icons.of_spell(el, "lance") != null), "every orb and lance has its picture")
	t.check(MagicData.ELS.all(func(el): return Icons.of_spell(el, "beam") != null), "and every beam")
	t.check(Icons.of_spell("fire", "orb").get_image().has_mipmaps(), "and they shrink well")
	for i in 3:
		var set_: Array = [[["fire", "orb"], ["water", "lance"], ["earth", "orb"], ["wind", "lance"]], [["lightning", "orb"], ["steel", "lance"], ["plant", "orb"], ["frost", "lance"]], [["sand", "orb"], ["steam", "lance"], ["fire", "nova"], ["water", "channel"]]][i]
		for k in 4: Save.d.slots[k] = {"el": set_[k][0], "form": set_[k][1], "inf": "fire" if k == 1 else null, "carry": []}
		await t.step(6)
		await t.shot("stone-bar%d.png" % i)


func _open_spells() -> void:
	t.main.book.open_section("spells", "make")


func _book() -> void:
	await _start()
	for k in 4: Save.d.slots[k] = {"el": ["fire", "water", "steel", "plant"][k], "form": ["orb", "lance", "orb", "nova"][k], "inf": null, "carry": []}
	await _open_spells()
	await t.step(50)
	await t.shot("stone-book.png")
	t.main.book.show_page("make", "pick:el:fire")
	await t.step(20)
	await t.shot("stone-make.png")


func _flight() -> void:
	await _start()
	for i in 10:
		var way := Vector2.from_angle(-.5 + i * .11)
		Run.PR.append(Spells.proj({"x": t.player().position.x + 60 + (i % 5) * 56, "y": t.player().position.y - 70 + (i / 5) * 110, "vx": way.x * .5, "vy": way.y * .5, "life": 3.0, "el": MagicData.ELS[i], "form": "orb", "dmg": 1.0, "r": MagicData.ORB_SIG[MagicData.ELS[i]].r,
			"mods": {"tier": 0 if i < 7 else i - 6}}))
	await t.step(3)
	await t.shot("stone-flight.png")
	t.check(MagicData.ELS.all(func(el): return Effects.flying(el) != null), "each element's orb has its picture in the air")


## The sprite whirls its arm and throws its fist from the end of it, and it still hits you.
func _throw() -> void:
	await _start()
	var e := _foe("pebble", Vector2(170, 0))
	e.aggro = true
	e.cd = .9
	var seen := {}
	var shot := false
	var hp: float = t.player().hp
	for i in 150:
		await t.step(1)
		var p := StoneArt.pose(e)
		if not seen.has(p):
			seen[p] = true
			if p in ["up", "front", "throw", "regrow"]: await t.shot("stone-%s.png" % p)
		if not shot and not Run.PR.is_empty():
			shot = true
			t.check(Run.PR[0].get("look", "") == "fist", "what flies is its fist")
			var off := Vector2(Run.PR[0].x, Run.PR[0].y) - e.position
			t.check(off.length() < 40 and off.length() > 8, "from the end of its arm (%.0f)" % off.length())
			t.check(seen.has("back") and seen.has("up") and seen.has("front") and seen.has("down"), "after a whole turn of the arm %s" % [seen.keys()])
		if shot and t.player().hp < hp: break
	t.check(shot, "it threw")
	t.check(t.player().hp < hp, "and it hits whoever stands still")
	await t.step(60)
	t.check(seen.has("throw"), "and the arm is left without it")


## From out of its reach it doesn't whirl; once you are, the whole turn comes before the fist.
func _far() -> void:
	await _start()
	var e := _foe("pebble", Vector2(420, 0))
	e.aggro = true
	e.sp = 0
	e.cd = .1
	await t.step(40)
	t.check(Run.PR.is_empty() and not StoneArt.winding(e), "too far: nothing thrown, nothing whirled")
	e.position = t.player().position + Vector2(200, 0)
	var n := 0
	while Run.PR.is_empty() and n < 90:
		await t.step(1)
		n += 1
	t.check(n > 20 and n < 60, "within reach, it warns you first (%d frames)" % n)
	e.stun = 1.0
	await t.step(2)
	t.check(StoneArt.pose(e) == "idle", "stunned, it stops")


func _poses() -> void:
	await _start()
	var row := []
	for i in 4: row.append(_foe(["pebble", "spiker", "brute", "quaker"][i], Vector2(-150 + i * 100, -110)))
	for i in 4: row.append(_foe(["pebble", "spiker", "brute", "quaker"][i], Vector2(-150 + i * 100, 120), "elite"))
	for e in row: e.stun = 9.0
	row[2].stun = 0.0; row[2].frozen = 9.0
	await t.step(5)
	await t.shot("stone-row.png")
	Hits.show = true
	await t.step(3)
	await t.shot("stone-hits.png")
	Hits.show = false
	for e in row: t.check(not e.hits.is_empty() and e.hits_out > e.r and e.hits_out < 45, "%s %s is hit in what is seen of it (%.0f for %.0f)" % [e.def.id, e.tier, e.hits_out, e.r])
	for e in row.slice(0, 4):
		var d: Vector2 = Vector2.UP * (StoneArt.edge(e) + 14)
		t.check(not Hits.touch(e, e.position.x + d.x, e.position.y + d.y, 5), "%s isn't where it isn't" % e.def.id)


## The other three show their blow while it warns, and until it lands.
func _land() -> void:
	await _start()
	for id in ["spiker", "brute", "quaker"]:
		var e := _foe(id, Vector2(90, -10))
		e.aggro = true
		e.cd = .1
		var n := 0
		while Run.TE.is_empty() and n < 120:
			await t.step(1)
			n += 1
		t.check(StoneArt.pose(e) == "attack", "%s shows its blow as soon as it warns" % id)
		await t.step(20)
		await t.shot("stone-%s.png" % id)
		await t.step(50)
		t.check(StoneArt.pose(e) != "attack", "%s, and it is over once it has landed" % id)
		e.hp = 0
		t.player().hp = t.player().max if "max" in t.player() else 100.0
		await t.step(5)
		Run.TE = []


## Their portraits in the bestiary: one same frame for all, so that each is as big as it is.
func _fronts() -> void:
	await t.from_save("mid")
	Save.d.beasts = {}
	Save.d.been = ["quarry", "deep"]
	var ids := ["pebble", "spiker", "quaker", "brute"]
	for i in 4:
		var id: String = ids[i]
		var r := Bestiary._open(id, "quarry")
		r.n = 12
		r.lv = 5
		for a in Bestiary.attacks(id): r.atk[Bestiary.key(id, a.el, a.form)] = Bestiary.need(id) if i > 0 else 3
		r.done = i > 0
	var tall := []
	for id in ids:
		var im := BestiaryPages._picture(id, Bestiary.UNDERSTOOD).get_image()
		t.check(im.get_used_rect().size == im.get_size(), "%s fills its card" % id)
		tall.append(BeastBeside.them(id).size.y)
	t.check(tall[0] < tall[1] and tall[1] < tall[2] and tall[2] < tall[3], "and beside you, each as tall as it is %s" % [tall])
	for i in 4: t.check(absf(tall[i] - SizeData.TALL[ids[i]] / 100.0) < .03, "%s: as tall in its drawing as it is written" % ids[i])
	t.main.book.open_section("journal", "beasts")
	await t.step(25)
	for id in ids:
		for b in t.main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:" + id):
			b.pressed.emit()
			break
		await t.step(20)
		await t.shot("front-%s.png" % id)


func _press(key: String) -> void:
	for b in t.main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == key):
		b.grab_focus()
		b.pressed.emit()
		break
	await t.step(3)


func _says(what: String) -> bool:
	var all := ""
	for c in t.main.book.find_children("*", "", true, false): if c is Label or c is RichTextLabel or c is Button: all += (c.get_parsed_text() if c is RichTextLabel else c.text) + "\n"
	return all.contains(tr(what)) if not what.contains("{") else false


## What you know of its size grows with how many you have beaten, and fewer are asked of those there are few of.
func _size() -> void:
	await t.from_save("mid")
	Save.d.beasts = {}
	Save.d.been = ["quarry"]
	for id in BestiaryData.NOTES: t.check(SizeData.TALL.has(id) and (SizeData.WIDE.has(id) or Bestiary.def_of(id).has("person") or id in ["assassin", "archer", "tide", "shaman", "skylancer", "flarecaller", "emberlancer", "galecaller", "witch"]), "%s has its size written" % id)
	var r := Bestiary._open("brute", "quarry")
	Bestiary._open("quaker", "quarry").n = 5
	Bestiary._open("colossus", "quarry").n = 1
	for q in [[0, 0], [1, 1], [3, 1], [4, 2], [9, 2], [10, 3]]:
		r.n = q[0]
		t.check(Bestiary.sized("brute") == q[1], "%d brutes: %d" % q)
	t.check(Bestiary.sized("quaker") == 3 and Bestiary.sized("colossus") == 3, "five toads are enough, and one Colossus")
	var o := Bestiary._open("bandit", "quarry")
	for i in 5:
		var e := Enemy.make("bandit", Vector2.ZERO, 3)
		e.yielded = "asking"
		e.yielded = "tied"
		if i == 4: Bestiary.fell(e)
		e.free()
	t.check(int(o.held) == 4 and int(o.n) == 1, "each counts once, tied or finished (%s, %s)" % [o.held, o.n])
	t.check(Bestiary.sized("bandit") == 3 and int(o.n) == 1, "those who gave up can be measured, and are no victories")
	t.main.book.open_section("journal", "beasts")
	await _press("beast:brute")
	for q in [[1, "A few more, and I will be able to measure it."], [5, "Are they all like this one?"], [10, "Draw it beside me"]]:
		r.n = q[0]
		t.main.book.refresh()
		await t.step(20)
		t.check(_says(q[1]), "with %d it says: %s" % q)
		await t.shot("size-%d.png" % q[0])


## The leaf where you draw yourself beside it.
func _beside() -> void:
	await t.from_save("mid")
	Save.d.beasts = {}
	Save.d.been = ["quarry"]
	for id in ["pebble", "spiker", "quaker", "brute"]:
		var r := Bestiary._open(id, "quarry")
		r.n = 20
		for a in Bestiary.attacks(id): r.atk[Bestiary.key(id, a.el, a.form)] = Bestiary.need(id)
		r.done = true
	t.main.book.open_section("journal", "beasts")
	await _press("beast:brute")
	await _press("beside")
	t.check(BestiaryPages.beside == "brute" and Save.d.beasts.brute.drawn, "the leaf turns and you draw it")
	await t.step(22)
	await t.shot("beside-0.png")
	await t.step(30)
	await t.shot("beside-1.png")
	await t.step(30)
	await t.shot("beside-2.png")
	await t.step(60)
	await t.shot("beside-brute.png")
	var f: Control = t.main.get_viewport().gui_get_focus_owner()
	t.check(f != null and f.get_meta("key", "") == "beside", "the focus is on the way back")
	await _press("beside")
	t.check(BestiaryPages.beside == "", "and it goes back to its page")
	for q in [["quaker", "dwarf", "f"], ["pebble", "elf", "f"], ["spiker", "orc", "m"], ["brute", "halfling", "m"]]:
		Save.d.race = q[1]
		Save.d.gender = q[2]
		t.check(absf(BeastBeside.you().size.y / BeastBeside.you().high - 1) < .16, "%s: drawn as tall as you are, but for the hair" % q[1])
		await _press("beast:" + q[0])
		await _press("beside")
		var sheet: BeastBeside = t.main.book.find_children("*", "BeastBeside", true, false)[0]
		if q[0] != "brute":
			t.check(sheet.t < 1, "the first time the pencil draws it")
			sheet.t = 9.0
		else: t.check(sheet.t > 9, "the second time it is there already")
		await t.step(20)
		var tall: float = sheet._me.size.y * BeastBeside.you().high / BeastBeside.you().size.y / sheet._it.size.y
		t.check(absf(tall - SizeData.RACES[q[1]] / BeastBeside.Measures.tall(q[0])) < .02 * tall, "%s beside a %s, at their true sizes (%.2f)" % [q[0], q[1], tall])
		await t.shot("beside-%s.png" % q[1])
		await _press("beside")

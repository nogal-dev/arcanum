extends RefCounted
## Rumours (docs/rumores.md): two people talking in the street, the tables of the inn, people with a name, papers, an
## outlaw let go; the slip, the Journal's second list, and finding out what there was.
## Run one part alone: node tools/godot/test.mjs rumours <part>

const PARTS := ["data", "street", "passing", "spots", "mood", "inn", "papers", "notices", "told", "settle", "pages"]
const T := 48.0
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
			await call("_" + part)


func _g() -> Gossip: return Run.zone.get_node_or_null("Gossip")
func _spot(zone: String, i := 0) -> Vector2: return _place(RumourData.SPOTS[zone][i], zone)
## (In squares of the zone, or of one of its houses.)
func _place(q, zone: String) -> Vector2:
	if q is Array: return Vector2(q[0], q[1]) * T
	return Settle.spot(zone, q.house, q.at[0], q.at[1]) if q.has("house") else Vector2(q.at[0], q.at[1]) * T


func _until(ok: Callable, most := 900) -> int:
	for i in most:
		if ok.call(): return i
		await t.step(1)
	return -1


func _data() -> void:
	await t.from_save("new")
	var ids := RumourData.RUMOURS.map(func(r): return r.id)
	t.check(RumourData.RUMOURS.all(func(r): return r.truth.size() > 0 and (r.has("talk") or r.has("say") or r.has("foe") or RumourData.PAPERS.any(func(p): return p.rumour == r.id))), "every rumour has somebody who tells it and something behind it (%d)" % ids.size())
	t.check(ids.all(func(i): return ids.count(i) == 1), "and a name of its own")
	t.check(RumourData.PAPERS.all(func(p): return ids.has(p.rumour) and WorldData.ZONES.has(p.zone)), "every paper tells one of them")
	# what people with a name say is really said somewhere, unless it is only said as news
	var words := ""
	for f in ["world_data", "kiln_data", "hall_data", "glass_data", "signe_words"]: words += FileAccess.get_file_as_string("res://data/%s.gd" % f)
	var lost := []
	for r in RumourData.RUMOURS:
		for who in r.get("say", {}):
			if Quests._npc(who).is_empty() or (not words.contains(r.say[who]) and not r.get("first", []).has(who)): lost.append([r.id, who])
	t.check(lost.is_empty(), "what named people say is really said %s" % [lost])
	var known := ["q", "done", "chest", "zone", "seal", "beast", "member", "way", "errand", "runes", "workshops", "mill", "end", "nit", "four", "signe", "hill", "works", "sill", "letter", "drop", "first", "missing", "favour", "together", "porter", "stone", "orchard", "calma", "ivo", "basins", "gale", "rime", "hunt"]
	var bad := []
	for r in RumourData.RUMOURS:
		for c in r.truth.map(func(x): return x[0]) + [r.get("when", "")]:
			for x in c.split("|"):
				if x == "": continue
				var kind: String = x.get_slice(":", 0)
				var what: String = x.get_slice(":", 1)
				if not known.has(kind) or (kind in ["q", "done"] and Quests.def(what).is_empty()) or (kind == "chest" and not Chests.all().any(func(k): return k.id == what)) or (kind == "zone" and not WorldData.ZONES.has(what)) or (kind == "seal" and not WorldData.SEALS.has(what)): bad.append(x)
	t.check(bad.is_empty(), "and every condition is about something that exists %s" % [bad])
	TranslationServer.set_locale("es")
	var same := []
	for r in RumourData.RUMOURS:
		for s in [r.title, r.note, r.look, r.place, r.get("foe", "")] + r.truth.map(func(x): return x[1]) + r.get("say", {}).values() + r.get("talk", {}).values().reduce(func(a, x): return a + x.lines, []):
			if s != "" and Rumours.T(s) == s: same.append(s)
	for p in RumourData.PAPERS: for s in [p.text, p.from]: if Rumours.T(s) == s: same.append(s)
	for g in [RumourData.AFTER, RumourData.SMALL]:
		for z in g: for x in g[z]: for s in (x[1] if x[1] is Array else x): if Rumours.T(s) == s: same.append(s)
	t.check(same.is_empty(), "all of it in Spanish too %s" % [same])


func _street() -> void:
	await t.from_save("new", "hub", _spot("hub") + Vector2(0, 150))
	Run.slips.clear()
	t.check(_g() != null and _g()._pairs.size() == 2, "two pairs of people stand about in Hollowmere")
	await _until(func(): return not _g()._talk.is_empty(), 60)
	t.check(_g()._talk.get("id", "") == "lamps", "you come near and two people talk of the lamps (%s)" % [_g()._talk.get("id", "")])
	await t.step(40)
	await t.shot("rumours-street-1.png")
	# gone before the news: nothing learned, and they tell it again later
	Run.P.position = _spot("hub") + Vector2(0, 900)
	await t.step(10)
	t.check(_g()._talk.is_empty() and not Rumours.known("lamps"), "walk off before the news, and you don't learn it")
	Run.P.position = _spot("hub") + Vector2(0, 150)
	var took: int = await _until(func(): return Rumours.known("lamps"), 1200)
	t.check(took > 0, "stay, and you do (%.1f s)" % (took / 60.0))
	t.check(Run.slips.size() == 1 and Rumours.unread() == 1 and Rumours.rec("lamps").v == ["talk:hub"], "a slip, and it is in the book with who told it")
	await t.step(50)
	await t.shot("rumours-street-2.png")
	await _until(func(): return Run.slips.is_empty(), 500)
	t.check(Run.slips.is_empty(), "the slip goes by itself")
	# the next talk of the same people is not news
	await _until(func(): return _g()._talk.is_empty(), 600)
	await _until(func(): return not _g()._talk.is_empty(), 1200)
	t.check(_g()._talk.get("id", "x") == "", "then they talk of other things")
	# in the capital, once you know, nobody tells it as news; what you did is what they talk about
	Save.d.quests.lamps = {"state": "done", "n": 0}
	t.check(Rumours.to_tell("capgate").get("id", "") != "lamps", "nobody tells you what you already know")
	Run.fixed_random = 0.0
	t.check(_g()._words("capgate", false).lines == RumourData.AFTER.capgate[0][1], "they talk of what you did instead")
	Run.fixed_random = -1.0


## Walking by along the road, without stopping, is enough to hear it.
func _passing() -> void:
	await t.from_save("new", "hub", _spot("hub", 1) + Vector2(-540, 60))
	Run.slips.clear()
	_g()._pairs[0].rest = 30.0  # (the ones in the square are further back along the same road)
	t.press("move_right")
	var walked: int = await _until(func(): return Rumours.known("lamps"), 600)
	t.release("move_right")
	var far: float = Run.P.position.x - _spot("hub", 1).x
	t.check(walked > 0 and far > 100, "you can hear it walking by, without stopping (%.1f s, %d px past them, in %s, %s)" % [walked / 60.0, far, Save.d.zone, _g()._talk.get("lines", []) if _g() != null else "-"])


## Where the talkers stand: on their feet on open ground, not in a wall or a stall, and you can come up to them.
func _spots() -> void:
	for z in RumourData.SPOTS:
		for i in RumourData.SPOTS[z].size():
			var up: int = RumourData.SPOTS[z][i].storey if RumourData.SPOTS[z][i] is Dictionary else 0
			await t.from_save("mid", z, _spot(z, i) + Vector2(0, 90 if up == 0 else 45), {"rumours": {}})
			Storeys.put(Run.P, up)
			Run.banner.t = 0
			Run.toasts.clear()
			Run.slips.clear()
			await t.step(12)
			var q := PhysicsShapeQueryParameters2D.new()
			q.shape = CircleShape2D.new()
			q.shape.radius = 13
			q.collision_mask = Storeys.walk(up)
			var bad := 0
			for s in _g()._pairs[i].who:
				q.transform = Transform2D(0, s.position)
				if not Run.zone.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty(): bad += 1
			t.check(bad == 0 and Run.P.position.distance_to(_spot(z, i)) < RumourData.HEAR, "%s %d: they stand on open ground, and you can come up to them" % [z, i])
			await t.step(40)
			await t.shot("rumours-spot-%s-%d.png" % [z, i])


func _mood() -> void:
	await t.from_save("rep-feared")
	var z: String = Save.d.zone
	t.check(Karma.wary(z) or Karma.hostile(z), "a place that fears you (%s)" % Karma.stage(z)[1])
	if not RumourData.SPOTS.has(z): return
	Run.P.position = _spot(z) + Vector2(0, 150)
	await _until(func(): return not _g()._talk.is_empty(), 200)
	var d: Dictionary = _g()._talk.duplicate()
	t.check(d.get("lines", [""])[0] in RumourData.HUSH and d.get("id", "x") == "", "they stop talking as you come near")
	await t.step(30)
	await t.shot("rumours-hush.png")
	await t.from_save("rep-greeted")
	z = Save.d.zone
	if not RumourData.SPOTS.has(z) or not Karma.stage(z)[1] in ["greeted", "remembered", "famous"]:
		t.check(false, "a place that likes you (%s)" % z)
		return
	Run.P.position = _spot(z) + Vector2(0, 150)
	await _until(func(): return not _g()._talk.is_empty(), 200)
	t.check(_g()._talk.get("lines", [""])[0] == RumourData.TELL and _g()._talk.get("you", false), "where they like you, they turn and tell you")


func _inn() -> void:
	var at := Vector2(RumourData.FIRE.at[0], RumourData.FIRE.at[1]) * T
	await t.from_save("mid", "capgate", at + Vector2(20, 30), {"rumours": {}})
	Run.toasts.clear()
	Run.banner.t = 0
	await t.step(20)
	t.check(Run.talk_to == "fire", "by the fire of the inn, the button sits you down (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(5)
	t.check(Gossip.sitting(), "you sit")
	await _until(func(): return not _g()._talk.is_empty(), 200)
	await t.step(60)
	await t.shot("rumours-inn.png")
	await _until(func(): return not Save.d.rumours.is_empty(), 900)
	var got: Array = Save.d.rumours.keys()
	t.check(got.size() == 1 and Rumours.rec(got[0]).v == ["talk:inn"], "the tables tell you one (%s)" % [got])
	await _until(func(): return _g()._sitting.get("n", 0) == 3, 2400)
	t.check(Save.d.rumours.size() == 1 and _g()._sitting.get("n", 0) == 3, "then something of no matter, and they go back to their soup")
	t.press("move_down")
	await t.step(20)
	t.release("move_down")
	t.check(not Gossip.sitting(), "moving gets you up")
	await t.step(60)
	var cam: Camera2D = Run.P.get_viewport().get_camera_2d()
	t.check(cam.offset.length() < 1 and absf(cam.zoom.x - GameWorld.ZOOM) < .01, "and the view comes back")


## Each paper can be got to, is read with the button, and goes into the book.
func _papers() -> void: await _read(RumourData.PAPERS.filter(func(p): return p.kind == "note"))
func _notices() -> void: await _read(RumourData.PAPERS.filter(func(p): return p.kind == "notice"))


func _read(which: Array) -> void:
	for p in which:
		if p.id in ["watch", "delivery"]: continue      # (gale_secrets reads them)
		var at := _place(p, p.zone)
		await t.from_save("mid", p.zone, at + Vector2(0, 40), {"rumours": {}, "papers": [], "runes": {"bag": [], "chests": [], "on": {}}, "quests": {}})
		Run.E.clear()
		Run.toasts.clear()
		Run.banner.t = 0
		Run.fade = 0
		Storeys.put(Run.P, p.get("storey", 0))
		await t.step(30)
		var free := false
		for d in range(8).map(func(k): return Vector2.from_angle(k * PI / 4) * (40 if p.get("storey", 0) == 0 else 32)):
			Storeys.put(Run.P, p.get("storey", 0))
			Run.P.position = at + d
			Run.fight = 0
			await t.step(4)
			if Run.P.position.distance_to(at + d) < 14 and Run.talk_to == ("smoke:letter" if p.id == "letter" else "secret:chest" if p.get("chest", false) else "paper:" + p.id):
				free = true
				break
		t.check(free, "%s: you can stand by it, and the button reads it (%s, %s)" % [p.id, Run.talk_to, (Run.P.position / T).snapped(Vector2.ONE * .1)])
		await t.shot("rumours-paper-%s.png" % p.id)
		if not free: continue
		await t.tap("interact")
		await t.step(14)
		if p.id in ["sister", "novice", "stane"]:
			TranslationServer.set_locale("es")
			main.paper.close()
			main.paper.open(p.id)
			await t.step(20)
			await t.shot("rumours-read-%s.png" % p.id)
			TranslationServer.set_locale("en")
		t.check(main.paper.visible and Run.mode == "menu", "   it is read up close")
		main.paper.close()
		await t.step(3)
		t.check(Run.mode == "play" and Rumours.known(p.rumour) and Save.d.papers == [p.id] and Run.talk_to != "paper:" + p.id, "   and kept in the book")


func _told() -> void:
	await t.from_save("mid", "hub", Vector2.ZERO, {"rumours": {}, "quests": {"lamps": {"state": "done", "n": 0}}, "lamps": {"state": "done", "told": true}, "ways": {}, "runes": {"bag": [], "chests": [], "on": {}}, "went": [], "seals": []})
	# someone with a name says it as news, once
	t.check(Workshops.open(), "the workshops are open")
	var line := Rumours.line_from("town_smith")
	t.check(line != "", "Garrick has news of the foundry")
	Rumours.hear("town_smith", Rumours.T(line))
	t.check(Rumours.rec("bell").get("v", []) == ["npc:town_smith"] and Rumours.line_from("town_smith") == "", "he says it once")
	Rumours.hear("harl", "The old mine past the quarry: miners came back saying the walls breathe. Nobody goes down any more.")
	t.check(Rumours.known("mine"), "what Harl has always said is a rumour now")
	# an outlaw you let go: what they know, but not of a place you have never heard of
	var told := []
	for i in 4:
		var w := Rumours.from_foe()
		if w != "": told.append(w)
	t.check(told.size() == 3 and Rumours.known("rock") and Rumours.known("staples") and not Rumours.known("lookout"), "an outlaw tells you what they know (%d)" % told.size())
	Save.d.ways = {"gallows": 1.0}
	t.check(Rumours.from_foe() != "" and Rumours.known("lookout"), "and of Gallows Crag once you know the way there")
	t.check(Rumours.from_foe() == "", "and then they have nothing left to tell")
	# a second voice is written under the first
	Rumours.learn("bell", "talk:capgate")
	t.check(Rumours.rec("bell").v.size() == 2, "the same rumour from two people is one rumour")


func _settle() -> void:
	await t.from_save("mid", "hub", Vector2.ZERO, {"rumours": {}, "quests": {}, "runes": {"bag": [], "chests": [], "on": {}}, "went": [], "seals": []})
	Rumours.learn("rock", "foe")
	Rumours.learn("cold", "npc:ysolde")
	Run.slips.clear()
	t.check(Rumours.open_ones().size() == 2 and Rumours.past().is_empty(), "two to look into")
	Save.d.played += 60
	Chests.open("rock")
	Save.save()
	t.check(Rumours.past() == ["rock"] and Run.slips.size() == 1 and Rumours.rec("rock").new, "the chest opened: a slip says it is settled")
	main.world.enter_zone("rime", Vector2(6480, 200))
	await t.step(5)
	Save.save()
	t.check(Rumours.settled("cold") and Rumours.truth("cold").contains("Rimewater"), "and setting foot there settles the other")
	# got there first: nobody tells it, but a paper can still be read
	t.check(Rumours.to_tell("hub").get("id", "") != "cold", "it isn't news any more")
	Save.d.runes.chests.append("archive")
	Run.slips.clear()
	Rumours.read_paper("novice")
	t.check(Rumours.past().has("books") and Run.slips.is_empty(), "a paper read too late goes with what you know")


func _pages() -> void:
	TranslationServer.set_locale("es")
	await t.from_save("mid", "capgate", Vector2(62, 70) * T, {"rumours": {}, "quests": {"lamps": {"state": "done", "n": 0}, "bell": {"state": "active", "n": 0}, "q3": {"state": "active", "n": 0}}, "went": []})
	main.book.open_section("journal", "quests")
	await t.step(30)
	main.book.rumours = true
	main.book.gsel = ""
	main.book.refresh()
	await t.step(5)
	await t.shot("rumours-book-empty.png")
	Save.d.rumours = {}
	for x in [["lamps", "talk:hub"], ["lamps", "npc:bell_ringer"], ["rock", "paper:sister"], ["mine", "npc:harl"], ["runes", "talk:hub"], ["kilns", "npc:canteen_cook"], ["kilns", "paper:soup"], ["bell", "talk:capgate"]]:
		Save.d.played += 400
		Rumours.learn(x[0], x[1])
	Run.slips.clear()
	for id in ["kilns", "rock", "lamps", "bell"]:
		main.book.go("quests", "r:" + id)
		await t.step(30)
		await t.shot("rumours-book-%s.png" % id)
	t.check(main.book.rumours and main.book.gsel == "r:bell", "a link opens the rumour in its list")
	var bs: Array = main.book.find_children("*", "Button", true, false).filter(func(b): return b is Button and b.text == Rumours.T("See the quest"))
	t.check(bs.size() == 1, "with its quest one step away")
	bs[0].pressed.emit()
	await t.step(20)
	t.check(not main.book.rumours and main.book.gsel == "bell", "there")
	await t.shot("rumours-book-quest.png")
	bs = main.book.find_children("*", "Button", true, false).filter(func(b): return b is Button and b.text == Rumours.T("How I heard of it"))
	t.check(bs.size() == 1, "and the way back")
	# the two titles, with the keys or a controller
	var side: Array = main.book.find_children("*", "Button", true, false).filter(func(b): return b.get_meta("key", "") == "side:true")
	t.check(side.size() == 1 and side[0].focus_mode != Control.FOCUS_NONE, "the other list's title can be picked")
	side[0].pressed.emit()
	await t.step(5)
	t.check(main.book.rumours and main.book.gsel != "", "and turns to it")
	main.book.close()

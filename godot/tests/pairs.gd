extends RefCounted
## One conjuring after another (v0.206): node tools/godot/test.mjs pairs <part>
## data: every pair has its first and its second, and its words; fire, mud, drought, ice, rocks, fog: each pair of that trouble, played;
## mend: you harm, they ask, you put it right with the keys; leave: you go, by the answer, by walking off or by another road; better: it would do, and you try
## for more, or leave it; still: time waits for you; free: a spell, a fight or no answer get you out of it; note: the book keeps them; look: pictures.
## film-<mend|leave|better>, or film-<kind>-<first>-<second>, films one.
const PARTS := ["data", "fire", "mud", "drought", "ice", "rocks", "fog", "mend", "leave", "better", "still", "free", "note", "look"]
const WHERE := {"fire": ["farmfire", "fire"], "mud": ["cartmud", "cart"], "drought": ["dryfield", "field"], "ice": ["frozenwell", "well"], "rocks": ["rockslide", "rocks"], "fog": ["", "fog"]}
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("film-"):
			await _film(a.trim_prefix("film-"))
			return
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			if WHERE.has(part): await _pairs(part)
			else: await call("_p_" + part)


func _at(kind: String) -> Dictionary:
	var d: Dictionary = TroubleData.TROUBLES.filter(func(x): return x.kind == kind)[0]
	Run.open_deed = {}
	Run.card = {}
	Run.trouble = {}
	Conjure.close()
	ConjureFX.reset()
	await t.from_save(WHERE[kind][1], d.zone, Vector2(d.x, d.y) + Vector2(0, float(d.r) + 70), {"notes": [], "warned": [], "deeds": [], "troubles": {}})
	for el in MagicData.ELS:
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, 6))
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	await t.step(8)
	if Run.trouble.is_empty(): Troubles._begin(d)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	await t.step(3)
	Run.fight = 0.0
	Run.trouble.v = 50.0
	return d


## As a player: the ring, the circle and the stream.
func _cast(el: String) -> void:
	Run.P.mana = Run.P.max_mana
	t.conjure(el, "create")
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.create) * 60) + 16)


func _asked(secs := 8.0) -> bool:
	for i in int(secs * 60):
		if ChoiceView.up(): return true
		await t.step(1)
	return false


func _key(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	e = InputEventAction.new()
	e.action = action
	Input.parse_input_event(e)
	await t.get_tree().process_frame
	await t.get_tree().process_frame


func _p_data() -> void:
	for kind in PairData.PAIRS:
		var c: Dictionary = TroubleData.KINDS[kind].conjure.create
		for id in PairData.PAIRS[kind]:
			var p: Dictionary = PairData.PAIRS[kind][id]
			var ab: PackedStringArray = id.split("+")
			var ok: bool = c.has(ab[0]) and c.has(ab[1]) and tr(p.line) != "" and p.did.size() == 2
			if p.get("mend", false): ok = ok and c[ab[0]].v > 0 and p.fit == "good" and PairData.ASK[kind].has(ab[0])
			else: ok = ok and c[ab[0]].v < 0 and c[ab[0]].fit != "perfect" and c[ab[1]].v < 0 or ab == PackedStringArray(["steam", "frost"])
			t.check(ok, "%s: %s holds" % [kind, id])
	t.check(TroubleData.KINDS.keys().all(func(k): return PairData.ASK.get(k, {}).keys().all(func(e): return PairData.mends(k, e))), "they only ask for what can be put right")


func _pairs(kind: String) -> void:
	for id in PairData.PAIRS[kind]:
		var p: Dictionary = PairData.PAIRS[kind][id]
		var ab: PackedStringArray = id.split("+")
		var d: Dictionary = await _at(kind)
		await _cast(ab[0])
		t.check(not Run.trouble.is_empty() and Run.trouble.first == ab[0], "%s: the first lands" % id)
		if p.get("mend", false):
			t.check(await _asked(9.0), "%s: they ask" % id)
			t.check(not Troubles._showing(Run.trouble), "%s: once it is all there" % id)
			await t.shot("look/whole-%s-%s.jpg" % [kind, id.replace("+", "-")])
			ChoiceView.me.answer(0)
			t.check(Conjure.is_open() and Conjure.step() == "element" and Run.conj.place == "trouble", "%s: and the ring is there" % id)
		if p.has("look"):
			t.check(LandData.of(Run.trouble, ab[1]).size() == LandData.PAIRS[p.look].size() and LandData.of(Run.trouble, ab[1])[0].distance_to(Vector2(d.x, d.y) + LandData.PAIRS[p.look][0] * TroubleArt.TILE) < 1, "%s: the second falls where its own ending begins" % id)
			if not p.get("mend", false):
				await t.step(200)
				await t.shot("look/begun-%s-%s.jpg" % [kind, id.replace("+", "-")])
		await _cast(ab[1])
		var st = Troubles.state(d.id)
		t.check(st != null and st.state == "done" and st.fit == p.fit and st.el == ab[1], "%s: settled, %s" % [id, p.fit])
		t.check(Save.d.notes.has("%s:pair:%s" % [kind, id]) and Save.d.deeds.size() == 1 and tr(p.did[0]) in Save.d.deeds[0].after.to_lower(), "%s: noted, and the deed says it (%s)" % [id, Save.d.deeds[0].after if Save.d.deeds.size() else ""])
		t.check(not Save.d.deeds[0].rows.any(func(r): return str(r[1]).begins_with("-")), "%s: and costs no karma" % id)
		await t.step(150)
		await t.shot("look/pair-%s-%s.jpg" % [kind, id.replace("+", "-")])
		var talked := func(): return Run.bubble.get("text", "") == tr(d.thanks)
		var early: bool = Troubles._playing(d.id) and talked.call()
		for i in 90:
			if talked.call(): break
			await t.step(10)
		t.check(not early and talked.call() and not Troubles._playing(d.id), "%s: they thank you once it is over, not before" % id)
		if p.has("look"):
			t.check(st.pair == p.look and _look(d) == p.look, "%s: with an ending of its own (%s)" % [id, _look(d)])
			t.check(Troubles._told(d, st) == tr(p.soon) and Troubles._told(d, st, false) == tr(p.later) and tr(p.soon) != p.soon, "%s: and they tell it as it was" % id)
			await t.step(330)
			await t.shot("look/end-%s-%s.jpg" % [kind, id.replace("+", "-")])
			Run.open_deed = {}
			await t.from_save(WHERE[kind][1], d.zone, Run.P.position, {"troubles": Save.d.troubles.duplicate(true)})
			await t.step(8)
			t.check(_look(d) == p.look, "%s: and it is so when you come back (%s)" % [id, _look(d)])


func _look(d: Dictionary) -> String:
	for g in ["endings", "marked"]:
		for s in Run.zone.get_tree().get_nodes_in_group(g): if s is TroubleScene and not s.is_queued_for_deletion() and s.def.id == d.id: return s._look
	return "?"


func _p_mend() -> void:
	await _at("drought")
	await _cast("frost")
	t.check(await _asked() and Run.mode == "menu", "they ask, and the world holds still")
	t.check("Wenna" in ChoiceView.me._who and ChoiceView.me._text == tr(PairData.ASK.drought.frost), "in her own words")
	await t.step(30)
	await _key("ui_cancel")
	t.check(ChoiceView.up(), "there is no way out but to answer")
	await _key("interact")
	t.check(not ChoiceView.up() and Run.mode == "play" and Conjure.is_open(), "the first is putting it right: the ring comes")
	Conjure.close()
	var v: float = Run.trouble.v
	await t.step(240)
	t.check(is_equal_approx(Run.trouble.v, v) and not ChoiceView.up(), "shut the ring, and it still waits")
	await _cast("sand")
	t.check(Run.trouble.v > v and Run.trouble.chain.is_empty(), "something else that harms: no second chance from that")


func _p_leave() -> void:
	for how in ["answer", "walk", "road"]:
		var d: Dictionary = await _at("drought")
		await _cast("frost")
		await _asked()
		if how == "answer":
			ChoiceView.me._go(1)
			ChoiceView.me.answer(ChoiceView.me.at)
		else:
			ChoiceView.me.answer(0)
			Conjure.close()
			if how == "walk":
				t.teleport(Vector2(d.x, d.y + d.r + TroubleData.CONJURE.reach + PairData.CRY + 40))
				await t.step(4)
				t.check(Run.bubble.get("text", "") == tr(PairData.DONT_GO), "she cries out first")
				t.teleport(Vector2(d.x, d.y + d.r + TroubleData.CONJURE.reach + PairData.GONE + 40))
				await t.step(4)
			else: Troubles.leave()
		var st = Troubles.state("dryfield")
		t.check(st != null and st.state == "lost" and st.razed and st.by == "frost", "%s: lost, and on purpose" % how)
		await t.step(3)
		if how != "road": t.check(Run.bubble.get("text", "") == tr(PairData.LEFT), "%s: and she knows it" % how)
		t.check(Save.d.deeds.size() == 1 and Save.d.deeds[0].outcome == "razed", "%s: the book says so" % how)
	# dying is not leaving, nor is another game
	await _at("drought")
	await _cast("frost")
	await _asked()
	ChoiceView.me.answer(0)
	Run.P.hp = 0.0
	Run.trouble.chain.save = {}
	Troubles.leave()
	t.check(Troubles.state("dryfield") == null, "another game: nothing is written in it")


func _p_better() -> void:
	# two of earth are enough to settle the cart; it can be left there
	for more in [false, true]:
		var d: Dictionary = await _at("mud")
		Run.trouble.v = 20.0
		await _cast("frost")
		t.check(Troubles.state(d.id) == null, "it would do, but not yet over")
		t.check(await _asked() and ChoiceView.me._text == tr(PairData.BETTER), "he says so")
		ChoiceView.me.answer(1 if more else 0)
		if more:
			t.check(Conjure.is_open(), "something better: the ring")
			await _cast("plant")
		await t.step(3)
		var st = Troubles.state(d.id)
		t.check(st != null and st.state == "done" and st.fit == ("perfect" if more else "good"), "%s: %s" % ["tried" if more else "left", st.fit if st else "-"])
	# trying and shutting the ring loses nothing
	var c: Dictionary = await _at("mud")
	Run.trouble.v = 20.0
	await _cast("frost")
	await _asked()
	ChoiceView.me.answer(1)
	await t.step(5)
	Conjure.close()
	await t.step(5)
	t.check(Troubles.state(c.id) != null and Troubles.state(c.id).fit == "good", "shut the ring: it stays as it was, good")
	# a perfect one asks nothing
	c = await _at("drought")
	Run.trouble.v = 20.0
	await _cast("water")
	t.check(Troubles.state(c.id) != null and Troubles.state(c.id).fit == "perfect", "a perfect one is over at once")


func _p_still() -> void:
	await _at("mud")
	await _cast("earth")
	var v: float = Run.trouble.v
	await t.step(150)
	t.check(Conjure.is_open() and Conjure.step() == "element" and is_equal_approx(Run.trouble.v, v), "after helping, the ring comes back by itself and nothing gets worse")
	Conjure.close()
	await t.step(120)
	t.check(Run.trouble.v > v, "shut it, and it goes on as ever (%.1f, %.1f)" % [v, Run.trouble.v])


func _p_free() -> void:
	await _at("mud")
	Run.fight = 5.0
	Run.P.mana = Run.P.max_mana
	Troubles.conjure("earth", "create")
	await t.step(100)
	t.check(not Conjure.is_open(), "in a fight the ring doesn't get in your way")
	await _at("drought")
	await _cast("frost")
	await _asked()
	ChoiceView.me.answer(0)
	Conjure.close()
	Troubles.hit(Run.trouble.ent, 25.0, "fire", "orb")
	t.check(Run.trouble.chain.is_empty() and Run.trouble.v < 70, "a spell of fire thaws it just as well")
	# with no mana left you wait for it, and nothing is lost
	await _at("drought")
	await _cast("frost")
	await _asked()
	ChoiceView.me.answer(0)
	Run.P.mana = 0.0
	Conjure.choose("fire")
	Conjure.choose("trouble")
	await t.step(10)
	t.check(not Conjure.is_open() and Run.trouble.chain.get("side", "") == "harm", "no mana: it waits")


func _p_note() -> void:
	await _at("drought")
	await _cast("frost")
	await _asked()
	ChoiceView.me.answer(0)
	await _cast("steam")
	await t.step(30)
	Run.open_deed = {}
	main.book.open_section("journal")
	main.book.tab = "notes"
	main.book.gsel = "drought"
	main.book.refresh()
	await t.step(40)
	await t.shot("look/pair-note.jpg")


func _p_look() -> void:
	await _at("drought")
	await _cast("frost")
	await _asked()
	await t.get_tree().create_timer(.4).timeout
	await t.shot("look/pair-ask.jpg")
	ChoiceView.me.answer(0)
	await t.step(30)
	await t.shot("look/pair-ring.jpg")
	await _at("mud")
	Run.trouble.v = 20.0
	await _cast("frost")
	await _asked()
	await t.get_tree().create_timer(.4).timeout
	await t.shot("look/pair-better.jpg")
	ChoiceView.me.answer(0)


## film-<mend|leave|better|nofix>: what you see, with the keys' time.
func _film(what: String) -> void:
	var one := what.split("-")
	await _at(one[0] if one.size() == 3 else "mud" if what == "better" else "drought")
	Run.calls.clear()
	Run.bubble = {}
	if one.size() == 3:
		var d: Dictionary = Run.trouble.def
		t.teleport(Vector2(d.x - 20, d.y + 190))
		main.hud.visible = false
		await t.step(150)      # (the zone's name goes)
	if what == "better": Run.trouble.v = 20.0
	var n := [0]
	var roll := func(secs: float) -> void:
		for i in int(secs * 20):
			await t.step(3)
			await t.shot("look/sl-pair-%s-%03d.jpg" % [what, n[0]])
			n[0] += 1
	var make := func(el: String) -> void:
		Run.P.mana = Run.P.max_mana
		if not Conjure.is_open(): Conjure.again()
		await roll.call(.5)
		Run.conj.pick_id = el
		await roll.call(.4)
		Conjure.choose(el)
		await roll.call(.3)
		Conjure.choose("trouble")
		await roll.call(1.6)
	await roll.call(.3)
	await make.call(one[1] if one.size() == 3 else "frost" if what != "nofix" else "sand")
	for i in 80:
		if ChoiceView.up() or one.size() == 3 and not PairData.mends(one[0], one[1]): break
		await roll.call(.1)
	if ChoiceView.up():
		await roll.call(2.0)
		if what in ["leave", "better"]:
			ChoiceView.me._go(1)
			await roll.call(.7)
		ChoiceView.me.answer(ChoiceView.me.at)
		if what in ["mend", "better"]: await make.call("fire" if what == "mend" else "plant")
	if one.size() == 3 and not PairData.mends(one[0], one[1]): await roll.call(1.6)
	if one.size() == 3: await make.call(one[2])
	Run.open_deed = {}
	await roll.call(5.5 if one.size() == 3 else 4.5)

extends RefCounted
## Where what you make with the book falls, and what grows from there (v0.206.2, LandData): node tools/godot/test.mjs falls <trouble id>
## Each element in turn, with two pictures: as it arrives, and a moment after. "river", "lava", "chasm": the crossings, which grow from your bank.
const AT := {"rockslide": ["late", "quarry", Vector2(-20, 190)], "cartmud": ["late", "marsh", Vector2(-20, 190)], "frozenwell": ["well", "rime", Vector2(-20, 170)], "dryfield": ["field", "cinder", Vector2(-20, 200)], "fogroad": ["fog", "crag", Vector2(-170, 78)], "farmfire": ["fire", "hub", Vector2(262, 10)]}
const BANKS := {"river": ["marsh", Vector2(1820, 3590)], "lava": ["cinder", Vector2(8335, 3060)], "chasm": ["crag", Vector2(3400, 7170)]}
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in AT)
	for site: String in BANKS:
		if OS.get_cmdline_user_args().has(site):
			await _bank(site)
			return
	for id in AT: if only.is_empty() or only.has(id): await _one(id)


func _one(id: String) -> void:
	var d := Troubles.def(id)
	var els := Array(OS.get_cmdline_user_args()).filter(func(a): return a in MagicData.ELS)
	for el: String in els if els.size() else MagicData.ELS:
		Run.open_deed = {}
		await t.from_save(AT[id][0], AT[id][1], Vector2(d.x, d.y) + AT[id][2], {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "deeds": [], "troubles": {}})
		for k in MagicData.ELS:
			Save.d.xp[k] = maxf(Save.d.xp.get(k, 0.0), Rules.xp_for_level(k, 6))
			if not Save.d.seen.has(k): Save.d.seen.append(k)
		Rules.invalidate()
		await t.step(8)
		if Run.trouble.is_empty(): Troubles._begin(d)
		await t.step(3)
		for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
		Run.fight = 0.0
		Run.P.mana = Run.P.max_mana
		t.conjure(el)
		var n := 0
		while Run.cfx.get("stream", {}).is_empty() and n < 150:
			await t.step(1)
			n += 1
		t.check(not Run.cfx.stream.is_empty(), "%s, %s: it is thrown" % [id, el])
		if Run.cfx.get("stream", {}).is_empty(): continue
		var S: Dictionary = Run.cfx.stream
		var falls := LandData.of(Run.trouble, el)
		t.check(S.none == falls.is_empty() and (S.none or S.to == falls[0] and S.more.size() == falls.size() - 1), "%s, %s: to where it begins (%d)" % [id, el, falls.size()])
		while not Run.cfx.stream.is_empty() and Run.cfx.stream.t < ConjureFX.STREAM.create * .8: await t.step(1)
		await _shot("%s-%s-a" % [id, el])
		await t.step(26)
		await _shot("%s-%s-b" % [id, el])


func _bank(site: String) -> void:
	for el: String in MagicData.ELS:
		await t.from_save("late", BANKS[site][0], BANKS[site][1], {"cross": {}, "notes": [], "warned": [], "witch": {"end": "trust"}})
		await t.step(6)
		for e in Run.E.duplicate(): if not e.trouble: e.no_death = true; e.hp = 0
		for k in MagicData.ELS:
			Save.d.xp[k] = maxf(Save.d.xp.get(k, 0.0), Rules.xp_for_level(k, 6))
			if not Save.d.seen.has(k): Save.d.seen.append(k)
		Rules.invalidate()
		Run.P.mana = Run.P.max_mana
		var a := Crossing.answers(el, "create")
		if a.is_empty(): continue
		t.conjure(el)
		var n := 0
		while Run.cfx.get("stream", {}).is_empty() and n < 150:
			await t.step(1)
			n += 1
		if Run.cfx.get("stream", {}).is_empty(): continue
		if Crossing.from_sky(a, el):
			t.check(Run.cfx.stream.none, "%s, %s: nothing leaves your hand, it falls from the sky" % [site, el])
			continue
		var d: float = (Run.cfx.stream.to - a.p).dot(a.n) / a.by.reach()
		t.check(absf(d + .85) < .1 if a.does.has("as") or not CrossData.MIDDLE[a.by.site.kind].has(el) else absf(d) < .1, "%s, %s: where it begins (%.2f)" % [site, el, d])
		while not Run.cfx.stream.is_empty() and Run.cfx.stream.t < ConjureFX.STREAM.create * .8: await t.step(1)
		await _shot("%s-%s-a" % [site, el])
		await t.step(26)
		await _shot("%s-%s-b" % [site, el])


func _shot(name_: String) -> void:
	Run.TX.clear()
	Run.calls.clear()
	Run.banner.t = 0.0
	Run.bubble = {}
	Run.quiet = name_.ends_with("b")
	await t.shot("look/fall-%s.jpg" % name_)

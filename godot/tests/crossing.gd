extends RefCounted
## Conjuring at the world's crossings (v0.80), from the late test save: the river of Saltmarsh, the lava of Cinder Road
## and the chasm of Stormcrag. Run one part alone: node tools/godot/test.mjs crossing <part>

const PARTS := ["table", "river", "ford", "lava", "worse", "chasm", "mix", "most", "book"]
const RIVER := Vector2(2380, 1950)
const LAVA := Vector2(3440, 1930)
const CHASM := Vector2(1450, 2010)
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


func _go(zone: String, at: Vector2, extra := {}) -> Crossing:
	Conjure.close()
	Run.conj.verb = "create"
	main.world.test_input = {}
	await t.from_save("late", zone, at, {"cross": {}, "notes": [], "warned": []}.merged(extra, true))
	await t.step(3)
	for e in Run.E.duplicate():
		if not e.trouble: e.hp = 0
	await t.step(3)
	Run.banner.t = 0.0
	Run.P.hp = Run.P.max
	return Crossing.live


func _cast(el: String, verb := "create") -> void:
	Conjure.open()
	Run.conj.verb = verb
	Run.conj.i = Conjure.wheel().find(el)
	Run.P.mana = Run.P.max_mana
	Conjure.press()
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.absorb) * 60) + 14)


func _form() -> void:
	Conjure.close()
	await t.step(160)


## Walk straight over crossing c; true if you reach the other bank.
func _walk(c: Dictionary, secs := 6.0) -> bool:
	Run.P.position = c.p - c.n * (Crossing.live.reach() + 16)
	Run.P.hp = Run.P.max
	for i in int(secs * 60):
		main.world.test_input = {"move": c.n}
		await t.step(1)
		if (Run.P.position - c.p).dot(c.n) > Crossing.live.site.w / 2 + 14: break
	main.world.test_input = {}
	return (Run.P.position - c.p).dot(c.n) > Crossing.live.site.w / 2 + 14


func _table() -> void:
	for k in CrossData.DOES:
		t.check(MagicData.ELS.all(func(e): return CrossData.DOES[k].create.has(e)), "%s: every element does something" % k)
		for d in CrossData.DOES[k].create.values() + CrossData.DOES[k].absorb.values():
			if d.has("as"): t.check(CrossData.LOOKS.has(d["as"]), "%s has a look" % d["as"])
	for z in CrossData.SITES:
		var c := await _go(z, {"marsh": RIVER, "cinder": LAVA, "crag": CHASM}[z])
		t.check(c != null and c._solids.size() > 30, "%s: its solids are found (%d)" % [z, c._solids.size()])


func _river() -> void:
	var c := await _go("marsh", RIVER)
	var q := {"p": c.nearest(RIVER), "n": Vector2.RIGHT}
	t.check(not await _walk(q, 3), "the river stops you")
	Run.P.position = RIVER
	Conjure.open()
	await t.step(12)
	await t.shot("v080-glow.png")
	var was: float = Save.d.xp.get("earth", 0)
	await _cast("earth")
	t.check(c.list.size() == 1 and not Crossing.open_to_walk(c.list[0]), "earth: rocks begin to rise, not all at once")
	await t.step(50)
	await t.shot("v080-stone-forming.png")
	await _form()
	t.check(Save.d.xp.earth > was, "solving it the first time teaches earth (+%.0f)" % (Save.d.xp.earth - was))
	await t.shot("v080-stone.png")
	t.check(await _walk(c.list[0]), "and you walk over the stone bridge")
	# beside it, the river still stops you
	var side: Vector2 = c.list[0].n.orthogonal() * 100
	t.check(not await _walk({"p": c.list[0].p + side, "n": c.list[0].n}, 3), "beside it the river still stops you")
	Run.P.position = RIVER
	was = Save.d.xp.steel
	await _cast("steel")
	await _form()
	t.check(Save.d.xp.steel == was, "a second bridge teaches nothing more")
	t.check(await _walk(c.list[1]), "but you can cross it too")
	Run.P.position = c.list[0].p - c.list[0].n * 150
	await t.step(5)
	await t.shot("v080-steel.png")
	await t.step(2)
	main.world.enter_zone("marsh", RIVER)
	await t.step(5)
	t.check(Crossing.live.list.size() == 2, "they are still there when you come back")
	t.check(await _walk(Crossing.live.list[0]), "and still hold you")
	c = await _go("marsh", RIVER)
	await _cast("frost")
	await _form()
	await t.shot("v080-ice.png")
	var ice: Dictionary = c.list[0]
	Run.P.position = ice.p
	ice.until = Save.d.played + 1
	await t.step(30)
	await t.shot("v080-ice-going.png")
	await t.step(140)
	t.check(c.list.is_empty() and Run.P.position.distance_to(c.nearest(Run.P.position)) > 72, "the ice melts under you, and the river leaves you on a bank")
	t.check(not Run.zone.bad_step(Run.P.position, 10), "on open ground")


func _ford() -> void:
	var c := await _go("marsh", RIVER)
	Conjure.open()
	Run.conj.i = 0
	Run.P.mana = 25
	Run.conj.verb = "absorb"
	Run.conj.i = Conjure.wheel().find("water")
	Conjure.press()
	await t.step(110)
	Conjure.close()
	t.check(Run.P.mana > Run.P.max_mana * .4, "absorbing the river fills your mana (%.0f of %.0f)" % [Run.P.mana, Run.P.max_mana])
	await t.step(120)
	await t.shot("v080-ford.png")
	t.check(await _walk({"p": c.nearest(RIVER), "n": Vector2.RIGHT}, 5), "and the whole river can be waded")
	Run.P.position = c.nearest(RIVER)
	c.ford = .1
	await t.step(20)
	t.check(Run.P.position.distance_to(c.nearest(Run.P.position)) > 72, "until it comes back, and leaves you on a bank")
	Run.P.position = RIVER
	await _cast("water")
	Conjure.close()
	await t.step(150)
	t.check(c.flood > 0 and Crossing.pace(RIVER) < 1, "creating water floods the banks: you wade")
	t.check(Save.d.warned.has("river:create:water"), "the first time, a warning")
	await t.shot("v080-flood.png")
	var k := Karma.value()
	Run.P.position = RIVER
	await _cast("water")
	t.check(Karma.value() < k, "the second, karma")
	for el in ["fire", "wind", "steam", "lightning"]:
		await _cast(el)
		t.check(c.list.is_empty() and Save.d.notes.has("river:create:" + el), "%s shows something and changes nothing" % el)
	await t.shot("v080-river-none.png")


func _lava() -> void:
	var c := await _go("cinder", LAVA)
	var n := 0
	for el in ["water", "earth", "sand", "frost"]:
		c = await _go("cinder", LAVA)
		await _cast(el)
		Conjure.close()
		await t.step(130)
		await t.shot("v080-lava-%s.png" % el)
		var ok := await _walk(c.list[0])
		t.check(ok and Run.P.hp >= Run.P.max - 1, "%s: you cross the lava unburnt" % el)
		n += 1
	c = await _go("cinder", LAVA)
	await _cast("fire", "absorb")
	await _form()
	await t.shot("v080-lava-absorb.png")
	t.check(await _walk(c.list[0]) and Run.P.hp >= Run.P.max - 1, "absorbing its fire sets a wide stretch as stone")
	Run.P.position = c.list[0].p + c.list[0].n.orthogonal() * 200
	Run.P.hp = Run.P.max
	Run.P.iframes = 0
	await t.step(5)
	t.check(Run.P.hp < Run.P.max, "and beside it the lava still burns")


func _worse() -> void:
	for el in ["fire", "wind", "plant"]:
		var c := await _go("cinder", LAVA)
		await _cast(el)
		Conjure.close()
		await t.step(200)
		await t.shot("v080-worse-%s.png" % el)
		t.check(c.grow > 0 or not c.burning.is_empty(), "%s makes the lava worse" % el)
		var at: Vector2 = c.burning[0].p if c.burning else c.nearest(LAVA) + Vector2(-110, 0)
		t.check(Run.zone.in_lava(at), "and it burns on the bank")
	for el in ["steel", "steam", "lightning"]:
		var c := await _go("cinder", LAVA)
		await _cast(el)
		t.check(c.list.is_empty(), "%s: nothing to walk on" % el)


func _chasm() -> void:
	for el in ["earth", "steel", "plant", "frost", "wind"]:
		var c := await _go("crag", CHASM)
		await _cast(el)
		Conjure.close()
		await t.step(130)
		await t.shot("v080-chasm-%s.png" % el)
		t.check(await _walk(c.list[0]), "%s takes you over the chasm" % el)
	var c := Crossing.live
	Run.P.position = c.list[0].p
	Run.P.hp = Run.P.max
	c.list[0].until = Save.d.played + .1
	await t.step(20)
	t.check(Run.P.hp < Run.P.max * .9 and not Run.zone.bad_step(Run.P.position, 10), "when the wind drops with you on it, you fall and climb out hurt")
	for el in ["fire", "water", "sand", "lightning", "steam"]:
		c = await _go("crag", CHASM)
		await _cast(el)
		t.check(c.list.is_empty() and Save.d.notes.has("chasm:create:" + el), "%s falls into the dark" % el)


func _mix() -> void:
	for m in [["marsh", RIVER, "frost", "earth", "reinforced"], ["marsh", RIVER, "sand", "fire", "glassbar"], ["cinder", LAVA, "earth", "frost", "settled"]]:
		var c := await _go(m[0], m[1])
		await _cast(m[2])
		await _form()
		if m[2] == "frost":
			Conjure.open()
			await t.step(10)
			await t.shot("v080-half-circle.png")
		var was: float = Save.d.xp[m[3]]
		await _cast(m[3])
		await _form()
		t.check(c.list.size() == 1 and c.list[0]["as"] == m[4] and c.list[0].until == 0, "%s then %s: it stays (%s)" % [m[2], m[3], m[4]])
		t.check(Save.d.xp[m[3]] > was, "and discovering it teaches %s" % m[3])
		await t.shot("v080-mix-%s.png" % m[4])
		t.check(await _walk(c.list[0]), "and you can cross it")
	var c := await _go("marsh", RIVER)
	await _cast("plant")
	await _form()
	await t.shot("v080-roots.png")
	t.check(await _walk(c.list[0]), "roots hold you")
	Run.P.position = RIVER
	await _cast("fire")
	await t.step(20)
	await t.shot("v080-roots-burn.png")
	await _form()
	t.check(c.list.is_empty(), "fire burns them away")


func _most() -> void:
	var c := await _go("marsh", RIVER)
	for y in [0, 300, -320]:
		Run.P.position = c.at_length(c.along(RIVER) + y)[0] - Vector2(150, 0)
		await _cast("earth")
		await _form()
	t.check(c.list.size() == 2, "a river holds two: the oldest came undone (%d)" % c.list.size())
	t.check(not c.list.any(func(x): return x.p.distance_to(c.nearest(RIVER)) < 60), "and it was the first")
	Run.P.position = Vector2(400, 2000)
	await _cast("earth")
	t.check(c.list.size() == 2, "far from the river, nothing answers")
	# at the map's own bridge: a little to one side of it
	Run.P.position = Vector2(2120, 1290)
	await _cast("steel")
	await _form()
	t.check(c.list[-1].p.distance_to(Vector2(2260, 1172)) > 140, "never on top of the wooden bridge")


func _book() -> void:
	var c := await _go("marsh", RIVER)
	for el in ["earth", "water", "frost"]: await _cast(el)
	Conjure.close()
	Save.d.notes.append("mix:ice+earth")
	await t.step(5)
	t.check(c.list.size() >= 1, "crossings stand")
	main.book.gsel = "river"
	main.book.open_section("journal", "notes")
	await t.step(80)
	main.book.gsel = "river"
	main.book.refresh()
	await t.step(20)
	await t.shot("v080-book.png")

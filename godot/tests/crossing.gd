extends RefCounted
## Conjuring at the world's crossings (v0.80), from the late test save: the river of Saltmarsh, the lava of Cinder Road
## and the chasm of Galecrag. Run one part alone: node tools/godot/test.mjs crossing <part>

const PARTS := ["glow", "table", "river", "ford", "lava", "crust", "worse", "chasm", "mix", "most", "book"]
const RIVER := Vector2(1820, 3590)
const LAVA := Vector2(8335, 3060)
const CHASM := Vector2(3400, 7170)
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
	main.world.test_input = {}
	# (the Rime Witch lives in peace: this kills every creature there is, and her death stops you to look)
	await t.from_save("late", zone, at, {"cross": {}, "notes": [], "warned": [], "witch": {"end": "trust"}}.merged(extra, true))
	await t.step(3)
	for e in Run.E.duplicate():
		if not e.trouble: e.hp = 0
	await t.step(3)
	Run.banner.t = 0.0
	Run.P.hp = Run.P.max
	return Crossing.live


func _cast(el: String, verb := "create") -> void:
	Run.P.mana = Run.P.max_mana
	t.conjure(el, verb)
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.absorb) * 60) + 14)


func _form() -> void:
	Conjure.close()
	await t.step(160)


## The way straight over, from where the test stands.
func _over(c: Crossing) -> Vector2: return RIVER.direction_to(c.nearest(RIVER))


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
		var c := await _go(z, {"marsh": RIVER, "cinder": LAVA, "crag": CHASM, "deep1": Vector2(4368, 3264), "quarry": Vector2(77.2 * 48, 78.0 * 48)}[z])
		t.check(c != null and (z == "marsh" or c._solids.size() > (5 if CrossData.SITES[z].has("cut") else 30)), "%s: its solids are found (%d)" % [z, c._solids.size()])      # (the marsh's water is its tide)


func _river() -> void:
	var c := await _go("marsh", RIVER)
	var q := {"p": c.nearest(RIVER), "n": _over(c)}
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
	Run.P.position = c.list[0].p - c.list[0].n * (c.reach() + 30)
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
	await t.step(160)
	t.check(c.list.is_empty() and Run.P.position.distance_to(c.nearest(Run.P.position)) > c.site.w / 2, "the ice melts under you, and the river leaves you on a bank")
	t.check(not Run.zone.bad_step(Run.P.position, 10), "on open ground")


func _ford() -> void:
	var c := await _go("marsh", RIVER)
	Run.P.mana = 25
	t.conjure("water", "absorb")
	await t.step(110)
	Conjure.close()
	t.check(Run.P.mana > Run.P.max_mana * .4, "absorbing the river fills your mana (%.0f of %.0f)" % [Run.P.mana, Run.P.max_mana])
	await t.step(120)
	await t.shot("v080-ford.png")
	t.check(await _walk({"p": c.nearest(RIVER), "n": _over(c)}, 5), "and the whole river can be waded")
	Run.P.position = c.nearest(RIVER)
	c.ford = .1
	await t.step(20)
	t.check(Run.P.position.distance_to(c.nearest(Run.P.position)) > c.site.w / 2, "until it comes back, and leaves you on a bank")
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


## The crust of ice breaks under whoever stays on it (v0.196.1).
func _crust() -> void:
	var c := await _go("cinder", LAVA)
	await _cast("frost")
	await _form()
	var x: Dictionary = c.list[0]
	# running over it, and then a while in the middle
	t.check(await _walk(x) and Run.P.hp >= Run.P.max - 1, "straight over, it holds")
	t.check(not x.trod.is_empty(), "but it has cracked where you trod")
	await t.step(90)
	t.check(Crossing.hole(Run.zone, x.p) and Run.zone.in_lava(x.p), "and a second later there is a hole")
	t.check(Run.zone.bad_step(x.p, 14), "that creatures go round")
	for side in [-1, 1]:
		c = await _go("cinder", LAVA)
		await _cast("frost")
		await _form()
		x = c.list[0]
		Run.P.position = x.p + x.n * side * (c.reach() + 10)
		for i in 200:
			var d: float = (Run.P.position - x.p).dot(x.n) * side
			main.world.test_input = {"move": -x.n * side} if d > -30 else {}      # (past the middle: the other bank is nearer)
			await t.step(1)
			if Run.P.hp < Run.P.max * .9: break
		main.world.test_input = {}
		var lost := 1 - Run.P.hp / Run.P.max
		t.check(lost > .1 and lost < .2, "you stop and fall in: %d %%" % roundi(lost * 100))
		t.check((Run.P.position - x.p).dot(x.n) * side > c.site.w / 2, "and come out on the bank you set off from")
		var hp := Run.P.hp
		await t.step(60)
		t.check(Run.P.hp >= hp - 1, "where nothing burns")
	# nobody on it: whole until its time, and then whoever is on it falls too
	c = await _go("cinder", LAVA)
	await _cast("frost")
	await _form()
	x = c.list[0]
	await t.step(300)
	t.check(x.trod.is_empty() and not x.going, "nobody treads on it: whole")
	var e: Enemy = main.world.add_creature(Enemy.make("spiker", x.p, 5))
	e.stun = 9.0
	for i in 130:
		if e.hp < e.max: break
		await t.step(1)
	t.check(e.hp < e.max and absf((e.position - x.p).dot(x.n)) > c.site.w / 2, "a creature falls as you do")
	c = await _go("cinder", LAVA)
	await _cast("frost")
	await _form()
	x = c.list[0]
	x.from = {Run.P.get_instance_id(): 1.0}
	Run.P.position = x.p + x.n * 20
	await t.step(1)
	x.until = Save.d.played
	await t.step(4)
	t.check((Run.P.position - x.p).dot(x.n) > c.site.w / 2 and Run.P.hp < Run.P.max, "its time over, you fall the same")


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


## The light runs along the real shore, only while you conjure, and not if you chose to do it right here.
func _glow() -> void:
	for z in {"marsh": RIVER, "cinder": LAVA, "crag": CHASM}:
		var c := await _go(z, {"marsh": RIVER, "cinder": LAVA, "crag": CHASM, "deep1": Vector2(4368, 3264), "quarry": Vector2(77.2 * 48, 78.0 * 48)}[z])
		await t.step(20)
		t.check(not c._glow.visible, "%s: no light while you do nothing" % z)
		Conjure.open()
		Conjure.choose("crossing")
		await t.step(40)
		t.check(c._glow.visible and c._shown == 1.0 and c._hot == 1.0, "%s: its shore lights up" % z)
		await t.shot("v086-glow-%s.png" % z)
		var im: Image = load("res://assets/shores/%s.png" % z).get_image()
		var box: Array = c.site.get("box", [0, 0, Run.zone.size.x, Run.zone.size.y])
		var k: Vector2 = Vector2(im.get_size()) / Vector2(box[2], box[3])
		var o := Vector2(box[0], box[1])
		var off := 0
		for i in range(1, c.pts.size() - 1):
			if im.get_pixelv(Vector2i((c.pts[i] - o) * k)).r8 <= 128: off += 1
		t.check(off == 0 and im.get_pixelv(Vector2i((Run.P.position - o) * k)).r8 < 128, "and its outline fits the map: the middle inside, you outside")
		await _both_shores(c, z)
		Conjure.back()
		Conjure.choose("here")
		await t.step(40)
		t.check(not c._glow.visible, "%s: dark again if you conjure right here" % z)
		Conjure.close()


## Measured on the picture itself: at each height beside you, the light on one shore and on the other.
func _both_shores(c: Crossing, z: String) -> void:
	main.hud.hide()
	Run.P.hide()
	var flow := Run.zone.get_node_or_null("Vale/LavaFlow")
	if flow: flow.hide()      # (what moves by itself would count as light)
	# (five pictures, and the median: what blows across one of them is not the glow)
	var ims: Array[Image] = []
	for n in 5:
		await t.step(9)
		await RenderingServer.frame_post_draw
		ims.append(t.get_viewport().get_texture().get_image())
	# (and one without it, to know where the ground is white already)
	c._glow.self_modulate.a = 0
	c._glow.hide()
	c.set_process(false)
	await t.step(3)
	await RenderingServer.frame_post_draw
	var bare: Image = t.get_viewport().get_texture().get_image()
	c.set_process(true)
	c._glow.self_modulate.a = 1
	c._glow.show()
	var im := ims[0]
	im.save_png("res://../test/v086-shores-%s.png" % z)
	main.hud.show()
	Run.P.show()
	var to: Transform2D = c.get_viewport().get_canvas_transform()
	var k: Vector2 = Vector2(im.get_size()) / c.get_viewport_rect().size
	var l := c.along(Run.P.position)
	var worst := 0.0
	var least := 1.0
	var said := []
	for h in range(-200, 201, 40):
		var q: Array = c.at_length(l + h)
		# (not where snow lies on a shore: it is white already)
		var snow := false
		var white := 0
		for i in range(-130, 131):
			var p: Vector2 = to * (q[0] + q[1].orthogonal() * i) * k
			white = white + 1 if Rect2(Vector2.ZERO, im.get_size()).has_point(p) and bare.get_pixelv(Vector2i(p)).get_luminance() > .85 else 0
			if white > 6: snow = true
		if snow: continue
		# (nor where the dark disc round you lies over one of them)
		if [-1.0, 1.0].any(func(side): return (to * (q[0] + q[1].orthogonal() * side * c.site.w / 2)).distance_to(c.get_viewport_rect().size / 2) < 84): continue
		var gaps := []
		for shot in ims:
			var lit := []
			for side in [-1.0, 1.0]:
				# the brightest point across this shore
				var best := 0.0
				for i in range(20, maxi(130, int(c.site.w / 2) + 60)):
					var p: Vector2 = to * (q[0] + q[1].orthogonal() * side * i) * k
					if Rect2(Vector2.ZERO, im.get_size()).has_point(p): best = maxf(best, shot.get_pixelv(Vector2i(p)).get_luminance())
				lit.append(best)
				least = minf(least, best)
			gaps.append(lit[0] - lit[1])
		gaps.sort()
		worst = maxf(worst, absf(gaps[2]))
		said.append("%.2f" % gaps[2])
	print("      %s, one shore/the other: %s" % [z, said])
	t.check(said.size() >= 6 and worst < .12 and least > .1, "%s: both shores shine alike (at most %.2f apart, at least %.2f each)" % [z, worst, least])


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
	await t.step(90)
	t.check(c.list.is_empty(), "fire burns them away")


func _most() -> void:
	var c := await _go("marsh", RIVER)
	for y in [0, 300, -320]:
		Run.P.position = c.at_length(c.along(RIVER) + y)[0] - _over(c) * (Crossing.live.site.w / 2 + 60)
		await _cast("earth")
		await _form()
	t.check(c.list.size() == 2, "a river holds two: the oldest came undone (%d)" % c.list.size())
	t.check(not c.list.any(func(x): return x.p.distance_to(c.nearest(RIVER)) < 60), "and it was the first")
	Run.P.position = Vector2(400, 2000)
	await _cast("earth")
	t.check(c.list.size() == 2, "far from the river, nothing answers")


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

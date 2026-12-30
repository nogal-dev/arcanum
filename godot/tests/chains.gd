extends "res://tests/late.gd"
## The twelve chains (v0.183, Chains, ChainFX): node tools/godot/test.mjs chains <part>
## harm, harm2: what each takes from three of them; alone, alone2: from one; keys: the blade caught, the links torn out; water: where the wave leaves them;
## stones: earth's two halves; ivy; mirage; boil: steam set off by something else; threads: light's; tied: darkness's; miles: with every mastery; bars: from the bar, with
## real creatures; book; fast: how long one takes; solo-<element>: filmed.
const CH_PARTS := ["harm", "harm2", "alone", "alone2", "keys", "water", "stones", "ivy", "mirage", "boil", "threads", "tied", "miles", "miles2", "miles3", "book", "bars", "bars2", "fast"]
const EACH := 100.0 / (14.0 / 13.0)
const THREE := [Vector2(130, 0), Vector2(240, 55), Vector2(350, -5)]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _movie(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in CH_PARTS)
	for part in CH_PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_c_" + part)


func _clean() -> void:
	super()
	Chains.wipe(Run.LINKS)
	Run.LINKS = []
	Run.shield.t = 0.0
	for e in Run.E: for k in ["mirage", "boil", "dazed", "paced", "blind", "hurled"]: if e.has_meta(k): e.remove_meta(k)


func _link(el: String, mods := {}, at := Vector2(130, 0)) -> Dictionary:
	var m := _plain()
	m.merge(mods, true)
	return Chains.open(el, EACH, m, t.player().position + at)


## How much each has lost, statuses apart, after so many frames; `still`: put back where they were.
func _after(row: Array, n: int, still := true) -> Array:
	var at: Array = row.map(func(e): return e.position)
	for i in n:
		for k in row.size():
			_bare(row[k])
			if still and not row[k].has_meta("borne"): row[k].position = at[k]
		await t.step(1)
	return row.map(func(e): return _lost(e))


func _each(some: Dictionary, places: Array) -> void:
	await _open()
	for el in some:
		_clean()
		await t.step(3)
		var row := places.map(func(p): return _doll(p))
		await t.step(2)
		for e in row: e.hp = 99999.0
		var w := _link(el)
		var got: Array = await _after(row, some[el][0], el != "water")
		var want: Array = some[el][1]
		var ok := true
		for i in want.size(): ok = ok and _near(got[i], want[i], 4)
		t.check(ok, "%s: %s, for %s" % [el, got, want])
		if el != "plant" and el != "sand": t.check(not Chains._live(w), "%s: nothing left of it" % el)


func _c_harm() -> void: await _each({"fire": [260, [45, 45, 175]], "earth": [200, [110, 60, 30]], "wind": [240, [45, 45, 45]], "lightning": [200, [90, 135, 90]], "steel": [330, [75, 75, 75]]}, THREE)
func _c_harm2() -> void: await _each({"frost": [300, [60, 60, 60]], "sand": [100, [60, 60, 60]], "steam": [400, [40, 40, 40]], "light": [330, [105, 105, 105]], "dark": [380, [45, 45, 45]], "plant": [330, [150, 0, 0]]}, THREE)
func _c_alone() -> void: await _each({"fire": [260, [135]], "water": [200, [55]], "earth": [200, [110]], "wind": [240, [45]], "lightning": [200, [100]], "steel": [330, [95]]}, [THREE[0]])
func _c_alone2() -> void: await _each({"frost": [300, [60]], "sand": [100, [60]], "steam": [400, [40]], "light": [330, [60]], "plant": [360, [150]]}, [THREE[0]])


# ---- pressed again

func _c_keys() -> void:
	await _open()
	var P: Player = t.player()
	for id in Magic.ALL_IDS: if not Save.d.seen.has(id): Save.d.seen.append(id)
	for q: Array in [["wind", true], ["wind", false], ["steel", true], ["steel", false]]:
		_clean()
		await t.step(3)
		var row := (THREE.slice(0, 2) as Array).map(func(p): return _doll(p))
		await t.step(2)
		for e in row: e.hp = 99999.0
		Save.d.slots[0] = {"el": q[0], "form": "chain", "inf": null, "carry": []}
		Run.cds[0] = 0.0
		P.mana = P.max_mana
		var casts := 0
		var most := 0
		var got := 0
		var was := false
		for i in 320:
			Run.cds[0] = 99.0 if i > 3 else 0.0
			var press := i < 3
			for w in Run.LINKS:
				most = maxi(most, int(w.s.get("pass", 0)))
				if q[1] and i > 12: press = Chains.in_time(w) if q[0] == "wind" else w.s.since >= 0 and w.t - w.s.since > .5
				if w.s.get("pulled", -1.0) >= 0 and not w.s.loose: got += 1
			if press and was and i > 12: press = false      # (a new press each time)
			was = press
			_point(Vector2(200, 0))
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [press, false, false, false], "aim": P.position + Vector2(130, 0)}
			for e in row: _bare(e)
			await t.step(1)
			casts = maxi(casts, Run.LINKS.size())
		t.main.world.test_input = {}
		var lost: Array = row.map(func(e): return _lost(e))
		t.check(casts == 1, "%s: one at a time" % q[0])
		if q[0] == "wind": t.check(most == (3 if q[1] else 1), "the blade, %s: %d trips, %s" % ["caught" if q[1] else "let go", most, lost])
		else: t.check((got > 0) == q[1], "the links, %s: %s" % ["torn out" if q[1] else "left", lost])
	# held down all along: it is cast once and not caught by itself
	_clean()
	await t.step(3)
	_doll(THREE[0]).hp = 99999.0
	Save.d.slots[0] = {"el": "wind", "form": "chain", "inf": null, "carry": []}
	Run.cds[0] = 0.0
	var most := 0
	for i in 70:
		t.main.world.test_input = {"move": Vector2.ZERO, "slots": [true, false, false, false], "aim": P.position + Vector2(130, 0)}
		await t.step(1)
		for w in Run.LINKS: most = maxi(most, w.s.get("pass", 0))
	t.main.world.test_input = {}
	t.check(most == 1, "held down, it isn't caught by itself")


# ---- one by one

func _c_water() -> void:
	await _open()
	for tier in ["normal", "elite", "boss"]:
		_clean()
		await t.step(3)
		var row := THREE.map(func(p): return _doll(p))
		row[0].tier = tier
		await t.step(2)
		var at: Array = row.map(func(e): return e.position)
		for e in row: e.hp = 99999.0
		_link("water")
		var got: Array = await _after(row, 200, false)
		var moved: Array = range(3).map(func(i): return roundi(row[i].position.distance_to(at[i])))
		var apart: float = row[0].position.distance_to(row[2].position)
		t.check((apart < 90) == (tier == "normal") and (moved[0] < 5) == (tier == "boss"), "%s first: %s, moved %s, %d from first to last" % [tier, got, moved, apart])
		t.check(not row.any(func(e): return e.has_meta("borne")), "and they are let go")
	# against a wall
	await _find(4, true)
	_clean()
	await t.step(3)
	var e := _doll(Vector2(190, 0))
	await t.step(2)
	e.hp = 99999.0
	e.max = 1000.0
	_link("water", {}, Vector2(190, 0))
	var got: Array = await _after([e], 160, false)
	t.check(_near(got[0], 105, 6), "one against the wall: %s (55, and a crash of 50)" % [got])


func _c_stones() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var e := _doll(THREE[0])
	await t.step(2)
	e.hp = 99999.0
	e.max = 1000.0
	_link("earth")
	await _after([e], 90)
	t.check(Chains.rocks.size() == 2 and Chains.rocks.all(func(r): return r.body != null), "two stones behind it")
	if Chains.rocks.size() < 2: return
	var a: Vector2 = Chains.rocks[0].p
	var b: Vector2 = Chains.rocks[1].p
	t.check(a.distance_to(b) - 2 * ChainData.KINDS.earth.stone < 24, "with little room between them: %.0f" % (a.distance_to(b) - 44))
	t.check(t.main.world.zone.bad_step(a, 10) and not t.main.world.zone.blocks_magic(a, 6), "they stop your step and not your spells")
	# thrown against them
	e.hp = 99999.0
	e.kx = 700.0
	e.ky = -120.0
	Crash.fling(e, Crash.HARD)
	await _after([e], 40, false)
	t.check(_lost(e) >= 65, "thrown against one: %d" % _lost(e))
	t.check(Chains.rocks.filter(func(r): return r.broke >= 0).size() == 1, "and only that one breaks")
	_link("earth", {}, e.position - P.position)
	await t.step(100)
	t.check(Chains.rocks.filter(func(r): return r.broke < 0 and Run.time < r.till).size() == 2, "two at most")
	await t.step(420)
	t.check(Chains.rocks.is_empty(), "and they go")


func _c_ivy() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(THREE[0])
	var b := _doll(THREE[1])
	var c := _doll(THREE[2])
	var d := _doll(Vector2(250, -90))
	await t.step(2)
	var row := [a, b, c, d]
	for e in row: e.hp = 99999.0
	var w := _link("plant")
	await _after(row, 90)
	t.check(w.s.ivy.size() == 1 and _lost(a) > 20 and _lost(b) == 0, "it holds one: %s" % [row.map(func(e): return _lost(e))])
	# somebody brushes against it
	b.position = a.position + Vector2(a.r + b.r + 4, 0)
	await _after(row, 20)
	t.check(w.s.ivy.size() == 2 and is_same(w.s.ivy[1].e, b), "whoever brushes against it catches it")
	b.position = t.player().position + THREE[1]
	# it dies
	await _after(row, 3)
	b.hp = 0
	await _after([a, c, d], 40)
	t.check(w.s.ivy.size() == 4, "and when it dies, to the two nearest: %d" % w.s.ivy.size())


func _c_mirage() -> void:
	await _open()
	var P: Player = t.player()
	for boss in [false, true]:
		_clean()
		await t.step(3)
		var a := _foe("pebble", Vector2(150, 0), "normal")
		var b := _foe("pebble", Vector2(230, 40), "normal")
		await t.step(2)
		for e in [a, b]:
			e.aggro = true
			e.hp = 9999.0
			if boss: e.tier = "boss"
		P.hp = P.max
		_link("sand", {}, Vector2(150, 0))
		await t.step(50)
		t.check(a.has_meta("mirage") and b.has_meta("mirage"), "both take somebody else for you")
		var lost := [a.hp, b.hp]
		var turned := false
		for i in 240:
			if a.has_meta("mirage") and not boss: turned = turned or is_same(Chains.bait(a, P), b)
			await t.step(1)
			if not a.has_meta("mirage") and not b.has_meta("mirage"): break
		await t.step(60)
		t.check(P.hp >= P.max - 1, "and that blow isn't for you")
		if not boss: t.check(turned and (lost[0] > a.hp or lost[1] > b.hp), "but for one of them: %.0f, %.0f" % [lost[0] - a.hp, lost[1] - b.hp])
		for e in [a, b]: e.hp = 0


func _c_boil() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := THREE.map(func(p): return _doll(p))
	await t.step(2)
	for e in row: e.hp = 99999.0
	_link("steam")
	await _after(row, 80)
	Combat.hit_enemy(row[1], EACH, "fire", _plain(), {"form": "orb", "no_status": true})
	var got: Array = await _after(row, 90)
	t.check(_near(got[0], 110, 4) and _near(got[2], 110, 4) and got[1] > 180, "struck in the middle, all three burst: %s" % [got])
	t.check(not row.any(func(e): return e.has_meta("boil")), "and are as they were")
	# close together, two bursts at most
	_clean()
	await t.step(3)
	row = [Vector2(130, 0), Vector2(160, 20), Vector2(165, -20)].map(func(p): return _doll(p))
	await t.step(2)
	for e in row: e.hp = 99999.0
	_link("steam")
	await _after(row, 80)
	Combat.deal(row[0], 1, Color.WHITE, true)
	Combat.hit_enemy(row[0], 0.01, "wind", _plain(), {"form": "orb", "no_status": true})
	got = await _after(row, 90)
	t.check(got.max() <= 40 + 140 + 6 and got.min() >= 170, "in a heap, two bursts reach each: %s" % [got])


func _c_threads() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := [Vector2(130, -70), Vector2(260, 0), Vector2(130, 70)].map(func(p): return _doll(p))
	var by := _doll(Vector2(0, 240))
	var out := _doll(Vector2(420, 0))
	await t.step(2)
	for e in row + [by, out]: e.hp = 99999.0
	var w := _link("light", {}, Vector2(130, -70))
	await _after(row + [by, out], 90)
	t.check(w.s.shut >= 0, "the figure closes")
	by.position = (row[0].position + row[1].position) / 2
	var got: Array = await _after(row + [by, out], 60)
	t.check(got == [105, 105, 105, 40, 0] or _near(got[3], 40) and _near(got[0], 105) and got[4] == 0, "those joined, whoever crosses, and whoever doesn't: %s" % [got])
	var o: Vector2 = w.o
	t.player().position += Vector2(-60, 60)
	await t.step(3)
	t.check(w.o == o and Chains.threads(w)[0][0] == o, "its first end stays where you cast it")


func _c_tied() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := THREE.map(func(p): return _doll(p))
	await t.step(2)
	for e in row: e.hp = 99999.0
	_link("dark")
	await _after(row, 90)
	Combat.hit_enemy(row[1], EACH, "steel", _plain(), {"form": "orb", "no_status": true})
	var hit := _lost(row[1]) - 45
	var got: Array = await _after(row, 30)
	t.check(_near(got[0], 45 + hit * .3, 3) and _near(got[2], 45 + hit * .3, 3), "a blow of %d, felt by the others: %s" % [hit, got])
	_clean()
	Umbra.clear()
	await t.step(3)
	var e := _doll(THREE[0])
	await t.step(2)
	e.hp = 99999.0
	_link("dark")
	await _after([e], 90)
	t.check(Umbra.risen(e), "one by itself: its shadow rises")


func _c_miles() -> void: await _mastered(0)
func _c_miles2() -> void: await _mastered(1)
func _c_miles3() -> void: await _mastered(2)


## All of a chain's own improvements on one side, on the other, and both.
func _mastered(side: int) -> void:
	await _open()
	Save.d.xp.chain = Rules.xp_for_level("chain", Magic.deep_max("chain") if side == 2 else 31) + 1
	if not Save.d.seen.has("chain"): Save.d.seen.append("chain")
	for m in Magic.def("chain").miles: Save.d.picks["chain:m%d" % m[0]] = mini(side, 1)
	Rules.invalidate()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(3)
		var row := (THREE + [Vector2(300, -90), Vector2(420, 60)]).map(func(p): return _doll(p))
		await t.step(2)
		for e in row: e.hp = 99999.0
		var w := _link(el)
		var got: Array = await _after(row, 200 if el == "steel" else 130, el != "water")
		var n: int = got.filter(func(x): return x > 0).size()
		t.check(w.on.size() >= 1 and (n >= 4 or el == "plant" or side == 1 and n >= 3), "%s: %s" % [el, got])
	t.check(Rules.mile("chain", "Web") == (side != 1) and Rules.mile("chain", "Static web") == (side != 0), "(with them on)")


# ---- the book, and from the bar

func _c_book() -> void:
	await _open()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	for el in MagicData.ELS + MagicData.LATE:
		Spellbook.make(el, "chain")
		var d: Dictionary = ChainData.KINDS[el]
		t.check(TranslationServer.translate(d.desc) != d.desc and ResourceLoader.exists("res://assets/spells/%s-chain.png" % el), "%s: its text and its picture" % el)
	for i in 4: Save.d.slots[i] = {"el": ["water", "steel", "light", "sand"][i], "form": "chain", "inf": null, "carry": []}
	t.main.book.open_section("spells", "make")
	await t.step(30)
	await t.shot("chain-book.png")
	t.main.book.close()
	await t.step(40)


func _c_bars() -> void: await _barry(["fire", "water", "earth", "wind", "lightning", "steel"])
func _c_bars2() -> void: await _barry(["plant", "frost", "sand", "steam", "light", "dark"])


func _barry(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	for el in some:
		_clean()
		await t.step(3)
		var foes := ["pebble", "spiker", "wisp"].map(func(id): return _foe(id, Vector2(randf_range(130, 260), randf_range(-60, 60)), "normal"))
		for f in foes:
			f.aggro = true
			f.hp = 4000.0
		Save.d.slots[0] = {"el": el, "form": "chain", "inf": null, "carry": []}
		for i in 300:
			P.hp = P.max
			P.mana = P.max_mana
			Run.cds[0] = minf(Run.cds[0], .5)
			_point(foes[0].position - P.position)
			t.main.world.test_input = {"move": Vector2.from_angle(i * .03), "slots": [i % 20 < 10, false, false, false], "aim": foes[0].position}
			await t.step(1)
		t.main.world.test_input = {}
		t.check(foes.all(func(f): return is_instance_valid(f) and f.hp < 4000), "%s, from the bar: %s" % [el, foes.map(func(f): return roundi(4000 - f.hp))])
		t.check(Icons.of_spell(el, "chain") != null and Spellbook.title(el, "chain") != "", "its picture and its name: %s" % Spellbook.title(el, "chain"))
		for f in foes: f.hp = 0
		await t.step(20)


func _c_fast() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(2)
		var row := THREE.map(func(p): return _doll(p))
		await t.step(2)
		for e in row: e.hp = 99999.0
		_link(el)
		OrbFX.spent = 0
		await t.step(60)
		var ms := OrbFX.spent / 1000.0 / 60
		t.check(ms < 6, "%s: %.2f ms a frame drawn" % [el, ms])


# ---- filmed: three of them, and then one

func _movie(el: String) -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 60
	var c := P.position
	var cam := _camera(c, 2.05)
	var n := 0
	for act in 2:
		_clean()
		P.position = c
		_point(Vector2(200, 0))
		var spots: Array = ([Vector2(150, -78), Vector2(285, 10), Vector2(140, 84)] if el == "light" else [Vector2(125, 34), Vector2(235, -50), Vector2(345, 30)]) if act == 0 else [Vector2(170, 0)]
		if act == 0 and el == "plant": spots = [Vector2(125, 34), Vector2(255, -55), Vector2(250, 95)]
		if act == 0 and el == "lightning": spots.append(Vector2(330, -110))
		if act == 0 and el == "earth": spots += [Vector2(250, 75), Vector2(350, -100), Vector2(335, 110)]
		var row := spots.map(func(p): return _doll(p))
		var by = _doll(Vector2(215, 170)) if el == "light" and act == 0 else null
		await t.step(4)
		if el == "plant" and act == 0: row[0].hp = 60.0
		var secs := {"steel": 3.0, "plant": 6.5 if act == 0 else 3.5, "wind": 4.6, "steam": 4.0, "light": 4.5, "dark": 4.5, "sand": 4.0, "earth": 3.0 if act == 0 else 4.2, "frost": 4.0}.get(el, 3.2) as float
		for i in int(secs * 30):
			for sub in 2:
				var f := i * 2 + sub
				if f == 14:
					Run.cast_on_book("chain", 0)
					_link(el, {}, spots[0])
				for w in Run.LINKS:
					if el == "wind" and w.s.pass < 3 and Chains.in_time(w): w.s.caught = true
					if el == "steel" and w.s.since >= 0 and w.t - w.s.since > .9 and w.s.pulled < 0: Chains.pull(w)
				if el == "steam" and f == 120: Combat.hit_enemy(row[0], 20, "steel", _plain(), {"form": "orb", "no_status": true})
				if el == "dark" and act == 0 and f in [110, 160]: Combat.hit_enemy(row[1], 50, "steel", _plain(), {"form": "orb", "no_status": true})
				if el == "earth" and act == 1 and f == 150:
					row[0].kx = 700.0
					row[0].ky = -130.0
					Crash.fling(row[0], Crash.HARD)
				if by != null and f > 110: by.position.y -= 1.3
				if el in ["light", "dark"] and f > 90 and f < 150: P.position += Vector2(-.6, .8)
				for e in row: if is_instance_valid(e) and not (el == "plant" and act == 0 and is_same(e, row[0])): e.hp = 99999.0
				if by != null: by.hp = 99999.0
				cam.global_position = c + Vector2(165, 0)
				cam.reset_smoothing()
				Run.TX.clear()
				await t.step(1)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/chain-%s-%03d.jpg" % [LOOK, el, n], .92)
			n += 1
	t.check(true, "%s: filmed, %d frames" % [el, n])

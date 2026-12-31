extends "res://tests/chains.gd"
## The twelve chains with the Seeking rune (v0.193, ChainSeeker, ChainFX): node tools/godot/test.mjs seek_chain <part>
## one, one2: what one by itself takes; two, two2: two of them with a wall between; three: three in sight take what a plain chain does; miles: with the masteries it
## clashes with; ghosts: sand's, and how many each takes; stones; loose: he dies, or walks away; bars, bars2: from the bar; fast; solo-<element>: filmed.
const SC := ["one", "one2", "two", "two2", "three", "miles", "ghosts", "stones", "loose", "loose2", "loose3", "sbars", "sbars2", "cost"]
const SPOT := Vector2(150, 0)
const PAIR := [Vector2(120, -50), Vector2(290, -50)]
var walls := []


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _sfilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in SC)
	for part in SC:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_s_" + part)


func _block(from: Vector2, size: Vector2) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(0) | Storeys.magic(0)
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	s.position = size / 2
	b.add_child(s)
	var c := Polygon2D.new()
	c.polygon = [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
	c.color = Color("#7d786e")
	b.add_child(c)
	b.position = t.player().position + from
	t.main.world.zone.add_child(b)
	walls.append(b)


func _between() -> void: _block(Vector2(194, -250), Vector2(22, 246))


func _clean() -> void:
	super()
	for b in walls: if is_instance_valid(b): b.free()
	walls = []


func _go(el: String, places: Array, n: int, walled := false, more := {}) -> Array:
	_clean()
	await t.step(3)
	if walled: _between()
	var row := places.map(func(p): return _doll(p))
	await t.step(3)
	for e in row:
		e.hp = 99999.0
		e.max = 1000.0
	var m := {"runes": ["seeking"]}
	m.merge(more, true)
	ch_w = _link(el, m, places[0])
	return [row, await _after(row, n, el != "water")]
var ch_w: Dictionary


func _table(some: Dictionary, places: Array, walled := false) -> void:
	await _open()
	for el in some:
		var got: Array = (await _go(el, places, some[el][0], walled))[1]
		var want: Array = some[el][1]
		t.check(range(want.size()).all(func(i): return _near(got[i], want[i], 4)), "%s: %s, for %s" % [el, got, want])
		t.check(not Chains._live(ch_w) or el == "sand", "%s: nothing left of it" % el)


## (Earth's halves do a little more because of the seal of stone, that the test save has; darkness alone, with its shadow's five seconds; and tied, each feels the claw.)
func _s_one() -> void: await _table({"fire": [250, [220]], "water": [420, [110]], "earth": [200, [187]], "wind": [300, [72]], "lightning": [260, [160]], "steel": [400, [170]]}, [SPOT])
func _s_one2() -> void: await _table({"plant": [420, [262]], "frost": [330, [120]], "sand": [140, [120]], "steam": [420, [80]], "light": [400, [105]], "dark": [440, [215]]}, [SPOT])
func _s_two() -> void: await _table({"fire": [280, [202, 45]], "water": [420, [118, 85]], "earth": [200, [148, 60]], "wind": [330, [72, 45]], "lightning": [260, [135, 135]], "steel": [420, [116, 75]]}, PAIR, true)
func _s_two2() -> void: await _table({"frost": [360, [96, 60]], "sand": [160, [96, 60]], "steam": [440, [64, 40]], "light": [430, [105, 105]], "dark": [460, [72, 53]]}, PAIR, true)


## In the open, with as many as it touches: what a plain chain does.
func _s_three() -> void:
	await _open()
	for el in ["fire", "earth", "wind", "steel", "frost", "steam", "light"]:
		var got: Array = (await _go(el, THREE, 420 if el in ["steam", "light"] else 330))[1]
		var want: Array = {"fire": [45, 45, 175], "earth": [110, 60, 60], "wind": [45, 45, 45], "steel": [75, 75, 75], "frost": [60, 60, 60], "steam": [40, 40, 40], "light": [105, 105, 105]}[el]
		t.check(range(3).all(func(i): return _near(got[i], want[i], 4)), "%s: %s, for %s" % [el, got, want])


func _s_miles() -> void:
	await _open()
	for side in 2:
		Save.d.xp.chain = Rules.xp_for_level("chain", 31) + 1
		for m in Magic.def("chain").miles: Save.d.picks["chain:m%d" % m[0]] = side
		Rules.invalidate()
		print("    side %d: " % side, ["Fork", "Return", "Arc", "Storm chain", "Overcharge", "Double strike", "Leech", "Long arc"].filter(func(m): return Rules.mile("chain", m)))
		for el in MagicData.ELS + MagicData.LATE:
			var mana: float = t.player().mana
			var got: Array = (await _go(el, [SPOT], 170))[1]
			print("    %d %s: %s, %d touches" % [side, el, got, 0 if ch_w.had.is_empty() else ch_w.had.values()[0]])
			t.check(got[0] > 40, "%s on its own" % el)


func _s_ghosts() -> void:
	await _open()
	for q: Array in [["normal", 3], ["elite", 2], ["boss", 1]]:
		_clean()
		await t.step(3)
		var e := _foe("spiker", Vector2(90, 0), "normal")
		await t.step(2)
		e.tier = q[0]
		e.aggro = true
		var P: Player = t.player()
		_link("sand", {"runes": ["seeking"]}, Vector2(90, 0))
		var gone := 0
		for i in 900:
			e.hp = 9999.0
			P.hp = P.max
			await t.step(1)
			for w in Run.LINKS: gone = maxi(gone, w.s.get("pairs", []).filter(func(p): return p[1].has("gone")).size())
			if i > 100 and not e.has_meta("mirage"): break
		t.check(gone == q[1], "%s: %d of you, and he goes for them all" % [q[0], gone])
		t.check(not e.has_meta("mirage"), "and then sees you again")
		e.hp = 0


func _s_stones() -> void:
	await _open()
	var r: Array = await _go("earth", [SPOT], 170)
	t.check(Chains.rocks.size() == 2 and Chains.rocks.all(func(s): return s.body != null), "its halves stay behind him: %d" % Chains.rocks.size())
	r = await _go("earth", PAIR, 170, true)
	t.check(Chains.rocks.is_empty(), "with two of them, they crumble")


func _s_loose() -> void: await _lost_one(["fire", "water", "earth", "wind"])
func _s_loose2() -> void: await _lost_one(["lightning", "steel", "plant", "frost"])
func _s_loose3() -> void: await _lost_one(["sand", "steam", "light", "dark"])
func _lost_one(some: Array) -> void:
	await _open()
	for el in some:
		# he dies after the first blow
		_clean()
		await t.step(3)
		var e := _doll(SPOT)
		await t.step(2)
		e.hp = 20.0
		_link(el, {"runes": ["seeking"]}, SPOT)
		await t.step(290)
		t.check(not Run.LINKS.any(func(w): return w.ended < 0), "%s: with nobody left it ends" % el)
		# he walks off
		_clean()
		await t.step(3)
		e = _doll(SPOT)
		await t.step(2)
		e.hp = 99999.0
		var w := _link(el, {"runes": ["seeking"]}, SPOT)
		for i in 200:
			if not e.has_meta("borne"): e.position += Vector2(.4, 1.2)
			_bare(e)
			await t.step(1)
		var n: int = w.s.count.values().max() if el == "lightning" else w.on.size() + int(w.s.back) if el == "wind" else w.had.values().max()
		t.check(n >= (2 if el != "earth" and el != "light" else 1), "%s: walking doesn't lose it (%d)" % [el, n])


func _s_sbars() -> void: await _sought(["fire", "water", "earth", "wind", "lightning", "steel"])
func _s_sbars2() -> void: await _sought(["plant", "frost", "sand", "steam", "light", "dark"])
func _sought(some: Array) -> void:
	Save.d.runes = {"can": true, "have": ["seeking"], "unread": [], "on": {}, "chests": []}
	for el in some: Save.d.runes.on["%s:chain" % el] = ["seeking"]
	await _barry(some)
	for el in some: t.check(Runes.says("seeking", el, "chain") != "", Runes.says("seeking", el, "chain"))


func _s_cost() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(2)
		var e := _doll(SPOT)
		await t.step(2)
		e.hp = 99999.0
		_link(el, {"runes": ["seeking"]}, SPOT)
		OrbFX.spent = 0
		var worst := 0
		for i in 100:
			var a := Time.get_ticks_usec()
			Chains.update(0.0)
			worst = maxi(worst, Time.get_ticks_usec() - a)
			await t.step(1)
		var ms := OrbFX.spent / 1000.0 / 100
		t.check(ms < 6, "%s: %.2f ms a frame drawn; its own, %.2f at worst" % [el, ms, worst / 1000.0])


# ---- filmed: two with a wall between, and then one

func _sfilm(el: String) -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 60
	var c := P.position
	var cam := _camera(c, 2.0)
	var n := 0
	for act in 2:
		_clean()
		P.position = c
		_point(Vector2(200, 0))
		if act == 0: _between()
		var spots: Array = PAIR if act == 0 else [Vector2(165, 0)]
		var row := spots.map(func(p): return _doll(p, "normal", "spiker"))
		await t.step(4)
		var secs: float = {"steel": 3.4, "plant": 6.6, "wind": 6.4, "steam": 4.2, "light": 4.6, "dark": 4.6, "sand": 4.8, "earth": 3.0 if act == 0 else 4.0, "frost": 4.2, "water": 4.6}.get(el, 3.2)
		for i in int(secs * 30):
			for sub in 2:
				var f := i * 2 + sub
				if f == 14:
					Run.cast_on_book("chain", 0)
					_link(el, {"runes": ["seeking"]}, spots[0])
				for w in Run.LINKS:
					if el == "wind" and w.s.pass < 3 and Chains.in_time(w): w.s.caught = true
					if el == "steel" and w.s.since >= 0 and w.t - w.s.since > .7 and w.s.pulled < 0: Chains.pull(w)
				if el == "steam" and f == 160: Combat.hit_enemy(row[0], 20, "steel", _plain(), {"form": "orb", "no_status": true})
				if el == "dark" and act == 0 and f == 190: Combat.hit_enemy(row[0], 50, "steel", _plain(), {"form": "orb", "no_status": true})
				if el == "light" and f > 130 and f < 180: P.position += Vector2(-.6, .8)
				for e in row: if is_instance_valid(e): e.hp = 99999.0
				if el == "sand" and f == 120: for e in row: e.aggro = true
				cam.global_position = c + (Vector2(200, -110) if el == "water" and act == 0 else Vector2(165, 0))
				cam.zoom = Vector2.ONE * (1.4 if el == "water" and act == 0 else 2.0)
				cam.reset_smoothing()
				Run.TX.clear()
				await t.step(1)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/schain-%s-%03d.jpg" % [LOOK, el, n], .92)
			n += 1
	t.check(true, "%s: filmed, %d frames" % [el, n])

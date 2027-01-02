extends "res://tests/lances.gd"
## Light and darkness (v0.177, Flames, Umbra, LateFX): node tools/godot/test.mjs late <part>
## wounds: what each spell takes; flames: how many, how they fire, heal and shine; shadow: when one rises, what it does, whom it goes for; hole: the dark orb;
## nail: the dark lance; tower: the light nova, walls and flames; great: masters; every: all the forms from the bar, and nothing breaks; solo-<element>-<form>: filmed; frames: how long one takes.
const LATE := ["wounds", "flames", "shadow", "hole", "nail", "tower", "great", "every", "pages", "dark", "frames"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _shoot(a.get_slice("-", 1), a.get_slice("-", 2))
			return
	var only := args.filter(func(a): return a in LATE)
	for part in LATE:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _clean() -> void:
	super()
	Flames.clear()
	Umbra.clear()
	Run.PR.clear()
	for e in Run.E: for k in ["nailed", "darkened", "shadowless"]: if e.has_meta(k): e.remove_meta(k)


func _near(a: float, b: float, by := 3.0) -> bool: return absf(a - b) <= by


func _wounds() -> void:
	await _open()
	# the lances, with nobody by the end, and with one there
	for q: Array in [["light", 528.0, [85, 85, 85]], ["light", 330.0, [85, 85, 125]], ["dark", 528.0, [85, 85, 85]]]:
		_clean()
		await t.step(3)
		var row := [90, 200, 330].map(func(x): return _doll(Vector2(x, 0)))
		await t.step(2)
		_lance(q[0], 100.0, q[1])
		await t.step(60)
		var got: Array = row.map(_lost)
		t.check(range(3).all(func(i): return _near(got[i], q[2][i])), "lance of %s to %d: %s, it should be %s" % [q[0], q[1], got, q[2]])
	for q: Array in [["light", [90, 90, 90, 0]], ["dark", [75, 75, 0, 0]]]:
		_clean()
		await t.step(3)
		var row := [Vector2(60, 0), Vector2(-100, 0), Vector2(0, 150), Vector2(0, 230)].map(func(p): return _doll(p))
		_point(Vector2(100, -40))
		await t.step(2)
		Novas.open(q[0], t.player().position, FAR, 100.0, _plain(), 1.0, q[0] == "light")
		await t.step(75)
		var got: Array = row.map(_lost)
		t.check(range(4).all(func(i): return _near(got[i], q[1][i])), "nova of %s: %s, it should be %s" % [q[0], got, q[1]])
	for q: Array in [["light", 70], ["dark", 75]]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(150, 0))
		await t.step(2)
		Spells._orb(q[0], 100.0, _plain(), t.player().x + 150, t.player().y)
		await t.step(90)
		t.check(_near(_lost(e), q[1]), "orb of %s: %d, it should be %d" % [q[0], _lost(e), q[1]])


func _flames() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var row := [90, 200, 330].map(func(x): return _doll(Vector2(x, 0)))
	await t.step(2)
	_lance("light", 100.0, 450.0)
	await t.step(50)
	t.check(Run.FLAMES.filter(func(f): return not f.big).size() == 3 and Run.FLAMES.filter(func(f): return f.big).size() == 1, "one at the feet of each, and the standard")
	for e in row: e.hp = 99999.0
	Flames.fire(100.0, _plain())
	await t.step(20)
	var sum := 0
	for e in row: sum += _lost(e)
	t.check(_near(sum, 90), "three flashes and the standard's: %d in all, it should be 90" % sum)
	t.check(Run.FLAMES.size() == 4, "a flash lights no more flames")
	t.check(Hearth.lights().size() >= 4, "they give light")
	# (healing: beside one, and no more beside several)
	_clean()
	for e in Run.E: e.hp = 0
	Flames.put(P.position + Vector2(20, 0), 0, {})
	Flames.put(P.position + Vector2(-20, 0), 0, {})
	P.hp = P.max * .5
	var regen := P.hp
	await t.step(60)
	var with := P.hp - regen
	Flames.clear()
	P.hp = P.max * .5
	await t.step(60)
	var without := P.hp - P.max * .5
	t.check(with - without > P.max * .006 and with - without < P.max * .02, "beside them you heal %.2f %% a second" % ((with - without) / P.max * 100))
	for i in 12: Flames.put(P.position + Vector2(40 * i, 100), 0, {})
	await t.step(2)
	t.check(Run.FLAMES.size() == 8, "eight at the most: %d" % Run.FLAMES.size())
	for f in Run.FLAMES: f.t = f.life - .01
	await t.step(3)
	t.check(Run.FLAMES.is_empty(), "and they go out")
	# an orb that hits nobody leaves one; one that hits sends its spark back
	Spells._orb("light", 100.0, _plain(), P.x + 300, P.y)
	await t.step(150)
	t.check(Run.FLAMES.size() == 1, "an orb that finds nobody leaves one where it goes out: %d" % Run.FLAMES.size())
	_clean()
	_doll(Vector2(150, 0))
	await t.step(2)
	P.hp = P.max * .5
	Spells._orb("light", 100.0, _plain(), P.x + 150, P.y)
	for i in 80:
		await t.step(1)
		if not Flames.sparks.is_empty(): break
	t.check(not Flames.sparks.is_empty(), "its spark comes back")
	var before := P.hp
	await t.step(45)
	t.check(P.hp > before + P.max * .008, "and heals you")


func _shadow() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(170, 0))
	var b := _doll(Vector2(300, 60))
	await t.step(3)
	for i in 2: Combat.hit_enemy(a, 100.0, "dark", _plain(), {"form": "orb"})
	t.check(Umbra.dark(a) == 2 and Run.SHADES.is_empty(), "two blows: darkened, not risen")
	Combat.hit_enemy(a, 100.0, "dark", _plain(), {"form": "orb"})
	t.check(Run.SHADES.size() == 1 and Umbra.dark(a) == 0, "at the third it rises")
	a.hp = 99999.0
	await t.step(6)
	t.check(a.has_meta("shadowless"), "and it has none at its feet")
	a.aggro = true
	await t.step(20)
	t.check(Umbra.bait(a, P) != P, "it turns toward it")
	t.check(_lost(b) == 0, "it leaves the others alone")
	await t.step(294 - 26)
	t.check(_near(_lost(a), 125, 14), "in five seconds it takes %d, it should be about 125" % _lost(a))
	await t.step(20)
	t.check(Run.SHADES.is_empty() and not a.has_meta("shadowless"), "and it lies down again")
	# beside a flame, twice as much
	for i in 3: Combat.hit_enemy(a, 100.0, "dark", _plain(), {"form": "orb"})
	a.hp = 99999.0
	for i in 5: Flames.put(a.position + Vector2.from_angle(i * TAU / 5) * 45, 0, {})
	await t.step(294)
	t.check(_near(_lost(a), 250, 28), "beside a flame, %d, it should be about 250" % _lost(a))
	# its owner falls: the next one
	_clean()
	a = _doll(Vector2(170, 0))
	b = _doll(Vector2(300, 60))
	await t.step(3)
	for i in 3: Combat.hit_enemy(a, 100.0, "dark", _plain(), {"form": "orb"})
	await t.step(30)
	a.hp = 0
	b.hp = 99999.0
	await t.step(200)
	t.check(_lost(b) > 25, "its owner dead, it goes for the next: %d" % _lost(b))


func _hole() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(170, 0))
	var b := _doll(Vector2(200, 58))
	var far := _doll(Vector2(170, -110))
	await t.step(3)
	var was := a.position.distance_to(b.position)
	Spells._orb("dark", 100.0, _plain(), P.x + 170, P.y)
	await t.step(100)
	t.check(_near(_lost(a), 75) and _near(_lost(b), 25) and _lost(far) == 0, "the one it hits, whoever is near and who isn't: %d, %d, %d" % [_lost(a), _lost(b), _lost(far)])
	t.check(a.position.distance_to(b.position) < was - 12, "dragged onto it: from %d to %d" % [was, a.position.distance_to(b.position)])
	t.check(Umbra.dark(a) == 1 and Umbra.dark(b) == 1 and Umbra.dark(far) == 0, "and both darkened")
	_clean()
	await t.step(3)
	a = _doll(Vector2(170, 0))
	await t.step(3)
	Spells._orb("dark", 100.0, _plain(), a.x, a.y)
	var held := false
	for i in 90:
		await t.step(1)
		held = held or a.has_meta("nailed")
	t.check(held and not a.has_meta("nailed"), "alone, it is nailed for a moment")


func _nail() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(200, 0))
	await t.step(2)
	_lance("dark", 100.0)
	for i in 40:
		await t.step(1)
		if a.has_meta("nailed"): break
	t.check(a.has_meta("nailed"), "its shadow is nailed")
	var from := a.position
	var n := 0
	while a.has_meta("nailed") and n < 200:
		a.move(1.0 / 60, Vector2(140, -90), t.main.world.zone)
		await t.step(1)
		n += 1
	t.check(n > 70 and n < 105, "for a second and a half: %d frames" % n)
	t.check(a.position.distance_to(from) < 75, "it gets no farther than its shadow lets it: %d" % a.position.distance_to(from))
	from = a.position
	for i in 40:
		a.move(1.0 / 60, Vector2(140, -90), t.main.world.zone)
		await t.step(1)
	t.check(a.position.distance_to(from) > 75, "and then it can go")
	P.hp = P.max


func _tower() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	# a flame it touches turns as well: twenty more for whoever is by it
	var a := _doll(Vector2(120, 60))
	await t.step(2)
	Flames.put(P.position + Vector2(120, 10), 0, {})
	_point(Vector2(100, -80))
	await t.step(1)
	Novas.open("light", P.position, FAR, 100.0, _plain(), 1.0, true)
	await t.step(125)
	t.check(_near(_lost(a), 110), "two passes and the small one: %d, it should be 110" % _lost(a))
	t.check(Run.FLAMES.size() == 2, "and a flame at its feet: %d" % Run.FLAMES.size())
	# nobody near: one at yours
	a.hp = 0
	_clean()
	await t.step(3)
	Novas.open("light", P.position, FAR, 100.0, _plain(), 1.0, true)
	await t.step(75)
	t.check(Run.FLAMES.size() == 1 and Run.FLAMES[0].p.distance_to(P.position) < 40, "with nobody near, one at your feet")
	# behind a wall there is shade
	await _find(5, true)
	var z: Zone = t.main.world.zone
	var d := 60.0
	while d < 700 and not z.blocks_magic(P.position + Vector2(d, 0), 4, 0): d += 12
	t.check(d < 700 and Novas.lit(P.position, Vector2.RIGHT, d + 200, -1) < d + 24, "a wall cuts the beam at %d" % d)


func _great() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var boss := _doll(Vector2(170, 0), "boss")
	await t.step(3)
	var at := boss.position
	Spells._orb("dark", 100.0, _plain(), P.x + 170, P.y)
	await t.step(100)
	t.check(_near(_lost(boss), 100), "a master takes both: %d, it should be 100" % _lost(boss))
	boss.aggro = true
	for i in 2: Combat.hit_enemy(boss, 100.0, "dark", _plain(), {"form": "orb"})
	t.check(Run.SHADES.size() == 1, "its shadow rises at the third too")
	t.check(Umbra.bait(boss, P) == P, "and doesn't fool it")
	boss.hp = 99999.0
	await t.step(290)
	t.check(_near(_lost(boss), 125, 14), "and hurts it as much: %d" % _lost(boss))
	t.check(boss.position.distance_to(at) < 40 or boss.sp > 0, "still there")


func _every() -> void:
	await _open()
	var P: Player = t.player()
	for id in Magic.ALL_IDS: Save.d.xp[id] = 999999
	Save.d.seen = Array(Magic.ALL_IDS).duplicate()
	Rules.invalidate()
	for el in MagicData.LATE:
		for form in MagicData.FORM_IDS:
			_clean()
			_doll(Vector2(120, 0))
			_doll(Vector2(150, 50))
			await t.step(2)
			Save.d.slots[0] = {"el": el, "form": form}
			P.mana = P.mana_max if "mana_max" in P else 999.0
			Run.cds[0] = 0.0
			_point(Vector2.RIGHT)
			var hurt := Run.E.map(func(e): return e.hp)
			Spells.cast_slot(0, P.x + 150, P.y)
			await t.step(190 if form == "trap" else 80)
			var some: bool = range(Run.E.size()).any(func(i): return i < hurt.size() and Run.E[i].hp < hurt[i])
			if form in LateData.FORMS and not form in ["channel", "shield", "chain", "orbit", "wave", "beam", "barrier", "aura", "ring", "armour"]: t.check(some, "%s %s, from the bar" % [el, form])
			elif not form in ["channel", "shield", "chain", "orbit", "wave", "beam", "barrier", "aura", "ring", "armour"]: t.check(not some, "%s %s: not yet" % [el, form])
			t.check(Spellbook.title(el, form) != "", "it has a name: %s" % Spellbook.title(el, form))
	t.check(Icons.texture("light") != null and Icons.texture("dark") != null, "their signs")


## The book and the bar with them in your hands.
func _pages() -> void:
	await _open()
	for id in Magic.ALL_IDS: Save.d.xp[id] = 999999
	Rules.invalidate()
	for i in 4: Save.d.slots[i] = {"el": ["light", "dark", "light", "dark"][i], "form": ["orb", "orb", "lance", "nova"][i], "inf": null, "carry": []}
	for s in Save.d.slots: Spellbook.make(s.el, s.form)
	var b: Book = t.main.book
	for q in ["info", "make", "el", "fo"]:
		b.open_section("spells", q)
		await t.step(20)
		if q == "info": await t.shot("late-book.png")
	for q in ["journal", "self", "spells"]:
		b.open_section(q)
		await t.step(12)
	b.close()
	await t.step(40)
	await t.shot("late-bar.png")
	t.check(not b.visible, "the book opens and shuts")


## By night, and what they light.
func _dark() -> void:
	await _open()
	Save.d.sky = Daytime._sky() + fposmod(DaytimeData.NIGHT + 300 - Daytime.hour(), DaytimeData.DAY)
	var c: Vector2 = t.player().position
	var cam := _camera(c, 1.7)
	var row := range(4).map(func(i): return _doll(Vector2(110 + 90 * i, 40 * (i % 2) - 20), "normal", ["pebble", "spiker", "brute", "pebble"][i]))
	await t.step(20)
	cam.global_position = c + Vector2(200, 0)
	cam.reset_smoothing()
	for i in 3: Combat.hit_enemy(row[2], 5.0, "dark", _plain(), {"form": "orb"})
	Combat.hit_enemy(row[1], 5.0, "dark", _plain(), {"form": "orb"})
	await t.step(50)
	await t.shot("late-night-dark.png")
	_lance("light", 5.0, 300.0)
	await t.step(50)
	await t.shot("late-night.png")
	t.check(Daytime.night() and Sight.lights().size() >= 4, "they shine at night")


func _frames() -> void:
	await _open()
	var P: Player = t.player()
	for q in 2:
		_clean()
		for i in 10: _doll(Vector2.from_angle(i * TAU / 10) * (90 + 8 * i))
		for i in 8: Flames.put(P.position + Vector2.from_angle(i) * 120, 0, {})
		if q == 1:
			for e in Run.E: for i in 3: Combat.hit_enemy(e, 5.0, "dark", _plain(), {"form": "orb"})
			Novas.open("light", P.position, FAR, 5.0, _plain(), 1.0, true)
			Novas.open("dark", P.position, FAR, 5.0, _plain(), 1.0, false)
		await t.step(12)
		var a := Time.get_ticks_usec()
		await t.step(50)
		print("   %s: %.1f ms a frame" % [["ten and eight flames", "all of it at once"][q], (Time.get_ticks_usec() - a) / 50000.0])


## One spell, filmed: with four of them, and then with one.
func _shoot(el: String, form: String) -> void:
	await _open()
	if form == "shade":
		await _risen_one(el == "light")
		return
	var P: Player = t.player()
	var c: Vector2 = P.position
	var cam := _camera(c, 1.9 if form == "nova" else 2.0 if form == "lance" else 2.4)
	var off: Vector2 = {"nova": Vector2.ZERO, "lance": Vector2(265, 0), "orb": Vector2(150, 10)}[form]
	for take in 2:
		var at: Array = {"nova": [["pebble", Vector2(82, -30)], ["spiker", Vector2(-68, 58)], ["pebble", Vector2(-50, -84)], ["brute", Vector2(40, 94)]],
			"lance": [["pebble", Vector2(120, 4)], ["spiker", Vector2(225, -6)], ["brute", Vector2(345, 5)], ["pebble", Vector2(440, 40)]],
			"orb": [["spiker", Vector2(190, 0)], ["pebble", Vector2(216, 58)], ["pebble", Vector2(222, -56)]]}[form]
		var foes := []
		for q in at.slice(0, 9 if take == 0 else 1): foes.append(_doll(q[1], "normal", q[0]))
		await t.step(6)
		_point(Vector2.RIGHT)
		if el == "light" and form == "nova" and take == 0: Flames.put(c + Vector2(110, 40), 0, {})
		await t.step(2)
		var n: int = 60
		if form == "lance": n = 110 if el == "light" else 75
		elif form == "orb": n = 75
		for i in n:
			if i == 2:
				match form:
					"nova": Novas.open(el, c, FAR, 5.0, _plain(), 1.0, el == "light")
					"lance": _lance(el, 5.0, 400.0)
					"orb": Spells._orb(el, 5.0, _plain(), P.x + 190, P.y)
			# (what it leaves behind: the flames fire, the shadow rises)
			if el == "light" and i in [62, 88] and form == "lance": Flames.fire(5.0, _plain())
			if el == "dark" and i > 24 and form == "lance":
				for e in foes: if is_instance_valid(e) and e.has_meta("nailed"): e.kx = 150 * sin(i * .22 + e.x); e.ky = -130.0
			P.position = c
			cam.global_position = c + off
			cam.reset_smoothing()
			for e in foes: if is_instance_valid(e): e.hp = 99999.0
			P.hp = P.max
			Run.TX.clear()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/late-%s-%s%d-%03d.jpg" % [LOOK, el, form, take, i], .92)
		_clean()
		await t.step(4)
	t.check(true, "%s %s: filmed" % [el, form])




## A shadow that has risen, from close, and going for the next once its own has fallen (solo-light-shade: beside a flame).
func _risen_one(flame: bool) -> void:
	var c: Vector2 = t.player().position
	var cam := _camera(c, 2.4)
	var foes := [_doll(Vector2(130, 0), "normal", "brute"), _doll(Vector2(260, 40), "normal", "spiker")]
	await t.step(6)
	if flame: Flames.put(foes[0].position + Vector2(30, 46), 0, {})
	for i in 160:
		if i in [4, 16, 28]: Combat.hit_enemy(foes[0], 5.0, "dark", _plain(), {"form": "orb"})
		if i == 90: foes[0].hp = 0
		t.player().position = c
		cam.global_position = c + Vector2(160, 10)
		cam.reset_smoothing()
		for e in foes: if is_instance_valid(e) and (i < 90 or e != foes[0]): e.hp = 99999.0
		Run.TX.clear()
		await t.step(2)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/late-%s-shade0-%03d.jpg" % [LOOK, "light" if flame else "dark", i], .92)

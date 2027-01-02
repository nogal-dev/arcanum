extends "res://tests/barriers.gd"
## The twelve auras (v0.215, Auras, AuraFX, AuraSoil): node tools/godot/test.mjs auras <part>
## One element each (ufire...); ubar: from the bar, running and letting go; urunes, umiles; ubook, upages; uframes: how long a frame takes; solo-<element>: that one alone, from close, for a video.
const AB := 50.0      # (so that a normal hit takes 100)
const UPARTS := ["ufire", "uwater", "uearth", "uwind", "ulightning", "usteel", "uplant", "ufrost", "usand", "usteam", "ulight", "udark", "ubar", "urunes", "urunes2", "urunes3", "urunes4", "umiles", "ubook", "upages", "uframes", "uframes2"]
var hand := {}


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _ufilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in UPARTS)
	for part in UPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	for k in Save.d.picks.keys(): if k.begins_with("aura"): Save.d.picks.erase(k)
	if not Save.d.seen.has("aura"): Save.d.seen.append("aura")
	Save.d.xp.aura = Rules.xp_for_level("aura", 2)
	Rules.invalidate()


func _clean() -> void:
	super()
	Auras.wipe()
	Run.AURAS.clear()
	Spells.step_cd = 0.0
	hand = {}
	for e in Run.E: for k in ["ablaze", "wading", "downed", "whirled", "dried", "poison", "hurled"]: if e.has_meta(k): e.remove_meta(k)


## Holding it for n frames; `f` before each.
func _sustain(el: String, n: int, f = null, move := Vector2.ZERO, aim := Vector2(300, 0), mods := {}) -> Dictionary:
	var P: Player = t.player()
	for i in n:
		if f != null: f.call(i)
		P.hp = P.max if el != "dark" else P.hp
		P.mana = P.max_mana
		t.main.world.test_input = {"move": move, "slots": [false, false, false, false], "aim": P.position + aim, "run": false, "dash": false}
		Auras.hold(hand, el, AB, mods if not mods.is_empty() else _plain(), P.position + aim, 1 / 60.0)
		await t.step(1)
	return hand.aura


func _ufire() -> void:
	await _open()
	var P: Player = t.player()
	var a := _doll(Vector2(60, 0))
	var b := _doll(Vector2(0, 175))
	var w := await _sustain("fire", 200, _pin([a, b]))
	t.check(_near(w.R, 192, 3), "still, it has grown to four squares (%.1f)" % (w.R / 48))
	var x := _lost(a)
	var y := _lost(b)
	await _sustain("fire", 120, _pin([a, b]))
	t.check(_near((_lost(a) - x) / 2, 60, 9) and _near((_lost(b) - y) / 2, 120, 14), "inside, half: %d and %d a second" % [(_lost(a) - x) / 2, (_lost(b) - y) / 2])
	await _sustain("fire", 62, null, Vector2(1, 0))
	t.check(_near(w.R, 96, 6), "a second walking and it is down to two (%.1f)" % (w.R / 48))
	await _go(140)
	t.check(Run.AURAS.is_empty(), "let go, it is gone")


func _uwater() -> void:
	await _open()
	var a := _doll(Vector2(110, 0))
	var b := _doll(Vector2(110, 52))
	var c := _doll(Vector2(-110, 0))
	var w := await _sustain("water", 20, _pin([a, b, c]))
	var n := [0]
	var seen := {}
	await _sustain("water", 300, func(i):
		_pin([a, b, c]).call(i)
		var l: Dictionary = w.s.fish.leap
		if not l.is_empty() and l.hit and not l.has("told"):
			l.told = 1
			n[0] += 1
			seen[l.on] = 1)
	t.check(n[0] >= 4 and n[0] <= 6, "a bite a second (%d in five)" % n[0])
	t.check(_lost(c) == 0 and seen.size() == 1, "it goes for the one you aim at")
	t.check(_near(_lost(a), 90 * n[0], 92) and _near(_lost(b), 30 * n[0], 32), "90 and a splash of 30: %d, %d" % [_lost(a), _lost(b)])
	t.check(_near(Combat.speed_factor(a, true), .6, .02), "slowed (%.2f)" % Combat.speed_factor(a, true))
	_clean()
	await t.step(2)
	var f := _doll(Vector2(110, 0), "normal", SpireData.FLYERS[0])
	t.check(Spire.flyer(f), "one that flies")
	var down := [false]
	await _sustain("water", 110, func(i):
		f.position = t.player().position + Vector2(110, 0)
		down[0] = down[0] or not Spire.flyer(f))
	t.check(down[0], "the fish brings it down")
	await _sustain("water", 10, null)
	t.check(not Beams.puddles().is_empty(), "and the lake is a puddle for lightning's beam")


func _uearth() -> void:
	await _open()
	var P: Player = t.player()
	var a := _doll(Vector2(100, 0))
	a.cd = 5.0
	var w := await _sustain("earth", 210, _pin([a]))
	t.check(w.s.stones.size() == 17, "seventeen pieces up")
	t.check(_near(_lost(a), 25 * 3.5, 14), "25 a second (%d)" % _lost(a))
	# what they throw at you
	var stop := 0
	for i in 12:
		var d := Vector2.from_angle(i * TAU / 12)
		var p := _bolt(P.position + d * 260, null, 300)
		await _sustain("earth", 40, _pin([a]))
		Run.PR.clear()
	stop = w.s.stones.filter(func(q): return q.broke >= 0).size()
	t.check(stop >= 2, "the pieces stop some of it (%d of 12)" % stop)
	var had := _lost(a)
	var up: int = w.s.stones.filter(func(q): return q.broke < 0).size()
	t.check(up == 17 - stop, "and each one that did is gone (%d left)" % up)
	await _go(20, _pin([a]))
	t.check(_near(_lost(a) - had, lerpf(40, 180, up / 17.0), 12), "they all fall at once: %d" % (_lost(a) - had))
	_clean()
	a = _doll(Vector2(100, 0))
	await _sustain("earth", 30, _pin([a]))
	had = _lost(a)
	await _go(20, _pin([a]))
	t.check(_lost(a) - had < 60, "at once, hardly anything (%d)" % (_lost(a) - had))


func _uwind() -> void:
	await _open()
	var P: Player = t.player()
	var a := _doll(Vector2(90, 0))
	var b := _doll(Vector2(-150, 0))
	var boss := _doll(Vector2(0, 120), "boss")
	var w := await _sustain("wind", 60)
	var t0 := [0.0, 0.0, (a.position - P.position).angle(), (b.position - P.position).angle()]
	var at := boss.position
	await _sustain("wind", 60, func(_i):
		var x := (a.position - P.position).angle()
		var y := (b.position - P.position).angle()
		t0[0] += angle_difference(t0[2], x)
		t0[1] += angle_difference(t0[3], y)
		t0[2] = x
		t0[3] = y)
	t.check(t0[0] > t0[1] and t0[1] > .8, "the nearer, the faster round: %.1f and %.1f" % [t0[0], t0[1]])
	t.check(boss.position.distance_to(at) < 3, "a master isn't moved")
	print("    b: %s %s from %s, pins %s; boss %s" % [b.position - P.position, b.get_meta("whirled", null), t0, w.s.pins.size(), boss.position - P.position])
	t.check(_near(_lost(a), 150, 25), "75 a second (%d in two)" % _lost(a))
	var from := a.position
	await _go(50)
	t.check(from.distance_to(a.position) > 90 and a.position.distance_to(P.position) > 150, "let go, it is thrown (%.1f squares)" % (from.distance_to(a.position) / 48))
	# against a rock
	_clean()
	await t.step(2)
	_block(P.position + Vector2(0, 110), Vector2(30, 34))
	await t.step(3)
	a = _doll(Vector2(110, 0))
	w = await _sustain("wind", 150)
	print("    a: %s pins %s, block %s" % [a.position - P.position, w.s.pins, t.main.world.zone.blocks_magic(P.position + Vector2(0, 110), 5, 0)])
	t.check(w.s.pins.has(a), "pressed against the rock")
	var h := _lost(a)
	await _sustain("wind", 60)
	t.check(_near(_lost(a) - h, 75, 15), "and only the wind goes on (%d)" % (_lost(a) - h))


func _ulightning() -> void:
	await _open()
	var P: Player = t.player()
	var a := _doll(Vector2(100, 0))
	var b := _doll(Vector2(-100, 0))
	await _sustain("lightning", 120, func(i):
		a.position = P.position + Vector2(100, sin(i * .05) * 48)
		b.position = P.position + Vector2(-100, 0))
	t.check(_near(_lost(b), 40, 12), "still, 20 a second (%d in two)" % _lost(b))
	t.check(_lost(a) > _lost(b) + 80, "moving, each square costs it (%d)" % _lost(a))
	var h := _lost(a)
	await _sustain("lightning", 180, func(i): a.position = P.position + Vector2.from_angle(i * .09) * 120)
	t.check((_lost(a) - h) / 3 < 180, "so much a second at most: 130, and a little more on whoever is shocked (%d)" % ((_lost(a) - h) / 3))


func _usteel() -> void:
	await _open()
	var a := _doll(Vector2(90, 0))
	await _sustain("steel", 130, _pin([a]))
	var h := _lost(a)
	await _sustain("steel", 120, _pin([a]))
	t.check(_near((_lost(a) - h) / 2, 120, 14), "all on one: %d a second" % ((_lost(a) - h) / 2))
	var L := [a, _doll(Vector2(-90, 0)), _doll(Vector2(0, 90)), _doll(Vector2(0, -112))]
	var had: Array = L.map(func(e): return _lost(e))
	await _sustain("steel", 120, _pin(L))
	var got := range(4).map(func(i): return (_lost(L[i]) - had[i]) / 2)
	t.check(_near(got[0], 45, 9) and _near(got[1], 45, 9) and _near(got[2], 45, 9) and got[3] == 0, "three at most, 45 each (%s)" % str(got.map(func(x): return roundi(x))))


func _uplant() -> void:
	await _open()
	var a := _doll(Vector2(80, 0))
	await _sustain("plant", 250, _pin([a]))
	t.check(Poison.doses(a) in [3, 4, 5], "a dose a second (%d)" % Poison.doses(a))
	await _sustain("plant", 180, _pin([a]))
	t.check(Poison.doses(a) == 6, "six at most")
	var h := _lost(a)
	await _sustain("plant", 60, _pin([a]))
	t.check(_near(_lost(a) - h, 90, 12), "90 a second with all six (%d)" % (_lost(a) - h))
	t.check(Run.AURAS[0].s.caps.size() > 14, "a ring of caps (%d)" % Run.AURAS[0].s.caps.size())
	h = _lost(a)
	await _go(420, _pin([a]))
	t.check(_near(_lost(a) - h, 315, 95) and Poison.doses(a) == 0, "outside, some 315 more (%d)" % (_lost(a) - h))


func _ufrost() -> void:
	await _open()
	var P: Player = t.player()
	var a := _doll(Vector2(140, -50))
	var w := await _sustain("frost", 70, _pin([a]))
	t.check(w.s.figures.size() == 3 and w.s.figures.all(func(f): return f.up >= 1), "three figures")
	t.check(Auras.bait(a, P) != P, "it goes for the nearest of them")
	var m := _doll(Vector2(140, -60), "boss")
	t.check(Auras.bait(m, P) == P, "a master, for you")
	m.queue_free()
	Run.E.erase(m)
	var h := _lost(a)
	Auras.fooled(a, Auras.bait(a, P), .2)
	await _sustain("frost", 20, _pin([a]))
	t.check(w.s.figures.filter(func(f): return f.gone >= 0).size() == 1 and _near(_lost(a) - h, 80 + 15, 16), "struck, it bursts in its face: %d" % (_lost(a) - h))
	# a shot
	var f: Dictionary = w.s.figures.filter(func(q): return q.up >= 1)[0]
	var p := _bolt(P.position + (f.p - P.position).normalized() * 260, null, 360)
	await _sustain("frost", 40, _pin([a]))
	t.check(f.gone >= 0 and p.life <= 0, "and it stops a shot")
	await _sustain("frost", 230, _pin([a]))
	t.check(w.s.figures.all(func(q): return q.up >= 1), "three seconds later, all three again")
	# a wall for whoever is thrown against it
	h = _lost(a)
	f = w.s.figures[0]
	a.position = f.p + Vector2(70, 0)
	a.kx = -900
	Crash.fling(a, .07)
	await _sustain("frost", 14)
	t.check(f.gone >= 0, "whoever is thrown against one breaks it (%d)" % (_lost(a) - h))


func _usand() -> void:
	await _open()
	var P: Player = t.player()
	var stone := _doll(Vector2(80, 0))
	t.check(Auras.parched(stone), "stone has no water in it")
	var L := [stone]
	for i in 5: L.append(_doll(Vector2.from_angle(1 + i) * 100, "normal", "wisp"))
	t.check(not Auras.parched(L[1]), "a wisp has")
	await _sustain("sand", 60, _pin(L))
	var m := P.mana
	var got := [0.0]
	await _sustain("sand", 120, func(i):
		_pin(L).call(i)
		P.mana = 20
		got[0] = m)
	t.check(_near(_lost(stone), 150, 20), "50 a second (%d in three)" % _lost(stone))
	t.check(Run.AURAS[0].s.wet == 5, "five with water")
	P.mana = 20
	var was := P.mana
	Auras._sand(Run.AURAS[0], AuraData.KINDS.sand, .5)
	t.check(_near(P.mana - was, 15, .2), "30 of mana a second from five (%.1f)" % ((P.mana - was) * 2))
	t.check(Auras.dry(stone) == .5, "your fire lasts twice as long on them")


func _usteam() -> void:
	await _open()
	var a := _doll(Vector2(50, 0))
	await _sustain("steam", 120, _pin([a]))
	t.check(_near(_lost(a), 70, 12), "35 a second (%d in two)" % _lost(a))
	t.check(Auras.rhythm == 0, "nothing while you hold it")
	await _go(2)
	t.check(_near(Auras.rhythm, 4, .15), "twice as long afterwards (%.1f s)" % Auras.rhythm)
	Run.cds[1] = 5.0
	await _go(60)
	t.check(_near(Run.cds[1], 3, .1), "and the rest comes back twice as fast (%.1f)" % Run.cds[1])
	await _sustain("steam", 260, _pin([a]))
	await _go(2)
	t.check(_near(Auras.rhythm, 6, .1), "six at most")


func _ulight() -> void:
	await _open()
	var P: Player = t.player()
	var a := _doll(Vector2(100, 0))
	var b := _doll(Vector2(230, 0))
	await _sustain("light", 16, _pin([a, b]))
	t.check(_near(_lost(a), 50, 6) and _lost(b) == 0, "the first beat, 50 (%d)" % _lost(a))
	Run.FLAMES.clear()
	Flames.put(P.position + Vector2(165, 0), 0, {})
	var h := _lost(a)
	await _sustain("light", 60, _pin([a, b]))
	t.check(_near(_lost(a) - h, 80, 9) and _near(_lost(b), 25, 5), "with a flame, 80, and 25 out of yours (%d, %d)" % [_lost(a) - h, _lost(b)])
	await _sustain("light", 66, _pin([a, b]))
	t.check(Run.FLAMES.size() >= 2, "and it leaves new ones (%d)" % Run.FLAMES.size())
	h = _lost(a)
	Run.FLAMES.clear()
	for i in 5: Flames.put(a.position + Vector2(0, i * 6 - 12), 0, {})
	await _sustain("light", 60, _pin([a, b]))
	t.check(_near(_lost(a) - h, 200, 16), "five rounds, 200 (%d)" % (_lost(a) - h))


func _udark() -> void:
	await _open()
	var P: Player = t.player()
	P.hp = P.max * .5
	var a := _doll(Vector2(80, 0))
	a.def = a.def.duplicate()
	a.def.xp = 5
	await _sustain("dark", 200, _pin([a]))
	t.check(_near(_lost(a), 240, 90), "80 a second (%d in 3.3)" % _lost(a))
	t.check(P.hp > P.max * .54, "and it heals you (%.2f)" % (P.hp / P.max))
	a.position = P.position + Vector2(700, 0)
	P.hp = P.max * .5
	await _sustain("dark", 120)
	t.check(P.hp < P.max * .47, "with nobody, it bites you (%.2f)" % (P.hp / P.max))
	P.hp = P.max * .21
	await _sustain("dark", 30)
	t.check(Auras.refuses(hand) and P.hp > 0, "and shuts below a fifth")


## As you play: with its key.
func _ubar() -> void:
	await _open()
	_learned(6)
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(2)
		P.hp = P.max
		P.mana = P.max_mana
		var a := _doll(Vector2(85, 10))
		a.def = a.def.duplicate()
		a.def.xp = 5
		Save.d.slots[0] = {"el": el, "form": "aura", "inf": null, "carry": []}
		Run.cds[0] = 0.0
		for i in 130:
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [true, false, false, false], "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
			P.mana = maxf(P.mana, 50)
			await t.step(1)
		t.check(Auras.on() and _lost(a) > 0, "%s: lit, and it hurts (%d)" % [el, _lost(a)])
		t.main.world.test_input = {"move": Vector2(1, 0), "slots": [true, false, false, false], "aim": P.position + Vector2(300, 0), "run": true, "dash": false}
		await t.step(6)
		t.check(not Auras.on(), "%s: running puts it out" % el)
		await _go(170)
		t.check(Run.AURAS.is_empty(), "%s: and nothing is left" % el)


func _runed(r: String) -> Dictionary:
	var m := _plain().duplicate()
	m.runes = [r]
	if r == "inversion": m.flip = .5
	return m


func _urunes() -> void: await _all_runes(0)
func _urunes2() -> void: await _all_runes(3)
func _urunes3() -> void: await _all_runes(6)
func _urunes4() -> void: await _all_runes(9)
func _all_runes(from: int) -> void:
	await _open()
	var P: Player = t.player()
	for el in (MagicData.ELS + MagicData.LATE).slice(from, from + 3):
		for r in RuneData.ORDER:
			_clean()
			await t.step(2)
			P.hp = P.max
			var a := _doll(Vector2(150 if r != "inversion" else 90, 0))
			a.def = a.def.duplicate()
			a.def.xp = 5
			var m := _runed(r)
			if r == "distance": hand.at = P.position + Vector2(220, 0)
			var at := P.position
			var home := a.position
			var w := await _sustain(el, 130, func(_i): if el != "wind": a.position = home, Vector2.ZERO, home - P.position, m)
			match r:
				"seeking": t.check(w.o.distance_to(a.position) < 30 or el == "wind", "%s, seeking: it has gone after it (%.1f)" % [el, w.o.distance_to(a.position) / 48])
				"distance": t.check(w.o.distance_to(at + Vector2(220, 0)) < 2, "%s, distance: planted" % el)
				"gemini": t.check(Run.AURAS.size() == 2 and absf(Run.AURAS[1].o.distance_to(P.position) - 144) < 3, "%s, gemini: two, three squares apart" % el)
				"step": t.check(at.distance_to(P.position) > 40, "%s, step: beside it" % el)
				"trail": t.check(not HeldRunes.left.is_empty(), "%s, trail: a patch" % el)
				"inversion": t.check(_lost(a) > 0, "%s, inversion: %d" % [el, _lost(a)])
			if r == "resonance":
				await _go(70, func(_i): a.position = home)
				var h := _lost(a)
				await _go(110, func(_i): a.position = home)
				t.check(Run.AURAS.any(func(q): return q.has("echo")) or _lost(a) > h, "%s, resonance: it sounds again (%d)" % [el, _lost(a) - h])
			await _go(20)


func _umiles() -> void:
	await _open()
	_learned(31)
	var P: Player = t.player()
	for side in 2:
		for m in Magic.def("aura").miles: Save.d.picks["aura:m%d" % m[0]] = side
		Rules.invalidate()
		for m in Magic.def("aura").miles:
			Save.d.xp.aura = Rules.xp_for_level("aura", m[0])
			Rules.invalidate()
			t.check(Auras.M(m[1 + side * 2]) and not Auras.M(m[3 - side * 2]), "%s" % m[1 + side * 2])
		_clean()
		await t.step(2)
		var a := _doll(Vector2(80, 0))
		var w := await _sustain("frost", 60, _pin([a]))
		t.check(_near(w.R, 180, 2), "how wide (%.1f)" % (w.R / 48))
		var h := _lost(a)
		await _sustain("frost", 60, _pin([a]))
		print("    a second of it: %d" % (_lost(a) - h))
		await _go(50, _pin([a]))


func _ubook() -> void:
	await _open()
	_learned(6)
	for el in MagicData.ELS + MagicData.LATE:
		var v := VBoxContainer.new()
		t.main.add_child(v)
		BookPages._does(v, el, "aura")
		t.check(v.get_child_count() > 3 and Spellbook.first(el, "aura") != "", "%s: its page, and its name (%s)" % [el, Spellbook.first(el, "aura")])
		for r in RuneData.ORDER: t.check(Runes.says(r, el, "aura") != "", "%s %s" % [el, r]) if el == "fire" else null
		v.queue_free()


func _upages() -> void:
	await _open()
	_learned(6)
	Save.d.slots[0] = {"el": "earth", "form": "aura", "inf": null, "carry": []}
	t.main.book.gsel = "aura"
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("aura-form.png")
	t.main.book.open_section("spells", "make")
	await t.step(25)
	await t.shot("aura-spell.png")
	t.check(true, "seen")


func _uframes() -> void: await _utimes(["fire", "water", "earth", "wind", "lightning", "steel"])
func _uframes2() -> void: await _utimes(["plant", "frost", "sand", "steam", "light", "dark"])
func _utimes(els: Array) -> void:
	await _open()
	for el in els:
		_clean()
		var L := []
		for i in 5: L.append(_doll(Vector2.from_angle(i * 1.25) * 100, "normal", "wisp"))
		await t.step(4)
		var worst := [0.0, 0.0, 0]
		await _sustain(el, 200, func(i):
			if el != "wind": _pin(L).call(i)
			worst[0] += OrbFX.spent / 1000.0
			worst[1] = maxf(worst[1], OrbFX.spent / 1000.0)
			worst[2] += 1
			OrbFX.spent = 0)
		print("    %s: %.1f ms on average, %.1f at most" % [el, worst[0] / worst[2], worst[1]])
	t.check(true, "timed")


## Each as the Cartographer showed it: five round you, and what it does.
func _ufilm(el: String) -> void:
	await _open()
	_clean()
	var P: Player = t.player()
	var c: Vector2 = P.position
	var cam := _camera(c, 1.6)
	var foes := []
	for q in [["brute", 2.78, 2.0], ["archer", -.27, 2.4], ["wisp", 1.98, 2.5], ["pebble", .82, 2.2], ["wisp", -1.9, 2.3]]: foes.append(_doll(Vector2.from_angle(q[1]) * q[2] * 48, "normal", q[0]))
	if el == "fire": for i in 5: foes[i].position = c + Vector2.from_angle(i * 1.25) * (165 if i % 2 else 130)
	if el == "wind":
		foes[0].position = c + Vector2(-90, 0)
		_block(c + Vector2(20, 128), Vector2(28, 24))
	if el == "light": for q in [Vector2(100, -60), Vector2(118, 20), Vector2(-100, 90)]: Flames.put(c + q, 0, {})
	var home: Array = foes.map(func(e): return e.position - c)
	for e in foes:
		e.def = e.def.duplicate()
		e.def.xp = 5
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	var off: float = {"plant": 4.6, "frost": 5.0, "dark": 5.4, "sand": 5.0, "fire": 5.4}.get(el, 4.0)
	for i in int((off + 2.4) * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0 - .3
			if s < off: P.hp = P.max * .6 if el == "dark" and s < .1 else P.hp if el == "dark" else P.max
			P.mana = P.max_mana
			var go := Vector2.ZERO
			if el in ["fire", "sand", "plant", "frost"] and s > 3.3 and s < 4.7: go = Vector2(1, 0)
			var aim = Vector2(200, -60) if el != "water" else home[int(maxf(0, s)) % 5]
			t.main.world.test_input = {"move": go, "slots": [false, false, false, false], "aim": P.position + aim, "run": false, "dash": false}
			if s >= 0 and s < off: Auras.hold(hand, el, AB, _plain(), P.position + aim, 1 / 60.0)
			if el == "earth" and i in [70, 84] and sub == 0: _bolt(c + Vector2(330, 60 if i == 70 else -110), null, 380.0)
			if el == "frost" and sub == 0 and i == 66: _bolt(c + Vector2(330, -230), null, 380.0)
			if el == "frost" and sub == 0 and i == 50: Auras.fooled(foes[1], Auras.bait(foes[1], P), .2)
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				e.hp = 99999.0
				if el == "lightning" and k in [1, 3] and s > 1: e.position = c + home[k].rotated((s - 1) * (.5 if k == 1 else -.7))
				elif el == "dark" and s > 3.0: e.position = c + home[k] * (1 + minf(1.2, s - 3.0))
				elif el != "wind": e.position = c + home[k]
			cam.global_position = c
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		# (the world waits meanwhile: otherwise it would see nobody holding it)
		t.get_tree().paused = true
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://../test/look/aura-%s-%03d.jpg" % [el, i], .9)
		t.get_tree().paused = false

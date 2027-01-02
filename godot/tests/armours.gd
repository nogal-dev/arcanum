extends "res://tests/rings.gd"
## The twelve armours (v0.224, Armours, ArmourFX): node tools/godot/test.mjs armours <part>
## acount, apress, abreak, amate; then one element each; arunes*, amiles; abook, apages; aframes; alook: all twelve on you;
## solo-<element>: that one alone, from close, for a video.
const AB := 100.0
const APARTS := ["acount", "apress", "abreak", "amate", "afire", "awater", "aearth", "awind", "alightning", "asteel", "aplant", "afrost", "asand", "asteam", "alight", "adark", "arunes", "arunes2", "amiles", "abook", "apages", "aframes"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _afilm(a.get_slice("-", 1))
			return
		if a == "alook": await _alook()
		if a == "ashadow": await _ashadow()
	var only := args.filter(func(a): return a in APARTS)
	for part in APARTS:
		if only.has(part) or (only.is_empty() and not args.has("alook") and not args.has("ashadow")):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	for k in Save.d.picks.keys(): if k.begins_with("armour"): Save.d.picks.erase(k)
	if not Save.d.seen.has("armour"): Save.d.seen.append("armour")
	Save.d.xp.armour = Rules.xp_for_level("armour", 1)
	Rules.invalidate()
	_full()


func _full() -> void:
	var P: Player = t.player()
	P.hp = P.max
	P.mana = P.max_mana


func _clean() -> void:
	super()
	Armours.wipe()
	Run.ARMS = []
	Spells.step_cd = 0.0
	_full()


func _arm(el: String, mods := {}, more := {}) -> Dictionary:
	var P: Player = t.player()
	P.aim = P.position + Vector2(300, 0)
	return Armours.put_on(el, AB, mods if not mods.is_empty() else _plain(), more)


## Complete at once.
func _whole(el: String, mods := {}, more := {}) -> Dictionary:
	var w := _arm(el, mods, {"grown": Armours.whole() - .02} if more.is_empty() else more)
	await t.step(4)
	return w


## Somebody strikes you: how much life it took, and how much mana.
func _blow(a: Enemy, dmg := 10.0) -> Array:
	var P: Player = t.player()
	var h: float = P.hp
	var m: float = P.mana
	P.iframes = 0
	Combat.hit_player(dmg, "", "strike", {"x": a.x, "y": a.y, "by": a, "who": a.def.id, "kind": "ring"})
	return [h - P.hp, m - P.mana]


func _acount() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var a := _doll(Vector2(60, 0))
	var w := _arm("light")
	await t.step(6)
	var part := P.max_mana * 10 / P.max
	var b := _blow(a)
	t.check(b[0] == 0 and absf(b[1] - part) < part * .25, "a blow takes mana and not life (%s; %.1f)" % [b, part])
	P.hp = P.max * .5
	_full()
	var m: float = P.mana
	await t.step(60)
	var first: float = m - P.mana
	m = P.mana
	await t.step(60)
	t.check(first < 2 and absf(m - P.mana - P.max_mana * .06) < .6, "the first second is paid, then six in a hundred (%.1f, %.1f)" % [first, m - P.mana])
	t.check(w.full < 0, "not complete yet")
	P.mana = P.max_mana
	await t.step(250)
	t.check(w.full > 5.8 and w.full < 6.2, "complete at six (%.1f)" % w.full)
	# a master's great blow: what the mana doesn't reach comes out of your life
	P.mana = part * .5
	P.hp = P.max
	b = _blow(a)
	t.check(b[0] > 3 and b[0] < 7 and w.off >= 0 and w.why == "broke", "half of it, and the rest is your life's, and it breaks (%s)" % [b])


func _apress() -> void:
	await _open()
	_learned(6)
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var W = t.main.world
	Save.d.slots[0] = {"el": "earth", "form": "armour", "inf": null, "carry": []}
	Save.d.slots[1] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
	for i in 2: Run.cds[i] = 0.0
	P.max_mana = 200.0
	P.mana = P.max_mana
	t.check(Rules.unlocked("armour"), "(it can be cast)")
	var press := func(down: Array, n: int):
		for i in n:
			W.test_input = {"move": Vector2.ZERO, "slots": down, "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
			await t.step(1)
	await press.call([false, false, false, false], 4)
	await press.call([true, false, false, false], 50)
	t.check(not Armours.yours("earth").is_empty(), "its key puts it on, and held down it stays")
	await press.call([false, true, false, false], 4)
	t.check(Run.PR.any(func(p): return p.team == "player"), "you can cast something else")
	await press.call([false, false, false, false], 3)
	await press.call([true, false, false, false], 30)
	t.check(Armours.worn().is_empty() and Run.cds[0] > 1.2 and Run.cds[0] < 2.1, "pressed again it comes off: two seconds (%.1f)" % Run.cds[0])
	await press.call([false, false, false, false], 5)
	W.test_input = {}


func _abreak() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	Save.d.slots[0] = {"el": "sand", "form": "armour", "inf": null, "carry": []}
	var w := _arm("sand", {}, {"slot": 0})
	P.mana = 6
	await t.step(120)
	t.check(w.off >= 0 and w.why == "broke" and Run.cds[0] > 8.5, "with no mana left it breaks, for ten seconds (%.1f)" % Run.cds[0])
	var m: float = P.mana
	await t.step(60)
	t.check(P.mana > m, "and your mana comes back again")
	# darkness costs life, and never all of it
	_clean()
	w = _arm("dark")
	var h: float = P.hp
	m = P.mana
	await t.step(60)
	t.check(absf((h - P.hp) / P.max - .02) < .012 and P.mana >= m, "darkness: two in a hundred of your life a second (%.3f)" % ((h - P.hp) / P.max))
	P.hp = P.max * .205
	await t.step(60)
	t.check(w.off >= 0 and P.hp > P.max * .15, "and at a fifth of your life it goes by itself")


func _amate() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("steel")
	await t.step(4)
	var a := _doll(Vector2(60, 0))
	t.check(_blow(a) == [0.0, 0.0] and w.s.plates == 3, "a plate stops one")
	_clean()
	var m := Mate.new()
	m.kind = "person"
	m.id = "test"
	m.position = P.position + Vector2(80, 0)
	m.max = 60.0
	m.hp = 60.0
	Mates.list.append(m)
	w = _arm("earth", {}, {"of": m})
	await t.step(2)
	var h: float = m.hp
	var q: float = P.mana
	Mates.hurt(m, 10, "", m.position + Vector2(30, 0))
	t.check(m.hp == h and P.mana < q, "on somebody else, their blows are paid with your mana")
	Mates.list.erase(m)
	m.free()


func _afire() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("fire")
	await t.step(3)
	var a := _doll(Vector2(60, 0))
	a.st.fire = 0.0
	var h: float = a.hp
	_blow(a)
	t.check(h - a.hp > 20 and h - a.hp < 90 and a.st.fire > 0, "whoever strikes you burns (%.0f)" % (h - a.hp))
	_clean()
	w = await _whole("fire")
	for i in 3:
		var e := _doll(Vector2(150, 0).rotated(i * 2))
		e.st.fire = 5.0
	P.mana = P.max_mana * .5
	w.t = 2.0
	var m: float = P.mana
	await t.step(60)
	t.check(absf(P.mana - m) < 1.2, "three burning give back all it costs (%.1f)" % (P.mana - m))


func _awater() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("water")
	await t.step(6)
	var m: float = P.mana
	_bolt(P.position + Vector2(200, 0))
	await t.step(60)
	t.check(P.hp >= P.max and m - P.mana < 1.5, "a shot costs nothing (%.1f)" % (m - P.mana))
	_clean()
	var a := _doll(Vector2(120, 0))
	var h: float = a.hp
	w = await _whole("water")
	await t.step(50)
	t.check(h - a.hp > 40 and a.stun > .3, "it coils round the nearest (%.0f, %.1f)" % [h - a.hp, a.stun])


func _aearth() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("earth")
	await t.step(3)
	var a := _doll(Vector2(60, 0))
	var b := _blow(a)
	t.check(absf(b[1] - P.max_mana * 10 / P.max * .5) < 3, "half the mana (%s)" % [b])
	P.kx = 500
	Combat.stun_e(P, 1)
	var x: float = P.x
	await t.step(20)
	t.check(absf(P.x - x) < 2 and P.stun <= 0, "nothing moves you")
	_clean()
	a = _doll(Vector2(90, 0))
	w = await _whole("earth")
	var h: float = a.hp
	var ax: float = a.x
	P.dash_cd = 0
	t.main.world.test_input = {"move": Vector2.RIGHT, "slots": [false, false, false, false], "aim": P.position + Vector2(300, 0), "run": false, "dash": true}
	await t.step(3)
	t.main.world.test_input.dash = false
	t.main.world.test_input.move = Vector2.ZERO
	await t.step(50)
	t.main.world.test_input = {}
	t.check(h - a.hp > 70 and a.x - ax > 80, "your dash throws them (%.0f, %.0f)" % [h - a.hp, a.x - ax])


func _awind() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("wind")
	await t.step(2)
	t.check(not Traps.treads() and absf(Armours.pace() - 1.2) < .01, "it treads on nothing, and is quicker")
	_clean()
	w = await _whole("wind")
	_bolt(P.position + Vector2(200, 0))
	await t.step(50)
	var n: int = w.s.n
	t.check(P.hp >= P.max and P.mana > P.max_mana - 9, "the first is turned aside (%d)" % n)
	var m: float = P.mana
	_bolt(P.position + Vector2(200, 0))
	await t.step(50)
	t.check(w.s.n == 2 and m - P.mana > 7, "the second gets there (%.1f)" % (m - P.mana))


func _alightning() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := await _whole("lightning")
	var a := _doll(Vector2(150, 0))
	await t.step(1)
	var h: float = a.hp
	var x: float = P.x
	P.dash_cd = 0
	t.main.world.test_input = {"move": Vector2.RIGHT, "slots": [false, false, false, false], "aim": P.position + Vector2(300, 0), "run": false, "dash": true}
	await t.step(1)
	t.main.world.test_input = {"move": Vector2.ZERO, "slots": [false, false, false, false], "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
	await t.step(5)
	t.main.world.test_input = {}
	t.check(absf(P.x - x - 288) < 15 and h - a.hp > 50, "six squares, through them (%.0f, %.0f)" % [P.x - x, h - a.hp])
	t.check(P.dash_cd < .7 and P.dash_cd > .3, "and ready again in half the time (%.2f)" % P.dash_cd)


func _asteel() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("steel")
	var a := _doll(Vector2(60, 0))
	await t.step(2)
	var got := []
	for i in 5: got.append(_blow(a)[1] > 0)
	t.check(got == [false, false, false, false, true], "four plates, and the fifth costs mana (%s)" % [got])
	await t.step(185)
	t.check(w.s.plates == 1, "another in three seconds")
	_clean()
	a = _doll(Vector2(170, 0))
	w = await _whole("steel")
	var h: float = a.hp
	await t.step(240)
	t.check(w.s.suit != null and w.s.suit.up and h - a.hp > 60, "the empty suit fights (%.0f)" % (h - a.hp))
	t.check(Armours.bait(a, P) == w.s.body, "and they go for it")
	Armours._suit_hit(w, 9999)
	t.check(w.s.suit == null and Armours.bait(a, P) == P, "until it falls")
	await t.step(470)
	t.check(w.s.suit != null, "and it comes back")


func _aplant() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := await _whole("plant")
	P.hp = P.max * .5
	await t.step(60)
	t.check(P.hp - P.max * .5 > P.max * .009, "it heals you (%.1f)" % (P.hp - P.max * .5))
	var from: Vector2 = P.position
	var a := _doll(Vector2(60, 0))
	for i in 40:
		P.position = from + Vector2(i * 4, 0)
		await t.step(1)
	var h: float = a.hp
	await t.step(60)
	t.check(h - a.hp > 15 and h - a.hp < 40 and Combat.speed_factor(a, true) < .6, "brambles behind you (%.0f, %.2f)" % [h - a.hp, Combat.speed_factor(a, true)])
	await t.step(240)
	t.check(w.s.path.size() <= 1, "and they go")


func _afrost() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var a := _doll(Vector2(80, 0))
	var w := _arm("frost")
	await t.step(4)
	t.check(absf(Combat.speed_factor(a, true) - .55) < .05, "they go slowly near you (%.2f)" % Combat.speed_factor(a, true))
	_clean()
	w = await _whole("frost")
	t.check(absf(Armours.pace() - 1.5) < .01, "you skate")
	a = _doll(Vector2(60, 0))
	var from: Vector2 = P.position
	for i in 30:
		P.position = from + Vector2(i * 5, 0)
		await t.step(1)
	t.check(Armours.slips(a), "and leave ice behind you")


func _asand() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("sand")
	var a := _doll(Vector2(60, 0))
	await t.step(2)
	_blow(a)
	t.check(a.stun > .3 and a.stun < .6, "whoever strikes you is stuck (%.2f)" % a.stun)
	_clean()
	w = await _whole("sand")
	a = _doll(Vector2(120, 0))
	await t.step(22)
	var h: float = a.hp
	Armours.spells(a.position, "orb")
	Armours.spells(a.position, "orb")
	await t.step(30)
	t.check(h - a.hp > 35 and h - a.hp < 75, "the claw, once (%.0f)" % (h - a.hp))


func _asteam() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var w := _arm("steam")
	var a := _doll(Vector2(60, 0))
	await t.step(2)
	var x: float = a.x
	var h: float = a.hp
	_blow(a)
	await t.step(40)
	t.check(h - a.hp > 20 and a.x - x > 60, "a jet throws them back (%.0f, %.0f)" % [h - a.hp, a.x - x])
	_clean()
	w = await _whole("steam")
	await t.step(50)
	t.check(w.s.get("ready", false), "it whistles")
	var m := _plain()
	Armours.presses(m, "orb")
	t.check(m.dmg >= .5 and m.area >= .5 and not w.s.ready, "and the next spell is bigger")
	m = _plain()
	Armours.presses(m, "orb")
	t.check(m.dmg < .1, "only the next")


func _alight() -> void:
	await _open()
	_clean()
	var w := _arm("light")
	var a := _doll(Vector2(60, 0))
	await t.step(2)
	_blow(a)
	t.check(a.has_meta("blind"), "whoever strikes you is blind")
	_clean()
	w = await _whole("light")
	a = _doll(Vector2(150, 0))
	await t.step(22)
	var h: float = a.hp
	Run.FLAMES = []
	Armours.spells(a.position, "orb")
	await t.step(30)
	t.check(h - a.hp > 20 and Run.FLAMES.size() == 1, "a feather, and its flame (%.0f, %d)" % [h - a.hp, Run.FLAMES.size()])


func _adark() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await _whole("dark")
	var a := _doll(Vector2(150, 0))
	await t.step(60)
	P.hp = P.max * .5
	Combat.deal(a, P.max * .2, Color.WHITE, true)
	t.check(absf(P.hp - P.max * .52) < .5, "a tenth of it is yours (%.2f)" % (P.hp / P.max))
	Combat.deal(a, P.max * 3, Color.WHITE, true)
	t.check(P.hp < P.max * .56, "but not more than four in a hundred (%.2f)" % (P.hp / P.max))


func _arunes() -> void:
	await _open()
	var P: Player = t.player()
	var m := func(id: String) -> Dictionary:
		var q := _plain()
		q.runes = [id]
		return q
	_clean()
	var q: Dictionary = m.call("seeking")
	_arm("steam", q)
	var a := _doll(Vector2(300, 0))
	await t.step(2)
	var h: float = a.hp
	Combat.hit_player(5, "fire", "orb", {"x": P.x + 10, "y": P.y, "vx": -100.0, "vy": 0.0, "by": a, "who": a.def.id})
	t.check(h - a.hp > 20, "Seeking: it answers from afar (%.0f)" % (h - a.hp))
	_clean()
	_arm("steam", m.call("trail"))
	a = _doll(Vector2(60, 0))
	await t.step(2)
	var n: int = Run.ZN.size() + Run.SU.size()
	_blow(a)
	_blow(a)
	t.check(Run.ZN.size() + Run.SU.size() == n + 1, "Trail: one patch")
	_clean()
	a = _doll(Vector2(220, 0))
	Armours.cast("fire", AB, m.call("step"), a.position)
	t.check(P.position.distance_to(a.position) < 60, "Step: beside them")
	_clean()
	a = _doll(Vector2(60, 0))
	_arm("steam", m.call("gemini"))
	await t.step(2)
	h = a.hp
	_blow(a)
	var one: float = h - a.hp
	await t.step(12)
	t.check(one > 12 and absf((h - a.hp) / one - 2) < .5, "Gemini: twice (%.0f, %.0f)" % [one, h - a.hp])


func _arunes2() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	var q := _plain()
	q.runes = ["resonance"]
	var w := await _whole("plant", q)
	Armours.off(w, "off")
	await t.step(70)
	var e := Armours.worn()
	t.check(not e.is_empty() and e.has("echo") and e.k < 1 and e.full >= 0, "Resonance: it comes back, as it was")
	var m: float = P.mana
	await t.step(100)
	t.check(P.mana >= m, "at no mana")
	await t.step(160)
	t.check(Armours.worn().is_empty(), "for four seconds")
	_clean()
	q = _plain()
	q.runes = ["inversion"]
	q.speed = Runes.pace("dark", "armour") - 1
	w = _arm("dark", q)
	await t.step(190)
	t.check(w.full >= 0, "Inversion: darkness is complete in three seconds")


func _amiles() -> void:
	await _open()
	_learned(31)
	var P: Player = t.player()
	var pick := func(lv: int, k: int):
		Save.d.xp.armour = Rules.xp_for_level("armour", 30)
		for key in Save.d.picks.keys(): if key.begins_with("armour"): Save.d.picks.erase(key)
		Save.d.picks["armour:m%d" % lv] = k
		Rules.invalidate()
	var found: bool = false
	pick.call(3, 0)
	found = Armours.M("Well fitted")
	t.check(found and Armours.whole() == 4.0, "Well fitted")
	pick.call(3, 1)
	_clean()
	var w := _arm("sand")
	t.check(absf(Armours.drain(w) - t.player().max_mana * ArmourData.COST * (1 - ArmourData.THRIFT)) < .1, "Light load (%.1f)" % Armours.drain(w))
	pick.call(14, 0)
	_clean()
	w = _arm("sand")
	P.mana = 10
	var a := _doll(Vector2(60, 0))
	Armours.fell(a)
	t.check(P.mana == 20, "Trophies")
	pick.call(14, 1)
	_clean()
	w = _arm("sand", {}, {"grown": 4.0})
	Armours.off(w, "off")
	w = _arm("sand")
	t.check(w.grown == 2.0, "Quick change")
	pick.call(30, 0)
	_clean()
	w = _arm("sand")
	a = _doll(Vector2(100, 0))
	await t.step(2)
	var h: float = a.hp
	P.mana = .01
	w.t = 2
	await t.step(3)
	t.check(h - a.hp > 100, "Last breath (%.0f)" % (h - a.hp))
	pick.call(30, 1)
	_clean()
	w = _arm("sand", _plain().merged({"brim": true}))
	await t.step(2)
	t.check(w.full >= 0, "Ready-made")


func _abook() -> void:
	await _open()
	_learned(6)
	for el in MagicData.ELS + MagicData.LATE:
		var v := VBoxContainer.new()
		t.main.add_child(v)
		BookPages._does(v, el, "armour")
		t.check(v.get_child_count() > 3 and Spellbook.first(el, "armour") != "", "%s: its page, and its name (%s)" % [el, Spellbook.first(el, "armour")])
		v.queue_free()


func _apages() -> void:
	await _open()
	_learned(6)
	Save.d.slots[0] = {"el": "sand", "form": "armour", "inf": null, "carry": []}
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("armour-forms.png")
	t.main.book.gsel = "armour"
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("armour-form.png")
	t.main.book.open_section("spells", "make")
	await t.step(25)
	await t.shot("armour-spell.png")
	t.check(true, "seen")
func _aframes() -> void:
	await _open()
	for el in ArmourData.KINDS:
		_clean()
		for i in 3: _doll(Vector2.from_angle(i * 2.1) * 130)
		ArmourFX.ready(el)
		await t.step(30)
		await _whole(el)
		var worst := 0.0
		var sum := 0.0
		for i in 120:
			t.player().mana = t.player().max_mana
			if i in [20, 70]: _blow(Run.E[0])
			if i in [40, 90]: Armours.spells(Run.E[0].position, "orb")
			OrbFX.spent = 0
			await t.step(1)
			sum += OrbFX.spent / 1000.0
			worst = maxf(worst, OrbFX.spent / 1000.0)
		print("    %s: %.1f ms on average, %.1f at most" % [el, sum / 120, worst])
	t.check(true, "timed")


## Each of them, still: going on, on, complete toward two sides, and as it does what it does.
func _alook() -> void:
	await _open()
	var P: Player = t.player()
	_camera(P.position, 2.0)
	Controls.device = Controls.Device.PAD
	for el in ArmourData.KINDS:
		_clean()
		ArmourFX.ready(el)
		var a := _doll(Vector2(100, 10), "normal", "brute")
		await t.step(3)
		var side := func(v: Vector2, n: int):
			for i in n:
				Controls.last_dir = v.normalized()
				t.main.world.test_input = {"move": Vector2.ZERO, "slots": [false, false, false, false], "aim": P.position + v, "run": false, "dash": false}
				_full()
				a.position = P.position + Vector2(100, 10)
				await t.step(1)
		await side.call(Vector2(300, 0), 3)
		var w := Armours.put_on(el, AB, _plain(), {})
		await side.call(Vector2(300, 0), 18)
		await t.shot("look/arm-%s-0.png" % el)
		await side.call(Vector2(300, 0), 50)
		await t.shot("look/arm-%s-1.png" % el)
		w.grown = 5.9
		await side.call(Vector2(300, 0), 30)
		await side.call(Vector2(-200, 220), 40)
		await t.shot("look/arm-%s-2.png" % el)
		_blow(a)
		Armours.spells(a.position, "orb")
		await side.call(Vector2(300, 0), 12)
		await t.shot("look/arm-%s-3.png" % el)
		await side.call(Vector2(300, 0), 30)
		Armours.off(w, "off")
		await side.call(Vector2(300, 0), 16)
		await t.shot("look/arm-%s-4.png" % el)
	t.main.world.test_input = {}


## One alone: it goes on, it is struck, it is complete, it does its own thing, and it comes off.
func _afilm(el: String) -> void:
	await _open()
	_clean()
	var P: Player = t.player()
	var c: Vector2 = P.position
	_camera(c + Vector2(40, 0), 1.7)
	ArmourFX.ready(el)
	var foes := [_doll(Vector2(-88, 8), "normal", "brute"), _doll(Vector2(-10, -160), "normal", "archer"), _doll(Vector2(150, -6), "normal", "brute"), _doll(Vector2(215, 70), "normal", "pebble"), _doll(Vector2(225, -76), "normal", "pebble")]
	var home: Array = foes.map(func(e): return e.position)
	await t.step(30)
	Controls.device = Controls.Device.PAD
	var w := {}
	var done := {}
	var press := 0
	Save.d.slots[0] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
	var long := {"water": 9.0, "steel": 10.0, "steam": 9.0, "dark": 9.0}.get(el, 8.5) as float
	var walks: bool = el in ["wind", "plant", "frost"]
	var strikes: Array = [1.3, 3.0, 4.6] if el in ["fire", "steam", "light", "dark", "earth", "sand"] else [1.3, 2.9, 3.6, 4.3] if el == "steel" else [1.3]
	var shots: Array = {"water": [2.6], "wind": [2.4, 3.0, 3.6], "steel": [2.2], "sand": [2.3]}.get(el, [])
	var casts: Array = {"sand": [3.6, 5.2, 6.6], "light": [3.4, 4.6, 5.8, 6.8], "steam": [4.4, 6.9]}.get(el, [])
	var leaps: Array = {"lightning": [[3.0, Vector2.RIGHT], [4.3, Vector2(-1, -.5)], [5.6, Vector2(.9, .6)]]}.get(el, [])
	for i in int(long * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0 - .3
			P.mana = P.max_mana
			P.hp = P.max * (.55 if el in ["plant", "dark"] else 1.0)
			var go := Vector2.ZERO
			if walks and s > 3.4 and s < 7.0: go = Vector2.from_angle((s - 3.4) * 1.9 - 1.2) * 1.0
			t.main.world.test_input = {"move": go, "slots": [press > 0, false, false, false], "aim": home[2] if go == Vector2.ZERO else P.position + go * 200, "run": walks and el != "plant", "dash": el == "earth" and s > 5.3 and s < 5.34}
			if el == "earth" and s > 5.2 and s < 5.4: t.main.world.test_input.move = Vector2.RIGHT
			Controls.last_dir = Vector2.RIGHT if go == Vector2.ZERO else go
			if el == "earth" and s > 2.9 and s < 5.0: Controls.last_dir = Vector2.LEFT
			if w.is_empty() and s >= 0: w = Armours.put_on(el, AB, _plain(), {"grown": Armours.whole() - 2.0})
			for q in strikes: if s > q and not done.has("a%s" % q):
				done["a%s" % q] = 1
				_blow(foes[0])
			for q in shots: if s > q and not done.has("b%s" % q):
				done["b%s" % q] = 1
				_bolt(foes[1].position, foes[1], 380.0)
			for q in casts: if s > q and not done.has("c%s" % q):
				done["c%s" % q] = 1
				press = 3
			for q in leaps: if s > q[0] and not done.has("d%s" % q[0]):
				done["d%s" % q[0]] = 1
				Armours.dashes(q[1].normalized())
			if el == "fire" and s > 4.2 and not done.has("lit"):
				done.lit = 1
				for k in [2, 3, 4]: Combat.apply_status(foes[k], "fire", 20.0, {}, true, c.x, c.y)
			if el == "dark" and s > 3.6 and not done.has("n%d" % int(s * 2)):
				done["n%d" % int(s * 2)] = 1
				Combat.deal(foes[2], P.max * .2, Color.WHITE, true)
			if s > long - 1.6 and not done.has("off"):
				done.off = 1
				if w.off < 0: Armours.off(w, "off")
			for k in foes.size():
				var e = foes[k]
				if e.hp <= 0: continue
				e.hp = maxf(e.hp, e.max * .4)
				if s < 1.2: e.position = home[k]
			press -= 1
			await t.step(1)
		await t.shot("look/arm-%s-%03d.jpg" % [el, i])


## Your own shadow in the other spells of darkness: an orbit, a shield, an aura and a chain, as each begins.
func _ashadow() -> void:
	await _open()
	var P: Player = t.player()
	_camera(P.position, 2.0)
	Controls.device = Controls.Device.PAD
	Controls.last_dir = Vector2.RIGHT
	for n in 4:
		_clean()
		var ch := {}
		_doll(Vector2(100, 10), "normal", "brute")
		_doll(Vector2(160, -60), "normal", "brute")
		for f in ["orbit", "shield", "aura", "chain"]: if not Save.d.seen.has(f): Save.d.seen.append(f)
		Save.d.slots[0] = {"el": "dark", "form": ["orbit", "shield", "aura", "chain"][n], "inf": null, "carry": []}
		for i in 46:
			_full()
			if n == 0 and i < 40: Orbits.hold(ch, "dark", 90.0, _plain(), P.position + Vector2(200, 0), 1 / 60.0)
			if n == 2 and i < 40: Auras.hold(ch, "dark", 90.0, _plain(), P.position + Vector2(200, 0), 1 / 60.0)
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < 40, false, false, false], "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
			await t.step(1)
			if i in [5, 12, 38]: await t.shot("look/own-%d-%d.png" % [n, [5, 12, 38].find(i)])
		await t.step(30)
	t.main.world.test_input = {}

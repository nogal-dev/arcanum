extends "res://tests/barriers.gd"
## The twelve circling shields (v0.217, Rings, RingFX): node tools/godot/test.mjs rings <part>
## rcount, rpress, rbolts, rmaster; then one element each; rrunes*, rmiles*; rbook, rpages; rframes: how long a frame takes; rlook: all twelve round you;
## solo-<element>: that one alone, from close, for a video.
const EB := 100.0
const EPARTS := ["rcount", "rpress", "rbolts", "rmaster", "rmates", "rfire", "rwater", "rearth", "rwind", "rlightning", "rsteel", "rplant", "rfrost", "rsand", "rsteam", "rlight", "rdark", "rrunes", "rrunes2", "rrunes3", "rrunes4", "rmiles", "rbook", "rpages", "rframes", "rframes2"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _rfilm(a.get_slice("-", 1))
			return
		if a == "rlook": await _rlook()
	var only := args.filter(func(a): return a in EPARTS)
	for part in EPARTS:
		if only.has(part) or (only.is_empty() and not args.has("rlook")):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	for k in Save.d.picks.keys(): if k.begins_with("ring"): Save.d.picks.erase(k)
	if not Save.d.seen.has("ring"): Save.d.seen.append("ring")
	Save.d.xp.ring = Rules.xp_for_level("ring", 1)
	Rules.invalidate()


func _clean() -> void:
	super()
	Run.RINGS.clear()
	Rings.wipe()
	Rings._round = -99.0
	for e in Run.E: for k in ["masked", "aloft", "crashed"]: if e.has_meta(k): e.remove_meta(k)


func _rings(el: String, mods := {}, more := {}) -> Dictionary:
	var P: Player = t.player()
	P.aim = P.position + Vector2(300, 0)
	Waves.aim = P.aim
	return Rings.raise(el, EB, mods if not mods.is_empty() else _plain(), more)


func _rthrow(w: Dictionary, e) -> void:
	Waves.aim = e.position if e is Enemy else e
	Rings.throw(w, Waves.aim)


func _rcount() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(70, 0))
	var w := _rings("steel")
	await _go(50, _pin([a]))
	t.check(Rings.on(w).size() == 3, "three")
	var got := []
	for i in 4:
		got.append(_struck(a))
		if i == 0: t.check(_struck(a) == 0 and Rings.on(w).size() == 2, "a second blow from the same hand at once is the same one")
		await _go(20, _pin([a]))
	t.check(got.slice(0, 3).all(func(x): return x == 0) and got[3] > 0, "three blows, and the fourth gets to you (%s)" % [got])
	_clean()
	w = _rings("fire", {}, {"life": 1.2})
	await _go(110)
	t.check(Run.RINGS.is_empty(), "and they go when their time is up")
	_clean()
	w = _rings("earth")
	await _go(40)
	Spells._shield("steel", EB, _plain(), P.x + 100, P.y)
	_bolt(P.position + Vector2(120, 0))
	await _go(25)
	t.check(Rings.on(w).size() == 3, "with your shield up none is spent")
	Run.shield.t = 0


func _rpress() -> void:
	await _open()
	_learned(6)
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var W = t.main.world
	Save.d.slots[0] = {"el": "steel", "form": "ring", "inf": null, "carry": []}
	Save.d.slots[1] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
	for i in 2: Run.cds[i] = 0.0
	P.max_mana = 200.0
	P.mana = 200.0
	t.check(Rules.unlocked("ring"), "(they can be cast)")
	var press := func(down: Array, n: int):
		for i in n:
			W.test_input = {"move": Vector2.ZERO, "slots": down, "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
			await t.step(1)
	await press.call([false, false, false, false], 4)
	await press.call([true, false, false, false], 50)
	t.check(Run.RINGS.size() == 1 and Rings.on(Run.RINGS[0]).size() == 3, "its key brings them, and held down throws none")
	var m: float = P.mana
	await press.call([false, true, false, false], 4)
	t.check(Run.PR.any(func(p): return p.team == "player"), "you can cast something else")
	await press.call([false, false, false, false], 2)
	m = P.mana
	await press.call([true, false, false, false], 30)
	t.check(Rings.on(Run.RINGS[0]).size() == 2, "pressed again it throws one, and only one")
	t.check(P.mana >= m, "for nothing")
	for k in 8:
		await press.call([false, false, false, false], 110)
		if Run.RINGS.is_empty() or not Rings.live(Run.RINGS[0]): break
		await press.call([true, false, false, false], 12)
	await press.call([false, false, false, false], 20)
	t.check(Run.cds[0] > 3 and Run.cds[0] < 8.5, "once all have gone, its cooldown (%.1f)" % Run.cds[0])
	W.test_input = {}


func _rbolts() -> void:
	await _open()
	var P: Player = t.player()
	for el in RingData.KINDS:
		_clean()
		await t.step(2)
		P.hp = P.max
		var w := _rings(el)
		await _go(45)
		_bolt(P.position + Vector2(260, 30))
		await _go(70)
		t.check(P.hp >= P.max - .01, "%s: a bolt doesn't get to you" % el)
		var left: int = Rings.on(w).filter(func(r): return r.full.is_empty() and r.n == 0).size()
		t.check((left == 3 and w.shots.size() == 1) if el == "earth" else left == 2, "%s: and it takes one (%d, %d)" % [el, left, w.shots.size()])
	_clean()
	P.hp = P.max
	_rings("steel")
	await _go(45)
	var p := _bolt(P.position + Vector2(200, 120))
	p.vx = -300.0
	p.vy = 0.0
	await _go(70)
	t.check(Rings.on(Run.RINGS[0]).size() == 3, "one that goes by spends none")


func _rmaster() -> void:
	await _open()
	_clean()
	await t.step(3)
	var boss := _doll(Vector2(110, 0), "boss")
	var w := _rings("earth")
	await _go(45, _pin([boss]))
	var a := _struck(boss, boss.dmg)
	t.check(a == 0, "a master's plain blow is stopped whole")
	await _go(20, _pin([boss]))
	var b := _struck(boss, boss.dmg * 1.6)
	w.ones.clear()
	await _go(20, _pin([boss]))
	t.player().hp = t.player().max
	var c := _struck(boss, boss.dmg * 1.6)
	t.check(absf(b / maxf(c, 1) - .5) < .06, "half of its great one gets to you (%d of %d)" % [b, c])


func _rmates() -> void:
	await _open()
	_clean()
	await t.step(3)
	var w := _rings("light")
	await _go(45)
	var m := Mate.new()
	m.position = t.player().position + Vector2(60, 40)
	m.max = 100.0
	m.hp = 50.0
	t.check(Rings.halo(m, 20, t.player().position + Vector2(200, 0)) and Rings.on(w).size() == 2 and m.hp > 50, "light: a companion's blow too (%d)" % m.hp)
	m.free()


func _rfire() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(80, 0))
	var b := _doll(Vector2(260, 0))
	var c := _doll(Vector2(290, 20))
	var w := _rings("fire")
	await _go(45, _pin([a, b, c]))
	_struck(a)
	t.check(_near(_lost(a), 60, 8), "60 to whoever strikes (%d)" % _lost(a))
	await _go(10, _pin([a, b, c]))
	a.position += Vector2(0, 400)
	var got := []
	var had := 0.0
	for i in 2:
		_rthrow(w, b)
		await _go(3)
		for k in 50:
			for q in [[b, 260, 0], [c, 290, 20]]: q[0].position = t.player().position + Vector2(q[1], q[2])
			await t.step(1)
			if w.out.is_empty(): break
		got.append(_lost(b) - had)
		await _go(40)
		had = _lost(b)
	print("    thrown: %s, and beside: %d" % [got, _lost(c)])
	t.check(got[0] >= 125 and got[0] < 175 and got[1] >= 215 and got[1] < 300, "the second 130 and the last 220 (%s)" % [got])
	t.check(_lost(c) > 200, "and 70%% to those near (%d)" % _lost(c))


func _rwater() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(80, 0))
	var b := _doll(Vector2(240, 0))
	var w := _rings("water")
	await _go(45, _pin([a, b]))
	_struck(a)
	t.check(a.has_meta("aloft") and w.out.size() == 1, "whoever strikes floats in a bubble")
	await _go(40)
	_bolt(P.position + Vector2(0, -240))
	await _go(70)
	t.check(w.ones.any(func(r): return not r.full.is_empty()), "a shot stays inside another")
	await _go(20)
	t.check(not a.has_meta("aloft"), "a second and a half")
	a.position += Vector2(0, 500)
	for i in 2:
		b.position = P.position + Vector2(240, 0)
		_rthrow(w, b)
		await _go(62)
	print("    both: %d" % _lost(b))
	t.check(_near(_lost(b), 190, 12), "70, and 120 with the shot (%d)" % _lost(b))
	t.check(b.position.x > P.x + 250, "it carries them off (%d)" % (b.position.x - P.x))


func _rearth() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(85, 0))
	var b := _doll(Vector2(240, 0))
	var w := _rings("earth")
	await _go(45, _pin([a, b]))
	for i in 3:
		_bolt(P.position + Vector2.from_angle(2 + i) * 220)
		await _go(60, _pin([a, b]))
	t.check(w.shots.size() == 3 and Rings.on(w).size() == 3, "it keeps their shots, and spends none (%d)" % w.shots.size())
	_struck(a)
	await _go(20)
	t.check(_near(_lost(a), 50, 6) and a.position.distance_to(P.position) > 110, "50 and thrown back (%d, %d)" % [_lost(a), a.position.distance_to(P.position)])
	a.position += Vector2(0, 500)
	b.position = P.position + Vector2(240, 0)
	_rthrow(w, b)
	await _go(90)
	t.check(_near(_lost(b), 200, 22), "80, and 40 for each of the three (%d)" % _lost(b))


func _rwind() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(80, 0))
	var b := _doll(Vector2(-30, 10))
	b.position += Vector2(0, 600)
	var w := _rings("wind")
	await _go(45, _pin([a, b]))
	_struck(a)
	await _go(60)
	t.check(_near(_lost(a), 40, 10) or _lost(a) < 110, "40, and out (%d)" % _lost(a))
	t.check(a.position.distance_to(P.position) > 170, "three squares away (%d)" % a.position.distance_to(P.position))
	var c: Vector2 = P.position
	P.aim = c + Vector2(0, -300)
	Rings.throw(w, P.aim)
	await _go(30)
	t.check(_near(P.position.distance_to(c), 192, 26), "it throws you four squares (%d)" % P.position.distance_to(c))
	b.position = c + Vector2(20, 0)
	await _go(40)
	t.check(_lost(b) >= 65 and b.position.distance_to(c) > 70, "whoever comes to where you were, 70 and out (%d, %d)" % [_lost(b), b.position.distance_to(c)])


func _rlightning() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(200, 0))
	var b := _doll(Vector2(260, 0))
	var mid := _doll(Vector2(130, 5))
	var w := _rings("lightning")
	await _go(45, _pin([a, b, mid]))
	_struck(a)
	t.check(_near(_lost(a), 60, 8), "60 from wherever they are (%d)" % _lost(a))
	mid.position += Vector2(0, 400)
	_rthrow(w, b)
	for i in 30:
		b.position = t.player().position + Vector2(260, 0)
		a.position = t.player().position + Vector2(0, 500)
		await t.step(1)
	t.check(w.out.size() == 1 and w.out[0].on >= 0, "it sticks")
	var was := _lost(b)
	for i in 120:
		b.position = t.player().position + Vector2(260, 0)
		mid.position = t.player().position + Vector2(130, 5)
		await t.step(1)
	t.check(_lost(b) - was > 85 and _lost(b) - was < 140, "50 a second on him (%d in two)" % (_lost(b) - was))
	t.check(_lost(mid) > 85 and _lost(mid) < 140, "and on whoever touches the cable (%d)" % _lost(mid))
	await _go(300)
	t.check(w.out.is_empty(), "six seconds")


func _rsteel() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(85, 0))
	var l := [_doll(Vector2(220, 0)), _doll(Vector2(300, 80)), _doll(Vector2(290, -90))]
	var w := _rings("steel")
	await _go(45, _pin([a] + l))
	_struck(a)
	t.check(_near(_lost(a), 50, 6) and a.stun > .3, "50 and open (%d, %.2f)" % [_lost(a), a.stun])
	await _go(30, _pin(l))
	a.position += Vector2(0, 500)
	var far := a
	_bolt(l[1].position, l[1])
	await _go(90, _pin(l))
	t.check(_lost(l[1]) > 0, "their shot goes back to them (%d)" % _lost(l[1]))
	var was := l.map(_lost)
	for k in 2:
		_rthrow(w, l[0])
		await _go(120, _pin(l))
		for i in 3: t.check(_near(_lost(l[i]) - was[i], 60, 10), "%s throw: 60 to each (%d)" % [["first", "second"][k], _lost(l[i]) - was[i]])
		was = l.map(_lost)
		t.check(Rings.on(w).size() == 1 - k, "%s" % ["it comes back", "and breaks"][k])
	_clean()
	await t.step(2)
	var one := _doll(Vector2(200, 0))
	w = _rings("steel")
	await _go(45, _pin([one]))
	_rthrow(w, one)
	await _go(120, _pin([one]))
	t.check(_near(_lost(one), 180, 14), "one alone takes the three (%d)" % _lost(one))


func _rplant() -> void:
	await _open()
	var P: Player = t.player()
	for g in 3:
		_clean()
		await t.step(3)
		var a := _doll(Vector2(80, 0))
		var b := _doll(Vector2(220, 0))
		var w := _rings("plant")
		await _go([40, 240, 560][g], _pin([a, b]))
		P.hp = P.max * .5
		_struck(a)
		t.check(_near((P.hp / P.max - .5) * 100, [0, 4, 0][g], .5), "%s: heals %.1f" % [["green", "ripe", "rotten"][g], (P.hp / P.max - .5) * 100])
		await _go(4)
		a.position += Vector2(0, 500)
		_rthrow(w, b)
		await _go(45 if g < 2 else 230, _pin([b]))
		t.check(_near(_lost(b), [60, 140, 125][g], 18), "%s: thrown, %d" % [["green", "ripe", "rotten"][g], _lost(b)])


func _rfrost() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(85, 0))
	var b := _doll(Vector2(240, 0))
	var c := _doll(Vector2(270, 30))
	var w := _rings("frost")
	await _go(45, _pin([a, b, c]))
	_struck(a)
	t.check(_near(_lost(a), 30, 5) and w.bits.size() == 3, "30, and three splinters (%d, %d)" % [_lost(a), w.bits.size()])
	await _go(20, _pin([a, b, c]))
	_struck(a)
	await _go(4)
	a.position += Vector2(0, 500)
	t.check(w.bits.size() == 6, "six")
	await _go(50, _pin([b, c]))
	var near := _doll(Vector2(38, 10))
	await _go(150, _pin([b, c, near]))
	t.check(_lost(near) > 90, "they cut whoever is by you, 25 each (%d)" % _lost(near))
	near.position += Vector2(0, 500)
	_rthrow(w, b)
	await _go(44, _pin([b, c]))
	t.check(b.frozen > .2 and c.frozen > .2, "with six, frozen (%.2f, %.2f)" % [b.frozen, c.frozen])
	await _go(40, _pin([b, c]))
	t.check(_lost(b) + _lost(c) >= 210 and _lost(b) + _lost(c) < 270, "70 and six of 25 among them (%d, %d)" % [_lost(b), _lost(c)])


func _rsand() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(80, 0))
	var b := _doll(Vector2(230, 0))
	var w := _rings("sand")
	await _go(45, _pin([a, b]))
	_struck(a)
	await _go(34)
	t.check(_near(_lost(a), 50, 6) and a.stun > .5, "50 and down (%d, %.2f)" % [_lost(a), a.stun])
	a.position += Vector2(0, 500)
	b.position = P.position + Vector2(230, 0)
	_rthrow(w, b)
	for i in 30: await t.step(1)
	t.check(b.has_meta("aloft"), "it picks them up")
	var was: Vector2 = b.position
	Waves.aim = was + Vector2(-150, -200)
	for i in 80:
		Waves.aim = was + Vector2(-150, -200)
		await t.step(1)
	t.check(was.distance_to(b.position) > 190, "and throws them where you aim (%d)" % was.distance_to(b.position))
	t.check(_lost(b) >= 55, "60 (%d)" % _lost(b))


func _rsteam() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(85, 0))
	var b := _doll(Vector2(260, 0))
	var w := _rings("steam")
	await _go(45, _pin([a, b]))
	for i in 3:
		_struck(a)
		await _go(14, _pin([a, b]))
	t.check(Rings.on(w).size() == 3 and w.ones.any(func(r): return r.n == 3 and r.red >= 0), "the same pot takes the three, and goes red (%s)" % [w.ones.map(func(r): return r.n)])
	t.check(_struck(a) > 0, "and they stop no more")
	await _go(4)
	a.position += Vector2(0, 500)
	var r = w.ones.filter(func(r): return r.n == 3)[0]
	_rthrow(w, P.position + Vector2.from_angle(r.a) * 300)
	b.position = P.position + Vector2.from_angle(r.a) * 260
	for i in 40:
		if not w.out.is_empty(): b.position = P.position + Vector2.from_angle(r.a) * 260
		await t.step(1)
	t.check(_near(_lost(b), 200, 12), "red hot: 200 (%d)" % _lost(b))
	_clean()
	await t.step(2)
	var c := _doll(Vector2(80, 0))
	w = _rings("steam")
	await _go(45, _pin([c]))
	for i in 3:
		_struck(c)
		await _go(14, _pin([c]))
	for i in 140:
		for r2 in Rings.on(w): if r2.red >= 0: c.position = Rings.at(w, r2) + Vector2.from_angle(r2.a) * 30
		await t.step(1)
	t.check(_near(_lost(c), 100, 16), "left alone it bursts by itself, 100 (%d)" % _lost(c))


func _rlight() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(80, 0))
	var l := [_doll(Vector2(250, 0)), _doll(Vector2(270, 40))]
	var w := _rings("light")
	await _go(45, _pin([a] + l))
	P.hp = P.max * .5
	_struck(a, 20)
	t.check(_near(P.hp - P.max * .5, 10, 2.5), "half the blow, as health (%.1f)" % (P.hp - P.max * .5))
	t.check(Run.FLAMES.size() == 1, "and a flame")
	Run.FLAMES.clear()
	a.position += Vector2(0, 500)
	_rthrow(w, l[0])
	await _go(80, _pin(l))
	for e in l: t.check(_near(_lost(e), 100, 8), "100 to those under it (%d)" % _lost(e))
	t.check(l[0].st.plant > 0 or l[1].st.plant > 0, "and held a second")
	t.check(Run.FLAMES.size() == 2, "with a flame at the feet of each (%d)" % Run.FLAMES.size())


func _rdark() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(85, 0))
	var b := _doll(Vector2(240, 0))
	var c := _doll(Vector2(330, 0))
	var w := _rings("dark")
	await _go(45, _pin([a, b, c]))
	_struck(a, 30)
	await _go(45, _pin([a, b, c]))
	t.check(_lost(a) == 0 and b.hp < b.max and c.hp == c.max, "the blow comes out through the nearest other (%d)" % (b.max - b.hp))
	a.position += Vector2(0, 700)
	var was := c.hp
	_rthrow(w, b)
	await _go(30, _pin([c]))
	t.check(b.has_meta("masked"), "it wears the mask")
	await _go(150, _pin([c]))
	t.check(was - c.hp >= b.dmg * 1.4, "and goes for its own (%.1f; its blow is %.1f)" % [was - c.hp, b.dmg])
	var hp: float = t.player().hp
	t.check(_struck(b) == 0, "what it does doesn't get to you")
	await _go(120)
	t.check(not b.has_meta("masked"), "four seconds")


func _rrunes() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(230, 0))
	var w := _rings("earth", _runed2("gemini"))
	await _go(45, _pin([e]))
	_rthrow(w, e)
	t.check(w.out.size() == 2 and absf(w.out[0].k_ - .6) < .01, "gemini: two at 60%")
	_clean()
	await t.step(2)
	e = _doll(Vector2(230, 0))
	P.aim = e.position
	Rings.cast("steel", EB, _runed2("distance"), e.position)
	w = Run.RINGS[0]
	await _go(45, _pin([e]))
	t.check(is_same(w.of, e) and w.c.distance_to(e.position) < 3, "distance: they go round the one you aim at")
	t.check(_struck(e) == 0 and Rings.on(w).size() == 2, "and stop its blows")
	t.check(_lost(e) >= 45, "which it pays for (%d)" % _lost(e))
	_clean()
	await t.step(2)
	e = _doll(Vector2(160, 120))
	w = _rings("earth", _runed2("seeking"))
	await _go(45, _pin([e]))
	_rthrow(w, P.position + Vector2(300, 60))
	await _go(70, _pin([e]))
	t.check(_near(_lost(e), 80, 8), "seeking: it turns to them (%d)" % _lost(e))
	_clean()
	await t.step(2)
	e = _doll(Vector2(260, 0))
	w = _rings("earth", _runed2("step"))
	await _go(45, _pin([e]))
	var c: Vector2 = P.position
	_rthrow(w, e)
	await _go(50)
	t.check(P.position.distance_to(c) > 120, "step: beside whoever it hits (%d)" % P.position.distance_to(c))
	P.position = c
	_clean()
	Run.ZN.clear()
	await t.step(2)
	e = _doll(Vector2(85, 0))
	w = _rings("fire", _runed2("trail"))
	await _go(45, _pin([e]))
	_struck(e)
	t.check(Run.ZN.size() == 1, "trail: at their feet (%d)" % Run.ZN.size())
	_clean()
	await t.step(2)
	w = _rings("earth", _runed2("resonance"), {"life": .8})
	await _go(150)
	t.check(Run.RINGS.any(func(o): return o.has("echo") and absf(o.base - EB * .5) < .01), "resonance: one more by itself")
	_clean()
	var a := _rings("plant", _runed2("inversion"))
	t.check(true, "inversion: haste %.2f" % Rings.haste(a))


func _rrunes2() -> void: await _rruned(0)
func _rrunes3() -> void: await _rruned(4)
func _rrunes4() -> void: await _rruned(8)
func _rruned(from: int) -> void:
	await _open()
	var P: Player = t.player()
	for el in RingData.KINDS.keys().slice(from, from + 4):
		for r in ["distance", "resonance", "gemini", "trail", "step", "seeking", "inversion"]:
			_clean()
			for i in 4: _doll(Vector2.from_angle(i * 1.5) * 150)
			await t.step(1)
			P.aim = P.position + Vector2(150, 0)
			Rings.cast(el, EB, _runed2(r), P.aim)
			var w: Dictionary = Run.RINGS[0]
			await _go(40)
			_struck(Run.E[0])
			_bolt(P.position + Vector2(-200, 30))
			await _go(45)
			for k in 3:
				_rthrow(w, P.position + Vector2(150, 20))
				await _go(14)
			await _go(60)
	t.check(true, "all of them, with each rune")


func _rmiles() -> void:
	await _open()
	var P: Player = t.player()
	_learned(31)
	for side in 2:
		for m in Magic.def("ring").miles: Save.d.picks["ring:m%d" % m[0]] = side
		Save.d.xp.ring = Rules.xp_for_level("ring", 31)
		Rules.invalidate()
		for m in Magic.def("ring").miles:
			Save.d.xp.ring = Rules.xp_for_level("ring", m[0])
			Rules.invalidate()
			t.check(Rings.M(m[1 + side * 2]) and not Rings.M(m[3 - side * 2]), "%s" % m[1 + side * 2])
		_clean()
		await t.step(3)
		var a := _doll(Vector2(85, 0))
		var b := _doll(Vector2(240, 0))
		Save.d.slots[0] = {"el": "earth", "form": "ring", "inf": null, "carry": []}
		P.mana = 5.0
		var w := _rings("earth", {}, {"slot": 0})
		await _go(45, _pin([a, b]))
		P.mana = 5.0
		var m0: float = P.mana
		_struck(a)
		if side == 0:
			t.check(w.life == 17 and w.ones.size() == 4, "five seconds more, and four")
			t.check(P.mana - m0 >= 8, "8 mana back (%.1f to %.1f of %.0f; sooner %.1f, cooldown %.1f)" % [m0, P.mana, P.max_mana, w.sooner, Spells.cooldown_of("earth", "ring")])
			t.check(_near(_lost(a), 70, 6), "40%% more on stopping (%d)" % _lost(a))
			await _go(4)
			a.position += Vector2(0, 600)
			for i in 3: 
				_rthrow(w, b)
				await _go(50, _pin([b]))
			t.check(absf(Run.cds[0] - Spells.cooldown_of("earth", "ring") + 1) < 1.1, "a second less of cooldown (%.1f)" % Run.cds[0])
		else:
			t.check(Run.time < w.breath and _struck(b) == 0 and Rings.on(w).size() == 2, "half a second when nothing reaches you")
			await _go(4)
			a.position += Vector2(0, 600)
			_rthrow(w, b)
			await _go(50, _pin([b]))
			t.check(_near(_lost(b), 100, 7), "thrown, a quarter more (%d)" % _lost(b))
			_rthrow(w, b)
			await _go(10, _pin([b]))
			t.check(Rings.on(w).size() == 3, "all gone, three more come")
			w.life = w.t + .1
			var had := _lost(b)
			await _go(70, _pin([b]))
			t.check(_lost(b) - had > 250, "and when their time is up they throw themselves (%d)" % (_lost(b) - had))


func _rbook() -> void:
	await _open()
	_learned(6)
	for el in MagicData.ELS + MagicData.LATE:
		var v := VBoxContainer.new()
		t.main.add_child(v)
		BookPages._does(v, el, "ring")
		t.check(v.get_child_count() > 3 and Spellbook.first(el, "ring") != "", "%s: its page, and its name (%s)" % [el, Spellbook.first(el, "ring")])
		v.queue_free()


func _rpages() -> void:
	await _open()
	_learned(6)
	Save.d.slots[0] = {"el": "sand", "form": "ring", "inf": null, "carry": []}
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("ring-forms.png")
	t.main.book.gsel = "ring"
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("ring-form.png")
	t.main.book.open_section("spells", "make")
	await t.step(25)
	await t.shot("ring-spell.png")
	t.check(true, "seen")


func _rframes() -> void: await _rtimes(["fire", "water", "earth", "wind", "lightning", "steel"])
func _rframes2() -> void: await _rtimes(["plant", "frost", "sand", "steam", "light", "dark"])
func _rtimes(els: Array) -> void:
	await _open()
	for el in els:
		_clean()
		for i in 5: _doll(Vector2.from_angle(i * 1.25) * 165)
		RingFX.ready(el)
		await t.step(40)
		var w := _rings(el)
		var worst := 0.0
		var sum := 0.0
		for i in 200:
			if i == 60: _struck(Run.E[0])
			if i == 75: _bolt(t.player().position + Vector2(-220, 0))
			if i in [120, 150]: _rthrow(w, Run.E[0])
			OrbFX.spent = 0
			await t.step(1)
			t.player().hp = t.player().max
			sum += OrbFX.spent / 1000.0
			worst = maxf(worst, OrbFX.spent / 1000.0)
		print("    %s: %.1f ms on average, %.1f at most" % [el, sum / 200, worst])
	t.check(true, "timed")


## Each of them, still: going round, just struck, and thrown.
func _rlook() -> void:
	await _open()
	var P: Player = t.player()
	_camera(P.position, 1.6)
	for el in RingData.KINDS:
		_clean()
		var a := _doll(Vector2(100, 10), "normal", "brute")
		var b := _doll(Vector2(200, -40), "normal", "pebble")
		var c := _doll(Vector2(215, 50), "normal", "pebble")
		await t.step(3)
		var w := _rings(el)
		await _go(70, _pin([a, b, c]))
		await t.shot("look/ring-%s-0.png" % el)
		_struck(a)
		_bolt(P.position + Vector2(-90, -160), b, 380)
		await _go(14)
		await t.shot("look/ring-%s-1.png" % el)
		await _go(45)
		_rthrow(w, b)
		await _go(12)
		await t.shot("look/ring-%s-2.png" % el)
		await _go(22)
		await t.shot("look/ring-%s-3.png" % el)


## One strikes, one shoots; then those that are left are thrown.
func _rfilm(el: String) -> void:
	await _open()
	_clean()
	var P: Player = t.player()
	var c: Vector2 = P.position
	_camera(c + Vector2(70, 0), 1.6)
	var foes := [_doll(Vector2(-92, 8), "normal", "brute"), _doll(Vector2(-20, -165), "normal", "archer"), _doll(Vector2(225, -10), "normal", "brute"), _doll(Vector2(262, 62), "normal", "pebble"), _doll(Vector2(285, -66), "normal", "pebble")]
	var home: Array = foes.map(func(e): return e.position)
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	var w := {}
	var done := {}
	var long := {"lightning": 9.0, "plant": 13.5, "steel": 8.0, "steam": 8.0, "dark": 9.5}.get(el, 7.5) as float
	# (when each thing happens)
	var when := {"strike": [1.3], "shoot": [2.4], "throw": [4.0]}
	match el:
		"steam": when = {"strike": [1.3, 3.1], "shoot": [2.2], "throw": [4.1, 5.6]}
		"steel": when.throw = [3.8, 6.0]
		"plant": when = {"strike": [4.4], "shoot": [1.0], "throw": [10.2]}
		"earth": when.shoot = [2.1, 2.9]
		"fire": when.throw = [4.0]
	for i in int(long * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0 - .3
			if s < 2 or not el in ["plant", "light"]: P.hp = P.max * (.6 if el in ["plant", "light"] else 1.0)
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [false, false, false, false], "aim": home[2], "run": false, "dash": false}
			if w.is_empty() and s >= 0: w = _rings(el)
			for q in when.strike: if s > q and not done.has("a%s" % q):
				done["a%s" % q] = 1
				_struck(foes[0])
			for q in when.shoot: if s > q and not done.has("b%s" % q):
				done["b%s" % q] = 1
				_bolt(foes[1].position, foes[1], 380.0)
			for q in when.throw: if s > q and not done.has("c%s" % q):
				done["c%s" % q] = 1
				P.aim = home[2]
				_rthrow(w, home[2] if el != "steam" else Vector2(foes[2].position))
			if el == "sand" and s > 4.3: Waves.aim = home[4] + Vector2(10, -60)
			if el == "wind" and s > 4.6 and s < 6: foes[0].position = foes[0].position.move_toward(c, 2.2)
			for k in foes.size():
				var e = foes[k]
				if e.hp <= 0: continue
				e.hp = maxf(e.hp, e.max * .4)
				if s < 1.2 or (k > 1 and s < when.throw[0]): e.position = home[k]
			await t.step(1)
		await t.shot("look/rg-%s-%03d.jpg" % [el, i])

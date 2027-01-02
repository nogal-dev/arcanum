extends "res://tests/waves.gd"
## The twelve barriers (v0.214, Barriers, BarrierFX): node tools/godot/test.mjs barriers <part>
## gcount: three blows, a volley, a master's; then one element each; gpress: opened by its key, from inside and from outside; gwalls: nobody gets in; grunes, gmiles; gbook;
## gframes: how long a frame takes; solo-<element>: that one alone, from close, for a video.
const BASE := 100.0 / .875      # (so that a normal hit takes 100)
const GPARTS := ["gcount", "gbolts", "gfire", "gwater", "gearth", "gwind", "glightning", "gsteel", "gplant", "gfrost", "gsand", "gsteam", "glight", "gdark", "gpress", "gwalls", "grunes", "grunes2", "grunes3", "grunes4", "gmiles", "gbook", "gpages", "gframes", "gframes2"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _gfilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in GPARTS)
	for part in GPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	for k in Save.d.picks.keys(): if k.begins_with("barrier"): Save.d.picks.erase(k)
	for f in ["barrier"]:
		if not Save.d.seen.has(f): Save.d.seen.append(f)
		Save.d.xp[f] = Rules.xp_for_level(f, 3)
	Rules.invalidate()
	# (open ground all round: the barriers go every way)
	var z: Zone = t.main.world.zone
	var spot := Vector2.ZERO
	var here: Vector2 = t.player().position
	for i in 3000:
		var p := here + Vector2.from_angle(i * 2.4) * sqrt(i) * 40
		var ok := true
		for r: float in [0.0, 90.0, 180.0, 270.0, 340.0]:
			for k in 16:
				var q := p + Vector2.from_angle(k * TAU / 16) * r
				if z.bad_step(q, 16, 0, false) or z.blocks_magic(q, 8, 0) or Heights.level(z, q) != Heights.level(z, p): ok = false; break
			if not ok: break
		if ok:
			spot = p
			break
	t.check(spot != Vector2.ZERO, "open ground all round")
	t.player().position = spot
	await t.step(4)
	_clean()


func _clean() -> void:
	super()
	Barriers.wipe()
	Run.BARRIERS.clear()
	Run.PR.clear()
	Run.TE.clear()
	Run.SHADES.clear()
	Run.FLAMES.clear()
	Shields.ice.clear()
	t.player().ride = {}
	for e in Run.E: for k in ["buried", "under", "mired", "paced", "darkened"]: if e.has_meta(k): e.remove_meta(k)


func _raise(el: String, mods := {}, more := {}) -> Dictionary:
	var P: Player = t.player()
	Waves.aim = P.position + Vector2(300, 0)
	return Barriers.raise(el, P.position, BASE, mods if not mods.is_empty() else _plain(), more)


## Somebody strikes you from where they stand.
func _struck(e, dmg := 10.0, form := "strike") -> float:
	var P: Player = t.player()
	var was: float = P.hp
	Combat.hit_player(dmg, "", form, {"x": e.x, "y": e.y, "by": e, "who": e.def.id, "kind": "line", "dmg": dmg})
	return was - P.hp


func _bolt(from: Vector2, e = null, v := 300.0) -> Dictionary:
	var P: Player = t.player()
	var d := from.direction_to(P.position) * v
	var p := Spells.proj({"team": "enemy", "x": from.x, "y": from.y, "vx": d.x, "vy": d.y, "life": 3.0, "el": "fire", "form": "orb", "dmg": 10.0, "r": 7.0, "child": true})
	if e != null: p.by = e
	p.who = "pebble"
	Run.PR.append(p)
	return p


## It opens, and for n frames what is left of it goes on.
func _opens(w: Dictionary, n := 120, f = null) -> void:
	Barriers.open(w)
	await _go(n, f)


func _gcount() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(150, 0))
	var b := _doll(Vector2(-150, 20))
	var w := _raise("steel")
	await _go(40)
	var lost := _struck(a)
	t.check(lost == 0 and w.n == 1, "a blow doesn't reach you, and counts (%d, %d)" % [lost, w.n])
	_struck(a)
	t.check(w.n == 1, "a second one from the same hand at once is the same blow")
	await _go(20)
	_struck(a)
	t.check(w.n == 2 and Barriers.shut(w), "a moment later it is another")
	_struck(b)
	t.check(w.n == 3 and Barriers.shut(w), "the third is still stopped")
	t.check(_struck(a) == 0 and w.n == 3, "and so is what comes meanwhile")
	await _go(25)
	t.check(not Barriers.shut(w), "and then it opens by itself")
	_clean()
	w = _raise("sand")
	await _go(int(BarrierData.LASTS * 60) - 8)
	t.check(Barriers.shut(w), "it stands five seconds")
	await _go(12)
	t.check(not Barriers.shut(w) and w.n == 0, "and opens when its time is up")
	_clean()
	await t.step(2)
	var boss := _doll(Vector2(170, 0), "boss")
	w = _raise("frost")
	await _go(40)
	lost = _struck(boss, boss.dmg * 1.6)
	t.check(lost == 0 and not Barriers.shut(w) and w.n == 3, "a master's great blow opens it at once, whole, and doesn't reach you")
	_clean()
	await t.step(2)
	a = _doll(Vector2(150, 0))
	w = _raise("steam")
	await _go(40)
	P.position += Vector2(300, 0)
	t.check(_struck(a) > 0, "away from it nothing covers you")
	P.position -= Vector2(300, 0)
	var q := _raise("light")
	t.check(Barriers.shut(q), "(and with one, another rises)")


func _gbolts() -> void:
	await _open()
	var P: Player = t.player()
	for el in BarrierData.KINDS:
		_clean()
		await t.step(2)
		P.hp = P.max
		var w := _raise(el)
		await _go(40)
		var hp: float = P.hp
		_bolt(P.position + Vector2(260, 30))
		await _go(70)
		t.check(P.hp >= P.max - .01, "%s: a bolt doesn't get to you" % el)
		t.check(w.n == 1, "%s: and it counts (%d)" % [el, w.n])
	_clean()
	_bolt(P.position + Vector2(260, 30))
	for i in 70:
		await t.step(1)
	t.check(P.hp < P.max, "(without one, it does)")
	P.hp = P.max
	_raise("wind")
	await _go(40)
	var near := _doll(Vector2(60, 0))
	t.check(_struck(near) > 0, "wind has no wall: a blade inside is a blade")
	t.check(_struck(near, 10, "lance") == 0, "but a spell falls")


func _gfire() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(112, 0))
	var l := [_doll(Vector2(0, 150)), _doll(Vector2(-185, 0)), _doll(Vector2(0, -110))]
	var far := _doll(Vector2(-300, 90))
	var w := _raise("fire")
	await _go(75, _pin([near] + l))
	t.check(_near(_lost(near), 30, 12) or _near(_lost(near), 60, 14), "whoever leans on it takes 30 a second (%d)" % _lost(near))
	var was := _lost(near)
	_struck(l[2])
	var had := l.map(_lost)
	await _opens(w, 130, _pin([near, far] + l))
	for i in 3: t.check(_lost(l[i]) - had[i] >= 120 and _lost(l[i]) - had[i] < 200, "one blow stopped: 130 and burning, wherever they are (%d)" % (_lost(l[i]) - had[i]))
	t.check(_lost(far) == 0, "not beyond four squares")
	await _go(120)
	t.check(Run.BARRIERS.is_empty(), "and nothing is left")


func _gwater() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var near := _doll(Vector2(120, 0))
	var out := _doll(Vector2(0, 185))
	near.cd = 9
	out.cd = 9
	var w := _raise("water")
	await _go(75, _pin([near, out]))
	t.check(_lost(near) >= 18 and _lost(near) <= 40, "25 a second to whoever is close (%d)" % _lost(near))
	t.check(out.cd < 8.2 and near.cd > out.cd + .2, "whose arm is numb (%.2f, %.2f)" % [near.cd, out.cd])
	var a := _lost(out)
	await _opens(w, 30)
	t.check(_near(_lost(out) - a, 40, 8) and out.position.distance_to(P.position) < 120, "it pulls them in, 40 (%d, %d)" % [_lost(out) - a, out.position.distance_to(P.position)])
	await _go(60)
	t.check(_lost(out) - a >= 82 and out.position.distance_to(P.position) > 190, "and throws them out, 50 (%d, %d)" % [_lost(out) - a, out.position.distance_to(P.position)])


func _gearth() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var from: Vector2 = P.position
	var ahead := _doll(Vector2(200, 20))
	var side := _doll(Vector2(150, 170))
	var w := _raise("earth")
	await _go(40, _pin([ahead, side]))
	for i in 5:
		_struck(ahead)
		await _go(16, _pin([ahead, side]))
	t.check(Barriers.shut(w) and w.n == 3, "it takes however many blows they give it (%d)" % w.n)
	Save.d.slots[0] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
	Run.cds[0] = 0.0
	Spells.cast_slot(0, P.x + 200, P.y)
	t.check(Run.PR.is_empty(), "you can't cast in there")
	await _opens(w, 33, _pin([ahead, side]))
	t.check(Barriers.riding(), "it gets up with you on top")
	var covered := true
	for i in 105:
		P.hp = P.max
		if i == 40: covered = _struck(side) == 0
		await t.step(1)
	t.check(covered, "and still covers you")
	await t.step(8)
	print("    it walked %d of 288, stopped: %s, at %s" % [w.s.went, w.s.get("bumped", false), w.c])
	t.check(P.position.x - from.x > 250 and not Barriers.riding(), "six squares toward your aim (%d)" % (P.position.x - from.x))
	t.check(_near(_lost(ahead), 190, 25), "trampling: 100 and 30 a blow (%d)" % _lost(ahead))
	t.check(absf(ahead.y - from.y) > 60, "and out of the way (%d)" % (ahead.y - from.y))
	t.check(_lost(side) == 0, "not those to the side")


func _gwind() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(200, 0))
	var b := _doll(Vector2(-60, 190))
	var w := _raise("wind")
	await _go(40, _pin([a, b]))
	var inn := _doll(Vector2(50, 0))
	inn.cd = .05
	inn.atk_idx = 0
	await _go(5)
	t.check(inn.position.distance_to(P.position) < 70, "it doesn't push them out")
	t.check(Combat.speed_factor(inn, true) < .6, "inside they go at half the pace (%.2f)" % Combat.speed_factor(inn, true))
	t.check(inn.cd >= .1, "and can't cast")
	await _opens(w, 34)
	t.check(a.position.distance_to(P.position) < 90 and b.position.distance_to(P.position) < 90, "all of them to the middle (%d, %d)" % [a.position.distance_to(P.position), b.position.distance_to(P.position)])
	t.check(_lost(a) > 50 and a.has_meta("crashed"), "60, and they crash (%d)" % _lost(a))


func _glightning() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(120, 0))
	var l := [_doll(Vector2(0, 180)), _doll(Vector2(-150, -60))]
	var w := _raise("lightning")
	await _go(75, _pin([near] + l))
	t.check(_lost(near) >= 20 and _lost(near) <= 50, "30 a second to whoever is close (%d)" % _lost(near))
	_struck(l[0])
	_struck(l[1])
	var was := ([near] + l).map(_lost)
	await _opens(w, 27, _pin([near] + l))
	var first := range(3).map(func(i): return _lost(([near] + l)[i]) - was[i])
	t.check(first.all(func(x): return x >= 55 and x <= 130), "60 to all (%s)" % [first])
	await _go(60, _pin([near] + l))
	var all := 0.0
	for i in 3: all += _lost(([near] + l)[i]) - was[i]
	t.check(all >= 285 and all < 380, "and one bolt of 60 for each of the two blows (%d)" % all)


func _gsteel() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(125, 0))
	var by := _doll(Vector2(135, 36))
	var far := _doll(Vector2(0, 230))
	var w := _raise("steel")
	await _go(40, _pin([near, by, far]))
	_struck(near)
	t.check(near.stun > .3 and by.stun > .3 and far.stun <= 0, "whoever strikes it is stunned, and those beside them (%.2f, %.2f)" % [near.stun, by.stun])
	await _opens(w, 50, _pin([near, by, far]))
	t.check(_near(_lost(far), 110, 10) and far.stun > .5, "it tolls: 80 and 30, and a second stunned, at five squares (%d, %.2f)" % [_lost(far), far.stun])


func _gplant() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var near := _doll(Vector2(140, 0))
	var w := _raise("plant")
	await _go(40, _pin([near]))
	P.hp = P.max * .5
	for i in 60: await t.step(1)
	t.check(absf(P.hp / P.max - .53) < .012, "3%% a second inside (%.3f)" % (P.hp / P.max))
	await _opens(w, 80)
	t.check(_near(_lost(near), 80, 12) and near.position.distance_to(P.position) > 190, "swept two squares away, 80 (%d, %d)" % [_lost(near), near.position.distance_to(P.position)])
	near.position = P.position + Vector2(100, 30)
	var had := _lost(near)
	await _go(180, _pin([near]))
	t.check(_near(_lost(near) - had, 120, 45), "and it goes on striking: 40 a second (%d)" % (_lost(near) - had))
	near.position = P.position + Vector2(20, 0)
	await _go(20)
	t.check(near.position.distance_to(P.position) > BarrierData.KINDS.plant.trunk, "nobody gets inside the trunk")
	await _go(260)
	t.check(Run.BARRIERS.is_empty(), "six seconds, and it is gone")


func _gfrost() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var near := _doll(Vector2(130, 0))
	var far := _doll(Vector2(-280, 20))
	var w := _raise("frost")
	await _go(40)
	_struck(near)
	await _go(30)
	t.check(_near(_lost(near), 40, 8) and near.position.distance_to(P.position) > 150, "a block back: 40 and a step away (%d, %d)" % [_lost(near), near.position.distance_to(P.position)])
	_struck(far)
	await _go(45, _pin([far]))
	t.check(_near(_lost(far), 40, 8), "and from afar too (%d)" % _lost(far))
	t.check(Barriers.gone(w).size() == 2, "two blocks are missing")
	var a := _lost(near)
	var b := _lost(far)
	await _opens(w, 110, _pin([near, far]))
	t.check(_near(_lost(near) - a, 120, 20) and _near(_lost(far) - b, 120, 20), "two blocks each, 60 and 60 (%d, %d)" % [_lost(near) - a, _lost(far) - b])
	t.check(not Shields.ice.is_empty(), "and the ground is ice")
	await _go(130)
	t.check(Shields.ice.is_empty(), "for three seconds")


func _gsand() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(130, 0))
	var other := _doll(Vector2(0, -170))
	var w := _raise("sand")
	await _go(40, _pin([near, other]))
	_struck(near)
	t.check(Lances.buried(near) and w.s.towers.size() == 1, "down to their knees, and a tower")
	await _go(20, _pin([near, other]))
	_struck(near)
	t.check(w.s.towers.size() == 2 and absf(w.s.towers[1].a - w.s.towers[0].a) > .7, "two on the same side, next to one another")
	await _opens(w, 24, _pin([near, other]))
	t.check(_near(_lost(other), 70, 10) and _near(_lost(near), 70, 10), "70 to all (%d, %d)" % [_lost(near), _lost(other)])
	await _go(30, _pin([near, other]))
	t.check(_near(_lost(near), 110, 12) and near.stun > .1, "and the tower on whoever raised it: 40 and buried (%d, %.2f)" % [_lost(near), near.stun])
	t.check(_near(_lost(other), 70, 10), "and on nobody else")


func _gsteam() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var near := _doll(Vector2(130, 0))
	var l := [_doll(Vector2(0, 220)), _doll(Vector2(-200, 40))]
	var w := _raise("steam")
	await _go(40)
	_struck(near)
	await _go(25)
	t.check(near.position.distance_to(P.position) > 155, "they bounce off it (%d)" % near.position.distance_to(P.position))
	await _opens(w, 40, _pin([near] + l))
	t.check(P.position.distance_to(w.c) < 5, "you stay")
	var seen := []
	for i in 140:
		if seen.is_empty() or seen[-1][0] != w.s.left: seen.append([w.s.left, w.s.to - P.position, w.s.on != null, w.s.takes])
		for k in 3: ([near] + l)[k].position = P.position + [Vector2(190, 0), Vector2(0, 220), Vector2(-200, 40)][k]
		await t.step(1)
	var a3: Vector2 = l[0].position
	print("    sees %s, far %s, near %s, runs %s" % [Waves._sees(w, a3, l[1].position), a3.distance_to(l[1].position), Barriers._nearest(a3, 432, 6).size(), BarrierData.KINDS.steam.seeks])
	print("    touched %s, left %s, where %s" % [w.s.had, w.s.left, ([near] + l).map(func(e): return e.position - P.position)])
	for e in [near] + l: t.check(_lost(e) >= 65 and _lost(e) < 260, "70 to each, and 25 each further touch (%d)" % _lost(e))
	await _go(100)
	t.check(Run.BARRIERS.is_empty(), "and it goes flat and is gone")
	_clean()
	await t.step(2)
	var one := _doll(Vector2(150, 0))
	w = _raise("steam")
	await _go(40, _pin([one]))
	await _opens(w, 200, _pin([one]))
	print("    steam, one alone: %d" % _lost(one))
	t.check(_lost(one) >= 65 and _lost(one) < 240, "one alone (%d)" % _lost(one))


func _glight() -> void:
	await _open()
	_clean()
	await t.step(3)
	var l := [_doll(Vector2(150, 0)), _doll(Vector2(0, 170)), _doll(Vector2(-150, 0)), _doll(Vector2(0, -180))]
	var w := _raise("light")
	await _go(40, _pin(l))
	_struck(l[0], 60)
	var lost := l.map(func(e): return e.max - e.hp)
	t.check(lost.filter(func(x): return x > 0).size() == 3, "three rays, to three (%s)" % [lost])
	var sum := 0.0
	for x in lost: sum += x
	t.check(absf(sum - 30) < 12, "half of what you would have taken, among them (%.1f of 60)" % sum)
	var was := l.map(_lost)
	await _opens(w, 40, _pin(l))
	for i in 4: t.check(_near(_lost(l[i]) - was[i], 110, 14), "a ray each: 80 and 30 (%d)" % (_lost(l[i]) - was[i]))
	t.check(Run.FLAMES.size() == 4, "and a flame at their feet (%d)" % Run.FLAMES.size())


func _gdark() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var l := [_doll(Vector2(150, 0)), _doll(Vector2(0, 170))]
	var w := _raise("dark")
	await _go(40, _pin(l))
	t.check(_struck(l[0]) == 0 and Umbra.dark(l[0]) == 1, "the blow goes through, and their shadow darkens")
	Barriers.open(w)
	P.hp = P.max * .5
	for i in 240:
		for e in l: e.position = e.position
		await t.step(1)
	for e in l: t.check(_near(_lost(e), 60, 10), "60 in three seconds (%d)" % _lost(e))
	t.check(absf(P.hp / P.max - .56) < .012, "and 3%% for each of them, with one blow (%.3f)" % (P.hp / P.max))
	t.check(Umbra.dark(l[1]) == 1, "theirs darkens too")


func _gpress() -> void:
	await _open()
	_learned(6)
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var W = t.main.world
	Save.d.slots[0] = {"el": "steel", "form": "barrier", "inf": null, "carry": []}
	Save.d.slots[1] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
	for i in 2: Run.cds[i] = 0.0
	print("    mana %s of %s, it costs %s" % [P.mana, P.max_mana, MagicData.FORM_BASE.barrier.mana])
	P.max_mana = 200.0
	P.mana = 200.0
	t.check(Rules.unlocked("barrier"), "(the barrier can be cast)")
	var press := func(down: Array, n: int, move := Vector2.ZERO):
		for i in n:
			W.test_input = {"move": move, "slots": down, "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
			await t.step(1)
	await press.call([false, false, false, false], 4)
	await press.call([true, false, false, false], 30)
	t.check(Run.BARRIERS.size() == 1 and Barriers.shut(Run.BARRIERS[0]), "its key raises it, and held down it stays shut")
	t.check(absf(Run.cds[0] - Spells.cooldown_of("steel", "barrier") + .5) < .1, "its cooldown runs from the cast (%.1f)" % Run.cds[0])
	await press.call([false, true, false, false], 4)
	t.check(not Run.PR.is_empty(), "from inside you can cast")
	await press.call([false, false, false, false], 55, Vector2(1, 0))
	t.check(P.position.distance_to(Run.BARRIERS[0].c) > 110 and Barriers.shut(Run.BARRIERS[0]), "you can walk out, and it stays there (%d)" % P.position.distance_to(Run.BARRIERS[0].c))
	await press.call([true, false, false, false], 3)
	t.check(not Barriers.shut(Run.BARRIERS[0]), "and its key opens it from where you are")
	W.test_input = {}


func _gwalls() -> void:
	await _open()
	var P: Player = t.player()
	for el in BarrierData.KINDS:
		_clean()
		await t.step(2)
		var a := _doll(Vector2(40, 10))
		var b := _doll(Vector2(200, 0))
		var w := _raise(el)
		for i in 90:
			P.hp = P.max
			b.position += b.position.direction_to(P.position) * 1.6
			await t.step(1)
		var da := a.position.distance_to(w.c)
		var db := b.position.distance_to(w.c)
		if el == "wind": t.check(db < 90, "wind: in they come (%d)" % db)
		else: t.check(da >= 96 and db >= 96, "%s: nobody is in there, nor gets in (%d, %d)" % [el, da, db])


func _grunes() -> void:
	await _open()
	var P: Player = t.player()
	var W := Vector2(300, 0)
	for r in ["distance", "step", "gemini", "trail", "resonance", "seeking"]:
		_clean()
		await t.step(3)
		Run.ZN.clear()
		var m := _runed2(r)
		Waves.aim = P.position + W
		var e := _doll(Vector2(260, 0))
		Barriers.cast("steel" if r != "seeking" else "light", BASE, m, P.position + W)
		await _go(40, _pin([e]) if r == "seeking" else null)
		var w: Dictionary = Run.BARRIERS[0]
		match r:
			"distance": t.check(absf(w.c.x - P.x - 300) < 2 and e.position.distance_to(w.c) >= 96, "distance: where you aim, and they are out of it (%d, %d)" % [w.c.x - P.x, e.position.distance_to(w.c)])
			"gemini": t.check(Run.BARRIERS.size() == 2 and absf(w.base - BASE * .6) < .01, "gemini: two, at 60%")
			"step":
				var c: Vector2 = w.c
				P.position += Vector2(-200, 0)
				Barriers.open(w)
				await _go(4)
				t.check(P.position.distance_to(c) < 20, "step: back to where it stood (%d)" % P.position.distance_to(c))
				P.position = c
				Spells.step_cd = 0.0
			"trail":
				Barriers.open(w)
				t.check(Run.ZN.size() == 1, "trail: its element where it stood (%d)" % Run.ZN.size())
			"resonance":
				Barriers.open(w)
				await _go(75)
				t.check(Run.BARRIERS.any(func(o): return o.has("echo") and Barriers.shut(o) and absf(o.base - BASE * .5) < .01), "resonance: it rises again, at half")
			"seeking":
				Barriers.open(w)
				await _go(50, _pin([e]))
				t.check(_near(_lost(e), 80, 10), "seeking: half as far again (%d)" % _lost(e))


func _runed2(r: String) -> Dictionary:
	var m := _plain()
	m.runes = [r]
	return m


## All of them, with every rune, from start to end: nothing breaks.
func _grunes2() -> void: await _runed_all(0)
func _grunes3() -> void: await _runed_all(4)
func _grunes4() -> void: await _runed_all(8)
func _runed_all(from: int) -> void:
	await _open()
	var P: Player = t.player()
	for el in BarrierData.KINDS.keys().slice(from, from + 4):
		for r in ["distance", "resonance", "gemini", "trail", "step", "seeking"]:
			_clean()
			for i in 4: _doll(Vector2.from_angle(i * 1.5) * 170)
			await t.step(1)
			Barriers.cast(el, BASE, _runed2(r), P.position + Vector2(200, 30))
			await _go(25)
			for e in Run.E: _struck(e)
			await _go(40)
			for w in Run.BARRIERS: Barriers.open(w)
			await _go(70)
	t.check(true, "all of them, with each rune")


func _gmiles() -> void:
	await _open()
	var P: Player = t.player()
	_learned(31)
	var W = t.main.world
	for side in 2:
		for m in Magic.def("barrier").miles: Save.d.picks["barrier:m%d" % m[0]] = side
		Rules.invalidate()
		for m in Magic.def("barrier").miles:
			Save.d.xp.barrier = Rules.xp_for_level("barrier", m[0])
			Rules.invalidate()
			t.check(Barriers.M(m[1 + side * 2]) and not Barriers.M(m[3 - side * 2]), "%s" % m[1 + side * 2])
		_clean()
		await t.step(3)
		var e := _doll(Vector2(150, 0))
		P.hp = P.max
		Save.d.slots[0] = {"el": "steel", "form": "barrier", "inf": null, "carry": []}
		Run.cds[0] = 10.0
		P.mana = 10.0
		var w := _raise("steel", {}, {"slot": 0})
		await _go(40, _pin([e]))
		# (by now they have them all but the last, which is only the one chosen)
		if side == 0:
			t.check(w.life == 7 and w.n == 1 and Barriers.most() == 4, "two seconds more, one blow stored, and four it stands")
			P.mana = 10.0
			var m0: float = P.mana
			for i in 30:
				e.position = P.position + Vector2(150, 0)
				await t.step(1)
			t.check(absf((P.mana - m0) / (P.mana_back() * .5) - 2) < .25, "mana twice as fast (%.2f)" % ((P.mana - m0) / (P.mana_back() * .5)))
		else:
			var was: float = Run.cds[0]
			_struck(e)
			t.check(absf(was - Run.cds[0] - 1.5) < .1, "a blow takes a second and a half off (%.2f)" % (was - Run.cds[0]))
			t.check(e.stun > .6, "and stuns half as long again (%.2f)" % e.stun)
		var had := _lost(e)
		await _opens(w, 40, _pin([e]))
		t.check(_near(_lost(e) - had, 137.5, 9), "opening: %d" % (_lost(e) - had))
		had = _lost(e)
		await _go(60, _pin([e]))
		t.check(_near(_lost(e) - had, 55 if side == 0 else 0, 7), "and half a second later: %d" % (_lost(e) - had))
		_clean()
		await t.step(2)
		Barriers._last = -99
		Run.fight = 5.0
		P.hp = P.max * .2
		await t.step(3)
		t.check(Run.BARRIERS.is_empty() == (side == 0), "badly hurt, it rises by itself only with Last wall")


func _gbook() -> void:
	await _open()
	_learned(6)
	for el in MagicData.ELS + MagicData.LATE:
		var v := VBoxContainer.new()
		t.main.add_child(v)
		BookPages._does(v, el, "barrier")
		t.check(v.get_child_count() > 3 and Spellbook.first(el, "barrier") != "", "%s: its page, and its name (%s)" % [el, Spellbook.first(el, "barrier")])
		v.queue_free()


## The pages as they are seen: the forms, this one's own, and a spell of it.
func _gpages() -> void:
	await _open()
	_learned(6)
	Save.d.slots[0] = {"el": "sand", "form": "barrier", "inf": null, "carry": []}
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("barrier-forms.png")
	t.main.book.gsel = "barrier"
	t.main.book.open_section("spells", "fo")
	await t.step(25)
	await t.shot("barrier-form.png")
	t.main.book.open_section("spells", "make")
	await t.step(25)
	await t.shot("barrier-spell.png")
	t.check(true, "seen")


func _gframes() -> void: await _times(["fire", "water", "earth", "wind", "lightning", "steel"])
func _gframes2() -> void: await _times(["plant", "frost", "sand", "steam", "light", "dark"])
func _times(els: Array) -> void:
	await _open()
	for el in els:
		_clean()
		for i in 5: _doll(Vector2.from_angle(i * 1.25) * 165)
		BarrierFX.ready(el)
		await t.step(40)
		var w := _raise(el)
		var worst := 0.0
		var sum := 0.0
		var n := 0
		for i in 200:
			if i == 60: for e in Run.E: _struck(e)
			if i == 70 and Barriers.shut(w): Barriers.open(w)
			OrbFX.spent = 0
			await t.step(1)
			t.player().hp = t.player().max
			sum += OrbFX.spent / 1000.0
			worst = maxf(worst, OrbFX.spent / 1000.0)
			n += 1
		print("    %s: %.1f ms on average, %.1f at most" % [el, sum / n, worst])
	t.check(true, "timed")


## The same five round it each time: one strikes, one shoots, one comes down from above; then it opens.
func _gfilm(el: String) -> void:
	await _open()
	_clean()
	var P: Player = t.player()
	var c: Vector2 = P.position
	var cam := _camera(c, 1.75 if el != "earth" else 1.5)
	var foes := []
	for q in [["brute", 2.78, 2.85], ["archer", -.27, 3.95], ["pebble", 1.98, 2.85], ["pebble", .82, 3.0], ["hawk", -1.9, 2.75]]: foes.append(_doll(Vector2.from_angle(q[1]) * q[2] * 48, "normal", q[0]))
	if el == "earth": for i in 4: foes[i + 1].position = c + [Vector2(260, -18), Vector2(180, 40), Vector2(330, 30), Vector2(-30, -140)][i]
	var home: Array = foes.map(func(e): return e.position)
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	var w := {}
	var opened := -1.0
	var struck := {}
	for i in int((3.9 + minf(BarrierData.KINDS[el].end, 4.6) + (2.4 if el in ["earth", "steam"] else 0.0)) * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0 - .3
			P.hp = P.max * (.5 if el in ["plant", "dark"] and s < .1 else 1.0) if not el in ["plant", "dark"] or s < .1 else P.hp
			var go := Vector2.ZERO
			if el == "fire" and s > 1.9 and s < 2.3: go = Vector2(.5, 0)
			if el == "wind" and s > 2.75 and s < 3.9: go = Vector2(.1, 1)
			if el == "plant" and s > 5.2 and s < 5.9: go = Vector2(.8, -.3)
			t.main.world.test_input = {"move": go, "slots": [false, false, false, false], "aim": P.position + Vector2(300, 0), "run": false, "dash": false}
			if w.is_empty() and s >= 0: w = _raise(el)
			if s > .95 and not struck.has(0):
				struck[0] = 1
				_struck(foes[0])
			if s > 1.25 and not struck.has(1):
				struck[1] = 1
				_bolt(foes[1].position, foes[1], 380.0)
			if s > 2.5 and not struck.has(2) and el != "wind":
				struck[2] = 1
				_struck(foes[4])
			if el == "wind" and s > .9 and s < 2.9: foes[0].position = home[0].move_toward(c, minf(70, (s - .9) * 45))
			if s > 3.35 and not struck.has(3):
				struck[3] = 1
				Barriers.open(w)
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				e.hp = 99999.0
				if s < 3.3 and not (el == "wind" and k == 0) and not (el in ["frost", "steam"] and struck.has(0)): e.position = home[k]
				elif el in ["fire", "lightning", "steel", "sand", "light", "dark", "steam", "frost"] and e.position.distance_to(home[k]) < 50: e.position = home[k] if el != "frost" else e.position
			cam.global_position = c + (Vector2(0, 0) if el != "earth" else Vector2(130, 0))
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		await _snap(el, i)


func _snap(el: String, i: int) -> void:
	await RenderingServer.frame_post_draw
	var im: Image = t.get_viewport().get_texture().get_image()
	im.save_jpg("res://../test/look/barrier-%s-%03d.jpg" % [el, i], .9)

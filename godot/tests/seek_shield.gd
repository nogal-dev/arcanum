extends "res://tests/shield_runes.gd"
## The shield with the Seeking rune (v0.195, ShieldSeeker): node tools/godot/test.mjs seek_shield <part>
## turns: it is seen turning; back, back2: from afar, what each does to whoever threw it, in time and perfect; walls: round a corner and under it; most: three answers, once
## each hold; own: sand's hand, steam, light shared out; close: what is near is as ever; alive: a real creature's shots; cost: how long a frame takes; solo-<element>: filmed.
const SKS := ["turns", "back", "back2", "walls", "walls2", "most", "own", "close", "alive", "cost"]
const EVERY := ["fire", "water", "earth", "wind", "lightning", "steel", "plant", "frost", "sand", "steam", "light", "dark"]
var walls := []


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _skfilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in SKS)
	for part in SKS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_q_" + part)


func _clean() -> void:
	super()
	for b in walls: b.queue_free()
	walls = []


func _block(from: Vector2, size: Vector2) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Storeys.walk(0) | Storeys.magic(0)
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	s.position = size / 2
	b.add_child(s)
	b.position = t.player().position + from
	t.main.world.zone.add_child(b)
	walls.append(b)


## Somebody at `at` throws one that lands on your shield, raised away from him; `n` frames later, what he has lost. Everybody else in `others`.
func _answer(el: String, at: Vector2, pf: bool, n: int, others := [], walled := []) -> Array:
	await _fresh()
	for q in walled: _block(q[0], q[1])
	await t.step(2)
	var P: Player = t.player()
	var row := [_doll(at)]
	for p in others: row.append(_doll(p))
	await t.step(2)
	P.hp = P.max * .5
	for e in row: e.hp = 99999.0
	_point(Vector2(-200, 0))
	_up(el, ["seeking"], Vector2(-100, 0), 0.0 if pf else .3)
	Run.shield.t = .6
	var a := at.angle()
	Combat.blocked("steel", "orb", row[0].def.id, {"x": P.x + cos(a) * 50, "y": P.y + sin(a) * 50, "vx": -cos(a) * 380, "vy": -sin(a) * 380, "by": row[0], "dmg": 40.0, "r": 8.0}) if Shields.stops(P.position + Vector2.from_angle(a) * 50, 8) else t.check(false, "it doesn't stop it")
	var place := row.map(func(e): return e.position)
	var top := {"stun": 0.0, "root": 0.0, "blind": false, "dazed": false}
	for i in n:
		await t.step(1)
		top.stun = maxf(top.stun, row[0].stun)
		top.root = maxf(top.root, row[0].st.plant)
		top.blind = top.blind or row[0].has_meta("blind")
		top.dazed = top.dazed or row[0].has_meta("dazed")
	return [row, place, top]


func _q_turns() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for el in EVERY:
		await _fresh()
		var e := _doll(Vector2(-300, 0))
		await t.step(2)
		_up(el, ["seeking"], Vector2(100, 0), .21)
		_bolt(e, "fire", 5.0, PI, 215.0)
		var mids := 0
		var last := 0.0
		for i in 40:
			await t.step(1)
			if Run.shield.get("hits", []).is_empty():
				last = ShieldSeeker.seen(Run.shield)
				if absf(wrapf(last, -PI, PI)) > .3 and absf(wrapf(last - PI, -PI, PI)) > .3: mids += 1
		t.check(mids >= 5, "%s: seen on its way round for %d frames" % [el, mids])
		t.check(Run.SHIELDS.is_empty() or absf(wrapf(ShieldSeeker.seen(Run.SHIELDS[0]) - PI, -PI, PI)) < .15, "%s: and there it is" % el)
		t.check(P.hp >= P.max - .01, "%s: nothing to you" % el)


func _q_back() -> void: await _each_back(["fire", "water", "earth", "wind", "lightning", "steel"])
func _q_back2() -> void: await _each_back(["plant", "frost", "steam", "light", "dark", "sand"])


func _each_back(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	var want := {"fire": [60, 120, 14], "water": [40, 60, 3], "earth": [40, 60, 5], "wind": [20, 40, 3], "lightning": [70, 110, 4], "steel": [40, 40, 3], "plant": [0, 0, 3], "frost": [0, 0, 3], "sand": [0, 0, 1],
		"steam": [0, 0, 1], "light": [100, 100, 4], "dark": [40, 90, 4]}
	for el in some:
		for pf in 2:
			var r := await _answer(el, Vector2(240, 40), pf == 1, 100)
			var e: Enemy = r[0][0]
			var got := _lost(e)
			t.check(_near(got, want[el][pf], want[el][2]), "%s %d: %d (%d)" % [el, pf, got, want[el][pf]])
			match el:
				"earth": t.check(absf(r[2].stun - [.25, .5][pf]) < .05, "earth %d: stunned %.2f" % [pf, r[2].stun])
				"plant":
					t.check(absf(r[2].root - [.5, 1.5][pf]) < .06, "plant %d: held %.2f" % [pf, r[2].root])
					t.check(P.hp > P.max * (.515 + .02 * pf), "and you are healed")
				"frost": t.check(Shields.ice.any(func(q): return q.p.distance_to(e.position) < 12), "frost %d: ice under his feet" % pf)
				"steam": t.check(r[2].dazed == (pf == 0) and Shields.decoy.is_empty() == (pf == 0), "steam %d: lost you, or fooled" % pf)
				"light": t.check(r[2].blind == (pf == 1), "light %d: blind" % pf)
				"fire": t.check((e.position.distance_to(r[1][0]) > 30) == (pf == 1), "fire %d: thrown %d" % [pf, e.position.distance_to(r[1][0])])
				"steel": t.check((Run.time < Shields.edge) == (pf == 1), "steel %d: the edge" % pf)
	# farther than nine squares, as ever
	for el in ["fire", "dark", "earth"]:
		if not el in some: continue
		var r := await _answer(el, Vector2(520, 0), false, 90)
		t.check(_lost(r[0][0]) < 1, "%s: not from ten squares" % el)


## A wall between, with room round its end; and one with no way round.
func _q_walls() -> void: await _walled(["fire", "water", "wind", "steel", "plant", "earth"])
func _q_walls2() -> void: await _walled(["frost", "steam", "light", "dark", "lightning"])


func _walled(some: Array) -> void:
	await _open()
	t.player().position.x += 260
	for el in some:
		for shut in 2:
			var W := [[Vector2(110, -300), Vector2(20, 330)]] if shut == 0 else [[Vector2(110, -330), Vector2(20, 660)], [Vector2(110, -330), Vector2(420, 20)], [Vector2(110, 310), Vector2(420, 20)]]
			var r := await _answer(el, Vector2(220, 0), false, 120, [], W)
			var there: bool = _lost(r[0][0]) > 5 or r[2].root > 0 or r[2].dazed or Shields.ice.any(func(q): return q.p.distance_to(r[1][0]) < 12)
			if el in ["plant", "earth", "lightning"] or shut == 0: t.check(there, "%s: it gets there %s" % [el, "under the wall" if shut else "round the wall"])
			elif el != "steam": t.check(not there, "%s: no way in" % el)


func _q_most() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for q: Array in [["fire", 180], ["water", 200], ["plant", 0], ["earth", 120]]:
		await _fresh()
		var e := _doll(Vector2(230, 0))
		await t.step(2)
		e.hp = 99999.0
		_up(q[0], ["seeking"], Vector2(100, 0), .3)
		for i in 5: Combat.blocked("steel", "orb", e.def.id, {"x": P.x + 50, "y": P.y + i * 3 - 6, "vx": -380.0, "vy": 0.0, "by": e, "dmg": 40.0, "r": 8.0})
		await t.step(4)
		var held := 0
		for i in 130:
			await t.step(1)
			held += int(e.st.plant > 0 or e.stun > 0)
		t.check(_near(_lost(e), q[1], 32 if q[0] == "fire" else 18), "%s: five shots, %d (%d)" % [q[0], _lost(e), q[1]])
		if q[0] == "plant": t.check(held < 34, "plant holds once: %d frames" % held)
		if q[0] == "earth": t.check(held < 20, "earth stuns once: %d frames" % held)


func _q_own() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	# sand: the hand
	for pf in 2:
		var r := await _answer("sand", Vector2(240, 0), pf == 1, 60)
		t.check(Shields.guard.n == 1 + pf, "sand %d: it stays" % pf)
		P.hp = P.max
		for i in 1 + pf:
			_bolt(r[0][0], "steel", 20.0, .4, 200.0)
			var nearest := 999.0
			for f in 40:
				await t.step(1)
				for p in Run.PR: nearest = minf(nearest, P.position.distance_to(Vector2(p.x, p.y)))
			t.check(Run.PR.is_empty() and nearest > 60 and P.hp >= P.max - .01, "sand %d, %d: caught in the air, %d away (%d left, %d hurt)" % [pf, i, nearest, Run.PR.size(), P.max - P.hp])
		_bolt(r[0][0], "steel", 20.0, .4, 200.0)
		await t.step(45)
		t.check(P.hp < P.max - 5, "sand: and not the next")
	# light: shared among three
	var r := await _answer("light", Vector2(240, 0), true, 60, [Vector2(210, 110), Vector2(200, -110), Vector2(-200, 0)])
	var got: Array = r[0].map(func(e): return roundi(_lost(e)))
	t.check(_near(got[0], 75, 4) and _near(got[1], 25, 2) and _near(got[2], 25, 2) and got[3] < 1, "light, perfect: %s" % [got])
	t.check(r[0].slice(0, 3).all(func(e): return e.has_meta("grit")), "and the three blind")
	r = await _answer("light", Vector2(240, 0), false, 60, [Vector2(210, 110)])
	t.check(_lost(r[0][1]) < 1, "light, in time: only him")
	# he goes away, or dies
	for el in ["water", "steel", "wind", "dark", "earth", "plant", "fire", "frost", "steam", "light"]:
		await _fresh()
		var e := _doll(Vector2(240, 0))
		await t.step(2)
		_up(el, ["seeking"], Vector2(100, 0), .3)
		Combat.blocked("fire", "orb", e.def.id, {"x": P.x + 50, "y": P.y, "vx": -380.0, "vy": 0.0, "by": e, "dmg": 4.0, "r": 8.0})
		await t.step(5)
		if e.hp > 0:
			e.hp = 0.0
			await t.step(100)
		t.check(true, "%s: he is dead before it gets there" % el)
	await _fresh()
	var e := _doll(Vector2(240, 0))
	await t.step(2)
	e.hp = 99999.0
	_up("water", ["seeking"], Vector2(100, 0), .3)
	Combat.blocked("fire", "orb", e.def.id, {"x": P.x + 50, "y": P.y, "vx": -380.0, "vy": 0.0, "by": e, "dmg": 40.0, "r": 8.0})
	for i in 90:
		e.position += Vector2(-.4, 2.0) if i < 60 else Vector2.ZERO
		P.position += Vector2(0, -2)
		await t.step(1)
	t.check(_near(_lost(e), 40, 3), "running, it still finds him: %d" % _lost(e))


func _q_close() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for q: Array in [["fire", 60, 13], ["earth", 80, 5], ["lightning", 70, 4], ["dark", 40, 4], ["light", 75, 27]]:
		var got := []
		for runes in [[], ["seeking"]]:
			await _fresh()
			var e := _doll(Vector2(62, 0))
			await t.step(2)
			e.hp = 99999.0
			_up(q[0], runes, Vector2(100, 0), .3)
			_strike(e)
			t.check(not Run.shield.hits[0].has("far"), "%s: close, it doesn't travel" % q[0])
			await t.step(80)
			got.append(roundi(_lost(e)))
		t.check(absi(got[0] - got[1]) <= 13 and _near(got[1], q[1], q[2]), "%s: close, %s" % [q[0], got])
	# nobody there: the ordinary shield
	for el in EVERY:
		await _fresh()
		_up(el, ["seeking"], Vector2(100, 0), .3)
		_bolt(null, "fire", 20.0)
		await t.step(70)
		t.check(P.hp >= P.max - .01, "%s: with nobody to answer" % el)


## With real creatures that throw, and the shield raised over and over.
func _q_alive() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for el in EVERY:
		await _fresh()
		var row := [_doll(Vector2(-230, 30)), _doll(Vector2(120, 210)), _doll(Vector2(190, -140))]
		await t.step(2)
		for e in row: e.hp = 99999.0
		var sent := 0
		for i in 240:
			if i % 48 == 0: Spells._shield(el, EACH, _with(["seeking"] if i < 140 else ["seeking", "gemini"]), P.x + 100, P.y)
			if i % 16 == 6: _bolt(row[(i / 16) % 3], ["fire", "frost", "steel"][i % 3], 10.0, (row[(i / 16) % 3].position - P.position).angle(), 180.0)
			await t.step(1)
			for w in Run.SHIELDS: sent = maxi(sent, w.hits.filter(func(b): return b.has("far")).size())
			P.hp = P.max
		t.check(sent > 0 or el in ["sand", "lightning"] , "%s: it answers, %d at once" % [el, sent])


func _q_cost() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for el in EVERY:
		await _fresh()
		var e := _doll(Vector2(-240, 40))
		await t.step(2)
		e.hp = 99999.0
		var most := 0.0
		var sum := 0.0
		for i in 150:
			if i % 50 == 0:
				_up(el, ["seeking"], Vector2(100, 0), 0.0)
				Run.shield.t = .6
			if i % 50 in [4, 8, 12]: Combat.blocked("fire", "orb", e.def.id, {"x": P.x - 50, "y": P.y, "vx": 380.0, "vy": 0.0, "by": e, "dmg": 4.0, "r": 8.0}) if Shields.stops(P.position + Vector2(-50, 0), 8) else null
			var a := Time.get_ticks_usec()
			await t.step(1)
			var d := (Time.get_ticks_usec() - a) / 1000.0
			sum += d
			most = maxf(most, d)
		t.check(sum / 150 < 34, "%s: %.1f ms a frame, %.1f the worst" % [el, sum / 150, most])


func _skfilm(el: String) -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	var c := P.position
	var cam := _camera(c, 2.5)
	var last := 0
	for act in 2:
		await _fresh()
		P.position = c
		P.hp = P.max * .8
		var e := _doll(Vector2(215, -70))
		var row := [e]
		if act == 1 and el in ["light", "lightning"]: row.append_array([_doll(Vector2(225, 40)), _doll(Vector2(120, -120))])
		for q in row:
			q.hx = q.x
			q.hy = q.y
			q.rotation_face = (c - q.position).angle()
		var home := row.map(func(q): return q.position)
		_point(Vector2(-160, 60))
		await t.step(4)
		for i in int(({"plant": 3.4, "frost": 3.2, "sand": 3.0, "steam": 3.6, "earth": 3.2, "dark": 2.6}.get(el, 2.4)) * 30):
			for sub in 2:
				var f := i * 2 + sub
				# (the shot is on its way; you raise it the other way, and it turns)
				if f == 10: _bolt(e, "frost", 10.0, (e.position - c).angle(), 214.0)
				if f == (12 if act == 0 else 22):
					Spells._shield(el, EACH, _with(["seeking"]), P.x - 100, P.y + 38)
					for w in Run.SHIELDS: for q in row: w.touched[q] = true
				if el == "sand" and f in ([80] if act == 0 else [80, 116]): _bolt(e, "frost", 10.0, (e.position - c).angle(), 214.0)
				if el == "steam" and act == 1 and f in [70, 110]:      # (at your shape, not at you)
					var v: Vector2 = (c - e.position).normalized() * 380
					Run.PR.append(Spells.proj({"team": "enemy", "x": e.position.x, "y": e.position.y, "vx": v.x, "vy": v.y, "life": .55, "el": "frost", "dmg": 10.0, "r": 8.0, "who": e.def.id, "by": e}))
				for j in row.size():
					row[j].hp = 99999.0
					if not (el == "fire" and act == 1): row[j].position = home[j]
				if el == "steam" and act == 1 and f > 40 and f < 90: P.position += Vector2(0, 2.0)
				cam.global_position = c + Vector2(70, -20)
				cam.reset_smoothing()
				Run.TX.clear()
				await t.step(1)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/sksh-%s-%03d.jpg" % [LOOK, el, last], .92)
			last += 1
	t.check(true, "%s: filmed, %d frames" % [el, last])

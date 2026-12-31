extends "res://tests/shields.gd"
## The shield with each rune (v0.189, docs/runas-formas.md): node tools/godot/test.mjs shield_runes <part>
## solo-<rune>-<element>: filmed, from close.
const RPARTS := ["rinv", "rseek", "rfar", "rfar2", "recho", "rtrail", "rstep", "rtwin", "rall", "rall2", "rbar", "rbook", "rfast"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _rfilm(a.get_slice("-", 1), a.get_slice("-", 2))
			return
	var only := args.filter(func(a): return a in RPARTS)
	for part in RPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _with(runes: Array) -> Dictionary:
	var m := _plain()
	m.runes = runes
	return m


## Raised toward `to` (from you), at that age.
func _up(el: String, runes: Array, to := Vector2(100, 0), age := .3, echo := false) -> Dictionary:
	var P: Player = t.player()
	Spells._shield(el, EACH, _with(runes), P.x + to.x, P.y + to.y, echo)
	Run.shield.age = age
	for w in Run.SHIELDS:
		w.age = age
		for e in Run.E: w.touched[e] = true
	return Run.shield


func _fresh() -> void:
	_clean()
	await t.step(2)
	Spells.step_cd = 0.0
	Run.TE = []
	Run.WV = []
	Run.ZN = []
	t.player().hp = t.player().max


## A blow of its own, with its warning, that lands at once.
func _lands(e: Enemy, form := "strike") -> void:
	var a := {"form": form, "range": e.position.distance_to(t.player().position) + 20, "el": "" if form == "strike" else "fire", "cd": 2.0}
	var had := [Run.TE.size(), Run.PR.size(), Run.WV.size()]
	Creatures.attack(e, a, t.player())
	var lists := [Run.TE, Run.PR, Run.WV]
	for i in 3: for k in range(had[i], lists[i].size()): lists[i][k].merge({"by": e, "who": e.def.id}, true)
	for q in Run.TE: q.t = 0.0


func _rinv() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		await _fresh()
		_up(el, ["inversion"], Vector2(100, 0), 0.0)
		var n := 0
		while Run.shield.t > 0 and n < 200:
			await t.step(1)
			n += 1
		var want: float = RuneData.FLIP_SHIELD[el][0]
		t.check(absf(n / 60.0 - want) < .05, "%s: up %.2f s (%.2f)" % [el, n / 60.0, want])
		Save.d.runes = {"can": true, "have": ["inversion"], "unread": [], "on": {el + ":shield": ["inversion"]}, "chests": []}
		var back := Spells.cooldown_of(el, "shield")
		Save.d.runes.on = {}
		var plain := Spells.cooldown_of(el, "shield")
		t.check(absf(back / plain - RuneData.FLIP_SHIELD[el][1] / 2) < .01, "%s: back in %.2f s of %.2f" % [el, back, plain])


func _rseek() -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 260
	for way: Vector2 in [Vector2(-60, 0), Vector2(0, 60), Vector2(-50, -50)]:
		await _fresh()
		var e := _doll(way)
		await t.step(2)
		for q in [e]: q.hp = 99999.0
		_up("fire", ["seeking"])
		_lands(e)
		await t.step(10)
		t.check(P.hp >= P.max - .01 and Run.shield.hits.size() == 1, "from %s, stopped" % way)
		t.check(absf(wrapf(Run.shield.ang - way.angle(), -PI, PI)) < .3, "and it has turned that way")
		await t.step(14)
		t.check(_near(_lost(e), 60, 13), "with what it does: %d" % _lost(e))
	# without the rune, behind you, it isn't
	await _fresh()
	var e := _doll(Vector2(-60, 0))
	await t.step(2)
	_up("fire", [])
	_lands(e)
	await t.step(4)
	t.check(P.hp < P.max, "without it, your back is bare")
	# what it sends back
	for q: Array in [["water", 60], ["steel", 40], ["wind", 40]]:
		await _fresh()
		e = _doll(Vector2(-190, 50))
		await t.step(2)
		e.hp = 99999.0
		_up(q[0], ["seeking"], Vector2(100, 0), -.6 if q[0] != "water" else .0)
		if q[0] != "steel": Run.shield.age = -.6
		_bolt(e, "fire", 40.0, (e.position - P.position).angle())
		await t.step(150)
		t.check(_near(_lost(e), q[1], 9), "%s: back to whoever threw it, behind your aim: %d" % [q[0], _lost(e)])
		t.check(P.hp >= P.max - .01, "%s: and nothing to you" % q[0])


func _rfar() -> void: await _far_each(["fire", "water", "earth", "wind", "lightning", "steel"])
func _rfar2() -> void:
	await _far_each(["plant", "frost", "sand", "steam", "light", "dark"])
	var P: Player = t.player()
	# waves and shots, as they leave; it doesn't cover you
	for form in ["orb", "wave", "lance", "nova"]:
		await _fresh()
		var e := _doll(Vector2(250, 0))
		await t.step(2)
		e.hp = 99999.0
		_up("steel", ["distance"], Vector2(250, 0))
		_lands(e, form)
		await t.step(4)
		t.check(Run.shield.hits.size() == 1 and Run.PR.is_empty() and Run.WV.is_empty(), "%s: stopped as it leaves" % form)
		await t.step(60)
		t.check(P.hp >= P.max - .01, "%s: and it never reaches you" % form)
	await _fresh()
	var e := _doll(Vector2(250, 0))
	var by := _doll(Vector2(60, 0))
	await t.step(2)
	_up("steel", ["distance"], Vector2(250, 0))
	_lands(by)
	await t.step(4)
	t.check(P.hp < P.max, "whoever is beside you strikes you")
	# with nobody there, it stands where you aim and stops what crosses it
	await _fresh()
	_up("steel", ["distance"], Vector2(200, 0), .3)
	t.check(Shields.o(Run.shield).distance_to(P.position + Vector2(156, 0)) < 3, "nobody there: where you aim")
	_bolt(null, "fire", 20.0, 0.0, 290.0)
	await t.step(20)
	t.check(Run.shield.hits.size() == 1, "and it stops what crosses it")


func _far_each(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	for el in some:
		await _fresh()
		var e := _doll(Vector2(280, 0))
		await t.step(2)
		e.hp = 99999.0
		P.hp = P.max * .5
		_up(el, ["distance"], Vector2(270, 10))
		t.check(is_same(Run.shield.get("foe"), e) and Shields.o(Run.shield).x < e.x - 44, "%s: right before him" % el)
		var at := e.position
		_lands(e)
		await t.step(12)
		t.check(Run.shield.has("hits") and Run.SHIELDS.size() == 1 and Run.SHIELDS[0].hits.size() == 1 and Run.SHIELDS[0].hits[0].near, "%s: stopped there" % el)
		var frost := Combat.speed_factor(e, true)
		var held: float = e.st.plant
		await t.step(18)
		var got := _lost(e)
		t.check(P.hp >= P.max * .5 - .01, "%s: nothing to you" % el)
		match el:
			"fire": t.check(_near(got, 60, 13), "fire: %d" % got)
			"lightning": t.check(_near(got, 70, 4), "lightning: %d" % got)
			"dark": t.check(_near(got, 40, 4), "dark: %d" % got)
			"earth": t.check(_near(got, 80, 4) and e.stun > 0, "earth: %d" % got)
			"light": t.check(got >= 50, "light: %d" % got)
			"water": t.check(e.position.x > at.x + 20, "water: pushed %d" % (e.position.x - at.x))
			"wind": t.check(e.position.distance_to(at) > 30, "wind: he goes round it")
			"plant": t.check(held > .2, "plant: held")
			"frost": t.check(frost < .6, "frost: slowed")
			"steam": t.check(e.has_meta("dazed"), "steam: lost")
			"sand":
				t.check(is_same(Shields.guard.get("foe"), e), "sand: it stays round him")
				await t.step(20)
				_lands(e)
				await t.step(3)
				t.check(P.hp >= P.max * .5 - .01 and Shields.guard.n == 0, "and stops one more of his")
				_lands(e)
				await t.step(3)
				t.check(P.hp < P.max * .5, "and not the next")
		await t.step(60)


func _recho() -> void:
	await _open()
	var P: Player = t.player()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	await _fresh()
	Save.d.runes = {"can": true, "have": ["resonance"], "unread": [], "on": {"fire:shield": ["resonance"]}, "chests": []}
	Save.d.slots[0] = {"el": "fire", "form": "shield", "inf": null, "carry": []}
	Save.d.slots[1] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	P.mana = P.max_mana
	Spells.cast_slot(0, P.x + 100, P.y)
	t.check(Run.SHIELDS.size() == 1, "one, now")
	await t.step(55)
	t.check(Shields.ups().is_empty(), "down")
	var had := Shields.ups().size()
	await t.step(9)
	t.check(had == 0 and Shields.ups().size() == 1 and Run.shield.t <= 0, "and up again by itself")
	Spells.cast_slot(1, P.x + 100, P.y)
	t.check(Run.PR.size() > 0, "while you cast")
	await t.step(60)
	# half, and never perfect
	for w: Array in [["fire", 30], ["earth", 40], ["lightning", 35], ["dark", 20]]:
		await _fresh()
		var e := _doll(Vector2(62, 0))
		await t.step(2)
		e.hp = 99999.0
		_up(w[0], [], Vector2(100, 0), .0, true)
		_lands(e)
		await t.step(40)
		t.check(_near(_lost(e), w[1], 7), "%s: half, %d" % [w[0], _lost(e)])
		t.check(P.hp >= P.max - .01, "%s: stopped" % w[0])


func _rtrail() -> void:
	await _open()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		await _fresh()
		var e := _doll(Vector2(62, 0))
		var kind: String = RuneData.TRAIL[el]
		await t.step(2)
		e.hp = 99999.0
		_up(el, ["trail"])
		t.check(Run.ZN.is_empty(), "%s: nothing for raising it" % el)
		_lands(e)
		await t.step(2)
		var at := e.position
		if el == "light": t.check(Run.FLAMES.size() == 2, "light: a flame there too (%d)" % Run.FLAMES.size())
		elif kind == "gust": t.check(Run.SU.any(func(s): return Vector2(s.x, s.y).distance_to(at) < 30), "wind: a whirl at his feet")
		else: t.check(Run.ZN.size() == 1 and Run.ZN[0].kind == kind and Vector2(Run.ZN[0].x, Run.ZN[0].y).distance_to(at) < 30, "%s: %s at his feet" % [el, kind])
		Run.SU = []
		if el == "dark":
			await t.step(10)
			for i in 140:
				e.position = Vector2(Run.ZN[0].x, Run.ZN[0].y)
				await t.step(1)
			t.check(Umbra.risen(e), "dark: the claw and two seconds in it, three blows: his shadow rises")
		if el == "earth":
			_clean()
			e = _doll(Vector2(260, 0))
			var n := _doll(Vector2(320, 0))
			Spells.trail("earth", _with(["trail"]), P.x + 90, P.y)
			await t.step(2)
			e.position = Vector2(Run.ZN[0].x, Run.ZN[0].y)
			e.stun = 0.0
			await t.step(2)
			t.check(e.stun > .3 and n.stun <= 0, "earth: whoever steps on them trips")
			await t.step(50)
			t.check(e.stun <= 0, "once")
	await _fresh()
	var far := _doll(Vector2(330, 0))
	await t.step(2)
	_up("fire", ["trail"], Vector2(100, 0), -.3)
	_bolt(far, "frost", 5.0)
	await t.step(12)
	t.check(Run.ZN.size() == 1 and absf(Run.ZN[0].x - P.x - 60) < 8, "a shot: where it stops")


func _rstep() -> void:
	await _open()
	var P: Player = t.player()
	var home := P.position
	for far in [62.0, 330.0]:
		await _fresh()
		P.position = home
		var e := _doll(Vector2(far, 0))
		await t.step(2)
		e.hp = 99999.0
		_up("fire", ["step"])
		if far < 100: _lands(e)
		else: _bolt(e, "frost", 5.0)
		await t.step(24)
		t.check(P.x > e.x + e.r and P.position.distance_to(e.position) < e.r + 90, "from %d: behind him (%d past)" % [far, P.x - e.x])
		t.check(Shields.o(Run.SHIELDS[0]).distance_to(home) < 2 and Run.shield.t <= 0, "the shield stays there and drops")
		if far < 100: t.check(_near(_lost(e), 60, 13), "and does what it does: %d" % _lost(e))
		var was := P.position
		_up("fire", ["step"], e.position - P.position)
		_lands(e)
		await t.step(12)
		t.check(P.position.distance_to(was) < 3, "not again so soon")
	await _fresh()
	P.position = home
	_doll(Vector2(62, 0))
	_up("fire", ["step"])
	await t.step(50)
	t.check(P.position.distance_to(home) < 1, "with nothing stopped, nowhere")


func _rtwin() -> void:
	await _open()
	var P: Player = t.player()
	for w: Array in [["fire", 36], ["earth", 48], ["lightning", 42], ["dark", 24]]:
		await _fresh()
		var a := _doll(Vector2(62, 0))
		var b := _doll(Vector2(-62, 0))
		await t.step(2)
		for q in [a, b]: q.hp = 99999.0
		_up(w[0], ["gemini"])
		t.check(Shields.ups().size() == 2, "%s: two" % w[0])
		_lands(a)
		_lands(b)
		await t.step(40)
		t.check(P.hp >= P.max - .01, "%s: both stop it" % w[0])
		t.check(_near(_lost(a), w[1], 8) and _near(_lost(b), w[1], 8), "%s: at 60 %%, %d and %d" % [w[0], _lost(a), _lost(b)])
	# with Distance, two of them
	await _fresh()
	var a := _doll(Vector2(250, -60))
	var b := _doll(Vector2(250, 90))
	await t.step(2)
	_up("steel", ["gemini", "distance"], Vector2(250, -60))
	t.check(Shields.ups().size() == 2 and is_same(Shields.ups()[0].foe, a) and is_same(Shields.ups()[1].foe, b), "with Distance, one before each of two")
	_lands(a)
	_lands(b)
	await t.step(6)
	t.check(P.hp >= P.max - .01, "and neither gets to you")


## Every element with every rune, struck and shot at, in time and perfect: nothing breaks and nothing is left.
func _rall() -> void: await _withall(["fire", "water", "earth", "wind", "lightning", "steel"])
func _rall2() -> void: await _withall(["plant", "frost", "sand", "steam", "light", "dark"])
func _withall(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	var home := P.position
	for el in some:
		var ok := true
		for runes: Array in [["seeking", "trail", "step"], ["distance", "gemini", "trail"], ["inversion", "gemini", "step"], ["distance", "step", "seeking"]]:
			for age in [.0, .3]:
				await _fresh()
				P.position = home
				var e := _doll(Vector2(64, 0))
				var f := _doll(Vector2(-280, 0))
				_up(el, runes, Vector2(64, 0), age)
				_lands(e)
				_bolt(f, "frost", 3.0, PI)
				await t.step(45)
				ok = ok and is_finite(P.x) and is_finite(e.x) and is_finite(f.x)
				for q in [e, f]: if is_instance_valid(q) and q.position != q.position: ok = false
		await t.step(150)
		t.check(ok and Run.SHIELDS.is_empty(), "%s: with all of them (%d left)" % [el, Run.SHIELDS.size()])


## From the bar, with a real creature.
func _rbar() -> void:
	await _open()
	var P: Player = t.player()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	for r in RuneData.ORDER:
		await _fresh()
		var foe := _foe("pebble", Vector2(150, 0), "normal")
		foe.aggro = true
		Save.d.slots[0] = {"el": "steel", "form": "shield", "inf": null, "carry": []}
		Save.d.runes = {"can": true, "have": RuneData.ORDER.duplicate(), "unread": [], "on": {}, "chests": []}
		t.check(Runes.inscribe("steel", "shield", r), "%s: it can be inscribed" % r)
		var stopped := 0
		for i in 420:
			P.hp = P.max
			P.mana = P.max_mana
			foe.hp = maxf(foe.hp, 500)
			Run.cds[0] = 0.0
			var close := Run.PR.any(func(p): return p.team == "enemy" and Vector2(p.x, p.y).distance_to(P.position) < 110) if r != "distance" else Run.time - foe.cast_at > 1.0
			var to := foe.position if r != "seeking" else P.position * 2 - foe.position
			_point(to - P.position)
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [close, false, false, false], "aim": to}
			await t.step(1)
			for w in Run.SHIELDS: stopped = maxi(stopped, w.hits.size())
			if stopped > 0 and i > 150: break
		t.main.world.test_input = {}
		t.check(stopped > 0, "%s, from the bar: a real stone stopped" % r)
		foe.hp = 0


func _rbook() -> void:
	await _open()
	for id in Magic.ALL_IDS:
		Save.d.xp[id] = 999999
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	Rules.invalidate()
	for id in RuneData.ORDER:
		t.check(Runes.fits(id, "shield") and TranslationServer.translate(RuneData.ON.shield[id]) != RuneData.ON.shield[id], "%s: %s" % [id, Runes.says(id, "earth", "shield")])
	Spellbook.make("earth", "shield")
	Save.d.runes = {"can": true, "have": RuneData.ORDER.duplicate(), "unread": [], "on": {"earth:shield": ["inversion", "distance"]}, "chests": []}
	Save.d.slots[0] = {"el": "earth", "form": "shield", "inf": null, "carry": []}
	var b: Book = t.main.book
	b.open_section("spells")
	await t.step(30)
	await t.shot("shield-runes-book.png")


func _rfast() -> void:
	await _open()
	for q: Array in [["stones", "earth"], ["gloom", "dark"]]:
		await _fresh()
		for i in 3: Spells.trail(q[1], _with(["trail"]), t.player().x + 100 + 60 * i, t.player().y)
		var from := Time.get_ticks_usec()
		await t.step(40)
		print("   %s: %.1f ms a frame in all" % [q[0], (Time.get_ticks_usec() - from) / 40000.0])
		await t.shot("shield-%s.png" % q[0])


# ---- filmed: in time, and perfect

func _rfilm(rune: String, el: String) -> void:
	await _open()
	var P: Player = t.player()
	P.position.x += 230
	var c := P.position
	var cam := _camera(c, 2.4 if rune != "distance" else 2.1)
	var last := 0
	for act in 2:
		_clean()
		await _fresh()
		P.position = c
		P.hp = P.max * .8
		var shot: bool = rune in ["step", "seeking"] and act == 1
		var e := _doll(Vector2(230, 0) if shot or rune == "distance" else Vector2(64, 0))
		var others := []
		if rune == "gemini": others.append(_doll(Vector2(-64, 0)))
		if rune == "seeking": e.position = c + (Vector2(-62, 20) if act == 0 else Vector2(-190, -80))
		e.rotation_face = (c - e.position).angle()
		e.hx = e.x
		e.hy = e.y
		_point(e.position - c if rune != "seeking" else Vector2(200, 0))
		await t.step(4)
		var strikes: Array = [34] if act == 0 else [18]
		if rune == "inversion": strikes = [int(RuneData.FLIP_SHIELD[el][0] * 60)] if act == 0 else [18]
		if rune == "resonance": strikes = [34, 14 + 60 + 20]
		for i in int((3.4 if rune in ["resonance", "trail"] or el == "sand" else 2.6) * 30):
			for sub in 2:
				var f := i * 2 + sub
				if f == 14:
					var to: Vector2 = e.position - c if rune != "seeking" else Vector2(100, 0)
					Spells._shield(el, EACH, _with([rune]), P.x + to.x, P.y + to.y)
				if f == 74 and rune == "resonance": Spells._shield(el, EACH, _with([rune]), P.x + 100, P.y, true)
				if f == 14 and shot: _bolt(e, "frost", 10.0, (e.position - c).angle(), 170.0)
				if f in strikes and not shot:
					_lands(e)
					for q in others: _lands(q)
				for q in [e] + others: q.hp = 99999.0
				if rune == "resonance" and f > 50 and f < 74: P.position += Vector2(0, 1.6)
				cam.global_position = c + (Vector2(70, 0) if not rune in ["seeking", "gemini"] else Vector2(-20, 0) if rune == "seeking" else Vector2.ZERO)
				if rune == "distance": cam.global_position = c + Vector2(140, 0)
				cam.reset_smoothing()
				Run.TX.clear()
				await t.step(1)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/srune-%s-%s-%03d.jpg" % [LOOK, rune, el, last], .92)
			last += 1
	t.check(true, "%s %s: filmed, %d frames" % [rune, el, last])

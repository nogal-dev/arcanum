extends "res://tests/orbits.gd"
## The twelve orbits with the Seeking rune (v0.188, OrbitSeeker, OrbitSeekFX): node tools/godot/test.mjs seek_orbit <part>
## qeach: what each does a second to one the ring doesn't get to, beside what a plain one does to one it does; qown: what is its own, element by element;
## qrules: whoever hasn't noticed you, too far, behind a wall; qrunes: with others; qbar: from the bar; qcost; solo-<element>: that one alone, from close, for a video.
const QPARTS := ["qeach", "qeach2", "qeach3", "qeach4", "qone", "qtwo", "qthree", "qrules", "qrules2", "qrunes", "qbar", "qcost", "qcost2"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _qfilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in QPARTS)
	for part in QPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _m(more := []) -> Dictionary:
	var m := _plain()
	m.runes = ["seeking"] + more
	return m


func _ready_with(some: Array) -> Array:
	_clean()
	await t.step(3)
	var row := []
	for v in some: row.append(_doll(v))
	await t.step(2)
	return row


func _rate(el: String, at: Vector2, m: Dictionary) -> float:
	var row: Array = await _ready_with([at])
	var pin := _pin(row)
	await _turn(el, 240, pin, m)
	var was := _lost(row[0])
	await _turn(el, 360, pin, m)
	return (_lost(row[0]) - was) / 6.0


func _qeach() -> void: await _rates(["fire", "water", "earth"])
func _qeach2() -> void: await _rates(["wind", "lightning", "steel"])
func _qeach3() -> void: await _rates(["plant", "frost", "sand"])
func _qeach4() -> void: await _rates(["steam", "light", "dark"])
func _rates(some: Array) -> void:
	await _open()
	var want := {"fire": 100, "water": 45, "earth": 60, "wind": 30, "lightning": 75, "steel": 35, "plant": 50, "frost": 60, "sand": 50, "steam": 35, "light": 50, "dark": 45}
	for el in some:
		var off := Vector2(130, -30) if el != "sand" else Vector2(165, -30)
		var got: float = await _rate(el, off, _m())
		var none: float = await _rate(el, off, _plain())
		print("    %-10s %.0f a second; without the rune, %.0f" % [el, got, none])
		t.check(absf(got - want[el]) < want[el] * .35 + 3, "%s: about %d (%.0f)" % [el, want[el], got])
		if not el in ["lightning", "steam"]: t.check(none < 3, "%s: the plain ring doesn't get there (%.0f)" % [el, none])


func _qone() -> void:
	await _open()
	var P: Player = t.player()
	# fire: it feeds there too, up to eight, and they come home
	var row: Array = await _ready_with([Vector2(130, 0)])
	var w := await _turn("fire", 420, _pin(row), _m())
	t.check(w.s.balls.filter(func(b): return b.gone < 0).size() == 8, "fire: each blow adds a ball, up to eight")
	row[0].position += Vector2(900, 0)
	await _turn("fire", 110, null, _m())
	t.check(not w.s.balls.any(func(b): return b.has("on")), "fire: with nobody there they are all back in the ring")
	# water: it brings him in, and the next tide goes for another
	row = await _ready_with([Vector2(128, 0), Vector2(-150, 0)])
	w = await _turn("water", 100, null, _m())
	t.check(w.s.bend.on == row[0] and w.s.bend.k > .9, "water: the bend goes out to the nearest")
	var had: float = row[0].position.distance_to(P.position)
	await _turn("water", 135, null, _m())
	t.check(row[0].position.distance_to(P.position) < had - 18, "water: and as the tide falls it brings them in (%d, %d)" % [had, row[0].position.distance_to(P.position)])
	await _turn("water", 90, null, _m())
	t.check(w.s.bend.on == row[1], "water: the next tide goes for the other")
	# earth: a lap is as long, and it goes out and in
	row = await _ready_with([Vector2(145, 0)])
	await _turn("earth", 60, _pin(row), _m())
	var r := []
	var laps := [0]
	var before := [0.0]
	await _turn("earth", 270, func(i):
		_pin(row).call(i)
		var s: Dictionary = ch.orbit.s
		r.append(OrbitSeeker.sling(ch.orbit, s.th[0]))
		if before[0] > 0 and angle_difference(before[0], 2.0) > 0 and angle_difference(s.th[0], 2.0) <= 0 and absf(angle_difference(s.th[0], 2.0)) < 1: laps[0] += 1
		before[0] = s.th[0], _m())
	t.check(r.max() > 125 and r.min() < 60 and r.min() > 45, "earth: far out by them, close by you (%d to %d)" % [r.min(), r.max()])
	t.check(laps[0] == 3, "earth: a lap in a second and a half still (%d in four and a half)" % laps[0])
	# wind: thrown aside
	row = await _ready_with([Vector2(130, 0)])
	var was: Vector2 = row[0].position
	await _turn("wind", 100, null, _m())
	t.check(absf(row[0].position.y - was.y) > 45 and _lost(row[0]) > 20, "wind: thrown to one side (%s, %d)" % [row[0].position - was, _lost(row[0])])


func _qtwo() -> void:
	await _open()
	var P: Player = t.player()
	# lightning: three in one go, up to six squares
	var row: Array = await _ready_with([Vector2(150, -60), Vector2(270, 0), Vector2(150, 90), Vector2(-330, 0)])
	await _turn("lightning", 300, _pin(row), _m())
	var L := row.map(_lost)
	t.check(L[0] > 60 and L[1] > 60 and L[2] > 60 and L[3] == 0, "lightning: from one to the next, as far as six squares (%s)" % [L])
	t.check(L[0] + L[1] + L[2] > 260 and L[0] + L[1] + L[2] < 480, "lightning: 75 a second between them all (%d in 5)" % (L[0] + L[1] + L[2]))
	# steel: shared out when you let go, and stuck
	row = await _ready_with([Vector2(130, 0), Vector2(-120, 60)])
	var w := await _turn("steel", 300, _pin(row), _m())
	var had := row.map(_lost)
	t.check(had[0] > 40 and had[1] > 40, "steel: they stab both (%s)" % [had])
	await t.step(90)
	t.check(w.s.fly.size() == 8 and w.s.fly.all(func(b): return b.stuck >= 0), "steel: let go, all eight end up stuck")
	t.check(absi(_lost(row[0]) - had[0] - 140) < 15 and absi(_lost(row[1]) - had[1] - 140) < 15, "steel: four for each (%d, %d)" % [_lost(row[0]) - had[0], _lost(row[1]) - had[1]])
	t.check(w.s.fly.all(func(b): return minf(b.p.distance_to(row[0].position), b.p.distance_to(row[1].position)) < 60), "steel: beside them")
	# plant: the fruit is brought to you
	row = await _ready_with([Vector2(130, 0)])
	P.hp = P.max
	await _turn("plant", 120, _pin(row), _m())
	var fed := [0]
	await _turn("plant", 240, func(i):
		_pin(row).call(i)
		if Run.time == Orbits.healed: fed[0] += 1, _m())
	t.check(fed[0] in [2, 3], "plant: a fruit every second and a half or so, and you eat it where you are (%d in 4)" % fed[0])


func _qthree() -> void:
	await _open()
	var P: Player = t.player()
	# frost: one full one at a time, two seconds apart
	var row: Array = await _ready_with([Vector2(135, 0)])
	var left := []
	await _turn("frost", 540, func(i):
		_pin(row).call(i)
		var at: float = ch.orbit.s.get("left", -9.0)
		if at > 0 and not left.has(at): left.append(at), _m())
	print("    frost leaves at %s" % [left])
	t.check(left.size() >= 2 and left[0] > 2.9, "frost: only once full (%s)" % [left])
	t.check(range(1, left.size()).all(func(i): return left[i] - left[i - 1] >= 1.99), "frost: never two in less than two seconds")
	t.check(_lost(row[0]) >= 270, "frost: and they hit (%d)" % _lost(row[0]))
	# sand: time goes slowly by him too, and nobody has it twice
	row = await _ready_with([Vector2(170, 0), Vector2(60, 60)])
	var w := await _turn("sand", 150, _pin(row), _m())
	t.check(absf(Orbits.clock(row[0].position) - 2 / 3.0) < .02 and absf(Orbits.clock(row[1].position) - 2 / 3.0) < .02, "sand: a third slower in either circle")
	t.check(Orbits.clock(P.position + Vector2(-170, 0)) == 1.0, "sand: and nowhere else")
	# steam: round him, with him in sight
	row = await _ready_with([Vector2(200, 0)])
	w = await _turn("steam", 300, _pin(row), _m())
	var L := OrbitSeeker.puffs(w)
	t.check(L.any(func(q): return q[0].x > row[0].position.x + 20), "steam: it goes round behind them")
	t.check(not L.any(func(q): return q[0].distance_to(row[0].position) < 12), "steam: and leaves them in sight")
	# light: a flame each, the rest with you; where you let go, there they stay
	row = await _ready_with([Vector2(130, 0), Vector2(-130, 30)])
	w = await _turn("light", 420, _pin(row), _m())
	var out: Array = w.s.flames.filter(func(b): return b.has("round"))
	t.check(out.size() == 2, "light: one goes to each, and the rest stay (%d of %d)" % [out.size(), w.s.flames.size()])
	await t.step(3)
	t.check(Run.FLAMES.filter(func(f): return row.any(func(e): return f.p.distance_to(e.position) < 60)).size() >= 2, "light: let go, they stay where they were")
	# darkness: beside him, and back
	row = await _ready_with([Vector2(130, 0)])
	w = await _turn("dark", 90, _pin(row), _m())
	var b: Dictionary = w.s.shades[0]
	t.check(b.p.distance_to(row[0].position) < 60, "darkness: the shadow is by them (%d)" % b.p.distance_to(row[0].position))
	row[0].position += Vector2(900, 0)
	await _turn("dark", 50, null, _m())
	t.check(absf(b.p.distance_to(P.position) - w.R) < 4, "darkness: and with nobody there, round you again")


func _qrules() -> void: await _ruled(["fire", "water", "earth", "wind", "lightning", "steel"])
func _qrules2() -> void: await _ruled(["plant", "frost", "sand", "steam", "light", "dark"])
func _ruled(some: Array) -> void:
	await _open()
	for el in some:
		var off := Vector2(146, 0) if el != "sand" else Vector2(170, 0)
		var row: Array = await _ready_with([off, Vector2(0, -330)])
		var pin := _pin(row)
		await _turn(el, 150, func(i):
			pin.call(i)
			row[0].aggro = false
			row[0].asleep = true, _m())
		t.check(_lost(row[0]) == 0 or el in ["steam"], "%s: it leaves alone whoever hasn't noticed you (%d)" % [el, _lost(row[0])])
		t.check(_lost(row[1]) == 0, "%s: and whoever is too far (%d)" % [el, _lost(row[1])])
		# (gone in the middle of it all)
		row[0].asleep = false
		row[0].aggro = true
		await _turn(el, 100, _pin([row[0]]), _m())
		row[0].queue_free()
		Run.E.erase(row[0])
		await _turn(el, 60, null, _m())
		await t.step(130)
		t.check(Run.ORBITS.is_empty() or el == "steel", "%s: they die, and it all comes home" % el)


func _qrunes() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		var off := Vector2(130, 0) if el != "sand" else Vector2(170, 0)
		for r in ["gemini", "distance"]:
			var row: Array = await _ready_with([off + (Vector2(150, 0) if r == "distance" else Vector2.ZERO)])
			if r == "distance": ch.at = t.player().position + Vector2(150, 0)
			await _turn(el, 270 if el == "frost" else 180, _pin(row), _m([r]))
			t.check(_lost(row[0]) > 0, "%s, with %s (%d)" % [el, r, _lost(row[0])])
			ch.erase("at")
			await t.step(4)


func _qbar() -> void:
	await _open()
	_learned()
	t.check(tr(OrbitData.SEEK_SAYS) != OrbitData.SEEK_SAYS or TranslationServer.get_locale().begins_with("en"), "the book says it in Spanish too")
	for el in ["fire", "steel"]:
		var row: Array = await _ready_with([Vector2(130, 0)])
		Save.d.slots[0] = {"el": el, "form": "orbit", "inf": null, "carry": []}
		Save.d.runes = {"can": true, "have": ["seeking"], "unread": [], "on": {el + ":orbit": ["seeking"]}, "chests": []}
		Rules.invalidate()
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		var pin := _pin(row)
		for i in 150:
			pin.call(i)
			t.player().mana = t.player().max_mana
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [true, false, false, false], "aim": t.player().position + Vector2(200, 0), "run": false, "dash": false}
			await t.step(1)
		t.main.world.test_input = {}
		print("    %s: %s" % [el, Run.ORBITS.map(func(w): return w.seek)])
		t.check(_lost(row[0]) > 0 and Run.ORBITS.any(func(w): return w.seek), "%s, from the bar (%d)" % [el, _lost(row[0])])
		await t.step(20)


func _qcost() -> void: await _costs(["fire", "water", "earth", "wind", "lightning", "steel"])
func _qcost2() -> void: await _costs(["plant", "frost", "sand", "steam", "light", "dark"])
func _costs(some: Array) -> void:
	await _open()
	for el in some:
		var ms := []
		for m in [_m(), _plain()]:
			var row: Array = await _ready_with([Vector2(130, -10), Vector2(-120, 60), Vector2(20, -135)])
			await _turn(el, 240, _pin(row), m)
			OrbFX.spent = 0
			var a := Time.get_ticks_usec()
			var rules := [0]
			for i in 60:
				var b := Time.get_ticks_usec()
				Orbits.hold(ch, el, NORMAL, m, Run.P.aim, 1 / 60.0)
				rules[0] += Time.get_ticks_usec() - b
				_pin(row).call(i)
				await t.step(1)
			ms.append([OrbFX.spent / 60000.0, rules[0] / 60000.0])
		t.check(ms[0][0] - ms[1][0] < 3 and ms[0][1] < 2.5, "%-10s drawing %.1f ms (plain %.1f), rules %.2f (%.2f)" % [el, ms[0][0], ms[1][0], ms[0][1], ms[1][1]])


# ---- for the videos

const QSCENES := {
	"fire": {"at": [["spiker", Vector2(128, -42)], ["pebble", Vector2(-112, 74)]]},
	"water": {"at": [["spiker", Vector2(122, -40)], ["pebble", Vector2(-122, 28)]]},
	"earth": {"at": [["spiker", Vector2(138, -46)], ["pebble", Vector2(-130, 40)]]},
	"wind": {"at": [["pebble", Vector2(120, -100)], ["spiker", Vector2(250, -106)]]},
	"lightning": {"at": [["pebble", Vector2(140, -76)], ["spiker", Vector2(238, 0)], ["pebble", Vector2(154, 88)]]},
	"steel": {"at": [["spiker", Vector2(125, -46)], ["pebble", Vector2(-100, 72)]], "wait": 2.4},
	"plant": {"at": [["spiker", Vector2(128, -44)], ["pebble", Vector2(-92, 70)]]},
	"frost": {"at": [["spiker", Vector2(136, -45)], ["pebble", Vector2(-50, -130)]], "for": 6.6, "wait": 1.6},
	"sand": {"at": [["spiker", Vector2(178, -76)], ["pebble", Vector2(-70, 130)]]},
	"steam": {"at": [["spiker", Vector2(228, -52)], ["pebble", Vector2(14, -70)]], "for": 6.0, "wait": 1.3},
	"light": {"at": [["spiker", Vector2(127, -50)], ["pebble", Vector2(-94, 66)]], "wait": 1.4},
	"dark": {"at": [["spiker", Vector2(137, -48)], ["pebble", Vector2(210, 40)]]},
}


func _qfilm(el: String) -> void:
	await _open()
	var P: Player = t.player()
	var q: Dictionary = QSCENES[el]
	var c: Vector2 = P.position
	var cam := _camera(c, 2.0 if el in ["steam", "wind", "lightning", "sand", "dark"] else 2.5)
	var foes := []
	for a in q.at: foes.append(_doll(a[1], "normal", a[0]))
	var home: Array = foes.map(func(e): return e.position)
	if el == "dark": for f in ["orb", "fire"]: Save.d.xp[f] = maxf(Save.d.xp.get(f, 0.0), Rules.xp_for_level(f, 3))
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	var long: float = q.get("for", 5.2)
	# (the second one comes a little later; at first there is only the plain ring)
	for i in int((long + q.get("wait", 1.0)) * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0
			P.hp = P.max * (.8 if el in ["plant", "light"] else 1.0)
			P.mana = P.max_mana
			var go := Vector2.ZERO
			if el == "wind": go = Vector2(266, 0) * smoothstep(1.2, 1.4, s) * (1 - smoothstep(2.6, 2.8, s))
			t.main.world.test_input = {"move": go / 266, "slots": [false, false, false, false], "aim": P.position + Vector2(205, 0), "run": go.length() > 200, "dash": false}
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				e.hp = 99999.0
				e.aggro = s > .8 + 1.3 * k if el != "lightning" else s > .5
				var free: bool = el in ["water", "wind", "earth"] and e.aggro
				if not free: e.position = home[k]
				elif el != "wind" and absf(e.kx) + absf(e.ky) < 25: e.position = e.position.move_toward(home[k], .9)
			if s < long:
				Orbits.hold(ch, el, 9.0, _m(), P.position + Vector2(205, 0), 1 / 60.0)
				if el == "wind": ch.orbit.s.fast = clampf(go.length() / 266, 0, 1)
			if el == "dark" and sub == 0 and i == 96:
				Save.d.slots[1] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
				Run.cds = [0.0, 0.0, 0.0, 0.0]
				Spells.cast_slot(1, foes[1].x, foes[1].y)
			if el != "wind": P.position = c
			cam.global_position = c + (Vector2(120, -30) if el == "wind" else Vector2(75, 0) if el in ["steam", "lightning", "dark", "sand"] else Vector2(10, 0))
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/orbit-s%s-%03d.jpg" % [LOOK, el, i], .92)
	t.main.world.test_input = {}
	t.check(true, "%s: filmed" % el)

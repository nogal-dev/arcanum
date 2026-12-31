extends "res://tests/channels.gd"
## Channels with the Seeking rune (v0.194, ChannelSeeker): node tools/godot/test.mjs seek_channel <part>
## hold: whom it hooks and lets go; corner: round a wall; some, some2: three at once, what each takes a second; alone, alone2: only one; own...: what is each one's own;
## skbar...: from the bar, with everything mastery changes; far: from Distance's circle and again by itself; skcost: how long a frame takes; solo-<element>: that one alone, from close.
const SKC := ["hold", "corner", "corner2", "some", "some2", "alone", "alone2", "ownwind", "ownarc", "ownsteel", "ownplant", "ownice", "ownsteam", "ownrest", "skbar", "skbar2", "skbar3", "skbar4", "skmile", "skmile2", "far", "skcost", "skpaint"]
const THREE := [Vector2(120, -72), Vector2(180, 8), Vector2(126, 82)]
var walls := []


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _skfilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in SKC)
	for part in SKC:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_k_" + part)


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


func _clean() -> void:
	super()
	for b in walls: b.queue_free()
	walls = []


func _sk(more := {}) -> Dictionary:
	var m := _plain()
	m.runes = ["seeking"]
	m.merge(more, true)
	return m


## Everybody kept in their place, you too, for `n` frames: what each loses.
func _kept(el: String, places: Array, n: int, aim := Vector2(200, 0), walled := false, f = null) -> Array:
	_clean()
	if walled: _block(Vector2(70, -220), Vector2(22, 196))
	await t.step(3)
	var row := places.map(func(p): return _doll(p))
	await t.step(2)
	var pin := _pin(row)
	var home: Vector2 = t.player().position
	var was := row.map(func(e): return e.hp)
	await _keep(el, aim, n, func(i):
		pin.call(i)
		t.player().position = home
		t.player().thrust = Vector2.ZERO
		if f != null: f.call(i, row), _sk())
	return range(row.size()).map(func(i): return roundi(was[i] - row[i].hp))


func _k_hold() -> void:
	await _open()
	var P: Player = t.player()
	for el in ["fire", "dark", "earth"]:
		var got := await _kept(el, [Vector2(150, 0).rotated(.38)], 60)
		t.check(got[0] > 25, "%s: hooked at 22 degrees %s" % [el, got])
		got = await _kept(el, [Vector2(150, 0).rotated(.55)], 60)
		t.check(got[0] == 0, "%s: not at 31 %s" % [el, got])
		got = await _kept(el, [Vector2(270, 0).rotated(.3)], 60)
		t.check(got[0] == 0, "%s: nor beyond 4 squares and a half %s" % [el, got])
	for q in [[.95, true], [1.2, false]]:
		_clean()
		var e := _doll(Vector2(150, 0))
		await t.step(2)
		await _keep("dark", Vector2(200, 0), 50, _pin([e]), _sk())
		var was := e.hp
		await _keep("dark", Vector2(200, 0).rotated(q[0]), 40, _pin([e]), _sk())
		t.check((was - e.hp > 20) == q[1], "aiming %.2f aside: %s" % [q[0], "still on him" if q[1] else "let go"])
	# further than it would hook, not yet too far; and too far
	for q in [[250.0, true], [300.0, false]]:
		_clean()
		var e := _doll(Vector2(190, 0))
		await t.step(2)
		await _keep("dark", Vector2(200, 0), 50, _pin([e]), _sk())
		e.position = P.position + Vector2(q[0], 0)
		await _keep("dark", Vector2(200, 0), 25, _pin([e]), _sk())
		var was := e.hp
		await _keep("dark", Vector2(200, 0), 40, _pin([e]), _sk())
		t.check((was - e.hp > 20) == q[1], "he goes off to %d: %s" % [q[0], "still on him" if q[1] else "let go"])


func _corners(some: Array) -> void:
	await _open()
	for el in some:
		var got := await _kept(el, [Vector2(140, -60)], 150, Vector2(200, -20), true)
		t.check(got[0] > 40, "%s: behind a wall, it goes round %s" % [el, got])


func _k_corner() -> void: await _corners(["fire", "water", "earth", "wind", "lightning"])
func _k_corner2() -> void: await _corners(["steel", "plant", "frost", "steam", "light", "dark"])


## [frames, what each of the three loses, about]
func _trio(some: Dictionary) -> void:
	await _open()
	for el in some:
		var got := await _kept(el, THREE, some[el][0])
		var want: Array = some[el][1]
		print("    %s: %s" % [el, got])
		for i in 3: t.check(absf(got[i] - want[i]) <= maxf(12, want[i] * .22), "%s, the %d: %d, about %d" % [el, i, got[i], want[i]])


func _k_some() -> void: await _trio({"fire": [90, [130, 130, 130]], "water": [300, [260, 330, 260]], "earth": [120, [240, 240, 240]], "lightning": [120, [60, 110, 60]]})
func _k_some2() -> void: await _trio({"plant": [150, [110, 42, 42]], "frost": [230, [53, 290, 53]], "steam": [90, [0, 80, 0]], "light": [120, [90, 140, 90]], "dark": [120, [0, 115, 0]]})


func _lone(some: Dictionary) -> void:
	await _open()
	for el in some:
		var got := await _kept(el, [Vector2(150, 0)], some[el][0])
		print("    %s: %s" % [el, got])
		t.check(absf(got[0] - some[el][1]) <= some[el][1] * .22, "%s alone: %d, about %d" % [el, got[0], some[el][1]])


func _k_alone() -> void: await _lone({"fire": [180, 340], "water": [180, 230], "earth": [120, 245], "wind": [120, 75], "lightning": [120, 190]})
func _k_alone2() -> void: await _lone({"steel": [360, 860], "plant": [120, 100], "frost": [300, 480], "steam": [90, 90], "light": [120, 165], "dark": [120, 115]})


## Its mouth goes for all three by itself; let go, and they go where you aim, close to one another.
func _k_ownwind() -> void:
	await _open()
	_clean()
	var row := THREE.map(func(p): return _doll(p))
	await t.step(2)
	await _keep("wind", Vector2(200, 0), 170, func(_i): for e in row: _bare(e), _sk())
	t.check(row.all(func(e): return e.has_meta("hooked")), "wind: all three hooked")
	await _keep("wind", Vector2(0, 200), 60, func(_i): for e in row: _bare(e), _sk())
	var was := row.map(func(e): return e.position)
	await t.step(45)
	var P: Player = t.player()
	var way := range(3).map(func(i): return (row[i].position - was[i]).normalized().dot(Vector2.DOWN))
	print("    ", row.map(func(e): return e.position - P.position), way)
	t.check(way.all(func(q): return q > .6), "thrown where you aim %s" % [way])


## Whoever crosses the way back gets it, once every half second.
func _k_ownarc() -> void:
	await _open()
	_clean()
	var row := THREE.map(func(p): return _doll(p))
	await t.step(2)
	await _keep("lightning", Vector2(200, 0), 60, _pin(row), _sk())
	var l: Dictionary = ch.w.s.legs[-1]
	var o := _doll(ChannelSeeker.at(l, l.len * .5) - t.player().position)
	ch.w.arms = ch.w.arms.slice(0, 4)
	var was := o.hp
	var hit := [0]
	var last := [o.hp]
	await _keep("lightning", Vector2(200, 0), 60, func(i):
		_pin(row).call(i)
		# (there can be four of them: this one is kept out, to see only the arc)
		if o.hp < last[0]: hit[0] += 1
		last[0] = o.hp, _sk())
	print("    %d in %d" % [was - o.hp, hit[0]])
	t.check(was - o.hp > 25, "whoever crosses its way back gets it: %d" % [was - o.hp])


func _k_ownsteel() -> void:
	await _open()
	for places in [[Vector2(120, -40), Vector2(190, 40)], [Vector2(130, 0)]]:
		_clean()
		var row: Array = places.map(func(p): return _doll(p))
		await t.step(2)
		var marks := {}
		var least := [99.0]
		await _keep("steel", Vector2(200, 0), 640, func(i):
			_pin(row).call(i)
			for m in ch.w.marks: if m.k == "pierce": marks[m.t] = row.map(func(e): return m.p.distance_to(e.position) < 20).find(true)
			if i > 330: least[0] = minf(least[0], ch.w.s.g), _sk())
		var ts: Array = marks.keys()
		var gaps := range(1, ts.size()).map(func(i): return snappedf(ts[i] - ts[i - 1], .01))
		print("    pierced %s, %s apart, its least size %.1f" % [marks.values(), gaps, least[0]])
		t.check(ts.size() >= 3 and gaps.min() >= 1.49 and gaps.max() < 2.4 and least[0] > 4.9, "it goes through every second and a half without shrinking %s" % [gaps])
		if places.size() == 2: t.check(marks.values().slice(0, 3) == [marks.values()[0], 1 - marks.values()[0], marks.values()[0]], "one and then the other")


func _k_ownplant() -> void:
	await _open()
	for tier in ["normal", "boss"]:
		_clean()
		var e := _doll(Vector2(170, 0), tier)
		await t.step(2)
		await _keep("plant", Vector2(200, 0), 180, _pin([e]), _sk())
		var was := e.position.x
		await t.step(180)
		print("    %s: %.1f nearer" % [tier, was - e.position.x])
		t.check(absf(was - e.position.x - 24) < 9 if tier == "normal" else absf(was - e.position.x) < 2, "plant, %s: %.1f nearer" % [tier, was - e.position.x])


func _k_ownice() -> void:
	await _open()
	_clean()
	var row := [Vector2(110, 0), Vector2(210, -80), Vector2(230, 10), Vector2(200, 85)].map(func(p): return _doll(p))
	await t.step(2)
	await _keep("frost", Vector2(200, 0), 128, _pin(row), _sk())
	var was := row.map(func(e): return e.hp)
	await _keep("frost", Vector2(200, 0), 120, _pin(row), _sk())
	var got := range(4).map(func(i): return roundi(was[i] - row[i].hp))
	print("    frost behind: %s" % [got])
	t.check(got.slice(1).all(func(q): return q > 45 and q < 95), "each jet finds one %s" % [got])


## You go where you point away from, whoever it is on; and it changes to one who gets nearer.
func _k_ownsteam() -> void:
	await _open()
	_clean()
	var P: Player = t.player()
	var a := _doll(Vector2(150, 40))
	var b := _doll(Vector2(150, 260))
	await t.step(2)
	Channels.pressure = Run.time
	var from := P.position
	await _keep("steam", Vector2(200, 0), 30, _pin([a, b]), _sk())
	t.check(P.position.x < from.x - 8 and absf(P.position.y - from.y) < 3, "steam pushes you away from where you aim %s" % [P.position - from])
	t.check(ch.w.arms.size() == 1 and is_same(ch.w.arms[0].e, a), "and it is on him")
	b.position = P.position + Vector2(20, 90)
	await _keep("steam", Vector2(200, 0), 20, _pin([a, b]), _sk())
	t.check(is_same(ch.w.arms[0].e, b), "somebody else gets nearer: it goes to him")


func _k_ownrest() -> void:
	await _open()
	# darkness: one shadow, then the next
	_clean()
	var row := [Vector2(130, -40), Vector2(150, 50)].map(func(p): return _doll(p))
	await t.step(2)
	await _keep("dark", Vector2(200, 0), 345, _pin(row), _sk())
	t.check(Run.SHADES.size() == 2 and not is_same(Run.SHADES[0].of, Run.SHADES[1].of), "dark: a shadow off each: %d" % Run.SHADES.size())
	# earth: whoever comes near trips
	_clean()
	var e := _doll(Vector2(150, 0))
	await t.step(2)
	await _keep("earth", Vector2(200, 0), 100, _pin([e]), _sk())
	var o := _doll(Vector2(150, 0) + Vector2(ChannelData.SEEK.ring, 0).rotated(.4))
	ch.w.scan = Run.time + 9
	await _keep("earth", Vector2(200, 0), 6, _pin([e, o]), _sk())
	t.check(o.stun > 0, "earth: whoever comes near trips")
	# sand: half a turn, and the ends run on
	_clean()
	e = _doll(Vector2(150, 0))
	await t.step(2)
	var at := [-1, -1]
	await _keep("sand", func(i): return Vector2(130, 0) + Vector2(0, -62).rotated(-minf(maxf(0, i - 20) * .075, 3.6)), 110, func(i):
		_pin([e]).call(i)
		if at[0] < 0 and ch.w.s.get("closing") != null: at[0] = i
		if at[1] < 0 and ch.w.s.shut != null: at[1] = i, _sk())
	t.check(at[0] > 0 and absf(at[1] - at[0] - 27) < 4 and e.has_meta("entombed"), "sand: its ends run, and close on him %s" % [at])


func _k_skbar() -> void: await _seekbar(["fire", "water", "earth"])
func _k_skbar2() -> void: await _seekbar(["wind", "lightning", "steel"])
func _k_skbar3() -> void: await _seekbar(["plant", "frost", "sand"])
func _k_skbar4() -> void: await _seekbar(["steam", "light", "dark"])
func _k_skmile() -> void: await _seekbar(MagicData.ELS.slice(0, 5), 1)
func _k_skmile2() -> void: await _seekbar(MagicData.ELS.slice(5) + MagicData.LATE, 1)


## With the key, with nothing chosen and with each of its masteries, and somebody dying in the middle of it.
func _seekbar(some: Array, part_ := 0) -> void:
	await _open()
	for k in MagicData.ELS + MagicData.LATE + ["channel"]:
		Save.d.xp[k] = Rules.xp_for_level(k, 32)
		if not k in Save.d.seen: Save.d.seen.append(k)
	var P: Player = t.player()
	var c := P.position
	for el in some:
		for path in ([0, 1] if part_ == 0 else [2]):
			_clean()
			P.position = c
			Save.d.runes = {"can": true, "have": ["seeking"], "unread": [], "on": {el + ":channel": ["seeking"]}, "chests": []}
			Save.d.slots[0] = {"el": el, "form": "channel", "inf": null, "carry": []}
			Run.cds = [0.0, 0.0, 0.0, 0.0]
			Save.d.picks = Save.d.picks.duplicate()
			for m in Magic.def("channel").miles:
				if path == 0: Save.d.picks.erase("channel:m%d" % m[0])
				else: Save.d.picks["channel:m%d" % m[0]] = path - 1
			Rules.invalidate()
			var row := (THREE + [Vector2(60, 120)]).map(func(p): return _doll(p))
			await t.step(2)
			for i in 330:
				P.mana = P.max_mana
				P.hp = P.max
				if path > 0 and i in [70, 110, 150]: if is_instance_valid(row[[70, 110, 150].find(i)]): row[[70, 110, 150].find(i)].hp = .1
				t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < 220, false, false, false], "aim": P.position + (Vector2(130, 0) + Vector2(0, -62).rotated(-i * .05) if el == "sand" else Vector2(200, 0).rotated(.5 * sin(i * .03))), "run": false, "dash": false}
				if i == 40: t.check(HeldRunes.has(Run.CHANS[0], "seeking"), "%s has the rune" % el)
				await t.step(1)
			t.main.world.test_input = {}
			t.check(row.any(func(e): return not is_instance_valid(e) or 99999.0 - e.hp > 1), "%s, from the bar, %d: %s" % [el, path, row.map(func(e): return roundi(99999.0 - e.hp) if is_instance_valid(e) else -1)])


func _k_far() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		var row := THREE.map(func(p): return _doll(p + Vector2(160, 0)))
		await t.step(2)
		var home: Vector2 = t.player().position
		await _keep(el, func(i): return Vector2(150, 0) + (Vector2(70, 0).rotated(i * .06) if el == "sand" else Vector2.ZERO), 120, func(i): t.player().position = home, _sk({"runes": ["seeking", "distance", "resonance"]}))
		var got: float = row.reduce(func(m, e): return m + 99999.0 - e.hp, 0.0)
		await t.step(200)
		t.check(got > 20 or el == "sand", "%s from its circle: %d, and %d more by itself" % [el, got, row.reduce(func(m, e): return m + 99999.0 - e.hp, 0.0) - got])


func _k_skcost() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		if el == "sand": continue
		var most := 0.0
		var all := 0.0
		_clean()
		_block(Vector2(70, -220), Vector2(22, 196))
		var row := (THREE + [Vector2(150, -30), Vector2(90, 90)]).map(func(p): return _doll(p))
		await t.step(3)
		var pin := _pin(row)
		var ns := 0
		for i in 160:
			pin.call(i)
			Run.P.mana = Run.P.max_mana
			var t0 := Time.get_ticks_usec()
			Channels.hold(ch, el, 15.0, _sk(), Run.P.position + Vector2(200, 0).rotated(.4 * sin(i * .08)), 1 / 60.0, 15.0)
			var dt := (Time.get_ticks_usec() - t0) / 1000.0
			most = maxf(most, dt)
			all += dt
			ns += 1
			await t.step(1)
		var fx := OrbFX.new()
		t.main.add_child(fx)
		var u0 := Time.get_ticks_usec()
		print("    %s: %.2f ms a frame, %.2f the worst" % [el, all / ns, most])
		fx.queue_free()
		t.check(all / ns < 1.5, "%s: %.2f ms a frame" % [el, all / ns])


## How long painting it takes, with three of them.
func _k_skpaint() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		if el == "sand": continue
		_clean()
		var row := THREE.map(func(p): return _doll(p))
		await t.step(2)
		await _keep(el, Vector2(200, 0), 70, _pin(row), _sk())
		OrbFX.spent = 0
		await _keep(el, Vector2(200, 0), 60, _pin(row), _sk())
		var ms := OrbFX.spent / 60000.0
		print("    %s: %.2f ms" % [el, ms])
		t.check(ms < 9, "%s: %.2f ms to paint" % [el, ms])


func _skfilm(el: String) -> void:
	await _open()
	var P: Player = t.player()
	if el == "steam": P.position += Vector2(380, 0)
	else: P.position.x += 40
	var c0 := P.position
	var cam := _camera(c0, 2.1)
	Controls.device = Controls.Device.KEYBOARD
	var n := 0
	var places := {"steel": [Vector2(115, -45), Vector2(200, 40)], "frost": [Vector2(115, 0), Vector2(215, -85), Vector2(225, 12), Vector2(210, 85)], "lightning": [Vector2(100, -75), Vector2(190, -40), Vector2(165, 65)],
		"dark": [Vector2(110, -55), Vector2(170, 45)], "steam": [Vector2(-52, 0), Vector2(-90, 230)], "sand": [Vector2(125, -25), Vector2(170, 0), Vector2(135, 32)], "light": [Vector2(105, -45), Vector2(150, 18), Vector2(203, 22)]}
	for act in 2:
		_clean()
		ch = {}
		P.position = c0
		P.thrust = Vector2.ZERO
		Channels.pressure = -9.0
		var spots: Array = places.get(el, THREE) if act == 0 else [Vector2(-52, 10) if el == "steam" else Vector2(130, -10)]
		if act == 0 and el in ["dark", "fire", "wind"]: _block(Vector2(95, -190), Vector2(20, 100)) if el != "dark" else _block(Vector2(120, -14), Vector2(20, 26))
		if act == 0 and el == "light": _block(Vector2(174, -170), Vector2(12, 184))
		if act == 1 and el == "wind": _block(Vector2(62, -190), Vector2(20, 170))
		var row := spots.map(func(p): return _doll(p, "normal", "spiker"))
		var home := row.map(func(e): return e.position)
		await t.step(4)
		var on: float = {"steel": 8.6, "dark": 5.6, "frost": 5.0, "plant": 3.0, "wind": 3.2, "sand": 1.5, "steam": 4.2}.get(el, 3.6)
		var secs: float = on + {"plant": 1.9, "wind": 1.3, "sand": 3.0, "dark": 1.0}.get(el, .7)
		var hold_ := on
		for i in int(secs * 30):
			for sub in 2:
				var s := i / 30.0 + sub / 60.0
				P.hp = P.max
				P.mana = P.max_mana
				if s > .2 and s < hold_ + .2:
					var to := Vector2(200, 0).rotated(.18 * sin(s * 1.3))
					if el == "sand": to = Vector2(145, 0) + Vector2(12, -72).rotated(-minf((s - .2) * 3.0, 3.4))
					if el == "steam": to = Vector2(-200, 0).rotated(.9 * sin((s - .2) * .9) * (1 if act else -1))
					if el == "wind" and s > 2.2: to = Vector2(200, 0).rotated((s - 2.2) * .5)
					Channels.hold(ch, el, 5.0, _sk(), P.position + to, 1 / 60.0, 15.0)
				if el == "sand" and s > 1.2 and s < 4.1 and ch.w.ended < 0: Channels.hold(ch, el, 5.0, _sk(), P.position + Vector2(145, 0), 1 / 60.0, 15.0)
				for k in row.size():
					var e = row[k]
					if not is_instance_valid(e): continue
					e.hp = 99999.0
					e.aggro = true
					if el in ["fire", "lightning", "light", "frost", "earth", "dark", "sand"] and e.kx == 0: e.position = home[k] + Vector2(0, 14 * sin(s * 1.1 + k * 2)) * (0.0 if el in ["earth", "sand", "frost"] else 1.0)
					if el == "water" and e.position.distance_to(P.position) > 100 and s < on - .4: e.position = e.position.move_toward(P.position, 1.6 + maxf(0, e.position.distance_to(P.position) - 190) * .1)
					if el == "steam": e.position = e.position.move_toward(P.position, (8.0 if k == 0 else 3.4)) if s > .4 and e.position.distance_to(P.position) > 95 else e.position
				if el != "steam": P.position = c0
				cam.global_position = P.position + Vector2(-60, 0) if el == "steam" else c0 + Vector2(135, 0)
				cam.reset_smoothing()
				Run.TX.clear()
				await t.step(1)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/skch-%s-%03d.jpg" % [LOOK, el, n], .92)
			n += 1
	t.check(true, "%s: filmed, %d frames" % [el, n])

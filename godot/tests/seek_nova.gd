extends "res://tests/nova_runes.gd"
## The nova with the Seeking rune (v0.198, NovaSeeker): node tools/godot/test.mjs seek_nova <part>
## reach, reach2: one inside, one just outside, one too far; alone, alone2: only one, outside; walls: round a corner, under it, or not at all; strong: a master; wall: the sand's bulge
## holds whoever it has gone over; swing: light's, and when it turns; does: what else each does to them; cost: how long a frame takes; solo-<element>: filmed.
const SKN := ["reach", "reach2", "alone", "alone2", "walls", "strong", "bulge", "swing", "does", "cost"]
const TWELVE := ["fire", "water", "earth", "wind", "lightning", "steel", "plant", "frost", "sand", "steam", "light", "dark"]
var walls := []


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _skfilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in SKN)
	for part in SKN:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_s" + part)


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


func _edge(el: String) -> float: return FAR * (NovaData.KINDS[el].far if el in ["steam", "light"] else 1.0)


## A nova of 100 with the rune, and what each of them has lost at the end.
func _seek(el: String, spots: Array, aim := Vector2(100, 0), walled := [], tier := "normal", n := 290) -> Array:
	await _blank()
	for b in walled: _block(b[0], b[1])
	await t.step(2)
	var row: Array = spots.map(func(p): return _doll(p, tier))
	_point(aim)
	await t.step(1)
	Novas.open(el, t.player().position, FAR, 100.0, _runed(["seeking"]), 1.0, el in ["water", "light"])
	await _through(row, 380 if el == "steam" else n)
	return row.map(_lost)


func _sreach() -> void: await _reaches(TWELVE.slice(0, 6))
func _sreach2() -> void: await _reaches(TWELVE.slice(6))


func _near(a: float, b: float) -> bool: return absf(a - b) <= 2


func _reaches(els: Array) -> void:
	await _open()
	var want := {"fire": 80, "water": 70, "earth": 60, "wind": 70, "lightning": 90, "steel": 60, "plant": 75, "frost": 85, "sand": 40, "steam": 101, "light": 90, "dark": 75}
	for el in els:
		var E := _edge(el)
		var got: Array = await _seek(el, [Vector2(60, 0), Vector2(0, E * 1.32), Vector2(0, -E * 1.5 - 70), Vector2(-E * 1.3, 0)])
		print("   %s: %s" % [el, got])
		if el == "steel": t.check(got[1] >= 60 and got[3] >= 60 and _near(got[0] + got[1] + got[3], 180 + 90), "steel: a spike each, and the rest shared out: %s" % [got])
		else: t.check(_near(got[1], want[el]) and _near(got[3], want[el]), "%s: %d to both outside (%s)" % [el, want[el], got])
		t.check(got[0] > 0 and got[2] == 0, "%s: the one inside as ever, the one too far nothing" % el)


func _salone() -> void: await _alones(TWELVE.slice(0, 6))
func _salone2() -> void: await _alones(TWELVE.slice(6))


func _alones(els: Array) -> void:
	await _open()
	var want := {"fire": 80, "water": 70, "earth": 60, "wind": 70, "lightning": 70, "steel": 150, "plant": 75, "frost": 85, "sand": 40, "steam": 101, "light": 130, "dark": 75}
	for el in els:
		var got: Array = await _seek(el, [Vector2(0, _edge(el) * 1.32)])
		t.check(_near(got[0], want[el]), "%s alone: %d (%s)" % [el, want[el], got])


func _swalls() -> void:
	await _open()
	for el in TWELVE:
		var E := _edge(el)
		# a stone before them, that can be gone round; and a long wall that can't
		var round_: Array = await _seek(el, [Vector2(0, E * 1.25)], Vector2(100, 0), [[Vector2(-22, E * .98), Vector2(44, 14)]], "normal", 260)
		var shut: Array = await _seek(el, [Vector2(0, E * 1.3)], Vector2(100, 0), [[Vector2(-420, E * 1.02), Vector2(840, 12)]], "normal", 260)
		print("   %s: %s %s" % [el, round_, shut])
		t.check((round_[0] > 0) == (not el in ["lightning", "light"]), "%s round a stone: %s" % [el, round_])
		# (steel's other spikes go to whoever is nearest, wall or no wall, as they always have)
		t.check((shut[0] > 0) == (el in ["earth", "plant", "steel"]), "%s behind a wall: %s" % [el, shut])


func _sstrong() -> void:
	await _open()
	var want := {"fire": 80, "water": 70, "earth": 60, "wind": 70, "lightning": 70, "steel": 150, "plant": 75, "frost": 85, "sand": 40, "steam": 101, "light": 130, "dark": 75}
	for el in TWELVE:
		await _blank()
		var e := _doll(Vector2(0, _edge(el) * 1.32), "boss")
		var was := e.position
		_point(Vector2(100, 0))
		await t.step(1)
		Novas.open(el, t.player().position, FAR, 100.0, _runed(["seeking"]), 1.0, el == "water")
		var froze := 0.0
		for i in (380 if el == "steam" else 260):
			_bare(e)
			froze = maxf(froze, e.frozen)
			await t.step(1)
		t.check(_lost(e) >= want[el] - 2, "%s on a master: %d" % [el, _lost(e)])
		t.check(e.position.distance_to(was) < 30 and froze == 0, "%s: it stays where it was (%.0f), and isn't shut in" % [el, e.position.distance_to(was)])


func _sbulge() -> void:
	await _open()
	await _blank()
	var c: Vector2 = t.player().position
	var e := _doll(Vector2(0, 148))
	var o := _doll(Vector2(60, -200))
	_point(Vector2(100, 0))
	await t.step(1)
	var w := Novas.open("sand", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(55)
	t.check(e.position.distance_to(c + Vector2(0, 148)) < 6, "it goes over him and doesn't push him (%s)" % [e.position - c])
	t.check(NovaSeeker.off(w, e.position - c)[0] < 0 and NovaSeeker.bulge(w, -PI / 2) < 1, "he is inside, and the other side is as ever")
	e.sp = 110.0
	var most := -99.0
	for i in 110:
		e.kx = 0.0
		e.ky = 160.0
		await t.step(1)
		if w.t < NovaData.KINDS.sand.hold: most = maxf(most, NovaSeeker.off(w, e.position - c)[0])
	t.check(most < 0, "he can't walk out of it (%.1f)" % most)
	t.check(_lost(e) >= 54, "and touching it hurts (%d)" % _lost(e))
	o.position = c + Vector2(0, -150)
	for i in 30:
		o.ky = 200.0
		await t.step(1)
	t.check(Run.NOVAS.is_empty() or w.t > NovaData.KINDS.sand.hold or NovaSeeker.off(w, o.position - c)[0] > 0, "nor another in")


func _sswing() -> void:
	await _open()
	var far := _edge("light")
	for q: Array in [[[Vector2(100, 0)], true], [[Vector2(100, 40), Vector2(90, -50), Vector2(far * 1.2, 0)], true], [[Vector2(100, 0), Vector2(-90, 20)], false], [[], false]]:
		await _blank()
		var row: Array = q[0].map(func(p): return _doll(p))
		_point(Vector2(100, -30))
		await t.step(1)
		var w := Novas.open("light", t.player().position, FAR, 100.0, _runed(["seeking"]), 1.0, true)
		await _through(row, 100)
		t.check(w.has("swing") == q[1], "%d of them: %s" % [row.size(), "there and back" if q[1] else "all round"])
		var want := 130 if q[1] else 90
		t.check(row.all(func(e): return _near(_lost(e), want)), "each takes %d: %s" % [want, row.map(_lost)])
		if row.is_empty(): t.check(Run.FLAMES.size() > 0, "with nobody, a flame at your feet")
		Run.FLAMES.clear()


func _sdoes() -> void:
	await _open()
	var c: Vector2 = t.player().position
	var spot := Vector2(0, 145)
	# fire: whatever he had left to burn, at once
	await _blank()
	var e := _doll(spot)
	await t.step(1)
	e.st.fire = 4.0
	e.burn_dps = 20.0
	e.burn_stacks = 1
	Novas.open("fire", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(70)
	t.check(_lost(e) > 140 and _lost(e) < 175, "fire: 80 and the 80 he had left (%d)" % _lost(e))
	# water: brought in to turn with the rest
	await _blank()
	var two := [_doll(spot), _doll(Vector2(60, 0))]
	_point(Vector2(100, 0))
	await t.step(1)
	Novas.open("water", c, FAR, 100.0, _runed(["seeking"]), 1.0, true)
	await t.step(85)
	t.check(two[0].position.distance_to(c) < FAR, "water: he is in the whirlpool (%.0f)" % two[0].position.distance_to(c))
	await t.step(40)
	t.check(two[0].position.distance_to(two[1].position) < 60 and _lost(two[0]) >= 69, "and is thrown together with the other (%.0f apart, %d)" % [two[0].position.distance_to(two[1].position), _lost(two[0])])
	# wind: farther away
	await _blank()
	e = _doll(spot)
	await t.step(1)
	Novas.open("wind", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(100)
	t.check(e.position.distance_to(c) > 190, "wind: carried off (%.0f)" % e.position.distance_to(c))
	# earth: cut short
	await _blank()
	e = _doll(spot)
	e.cd = 0.0
	await t.step(1)
	Novas.open("earth", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(56)
	t.check(e.cd > .3, "earth: what he was about to do, he doesn't (%.2f)" % e.cd)
	# plant: tied to the other
	await _blank()
	two = [_doll(spot), _doll(Vector2(60, 0))]
	await t.step(1)
	var w := Novas.open("plant", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(80)
	t.check(w.ring.size() == 2, "plant: both tied to each other")
	# frost: shut in
	await _blank()
	e = _doll(spot)
	await t.step(1)
	Novas.open("frost", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(60)
	t.check(e.frozen > 0, "frost: in ice (%.2f)" % e.frozen)
	# steam: whoever gets out of the cloud takes only the first
	await _blank()
	e = _doll(Vector2(0, 290))
	await t.step(1)
	w = Novas.open("steam", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	while w.t < 5.0 and w.met.is_empty(): await t.step(1)
	e.position += Vector2(0, 90)
	for i in 100:
		_bare(e)
		await t.step(1)
	t.check(_near(_lost(e), 50), "steam: out of it, only the first (%d)" % _lost(e))
	# dark: darkened twice
	await _blank()
	e = _doll(spot)
	await t.step(1)
	Novas.open("dark", c, FAR, 100.0, _runed(["seeking"]), 1.0, false)
	await t.step(85)
	t.check(Umbra.dark(e) == 2 and _near(_lost(e), 75), "dark: clawed, and darkened twice (%d, %d)" % [Umbra.dark(e), _lost(e)])


func _scost() -> void:
	await _open()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for el in TWELVE:
		await _blank()
		for i in 5: _doll(Vector2.from_angle(i * TAU / 5) * _edge(el) * 1.3)
		await t.step(2)
		Novas.open(el, t.player().position, FAR, 1.0, _runed(["seeking"]), 1.0, false)
		OrbFX.spent = 0
		var worst := 0
		var n := 0
		while not Run.NOVAS.is_empty() and n < 3000:
			var was := OrbFX.spent
			await t.main.get_tree().process_frame
			worst = maxi(worst, OrbFX.spent - was)
			n += 1
		print("   %s: %.1f ms a frame, %.1f the worst" % [el, OrbFX.spent / 1000.0 / n, worst / 1000.0])
		t.check(OrbFX.spent / 1000.0 / n < 7, "%s: drawn in time" % el)


## Two takes: several, some inside and some outside; and one alone. From close.
func _skfilm(el: String) -> void:
	await _open()
	var P: Player = t.player()
	var c := P.position
	var E := _edge(el)
	var cam := _cam(.98 if el == "steam" else 1.3 if el == "light" else 1.75)
	var n := 0
	for take in 2:
		await _blank()
		Run.FLAMES.clear()
		P.position = c
		var spots := [Vector2(-.95, -.95) * E * .97, Vector2(-.5, .45) * E, Vector2(.62, -.2) * E, Vector2(.85, .95) * E * .98] if take == 0 else [Vector2(1.25, -.45) * E]
		var row: Array = spots.map(func(p): return _doll(p, "normal", "spiker" if int(p.x) % 2 else "pebble"))
		for e in row: e.rotation_face = (c - e.position).angle()
		_point(Vector2(150, -30))
		await t.step(6)
		if el == "fire":
			row[0].st.fire = 4.0
			row[0].burn_dps = 2.0
			row[0].burn_stacks = 1
		var secs: float = {"plant": 3.0, "sand": 4.0, "steam": 5.6, "frost": 2.9, "water": 3.0, "light": 1.6}.get(el, 2.3)
		for i in int(secs * 30):
			if i == 4:
				Novas.open(el, c, E if not el in ["steam", "light"] else FAR, 5.0, _runed(["seeking"]), 1.0, el == "water")
				Run.NOVAS[-1].seed = 211 + take * 37
			if el == "sand" and i == 34: for e in row: e.sp = 80.0
			if el == "plant" and i == 50 and take == 0: Combat.shove(row[2], 600, -200)
			P.position = c
			P.hp = P.max
			for e in row: e.hp = 99999.0
			Run.TX.clear()
			cam.global_position = c + Vector2(0, 0)
			cam.reset_smoothing()
			await t.step(2)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/sknv-%s-%03d.jpg" % [LOOK, el, n], .92)
			n += 1
	t.check(true, "%s: filmed, %d frames" % [el, n])


func _cam(zoom: float) -> Camera2D:
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * zoom
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	DirAccess.make_dir_recursive_absolute(LOOK)
	return cam

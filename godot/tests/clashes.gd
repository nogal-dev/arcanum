extends "res://tests/lances.gd"
## Two orbs that meet in the air (v0.223, Clashes, ClashFX): node tools/godot/test.mjs clashes <part>
## meets: who is left, both ways round, and the pairs that do nothing; hot: what the red-hot rock does; halves: they stop steps, and go; rod: whom it cuts; turn: where the fire
## goes; book: nothing is learnt and nothing dodged; panel: the one that throws; solo-<mine>-<theirs>[-<degrees>]: filmed.
const CL_PARTS := ["meets", "hot", "halves", "rod", "turn", "book", "panel"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _cfilm(a.get_slice("-", 1), a.get_slice("-", 2), float(a.get_slice("-", 3)) if a.get_slice_count("-") > 3 else 0.0)
			return
	var only := args.filter(func(a): return a in CL_PARTS)
	for part in CL_PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_c_" + part)


func _clean() -> void:
	super()
	Clashes.wipe()


func _yours(el: String, way := Vector2.RIGHT) -> Dictionary:
	var P: Player = t.player()
	Spells._orb(el, 100.0, _plain(), P.x + way.x * 300, P.y + way.y * 300)
	return Run.PR[-1]


## One of theirs, coming at you from `far` away.
func _shot(el: String, far := 330.0, way := Vector2.RIGHT, aside := 0.0) -> Dictionary:
	var P: Player = t.player()
	var at := P.position + way * far + way.orthogonal() * aside
	var v: Vector2 = -way * 260 * (1 + MagicData.EL_SPEED.get(el, 0.0))
	Run.PR.append(Spells.proj({"team": "enemy", "x": at.x, "y": at.y, "vx": v.x, "vy": v.y, "life": 2.5, "el": el, "dmg": 10.0, "r": 7.0, "child": true}))
	return Run.PR[-1]


func _until(what: Callable, n := 90) -> bool:
	for i in n:
		if what.call(): return true
		await t.step(1)
	return what.call()


func _c_meets() -> void:
	await _open()
	for k: String in ClashData.PAIRS:
		for turned in 2:
			_clean()
			await t.step(2)
			var a := k.get_slice("-", turned)
			var b := k.get_slice("-", 1 - turned)
			var p := _yours(a)
			var q := _shot(b)
			var met: bool = await _until(func(): return p.has("met") and q.has("met"))
			var left: Array = [p, q].filter(func(o): return o.life > 0).map(func(o): return o.el)
			var want: Array = {"earth-fire": ["earth"], "steel-earth": ["steel"], "sand-lightning": [], "wind-fire": ["fire"]}[k]
			t.check(met and left == want, "yours %s, theirs %s: left %s, it should be %s" % [a, b, left, want])
			if k == "steel-earth" and turned == 0: t.check(p.pierce == 0, "the blade has spent its going through one")
	for two in [["water", "fire"], ["light", "fire"], ["fire", "fire"], ["plant", "wind"]]:
		_clean()
		await t.step(2)
		var p := _yours(two[0])
		var q := _shot(two[1])
		await _until(func(): return p.x > q.x + 30)
		t.check(p.life > 0 and q.life > 0 and not p.has("met"), "%s and %s cross without touching" % two)
	_clean()
	await t.step(2)
	var p := _yours("earth")
	var q := _shot("fire", 330.0, Vector2.RIGHT, 24.0)
	await _until(func(): return p.x > q.x + 30)
	t.check(not p.has("met"), "half a square aside, they don't touch")


func _c_hot() -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	await t.step(2)
	var e := _doll(Vector2(380, 0))
	_yours("earth")
	_shot("fire", 300.0)
	await _until(func(): return e.hp < 99999.0, 120)
	t.check(e.st.fire > 0, "whoever the red-hot rock strikes burns")
	t.check(Clashes.marks.any(func(m): return m.k == "smash"), "and it breaks red hot")
	_clean()
	await t.step(2)
	P.hp = P.max
	P.st.fire = 0.0
	_yours("fire")
	_shot("earth", 300.0)
	await _until(func(): return P.hp < P.max, 150)
	t.check(P.hp < P.max and P.st.fire > 0, "theirs, through your fire, burns you")
	P.st.fire = 0.0
	P.hp = P.max
	# the walls break it the same, and it goes red hot for nobody else
	t.check(Run.PR.is_empty(), "and there it ends")


func _c_halves() -> void:
	await _open()
	_clean()
	await t.step(2)
	_yours("steel")
	_shot("earth", 320.0)
	await _until(func(): return Clashes.halves.size() == 2)
	t.check(Clashes.halves.size() == 2, "two halves")
	if Clashes.halves.size() < 2: return
	var h: Array = Clashes.halves.duplicate()
	t.check(absf(h[0].p.y - h[1].p.y) > 50, "one to each side: %d apart" % absf(h[0].p.y - h[1].p.y))
	await t.step(45)
	t.check(is_instance_valid(h[0].body) and is_instance_valid(h[1].body), "down, they are solid")
	# thrown against one
	var e := _doll(h[0].p - t.player().position - Vector2(70, 0))
	await t.step(2)
	Combat.shove(e, 700, 0)
	Crash.fling(e, Crash.HARD)
	await t.step(25)
	t.check(h[0].broke >= 0 and e.hp < 99999.0, "whoever is thrown against one is hurt, and it breaks")
	t.check(h[1].broke < 0, "the other stays")
	await t.step(60)
	t.check(Clashes.halves.size() == 1, "and it is gravel")
	h[1].till = Run.time
	await t.step(50)
	t.check(Clashes.halves.is_empty() and not is_instance_valid(h[1].body), "the other goes by itself when its time comes")


func _c_rod() -> void:
	await _open()
	var P: Player = t.player()
	for who in ["foe", "you", "nobody"]:
		_clean()
		await t.step(2)
		P.hp = P.max
		var home := P.position
		_yours("sand")
		_shot("lightning", 320.0)
		await _until(func(): return Clashes.rods.size() == 1)
		t.check(Clashes.rods.size() == 1 and Run.PR.is_empty(), "both end, and there is a rod")
		if Clashes.rods.is_empty(): continue
		var r: Dictionary = Clashes.rods[0]
		await t.step(40)
		t.check(r.broke < 0, "it stays there")
		match who:
			"foe":
				var e := _doll(r.p - P.position - Vector2(50, 0))
				for i in 40:
					e.position.x += 2
					await t.step(1)
				t.check(r.broke >= 0 and absi(_lost(e) - 30) <= 1, "whoever runs into it is cut: %d, it should be 30" % _lost(e))
			"you":
				P.position = r.p
				await t.step(2)
				t.check(r.broke >= 0 and P.hp < P.max, "so are you")
				P.position = home
			"nobody":
				r.till = Run.time
				await t.step(2)
				t.check(r.broke >= 0 and r.way == null, "with nobody, it breaks by itself")
				await t.step(80)
				t.check(Clashes.rods.is_empty(), "and nothing is left")
	P.hp = P.max


func _c_turn() -> void:
	await _open()
	for aside in [-8.0, 8.0]:
		_clean()
		await t.step(2)
		_yours("wind")
		var q := _shot("fire", 320.0, Vector2.RIGHT, aside)
		await _until(func(): return q.has("turned") and not q.has("swing"))
		var v := Vector2(q.vx, q.vy)
		# (theirs was going left: it goes back askew)
		var off := rad_to_deg(v.angle())
		t.check(absf(off) >= 39 and absf(off) <= 61, "let go %d degrees off" % off)
		t.check(signf(off) == -signf(aside), "round the side it grazed")
		t.check(q.team == "enemy" and q.life > 0, "it is still whoever threw it's")
		await _until(func(): return not Run.PR.has(q))
		t.check(Run.FX.any(func(f): return f.type == "burst" and f.el == "fire"), "and it bursts where it lands")
	# it can strike one of theirs
	_clean()
	await t.step(2)
	_yours("wind")
	var q := _shot("fire", 320.0, Vector2.RIGHT, 8.0)
	await _until(func(): return q.has("turned") and not q.has("swing"))
	var e := _doll(Vector2(q.x, q.y) + Vector2(q.vx, q.vy).normalized() * 80 - t.player().position)
	await t.step(30)
	t.check(e.hp < 99999.0, "on the way, one of their own")
	# yours, turned by their wind
	_clean()
	await t.step(2)
	var p := _yours("fire")
	_shot("wind", 320.0)
	await _until(func(): return p.has("turned") and not p.has("swing"))
	e = _doll(Vector2(p.x, p.y) + Vector2(p.vx, p.vy).normalized() * 80 - t.player().position)
	await t.step(30)
	t.check(absi(_lost(e) - 100) < 12, "yours strikes as ever: %d" % _lost(e))


func _c_book() -> void:
	await _open()
	_clean()
	await t.step(2)
	var had: String = JSON.stringify(Save.d.xp)
	for k in ["sand-lightning", "steel-earth"]:
		_yours(k.get_slice("-", 0))
		_shot(k.get_slice("-", 1), 180.0)
		await t.step(40)
	t.check(JSON.stringify(Save.d.xp) == had, "striking an orb teaches nothing, nor is it a dodge")


func _c_panel() -> void:
	await _open()
	_clean()
	await t.step(2)
	t.main.world.add_creature(Clashes.thrower("fire", t.player().position + Vector2(336, 0), 3))
	await t.step(10)
	t.check(Run.PR.size() == 1 and Run.PR[0].el == "fire" and Run.PR[0].team == "enemy", "it throws one of fire")
	await t.step(110)
	t.check(Run.time > 0 and Run.E.any(func(e): return e.has_meta("throws")), "and another")
	var p: Node = t.main.find_children("*", "", true, false).filter(func(n): return n.has_method("_thrower"))[0] if not t.main.find_children("*", "", true, false).filter(func(n): return n.has_method("_thrower")).is_empty() else null
	t.check(p != null, "the panel has it")
	if p == null: return
	_clean()
	await t.step(2)
	p._thrower("sand")
	t.check(Run.E.any(func(e): return e.has_meta("throws") and e.get_meta("throws") == "sand" and e.hp > 0), "from the panel too")


func _cfilm(a: String, b: String, deg: float) -> void:
	await _open()
	var P: Player = t.player()
	_clean()
	t.main.hud.hide()
	Run.quiet = true
	Run.banner.t = 0.0
	var way := Vector2.from_angle(deg_to_rad(deg))
	var c := P.position + Vector2(200, 0)
	P.position = c - way * 150
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * 2.2
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	await t.step(20)
	cam.global_position = c + way * 60
	var e := _doll(way * 330)
	var out := "C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look/clash-%s-%s-%d" % [a, b, int(deg)]
	DirAccess.make_dir_recursive_absolute(out)
	for f in DirAccess.get_files_at(out): DirAccess.remove_absolute(out + "/" + f)
	await t.step(3)
	P.iframes = 99.0
	_yours(a, way)
	_shot(b, 340.0, way, 5.0)
	# (a hundred and eighty frames: those of the clash, then the end of what is left)
	for i in 180:
		await t.step(1)
		if i == 110:
			for h in Clashes.halves: h.till = Run.time + .4
			for r in Clashes.rods:
				if deg == 0: e.position = r.p - Vector2(40, -6)
				else: r.till = Run.time + .3
		if i > 110 and i < 135 and deg == 0 and not Clashes.rods.is_empty(): e.position.x += 1.5
		if i % 2 == 0:
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [out, i / 2], .92)
	t.check(true, "filmed")

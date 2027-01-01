extends "res://tests/novas.gd"
## The runes on what is cast at once (v0.190, docs/runas-formas.md): node tools/godot/test.mjs nova_runes <part>
## seek, pace, pace2, edge, both: the nova's; born, over, link, far: Distance on orbs, lances, chains and traps; solo-<rune>-<form>-<element>: filmed, from close.
const NPARTS := ["seek", "seek2", "pace", "pace2", "edge", "both", "born", "over", "link", "far", "says"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _nfilm(a.get_slice("-", 1), a.get_slice("-", 2), a.get_slice("-", 3))
			return
	var only := args.filter(func(a): return a in NPARTS)
	for part in NPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_n" + part)


func _runed(runes: Array, el := "") -> Dictionary:
	var m := _plain()
	m.runes = runes
	if runes.has("inversion"):
		m.flip = Runes.pace(el, "nova")
		m.speed = m.flip - 1
	return m


func _blank() -> void:
	_clean()
	Run.LANCES.clear()
	Run.LINKS.clear()
	Umbra.clear()
	Run.FLAMES.clear()
	Spells.step_cd = 0.0
	await t.step(3)


func _nseek() -> void: await _tongues(["fire", "earth", "wind", "lightning", "steel", "plant"])
func _nseek2() -> void: await _tongues(["frost", "dark", "steam", "light", "water", "sand"])


## One inside, one just outside, one too far, and one just outside behind a wall is not asked here (Novas.lit is the beams' own).
func _tongues(els: Array) -> void:
	await _open()
	for el in els:
		for on in [false, true]:
			await _blank()
			var edge: float = FAR * (NovaData.KINDS[el].far if el in ["steam", "light"] else 1.0)
			var row := [_doll(Vector2(60, 0)), _doll(Vector2(0, edge * 1.3)), _doll(Vector2(0, -edge * 1.5 - 60))]
			_point(Vector2(100, 0))
			await t.step(1)
			Novas.open(el, t.player().position, FAR, 100.0, _runed(["seeking"] if on else []), 1.0, el in ["water", "light"])
			await _through(row, 380 if el == "steam" else 260)
			var got: Array = row.map(_lost)
			t.check(got[0] > 0 and (got[1] > 0) == (on or el == "steel") and got[2] == 0, "%s %s: %s" % [el, "seeking" if on else "plain", got])
			if on and el != "sand" and el != "steel" and el != "steam": t.check(got[1] >= got[0] * .45 and got[1] <= got[0] * 1.6, "%s: and as hard outside" % el)


func _npace() -> void: await _paces(MagicData.ELS.slice(0, 5) + ["light"])
func _npace2() -> void: await _paces(MagicData.ELS.slice(5) + ["dark"])


## How long until it has got to its edge, and the same damage as ever.
func _paces(els: Array) -> void:
	await _open()
	for el in els:
		var secs := []
		var hurt := []
		for on in [false, true]:
			await _blank()
			var row := [_doll(Vector2(70, 0)), _doll(Vector2(-50, 60))]
			_point(Vector2(100, 0))
			await t.step(1)
			var w := Novas.open(el, t.player().position, FAR, 100.0, _runed(["inversion"] if on else [], el), 1.0, el in ["water", "light"])
			var till: float = Novas._opens(w)
			var at: Array = row.map(func(e): return e.position)
			var n := 0
			var s := 0
			while n < 420 and (not Run.NOVAS.is_empty() or n < 200):
				for k in 2:
					_bare(row[k])
					row[k].st.plant = 0.0
					row[k].position = at[k]
				await t.step(1)
				n += 1
				if s == 0 and w.t >= till: s = n
			secs.append(s / 60.0)
			hurt.append(row.map(_lost))
		var want: float = secs[0] / Runes.pace(el, "nova")
		t.check(absf(secs[1] - want) < .06, "%s: open in %.2f s, %.2f with the rune" % [el, secs[0], secs[1]])
		t.check(absf(hurt[0][0] - hurt[1][0]) <= 2 + hurt[0][0] * .12, "%s: it hurts the same %s" % [el, hurt])


func _nedge() -> void:
	await _open()
	var P: Player = t.player()
	var c := P.position
	for el in MagicData.ELS + MagicData.LATE:
		for near in [true, false]:
			await _blank()
			P.position = c
			_doll(Vector2(-60, 0) if near else Vector2(-600, 0))
			_point(Vector2(200, 0))
			await t.step(1)
			Novas.open(el, c, FAR, 10.0, _runed(["step"]), 1.0, el in ["water", "light"])
			for i in 60: await t.step(1)
			var went := P.position.x - c.x
			if near: t.check(went > FAR * .6 and went <= FAR + 2, "%s: at its edge (%d)" % [el, went])
			else: t.check(absf(went) < 12, "%s: nobody, and you stay" % el)
	P.position = c


func _nboth() -> void:
	await _open()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		await _blank()
		_slot_nova(el, ["gemini"])
		_point(Vector2(200, 0))
		await t.step(1)
		P.mana = P.max_mana
		Run.cds[0] = 0.0
		Spells.cast_slot(0, P.aim.x, P.aim.y)
		var at: Array = Run.NOVAS.map(func(w): return Vector2(w.x - P.x, w.y - P.y).round())
		t.check(at.size() == 2 and at[0].length() < 3 and absf(at[1].x - 144) < 3, "%s: one on you and one at three squares %s" % [el, at])
		t.check(Run.NOVAS.all(func(w): return absf(w.base - MagicData.FORM_BASE.nova.dmg * .6) < .5), "%s: at 60%%" % el)


func _slot_nova(el: String, runes: Array, form := "nova") -> void:
	for k in MagicData.ELS + MagicData.LATE + MagicData.FORM_BASE.keys():
		Save.d.xp[k] = maxf(Save.d.xp.get(k, 0), Rules.xp_for_level(k, 6))
		if not Save.d.seen.has(k): Save.d.seen.append(k)
	Rules.invalidate()
	Save.d.runes = {"can": true, "have": RuneData.ORDER.duplicate(), "unread": [], "on": {el + ":" + form: runes}, "chests": []}
	Save.d.slots[0] = {"el": el, "form": form, "inf": null}


func _shoot(el: String, form: String, runes: Array, to: Vector2) -> void:
	var P: Player = t.player()
	_slot_nova(el, runes, form)
	P.mana = P.max_mana
	P.aim = P.position + to
	Run.cds[0] = 0.0
	Spells.cast_slot(0, P.aim.x, P.aim.y)


func _nborn() -> void:
	await _open()
	var P: Player = t.player()
	for form in ["orb", "lance"]:
		for el in MagicData.ELS + MagicData.LATE:
			await _blank()
			var row := [_doll(Vector2(110, 0)), _doll(Vector2(330, 0))]
			for e in row: e.position.y = P.y
			_shoot(el, form, ["distance"], Vector2(220, 0))
			await t.step(90)
			t.check(_lost(row[0]) == 0 and _lost(row[1]) > 0, "%s %s: past the near one, and on to the far one %s" % [el, form, row.map(_lost)])


## A wall between: the plain one stops at it, this one starts on its other side.
func _nover() -> void:
	await _open()
	var P: Player = t.player()
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK | Zone.L_MAGIC
	var s := CollisionShape2D.new()
	s.shape = RectangleShape2D.new()
	s.shape.size = Vector2(30, 300)
	b.add_child(s)
	b.position = P.position + Vector2(110, 0)
	Run.zone.add_child(b)
	await t.step(2)
	t.check(Run.zone.blocks_magic(b.position, 6), "a wall")
	for form in ["orb", "lance", "chain", "trap"]:
		for on in [false, true]:
			await _blank()
			var e := _doll(Vector2(250, 0))
			e.position.y = P.y
			_shoot("fire", form, ["distance"] if on else [], Vector2(190, 0) if form in ["orb", "lance"] else Vector2(250, 0))
			await t.step(110)
			if form == "trap": continue
			t.check((_lost(e) > 0) == on, "%s %s: %d" % [form, "with it" if on else "without", _lost(e)])
	# aimed inside the wall itself, it is born on your side
	await _blank()
	_shoot("fire", "orb", ["distance"], Vector2(110, 0))
	t.check(Run.PR.size() == 1 and Run.PR[0].x < b.position.x - 15, "never inside it")
	b.queue_free()


func _nlink() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		await _blank()
		var row := [_doll(Vector2(70, 60)), _doll(Vector2(330, 0)), _doll(Vector2(400, 40))]
		_shoot(el, "chain", ["distance"], Vector2(330, 0))
		await t.step(200)
		var got: Array = row.map(_lost)
		t.check(got[0] == 0 and got[1] > 0, "%s: from whoever you aim at %s" % [el, got])


func _nfar() -> void:
	await _open()
	var P: Player = t.player()
	for on in [false, true]:
		await _blank()
		_shoot("fire", "trap", ["distance"] if on else [], Vector2(700, 0))
		var d: float = Run.TR[0].x - P.x if not Run.TR.is_empty() else 0.0
		t.check(d > 640 if on else d < 480, "a trap at %d" % d)


func _nsays() -> void:
	for id in RuneData.ORDER:
		for form in ["orb", "lance", "nova", "chain", "trap", "shield"]:
			t.check(Runes.fits(id, form) and Runes.says(id, "fire", form) != "", "%s on %s" % [id, form])
	print("   ", Runes.says("inversion", "fire", "nova"), " / ", Runes.says("inversion", "earth", "nova"), " / ", Runes.says("seeking", "fire", "nova"))


func _nfilm(rune: String, form: String, el: String) -> void:
	await _open()
	var P: Player = t.player()
	var c: Vector2 = P.position
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	var away: bool = form != "nova"
	cam.zoom = Vector2.ONE * (1.5 if away else 1.7)
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	DirAccess.make_dir_recursive_absolute(LOOK)
	var n := 0
	for take in 2:
		P.position = c
		Spells.step_cd = 0.0
		for q in ([Vector2(70, -30), Vector2(-60, 50), Vector2(140, 60), Vector2(-120, -80), Vector2(20, -145)] if not away else [Vector2(90, 40), Vector2(290, 10), Vector2(370, -40), Vector2(400, 60)]):
			_doll(q, "normal", "spiker" if int(q.x) % 3 == 0 else "pebble")
		for i in 8: n = await _snap(cam, c + (Vector2(190, 0) if away else Vector2(30, 0)), rune, form, el, n)
		_shoot(el, form, [rune], Vector2(215, 8) if away and form != "chain" else Vector2(290, 10) if away else Vector2(200, 20))
		for w in Run.NOVAS + Run.LANCES + Run.LINKS: w.base = 5.0
		for i in int((2.6 if form == "nova" else 1.7) * 30): n = await _snap(cam, c + (Vector2(190, 0) if away else Vector2(30, 0)), rune, form, el, n)
		_clean()
		Run.LANCES.clear()
		Run.LINKS.clear()
	t.check(n > 60, "filmed %d" % n)


func _snap(cam: Camera2D, at: Vector2, rune: String, form: String, el: String, n: int) -> int:
	cam.global_position = at
	cam.reset_smoothing()
	for e in Run.E: if e.hp > 0: e.hp = 99999.0
	Run.TX.clear()
	await t.step(2)
	t.main.get_viewport().get_texture().get_image().save_jpg("%s/nrune-%s-%s-%s-%03d.jpg" % [LOOK, rune, form, el, n], .92)
	return n + 1

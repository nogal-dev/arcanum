extends "res://tests/orbits.gd"
## The runes on what you hold, channels and orbits (v0.191, HeldRunes, docs/runas-formas.md): node tools/godot/test.mjs held_runes <part>
## hinv, hinv2: the orbits' pace and the same damage; hseek, hsand: channels that bend; hfar: from a circle; hecho, hecho2: again by itself;
## htrail: patches; hstep; hbar: all from the bar, each element; hsays. solo-<rune>-<form>-<element>: filmed, from close.
const HPARTS := ["hinv", "hinv2", "hinv3", "hinv4", "hseek", "hsand", "hfar", "hecho", "hecho2", "htrail", "htrail2", "hstep", "hbar", "hbar2", "hbar3", "hbar4", "hbar5", "hbar6", "hsays"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _hfilm(a.get_slice("-", 1), a.get_slice("-", 2), a.get_slice("-", 3))
			return
	var only := args.filter(func(a): return a in HPARTS)
	for part in HPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _with(runes: Array, el := "", form := "orbit") -> Dictionary:
	var m := _plain()
	m.runes = runes
	if runes.has("inversion"):
		m.flip = Runes.pace(el, form)
		m.speed = m.flip - 1
	return m


func _fresh() -> void:
	_clean()
	HeldRunes.wipe()
	Run.SU.clear()
	Umbra.clear()
	Spells.step_cd = 0.0
	await t.step(3)


func _hinv() -> void: await _laps(["fire", "water", "earth"])
func _hinv3() -> void: await _laps(["wind", "lightning", "steel"])
func _hinv2() -> void: await _laps(["plant", "frost", "sand"])
func _hinv4() -> void: await _laps(["steam", "light", "dark"])

func _laps(els: Array) -> void:
	await _open()
	for el in els:
		var got := []
		for on in [false, true]:
			await _fresh()
			var e := _doll(Vector2(72, 0))
			await t.step(1)
			await _turn(el, 180, _pin([e]), _with(["inversion"] if on else [], el))
			var was := e.hp
			await _turn(el, 480, _pin([e]), _with(["inversion"] if on else [], el))
			got.append(roundi((was - e.hp) / 8))
		t.check(absf(got[0] - got[1]) <= got[0] * .22 + 4, "%s: as much a second at the other pace %s" % [el, got])


func _hseek() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		if el == "sand": continue
		var got := []
		var d: float = minf(170, ChannelData.KINDS[el].reach * .72)
		for on in [false, true]:
			await _fresh()
			var e := _doll(Vector2(d, 0).rotated(.36))
			await t.step(1)
			await _keep(el, Vector2(200, 0), 110, _pin([e]), _with(["seeking"] if on else []))
			got.append(_lost(e))
		t.check(got[1] > 45 and (got[1] > got[0] * 1.15 or el in ["plant", "steam"]), "%s bends to him %s" % [el, got])
	await _fresh()
	var far := _doll(Vector2(170, 0).rotated(.9))
	await _keep("frost", Vector2(200, 0), 60, _pin([far]), _with(["seeking"]))
	t.check(_lost(far) == 0, "but not to whoever is well off your aim")


## Half round is enough with it; without it, no; and a stroke that hardly bends closes nothing with either.
func _hsand() -> void:
	await _open()
	for on in [false, true]:
		for arc: float in [3.6, .8]:
			await _fresh()
			var e := _doll(Vector2(130, 0) + Vector2(-20, 0).rotated(arc / 2))
			await t.step(1)
			var shut := [false]
			await _keep("sand", func(i): return Vector2(130, 0) + Vector2(-62, 0).rotated(minf(i * .075, arc)), 80, func(_i): shut[0] = shut[0] or ch.w.s.shut != null, _with(["seeking"] if on else []))
			t.check(shut[0] == (on and arc > 3), "sand, %.1f round, %s: %s" % [arc, "seeking" if on else "plain", "closed" if shut[0] else "open"])


func _hfar() -> void:
	await _open()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		await _fresh()
		var near := _doll(Vector2(90, 0))
		var far := _doll(Vector2(300, 0))
		await t.step(1)
		var c := P.position
		var pin := _pin([near, far])
		var w := await _keep(el, (func(i): return Vector2(225, 44 * sin(i * .09))) if el == "sand" else Vector2(215, 0), 150, pin, _with(["distance"]))
		t.check(_lost(far) > 0 and _lost(near) == 0, "%s: past the near one, on the far one (%d, %d)" % [el, _lost(near), _lost(far)])
		t.check(P.position.distance_to(c) < 3 and w.at.distance_to(c) > 200, "%s: you stay, and it comes out over there" % el)
		await t.step(20)
	# beyond a wall
	await _fresh()
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK | Zone.L_MAGIC
	var s := CollisionShape2D.new()
	s.shape = RectangleShape2D.new()
	s.shape.size = Vector2(30, 300)
	b.add_child(s)
	b.position = P.position + Vector2(100, 0)
	Run.zone.add_child(b)
	await t.step(2)
	var o := _doll(Vector2(300, 0))
	await _keep("fire", Vector2(200, 0), 90, _pin([o]), _with(["distance"]))
	t.check(_lost(o) > 0, "and beyond a wall (%d)" % _lost(o))
	b.queue_free()


func _hecho() -> void: await _sounds("channel")
func _hecho2() -> void: await _sounds("orbit")

func _sounds(form: String) -> void:
	await _open()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		await _fresh()
		var c := P.position
		var e := _doll(Vector2(74, 0))
		await t.step(1)
		var hold_ := _pin([e])
		var pin := func(i: int) -> void:
			hold_.call(i)
			if i < 1000: P.position = c
		var m := _with(["resonance"])
		if form == "channel": await _keep(el, (func(i): return Vector2(100, 40 * sin(i * .09))) if el == "sand" else Vector2(200, 0), 90, pin, m)
		else: await _turn(el, 90, pin, m)
		var quiet := 0.0
		var costs := 0
		P.position = c + Vector2(-400, 0)
		P.thrust = Vector2.ZERO
		e.position = c + Vector2(74, 0)
		for i in 56:
			hold_.call(i)
			var m0 := P.mana
			await t.step(1)
			quiet = P.mana - m0
			P.mana = 40
		var before := _lost(e)
		var list: Array = Run.CHANS if form == "channel" else Run.ORBITS
		t.check(not list.any(func(w): return w.has("echo")), "%s: a second of quiet" % el)
		var seen := 0
		for i in 120:
			hold_.call(i)
			P.mana = 40
			await t.step(1)
			if P.mana - 40 < quiet - .05: costs += 1
			list = Run.CHANS if form == "channel" else Run.ORBITS
			if list.any(func(w): return w.has("echo") and w.ended < 0 and w.o.distance_to(c) < 14): seen += 1
		t.check(absf(seen - 90) < 8, "%s: again by itself, where you let go, as long (%.2f s)" % [el, seen / 60.0])
		if not (form == "orbit" and el in ["frost", "steam"]) and el != "steel": t.check(_lost(e) > before, "%s: and it hurts (%d more)" % [el, _lost(e) - before])
		t.check(costs > 80, "%s: it costs you (%d frames)" % [el, costs])
		await t.step(70)
		t.check(HeldRunes.echoes.is_empty(), "%s: and only once" % el)
		P.position = c


func _htrail() -> void: await _patches(MagicData.ELS.slice(0, 6))
func _htrail2() -> void: await _patches(MagicData.ELS.slice(6) + MagicData.LATE)

func _patches(els: Array) -> void:
	await _open()
	var P: Player = t.player()
	for el in els:
		await _fresh()
		var e := _doll(Vector2(90, 0))
		var c := P.position
		var pin := _pin([e])
		await _keep(el, (func(i): return Vector2(90, 34 * sin(i * .05))) if el == "sand" else Vector2(200, 0), 330, func(i):
			pin.call(i)
			P.position = c, _with(["trail"]))
		var n := func() -> int: return Run.ZN.filter(func(z): return z.t < z.life).size() + Run.SU.filter(func(z): return z.t > 0).size() + (Run.FLAMES.filter(func(f): return f.t < f.life).size() if el == "light" else 0)
		var a: int = n.call()
		t.check(a >= 1 and a <= (9 if el == "light" else 3), "%s channel: %d patches" % [el, a])
		await _fresh()
		P.position = c
		await _turn(el, 260, func(i): P.position = c + Vector2(-i * .9, 0), _with(["trail"]))
		a = n.call()
		t.check(a >= 1 and a <= 3, "%s orbit: %d where you trod" % [el, a])
		P.position = c


func _hstep() -> void:
	await _open()
	var P: Player = t.player()
	var c := P.position
	for form in ["channel", "orbit"]:
		await _fresh()
		P.position = c
		var e := _doll(Vector2(190, 0))
		await t.step(1)
		if form == "channel":
			await _keep("frost", Vector2(200, 0), 60, _pin([e]), _with(["step"]))
			t.check(P.position.distance_to(c) < 4, "not while you hold it")
			await t.step(4)
		else: await _turn("fire", 4, _pin([e]), _with(["step"]))
		var gap: float = P.position.distance_to(e.position) - P.r - e.r
		t.check(P.position.distance_to(c) > 90 and gap < 14, "%s: beside him (%d)" % [form, gap])
		P.position = c
		await _fresh()
		if form == "channel":
			await _keep("frost", Vector2(200, 0), 40, null, _with(["step"]))
			await t.step(4)
		else: await _turn("fire", 4, null, _with(["step"]))
		t.check(P.position.distance_to(c) < 4, "%s: with nobody there, you stay" % form)


func _hbar() -> void: await _bars("channel", MagicData.ELS.slice(0, 4))
func _hbar2() -> void: await _bars("channel", MagicData.ELS.slice(4, 8))
func _hbar3() -> void: await _bars("channel", MagicData.ELS.slice(8) + MagicData.LATE)
func _hbar4() -> void: await _bars("orbit", MagicData.ELS.slice(0, 4))
func _hbar5() -> void: await _bars("orbit", MagicData.ELS.slice(4, 8))
func _hbar6() -> void: await _bars("orbit", MagicData.ELS.slice(8) + MagicData.LATE)

## All of them on, one by one, from the bar.
func _bars(form: String, els: Array) -> void:
	await _open()
	_learned(12)
	var P: Player = t.player()
	var c := P.position
	for el in els:
		var out := []
		for r in RuneData.ORDER:
			await _fresh()
			P.position = c
			var row := [_doll(Vector2(80, 0)), _doll(Vector2(180, 20)), _doll(Vector2(290, 0))]
			Save.d.runes = {"can": true, "have": RuneData.ORDER.duplicate(), "unread": [], "on": {el + ":" + form: [r]}, "chests": []}
			Save.d.slots[0] = {"el": el, "form": form, "inf": null, "carry": []}
			Run.cds = [0.0, 0.0, 0.0, 0.0]
			var hold_ := 110 if el == "dark" and form == "orbit" else 60      # (a shadow takes its time to get round to them)
			for i in hold_ + 70:
				P.mana = P.max_mana
				P.hp = P.max
				t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < hold_, false, false, false], "aim": c + Vector2(180, 30 * sin(i * .1)), "run": false, "dash": false}
				await t.step(1)
			t.main.world.test_input = {}
			out.append(row.reduce(func(m, e): return m + _lost(e), 0))
		t.check(out.filter(func(n): return n > 0).size() >= 6, "%s %s: %s" % [el, form, out])
	P.position = c


func _hsays() -> void:
	for form in ["channel", "orbit"]:
		for r in RuneData.ORDER:
			t.check(Runes.fits(r, form) and Runes.says(r, "earth", form) != "", "%s on %s: %s" % [r, form, Runes.says(r, "earth", form)])


func _hfilm(rune: String, form: String, el: String) -> void:
	await _open()
	var P: Player = t.player()
	var c := P.position
	var far: bool = rune == "distance"
	var mid := Vector2(190, 0) if far else Vector2(60, 0)
	var cam := _camera(c + mid, 1.6)
	var foes := []
	for q in ([Vector2(90, 50), Vector2(330, 20), Vector2(370, -60)] if far else [Vector2(165, 62 if rune == "seeking" else 6), Vector2(95, -75), Vector2(-60, 50)] if form == "channel" else [Vector2(72, 20), Vector2(-50, -60), Vector2(190, 40)]):
		foes.append(_doll(q, "normal", "spiker" if foes.size() == 1 else "pebble"))
	var home: Array = foes.map(func(e): return e.position)
	await t.step(6)
	var hold_: float = 2.6 if rune != "trail" else 4.2
	var last := int((hold_ + (3.4 if rune == "resonance" else 1.2)) * 30)
	for i in last:
		for sub in 2:
			var s := i / 30.0 + sub / 60.0
			P.hp = P.max
			P.mana = P.max_mana
			if s < hold_:
				var m := _with([rune], el, form)
				if form == "channel":
					var to := Vector2(200, 0).rotated(.1 * sin(s * 1.5))
					if el == "sand": to = Vector2(130, 0) + Vector2(-62, 0).rotated(minf(s * 3.2, 3.9 if rune == "seeking" else TAU * 1.03))
					elif far: to = Vector2(215, 60 * sin(s * 1.6))
					Channels.hold(ch, el, 5.0, m, P.position + to, 1 / 60.0, 15.0)
				else: Orbits.hold(ch, el, 5.0, m, P.position + Vector2(190, 40), 1 / 60.0)
			if rune == "trail" and form == "orbit" and s < hold_: P.position = c + Vector2(-60 + s * 45, 0)
			elif rune == "resonance" and s > hold_ + .1: P.position = P.position.move_toward(c + Vector2(-70, -110), 3)
			elif rune != "step" and el != "steam": P.position = c
			for k in foes.size():
				foes[k].hp = 99999.0
				if not el in ["water", "wind", "steam", "earth"]: foes[k].position = home[k]
			cam.global_position = c + mid
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/hrune-%s-%s-%s-%03d.jpg" % [LOOK, rune, form, el, i], .92)
	t.check(true, "filmed")

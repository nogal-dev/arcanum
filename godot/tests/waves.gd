extends "res://tests/channels.gd"
## The twelve waves (v0.211, Waves, WaveFX): node tools/godot/test.mjs waves <part>
## weach: what every one takes from one alone; then one element each, with what is its own; wstrong: on elites and masters; wwalls, wrunes, wmiles; wbar: from the bar;
## solo-<element>[-wall]: that one alone, from close, for a video; wframes: how long a frame takes.
const WPARTS := ["weach", "wfire", "wwater", "wride", "wearth", "wwind", "wlightning", "wsteel", "wplant", "wfrost", "wsand", "wsteam", "wlight", "wdark", "wstrong", "wwalls", "wrunes", "wseek", "wmiles", "wbar", "wbar2", "wbook", "wframes", "wframes2"]
const NORMAL := 900.0 / 7      # (a normal hit takes 100)

var walls := []


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _wfilm(a.get_slice("-", 1), a.get_slice_count("-") > 2)
			return
	var only := args.filter(func(a): return a in WPARTS)
	for part in WPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	t.player().position += Vector2(190, 0)
	for k in Save.d.picks.keys(): if k.begins_with("wave"): Save.d.picks.erase(k)
	for f in ["wave"] + MagicData.ELS + MagicData.LATE:
		if not Save.d.seen.has(f): Save.d.seen.append(f)
		Save.d.xp[f] = Rules.xp_for_level(f, 3)
	Rules.invalidate()


func _learned(level := 12) -> void:
	for f in MagicData.FORM_BASE: Save.d.xp[f] = maxf(Save.d.xp.get(f, 0.0), Rules.xp_for_level(f, level))
	for f in MagicData.FORM_BASE: if not Save.d.seen.has(f): Save.d.seen.append(f)
	for el in MagicData.ELS + MagicData.LATE: Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, level))
	Rules.invalidate()


func _clean() -> void:
	super()
	Waves.wipe(Run.WAVES)
	Run.WAVES.clear()
	Run.SU.clear()
	Run.WV.clear()
	for l in walls: l.queue_free()
	walls.clear()
	for e in Run.E: for k in ["borne", "feared", "scared", "snowed", "dune"]: if e.has_meta(k): e.remove_meta(k)


func _doll(off: Vector2, tier := "normal", id := "pebble") -> Enemy:
	var e := super(off, tier, id)
	e.aggro = true
	return e


func _block(c: Vector2, half: Vector2) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK | Zone.L_MAGIC
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = half * 2
	s.shape = r
	b.add_child(s)
	b.position = c
	var d := Polygon2D.new()      # (seen in the films)
	for k: Array in [[2.0, Color("#1f1a14")], [0.0, Color("#7c776c")], [-6.0, Color("#969082")]]:
		var q := Polygon2D.new()
		q.polygon = PackedVector2Array([-half - Vector2.ONE * k[0], Vector2(half.x + k[0], -half.y - k[0]), half + Vector2.ONE * k[0], Vector2(-half.x - k[0], half.y + k[0])])
		q.color = k[1]
		d.add_child(q)
	b.add_child(d)
	t.main.world.add_child(b)
	walls.append(b)


func _send(el: String, to := Vector2(300, 0), mods := {}) -> Dictionary:
	var P: Player = t.player()
	Waves.aim = P.position + to
	return Waves.open(el, P.position, to.angle(), NORMAL, mods if not mods.is_empty() else _plain())


## For n frames, and each of them: you whole, and what else `f` says.
func _go(n: int, f = null, move := Vector2.ZERO, aim := Vector2(300, 0)) -> void:
	var P: Player = t.player()
	for i in n:
		P.hp = P.max
		P.mana = P.max_mana
		t.main.world.test_input = {"move": move, "slots": [false, false, false, false], "aim": P.position + aim, "run": false, "dash": false}
		if f != null: f.call(i)
		await t.step(1)
	t.main.world.test_input = {}


func _weach() -> void:
	await _open()
	var want := {"fire": 90, "water": 70, "earth": 92, "wind": 70, "lightning": 65, "steel": 80, "plant": 110, "frost": 70, "sand": 65, "steam": 200, "light": 80, "dark": 65}
	for el in want:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(150 if el != "steam" else 50, 0))      # (the fog goes only where you go)
		await t.step(2)
		_send(el)
		var pin := _pin([e])
		await _go(150 if not el in ["plant", "steam"] else 280, pin if not el in ["water", "wind", "plant"] else null)
		print("    %s: %d" % [el, _lost(e)])
		t.check(el in ["plant", "steam"] and _lost(e) > 40 or absf(_lost(e) - want[el]) < 9, "%s: about %d (%d)" % [el, want[el], _lost(e)])


func _wfire() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(160, 0))
	var far := _doll(Vector2(160, 130))
	await t.step(2)
	var w := _send("fire")
	await _go(90, _pin([e, far]))
	t.check(_near(_lost(e), 90, 9) and _lost(far) == 0, "the flare takes 90 from whoever it goes over (%d, %d)" % [_lost(e), _lost(far)])
	# out across one edge
	for i in 50:
		e.position += Vector2(0, 2.2)
		e.kx = 0
		e.ky = 0
		await t.step(1)
	t.check(_near(_lost(e), 130, 14), "crossing its edge, 40 more (%d)" % _lost(e))
	var n := _lost(far)
	await _go(150)
	e.position = P.position + Vector2(160, 0)
	n = _lost(e)
	for i in 60:
		e.position += Vector2(0, 2)
		await t.step(1)
	t.check(_lost(e) - n < 12, "three seconds later they have gone out (%d)" % (_lost(e) - n))
	await _go(100)
	t.check(Run.WAVES.is_empty(), "and nothing is left")


func _wwater() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var row := [_doll(Vector2(90, -20)), _doll(Vector2(150, 30))]
	await t.step(2)
	_send("water")
	await _go(120)
	t.check(row.all(func(e): return e.position.x - P.position.x > 285), "it carries them all to the end (%s)" % [row.map(func(e): return roundi(e.position.x - P.position.x))])
	t.check(row.all(func(e): return not e.has_meta("borne")), "and leaves them there")
	_clean()
	await t.step(3)
	var e := _doll(Vector2(90, 0))
	_block(P.position + Vector2(240, 0), Vector2(20, 160))
	await t.step(2)
	_send("water")
	await _go(110)
	print("    against a wall: %d" % _lost(e))
	t.check(_lost(e) > 75 and e.position.x - P.position.x < 222, "against a wall it crushes them (%d, at %d)" % [_lost(e), e.position.x - P.position.x])


func _wride() -> void:
	await _open()
	_learned()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var from := P.position
	var e := _doll(Vector2(150, 0))
	Save.d.slots[0] = {"el": "water", "form": "wave", "inf": null, "carry": []}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	var rode := false
	for i in 130:
		P.hp = P.max
		P.mana = P.max_mana
		t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i in [2, 3, 4] or i in [9, 10, 11], i == 40, false, false], "aim": from + Vector2(300, 0), "run": false, "dash": false}
		await t.step(1)
		rode = rode or Waves.riding()
	t.main.world.test_input = {}
	t.check(rode, "a second press and you are on it")
	t.check(P.position.x - from.x > 230 and not Waves.riding(), "it takes you to the end, and puts you down (%d)" % (P.position.x - from.x))
	t.check(e.position.x > P.position.x, "with them before you")
	# a wall before it: you are put down safe
	_clean()
	await t.step(3)
	from = P.position
	_block(from + Vector2(180, 0), Vector2(20, 200))
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	for i in 100:
		P.mana = P.max_mana
		t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i in [2, 3, 4] or i in [9, 10, 11], false, false, false], "aim": from + Vector2(300, 0), "run": false, "dash": false}
		await t.step(1)
	t.main.world.test_input = {}
	t.check(P.position.x - from.x < 160 and P.position.x - from.x > 60 and not Waves.riding(), "before a wall it breaks with you on this side of it (%d)" % (P.position.x - from.x))


func _wearth() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(50, 0))
	var far := _doll(Vector2(285, 70))
	var side := _doll(Vector2(60, 70))
	await t.step(2)
	_send("earth")
	var down := 0
	for i in 120:
		await _go(1)
		if far.stun > .3: down += 1
	print("    near %d, far %d" % [_lost(near), _lost(far)])
	t.check(_lost(near) < 75 and _lost(far) > 120, "the farther the harder (%d, %d)" % [_lost(near), _lost(far)])
	t.check(_lost(side) == 0, "it starts narrow")
	t.check(down > 4, "and at the end it knocks them down")


func _wwind() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(170, 90))
	await t.step(2)
	var w := _send("wind")
	await _go(75, null, Vector2.ZERO, Vector2(190, 230))
	t.check(w.a > .5, "it turns toward where you aim (%.2f)" % w.a)
	t.check(_lost(e) > 60 and e.position.y - P.position.y > 110, "and sweeps them that way (%d, %s)" % [_lost(e), (e.position - P.position).round()])


func _wlightning() -> void:
	await _open()
	_clean()
	await t.step(3)
	var still := _doll(Vector2(125, 0))
	var runs := _doll(Vector2(40, 0))
	await t.step(2)
	_send("lightning")
	var pin := _pin([still])
	await _go(90, func(i):
		pin.call(i)
		runs.kx = 0
		runs.ky = 0
		runs.position = t.player().position + Vector2(minf(320, 48 + 285 * i / 62.0), 0))
	print("    still %d, running %d" % [_lost(still), _lost(runs)])
	t.check(_near(_lost(still), 65, 9), "one row each (%d)" % _lost(still))
	t.check(_lost(runs) > 120, "whoever runs straight away takes several (%d)" % _lost(runs))


func _wsteel() -> void:
	await _open()
	_learned()
	_clean()
	await t.step(3)
	var full := _doll(Vector2(200, -30))
	var hurt := _doll(Vector2(200, 30))
	hurt.hp = hurt.max * .1
	var hp := hurt.hp
	await t.step(2)
	_send("steel")
	await _go(20)
	t.check(_lost(full) == 0, "it takes its time to be made")
	await _go(50)
	print("    whole %d, nearly dead %d" % [_lost(full), hp - hurt.hp])
	t.check(_near(_lost(full), 80, 9) and hp - hurt.hp > 145, "80 with all its life, 160 nearly dead (%d, %d)" % [_lost(full), hp - hurt.hp])
	for tier in ["normal", "boss"]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(120, 0), tier)
		e.hp = 1.0
		await t.step(2)
		Save.d.slots[0] = {"el": "steel", "form": "wave", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		t.player().mana = t.player().max_mana
		Spells.cast_slot(0, t.player().x + 200, t.player().y)
		t.check(Run.cds[0] > 1, "it is spent")
		await _go(62)
		t.check((Run.cds[0] <= 0) == (tier == "normal"), "%s killed: %s" % [tier, "ready again at once" if tier == "normal" else "not with a master"])


func _wplant() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var row := [_doll(Vector2(110, 0)), _doll(Vector2(200, 10))]
	_block(P.position + Vector2(330, 0), Vector2(20, 260))
	await t.step(2)
	var w := _send("plant")
	await _go(100)
	t.check(w.s.on.size() == 2 and row.all(func(e): return e.position.distance_to(w.s.p) < 30), "it rolls them up (%d)" % w.s.on.size())
	await _go(40)
	t.check(not w.s.knocks.is_empty() and absf(angle_difference(w.a, PI)) < .6, "and comes back off the wall (%.2f)" % w.a)
	await _go(125)
	print("    each: %s" % [row.map(_lost)])
	t.check(w.ended >= 0 and row.all(func(e): return _lost(e) > 110), "it bursts (%s)" % [row.map(_lost)])
	t.check(row.all(func(e): return not e.has_meta("borne")), "and lets them go")


func _wfrost() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(170, 0))
	await t.step(2)
	var w := _send("frost")
	await _go(110, _pin([e]))
	t.check(_near(Combat.speed_factor(e, true), 1 / 3.0 * (1.0 if e.st.frost <= 0 else .5), .2) and Waves.pace(e) < .34, "they wade at a third (%.2f)" % Waves.pace(e))
	t.check(Waves.pace(P) == 1.0, "you don't")
	t.check(Waves.chills(e) == 2, "and your frost counts twice")
	await _go(60)
	t.check(not w.s.tracks.is_empty(), "they leave a trench")
	Run.PR.append(Spells.proj({"x": P.x + 30, "y": P.y, "vx": 200.0, "vy": 0.0, "el": "fire", "mods": _plain(), "dmg": 1.0, "base": 1.0}))
	await _go(20)
	t.check(w.s.melt >= 0 and Waves.pace(e) == 1.0, "fire melts it")


func _wsand() -> void:
	await _open()
	_learned()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	Save.d.slots[0] = {"el": "sand", "form": "wave", "inf": null, "carry": []}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	var aim := Vector2(300, 0)
	for i in 60:
		P.mana = P.max_mana
		t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i == 2 or i == 42, false, false, false], "aim": P.position + aim, "run": false, "dash": false}
		await t.step(1)
	var w: Dictionary = Run.WAVES[0]
	t.check(w.ended >= 0 and w.d < 200, "a second press stops it (%d)" % w.d)
	var e := _doll(Waves.tip(w) - P.position + Vector2(130, 0))
	await t.step(2)
	t.check(Waves.up(P) == 0, "not up yet")
	P.position = Waves.tip(w) - Vector2(16, 0)
	await _go(2)
	t.check(Waves.up(P) == 1.0 and Waves.up(e) == 0, "you climb it")
	var hp := e.hp
	Combat.hit_enemy(e, 100, "earth", _plain(), {"form": "orb"})
	print("    from above: %d" % (hp - e.hp))
	t.check(hp - e.hp > 110, "and hit harder from there")
	e.position = Waves.tip(w) - Vector2(30, 0)
	await _go(3)
	t.check(Waves.pace(e) < .3, "they hardly climb (%.2f)" % Waves.pace(e))
	await _go(430)
	t.check(Run.WAVES.is_empty(), "and it goes")


func _wsteam() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(70, 0))
	await t.step(2)
	var w := _send("steam")
	await _go(60, _pin([e]))
	t.check(Waves.bait(e, P) != P, "inside, they don't see you")
	t.check(_lost(e) > 15 and _lost(e) < 55, "and it scalds them (%d)" % _lost(e))
	var d: float = P.position.x - w.s.p.x
	await _go(60, null, Vector2(1, 0))
	t.check(absf(P.position.x - w.s.p.x - d) < 45 and Waves.inside(w, P.position), "it goes at your pace (%d)" % (P.position.x - w.s.p.x - d))
	P.position += Vector2(0, 260)
	await _go(3)
	t.check(Waves.bait(e, P) == P, "out of it, they do")
	await _go(300)
	t.check(Run.WAVES.is_empty(), "six seconds")


func _wlight() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	P.hp = P.max * .5
	P.st.fire = 3.0
	P.burn_stacks = 2
	var e := _doll(Vector2(150, 0))
	var hp := P.hp
	await t.step(2)
	_send("light")
	await t.step(60)
	t.check(P.hp - hp > P.max * .045 and P.st.fire <= 0, "as it goes by it heals you and puts you out (%.1f of %d)" % [P.hp - hp, P.max])
	t.check(_near(_lost(e), 80, 9), "and then takes 80 from them (%d)" % _lost(e))


func _wdark() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(120, 0), "normal", "spiker")
	await t.step(2)
	_send("dark")
	await _go(40)
	t.check(e.has_meta("scared"), "it frightens them")
	var d := e.position.distance_to(P.position)
	await _go(80)
	t.check(e.position.distance_to(P.position) > d + 60, "they run from you (%d, %d)" % [d, e.position.distance_to(P.position)])
	await _go(60)
	t.check(not e.has_meta("scared"), "for two seconds")
	e.position = P.position + Vector2(120, 0)
	_send("dark")
	await _go(40)
	t.check(not e.has_meta("scared"), "and not again so soon")


func _wstrong() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(3)
		var P: Player = t.player()
		var el_ := _doll(Vector2(140, -45), "elite")
		var boss := _doll(Vector2(160, 45), "boss")
		await t.step(2)
		_send(el)
		var held := 0
		for i in 150:
			await _go(1)
			if boss.has_meta("borne") or boss.has_meta("scared"): held += 1
		print("    %s: elite %d at %d, master %d at %d" % [el, _lost(el_), el_.position.x - P.position.x, _lost(boss), boss.position.x - P.position.x])
		t.check(held == 0, "%s: no master is carried off" % el)
		t.check(el == "steam" or _lost(boss) > 40, "%s: but it is hurt (%d)" % [el, _lost(boss)])


func _wwalls() -> void:
	await _open()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(3)
		_block(P.position + Vector2(170, 0), Vector2(18, 200))
		var behind := _doll(Vector2(240, 0))
		await t.step(2)
		var w := _send(el)
		await _go(100 if el != "plant" else 250)
		t.check(_lost(behind) == 0 and (w.d < 165 or el in ["plant", "steam"]), "%s: a wall stops it (%d, %d)" % [el, w.d, _lost(behind)])
	# between two walls: squeezed, and nobody behind them
	_clean()
	await t.step(3)
	_block(P.position + Vector2(170, -48), Vector2(120, 14))
	_block(P.position + Vector2(170, 48), Vector2(120, 14))
	var out := _doll(Vector2(170, 84))
	var in_ := _doll(Vector2(170, 0))
	await t.step(2)
	_send("fire")
	await _go(90, _pin([in_, out]))
	t.check(_lost(in_) > 80 and _lost(out) == 0, "in a corridor it keeps to it (%d, %d)" % [_lost(in_), _lost(out)])


func _wrunes() -> void:
	await _open()
	_learned()
	var P: Player = t.player()
	for el in MagicData.ELS + MagicData.LATE:
		for r in ["inversion", "distance", "resonance", "trail", "step", "gemini"]:
			_clean()
			await t.step(2)
			var e := _doll(Vector2(150, 0))
			await t.step(2)
			var from := P.position
			Save.d.slots[0] = {"el": el, "form": "wave", "inf": null, "carry": []}
			Save.d.runes = Save.d.get("runes", {})
			var m := _plain()
			m.runes = [r]
			if r == "inversion": m.speed = RuneData.FLIP.wave[el] - 1
			if r == "distance": m.at = P.position + Vector2(60, 0)
			Spells.step_cd = 0
			var w := _send(el, Vector2(300, 0), m)
			await _go(70 if el != "plant" else 245)
			if r == "step" and el != "steam": t.check(P.position.distance_to(from) > 30 or not w.ended >= 0, "%s with Step: beside it (%d)" % [el, P.position.distance_to(from)])
			P.position = from
	t.check(true, "every rune on every wave")


func _wseek() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(190, 120))
		await t.step(2)
		var m := _plain()
		m.runes = ["seeking"]
		_send(el, Vector2(300, 0), m)
		await _go(130 if el != "steam" else 200, _pin([e]))
		if el != "steam": t.check(_lost(e) > 20, "%s with Seeking bends to whoever is aside (%d)" % [el, _lost(e)])


func _wmiles() -> void:
	await _open()
	var all := []
	for m in MagicData.FORMS.wave.miles: all.append_array([m[1], m[3]])
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		_learned(32)
		await t.step(3)
		var row := [_doll(Vector2(120 if el != "steam" else 50, 0)), _doll(Vector2(200, 50)), _doll(Vector2(250, -40), "elite")]
		Save.d.slots[0] = {"el": el, "form": "wave", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		t.player().mana = t.player().max_mana
		Spells.cast_slot(0, t.player().x + 300, t.player().y)
		t.check(Run.WAVES.size() >= 1, "%s goes" % el)
		await _go(150)
		t.check(row.any(func(e): return _lost(e) > 0), "%s, with all its mastery (%s)" % [el, row.map(_lost)])


func _wbar() -> void: await _bar_wave(["fire", "water", "earth", "wind", "lightning", "steel"])
func _wbar2() -> void: await _bar_wave(["plant", "frost", "sand", "steam", "light", "dark"])
func _bar_wave(some: Array) -> void:
	await _open()
	_learned(6)
	var P: Player = t.player()
	for el in some:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(140 if el != "steam" else 50, 0))
		Save.d.slots[0] = {"el": el, "form": "wave", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		for i in 130:
			P.mana = P.max_mana
			P.hp = P.max
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < 20, false, false, false], "aim": P.position + Vector2(200, 0), "run": false, "dash": false}
			await t.step(1)
		t.main.world.test_input = {}
		t.check(_lost(e) > 0, "%s, from the bar (%d)" % [el, _lost(e)])
		t.check(Icons.of_spell(el, "wave") != null, "%s has its picture" % el)
		t.check(Spellbook.title(el, "wave") != "", "and its name: %s" % Spellbook.title(el, "wave"))


func _wbook() -> void:
	await _open()
	_learned(6)
	for el in MagicData.ELS + MagicData.LATE:
		var v := VBoxContainer.new()
		t.main.add_child(v)
		BookPages._does(v, el, "wave")
		t.check(v.get_child_count() > 3, "%s: its page" % el)
		v.queue_free()


func _wframes() -> void: await _wmeasure(["fire", "water", "earth", "wind", "lightning", "steel"])
func _wframes2() -> void: await _wmeasure(["plant", "frost", "sand", "steam", "light", "dark"])
func _wmeasure(some: Array) -> void:
	await _open()
	for el in some:
		_clean()
		await t.step(3)
		_send(el)
		await t.step(25)
		OrbFX.spent = 0
		var a := Time.get_ticks_usec()
		await t.step(50)
		print("    %-10s %.1f ms a frame, %.2f of them drawing" % [el, (Time.get_ticks_usec() - a) / 50000.0, OrbFX.spent / 50000.0])
	t.check(true, "measured")


# ---- for the videos

const WSCENES := {
	"fire": {"at": [["pebble", Vector2(130, -18)], ["spiker", Vector2(215, 22)]], "for": 5.4},
	"water": {"at": [["pebble", Vector2(110, -24)], ["spiker", Vector2(175, 26)]], "for": 3.0},
	"earth": {"at": [["pebble", Vector2(70, 0)], ["pebble", Vector2(165, 38)], ["spiker", Vector2(255, -40)]], "for": 4.2},
	"wind": {"at": [["pebble", Vector2(110, 20)], ["spiker", Vector2(170, -10)], ["pebble", Vector2(200, 60)]], "for": 2.2},
	"lightning": {"at": [["pebble", Vector2(60, 0)], ["spiker", Vector2(130, 40)], ["pebble", Vector2(205, -50)]], "for": 3.3},
	"steel": {"at": [["pebble", Vector2(120, -26)], ["spiker", Vector2(180, 30)], ["pebble", Vector2(250, -10)]], "for": 3.0},
	"plant": {"at": [["pebble", Vector2(110, 6)], ["spiker", Vector2(215, 20)]], "for": 5.6},
	"frost": {"at": [["pebble", Vector2(190, -40)], ["spiker", Vector2(250, 36)]], "for": 7.6},
	"sand": {"at": [["pebble", Vector2(140, -14)], ["spiker", Vector2(185, 24)]], "for": 8.0},
	"steam": {"at": [["pebble", Vector2(130, -34)], ["spiker", Vector2(185, 34)], ["pebble", Vector2(330, 0)]], "for": 7.0},
	"light": {"at": [["pebble", Vector2(130, -30)], ["spiker", Vector2(200, 20)]], "for": 2.4},
	"dark": {"at": [["pebble", Vector2(120, -36)], ["spiker", Vector2(170, 34)], ["pebble", Vector2(230, -10)]], "for": 4.0},
}


func _wfilm(el: String, wall: bool) -> void:
	await _open()
	var P: Player = t.player()
	P.position -= Vector2(140, 0)
	var q: Dictionary = WSCENES[el]
	var c: Vector2 = P.position
	var cam := _camera(c, 1.9)
	var foes := []
	for a in q.at: foes.append(_doll(a[1], "normal", a[0]))
	if wall or el == "plant": _block(c + Vector2(290, 0), Vector2(14, 170))
	if el == "plant":
		_block(c + Vector2(135, -132), Vector2(169, 12))
		_block(c + Vector2(135, 132), Vector2(169, 12))
	var home: Array = foes.map(func(e): return e.position)
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	if el == "steel": foes[2].hp = 5.0
	if el in ["frost", "sand", "steam", "dark"]: for e in foes: e.sp = 62.0      # (they come for you)
	if el == "light":
		P.st.fire = 9.0
		P.burn_stacks = 2
		P.burn_dps = .1
	var w := {}
	for i in int((q.for + .5) * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0 - .35
			P.hp = P.max * (.7 if el == "light" and s < .3 else 1.0)
			P.mana = P.max_mana
			var go := Vector2.ZERO
			if el == "steam" and s > .5 and s < 2.3: go = Vector2(.62, 0)
			if el == "frost" and s > 1.9 and s < 3.4: go = Vector2(.7, 0)
			if el == "sand" and w.get("ended", -1.0) >= 0 and P.position.x < Waves.tip(w).x - 12: go = Vector2(.8, 0)
			var aim: Vector2 = Vector2(300, 0) if el != "wind" else Vector2(300, 0) if s < .25 else Vector2(230, -230)
			t.main.world.test_input = {"move": go, "slots": [false, false, false, false], "aim": P.position + aim, "run": false, "dash": false}
			if w.is_empty() and s >= 0: w = _send(el)
			if el == "water" and not wall and s > .25 and s < .5 and not w.s.ride and Waves._near(w): Waves._on(w)
			if el == "sand" and s > .95 and w.ended < 0: w.s.stop = w.t
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				if el != "steel": e.hp = 99999.0
				if el in ["fire", "lightning", "steel", "light"] or (w.is_empty() or not w.met.has(e) and not e.has_meta("borne")) and el != "frost" and e.position.distance_to(home[k]) < 60 and el != "sand": e.position = home[k]
				if el == "fire" and k == 0 and s > 1.5: e.position = home[k] + Vector2(0, -minf(70, (s - 1.5) * 60))
			cam.global_position = c + Vector2(135, 0)
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/wave-%s%s-%03d.jpg" % [LOOK, el, "w" if wall else "", i], .92)
	t.main.world.test_input = {}
	t.check(true, "%s: filmed" % el)

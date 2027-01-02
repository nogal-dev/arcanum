extends "res://tests/waves.gd"
## The twelve beams (v0.213, Beams, BeamFX): node tools/godot/test.mjs beams <part>
## beach: what every one takes a second from one alone; then one element each, with what is its own; bstrong: on masters; bdistance...: each rune; bmiles; bbar: from the bar; bbook;
## solo-<element>[-two]: that one alone, from close, for a video; bframes: how long a frame takes.
const BPARTS := ["beach", "bfire", "bwater", "bearth", "bwind", "blightning", "bsteel", "bplant", "bfrost", "bsand", "bsteam", "blight", "bdark", "bstrong", "bdistance", "bresonance", "btrail", "bstep", "bgemini", "bseeking", "binversion", "bmiles", "bbar", "bbar2", "bbook", "bframes", "bframes2"]
const BASE := 50.0      # (a normal hit takes 100)


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _bfilm(a.get_slice("-", 1), a.get_slice_count("-") > 2)
			return
	var only := args.filter(func(a): return a in BPARTS)
	for part in BPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	for k in Save.d.picks.keys(): if k.begins_with("beam"): Save.d.picks.erase(k)
	if not Save.d.seen.has("beam"): Save.d.seen.append("beam")
	Save.d.xp.beam = Rules.xp_for_level("beam", 2)
	Rules.invalidate()


func _clean() -> void:
	super()
	Beams.wipe(Run.BEAMS)
	Run.BEAMS.clear()
	ch = {}


## Holding it for n frames toward `aim`.
func _beam(el: String, aim, n: int, f = null, mods := {}) -> Dictionary:
	var P: Player = t.player()
	for i in n:
		P.hp = P.max
		P.mana = P.max_mana
		if f != null: f.call(i)
		ch.held = ch.get("held", 0.0) + 1 / 60.0
		Beams.hold(ch, el, BASE, mods if not mods.is_empty() else _plain(), P.position + (aim.call(i) if aim is Callable else aim), 1 / 60.0, 20.0)
		await t.step(1)
	return ch.ws[0] if ch.has("ws") and not ch.ws.is_empty() else {}


func _rest(n: int, f = null) -> void:
	ch.held = 0.0
	await _go(n, f)


func _runed(r: String) -> Dictionary:
	var m := _plain()
	m.runes = [r]
	return m


func _beach() -> void:
	await _open()
	var want := {"fire": [40, 12], "water": [70, 8], "earth": [75, 8], "wind": [45, 6], "lightning": [65, 8], "steel": [50, 7], "plant": [45, 6], "frost": [55, 7], "sand": [64, 9], "steam": [70, 22], "light": [130, 9], "dark": [50, 8]}
	for el in want:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(150, 0))
		await t.step(2)
		var pin := _pin([e])
		var aim := Vector2(300 if el != "water" else 150, 0)
		await _beam(el, aim, 42 if el != "water" else 50, pin)
		var was := _lost(e)
		await _beam(el, aim, 60, pin)
		print("    %s: %d" % [el, _lost(e) - was])
		t.check(absf(_lost(e) - was - want[el][0]) <= want[el][1], "%s: about %d a second (%d)" % [el, want[el][0], _lost(e) - was])


func _bfire() -> void:
	await _open()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(250, 0))
	var off := _doll(Vector2(250, 78))
	var mid := _doll(Vector2(120, 0))
	await t.step(2)
	var pin := _pin([e, off, mid])
	await _beam("fire", Vector2(250, 0), 150, pin)
	t.check(_near(_lost(mid), 187, 14), "the line itself doesn't blow up: what the tip drew going by, once, and 40 a second (%d)" % _lost(mid))
	t.check(_lost(e) > 200 and _lost(e) < 330, "where its tip keeps still it does, once a second (%d)" % _lost(e))
	t.check(_lost(off) == 0, "a square round and no more (%d)" % _lost(off))
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(200, -100)), _doll(Vector2(200, 0)), _doll(Vector2(200, 100))]
	await t.step(2)
	pin = _pin(row)
	await _beam("fire", func(i): return Vector2(200, -130 + 2.6 * i), 100, pin)
	await _rest(50, pin)
	t.check(row.all(func(x): return _lost(x) > 85 and _lost(x) < 215), "drawn across three, each is blown up once (%s)" % [row.map(func(x): return roundi(_lost(x)))])


func _bwater() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(110, 0))
	var e := _doll(Vector2(300, 0))
	var wide := _doll(Vector2(300, 90))
	_block(t.player().position + Vector2(190, 0), Vector2(10, 60))
	await t.step(2)
	var pin := _pin([near, e, wide])
	var w: Dictionary = await _beam("water", Vector2(300, 0), 60, pin)
	t.check(_lost(near) == 0 and _lost(e) > 20, "over whoever is in between, and a wall, it hurts where it falls (%d, %d)" % [_lost(near), _lost(e)])
	t.check(_lost(wide) == 0, "not yet so wide (%d)" % _lost(wide))
	await _beam("water", Vector2(300, 0), 110, pin)
	t.check(_lost(wide) > 15, "two seconds later it is (%d)" % _lost(wide))
	var r := Beams.pool_r(w, w.s.pools[-1])
	await _beam("water", Vector2(300, -60), 20, pin)
	t.check(Beams.pool_r(w, w.s.pools[-1]) < r * .65, "moved, it starts small again")


func _bearth() -> void:
	await _open()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(150, 0))
	await t.step(2)
	var pin := _pin([e])
	await _beam("earth", Vector2(300, 0), 130, pin)
	t.check(Combat.speed_factor(e, true) < .3, "two seconds in it, hardly a step (%.2f)" % Combat.speed_factor(e, true))
	await _rest(6, pin)
	t.check(e.stun > .7 and e.stun < 1.1, "let go: a second on its knees (%.2f)" % e.stun)
	await _rest(80, pin)
	t.check(Combat.speed_factor(e, true) > .9 and e.stun <= 0, "and then it is over (%.2f)" % Combat.speed_factor(e, true))


func _bwind() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(340, 0))
	await t.step(2)
	var pin := _pin([e])
	await _beam("wind", Vector2(300, 0), 25, pin)
	var p := Spells.proj({"x": P.x + 20, "y": P.y, "vx": 300.0, "vy": 0.0, "r": 9.0, "el": "fire", "form": "orb", "team": "player", "dmg": 100.0, "life": 2.0, "mods": _plain()})
	Run.PR.append(p)
	await _beam("wind", Vector2(300, 0), 3, pin)
	t.check(p.vx > 560 and absf(p.dmg - 125) < 1, "an orb inside goes twice as fast and hits 25%% harder (%d, %d)" % [p.vx, p.dmg])
	_clean()
	await t.step(3)
	await _beam("wind", Vector2(300, 0), 25)
	p = Spells.proj({"x": P.x + 20, "y": P.y, "vx": 200.0, "vy": 0.0, "r": 9.0, "el": "fire", "form": "orb", "team": "player", "dmg": 100.0, "life": 2.0, "mods": _plain()})
	Run.PR.append(p)
	await _beam("wind", func(i): return Vector2.from_angle(i * .010) * 300, 40)
	t.check(absf(Vector2(p.vx, p.vy).angle() - .39) < .09, "turned slowly, it goes round with it (%.2f)" % Vector2(p.vx, p.vy).angle())
	_clean()
	await t.step(3)
	await _beam("wind", Vector2(300, 0), 25)
	p = Spells.proj({"x": P.x + 20, "y": P.y, "vx": 200.0, "vy": 0.0, "r": 9.0, "el": "fire", "form": "orb", "team": "player", "dmg": 100.0, "life": 2.0, "mods": _plain()})
	Run.PR.append(p)
	await _beam("wind", func(i): return Vector2.from_angle(i * .05) * 300, 24)
	t.check(Vector2(p.vx, p.vy).angle() < .45, "sharply, it slips out (%.2f)" % Vector2(p.vx, p.vy).angle())
	_clean()
	await t.step(3)
	await _beam("wind", Vector2(300, 0), 25)
	p = Spells.proj({"x": P.x + 300, "y": P.y + 4, "vx": -220.0, "vy": 0.0, "r": 9.0, "el": "fire", "form": "orb", "team": "enemy", "dmg": 10.0, "life": 3.0, "mods": null})
	Run.PR.append(p)
	await _beam("wind", Vector2(300, 0), 50)
	t.check(absf(p.y - P.y) > 40, "what they throw goes by at your side (%d)" % absf(p.y - P.y))


func _blightning() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	_block(P.position + Vector2(220, 0), Vector2(12, 200))
	var e := _doll(Vector2(120, 176))
	await t.step(2)
	var pin := _pin([e])
	var w: Dictionary = await _beam("lightning", Vector2(150, 90), 40, pin)
	t.check(w.s.nodes.size() >= 1 and w.s.pts.size() >= 3, "it bounces off a wall (%d points)" % w.s.pts.size())
	t.check(_lost(e) > 15, "and strikes whoever is on the way back (%d)" % _lost(e))
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(200, 50)), _doll(Vector2(200, -50))]
	await t.step(2)
	pin = _pin(row)
	Run.BEAMS.append({"el": "water", "ended": -1.0, "t": 9.0, "fresh": true, "s": {"pools": [{"p": P.position + Vector2(200, 0), "t": 5.0, "off": -1.0, "seed": 1}], "p": P.position + Vector2(200, 0)}, "mods": _plain(), "wide": 1.0, "o": P.position, "way": Vector2.RIGHT, "end": 200.0,
		"branch": [], "flash": -9.0, "tier": 0, "gone": 0.0})
	var wet: Dictionary = Run.BEAMS[0]
	await _beam("lightning", Vector2(300, 0), 60, func(i):
		pin.call(i)
		wet.fresh = true)
	t.check(row.all(func(x): return _lost(x) > 35), "in a puddle, all of them (%s)" % [row.map(func(x): return roundi(_lost(x)))])
	_clean()
	await t.step(3)
	var far := _doll(Vector2(260, 110))
	await t.step(2)
	pin = _pin([far])
	var nail := Beams._open("steel", P.position + Vector2(260, 100), P.position)
	nail.merge({"base": BASE, "mods": _plain()}, true)
	nail.s.merge({"n": P.position + Vector2(260, 100), "nailed": 0.0, "to": 0.0, "len": 300.0}, true)
	await _beam("lightning", Vector2(300, 0), 40, func(i):
		pin.call(i)
		nail.fresh = true)
	t.check(_lost(far) > 15, "metal draws it aside (%d)" % _lost(far))


func _bsteel() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var from := P.position
	var e := _doll(Vector2(90, 60))
	var far := _doll(Vector2(270, 24))
	await t.step(2)
	var pin := _pin([e, far])
	var w: Dictionary = await _beam("steel", Vector2(300, 0), 30, pin)
	var n: Vector2 = w.s.n
	t.check(w.s.nailed > 0 and n.distance_to(from + Vector2(300, 0)) < 12, "nailed where you aim")
	await _beam("steel", Vector2(300, 0), 50, func(i):
		pin.call(i)
		P.position = from + Vector2(0, 2.6 * i))
	t.check(w.s.n == n, "it stays there as you walk")
	t.check(_lost(e) > 45 and _lost(far) < _lost(e), "near you it cuts, by the blade hardly (%d, %d)" % [_lost(e), _lost(far)])
	_clean()
	await t.step(3)
	P.position = from
	e = _doll(Vector2(150, 0))
	await t.step(2)
	pin = _pin([e])
	await _beam("steel", Vector2(300, 0), 160, pin)
	var was := _lost(e)
	await _rest(40, pin)
	t.check(_near(_lost(e) - was, 140, 16), "back to your hand, 140 at its tightest (%d)" % (_lost(e) - was))


func _bplant() -> void:
	await _open()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(150, 0))
	await t.step(2)
	var pin := _pin([e])
	await _beam("plant", Vector2(300, 0), 120, pin)
	t.check(not Beams.dozes_now(e), "not before two and a half seconds")
	await _beam("plant", Vector2(300, 0), 85, pin)
	t.check(Beams.dozes_now(e), "asleep")
	var was := _lost(e)
	await _beam("plant", Vector2(300, 0), 30, pin)
	t.check(_lost(e) == was and Beams.dozes_now(e), "pollen neither hurts nor wakes it")
	Combat.hit_enemy(e, 100.0, "steel", _plain(), {"form": "orb", "no_proc": true})
	t.check(_near(_lost(e) - was, 150, 4) and not Beams.dozes_now(e), "another spell: half as much again, and awake (%d)" % (_lost(e) - was))
	was = _lost(e)
	Combat.hit_enemy(e, 100.0, "steel", _plain(), {"form": "orb", "no_proc": true})
	t.check(_near(_lost(e) - was, 105, 8), "only once (%d)" % (_lost(e) - was))


func _bfrost() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(150, 0))
	var side := _doll(Vector2(230, 50))
	await t.step(2)
	var pin := _pin([e, side])
	var w: Dictionary = await _beam("frost", Vector2(300, 0), 60, pin)
	await _rest(20, pin)
	t.check(Beams.stands(w) and w.s.wall.cells.size() > 8, "let go: a wall (%d blocks)" % (w.s.wall.cells.size() if w.s.wall else 0))
	t.check(e.frozen > 0 and side.frozen <= 0, "whoever was in it is frozen")
	var p := Spells.proj({"x": P.x + 200, "y": P.y + 70, "vx": 0.0, "vy": -200.0, "r": 7.0, "el": "fire", "form": "orb", "team": "enemy", "dmg": 10.0, "life": 2.0, "mods": null})
	Run.PR.append(p)
	await _rest(40, pin)
	t.check(not Run.PR.has(p) and p.y > P.y - 20, "what they throw stops in it")
	var was := [_lost(e), _lost(side)]
	ch.held = 0.0
	await _beam("frost", Vector2(300, 0), 3, pin)
	t.check(_near(_lost(e) - was[0], 80, 9) and _near(_lost(side) - was[1], 80, 9) and not Beams.stands(w), "pressed again, it bursts: 80 and 80 (%d, %d)" % [_lost(e) - was[0], _lost(side) - was[1]])
	_clean()
	await t.step(3)
	w = await _beam("frost", Vector2(300, 0), 60)
	e = _doll(Vector2(150, 70))
	e.sp = 60
	await _rest(150)
	t.check(e.position.y > P.y + 15, "one who wants to get through can't at first (%d)" % (e.position.y - P.y))
	await _rest(150)
	t.check(Run.BEAMS.is_empty(), "after four seconds it melts")


func _bsand() -> void:
	await _open()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(150, 0))
	await t.step(2)
	var pin := _pin([e])
	var hits: float = e.dmg
	await _beam("sand", Vector2(300, 0), 300, pin)
	t.check(_near(e.dmg / hits * 100, 60, 2), "its blows, down to 60%% (%.2f)" % (e.dmg / hits))
	var was := _lost(e)
	await _beam("sand", Vector2(300, 0), 60, pin)
	t.check(_near(_lost(e) - was, 90, 10), "and it hurts 90 a second by then (%d)" % (_lost(e) - was))
	await _rest(390, pin)
	t.check(_near(e.dmg, hits, .01), "six seconds later, as before")


func _bsteam() -> void:
	await _open()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(150, 0))
	await t.step(2)
	var pin := _pin([e])
	var w: Dictionary = await _beam("steam", Vector2(300, 0), 180, pin)
	t.check(_near(w.s.p * 100, 75, 4), "the pressure rises (%.2f)" % w.s.p)
	await _beam("steam", Vector2(0, 300), 12, pin)
	t.check(w.a < 1.1, "and it turns slower (%.2f)" % w.a)
	await _rest(60, pin)
	w = await _beam("steam", Vector2(300, 0), 2, pin)
	t.check(w.s.p > .2 and w.s.p < .42, "a second's rest takes half of it away (%.2f)" % w.s.p)
	await _beam("steam", Vector2(300, 0), 200, pin)
	t.check(ch.get("spent", false) and Run.BEAMS.all(func(b): return b.ended >= 0), "at the very top it bursts, and that's that until you press again")


func _blight() -> void:
	await _open()
	_clean()
	await t.step(3)
	var e := _doll(Vector2(150, 0))
	var by := _doll(Vector2(150, 55))
	await t.step(2)
	var pin := _pin([e, by])
	await _beam("light", Vector2(300, 0), 85, pin)
	var was := _lost(e)
	t.check(_lost(by) == 0, "not yet")
	await _beam("light", Vector2(300, 0), 12, pin)
	t.check(_lost(e) - was > 78 and _near(_lost(by), 40, 5), "it bursts: 80, and 40 to the one beside (%d, %d)" % [_lost(e) - was, _lost(by)])
	t.check(_near(Beams.mark(by).lit * 100, 48, 6), "who is half full (%.2f)" % Beams.mark(by).lit)
	await _beam("light", Vector2(300, 0), 125, pin)
	t.check(_lost(by) > 150, "the next time both go (%d)" % _lost(by))


func _bdark() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(170, 0))
	await t.step(2)
	await _beam("dark", Vector2(200, 0), 30)
	t.check(ch.ws[0].s.held.has(e), "held")
	await _beam("dark", func(i): return Vector2(200, 0).rotated(minf(1.2, i * .02)), 90)
	var v := e.position - P.position
	t.check(v.angle() > .8, "and goes where you aim (%.2f)" % v.angle())
	await _beam("dark", Vector2(200, 0).rotated(1.2), 75)
	t.check(not ch.ws[0].s.held.has(e), "three seconds at most")
	_clean()
	await t.step(3)
	e = _doll(Vector2(170, 0))
	_block(P.position + Vector2(310, 0), Vector2(14, 150))
	await t.step(2)
	await _beam("dark", Vector2(180, 0), 30)
	var was := _lost(e)
	await _beam("dark", Vector2(420, 0), 60)
	t.check(_lost(e) - was > 60, "against a wall, a crash on top (%d)" % (_lost(e) - was))


func _bstrong() -> void:
	await _open()
	for el in ["earth", "plant", "frost", "sand", "dark"]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(170, 0), "boss")
		await t.step(2)
		var at := e.position
		var hits: float = e.dmg
		await _beam(el, func(i): return Vector2(200, 0).rotated(.004 * i if el == "dark" else 0.0), 190 if el != "plant" else 215, _pin([e]) if el != "dark" else null)
		match el:
			"earth": t.check(Combat.speed_factor(e, true) > .5, "earth only slows a master (%.2f)" % Combat.speed_factor(e, true))
			"plant": t.check(not Beams.dozes_now(e) and Beams.mark(e).get("flower", -9.0) > Run.time, "plant: a flower, and awake")
			"sand": t.check(_near(e.dmg / hits * 100, 80, 2), "sand, down to 80%% (%.2f)" % (e.dmg / hits))
			"dark": t.check(ch.ws[0].s.held.is_empty() and e.position.distance_to(at) < 40, "darkness doesn't move it")
		if el == "frost":
			var was := _lost(e)
			await _rest(20)
			t.check(e.frozen <= 0 and _lost(e) - was > 60, "frost: it breaks its part of the wall and takes 80 (%d)" % (_lost(e) - was))


func _bdistance() -> void: await _brune("distance")
func _bresonance() -> void: await _brune("resonance")
func _btrail() -> void: await _brune("trail")
func _bstep() -> void: await _brune("step")
func _bgemini() -> void: await _brune("gemini")
func _bseeking() -> void: await _brune("seeking")
func _binversion() -> void: await _brune("inversion")
func _brune(r: String) -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		if true:
			_clean()
			await t.step(3)
			t.player().position = t.main.world.to_global(t.player().position)
			var e := _doll(Vector2(150, 0))
			await t.step(2)
			var pin := _pin([e])
			await _beam(el, Vector2(150, 12), 70, pin, _runed(r))
			await _rest(25 if r != "resonance" else 120, pin)
			t.check(_lost(e) > 0, "%s on %s (%d)" % [r, el, _lost(e)])


func _bmiles() -> void:
	await _open()
	for lv in [3, 8, 14, 21, 30]:
		_learned(lv)
		for side in 2:
			for el in ["fire", "lightning", "water", "steel", "plant", "dark"]:
				_clean()
				Save.d.picks["beam%d" % lv] = side
				Rules.invalidate()
				await t.step(2)
				var e := _doll(Vector2(150, 0))
				await t.step(2)
				await _beam(el, Vector2(150, 0), 50, _pin([e]))
				t.check(_lost(e) > 0, "level %d, %d: %s (%d)" % [lv, side, el, _lost(e)])


func _bbar() -> void: await _bar_beam(MagicData.ELS.slice(0, 6))
func _bbar2() -> void: await _bar_beam(MagicData.ELS.slice(6) + MagicData.LATE)
func _bar_beam(some: Array) -> void:
	await _open()
	_learned(6)
	var P: Player = t.player()
	for el in some:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(140, 0))
		Save.d.slots[0] = {"el": el, "form": "beam", "inf": null, "carry": []}
		Run.cds[0] = 0.0
		for i in 130:
			P.mana = P.max_mana
			P.hp = P.max
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < 90, false, false, false], "aim": P.position + Vector2(140, 0), "run": false, "dash": false}
			await t.step(1)
		t.main.world.test_input = {}
		t.check(_lost(e) > 0, "%s, from the bar (%d)" % [el, _lost(e)])
		t.check(Icons.of_spell(el, "beam") != null, "%s has its picture" % el)
		t.check(Spellbook.title(el, "beam") != "", "and its name: %s" % Spellbook.title(el, "beam"))


func _bbook() -> void:
	await _open()
	_learned(6)
	for el in MagicData.ELS + MagicData.LATE:
		var v := VBoxContainer.new()
		t.main.add_child(v)
		BookPages._does(v, el, "beam")
		t.check(v.get_child_count() > 3, "%s: its page" % el)
		if el in ["steel", "light"]:
			v.position = Vector2(20, 20)
			v.size = Vector2(430, 560)
			for l in v.find_children("*", "Label", true, false): l.custom_minimum_size.x = minf(l.custom_minimum_size.x, 400)
			var back := ColorRect.new()
			back.color = Color("#e9dcbf")
			back.size = Vector2(960, 600)
			var over := CanvasLayer.new()
			over.layer = 90
			t.main.add_child(over)
			over.add_child(back)
			v.reparent(over)
			await t.step(3)
			t.main.get_viewport().get_texture().get_image().save_jpg("%s/book-beam-%s.jpg" % [LOOK, el], .92)
			over.queue_free()
		v.queue_free()


func _bframes() -> void: await _bmeasure(["fire", "water", "earth", "wind", "lightning", "steel"])
func _bframes2() -> void: await _bmeasure(["plant", "frost", "sand", "steam", "light", "dark"])
func _bmeasure(some: Array) -> void:
	await _open()
	for el in some:
		_clean()
		await t.step(3)
		var pin := _pin([_doll(Vector2(150, 0)), _doll(Vector2(220, 0)), _doll(Vector2(290, 0))])
		await _beam(el, Vector2(290, 0), 60, pin)
		OrbFX.spent = 0
		var a := Time.get_ticks_usec()
		await _beam(el, Vector2(290, 0), 50, pin)
		print("    %-10s %.1f ms a frame, %.2f of them drawing" % [el, (Time.get_ticks_usec() - a) / 50000.0, OrbFX.spent / 50000.0])
	t.check(true, "measured")


# ---- the films: seconds held, seconds after, where they stand, and where you aim at each moment
func _aim_at(el: String, two: bool, s: float) -> Vector2:
	match el:
		"fire": return Vector2(270, lerpf(-120, 110, smoothstep(0, 1, (s - .2) / 2.0))) if not two else Vector2(250, 0)
		"water": return Vector2(270, 0) if s < 2.3 else Vector2(250, -90)
		"wind": return Vector2(300, 0).rotated(.5 * smoothstep(.9, 2.6, s))
		"lightning": return Vector2(230, 105)
		"dark": return Vector2(250, 0).rotated(-.5 + 1.1 * smoothstep(.9, 2.6, s)) if not two else Vector2(200 if s < 1.0 else 420, 0)
		"steam": return Vector2(300, 0).rotated(.25 * sin(s * 1.6))
	return Vector2(300, 0)


const FOES := {"fire": [Vector2(262, -95), Vector2(272, 0), Vector2(262, 95)], "water": [Vector2(140, 0), Vector2(262, -28), Vector2(290, 50), Vector2(238, -104)], "earth": [Vector2(150, 4), Vector2(220, -8), Vector2(285, 6)],
	"wind": [Vector2(300, 110), Vector2(200, 4)], "lightning": [Vector2(120, 60), Vector2(190, 100), Vector2(200, 175), Vector2(110, 210)], "steel": [Vector2(95, 62), Vector2(165, 52), Vector2(225, 24)], "plant": [Vector2(140, 6), Vector2(205, -8), Vector2(270, 4)],
	"frost": [Vector2(150, 0), Vector2(215, 46), Vector2(270, -44)], "sand": [Vector2(140, 0), Vector2(215, 5)], "steam": [Vector2(150, 0), Vector2(235, -12)], "light": [Vector2(150, 0), Vector2(180, 62), Vector2(235, 92)], "dark": [Vector2(215, -112), Vector2(245, -92)]}
const LONG := {"fire": 2.8, "water": 3.4, "earth": 2.4, "wind": 3.0, "lightning": 2.0, "steel": 2.6, "plant": 3.3, "frost": 1.3, "sand": 3.0, "steam": 4.2, "light": 3.4, "dark": 2.9}


func _bfilm(el: String, two: bool) -> void:
	await _open()
	_clean()
	var P: Player = t.player()
	P.position -= Vector2(130, 0)
	var c: Vector2 = P.position
	var cam := _camera(c, 1.9)
	var foes := []
	for v in FOES[el]: foes.append(_doll(v + Vector2(130, 0) * 0, "normal", ["pebble", "spiker", "brute"][foes.size() % 3]))
	if el == "lightning":
		_block(c + Vector2(268, 90), Vector2(14, 210))
		_block(c + Vector2(20, 262), Vector2(60, 14))
	if el == "dark" and two: _block(c + Vector2(330, 0), Vector2(14, 170))
	var home: Array = foes.map(func(e): return e.position)
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	var long: float = LONG[el]
	var thrown := 0
	for i in int((long + 2.4) * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0 - .25
			P.hp = P.max
			P.mana = P.max_mana
			var go := Vector2.ZERO
			if el == "steel" and s > .7 and s < 2.0: go = Vector2(0, .8)
			t.main.world.test_input = {"move": go, "slots": [false, false, false, false], "aim": P.position + _aim_at(el, two, s), "run": false, "dash": false}
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				e.hp = 99999.0
				if el != "dark" and el != "earth":
					e.position = home[k]
					e.kx = 0
					e.ky = 0
			if s >= 0 and s < long:
				ch.held = ch.get("held", 0.0) + 1 / 60.0
				Beams.hold(ch, el, BASE, _plain(), P.position + _aim_at(el, two, s), 1 / 60.0, 20.0)
			elif el == "frost" and not two and s > long + 1.5 and s < long + 1.53:
				ch.held = 1 / 60.0
				Beams.hold(ch, el, BASE, _plain(), P.position + Vector2(300, 0), 1 / 60.0, 20.0)
			if el == "wind" and s > .5 + thrown * .8 and thrown < 4:
				thrown += 1
				if thrown != 2: Spells._orb("fire", 20.0, _plain(), P.x + P.position.direction_to(P.position + _aim_at(el, two, s)).x * 300, P.y + P.position.direction_to(P.position + _aim_at(el, two, s)).y * 300)
				else: Run.PR.append(Spells.proj({"x": c.x + 420, "y": c.y + 30, "vx": -230.0, "vy": 0.0, "r": 9.0, "el": "water", "form": "orb", "team": "enemy", "dmg": 1.0, "life": 3.0, "mods": null}))
			if el == "plant" and s > long + .9 and thrown == 0:
				thrown = 1
				Spells._orb("steel", 20.0, _plain(), P.x + 140, P.y + 6)
			cam.global_position = c + Vector2(150, 25 if el != "lightning" else 75)
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/beam-%s%s-%03d.jpg" % [LOOK, el, "2" if two else "", i], .92)
	t.main.world.test_input = {}
	t.check(true, "%s: filmed" % el)

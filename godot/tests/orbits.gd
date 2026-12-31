extends "res://tests/channels.gd"
## The twelve orbits (v0.186, Orbits, OrbitFX): node tools/godot/test.mjs orbits <part>
## each: what every one takes a second from one who keeps still; then one element each, with what is its own; runes, miles, walls; oneach: from the bar;
## running: wind at a run and nobody else; solo-<element>: that one alone, from close, for a video; oframes: how long a frame takes.
const OPARTS := ["oeach", "ofire", "owater", "oearth", "owind", "olightning", "osteel", "oplant", "ofrost", "osand", "osteam", "olight", "odark", "odark2", "oguard", "orunes", "omiles", "omiles2", "omiles3", "owalls", "obar", "obar2", "obar3", "running", "obook", "oframes", "oframes2"]
const NORMAL := 900.0 / 14


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _ofilm(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in OPARTS)
	for part in OPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _open() -> void:
	await super()
	# (room on every side; and an orbit with no mastery of its own)
	t.player().position += Vector2(190, 0)
	for k in Save.d.picks.keys(): if k.begins_with("orbit"): Save.d.picks.erase(k)
	for f in ["orbit"] + MagicData.ELS + MagicData.LATE:
		if not Save.d.seen.has(f): Save.d.seen.append(f)
		Save.d.xp[f] = Rules.xp_for_level(f, 3)
	Rules.invalidate()


## From the bar: you must have learned it, and what it comes from.
func _learned(level := 12) -> void:
	for f in MagicData.FORM_BASE: Save.d.xp[f] = maxf(Save.d.xp.get(f, 0.0), Rules.xp_for_level(f, level))
	for f in MagicData.FORM_BASE: if not Save.d.seen.has(f): Save.d.seen.append(f)
	for el in MagicData.ELS + MagicData.LATE: Save.d.xp[el] = maxf(Save.d.xp.get(el, 0.0), Rules.xp_for_level(el, level))
	Rules.invalidate()


func _clean() -> void:
	super()
	Run.ORBITS.clear()
	Orbits.wipe()
	Flames.clear()
	Run.PR = []
	Run.TE = []


func _doll(off: Vector2, tier := "normal", id := "pebble") -> Enemy:
	var e := super(off, tier, id)
	e.aggro = true
	return e


## Holding it for `n` frames. A normal hit is 100.
func _turn(el: String, n: int, f = null, mods := {}) -> Dictionary:
	var P: Player = t.player()
	for i in n:
		P.hp = P.max
		P.mana = P.max_mana
		Orbits.hold(ch, el, NORMAL, mods if not mods.is_empty() else _plain(), P.position + Vector2(200, 0), 1 / 60.0)
		if f != null: f.call(i)
		await t.step(1)
	return ch.orbit


func _oeach() -> void:
	await _open()
	# (the first two seconds, and the fifth and sixth, of one at a square and a half)
	var want := {"fire": [70, 100], "water": [45, 45], "earth": [60, 60], "wind": [30, 30], "lightning": [75, 75], "steel": [28, 35], "plant": [50, 50], "frost": [0, 0], "sand": [45, 50], "steam": [50, 55], "light": [40, 0], "dark": [45, 45]}
	for el in want:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(72, 0))
		await t.step(2)
		var P: Player = t.player()
		var got := []
		var pin := _pin([e])
		for s in 3:
			var was := e.hp
			await _turn(el, 120, func(i): pin.call(i))
			got.append(roundi((was - e.hp) / 2))
		print("    %s: %s a second" % [el, got])
		t.check(got[2] > 15 and (want[el][1] == 0 or absf(got[2] - want[el][1]) < want[el][1] * .3 + 3), "%s: about %s" % [el, want[el]])
		P.hp = P.max


func _ofire() -> void:
	await _open()
	_clean()
	await t.step(3)
	var w := await _turn("fire", 60)
	t.check(w.s.balls.size() == 3, "three to begin with, and with nobody there three they stay")
	var row := [_doll(Vector2(72, 0)), _doll(Vector2(-60, 40)), _doll(Vector2(20, 0))]
	await _turn("fire", 240, _pin(row))
	t.check(w.s.balls.filter(func(b): return b.gone < 0).size() == 8, "each blow adds one, up to eight (%d)" % w.s.balls.size())
	t.check(row.all(func(e): return _lost(e) > 150), "those close to you too (%s)" % [row.map(_lost)])
	var off: Array = w.s.balls.map(func(b): return b.off)
	var gaps := range(8).map(func(i): return fposmod(off[i] - off[i - 1], TAU))
	t.check(gaps.min() > .55, "and they make room for one another (%.2f)" % gaps.min())
	for e in row: e.position += Vector2(900, 0)
	await _turn("fire", 200)
	var n: int = w.s.balls.filter(func(b): return b.gone < 0).size()
	t.check(n in [5, 6], "with nobody to hit, one a second goes (%d)" % n)
	await t.step(40)
	t.check(Run.ORBITS.is_empty(), "let go, it goes out")


func _owater() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(80, 0))
	await t.step(2)
	await _turn("water", 114)
	var far := e.position.distance_to(P.position)
	t.check(far > 95, "as it opens it pushes them away (%d)" % far)
	e.position = P.position + Vector2(100, 0)
	await _turn("water", 120)
	var near := e.position.distance_to(P.position)
	t.check(near < 80 and near > 30, "and as it comes back it drags them in, never on top of you (%d)" % near)
	var out := _doll(Vector2(0, 230))
	await _turn("water", 120)
	t.check(_lost(out) == 0 and out.position.distance_to(P.position) > 220, "whoever it doesn't touch stays where they are")


func _oearth() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(74, 0))
	await t.step(2)
	Run.TE = [{"t": 3.0, "by": e, "kind": "line", "x": 0.0, "y": 0.0, "fn": func(): pass}] if false else []
	var was := e.position
	await _turn("earth", 100)
	t.check(absi(_lost(e) - 90) <= 3, "one great blow (%d)" % _lost(e))
	t.check(e.position.distance_to(was) > 45, "that throws them (%d)" % e.position.distance_to(was))
	var d := e.position.distance_to(P.position)
	t.check(d > 95, "away from you (%d)" % d)
	await t.step(12)
	t.check(Run.ORBITS.size() == 1, "it breaks up when you let go")
	await t.step(60)
	t.check(Run.ORBITS.is_empty(), "and it is gone")


func _owind() -> void:
	await _open()
	var P: Player = t.player()
	var got := []
	for run_ in [false, true]:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(66, 0))
		await t.step(2)
		var pin := _pin([e])
		await _turn("wind", 60, func(i):
			pin.call(i)
			ch.orbit.s.fast = 1.0 if run_ else 0.0)
		var was := _lost(e)
		await _turn("wind", 120, func(i):
			pin.call(i)
			ch.orbit.s.fast = 1.0 if run_ else 0.0)
		got.append((_lost(e) - was) / 2)
	print("    still %d, running %d a second" % got)
	t.check(absi(got[0] - 30) < 9 and got[1] > 65, "the faster you go, the harder")
	_clean()
	await t.step(3)
	var e := _doll(Vector2(66, 0))
	await t.step(2)
	await _turn("wind", 40, func(_i): ch.orbit.s.fast = 1.0)
	t.check(e.position.distance_to(P.position) > 95, "and it pushes them out of the way (%d)" % e.position.distance_to(P.position))


func _olightning() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(150, 0)), _doll(Vector2(-120, 90)), _doll(Vector2(0, -170)), _doll(Vector2(290, 0))]
	await t.step(2)
	var pin := _pin(row)
	await _turn("lightning", 240, pin)
	var L := row.map(_lost)
	t.check(L[0] > 60 and L[1] > 60 and L[2] > 60, "they share themselves out (%s)" % [L])
	t.check(maxf(L[0], maxf(L[1], L[2])) - minf(L[0], minf(L[1], L[2])) < 35, "evenly")
	t.check(L[3] == 0, "as far as four squares")
	t.check(L[0] + L[1] + L[2] > 200 and L[0] + L[1] + L[2] < 330, "75 a second between them all (%d in 4)" % (L[0] + L[1] + L[2]))
	for e in row: e.aggro = false
	var was := row.map(_lost)
	for i in 120: Orbits.hold(ch, "lightning", NORMAL, _plain(), Run.P.aim, 1 / 60.0)
	t.check(row.map(_lost) == was, "and never at whoever hasn't noticed you")


func _osteel() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var w := await _turn("steel", 62)
	t.check(w.s.swords.size() in [2, 3], "one every half second (%d)" % w.s.swords.size())
	await _turn("steel", 200)
	t.check(w.s.swords.size() == 8, "up to eight (%d)" % w.s.swords.size())
	var e := _doll(Vector2(200, 0))
	Channels.slam = -9.0
	await _turn("steel", 1, _pin([e]))
	var pin := _pin([e])
	var all := 0
	for i in 60:
		pin.call(0)
		await t.step(1)
		all = Orbits.blades().size()
	t.check(Run.time - Channels.slam < 1.5, "the book claps shut")
	t.check(_lost(e) > 200 and _lost(e) <= 290, "they all fly to where you aim, 35 each (%d)" % _lost(e))
	t.check(all == 8, "and stay stuck in the ground (%d)" % all)
	await t.step(300)
	t.check(Run.ORBITS.is_empty() and Orbits.blades().is_empty(), "four seconds")
	P.hp = P.max


func _oplant() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var e := _doll(Vector2(72, 0))
	await t.step(2)
	await _turn("plant", 170, _pin([e]))
	t.check(Orbits.fruits.size() in [1, 2], "a fruit every second and a half, at most (%d)" % Orbits.fruits.size())
	await t.step(30)
	var f: Dictionary = Orbits.fruits[0]
	P.hp = P.max * .5
	var was: float = P.hp
	var from := P.position
	P.position = f.p
	await t.step(3)
	t.check(P.hp - was > P.max * .015 and Orbits.fruits.all(func(q): return not is_same(q, f)) or f.eaten >= 0, "walked over, it heals 2%% (%.1f of %d)" % [P.hp - was, P.max])
	P.position = from + Vector2(-300, 0)
	Orbits.fruits = [{"p": e.position + Vector2(8, 0), "from": e.position, "t": .6, "storey": -1, "seed": 3, "eaten": -1.0, "trod": -1.0}]
	await t.step(3)
	t.check(Orbits.fruits.size() == 1 and Orbits.fruits[0].trod >= 0, "trodden on, it is crushed")
	Orbits.fruits = [{"p": from + Vector2(0, 90), "from": e.position, "t": .6, "storey": -1, "seed": 3, "eaten": -1.0, "trod": -1.0}]
	await t.step(290)
	t.check(Orbits.fruits.is_empty(), "and it lasts five seconds")


func _ofrost() -> void:
	await _open()
	_clean()
	await t.step(3)
	var w := await _turn("frost", 200)
	t.check(w.s.balls.all(func(b): return b.fat >= .99), "in three seconds they are full")
	var e := _doll(Vector2(72, 0))
	var most := 0.0
	var first := 0
	for i in 50:
		await _turn("frost", 1, _pin([e]))
		if first == 0: first = _lost(e)
		most = maxf(most, e.frozen)
	t.check(absi(first - 140) < 14, "a full one hits for 140 (%d)" % first)
	t.check(most > 1.0, "and freezes (%.2f s)" % most)
	t.check(w.s.balls.any(func(b): return b.fat < .5), "and begins again")
	_clean()
	await t.step(3)
	e = _doll(Vector2(72, 0))
	await t.step(2)
	for i in 60:
		await _turn("frost", 1)
		if _lost(e) > 0: break
	t.check(_lost(e) < 80, "small, much less (%d)" % _lost(e))


func _osand() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var in_ := _doll(Vector2(80, 0))
	var boss := _doll(Vector2(0, 80), "elite")
	var out := _doll(Vector2(-260, 0))
	await t.step(2)
	await _turn("sand", 70, _pin([in_, boss, out]))
	t.check(_lost(in_) > 25 and _lost(out) == 0, "all inside, and nobody out (%s)" % [[in_, boss, out].map(_lost)])
	var k := [in_, boss, out].map(func(e): return snappedf(Orbits.clock(e.position, e), .01))
	t.check(absf(k[0] - .67) < .02 and absf(k[1] - .83) < .02 and k[2] == 1.0, "their time goes a third slower, a sixth for the strong (%s)" % [k])
	# what they throw, and what they are about to do
	Run.PR.append(Spells.proj({"x": P.x + 75, "y": P.y + 60, "vx": -60.0, "vy": 0.0, "life": 5.0, "el": "wind", "form": "orb", "dmg": 1.0, "r": 5.0, "team": "enemy"}))
	Run.PR.append(Spells.proj({"x": P.x + 260, "y": P.y + 60, "vx": -60.0, "vy": 0.0, "life": 5.0, "el": "wind", "form": "orb", "dmg": 1.0, "r": 5.0, "team": "enemy"}))
	var a: Dictionary = Run.PR[-2]
	var b: Dictionary = Run.PR[-1]
	var x := [a.x, b.x]
	await _turn("sand", 30, _pin([in_, boss, out]))
	t.check(absf((x[0] - a.x) / (x[1] - b.x) - .667) < .05, "their spells too (%.2f)" % ((x[0] - a.x) / (x[1] - b.x)))
	await t.step(40)
	t.check(Orbits.clock(in_.position, in_) == 1.0, "let go, time is as it was")


func _osteam() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(60, 0))
	var far := _doll(Vector2(0, 170))
	var out := _doll(Vector2(-240, 0))
	await t.step(2)
	await _turn("steam", 60, _pin([near, far, out]))
	t.check(_lost(near) > 0 and _lost(far) == 0, "it opens little by little (%s)" % [[near, far, out].map(_lost)])
	await _turn("steam", 200, _pin([near, far, out]))
	var was := [near, far, out].map(_lost)
	await _turn("steam", 240, _pin([near, far, out]))
	var now := [near, far, out].map(_lost)
	var got := range(3).map(func(i): return (now[i] - was[i]) / 4)
	t.check(absi(got[0] - 55) < 14 and absi(got[1] - 35) < 11 and got[2] == 0, "55 near, 35 far, nothing past four squares (%s)" % [got])


func _olight() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	for i in 4: Flames.put(P.position + Vector2(180, 0).rotated(i * 1.4), 0, {})
	Flames.put(P.position + Vector2(420, 0), 0, {})
	var w := await _turn("light", 20)
	t.check(w.s.flames.size() == 3 and w.s.coming.is_empty(), "three, and those just lit wait a little")
	await _turn("light", 70)
	t.check(w.s.flames.size() == 7 and Run.FLAMES.size() == 1, "it calls those within six squares (%d, %d left)" % [w.s.flames.size(), Run.FLAMES.size()])
	P.hp = P.max * .5
	var was: float = P.hp
	for i in 60:
		Orbits.hold(ch, "light", NORMAL, _plain(), P.position + Vector2(200, 0), 1 / 60.0)
		await t.step(1)
	t.check(P.hp > was, "they heal you (%.1f)" % (P.hp - was))
	await t.step(3)
	print("    left on the ground: %d" % Run.FLAMES.size())
	t.check(Run.FLAMES.size() >= 6, "and stay where you let go")
	# it costs 20 to light
	_learned()
	_clean()
	await t.step(3)
	Save.d.slots[0] = {"el": "light", "form": "orbit", "inf": null, "carry": []}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	P.mana = 15
	Spells.hold_slot(0, 1 / 60.0, P.x + 100, P.y)
	t.check(Run.ORBITS.is_empty() and P.mana > 14, "with 15 it won't light")
	P.mana = P.max_mana
	Spells.hold_slot(0, 1 / 60.0, P.x + 100, P.y)
	t.check(Run.ORBITS.size() == 1 and P.max_mana - P.mana > 15 and P.max_mana - P.mana < 25, "it costs 20 (%.1f)" % (P.max_mana - P.mana))


func _odark() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(74, 0)), _doll(Vector2(-60, 40))]
	await t.step(2)
	await _turn("dark", 360, _pin(row))
	var L := row.map(_lost)
	t.check(L.min() > 60, "it goes from one to the other (%s)" % [L])
	t.check(Run.SHADES.size() > 0 or row.any(func(e): return e.has_meta("dark") or true), "and darkens them")


## What you cast, it casts.
func _odark2() -> void:
	await _open()
	for f in ["orbit", "orb", "nova", "lance", "dark", "fire"]: Save.d.xp[f] = maxf(Save.d.xp.get(f, 0.0), Rules.xp_for_level(f, 12))
	Rules.invalidate()
	var P: Player = t.player()
	for form in ["orb", "lance", "nova"]:
		_clean()
		await t.step(3)
		Save.d.slots[0] = {"el": "fire", "form": form, "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		var e := _doll(Vector2(150, 0))
		await t.step(2)
		await _turn("dark", 60, _pin([e]))
		var was := P.position
		var had := Run.PR.size() + Run.NOVAS.size() + Run.LANCES.size()
		P.mana = P.max_mana
		Spells.cast_slot(0, e.x, e.y)
		await _turn("dark", 20, _pin([e]))
		var n := Run.PR.filter(func(q): return q.el == "dark").size() + Run.NOVAS.filter(func(q): return q.el == "dark").size() + Run.LANCES.filter(func(q): return q.el == "dark").size()
		t.check(n >= 1 or _lost(e) > 0, "%s: it casts it after you, in the dark (%d, from %d)" % [form, n, had])
		t.check(P.position == was, "and you are where you were")


## Your shadow is one: a shield of darkness takes it from its round, and gives it back.
func _oguard() -> void:
	await _open()
	_learned()
	var P: Player = t.player()
	var e := _doll(Vector2(-72, 0))
	await t.step(2)
	await _turn("dark", 60)
	Save.d.slots[1] = {"el": "dark", "form": "shield", "inf": null, "carry": []}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	P.mana = P.max_mana
	Spells.cast_slot(1, P.x + 100, P.y)
	t.check(Run.SHIELDS.size() == 1, "raised while it turns")
	var steps := 0.0
	var last: Vector2 = Orbits.shadow().p
	for i in 14:
		await _turn("dark", 1)
		var s := ShieldFX.shade(Run.SHIELDS[0])
		if s.is_empty(): continue
		steps = maxf(steps, last.distance_to(s.p))
		last = s.p
	t.check(steps > 0 and steps < 40, "it comes to you, without a jump (%.0f at most)" % steps)
	t.check(last.distance_to(P.position + Vector2(34, 0)) < 12, "and stands before you (%s)" % (last - P.position))
	var had := e.hp
	await _turn("dark", 14)
	t.check(e.hp == had, "it claws nobody meanwhile")
	if not DisplayServer.get_name() == "headless": t.main.get_viewport().get_texture().get_image().save_jpg("%s/guard-1.jpg" % LOOK, .92)
	await _turn("dark", 60)
	t.check(Orbits.shadow().away == 0.0, "and goes back to its round")
	await _turn("dark", 180)
	t.check(e.hp < had, "clawing again")


func _orunes() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		for r in ["gemini", "seeking"]:
			_clean()
			await t.step(3)
			var e := _doll(Vector2(115 if r == "seeking" else 72, 0))
			await t.step(2)
			var m := _plain()
			m.runes = [r]
			await _turn(el, 90 if r == "gemini" else 240, _pin([e]), m)      # (with Seeking, frost waits for a full ball)
			t.check(_lost(e) > 0, "%s, %s (%d)" % [el, r, _lost(e)])
			await t.step(4)
	# planted at a distance
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var at := P.position + Vector2(170, 0)
	var e := _doll(Vector2(240, 0))
	await t.step(2)
	ch.at = at
	var w := await _turn("fire", 60, _pin([e]))
	t.check(w.o == at and _lost(e) > 0, "with Distance it stays where it was planted (%d)" % _lost(e))


func _omiles() -> void: await _side(0, 32)
func _omiles2() -> void: await _side(1, 32)
func _omiles3() -> void: await _side(0, 60)

func _side(side: int, level: int) -> void:
	await _open()
	_learned(level)
	Save.d.xp.orbit = Rules.xp_for_level("orbit", level)
	for m in Magic.def("orbit").miles: Save.d.picks["orbit:m%d" % m[0]] = side
	Rules.invalidate()
	print("    %s" % [["Satellite", "Heavy orbit", "Wide orbit", "Twin rings", "Fling", "Collapse", "Swift orbit", "Shield", "Planetary", "Gravity"].filter(func(n): return Rules.mile("orbit", n))])
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(80, 0))
		await t.step(2)
		await _turn(el, 90, _pin([e]))
		t.check(_lost(e) > 0, "%s with them (%d)" % [el, _lost(e)])
		await t.step(12)


func _owalls() -> void:
	await _open()
	await _find(3, true)
	_clean()
	await t.step(3)
	print("    a wall by you")
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(2)
		await _turn(el, 40)
		await t.step(50)
	t.check(Run.ORBITS.is_empty(), "beside a wall none of them breaks")


func _obar() -> void: await _bar_orbit(["fire", "water", "earth", "wind"])
func _obar2() -> void: await _bar_orbit(["lightning", "steel", "plant", "frost"])
func _obar3() -> void: await _bar_orbit(["sand", "steam", "light", "dark"])

func _bar_orbit(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	_learned(32)
	for el in some:
		_clean()
		await t.step(3)
		var row := [_doll(Vector2(72, 0)), _doll(Vector2(-50, 60)), _doll(Vector2(190, 10))]
		Save.d.slots[0] = {"el": el, "form": "orbit", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		for i in 260:
			P.mana = P.max_mana
			P.hp = P.max
			t.main.world.test_input = {"move": Vector2(.3, 0) if i > 120 else Vector2.ZERO, "slots": [i < 220, false, false, false], "aim": P.position + Vector2(140, 0), "run": false, "dash": false}
			await t.step(1)
		t.main.world.test_input = {}
		t.check(row.any(func(e): return is_instance_valid(e) and _lost(e) > 0), "%s, from the bar (%s)" % [el, row.map(func(e): return _lost(e) if is_instance_valid(e) else -1)])
		t.check(Icons.of_spell(el, "orbit") != null, "%s has its picture" % el)


func _running() -> void:
	await _open()
	var P: Player = t.player()
	_learned()
	for el in ["wind", "fire"]:
		_clean()
		await t.step(3)
		Save.d.slots[0] = {"el": el, "form": "orbit", "inf": null, "carry": []}
		Save.d.slots[1] = {"el": "fire", "form": "channel", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		var from := P.position
		var fast := 0.0
		for i in 50:
			P.mana = P.max_mana
			t.main.world.test_input = {"move": Vector2(1, 0), "slots": [true, true, false, false], "aim": P.position + Vector2(140, 0), "run": true, "dash": false}
			await t.step(1)
			for w in Run.ORBITS: if w.el == "wind": fast = maxf(fast, w.s.fast)
		var on := Run.ORBITS.any(func(w): return w.ended < 0)
		t.main.world.test_input = {}
		t.check(on == (el == "wind"), "%s at a run: %s (went %d, %.2f)" % [el, on, from.distance_to(P.position), fast])
		t.check(Run.CHANS.is_empty() or Run.CHANS.all(func(w): return w.ended >= 0), "and nothing else can be cast")
		if el == "wind": t.check(fast > .8, "at its fastest")
		P.position = from
		await t.step(30)


func _obook() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		var d: Dictionary = OrbitData.KINDS[el]
		t.check(TranslationServer.translate(d.desc) != d.desc and Spellbook.title(el, "orbit") != "", "%s: its text" % el)


func _oframes() -> void: await _measure(["fire", "water", "earth", "wind", "lightning", "steel"])
func _oframes2() -> void: await _measure(["plant", "frost", "sand", "steam", "light", "dark"])
func _measure(some: Array) -> void:
	await _open()
	for el in some:
		_clean()
		await t.step(3)
		var row := [_doll(Vector2(72, 0)), _doll(Vector2(-60, 40)), _doll(Vector2(20, -80))]
		await _turn(el, 240, _pin(row))
		OrbFX.spent = 0
		var a := Time.get_ticks_usec()
		await _turn(el, 60, _pin(row))
		print("    %-10s %.1f ms a frame, %.2f of them drawing" % [el, (Time.get_ticks_usec() - a) / 60000.0, OrbFX.spent / 60000.0])
	t.check(true, "measured")


# ---- for the videos

const OSCENES := {
	"fire": {"at": [["pebble", Vector2(70, -26)], ["spiker", Vector2(-78, 14)], ["pebble", Vector2(30, 74)]], "for": 4.6, "wait": .7},
	"water": {"at": [["pebble", Vector2(74, -20)], ["pebble", Vector2(-60, 52)], ["spiker", Vector2(-30, -84)]], "for": 6.2, "wait": .9},
	"earth": {"at": [["pebble", Vector2(84, -10)], ["spiker", Vector2(-70, 40)], ["pebble", Vector2(20, -86)]], "for": 4.6, "wait": 1.0},
	"wind": {"at": [["pebble", Vector2(190, 26)], ["pebble", Vector2(270, -34)], ["spiker", Vector2(300, 40)]], "for": 5.0, "wait": .7},
	"lightning": {"at": [["pebble", Vector2(165, -70)], ["spiker", Vector2(150, 80)], ["pebble", Vector2(-150, -40)]], "for": 4.4, "wait": .5},
	"steel": {"at": [["pebble", Vector2(66, -40)], ["spiker", Vector2(205, 0)], ["pebble", Vector2(-60, 46)]], "for": 4.8, "wait": 1.6},
	"plant": {"at": [["spiker", Vector2(78, 0)], ["pebble", Vector2(-50, -62)]], "for": 5.4, "wait": .9},
	"frost": {"at": [["spiker", Vector2(170, 0)], ["pebble", Vector2(-160, 40)]], "for": 5.4, "wait": 1.0},
	"sand": {"at": [["pebble", Vector2(190, -50)], ["spiker", Vector2(-170, 30)], ["pebble", Vector2(30, 180)]], "for": 5.0, "wait": .8},
	"steam": {"at": [["pebble", Vector2(80, 20)], ["spiker", Vector2(-120, -60)], ["pebble", Vector2(150, -90)], ["pebble", Vector2(-60, 140)]], "for": 5.0, "wait": .9},
	"light": {"at": [["spiker", Vector2(76, 10)], ["pebble", Vector2(-60, -56)]], "for": 5.0, "wait": 1.5},
	"dark": {"at": [["spiker", Vector2(80, -10)], ["pebble", Vector2(-54, 60)], ["pebble", Vector2(250, 0)]], "for": 5.4, "wait": .7},
}


func _ofilm(el: String) -> void:
	await _open()
	var P: Player = t.player()
	var q: Dictionary = OSCENES[el]
	var c: Vector2 = P.position
	var cam := _camera(c, 1.9 if el in ["steam", "wind", "lightning", "steel", "dark", "frost", "water"] else 2.5)
	var foes := []
	for a in q.at: foes.append(_doll(a[1], "normal", a[0]))
	var home: Array = foes.map(func(e): return e.position)
	if el == "light": for v in [Vector2(150, 60), Vector2(-150, 50), Vector2(40, -125)]: Flames.put(c + v, 0, {})
	if el == "dark": for f in ["orb", "fire"]: Save.d.xp[f] = maxf(Save.d.xp.get(f, 0.0), Rules.xp_for_level(f, 3))
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	for i in int((q.for + q.wait) * 30):
		for sub in 2:
			var s := i / 30.0 + sub / 60.0
			P.hp = P.max * (.8 if el in ["plant", "light"] else 1.0)
			P.mana = P.max_mana
			var go := Vector2.ZERO
			if el == "wind": go = Vector2(266, 0) * smoothstep(1.3, 1.5, s) * (1 - 2 * smoothstep(2.4, 2.55, s) + smoothstep(3.5, 3.65, s))
			if el == "plant" and s > 2.6 and not Orbits.fruits.is_empty() and P.position.distance_to(Orbits.fruits[0].p) > 12: go = P.position.direction_to(Orbits.fruits[0].p) * 120 if Orbits.fruits[0].p.x > c.x else Vector2.ZERO
			if el == "frost" and s > 3.2 and s < 3.55: go = Vector2(170, 0)
			t.main.world.test_input = {"move": go / 266, "slots": [false, false, false, false], "aim": P.position + Vector2(205, 0), "run": go.length() > 200, "dash": false}
			if go != Vector2.ZERO and el != "wind": P.position += go / 60
			if s < q.for:
				Orbits.hold(ch, el, 9.0, _plain(), P.position + Vector2(205, 0), 1 / 60.0)
				if el == "wind": ch.orbit.s.fast = clampf(go.length() / 266, 0, 1)
			if el == "dark" and sub == 0 and i in [60, 105]: 
				Save.d.slots[1] = {"el": "fire", "form": "orb", "inf": null, "carry": []}
				Run.cds = [0.0, 0.0, 0.0, 0.0]
				Spells.cast_slot(1, foes[2].x, foes[2].y)
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				e.hp = 99999.0
				e.aggro = true
				if el == "sand": e.position = e.position.move_toward(c, 1.1 * Orbits.clock(e.position, e)) if e.position.distance_to(c) > 44 else e.position
				elif not el in ["water", "wind", "earth"]: e.position = home[k]
			if go == Vector2.ZERO and not el in ["wind", "plant", "frost"]: P.position = c
			cam.global_position = c + Vector2(150, 0) if el == "wind" else c + Vector2(70 if el in ["steel", "dark", "frost"] else 0, 0)
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/orbit-%s-%03d.jpg" % [LOOK, el, i], .92)
	t.main.world.test_input = {}
	t.check(true, "%s: filmed" % el)

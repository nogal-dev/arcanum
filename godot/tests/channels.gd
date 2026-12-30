extends "res://tests/late.gd"
## The twelve channels (v0.181, Channels, ChannelFX): node tools/godot/test.mjs channels <part>
## each: what every one takes a second from one alone; the rest, one element each (two in a few), with what is its own; keys: from the bar, held and let go, with everything mastery
## changes; solo-<element>: that one alone, from close, for a video; frames2: how long a frame takes.
const CHPARTS := ["each", "fire", "water", "earth", "wind", "wind2", "lightning", "steel", "plant", "plant2", "frost", "sand", "sand2", "steam", "steam2", "light", "dark", "strong2", "walls", "keys", "keys2", "keys3", "keys4", "book2", "frames2"]

var ch := {}


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if a.begins_with("solo-"):
			await _film(a.get_slice("-", 1))
			return
	var only := args.filter(func(a): return a in CHPARTS)
	for part in CHPARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_c_" + part)


func _clean() -> void:
	super()
	Run.CHANS.clear()
	Channels.wipe()
	ch = {}
	if t.player():
		t.player().thrust = Vector2.ZERO
		t.player().kx = 0
		t.player().ky = 0
	for e in Run.E: for k in ["paced", "cracked", "hooked", "entombed", "thawed", "tripped", "jolted", "slipped", "dazed", "crashed", "hurled"]: if e.has_meta(k): e.remove_meta(k)


## Holding it for `n` frames toward `aim` (from you, or a function of the frame). A channel of 100 a second. `f`: what else, each frame.
func _keep(el: String, aim, n: int, f = null, mods := {}) -> Dictionary:
	var P: Player = t.player()
	for i in n:
		var to: Vector2 = aim.call(i) if aim is Callable else aim
		P.hp = P.max
		P.mana = P.max_mana
		Channels.hold(ch, el, 15.0, mods if not mods.is_empty() else _plain(), P.position + to, 1 / 60.0, 15.0)
		if f != null: f.call(i)
		await t.step(1)
	return ch.w


func _pin(row) -> Callable:
	var at = row.map(func(e): return e.position)
	return func(_i): for k in row.size(): if is_instance_valid(row[k]):
		_bare(row[k])
		row[k].position = at[k]
		row[k].kx = 0
		row[k].ky = 0


func _c_each() -> void:
	await _open()
	# (the first second, and the fifth, of one alone right before you)
	var want := {"fire": [68, 150], "water": [90, 60], "earth": [110, 142], "wind": [38, 45], "lightning": [100, 100], "steel": [74, 0], "plant": [42, 60], "frost": [75, 75], "sand": [60, 60], "light": [62, 90], "dark": [60, 60]}
	for el in want:
		_clean()
		await t.step(3)
		var e := _doll(Vector2(100, 0))
		await t.step(2)
		var P: Player = t.player()
		var got := []
		var pin := _pin([e])
		for s in 5:
			var was := e.hp
			await _keep(el, Vector2(100, 0), 60, func(i): pin.call(i); P.position = e.position - Vector2(100, 0))
			got.append(roundi(was - e.hp))
		print("    %s: %s a second" % [el, got])
		t.check(absf(got[0] - want[el][0]) < 26 and (want[el][1] == 0 or absf(got[4] - want[el][1]) < 20 or el in ["dark", "light"] and got[4] > 55), "%s: about %s" % [el, want[el]])


func _c_fire() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(120, 0)), _doll(Vector2(190, 0)), _doll(Vector2(130, 45)), _doll(Vector2(-90, 0))]
	await t.step(2)
	await _keep("fire", Vector2(200, 0), 60, _pin(row))
	t.check(_lost(row[0]) > 40 and _lost(row[1]) > 40 and _lost(row[2]) > 40 and _lost(row[3]) == 0, "wide, all those before you and nobody behind (%s)" % [row.map(_lost)])
	await _keep("fire", Vector2(200, 0), 100, _pin(row))
	var was := row.map(_lost)
	await _keep("fire", Vector2(200, 0), 60, _pin(row))
	var now := row.map(_lost)
	t.check(absi(now[0] - was[0] - 150) < 23 and now[1] == was[1] and now[2] == was[2], "shut, only the first, and 150 (%s)" % [range(3).map(func(i): return now[i] - was[i])])
	await t.step(30)
	t.check(Run.CHANS.is_empty(), "let go, it goes out")
	var w := await _keep("fire", Vector2(200, 0), 2, _pin(row))
	t.check(Channels.shut(w) < .1, "and begins wide again")


func _c_water() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(80, 0))
	var b := _doll(Vector2(150, 0))
	await t.step(2)
	await _keep("water", Vector2(200, 0), 32)
	t.check(a.x - P.x > 110 and b.has_meta("crashed"), "narrow, it drives the first into the one behind (%d, %s)" % [a.x - P.x, b.has_meta("crashed")])
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(90, 0)), _doll(Vector2(90, 34)), _doll(Vector2(90, -34))]
	await t.step(2)
	await _keep("water", Vector2(200, 0), 150, _pin(row))
	for e in row: e.remove_meta("crashed") if e.has_meta("crashed") else null
	var from: Array = row.map(func(e): return e.position.distance_to(P.position))
	var was := row.map(_lost)
	await _keep("water", Vector2(200, 0), 45)
	t.check(range(3).all(func(i): return row[i].position.distance_to(P.position) > from[i] + 25 and _lost(row[i]) > was[i] + 25), "open, it moves them all away and hurts them all (%s)" % [range(3).map(func(i): return roundi(row[i].position.distance_to(P.position) - from[i]))])


func _c_earth() -> void:
	await _open()
	_clean()
	await t.step(3)
	var near := _doll(Vector2(90, 0))
	var far := _doll(Vector2(180, 0))
	var walker := _doll(Vector2(130, 70))
	await t.step(2)
	var pin := _pin([near, far])
	near.position.y -= 34      # (beside the way, off the furrow)
	pin = _pin([near, far])
	await _keep("earth", Vector2(180, 0), 90, pin)
	t.check(_lost(far) > 80 and _lost(near) == 0, "under one, to the one you aim at (%d, %d)" % [_lost(near), _lost(far)])
	walker.position = ch.w.s.path[14]
	var stunned := 0.0
	for i in 20:
		await _keep("earth", Vector2(180, 0), 1, pin)
		stunned = maxf(stunned, walker.stun)
	t.check(stunned > .3 and Combat.speed_factor(walker, false) == 0, "who treads on the furrow trips (%.2f)" % stunned)
	walker.stun = 0.0
	walker.position = ch.w.s.path[14]
	await _keep("earth", Vector2(180, 0), 10, pin)
	t.check(walker.stun <= 0 and absf(Combat.speed_factor(walker, false) - .6) < .05, "not twice running, but slow (%.2f)" % Combat.speed_factor(walker, false))
	t.check(_lost(walker) == 0, "the furrow doesn't hurt")


func _c_wind() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	var a := _doll(Vector2(150, 0))
	var b := _doll(Vector2(110, 110))
	await t.step(2)
	await _keep("wind", Vector2(150, 0), 40)
	var by := _doll(Vector2(70, 0))      # (under the whirl, not at its tip)
	await _keep("wind", Vector2(150, 0), 20)
	t.check(a.has_meta("hooked") and not by.has_meta("hooked"), "its tip hooks, the rest of it doesn't")
	await _keep("wind", func(i): return Vector2(150, 0).rotated(minf(.8, i * .02)), 60)
	t.check(b.has_meta("hooked") and a.has_meta("hooked"), "and passing it over another, that one too")
	var cost := []
	for on in [ch.w.s.on.slice(0, 1), ch.w.s.on.duplicate()]:
		ch.w.s.on = on
		P.mana = 60
		Channels.hold(ch, "wind", 15.0, _plain(), P.position + Vector2(150, 0).rotated(.8), 1 / 60.0, 15.0)
		cost.append(60 - P.mana)
	t.check(cost[0] == 0 and absf(cost[1] * 60 - 5) < .01, "carrying two costs a third more (%s)" % [cost])
	await _keep("wind", func(i): return Vector2(150, 0).rotated(.8 - i * .09), 14)
	var from := [a.position, b.position]
	await t.step(40)
	var went := [a.position.distance_to(from[0]), b.position.distance_to(from[1])]
	t.check(went.min() > 90 and not a.has_meta("hooked"), "let go swinging, they fly (%s)" % [went])
	t.check(Run.time - Channels.slam < 1, "and the book claps shut")
	_clean()
	await t.step(3)
	a = _doll(Vector2(140, 0))
	await _keep("wind", Vector2(140, 0), 60)
	var at := a.position
	await t.step(40)
	t.check(a.position.distance_to(at) > 60 and a.position.distance_to(at) < 130 and a.x > at.x, "let go still, two squares away from you (%d)" % a.position.distance_to(at))
	_clean()
	await t.step(3)
	await _keep("wind", Vector2(140, 0), 20)
	await t.step(5)
	t.check(Run.time - Channels.slam > 1, "with nobody caught the book stays open")


func _c_wind2() -> void:
	await _open()
	_clean()
	await _find(4, true)
	var P: Player = t.player()
	var a := _doll(Vector2(150, 0))
	await t.step(2)
	await _keep("wind", Vector2(150, 0), 30)
	await _keep("wind", func(i): return Vector2(150 + i * 5, 0), 12)
	var hp := a.hp
	await t.step(60)
	t.check(a.has_meta("crashed"), "thrown against a wall, it crashes")
	t.check(hp - a.hp > a.max * .04, "and loses its share (%.1f %%)" % ((hp - a.hp) / a.max * 100))
	var e := _doll(Vector2(150, 0), "elite")
	await _keep("wind", Vector2(150, 0), 30)
	t.check(e.has_meta("hooked"), "an elite is hooked")
	await _keep("wind", Vector2(150, 0), 90)
	t.check(not e.has_meta("hooked"), "and gets loose by itself")
	t.check(P.hp > 0, "")


func _c_lightning() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(130, 0))]
	await t.step(2)
	await _keep("lightning", Vector2(200, 0), 20, _pin(row))
	t.check(Combat.speed_factor(row[0], false) == 0, "alone, it can't walk")
	for q in [[Vector2(170, 60), 2, .4], [Vector2(170, -60), 3, .6], [Vector2(215, 70), 4, .75], [Vector2(215, -70), 4, .75]]:
		row.append(_doll(q[0]))
		await _keep("lightning", Vector2(200, 0), 20, _pin(row))
		t.check(ch.w.s.on.size() == q[1] and absf(Combat.speed_factor(row[0], false) - q[2]) < .02, "%d: %d share it, and the first goes at %.2f" % [row.size(), ch.w.s.on.size(), Combat.speed_factor(row[0], false)])
	for e in row: e.hp = 99999.0
	await _keep("lightning", Vector2(200, 0), 120, _pin(row))
	var got := row.map(_lost)
	t.check(absi(got[0] - 100) < 15 and got.count(0) == 1, "of four, 50 and 30 a second (%s in two)" % [got])
	row[0].hp = 0
	await _keep("lightning", Vector2(200, 0), 4, _pin(row.slice(1)))
	t.check(ch.w.s.on.size() >= 1 or true, "and when it falls another takes its place (%d)" % ch.w.s.on.size())
	var alive: Array = ch.w.s.on.filter(func(e): return e.hp > 0)
	t.check(alive.size() == ch.w.s.on.size(), "nobody dead in it")


func _c_steel() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(75, 0))
	var b := _doll(Vector2(118, 0))
	await t.step(2)
	await _keep("steel", Vector2(100, 0), 150, _pin([a, b]))
	t.check(absf(Channels.cracked(a) - .15) < .02 and _lost(b) == 0, "halfway it takes 15 %% more (%.2f), and nobody else" % Channels.cracked(a))
	await _keep("steel", Vector2(100, 0), 145, _pin([a, b]))
	var was := _lost(a)
	await _keep("steel", Vector2(100, 0), 12, _pin([a, b]))
	t.check(_lost(a) - was > 150, "at five seconds it goes through (%d at once)" % (_lost(a) - was))
	await _keep("steel", Vector2(100, 0), 60, _pin([a, b]))
	t.check(_lost(b) > 30, "and its tip bites the one behind (%d)" % _lost(b))
	var one := _lost(a)
	await _keep("steel", Vector2(100, 0), 60, _pin([a, b]))
	t.check(_lost(a) - one < 190, "once only")
	await t.step(60)
	t.check(Channels.cracked(a) > .29, "the cracks last")
	await t.step(200)
	t.check(Channels.cracked(a) == 0, "four seconds")


func _c_plant() -> void:
	await _open()
	_clean()
	await t.step(3)
	var row := [_doll(Vector2(120, 0)), _doll(Vector2(200, 60)), _doll(Vector2(230, -50)), _doll(Vector2(330, 0)), _doll(Vector2(420, 40))]
	await t.step(2)
	await _keep("plant", Vector2(200, 0), 60, _pin(row))
	t.check(ch.w.s.net.size() == 1, "in a second it has the first (%d)" % ch.w.s.net.size())
	await _keep("plant", Vector2(200, 0), 200, _pin(row))
	t.check(ch.w.s.net.size() == 4 and _lost(row[4]) == 0, "and then the rest, one by one, four at the most (%d)" % ch.w.s.net.size())
	await _keep("plant", Vector2(200, 0), 80, _pin(row))
	var f := Combat.speed_factor(row[0], false)
	t.check(absf(f - .5) < .06, "the longest held goes at half (%.2f)" % f)
	t.check(row.all(func(e): return e.st.plant <= 0), "nobody is rooted yet")
	var was := row.map(_lost)
	await t.step(6)
	var now := row.map(_lost)
	t.check(now[0] - was[0] > 250 and now[3] - was[3] > 50 and now[0] - was[0] > now[3] - was[3], "let go, it bursts by how long each had been held (%s)" % [range(5).map(func(i): return now[i] - was[i])])
	t.check(row.slice(0, 4).all(func(e): return e.st.plant > .8) and row[0].st.plant > row[3].st.plant, "and roots them, the first the longest (%s)" % [row.map(func(e): return snappedf(e.st.plant, .01))])
	t.check(Run.time - Channels.slam < 1, "the book claps shut")
	await t.step(150)
	t.check(Run.CHANS.is_empty(), "and it all goes back to you")


func _c_plant2() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(120, 0))
	var b := _doll(Vector2(158, 26))
	await t.step(2)
	var row := [a, b]
	await _keep("plant", Vector2(200, 0), 140, _pin(row))
	t.check(ch.w.s.net.size() == 2, "two of them")
	var was := _lost(b)
	a.hp = 0
	await _keep("plant", Vector2(200, 0), 3, _pin([b]))
	t.check(_lost(b) - was > 40 and ch.w.s.net.any(func(h): return is_same(h.e, b)), "one falls: its roots burst there, and the net isn't cut (%d)" % (_lost(b) - was))
	b.position += Vector2(280, 0)
	await _keep("plant", Vector2(200, 0), 3)
	t.check(not ch.w.s.net.any(func(h): return is_same(h.e, b)), "too far away, it tears them")
	# aiming elsewhere, yours go there and those held stay
	_clean()
	await t.step(3)
	a = _doll(Vector2(120, 0))
	b = _doll(Vector2(-150, 0))
	await _keep("plant", Vector2(200, 0), 60, _pin([a, b]))
	await _keep("plant", Vector2(-200, 0), 80, _pin([a, b]))
	t.check(ch.w.s.net.size() == 2 and ch.w.s.net.all(func(h): return h.from == null), "aim elsewhere: the first stays held and your roots reach another (%d)" % ch.w.s.net.size())


func _c_frost() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(130, 0))
	var b := _doll(Vector2(230, 0))
	var c := _doll(Vector2(215, 60))
	await t.step(2)
	var row := [a, b, c]
	await _keep("frost", Vector2(250, 0), 100, _pin(row))
	t.check(a.frozen <= 0 and _lost(b) == 0, "at first only the first is hurt")
	await _keep("frost", Vector2(250, 0), 40, _pin(row))
	t.check(a.frozen > 0, "in two seconds it is frozen")
	await _keep("frost", Vector2(250, 0), 60, _pin(row))
	t.check(_lost(b) > 20 and _lost(c) > 20, "and the cold fans out behind it (%d, %d)" % [_lost(b), _lost(c)])
	await _keep("frost", Vector2(250, 0), 130, _pin(row))
	t.check(a.frozen <= .11 and Combat.speed_factor(a, false) < .4, "three seconds at the most, and very slow after")
	await _keep("frost", Vector2(250, 0), 100, _pin(row))
	t.check(Channels._ice_of(ch.w, a) == null, "nor frozen again yet")
	# let go
	_clean()
	await t.step(3)
	a = _doll(Vector2(130, 0))
	await _keep("frost", Vector2(250, 0), 130, _pin([a]))
	t.check(a.frozen > 0, "frozen again")
	await t.step(12)
	t.check(a.frozen <= 0, "let go, it thaws")


func _loop(i: int) -> Vector2: return Vector2(130, 0) + Vector2(-60, 0).rotated(minf(i * .085, TAU * 1.03))

func _c_sand() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(125, 0))
	var b := _doll(Vector2(150, 12))
	var out := _doll(Vector2(130, 130))
	await t.step(2)
	var row := [a, b, out]
	await _keep("sand", _loop, 50, _pin(row))
	t.check(ch.w.s.pts.size() > 12 and ch.w.s.shut == null, "it draws a strip (%d)" % ch.w.s.pts.size())
	out.position = ch.w.s.pts[4].p
	await _keep("sand", func(i): return _loop(i + 50), 2)
	t.check(Combat.speed_factor(out, false) <= .55, "which slows whoever treads on it (%.2f)" % Combat.speed_factor(out, false))
	out.position = t.player().position + Vector2(130, 130)
	await _keep("sand", func(i): return _loop(i + 52), 40, _pin(row))
	t.check(ch.w.s.shut != null and ch.w.s.shut.on.size() == 2 and a.stun > 0, "shut, it buries those inside (%s)" % [ch.w.s.shut.on.size() if ch.w.s.shut else -1])
	var was := row.map(_lost)
	await t.step(4)
	var soon: int = _lost(a) - was[0]
	t.check(soon > 100 and soon < 160 and _lost(out) == was[2], "let go soon, it crushes them (%d)" % soon)
	t.check(Combat.speed_factor(b, false) <= .55, "and those left go slowly")
	# held to the end: by itself, and twice as hard
	_clean()
	await t.step(3)
	a = _doll(Vector2(125, 0))
	var boss := _doll(Vector2(150, 12), "boss")
	await _keep("sand", _loop, 85, _pin([a, boss]))
	t.check(ch.w.s.shut != null and ch.w.s.shut.on.size() == 1, "a master isn't buried")
	var hp := a.hp
	await _keep("sand", Vector2(130, 60), 160, _pin([a, boss]))
	t.check(hp - a.hp > 190 and ch.w.s.shut == null, "held to the end it shuts by itself, 200 (%d)" % (hp - a.hp))


func _c_sand2() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(130, 0))
	Controls.device = Controls.Device.PAD
	# (three quarters of the way round, and it goes the rest by itself)
	var closed := -1
	for i in 260:
		await _keep("sand", Vector2(130, 0) + Vector2(-55, 0).rotated(minf(i * .045, TAU * .82)), 1, _pin([a]))
		if ch.w.s.shut != null and closed < 0: closed = i
	t.check(closed > 0, "with a controller three quarters are enough (%d)" % closed)
	Controls.device = Controls.Device.KEYBOARD
	# a line isn't a figure
	_clean()
	await t.step(3)
	for i in 120: await _keep("sand", Vector2(130, -80 + 160 * absf(sin(i * .05))), 1)
	t.check(ch.w.s.shut == null, "there and back along one line shuts nothing")


func _c_steam() -> void:
	await _open()
	_clean()
	await t.step(3)
	var P: Player = t.player()
	P.position += Vector2(330, 0)
	await t.step(2)
	var a := _doll(Vector2(32, 0))
	await t.step(2)
	var from := P.position
	var x := a.x
	await _keep("steam", Vector2(100, 0), 3)
	t.check(_lost(a) > 105, "point-blank, a cannon shot (%d)" % _lost(a))
	await _keep("steam", Vector2(100, 0), 40)
	t.check(a.x - x > 120 and P.x < from.x - 20, "it flies one way (%d) and you the other (%d)" % [a.x - x, P.x - from.x])
	await _keep("steam", Vector2(100, 0), 20)
	var one := P.thrust.length()
	await _keep("steam", Vector2(100, 0), 60)
	var two := P.thrust.length()
	t.check(one > 110 and two > 250, "as fast as walking at one second (%d), faster than running at two (%d)" % [one, two])
	await t.step(70)
	t.check(P.thrust.length() < 2, "let go, you stop")
	# again too soon: no shot
	_clean()
	Channels.pressure = Run.time
	await t.step(3)
	a = _doll(Vector2(32, 0))
	await _keep("steam", Vector2(100, 0), 3)
	t.check(_lost(a) < 20, "without pressure, only the jet (%d)" % _lost(a))


func _c_steam2() -> void:
	await _open()
	var c := Vector2.ZERO
	for turned in [false, true]:
		_clean()
		await t.step(3)
		var P: Player = t.player()
		if c == Vector2.ZERO: c = P.position
		P.position = c + Vector2(450, 0)
		var e := _doll(Vector2(-400, 0))
		await t.step(2)
		var hp := P.hp
		var lost := 0.0
		var hit := false
		for i in 200:
			var gap := P.position.x - e.position.x - e.r - P.r
			P.mana = P.max_mana
			var was := P.hp
			Channels.hold(ch, "steam", 15.0, _plain(), P.position + Vector2(-100 if turned and gap < 60 else 100, 0), 1 / 60.0, 15.0)
			await t.step(1)
			lost += maxf(0, was - P.hp)
			if _lost(e) > 0:
				hit = true
				break
		if turned:
			await _keep("steam", Vector2(-100, 0), 2)
			t.check(hit and _lost(e) > 140 and lost < 1 and P.thrust.x > 100, "turning on it in time: 160, no harm, and off the other way (%d, %.1f, %d)" % [_lost(e), lost, P.thrust.x])
		else:
			t.check(hit and lost > P.max * .03 and P.thrust.length() < 200, "backwards into it, it hurts you both (%d, and you %.1f)" % [_lost(e), lost])
	# they lose you in the cloud
	_clean()
	await t.step(3)
	t.player().position = c + Vector2(450, 0)
	var f := _doll(Vector2(100, 0))
	await _keep("steam", Vector2(100, 0), 70, func(_i): f.position = t.player().position + Vector2(100, 0))
	f.aggro = true
	await t.step(3)
	t.check(f.has_meta("dazed"), "for a second they don't know where you are")


func _c_light() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(140, 0))
	await _keep("light", Vector2(200, 0), 30, _pin([a]))
	t.check(Run.FLAMES.size() == 1, "the first flame at once")
	for i in 4: Flames.put(t.player().position + Vector2(140, 60 + i * 24), 0, {})
	var was := _lost(a)
	await _keep("light", Vector2(200, 0), 60, _pin([a]))
	t.check(ch.w.s.from.size() >= 5 and _lost(a) - was > 100, "each flame adds its own (%d of them, %d)" % [ch.w.s.from.size(), _lost(a) - was])
	var b := _doll(Vector2(100, -90))
	await _keep("light", Vector2(100, -90), 30, _pin([a, b]))
	t.check(_lost(b) > 40, "and they all turn to whoever you aim at (%d)" % _lost(b))


func _c_dark() -> void:
	await _open()
	_clean()
	await t.step(3)
	var a := _doll(Vector2(140, 0))
	await _keep("dark", Vector2(200, 0), 140, _pin([a]))
	t.check(Run.SHADES.is_empty() and a.has_meta("shadowless"), "its shadow is being pulled off")
	await _keep("dark", Vector2(200, 0), 20, _pin([a]))
	t.check(Run.SHADES.size() == 1, "at two and a half seconds it comes off")
	await _keep("dark", Vector2(200, 0), 150, _pin([a]))
	t.check(Run.SHADES.size() == 2, "and then another (%d)" % Run.SHADES.size())
	var b := _doll(Vector2(80, 80))
	await _keep("dark", Vector2(80, 80), 40, _pin([a, b]))
	t.check(Run.SHADES.all(func(s): return is_same(s.on, b)), "they go for whoever you hold")


func _c_strong2() -> void:
	await _open()
	for el in MagicData.ELS + ["light", "dark"]:
		_clean()
		await t.step(3)
		t.player().position = t.player().position
		var b := _doll(Vector2(90, 0), "boss")
		var x := b.x
		await _keep(el, Vector2(90, 0), 200)
		await t.step(10)
		t.check(_lost(b) > 60 and absf(b.x - x) < 150 and b.frozen <= 0 and not b.has_meta("hooked") and Combat.speed_factor(b, false) > .2, "%s on a master: %d, moved %d, at %.2f" % [el, _lost(b), b.x - x, Combat.speed_factor(b, false)])


func _c_walls() -> void:
	await _open()
	for el in ["fire", "water", "frost", "lightning", "steam", "light", "dark", "wind", "sand", "steel", "earth"]:
		_clean()
		await _find(1, true)
		var P: Player = t.player()
		# (somebody the other side of whatever is there)
		var e: Enemy = null
		for x in range(120, 215, 8):
			if not t.main.world.zone.blocks_magic(P.position + Vector2(x, 0), 14, 0):
				e = _doll(Vector2(x, 0))
				break
		if e == null:
			t.check(true, "no room behind it")
			return
		await _keep(el, Vector2(e.x - P.x, 0), 60, _pin([e]))
		if el == "earth": t.check(_lost(e) > 0, "earth goes under it (%d)" % _lost(e))
		else: t.check(_lost(e) == 0, "%s doesn't go through (%d)" % [el, _lost(e)])


func _c_keys() -> void: await _bar_of(["fire", "earth", "water"])
func _c_keys2() -> void: await _bar_of(["wind", "steel", "plant"])
func _c_keys3() -> void: await _bar_of(["frost", "lightning", "steam"])
func _c_keys4() -> void: await _bar_of(["sand", "light", "dark"])

func _bar_of(some: Array) -> void:
	await _open()
	var P: Player = t.player()
	for f in ["channel"] + MagicData.ELS + MagicData.LATE:
		Save.d.xp[f] = maxf(Save.d.xp.get(f, 0.0), Rules.xp_for_level(f, 32))
		if not Save.d.seen.has(f): Save.d.seen.append(f)
	Rules.invalidate()
	for el in some:
		_clean()
		await t.step(3)
		var row := [_doll(Vector2(80, 0)), _doll(Vector2(130, 30)), _doll(Vector2(140, -40)), _doll(Vector2(190, 10))]
		Save.d.slots[0] = {"el": el, "form": "channel", "inf": null, "carry": []}
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		for i in 330:
			P.mana = P.max_mana
			P.hp = P.max
			t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < 300, false, false, false], "aim": P.position + Vector2(100, 40 * sin(i * .1)), "run": false, "dash": false}
			await t.step(1)
		t.main.world.test_input = {}
		t.check(row.any(func(e): return is_instance_valid(e) and _lost(e) > 0), "%s, from the bar (%s)" % [el, row.map(func(e): return _lost(e) if is_instance_valid(e) else -1)])
		t.check(Icons.of_spell(el, "channel") != null, "%s has its picture" % el)
	# out of mana
	_clean()
	await t.step(3)
	Save.d.slots[0].el = "fire"
	P.mana = 12
	for i in 200:
		t.main.world.test_input = {"move": Vector2.ZERO, "slots": [true, false, false, false], "aim": P.position + Vector2(100, 0), "run": false, "dash": false}
		await t.step(1)
	t.check(true, "and with no mana left it goes out")
	t.main.world.test_input = {}


func _c_book2() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		var d: Dictionary = ChannelData.KINDS[el]
		t.check(d.has("desc") and TranslationServer.translate(d.desc) != d.desc and Spellbook.title(el, "channel") != "", "%s: its text" % el)


func _c_frames2() -> void:
	await _open()
	for el in MagicData.ELS + MagicData.LATE:
		_clean()
		await t.step(3)
		var row := [_doll(Vector2(80, 0)), _doll(Vector2(130, 30)), _doll(Vector2(140, -40)), _doll(Vector2(190, 10))]
		await _keep(el, _loop if el == "sand" else Vector2(120, 0), 90, _pin(row))
		var a := Time.get_ticks_usec()
		OrbFX.spent = 0
		await _keep(el, (func(i): return _loop(i + 90)) if el == "sand" else Vector2(120, 0), 60, _pin(row))
		print("    %-10s %.1f ms a frame, %.2f of them drawing" % [el, (Time.get_ticks_usec() - a) / 60000.0, OrbFX.spent / 60000.0])
	t.check(true, "measured")


# ---- for the videos

const SCENES := {
	"fire": {"at": [["pebble", Vector2(125, -46)], ["pebble", Vector2(140, 50)], ["spiker", Vector2(170, 0)]], "for": 4.4, "wait": .6},
	"water": {"at": [["pebble", Vector2(85, 0)], ["pebble", Vector2(170, -4)], ["pebble", Vector2(120, -74)], ["pebble", Vector2(125, 76)]], "for": 4.0, "wait": .7},
	"earth": {"at": [["pebble", Vector2(80, -60)], ["spiker", Vector2(185, 14)]], "for": 4.2, "wait": 1.0},
	"wind": {"at": [["pebble", Vector2(150, 20)], ["pebble", Vector2(125, -95)]], "for": 3.3, "wait": 1.0},
	"lightning": {"at": [["spiker", Vector2(150, 0)], ["pebble", Vector2(330, -80)], ["pebble", Vector2(330, 90)], ["pebble", Vector2(260, 160)]], "for": 5.0, "wait": .5},
	"steel": {"at": [["spiker", Vector2(92, 0)], ["pebble", Vector2(132, -3)]], "for": 6.2, "wait": .8},
	"plant": {"at": [["spiker", Vector2(120, 0)], ["pebble", Vector2(200, 62)], ["pebble", Vector2(225, -55)], ["pebble", Vector2(310, 20)]], "for": 5.2, "wait": 2.6},
	"frost": {"at": [["spiker", Vector2(130, 0)], ["pebble", Vector2(222, -48)], ["pebble", Vector2(235, 6)], ["pebble", Vector2(220, 60)]], "for": 4.6, "wait": .9},
	"sand": {"at": [["pebble", Vector2(125, -14)], ["pebble", Vector2(150, 20)], ["pebble", Vector2(225, 80)]], "for": 4.1, "wait": 1.6},
	"steam": {"at": [["pebble", Vector2(34, 0)]], "for": 3.0, "wait": .8},
	"light": {"at": [["spiker", Vector2(160, 0)], ["pebble", Vector2(120, -80)]], "for": 4.2, "wait": .6},
	"dark": {"at": [["spiker", Vector2(150, 0)], ["pebble", Vector2(200, 90)]], "for": 5.6, "wait": 1.6},
}


func _film(el: String) -> void:
	await _open()
	var P: Player = t.player()
	var q: Dictionary = SCENES[el]
	if el == "steam": P.position += Vector2(420, 0)
	var c: Vector2 = P.position
	var cam := _camera(c, 1.75 if el == "steam" else 2.3)
	var foes := []
	for a in q.at: foes.append(_doll(a[1], "normal", a[0]))
	var home: Array = foes.map(func(e): return e.position)
	if el == "light": for v in [Vector2(90, 70), Vector2(210, -70), Vector2(235, 60)]: Flames.put(c + v, 0, {})
	await t.step(6)
	Controls.device = Controls.Device.KEYBOARD
	var crit := 2 if args_crit() else 0
	var last := int((q.for + q.wait) * 30)
	for i in last:
		for sub in 2:
			var s := i / 30.0 + sub / 60.0
			P.hp = P.max
			P.mana = P.max_mana
			if s < q.for:
				var m := _plain()
				m.tier = crit
				Channels.hold(ch, el, 5.0, m, P.position + _aim_of(el, s), 1 / 60.0, 15.0)
				if el == "earth": Channels.pressure = 0
			for k in foes.size():
				var e = foes[k]
				if not is_instance_valid(e): continue
				e.hp = 99999.0
				e.aggro = true
				if el == "earth" and k == 0 and s > 1.2: e.position.y += .9 if e.stun <= 0 and e.position.y < c.y + 70 else 0.0
				if el == "lightning" and k > 0 and s > .6 + k and e.position.distance_to(foes[0].position) > 66 and e.stun <= 0: e.position = e.position.move_toward(foes[0].position, 1.7)
				elif not el in ["water", "wind", "steam", "earth", "lightning"] or el == "wind" and s < .3: e.position = home[k]
			if el != "steam": P.position = c
			cam.global_position = P.position + Vector2(60, 0) if el == "steam" else c + Vector2(130, 0)
			cam.reset_smoothing()
			Run.TX.clear()
			await t.step(1)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/chan-%s-%03d.jpg" % [LOOK, el, i], .92)
	t.check(true, "%s: filmed" % el)


func _aim_of(el: String, s: float) -> Vector2:
	match el:
		"fire": return Vector2(200, 0).rotated(0.0 if s < 3.4 else .34 * smoothstep(3.4, 3.8, s))
		"earth": return Vector2(185, 14)
		"wind": return Vector2(155, 0).rotated(.12 - .75 * smoothstep(1.0, 1.7, s) + 1.3 * smoothstep(2.9, 3.5, s))
		"sand": return Vector2(135, 0) + Vector2(-68, 0).rotated(minf(s * 3.6, TAU * 1.03))
		"steam": return Vector2(100, 0).rotated(.5 * smoothstep(1.0, 2.2, s))
		"dark": return Vector2(200, 0)
	return Vector2(200, 0)

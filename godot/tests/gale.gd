extends RefCounted
## The mountain in small (v0.141): its heights and falls, the drop, the bridges, the cloud and the gusts.

var t
const T := 48.0
const PARTS := ["levels", "climb", "falls", "drop", "thrown", "bridge", "cloud", "gust", "creatures", "reach", "panel", "look"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(at: Vector2, calm := true) -> void:
	await t.from_save("mid", "gale", at * T)
	for e in Run.E: e.queue_free()
	Run.E.clear()
	await t.step(5)
	if calm: Peaks.w.t = -1000.0
	Run.P.hp = Run.P.max


func _go(to: Vector2, most := 400, near := 8.0) -> void:
	for i in most:
		var d: Vector2 = to * T - Run.P.position
		if d.length() < near: break
		t.main.world.test_input = {"slots": [false, false, false, false], "move": d.normalized()}
		await t.step(1)
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}
	await t.step(1)


func _push(dir: Vector2, n: int) -> void:
	t.main.world.test_input = {"slots": [false, false, false, false], "move": dir}
	await t.step(n)
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}


func _lv() -> float: return Heights.level(Run.zone, Run.P.position)


func _levels() -> void:
	await _in(Vector2(30, 92))
	for q in [[30, 90, 0], [30, 75, 1], [30, 63, 2], [30, 51.6, 3], [30, 43, 4], [30, 34, 5], [14, 23.4, 6], [36, 22.4, 7], [30, 12, 8], [30, 4, 9], [55, 40, 0]]:
		t.check(Heights.level(Run.zone, Vector2(q[0], q[1]) * T) == q[2], "height %d at %s (%s)" % [q[2], Vector2(q[0], q[1]), Heights.level(Run.zone, Vector2(q[0], q[1]) * T)])
	t.check(Heights.in_void(Run.zone, Vector2(25.6, 27) * T) and not Heights.in_void(Run.zone, Vector2(25.6, 23) * T), "nothing between the crags, but for the bridge")
	t.check(Heights.fall_damage(2, 100) == 15 and Heights.fall_damage(3, 100) == 35 and Heights.fall_damage(4, 100) == 60 and Heights.fall_damage(7, 100) == 60, "a long fall hurts more, up to a limit")


## From the meadow to the top, on foot.
func _climb() -> void:
	await _in(Vector2(20, 85))
	var seen_ := {}
	for p in [[20, 74], [33.6, 70], [34, 62], [28, 60.4], [14, 60], [12, 53], [16, 51.6], [22, 50.6], [32, 49.2], [33, 40.6], [28, 40.8], [24, 41], [16.4, 40.6], [16, 35], [18.6, 32.3], [17, 25.4], [20.6, 23.2], [31, 22.8], [34, 22.4], [36.2, 20.6], [37, 13.6], [28, 12], [28, 4]]:
		await _go(Vector2(p[0], p[1]))
		seen_[int(_lv())] = true
		if Run.P.position.distance_to(Vector2(p[0], p[1]) * T) > 14:
			t.check(false, "stuck on the way to %s, at %s" % [p, Run.P.position / T])
			return
	t.check(seen_.size() == 9 and _lv() == 9 and Run.P.hp == Run.P.max, "up through the ten heights without a scratch (%s)" % [seen_.keys()])


func _falls() -> void:
	# one height: nothing; five, over the eastern wall
	await _in(Vector2(26, 53.8))
	await _push(Vector2.DOWN, 90)
	t.check(_lv() == 2 and Run.P.hp == Run.P.max, "one height down doesn't hurt (%s, hp %.0f of %.0f)" % [_lv(), Run.P.hp, Run.P.max])
	await _in(Vector2(47.6, 36))
	await _push(Vector2.RIGHT, 24)
	t.check(_lv() == 5, "at the edge you stop first")
	await _push(Vector2.RIGHT, 70)
	t.check(_lv() == 0 and absf(Run.P.hp - Run.P.max * .4) < Run.P.max * .06, "five heights down, more than half your health (%s, %.0f of %.0f)" % [_lv(), Run.P.hp, Run.P.max])
	await _push(Vector2.LEFT, 60)
	t.check(_lv() == 0 and Run.P.x > 49.6 * T, "and nobody climbs back up the wall")


func _drop() -> void:
	await _in(Vector2(26, 32.6))
	await _push(Vector2.UP, 60)
	t.check(not Run.P.drop.is_empty(), "over the back edge there is nothing under you")
	await t.step(30)
	await t.shot("gale-falling.png")
	await t.step(60)
	t.check(Run.P.drop.is_empty() and _lv() == 4, "through the cloud onto the ledge below (%s)" % _lv())
	t.check(Run.P.hp > 0 and Run.P.hp < Run.P.max * .5, "alive, but badly hurt (%.0f of %.0f)" % [Run.P.hp, Run.P.max])
	Run.P.hp = Run.P.max * .3
	Run.P.position = Vector2(26, 32.6) * T
	await _push(Vector2.UP, 170)
	t.check(Run.mode == "play" and Run.P.hp >= Run.P.max * .09, "it never kills you (%.0f)" % Run.P.hp)
	await _go(Run.P.position / T + Vector2(1, 0))
	t.check(_lv() == 4, "and you walk on")


func _thrown() -> void:
	await _in(Vector2(26, 40.8))
	var e := Enemy.make("devil", Vector2(28, 32.4) * T, 1)
	t.main.world.add_creature(e)
	e.make_dummy()
	await t.step(20)
	t.check(e.hp > 0 and not Heights.in_void(Run.zone, e.position), "a creature keeps to its ledge")
	e.ky = -700
	await t.step(30)
	t.check(not is_instance_valid(e) or e.hp <= 0, "and thrown over, it is gone")
	var b := Enemy.make("tempest", Vector2(32, 33) * T, 1, "boss")
	t.main.world.add_creature(b)
	b.make_dummy()
	b.ky = -1400
	await t.step(40)
	t.check(b.hp > 0 and not Heights.in_void(Run.zone, b.position), "a master doesn't go over")


func _bridge() -> void:
	await _in(Vector2(20, 23.4))
	await _go(Vector2(25.6, 23))
	t.check(Heights.bridge_at(Run.zone, Run.P.position) >= 0 and _lv() >= 6 and Run.P.drop.is_empty(), "on the bridge you are up there (%s)" % _lv())
	await _push(Vector2.DOWN, 60)
	t.check(Run.P.drop.is_empty() and Heights.bridge_at(Run.zone, Run.P.position) >= 0, "its ropes hold you")
	await t.shot("gale-bridge.png")
	await _go(Vector2(33, 22.7))
	t.check(_lv() == 7, "and it takes you across")


func _cloud() -> void:
	for q in [["below", Vector2(34, 62.4), 0], ["inside", Vector2(20, 51), 1], ["above", Vector2(24, 33), 2], ["village", Vector2(18, 23), 2], ["top", Vector2(28, 9.6), 2]]:
		await _in(q[1])
		await t.step(60)
		var s := Peaks.seen(Peaks.w.h)
		t.check(s[q[2]] > .95, "the cloud from %s (%s)" % [q[0], s])
		await t.shot("gale-cloud-%s.png" % q[0])
	t.check(not Peaks.in_cloud(Run.P.position) and Peaks.in_cloud(Vector2(30, 51) * T), "only two heights are in it")


## The gust at its strongest where you stand.
func _blow(u := .5) -> void:
	Peaks.w.t = PeaksData.EVERY * 3 - PeaksData.BLOW * (1 - u) + Run.P.position.distance_to(Peaks.w.nest) / PeaksData.SPEED


func _gust() -> void:
	var went := {}
	for q in [["meadow", Vector2(30, 90)], ["ledge", Vector2(24, 33)], ["top", Vector2(24, 6)]]:
		await _in(q[1], false)
		_blow(-.4)
		t.check(Peaks.gust(Run.P.position)[0] == "warn", "it warns first")
		if q[0] == "ledge": await t.shot("gale-warn.png")
		await t.step(20)
		var from: Vector2 = Run.P.position
		_blow(.0)
		await t.step(38)
		if q[0] != "top": await t.shot("gale-gust-%s.png" % q[0])
		await t.step(80)
		went[q[0]] = from.distance_to(Run.P.position)
	t.check(went.meadow < 26 and went.ledge > went.meadow * 2 and went.top > went.ledge, "stronger the higher you are (%s)" % went)
	# behind a rock, or at the foot of higher ground, it doesn't touch you
	await _in(Vector2(38, 38.7), false)
	var at: Vector2 = Run.P.position
	_blow(.0)
	await t.step(100)
	t.check(Peaks.sheltered(Run.P.position) and at.distance_to(Run.P.position) < 6, "at the foot of a wall you are out of it (%.0f)" % at.distance_to(Run.P.position))
	var rock := []
	for c in Run.zone.map.circles: if int(c[3]) == 0 and c[2] > 30 and Heights.level(Run.zone, Vector2(c[0], c[1])) == 8: rock = c
	var r := Vector2(rock[0], rock[1])
	await _in((r + Peaks.way(r) * 60) / T, false)
	at = Run.P.position
	_blow(.0)
	await t.step(100)
	t.check(at.distance_to(Run.P.position) < 6, "and behind a rock (%.0f)" % at.distance_to(Run.P.position))
	# close to an edge, high up, it throws you over
	await _in(Vector2(36, 24.4), false)
	_blow(.0)
	await t.step(75)
	t.check(not Run.P.drop.is_empty() or _lv() == 4, "up on the crags it throws you over (%s)" % _lv())


func _creatures() -> void:
	await _in(Vector2(18, 34), false)
	var e := Enemy.make("devil", Vector2(36, 24.4) * T, 1)
	t.main.world.add_creature(e)
	e.make_dummy()
	Peaks.w.t = PeaksData.EVERY * 3 - PeaksData.BLOW + e.position.distance_to(Peaks.w.nest) / PeaksData.SPEED
	await t.step(100)
	t.check(not is_instance_valid(e) or e.hp <= 0, "it blows creatures over the edge too")
	# in the cloud they notice you from nearer; and never from far below
	await _in(Vector2(20, 51))
	var c := Enemy.make("devil", Vector2(26, 51) * T, 1)
	t.main.world.add_creature(c)
	await t.step(10)
	t.check(not c.aggro, "in the cloud a creature doesn't notice you from six squares")
	c.position = Vector2(23.4, 51) * T
	await t.step(10)
	t.check(c.aggro, "but it does from three and a half")
	await _in(Vector2(48, 36))
	var f := Enemy.make("devil", Vector2(53.4, 36) * T, 1)
	t.main.world.add_creature(f)
	await t.step(10)
	t.check(not f.aggro, "nor from five heights below")


func _reach() -> void:
	await _in(Vector2(30, 5), false)
	_blow()
	var d: Vector2 = Peaks.way(Run.P.position) * 100
	var with := Peaks.reach(Run.P.position, Run.P.position + d)
	var against := Peaks.reach(Run.P.position, Run.P.position - d)
	t.check(with > .3 and against < -.3 and absf(Peaks.reach(Run.P.position, Run.P.position + d.orthogonal())) < .01, "farther with the wind, less against it (%.2f, %.2f)" % [with, against])
	Peaks.w.t = 0
	t.check(Peaks.reach(Run.P.position, Run.P.position + d) == 0, "and nothing without it")


func _panel() -> void:
	await _in(Vector2(26, 33))
	t.main.world.enter_zone("hub", Vector2(1310, 1140))
	await t.step(5)
	t.check(not Peaks.on() and not Heights.in_void(Run.zone, Run.P.position), "nothing of it stays when you leave")
	t.main.world.enter_zone("gale", Vector2(18, 34) * T)
	await t.step(5)
	t.check(Peaks.on() and _lv() == 5, "and it is there again when you come back")


func _look() -> void:
	for q in [["meadow", Vector2(30, 86)], ["wood", Vector2(24, 71)], ["wall", Vector2(53, 40)], ["snow", Vector2(20, 11)]]:
		await _in(q[1])
		await t.step(50)
		await t.shot("gale-look-%s.png" % q[0])

extends RefCounted
## "The storm" (v0.146), piece by piece. Whole, with the keys: tests/storm_play.gd. One part: node tools/godot/test.mjs storm <part>

var t
const T := 48.0
const PARTS := ["places", "ways", "begins", "table", "wenna", "basins", "nets", "ties", "cave", "flies", "blows", "hesper", "corin", "falls", "creatures", "run", "runlie", "light", "words", "looks", "looks2", "looks3", "looks4", "panel", "panel2", "again"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(what: String, at = null) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	Storm.rehearse(t.main.world, what)
	await t.step(3)
	_calm()
	if at != null: Run.P.position = at
	await t.step(2)


func _calm() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


func _until(f: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if f.call(): return true
		await t.step(1)
	return f.call()


func _hold(on: bool) -> void: t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO, "hold": on}
func _still() -> void: _hold(false)


func _pick(label: String) -> void:
	for b in t.main.dialog.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and b.text.ends_with(tr_(label)):
			b.pressed.emit()
			await t.step(4)
			return
	t.check(false, "there is an answer: %s, in %s" % [label, t.main.dialog.find_children("*", "Button", true, false).map(func(b): return b.text)])
func tr_(s: String) -> String: return TranslationServer.translate(s)


func _places() -> void:
	await _in("dagny")
	var z: Zone = Run.zone
	var S := StormData
	var ok := func(q: Array, r: float, what: String) -> void: t.check(not z.bad_step(Storm.sq(q), r) and not Heights.in_void(z, Storm.sq(q)), "%s at %s" % [what, q])
	for id in S.OUT: ok.call(S.OUT[id], 10, id + " in the rain")
	for id in S.OUT_LATE: ok.call(S.OUT_LATE[id], 10, id + " below")
	for q in S.DOORS: ok.call(q, 13, "a door")
	for q in [S.WREN, S.YOU, S.RUN_YOU, S.RUN_TO, S.HESPER, S.CORIN, S.GUEST, [60.0, 75.9], [61.6, 88.8]]: ok.call(q, 13, "room")
	for q in S.BASINS + [S.HEAP, S.DOOR] + S.TIES.map(func(x): return x.at[0]) + S.TIES.map(func(x): return x.at[1]):
		var p := Storm.sq(q)
		var free := range(16).filter(func(k): return not z.bad_step(p + Vector2.from_angle(TAU * k / 16) * 46, 12) and not Heights.in_void(z, p + Vector2.from_angle(TAU * k / 16) * 46)).size()
		t.check(free >= 4, "you can get to %s (%d of 16)" % [q, free])
	for n in S.NETS: for k in ["a", "b"]:
		var p := Storm.sq(n[k])
		var free := range(16).filter(func(j): return not z.bad_step(p + Vector2.from_angle(TAU * j / 16) * 44, 12) and not Heights.in_void(z, p + Vector2.from_angle(TAU * j / 16) * 44)).size()
		t.check(free >= 4 and not Heights.in_void(z, p), "a post at %s (%d of 16)" % [n[k], free])
	for id in S.SEATS: t.check(not Heights.in_void(z, Storm.sq(S.SEATS[id])), id + "'s seat")
	t.check(not z.bad_step(Storm.sq(S.TABLE) + Vector2(4, 104), 12), "where you sit")


func _ways() -> void:
	await _in("nets")
	var z: Zone = Run.zone
	var S := StormData
	for id in S.HOMES:
		var way := Isles.way(z, Storm.sq(S.DOORS[S.HOMES[id]]), Storm.sq(S.RUN_TO))
		t.check(way.size() > 0, "%s can get out (%d points)" % [id, way.size()])
	t.check(Isles.way(z, Storm.sq(S.DOORS[6]), Storm.sq(S.RUN_TO), [5]).size() > 0, "Tove, with the bridge gone")
	t.check(Isles.way(z, Storm.sq(S.HESPER), Storm.sq(S.HEAP) + Vector2(0, 60)).size() > 0, "Hesper to the cave")
	t.check(Isles.way(z, Storm.sq(S.CORIN), Storm.sq(S.HEAP) + Vector2(0, 60)).size() > 0, "Corin to the cave")
	for q in S.NETS: for k in ["a", "b"]: t.check(Isles.way(z, Storm.sq([57.6, 76.4]), Isles.firm(z, Storm.sq(q[k]))).size() > 0, "to the post at %s" % [q[k]])


func _begins() -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	Nest.rehearse(t.main.world, "chain")
	await t.step(3)
	_calm()
	t.check(Storm.state() == "", "nothing yet")
	Nest._d().plan = "loose"
	Nest.settle("loose")
	await t.step(2)
	t.check(Storm.state() == "table" and Save.d.quests.has("storm"), "opening the shackle begins it")
	t.check(Storm.mode() == "", "and she doesn't fly while the Spire is as it was")
	# with the Spire finished, the chain can wait for the village
	Nest.rehearse(t.main.world, "chain")
	for k in ["storm"]: Save.d.erase(k)
	Save.d.quests.erase("storm")
	Save.d.seals.append("gales")
	await t.step(3)
	_calm()
	t.main.dialog.open("nest:chain")
	await t.step(3)
	await _pick(NestWords.C_LOOSE)
	await _pick(StormWords.CHAIN_WAIT)
	t.check(Storm.state() == "table" and Nest.chain() == "", "told first, opened afterwards")
	Nest.settle("loose")
	await t.step(3)
	t.check(Storm.mode() == "flies", "and then she flies there and then")


func _table() -> void:
	await _in("table")
	await _until(func(): return Run.talk_to == "storm:table", 1)
	t.check(Run.talk_to == "storm:table", "the long table (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(4)
	t.check(Mates.people().size() == 9 and Storm.w.sit, "they all sit down")
	await t.shot("storm_table.png")
	t.check(Storm.offers() == ["ivo", "soil"], "two things: %s" % [Storm.offers()])
	await _pick(StormWords.Q_SOIL)
	await _pick(StormWords.Q_WAIT)
	await _pick(StormWords.Q_IVO)
	await t.shot("storm_table2.png")
	for i in 2: await _pick(StormWords.Q_WAIT)
	await _pick(StormWords.BYE)
	await t.step(4)
	t.check(Storm.state() == "work" and not Storm.w.sit, "convinced")
	t.check(Prep.on() and Mates.people().size() == 3, "and three of them come to pull")
	# with one, it isn't enough
	await _in("table")
	Nest._d().told = ""
	await t.tap("interact")
	await t.step(4)
	await _pick(StormWords.Q_SOIL)
	await _pick(StormWords.Q_WAIT)
	await _pick(StormWords.BYE)
	t.check(Storm.state() == "table" and Storm._d().proofs == ["soil"], "one isn't enough")
	# and with three, the ropes are theirs
	await _in("table")
	Save.d.basins = {"full": true, "seen": true}
	await t.tap("interact")
	await t.step(4)
	for q in [StormWords.Q_SOIL, StormWords.Q_IVO, StormWords.Q_PAINT]:
		await _pick(q)
		await _pick(StormWords.Q_WAIT)
	for i in 2: await _pick(StormWords.Q_WAIT)
	await _pick(StormWords.BYE)
	t.check(Storm.state() == "work" and Prep.ties() == 7, "with three, the ropes are done")


func _wenna() -> void:
	await _in("field")
	_calm()
	t.main.world.player.position = Storm.sq(StormData.FIELD) + Vector2(20, 70)
	await _until(func(): return Run.talk_to == "storm:soil", 2)
	t.check(Run.talk_to == "storm:soil", "a handful of it (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Storm._d().soil == "got", "got")
	Storm._d().soil = ""
	Save.d.troubles = {"dryfield": {"state": "done", "at": 0.0, "el": "water"}}
	Save.d.flow = {"state": "done"}
	t.main.dialog.open("wenna")
	await t.step(3)
	var thanks: Array = t.main.dialog.find_children("*", "Button", true, false)
	if Storm.state() == "table" and thanks.size() == 2 and not thanks[1].text.ends_with(tr_(StormWords.Q_ELSE)):      # (she wants to pay you for her field)
		thanks[1].pressed.emit()
		await t.step(4)
		if not t.main.dialog.visible: t.main.dialog.open("wenna")
		await t.step(4)
	await _pick(StormWords.W_ASK)
	await _pick(StormWords.BYE)
	t.check(Storm._d().soil == "wenna" and ZoneMarks.away("wenna"), "she goes herself")
	await _in("wenna")
	t.check(Mates.by("wenna") != null, "and there she is")
	await t.tap("interact")
	await t.step(4)
	await t.shot("storm_wenna.png")
	await _pick(StormWords.Q_WENNA)
	await _pick(StormWords.Q_WAIT)
	await _pick(StormWords.Q_IVO)


func _basins() -> void:
	await _in("basins")
	var e: Enemy = Run.E.filter(func(x): return x.trouble == "storm-basin")[0]
	Combat.hit_enemy(e, 5, "steel", {}, {"form": "orb"})
	t.check(Basins.w.k == 0, "steel does nothing to it")
	for i in 9:
		if Basins.w.run >= 0: break
		Combat.hit_enemy(e, 5, "water", {}, {"form": "orb"})
		await t.step(10)
	t.check(Basins.w.run >= 0, "water fills it")
	await t.step(200)
	await t.shot("storm_basins.png")
	t.check(await _until(func(): return Basins.open(), 12), "down to the last one, and it opens")
	await t.step(120)
	Run.P.position = Storm.sq(StormData.DOOR) + Vector2(0, 52)
	await t.step(3)
	await t.shot("storm_basins2.png")
	t.check(Run.talk_to == "basins:in", "you can go in (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(6)
	t.check(Run.zone.id == "eyrie", "behind it")
	Run.P.position = Storm.sq(StormData.PAINTED) + Vector2(0, 70)
	await t.step(30)
	await t.shot("storm_eyrie.png")
	t.check(Run.talk_to == "basins:paint", "a painted wall (%s)" % Run.talk_to)
	Run.front_now = "painted"
	await t.step(80)
	await t.shot("storm_painted.png")
	await t.tap("interact")
	await t.step(130)
	await t.shot("storm_painted2.png")
	t.check(Basins.seen(), "seen")


func _nets() -> void:
	await _in("nets")
	Peaks.w.t = PeaksData.EVERY * 3 + 1.5
	Run.P.position = Storm.sq(StormData.NETS[0].a) + Vector2(10, 44)
	await t.step(5)
	t.check(Run.talk_to == "prep:net:0", "a post (%s)" % Run.talk_to)
	t.check(await _until(func(): return Mates.near(Storm.sq(StormData.NETS[0].b), 110).size() > 0, 25), "somebody goes to the other")
	Peaks.w.t = PeaksData.EVERY * 5 + .3 + Run.P.position.distance_to(Peaks.w.nest) / PeaksData.SPEED
	_hold(true)
	await t.tap("interact")
	await t.step(180)
	await t.shot("storm_net.png")
	t.check(await _until(func(): return Storm._d().nets[0] == 1, 8), "up, in one go (%s)" % Prep.w.nets[0].k)
	_still()
	t.check(await _until(func(): return Prep.has_bird(), 6), "she comes to try it")
	await _until(func(): return not Prep.has_bird() or Prep.w.bird.t > 2.0, 6)
	await t.shot("storm_net2.png")
	t.check(await _until(func(): return Storm._d().nets[0] == 2, 8), "and it holds")
	# caught halfway by a gust
	Run.P.position = Storm.sq(StormData.NETS[3].a) + Vector2(20, 44)
	Peaks.w.t = PeaksData.EVERY * 5 + .3 + Run.P.position.distance_to(Peaks.w.nest) / PeaksData.SPEED
	await t.step(4)
	t.check(Run.talk_to == "prep:net:3", "another (%s)" % Run.talk_to)
	_hold(true)
	await t.tap("interact")
	await t.step(100)
	var k: float = Prep.w.nets[3].k
	t.check(k > .1, "going up (%s)" % k)
	Peaks.w.t = PeaksData.EVERY * 6 - PeaksData.BLOW + 1.2 + Run.P.position.distance_to(Peaks.w.nest) / PeaksData.SPEED - .3
	await t.step(20)
	t.check(Prep.w.nets[3].k < .1, "and it comes down (%s)" % Prep.w.nets[3].k)
	# with iron at its posts it doesn't
	_still()
	Combat.hit_enemy(Prep.w.nets[3].e, 5, "steel", {}, {"form": "orb"})
	t.check(Prep.w.nets[3].brace, "braced")


func _ties() -> void:
	await _in("ties")
	Peaks.w.t = PeaksData.EVERY * 3 + 1.0
	var at := func(i: int, j: int) -> void:
		Run.P.position = Storm.sq(StormData.TIES[i].at[j]) + Vector2(0, 26)
		await t.step(4)
	await at.call(1, 0)
	t.check(Run.talk_to == "prep:tie:1:0", "a peg (%s)" % Run.talk_to)
	_hold(true)
	await t.tap("interact")
	await t.step(84)
	await t.shot("storm_tie.png")
	_still()
	await t.step(3)
	t.check(Storm._d().ties[2] == 1, "taut (%s)" % [Storm._d().ties[2]])
	await at.call(1, 1)
	_hold(true)
	await t.tap("interact")
	await t.step(40)
	_still()
	await t.step(3)
	t.check(Storm._d().ties[3] == 2, "slack (%s)" % [Storm._d().ties[3]])
	Prep._tries(1)
	t.check(Storm._d().ties[2] == 3 and Storm._d().ties[3] == 0, "tried: one holds, the other dances")
	await t.step(3)
	_hold(true)
	await t.tap("interact")
	await t.step(150)
	_still()
	t.check(Storm._d().ties[3] == 0, "too tight, and it slips")


func _cave() -> void:
	await _in("cave")
	Run.P.position = Storm.sq(StormData.HEAP) + Vector2(0, 58)
	await t.step(4)
	t.check(Run.talk_to == "prep:heap", "the heap (%s)" % Run.talk_to)
	await t.shot("storm_heap.png")
	_hold(true)
	await t.tap("interact")
	await t.step(120)
	_still()
	await t.step(2)
	t.check(Storm._d().heap > .1, "by hand (%s)" % Storm._d().heap)
	for i in 6:
		var l := Run.E.filter(func(x): return x.trouble == "prep-heap")
		if l.is_empty(): break
		Combat.hit_enemy(l[0], 5, "earth", {}, {"form": "orb"})
		await t.step(20)
	t.check(Storm._d().cave == 1, "open")
	await t.step(4)
	t.check(Run.talk_to == "storm:down", "down (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(5)
	t.check(Run.zone.id == "shelter" and Run.E.size() > 2, "something lives there")
	Run.P.position = Vector2(25, 20) * T
	_calm()
	await t.step(140)
	t.check(Storm._d().cave == 2, "clean")
	Run.P.position = Vector2(10.6, 8) * T
	await t.step(40)
	await t.shot("storm_shelter.png")
	t.check(Run.talk_to == "prep:capes", "the capes (%s)" % Run.talk_to)
	Run.P.position = Vector2(23, 8.8) * T
	await t.step(30)
	await t.shot("storm_shelter2.png")


func _flies() -> void:
	await _in("flies")
	t.check(Storm.mode() == "flies", "it begins at the Spire's door")
	for i in 7:
		await t.step(90)
		await t.shot("storm_fly%d.png" % i)
	t.check(await _until(func(): return Storm.mode() == "night", 6), "and the night")
	t.check(Storm.flown() and Peaks.gust(Vector2(3000, 3000))[0] == "", "no more gusts of hers")
	await _in("unwarned")
	t.check(Storm.mode() == "run", "or running")


func _blows() -> void:
	await _in("storm")
	t.check(Storm.mode() == "night" and Run.P.position.distance_to(Storm.sq(StormData.YOU)) < 30, "out in it")
	Storm.w.next = .1
	await _until(func(): return not Storm.w.blow.is_empty() and Storm.w.blow.hit, 6)
	await t.step(30)
	t.check(Storm._d().roofs.is_empty(), "the net holds, and nobody loses anything")
	var f := Storm.force(Vector2(58, 74) * T)
	t.check(f < 60 and Storm.force(Vector2(58, 54) * T) > 100, "calm behind it (%s), not before it" % f)
	# a rope loose, and tied again
	await _until(func():
		_calm()
		Run.P.hp = Run.P.max
		return Storm.w.loose[3], 20)
	Run.P.position = Storm.sq(StormData.NETS[3].a) + Vector2(16, 40)
	await t.step(3)
	t.check(Run.talk_to == "storm:fix:3", "its rope (%s, %s, %s, %s)" % [Run.talk_to, Storm.w.loose, Storm.w.torn, Run.P.position / T])
	_hold(true)
	await t.tap("interact")
	await t.step(130)
	_still()
	t.check(not Storm.w.loose[3], "fast again")
	# and one left loose doesn't
	Storm.w.loose[1] = true
	Storm._hits(1)
	t.check(Storm.w.torn.has(1) and Storm._d().roofs == [0], "torn, and a roof with it: %s" % [Storm._d().roofs])
	Storm._hits(1)
	# all of it, from here to the end
	for e in Run.E: e.queue_free()
	Run.E = []
	Storm.w.n = StormData.BLOWS.size()
	Storm.w.blow = {}
	t.check(await _until(func(): return Storm.mode() == "light", 8), "it stops")
	t.check(Storm.end() == "ready", "ready")
	# half ready: what nobody tied goes
	await _in("unready")
	Storm._hits(0)
	t.check(Storm._d().roofs == [2, 4], "the house nobody tied, net or no net: %s" % [Storm._d().roofs])
	Storm._hits(3)
	t.check(Storm._d().roofs == [2, 4, 6], "and the one with no net: %s" % [Storm._d().roofs])
	Storm._boards(0)
	t.check(Storm.w.fly.size() > 3, "boards fly")


func _hesper() -> void:
	await _in("missing")
	Storm.w.t = StormData.MISSED - .1
	await t.step(20)
	t.check(Storm.w.miss.has("hesper") and Storm.w.miss.has("corin"), "two of them missing")
	Storm.w.n = 0
	Storm.w.next = 99.0
	var m: Mate = Storm.w.miss.hesper.m
	Run.P.position = m.position + Vector2(20, 50)
	await t.step(4)
	t.check(Run.talk_to == "storm:tell", "tell her (%s)" % Run.talk_to)
	await t.shot("storm_hesper.png")
	await t.tap("interact")
	t.check(Nest.told() and Storm.w.miss.hesper.st == "with", "told, and she comes")
	# to the cave, with her behind
	for q in Isles.way(Run.zone, Run.P.position, Storm.sq(StormData.HEAP) + Vector2(0, 70)):
		for i in 900:
			var d: Vector2 = q - Run.P.position
			if d.length() < 12: break
			t.main.world.test_input = {"move": d.normalized(), "slots": [false, false, false, false], "run": false}
			_calm()
			await t.step(1)
	_still()
	t.check(await _until(func(): return Storm.w.miss.hesper.st == "safe", 6), "safe (%s, she %s, you %s, %s)" % [Storm.w.miss.hesper.st, m.position / T if is_instance_valid(m) else null, Run.P.position / T, Storm.w.miss.hesper.way])


func _corin() -> void:
	await _in("missing")
	Storm.w.t = StormData.MISSED - .1
	await t.step(20)
	Storm.w.next = 99.0
	var m: Mate = Storm.w.miss.corin.m
	Run.P.position = m.position + Vector2(-34, 34)
	await t.step(4)
	t.check(Run.talk_to == "storm:rope", "the rope with him (%s)" % Run.talk_to)
	_hold(true)
	await t.tap("interact")
	await t.step(100)
	await t.shot("storm_corin.png")
	t.check(await _until(func(): return Storm.w.miss.corin.st == "with", 6), "he lets go")
	_still()
	# too far from you when it blows
	Run.P.position = Vector2(26, 71) * T
	Storm.w.torn = [1]
	Storm._sweeps(1)
	t.check(Storm.dead("corin") and Mates.by("corin") == null, "swept away")
	Storm.w.miss.hesper.left = 0
	await t.step(3)
	t.check(Storm.dead("hesper"), "and she waited too long")
	t.check(Save.d.quests.nest.state == "done", "her quest doesn't hang")


func _falls() -> void:
	await _in("storm")
	Storm.w.next = 99.0
	Run.P.position = Vector2(55, 62.6) * T
	Run.P.hp = Run.P.max
	await _until(func(): return not Run.P.drop.is_empty(), 2)
	t.check(not Run.P.drop.is_empty(), "over the edge")
	t.check(await _until(func(): return Run.P.drop.is_empty(), 4), "and hauled up")
	t.check(Run.P.position.y < 84 * T and not Heights.in_void(Run.zone, Run.P.position) and Run.P.hp > Run.P.max * .7, "on firm ground %s, %s of %s" % [Run.P.position / T, Run.P.hp, Run.P.max])
	Run.P.position = Vector2(60, 86) * T
	await t.step(3)
	t.check(Run.P.position.y <= 84.6 * T, "the rope doesn't reach farther")
	Run.P.hp = 0
	await _until(func(): return Run.mode == "dead", 2)
	await _until(func(): return Run.mode == "play", 12)
	t.check(Storm.mode() == "night" and Storm.w.t < 6, "and if you fall, from the beginning")


func _creatures() -> void:
	await _in("storm")
	Storm.w.come = 0
	await t.step(5)
	var n := Run.E.size()
	t.check(n > 0, "they come with it (%d)" % n)
	for e in Run.E:
		e.position = Vector2(randf_range(43, 48), 60.5) * T
	Storm.w.torn = [3]
	Storm.w.blow = {"i": 3, "slack": false, "t": StormData.WARN, "hit": true}
	await t.step(110)
	t.check(Run.E.filter(func(e): return e.hp > 0).size() < n, "and it takes them (%d left)" % Run.E.filter(func(e): return e.hp > 0).size())


func _run_through(knocks: Array) -> void:
	var P := Run.P
	for h in knocks:
		P.position = Storm.sq(StormData.DOORS[h]) + Vector2(0, 30)
		await t.step(4)
		t.check(Run.talk_to == "storm:knock:%d" % h, "a door: %s" % Run.talk_to)
		if h in [7, 3]: await t.shot("storm_knock%d.png" % h)
		await t.tap("interact")
		await t.step(20)


func _run() -> void:
	await _in("unwarned")
	await _run_through([7, 6, 5, 3, 0, 2, 4])
	t.check(Storm._d().hurt.is_empty() and Storm.w.who.values().all(func(q): return q.st != "in"), "they are all out")
	Run.P.position = Vector2(61, 88.5) * T
	t.check(await _until(func(): return Storm.w.is_empty() or Storm.mode() != "run" or Storm.w.who.values().all(func(q): return q.st == "safe"), 60), "and across: %s" % [Storm.w.get("who", {}).keys().filter(func(id): return Storm.w.who[id].st != "safe")])
	t.check(await _until(func(): return Storm.mode() == "light", 4), "and then it only rains")
	t.check(Storm.end() == "late" and Storm._d().roofs.size() == 5 and Storm._d().dead.is_empty(), "five houses, nobody dead")
	t.check(Storm._d().hurt.is_empty(), "nobody hurt %s" % [Storm._d().hurt])


func _runlie() -> void:
	await _in("unwarned")
	Nest._d().told = "lie"
	await _run_through([7])
	t.check(Storm.w.who.hesper.st == "in" and Storm.w.said.has("stays"), "she stays")
	await _run_through([7])
	t.check(Storm.w.who.hesper.st == "out" and Nest.told(), "until you tell her")
	await _in("unwarned")
	Nest._d().told = "lie"
	Storm.w.t = StormData.LAST - .05
	await t.step(5)
	t.check(Storm.dead("hesper"), "or nobody does")
	Storm.w.t = StormData.SNAPS[5] - .1
	await t.step(20)
	t.check(Storm.snapped(5) and Kite.laid(5) < 0, "a bridge gone")
	Run.P.position = Vector2(50, 60) * T
	await t.step(10)
	await t.shot("storm_run.png")
	Storm.w.t = StormData.FALLS_AT[6] - .1
	await t.step(10)
	t.check(Storm._d().hurt == ["tove"], "Tove, hurt %s" % [Storm._d().hurt])
	await t.step(60)
	await t.shot("storm_run2.png")


func _light() -> void:
	for how in ["ready", "late"]:
		await _in(how)
		Purse._d().paid.erase("storm")
		await t.step(420)
		await t.shot("storm_light_" + how + ".png")
		t.check(await _until(func(): return Storm.state() == "done", 14), how + ": done")
		await t.step(30)
		t.check(Storm.mode() == "out" and Run.people.wren.at.distance_to(Storm.home("wren")) < 30, "they stay out in it")
		t.check(Purse._d().paid.has("storm") == (how == "ready"), "paid, or not")
		t.main.dialog.open("dagny")
		await t.step(4)
		await t.shot("storm_dagny_" + how + ".png")
		t.main.dialog.close()
		t.main.world.enter_zone("crag", Vector2(57.6, 75.6) * T)
		await t.step(5)
		t.check(Storm.mode() == "" and Basins.open(), "and later it is another day, and the bowls are full")


func _words() -> void:
	for how in ["ready", "late"]:
		for id in StormData.SEATS: t.check(StormWords.AFTER[how].has(id), "%s has something to say (%s)" % [id, how])
	for id in ["storm", "storm_yes", "storm_hand", "storm_ready", "storm_late", "storm_dead"]: t.check(PeopleData.LOG.has(id), id)
	await _in("table")
	for what in ["prep:net:0", "prep:tie:0:0", "prep:heap", "prep:capes"]: t.check(Prep.prompt(what) != "", what)


func _looks() -> void:
	await _in("storm")
	Storm.w.next = .1
	await _until(func(): return not Storm.w.blow.is_empty() and Storm.w.blow.t > 2.2, 6)
	await t.shot("storm_warn.png")
	await _until(func(): return Storm.w.blow.is_empty() or Storm.w.blow.t > StormData.WARN + .8, 6)
	await t.shot("storm_blow.png")


func _looks2() -> void:
	await _in("storm")
	Storm.w.next = .1
	Storm.w.torn = [0]
	Run.P.position = Vector2(62, 77) * T
	await _until(func(): return not Storm.w.blow.is_empty() and Storm.w.blow.t > StormData.WARN + .7, 9)
	await t.shot("storm_blow2.png")
	for i in 7: if not Storm._d().roofs.has(i): Storm._d().roofs.append(i)
	Run.P.position = Vector2(57.6, 71.5) * T
	await t.step(20)
	await t.shot("storm_torn.png")


func _looks3() -> void:
	await _in("ready")
	await t.step(600)
	await t.shot("storm_rain1.png")
	await _in("late")
	Run.P.position = Vector2(60, 76) * T
	await t.step(400)
	await t.shot("storm_rain2.png")


func _looks4() -> void:
	await _in("nets")
	for i in 5: Storm._d().nets[i] = 2
	Prep.lay(t.main.world, Run.zone)
	for q in [["storm_n0", Vector2(58, 59)], ["storm_n1", Vector2(31, 60)], ["storm_n2", Vector2(82, 64)], ["storm_n4", Vector2(71, 59)]]:
		Run.P.position = q[1] * T
		await t.step(30)
		await t.shot(q[0] + ".png")


func _panel() -> void: await _all(["dagny", "table", "wenna", "field", "basins", "nets", "ties", "cave"])
func _panel2() -> void: await _all(["flies", "storm", "missing", "unready", "unwarned", "ready", "late"])
func _all(whats: Array) -> void:
	TranslationServer.set_locale("es")
	for what in whats:
		await _in(what)
		await t.step(20)
		t.check(Run.mode == "play" and Run.P.hp > 0 and not Heights.in_void(Run.zone, Run.P.position), "%s: %s" % [what, Commission.now("storm")])
		t.check(Commission.now("storm") != "", "it says what to do")


## Left in the middle of the night, and loaded again from the file.
func _again() -> void:
	await _in("storm")
	var kept: Dictionary = JSON.parse_string(JSON.stringify(Save.d.storm))
	Save.d.storm = kept
	t.main.world.enter_zone("crag", Vector2(57, 153) * T)
	await t.step(4)
	t.check(Storm.mode() == "night" and Run.P.position.distance_to(Storm.sq(StormData.YOU)) < 60, "it is still that night, from its beginning (%s)" % [Run.P.position / T])
	t.check(Storm.stands(0) and Prep.tied(3), "with the nets and the ropes as they were")
	Storm.w.t = 40
	Storm._takes(2)
	t.check(Storm.roofs() == [2], "and roofs counted as before")

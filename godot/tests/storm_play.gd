extends "res://tests/nest_play.gd"
## "The storm" played whole (v0.146) with the keys, once per ending: the table, the nets, the ropes, the cave, her flight and the night with
## La Calma ready; or nothing at all, and running from door to door. node tools/godot/test.mjs storm_play [ready late] [es]

const BOTH := ["ready", "night", "late"]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	for how in BOTH: if args.has(how) or not BOTH.any(func(h): return args.has(h)): await call("_whole_" + how)


## Where the people of La Calma would walk, with the keys.
func _isle(at: Vector2, what := "", near := 14.0, say := true) -> void:
	for q: Vector2 in Isles.way(Run.zone, Run.P.position, at):
		var was := Run.P.position
		var side := 0
		for i in 60 * 14:
			var d := q - Run.P.position
			if i % 20 == 19:      # (round whoever is in the way)
				if Run.P.position.distance_to(was) < 6: side = 40
				was = Run.P.position
			if side > 0:
				side -= 1
				d = d.rotated(1.5 if i % 160 < 80 else -1.5)
			if (q - Run.P.position).length() < near or what != "" and Run.talk_to == what: break
			t.main.world.test_input = {"slots": [false, false, false, false], "move": d.normalized(), "run": d.length() > 90}
			await t.step(1)
			if i == 60 * 14 - 1: print("   stuck at ", Run.P.position / 48, " going to ", q / 48)
		if what == "": continue
		if Run.talk_to == what: break
	_still()
	await t.step(2)
	if what != "" and say: t.check(Run.talk_to == what, "%s (%s, at %s)" % [what, Run.talk_to, Run.P.position / 48.0])


## The button, held until something happens or for that long.
func _holds(f: Callable, secs: float) -> void:
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO, "hold": true}
	await t.tap("interact")
	for i in int(secs * 60):
		if f.call(): break
		await t.step(1)
	_still()
	await t.step(2)


func _whole_ready() -> void:
	print("   -- ready")
	await t.from_save("mid", "crag", Vector2(57, 153) * 48.0)
	Storm.rehearse(t.main.world, "table")
	await t.step(5)
	_alone()
	var began := Run.time
	await _isle(Storm.sq([61.9, 77.5]), "storm:table")
	await t.tap("interact")
	await _answer([StormWords.Q_SOIL, StormWords.Q_WAIT, StormWords.Q_IVO, StormWords.Q_WAIT, StormWords.Q_WAIT, StormWords.BYE])
	t.check(Storm.state() == "work", "they get up and work")
	for i in 5:
		var post := Storm.sq(StormData.NETS[i].a)
		var at := _foot(post)
		await _isle(at, "prep:net:%d" % i, 10.0)
		await _until(func(): return Mates.near(Storm.sq(StormData.NETS[i].b), 110).size() > 0, 900)
		for k in 4:
			if Storm._d().nets[i] > 0: break
			await _until(func(): return Peaks.gust(post)[0] == "blow", 900)
			await _until(func(): return Peaks.gust(post)[0] == "", 200)
			if Run.talk_to != "prep:net:%d" % i: await _isle(at, "prep:net:%d" % i, 6.0, false)      # (it has pushed you off it)
			await _holds(func(): return Storm._d().nets[i] > 0, 9)
			print("   try ", k, " ", Prep.w.nets[i].k)
		t.check(Storm._d().nets[i] > 0, "net %d up (%s, gust %s, fight %s, helped %s, %s)" % [i, Prep.w.nets[i], Peaks.gust(post), Run.fight, Mates.near(Storm.sq(StormData.NETS[i].b), 110).size(), Run.talk_to])
		if Storm._d().nets[i] == 0: return
		_alone()
	t.check(await _until(func(): return Prep.nets() == 5, 1800), "five nets that hold (%s)" % [Storm._d().nets])
	print("   the nets: ", int(Run.time - began), " s")
	for i in 7: for j in 2:
		if Storm._d().ties[i * 2 + j] == 3: continue
		var what := "prep:tie:%d:%d" % [i, j]
		await _isle(_foot(Storm.sq(StormData.TIES[i].at[j]), 34, what), what, 10.0)
		await _holds(func(): return Prep.w.do.get("k", 0.0) > .7, 4)
		_alone()
	t.check(await _until(func(): return Prep.ties() == 7, 1800), "seven tied (%s)" % [Storm._d().ties])
	print("   and the ropes: ", int(Run.time - began), " s")
	await _isle(_foot(Storm.sq(StormData.HEAP), 62), "prep:heap", 10.0)
	await _holds(func(): return Storm._d().cave > 0, StormData.DIGS + 2)
	await t.tap("interact")
	await t.step(10)
	t.check(Run.zone.id == "shelter", "down in it")
	for e in Run.E.duplicate(): e.hp = 0      # (that fight is any fight)
	await t.step(240)
	t.check(Storm._d().cave == 2 and Prep.ready(), "all ready")
	print("   all of it: ", int(Run.time - began), " s")


## The Spire's current comes out while you are down there, and you come up again.
func _whole_night() -> void:
	print("   -- night")
	await t.from_save("mid", "crag", Vector2(57, 153) * 48.0)
	Storm.rehearse(t.main.world, "cave")
	Storm._d().merge({"ties": range(14).map(func(_i): return 3), "cave": 2, "heap": 1.0, "all": true}, true)
	t.main.world.enter_zone("shelter", Storm.sq(StormData.CAVE_IN))
	await t.step(5)
	# the Spire's current comes out while you are away, and you come back
	Save.d.seals.append("gales")
	Run.P.position = Vector2(25, 28.4) * 48
	t.main.world.test_input = {"move": Vector2.DOWN, "slots": [false, false, false, false]}
	await _until(func(): return Run.zone.id == "crag", 300)
	_still()
	t.check(Run.zone.id == "crag", "out of the cave")
	t.check(await _until(func(): return Storm.mode() == "flies", 200), "she flies")
	t.check(await _until(func(): return Storm.mode() == "night", 900), "and it comes")
	# all night on your feet, mending whichever rope has come loose
	for i in 60 * 220:
		if Storm.mode() != "night": break
		Run.P.hp = Run.P.max
		_alone()
		var l: int = Storm.w.loose.find(true)
		if l >= 0 and Storm.stands(l) and Storm.w.blow.is_empty():
			var a := _foot(Storm.sq(StormData.NETS[l].a))
			var b := _foot(Storm.sq(StormData.NETS[l].b))
			await _isle(a if Run.P.position.distance_to(a) < Run.P.position.distance_to(b) else b, "", 14.0)
			if Run.talk_to == "storm:fix:%d" % l: await _holds(func(): return not Storm.w.loose[l], 3)
		else: await t.step(5)
	t.check(Storm.mode() == "light" and Storm.end() == "ready", "till it's over (%s, torn %s, roofs %s)" % [Storm.mode(), Storm.w.get("torn", []), Storm.roofs()])
	t.check(Storm.roofs().size() <= 1, "with nearly all its roofs")
	t.check(await _until(func(): return Storm.state() == "done", 1200), "and it rains")
	await t.step(40)
	t.check(Save.d.quests.storm.state == "done" and Purse._d().paid.has("storm"), "paid")
	t.check(Kite.done() and Run.zone.id == "crag" and Storm.holds() == "", "and nothing holds you")


## Somewhere to stand by a post or a peg, with ground under it.
func _foot(p: Vector2, by := 44.0, what := "") -> Vector2:
	var best := p
	var far := INF
	for k in 16:
		var q := p + Vector2.from_angle(k * TAU / 16) * by
		if Run.zone.bad_step(q, 14) or Heights.in_void(Run.zone, q) or Heights.bridge_at(Run.zone, q) >= 0: continue
		if what != "" and Prep.near(q) != what: continue
		var way := Isles.way(Run.zone, Run.P.position, q)
		if way.is_empty(): continue
		var d := Run.P.position.distance_to(way[0])
		for i in way.size() - 1: d += way[i].distance_to(way[i + 1])
		if d < far:
			far = d
			best = q
	return best


func _whole_late() -> void:
	print("   -- late")
	await t.from_save("mid", "crag", Vector2(57, 153) * 48.0)
	Storm.rehearse(t.main.world, "table")
	Save.d.seals.append("gales")
	Run.P.position = Storm.sq([61.9, 78])
	t.check(await _until(func(): return Storm.mode() == "flies", 200), "she flies, and nobody knows")
	t.check(await _until(func(): return Storm.mode() == "run", 900), "and you run")
	for h in [7, 6, 5, 3, 4, 2, 0]:
		_alone()
		if Storm._inside(h).is_empty(): continue
		Run.P.hp = Run.P.max
		var at := Storm.sq(StormData.DOORS[h])
		if Isles.way(Run.zone, Run.P.position, at).is_empty(): continue
		await _isle(at, "", 30.0)
		if Run.talk_to == "storm:knock:%d" % h: await t.tap("interact")
	print("   ", int(Storm.w.t), " s: still in ", Storm.w.who.keys().filter(func(id): return Storm.w.who[id].st == "in"), ", hurt ", Storm._d().hurt)
	await _isle(Storm.sq([60.7, 88.6]))
	t.check(await _until(func(): return Storm.mode() != "run", 60 * 120), "all of them south")
	t.check(Storm.end() == "late" and Storm._d().dead.is_empty(), "late")
	t.check(await _until(func(): return Storm.state() == "done", 1200), "and it rains there too")
	t.check(not Purse._d().paid.has("storm"), "nobody pays for that")

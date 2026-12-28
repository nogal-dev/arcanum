extends RefCounted
## The floors above the capital's houses (v0.114, docs/pisos.md): each is walked up to and down from, however its house is turned;
## a door upstairs level with a street; from one terrace onto the next.

var t
const T := 48.0
const PARTS := ["cross", "stairs_gate", "stairs_works", "jump", "inn", "looks", "shut", "after", "papers", "left", "panel", "cracked", "one", "three", "four"]
const HUNG := {"state": "done", "el": "plant"}
var zone_id := "capgate"


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func at(id: String, q: Vector2) -> Vector2: return Settle.spot(zone_id, id, q.x, q.y)


func _in(zone: String, id: String, q: Vector2, s := 0, extra := {}) -> void:
	zone_id = zone
	await t.from_save("mid", zone, at(id, q), extra)
	Storeys.put(Run.P, s)
	Run.banner.t = 0
	await t.step(20)


func _go(id: String, q: Vector2, most := 240) -> void:
	var to := at(id, q)
	for i in most:
		var d := to - Run.P.position
		if d.length() < 5: break
		t.main.world.test_input = {"move": d.normalized() * minf(1.0, d.length() / 12), "run": false}
		await t.step(1)
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(1)


func _near(id: String, q: Vector2, near := .4) -> bool: return Run.P.position.distance_to(at(id, q)) < near * T
func _open(id: String) -> void:
	for d in Settle.doors: if d.home == id: d.turn(true)
	await t.step(16)


## The house against the hill: in by the low street, up, and out on the high one, one floor up and level with it.
func _cross() -> void:
	await _in("capgate", "cross", Vector2(-1, 1.5))
	var h := Storeys.house("cross")
	t.check(int(h.base) == Heights.level(Run.zone, Run.P.position) and Heights.level(Run.zone, at("cross", Vector2(8, 1.5))) == int(h.base) + 1, "the street behind is one level higher")
	await _open("cross")
	await _go("cross", Vector2(.8, 1.5))
	await _go("cross", Vector2(.55, 4.6))
	t.check(Storeys.yours() == h and Run.P.storey == 0, "in by the low street")
	await t.shot("homes-cross0.png")
	await _go("cross", Vector2(.6, 5.5))
	await _go("cross", Vector2(2.8, 5.5))
	t.check(not Run.P.stair.is_empty(), "on its stair")
	await _go("cross", Vector2(5.6, 5.5))
	t.check(Run.P.storey == 1 and _near("cross", Vector2(5.6, 5.5)), "upstairs")
	await t.step(30)
	await t.shot("homes-cross1.png")
	await _go("cross", Vector2(6.2, 1.5))
	await _go("cross", Vector2(7.6, 1.5))
	await _go("cross", Vector2(8.4, 1.5))
	t.check(Run.P.storey == 0 and _near("cross", Vector2(8.4, 1.5)) and Run.P.hp == Run.P.max, "out on the high street, and no fall")
	await t.step(30)
	await t.shot("homes-cross2.png")
	await _go("cross", Vector2(6, 1.5))
	t.check(Run.P.storey == 1 and _near("cross", Vector2(6, 1.5)), "and back in")
	await _go("cross", Vector2(5.6, 4))
	await _go("cross", Vector2(5.6, 5.5))
	await _go("cross", Vector2(.6, 5.5))
	t.check(Run.P.storey == 0 and _near("cross", Vector2(.6, 5.5)), "and down again")
	# shut, that door stops you from both sides
	for d in Settle.doors: if d.sill: d.turn(false)
	Run.P.position = at("cross", Vector2(8.4, 1.5))
	await t.step(20)
	await _go("cross", Vector2(6, 1.5), 60)
	t.check(not _near("cross", Vector2(6, 1.5), .9) and Settle.near_door(Run.P.position) >= 0, "shut, it stops you, and there you can open it")


## Up and down every stair: from a place on the ground to its foot, up to its head, a picture, and back.
const WALKS := {
	"capgate": {"inn": [[11.5, 10.5], [11.5, 5.3], [9, 5]], "cloth": [[2.5, 5.6], [2.5, .5], [3.6, 1]], "home": [[4.5, 7.5], [.5, 7.5], [.6, 6.4]], "books": [[.5, 5.5], [4.5, 5.5], [4.4, 4.6]],
		"baker": [[4.5, 1.5], [4.5, 5.5], [3, 5.4]], "herbs": [[4.5, 4.4], [4.5, .5], [3.4, 1]], "bell": [[.5, 5.5], [.5, .5], [2.6, 1.6]]},
	"workshops": {"cutler": [[5.5, 6.5], [1.4, 6.5], [1.4, 5.6]], "weaver": [[1.5, 4.5], [5.5, 4.5], [5.4, 3.5]], "joiner": [[.5, 5.5], [.5, 1.5], [3.5, 1.3]]}}


func _stairs_gate() -> void: await _climb("capgate")
func _stairs_works() -> void: await _climb("workshops")


func _climb(zone: String) -> void:
	var first := true
	for id in WALKS[zone]:
		var q: Array = WALKS[zone][id].map(func(p): return Vector2(p[0], p[1]))
		if first: await _in(zone, id, q[0])
		first = false
		Storeys.put(Run.P, 0)
		Run.P.position = at(id, q[0])
		await t.step(12)
		t.check(Run.P.storey == 0 and _near(id, q[0]), id + ": there is room at the foot")
		await _go(id, q[1])
		t.check(Run.P.storey == 1 and _near(id, q[1]), id + ": up")
		await _go(id, q[2])
		await t.step(20)
		t.check(Run.P.storey == 1 and _near(id, q[2]) and Storeys.seen(1, Run.P.position), id + ": on its floor")
		await t.shot("homes-%s1.png" % id)
		if id == "bell":
			for p in [[3.4, .5], [4.5, .5], [4.5, 5.5], [2.2, 4.4]]: await _go(id, Vector2(p[0], p[1]))
			t.check(Run.P.storey == 2 and _near(id, Vector2(2.2, 4.4)), "bell: and up to the bells")
			await t.step(20)
			await t.shot("homes-bell2.png")
			await _go(id, Vector2(-1, 4.5), 50)
			t.check(Run.P.storey == 2, "bell: its parapet holds you")
			for p in [[4.5, 5.5], [4.5, .5], [2.6, 1.6]]: await _go(id, Vector2(p[0], p[1]))
			t.check(Run.P.storey == 1, "bell: down one")
		await _go(id, q[1])
		await _go(id, q[0])
		t.check(Run.P.storey == 0 and _near(id, q[0]), id + ": and down")


## From Ines's terrace onto Wick's, and off a terrace into the street.
func _jump() -> void:
	await _in("capgate", "cloth", Vector2(1.4, 3), 1)
	await t.step(20)
	await t.shot("homes-terrace.png")
	var b := Storeys.house_at(Run.P.position, 1)
	t.check(b.get("id", "") == "cloth" and not Storeys.inside(b), "on her terrace")

	for i in 200:
		t.main.world.test_input = {"move": (at("cloth", Vector2(1.4, 9)) - at("cloth", Vector2(1.4, 3))).normalized()}
		await t.step(1)
		if Storeys.house_at(Run.P.position, 1).get("id", "") == "home": break
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(30)
	t.check(Run.P.storey == 1 and Storeys.house_at(Run.P.position, 1).get("id", "") == "home" and Run.P.hp == Run.P.max, "onto the lamplighter's, over the gap")
	await t.shot("homes-jump.png")


func _press(want: String) -> void:
	t.check(Run.talk_to == want, "%s is at hand (%s)" % [want, Run.talk_to])
	if Run.talk_to != want: return
	await t.tap("interact")
	await t.step(3)


func _until(ok: Callable, most := 900) -> int:
	for i in most:
		if ok.call(): return i
		await t.step(1)
	return -1


func _done(ids: Array) -> Dictionary:
	var out := {}
	for id in ids: out[id] = {"state": "done", "n": 1}
	return out


## Your room at the inn: shut before the lamps, yours after; what has arrived for you, and the bed.
func _inn() -> void:
	await _in("capgate", "inn", Vector2(5.3, 5.2), 1)
	var mine := func(): return Settle.doors.filter(func(d): return d.home == "inn" and d.storey == 1 and d.say == HomeData.KEPT)
	var hers := func(): return Settle.doors.filter(func(d): return d.home == "inn" and d.storey == 1 and d.say == HomeData.HERS)
	t.check(mine.call().size() == 1 and mine.call()[0].locked and hers.call().size() == 1 and hers.call()[0].locked, "before the lamps, the room over the fireplace is kept for somebody")
	await t.from_save("late", "capgate", at("inn", Vector2(5.3, 5.2)), {"quests": _done(["lamps", "bell", "glass", "ram", "wire", "kilns"]), "lamps": {"state": "done", "nit": "free"}})
	Storeys.put(Run.P, 1)
	Run.banner.t = 0
	await t.step(20)
	t.check(not mine.call()[0].locked and hers.call()[0].locked, "after them it's yours, and hers is still hers")
	var d := Homes.talk("innkeep", Quests._npc("innkeep"), func(): pass)
	t.check(d.get("text", "") == TranslationServer.translate(HomeData.ROOM), "Berta says so")
	t.check(Homes.talk("innkeep", Quests._npc("innkeep"), func(): pass).is_empty(), "once")
	t.check(Homes.keeps().size() == 6, "six things on the mantelpiece")
	Run.P.position = at("inn", Vector2(7.1, 8))
	await t.step(25)
	await t.shot("homes-room.png")
	for k in HomeData.KEEPS:
		Run.P.position = at("inn", Vector2(7.05, k[2][1]))
		await t.step(4)
		await _press("home:keep:" + k[1])
		t.check(Homes.live._say.get("text", "") == TranslationServer.translate(k[3]), "%s: %s" % [k[1], k[3]])
	await t.step(10)
	await t.shot("homes-keep.png")
	Save.d.rested = 0.0
	Run.P.hp = 20.0
	Run.P.position = at("inn", Vector2(7.7, 9.6))
	await t.step(4)
	await t.shot("homes-bed.png")
	await _press("home:bed")
	WaitView.me._go(1000.0)
	await t.step(2)
	t.check(Save.d.rested >= LampData.BED_REST and Run.P.hp == Run.P.max, "a night in your own bed")
	await t.step(140)
	await _press("home:bed")
	WaitView.me._go(1000.0)
	await t.step(2)
	t.check(Homes.live._say.get("text", "") == TranslationServer.translate(HomeData.AWAKE), "and not two in a row")
	# the terrace, and the two who talk there
	Run.P.position = at("inn", Vector2(1.6, 1.6))
	await t.step(20)
	var pair: Dictionary = Run.zone.get_node("Gossip")._pairs.filter(func(q): return q.storey == 1)[0]
	t.check(pair.who.all(func(s): return s.visible), "two people at the terrace's table")
	for q in Run.zone.get_node("Gossip")._pairs: q.rest = 0.0
	t.check(await _until(func(): return not Run.zone.get_node("Gossip")._talk.is_empty(), 500) >= 0, "and they talk as you listen")
	await t.step(60)
	await t.shot("homes-inn-terrace.png")
	Storeys.put(Run.P, 0)
	Run.P.position = Settle.home_of("inn").step()
	await t.step(20)
	await t.shot("homes-inn-street.png")


## Everything there is to look at can be reached and says something.
func _looks() -> void:
	for l in HomeData.LOOKS:
		var zone := "workshops" if l.house in ["cutler", "weaver", "joiner"] else "capgate"
		var extra := {"hush": {"state": "done", "end": "truth"}} if l.id == "sheets" else {}
		if zone_id != zone or l == HomeData.LOOKS[0] or l.id in ["sheets", "chairs"]: await _in(zone, l.house, Vector2(l.at[0], l.at[1]), l.lv, extra)
		Storeys.put(Run.P, l.lv)
		Run.P.position = at(l.house, Vector2(l.at[0], l.at[1]))
		await t.step(6)
		await _press("home:look:" + l.id)
		t.check(Homes.live._say.get("text", "") != "" and _d().looked.has(l.id), "%s: %s" % [l.id, Homes.live._say.get("text", "")])
		await t.step(8)
		await t.shot("homes-look-%s.png" % l.id)
	await _in("capgate", "herbs", Vector2(3.4, 4.5), 1, {"homes": {"looked": ["jars"], "said": [], "met": [], "chain": -1e9, "rung": {}, "four": {}}})
	t.check(Homes.talk("herbalist", Quests._npc("herbalist"), func(): pass).get("text", "") == TranslationServer.translate(HomeData.JARS), "Sefa knows you saw her jars")


func _d() -> Dictionary: return Homes._d()


## A stair that is shut to you, and what they say the first time you go up one that isn't.
func _shut() -> void:
	await _in("capgate", "baker", Vector2(4.5, 1.8))
	await _go("baker", Vector2(4.5, 5.5))
	t.check(Run.P.storey == 1 and _d().met.has("baker"), "the first time up, she says something")
	await t.shot("homes-welcome.png")
	await t.from_save("rep-guards", "capgate", at("baker", Vector2(4.5, 1.8)), {})
	for i in 3: Karma.word("capgate", "bad", 60)
	await t.step(20)
	t.check(Homes._against(), "the quarter is against you (%s)" % [Karma.stage("capgate")])
	await _go("baker", Vector2(4.5, 5.5), 120)
	t.check(Run.P.storey == 0, "and they won't have you upstairs")
	await t.shot("homes-refused.png")


## What came of things shows upstairs.
func _after() -> void:
	for q in [["home", "capgate", {"lamps": {"state": "done", "nit": "free"}}, "", [2.5, 5]], ["home", "capgate", {"lamps": {"state": "done", "nit": "accused"}}, "empty", [2.5, 5]],
		["cutler", "workshops", {"hush": {"state": "done", "end": "truth"}}, "sheets", [2.6, 5]], ["weaver", "workshops", {"hush": {"state": "done", "end": "truth"}}, "away", [3.4, 2.4]],
		["weaver", "workshops", {"hush": {"state": "done", "end": "fix"}}, "", [3.4, 2.4]]]:
		await _in(q[1], q[0], Vector2(q[4][0], q[4][1]), 1, q[2])
		await t.step(10)
		var f: Dictionary = Storeys.house(q[0]).floors.filter(func(x): return x.has("alts"))[0]
		t.check(f.get("look", "") == q[3], "%s: %s" % [q[0], q[3] if q[3] != "" else "as always"])
		await t.shot("homes-after-%s-%s.png" % [q[0], q[3] if q[3] != "" else "usual"])


## Lorne's two papers, upstairs, and only from upstairs.
func _papers() -> void:
	await _in("capgate", "books", Vector2(3.2, 3.6), 0)
	for q in RumourData.PAPERS.filter(func(p): return p.has("house")):
		Storeys.put(Run.P, 0)
		Run.P.position = at(q.house, Vector2(q.at[0], q.at[1]))
		await t.step(6)
		t.check(not Run.talk_to.begins_with("paper:"), "%s is not to be read from below" % q.id)
		Storeys.put(Run.P, 1)
		var got := false
		for a in 8:
			Run.P.position = at(q.house, Vector2(q.at[0], q.at[1])) + Vector2.from_angle(a * PI / 4) * 32
			await t.step(6)
			if Run.talk_to == "paper:" + q.id:
				got = true
				break
		t.check(got, "%s is upstairs" % q.id)
		await t.shot("homes-paper-%s.png" % q.id)
		await t.tap("interact")
		await t.step(30)
		await t.shot("homes-read-%s.png" % q.id)
		t.main.paper.close()
		await t.step(10)
	t.check(Rumours.known("four"), "and a rumour is noted")


## What you leave upstairs stays upstairs: a rock, a cloud of yours.
func _left() -> void:
	await _in("capgate", "cloth", Vector2(1, 2.4), 1)
	var n := Grip.rocks.size()
	t.conjure("earth", "create", "rock")
	await t.step(200)
	t.check(Grip.rocks.size() == n + 1, "a rock, made on a terrace")
	var k: Dictionary = Grip.rocks[-1]
	t.check(int(k.storey) == 1 and k.body.collision_layer == Storeys.walk(1), "is solid there and not below")
	await t.shot("homes-left.png")
	Run.P.position = k.p + Vector2(0, -36).rotated(Settle.lean("capgate", "cloth"))
	await t.step(6)
	t.check(Run.talk_to == "grip", "you can take hold of it (%s)" % Run.talk_to)
	Storeys.put(Run.P, 0)
	await t.step(6)
	t.check(Run.talk_to != "grip", "and not from below")
	# a trap laid upstairs, and somebody under it
	Storeys.put(Run.P, 1)
	var e := Enemy.make("pebble", at("cloth", Vector2(4.6, 4.6)), 1)
	t.main.world.add_creature(e)
	Storeys.put(e, 0)
	Run.ZN.append({"kind": "", "x": e.position.x, "y": e.position.y, "r": 60.0, "t": 0.0, "life": 3.0, "cd": 9.0, "el": "sand", "dmg": 0.0, "mods": {}, "got": []})
	Storeys.tag()
	t.check(int(Run.ZN[-1].storey) == 1, "a cloud of yours is on your floor")
	Storeys.acting = 1
	t.check(Run.enemies_near(e.position.x, e.position.y, 40).is_empty(), "and doesn't touch who is under it")
	Storeys.acting = 0
	t.check(Run.enemies_near(e.position.x, e.position.y, 40).size() == 1, "as one below would")
	Storeys.acting = -1


## The F1 panel takes you to them.
func _panel() -> void:
	await _in("capgate", "inn", Vector2(1, -2))
	for q in [["room", "inn", 1], ["old", "bell", 2], ["new", "bell", 2]]:
		t.main.debug._upstairs(q[0])
		await t.step(20)
		t.check(Run.P.storey == q[2] and Storeys.house_at(Run.P.position, q[2]).get("id", "") == q[1] and Homes.hung() == (q[0] == "new"), "F1: %s" % q[0])


# ---------------------------------------------------------------- the bell

func _tower(extra := {}) -> void:
	await _in("capgate", "bell", Vector2(2.2, 4.6), 2, extra)
	await t.step(10)


func _pull(n: int) -> void:
	var o := Homes.rope(func(): pass)
	o.options[n - 1].fn.call()
	await t.step(1)
	t.check(not Homes.ring.is_empty() and Homes.ring.n == n, "%d" % n)


## The old bell, cracked: a bad sound, and nothing comes of it.
func _cracked() -> void:
	await _tower()
	await t.shot("homes-bell-old.png")
	await _press("home:bell")
	t.check(t.main.dialog.visible, "the rope asks")
	await t.shot("homes-rope-old.png")
	t.main.dialog._opts.get_children()[0].pressed.emit()
	t.check(await _until(func(): return _d().rung.get("n", 0) == -1, 400) >= 0, "it rings badly")
	t.check(Homes.talked() == 0 and Save.d.get("word", []).is_empty(), "and nobody minds")
	t.check(Homes.talk("bell_ringer", Quests._npc("bell_ringer"), func(): pass).get("text", "") == TranslationServer.translate(HomeData.CRACKED), "Aum tells how it cracked")


func _one() -> void:
	await _tower({"bell": HUNG})
	await t.shot("homes-bell-new.png")
	t.check(Homes.rope(func(): pass).options.size() == 5, "once, twice, three, four, or leave it")
	await _pull(2)
	await t.step(60)
	await t.shot("homes-ring.png")
	t.check(await _until(func(): return Homes.ring.is_empty(), 600) >= 0 and Homes.talked() == 2, "two strokes, and they talk about it")
	var said := 0
	for i in 40: if not Homes.barks().is_empty(): said += 1
	t.check(said > 10 and said < 40, "some do, some don't (%d of 40)" % said)
	Save.d.played += HomeData.TALKED[2] + 1
	t.check(Homes.talked() == 0, "and then they forget")


## Three for fire: they come running, and there is no fire.
func _three() -> void:
	await _tower({"bell": HUNG})
	await _pull(3)
	t.check(await _until(func(): return not Homes.live._runners.is_empty(), 600) >= 0, "they come with buckets (%d)" % Homes.live._runners.size())
	t.check(Homes.live._runners.size() >= 6, "from several streets")
	for z in HomeData.ZONES: t.check(Save.d.word.any(func(w): return w.z == z and w.k == "bad"), "it is said of you in %s" % z)
	await t.step(330)
	await t.shot("homes-buckets.png")
	Storeys.put(Run.P, 1)
	Run.P.position = at("bell", Vector2(2.6, 1.6))
	await t.step(10)
	await _go("bell", Vector2(.5, .5))
	await _go("bell", Vector2(.5, 5.5))
	t.check(Run.P.storey == 0, "you can still come down")
	await _go("bell", Vector2(.5, .5), 90)
	t.check(Run.P.storey == 0, "but not go up again")
	await t.shot("homes-chain.png")
	t.check(Homes.talk("bell_ringer", Quests._npc("bell_ringer"), func(): pass).get("text", "") == TranslationServer.translate(HomeData.CHAINED), "Aum says why")
	t.check(await _until(func(): return Homes.live._runners.is_empty(), 2400) >= 0, "and they go home")
	Save.d.played += HomeData.CHAIN + 1
	t.check(not Homes.chained(), "in time he takes the chain away")


## Four: everything stops, and the lamps answer.
func _four() -> void:
	await _tower({"bell": HUNG})
	await _pull(4)
	t.check(await _until(func(): return Homes.still(), 600) >= 0, "everybody stops to listen")
	var first := Lamps.burns(0)
	for k in 5:
		await t.step(roundi(60 * 3.0))
		await t.shot("homes-four%d.png" % k)
	t.check(await _until(func(): return Homes.ring.is_empty(), 900) >= 0, "and it ends")
	await t.step(130)
	await t.shot("homes-four-end.png")
	t.check(first != "plant" and range(Run.zone.map.lamps.size()).all(func(i): return Lamps.burns(i) == "plant"), "every lamp burns with your colour")
	t.near(Run.P.get_viewport().get_camera_2d().zoom.x, GameWorld.ZOOM, .01, "the view is back")
	t.check(Homes.rope(func(): pass).options.size() == 4 and Homes.rung_four(), "never again")
	for id in HomeData.FOURTH:
		var n := Quests._npc(id)
		t.check(not n.is_empty() and Homes.talk(id, n, func(): pass).get("text", "") == TranslationServer.translate(HomeData.FOURTH[id]), "%s has something to say" % id)
	t.check(Rumours.holds("four"), "and the rumour is settled")
	await t.from_save("late", "workshops", Vector2(2150, 1950), {"bell": HUNG, "homes": Save.d.homes.duplicate(true), "played": Save.d.played})
	await t.step(20)
	await t.shot("homes-four-works.png")
	t.check(Homes.lamp(0) == "plant", "in the workshops too")
	Save.d.played += HomeData.FOUR + 1
	t.check(Homes.lamp(0) == "", "until it fades")

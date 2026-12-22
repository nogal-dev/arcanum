extends RefCounted
## v0.91: the Drowned Archive's water and its first half. The scriptorium can be crossed by trapping the high tide, by
## riding a raft up, with water and with frost; the stacks, by running between tides and trapping the low one.
## Run one part alone: node tools/godot/test.mjs archive <part>

const PARTS := ["layout", "tide", "rafts", "ride", "deep", "swim", "shelf", "sluice", "stacks", "magic", "frost", "bar", "stairs", "waystone", "page"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
			main.world.test_input = {}


func _sq(x: float, y: float) -> Vector2: return Vector2(x, y) * ArchiveData.T
func _room(id: String) -> Dictionary: return Archive.w.rooms[id]


func _go(n: int, p: Vector2, extra := {}, phase := 0.0) -> void:
	main.world.test_input = {}
	Archive.phase = phase
	await t.from_save("late", "archive%d" % n, p, {"archive": extra.duplicate(true), "lights": {}})
	for e in Run.E: e.hp = 0
	await t.step(2)
	Run.banner.t = 0.0


func _walk(way: Vector2) -> void:
	main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + way * 100}


## Walks through these points, in squares. True if it gets to the last in time.
func _path(pts: Array, frames: int) -> bool:
	for q in pts:
		var to := _sq(q[0], q[1])
		while Run.P.position.distance_to(to) > 14:
			frames -= 1
			if frames <= 0: return false
			_walk((to - Run.P.position).normalized())
			await t.step(1)
	_walk(Vector2.ZERO)
	return true


## Every square you can reach on foot from here with the water as it is now.
func _reach(from: Vector2) -> Dictionary:
	var z: Zone = Run.zone
	var W := int(z.size.x / 24)
	var H := int(z.size.y / 24)
	var seen := {Vector2i(from / 24): true}
	var open := [Vector2i(from / 24)]
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var q: Vector2i = c + d
			if seen.has(q) or q.x < 0 or q.y < 0 or q.x >= W or q.y >= H: continue
			var p := (Vector2(q) + Vector2(.5, .5)) * 24
			if z.bad_step(p, 12) or Archive.deep(z, p) or Heights.step(z, (Vector2(c) + Vector2(.5, .5)) * 24, p) != 0: continue
			seen[q] = true
			open.append(q)
	return seen


func _has(seen: Dictionary, x: float, y: float) -> bool: return seen.has(Vector2i(_sq(x, y) / 24))


func _layout() -> void:
	for n in [1, 2]:
		await t.from_save("late", "archive%d" % n, _sq(18, 58) if n == 1 else _sq(12, 32), {"archive": {}})
		await t.step(2)
		var bad: Array = Run.E.filter(func(e): return e.trouble == "" and Run.zone.bad_step(e.position, e.r))
		t.check(bad.is_empty() and Run.E.size() > 8, "floor %d: %d creatures, all on open floor %s" % [n, Run.E.size(), bad.map(func(e): return e.position / 48)])
		t.check(not Run.zone.bad_step(Run.P.position, Run.P.r), "and so are you")
	await _go(1, _sq(18, 58))
	_room("desk").open = false
	_room("desk").level = 0.0
	var r := _reach(Run.P.position)
	t.check(_has(r, 30, 34.5) and _has(r, 20, 24), "the shelf and the dry pool can be walked to")
	t.check(not _has(r, 24, 12), "the gallery can't, with the water low")
	t.check(not _has(r, 50, 14) and not _has(r, 76, 12), "nor what lies beyond, nor the other half")
	_room("desk").level = 2.0
	r = _reach(Run.P.position)
	t.check(_has(r, 24, 12) and _has(r, 50, 14) and _has(r, 56, 22), "with the water high and still, the rafts are a bridge to the gallery and the stairs")
	t.check(not _has(r, 76, 12), "the other half stays out of reach")
	await _go(2, _sq(12, 32))
	r = _reach(Run.P.position)
	t.check(_has(r, 39, 30) and _has(r, 58, 30) and _has(r, 30, 14) and _has(r, 30, 45), "low tide: the stacks as far as the dyke, and the three high shelves")
	t.check(not _has(r, 104, 32), "past the dyke, the room is full")
	_room("east").level = 0.0
	t.check(_has(_reach(_sq(58, 30)), 104, 32), "emptied, it can be walked to the far stairs")


## The tide goes by itself; an open room follows it, a shut one doesn't, and the bell turns it.
func _tide() -> void:
	await _go(1, _sq(33, 34))
	Archive.phase = 0.0
	t.check(Archive.tide() == 0, "low")
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise / 2
	t.check(absf(Archive.tide() - 1) < .01, "half way up")
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise + 1
	t.check(Archive.tide() == 2, "high")
	await t.step(30)
	t.check(_room("desk").level == 0, "the scriptorium's sluice is shut, and it stays dry")
	t.check(_room("nave").level > .3, "the nave follows the tide (%.2f)" % _room("nave").level)
	Archive.phase = 0.0
	Run.P.position = _sq(36, 35)
	await t.step(2)
	t.check(Run.talk_to == "archive:bell", "by the bell (%s)" % Run.talk_to)
	await t.shot("v091-desk-low.png")
	await t.tap("interact")
	t.check(Archive.phase >= ArchiveData.TIDE.low, "rung, the tide turns at once")
	await t.step(20)
	var was := Archive.phase
	await t.tap("interact")
	t.check(Archive.phase - was < .5, "while it turns, ringing changes nothing")


## Open the sluice, wait for the water, shut it: the rafts come into line, and you walk over.
func _rafts() -> void:
	await _go(1, _sq(30, 33.6))
	await t.step(2)
	t.check(Run.talk_to == "archive:wheel:desk", "by the wheel (%s)" % Run.talk_to)
	await t.tap("interact")
	Archive.phase = ArchiveData.TIDE.low
	await t.step(240)
	t.check(_room("desk").level == 2, "open, the room fills with the tide")
	t.check(not _has(_reach(Run.P.position), 24, 12), "but the pull of the sluice keeps the rafts apart")
	await t.shot("v091-desk-open.png")
	await t.tap("interact")
	await t.step(150)
	t.check(_has(_reach(Run.P.position), 24, 12), "shut, they drift into line")
	Archive.phase = 0.0
	await t.step(60)
	t.check(_room("desk").level == 2, "and the water stays when the tide is gone")
	await t.shot("v091-desk-shut.png")
	t.check(await _path([[24, 33], [24, 12]], 600), "you walk over them to the gallery (%s)" % (Run.P.position / 48))
	t.check(Save.d.archive.rooms.desk.level == 2 and not Save.d.archive.rooms.desk.open, "and it is saved so")
	main.world.enter_zone("archive1", _sq(24, 12))
	await t.step(2)
	t.check(_room("desk").level == 2, "it is still so when you come back")


## Down in the dry pool, onto a raft, and the tide lifts you.
func _ride() -> void:
	await _go(1, _sq(10, 32), {"rooms": {"desk": {"open": true, "level": 0.0}}})
	t.check(await _path([[10, 28.6], [20.6, 21], [20.6, 18.4]], 700), "you walk down the steps and onto a raft lying aground (%s)" % (Run.P.position / 48))
	t.check(Heights.level(Run.zone, Run.P.position) == 0, "on the floor of the pool")
	Archive.phase = ArchiveData.TIDE.low
	var hp := Run.P.hp
	await t.step(240)
	t.check(Heights.level(Run.zone, Run.P.position) == 2 and Run.P.hp >= hp, "the tide lifts it, and you with it")
	t.check(await _path([[20.6, 13]], 200), "and you step off onto the gallery")


## Caught on the floor by the tide.
func _deep() -> void:
	await _go(1, _sq(33, 33), {"rooms": {"desk": {"open": true, "level": 0.0}}})
	Run.P.position = _sq(33, 24)
	Archive.phase = ArchiveData.TIDE.low
	await t.step(50)
	t.check(Run.P.tide_slows() and Run.P.st.water > 0, "at first you wade, soaked and slow (%.2f)" % _room("desk").level)
	var hp := Run.P.hp
	await t.step(110)
	t.check(Run.P.position.y > 30 * 48 and Run.P.hp < hp, "then the water takes you back to where you stood dry, for some health")
	Run.P.position = _sq(33, 31)
	await t.step(60)
	_walk(Vector2.UP)
	await t.step(90)
	t.check(Run.P.position.y > 30 * 48 - 2, "you don't walk into deep water (%s)" % (Run.P.position / 48))
	t.check(_room("desk").level > 1.5, "(it was deep)")
	main.world.test_input = {"move": Vector2.UP, "dash": true, "slots": [false, false, false, false], "aim": Run.P.position + Vector2.UP * 100}
	hp = Run.P.hp
	await t.step(50)
	t.check(Run.P.hp < hp and Run.P.position.y > 30 * 48 - 2, "dashing in, it takes you all the same")


## What lives in the water comes up with it, and is left on the floor when it goes.
func _swim() -> void:
	await _go(2, _sq(39, 30))
	var z: Zone = Run.zone
	var e: Enemy = main.world.add_creature(Enemy.make("droplet", _sq(50, 45), 5, "normal"))
	await t.step(1)
	t.check(Heights.level(z, e.position) == 0 and Archive.pace(z, e) < 1, "stranded at low tide: slow, two levels below")
	t.check(Heights.step(z, _sq(43, 28), _sq(41.5, 28)) != 0, "it can't climb the high shelf")
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	await t.step(170)
	t.check(Heights.level(z, e.position) == 2 and Archive.pace(z, e) > 1, "at high tide it swims at your height, and fast")
	t.check(Heights.step(z, _sq(43, 28), _sq(41.5, 28)) == 0, "and can come out onto the shelf")
	t.check(Archive.depth(z, _sq(39, 30)) == 0, "where you still stand dry")
	await t.shot("v091-shelf-high.png")


## The first stretch: from the landing to the high shelf, and on to the dyke, each within a low tide.
func _shelf() -> void:
	await _go(2, _sq(15, 30))
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise + ArchiveData.TIDE.high + ArchiveData.TIDE.fall * .6
	await t.step(20)
	await t.shot("v091-stacks-low.png")
	t.check(await _path([[20, 30], [39, 30]], 60 * 9), "walking, a low tide takes you to the high shelf")
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise + ArchiveData.TIDE.high + ArchiveData.TIDE.fall * .6
	await t.step(40)
	t.check(await _path([[43, 30], [47, 34], [47, 37], [52, 37], [52, 30], [58, 30]], 60 * 9), "and another to the dyke (%s)" % (Run.P.position / 48))


## Past the dyke the way is too long for one tide.
func _sluice() -> void:
	var way := [[63.5, 30], [69, 32], [69.6, 34.6], [64.6, 35], [64.6, 39], [70, 44.6], [73.6, 45], [74.4, 34], [74.2, 24], [81, 24], [82, 15.6], [85.6, 15.4], [86, 30], [98, 30], [104, 30]]
	await _go(2, _sq(58, 25.6), {"rooms": {"east": {"open": true, "level": 0.0}}})
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise + ArchiveData.TIDE.high + ArchiveData.TIDE.fall
	Archive.phase = 0.0
	Run.P.position = _sq(59, 30)
	var got := await _path(way, 60 * 11)
	t.check(not got and Run.P.position.x < 98 * 48, "with the sluice open, the tide catches you half way (%s)" % (Run.P.position / 48))
	await _go(2, _sq(58, 25.6), {"rooms": {"east": {"open": true, "level": 0.0}}})
	await t.step(2)
	t.check(Run.talk_to == "archive:wheel:east", "by its wheel, on the dyke")
	await t.tap("interact")
	Run.P.position = _sq(59, 30)
	await t.shot("v091-east-shut.png")
	t.check(await _path(way, 60 * 40), "shut at low tide, it waits for you: you reach the far stairs (%s)" % (Run.P.position / 48))
	t.check(_room("east").level == 0, "still dry")


## The two halves are joined by the floor below.
func _stacks() -> void:
	await _go(1, _sq(56, 18))
	t.check(await _path([[56, 21]], 100), "to the head of the stairs")
	_walk(Vector2.DOWN)
	await t.step(60)
	t.check(Run.zone.id == "archive2" and Run.P.position.x < 18 * 48, "the west stairs go down to the stacks")
	await _go(2, _sq(104, 32))
	_walk(Vector2.UP)
	await t.step(120)
	t.check(Run.zone.id == "archive1" and Run.P.position.x > 68 * 48, "and the east ones come up in the other half")
	_walk(Vector2.ZERO)
	await t.step(20)
	await t.shot("v091-east.png")
	t.check(await _path([[78, 17], [86, 16]], 400), "from where the way goes on")
	_walk(Vector2.RIGHT)
	await t.step(60)
	t.check(Run.zone.id == "archive3", "to the floors still to be remade (%s)" % Run.zone.id)


## Water, conjured and absorbed.
func _magic() -> void:
	await _go(1, _sq(24, 31.5))
	Archive.phase = 0.0
	await t.conjure("water", "create", "flood")
	await t.step(260)
	t.check(_room("desk").level == 2, "conjured, water fills the room at once (%.2f)" % _room("desk").level)
	await t.step(60)
	t.check(_has(_reach(Run.P.position), 24, 12), "and the rafts are a bridge")
	Run.P.mana = 60
	await t.conjure("water", "absorb", "absorb")
	await t.step(260)
	t.check(_room("desk").level == 0, "absorbed, the room is dry (%.2f)" % _room("desk").level)
	t.check(Archive.answers("water", "absorb").is_empty(), "and there is no more to take")
	await _go(2, _sq(18.5, 30))
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	Run.P.position = _sq(16, 30)
	await t.step(170)
	await t.conjure("water", "absorb", "absorb")
	await t.step(260)
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	await t.step(30)
	t.check(_room("west").level == 0 and Archive.tide() == 2, "a room open to the tide is held off a while")
	await t.step(int(ArchiveData.HELD_OFF * 60) - 60)
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	await t.step(200)
	t.check(_room("west").level == 2, "and then the tide comes back")


## Frost makes a floor of it.
func _frost() -> void:
	await _go(1, _sq(33, 31.5), {"rooms": {"desk": {"open": false, "level": 2.0}}})
	await t.conjure("frost", "create", "flood")
	await t.step(200)
	t.check(_room("desk").ice > 0 and Run.zone.on_ice(_sq(33, 24)), "the water freezes, and is slippery")
	await t.shot("v091-frost.png")
	_walk(Vector2.UP)
	await t.step(60 * 6)
	t.check(Run.P.position.y < 16 * 48, "you walk over it to the gallery (%s)" % (Run.P.position / 48))
	_room("desk").ice = .05
	await t.step(10)
	t.check(Archive.deep(Run.zone, _sq(33, 24)), "and it thaws")
	await _go(1, _sq(33, 31.5))
	t.check(Archive.answers("frost", "create").is_empty(), "a dry room has nothing to freeze")


func _bar() -> void:
	await _go(1, _sq(50, 34))
	t.check(Archive.near(Run.zone, _sq(50, 31.4)) == "", "from below, the bar is out of reach")
	_walk(Vector2.UP)
	await t.step(100)
	t.check(Run.P.position.y > 30 * 48, "and it holds")
	Run.P.position = _sq(50, 28.4)
	_walk(Vector2.ZERO)
	await t.step(2)
	await t.shot("v091-bar.png")
	await t.tap("interact")
	t.check(await _path([[50, 46], [46, 50], [27, 50]], 1200), "lifted, it is a straight way back to the hall (%s)" % (Run.P.position / 48))


func _stairs() -> void:
	await _go(1, _sq(61, 15))
	await t.step(30)
	await t.shot("v091-nave.png")
	_walk(Vector2.RIGHT)
	await t.step(60)
	t.check(Run.P.position.x < 62 * 48, "the balustrade keeps you from the nave")


func _waystone() -> void:
	await _go(1, _sq(18, 58))
	await t.shot("v091-hall.png")
	t.check(await _path([[18, 50]], 300) and Save.d.archive.way.get("zone") == "archive1", "passing the waystone wakes it")
	main.world.enter_zone("archive2", _sq(12, 32))
	Run.P.hp = -50
	await t.step(2)
	while Run.mode == "dead" and Run.dead_t > -5: await t.step(1)
	t.check(Run.zone.id == "archive1" and Run.P.position.distance_to(_sq(18, 54)) < 40, "falling, you wake by it (%s %s)" % [Run.zone.id, Run.P.position / 48])


func _page() -> void:
	await _go(2, _sq(30.9, 44.4), {"quests": {}})
	Save.d.quests.c_page = {"state": "active", "n": 0}
	main.world.enter_zone("archive2", _sq(29, 44))
	for e in Run.E: e.hp = 0
	await t.step(20)
	t.check(Run.zone.get_node_or_null("Page") != null, "Thessaly's page lies on a high shelf")
	await t.shot("v091-page.png")
	t.check(Heights.level(Run.zone, Vector2(GuildData.PAGE_AT[0], GuildData.PAGE_AT[1])) == 2, "dry even at high tide")

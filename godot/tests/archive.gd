extends RefCounted
## v0.91: the Drowned Archive's water and its first half. The scriptorium can be crossed by trapping the high tide, by
## riding a raft up, with water and with frost; the stacks, by running between tides and trapping the low one.
## v0.93: its second half. The boat goes up the canal by its gates; the shelves are pushed into place and settle; the mirror.
## Run one part alone: node tools/godot/test.mjs archive <part>

const PARTS := ["layout", "tide", "rafts", "ride", "deep", "swim", "shelf", "sluice", "stacks", "magic", "frost", "bar", "stairs", "waystone", "page",
	"canal", "locks", "gates", "wave", "float", "sokoban", "back", "ice", "mirror", "books"]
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
	for e in Run.E: if e.trouble == "": e.hp = 0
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
	t.check(Run.zone.id == "archive3", "to the canal (%s)" % Run.zone.id)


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


# ---------------------------------------------------------------- the second half (v0.93)

func _canal() -> void:
	await t.from_save("late", "archive3", _sq(11, 32), {"archive": {}})
	await t.step(2)
	var bad: Array = Run.E.filter(func(e): return e.trouble == "" and Run.zone.bad_step(e.position, e.r))
	t.check(bad.is_empty() and Run.E.size() > 12, "the canal: %d creatures, all on open floor %s" % [Run.E.size(), bad.map(func(e): return e.position / 48)])
	await _go(3, _sq(11, 32))
	var r := _reach(Run.P.position)
	t.check(_has(r, 60, 31) and _has(r, 50, 20), "the quay and the baths can be walked to")
	t.check(not _has(r, 30, 37) and not _has(r, 71, 32) and not _has(r, 47, 6), "the water, what is past the great gate, and behind the bookcase, not")
	await t.shot("v093-canal.png")
	Run.P.position = _sq(22, 33.9)
	Archive.phase = 0.0
	_room("sea").level = 0.0
	await t.step(3)
	t.check(Run.talk_to == "grip", "by the boat, its rope (%s)" % Run.talk_to)
	await t.tap("interact")
	_walk(Vector2.RIGHT)
	await t.step(40)
	t.check(ArchiveLocks._d().x == ArchiveData.BOAT_AT, "aground at low tide, it doesn't move")
	await t.shot("v093-aground.png")


## Pulls the boat east by its rope to this x, in squares.
func _pull(x: float, frames := 600) -> bool:
	if not Grip.busy():
		Run.P.position = Vector2(ArchiveLocks.boat().x, 33.9 * 48)
		_walk(Vector2.ZERO)
		await t.step(2)
		await t.tap("interact")
	for i in frames:
		if ArchiveLocks._d().x >= x: break
		_walk(Vector2.RIGHT)
		await t.step(1)
	_walk(Vector2.ZERO)
	return ArchiveLocks._d().x >= x


func _turn(i: int) -> void:
	if Grip.busy(): await t.tap("interact")
	Run.P.position = ArchiveLocks.windlass(i) + Vector2(0, -44)
	await t.step(2)
	t.check(Run.talk_to == "archive:gate:%d" % i, "by windlass %d (%s)" % [i + 1, Run.talk_to])
	await t.tap("interact")


## The whole way, as anyone would: level, open, through, shut, and the next.
func _locks() -> void:
	await _go(3, _sq(21, 32))
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	_room("sea").level = 2.0
	await _turn(0)
	t.check(ArchiveLocks._d().pour[0] and not ArchiveLocks._d().open[0], "uneven, it lets the water through")
	await t.step(20)
	await t.shot("v093-pour.png")
	await t.step(100)
	t.check(ArchiveLocks.level_with(0), "until both sides are level (%.2f %.2f)" % [_room("sea").level, _room("lower").level])
	await _turn(0)
	t.check(ArchiveLocks._d().open[0], "and then the gate opens")
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	t.check(await _pull(33.6), "the boat is towed through (%.1f)" % ArchiveLocks._d().x)
	await t.shot("v093-tow.png")
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	t.check(not await _pull(41, 120), "and stops at the next gate (%.1f)" % ArchiveLocks._d().x)
	await _turn(0)
	t.check(not ArchiveLocks._d().open[0], "shut behind it")
	Archive.phase = 0.0
	await t.step(120)
	t.check(_room("lower").level > 1.8, "the tide goes, and the boat's water stays")
	await _turn(1)
	await t.step(150)
	t.check(absf(_room("lower").level - _room("upper").level) < .05 and _room("upper").level > 1, "between two still waters, each gives half (%.2f)" % _room("upper").level)
	await _turn(1)
	t.check(await _pull(45), "through the second")
	await _turn(1)
	await _turn(2)
	await t.step(260)
	t.check(_room("upper").level > 2.9, "the spring lifts it to the top (%.2f)" % _room("upper").level)
	await _turn(2)
	t.check(await _pull(62.7), "through the third (%.1f)" % ArchiveLocks._d().x)
	await _pull(62.9, 20)
	await t.step(50)
	t.check(ArchiveLocks._d().done, "the chain takes its load")
	await t.shot("v093-hoist.png")
	await t.step(150)
	t.check(await _path([[66, 30.6], [71, 32], [76, 31]], 500), "and the great gate is open (%s)" % (Run.P.position / 48))
	main.world.enter_zone("archive3", _sq(66, 31))
	await t.step(2)
	t.check(_has(_reach(Run.P.position), 77, 31), "it stays open")


## A gate with the boat in it won't shut; and left open behind, the water never gets to the top.
func _gates() -> void:
	await _go(3, _sq(30.5, 31), {"locks": {"lv": {"lower": 3.0, "upper": 3.0}, "open": [false, true, false], "pour": [false, false, false], "x": 41.5, "done": false}})
	await _turn(1)
	t.check(ArchiveLocks._d().open[1], "the boat is in the way")
	await _go(3, _sq(30.5, 31), {"locks": {"lv": {"lower": 1.0, "upper": 1.0}, "open": [true, true, false], "pour": [false, false, true], "x": 45.0, "done": false}})
	Archive.phase = ArchiveData.TIDE.low + ArchiveData.TIDE.rise
	await t.step(200)
	t.check(not ArchiveLocks.level_with(2), "with the gates behind it open, the spring runs away to the sea (%.2f)" % _room("upper").level)
	t.check(ArchiveLocks._d().x == 45.0, "and the boat stays where it is")


## With water: fill, and a wave sends it along.
func _wave() -> void:
	await _go(3, _sq(26, 33.9), {"locks": {"lv": {"lower": 0.5, "upper": 3.0}, "open": [false, false, false], "pour": [false, false, false], "x": 33.4, "done": false}})
	Run.P.position = _sq(36, 33.9)
	await t.conjure("water", "create", "flood")
	await t.step(260)
	t.check(_room("lower").level == 3, "conjured, water fills one stretch to its brim (%.2f)" % _room("lower").level)
	ArchiveLocks._d().open[1] = true
	Run.P.position = _sq(30, 33.9)
	var e: Enemy = Archive.w.boat.e
	Combat.hit_enemy(e, 10, "earth", {}, {"form": "wave"})
	await t.step(20)
	t.check(ArchiveLocks._d().x == 33.4, "a stone doesn't move it")
	for k in 4:
		Run.P.position = Vector2(e.position.x - 130, 33.9 * 48)
		Combat.hit_enemy(e, 10, "water", {}, {"form": "wave"})
		await t.step(60)
	t.check(ArchiveLocks._d().x > 42, "a wave sends it along (%.1f)" % ArchiveLocks._d().x)
	var x: float = ArchiveLocks._d().x
	Run.P.position = _sq(47, 33.9)
	await t.conjure("frost", "create", "flood")
	await t.step(200)
	t.check(not ArchiveLocks.afloat(), "in the ice it is caught (%.1f)" % (ArchiveLocks._d().x - x))


func _shelf_room(level: float, at: Array, open := false, kept = null) -> void:
	var d := {"locks": {"lv": {}, "open": [false, false, false], "pour": [false, false, false], "x": 63.0, "done": true}, "rooms": {"shelves": {"open": open, "level": level}}}
	if kept != null: d.shelves = kept
	await _go(3, _sq(at[0], at[1]), d)


## They float at high water, and lie on the bottom without it.
func _float() -> void:
	await _shelf_room(0.0, [77, 31])
	t.check(Run.talk_to == "" or not Run.talk_to.begins_with("archive:wheel"), "on the landing")
	var r := _reach(Run.P.position)
	t.check(_has(r, 88, 33) and _has(r, 85, 34), "down the steps, the dry floor")
	t.check(not _has(r, 98, 25) and not _has(r, 85.5, 29.5), "but neither the plinths nor the far ledge")
	await t.shot("v093-shelves-dry.png")
	await _shelf_room(2.0, [83.9, 27.6])
	await t.step(3)
	t.check(Run.P.tide_slows() and not Archive.deep(Run.zone, Run.P.position), "at high water you wade")
	t.check(Run.talk_to == "grip", "and a shelf can be taken hold of (%s)" % Run.talk_to)
	await t.tap("interact")
	var q: Dictionary = Archive.w.shelves[2]
	var was: Vector2 = q.p
	_walk(Vector2.RIGHT)
	await t.step(60)
	t.check(q.p.x > was.x + 50 and absf(q.p.y - was.y) < 1 and Grip.pushing(), "sideways (%s)" % ((q.p - was) / 48))
	await t.shot("v093-shelf-hold.png")
	_walk(Vector2.UP)
	await t.step(15)
	t.check(q.p.y < was.y, "and ahead (%s)" % ((q.p - was) / 48))
	await t.tap("interact")
	_walk(Vector2.ZERO)
	await t.step(40)
	var c: Vector2 = (q.p - q.size / 2) / 48
	t.check(c == c.round(), "let go, it comes square with the floor (%s)" % c)
	# on its back when the water comes
	await _shelf_room(0.0, [82, 42])
	Run.P.position = _sq(82, 42)
	await t.step(2)
	t.check(Heights.level(Run.zone, Run.P.position) == 2, "on the bottom, its back is a level up")
	_room("shelves").to = 2.0
	await t.step(120)
	t.check(Heights.level(Run.zone, Run.P.position) == 1 and not Run.zone.bad_step(Run.P.position, 10), "when it floats, it rolls you off (%s)" % (Run.P.position / 48))


## Moves a shelf through these places (its centre, in squares) by hand, as far as the rules let it.
func _shove(i: int, pts: Array) -> bool:
	var q: Dictionary = Archive.w.shelves[i]
	for p in pts:
		var to := _sq(p[0], p[1])
		for k in 600:
			var d: Vector2 = to - q.p
			if d.length() < 1: break
			var way := Vector2(signf(d.x), 0) if absf(d.x) > 1 else Vector2(0, signf(d.y))
			if not ArchiveShelves._move(q, way * minf(1.6, absf(d.dot(way))), Run.P): return false
			if k % 40 == 0: await t.step(1)
	return true


## The one way they fit: the near one across to the far side, the two from the far end to the landing and between the plinths.
func _sokoban() -> void:
	await _shelf_room(2.0, [81, 33])
	t.check(not await _shove(0, [[90, 38.6], [88.5, 38.6], [88.5, 30]]), "the long one doesn't pass by the east")
	await _shelf_room(2.0, [92.6, 40])
	t.check(await _shove(2, [[92, 26], [92, 23]]), "the near one goes to the far ledge")
	t.check(await _shove(1, [[82, 38], [84, 38], [84, 33], [88, 33], [88, 26], [86, 26]]), "the tall one goes round, between the plinths %s" % (Archive.w.shelves[1].p / 48))
	t.check(await _shove(0, [[88, 41], [88, 39], [84, 39], [84, 33], [82, 33], [82, 29]]), "and the long one, to the landing %s" % (Archive.w.shelves[0].p / 48))
	Run.P.position = _sq(78, 34)
	await t.step(30)
	t.check(not _has(_reach(Run.P.position), 98, 25), "afloat, they are no way across")
	await t.shot("v093-shelves-placed.png")
	_room("shelves").to = 0.0
	await t.step(160)
	t.check(await _path([[78, 29], [85.6, 29], [86, 23], [98, 23]], 900), "settled, you walk over them (%s)" % (Run.P.position / 48))
	await t.shot("v093-ledge.png")
	_walk(Vector2.RIGHT)
	await t.step(120)
	t.check(Run.zone.id == "archiveboss", "to the reading room (%s)" % Run.zone.id)


## The stone in the floor.
func _back() -> void:
	await _shelf_room(0.0, [77, 32.5], false, [[90, 41], [88, 33], [92, 23]])
	await t.step(2)
	t.check(Archive.w.shelves[2].p == _sq(92, 23), "they are kept where they were left")
	t.check(Run.talk_to == "archive:reset", "by the stone (%s)" % Run.talk_to)
	await t.shot("v093-button.png")
	await t.tap("interact")
	await t.step(100)
	t.check(range(3).all(func(i): return Archive.w.shelves[i].p == Archive.at(ArchiveData.SHELVES[i].at)), "pressed, they go back by themselves, dry as it is")
	t.check(not Archive.w.shelves[2].on and Heights.level(Run.zone, _sq(85, 26)) == 2, "and lie as before")


## Frost: straight across. Waves move the shelves.
func _ice() -> void:
	await _shelf_room(2.0, [78.4, 33])
	var q: Dictionary = Archive.w.shelves[2]
	Run.P.position = _sq(81, 26)
	Combat.hit_enemy(q.e, 10, "water", {}, {"form": "wave"})
	await t.step(90)
	t.check(q.p.x > _sq(86, 0).x, "a wave sends a shelf away from you (%.1f)" % (q.p.x / 48))
	Run.P.position = _sq(78.4, 33)
	await t.conjure("frost", "create", "flood")
	await t.step(200)
	t.check(_has(_reach(Run.P.position), 98, 25), "frozen, the room is a floor to the far ledge")


## Look at one of the two from the front: walk up, and the button.
func _look(what: String) -> FrontView:
	t.check(Run.talk_to == "archive:look:" + what, "by it (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(30)
	var f: FrontView = main.front
	t.check(f.visible and f.scene != null and Run.mode == "menu", "it fills the screen, and the world waits")
	return f


## The mouse, moved to a point of the interface, and clicked.
func _mouse(p: Vector2, click := false) -> void:
	var at: Vector2 = main.get_viewport().get_final_transform() * p
	var m := InputEventMouseMotion.new()
	m.position = at
	m.global_position = at
	Input.parse_input_event(m)
	Input.flush_buffered_events()
	await t.step(4)
	if not click: return
	for down in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.position = at
		b.global_position = at
		b.pressed = down
		Input.parse_input_event(b)
		Input.flush_buffered_events()
		await t.step(3)


## Conjure an element there: the book up, the element, and wait for it to land.
func _cast(f: FrontView, el: String) -> void:
	await t.tap("conjure")
	await t.step(24)
	f.choose(el)
	await t.step(70)


func _mirror() -> void:
	await _go(3, _sq(34.5, 15.5))
	await t.step(20)
	await t.shot("v104-room.png")
	# the signs: two of one family and one of each other, their numbers never in a row
	for n in 200:
		Archive._d().erase("glass")
		var g := ArchiveBaths.glass_signs()
		var kin := ArchiveData.SIGNS.map(func(k): return g.filter(func(q): return k.has(q[0])).size())
		kin.sort()
		var nums := g.map(func(q): return q[1])
		if kin != [1, 1, 2] or nums == [1, 2, 3, 4] or nums == [4, 3, 2, 1] or ArchiveBaths.order().size() != 4: t.check(false, "four signs: %s" % [g])
	Archive._d().glass = [["moon", 4], ["forkbar", 2], ["moonback", 1], ["horns", 3]]
	t.check(ArchiveBaths.order() == ["moonback", "forkbar", "horns", "moon"], "the dots say the order")
	var f := await _look("mirror")
	for k in 300:
		await t.step(1)
		if f.scene.breath() > .95: break
	t.check(f.scene.breath() > .95 and Archive.w.baths.fog == 0, "your breath shows by itself")
	await t.shot("v104-breath.png")
	await t.tap("conjure")
	await t.step(30)
	t.check(f.raised, "your book comes up")
	f.pick = "steam"
	await t.step(2)
	await t.shot("v104-conjure.png")
	t.use_device(Controls.Device.PAD)
	await t.step(2)
	await t.shot("v104-conjure-pad.png")
	t.use_device(Controls.Device.KEYBOARD)
	await t.tap("conjure_back")
	t.check(not f.raised and f.visible, "back lowers the book, not the mirror")
	var mana: float = Run.P.mana
	await t.tap("conjure")
	await t.step(30)
	await _mouse(Vector2(20, 20))
	await _mouse(f.spots()[FrontView.elements().find("wind")])
	t.check(f.pick == "wind", "the mouse points at an element (%s)" % f.pick)
	await _mouse(f.spots()[FrontView.elements().find("wind")], true)
	t.check(f.cast >= 0, "and a click conjures it")
	await t.step(66)
	t.check(ArchiveBaths.found() and Archive.w.baths.fog == 0 and Run.P.mana < mana, "wind leaves nothing on the glass")
	await t.shot("v104-wind.png")
	await _cast(f, "frost")
	await t.step(20)
	t.check(Archive.w.baths.white > 0, "frost covers it")
	await t.shot("v104-frost.png")
	await t.step(30)
	await _cast(f, "steam")
	t.check(Archive.w.baths.fog > 13 and Archive.w.baths.white == 0, "steam mists it")
	await t.step(70)
	await t.shot("v104-mist.png")
	await t.step(490)
	await t.shot("v104-fading.png")
	t.check(Archive.w.baths.fog > 0 and Archive.w.baths.fog < 6, "it goes away while you look (%.1f)" % Archive.w.baths.fog)
	await _cast(f, "water")
	t.check(Archive.w.baths.fog == 0 and Archive.w.baths.wet > 0, "water washes it")
	await t.shot("v104-wet.png")
	await t.step(30)
	await t.tap("conjure_back")
	t.check(not f.visible and Run.mode == "play" and not Run.quiet, "and you step back")
	await t.step(5)
	t.check(Conjure.options("steam").any(func(o): return o.place == "mirror"), "from the room it can be conjured at too, now")
	Combat.hit_enemy(Archive.w.baths.e, 10, "steam", {}, {"form": "orb"})
	t.check(Archive.w.baths.fog > 0, "an orb of steam mists it")
	await t.step(40)
	await t.shot("v104-room-mist.png")
	Combat.hit_enemy(Archive.w.baths.e, 10, "fire", {}, {"form": "orb"})
	t.check(Archive.w.baths.fog == 0, "and one of fire dries it")
	# whoever you are, that is who you see
	for who in [["dwarf", "red"], ["orc", "green"]]:
		Save.d.race = who[0]
		Save.d.robe = who[1]
		f = await _look("mirror")
		await t.tap("conjure")
		await t.step(30)
		await t.shot("v104-mirror-%s.png" % who[0])
		for i in 2: await t.tap("ui_cancel")
		await t.step(3)


func _books() -> void:
	await _go(3, _sq(47, 16.2), {"books": [0, 3, 5]})
	t.check(not Archive._d().has("books") and ArchiveBaths.order().size() == 4, "an older game gets its four signs")
	var o := ArchiveBaths.order()
	var f := await _look("books")
	await t.shot("v104-shelf.png")
	# other screens: the scene covers them, and what matters stays whole
	for z in [Vector2i(1600, 900), Vector2i(1200, 900), Vector2i(2100, 900)]:
		main.get_window().size = z
		await t.step(15)
		var a := f.on_screen(FrontScene.SIZE / 2 - FrontView.SAFE / 2)
		var b := f.on_screen(FrontScene.SIZE / 2 + FrontView.SAFE / 2)
		t.check(a.x > -1 and a.y > -1 and b.x < f.size.x + 1 and b.y < f.size.y + 1, "it fits %s (%s, %s in %s)" % [z, a, b, f.size])
		await t.shot("v104-screen-%d.png" % z.x)
	main.get_window().size = Vector2i(1440, 900)
	await t.step(15)
	# every marked book can be got to with a stick
	var seen := {}
	var open := [FrontShelf.next("", Vector2.RIGHT)]
	while not open.is_empty():
		var id: String = open.pop_back()
		if seen.has(id): continue
		seen[id] = true
		for way in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]: open.append(FrontShelf.next(id, way))
	t.check(seen.size() == 9, "the nine can be reached with a stick (%d)" % seen.size())
	var there := f.on_screen(FrontShelf.spot("goblet").get_center())
	await _mouse(there - Vector2(0, 300))
	await _mouse(there, true)
	t.check(f.scene.at == "goblet" and ArchiveBaths.is_out("goblet"), "the mouse points at a book, and a click pulls it (%s)" % f.scene.at)
	await _mouse(there, true)
	t.check(not ArchiveBaths.is_out("goblet"), "and pushes it back")
	await _mouse(Vector2(20, 20))
	await t.press("move_right")
	await t.step(3)
	t.release_all()
	t.check(f.scene.at != "", "and the keys find one from none")
	var pull := func(id: String) -> void:
		f.scene.at = id
		await t.tap("interact")
		await t.step(12)
	for id in [o[1], o[0]]: await pull.call(id)
	f.scene.at = o[2]
	await t.step(2)
	await t.shot("v104-pull.png")
	await pull.call(o[0])
	t.check(Archive.w.baths.out == [o[1]], "one can be pushed back")
	for id in [o[0], o[2], o[3]]: await pull.call(id)
	await t.step(60)
	t.check(Archive.w.baths.out.is_empty() and not ArchiveBaths.solved() and f.visible, "in another order they slide back")
	await t.shot("v104-wrong.png")
	for id in o: await pull.call(id)
	t.check(ArchiveBaths.solved(), "in theirs, the bookcase gives")
	Run.P.position = _sq(52, 14.9)
	await t.step(80)
	t.check(not f.visible and Run.mode == "play", "you step back to see it")
	await t.step(40)
	await t.shot("v104-slide.png")
	await t.step(130)
	t.check(Run.P.position.y > 15.1 * 48, "and it doesn't run you over (%s)" % (Run.P.position / 48))
	await t.shot("v104-open.png")
	Run.P.position = _sq(46, 16)
	await t.step(5)
	t.check(Run.talk_to == "", "there is nothing left to look at")
	t.check(await _path([[47, 15.6], [47, 7.1]], 300), "there is a way behind it (%s)" % (Run.P.position / 48))
	Run.P.position = _sq(47, 7.05)
	await t.step(5)
	t.check(Chests.near(Run.zone, Run.P.position) == "archive", "to the chest")
	main.world.enter_zone("archive3", _sq(46, 16))
	await t.step(2)
	t.check(_has(_reach(Run.P.position), 47, 8), "it stays so")

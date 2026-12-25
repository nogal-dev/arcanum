extends RefCounted
## Pictures of the quarry's night (v0.118), from above and from below, to look at; nothing is checked.
## node tools/godot/test.mjs night_look [part]

const PARTS := ["above", "fires", "rook", "lookout", "day", "after", "wash", "turned", "words", "offer", "tips", "fight", "lantern"]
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


func _night(what := "rook") -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	OpenDoor.rehearse(main.world, what)
	await t.step(30)
	Run.banner.t = 0.0


func _at(x: float, y: float, name: String, n := 40) -> void:
	Run.P.position = Vector2(x, y) * 48
	Run.P.hp = Run.P.max
	Sight._was = Vector2.INF
	main.world.camera.reset_smoothing()
	await t.step(n)
	await t.shot("night-%s.png" % name)


func _above() -> void:
	await _night("night")
	await t.shot("night-first.png")
	await t.step(230)
	await t.shot("night-glance.png")
	await _at(104.4, 37.4, "gate")


func _fires() -> void:
	await _night()
	await _at(93.0, 52.0, "ramp")
	await _at(67.2, 40.0, "west")


func _rook() -> void:
	await _night()
	await _at(69.6, 39.4, "rook")
	await _night()
	await _at(79.4, 51.6, "blocks")
	await _night()
	await _at(95.0, 34.6, "step", 420)


func _lookout() -> void:
	await _night()
	await _at(63.6, 55.6, "lookout")
	await _at(82.0, 56.0, "south")


## Behind the one on the step; and behind Rook, with somebody looking.
func _lantern() -> void:
	await _night()
	Run.P.position = OpenDoor.sq(DoorData.YOU)
	var e := OpenDoor.who("edge")
	for i in 500:
		await t.step(6)
		if e.position.x < 86 * 48 and cos(e.rotation_face) < -.9 and e.wits.mood == "calm": break
	Run.P.position = e.position + Vector2(42, 4)
	await t.step(3)
	main.world.camera.reset_smoothing()
	await t.step(1)
	await t.shot("night-lantern.png")
	Run.P.position = OpenDoor.sq(DoorData.YOU)
	for i in 900:
		await t.step(6)
		if Sight.watched(OpenDoor.rook()): break
	print("   (watched after %d s)" % Run.time)
	Run.P.position = OpenDoor.rook().position + Vector2(-14, 42)
	await t.step(3)
	main.world.camera.reset_smoothing()
	await t.step(1)
	await t.shot("night-watched.png")


func _day() -> void:
	await _night("dunstan")
	await _at(76, 41, "day-mouth")
	await _at(104.4, 37.4, "day-gate")


func _after() -> void:
	await _night("seen")
	await _at(103.6, 137.4, "after-graves")
	await _at(84.4, 149.6, "after-rook")
	await _at(76, 41, "after-mouth")


## Whoever came back, and their washing.
func _wash() -> void:
	await _night("unseen")
	await _at(103.4, 156.6, "wash-hedda")
	await _at(77.6, 139.4, "wash-wilmot")


func _turned() -> void:
	await _night("turned")
	await _at(103.4, 137.6, "turned-grave")
	await _at(105.0, 40.4, "turned-line")
	await _at(68.2, 43.4, "turned-half")


func _say(npc: String, name: String) -> void:
	main.dialog.open(npc)
	await t.step(50)
	await t.shot("night-%s.png" % name)
	main.dialog.close()
	await t.step(4)


func _words() -> void:
	await _night("night")
	await t.step(290)
	await t.shot("night-count.png")
	OpenDoor.w.scene = ""
	OpenDoor._d().told = true
	await t.step(20)
	await _say("thora", "thora")
	await _say("merrin", "merrin")


func _offer() -> void:
	await _night()
	var e := OpenDoor.rook()
	Run.P.position = e.position - Vector2.from_angle(e.rotation_face) * 42
	await t.step(20)
	await t.shot("night-behind.png")
	Sight.take()
	await _say("foe", "offer")


## The crate, whole and beating, and tipped with him on top.
func _tips() -> void:
	await _night()
	var c := OpenDoor.sq(DoorData.CRATE)
	Run.P.position = Vector2(77.4, 45.4) * 48
	for e in Run.E: if e.role != "rook": e.hp = 0
	for i in 400:
		await t.step(1)
		if OpenDoor.beat() > .5: break
	await t.shot("night-crate.png")
	print("   (beating %.2f)" % OpenDoor.beat())
	Bandits.alarm("pit")
	for i in 600:
		await t.step(1)
		Run.P.hp = Run.P.max
		if OpenDoor.w.tip > 1.9: break
	await _at(c.x / 48 + 1.4, c.y / 48 + 2.6, "tipped", 4)


func _fight() -> void:
	await _night("charge")
	Run.P.position = Vector2(98.4, 40.6) * 48
	Run.P.hp = Run.P.max
	for i in 33:
		await t.step(10)
		Run.P.hp = Run.P.max
	await t.shot("night-fight.png")
	Mates.by("ansel").position = Run.P.position + Vector2(-900, 500)
	Mates.hurt(Mates.by("ansel"), 1e4, "", Mates.by("ansel").position + Vector2(20, 0))
	await t.step(30)
	await t.shot("night-down.png")

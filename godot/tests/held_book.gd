extends RefCounted
## Your grimoire floating over your hand (v0.54.5): in ink while idle, lit with the element as you cast, turning its
## page when you change spells, fluttering while you hold a spell, closed while you run, in either hand, on every race.
## Close-up shots in test/book-*.png, joined into test/book-sheet.png by the test runner's caller.

var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	await t.from_save("mid", "cinder")
	await t.step(30)
	var cam: Camera2D = main.world.camera
	var zoom := cam.zoom
	cam.zoom = zoom * 3.5
	Run.E.clear()
	await t.step(80)
	# where you are on screen, for cropping the close-ups (window pixels)
	var at: Vector2 = t.get_viewport().get_final_transform() * Run.P.get_global_transform_with_canvas().origin
	FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../test/book-at.txt"), FileAccess.WRITE).store_string("%d %d" % [at.x, at.y])
	# in hand, as when something has noticed you (on your belt otherwise: the test book_belt)
	Run.fight = 9999
	await t.step(50)
	t.check(Run.book_lit == 0.0, "the page is in ink while you don't cast")
	t.check(Run.P.pose == "book", "no staff: the grimoire floats over a hand")
	await t.shot("book-1-idle.png")
	Spells.cast_slot(0, Run.P.position.x, Run.P.position.y - 200)
	await t.step(3)
	t.check(Run.book_form == "orb" and Run.book_lit > .8, "a cast opens the book at its page and lights it")
	await t.shot("book-2-cast.png")
	t.check(Run.P.pose == "cast", "a cast puts the other hand forward")
	await t.step(60)
	t.check(Run.book_lit < .1, "the light fades after the cast")
	Run.cds[1] = 0
	Spells.cast_slot(1, Run.P.position.x, Run.P.position.y - 200)
	await t.step(4)
	t.check(Run.book_turn >= 0, "changing spell turns the page")
	await t.shot("book-3-turn.png")
	await t.step(30)
	t.check(Run.book_turn < 0, "the page has turned")
	await t.shot("book-4-lance.png")
	# the pages are in the order of your spell bar: 2 → 3 is one page forward, 3 → 1 two pages back
	Run.cds[2] = 0
	Spells.cast_slot(2, Run.P.position.x, Run.P.position.y - 200)
	t.check(Run.book_dir == 1 and Run.book_pages == 1, "from spell 2 to spell 3: a page forward")
	await t.step(40)
	Run.cds[0] = 0
	Spells.cast_slot(0, Run.P.position.x, Run.P.position.y - 200)
	t.check(Run.book_dir == -1 and Run.book_pages == 2, "from spell 3 to spell 1: two pages back")
	await t.step(5)
	await t.shot("book-4b-back.png")
	await t.step(40)
	t.check(Run.book_turn < 0 and Run.book_pages == 0, "both pages turned")
	Run.chan[3].on = true
	await t.step(6)
	await t.shot("book-5-held.png")
	Run.chan[3].on = false
	t.press("run")
	t.press("move_up")
	await t.step(12)
	t.check(Run.P.running and Run.P.pose == "run", "running swings the hands")
	var strides := {}
	for i in 30:
		await t.step(1)
		strides[Run.P.pose_var] = true
	t.check(strides.size() == 2, "the hands swap stride by stride")
	await t.shot("book-6-run.png")
	t.release("run")
	t.release("move_up")
	await t.step(60)
	Save.d.book_side = "left"
	Run.cds[0] = 0
	Spells.cast_slot(0, Run.P.position.x, Run.P.position.y - 200)
	await t.step(3)
	await t.shot("book-7-left.png")
	t.check(Run.P._sprite.scale.x < 0, "a left-handed mage is the sprite mirrored")
	Save.d.book_side = "right"
	var n := 8
	for race in ["human", "dwarf", "halfling", "orc"]:
		Save.d.race = race
		Run.P.refresh_look()
		Run.cds[0] = 0
		Spells.cast_slot(0, Run.P.position.x, Run.P.position.y - 200)
		await t.step(3)
		await t.shot("book-%d-%s.png" % [n, race])
		n += 1
	cam.zoom = zoom

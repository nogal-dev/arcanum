extends RefCounted
## Your grimoire on your belt (v0.107): it hangs there while nothing is going on, flies to your hand and opens when you
## cast, conjure or are noticed, and goes back by itself. No spell waits for it. Close-ups in test/belt-*.png.
## `node tools/godot/test.mjs book_belt film` also writes the frames of a short film to test/film/.

const PARTS := ["ways", "looks", "film"]

var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for p in PARTS:
		if p in only or (only.is_empty() and p != "film"): await call("part_" + p)


func _start(at := Vector2.ZERO) -> void:
	await t.from_save("mid")
	Run.E.clear()
	Run.fight = 0
	if at != Vector2.ZERO: Run.P.position = at
	await t.step(30)


func _until(ok: Callable, most := 400) -> int:
	for i in most:
		if ok.call(): return i
		await t.step(1)
	return most


func part_ways() -> void:
	await _start()
	var P = Run.P
	t.check(P.book_at == 0 and P.pose == "rest", "nothing going on: the book is on your belt and your hands are free")
	t.press("move_right")
	var seen := {}
	for i in 60:
		await t.step(1)
		seen[P.pose + P.pose_var] = true
	t.check(P.book_at == 0 and P.pose == "walk", "and so it is as you walk")
	t.check(seen.has("walk1") and seen.has("walk2") and seen.has("walk3"), "your hands swing a little, one and then the other")
	t.release("move_right")
	await t.step(20)
	t.check(P.pose == "rest" and not P._was.visible, "and rest when you stop")
	Run.cds[0] = 0
	var n := Run.PR.size()
	Spells.cast_slot(0, P.position.x + 200, P.position.y)
	t.check(Run.PR.size() > n, "a spell doesn't wait for the book")
	await t.step(1)
	t.check(P.pose == "cast" and P.book_at < 1, "your other hand casts while the book is on its way")
	var took := await _until(func() -> bool: return P.book_at >= 2)
	t.check(took < 30, "and it is open in your hand in less than half a second (%d frames)" % took)
	await t.step(120)
	t.check(P.book_at == 2 and P.pose == "book", "it stays open a while in case you go on")
	await _until(func() -> bool: return P.book_at <= 0)
	await t.step(1)
	t.check(P.book_at == 0 and P.pose == "rest", "and then goes back to your belt by itself")
	Run.fight = 2.0
	await t.step(40)
	t.check(P.book_at == 2, "it comes out when a creature notices you")
	t.press("run")
	t.press("move_right")
	for i in 12:
		Run.fight = 2.0
		await t.step(3)
	t.check(P.book_at == 0 and P.pose == "run", "on your belt as soon as you run, even from it (%.2f)" % P.book_at)
	t.release("run")
	t.release("move_right")
	await t.step(40)
	t.check(P.book_at == 2, "and back in your hand when you stop")
	# you cast and run at once: it is gone in half a second, not swinging with your hand until it is time to put it away
	Run.fight = 0
	Run.cds[0] = 0
	Spells.cast_slot(0, P.position.x + 200, P.position.y)
	await t.step(10)
	t.press("run")
	t.press("move_right")
	took = await _until(func() -> bool: return P.book_at <= 0)
	t.check(took <= 32, "cast and run: on your belt in half a second (%d frames)" % took)
	t.release("run")
	t.release("move_right")
	await _until(func() -> bool: return P.book_at <= 0)
	t.press("run")
	t.press("move_right")
	await t.step(20)
	t.check(P.book_at == 0 and P.pose == "run", "and on your belt when you just run")
	t.release("run")
	t.release("move_right")


func _close(on := true) -> void: main.world.camera.zoom = Vector2.ONE * (3.2 if on else GameWorld.ZOOM)


func part_looks() -> void:
	await _start()
	_close()
	Run.quiet = true
	var P = Run.P
	P.set_process(false)
	P._look.rotation = 0
	var xp: Dictionary = Save.d.xp.duplicate()
	for at in [["human", "", 0.0], ["human", "", .3], ["human", "", .6], ["human", "", .8], ["human", "", 1.0], ["human", "", 1.35], ["human", "", 1.7], ["human", "", 2.0], ["human", "book", 2.0], ["human", "tome", 2.0], ["human", "tome", 0.0], ["human", "tome", 1.0], ["human", "tome", .75], ["human", "white", 2.0], ["human", "walk", 0.0],
			["dwarf", "", 0.0], ["halfling", "", 0.0], ["orc", "", 0.0], ["elf", "", 0.0], ["human", "left", 0.0], ["human", "left", .5], ["human", "order", 0.0], ["human", "ash", 0.0]]:
		Save.d.race = at[0]
		Save.d.book_side = "left" if at[1] == "left" else "right"
		P.book_at = at[2]
		P.pose = "rest" if at[2] < .5 else "book"
		P.pose_var = "1"
		if at[1] == "walk": P.pose = "walk"
		Save.d.xp = xp.duplicate()
		for k in xp:
			if at[1] in ["book", "tome"]: Save.d.xp[k] = Rules.xp_for_level(k, 7 if at[1] == "book" else 20)
		Save.d.robe = "white" if at[1] == "white" else "purple"
		Rules.invalidate()
		P.refresh_look()
		if at[1] in ["order", "ash"]: P._sprite.texture = load("res://assets/people/mage-purple-%s2-rest1.png" % at[1])
		P._book.queue_redraw()
		P._belt.queue_redraw()
		await t.step(2)
		_crop("belt-%s%s-%03d.png" % [at[0], "-" + at[1] if at[1] != "" else "", int(at[2] * 100)], 150)
	P.set_process(true)
	Save.d.xp = xp
	Save.d.robe = "purple"
	Rules.invalidate()
	Save.d.race = "human"
	Save.d.book_side = "right"
	Run.quiet = false
	t.check(true, "shots taken")
	_close(false)


## A square of the window round you, `half` pixels each way.
func _crop(file: String, half: int) -> void:
	_region(half).save_png(ProjectSettings.globalize_path("res://").path_join("../test/" + file))


func _region(half: int) -> Image:
	var img: Image = t.get_viewport().get_texture().get_image()
	var c: Vector2 = Run.P.get_global_transform_with_canvas().origin * (Vector2(img.get_size()) / t.get_viewport().get_visible_rect().size)
	var r := Rect2i(Vector2i(c) - Vector2i(half, half), Vector2i(half, half) * 2).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	return img.get_region(r)


## A short film for looking at: you walk, something notices you, you cast three times, and the book goes home.
func part_film() -> void:
	await _start()
	var dir := ProjectSettings.globalize_path("res://").path_join("../test/film")
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir):
		if f.begins_with("belt-"): DirAccess.remove_absolute(dir.path_join(f))
	main.world.camera.zoom = Vector2.ONE * 1.9
	Run.quiet = true
	var P = Run.P
	Save.d.race = "human"
	Save.d.robe = "purple"
	P.position.x += 330
	P.refresh_look()
	await t.step(20)
	# looking ahead, a little up and to the right, as if with the right stick
	var dev = Controls.device
	Controls.device = Controls.Device.PAD
	Controls.last_dir = Vector2(1, -.35).normalized()
	# kept in memory and written at the end, so that the film runs at its own pace
	var kept := []
	var frames := func(k: int) -> void:
		for i in k:
			await t.step(2)
			await RenderingServer.frame_post_draw
			kept.append(_region(190))
	t.press("move_right")
	await frames.call(28)
	t.release("move_right")
	await frames.call(8)
	Run.fight = 1.0
	await frames.call(26)
	for i in 2:
		Run.cds[i] = 0
		Spells.cast_slot(i, P.position.x + 260, P.position.y - 60)
		await frames.call(24)
	await frames.call(8)
	Run.fight = 0
	P._busy = .1
	await frames.call(26)
	t.press("move_right")
	await frames.call(22)
	t.release("move_right")
	# from the belt straight into a spell
	await frames.call(8)
	Run.cds[0] = 0
	Spells.cast_slot(0, P.position.x + 260, P.position.y)
	await frames.call(26)
	Run.quiet = false
	_close(false)
	Controls.device = dev
	for i in kept.size(): kept[i].save_png(dir.path_join("belt-%03d.png" % i))
	t.check(kept.size() > 100, "a film of %d frames" % kept.size())

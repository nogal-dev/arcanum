extends RefCounted
## Your mage without staff (v0.55, Cartographer v899): every pose and variant, facing up, in both hands and every
## race, close up, for looking at by eye (test/mage-*.png; test/mage-at.txt says where you are on screen).

var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	await t.from_save("mid", "cinder")
	await t.step(30)
	var cam: Camera2D = main.world.camera
	cam.zoom = cam.zoom * 4
	Run.E.clear()
	await t.step(30)
	var at: Vector2 = t.get_viewport().get_final_transform() * Run.P.get_global_transform_with_canvas().origin
	FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../test/mage-at.txt"), FileAccess.WRITE).store_string("%d %d" % [at.x, at.y])
	# aim straight up: the mouse above you
	t.get_viewport().warp_mouse(t.get_viewport().get_screen_transform().affine_inverse() * (at - Vector2(0, 300)))
	for race in ["human", "elf", "dwarf", "halfling", "orc"]:
		Save.d.race = race
		for side in ["right", "left"]:
			Save.d.book_side = side
			for pose in ["book", "cast", "run"]:
				for v in ["1", "2", "3"]:
					Run.P.pose = pose
					Run.P.pose_var = v
					Run.P.refresh_look()
					Run.P.set_process(false)
					Run.P._look.rotation = 0
					Run.book_lit = 1.0 if pose == "cast" else 0.0
					Run.P.running = pose == "run"
					Run.P.book_at = 1.0 if pose == "run" else 2.0
					Run.P._book.queue_redraw()
					await t.shot("mage-%s-%s-%s%s.png" % [race, side, pose, v])
					Run.P.set_process(true)
	t.check(true, "shots taken")
	Save.d.book_side = "right"
	Save.d.race = "human"

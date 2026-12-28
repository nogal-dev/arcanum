extends RefCounted
## Your mage standing still (v0.160): node tools/godot/test.mjs breath. Frames go to test/look/breathNNN.jpg.
const OUT := "C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look"
func run(t) -> void:
	await t.from_save("mid", "quarry", Vector2(100, 140) * 48)
	await t.step(60)
	var P: Player = t.player()
	t.main.hud.hide()
	Run.quiet = true
	t.main.world.camera.zoom = Vector2.ONE * 4
	await t.step(20)
	var lo := 9.0
	var hi := -9.0
	DirAccess.make_dir_recursive_absolute(OUT)
	for i in 110:
		await t.step(2)
		var a: float = P._sprite.material.get_shader_parameter("air")
		lo = minf(lo, a)
		hi = maxf(hi, a)
		t.main.get_viewport().get_texture().get_image().get_region(Rect2i(420, 150, 600, 600)).save_jpg("%s/breath%03d.jpg" % [OUT, i], .92)
	t.check(lo < -.9 and hi > .9, "standing still, you breathe in and out (%.2f to %.2f)" % [lo, hi])
	P.running = true
	P._winded = 1.0
	P.pose = "run"
	P.velocity = Vector2(300, 0)
	for i in 30: P._breathe(1 / 60.0)
	t.check(absf(P._sprite.material.get_shader_parameter("air")) < .01, "not while you run")

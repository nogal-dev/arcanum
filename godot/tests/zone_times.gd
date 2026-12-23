extends RefCounted
## How long each zone takes to load, first and second time.
var t
func run(runner) -> void:
	t = runner
	await t.from_save("rocks", "tower0", Vector2(480, 700), {})
	await t.step(5)
	for z in ["tower1", "ash0", "hub", "rise", "capgate", "workshops", "capgate", "workshops", "glass", "glassup", "foundry", "tower1"]:
		var a := Time.get_ticks_usec()
		t.main.world.enter_zone(z, Vector2(480, 700))
		t.check(Time.get_ticks_usec() - a < 500000, "%s loads in under half a second" % z)
		var b := Time.get_ticks_usec()
		await t.get_tree().process_frame
		await t.get_tree().process_frame
		print("    %s: %d ms, and %d ms for its first two frames" % [z, (b - a) / 1000, (Time.get_ticks_usec() - b) / 1000])

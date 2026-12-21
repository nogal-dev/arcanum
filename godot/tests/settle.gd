extends RefCounted
## Settlements (v0.75): the quarryman's cart below the rockslide, Wenna's farm beside her field, the hamlet around the
## Rimewater well. Each is laid with its solids; a roof fades while you are under it.

var t


func run(runner) -> void:
	t = runner
	await _look("rocks", "quarry", Vector2(3640, 2520), "settle-quarry.png")
	t.check(Run.zone.has_node("Settle"), "the cart is laid in the quarry")
	await _look("", "cinder", Vector2(1000, 1400), "settle-cinder.png")
	var n: Node = Run.zone.get_node_or_null("Settle")
	t.check(n != null and n.get_child_count() > 10, "Wenna's farm: house, shed and fence")
	# walls stop you: walk into the house from the south, below its wall but off its door
	t.player().position = Vector2(820, 1230)
	for i in 40:
		t.player().position.y -= 4
		t.player().move_and_slide() if t.player().has_method("move_and_slide") else null
		await t.step(1)
	await _look("", "rime", Vector2(1950, 760), "settle-rime.png")
	t.check(Run.zone.has_node("Settle"), "the hamlet is laid around the well")


func _look(save: String, zone: String, at: Vector2, shot: String) -> void:
	await t.from_save(save if save != "" else "rocks", zone, at)
	Run.banner.t = 0.0
	for e in Run.E.filter(func(x): return x.trouble == ""): e.hp = 0.0
	await t.step(60)
	Run.calls = []
	Run.toasts.clear()
	await t.step(2)
	await t.shot(shot)

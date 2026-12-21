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
	# in through the door: the house (centre 760, 1100; 4 x 3 squares) has its door in the south wall, second square
	var P: Player = t.player()
	P.position = Vector2(664 + 48 * 1.5, 1172 + 40)
	for i in 50:
		P.velocity = Vector2(0, -160)
		P.move_and_slide()
		await t.step(1)
	t.check(P.position.y < 1150, "you walk in through Wenna's door: y %.0f" % P.position.y)
	await t.step(30)
	await t.shot("settle-inside.png")
	# and the wall beside the door stops you
	P.position = Vector2(664 + 48 * 3.5, 1172 + 40)
	for i in 50:
		P.velocity = Vector2(0, -160)
		P.move_and_slide()
		await t.step(1)
	t.check(P.position.y > 1172, "the wall beside the door stops you: y %.0f" % P.position.y)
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

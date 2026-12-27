extends RefCounted
## Settlements (v0.75): the quarryman's cart below the rockslide, Wenna's farm beside her field, the hamlet around the
## Rimewater well. Each is laid with its solids; a roof fades while you are under it.
## v0.76.1: doors open and close with the interact button, and the furniture is solid.

var t


func run(runner) -> void:
	t = runner
	await _look("rocks", "quarry", Vector2(4787, 6313), "settle-quarry.png")
	t.check(Run.zone.has_node("Settle"), "the cart is laid in the quarry")
	await _look("", "cinder", Vector2(1536, 2556), "settle-cinder.png")
	var n: Node = Run.zone.get_node_or_null("Settle")
	t.check(n != null and n.get_child_count() > 10, "Wenna's farm: house, shed and fence")
	# Wenna's house (corner 1200, 2184; 4 x 3 squares): its door in the south wall, second square
	var P: Player = t.player()
	var door: Settle.Door = Settle.doors[0]
	await _walk(Vector2(1272, 2368), Vector2(0, -160))
	t.check(P.position.y > 2328, "closed, the door stops you: y %.0f" % P.position.y)
	t.check(Run.zone.blocks_magic(Vector2(1272, 2328), 4), "and magic")
	t.check(Run.talk_to == "door:0", "beside it, you can open it (%s)" % Run.talk_to)
	await t.shot("settle-door-closed.png")
	await t.tap("interact")
	t.check(door.open, "the interact button opens it")
	await t.step(20)
	await t.shot("settle-door-open.png")
	await _walk(P.position, Vector2(0, -160))
	t.check(P.position.y < 2256, "and you walk in: y %.0f" % P.position.y)
	await t.step(30)
	# the furniture is solid: the bed west of you, the table east
	await _walk(Vector2(1272, 2286), Vector2(-160, 0))
	t.check(P.position.x > 1248, "the bed stops you: x %.0f" % P.position.x)
	await _walk(Vector2(1272, 2256), Vector2(160, 0))
	t.check(P.position.x < 1296, "the table stops you: x %.0f" % P.position.x)
	await _walk(Vector2(1272, 2328), Vector2.ZERO)
	t.check(Run.talk_to == "", "it won't close on you while you stand in the doorway")
	await _walk(Vector2(1272, 2296), Vector2.ZERO)
	await t.tap("interact")
	await t.step(20)
	t.check(not door.open, "closed again behind you, from inside")
	await t.shot("settle-inside.png")
	await _walk(P.position, Vector2(0, 160))
	t.check(P.position.y < 2328, "and it keeps you in: y %.0f" % P.position.y)
	# and the wall beside the door stops you
	await _walk(Vector2(1200 + 48 * 3.5, 2368), Vector2(0, -160))
	t.check(P.position.y > 2328, "the wall beside the door stops you: y %.0f" % P.position.y)
	door.locked = true
	P.position = Vector2(1272, 2368)
	await t.step(3)
	await t.tap("interact")
	t.check(not door.open, "locked, it stays shut")
	await _look("", "rime", Vector2(5347, 2800), "settle-rime.png")
	t.check(Run.zone.has_node("Settle"), "the hamlet is laid around the well")


func _look(save: String, zone: String, at: Vector2, shot: String) -> void:
	await t.from_save(save if save != "" else "rocks", zone, at)
	t.check(Run.E.all(func(e): return e.trouble != "" or not Settle.in_house(zone, e.position)), "%s: no creature starts inside a house" % zone)
	Run.banner.t = 0.0
	for e in Run.E.filter(func(x): return x.trouble == ""): e.hp = 0.0
	await t.step(60)
	Run.calls = []
	Run.toasts.clear()
	await t.step(2)
	await t.shot(shot)


func _walk(from: Vector2, v: Vector2) -> void:
	var P: Player = t.player()
	P.position = from
	for i in 50:
		P.velocity = v
		P.move_and_slide()
		await t.step(1)

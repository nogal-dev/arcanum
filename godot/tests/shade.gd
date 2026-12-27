extends RefCounted
## Shadows that cross are no darker (world/shade.gd). node tools/godot/test.mjs shade


func _px(t, p: Vector2) -> Color:
	var im: Image = t.main.get_viewport().get_texture().get_image()
	var q: Vector2 = t.main.get_viewport().get_canvas_transform() * p
	q *= Vector2(im.get_size()) / t.main.get_viewport().get_visible_rect().size
	return im.get_pixelv(Vector2i(q).clamp(Vector2i.ZERO, im.get_size() - Vector2i.ONE))


func run(t) -> void:
	await _pair(t)


## Two big ones side by side, on one plain colour, with a crate's shadow under them.
func _pair(t) -> void:
	await t.from_save("mid", "quarry", Vector2(90, 80) * 48.0)
	var P := Run.P
	var c := P.position + Vector2(0, 170)
	var floor_ := Node2D.new()
	floor_.z_index = 1
	floor_.draw.connect(func():
		floor_.draw_rect(Rect2(c - Vector2(500, 400), Vector2(1000, 800)), Color(.8, .8, .8))
		Shade.box(floor_, Rect2(c + Vector2(-20, 30), Vector2(240, 60))))
	Run.zone.add_child(floor_)
	for e in Run.E.duplicate(): e.position += Vector2(5000, 0)
	await t.step(2)
	var both := Node2D.new()
	both.z_index = 2
	Shade.join(both)
	both.draw.connect(func():
		Shade.disc(both, c + Vector2(-20, 0), 60)
		Shade.disc(both, c + Vector2(40, 0), 60))
	t.main.world.add_child(both)
	await t.step(6)
	await t.shot("shade-pair.png")
	var plain := _px(t, c + Vector2(-150, -90)).v
	var one := _px(t, c + Vector2(-60, 0)).v
	var two := _px(t, c + Vector2(10, 0)).v
	var crate := _px(t, c + Vector2(180, 60)).v
	var all := _px(t, c + Vector2(10, 40)).v
	print("plain %.3f one %.3f two %.3f crate %.3f all %.3f" % [plain, one, two, crate, all])
	t.check(one < plain * .85, "there is a shadow")
	t.check(absf(one - two) < .02, "two crossed are the same tone as one")
	t.check(absf(crate - all) < .025, "nor are they darker over a crate's")
	both.queue_free()
	floor_.queue_free()


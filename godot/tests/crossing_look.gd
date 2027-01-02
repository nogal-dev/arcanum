extends "res://tests/crossing.gd"
## What is conjured at the crossings, filmed (v0.196): node tools/godot/test.mjs crossing_look <site>-<element>[-<second>][-off | -end] ...
## site: river, lava, chasm, cut (the quarry's), goats, mine. off: how it comes undone when a newer one takes its place; end: its last
## seconds, if it only lasts a while; walk: you go over it; stay: you stop in the middle (the crust of ice). "absorb" goes before the element: lava-absorb-fire. Frames in test/look/, thirty a second.
const LOOK := "res://../test/look"
const PLACE := {"river": ["marsh", Vector2(1820, 3590)], "lava": ["cinder", Vector2(8335, 3060)], "chasm": ["crag", Vector2(3400, 7170)], "cut": ["quarry", Vector2(3705.6, 3744)],
	"goats": ["cinder", Vector2(8760, 4340)], "mine": ["deep1", Vector2(4368, 3264)]}
const SECS := {"river-frost-end": 9.0, "river-sand-end": 9.0, "lava-earth-end": 9.0, "lava-frost-end": 7.6, "chasm-frost-end": 8.6, "chasm-wind-end": 8.0, "river-steam": 9.0, "lava-steam": 9.0, "chasm-steam": 8.6, "river-water": 5.0,
	"river-absorb-water": 5.0, "lava-fire": 5.0, "lava-wind": 6.0, "lava-plant": 5.0, "river-plant-fire": 4.2, "chasm-plant-fire": 4.2, "river-lightning": 2.4, "lava-lightning": 2.4, "chasm-lightning": 2.4}


func run(runner) -> void:
	t = runner
	main = t.main
	for a in OS.get_cmdline_user_args(): if a.get_slice("-", 0) in PLACE: await _film(a)


func _film(what: String) -> void:
	var words := Array(what.split("-"))
	var c := await _go(PLACE[words[0]][0], PLACE[words[0]][1])
	c = Crossing.live if words[0] != "goats" else Crossing.by("goatring")
	Crossing.live = c
	var verb := "create"
	if words.has("absorb"):
		verb = "absorb"
		words.erase("absorb")
	var els := words.filter(func(w): return w in MagicData.ELS)
	var way := words[-1] as String
	if els.size() == 2 or way in ["off", "end", "walk", "stay"]:
		_put(els[0], verb)
		if els.size() == 2 and way == "off": _put(els[1], "create")
		for x in c.list:
			x.k = 1.0
			x.s = 99.0
	var cam := Camera2D.new()
	main.world.add_child(cam)
	cam.zoom = Vector2.ONE * (2.1 if c.site.w < 170 else 1.75)
	cam.global_position = (c.list[0].p if c.list else c.nearest(Run.P.position)) - Vector2(0, 12)
	cam.make_current()
	main.hud.hide()
	var last := 0
	var secs: float = SECS.get(what, 2.6 if way == "off" else 4.4)
	var from := Time.get_ticks_usec()
	for i in int(secs * 30):
		if i == 6:
			if way == "off": c.list[0].going = true
			elif way == "end": c.list[0].until = Save.d.played + 6.0
			elif way in ["walk", "stay"]: pass
			else: _put(els[-1], verb if els.size() == 1 else "create")
		Run.TX.clear()
		if not way in ["walk", "stay"]: Run.P.hp = Run.P.max
		if way in ["walk", "stay"] and i >= 6:
			var x: Dictionary = c.list[0]
			var d: float = (Run.P.position - x.p).dot(x.n)
			main.world.test_input = {"move": x.n} if i < 75 and (d < (c.reach() + 30 if way == "walk" else 10.0)) else {}
		await t.step(2)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/cr-%s-%03d.jpg" % [LOOK, what, last], .9)
		last += 1
	print("      %s: %.1f ms a step" % [what, (Time.get_ticks_usec() - from) / 2000.0 / last])
	cam.queue_free()
	t.check(true, "%s: filmed, %d frames" % [what, last])


func _put(el: String, verb: String) -> void:
	var a := Crossing.answers(el, verb)
	t.check(not a.is_empty(), "%s answers" % el)
	if not a.is_empty(): Crossing.conjure(el, verb, a)

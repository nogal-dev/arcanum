extends RefCounted
## A trial, not part of the game: magic drawn against magic made with effects. node tools/godot/test.mjs magic_look
var t
var T0 := 0.0
var show_: Node2D
const LAP := 1.9
const HIT := .85


class Trial extends Node2D:
	var how := 0          # 0 as now, 1 effects
	var now := 0.0
	var orb: Sprite2D
	var boom: Sprite2D
	func _pic(size: float, what: int) -> Sprite2D:
		var s := Sprite2D.new()
		var im := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
		im.fill(Color.WHITE)
		s.texture = ImageTexture.create_from_image(im)
		s.scale = Vector2(size, size) / 4
		var m := ShaderMaterial.new()
		m.shader = load("res://tests/proto_fire.gdshader")
		m.set_shader_parameter("what", what)
		m.set_shader_parameter("seed", 3.7)
		s.material = m
		add_child(s)
		return s
	func _ready() -> void:
		if how == 1:
			orb = _pic(92, 0)
			boom = _pic(210, 1)
		elif how == 2: boom = _pic(230, 2)
	func at() -> Vector2: return Vector2(-190 + 190 * minf(now / HIT, 1), 0)
	func tick(x: float) -> void:
		now = x
		var q := clampf((x - HIT) / .7, 0, 1)
		if how == 1:
			orb.visible = x < HIT
			orb.position = at() - Vector2(18, 0)
			orb.material.set_shader_parameter("t", x)
			boom.visible = x >= HIT and q < 1
			boom.material.set_shader_parameter("p", q)
		elif how == 2:
			boom.material.set_shader_parameter("t", x)
			boom.material.set_shader_parameter("p", smoothstep(0, .25, x) * (1 - smoothstep(1.5, 1.85, x)))
		queue_redraw()
	func _draw() -> void:
		var c := Color(MagicData.ELEMENTS.fire.c)
		var q := clampf((now - HIT) / .4, 0, 1)
		if how == 0:
			if now < HIT: Effects.orb(self, at(), 9, "fire", 0, now)
			elif q < 1: draw_arc(Vector2.ZERO, 85 * (.4 + .6 * q), 0, TAU, 48, Color(c, 1 - q), 4, true)
		elif how == 1:
			if now < HIT:
				draw_circle(at(), 26, Color(c, .13), true, -1, true)
				for i in 7:
					var a := fposmod(now * 1.7 + i * .143, 1.0)
					var s := (1 - a) * 5
					draw_rect(Rect2(at() + Vector2(-20 - a * 62, sin(i * 2.4 + a * 4) * 15) - Vector2(s, s) / 2, Vector2(s, s)), Color("#ffb845") if i % 2 else Color("#f0662a"))
			else:
				var f := clampf((now - HIT) / .85, 0, 1)
				draw_circle(Vector2.ZERO, 62 * minf(f * 5, 1), Color(.08, .05, .04, .42 * (1 - f)), true, -1, true)
				for i in 16:
					var way := Vector2.from_angle(i * TAU / 16 + sin(i * 5.0) * .3)
					var far := (70 + 55 * absf(sin(i * 3.3))) * (1 - pow(1 - f, 3))
					var s := (1 - f) * (6 + 3 * sin(i * 1.7))
					if f < 1: draw_set_transform(way * far, f * 6 + i); draw_rect(Rect2(-Vector2(s, s) / 2, Vector2(s, s)), Color("#ffd27a") if f < .4 else Color("#f0662a"))
				draw_set_transform(Vector2.ZERO)
		else:
			var k := smoothstep(0, .25, now) * (1 - smoothstep(1.5, 1.85, now))
			for i in 9:
				var a := now * (7 + i % 3) + i * 2.1
				var r := (40 + 9 * i) * k
				draw_set_transform(Vector2.from_angle(a) * r, a * 2)
				draw_colored_polygon([Vector2(-6, 0), Vector2(0, -3), Vector2(6, 0), Vector2(0, 3)], Color(["#6f8f3a", "#a9812f", "#8a5a2c"][i % 3], k))
			draw_set_transform(Vector2.ZERO)


func run(runner) -> void:
	t = runner
	await t.from_save("mid", "quarry", Vector2(100, 128) * 48)
	for e in Run.E: e.hp = 0
	var z: Zone = t.main.world.zone
	var best := Vector2.ZERO
	for y in range(20, 160, 4):
		for x in range(20, 165, 4):
			var p := Vector2(x, y) * 48
			if best != Vector2.ZERO and p.distance_to(Vector2(100, 128) * 48) > best.distance_to(Vector2(100, 128) * 48): continue
			var ok := true
			for i in 12:
				for d: float in [0.0, 100.0, 200.0, 300.0, 400.0]:
					if z.bad_step(p + Vector2.from_angle(i * PI / 6) * d, 24, 0, false): ok = false
			if ok: best = p
	t.player().position = best + Vector2(0, 150)
	await t.step(60)
	for e in Run.E: e.hp = 0
	await t.step(4)
	Run.fade = 0.0
	Run.banner.t = 0.0
	Run.quiet = true
	t.main.hud.hide()
	var mid: Vector2 = t.main.get_viewport().get_canvas_transform().affine_inverse() * (Vector2(t.main.get_viewport().get_visible_rect().size) / 2)
	var looks := []
	for i in 3:
		var l := Trial.new()
		l.how = i
		l.z_index = 50
		l.position = mid + Vector2([-250.0, 65.0, 300.0][i], -40)
		t.main.world.add_child(l)
		looks.append(l)
	DirAccess.make_dir_recursive_absolute("C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look")
	for i in 57:
		for l in looks: l.tick(i / 30.0)
		await t.step(2)
		var im: Image = t.main.get_viewport().get_texture().get_image()
		im.save_jpg("C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look/%02d.jpg" % i, .92)
	t.check(true, "drawn")

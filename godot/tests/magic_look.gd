extends RefCounted
## A trial, not part of the game (docs/trampas.md): magic in the world made with effects in flat tones, and what is solid drawn inside them.
## node tools/godot/test.mjs magic_look <one | two | trap>: the ten orbs in two sheets, and the trap of earth. Frames go to test/look/.
const PARTS := {"one": ["fire", "water", "earth", "wind", "lightning"], "two": ["steel", "plant", "frost", "sand", "steam"], "trap": ["trap"]}
const HIT := .5
const SET := .65          # the trap of earth: its cracks have opened
const SPRING := 1.15      # and after a jolt and a still moment, it springs
const LAP := 1.6
const TONES := {"fire": ["#fff0b8", "#ffba45", "#f0662a"], "water": ["#e4f7ff", "#3f96ea", "#1f57ac"], "earth": ["#e3c391", "#b08a57", "#6d4f31"], "wind": ["#ffffff", "#b9cbd3", "#8399a3"],
	"lightning": ["#fffbd6", "#ffe14a", "#e8a21c"], "steel": ["#f4f9ff", "#b4c5d6", "#6a7d92"], "plant": ["#d6f08c", "#5fae3a", "#2c6426"], "frost": ["#ffffff", "#a9e4ff", "#4fa9dc"],
	"sand": ["#fbe9bd", "#dcb877", "#a57f45"], "steam": ["#ffffff", "#f0d9d5", "#c9a29d"]}
const OUT := "C:/Users/Nogal/Documents/ClaudeCode/Arcanum/test/look"
var t


class Trial extends Node2D:
	var el := "fire"
	var now := 0.0
	var fly: Sprite2D
	var a_: Sprite2D
	var b_: Sprite2D
	var foe: Sprite2D
	var shade: Sprite2D
	var rock: Sprite2D
	var over: Node2D
	var ink: Array

	func pic(what: int, size: float, seed := 3.7, thick := 1.0) -> Sprite2D:
		var s := Sprite2D.new()
		var im := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
		im.fill(Color.WHITE)
		s.texture = ImageTexture.create_from_image(im)
		s.scale = Vector2(size, size) / 4
		var m := ShaderMaterial.new()
		m.shader = load("res://tests/proto_fire.gdshader")
		for k: Array in [["what", what], ["seed", seed], ["thick", thick], ["ca", ink[0]], ["cb", ink[1]], ["cc", ink[2]]]: m.set_shader_parameter(k[0], k[1])
		s.material = m
		return s

	func art(path: String, size: float) -> Sprite2D:
		var s := Sprite2D.new()
		s.texture = load(path)
		s.scale = Vector2(size, size) / s.texture.get_width()
		return s

	func _ready() -> void:
		ink = TONES["earth" if el == "trap" else el].map(func(c): return Color(c))
		shade = art("res://assets/foes/pebble-idle.webp", 179 * 48 / 128.0)
		shade.modulate = Color(0, 0, 0, .28)
		foe = art("res://assets/foes/pebble-idle.webp", 179 * 48 / 128.0)
		over = Node2D.new()
		over.draw.connect(func(): _top(over))
		match el:
			"fire": fly = pic(0, 84); a_ = pic(1, 170)
			"water": fly = pic(3, 40); a_ = pic(4, 150)
			"wind": fly = pic(2, 56); a_ = pic(6, 190)
			"sand": fly = pic(7, 44, 2.0, 1.0); a_ = pic(5, 130, 1.0, .85)
			"steam": fly = pic(7, 46, 5.0, 0.0); a_ = pic(5, 130, 6.0, .8)
			"plant": fly = art("res://assets/spells/fly-plant.png", 34)
			"earth", "steel", "frost":
				fly = art("res://assets/spells/fly-%s.png" % el, 34)
				a_ = pic(5, 100 if el == "earth" else 74, 4.0, .85 if el != "steel" else .0)
			"trap":
				a_ = pic(5, 200, 4.0, .85)
				b_ = pic(5, 150, 9.0, .8)
				rock = art("res://assets/spells/fly-earth.png", 96)
		for n in [shade, foe, a_, b_, fly, rock, over]: if n != null: add_child(n)
		if rock != null: move_child(rock, 0)
		if el == "wind": fly.material.set_shader_parameter("p", 1.0)

	func set_(n: Sprite2D, k: String, v: float) -> void:
		if n != null and n.material != null: n.material.set_shader_parameter(k, v)

	func at() -> Vector2: return Vector2(lerpf(-92, 30, minf(now / HIT, 1)), 0)

	func tick(x: float) -> void:
		now = x
		var q := (x - HIT) / (LAP - HIT)
		if el == "trap":
			_trap(x)
			return
		foe.position = Vector2(42, 0)
		if fly == null: fly = Sprite2D.new()
		fly.visible = x < HIT or (el == "steel" and x < HIT + .28)
		fly.position = at() + (Vector2((x - HIT) * 244, 0) if el == "steel" and x > HIT else Vector2.ZERO) - (Vector2(16, 0) if el == "fire" else Vector2.ZERO)
		set_(fly, "t", x)
		if el == "steel": fly.rotation = x * 26
		elif el == "earth": fly.rotation = x * 7
		elif el in ["plant", "frost"]: fly.rotation = PI / 2
		if a_ != null:
			var len: float = {"fire": .8, "water": .75, "wind": .6}.get(el, 1.0)
			var f := (x - HIT) / (LAP - HIT) / len
			a_.visible = f >= 0 and f < 1
			a_.position = Vector2(42, 0) + (Vector2(70, 0) if el == "water" else Vector2.ZERO)
			set_(a_, "p", clampf(f, 0, 1))
			set_(a_, "t", x)
		# what it does to whoever it hits
		var hit := x >= HIT
		foe.modulate = Color(2.2, 2.2, 2.2) if hit and x < HIT + .07 else Color.WHITE
		var k := 1 - pow(1 - clampf((x - HIT) / .3, 0, 1), 3) if hit else 0.0
		if el == "wind": foe.position.x += 34 * k
		elif el == "earth": foe.position.x += 14 * k
		elif el == "lightning" and hit and x < HIT + .35: foe.position += Vector2(sin(x * 190), cos(x * 150)) * 1.6
		elif el == "frost" and hit: foe.modulate = Color(.72, .92, 1.25) if x > HIT + .07 else foe.modulate
		shade.position = foe.position + Vector2(5, 6)
		queue_redraw()
		over.queue_redraw()

	func _trap(x: float) -> void:
		var up := x - SPRING
		var h := maxf(0, sin(clampf(up / .62, 0, 1) * PI)) if up > 0 else 0.0
		foe.position = Vector2(lerpf(150, 8, clampf(x / (SPRING - .06), 0, 1)), -4) if up < 0 else Vector2(8, -4).lerp(Vector2(66, 22), clampf(up / .62, 0, 1))
		foe.scale = Vector2.ONE * 48 / 128.0 * (1 + .75 * h)
		foe.rotation = clampf(up / .62, 0, 1) * TAU if up > 0 else 0.0
		foe.modulate = Color(2.2, 2.2, 2.2) if up > 0 and up < .07 else Color.WHITE
		shade.position = foe.position + Vector2(6, 7) + Vector2(34, 40) * h
		shade.scale = foe.scale * (1 - .15 * h)
		shade.rotation = foe.rotation
		var f := clampf(up / .12, 0, 1)
		rock.visible = up > 0
		rock.scale = Vector2.ONE * 100 / rock.texture.get_width() * (f * (1.18 - .18 * clampf((up - .12) / .1, 0, 1))) * (1 - clampf((up - 1.25) / .35, 0, 1) * .5)
		rock.rotation = -.3
		rock.modulate.a = 1 - clampf((up - 1.25) / .35, 0, 1)
		a_.visible = up > 0 and up < .9
		set_(a_, "p", clampf(up / .9, 0, 1))
		b_.visible = up > .62 and up < 1.3
		b_.position = foe.position
		b_.scale = Vector2.ONE * 90 / 4
		set_(b_, "p", clampf((up - .62) / .68, 0, 1))
		move_child(a_, 1)
		move_child(b_, 2)
		queue_redraw()
		over.queue_redraw()

	## Bits thrown out: they fly, shrink and fall.
	func bits(ci: Node2D, from: Vector2, f: float, n: int, reach: float, size: float, way := 0.0, wide := PI, long := 1.0, dark := true) -> void:
		if f <= 0 or f >= 1: return
		for i in n:
			var a := way + wide * (fposmod(i * .618, 1.0) * 2 - 1)
			var far := reach * (.45 + .55 * fposmod(i * .371 + .2, 1.0)) * (1 - pow(1 - f, 2.6))
			var s := size * (.55 + .45 * fposmod(i * .53, 1.0)) * (1 - f * f)
			var c: Color = ink[i % 3]
			ci.draw_set_transform(from + Vector2.from_angle(a) * far, a if long > 1 else a + f * (6 + i % 4) * (1 if i % 2 else -1))
			var pts := PackedVector2Array([Vector2(-s * long, 0), Vector2(-s * .2, -s * .75), Vector2(s * long, -s * .1), Vector2(s * .3, s * .7)])
			if dark: ci.draw_colored_polygon(PackedVector2Array(Array(pts).map(func(p): return p * (1 + 1.3 / maxf(s, .8)))), Color("#1c1016"))
			ci.draw_colored_polygon(pts, c)
		ci.draw_set_transform(Vector2.ZERO)

	func bolt(ci: Node2D, a: Vector2, b: Vector2, wide: float, seed: int) -> void:
		var pts := PackedVector2Array([a])
		var n := maxi(3, int(a.distance_to(b) / 11))
		var o := (b - a).normalized().orthogonal()
		for i in range(1, n): pts.append(a.lerp(b, float(i) / n) + o * (fposmod(sin(i * 91.7 + seed * 37.3) * 4375.5, 1.0) - .5) * 13)
		pts.append(b)
		ci.draw_polyline(pts, ink[2], wide + 3.4)
		ci.draw_polyline(pts, ink[1], wide + 1)
		ci.draw_polyline(pts, ink[0], wide * .5)

	func _draw() -> void:
		if el == "trap":
			var up := now - SPRING
			var arm := 1 - pow(1 - clampf(now / SET, 0, 1), 2.2)
			var click := maxf(0, 1 - absf(now - SET - .05) / .09)      # (it settles: one short jolt, and then nothing moves)
			var R := 70.0
			var fade := 1 - clampf((up - 1.3) / .5, 0, 1)
			if up < 0:
				# earth pushed up along the cracks, and a puff all round when it settles
				for i in 14:
					var a := i * TAU / 14 + .3
					draw_circle(Vector2.from_angle(a) * R * (.16 + .5 * fposmod(i * .618, 1.0)) * arm, (2.0 + 2.2 * fposmod(i * .37, 1.0)) * arm, ink[i % 3], true, -1, true)
				if click > 0: draw_arc(Vector2.ZERO, R * (1 + .10 * (1 - click)), 0, TAU, 64, Color(ink[0], click), 3.5 * click + .5, true)
			for i in 9:
				var a := i * TAU / 9 + sin(i * 4.1) * .25
				var L := R * (.62 + .38 * absf(sin(i * 2.3))) * arm
				var w := (1.6 + 2.0 * arm + 1.8 * click + (.8 if now > SET else 0.0)) * (1.0 if up < 0 else 1.5)
				if up > 0: L *= 1.2
				var p0 := Vector2.from_angle(a) * 3.0
				var p1 := Vector2.from_angle(a + .16) * L * .5
				var p2 := Vector2.from_angle(a - .05) * L
				var ink_ := Color(.16, .10, .06, .9 * fade)
				# a crack: a bent wedge, widest at the middle of the trap
				var way_ := PackedVector2Array()
				for j in 11: way_.append(p0.bezier_interpolate(p1, p1, p2, j / 10.0) + p2.normalized().orthogonal() * sin(j * 2.2 + i) * 1.3)
				for j in 10: draw_line(way_[j], way_[j + 1], ink_, maxf(.7, w * 1.5 * (1 - j / 10.0)), true)
			for i in 28: draw_arc(Vector2.ZERO, R, i * TAU / 28, (i + .55) * TAU / 28, 4, Color(ink[1], .8 * arm * (1 - clampf(up / .15, 0, 1))), 2, true)
			if up > 0: draw_circle(Vector2(7, 9), 47 * minf(up / .12, 1), Color(0, 0, 0, .28 * fade), true, -1, true)
			return
		var x := now - HIT
		if x < 0:
			# its shadow on the ground, and what it leaves behind
			draw_circle(at() + Vector2(4, 9), 11, Color(0, 0, 0, .16), true, -1, true)
			if el in ["earth", "steel", "plant", "frost", "water"]:
				for i in 8:
					var a := fposmod(now * 2.2 + i * .125, 1.0)
					if now * 244 < a * 60: continue
					var s := (1 - a) * (3.4 if el != "steel" else 2.2)
					var p := at() + Vector2(-12 - a * 52, sin(i * 2.4 + a * 3) * (8 + 5 * a))
					if el == "steel": draw_line(p, p - Vector2(16 * (1 - a), 0), Color(ink[0], .85), 1.6)
					elif el == "plant": draw_colored_polygon([p - Vector2(s * 1.7, 0), p - Vector2(0, s * .8), p + Vector2(s * 1.7, 0), p + Vector2(0, s * .8)], ink[i % 2])
					else: draw_circle(p, s, ink[i % 3], true, -1, true)
			return
		var f := x / (LAP - HIT)
		var c := Vector2(42, 0)
		if el == "fire": draw_circle(c, 50 * minf(f * 6, 1), Color(.08, .05, .04, .42 * (1 - f)), true, -1, true)
		if el == "frost":
			# ice that grows on the ground round it
			for i in 9:
				var a := i * TAU / 9 + .2
				var L := (24 + 10 * absf(sin(i * 3.1))) * minf(x / .12, 1)
				var w := Vector2.from_angle(a).orthogonal() * 6.5
				var al := 1 - smoothstep(.6, 1.0, f)
				draw_colored_polygon([c + w, c + Vector2.from_angle(a) * L, c - w], Color(ink[1], al * .95))
				draw_colored_polygon([c + w * .2, c + Vector2.from_angle(a) * L, c - w], Color(ink[2], al * .9))
				draw_line(c, c + Vector2.from_angle(a) * L * .9, Color(ink[0], al), 1.2, true)
		if el == "water": draw_circle(c + Vector2(38, 0), 34 * minf(x / .2, 1), Color(.10, .14, .16, .22 * (1 - f)), true, -1, true)

	func _top(ci: Node2D) -> void:
		if el == "trap":
			var up := now - SPRING
			bits(ci, Vector2.ZERO, clampf(up / .8, 0, 1), 20, 92, 8)
			bits(ci, foe.position, clampf((up - .62) / .5, 0, 1), 8, 34, 3.5)
			if up > .66 and up < 1.7: _stars(ci, foe.position + Vector2(0, -20), up)
			return
		var x := now - HIT
		var c := Vector2(42, 0)
		var f := clampf(x / .55, 0, 1)
		if el == "lightning":
			var tick_ := int(now * 24)
			if x < 0:
				var p := at()
				ci.draw_circle(p, 15, Color(ink[1], .22), true, -1, true)
				for i in 5:
					var a := i * TAU / 5 + tick_ * 1.7
					bolt(ci, p, p + Vector2.from_angle(a) * (14 + 7 * absf(sin(tick_ * 3.1 + i * 2))), 1.2, tick_ + i)
				ci.draw_circle(p, 8.5, ink[2], true, -1, true)
				ci.draw_circle(p, 7, ink[1], true, -1, true)
				ci.draw_circle(p + Vector2(1, -1), 4, ink[0], true, -1, true)
			elif x < .4:
				if x < .22:
					bolt(ci, c, c + Vector2(62, -44), 3.0, tick_)
					bolt(ci, c + Vector2(62, -44), c + Vector2(80, -36), 1.4, tick_ + 5)
				for i in 6: bolt(ci, c + Vector2.from_angle(i * 1.05 + tick_) * 8, c + Vector2.from_angle(i * 1.05 + tick_) * (26 + 8 * sin(tick_ * 2.0 + i)), 1.3, tick_ + i * 3)
				if x < .07: ci.draw_circle(c, 24, ink[0], true, -1, true)
			bits(ci, c, f, 10, 48, 2.6, 0, PI, 1.0, false)
			return
		if x < 0:
			if el == "fire":
				for i in 7:
					var a := fposmod(now * 1.7 + i * .143, 1.0)
					var s := (1 - a) * 5
					if now * 244 > a * 60: ci.draw_rect(Rect2(at() + Vector2(-20 - a * 62, sin(i * 2.4 + a * 4) * 13) - Vector2(s, s) / 2, Vector2(s, s)), ink[1 + i % 2])
			return
		match el:
			"fire": bits(ci, c, clampf(x / .75, 0, 1), 16, 92, 4.5, 0, PI, 1.0, false)
			"water":
				for i in 12:
					var g := clampf(x / .6, 0, 1)
					if g >= 1: break
					var a := .75 * (fposmod(i * .618, 1.0) * 2 - 1)
					var p := c + Vector2.from_angle(a) * (50 + 85 * fposmod(i * .371, 1.0)) * (1 - pow(1 - g, 2.2))
					ci.draw_circle(p, (5 - 1.6 * (i % 3)) * (1 - g * g), ink[2], true, -1, true)
					ci.draw_circle(p + Vector2(.6, -.8), (3.6 - 1.2 * (i % 3)) * (1 - g * g), ink[i % 2], true, -1, true)
			"earth": bits(ci, c, f, 13, 62, 7)
			"steel":
				bits(ci, c, clampf(x / .3, 0, 1), 9, 58, 3.4, 0, .9, 3.0, false)
				if x < .13: ci.draw_colored_polygon([c + Vector2(-30, 9), c + Vector2(0, -4), c + Vector2(44, -12), c + Vector2(4, 4)], ink[0])
			"frost": bits(ci, c, f, 14, 54, 6)
			"wind": bits(ci, c + Vector2(10, 0), clampf(x / .7, 0, 1), 9, 95, 3.6)
			"sand": bits(ci, c, clampf(x / .7, 0, 1), 26, 64, 2.2, 0, PI, 1.0, false)
			"plant":
				bits(ci, c, f, 9, 50, 5.5, 0, PI, 1.5)
				# roots that come up and close over it
				var g := minf(x / .16, 1)
				var al := 1 - smoothstep(.75, .95, f if x < .55 else (x - .55) / .55 + .3)
				for i in 6:
					var a := i * TAU / 6 + .3
					var pts := PackedVector2Array()
					for j in 9:
						var u := j / 8.0 * g
						pts.append(c + Vector2.from_angle(a + u * 1.5) * lerpf(31, 7, u) + Vector2(0, -5 * sin(u * PI)))
					# thick where they leave the ground, thin at the tip
					for q: Array in [[Color("#1c1016"), 2.4, 0.0], [ink[2], 0.0, 0.0], [ink[1], -2.0, -1.0]]:
						for j in 8: ci.draw_line(pts[j] + Vector2(0, q[2]), pts[j + 1] + Vector2(0, q[2]), Color(q[0], al), maxf(.6, lerpf(5.6, 1.6, j / 7.0) + q[1]), true)
						if q[2] == 0: ci.draw_circle(pts[0], lerpf(2.8, 3.8, float(q[1] > 0)), Color(q[0], al), true, -1, true)

	func _stars(ci: Node2D, p: Vector2, x: float) -> void:
		for i in 3:
			var a := x * 5 + i * TAU / 3
			var q := p + Vector2(cos(a) * 15, sin(a) * 5)
			ci.draw_colored_polygon([q + Vector2(0, -4), q + Vector2(1.4, 0), q + Vector2(0, 4), q + Vector2(-1.4, 0)], Color("#ffe58a"))
			ci.draw_colored_polygon([q + Vector2(-4, 0), q + Vector2(0, -1.4), q + Vector2(4, 0), q + Vector2(0, 1.4)], Color("#ffe58a"))


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return PARTS.has(a))
	var part: String = only[0] if only else "one"
	await t.from_save("mid", "quarry", Vector2(100, 128) * 48)
	for e in Run.E: e.hp = 0
	var z: Zone = t.main.world.zone
	var best := Vector2.ZERO
	for y in range(20, 160, 4):
		for x in range(20, 165, 4):
			var p := Vector2(x, y) * 48
			if best != Vector2.ZERO and p.distance_to(Vector2(100, 128) * 48) > best.distance_to(Vector2(100, 128) * 48): continue
			var ok := true
			for i in 12: for d: float in [0.0, 100.0, 200.0, 300.0]: if z.bad_step(p + Vector2.from_angle(i * PI / 6) * d, 24, 0, false): ok = false
			if ok: best = p
	t.player().position = best + (Vector2(-105, 20) if part == "trap" else Vector2(0, 600))
	t.main.world.camera.zoom = Vector2.ONE * 1.6
	await t.step(60)
	for e in Run.E: e.hp = 0
	await t.step(4)
	Run.fade = 0.0
	Run.banner.t = 0.0
	Run.quiet = true
	t.main.hud.hide()
	var cam: Camera2D = t.main.world.camera
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	t.main.world.set_process(false)
	t.main.world.set_physics_process(false)
	cam.global_position = best
	cam.reset_smoothing()
	await t.step(6)
	var all := []
	for i in PARTS[part].size():
		var l := Trial.new()
		l.el = PARTS[part][i]
		l.z_index = 50
		l.position = best + (Vector2.ZERO if part == "trap" else Vector2([-195.0, 0.0, 195.0, -100.0, 100.0][i], -85.0 if i < 3 else 85.0))
		t.main.world.add_child(l)
		all.append(l)
	DirAccess.make_dir_recursive_absolute(OUT)
	var n := 92 if part == "trap" else 48
	for i in n:
		for l in all: l.tick(i / 30.0)
		await t.step(2)
		t.main.get_viewport().get_texture().get_image().save_jpg("%s/%s%02d.jpg" % [OUT, part, i], .92)
	t.check(true, "%s drawn at %s" % [part, t.main.get_viewport().get_canvas_transform()])

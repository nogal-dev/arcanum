extends RefCounted
## v0.49 checks against the browser version's numbers (game.ts at 60 frames a second):
## walking 190 units/s, running 266, the dash adding about 136 units, its 1.2 s cooldown, TALL and LOW blocking walking,
## sliding on ice, the same walk on a controller stick, saving and continuing, and screenshots of the HUD.

var t


func run(runner) -> void:
	t = runner
	await t.new_game("quarry")
	await t.shot("v049-quarry.png")
	var P: Player = t.player()

	# Somewhere open to walk in: 330 units of free ground to the right, near the spawn.
	var start := _open_row(P.position)
	t.check(start != Vector2.ZERO, "found open ground near the spawn: %s" % start)

	# These checks are about moving, not fighting: without this, a creature from the nearest pack sometimes walked
	# up and hit you during the half-tilt walk, the last one (it came out 49.62 instead of 63.33).
	for e in Run.E: e.queue_free()
	Run.E.clear()
	await t.step(1)

	# walking: one second to the right
	await _walk("move_right", 60)
	t.near(P.position.x - start.x, 190.0, 4.0, "walk 1 s")

	# running: one second
	t.teleport(start)
	t.press("run")
	await _walk("move_right", 60)
	t.release("run")
	t.near(P.position.x - start.x, 266.0, 5.0, "run 1 s")

	# the dash: the same walk with a dash on the first frame goes about 136 units further
	t.teleport(start)
	P.dash_cd = 0
	t.press("dash")
	t.press("move_right")
	await t.step(1)
	t.release("dash")
	await t.step(59)
	t.release("move_right")
	# 15 units a frame, fading by exp(-7/60) each frame, over 59 frames
	var q := exp(-7.0 / 60)
	t.near(P.position.x - start.x, 190.0 + 15 * (1 - pow(q, 59)) / (1 - q), 5.0, "walk + dash 1 s")

	# dash cooldown: holding dash for 3 s dashes at 0, 1.2 and 2.4 s
	t.teleport(start)
	P.dash_cd = 0
	var dashes := 0
	t.press("dash")
	for i in 180:
		t.press("move_right" if i % 40 < 20 else "move_left")
		t.release("move_left" if i % 40 < 20 else "move_right")
		var before := P.dash_cd
		await t.step(1)
		if P.dash_cd > before: dashes += 1
	t.release_all()
	t.check(dashes == 3, "dashes in 3 s of holding: %d (want 3)" % dashes)

	# TALL and LOW solids block walking
	for kind in [Zone.TALL, Zone.LOW]:
		var spot = _wall_spot(kind)
		if spot == null:
			t.check(false, "found a %s solid with room to its left" % ["TALL", "LOW"][kind])
			continue
		t.teleport(spot.from)
		await _walk("move_right", 90)
		t.near(P.position.x, spot.wall - P.r, 1.5, "%s %s stops you at its edge" % [["TALL", "LOW"][kind], spot.what])

	# a controller: the stick walks at the same speed (full tilt), and half tilt walks at half speed
	t.use_device(Controls.Device.PAD)
	t.teleport(start)
	await _walk("move_right", 60, 1.0)
	t.near(P.position.x - start.x, 190.0, 4.0, "stick walk 1 s")
	t.teleport(start)
	await _walk("move_right", 60, .5)
	# Godot rescales past the deadzone (0.25): half tilt is (0.5 - 0.25) / 0.75 of full speed
	t.near(P.position.x - start.x, 190.0 / 3, 4.0, "stick at half tilt 1 s (deadzone rescaled)")
	t.use_device(Controls.Device.KEYBOARD)

	# ice (Rimewater): after letting go you keep sliding
	await t.new_game("rime")
	P = t.player()
	var ice = _ice_spot()
	t.check(ice != null, "found open ice in Rimewater")
	if ice != null:
		t.teleport(ice)
		await _walk("move_right", 40)
		var at := P.position
		await t.step(20)
		t.check(P.position.distance_to(at) > 20, "on ice you slide on after letting go: %.0f units" % P.position.distance_to(at))

	# saving and continuing
	await t.new_game("quarry")
	P = t.player()
	t.teleport(start + Vector2(40, 0))
	await t.step(2)
	Save.save()
	var where := P.position
	Save.load_slot(3)
	t.main.world.begin()
	await t.step(2)
	t.near(t.player().position.distance_to(where), 0, 1.0, "continue puts you where you saved")

	# screenshots: the hub with the HUD and a notification, a race and robe change, the title, and Spanish
	await t.new_game("hub")
	Run.toast("A notification, to see how they look.")
	P = t.player()
	P.hp = P.max * .62
	P.mana = P.max_mana * .4
	await t.step(30)
	await t.shot("v049-hub.png")
	Save.d.race = "orc"
	Save.d.robe = "teal"
	P.refresh_look()
	Run.gem_el = "fire"
	await t.step(5)
	await t.shot("v049-orc.png")
	TranslationServer.set_locale("es")
	t.main.to_title()
	await t.step(5)
	await t.shot("v049-title-es.png")
	TranslationServer.set_locale("en")
	await t.step(2)


## Hold a direction for n frames (strength for a stick), then let go.
func _walk(action: String, n: int, strength := 1.0) -> void:
	# Pressed again every frame: Godot lets go of every input when its window loses focus, which happens when
	# the owner uses the computer while a test runs.
	for i in n:
		t.press(action, strength)
		await t.step(1)
	t.release(action)


## A solid of this kind whose left edge has 150 units of open ground before it, at its middle height.
func _wall_spot(kind: int) -> Variant:
	var z: Zone = t.main.world.zone
	for r in z.map.rects:
		if int(r[4]) != kind or r[3] < 60: continue
		var y: float = r[1] + r[3] / 2.0
		var from := Vector2(r[0] - 150, y)
		if from.x < 40 or _blocked(z, from, 12) or _blocked_line(z, from, Vector2(r[0] - 14, y)): continue
		return {"from": from, "wall": float(r[0]), "what": "rectangle"}
	# or a round one (a boulder, a tree): walk at its centre from the left
	for c in z.map.circles:
		if int(c[3]) != kind or c[2] < 14: continue
		var from := Vector2(c[0] - c[2] - 150, c[1])
		if from.x < 40 or _blocked(z, from, 12) or _blocked_line(z, from, Vector2(c[0] - c[2] - 14, c[1])): continue
		return {"from": from, "wall": float(c[0] - c[2]), "what": "circle"}
	return null


func _open_row(near: Vector2) -> Vector2:
	var z: Zone = t.main.world.zone
	for d in range(0, 1500, 48):
		for a in 16:
			var p := near + Vector2.from_angle(a * TAU / 16) * d
			if p.x > 60 and p.y > 60 and p.x < z.size.x - 400 and p.y < z.size.y - 60 and not _blocked_line(z, p, p + Vector2(330, 0)): return p
			if d == 0: break
	return Vector2.ZERO


func _ice_spot() -> Variant:
	var z: Zone = t.main.world.zone
	if z.id == "rime": return Vector2(100, 90) * 48      # (its lake is one outline since v0.154)
	for r in z.map.rects:
		if int(r[4]) != Zone.ICE or r[2] < 260 or r[3] < 60: continue
		var p := Vector2(r[0] + 30, r[1] + r[3] / 2.0)
		if not _blocked_line(z, p, p + Vector2(200, 0)): return p
	return null


func _blocked(z: Zone, p: Vector2, r: float) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = r
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = Zone.L_WALK
	return not z.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


func _blocked_line(z: Zone, a: Vector2, b: Vector2) -> bool:
	for i in 11:
		if _blocked(z, a.lerp(b, i / 10.0), 13): return true
	return false

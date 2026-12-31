extends "res://tests/stone.gd"
## The marsh's three creatures in their own art (v0.161): node tools/godot/test.mjs mire <part>


func run(runner) -> void:
	t = runner
	var parts := ["row", "wisp", "archer", "snap", "maw", "out", "water", "film"]
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in parts)
	for part in parts:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _row() -> void:
	await _start()
	var row := []
	for i in 3: row.append(_foe(["wisp", "lurker", "archer"][i], Vector2(-110 + i * 110, -100)))
	for i in 3: row.append(_foe(["wisp", "lurker", "archer"][i], Vector2(-110 + i * 110, 110), "elite"))
	for e in row:
		e.sp = 0
		e.cd = 99.0
	row[4].stun = 9.0
	row[5].frozen = 9.0
	await t.step(8)
	await t.shot("mire-row.png")
	Hits.show = true
	await t.step(3)
	await t.shot("mire-hits.png")
	Hits.show = false
	for e in row: t.check(not e.hits.is_empty() and e.hits_out > e.r and e.hits_out < 48, "%s %s is hit in what is seen of it (%.0f for %.0f)" % [e.def.id, e.tier, e.hits_out, e.r])
	for e in row.slice(0, 3):
		for i in 8:
			var d := Vector2.from_angle(i * PI / 4) * 44
			t.check(not Hits.touch(e, e.position.x + d.x, e.position.y + d.y, 4), "%s isn't where it isn't (%d)" % [e.def.id, i])


## It swings the light back and throws it, and from out of reach it doesn't.
func _wisp() -> void:
	await _start()
	var e := _foe("wisp", Vector2(190, 0))
	e.aggro = true
	e.sp = 0
	e.cd = .9
	var seen := {}
	var shot := false
	var hp: float = t.player().hp
	for i in 140:
		await t.step(1)
		var p := StoneArt.pose(e)
		if not seen.has(p):
			seen[p] = true
			if p in ["wind", "loose", "fill"]: await t.shot("mire-%s.png" % p)
		if not shot and not Run.PR.is_empty():
			shot = true
			t.check(Run.PR[0].get("look", "") == "light" and Run.PR[0].el == "wind", "what flies is its light, and it is of wind")
			t.check(seen.has("pull") and seen.has("wind") and seen.has("fling"), "after swinging it back %s" % [seen.keys()])
	t.check(shot and seen.has("loose") and seen.has("fill"), "the lantern goes dark and fills again")
	t.check(t.player().hp < hp, "and it hits whoever stands still")
	e.position = t.player().position + Vector2(430, 0)
	e.cd = .1
	Run.PR.clear()
	await t.step(30)
	t.check(Run.PR.is_empty() and not StoneArt.winding(e), "too far, it only swings")


func _archer() -> void:
	await _start()
	var e := _foe("archer", Vector2(180, -30))
	e.aggro = true
	e.sp = 0
	e.cd = .1
	var seen := []
	var hp: float = t.player().hp
	var flew := -1
	var hit := -1
	var gone := 0.0
	for i in 130:
		await t.step(1)
		for f in Run.FX:
			if f.type == "arrow" and f.life - f.t >= f.from:
				if flew < 0: flew = i
				gone = 34 + (f.life - f.t - f.from) * MarshArt.ARROW_SPEED
				if hit > 0 and i - hit in [2, 12, 26]: await t.shot("mire-arrow-%02d.png" % (i - flew))
		if hit < 0 and t.player().hp < hp:
			hit = i
			e.cd = 99.0      # (one shot is enough)
			t.check(absf(gone - e.position.distance_to(t.player().position)) < 60, "it hits you as the arrow gets to you (%.0f of %.0f)" % [gone, e.position.distance_to(t.player().position)])
		var p := StoneArt.pose(e)
		if not seen.has(p):
			seen.append(p)
			await t.shot("mire-bow-%s.png" % p)
	t.check(seen == ["idle", "reach", "draw", "attack", "loose"], "she lifts it, nocks, draws and lets go %s" % [seen])
	t.check(flew > 0 and flew < hit, "the arrow leaves the bow before it hits you (%d, %d)" % [flew, hit])
	e.cd = 99.0
	await t.step(70)
	t.check(not Run.FX.any(func(f): return f.type == "arrow"), "and it doesn't stay for ever")
	t.check(t.player().hp < hp, "and it hits whoever stays on the line")


## On your shield it breaks.
func _snap() -> void:
	await _start()
	var e := _foe("archer", Vector2(200, 0))
	e.aggro = true
	e.sp = 0
	e.cd = .05
	var hp: float = t.player().hp
	var broke := false
	Shields.raise(Run.shield)
	for i in 75:
		Run.shield.merge({"t": .5, "age": 1.0, "ang": 0.0, "el": "earth", "mods": {}, "base": 0.0, "dmg": 0.0, "k": 1.0}, true)
		await t.step(1)
		if not broke and Run.FX.any(func(f): return f.type == "arrow" and f.tr.get("snapped", false)):
			broke = true
			await t.shot("mire-snap.png")
	t.check(broke and t.player().hp >= hp, "it breaks on your shield")


func _lurker(off: Vector2) -> Enemy:
	var e := _foe("lurker", off)
	e.aggro = true
	e.cd = .05
	for i in 30:
		if not Run.TR.is_empty(): break
		await t.step(1)
	e.cd = 99.0
	return e


## The mouth in the ground: it opens, shuts at 1.1 seconds, lets go and the ground closes over it; the plant doesn't take a step meanwhile.
func _maw() -> void:
	await _start()
	var e := await _lurker(Vector2(230, 0))
	t.check(Run.TR.size() == 1 and Run.TR[0].look == "maw", "a mouth opens under you")
	var hp: float = t.player().hp
	var at := e.position
	var began := Run.time
	var bit := -1.0
	var moved := 0.0
	var had := false
	var marks := [.3, .5, .8, 1.0, 1.15, 1.6, 2.1, 2.6, 3.6]
	while Run.time - began < 4.5:
		await t.step(1)
		var now := Run.time - began
		if now < 1.05: moved = maxf(moved, e.position.distance_to(at))
		if Run.FX.any(func(f): return f.type == "maw" and f.tr.get("got", false)): had = true
		if bit < 0 and t.player().hp < hp: bit = now
		if not marks.is_empty() and now >= marks[0]: await t.shot("mire-maw-%02d.png" % int(marks.pop_front() * 10))
	t.check(absf(bit - 1.1) < .06, "it bites at 1.1 s (%.2f)" % bit)
	t.check(had, "it has you in its teeth")
	t.check(t.main.world.find_child("Over", true, false).z_index > t.player().z_index, "its teeth go over you")
	t.check(moved < 2, "the plant stays where it is while it attacks (%.1f)" % moved)
	t.check(not Run.FX.any(func(f): return f.type == "maw"), "and the ground is whole again")


## A dash out of it as it closes is enough.
func _out() -> void:
	await _start()
	await _lurker(Vector2(230, 0))
	var hp: float = t.player().hp
	await t.step(38)
	Input.action_press("move_up")
	await t.step(1)
	t.tap("dash")
	await t.step(20)
	await t.shot("mire-out.png")
	await t.step(30)
	Input.action_release("move_up")
	t.check(t.player().hp >= hp, "a dash gets you out")


## In the marsh's water no earth closes over it.
func _water() -> void:
	await t.from_save("mid", "marsh")
	await t.step(20)
	var z: Zone = t.main.world.zone
	var at := Vector2.ZERO
	for y in range(10, 186, 2):
		for x in range(10, 206, 2):
			var p := Vector2(x, y) * 48
			var d := Tide.depth(z, p)
			if at == Vector2.ZERO and d > TideData.WADE and d < TideData.DEEP: at = p
	t.check(at != Vector2.ZERO, "shallow water (%s)" % [at / 48])
	t.player().position = at
	await t.step(30)
	for e in Run.E: e.hp = 0
	var e := await _lurker(Vector2(160, 0))
	t.check(Run.FX.any(func(f): return f.type == "maw" and f.wet), "it opens in the water")
	await t.step(54)
	await t.shot("mire-wet-1.png")
	await t.step(20)
	await t.shot("mire-wet-2.png")
	await t.step(60)
	await t.shot("mire-wet-3.png")


## All three at work, frame by frame (only pictures, for a film: test/film161).
func _film() -> void:
	if not OS.get_cmdline_user_args().has("film"): return
	await _start()
	t.main.hud.hide()
	var n := 0
	for id in (["archer"] if OS.get_cmdline_user_args().has("bow") else ["lurker", "wisp", "archer"]):
		var e := _foe(id, Vector2(150, -30) if id != "archer" else Vector2(260, -70))
		e.aggro = true
		e.sp = 0 if id != "lurker" else e.sp
		e.cd = .7
		for i in (290 if id == "lurker" else 190):
			t.player().hp = 100
			await t.step(1)
			if i == 60: e.cd = maxf(e.cd, .8)
			if i % 2 == 0:
				var im: Image = t.main.get_viewport().get_texture().get_image()
				var c := im.get_size() / 2
				im.get_region(Rect2i(c.x - 230, c.y - 230, 620, 460)).save_jpg("res://../test/film161/%04d.jpg" % n, .9)
				n += 1
		e.hp = 0
		await t.step(4)

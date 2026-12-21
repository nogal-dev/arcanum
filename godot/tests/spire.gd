extends RefCounted
## v0.71: the Sky Spire of our own. The hall's puzzle (a vane sends a gust into the mill, and the grille over the shaft
## opens), wind magic turning a mill, riding the current up, falling off an arch, the gallery's two mills, the waystone.
## Run one part alone: node tools/godot/test.mjs spire <part>

const PARTS := ["hall", "magic", "ride", "fall", "gallery", "waystone", "look"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	main.world.test_input = {}


func _at(zone: String, p: Vector2, spire := {}) -> void:
	await t.from_save("late", zone, p, {"spire": spire.duplicate(true)})
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	await t.step(2)


## Wind the clock to the moment the floor's gust number k blows.
func _gust(k: int) -> void:
	Spire.w.t = k * (SpireData.WARN + SpireData.BLOW + SpireData.GAP) + SpireData.WARN + .05


func _hall() -> void:
	await _at("spire1", Vector2(2016, 2700))
	t.check(not Spire.is_open(1), "the grille over the shaft is closed")
	_gust(4)
	await t.step(30)
	t.check(not Spire.is_open(1), "the vane pointing the wrong way sends the gust elsewhere")
	for i in 2: Spire.turn_vane(0)
	t.check(Spire.vane_dir(1, 0) == 2, "turn the vane twice: it points south, at the mill")
	_gust(4)
	await t.step(30)
	t.check(Spire.w.mills[0].spin > 0, "the gust, sent on by the vane, turns the mill")
	t.check(Spire.is_open(1), "and the grille slides open")
	await t.shot("v071-hall.png")


func _magic() -> void:
	await _at("spire1", Vector2(2300, 2131))
	Spire.w.t = SpireData.WARN + SpireData.BLOW + .1  # between gusts
	var P: Player = main.world.player
	var m: Enemy = Spire.w.mills[0].e
	Save.d.slots[0] = {"el": "fire", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	Spells.cast_slot(0, m.x, m.y)
	await t.step(40)
	t.check(Spire.w.mills[0].spin <= 0, "fire does nothing to a mill")
	Save.d.slots[0] = {"el": "wind", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	P.mana = P.max_mana
	Spells.cast_slot(0, m.x, m.y)
	await t.step(40)
	t.check(Spire.w.mills[0].spin > 0, "a wind ball turns it straight away")
	t.check(Spire.is_open(1), "which opens the grille too")


func _ride() -> void:
	await _at("spire1", SpireData.C + Vector2(0, 40), {"open": [1]})
	main.world.test_input = {"move": Vector2.ZERO}
	await t.step(int(SpireData.RISE * 60) + 20)
	t.check(main.world.zone.id == "spire2", "standing still in the open shaft, the current lifts you to the gallery")
	t.check(main.world.player.position.distance_to(SpireData.C) < 10, "arriving in the middle")
	await t.step(int(SpireData.PAUSE * 60) + 30)
	t.check(main.world.zone.id == "spire2", "the gallery's grille is still shut: you stay")
	Save.d.spire.open.append(2)
	await t.step(int(SpireData.RISE * 60) + 20)
	t.check(main.world.zone.id == SpireData.ABOVE.zone, "with it open, on up to the floor above")
	main.world.test_input = {}


func _fall() -> void:
	await _at("spire2", SpireData.C + Spire.dirv(90) * 20.5 * SpireData.T)
	var P: Player = main.world.player
	var hp := P.hp
	main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(10)
	t.check(main.world.zone.id == "spire2", "at the arch's edge you stop")
	await t.step(60)
	t.check(main.world.zone.id == "spire1", "pushing on, you fall to the hall below")
	t.check(P.hp < hp, "and the fall hurts")
	main.world.test_input = {}
	# a creature blown off an edge falls too, a flyer never does
	await _at("spire2", SpireData.C + Vector2(0, -15 * SpireData.T))
	var g: Enemy = main.world.add_creature(Enemy.make("galecaller", SpireData.C + Spire.dirv(270) * 21 * SpireData.T, 5, "normal"))
	var z: Enemy = main.world.add_creature(Enemy.make("zephyr", SpireData.C + Spire.dirv(270) * 21 * SpireData.T + Vector2(60, 0), 5, "normal"))
	g.ky = -900
	z.ky = -900
	await t.step(40)
	t.check(g.hp <= 0, "a galecaller thrown off the arch falls")
	t.check(z.hp > 0, "a zephyr flies")


func _gallery() -> void:
	await _at("spire2", Vector2(2016, 2300))
	var P: Player = main.world.player
	P.iframes = 99
	t.check(Spire.near_vane(main.world.zone, Spire.at(SpireData.FLOORS[2].vanes[1].at)) == 1, "the turret's vane, out across the bridge")
	for i in 4: Spire.turn_vane(0)  # 2 -> 6: points north... west is 4
	Save.d.spire.vanes["2:0"] = 4
	Save.d.spire.vanes["2:1"] = 6
	_gust(5)
	await t.step(20)
	t.check(Spire.w.mills[0].spin > 0, "the ring's mill turns with the gust from the north-east arch")
	t.check(not Spire.is_open(2), "one mill is not enough")
	_gust(6)
	await t.step(20)
	t.check(Spire.w.mills[1].spin > 0 and Spire.is_open(2), "the turret's gust comes next: both turn, and the grille opens")
	await t.shot("v071-gallery.png")


func _waystone() -> void:
	await _at("spire1", Spire.at(SpireData.FLOORS[1].waystone) + Vector2(0, 40))
	await t.step(3)
	t.check(Save.d.spire.way.get("zone", "") == "spire1", "you wake the hall's waystone by passing it")
	await t.from_save("late", "spire2", Vector2(2016, 2300), {"spire": Save.d.spire.duplicate(true)})
	main.world.player.hp = -100
	await t.step(200)
	t.check(main.world.zone.id == "spire1" and main.world.player.position.distance_to(Spire.at(SpireData.FLOORS[1].waystone)) < 120, "falling in a fight up here, you come back at it")


func _look() -> void:
	await t.from_save("late", "spire1", Vector2(2016, 3700), {})
	await t.step(60)
	await t.shot("v071-courtyard.png")
	await t.from_save("late", "spire2", Vector2(2016 + 21 * 48, 2016 + 4 * 48), {})
	await t.step(60)
	await t.shot("v071-bridge.png")
	# from far above, both floors whole
	for f in [1, 2]:
		await t.from_save("late", "spire%d" % f, SpireData.C + Vector2(0, 300), {"spire": {"open": [1] if f == 1 else []}})
		var cam: Camera2D = main.world.camera
		cam.zoom = Vector2.ONE * .19
		cam.limit_left = -100000
		cam.limit_top = -100000
		cam.limit_right = 100000
		cam.limit_bottom = 100000
		main.world.player.position = SpireData.C + Vector2(300 if f == 2 else 0, 300)
		cam.reset_smoothing()
		Spire.w.t = 4 * (SpireData.WARN + SpireData.BLOW + SpireData.GAP) + SpireData.WARN + .3 if f == 1 else 5 * (SpireData.WARN + SpireData.BLOW + SpireData.GAP) + SpireData.WARN + .3
		await t.step(30)
		await t.shot("v071-floor%d.png" % f)
		cam.zoom = Vector2.ONE

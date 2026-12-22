extends RefCounted
## v0.71: the Sky Spire of our own. The hall's puzzle (a vane sends a gust into the mill, and the grille over the shaft
## opens), wind magic turning a mill, riding the current up, falling off an arch, the gallery's two mills, the waystone.
## Run one part alone: node tools/godot/test.mjs spire <part>

const PARTS := ["hall", "magic", "ride", "fall", "gallery", "heavy", "waystone", "drawbridge", "rod", "belfry", "summit", "look"]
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
	await _at("spire1", Vector2(2400, 3084))
	t.check(not Spire.is_open(1), "the grille over the shaft is closed")
	_gust(4)
	await t.step(30)
	t.check(not Spire.is_open(1), "the vane pointing the wrong way sends the gust elsewhere")
	for i in 2: Spire.turn_vane(0)
	t.check(Spire.vane_dir(1, 0) == 2, "turn the vane twice: it points south, at the mill")
	_gust(4)
	await t.step(30)
	t.check(Spire.turning(Spire.w.mills[0]), "the gust, sent on by the vane, turns the mill")
	t.check(Spire.is_open(1), "and the grille slides open")
	await t.shot("v071-hall.png")


func _magic() -> void:
	await _at("spire1", Vector2(2684, 2515))
	Spire.w.t = SpireData.WARN + SpireData.BLOW + .1  # between gusts
	var P: Player = main.world.player
	var m: Enemy = Spire.w.mills[0].e
	Save.d.slots[0] = {"el": "fire", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	Spells.cast_slot(0, m.x, m.y)
	await t.step(40)
	t.check(Spire.w.mills[0].c <= 0, "fire does nothing to a mill")
	Save.d.slots[0] = {"el": "wind", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	P.mana = P.max_mana
	Spells.cast_slot(0, m.x, m.y)
	await t.step(40)
	t.check(Spire.w.mills[0].c > 0, "a wind ball turns it straight away (a light mill)")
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
	t.check(main.world.zone.id == "spire3", "with it open, on up to the bridge")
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
	await _at("spire2", Vector2(2400, 2684))
	var P: Player = main.world.player
	P.iframes = 99
	t.check(Spire.near_vane(main.world.zone, Spire.at(SpireData.FLOORS[2].vanes[1].at)) == 1, "the turret's vane, out across the bridge")
	for i in 4: Spire.turn_vane(0)  # 2 -> 6: points north... west is 4
	Save.d.spire.vanes["2:0"] = 4
	Save.d.spire.vanes["2:1"] = 6
	_gust(5)
	await t.step(20)
	t.check(Spire.turning(Spire.w.mills[0]), "the ring's mill turns with the gust from the north-east arch")
	t.check(not Spire.is_open(2), "one mill is not enough")
	_gust(6)
	await t.step(20)
	t.check(Spire.turning(Spire.w.mills[1]) and Spire.is_open(2), "the turret's gust comes next: both turn, and the grille opens")
	await t.shot("v071-gallery.png")


## v0.71.2: heavy mills. A wind ball moves one a turn and it stops; a held form for a few seconds keeps it going.
func _heavy() -> void:
	await _at("spire2", SpireData.C + Vector2(0, 200))
	Spire.w.t = SpireData.WARN + SpireData.BLOW + .1
	Save.d.spire.vanes["2:0"] = 0  # the vanes send the gusts nowhere useful
	Save.d.spire.vanes["2:1"] = 0
	var P: Player = main.world.player
	var m0: Dictionary = Spire.w.mills[0]
	var e: Enemy = m0.e
	P.position = e.position + Vector2(0, 160)
	Save.d.slots[0] = {"el": "wind", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	P.mana = P.max_mana
	Spells.cast_slot(0, e.x, e.y)
	await _calm(30)
	t.check(m0.c > 0 and not Spire.turning(m0), "a wind ball moves a heavy mill, but not enough to work it")
	await _calm(100)
	t.check(m0.c <= 0, "and it runs down and stops")
	# a held form: wind poured into it for a few seconds
	for i in 260:
		Spire.mill_hit(e, "wind", "channel")
		await _calm(1)
	t.check(Spire.turning(m0), "held wind for a few seconds works a heavy mill")
	t.check(not Spire.is_open(2), "one of two is still not enough")
	# the gust for the other, as the puzzle would
	Spire.w.mills[1].c = SpireData.MOMENTUM_MAX
	await t.step(2)
	t.check(Spire.is_open(2), "magic for one, the gust for the other: the grille opens")


## Steps with the gusts held between blows, so only magic moves the mills.
func _calm(n: int) -> void:
	for i in n:
		Spire.w.t = SpireData.WARN + SpireData.BLOW + .1
		await t.step(1)


func _waystone() -> void:
	await _at("spire1", Spire.at(SpireData.FLOORS[1].waystone) + Vector2(0, 40))
	await t.step(3)
	t.check(Save.d.spire.way.get("zone", "") == "spire1", "you wake the hall's waystone by passing it")
	await t.from_save("late", "spire2", Vector2(2400, 2684), {"spire": Save.d.spire.duplicate(true)})
	main.world.player.hp = -100
	await t.step(200)
	t.check(main.world.zone.id == "spire1" and main.world.player.position.distance_to(Spire.at(SpireData.FLOORS[1].waystone)) < 120, "falling in a fight up here, you come back at it")


## v0.72: the bridge. The drawbridge's mill lowers the span for good; the twin tower's mill opens the grille.
func _drawbridge() -> void:
	await _at("spire3", SpireData.C + Vector2(0, 200))
	var zone: Zone = main.world.zone
	var mid := Spire.at(SpireData.FLOORS[3].draws[0].at)
	t.check(not Spire.ground(zone, mid), "the drawbridge is up: open air where it would lie")
	Save.d.spire.vanes["3:0"] = 4
	_gust(4)
	await t.step(30)
	t.check(Spire.lowered(3, 0) and Spire.ground(zone, mid), "the gust from the north-east arch, sent west by the vane, turns the mill: the drawbridge comes down")
	t.check(not Spire.is_open(3), "that mill only lowers the drawbridge")
	Save.d.spire.vanes["3:1"] = 0
	_gust(5)
	await t.step(30)
	t.check(Spire.is_open(3), "in the twin tower, the gust sent east turns its mill: the grille over the shaft opens")
	# with it raised, the bridge ends in the air
	await _at("spire3", mid + Vector2(0, 90))
	main.world.test_input = {"move": Vector2.UP}
	await t.step(40)
	main.world.test_input = {}
	t.check(main.world.zone.id == "spire1", "walking on off the end of a raised drawbridge: down to the foot of the tower")


## The lightning rod opens the hidden room, where the Step rune's chest waits.
func _rod() -> void:
	await _at("spire3", Spire.at([-4.0, -38.0]), {"draws": ["3:0"]})
	var zone: Zone = main.world.zone
	var door := Spire.at(SpireData.FLOORS[3].doors[0].at)
	var P: Player = main.world.player
	t.check(Spire.gate(zone, door + Vector2(40, 0), Vector2(-300, 0), .1, P.r, false).x == 0, "the hidden door is a wall")
	Save.d.slots[0] = {"el": "wind", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	P.mana = P.max_mana
	var rod := Spire.at(SpireData.FLOORS[3].rod.at)
	Spells.cast_slot(0, rod.x, rod.y)
	await t.step(40)
	t.check(not Spire.door_open(3, 0), "wind does nothing to the rod")
	var seen := false
	for i in 220:
		seen = seen or Run.cfx.motes.any(func(m): return m.el == "lightning")
		if seen: break
		await t.step(1)
	t.check(seen, "near it, sparks climb the rod now and then")
	await t.step(12)
	await t.shot("v078-rod.png")
	Save.d.slots[0] = {"el": "lightning", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	P.mana = P.max_mana
	Spells.cast_slot(0, rod.x, rod.y)
	await t.step(40)
	t.check(Spire.door_open(3, 0), "lightning on the rod slides the door open")
	t.check(Spire.gate(zone, door + Vector2(40, 0), Vector2(-300, 0), .1, P.r, false).x != 0, "and you can walk through")
	var ch: Dictionary = RuneData.CHESTS.filter(func(c): return c.id == "spire")[0]
	t.check(ch.zone == "spire3" and Spire.ground(zone, Vector2(ch.x, ch.y)), "the Step rune's chest stands in the hidden room")
	await t.step(20)
	await t.shot("v072-rod.png")


## The belfry: the tower plays its tune; ring it with the gusts (vanes turned so only the right bells sound) or with
## wind magic; a wrong bell breaks it.
func _belfry() -> void:
	await _at("spire4", SpireData.C + Vector2(0, 200))
	Spire.w.t = 0.6
	await t.step(int((1.5 + SpireData.NOTE) * 60) + 10)
	t.check(Spire.w.bells[0].swing > 0, "the tower plays its tune: the first bell swings")
	# wind magic on a bell rings it
	var P: Player = main.world.player
	var b0: Enemy = Spire.w.bells[0].e
	P.position = b0.position + Vector2(-200, 200)
	Save.d.slots[0] = {"el": "wind", "form": "ball", "inf": null, "carry": []}
	Run.cds[0] = 0
	P.mana = P.max_mana
	Spire.w.tune.play = -1.0
	Spells.cast_slot(0, b0.x, b0.y)
	await _calm(30)
	t.check(Spire.w.tune.i == 1, "a wind ball rings the first bell of the tune")
	Spire.hit(Spire.w.bells[1].e, "wind", "ball")
	t.check(Spire.w.tune.i == 0, "a wrong bell: the tune falls apart")
	# the gusts alone: the vanes of the three bells in the tune turned to them, the fourth away
	Save.d.spire.vanes["4:0"] = 3
	Save.d.spire.vanes["4:2"] = 7
	Save.d.spire.vanes["4:3"] = 1
	for k in 4:
		_gust(k)
		await t.step(40)
	t.check(Spire.is_open(4), "the gusts ring the tune, bell by bell: the current rises to the summit")
	await t.shot("v072-belfry.png")


## The summit: the current sets you down before the Sovereign; it gives its seal; the current takes you back down.
func _summit() -> void:
	await _at("spire4", SpireData.C + Vector2(0, 40), {"open": [1, 2, 3, 4]})
	main.world.test_input = {"move": Vector2.ZERO}
	await t.step(int(SpireData.RISE * 60) + 20)
	t.check(main.world.zone.id == "spireboss", "standing in the open shaft of the belfry, the current lifts you to the summit")
	var boss: Array = Run.E.filter(func(e): return e.tier == "boss")
	t.check(boss.size() == 1 and boss[0].def.id == "sovereign", "the Gale Sovereign waits on its dais")
	await t.step(30)
	await t.shot("v072-summit.png")
	Save.d.seals.erase("gales")
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	await t.step(5)
	t.check(Save.d.seals.has("gales"), "the Sovereign gives its seal")
	main.world.player.position = Spire.at(SpireData.FLOORS[5].summit.arrive)
	await t.step(int((SpireData.RISE + 1.0) * 60) + 20)
	main.world.test_input = {}
	t.check(main.world.zone.id == "spire1", "standing in the current on the summit, it carries you back down to the hall")


func _look() -> void:
	await t.from_save("late", "spire1", Vector2(2400, 4084), {})
	await t.step(60)
	await t.shot("v071-courtyard.png")
	await t.from_save("late", "spire2", Vector2(2400 + 22 * 48, 2400), {})
	await t.step(60)
	await t.shot("v071-bridge.png")
	# from far above, both floors whole
	for f in [1, 2, 3, 4, 5]:
		await t.from_save("late", SpireData.FLOORS[f].zone, SpireData.C + Vector2(0, 300), {"spire": {"open": [1] if f == 1 else []}})
		var cam: Camera2D = main.world.camera
		cam.zoom = Vector2.ONE * .19
		cam.limit_left = -100000
		cam.limit_top = -100000
		cam.limit_right = 100000
		cam.limit_bottom = 100000
		main.world.player.position = SpireData.C + Vector2(300 if f == 2 else 0, 300)
		cam.reset_smoothing()
		Spire.w.t = 4 * (SpireData.WARN + SpireData.BLOW + SpireData.GAP) + SpireData.WARN + .3 if f == 1 else 5 * (SpireData.WARN + SpireData.BLOW + SpireData.GAP) + SpireData.WARN + .3
		if f == 3:
			cam.zoom = Vector2.ONE * .15
			main.world.player.position = SpireData.C + Vector2(0, -700)
			cam.reset_smoothing()
		await t.step(30)
		await t.shot("v07%d-floor%d.png" % [1 if f <= 2 else 2, f])
		cam.zoom = Vector2.ONE

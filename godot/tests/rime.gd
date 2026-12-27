extends RefCounted
## Rimewater (v0.154): its village under the frozen flood, the ways round it, the lake, and the beat that freezes what is wet.

var t
const T := 48.0
const PARTS := ["ground", "road", "wall", "glass", "over", "south", "ice", "holes", "beat", "you", "cleft", "frost", "book", "exits", "back", "field", "chest", "look", "looks", "beats"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(at: Vector2, extra := {}) -> void:
	await t.from_save("mid", "rime", at * T, {"troubles": {"frozenwell": {"state": "done", "at": 0, "el": "fire", "fit": "good"}}}.merged(extra, true))
	for e in Run.E.duplicate(): if e.trouble == "":
		Run.E.erase(e)
		e.queue_free()
	await t.step(5)
	Pulse.w.t = 0.0
	Run.P.hp = Run.P.max


func _go(dir: Vector2, n: int, run := false) -> void:
	t.main.world.test_input = {"slots": [false, false, false, false], "move": dir, "run": run}
	await t.step(n)
	t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}


func _walk(pts: Array) -> bool:
	for q in pts:
		var to: Vector2 = Vector2(q[0], q[1]) * T
		for i in int(Run.P.position.distance_to(to) / 1.6) + 90:
			var d: Vector2 = to - Run.P.position
			if d.length() < 16: break
			t.main.world.test_input = {"slots": [false, false, false, false], "move": d.normalized(), "run": true}
			await t.step(1)
		t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}
		if Run.P.position.distance_to(to) > 32:
			print("   stuck at ", Run.P.position / T, " going to ", q)
			return false
	await t.step(1)
	return true


func _lv() -> float: return Heights.level(Run.zone, Run.P.position)


func _ground() -> void:
	await _in(Vector2(135, 3))
	var z: Zone = Run.zone
	t.check(z.def.name == "Rimewater" and z.map.has("tiles") and z.size == Vector2(9600, 6912), "it is Rimewater, by tiles")
	var bad := []
	for s in z.def.spawns: if z.blocks_magic(Vector2(s.x, s.y), 14): bad.append(s)
	t.check(bad.is_empty(), "every pack has room %s" % [bad])
	t.check(z.on_ice(Vector2(111, 90) * T) and z.on_ice(Vector2(155, 95) * T) and not z.on_ice(Vector2(112, 58) * T), "the lake and the river are ice, the village isn't")
	t.check(z.blocks_magic(Vector2(60, 60) * T, 10), "the flood is as solid as a wall")
	t.check(z.on_ice(Vector2(z.def.boss.x, z.def.boss.y)), "the Rimeheart is on the lake")


func _road() -> void:
	await _in(Vector2(135, 3))
	t.check(await _walk([[134.4, 10], [131, 20], [124, 32], [117.6, 42], [112.8, 50], [112.6, 57]]), "from the Galecrag to the village")
	t.check(await _walk([[121, 59], [134, 63], [148, 64.6], [160, 63.9], [180, 63.8], [194, 63.6]]), "and on to the marsh")


func _wall() -> void:
	await _in(Vector2(111, 57))
	t.check(await _walk([[104, 57.4], [97, 55.4], [91, 54.6], [95, 49], [92, 41], [89, 34], [88, 31], [80, 32]]), "along the foot of the wall to where the ice is cut")


func _glass() -> void:
	await _in(Vector2(88, 31))
	t.check(await _walk([[94, 28], [99, 33], [108, 33], [118, 40]]), "through the glass trees")


func _over() -> void:
	await _in(Vector2(88, 28))
	t.check(await _walk([[88, 25.4], [88, 17.8], [80, 17.9], [80, 11.6], [86, 11.6], [86, 5.8], [76, 6.8]]) and _lv() == 3, "up to the place over the wall (%s)" % _lv())


func _south() -> void:
	await _in(Vector2(111, 60))
	t.check(await _walk([[110.6, 72], [111, 80], [111, 100], [110, 118], [96, 118.6], [84, 118], [70, 116], [56, 110], [48, 104.6]]), "over the lake and up to the crevasse")
	await _go(Vector2(-1, -.8).normalized(), 160)
	t.check(Run.P.position.x / T > 43, "which stops you (%s)" % (Run.P.position / T))


func _ice() -> void:
	await _in(Vector2(111, 88))
	await _go(Vector2.RIGHT, 60, true)
	var p := Run.P.position
	await t.step(40)
	t.check(Run.P.position.distance_to(p) > 25, "you slide on the lake (%d)" % Run.P.position.distance_to(p))
	Pulse.lands(Run.P.position, "sand")
	Run.P.slide = Vector2.ZERO
	await _go(Vector2.RIGHT, 14)
	p = Run.P.position
	await t.step(20)
	t.check(Run.P.position.distance_to(p) < 8, "but not on sand (%d)" % Run.P.position.distance_to(p))


func _holes() -> void:
	await _in(Vector2(111, 88))
	var at := Vector2(116, 88) * T
	for el in ["water", "earth", "wind", "steel", "plant", "lightning"]: Pulse.lands(at, el)
	t.check(Pulse.w.holes.is_empty(), "nothing else opens the ice")
	Pulse.lands(Vector2(112, 58) * T, "fire")
	t.check(Pulse.w.holes.is_empty(), "nor does fire on the snow")
	Save.d.slots[0] = {"el": "fire", "form": "orb", "inf": null}
	Save.d.xp.fire = maxf(Save.d.xp.get("fire", 0.0), 1.0)
	Rules.invalidate()
	Run.P.mana = Run.P.maxmana if "maxmana" in Run.P else 100.0
	Run.cds[0] = 0.0
	Spells.cast_slot(0, at.x, at.y)
	for i in 200:
		await t.step(1)
		if not Pulse.w.holes.is_empty(): break
	t.check(Pulse.w.holes.size() == 1, "a fire orb does, where it ends")
	if Pulse.w.holes.is_empty(): return
	await t.step(30)
	Run.P.position = Pulse.w.holes[0].p
	await t.step(4)
	t.check(Run.P.st.water > 0 and Pulse.pace(Run.P.position) < 1 and not Run.zone.on_ice(Run.P.position), "inside it you are wet and slow, and don't slide")
	Pulse.lands(Run.P.position, "frost")
	await t.step(40)
	t.check(Pulse.w.holes.is_empty(), "frost shuts it")


## A creature that is wet when the ring goes by stays where it is; a dry one doesn't notice.
func _beat() -> void:
	await _in(Vector2(100, 58))
	var a := Enemy.make("rimeling", Vector2(99, 62) * T, 6)
	var b := Enemy.make("wisp", Vector2(103, 62) * T, 6)
	for e in [a, b]: t.main.world.add_creature(e)
	for e in [a, b]: e.stun = 3.0
	a.st.water = 6.0
	Pulse.w.t = PulseData.EVERY - .1
	var hit := false
	for i in 200:
		await t.step(1)
		if a.frozen > 0: hit = true
		if hit: break
	t.check(hit and a.st.water <= 0, "the wet one freezes (%.2f)" % a.frozen)
	t.check(b.frozen <= 0, "the dry one doesn't")
	t.check(Save.d.pulse.felt, "and you are told, once")
	t.check(Pulse.strength(Vector2(85, 60) * T) > Pulse.strength(Vector2(190, 60) * T), "it grips harder by the wall")


func _you() -> void:
	for worn in [false, true]:
		await _in(Vector2(111, 88))
		if worn:
			Artifacts.give("warmstone")
			Save.d.artifacts.worn = ["warmstone"]
		Run.P.st.water = 3.0
		Pulse.w.t = PulseData.EVERY - .05
		var f := 0.0
		for i in 160:
			await t.step(1)
			f = maxf(f, Run.P.frozen)
		t.check(f <= 0, "wet, but out of the water, nothing happens to you")
		Pulse.lands(Run.P.position + Vector2(2, 0), "fire")
		await t.step(30)
		Pulse.w.t = PulseData.EVERY - .05
		f = 0.0
		for i in 160:
			await t.step(1)
			f = maxf(f, Run.P.frozen)
		if not worn: t.check(f > .5 and f < 2, "in the water it holds you a moment (%.2f)" % f)
		else: t.check(f <= 0, "nor with the warm stone (%.2f)" % f)
		t.check(Pulse.w.holes.is_empty(), "and the hole is shut")


func _pour(el: String, n := 1) -> void:
	for i in n:
		for e in Run.E: if Pulse.is_stand_in(e):
			Combat.hit_enemy(e, 5, el, Rules.mods_for(el, "orb"), {"form": "orb"})
			break
		await t.step(12)


func _cleft() -> void:
	await _in(Vector2(48, 104.6))
	await _pour("fire")
	await _pour("frost")
	t.check(not Pulse.crossed() and Pulse.w.water == 0, "there is nothing to freeze")
	await _pour("water", 2)
	t.check(Pulse.w.water >= 1 and not Pulse.crossed(), "two throws of water fill it")
	await _go(Vector2(-1, -.8).normalized(), 90)
	t.check(Run.P.position.x / T > 43, "and water isn't ground")
	await t.shot("rime-poured.png")
	Pulse.w.t = PulseData.EVERY - .1
	for i in 160:
		await t.step(1)
		if Pulse.crossed(): break
	t.check(Pulse.crossed(), "the beat turns it to ice")
	t.check(await _walk([[46.4, 103.4], [39.6, 97.6], [34, 90], [24, 80.6], [14, 76.6], [8, 76.4]]), "and you walk up to the stopped waterfall")
	await t.shot("rime-crossed.png")
	await _in(Vector2(48, 104.6), {"pulse": {"cleft": true, "felt": true}})
	t.check(await _walk([[46.4, 103.4], [39.6, 97.6]]), "it is still there another day")


func _frost() -> void:
	await _in(Vector2(48, 104.6))
	await _pour("water", 2)
	await _pour("frost")
	t.check(Pulse.crossed(), "frost doesn't wait for the beat")


func _book() -> void:
	await _in(Vector2(47.4, 104))
	t.check(Pulse.answers("water", "create").has("p") and Pulse.answers("fire", "create").is_empty() and Pulse.answers("frost", "create").is_empty(), "the book offers water")
	Pulse.conjure("water", "create")
	t.check(Pulse.w.water >= 1 and Pulse.answers("frost", "create").has("p"), "and then frost")


func _exits() -> void:
	for q in [["crag", Vector2(135, 3), Vector2.UP], ["marsh", Vector2(197, 63.6), Vector2.RIGHT]]:
		await _in(q[1])
		var to := ""
		t.main.world.test_input = {"slots": [false, false, false, false], "move": q[2], "run": true}
		for i in 400:
			await t.step(1)
			if Run.zone.id != "rime":
				to = Run.zone.id
				break
		t.main.world.test_input = {"slots": [false, false, false, false], "move": Vector2.ZERO}
		t.check(to == q[0], "the way to %s (%s)" % [q[0], to])


func _back() -> void:
	for z in ["crag", "marsh"]:
		for ex in WorldData.ZONES[z].exits:
			if ex.to != "rime": continue
			await _in(Vector2(ex.tx, ex.ty) / T)
			await t.step(40)
			t.check(Run.zone.id == "rime" and Run.P.position.distance_to(Vector2(ex.tx, ex.ty)) < 12, "from %s you come out at %s" % [z, Run.P.position / T])


func _field() -> void:
	await _in(Vector2(167, 58))
	var f: Dictionary = Run.zone.map.field
	t.check(f.wagons.size() == 5 and f.stalls.size() == 4 and f.tents.size() == 3, "room for a company of travellers")
	var bad := []
	for q in f.wagons + f.stalls + f.tents: if Run.zone.blocks_magic(Vector2(q[0], q[1]), 20): bad.append(q)
	t.check(bad.is_empty(), "with nothing in the way %s" % [bad])


func _chest() -> void:
	await _in(Vector2(92, 80))
	var c: Array = PurseData.CHESTS.filter(func(q): return q.id == "river")
	var p := Vector2(c[0].x, c[0].y)
	t.check(not Run.zone.blocks_magic(p, 8) and await _walk([[88.6, 83.4]]) and Run.P.position.distance_to(p) < 90, "the savings are by the wall, where the lake begins (%d)" % Run.P.position.distance_to(p))
	await t.shot("rime-chest.png")


func _shots(list: Array) -> void:
	for q in list:
		await _in(q[1])
		await t.step(40)
		await t.shot("rime-%s.png" % q[0])


func _look() -> void: await _shots([["village", Vector2(112, 58)], ["foot", Vector2(88, 58)], ["cut", Vector2(86, 32)], ["over", Vector2(76.6, 7)], ["glass", Vector2(107, 33)]])
func _looks() -> void: await _shots([["lake", Vector2(105, 84)], ["river", Vector2(152, 95)], ["crevasse", Vector2(47.6, 104.4)], ["fall", Vector2(9, 76.4)], ["east", Vector2(170, 66)], ["houses", Vector2(95, 58)]])


func _beats() -> void:
	await _in(Vector2(100, 84))
	for q in [Vector2(104, 82), Vector2(98, 87.5)]: Pulse.lands(q * T, "fire")
	Pulse.lands(Vector2(104.5, 87) * T, "sand")
	await t.step(40)
	await t.shot("rime-holes.png")
	Pulse.w.ring = Run.P.position.distance_to(Pulse.w.heart) - 150
	await t.step(4)
	await t.shot("rime-ring.png")
	await _in(Vector2(121, 113.4))
	await t.step(50)
	Pulse.w.shade = PulseData.PASS * .66
	await t.step(3)
	await t.shot("rime-shadow.png")
	await _in(Vector2(87, 60))
	await t.step(50)
	Pulse.w.t = PulseData.EVERY - .3
	await t.step(6)
	await t.shot("rime-heart.png")

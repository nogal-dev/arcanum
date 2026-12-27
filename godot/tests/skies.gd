extends RefCounted
## How it all ends up after the bird of the Galecrag (v0.147): the rain, the people, the well, the ash, the feather.
## One part: node tools/godot/test.mjs skies <part>

var t
const T := 48.0
const PARTS := ["places", "rain", "ready", "three", "down", "well", "ash", "black", "sold", "nailed", "feather", "wings", "boss", "talk", "again", "panel", "leads", "leadslate"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(what: String) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	Skies.rehearse(t.main.world, what)
	await t.step(4)
	_calm()


func _calm() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


func _says(id: String) -> String: return Quests.talk(id, func(): pass, func(): pass).get("text", "")
func _press(what: String) -> void:
	var e := InputEventAction.new()
	e.action = what
	e.pressed = true
	Input.parse_input_event(e)
	await t.step(2)
	e = InputEventAction.new()
	e.action = what
	Input.parse_input_event(e)
	await t.step(2)


func _places() -> void:
	await _in("down")
	var z: Zone = Run.zone
	for id in SkiesData.GONE_DOWN:
		var p := Vector2(SkiesData.GONE_DOWN[id][0], SkiesData.GONE_DOWN[id][1])
		t.check(not z.bad_step(p, 12), "%s has somewhere to stand in Hollowmere %s" % [id, p])
		for n in z.def.npcs: if not n.id in SkiesData.GONE_DOWN: t.check(p.distance_to(Vector2(n.x, n.y)) > 60, "%s and %s don't share it" % [id, n.id])
	for q in SkiesData.LINE: t.check(not z.bad_step(Vector2(q[0], q[1]), 6), "a pole at %s" % [q])
	await _in("calma")
	z = Run.zone
	for k in SkiesData.FEATHER: t.check(not z.bad_step(Skies.sq(SkiesData.FEATHER[k]), 14) and not Heights.in_void(z, Skies.sq(SkiesData.FEATHER[k])), "the feather can be picked up, " + k)
	for s in SkiesData.STRINGS: for q in s: t.check(not Heights.in_void(z, Skies.sq(q)), "a pole on the rock %s" % [q])


func _rain() -> void:
	await _in("calma")
	t.check(Skies.rain() > .9 and Skies.veil() > .9, "the first time you come it rains, and the cloud is there")
	Save.d.played += SkiesData.FIRST + 1
	while Skies._wants("crag"): Save.d.played += 20
	await t.step(int(60 * (SkiesData.COMES + 1)))
	t.check(Skies.rain() == 0 and Skies.veil() == 0, "it stops, and the cloud goes with it")
	t.check(Peaks.seen(0.0).max() == 0 and not Peaks.in_cloud(Vector2(66, 130) * T), "nothing hides anything")
	await t.shot("sky_clear.png")
	# one place after another
	for z in SkiesData.ZONES: Save.d.skies.wet[z] = -9999.0
	Save.d.played = SkiesData.ROUND * 4 + 5
	t.check(Skies._wants("crag") and not Skies._wants("hub") and not Skies._wants("cinder"), "first on the mountain")
	Save.d.played += SkiesData.ZONES.hub
	t.check(Skies._wants("hub") and not Skies._wants("cinder"), "then in Hollowmere")
	Save.d.played += SkiesData.ZONES.hub
	t.check(Skies._wants("cinder") and not Skies._wants("crag"), "and at last on the ash")


func _ready() -> void:
	await _in("calma")
	t.check(Skies.how() == "ready" and Skies.w.barrels.size() >= 6, "a barrel under the eaves (%d)" % Skies.w.barrels.size())
	for p in Skies.w.barrels:
		var free := range(16).filter(func(k): return not Run.zone.bad_step(p + Vector2.from_angle(TAU * k / 16) * 40, 12)).size()
		t.check(free >= 3, "you can go round it (%d)" % free)
	t.check(not ZoneMarks.away("dagny") and not ZoneMarks.away("tove"), "they all live there")
	await t.shot("sky_calma.png")
	Run.P.position = Skies.w.barrels[0] + Vector2(0, 60)
	await t.step(30)
	await t.shot("sky_barrel.png")


func _three() -> void:
	await _in("three")
	t.check(Skies.how() == "late" and not Skies.moved() and not ZoneMarks.away("tove"), "that same day they are still about")
	t.main.world.enter_zone("hub", Vector2(1700, 1360))
	await t.step(4)
	t.check(Skies.moved(), "once you leave, they come down")
	t.main.world.enter_zone("crag", Vector2(59.6, 77.6) * T)
	await t.step(4)
	_calm()
	for id in SkiesData.GONE_DOWN: t.check(ZoneMarks.away(id), id + " isn't up there")
	for id in ["hesper", "brill"]:
		t.check(not ZoneMarks.away(id) and _says(id) in SkiesWords.LEFT[id].map(func(s): return tr(s)), id + " stayed")
	await t.shot("sky_three.png")


func _down() -> void:
	await _in("down")
	for id in SkiesData.GONE_DOWN: t.check(not ZoneMarks.away(id) and ZoneMarks.where(Quests._npc(id)).distance_to(Vector2(SkiesData.GONE_DOWN[id][0], SkiesData.GONE_DOWN[id][1])) < 20, id + " is in Hollowmere")
	for id in SkiesWords.SILENT: t.check(_says(id) == tr(SkiesWords.SILENT[id]), id + " doesn't talk to you")
	t.check(_says("isa") == tr(SkiesWords.ISA[0]) and _says("isa") == tr(SkiesWords.ISA[1]), "Isa does")
	t.check(_says("harl") == tr(SkiesWords.FIRST.late.harl) and _says("bram") == tr(SkiesWords.BRAM.late[0]), "and the village has something to say")
	await t.step(40)
	await t.shot("sky_down.png")


func _well() -> void:
	await _in("well")
	t.check(Skies.at_well() and ZoneMarks.away("tove") and ZoneMarks.away("dagny"), "she is on the well, and nobody has come down")
	t.check(_says("bram") == tr(SkiesWords.BRAM.bird[0]), "Bram told us so")
	Run.P.position = Skies.well() + Vector2(0, 84)
	await t.step(20)
	t.check(Run.talk_to == "skies:bird", "you can hold out your hand (%s)" % Run.talk_to)
	await _press("interact")
	t.check(Skies.w.say.contains("Vela"), "and she has a look at it (%s)" % Skies.w.say)
	await t.step(20)
	await t.shot("sky_well.png")
	Chick.lose()
	t.check(not Skies.at_well(), "without her there is only the well")


func _ash() -> void:
	await _in("ash")
	t.check(Skies.rain() > .9 and Skies.w.tufts > 150, "it rains on the ash, and it begins to grow (%d)" % Skies.w.get("tufts", 0))
	var few: int = Skies.w.tufts
	await t.shot("sky_ash.png")
	Run.P.position = Vector2(172, 66.6) * T
	await t.step(90)
	t.check(not Skies.w.puffs.is_empty(), "it hisses on the lava")
	await t.shot("sky_lava.png")
	await _in("greener")
	t.check(Skies.w.tufts > few * 1.4, "days later there is much more (%d)" % Skies.w.tufts)
	await t.step(20)
	await t.shot("sky_greener.png")
	t.check(_says("tansy") == tr(SkiesWords.FIRST.rain.tansy), "Tansy says what it does to the ash")
	t.check(_says("tansy") != tr(SkiesWords.FIRST.rain.tansy), "once")


func _black() -> void:
	await _in("black")
	t.check(Skies.burnt() and _says("wenna") == tr(SkiesWords.BLACK.wenna), "on the black too")
	await t.step(30)
	await t.shot("sky_black.png")


func _sold() -> void:
	await _in("feast")
	await t.step(20)
	t.check(Skies.how() == "sold" and Skies.w.feast and Skies.rain() == 0, "with no wind there is no rain")
	for id in StormData.SEATS: 
		var said := _says(id)
		t.check(ZoneMarks.where(Quests._npc(id)).distance_to(Skies.sq(StormData.SEATS[id])) < 20 and (said == tr(SkiesWords.FEAST[id]) or id == "corin"), "%s is at the feast, %s: %s" % [id, ZoneMarks.where(Quests._npc(id)) / T, said])
	await t.step(40)
	await t.shot("sky_feast.png")
	t.check(Peaks.in_cloud(_at_level(2.0)), "the cloud hangs a height lower")
	t.main.world.enter_zone("crag", Vector2(57.6, 78) * T)
	await t.step(4)
	GaleSecrets._d().mage = "sat"      # (or she would tell you of the two shadows first)
	t.check(not Skies.w.feast and _says("tove") == tr(NestWords.AFTER.sold.tove[0]), "it was one night")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(4)
	t.check(not Skies.at_well() and _says("bram") == tr(SkiesWords.BRAM.sold[0]) and _says("pell") == tr(SkiesWords.FIRST.sold.pell), "in Hollowmere it is noticed too")
	t.check(ZoneMarks.away("dagny"), "nobody has moved")


func _at_level(h: float) -> Vector2:
	for y in range(90, 200, 2): for x in range(20, 100, 2):
		if Heights.level(Run.zone, Vector2(x, y) * T) == h: return Vector2(x, y) * T
	return Vector2.ZERO


func _nailed() -> void:
	await _in("nailed")
	t.check(Skies.how() == "nailed" and Skies.rain() == 0 and Skies.veil() == 1.0 and Skies.lies() == Vector2.ZERO, "nailed, all goes on as it was")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(4)
	t.check(_says("bram") == tr(SkiesWords.BRAM.nailed[0]) and _says("harl") != "" and not Skies.at_well(), "and nobody believes Bram")


func _feather() -> void:
	await _in("calma")
	Save.d.quests.erase("x")
	t.check(Skies.lies() != Vector2.ZERO and not Artifacts.has("feather"), "her feather is still to come down")
	Run.P.position = Skies.lies() + Vector2(-110, -60)
	await t.step(60 * 5)
	t.check(Skies.w.fell > 1 and Run.talk_to != "skies:feather", "it takes its time")
	await t.shot("sky_falls.png")
	await t.step(60 * 6)
	Run.P.position = Skies.lies() + Vector2(0, 50)
	await t.step(5)
	t.check(Run.talk_to == "skies:feather", "there it is (%s)" % Run.talk_to)
	await t.shot("sky_lies.png")
	await _press("interact")
	t.check(Artifacts.worn("feather") and Skies.lies() == Vector2.ZERO, "and it hangs from your belt")
	await t.step(60)
	await t.shot("sky_got.png")


func _wings() -> void:
	await _in("feather")
	Run.P.position = Vector2(62, 190) * T
	await t.step(5)
	Artifacts.full = 0.0
	Artifacts.use()
	t.check(Artifacts.winged.is_empty(), "empty, she doesn't hear you")
	var es: Array = await _spawned(5, 170)
	for i in 14:
		Artifacts._drop = -9.0
		Artifacts.struck(es[0], "wind")
	t.check(Artifacts.full == 1.0, "your spells fill it")
	var hp: float = Run.P.hp
	Artifacts.use()
	await t.step(34)
	t.check(not Artifacts.winged.is_empty() and Artifacts.full == 0, "she comes")
	t.check(es.filter(func(e): return e.has_meta("aloft")).size() == 5, "and they are all in the air")
	await t.shot("sky_wings.png")
	var health: Array = es.map(func(e): return e.hp)
	es[1].position = Run.P.position + Vector2(50, 0)
	await t.step(50)
	t.check(es[1].position.distance_to(Run.P.position) > 130, "whoever comes too close is thrown (%d)" % es[1].position.distance_to(Run.P.position))
	await t.step(60 * 5)
	t.check(Run.P.hp >= hp * .97, "nobody gets to hit you (%d of %d)" % [Run.P.hp, hp])
	t.check(range(5).all(func(i): return es[i].hp == health[i]), "and it hurts none of them")
	await t.step(60 * 3)
	t.check(Artifacts.winged.is_empty() and es.all(func(e): return not e.has_meta("aloft")), "then she goes, and they come down")
	Chick.lose()
	Artifacts.full = 1.0
	Artifacts.use()
	await t.step(50)
	await t.shot("sky_shadow.png")


func _spawned(n: int, r: float) -> Array:
	var before := Run.E.size()
	for i in n: t.main.world.add_creature(Enemy.make("hawk", Run.P.position + Vector2.from_angle(TAU * i / n) * r, 3))
	await t.step(1)
	for e in Run.E: e.aggro = true
	return Run.E.slice(before)


func _boss() -> void:
	await _in("feather")
	var es: Array = await _spawned(1, 150)
	es[0].tier = "boss"
	var was := Combat.speed_factor(es[0], true)
	Artifacts.full = 1.0
	Artifacts.use()
	await t.step(34)
	t.check(not es[0].has_meta("aloft") and Combat.speed_factor(es[0], true) < was * .7, "a master stays on the ground, and walks slower")


func _talk() -> void:
	for h in ["ready", "late"]:
		await _in("well" if h == "ready" else "down")
		t.main.world.enter_zone("crag", Vector2(118, 195) * T)
		await t.step(4)
		t.check(_says("odo") == tr(SkiesWords.ODO[h][0]) and _says("odo") == tr(SkiesWords.ODO[h][1]) and not _says("odo") in SkiesWords.ODO[h].map(func(s): return tr(s)), "Odo, " + h)
	var all := []
	for a in [SkiesWords.FIRST.rain, SkiesWords.FIRST.late, SkiesWords.FIRST.nailed, SkiesWords.FIRST.sold, SkiesWords.BLACK, SkiesWords.SILENT, SkiesWords.FEAST]: all += a.values()
	for a in [SkiesWords.BRAM, SkiesWords.ODO, SkiesWords.LEFT]: for l in a.values(): all += l
	all += SkiesWords.ISA + SkiesWords.BIRD + SkiesWords.RAINED.values() + [SkiesWords.FELL, SkiesWords.P_BIRD, SkiesWords.P_FEATHER]
	TranslationServer.set_locale("es")
	for s in all: t.check(tr(s) != s, "in Spanish: " + s.left(50))
	TranslationServer.set_locale("en")


func _again() -> void:
	await _in("down")
	Save.save()
	var was: Dictionary = Save.d.skies.duplicate(true)
	Save.d = JSON.parse_string(JSON.stringify(Save.d))
	t.main.world.enter_zone("hub", Vector2(1700, 1360))
	await t.step(4)
	t.check(Skies.moved() and Save.d.skies.wet.has("hub") == was.wet.has("hub") and not ZoneMarks.away("corin"), "it is all still so after loading")


func _panel() -> void:
	for what in ["calma", "three", "down", "well", "ash", "greener", "black", "feast", "feather"]:
		await _in(what)
		await t.step(20)
		t.check(Skies.how() != "" and Run.P.hp > 0 and not Run.zone.bad_step(Run.P.position, 10), what)


## From the end of the storm itself, with nothing arranged.
func _leads() -> void: await _from("ready")
func _leadslate() -> void: await _from("late")
func _from(end: String) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	Storm.rehearse(t.main.world, end)
	for i in 60 * 70:
		if Storm.state() == "done": break
		await t.step(1)
	await t.step(5)
	t.check(Storm.state() == "done" and Skies.on() and Skies.how() == end, "the storm leads to this, " + end)
	Run.P.position = Skies.lies() + Vector2(0, 40)
	for i in 60 * 14:
		if Run.talk_to == "skies:feather": break
		await t.step(1)
	t.check(Run.talk_to == "skies:feather", "with her feather")
	await _press("interact")
	t.check(Artifacts.has("feather"), "which is yours")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(30)
	t.check(Skies.rain() > .9 and Skies.moved() == (end == "late") and Skies.at_well(), "and it goes on in Hollowmere")

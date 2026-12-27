extends RefCounted
## Wren's sled (v0.148): the gully, the races, what she says, the basket. One part: node tools/godot/test.mjs sled <part>

var t
const T := 48.0
const PARTS := ["places", "asks", "race", "second", "slow", "jumps", "sulk", "alone", "basket", "late", "pics", "panel"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _in(what: String) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	Sled.rehearse(t.main.world, what)
	await t.step(25)
	_calm()


func _calm() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


## Down, with a hand that knows the way (good) or does nothing at all.
func _down(good: bool, secs := 40.0) -> Dictionary:
	var r: Dictionary = Sled.w.ride
	for i in int(secs * 60):
		if not Sled.riding(): break
		var mv := Vector2.ZERO
		var jump := false
		if good and r.count <= 0:
			var to := Sled.line(r.y, r.off)
			mv.x = clampf((to - r.off) * 2.5, -1, 1)
		t.main.world.test_input = {"move": mv, "dash": jump}
		await t.step(1)
	t.main.world.test_input = {}
	return r


func _places() -> void:
	await _in("race")
	var z: Zone = Run.zone
	for q in [SledData.TOP, SledData.WREN_TOP, SledData.WREN_BASE, SledData.SLED]: t.check(not z.bad_step(Sled.sq(q), 12) and Heights.level(z, Sled.sq(q)) >= 0, "room at %s" % [q])
	for q in [SledData.LOW, SledData.HIGH]: t.check(not z.bad_step(Sled.sq(q) + Vector2(0, 34), 12) and not Heights.in_void(z, Sled.sq(q) + Vector2(0, 34)), "the basket leaves you somewhere %s" % [q])
	t.check(Heights.level(z, Sled.sq(SledData.TOP)) == 7 and Heights.level(z, Sled.sq(SledData.WREN_BASE)) == 0, "from the top to the meadow")
	t.check(Heights.level(z, Sled.sq(SledData.HIGH)) == 6 and Heights.level(z, Sled.sq(SledData.LOW)) == 2, "and the basket from under the cloud to the village (%s %s)" % [Heights.level(z, Sled.sq(SledData.HIGH)), Heights.level(z, Sled.sq(SledData.LOW))])
	var end := Sled.spot(SledData.END, 0) + Vector2(0, 20)
	t.check(not z.bad_step(end, 14), "you get off in the meadow")
	for q in Sled.rocks(): t.check(absf(q[1]) < 2.6, "a rock in the snow %s" % [q])


func _asks() -> void:
	await _in("wren")
	t.check(Run.people.wren.at.distance_to(Sled.sq(KiteData.WREN_HOME)) < 40, "she is at home")
	var close := func(): pass
	var said := Quests.talk("wren", close, close)
	var o: Array = said.options.filter(func(x): return x.label == tr(SledWords.Q_SLED))
	t.check(o.size() == 1, "you can ask her")
	o[0].fn.call()
	Run.dialog_next.options[0].fn.call()
	t.check(Sled.state() == "asked" and Save.d.quests.sled.state == "active", "race me")
	t.check(Commission.now("sled") == SledWords.STEPS.asked, "and the Journal says where")
	Run.dialog_next = {}
	t.main.world.enter_zone("crag", Sled.sq([99.8, 43.0]))
	await t.step(25)
	t.check(Run.people.wren.at.distance_to(Sled.sq(SledData.WREN_TOP)) < 40, "she waits at the top %s" % [Run.people.wren.at / T])
	t.check(Quests.talk("wren", close, close).options.any(func(x): return x.label == tr(SledWords.Q_READY)), "ready")
	t.check(Sled.near(Sled.sq(SledData.SLED)) == "sled:sled" and Sled.prompt("sled:sled") == SledWords.P_LOOK, "hers: ask first")


func _race() -> void:
	await _in("race")
	Sled.ride_down(true)
	var r := await _down(true)
	print("   mine %.1f, hits %d" % [r.in, r.hits])
	t.check(r.in > 0 and Sled.state() == "first" and Sled.w.won == "you", "knowing the way you beat her")
	t.check(Heights.level(Run.zone, Run.P.position) == 0 and not Sled.riding(), "and you are in the meadow")
	await t.step(20)
	t.check(Run.people.wren.at.distance_to(Sled.sq(SledData.WREN_BASE)) < 60, "with her")
	var close := func(): pass
	var said := Quests.talk("wren", close, close)
	t.check(said.text == tr(SledWords.FIRST_SAY), "it doesn't count")
	said.options[0].fn.call()
	await t.step(170)
	t.check(Heights.level(Run.zone, Run.P.position) == 7 and not Sled.lifted(), "up again in the basket")
	t.check(Run.people.wren.at.distance_to(Sled.sq(SledData.WREN_TOP)) < 60, "both of you")


func _second() -> void:
	await _in("second")
	Sled.ride_down(true)
	var r := await _down(true)
	print("   mine %.1f, hits %d, hers %.1f" % [r.in, r.hits, Sled.w.wren.get("in", 0.0)])
	t.check(Sled.state() == "sulk", "the one that counts can be won too")


func _slow() -> void:
	await _in("race")
	Sled.ride_down(true)
	var r := await _down(false)
	print("   doing nothing %.1f, hits %d" % [r.in, r.hits])
	t.check(Sled.state() == "asked" and Sled.w.won == "wren", "doing nothing you lose")
	t.check(Run.P.hp > 0, "and live")


func _jumps() -> void:
	await _in("yours")
	Sled.ride_down(false)
	var r: Dictionary = Sled.w.ride
	r.v = 8.0
	var q: Array = Sled.rocks()[2]
	r.y = q[0] - 2.0
	r.off = q[1]
	t.main.world.test_input = {"move": Vector2.ZERO, "dash": true}
	await t.step(30)
	t.check(r.hits == 0 and r.y > q[0], "over a rock")
	r.y = q[0] - 2.0
	r.off = q[1]
	r.air = 0.0
	t.main.world.test_input = {}
	await t.step(30)
	t.check(r.hits == 1 and r.v < 5, "and into it")
	r.y = SledData.RAMPS[1][0] - 1.0
	r.off = SledData.RAMPS[1][1]
	r.v = 8.0
	await t.step(12)
	t.check(r.air > .7 and r.v > 9, "a ridge throws you")
	r.air = 0.0
	r.boost = 0.0
	r.y = 100.0
	r.off = 1.0
	t.main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(60)
	t.check(r.v <= SledData.BRAKE + .1, "heels in the snow")
	t.main.world.test_input = {"move": Vector2(-1, 0)}
	await t.step(60)
	t.check(r.off < -SledData.SOFT, "to the edge")
	await t.step(60)
	t.check(r.v <= SledData.SOFT_FAST + .1, "where there is hardly any snow")
	t.main.world.test_input = {}


func _sulk() -> void:
	await _in("sulk")
	var close := func(): pass
	Save.d.sled.at = Save.d.played
	t.check(Quests.talk("wren", close, close).text == tr(SledWords.SULK[0]), "she isn't talking to you")
	t.check(Sled.near(Sled.sq(SledData.SLED)) == "", "and there's no sled at the top")
	Save.d.played += SledData.SULKS + 1
	var said := Quests.talk("wren", close, close)
	t.check(said.text == tr(SledWords.GIVES), "then she gives it to you")
	said.options[0].fn.call()
	t.check(Sled.state() == "done" and Save.d.quests.sled.state == "done", "it's yours")


func _alone() -> void:
	await _in("yours")
	Run.P.position = Sled.sq(SledData.SLED) + Vector2(-30, 10)
	await t.step(3)
	t.check(Run.talk_to == "sled:sled", "the sled is there")
	await t.tap("interact")
	await t.step(2)
	t.check(Sled.riding(), "and down you go")
	await _down(true)
	t.check(not Sled.riding() and Heights.level(Run.zone, Run.P.position) == 0, "to the meadow, alone")


func _basket() -> void:
	await _in("basket")
	Run.P.position = Sled.sq(SledData.LOW) + Vector2(0, 30)
	await t.step(3)
	t.check(Run.talk_to == "sled:basket", "the basket")
	await t.shot("sled_basket.png")
	await t.tap("interact")
	await t.step(160)
	t.check(Heights.level(Run.zone, Run.P.position) == 6 and not Sled.lifted(), "up to the village %s" % [Run.P.position / T])
	await t.shot("sled_basket_up.png")
	Save.d.sled.lift = false
	Run.P.position = Sled.sq(SledData.LOW) + Vector2(0, 30)
	await t.step(3)
	await t.tap("interact")
	await t.step(5)
	t.check(not Sled.lifted() and Sled.w.say != "", "nobody winds it for a stranger")


func _late() -> void:
	await _in("race")
	Skies.rehearse(t.main.world, "three")
	await t.step(10)
	ask_()
	Save.d.skies.left = true
	t.main.world.enter_zone("crag", Sled.sq([99.8, 43.0]))
	await t.step(10)
	t.check(Skies.moved() and Sled.state() == "left" and not Save.d.quests.has("sled"), "she went down without it (%s %s)" % [Skies.moved(), Sled.state()])
	Sled.use("sled:sled")
	t.check(Sled.w.say != "" and not Sled.riding(), "her name on it")
	Sled.use("sled:sled")
	t.check(Sled.riding(), "and it still goes")


func ask_() -> void: Sled.ask()


func _pics() -> void:
	await _in("race")
	await t.shot("sled_top.png")
	Sled.ride_down(true)
	var r: Dictionary = Sled.w.ride
	var shots := {70.0: "sled_a.png", 86.0: "sled_b.png", 114.6: "sled_c.png", 144.0: "sled_d.png", 172.5: "sled_e.png"}
	for i in 40 * 60:
		if not Sled.riding(): break
		var mv := Vector2.ZERO
		if r.count <= 0: mv.x = clampf((Sled.line(r.y, r.off) - r.off) * 2.5, -1, 1)
		t.main.world.test_input = {"move": mv}
		await t.step(1)
		for y in shots.keys(): if r.y >= y:
			await t.shot(shots[y])
			shots.erase(y)
	t.main.world.test_input = {}
	await t.step(30)
	await t.shot("sled_end.png")


func _panel() -> void:
	for what in ["wren", "race", "second", "sulk", "yours", "basket"]:
		await _in(what)
		t.check(Run.zone.id == "crag" and not Run.zone.bad_step(Run.P.position, 10) and not Heights.in_void(Run.zone, Run.P.position), "the panel: " + what)

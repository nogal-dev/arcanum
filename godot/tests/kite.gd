extends RefCounted
## "The kite" and La Calma (v0.144), piece by piece. Whole, with the keys: tests/kite_play.gd. One part: node tools/godot/test.mjs kite <part>

var t
const T := 48.0
const PARTS := ["places", "down", "flies", "wind", "burns", "lost", "ropes", "wave", "north", "village", "folk", "days", "panel", "looks", "looks2", "looks3"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS: if only.is_empty() or only.has(part): await call("_" + part)


func _calm() -> void:
	for e in Run.E: if e.trouble == "": e.queue_free()
	Run.E = Run.E.filter(func(e): return e.trouble != "")
	Run.fight = 0.0


func _in(what: String, at = null) -> void:
	await t.from_save("mid", "crag", Vector2(57, 153) * T, {})
	Kite.rehearse(t.main.world, what)
	await t.step(3)
	_calm()
	if Peaks.on(): Peaks.w.t = -100000.0
	if at != null: Run.P.position = at
	await t.step(2)


func _until(f: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if f.call(): return true
		await t.step(1)
	return f.call()


func _move(v: Vector2) -> void: t.main.world.test_input = {"slots": [false, false, false, false], "move": v}


## So that it blows in that many seconds, over the chasm.
func _gust(secs: float) -> void:
	Peaks.w.t = PeaksData.EVERY * 4 - PeaksData.BLOW - secs + Kite.sq(KiteData.HOVER).distance_to(Peaks.w.nest) / PeaksData.SPEED


func _places() -> void:
	await _in("kite")
	var z: Zone = Run.zone
	for q in KiteData.SPOTS: t.check(not z.bad_step(Kite.sq(q), 16), "the kite can come down at %s" % [q])
	t.check(not z.bad_step(Kite.sq(KiteData.STAND), 14), "you can stand to pull")
	for q in KiteData.WAVE: t.check(not z.bad_step(Kite.sq([q[1], q[2]]), 16), "creatures can come from %s" % [q])
	for q in KiteData.HELP.values() + [KiteData.FROM, KiteData.WREN]: t.check(not z.bad_step(Kite.sq(q), 12), "they can stand at %s" % [q])
	var plaza := Heights.level(z, Kite.sq(KiteData.POT))
	for q in KiteData.NETS + [KiteData.POT, KiteData.WALL, KiteData.BASKETS]:
		var p := Kite.sq(q)
		var free := range(16).filter(func(k): return not z.bad_step(p + Vector2.from_angle(TAU * k / 16) * 50, 12)).size()
		t.check(Heights.level(z, p) == plaza and free >= 5, "you can get to %s (%d of 16, height %s)" % [q, free, Heights.level(z, p)])
	for n in z.def.npcs:
		var p := Vector2(n.x, n.y)
		t.check(not z.bad_step(p, 10), "%s stands on something %s" % [n.id, p / T])
		if not n.id in ["odo", "wren", "driver_crag"]: t.check(Heights.level(z, p) == plaza, "%s is in La Calma" % n.id)
	for q in [KiteData.WREN_HOME, KiteData.ODO_UP]: t.check(not z.bad_step(Kite.sq(q), 12), "there is room at %s" % [q])


func _down() -> void:
	await _in("first")
	t.check(Kite.laid(8) < 0 and Kite.laid(3) == 1, "one bridge is down, and the others aren't")
	Run.P.position = Vector2(57.5, 148.6) * T
	await t.step(5)
	t.check(Run.calls.any(func(c): return c.text == tr(KiteWords.W_HEY)), "somebody shouts from the far side")
	for i in 90:
		_move(Vector2.UP)
		await t.step(1)
	_move(Vector2.ZERO)
	t.check(Run.P.position.y / T > 146.3, "and you can't cross (%.1f)" % (Run.P.position.y / T))
	t.check(Run.talk_to == "kite:answer", "you can answer")
	await t.tap("interact")
	t.check(Kite.state() == "asked" and Save.d.quests.kite.state == "active" and People.known("wren"), "and it begins")


func _flies() -> void:
	await _in("kite", Vector2(57.5, 149.4) * T)
	await t.step(60)
	t.check(Kite.w.mode == "hover", "it waits for the wind")
	_gust(1)
	t.check(await _until(func(): return Kite.w.mode == "sinks", 5), "it comes over when it blows")
	t.check(Kite._south(Kite.w.at), "to your side")
	Run.P.position = Kite.w.to
	await t.step(5)
	t.check(Run.talk_to != "kite:catch", "too high at first")
	Run.P.position = Vector2(48, 153) * T
	t.check(await _until(func(): return Kite.w.mode == "snag", 7), "nobody under it, and it ends in a bush")
	t.check(await _until(func(): return Kite.w.mode == "hover", 6), "she pulls it back")
	Peaks.w.t = -100000.0
	Run.P.position = Vector2(57.5, 150) * T
	Kite.comes()
	await _until(func(): return Kite.w.mode == "sinks" and Kite.w.h < KiteData.LOW - .02, 7)
	Run.P.position = Kite.w.at
	await t.step(2)
	t.check(Run.talk_to == "kite:catch", "low enough to catch")
	await t.tap("interact")
	t.check(Kite.w.mode == "held", "you have the string")
	Run.P.position = Kite.sq(KiteData.POST) + Vector2(0, 40)
	await t.step(3)
	t.check(Run.talk_to == "kite:tie", "and there is the post")
	await t.tap("interact")
	t.check(Kite.state() == "rope", "tied")


func _wind() -> void:
	await _in("kite", Vector2(57.5, 149.4) * T)
	await t.step(5)
	Combat.hit_enemy(Kite.w.ent, 5, "wind", {}, {"form": "orb"})
	t.check(Kite.w.mode == "hover", "a push from your side doesn't bring it")
	Combat.hit_enemy(Kite.w.ent, 5, "wind", {}, {"form": "lance"})
	t.check(Kite.w.mode == "comes", "your wind's lance does, without waiting")
	await _until(func(): return Kite.w.mode == "sinks" and Kite.w.h < .5, 6)
	var h: float = Kite.w.h
	Combat.hit_enemy(Kite.w.ent, 5, "wind", {}, {"form": "orb"})
	t.check(Kite.w.h > h + .2, "and wind under it holds it up")
	Combat.hit_enemy(Kite.w.ent, 5, "earth", {}, {"form": "orb"})
	t.check(Kite.w.h <= .3, "a stone knocks it down")


func _burns() -> void:
	await _in("kite", Vector2(57.5, 149.4) * T)
	await t.step(5)
	Combat.hit_enemy(Kite.w.ent, 5, "fire", {}, {"form": "orb"})
	t.check(Kite.w.mode == "none", "fire burns it")
	t.check(await _until(func(): return Kite.w.mode == "hover", 6), "she has others")


func _lost() -> void:
	await _in("kite", Vector2(57.5, 149.4) * T)
	Kite._mode("held")
	Run.P.position = Vector2(57.5, 160) * T
	await t.step(3)
	t.check(Kite.w.mode in ["back", "hover"] and Kite.state() == "asked", "too far with the string and you lose it")


func _ropes() -> void:
	await _in("rope")
	await t.step(5)
	t.check(Run.talk_to == "kite:pull", "take hold")
	await t.tap("interact")
	_move(Vector2.DOWN)
	await t.step(90)
	var k: float = Kite.w.k
	t.check(k > .2, "the rope comes (%.2f)" % k)
	_gust(.4)
	await t.step(70)
	t.check(Kite.w.k < k + .2 and Kite.w.slip > 0, "pulling while it blows, it slips")
	var was: float = Kite.w.k
	_gust(0)
	_move(Vector2.ZERO)
	await t.step(50)
	t.check(is_equal_approx(Kite.w.k, was), "holding still, it stays")
	Peaks.w.t = -100000.0
	_move(Vector2.DOWN)
	t.check(await _until(func(): return Kite.state() == "hawser", 8), "the rope is over")
	t.check(Mates.by("ansgar") != null and Mates.by("brill") != null, "and two come down from the village")
	t.check(await _until(func(): return Kite.state() == "boards", 12), "and the hawser")
	_move(Vector2.ZERO)
	await t.tap("interact")
	t.check(not Kite.w.pull, "you can let go")


func _wave() -> void:
	await _in("boards")
	await t.step(5)
	await t.tap("interact")
	_move(Vector2.DOWN)
	t.check(await _until(func(): return Kite.w.wave == 1, 12), "halfway, something comes up the slope")
	_move(Vector2.ZERO)
	t.check(not Kite.w.pull and Run.E.filter(func(e): return e.has_meta("kite")).size() == KiteData.WAVE.size(), "you let go of the rope")
	Run.P.hp = 9999
	await t.step(60)
	t.check(Run.talk_to != "kite:pull", "first things first")
	for e in Run.E: if e.has_meta("kite"): e.hp = 0
	await t.step(5)
	_calm()
	Run.P.position = Kite.sq(KiteData.STAND)
	await t.step(5)
	t.check(Run.talk_to == "kite:pull", "and take hold again")
	await t.tap("interact")
	_move(Vector2.DOWN)
	t.check(await _until(func(): return Kite.done(), 14), "the last board")
	_move(Vector2.ZERO)
	t.check(Save.d.quests.kite.state == "done", "the quest is done")
	await t.step(180)
	t.check(Kite._south(ZoneMarks.where(Quests._npc("wren"))), "Wren is over before anybody")
	Run.P.position = Vector2(57.5, 148.6) * T
	for i in 200:
		_move(Vector2.UP)
		await t.step(1)
	_move(Vector2.ZERO)
	t.check(Run.P.position.y / T < 139.5, "and you cross (%.1f)" % (Run.P.position.y / T))


func _north() -> void:
	await _in("first", Vector2(55.4, 137.0) * T)
	await t.step(5)
	t.check(Run.talk_to == "wren", "from her side, she is somebody to talk to (%s, %s)" % [Run.talk_to, Run.P.position / T])
	var d: Dictionary = Quests.talk("wren", func(): pass, func(): pass)
	t.check(d.text == tr(KiteWords.O_NORTH), "and she needs you on the other")
	d.options[0].fn.call()
	t.check(Kite.state() == "asked", "it can begin there")


func _village() -> void:
	await _in("village")
	t.check(Kite.done(), "the bridge is up")
	Run.P.hp = 5
	Run.P.position = Kite.sq(KiteData.POT) + Vector2(0, 44)
	await t.step(5)
	t.check(Calma.been() and Run.talk_to == "calma:soup", "soup")
	var was: float = Save.d.rested
	await t.tap("interact")
	t.check(Save.d.rested > was and Run.P.hp == Run.P.max, "hot")
	was = Save.d.rested
	await t.tap("interact")
	t.check(Save.d.rested <= was, "one bowl a day")
	Run.P.position = Kite.sq(KiteData.NETS[4]) + Vector2(0, 40)
	Run.P.mana = 1
	await t.step(5)
	t.check(Run.talk_to == "calma:net", "a net")
	await t.tap("interact")
	await t.tap("interact")
	WaitView.me._go(60.0)
	await t.step(3)
	t.check(Run.P.mana > 5, "you sleep in it")
	Run.P.position = Kite.sq(KiteData.WALL) + Vector2(0, 60)
	await t.step(5)
	await t.tap("interact")
	await t.step(5)
	t.check(t.main.front.visible, "the wall is read from the front")


func _folk() -> void:
	await _in("village")
	for id in KiteWords.FOLK:
		var f: Dictionary = KiteWords.FOLK[id]
		var seen := {}
		for i in 4:
			var d: Dictionary = Quests.talk(id, func(): pass, func(): pass)
			seen[d.text] = true
			t.check(d.options.size() == f.ask.size() + (3 if id in ["wren", "brill"] else 2), "%s can be asked (%s: %s)" % [id, d.text, d.options.map(func(o): return o.label)])
		t.check(seen.size() >= 3, "%s has things to say (%d)" % [id, seen.size()])
		Quests.talk(id, func(): pass, func(): pass).options[-2].fn.call()
		t.check(Run.dialog_next.text == tr(f.up), "and what is above, less")
		Run.dialog_next = {}
	t.check(Save.d.calma.asked.size() == KiteWords.FOLK.size(), "it is remembered whom you asked")


func _days() -> void:
	await _in("down")
	t.check(Run.zone.id == "hub" and not ZoneMarks.away("wren") and not ZoneMarks.away("mirrie"), "some days the children are in Hollowmere")
	t.check(Quests.talk("wren", func(): pass, func(): pass).text == tr(KiteWords.W_DOWN[0]), "with something to say of it")
	t.main.world.enter_zone("crag", Vector2(57.6, 78) * T)
	await t.step(5)
	t.check(ZoneMarks.away("wren") and ZoneMarks.away("mirrie") and not ZoneMarks.away("isa"), "and then not up here")
	Save.d.played = KarmaData.DAY * 2.5
	Save.d.chick = {"state": "done"}
	t.main.world.enter_zone("crag", Vector2(57.6, 78) * T)
	await t.step(25)
	t.check(not ZoneMarks.away("wren") and ZoneMarks.where(Quests._npc("wren")).distance_to(Kite.sq(KiteData.WREN_HOME)) < 60, "another day she is")
	t.check(ZoneMarks.where(Quests._npc("odo")).distance_to(Kite.sq(KiteData.ODO_UP)) < 60, "and so is Odo, selling buttons")
	await _in("first")
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(5)
	t.check(ZoneMarks.away("wren"), "with no bridge, nobody comes down")


func _panel() -> void:
	for q in ["first", "kite", "rope", "boards", "done", "village", "down"]:
		await _in(q)
		t.check(Run.P.hp > 0 and Run.P.drop.is_empty(), "the panel starts it at %s (%s)" % [q, Run.P.position / T])


func _shot(name: String) -> void:
	await t.step(40)
	await t.shot(name)


func _looks() -> void:
	await _in("first", Vector2(57.5, 149.2) * T)
	await _shot("kite-1.png")
	Kite.ask()
	Kite.comes()
	await _until(func(): return Kite.w.mode == "sinks" and Kite.w.h < .45, 7)
	await t.shot("kite-2.png")
	Run.P.position = Kite.w.at
	Kite._mode("held")
	await _shot("kite-3.png")


func _looks2() -> void:
	await _in("rope")
	await t.step(5)
	await t.tap("interact")
	_move(Vector2.DOWN)
	await t.step(120)
	await t.shot("kite-4.png")
	await _in("boards")
	await t.step(5)
	await t.tap("interact")
	_move(Vector2.DOWN)
	await t.step(130)
	await t.shot("kite-5.png")


func _looks3() -> void:
	var i := 1
	for p in [Vector2(57.6, 75.4), Vector2(31, 71), Vector2(46, 61), Vector2(82, 72), Vector2(69, 59), Vector2(19, 58.6)]:
		await _in("village", p * T)
		await _shot("calma-%d.png" % i)
		i += 1
	Run.front_now = "names"
	await t.step(60)
	await t.shot("calma-7.png")
	t.main.front.scene.press()
	await t.step(150)
	await t.shot("calma-8.png")

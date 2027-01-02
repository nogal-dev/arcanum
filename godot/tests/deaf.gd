extends RefCounted
## The Deaf One (v0.171): how she feels you, the stone, Brida's shield, Gorm's blow, the two endings; and what comes after it in the hall.

const PARTS := ["meet", "stone", "still", "cover", "bare", "coil", "kill", "leave", "again", "whole", "looks"]
var t
var hits := 0.0


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for p in PARTS: if only.is_empty() or only.has(p): await call("_" + p)


func _go(what := "deaf", start := true) -> void:
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	Run.dialog_next = {}
	Adventurers.rehearse(t.main.world, what)
	await t.step(20)
	_safe()
	if start and what == "deaf":
		Deaf._go()
		await t.step(2)


func _safe() -> void:
	Run.P.max = 99999.0
	Run.P.hp = 99999.0
func _at(p: Vector2) -> void:
	Run.P.position = p
	Run.P.velocity = Vector2.ZERO
	await t.step(2)
func _say(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _wait(cond: Callable, secs := 8.0) -> bool:
	for i in int(secs * 60):
		if cond.call(): return true
		await t.step(1)
	return false
func _is(s: String) -> Callable: return func(): return Hunts.w.get("state", "") == s


func _meet() -> void:
	await _go("deaf", false)
	var W := Hunts.w
	t.check(Deaf.on() and W.state == "meet" and Hunts.beast() == null, "they wait for you, and she isn't there yet")
	t.check(not Run.E.any(func(e): return WorldData.ENEMIES.has(e.def.id) and DeafData.EMPTY.has_point(e.position / 48)), "nothing else lives on the high step (%s)" % [Run.E.filter(func(e): return DeafData.EMPTY.has_point(e.position / 48)).map(func(e): return [e.def.id, e.position / 48])])
	t.check(W.with.brida.standing() and W.with.gorm.standing(), "both")
	await _at(W.with.brida.position + Vector2(-30, 24))
	t.check(Run.talk_to == "adv:brida", "you can talk to her (%s)" % Run.talk_to)
	await t.shot("deaf-meet.png")
	var box := _say("adv:brida")
	t.check(box.options.size() == 4, "four things to say (%d)" % box.options.size())
	t.check(_say("adv:gorm").options.size() == 3, "and three to Gorm")
	box.options[0].fn.call()
	await t.step(5)
	t.check(W.state == "under" and Hunts.beast() != null and Hunts.beast().sunk, "and then she is under the rock")
	t.check(Run.nearest_enemy(Run.P.x, Run.P.y, 2000) == null or not is_same(Run.nearest_enemy(Run.P.x, Run.P.y, 2000), W.e), "where nothing finds her")
	t.check(Hired.alone(), "whoever you had hired stays out of it")


func _stone() -> void:
	await _go()
	var W := Hunts.w
	await _at(W.stones[2].p + Vector2(20, 10))
	t.check(Run.talk_to.begins_with("adv:stone-"), "a stone to pick up (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(3)
	t.check(W.hand and Run.talk_to == "adv:throw", "in your hands (%s)" % Run.talk_to)
	var aim := Deaf.sq([124, 45])
	Run.P.aim = aim
	await t.step(2)
	await t.shot("deaf-hand.png")
	await t.tap("interact")
	t.check(not W.hand, "thrown")
	W.heard = {}
	t.check(await _wait(_is("warn"), 9), "she goes to where it fell")
	await t.step(30)
	await t.shot("deaf-warn.png")
	t.check(await _wait(_is("stuck"), 3), "and her teeth stick in it (%s)" % W.state)
	await t.step(50)
	await t.shot("deaf-stuck.png")
	var was: float = W.e.hp
	t.check(is_equal_approx(Deaf.takes(), 1.4), "it hurts her more")
	await t.step(120)
	t.check(W.e.hp < was, "Brida and Gorm come and strike (%.1f)" % (was - W.e.hp))
	var e: Enemy = W.e
	t.check(Hits.shaped(e), "she is hit in her own shape")
	t.check(Hits.touch(e, Deaf.along(W.b - 90).x, Deaf.along(W.b - 90).y, 4), "in her body too")
	t.check(await _wait(_is("under"), 9), "and she goes back down")
	t.check(not Hits.touch(e, e.x, e.y, 30), "nothing touches her there")


func _still() -> void:
	await _go()
	var W := Hunts.w
	W.with.gorm.mind = "x"      # (nobody knocks)
	await _at(Deaf.sq([126, 52]))
	W.heard = {}
	W.idle = -99.0
	await t.step(150)
	t.check(W.state == "under" and W.heard.is_empty(), "still, you aren't there (%s)" % W.state)
	t.check(W.e.position.distance_to(Run.P.position) > 60, "she goes on her round")
	W.e.position = Run.P.position + Vector2(60, -160)
	Input.action_press("move_down")
	await t.step(20)
	t.check(not W.heard.is_empty(), "you take a step, and she feels it")
	Input.action_release("move_down")
	t.check(await _wait(_is("warn"), 4), "she comes for where you were")
	var hp := Run.P.hp
	var to: Vector2 = W.bite
	await _at(to + Vector2(120, 0))
	await _wait(_is("out"), 3)
	t.check(W.state == "out" and Run.P.hp == hp, "you had left (%s)" % W.state)
	await t.step(6)
	await t.shot("deaf-out.png")
	Input.action_press("move_right")
	t.check(await _wait(func(): return W.lunged, 2.4), "out, she lunges at whoever moves near")
	Input.action_release("move_right")
	await _at(W.e.position + Vector2(90, 90))
	t.check(await _wait(_is("under"), 9), "down again")
	# and if you stay in the ring
	W.e.position = Run.P.position + Vector2(40, -40)
	Deaf.shake(Run.P.position, 900)
	await _wait(_is("warn"), 4)
	await _at(W.bite)
	await _wait(func(): return W.state != "warn", 3)
	t.check(Run.P.hp < hp, "in the ring, it bites you (%.0f)" % (hp - Run.P.hp))


func _to_cover() -> void:
	await _go()
	await _at(Deaf.sq([126, 54]))
	Hunts.w.e.hp = Hunts.w.e.max * .5
	Deaf.spared(Hunts.w.e)
	t.check(is_equal_approx(Hunts.w.e.hp, Hunts.w.e.max * .66), "you can't skip a part of it")
	t.check(await _wait(_is("cover"), 2), "she rears up")


func _cover() -> void:
	await _to_cover()
	var W := Hunts.w
	await t.step(70)
	var b: Mate = W.with.brida
	t.check(b.position.distance_to(W.plant) < 30, "Brida is there in time (%.0f)" % b.position.distance_to(W.plant))
	var u: Vector2 = (b.position - W.e.position).normalized()
	await _at(b.position + u * 60)
	t.check(Deaf.behind(Run.P.position), "behind her")
	var hp := Run.P.hp
	var P := Run.P
	P.aim = W.e.position
	Spells._orb("fire", 20.0, Rules.mods_for("fire", "orb"), W.e.position.x, W.e.position.y)
	await t.step(25)
	t.check(W.spell == "fire", "your spell stays in her shield (%s)" % W.spell)
	await _wait(func(): return W.breath == 1 and W.gravel.size() > 0 and W.gravel[0].r > 260, 4)
	await t.shot("deaf-cover.png")
	t.check(await _wait(_is("charge"), 5), "three breaths")
	t.check(P.hp == hp, "and nothing has got past her (%.0f)" % (hp - P.hp))
	t.check(await _wait(_is("down"), 3), "she strikes")
	t.check(W.lies == DeafData.LOADED, "with what was yours")
	await t.step(20)
	await t.shot("deaf-down.png")


func _bare() -> void:
	await _to_cover()
	var hp := Run.P.hp
	await _at(Hunts.w.e.position + Vector2(-150, 170))
	t.check(await _wait(_is("down"), 9), "the breaths pass, and Brida strikes all the same")
	t.check(Run.P.hp < hp, "in the open they get you (%.0f)" % (hp - Run.P.hp))
	t.check(Hunts.w.lies == DeafData.UNLOADED, "with nothing in the shield, less")


func _to_coil() -> void:
	await _go()
	await _at(Deaf.sq([124, 53]))
	Hunts.w.part = 1
	Hunts.w.e.hp = Hunts.w.e.max * .33
	t.check(await _wait(_is("coil"), 2), "she shuts herself up")


func _coil() -> void:
	await _to_coil()
	var W := Hunts.w
	await t.step(60)
	await t.shot("deaf-coil.png")
	var e: Enemy = W.e
	var hp := e.hp
	Combat.hit_enemy(e, 100.0, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	t.check(hp - e.hp < 12 and W.crack > .1, "hardly a scratch, but a crack (%.1f, %.2f)" % [hp - e.hp, W.crack])
	Combat.hit_enemy(e, 100.0, "earth", Rules.mods_for("earth", "orb"), {"form": "orb"})
	t.check(W.crack > .35, "earth cracks more (%.2f)" % W.crack)
	await t.shot("deaf-crack.png")
	Combat.hit_enemy(e, 100.0, "frost", Rules.mods_for("frost", "orb"), {"form": "orb"})
	t.check(W.crack >= 1, "cold, at once")
	t.check(await _wait(_is("down"), 5), "and Gorm breaks it")
	t.check(W.broken, "her armour doesn't come back")
	await t.step(15)
	await t.shot("deaf-broken.png")


func _to_spent() -> void:
	await _go("deaf_end")
	t.check(Hunts.w.get("state", "") == "spent", "she can't go down any more (%s)" % Hunts.w.get("state", ""))
	await t.step(150)


func _kill() -> void:
	await _to_spent()
	var W := Hunts.w
	await _at(W.with.gorm.position + Vector2(26, 24))
	t.check(Run.talk_to == "adv:gorm" or Run.talk_to == "adv:brida", "they wait for your word (%s)" % Run.talk_to)
	await t.shot("deaf-spent.png")
	t.check(_say("adv:brida").text != _say("adv:gorm").text, "and don't think the same")
	_say("adv:gorm").options[0].fn.call()
	await t.step(60)
	t.check(Hunts.end("deaf") == "dead" and W.has("corpse"), "dead (%s)" % Hunts.end("deaf"))
	await t.shot("deaf-dead.png")
	await _hall("dead", 150)


func _leave() -> void:
	await _to_spent()
	var karma := float(Save.d.get("karma", 0))
	_say("adv:brida").options[1].fn.call()
	await t.step(45)
	await t.shot("deaf-leave.png")
	t.check(Hunts.end("deaf") == "alive", "let go")
	t.check(await _wait(func(): return Hunts.w.get("e") == null, 12), "she goes off east, into the rock")
	await t.step(30)
	await _hall("alive", 100)


## The master pays, gives you the C; you ask one of them, and give the group its name.
func _hall(how: String, pay: int) -> void:
	t.check(Adventurers.mine("deaf").get("state", "") == "back", "to be told in the hall")
	t.main.world.enter_zone("advhall", Vector2(552, 760))
	await t.step(20)
	var had := Purse.coins()
	Run.dialog_next = {}
	var box := _say("marshal")
	t.check(box.options.size() == 1, "he has read it already")
	box.options[0].fn.call()
	t.check(Purse.coins() - had == pay, "%d crowns (%d)" % [pay, Purse.coins() - had])
	t.check(Adventurers.badge() == "C", "a C where the D was")
	t.check(Bestiary.stage("deaf") == Bestiary.UNDERSTOOD, "her page is finished")
	t.check(Adventurers.above().size() == 2 and Adventurers.above()[0] == "heap", "papers of rank C (%s)" % [Adventurers.above()])
	t.check(Adventurers.bars("heap") == "", "and the Heap can be taken (%s)" % Adventurers.bars("heap"))
	Run.dialog_next = {}
	_say("gorm").options[0].fn.call()
	t.check(Run.dialog_next.has("options"), "are you sure")
	Run.dialog_next = {}
	Adventurers.found("gorm", "Los Cuatro Gatos" if how == "dead" else "The Last Ones Out")
	await t.step(20)
	t.check(Adventurers.mate() == "gorm", "he is in your group")
	await _at(Vector2(560, 720))
	await t.step(420)
	await t.shot("hall-group-%s.png" % how)
	t.check(Hired.free_in("gorm") == 0 and Hired.price("gorm") == 40, "a day for nothing, and then half (%d)" % Hired.price("gorm"))
	t.check(Hired.price("brida") == 80 and Hired.free_in("brida") == INF, "the other, whole")
	had = Purse.coins()
	t.check(Hired.pay("gorm", 1, true) and Purse.coins() == had, "free")
	t.check(Hired.free_in("gorm") > 3600 and not Hired.pay("gorm", 1, true), "and not again until two days later (%.0f)" % Hired.free_in("gorm"))


func _again() -> void:
	await _go()
	await t.step(30)
	t.main.world.enter_zone("hub", Vector2(1500, 1500))
	await t.step(20)
	t.check(not Deaf.on(), "you left")
	Adventurers.mine("deaf").met = true
	t.main.world.enter_zone("quarry", Deaf.sq([127, 58]))
	await t.step(20)
	t.check(Deaf.on() and Hunts.w.state == "meet", "and they are there, waiting")
	t.check(_say("adv:brida").text == TranslationServer.translate(DeafWords.MEET.again), "with less to say")


## All of it, with stones and spells and nothing set by hand.
func _whole() -> void:
	await _go()
	var W := Hunts.w
	var P := Run.P
	var began := Run.time
	var seen := {}
	var downs := 0
	var last := ""
	await _at(Deaf.sq([125, 51]))
	for i in 60 * 420:
		if W.state != last:
			last = W.state
			seen[last] = int(seen.get(last, 0)) + 1
			if last in ["stuck", "held", "out", "down"]: downs += 1
		if W.state == "spent": break
		if i % 40 == 0 and W.state in ["out", "stuck", "held", "down", "coil"]:
			var aim := Deaf.near_part(P.position)
			var form := "orb"
			Combat.hit_enemy(W.e, float(MagicData.FORM_BASE[form].dmg) * 1.6, ["fire", "earth", "frost"][i / 40 % 3], Rules.mods_for("fire", form), {"form": form})
			P.aim = aim
		if W.state == "under" and i % 200 == 0 and W.stones.size() > 0 and W.fly.is_empty():
			W.fly = {"from": P.position, "to": Deaf._spot(), "t": 0.0, "n": 1}
			W.stones.remove_at(0)
		if W.state == "cover" and W.s > 1.2 and W.s < 1.25: P.position = W.with.brida.position + (W.with.brida.position - W.e.position).normalized() * 60
		await t.step(1)
	print("whole: %.0f s, %s, stones %d" % [Run.time - began, seen, W.stones.size()])
	t.check(W.state == "spent", "it can be played to the end (%s, %.0f%%)" % [W.state, 100 * W.e.hp / W.e.max])


func _looks() -> void:
	await _go("deaf", false)
	for i in 3:
		await _at(Deaf.sq(HuntData.HUNTS.deaf.signs[i]) + Vector2(0, 36))
		t.check(Run.talk_to == "adv:sign-%d" % i, "sign %d (%s)" % [i, Run.talk_to])
		await t.shot("deaf-sign%d.png" % i)
		_say("adv:sign-%d" % i)
	Save.d.been = ["quarry"]
	Bestiary.complete("deaf")
	var r: Dictionary = Bestiary._open("deaf", "quarry")
	for a in Bestiary.attacks("deaf"): r.atk[Bestiary.key("deaf", a.el, a.form)] = Bestiary.need("deaf")
	r.facts = BestiaryData.FACTS.deaf.map(func(f): return f[0])
	t.main.book.open_section("journal", "beasts")
	t.main.book.gsel = "deaf"
	t.main.book.refresh()
	await t.step(60)
	await t.shot("deaf-page.png")
	t.main.book.close()
	await t.step(40)

extends RefCounted
## "The smoke" (v0.135), piece by piece. One part: node tools/godot/test.mjs smoke <part> [es]. Played whole: smoke_play.

const PIECES := ["down", "talks", "gauge", "miscount", "cupboard", "ash", "looks", "nail", "bellows", "vent", "letter", "wenna", "bryn", "silent", "out", "reach", "pics", "above"]


var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PIECES)
	for part in PIECES:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_k_" + part)
	main.world.test_input = {}


func _put(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": [], "flow": {"state": "done"}, "troubles": {}})
	Smoke.rehearse(main.world, what)
	await _calm()


func _hit(e: Enemy, el: String) -> void:
	if not is_instance_valid(e) or e.is_queued_for_deletion(): return
	Combat.hit_enemy(e, 20, el, Rules.mods_for(el, "orb"), {"form": "orb"})
	await t.step(8)


func _calm() -> void:
	await t.step(8)
	Run.banner.t = 0.0
	Run.fade = 0.0
	Run.fight = 0
	for e in Run.E.duplicate(): if e.trouble == "": e.hp = 0
	await t.step(4)
	Run.fight = 0


func _go(at: Vector2) -> void:
	Run.P.position = at
	Run.fight = 0
	await t.step(5)


func _text(who: String) -> String: return str(Quests.talk(who, func(): pass, func(): pass).get("text", ""))


func _k_down() -> void:
	await _put("first")
	t.check(ZoneMarks.away("aldous"), "nobody sits on the roofs")
	await _go(Smoke.chimney() + Vector2(20, 70))
	t.check(Run.talk_to == "smoke:down", "there's a way down beside the smoke (%s)" % Run.talk_to)
	await t.tap("interact")
	await _calm()
	t.check(Run.zone.id == "vega", "you climb down")
	t.check(Smoke.below() and Run.zone.has_node("Smoke"), "and the house is there")
	await _go(Smoke.sq(SmokeData.HE) + Vector2(-10, 56))
	t.check(Run.talk_to == "aldous", "Aldous is by the table (%s)" % Run.talk_to)
	await _go(Smoke.sq(SmokeData.RUNGS) + Vector2(0, 50))
	t.check(Run.talk_to == "smoke:up", "and the irons go up")
	await t.tap("interact")
	await _calm()
	t.check(Run.zone.id == "cinder" and Run.P.position.distance_to(Smoke.chimney()) < 200, "you come out by the chimney")


func _k_talks() -> void:
	await _put("first")
	Smoke.use("smoke:down")
	await _calm()
	t.check(_text("aldous") == tr(SmokeWords.A_FIRST), "he has been waiting for sixty years")
	Smoke.begin()
	t.check(Smoke.state() == "asked" and Save.d.quests.smoke.state == "active", "he asks you to count")
	t.check(_text("aldous") in SmokeWords.A_WAIT.map(func(s): return tr(s)), "and waits")
	t.check(Smoke.now() != "" and People.known("aldous"), "it is in the book")
	Smoke._d().post = true
	Smoke._d().state = "read"
	t.check(_text("aldous") == tr(SmokeWords.A_HOW), "and asks how many")
	var xp: float = Save.d.char_xp if Save.d.has("char_xp") else 0.0
	Smoke.finish()
	await t.step(4)
	t.check(Save.d.quests.smoke.state == "done", "it is over (%s)" % xp)
	t.check(_text("aldous") != "", "he has something else to say")
	Smoke._d().seen.append("table")
	t.check(_text("aldous") == tr(SmokeWords.A_TABLE), "about the table, once")
	t.check(_text("aldous") != tr(SmokeWords.A_TABLE), "and no more")


func _k_gauge() -> void:
	await _put("post")
	await _calm()
	t.check(Run.talk_to == "smoke:post", "the post can be read from the bank (%s)" % Run.talk_to)
	var hp: float = Run.P.hp
	await t.step(30)
	t.check(Run.P.hp >= hp, "without burning")
	await t.shot("smoke-post.png")
	await t.tap("interact")
	t.check(Smoke.state() == "read", "you look at them")
	var f = t.main.front
	await t.step(20)
	t.check(f.visible and f.scene.what == "gauge", "from the front")
	if t.failures: return
	# a whole breath and more: what never glows is dry, and it is one ring
	var most := 0
	var least := 9
	for i in 170:
		await t.step(10)
		most = maxi(most, f.scene.out_now())
		least = mini(least, f.scene.out_now())
		if i == 0: await t.shot("gauge-low.png")
		if i == 36: await t.shot("gauge-high.png")
		if i == 60: await t.shot("gauge-mid.png")
	var cool := 0
	for i in 5: if f.scene.heat[int((f.scene.RING + f.scene.STEP * i - f.scene.AT.y) / f.scene.ROW)] == 0: cool += 1
	t.check(least == 1 and most >= 2, "between %d and %d rings are out" % [least, most])
	t.check(cool == 1, "and one has never been under (%d)" % cool)
	await t.tap("ui_cancel")
	await t.step(30)
	t.check(not f.visible, "you step back")
	# having counted them before anybody asked
	Save.d.smoke = {"post": true}
	Smoke.begin()
	t.check(Smoke.state() == "read", "and if you had been already, you know")


## Counting badly sends you back; and what the post is like once the river is out.
func _k_miscount() -> void:
	await _put("post")
	Smoke._d().merge({"state": "read", "post": true}, true)
	var d := SmokeTalk.talk("aldous", {"name": "Aldous", "role": "", "c": Color.WHITE}, func(): pass, func(_a = null, _b = null): pass)
	t.check(d.text == tr(SmokeWords.A_HOW) and d.options.size() == 3, "he asks how many")
	if t.failures: return
	d.options[2].fn.call()
	t.check(Smoke.state() == "asked" and not Smoke._d().post, "three is wrong, and he sends you back")
	for how in ["after", "cold"]:
		if how == "after": Save.d.spill = {"end": "farm"}
		else: Porter._d().shut = true
		t.check(Smoke.dry() == (3 if how == "after" else 5), "%s: %d dry" % [how, Smoke.dry()])
		t.main.front.open("gauge")
		await t.step(70)
		await t.shot("gauge-%s.png" % how)
		t.main.front.close()
		await t.step(25)


func _k_cupboard() -> void:
	await _put("letter")
	Smoke._d().open = false
	var c := Smoke.sq(SmokeData.CUPBOARD)
	await _go(c + Vector2(-34, 0))
	main.world.test_input = {"move": Vector2.RIGHT}
	await t.step(40)
	t.check(Run.P.x < c.x, "you can't get through it")
	main.world.test_input = {}
	await _go(c + Vector2(-8, 82))
	main.world.test_input = {"move": Vector2.UP}
	await t.step(12)
	main.world.test_input = {}
	await t.step(3)
	t.check(Run.talk_to == "grip", "you take hold from below (%s)" % Run.talk_to)
	await t.tap("interact")
	main.world.test_input = {"move": Vector2.UP}
	for i in 80:
		if Smoke._d().open: break
		await t.step(4)
	main.world.test_input = {}
	t.check(Smoke._d().open, "pushed along the wall, there's a hole behind (%.0f)" % Smoke._d().cupboard)
	await t.step(20)
	await t.shot("smoke-hole.png")
	if Grip.busy(): await t.tap("interact")
	await _go(c + Vector2(-36, 0))
	main.world.test_input = {"move": Vector2.RIGHT}
	await t.step(70)
	main.world.test_input = {}
	t.check(Run.P.x > c.x + 60, "and you go through (%.1f)" % (Run.P.x / 48))


func _k_ash() -> void:
	await _put("below")
	var a := Smoke.sq(SmokeData.ASH)
	await _go(a + Vector2(-10, -76))
	main.world.test_input = {"move": Vector2.DOWN}
	await t.step(30)
	main.world.test_input = {}
	t.check(Run.P.y < a.y, "the ash is in the way")
	t.check(Run.talk_to == "smoke:dig", "and can be taken by hand (%s)" % Run.talk_to)
	var e: Enemy = Smoke.w.ent
	await _hit(e, "fire")
	t.check(Smoke._d().ash == 1.0, "fire does nothing to it")
	await _hit(e, "wind")
	t.check(Smoke._d().ash < .7, "wind does")
	var n := 0
	while Smoke._d().ash > 0 and n < 12:
		await t.tap("interact")
		await t.step(30)
		n += 1
	t.check(Smoke._d().ash <= 0 and n <= 4, "and your hands do the rest (%d)" % n)
	main.world.test_input = {"move": Vector2.DOWN}
	await t.step(60)
	main.world.test_input = {}
	t.check(Run.P.y > a.y + 50, "you go through")


func _k_looks() -> void:
	await _put("below")
	Smoke._clear(1.0)
	for k in SmokeData.LOOKS:
		var at := Smoke.sq(SmokeData.LOOKS[k])
		var got := false
		for off in [Vector2.ZERO, Vector2(0, 40), Vector2(0, -40), Vector2(40, 0), Vector2(-40, 0)]:
			await _go(at + off)
			if Run.talk_to == "smoke:see:" + k:
				got = true
				break
		t.check(got, "%s can be looked at (%s)" % [k, Run.talk_to])
		if got: await t.tap("interact")
		t.check(Smoke._d().seen.has(k), "and is")


func _k_nail() -> void:
	await _put("below")
	Smoke._clear(1.0)
	await _go(Smoke.sq(SmokeData.NAIL) + Vector2(0, -44))
	t.check(Run.talk_to == "smoke:nail", "something hangs behind the door (%s)" % Run.talk_to)
	await t.shot("smoke-nail.png")
	await t.tap("interact")
	t.check(Artifacts.has("bellows"), "and is yours")
	t.check(Smoke.hidden(), "the shell still murmurs")
	Smoke._d().letter = "mine"
	t.check(not Smoke.hidden(), "until you have the letter as well")


func _k_bellows() -> void:
	await t.from_save("late", "quarry", Vector2.ZERO)
	Artifacts.give("bellows")
	Save.d.artifacts.worn = ["bellows"]
	var P := Run.P
	var e := Enemy.make("imp", P.position + Vector2(60, 0), 1)
	Run.zone.add_child(e)
	Run.E.append(e)
	e.position = P.position + Vector2(60, 0)
	await t.step(1)
	var d0 := e.position.distance_to(P.position)
	var hp := e.hp
	e.stun = 5
	Combat.dodged("fire", "orb", true, "wolf")
	await t.step(16)
	t.check(e.position.distance_to(P.position) > d0 + 30, "a perfect dodge blows it away (%.0f, %.0f)" % [d0, e.position.distance_to(P.position)])
	t.check(e.hp == hp, "without hurting it")
	Save.d.artifacts.worn = []
	e.position = P.position + Vector2(60, 0)
	e.kx = 0
	e.ky = 0
	Smoke.puff()
	t.check(e.kx == 0 and e.ky == 0, "off the belt, it does nothing")


func _k_vent() -> void:
	await _put("ledge")
	var v := Spout.vent(SmokeData.VENT)
	await _go(v)
	var hp: float = Run.P.hp
	for i in 300:
		if Run.P.hp < hp: break
		await t.step(4)
	t.check(Run.P.hp < hp, "it burns you")
	await t.step(90)
	t.check(Run.P.position.distance_to(Smoke.sq(SmokeData.LANDS)) < 60 and Storeys.height(Run.P) > 0, "and leaves you up on the ledge")
	await _go(Smoke.sq(SmokeData.STAKE) + Vector2(-30, 40))
	t.check(Run.talk_to == "smoke:letter", "there's something at its foot (%s)" % Run.talk_to)
	await t.shot("smoke-ledge.png")
	await _go(Smoke.sq([203.4, 20.6]))
	main.world.test_input = {"move": Vector2.DOWN}
	await t.step(90)
	main.world.test_input = {}
	t.check(Run.P.y > 21.4 * 48 and Run.P.hp > 0, "you jump down (%.1f)" % (Run.P.y / 48))


func _k_letter() -> void:
	await _put("ledge")
	await _go(Smoke.sq(SmokeData.STAKE) + Vector2(-30, 40))
	await t.tap("interact")
	await t.step(30)
	t.check(Smoke.letter() == "mine", "the letter is yours")
	t.check(main.paper.visible, "and you read it")
	await t.shot("smoke-letter.png")
	main.paper.close()
	await t.step(20)
	t.check(Rumours.truth("gap") != "", "the rumour is settled")
	t.check(Save.d.get("papers", []).has("letter"), "and it is among your papers")


func _k_wenna() -> void:
	await _put("first")
	Smoke._d().letter = "mine"
	t.check(_text("wenna") == tr(SmokeWords.GIVE), "you can show it to Wenna")
	t.check(_text("nell") != tr(SmokeWords.GIVE), "not to the girl")
	Smoke.give("wenna")
	t.check(Smoke.letter() == "wenna" and People.noted("wenna", "letter_wenna"), "she keeps it")
	await _go(Smoke.sq(SmokeData.HOLE) + Vector2(0, 40))
	t.check(Run.talk_to == "smoke:hole", "the hole in the row can be looked at")
	await t.shot("smoke-row.png")


func _k_bryn() -> void:
	await _put("first")
	Smoke._d().letter = "mine"
	t.check(_text("bryn") == tr(SmokeWords.GIVE), "or to Bryn")
	Smoke.give("bryn")
	t.check(_text("wenna") != tr(SmokeWords.GIVE) and _text("aldous") != tr(SmokeWords.GIVE_A), "there's only one")


func _k_silent() -> void:
	await _put("first")
	Smoke._d().letter = "mine"
	Smoke.w.kept["wenna"] = true
	t.check(_text("wenna") != tr(SmokeWords.GIVE), "having said nothing, she talks of something else")
	t.check(Smoke.letter() == "mine", "and you still have it")
	Flow._d().state = "runs"
	Smoke.w.kept.erase("wenna")
	t.check(not SmokeTalk._may("wenna"), "and not while the lava comes")
	Flow._d().state = "done"


func _k_out() -> void:
	await _put("letter")
	t.check(_text("aldous") == tr(SmokeWords.GIVE_A), "it has his name on it")
	Smoke.give("aldous")
	t.check(_text("aldous") == tr(SmokeWords.A_LETTER3), "he asks for your arm, if you had gone")
	Smoke.come_out()
	await _calm()
	t.check(Run.zone.id == "cinder" and Smoke.out(), "you climb out together")
	t.check(not ZoneMarks.away("aldous"), "and he sits by his chimney")
	await _go(Smoke.sq(SmokeData.OUT) + Vector2(0, 58))
	t.check(Run.talk_to == "aldous", "you can talk to him (%s)" % Run.talk_to)
	t.check(_text("aldous") in SmokeWords.A_OUT.map(func(s): return tr(s)), "a little")
	await t.shot("smoke-out.png")
	Smoke.use("smoke:down")
	await _calm()
	t.check(ZoneMarks.away("aldous"), "and there's nobody below")


## On foot from the irons to the front door.
func _k_reach() -> void:
	await _put("below")
	Smoke._clear(1.0)
	await t.step(4)
	for q in [[9.5, 15.6], [10.6, 13.0], [16.0, 13.0], [17.2, 15.2], [18.9, 15.6], [18.9, 20.6], [22.0, 23.0], [28.6, 23.0], [31.4, 23.4]]:
		var to := Smoke.sq(q)
		for i in 60:
			if Run.P.position.distance_to(to) < 30: break
			main.world.test_input = {"move": (to - Run.P.position).normalized()}
			await t.step(6)
		t.check(Run.P.position.distance_to(to) < 40, "you walk to %s (%.1f, %.1f)" % [q, Run.P.x / 48, Run.P.y / 48])
	main.world.test_input = {}


func _k_pics() -> void:
	await _put("first")
	Smoke.use("smoke:down")
	await _calm()
	await _go(Smoke.sq([7.0, 12.6]))
	await t.step(30)
	await t.shot("smoke-a.png")
	await _put("below")
	Smoke._clear(1.0)
	await t.step(80)
	for q in [["b", [18.0, 12.4]], ["c", [20.6, 22.6]], ["d", [30.6, 22.6]]]:
		await _go(Smoke.sq(q[1]))
		await t.step(20)
		await t.shot("smoke-%s.png" % q[0])


func _k_above() -> void:
	await _put("first")
	await t.step(20)
	await t.shot("smoke-chimney.png")
	await _go(Smoke.sq(SmokeData.HOLE) + Vector2(-10, 60))
	await t.shot("smoke-gap.png")
	await _go(Smoke.sq([203.4, 26.4]))
	await t.shot("smoke-below-ledge.png")

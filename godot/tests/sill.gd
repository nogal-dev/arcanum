extends "res://tests/door.gd"
## "One single stone", the quarry's fifth quest (v0.121, docs/zona-cantera-misiones.md §5): the sergeant at the gate, the three ways to
## get the stone and what each leaves behind. Run one part alone: node tools/godot/test.mjs sill <part>   (parts named look... only
## take pictures)

const SILL := ["ask", "cut", "uneven", "bucket", "come", "bench", "knock", "chalk", "wrong", "front", "fell", "ring", "gate", "walks", "broke", "rusk", "late", "look_gate", "look_cut", "look_stones", "look_quiet"]
const W = preload("res://data/sill_words.gd")
const D = preload("res://data/sill_data.gd")


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in SILL)
	for part in SILL:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			Run.fixed_random = -1
			Run.dialog_next = {}
			if t.main.dialog.visible: t.main.dialog.close()
			TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
			await call("_s_" + part)


func _on(what: String, extra := {}) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268), extra)
	Sill.rehearse(t.main.world, what)
	await t.step(6)
	_ready_()
	_away()
func _away() -> void: for e in Run.E: if e.trouble == "": e.position += Vector2(9000, 9000)
func _s() -> Dictionary: return Sill._d()
func _say_(said: Dictionary, label: String) -> Dictionary:
	for o in said.get("options", []): if o.label == Sill.tt(label).format({"xp": Quests.def("sill").xp}) or o.label.begins_with(Sill.tt(label).get_slice("{", 0)):
		o.fn.call()
		return Run.dialog_next
	t.check(false, "you can answer «%s» to «%s»" % [label, said.get("text", "")])
	return {}
func _which(n: int) -> Dictionary:
	Run.dialog_next = {}
	var said := _hear(Sill.chalk())
	for o in said.options: if o.label.contains(str(n)):
		o.fn.call()
		return Run.dialog_next
	t.check(false, "you can say %d" % n)
	return {}


func _s_ask() -> void:
	await _on("ask")
	P.position = D.SILL + Vector2(-30, 0)
	await t.step(3)
	t.check(Run.talk_to == "sill:look", "the split sill can be looked at: %s" % Run.talk_to)
	Sill.use(Run.talk_to)
	await t.step(3)
	t.check(Run.talk_to == "" and Sill.live._say.text == W.SEE_OLD, "once")
	var said := _hear("gate_sergeant")
	t.check(said.text == Sill.tt(W.A_ASK), "the sergeant asks: %s" % said.text)
	_say_(_say_(said, W.Q_WHAT), W.Q_TAKE)
	t.check(Sill.state() == "asked" and Save.d.quests.sill.state == "active" and Quests.asks(Quests.def("sill")) == W.STEPS.ask, "you take it on")
	Run.dialog_next = {}
	t.main.world.enter_zone("quarry", Sill.sq(ColossusData.WORK.thora) + Vector2(-20, 90))
	await t.step(6)
	_ready_()
	said = _hear("thora")
	said = _say_(_say_(said, W.Q_STONE), W.Q_WAYS)
	t.check(Sill.looking() and said.text == Sill.tt(W.T_WAYS), "Thora tells you the ways")
	said = _say_(said, W.Q_THIRD)
	t.check(said.text == Sill.tt(W.T_THIRD), "and the one she doesn't like")
	t.check(_say_(said, W.Q_HEAR).text == Sill.tt(W.T_HEAR), "and how to listen to a stone")
	Run.dialog_next = {}
	# with the row shut to you, it is Jory
	await _on("thora")
	Signe._d().merge({"state": "cold", "cold": true, "told": "lamp", "heard": true, "north": true, "tag": true}, true)
	Signe._full = null
	t.check(_hear("thora").options.all(func(o): return o.label != W.Q_STONE), "she won't hear of it if the row is shut to you")
	Run.dialog_next = {}
	said = _say_(_hear("jory"), W.Q_STONE)
	t.check(said.text == W.J_THREE, "Jory does: %s" % said.text.left(40))
	Run.dialog_next = {}


func _begin() -> void:
	await _on("cut")
	_say_(_hear("jory"), W.Q_CUT)
	await t.step(2)
	t.check(Sill.cutting(), "the wedges are waiting")


func _s_cut() -> void:
	await _begin()
	safe = true
	# with a spell, one after another and back again
	for k in 4: for i in D.WEDGES:
		if not Sill.cutting(): break
		_away()
		for e in Run.E: if e.trouble == "sill-wedge%d" % i: Combat.hit_enemy(e, 1.0, "water", {"form": "orb"})
		await t.step(12)
	t.check(_s().cut == "good", "all the same, and it comes away whole: %s (%s)" % [_s().cut, Sill.live.bank.wet])
	var karma := Karma.value()
	_say_(_hear("jory"), W.Q_SEND)
	t.check(Sill.state() == "sent" and Sill.how() == "cut" and _s().good and Karma.value() == karma, "it goes to the capital")
	t.main.world.enter_zone("capgate", D.SILL + Vector2(-150, 0))
	await t.step(6)
	_ready_()
	t.check(Sill.state() == "laid" and _hear("gate_sergeant").text == W.A_COMING, "it is there before you")
	P.position = D.SILL
	await t.step(3)
	Sill.use(Run.talk_to)
	t.check(Sill.live._say.text == W.LAID.cut, "with Jory's mark")
	_say_(_hear("gate_sergeant"), W.Q_PAY)
	t.check(Sill.state() == "done" and Save.d.quests.sill.state == "done" and Sill.fresh(), "and she pays")


func _s_uneven() -> void:
	await _begin()
	for k in 3: Sill.live._wet(2, .4, "water")
	var ok: bool = await _until(func():
		_away()
		return _s().cut != "", 900)
	t.check(ok and _s().cut == "cracked", "it cracks toward the wettest")
	var said := _hear("jory")
	t.check(said.text == W.J_SPLIT, "Jory has seen it")
	_say_(said, W.Q_ANYWAY)
	t.check(Sill.state() == "sent" and not _s().good and _s().knew, "it can go like that")
	Run.dialog_next = {}


func _s_bucket() -> void:
	await _begin()
	P.position = Sill.sq(D.BARREL) + Vector2(0, -34)
	await t.step(3)
	t.check(Run.talk_to == "sill:barrel", "the barrel: %s" % Run.talk_to)
	Sill.use("sill:barrel")
	P.position = Sill.wedge(4) + Vector2(0, -40)
	await t.step(3)
	t.check(Run.talk_to == "sill:pour", "the wedges: %s" % Run.talk_to)
	for i in 3: Sill.use("sill:pour")
	t.check(Sill.live.bank.wet[4] > .9 and Sill.live.bank.wet[3] > .3 and Sill.live.bank.wet[0] == 0 and Sill.live.bank.bucket == 0, "a bucket wets one and those beside it: %s" % [Sill.live.bank.wet])


func _s_come() -> void:
	await _begin()
	safe = true
	var most := 0
	var hurt := false
	for i in 1500:
		most = maxi(most, Run.E.filter(func(e): return e.hp > 0 and e.get_meta("cut", false)).size())
		hurt = hurt or Run.E.any(func(e): return e.get_meta("cut", false) and e.hp < e.max)
		P.hp = P.max
		await t.step(1)
		if not Sill.cutting(): break
	t.check(most >= 3, "they come to the noise: %d" % most)
	t.check(hurt, "and the quarrymen throw stones at them")
	var near := Run.E.filter(func(e): return e.hp > 0 and e.get_meta("cut", false) and e.position.distance_to(Sill.sq(D.BANK)) < 420)
	t.check(near.size() > 0 or not Run.E.any(func(e): return e.hp > 0 and e.get_meta("cut", false)), "none stays stuck on the way")


func _s_bench() -> void:
	await _on("cut")
	_s().cut = "cracked"
	var said := _say_(_hear("jory"), W.Q_LEAVE)
	t.check(said.text == W.J_LEAVE and _s().cut == "bench" and Sill.looking(), "it stays as a bench, and you go on looking")
	Run.dialog_next = {}
	t.main.world.enter_zone("quarry", Sill.sq(D.BENCH) + Vector2(0, 120))
	await t.step(6)
	t.check(Run.zone.bad_step(Sill.sq(D.BENCH), 10), "in the trench")


func _s_knock() -> void:
	await _on("stones")
	for s in D.MAYBE:
		_s().sound = s
		for i in D.STONES.size():
			var a := Sill.rings(i, -1.9)
			var b := Sill.rings(i, 1.9)
			t.check((minf(a, b) >= D.SINGS) == (i == s or i == 1), "%d: %.2f and %.2f, with the good one %d" % [D.STONES[i][3], a, b, D.STONES[s][3]])
	var q: Array = D.STONES[0]
	P.position = Sill.sq(q) + Vector2(-80, 80)
	await t.step(3)
	t.check(Run.talk_to == "sill:knock:0", "you can knock: %s" % Run.talk_to)
	_s().sound = 2
	Sill.use(Run.talk_to)
	t.check(Sill.live._say.text == W.SOUND.dry, "dry at one end")
	Sill.live._knock(0, 1.9)
	t.check(Sill.live._say.text == W.SOUND.sings, "and it sings at the other")
	Sill.live.knock = {}
	for e in Run.E: if e.trouble == "sill-stone2": Combat.hit_enemy(e, 5.0, "steel", {"form": "orb"})
	t.check(Sill.live.knock.get("i", -1) == 2, "steel makes them sound too")
	for i in D.STONES.size(): for y in [-1, 1]:
		var p: Vector2 = Sill.sq(D.STONES[i]) + Vector2(0, y * 88)
		t.check(not Run.zone.bad_step(p, 14), "there is room beside %d" % D.STONES[i][3])


func _s_chalk() -> void:
	await _on("stones")
	t.check(Sill.chalk() == "merrin" and Mates.by("merrin").position.distance_to(Sill.sq(D.CHALKS)) < 30, "Merrin has the chalk")
	t.check(_which(28).text == W.M_CROSS.format({"n": 28}) and _which(30).text == W.M_WAVE.format({"n": 30}), "not the crosses, nor the bridges")
	var n: int = D.STONES[_s().sound][3]
	_say_(_which(n), W.Q_SURE)
	t.check(Sill.state() == "sent" and Sill.how() == "found" and _s().good and _s().number == n, "the sound one goes")
	Run.dialog_next = {}


func _s_wrong() -> void:
	await _on("stones")
	_s().sound = 2
	_say_(_which(27), W.Q_SURE)
	t.check(Sill.state() == "sent" and not _s().good and not _s().knew, "and so does a rotten one, if you say so")
	Run.dialog_next = {}


func _s_front() -> void:
	await _on("quiet")
	var b := Mates.by("berit")
	t.check(b.position.distance_to(Sill.sq(D.POSTS.berit)) < 30, "Berit is in front of it")
	P.position = Sill.sq(D.QUIET) + Vector2(-50, 0)
	await t.step(3)
	t.check(Run.talk_to != "sill:fell", "you can't touch it with them there: %s" % Run.talk_to)
	var said := _say_(_hear("berit"), W.Q_BEST)
	said = _say_(said, W.Q_ASIDE)
	said = _say_(said, SigneWords.Q_SILENT)
	t.check(said.text == W.A_ASIDE, "they won't: %s" % said.text)
	var karma := Karma.value()
	Run.dialog_next = {}
	_say_(said, W.Q_SHOVE)
	await t.step(30)
	t.check(_s().shoved and Karma.value() < karma and Mates.by("ansel").mind == "down", "you move them: karma %.1f" % (Karma.value() - karma))
	t.check(People.noted("berit", "sill_shoved") and People.noted("ansel", "sill_shoved_him"), "and it is written down")


func _s_fell() -> void:
	await _on("quiet")
	Karma.word("quarry", "good", 40.0)      # (what the four quests before it have earned you)
	Sill.shove()
	P.position = Sill.sq(D.QUIET) + Vector2(-50, 0)
	await t.step(5)
	t.check(Run.talk_to == "sill:fell", "now you can: %s" % Run.talk_to)
	for i in 3: Sill.use("sill:fell")
	await _until(func(): return Sill.state() == "sent", 500)
	await t.step(90)
	_ready_()
	t.check(Sill.broken() and Run.zone.id == "quarry", "it is gone")
	t.check(not Run.zone.bad_step(Sill.sq(D.QUIET), 10), "and nothing is where it was")
	t.check(not Karma.hostile("quarry"), "they still talk to you: %s" % [Karma.stage("quarry")])
	# and the ring is lost
	QuarrySecrets.live._put_stone(QuarrySecrets.sq(SecretData.GAP) + Vector2(0, 60))
	await t.step(120)
	t.check(not QuarrySecrets._d().home, "the ninth doesn't go home any more")
	t.main.world.enter_zone("capgate", D.SILL + Vector2(-150, 0))
	await t.step(6)
	t.main.world.enter_zone("quarry", Sill.sq([73.2, 50.0]))
	await t.step(6)
	t.check(Run.E.filter(func(e): return e.get_meta("night", false)).size() == 3, "and the barrier has visitors")


func _s_ring() -> void:
	# with the ring already closed, what was under it is shut
	await _on("quiet")
	QuarrySecrets._d().home = true
	Sill.shove()
	Sill.send("quiet", true)
	t.main.world.enter_zone("quarry", QuarrySecrets.sq(SecretData.RING) + Vector2(0, 30))
	await t.step(6)
	_ready_()
	t.check(Run.talk_to == "secret:shut", "the way down is grass: %s" % Run.talk_to)


func _s_gate() -> void:
	for how in ["cut_laid", "found_laid", "quiet_laid", "cracked"]:
		await _on(how)
		P.position = Sill.sill_at()
		await t.step(3)
		Sill.use(Run.talk_to)
		t.check(Sill.live._say.get("text", "") == W.LAID[how.trim_suffix("_laid")], "%s: %s" % [how, Sill.live._say.get("text", "")])
		var said := _hear("gate_sergeant")
		t.check(said.text == W.A_PAY[how.trim_suffix("_laid")], "and what she says")
		_say_(said, W.Q_PAY)
		await t.step(5)
		t.check(Run.talk_to != "sill:look", "then it leaves you alone")


func _s_walks() -> void:
	await _on("quiet_laid")
	Sill._d().seen = true
	Sill.pay()
	var x := Sill.sill_at().x
	for k in 3:
		t.main.world.enter_zone("rise", Vector2(3200, 1152))
		await t.step(3)
		Save.d.played += 100
		t.main.world.enter_zone("capgate", D.SILL + Vector2(-190, 0))
		await t.step(3)
		_ready_()
	t.check(is_equal_approx(x - Sill.sill_at().x, D.PALM * 3), "a hand further out each time: %.0f" % (x - Sill.sill_at().x))
	P.position = Sill.sill_at()
	await t.step(3)
	Sill.use(Run.talk_to)
	t.check(Sill.live._say.text in W.MOVED, "and you notice")


func _s_broke() -> void:
	await _on("broke")
	P.position = D.SILL
	await t.step(3)
	Sill.use(Run.talk_to)
	t.check(Sill.live._say.text == W.BROKE, "weeks later it is in two")
	t.check(_hear("gate_sergeant").text == W.A_BROKE, "and she knows you knew")
	t.check(_s().broke and People.noted("gate_sergeant", "sill_broke"), "it is written down")


func _s_rusk() -> void:
	await _on("found_laid")
	await _until(func(): return Run.people.carter.at.distance_to(D.RUSK) < 10, 900)
	t.check(Run.people.carter.at.distance_to(D.RUSK) < 10, "Rusk is by the gate: %s" % Run.people.carter.at)
	var said := _hear("carter")
	t.check(said.text.contains(str(_s().number)), "he knows the number: %s" % said.text.left(50))
	_say_(said, W.Q_FOUND)
	t.check(_s().rusk and Sill.home("carter") == null, "and then goes back to his yard")
	Run.dialog_next = {}


## If three of them are dead there is still somebody for each thing.
func _s_late() -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	Sill.rehearse(t.main.world, "cut")
	OpenDoor._d().dead = ["ansel", "roald", "merrin", "aila"]
	t.main.world.enter_zone("quarry", Sill.sq(D.CHALKS))
	await t.step(6)
	_ready_()
	t.check(Sill.chalk() == "jory", "Jory has the chalk")
	t.check(_hear("jory").text.contains(W.J_ALONE), "and does the wedges, alone: %s" % _hear("jory").text.right(60))
	_s().cut = "bench"
	t.check(_hear("jory").text == W.M_HERE[2], "and, those done with, the six")
	t.check(_say_(_hear("berit"), W.Q_ASIDE).options.size() == 2, "Berit stands there by herself")
	Run.dialog_next = {}


# ---------------------------------------------------------------- pictures

func _shots(name: String) -> void:
	Run.banner.t = 0.0
	await t.step(30)
	await t.shot("sill-%s.png" % name)
func _s_look_gate() -> void:
	for how in ["ask", "cut_laid", "found_laid", "quiet_laid", "cracked", "broke"]:
		await _on(how)
		if how == "quiet_laid":
			_s().out = 5
		P.position = Sill.sill_at() + Vector2(-64 if how == "quiet_laid" else 118, 0)
		await _shots("gate-" + how)
func _s_look_cut() -> void:
	await _begin()
	P.position = Sill.wedge(3) + Vector2(0, -60)
	for i in D.WEDGES: Sill.live._wet(i, .3 + .1 * (i % 3), "water")
	Sill.live._wet(6, .5, "water")
	await t.step(100)
	await _shots("cut-1")
	Sill.live._ends(true)
	await t.step(60)
	await _shots("cut-2")
	_say_(_hear("jory"), W.Q_SEND)
	await _shots("cut-3")
	t.main.world.enter_zone("quarry", Sill.sq(D.BANK) + Vector2(0, -130))
	await t.step(6)
	_ready_()
	await _shots("cut-4")
	await _on("cut")
	_s().cut = "bench"
	t.main.world.enter_zone("quarry", Sill.sq(D.BENCH) + Vector2(40, 100))
	await t.step(6)
	_ready_()
	await _shots("bench")
func _s_look_stones() -> void:
	await _on("stones")
	_s().sound = 2
	for k in [[0, -1.9], [0, 1.9], [4, .4], [2, 1.0]]:
		var q: Array = D.STONES[k[0]]
		P.position = Sill.sq(q) + Vector2(k[1] * 48, 84)
		await t.step(20)
		Run.banner.t = 0.0
		Sill.live._knock(k[0], k[1])
		await t.step(20)
		await t.shot("sill-stone-%d-%d.png" % [k[0], int(k[1] * 10)])
	_say_(_which(31), W.Q_SURE)
	Run.dialog_next = {}
	t.main.world.enter_zone("quarry", Sill.sq(D.STONES[2]) + Vector2(-80, -110))
	await t.step(6)
	_ready_()
	await _shots("stone-gone")
func _s_look_quiet() -> void:
	await _on("quiet")
	P.position = Sill.sq(D.QUIET) + Vector2(110, 120)
	await _shots("quiet-1")
	Sill.shove()
	await t.step(20)
	await _shots("quiet-2")
	Sill.send("quiet", true)
	t.main.world.enter_zone("quarry", Sill.sq(D.HOME))
	await t.step(6)
	_ready_()
	await _shots("quiet-3")

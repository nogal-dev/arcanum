extends RefCounted
## "One is missing" (v0.157), part by part. node tools/godot/test.mjs missing [ask | cut | ragna | sled | block | beat | leads | shore | ends | look]

const PARTS := ["ask", "cut", "ragna", "sled", "block", "beat", "leads", "shore", "ends", "look", "cast"]
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "rime", Vector2(108, 63) * 48, {})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _go(what: String, first := "alive:solveig") -> void:
	Run.dialog_next = {}
	Missing.rehearse(t.main.world, what, first)
	for e in Run.E.duplicate(): if e.trouble == "": e.position = Vector2(9000, 300)
	await t.step(20)


func _say(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
## Choose by the words: what it says next, or {}.
func _pick(d: Dictionary, q: String) -> Dictionary:
	for o in d.options: if o.label.begins_with(t.main.tr(q).split("{")[0]):
		o.fn.call()
		var n := Run.dialog_next
		Run.dialog_next = {}
		return n
	t.check(false, "no «%s» in %s" % [q, d.options.map(func(o): return o.label)])
	return {}
func _on(d: Dictionary, n: int) -> Dictionary:
	for i in n: d = _pick(d, d.options[0].label)
	return d
func _has(d: Dictionary, q: String) -> bool: return d.options.any(func(o): return o.label == t.main.tr(q))


func _ask() -> void:
	await _go("call")
	t.check(Missing.calls() and Missing.home("leif") != null, "Leif waits for you")
	var d := _on(_say("leif"), 4)
	t.check(_has(d, MissingWords.Q_GO), "and tells you: %s" % d.text.left(40))
	_pick(d, MissingWords.Q_GO)
	t.check(Missing.state() == "told" and Save.d.quests.missing.state == "active" and Missing.now() != "", "it begins")
	t.check(ZoneMarks.away("torvald") and not ZoneMarks.away("ragna"), "he isn't here, she is")
	t.check(_say("ragna").text != "" and Missing.near(Missing.sq(MissingData.CUT)) == "missing:cut", "she denies it; the cut can be looked at")
	await _go("call")
	Save.d.first.state = "met"
	t.check(not Missing.calls() and Missing.near(Missing.sq(MissingData.CUT)) == "", "not before the first one is out")


func _cut() -> void:
	for from in ["call", "told"]:
		await _go(from)
		Run.P.position = Missing.sq([78.4, 32.6])
		await t.step(10)
		t.check(Run.talk_to == "missing:cut", "%s: at the cut (%s)" % [from, Run.talk_to])
		await t.tap("interact")
		await t.step(30)
		var s = t.main.front.scene
		t.check(s != null and s.what == "cut", "from the front")
		if s == null: return
		await t.shot("missing-cut.png")
		for k in ["small", "marks", "long"]:
			s.at = k
			await t.tap("interact")
			t.check(s._said == k and Missing.state() != "found", "%s says its thing" % k)
		s.at = "scarf"
		await t.tap("interact")
		await t.step(6)
		await t.shot("missing-scarf.png")
		t.check(Missing.state() == "found" and Save.d.quests.has("missing"), "the end of the scarf")
		t.main.front.close()
		await t.step(20)


func _ragna() -> void:
	var W := MissingWords
	await _go("found")
	var d := _on(_say("ragna"), 2)
	t.check(_has(d, W.Q_FISH) and _has(d, W.Q_SEEN.solveig) and not _has(d, W.Q_HER) and not _has(d, W.Q_ALIVE), "the fish, whoever came out, not her daughter yet")
	d = _on(_pick(d, W.Q_FISH), 1)
	t.check(Missing.how() == "won" and Missing.state() == "race", "convinced: %s" % d.text.left(30))
	t.check(not Missing.absent("ragna"), "she stays")
	await _go("found", "dead:yrsa")
	Save.d.drop.fish = ""
	d = _on(_say("ragna"), 2)
	t.check(not _has(d, W.Q_FISH) and _has(d, W.Q_ALIVE), "with a dead one and no fish there is only your word")
	d = _pick(d, W.Q_ALIVE)
	t.check(d.text == t.main.tr(W.R_DEAD) and not _has(d, W.Q_ALIVE) and Missing.state() == "found", "and it isn't enough")
	d = _say("sunniva")
	_on(d, 2)
	t.check(Missing._d().her, "Sunniva knows the stitch")
	await t.step(30)
	t.check(Missing.home("sunniva") != null, "and comes along")
	d = _pick(_on(_say("ragna"), 2), W.Q_HER)
	d = _on(d, 2)
	t.check(Missing.how() == "won", "she wins her over")
	await _go("found")
	d = _pick(_on(_say("ragna"), 2), W.Q_SHARE)
	_pick(_pick(d, W.Q_BACK), W.Q_OUT)
	t.check(Missing.how() == "forced" and ZoneMarks.away("ragna"), "thrown out, she is gone")
	await _go("found")
	var c := Purse.coins()
	var k := Karma.value()
	_pick(_pick(_on(_say("ragna"), 2), W.Q_SHARE), W.Q_TAKE_IT)
	t.check(Missing.end() == "sold" and Purse.coins() == c + MissingData.SHARE and Karma.value() < k and Save.d.quests.missing.state == "done", "sold")


func _sled() -> void:
	var W := MissingWords
	await _go("race")
	var a := Missing.sled_at(Missing.w.sled)
	await t.step(60)
	t.check(Missing.sled_at(Missing.w.sled).x > a.x + 10, "it goes")
	for i in 40: t.check(Pulse.on_lake(Missing.sled_at(Missing.way_long() * i / 39)), "on the ice all the way (%d)" % i) if not Pulse.on_lake(Missing.sled_at(Missing.way_long() * i / 39)) else null
	print("      it takes %.0f seconds" % (Missing.way_long() / MissingData.PACE))
	Run.P.position = Missing.sled_at(Missing.w.sled) + Vector2(20, -80)
	await t.step(6)
	t.check(Run.talk_to == "missing:sled", "beside it (%s)" % Run.talk_to)
	await t.shot("missing-sled.png")
	await t.tap("interact")
	await t.step(10)
	t.check(Run.mode != "play", "they talk")
	t.main.dialog.close()
	var d := _say("missing:sled")
	t.check(_has(d, W.Q_PASS), "you could let them go")
	d = _on(d, 2)
	_on(d, 1)
	t.check(Missing.state() == "push" and Missing.w.body != null, "the block is on the ice")
	await _go("race")
	Missing.w.sled = Missing.way_long() - 2
	await t.step(20)
	t.check(Missing.end() == "late" and Save.d.quests.missing.state == "done", "too late")
	await _go("race")
	_pick(_say("missing:sled"), W.Q_PASS)
	t.check(Missing.end() == "let" and not ZoneMarks.away("ragna") == false, "let go")
	await _go("stopped")
	var s: float = Missing.w.sled
	await t.step(60)
	t.check(Missing.w.sled == s, "with the horn it stands still")
	_on(_say("missing:sled"), 3)
	t.check(Missing.state() == "push" and Missing.helped(), "and they help")
	# seen on the river before asking her anything
	await _go("found")
	Run.P.position = Missing.sq([136, 93.4])
	await t.step(6)
	t.check(Run.talk_to == "missing:sled", "you can go straight to it")


func _block() -> void:
	await _go("push")
	var p := Missing.block()
	for el in ["wind", "water", "earth", "steam", "fire", "plant"]:
		await _go("push")
		p = Missing.block()
		Run.P.position = p + Vector2(130, 0)
		Missing.w.at = -9.0
		Missing.hit(Missing.w.e, el, "orb")
		for i in 240: await t.step(1)
		var far := p.x - Missing.block().x
		print("      %s: %.0f, ice %.2f, wet %.0f" % [el, far, Missing._d().coat, Missing.w.wet])
		t.check((far > 8) == MissingData.SHOVES.has(el), "%s %s it" % [el, "moves" if MissingData.SHOVES.has(el) else "doesn't move"])
	for what in ["push", "helped"]:
		await _go(what)
		p = Missing.block()
		Run.P.position = p + Vector2(MissingData.HALF.x + 24, 0)
		await t.step(6)
		t.check(Grip.target.get("what", "") == "push", "%s: hands on it" % what)
		await t.tap("interact")
		t.main.world.test_input = {"move": Vector2.LEFT}
		await t.step(120)
		t.main.world.test_input = {}
		print("      %s by hand: %.0f in two seconds" % [what, p.x - Missing.block().x])
		t.check(p.x - Missing.block().x > 60, "%s: it goes" % what)
		if what == "helped": await t.shot("missing-helped.png")
		Grip.let_go()
	# against the shore it stays on the ice
	await _go("push")
	for i in 5:
		Run.P.position = Missing.block() + Vector2(0, 130)
		Missing.w.at = -9.0
		Missing.hit(Missing.w.e, "wind", "orb")
		await t.step(60)
	t.check(Pulse.on_lake(Missing.block()), "it doesn't leave the ice")


func _beat() -> void:
	await _go("push")
	var d := Missing._d()
	Pulse.w.t = 1.0
	Missing.w.pt = 1.0
	d.coat = .3
	Pulse.w.t = PulseData.EVERY - .05
	await t.step(12)
	t.check(absf(d.coat - .7) < .03, "dry, some of it comes back (%.2f)" % d.coat)
	d.coat = .2
	Missing.hit(Missing.w.e, "water", "orb")
	Pulse.w.t = PulseData.EVERY - .05
	await t.step(12)
	t.check(d.coat > .97, "wet, all of it (%.2f)" % d.coat)
	Missing.w.at = -9.0
	Missing.hit(Missing.w.e, "fire", "orb")
	t.check(d.coat < .75, "fire melts it")
	d.coat = .01
	Pulse.w.t = 1.0
	await t.step(60)
	t.check(Missing.w.bare > 0 and d.light == MissingData.LIGHT, "his face is out")
	Missing.w.bare = MissingData.BARE - .1
	await t.step(20)
	t.check(d.light == MissingData.LIGHT - 1, "and it costs him")
	await t.shot("missing-bare.png")
	t.check(absf(d.coat) < .1, "bare")
	d.light = 1
	Missing.w.bare = MissingData.BARE - .1
	await t.step(20)
	t.check(d.end == "dead" and Missing.state() == "push", "until there is nothing left, and you still bring him home")


func _leads() -> void:
	await _go("last")
	Pulse.w.holes.clear()
	Pulse.w.t = 2.0
	await t.step(3)
	Pulse.w.t = MissingData.OPENS - 1.0
	await t.step(20)
	await t.shot("missing-creaks.png")
	await t.step(60)
	t.check(Pulse.w.holes.size() >= 11, "the ice opens (%d)" % Pulse.w.holes.size())
	for row in MissingData.LEADS: for q in row: if not Pulse.on_lake(Missing.sq(q)): print("      off the ice: %s" % [q])
	Missing._go(Missing.sq(MissingData.LEADS[1][3]))
	await t.step(30)
	t.check(Missing.floating() and Missing.w.wet > 0, "in it, it floats and gets wet")
	await t.shot("missing-lead.png")
	var p := Missing.block()
	Missing.w.at = -9.0
	Missing.hit(Missing.w.e, "wind", "orb")
	await t.step(30)
	t.check(p.distance_to(Missing.block()) < 1, "and doesn't move")
	Pulse.w.t = PulseData.EVERY - .05
	await t.step(240)
	t.check(not Missing.floating() and Missing._d().coat > .8, "the beat shuts it (%.2f)" % Missing._d().coat)


func _shore() -> void:
	await _go("push")
	Missing._d().at = [MissingData.LAND[0], MissingData.LAND[1] + 3.4]
	await t.step(6)
	print("      at the shore: %s" % Missing.state())
	await _go("home")
	Run.P.position = Missing.block() + Vector2(90, 20)
	t.check(Missing.near(Run.P.position) == "missing:open", "you can uncover him")
	Pulse.w.t = PulseData.EVERY - 3
	Missing.w.pt = Pulse.w.t
	Missing.use("missing:open")
	await t.step(260)
	t.check(Missing.state() == "home" and Missing._d().light == MissingData.LIGHT - 1, "just before a beat it goes wrong")
	Pulse.w.t = 1.0
	Missing.w.pt = 1.0
	Missing.use("missing:open")
	await t.step(200)
	await t.shot("missing-out.png")
	await t.step(int(MissingData.THAWS * 60) - 160)
	t.check(Missing.state() == "woken" and Missing.end() == "alive", "just after, he is out")
	await t.step(60)
	t.check(not ZoneMarks.away("torvald"), "and stands there")
	await t.shot("missing-woken.png")
	var d := _on(_say("sunniva"), 6)
	d.options[0].fn.call()
	t.check(Missing.state() == "done" and Save.d.quests.missing.state == "done", "it ends")


func _ends() -> void:
	for end in ["alive", "dead", "sold", "let", "late"]:
		await _go(end)
		t.check(Missing.end() == end and Missing.now() != "" and Missing.notes().size() >= 3, "%s: %s" % [end, Missing.now()])
		if end in ["let", "late", "sold"]:
			var d := _say("sunniva")
			var truth: String = MissingWords.Q_LATE if end == "late" else MissingWords.Q_LET
			t.check(_has(d, truth) and _has(d, MissingWords.Q_LIE), "she asks")
			_pick(d, MissingWords.Q_LIE if end == "sold" else truth)
			t.check(Missing._d().said == {"sold": "lie", "let": "let", "late": "late"}[end], "you answer")
		for id in ["leif", "sunniva", "ragna", "torvald", "gro", "ilse", "eskil", "anders"]:
			if not ZoneMarks.away(id): for i in 2: t.check(_say(id).text != "", "%s %s" % [end, id]) if _say(id).text == "" else null
		t.check(ZoneMarks.away("torvald") == (end != "alive"), "he is %s" % ("here" if end == "alive" else "not"))
		People.sync()


func _look() -> void:
	await _go("call")
	await t.shot("missing-call.png")
	await _go("her")
	await t.step(120)
	await t.shot("missing-ragna.png")
	await _go("stopped")
	Run.P.position = Missing.sq([137, 92.6])
	await t.step(60)
	await t.shot("missing-stopped.png")
	await _go("home")
	await t.step(90)
	await t.shot("missing-home.png")
	await _go("dead")
	await t.shot("missing-dead.png")
	await _go("alive")
	Run.P.position = Missing.sq([106, 65])
	await t.step(60)
	await t.shot("missing-lives.png")
	await _go("last")
	Run.P.position = Missing.block() + Vector2(80, 40)
	await t.step(200)
	await t.shot("missing-block.png")


## The same with real orbs, from where you would stand.
func _cast() -> void:
	for el in ["wind", "water", "earth"]:
		await _go("push")
		Save.d.xp[el] = maxf(Save.d.xp.get(el, 0), Rules.xp_for_level(el, 6))
		Rules.invalidate()
		Save.d.slots[0] = {"el": el, "form": "orb"}
		var p := Missing.block()
		Run.P.position = p + Vector2(130, 6)
		Run.P.mana = Run.P.max_mana
		await t.step(30)
		t.main.world.test_input = {"aim": p}
		await t.tap("cast_1")
		await t.step(20)
		print("      %s: flying %d, talk «%s», cds %s" % [el, Run.PR.size(), Run.talk_to, Run.cds])
		await t.step(160)
		t.main.world.test_input = {}
		t.check(p.x - Missing.block().x > 25, "%s orb pushes it: %.0f" % [el, p.x - Missing.block().x])

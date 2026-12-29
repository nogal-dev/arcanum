extends RefCounted
## The adventurers' guild (v0.168), part by part.
## node tools/godot/test.mjs adventurers [door | trial | middle | fallen | dark | board | clear | carry | hive | corwen | bleed | wenzel | paid | roswitha | told | spots | look | lookpit | lookout] [es]

const PARTS := ["door", "trial", "middle", "fallen", "dark", "board", "clear", "carry", "hive", "corwen", "bleed", "wenzel", "paid", "roswitha", "told", "spots", "look", "lookpit", "lookout", "high"]
const D := preload("res://data/adventurer_data.gd")
const W := preload("res://data/adventurer_words.gd")
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _go(what: String) -> void:
	Run.dialog_next = {}
	Adventurers.rehearse(t.main.world, what)
	await t.step(20)
	t.player().hp = t.player().max


func _key() -> void:
	Input.action_press("interact")
	var e := InputEventAction.new()
	e.action = "interact"
	e.pressed = true
	Input.parse_input_event(e)
	await t.step(3)
	Input.action_release("interact")
	await t.step(3)


func _say(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _has(d: Dictionary, q: String) -> bool: return d.options.any(func(o): return o.label.begins_with(t.main.tr(q).split("{")[0]))
func _pick(d: Dictionary, q: String) -> Dictionary:
	for o in d.options: if o.label.begins_with(t.main.tr(q).split("{")[0]):
		o.fn.call()
		var n := Run.dialog_next
		Run.dialog_next = {}
		return n
	t.check(false, "no «%s» in %s" % [q, d.options.map(func(o): return o.label)])
	return {"text": "", "options": []}
func _pay(id: String) -> Dictionary: return _pick(_say("odile"), W.PAPERS[id][0] + ": it's done") if TranslationServer.get_locale() == "en" else {"text": "", "options": []}
func _kill(all: Array) -> void:
	for e in all.duplicate(): if is_instance_valid(e):
		var k := 0
		while is_instance_valid(e) and e.hp > 0 and k < 60:
			Combat.hit_enemy(e, 400.0, "steel", Rules.mods_for("steel", "orb"), {"form": "orb"})
			k += 1
			await t.step(1)
	await t.step(10)
func _money() -> int: return Purse.coins()


## In from the street, down the stairs, and out again.
func _door() -> void:
	await _go("house")
	var P: Player = t.player()
	P.position = Vector2(2022, 3440)
	await t.step(60)
	await t.shot("adv_front.png")
	t.check(Run.zone.id == "capgate", "you are at its door")
	await _key()
	await t.step(60)
	t.check(Run.zone.id == D.HALL, "the button takes you in (%s)" % Run.zone.id)
	for id in ["marshal", "odile", "hobb", "lisbet", "garrod"]: t.check(not _say(id).options.is_empty(), "%s has something to say" % id)
	t.check(_say("odile").text == t.main.tr(W.O_NEW), "with no badge, no paper")
	for id in ["marshal", "odile", "hobb", "lisbet", "garrod"]:
		var n: Dictionary = Quests._npc(id)
		var ok := false
		for k in 24: if not Run.zone.bad_step(Vector2(n.x, n.y) + Vector2.from_angle(TAU * k / 24) * 54, 13): ok = true
		t.check(ok, "you can get to %s" % id)
	P.position = Vector2(1181, 545)
	Input.action_press("move_down")
	await t.step(40)
	Input.action_release("move_down")
	await t.step(40)
	t.check(Run.zone.id == D.PIT, "the stairs go down to the pit (%s)" % Run.zone.id)
	P.position = Vector2(912, 1010)
	Input.action_press("move_up")
	await t.step(40)
	Input.action_release("move_up")
	await t.step(40)
	t.check(Run.zone.id == D.HALL, "and up again (%s)" % Run.zone.id)


func _accept() -> void:
	await _go("house")
	await t.main.world.enter_zone(D.HALL, Vector2(400, 560))
	await t.step(20)
	var d := _pick(_say("marshal"), W.Q_JOIN)
	_pick(d, W.Q_YES)
	t.check(Quests.asks(Quests.def(D.BADGE)) != "" and Adventurers._d().trial == "on", "the trial is on")
	await t.main.world.enter_zone(D.PIT, Vector2(912, 1000))
	await t.step(20)


func _open(i: int) -> void:
	t.player().position = Adventurers.gate_at(i) + Vector2(0, 40)
	await t.step(6)
	t.check(Run.talk_to == "adv:gate-%d" % i, "gate %d can be raised (%s)" % [i, Run.talk_to])
	await _key()
	t.check(Adventurers.fighting(), "and something comes out")
	t.check(not Run.safe(), "you can cast in there")


func _trial() -> void:
	await _accept()
	t.check(Quests._npc("marshal").size() > 0 and not Adventurers.absent("marshal", Run.zone), "he is down here")
	for i in [0, 2]:
		await _open(i)
		t.check(Run.E.filter(func(e): return e.has_meta("pit")).size() == D.BEHIND[i].size(), "all of them")
		await _kill(Adventurers.w.fight.all)
		t.check(Adventurers._d().won.has(i), "gate %d is won" % i)
	t.check(Save.d.quests[D.BADGE].state == "ready", "it is his to say now")
	var money := _money()
	var d := _say("marshal")
	t.check(d.text == t.main.tr(W.M_LEFT), "he saw what you left shut")
	_pick(d, W.Q_BADGE)
	await t.step(30)
	t.check(Adventurers.badge() == "D" and Save.d.quests[D.BADGE].state == "done", "and you have the badge")
	t.check(_money() == money + PurseData.PAY.badge, "and what it pays (%d)" % (_money() - money))
	t.check(Commission.notes(D.BADGE).size() >= 2, "the notes tell what the ground said")
	t.player().position = Adventurers.gate_at(1) + Vector2(0, 40)
	await t.step(6)
	t.check(Run.talk_to == "", "nobody raises the third one afterwards")


func _middle() -> void:
	await _accept()
	await _open(1)
	var e: Enemy = Adventurers.w.fight.all[0]
	t.check(e.tier == "elite", "the middle one is an elite")
	await _kill([e])
	await _open(0)
	await _kill(Adventurers.w.fight.all)
	t.check(_say("marshal").text == t.main.tr(W.M_OPENED), "he gives it you all the same, and tells you off")


func _fallen() -> void:
	await _accept()
	await _open(1)
	await t.step(60)
	t.player().hp = 0
	t.main.world.respawn()
	await t.step(30)
	t.check(Run.zone.id == D.PIT and t.player().position.distance_to(Adventurers.sq(D.BENCH)) < 60, "you wake on the bench")
	t.check(not Adventurers.fighting() and not Adventurers.w.gates[1].open, "and the gate is shut again")
	t.check(Run.E.filter(func(e): return e.has_meta("pit")).is_empty(), "with what was behind it")


func _dark() -> void:
	await _go("house")
	Save.d.karma = -40.0
	await t.main.world.enter_zone(D.HALL, Vector2(400, 560))
	t.check(_say("marshal").text == t.main.tr(W.M_DARK), "he won't have you")
	Save.d.karma = 0.0
	t.check(_say("marshal").text != t.main.tr(W.M_DARK), "and will when you are somebody else")


func _board() -> void:
	await _go("board")
	await t.step(5)
	t.check(Run.talk_to == "" or Run.talk_to == "adv:board", "in the hall")
	t.player().position = Adventurers.sq(D.AT_BOARD)
	await t.step(5)
	t.check(Run.talk_to == "adv:board", "you can look at the board")
	await _key()
	await t.step(50)
	var f = t.main.front.scene
	t.check(f is FrontBoard, "from the front")
	if not f is FrontBoard: return
	await t.shot("adv_board" + ".png")
	var up: Array = Adventurers._d().up
	t.check(up.size() == 5, "five papers of rank D (%s)" % [up])
	f.at = up[0]
	f.press()
	await t.step(30)
	await t.shot("adv_paper" + ".png")
	f.press()
	await t.step(60)
	t.check(Adventurers.mine(up[0]).get("state", "") == "on" and f.big == "", "you tear it off and it is yours")
	t.check(not f.spots.has(up[0]) and f._nails.size() == 1, "and its nail is left")
	f.at = "deaf"
	f.press()
	await t.step(30)
	await t.shot("adv_deaf" + ".png")
	f.press()
	t.check(f.big == "deaf", "one of rank C is only to be read")
	t.check(f.back() and f.big == "", "B puts it back")
	for id in up.slice(1): if Adventurers.bars(id) == "": Adventurers.take(id)
	t.check(Adventurers._d().mine.size() <= D.HOLDS, "three at most")
	Save.d.played += KarmaData.DAY
	Adventurers.deal()
	t.check(not up.any(func(id): return Adventurers._d().mine.has(id) and Adventurers._d().up.has(id)), "the next day, others")
	t.main.front.close()
	await t.step(20)
	t.check(Quests.asks(Quests.def("board")).length() > 10, "the journal says what you carry: %s" % Quests.asks(Quests.def("board")))
	var d := _pick(_say("odile"), W.Q_BACK)
	var n: int = Adventurers._d().mine.size()
	d.options[0].fn.call()
	Run.dialog_next = {}
	t.check(Adventurers._d().mine.size() == n - 1, "and she takes one back")
	# (every paper says something, and fits)
	for id in W.PAPERS: t.check(W.PAPERS[id].size() == 4, id)
	for id in D.JOBS: t.check(W.PAPERS.has(id), "%s has its paper" % id)


func _clear() -> void:
	for id in D.JOBS: if D.JOBS[id].kind == "clear":
		await _go("board")
		Adventurers.take(id)
		var at := Adventurers.sq(D.JOBS[id].rag)
		await t.main.world.enter_zone(D.JOBS[id].zone, at + Vector2(0, 200))
		await t.step(15)
		var pack: Array = Adventurers.w.pack[id]
		t.check(pack.size() == D.JOBS[id].foes.reduce(func(a, f): return a + int(f[1]), 0), "%s: %d of them" % [id, pack.size()])
		t.check(pack.all(func(e): return e.position.distance_to(at) < 260), "%s: round the rag" % id)
		t.player().iframes = 30.0
		t.player().position = Adventurers._free(at, 14)
		await t.step(4)
		t.check(Run.talk_to == "adv:rag-" + id, "%s: you can reach the rag (%s)" % [id, Run.talk_to])
		await _key()
		t.check(Adventurers.active(id), "%s: not while they are there" % id)
		await _kill(pack)
		t.check(Adventurers.mine(id).get("quiet", false), "%s: quiet" % id)
		t.player().position = Adventurers._free(at, 14)
		await t.step(4)
		await _key()
		t.check(Adventurers.mine(id).state == "back", "%s: the rag is yours" % id)
	var money := _money()
	await t.main.world.enter_zone(D.HALL, Vector2(700, 300))
	_pay("ledge")
	t.check(_money() - money == D.JOBS.ledge.pay, "and she pays (%d)" % (_money() - money))
	t.check(not Adventurers._can("ledge"), "it doesn't go up again the same day")
	t.check(Save.d.quests.board.state == "done", "with none left, the page is shut")
	Adventurers.take("hole")
	t.check(Save.d.quests.board.state == "active", "and opens with the next")


func _carry() -> void:
	await _go("carry")
	await t.main.world.enter_zone("quarry", Vector2(118, 162) * 48)
	await t.step(10)
	t.check(Adventurers.bars("eggs") == W.ONE_PARCEL, "one parcel at a time")
	for i in 2:
		t.player().iframes = 0.0
		Combat.hit_player(1.0, "earth", null, {"x": 0.0, "y": 0.0})
		await t.step(70)
	var n: int = Adventurers.mine("flasks").n
	t.check(n == 4, "two blows, two flasks (%d left)" % n)
	await t.main.world.enter_zone("hub", Vector2(1500, 1500))
	await t.step(10)
	var d := _say("ysolde")
	t.check(d.text == t.main.tr(W.TO.ysolde[1]), "Ysolde takes what there is")
	_pick(d, W.LEFT)
	t.check(Adventurers.parcel() == "" and _say("ysolde").text != t.main.tr(W.TO.ysolde[1]), "and that's that")
	await t.main.world.enter_zone(D.HALL, Vector2(700, 300))
	var money := _money()
	_pay("flasks")
	t.check(_money() - money == 20, "four of six pay twenty (%d)" % (_money() - money))
	for id in D.JOBS: if D.JOBS[id].kind == "carry":
		var there: Array = WorldData.ZONES[D.JOBS[id].zone].npcs
		t.check(there.any(func(q): return q.id == D.JOBS[id].to), "%s lives where the paper says" % D.JOBS[id].to)


func _hive() -> void:
	await _go("hive")
	await t.main.world.enter_zone("hub", Vector2(1500, 1500))
	await t.step(10)
	var P: Player = t.player()
	var hp := P.hp
	for i in 200: Adventurers._bees(.02)
	t.check(P.hp == hp, "walking, they sleep")
	for i in 340:
		P.running = true
		Adventurers._bees(.02)
	t.check(Adventurers.w.sting > 0 and P.hp < hp, "running, they come out")
	P.running = false
	for i in 200: Adventurers._bees(.02)
	t.check(P.hp > hp * .7, "it hurts, and that's all (%.2f)" % (P.hp / hp))
	_pick(_say("maren"), W.LEFT)
	t.check(Adventurers.mine("hive").state == "back", "Maren has her bees")


func _corwen() -> void:
	for k in 4:
		await _go("board")
		Adventurers._d().lost = k
		Adventurers.take("corwen")
		var s: Dictionary = Adventurers.where("corwen")
		await t.main.world.enter_zone(s.zone, Adventurers.sq(s.at) + Vector2(0, 60))
		await t.step(12)
		var m: Mate = Adventurers.w.people.corwen
		t.check(m.position.distance_to(Adventurers.sq(s.at)) < 90, "%s: he is there" % s.zone)
		t.player().position = m.position + Vector2(0, 44)
		await t.step(4)
		t.check(Run.talk_to == "adv:corwen", "%s: and you can talk to him (%s)" % [s.zone, Run.talk_to])
		_pick(_say("adv:corwen"), W.C_GO)
		await t.step(4)
		t.check(m.mind == "follow", "%s: he comes with you" % s.zone)
		t.player().iframes = 60.0
		t.player().position = Adventurers._free(Adventurers.sq(s.to), 14)
		m.position = Adventurers._free(Adventurers.sq(s.to) + Vector2(90, 0), 14)
		await t.step(10)
		t.check(Adventurers.mine("corwen").state == "back" and Adventurers._d().lost == k + 1, "%s: the road, and he says goodbye" % s.zone)


func _bleed() -> void:
	await _go("corwen")
	var m: Mate = Adventurers.w.people.corwen
	Adventurers._d().mine.corwen.led = true
	m.mind = "follow"
	Mates.hurt(m, 9999.0, "earth", m.position + Vector2(30, 0))
	await t.step(5)
	t.check(m.mind == "down" and Adventurers.calls().has(m), "he is on the ground, and an arrow says where (%s)" % m.mind)
	OpenDoor.dies(m)
	t.check(Adventurers._d().dead and Adventurers.mine("corwen").state == "back", "and he can die")
	await t.main.world.enter_zone(D.HALL, Vector2(700, 300))
	var money := _money()
	t.check(_pay("corwen").text == t.main.tr(W.O_CORWEN_DEAD) and _money() == money, "nobody pays for that")
	t.check(not Adventurers._can("corwen"), "his paper never goes up again")


func _wenzel() -> void:
	await _go("wenzel")
	t.player().position = Adventurers.sq(D.JOBS.wenzel.at) + Vector2(0, 58)
	await t.step(5)
	t.check(Run.talk_to == "adv:wenzel" and not Run.zone.bad_step(t.player().position, 13), "he is at the foot of the gully (%s)" % Run.talk_to)
	_pick(_say("adv:wenzel"), W.W_TAKE)
	await t.main.world.enter_zone(D.HALL, Vector2(700, 300))
	t.check(not _has(_say("marshal"), W.Q_TELL), "Odile first")
	_pick(_pay("wenzel"), W.Q_CUT)
	await t.step(5)
	t.check(Adventurers._d().garrod == "out" and Adventurers.absent("garrod", Run.zone), "Garrod's chair is empty")


func _paid() -> void:
	await _go("rope")
	await t.step(5)
	_pick(_pay("wenzel"), W.Q_FELL)
	var money := _money()
	_pick(_say("garrod"), W.Q_SIXTY)
	t.check(_money() == money + D.ROPE and Karma.value() < 0, "he pays, and you know what you are")
	t.check(not _has(_say("marshal"), W.Q_TELL), "and you have been paid not to say it")
	await _go("rope")
	_pick(_pay("wenzel"), W.Q_FELL)
	_pick(_say("garrod"), W.Q_NO)
	_pick(_say("marshal"), W.Q_TELL)
	t.check(Adventurers._d().garrod == "out", "or you tell the old man after all")


func _roswitha() -> void:
	await _go("roswitha")
	var m: Mate = Adventurers.w.people.roswitha
	t.player().position = m.position + Vector2(0, 46)
	await t.step(4)
	t.check(Run.talk_to == "adv:roswitha", "she is by the huts (%s)" % Run.talk_to)
	_pick(_pick(_say("adv:roswitha"), W.Q_R_FORTY), W.Q_R_NOBODY)
	await t.main.world.enter_zone(D.HALL, Vector2(700, 300))
	var money := _money()
	_pick(_pay("roswitha"), W.Q_ROS_HID)
	t.check(_money() == money and Karma.value() > 0, "nobody pays you for that")
	_pick(_say("lisbet"), W.Q_TAKE)
	t.check(_money() == money + D.SISTER, "but her sister")
	t.check(not _has(_say("lisbet"), W.Q_TAKE), "once")


func _told() -> void:
	await _go("board")
	Adventurers.take("roswitha")
	Adventurers._back("roswitha")
	var money := _money()
	_pick(_pay("roswitha"), W.Q_ROS_TOLD)
	t.check(_money() == money + D.JOBS.roswitha.pay, "he pays on time")
	t.check(_say("lisbet").text != t.main.tr(W.LISBET_TOLD), "nothing yet")
	Save.d.played += KarmaData.DAY * 1.2
	t.check(_say("lisbet").text == t.main.tr(W.LISBET_TOLD) and _say("lisbet").text == t.main.tr(W.LISBET_COLD), "a day later, she knows")
	t.check(Commission.notes("board").any(func(n): return n[0] == W.NOTE_ROS_TOLD), "and it is in your notes")


## Everything stands on ground you can get to.
func _spots() -> void:
	for id in D.JOBS:
		var j: Dictionary = D.JOBS[id]
		if j.kind in ["carry", "hunt", "alive", "escort"] or id in SeekData.IDS: continue
		for s in j.get("spots", [j]):
			await t.main.world.enter_zone(s.zone, Adventurers.sq(s.at if s.has("at") else s.rag))
			await t.step(3)
			Adventurers.w = {"zone": Run.zone, "people": {}, "pack": {}, "t": 0.0}
			for k in ["at", "rag", "to"]: if s.has(k):
				var p := Adventurers.sq(s[k])
				var d := Adventurers._free(p, 14).distance_to(p)
				t.check(d < 40, "%s %s in %s is on open ground (%.0f)" % [id, k, s.zone, d])


# ---------------------------------------------------------------- only pictures

func _look() -> void:
	await _go("board")
	Adventurers._d().up = ["hole", "stakes", "corwen", "wenzel"]
	Adventurers._d().day = Adventurers.today()
	t.player().position = Vector2(700, 480)
	await t.step(90)
	await t.shot("adv_hall" + ".png")
	for id in ["corwen", "roswitha", "flasks", "eggs", "hive", "wenzel", "stakes", "chair", "horses", "willows", "wheels"]:
		Adventurers._d().up = [id if D.JOBS.has(id) else "hole", "lampglass", "eggs", "horses"]
		Run.front_now = "board"
		await t.step(60)
		var f = t.main.front.scene
		if id == "chair": f.spots["chair"] = Rect2(700, 500, 200, 200)
		f.at = id
		f.press()
		await t.step(30)
		await t.shot("adv_p_" + id + ".png")
		t.main.front.close()
		await t.step(25)


func _lookpit() -> void:
	await _go("trial")
	t.player().position = Vector2(15, 12.5) * 48
	await t.step(60)
	await t.shot("adv_pit" + ".png")
	for i in 3:
		t.player().position = Adventurers.gate_at(i) + Vector2(0, 150)
		await t.step(50)
		await t.shot("adv_gate%d.png" % i)
	Adventurers._raise(0)
	await t.step(70)
	await t.shot("adv_fight" + ".png")


func _lookout() -> void:
	for q in [["clear", "adv_rag"], ["wenzel", "adv_wenzel"], ["roswitha", "adv_ros"], ["corwen", "adv_corwen"], ["carry", "adv_parcel"], ["hive", "adv_hive"]]:
		await _go(q[0])
		t.player().iframes = 30.0
		if q[0] == "clear": t.player().position = Adventurers.sq(D.JOBS.hole.rag) + Vector2(0, 150)
		if q[0] == "corwen": t.player().position = Adventurers.sq(Adventurers.where("corwen").at) + Vector2(0, 110)
		await t.step(70)
		await t.shot(q[1] + ".png")


## With a C: what hangs on the right is yours to take, and changes.
func _high() -> void:
	await _go("high")
	Adventurers._d().mine = {}
	t.main.world.enter_zone(D.HALL, Adventurers.sq(D.AT_BOARD))
	await t.step(5)
	var up := Adventurers.above()
	t.check(up.size() == 2 and up[0] == "heap", "two papers of rank C, the Heap first (%s)" % [up])
	t.check(Adventurers._d().up.size() >= 4 and not Adventurers._d().up.any(func(id): return Adventurers.job(id).get("rank", "D") == "C" or id == "deaf"), "and those of rank D (%s)" % [Adventurers._d().up])
	await _key()
	await t.step(50)
	var f = t.main.front.scene
	await t.shot("adv_high.png")
	f.at = up[1]
	f.press()
	await t.step(30)
	await t.shot("adv_high_paper.png")
	f.press()
	await t.step(60)
	t.check(Adventurers.active(up[1]) and not f.spots.has(up[1]), "you tear one off")
	t.main.front.close()
	await t.step(20)
	var seen := {}
	Adventurers._d().mine = {}
	Adventurers._d().hunts["heap"] = "dead"
	Adventurers._d().done["heap"] = [1, 0]
	for i in 4:
		Save.d.played += KarmaData.DAY
		Adventurers.deal()
		for id in Adventurers.above(): seen[id] = true
	t.check(seen.has("spikes") and seen.has("woodcut") and seen.has("ledge") and not seen.has("heap"), "they go round (%s)" % [seen.keys()])

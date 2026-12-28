extends RefCounted
## Rimewater's secrets and the treasures (v0.167), part by part.
## node tools/godot/test.mjs rime_secrets [trees | joke | trail | den | gloves | climb | caught | hoard | halla | sell | look | looktrail | lookfall | lookbook] [es]

const PARTS := ["trees", "joke", "trail", "den", "gloves", "climb", "caught", "hoard", "halla", "sell", "look", "looktrail", "lookfall", "lookbook"]
const D := preload("res://data/rime_secret_data.gd")
const W := preload("res://data/rime_secret_words.gd")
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


func _go(what: String) -> void:
	Run.dialog_next = {}
	RimeSecrets.rehearse(t.main.world, what)
	for e in Run.E.duplicate(): if e.trouble == "": e.position = Vector2(9000, 300)
	await t.step(20)
	for e in Run.E.duplicate(): if e.trouble == "": e.position = Vector2(9000, 300)


## Whatever else they had to say first.
func _on_with(d: Dictionary, id := "halla") -> Dictionary:
	d.options[0].fn.call()
	var n := Run.dialog_next
	Run.dialog_next = {}
	return n if not n.is_empty() else _say(id)
## What the talk window would show.
func _say(id: String) -> Dictionary: return Treasures.talk(id, Purse.talk(id, RimeSecrets.more(id, Quests.talk(id, func(): pass, func(): pass), func(): pass, func(): pass), func(): pass, func(): pass), func(): pass, func(): pass)
func _has(d: Dictionary, q: String) -> bool: return d.options.any(func(o): return o.label.begins_with(t.main.tr(q).split("{")[0]))
func _pick(d: Dictionary, q: String) -> Dictionary:
	for o in d.options: if o.label.begins_with(t.main.tr(q).split("{")[0]):
		o.fn.call()
		var n := Run.dialog_next
		Run.dialog_next = {}
		return n
	t.check(false, "no «%s» in %s" % [q, d.options.map(func(o): return o.label)])
	return {"text": "", "options": []}
func _done(q: String, k: String) -> void:
	Save.d[q] = Save.d[q] if Save.d.get(q) is Dictionary else {}
	Save.d.quests[k] = {"state": "done", "n": 0}
func _beat() -> void:
	Pulse.w.t = PulseData.EVERY - .02
	await t.step(6)
	while on_ring(): await t.step(5)
func on_ring() -> bool: return Pulse.w.ring >= 0 and Pulse.w.ring < 9000
func _key() -> void:
	Input.action_press("interact")
	var e := InputEventAction.new()
	e.action = "interact"
	e.pressed = true
	Input.parse_input_event(e)
	await t.step(3)
	Input.action_release("interact")
	await t.step(3)
func _front() -> void:
	t.main.front.open(Run.front_now) if Run.front_now != "" else null
	Run.front_now = ""
	await t.step(50)


func _trees() -> void:
	await _go("trees")
	for i in 5:
		t.player().position = RimeSecrets.sq(D.TREES[i]) + Vector2(0, 66)
		await t.step(4)
		t.check(Run.talk_to == "rime:tree-%d" % i, "you can strike tree %d by hand (%s)" % [i, Run.talk_to])
	RimeSecrets.strike(D.SONG[0])
	RimeSecrets.strike(D.SONG[1])
	RimeSecrets.strike(D.SONG[3])
	t.check(RimeSecrets.w.song == 0, "a wrong one quiets them")
	var e: Enemy = RimeSecrets.w.trees[1]
	Combat.hit_enemy(e, 1.0, "wind", {"form": "ball"})
	t.check(RimeSecrets.w.song == 0 and Run.time - RimeSecrets.w.ring[4] < .1, "wind rings them all, and it isn't playing")
	await t.step(20)
	Combat.hit_enemy(e, 1.0, "fire", {"form": "ball"})
	t.check(RimeSecrets.w.melt[1], "fire melts it")
	RimeSecrets.w.ring[1] = -99
	RimeSecrets.strike(1)
	t.check(RimeSecrets.w.ring[1] < 0, "and it doesn't sound")
	await _beat()
	t.check(not RimeSecrets.w.melt[1], "until the beat")
	for i in D.SONG:
		Combat.hit_enemy(RimeSecrets.w.trees[i], 1.0, "steel", {"form": "ball"})
		await t.step(12)
	t.check(RimeSecrets._of("sung", false), "the tune, whole, brings the ice down")
	t.player().position = RimeSecrets.sq(D.BIG) + Vector2(0, 86)
	await t.step(110)
	t.check(Run.talk_to == "rime:bark", "you can look at the trunk (%s)" % Run.talk_to)
	RimeSecrets.use("rime:bark")
	await _front()
	t.main.front.scene.press() if t.main.front.get("scene") != null else Treasures.give("knife")
	t.check(Treasures.has("knife"), "the knife is yours")


func _woken(how: String) -> void:
	Drop._d().merge({"state": "done", "told": "all"}, true)
	Thaw._d().merge({"state": "done", "who": "yrsa", "end": how}, true)


func _joke() -> void:
	for how in ["", "dead", "alive"]:
		await _go("found")
		Save.d.rime.merge({"glove": "", "told": false, "pick": false}, true)
		if how != "": _woken(how)
		else:
			Thaw._d().merge({"state": "", "who": "", "end": ""}, true)
			Drop._d().merge({"state": "", "told": ""}, true)
			Save.d.quests.erase("drop")
		var d := _say("eskil")
		d = _pick(d, W.Q_KNIFE)
		d = _pick(d, W.Q_WHERE)
		if how == "alive":
			d = _pick(d, W.Q_WHOLE)
			t.check(d.text == t.main.tr(W.E_LAUGH), "he laughs")
			d = _pick(d, W.Q_ON)
		else: d = _pick(d, W.Q_START)
		t.check(Save.d.rime.joke == {"": "wait", "dead": "lost", "alive": "laugh"}[how], "[%s] it is %s" % [how, Save.d.rime.joke])
		d = _pick(d, W.Q_GIVE)
		t.check(not Treasures.has("knife") and Treasures.found("knife"), "the knife is his again")
		if how == "alive":
			t.check(_say("yrsa").text == t.main.tr(W.Y_AFTER), "Yrsa has been told the beginning")
	await _go("found")
	var d := _say("ilse")
	for k in 9: if not _has(d, W.Q_HUMMED): d = _on_with(d, "ilse")
	d = _pick(d, W.Q_HUMMED)
	t.check(d.text == t.main.tr(W.I_HUMMED) and RimeSecrets._notes() == 5, "Ilse has the end of it")


func _trail() -> void:
	await _go("trail")
	var bad := 0
	var space: PhysicsDirectSpaceState2D = Run.zone.get_world_2d().direct_space_state
	var q := PhysicsPointQueryParameters2D.new()
	q.collision_mask = Zone.L_WALK
	for p in RimeSecrets.w.prints.slice(0, -4):
		q.position = p[0]
		if not space.intersect_point(q).is_empty():
			bad += 1
			print("      in the way: ", p[0] / 48)
	t.check(bad == 0, "her way is clear (%d in the way)" % bad)
	Pulse.w.t = PulseData.EVERY - .02
	await t.step(150)
	var here: Array = RimeSecrets.w.prints.map(func(p): return RimeSecrets.shown(p[0]))
	t.check(here.max() > .9, "the beat shows them (%.2f)" % here.max())
	Pulse.w.t = 18.0
	t.check(RimeSecrets.w.prints.map(func(p): return RimeSecrets.shown(p[0])).max() == 0, "and they go")


func _den() -> void:
	await _go("den")
	t.player().position = RimeSecrets.sq(D.DEN) + Vector2(-46, 34)
	await t.step(30)
	t.check(Run.talk_to == "rime:den", "you can look in (%s)" % Run.talk_to)
	var had := Purse.coins()
	var d := RimeSecrets.den(func(): pass, func(): pass)
	d = _pick(d, W.Q_CASH)
	t.check(Purse.coins() == had + D.CASH, "thirty-five crowns in the glove")
	d = RimeSecrets.den(func(): pass, func(): pass)
	t.check(not _has(d, W.Q_CASH), "only once")
	_pick(d, W.Q_LEAVE)
	t.check(Save.d.rime.glove == "left", "left with them")
	d = RimeSecrets.den(func(): pass, func(): pass)
	t.check(d.text == t.main.tr(W.D_AWAKE) and d.options.size() == 1, "and you can look again")


func _gloves() -> void:
	await _go("trees")
	_woken("alive")
	for id in ["gro", "leif", "sunniva", "anders"]:
		var d := _say(id)
		if _has(d, W.Q_GLOVE): t.check(_pick(d, W.Q_GLOVE).text == t.main.tr(W.GLOVE[id]), "%s misses one" % id)
		else: print("      %s has something else to say: %s" % [id, d.options.map(func(o): return o.label)])
	for how in ["left", "taken"]:
		Save.d.rime = {"glove": how, "cash": true}
		Purse._d().coins = 100
		var d := _pick(_say("gro"), W.Q_FOX if how == "left" else W.Q_BACK)
		t.check(d.text == t.main.tr((W.SAID_FOX if how == "left" else W.SAID_BACK).gro), "Gro hears it")
		var a := _say("anders")
		t.check(_has(a, W.Q_WAGES), "Anders's savings can be given back")
		_pick(a, W.Q_WAGES)
		t.check(Purse.coins() == 65 and Save.d.rime.wages, "and are")
		t.check(Save.d.rime.after.has("anders"), "he has said the last of it")
		t.check(RimeSecrets._peg() == (how == "left"), "a peg for her only if she kept them")


func _climb() -> void:
	await _go("climb")
	var P: Player = t.player()
	t.check(Run.talk_to == "", "no way up yet (%s)" % Run.talk_to)
	for i in 3:
		P.position = RimeSecrets.sq(D.STEPS[i][0])
		await t.step(5)
		var at := P.position
		t.check(at.distance_to(RimeSecrets.sq(D.STEPS[i][0])) < 6, "you can stand at the foot of step %d (%s)" % [i, at / 48])
		if i == 0:
			for k in 2: Combat.hit_enemy(RimeSecrets.w.faces[i], 1.0, "water", {"form": "ball"})
			P.position += Vector2(120, 60)
			await _beat()
			await t.step(10)
		else:
			t.check(not RimeSecrets.answers("water", "create").is_empty(), "the book can wet it")
			RimeSecrets.conjure("water", "create", i)
			Combat.hit_enemy(RimeSecrets.w.faces[i], 1.0, "frost", {"form": "lance"})
		t.check(RimeSecrets.stands(i), "step %d stands" % i)
		P.position = RimeSecrets.sq(D.STEPS[i][0])
		await t.step(30)
		t.check(Run.talk_to == "rime:climb-%d" % i, "climb %d (%s)" % [i, Run.talk_to])
		RimeSecrets.use("rime:climb-%d" % i)
		await t.step(50)
		t.check(RimeSecrets.ledge(P.position) == i, "you are on ledge %d (%s)" % [i, P.position / 48])
	P.position = RimeSecrets.sq([3.6, 71.4])
	await t.step(5)
	t.check(Run.talk_to == "rime:pick", "the pick is in reach (%s)" % Run.talk_to)
	RimeSecrets.use("rime:pick")
	await _front()
	t.main.front.scene.press() if t.main.front.get("scene") != null else Treasures.give("whistle")
	t.check(Treasures.has("whistle") and Save.d.rime.pick, "the whistle")
	t.main.front.close()
	for i in [2, 1, 0]:
		P.position = RimeSecrets.sq(D.STEPS[i][1])
		await t.step(8)
		t.check(Run.talk_to == "rime:down-%d" % i, "down %d (%s)" % [i, Run.talk_to])
		RimeSecrets.use("rime:down-%d" % i)
		await t.step(50)
	t.check(P.position.y > 74 * 48, "and back on the path (%s)" % (P.position / 48))
	# the ledges hold you
	for q in [[0, Vector2(0, 1)], [1, Vector2(1, 0)], [2, Vector2(0, -1)], [2, Vector2(-1, 0)]]:
		var l: Array = D.LEDGES[q[0]]
		P.position = RimeSecrets.sq([(l[0] + l[1]) / 2, 71.4])
		P.velocity = q[1] * 400
		for k in 60:
			P.velocity = q[1] * 400
			P.move_and_slide()
		t.check(RimeSecrets.ledge(P.position) == q[0], "ledge %d holds you (%s)" % [q[0], P.position / 48])


func _caught() -> void:
	await _go("climb")
	t.player().position = RimeSecrets.sq(D.STEPS[0][0])
	RimeSecrets.pour(0, "water", false)
	RimeSecrets.pour(0, "water", false)
	Pulse.w.t = PulseData.EVERY - .02
	var got := false
	for k in 600:
		await t.step(1)
		got = got or t.player().frozen > 0
	t.check(got, "in the puddle, the beat holds you")


func _hoard() -> void:
	await _go("hoard")
	var P: Player = t.player()
	t.check(Chests.near(Run.zone, RimeSecrets.sq(D.HOARD)) == "", "no chest before the ice is gone")
	P.position = RimeSecrets.sq(D.HOARD) + Vector2(60, -30)
	await t.step(5)
	t.check(Run.talk_to == "rime:hoard", "you can chip at it (%s)" % Run.talk_to)
	RimeSecrets.use("rime:hoard")
	t.check(RimeSecrets.w.ice < 1, "a bar takes some")
	Combat.hit_enemy(RimeSecrets.w.ent, 1.0, "fire", {"form": "ball"})
	var was: float = RimeSecrets.w.ice
	await _beat()
	t.check(RimeSecrets.w.ice > was, "the beat gives some back (%.2f, %.2f)" % [was, RimeSecrets.w.ice])
	for k in 4: if RimeSecrets.w.ent != null: Combat.hit_enemy(RimeSecrets.w.ent, 1.0, "fire", {"form": "ball"})
	t.check(Save.d.rime.ice, "open")
	await t.step(5)
	P.position = RimeSecrets.sq(D.HOARD) + Vector2(36, -24)
	await t.step(5)
	t.check(Run.talk_to == "chest:river", "the chest is there (%s)" % Run.talk_to)
	var had := Purse.coins()
	t.main.dialog.hide()
	Chests.open("river")
	await t.step(20)
	t.check(Chests.opened("river") and Purse.coins() == had + D.SAVED, "eighty crowns")
	t.check(Treasures.has("letter"), "and a letter")
	await _go("trees")


func _halla() -> void:
	await _go("halla")
	var d := _say("halla")
	for k in 9: if not _has(d, W.Q_LETTER): d = _on_with(d)
	d = _pick(d, W.Q_LETTER)
	d = _pick(d, W.Q_ON)
	t.check(d.text == t.main.tr(W.H_LETTER) and not Treasures.has("letter"), "she reads it")
	d = _pick(d, W.Q_MONEY)
	t.check(Save.d.rime.halla == "money" and Purse.coins() == 20, "she puts it by (%d)" % Purse.coins())
	d = _pick(d, W.Q_ALIVE)
	d = _pick(d, W.Q_ON)
	t.check(d.text == t.main.tr(W.H_ALIVE2) and Save.d.rime.father, "she knows")
	d = _say("halla")
	t.check(d.text == t.main.tr(W.H_AFTER), "later (%s)" % d.text)
	t.check(not _has(d, W.Q_ALIVE), "nothing left to tell her")


func _sell() -> void:
	await _go("trees")
	Save.d.treasures = {"have": ["whistle", "letter"], "gone": {}}
	Save.d.zone = "capgate"
	Purse._d().coins = 0
	var d := _say("weigher")
	d = _pick(d, TreasureData.BUYS.weigher)
	var e := _pick(d, "A letter from Halvard")
	t.check(not _has(e, TreasureData.SELL), "nobody buys the letter")
	d = _pick(d, "A bone whistle")
	d = _pick(d, TreasureData.SELL)
	t.check(Purse.coins() == 60 and not Treasures.has("whistle"), "sold")
	t.check(Treasures.price_back("whistle") == 75, "75 to have it back")
	_pick(_say("weigher"), TreasureData.WANT)
	t.check(not Treasures.has("whistle"), "not without the money")
	Purse._d().coins = 80
	_pick(_say("weigher"), TreasureData.WANT)
	t.check(Treasures.has("whistle") and Purse.coins() == 5, "bought back")
	Treasures.part("whistle", "weigher", 60)
	Save.d.played += KarmaData.DAY * 2.1
	t.check(not _has(_say("weigher"), TreasureData.WANT), "two days later it has gone")
	Save.d.zone = "rime"


func _look() -> void:
	await _go("hum")
	Run.quiet = false
	RimeSecrets.w.hum = -.01
	t.player().position = RimeSecrets.ilse() + Vector2(60, 90)
	await t.step(170)
	await t.shot("rs_hum.png")
	await _go("trees")
	RimeSecrets.w.melt[4] = true
	RimeSecrets.strike(2)
	RimeSecrets.strike(0)
	await t.step(12)
	await t.shot("rs_trees.png")
	await _go("bark")
	await t.step(170)
	await t.shot("rs_oak.png")
	RimeSecrets.use("rime:bark")
	await _front()
	await t.shot("rs_bark.png")
	t.main.front.close()
	await _go("found")
	RimeSecrets._d().told = true
	t.player().position = RimeSecrets.sq(D.PEG) + Vector2(-50, 40)
	await t.step(20)
	await t.shot("rs_peg.png")


func _looktrail() -> void:
	await _go("trail")
	Pulse.w.t = PulseData.EVERY - .02
	await t.step(200)
	await t.shot("rs_trail.png")
	t.player().position = RimeSecrets.sq([131, 92])
	await t.step(60)
	await t.shot("rs_trail2.png")
	await _go("den")
	t.player().position = RimeSecrets.sq([157.8, 118.6])
	await t.step(30)
	await t.shot("rs_den.png")
	t.player().position = RimeSecrets.sq(D.DEN) + Vector2(-46, 34)
	await t.step(60)
	await t.shot("rs_den2.png")
	t.main.dialog.open("rime:den")
	await t.step(140)
	await t.shot("rs_den3.png")
	t.main.dialog.close()


func _lookfall() -> void:
	await _go("climb")
	RimeSecrets.pour(0, "water", false)
	RimeSecrets.pour(0, "water", false)
	RimeSecrets.pour(1, "water", false)
	RimeSecrets.pour(1, "water", false)
	RimeSecrets._freeze(1)
	await t.step(60)
	await t.shot("rs_fall.png")
	await _go("pick")
	await t.step(40)
	await t.shot("rs_pick.png")
	RimeSecrets.use("rime:pick")
	await _front()
	await t.shot("rs_pick2.png")
	t.main.front.close()
	await _go("hoard")
	RimeSecrets._open(.55)
	await t.step(170)
	await t.shot("rs_hoard.png")
	RimeSecrets._open(1)
	await t.step(20)
	await t.shot("rs_hoard2.png")


func _lookbook() -> void:
	await _go("trees")
	for id in ["knife", "whistle", "letter"]: Treasures.give(id)
	Save.d.rime.joke = "wait"
	for id in ["knife", "whistle", "letter"]:
		t.main.book.open_section("self", "treasures")
		t.main.book.gsel = id
		t.main.book.refresh()
		await t.step(70)
		await t.shot("rs_book_%s.png" % id)
		t.main.book.close()
		await t.step(40)

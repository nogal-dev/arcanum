extends RefCounted
## The quarter that goes quiet (docs/capital-silencio.md): the three keys you walk round, the workshops that stop one after
## another, and the thump that is left.

var t
var safe := false      # you don't die while something else is looked at
const T := 48.0
const PARTS := ["shut", "top", "mid", "low", "terrace", "silence", "knock", "saved", "rehearse", "orsola", "seal", "fenn", "cellar", "fallen", "yard", "ends", "after", "journal", "panel", "film"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if part == "film" and not only.has("film"): continue       # (pictures to look at, only when asked for)
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(hush := {}, at := Vector2(88, 86.4), el := "frost") -> void:
	t.main.world.test_input = {}
	hush = {"warned": true, "seal": "me"}.merged(hush, true)
	await t.from_save("late", "workshops", at * T, {"hush": hush, "lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": [], "slept": -1e9}, "notes": []})
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	Save.d.slots[0] = {"el": el, "form": "orb"}


func K(id: String) -> Dictionary: return Hush.w.keys.filter(func(k): return k.id == id)[0]
func _until(what: Callable, most := 900) -> bool:
	for k in most:
		if what.call(): return true
		if safe: Run.P.hp = 200.0
		await t.step(1)
	return false


## Behind the beam of a key, with your hands on it.
func _hold(id: String) -> void:
	var th: Dictionary = Grip.things.filter(func(q): return q.get("key", "") == id)[0]
	t.teleport(Grip._behind(th))
	await t.step(2)
	t.check(Run.talk_to == "grip", "%s: you can take hold of the beam (%s)" % [id, Run.talk_to])
	await t.tap("interact")
	await t.step(8)
	t.check(Grip.pushing(), "%s: you hold it" % id)


## Walks it round with one key held down, as a player would.
func _walk(on := true) -> void:
	t.main.world.test_input = {"move": Grip._round(Grip.held.thing)} if on else {}


func _shut() -> void:
	await _in({}, Vector2(85.53, 90.75))
	t.check(Settle.home_of("keylow").locked and Settle.home_of("mill").locked, "before the quest, the key houses and the mill are locked")
	t.check(Settle.home_of("keylow").say == HushData.LOCKED, "and the key house says what it is")
	t.check(Hush.pressure(0, .5) == 1 and Hush.depth() == 0, "and everything runs")
	await _in({"state": "keys"}, Vector2(85.53, 90.75))
	t.check(not Settle.home_of("keylow").locked and not Settle.home_of("keymid").locked and not Settle.home_of("keytop").locked and Settle.home_of("mill").locked, "with the quest the three open, and not the mill")
	for q in HushData.KEYS:
		var th: Dictionary = Grip.things.filter(func(g): return g.get("key", "") == q.id)[0]
		for i in 24:
			var p: Vector2 = Hush.key_at(q.id) + Vector2.from_angle(i * TAU / 24) * HushData.RING
			t.check(not Run.zone.bad_step(p, 12) or absf(angle_difference(i * TAU / 24, th.bar.call())) < .3, "%s: there is room all round (%d)" % [q.id, i])


func _top() -> void:
	await _in({"state": "keys"}, Vector2(101.95, 36.46))
	await _hold("top")
	var P: Player = t.player()
	_walk()
	var from := Run.time
	await t.step(60)
	t.check(K("top").turns > .15, "holding one key you walk it round (%.2f)" % K("top").turns)
	t.near(P.position.distance_to(K("top").c), HushData.RING, 3, "you stay on its ring")
	await t.shot("hush-top.png")
	_walk(false)
	await t.step(60)
	var was: float = K("top").turns
	await t.tap("interact")
	await t.step(60)
	t.near(K("top").turns, was, .001, "let go, its ratchet keeps it")
	await _hold("top")
	_walk()
	await _until(func(): return K("top").shut)
	t.check(K("top").shut and not Grip.busy(), "three turns shut it, and you let go (%.1f s)" % (Run.time - from))
	t.check(Save.d.hush.shut == ["top"] and Save.d.hush.state == "keys", "and it is noted")
	t.check(Hush.pressure(2, 1.0) == 0 and Hush.pressure(1, 0.0) == 1, "its terrace has no water, the next one does")
	t.main.world.test_input = {}


func _mid() -> void:
	await _in({"state": "keys", "shut": ["top"]}, Vector2(48.21, 37.18))
	await _hold("mid")
	_walk()
	await _until(func(): return K("mid").turns >= 1)
	_walk(false)
	await t.step(30)
	t.check(K("mid").turns >= .99, "it stays while you hold it")
	await t.tap("interact")
	await t.step(150)
	t.check(K("mid").turns < .05, "let go, it unwinds (%.2f)" % K("mid").turns)
	# running for the bolt is no use
	K("mid").turns = 3.0
	t.teleport((Settle.spot("workshops", "keymid", HushData.BOLT[0] + .1, HushData.BOLT[1] - .4)))
	await t.step(2)
	t.check(Run.talk_to == "hush:bolt", "the bolt is there while the wheel is far enough")
	await t.step(60)
	t.check(Run.talk_to != "hush:bolt", "and soon it isn't")
	# what holds it, holds it
	for el in MagicData.ELS:
		K("mid").turns = 2.9
		K("mid").vel = 0.0
		K("mid").jam = 0.0
		Hush.hit(null, el)
		await t.step(90)
		t.check((K("mid").turns > 2.85) == HushData.HOLDS.has(el), "%s %s it" % [el, "holds" if HushData.HOLDS.has(el) else "doesn't hold"])
	# all of it, as you would play it: a spell at the wheel, and across the room
	K("mid").merge({"turns": 2.95, "jam": 0.0, "vel": 0.0}, true)
	await _hold("mid")
	_walk()
	await t.step(30)
	t.check(K("mid").turns >= 3 and not K("mid").shut, "turned to the end it isn't shut until it is bolted")
	Run.P.mana = Run.P.max_mana
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": K("mid").c}
	await t.step(2)
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": K("mid").c}
	await _until(func(): return K("mid").jam > 0, 90)
	t.main.world.test_input = {}
	t.check(K("mid").jam > 0 and K("mid").turns > HushData.CATCH, "a frost orb thrown as you let go holds it in time (%.2f)" % K("mid").turns)
	await t.step(20)
	await t.shot("hush-mid.png")
	var room := [[1.0, .75], [2.2, .62], [3.35, 1.6]].map(func(q): return Settle.spot("workshops", "keymid", q[0], q[1]) / T)
	for p in room:
		var most := 120
		while Run.P.position.distance_to(p * T) > 6 and most > 0:
			most -= 1
			t.main.world.test_input = {"move": (p * T - Run.P.position).normalized()}
			await t.step(1)
	t.main.world.test_input = {}
	await t.step(2)
	t.check(Run.talk_to == "hush:bolt", "there is time to walk to the bolt (%.1f s left)" % K("mid").jam)
	await t.tap("interact")
	t.check(K("mid").shut, "and it is shut")


func _low() -> void:
	await _in({"state": "keys", "shut": ["top", "mid"]}, Vector2(86.26, 88.46))
	K("low").turns = 1.0
	await _hold("low")
	Hush.w.clock = 3.0
	_walk()
	await t.step(60)
	var before: float = K("low").turns
	await _until(func(): return Hush.w.clock < 1, 200)
	before = K("low").turns
	await t.step(30)
	t.check(K("low").turns < before - .3, "pushing against its kick loses half a turn (%.2f, %.2f)" % [before, K("low").turns])
	t.near(Run.P.position.distance_to(K("low").c), HushData.RING, 4, "and takes you with it")
	_walk(false)
	await t.step(5)
	Hush.w.clock = 4.0
	before = K("low").turns
	await t.step(40)
	t.near(K("low").turns, before, .001, "standing still, it holds")
	await t.tap("interact")
	Hush.w.clock = 4.0
	await t.step(40)
	t.near(K("low").turns, before - HushData.KICK_LOOSE, .01, "with nobody holding it, it slips a little")
	# as you would play it: walk, and stand still when it rattles
	await _hold("low")
	var from := Run.time
	for i in 3000:
		if not Grip.pushing(): break
		if Hush.w.clock > HushData.BEAT - HushData.RATTLE + .1 or Hush.w.clock < .1: _walk(false)
		else: _walk()
		await t.step(1)
	t.check(K("low").shut, "listening for the rattle, it is done in %.1f s" % (Run.time - from))
	t.main.world.test_input = {}
	t.check(Save.d.hush.state == "silent" and Hush.w.t >= 0, "and the last key brings the silence")


func _terrace() -> void:
	await _in({"state": "keys"}, Vector2(101.95, 36.46))
	var w := Workshops.live
	for l in 3:
		var ranks: Array = w._works.filter(func(q): return clampi(q.lvl, 0, 2) == l).map(func(q): return q.rank)
		t.check(ranks.size() >= 6, "terrace %d has %d things that run" % [l, ranks.size()])
	var top := w._works.filter(func(q): return q.lvl >= 2)
	var alive := []
	for n in 4:
		K("top").turns = float(n)
		await t.step(260)
		alive.append(top.filter(func(q): return q.run > 0).size())
	t.check(alive[0] == top.size() and alive[3] == 0 and alive[0] > alive[1] and alive[1] > alive[2] and alive[2] > 0, "each turn stops a part of it %s" % str(alive))
	t.check(w._works.filter(func(q): return q.lvl < 2).all(func(q): return q.run == 1), "and nothing of the others")


func _silence() -> void:
	await _in({"state": "keys", "shut": ["top", "mid"]}, Vector2(86.26, 88.46))
	await t.step(5)
	Sound.played.clear()
	Hush._shut(K("low"))
	await _until(func(): return Hush.w.t > 4.5)
	t.check(Kilns.w.k.all(func(k): return k.asleep), "Madda shuts her kilns the last")
	await _until(func(): return Hush.w.t > 7)
	t.check(Workshops.live._works.all(func(q): return q.run == 0), "nothing runs")
	t.check(Hush.w.out.size() == HushData.DOORS.size(), "people come to their doors (%d)" % Hush.w.out.size())
	var others := Run.people.values().map(func(q): return q.at)
	for q in Run.zone.get_node("Gossip")._pairs: for s in q.who: others.append(s.position)
	for q in Hush.w.out: t.check(others.all(func(p): return q.p.distance_to(p) > 30), "nobody stands on another at %s" % (q.p / T))
	Sound.played.clear()
	await _until(func(): return Hush.w.t > HushData.FIRST - .1)
	t.check(Sound.played.is_empty(), "and nothing sounds at all: %s" % str(Sound.played))
	await _until(func(): return Hush.w.t > HushData.FIRST + .2)
	t.check(int(Sound.played.get("pump", 0)) == 1 and Hush.dip() < .3, "until a thump, and the lamps dip")
	await _until(func(): return Hush.w.t > HushData.FIRST + HushData.BEAT * 2 + .2)
	t.check(int(Sound.played.get("pump", 0)) == 3 and Sound.played.size() == 1, "and it goes on, alone: %s" % str(Sound.played))
	var walkers: Array = Run.zone.get_node("Townsfolk")._all
	var at := walkers.map(func(q): return q.pos)
	await t.step(60)
	t.check(at == walkers.map(func(q): return q.pos), "those who walked the streets stand still")


func _knock() -> void:
	await _in({"state": "silent", "shut": ["low", "mid", "top"]}, Vector2(89.31, 49.8))
	await _until(func(): return Hush.w.n > 0)
	await t.step(3)
	t.check(Run.talk_to == "hush:knock", "at the mill you can knock (%s)" % Run.talk_to)
	await t.tap("interact")
	Sound.played.clear()
	await _until(func(): return Hush.w.knock > 1.0)
	Sound.played.erase("mallet")
	await _until(func(): return Hush.w.knock > 2.9)
	t.check(not Sound.played.has("pump"), "the thump stops: %s" % str(Sound.played))
	await _until(func(): return Hush.state() == "down")
	await _until(func(): return Hush.w.burst > .8, 80)
	await t.shot("hush-burst.png")
	t.check(Hush.state() == "down" and not Settle.home_of("mill").locked and Settle.home_of("mill").open, "the floor bursts and throws the door open")
	await _until(func(): return Hush.w.burst > HushData.GUSH + .2)
	await _until(func(): return Hush.w.since < .3)
	t.check(Hush.w.since < .3, "and the pump goes on, under it")
	t.teleport(Hush.mill(HushData.HOLE) + Vector2(-30, 78).rotated(Settle.lean("workshops", "mill")))
	await t.step(20)
	await t.shot("hush-hole.png")
	t.check(not Run.zone.bad_step(Run.P.position, Run.P.r - 2), "there is room beside the hole")
	t.teleport(Hush.mill(HushData.HOLE) + Vector2(-20, 58).rotated(Settle.lean("workshops", "mill")))
	await t.step(3)
	t.check(Run.talk_to == "hush:down", "you can go down (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(20)
	t.check(Run.zone.id == "mill" and Cellar.fighting(), "and there she is, pumping (%s)" % Run.zone.id)


func _say() -> String: return t.main.dialog._text.text
func _open() -> bool: return t.main.dialog.visible and Run.mode != "play"
func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)
func _talk(id: String) -> void:
	await _until(func(): return Run.mode == "play" and not t.main.dialog.visible, 30)
	Run.talk_now = {"npc": id, "at": Run.time}
	t.check(await _until(func(): return _open(), 60), "%s talks" % id)


## Two commissions done, or as many as you say.
func _jobs(n: int) -> void:
	for i in 5: Save.d.quests[["bell", "glass", "ram", "wire", "kilns"][i]] = {"state": "done" if i < n else "active", "n": 0}


func _orsola() -> void:
	await _in({"seal": "", "warned": false}, Vector2(67.25, 55.75))
	_jobs(1)
	t.check(HushTalk.jobs() == 1, "one job done")
	await _talk("wheel_master")
	t.check(_say() == TranslationServer.translate(HushWords.EARLY), "with one job she doesn't trust you yet: %s" % _say())
	await _choose(0)
	_jobs(2)
	await _talk("wheel_master")
	t.check(_say() == TranslationServer.translate(HushWords.ASK), "with two she tells you")
	await t.shot("hush-orsola.png")
	await _choose(0)
	t.check(_say() == TranslationServer.translate(HushWords.HOW), "and how")
	await _choose(0)
	t.check(Hush.state() == "keys" and Save.d.quests.hush.state == "active" and Run.mode == "play", "you take it (%s)" % Run.mode)
	t.check(Commission.now("hush") == HushWords.STEPS.top, "the Journal says the top key")
	t.check(Settle.home_of("keytop").locked and not Settle.home_of("keylow").locked, "the top one is sealed")
	# before the last key she stops you
	await _in({"state": "keys", "shut": ["top", "mid"], "seal": "aldith", "warned": false}, Vector2(80, 90))
	_jobs(2)
	t.teleport(Hush.key_at(HushData.KEYS[0].id) + Vector2(-200, 160))
	var seen := await _until(func(): return _open(), 60)
	if not seen:
		t.teleport(Hush.home("wheel_master") + Vector2(60, 60))
		seen = await _until(func(): return _open(), 90)
	t.check(seen and _say() == TranslationServer.translate(HushWords.WARN).format({"n": 2}), "Orsola waits at the last door and speaks first")
	await t.shot("hush-warn.png")
	await _choose(0)
	t.check(Save.d.hush.warned, "once")
	await t.step(5)
	await t.shot("hush-warn2.png")


func _seal() -> void:
	await _in({"state": "keys", "seal": ""}, Vector2(101.18, 38.73))
	var d := Settle.home_of("keytop")
	t.teleport(d.step())
	await t.step(4)
	t.check(Run.talk_to == "hush:seal", "at the sealed door you look at the seal (%s)" % Run.talk_to)
	await t.shot("hush-seal.png")
	await t.tap("interact")
	await t.step(4)
	t.check(_open() and _say() == TranslationServer.translate(HushWords.SEAL_TEXT), "what it is")
	var k := Karma.value()
	await _choose(0)
	t.check(Save.d.hush.seal == "me" and Karma.value() < k and not d.locked and d.open, "you break it: the door opens, and it weighs on you a little")
	# or the proper way
	await _in({"state": "keys", "seal": ""}, Vector2(50, 44))
	await _talk("wguard")
	await _choose(0)
	await _choose(0)
	t.check(Save.d.hush.seal == "asked" and Run.people.has("gate_sergeant"), "the guard sends for Aldith")
	await t.step(10)
	d = Settle.home_of("keytop")
	t.teleport(d.step() + Vector2(0, 50).rotated(d.rotation))
	await t.step(10)
	t.check(Run.people.gate_sergeant.at.distance_to(d.step()) < 120, "she is at the door (%.0f)" % Run.people.gate_sergeant.at.distance_to(d.step()))
	await t.shot("hush-aldith.png")
	await _talk("gate_sergeant")
	k = Karma.value()
	await _choose(0)
	t.check(Save.d.hush.seal == "aldith" and Karma.value() == k and d.open, "and breaks it herself")
	await t.step(10)
	await t.shot("hush-aldith2.png")


func _fenn() -> void:
	await _in({"state": "keys", "shut": ["top"], "seal": "me"}, Vector2(46.24, 38.54))
	for el in HushData.HOLDS: Save.d.xp[el] = 0.0
	Save.d.unlocked = Save.d.get("unlocked", [])
	Rules.invalidate()
	var had := Cellar.holds()
	if had: await _talk("wheel_apprentice")
	else: await _talk("wheel_apprentice")
	t.check(_say() == TranslationServer.translate(HushWords.FENN_HINT if had else HushWords.FENN_OFFER), "Fenn, %s" % ("a hint" if had else "offers his back"))
	if had: await _choose(0)
	else:
		await _choose(0)
		await _choose(0)
	Save.d.hush.fenn = true
	t.check(await _until(func(): return Hush.w.stay.has("wheel_apprentice"), 60), "he is there before you")
	var at := Hush.key_at("mid", HushData.FENN_AT)
	t.check(at.distance_to(K("mid").c) > HushData.BEAM + 14 and Run.zone.map.houses.any(func(h): return h.id == "keymid" and Rect2(h.x, h.y, h.w, h.h).grow(-16).has_point(Settle.way(h).affine_inverse() * at)), "inside, and clear of the beam")
	await _hold("mid")
	_walk()
	await _until(func(): return K("mid").turns > .7)
	_walk(false)
	await t.tap("interact")
	await t.step(20)
	t.check(K("mid").jam > 0 and K("mid").el == "fenn", "you let go and he holds it")
	var was: float = K("mid").turns
	await t.shot("hush-fenn.png")
	await t.step(60)
	t.check(absf(K("mid").turns - was) < .05, "it doesn't unwind (%.2f %.2f)" % [was, K("mid").turns])


func _cellar() -> void:
	t.main.world.test_input = {}
	await t.from_save("late", "mill", CellarData.sq0(CellarData.LAND), {"hush": {"state": "down", "shut": ["top", "mid", "low"]}})
	await t.step(4)
	Run.banner.t = 0.0
	Run.fade = 0.0
	safe = true
	t.check(Cellar.fighting() and not Run.safe(), "you can fight here")
	await _until(func(): return Cellar.w.all.size() >= 2)
	await t.step(30)
	await t.shot("cellar-1.png")
	t.check(Cellar.w.all.size() >= 2, "they come up at each stroke")
	# what holds plugs the crack
	Cellar.hit(Cellar.w.aim[0], "fire")
	t.check(Cellar.w.plug == 0, "fire doesn't hold it")
	Cellar.hit(Cellar.w.aim[0], "frost")
	t.check(Cellar.w.plug > 5, "frost does")
	await t.step(30)
	await t.shot("cellar-2.png")
	var n: int = Cellar.w.all.size()
	await _until(func(): return Cellar.w.plug < .5)
	t.check(Cellar.w.all.size() <= n, "and none comes up meanwhile (%d, %d)" % [n, Cellar.w.all.size()])
	for i in 6:
		var q: Dictionary = Cellar.w.taps[i]
		var ok := false
		for a in 12:                              # somewhere beside it where you can stand
			var p: Vector2 = q.c + Vector2.from_angle(a * TAU / 12) * 40
			if not Run.zone.bad_step(p, Run.P.r):
				t.teleport(p)
				await t.step(2)
				ok = Run.talk_to == "hush:tap:%d" % i
				if ok: break
		t.check(ok, "tap %d can be reached (%s)" % [i, Run.talk_to])
		await t.tap("interact")
		await _until(func(): return q.open, 90)
		t.check(q.open, "and turned")
		if i == 0:
			await _until(func(): return q.fill >= 1)
			var drinks := await _until(func(): return Cellar.w.all.any(func(e): return is_instance_valid(e) and e.drinking == 0), 500)
			t.check(drinks, "the sips go and drink at its basin")
			await t.step(20)
			await t.shot("cellar-3.png")
	await t.step(100)
	await t.shot("cellar-4.png")
	t.check(Cellar.fighting(), "not over while there are sips")
	await _until(func(): return Cellar.w.spit.is_empty(), 200)
	for e in Cellar.w.all: if is_instance_valid(e): Combat.hit_enemy(e, 99999, "fire", Rules.mods_for("fire", "orb"))
	await _until(func(): return not Cellar.w.go, 200)
	t.check(Hush.state() == "calm", "with all six open and none left, it is over (%s)" % Hush.state())
	await _until(func(): return _open(), 300)
	t.check(_open() and _say() == TranslationServer.translate(HushWords.OSANNA_1), "Osanna speaks")
	await t.shot("cellar-5.png")
	await _choose(0)
	await _choose(0)
	await _choose(0)
	t.check(Save.d.hush.met and Run.mode == "play", "and tells you all (%s)" % Run.mode)
	t.teleport(CellarData.sq0(CellarData.LEDGER) + Vector2(0, -80))
	await t.step(4)
	t.check(Run.talk_to == "hush:ledger", "her book (%s, %s)" % [Run.talk_to, Run.P.position / T])
	await _book()


func _book() -> void:
	await t.tap("interact")
	await t.step(50)
	t.check(t.main.front.visible, "seen from the front")
	await t.shot("ledger-1.png")
	await t.tap("interact")
	await t.step(10)
	await t.shot("ledger-turn.png")
	await t.step(12)
	await t.shot("ledger-turn2.png")
	await t.step(40)
	await t.shot("ledger-2.png")
	await t.tap("interact")
	await t.step(150)
	await t.shot("ledger-3.png")
	t.check(Save.d.hush.read, "read to the end")
	await t.tap("ui_cancel")
	await t.step(50)
	t.check(Hush.state() == "yard" and Run.mode == "play", "and now they wait outside (%s, %s)" % [Hush.state(), Run.mode])
	t.teleport(CellarData.sq0(CellarData.LADDER) + Vector2(30, 0))
	await t.step(4)
	t.check(Run.talk_to == "hush:up", "up the ladder (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(20)
	t.check(Run.zone.id == "workshops" and not Run.zone.bad_step(Run.P.position, Run.P.r - 2), "into the mill")
	t.teleport(Hush.sq(HushData.YARD))
	t.check(await _until(func(): return _open(), 60) and _say().contains(TranslationServer.translate(HushWords.ALDITH_ASK)), "and out there, without loading anything, Aldith asks")


func _fallen() -> void:
	safe = false      # (the cellar keeps you alive, and here you fall)
	await t.from_save("late", "mill", CellarData.sq0(CellarData.LAND), {"hush": {"state": "down", "shut": ["top", "mid", "low"]}})
	await _until(func(): return Cellar.w.all.size() >= 2)
	Run.P.hp = 1
	Combat.hit_player(9999, "water", "orb", {"x": Run.P.position.x + 40, "y": Run.P.position.y})
	await _until(func(): return Run.zone.id == "workshops", 600)
	await t.step(20)
	t.check(Run.zone.id == "workshops" and Hush.state() == "down" and not Run.zone.bad_step(Run.P.position, Run.P.r - 2), "fallen, you wake at the mill's door, and it is still to be done (%s, %s)" % [Run.zone.id, Hush.state()])


func _yard() -> void:
	await _at_yard(2, "me")
	await t.shot("yard-1.png")
	var folk: Array = Run.zone.get_node("Townsfolk")._all
	t.check(folk.all(func(w): return not Hush.crowded(w.pos)), "and nobody who was going by stands on top of them")
	for id in HushData.CROWD:
		t.check(Run.people.has(id) and Run.people[id].at.distance_to(Hush.sq(HushData.CROWD[id])) < 60, "%s is there" % id)
		t.check(not Run.zone.bad_step(Hush.sq(HushData.CROWD[id]), 10), "%s stands on free ground" % id)
	for q in HushData.EXTRAS: t.check(not Run.zone.bad_step(Vector2(q[1], q[2]) * T, 10), "%s stands on free ground" % q[0])
	t.teleport(Hush.sq(HushData.YARD))
	t.check(await _until(func(): return _open(), 60), "Aldith asks")
	t.check(_say().contains(TranslationServer.translate(HushWords.ALDITH_ASK_SEAL.me)), "she knows about the seal")
	await t.shot("yard-2.png")
	await _choose(2)
	t.check(_say() == TranslationServer.translate(HushWords.NOT_YET).format({"n": 2}) and Hush.state() == "yard", "with two jobs the Wheel doesn't answer for it")
	await t.shot("yard-no.png")
	await _choose(0)
	await _choose(0)
	await _end("truth", 2)


func _end(what: String, says: int) -> void:
	t.check(Hush.state() == "done" and Hush.end() == what and Save.d.quests.hush.state == "done", "%s: said" % what)
	for i in HushWords.ANSWERS[what].size():
		t.check(_open(), "%s: %s" % [what, _say().left(50)])
		await _choose(0)
	t.check(Run.mode == "play", "and it is over")
	await t.step(20)
	t.check(Hush.w.wake >= 0, "the quarter starts again")
	await _until(func(): return Hush.w.wake < 0, 900)
	await t.step(200)
	t.check(Workshops.live._works.all(func(q): return q.run == 1) and Hush.w.t < 0, "all of it")
	await t.step(30)
	var folk: Array = Run.zone.get_node("Townsfolk")._all
	var over := folk.filter(func(o): return Hush.crowded(o.pos) and HushData.CROWD.values().any(func(q): return o.pos.distance_to(Hush.sq(q)) < 30))
	t.check(over.is_empty(), "and nobody walks through the ones still there (%d)" % over.size())
	await t.shot("yard-%s.png" % what)


func _at_yard(jobs: int, seal: String) -> void:
	await _in({"state": "yard", "shut": ["top", "mid", "low"], "seal": seal, "met": true, "read": true}, Vector2(66.5, 60.5))
	_jobs(jobs)
	await t.step(20)


func _ends() -> void:
	await _at_yard(4, "aldith")
	var word := Karma.value()
	t.teleport(Hush.sq(HushData.YARD))
	await _until(func(): return _open(), 60)
	await _choose(2)
	await _end("fix", 3)
	t.near(Karma.value() - word, 0, .01, "she trusted you with the seal: it weighs as much as it lifts")
	await _at_yard(2, "aldith")
	t.teleport(Hush.sq(HushData.YARD))
	await _until(func(): return _open(), 60)
	await _choose(1)
	await _end("osanna", 2)
	t.check(not Karma.hostile("workshops"), "the quarter doesn't throw you out")


func _after() -> void:
	var done := func(e: String): return {"state": "done", "end": e, "shut": ["top", "mid", "low"], "seal": "aldith"}
	await _in(done.call("truth"), Vector2(88.91, 50.49))
	await t.step(10)
	await t.shot("after-truth-mill.png")
	t.check(Settle.home_of("mill").locked and ["cutler", "weaver"].all(func(id): return Settle.home_of(id).note != "" and not Settle.home_of(id).locked), "truth: the mill is shut, and there is a paper on Sorrel's door and on Linnet's")
	t.check(Hush.absent("cutler", Run.zone) and not Hush.absent("weaver", Run.zone), "Sorrel has gone")
	var d := Settle.home_of("weaver")
	t.teleport(d.step() + Vector2(0, 40).rotated(d.rotation))
	await t.step(30)
	await t.shot("after-truth-loom.png")
	t.check(Run.people.weaver.at.distance_to(d.step()) < 80, "Linnet stands at her door")
	await _in(done.call("osanna"), Vector2(23.5, 68.36))
	var near: Array = Workshops.live._noises.filter(func(n): return n.d.id == "hammer" and n.p.distance_to(Run.P.position) < HushData.SHUN)
	var was: Array = near.map(func(n): return n.left)
	await t.step(400)
	t.check(not near.is_empty() and near.map(func(n): return n.left) == was, "one name: the hammers stop as you pass")
	t.check(Workshops.live._noises.any(func(n): return n.d.id in WorkData.HANDS and not Hush.shunned(n.p)), "and go on farther off")
	await _in(done.call("fix"), Vector2(89.01, 50.32))
	Sound.played.clear()
	await t.step(180)
	await t.shot("after-fix-mill.png")
	t.check(Sound.played.has("millstone"), "fix: the mill grinds")
	t.check(not Settle.home_of("mill").locked and not Hush.absent("osanna", Run.zone), "and Osanna is in it")
	t.teleport(Hush.mill(HushData.HOLE) + Vector2(-30, 78).rotated(Settle.lean("workshops", "mill")))
	await t.step(30)
	await t.shot("after-fix-in.png")
	t.check(Run.talk_to != "hush:down", "its floor is mended")
	await t.from_save("late", "capgate", Vector2(32, 50) * T, {"hush": done.call("fix")})
	await t.step(30)
	await t.shot("after-fix-lamps.png")
	for q in HushData.NEW_LAMPS: t.check(Run.zone.bad_step(Hush.sq(q), 4), "a lamp on the wall street")


func _journal() -> void:
	await t.from_save("late", "workshops", Vector2(66.5, 60.5) * T, {"quests": {"hush": {"state": "done", "n": 0}}, "hush": {"state": "done", "end": "truth", "seal": "me", "met": true, "read": true}, "people": {}, "heard": ["osanna_sundays", "osanna_saw"]})
	for id in ["osanna", "wheel_master"]:
		t.main.book.open_section("journal", "people")
		t.main.book.go("people", id)
		await t.step(40)
		await t.shot("hush-page-%s.png" % id)
		t.check(t.main.book.gsel == id, "%s has a page" % id)
	t.main.book.close()
	await t.from_save("late", "workshops", Vector2(66.5, 60.5) * T, {"quests": {"hush": {"state": "active", "n": 0}}, "hush": {"state": "keys", "seal": "me", "shut": ["top"]}})
	t.main.book.open_section("journal", "quests")
	t.main.book.go("quests", "hush")
	await t.step(40)
	await t.shot("hush-page-quest.png")
	t.check(t.main.book.gsel == "hush", "and the quest its own")


func _panel() -> void:
	for what in ["cellar", "yard"]:
		await _in({}, Vector2(85.53, 90.75))
		Hush.rehearse(t.main.world, what)
		await t.step(10)
		t.check(Run.zone.id == ("mill" if what == "cellar" else "workshops") and Run.mode == "play" and not Run.zone.bad_step(Run.P.position, Run.P.r - 2), "%s, from the panel" % what)


func _saved() -> void:
	await _in({"state": "silent", "shut": ["low", "mid", "top"]}, Vector2(89.31, 49.8))
	t.check(Workshops.live._works.all(func(q): return q.run == 0) and Kilns.w.k.all(func(k): return k.asleep), "loaded in the silence, it is silent at once")
	await _until(func(): return Hush.w.n > 0, 200)
	t.check(Hush.w.n > 0, "and the thump is there")


func _rehearse() -> void:
	# from the test panel, wherever you are
	await t.from_save("late", "hub", Vector2.ZERO, {})
	t.main.debug.open()
	await t.step(3)
	await t.shot("hush-panel.png")
	var b: Array = t.main.debug.find_children("*", "Button", true, false).filter(func(q): return q.text == TranslationServer.translate("From the last turn"))
	b[0].pressed.emit()
	await t.step(10)
	t.check(Run.mode == "play" and Run.zone.id == "workshops" and Hush.state() == "keys", "the panel's button takes you there (%s, %s)" % [Run.mode, Run.zone.id])
	await _in({}, Vector2(85.53, 90.75))
	Hush.rehearse(t.main.world, "last")
	await t.step(10)
	t.check(not Run.zone.bad_step(Run.P.position, Run.P.r - 2) and Hush.w.keys[0].turns > 2, "the last turn: you stand in the low house, clear of everything")
	await _hold("low")
	Hush.rehearse(t.main.world)
	await t.step(10)
	t.check(not Run.zone.bad_step(Run.P.position, Run.P.r - 2) and not K("top").shut, "from the first key: you stand at the top house's door")
	var d := Settle.near_door(Run.P.position)
	t.check(d >= 0 and Settle.doors[d].home == "keytop", "which is right there")


func _film() -> void:
	await _in({"state": "keys", "shut": ["top", "mid"]}, Vector2(82.02, 88.58))
	await t.step(30)
	await t.shot("hush-0.png")
	Hush._shut(K("low"))
	await _until(func(): return Hush.w.t > HushData.FIRST - .5)
	await t.shot("hush-1.png")
	await _until(func(): return Hush.w.since < .3)
	await t.step(8)
	await t.shot("hush-2.png")
	await t.step(26)
	await t.shot("hush-3.png")
	t.teleport(Vector2(88.41, 51.36) * T)
	await _until(func(): return Hush.w.since < .1)
	await t.step(60)
	await t.shot("hush-4.png")
	t.teleport(Vector2(66, 57) * T)
	await _until(func(): return Hush.w.since < .1)
	await t.step(40)
	await t.shot("hush-5.png")

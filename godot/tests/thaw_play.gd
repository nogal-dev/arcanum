extends "res://tests/flow_play.gd"
## "The first one" (v0.156) from beginning to end with the keys, once per ending: Solveig with steam, the carter with buckets, and Yrsa, badly.
## node tools/godot/test.mjs thaw_play <solveig | carter | yrsa> [es]

const HOWS := ["solveig", "carter", "yrsa"]
const Thawing := preload("res://tests/thaw.gd")


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in HOWS)
	for part in HOWS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _all(part)
	t.main.world.test_input = {}


func _all(how: String) -> void:
	var W := ThawWords
	await t.from_save("mid", "rime", Vector2(108, 63) * 48, {})
	Save.d.erase("first")
	Save.d.quests[DropData.QUEST] = {"state": "done", "n": 0}
	Save.d.drop = {"state": "done", "found": ["solveig", "carter", "yrsa"], "paper": "known", "watch": true, "ticks": 1, "fish": "alive", "told": "some" if how == "carter" else "all"}
	Save.d.troubles.frozenwell = {"state": "done", "at": 0, "el": "fire", "fit": "perfect", "look": ""}
	Purse._d().thanked.append("frozenwell")
	Run.trouble = {}
	shielded = true
	t.main.world.enter_zone("rime", Vector2(108, 63) * 48)
	await t.step(60)
	var coins := Purse.coins()
	t.check(Thaw.calls(), "they call you")
	await _talk("ilse", [W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, W.Q_HOW, W.Q_ON, W.Q_ON, W.Q_THINK])
	t.check(Thaw.state() == "met" and Save.d.quests.first.state == "active", "and it is up to you")
	if t.failures: return
	var q: Array = {"solveig": [760, 1.0], "carter": [2380, .92], "yrsa": [1700, .78]}[how]
	var mid: float = q[0] + 320 * q[1]
	await _to(Drop.sq([88.0, 62 - mid / DropData.WIDE * 14]), 22)
	await _still()
	await t.step(6)
	t.check(Run.talk_to == "drop:wall", "at the wall (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(24)
	var s = t.main.front.scene
	s.hand = Vector2(mid - s.cam, 500)
	await t.step(4)
	await t.tap("belt")
	await t.step(30)
	s = t.main.front.scene
	t.check(s != null and s.what == "thaw" and s.who == how, "before them, with the ice between")
	if t.failures: return
	Pulse.w.t = 1.0
	match how:
		"solveig":
			Run.P.mana = Run.P.max_mana
			await t.tap("conjure")
			await t.step(24)
			t.main.front.choose("steam")
			await t.step(80)
			t.check(s.tool == "steam", "steam in your hand")
			var pts: Array = Thawing.ring(s, 82)
			s.hand = pts[0]
			Input.action_press("interact")
			for i in 360:
				var to: Vector2 = pts[i % pts.size()]
				while s.hand.distance_to(to) > 4 and s.done == "":
					s.hand = s.hand.move_toward(to, 3.2)
					await t.step(1)
				if s.done != "": break
			Input.action_release("interact")
		"carter":
			var pts: Array = Thawing.ring(s, 70)
			for n in 2200:
				if s.done != "": break
				var worst := Vector2.INF
				for p in pts: if s.left[int(p.y / 16) * s.CO + int(p.x / 16)] > .02 and (worst == Vector2.INF or p.y < worst.y): worst = p
				if worst != Vector2.INF and PulseData.EVERY - Pulse.w.t > ThawData.WET + 1.2:
					s.hand = worst - Vector2(0, 20)
					if s.full >= 1: await t.tap("interact")
				await t.step(4)
		"yrsa":
			s.conjure("earth")
			for i in 5:
				if s.done != "": break
				s.hand = s.AT + Vector2(120 + 60 * i, 300)
				await t.step(80)
				await t.tap("interact")
	t.check(s.done == ("dead" if how == "yrsa" else "out"), "it is over in there (%s, light %d)" % [s.done, Thaw._d().light])
	await t.step(260)
	t.check(Thaw.state() == "out" and Thaw.who() == how and not t.main.front.visible, "the block is out here")
	await t.step(620)
	t.check(Thaw.state() == "woken", "and it has melted")
	await t.step(60)
	if how == "yrsa": await _talk("eskil", [W.Q_SORRY, W.Q_LEAVE])
	elif how == "solveig": await _talk("solveig", [W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, "Take it"])
	else: await _talk("anders", [W.Q_ON, W.Q_ON, W.Q_ON, W.Q_ON, "Take it"])
	t.check(Thaw.state() == "done" and Save.d.quests.first.state == "done", "it ends: %s" % Thaw.end())
	await t.step(30)
	t.check(Purse.coins() - coins == (0 if how == "yrsa" else 50), "paid %d" % (Purse.coins() - coins))
	await t.step(400)
	t.check(ZoneMarks.away("yrsa") and ZoneMarks.away("solveig") == (how != "solveig") and ZoneMarks.away("hemming") == (how != "carter"), "and whoever woke lives here now")


func _still() -> void:
	t.main.world.test_input = {}
	await t.step(8)

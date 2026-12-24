extends RefCounted
## The proving house (v0.103, docs/capital-pruebas.md): its gate, what each shield does against a ram and when, the three
## rounds and the Grandmother played with a real shield, and practising afterwards.

var t
const T := 48.0
const PARTS := ["gate", "ask", "moment", "elements", "rounds", "after", "sights"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(ram := {}, zone := "proof", at := Vector2(14, 12), save := "late") -> void:
	t.main.world.test_input = {}
	var q := {"q1": {"state": "done", "n": 12}}
	if not ram.is_empty(): q.ram = {"state": "active" if ram.state == "on" else ram.state, "n": 0}
	await t.from_save(save, zone, at * T, {"ram": ram, "quests": q, "lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": [], "slept": -1e9}, "notes": []})
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for i in 4: Save.d.slots[i] = {"el": ["earth", "steel", "fire", "frost"][i], "form": "shield"}


func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)


func _shot(file: String) -> void:
	t.main.world.test_input = {}
	await t.shot(file)
	await t.step(6)


func _until(what: Callable, most := 900) -> bool:
	for k in most:
		if what.call(): return true
		await t.step(1)
	return false


## One blow, with the shield raised so many seconds before it arrives (-1: never). What became of it.
func _blow(slot: int, before: float) -> Dictionary:
	var W: Dictionary = Proving.w
	Run.P.position = Proving.slab()
	Run.P.mana = Run.P.max_mana
	for i in 4: Run.cds[i] = 0.0
	if not await _until(func(): return W.ph == "go"): return {"why": "no ram"}
	var n: int = W.n
	var falls: int = Proving._d().falls
	var arrives: float = -ProofData.REACH
	var raised := false
	for f in 200:
		var i: int = W.ram
		var long: float = ProofData.WEIGHTS[W.weight]
		var left: float = long + ProofData.PERFECT - W.t if W.u[i] < arrives else 0.0
		if before >= 0 and left <= before and not raised:
			raised = true
			var s := [false, false, false, false]
			s[slot] = true
			t.main.world.test_input = {"slots": s, "aim": Proving.slab() - Proving.way(i) * 200}
		await t.step(1)
		if raised: t.main.world.test_input = {"aim": Proving.slab() - Proving.way(i) * 200}
		if W.passed: break
	var out := {"n": W.n - n, "fell": Proving._d().falls - falls, "drag": (W.drag as Vector2).length(), "ph": W.ph, "fast": W.fast, "far": W.far}
	t.main.world.test_input = {}
	return out


func _gate() -> void:
	await _in({}, "workshops", Vector2(110.04, 77.9))
	t.check(Run.talk_to.begins_with("enter:"), "beside the gate on the avenue, the button goes in (%s)" % Run.talk_to)
	await _shot("proof-street.png")
	Portals.enter(t.main.world, int(Run.talk_to.substr(6)))
	t.check(await _until(func(): return Run.zone.id == "proof", 200), "in you go")
	await t.step(20)
	Run.fade = 0.0
	Run.banner.t = 0.0
	t.check(Run.zone.id == "proof" and not Run.zone.bad_step(Run.P.position, Run.P.r), "you stand inside (%s)" % str(Run.P.position / T))
	t.check(Run.people.has("prover") and Run.people.has("proof_hand"), "Stane and Dag are at work")
	await _shot("proof-in.png")
	for q in [[24, 13], [23, 15.4], [21, 15], [16, 15], [14, 12], [24.5, 9], [8, 16]]: t.check(not Run.zone.bad_step(Vector2(q[0], q[1]) * T, Run.P.r), "you can stand at %s" % str(q))
	await _in({}, "workshops", Vector2(111.5, 77.6))
	t.check(Run.zone.get_node_or_null("RamHead") == null, "no head by the gate yet")


func _ask() -> void:
	await _in({}, "proof", Vector2(20, 15))
	var had: Dictionary = Save.d.xp.duplicate()
	Save.d.xp.shield = 0.0
	Save.d.lessons = []
	Rules.invalidate()
	var n: Dictionary = Quests._npc("prover")
	if not Rules.unlocked("shield"):
		t.check(str(Proving.talk("prover", n, func(): pass, func(): pass)).contains(tr(ProofData.NEED).left(30)), "without a shield, you are sent to Maren")
	else: print("  (the save has the shield for good)")
	Save.d.xp = had
	Rules.invalidate()
	Run.P.position = Vector2(20.8, 15.6) * T
	await t.step(4)
	t.check(Run.talk_to == "prover", "you can talk to Stane (%s)" % Run.talk_to)
	t.main.dialog.open("prover")
	await t.step(4)
	await _shot("proof-ask.png")
	await _choose(0)
	t.check(Proving.state() == "on" and Save.d.quests.ram.state == "active", "hit me")
	await t.step(4)
	t.check(Proving.w.ph == "idle", "nothing comes until you stand on the stone")
	await t.step(60)
	t.check(Proving.w.ph == "idle", "still nothing")
	Run.P.position = Proving.slab()
	t.check(await _until(func(): return Proving.w.ph == "wind", 200), "on the stone, the chain tightens")
	await t.step(70)
	t.check((Run.people.proof_hand.node.position as Vector2).distance_to(Proving.home("proof_hand")) < 30 if Run.people.proof_hand.has("node") else true, "Dag has the lever")


func _moment() -> void:
	await _in({"state": "on", "round": 0})
	var r := await _blow(0, .1)
	t.check(r.n == 1 and r.fell == 0, "raised at the line: stopped (%s)" % str(r))
	r = await _blow(0, .2)
	t.check(r.n == 1, "right at the line too (%s)" % str(r))
	r = await _blow(0, .34)
	t.check(r.n <= 0 and r.fell == 0 and r.drag > 20, "a little early: it drags you (%s)" % str(r))
	await _shot("proof-drag.png")
	await _until(func(): return Proving.w.drag == Vector2.ZERO)
	r = await _blow(0, .97)      # (the late save's shield lasts .9)
	t.check(r.fell == 1 and Proving.w.n == 0, "much too early: the straw, and the round again (%s)" % str(r))
	await t.step(40)
	t.check(Run.P.position.x > 16.6 * T, "you land in the straw (%s)" % str(Run.P.position / T))
	await _shot("proof-straw.png")
	r = await _blow(0, -1)
	t.check(r.fell == 1, "never: the straw (%s)" % str(r))
	t.check(await _until(func(): return Proving.w.fly.is_empty() and Run.P.stun <= 0, 200), "you get up")
	t.check(not Run.zone.bad_step(Run.P.position, Run.P.r - 2), "and can walk out")
	# to one side, it passes
	Run.P.position = Proving.slab()
	await _until(func(): return Proving.w.ph == "go")
	Run.P.position = Proving.slab() + Vector2(0, 80)
	var falls: int = Proving._d().falls
	await _until(func(): return Proving.w.ph != "go")
	t.check(Proving._d().falls == falls and Proving.w.n == 0, "out of its way, it passes")


func _elements() -> void:
	await _in({"state": "on", "round": 0})
	for el in MagicData.ELEMENTS:
		Proving.w.n = 0
		Save.d.slots[0] = {"el": el, "form": "shield"}
		var r := await _blow(0, .1)
		var solid := ProofData.SOLID.has(el)
		t.check((r.n == 1 and r.fell == 0) if solid else r.fell == 1, "%s: %s (%s)" % [el, "stops it" if solid else "it goes through", str(r)])
		if el == "steel": t.check(r.fast < 1, "steel: the next comes sooner")
		if el == "plant": t.check(r.far > 0 and r.drag > 0, "plant: gives, and sends it far")
		await _until(func(): return Proving.w.fly.is_empty() and Run.P.stun <= 0, 200)
	Save.d.slots[0].el = "frost"
	Proving.w.n = 0
	t.check((await _blow(0, .34)).fell == 1, "frost, a little early: it shatters")
	await _until(func(): return Proving.w.fly.is_empty() and Run.P.stun <= 0, 200)
	Save.d.slots[0].el = "sand"
	Proving.w.n = 0
	var s := await _blow(0, .34)
	t.check(s.fell == 0 and s.drag < 20, "sand forgives (%s)" % str(s))


func _rounds() -> void:
	await _in({"state": "on", "round": 0})
	var blows := 0
	var from := Run.time
	var shots := {}
	for k in 40:
		if Proving.state() == "ready": break
		var round: int = Proving._d().round
		if round == 3 and not shots.has("grand"):
			shots.grand = true
			await _until(func(): return Proving.w.ph == "hold")
			await _shot("proof-grand.png")
		var r := await _blow(0, .1)
		blows += 1
		if r.n < 1 and Proving.state() != "ready" and Proving._d().round == round: t.check(false, "a blow in its moment that didn't count: %s" % str(r))
		if round == 1 and not shots.has("two"):
			shots.two = true
			await t.step(6)
			await _shot("proof-two.png")
	t.check(Proving.state() == "ready" and blows == 16, "sixteen blows in their moment, and she splits (%d, %.0f s)" % [blows, Run.time - from])
	t.check(Save.d.quests.ram.state == "ready" and Save.d.ram.el == "earth", "with the mark of your shield")
	await t.step(50)
	await _shot("proof-split.png")
	var lv := Rules.level_of("shield")
	Run.P.position = Vector2(20.8, 15.6) * T
	await t.step(80)
	t.main.dialog.open("prover")
	await t.step(4)
	await _shot("proof-thanks.png")
	await _choose(0)
	t.check(Proving.state() == "done" and Save.d.quests.ram.state == "done", "done")
	t.check(Rules.level_of("shield") == lv + 1 or lv >= Rules.cum_of("shield").size() - 1, "a level of shield (%d to %d)" % [lv, Rules.level_of("shield")])


func _after() -> void:
	await _in({"state": "done", "round": 3, "el": "steel"}, "proof", Vector2(20.8, 15.6))
	t.main.dialog.open("prover")
	await t.step(4)
	await _choose(0)
	t.check(Proving.w.practice, "you can practise")
	var xp: float = Save.d.xp.shield
	for k in 3:
		var r := await _blow(0, .1)
		t.check(r.n == 1, "stopped (%s)" % str(r))
	t.check(Proving.state() == "done" and Save.d.xp.shield == xp, "it teaches nothing more")
	Run.P.position = Vector2(20, 15) * T
	t.check(await _until(func(): return not Proving.w.practice, 700), "off the stone, they stop")
	for el in ["earth", "steel", "sand", "frost", "plant"]:
		await _in({"state": "done", "round": 3, "el": el}, "workshops", Vector2(112.6, 77.3))
		t.check(Run.zone.get_node_or_null("RamHead") != null, "her head by the gate (%s)" % el)
		await _shot("proof-head-%s.png" % el)


func _sights() -> void:
	await _in({"state": "on", "round": 2})
	await _until(func(): return Proving.w.ph == "wind" and Proving.w.t > .7)
	await _shot("proof-wind.png")
	await _until(func(): return Proving.w.ph == "go" and Proving.w.u[Proving.w.ram] > ProofData.LINE)
	await _shot("proof-line.png")

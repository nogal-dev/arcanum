extends "res://tests/camp_play.gd"
## The Cinder Road's last three secrets (v0.139), each from beginning to end with the keys: node tools/godot/test.mjs vale_play <valley | roots | spout> [es]

const WAYS_V := ["valley", "roots", "spout"]


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in WAYS_V)
	for part in WAYS_V:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
			shielded = true
			await call("_s_" + part)
	t.main.world.test_input = {}


func _clear() -> void:
	for e in Run.E: if e.trouble == "": e.no_death = true; e.hp = 0
	await t.step(4)
	Run.fight = 0


func _press_it(what: String) -> void:
	await _clear()
	t.check(await _until(func(): return Run.talk_to == what, 120), "the button says %s (%s)" % [what, Run.talk_to])
	await t.tap("interact")
	await t.step(6)


func _s_valley() -> void:
	AshSecrets.rehearse(t.main.world, "bank")
	await t.step(20)
	await _clear()
	Save.d.slots[0] = {"el": "earth", "form": "orb"}
	t.check(await _cast(AshSecrets.sq(AshSecretData.BANK), func(): return AshSecrets._d().mesa, 30), "the bank breaks")
	await _clear()
	t.check(await _until(func(): return AshSecrets.w.arm.ph == "", 1800), "the ravine fills and goes cold")
	await _clear()
	await _to(AshSecrets.sq([158.2, 36.0]), 30)
	await _to(AshSecrets.sq([156.8, 32.4]), 30)
	t.check(Run.P.hp == Run.P.max, "it doesn't burn any more")
	await _to(AshSecrets.sq([155.6, 31.6]), 24)
	await _press_it("vale:apple")
	t.check(AshSecrets.apple() == "got", "an apple")
	await _to(AshSecrets.sq([153, 29.6]), 30)
	await _to(AshSecrets.sq([149.6, 30.4]), 30)
	await _to(Vector2(7056, 1290), 40)
	for i in 60:
		t.main.world.test_input = {"move": Run.P.position.direction_to(Vector2(7056, 1210))}
		await t.step(1)
		if Run.talk_to == "chest:mesa": break
	t.main.world.test_input = {}
	await _press_it("chest:mesa")
	t.check(Chests.opened("mesa"), "the chest")
	t.check(AshSecrets._d().been, "and it has its name")
	Flow.rehearse(t.main.world, "after")
	await t.step(60)
	await _clear()
	Run.P.position = Run.people.wenna.at + Vector2(60, 40)
	await t.step(10)
	Save.d.purse.thanked = ["dryfield"]
	await _talk("wenna", [AshSecretWords.Q_APPLE, AshSecretWords.Q_ON, AshSecretWords.Q_EAT, AshSecretWords.BYE])
	t.check(AshSecrets.apple() == "given", "and Wenna has it")


func _s_roots() -> void:
	AshSecrets.rehearse(t.main.world, "tree")
	await t.step(20)
	Save.d.slots[0] = {"el": "water", "form": "orb"}
	for i in 5:
		var q := AshSecrets.sq(AshSecretData.ROOTS[i])
		await _clear()
		await _to(q + Vector2(70, -90), 40)
		t.check(await _cast(q, func(): return int(AshSecrets._d().roots) > i, 30), "root %d drinks" % i)
	t.check(await _until(func(): return AshSecrets.spring(), 400), "the spring comes up")
	Save.d.flow = {"state": "done", "end": "door", "led": [], "razed": false}
	Save.d.troubles.dryfield = {"state": "done", "at": Save.d.played, "el": "water", "fit": "perfect", "look": ""}
	t.main.world.enter_zone("cinder", AshSecrets.sq([34, 53.2]))
	await t.step(60)
	await _clear()
	Run.P.position = Run.people.wenna.at + Vector2(60, 40)
	await t.step(10)
	Save.d.purse.thanked = ["dryfield"]
	await _talk("wenna", [AshSecretWords.Q_ON, AshSecretWords.Q_TAKE])
	t.check(AshSecrets._d().thanked, "and she thanks you")


func _s_spout() -> void:
	AshSecrets.rehearse(t.main.world, "shy")
	await t.step(20)
	await _clear()
	var v := Spout.vent(SpoutData.SHY)
	Save.d.slots[0] = {"el": "frost", "form": "orb"}
	await _to(v + Vector2(-20, -170), 30)
	t.check(await _cast(v, func(): return AshSecrets.w.ice > 0, 30), "it freezes")
	await _to(v + Vector2(-6, -70), 16)
	await _press_it("vale:reach")
	t.check(Artifacts.has("warmstone"), "and the stone is yours before it thaws")
	await t.step(30)
	t.check(Run.P.hp == Run.P.max, "without a burn")

extends "res://tests/porter.gd"
## The Cinder Road's last three secrets (v0.139), piece by piece. One part: node tools/godot/test.mjs vale <part> [es].

const PARTS := ["bank", "hands", "holds", "night", "mesa", "crack", "apple", "plants", "roots", "bucket", "well", "spring", "thanks", "slows", "shy", "takes", "pushes", "wrong", "warm", "talks", "keeps", "looks"]


func run(runner) -> void:
	t = runner
	main = t.main
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	for part in PARTS:
		if Array(OS.get_cmdline_user_args()).has(part):
			print("   -- %s" % part)
			await call("_v_" + part)
	main.world.test_input = {}


func _at(what: String) -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	AshSecrets.rehearse(main.world, what)
	await _still(true)
func _w() -> Dictionary: return AshSecrets.w
func _hit(k: String, el: String, n := 1) -> void:
	for i in n:
		if _w().get(k) == null: return
		AshSecrets.hit(_w()[k], el, "orb")
		await t.step(14)
func _wait(ok: Callable, most := 1500) -> bool:
	for i in most / 5:
		if ok.call(): return true
		await t.step(5)
		Run.P.hp = Run.P.max
	return false
func _tap(what: String) -> void:
	await t.step(3)
	Run.fight = 0
	await t.step(2)
	t.check(Run.talk_to == what, "the button says %s (%s)" % [what, Run.talk_to])
	await t.tap("interact")
	await t.step(4)
## Can you stand there?
func _free(q: Array) -> bool: return not Run.zone._point(AshSecrets.sq(q), Zone.L_WALK, false)


func _v_bank() -> void:
	await _at("bank")
	t.check(Flow.w.head > 82, "the lava is above (%.1f)" % Flow.w.head)
	t.check(AshSecrets.hot() == (Flow.w.head > AshSecretData.PASSES and Flow.w.cold < .4), "and it knows whether it goes by")
	t.check(AshSecrets.hot(), "it goes by the bank")
	Run.P.position = AshSecrets.sq([156.6, 38.6])
	await t.step(6)
	await t.shot("v139-bank.png")
	await _hit("bank", "fire")
	t.check(_w().bank != null, "one spell isn't enough")
	await _hit("bank", "earth", 2)
	t.check(_w().bank == null and AshSecrets._d().mesa, "three are, if two are earth")
	await t.step(200)
	t.check(Run.zone.in_lava(AshSecrets.sq([159.3, 38.2])), "the arm burns")
	await t.shot("v139-arm.png")
	t.check(not _free([158.4, 33.2]) or not _free([158.6, 35.8]), "the ravine is still a ravine")
	t.check(await _wait(func(): return _w().arm.ph == "cools"), "it fills")
	await t.step(20)
	await t.shot("v139-full.png")
	t.check(await _wait(func(): return _w().arm.ph == ""), "and goes black")
	await _over()


func _over() -> void:
	Run.P.position = AshSecrets.sq([158.0, 37.6])
	Run.P.hp = Run.P.max
	for i in 260:
		main.world.test_input = {"move": (AshSecrets.sq([155.6, 30.8]) - Run.P.position).normalized()}
		await t.step(1)
		if Run.P.position.y < 32 * 48: break
	main.world.test_input = {}
	t.check(Run.P.position.y < 32.4 * 48, "and you walk across it (%s)" % (Run.P.position / 48.0))
	await t.step(20)
	await t.shot("v139-across.png")


func _v_hands() -> void:
	await _at("bank")
	Run.P.position = AshSecrets.sq([158.4, 36.5])
	for i in 8:
		await _go(AshSecrets.sq([158.4, 36.5]))
		await _tap("vale:bank")
		await t.step(24)
	t.check(AshSecrets._d().mesa, "by hand, eight armfuls")


func _v_holds() -> void:
	await _at("bank")
	var h: float = Flow.w.head
	AshSecrets.breaks()
	await t.step(60)
	t.check(Flow.w.hold > 0 and Flow.w.head - h < .3, "the lava below stands still meanwhile")


func _v_night() -> void:
	await t.from_save("late", "cinder", Vector2(60, 60) * 48, {"seals": []})
	AshSecrets._d().mesa = false
	Spill.rehearse(main.world, "house")
	Save.d.vale = {}
	await _still(true)
	t.check(Spill.on() and not Spill.w.is_empty(), "the great night")
	t.check(not AshSecrets.hot(), "it hasn't got there yet")
	Spill.w.head = 34.0
	t.check(AshSecrets.hot(), "now it goes by")
	AshSecrets.breaks()
	await t.step(10)
	t.check(Spill.w.hold > 0 and AshSecrets._d().mesa, "and it is held for a while")
	Run.P.position = AshSecrets.sq([156.6, 38.0])
	await t.step(240)
	await t.shot("v139-night.png")


func _v_mesa() -> void:
	await _at("filled")
	await _over()
	Run.fight = 0
	Run.P.position = AshSecrets.sq([148.6, 27.6])
	await t.step(30)
	t.check(AshSecrets._d().been, "you have stood there")
	await t.shot("v139-mesa.png")
	Run.banner.t = 0.0
	await _go(AshSecrets.sq([151, 28.6]))
	await _tap("vale:see:bench")
	t.check(not AshSecrets.live._say.is_empty(), "the bench")
	await t.step(20)
	await t.shot("v139-bench.png")
	await _go(Vector2(7056, 1256))
	t.check(Run.talk_to == "chest:mesa", "and the chest (%s)" % Run.talk_to)
	t.check(Chests.all().any(func(c): return c.id == "rock" and c.has("coins")), "the one on the Rise holds money now")
	for q in [[146, 28], [152, 30], [153, 24], [154.6, 32]]: t.check(_free(q), "you can stand at %s" % [q])


func _v_crack() -> void:
	await _at("crack")
	t.check(Run.zone.id == "tube", "the empty tunnel")
	await _go(AshSecrets.sq(PorterData.LOOKS.leaf) + Vector2(0, 50))
	await _tap("vale:crack")
	await t.step(30)
	t.check(_w().crack_k > 0, "a pull")
	await _hit("crack", "earth", 3)
	t.check(AshSecrets._d().crack, "open")
	await t.step(20)
	await t.shot("v139-crack.png")
	await _go(AshSecrets.sq(PorterData.LOOKS.leaf) + Vector2(0, 50))
	await _tap("vale:up")
	await t.step(30)
	t.check(Run.zone.id == "cinder" and Run.P.position.distance_to(AshSecrets.sq(AshSecretData.COMES_UP)) < 80, "out on the green piece (%s)" % (Run.P.position / 48.0))
	await _still(true)
	await t.shot("v139-out.png")
	await _go(AshSecrets.sq(AshSecretData.COMES_UP) + Vector2(10, 40))
	await _tap("vale:down")
	await t.step(30)
	t.check(Run.zone.id == "tube", "and down again")


func _v_apple() -> void:
	await _at("filled")
	await _go(AshSecrets.sq(AshSecretData.TREE) + Vector2(-20, 74))
	t.check(_free([AshSecretData.TREE[0] - .4, AshSecretData.TREE[1] + 1.6]), "you can stand by the tree")
	await t.shot("v139-tree.png")
	await _tap("vale:apple")
	t.check(AshSecrets.apple() == "got", "an apple")


func _v_plants() -> void:
	await _at("apple")
	await _say("bess", [AshSecretWords.Q_APPLE])
	var last: String = await _say("wenna", [AshSecretWords.Q_APPLE, AshSecretWords.Q_ON, AshSecretWords.Q_EAT])
	t.check(AshSecrets.apple() == "given" and last.contains("five") or last.contains("cinco"), "she keeps the pips")
	Save.d.vale.at = Save.d.played - KarmaData.DAY
	await _go(AshSecrets.sq(AshSecretData.PIPS.farm) + Vector2(20, 80))
	t.check(_free(AshSecretData.PIPS.farm), "nothing else is there")
	await t.shot("v139-pips.png")


func _v_roots() -> void:
	await _at("tree")
	await _tap("vale:see:tree")
	for i in 5:
		var q: Array = AshSecretData.ROOTS[i]
		t.check(_free(q), "root %d is somewhere you can go" % i)
		await _go(AshSecrets.sq(q) + Vector2(0, 40))
		if i == 0: await _tap("vale:root:0")
		if i == 1:
			await _hit("root", "earth", 5)
			t.check(int(AshSecrets._d().roots) == 1, "earth does nothing")
		await _hit("root", ["water", "plant", "steam"][i % 3], 3)
		t.check(int(AshSecrets._d().roots) == i + 1, "and it drinks")
		if i == 2:
			await t.step(400)
			await t.shot("v139-root.png")
	t.check(await _wait(func(): return AshSecrets.spring(), 300), "the spring comes up")
	await _still(true)
	Run.P.position = AshSecrets.sq([33.0, 85.4])
	await t.step(330)
	await t.shot("v139-spring.png")


func _v_bucket() -> void:
	await _at("apple")
	var b: Dictionary = _w().bucket
	await _go(b.p + Vector2(0, 34) if b.has("p") else AshSecrets.sq(AshSecretData.BUCKET) + Vector2(0, 34))
	await t.tap("interact")
	await t.step(20)
	t.check(Grip.carrying() and Grip.held.rock.has("bucket"), "you carry the bucket (%s)" % [Grip.held.keys()])
	Run.P.position = AshSecrets.sq(AshSecretData.WELL) + Vector2(0, 50)
	await t.step(6)
	await t.tap("interact")
	await t.step(6)
	t.check(Grip.carrying() and b.full, "and fill it")
	await t.shot("v139-bucket.png")
	Run.P.position = AshSecrets.sq(AshSecretData.ROOTS[0]) + Vector2(0, 44)
	await t.step(6)
	await t.tap("interact")
	await t.step(6)
	t.check(int(AshSecrets._d().roots) == 1 and not b.full and Grip.carrying(), "and pour it out")
	await t.tap("interact")
	await t.step(6)
	t.check(b.full, "the puddle fills it again")


func _v_well() -> void:
	await _at("apple")
	Save.d.flow.state = "dry"
	t.check(AshSecrets.water(AshSecrets.sq(AshSecretData.WELL)) == "dry", "the morning after, mud")
	Save.d.flow.state = "done"
	t.check(AshSecrets.water(AshSecrets.sq(AshSecretData.WELL)) == "wet", "later, water")
	t.check(AshSecrets.water(Vector2(92.6, 84.6) * 48) == "wet", "and at the springs")


func _v_spring() -> void:
	await _at("spring")
	await t.step(20)
	await _go(AshSecrets.sq(AshSecretData.SPRING) + Vector2(110, 0))
	await _tap("vale:see:spring")
	Artifacts.give("shell")
	t.check(Hermit.secret_in("cinder"), "the shell still murmurs")


func _v_thanks() -> void:
	await _at("apple")
	Save.d.vale.merge({"roots": 5, "spring": true, "apple": ""}, true)
	var had := Purse.coins()
	await _say("wenna", [AshSecretWords.Q_ON, AshSecretWords.Q_TAKE])
	t.check(AshSecrets._d().thanked and Purse.coins() == had + AshSecretData.COINS, "she pays you")


func _v_slows() -> void:
	await _at("spring")
	t.check(is_equal_approx(AshSecrets.slows("farm", Vector2(40, 50) * 48), .7) and AshSecrets.slows("camp", Vector2(40, 50) * 48) == 1.0 and AshSecrets.slows("farm", Vector2(90, 40) * 48) == 1.0, "wet ground slows it, by the farm and nowhere else")


func _v_shy() -> void:
	await _at("shy")
	var v := Spout.vent(SpoutData.SHY)
	Run.P.position = v + Vector2(0, -330)
	await t.step(120)
	t.check(Spout.jet(4) == 2.0, "far away, still")
	Run.P.position = v + Vector2(0, -150)
	await t.step(60)
	t.check(Spout.jet(4) > 0 and Spout.jet(4) < .5, "near, it blows (%.2f)" % Spout.jet(4))
	await t.shot("v139-shy.png")
	await t.step(300)
	t.check(Spout.jet(4) > 0 and Spout.jet(4) < .5, "and doesn't stop")
	var hp: float = Run.P.hp
	Run.P.position = v + Vector2(0, -30)
	await t.step(20)
	t.check(Run.P.hp < hp and Run.P.position.distance_to(v) > 60, "and throws you off")
	await t.step(60)


func _v_takes() -> void:
	for way in ["absorb", "frost"]:
		await _at("shy")
		var v := Spout.vent(SpoutData.SHY)
		Run.P.position = v + Vector2(0, -150)
		await t.step(40)
		if way == "absorb":
			t.check(AshSecrets.answers("steam", "absorb").get("what", "") == "shy", "its steam can be taken in")
			AshSecrets.conjure("steam", "absorb", "shy")
		else: await _hit("shy", "frost", 4)
		t.check(Spout.jet(4) == 2.0, "%s: quiet" % way)
		await t.step(6)
		await t.shot("v139-shy-%s.png" % way)
		var hp: float = Run.P.hp
		await _go(v + Vector2(0, -66))
		await _tap("vale:reach")
		t.check(Artifacts.has("warmstone") and Run.P.hp >= hp, "%s: the warm stone" % way)
	var blew := false
	var still := false
	for i in 200:
		await t.step(5)
		var k := Spout.jet(4)
		if k >= 0 and k <= 1: blew = true
		else: still = true
	t.check(blew and still, "and it keeps time like the others")


func _v_pushes() -> void:
	for el in ["earth", "steel", "plant"]:
		await _at("shy")
		Run.P.position = Spout.vent(SpoutData.SHY) + Vector2(60, -170)
		await _hit("shy", el, 4)
		t.check(AshSecrets.stone() == "out", "%s brings it out" % el)
		await t.step(80)
		await _go(AshSecrets.sq(AshSecretData.FALLS) + Vector2(20, 20))
		if el == "earth": await t.shot("v139-stone.png")
		t.check(_free(AshSecretData.FALLS), "it falls where you can go")
		await _tap("vale:stone")
		t.check(Artifacts.has("warmstone"), "and it's yours")


func _v_wrong() -> void:
	await _at("shy")
	Run.P.position = Spout.vent(SpoutData.SHY) + Vector2(0, -200)
	for el in ["fire", "water", "wind", "lightning", "sand", "steam"]: await _hit("shy", el, 6)
	t.check(AshSecrets.stone() == "", "the others do nothing")
	t.check(AshSecrets.answers("fire", "create").is_empty(), "nor offer anything in the book")


func _v_warm() -> void:
	await _at("shy")
	Combat.freeze_e(Run.P, 2.0)
	t.check(Run.P.frozen > 0, "without it you freeze")
	Run.P.frozen = 0
	Run.P.st.frost = 0
	Artifacts.give("warmstone")
	Save.d.artifacts.worn = ["warmstone"]
	Combat.freeze_e(Run.P, 2.0)
	Combat.apply_status(Run.P, "frost", 10, null, false, Run.P.x, Run.P.y)
	t.check(Run.P.frozen <= 0 and Run.P.st.frost <= 0, "with it, neither frozen nor slowed")
	Combat.apply_status(Run.P, "water", 10, null, false, Run.P.x, Run.P.y)
	t.check(Run.P.st.water > 0, "the rest still gets to you")


func _v_talks() -> void:
	await _at("apple")
	Save.d.vale.apple = ""
	for id in ["nell", "bess", "joss", "odger", "wenna", "wat"]:
		for i in 25:
			var b := _box(id)
			Run.dialog_next = {}
			if b.is_empty() or b.options.is_empty(): t.check(false, "%s has something to say" % id)
	t.check(true, "nobody breaks")


func _v_keeps() -> void:
	await _at("filled")
	Save.d.vale.merge({"roots": 3, "crack": true, "stone": "out", "apple": "given", "at": 0.0}, true)
	main.world.enter_zone("rise", Vector2(1400, 1400))
	await t.step(10)
	main.world.enter_zone("cinder", AshSecrets.sq([156.6, 38.4]))
	await _still(true)
	t.check(_w().bank == null and _w().edge == null and _w().shy == null and _w().root.position == AshSecrets.sq(AshSecretData.ROOTS[3]), "everything is as you left it")
	await _over()


func _v_looks() -> void:
	await _at("last")
	await t.step(30)
	await t.shot("v139-last.png")

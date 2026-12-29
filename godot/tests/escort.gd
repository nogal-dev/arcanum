extends RefCounted
## The carts you go along with (v0.174). flour, oil and cloth play each one whole; the rest look at one thing.
## node tools/godot/test.mjs escort [ways | board | flour | oil | cloth | calm | fall | pay | close] [es]

const PARTS := ["ways", "board", "flour", "oil", "cloth", "calm", "fall", "pay", "close"]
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
	Adventurers.rehearse(t.main.world, what)
	await t.step(20)
	t.player().hp = t.player().max


func _begin(what: String) -> void:
	await _go(what)
	t.check(Escort.on(), "the cart is there (%s)" % what)
	t.player().position = Adventurers._free(Escort.here() + Vector2(0, 74), 13)
	await t.step(8)
	t.check(Run.talk_to == "adv:cart", "and you can talk to whoever drives (%s)" % Run.talk_to)
	var d := Quests.talk("adv:cart", func(): pass, func(): pass)
	t.check(d.options.size() == 2 and d.text != "", "they say what it is about")
	await t.shot("escort_%s_0.png" % what)
	d.options[0].fn.call()
	await t.step(3)


## Every step of the road is ground a cart can take, and nothing but itself is in its way.
func _ways() -> void:
	for id in EscortData.CARTS:
		await _go(id)
		var W := Escort.w
		for b in ["cart", "horse"]: Run.zone.get_node("Escort/" + b).collision_layer = 0
		await t.step(4)
		var bad := []
		var s := 0.0
		while s <= W.at[-1]:
			var p := Escort.point(s)
			for side: float in [-18, 0, 18]:
				var q := p + Escort.along(s).orthogonal() * side
				if Run.zone.bad_step(q, 12) or Run.zone.in_lava(q): bad.append((q / 48).snapped(Vector2(.1, .1)))
			s += 24
		t.check(bad.is_empty(), "%s: the road is clear, %d units, %d s without stopping %s" % [id, W.at[-1], W.long / W.c.speed, bad.slice(0, 10)])


func _board() -> void:
	await _go("board")
	Save.d.went = ["quarry", "cinder", "crag", "marsh", "hub"]
	var d := Adventurers._d()
	var last := ""
	var kinds := {}
	for day in 8:
		d.day = -1
		Save.d.day = Save.d.get("day", 0)
		Adventurers.deal()
		var one: Array = d.up.filter(func(id): return Adventurers.job(id).kind == "escort")
		t.check(one.size() == 1 and one[0] != last, "one cart each day and not yesterday's (%s)" % str(one))
		t.check(d.up.size() <= 5, "and no more than fit")
		last = one[0] if not one.is_empty() else ""
		kinds[last] = 1
	t.check(kinds.size() > 1, "they change")
	d.up = ["flour", "oil", "cloth"]
	d.gone = []
	d.day = Adventurers.today()
	Run.front_now = "board"
	await t.step(50)
	await t.shot("escort_board.png")
	Input.action_press("dash")
	await t.step(3)
	Input.action_release("dash")
	await t.step(40)


func _tp(p: Vector2) -> void: t.player().position = Adventurers._free(p, 13)
func _hit(e: Enemy, el := "steel", n := 5.0) -> void: Combat.hit_enemy(e, n, el, Rules.mods_for(el, "orb"), {"form": "orb"})


## Along with it to the end: every thief is hit, everything picked up, every fire put out.
func _along(until: float, care := true) -> int:
	var W := Escort.w
	var k := 0
	var seen := {}
	while not W.done and k < until * 60:
		k += 1
		await t.step(1)
		t.player().hp = t.player().max
		if not is_same(Escort.w, W): break
		if k % 6: continue
		for e in W.all.duplicate():
			if not is_instance_valid(e) or e.hp <= 0: continue
			seen[e.get_instance_id()] = 1
			if Escort.carries(e) and not W.has("pic"):
				W.pic = 1
				_tp(e.position + Vector2(110, 60))
				await t.step(3)
				await t.shot("escort_%s_took.png" % W.id)
			if care and Escort.carries(e): _hit(e)
			elif care and e.get_meta("escort") == "foes" and e.position.distance_to(Escort.here()) < 300: _hit(e, "steel", 400)
		if not W.air.is_empty() and not W.has("pic2"):
			W.pic2 = 1
			await t.shot("escort_%s_spit.png" % W.id)
		if W.fire.size() > 0 and not W.has("pic3"):
			W.pic3 = 1
			await t.step(100)
			await t.shot("escort_%s_fire.png" % W.id)
		if care and not W.fire.is_empty(): _hit(W.e, "water")
		if not W.loose.is_empty():
			if not W.has("pic4") and W.loose[0].t > .25:
				W.pic4 = 1
				_tp(W.loose[0].p + Vector2(0, 90))
				await t.step(2)
				await t.shot("escort_%s_loose.png" % W.id)
			if care and not W.loose.is_empty() and W.loose[0].t > 1: t.player().position = W.loose[0].p
			elif not care: _tp(Escort.here() + Vector2(0, 90))
		else: _tp(Escort.here() + Escort.along(W.s).orthogonal() * 86)
		if W.s > W.long * .5 and not W.has("half"):
			W.half = 1
			await t.shot("escort_%s_half.png" % W.id)
	print("   %s: %d s, %d came, %d of six" % [W.id, k / 60, seen.size(), W.slots.size()])
	return seen.size()


func _flour() -> void:
	await _begin("flour")
	var came := await _along(200)
	t.check(Escort.w.done and Escort.count() == 6, "all six get there")
	t.check(came == 7, "and seven came for them (%d)" % came)
	t.check(Adventurers.mine("flour").state == "back" and Adventurers.pay_of("flour") == 50, "Odile pays all of it")
	await t.shot("escort_flour_end.png")


func _oil() -> void:
	await _begin("oil")
	Escort._light(2)
	await t.step(40)
	t.player().position = Adventurers._free(Escort.here() + Vector2(0, 74), 13)
	await t.step(6)
	t.check(Run.talk_to == "adv:burn", "you can pull it off")
	Escort.throw_off()
	await t.step(30)
	await t.shot("escort_oil_off.png")
	t.check(Escort.count() == 5 and Escort.w.fire.is_empty(), "that one is lost and no other")
	await _along(260)
	t.check(Escort.w.done and Escort.count() == 5, "five get there (%d)" % Escort.count())
	await t.shot("escort_oil_end.png")
	# nobody does anything: it goes from one to the next
	await _go("oil")
	Escort.start()
	Escort._light(0)
	for i in 60 * 19: await t.step(1)
	t.check(Escort.count() <= 4 and not Escort.w.fire.is_empty(), "left alone it spreads (%d left)" % Escort.count())


func _cloth() -> void:
	await _begin("cloth")
	t.check(Escort.gusty(), "there are gusts here")
	await _along(200)
	t.check(Escort.w.done and Escort.count() >= 5, "nearly all of it gets there (%d)" % Escort.count())
	t.check(Escort.w.has("pic4"), "and the wind did take some")
	await t.shot("escort_cloth_end.png")


func _calm() -> void:
	await _go("cloth")
	Save.d.nest = Save.d.get("nest", {})
	Adventurers.w.clear()
	Escort.w.stops = Escort.w.c.calm.duplicate()
	Adventurers.w = {"world": t.main.world, "zone": Run.zone, "t": 0.0, "pack": {}, "people": {}, "call": 2.0, "buzz": 0.0, "sting": 0, "sting_t": 0.0, "blow": -9.0, "say_t": 99.0, "stay": false, "hum": 0}
	Escort.start()
	var came := await _along(240)
	t.check(came >= 5 and Escort.w.done, "hawks instead (%d), and it gets there with %d" % [came, Escort.count()])


func _fall() -> void:
	await _begin("flour")
	await t.step(200)
	t.check(Escort.w.s > 80, "it goes (%d)" % Escort.w.s)
	Escort.w.slots.pop_back()
	Escort._keep()
	t.player().hp = -9999
	await t.step(200)
	t.check(Run.mode == "play" and not Escort.going(), "you have fallen and woken up (%s)" % Run.zone.id)
	await t.main.world.enter_zone("quarry", Vector2(5700, 7900))
	await t.step(20)
	t.check(Escort.on() and Escort.count() == 5, "and it is there again with what it had (%d)" % Escort.count())
	Escort.start()
	t.player().position += Vector2(700, 0)
	var was: float = Escort.w.s
	await t.step(120)
	t.check(Escort.w.s - was < 12, "far from you it doesn't move")


func _pay() -> void:
	await _go("flour")
	Escort.w.slots.resize(4)
	Escort._end()
	t.check(Adventurers.pay_of("flour") == 33, "four of six (%d)" % Adventurers.pay_of("flour"))
	Escort.w = {}
	await _go("flour")
	Escort.w.slots = []
	Escort._end()
	t.check(Adventurers.pay_of("flour") == 0, "nothing for nothing")


## Only pictures: the cloth in the air, the fire half way, a thief with its sack, night.
func _close() -> void:
	await _go("cloth")
	Escort.w.s = 700.0
	Escort.w.a = Escort.along(700).angle()
	Escort.w.ha = Escort.w.a
	var c := Escort.here()
	t.player().position = c + Vector2(-60, 90)
	Escort.w.slots = [0, 1, 2]
	for i in 3: Escort.w.loose.append({"p": c + Vector2(-150 - 90 * i, 60 - 50 * i), "v": Vector2(-150, 20) if i < 2 else Vector2.ZERO, "i": 3 + i, "t": 0.0, "a": i * .7})
	await t.step(70)
	for l in Escort.w.loose.slice(0, 2): l.v = Vector2(-160, 20)
	await t.step(5)
	await t.shot("escort_near_cloth.png")
	await _go("oil")
	Escort.w.s = 900.0
	Escort.w.a = Escort.along(900).angle()
	Escort.w.ha = Escort.w.a
	t.player().position = Escort.here() + Vector2(60, 90)
	Escort.w.fire = {1: 8.0, 3: 3.0, 4: .5}
	await t.step(12)
	await t.shot("escort_near_oil.png")
	await _go("flour")
	Escort.start()
	Escort.w.s = Escort.w.long * .5
	t.player().position = Escort.here() + Vector2(-90, 60)
	for i in 80:
		await t.step(4)
		if Escort.w.all.any(Escort.carries): break
	await t.step(30)
	await t.shot("escort_near_flour.png")

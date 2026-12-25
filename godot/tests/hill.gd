extends "res://tests/signe.gd"
## What Greystone Quarry's hill keeps (v0.120): the stone that walks and the room under the nine, Clover and her shepherd, the islet's
## chest and the block with dry wedges. Run one part alone: node tools/godot/test.mjs hill <part>   (parts named look... only take pictures)

const HILL := ["walks", "stops", "push", "home", "room", "clover", "gerda", "block", "islet", "walk_all", "look", "look2", "look3", "look4"]
const S = preload("res://data/secret_data.gd")


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in HILL)
	for part in HILL:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.fixed_random = -1
			Run.dialog_next = {}
			if t.main.dialog.visible: t.main.dialog.close()
			TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
			await call("_h_" + part)


func _on(what: String) -> void:
	await t.from_save("mid", "hub", Vector2(1500, 1268))
	QuarrySecrets.rehearse(t.main.world, what)
	await t.step(4)
	_ready_()
	for e in Run.E: e.position += Vector2(9000, 9000) if e.trouble == "" else Vector2.ZERO
func _live() -> QuarrySecrets: return QuarrySecrets.live
## Walk by hand to a point, looking there (so with the stone behind).
func _walk(to: Vector2, look := Vector2.INF) -> void:
	for i in 4000:
		if P.position.distance_to(to) < 8: return
		P.position = P.position.move_toward(to, 2.8)
		P.aim = look if look != Vector2.INF else P.position + (to - P.position).normalized() * 200
		t.main.world.test_input = {"aim": P.aim}
		await t.step(1)
		P.hp = P.max


func _h_walks() -> void:
	await _on("stone")
	var from: Vector2 = _live().stone.p
	t.check(from.distance_to(QuarrySecrets.sq(S.LONE)) < 4, "it stands by itself in the south")
	await _go(from + Vector2(0, 60))
	t.check(Run.talk_to == "secret:lone", "you can look at it: %s" % Run.talk_to)
	QuarrySecrets.use("secret:lone")
	P.position = from + Vector2(0, -60)      # (round it: it is solid)
	await _walk(from + Vector2(0, -100))
	await _walk(from + Vector2(0, -400))
	var p: Vector2 = _live().stone.p
	t.check(p.distance_to(from) > 90, "with your back to it, it comes after you: %d" % p.distance_to(from))
	t.check(not t.main.world.zone.bad_step(P.position, 12), "(on open ground)")


func _h_stops() -> void:
	await _on("stone")
	QuarrySecrets._d().woken = true
	var from: Vector2 = _live().stone.p
	await _walk(from + Vector2(0, -100))
	await _walk(from + Vector2(0, -300))
	await _walk(from + Vector2(0, -420), from)
	var p: Vector2 = _live().stone.p
	for i in 60:
		P.aim = p
		t.main.world.test_input = {"aim": p}
		await t.step(1)
	t.check(_live().stone.p.distance_to(p) < 3, "it doesn't move while you look at it")
	var far: Vector2 = P.position + Vector2(0, -900)
	P.position = far
	for i in 60:
		P.aim = far + Vector2(0, -100)
		t.main.world.test_input = {"aim": P.aim}
		await t.step(1)
	t.check(_live().stone.p.distance_to(p) < 12, "nor when you leave it far behind")


func _h_push() -> void:
	await _on("stone")
	QuarrySecrets._d().woken = true
	_live()._put_stone(QuarrySecrets.sq(S.LONE) + Vector2(0, -500))
	_live().stone.crumbs = [P.position]
	_live().stone.moved = 100.0
	P.position = _live().stone.p + Vector2(0, -46)
	for i in 40:
		P.aim = P.position + Vector2(0, -200)
		t.main.world.test_input = {"aim": P.aim}
		await t.step(1)
	t.check(_live().stone.p.distance_to(QuarrySecrets.sq(S.LONE)) < 6, "if it catches you it pushes you, and is back where it was")


func _h_home() -> void:
	await _on("ring")
	await _go(QuarrySecrets.sq(S.GAP) + Vector2(40, 0))
	t.check(Run.talk_to == "secret:gap", "there is a hole in the ring: %s" % Run.talk_to)
	P.position = QuarrySecrets.sq([28.4, 24.6])
	await _walk(QuarrySecrets.sq([24.6, 23.2]))
	for i in 1500:
		if QuarrySecrets._d().home: break
		P.aim = P.position + (P.position - _live().stone.p).normalized() * 300
		t.main.world.test_input = {"aim": P.aim}
		await t.step(1)
	t.check(QuarrySecrets._d().home, "it goes into its place (%s)" % [QuarrySecrets._d().lone])
	t.check(await _wait(func(): return _live().stone.sink >= 1, 300), "and the middle sinks")
	await _go(QuarrySecrets.sq(S.RING))
	t.check(Run.talk_to == "secret:down", "there are steps: %s" % Run.talk_to)
	t.check(Rumours.settled("nine"), "and the rumour is settled")


func _h_room() -> void:
	await _on("ring")
	QuarrySecrets._d().home = true
	QuarrySecrets.use("secret:down")
	await t.step(5)
	t.check(t.main.world.zone.id == "under" and QuarrySecrets.below(), "you go down")
	t.check(not t.main.world.zone.bad_step(P.position, 12), "to where there is room")
	await _go(QuarrySecrets.sq(S.HANGS) + Vector2(0, 40))
	t.check(Run.talk_to == "secret:hang", "something hangs in the middle: %s" % Run.talk_to)
	await _press()
	t.check(Artifacts.has("plumb"), "the plumb line is yours")
	await _go(QuarrySecrets.sq(S.WALL) + Vector2(0, 60))
	t.check(Run.talk_to == "secret:wall" and not t.main.world.zone.bad_step(P.position, 10), "and the wall can be read: %s" % Run.talk_to)
	t.main.world.enter_zone("quarry", Vector2(1152, 1056))
	await t.step(4)
	t.check(not t.main.world.zone.bad_step(P.position, 12) and _live().stone.sink >= 1, "you come out in the ring, still open")


func _h_clover() -> void:
	await _on("clover")
	for q in S.CLOVER:
		t.check(not t.main.world.zone.bad_step(QuarrySecrets.sq(q), 14), "she stands on open ground %s" % [q])
	for q in S.CLOVER: await _walk(QuarrySecrets.sq(q) + Vector2(-60, 0))
	t.check(await _wait(func(): return QuarrySecrets._d().clover == "below", 400), "she goes in by her gap")
	await _go(QuarrySecrets.sq(S.SLIPS) + Vector2(0, 40))
	t.check(Run.talk_to == "secret:clover", "you find her below: %s" % Run.talk_to)
	t.check(QuarrySecrets.sq(S.SLIPS).distance_to(Signe.outside()) < 300, "by the gallery")
	await _press()
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(2)
	t.main.world.enter_zone("quarry", QuarrySecrets.sq(S.GERDA) + Vector2(-20, 70))
	await t.step(4)
	t.check(_live().clover.p.distance_to(QuarrySecrets.sq(S.CLOVER_HOME)) < 10, "and later she is home by herself")
	t.check(_pick(_hear("gerda"), W.Q_CLOVER) and _next().text == tt(W.G_CLOVER), "you tell Gerda")
	Run.dialog_next = {}


func _h_gerda() -> void:
	await _on("gerda")
	await _go(QuarrySecrets.sq(S.GERDA) + Vector2(-10, 46))
	t.check(Run.talk_to == "gerda", "she is by her house: %s" % Run.talk_to)
	t.main.dialog.open("gerda")
	await t.step(3)
	t.check(Rumours.known("clover"), "and what she says is a rumour")
	t.main.dialog.close()


func _h_block() -> void:
	await _on("block")
	var e: Enemy = Run.E.filter(func(x): return QuarrySecrets.is_stand_in(x))[0]
	Combat.hit_enemy(e, 40.0, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	t.check(QuarrySecrets._d().block == 0.0, "fire does nothing to it")
	var xp: float = Save.d.xp.get("water", 0.0)
	for i in 3: Combat.hit_enemy(e, 40.0, "water", Rules.mods_for("water", "orb"), {"form": "orb"})
	await t.step(60)
	t.check(QuarrySecrets._d().split, "water swells the wedges and it splits")
	t.check(Save.d.xp.get("water", 0.0) > xp, "and teaches something of water")
	await _go(QuarrySecrets.sq(S.BLOCK) + Vector2(0, 66))
	t.check(Run.talk_to == "secret:block", "you can look at the shell: %s" % Run.talk_to)


func _h_islet() -> void:
	await _on("islet")
	t.check(Crossing.here(), "the flooded cut can be crossed")
	await _go(Vector2(77.2 * 48, 78.0 * 48))
	var a := Crossing.answers("frost", "create")
	t.check(not a.is_empty() and not a.has("none"), "frost answers it: %s" % [a.get("does", {}).get("as", a)])
	var mid := Vector2(a.p) if a.has("p") else P.position
	t.check(t.main.world.zone.bad_step(mid, 10), "there is water between")
	Crossing.conjure("frost", "create", a)
	await t.step(240)
	var ok := true
	for i in 12: if t.main.world.zone.bad_step(mid + a.n * lerpf(-84, 84, i / 11.0), 11): ok = false
	t.check(ok, "and now you can walk over")
	t.check(not t.main.world.zone.bad_step(QuarrySecrets.sq([76.6, 81.9]), 12), "onto the islet")
	await _go(QuarrySecrets.sq(S.CHEST) + Vector2(0, -40))
	t.check(Run.talk_to == "secret:chest", "to its chest: %s" % Run.talk_to)
	QuarrySecrets.use("secret:chest")
	t.main.paper.open("turns")
	await t.step(20)
	await t.shot("hill_book.png")
	t.main.paper.close()
	t.check(Rumours.known("signe"), "the shift book tells of the four")
	await t.shot("hill_isle.png")


## The way home: from where it stands to the ring, on open ground and never up or down a step.
func _h_walk_all() -> void:
	await _on("stone")
	var z: Zone = t.main.world.zone
	var G := 32.0
	var from := Vector2i((QuarrySecrets.sq(S.LONE) + Vector2(0, -70)) / G)
	var goal := Vector2i((QuarrySecrets.sq(S.GAP) + Vector2(0, 60)) / G)
	var lv := Heights.level(z, Vector2(from) * G)
	var seen := {from: 0}
	var open := [from]
	while not open.is_empty() and not seen.has(goal):
		var c: Vector2i = open.pop_front()
		for u in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var q: Vector2i = c + u
			if seen.has(q) or q.x < 2 or q.y < 2 or q.x * G > z.size.x - 60 or q.y * G > z.size.y - 60: continue
			if Heights.level(z, Vector2(q) * G) != lv or z.bad_step(Vector2(q) * G, 14): continue
			seen[q] = seen[c] + 1
			open.append(q)
	t.check(seen.has(goal), "there is a way home on the level (%d squares, %d looked at)" % [seen.get(goal, -1) * G / 48, seen.size()])


func _shot(n: String) -> void:
	Run.banner.t = 0.0
	Run.fade = 0.0
	await t.step(3)
	await t.shot(n)
func _h_look() -> void:
	await _on("stone")
	await t.step(30)
	await _shot("hill1.png")
	await _walk(_live().stone.p + Vector2(60, -100))
	await _walk(_live().stone.p + Vector2(60, -600))
	await _shot("hill2.png")
func _h_look2() -> void:
	await _on("ring")
	P.position = QuarrySecrets.sq([24, 22.4])
	await _shot("hill3.png")
	QuarrySecrets._d().home = true
	t.main.world.enter_zone("quarry", QuarrySecrets.sq([24, 21.8]))
	await t.step(20)
	await _shot("hill4.png")
func _h_look3() -> void:
	await _on("ring")
	t.main.world.enter_zone("under", QuarrySecrets.sq([9, 10.4]))
	await t.step(20)
	while QuarrySecrets.pulse() < .8: await t.step(1)
	await _shot("hill5.png")
	await _on("gerda")
	await t.step(20)
	await _shot("hill6.png")
func _h_look4() -> void:
	await _on("block")
	await _shot("hill7.png")
	QuarrySecrets._d().split = true
	await _shot("hill8.png")
	await _on("clover")
	await t.step(20)
	await _shot("hill9.png")

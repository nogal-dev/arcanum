extends RefCounted
## What hangs from your belt (v0.120, core/artifacts.gd): the canary sings before a blow you can't see, a spell on the heartbeat's beat
## costs nothing, the plumb line takes the hurt out of a fall, and one hook means choosing.
## Run one part alone: node tools/godot/test.mjs artifacts <part>

const PARTS := ["give", "canary", "beat", "fall", "belt", "look"]
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
			await call("_" + part)


func _with(ids: Array, zone := "quarry", at := Vector2(118, 158) * 48) -> void:
	await t.from_save("mid", zone, at)
	Save.d.artifacts = {"have": ids.duplicate(), "worn": ids.slice(0, 1)}
	for e in Run.E: e.hp = 0
	await t.step(2)


func _give() -> void:
	await _with([])
	t.check(not Artifacts.any(), "you begin with none")
	Artifacts.give("canary")
	t.check(Artifacts.worn("canary"), "the first goes on the hook")
	Artifacts.give("plumb")
	t.check(Artifacts.has("plumb") and not Artifacts.worn("plumb"), "the second waits for you to choose")
	Artifacts.give("plumb")
	t.check(Save.d.artifacts.have.size() == 2, "and nothing is given twice")
	Artifacts.hang("plumb")
	t.check(Artifacts.worn("plumb") and not Artifacts.worn("canary"), "one hook: one takes the other's place")
	Run.fight = 3.0
	Artifacts.hang("canary")
	t.check(Artifacts.worn("plumb"), "not in the middle of a fight")
	Run.fight = 0.0
	Artifacts.hang("plumb", false)
	t.check(Save.d.artifacts.worn.is_empty(), "and it can be left empty")


func _ball(from: Vector2) -> void:
	var P := Run.P
	var v := (P.position - from).normalized() * 300
	Run.PR.append(Spells.proj({"team": "enemy", "x": from.x, "y": from.y, "vx": v.x, "vy": v.y, "life": 3.0, "el": "earth", "dmg": 1.0}))


func _canary() -> void:
	await _with(["canary"])
	var P := Run.P
	var way := (P.aim - P.position).normalized()
	_ball(P.position + way * 110)
	await t.step(12)
	t.check(Run.time - Artifacts.sang > 1 and Engine.time_scale == 1.0, "it says nothing of what you can see")
	Run.PR.clear()
	_ball(P.position - way * 200)
	var hp := P.hp
	var n := 0
	while Run.time - Artifacts.sang > .5 and n < 90:
		await t.step(1)
		n += 1
	t.check(n < 90 and P.hp >= hp, "from behind, it sings before it lands (%d)" % n)
	t.check(Engine.time_scale < 1, "and everything slows")
	var began := Time.get_ticks_msec()
	while Engine.time_scale < 1 and Time.get_ticks_msec() - began < 3000: await t.get_tree().process_frame
	t.check(Engine.time_scale == 1.0 and Time.get_ticks_msec() - began < 1500, "for half a second (%d ms)" % (Time.get_ticks_msec() - began))
	Run.PR.clear()
	var was := Artifacts.sang
	_ball(P.position - way * 200)
	await t.step(30)
	t.check(Artifacts.sang == was, "and then it keeps quiet")
	Artifacts._next = 0
	Run.PR.clear()
	Run.TE.append({"kind": "ring", "x": P.x, "y": P.y, "x2": 0.0, "y2": 0.0, "r": 60.0, "w": 0.0, "t": .3, "total": 1.0, "el": "earth", "form": "nova", "dmg": 1.0, "hazard": true})
	await t.step(2)
	t.check(Run.time - Artifacts.sang < .3, "of a roof coming down it always tells")
	t.main.book.open_section("self")
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	t.check(Engine.time_scale == 1.0, "nothing stays slow behind the book")
	t.main.book.close()


func _beat() -> void:
	await _with(["heartbeat"])
	var P := Run.P
	var cast := func(at: float) -> float:
		Run.time = 400.0 + at
		Run.cds = [0.0, 0.0, 0.0, 0.0]
		P.mana = 40.0
		Spells.cast_slot(0, P.x + 200, P.y)
		return 40.0 - P.mana
	t.check(cast.call(0.05) == 0.0, "on the beat, a spell costs nothing")
	t.check(Run.cds[0] > 0, "but its rest is the same")
	t.check(cast.call(3.9) == 0.0, "a hair early counts")
	t.check(cast.call(2.0) > 0.0, "between beats, the same as ever")
	Artifacts.hang("heartbeat", false)
	t.check(cast.call(0.05) > 0.0, "off your belt it does nothing")


func _fall() -> void:
	await _with(["plumb"])
	var P := Run.P
	var hp := P.hp
	P.land(3)
	t.check(P.hp == hp, "three levels down, and nothing")
	Artifacts.hang("plumb", false)
	P.land(3)
	t.check(P.hp < hp, "without it, it hurts")


func _belt() -> void:
	await _with(["canary", "plumb", "heartbeat"])
	var b: Book = t.main.book
	b.open_section("self", "belt")
	await t.step(4)
	for id in ArtifactData.IDS:
		b.gsel = id
		b.refresh()
		await t.step(3)
		await t.shot("belt-" + id + ".png")
	Artifacts._d().hooks = 2
	b.refresh()
	await t.step(4)
	await t.shot("belt-two.png")
	var btn: Button = b.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "hang:plumb").front() if b.gsel == "plumb" else null
	b.gsel = "plumb"
	b.refresh()
	await t.step(2)
	btn = b.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "hang:plumb").front()
	t.check(btn != null, "the page has its button")
	if btn: btn.pressed.emit()
	await t.step(2)
	t.check(Artifacts.worn("plumb"), "and it hangs it")
	b.close()


func _look() -> void:
	for id in ArtifactData.IDS:
		await _with([])
		var P := Run.P
		t.main.world.camera.zoom = Vector2.ONE * 3
		Artifacts.give(id)
		await t.step(60)
		await t.shot("got-" + id + ".png")
		if id == "canary": Artifacts._sing()
		await t.step(10)
	t.main.world.camera.zoom = Vector2.ONE

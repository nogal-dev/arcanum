extends RefCounted
## v0.94: the Abyssal Archivist's fight, in the flooded reading room. One part alone: node tools/godot/test.mjs master <part>

const PARTS := ["hallway", "ring", "under", "wave", "reach", "bolt", "floor", "strand", "letgo", "opens", "high", "drink", "ice", "fury", "raft", "end", "back"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
			main.world.test_input = {}


func _sq(x: float, y: float) -> Vector2: return Vector2(x, y) * 48
func _hall() -> Dictionary: return Archive.w.rooms.hall
const LOW := 0.0
const HIGH := 11.5


## In the hall with him awake and the tide where it is asked, without the droplets.
func _go(p: Vector2, phase := LOW, hp := .9) -> Enemy:
	main.world.test_input = {}
	Archive.phase = phase
	Run.boss_down = {}
	await t.from_save("late", "archiveboss", p, {"archive": {}, "lights": {}})
	for e in Run.E: if e.trouble == "" and e.def.id == "droplet": e.hp = 0
	await t.step(2)
	Run.banner.t = 0.0
	var e: Enemy = Archive.w.e
	Archive.w.brought = 99
	if e != null and hp < 1:
		e.hp = e.max * hp
		Archive.w.woke = true
		e.aggro = true
	await t.step(1)
	return e


func _until(cond: Callable, frames: int) -> bool:
	for i in frames:
		Run.P.hp = Run.P.max
		if cond.call(): return true
		await t.step(1)
	return cond.call()


func _hurt(e: Enemy, el := "frost", much := 100.0) -> float:
	var was := e.hp
	var mods: Dictionary = Rules.mods_for(el, "ball")
	mods.crit = 0.0
	mods.tier = 0
	Combat.hit_enemy(e, much, el, mods, {"form": "ball", "no_status": true, "no_proc": true})
	return was - e.hp


func _shut_both() -> void:
	for i in 2: if Archive.w.sluices[i].open: ArchiveMaster.use(i)


func _hallway() -> void:
	var e: Enemy = await _go(_sq(5, 19), LOW, 1.0)
	t.check(e != null and ArchiveMaster.is_it(e) and e.r == MasterData.R, "he sits in the middle")
	t.check(not e.aggro, "reading while you come in")
	t.check(Run.zone.def.exits[0].to == "archive3", "back to the canal")
	await t.shot("v094-hall.png")
	Run.P.position = _sq(17, 18.6)
	t.check(await _until(func(): return e.aggro, 200), "he looks up as you come near")
	await t.step(30)
	await t.shot("v094-awake.png")


func _ring() -> void:
	# every bookcase of the ring is a dash from the next, and dry at high tide
	await _go(_sq(5, 19), HIGH)
	var S := [[7.4, 19, 1, 0], [12, 16.6, 0, -1], [17.4, 10.7, 1, 0], [24.4, 10.8, 1, 0], [32, 13.4, 0, 1], [32, 20.4, 0, 1], [27.6, 26.5, -1, 0], [19.6, 26, -1, 0]]
	for q in S:
		Run.P.position = _sq(q[0], q[1])
		Run.P.dash_cd = 0
		Run.P.iframes = 0
		await t.step(3)
		t.check(Archive.depth(Run.zone, Run.P.position) == 0, "dry at %s" % str([q[0], q[1]]))
		main.world.test_input = {"move": Vector2(q[2], q[3]), "dash": true, "slots": [false, false, false, false], "aim": Run.P.position}
		await t.step(1)
		main.world.test_input = {"move": Vector2(q[2], q[3]), "slots": [false, false, false, false], "aim": Run.P.position}
		var over := false
		for k in 45:
			Run.P.hp = Run.P.max
			await t.step(1)
			over = over or Run.P.position.distance_to(_sq(q[0], q[1])) > 90 and Archive.depth(Run.zone, Run.P.position) == 0 and Heights._lv(Run.zone, Heights._cell(Run.zone, Run.P.position)) == 2
		main.world.test_input = {}
		t.check(over, "a dash from %s takes you to the next" % str([q[0], q[1]]))


func _under() -> void:
	var e: Enemy = await _go(_sq(12, 18), 7.0)
	t.check(not Archive.w.under, "at low water he is out")
	var dry := _hurt(e)
	t.check(await _until(func(): return Archive.w.under, 400), "the tide takes him in")
	Archive.w.next = 9.0
	var wet := _hurt(e)
	t.check(dry > 0 and wet == 0, "out %d, under %d" % [dry, wet])
	await t.step(70)
	await t.shot("v094-under.png")
	t.check(await _until(func(): return not Archive.w.under, 1100), "and leaves him on the floor again")
	t.check(not Run.zone.bad_step(e.position, e.r * .6), "not inside anything")


func _wave() -> void:
	var e: Enemy = await _go(_sq(12, 18), HIGH)
	Archive.w.next = 0.0
	Archive.w.turn = 0
	t.check(await _until(func(): return ArchiveMaster.up(), 200), "he comes up to send a wave")
	t.check(_hurt(e) > 0, "and can be hit then")
	await t.step(45)
	await t.shot("v094-wave-warn.png")
	t.check(await _until(func(): return not Archive.w.waves.is_empty(), 100), "the wave goes")
	await t.step(12)
	await t.shot("v094-wave.png")
	var got := false
	for k in 150:
		Run.P.hp = Run.P.max
		await t.step(1)
		if Run.P.hp < Run.P.max: got = true
	t.check(got, "it hits you if you stand still")
	# stepping aside
	Run.P.position = _sq(12, 18)
	Run.P.hp = Run.P.max
	Archive.w.waves = [{"p": _sq(16, 18), "way": Vector2.LEFT, "gone": 0.0, "hit": false, "near": false, "dmg": 50.0}]
	Archive.w.next = 9.0
	Run.TE.clear()
	Run.P.position = _sq(12, 18) + Vector2(0, 125)
	for k in 60: await t.step(1)
	t.check(Run.P.hp >= Run.P.max * .99, "and misses you out of its way")


func _reach() -> void:
	await _go(_sq(12, 18), HIGH)
	Archive.w.next = 0.0
	Archive.w.turn = 1
	t.check(await _until(func(): return Run.TE.any(func(q): return q.get("abyss", false)), 60), "he strikes up from under you, and it warns")
	await t.step(30)
	await t.shot("v094-reach.png")
	Run.P.position = _sq(12, 20.6)
	Archive.w.next = 9.0
	Run.P.hp = Run.P.max
	await t.step(60)
	t.check(Run.P.hp >= Run.P.max * .99, "you can step out of it")


func _bolt() -> void:
	var e: Enemy = await _go(_sq(12, 18), HIGH)
	Archive.w.next = 9.0
	t.check(_hurt(e, "fire") == 0 and _hurt(e, "lightning") > 0, "only lightning reaches him down there")


func _floor() -> void:
	# you up on a bookcase at low water: he comes near, never up, and goes on casting
	var e: Enemy = await _go(_sq(12, 18), LOW)
	var top := 0
	var cast := 0
	var idx := e.atk_idx
	for k in 460:
		Run.P.hp = Run.P.max
		Run.P.position = _sq(11.4, 18)
		Archive.phase = 1.0
		await t.step(1)
		top = maxi(top, Heights._lv(Run.zone, Heights._cell(Run.zone, e.position)))
	cast = e.atk_idx - idx
	t.check(top == 0, "he stays on the floor")
	t.check(cast >= 3, "he goes on casting: %d" % cast)


func _strand() -> void:
	var e: Enemy = await _go(_sq(21.5, 17), LOW)
	var free := _hurt(e)
	_shut_both()
	await t.step(5)
	t.check(ArchiveMaster.stranded(), "both sluices shut at low water: stranded")
	var caught := _hurt(e)
	t.check(caught > free * 1.5, "he takes more: %d, %d" % [free, caught])
	await t.step(30)
	await t.shot("v094-stranded.png")
	Archive.phase = 8.0
	await t.step(120)
	t.check(_hall().level < .3, "the tide goes by outside")


func _letgo() -> void:
	var e: Enemy = await _go(_sq(17.6, 22.2), LOW)
	_shut_both()
	t.check(await _until(func(): return Archive.w.wrench >= 0, 700), "he crawls to a sluice and takes the wheel")
	await t.step(40)
	await t.shot("v094-wrench.png")
	e.hp -= e.max * .04
	await t.step(2)
	t.check(Archive.w.wrench < 0 and ArchiveMaster.shut(), "hurt, he lets go")
	t.check(await _until(func(): return Archive.w.wrench >= 0, 200), "and comes back to it")
	e.hp -= e.max * .04
	await t.step(2)
	t.check(Archive.w.wrench >= 0, "the second time it takes more")


func _opens() -> void:
	await _go(_sq(18, 14.4), LOW)
	_shut_both()
	t.check(await _until(func(): return not ArchiveMaster.shut(), 900), "left alone, he opens it")
	var i := 0 if Archive.w.sluices[0].open else 1
	t.check(Archive.w.sluices[i].jam > 0, "and jams the wheel")
	ArchiveMaster.use(i)
	t.check(Archive.w.sluices[i].open, "which you can't turn for a while")
	t.check(not ArchiveMaster.stranded(), "he is free")
	Run.P.position = ArchiveMaster.at(MasterData.SLUICES[i].wheel) + Vector2(-46, -10)
	await t.step(3)
	t.check(Run.talk_to == "archive:sluice:%d" % i, "you reach the wheel from the bookcase")
	Archive.w.sluices[i].jam = 0.0
	ArchiveMaster.use(i)
	t.check(ArchiveMaster.shut(), "later you can shut it again")


func _high() -> void:
	await _go(_sq(12, 18), HIGH)
	_shut_both()
	Archive.phase = 0.0
	await t.step(200)
	t.check(_hall().level > 1.9 and Archive.w.under and not ArchiveMaster.stranded(), "shut at high water, it stays up, and he is under it")
	ArchiveMaster.use(0)
	Archive.phase = 0.0
	t.check(await _until(func(): return _hall().level < .3, 400), "opened again, it goes")


func _drink() -> void:
	var e: Enemy = await _go(_sq(12, 18), HIGH)
	_shut_both()
	var a := Archive.answers("water", "absorb")
	t.check(a.get("do", "") == "empty", "the water in the hall can be absorbed")
	Archive.conjure("water", a)
	t.check(await _until(func(): return ArchiveMaster.stranded(), 400), "with both sluices shut, that strands him at any tide")
	t.check(e.hp > 0, "he lives")


func _ice() -> void:
	await _go(_sq(12, 18), HIGH)
	Archive.w.next = 9.0
	Archive.conjure("frost", Archive.answers("frost", "create"))
	await t.step(60)
	t.check(_hall().ice > 0 and Archive.w.under, "frozen over him")
	await t.shot("v094-ice.png")
	t.check(await _until(func(): return _hall().ice <= 0, 260), "he breaks it from below")
	t.check(ArchiveMaster.up(), "and stays up for a while")


func _fury() -> void:
	var e: Enemy = await _go(_sq(12, 18), LOW, .36)
	_shut_both()
	_hurt(e, "frost", e.max * .02)
	t.check(await _until(func(): return Archive.w.smash >= 0, 10), "badly hurt, he breaks the sluices")
	await t.step(45)
	await t.shot("v094-smash.png")
	t.check(await _until(func(): return Archive.w.rafts.size() == 3, 120), "the bookcases come down")
	t.check(Archive.w.sluices.all(func(s): return s.broken and s.open), "no sluice can be shut any more")
	Run.P.position = ArchiveMaster.at(MasterData.SLUICES[0].wheel) + Vector2(-46, -10)
	await t.step(2)
	t.check(Run.talk_to == "", "nor touched")
	t.check(Archive.w.rush > 1, "the tide runs faster")
	var turns := 0
	var was: bool = Archive.w.under
	for k in 1400:
		Run.P.hp = Run.P.max
		await t.step(1)
		if Archive.w.under != was:
			was = Archive.w.under
			turns += 1
	t.check(turns >= 3, "in and out of the water %d times in 23 seconds" % turns)


func _raft() -> void:
	var e: Enemy = await _go(_sq(12, 18), HIGH, .3)
	t.check(await _until(func(): return Archive.w.rafts.size() == 3, 200), "three rafts")
	Archive.phase = HIGH
	await t.step(90)
	var q: Dictionary = Archive.w.rafts[0]
	Run.P.position = q.p
	var was: Vector2 = q.p
	Archive.w.next = 3.0
	for k in 90:
		Run.P.hp = Run.P.max
		await t.step(1)
	t.check(q.p.distance_to(was) > 40 and Archive.raft_at(Run.P.position) == q, "one takes you round with it")
	await t.shot("v094-rafts.png")
	var through := 0
	for k in 700:
		Archive.phase = HIGH
		Run.P.hp = Run.P.max
		await t.step(1)
		if ArchiveMaster.up() and not Archive.raft_at(e.position).is_empty(): through += 1
	t.check(through == 0, "he never comes up through a raft")


func _end() -> void:
	var e: Enemy = await _go(_sq(12, 18), HIGH, .3)
	Save.d.seals.erase("tides")
	await t.step(200)
	Run.P.hp = Run.P.max
	e.hp = 0
	await t.step(3)
	t.check(Save.d.seals.has("tides"), "beaten: his seal")
	t.check(await _until(func(): return _hall().level == 0, 400), "the water goes for good")
	Archive.phase = HIGH
	await t.step(120)
	t.check(_hall().level == 0 and Archive.answers("water", "create").is_empty(), "and doesn't come back")
	await t.shot("v094-end.png")
	# out by the far landing, on foot
	Run.P.position = _sq(35.2, 22)
	main.world.test_input = {"move": Vector2.RIGHT, "slots": [false, false, false, false], "aim": Run.P.position + Vector2(100, 0)}
	await t.step(90)
	main.world.test_input = {"move": Vector2(1, -.6).normalized(), "slots": [false, false, false, false], "aim": Run.P.position + Vector2(100, 0)}
	t.check(await _until(func(): return main.world.zone.id == "marsh", 300), "the way out, up the far steps")


func _back() -> void:
	await _go(_sq(5, 19), HIGH)
	Run.boss_down = {"archivist": true}
	main.world.enter_zone("archiveboss", _sq(5, 19))
	await t.step(60)
	t.check(Archive.w.dead and _hall().level == 0, "come back, the hall lies dry and quiet")
	Run.boss_down = {}

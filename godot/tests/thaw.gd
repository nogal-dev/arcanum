extends RefCounted
## "The first one" (v0.156): where everybody stands, each way of opening the ice, what hurts them, and how it looks.
## node tools/godot/test.mjs thaw [places | steam | steel | pails | harm | leave | talk | look | frames] [es]

const PARTS := ["places", "steam", "steel", "pails", "harm", "leave", "talk", "look", "frames"]
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
	t.main.world.test_input = {}


func _go(what: String, how := "all") -> void:
	await t.from_save("mid", "rime", Drop.sq([96, 57]), {})
	Thaw.rehearse(t.main.world, what, how)
	Rules.invalidate()
	await t.step(40)


func _scene(who: String, how := "all"):
	if t.main.front.visible: await t.step(240)
	await _go("go:" + who, how)
	t.check(Run.talk_to == "thaw:go", "at the wall you can go on (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(24)
	Pulse.w.t = 1.0
	return t.main.front.scene


## A way round them, this far from their outline: the places it goes by, in order.
static func ring(s, off: float) -> Array:
	var c: Vector2 = s.AT + Vector2(320, 500) * s.BIG
	var out := []
	for i in 72:
		var u := Vector2.from_angle(-PI / 2 + i * TAU / 72)
		var r := 900.0
		while r > 20 and s.away((c + u * r).clamp(Vector2.ZERO, s.SIZE - Vector2.ONE)) > off: r -= 6
		out.append((c + u * r).clamp(Vector2(60, 30), s.SIZE - Vector2(60, 40)))
	return out


## Go round with what is in your hand; true if it came loose. Stops when the light goes.
func _round(s, off: float, speed: float, turns := 1, most := 60.0) -> bool:
	var pts := ring(s, off)
	var secs := 0.0
	s.hand = pts[0]
	Input.action_press("interact")
	for k in turns: for i in pts.size() + 1:
		var to: Vector2 = pts[i % pts.size()]
		while s.hand.distance_to(to) > 4 and s.done == "" and secs < most:
			s.hand = s.hand.move_toward(to, speed / 60.0)
			await t.step(1)
			secs += 1 / 60.0
		if s.done != "": break
	Input.action_release("interact")
	print("   %s: %.1f s, block %d of body %d, light %d, %s" % [s.tool, secs, s.block(), s.body, Thaw._d().light, s.words.left(40)])
	return s.done == "out"


func _places() -> void:
	await _go("call")
	var z: Zone = Run.zone
	t.check(Thaw.calls() and Thaw.home("eskil") != null, "they are at the belfry")
	for q in [ThawData.ROW, ThawData.ROUND, ThawData.LIVES]: for id in q: t.check(not z.bad_step(Thaw.sq(q[id]), 12), "%s can stand at %s" % [id, q[id]])
	for q in [ThawData.BLOCK, ThawData.STANDS]: t.check(not z.bad_step(Thaw.sq(q), 12), "%s is free" % [q])
	for id in ["solveig", "yrsa", "hemming"]: t.check(ZoneMarks.away(id), "%s is still in the ice" % id)
	Save.d.drop.told = "dead"
	t.check(not Thaw.calls(), "nobody calls you if you told them they were dead")


func _steam() -> void:
	for id in ["solveig", "carter", "yrsa"]:
		var s = await _scene(id)
		if s == null: return
		s.conjure("steam")
		var pt := Time.get_ticks_usec()
		s.block()
		print("   block() %.1f ms" % ((Time.get_ticks_usec() - pt) / 1000.0))
		var ok: bool = await _round(s, 82, 190, 5, 90)
		await t.shot("thaw-steam-%s.png" % id)
		t.check(ok and Thaw._d().light == 3, "steam gets %s out unhurt" % id)
		await t.step(200)
		t.check(Thaw.state() == "out" and not t.main.front.visible, "and the block is out here")


func _steel() -> void:
	for id in ["solveig", "yrsa"]:
		var s = await _scene(id)
		s.conjure("steel")
		var ok: bool = await _round(s, 62, 330, 5, 60)
		await t.shot("thaw-steel-%s.png" % id)
		t.check(ok and Thaw._d().light == 3, "steel cuts %s out" % id)
	var s = await _scene("carter")
	s.conjure("fire")
	t.check(await _round(s, 92, 260, 5, 60) and Thaw._d().light == 3, "and fire, from far enough")


func _pails() -> void:
	var args := OS.get_cmdline_user_args()
	for q in [["solveig", "all"], ["yrsa", "all"], ["solveig", "late"], ["yrsa", "late"]]:
		if args.has("one") and not (args.has(q[0]) and args.has(q[1])): continue
		var s = await _scene(q[0], q[1])
		var secs := 0.0
		var most := 130.0
		# down one side and the other, and along what is still shut below and above
		var pts: Array = ring(s, 70)
		while s.done == "" and secs < most:
			var worst := Vector2.INF
			var m := -1.0
			if PulseData.EVERY - Pulse.w.t > ThawData.WET + 1.2 or Pulse.w.t < .1:
				for p in pts:
					var v: float = s.left[int(p.y / 16) * s.CO + int(p.x / 16)] / s.thick - p.y / 2400.0
					if s.left[int(p.y / 16) * s.CO + int(p.x / 16)] > .02 and v > m:
						m = v
						worst = p
				if worst != Vector2.INF:
					s.hand = worst - Vector2(0, 20)
					if s.full >= 1: await t.tap("interact")
			await t.step(4)
			secs += 4 / 60.0
		print("   %s, %s: %.0f s, light %d" % [q[0], q[1], secs, Thaw._d().light])
		await t.shot("thaw-pails-%s-%s.png" % q)
		t.check(s.done == "out", "with buckets you get %s out (%s)" % q)


func _harm() -> void:
	var s = await _scene("solveig")
	t.check(s.conjure("sand") == ThawWords.NOTHING and s.tool == "", "sand opens nothing")
	s.conjure("fire")
	s.hand = s.AT + Vector2(320, 560)
	Input.action_press("interact")
	await t.step(100)
	Input.action_release("interact")
	t.check(Thaw._d().light == 2, "fire on her burns her")
	await t.shot("thaw-burnt.png")
	s.conjure("earth")
	s.hand = Vector2(1500, 300)
	await t.step(70)
	await t.tap("interact")
	t.check(Thaw._d().light == 1, "a blow by the old crack runs in to her (%s)" % s.words.left(30))
	s.conjure("steam")
	s._hurt = 9.0
	s.melt(s.AT + s.FACE * s.BIG, 150, 3)
	await t.step(30)
	t.check(s.words == ThawWords.AWAKE, "with her face out, her eyelids move")
	await t.shot("thaw-face.png")
	Pulse.w.t = PulseData.EVERY - .05
	await t.step(10)
	t.check(s.done == "dead", "and the beat finds her awake in there")
	await t.step(120)
	await t.shot("thaw-gone.png")
	await t.step(160)
	t.check(Thaw.state() == "out" and Thaw.end() == "dead", "they bring her out all the same")
	s = await _scene("solveig")
	s.conjure("steam")
	s.hand = Vector2(300, 500)
	s.melt(s.hand, 120, 3)
	var was: float = s.left[31 * 120 + 18]
	var edge := 0
	for i in s.left.size(): if s.left[i] <= .02: edge += 1
	Pulse.w.t = PulseData.EVERY - .05
	await t.step(6)
	var now := 0
	for i in s.left.size(): if s.left[i] <= .02: now += 1
	t.check(was == 0 and now < edge and now > 0, "the beat freezes the edges over (%d to %d)" % [edge, now])


func _leave() -> void:
	var s = await _scene("carter")
	s.conjure("steam")
	s.hand = Vector2(300, 500)
	s.melt(s.hand, 140, 3)
	await t.tap("ui_cancel")
	await t.step(10)
	t.check(not t.main.front.visible, "you can step back")
	await t.tap("interact")
	await t.step(24)
	s = t.main.front.scene
	t.check(s.left[31 * 120 + 18] == 0, "it stays as you left it")
	await t.tap("ui_cancel")
	await t.step(10)
	Thaw.w.beats = 4
	await t.tap("interact")
	await t.step(24)
	t.check(t.main.front.scene.left[31 * 120 + 11] > 0, "but the beats go on without you")


func _talk() -> void:
	for how in ["all", "some", "late"]:
		await _go("met", how)
		for id in ["ilse", "eskil", "leif", "gro", "anders", "sunniva"]:
			var d := Quests.talk(id, func(): pass, func(): pass)
			t.check(d.text != "" and not d.options.is_empty(), "%s: %s" % [id, d.text.left(50)])
	for end in ["alive", "dead"]: for who in ThawData.WHO:
		await _go("%s:%s" % [end, who])
		var lines := 0
		for id in ["ilse", "eskil", "leif", "gro", "anders", "sunniva", "ragna", Thaw.person()]:
			if ZoneMarks.away(id): continue
			for i in 2: if Quests.talk(id, func(): pass, func(): pass).text != "": lines += 1
		t.check(lines == (16 if end == "alive" else 14), "%s %s: they all have something to say (%d)" % [who, end, lines])
		t.check(Thaw.notes().size() >= 2 and Thaw.now() != "", "%s" % Thaw.now())


func _look() -> void:
	await _go("call")
	await t.shot("thaw-call.png")
	await _go("go:solveig")
	Run.P.position = Thaw.sq([95, 60])
	await t.step(300)
	await t.shot("thaw-row.png")
	await _go("out:solveig")
	await t.step(200)
	await t.shot("thaw-block.png")
	await t.step(420)
	t.check(Thaw.state() == "woken" and not ZoneMarks.away("solveig"), "she wakes")
	await t.shot("thaw-woken.png")
	await _go("out:yrsa")
	Thaw._d().end = "dead"
	await t.step(620)
	await t.shot("thaw-dead.png")
	await _go("dead:carter")
	Run.P.position = Drop.sq([103.0, 71.6])
	await t.step(60)
	await t.shot("thaw-grave.png")


func _frames() -> void:
	await _go("alive:carter")
	Run.P.position = Drop.sq([88.4, 53.4])
	await t.step(20)
	await t.tap("interact")
	await t.step(30)
	t.main.front.scene.cam = 1900.0
	t.main.front.scene._wipe(Vector2(2700, 600), 460, 2, 2)
	await t.step(20)
	await t.shot("thaw-hollow.png")
	await _go("met")
	Run.P.position = Drop.sq([88.0, 58.2])
	await t.step(20)
	await t.tap("interact")
	await t.step(30)
	var s = t.main.front.scene
	s._wipe(s.on_him("solveig", s.PAPER / 2), 420, 2, 2)
	s.hand = s.on_him("solveig", s.PAPER / 2) - Vector2(s.cam, 0)
	await t.step(20)
	await t.shot("thaw-begin.png")
	t.check(s.hints().any(func(h): return h[1] == ThawWords.H_BEGIN), "you can begin with her")
	await t.step(3)
	await t.tap("belt")
	await t.step(30)
	t.check(t.main.front.visible and t.main.front.scene.what == "thaw" and Thaw.state() == "met", "and until you open the ice you can still think again")
	await t.shot("thaw-open.png")

extends RefCounted
## The creatures that only come out at night (v0.180).
## node tools/godot/test.mjs night [weasel | stopped | nightjar | places | look] [es]

const PARTS := ["weasel", "stopped", "nightjar", "places", "look"]
const MEADOW := Vector2(1500, 9250)
var t
var _n := 0


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _at(p: Vector2, hour := 1500.0) -> void:
	await t.from_save("mid", "crag", p, {"night_hint": true})
	Save.d.sky = hour - fposmod(float(Save.d.played), DaytimeData.DAY)
	t.main.world.enter_zone("crag", p)
	await t.step(20)
	Run.fade = 0.0
	Run.banner.t = 0.0


func _alone(near: Vector2, r := 1400.0) -> void:
	for e: Enemy in Run.E.duplicate(): if e.position.distance_to(near) < r:
		Run.E.erase(e)
		e.queue_free()


func _move(way: Vector2, dash := false) -> void:
	t.main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + (way if way != Vector2.ZERO else Vector2.RIGHT) * 100, "run": false, "dash": dash}
	await t.step(1)
	t.main.world.test_input = {}
	if OS.get_environment("FILM") != "" and Engine.get_process_frames() % 2 == 0:
		_n += 1
		await t.shot("vivo/%s/f%04d.png" % [OS.get_environment("FILM"), _n])


func _weasel() -> void:
	await _at(MEADOW)
	_alone(MEADOW)
	var P: Player = t.player()
	var e: Enemy = t.main.world.add_creature(Enemy.make("windweasel", P.position + Vector2(250, 60), 1))
	e.aggro = true
	var cuts := 0
	var was := ""
	var began := 0.0
	var near := 999.0
	var lost := 0.0
	var turned := 0.0
	var a := (e.position - P.position).angle()
	P.hp = P.max
	var form: float = Save.d.xp.get("orbit", 0.0)
	var wind: float = Save.d.xp.get("wind", 0.0)
	for i in 1200:
		var hp := P.hp
		await _move(Vector2.ZERO)
		lost = maxf(lost, hp - P.hp)
		P.hp = P.max
		var b := (e.position - P.position).angle()
		if e.act.do == "": turned += absf(wrapf(b - a, -PI, PI))
		a = b
		if e.act.do == "cut" and was != "cut":
			cuts += 1
			began = Run.time
			if cuts == 1:
				print("      first cut after %.1f s, %.1f turns, from %.0f" % [i / 60.0, turned / TAU, e.position.distance_to(P.position)])
				await t.shot("night-weasel-warn.png")
		if e.act.do == "cut" and Run.FX.any(func(f): return f.type == "slash") and was == "cut" and e.act.t < NightFoeData.WARN + .06 and cuts == 1: await t.shot("night-weasel-cut.png")
		was = e.act.do
	t.check(cuts >= 3 and cuts <= 6, "in 20 s she cuts %d times" % cuts)
	t.check(turned > TAU * .7, "after running round you (%.1f turns)" % (turned / TAU))
	t.check(lost > 8 and lost < 20, "it hurts %.1f" % lost)
	t.check(Save.d.xp.get("wind", 0.0) > wind and Save.d.xp.get("orbit", 0.0) > form and Save.d.xp.get("orbit", 0.0) - form < (Save.d.xp.get("wind", 0.0) - wind) * .8, "it teaches wind, and less orbit (%.1f, %.1f)" % [Save.d.xp.get("wind", 0.0) - wind, Save.d.xp.get("orbit", 0.0) - form])


## Walk out of it, stun her in the middle, and three together.
func _stopped() -> void:
	await _at(MEADOW)
	_alone(MEADOW)
	var P: Player = t.player()
	var e: Enemy = t.main.world.add_creature(Enemy.make("windweasel", P.position + Vector2(170, 0), 1))
	e.aggro = true
	var hurt := false
	for i in 900:
		if e.act.do == "cut": break
		await _move(Vector2.ZERO)
	P.hp = P.max
	var way: Vector2 = Vector2.from_angle(e.cast_ang + PI / 2)
	for i in 70:
		await _move(way)
		if P.hp < P.max - .5: hurt = true
	t.check(not hurt, "walking to one side gets you out of it")
	for i in 900:
		if e.act.do == "cut" and e.act.t > .4 and e.act.t < .6: break
		await _move(Vector2.ZERO)
	Combat.stun_e(e, 1.0)
	P.hp = P.max
	for i in 50: await _move(Vector2.ZERO)
	print("      %.1f of %.1f, %s, %s, stun %.2f" % [P.hp, P.max, Run.TE.size(), e.act, e.stun])
	t.check(P.hp >= P.max - .5 and Run.TE.is_empty() and e.act.do != "cut", "a stun stops it")
	for k in 2: t.main.world.add_creature(Enemy.make("windweasel", P.position + Vector2(-160, k * 70), 1)).aggro = true
	var least := 9.0
	var last := -9.0
	var doing := {}
	for i in 1000:
		await _move(Vector2.ZERO)
		P.hp = P.max
		for q in Run.E: if q.def.id == "windweasel":
			if q.act.do == "cut" and doing.get(q, "") != "cut":
				least = minf(least, Run.time - last)
				last = Run.time
			doing[q] = q.act.do
	t.check(least > 1.0, "three of them take turns (%.2f s at least between cuts)" % least)
	await t.shot("night-weasels.png")
	for q in Run.E.duplicate(): if q.def.id == "windweasel": Combat.deal(q, 999, Color.WHITE, true)
	await t.step(5)
	t.check(Run.TE.is_empty(), "dead, nothing of theirs lands")


func _nightjar() -> void:
	await _at(MEADOW)
	_alone(MEADOW)
	Save.d.beasts.erase("nightjar")
	var P: Player = t.player()
	var e: Enemy = t.main.world.add_creature(Enemy.make("nightjar", P.position + Vector2(380, 0), 1))
	await t.step(10)
	t.check(not NightFoes.glints(e) and not Save.d.beasts.has("nightjar"), "from afar it is one more stone")
	for i in 300:
		if P.position.distance_to(e.position) < 200: break
		await _move(Vector2.RIGHT)
	for i in 40: await _move(Vector2.ZERO)
	t.check(NightFoes.glints(e) and e.act.do == "", "from nearer its eyes shine")
	await t.shot("night-jar-eyes.png")
	P.hp = P.max
	var at := e.position
	for i in 200:
		if e.act.do != "": break
		await _move(Vector2.RIGHT)
	t.check(e.act.do == "wake", "trodden on, it wakes")
	await t.shot("night-jar-wake.png")
	var from := P.position
	for i in 60:
		await _move(Vector2.ZERO)
		if i == 42: await t.shot("night-jar-burst.png")
	var gone := P.position.distance_to(from)
	t.check(P.hp < P.max - 3 and P.hp > P.max - 12, "it hurts %.1f" % (P.max - P.hp))
	t.check(gone > 70 and gone < 120, "and throws you %.1f squares" % (gone / 48))
	for i in 30: await _move(Vector2.ZERO)
	await t.shot("night-jar-fly.png")
	for i in 160: await _move(Vector2.ZERO)
	t.check(e.act.do == "" and e.position.distance_to(at) > 150, "it lies down %.1f squares off" % (e.position.distance_to(at) / 48))
	# running through it at a dash is out before it opens
	e.position = P.position + Vector2(0, -90)
	P.hp = P.max
	for i in 30:
		if e.act.do != "": break
		await _move(Vector2.UP)
	for i in 50: await _move(Vector2.DOWN)
	t.check(P.hp >= P.max - .5, "step back when it stirs, and it doesn't reach you (%.1f)" % (P.max - P.hp))


## Where they come out, and how many: over several nights.
func _places() -> void:
	var packs := {}
	for n in 6:
		await _at(Vector2(6576, 9389), 1500.0 + n * DaytimeData.DAY)
		var out := Run.E.filter(func(e): return e.has_meta("nightly"))
		var jars := out.filter(func(e): return e.def.id == "nightjar")
		var w := out.filter(func(e): return e.def.id == "windweasel")
		print("      night %d: %d nightjars, %d weasels in %s" % [n, jars.size(), w.size(), Nightlife.w.spots.filter(func(s): return s[2][0] == "windweasel").map(func(s): return s[3])])
		for s in Nightlife.w.spots: packs[s[3]] = true
		t.check(jars.size() >= 5 and w.size() >= 4, "they are out")
		t.check(jars.all(func(e): return NightFoes.safe(Run.zone, e.position)), "and no nightjar by an edge")
	t.check(packs.has(1) and packs.has(2) and packs.has(3), "alone, in twos and in threes")
	var ok: Array = NightFoeData.LONE.crag[1].filter(func(q): return NightFoes.safe(Run.zone, Vector2(q[0], q[1]) * 48))
	print("      places for a nightjar: %d of %d; not: %s" % [ok.size(), NightFoeData.LONE.crag[1].size(), NightFoeData.LONE.crag[1].filter(func(q): return not q in ok)])
	t.check(ok.size() >= 10, "there are places to choose from")


## From close, by day, to look at them.
func _look() -> void:
	await _at(MEADOW, 700.0)
	_alone(MEADOW)
	var P: Player = t.player()
	var e: Enemy = t.main.world.add_creature(Enemy.make("windweasel", P.position + Vector2(90, -40), 1).make_dummy())
	t.main.world.add_creature(Enemy.make("nightjar", P.position + Vector2(-110, 30), 1))
	t.main.world.add_creature(Enemy.make("hawk", P.position + Vector2(0, -110), 1).make_dummy())
	e.rotation_face = -1
	await t.step(20)
	await t.shot("night-look.png")

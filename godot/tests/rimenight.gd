extends RefCounted
## The frost worm and the icicle spider (v0.212).
## node tools/godot/test.mjs rimenight [worm | away | fire | forms | forms2 | spider | threads | places] [es]. FILM=<folder> keeps the frames.

const PARTS := ["worm", "away", "fire", "forms", "forms2", "spider", "threads", "places"]
const SNOW := Vector2(108.5, 55.6) * 48      # the village's square, flat
const WOOD := Vector2(108, 20.5) * 48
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


func _at(p: Vector2, hour := 1500.0, keep := false) -> void:
	await t.from_save("mid", "rime", p, {"night_hint": true})
	Save.d.sky = hour - fposmod(float(Save.d.played), DaytimeData.DAY)
	t.main.world.enter_zone("rime", p)
	await t.step(20)
	Run.fade = 0.0
	Run.banner.t = 0.0
	if keep: return
	for e: Enemy in Run.E.duplicate():
		if e.trouble != "": continue
		Run.E.erase(e)
		e.queue_free()


func _move(way: Vector2, dash := false) -> void:
	t.main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + (way if way != Vector2.ZERO else Vector2.RIGHT) * 100, "run": false, "dash": dash}
	await t.step(1)
	t.main.world.test_input = {}
	if OS.get_environment("FILM") != "" and Engine.get_process_frames() % 2 == 0:
		_n += 1
		await t.shot("vivo/%s/f%04d.png" % [OS.get_environment("FILM"), _n])


func _born(id: String, off: Vector2) -> Enemy: return t.main.world.add_creature(Enemy.make(id, Run.P.position + off, 1))


func _worm() -> void:
	await _at(SNOW)
	var P: Player = t.player()
	var all := []
	for i in 4: all.append(_born("frostworm", Vector2(220 + i * 20, 60)))
	var ups := []
	var was := {}
	var hurts := 0
	var lost := 0.0
	var form: float = Save.d.xp.get("lance", 0.0)
	var frost: float = Save.d.xp.get("frost", 0.0)
	var shots := {}
	for i in 1500:
		var hp := P.hp
		await _move(Vector2.ZERO)
		if hp - P.hp > .5:
			hurts += 1
			lost = maxf(lost, hp - P.hp)
		P.hp = P.max
		P.frozen = 0
		for e in all:
			var do: String = e.act.do
			if do == "rise" and was.get(e, "") == "": ups.append([Run.time, e.position.distance_to(P.position)])
			if do != was.get(e, "") and do != "" and not shots.has(do):
				shots[do] = true
				await t.step(4)
				await t.shot("worm-%s.png" % do)
			was[e] = do
	var gap := 99.0
	for i in range(1, ups.size()): gap = minf(gap, ups[i][0] - ups[i - 1][0])
	print("      %d times up in 25 s, %.2f s apart, at %s; %d bites, %.1f" % [ups.size(), gap, ups.slice(0, 6).map(func(q): return roundi(q[1])), hurts, lost])
	t.check(ups.size() >= 10 and gap >= RimeFoeData.APART - .05, "they take turns")
	t.check(ups.all(func(q): return q[1] > 50 and q[1] < 95), "never under your feet, always near")
	t.check(hurts >= 8 and lost > 8 and lost < 20, "and bite if you stand there")
	t.check(Save.d.xp.get("frost", 0.0) > frost and Save.d.xp.get("lance", 0.0) > form and Save.d.xp.get("lance", 0.0) - form < (Save.d.xp.get("frost", 0.0) - frost) * .8, "it teaches frost, and less lance")


## Walking on, and hitting it while it is out.
func _away() -> void:
	await _at(SNOW)
	var P: Player = t.player()
	var e := _born("frostworm", Vector2(200, 0))
	var hurt := 0
	var ups := 0
	var was := ""
	for i in 1500:
		var hp := P.hp
		var way := Vector2.ZERO
		if e.act.do in ["warn", "bite"]: way = Vector2.from_angle(e.cast_ang + PI / 2)
		elif P.position.distance_to(SNOW) > 90: way = P.position.direction_to(SNOW)
		await _move(way)
		if P.hp < hp - .5: hurt += 1
		P.hp = P.max
		if e.act.do == "rise" and was != "rise": ups += 1
		was = e.act.do
	t.check(ups >= 3 and hurt == 0, "a step to the side and it bites the air (%d up, %d bites)" % [ups, hurt])
	for i in 900:
		if e.act.do == "": break
		await _move(Vector2.ZERO)
	t.check(e.sunk, "down there")
	t.check(not Hits.touch(e, e.x, e.y, 30), "nothing reaches it under the ice")
	for i in 900:
		if e.act.do == "warn": break
		await _move(Vector2.ZERO)
	t.check(Hits.touch(e, e.x, e.y, 10) or not e.hits.is_empty(), "out, it can be hit (%d)" % e.hits.size())
	Combat.stun_e(e, 1.0)
	P.hp = P.max
	for i in 50: await _move(Vector2.ZERO)
	t.check(Run.TE.is_empty() and P.hp >= P.max - .5 and e.act.do == "out", "a stun cuts the bite, and it stays out (%s)" % e.act.do)
	var p := e.position
	Combat.shove(e, 900, 0)
	await t.step(10)
	t.check(e.position == p, "no blow takes it out of its hole")
	Combat.deal(e, 999, Color.WHITE, true)
	await t.step(30)
	await t.shot("worm-melt.png")
	t.check(Run.FX.any(func(f): return f.type == "thaw"), "it melts")
	await t.step(90)
	await t.shot("worm-melted.png")


func _fire() -> void:
	await _at(SNOW)
	var P: Player = t.player()
	var e := _born("frostworm", Vector2(150, 0))
	e.aggro = true
	Hearth.camp = {"p": P.position + Vector2(40, 0), "age": 5.0, "rest": 0.0, "els": ["fire"], "own": false, "seat": P.position, "from": P.position, "wall": [], "up": 0.0, "wt": 0.0, "warned": false, "foe": null, "water": {}, "on_ash": false}
	var up := false
	for i in 540:
		if Hearth.camp.is_empty(): break
		await t.step(1)
		if not e.sunk: up = true
	t.check(not up, "it doesn't come up by a fire")
	t.check(not e.aggro, "and in the end it leaves you be")


## Every form, every element, on a worm that is out: nothing takes it away and nothing breaks.
func _forms() -> void: await _all(["orb", "lance", "nova", "trap"])
func _forms2() -> void: await _all(["channel", "chain", "orbit", "wave"])
func _all(some: Array) -> void:
	await _at(SNOW)
	var P: Player = t.player()
	for f in MagicData.FORM_BASE:
		Save.d.xp[f] = Rules.xp_for_level(f, 6)
		if not Save.d.seen.has(f): Save.d.seen.append(f)
	for el in MagicData.ELS:
		Save.d.xp[el] = Rules.xp_for_level(el, 6)
		if not Save.d.seen.has(el): Save.d.seen.append(el)
	Rules.invalidate()
	for form in some:
		for el in MagicData.ELS:
			for e: Enemy in Run.E.duplicate():
				if e.trouble != "": continue
				Run.E.erase(e)
				e.queue_free()
			var e := _born("frostworm", Vector2(70, 0))
			e.hp = 1e6
			e.max = 1e6
			e.sunk = false
			e.aggro = true
			e.act.merge({"do": "out", "t": -1.0}, true)
			var at := e.position
			Save.d.slots[0] = {"el": el, "form": form, "inf": null, "carry": []}
			Run.cds[0] = 0.0
			Run.LINKS.clear()
			Waves.wipe(Run.WAVES)
			Run.WAVES.clear()
			Run.ORBITS.clear()
			await t.step(4)
			P.mana = P.max_mana
			P.position = SNOW
			for i in 110:
				P.hp = P.max
				t.main.world.test_input = {"move": Vector2.ZERO, "slots": [i < 40 if form in ["channel", "orbit"] else i < 3, false, false, false], "aim": e.position, "run": false, "dash": false}
				await t.step(1)
				if e.act.do != "out": e.act.merge({"do": "out", "t": -1.0}, true)
				e.sunk = false
			t.main.world.test_input = {}
			t.check(e.hp < 1e6 and e.position == at, "%s of %s: hit (%.0f) and still in its hole (%.0f)" % [form, el, 1e6 - e.hp, e.position.distance_to(at)])


func _spider() -> void:
	await _at(WOOD)
	var P: Player = t.player()
	Save.d.beasts.erase("icespider")
	var e := _born("icespider", Vector2(0, -260))
	await t.step(20)
	t.check(e.act.do == "hang" and RimeFoes.threads.size() >= 2, "it hangs there, with %d threads round it" % RimeFoes.threads.size())
	await t.shot("spider-hang.png")
	for i in 200:
		if e.act.do != "hang": break
		await _move(Vector2.UP)
	t.check(e.act.do == "fall", "near it, it lets itself fall")
	var laid := 0
	var bites := 0
	var was := ""
	var caught := 0
	var held := false
	var lost := 0.0
	var trap: float = Save.d.xp.get("trap", 0.0)
	var shots := {}
	for i in 1800:
		var hp := P.hp
		await _move(Vector2.DOWN.rotated(sin(i / 90.0) * 2.6) if i % 200 < 150 else Vector2.ZERO)
		lost = maxf(lost, hp - P.hp)
		P.hp = P.max
		if RimeFoes.caught() and not held:
			caught += 1
			if caught == 1: await t.shot("spider-caught.png")
		held = RimeFoes.caught()
		if e.act.do == "weave" and was != "weave": laid += 1
		if e.act.do == "bite" and was != "bite": bites += 1
		if e.act.do != was and e.act.do != "" and not shots.has(e.act.do):
			shots[e.act.do] = true
			await t.step(6)
			await t.shot("spider-%s.png" % e.act.do)
		was = e.act.do
		if P.position.distance_to(WOOD) > 330: P.position = WOOD
	print("      in 30 s: %d threads, caught %d times, %d bites, %.1f" % [laid, caught, bites, lost])
	t.check(laid >= 4 and laid <= 9, "it lays them every so often")
	t.check(caught >= 1 and bites >= 1 and lost < 26, "and comes for whoever is caught")
	t.check(Save.d.xp.get("trap", 0.0) > trap, "the thread teaches the trap")
	t.check(Bestiary.points("icespider", "frost", "trap") > 0, "and is written down")


func _threads() -> void:
	await _at(SNOW)
	var P: Player = t.player()
	var e := _born("icespider", Vector2(0, -500))
	e.make_dummy()
	await t.step(5)
	RimeFoes.clear(t.main.world)
	var lay := func(off: Vector2) -> Dictionary:
		RimeFoes._lay(e, P.position + off, 0.0, 30.0)
		return RimeFoes.threads[-1]
	var h: Dictionary = lay.call(Vector2(0, 60))
	await t.step(50)
	await t.shot("thread.png")
	for i in 60:
		if RimeFoes.caught(): break
		await _move(Vector2.DOWN)
	var p := P.position
	for i in 40: await _move(Vector2.DOWN)
	t.check(h.end == "broken" and P.position.distance_to(p) < 2, "it holds you")
	for i in 40: await _move(Vector2.DOWN)
	t.check(P.position.distance_to(p) > 20, "for a second")
	h = lay.call(Vector2(0, 50))
	await t.step(50)
	P.dash_cd = 0
	await _move(Vector2.DOWN, true)
	for i in 20: await _move(Vector2.DOWN)
	t.check(h.end == "broken" and not RimeFoes.caught(), "a dash goes through it")
	h = lay.call(Vector2(0, 50))
	await t.step(50)
	for i in 60:
		if RimeFoes.caught(): break
		await _move(Vector2.DOWN)
	P.dash_cd = 0
	p = P.position
	await _move(Vector2.LEFT, true)
	for i in 15: await _move(Vector2.LEFT)
	t.check(P.position.distance_to(p) > 40, "caught, a dash gets you out (%.0f)" % P.position.distance_to(p))
	h = lay.call(Vector2(0, 90))
	await t.step(50)
	Sight.noise(h.p + Vector2(20, 10), "fire")
	t.check(h.end == "melted", "fire melts it")
	h = lay.call(Vector2(0, 90))
	await t.step(50)
	Combat.hit_enemy(h.e, 5.0, "steel", {"form": "lance"})
	t.check(h.end == "broken", "and a lance breaks it")
	await t.step(100)
	t.check(RimeFoes.threads.is_empty(), "they go")
	lay.call(Vector2(0, 90))
	Combat.deal(e, 9999, Color.WHITE, true)
	await t.step(8)
	t.check(RimeFoes.threads.all(func(q): return q.end != ""), "and with it, all of its")


func _places() -> void:
	for n in 4:
		await _at(SNOW, 1500.0 + n * DaytimeData.DAY, true)
		var out := Run.E.filter(func(e): return e.has_meta("nightly"))
		var worms := out.filter(func(e): return e.def.id == "frostworm")
		var sp := out.filter(func(e): return e.def.id == "icespider")
		print("      night %d: %d worms, %s, %d others; %s" % [n, worms.size(), sp.map(func(e): return (e.position / 48).round()), out.size() - worms.size() - sp.size(), Nightlife.w.spots.map(func(s): return [(s[0] / 48).round(), s[2][0]])])
		t.check(worms.size() >= 8 and sp.size() == 1, "they are out")
		t.check(worms.all(func(e): return e.position.x < RimeFoeData.SNOW_ENDS * 48), "worms only in the snow")
		for e in sp: for q in RimeSecretData.TREES: t.check(e.position.distance_to(Vector2(q[0], q[1]) * 48) > 200, "the spider is not by the trees that ring")
	var ok: Array = NightFoeData.LONE.rime[1].filter(func(q): return not Run.zone.bad_step(Vector2(q[0], q[1]) * 48, 14))
	t.check(ok.size() >= 4, "places for the spider: %s" % [ok])

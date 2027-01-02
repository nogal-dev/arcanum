extends "res://tests/stone.gd"
## The Ember Forge's five creatures in their own art (v0.164): node tools/godot/test.mjs ember <part>

const FIVE := ["imp", "cinderling", "flarecaller", "emberlancer", "forgegolem"]


func run(runner) -> void:
	t = runner
	var parts := ["row", "spit", "pot", "cool", "mantis", "throw", "spin", "wall", "stun", "forge", "size", "room", "stray", "film", "drops"]
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a.get_slice("-", 0) in parts)
	for part in parts:
		for a in only: if a.get_slice("-", 0) == part:
			print("   -- %s" % a)
			if a.contains("-"): await call("_" + part, a.get_slice("-", 1))
			else: await call("_" + part)


func _alone(id: String, off: Vector2, cd := .1) -> Enemy:
	await _start()
	var e := _foe(id, off)
	e.aggro = true
	e.sp = 0
	e.cd = cd
	t.player().hp = Rules.max_hp()
	return e


func _row() -> void:
	await _start()
	var row := []
	for i in 5: row.append(_foe(FIVE[i], Vector2(-240 + i * 120, -90)))
	for i in 5: row.append(_foe(FIVE[i], Vector2(-240 + i * 120, 100), "elite"))
	for e in row:
		e.sp = 0
		e.cd = 99.0
	row[7].stun = 9.0
	row[8].frozen = 9.0
	await t.step(20)
	await t.shot("ember-row.png")
	Hits.show = true
	await t.step(3)
	await t.shot("ember-hits.png")
	Hits.show = false
	for e in row:
		t.check(not e.hits.is_empty() and e.hits_out < 95, "%s %s is hit in what is seen of it (%.0f for %.0f)" % [e.def.id, e.tier, e.hits_out, e.r])
	t.check(row[4].act.C.all(func(c): return c.distance_to(row[4].position) > 40 and c.distance_to(row[4].position) < 112), "the golem's crucibles hang by it")


## The salamander and the slag swell first, and the ball leaves their mouth.
func _spit() -> void:
	for id in ["imp", "cinderling"]:
		var e := await _alone(id, Vector2(170, 0), .8)
		var a: int = ForgeFoes.book(id).clips.spit.at
		var began := -1
		var shot := -1
		var hp: float = t.player().hp
		for i in 150:
			await t.step(1)
			var n := ForgeFoes.now(e)
			if began < 0 and n >= a: began = i
			if shot < 0 and not Run.PR.is_empty():
				shot = i
				e.cd = 99.0
				t.check(n - a == ForgeFoes.book(id).clips.spit.strike, "%s: it leaves just as its mouth opens (%d)" % [id, n - a])
				t.check(Vector2(Run.PR[0].x, Run.PR[0].y).distance_to(e.position) > ForgeFoeData.MOUTH[id] - 1, "from its mouth")
				await t.shot("ember-%s.png" % id)
		t.check(absf((shot - began) / 60.0 - ForgeFoeData.LEAD[id]) < .08, "%s warns %.2f s" % [id, (shot - began) / 60.0])
		t.check(t.player().hp < hp, "and it hits whoever stands still")
		e.position = t.player().position + Vector2(420, 0)
		e.cd = .1
		await t.step(50)
		t.check(Run.PR.is_empty(), "%s: too far, it waits" % id)
		if id == "cinderling":
			e.sp = 80
			e.hx = e.x - 500
			e.position = t.player().position + Vector2(-60, 60)
			e.aggro = false
			for i in 200:
				e.aggro = false
				e.velocity = Vector2(60, 0)
				ForgeFoes.step(e, 1 / 60.0)
			t.check(Run.FX.any(func(f): return f.type == "drip"), "it leaves drops behind")


func _pot() -> void:
	var e := await _alone("flarecaller", Vector2(80, 0))
	var hp: float = t.player().hp
	var began := -1.0
	var hit := -1.0
	var ts := [.4, .9, 1.3, 1.44, 1.5, 1.58, 1.75, 2.1]
	while (began < 0 and Engine.get_process_frames() < 4000) or Run.time - began < 2.6:
		await t.step(1)
		if began < 0 and ForgeFoes.still(e): began = Run.time
		if hit < 0 and t.player().hp < hp: hit = Run.time - began
		if began > 0 and not ts.is_empty() and Run.time - began >= ts[0]: await t.shot("ember-pot-%03d.png" % roundi(ts.pop_front() * 100))
	t.check(absf(hit - 1.46) < .06, "it blows at 1.46 s (%.2f)" % hit)
	t.check(e.act.do == "", "and is itself again")
	# killed while it heats, nothing blows
	e.cd = .05
	await t.step(40)
	t.check(Run.TE.size() == 1, "it heats up again")
	hp = t.player().hp
	t.player().st.fire = 0.0
	Combat.deal(e, 99999.0, Color.WHITE, true)
	await t.step(90)
	t.check(Run.TE.is_empty() and t.player().hp >= hp, "dead, it doesn't blow")


## Water or frost while it heats: it cools without blowing.
func _cool() -> void:
	for el in ["water", "frost", "fire"]:
		var e := await _alone("flarecaller", Vector2(80, 0))
		for i in 30: if not ForgeFoes.still(e): await t.step(1)
		while Natures.charge(e).get("left", 0.0) > .3: await t.step(1)
		var hp: float = t.player().hp
		Natures.react(e, el, 5, {})
		await t.step(12)
		if el == "water": await t.shot("ember-cool.png")
		t.check((e.act.do == "cool") == (el != "fire"), "%s: %s" % [el, e.act.do])
		await t.step(60)
		t.check((t.player().hp < hp) == (el == "fire"), "%s: %s" % [el, "it blows" if el == "fire" else "nothing blows"])
		e.hp = 0


func _mantis() -> void:
	var e := await _alone("emberlancer", Vector2(210, -30))
	var hp: float = t.player().hp
	var began := Run.time
	var hits := 0
	var seen := []
	while Run.time - began < 4.6:
		await t.step(1)
		if t.player().hp < hp:
			hits += 1
			t.check(hits == 1, "both spikes are one blow")
			t.check(absf(hp - t.player().hp - e.dmg * 1.4) < e.dmg * .6, "of the lance's damage (%.0f)" % (hp - t.player().hp))
			t.check(Run.FX.any(func(f): return f.type == "arrow" and f.life - f.t > f.from), "with the spikes in the air")
			await t.shot("ember-spikes.png")
			hp = t.player().hp
			t.player().st.fire = 0.0
			t.player().hp = hp
		else: hp = minf(hp, t.player().hp)
		var d: String = e.act.get("do", "")
		if d != "" and not seen.has(d):
			seen.append(d)
			await t.step(4)
			await t.shot("ember-mantis-%s.png" % d)
		if d == "grow": t.check(Run.TE.is_empty(), "nothing while they grow") if seen.size() == 3 and Run.time - began < 1.9 else null
	t.check(seen == ["aim", "threw", "grow"], "%s" % [seen])


func _throw() -> void:
	var e := await _alone("forgegolem", Vector2(230, 0))
	e.act.throws = 0
	var began := -1.0
	var shot := -1.0
	var ts := [.5, 1.0, 1.4, 1.7, 1.9, 2.3, 3.2]
	while (began < 0 and Engine.get_process_frames() < 4000) or Run.time - began < 4.4:
		await t.step(1)
		if began < 0 and ForgeFoes.still(e):
			began = Run.time
			e.cd = 99.0
		if shot < 0 and not Run.PR.is_empty():
			shot = Run.time - began
			t.check(e.act.do == "throw" and absf(Run.PR[0].r - 14.7) < .1 and Run.PR[0].who == "forgegolem", "a ball out of its crucible")
			t.check((Run.PR[0].x - e.x) < -25, "in front of it (%.0f)" % (Run.PR[0].x - e.x))
		if began > 0 and not ts.is_empty() and Run.time - began >= ts[0]: await t.shot("ember-throw-%03d.png" % roundi(ts.pop_front() * 100))
	t.check(shot > 1.6 and shot <= 2.0, "it leaves at %.2f s" % shot)
	t.check(e.act.do == "", "and it is over by 4.4")


func _spin() -> void:
	var e := await _alone("forgegolem", Vector2(88, 0))
	var P: Player = t.player()
	var began := -1.0
	var falls := []
	var hp: float = P.hp
	var home := P.position
	var pushed := 0.0
	var top := 0.0
	var ts := [.4, 1.2, 1.7, 2.1, 2.4, 2.55, 2.7, 3.1, 3.8]
	while (began < 0 and Engine.get_process_frames() < 4000) or Run.time - began < 5.2:
		await t.step(1)
		if began < 0 and ForgeFoes.still(e):
			began = Run.time
			e.cd = 99.0
		if began > 0:
			t.check(e.act.do in ["spin", ""], "close up it spins") if Run.time - began < .03 else null
			top = maxf(top, e.act.V[0].length() / 48)
			P.st.fire = 0.0
			if P.hp < hp - 1:
				falls.append([snappedf(Run.time - began, .01), hp - P.hp])
				pushed = maxf(pushed, Vector2(P.kx, P.ky).length())
			hp = P.hp
			if falls.size() == 1 and Run.time - began > falls[0][0] + .2: P.position = home
			if not ts.is_empty() and Run.time - began >= ts[0]: await t.shot("ember-spin-%03d.png" % roundi(ts.pop_front() * 100))
	print("   ", falls, " top ", top, " end ", e.act.do)
	t.check(falls.size() == 2, "one blow of a crucible and the burst")
	t.check(falls.size() == 2 and absf(falls[1][0] - 2.5) < .06 and falls[0][1] < falls[1][1] * .6, "the burst at 2.5 s, twice as hard")
	t.check(pushed > 150, "and a crucible shoves you (%.0f)" % pushed)
	t.check(e.act.C.all(func(c): return c.distance_to(e.position) < 112), "they come to rest by it")


## Against something tall the crucibles don't go through.
func _wall() -> void:
	await _start()
	var z: Zone = t.main.world.zone
	var at := Vector2.ZERO
	for i in 4000:
		var p: Vector2 = t.player().position + Vector2.from_angle(i * .61) * (200 + i * .9)
		if at == Vector2.ZERO and not z.bad_step(p, 42, 0, false) and z.blocks_magic(p + Vector2(84, 0), 12) and z.blocks_magic(p + Vector2(84, -30), 12) and z.blocks_magic(p + Vector2(84, 30), 12): at = p
	t.check(at != Vector2.ZERO, "a wall (%s)" % [at / 48])
	t.player().position = at + Vector2(-110, 0)
	await t.step(20)
	for o in Run.E: o.hp = 0
	var e := _foe("forgegolem", Vector2(110, 0))
	e.sp = 0
	e.aggro = true
	t.player().hp = 9999
	e.cd = .05
	var inside := 0
	var n := 0
	for i in 230:
		await t.step(1)
		if e.act.get("do", "") == "spin":
			n += 1
			for c in e.act.C: if z.blocks_magic(c, 2): inside += 1
		if i in [110, 150]: await t.shot("ember-wall-%d.png" % i)
	t.check(n > 100 and inside < n / 8, "they knock on the wall and don't go through (%d of %d)" % [inside, n * 2])


## Stunned in the middle of the spin: no burst.
func _stun() -> void:
	var e := await _alone("forgegolem", Vector2(70, 0))
	for i in 40: if not ForgeFoes.still(e): await t.step(1)
	await t.step(120)
	t.check(Run.TE.size() == 1, "its burst is on its way")
	Combat.stun_e(e, 3.0)
	e.stun = 3.0
	e.cd = 99.0
	await t.step(3)
	t.check(Run.TE.is_empty() and e.act.do == "", "a stun ends it")
	await t.shot("ember-stun.png")
	await t.step(60)
	print("    V ", e.act.V, " C ", e.act.C.map(func(c): return (c - e.position) / 48), " H ", e.act.H.map(func(c): return (c - e.position) / 48))
	t.check(e.act.V.all(func(v): return v.length() < 40), "and the crucibles fall still")


## In their own house, all of them at once, and what it costs.
func _forge() -> void:
	await t.from_save("mid", "forge2")
	await t.step(40)
	t.check(Run.E.any(func(e): return ForgeFoes.is_it(e)), "they live there")
	var from := Time.get_ticks_usec()
	var P: Player = t.player()
	for i in 10:
		var e := Enemy.make(FIVE[i % 5], P.position + Vector2.from_angle(i * TAU / 10) * 130, 5)
		t.main.world.add_creature(e)
		e.aggro = true
	P.hp = 9999
	for i in 240:
		P.hp = 9999
		await t.step(1)
		if i in [60, 130, 200]: await t.shot("ember-forge-%d.png" % i)
	print("   ms a frame: %.1f" % ((Time.get_ticks_usec() - from) / 240000.0))
	t.check(P.hp > 0, "nothing breaks")


## Beside you, each at its size.
func _size() -> void:
	await _start()
	Run.quiet = true
	t.main.hud.hide()
	var row := [_foe("imp", Vector2(-150, 0)), _foe("cinderling", Vector2(-85, 0)), _foe("flarecaller", Vector2(70, 0)), _foe("emberlancer", Vector2(140, 0)), _foe("forgegolem", Vector2(245, 0)), _foe("emberlancer", Vector2(90, 110), "elite"), _foe("forgegolem", Vector2(245, 130), "elite")]
	for e in row:
		e.sp = 0
		e.cd = 99.0
		e.rotation_face = PI / 2
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * 1.95
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	cam.global_position = t.player().position + Vector2(75, 60)
	await t.step(30)
	await t.shot("ember-size.png")
	t.check(row[4].r == 40 and row[3].r == 22, "they stand on more ground")


## They fit where they live: not in a wall, and nearly all the ground a small one gets to.
func _room() -> void:
	for z_ in ["forge2", "forge3", "forge4"]:
		await t.from_save("mid", z_)
		await t.step(20)
		var z: Zone = t.main.world.zone
		for e in Run.E:
			if e.trouble != "" or not ForgeFoeData.FEET.has(e.def.id): continue
			var got := []
			for r: float in [e.def.r, e.r]:
				var seen := {Vector2i.ZERO: true}
				var todo := [Vector2i.ZERO]
				while not todo.is_empty() and seen.size() < 900:
					var c: Vector2i = todo.pop_back()
					for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						var q: Vector2i = c + d
						if seen.has(q) or absi(q.x) > 14 or absi(q.y) > 14 or z.bad_step(e.position + Vector2(q) * 24, r - 1): continue
						seen[q] = true
						todo.append(q)
				got.append(seen.size())
			var inside := z.bad_step(e.position, e.r - 1)
			print("   %s %s %s at %s: %d of %d%s" % [z_, e.tier, e.def.id, (e.position / 48).snapped(Vector2.ONE * .1), got[1], got[0], ", IN A WALL" if inside else ""])
			t.check(not inside and got[1] > got[0] * .55, "it has room")


## Two mantises by themselves in the black fields, out of the Forge; none once its door is shut.
func _stray() -> void:
	await t.from_save("mid", "cinder")
	await t.step(20)
	var z: Zone = t.main.world.zone
	var two := Run.E.filter(func(e): return e.def.id == "emberlancer")
	t.check(two.size() == 2, "two of them (%d)" % two.size())
	t.check(not Run.E.any(func(e): return e.def.id in ["forgegolem", "flarecaller", "cinderling"]), "and nothing else out of the Forge")
	for e: Enemy in two:
		var near: float = Run.E.filter(func(o): return o != e and o.trouble == "").map(func(o): return o.position.distance_to(e.position) / 48).min()
		print("   at ", (e.position / 48).snapped(Vector2.ONE * .1), " lvl ", e.lvl, ", the nearest other %.1f squares away" % near)
		t.check(e.tier == "normal" and not z.bad_step(e.position, e.r) and near > 6, "alone, and with room")
	for i in 2:
		var e: Enemy = two[i]
		t.player().position = e.position + Vector2(-210, 40)
		t.player().hp = 9999
		await t.step(50)
		await t.shot("ember-stray-%d.png" % i)
		t.player().hp = 9999


## For the videos: one of them, three attacks. ember film-imp ...
func _film(id: String) -> void:
	var off: Vector2 = {"flarecaller": Vector2(75, 10), "forgegolem": Vector2(200, 0)}.get(id, Vector2(190, 0))
	var e := await _alone(id, off, 1.2)
	e.sp = e.def.sp
	Run.banner.t = 0.0
	e.act.throws = 1
	var P: Player = t.player()
	t.main.hud.hide()
	Run.quiet = true
	var cam: Camera2D = t.main.world.camera
	cam.zoom = Vector2.ONE * (1.9 if id == "forgegolem" else 2.3)
	cam.position_smoothing_enabled = false
	cam.set_process(false)
	cam.set_physics_process(false)
	var mid := P.position + off / 2
	var n: int = {"imp": 330, "cinderling": 330, "flarecaller": 400, "emberlancer": 440, "forgegolem": 800}[id]
	for i in n:
		P.hp = 9999
		P.st.fire = 0.0
		cam.global_position = mid
		await t.step(1)
		if i % 2 == 0: await t.shot("look/film-%s-%03d.jpg" % [id, i / 2])


## A drop of slag burns whoever treads on it while it glows, once; cold, or dashed over, nothing.
func _drops() -> void:
	var e := await _alone("cinderling", Vector2(300, 0), 99.0)
	var P: Player = t.player()
	for q in [[.2, 0.0, true], [.9, 0.0, true], [1.7, 0.0, false], [.2, 2.0, false]]:
		Run.FX.clear()
		P.hp = P.max
		P.iframes = q[1]
		Run.FX.append({"type": "drip", "x": P.position.x, "y": P.position.y, "t": ForgeFoes.DRIP - q[0], "life": ForgeFoes.DRIP, "c": Color.WHITE, "turn": 0.0, "k": 1.0, "burns": e.dmg * ForgeFoeData.DROP, "by": e, "who": "cinderling", "tr": {"x": P.position.x, "y": P.position.y, "storey": e.storey}})
		await t.step(20)
		var lost: float = P.max - P.hp
		print("      %.1f s old: %.1f" % [q[0], lost])
		t.check((lost > 1 and lost < 4) if q[2] else lost < .01, "a drop %.1f s old %s" % [q[0], "burns" if q[2] else "doesn't (dashing: %s)" % (q[1] > 0)])

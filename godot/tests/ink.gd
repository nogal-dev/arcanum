extends "res://tests/stone.gd"
## The creatures of the water in their own art (v0.166): node tools/godot/test.mjs ink <part>

const NINE := ["inkling", "paperfrog", "penfish", "scrollsnake", "octoreader", "inkcrab", "droplet", "eelstrike", "jelly"]
## Where you stand for each to reach you, which movement it is, how long it warns (told to the owner), and its damage before level.
const TOLD := {"inkling": [40, "pinch", .31, 6], "paperfrog": [200, "spit", 1.04, 11], "penfish": [85, "lunge", .87, 14], "scrollsnake": [75, "strike", .69, 16], "octoreader": [130, "cast", 2.25, 15],
	"inkcrab": [72, "pinch", .98, 18], "droplet": [200, "spit", .67, 11], "eelstrike": [90, "lunge", .91, 16], "jelly": [50, "sting", .56, 15]}


func run(runner) -> void:
	t = runner
	var parts := ["row", "blow", "flick", "hide", "coil", "go", "stun", "beached", "deepest", "places", "swims", "book", "look", "panel"]
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a.get_slice("-", 0) in parts)
	for a in only:
		print("   -- %s" % a)
		if a.contains("-"): await call("_" + a.get_slice("-", 0), a.get_slice("-", 1))
		else: await call("_" + a)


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
	for i in 9: row.append(_foe(NINE[i], Vector2(-300 + (i % 5) * 150, -150 if i < 5 else 20)))
	for i in 5: row.append(_foe(["inkling", "paperfrog", "scrollsnake", "inkcrab", "inkling"][i], Vector2(-300 + i * 150, 170), "elite"))
	for e in row:
		e.sp = 0
		e.cd = 99.0
	row[0].act.ink = "inklingg"
	row[13].act.ink = "inklingp"
	row[11].stun = 9.0
	row[12].frozen = 9.0
	await t.step(20)
	await t.shot("ink-row.png")
	Hits.show = true
	await t.step(3)
	await t.shot("ink-hits.png")
	Hits.show = false
	for e in row: t.check(not e.hits.is_empty() and e.hits_out < 130, "%s %s is hit in what is seen of it (%.0f for %.0f)" % [e.def.id, e.tier, e.hits_out, e.r])


## Each blow warns what was told, does the damage that was told, and misses whoever moves away in time.
func _blow(id: String) -> void:
	var q: Array = TOLD[id]
	var throws: bool = WaterFoeData.BLOW["%s:%s" % [id, q[1]]].has("speed")
	for moves in [false, true]:
		var e := await _alone(id, Vector2(q[0], 0))
		var P: Player = t.player()
		var hp: float = P.hp
		var began := -1.0
		var hit := -1.0
		var shot := -1.0
		var ts := [.1, .3, .45, .6, .75, .9, 1.05, 1.25, 1.6, 2.0, 2.1, 2.2, 2.35, 2.6]
		for i in 320:
			await t.step(1)
			if began < 0 and WaterFoes.doing(e) == q[1]: began = Run.time
			if began < 0: continue
			e.cd = 99.0
			var x := Run.time - began
			if shot < 0 and not Run.PR.is_empty(): shot = x
			if hit < 0 and P.hp < hp:
				hit = x
				t.check(absf(hp - P.hp - q[3] * pow(1.1, 3) * (.9 if Save.d.seals.has("stone") else 1.0)) < .6, "%s: %.1f of damage (%.1f)" % [id, hp - P.hp, q[3] * pow(1.1, 3)])
			if not moves and not ts.is_empty() and x >= ts[0]: await t.shot("ink-%s-%03d.png" % [id, roundi(ts.pop_front() * 100)])
			if moves and x > q[2] - .28 and x < q[2] - .1: P.position += Vector2(-8, 5) if WaterFoeData.BLOW["%s:%s" % [id, q[1]]].has("r") else Vector2(0, 7)
			if x > 3.4: break
		t.check(began > 0, "%s begins" % id)
		if throws:
			t.check(absf(shot - q[2]) < .06, "%s lets go at %.2f (%.2f)" % [id, q[2], shot])
			t.check(moves or hit > shot, "and it hits whoever stands still")
		elif moves: t.check(hit < 0 or id in ["inkling", "octoreader", "jelly"], "%s misses whoever steps aside" % id)
		else: t.check(absf(hit - q[2]) < .06, "%s lands at %.2f (%.2f)" % [id, q[2], hit])
		t.check(WaterFoes.doing(e) in ["", "coiled", "recoil"] or id == "octoreader", "%s is itself again (%s)" % [id, WaterFoes.doing(e)])


func _flick() -> void:
	var e := await _alone("inkcrab", Vector2(220, 40))
	var hp: float = t.player().hp
	var began := -1.0
	var shot := -1.0
	for i in 200:
		await t.step(1)
		if began < 0 and WaterFoes.doing(e) == "flick": began = Run.time
		if shot < 0 and not Run.PR.is_empty():
			shot = Run.time - began
			await t.step(6)
			await t.shot("ink-flick.png")
		if t.player().hp < hp: break
	t.check(absf(shot - .98) < .06, "the ink leaves its pen at %.2f" % shot)
	t.check(absf(hp - t.player().hp - 11 * pow(1.1, 3) * (.9 if Save.d.seals.has("stone") else 1.0)) < .6, "11 of ink (%.1f)" % (hp - t.player().hp))
	await t.step(4)
	await t.shot("ink-blot.png")


## The first time it is hurt, a second and a half inside; the second, no more.
func _hide() -> void:
	var e := await _alone("inkling", Vector2(90, 0), 99.0)
	e.act.ink = "inklingp"
	Combat.hit_enemy(e, 10, "fire", Rules.mods_for("fire", "orb"), {"form": "orb"})
	var left := e.hp
	t.check(left < 9999, "the first blow hurts it")
	t.check(WaterFoes.shut(e), "and in it goes")
	var out := -1.0
	var began := Run.time
	for i in 180:
		await t.step(1)
		if i == 40:
			Combat.hit_enemy(e, 10, "steel", Rules.mods_for("steel", "orb"), {"form": "orb"})
			Combat.deal(e, 50, Color.WHITE, true)
			t.check(e.hp == left, "nothing reaches it in there")
			await t.shot("ink-shut.png")
		if out < 0 and not WaterFoes.shut(e): out = Run.time - began
	t.check(absf(out - WaterFoeData.SHUT) < .06, "for %.2f s" % out)
	t.check(WaterFoes.doing(e) == "", "and out again")
	Combat.hit_enemy(e, 10, "steel", Rules.mods_for("steel", "orb"), {"form": "orb"})
	t.check(e.hp < left and not WaterFoes.shut(e), "it hides only once")


## Coiled at home; it slithers off after you, coils near you, waits, and undoes itself when you keep away.
func _coil() -> void:
	await _start()
	var e := _foe("scrollsnake", Vector2(330, 0))
	t.check(WaterFoes.doing(e) == "coiled", "it lies coiled")
	e.aggro = true
	var seen := []
	var far := 0.0
	var P: Player = t.player()
	for i in 1100:
		var was := e.position
		await t.step(1)
		P.hp = Rules.max_hp()
		far = maxf(far, was.distance_to(e.position))
		if seen.is_empty() or seen[-1] != WaterFoes.doing(e):
			seen.append(WaterFoes.doing(e))
			await t.shot("ink-snake%d-%s.png" % [seen.size(), seen[-1]])
		if seen.count("recoil") == 1 and WaterFoes.doing(e) == "recoil": P.position = e.position + Vector2(-150, 0)
		if seen.count("leave") == 2: break
	print("      ", seen)
	t.check(seen.slice(0, 5) == ["leave", "", "coil", "coiled", "strike"], "it leaves, slithers, coils, waits and strikes")
	t.check(seen.count("leave") == 2, "and undoes its coil when you keep out of its reach")
	t.check(far < 4, "without a jump (%.1f)" % far)


## They go forward at the pace of their drawing, and at the speed it says.
func _go() -> void:
	await _start()
	for id in NINE:
		if id == "scrollsnake": continue
		var e := _foe(id, Vector2(-160, 100))
		e.hx = e.x + 900
		e.hy = e.y
		var from := e.position
		e.aggro = false
		t.player().position += Vector2(0, -900)
		for i in 240:
			await t.step(1)
			e.aggro = false
		var sp := from.distance_to(e.position) / 4.0
		t.check(absf(sp - WaterFoeData.PACE[id] * .5) < WaterFoeData.PACE[id] * .16, "%s goes at %.0f (%.0f, going home)" % [id, sp, WaterFoeData.PACE[id] * .5])
		t.player().position += Vector2(0, 900)
		e.hp = 0
		await t.step(2)


func _stun() -> void:
	for id in ["octoreader", "inkcrab", "penfish", "paperfrog"]:
		var e := await _alone(id, Vector2(TOLD[id][0], 0))
		var hp: float = t.player().hp
		for i in 40: if WaterFoes.doing(e) == "": await t.step(1)
		await t.step(12)
		t.check(WaterFoes.doing(e) == TOLD[id][1], "%s has begun" % id)
		Combat.stun_e(e, .6)
		await t.step(3)
		t.check(WaterFoes.doing(e) == "" and Run.TE.is_empty(), "stunned, it stops")
		await t.step(35)
		t.check(t.player().hp == hp and Run.PR.is_empty(), "%s: and nothing came of it" % id)


## The reading room's fish: at high water they swim, at low they only flop.
func _beached() -> void:
	await t.from_save("mid", "archiveboss", Vector2(5, 19) * 48)
	await t.step(10)
	var e: Enemy = null
	for o in Run.E: if o.def.id == "penfish": e = o
	t.check(e != null, "there are fish in the reading room")
	var hall: Dictionary = Archive.w.rooms.hall
	print("      level ", hall.level, " depth ", Archive.depth(Run.zone, e.position))
	for low in [true, false]:
		hall.still = true
		hall.level = 0.0 if low else 2.0
		for o in Run.E: if o.def.id == "archivist": o.hp = 0
		t.player().position = e.position + Vector2(-70, 0)
		t.player().hp = Rules.max_hp()
		e.aggro = true
		e.cd = .1
		var hp: float = t.player().hp
		var at := e.position
		await t.step(100)
		await t.shot("ink-beached-%s.png" % ("low" if low else "high"))
		if low: t.check(WaterFoes.stranded(e) and e.position.distance_to(at) < 2 and t.player().hp >= hp, "on the floor it only flops (%s, %.1f, %.1f)" % [WaterFoes.stranded(e), e.position.distance_to(at), hp - t.player().hp])
		else: t.check(not WaterFoes.stranded(e) and e.position.distance_to(at) > 5, "with water, it swims and lunges")


## Where the marsh always has water for them, before and after the Archive is quiet.
func _deepest() -> void:
	await t.from_save("mid", "marsh", Vector2(45, 10) * 48)
	await t.step(6)
	var z: Zone = Run.zone
	for q in [[47, 79], [40, 80], [55, 77], [62, 116], [60, 112], [100, 131], [115, 135], [130, 138], [100, 125], [120, 75], [150, 85], [108, 152], [130, 156], [88, 144], [160, 50]]:
		var p := Vector2(q[0], q[1]) * 48
		var room := 0
		while room < 14 and range(12).all(func(i): return TideData.AFTER.low - Tide.ground(p + Vector2.from_angle(i * TAU / 12) * room * 24) > .09): room += 1
		print("      ", q, " ground %.2f, room around %.1f squares, deck %s" % [Tide.ground(p), room / 2.0, Tide.deck(p)])
	t.check(true, "seen")


func _places() -> void:
	for zone in ["archive1", "archive2", "archive3", "archiveboss", "marsh", "seacave"]:
		await t.from_save("mid", zone)
		await t.step(8)
		var count := {}
		for e in Run.E:
			if e.trouble != "" or not WaterFoes.is_it(e): continue
			count[e.def.id] = count.get(e.def.id, 0) + 1
			var fine := not Run.zone.bad_step(e.position, e.r - 2, 0, true)
			t.check(fine, "%s: %s has room where it is (%s)" % [zone, e.def.id, e.position / 48])
			if WaterFoes.fish(e) and zone != "archiveboss": t.check(WaterFoes.wet(e.position), "%s: %s is in the water (%s)" % [zone, e.def.id, e.position / 48])
		print("      %s %s" % [zone, count])
		if zone.begins_with("archive"): t.check(not count.has("droplet") and not count.has("eelstrike") and not count.has("jelly") and not Run.E.any(func(e): return e.def.id == "warden2"), "%s: only its own" % zone)


## You by the water, and those that live in it: they come to the edge and no farther.
func _swims(where: String) -> void:
	var q: Array = {"marsh": ["eelstrike", "marsh"], "jelly": ["jelly", "marsh"], "canal": ["penfish", "archive3"], "cave": ["eelstrike", "seacave"]}[where]
	await t.from_save("mid", q[1])
	await t.step(8)
	var e: Enemy = null
	for o in Run.E: if o.def.id == q[0]: e = o
	var P: Player = t.player()
	# the nearest dry place
	var best := Vector2.ZERO
	for d in range(30, 700, 10):
		for i in 24:
			var p := e.position + Vector2.from_angle(i * TAU / 24) * d
			if best == Vector2.ZERO and not WaterFoes.wet(p) and not Run.zone.bad_step(p, 16, 0, false): best = p
	P.position = best
	print("      you at %s, it at %s" % [best / 48, e.position / 48])
	e.aggro = true
	var out := 0
	for i in 600:
		await t.step(1)
		P.hp = Rules.max_hp()
		if not WaterFoes.wet(e.position): out += 1
		if i in [120, 300, 450]: await t.shot("ink-swims-%s%d.png" % [where, i])
	t.check(out == 0, "%s: it never leaves the water (%d)" % [where, out])
	t.check(e.position.distance_to(P.position) < 260, "it came to the edge (%.0f)" % e.position.distance_to(P.position))


func _book() -> void:
	await _start()
	for id in NINE:
		var r := Bestiary._open(id, "archive" if not id in ["droplet", "eelstrike", "jelly"] else "marsh")
		r.merge({"n": 30, "lv": 5, "done": true}, true)
		for a in Bestiary.attacks(id): r.atk[Bestiary.key(id, a.el, a.form)] = Bestiary.need(id)
	Save.d.been = ["marsh", "archive"]
	t.main.book.open_section("journal", "beasts")
	await t.step(25)
	for id in NINE:
		var b: Array = t.main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:" + id)
		t.check(b.size() == 1, "%s has its card (%d)" % [id, b.size()])
		if b.is_empty(): continue
		b[0].pressed.emit()
		await t.step(20)
		await t.shot("ink-page-%s.png" % id)


## How each place looks with them in it.
func _look(zone: String) -> void:
	await t.from_save("mid", zone)
	await t.step(6)
	var done := []
	var P: Player = t.player()
	for e: Enemy in Run.E.duplicate():
		if not WaterFoes.is_it(e) or done.any(func(q): return q.distance_to(e.position) < 260): continue
		done.append(e.position)
		var side := Vector2(0, 110)
		for d: Vector2 in [Vector2(0, 110), Vector2(110, 0), Vector2(-110, 0), Vector2(0, -110)]:
			if not Run.zone.bad_step(e.position + d, 18, 0, false): side = d
		P.position = e.position + side
		P.hp = Rules.max_hp()
		Run.fade = 0.0
		await t.step(70)
		await t.shot("ink-look-%s-%d.png" % [zone, done.size()])
	t.check(not done.is_empty(), "seen")


## The test panel's row of places.
func _panel() -> void:
	await t.from_save("mid", "marsh")
	for q in ["desk", "stacks", "canal", "eels", "jellies", "cave"]:
		t.main.debug._water(q)
		await t.step(30)
		t.check(Run.E.any(func(e): return WaterFoes.is_it(e)) and not Run.zone.bad_step(t.player().position, 14, 0, false), "%s: you stand well, in %s" % [q, Save.d.zone])
		await t.shot("ink-panel-%s.png" % q)

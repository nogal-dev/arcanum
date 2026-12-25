extends "res://tests/door.gd"
## "The open door" played whole (v0.118), from Dunstan at the stakes to the mine and the row, walking, talking and answering with the
## keys as somebody would: once unseen, once seen, and once taking Rook's three nights. It checks what the parts of `door` can't: that
## each step leads to the next. About a minute each: node tools/godot/test.mjs door_play <unseen | seen | lie> [es]

const PLAYS := ["unseen", "seen", "lie"]
const PEOPLE := ["dunstan", "thora", "jory", "berit", "ansel", "roald", "merrin", "aila", "hedda", "wilmot", "rook"]
## Along the back of the step, out of reach of the lantern on its edge, past the mine, and down where no fire shines.
const ALONG := [[100.4, 32.6], [94.0, 30.2], [87.0, 29.4], [78.0, 28.4], [70.0, 28.4], [65.0, 30.4]]
const DROP := [66.2, 38.6]
const CORNER := [100.4, 31.6]


func run(runner) -> void:
	t = runner
	var args := Array(OS.get_cmdline_user_args())
	TranslationServer.set_locale("es" if args.has("es") else "en")
	var only := args.filter(func(a): return a in PLAYS)
	for part in PLAYS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			await call("_play_" + part)


func _log(s: String) -> void: print("   [%5.1f] %s" % [Run.time, s])


# ---------------------------------------------------------------- talking and walking

## Whoever talks to you: what they say, and your answers, one after another, by their numbers.
func _answer(labels: Array, most := 1500) -> void:
	if not await _until(func(): return t.main.dialog.visible, most): return t.check(false, "somebody talks to you")
	for l in labels:
		await t.step(40)
		var d = t.main.dialog
		if not d.visible: return t.check(false, "the talk goes on to «%s»" % l)
		_log("%s: %s" % [d._plate_name.text, d._text.text])
		var bs: Array = d._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())
		var i := bs.find_custom(func(b): return b.text.contains(Quarry.T(l).get_slice("{", 0).strip_edges()))
		if i < 0: return t.check(false, "you can answer «%s»" % l)
		_log("   %s" % bs[i].text)
		for k in 5:
			var was: String = d._text.text
			for down in [true, false]:
				_number(i, down)
				await t.step(1)
			await t.step(6)
			if not d.visible or d._text.text != was: break


## Where to put your feet: round what is solid, over an edge only down, through the barrier's gates.
func _find(from: Vector2, to: Vector2, avoid := []) -> Array:
	var S := 40.0
	var Z: Zone = Run.zone
	var a := AStar2D.new()
	var id := {}
	var lv := {}
	var c0 := Vector2i(((from + to) / 2 / S).round())
	var R := int(from.distance_to(to) / S / 2) + 12
	var gates: Array = Quarry.w.get("gates", []) if Z.id == "quarry" else []
	var by_gate := func(c: Vector2i, along: float) -> bool: return gates.any(func(g): return g.c.distance_to(Vector2(c) * S) < 95 and absf((Vector2(c) * S - g.c).dot(g.u)) < along)
	for x in range(c0.x - R, c0.x + R + 1): for y in range(c0.y - R, c0.y + R + 1):
		var c := Vector2i(x, y)
		var p := Vector2(c) * S
		if Z.bad_step(p, 14) and not by_gate.call(c, 34): continue
		a.add_point(id.size(), p, 1 + (60 if avoid.any(func(s): return s.distance_to(p) < 50) else 0))
		lv[c] = Heights.level(Z, p)
		id[c] = id.size()
	for c in id: for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(-1, 1)]:
		for k in range(1, 6):
			var e: Vector2i = c + d * k
			if not id.has(e): continue
			var p := Vector2(c) * S
			var q := Vector2(e) * S
			if k == 1 and (lv[c] == lv[e] or Heights.step(Z, p, q) == 0 and Heights.step(Z, q, p) == 0):
				if by_gate.call(c, 60) and by_gate.call(e, 60) or not Z.bad_step((p + q) / 2, 13): a.connect_points(id[c], id[e], false)
			elif lv[c] - lv[e] >= 1: a.connect_points(id[c], id[e], false)
			break
	for n in a.get_point_ids(): if a.get_point_connections(n).size() < 2: a.set_point_disabled(n)
	return Array(a.get_point_path(a.get_closest_point(from), a.get_closest_point(to))).slice(1)


## Go there, until something is so. Running, unless it is better not to be heard.
func _walk(goal: Vector2, stop: Callable, most: float, quiet := false) -> bool:
	P = t.player()
	var secs := 0.0
	var avoid := []
	var w := _find(P.position, goal)
	var was := P.position
	var still := 0.0
	while secs < most and not stop.call() and Run.mode != "dead":
		if still > 1:
			if w.size(): avoid.append(P.position + (w[0] - P.position).limit_length(40))
			w = _find(P.position, goal, avoid)
			still = 0.0
		while w.size() > 1 and P.position.distance_to(w[0]) < 26: w.pop_front()
		t.main.world.test_input = {"move": (w[0] - P.position).normalized() if w.size() else Vector2.ZERO, "run": not quiet}
		await t.step(6)
		secs += .1
		still = still + .1 if P.position.distance_to(was) < 3 else 0.0
		was = P.position
	t.main.world.test_input = {}
	_log("%.0f s walking, to %s" % [secs, (t.player().position / T).snapped(Vector2(.1, .1))])
	return stop.call()
func _there(at: Array, quiet := false, near := 40.0) -> bool:
	return await _walk(OpenDoor.sq(at), func(): return t.player().position.distance_to(OpenDoor.sq(at)) < near or (quiet and Bandits.alarmed("pit")), 90, quiet)


# ---------------------------------------------------------------- the quest, step by step

## Dunstan at the stakes, the empty pit, the night and Thora.
func _begin() -> void:
	await _due()
	var by: Vector2 = Mates.by("dunstan").position
	t.check(await _walk(by, func(): return Run.talk_to == "dunstan", 40), "you get to Dunstan")
	await t.tap("interact")
	await _answer([DoorWords.Q_IN, DoorWords.Q_STAY])
	await t.step(20)
	t.check(OpenDoor.night(), "it gets dark")
	await _answer([DoorWords.Q_HOW, DoorWords.Q_GO], 2400)
	await t.step(20)
	P = t.player()
	t.check(Run.mode == "play" and _d().told, "and Thora has told you how")


## Behind the lantern that goes along the step, to take whoever carries it by surprise: the first of them, alone and with their back
## to you half the time. When they come, wait in the dark by the gate.
func _behind_the_lantern() -> void:
	var from := Run.time
	var corner := OpenDoor.sq(CORNER)
	var e := OpenDoor.who("edge")
	while Run.time - from < 100 and e.yielded == "" and not Bandits.alarmed("pit"):
		var v := P.position - e.position
		var off := absf(angle_difference(e.rotation_face, v.angle()))
		if off < 2.0:
			if off < 1.5 and v.length() < 420: await _walk(corner, func(): return P.position.distance_to(corner) < 50 or Bandits.alarmed("pit"), 3, true)
			await t.step(12)
			continue
		await _walk(e.position - Vector2.from_angle(e.rotation_face) * 40, func(): return Run.talk_to == "behind" or Bandits.alarmed("pit"), .5, true)
		if Run.talk_to == "behind":
			await t.tap("interact")
			await _answer([BanditData.BIND.label], 200)
			await t.step(6)
	_log("%.0f s after the lantern" % (Run.time - from))
	t.check(e.yielded == "tied" and not Bandits.alarmed("pit"), "the one on the step is tied up, and nobody the wiser")


## Along the back of the step, down in the dark, and to Rook's back when nobody is looking at him.
func _to_his_back() -> void:
	for q in ALONG: await _there(q, true, 60)
	await _there(DROP, true, 60)
	t.check(Heights.level(Run.zone, P.position) < .5 and not Bandits.alarmed("pit"), "down in the dark")
	# (whoever does the rounds looks in on him)
	var r := OpenDoor.who("rounds")
	var from := Run.time
	while Run.time - from < 100 and not Bandits.alarmed("pit") and (Sight.watched(OpenDoor.rook()) or not int(r.wits.leg) in [6, 7, 8]): await t.step(6)
	_log("%.0f s until nobody is looking" % (Run.time - from))
	t.check(await _walk(OpenDoor.rook().position + Vector2(-14, 42), func(): return Run.talk_to == "behind", 20, true), "at Rook's back (%s)" % Run.talk_to)
	await t.tap("interact")


## What everybody has to say the morning after.
func _all_say() -> void:
	for id in PEOPLE:
		if Quarry.absent(id, Run.zone) or OpenDoor.fell(id): continue
		var d := _hear(id)
		t.check(d.get("text", "") != "", "%s has something to say" % id)
		_log("%s: %s" % [id, d.get("text", "")])


## Into the mine by its door, and out again.
func _the_mine() -> void:
	t.check(await _there([71.4, 39.2]), "down to the mine's door")
	for k in 60: if Save.d.zone == "quarry":
		t.main.world.test_input = {"move": Vector2(0, -1)}
		await t.step(4)
	t.main.world.test_input = {}
	t.check(Save.d.zone == "deep1", "and into it")
	await t.step(60)
	var out: Dictionary = _exit("quarry")
	t.check(await _walk(Portals.middle(out), func(): return Save.d.zone == "quarry", 40), "and out again")
	await t.step(60)
	t.check(Save.d.zone == "quarry" and t.player().position.distance_to(OpenDoor.w.adit) < 260, "where you went in")


func _play_unseen() -> void:
	await _begin()
	await _behind_the_lantern()
	await _to_his_back()
	await _answer([DoorWords.Q_LISTEN, DoorWords.Q_TIE, QuarryWords.Q_BYE], 200)
	t.check(OpenDoor.rook() != null and OpenDoor.rook().yielded == "tied", "Rook is tied up")
	await _answer([DoorWords.Q_ROOK, DoorWords.Q_TAKE], 2400)
	await t.step(120)
	t.check(OpenDoor.end() == "unseen" and not Sight.night and Run.mode == "play", "and it is dawn")
	_all_say()
	await _the_mine()
	t.check(await _walk(Run.people.hedda.at, func(): return Run.talk_to == "hedda", 120), "up the ramp and down to the row, to Hedda")
	await t.tap("interact")
	await _answer([QuarryWords.Q_BYE], 60)


func _play_seen() -> void:
	await _begin()
	t.check(await _walk(OpenDoor.sq(DoorData.FIRES[1]), func(): return Bandits.alarmed("pit"), 60), "you walk into the light")
	t.check(await _until(func(): return OpenDoor.charging(), 200), "and they come down")
	await _fight()
	await _answer([DoorWords.Q_ROOK, DoorWords.Q_TAKE], 3600)
	await t.step(120)
	t.check(OpenDoor.end() == "seen" and Run.mode == "play", "and it is dawn")
	_log("dead: %s" % str(_d().dead))
	_all_say()
	await _the_mine()


## Somebody of sorts playing: at whoever is nearest, out of the way of what comes, and to those who fall. Rook, last of all.
func _fight() -> void:
	var secs := 0.0
	var low := 1.0
	while secs < 110 and OpenDoor.w.scene == "":
		await t.step(3)
		secs += .05
		P = t.player()
		if Run.mode == "dead":
			_log("you fall")
			await _until(func():
				if Run.mode == "dead": t.main.world.respawn()
				return Run.mode == "play" and t.player().hp > 0, 900)
			P = t.player()
		low = minf(low, P.hp / P.max)
		var rook := OpenDoor.rook()
		if Run.talk_to == "foe" and rook != null and rook.yielded == "asking" and rook.position.distance_to(P.position) < 70:
			t.main.world.test_input = {}
			await t.tap("interact")
			await _answer([DoorWords.Q_FREE], 60)
			continue
		var foes := _theirs().filter(func(e): return e.hp > 0 and e.yielded == "" and e.role != "rook")
		foes.sort_custom(func(a, b): return a.position.distance_to(P.position) < b.position.distance_to(P.position))
		var near: Enemy = foes[0] if foes.size() else null
		var d := near.position.distance_to(P.position) if near else INF
		var move := Vector2.ZERO
		var down := OpenDoor.calls()
		down.sort_custom(func(a, b): return a.position.distance_to(P.position) < b.position.distance_to(P.position))
		if down.size():
			if down[0].position.distance_to(P.position) > 36: move = _toward(down[0].position)
		elif near == null: move = _toward(rook.position + Vector2(0, 40)) if rook else Vector2.ZERO
		elif d < 130: move = (P.position - near.position).normalized()
		elif d > 300: move = _toward(near.position)
		var dash := false
		for q in Run.TE: if q.get("team", "enemy") == "enemy" and q.t < .3 and Vector2(q.x, q.y).distance_to(P.position) < 90: dash = true
		var go := d < 380
		t.main.world.test_input = {"move": move, "run": move != Vector2.ZERO and d > 200, "dash": dash, "aim": near.position if near else P.position + Vector2(100, 0), "slots": [go, go and fmod(secs, 1.0) < .5, go and d < 160, false]}
	t.main.world.test_input = {}
	_log("%.0f s of fighting, %d%% of your health at the lowest" % [secs, low * 100])
	t.check(OpenDoor.w.scene != "", "it is over")


func _play_lie() -> void:
	await _begin()
	await _behind_the_lantern()
	await _to_his_back()
	await _answer([DoorWords.Q_LISTEN, DoorWords.Q_DEAL, QuarryWords.Q_BYE], 200)
	await t.step(30)
	t.check(OpenDoor.dealt() and not Bandits.alarmed("pit"), "he has his three nights")
	t.check(await _walk(OpenDoor.sq(DoorData.GATE) + Vector2(40, 0), func(): return t.main.dialog.visible, 60), "past everybody, up to the gate, where Thora asks")
	t.check(not Bandits.alarmed("pit"), "and nobody stopped you")
	await _answer([DoorWords.Q_LIE, DoorWords.Q_LIE2, QuarryWords.Q_BYE])
	await t.step(120)
	t.check(OpenDoor.end() == "deal" and Run.mode == "play", "dawn, and nobody knows")
	_all_say()
	# four days about the world, and back by the road from Hollowmere
	t.main.world.enter_zone("hub", Vector2(1500, 1268))
	await t.step(30)
	Save.d.played += 4 * KarmaData.DAY
	await t.step(30)
	var road := _exit("quarry")
	t.main.world.enter_zone("quarry", Vector2(road.tx, road.ty))
	await t.step(120)
	t.check(OpenDoor.turned() and _d().dead == ["ansel"], "and what it brought")
	_all_say()

extends RefCounted
## Greystone Quarry's quest, "Three mouths" (v0.117, docs/zona-cantera-misiones.md): the people who hold the barrier and are
## afraid, the three mouths, each shut its own way, the way down with the carts and the first stone.
## Run one part alone: node tools/godot/test.mjs mouths <part>

const PARTS := ["people", "afraid", "brave", "climb", "wedges", "jory", "crane", "gust", "gallery", "wrong", "fire", "asked", "road", "razed", "march", "wave", "arrive", "lost", "held", "rest", "row", "panel", "look", "look2", "look3", "look4", "look5", "look6"]
const T := 48.0
var t
var P: Player
var safe := false


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if part.begins_with("look") and not only.has(part): continue       # (pictures, only when asked for)
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			safe = false
			TranslationServer.set_locale("es" if part.begins_with("look") else "en")
			await call("_" + part)


func _in(quarry := {}, at := Vector2(92.4, 104.6), rocks: Variant = {"state": "done", "el": "earth", "fit": "good", "at": 0.0, "razed": false}, zone := "quarry") -> void:
	t.main.world.test_input = {}
	var x := {"quarry": quarry, "troubles": {} if rocks == null else {"rockslide": rocks}}
	if quarry.get("state", "") != "": x.quests = {"mouths": {"state": "active", "n": 0}}
	await t.from_save("mid", zone, at * T, x)
	P = t.player()
	await t.step(4)
	Run.banner.t = 0.0
	Run.fade = 0.0


## The three starting points of the test panel stand where they say.
func _panel() -> void:
	for what in ["mouths", "down", "held"]:
		await t.from_save("mid", "hub", Vector2(1400, 1400), {})
		Quarry.rehearse(t.main.world, what)
		await t.step(20)
		P = t.player()
		t.check(Save.d.zone == "quarry" and Quarry.state() == ("held" if what == "held" else "mouths"), "%s: the quarry as it should be" % what)
		t.check(Mates.people().size() == 8, "%s: all eight are there (%d)" % [what, Mates.people().size()])
		if what == "down": t.check(["east", "west", "north"].all(func(m): return Quarry.mouth(m) != ""), "down: the three are shut")


func _d() -> Dictionary: return Quarry._d()
func _quiet(all := true) -> void:
	for e in Run.E: if e.trouble == "" and (all or e.position.distance_to(P.position) < 900):
		e.no_death = true
		e.hp = 0
	await t.step(2)
func _until(what: Callable, most := 900) -> bool:
	for k in most:
		if what.call(): return true
		if safe: P.hp = P.max
		await t.step(1)
	return false
func _foe(type: String, at: Vector2) -> Enemy: return t.main.world.add_creature(Enemy.make(type, at, 3))


## What someone says now; and choosing one of the answers.
func _hear(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _pick(d: Dictionary, label: String) -> bool:
	for o in d.options: if o.label == Quarry.T(label):
		o.fn.call()
		return true
	return false


func _people() -> void:
	await _in()
	await _quiet()
	t.check(Mates.people().size() == 8, "eight people hold the barrier (%d)" % Mates.people().size())
	for m in Mates.people():
		t.check(not Run.zone.bad_step(m.position, 11), "%s has room where they stand" % m.id)
		t.check(Run.people[m.id].at.distance_to(m.position) < 1, "%s's name goes with them" % m.id)
	# the barrier shuts the way, and its gates open for you
	t.check(Quarry.w.gates.size() == 3, "three gates (%d)" % Quarry.w.gates.size())
	for i in Quarry.w.gates.size():
		var g: Dictionary = Quarry.w.gates[i]
		t.teleport(g.c - g.n * 90)
		await t.step(2)
		t.main.world.test_input = {"move": g.n}
		var through: bool = await _until(func(): return (P.position - g.c).dot(g.n) > 60, 200)
		t.main.world.test_input = {}
		t.check(through, "gate %d opens as you come and you go through" % i)
		t.teleport(g.c + g.n * 300)
		await t.step(60)
		t.check(not g.open and g.body.collision_layer != 0, "and shuts behind you")
		var e := _foe("pebble", g.c + g.n * 60)
		t.teleport(g.c - g.n * 60)
		await t.step(40)
		t.check(not g.open, "not with a creature at it")
		e.no_death = true
		e.hp = 0
	# the ends of the barrier reach the rock: nobody walks round it
	for b in QuarryData.BARRIERS[1]:
		for k in [0, -1]:
			var p := Quarry.sq(b.pts[k])
			var out := Vector2.from_angle(deg_to_rad(b.out))
			t.check(Run.zone.bad_step(p, 20) or Heights.level(Run.zone, p + (p - Quarry.sq(b.pts[1 if k == 0 else -2])).normalized() * 30) != 2 or Heights.step(Run.zone, p - out * 20, p + out * 20) != 0, "the end at %s touches rock" % [b.pts[k]])


func _afraid() -> void:
	await _in()
	await _quiet()
	var r := Mates.by("roald")
	var e := _foe("brute", r.position + Vector2(170, 60))
	e.aggro = true
	var hp := r.hp
	await t.step(20)
	t.check(r.crouched(), "with a creature near he crouches")
	t.check(r.position.distance_to(r.home) < 20, "and doesn't move")
	t.check(Mates.stones.is_empty(), "and throws nothing")
	safe = true
	P.position = r.position + Vector2(900, 0)
	var hit: bool = await _until(func(): return Mates.people().any(func(m): return m.hp < hp), 700)
	t.check(hit, "the creature goes for him, not for you far away, and hurts him")
	var down: bool = await _until(func():
		for m in Mates.people(): if m.mind == "down": r = m
		return r.mind == "down", 2600)
	t.check(down, "and he falls")
	e.no_death = true
	e.hp = 0
	P.position = r.position + Vector2(40, 0)
	var up: bool = await _until(func(): return r.standing(), 600)
	t.check(up and r.hp > 0, "with you beside him he gets up")


func _brave() -> void:
	await _in({"first": true})
	await _quiet()
	var r := Mates.by("roald")
	t.check(r.brave == 1, "after the first stone nobody crouches")
	var e := _foe("pebble", r.position + Vector2(-230, 0))
	e.aggro = true
	var hp := e.hp
	var threw: bool = await _until(func(): return not Mates.stones.is_empty(), 300)
	t.check(threw, "he throws a stone")
	var hurt: bool = await _until(func(): return e.hp < hp, 900)
	t.check(hurt, "that hurts it")
	var dead: bool = await _until(func(): return e.hp <= 0, 2400)
	t.check(dead, "and between them they bring it down")
	print("      ", Mates.people().map(func(m): return [m.id, roundi(m.hp), m.mind]))
	t.check(Mates.people().filter(func(m): return m.standing()).size() >= 7, "hardly anybody falls for it")
	var home: bool = await _until(func(): return Mates.people().all(func(m): return m.position.distance_to(m.home) < 90), 1500)      # (one may have to stand beside whoever is on it)
	t.check(home, "and they go back to their places")


## Someone who follows you, down the ramp and up again.
func _climb() -> void:
	await _in({}, Vector2(88, 100))
	await _quiet()
	var j := Mates.by("jory")
	j.mind = "follow"
	j.brave = 1
	for leg in [[[86.6, 97], [87, 94], [89, 90.4], [94, 87], [103, 81], [109.6, 68]], [[103, 81], [94, 87], [89, 90.4], [87, 94], [86.6, 97], [87, 101]]]:
		for q in leg:
			var ok: bool = await _until(func():
				t.main.world.test_input = {"move": P.position.direction_to(Quarry.sq(q))}
				return P.position.distance_to(Quarry.sq(q)) < 20, 700)
			if not ok: t.check(false, "you reach %s (stopped at %s)" % [q, P.position / T])
		t.main.world.test_input = {}
		var near: bool = await _until(func(): return j.position.distance_to(P.position) < 130, 500)
		t.check(near and Heights.level(Run.zone, j.position) == Heights.level(Run.zone, P.position), "he comes with you (%d away)" % j.position.distance_to(P.position))


func _strike(el: String, n := 1, form := "orb") -> void:
	for i in n:
		Quarry.hit(Quarry.w.crack.body, el, form, P.position)
		await t.step(20)


func _wedges() -> void:
	await _in({"state": "mouths"}, Vector2(113.6, 50.8))
	await _quiet()
	var e := _foe("pebble", Quarry.w.mouths.east.c + Quarry.w.mouths.east.u * 80)
	e.make_dummy()
	await _strike("plant")
	t.check(Quarry.w.crack.wet == 0 and Quarry.w.crack.blows == 0, "plant does nothing to it")
	await _strike("water", 3)
	t.check(int(Quarry.w.crack.wet) == 3 and Quarry.mouth("east") == "", "three wedges wet, and it holds")
	# from below, with a spell of yours
	Save.d.slots[0] = {"el": "earth", "form": "orb"}
	var stands := e.position
	e.position += Quarry.w.mouths.east.u.orthogonal() * 200      # (out of the line)
	t.teleport(Quarry.w.crack.c + Quarry.w.mouths.east.u * 230)
	Run.cds[0] = 0
	var was: float = Quarry.w.crack.blows
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": Quarry.w.crack.c}
	await t.step(6)
	t.main.world.test_input = {}
	for i in 7:
		await t.step(10)
	t.check(Quarry.w.crack.blows > was, "an orb from the ground before the mouth reaches the rock (%d)" % Quarry.w.crack.blows)
	e.position = stands
	t.teleport(Quarry.w.mouths.east.c + Quarry.w.mouths.east.u * 420)
	await _strike("frost", 5)
	t.check(Quarry.w.crack.fall >= 0, "with the five it creaks")
	await _until(func(): return Quarry.mouth("east") != "", 300)
	t.check(Quarry.mouth("east") == "whole", "and comes down in one piece")
	t.check(e.hp <= 0, "on whatever was under it")
	t.check(Save.d.quarry.mouths.east == "whole", "which is saved")
	# by blows
	await _in({"state": "mouths"}, Vector2(113.6, 50.8))
	await _strike("earth", QuarryData.BLOWS)
	await _until(func(): return Quarry.mouth("east") != "", 200)
	t.check(Quarry.mouth("east") == "half", "broken by blows, it comes down in pieces")
	# and its stretch is empty when you come back
	await _in({"state": "mouths", "mouths": {"east": "whole", "west": "", "north": ""}}, Vector2(113.6, 50.8))
	var near: Array = Run.E.filter(func(q): return q.trouble == "" and q.camp == "" and q.position.distance_to(Vector2(128, 50) * T) < 500)
	t.check(near.is_empty(), "shut, nothing lives before it (%d)" % near.size())


func _jory() -> void:
	safe = true
	await _in({"state": "mouths"}, Vector2(126, 66))
	await _quiet()
	var j := Mates.by("jory")
	j.position = Vector2(127, 68) * T
	Quarry.jory_comes()
	t.check(j.holds == "buckets" and Quarry.jory_out(), "Jory comes with his buckets")
	# round by the high step: the wedges are on top
	for q in [[129, 66.4], [129, 58], [124, 52], [122.6, 50]]:
		await _until(func():
			for e in Run.E: if e.trouble == "": e.hp = 0
			t.main.world.test_input = {"move": P.position.direction_to(Quarry.sq(q))}
			return P.position.distance_to(Quarry.sq(q)) < 20, 500)
	t.main.world.test_input = {}
	var first: bool = await _until(func():
		for q in Run.E: if q.trouble == "": q.hp = 0
		return Quarry.w.crack.wet >= 1, 1200)
	t.check(first, "he wets the first (%s, %s, %s; you %s)" % [j.mind, j.position / T, Quarry.wedge(0) / T, P.position / T])
	var e := _foe("pebble", j.position + Vector2(0, 130))
	e.make_dummy()
	await t.step(30)
	var wet: float = Quarry.w.crack.wet
	await t.step(200)
	t.check(j.crouched() and Quarry.w.crack.wet == wet, "with a creature near he stops and crouches")
	e.no_death = true
	e.hp = 0
	safe = true
	var done: bool = await _until(func():
		for q in Run.E: if q.trouble == "" and q.position.distance_to(j.position) < 500:
			q.no_death = true
			q.hp = 0
		return Quarry.mouth("east") != "", 1800)
	t.check(done and Quarry.mouth("east") == "whole", "with them gone he does the five, and it falls whole")
	t.check(j.standing(), "and he isn't under it")
	t.teleport(Vector2(122, 52) * T)
	var home: bool = await _until(func(): return j.position.distance_to(j.home) < 60, 1500)
	t.check(home, "and he goes home (%s)" % [j.position / T])


func _crane() -> void:
	await _in({"state": "mouths"}, Vector2(39.6, 47.0))
	await _quiet()
	for e in Run.E: if e.trouble == "": e.hp = 0
	var c: Dictionary = Quarry.w.crane
	t.check(not Quarry.w.crane.gone and absf(c.v) < .01, "the block hangs where it was left")
	var th: Dictionary = Grip.things.filter(func(q): return q.has("crane"))[0]
	t.check(not Run.zone.bad_step(Grip._stand(th, Vector2.RIGHT), 11) or not Run.zone.bad_step(Grip._stand(th, Vector2.LEFT), 11), "there is room by the wheel")
	var way := Vector2.ZERO
	for q in Grip.four_sides(): if not Run.zone.bad_step(Grip._stand(th, q), 13): way = q
	t.teleport(Grip._stand(th, way))
	await t.step(2)
	t.check(Run.talk_to == "grip", "the button takes the wheel (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(12)
	t.check(Grip.pushing(), "you have it in your hands")
	# over the mouth, braking as a player would
	var want: float = (Quarry.mark() - c.foot).angle()
	var got: bool = await _until(func():
		var left: float = want - c.a
		var stop: float = c.v * absf(c.v) / (2 * (QuarryData.CRANE.push + .1))
		t.main.world.test_input = {"move": way * (1 if left - stop > .02 else -1 if left - stop < -.02 else 0)}
		return absf(left) < .05 and absf(c.v) < .03, 1500)
	t.main.world.test_input = {}
	t.check(got, "you bring it over the mouth (%.2f of %.2f)" % [c.a, want])
	t.check(Quarry.tip().distance_to(Quarry.mark()) < QuarryData.CRANE.near * T, "the block hangs over it (%.0f away)" % Quarry.tip().distance_to(Quarry.mark()))
	Grip.let_go()
	Quarry.use("quarry:lever")
	await _until(func(): return Quarry.mouth("west") != "", 200)
	t.check(Quarry.mouth("west") == "whole", "and falls on it whole")
	# from the wrong place, and with the rope cut from below
	await _in({"state": "mouths"}, Vector2(46, 52))
	Quarry.hit(Quarry.w.crane.body, "steel", "lance", P.position)
	await _until(func(): return Quarry.mouth("west") != "", 200)
	t.check(Quarry.mouth("west") == "half", "cut loose where it hung, it breaks beside the mouth")


func _gust() -> void:
	await _in({"state": "mouths"}, Vector2(46, 44))
	await _quiet()
	var c: Dictionary = Quarry.w.crane
	var a: float = c.a
	Quarry.hit(c.body, "wind", "orb", Quarry.tip() + Vector2.from_angle(c.a).orthogonal() * -200)
	await t.step(60)
	t.check(c.a > a + .1, "wind from one side swings it that way (%.2f)" % (c.a - a))
	t.near(Quarry.w.crane.body.position.distance_to(Quarry.tip()), 0, 1, "and the block goes with it")


func _gallery() -> void:
	await _in({"state": "mouths"}, Vector2(75.3, 29))
	await _quiet()
	t.teleport(Quarry.outside())
	await t.step(2)
	t.check(Run.talk_to == "quarry:in", "before the north mouth you can go in (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(5)
	t.check(Run.zone.id == "burrow", "and you are in the gallery")
	t.check(Run.E.filter(func(e): return e.trouble == "").size() == 4, "with four creatures in it")
	safe = true
	await _quiet()
	t.teleport(Vector2(13, 12.5) * T)
	for i in 5:
		var p: Dictionary = Burrow.w.props[i]
		var gone: bool = await _until(func():
			if p.gone: return true
			Burrow.hit(p.e, "earth", "orb")
			return false, 10)
		t.check(gone, "prop %d gives" % i)
		# out past the next one before its stretch falls
		var to: float = p.to + 40
		var out: bool = await _until(func():
			var s := Burrow.along(P.position)
			if s >= to or Run.zone.id != "burrow": return true
			t.main.world.test_input = {"move": P.position.direction_to(Burrow.point(s + 60)), "run": true}
			return false, 400)
		t.main.world.test_input = {}
		t.check(out, "and you get out from under it (%d)" % i)
		if Run.zone.id != "burrow": break
		if i == 1:
			await t.step(120)
			t.check(p.down and not Run.zone.bad_step(P.position, 11), "its stretch comes down behind you")
			t.check(Run.zone.bad_step(p.c, 11), "and shuts the way")
	t.check(_d().north == "whole", "from the deepest to the first: whole (%s)" % _d().get("north", ""))
	await _until(func():
		t.main.world.test_input = {"move": Vector2.DOWN, "run": true}
		return Run.zone.id == "quarry", 300)
	t.main.world.test_input = {}
	await t.step(4)
	t.check(Run.zone.id == "quarry" and Quarry.mouth("north") == "whole", "outside, the mouth is shut")
	t.check(not Run.zone.bad_step(P.position, 11), "and you stand before it")


func _burrow_in(at: Vector2) -> void:
	await _in({"state": "mouths"}, at, null, "burrow")
	await _quiet()


func _wrong() -> void:
	await _burrow_in(Vector2(14.3, 32))
	for k in 2: Burrow.hit(Burrow.w.props[4].e, "steel", "orb")
	await t.step(2)
	t.check(_d().north == "half", "the first one first: the roof leaves a hollow")
	# caught inside
	await _burrow_in(Vector2(11, 14))
	P.hp = P.max
	for k in 2: Burrow.hit(Burrow.w.props[2].e, "steel", "orb")
	var out: bool = await _until(func(): return Run.zone.id == "quarry", 400)
	t.check(out and Quarry.mouth("north") == "half", "shut in behind the fall, you crawl out and it is half shut")
	t.check(P.hp > 0 and Run.mode == "play", "alive")


func _fire() -> void:
	await _burrow_in(Vector2(14.3, 30))
	Burrow.hit(Burrow.w.props[4].e, "fire", "orb")
	var all: bool = await _until(func(): return Burrow.w.props.all(func(p): return p.burn > 0), 200)
	t.check(all, "fire runs to the five of them")
	t.main.world.test_input = {"move": Vector2.DOWN, "run": true}
	var out: bool = await _until(func(): return Run.zone.id == "quarry", 300)
	t.main.world.test_input = {}
	t.check(out, "you run out")
	if not _d().get("north", "") in ["whole"]: print("      (north: %s)" % _d().get("north", ""))
	t.check(Quarry.mouth("north") == "whole", "and it burns down behind you")


func _asked() -> void:
	await _in()
	await _quiet()
	var s := _hear("dunstan")
	# (now and then he remembers how you cleared it before)
	t.check(s.text.ends_with(Quarry.T(QuarryWords.D_LEAD)), "with the road clear Dunstan wants to take you up")
	s = _hear("thora")
	t.check(s.text == Quarry.T(QuarryWords.T_FIRST) and _pick(s, QuarryWords.Q_WHY), "Thora tells you what they hold")
	s = _hear("thora")
	t.check(s.text == Quarry.T(QuarryWords.T_WHY) and _pick(s, QuarryWords.Q_DO), "and what the creatures want")
	t.check(Quarry.state() == "mouths" and Save.d.quests.mouths.state == "active", "you take it on")
	s = _hear("thora")
	t.check(s.text == Quarry.T(QuarryWords.T_HOW), "she tells you about the three")
	t.check(Quests.asks(Quests.def("mouths")).contains("0"), "the Journal says how many")
	for i in 3:
		_d().mouths[["east", "west", "north"][i]] = "whole"
		s = _hear("thora")
		t.check(s.text == Quarry.T(QuarryWords.T_READY if i == 2 else QuarryWords.T_LEFT[2 - i]), "with %d shut she says so" % (i + 1))
	t.check(_pick(s, QuarryWords.Q_ME) and _hear("thora").text == Quarry.T(QuarryWords.T_ME), "you can ask what to do")


func _road() -> void:
	await _in({}, Vector2(97.6, 128))
	await _quiet()
	var m := Mates.by("dunstan")
	t.check(m.position.distance_to(Vector2(4685, 6077)) < 60, "Dunstan waits by his cart (%s)" % [m.position / T])
	_pick(_hear("dunstan"), QuarryWords.Q_LEAD)
	t.check(Quarry.w.lead, "he goes ahead")
	safe = true
	await t.step(400)
	t.check(m.position.distance_to(P.position) < 420, "and waits for you if you stay (%d)" % m.position.distance_to(P.position))
	var ok: bool = await _until(func():
		var to: Vector2 = m.position
		t.main.world.test_input = {"move": P.position.direction_to(to)} if P.position.distance_to(to) > 110 else {}
		return not Quarry.w.lead, 3000)
	t.main.world.test_input = {}
	t.check(ok and m.position.distance_to(Quarry.sq(QuarryData.POSTS[1].dunstan)) < 60, "up to the barrier (%s)" % [m.position / T])
	t.check(_d().led, "once")


func _razed() -> void:
	await _in({}, Vector2(92.4, 104.6), {"state": "lost", "el": "earth", "fit": "bad", "at": 0.0, "razed": true})
	await _quiet()
	var s := _hear("thora")
	t.check(s.text == Quarry.T(QuarryWords.T_COLD) and s.options.size() == 1, "after dropping the hill on them, nobody asks you for anything")
	t.teleport(Vector2(110, 60) * T)
	Quarry.close("east", "whole")
	t.check(not _d().fetched, "one mouth, and nobody says a word")
	Quarry.close("west", "half")
	t.check(_d().fetched, "two, and they wonder")
	safe = true
	var j := Mates.by("jory")
	j.position = Vector2(107, 66) * T
	var came: bool = await _until(func(): return t.main.dialog.visible or Quarry.w.fetch < 0, 1200)
	t.check(came, "Jory comes to find you")
	s = _hear("jory")
	t.check(s.text == Quarry.T(QuarryWords.T_FETCH), "to ask why")
	t.check(_pick(s, QuarryWords.Q_MINE), "you tell him it was you")
	t.check(_hear("jory").text == Quarry.T(QuarryWords.J_FETCH_BYE), "he takes it back with him")
	s = _hear("thora")
	t.check(s.text == Quarry.T(QuarryWords.T_FETCHED), "and Thora talks to you")
	t.check(_pick(s, QuarryWords.Q_DO) and Quarry.state() == "mouths", "from there it goes on")


## The whole way down by itself: you walk beside the last cart and strike what comes near.
func _go_down(help := true, push := false, until := Callable()) -> bool:
	safe = true
	return await _until(func():
		if until.is_valid() and until.call(): return true
		if Run.mode == "dead": return true
		if not Quarry.marching(): return true
		var carts: Array = Quarry._alive()
		if carts.is_empty(): return false
		var c: Dictionary = carts[-1]
		var beside: Vector2 = c.m.position + Quarry.along(c.s).orthogonal() * 120
		t.main.world.test_input = {"move": P.position.direction_to(beside)} if P.position.distance_to(beside) > 40 else {}
		if help and Engine.get_physics_frames() % 30 == 0:
			for e in Run.E: if e.trouble == "" and e.hp > 0 and e.position.distance_to(P.position) < 420: Combat.deal(e, e.max * .3, Color.WHITE, false)
		return false, 12000)


func _march() -> void:
	await _in({"state": "mouths", "mouths": {"east": "whole", "west": "whole", "north": "whole"}}, Vector2(88, 101))
	t.check(_pick(_hear("thora"), QuarryWords.Q_GO), "you give the word")
	t.check(Quarry.marching() and Quarry.w.march.carts.size() == 3, "three carts set out")
	for i in 5:
		await t.step(40)
		print("      ", Quarry.w.march.phase, Quarry.w.march.carts.map(func(c): return [roundi(c.s), Quarry._danger(c.m)]), Mates.people().map(func(m): return [m.id, m.mind, (m.position / T).snapped(Vector2(.1, .1)), roundi(m.sp), m.to.size()]))
	t.check(Mates.people().filter(func(m): return m.mind == "push").size() >= 4, "with hands on them (%d)" % Mates.people().filter(func(m): return m.mind == "push").size())
	t.check(Quarry.absent("thora", Run.zone), "and nobody to chat with")
	# your turn with the last one
	var c: Dictionary = Quarry.w.march.carts[2]
	var th: Dictionary = Grip.things.filter(func(q): return q.has("cart"))[0]
	var way := Quarry.along(c.s)
	t.teleport(Grip._stand(th, way))
	await t.step(2)
	t.check(Run.talk_to == "grip", "the button takes the last cart (%s)" % Run.talk_to)
	await t.tap("interact")
	var s0: float = c.s
	await _until(func():
		t.main.world.test_input = {"move": Quarry.along(c.s)}
		return false, 200)
	t.main.world.test_input = {}
	t.check(c.s - s0 > 60, "you push it yourself (%.0f)" % (c.s - s0))
	Grip.let_go()


## The carts, set further on along their way.
func _on_the_way(s: float, quarry := {}) -> void:
	await _in({"state": "mouths", "mouths": {"east": "whole", "west": "whole", "north": "whole"}}.merged(quarry, true), Vector2(88, 101))
	Quarry.begin_march()
	if s > Quarry.w.march.crossing:      # (the wave is behind)
		Quarry.w.march.wave = {"t": 0.0}
		_d().first = true
		for m in Mates.people(): m.brave = 1
	for c in Quarry.w.march.carts:
		c.s = s - c.i * QuarryData.GAP
		c.m.position = Quarry.point(c.s)
		for k in 2:
			var who := Mates.by(c.crew[k])
			who.position = Quarry.point(c.s + (94 if k == 0 else -92))
	for id in ["thora", "jory"]: Mates.by(id).position = Quarry.point(s + 150) + Vector2(20, 0)
	t.teleport(Quarry.point(s - 300) + Vector2(-110, 0))
	await _quiet(false)


func _wave() -> void:
	await _on_the_way(0)
	await _on_the_way(Quarry.w.march.crossing - 120)
	var t0 := Run.time
	safe = true
	var began: bool = await _until(func(): return Quarry.w.march.phase == "wave", 400)
	t.check(began and not _d().first, "at the rails the ground shakes, and everybody lets go")
	var facing: bool = await _until(func(): return Quarry.w.march.wave.brute != null, 700)
	t.check(facing, "one of them stops before Berit")
	var stone: bool = await _until(func(): return _d().first, 500)
	t.check(stone, "Jory throws the first stone")
	await _until(func(): return Quarry.w.march.wave.shown, 300)
	t.check(Mates.people().all(func(m): return m.brave == 1), "and then everybody does, for good")
	var ok: bool = await _go_down(true, false, func(): return Quarry.w.march.phase == "go")
	print("      %.0f s, %d carts, %s" % [Run.time - t0, Quarry._alive().size(), Quarry._alive().map(func(c): return roundi(100 * c.m.hp / c.m.max))])
	t.check(ok and Quarry._alive().size() >= 1, "it passes")
	var back: bool = await _until(func(): return Mates.people().filter(func(m): return m.mind == "push").size() >= mini(3, 2 * Quarry._alive().size()), 600)
	t.check(back, "and they take the carts again (%s)" % [Mates.people().map(func(m): return m.mind)])


func _arrive() -> void:
	await _on_the_way(0)
	await _on_the_way(Quarry.w.long - 330)
	var ok: bool = await _go_down()
	t.main.world.test_input = {}
	t.check(ok and Quarry.state() == "held" and _d().carts == 3, "you get there with the three")
	await t.step(20)
	t.check(Quarry.w.gates.size() == 1, "the barrier is ten paces now")
	t.check(Save.d.quests.mouths.state == "ready", "Thora has something for you")
	var talks: bool = await _until(func(): return t.main.dialog.visible, 300)
	t.check(talks, "and she says it herself")
	t.check(_pick(_hear("thora"), Quarry.T(QuarryWords.Q_TAKE).format({"xp": Quests.def("mouths").xp})), "you take it")
	t.check(Save.d.quests.mouths.state == "done", "and it is done")


func _lost() -> void:
	await _in({"state": "mouths", "mouths": {"east": "half", "west": "half", "north": "half"}, "first": true}, Vector2(88, 101))
	Quarry.begin_march()
	await t.step(100)
	for c in Quarry.w.march.carts: Mates.hurt(c.m, 1e6, "earth", c.m.position + Vector2(9, 0))
	var back: bool = await _until(func(): return not Quarry.marching(), 400)
	t.check(back and Quarry.state() == "mouths" and _d().tries == 1, "without a cart everybody goes back up, for another day")
	t.check(_hear("thora").text == Quarry.T(QuarryWords.T_READY_AGAIN), "and Thora has worse ones ready")
	Quarry.begin_march()
	t.check(Quarry.w.march.carts[0].m.hp < Quarry.w.march.carts[0].m.max, "with less in them")
	Combat.hit_player(1e6, "earth", null, {"x": P.x + 9, "y": P.y})
	await t.step(200)
	var up: bool = await _until(func(): return Run.mode == "play", 300)
	print("      ", [Run.mode, Run.zone.id, Quarry.marching(), Quarry.state(), P.position / T])
	t.check(up and Run.zone.id == "quarry" and not Quarry.marching() and Quarry.state() == "mouths", "if you fall you wake behind the barrier, and it is still to do")


func _held() -> void:
	await _in({"state": "held", "carts": 2, "first": true, "mouths": {"east": "whole", "west": "half", "north": "whole"}}, Vector2(104.6, 36))
	Save.d.quests.mouths.state = "done"
	for m in Mates.people(): t.check(not Run.zone.bad_step(m.position, 11), "%s has room at the new line" % m.id)
	var g: Dictionary = Quarry.w.gates[0]
	t.teleport(g.c - g.n * 90)
	t.main.world.test_input = {"move": g.n}
	var ok: bool = await _until(func(): return (P.position - g.c).dot(g.n) > 60, 200)
	t.main.world.test_input = {}
	t.check(ok, "the gate at the ramp opens for you")
	var b: Dictionary = QuarryData.BARRIERS[2][0]
	for k in [0, -1]:
		var p := Quarry.sq(b.pts[k])
		t.check(Run.zone.bad_step(p, 20) or Heights.level(Run.zone, p + (p - Quarry.sq(b.pts[1 if k == 0 else 0])).normalized() * 26) != 1, "its end at %s touches rock" % [b.pts[k]])
	t.check(Run.E.filter(func(e): return e.trouble == "" and e.camp == "" and Heights.level(Run.zone, e.position) == 1).is_empty(), "nothing lives on the middle step")
	# (what comes next is all he talks about, so you have to ask him)
	for o in _hear("dunstan").options: if o.label == Quarry.T(DoorWords.Q_DOOR): o.fn.call()
	t.check(Run.dialog_next.get("text", "") == Quarry.T(QuarryWords.D_DOOR), "with two carts, Dunstan's door is in the barrier")
	Run.dialog_next = {}
	var seen := {}
	OpenDoor._d().state = "done"
	OpenDoor._d().end = "unseen"
	for i in 60: seen[_hear("dunstan").text] = true
	t.check(seen.has(Quarry.T(QuarryWords.D_DOOR)), "and he tells you himself once there is nothing else to talk about")


## The zone is as it was if you have nothing to do with them.
func _rest() -> void:
	await _in({}, Vector2(97.6, 128), null)
	t.check(Mates.by("dunstan") == null and Run.people.has("dunstan"), "with the road shut Dunstan is by his cart, as ever")
	t.check(Mates.people().size() == 7, "and the others are up there")
	t.check(_hear("dunstan").text != Quarry.T(QuarryWords.D_LEAD), "with something else on his mind")
	await _in({}, Vector2(92.4, 104.6), {"state": "lost", "el": "earth", "fit": "bad", "at": 0.0, "razed": false})
	t.check(_hear("thora").text == Quarry.T(QuarryWords.T_FIRST_LOST), "if you tried and failed, Thora says so")


var _n := 0
func _shot(name: String, at: Variant = null, wait := 30) -> void:
	if at != null: t.teleport(at * T)
	for i in wait:
		P.hp = P.max
		await t.step(1)
	await t.shot("mouths-%s.png" % name)


## The row's houses: barred, then open, with a bowl on the fire and Dunstan's door gone to the barrier.
func _row() -> void:
	await _in({"state": "mouths"}, Vector2(95.6, 137))
	await _quiet()
	var door := Settle.home_of("dunstan")
	t.check(door != null and Settle.doors.size() == 4, "four houses with a door (%d)" % Settle.doors.size())
	t.check(Settle.doors.all(func(d): return d.locked and d.say == QuarryWords.BARRED), "all barred")
	var held := {"state": "held", "carts": 2, "first": true, "mouths": {"east": "whole", "west": "half", "north": "whole"}}
	await _in(held, Vector2(95.6, 137))
	t.check(Settle.home_of("jory").locked, "and still so until Thora says")
	Save.d.quests.mouths.state = "done"
	QuarryHomes.doors()
	t.check(not Settle.home_of("jory").locked and not Settle.home_of("old").locked and not Settle.home_of("thora").locked, "then they aren't")
	door = Settle.home_of("dunstan")
	t.check(door.cloth and door.open and Settle.near_door(door.step()) == -1, "a blanket in Dunstan's, and nothing to open")
	# in through the blanket, walking
	t.teleport(door.step())
	var to := QuarryHomes.at("dunstan", [4.6, 3.5])
	t.main.world.test_input = {"move": (to - P.position).normalized()}
	var got: bool = await _until(func(): return P.position.distance_to(to) < 24, 160)
	t.main.world.test_input = {}
	t.check(got and QuarryHomes.inside(P.position) == "dunstan", "you walk in (%s)" % [P.position / T])
	for id in QuarryData.HOUSES:
		t.teleport(QuarryHomes.at(id, QuarryData.HOUSES[id].pot) + (QuarryHomes.at(id, [3, 2.4]) - QuarryHomes.at(id, QuarryData.HOUSES[id].pot)).normalized() * 50)
		await t.step(3)
		t.check(Run.talk_to == "quarry:pot:" + id, "the pot of %s is at hand (%s)" % [id, Run.talk_to])
		t.teleport(QuarryHomes.at(id, QuarryData.HOUSES[id].look) + (QuarryHomes.at(id, [3, 2.4]) - QuarryHomes.at(id, QuarryData.HOUSES[id].look)).normalized() * 50)
		await t.step(3)
		t.check(Run.talk_to == "quarry:look:" + id, "and what there is to look at (%s)" % Run.talk_to)
	t.tap("interact")
	await t.step(3)
	t.check(QuarryHomes.live._say.get("text", "").length() > 20, "it says what it is")
	var was: float = Save.d.rested
	QuarryHomes.use("quarry:pot:jory")
	t.near(Save.d.rested - was, QuarryData.BOWL, 1, "a bowl is worth a rest")
	QuarryHomes.use("quarry:pot:old")
	t.near(Save.d.rested - was, QuarryData.BOWL, 1, "but only one")


## Pictures of each thing, to look at (only when asked for): test/mouths-*.png.
func _look() -> void:
	await _in({}, Vector2(80, 102))
	await _quiet()
	await _shot("west", Vector2(80.6, 104.4))
	await _shot("ramp", Vector2(88.4, 100.6))
	await _shot("aila", Vector2(126, 76))
	var e := _foe("brute", Mates.by("roald").position + Vector2(150, 50))
	e.make_dummy()
	await _shot("fear", Vector2(83, 99.5))


func _look2() -> void:
	await _in({"state": "mouths", "wet": 3.0}, Vector2(113.6, 50.8))
	await _quiet()
	await _shot("east", Vector2(114.2, 49.2), 20)
	await _shot("crane", Vector2(44.6, 53.4), 20)
	await _shot("north", Vector2(75.4, 31), 20)
	await _in({"state": "mouths", "mouths": {"east": "whole", "west": "half", "north": "whole"}}, Vector2(113.6, 50.8))
	await _quiet()
	await _shot("east2", Vector2(114.2, 49.2), 20)
	await _shot("crane2", Vector2(44.6, 53.4), 20)
	await _shot("north2", Vector2(75.4, 31), 20)


## The crane from close: at the wheel, with the block over the mouth, and once it has fallen.
func _look6() -> void:
	await _in({"state": "mouths"}, Vector2(39.6, 47.0))
	await _quiet()
	for e in Run.E: if e.trouble == "": e.hp = 0
	var c: Dictionary = Quarry.w.crane
	var th: Dictionary = Grip.things.filter(func(q): return q.has("crane"))[0]
	var way := Vector2.ZERO
	for q in Grip.four_sides(): if not Run.zone.bad_step(Grip._stand(th, q), 13): way = q
	await _shot("wheel", Grip._stand(th, way) / T, 8)
	await t.tap("interact")
	c.a = (Quarry.mark() - c.foot).angle()
	await _shot("over", null, 20)
	Quarry.use("quarry:lever")
	await _shot("falling", null, 12)
	await _shot("fallen", null, 60)


func _look3() -> void:
	await _burrow_in(Vector2(12, 14))
	await _shot("gallery", Vector2(11.6, 16), 20)
	for k in 2: Burrow.hit(Burrow.w.props[0].e, "earth", "orb")
	await _shot("gallery2", null, 80)
	for k in 2: Burrow.hit(Burrow.w.props[1].e, "earth", "orb")
	await _shot("gallery3", Vector2(10.4, 22), 180)
	Burrow.hit(Burrow.w.props[3].e, "fire", "orb")
	await _shot("gallery4", Vector2(14.6, 27.5), 110)


func _look4() -> void:
	await _on_the_way(0)
	await _shot("march1", Vector2(89.6, 103), 60)
	await _on_the_way(Quarry.w.march.crossing - 60)
	safe = true
	t.teleport(Vector2(106.4, 66) * T)
	await _until(func(): return Quarry.w.march.phase == "wave" and Quarry.w.march.wave.scene > 3.4, 1500)
	await _shot("wave1", null, 1)
	await _until(func(): return Quarry.w.march.wave.scene > 6.2, 400)
	await _shot("wave2", null, 1)
	await _until(func(): return Quarry.w.march.wave.scene > 9.5, 400)
	await _shot("wave3", null, 1)
	await _until(func(): return Quarry.w.march.wave.next >= 2, 900)
	await _shot("wave4", null, 150)
	await _in({"state": "held", "carts": 1, "first": true, "mouths": {"east": "whole", "west": "half", "north": "whole"}}, Vector2(104.6, 36))
	await _shot("held", Vector2(104, 36.6), 60)


func _look5() -> void:
	var held := {"state": "held", "carts": 2, "first": true, "mouths": {"east": "whole", "west": "half", "north": "whole"}}
	await _in(held, Vector2(95.6, 137))
	Save.d.quests.mouths.state = "done"
	QuarryHomes.doors()
	await _shot("row", Vector2(97.2, 141.6), 40)
	await _shot("row2", Vector2(104, 149), 40)
	for id in ["dunstan", "old", "thora", "jory"]: await _shot("in-" + id, QuarryHomes.at(id, [4.6, 2.6] if id != "jory" else [3.4, 1.4]) / T, 40)

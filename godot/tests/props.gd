extends RefCounted
## "Props" (v0.165), part by part. node tools/godot/test.mjs props [places | ask | pour | hands | lake | cut | alone | knock | ledge | ends | look | ledgelook | lakelook] [es]

const PARTS := ["places", "ask", "pour", "hands", "lake", "cut", "alone", "knock", "ledge", "ends", "look", "ledgelook", "lakelook"]
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "rime", Vector2(108, 63) * 48, {})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _go(what: String, how := "alive", foes := false) -> void:
	Run.dialog_next = {}
	Props.rehearse(t.main.world, what, how)
	for e in Run.E.duplicate(): if e.trouble == "": e.position = Vector2(9000, 300)
	await t.step(20)
	if not foes and Props.on(): for b in Props.w.box.values(): b.came = 99


func _say(id: String) -> Dictionary: return Quests.talk(id, func(): pass, func(): pass)
func _pick(d: Dictionary, q: String) -> Dictionary:
	for o in d.options: if o.label.begins_with(t.main.tr(q).split("{")[0]):
		o.fn.call()
		var n := Run.dialog_next
		Run.dialog_next = {}
		return n
	t.check(false, "no «%s» in %s" % [q, d.options.map(func(o): return o.label)])
	return {}
func _on(d: Dictionary, n: int) -> Dictionary:
	for i in n: d = _pick(d, d.options[0].label)
	return d
func _beat() -> void:
	Pulse.w.t = PulseData.EVERY - .02
	await t.step(90)


func _places() -> void:
	await _go("street")
	var z: Zone = Run.zone
	var Q := {"leif": PropsData.LEIF_AT, "leif in the cut": PropsData.LEIF_CUT, "ragna": PropsData.RAGNA_AT, "ragna in the cut": PropsData.RAGNA_CUT, "eskil": PropsData.ESKIL}
	for id in PropsData.ROW: Q[id] = PropsData.ROW[id]
	for id in PropsData.UP: Q[id + " up"] = PropsData.UP[id]
	for id in PropsData.FROM: for q in PropsData.FROM[id]: Q["from %s %s" % [id, q]] = q
	for k in Q: t.check(not z.bad_step(Props.sq(Q[k]), 13), "%s can stand at %s" % [k, Q[k]])
	for id in PropsData.UP: t.check(Heights.level(z, Props.sq(PropsData.UP[id])) == 2, "%s is on the ledge (%s)" % [id, Heights.level(z, Props.sq(PropsData.UP[id]))])
	for q in PropsData.BLOCKS + [PropsData.BLOCK_NEAR]: t.check(not z.bad_step(Props.sq(q), 24) or Props.w.blocks.any(func(k): return k.p == Props.sq(q)), "a block fits at %s" % [q])
	if OS.get_environment("FREE") != "":
		for y in range(3, 17):
			var row := ""
			for x in range(78, 100): row += "#" if z.bad_step(Props.sq([x + .5, y + .5]), 20) else str(Heights.level(z, Props.sq([x + .5, y + .5])))
			print("   y%d  %s" % [y, row])
	# round each box there is a way past
	for q in [[88.0, 63.2], [85.0, 61.8], [89.4, 88.0], [86.8, 86.4], [86.8, 89.8], [81.6, 34.4], [78.4, 32.7], [76.7, 32.7]]: t.check(not z.bad_step(Props.sq(q), 15), "you can stand at %s" % [q])
	t.check(Missing.near(Props.sq([77.4, 32.8])) == "" and Drop._by_wall(Props.sq([87, 61])), "the wall can still be looked at")


func _ask() -> void:
	await _go("call")
	t.check(Props.calls() and Props.home("leif") != null, "Leif calls")
	var d := _on(_say("leif"), 6)
	_pick(d, PropsWords.Q_GO)
	t.check(Props.state() == "told" and Save.d.quests.props.state == "active" and Props.now().length() > 20 and Props.notes().size() >= 4, "it begins: %s" % Props.now())
	t.check(Props.w.box.size() == 3 and Props.w.blocks.size() == 1, "three boxes, one block left with Ragna here")
	for id in ["leif", "ilse", "gro", "anders", "sunniva", "eskil", "ragna"]: t.check(_say(id).text != "", "%s: %s" % [id, _say(id).text.left(60)])
	await _go("call")
	Save.d.missing.state = "push"
	t.check(not Props.calls(), "not before the missing one is settled")


func _pour() -> void:
	await _go("street")
	var b: Dictionary = Props.w.box.street
	Combat.hit_enemy(b.e, 10, "water", {}, {"form": "orb"})
	t.check(absf(b.water - .22) < .02, "an orb of water: %.2f" % b.water)
	Props.hit(b.e, "sand", "orb")
	Props.hit(b.e, "wind", "orb")
	t.check(b.water < .3, "sand and wind do nothing")
	await _beat()
	t.check(Props._d().ice.street > .2 and b.water < .05 and not Props.stands("street"), "what there was has frozen: %.2f" % Props._d().ice.street)
	for i in 5:
		b.at = -9.0
		Props.hit(b.e, "water", "orb")
	b.at = -9.0
	Props.hit(b.e, "fire", "orb")
	b.at = -9.0
	Props.hit(b.e, "frost", "orb")
	t.check(not Props.stands("street") or b.water == 0, "frost freezes it at once: %.2f" % Props._d().ice.street)
	Run.P.position = Props.sq([87.8, 63.2])
	print("   ice %.2f water %.2f" % [Props._d().ice.street, b.water])
	t.check(Props.answers("water", "create").get("id", "") == "street" and Props.answers("sand", "create").is_empty(), "the book fills it, with water")
	for i in 3: Props.conjure("water", "create", "street")
	t.check(Props.answers("frost", "create").get("id", "") == "street", "and freezes it")
	Props.conjure("frost", "create", "street")
	t.check(Props.stands("street") and b.e == null and Props.count() == 1, "it stands")
	Props.rehearse(t.main.world, "street")
	await t.step(20)
	t.check(not Props.stands("street"), "from the beginning")


func _hands() -> void:
	await _go("street")
	Run.P.position = Props.sq([89.4, 65.6])
	await t.step(500)
	t.check(Props.crew().size() == 4, "the four are at the buckets (%d)" % Props.crew().size())
	Pulse.w.t = .1
	Props.w.box.street.water = 0.0
	Props._d().ice.street = 0.0
	var secs := 0.0
	while Pulse.w.t < 29.5 and Props.w.box.street.water < .999:
		await t.step(30)
		secs += .5
	print("   full in %.0f s, %.2f" % [secs, Props.w.box.street.water])
	t.check(Props.w.box.street.water >= .99, "they fill it between two beats, if nobody bothers them")
	Props.go_up("gro")
	t.check(Props.crew().size() == 3, "whoever goes up isn't there to help")


func _lake() -> void:
	await _go("lake")
	var b: Dictionary = Props.w.box.lake
	Run.P.position = Props.sq([89.0, 88.0])
	await t.step(10)
	t.check(Run.talk_to == "props:strike", "the bar (%s)" % Run.talk_to)
	var n := 0
	while b.hole < 1 and n < 20:
		await t.tap("interact")
		await t.step(26)
		n += 1
	t.check(b.hole >= 1 and n <= 9, "opened in %d blows" % n)
	Pulse.w.t = 1.0
	await t.step(600)
	t.check(b.water > .97, "it comes up by itself (%.2f)" % b.water)
	await _beat()
	t.check(Props.stands("lake"), "and it freezes")
	await _go("lake")
	b = Props.w.box.lake
	var holes: int = Pulse.w.holes.size()
	Props.hit(b.e, "fire", "orb")
	b.at = -9.0
	Props.hit(b.e, "fire", "orb")
	Pulse.lands(b.p, "fire")
	t.check(b.hole >= 1 and Pulse.w.holes.size() == holes, "two orbs of fire, and no other hole under it")


func _cut() -> void:
	await _go("cut", "alive", false)
	t.check(Props._d().seated == 2 and Props.ragna(), "two blocks are in")
	Props.hit(Props.w.box.cut.e, "water", "orb")
	t.check(Props.w.box.cut.water == 0, "water runs out while it is open")
	await _push_all(20)
	Pulse.w.t = 1.0
	await t.step(1560)
	t.check(Props.w.box.cut.water > .9 or Props.stands("cut"), "Ragna sees to the water (%.2f)" % Props.w.box.cut.water)
	await _beat()
	t.check(Props.stands("cut"), "it stands")


## Push them in with your own hands: down to the lane, and along it.
func _push_all(most: int) -> void:
	var from := Run.time
	while not Props.w.blocks.is_empty() and most > 0:
		most -= 1
		var k: Dictionary = Props.w.blocks[0]
		var m := Props.sq(PropsData.MOUTH)
		# (round Ragna's own block, that lies in the way)
		var via: Array = [Vector2(83.4 * 48, k.p.y)] if k.p.x > 84.0 * 48 and absf(k.p.y - 34.4 * 48) > 60 else []
		if k.p.x > 84 * 48 and k.p.y > 35.6 * 48 : via = [Vector2(83.6 * 48, k.p.y)]
		via += [Vector2(83.0 * 48, m.y), m]
		for to in via:
			var guard := 0
			while Props.w.blocks.has(k) and k.p.distance_to(to) > 14 and guard < 40:
				guard += 1
				var d: Vector2 = to - k.p
				var side := Vector2(signf(d.x), 0) if absf(d.x) > 10 else Vector2(0, signf(d.y))
				Run.P.position = Grip._stand(k.thing, side)
				await t.step(3)
				if not Grip.pushing(): await t.tap("interact")
				if not Grip.pushing(): continue
				t.main.world.test_input = {"move": side}
				for i in 200:
					await t.step(2)
					if not Grip.pushing() or absf((to - k.p).dot(side)) < 6: break
				t.main.world.test_input = {}
				if Grip.pushing(): await t.tap("interact")
				await t.step(3)
			if not Props.w.blocks.has(k): break
	print("   %.0f s pushing" % (Run.time - from))
	t.check(Props._d().seated == 3 and Props.w.blocks.is_empty(), "the three are in (%d, left at %s)" % [Props._d().seated, Props.w.blocks.map(func(k): return k.p / 48)])


func _alone() -> void:
	await _go("cut", "late")
	t.check(Props._d().seated == 0 and Props.w.blocks.size() == 3 and not Props.ragna(), "without her, three to push")
	await _push_all(12)
	await t.step(900)
	t.check(Run.people.leif.at.distance_to(Props.sq(PropsData.LEIF_CUT)) < 20, "Leif comes (%s)" % (Run.people.leif.at / 48))
	t.check(Props.w.box.cut.water > 0 or Props._d().ice.cut > 0, "and sees to the water")
	await t.shot("props-cut-alone.png")


func _knock() -> void:
	await _go("street", "alive", true)
	Run.P.position = Props.sq([93.0, 66.4])
	var b: Dictionary = Props.w.box.street
	Pulse.w.t = .5
	b.water = .95
	var low := 1.0
	var most := 0
	for i in 110:
		Run.P.hp = Run.P.max
		await t.step(12)
		if Pulse.w.t < 28: low = minf(low, b.water)
		most = maxi(most, Props._mine("street").size())
		if i == 60: await t.shot("props-knock.png")
	print("   down to %.2f, %d at once, %d in all, clock %.1f" % [low, most, b.came, Pulse.w.t])
	t.check(b.came >= 2 and most <= PropsData.MOST, "they come")
	t.check(low < .8 and Props._d().trod, "and knock the water out if you let them")
	b.water = maxf(b.water, .3)
	for e in Props._mine("street"): e.position = Props._gap(b, e.position) + Vector2(36, 0)
	await t.step(4)
	Pulse.w.t = PulseData.EVERY - .02
	var held := false
	for i in 45:
		await t.step(2)
		held = held or Props._mine("street").any(func(e): return e.frozen > 0)
	t.check(held, "the beat catches them with their feet in it")





func _ledge() -> void:
	for how in ["alive", "dead", "late", "sold", "let"]:
		await _go("street", how)
		for id in PropsData.ASKED:
			var d := _pick(_say(id), PropsWords.Q_UP)
			if how == "let" and id == "sunniva":
				t.check(d.text == t.main.tr(PropsWords.S_LET) and Props._d().no.has(id), "she won't be told by you")
				continue
			t.check(d.options.size() == 2, "%s, %s: %s" % [how, id, d.text.left(50)])
			_pick(d, d.options[0].label)
			t.check(Props._d().no.has(id) and not Props._d().up.has(id), "the wrong word, and they stay")
			d = _pick(_say(id), PropsWords.Q_UP)
			_pick(d, d.options[1].label)
			t.check(Props._d().up.has(id) and not Props._d().no.has(id), "the right one, and they go")
		t.check(Props.all_up() == (how != "let"), "all up, %s" % how)
		Run.P.position = Props.sq([150, 64])
		await t.step(20)
		t.check(Props.w.there.has("gro") and Run.people.gro.at.distance_to(Props.sq(PropsData.UP.gro)) < 60, "there, while you were away")
		for id in ["ilse", "gro", "anders"]: t.check(_say(id).text != "", "%s: %s" % [id, _say(id).text.left(50)])
	await _go("up")
	for id in PropsData.UP: if not ZoneMarks.away(id): t.check(Props.w.there.has(id) and _say(id).text != "", "%s up there: %s" % [id, _say(id).text.left(50)])
	var e := _pick(_say("eskil"), PropsWords.Q_UP_ESKIL)
	t.check(e.options.size() == 2 and Props.home("eskil") == Props.sq(PropsData.ESKIL), "Eskil doesn't go: %s" % e.text.left(50))


func _ends() -> void:
	for q in [[["street", "lake", "cut"], "whole", 40], [["street", "cut"], "part", 25], [["lake"], "part", 25]]:
		await _go("street")
		await t.step(60)
		Purse._d().paid.erase("props")
		var had := Purse.coins()
		for id in q[0]:
			Props.w.box[id].water = 1.0
			Props.freeze(id)
		var d: Dictionary
		if q[1] == "whole":
			t.check(Props.state() == "set", "all three: he calls you")
			d = _on(_say("leif"), 3)
		else:
			d = _pick(_pick(_say("leif"), PropsWords.Q_ENOUGH), PropsWords.Q_SURE)
			d = _on(d, 2)
		_pick(d, PropsWords.Q_TAKE)
		await t.step(60)
		t.check(Props.state() == "done" and Props.end() == q[1] and Purse.coins() - had == q[2], "%s: paid %d" % [Props.end(), Purse.coins() - had])
		for id in ["leif", "ilse", "gro", "anders", "sunniva", "eskil", "ragna"]: t.check(_say(id).text != "", "%s: %s" % [id, _say(id).text.left(50)])
		t.check(Props.now() != "", Props.now())
	# one that was left can still be filled
	Props.w.box.street.water = 1.0
	Props.freeze("street")
	Props.w.box.cut.water = 1.0
	Props.freeze("cut")
	t.check(Props.end() == "whole" and Props.state() == "done", "and later on, the rest")


func _shot(what: String, at: Array, file: String, f := Callable(), wait := 30) -> void:
	await _go(what)
	Run.P.position = Props.sq(at)
	if f.is_valid(): f.call()
	await t.step(wait)
	await t.shot(file)


func _look() -> void:
	await _shot("street", [89.6, 65.4], "props-street.png", func(): Pulse.w.t = 3.0, 420)
	await _shot("street", [89.6, 65.4], "props-street-ice.png", func():
		Props._d().ice.street = .5
		Props.w.box.street.water = .3)
	await _shot("done", [89.6, 65.4], "props-street-done.png")
	await _shot("cut", [84.6, 32.4], "props-cut.png")
	await _shot("done", [83.4, 33.4], "props-cut-done.png")


func _lakelook() -> void:
	await _shot("lake", [90.4, 88.4], "props-lake.png")
	await _shot("lake", [90.4, 88.4], "props-lake-open.png", func():
		Props.w.box.lake.hole = 1.0
		Props.w.box.lake.water = .5)
	await _shot("done", [90.4, 88.4], "props-lake-done.png")


func _ledgelook() -> void: await _shot("up", [90.6, 15.0], "props-ledge.png")

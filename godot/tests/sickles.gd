extends RefCounted
## The three sickles (v0.180), played whole, once per ending.
## node tools/godot/test.mjs sickles [trail | healed | dead | jar | tended | looks | book] [es]

const PARTS := ["trail", "healed", "dead", "jar", "tended", "looks", "book"]
var t
var _n := 0


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	await t.from_save("mid", "capgate", Vector2(2025, 3560), {"night_hint": true})
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _go(what: String) -> void:
	Adventurers.rehearse(t.main.world, what)
	await t.step(20)
	Run.fade = 0.0
	Run.banner.t = 0.0
	if what != "tended": Run.P.hp = Run.P.max


func _move(way: Vector2) -> void:
	t.main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + (way if way != Vector2.ZERO else Vector2.RIGHT) * 100, "run": false, "dash": false}
	await t.step(1)
	t.main.world.test_input = {}
	if OS.get_environment("FILM") != "" and Engine.get_process_frames() % 2 == 0:
		_n += 1
		await t.shot("vivo/%s/f%04d.png" % [OS.get_environment("FILM"), _n])


func _walk(to: Vector2, most := 700, near := 10.0) -> bool:
	var P: Player = t.player()
	for i in most:
		if P.position.distance_to(to) < near: break
		P.hp = P.max
		await _move(P.position.direction_to(to))
	return P.position.distance_to(to) < near + 4


func _until(what: Callable, most := 900) -> bool:
	for i in most:
		if what.call(): return true
		await _move(Vector2.ZERO)
	return what.call()


func _shot(n: String) -> void: if OS.get_environment("FILM") == "": await t.shot(n)


func _pick(box: Dictionary, label: String) -> bool:
	for o in box.get("options", []): if o.label == TranslationServer.translate(label):
		o.fn.call()
		return true
	print("      no \"%s\" in %s" % [label, box.get("options", []).map(func(o): return o.label)])
	return false


func _trail() -> void:
	await _go("sickles")
	var P: Player = t.player()
	var S: Array = HuntData.HUNTS.sickles.signs
	t.check(Hunts.on() and Sickles.on(), "the paper sends you to the Galecrag")
	for i in S.size():
		var p := Hunts.sq(S[i])
		P.position = Adventurers._free(p + Vector2(0, 40), 14) if i < 3 else p
		await t.step(30)
		t.check(Run.talk_to == "adv:sign-%d" % i, "sign %d is there to look at (%s)" % [i, Run.talk_to])
		Hunts.sign_text(i)
		await _shot("sickles-sign%d.png" % i)
	t.check(Hunts.notes().size() >= 5, "and all five are noted")
	# in by the door, on foot
	P.position = Sickles.hut([4.2, .5])
	t.check(await _walk(Sickles.hut([1.2, .5]), 300), "the hut's door lets you in")
	print("      at %s of the hut" % ((P.position - Sickles.hut([0, 0])).rotated(-SickleData.TURN) / 48))
	await _shot("sickles-door.png")
	await t.step(20)
	t.check(Sickles.w.roof < .1, "and its roof goes")
	await _walk(Sickles.hut([1.2, -3]), 90)
	t.check(Sickles.hut([1.2, -3]).distance_to(P.position) > 60, "but its walls don't")
	t.check(Sickles.asks("dagny", {"name": "x", "role": "", "c": "#fff"}, func(): pass, func(): pass).size() == 2, "La Calma can be asked about her")
	P.position = Sickles.sq(SickleData.FIRE)
	for i in 400: await _move(Vector2.ZERO)
	t.check(Sickles.w.state == "", "by day nobody comes")


func _healed() -> void:
	await _go("three")
	var P: Player = t.player()
	t.check(await _until(func(): return Sickles.w.state == "come", 400), "they come to whoever waits")
	await _until(func(): return Sickles.w.s > 1.7)
	await _shot("sickles-come.png")
	await _until(func(): return Sickles.w.state == "trip")
	await _until(func(): return Sickles.one("pull").act.do == "shove" and Sickles.one("pull").act.t > .6)
	await _shot("sickles-trip.png")
	t.check(await _until(func(): return Sickles.w.state == "cut"), "one trips you")
	t.check(P.hp < P.max - 1 and P.hp > P.max - 12, "for %.1f" % (P.max - P.hp))
	var was := P.hp
	await _until(func(): return Sickles.one("cut").act.do == "cut" and Sickles.one("cut").act.t > 1.03)
	await _shot("sickles-cut.png")
	t.check(await _until(func(): return Sickles.w.state == "heal"), "another cuts you")
	t.check(was - P.hp > 10 and was - P.hp < 40, "for %.1f" % (was - P.hp))
	await _until(func(): return Sickles.one("jar").act.do == "heal" and Sickles.one("jar").act.t > 1.2)
	await _shot("sickles-heal.png")
	t.check(await _until(func(): return Sickles.w.state == "stay"), "and the last heals you")
	t.check(P.hp > P.max - 2, "of all of it (%.1f of %.1f)" % [P.hp, P.max])
	for i in 60: await _move(Vector2.ZERO)
	await _shot("sickles-stay.png")
	t.check(Run.talk_to == "adv:three", "you can speak to them (%s)" % Run.talk_to)
	Adventurers._d().hut = [4]
	var close := func(): pass
	Run.dialog_next = {}
	var box: Dictionary = AdventurerTalk.talk("adv:three", close, close)
	for q in [SickleWords.Q_WHY, SickleWords.Q_HERS, SickleWords.Q_HURT, SickleWords.GO]:
		t.check(_pick(box, q), "\"%s\"" % q)
		box = Run.dialog_next
	t.check(Hunts.end("sickles") == "alive" and Adventurers.mine("sickles").state == "back", "and they stop")
	for i in 30: await _move(Vector2.ZERO)
	await _shot("sickles-go.png")
	await _until(func(): return Sickles.w.state == "", 300)
	t.check(Sickles.w.they.is_empty(), "they are gone")


## Struck at once, they fight; each does its own.
func _dead() -> void:
	await _go("three")
	var P: Player = t.player()
	await _until(func(): return Sickles.w.state == "trip", 700)
	Combat.hit_enemy(Sickles.one("jar"), 3, "earth", Rules.mods_for("earth", "orb"), {"form": "orb"})
	t.check(Sickles.w.state == "fight", "a blow, and it is a fight")
	print("      life: %.0f each" % Sickles.one("cut").max)
	var trips := 0
	var cuts := 0
	var mends := 0
	var c := Sickles.one("cut")
	c.hp *= .4
	var last := c.hp
	var did := {}
	var least := P.max
	for i in 1500:
		await _move(Vector2.ZERO)
		least = minf(least, P.hp)
		P.hp = P.max
		for e: Enemy in Sickles.they():
			if e.act.do != did.get(e, ""):
				if e.act.do == "shove": trips += 1
				if e.act.do == "cut": cuts += 1
			did[e] = e.act.do
		if c.hp > last + 1:
			mends += 1
			if mends == 1: await _shot("sickles-mend.png")
		last = c.hp
		if i == 500: await _shot("sickles-fight.png")
	print("      in 25 s: trips %d, cuts %d, mends %d; the hardest blow %.1f" % [trips, cuts, mends, P.max - least])
	t.check(trips >= 3 and cuts >= 3 and mends >= 2, "each does its own")
	# caught healing
	c.hp = c.max * .3
	Sickles.one("jar").act.tend = 0.0
	var seen := await _until(func(): return Sickles.one("jar").act.do == "heal" and Sickles.one("jar").act.t > .3 and Sickles.one("jar").act.t < .8)
	print("      caught: %s, %s, %.2f, hp %.2f" % [seen, Sickles.one("jar").act.do, Sickles.one("jar").act.t, c.hp / c.max])
	Combat.hit_enemy(Sickles.one("jar"), 3, "earth", Rules.mods_for("earth", "orb"), {"form": "orb"})
	t.check(Sickles.one("jar").act.do == "", "a blow stops her healing")
	for k in ["pull", "cut"]: Combat.deal(Sickles.one(k), 9999, Color.WHITE, true)
	for i in 240: await _move(Vector2.ZERO)
	await _shot("sickles-alone.png")
	t.check(Adventurers.active("sickles") and Sickles.they().size() == 1, "the last one goes from one to the other")
	Combat.deal(Sickles.one("jar"), 9999, Color.WHITE, true)
	await t.step(5)
	t.check(Hunts.end("sickles") == "dead" and Adventurers.mine("sickles").state == "back", "and with her it is over")
	t.check(Bestiary.rec("sickles").get("done", false), "their page is whole")


func _jar() -> void:
	await _go("three")
	await _until(func(): return Sickles.w.state == "trip", 700)
	var j := Sickles.one("jar")
	Combat.hit_enemy(j, 3, "wind", Rules.mods_for("wind", "orb"), {"form": "orb"})
	t.check(not Sickles.w.jar.is_empty() and j.act.off > 7, "wind takes her jar")
	for i in 25: await _move(Vector2.ZERO)
	await _shot("sickles-jar.png")
	t.check(await _until(func(): return Sickles.w.jar.is_empty(), 500), "and she goes after it")
	# run from it, and what you had killed stays dead
	Combat.deal(Sickles.one("pull"), 9999, Color.WHITE, true)
	await t.step(3)
	Run.P.position = Sickles.sq([100, 194])
	t.check(await _until(func(): return Sickles.w.state == "", 500), "leave, and they go")
	Sickles.w.again = 0.0
	Run.fight = 0.0
	Run.P.position = Sickles.sq(SickleData.FIRE)
	Run.P.hp = Run.P.max
	t.check(await _until(func(): return Sickles.w.state == "fight", 1100), "come back, and it goes on")
	t.check(Sickles.they().size() == 2, "with those that are left (%d)" % Sickles.they().size())


func _tended() -> void:
	await _go("tended")
	var P: Player = t.player()
	var had := P.hp / P.max
	t.check(await _until(func(): return Sickles.w.state == "heal", 700), "hurt, at night, they come (%.2f)" % had)
	await _until(func(): return Sickles.w.s > 1.3)
	await _shot("sickles-tended.png")
	t.check(P.hp / P.max > had + .4, "and heal you (%.2f)" % (P.hp / P.max))
	await _until(func(): return Sickles.w.state == "", 400)
	P.hp = P.max * .3
	for i in 300:
		await _move(Vector2.ZERO)
	t.check(Sickles.w.state == "", "once a night")
	P.position = Sickles.hut([1.0, .6])
	await t.step(40)
	await _shot("sickles-hut-after.png")


## The board, the journal, the book.
func _looks() -> void:
	await _go("three")
	for id in ["windweasel", "nightjar", "sickles"]:
		Bestiary.complete(id)
		var said := Bestiary.names_of(Bestiary.lessons(id))
		print("      %s teaches %s" % [id, said])
	t.check(Bestiary.lessons("windweasel") == ["wind", "orbit"] and Bestiary.lessons("frostworm") == ["frost", "lance"] and Bestiary.lessons("nightjar") == ["wind", "nova"], "each teaches its own")
	for id in ["windweasel", "nightjar", "sickles"]: t.check(Bestiary.natives("crag").has(id), "%s is in the Galecrag's pages" % id)
	t.check(Adventurers.step("sickles") == HuntWords.SHORT.sickles, "the journal says where")
	# its paper: only once you wear the C, and then it hangs there
	Adventurers.rehearse(t.main.world, "board")
	await t.step(10)
	t.check(not Adventurers.above().has("sickles"), "without the C its paper isn't up")
	Adventurers.rehearse(t.main.world, "high")
	await t.step(10)
	Adventurers._d().day = -1
	Adventurers.deal()
	t.check(Adventurers.above().has("sickles") and Adventurers.bars("sickles") == "", "with it, it is, and yours to take (%s)" % [Adventurers.above()])
	Run.front_now = "board"
	await t.step(50)
	var f = t.main.front.scene
	f.at = "sickles"
	f.big = "sickles"
	f._near = 0.0
	await t.step(30)
	await t.shot("sickles-paper.png")
	Run.front_now = ""
	await t.step(20)


## The three pages of the Galecrag's nights, and the talk, in Spanish.
func _book() -> void:
	TranslationServer.set_locale("es")
	for id in ["windweasel", "nightjar", "sickles"]:
		Bestiary._open(id, "crag").merge({"seen": 20, "beat": 25, "new": false}, true)
		Bestiary.complete(id)
	t.main.book.open_section("journal", "beasts")
	await t.step(25)
	for id in ["windweasel", "nightjar", "sickles"]:
		var b = t.main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == "beast:" + id)
		t.check(b.size() == 1, "%s has its card" % id)
		if b.is_empty(): continue
		b[0].pressed.emit()
		await t.step(20)
		await t.shot("sickles-page-%s.png" % id)

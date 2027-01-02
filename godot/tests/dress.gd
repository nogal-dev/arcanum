extends RefCounted
## The second look of the common creatures, and their portraits (v0.212).
## node tools/godot/test.mjs dress [pairs | attacks0 to attacks3 | known | book | caged | drop] [es]

const PARTS := ["pairs", "attacks0", "attacks1", "attacks2", "attacks3", "known", "book", "caged", "drop"]
const AT := Vector2(1500, 9250)
var t


func run(runner) -> void:
	t = runner
	TranslationServer.set_locale("es" if OS.get_cmdline_user_args().has("es") else "en")
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for p in PARTS:
		if only.is_empty() or only.has(p):
			print("   -- %s" % p)
			await call("_" + p)


func _clean() -> void:
	await t.from_save("mid", "crag", AT)
	await t.step(8)
	for e: Enemy in Run.E.duplicate():
		Run.E.erase(e)
		e.queue_free()
	Run.fade = 0.0
	Run.banner.t = 0.0
	Run.quiet = true
	t.main.hud.visible = false


func _born(id: String, p: Vector2, n: int) -> Enemy:
	Dress.only = n
	var e: Enemy = t.main.world.add_creature(Enemy.make(id, p, 1))
	Dress.only = 0
	return e


## Each beside its other one.
func _pairs() -> void:
	await _clean()
	var P: Player = t.player()
	for lot in 2:
		for e: Enemy in Run.E.duplicate():
			Run.E.erase(e)
			e.queue_free()
		for i in 10:
			var id: String = Dress.TWO[lot * 10 + i]
			for n in 2:
				var e := _born(id, P.position + Vector2((i % 5 - 2) * 150 + n * 62 - 31, (-120 if i < 5 else 110)), n).make_dummy()
				e.rotation_face = -PI / 2
				t.check(e.dress == ["", "_b"][n], "%s %d has its look" % [id, n])
		await t.step(12)
		for e: Enemy in Run.E: t.check(not e.hits.is_empty(), "%s%s is hit in its own shape (%d)" % [e.def.id, e.dress, e.hits.size()])
		await t.shot("dress-pairs%d.png" % lot)


## Attacking with the second look, each in turn: nothing of theirs breaks.
func _attacks0() -> void: await _five(0)
func _attacks1() -> void: await _five(5)
func _attacks2() -> void: await _five(10)
func _attacks3() -> void: await _five(15)
func _five(from: int) -> void:
	await _clean()
	var P: Player = t.player()
	for id in Dress.TWO.slice(from, from + 5):
		var e := _born(id, P.position + Vector2(120, -30), 1)
		e.aggro = true
		var lost := 0.0
		for i in 420:
			var was := P.hp
			await t.step(1)
			lost += maxf(0, was - P.hp)
			P.hp = P.max
			if i == 210: await t.shot("dress-%s.png" % id)
			if lost > 0 and i > 240: break
		print("      %s: %.0f" % [id, lost])
		if not id in ["nightjar", "penfish", "eelstrike", "jelly"]: t.check(lost > 0, "%s_b gets to you" % id)
		if is_instance_valid(e):
			Run.E.erase(e)
			e.queue_free()
		Run.TE.clear()
		Run.PR.clear()


func _known() -> void:
	await _clean()
	Save.d.beasts = {}
	var P: Player = t.player()
	_born("pebble", P.position + Vector2(200, 0), 1).make_dummy()
	await t.step(5)
	t.check(Dress.look("pebble") == "_b" and not Dress.both("pebble"), "seen: the page opens with the one you saw")
	Dress._last.pebble = ""
	Bestiary.faced("pebble", "earth", "orb", 1)
	t.check(Dress.look("pebble") == "" and not Dress.both("pebble"), "the one that attacks you is the one drawn")
	Dress._last.pebble = "_b"
	Bestiary.faced("pebble", "earth", "orb", 1)
	t.check(Dress.look("pebble") == "" and Dress.both("pebble"), "and then the other is there too")
	Bestiary._open("imp", "cinder").atk = {"x": 3}
	Dress._last.imp = "_b"
	Bestiary.faced("imp", "fire", "orb", 1)
	t.check(Dress.both("imp"), "an old page had the first one")


func _book() -> void:
	await _clean()
	Save.d.been = ["marsh", "archive", "crag", "quarry", "cinder", "forge", "rime"]
	Save.d.beasts = {}
	var n := 0
	for id in Dress.TWO + ["inkling", "octoreader", "inkcrab", "ironimp", "sickles", "frostworm", "icespider"]:
		var r := Bestiary._open(id, ["marsh", "crag", "cinder"][n / 9])
		r.merge({"n": 30 if n % 3 != 0 else 0, "lv": 5, "done": n % 3 == 1, "looks": ["", "_b"], "look": "_b" if n % 2 else ""}, true)
		if n % 3 != 2: for a in Bestiary.attacks(id): r.atk[Bestiary.key(id, a.el, a.form)] = Bestiary.need(id) if n % 3 == 1 else 2
		n += 1
	Run.quiet = false
	t.main.hud.visible = true
	t.main.book.open_section("journal", "beasts")
	await t.step(25)
	await t.shot("dress-book.png")
	for id in ["cinderling", "emberlancer", "icespider", "frostworm"]:
		Save.d.beasts[id].merge({"n": 30, "done": true}, true)
		for a in Bestiary.attacks(id): Save.d.beasts[id].atk[Bestiary.key(id, a.el, a.form)] = Bestiary.need(id)
		await _press("beast:" + id)
		await t.shot("dress-page-%s.png" % id)
		if not Dress.TWO.has(id): continue
		var was := Dress.look(id)
		await _press("look")
		t.check(Dress.look(id) != was, "the button turns it to the other")
		await t.shot("dress-page-%s2.png" % id)
		await _press("beside")
		await t.step(130)
		await t.shot("dress-beside-%s.png" % id)
		await _press("beside")
	for id in Dress.TWO + ["octoreader", "sickles"]: t.check(SizeData.TALL.has(id) and Dress.has_front(id) and ResourceLoader.exists(Dress.front(id)) and Dress.close(id).size() == 3, "%s: its portrait" % id)


func _press(key: String) -> void:
	var b: Array = t.main.book.find_children("*", "Button", true, false).filter(func(x): return x.get_meta("key", "") == key)
	t.check(b.size() == 1, "%s is on the page (%d)" % [key, b.size()])
	if b.size() > 0: b[0].pressed.emit()
	await t.step(22)


## The one you catch goes into the cage as it was.
func _caged() -> void:
	await t.from_save("mid", "hub")
	Dress.only = 1
	Adventurers.rehearse(t.main.world, "hay")
	await t.step(20)
	t.check(Cage.w.e.dress == "_b", "a salamander of the second look")
	Cage.hit(Cage.w.e, "water") if Cage.is_stand_in(Cage.w.e) else Cage._chill()
	await t.step(4)
	Cage._in()
	t.check(Cage.w.dress == "_b", "and that is the one in the cage")
	await t.step(20)
	await t.shot("dress-cage.png")
	Dress.only = 0


func _drop() -> void:
	Dress.only = -1
	await t.from_save("mid", "marsh")
	await t.step(10)
	var d := Run.E.filter(func(e): return e.def.id == "droplet")
	t.check(d.size() > 0 and d.all(func(e): return e.dress == "_b"), "green in the marsh (%d)" % d.size())
	var others := Run.E.filter(func(e): return e.def.id in ["lurker", "wisp", "archer"])
	t.check(others.any(func(e): return e.dress == "") and others.any(func(e): return e.dress == "_b"), "the others come in both (%d)" % others.size())
	await t.from_save("mid", "seacave")
	await t.step(10)
	d = Run.E.filter(func(e): return e.def.id == "droplet")
	t.check(d.all(func(e): return e.dress == ""), "clear in the sea cave (%d)" % d.size())
	Dress.only = 0

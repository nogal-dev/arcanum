extends RefCounted
## The capital's quest pieces in the Cartographer's art (v0.116), seen close: only looking. One part alone:
## node tools/godot/test.mjs quest_look <part>

const T := 48.0
const PARTS := ["sips", "gulp", "wheels", "keys", "cellar", "book"]
var t


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
			t.main.dialog.close()


func _court() -> void:
	t.main.world.test_input = {}
	await t.from_save("late", "capgate", Vector2(75.6, 38.9) * T, {"lamps": {"state": "night", "trails": {"15": "fire", "10": "frost", "26": "plant"}, "nit": "free"}, "notes": [], "quests": {"q1": {"state": "done", "n": 12}, "lamps": {"state": "active", "n": 3}}, "pinned": [], "word": [], "karma": 0.0})
	await t.step(4)
	Run.banner.t = 0.0
	Run.fade = 0.0
	Run.P.iframes = 600.0
	t.main.world.camera.zoom = Vector2.ONE * 2.3


func _sip(type: String, at: Vector2, el: String, fade := 1.0) -> Enemy:
	var e := Enemy.make(type, at, 10, "boss" if type == "gulp" else "normal")
	e.def = e.def.duplicate(true)
	e.fade = fade
	Lamps._soak(e, el)
	t.main.world.add_creature(e)
	return e


func _sips() -> void:
	await _court()
	Lamps.w.fight = {}
	var at := Vector2(72.2, 35.4) * T
	var all := []
	for i in 10: all.append(_sip("sip", at + Vector2(i % 5 * 74, i / 5 * 80), ["fire", "water", "lightning", "plant", "frost", "steam", "earth", "sand", "wind", "steel"][i]))
	await t.step(3)
	for i in 10:
		all[i].cd = [2.0, .7, .1][i % 3]
		if i in [3, 8]: all[i].frozen = 5.0
	await t.shot("look-sips.png")
	t.check(all.all(func(e): return e.get_children().any(func(n): return n is SipArt)), "each has its art")


func _gulp() -> void:
	await _court()
	var g := _sip("gulp", Lamps.grate(), "lightning", 0.0)
	for q in 4:
		g.fade = [.25, .55, .85, 1.0][q]
		g.position = Lamps.grate()
		await t.step(1)
		await t.shot("look-gulp-%d.png" % q)
	t.check(true, "looked at")


func _wheels() -> void:
	t.main.world.test_input = {}
	await t.from_save("late", "workshops", Vector2(60, 60) * T, {"quests": {"q1": {"state": "done", "n": 12}, "lamps": {"state": "done", "n": 3}}, "lamps": {"state": "done"}, "notes": [], "pinned": [], "word": [], "karma": 0.0})
	Run.banner.t = 0.0
	Run.fade = 0.0
	var ws: Workshops = Run.zone.find_children("*", "Workshops", true, false)[0]
	for i in ws._wheels.size():
		t.main.world.camera.zoom = Vector2.ONE * 1.9
		var u := Vector2.from_angle(ws._wheels[i].rot)
		t.teleport(ws._wheels[i].p - u.orthogonal() * ws._wheels[i].flip * -100 + u * 95 + Vector2(0, 10))
		await t.step(6)
		await t.shot("look-wheel-%d.png" % i)
	t.check(ws._wheels.size() == 3, "three wheels")


## The quiet quarter's things: the seal, the bolt open and shut, each thing that holds a wheel, and the mill's door and floor.
func _keys() -> void:
	t.main.world.test_input = {}
	var at := func(hush: Dictionary, quest: String, p: Callable, file: String, zoom := 2.6, before := Callable()) -> void:
		await t.from_save("late", "workshops", Vector2(60, 60) * T, {"hush": hush, "quests": {"q1": {"state": "done", "n": 12}, "lamps": {"state": "done", "n": 3}, "hush": {"state": quest, "n": 0}}, "lamps": {"state": "done"}, "notes": [], "pinned": [], "word": [], "karma": 0.0})
		Run.banner.t = 0.0
		Run.fade = 0.0
		t.main.world.camera.zoom = Vector2.ONE * zoom
		t.teleport(p.call())
		await t.step(20)
		if before.is_valid():
			before.call()
			await t.step(30)
		await t.shot(file)
	var mid := func() -> Vector2: return Hush.key_at("mid", [1.2, 3.2])
	await at.call({"state": "keys"}, "active", func(): return Hush.door("keytop").step() + Vector2(60, 70), "look-key-seal.png")
	for el in HushData.HOLDS:
		await at.call({"state": "keys", "seal": "open"}, "active", mid, "look-key-%s.png" % el, 2.6, func():
			Hush.w.keys[1].turns = 2.95
			Hush.w.keys[1].vel = 0.0
			Hush.hit(null, el))
	await at.call({"state": "keys", "seal": "open", "shut": ["mid"]}, "active", mid, "look-key-shut.png")
	await at.call({"state": "done", "end": "truth"}, "done", func(): return Hush.door("mill").step(), "look-key-barred.png")
	await at.call({"state": "done", "end": "fix"}, "done", func(): return Hush.mill([2.9, 3.4]), "look-key-patched.png")
	await at.call({"state": "yard"}, "active", func(): return Hush.mill([2.9, 3.4]), "look-key-burst.png")
	t.check(true, "looked at")


## The cellar: the crack plugged by each thing that can, and the pump at work.
func _cellar() -> void:
	t.main.world.test_input = {}
	await t.from_save("late", "mill", Vector2(14.6, 11.9) * T, {"hush": {"state": "down"}, "quests": {"hush": {"state": "active", "n": 0}}, "notes": [], "pinned": [], "word": [], "karma": 0.0})
	Run.fade = 0.0
	Run.P.iframes = 900.0
	t.main.world.camera.zoom = Vector2.ONE * 2.0
	for el in HushData.HOLDS:
		Cellar.w.el = el
		Cellar.w.plug = CellarData.PLUG - .5
		await t.step(12)
		await t.shot("look-cellar-%s.png" % el)
	t.check(true, "looked at")


## Osanna's book, on a wide screen and on a tall one, with a leaf going over each way.
func _book() -> void:
	t.main.world.test_input = {}
	await t.from_save("late", "mill", Vector2(15.5, 13.6) * T, {"hush": {"state": "down", "met": true}, "quests": {"hush": {"state": "active", "n": 0}}, "notes": [], "pinned": [], "word": [], "karma": 0.0})
	Run.fade = 0.0
	var win: Window = t.main.get_window()
	var was := win.size
	for z in [Vector2i(1600, 900), Vector2i(1280, 960)]:
		win.size = z
		t.main.front.open("ledger")
		await t.step(70)
		await t.shot("look-book-%d.png" % z.x)
		if z.x == 1600:
			var b: FrontLedger = t.main.front.scene
			for i in 3:
				b.press()
				await t.step([9, 21, 14][i])
				await t.shot("look-book-turn%d.png" % i)
				await t.step(90)
		t.main.front.close()
		await t.step(40)
	win.size = was
	t.check(true, "looked at")

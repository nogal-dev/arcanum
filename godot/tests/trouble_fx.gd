extends RefCounted
## How a trouble looks, shot by shot, for tuning by eye: the fire at three sizes, what each element's hit does,
## the steam once it is out, the ruins, and what each element leaves behind.
## Run one part alone: node tools/godot/test.mjs trouble_fx <part>

const PARTS := ["fire", "hits", "out", "ruins", "after"]
const AT := Vector2(560, 1700)
var t
var fx: TroubleFX


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _start(save: String) -> void:
	Run.card = {}
	Run.open_deed = {}
	Run.snap_after = {}
	Run.snap_req = {}
	await t.from_save(save, "", AT)
	fx = t.main.world.get_node("Troubles").fx
	await t.step(5)


func _fire() -> void:
	await _start("fire")
	t.check(not Run.trouble.is_empty(), "the farmhouse is on fire")
	for v in [15, 55, 100]:
		Run.trouble.v = float(v)
		Run.trouble.peak = float(v)
		await t.step(100)
		Run.trouble.v = float(v)
		await t.shot("fx-fire-%d.png" % v)
	t.check(fx.spots.filter(func(p): return p.emitting).size() == TroubleFX.SPOTS, "every flame spot burns at full fire")
	var house: Array = t.main.world.get_node("Troubles").house
	t.check(house[0].visible and house[0].texture.resource_path.contains("burnt"), "the farmhouse is burnt through at full fire (the Cartographer's state)")
	t.check(fx.light.enabled, "the fire lights its surroundings")


func _hits() -> void:
	await _start("fire")
	for el in ["water", "sand", "frost", "earth", "steam", "fire"]:
		Run.trouble.v = 50.0
		Run.TX.clear()
		for i in 14:
			if i % 3 == 0: Troubles.hit(Run.trouble.ent, .001, el, "ball")
			await t.step(1)
		await t.shot("fx-hit-%s.png" % el)


func _out() -> void:
	await _start("fire")
	Run.trouble.v = 60.0
	Run.trouble.peak = 60.0
	await t.step(60)
	Run.trouble.v = 1.0
	Troubles.hit(Run.trouble.ent, 100, "water", "ball")
	Run.open_deed = {}
	Run.card = {}
	t.check(Save.d.troubles.farmfire.state == "done", "put out")
	await t.step(50)
	Run.open_deed = {}
	await t.shot("fx-out.png")
	t.check(fx.steam.emitting, "steam rises once it is out")


func _ruins() -> void:
	await _start("fire")
	Troubles.leave()
	Run.trouble = {}
	Save.d.troubles.farmfire = {"state": "lost", "at": Save.d.played - 5, "razed": true, "by": "fire"}
	await t.step(160)
	await t.shot("fx-ruins.png")
	t.check(fx.embers.emitting, "embers glow in the ruins")


func _after() -> void:
	await _start("fire-done")
	for el in ["water", "sand", "frost", "steam", "earth"]:
		Save.d.troubles.farmfire = {"state": "done", "at": Save.d.played - 5, "el": el, "fit": "perfect", "scar": .55}
		await t.step(150)
		await t.shot("fx-after-%s.png" % el)

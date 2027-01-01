extends RefCounted
## The campfire and the lights from close (v0.199), one at a time: node tools/godot/test.mjs hearth_look <what>
## what: one of ALL below. Takes a frame every other step (test/look/hl-<what>-000.jpg...).

const ALL := ["fire", "wall", "water", "fount", "wind", "whole", "night", "mates", "stalk", "torch", "shrooms", "wisp", "lantern", "rock", "cost", "cast1", "cast2", "cast3", "cast4"]
const OPEN := Vector2(1680, 5680)
var t
var main
var _n := 0
var _what := ""


func run(runner) -> void:
	t = runner
	main = t.main
	for a in OS.get_cmdline_user_args(): if a in ALL: _what = a
	var e := {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "sky": 300.0, "troubles": {"rockslide": {"state": "done", "el": "earth", "fit": "perfect", "at": 0.0}}}
	await t.from_save("late", "quarry", OPEN, e)
	await t.step(3)
	if _what == "mates":
		Hired.rehearse(main.world, "hobb")
		await t.step(10)
		main.world.enter_zone("quarry", OPEN)
		await t.step(5)
	if _what in ["night", "shrooms", "wisp", "lantern"]: Save.d.sky = 1980.0
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	Run.banner.t = 0.0
	main.world.camera.zoom = Vector2.ONE * 1.5
	main.world.test_input = {"aim": Run.P.position + Vector2(0, -200)}
	await t.step(60)
	if _what.begins_with("cast"):
		await _cast(int(_what[4]))
		return
	await call("_" + ("camp" if _what in ["fire", "wall", "water", "fount", "wind", "whole", "night", "mates"] else _what))


func _roll(steps: int) -> void:
	for i in steps:
		await t.step(1)
		Run.TX.clear()
		if i % 2 == 0:
			await t.shot("look/hl-%s-%03d.jpg" % [_what, _n])
			_n += 1


func _do(el: String, what: String, verb := "create") -> void:
	Run.P.mana = Run.P.max_mana
	t.conjure(el, verb, what)
	await _roll(int((TroubleData.CONJURE.cast + ConjureFX.STREAM[verb]) * 60) + 2)


func _camp() -> void:
	var els: Array = {"fire": [], "wall": ["earth"], "water": ["water"], "fount": ["earth", "water"], "wind": ["wind"]}.get(_what, ["earth", "water", "wind"])
	await _roll(20)
	Hearth.conjure({"do": "campfire", "p": Run.P.position + Vector2(0, -62)})
	var C: Dictionary = Hearth.camp
	C.els = els.duplicate()
	if not els.has("earth"): C.wall = []
	C.water = Rest._water(C.p, PI / 2, C.wall) if els.has("water") else {}
	if _what in ["whole", "night"]: C.rest = HearthData.REST - 2.5
	await _roll(330)
	Rest.rise()
	await _roll(150)


func _stalk() -> void:
	await _do("plant", "stalk")
	await _roll(300)
	Hearth.stalks[0].left = 2.6
	await _roll(170)


func _torch() -> void:
	Hearth.stalks.append({"p": Run.P.position + Vector2(0, -62), "left": 40.0, "age": 9.0, "storey": 0})
	await _roll(30)
	await _do("fire", "torch")
	await _roll(200)
	await _do("fire", "", "absorb")
	await _roll(170)


func _shrooms() -> void:
	for q in [Vector2(0, -70), Vector2(-95, -30), Vector2(95, -30), Vector2(40, 80)]:
		Hearth.conjure({"do": "shrooms", "p": Run.P.position + q})
		await _roll(24)
	await _roll(260)


func _walk(steps: int) -> void:
	for i in steps:
		main.world.test_input = {"move": Vector2.from_angle(i / 70.0 * TAU / 2), "aim": Run.P.position + Vector2.from_angle(i / 70.0 * TAU / 2) * 100}
		await _roll(1)
		if i % 2: _n -= 1


func _wisp() -> void:
	await _do("fire", "wisp")
	await _roll(60)
	await _walk(200)
	Hearth.conjure({"do": "stirred", "p": Hearth.wisp.p})
	await _walk(260)


func _lantern() -> void:
	await _do("lightning", "lantern")
	await _roll(60)
	await _walk(160)
	main.world.test_input = {}
	for i in 90:
		Run.P.mana = Run.P.max_mana * .16 * (1 - i / 90.0)
		await _roll(1)
		if i % 2: _n -= 1
	Hearth.lantern = false
	await _roll(60)


func _rock() -> void:
	Hearth.conjure({"do": "rock", "p": Run.P.position + Vector2(-60, -50)})
	await _roll(110)
	Hearth.conjure({"do": "rock", "p": Run.P.position + Vector2(70, -40)})
	await _roll(150)


## What each costs to draw, in milliseconds a frame over the bare ground.
func _cost() -> void:
	Save.d.sky = 1980.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var took := func() -> float:
		await t.step(20)
		var from := Time.get_ticks_usec()
		for i in 120: await t.main.get_tree().process_frame
		return (Time.get_ticks_usec() - from) / 120000.0
	print("      bare %.2f" % await took.call())
	for d in ["wisp", "lantern", "rock", "shrooms"]: Hearth.conjure({"do": d, "p": Run.P.position + Vector2(70, 0)})
	print("      lights %.2f" % await took.call())
	Hearth.conjure({"do": "campfire", "p": Run.P.position + Vector2(0, -62)})
	await t.step(200)
	print("      and the camp %.2f" % await took.call())
	t.check(true, "measured")


## The circle while you conjure a campfire with this many elements.
func _cast(n: int) -> void:
	for i in 4: Save.d.xp[["fire", "earth", "water", "wind"][i]] = Rules.xp_for_level(["fire", "earth", "water", "wind"][i], 6) if i < n else 0.0
	Rules.invalidate()
	for e in ["earth", "water", "wind"].slice(n - 1): Save.d.seen.erase(e)
	t.check(Rest.parts().size() == n - 1, "%d elements: %s" % [n, Rest.parts()])
	await _roll(10)
	await _do("fire", "campfire")
	t.check(not Hearth.camp.is_empty(), "and the fire is lit")
	await _roll(80)

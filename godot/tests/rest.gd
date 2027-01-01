extends RefCounted
## Resting by a campfire (v0.197, world/rest.gd, ui/rest_view.gd). One part alone: node tools/godot/test.mjs rest <part>
## film-<what>: takes frames for a video (wall, bare, mates).

const PARTS := ["sit", "keys", "wall", "bare", "mates", "ash", "field"]
const OPEN := Vector2(1680, 5680)  # open ground in the quarry
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var args := Array(OS.get_cmdline_user_args())
	for a in args:
		if str(a).begins_with("film-"):
			await _film(str(a).substr(5))
			return
	var only := args.filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)


func _go(zone := "quarry", at := OPEN, extra := {}) -> void:
	Conjure.close()
	main.world.test_input = {}
	var e := {"lights": {}, "notes": [], "hearth": {}, "cross": {}, "sky": 300.0, "troubles": {"rockslide": {"state": "done", "el": "earth", "fit": "perfect", "at": 0.0}}}
	e.merge(extra, true)
	await t.from_save("late", zone, at, e)
	await t.step(3)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0
	await t.step(3)
	Run.banner.t = 0.0


func _light(earth := true) -> void:
	Hearth.conjure({"do": "campfire", "p": Run.P.position + Vector2(62, 0)})
	if not earth:
		Hearth.camp.els.erase("earth")
		Hearth.camp.wall = []


func _press(action: String) -> void: await t.tap(action)


func _sit() -> void:
	await _go()
	var P := Run.P
	Run.P.mana = Run.P.max_mana
	t.conjure("fire", "create", "campfire")
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.absorb) * 60) + 30)
	t.check(Rest.on() and not Conjure.is_open(), "choosing the campfire lights it, without asking for a spot")
	if not Rest.on(): return
	P.hp = P.max * .3
	P.mana = 0.0
	P.st.sand = 5.0
	var was := P.position
	main.world.test_input = {"move": Vector2.RIGHT, "slots": [true, false, false, false], "dash": true}
	await t.step(60)
	t.check(Rest.on() and P.position.distance_to(was) < 2, "the stick doesn't get you up, nor the dash")
	t.check(P.hp > P.max * .34 and P.mana > P.max_mana * .05 and P.st.sand <= 0, "you heal (%.0f%%, %.0f%%)" % [P.hp / P.max * 100, P.mana / P.max_mana * 100])
	t.check(Run.PR.is_empty(), "and cast nothing")
	t.check(Run.talk_to == "", "no other key is offered")
	t.check(RestView.me.visible and RestView.me._btns.size() == 2, "what you can do shows by itself")
	await t.shot("rest-sit.png")
	main.world.test_input = {"move": Vector2.RIGHT, "dash": true}
	was = P.position
	Hearth.camp.rest = 10.0
	Rest.rise()
	await t.step(3)
	t.check(P.position.distance_to(was) < 1, "up, and you don't walk off with the stick still pushed")
	t.check(Hearth.gift("earth"), "getting up gives what its parts give")
	await t.step(40)
	t.check(P.position.distance_to(was) > 20, "a moment later you do (%d)" % P.position.distance_to(was))
	t.check(P.iframes <= 0, "but don't dash until you press it again")
	t.check(not Rest.on() and not RestView.me.visible, "and it is all gone")
	await t.shot("rest-up.png")


## The stick, the keyboard alone, the mouse.
func _keys() -> void:
	await _go()
	_light()
	await t.step(30)
	var V := RestView.me
	t.check(V.at == 0, "waiting is what is chosen, not getting up")
	for a in ["move_right", "move_down"]:
		V.at = 0
		Input.action_press(a)
		await t.step(4)
		t.check(V.at == 1 and Rest.on(), "%s chooses the next one, and you stay" % a)
		await t.step(20)
		Input.action_release(a)
		await t.step(4)
	Input.action_press("move_left")
	await t.step(4)
	Input.action_release("move_left")
	t.check(V.at == 0, "and back")
	await t.step(3)
	var arrow := InputEventKey.new()
	arrow.keycode = KEY_RIGHT
	arrow.physical_keycode = KEY_RIGHT
	arrow.pressed = true
	Input.parse_input_event(arrow)
	await t.step(4)
	t.check(V.at == 1, "the arrows too")
	arrow = arrow.duplicate()
	arrow.pressed = false
	Input.parse_input_event(arrow)
	await t.step(4)
	V.at = 0
	await _press("interact")
	await t.step(3)
	t.check(WaitView.me.visible and Run.mode == "menu", "the button opens the hours")
	WaitView.me._go(1920.0)
	Run.P.hp = Run.P.max * .1
	var n := 0
	while Daytime.rushing() and n < 600:
		await t.step(2)
		n += 2
	t.check(absf(Daytime.hour() - 1920) < 3 and Rest.on(), "it is midnight, and you are still sitting")
	t.check(Run.P.hp >= Run.P.max - 1, "healed by all those hours")
	await t.step(6)
	await t.shot("rest-night.png")
	t.check(V.visible, "and the choices come back")
	Run.fight = 3.0
	await t.step(30)
	t.check(V._btns[0].disabled, "no waiting with something after you")
	await _press("interact")
	t.check(not WaitView.me.visible and Rest.on(), "the button says why, and no more")
	await t.shot("rest-barred.png")
	Run.fight = 0.0
	await _press("conjure")
	t.check(not Conjure.is_open(), "nor do you conjure sitting down")
	await _press("ui_cancel")
	t.check(not Rest.on(), "back gets you up")
	t.check(Run.mode == "play" and not main.book.visible, "and opens nothing else")
	await t.step(30)
	_light()
	await t.step(30)
	V._btns[1].pressed.emit()
	await t.step(2)
	t.check(not Rest.on(), "a click on it, too")
	await t.step(30)
	_light()
	await t.step(30)
	V.at = 1
	await _press("ui_accept")
	t.check(not Rest.on(), "and Enter")


func _foe(id: String, at: Vector2) -> Enemy:
	var e: Enemy = main.world.add_creature(Enemy.make(id, at, 3, "normal"))
	e.aggro = true
	return e


func _wall() -> void:
	await _go()
	_light()
	await t.step(100)
	var c: Vector2 = Hearth.camp.p
	t.check(Rest.walled() and Hearth.camp.wall.size() >= 12, "the wall is up (%d pieces)" % Hearth.camp.wall.size())
	await t.shot("rest-wall.png")
	var foes := [_foe("pebble", c + Vector2(240, 30)), _foe("spiker", c + Vector2(-220, 60)), _foe("archer", c + Vector2(30, -260))]
	var P := Run.P
	P.hp = P.max * .2
	var least := 1e9
	for i in 420:
		await t.step(1)
		for e in foes: if is_instance_valid(e): least = minf(least, e.position.distance_to(c) - e.r)
		if i == 200: await t.shot("rest-siege.png")
	t.check(least >= HearthData.RING - 1, "nobody on foot gets in (%d)" % least)
	t.check(Rest.on() and P.hp > P.max * .45, "nor what they throw, and you go on healing (%.0f%%)" % (P.hp / P.max * 100))
	t.check(Run.fight > 0, "with them waiting outside")
	for e in foes: e.no_death = true; e.hp = 0
	Run.TE.clear()
	Run.PR.clear()
	await t.step(3)
	# what flies goes over it
	var was := P.hp
	Combat.hit_player(5, "wind", "orb", {"x": c.x + 200, "y": c.y, "who": "zephyr"})
	t.check(P.hp < was and not Rest.on(), "what flies over it gets you up")
	await t.step(20)
	await t.shot("rest-fall.png")


func _bare() -> void:
	await _go()
	_light(false)
	await t.step(40)
	var P := Run.P
	P.hp = P.max * .3
	var e := _foe("pebble", Hearth.camp.p + Vector2(330, 0))
	await t.step(4)
	t.check(Hearth.camp.warned, "without earth, you notice them")
	var was := P.hp
	await t.step(20)
	t.check(P.hp <= was + P.max * .012, "and no longer heal from it")
	await t.shot("rest-seen.png")
	t.check(Rest.on(), "but sitting you stay")
	var n := 0
	main.world.test_input = {"move": Vector2.LEFT}
	while Rest.on() and n < 900:
		await t.step(1)
		n += 1
	t.check(not Rest.on(), "until a blow gets you up (%d frames)" % n)
	t.check(not RestView.me.visible or Run.mode == "play", "in control")
	var at := P.position
	await t.step(int(HearthData.HELD * 60) - 6)
	t.check(P.velocity.x > -60 or P.position.distance_to(at) < 30, "and you don't walk off by yourself")
	await t.step(40)
	t.check(P.velocity.x < -60, "until a moment later")
	if is_instance_valid(e): e.hp = 0


func _with() -> void:
	await _go()
	Hired.rehearse(main.world, "hobb")
	await t.step(20)
	Save.d.troubles.rockslide = {"state": "done", "el": "earth", "fit": "perfect", "at": 0.0}
	main.world.enter_zone("quarry", OPEN)
	await t.step(5)
	for x in Run.E.duplicate(): if not x.trouble: x.no_death = true; x.hp = 0
	Run.fight = 0.0


func _mates() -> void:
	await _with()
	await t.step(60)
	t.check(Hired.m != null and is_instance_valid(Hired.m), "Hobb is with you")
	if Hired.m == null: return
	Hired.m.position = Run.P.position + Vector2(-300, 40)
	Hired.m.hp = Hired.m.max * .3
	_light()
	await t.step(200)
	var c: Vector2 = Hearth.camp.p
	t.check(Hired.m.position.distance_to(c) < HearthData.RING - 30 and Hired.m.sits >= 1, "comes in and sits down")
	t.check(Hired.m.hp > Hired.m.max * .33, "and heals")
	await t.shot("rest-mate.png")
	Rest.rise()
	await t.step(40)
	t.check(Hired.m.sits <= 0, "up with you")
	_light(false)
	await t.step(160)
	t.check(Hired.m.sits >= 1, "without a wall, too")
	var e := _foe("pebble", Hearth.camp.p + Vector2(300, 0))
	await t.step(60)
	t.check(Hired.m.sits <= 0 and Hired.m.foe == e, "and up to fight if somebody comes")
	e.hp = 0


func _ash() -> void:
	await _go()
	t.check(Rest.near(Run.P.position) == "", "nothing burnt here yet")
	_light()
	await t.step(60)
	var c: Vector2 = Hearth.camp.p
	Rest.rise()
	await t.step(80)
	t.check(Hearth.lights().is_empty(), "the ash gives no light")
	t.check(Run.talk_to == "rest:ash", "you can light it again (%s)" % Run.talk_to)
	await t.shot("rest-ash.png")
	await _press("interact")
	await t.step(10)
	t.check(Rest.on() and Hearth.camp.p == c, "and rest there once more")
	Rest.rise()
	main.world.enter_zone("marsh", Vector2(90, 90) * 48)
	await t.step(5)
	t.check(Rest.ash.is_empty(), "elsewhere there is none")
	main.world.enter_zone("quarry", OPEN)
	await t.step(5)
	t.check(not Rest.ash.is_empty() and Rest.ash.p == c, "and there it still is")
	# water over it
	_light()
	await t.step(20)
	Run.P.position += Vector2(400, 0)
	Hearth.camp.seat = Vector2.ZERO
	await t.step(2)
	t.check(not Rest.on(), "taken from there, you aren't resting")


func _field() -> void:
	await _go()
	var f: Dictionary = Run.zone.map.field
	Run.P.position = Vector2(f.fire[0], f.fire[1]) + Vector2(50, 40)
	await t.step(3)
	t.check(Run.talk_to == "rest:field", "by the travellers' fire you can rest (%s)" % Run.talk_to)
	Run.P.hp = Run.P.max * .3
	await _press("interact")
	await t.step(90)
	t.check(Rest.on() and Hearth.camp.wall.is_empty() and Run.P.hp > Run.P.max * .33, "you sit and heal, with no wall")
	await t.shot("rest-field.png")
	Rest.rise()
	await t.step(5)
	t.check(Rest.ash.is_empty(), "its ash isn't yours")


func _film(what: String) -> void:
	if what == "mates": await _with()
	else: await _go()
	var P := Run.P
	P.hp = P.max * .3
	P.mana = P.max_mana * .2
	await t.step(50)
	var n := 0
	var foes := []
	for i in 540:
		if i == 20: _light(what != "bare")
		if i == 190 and what != "mates": foes = [_foe("pebble", Hearth.camp.p + Vector2(420, 40)), _foe("spiker", Hearth.camp.p + Vector2(-430, 90))]
		if i == 400 and what == "wall":
			for e in foes: if is_instance_valid(e): e.no_death = true; e.hp = 0
		if i == 440 and Rest.on(): Rest.rise()
		await t.step(1)
		if i % 2 == 0:
			await t.shot("look/rest-%s-%03d.jpg" % [what, n])
			n += 1

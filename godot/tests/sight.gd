extends RefCounted
## v0.118: how the outlaws notice you (world/sight.gd). By day, in the quarry's camp: what is in front of them, walls that
## hide, what they hear, one who comes to look, taking somebody from behind, and what happens when a tied one is found.
## Run one part alone: node tools/godot/test.mjs sight <part>

const PARTS := ["back", "front", "hidden", "steps", "far_spell", "soft_spell", "take", "drag", "found", "panel"]
const CAMP := Vector2(1411, 3331)
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			Run.fixed_random = -1
			await call("_" + part)


func _people() -> Array: return Run.E.filter(func(e): return e.camp == "quarry")
func _role(r: String) -> Enemy: return _people().filter(func(e): return e.role == r)[0]


## Only this one, out in the open, looking one way and never about.
func _alone(e: Enemy, look: float) -> void:
	for o in _people(): if o != e: o.hp = 0
	Bandits._alarm.quarry = -1.0
	e.aggro = false
	e.position = CAMP + Vector2(0, 520)
	e.hx = e.position.x
	e.hy = e.position.y
	e.wits.merge({"face": look, "sweep": 0.0, "mood": "calm", "sure": 0.0, "stays": false}, true)
	e.rotation_face = look
	await t.step(2)


func _start() -> void:
	await t.from_save("bandits", "quarry", CAMP + Vector2(0, 1100))
	for e in Run.E: if e.camp == "": e.hp = 0
	await t.step(3)


func _back() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(-190, 0)
	main.world.test_input = {"move": Vector2(1, 0)}
	var n := 0
	while e.position.distance_to(Run.P.position) > 48 and n < 300:
		await t.step(2)
		n += 2
	main.world.test_input = {}
	t.check(not e.aggro and e.wits.sure < .1, "walking up behind somebody, they don't notice (%.2f sure, at %d)" % [e.wits.sure, e.position.distance_to(Run.P.position)])
	await t.step(2)
	t.check(Run.talk_to == "behind", "and the button offers to take them (%s)" % Run.talk_to)


func _front() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(330, 0)
	await t.step(14)
	t.check(e.wits.sure > 0 and not e.aggro, "in front of them, they aren't sure at once (%.2f)" % e.wits.sure)
	await t.step(20)
	t.check(e.wits.mood == "doubt" and e.say_text != "", "first they doubt (%s)" % e.say_text)
	await t.shot("sight-doubt.png")
	Run.P.position = e.position + Vector2(-600, 0)
	await t.step(100)
	t.check(not e.aggro and e.wits.mood in ["go", "look"], "you get out of sight, and they come to look (%s)" % e.wits.mood)
	await t.step(560)
	t.check(e.wits.mood == "calm" and e.wits.sure == 0, "find nobody, and go back (%s)" % e.wits.mood)
	Run.P.position = e.position + Vector2(200, 0)
	e.rotation_face = 0.0
	await t.step(90)
	t.check(e.aggro, "stay there, and they know")


func _hidden() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	# a block of the quarry between the two (57, 52: 2.2 by 1.5 squares)
	var c := Vector2(57, 52) * 48
	e.position = c + Vector2(-150, 0)
	e.hx = e.position.x
	e.hy = e.position.y
	Run.P.position = c + Vector2(84, 0)
	await t.step(60)
	t.check(e.wits.sure == 0 and not e.aggro, "a block between you hides you")
	Run.P.position = c + Vector2(84, 130)
	await t.step(12)
	t.check(e.wits.sure > 0, "and out from behind it, they see you")
	# the lip of the pit: from below they see who stands at it, and hardly anybody farther back
	var q: Vector2 = c + Vector2(-150, 0)
	var up := q
	while Heights.level(Run.zone, up) < 1: up.x -= 12
	e.position = up + Vector2(90, 0)
	Run.P.position = up + Vector2(-80, 0)
	e.rotation_face = PI
	await t.step(1)
	t.check(Sight.sees(e, up + Vector2(-80, 0)) == 0 and Sight.sees(e, up + Vector2(-14, 0)) > 0, "from the pit's bottom they see you at the lip, and not behind it")


func _steps() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(-180, -160)
	main.world.test_input = {"move": Vector2(0, 1)}
	await t.step(60)
	t.check(e.wits.mood == "calm", "your walking isn't heard")
	main.world.test_input = {"move": Vector2(0, 1), "run": true}
	await t.step(30)
	main.world.test_input = {}
	t.check(e.wits.mood == "doubt", "your running is (%s)" % e.wits.mood)
	await t.step(20)
	t.check(absf(wrapf(e.rotation_face - (Run.P.position - e.position).angle(), -PI, PI)) < .6, "and they turn")
	# with felt under your boots (money 0.1: sold in the capital's market)
	await _start()
	e = _role("watch")
	await _alone(e, 0.0)
	Artifacts.give("soles")
	Run.P.position = e.position + Vector2(-180, -160)
	main.world.test_input = {"move": Vector2(0, 1), "run": true}
	await t.step(30)
	t.check(Run.P.running and e.wits.mood == "calm", "with the felt soles your running isn't (%s)" % e.wits.mood)
	main.world.test_input = {}


func _far_spell() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(-440, 60)
	var at: Vector2 = e.position + Vector2(-40, 330)
	Sight.noise(at, "fire")
	await t.step(100)
	t.check(e.wits.mood == "go", "a fire orb landing over there: they go there (%s)" % e.wits.mood)
	await t.step(290)
	t.check(e.position.distance_to(at) < 60, "and look about where it fell (%d)" % e.position.distance_to(at))
	# two of them: only the nearest leaves their place
	main.world.enter_zone("quarry", CAMP + Vector2(0, 1100))
	await t.step(3)
	var all := _people()
	Sight.noise(CAMP + Vector2(0, 330), "earth")
	await t.step(90)
	t.check(all.filter(func(o): return o.wits.goes).size() == 1 and all.filter(func(o): return o.wits.mood != "calm").size() >= 3, "in the camp, one goes and the others turn")


func _soft_spell() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(-440, 60)
	Sight.noise(e.position + Vector2(-20, 200), "water")
	await t.step(4)
	t.check(e.wits.mood == "calm", "water, a few paces away, is hardly heard")
	Sight.noise(e.position + Vector2(-20, 60), "frost")
	await t.step(4)
	t.check(e.wits.mood == "doubt", "right beside them, it is")
	# (a real one, thrown: it lands, and is heard where it lands)
	e.wits.mood = "calm"
	Run.P.position = e.position + Vector2(-100, -160)
	main.world.test_input = {"slots": [true, false, false, false], "aim": Run.P.position + Vector2(0, 300)}
	await t.step(3)
	main.world.test_input = {}
	await t.step(100)
	t.check(e.wits.mood != "calm" and e.wits.at.y > e.position.y + 200, "a fire orb sends them to where it ends (%s)" % e.wits.at)


func _take() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(-44, 0)
	await t.step(3)
	await t.shot("sight-behind.png")
	await t.tap("interact")
	await t.step(20)
	t.check(e.yielded == "asking" and main.dialog.visible, "from behind they give up without a fight")
	await t.shot("sight-taken.png")
	main.dialog.close()
	Bandits.choose(e, BanditData.BIND)
	await t.step(3)
	t.check(e.yielded == "tied" and not e.aggro, "and you tie them up")


func _drag() -> void:
	await _start()
	var e := _role("watch")
	await _alone(e, 0.0)
	Run.P.position = e.position + Vector2(-30, 0)
	Bandits.choose(e, BanditData.BIND)
	await t.step(3)
	t.check(Run.talk_to == "grip", "beside somebody tied, the button takes hold (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(2)
	t.check(Grip.dragging(), "of their rope")
	var a := e.position
	main.world.test_input = {"move": Vector2(0, 1), "run": true}
	await t.step(100)
	await t.shot("sight-drag.png")
	main.world.test_input = {}
	t.check(e.position.distance_to(a) > 60 and e.position.distance_to(Run.P.position) < 60, "and they come after you (%d)" % e.position.distance_to(a))
	t.check(not Run.P.running, "at a walk")
	await t.tap("interact")
	await t.step(2)
	t.check(not Grip.busy(), "until you let go")


func _found() -> void:
	await _start()
	var all := _people()
	var a: Enemy = all.filter(func(e): return e.role == "watch")[0]
	var b: Enemy = all.filter(func(e): return e.role == "edge")[0]
	for o in all: if o != a and o != b: o.hp = 0
	a.position = CAMP + Vector2(0, 520)
	b.position = CAMP + Vector2(300, 520)
	for e in [a, b]:
		e.wits.merge({"face": 0.0, "sweep": 0.0}, true)
		e.rotation_face = 0.0
		e.hx = e.position.x
		e.hy = e.position.y
	Run.P.position = a.position + Vector2(-60, 0)
	await t.step(2)
	Bandits.choose(a, BanditData.BIND)
	await t.step(30)
	t.check(not b.aggro, "they haven't looked that way yet")
	b.wits.face = PI
	await t.step(60)
	t.check(b.aggro and Bandits.alarmed("quarry"), "when one sees them, the alarm is raised (%s)" % b.say_text)


## Pictures of the camp as you come up to it, for looking at.
func _panel() -> void:
	await _start()
	Run.P.position = CAMP + Vector2(-60, 420)
	await t.step(8)
	await t.shot("sight-camp.png")
	t.check(true, "pictures")

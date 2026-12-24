extends RefCounted
## The trial house whose floors are in one map (docs/pisos.md): up its stairs, down over the parapet, what each floor stops,
## who you see and speak to from each, its magic, and a creature that follows you up.

var t
const T := 48.0
const PARTS := ["stairs", "terrace", "people", "magic", "chase", "saved"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	if OS.get_cmdline_user_args().has("film"):
		await _film()
		return
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(at: Vector2, s := 0) -> void:
	await t.from_save("mid", "floors", at * T)
	Storeys.put(Run.P, s)
	await t.step(20)


func _go(to: Vector2, most := 240, run := false) -> void:
	for i in most:
		var d: Vector2 = to * T - Run.P.position
		if d.length() < 5: break
		t.main.world.test_input = {"move": d.normalized() * minf(1.0, d.length() / 12), "run": run}
		await t.step(1)
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(1)


func _at(p: Vector2, near := .5) -> bool: return Run.P.position.distance_to(p * T) < near * T


func _floor(open: bool) -> Dictionary: return Storeys.houses[0].floors.filter(func(f): return f.open == open)[0]


## In by the street door, up the stair, out to the terrace, down its steps: one map all the way.
func _stairs() -> void:
	await _in(Vector2(12.5, 15.5))
	var zone: Zone = Run.zone
	await t.shot("storeys-street.png")
	t.check(Storeys.on() and Run.P.storey == 0 and not Storeys.inside(Storeys.houses[0]), "you start in the street")
	await _go(Vector2(12.5, 13.7))
	t.check(Run.talk_to.begins_with("door:"), "at its door")
	Settle.doors[0].turn(true)
	await t.step(20)
	await _go(Vector2(12.5, 12.4))
	await t.step(30)
	t.check(Storeys.inside(Storeys.houses[0]) and _floor(true).a < .05 and _floor(false).a < .05, "inside, neither floor over you is in the way")
	await t.shot("storeys-ground.png")
	await _go(Vector2(10.55, 12.5))
	# from the side there is only the rail
	await _go(Vector2(11.6, 12.5))
	await _go(Vector2(11.6, 10), 120)
	await _go(Vector2(10.5, 10), 60)
	t.check(Run.P.stair.is_empty() and Run.P.position.x > 11.1 * T, "you can't get onto the stair through its rail (%s)" % (Run.P.position / T))
	await _go(Vector2(11.6, 12.5))
	await _go(Vector2(10.55, 12.5))
	await _go(Vector2(10.55, 10.2))
	t.check(not Run.P.stair.is_empty() and Run.P.storey == 0, "on the stair, half way")
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(25)
	t.near(Storeys.climb(Run.P), .45, .08, "you can stop on it")
	await t.shot("storeys-half.png")
	t.check(_floor(false).a < .05, "with the floor above still out of the way")
	await _go(Vector2(10.55, 9.4))
	await t.step(25)
	t.check(not Run.P.stair.is_empty() and _floor(false).a > .95, "a little higher it is there, whole, though you stand on the stair")
	await _go(Vector2(10.55, 7.4))
	await t.step(30)
	t.check(Run.P.storey == 1 and Run.P.stair.is_empty() and _floor(false).a > .95, "and up")
	t.check(Run.zone == zone and Run.fade < .05, "in the same map, with nothing loaded")
	await t.shot("storeys-up.png")
	# the hole is railed off, the walls hold, the chair below is not up here
	await _go(Vector2(11.6, 7.4))
	await _go(Vector2(11.6, 9), 90)
	await _go(Vector2(10.4, 9), 60)
	t.check(Run.P.position.x > 11.1 * T, "the rail keeps you out of the stairwell")
	await _go(Vector2(12.2, 10.5))
	await _go(Vector2(14.5, 10.5), 120)
	t.check(_at(Vector2(14.5, 10.5)), "you walk over what stands on the floor below (%s)" % (Run.P.position / T))
	await _go(Vector2(15.4, 10.5))
	await _go(Vector2(16.6, 10.5), 60)
	t.check(Run.P.position.x < 16 * T, "the bedroom's door is shut")
	t.check(Run.talk_to == "door:1", "and offers to open (%s)" % Run.talk_to)
	Settle.use_door(1)
	await t.step(20)
	await _go(Vector2(17.2, 10.5))
	await t.step(30)
	t.check(Run.P.storey == 1 and not Storeys.inside(Storeys.houses[0]), "out on the terrace")
	await t.shot("storeys-terrace.png")
	await _go(Vector2(20.2, 9.5))
	await _go(Vector2(23, 9.5))
	t.check(not Run.P.stair.is_empty(), "down the stone steps")
	await _go(Vector2(25.8, 9.5))
	t.check(Run.P.storey == 0 and Run.P.stair.is_empty(), "to the yard")
	# and in from above
	await _go(Vector2(20, 9.5), 300)
	await _go(Vector2(17, 10.5))
	await _go(Vector2(15, 10.5))
	await t.step(30)
	t.check(Run.P.storey == 1 and Storeys.inside(Storeys.houses[0]) and _floor(false).a > .95, "in from the roof, straight into the bedroom")
	await _go(Vector2(12, 10.5))
	await _go(Vector2(11.6, 7.4))
	await _go(Vector2(10.55, 7.4))
	await _go(Vector2(10.55, 12.4), 300)
	t.check(Run.P.storey == 0 and Run.P.stair.is_empty(), "and down the stair to the room below")


## The parapet stops you; pushing takes you over, down to the street; a dash too. Not into a wall, nor from indoors.
func _terrace() -> void:
	await _in(Vector2(17, 9.4), 1)
	await _go(Vector2(17, 8), 12)
	t.check(Run.P.storey == 1, "the parapet stops you")
	t.main.world.test_input = {"move": Vector2.UP}
	await t.step(70)
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(20)
	t.check(Run.P.storey == 0 and Run.P.position.y < 8 * T and Run.P.hop.is_empty(), "push on, and you go over (%s)" % (Run.P.position / T))
	t.check(not Run.zone.bad_step(Run.P.position, Run.P.r - 1), "onto free ground")
	await t.shot("storeys-over.png")
	# with a planter against it too
	await _in(Vector2(17.5, 11.9), 1)
	t.main.world.test_input = {"move": Vector2.DOWN}
	await t.step(70)
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(20)
	t.check(Run.P.storey == 0 and Run.P.position.y > 13 * T, "a planter in the way doesn't keep you up there (%s)" % (Run.P.position / T))
	await _in(Vector2(20, 12), 1)
	t.main.world.test_input = {"move": Vector2.RIGHT}
	await t.step(12)
	t.main.world.test_input = {"move": Vector2.RIGHT, "dash": true}
	await t.step(3)
	t.main.world.test_input = {"move": Vector2.ZERO}
	await t.step(30)
	t.check(Run.P.storey == 0 and Run.P.position.x > 21 * T, "a dash takes you over at once (%s)" % (Run.P.position / T))
	await _in(Vector2(11.5, 7), 1)
	t.main.world.test_input = {"move": Vector2.UP}
	await t.step(80)
	t.check(Run.P.storey == 1 and Run.P.position.y > 6 * T, "nobody walks out through a bedroom wall")
	# under it, in the kitchen
	await _in(Vector2(18.5, 11.5), 0)
	t.check(Storeys.inside(Storeys.houses[0]) and _floor(true).a < .05, "in the kitchen its terrace is out of the way")
	await t.shot("storeys-kitchen.png")
	await _go(Vector2(16.8, 11.5))
	await _go(Vector2(15, 11.5))
	t.check(_at(Vector2(15, 11.5)), "and you go through to the room")


## Who you see and speak to.
func _people() -> void:
	await _in(Vector2(17.5, 14.5))
	var marks = Run.zone.get_node("Marks")
	t.check(Storeys.seen(1, Vector2(822, 446)), "the girl on the terrace is seen from the street")
	t.check(marks._people.trialgirl.visible and marks._people.trialgirl.z_index > Storeys.DOWN and not marks._people.trialup.visible, "over her floor; Maud, in her bedroom, isn't")
	await _in(Vector2(18.4, 10.0), 0)
	t.check(Run.talk_to == "trialcook", "in the kitchen you speak to the cook (%s)" % Run.talk_to)
	t.check(not marks_of("trialgirl").visible, "and don't see who is on the terrace")
	await _in(Vector2(18.0, 10.0), 1)
	t.check(Run.talk_to == "trialgirl", "over him, to the girl (%s)" % Run.talk_to)
	t.check(marks_of("trialcook").z_index == Storeys.BELOW, "and he is under your feet")
	await _in(Vector2(13.4, 10.4), 1)
	t.check(Run.talk_to == "trialup", "upstairs, to Maud (%s)" % Run.talk_to)
	await _in(Vector2(13.4, 11.4), 0)
	t.check(Run.talk_to == "", "but not through the ceiling (%s)" % Run.talk_to)


## (Not a check: a walk through it all, frame by frame, to show it. With --fixed-fps 30 and "-- --test storeys film", it is
## played at its own pace: test/film-pisos/*.jpg.)
func _film() -> void:
	await _in(Vector2(12.5, 14.6))
	await t.step(240)
	Settle.doors[0].turn(true)
	Settle.doors[1].turn(true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../test/film-pisos"))
	var i := 0
	for p in [Vector2(12.5, 12.5), Vector2(10.55, 12.5), Vector2(10.55, 7.4), Vector2(12, 7.6), Vector2(12.2, 10.2), Vector2(15.4, 10.5), Vector2(17.0, 10.5), Vector2(17.4, 14.4), Vector2(21, 14.3), Vector2(25.6, 12), Vector2(25.6, 9.5), Vector2(20.0, 9.5), Vector2(17.4, 10.5), Vector2(14.4, 10.3)]:
		for n in 150:
			var d: Vector2 = p * T - Run.P.position
			if d.length() < 9: break
			t.main.world.test_input = {"move": d.normalized()}
			await RenderingServer.frame_post_draw
			t.main.get_viewport().get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../test/film-pisos/%03d.jpg" % i), .92)
			i += 1
	t.main.world.test_input = {}
	print("   film: %d frames" % i)


func marks_of(id: String) -> Sprite2D: return Run.zone.get_node("Marks")._people[id]


func _cast(at: Vector2) -> void:
	t.main.world.test_input = {"move": Vector2.ZERO, "aim": at * T, "slots": [true, false, false, false]}
	await t.step(2)
	t.main.world.test_input = {"move": Vector2.ZERO, "aim": at * T, "slots": [false, false, false, false]}
	await t.step(50)


func _foe(at: Vector2, s: int) -> Enemy:
	var e := Enemy.make("pebble", at * T, 1)
	t.main.world.add_creature(e)
	e.make_dummy()
	Storeys.put(e, s)
	return e


## Your magic stays on your floor; from the terrace it reaches the street.
func _magic() -> void:
	Save.d.slots[0] = {"el": "steel", "form": "orb"}
	await _in(Vector2(13.4, 11.3), 1)
	Save.d.slots[0] = {"el": "steel", "form": "orb"}
	var below := _foe(Vector2(12.2, 11.3), 0)
	await _cast(Vector2(12.2, 11.3))
	t.check(below.hp == below.max, "a spell upstairs doesn't touch who is below")
	Storeys.put(below, 1)
	Run.cds[0] = 0
	await _cast(Vector2(12.2, 11.3))
	t.check(below.hp < below.max, "nor misses who is up there")
	# (the bedroom's wall)
	var out := _foe(Vector2(13.4, 14.4), 0)
	Run.cds[0] = 0
	await _cast(Vector2(13.4, 14.4))
	t.check(out.hp == out.max, "its walls stop it")
	await _in(Vector2(18.6, 12.4), 1)
	Save.d.slots[0] = {"el": "steel", "form": "orb"}
	var street := _foe(Vector2(18.6, 14.6), 0)
	Run.cds[0] = 0
	await _cast(Vector2(18.6, 14.6))
	t.check(street.hp < street.max, "from the terrace you hit who is in the street")


## It takes the stair after you, and only strikes on your floor.
func _chase() -> void:
	await _in(Vector2(11.6, 7), 1)
	var e := Enemy.make("pebble", Vector2(12.6, 11.4) * T, 1)
	e.aggro = true
	t.main.world.add_creature(e)
	var hp: float = Run.P.hp
	await t.step(30)
	t.check(e.storey == 0 and Run.P.hp >= hp, "below, it can't reach you")
	var on_stair := false
	for i in 500:
		await t.step(1)
		if not e.stair.is_empty() and not on_stair and Storeys.climb(e) > .4:
			on_stair = true
			await t.shot("storeys-chase.png")
		if e.storey == 1: break
	t.check(on_stair and e.storey == 1, "it comes up the stair after you (%s, storey %d)" % [e.position / T, e.storey])


## Saved upstairs, you wake upstairs.
func _saved() -> void:
	await _in(Vector2(13, 11.4), 1)
	await t.step(2)
	t.check(int(Save.d.storey) == 1, "the floor is saved")
	t.main.world.begin()
	await t.step(5)
	t.check(Run.P.storey == 1 and _at(Vector2(13, 11.4)), "and you are on it when you come back")
	# from the test panel
	for what in ["street", "up", "terrace", "chased"]:
		t.main.debug._floors(what)
		await t.step(10)
		t.check(Run.zone.id == "floors" and Run.P.storey == (1 if what in ["up", "terrace"] else 0) and not Run.zone.bad_step(Run.P.position, Run.P.r - 2), "%s, from the panel" % what)
	t.main.world.enter_zone("hub", Vector2(WorldData.ZONES.hub.spawn[0], WorldData.ZONES.hub.spawn[1]) if WorldData.ZONES.hub.has("spawn") else Vector2(800, 800))
	await t.step(5)
	t.check(Run.P.storey == 0 and not Storeys.on(), "elsewhere there is only the ground")

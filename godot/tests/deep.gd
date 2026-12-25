extends RefCounted
## v0.87: Stoneheart Deep, its hall, the balance and the props. Each gallery can be finished with what the mine has and
## with earth. Run one part alone: node tools/godot/test.mjs deep <part>

const PARTS := ["layout", "ride", "wrong", "pit", "boulder", "golem", "hold_still", "sand", "cart", "carry", "oneway", "balance", "rock", "magic", "props", "painted", "ceiling", "slab", "waystone", "art", "speed"]
var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await call("_" + part)
			main.world.test_input = {}


func _sq(x: float, y: float) -> Vector2: return Vector2(x, y) * DeepData.T


func _go(p: Vector2, deep := {}) -> void:
	main.world.test_input = {}
	await t.from_save("late", "deep1", p, {"deep": deep.duplicate(true), "lights": {}})
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	await t.step(2)
	Run.banner.t = 0.0


## Nobody comes from other rooms to knock you off it.
func _alone() -> void:
	for e in Run.E:
		if e.trouble == "": e.hp = 0


func _until(cond: Callable, frames: int) -> bool:
	for i in frames:
		_alone()
		# (rocks come loose beside whoever pushes, never on them)
		if Run.P.stun > 0 and Grip.pushing(): t.check(false, "nothing falls on you with your hands on it")
		if cond.call(): return true
		await t.step(1)
	return cond.call()


func _walk(way: Vector2) -> void:
	main.world.test_input = {"move": way, "slots": [false, false, false, false], "aim": Run.P.position + way * 100}


func _cast(el: String, at: Vector2, form := "orb") -> void:
	Save.d.slots[0] = {"el": el, "form": form, "inf": null, "carry": []}
	Rules.invalidate()
	Run.cds[0] = 0
	Run.P.mana = Run.P.max_mana
	Spells.cast_slot(0, at.x, at.y)


## Everything can be walked to, but the ledge; packs stand on open floor.
func _layout() -> void:
	await t.from_save("late", "deep1", _sq(60, 92), {"deep": {}})
	await t.step(2)
	var z: Zone = Run.zone
	var bad: Array = Run.E.filter(func(e): return e.trouble == "" and z.bad_step(e.position, e.r))
	t.check(bad.is_empty(), "every creature stands on open floor (%s)" % [bad.map(func(e): return e.position / 48)])
	t.check(not z.bad_step(Run.P.position, Run.P.r), "and you arrive on open floor")
	var seen := {}
	var open := [Vector2i(Run.P.position / 24)]
	seen[open[0]] = true
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var q: Vector2i = c + d
			if seen.has(q) or q.x < 0 or q.y < 0 or q.x >= 240 or q.y >= 192: continue
			var p := (Vector2(q) + Vector2(.5, .5)) * 24
			if z.bad_step(p, 12) or Heights.step(z, (Vector2(c) + Vector2(.5, .5)) * 24, p) != 0: continue
			seen[q] = true
			open.append(q)
	var spots := {"lift": [33.5, 17], "load platform": [15.5, 18], "chute lever": [36.5, 32], "plate": [95, 19], "under the slab": DeepData.DOWN.at,
		"inside of the balance's shortcut": [42.6, 33], "inside of the props' shortcut": [77.4, 33], "hall": [70, 52],
		"golems' hall": [27, 84], "track": [82, 70], "sand door": [99.6, 48.6], "inside of the golems' shortcut": [46.4, 67.6], "inside of the track's": [73.6, 67.6]}
	for k in spots: t.check(seen.has(Vector2i(_sq(spots[k][0], spots[k][1]) / 24)), "you can walk to the %s" % k)
	t.check(not seen.has(Vector2i(_sq(25, 11) / 24)), "but not to the counterweight, up on its ledge")
	t.check(not seen.has(Vector2i(_sq(46.5, 36.2) / 24)), "nor through a shut shortcut")
	t.check(not seen.has(Vector2i(_sq(103, 70) / 24)), "nor over the chasm")
	t.check(not seen.has(Vector2i(_sq(109, 48) / 24)), "nor behind the sand door")


## Beside the cart, on the side you would move it from: way is from you into it.
func _hold(way: Vector2) -> void:
	_alone()
	_walk(Vector2.ZERO)
	Run.P.position = Deep.w.cart.position - way * 66 + way.orthogonal() * 14
	await t.step(3)
	t.check(Run.talk_to == "grip", "by the cart, the button takes hold (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Grip.pushing(), "hands on it (%s, target %s, at %s, cart %s)" % [Grip.held.get("what"), Grip.target.get("what"), Run.P.position / 48, Deep.w.cart.position / 48])
	_walk(way)


func _cart() -> void:
	await _go(_sq(15.5, 27.6))
	t.check(absf(Deep.w.cart.position.y / 48 - 29.1) < .3, "the cart waits on its rails")
	await t.step(20)
	await t.shot("v087-balance.png")
	_walk(Vector2.DOWN)
	await t.step(40)
	t.check(Save.d.deep.cart == DeepData.CART_AT, "walking into it does not move it")
	await _hold(Vector2.DOWN)
	await t.step(20)
	await t.shot("v088-push.png")
	t.check(await _until(func(): return Save.d.deep.cart < 20.5, 300), "pushing takes it into the bend")
	await t.shot("v088-bend.png")
	t.check(Grip.held.way.angle_to(Vector2(1, 1)) < .1 and absf(Grip.held.way.x) > .4 and absf(Grip.held.way.y) > .4, "it turns, and you behind it (%s)" % Grip.held.way)
	t.check(absf(Run.P.position.distance_to(Deep.w.cart.position) - DeepData.CART_R * 48 - Run.P.r - GripData.GAP) < 1, "always with your hands on it")
	t.check(await _until(func(): return Save.d.deep.cart < 15, 300), "and out of it, with the same key held (%.1f)" % Save.d.deep.cart)
	var on: float = Save.d.deep.cart
	_walk(Vector2.RIGHT)
	await t.step(30)
	t.check(Save.d.deep.cart < on - .8, "or the way it goes now, which is the same (%.1f)" % Save.d.deep.cart)
	_walk(Vector2.LEFT)
	t.check(await _until(func(): return Save.d.deep.cart > 25, 900), "pulling brings it back round (%.1f)" % Save.d.deep.cart)
	_walk(Vector2.ZERO)
	await t.tap("interact")
	t.check(not Grip.busy(), "the button again lets go")
	await _hold(Vector2.DOWN)
	t.check(await _until(func(): return Save.d.deep.cart < .1, 1200), "and all the way to the chute (%.1f)" % Save.d.deep.cart)
	await t.step(3)
	main.world.test_input = {"move": Vector2.LEFT, "slots": [true, false, false, false], "aim": _sq(30, 30)}
	await t.step(2)
	t.check(not Grip.busy(), "casting lets go, to fight")
	_walk(Vector2.ZERO)
	Run.P.position = _sq(36, 31.6)
	await t.step(3)
	t.check(Run.talk_to == "deep:ore", "by the chute's lever (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Save.d.deep.ore, "the chute fills it")
	await t.step(10)
	await t.shot("v087-ore.png")
	# the chute is at its other end: it is pulled out
	await _hold(Vector2.RIGHT)
	_walk(Vector2.LEFT)
	t.check(await _until(func(): return Save.d.deep.cart > 25, 1500), "full, you pull it round the bend (%.1f)" % Save.d.deep.cart)
	await t.tap("interact")
	await _hold(Vector2.UP)
	t.check(await _until(Deep.on_load, 900), "and push it onto the platform (%.1f)" % Save.d.deep.cart)
	_walk(Vector2.ZERO)
	await t.tap("interact")


## Two loose rocks, by hand, do what the ore does; and what you carry weighs with you.
func _carry() -> void:
	await _go(_sq(9.5, 26.2))
	t.check(Run.talk_to == "grip" and Grip.target.what == "carry", "by a rock, the button lifts it (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(Grip.carrying(), "in your arms")
	await t.step(20)
	await t.shot("v088-carry.png")
	main.world.test_input = {"move": Vector2.RIGHT, "run": true, "slots": [true, false, false, false], "aim": _sq(20, 26)}
	var x: float = Run.P.x
	await t.step(30)
	t.check(not Run.P.running and Run.P.x - x < 190 * .5 * .8 and Run.P.x - x > 40, "you walk slower, and don't run (%d)" % (Run.P.x - x))
	t.check(Run.PR.is_empty() and Grip.carrying(), "nor cast")
	_walk(Vector2.ZERO)
	Run.P.position = _sq(15.5, 23)
	await t.tap("interact")
	t.check(Grip.putting(), "the button again: where?")
	await t.step(5)
	await t.shot("v088-put.png")
	Grip.cancel()
	t.check(Grip.carrying() and not Grip.putting(), "you can think again")
	Grip._set_down(_sq(15, 21))
	t.check(not Grip.busy() and Deep.load_on() == 1, "down on the platform, it weighs what you do")
	t.check(Save.d.deep.loose.has("0"), "and it will be there when you come back")
	Run.P.position = _sq(40.5, 27.2)
	await t.step(3)
	await t.tap("interact")
	Run.P.position = _sq(33.5, 17)
	await t.step(120)
	t.check(Grip.carrying() and Deep.w.bal == DeepData.SAG, "with the second in your arms you weigh double (%.2f)" % Deep.w.bal)
	Run.P.position = _sq(15.5, 23)
	await t.step(120)
	Grip._set_down(_sq(16.5, 21))
	Run.P.position = _sq(33.5, 17)
	t.check(await _until(func(): return Deep.w.bal == 1, 300), "both on the other platform: up you go")
	# a dash drops it; a hard blow, too
	await _go(_sq(29, 34.9))
	await t.tap("interact")
	t.check(Grip.carrying(), "another")
	main.world.test_input = {"move": Vector2.UP, "dash": true, "slots": [false, false, false, false], "aim": _sq(29, 20)}
	await t.step(2)
	t.check(not Grip.busy() and not Run.zone.bad_step(Run.P.position, 8), "a dash drops it beside you")
	main.world.test_input = {}


## With a controller's own buttons: X does, Y conjures, B only cancels.
func _button(b: JoyButton) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = down
		e.pressure = 1.0 if down else 0.0
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await t.step(1)


func _pad() -> void:
	await _go(_sq(9.5, 26.2))
	await _button(JOY_BUTTON_B)
	t.check(not Grip.busy() and not Conjure.is_open(), "B does nothing by itself")
	await _button(JOY_BUTTON_X)
	t.check(Grip.carrying(), "X lifts a rock")
	await _button(JOY_BUTTON_X)
	t.check(Grip.putting(), "X again: where?")
	await _button(JOY_BUTTON_B)
	t.check(Grip.carrying() and not Grip.putting(), "B: not yet")
	await _button(JOY_BUTTON_Y)
	t.check(Grip.carrying() and not Conjure.is_open(), "Y conjures nothing with your hands full")
	await _button(JOY_BUTTON_B)
	t.check(not Grip.busy(), "B lets go")
	await _button(JOY_BUTTON_Y)
	t.check(Conjure.is_open(), "Y raises the ring")
	Conjure.choose("earth")
	Conjure.choose("rock")
	await _button(JOY_BUTTON_X)
	t.check(Conjure.step() == "spot" and not Grip.busy(), "X does nothing while you choose the spot")
	await _button(JOY_BUTTON_B)
	t.check(Conjure.is_open() and Conjure.step() == "what", "B goes back a step")
	Conjure.close()
	await t.step(2)
	Controls.device = Controls.Device.KEYBOARD


## What a puzzle's piece may do: go one way only.
func _oneway() -> void:
	await _pad()
	await _go(_sq(25, 30))
	var o := {"p": _sq(25, 28)}
	Grip.things = [{"r": 24.0, "at": func() -> Vector2: return o.p, "sides": Grip.four_sides, "speed": func() -> float: return 100.0, "pull": false,
		"shift": func(way: Vector2, by: float) -> bool:
			o.p += way * by
			return true}]
	Run.P.position = o.p + Vector2(0, 40)
	await t.step(3)
	await t.tap("interact")
	t.check(Grip.pushing() and Grip.held.way == Vector2.UP, "a block is taken by the side you stand at")
	_walk(Vector2.DOWN)
	await t.step(60)
	t.check(o.p == _sq(25, 28), "one that is only pushed does not come back")
	_walk(Vector2.UP)
	await t.step(60)
	t.check(o.p.y < _sq(25, 28).y - 60, "but goes on (%d)" % (o.p.y - _sq(25, 28).y))
	var x: float = o.p.x
	_walk(Vector2.LEFT)
	await t.step(30)
	t.check(o.p.x == x, "one that only goes straight does not go aside")
	Grip.things[0].aside = true
	_walk(Vector2.ZERO)
	await t.step(2)
	for way in [Vector2.LEFT, Vector2.RIGHT]:
		x = o.p.x
		_walk(way)
		await t.step(30)
		t.check((o.p.x - x) * way.x > 30 and Grip.held.way == Vector2.UP and absf(Run.P.x - o.p.x) < 1, "one that stands free goes %s with you, still held (%d)" % ["left" if way.x < 0 else "right", o.p.x - x])
	_walk(Vector2.ZERO)
	await t.tap("interact")


func _balance() -> void:
	await _go(_sq(33.5, 21))
	_walk(Vector2.UP)
	await _until(func(): return Run.P.position.y < 17.5 * 48, 120)
	_walk(Vector2.ZERO)
	await t.step(120)
	t.check(Deep.w.bal == DeepData.SAG, "with nothing on the other end, yours goes down (%.2f)" % Deep.w.bal)
	await _go(_sq(33.5, 17), {"cart": 34.0})
	await t.step(90)
	t.check(Deep.w.bal == 0, "the empty cart weighs what you do")
	await _go(_sq(33.5, 24), {"cart": 34.0, "ore": true})
	await t.step(60)
	t.check(Deep.w.bal == 0, "the brake holds while nobody stands on the platform")
	Run.P.position = _sq(33.5, 17)
	await t.step(60)
	_walk(Vector2.DOWN)
	await t.step(60)
	t.check(Run.P.position.y < 20 * 48, "you can't walk off it halfway up")
	_walk(Vector2.ZERO)
	await t.step(60)
	t.check(Deep.w.bal == 1 and Heights.level(Run.zone, Run.P.position) == 1, "the ore lifts you to the ledge")
	await t.shot("v087-lift.png")
	_walk(Vector2.UP)
	await _until(func(): return Run.P.position.y < 11 * 48, 200)
	_walk(Vector2.LEFT)
	t.check(await _until(func(): return Run.talk_to == "deep:winch", 400), "and you walk to the counterweight")
	_walk(Vector2.ZERO)
	await t.step(20)
	await t.shot("v087-winch.png")
	await t.tap("interact")
	t.check(Deep.done("balance"), "you let it go")
	await t.step(75)
	await t.shot("v087-glance.png")
	t.check(Deep.w.gates.balance == null, "its shortcut opens")
	await t.step(180)
	t.check(not Deep.glancing() and Deep.w.lift.balance == 1.0, "a corner of the slab is up, and the view is back")
	# down by the cliff, and the platform comes back level by itself
	Run.P.position = _sq(25, 13)
	await t.step(2)
	_walk(Vector2.DOWN)
	await _until(func(): return Run.P.position.y > 16 * 48, 200)
	_walk(Vector2.ZERO)
	await t.step(180)
	t.check(Deep.w.bal == 0 and Heights.level(Run.zone, _sq(33.5, 17)) == 0, "with you down again, the platforms level out")


## Earth's way: a rock for the load.
func _rock() -> void:
	await _go(_sq(15.5, 22.6))
	main.world.test_input = {"aim": _sq(15.5, 15), "slots": [false, false, false, false]}
	await t.step(3)
	Run.P.aim = _sq(15.5, 15)
	t.conjure("earth", "create", "rock")
	await t.step(int((TroubleData.CONJURE.cast + ConjureFX.STREAM.absorb) * 60) + 30)
	Conjure.close()
	t.check(not Hearth.rock.is_empty(), "earth raises a rock")
	if Hearth.rock.is_empty(): return
	t.check(Deep.box(DeepData.LOAD).has_point(Hearth.rock.p), "on the platform in front of you (%s)" % (Hearth.rock.p / 48))
	t.check(Save.d.notes.has("hearth:rock"), "and the field notes keep it")
	await t.shot("v087-rock.png")
	Run.P.position = _sq(33.5, 17)
	t.check(await _until(func(): return Deep.w.bal == 1, 200), "it lifts you, with no cart")
	var was: Vector2 = Hearth.rock.p
	Hearth.conjure({"do": "rock", "p": _sq(33, 11)})
	await t.step(5)
	t.check(Hearth.rock.p != was and Deep.load_on() == 0, "a second rock, and the first is gone")
	# on the plate, a rock is not enough
	await _go(_sq(95, 22))
	Hearth.conjure({"do": "rock", "p": _sq(95, 19)})
	await t.step(60)
	t.check(not Deep.done("props"), "on the great plate, a rock is not enough")


## Blows roll the cart: wind away from you, its lance toward you.
func _magic() -> void:
	await _go(_sq(29, 34), {"cart": 3.5})
	_cast("wind", Deep.w.cart.position)
	await t.step(120)
	t.check(Save.d.deep.cart < 5, "an orb of wind rolls it on (%.1f)" % Save.d.deep.cart)
	var s: float = Save.d.deep.cart
	Run.P.position = Deep.w.cart.position - Vector2(190, 0)
	_cast("wind", Deep.w.cart.position, "lance")
	await t.step(120)
	t.check(Save.d.deep.cart > s, "the wind's lance brings it to you (%.1f to %.1f)" % [s, Save.d.deep.cart])
	s = Save.d.deep.cart
	_cast("fire", Deep.w.cart.position)
	await t.step(60)
	t.check(Save.d.deep.cart == s, "fire does not move it")


func _props() -> void:
	await _go(_sq(95, 24))
	await t.step(20)
	await t.shot("v087-props.png")
	for i in 3:
		Run.P.position = _sq(95, 14 if i < 2 else 24)
		_cast("steel", _sq(DeepData.PROPS[i][0], DeepData.PROPS[i][1]))
		t.check(await _until(func(): return Deep.prop_gone(i), 120), "an orb knocks out prop %d" % i)
	t.check(Deep.w.fall < 0, "three gone, and the ceiling still holds")
	Run.P.position = _sq(96, 25)
	_cast("fire", _sq(DeepData.PROPS[3][0], DeepData.PROPS[3][1]))
	await t.step(50)
	t.check(not Deep.prop_gone(3) and Deep.w.props[3].burn > 0, "fire takes a while to burn one through")
	await t.shot("v087-burn.png")
	t.check(await _until(func(): return Deep.w.fall >= 0, 200), "the last one, and the ceiling groans")
	await t.step(100)
	await t.shot("v087-creak.png")
	var hp: float = Run.P.hp
	Run.P.position = _sq(95, 31)
	t.check(await _until(func(): return Deep.done("props"), 200), "it comes down on the plate")
	t.check(Run.P.hp >= hp, "and out from under it, you are unhurt")
	await t.step(280)
	await t.shot("v087-fallen.png")
	Run.P.position = _sq(95, 26)
	await t.step(5)
	await t.shot("v087-fallen.png")
	t.check(Deep.w.lift.props == 1.0 and Deep.w.gates.props == null, "the slab's other corner lifts, and the shortcut opens")
	# staying under it
	await _go(_sq(95, 22), {"props": [0, 1, 2]})
	hp = Run.P.hp
	Deep._knock_out(3)
	await _until(func(): return Deep.done("props"), 260)
	t.check(Run.P.hp < hp * .7 and Run.P.hp > 0, "stay under it and it hurts (%d of %d)" % [Run.P.hp, hp])


func _painted() -> void:
	await _go(_sq(95, 31))
	await t.step(20)
	await t.shot("v087-painted.png")
	_cast("steel", _sq(DeepData.PROPS[4][0], DeepData.PROPS[4][1]))
	t.check(await _until(func(): return Deep.w.shut != null, 120), "a painted prop gone, and the way out comes down")
	t.check(Run.zone.bad_step(_sq(95, 37.8), 12), "it is shut")
	t.check(not Deep.done("props") and Deep.w.fall < 0, "the ceiling over the plate still holds")
	await t.step(30)
	await t.shot("v087-shut.png")
	# (this save's orbs seek: what the noise brought would draw them away)
	for e in Run.E:
		if e.trouble == "": e.hp = 0
	Run.P.position = _sq(95, 34.4)
	for i in 8:
		if Deep.w.shut == null: break
		_cast("steel", _sq(95, 37.8))
		await t.step(40)
	await t.step(3)
	t.check(Deep.w.shut == null and not Run.zone.bad_step(_sq(95, 37.8), 12), "blows clear it: you are never locked in")


func _ceiling() -> void:
	await _go(_sq(95, 29))
	_cast("steel", _sq(95, 19))
	await t.step(60)
	t.check(Deep.w.ceiling.c == 0, "only earth moves the ceiling")
	for i in 6:
		if Deep.w.fall >= 0: break
		_cast("earth", _sq(95, 19))
		await t.step(35)
	t.check(Deep.w.fall >= 0, "blows of earth bring it down from afar, props and all")
	await _until(func(): return Deep.done("props"), 260)
	t.check(Deep.done("props") and Deep._held_up() == 0, "and the plate is down")


func _slab() -> void:
	await _go(_sq(60, 62))
	await t.step(30)
	await t.shot("v087-hall.png")
	Run.P.position = _sq(60, 41)
	await t.step(3)
	t.check(Run.talk_to == "", "the slab is shut")
	await _go(_sq(60, 40.6), {"done": ["balance", "props", "track"]})
	await t.step(3)
	t.check(Run.talk_to == "", "three corners are not enough")
	await _go(_sq(60, 40.6), {"done": ["balance", "props", "track", "golems"]})
	await t.step(30)
	await t.shot("v087-open.png")
	t.check(Run.talk_to == "deep:down", "four corners up, and there is room under it (%s)" % Run.talk_to)
	await t.tap("interact")
	await t.step(3)
	t.check(Run.zone.id == "deepboss" and not Run.zone.bad_step(Run.P.position, 10), "down you go, to its hall")
	# the beat quickens
	await _go(_sq(60, 62))
	var n: int = Deep.w.beats
	await t.step(600)
	var slow: int = Deep.w.beats - n
	Save.d.deep.done = ["balance", "props"]
	n = Deep.w.beats
	await t.step(600)
	t.check(Deep.w.beats - n > slow, "the heart beats faster with each corner lifted (%d and %d in ten seconds)" % [slow, Deep.w.beats - n])


func _waystone() -> void:
	await _go(_sq(60, 70))
	_walk(Vector2.UP)
	t.check(await _until(func(): return not Save.d.deep.way.is_empty(), 300), "the waystone wakes as you pass")
	_walk(Vector2.ZERO)
	main.world.enter_zone("deepboss", Vector2(1104, 2064))
	await t.step(2)
	Run.P.hp = 0
	await t.step(2)
	main.world.respawn()
	await t.step(2)
	t.check(Run.zone.id == "deep1" and Run.P.position.distance_to(Deep.at(DeepData.WAKE)) < 60, "falling below, you wake beside it")


## The track: climb in, set the second switch from the cart, jump, and the cart is the weight.
func _ride() -> void:
	await _go(_sq(78, 62.9), {"sw": [true, false]})
	await t.step(20)
	await t.shot("v089-track.png")
	t.check(Run.talk_to == "deep:ride", "by the cart, climb in (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(DeepSouth.riding(), "you are in it")
	_walk(Vector2.ZERO)
	t.check(await _until(func(): return Deep.w.ride.s > 36, 900), "down and round")
	t.check(Run.P.position.distance_to(DeepSouth.cart_at()) < 8, "you with it")
	await t.shot("v089-ride.png")
	# the second one, from the cart
	t.check(await _until(func(): return Deep.w.ride.s > 44, 300), "out over the chasm")
	await t.tap("interact")
	t.check(DeepSouth.riding(), "nobody jumps over the drop")
	await _cast("fire", Deep.at(DeepData.SWITCHES[1]))
	t.check(await _until(func(): return Save.d.deep.sw[1], 60), "an orb throws the switch")
	t.check(await _until(func(): return Deep.w.ride.s > 62, 300), "over")
	await t.tap("interact")
	t.check(not DeepSouth.riding() and not Run.zone.bad_step(Run.P.position, 10), "and you jump out")
	var hp: float = Run.P.hp
	t.check(await _until(func(): return Deep.done("track"), 300), "it goes into the pit without you")
	t.check(Run.P.hp >= hp - 1, "unhurt")
	await t.step(200)
	await t.shot("v089-pit.png")
	t.check(Crossing.live.list.any(func(c): return c.p.distance_to(Deep.at(DeepData.GANGWAY)) < 2 and c.k >= 1), "a gangway lies over the chasm")
	Run.P.position = _sq(97.6, 63.5)
	await t.step(20)
	await t.shot("v089-gangway.png")
	_walk(Vector2.LEFT)
	t.check(await _until(func(): return Run.P.x < 90 * 48, 300), "and it takes you back")
	_walk(Vector2.ZERO)


func _wrong() -> void:
	# the first switch wrong: the near dead end, and it comes back by itself
	await _go(_sq(78, 62.9), {"sw": [false, false]})
	await t.tap("interact")
	t.check(await _until(func(): return Deep.w.ride.mode == "dead", 900), "a dead end")
	t.check(not DeepSouth.riding() and Run.P.x < 92 * 48 and not Run.zone.bad_step(Run.P.position, 10), "thrown out beside it")
	Run.P.position = _sq(80, 66)
	t.check(await _until(func(): return Deep.w.ride.mode == "wait", 900), "the chain hauls it back")
	# from the ground, the first switch can be hit before you set off
	Run.P.position = _sq(87.4, 79.4)
	await _cast("frost", Deep.at(DeepData.SWITCHES[0]))
	t.check(await _until(func(): return Save.d.deep.sw[0], 60), "the first switch, from the ground")
	Run.P.position = _sq(78, 62.9)
	await t.step(3)
	await t.tap("interact")
	t.check(await _until(func(): return Deep.w.ride.mode == "dead", 1200), "the second wrong: the far dead end")
	t.check(Run.P.x > 96 * 48, "you are across")
	await t.step(400)
	t.check(Deep.w.ride.mode == "dead", "it waits for you there")
	Run.P.position = Deep.w.ride.body.position + Vector2(-70, 0)
	await t.step(3)
	t.check(Run.talk_to == "deep:haul", "climb in again (%s)" % Run.talk_to)
	await t.tap("interact")
	t.check(await _until(func(): return Deep.w.ride.mode == "wait", 1500), "and it takes you back")
	t.check(Run.P.x < 90 * 48 and not DeepSouth.riding(), "to where you set off")
	# you leave the game over there
	await _go(_sq(100, 80))
	await t.step(5)
	t.check(Deep.w.ride.mode == "dead" and Deep.w.ride.body.position.x > 96 * 48, "coming back to the game across the chasm, the cart is there for you")
	# to the last: down with it, hurt
	await _go(_sq(78, 62.9))
	Save.d.deep.sw = [true, true]
	Run.P.position = _sq(78, 62.9)
	await t.step(3)
	await t.tap("interact")
	Run.P.hp = Run.P.max
	t.check(await _until(func(): return Deep.done("track"), 1500), "sitting in it to the end works too")
	t.check(Run.P.hp < Run.P.max * .85 and Run.P.hp > 0, "but hurts (%d of %d)" % [Run.P.hp, Run.P.max])


## On foot: the chasm answers earth as Stormcrag's does, and a rock in the basket is weight enough.
func _pit() -> void:
	await _go(_sq(91, 68))
	t.conjure("earth", "create", "crossing")
	t.check(await _until(func(): return Crossing.live.list.any(func(c): return c.k >= 1), 500), "earth closes the chasm")
	await t.shot("v089-closed.png")
	_walk(Vector2.RIGHT)
	t.check(await _until(func(): return Run.P.x > 98 * 48, 400), "you walk over")
	_walk(Vector2.ZERO)
	Run.P.position = Deep.at(DeepData.PIT)
	await t.step(30)
	t.check(not Deep.done("track") and Deep.w.basket > 0, "the basket gives a little under you")
	Run.P.position = _sq(106, 65.4)
	Conjure.open()
	if Conjure.step() == "where": Conjure.choose("here")
	Conjure.choose("earth")
	Conjure.choose("rock")
	Conjure.put(Deep.at(DeepData.PIT))
	t.check(await _until(func(): return Deep.done("track"), 300), "a rock takes it down")
	t.check(Hearth.rock.is_empty(), "and goes with it")


## The corridor: the boulder hits, a niche is safe, a rock of yours holds it.
func _boulder() -> void:
	await _go(_sq(28, 59.8))
	Run.P.hp = Run.P.max
	t.check(await _until(func(): return Deep.w.boulder.x > 24, 600), "it comes")
	await t.shot("v089-boulder.png")
	t.check(await _until(func(): return Run.P.hp < Run.P.max * .8, 200), "and runs you over")
	await _until(func(): return Deep.w.boulder.x < 0, 300)
	Run.P.position = _sq(31.4, 55.8)
	Run.P.hp = Run.P.max
	await _until(func(): return Deep.w.boulder.x > 38, 900)
	t.check(Run.P.hp >= Run.P.max - 1, "in a niche it goes by")
	await _until(func(): return Deep.w.boulder.x < 0, 300)
	var e: Enemy = main.world.add_creature(Enemy.make("golem", _sq(30, 59.8), 5))
	var was: float = e.hp
	e.stun = 20
	await _until(func(): return Deep.w.boulder.x > 38, 900)
	t.check(not is_instance_valid(e) or e.hp < was * .6, "it crushes creatures as well")
	if is_instance_valid(e): e.hp = 0
	await _until(func(): return Deep.w.boulder.x < 0, 300)
	Run.P.position = _sq(25, 55.6)
	Hearth.conjure({"do": "rock", "p": _sq(22, 59.8)})
	await _until(func(): return Deep.w.boulder.x > 5, 600)
	await t.step(300)
	t.check(Deep.w.boulder.still and Deep.w.boulder.x < 20, "a raised rock holds it (%.1f)" % Deep.w.boulder.x)
	Run.P.position = _sq(30, 59.8)
	Run.P.hp = Run.P.max
	await t.step(60)
	t.check(Run.P.hp >= Run.P.max - 1, "and you walk on")


func _golem() -> void:
	await _go(_sq(27, 70))
	Run.P.iframes = 99
	for k in 200:
		if Deep.w.gol.e != null: break
		await t.step(1)
	t.check(Deep.w.gol.e != null, "a golem wakes")
	Run.P.position = _sq(20, 75)
	var g: Enemy = Deep.w.gol.e
	await t.step(100)
	Run.P.iframes = 99
	await t.shot("v089-golem.png")
	t.check(is_instance_valid(g) and g.hp > 0, "and stays up")
	# it follows you onto the plate by itself
	Run.P.position = _sq(28.5, 78)
	var came := false
	for k in 900:
		Run.P.iframes = 99
		if DeepSouth.on_plate(g.position):
			came = true
			break
		await t.step(1)
	t.check(came, "it follows you onto the plate")
	await t.step(20)
	await t.shot("v089-lure.png")
	# down outside the plate: it stays there, and the next one wakes
	g.position = _sq(14, 84)
	g.hp = 0
	await t.step(5)
	t.check(Deep.w.gol.bodies.size() == 1 and not Deep.done("golems"), "it falls outside, and lies there")
	for k in 300:
		if Deep.w.gol.e != null: break
		await t.step(1)
	t.check(Deep.w.gol.e != null and Deep.w.gol.e != g, "another one wakes")
	# on its feet it only shakes the plate
	g = Deep.w.gol.e
	for k in 100:
		Run.P.iframes = 99
		g.position = Deep.at(DeepData.WEIGH) + Vector2(20, 0)
		g.stun = 0
		await t.step(1)
	t.check(not Deep.done("golems"), "standing on the plate, it only shakes it")
	g.hp = 0
	await t.step(60)
	await t.shot("v089-plate.png")
	for k in 200:
		if Deep.done("golems"): break
		await t.step(1)
	t.check(Deep.done("golems"), "down on the plate, it is the weight")
	await t.step(230)
	t.check(Deep.w.gol.e == null and Deep.w.gates.golems == null, "no more of them, and the shortcut is open")


## Held still on it, a golem weighs as much; and so do enough rocks.
func _hold_still() -> void:
	await _go(_sq(27, 70))
	for k in 200:
		if Deep.w.gol.e != null: break
		await t.step(1)
	var g: Enemy = Deep.w.gol.e
	g.position = Deep.at(DeepData.WEIGH)
	Run.P.iframes = 99
	Run.P.position = _sq(27, 70)
	for k in 200:
		g.st.plant = 1.0
		await t.step(1)
	t.check(Deep.done("golems") and g.hp > 0, "rooted on the plate, a golem brings it down alive")
	await _go(_sq(27, 72))
	Grip.add_rock(Deep.at(DeepData.WEIGH) + Vector2(-60, 0), 29, 2)
	for k in 2: Grip.add_rock(Deep.at(DeepData.WEIGH) + Vector2(40, -60 + 120 * k), 22, 1)
	await t.step(240)
	t.check(not Deep.done("golems"), "a few rocks are not enough")


func _sand() -> void:
	await _go(_sq(98, 49))
	await t.step(30)
	await t.shot("v089-sand.png")
	for el in ["water", "earth", "wind", "fire"]:
		await _cast(el, Deep.at(DeepData.TANK))
		await t.step(50)
	t.check(not Save.d.deep.sand and Deep.w.door != null, "nothing else fills it")
	for k in 4:
		if Save.d.deep.sand: break
		await _cast("sand", Deep.at(DeepData.TANK))
		await t.step(50)
	t.check(Save.d.deep.sand, "sand does")
	await t.step(150)
	t.check(Deep.w.door == null, "the door is up")
	await t.shot("v089-door.png")
	_walk(Vector2.RIGHT)
	Run.P.position = _sq(99.6, 48)
	t.check(await _until(func(): return Run.talk_to == "chest:deep", 300), "the chest is inside (%s)" % Run.talk_to)
	_walk(Vector2.ZERO)
	# and it stays open
	var d: Dictionary = Save.d.deep.duplicate(true)
	await _go(_sq(98, 48), d)
	t.check(Deep.w.door == null and Deep.w.tank.e == null, "it stays open")


## v0.98: the Cartographer's pieces fit the places the game gives them, and your hands are on what you hold.
func _art() -> void:
	await _go(_sq(15.5, 25))
	var r: Dictionary = MineArt.info().rails
	var off := 0.0
	for q in r["rail-balance"].lines[0]:
		var best := 1e9
		for k in 240: best = minf(best, Deep.rail_at(DeepData.RAILS, k * .15).distance_to(Vector2(q[0], q[1]) * DeepData.T))
		off = maxf(off, best)
	t.check(off < 6, "the balance's rails run where the cart does (%.1f)" % off)
	off = 0.0
	for i in 3:
		var path: Array = DeepSouth.route(i != 1, i != 2)
		for q in r["rail-track"].lines[i]:
			var best := 1e9
			for k in 500: best = minf(best, Deep.rail_at(path, k * .15).distance_to(Vector2(q[0], q[1]) * DeepData.T))
			if q[1] < (99 if i == 0 else DeepData.DEAD[i - 1][1]): off = maxf(off, best)
	t.check(off < 6, "and the track's, dead ends and all (%.1f)" % off)
	t.check(MineArt.outline("rock-1").size() > 5, "a rock's mark is traced from its picture")
	for race in ["human", "elf", "dwarf", "halfling", "orc"]:
		for v in ["push1", "push2", "push3", "carry1", "carry2"]:
			if Player.palm(race, v, "right").y > -20 or not ResourceLoader.exists("res://assets/people/mage-%sred-ash2-%s.png" % ["" if race == "human" else race + "-", v]): t.check(false, "%s has no %s" % [race, v])
	Grip.press()
	await t.step(4)
	if not Grip.pushing():
		Run.P.position = Deep.cart_at(Deep._d().cart) - Deep.rail_dir(Deep._d().cart) * 58
		await t.step(4)
		Grip.press()
		await t.step(4)
	await t.step(30)      # (the book goes to the belt first)
	t.check(Grip.pushing() and Run.P.pose == "push", "both hands on the cart (%s)" % Run.P.pose)


func _speed() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for q in [[60, 58], [15.5, 25], [27, 74], [88, 78]]:
		await _go(_sq(q[0], q[1]))
		await t.step(60)
		var n := 0
		var a := Time.get_ticks_usec()
		while Time.get_ticks_usec() - a < 2000000:
			await t.get_tree().process_frame
			n += 1
		print("    %s: %.0f frames a second" % [q, n / 2.0])
		t.check(n / 2.0 > 100, "it runs fast enough")

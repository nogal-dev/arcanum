extends RefCounted
## Madda's kilns (docs/capital-hornos.md): the three breaths, how the gust of a nova reaches each, the three rounds, every
## element, what your nova's own milestones change, and what stays afterwards.

var t
const T := 48.0
const PARTS := ["ask", "lags", "rounds", "flames", "elements", "better", "after", "sights", "film"]
const SPOT := Vector2(49.41, 69.63)


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if part == "film" and not only.has("film"): continue       # (pictures for the docs, only when asked for)
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(kilns := {}, at := SPOT, save := "late", el := "fire") -> void:
	t.main.world.test_input = {}
	var q := {"q1": {"state": "done", "n": 12}}
	if not kilns.is_empty(): q.kilns = {"state": "active" if kilns.state == "on" else kilns.state, "n": 0}
	await t.from_save(save, "workshops", at * T, {"kilns": kilns, "quests": q, "lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": [], "slept": -1e9}, "notes": []})
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	Save.d.slots[0] = {"el": el, "form": "nova"}


func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)


func _shot(file: String) -> void:
	t.main.world.test_input = {}
	await t.shot(file)


func _until(what: Callable, most := 900) -> bool:
	for k in most:
		if what.call(): return true
		await t.step(1)
	return false


## Lets a nova go from a place, and waits until its gust is over.
func _blow(at: Vector2, el := "", wait := true) -> void:
	if el != "": Save.d.slots[0] = {"el": el, "form": "nova"}
	Run.P.position = at * T
	Run.P.mana = Run.P.max_mana
	for i in 4: Run.cds[i] = 0.0
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": at * T + Vector2(0, 40)}
	await t.step(1)
	t.main.world.test_input = {}
	if wait: await _until(func(): return Kilns.w.gust.is_empty())


func K(i: int) -> Dictionary: return Kilns.w.k[i]
func _apart() -> float: return maxf(absf(K(0).ph - K(1).ph), absf(K(0).ph - K(2).ph))


## Waits for the moment the three begin to draw in.
func _in_breath() -> void: await _until(func(): return K(0).ph > .98 or K(0).ph < .02)


func _ask() -> void:
	await _in({}, Vector2(51.41, 73.19))
	t.check(Run.people.has("potter") and (Run.people.potter.at as Vector2).distance_to(Kilns.sq(KilnData.MADDA)) < 40, "Madda is in her yard")
	t.check(_apart() > .05, "the three breathe each at its own pace")
	await _in({}, Vector2(51.41, 73.19))
	t.main.dialog.open("potter")
	await t.step(3)
	await _choose(0)
	t.check(Kilns.state() == "on" and Save.d.quests.kilns.state == "active", "you take the work")
	t.check(K(2).asleep and not K(0).asleep, "the old one sleeps for now")
	t.check(Quests.def("kilns").giver == "potter" and Commission.now("kilns") == KilnData.NOW.rounds[0], "and the Journal says what to do")


func _lags() -> void:
	await _in({"state": "on", "round": 1, "el": ""})
	var l := Kilns.lags(SPOT * T)
	t.check(l.values().max() < .03, "from the place, the three at once (%.3f s)" % l.values().max())
	t.check(Kilns.lags(Vector2(50.78, 69.21) * T).values().max() > KilnData.TOL, "the middle of the three mouths is not it")
	var n := 0
	var free := true
	for x in range(470, 520, 2):
		for y in range(680, 725, 2):
			var p := Vector2(x, y) / 10.0
			if Kilns.lags(p * T).values().max() > KilnData.TOL: continue
			n += 1
			var k := PhysicsPointQueryParameters2D.new()
			k.position = p * T
			k.collision_mask = Zone.L_WALK
			if not Run.zone.get_world_2d().direct_space_state.intersect_point(k, 1).is_empty(): free = false
	t.check(n * .04 > .8 and n * .04 < 2.0 and free, "there is about one square of ground that will do, all of it free (%.2f)" % (n * .04))
	await _blow(SPOT, "fire", false)
	await t.step(20)
	var g: Dictionary = Kilns.w.gust
	t.check(absf(g.r - KilnData.PACE * g.t) < 1, "the gust goes at its own pace")
	await _until(func(): return g.got.size() == 3)
	t.check(g.got.values().max() - g.got.values().min() < .05, "and gets to the three at the same time (%s)" % [g.got])


func _rounds() -> void:
	await _in({"state": "on", "round": 0, "el": ""})
	await _blow(Vector2(49.35, 67.23))
	t.check(Save.d.kilns.round == 0 and Kilns.w.then == "" and Run.people.potter.say == Kilns.T(KilnData.BARKS.late[0]).format({"kiln": Kilns.T(KilnData.NAMES[1])}), "closer to the left one, the right one gets it late, and she says so")
	t.check(Kilns.w.tried.size() == 1, "the yard remembers where")
	await _blow(Vector2(50.53, 69.04))
	t.check(Kilns.w.then == "round" and is_equal_approx(K(0).ph, K(1).ph), "as far from one as from the other, the two breathe together")
	await _until(func(): return Save.d.kilns.round == 1)
	t.check(Save.d.kilns.round == 1 and not K(2).asleep, "the old one wakes")
	await _blow(Vector2(51.23, 68.55))
	t.check(Kilns.w.then == "", "from the middle it doesn't do")
	t.check(Run.people.potter.say.contains(Kilns.T(KilnData.NAMES[2])), "the old one gets it late (%s)" % Run.people.potter.say)
	await _blow(SPOT)
	t.check(Kilns.w.then == "round" and _apart() < .001, "nearer its mouth, all three breathe together")
	await _until(func(): return Save.d.kilns.round == 2)
	# the big fire
	await _until(func(): return K(0).ph > .5 and K(0).ph < .55)
	Run.P.position = Vector2(50.37, 72.22) * T
	Run.P.iframes = 9.0
	await _blow(SPOT)
	t.check(Kilns.w.lv == 0, "blown as they let it out, nothing")
	for k in 3:
		await _in_breath()
		Run.P.iframes = 3.0
		await _blow(SPOT, ["fire", "wind", "lightning"][k])
		t.check(Kilns.w.lv == k + 1, "as they draw in, the fire goes up a colour (%d)" % Kilns.w.lv)
		Run.P.position = Vector2(50.34, 72.44) * T
	t.check(Kilns.w.fin >= 0 and Save.d.kilns.has("run"), "white, and kept already")
	await _until(func(): return Kilns.state() == "ready")
	t.check(Kilns.state() == "ready" and Save.d.kilns.el == "lightning" and Save.d.quests.kilns.state == "ready", "the tiles are out, with the last gust's element")
	var was: float = Save.d.xp.nova
	var lv := Rules.level_of("nova")
	t.main.dialog.open("potter")
	await t.step(3)
	await _choose(0)
	t.check(Kilns.state() == "done" and Rules.level_of("nova") == lv + 1 and Save.d.xp.nova > was, "and Madda teaches you one level of the nova")


func _flames() -> void:
	await _in({"state": "on", "round": 2, "el": ""})
	Kilns.w.lv = 2
	var hp: float = Run.P.hp
	Run.P.position = SPOT * T
	await _until(func(): return Kilns.w.sing > 0)
	t.check(Kilns.w.sing > 0 and Kilns.w.lv == 1, "in the way of the flames, the fire loses a colour")
	await t.step(20)
	t.check(Run.P.position.distance_to(SPOT * T) > 25 and Run.P.hp >= hp, "they throw you back, and cost no health (%.0f)" % Run.P.position.distance_to(SPOT * T))
	Kilns.w.lv = 2
	Kilns.w.sing = -9.0
	Run.P.position = Vector2(50.34, 72.44) * T
	await _in_breath()
	await _until(func(): return K(0).ph > .95)
	t.check(Kilns.w.sing < 0 and Kilns.w.lv == 2, "there is a gap to step into, between two of them")
	# gone for a while, the fire starts again
	Run.P.position = Vector2(66, 90) * T
	await t.step(200)
	t.check(Kilns.w.lv == 0 and Kilns.state() == "on", "leave the yard, and the round begins again")


func _elements() -> void:
	for el in KilnData.STOKE:
		await _in({"state": "on", "round": 1, "el": ""})
		await _blow(SPOT, el)
		t.check(Kilns.w.then == "round", "%s feeds a fire" % el)
	for el in KilnData.NOT:
		await _in({"state": "on", "round": 1, "el": ""})
		await _blow(SPOT, el, false)
		await _until(func(): return Kilns.w.gust.is_empty() or Kilns.w.gust.a < 1)
		t.check(Kilns.w.then == "", "%s doesn't" % el)
		var what: String = KilnData.NOT[el]
		var ok := false
		match what:
			"out": ok = K(0).out and K(1).out and K(2).out and Kilns.w.fix.size() == 3
			"choke": ok = K(0).choke > 0 and K(2).choke > 0
			"burn": ok = K(0).flash == 0 and K(1).flash == 0 and K(2).flash == 0
			"clang": ok = K(0).flash > 0 and not K(0).out
		t.check(ok, "it does what it would do: %s" % what)
		t.check(Run.people.potter.say == Kilns.T(KilnData.BARKS[el][0]), "and Madda has a word for it")
		if el == "water":
			await _shot("kilns-out.png")
			await _until(func(): return Kilns.w.fix.is_empty(), 1800)
			t.check(Kilns.w.fix.is_empty() and not K(0).out and not K(1).out and not K(2).out, "she goes round and lights the three again")


func _better() -> void:
	# a wider nova is a bigger flame, but the gust goes at the same pace; a second one that follows by itself adds nothing
	await _in({"state": "on", "round": 1, "el": ""})
	Save.d.xp.nova = Rules.cum_of("nova")[mini(30, Rules.cum_of("nova").size() - 1)]
	Rules.invalidate()
	await _blow(SPOT, "fire", false)
	await t.step(45)
	t.check(Kilns.w.tried.size() == 1, "one nova, one gust, whatever follows it")
	await _until(func(): return Kilns.w.gust.is_empty())
	t.check(Kilns.w.then == "round", "and a grown nova does it from the same place")
	# from where you aim, with the rune of distance
	await _in({"state": "on", "round": 1, "el": ""})
	Kilns.gust("fire", {"at": SPOT * T})
	Run.P.position = Vector2(51.84, 74.84) * T
	await _until(func(): return Kilns.w.gust.is_empty())
	t.check(Kilns.w.then == "round", "blown from where you aim, it counts from there")
	# walls stop it
	await _in({}, Vector2(42.3, 65.45))
	await _blow(Vector2(42.3, 65.45), "fire", false)
	t.check(Kilns.w.gust.far[61] < 60 and Kilns.w.gust.far[13] > 150, "it doesn't go through her house (%d, %d)" % [Kilns.w.gust.far[61], Kilns.w.gust.far[13]])


func _after() -> void:
	await _in({"state": "on", "round": 2, "el": "wind", "run": true})
	t.check(Kilns.state() == "ready" and Save.d.quests.kilns.state == "ready", "whoever left while the big fire burned finds it done")
	await _in({"state": "done", "round": 2, "el": "wind"})
	t.check(_apart() < .001, "afterwards the three breathe together, for good")
	await _blow(Vector2(53.0, 73.5))
	await _until(func(): return K(0).ph < .02)
	t.main.dialog.open("potter")
	await t.step(3)
	await _choose(0)
	t.check(Kilns.w.practice and Kilns.big(), "and you can blow whenever you like")
	for state in ["", "done"]:
		await _in({} if state == "" else {"state": "done", "round": 2, "el": "wind"}, Vector2(91.5, 80.5))
		var p: Sprite2D = null
		for s in Run.zone.find_child("Roofs", true, false).find_children("*", "Sprite2D", true, false): if s.name == "Patch": p = s
		t.check(p != null and p.texture.resource_path.contains("tiles" if state == "done" else "tarp"), "on the canteen's roof, %s" % ("your tiles" if state == "done" else "a cloth over the leaks"))
		t.main.dialog.open("canteen_cook")
		await t.step(2)
		t.check(t.main.dialog.visible, "and Hollis has something to say of it")
		await _choose(0)
		Run.quiet = true
		await _shot("kilns-roof-" + ("after.png" if state == "done" else "before.png"))
		Run.quiet = false


func _sights() -> void:
	Run.quiet = true
	await _in({}, Vector2(52.4, 74.4))
	await _until(func(): return K(0).ph > .55 and K(0).ph < .6)
	await _shot("kilns-idle.png")
	await _in({"state": "on", "round": 1, "el": ""})
	await _until(func(): return K(0).ph > .1 and K(0).ph < .15)
	await _blow(SPOT, "wind", false)
	await t.step(34)
	await _shot("kilns-gust.png")
	await t.step(8)
	await _shot("kilns-throat.png")
	await _until(func(): return K(0).ph > .6 and K(0).ph < .65 and _apart() < .01)
	await _shot("kilns-together.png")
	await _in({"state": "on", "round": 2, "el": ""}, Vector2(50.34, 72.44))
	for lv in [1, 2, 3]:
		Kilns.w.lv = lv
		Kilns.w.hot = float(lv)
		await _in_breath()
		await _until(func(): return K(0).ph > .2 and K(0).ph < .3)
		if lv == 2: await _shot("kilns-in.png")
		await _until(func(): return K(0).ph > .62 and K(0).ph < .66)
		await _shot("kilns-big%d.png" % lv)
	await _in({"state": "ready", "round": 2, "el": "fire"}, Vector2(52.4, 76.2))
	await _shot("kilns-ready.png")
	Run.quiet = false


var _kept: Array = []
var _tick := 0

## Keeps a frame every 6 steps, small and in memory (they are written at the end).
func _keep_frame() -> void:
	if Engine.get_physics_frames() - _tick < 6: return
	_tick = Engine.get_physics_frames()
	var im: Image = t.main.get_viewport().get_texture().get_image()
	im.resize(960, 600, Image.INTERPOLATE_BILINEAR)
	_kept.append(im)


func _walk(to: Vector2) -> void:
	for k in 300:
		var d: Vector2 = to * T - Run.P.position
		if d.length() < 5: break
		t.main.world.test_input = {"move": d.normalized() * minf(1, d.length() / 30), "aim": to * T + d}
		await t.step(1)
	t.main.world.test_input = {}


func _cast_here(el: String) -> void:
	Save.d.slots[0] = {"el": el, "form": "nova"}
	Run.P.mana = Run.P.max_mana
	Run.cds[0] = 0.0
	t.main.world.test_input = {"slots": [true, false, false, false], "aim": Run.P.position + Vector2(40, 0)}
	await t.step(2)
	t.main.world.test_input = {}


## For the docs, and to look at the breathing: test/kf-<n>.jpg, played as you would.
func _film() -> void:
	Run.quiet = true
	t.main.hud.visible = false
	await _in({"state": "on", "round": 1, "el": ""}, Vector2(52.0, 71.6))
	await t.step(70)
	RenderingServer.frame_post_draw.connect(_keep_frame)
	await t.step(60)
	await _cast_here("wind")
	await t.step(110)
	await _walk(SPOT)
	await t.step(10)
	await _cast_here("wind")
	await _until(func(): return Save.d.kilns.round == 2)
	await t.step(20)
	for k in 3:
		await _until(func(): return K(0).ph > .9 or K(0).ph < .1)
		await _cast_here("fire")
		await _until(func(): return Kilns.w.lv == k + 1, 120)
		await t.step(12)
		await _walk(Vector2(52.4, 74.6))
		await _until(func(): return K(0).ph > .8, 400)
		if k < 2: await _walk(SPOT)
	await t.step(150)
	RenderingServer.frame_post_draw.disconnect(_keep_frame)
	for i in _kept.size(): _kept[i].save_jpg("res://../test/kf-%03d.jpg" % i, .93)
	print("frames ", _kept.size())
	t.main.hud.visible = true
	Run.quiet = false

extends Node
## Runs one test script from tests/ (godot --path godot -- --test <name>), then quits with its result.
## A test is a script with `func run(t) -> void` (it may await); t is this runner, with the hooks of the browser's
## window.__t: new_game, step (run physics frames), press/release actions, stick, teleport, shot (screenshot), check.

var main: Node
var failures := 0
var checks := 0


func start(m: Node, test_name: String) -> void:
	main = m
	await get_tree().process_frame
	var path := "res://tests/%s.gd" % test_name
	if not ResourceLoader.exists(path):
		printerr("No test named '%s' (looked for %s)." % [test_name, path])
		get_tree().quit(2)
		return
	Hits.show = OS.get_environment("HITS") == "1"      # (where blows land, painted over every picture; HITS=off: old circles)
	Hits.on = OS.get_environment("HITS") != "off"
	Dress.only = 0                                     # (creatures with their first look; the `dress` test shows both)
	var test = load(path).new()
	print("== test ", test_name)
	await test.run(self)
	print("== %s: %d checks, %d failed" % [test_name, checks, failures])
	get_tree().quit(1 if failures else 0)


## A fresh game in slot 3 in the given zone and place, playing.
func new_game(zone := "quarry", at := Vector2.ZERO, race := "human") -> void:
	Save.delete_slot(3)
	Save.load_slot(3)
	Save.d.started = true
	Save.d.race = race
	Save.d.robe = "purple"
	Save.d.name = "Test Mage"
	Save.d.zone = zone
	var p := at
	if p == Vector2.ZERO:
		var s = WorldData.ZONES[zone].get("spawn")
		p = Vector2(s[0], s[1])
	Save.d.px = p.x
	Save.d.py = p.y
	Save.d.zoneVer = WorldData.ZONES[zone].get("ver", 0)
	main.menus.hide()
	_close_book()
	Run.mode = "play"
	main.world.begin()
	await step(2)


## Begin a test straight from a test save in godot/tests/saves/<name>.json, so a check never has to play its way
## to the situation it needs. A test save holds only what differs from a new game, plus two shorthands:
## "mastery": every element and form at that level; "levels": {id: level} for some of them; "milestones": 0 or 1,
## every milestone and choice on that option.
## zone and at put you somewhere else than the save says; extra overrides any field.
func from_save(name: String, zone := "", at := Vector2.ZERO, extra := {}) -> void:
	var path := "res://tests/saves/%s.json" % name
	var s = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not s is Dictionary:
		check(false, "test save %s exists" % name)
		return
	s.merge(extra, true)
	s.started = true
	if zone != "": s.zone = zone
	var z: Dictionary = WorldData.ZONES[s.get("zone", "hub")]
	var p := at
	if p == Vector2.ZERO and (zone != "" or not s.has("px")): p = Vector2(z.spawn[0], z.spawn[1]) if z.has("spawn") else Vector2(700, 860)
	if p != Vector2.ZERO:
		s.px = p.x
		s.py = p.y
	s.zoneVer = z.get("ver", 0)
	var mastery = s.get("mastery")
	var picks = s.get("milestones")
	var levels: Dictionary = s.get("levels", {})
	s.erase("levels")
	s.erase("mastery")
	s.erase("milestones")
	Save.delete_slot(3)
	Save.use(s, 3)
	if mastery != null:
		for id in Magic.ALL_IDS: Save.d.xp[id] = maxf(Save.d.xp[id], Rules.xp_for_level(id, mini(int(mastery), Magic.deep_max(id))) + 1)
		Save.d.seen = Magic.ALL_IDS.duplicate()
	for id in levels:
		Save.d.xp[id] = Rules.xp_for_level(id, int(levels[id])) + 1
		if not Save.d.seen.has(id): Save.d.seen.append(id)
	if picks != null:
		for id in Magic.ALL_IDS:
			for m in Magic.def(id).miles: Save.d.picks["%s:m%d" % [id, m[0]]] = int(picks)
			for L in Magic.choice_levels(id): Save.d.picks["%s:%d" % [id, L]] = int(picks)
	Rules.invalidate()
	main.menus.hide()
	_close_book()
	Run.mode = "play"
	main.world.begin()
	await step(2)


func _close_book() -> void:
	main.book.mode = ""
	main.book.hide()
	Kit.clear(main.book)
	Run.quiet = false


## Press and let go of an action as a real key would: an input event the game's handlers see.
func tap(action: String) -> void:
	for down in [true, false]:
		var e := InputEventAction.new()
		e.action = action
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()  # (now, not at the next drawn frame, which may come late)
		await step(1)


func player() -> Player: return main.world.player


## Run n physics frames.
func step(n: int) -> void:
	for i in n: await get_tree().physics_frame


func press(action: String, strength := 1.0) -> void: Input.action_press(action, strength)
func release(action: String) -> void: Input.action_release(action)
func release_all() -> void:
	for a in Controls.DEFAULTS: Input.action_release(a)
	main.world.test_input = {}


## Open the ring and choose, step by step as a player does, until the circle starts to form: the first thing this
## element can do here with this verb (or the one with this id).
func conjure(el: String, verb := "create", id := "") -> void:
	Conjure.close()
	Conjure.open()
	var can: Array = Run.conj.all.get(el, []).filter(func(o): return o.id == id if id != "" else o.verb == verb)
	if Conjure.step() == "where": Conjure.choose(can[0].place if can.size() else Run.conj.places[0])
	if Conjure.step() == "element": Conjure.choose(el)
	Conjure.choose(can[0].id if can.size() else "try")
	if Conjure.step() == "spot": Conjure.put(can[0].p)


## Pretend the last input came from this device.
func use_device(dev: Controls.Device) -> void: Controls.device = dev


func teleport(p: Vector2) -> void:
	player().position = p
	player().kx = 0
	player().ky = 0
	player().slide = Vector2.ZERO


## Save a screenshot to the repo's test/ folder (git-ignored).
func shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../test"))
	var out := ProjectSettings.globalize_path("res://../test/" + file)
	img.save_png(out)
	print("   screenshot ", out)


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok: failures += 1
	print("   %s %s" % ["ok  " if ok else "FAIL", what])


## Is v within tol of want? Prints both.
func near(v: float, want: float, tol: float, what: String) -> void:
	check(absf(v - want) <= tol, "%s: %.2f (want %.2f ± %.2f)" % [what, v, want, tol])

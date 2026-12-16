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
	main.title.hide()
	Run.mode = "play"
	main.world.begin()
	await step(2)


func player() -> Player: return main.world.player


## Run n physics frames.
func step(n: int) -> void:
	for i in n: await get_tree().physics_frame


func press(action: String, strength := 1.0) -> void: Input.action_press(action, strength)
func release(action: String) -> void: Input.action_release(action)
func release_all() -> void:
	for a in Controls.DEFAULTS: Input.action_release(a)
	main.world.test_input = {}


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

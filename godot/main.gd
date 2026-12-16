extends Node
## Boot: the world, the HUD over it and the title screen. Started with `-- --test <name>`, it runs that test from
## tests/ instead of waiting for a player (see docs/godot-port.md, Testing).

var world: GameWorld
var hud: Hud
var title: Title
var debug: DebugPanel
var dialog: DialogBox


func _ready() -> void:
	world = GameWorld.new()
	world.name = "World"
	add_child(world)
	var layer := CanvasLayer.new()
	layer.name = "Interface"
	add_child(layer)
	hud = Hud.new()
	hud.world = world
	layer.add_child(hud)
	title = Title.new()
	title.play.connect(_on_play)
	layer.add_child(title)
	dialog = DialogBox.new()
	layer.add_child(dialog)
	debug = DebugPanel.new()
	debug.world = world
	layer.add_child(debug)

	var args := OS.get_cmdline_user_args()
	var i := args.find("--test")
	if i >= 0:
		var test: Node = load("res://tests/runner.gd").new()
		test.name = "Test"
		add_child(test)
		test.start(self, args[i + 1] if i + 1 < args.size() else "")


func _on_play() -> void:
	title.hide()
	Run.mode = "play"
	world.begin()


## Back to the title, saving first. (The book takes over Escape in v0.53.)
func to_title() -> void:
	Save.save()
	Run.mode = "start"
	title.show()
	title.refresh()


func _unhandled_input(e: InputEvent) -> void:
	if Run.mode == "play" and e.is_action_pressed("interact") and Run.talk_to != "":
		dialog.open(Run.talk_to)
		get_viewport().set_input_as_handled()
	elif Run.mode == "play" and e.is_action_pressed("debug"):
		debug.open()
		get_viewport().set_input_as_handled()
	elif Run.mode == "play" and e.is_action_pressed("book"):
		to_title()
		get_viewport().set_input_as_handled()
	# Debug, until the new-game pages exist: F2 changes race, F3 the robe colour.
	elif Run.mode == "play" and e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F2, KEY_F3]:
		if e.keycode == KEY_F2:
			var ids: Array = RaceData.RACE_IDS
			Save.d.race = ids[(ids.find(Save.d.race) + 1) % ids.size()]
		else:
			var ids: Array = Rules.ROBES.keys()
			Save.d.robe = ids[(ids.find(Save.d.get("robe", "purple")) + 1) % ids.size()]
		world.player.refresh_look()
		Run.toast("%s, %s robe" % [RaceData.RACES[Save.d.race].name, Save.d.robe])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and Run.mode == "play": Save.save()

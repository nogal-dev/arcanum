extends Node
## Input: every action the game reads, bound to keyboard and mouse and to a controller. No other code checks a key or
## a button directly. Every binding can be changed by the player (the owner's rule: our layout is only the default);
## changes are kept in Save.settings.binds and the options page that edits them comes with v0.53.
## Also tracks the last device used (it decides the aim mode and the button prompts), gives the aim from the mouse
## or the right stick, and the light aim assist on the stick, which the player can switch off (settings.aimAssist).

enum Device { KEYBOARD, PAD }

## Action -> [keys and mouse buttons, controller buttons and axes]: the defaults. Keys are Godot key names;
## "mouse:1" is the left button, "mouse:2" the right; "pad:N" a controller button; "axis:N:+1" a stick or trigger.
## Controller layout (agreed with the owner, v0.50): twin-stick, spells on the triggers and shoulders. Since v0.88,
## X does things (interact), Y raises the ring (conjure), and B only ever cancels.
const DEFAULTS := {
	"move_left": [["A", "Left"], ["axis:0:-1"]],
	"move_right": [["D", "Right"], ["axis:0:1"]],
	"move_up": [["W", "Up"], ["axis:1:-1"]],
	"move_down": [["S", "Down"], ["axis:1:1"]],
	"run": [["Shift"], ["pad:7"]],                # left stick press: switches running on until you stop
	"dash": [["Space"], ["pad:0"]],               # A
	"cast_1": [["mouse:1", "1"], ["axis:5:1"]],   # right trigger
	"cast_2": [["mouse:2", "2"], ["axis:4:1"]],   # left trigger
	"cast_3": [["3"], ["pad:10"]],                # right shoulder
	"cast_4": [["4"], ["pad:9"]],                 # left shoulder
	"interact": [["E"], ["pad:2"]],               # X
	"drink_life": [["Q"], ["pad:11"]],            # a health potion (D-pad up); a mana one (D-pad down)
	"drink_mana": [["R"], ["pad:12"]],
	"belt": [["G"], ["pad:13", "pad:8"]],         # what hangs from your belt, if it is a thing to use (D-pad left, or the right stick pressed)
	"book": [["Escape"], ["pad:6"]],              # Start
	"book_open": [["Tab"], []],                   # the book open where you left it, and shut again
	"book_journal": [["J"], []],
	"book_spells": [["T"], []],
	"book_self": [["C"], []],
	"debug": [["F1"], ["pad:4"]],                 # Select / Back: the test panel
	"tab_prev": [["Q"], ["pad:9"]],               # in the book: the page before (LB)
	"tab_next": [["E"], ["pad:10"]],              # in the book: the page after (RB)
	"book_section": [[], ["pad:3"]],              # in the book: the next section (Y)
	"conjure": [["F"], ["pad:3"]],                # raise the book to conjure, and conjure (Y)
	"conjure_back": [["mouse:2"], ["pad:1"]],      # conjuring: back one step; let go of what you hold (B)
	"conjure_verb": [["Tab"], ["pad:2"]],         # conjuring: point at the next choice (X)
	"aim_left": [[], ["axis:2:-1"]],
	"aim_right": [[], ["axis:2:1"]],
	"aim_up": [[], ["axis:3:-1"]],
	"aim_down": [[], ["axis:3:1"]],
}
## Shown on the controller prompts (the HUD's spell slots).
const PAD_NAMES := {"pad:0": "A", "pad:1": "B", "pad:2": "X", "pad:3": "Y", "pad:4": "Select", "pad:6": "Start", "pad:7": "L3", "pad:8": "R3",
	"pad:9": "LB", "pad:10": "RB", "axis:4:1": "LT", "axis:5:1": "RT"}
const DEADZONE := .25
## How far ahead of you a stick aim points (world units), for forms that need a target point.
const STICK_REACH := 260.0
## The aim assist: how far either side of the stick's direction it looks for a creature, and how far away.
const ASSIST_ANGLE := deg_to_rad(10)
const ASSIST_REACH := {"orb": MagicData.ORB_LONG, "lance": LanceData.LONG, "chain": 420.0, "trap": 420.0, "wave": 330.0, "channel": 240.0, "beam": 400.0}

signal device_changed(device: Device)

var device := Device.KEYBOARD
## The last direction you walked (and aimed, with a stick): the aim falls back to it when the right stick is idle.
var last_dir := Vector2.UP
## Running on the controller: L3 switches it on, and it stays on until you stop moving.
var _pad_run := false


func _ready() -> void:
	apply_bindings()


## The bindings in use: the defaults with the player's changes on top.
func bindings() -> Dictionary:
	var b := DEFAULTS.duplicate(true)
	var own: Dictionary = Save.settings.get("binds", {})
	for action in own:
		if b.has(action): b[action] = own[action]
	return b


## (Re)build the input map from the bindings.
func apply_bindings() -> void:
	var b := bindings()
	for action in b:
		if InputMap.has_action(action): InputMap.erase_action(action)
		InputMap.add_action(action, DEADZONE)
		for spec in b[action][0] + b[action][1]: InputMap.action_add_event(action, _event(spec))
	# In every menu A presses and B goes back: Godot gives a controller neither.
	for ui in ["ui_accept", "ui_cancel"]:
		var e := _event("pad:0" if ui == "ui_accept" else "pad:1")
		if not InputMap.action_has_event(ui, e): InputMap.action_add_event(ui, e)


## Change one action's keys (side 0) or controller buttons (side 1), and keep it.
func rebind(action: String, side: int, specs: Array) -> void:
	var own: Dictionary = Save.settings.get("binds", {})
	var cur: Array = bindings()[action].duplicate(true)
	cur[side] = specs
	own[action] = cur
	Save.settings.binds = own
	Save.save_settings()
	apply_bindings()


## Back to our layout, for every action.
func reset_bindings() -> void:
	Save.settings.binds = {}
	Save.save_settings()
	apply_bindings()


## Keys whose names are words, said in the player's language (the rest are letters and symbols).
const KEY_WORDS := ["Space", "Escape", "Shift", "Enter", "Up", "Down", "Left", "Right", "Backspace", "Tab"]


## How a binding is shown: key names as they are (words translated), mouse buttons and controller buttons by name.
func spec_name(spec: String, pad := false) -> String:
	if spec.begins_with("mouse:"): return TranslationServer.translate({"mouse:1": "Left click", "mouse:2": "Right click", "mouse:3": "Middle click", "mouse:4": "Wheel up", "mouse:5": "Wheel down"}.get(spec, spec))
	if spec.begins_with("axis:") and not PAD_NAMES.has(spec):
		var p := spec.split(":")
		var stick := TranslationServer.translate("Left stick") if int(p[1]) < 2 else TranslationServer.translate("Right stick")
		var dir: String = ["←", "→", "↑", "↓"][(int(p[1]) % 2) * 2 + (1 if int(p[2]) > 0 else 0)]
		return "%s %s" % [stick, dir]
	if spec.begins_with("pad:") and not PAD_NAMES.has(spec):
		return {"pad:5": "Guide", "pad:11": "D-pad ↑", "pad:12": "D-pad ↓", "pad:13": "D-pad ←", "pad:14": "D-pad →"}.get(spec, spec)
	if spec in KEY_WORDS: return TranslationServer.translate(spec)
	return PAD_NAMES.get(spec, spec)


## The name to show for an action's first binding on the current device.
func prompt(action: String) -> String:
	var specs: Array = bindings()[action][1 if device == Device.PAD else 0]
	if specs.is_empty(): return ""
	var s: String = specs[0]
	if device == Device.PAD: return spec_name(s, true)
	return s.replace("mouse:1", "LMB").replace("mouse:2", "RMB").replace("Escape", "Esc")


func _event(spec: String) -> InputEvent:
	var p := spec.split(":")
	match p[0]:
		"mouse":
			var m := InputEventMouseButton.new()
			m.button_index = int(p[1]) as MouseButton
			return m
		"pad":
			var b := InputEventJoypadButton.new()
			b.button_index = int(p[1]) as JoyButton
			return b
		"axis":
			var a := InputEventJoypadMotion.new()
			a.axis = int(p[1]) as JoyAxis
			a.axis_value = float(p[2])
			return a
	var k := InputEventKey.new()
	k.physical_keycode = OS.find_keycode_from_string(spec)
	return k


## The last device used wins.
func _input(e: InputEvent) -> void:
	var now := device
	if e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 2): now = Device.KEYBOARD
	elif e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > .4): now = Device.PAD
	if now != device:
		device = now
		device_changed.emit(device)


## Where you want to walk: length 0 to 1 (a stick can walk slowly; keys give 1, diagonals included).
func move_vector() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if v != Vector2.ZERO: last_dir = v.normalized()
	return v


## Whether you run this frame: Shift held on the keyboard; on the controller L3 switches it on until you stop.
func run_down(moving: bool) -> bool:
	if Input.is_action_just_pressed("run") and device == Device.PAD: _pad_run = not _pad_run
	if not moving: _pad_run = false
	return _pad_run or (Input.is_action_pressed("run") and device == Device.KEYBOARD)


## The point you aim at, in world coordinates, from a body at `from`.
## Mouse: the cursor. Controller: the right stick, at STICK_REACH; idle, the way you last walked or aimed.
func aim_point(from: Vector2, world: CanvasItem) -> Vector2:
	if device == Device.KEYBOARD: return world.get_global_mouse_position()
	var s := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if s.length() > DEADZONE: last_dir = s.normalized()
	return from + last_dir * STICK_REACH


## Where a spell of this form goes, from `aim`. With the controller and the assist on, a creature within a few
## degrees of the stick's direction (and in the form's reach) takes the aim: chain starts on it, trap lands on it.
## Without a creature, a trap or a lance goes as far as it can. Never with the mouse.
func spell_aim(from: Vector2, aim: Vector2, form: String) -> Vector2:
	if device != Device.PAD: return aim
	var dir := (aim - from).normalized()
	if dir == Vector2.ZERO: dir = last_dir
	if Save.settings.get("aimAssist", true) and ASSIST_REACH.has(form):
		var t := assist_target(from, dir, ASSIST_REACH[form])
		if t: return t.position
	return from + dir * (2000.0 if form in ["trap", "lance"] else STICK_REACH)


## The creature the assist picks: inside the cone, the one closest to the stick's line.
func assist_target(from: Vector2, dir: Vector2, reach: float) -> Enemy:
	var best: Enemy = null
	var best_a := ASSIST_ANGLE
	for e in Run.E:
		if e.hp <= 0 or e.trouble != "" or not Storeys.reaches(Run.P.storey, e): continue
		var v: Vector2 = e.position - from
		if v.length() > reach + e.r: continue
		var a := absf(dir.angle_to(v))
		if a <= best_a:
			best_a = a
			best = e
	return best


## A touch on the controller, if one is in use and the player wants it: the light motor, the strong one, and how long.
func rumble(light: float, strong: float, secs: float) -> void:
	if device == Device.PAD and Save.settings.get("rumble", true): Input.start_joy_vibration(0, light, strong, secs)

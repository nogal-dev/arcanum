extends Node
## Input: every action the game reads, bound to keyboard and mouse and to a controller, in one table. No other code
## checks a key or a button directly. Also tracks the last device used (it decides the aim mode and the button prompts)
## and gives the aim, from the mouse or the right stick.

enum Device { KEYBOARD, PAD }

## Action -> [keys and mouse buttons, controller buttons and axes]. Keys are Godot key names; "mouse:1" is the left
## button, "mouse:2" the right; "pad:N" a controller button; "axis:N:+1" a stick or trigger direction.
## The controller layout for spells is provisional: it is agreed with the owner in v0.50.
const BINDINGS := {
	"move_left": [["A", "Left"], ["axis:0:-1"]],
	"move_right": [["D", "Right"], ["axis:0:1"]],
	"move_up": [["W", "Up"], ["axis:1:-1"]],
	"move_down": [["S", "Down"], ["axis:1:1"]],
	"run": [["Shift"], ["pad:7"]],          # left stick press
	"dash": [["Space"], ["pad:0"]],         # bottom face button
	"cast_1": [["mouse:1", "1"], ["axis:5:1"]],   # right trigger
	"cast_2": [["mouse:2", "2"], ["pad:10"]],     # right shoulder
	"cast_3": [["3"], ["pad:2"]],           # left face button
	"cast_4": [["4"], ["pad:3"]],           # top face button
	"interact": [["E"], ["pad:1"]],         # right face button
	"book": [["Escape"], ["pad:6"]],        # start
	"book_journal": [["J"], []],
	"book_spells": [["T"], []],
	"book_self": [["C"], []],
	"aim_left": [[], ["axis:2:-1"]],
	"aim_right": [[], ["axis:2:1"]],
	"aim_up": [[], ["axis:3:-1"]],
	"aim_down": [[], ["axis:3:1"]],
}
const DEADZONE := .25
## How far ahead of you a stick aim points (world units), for forms that need a target point.
const STICK_REACH := 260.0

signal device_changed(device: Device)

var device := Device.KEYBOARD
## The last direction you walked (and aimed, with a stick): the aim falls back to it when the right stick is idle.
var last_dir := Vector2.UP


func _ready() -> void:
	for action in BINDINGS:
		if InputMap.has_action(action): InputMap.erase_action(action)
		InputMap.add_action(action, DEADZONE)
		for spec in BINDINGS[action][0] + BINDINGS[action][1]: InputMap.action_add_event(action, _event(spec))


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


## The point you aim at, in world coordinates, from a body at `from`.
## Mouse: the cursor. Controller: the right stick, at STICK_REACH; idle, the way you last walked or aimed.
func aim_point(from: Vector2, world: CanvasItem) -> Vector2:
	if device == Device.KEYBOARD: return world.get_global_mouse_position()
	var s := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if s.length() > DEADZONE: last_dir = s.normalized()
	return from + last_dir * STICK_REACH

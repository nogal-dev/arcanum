class_name Title
extends Control
## The title screen, for now: Continue, New game, the language and Quit. Save slots, options and the new-game
## choices (name, race, element) come with the grimoire step (v0.53). Works with mouse, keys and a controller (focus).

signal play

var _buttons: VBoxContainer
var _continue: Button


func _ready() -> void:
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Look.BG
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(PRESET_CENTER)
	box.grow_horizontal = GROW_DIRECTION_BOTH
	box.grow_vertical = GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	add_child(box)

	var title := Label.new()
	title.text = "Arcanum"
	title.add_theme_font_override("font", Look.TITLE)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color("#e8e2ff"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var sub := Label.new()
	sub.text = "A wandering mage sets out to master every element and every form of magic."
	sub.add_theme_font_override("font", Look.BODY_ITALIC)
	sub.add_theme_color_override("font_color", Look.MUT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 26)
	box.add_child(gap)

	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 10)
	_buttons.size_flags_horizontal = SIZE_SHRINK_CENTER
	_buttons.custom_minimum_size = Vector2(280, 0)
	box.add_child(_buttons)
	_continue = _button("Continue", _on_continue)
	_button("New game", _on_new)
	_button("English" if TranslationServer.get_locale().begins_with("es") else "Español", _on_lang)
	_button("Quit", func(): get_tree().quit())

	var ver := Label.new()
	ver.text = "v" + str(ProjectSettings.get_setting("application/config/version")).trim_suffix(".0")
	ver.add_theme_color_override("font_color", Look.DIM)
	ver.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT, PRESET_MODE_MINSIZE, 14)
	ver.grow_horizontal = GROW_DIRECTION_BEGIN
	ver.grow_vertical = GROW_DIRECTION_BEGIN
	add_child(ver)
	refresh()


func _button(text: String, fn: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 52)
	b.pressed.connect(fn)
	_buttons.add_child(b)
	return b


## Show the title again (Continue only when there is a game to continue), with focus for a controller.
func refresh() -> void:
	_continue.visible = Save.latest_slot() > 0
	(_continue if _continue.visible else _buttons.get_child(1)).grab_focus.call_deferred()


func _on_continue() -> void:
	Save.load_slot(Save.latest_slot())
	Rules.apply_away()
	play.emit()


## A new game in the first empty slot (slot 3 is reused when all are full), as a human mage of fire in a purple robe:
## the real choices come with the new-game pages in v0.53.
func _on_new() -> void:
	var n := 3
	for i in range(Save.SLOTS, 0, -1):
		if Save.slot_meta(i) == null: n = i
	Save.delete_slot(n)
	Save.load_slot(n)
	var d := Save.d
	d.xp.fire = Rules.xp_for_level("fire", 1) + .01
	d.xp.ball = Rules.xp_for_level("ball", 1) + .01
	d.slots[0] = {"el": "fire", "form": "ball"}
	d.first = "fire"
	d.race = "human"
	d.robe = "purple"
	d.name = Names.for_race("human")
	d.started = true
	var s: Array = WorldData.ZONES.hub.spawn
	d.zone = "hub"
	d.px = s[0]
	d.py = s[1]
	Save.save()
	play.emit()


func _on_lang() -> void:
	var es := not TranslationServer.get_locale().begins_with("es")
	TranslationServer.set_locale("es" if es else "en")
	Save.settings.lang = "es" if es else "en"
	Save.save_settings()
	_buttons.get_child(2).text = "English" if es else "Español"

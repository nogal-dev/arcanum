class_name GameWorld
extends Node2D
## The running world (W in the browser): the current zone, you, and the camera. Entering a zone swaps the Zone node.
## Creatures, projectiles and ground zones join it as groups in later steps.

## The world is drawn at this scale, so you see more of it; the interface keeps its size (ZOOM in world.ts).
const ZOOM := .8

var zone: Zone
var player: Player
var camera: Camera2D
var _last_seal_msg := -9.0


func _ready() -> void:
	player = Player.new()
	player.name = "Player"
	add_child(player)
	camera = Camera2D.new()
	camera.zoom = Vector2.ONE * ZOOM
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	player.add_child(camera)  # it follows you without lagging a frame


## Start playing the loaded save: where it was saved, or the zone's arrival point if that map changed since.
func begin() -> void:
	var id: String = Save.d.zone
	if not Zone.ready_to_enter(id): id = "hub"
	var at := Vector2(Save.d.px, Save.d.py)
	var z: Dictionary = WorldData.ZONES[id]
	if id != Save.d.zone or int(Save.d.get("zoneVer", 0)) != int(z.get("ver", 0)):
		var s = z.get("spawn")
		at = Vector2(s[0], s[1])
	player.refresh_look()
	player.reset()
	enter_zone(id, at)


func enter_zone(id: String, at: Vector2) -> void:
	Save.d.zone = id
	Save.d.px = at.x
	Save.d.py = at.y
	if zone: zone.queue_free()
	zone = Zone.new()
	zone.setup(id)
	add_child(zone)
	move_child(zone, 0)
	player.zone = zone
	player.position = at
	player.k = Vector2.ZERO
	player.slide = Vector2.ZERO
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(zone.size.x)
	camera.limit_bottom = int(zone.size.y)
	camera.reset_smoothing()
	var lv := Rules.zone_levels(id)
	Run.banner = {"name": tr(zone.def.name), "sub": tr("You are safe here") if zone.def.get("safe", false) else tr("Creature level {a} to {b}").format({"a": lv[0], "b": lv[1]}), "t": 3.2}
	Run.fade = 1.0
	Save.save()


func _physics_process(_dt: float) -> void:
	if Run.mode != "play" or zone == null: return
	Run.time += get_physics_process_delta_time()
	Save.d.played += get_physics_process_delta_time()
	_exits()


## You leave only by walking into an exit, never by being pushed through it.
func _exits() -> void:
	var p := player.position
	var mv := Controls.move_vector()
	for ex in zone.def.exits:
		var inside: bool = p.x > ex.x - 10 and p.x < ex.x + ex.w + 10 and p.y > ex.y - 10 and p.y < ex.y + ex.h + 10
		if not inside: continue
		var across: bool = ex.w > ex.h
		var toward: bool
		if across: toward = mv.y < 0 if ex.y < zone.size.y / 2 else mv.y > 0
		else: toward = mv.x < 0 if ex.x < zone.size.x / 2 else mv.x > 0
		if not toward:
			if across: player.position.y += 12 if ex.y < zone.size.y / 2 else -12
			else: player.position.x += 12 if ex.x < zone.size.x / 2 else -12
			continue
		if not Zone.ready_to_enter(ex.to):
			# Dungeons come with the world step (v0.52): turn back for now.
			if Run.time - _last_seal_msg > 3:
				_last_seal_msg = Run.time
				Run.toast(tr("{place} is not in the Godot version yet.").format({"place": ex.label}), Color("#c99a66"))
			if across: player.position.y += 20 if ex.y < zone.size.y / 2 else -20
			else: player.position.x += 20 if ex.x < zone.size.x / 2 else -20
			break
		enter_zone(ex.to, Vector2(ex.tx, ex.ty))
		break

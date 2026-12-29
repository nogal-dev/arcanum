extends Node
## Sound (v0.73): one place that plays every sound, so the rest of the game only says what happened
## (Sound.play("hit_fire", e.position)). Effects and ambience have their own buses and volumes (the options);
## each sound's loudness, pitch spread, how many at once and how soon again are in SoundData. Sounds in the world
## fade with distance from you (the camera hears them); sounds with no place (the interface) are heard flat.
## Loops (the Spire's wind, the current) are kept by a key and faded in and out.

const DIR := "res://assets/sounds/"

## id -> its variants (AudioStream), loaded on first use.
var _bank := {}
## id -> Run.time-like clock of its last start; id -> players of it now sounding.
var _last := {}
var _live := {}
## key -> {p: player, want: target dB}
var _loops := {}
var _clock := 0.0
## For tests: count what was asked to play (id -> times), heard or not.
var played := {}


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for b in ["fx", "amb"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")
	apply_volumes()


## The volumes from the options (effects, ambience), and silence for tests.
func apply_volumes() -> void:
	var s: Dictionary = Save.settings
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("fx"), SoundData.LEVELS.get(s.get("sound", "normal"), -5.0))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("amb"), SoundData.LEVELS.get(s.get("ambience", "normal"), -5.0))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("fx"), s.get("sound", "normal") == "off")
	AudioServer.set_bus_mute(AudioServer.get_bus_index("amb"), s.get("ambience", "normal") == "off")


func mute_all(on: bool) -> void: AudioServer.set_bus_mute(0, on)


func _def(id: String) -> Dictionary:
	if SoundData.SOUNDS.has(id): return SoundData.SOUNDS[id]
	var base := id.left(id.rfind("_"))
	return SoundData.SOUNDS.get(base, {})


func _variants(id: String) -> Array:
	if not _bank.has(id):
		var v := []
		var n := 0
		var of: String = SoundData.SOUNDS.get(id, {}).get("of", id)      # (some borrow another's, at a pitch of their own)
		while ResourceLoader.exists("%s%s_%d.ogg" % [DIR, of, n]):
			v.append(load("%s%s_%d.ogg" % [DIR, of, n]))
			n += 1
		_bank[id] = v
	return _bank[id]


func _process(dt: float) -> void:
	_clock += dt
	for k in _loops.keys():
		var l: Dictionary = _loops[k]
		var p: AudioStreamPlayer = l.p
		p.volume_db = move_toward(p.volume_db, l.want, dt * 30.0)
		if l.want <= -60.0 and p.volume_db <= -59.0:
			p.queue_free()
			_loops.erase(k)


## Play a sound once. at: where in the world (null: no place, heard flat); db: louder or softer than its table value;
## pitch: a fixed pitch (a bell's note) instead of the table's random spread.
func play(id: String, at = null, db := 0.0, pitch := 0.0) -> void:
	played[id] = int(played.get(id, 0)) + 1
	var d := _def(id)
	var v := _variants(id)
	if v.is_empty(): return
	if _clock - float(_last.get(id, -9.0)) < float(d.get("gap", .03)): return
	var live: Array = _live.get(id, [])
	live = live.filter(func(p) -> bool: return is_instance_valid(p) and p.playing)
	if live.size() >= int(d.get("max", 3)): return
	_last[id] = _clock
	var p: Node
	var far := float(d.get("far", 0))
	var world: Node = Run.P.get_parent() if at != null and far > 0 and Run.P != null and is_instance_valid(Run.P) else null
	if world != null:
		var p2 := AudioStreamPlayer2D.new()
		p2.position = at
		p2.max_distance = far
		p2.attenuation = float(d.get("att", 1.4))
		p2.panning_strength = .6
		world.add_child(p2)
		p = p2
	else:
		p = AudioStreamPlayer.new()
		add_child(p)
	p.stream = v[randi() % v.size()]
	p.bus = "amb" if d.get("bus", "fx") == "amb" else "fx"
	p.volume_db = float(d.get("db", 0)) + db
	var pv := float(d.get("pv", 0))
	p.pitch_scale = pitch if pitch > 0 else float(d.get("pitch", 1.0)) + randf_range(-pv, pv)
	p.finished.connect(p.queue_free)
	p.play()
	live.append(p)
	_live[id] = live


## A loop by key: on keeps it sounding (at db), off fades it out.
func loop(key: String, id: String, on: bool, db := 0.0) -> void:
	if on and not _loops.has(key):
		var v := _variants(id)
		if v.is_empty(): return
		var p := AudioStreamPlayer.new()
		var s: AudioStream = v[0]
		if s is AudioStreamOggVorbis: (s as AudioStreamOggVorbis).loop = true
		p.stream = s
		p.bus = "amb"
		p.volume_db = -60.0
		add_child(p)
		p.play()
		_loops[key] = {"p": p, "want": float(_def(id).get("db", 0)) + db}
	elif _loops.has(key):
		_loops[key].want = float(_def(id).get("db", 0)) + db if on else -60.0


func looping(key: String) -> bool: return _loops.has(key) and float(_loops[key].want) > -60.0


## Every loop fades out (leaving a zone, back to the title).
func quiet_loops() -> void:
	for k in _loops: _loops[k].want = -60.0

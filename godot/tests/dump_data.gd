extends SceneTree
## Writes every GDScript data table as JSON, for tools/godot/check-data.mjs to compare with the TypeScript ones.
## Run: godot --headless --path godot --script res://tests/dump_data.gd -- <out.json>

var TABLES := {"magic": MagicData, "world": WorldData, "races": RaceData, "names": NameData, "troubles": TroubleData, "icons": IconData}


func _init() -> void:
	var out := {}
	for mod in TABLES:
		var s: GDScript = TABLES[mod]
		out[mod] = s.get_script_constant_map()
	out["maps"] = {}
	for f in DirAccess.get_files_at("res://zones"):
		if f.ends_with(".json"): out.maps[f.get_basename()] = JSON.parse_string(FileAccess.get_file_as_string("res://zones/" + f))
	var args := OS.get_cmdline_user_args()
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	file.store_string(JSON.stringify(out))
	file.close()
	quit()

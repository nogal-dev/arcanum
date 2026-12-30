extends Node
## The save (S in the browser's state.ts): three slots stored as JSON in user://, plus the settings shared by all slots.
## Fields keep the browser's names so the two can be compared. New fields are optional: anything missing in a slot
## gets its default when it loads, so old saves keep working. Browser saves are not carried over.

const SLOTS := 3

## The save being played. Read and write its fields directly: Save.d.lvl, Save.d.xp["fire"].
var d: Dictionary = {}
## The slot being played (1 to 3), or 0 before one is chosen.
var slot := 0
## Where saves and settings are kept. A test has a folder of its own, one per run, so it never touches the player's games.
var folder := "user://"

## Settings shared by all slots.
var settings := {"dmgNumbers": true, "shake": true, "rumble": true, "hud": "normal", "health": "sphere", "lang": "", "aimAssist": true, "binds": {}, "sound": "normal", "ambience": "normal", "foretell": true}


func _ready() -> void:
	d = fresh()
	if OS.get_cmdline_user_args().has("--test"):
		folder = "user://tests/%d/" % OS.get_process_id()
		_forget_folder()      # (left by a run that was cut short)
		DirAccess.make_dir_recursive_absolute(folder)
	var s = _read_json(folder + "settings.json")
	if s is Dictionary: settings.merge(s, true)
	if settings.health == "orb": settings.health = "sphere"      # (its name up to v0.101)
	if settings.lang != "": TranslationServer.set_locale(settings.lang)
	Gendered.wrap_all()


## The game is closing (Save is the first to come and the last to go). The engine does away with the scripts before it lets go of
## its translations and of what scripts share (static variables), and a function or a translation of ours it finds there by then
## can bring the program down. So we let go of all of it here, while the scripts are still alive.
func _exit_tree() -> void:
	Gendered.unwrap_all()
	Portals.let_go()
	for c in ProjectSettings.get_global_class_list():
		if not ResourceLoader.has_cached(c.path): continue
		var s: Script = load(c.path)
		for p in s.get_property_list():
			if not p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: continue
			var v = s.get(p.name)
			match typeof(v):      # (not "is": what it holds may be gone already)
				TYPE_ARRAY, TYPE_DICTIONARY: if not v.is_read_only(): v.clear()
				TYPE_CALLABLE: s.set(p.name, Callable())
				TYPE_OBJECT: s.set(p.name, null)
	if folder != "user://": _forget_folder()


## Away with a test's own folder.
func _forget_folder() -> void:
	if not DirAccess.dir_exists_absolute(folder): return
	for f in DirAccess.get_files_at(folder): DirAccess.remove_absolute(folder + f)
	DirAccess.remove_absolute(folder)


## A new, empty save.
func fresh() -> Dictionary:
	var xp := {}
	for id in Magic.ALL_IDS: xp[id] = 0.0
	return {
		"v": 2, "started": false,
		"xp": xp, "picks": {}, "off": [], "lvl": 1, "cxp": 0, "nodes": [],
		"slots": [{"el": null, "form": "orb"}, {"el": null, "form": null}, {"el": null, "form": null}, {"el": null, "form": null}],
		"zone": "hub", "px": 600.0, "py": 420.0, "quests": {}, "found": {}, "lessons": [], "kills": 0, "seen": [], "rested": 0.0,
		"lastSeen": 0, "seals": [], "played": 0.0, "pinned": [],
		"troubles": {}, "notes": [], "warned": [], "spells": {}, "solved": [], "thanks": 0, "razed": 0, "deeds": [],
		"beasts": {}, "been": [], "natures": {},
		"karma": 0.0, "word": [], "blessings": [], "bless_offer": {},
		"runes": {"can": false, "have": [], "unread": [], "on": {}, "chests": []},
	}


func _path(n: int) -> String: return folder + "slot%d.json" % n
func _meta_path(n: int) -> String: return folder + "slot%d-meta.json" % n


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path): return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _read(n: int) -> Variant:
	var s = _read_json(_path(n))
	return s if s is Dictionary and int(s.get("v", 0)) == 2 else null


## Load slot n, or start it fresh if it is empty.
func load_slot(n: int) -> void:
	use(_read(n), n)


## Play this save (a whole one, or only the fields that differ from a fresh game: test saves are written that way),
## stored in slot n.
func use(s: Variant, n: int) -> void:
	var f := fresh()
	if s is Dictionary:
		s = _orbs(s)
		var xp: Dictionary = f.xp.duplicate()
		xp.merge(s.get("xp", {}), true)
		f.merge(s, true)
		f.xp = xp
		# JSON gives every number as a float; the counters that are whole numbers go back to ints.
		for k in ["lvl", "cxp", "kills", "lastSeen"]: f[k] = int(f[k])
		if not s.has("spells"): f.spells = Spellbook.from_before(f)
	d = f
	if d.started and not d.get("name"): d.name = Names.mage_name()
	if not d.get("race") or not RaceData.RACES.has(d.race): d.race = "human"
	slot = n
	Rules.reset_announced()


## The orb was called ball up to v0.101: wherever an older save names it ("ball", "fire:ball"), it is read as the orb.
func _orbs(v: Variant) -> Variant:
	if v is Dictionary:
		var out := {}
		for k in v: out[_orbs(k)] = v[k] if k == "name" else _orbs(v[k])
		return out
	if v is Array: return v.map(_orbs)
	if (v is String or v is StringName) and v.contains("ball") and not v.contains(" "):
		return ":".join(Array(v.split(":")).map(func(p): return "orb" if p == "ball" else p))
	return v


func save() -> void:
	if slot == 0: return
	People.sync()
	Rumours.sync()
	d.lastSeen = int(Time.get_unix_time_from_system() * 1000)
	var z: Dictionary = WorldData.ZONES.get(d.zone, {})
	d.zoneVer = z.get("ver", 0)
	_write(_path(slot), d)
	_write(_meta_path(slot), meta_now())


func _write(path: String, v: Variant) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(v))


## What a slot's card shows: main element, level, zone, insight, time played, last played.
func meta_now() -> Dictionary:
	var best = null
	for e in MagicData.BASE_ELS:
		if d.xp[e] > 0 and (best == null or d.xp[e] > d.xp[best]): best = e
	return {"el": best, "lvl": d.lvl, "zone": d.zone, "insight": Rules.insight_level(), "played": float(d.played) - float(d.get("waited", 0.0)), "lastSeen": d.lastSeen, "gender": d.get("gender", "m")}


## A slot's card, or null if the slot is empty.
func slot_meta(n: int) -> Variant:
	var s = _read(n)
	if not (s is Dictionary and s.get("started", false)): return null
	return _read_json(_meta_path(n))


func delete_slot(n: int) -> void:
	DirAccess.remove_absolute(_path(n))
	DirAccess.remove_absolute(_meta_path(n))
	if slot == n: slot = 0


## The most recently played slot with a game in it, or 0.
func latest_slot() -> int:
	var best := 0
	var t := -1.0
	for n in range(1, SLOTS + 1):
		var m = slot_meta(n)
		if m is Dictionary and float(m.lastSeen) > t:
			t = float(m.lastSeen)
			best = n
	return best


func save_settings() -> void: _write(folder + "settings.json", settings)


## The interface size option.
func hud_scale() -> float: return {"small": .85, "normal": 1.0, "large": 1.2}.get(settings.hud, 1.0)

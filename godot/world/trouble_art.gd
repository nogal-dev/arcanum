class_name TroubleArt
## The Troubles' still art from the Cartographer (tools/carto/troubles.cjs writes assets/troubles/ and art.json):
## each building's damage states (intact, scorch, burnt, ruin; a base layer and a roof layer, cut to the building plus
## a margin and aligned with the zone picture) and the loose stamps aftermaths are made of (patches, rubble).
## Pictures are 70 px a map square; the world is 48 units a square.

const DIR := "res://assets/troubles/"
const TILE := 48.0
const PX := 70.0
const SCALE := TILE / PX

static var _art = null
static var _tex := {}


static func art() -> Dictionary:
	if _art == null:
		var f := DIR + "art.json"
		_art = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else {}
		if _art == null: _art = {}
	return _art


## Whether a trouble's building has its states from the Cartographer.
static func has_building(id: String) -> bool: return art().get("buildings", {}).has(id)


## Where a building's pictures go, in world units.
static func building_rect(id: String) -> Rect2:
	var a: Array = art().buildings[id].area
	return Rect2(a[0] * TILE, a[1] * TILE, a[2] * TILE, a[3] * TILE)


## One layer of one state ("intact", "scorch", "burnt", "ruin"; "base" or "roof").
static func building(id: String, state: String, layer: String) -> Texture2D:
	return _load(art().buildings[id].states["%s-%s" % [state, layer]])


## A stamp of a kind ("patchSand", "charredBeam"...): its variants cycle with n.
static func stamp(kind: String, n: int) -> Texture2D:
	var list: Array = art().get("stamps", {}).get(kind, [])
	if list.is_empty(): return null
	return _load(list[posmod(n, list.size())].file)


static func _load(file: String) -> Texture2D:
	if not _tex.has(file): _tex[file] = load(DIR + file)
	return _tex[file]

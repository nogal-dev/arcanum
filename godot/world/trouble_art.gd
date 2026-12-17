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


## The marks an element leaves on a building over one of its states (Cartographer v890+): only what the element adds,
## a transparent layer over a wider area (marks_rect). amount 0..1 picks the drawing for the next amount up (a third,
## two thirds, all): the Cartographer's pieces only add, so a mark grows by gaining pieces. Wind blows toward dir
## (n, ne, e...). null when the element adds nothing there (fire over a scorch, any roof of the ruins).
static func mark(id: String, state: String, el: String, amount: float, layer: String, dir := "e") -> Texture2D:
	var m: Dictionary = art().buildings[id].get("marks", {})
	if m.is_empty() or amount <= 0: return null
	# a conjuring's own drawing (the trench, the beams), whole; without one, what its element leaves
	if el.begins_with("c:"):
		var ck := "%s-%s-100-%s" % [state, el, layer]
		if m.files.has(ck): return _load(m.files[ck])
		if layer == "roof" and m.files.has("%s-%s-100-base" % [state, el]): return null
		el = el.substr(2)
	var cut := 1.0
	for c in m.cuts:
		if amount <= c + .001:
			cut = c
			break
	var key := "%s-%s%s-%d-%s" % [state, el, "-" + dir if el == "wind" else "", roundi(cut * 100), layer]
	return _load(m.files[key]) if m.files.has(key) else null


## Pell's dry brambles to the neighbour's house (plant's malign conjuring): [texture, top-left in world units].
static func brambles(id: String, state: String) -> Array:
	var b: Dictionary = art().buildings[id].get("brambles", {}).get(state, {})
	if b.is_empty(): return []
	return [_load(b.file), Vector2(b.x, b.y) * TILE]


static func marks_rect(id: String) -> Rect2:
	var a: Array = art().buildings[id].marks.area
	return Rect2(a[0] * TILE, a[1] * TILE, a[2] * TILE, a[3] * TILE)


## The eight directions the Cartographer's wind blows toward, from a vector (screen y down: "n" is up).
static func dir8(v: Vector2) -> String:
	return ["e", "se", "s", "sw", "w", "nw", "n", "ne"][posmod(roundi(v.angle() / (PI / 4)), 8)]


## Whether a trouble is a scene from the Cartographer (the cart in the mud...), not a building.
static func has_scene(id: String) -> bool: return art().get("scenes", {}).has(id)


static func scene(id: String) -> Dictionary: return art().scenes[id]


## The look of a scene closest to what is asked: its stage, a state (frozen, overdone), the element that has done most
## and how much (the next amount up). Falls back to the state alone, then the element alone, then the bare stage.
static func scene_look(id: String, stage: String, state: String, el: String, amount: float) -> Dictionary:
	var sc := scene(id)
	var cut := 0
	# a conjuring is drawn whole, as it was made
	if el.begins_with("c:"): amount = 1.0
	if el != "" and amount > 0:
		cut = 100
		for c in sc.cuts:
			if amount <= c + .001:
				cut = roundi(c * 100)
				break
	var keys := ["%s-%s-%s-%s" % [stage, state, el, cut if el != "" else ""], "%s-%s--" % [stage, state], "%s--%s-%s" % [stage, el, cut if el != "" else ""], "%s---" % stage]
	# a conjuring with no drawing of its own there (only in its state, or nothing) still shows the state
	if el.begins_with("c:"): keys.insert(1, "%s--%s-100" % [stage, el])
	for k in keys:
		if sc.looks.has(k): return sc.looks[k]
	return {}


static func tex(file) -> Texture2D: return _load(file) if file != null else null


## A stamp of a kind ("patchSand", "charredBeam"...): its variants cycle with n.
static func stamp(kind: String, n: int) -> Texture2D:
	var list: Array = art().get("stamps", {}).get(kind, [])
	if list.is_empty(): return null
	return _load(list[posmod(n, list.size())].file)


static func _load(file: String) -> Texture2D:
	if not _tex.has(file): _tex[file] = load(DIR + file)
	return _tex[file]

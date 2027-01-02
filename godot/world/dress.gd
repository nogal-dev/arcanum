class_name Dress
## The two looks of a common creature (v0.212; the Cartographer's, v1178 to v1184): a second design that changes nothing but the drawing. Each
## one comes out with one or the other, and the bestiary shows the one that attacked you. `Enemy.dress`: "" the first, "_b" the second, as its
## pictures are called. Where each can be hit comes with its own pictures.

const TWO := ["pebble", "brute", "spiker", "quaker", "wisp", "lurker", "archer", "imp", "flarecaller", "cinderling", "emberlancer", "forgegolem", "paperfrog", "scrollsnake",
	"penfish", "droplet", "eelstrike", "jelly", "windweasel", "nightjar"]
## The four first portraits are all at one scale, as foe_fronts.py leaves them; and where the close-up of each is (x, y, width, in parts of it).
const STONE := {"pebble": [.35, .68, .30], "spiker": [.335, .635, .33], "brute": [.16, .24, .62], "quaker": [.2, .29, .6]}

## For the tests: always the first (0) or the second (1); -1, as it comes.
static var only := -1
static var _last := {}      # which look attacked you last, by creature
static var _front := {}


static func pick(id: String) -> String:
	if not TWO.has(id): return ""
	return ["", "_b"][only] if only >= 0 else "_b" if randi() % 2 else ""


## The drop, once it is where it lives: green in the marsh, clear in the sea cave (owner: «tiene más sentido que el otro de agua»).
static func settle(e: Enemy) -> void:
	if only < 0 and e.def.id == "droplet" and Run.zone != null: e.dress = "_b" if Run.zone.def.id == "marsh" else ""


# ---------------------------------------------------------------- what you know of them

## It attacks.
static func strikes(e: Enemy) -> void: _last[e.def.id] = e.dress


## Only seen so far: its page opens with the one you saw.
static func seen(e: Enemy) -> void:
	var r := Bestiary.rec(e.def.id)
	if TWO.has(e.def.id) and not r.is_empty() and not r.has("looks"): r.look = e.dress


## It reached you, or you got out of its way.
static func faced(id: String, r: Dictionary) -> void:
	if not TWO.has(id): return
	var d: String = _last.get(id, r.get("look", ""))
	# (a page from before there were two)
	if not r.has("looks"): r.looks = [""] if r.atk.values().any(func(n): return int(n) > 0) and not r.has("look") else []
	if r.looks.has(d): return
	r.looks.append(d)
	if r.looks.size() == 1: r.look = d
	r.new = true


static func look(id: String) -> String: return Bestiary.rec(id).get("look", "") if TWO.has(id) else ""
static func both(id: String) -> bool: return TWO.has(id) and Bestiary.rec(id).get("looks", []).size() > 1
static func other(id: String) -> void: Bestiary.rec(id).look = "" if look(id) == "_b" else "_b"


# ---------------------------------------------------------------- from the front

static func _book() -> Dictionary:
	if _front.is_empty(): _front = JSON.parse_string(FileAccess.get_file_as_string("res://assets/foes/front/front.json"))
	return _front


static func has_front(id: String) -> bool: return STONE.has(id) or _book().has(id)
static func front(id: String) -> String:
	var n := id + look(id)
	return "res://assets/foes/front/%s.webp" % n if _book().has(n) else "res://assets/foes/front-%s.webp" % id
## Its close-up, in parts of the portrait: x, y, width.
static func close(id: String) -> Array: return _book().get(id + look(id), STONE.get(id, []))
## Is this portrait one of those all at one scale?
static func scaled(id: String) -> bool: return not _book().has(id + look(id))

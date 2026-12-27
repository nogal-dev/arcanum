class_name FrontScene
extends Control
## One thing seen from the front (v0.104), for FrontView: its layers, its rules and what can be done there. It is drawn
## on a 1920x1200 canvas; what matters stays inside its middle 1720x960, and nothing in its last 120. The pictures are in
## assets/front, each part of a scene apart, and front.json says where each goes (tools/front/export.cjs, stand-ins).

const SIZE := Vector2(1920, 1200)

static var _places := {}
static var _texs := {}

var view: FrontView
## Seconds since it came up.
var t := 0.0


static func T(s: String) -> String: return TranslationServer.translate(s)


## A part's picture. They are big: kept while a scene is up, and let go with it (FrontView.close).
static func tex(part: String) -> Texture2D:
	if not _texs.has(part): _texs[part] = load("res://assets/front/%s.webp" % part)
	return _texs[part]


static func let_go() -> void: _texs = {}


static func place(part: String) -> Rect2:
	if _places.is_empty(): _places = JSON.parse_string(FileAccess.get_file_as_string("res://assets/front/front.json"))
	var a: Array = _places[part]
	return Rect2(a[0], a[1], a[2], a[3])


## Lay a part where it goes. to: what it goes in, if not the scene itself (and where that is).
func lay(part: String, to: Control = null) -> TextureRect:
	var q := TextureRect.new()
	var r := place(part)
	q.texture = tex(part)
	q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	q.position = r.position - (to.position if to != null else Vector2.ZERO)
	q.size = r.size
	q.mouse_filter = MOUSE_FILTER_IGNORE
	(to if to != null else self).add_child(q)
	return q


# ---------- what each scene says of itself

func build() -> void: pass
## Has it a light of its own? If not, it is seen by yours, short of the corners.
func lit() -> bool: return false
func update(_dt: float) -> void: pass
## What the buttons do here now: [[action, text], ...]. Leaving is always there.
func hints() -> Array: return []
## Your button here (interact, or a click). True if it was for something.
func press() -> bool: return false
## Stepping back: true if there was something here to put away first.
func back() -> bool: return false
## Can you conjure here; where the element goes; and what it does when it gets there (what there is to say, or "").
func conjures() -> bool: return false
func target() -> Vector2: return SIZE / 2
## You can't step back just now.
func stays() -> bool: return false
func conjure(_el: String) -> String: return ""

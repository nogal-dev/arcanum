class_name FrontShelf
extends FrontScene
## The bookcase beside the mirror, from the front: four shelves full of the monks' books, and among them nine with a sign on
## the spine, which are the ones that can be pulled. Four in their order, and you step back to see it move; any other four
## slide back in. The rules are ArchiveBaths'.

const PULL := .16
const HOP := .24       # with a stick or the keys held, how often you go on to the next one
const SEEN := .9       # the last book out, for a moment, before you step back

var at := ""

var _k := {}
var _mouse := Vector2.INF
var _hop := 0.0
var _done := 0.0
var _books: Control
var _glow: Control


func build() -> void:
	lay("shelf-case")
	_glow = _layer(_draw_glow)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item; void fragment() { COLOR = vec4(1.0, .84, .45, texture(TEXTURE, UV).a * COLOR.a); }"
	_glow.material = m
	_books = _layer(_draw_books)
	for id in ids(): _k[id] = 1.0 if ArchiveBaths.is_out(id) else 0.0


func _layer(f: Callable) -> Control:
	var c := Control.new()
	c.size = SIZE
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(f)
	add_child(c)
	return c


static func ids() -> Array: return ArchiveData.SIGNS[0] + ArchiveData.SIGNS[1] + ArchiveData.SIGNS[2]
static func spot(id: String) -> Rect2: return place("shelf-" + id)


func update(dt: float) -> void:
	var say := ArchiveBaths.tick(dt)
	if say != "": view.say(say, Color("#e0b183"))
	for id in _k: _k[id] = move_toward(_k[id], 1.0 if ArchiveBaths.is_out(id) else 0.0, dt / PULL)
	if ArchiveBaths.solved():
		at = ""
		_done += dt
		if _done > SEEN: view.close()
	else: _point(dt)
	_glow.queue_redraw()
	_books.queue_redraw()


## The mouse points at what is under it; a stick or the keys go from one marked book to the next.
func _point(dt: float) -> void:
	var m := view.pointer()
	if _mouse == Vector2.INF: _mouse = m
	if m.distance_to(_mouse) > 3:
		_mouse = m
		at = ""
		for id in ids(): if spot(id).grow(10).has_point(m): at = id
	var v := Controls.move_vector()
	if v.length() < .5: v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	_hop -= dt
	if v.length() < .5: _hop = 0.0
	elif _hop <= 0:
		_hop = HOP
		at = next(at, Vector2(signf(v.x), 0) if absf(v.x) >= absf(v.y) else Vector2(0, signf(v.y)))


## The nearest marked book that way (from none, the one nearest the middle).
static func next(from: String, way: Vector2) -> String:
	var best := from
	var least := INF
	for id in ids():
		var d := spot(id).get_center() - (spot(from).get_center() if from != "" else SIZE / 2)
		var on := d.dot(way)
		if from != "" and (id == from or on < 60): continue
		# (along a shelf, the ones on that shelf come first; to another, the ones above or below)
		var far := d.length() if from == "" else on + 2.4 * absf(d.dot(way.orthogonal()))
		if far < least:
			least = far
			best = id
	return best


func hints() -> Array:
	if at == "" or ArchiveBaths.solved(): return []
	return [["interact", ArchiveData.BOOK_BACK if ArchiveBaths.is_out(at) else ArchiveData.BOOK_SAY]]


func press() -> bool:
	if at == "" or ArchiveBaths.solved(): return false
	ArchiveBaths.pull(at)
	return true


## A book in its place, or on its way out, towards you.
func _book(ci: Control, id: String, by := Vector2.ZERO, c := Color.WHITE) -> void:
	var k := smoothstep(0, 1, _k[id])
	var a := spot(id)
	if k <= 0: ci.draw_texture_rect(tex("shelf-" + id), Rect2(a.position + by, a.size), false, c)
	else:
		var b := place("shelf-%s-out" % id)
		var from := Rect2(a.get_center() - b.size * .44, b.size * .88)
		ci.draw_texture_rect(tex("shelf-%s-out" % id), Rect2(from.position.lerp(b.position, k) + by, from.size.lerp(b.size, k)), false, c)


func _draw_books() -> void:
	for id in _k: if _k[id] <= 0: _book(_books, id)
	for id in _k: if _k[id] > 0: _book(_books, id)


## Round the one you point at, its own outline in gold.
func _draw_glow() -> void:
	if at == "": return
	for ring in [[15, .05], [10, .1], [6, .5]]:
		for i in 16: _book(_glow, at, Vector2.from_angle(i * TAU / 16) * ring[0], Color(1, 1, 1, ring[1]))

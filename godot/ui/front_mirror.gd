class_name FrontMirror
extends FrontScene
## The mirror of the Drowned Archive's baths, from the front. You see yourself in it. Every few seconds your breath mists it
## a little, at the bottom, and there is an open book drawn there with a finger: this glass is for misting, and it is about
## books; it never shows any of the signs. Steam mists it whole and brings out the four signs, each with its dots, and goes
## away while you look. What each element does to the glass is ArchiveBaths' doing; this shows it (front_mist.gdshader).

const SIGN := 256.0      # a finger drawing's picture, in the canvas's units
const APART := 312.0
const SIGNS_Y := 205.0
const DOTS_Y := 351.0
const DOTS_APART := 38.0
const BOOK := Vector2(646, 430)
const BREATH := Vector2(646, 420)

var _glass: Control
var _you: TextureRect
var _mist: ShaderMaterial
var _breath := 5.0 - 1.4   # (ArchiveData.BREATH_EVERY: the first comes soon)
var _shown := {"fog": 0.0, "white": 0.0, "wet": 0.0}
var _fog_left := 1.0


func build() -> void:
	lay("mirror-wall")
	var hole := place("mirror-hole")
	_glass = Control.new()
	_glass.position = hole.position
	_glass.size = hole.size
	_glass.clip_contents = true
	_glass.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_glass)
	lay("mirror-reflection", _glass)
	# you, the other way round
	_you = TextureRect.new()
	_you.texture = load("res://assets/people/portraits/%s.png" % Run.P.sprite_name())
	_you.flip_h = true
	_you.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_you.size = Vector2.ONE * 1102
	_you.modulate = Color(.84, .87, .89)
	_you.mouse_filter = MOUSE_FILTER_IGNORE
	_glass.add_child(_you)
	_wash(Color(.47, .67, .69, .1))
	lay("mirror-glass", _glass)
	_mist = ShaderMaterial.new()
	_mist.shader = preload("res://ui/front_mist.gdshader")
	_mist.set_shader_parameter("size", hole.size)
	_mist.set_shader_parameter("signs", _drawn(hole.size))
	_mist.set_shader_parameter("book", tex("finger-book"))
	_mist.set_shader_parameter("book_at", BOOK)
	_mist.set_shader_parameter("breath_at", BREATH)
	_wash(Color.WHITE).material = _mist
	lay("mirror-frame")
	update(0)


func _wash(c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.size = _glass.size
	r.mouse_filter = MOUSE_FILTER_IGNORE
	_glass.add_child(r)
	return r


## The four signs with their dots, as one picture of the whole glass.
static func _drawn(z: Vector2) -> Texture2D:
	var out := Image.create_empty(int(z.x), int(z.y), false, Image.FORMAT_RGBA8)
	var dot := Image.create_empty(26, 26, false, Image.FORMAT_RGBA8)
	for y in 26:
		for x in 26: dot.set_pixel(x, y, Color(1, 1, 1, clampf(12.0 - Vector2(x - 12.5, y - 12.5).length(), 0, 1)))
	var all := ArchiveBaths.glass_signs()
	for i in 4:
		var c := Vector2(z.x / 2 + (i - 1.5) * APART, SIGNS_Y)
		var im: Image = tex("finger-" + all[i][0]).get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(int(SIGN), int(SIGN), Image.INTERPOLATE_LANCZOS)
		out.blend_rect(im, Rect2i(0, 0, int(SIGN), int(SIGN)), Vector2i(c - Vector2.ONE * SIGN / 2))
		var n: int = all[i][1]
		for k in n: out.blend_rect(dot, Rect2i(0, 0, 26, 26), Vector2i(int(c.x + (k - (n - 1) / 2.0) * DOTS_APART) - 13, int(DOTS_Y) - 13))
	return ImageTexture.create_from_image(out)


func update(dt: float) -> void:
	ArchiveBaths.tick(dt)
	var q := ArchiveBaths.b()
	_you.position = Vector2(95, -234 + 2.5 * sin(t * 1.6))
	# (what an element takes off the glass goes in a moment, not at once)
	for k in _shown: _shown[k] = move_toward(_shown[k], 1.0 if q[k] > 0 else 0.0, dt * (4.0 if q[k] > 0 else 2.6))
	if q.fog > 0: _fog_left = q.fog / ArchiveData.FOG
	var clear: bool = q.fog <= 0 and q.white <= 0 and q.wet <= 0
	_breath = fmod(_breath + dt, ArchiveData.BREATH_EVERY) if clear else 0.0
	var b := clampf(_breath / ArchiveData.BREATH_T, 0, 1)
	_mist.set_shader_parameter("t", t)
	_mist.set_shader_parameter("fog", _shown.fog)
	_mist.set_shader_parameter("left", _fog_left)
	_mist.set_shader_parameter("since", q.since)
	_mist.set_shader_parameter("white", _shown.white * minf(1, q.white / 4 if q.white > 0 else 1.0))
	_mist.set_shader_parameter("wet", _shown.wet)
	_mist.set_shader_parameter("breath", smoothstep(0, .25, b) * (1 - smoothstep(.45, 1, b)))


## How much of your breath is on the glass now (0 to 1).
func breath() -> float: return _mist.get_shader_parameter("breath")


func conjures() -> bool: return true
func target() -> Vector2: return _glass.position + _glass.size / 2


## (what you see needs no words)
func conjure(el: String) -> String:
	var words := ArchiveBaths.conjure(el)
	Sound.play("hit_" + el, null, -6)
	return "" if el in ["steam", "frost", "water"] else words

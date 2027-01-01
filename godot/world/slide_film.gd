class_name SlideFilm
extends RefCounted
## One ending of Dunstan's rockslide, or of Corbin's cart, as it happens (v0.202): the drawings of assets/slide/<ending>.frames (tools/carto/slide.cjs, cart.cjs), thirty a second. Each one holds
## only the squares that change, so they are laid one over another on the same picture. They are read a few ahead, on another thread.
##   film.open("tierra");  film.show(seconds)    # never backwards, but for the last few (KEEP)
##   film.tex                                      # what is seen

const AHEAD := 5
const KEEP := 7          # how many of the last ones are kept: an ending left halfway stirs between them

var tex: ImageTexture
var fps := 30.0
var px := 84.0           # pixels a square
var count := 0
var secs := 0.0
var at := -1             # the one that is shown

var _bytes: PackedByteArray
var _from: Array[int] = []
var _sizes: Array = []
var _squares: Array = []
var _block := 32
var _now: Image
var _top := -1           # the last one laid
var _kept := {}          # number → picture
var _read_to := 0        # the first one nobody has read yet
var _ready := {}         # number → picture
var _task := -1
var _box: Array = []


func open(ending: String, of := "slide") -> bool:
	var f := FileAccess.open("res://assets/%s/%s.frames" % [of, ending], FileAccess.READ)
	if f == null: return false
	var h: Dictionary = JSON.parse_string(f.get_line())
	var o := 0
	for s in h.sizes:
		_from.append(o)
		o += int(s)
	_sizes = h.sizes
	_squares = h.squares
	_block = int(h.block)
	_bytes = f.get_buffer(o)
	fps = h.fps
	px = h.px
	count = _sizes.size()
	secs = count / fps
	_now = Image.create_empty(int(h.w), int(h.h), false, Image.FORMAT_RGBA8)
	_fetch()
	show(0.0)
	return true


func show(t: float) -> void:
	var n := clampi(int(t * fps), 0, count - 1)
	while _top < n: _lay(_top + 1)
	if n == at: return
	at = n
	var im: Image = _kept.get(n, _now)
	if tex == null: tex = ImageTexture.create_from_image(im)
	else: tex.update(im)


## How far back it can go from where it is.
func back() -> float: return minf(_kept.size() - 1, KEEP - 1) / fps


func _lay(n: int) -> void:
	_collect(not _ready.has(n) and _sizes[n] > 0)
	if not _ready.has(n) and _sizes[n] > 0:
		_fetch()
		_collect(true)
	if _sizes[n] > 0:
		var im: Image = _ready[n]
		_ready.erase(n)
		var cols := ceili(_now.get_width() / float(_block))
		# those in a row, at once
		var sq: Array = _squares[n]
		var i := 0
		while i < sq.size():
			var a := int(sq[i])
			var k := 1
			while i + k < sq.size() and int(sq[i + k]) == a + k and (a + k) % cols != 0: k += 1
			var r := Rect2i(a % cols * _block, a / cols * _block, k * _block, _block)
			_now.blit_rect(im, r, r.position)
			i += k
	_top = n
	_kept[n] = _now.duplicate()
	_kept.erase(n - KEEP)
	_fetch()


func _fetch() -> void:
	if _task >= 0 or _read_to >= count or _ready.size() >= AHEAD: return
	var todo: Array = []
	while todo.size() < 3 and _read_to < count:
		if _sizes[_read_to] > 0: todo.append([_read_to, _bytes.slice(_from[_read_to], _from[_read_to] + int(_sizes[_read_to]))])
		_read_to += 1
	if todo.is_empty(): return
	var box: Array = []
	_box = box
	_task = WorkerThreadPool.add_task(func():
		for q in todo:
			var im := Image.new()
			im.load_webp_from_buffer(q[1])
			if im.get_format() != Image.FORMAT_RGBA8: im.convert(Image.FORMAT_RGBA8)
			box.append([q[0], im]))


func _collect(wait: bool) -> void:
	if _task < 0 or not wait and not WorkerThreadPool.is_task_completed(_task): return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	for q in _box: _ready[q[0]] = q[1]
	_box = []


func close() -> void: _collect(true)

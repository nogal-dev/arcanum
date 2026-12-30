class_name FrontBoard
extends FrontWitch
## The adventurers' board (v0.168, docs/gremios.md): a part for each rank, D the widest. From here you see papers; you choose one and it comes close
## enough to be read, and then you tear it off or leave it. Where one has gone, its nail is left. Art by tools/front/board.py; rules in Adventurers.

const INK_ := Color("#33241a")
const PALE := Color("#6b5642")
const D_AT := [Vector2(205, 440), Vector2(478, 420), Vector2(751, 446), Vector2(1024, 428), Vector2(205, 830), Vector2(478, 850), Vector2(751, 834)]
const NOTE_AT := [Vector2(1010, 745), Vector2(1022, 945)]
const C_AT := [Vector2(1370, 440), Vector2(1660, 432)]
const X_AT := [Vector2(1330, 925), Vector2(1510, 913), Vector2(1690, 929)]
const HIGH := ["B", "A", "S"]

var big := ""
var _near := 0.0
var _tear := -1.0
var _nails := []       # where somebody else's was


func build() -> void:
	super.build()
	what = "board"
	Adventurers.deal()
	_lay()
	at = spots.keys()[0]


func lit() -> bool: return true


func _lay() -> void:
	var d := Adventurers._d()
	spots = {}
	_nails = []
	var all: Array = d.up + d.gone
	for i in mini(all.size(), D_AT.size()):
		if d.took.has(all[i]) or d.gone.has(all[i]): _nails.append(D_AT[i])
		else: spots[all[i]] = Rect2(D_AT[i] - Vector2(125, 160), Vector2(250, 320))
	for i in 2: spots[Adventurers.notices()[i]] = Rect2(NOTE_AT[i] - Vector2(107, 85), Vector2(215, 170))
	var high := Adventurers.above()
	for i in high.size():
		if d.mine.has(high[i]) or int(d.done.get(high[i], [0, -1])[1]) == Adventurers.today() or d.done.has(high[i]) and Adventurers.job(high[i]).get("once", false): _nails.append(C_AT[i])
		else: spots[high[i]] = Rect2(C_AT[i] - Vector2(125, 160), Vector2(250, 320))
	for i in 3: spots["folded-" + HIGH[i]] = Rect2(X_AT[i] - Vector2(75, 100), Vector2(150, 200))


func hints() -> Array:
	if big == "": return [["interact", AdventurerWords.U_READ]]
	return [["interact", AdventurerWords.U_TAKE]] if AdventurerData.JOBS.has(big) and Adventurers.bars(big) == "" else []


func press() -> bool:
	if _tear >= 0: return true
	if big == "":
		if at.begins_with("folded-"):
			view.say(T(AdventurerWords.FOLDED).format({"r": at.get_slice("-", 1)}), Color("#e8d8b0"))
			Sound.play("latch", Vector2.INF, -10, 1.4)
			return true
		big = at
		_near = 0.0
		Sound.play("page")
		return true
	var no := Adventurers.bars(big)
	if no == "-": return back()
	if no != "":
		view.say(no, Color("#ffb09a"))
		return true
	_tear = 0.0
	Sound.play("page", Vector2.INF, 2, .8)
	return true


func back() -> bool:
	if big == "" or _tear >= 0: return _tear >= 0
	big = ""
	Sound.play("page", Vector2.INF, -6, 1.2)
	return true


func update(dt: float) -> void:
	_near = minf(1, _near + dt / .22)
	if _tear >= 0:
		_tear += dt / .5
		if _tear >= 1:
			_tear = -1.0
			Adventurers.take(big)
			view.say(T(AdventurerWords.TAKEN).format({"name": T(AdventurerWords.PAPERS[big][0])}), Color("#ffd76a"))
			big = ""
			_lay()
			at = spots.keys()[0]
	if big == "": super.update(dt)
	else: queue_redraw()


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	draw_texture(tex("board-back"), Vector2.ZERO)
	_rank("D", Vector2(640, 240))
	_rank("C", Vector2(1510, 240))
	for i in 3: _rank(HIGH[i], X_AT[i] + Vector2(0, -128), 54)
	for id in spots: if id != big: _small(id, spots[id].get_center(), id == at and big == "")
	for p in _nails:
		draw_texture(tex("board-scrap"), p + Vector2(-55, -160))
		draw_texture(tex("board-nail"), p + Vector2(-22, -166))
	if big != "": _big()


func _rank(s: String, c: Vector2, fs := 76) -> void:
	var x := c.x - Look.TITLE.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2
	draw_string_outline(Look.TITLE, Vector2(x, c.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 10, Color(.1, .05, .03, .6))
	draw_string(Look.TITLE, Vector2(x, c.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#d8a85a"))


static func _tilt(id: String) -> float: return (hash(id) % 100 - 50) / 50.0 * .035


## A paper on its nail: what it is about, its drawing and its seal.
func _small(id: String, c: Vector2, on: bool) -> void:
	var part := "board-folded" if id.begins_with("folded-") else "board-note" if AdventurerData.NOTICES.has(id) else "board-paper%d" % (hash(id) % 4)
	var t := tex(part)
	var half := t.get_size() / 2
	draw_set_transform(c, _tilt(id) + (.012 * sin(self.t * 3) if on else 0.0), Vector2.ONE * (1.05 if on else 1.0))
	draw_texture(t, -half)
	if on: for k in 3: draw_rect(Rect2(-half + Vector2(18, 18), t.get_size() - Vector2(36, 36)).grow(4 + k * 4), Color(1, .84, .42, .6 - k * .17), false, 4)
	if part == "board-folded": _seal("x", id.get_slice("-", 1), Vector2(0, 12), .9)
	elif part == "board-note": _lines(T(AdventurerWords.PAPERS[id][0]), Vector2(0, -26), 175, 24, Look.BODY_BOLD, INK_, 3)
	else:
		_lines(T(AdventurerWords.PAPERS[id][0]), Vector2(0, -98), 205, 25, Look.BODY_BOLD, INK_, 3)
		_figure(id, Rect2(-95, -28, 190, 118))
		_of_rank(id, Vector2(84, 128), .72)
	draw_texture(tex("board-nail"), Vector2(-22, -half.y + 14))
	draw_set_transform(Vector2.ZERO)


func _of_rank(id: String, c: Vector2, sc: float) -> void:
	if AdventurerData.ABOVE.has(id) or AdventurerData.JOBS.get(id, {}).get("rank", "D") == "C": _seal("red" if id == "deaf" else "c", "C", c, sc)
	elif AdventurerData.JOBS.has(id): _seal("d", "D", c, sc)


func _seal(kind: String, letter: String, c: Vector2, sc: float) -> void:
	var t_ := tex("board-seal-" + kind)
	draw_texture_rect(t_, Rect2(c - t_.get_size() * sc / 2, t_.get_size() * sc), false)
	var fs := int(46 * sc)
	var w_ := Look.TITLE.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(Look.TITLE, c + Vector2(-w_ / 2, fs * .37), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, .95, .85, .9))


## The one you are reading, over the rest.
func _big() -> void:
	var e := 1 - pow(1 - _near, 3)
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(.03, .02, .03, .6 * e))
	var from: Vector2 = spots[big].get_center() if spots.has(big) else SIZE / 2
	var c := from.lerp(Vector2(960, 575), e)
	var ang := _tilt(big) * (1 - e)
	var fade := 1.0
	if _tear >= 0:
		c += Vector2(60, 620) * _tear * _tear
		ang += .5 * _tear
		fade = 1 - _tear * .6
	draw_set_transform(c, ang, Vector2.ONE * lerpf(.34, 1.0, e))
	var t_ := tex("board-big")
	draw_texture(t_, -t_.get_size() / 2, Color(1, 1, 1, fade))
	var p: Array = AdventurerWords.PAPERS[big]
	var note := AdventurerData.NOTICES.has(big)
	var y := -368.0 if not note else -250.0
	y = _lines(T(p[0]), Vector2(0, y), 620, 50, Look.TITLE, INK_, 2)
	if not note:
		_figure(big, Rect2(-190, y - 18, 380, 236))
		y += 236
	else: y += 30
	var said := T(HuntWords.PAPER_COLD if big == "iron" and Hunts.cold() else EscortWords.COLD if big == "cloth" and not Escort.gusty() else p[1])
	if SeekWords.LAST.has(big): said += " " + T(SeekWords.LAST[big][Seek.next_spot(big) % 3])
	if big == "corwen": said += " " + T(AdventurerWords.CORWEN_LAST[Adventurers.where("corwen").zone])
	y = _lines(said, Vector2(0, y + 22), 640, 34, Look.BODY, INK_, 9, false)
	if p[2] != "": _right("— " + T(p[2]), y + 26, 31, Look.BODY_ITALIC, PALE)
	if note: return draw_set_transform(Vector2.ZERO)
	var where: String = T(p[3]) if p[3] != "" else ""
	if big == "corwen" or SeekWords.LAST.has(big): where = T(WorldData.ZONES[Adventurers.where(big).zone].name)
	draw_line(Vector2(-320, 322), Vector2(320, 322), Color(INK_, .35), 2)
	_left(where, 372, 34, Look.BODY_BOLD, INK_)
	if AdventurerData.JOBS.has(big):
		var each: bool = AdventurerData.JOBS[big].has("breaks")
		_left(T(AdventurerWords.PAY_HUNT if AdventurerData.JOBS[big].kind == "hunt" else AdventurerWords.PAY_EACH if each or big == "iceblock" else AdventurerWords.PAY).format({"c": Purse.say(AdventurerData.JOBS[big].pay)}), 414, 32, Look.BODY, Color("#7a4a12"))
	_of_rank(big, Vector2(268, 372), 1.15)
	draw_set_transform(Vector2.ZERO)


func _left(s: String, y: float, fs: int, f: Font, c: Color) -> void: draw_string(f, Vector2(-320, y), s, HORIZONTAL_ALIGNMENT_LEFT, 500, fs, c)
func _right(s: String, y: float, fs: int, f: Font, c: Color) -> void: draw_string(f, Vector2(-320, y), s, HORIZONTAL_ALIGNMENT_RIGHT, 640, fs, c)


## Words in lines no wider than w_, from the first one's height down; returns the height after the last.
func _lines(s: String, top: Vector2, w_: float, fs: int, f: Font, c: Color, most: int, middle := true) -> float:
	var out := []
	var line := ""
	for word in s.split(" "):
		var more := word if line == "" else line + " " + word
		if line != "" and f.get_string_size(more, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w_:
			out.append(line)
			line = word
		else: line = more
	out.append(line)
	if out.size() > most: return _lines(s, top, w_, fs - 2, f, c, most, middle)
	for i in out.size(): draw_string(f, top + Vector2(-w_ / 2, fs * 1.2 * i + fs * .4), out[i], HORIZONTAL_ALIGNMENT_CENTER if middle else HORIZONTAL_ALIGNMENT_LEFT, w_ + 8, fs, c)
	return top.y + fs * 1.2 * out.size()


# ---------------------------------------------------------------- what whoever wrote it drew on it

func _figure(id: String, r: Rect2) -> void:
	var c := r.get_center()
	var k := r.size.y / 118.0
	var ch := Color(.16, .11, .09, .85)
	var j: Dictionary = AdventurerData.JOBS.get(id, {})
	if j.get("kind", "") == "clear" and not j.foes[0][0] in ["hawk", "tide", "rimeling"]: return BestiaryPages.portrait(self, j.foes[0][0], r, Bestiary.GLIMPSED)
	if id in ["corwen", "roswitha"] + SeekData.IDS:
		if not _drawn.has(id):      # (in ink)
			var im: Image = load("res://assets/people/portraits/%s.png" % id).get_image()
			if im.is_compressed(): im.decompress()
			im = im.get_region(im.get_used_rect())
			im.resize(480 * im.get_width() / im.get_height(), 480, Image.INTERPOLATE_LANCZOS)
			im.convert(Image.FORMAT_LA8)
			im.convert(Image.FORMAT_RGBA8)
			_drawn[id] = ImageTexture.create_from_image(im)
		var pic: Texture2D = _drawn[id]
		var sz: Vector2 = pic.get_size() * minf(r.size.x / pic.get_width(), r.size.y / pic.get_height())
		return draw_texture_rect(pic, Rect2(c - sz / 2, sz), false, Color("#e6cfa0"))
	match id:
		"horses", "sight":      # hawks: one near and two far
			for q in [[Vector2(0, 4), 1.0], [Vector2(-62, -30), .42], [Vector2(60, -36), .34]]:
				var o: Vector2 = c + q[0] * k
				var z: float = q[1] * k
				for e in [-1, 1]: draw_polyline(PackedVector2Array([o, o + Vector2(e * 22, -24) * z, o + Vector2(e * 46, -26) * z, o + Vector2(e * 74, -4) * z, o + Vector2(e * 54, -8) * z, o + Vector2(e * 44, 4) * z, o + Vector2(e * 32, -2) * z, o + Vector2(e * 20, 10) * z, o + Vector2(e * 8, 12) * z]), ch, 3.4 * z + .6, true)
				draw_polyline(PackedVector2Array([o + Vector2(-8, 12) * z, o + Vector2(-13, 42) * z, o + Vector2(13, 42) * z, o + Vector2(8, 12) * z]), ch, 3.4 * z + .6, true)
				draw_circle(o + Vector2(0, -8) * z, 8 * z, ch)
				draw_line(o + Vector2(0, -12) * z, o + Vector2(0, -24) * z, ch, 4 * z, true)
		"willows":      # water that stands up
			var pts := PackedVector2Array()
			for i in 31:
				var u := i / 30.0
				pts.append(c + Vector2(-52 + 104 * u, 40 - 82 * pow(sin(PI * u), 1.6) + 4 * sin(u * 22)) * k)
			draw_polyline(pts, ch, 3 * k, true)
			for q in [Vector2(-10, -10), Vector2(12, -12)]: draw_circle(c + q * k, 4.4 * k, ch)
			for i in 3: _oval(c + Vector2(0, 44) * k, Vector2(58 + i * 14, 5 + i * 4) * k, Color(ch, .7 - i * .18), 2.4 * k)
		"wheels":       # and a wheel held by the ice
			_oval(c, Vector2(42, 42) * k, ch, 4 * k)
			_oval(c, Vector2(8, 8) * k, ch, 3 * k)
			for i in 8: draw_line(c + Vector2.from_angle(TAU * i / 8 + .2) * 9 * k, c + Vector2.from_angle(TAU * i / 8 + .2) * 40 * k, ch, 3 * k, true)
			for i in 9:
				var x := (i - 4) * 17.0
				var h := 20.0 + 16 * absf(sin(i * 2.4))
				draw_polyline(PackedVector2Array([c + Vector2(x - 8, 50) * k, c + Vector2(x + 3 * sin(i * 1.7), 50 - h) * k, c + Vector2(x + 8, 50) * k]), ch, 2.6 * k, true)
		"flasks", "lampglass":
			for i in 3:
				var x := c.x + (i - 1) * 46 * k
				if id == "flasks":
					draw_arc(Vector2(x, c.y + 16 * k), 19 * k, -1.2, TAU - 1.95, 26, ch, 3 * k, true)
					draw_polyline(PackedVector2Array([Vector2(x - 6 * k, c.y), Vector2(x - 6 * k, c.y - 30 * k), Vector2(x + 7 * k, c.y - 30 * k), Vector2(x + 7 * k, c.y)]), ch, 3 * k, true)
				else: draw_polyline(PackedVector2Array([Vector2(x - 10, c.y - 40 * k), Vector2(x - 8 * k, c.y - 14 * k), Vector2(x - 18 * k, c.y + 6 * k), Vector2(x - 11 * k, c.y + 38 * k), Vector2(x + 11 * k, c.y + 38 * k), Vector2(x + 18 * k, c.y + 6 * k), Vector2(x + 8 * k, c.y - 14 * k), Vector2(x + 10, c.y - 40 * k), Vector2(x - 10, c.y - 40 * k)]), ch, 3 * k, true)
		"eggs":
			for i in 6:
				var o := c + Vector2((i % 3 - 1) * 36 + (i / 3) * 14 - 7, (i / 3) * 30 - 18) * k
				_oval(o, Vector2(13, 18) * k, ch, 2.6 * k)
		"hive":
			for i in 5: _oval(c + Vector2(0, (i * 17 - 34) * k), Vector2([20, 32, 38, 40, 36][i], 9) * k, ch, 3 * k)
			draw_circle(c + Vector2(0, 32 * k), 6 * k, ch)
			for q in [Vector2(56, -30), Vector2(-60, -6), Vector2(64, 14), Vector2(-50, -40)]: draw_circle(c + q * k, 2.6 * k, ch)
		"flour", "oil", "cloth":      # the cart, from one side, and what it fears
			draw_line(c + Vector2(-70, 20) * k, c + Vector2(26, 20) * k, ch, 4 * k, true)
			for x: float in [-52, 6]:
				_oval(c + Vector2(x, 34) * k, Vector2(14, 14) * k, ch, 3.4 * k)
				draw_circle(c + Vector2(x, 34) * k, 3 * k, ch)
			draw_line(c + Vector2(26, 20) * k, c + Vector2(52, 12) * k, ch, 3 * k, true)
			draw_polyline(PackedVector2Array([c + Vector2(48, 48) * k, c + Vector2(52, 12) * k, c + Vector2(76, 10) * k, c + Vector2(78, 48) * k]), ch, 3.4 * k, true)      # (the horse)
			draw_polyline(PackedVector2Array([c + Vector2(76, 10) * k, c + Vector2(86, -12) * k, c + Vector2(96, -4) * k]), ch, 4 * k, true)
			for i in 3:
				var o := c + Vector2(-54 + i * 30, 4) * k
				if id == "flour": _oval(o, Vector2(12, 13) * k, ch, 2.8 * k)
				elif id == "oil":
					draw_rect(Rect2(o - Vector2(11, 14) * k, Vector2(22, 28) * k), ch, false, 2.8 * k)
					draw_line(o - Vector2(11, 0) * k, o + Vector2(11, 0) * k, ch, 2 * k, true)
				elif i < 2: draw_rect(Rect2(o - Vector2(13, 4) * k, Vector2(26, 14) * k), ch, false, 2.8 * k)
			if id == "oil": for q in [Vector2(-24, -28), Vector2(-54, -22)]:
				draw_polyline(PackedVector2Array([c + (q + Vector2(-7, 14)) * k, c + (q + Vector2(-9, 2)) * k, c + (q + Vector2(0, -20)) * k, c + (q + Vector2(9, 2)) * k, c + (q + Vector2(6, 14)) * k]), ch, 3 * k, true)
			elif id == "cloth":
				for q in [Vector2(-30, -30), Vector2(-78, -44)]:
					var wave := PackedVector2Array()
					for i in 13: wave.append(c + (q + Vector2(i * 4 - 24, 7 * sin(i * .8))) * k)
					for i in 13: wave.append(c + (q + Vector2(24 - i * 4, 18 + 7 * sin((12 - i) * .8))) * k)
					wave.append(wave[0])
					draw_polyline(wave, ch, 2.8 * k, true)
			else: for x: float in [-90, -104]:      # (and two who run, with a sack each)
				draw_circle(c + Vector2(x, 30) * k, 5 * k, ch)
				draw_polyline(PackedVector2Array([c + Vector2(x - 6, 50) * k, c + Vector2(x, 38) * k, c + Vector2(x + 5, 50) * k]), ch, 2.8 * k, true)
				_oval(c + Vector2(x, 18) * k, Vector2(8, 7) * k, ch, 2.4 * k)
		"hay", "fold", "trough":      # a cage with its door open, and what is to go in it
			var o := c + Vector2(46, 6) * k
			draw_rect(Rect2(o - Vector2(34, 32) * k, Vector2(68, 64) * k), ch, false, 3.4 * k)
			for i in 4: draw_line(o + Vector2(-20 + i * 14, -30) * k, o + Vector2(-20 + i * 14, 30) * k, ch, 2.4 * k, true)
			var q := c + Vector2(-46, 8) * k
			if id == "hay":
				draw_polyline(PackedVector2Array([q + Vector2(-38, 30) * k, q + Vector2(-28, -8) * k, q + Vector2(0, -34) * k, q + Vector2(28, -8) * k, q + Vector2(38, 30) * k, q + Vector2(-38, 30) * k]), ch, 3 * k, true)
				for i in 9: draw_line(q + Vector2(-24 + i * 6, 22 - 6 * (i % 3)) * k, q + Vector2(-20 + i * 5, 6 - 7 * (i % 3)) * k, ch, 1.8 * k, true)
				draw_arc(q + Vector2(0, 30) * k, 11 * k, PI, TAU, 10, ch, 4 * k, true)
			elif id == "fold": for i in 3:
				var s := q + Vector2([-24, 20, 0][i], [-12, -8, 24][i]) * k
				_oval(s, Vector2(16, 11) * k, ch, (2.6 if i < 2 else 4.4) * k)
				draw_circle(s + Vector2(17, -4) * k, 5 * k, ch)
				for x: float in [-7, 7]: draw_line(s + Vector2(x, 10) * k, s + Vector2(x, 19) * k, ch, 2.4 * k, true)
			else:
				draw_polyline(PackedVector2Array([q + Vector2(-36, 4) * k, q + Vector2(-30, 30) * k, q + Vector2(30, 30) * k, q + Vector2(36, 4) * k]), ch, 3.4 * k, true)
				_oval(q + Vector2(0, -8) * k, Vector2(17, 16) * k, ch, 3 * k)
				draw_colored_polygon(PackedVector2Array([q + Vector2(-8, -8) * k, q + Vector2(2, -13) * k, q + Vector2(9, -8) * k, q + Vector2(2, -3) * k]), ch)
		"wenzel":      # two on a rope, and the gully
			draw_polyline(PackedVector2Array([c + Vector2(-70, 50) * k, c + Vector2(-34, -44) * k, c + Vector2(6, -20) * k, c + Vector2(40, -52) * k, c + Vector2(74, 50) * k]), ch, 3 * k, true)
			draw_line(c + Vector2(4, -18) * k, c + Vector2(-6, 48) * k, Color(ch, .5), 5 * k, true)
			for q in [Vector2(-18, -18), Vector2(14, 20)]: draw_circle(c + q * k, 5 * k, ch)
			draw_line(c + Vector2(-18, -18) * k, c + Vector2(14, 20) * k, ch, 2 * k, true)
		"ember":       # a pot with a light in it
			_oval(c + Vector2(0, 8) * k, Vector2(44, 34) * k, ch, 4 * k)
			_oval(c + Vector2(0, -14) * k, Vector2(32, 9) * k, ch, 3 * k)
			draw_circle(c + Vector2(0, -15) * k, 5 * k, ch)
			for i in 5: draw_line(c + Vector2((i - 2) * 13, -30) * k, c + Vector2((i - 2) * 19, -50) * k, ch, 3 * k, true)
		"iceblock":
			var bk := [Vector2(-46, -16), Vector2(6, -34), Vector2(50, -18), Vector2(50, 26), Vector2(-4, 46), Vector2(-46, 26)]
			draw_polyline(PackedVector2Array((bk + [bk[0]]).map(func(q): return c + q * k)), ch, 3.4 * k, true)
			draw_polyline(PackedVector2Array([c + bk[0] * k, c + Vector2(-2, 2) * k, c + bk[2] * k]), ch, 3 * k, true)
			draw_line(c + Vector2(-2, 2) * k, c + bk[4] * k, ch, 3 * k, true)
			for i in 3: _oval(c + Vector2(-30 + i * 30, 54) * k, Vector2(3, 5) * k, ch, 2.4 * k)
		"iron":        # a lizard as whoever ran from it remembers it, and the axe
			draw_polyline(PackedVector2Array([c + Vector2(88, 30) * k, c + Vector2(58, 4) * k, c + Vector2(30, 10) * k, c + Vector2(-34, 12) * k, c + Vector2(-60, 4) * k, c + Vector2(-86, 6) * k, c + Vector2(-88, -8) * k, c + Vector2(-62, -20) * k, c + Vector2(-30, -26) * k, c + Vector2(30, -20) * k, c + Vector2(62, -10) * k, c + Vector2(88, 30) * k]), ch, 3.6 * k, true)
			draw_circle(c + Vector2(-66, -9) * k, 3.6 * k, ch)
			for i in 4: draw_polyline(PackedVector2Array([c + Vector2(-86 + i * 8, 6) * k, c + Vector2(-82 + i * 8, 13) * k, c + Vector2(-78 + i * 8, 6) * k]), ch, 2.4 * k, true)
			for x: float in [-34, -14, 18, 36]: draw_polyline(PackedVector2Array([c + Vector2(x, 10) * k, c + Vector2(x - 6, 34) * k, c + Vector2(x - 16, 36) * k]), ch, 3.4 * k, true)
			for i in 7: draw_line(c + Vector2(-26 + i * 10, -22) * k, c + Vector2(-32 + i * 10, 6) * k, Color(ch, .4), 2.2 * k, true)
			draw_line(c + Vector2(54, -52) * k, c + Vector2(74, -30) * k, ch, 3.6 * k, true)
			draw_polyline(PackedVector2Array([c + Vector2(46, -50) * k, c + Vector2(60, -60) * k, c + Vector2(66, -48) * k, c + Vector2(54, -44) * k]), ch, 3 * k, true)
		"beats":       # a stick man with claws, and rings out of its chest
			for i in 4: _oval(c + Vector2(0, 2) * k, Vector2(16 + i * 22, 12 + i * 15) * k, Color(ch, .8 - i * .18), 2.6 * k)
			draw_polyline(PackedVector2Array([c + Vector2(-16, 50) * k, c + Vector2(-8, 22) * k, c + Vector2(0, -22) * k, c + Vector2(8, 22) * k, c + Vector2(16, 50) * k]), ch, 4 * k, true)
			for m in [-1, 1]:
				draw_polyline(PackedVector2Array([c + Vector2(0, -14) * k, c + Vector2(m * 28, -8) * k, c + Vector2(m * 40, -32) * k]), ch, 4 * k, true)
				for i in 3: draw_line(c + Vector2(m * 40, -32) * k, c + Vector2(m * (32 + i * 10), -46 + absf(i - 1) * 4) * k, ch, 2.4 * k, true)
			draw_polyline(PackedVector2Array([c + Vector2(-12, -30) * k, c + Vector2(-7, -52) * k, c + Vector2(0, -38) * k, c + Vector2(7, -52) * k, c + Vector2(12, -30) * k, c + Vector2(0, -22) * k, c + Vector2(-12, -30) * k]), ch, 3 * k, true)
			draw_circle(c + Vector2(0, 2) * k, 5.4 * k, ch)
		"heap":        # what she saw: a big thing with a hole where the stone went
			for i in 40:
				var a := TAU * i / 40.0
				var o := c + Vector2(cos(a) * 72, sin(a) * 40 + 6) * k * (1 + .12 * sin(i * 5.1))
				draw_arc(o, 9 * k, a - 1.6, a + 1.6, 8, ch, 2.6 * k, true)
			_oval(c + Vector2(20, -4) * k, Vector2(15, 12) * k, ch, 2.6 * k)
			for q in [Vector2(-36, -6), Vector2(-22, -8)]: draw_circle(c + q * k, 3.4 * k, ch)
			draw_line(c + Vector2(-78, 50) * k, c + Vector2(-78, 34) * k, ch, 2.4 * k)      # (a man, to say how big)
			draw_circle(c + Vector2(-78, 30) * k, 3.4 * k, ch)
		"sickles":     # a leg with a clean cut across it, and three strokes of wind going off
			draw_polyline(PackedVector2Array([c + Vector2(-34, -52) * k, c + Vector2(-30, -6) * k, c + Vector2(-36, 34) * k, c + Vector2(-34, 48) * k, c + Vector2(16, 48) * k, c + Vector2(14, 38) * k, c + Vector2(-10, 30) * k, c + Vector2(-4, -6) * k, c + Vector2(0, -52) * k]), ch, 3.6 * k, true)
			draw_line(c + Vector2(-46, 14) * k, c + Vector2(12, -8) * k, ch, 5 * k, true)
			for i in 3: draw_arc(c + Vector2(40, 30 - i * 24) * k, (30 - i * 3) * k, -2.4, -.5, 14, Color(ch, .9 - i * .15), 3.4 * k, true)
		"deaf":        # a foot, and rings round it
			for i in 4: _oval(c + Vector2(-30, 22) * k, Vector2(16 + i * 20, 6 + i * 8) * k, Color(ch, .85 - i * .18), 2.6 * k)
			draw_circle(c + Vector2(-30, 20) * k, 6 * k, ch)
			draw_polyline(PackedVector2Array([c + Vector2(84, 46) * k, c + Vector2(66, 30) * k, c + Vector2(70, 8) * k, c + Vector2(50, -10) * k, c + Vector2(20, -6) * k]), ch, 9 * k, true)


static var _drawn := {}


func _oval(c: Vector2, h: Vector2, col: Color, w_: float) -> void:
	var pts := PackedVector2Array()
	for i in 29: pts.append(c + Vector2(cos(TAU * i / 28), sin(TAU * i / 28)) * h)
	draw_polyline(pts, col, w_, true)

class_name ArchiveBaths
extends Node2D
## The monks' baths, off the canal (v0.93): the Archive's secret, whose element is steam. Someone drew three books on the
## mirror with a finger; steam brings them out. The bookcase beside it has those drawings on its spines: pulled in that
## order, it moves aside. Every other element does something to the glass, so it can be found out by trying.
## Places, numbers and words are in ArchiveData. In Archive.w.baths: {fog, white, wet, breath, out, back, slide, e, body}.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func glass() -> Vector2: return Archive.box(ArchiveData.MIRROR).get_center()
static func b() -> Dictionary: return Archive.w.get("baths", {})
static func book_at(i: int) -> Vector2: return Archive.at([ArchiveData.BOOKCASE[0] + .85 + i * 1.05, ArchiveData.BOOKCASE[1] + 1.25])
static func is_out(i: int) -> bool: return b().get("out", []).has(i)
static func solved() -> bool: return Archive._d().get("bookcase", false)


## Which three, in which order: another in each game.
static func order() -> Array:
	var d := Archive._d()
	if not d.has("books"):
		var all := range(ArchiveData.BOOKS.size())
		all.shuffle()
		d.books = all.slice(0, 3)
	return d.books.map(func(i) -> int: return int(i))


static func build(zone: Zone) -> void:
	order()
	Archive.w.baths = {"fog": 0.0, "white": 0.0, "wet": 0.0, "dry": 0.0, "breath": -2.0, "at": 0.0, "out": [], "back": 0.0, "slide": ArchiveData.SLIDES if solved() else 0.0, "e": null,
		"body": null if solved() else Forge._shut(zone, Rect2(Archive.at([ArchiveData.BOOKCASE[0], 13]), Archive.at([ArchiveData.BOOKCASE[2], 1])))}
	var S := ArchiveData.T
	zone.map.rects.append([31.4 * S, 18.6 * S, 4.4 * S, 2.2 * S, Zone.LOW])
	var view := ArchiveBaths.new()
	view.name = "ArchiveBaths"
	view.z_index = -8
	zone.add_child(view)
	if not solved():
		# (the room behind is rock to your eyes until the bookcase moves)
		var cover := Sprite2D.new()
		cover.name = "Cover"
		var tex: Texture2D = load(zone.map.img)
		var k: float = tex.get_width() / zone.size.x
		var h: Array = ArchiveData.HIDDEN_ROOM
		cover.texture = tex
		cover.region_enabled = true
		cover.region_rect = Rect2(Archive.at(ArchiveData.COVER_FROM) * k, Archive.at([h[2], h[3]]) * k)
		cover.scale = Vector2.ONE / k
		cover.centered = false
		cover.position = Archive.at(h)
		cover.z_index = 3
		zone.add_child(cover)


static func lay(world: GameWorld) -> void:
	# (just before the wall, where your magic gets to)
	b().e = Spire._stand_in(world, Vector2(glass().x, 14.1 * ArchiveData.T), 1.5, "ark-mirror")


# ---------------------------------------------------------------- the glass

static func _here() -> bool: return Archive.on(Run.zone) and Archive.w.get("n", 0) == 3 and Archive.w.get("zone") == Run.zone
static func _tries() -> Array:
	var d := Archive._d()
	if not d.has("mirror"): d.mirror = []
	return d.mirror


## Can you conjure at the mirror from here?
static func answers(verb: String) -> bool:
	if verb != "create" or not _here(): return false
	var m := Archive.box(ArchiveData.MIRROR)
	var P := Run.P.position
	return P.distance_to(P.clamp(m.position, m.end)) < ArchiveData.REACH * ArchiveData.T
static func found() -> bool: return not _tries().is_empty()
static func tried(el: String) -> bool: return _tries().has(el)


static func conjure(el: String) -> void:
	if not _here(): return
	if not tried(el): _tries().append(el)
	mark(el)
	Save.save()


## What each element does to the glass.
static func mark(el: String) -> void:
	var q := b()
	if q.is_empty(): return
	var was := [q.fog > 0, q.white > 0]
	var say := ""
	match el:
		"steam":
			q.white = 0.0
			q.wet = 0.0
			q.fog = ArchiveData.FOG
			if not was[0]:
				say = ArchiveData.MIRROR_FOG
				Sound.play("hit_steam", glass())
		"water":
			q.fog = 0.0
			q.white = 0.0
			if q.wet <= 0: say = ArchiveData.MIRROR_WET
			q.wet = 3.0
		"frost":
			q.fog = 0.0
			q.wet = 0.0
			q.white = ArchiveData.WHITE
			if not was[1]: say = ArchiveData.MIRROR_WHITE
		"fire":
			if q.dry <= 0: say = ArchiveData.MIRROR_DRY
			q.dry = 2.0
			q.fog = 0.0
			q.white = 0.0
			q.wet = 0.0
		_:
			if q.dry <= 0: say = ArchiveData.MIRROR_NO
			q.dry = 2.0
	if say != "": Run.toast(T(say), Color(MagicData.ELEMENTS[el].c).lightened(.3))


# ---------------------------------------------------------------- the books

static func near(p: Vector2) -> String:
	if solved() or b().back > 0 or p.y > 16.2 * ArchiveData.T: return ""
	for i in ArchiveData.BOOKS.size():
		if absf(p.x - book_at(i).x) < .53 * ArchiveData.T and p.y > 13 * ArchiveData.T: return "archive:book:%d" % i
	return ""


static func pull(i: int) -> void:
	var q := b()
	if solved() or q.back > 0: return
	Sound.play("latch", book_at(i))
	if q.out.has(i):
		q.out.erase(i)
		return
	q.out.append(i)
	if q.out.size() < 3: return
	if q.out == order():
		Archive._d().bookcase = true
		Run.toast(T(ArchiveData.BOOKS_YES), Color("#e8d9c0"))
		Sound.play("drawbridge", book_at(3))
		Save.save()
	else: q.back = .7


static func update(P: Player, dt: float) -> void:
	var q := b()
	for k in ["fog", "white", "wet", "dry"]: q[k] = maxf(0, q[k] - dt)
	if q.back > 0:
		q.back -= dt
		if q.back <= 0:
			q.out = []
			Sound.play("creak", book_at(3))
			Run.toast(T(ArchiveData.BOOKS_NO), Color("#c99a66"))
	if solved() and q.slide < ArchiveData.SLIDES:
		q.slide += dt
		var cover: Node2D = Run.zone.get_node_or_null("Cover")
		if cover: cover.modulate.a = 1 - smoothstep(.2, 1.0, q.slide / ArchiveData.SLIDES)
		if q.slide >= ArchiveData.SLIDES * .7 and q.body != null:
			q.body.queue_free()
			q.body = null
		if q.slide >= ArchiveData.SLIDES and cover: cover.queue_free()
	# by the glass, your breath
	var m := Archive.box(ArchiveData.MIRROR)
	var close: bool = P.position.distance_to(P.position.clamp(m.position, m.end)) < ArchiveData.BREATH * ArchiveData.T
	if q.breath > 0 or close:
		q.breath += dt
		if q.breath > ArchiveData.BREATH_EVERY: q.breath = 0.0
		if q.breath - dt <= 0 and q.breath > 0: q.at = clampf(P.position.x, m.position.x + 40, m.end.x - 40)
	else: q.breath = move_toward(q.breath, 0, dt)


# ---------------------------------------------------------------- drawing (stand-ins)

func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Archive.w.get("zone") != get_parent(): return
	if not Deep.seen(self, Archive.at([43, 18]), 800): return
	_draw_pipes()
	_draw_tub()
	_draw_mirror()
	_draw_bookcase()


## The drawings, as anyone would do them with a finger: lines between -1 and 1.
static func strokes(what: String) -> Array:
	var ring := func(c: Vector2, rx: float, ry: float, a := 0.0, z := TAU) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in 21: out.append(c + Vector2(cos(lerpf(a, z, i / 20.0)) * rx, sin(lerpf(a, z, i / 20.0)) * ry))
		return out
	match what:
		"fish": return [ring.call(Vector2(-.15, 0), .65, .38), PackedVector2Array([Vector2(.45, -.08), Vector2(.95, -.42), Vector2(.88, .42), Vector2(.45, .1)]), ring.call(Vector2(-.45, -.08), .06, .06)]
		"moon":
			var out: PackedVector2Array = ring.call(Vector2(.05, 0), .8, .85, .9, TAU - .9)
			var inner: PackedVector2Array = ring.call(Vector2(.42, 0), .58, .68, TAU - 1.7, 1.7)
			out.append_array(inner)
			out.append(out[0])
			return [out]
		"key": return [ring.call(Vector2(-.55, 0), .33, .33), PackedVector2Array([Vector2(-.22, 0), Vector2(.9, 0)]), PackedVector2Array([Vector2(.5, 0), Vector2(.5, .36)]), PackedVector2Array([Vector2(.85, 0), Vector2(.85, .42)])]
		"tree": return [PackedVector2Array([Vector2(0, .95), Vector2(0, .2)]), ring.call(Vector2(0, -.3), .62, .55), PackedVector2Array([Vector2(0, .25), Vector2(-.28, -.15)]), PackedVector2Array([Vector2(0, .1), Vector2(.27, -.3)])]
		"boat": return [PackedVector2Array([Vector2(-.9, .3), Vector2(.9, .3), Vector2(.55, .8), Vector2(-.55, .8), Vector2(-.9, .3)]), PackedVector2Array([Vector2(0, .3), Vector2(0, -.9)]), PackedVector2Array([Vector2(0, -.9), Vector2(.65, .05), Vector2(0, .05)])]
		"star":
			var s := PackedVector2Array()
			for i in 6: s.append(Vector2.from_angle(-PI / 2 + i * TAU * 2 / 5) * .92)
			return [s]
		_: return [ring.call(Vector2(0, .42), .98, .95, PI + .45, TAU - .45), ring.call(Vector2(0, -.42), .98, .95, .45, PI - .45), ring.call(Vector2.ZERO, .24, .26)]


func _finger(what: String, p: Vector2, r: float, c: Color, wide: float, only := -1) -> void:
	var all := strokes(what)
	for i in all.size():
		if only >= 0 and i != only: continue
		var pts := PackedVector2Array()
		for q in all[i]: pts.append(p + q * r)
		draw_polyline(pts, c, wide, true)
		for q in [pts[0], pts[pts.size() - 1]]: draw_circle(q, wide * .5, c)


## The glass: dark and clear, with whatever is on it now.
func _draw_mirror() -> void:
	var q := b()
	var r := Archive.box(ArchiveData.MIRROR)
	draw_rect(r.grow(9), Color("#3a2c18"))
	draw_rect(r.grow(7), Archive.BRASS.darkened(.25))
	draw_rect(r.grow(3), Color("#5a4524"))
	draw_rect(r, Color("#26414b"))
	draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * .45)), Color("#31525e"))
	for k in 3:
		var x: float = r.position.x + r.size.x * (.14 + .3 * k)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 34, r.position.y), Vector2(x + 58 - 8 * k, r.position.y), Vector2(x + 14 - 8 * k, r.end.y), Vector2(x - 10, r.end.y)]), Color(.75, .92, .96, .1))
	# you, in it, when you stand before it
	var P := Run.P.position
	if P.x > r.position.x + 20 and P.x < r.end.x - 20 and P.y < r.end.y + 150 and q.fog <= 0 and q.white <= 0:
		var up := Vector2(P.x, r.end.y - 14 + (P.y - r.end.y) * .16)
		draw_circle(up - Vector2(0, 22), 11, Color(.05, .09, .12, .5))
		draw_colored_polygon(PackedVector2Array([Vector2(up.x - 17, r.end.y), up + Vector2(-13, -13), up + Vector2(13, -13), Vector2(up.x + 17, r.end.y)]), Color(.05, .09, .12, .5))
	var clear := Color("#24404c")
	if q.fog > 0:
		var a := minf(1, q.fog / 6) * smoothstep(0, 1.2, ArchiveData.FOG - q.fog)
		draw_rect(r, Color(.78, .85, .86, .82 * a))
		for k in 16:
			var c := r.position + Vector2(Effects.hh(k * 3.3) * r.size.x, Effects.hh(k * 7.7) * r.size.y)
			var rad := minf(26, minf(minf(c.x - r.position.x, r.end.x - c.x), minf(c.y - r.position.y, r.end.y - c.y)))
			if rad > 4: draw_circle(c, rad, Color(.9, .95, .95, .13 * a))
		for i in 3:
			var c := r.position + Vector2(r.size.x * (i + .5) / 3, r.size.y * .43)
			_finger(ArchiveData.BOOKS[order()[i]], c, 32, Color(clear, .95 * a), 6)
			# one dot, two, three: the order
			for k in i + 1: draw_circle(c + Vector2((k - i / 2.0) * 15, 46), 4, Color(clear, .95 * a))
			# a drop runs down from each
			var fall := fmod(Run.time * .12 + i * .37, 1.0)
			draw_line(c + Vector2(20 - i * 14, 26), c + Vector2(20 - i * 14, 26 + 34 * fall), Color(clear, .45 * a), 2.5, true)
	if q.white > 0:
		var a := minf(1, q.white / 4) * smoothstep(0, .8, ArchiveData.WHITE - q.white)
		draw_rect(r, Color(.9, .97, 1, .95 * a))
		for k in 22:
			var c := r.position + Vector2(Effects.hh(k * 2.1) * r.size.x, Effects.hh(k * 5.9) * r.size.y)
			for s in 3:
				var way := Vector2.from_angle(s * PI / 3 + k) * 13
				var lo := r.position + Vector2(2, 2)
				draw_line((c - way).clamp(lo, r.end - Vector2(2, 2)), (c + way).clamp(lo, r.end - Vector2(2, 2)), Color(.66, .84, .94, .7 * a), 1.5, true)
	if q.wet > 0:
		for k in 24:
			var x := r.position.x + (k + .5) * r.size.x / 24
			var y := r.position.y + r.size.y * fmod(Run.time * (.7 + .5 * Effects.hh(k)) + Effects.hh(k * 4.4), 1.0)
			draw_line(Vector2(x, maxf(r.position.y, y - 26)), Vector2(x, y), Color(.7, .92, 1, .55 * minf(1, q.wet)), 3, true)
	if q.breath > 0 and q.breath < ArchiveData.BREATH_T and q.fog <= 0 and q.white <= 0 and q.wet <= 0:
		var a := sin(PI * q.breath / ArchiveData.BREATH_T)
		var c := Vector2(q.at, r.end.y - 48)
		for k in 4: draw_circle(c, 38 - k * 7, Color(.8, .88, .9, .2 * a))
		# (one line of something, no more)
		var i := clampi(int((q.at - r.position.x) / r.size.x * 3), 0, 2)
		_finger(ArchiveData.BOOKS[order()[i]], c, 26, Color(clear, .9 * a), 5, 0)


func _draw_bookcase() -> void:
	var q := b()
	var r := Archive.box(ArchiveData.BOOKCASE)
	var u: float = smoothstep(0, 1, q.slide / ArchiveData.SLIDES)
	# (it goes along the wall)
	r.position.x += u * 6.4 * ArchiveData.T
	draw_rect(Rect2(r.position + Vector2(6, 8), r.size), Color(0, 0, 0, .4))
	draw_rect(r, Archive.WOOD_D)
	draw_rect(r.grow(-4), Archive.WOOD, false, 5)
	draw_rect(r.grow(-9), Color("#1b130d"))
	for i in ArchiveData.BOOKS.size():
		var out: float = 1.0 if q.out.has(i) or solved() and order().has(i) else 0.0
		var p := book_at(i) + Vector2(u * 6.4 * ArchiveData.T, 3 + 13 * out)
		var s := Rect2(p - Vector2(20, 46), Vector2(40, 92))
		var c: Color = [Color("#7a3f38"), Color("#3a5a70"), Color("#7d6334"), Color("#46664a"), Color("#5f4570"), Color("#8a7a5c"), Color("#3f6a68")][i]
		if out > 0: draw_rect(Rect2(s.position + Vector2(5, 9), s.size), Color(0, 0, 0, .5))
		draw_rect(s, c.darkened(.3))
		draw_rect(Rect2(s.position + Vector2(3, 2), s.size - Vector2(9, 4)), c.lightened(.06 + .1 * out))
		for y in [12, 78]: draw_line(s.position + Vector2(2, y), s.position + Vector2(38, y), Archive.BRASS, 2.5)
		_finger(ArchiveData.BOOKS[i], p + Vector2(-1, -1), 13.5, Color("#f0dfae"), 2.4)


## An empty tub, with the ring the last bath left.
func _draw_tub() -> void:
	var c := Archive.at([33.6, 19.7])
	for q in [[Vector2(6, 9), 0.0, Color(0, 0, 0, .4)], [Vector2.ZERO, 0.0, Color("#6f7674")], [Vector2.ZERO, 5.0, Color("#aab0aa")], [Vector2.ZERO, 14.0, Color("#59615f")], [Vector2.ZERO, 22.0, Color("#737b77")]]:
		var s := StyleBoxFlat.new()
		s.bg_color = q[2]
		s.set_corner_radius_all(int(48 - q[1]))
		s.corner_detail = 12
		draw_style_box(s, Rect2(c - Vector2(106, 54) + q[0], Vector2(212, 108)).grow(-q[1]))
	draw_circle(c + Vector2(62, 0), 8, Color("#1b2022"))
	draw_circle(c + Vector2(62, 0), 8, Archive.BRASS.darkened(.3), false, 2.5, true)
	draw_arc(c + Vector2(-30, 8), 26, .4, 2.2, 14, Color("#565d58"), 2, true)


## The pipes that brought hot water, broken off over the tub.
func _draw_pipes() -> void:
	var c := Color("#8a5a38")
	var runs := [[[29.5, 14.4], [29.9, 14.4], [29.9, 17.2]], [[29.9, 18.5], [29.9, 19.7], [31.1, 19.7]]]
	for run in runs:
		var pts := PackedVector2Array(run.map(func(q): return Archive.at(q)))
		draw_polyline(pts, c.darkened(.55), 15)
		draw_polyline(pts, c, 9)
		draw_polyline(pts, c.lightened(.3), 2.5)
		for q in pts: draw_circle(q, 10, c.darkened(.3))
	for q in [[29.9, 17.25], [29.9, 18.45]]:
		var p := Archive.at(q)
		for k in 5: draw_line(p, p + Vector2(-9 + k * 4.5, (9 + 5 * Effects.hh(k + q[1])) * (1 if q[1] < 18 else -1)), c.darkened(.15), 4, true)
	# cold, and a drop now and then
	var t := fmod(Run.time, 3.4)
	var e := Archive.at([29.9, 17.85])
	if t < .5: draw_circle(e + Vector2(0, -12 + 20 * t), 3, Color("#9fd0e0"))
	elif t < 1.1: draw_arc(e, 4 + 22 * (t - .5), 0, TAU, 20, Color(.62, .82, .88, 1.1 - t), 1.5, true)
	draw_circle(e, 13, Color(.2, .32, .36, .45))

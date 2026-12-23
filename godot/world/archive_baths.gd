class_name ArchiveBaths
extends Node2D
## The monks' baths, off the canal (v0.93): the Archive's secret, whose element is steam. Someone drew four signs on the
## mirror with a finger; steam brings them out, for a while. The bookcase beside it has signs like those on nine of its books:
## the four, pulled in their order, move it aside. Every other element does something to the glass, so it can be found out by
## trying. In the room both are seen from above; you look at them from the front (v0.104, FrontView).
## Places, numbers and words are in ArchiveData. In Archive.w.baths: {fog, white, wet, dry, since, out, back, slide, e, body}.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func glass() -> Vector2: return Archive.box(ArchiveData.MIRROR).get_center()
static func b() -> Dictionary: return Archive.w.get("baths", {})
static func is_out(id: String) -> bool: return b().get("out", []).has(id)
static func solved() -> bool: return Archive._d().get("bookcase", false)


## What is drawn on the glass, from left to right: [[sign, its number], ...], another in each game. The numbers (the dots
## under it) say the order, and never run along the glass: that they mean an order is for the player to see.
static func glass_signs() -> Array:
	var d := Archive._d()
	if not d.has("glass"):
		d.erase("books")  # (three drawings of other things, before v0.104)
		var kin: Array = ArchiveData.SIGNS.duplicate(true)
		for k in kin: k.shuffle()
		kin.shuffle()
		var four := [kin[0][0], kin[0][1], kin[1][0], kin[2][0]]
		four.shuffle()
		var nums := [1, 2, 3, 4]
		while nums == [1, 2, 3, 4] or nums == [4, 3, 2, 1]: nums.shuffle()
		d.glass = range(4).map(func(i): return [four[i], nums[i]])
	return d.glass.map(func(q): return [q[0], int(q[1])])


## The four books, in their order.
static func order() -> Array:
	var all := glass_signs()
	all.sort_custom(func(p, q): return p[1] < q[1])
	return all.map(func(q): return q[0])


static func build(zone: Zone) -> void:
	order()
	var c: Array = ArchiveData.BOOKCASE
	Archive.w.baths = {"fog": 0.0, "white": 0.0, "wet": 0.0, "dry": 0.0, "since": 0.0, "out": [], "back": 0.0, "slide": ArchiveData.SLIDES if solved() else 0.0, "e": null,
		"body": Forge._shut(zone, Rect2(Archive.at([c[0], 13]), Archive.at([c[2], c[1] + c[3] - 13])))}
	Archive.w.baths.body.position.x = _slid()
	for r in [ArchiveData.BATH, ArchiveData.MIRROR_SHELF]:
		var q := Archive.box(r)
		zone.map.rects.append([q.position.x, q.position.y, q.size.x, q.size.y, Zone.LOW])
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


## Conjured at the glass, from the room or before it. Gives back what there is to say about it.
static func conjure(el: String) -> String:
	if not _here(): return ""
	if not tried(el): _tries().append(el)
	var say := mark(el)
	Save.save()
	return say


static func told(say: String, el: String) -> void:
	if say != "": Run.toast(T(say), Color(MagicData.ELEMENTS[el].c).lightened(.3))


## What each element does to the glass.
static func mark(el: String) -> String:
	var q := b()
	if q.is_empty(): return ""
	var was := [q.fog > 0, q.white > 0]
	var say := ""
	match el:
		"steam":
			q.white = 0.0
			q.wet = 0.0
			if not was[0]: q.since = 0.0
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
	return say


# ---------------------------------------------------------------- the books

## What there is here to look at from the front.
static func near(p: Vector2) -> String:
	for q in [["mirror", ArchiveData.MIRROR], ["books", ArchiveData.BOOKCASE]]:
		if q[0] == "books" and solved(): continue
		var r := Archive.box(q[1])
		if p.x > r.position.x and p.x < r.end.x and p.y > r.position.y and p.y < r.end.y + ArchiveData.LOOK * ArchiveData.T: return "archive:look:" + q[0]
	return ""


## Pull a marked book, or push it back in. The fourth decides.
static func pull(id: String) -> void:
	var q := b()
	if solved() or q.back > 0: return
	Sound.play("latch", Archive.box(ArchiveData.BOOKCASE).get_center())
	if q.out.has(id):
		q.out.erase(id)
		return
	q.out.append(id)
	if q.out.size() < 4: return
	if q.out == order():
		Archive._d().bookcase = true
		Save.save()
	else: q.back = ArchiveData.BACK


## What goes on by itself, whether you are in the room or looking at it from the front. Gives back what there is to say.
static func tick(dt: float) -> String:
	var q := b()
	for k in ["fog", "white", "wet", "dry"]: q[k] = maxf(0, q[k] - dt)
	q.since += dt
	if q.back <= 0: return ""
	q.back -= dt
	if q.back > 0: return ""
	q.out = []
	Sound.play("creak", Archive.box(ArchiveData.BOOKCASE).get_center())
	return ArchiveData.BOOKS_NO


## How far along the wall the bookcase has gone.
static func _slid() -> float: return smoothstep(0, 1, b().slide / ArchiveData.SLIDES) * 6.0 * ArchiveData.T


static func update(P: Player, dt: float) -> void:
	var q := b()
	var say := tick(dt)
	if say != "": Run.toast(T(say), Color("#c99a66"))
	if solved() and q.slide < ArchiveData.SLIDES:
		if q.slide == 0:
			Run.toast(T(ArchiveData.BOOKS_YES), Color("#e8d9c0"))
			Sound.play("drawbridge", Archive.box(ArchiveData.BOOKCASE).get_center())
		q.slide += dt
		q.body.position.x = _slid()
		# (it doesn't run you over: you step out of its way)
		var r := Archive.box(ArchiveData.BOOKCASE)
		r.position.x += _slid()
		if r.grow(P.r).has_point(P.position): P.position.y = r.end.y + P.r + 1
		var cover: Node2D = Run.zone.get_node_or_null("Cover")
		if cover: cover.modulate.a = 1 - smoothstep(.2, 1.0, q.slide / ArchiveData.SLIDES)
		if q.slide >= ArchiveData.SLIDES and cover: cover.queue_free()


# ---------------------------------------------------------------- drawing, from above (the pipes are still stand-ins)

var _art := {}


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	if get_parent() != Run.zone or Archive.w.get("zone") != get_parent(): return
	if not Deep.seen(self, Archive.at([43, 18]), 800): return
	_draw_pipes()
	_draw_tub()
	_draw_mirror()
	_draw_bookcase()


## A piece of the Cartographer's (tools/carto/baths.cjs), its top left corner at p. part: only this much of it, in squares.
func _piece(name_: String, p: Vector2, part := Rect2()) -> void:
	if not _art.has(name_): _art[name_] = load("res://assets/archive/%s.webp" % name_)
	var t: Texture2D = _art[name_]
	var px := 70.0
	if part.size == Vector2.ZERO: part = Rect2(Vector2.ZERO, t.get_size() / px)
	draw_texture_rect_region(t, Rect2(p + part.position * ArchiveData.T, part.size * ArchiveData.T), Rect2(part.position * px, part.size * px))


## Its frame, its strip of glass and its stone shelf; what is on the glass shows as little as it would from up here.
func _draw_mirror() -> void:
	var q := b()
	var r := Archive.box(ArchiveData.MIRROR)
	_piece("mirror", r.position - Vector2(.15, .15) * ArchiveData.T)
	var g := Rect2(r.position + Vector2(.42, .1) * ArchiveData.T, Vector2(5.56, .11) * ArchiveData.T)
	if q.white > 0: draw_rect(g, Color(.95, .99, 1, .9 * minf(1, q.white / 4)))
	if q.fog > 0:
		var a: float = minf(1, q.fog / 6)
		draw_rect(g, Color(.9, .95, .95, .8 * a))
		for k in 9:
			var t := fmod(q.since * .35 + k * .37, 1.0)
			draw_circle(g.position + Vector2(g.size.x * (k + .5) / 9 + 8 * sin(k * 5.0 + q.since), 4 + 26 * t), 9 + 15 * t, Color(.88, .94, .95, .2 * a * (1 - t)))
	if q.wet > 0:
		for k in 16:
			var t := fmod(q.wet * 1.4 + Effects.hh(k * 4.4), 1.0)
			draw_circle(g.position + Vector2(g.size.x * (k + .5) / 16, 2 + 14 * t), 2.2, Color(.7, .92, 1, .7 * minf(1, q.wet) * (1 - t)))


func _draw_bookcase() -> void:
	var r := Archive.box(ArchiveData.BOOKCASE)
	var p := r.position - Vector2(.6, .6) * ArchiveData.T
	# (the scrapes at its west end stay on the floor)
	_piece("bookcase", p, Rect2(0, 0, .58, 2.4))
	_piece("bookcase", p + Vector2(_slid(), 0), Rect2(.58, 0, 8.62, 2.4))


## An empty tub, with the ring the last bath left.
func _draw_tub() -> void: _piece("bath", Archive.at(ArchiveData.BATH) - Vector2(.2, .2) * ArchiveData.T)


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

class_name SeekArt
## What Seek draws (v0.179): the old jetty in Hollowmere's grass and the lamps Agda sees over it, the barrels, and the crack Osgood climbed down.
## Stand-ins, by code.

const INK := Color("#15131a")
const WOOD := Color("#7d6a54")
const PALE := Color("#9c8a72")

static var _kept := {}
static func _pic(id: String) -> Texture2D:
	if not _kept.has(id): _kept[id] = load("res://assets/people/town/%s.png" % id)
	return _kept[id]


static func draw(v: Node2D) -> void:
	var w := Seek.w
	if w.zone.id == SeekData.HUB: _jetty(v)
	if w.has("fitch"): for i in 3: _barrel(v, i)
	if w.has("osgood") and Adventurers.where("osgood").site == "": _crack(v)


## Over everybody: the lamps.
static func over(v: Node2D) -> void:
	if Seek.has("agda") and Seek.w.agda.m != null: _lantern(v, Seek.w.agda.m)
	var k := Seek.lamps()
	if k > 0: _boats(v, k)


# ---------------------------------------------------------------- the jetty

static func _jetty(v: Node2D) -> void:
	var a := Seek.sq(SeekData.JETTY[0])
	var b := Seek.sq(SeekData.JETTY[1])
	var u := a.direction_to(b)
	var n := u.orthogonal()
	var L := a.distance_to(b)
	var H := 27.0
	for s in [-1, 1]: for i in 5: Shade.disc(v, a + u * L * (i + .15) / 4.3 + n * s * (H + 1) + Vector2(4, 5), 7)
	for s in [-1, 1]:
		v.draw_line(a + n * s * (H - 9), b - u * 14 + n * s * (H - 9), INK, 9, true)
		v.draw_line(a + n * s * (H - 9), b - u * 14 + n * s * (H - 9), WOOD.darkened(.35), 5.4, true)
	var many := int(L / 13.0)
	for i in many:
		var h := Effects.hh(i * 7.3 + 1.7)
		if i in [3, 9, 10]: continue      # (rotted through)
		var c := a + u * (i + .5) * L / many
		var turn := (h - .5) * (.34 if i == 6 else .09)
		var x := u.rotated(turn) * 5.4
		var y := n.rotated(turn) * (H * (.93 + .1 * h) if i != 13 else H * .55)
		var o := c + (n * -H * .4 if i == 13 else Vector2.ZERO)
		var q := PackedVector2Array([o - x - y, o + x - y, o + x + y, o - x + y])
		v.draw_colored_polygon(PackedVector2Array([o - x * 1.4 - y * 1.06, o + x * 1.4 - y * 1.06, o + x * 1.4 + y * 1.06, o - x * 1.4 + y * 1.06]), INK)
		v.draw_colored_polygon(q, PALE.lerp(WOOD, h))
		v.draw_line(o - y * .8 + x * .3, o + y * (.2 + .6 * h) + x * .3, WOOD.darkened(.22), 1.4, true)
		if h > .45: v.draw_circle(o + y * (h - .3), 3.4, Color("#5f7a3a"))
	for s in [-1, 1]: for i in 5:
		var p: Vector2 = a + u * L * (i + .15) / 4.3 + n * s * (H + 1)
		v.draw_circle(p, 7.4, INK, true, -1, true)
		v.draw_circle(p, 5.6, WOOD.darkened(.1), true, -1, true)
		v.draw_circle(p - Vector2(1, 1), 3.0, PALE, true, -1, true)
	# the rope nobody has caught, still made fast to the last post
	var r := a + u * L * 4.15 / 4.3 - n * (H + 1)
	v.draw_arc(r, 8.6, 0, TAU, 20, INK, 5, true)
	v.draw_arc(r, 8.6, 0, TAU, 20, Color("#c0a878"), 2.8, true)
	var rope := PackedVector2Array()
	for i in 12: rope.append(r + u * (6 + i * 5.0) - n * (5 + 7 * sin(i * .7)))
	v.draw_polyline(rope, INK, 5, true)
	v.draw_polyline(rope, Color("#c0a878"), 2.8, true)
	# and the grass, coming up between the boards
	for i in 26:
		var h := Effects.hh(i * 3.1 + .4)
		var g := a + u * L * Effects.hh(i * 5.7) + n * (h - .5) * H * 2.6
		for k in 3: v.draw_line(g + Vector2(k * 3 - 3, 0), g + Vector2(k * 4 - 4 + sin(Run.time * 1.2 + i) * 1.2, -9 - 4 * h), Color("#4f8a38") if k % 2 else Color("#3c6e2c"), 2, true)


static func _lantern(v: Node2D, m: Mate) -> void:
	var p := m.position + Vector2.from_angle(m.look) * 17 + Vector2.from_angle(m.look).orthogonal() * -13
	v.draw_circle(p, 7.2, Color(INK, m.alpha), true, -1, true)
	v.draw_circle(p, 5.4, Color("#ffcf6a", m.alpha), true, -1, true)
	v.draw_circle(p, 2.8, Color("#fff6d8", m.alpha), true, -1, true)


## The three that come in, one after another, and the fourth, that stays out there: [where, how bright].
static func boats(k: float) -> Array:
	var out := []
	for i in 3:
		var u := clampf((k - i * .13) / .68, 0, 1)
		if u <= 0 or u >= 1: continue
		var from := Vector2(33.5 - i, 38.0 + i * 2.6) * 48
		var to := Vector2(46.2, 40.1 + i * .9) * 48
		var p := from.lerp(to, u) + Vector2(0, 26 * sin(u * 5 + i * 2))
		out.append([p, minf(1, minf(u * 6, (1 - u) * 6))])
	if k > .45: out.append([Vector2(37.4, 46.6) * 48, minf(1, minf((k - .45) * 5, (1 - k) * 8))])
	return out


## Fireflies: near enough to a lamp at the bow, with its light broken under it as if on water.
static func _boats(v: Node2D, k: float) -> void:
	var n := 0
	for q in boats(k):
		n += 1
		var p: Vector2 = q[0]
		var a: float = q[1]
		for i in 5:
			var y := 26.0 + i * 11
			var x := 6 * sin(Run.time * 2.1 + i * 1.7 + n)
			v.draw_line(p + Vector2(x - 13 + i * 1.6, y), p + Vector2(x + 13 - i * 1.6, y), Color("#dfe88a", a * (.5 - i * .085)), 3, true)
		for i in 15:
			var h := Effects.hh(i * 4.7 + n * 31)
			var t := Run.time * (.5 + h * .6) + h * 20
			var o := p + Vector2(cos(t) * (8 + 20 * h), sin(t * 1.3 + i) * (6 + 13 * h) - 4)
			var lit := smoothstep(-.35, .3, sin(t * 2.3 + i * 1.9))
			v.draw_circle(o, 4.4, Color("#a8c848", a * .45 * lit), true, -1, true)
			v.draw_circle(o, 2.4, Color("#f8ffb8", a * lit), true, -1, true)


# ---------------------------------------------------------------- the barrels

static func _barrel(v: Node2D, i: int) -> void:
	var f: Dictionary = Seek.w.fitch
	var his: bool = i == f["in"]
	var j: float = f.jolt if his and f.m == null else 0.0
	var p: Vector2 = f.barrels[i] + Vector2(sin(j * 34) * 3.4 * j, 0)
	Shade.disc(v, p + Vector2(5, 7), 23)
	v.draw_circle(p, 23, INK, true, -1, true)
	v.draw_circle(p, 20.6, Color("#8a5c34"), true, -1, true)
	v.draw_arc(p, 17.6, 0, TAU, 32, Color("#4a4e58"), 3, true)
	var open: bool = his and (Seek._mine("fitch").get("found", false) or f.m != null)
	if not open:
		v.draw_circle(p, 15.4, INK, true, -1, true)
		v.draw_set_transform(p, i * 1.1 + j * .2)
		for k in 4: v.draw_rect(Rect2(-13 if k in [1, 2] else -9.4, -12.4 + k * 6.3, 26 if k in [1, 2] else 18.8, 5.5), Color("#b07c48") if k % 2 else Color("#a06c3c"))
		v.draw_circle(Vector2(4, -3), 2.2, INK)      # (the bung: whoever is inside looks through it)
		v.draw_set_transform(Vector2.ZERO)
		return
	v.draw_circle(p, 15.4, Color("#2a1a10"), true, -1, true)
	if f.m == null:
		var tex: Texture2D = _pic("fitch")
		v.draw_texture_rect_region(tex, Rect2(p - Vector2(14, 14), Vector2(28, 28)), Rect2(57, 58, 28, 28))
	var lid := p + Vector2(31, 15)
	Shade.disc(v, lid + Vector2(3, 4), 14)
	v.draw_circle(lid, 15, INK, true, -1, true)
	v.draw_circle(lid, 12.8, Color("#a06c3c"), true, -1, true)
	for k in 3: v.draw_line(lid + Vector2(-11, -6 + k * 6), lid + Vector2(11, -6 + k * 6), Color("#6e4724"), 1.6, true)


# ---------------------------------------------------------------- the crack

static func _rock(v: Node2D, p: Vector2, r: float, sd: float, c: Color) -> void:
	for q in [[r + 3, INK], [r, c.darkened(.22)], [r * .74, c]]:
		var pts := PackedVector2Array()
		for i in 10: pts.append(p - Vector2(0, 2 if q[0] < r else 0) + Vector2.from_angle(TAU * i / 10 + sd) * q[0] * (.86 + .24 * Effects.hh(sd + i * 2.3)) * Vector2(1.25, .82))
		v.draw_colored_polygon(pts, q[1])


static func _crack(v: Node2D) -> void:
	var o: Dictionary = Seek.w.osgood
	var at := Seek.sq(Adventurers.where("osgood").at)
	var stone := Color("#6c6a72")
	if o.up.is_empty():
		_rock(v, at, 34, 1.3, stone.darkened(.28))
		return _him(v, at + Vector2(0, -4), 0.0)
	var up: Dictionary = o.up
	var k := clampf(up.t / SeekData.FORMS, 0, 1)
	var c := clampf((up.t - SeekData.FORMS) / SeekData.CLIMBS, 0, 1)
	if Adventurers.active("osgood") and o.m == null: pass
	else: c = 1.0
	var to: Vector2 = up.to
	var u := at.direction_to(to)
	var n := u.orthogonal()
	var L := at.distance_to(to) - 34
	var here := at.lerp(to, smoothstep(0, 1, c))
	if up["as"] == "rise":      # the ledge itself, as high as the rim
		var big := smoothstep(0, 1, c)
		_rock(v, at, 34 + 24 * big, 1.3, stone.darkened(.28 * (1 - big)))
		if big > .3: _rock(v, at + u * 44, 30 * minf(1, (big - .3) * 2), 4.2, stone)
	else: _rock(v, at, 34, 1.3, stone.darkened(.28))
	match up["as"]:
		"ladder":
			for s in [-1, 1]:
				v.draw_line(at + n * s * 15, at + n * s * 15 + u * L * k, INK, 9, true)
				v.draw_line(at + n * s * 15, at + n * s * 15 + u * L * k, Color("#aab4c2"), 5, true)
			for i in 7:
				if (i + .5) / 7 > k: break
				var q := at + u * L * (i + .5) / 7
				v.draw_line(q - n * 15, q + n * 15, INK, 8, true)
				v.draw_line(q - n * 14, q + n * 14, Color("#d8e0ea"), 4, true)
		"vines":
			for s in 4:
				var pts := PackedVector2Array()
				for i in 15: pts.append(to - u * L * k * i / 14.0 + n * ((s - 1.5) * 11 + 6 * sin(i * .8 + s * 2)))
				v.draw_polyline(pts, INK, 8, true)
				v.draw_polyline(pts, Color("#4f8a3a") if s % 2 else Color("#68a548"), 4.6, true)
				for i in range(2, 14, 4): v.draw_circle(pts[i] + n * 5, 4.6, Color("#8cc45a"), true, -1, true)
		"ramp":
			var e := to - u * 4
			var q := e - u * (L + 24) * k
			v.draw_colored_polygon(PackedVector2Array([e - n * 31, e + n * 31, q + n * 25, q - n * 25]), INK)
			v.draw_colored_polygon(PackedVector2Array([e - n * 28, e + n * 28, q + n * 22, q - n * 22]), Color("#9fd4ea"))
			v.draw_colored_polygon(PackedVector2Array([e - n * 20, e - n * 6, q - n * 6, q - n * 15]), Color("#dcf4fc"))
		"lift": for i in 12 if c < 1 else 0:
			var h := Effects.hh(i * 3.3)
			var t := fmod(Run.time * 1.1 + h * 5, 1.0)
			v.draw_arc(here + Vector2((h - .5) * 60, 30 - 60 * t), 7 + 12 * t, t * 5 + h * 6, t * 5 + h * 6 + 2.4, 12, Color("#dff6ec", k * (1 - t)), 3, true)
	if o.m == null: _him(v, here + Vector2(0, -4), c)


## Smaller and darker the farther down he is.
static func _him(v: Node2D, p: Vector2, k: float) -> void:
	var tex: Texture2D = _pic("osgood")
	var z := lerpf(.8, 1.0, k)
	v.draw_set_transform(p, PI if k == 0 else (Seek.w.osgood.up.to - p).angle() - PI / 2, Vector2.ONE * z)
	v.draw_texture(tex, Vector2(-71, -72), Color(1, 1, 1).lerp(Color(.62, .62, .74), 1 - k))
	v.draw_set_transform(Vector2.ZERO)

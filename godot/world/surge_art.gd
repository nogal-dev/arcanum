class_name SurgeArt
extends SinkingArt
## How "The great tide" looks (v0.129; what happens is in Surge): the sea through the dyke's breaches, sacks and what your magic puts
## there, the houses under the water, Halla's ice over the whole village, and the wave. Stand-ins for the Cartographer's.

const FOAM := Color(.93, .98, .98)


static func lay(zone: Zone) -> void:
	var v := SurgeArt.new()
	v.name = "Surge"
	v.z_index = -1
	zone.add_child(v)


func _ready() -> void:
	_high = _layer(4, _draw_high)
	_words = _layer(8, _draw_prompts)
	_words.visibility_layer = GameWorld.LABELS


func _here() -> bool: return get_parent() == Run.zone and Surge.on() and Run.P != null


func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _high, _words]: n.queue_redraw()


## A blot with a ragged edge that never repeats.
func _blot(p: Vector2, r: float, s: float, wob := .16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28
		pts.append(p + Vector2.from_angle(a) * r * (1 + wob * sin(a * 3 + s) + wob * .6 * sin(a * 7 + s * 2.3)))
	return pts


func _draw() -> void:
	if not _here() or Surge.w.has("in"): return
	for g in Surge.w.gaps: if _seen(g.p, 1500): _gap(g)


## The dyke broken: its two ends, the sea pouring in between them, and what fills it.
func _gap(g: Dictionary) -> void:
	var t: float = Surge.w.t
	var p: Vector2 = g.p
	var a := deg_to_rad(-13.4)
	draw_set_transform(p, a)
	var open: float = 1 - g.k
	if g.k < 1:
		var fan := PackedVector2Array([Vector2(-50, 24)])      # (it comes through and spreads over the pans)
		for k in 41:
			var v := k / 40.0
			var u := Vector2.from_angle(PI + PI * v)
			var long := (.45 + .55 * open) * (92 + 13 * sin(v * 17 + g.p.x) + 7 * sin(v * 31 + 2) + 5 * sin(v * 9 + t * 2.2))
			fan.append(Vector2(u.x * long * 1.05, 14 + u.y * long))
		fan.append(Vector2(50, 24))
		draw_colored_polygon(fan, Color(.22, .46, .55, .62))
		draw_polyline(fan.slice(1, 42), Color(FOAM, .6), 3.5, true)
		for i in 5:
			var line := PackedVector2Array()      # (the streaks of the current, that open out)
			var x := lerpf(-34, 34, i / 4.0)
			var u := fmod(t * .9 + i * .43, 1.0)
			for k in 7: line.append(Vector2(x * (1 + .8 * (u + k * .05)) + 3 * sin(k + i), 24 - (u + k * .05) * 82 * (.45 + .55 * open)))
			draw_polyline(line, Color(FOAM, .7 * sin(u * PI)), 3, true)
	draw_set_transform(p, a)
	for s: float in [-1.0, 1.0]:      # its broken ends
		var end := PackedVector2Array([Vector2(s * 78, -17), Vector2(s * 50, -14), Vector2(s * 44, -2), Vector2(s * 52, 8), Vector2(s * 46, 17), Vector2(s * 78, 19)])
		draw_colored_polygon(end, Color("#8d7a55"))
		draw_polyline(end, Color("#3a2f1e"), 2.4, true)
	var c := Color("#a8946a") if g.el == "" else Color(MagicData.ELEMENTS[g.el].c).lerp(Color("#8d7a55"), .35)
	for i in int(ceilf(g.k * 15)):      # sacks, or lumps of your element, in three courses
		var row := i % 3
		var x := -44 + (i / 3) * 21 + (7 if row == 1 else 0)
		var q := Vector2(x + 3 * sin(i * 4.7), 14 - row * 13 + 2 * cos(i * 3.1))
		draw_set_transform(p + q.rotated(a), a + .22 * sin(i * 2.9))
		draw_rect(Rect2(-12.5, -8.5, 25, 17), Color("#33291a"))
		draw_rect(Rect2(-11, -7, 22, 14), c.darkened(.12 * (i % 3)))
		draw_line(Vector2(-8, -3), Vector2(7, -4), Color(c.lightened(.35), .8), 2, true)
	draw_set_transform(Vector2.ZERO)


func _draw_high() -> void:
	if not _here() or Surge.w.has("in"): return
	var t: float = Surge.w.t
	for i in mini(Surge.houses(), SurgeData.HOUSES.size()):
		var h: Array = SurgeData.HOUSES[i]
		if not _seen(Surge.sq(h), 1500): continue
		_high.draw_set_transform(Surge.sq(h), deg_to_rad(h[4]))
		var half := Vector2(h[2], h[3]) * T * .92
		var pts := PackedVector2Array()
		for k in 40:      # (a rounded square, lapping)
			var a := TAU * k / 40
			var q := Vector2(signf(cos(a)) * pow(absf(cos(a)), .24), signf(sin(a)) * pow(absf(sin(a)), .24))
			pts.append(q * half * (1 + .025 * sin(a * 5 + t * 1.3 + i)))
		_high.draw_colored_polygon(pts, Color(.16, .33, .40, .74))
		pts.append(pts[0])
		_high.draw_polyline(pts, Color(FOAM, .4), 3, true)
		for k in 4:      # what floats out of it
			var q := Vector2(sin(i * 5.1 + k * 2.2) * half.x * .8, cos(i * 3.3 + k * 1.7) * half.y * .75) + Vector2(sin(t * .5 + k), cos(t * .4 + k)) * 6
			_board(_high, Surge.sq(h) + q.rotated(deg_to_rad(h[4])), i + k * 1.3 + .1 * sin(t * .6 + k), 52, 10, 2 + (i + k) % 4)
	_high.draw_set_transform(Vector2.ZERO)
	for i in Surge._d().drowned.size():      # a candle and flowers on the water, for each of them
		if Surge.mode() != "": break
		var at := Surge.sq(SurgeData.POSTS[mini(i, 2)]) + Vector2(sin(t * .4 + i) * 5, cos(t * .5) * 4)
		if not _seen(at, 1500): continue
		for k in 4: _high.draw_circle(at, 9 + 8 * k, Color(1, .8, .45, .07 + .02 * sin(t * 9 + i)), true, -1, true)
		for k in 6:
			var a := k * TAU / 6 + t * .05
			var p := at + Vector2.from_angle(a) * (22 + 3 * sin(k * 2.7) + 1.5 * sin(t * .7 + k))
			_afloat("flower-" + ["yellow", "white", "purple"][(k + i) % 3], p, k * 1.9 + .1 * sin(t * .5 + k), 20)
		_afloat("candle", at, .06 * sin(t * .6), 26)
	if Surge.halla() == "lost" and Surge.mode() == "":      # (her lantern, in the Archive's window)
		var at := Surge.sq(SurgeData.WINDOW)
		if _seen(at, 1500):
			var glow := .75 + .25 * sin(t * 1.3)
			for k in 7: _high.draw_circle(at, 14 + k * 15, Color(.5, .82, 1, .085 * glow), true, -1, true)
			_high.draw_circle(at, 5, Color(.86, .97, 1, .9 * glow), true, -1, true)
	if Surge.mode() == "wave": _wave()


func _afloat(what: String, p: Vector2, a: float, wide: float) -> void:
	var tex := _pic("marsh/%s.webp" % what)
	_high.draw_set_transform(p, a)
	_high.draw_texture_rect(tex, Rect2(-wide / 2, -wide / 2, wide, wide), false)
	_high.draw_set_transform(Vector2.ZERO)


## Her ice, from where she stands out to the last house; and the sea coming over the boards.
func _wave() -> void:
	var q := Surge.w
	var c := Surge.sq(SurgeData.BOARDS)
	if q.ice > 0:
		var r: float = 900 * smoothstep(0, 1, q.ice)
		_high.draw_colored_polygon(_blot(c, r, 1.3, .07), Color(.78, .92, 1, .26))
		_high.draw_colored_polygon(_blot(c, r * .55, 4.1, .12), Color(.86, .96, 1, .2))
		for i in 13: _fern(c + Vector2.from_angle(i * TAU / 13 + .2 * sin(i * 3.7)) * 34, i * TAU / 13 + .2 * sin(i * 3.7), r * (.5 + .34 * fmod(i * .618, 1.0)), 2, i)
		var edge := _blot(c, r, 1.3, .07)
		edge.append(edge[0])
		_high.draw_polyline(edge, Color(.95, 1, 1, .6 * (1 - q.ice * .6)), 5, true)
	var u: float = (q.st - SurgeData.BIG) / (SurgeData.HITS - SurgeData.BIG)
	if u > 0 and u < 2.1:      # it comes from the sea, in the east, and breaks when it gets to her
		var x := lerpf(c.x + 1500, c.x, u)
		var fade := clampf((2.1 - u) * 1.4, 0, 1)
		var front := PackedVector2Array()
		for i in 161:
			var y := c.y - 900 + i * 11.2
			front.append(Vector2(x + 90 * sin(y * .004 + 1) + 13 * sin(y * .021 + q.t * 3) + 6 * sin(y * .057 - q.t * 4), y))
		for layer in [[620.0, .3], [330.0, .34], [120.0, .4]]:
			var body := front.duplicate()
			for i in range(160, -1, -1): body.append(front[i] + Vector2(layer[0] + 34 * sin(i * .23 + layer[0]), 0))
			_high.draw_colored_polygon(body, Color(.13, .33, .42, layer[1] * fade))
		_high.draw_polyline(front, Color(FOAM, .95 * fade), 22, true)
		for i in 340:      # foam, thick at the lip and thinner behind it
			var back := pow(fmod(i * .618, 1.0), 2.4)
			var k := front[(i * 37) % 161] + Vector2(back * 210, sin(i * 9.1) * 12)
			_high.draw_circle(k, lerpf(11, 3, back) * (.6 + .4 * fmod(i * .37, 1.0)), Color(FOAM, (.75 - .55 * back) * fade), true, -1, true)
	if q.has("rope") and Mates.by("wystan") != null and Mates.by("halla") != null:
		for z in [[5.0, Color("#3a2a18")], [2.8, Color("#d2b888")]]:
			_high.draw_line(Surge.sq(SurgeData.YOU), Mates.by("wystan").position, z[1], z[0], true)
			if q.st > SurgeData.GOT - 1: _high.draw_line(Mates.by("wystan").position, Mates.by("halla").position, z[1], z[0], true)


## Frost grows like a fern: a stem that bends a little, and shorter ones out of it to both sides.
func _fern(from: Vector2, a: float, long: float, deep: int, s: float) -> void:
	var n := 9
	var p := from
	var pts := PackedVector2Array([p])
	for k in n:
		a += .1 * sin(s * 2.7 + k * 1.1)
		p += Vector2.from_angle(a) * long / n
		pts.append(p)
		if deep > 0 and k > 0 and k < n - 1: _fern(p, a + (.95 if (k + int(s)) % 2 == 0 else -.95), long * .36 * (1 - k / float(n)) + 8, deep - 1, s + k * 1.7)
	_high.draw_polyline(pts, Color(.96, .99, 1, .3 + .14 * deep), 1.3 + deep * .9, true)


func _draw_prompts() -> void:
	if not _here() or Run.quiet or not Run.talk_to.begins_with("surge:hand"): return
	Look.wtext(_words, Look.BODY, 14, tr(SurgeWords.P_HAND).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, -62 if Tide.aboard() else 50), Color("#ffd76a"))

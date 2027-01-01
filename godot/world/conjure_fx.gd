class_name ConjureFX
extends Node2D
## How conjuring looks and feels (v0.62), presentation only: nothing here changes the world.
## - While it charges, a magic circle draws itself at your feet in the element's colour, the way the grimoire's cover
##   circle is drawn (rings, ticks, a six-pointed star, the element's rune), and motes of the element gather into it:
##   embers, drops, chips of stone, wisps of air, sparks, frost stars, leaves, glints of steel, grains, puffs of steam.
## - When it closes the circle flashes, and a stream of light runs from you to the scene (create) or from the scene to
##   you (absorb). Where it arrives the conjuring takes hold (Conjure calls Troubles.conjure then), with a burst, a
##   little shake and a tenth of a second's pause.
## - If nothing answers, the circle cracks and crumbles into grey dust; moved or hit, it breaks into pieces.
## The state lives in Run.cfx; the GROUND node (under you) draws the circle and its pieces, the AIR node the motes and
## the stream. The GROUND node also moves everything on, in real time, so it keeps going through the pause.

enum Layer { GROUND, AIR }

const R := 56.0
## Seconds the stream takes to reach the scene (create), or to bring the element to you (absorb).
const STREAM := {"create": .32, "absorb": .5}
const GREY := Color("#8a84b0")

var layer := Layer.GROUND


## With several elements (the campfire, v0.199.1: the owner's idea) the circle is shared out in slices, one each, from the top round: this is
## whose slice an angle falls in.
static func share(els: Array, a: float) -> String: return els[mini(int(fposmod(a + PI / 2, TAU) / TAU * els.size()), els.size() - 1)]


static func C(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c)


static func reset() -> void:
	Run.cfx = {"motes": [], "stream": {}, "shards": [], "done": {}, "crack": {}, "busy_t": 9.0}


# ---------- what Conjure asks for ----------

## The circle closed and something answers: flash, and send the stream. `land` runs when it arrives.
## `falls`: where it falls if not in the middle of the scene, one thread each; with "none" nothing is thrown (LandData).
static func release(el: String, verb: String, at: Vector2, scene: Vector2, land: Callable, els := [], falls := [], none := false) -> void:
	if verb == "create" and not falls.is_empty(): scene = falls[0]
	var from := at if verb == "create" else scene
	var to := scene if verb == "create" else at
	var mid := (from + to) / 2 + Vector2(0, -minf(140, from.distance_to(to) * .35))
	Run.cfx.stream = {"el": el, "verb": verb, "from": from, "to": to, "ctl": mid, "t": 0.0, "life": STREAM[verb], "land": land, "shed": 0.0, "els": els if els.size() else [el],
		"none": none, "more": []}
	if verb == "create":
		for p: Vector2 in falls.slice(1): Run.cfx.stream.more.append({"from": from, "to": p, "ctl": (from + p) / 2 + Vector2(0, -minf(140, from.distance_to(p) * .35))})
	Run.cfx.done = {"el": el, "at": at, "t": 0.0, "els": els if els.size() else [el]}
	Run.cfx.land = scene


## Nothing answered: the circle greys, cracks and crumbles.
static func fizzle(el: String, at: Vector2) -> void:
	Run.cfx.crack = {"el": el, "at": at, "t": 0.0, "seed": randf() * 100}


## Moved or hit while it formed: the circle (as far as it had got) breaks into pieces that fly off.
static func broken(els: Array, at: Vector2, f: float) -> void:
	_shatter(at, els.map(C), f, 150.0, .55)


static func _shatter(at: Vector2, cols: Array, f: float, speed: float, life: float) -> void:
	var n := maxi(3, int(18 * f))
	for i in n:
		var a0 := -PI / 2 + TAU * f * i / n
		var a1 := -PI / 2 + TAU * f * (i + 1) / n
		var mid := (a0 + a1) / 2
		Run.cfx.shards.append({"at": at, "a0": a0 - mid, "a1": a1 - mid, "ang": mid, "d": R, "v": speed * randf_range(.5, 1.0),
			"fall": randf_range(10, 40), "spin": randf_range(-3, 3), "t": 0.0, "life": life * randf_range(.8, 1.2), "c": cols[mini(int(f * (i + .5) / n * cols.size()), cols.size() - 1)]})


# ---------- moving on (GROUND node only, real time) ----------

func _process(dt: float) -> void:
	queue_redraw()
	if layer != Layer.GROUND: return
	if Run.cfx.is_empty(): reset()
	var X: Dictionary = Run.cfx
	var Cj: Dictionary = Run.conj
	var P := Run.P
	var charging: bool = Cj.cast >= 0
	X.busy_t = 0.0 if charging or not X.stream.is_empty() else X.busy_t + dt
	# motes gather while the circle forms
	if charging and P != null:
		var els := Conjure.blend()
		var f: float = clampf(Cj.cast / TroubleData.CONJURE.cast, 0, 1)
		var want := dt * (26 + 30 * f)
		while want > 0:
			if randf() < want: X.motes.append(_gather_mote(els, Cj.at))
			want -= 1
	# the stream runs, sheds motes, and lands
	var S: Dictionary = X.stream
	if not S.is_empty():
		S.t += dt
		var u := minf(1.0, S.t / S.life)
		var head := _bez(S, _ease(u))
		if not S.none: S.shed += dt * (90 if S.verb == "absorb" else 50)
		while S.shed >= 1:
			S.shed -= 1
			var p := head + Vector2.from_angle(randf() * TAU) * randf() * 10
			X.motes.append({"el": S.els.pick_random(), "p": p, "v": Vector2.from_angle(randf() * TAU) * randf_range(10, 40), "t": 0.0, "life": randf_range(.3, .6), "s": randf(), "to": null})
		if u >= 1:
			X.stream = {}
			var land: Callable = S.land
			if not S.none:
				_landing(S, S.more.is_empty())
				for q in S.more: _landing(S.merged(q, true), false)
			land.call()
	# the closed circle fades after it flashes
	if not X.done.is_empty():
		X.done.t += dt
		if X.done.t > .9: X.done = {}
	# a circle that nothing answered: cracks for a moment, then crumbles
	if not X.crack.is_empty():
		X.crack.t += dt
		if X.crack.t >= .28:
			_shatter(X.crack.at, [GREY], 1.0, 35.0, .9)
			for i in 26: X.motes.append({"el": "_dust", "p": X.crack.at + Vector2.from_angle(randf() * TAU) * R * randf_range(.8, 1.05), "v": Vector2(randf_range(-12, 12), randf_range(10, 34)), "t": 0.0, "life": randf_range(.6, 1.1), "s": randf(), "to": null})
			X.crack = {}
	for m in X.motes:
		m.t += dt
		if m.to != null:
			# drawn in toward the circle's rim, wind and steam turning as they come
			var d: Vector2 = m.to - m.p
			var sp := maxf(60.0, d.length() * 3.2)
			var dir := d.normalized()
			if m.el == "wind" or m.el == "steam": dir = dir.rotated(.7)
			m.p += dir * sp * dt if d.length() > 3 else Vector2.ZERO
			if d.length() < 4: m.life = minf(m.life, m.t + .12)
		else:
			m.p += m.v * dt
			m.v *= 1 - 2.2 * dt
	X.motes = X.motes.filter(func(m): return m.t < m.life)
	for s in X.shards:
		s.t += dt
		s.d += s.v * dt
		s.v *= 1 - 2.5 * dt
		s.ang += s.spin * dt * .3
	X.shards = X.shards.filter(func(s): return s.t < s.life)


static func _gather_mote(els: Array, at: Vector2) -> Dictionary:
	var a := randf() * TAU
	var p := at + Vector2.from_angle(a) * randf_range(95, 160)
	return {"el": share(els, a), "p": p, "v": Vector2.ZERO, "t": 0.0, "life": 1.4, "s": randf(), "to": at + Vector2.from_angle(a + randf_range(-.4, .4)) * R}


## A secret that waits for an element shows a small sign to whoever comes close: a few motes of it, from a to b (the
## same sign for every secret, so it can be learnt; no words, and it never glows when the book is raised).
static func whisper(el: String, a: Vector2, b: Vector2) -> void:
	if Run.cfx.is_empty(): reset()
	for i in 3:
		var p := a.lerp(b, i * .12)
		Run.cfx.motes.append({"el": el, "p": p, "v": Vector2.ZERO, "t": -.12 * i, "life": 1.5, "s": randf(), "to": b})


## Where the stream arrives: a burst of the element, a ring, a little shake and a short pause.
## (one of several is smaller)
static func _landing(S: Dictionary, whole := true) -> void:
	var at: Vector2 = S.to
	for i in S.els.size(): Run.ring(at.x, at.y, (80 if S.verb != "create" else 120 if whole else 70) - 14 * i, C(S.els[i]), .6)
	Run.ring(at.x, at.y, 60, Color(1, 1, 1, .7), .35)
	for i in 30 if whole else 12:
		var v := Vector2.from_angle(randf() * TAU) * randf_range(60, 220)
		if S.verb == "absorb": v *= .5
		Run.cfx.motes.append({"el": S.els[i % S.els.size()], "p": at, "v": v, "t": 0.0, "life": randf_range(.35, .7), "s": randf(), "to": null})
	if S.verb == "absorb": Run.cfx.done = {"el": S.el, "els": S.els, "at": at, "t": 0.0, "fill": true}
	Run.shake = maxf(Run.shake, .18)
	Run.hitstop = maxf(Run.hitstop, .1)


static func _ease(u: float) -> float: return 1 - pow(1 - u, 2)
static func _bez(S: Dictionary, u: float) -> Vector2:
	var a: Vector2 = S.from
	var b: Vector2 = S.ctl
	var c: Vector2 = S.to
	return a.lerp(b, u).lerp(b.lerp(c, u), u)


# ---------- drawing ----------

func _draw() -> void:
	if Run.cfx.is_empty() or Run.quiet: return
	var X: Dictionary = Run.cfx
	if layer == Layer.GROUND:
		var Cj: Dictionary = Run.conj
		if Cj.cast >= 0:
			_circle(Cj.at, clampf(Cj.cast / TroubleData.CONJURE.cast, 0, 1), Conjure.blend().map(C), 1.0, Conjure.blend(), 0.0)
		elif Cj.open and Run.P != null and not Conjure.offering() and X.stream.is_empty():
			# under you, on the ground, what you have chosen so far (the element, or before it the place): the ring stands round it (hud.gd)
			var el := Conjure.element()
			var at := Run.P.position
			if el == "":
				draw_circle(at, R, Color("#0d0818", .5))
				draw_arc(at, R, 0, TAU, 64, Color("#d8cdf0", .85), 2.4, true)
				draw_arc(at, R - 6, 0, TAU, 64, Color("#d8cdf0", .35), 1.2, true)
				return
			draw_circle(at, R, Color("#0d0818", .5))
			draw_arc(at, R, 0, TAU, 64, Color(C(el), .9), 2.4, true)
			draw_arc(at, R - 6, 0, TAU, 64, Color(C(el), .4), 1.2, true)
			Icons.draw(self, el, at, 78, Color(C(el), .55))
		if not X.done.is_empty():
			var t: float = X.done.t
			var flash := clampf(1 - t / .25, 0, 1)
			var a := clampf(1 - (t - .25) / .65, 0, 1)
			_circle(X.done.at, 1.0, X.done.els.map(C), a, X.done.els, flash)
			if X.done.get("fill", false): draw_circle(X.done.at, R * (.6 + .4 * t), Color(C(X.done.el), .35 * a))
		if not X.crack.is_empty(): _cracked(X.crack)
		for s in X.shards:
			var a := clampf(1 - s.t / s.life, 0, 1)
			var at: Vector2 = s.at + Vector2.from_angle(s.ang) * (s.d - R) + Vector2(0, s.fall * s.t)
			var cc: Vector2 = at
			draw_arc(cc, R, s.ang + s.a0, s.ang + s.a1, 6, Color(s.c, .9 * a), 2.6, true)
			draw_arc(cc, R - 7, s.ang + s.a0, s.ang + s.a1, 6, Color(s.c, .5 * a), 1.2, true)
		return
	# AIR: the stream and the motes
	var S: Dictionary = X.stream
	if not S.is_empty() and not S.none:
		_thread(S)
		for q in S.more: _thread(S.merged(q, true))
	for m in X.motes: _mote(m)


func _thread(S: Dictionary) -> void:
	var col := C(S.el)
	var u := _ease(minf(1.0, S.t / S.life))
	var tail := maxf(0.0, u - (.45 if S.verb == "absorb" else .3))
	var pts := PackedVector2Array()
	for i in 17: pts.append(_bez(S, lerpf(tail, u, i / 16.0)))
	draw_polyline(pts, Color(col, .25), 16, true)
	# (several elements run plaited, each its own strand)
	var n: int = S.els.size()
	for k in n:
		var way := PackedVector2Array()
		for i in 17:
			var q := i / 16.0
			var side := (pts[mini(i + 1, 16)] - pts[maxi(i - 1, 0)]).normalized().orthogonal()
			way.append(pts[i] + side * (0.0 if n == 1 else 9 * sin(PI * q) * sin(q * 7 - Run.time * 14 + k * TAU / n)))
		draw_polyline(way, Color(C(S.els[k]), .8 if n == 1 else .95), 6 if n == 1 else 4, true)
	draw_polyline(pts, Color(1, 1, 1, .85), 2, true)
	var head := _bez(S, u)
	draw_circle(head, 14, Color(col, .3))
	draw_circle(head, 7, Color(col.lerp(Color.WHITE, .5), .95))


## The magic circle, drawn as far as f (0..1), with alpha a, flashing white by `flash`. cols and els: its elements, a slice each.
func _circle(at: Vector2, f: float, cols: Array, a: float, els: Array, flash: float) -> void:
	if a <= 0: return
	var n := cols.size()
	var c: Array = cols.map(func(q: Color) -> Color: return q.lerp(Color.WHITE, flash * .7))
	var spin := Run.time * .5
	var top := -PI / 2
	var whose := func(ang: float) -> Color: return c[mini(int(fposmod(ang - top, TAU) / TAU * n), n - 1)]
	# outer ring, sweeping round; a thinner ring inside it, the other way
	for i in n:
		var from := float(i) / n
		var to := float(i + 1) / n
		if n == 1: draw_circle(at, R + 8, Color(c[0], (.05 + .1 * flash) * a * f))
		elif f > from:
			var pie := PackedVector2Array([at])
			for k in 17: pie.append(at + Vector2.from_angle(top + TAU * lerpf(from, minf(to, f), k / 16.0)) * R)
			draw_colored_polygon(pie, Color(c[i], (.34 + .1 * flash) * a))
		_arc(at, R, from, minf(to, f), Color(c[i], .95 * a), 2.6 + 2 * flash)
		_arc(at, R - 7, maxf(from, 1 - f), to, Color(c[i], .55 * a), 1.2)
	for i in 36:
		var g := TAU * i / 36.0
		if g > TAU * f: break
		var ga := top + g - spin * .4
		var r1 := R - 7 if i % 3 == 0 else R - 4
		draw_line(at + Vector2.from_angle(ga) * r1, at + Vector2.from_angle(ga) * R, Color(whose.call(ga), .6 * a), 1.2, true)
	# the six-pointed star, each line growing from its corner, and changing colour where it goes into another slice
	var g := clampf((f - .3) / .55, 0, 1)
	if g > 0:
		for tri in 2:
			for k in 3:
				var p0 := Vector2.from_angle(spin + tri * PI / 3 + k * TAU / 3 + top) * (R - 9)
				var p1 := p0.lerp(Vector2.from_angle(spin + tri * PI / 3 + (k + 1) * TAU / 3 + top) * (R - 9), g)
				var cuts := [0.0, 1.0]
				if n > 1:
					for i in n:
						var x = Geometry2D.segment_intersects_segment(p0, p1, Vector2.ZERO, Vector2.from_angle(top + TAU * i / n) * R)
						if x != null: cuts.append(p0.distance_to(x) / maxf(.01, p0.distance_to(p1)))
					cuts.sort()
				for i in cuts.size() - 1:
					var q0 := p0.lerp(p1, cuts[i])
					var q1 := p0.lerp(p1, cuts[i + 1])
					if q0.distance_to(q1) > .2: draw_line(at + q0, at + q1, Color(whose.call(((q0 + q1) / 2).angle()), (.7 if n == 1 else .9) * a), 1.6, true)
	# the inner ring, then the element's rune at the centre and small ones on the star's points; several, each in its slice
	var h := clampf((f - .35) / .4, 0, 1)
	for i in n: _arc(at, R * .5, float(i) / n, minf(float(i + 1) / n, h), Color(c[i], .6 * a), 1.4)
	var r := clampf((f - .6) / .3, 0, 1)
	if r <= 0: return
	if n > 1:
		for i in n: Icons.draw(self, els[i], at + Vector2.from_angle(top + TAU * (i + .5) / n) * R * .7, 24, Color(c[i].lerp(Color.WHITE, .25), a * r))
		return
	Icons.draw(self, els[0], at, 30, Color(c[0], .55 * a * r))
	for k in 3: Icons.draw(self, els[0], at + Vector2.from_angle(spin + k * TAU / 3 + top) * (R - 9), 13, Color(c[0], .9 * a * r))


## A piece of a ring: from and to are shares of the whole turn, from the top.
func _arc(at: Vector2, r: float, from: float, to: float, col: Color, w: float) -> void:
	if to - from > .001: draw_arc(at, r, TAU * from - PI / 2, TAU * to - PI / 2, maxi(3, int(64 * (to - from)) + 2), col, w, true)


## A circle that nothing answered: grey, with cracks running through it.
func _cracked(K: Dictionary) -> void:
	var at: Vector2 = K.at
	var k := clampf(K.t / .2, 0, 1)
	_circle(at, 1.0, [C(K.el).lerp(GREY, minf(1, K.t / .12))], 1.0, [K.el], 0.0)
	for i in 5:
		var a: float = K.seed + i * TAU / 5
		var pts := PackedVector2Array([at + Vector2.from_angle(a) * R * .3])
		for j in 4:
			var rr := R * (.3 + .7 * (j + 1) / 4.0) * minf(1, k * 1.3)
			pts.append(at + Vector2.from_angle(a + (.25 if j % 2 == 0 else -.2) * (.5 + Effects.hh(K.seed + i * 7 + j))) * rr)
		draw_polyline(pts, Color("#3a3358", .85), 1.5, true)


## One mote, drawn the way its element looks.
func _mote(m: Dictionary) -> void:
	var a: float = clampf(minf(m.t / .15, (m.life - m.t) / .25), 0, 1)
	var p: Vector2 = m.p
	var s: float = m.s
	if m.el == "_dust":
		draw_circle(p, 1.6 + s * 1.4, Color(GREY, .7 * a))
		return
	var col := C(m.el)
	var dir: Vector2 = (m.to - p).normalized() if m.to != null else (m.v.normalized() if m.v.length() > 1 else Vector2.RIGHT)
	match m.el:
		"fire":
			draw_circle(p, 5, Color(col, .25 * a))
			draw_circle(p, 2 + s, Color(Color("#ffd27a"), a))
		"water":
			draw_set_transform(p, dir.angle(), Vector2(1.8, 1))
			draw_circle(Vector2.ZERO, 2.4, Color(col.lerp(Color.WHITE, .2), .9 * a))
			draw_set_transform(Vector2.ZERO)
		"earth":
			draw_set_transform(p, s * 6 + m.t * 3, Vector2.ONE)
			draw_rect(Rect2(-2.5, -2.5, 5, 5), Color(col.darkened(.15), a))
			draw_set_transform(Vector2.ZERO)
		"wind":
			var tg := dir.orthogonal()
			draw_line(p - tg * 7, p + tg * 7, Color(Color("#e8fff4"), .7 * a), 1.6, true)
		"lightning":
			var n := dir.orthogonal()
			var q := PackedVector2Array([p - dir * 6, p - dir * 2 + n * 3, p + dir * 2 - n * 3, p + dir * 6])
			draw_polyline(q, Color(Color("#fff6a8"), a), 1.6, true)
		"frost":
			for k in 2:
				var v := Vector2.from_angle(s * 3 + k * PI / 2) * 4
				draw_line(p - v, p + v, Color(Color("#e8fbff"), a), 1.4, true)
		"plant":
			draw_set_transform(p, s * 6 + m.t * 2, Vector2(1, .5))
			draw_circle(Vector2.ZERO, 4, Color(col, .9 * a))
			draw_set_transform(Vector2.ZERO)
		"steel":
			var q := PackedVector2Array([p + Vector2(0, -4), p + Vector2(2.5, 0), p + Vector2(0, 4), p + Vector2(-2.5, 0)])
			draw_colored_polygon(q, Color(Color("#e6eaf0"), a))
		"sand":
			draw_circle(p, 1.4, Color(col, a))
			draw_circle(p + Vector2(3, 2) * (s - .5) * 2, 1.1, Color(col, .8 * a))
		"steam":
			draw_circle(p, 5 + 3 * s + m.t * 4, Color(1, 1, 1, .22 * a))
		_:
			draw_circle(p, 2.5, Color(col, a))

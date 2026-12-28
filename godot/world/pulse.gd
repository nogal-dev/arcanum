class_name Pulse
extends Node2D
## Rimewater's rule (v0.154): the beat. The numbers and words are in PulseData; the places come with the map ("pulse", from
## tools/carto/rime.py): the Heart, the lake's outline, the crevasse on the way up to the stopped waterfall, and where the wall drips.
## Save.d.pulse: cleft: the crevasse is frozen over for good.

static var w := {}
static var _soft: Texture2D
static var _cut: Array = []

static func _d() -> Dictionary:
	if not Save.d.get("pulse") is Dictionary: Save.d.pulse = {"cleft": false, "felt": false}
	return Save.d.pulse
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func crossed() -> bool: return Save.d.pulse.get("cleft", false) if Save.d.get("pulse") is Dictionary else false


## The crevasse's solids go apart from the rest of the map's, so that they can be taken away.
static func on_map(m: Dictionary) -> void:
	_cut = []
	if not m.has("pulse"): return
	var q := _poly(m.pulse.cleft)
	var in_ := func(t: Array) -> bool: return int(t[6]) == Zone.LOW and Geometry2D.is_point_in_polygon((Vector2(t[0], t[1]) + Vector2(t[2], t[3]) + Vector2(t[4], t[5])) / 3.0, q)
	_cut = m.tris.filter(in_)
	m.tris = m.tris.filter(func(t: Array) -> bool: return not in_.call(t))


static func _poly(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, a.size(), 2): out.append(Vector2(a[i], a[i + 1]))
	return out


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if not zone.map.has("pulse"): return
	var m: Dictionary = zone.map.pulse
	var cleft := _poly(m.cleft)
	var mid := Vector2.ZERO
	for p in cleft: mid += p / cleft.size()
	w = {"world": world, "zone": zone, "heart": Vector2(m.heart[0], m.heart[1]), "lake": _poly(m.lake), "cleft": _poly(m.shown), "mid": mid, "drip": m.drip.map(func(p): return Vector2(p[0], p[1])),
		"t": PulseData.EVERY * .45, "ring": -1.0, "holes": [], "grit": [], "water": 0.0, "wall": null, "shade": PulseData.PASSES * .6, "say_at": -9.0}
	if not crossed():
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK
		b.collision_mask = 0
		for t in _cut:
			var s := ConvexPolygonShape2D.new()
			s.points = PackedVector2Array([Vector2(t[0], t[1]), Vector2(t[2], t[3]), Vector2(t[4], t[5])])
			var c := CollisionShape2D.new()
			c.shape = s
			b.add_child(c)
		zone.add_child(b)
		w.wall = b
		Spire._stand_in(world, mid, PulseData.CLEFT_R, "rime-cleft")
	if _soft == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0, .4, 1])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, .4), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(.5, .5)
		tex.fill_to = Vector2(1, .5)
		tex.width = 128
		tex.height = 128
		_soft = tex
	var v := Pulse.new()
	v.name = "Pulse"
	v.z_index = 1
	zone.add_child(v)


# ---------------------------------------------------------------- what the rest of the game asks

static func hole_at(p: Vector2) -> Dictionary:
	if not on(): return {}
	for h in w.holes: if h.p.distance_to(p) < h.r * h.k * .86: return h
	return {}


## No sliding in the water of a hole, nor on sand.
static func rough(z: Zone, p: Vector2) -> bool:
	if not on() or not is_same(z, w.zone): return false
	for s in w.grit: if s.p.distance_to(p) < s.r: return true
	return not hole_at(p).is_empty()


static func pace(p: Vector2) -> float: return PulseData.SOAKS if on() and not w.holes.is_empty() and not hole_at(p).is_empty() else 1.0
## How hard it grips there: 1 by the Heart.
static func heart() -> Vector2: return w.heart
static func strength(p: Vector2) -> float: return clampf(1.0 - p.distance_to(w.heart) / PulseData.FAR, PulseData.LEAST, 1.0)
static func on_lake(p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, w.lake) or w.zone._point(p, Zone.L_ICE, true)


## (Sight.noise) A spell of yours has ended here.
static func lands(p: Vector2, el: String) -> void:
	if not on() or el not in ["fire", "steam", "sand", "frost"] or not on_lake(p) or Props.covers(p): return
	# (what is held in the hand reports every frame from where you stand, and that isn't where it goes)
	if Run.P.position.distance_to(p) < 1 and Run.chan.any(func(c): return c.on): return
	match el:
		"fire", "steam":
			for h in w.holes: if h.p.distance_to(p) < h.r * .6: return
			w.holes.append({"p": p, "r": PulseData.HOLE * float(PulseData.MELTS[el]), "k": 0.0, "shut": false, "s": randf() * 9})
			if w.holes.size() > PulseData.MOST: w.holes.pop_front()
			Sound.play("hit_water", p, -4, .8)
		"sand":
			w.grit.append({"p": p, "r": PulseData.GRIT, "left": PulseData.GRIT_BEATS, "s": randf() * 9})
			if w.grit.size() > PulseData.MOST: w.grit.pop_front()
		"frost": for h in w.holes: if h.p.distance_to(p) < h.r + 30: h.shut = true


# ---------------------------------------------------------------- the crevasse

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "rime-cleft"
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on() or crossed() or Run.time - float(w.get("at", -9.0)) < .1: return
	if form not in SpireData.HELD_FORMS: w.at = Run.time
	match el:
		"water": pour(PulseData.POUR_HELD if form in SpireData.HELD_FORMS else float(PulseData.POURS.get(form, PulseData.POUR)))
		"frost": if w.water >= 1: freeze_cleft()
		else: _tell(PulseData.DRY, "#c9b9a4", e.position)


static func _tell(s: String, c: String, p: Vector2) -> void:
	if Run.time - float(w.say_at) < 4: return
	w.say_at = Run.time
	Run.txt(p.x, p.y - 40, TranslationServer.translate(s), Color(c), true)


static func pour(k: float) -> void:
	if crossed() or w.water >= 1: return
	w.water = minf(1.0, w.water + k)
	Sound.play("hit_water", w.mid, -4, .8)
	if w.water >= 1: _tell(PulseData.POURED, "#9fd0ff", w.mid)


static func freeze_cleft() -> void:
	if crossed(): return
	_d().cleft = true
	if w.wall != null: w.wall.queue_free()
	w.wall = null
	for q in Run.E.duplicate(): if is_stand_in(q):
		Run.E.erase(q)
		q.queue_free()
	Sound.play("hit_frost", w.mid, 2, .7)
	Run.toast(TranslationServer.translate(PulseData.HELD), Color("#cfeaff"))
	Save.save()


## (the book) Water made right there fills it.
static func answers(el: String, verb: String) -> Dictionary:
	if not on() or crossed() or verb != "create" or Run.P.position.distance_to(w.mid) > TroubleData.CONJURE.reach + 60: return {}
	return {"p": w.mid, "name": PulseData.CLEFT} if el == "water" and w.water < 1 or el == "frost" and w.water >= 1 else {}
static func conjure(el: String, verb: String) -> void:
	var note := "pulse:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	if el == "water": pour(1.0)
	else: freeze_cleft()


# ---------------------------------------------------------------- the beat

static func update(dt: float) -> void:
	if not on(): return
	w.t += dt
	var was: float = w.ring
	if w.t >= PulseData.EVERY:
		w.t -= PulseData.EVERY
		w.ring = 0.0
		was = -1.0
		Sound.play("heart", null, lerpf(-14, 0, strength(Run.P.position)), .7)
		Run.shake = maxf(Run.shake, .16 * strength(Run.P.position))
	elif w.ring >= 0: w.ring += PulseData.SPEED * dt
	if w.ring >= 0: _sweep(was, w.ring)
	if w.ring > w.zone.size.length(): w.ring = -1.0
	for h in w.holes: h.k = maxf(0, h.k - dt * 2.4) if h.shut else minf(1, h.k + dt * 3)
	w.holes = w.holes.filter(func(h): return not h.shut or h.k > 0)
	w.grit = w.grit.filter(func(s): return s.left > 0)
	# whoever is in the water is wet
	if not w.holes.is_empty():
		if not hole_at(Run.P.position).is_empty(): Run.P.st.water = maxf(Run.P.st.water, 1.0)
		for e in Run.E: if e.trouble == "" and not hole_at(e.position).is_empty(): e.st.water = maxf(e.st.water, 2.0)
	var s0: float = w.shade
	w.shade = fmod(w.shade + dt, PulseData.PASSES)
	for i in 3:
		var at: float = PulseData.PASS + .5 + i * 1.1
		if s0 < at and w.shade >= at: Sound.play("knock", _along(1.0), 0, .55)


## What the ring goes over between one frame and the next.
static func _sweep(a: float, b: float) -> void:
	var over := func(p: Vector2) -> bool:
		var d: float = p.distance_to(w.heart)
		return d > a and d <= b
	for h in w.holes: if over.call(h.p):
		if hole_at(Run.P.position) == h: _catch_you()
		h.shut = true
		Run.ring(h.p.x, h.p.y, h.r, Color("#dff4ff"), .5)
		Sound.play("hit_frost", h.p, -4, 1.1)
	for s in w.grit: if over.call(s.p): s.left -= 1
	if not crossed() and w.water >= 1 and over.call(w.mid): freeze_cleft()
	for e in Run.E:
		if e.trouble != "" or e.st.water <= 0 or not over.call(e.position): continue
		e.st.water = 0
		Combat.freeze_e(e, lerpf(PulseData.HOLDS[0], PulseData.HOLDS[1], strength(e.position)))
		Run.ring(e.x, e.y, e.r + 10, Color("#dff4ff"), .4)
		if not _d().felt:
			_d().felt = true
			Run.toast(TranslationServer.translate(PulseData.FIRST), Color("#cfeaff"))


static func _catch_you() -> void:
	Combat.freeze_e(Run.P, PulseData.HOLDS_YOU)
	Run.P.st.water = 0


# ---------------------------------------------------------------- drawing

## Where the shadow is on its way, from 0 to 1.
static func _along(k: float) -> Vector2:
	var q: Array = PulseData.SHADOW
	var f := clampf(k, 0, 1) * (q.size() - 1)
	var i := mini(int(f), q.size() - 2)
	var a := Vector2(q[maxi(0, i - 1)][0], q[maxi(0, i - 1)][1])
	var b := Vector2(q[i][0], q[i][1])
	var c := Vector2(q[i + 1][0], q[i + 1][1])
	var d := Vector2(q[mini(q.size() - 1, i + 2)][0], q[mini(q.size() - 1, i + 2)][1])
	return b.cubic_interpolate(c, a, d, f - i) * PulseData.T


func _process(_dt: float) -> void: if on(): queue_redraw()


func _blob(p: Vector2, r: float, c: Color) -> void: draw_texture_rect(_soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)


## A round edge that isn't quite round.
static func _rough(p: Vector2, r: float, s: float, d := .1) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 28:
		var a := i * TAU / 28
		out.append(p + Vector2(cos(a), sin(a)) * r * (1 + d * sin(a * 3 + s) + d * .7 * sin(a * 5 + s * 2.3)))
	return out


func _draw() -> void:
	if not on() or Run.P == null: return
	var me := Run.P.position
	var t := Run.time
	# the Heart's light, through the ice: it breathes, grows before each beat and goes out with it
	if me.distance_to(w.heart) < 2300:
		var warm: float = smoothstep(PulseData.EVERY - PulseData.WARN, PulseData.EVERY, w.t)
		var after: float = 1 - smoothstep(0.0, 2.6, w.t)
		var k: float = .34 + .06 * sin(t * 1.3) + .5 * maxf(warm, after)
		_blob(w.heart, 620, Color(.62, .93, 1, .55 * k))
		_blob(w.heart, 250, Color(.86, 1, 1, .8 * k))
	# the shadow under the lake
	var go: float = w.shade
	if go < PulseData.PASS * 2 + PulseData.KNOCKS and me.distance_to(_along(.6)) < 2400:
		var there := go > PulseData.PASS + PulseData.KNOCKS
		var k := 1 - (go - PulseData.PASS - PulseData.KNOCKS) / PulseData.PASS if there else minf(1, go / PulseData.PASS)
		var dim := smoothstep(0.0, .12, k)
		for i in 34:
			var kk := k + (i if there else -i) * .0065
			if kk < 0 or kk > 1: continue
			var f := i / 33.0
			var side := (_along(kk + .01) - _along(kk - .01)).normalized().orthogonal() * sin(t * 2.6 - i * .22) * 20 * f
			_blob(_along(kk) + side, lerpf(100, 24, f) * (.7 if i < 2 else 1.0), Color(.02, .08, .15, lerpf(.13, .26, f) * dim))
	for s in w.grit:
		if me.distance_to(s.p) > 1500: continue
		var f: float = .35 + .22 * s.left
		draw_colored_polygon(_rough(s.p, s.r * .9, s.s, .12), Color(.80, .70, .48, .30 * f))
		for i in 60:
			var a: float = i * 2.399 + s.s
			draw_circle(s.p + Vector2(cos(a), sin(a)) * s.r * sqrt(i / 60.0) * (.94 + .12 * sin(i * 5.1)), 2.4 + sin(i * 3.7), Color(.78, .66, .42, .85 * f))
	for h in w.holes:
		if me.distance_to(h.p) > 1500 or h.k <= .02: continue
		var r: float = h.r * h.k
		draw_colored_polygon(_rough(h.p, r * 1.13, h.s), Color(.90, .97, 1, .85))
		draw_colored_polygon(_rough(h.p, r, h.s), Color(.05, .17, .27))
		draw_colored_polygon(_rough(h.p + Vector2(4, 5), r * .82, h.s), Color(.08, .26, .39))
		for i in 3:
			var q := fmod(t * .3 + i / 3.0, 1.0)
			draw_arc(h.p, r * .8 * q, 0, TAU, 24, Color(.65, .85, .95, .32 * (1 - q)), 1.5, true)
	_cleft()
	# what falls from the wall (it has begun to drip)
	for i in w.drip.size():
		var p: Vector2 = w.drip[i]
		if me.distance_to(p) > 1200: continue
		var c := fmod(t * (.21 + .013 * (i % 5)) + i * .37, 1.0)
		if c < .12:
			draw_circle(p + Vector2(-26 + 34 * c / .12, 0), 2.6, Color(.75, .93, 1, .95))
		elif c < .32:
			var q := (c - .12) / .2
			draw_arc(p + Vector2(8, 0), 3 + 13 * q, 0, TAU, 16, Color(.45, .62, .75, .7 * (1 - q)), 1.6, true)
	if w.ring >= 0: _wave(me)


## The crevasse: water rising in it, and then ice.
func _cleft() -> void:
	if Run.P.position.distance_to(w.mid) > 1500: return
	if crossed():
		draw_colored_polygon(w.cleft, Color("#a9d6ea"))
		var q: PackedVector2Array = w.cleft
		for i in 5:
			var n := int((i + .5) / 5 * q.size() / 2)
			var a := q[n]
			var b := q[q.size() - 1 - n]
			draw_line(a.lerp(b, .14), a.lerp(b, .55 + .2 * sin(i * 2.0)) + Vector2(10, 14), Color(.93, .99, 1, .75), 2.5, true)
		var edge: PackedVector2Array = w.cleft.duplicate()
		edge.append(edge[0])
		draw_polyline(edge, Color("#f4fbff"), 7, true)
	elif w.water > 0:
		var q := PackedVector2Array()
		for p in w.cleft: q.append(w.mid + (p - w.mid) * Vector2(.55 + .4 * w.water, .7 + .28 * w.water))
		draw_colored_polygon(q, Color(.13, .36, .50, .35 + .6 * w.water))
		for i in 4:
			var k := fmod(Run.time * .25 + i / 4.0, 1.0)
			draw_arc(w.mid + Vector2(16, -30) * (i - 1.5), 26 * k, 0, TAU, 18, Color(.8, .94, 1, .4 * (1 - k)), 1.5, true)


## The pale ring that comes out of the flood: only the piece of it that you can see.
func _wave(me: Vector2) -> void:
	var r: float = w.ring
	var d: float = me.distance_to(w.heart)
	if absf(r - d) > 1700: return
	var a: float = (me - w.heart).angle()
	var span := PI if r < 900 else minf(PI, 1700 / r)
	var k: float = .45 + .55 * strength(me)
	var lit := Color(.88, .97, 1, .40 * k)      # soft behind, sharp in front
	var gone := Color(lit, 0)
	for i in 90:
		var u := Vector2.from_angle(a - span + 2 * span * i / 90)
		var v := Vector2.from_angle(a - span + 2 * span * (i + 1) / 90)
		draw_primitive(PackedVector2Array([w.heart + u * r, w.heart + v * r, w.heart + v * maxf(0, r - 230), w.heart + u * maxf(0, r - 230)]), PackedColorArray([lit, lit, gone, gone]), PackedVector2Array())
	draw_arc(w.heart, r, a - span, a + span, 90, Color(1, 1, 1, .85 * k), 3.5, true)
	for i in 40:      # and crystals that it leaves in the air for a moment
		var b := a + (fmod(i * .618, 1.0) - .5) * 2 * minf(span, 1.2)
		var back := fmod(i * .377, 1.0)
		var p: Vector2 = w.heart + Vector2(cos(b), sin(b)) * (r - 20 - 190 * back)
		var s := 5.0 * (1 - back) + 1
		for j in 3:
			var o := Vector2(cos(j * PI / 3 + i), sin(j * PI / 3 + i)) * s
			draw_line(p - o, p + o, Color(1, 1, 1, .75 * k * (1 - back)), 1.4, true)
